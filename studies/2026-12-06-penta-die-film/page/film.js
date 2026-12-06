// The Penta-die film (DICTO 6 Dec 2026): the Penta-die's #126 heptahedra building up and growing in shells, rendered frame by frame
// (no clock: window.renderFrame(f) draws frame f and returns it as a PNG data URL). With Claude (Anthropic).
// v2 (DICTO: "why wasn't it translucent like the beautiful pictures I sent"; "it's a video, it should show the most beautiful glow"):
// the pieces are luminous glass (additive, see-through, light edges, bloom), and a closing passage adds the shell-4 copies, which
// close the skin as far as whole pieces can (studies/2026-12-05-penta-die-heptahedra, penta_cap.py).
// Pieces (data.json, from the app's study recipes): the body (360, recipe order), its flips (360), shells 1-3 (each body piece moved by
// a sum of n of its three shell vectors; 1080, 2160, 3600) and, when ?shellflips=1, the flips of the shell pieces (each body flip moved
// the same way). Colours: the app's true-contact face colours. Query: ?shellflips=0|1&w=1920&h=1080.
import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';

const Q = new URLSearchParams(location.search);
const W = +(Q.get('w') ?? 1920), H = +(Q.get('h') ?? 1080), SHELL_FLIPS = Q.get('shellflips') === '1';
export const FPS = 30, T_END = 120;   // the forward film; the delivered loop is it followed by its frames in reverse (240 s)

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
// v4 loop (DICTO: "needs to loop"; "it's alright to mix different ways, and then run the film backwards to loop"): the delivered film is
// this forward film (0-120 s) followed by the same frames in reverse (a palindrome, 240 s). Both turning points are held moments: the
// start is stars only until the first piece flies in at 2 s, the end a close, slow look at the closed skin; the camera's turning,
// rise and zoom and the stars' drift all come to rest at both ends (zero speed), so the reversal of motion does not jerk.
const ease = (t) => smooth(0, 4, t) * (1 - smooth(T_END - 4, T_END, t));   // 0 at both ends
// passages (story seconds): the windows in which pieces arrive
const P = {
  first: [2.0, 5.0], ring: [6.2, 8.3], body: [9.2, 26.0], flips: [31.0, 37.0],
  shells: [[38.5, 51.0], [59.0, 70.0], [74.5, 84.5]],
  cap: [86.5, 97.0], // story seconds = real 97.5-108: the shell-4 copies close the skin
};
const TURNS = [[26.5, 31], [51.5, 59], [70.5, 74.5]]; // faster orbit (real seconds)
const HOLD = [108, T_END + 2];   // a closer, slower look at the closed skin, to the end

// ---------- helpers ----------
function rng(seed) { return () => { seed |= 0; seed = (seed + 0x6d2b79f5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const clamp01 = (x) => Math.min(1, Math.max(0, x));
const smooth = (a, b, x) => { const u = clamp01((x - a) / (b - a)); return u * u * (3 - 2 * u); };
const easeOut = (u) => 1 - Math.pow(1 - u, 3);
const lerp = (a, b, u) => a + (b - a) * u;

// ---------- scene ----------
const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(1); renderer.setSize(W, H); renderer.setClearColor(0x000000, 1);
renderer.toneMapping = THREE.NoToneMapping; renderer.toneMappingExposure = 1.0;
document.body.appendChild(renderer.domElement);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(35, W / H, 0.05, 1000);
scene.add(camera);
const group = new THREE.Group(); scene.add(group);

// All pieces are drawn as ONE instanced mesh, sorted far to near every frame, so the see-through layers blend in depth order. Each of
// the six kinds has 30 fan triangles (3 triangles, 3 pentagons, 1 hexagon), so one 90-vertex template serves all: a vertex fetches its
// position and colour from the kind's row of a small float texture (KIND_TEX), the kind index being a per-instance attribute.
// luminous glass (as the app draws a recipe's built pieces, see-through at opacity 0.4 with no depth writes, but glowing):
// each face is drawn in its true-contact colour as light (unlit, HDR, brighter where seen edge-on, like light caught in glass) at
// opacity 0.4 over what lies behind, so the inner structure shows through as a radiant star; a thin light edge line in the face
// shader (each face a fan from its centre; edgeD = 0 on the face's own edges, 1 at its centre; about 1.5 px at any distance) instead
// of dark outlines; bloom (below) spreads a soft glow round the bright faces and edges.
const KIND_TEX = { value: null };
const VERT = `uniform sampler2D kindTex; attribute float vid; attribute float edgeD; attribute float kindI; varying vec3 vC; varying float vE; varying vec3 vW;
  void main() {
    int k = int(kindI + 0.5), v = int(vid + 0.5);
    vec3 p = texelFetch(kindTex, ivec2(v, 2 * k), 0).xyz; vC = texelFetch(kindTex, ivec2(v, 2 * k + 1), 0).rgb; vE = edgeD;
    vec4 wp = modelMatrix * instanceMatrix * vec4(p, 1.0); vW = wp.xyz;
    gl_Position = projectionMatrix * viewMatrix * wp;
  }`;
const GLOW = { alpha: { value: 0.4 }, emis: { value: 1.1 }, rim: { value: 0.35 }, edge: { value: 0 }, edgeA: { value: 0.7 }, sat: { value: 1.0 }, tint: { value: 0 }, edgeK: { value: 1 }, light: { value: new THREE.Vector3(0, 1, 0) } };
function material() {
  return new THREE.ShaderMaterial({
    uniforms: { uAlpha: GLOW.alpha, uEmis: GLOW.emis, uRim: GLOW.rim, uEdge: GLOW.edge, uEdgeA: GLOW.edgeA, uSat: GLOW.sat, uTint: GLOW.tint, uEdgeK: GLOW.edgeK, uLight: GLOW.light, kindTex: KIND_TEX },
    transparent: true, depthWrite: false, depthTest: false, side: THREE.DoubleSide,
    vertexShader: VERT,
    fragmentShader: `uniform vec3 uLight; uniform float uAlpha; uniform float uEmis; uniform float uRim; uniform float uEdge; uniform float uEdgeA; uniform float uSat; uniform float uTint; uniform float uEdgeK;
      varying vec3 vC; varying float vE; varying vec3 vW;
      void main() {
        vec3 n = normalize(cross(dFdx(vW), dFdy(vW)));
        vec3 vv = normalize(cameraPosition - vW); if (dot(n, vv) < 0.0) n = -n;
        float fr = pow(1.0 - dot(n, vv), 2.0);
        float lam = (0.5 + 1.2 * max(dot(n, uLight), 0.0)) / 3.14159;   // the app's lights: ambient 0.5 + camera-borne 1.2
        float px = vE / max(fwidth(vE), 1e-6); float line = 1.0 - smoothstep(0.6, 1.7, px);
        float l = dot(vC, vec3(0.2126, 0.7152, 0.0722)); vec3 c = max(mix(vec3(l), vC, uSat), 0.0);   // saturated
        vec3 face = c * uEmis * (lam + uRim * fr), edge = mix(c, vec3(1.0), uTint) * uEdge + vec3(0.0036, 0.0060, 0.0144);   // + the app's edge colour 0x0b1220
        line *= uEdgeK;
        gl_FragColor = vec4(mix(face, edge, line), mix(uAlpha, uEdgeA, line));
      }`,
  });
}
// the light: the same pieces once more, added as light (additive): faint faces and brighter edges. Where many layers lie behind one
// another their light adds up, so the dense inside shines as a radiant star; the strength goes as 1 / (pieces built), so the lone
// piece and the full ball shine alike without burning out (as 1 / built^0.7: outer shells spread their light over more screen).
const LIGHT = { face: { value: 0 }, edge: { value: 0 } };
function lightMaterial() {
  return new THREE.ShaderMaterial({
    uniforms: { uFace: LIGHT.face, uEdge: LIGHT.edge, uSat: GLOW.sat, uEdgeK: GLOW.edgeK, kindTex: KIND_TEX },
    transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, depthTest: false, side: THREE.DoubleSide,
    vertexShader: VERT,
    fragmentShader: `uniform float uFace; uniform float uEdge; uniform float uSat; uniform float uEdgeK; varying vec3 vC; varying float vE; varying vec3 vW;
      void main() {
        float px = vE / max(fwidth(vE), 1e-6); float line = 1.0 - smoothstep(0.6, 1.7, px);
        float l = dot(vC, vec3(0.2126, 0.7152, 0.0722)); vec3 c = max(mix(vec3(l), vC, uSat), 0.0);
        gl_FragColor = vec4(c * (uFace + uEdge * line * max(uEdgeK, 0.5)), 1.0);
      }`,
  });
}
// the kinds' fan triangles into KIND_TEX (row 2k: positions, row 2k+1: linear colours) and the shared 90-vertex template
function buildKinds(KINDS) {
  const NV = 90, buf = new Float32Array(NV * 2 * KINDS.length * 4), c = new THREE.Color();
  KINDS.forEach((k, ki) => {
    const shape = data.shapes[k]; let v = 0;
    shape.faces.forEach((f, fi) => {
      const V = f.map((i) => shape.vertices[i]), m = V.reduce((s, w) => s.map((x, j) => x + w[j] / V.length), [0, 0, 0]);
      c.setHex(shape.colours[fi]);
      for (let i = 0; i < V.length; i++) for (const p of [m, V[i], V[(i + 1) % V.length]]) {
        buf.set([...p, 1], ((2 * ki) * NV + v) * 4); buf.set([c.r, c.g, c.b, 1], ((2 * ki + 1) * NV + v) * 4); v++;
      }
    });
    if (v !== NV) throw new Error(`kind ${k}: ${v} fan vertices, expected ${NV}`);
  });
  const tex = new THREE.DataTexture(buf, NV, 2 * KINDS.length, THREE.RGBAFormat, THREE.FloatType);
  tex.minFilter = tex.magFilter = THREE.NearestFilter; tex.needsUpdate = true; KIND_TEX.value = tex;
  const g = new THREE.InstancedBufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(new Float32Array(NV * 3), 3)); // unused (positions from the texture)
  g.setAttribute('vid', new THREE.Float32BufferAttribute(Float32Array.from({ length: NV }, (_, i) => i), 1));
  g.setAttribute('edgeD', new THREE.Float32BufferAttribute(Float32Array.from({ length: NV }, (_, i) => (i % 3 === 0 ? 1 : 0)), 1));
  return g;
}

// ---------- star flecks: soft points and small five-pointed stars in many soft colours, slowly drifting and twinkling ----------
const starScene = { userData: {} };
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
    uniforms: { time: { value: 0 }, aspect: { value: W / H }, period: { value: T_END } }, transparent: true, depthTest: false, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `attribute vec3 color; attribute float size; attribute vec3 phase; attribute float kind; uniform float time; uniform float aspect; uniform float period;
      varying vec3 vC; varying float vK; varying float vRot; varying float vA;
      void main() {
        vec2 p = position.xy + vec2(0.0045, 0.0012) * period * 0.5 * (1.0 - cos(3.1415927 * time / period)) / 3.1415927;   // very slow drift, at rest at both ends
        p = mod(p + 1.0, 2.0) - 1.0;
        gl_Position = vec4(p, 0.0, 1.0);
        gl_PointSize = size;
        vC = color; vK = kind; vRot = phase.z + 0.6 * (1.0 - cos(3.1415927 * time / period));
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
        gl_FragColor = vec4(pow(vC * a * vA, vec3(2.2)), 1.0);   // linear (the output pass turns it back to sRGB)
      }`,
  });
  const pts = new THREE.Points(g, m); pts.frustumCulled = false; pts.renderOrder = -1; scene.add(pts);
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
// the closing passage (DICTO: "why didn't it cap completely on the last cycle"): the shell-4 copies only, no flips. They fill the
// windows between the shell-3 flips: the skin is then closed up to level 5 (the die scaled by 10/3) and nearly closed to level 5.5,
// with only the tips of the shell-3 flips standing out to level 6. No ending with whole pieces closes flat (penta_cap.py, README).
{
  const [T0, T1] = P.cap, list = [];
  body.forEach((b, bi) => multisets(4).forEach((m) => {
    const d = [0, 1, 2].map((k) => m[0] * b.a[0][k] + m[1] * b.a[1][k] + m[2] * b.a[2][k]);
    const p = b.p.map((x, k) => x + d[k]), u = v3(p).normalize();
    list.push({ bi, p, key: Math.acos(Math.max(-1, Math.min(1, u.dot(u0)))) + 0.08 * R() });
  }));
  list.sort((a, b) => a.key - b.key);
  const dur = 0.6;
  list.forEach((e, r) => add(body[e.bi].k, e.p, body[e.bi].q, T0 + dur + (T1 - T0 - dur) * Math.pow(r / (list.length - 1), 0.9), dur, { off: 1.5, spin: 0.5 }));
}
// the reach of each passage: the farthest corner of any piece placed by its end
const reachOf = (it) => Math.max(...data.shapes[it.kind].vertices.map((v) => v3(v).applyQuaternion(it.q).add(it.p).length()));
items.forEach((it) => { it.reach = reachOf(it); });
const reach = (tEnd) => Math.max(...items.filter((it) => it.t1 <= tEnd + 1e-9).map((it) => it.reach));
const rBody = reach(P.body[1]), rFlip = reach(P.flips[1]);
P.shells.forEach(([, T1]) => shellRadius.push(reach(T1 + 0.5)));

const tmpl = buildKinds(KINDS), kindAttr = new THREE.InstancedBufferAttribute(new Float32Array(items.length), 1);
kindAttr.setUsage(THREE.DynamicDrawUsage); tmpl.setAttribute('kindI', kindAttr);
items.forEach((it) => { it.ki = KINDS.indexOf(it.kind); });
const glass = new THREE.InstancedMesh(tmpl, material(), items.length); glass.frustumCulled = false; group.add(glass);
const light = new THREE.InstancedMesh(tmpl, lightMaterial(), items.length); light.instanceMatrix = glass.instanceMatrix; light.frustumCulled = false; light.renderOrder = 1; group.add(light);
group.quaternion.setFromUnitVectors(u0, new THREE.Vector3(0, 0, 1)); // the first piece faces the camera's start
group.updateMatrixWorld();

// ---------- camera ----------
const tanHalf = Math.tan(THREE.MathUtils.degToRad(17.5));
const fit = (r) => r / (0.9 * tanHalf);
const f3 = fit(shellRadius[2]);
const DIST = [[0, 3.0], [5, 3.4], [9, 5.2], [12, fit(rBody)], [26, fit(rBody)], [30.5, fit(rFlip)],
  [37, fit(rFlip)], [42, fit(shellRadius[0])], [59, fit(shellRadius[0]) * 1.02], [63, fit(shellRadius[1])], [74.5, fit(shellRadius[1])], [78, f3], [96, f3 * 1.06],
  [107, f3 * 1.06], [112, f3 * 0.85], [T_END, f3 * 0.84]];
const mirror = (t) => (t < 0 ? -t : t > T_END ? 2 * T_END - t : t);   // the smoothing reflects at both ends: zoom at rest there
const distLin = (t0) => { const t = mirror(t0); for (let i = 1; i < DIST.length; i++) if (t <= DIST[i][0]) return lerp(DIST[i - 1][1], DIST[i][1], (t - DIST[i - 1][0]) / (DIST[i][0] - DIST[i - 1][0])); return DIST.at(-1)[1]; };
const dist = (t) => { let s = 0; for (let k = -20; k <= 20; k++) s += distLin(t + k * 0.12); return s / 41; };
const omega = (t) => ease(t) * (0.09 + 0.17 * Math.max(...TURNS.map(([a, b]) => smooth(a - 1.5, a + 1.5, t) * (1 - smooth(b - 1.5, b + 1.5, t))))
  - 0.05 * smooth(HOLD[0] - 1.5, HOLD[0] + 1.5, t) * (1 - smooth(HOLD[1] - 1.5, HOLD[1] + 1.5, t)));
const NF = Math.round(T_END * FPS), theta = new Float64Array(NF + 1);
for (let f = 1; f <= NF; f++) theta[f] = theta[f - 1] + omega((f - 0.5) / FPS) / FPS;
const firstWorld = v3(body[0].p).applyQuaternion(group.quaternion);
function placeCamera(f) {
  const t = f / FPS, th = theta[Math.min(f, NF)], el = 0.3 - 0.1 * Math.cos((4 * Math.PI * t) / T_END), d = dist(t);
  const target = firstWorld.clone().multiplyScalar(1 - smooth(4, 16, t));
  camera.position.set(target.x + d * Math.cos(el) * Math.sin(th), target.y + d * Math.sin(el), target.z + d * Math.cos(el) * Math.cos(th));
  camera.lookAt(target);
}

// ---------- one frame ----------
const M = new THREE.Matrix4(), S = new THREE.Vector3(), Qv = new THREE.Quaternion();
items.forEach((it) => { it.cur = new THREE.Vector3(); it.u = 0; it.e = 0; });
let built = 0;
function update(s) {
  built = 0;
  const vis = [];
  for (const it of items) {
    if (s <= it.t0) continue;
    it.u = clamp01((s - it.t0) / (it.t1 - it.t0)); it.e = easeOut(it.u); built += it.u;
    it.cur.lerpVectors(it.from, it.p, it.e); vis.push(it);
  }
  // far to near from the camera (in the group's frame), so the see-through layers blend in depth order
  const cam = group.worldToLocal(camera.position.clone());
  for (const it of vis) it.d2 = it.cur.distanceToSquared(cam);
  vis.sort((a, b) => b.d2 - a.d2);
  vis.forEach((it, i) => {
    Qv.slerpQuaternions(it.q0, it.q, it.e);
    const sc = it.s0 ? lerp(it.s0, 1, it.e) : smooth(0, 0.35, it.u);
    S.set(sc, sc, sc); M.compose(it.cur, Qv, S); glass.setMatrixAt(i, M); kindAttr.array[i] = it.ki;
  });
  glass.count = light.count = vis.length;
  glass.instanceMatrix.needsUpdate = true; kindAttr.needsUpdate = true;
}
const composer = new EffectComposer(renderer);
composer.setPixelRatio(1); composer.setSize(W, H);
composer.addPass(new RenderPass(scene, camera));
for (const k of ['alpha', 'emis', 'rim', 'edge', 'edgeA', 'sat', 'tint']) if (Q.get(k)) GLOW[k].value = +Q.get(k); // pilot overrides
const bloom = new UnrealBloomPass(new THREE.Vector2(W, H), +(Q.get('bloom') ?? 0.15), +(Q.get('radius') ?? 0.4), +(Q.get('thr') ?? 0.9)); if (Q.get('bloom') !== '0') composer.addPass(bloom);
composer.addPass(new OutputPass());
window.FILM = { frames: NF, pieces: items.length, shellFlips: SHELL_FLIPS, radii: { rBody, rFlip, shells: shellRadius } };
window.renderFrame = (f) => {
  const t = f / FPS;
  placeCamera(f); camera.updateMatrixWorld(); update(story(t));
  GLOW.light.value.set(0.25, 0.75, 0.6).normalize().applyQuaternion(camera.quaternion); // world frame (vW, n are world)
  const nb = Math.max(1, built); LIGHT.edge.value = Math.min(0.01, +(Q.get('le') ?? 0.25) / Math.pow(nb, 0.7)); LIGHT.face.value = LIGHT.edge.value * +(Q.get('lf') ?? 0.08);
  // edge lines thin out as the pieces get small on screen (far camera), so the many edges do not wash the glass to white
  GLOW.edgeK.value = Math.min(1, Math.max(+(Q.get('ekmin') ?? 0.3), Math.pow(fit(rBody) / dist(t), +(Q.get('ekp') ?? 0.8))));
  starScene.userData.mat.uniforms.time.value = t;
  composer.render();
  return renderer.domElement.toDataURL('image/png');
};
window.FILM_READY = true;
