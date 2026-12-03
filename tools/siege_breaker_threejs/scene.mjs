// Offline portrait stage. The camera looks along -Z; art coordinates below are
// measured on the 384 px master, from the top-left. Nothing here runs in Godot.
const SIZE = 384;
const STEP = 2;
const BREECH = { x: 194, y: 148, z: 16 };
const DEG = Math.PI / 180;

// Eight individually staged cels. X is positive towards the gunner's back.
// Pitch is in screen space, yaw turns the curved barrel towards the camera.
// The contact cue is the transition to cel 4. Cel 5 carries the recoil peak.
const CELS = [
  { body: 0,   drop: 0,   gun: 0,    lift: 0,   pitch: 0,    yaw: 0,    sleeve: 0,   head: 0,   tail: 0 },
  { body: 1,   drop: 2,   gun: 1.5,  lift: 2.5, pitch: -1.0, yaw: -1.0, sleeve: 0,   head: 1,   tail: -1 },
  { body: -2,  drop: 4,   gun: -3,   lift: 0.5, pitch: 1.8,  yaw: -2.2, sleeve: 0,   head: 3,   tail: 2 },
  { body: -4,  drop: 3,   gun: -5,   lift: -1,  pitch: 2.5,  yaw: -2.8, sleeve: 0,   head: 3,   tail: 4 },
  { body: -3,  drop: 2,   gun: -3.5, lift: -2,  pitch: 3.1,  yaw: -2.0, sleeve: 2.5, head: 2,   tail: 3 },
  { body: 8,   drop: 2.5, gun: 14,   lift: -5,  pitch: 4.5,  yaw: 4.0,  sleeve: 7,   head: -4,  tail: -5 },
  { body: 4,   drop: 4,   gun: 5,    lift: -1,  pitch: 1.8,  yaw: 1.5,  sleeve: 2,   head: -1,  tail: 8 },
  { body: -0.6,drop: 0.6, gun: -0.8, lift: 0.4, pitch: -0.4, yaw: -0.5, sleeve: 0,   head: 0.5, tail: 2 },
];

function ramp(a, b, v) {
  const t = Math.max(0, Math.min(1, (v - a) / (b - a)));
  return t * t * (3 - 2 * t);
}

function lerp(a, b, t) {
  return a + (b - a) * t;
}

function barrelDepth(x, y) {
  // Project the painting onto the visible shell of the tube and its recessed
  // muzzle. Rings change radius along the barrel. At rest the projection maps
  // back to the original ink exactly; during yaw the curved sides move in depth.
  const axis = 134 + (x - 46) * 0.073;
  const muzzle = 1 - ramp(63, 79, x);
  const collar = ramp(108, 116, x) * (1 - ramp(137, 145, x));
  const radius = 25 + 12 * muzzle + 5 * collar;
  const normalY = (y - axis) / radius;
  const shell = radius * Math.sqrt(Math.max(0, 1 - normalY * normalY));
  const faceX = 43 - 0.10 * (y - 134);
  const bore = Math.hypot((x - faceX) / 9, (y - 134) / 31);
  return shell * (0.28 + 0.72 * ramp(0.65, 1.15, bore));
}

function sampleMaster(x, y) {
  // The front hand rides under the forward ring; the trigger fist rides the
  // breech. Across both sleeves the surface gives progressively towards the
  // shoulder, so the grips travel with the cannon without exposing a cut edge.
  const barrelEnd = 1 - ramp(202, 223, x);
  const underGrip = 1 - ramp(172, 210, y);
  const forwardArm = (1 - ramp(135, 188, x)) * (1 - ramp(177, 226, y));
  const triggerHand = (1 - ramp(201, 249, x)) * (1 - ramp(180, 214, y));
  const weapon = Math.max(barrelEnd * underGrip, forwardArm, triggerHand);
  const upperBody = 1 - ramp(167, 345, y);
  const head = ramp(207, 234, x) * (1 - ramp(140, 170, y));
  const scarf = ramp(310, 341, x) * ramp(145, 224, y);
  return { x, y, z: barrelDepth(x, y) * weapon, weapon, upperBody, head, scarf };
}

function placeVertex(point, cel, pitchCos, pitchSin, yawCos, yawSin) {
  const { x, y, z, weapon, upperBody, head, scarf } = point;
  // The knees compress, but both outlines of each boot remain on the ground.
  const bodyX = x + upperBody * cel.body + head * cel.head * 0.55 + scarf * cel.tail;
  const bodyY = y + upperBody * cel.drop + head * cel.head - scarf * cel.tail * 0.22;

  // A short telescoping travel lives forward of the hands: the receiver and
  // support hand recoil as a unit while the muzzle sleeve takes the extra kick.
  const outerSleeve = (1 - ramp(72, 115, x)) * (1 - ramp(159, 176, y));
  const tubeX = x - BREECH.x + outerSleeve * cel.sleeve;
  const tubeY = y - BREECH.y;
  const tubeZ = z - BREECH.z;
  const turnedX = tubeX * yawCos + tubeZ * yawSin;
  const turnedZ = -tubeX * yawSin + tubeZ * yawCos;
  const gunX = BREECH.x + cel.gun + turnedX * pitchCos - tubeY * pitchSin;
  const gunY = BREECH.y + cel.lift + turnedX * pitchSin + tubeY * pitchCos;
  return [
    lerp(bodyX, gunX, weapon),
    SIZE - lerp(bodyY, gunY, weapon),
    lerp(z, BREECH.z + turnedZ, weapon),
  ];
}

export function makeShot(THREE, restTexture) {
  const scene = new THREE.Scene();
  const camera = new THREE.OrthographicCamera(0, SIZE, SIZE, 0, 1, 1200);
  camera.position.z = 600;

  const segments = SIZE / STEP;
  const geometry = new THREE.PlaneGeometry(SIZE, SIZE, segments, segments);
  const position = geometry.getAttribute('position');
  position.setUsage(THREE.DynamicDrawUsage);
  const master = Array.from({ length: position.count }, (_, index) =>
    sampleMaster((index % (segments + 1)) * STEP, Math.floor(index / (segments + 1)) * STEP));
  const material = new THREE.MeshBasicMaterial({
    map: restTexture, transparent: true, depthWrite: false, toneMapped: false,
  });
  const actor = new THREE.Mesh(geometry, material);
  actor.frustumCulled = false;
  scene.add(actor);

  function setPose(index) {
    const cel = CELS[index];
    if (!cel) throw new RangeError('Attack cel must be in the range 0..7');
    const pitch = cel.pitch * DEG;
    const yaw = cel.yaw * DEG;
    const basis = [Math.cos(pitch), Math.sin(pitch), Math.cos(yaw), Math.sin(yaw)];
    for (let i = 0; i < master.length; i++) {
      position.setXYZ(i, ...placeVertex(master[i], cel, ...basis));
    }
    position.needsUpdate = true;
  }
  setPose(0);
  return { scene, camera, setPose };
}
