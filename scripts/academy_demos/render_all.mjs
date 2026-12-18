import { spawn, spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { access, mkdir, readFile, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const sourceDir = fileURLToPath(new URL('.', import.meta.url));
const root = resolve(sourceDir, '../..');
const work = join(root, 'tmp', 'academy-render');
const output = join(root, 'assets', 'academy_demos');
const pinnedModel = 'https://raw.githubusercontent.com/blwsk/exercise-animations/be16cb22c4ceb4ad134894250062fd0782410233/src/character/generated/';
const expectedMesh = 'abcca3ea712ddadde2a27c1e51a68685d7201d65d4ad49c60c736e7ea1835927';

await mkdir(work, { recursive: true });
await mkdir(output, { recursive: true });
async function cache(url, target) {
  try {
    await access(target);
  } catch {
    const response = await fetch(url, { signal: AbortSignal.timeout(45000) });
    if (!response.ok) throw new Error(`${response.status} downloading ${url}`);
    await writeFile(target, Buffer.from(await response.arrayBuffer()));
  }
}
await Promise.all(['figure.bin', 'figure.json'].map(file => cache(pinnedModel + file, join(work, file))));
const digest = createHash('sha256').update(await readFile(join(work, 'figure.bin'))).digest('hex');
if (digest !== expectedMesh) throw new Error('Figure mesh does not match the pinned CC0 release.');
const three = join(work, 'package', 'build');
await mkdir(three, { recursive: true });
await Promise.all(['three.module.js', 'three.core.js'].map(file =>
  cache('https://cdn.jsdelivr.net/npm/three@0.179.1/build/' + file, join(three, file))));

const routes = {
  '/figure.bin': [join(work, 'figure.bin'), 'application/octet-stream'],
  '/figure.json': [join(work, 'figure.json'), 'application/json'],
  '/three.module.js': [join(three, 'three.module.js'), 'text/javascript'],
  '/three.core.js': [join(three, 'three.core.js'), 'text/javascript'],
  '/poses.mjs': [join(sourceDir, 'poses.mjs'), 'text/javascript'],
  '/render.mjs': [join(sourceDir, 'render.mjs'), 'text/javascript'],
};
const server = createServer(async (req, res) => {
  if (req.url === '/') {
    res.writeHead(200, { 'Content-Type': 'text/html' });
    res.end('<script type="importmap">{"imports":{"three":"/three.module.js"}}</script><script type="module" src="/render.mjs"></script>');
  } else if (Object.hasOwn(routes, req.url)) {
    const [file, mime] = routes[req.url];
    res.writeHead(200, { 'Content-Type': mime });
    res.end(await readFile(file));
  } else {
    res.writeHead(404).end();
  }
});
await new Promise(done => server.listen(0, '127.0.0.1', done));
const chromePath = process.env.REPX_CHROME ??
  (process.platform === 'win32' ? 'C:/Program Files/Google/Chrome/Application/chrome.exe' : 'chromium');
const browser = spawn(chromePath, [
  '--headless=new', '--remote-debugging-port=0', '--no-first-run', '--no-default-browser-check',
  '--no-proxy-server', '--disable-background-networking', '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
  `--user-data-dir=${join(work, 'chrome-profile')}`, `http://127.0.0.1:${server.address().port}/`,
], { stdio: ['ignore', 'ignore', 'pipe'], windowsHide: true });

let socket;
try {
  const port = await new Promise((done, fail) => {
    const timeout = setTimeout(() => fail(new Error('Chromium did not start.')), 15000);
    browser.once('error', fail);
    browser.once('exit', code => fail(new Error('Chromium exited ' + code)));
    browser.stderr.on('data', chunk => {
      const match = chunk.toString().match(/DevTools listening on ws:\/\/127\.0\.0\.1:(\d+)\//);
      if (match) {
        clearTimeout(timeout);
        done(match[1]);
      }
    });
  });
  const targets = await fetch(`http://127.0.0.1:${port}/json/list`).then(response => response.json());
  socket = new WebSocket(targets.find(target => target.type === 'page').webSocketDebuggerUrl);
  await new Promise((done, fail) => {
    socket.addEventListener('open', done, { once: true });
    socket.addEventListener('error', fail, { once: true });
  });
  const pending = new Map();
  let callId = 0;
  socket.addEventListener('message', ({ data }) => {
    const message = JSON.parse(data);
    if (message.id && pending.has(message.id)) {
      pending.get(message.id)(message);
      pending.delete(message.id);
    }
    if (message.method === 'Runtime.exceptionThrown') {
      console.error(message.params.exceptionDetails.exception?.description ?? message.params.exceptionDetails.text);
    }
  });
  function call(method, params = {}) {
    return new Promise((done, fail) => {
      const id = ++callId;
      const timeout = setTimeout(() => {
        pending.delete(id);
        fail(new Error(method + ' timed out.'));
      }, 20000);
      pending.set(id, response => {
        clearTimeout(timeout);
        if (response.error) fail(new Error(JSON.stringify(response.error)));
        else done(response.result);
      });
      socket.send(JSON.stringify({ id, method, params }));
    });
  }
  await call('Runtime.enable');
  async function evaluate(expression) {
    const response = await call('Runtime.evaluate', { expression, returnByValue: true });
    if (response.exceptionDetails) {
      throw new Error(response.exceptionDetails.exception?.description ?? response.exceptionDetails.text);
    }
    return response.result.value;
  }
  for (let attempt = 0; await evaluate('typeof renderFrame') !== 'function'; attempt++) {
    if (attempt === 100) throw new Error('The renderer failed to initialize.');
    await new Promise(done => setTimeout(done, 100));
  }
  const catalog = JSON.parse(await readFile(join(root, 'assets/data/skill_academy_v1.json'), 'utf8'));
  const keys = new Set(catalog.skills.flatMap(skill => [skill.demoAction, ...skill.stages.map(stage => stage.demo)]));
  const requested = process.argv.slice(2);
  for (const id of requested.length ? requested : keys) {
    if (!keys.has(id)) throw new Error('Unknown catalog movement ' + id);
    if (id === 'pushup') continue; // Same exercise as the Push-Up overview.
    const frames = id === 'negative_pull_up' ? 72 : 44;
    const frameDir = join(work, 'frames', id);
    await mkdir(frameDir, { recursive: true });
    for (let frame = 0; frame < frames; frame++) {
      const image = await evaluate(`renderFrame(${JSON.stringify(id)}, ${frame / frames})`);
      await writeFile(join(frameDir, `${String(frame).padStart(3, '0')}.png`), Buffer.from(image, 'base64'));
    }
    const result = spawnSync('ffmpeg', [
      '-hide_banner', '-loglevel', 'error', '-y', '-framerate', '16', '-start_number', '0',
      '-i', join(frameDir, '%03d.png'), '-frames:v', String(frames),
      '-filter_complex', 'split[frames][colors];[colors]palettegen=stats_mode=diff[p];[frames][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle',
      '-loop', '0', join(output, id + '.gif'),
    ], { stdio: 'inherit', windowsHide: true });
    if (result.status !== 0) throw new Error('GIF encoding failed for ' + id);
    console.log(`${id}: ${frames} frames`);
  }
} finally {
  socket?.close();
  browser.kill();
  server.close();
}
