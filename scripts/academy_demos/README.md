# Render the Skill Academy GIFs

Run `node scripts/academy_demos/render_all.mjs` from the project root with Node.js 22+, Chrome, and FFmpeg on the path. Set `REPX_CHROME` if the Chrome executable is installed in a different location. Pass movement IDs after the script name to regenerate individual clips.

The script caches a pinned CC0 MakeHuman derivative and Three.js under `tmp/academy-render/`. It reads the movement IDs from the catalog and writes looping GIFs to `assets/academy_demos/`. Rendering tools and the source mesh are only needed to regenerate the clips. The Flutter app uses the GIFs directly.

See [the media registry](../../assets/data/media_credits.json) for the model source and credits.
