import * as THREE from 'three';
import { local, movement, sides, style, v } from './poses.mjs';

const { Vector3, Quaternion, Matrix4, Color, MathUtils } = THREE;
const { clamp, smoothstep } = MathUtils;
const up = v(0, 1, 0);
const forward = v(0, 0, 1);
const down = v(0, -1, 0);
const identity = new Quaternion();
const width = 420;
const height = 360;
const [model, buffer] = await Promise.all([
  fetch('/figure.json').then(response => response.json()),
  fetch('/figure.bin').then(response => response.arrayBuffer()),
]);
const definitions = new Map(model.bones.map(bone => [bone.name,
  { ...bone, head: new Vector3(...bone.head), tail: bone.tail && new Vector3(...bone.tail) }]));
const origin = new Vector3(...model.rest.hip);
const attributes = new THREE.BufferGeometry();
for (const [name, { offset, length, type }] of Object.entries(model.layout)) {
  const ArrayType = { f: Float32Array, I: Uint32Array, H: Uint16Array }[type];
  const array = new ArrayType(buffer, offset, length);
  if (name === 'index') attributes.setIndex(new THREE.BufferAttribute(array, 1));
  else attributes.setAttribute(name, new THREE.BufferAttribute(array, name === 'position' ? 3 : 4));
}
attributes.computeVertexNormals();
const mesh = new THREE.SkinnedMesh(attributes, new THREE.MeshStandardMaterial({
  vertexColors: true, roughness: .87, metalness: .03,
}));
const bones = new Map();
for (const [name, def] of definitions) {
  const bone = new THREE.Bone();
  bone.position.copy(def.head);
  mesh.add(bone);
  bones.set(name, bone);
}
mesh.updateMatrixWorld(true);
mesh.bind(new THREE.Skeleton([...bones.values()]));
mesh.frustumCulled = false;
mesh.castShadow = true;
mesh.receiveShadow = true;

const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setSize(width, height);
renderer.setClearColor(0xffffff);
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
const scene = new THREE.Scene();
scene.add(mesh, new THREE.HemisphereLight(0xffffff, 0xa8aab0, 1.72));
function light(x, y, z, strength) {
  const result = new THREE.DirectionalLight(0xffffff, strength);
  result.position.set(x, y, z);
  scene.add(result);
  return result;
}
const keyLight = light(-3.5, 5, 2.8, 2.05);
keyLight.castShadow = true;
keyLight.shadow.mapSize.set(1024, 1024);
Object.assign(keyLight.shadow.camera, { left: -2.8, right: 2.8, top: 2.9, bottom: -2.6 });
keyLight.shadow.normalBias = .012;
light(2, 2.4, -3, 1.32);
const floor = new THREE.Mesh(new THREE.PlaneGeometry(200, 200),
  new THREE.ShadowMaterial({ color: 0x576264, opacity: .15 }));
floor.rotation.x = -Math.PI / 2;
floor.position.y = -.004;
floor.receiveShadow = true;
scene.add(floor);
const equipment = new THREE.Group();
scene.add(equipment);
const camera = new THREE.OrthographicCamera();
camera.near = .05;
camera.far = 30;

function setBone(name, at, rotation) {
  const bone = bones.get(name);
  bone.position.copy(at);
  bone.quaternion.copy(rotation);
}

function between(from, to) {
  return to.clone().sub(from);
}

function basis(direction, reference) {
  const x = direction.clone().normalize();
  let z = new Vector3().crossVectors(x, reference).normalize();
  if (z.lengthSq() < .001) z = new Vector3().crossVectors(x, v(1, .1, .2)).normalize();
  const y = new Vector3().crossVectors(z, x).normalize();
  return new Quaternion().setFromRotationMatrix(new Matrix4().makeBasis(x, y, z));
}

function rotation(from, fromHint, to, toHint) {
  return basis(to, toHint).multiply(basis(from, fromHint).invert());
}

function solveJoint(start, target, upper, lower, bend) {
  const direction = between(start, target);
  const distance = clamp(direction.length(), Math.abs(upper - lower) + .001, upper + lower - .001);
  direction.normalize();
  const along = (upper ** 2 - lower ** 2 + distance ** 2) / (2 * distance);
  const outward = bend.clone().addScaledVector(direction, -bend.dot(direction)).normalize();
  const middle = start.clone().addScaledVector(direction, along)
    .addScaledVector(outward, Math.sqrt(Math.max(0, upper ** 2 - along ** 2)));
  return [middle, start.clone().addScaledVector(direction, distance)];
}

function limb(pose, side, data, names, isArm) {
  const [a, b, c] = names.map(name => definitions.get(side + name).head);
  const start = a.clone().sub(origin).applyQuaternion(pose.rotation).add(pose.hip);
  const first = between(a, b);
  const second = between(b, c);
  const hint = isArm ? second.clone().normalize() : forward;
  let [joint, end] = solveJoint(start, data.at, first.length(), second.length(), data.bend ?? forward);
  if (data.knee) {
    joint = start.clone().addScaledVector(between(start, data.knee).normalize(), first.length());
    end = joint.clone().addScaledVector(between(joint, data.at).normalize(), second.length());
  }
  const firstTarget = between(start, joint);
  const secondTarget = between(joint, end);
  const bendDirection = secondTarget.clone().normalize();
  const kneeHint = data.bend ?? forward;
  setBone(side + names[0], start, rotation(first, hint, firstTarget, isArm ? bendDirection : kneeHint));
  setBone(side + names[1], joint, rotation(second, isArm ? first.clone().negate() : hint,
    secondTarget, isArm ? firstTarget.clone().negate() : kneeHint));
  return { end, direction: secondTarget.normalize(), rest: c };
}

function orientHand(side, sign, data, arm) {
  const fingerBase = definitions.get('finger3-1.' + (sign < 0 ? 'R' : 'L')).head;
  const thumbBase = definitions.get('finger2-1.' + (sign < 0 ? 'R' : 'L')).head;
  const pointing = between(arm.rest, fingerBase).normalize();
  const thumb = between(fingerBase, thumbBase).normalize();
  const palm = new Vector3().crossVectors(pointing, thumb).multiplyScalar(sign).normalize();
  let handAxis = arm.direction.clone();
  let normal = forward;
  let curl = 0;
  if (data.hand === 'floor') {
    handAxis = v(sign * .075, -.21, 1);
    normal = down;
  } else if (data.hand === 'wall') {
    handAxis = v(sign * .03, 1, .24);
  } else if (data.hand === 'pull') {
    const gripRoll = data.gripRoll ?? 0;
    const wristAngle = gripRoll * 2.95;
    const roll = new Quaternion().setFromAxisAngle(v(1, 0, 0), -wristAngle);
    handAxis = v(0, .94, .42).applyQuaternion(roll);
    normal = v(0, -.05, 1).applyQuaternion(roll);
    curl = .9;
  }
  if (data.hand === 'relaxed') curl = .17;
  const q = rotation(pointing, palm, handAxis, normal);
  setBone(side + 'Hand', arm.end, q);
  for (const def of definitions.values()) {
    if (def.hand !== side + 'Hand') continue;
    const parent = def.parentFinger && bones.get(def.parentFinger);
    const parentRest = def.parentFinger ? definitions.get(def.parentFinger).head : arm.rest;
    const parentRotation = parent?.quaternion ?? q;
    const at = def.head.clone().sub(parentRest).applyQuaternion(parentRotation).add(parent?.position ?? arm.end);
    const direction = between(def.head, def.tail).normalize();
    const axis = new Vector3().crossVectors(direction, palm).normalize();
    const bend = new Quaternion().setFromAxisAngle(axis, curl * (def.finger === 1 ? .32 : 1));
    setBone(def.name, at, parentRotation.clone().multiply(bend));
  }
}

function orientFoot(side, mode, leg) {
  let q = identity;
  if (mode === 'toes') {
    q = new Quaternion().setFromAxisAngle(v(1, 0, 0), .27);
  } else if (mode === 'heel') {
    q = new Quaternion().setFromAxisAngle(v(1, 0, 0), -.68);
  } else if (mode === 'point') {
    q = new Quaternion().setFromUnitVectors(forward, leg.direction);
  }
  setBone(side + 'Foot', leg.end, q);
}

const paint = new Float32Array(attributes.getAttribute('position').count * 3);
attributes.setAttribute('color', new THREE.BufferAttribute(paint, 3));
const grayscale = new Color(0x8a898a);
const dark = new Color(0x282d30);
const shorts = new Color(0x292b30);
const red = new Color(0xba332d);
const ochre = new Color(0xbc5245);
const pigment = new Color();
function ellipse(x, y, cx, cy, sx, sy, tilt = 0) {
  const dx = x - cx - tilt * (y - cy);
  return 1 - smoothstep((dx / sx) ** 2 + ((y - cy) / sy) ** 2, .62, 1.10);
}

function colorMuscles(group) {
  const position = attributes.getAttribute('position');
  for (let i = 0; i < position.count; i++) {
    const x = position.getX(i), y = position.getY(i), z = position.getZ(i);
    const ax = Math.abs(x);
    const back = 1 - smoothstep(z, -.064, .015);
    const front = smoothstep(z, .045, .094);
    const lats = back * ellipse(ax, y, .117, 1.285, .083, .166, .44);
    const traps = back * ellipse(ax, y, .066, 1.423, .089, .107, .48);
    const chest = front * ellipse(ax, y, .089, 1.386, .104, .059, .55);
    const shoulder = ellipse(ax, y, .223, 1.427, .067, .089, -.70);
    const triceps = (1 - smoothstep(z, .045, .075)) * ellipse(ax, y, .304, 1.342, .055, .090, -.85);
    const biceps = smoothstep(z, .022, .065) * ellipse(ax, y, .297, 1.339, .057, .085, -.76);
    const abs = front * ellipse(ax, y, .035, 1.203, .046, .118, -.12);
    const highlight = {
      pull: Math.max(lats, biceps * .62, traps * .46),
      row: Math.max(lats * .86, traps, biceps * .57),
      transition: Math.max(lats, chest * .68, triceps * .77, shoulder * .54),
      press: Math.max(chest, triceps * .82, shoulder * .49),
      planche: Math.max(shoulder, chest * .69, triceps * .56, abs * .31),
      lever: Math.max(chest * .77, shoulder * .74, abs * .61, triceps * .64),
      balance: Math.max(shoulder, traps * .69, triceps * .76),
    }[group];
    pigment.copy(grayscale);
    // Small low-contrast seams and striations follow the rest mesh.
    const grain = .06 * Math.sin((y * 28 + ax * 21) * 2 * Math.PI) *
      Math.max(lats, chest, shoulder, biceps, triceps);
    pigment.multiplyScalar(1 + grain);
    pigment.lerp(pigment.r > .16 && highlight > .7 ? red : ochre, highlight * .96);
    const garment = 1 - smoothstep(y, .99, .996);
    const hem = smoothstep(y, .748 + (x < 0 ? .002 : 0), .754);
    pigment.lerp(shorts, garment * hem * (1 - smoothstep(ax, .246, .255)));
    if (y > 1.72 && z < .07 + .02 * Math.cos(x * 25)) {
      pigment.lerp(dark, smoothstep(y, 1.72, 1.76) * .36);
    }
    pigment.toArray(paint, i * 3);
  }
  attributes.getAttribute('color').needsUpdate = true;
}

function solid(geometry, color, x, y, z) {
  const object = new THREE.Mesh(geometry, new THREE.MeshStandardMaterial({
    color, roughness: .72, metalness: .1,
  }));
  object.position.set(x, y, z);
  object.castShadow = true;
  object.receiveShadow = true;
  equipment.add(object);
  return object;
}

function drawEquipment(props) {
  for (const object of [...equipment.children]) {
    equipment.remove(object);
    object.geometry.dispose();
    object.material.dispose();
  }
  for (const prop of props) {
    if (prop.type === 'box') {
      solid(new THREE.BoxGeometry(...prop.dimensions), prop.color, ...prop.at);
    } else {
      const rack = prop.length / 2 - .025;
      for (const x of [-rack, rack]) {
        solid(new THREE.BoxGeometry(.045, prop.y, .056), 0xc5ccce, x, prop.y / 2, prop.z);
        solid(new THREE.BoxGeometry(.091, .027, .38), 0xa6b1b2, x, .014, prop.z);
      }
      const pole = solid(new THREE.CylinderGeometry(.020, .020, prop.length, 24), 0x41494c, 0, prop.y, prop.z);
      pole.rotation.z = Math.PI / 2;
    }
  }
}

let currentId;
window.renderFrame = (id, phase) => {
  const pose = movement(id, phase);
  if (currentId !== id) {
    currentId = id;
    const look = style(id);
    colorMuscles(look.muscle);
    const center = new Vector3(...look.center);
    camera.position.copy(center).add(new Vector3(...look.camera));
    camera.lookAt(center);
    camera.top = look.zoom / 2;
    camera.bottom = -camera.top;
    camera.right = camera.top * width / height;
    camera.left = -camera.right;
    camera.updateProjectionMatrix();
    drawEquipment(pose.props);
  }
  setBone('pelvis', pose.hip, pose.rotation);
  setBone('torso', pose.hip, pose.rotation);
  const neck = definitions.get('head').head.clone().sub(origin);
  setBone('head', local(pose, neck.x, neck.y, neck.z), pose.rotation);
  for (const [side, sign] of sides) {
    const arm = limb(pose, side, pose.arms[side], ['UpperArm', 'Forearm', 'Hand'], true);
    const leg = limb(pose, side, pose.legs[side], ['Thigh', 'Shin', 'Foot'], false);
    orientHand(side, sign, pose.arms[side], arm);
    orientFoot(side, pose.legs[side].feet, leg);
  }
  renderer.render(scene, camera);
  return renderer.domElement.toDataURL('image/png').split(',')[1];
};
