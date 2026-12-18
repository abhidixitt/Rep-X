import { Vector3, Euler, Quaternion, MathUtils } from 'three';

const { lerp, degToRad, clamp } = MathUtils;
export const v = (x, y, z) => new Vector3(x, y, z);
const Z = v(0, 0, 1);
export const sides = [['left', -1], ['right', 1]];

function torso(x, y, z, pitch = 0, roll = 0) {
  return {
    hip: v(x, y, z),
    rotation: new Quaternion().setFromEuler(
      new Euler(degToRad(pitch), 0, degToRad(roll), 'ZXY')),
    arms: {}, legs: {}, props: [],
  };
}

export const local = (pose, x, y, z) =>
  v(x, y, z).applyQuaternion(pose.rotation).add(pose.hip);

function plantedArms(pose, y, z, kind = 'floor', spread = .222) {
  for (const [side, sign] of sides) {
    pose.arms[side] = {
      at: v(sign * spread, y, z), bend: v(sign * .62, -.24, -1),
      hand: kind,
    };
  }
  return pose;
}

function legs(pose, position, bend, feet = 'toes') {
  for (const [side, sign] of sides) {
    pose.legs[side] = { at: position(sign), bend, feet };
  }
  return pose;
}

function box(pose, x, y, z, width, height, depth, color = 0xbac1c0) {
  pose.props.push({ type: 'box', at: [x, y, z], dimensions: [width, height, depth], color });
}

function bar(pose, z, y, length = 1.45, base = 0) {
  pose.props.push({ type: 'bar', z, y, length, base });
}

function push(id, t) {
  const wall = id === 'wall_pushup';
  const incline = id === 'incline_pushup';
  const knee = id === 'knee_pushup';
  const pitch = wall ? lerp(21, 34, t) : incline ? lerp(32, 52, t)
    : lerp(knee ? 60 : 68, knee ? 81 : 84, t);
  const rad = degToRad(pitch);
  const ankle = wall ? v(0, .075, -.61) : incline ? v(0, .07, -.51) : v(0, .065, knee ? -.72 : -1.02);
  const kneeAt = v(0, .083, -.64);
  const anchor = knee ? kneeAt : ankle;
  const length = knee ? .445 : .885;
  const pose = torso(0, anchor.y + length * Math.cos(rad), anchor.z + length * Math.sin(rad), pitch);
  const surface = wall ? 1.30 : incline ? .69 : 0;
  const wristY = surface + (wall ? -.055 : .045);
  const wristZ = wall ? .40 : incline ? .39 : knee ? .25 : .37;
  plantedArms(pose, wristY, wristZ, wall ? 'wall' : 'floor', .25);
  if (wall) box(pose, 0, .91, .508, .94, 1.82, .12, 0xe1e6e5);
  if (incline) box(pose, 0, .345, .63, .97, .69, .48);
  legs(pose, sign => ankle.clone().setX(sign * .135), Z, wall ? 'flat' : 'toes');
  if (knee) {
    for (const [side, sign] of sides) {
      pose.legs[side].knee = kneeAt.clone().setX(sign * .13);
      pose.legs[side].at = v(sign * .13, .20, -1.08);
    }
  }
  return pose;
}

function row(t) {
  const pitch = lerp(-74, -55, t);
  const foot = v(0, .07, .88);
  const rad = degToRad(pitch);
  const pose = torso(0, foot.y + .88 * Math.cos(rad), foot.z + .88 * Math.sin(rad), pitch);
  const height = .97;
  const z = -.32;
  for (const [side, sign] of sides) {
    pose.arms[side] = { at: v(sign * .28, height - .037, z),
      bend: v(sign * .85, -.9, .45), hand: 'pull' };
  }
  legs(pose, sign => foot.clone().setX(sign * .15), v(0, 1, .12), 'heel');
  bar(pose, z, height, 1.3);
  return pose;
}

function pulling(id, t) {
  const assisted = id === 'assisted_pull_up';
  const negative = id === 'negative_pull_up';
  const support = id === 'muscleup_transition';
  const foundation = id === 'active_hang';
  const transition = support || id === 'muscle_up';
  const high = id === 'high_pull';
  const height = assisted ? 1.91 : support ? 1.04 : 2.23;
  const range = high ? .66 : foundation ? .51 : .54;
  let y = height - 1.025 + range * t;
  let z = lerp(-.045, -.19, t);
  let pitch = -3 - t * 6;
  if (transition) {
    if (support) {
      y = lerp(height - .39, height + .15, t);
      z = lerp(-.20, .12, t);
      pitch = lerp(0, 24 * Math.sin(t * Math.PI), t);
    } else {
      const over = clamp((t - .60) / .24, 0, 1);
      y = height - 1.02 + 1.09 * t;
      z = lerp(-.10 - .18 * Math.sin(over * Math.PI / 2), .13, over);
      pitch = -9 + 33 * Math.sin(over * Math.PI);
    }
  }
  const pose = torso(0, y, z, pitch);
  bar(pose, 0, height);
  if (assisted || support) {
    const platform = assisted ? .48 : .27;
    const footZ = assisted ? -.045 : -.09;
    box(pose, 0, platform / 2, footZ, .62, platform, .60);
    legs(pose, sign => v(sign * .14, platform + .073, footZ), Z, 'flat');
  } else {
    legs(pose, sign => v(sign * .115, y - .79, z - .27), Z, 'point');
    if (negative) box(pose, 0, .43, .37, .56, .86, .54);
  }
  for (const [side, sign] of sides) {
    const over = transition && y > height - .30;
    const gripRoll = transition ? MathUtils.smoothstep(y, height - .37, height - .23) : 0;
    pose.arms[side] = { at: v(sign * .31, height + lerp(-.04, .014, gripRoll), 0),
      bend: v(sign * (over ? .52 : .76), over ? .24 : -.52, -1),
      hand: 'pull', gripRoll };
  }
  return pose;
}

function planche(id, t) {
  const lean = id === 'planche_lean';
  const frog = id === 'frog_stand';
  const tuck = id === 'tuck_planche';
  const straddle = id === 'straddle_planche';
  const setup = id === 'wrist_setup';
  if (setup) {
    const pose = torso(0, .39, -.50 + .105 * t, 69);
    plantedArms(pose, .043, .04, 'floor', .16);
    legs(pose, sign => v(sign * .13, .055, -.70), Z, 'point');
    for (const [side, sign] of sides) pose.legs[side].knee = v(sign * .15, .092, -.30);
    return pose;
  }
  if (frog) {
    const pose = torso(0, .61 + .055 * t, -.48 + .10 * t, 101);
    plantedArms(pose, .041, 0, 'floor', .185);
    for (const [side, sign] of sides) {
      pose.legs[side] = {
        knee: v(sign * .245, .32, -.105),
        at: v(sign * .23, .115 + .19 * t, -.50), feet: 'point',
      };
    }
    return pose;
  }
  const forward = lean ? lerp(.105, .20, t) : lerp(.235, .26, t);
  const shoulderHeight = .071 + Math.sqrt(.545 ** 2 - forward ** 2);
  const pitch = lean ? MathUtils.radToDeg(Math.acos((shoulderHeight - .075) / 1.37)) : 89;
  const angle = degToRad(pitch);
  const pose = torso(0, shoulderHeight - .485 * Math.cos(angle),
    forward - .485 * Math.sin(angle), pitch);
  plantedArms(pose, .046, 0);
  if (lean) {
    legs(pose, sign => v(sign * .12, .075, forward - 1.37 * Math.sin(angle)), Z, 'toes');
  } else if (tuck) {
    const target = pose.hip.clone();
    for (const [side, sign] of sides) {
      pose.legs[side] = { knee: v(sign * .16, target.y - .26, target.z + .32),
        at: v(sign * .145, target.y - .31, target.z - .08), feet: 'point' };
    }
  } else {
    legs(pose, sign => v(sign * (straddle ? .59 : .117),
      pose.hip.y + .024, pose.hip.z - (straddle ? .72 : .89)),
      v(0, .1, 1), 'point');
  }
  return pose;
}

function lever(id, t) {
  const one = id === 'elbow_one_leg';
  const spread = id === 'elbow_straddle' ? .61 : .112;
  const pose = torso(0, lerp(.255, .278, t), -.49, lerp(79, 91, t));
  plantedArms(pose, .044, -.27, 'floor', .145);
  for (const [side, sign] of sides) {
    pose.arms[side].bend = v(sign * .06, .22, -1);
    const bent = one && sign === -1;
    pose.legs[side] = {
      at: v(sign * spread, bent ? .10 : lerp(.085, .285, t), bent ? -1.35 : -.49 - Math.sqrt(.89 ** 2 - (spread - .11) ** 2)),
      bend: bent ? v(0, -.95, -.31) : v(0, -.1, 1), feet: 'point',
    };
  }
  return pose;
}

function handstand(id, t) {
  const wall = id.startsWith('wall_');
  const exit = id === 'handstand_exit';
  const shift = id.endsWith('_shift');
  const one = id.startsWith('one_arm');
  const finger = id === 'one_arm_balance';
  const spread = one ? .53 : shift ? .33 : exit ? .30 : .098;
  const offset = one ? -.204 + .025 * t : shift ? -.12 * t : .01 * t;
  const tilt = one ? 10 : shift ? 6 * t : 0;
  const pose = torso(offset, one ? 1.043 : 1.067,
    wall ? .01 : exit ? -.06 * t : .01 * t,
    wall ? 181 : exit ? lerp(186, 199, t) : lerp(180, 181.8, t), tilt);
  for (const [side, sign] of sides) {
    const free = one && sign > 0;
    pose.arms[side] = {
      at: free && !finger ? v(.36, .43 + .055 * t, .022) :
        v(free ? .31 : sign * .204, free && finger ? .065 : .043, .005),
      bend: v(sign * .54, .13, .75),
      hand: free && !finger ? 'relaxed' : 'floor',
    };
    const ankle = exit ? v(sign * .49, pose.hip.y + (sign === 1 ? .64 - .36 * t : .75 - .22 * t),
      sign === 1 ? -.43 - .27 * t : .29 + .11 * t) :
      v(offset + sign * spread, pose.hip.y + Math.sqrt(.887 ** 2 - (spread - .11) ** 2) - .015,
        wall ? -.175 : .015 - .03 * t);
    pose.legs[side] = { at: ankle, bend: v(0, 0, -1), feet: 'point' };
  }
  if (wall) box(pose, 0, 1.04, -.26, 1.24, 2.08, .095, 0xe1e6e5);
  return pose;
}

const pushKeys = ['push_up', 'pushup', 'wall_pushup', 'incline_pushup', 'knee_pushup'];
const pullKeys = ['pull_up', 'active_hang', 'assisted_pull_up', 'negative_pull_up',
  'high_pull', 'muscleup_transition', 'muscle_up'];
const plancheKeys = ['planche_lean', 'frog_stand', 'tuck_planche', 'straddle_planche',
  'full_planche', 'wrist_setup'];
const leverKeys = ['elbow_lever', 'elbow_straddle', 'elbow_one_leg'];
const handstandKeys = ['freestanding_handstand', 'handstand_exit', 'wall_handstand',
  'wall_shift', 'handstand_shift', 'one_arm_balance', 'one_arm_handstand'];

export function movement(id, phase) {
  const eased = .5 - .5 * Math.cos(phase * Math.PI * 2);
  if (id === 'negative_pull_up') {
    // Hold the bottom before the loop cuts back to the starting position.
    return pulling(id, 1 - MathUtils.smoothstep(phase, .06, .77));
  }
  if (id === 'inverted_row') return row(eased);
  if (pushKeys.includes(id)) return push(id, eased);
  if (pullKeys.includes(id)) return pulling(id, eased);
  if (plancheKeys.includes(id)) return planche(id, eased);
  if (leverKeys.includes(id)) return lever(id, eased);
  if (handstandKeys.includes(id)) return handstand(id, eased);
  throw new Error('No pose for ' + id);
}

export function style(id) {
  if (id === 'inverted_row') return { camera: [-1.7, .78, .64], center: [0,.57,.17], zoom: 2.15, muscle: 'row' };
  if (pullKeys.includes(id)) {
    const low = id === 'muscleup_transition';
    const above = id === 'muscle_up' || low;
    return { camera: [id === 'assisted_pull_up' ? -2.7 : -1.8, .11, -3.2],
      center: [0, low ? 1.04 : above ? 1.66 : 1.37, -.08],
      zoom: low ? 2.14 : above ? 3.15 : 2.66, muscle: above ? 'transition' : 'pull' };
  }
  if (handstandKeys.includes(id)) {
    const wall = id.startsWith('wall_');
    return { camera: wall ? [-2.4, .12, 2.6] : [-1.48, .05, 2.9],
      center: [0,1.07,0], zoom: 2.32, muscle: 'balance' };
  }
  if (id === 'wall_pushup') return { camera: [-3.6,.32,-.72], center: [0,.92,-.05], zoom: 2.12, muscle: 'press' };
  if (pushKeys.includes(id)) {
    const incline = id === 'incline_pushup';
    return { camera: [-3.5,.44,1.7], center: [0, incline ? .58 : .36, incline ? .09 : -.19],
      zoom: incline ? 2.04 : 1.85, muscle: 'press' };
  }
  if (leverKeys.includes(id)) return { camera: [-3.1,.6,1.35], center: [0,.46,-.47], zoom: 2.02, muscle: 'lever' };
  return { camera: [-3.25,.66,1.42], center: [0,.45,-.26], zoom: 1.83, muscle: 'planche' };
}
