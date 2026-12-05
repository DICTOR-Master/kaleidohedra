// The Penta-die film (DICTO 6 Dec 2026): the Penta-die's #126 heptahedra building up and growing in shells, rendered frame by frame
// (no clock: window.renderFrame(f) draws frame f and returns it as a PNG data URL). With Claude (Anthropic).
// Pieces (data.json, from the app's study recipes): the body (360, recipe order), its flips (360), shells 1-3 (each body piece moved by
// a sum of n of its three shell vectors; 1080, 2160, 3600) and, when ?shellflips=1, the flips of the shell pieces (each body flip moved
// the same way). Colours: the app's true-contact face colours. Query: ?shellflips=0|1&w=1920&h=1080.
import * as THREE from 'three';

const Q = new URLSearchParams(location.search);
const W = +(Q.get('w') ?? 1920), H = +(Q.get('h') ?? 1080), SHELL_FLIPS = Q.get('shellflips') === '1';
export const FPS = 30, T_END = 110;

// ---------- timeline (seconds) ----------
// Story time s(t): the pieces depend on s only; s = t except the reversal (85-96 s real): back 7 s of story, hold, forward again.
const REV = { t0: 85, back: 5, hold: 1, fwd: 5, speed: 1.4 };
function story(t) {
  const a = REV.t0, b = a + REV.back, c = b + REV.hold, d = c + REV.fwd, low = a - REV.back * REV.speed;
  if (t < a) return t;
  if (t < b) return a - (t - a) * REV.speed;
  if (t < c) return low;
  if (t < d) return low + (t - c) * REV.speed;
  return t - (d - a);
}
// passages (story seconds): the windows in which pieces arrive
const P = {
  first: [2.0, 5.0], ring: [6.2, 8.3], body: [9.2, 26.0], flips: [31.0, 37.0],
  shells: [[38.5, 51.0], [59.0, 70.0], [74.5, 84.5]],
};
const TURNS = [[26.5, 31], [51.5, 59], [70.5, 74.5], [96, T_END]]; // faster orbit (real seconds)

// ---------- helpers ----------
function rng(seed) { return () => { seed |= 0; seed = (seed + 0x6d2b79f5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const clamp01 = (x) => Math.min(1, Math.max(0, x));
const smooth = (a, b, x) => { const u = clamp01((x - a) / (b - a)); return u * u * (3 - 2 * u); };
const easeOut = (u) => 1 - Math.pow(1 - u, 3);
const lerp = (a, b, u) => a + (b - a) * u;

// ---------- scene ----------
const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(1); renderer.setSize(W, H); renderer.setClearColor(0x000000, 1); renderer.autoClear = false;
document.body.appendChild(renderer.domElement);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(35, W / H, 0.05, 1000);
scene.add(camera);
scene.add(new THREE.HemisphereLight(0xffffff, 0x303038, 1.25));
const key = new THREE.DirectionalLight(0xffffff, 2.3); key.position.set(-4, 5, 6); camera.add(key); key.target.position.set(0, 0, -10); camera.add(key.target);
const fill = new THREE.DirectionalLight(0xf2f4ff, 0.7); fill.position.set(5, -2, 3); camera.add(fill); fill.target.position.set(0, 0, -10); camera.add(fill.target);
const group = new THREE.Group(); scene.add(group);

// solid faces with crisp thin dark edges, drawn in the face shader (each face a fan from its centre; edgeD = 0 on the face's own
// edges, 1 at its centre; the line is ~1.5 px wide on screen at any distance)
function material() {
  const m = new THREE.MeshStandardMaterial({ vertexColors: true, flatShading: true, roughness: 0.62, metalness: 0.04 });
  m.onBeforeCompile = (sh) => {
    sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nattribute float edgeD;\nvarying float vEdgeD;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvEdgeD = edgeD;');
    sh.fragmentShader = sh.fragmentShader.replace('#include <common>', '#include <common>\nvarying float vEdgeD;')
      .replace('#include <color_fragment>', '#include <color_fragment>\n{ float px = vEdgeD / max(fwidth(vEdgeD), 1e-6); float line = 1.0 - smoothstep(0.75, 1.75, px); diffuseColor.rgb = mix(diffuseColor.rgb, vec3(0.03, 0.03, 0.035), 0.92 * line); }');
  };
  return m;
}
function geometryOf(shape) {
  const pos = [], col = [], ed = [], c = new THREE.Color();
  shape.faces.forEach((f, fi) => {
    const V = f.map((i) => shape.vertices[i]), m = V.reduce((s, v) => s.map((x, k) => x + v[k] / V.length), [0, 0, 0]);
    c.setHex(shape.colours[fi]);
    for (let i = 0; i < V.length; i++) {
      for (const [p, e] of [[m, 1], [V[i], 0], [V[(i + 1) % V.length], 0]]) { pos.push(...p); col.push(c.r, c.g, c.b); ed.push(e); }
    }
  });
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
  g.setAttribute('edgeD', new THREE.Float32BufferAttribute(ed, 1));
  g.computeVertexNormals();
  return g;
}

// ---------- star flecks: soft points and small five-pointed stars in many soft colours, slowly drifting and twinkling ----------
const starScene = new THREE.Scene(), starCam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
{
  const R = rng(20261206), N = 520, pos = [], col = [], size = [], ph = [], kind = [], c = new THREE.Color();
  for (let i = 0; i < N; i++) {
    const star = i < 48;
    pos.push(R() * 2 - 1, R() * 2 - 1, 0);
    c.setHSL(R(), 0.35 + 0.4 * R(), 0.7 + 0.16 * R()); col.push(c.r, c.g, c.b);
    size.push(star ? 7 + 6 * R() : 1.6 + 2.4 * R() * R());
    ph.push(R() * 6.283, 0.4 + 1.2 * R(), R() * 6.283); kind.push(star ? 1 : 0);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
  g.setAttribute('size', new THREE.Float32BufferAttribute(size, 1));
  g.setAttribute('phase', new THREE.Float32BufferAttribute(ph, 3));
  g.setAttribute('kind', new THREE.Float32BufferAttribute(kind, 1));
  const m = new THREE.ShaderMaterial({
    uniforms: { time: { value: 0 }, aspect: { value: W / H } }, transparent: true, depthTest: false, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `attribute vec3 color; attribute float size; attribute vec3 phase; attribute float kind; uniform float time; uniform float aspect;
      varying vec3 vC; varying float vK; varying float vRot; varying float vA;
      void main() {
        vec2 p = position.xy + vec2(0.0045, 0.0012) * time;               // very slow drift
        p = mod(p + 1.0, 2.0) - 1.0;
        gl_Position = vec4(p, 0.0, 1.0);
        gl_PointSize = size;
        vC = color; vK = kind; vRot = phase.z + 0.03 * time;
        vA = 0.55 + 0.45 * sin(phase.x + phase.y * time);                  // twinkle
      }`,
    fragmentShader: `varying vec3 vC; varying float vK; varying float vRot; varying float vA;
      void main() {
        vec2 q = gl_PointCoord * 2.0 - 1.0; float r = length(q); float a;
        if (vK < 0.5) { a = 1.35 * exp(-r * r * 3.2); }
        else {
          float ang = atan(q.y, q.x) + vRot;
          float rr = 0.34 + 0.56 * pow(0.5 + 0.5 * cos(5.0 * ang), 2.2);      // five points
          a = smoothstep(rr + 0.08, rr - 0.08, r) * 0.9 + 0.25 * exp(-r * r * 6.0);
        }
        if (a < 0.003) discard;
        gl_FragColor = vec4(vC * a * vA, 1.0);
      }`,
  });
  starScene.add(new THREE.Points(g, m));
  starScene.userData.mat = m;
}

// ---------- pieces and their schedule ----------
const data = await (await fetch('./data.json')).json();
const KINDS = Object.keys(data.shapes);
const v3 = (a) => new THREE.Vector3(...a);
const items = []; // {kind, p, q, from, q0, s0, t0, t1}
const R = rng(5);
const spinQ = (q, ang) => { const ax = new THREE.Vector3(R() - 0.5, R() - 0.5, R() - 0.5).normalize(); return q.clone().multiply(new THREE.Quaternion().setFromAxisAngle(ax, ang)); };
function add(kind, p, q, t1, dur, { from = null, off = 1.2, spin = 0.5, s0 = 0 } = {}) {
  const P3 = v3(p), Qf = new THREE.Quaternion(...q), u = P3.clone().normalize();
  items.push({ kind, p: P3, q: Qf, from: from ? from.clone() : P3.clone().addScaledVector(u, off), q0: spinQ(Qf, spin), s0, t0: t1 - dur, t1 });
}
const body = data.body, flips = data.flips;
add(body[0].k, body[0].p, body[0].q, P.first[1], P.first[1] - P.first[0], { off: 1.4, spin: 1.1 });
for (let i = 1; i < 5; i++) add(body[i].k, body[i].p, body[i].q, lerp(P.ring[0], P.ring[1], (i - 1) / 3), 1.4, { off: 1.3, spin: 0.9 });
for (let i = 5; i < 360; i++) { const u = (i - 4) / 355; add(body[i].k, body[i].p, body[i].q, P.body[0] + (P.body[1] - P.body[0]) * Math.sqrt(u), lerp(1.1, 0.45, u), { off: lerp(1.2, 0.9, u), spin: 0.6 }); }
// flips burst out of their pieces (start inside the piece, small, and grow outward into place), as rays
for (let i = 0; i < 360; i++) add(flips[i].k, flips[i].p, flips[i].q, P.flips[0] + (P.flips[1] - P.flips[0]) * Math.pow(i / 359, 0.8), 0.9, { from: v3(body[i].p), spin: 0.25, s0: 0.15 });
// shells: shell n = each body piece (and its flip) moved by a_i + ... (a multiset of n of its three vectors), a wave across the sphere
const u0 = v3(body[0].p).normalize();
const multisets = (n) => { const out = []; for (let i = 0; i <= n; i++) for (let j = 0; j <= n - i; j++) out.push([i, j, n - i - j]); return out; };
const shellRadius = [];
P.shells.forEach(([T0, T1], si) => {
  const n = si + 1, list = [];
  body.forEach((b, bi) => multisets(n).forEach((m) => {
    const d = [0, 1, 2].map((k) => m[0] * b.a[0][k] + m[1] * b.a[1][k] + m[2] * b.a[2][k]);
    const p = b.p.map((x, k) => x + d[k]), u = v3(p).normalize();
    list.push({ bi, d, p, key: Math.acos(Math.max(-1, Math.min(1, u.dot(u0)))) + 0.08 * R() });
  }));
  list.sort((a, b) => a.key - b.key);
  const dur = [0.8, 0.7, 0.6][si];
  list.forEach((e, r) => {
    const t1 = T0 + dur + (T1 - T0 - dur - (SHELL_FLIPS ? 0.4 : 0)) * Math.pow(r / (list.length - 1), 0.9);
    add(body[e.bi].k, e.p, body[e.bi].q, t1, dur, { off: 1.5, spin: 0.5 });
    if (SHELL_FLIPS) { const f = flips[e.bi], fp = f.p.map((x, k) => x + e.d[k]); add(f.k, fp, f.q, t1 + 0.35, 0.7, { from: v3(e.p), spin: 0.2, s0: 0.15 }); }
  });
});
// the reach of each passage: the farthest corner of any piece placed by its end
const reachOf = (it) => Math.max(...data.shapes[it.kind].vertices.map((v) => v3(v).applyQuaternion(it.q).add(it.p).length()));
items.forEach((it) => { it.reach = reachOf(it); });
const reach = (tEnd) => Math.max(...items.filter((it) => it.t1 <= tEnd + 1e-9).map((it) => it.reach));
const rBody = reach(P.body[1]), rFlip = reach(P.flips[1]);
P.shells.forEach(([, T1]) => shellRadius.push(reach(T1 + 0.5)));

const meshes = {}, byKind = {};
for (const k of KINDS) { byKind[k] = items.filter((it) => it.kind === k); const m = new THREE.InstancedMesh(geometryOf(data.shapes[k]), material(), byKind[k].length); m.frustumCulled = false; meshes[k] = m; group.add(m); }
group.quaternion.setFromUnitVectors(u0, new THREE.Vector3(0, 0, 1)); // the first piece faces the camera's start
group.updateMatrixWorld();

// ---------- camera ----------
const tanHalf = Math.tan(THREE.MathUtils.degToRad(17.5));
const fit = (r) => r / (0.9 * tanHalf);
const DIST = [[0, 3.0], [5, 3.4], [9, 5.2], [12, fit(rBody)], [26, fit(rBody)], [30.5, fit(rFlip)],
  [37, fit(rFlip)], [42, fit(shellRadius[0])], [59, fit(shellRadius[0]) * 1.02], [63, fit(shellRadius[1])], [74.5, fit(shellRadius[1])], [78, fit(shellRadius[2])], [T_END, fit(shellRadius[2]) * 1.12]];
const distLin = (t) => { for (let i = 1; i < DIST.length; i++) if (t <= DIST[i][0]) return lerp(DIST[i - 1][1], DIST[i][1], (t - DIST[i - 1][0]) / (DIST[i][0] - DIST[i - 1][0])); return DIST.at(-1)[1]; };
const dist = (t) => { let s = 0; for (let k = -20; k <= 20; k++) s += distLin(Math.max(0, t + k * 0.12)); return s / 41; };
const omega = (t) => 0.09 + 0.17 * Math.max(...TURNS.map(([a, b]) => smooth(a - 1.5, a + 1.5, t) * (1 - smooth(b - 1.5, b + 1.5, t))));
const NF = Math.round(T_END * FPS), theta = new Float64Array(NF + 1);
for (let f = 1; f <= NF; f++) theta[f] = theta[f - 1] + omega((f - 0.5) / FPS) / FPS;
const firstWorld = v3(body[0].p).applyQuaternion(group.quaternion);
function placeCamera(f) {
  const t = f / FPS, th = theta[Math.min(f, NF)], el = 0.28 + 0.12 * Math.sin((2 * Math.PI * t) / 75), d = dist(t);
  const target = firstWorld.clone().multiplyScalar(1 - smooth(4, 16, t));
  camera.position.set(target.x + d * Math.cos(el) * Math.sin(th), target.y + d * Math.sin(el), target.z + d * Math.cos(el) * Math.cos(th));
  camera.lookAt(target);
}

// ---------- one frame ----------
const M = new THREE.Matrix4(), S = new THREE.Vector3(), Pv = new THREE.Vector3(), Qv = new THREE.Quaternion(), ZERO = new THREE.Matrix4().makeScale(0, 0, 0);
function update(s) {
  for (const k of KINDS) {
    const L = byKind[k], mesh = meshes[k];
    for (let i = 0; i < L.length; i++) {
      const it = L[i];
      if (s <= it.t0) { mesh.setMatrixAt(i, ZERO); continue; }
      const u = clamp01((s - it.t0) / (it.t1 - it.t0)), e = easeOut(u);
      Pv.lerpVectors(it.from, it.p, e); Qv.slerpQuaternions(it.q0, it.q, e);
      const sc = it.s0 ? lerp(it.s0, 1, e) : smooth(0, 0.35, u);
      S.set(sc, sc, sc); M.compose(Pv, Qv, S); mesh.setMatrixAt(i, M);
    }
    mesh.instanceMatrix.needsUpdate = true;
  }
}
window.FILM = { frames: NF, pieces: items.length, shellFlips: SHELL_FLIPS, radii: { rBody, rFlip, shells: shellRadius } };
window.renderFrame = (f) => {
  const t = f / FPS;
  update(story(t)); placeCamera(f);
  starScene.userData.mat.uniforms.time.value = t;
  renderer.clear(); renderer.render(starScene, starCam); renderer.clearDepth(); renderer.render(scene, camera);
  return renderer.domElement.toDataURL('image/png');
};
window.FILM_READY = true;
