// REBUILT FILM (DICTO 21-22 Dec 2026, decision 2a; page-v2, a copy of page/film.js; the live film's page and data are untouched):
// WHOLE shells as #126 defines them (studies/2026-12-21-heptahedra-whole-shells): whole shell n = every core piece moved by
// (2/3)(a X1 + b X2 + c X3), a + b + c = n, then the TURNED window pieces (each piece's point reflection in the centre of its
// parallelepiped) moved by a + b + c = n - 1, filling its windows (full film, 23 Dec: built together with the moved pieces) (data/film-data-whole.json,
// checked exactly against the study by scripts/check_film_whole.py). Each solid's heptahedra in its DICTO element colour, its contact
// classes as shades of it (tints for the edge pentagon and the hexagon, darker shades for the pits, as the app's light/dark open-face
// roles). Number row = the whole-shell terms (data/terms-whole.json, read from the study's results). Everything else as the approved look.
// The Platonic heptahedra film (DICTO 16 + 20 Dec 2026): the five regular solids, in D·I·C·T·O order, wait at the back as ghost
// outlines in space; each in turn comes forward (its ghost disappears as it comes), builds its DICTO Heptahedra core, then shells 1 and
// 2, and goes back to its place, built. Along the bottom a row of numbers grows as each shell completes (DICTO: "as shells add the
// whole row of numbers add"): the solid's angle sequence term per shell, read from ../data/terms.json. With Claude (Anthropic).
// Look: the Penta-die film v4 (studies/2026-12-06-penta-die-film): see-through glass at opacity 0.4 lit as the app lights it, the app's
// dark edges, a weak additive light pass, very subtle bloom, black sky with soft star flecks, the DICTO mark; per-frame depth sort.
// Pieces: the #126 heptahedra (papers/2026-11-30-dicto-heptahedra): the triangle-faced solids use the whole face cone (I 20, T 4, O 8),
// the cube and dodecahedron split each face at its centre (C 24, D 60). Faces in the app's true-contact colours (the heptahedra family
// rule, family-hepta.js): one colour per contact class in the order met (C, D: spoke pentagons, then the edge pentagon; I, T, O: their
// one class, across the solid's edge), the hexagon on the solid's face and the pit triangles in the app's open-face colours. Ghosts and number rows in the element colours (D violet, I blue, C green, T red, O yellow).
// Shells (the counting construction, studies/2026-12-20-heptahedra-angle-sequence layer2.py; no flips): shell n = every core piece
// moved by (2/3)(a X1 + b X2 + c X3), a + b + c = n, X the piece's three cut corners (the shell vectors in film-data.json).
// Deterministic: window.renderFrame(f) draws forward frame f (30 fps) and returns it as a PNG data URL; window.TIMELINE holds the
// passages and every landing (for the sound). Opened in a browser it plays the loop (forward, then backwards). Query: ?w=&h=&t=
import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';

const Q = new URLSearchParams(location.search);
const RENDER = window.FILM_RENDER === true || Q.get('render') === '1';
const W = +(Q.get('w') ?? 1920), H = +(Q.get('h') ?? 1080), SC = H / 1080;   // SC: overlay sizes are given for 1080 lines
const FPS = 30;
const ORDER = ['D', 'I', 'C', 'T', 'O'];
// JEWELS (DICTO 29 Dec: "deeper richer colours ... translucent but deep colours like jewels: amethyst, blue sapphire, emerald, ruby,
// citrine"; the tetrahedron's pallid brick outside was the worst): the element hues, deep and saturated; the ghost lines and number
// rows keep the element colours (ELEMENT_LINE)
const ELEMENT_LINE = { D: 0x8a5cc4, I: 0x3a70cd, C: 0x488e48, T: 0xcd3e28, O: 0xe8c852 };
const ELEMENT = { D: 0x6a1fb8, I: 0x0d3fc4, C: 0x078a4c, T: 0xb30a2c, O: 0xe39c0c };
// REBUILD: face colours are shades of the element colour (SHADE below); each face's contact class is in the data
// REBUILD (2a): no app contact palette; each face is a shade of its solid's element colour, by its class (mix with white t > 0, black t < 0)
const SHADE = { 0: 0, 1: -0.14, hex: 0.1, facePit: -0.4, cornerPit: -0.26 };   // JEWELS: classes as depths of one jewel, hardly any white (white made them pallid)   // tints light enough to tell the classes apart, the solid still reads in its element colour
// FULL FILM (DICTO 23 Dec, after the pilot: "outward points a lighter color and inward points darker, but overall same color"; "not so
// much to show clearly as to emphasise the platonic shell shape"): each piece's base is its element colour tinted by its direction,
// the outward-pointing (moved) pieces a little toward white, the inward-pointing (turned window) pieces a little toward black; the
// contact-class shades of the pilot are then taken from that base. One hue per solid.
const POINT = { 0: 0, 1: -0.08 };   // JEWELS: no whitening of the outward points; inward a touch deeper   // 0 moved (outward points, the core included), 1 turned (inward points)
const mixHex = (e, t) => { const ch = [16, 8, 0].map((b) => (e >> b) & 255), to = t > 0 ? 255 : 0, a = Math.abs(t);
  return ch.reduce((h, x) => (h << 8) | Math.round(x + (to - x) * a), 0); };
// DICTO 28 Dec: in the tetrahedron and octahedron the darker inward pieces read as gaps on the black ground (the fill is exact,
// whole-shells study: 0 overlaps, 0 uncovered points), so their inward shade is only slightly darker than the colour itself
const POINT_BY = {};   // JEWELS: one rule for all five
// TIPS (DICTO 29 Dec: "tips only, I don't want them too visible, so facets are the focus rather than small tips protruding"): the
// outward-pointing (moved) pieces are drawn fainter (alpha factor TIP_A), so the filled facets of the Platonic shell read first
const TIP_A = 0.45;
const shadeOf = (k, c, tu = 0) => mixHex(mixHex(ELEMENT[k], (POINT_BY[k] || POINT)[tu]), SHADE[c]);

// ---------- helpers ----------
function rng(seed) { return () => { seed |= 0; seed = (seed + 0x6d2b79f5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const clamp01 = (x) => Math.min(1, Math.max(0, x));
const smooth = (a, b, x) => { const u = clamp01((x - a) / (b - a)); return u * u * (3 - 2 * u); };
const easeOut = (u) => 1 - Math.pow(1 - u, 3);
const easeInOut = (u) => (u < 0.5 ? 4 * u * u * u : 1 - Math.pow(-2 * u + 2, 3) / 2);
const lerp = (a, b, u) => a + (b - a) * u;
const v3 = (a) => new THREE.Vector3(...a);

// ---------- data ----------
const [DATA, TERMS] = await Promise.all([fetch('../data/film-data-whole.json').then((r) => r.json()), fetch('../data/terms-whole.json').then((r) => r.json())]);

// ---------- timeline (seconds) ----------
// Each solid's passage: forward (its ghost comes to the front and fades), core, pause, shell 1, pause, shell 2, hold, back to its place.
// The passages are of about equal length, so the small bodies go slower per piece (T 4, O 8, I 20, C 24, D 60 core pieces): each
// heptahedron's placement can be followed. Phase lengths per solid: [core, shell 1, shell 2].
const OPEN = { ghosts: [1.0, 5.0], first: 7.0 };   // stars alone, then the five ghosts appear one by one (D first)
// REBUILD: each whole shell 2 s longer than before (its moved pieces, then its turned window pieces)
const PHASE = { D: [5, 9, 11], I: [5, 9, 11], C: [6, 9, 10], T: [7, 9, 10], O: [6, 9, 10] };
const FWD = 3.5, PAUSE = 1.5, HOLD = 3.0, BACK = 3.5, OVERLAP = 1.0, END_HOLD = 7.0;
const PASS = {};
{
  let s = OPEN.first;
  for (const k of ORDER) {
    const [c, s1, s2] = PHASE[k], p = { fwd: [s, s + FWD] };
    p.core = [p.fwd[1], p.fwd[1] + c];
    p.shell1 = [p.core[1] + PAUSE, p.core[1] + PAUSE + s1];
    p.shell2 = [p.shell1[1] + PAUSE, p.shell1[1] + PAUSE + s2];
    p.back = [p.shell2[1] + HOLD, p.shell2[1] + HOLD + BACK];
    p.terms = [p.core[1], p.shell1[1], p.shell2[1]].map((x) => x + 0.25);   // after the last landing (the turned pieces end each whole shell)   // each term shows as its shell completes
    PASS[k] = p; s = p.back[1] - OVERLAP;
  }
}
const T_END = Math.round((PASS.O.back[1] + END_HOLD) * FPS) / FPS;
const NF = Math.round(T_END * FPS);
// the loop is a palindrome (forward, then the same frames backwards): every motion comes to rest at both ends
const ease = (t) => smooth(0, 4, t) * (1 - smooth(T_END - 4, T_END, t));

// ---------- scene ----------
const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(1); renderer.setSize(W, H); renderer.setClearColor(0x000000, 1);
renderer.toneMapping = THREE.NoToneMapping;
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(35, W / H, 0.05, 1000);
camera.position.set(0, 0, 8); camera.lookAt(0, 0, 0); scene.add(camera); camera.updateMatrixWorld();
// places: the build at the front (a little below the middle, leaving the bottom for the numbers); the line-up at the back, high
const FRONT = new THREE.Vector3(0, -0.42, 0), R_FRONT = 1.05;
const SLOT = ORDER.map((_, i) => new THREE.Vector3((i - 2) * 3.5, 4.75, -12)), GHOST_R = 1.0;

// pieces: one instanced mesh per solid; every core piece is a "kind" (its 30 fan triangles about its own centre, in a float texture),
// a shell copy is the same kind moved; all solids share one 90-vertex template (each heptahedron: 3 triangles, 3 pentagons, 1 hexagon)
const KIND_TEX = { value: null };
const VERT = `uniform sampler2D kindTex; attribute float vid; attribute float edgeD; attribute float kindI; varying vec3 vC; varying float vE; varying vec3 vW; varying float vA; varying vec3 vL; varying float vR;
  void main() {
    int k = int(kindI + 0.5), v = int(vid + 0.5);
    vec4 pR = texelFetch(kindTex, ivec2(v, 2 * k), 0); vec3 p = pR.xyz; vR = length(p) * pR.w; vec4 cA = texelFetch(kindTex, ivec2(v, 2 * k + 1), 0); vC = cA.rgb; vA = cA.a; vE = edgeD;
    vec4 lp = instanceMatrix * vec4(p, 1.0); vL = lp.xyz; vec4 wp = modelMatrix * lp; vW = wp.xyz;
    gl_Position = projectionMatrix * viewMatrix * wp;
  }`;
// TIPS FAINTER (DICTO 29 Dec, after the jewel trial: "the spikes need to be fainter"): the parts of the pieces beyond the current
// shell's facet planes (the hexagons on the solid's faces: the Platonic shell's own facets) are faded to TIP_F of their alpha over a
// short depth TIP_D (solid units, circumradius 1); the facets themselves and everything inside them are untouched
const TIP_F = 0.22, TIP_D = 0.04;
// JEWEL DEPTH (DICTO 29 Dec: "make the heptahedra go more transparent towards the tips, they are a bit too solid looking rather than
// jewels, but only by a fine degree"): within each heptahedron the alpha eases from 1 at its centre to PIECE_TIP_A at its farthest
// corner (distance from the piece's own centre over its reach)
const PIECE_TIP_A = 0.72;
const TIP_GLSL = `uniform vec3 uN[20]; uniform int uNN; uniform float uH;
  float tipFade(vec3 q) { float d = -1e9; for (int i = 0; i < 20; i++) { if (i >= uNN) break; d = max(d, dot(q, uN[i])); }
    return mix(1.0, ${TIP_F.toFixed(3)}, smoothstep(uH + 0.002, uH + 0.002 + ${TIP_D.toFixed(3)}, d)); }`;
// the v4 look, unchanged: opacity 0.4, lift 1.1, rim 0.35, dark app edges 0x0b1220 at 0.7, the app's lights (ambient 0.5 + camera 1.2)
const GLOW = { alpha: { value: 0.4 }, emis: { value: 1.1 }, rim: { value: 0.35 }, edgeA: { value: 0.7 }, light: { value: new THREE.Vector3(0, 1, 0) } };
function glassMaterial(own) {
  return new THREE.ShaderMaterial({
    uniforms: { uAlpha: GLOW.alpha, uEmis: GLOW.emis, uRim: GLOW.rim, uEdgeA: GLOW.edgeA, uLight: GLOW.light, uEdgeK: own.edgeK, uFade: own.fade, uN: own.N, uNN: own.NN, uH: own.H, kindTex: KIND_TEX },
    transparent: true, depthWrite: false, depthTest: false, side: THREE.DoubleSide, vertexShader: VERT,
    fragmentShader: `uniform vec3 uLight; uniform float uAlpha; uniform float uEmis; uniform float uRim; uniform float uEdgeA; uniform float uEdgeK; uniform float uFade;
      varying vec3 vC; varying float vE; varying vec3 vW; varying float vA; varying vec3 vL; varying float vR; ${TIP_GLSL}
      void main() {
        vec3 n = normalize(cross(dFdx(vW), dFdy(vW)));
        vec3 vv = normalize(cameraPosition - vW); if (dot(n, vv) < 0.0) n = -n;
        float fr = pow(1.0 - dot(n, vv), 2.0);
        float lam = (0.5 + 1.2 * max(dot(n, uLight), 0.0)) / 3.14159;
        float px = vE / max(fwidth(vE), 1e-6); float line = (1.0 - smoothstep(0.6, 1.7, px)) * uEdgeK;
        vec3 face = vC * uEmis * (lam + uRim * fr), edge = vec3(0.0036, 0.0060, 0.0144);
        gl_FragColor = vec4(mix(face, edge, line), mix(uAlpha, uEdgeA, line) * uFade * vA * tipFade(vL) * mix(1.0, ${PIECE_TIP_A.toFixed(3)}, smoothstep(0.35, 1.0, vR)));
      }`,
  });
}
function lightMaterial(own) {
  return new THREE.ShaderMaterial({
    uniforms: { uFace: own.face, uEdge: own.edge, uEdgeK: own.edgeK, uFade: own.fade, uN: own.N, uNN: own.NN, uH: own.H, kindTex: KIND_TEX },
    transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, depthTest: false, side: THREE.DoubleSide, vertexShader: VERT,
    fragmentShader: `uniform float uFace; uniform float uEdge; uniform float uEdgeK; uniform float uFade; varying vec3 vC; varying float vE; varying vec3 vW; varying vec3 vL; ${TIP_GLSL}
      void main() {
        float px = vE / max(fwidth(vE), 1e-6); float line = 1.0 - smoothstep(0.6, 1.7, px);
        gl_FragColor = vec4(vC * (uFace + uEdge * line * max(uEdgeK, 0.5)) * tipFade(vL) * uFade, 1.0);
      }`,
  });
}
const NV = 90, KINDS = [], KIND_OF = {};   // KINDS[i] = { solid, piece index, turned (0/1), its corners, centre }; KIND_OF[solid][turned][piece]
const centreOf = (V) => V.reduce((s, w) => s.map((x, j) => x + w[j] / V.length), [0, 0, 0]);
for (const k of ORDER) { KIND_OF[k] = [[], []]; for (const tu of [0, 1]) DATA.solids[k].pieces.forEach((p, i) => { const V = tu ? p.flip : p.v; KIND_OF[k][tu][i] = KINDS.length; KINDS.push({ solid: k, i, tu, V, c: centreOf(V) }); }); }
{
  const buf = new Float32Array(NV * 2 * KINDS.length * 4), col = new THREE.Color();
  KINDS.forEach((K, ki) => {
    const P = DATA.solids[K.solid].pieces[K.i]; let v = 0; const rInv = 1 / Math.max(...K.V.map((w) => Math.hypot(...w.map((x, j) => x - K.c[j]))));
    P.f.forEach((f, fi) => {
      col.setHex(shadeOf(K.solid, P.c[fi], K.tu));
      const V = f.map((i) => K.V[i].map((x, j) => x - K.c[j])), m = V.reduce((s, w) => s.map((x, j) => x + w[j] / V.length), [0, 0, 0]);
      for (let i = 0; i < V.length; i++) for (const p of [m, V[i], V[(i + 1) % V.length]]) {
        buf.set([...p, rInv], ((2 * ki) * NV + v) * 4); buf.set([col.r, col.g, col.b, K.tu ? 1 : TIP_A], ((2 * ki + 1) * NV + v) * 4); v++;
      }
    });
    if (v !== NV) throw new Error(`${K.solid} piece ${K.i}: ${v} fan vertices, expected ${NV}`);
  });
  const tex = new THREE.DataTexture(buf, NV, 2 * KINDS.length, THREE.RGBAFormat, THREE.FloatType);
  tex.minFilter = tex.magFilter = THREE.NearestFilter; tex.needsUpdate = true; KIND_TEX.value = tex;
}
const TEMPLATE = new THREE.InstancedBufferGeometry();
TEMPLATE.setAttribute('position', new THREE.Float32BufferAttribute(new Float32Array(NV * 3), 3));   // unused (positions from the texture)
TEMPLATE.setAttribute('vid', new THREE.Float32BufferAttribute(Float32Array.from({ length: NV }, (_, i) => i), 1));
TEMPLATE.setAttribute('edgeD', new THREE.Float32BufferAttribute(Float32Array.from({ length: NV }, (_, i) => (i % 3 === 0 ? 1 : 0)), 1));

// ---------- star flecks (the v4 sky): soft points and small five-pointed stars, drifting and turning, at rest at both ends ----------
let starMat;
{
  const R = rng(20261206), N = 520, pos = [], col = [], size = [], ph = [], kind = [], c = new THREE.Color();
  for (let i = 0; i < N; i++) {
    const star = i < 48;
    pos.push(R() * 2 - 1, R() * 2 - 1, 0);
    c.setHSL(R(), 0.35 + 0.4 * R(), 0.7 + 0.16 * R()); col.push(c.r, c.g, c.b);
    size.push((star ? 7 + 6 * R() : 1.6 + 2.4 * R() * R()) * SC);
    ph.push(R() * 6.283, 0.4 + 1.2 * R(), R() * 6.283); kind.push(star ? 1 : 0);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
  g.setAttribute('size', new THREE.Float32BufferAttribute(size, 1));
  g.setAttribute('phase', new THREE.Float32BufferAttribute(ph, 3));
  g.setAttribute('kind', new THREE.Float32BufferAttribute(kind, 1));
  starMat = new THREE.ShaderMaterial({
    uniforms: { time: { value: 0 }, period: { value: T_END } }, transparent: true, depthTest: false, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `attribute vec3 color; attribute float size; attribute vec3 phase; attribute float kind; uniform float time; uniform float period;
      varying vec3 vC; varying float vK; varying float vRot; varying float vA;
      void main() {
        vec2 p = position.xy + vec2(0.0045, 0.0012) * period * 0.5 * (1.0 - cos(3.1415927 * time / period)) / 3.1415927;
        p = mod(p + 1.0, 2.0) - 1.0;
        gl_Position = vec4(p, 0.0, 1.0); gl_PointSize = size;
        vC = color; vK = kind; vRot = phase.z + 0.6 * (1.0 - cos(3.1415927 * time / period));
        vA = 0.55 + 0.45 * sin(phase.x + phase.y * time);
      }`,
    fragmentShader: `varying vec3 vC; varying float vK; varying float vRot; varying float vA;
      void main() {
        vec2 q = gl_PointCoord * 2.0 - 1.0; float r = length(q); float a;
        if (vK < 0.5) { a = 1.35 * exp(-r * r * 3.2); }
        else {
          float ang = atan(q.y, q.x) + vRot;
          float rr = 0.34 + 0.56 * pow(0.5 + 0.5 * cos(5.0 * ang), 2.2);
          a = smoothstep(rr + 0.08, rr - 0.08, r) * 0.9 + 0.25 * exp(-r * r * 6.0);
        }
        if (a < 0.003) discard;
        gl_FragColor = vec4(pow(vC * a * vA, vec3(2.2)), 1.0);
      }`,
  });
  const pts = new THREE.Points(g, starMat); pts.frustumCulled = false; pts.renderOrder = -1e9; scene.add(pts);
}

// BLOCK SIZE BY VOLUME (DICTO 29 Dec "do by volume"): each building-block heptahedron is scaled to the same volume, that of the
// tetrahedron's block at its former size (reach 0.85 of the slot), so a long thin piece (the dodecahedron's) no longer looks small
const volOf = (ki) => { const K = KINDS[ki], P = DATA.solids[K.solid].pieces[K.i]; let v = 0;
  P.f.forEach((f) => { const Q = f.map((i) => v3(K.V[i]).sub(v3(K.c))); for (let j = 1; j + 1 < Q.length; j++) v += Math.abs(Q[0].dot(new THREE.Vector3().crossVectors(Q[j], Q[j + 1]))) / 6; });
  return v; };
const reachOf0 = (ki) => Math.max(...KINDS[ki].V.map((w) => v3(w).sub(v3(KINDS[ki].c)).length()));
const BLOCK_V = volOf(KIND_OF.T[0][0]) * Math.pow(0.85 / reachOf0(KIND_OF.T[0][0]), 3);
// ---------- each solid: its pieces and their schedule, its group, its ghost ----------
const SOL = {}, EVENTS = [];
ORDER.forEach((k, si) => {
  const S = DATA.solids[k], N = S.pieces.length, p = PASS[k], R = rng(1000 + si), items = [], seen = new Set(), K0 = KIND_OF[k][0][0];
  const spinQ = (ang) => new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(R() - 0.5, R() - 0.5, R() - 0.5).normalize(), ang);
  const u0 = v3(KINDS[K0].c).normalize();
  for (let n = 0; n <= 2; n++) {
    const [T0, T1] = n === 0 ? p.core : p[`shell${n}`], lists = [[], []];
    for (const [i, tu, m] of S.whole[n]) {   // whole shell n: [piece, 0 moved / 1 turned window piece, [a, b, c]]
      const P = S.pieces[i], ki = KIND_OF[k][tu][i], d = [0, 1, 2].map((j) => m[0] * P.a[0][j] + m[1] * P.a[1][j] + m[2] * P.a[2][j]);
      const c = KINDS[ki].c.map((x, j) => x + d[j]), key = `${i}|${tu}|${c.map((x) => x.toFixed(6)).join(',')}`;
      if (seen.has(key)) continue; seen.add(key);   // duplicates removed (none expected: the counts are checked below)
      const u = v3(c).normalize();
      // core: the data's build order (face by face, round each face); shells: a wave across the solid from the first piece
      lists[tu].push({ ki, i, tu, c, key: n === 0 ? i : Math.acos(Math.max(-1, Math.min(1, u.dot(u0)))) + 0.08 * R() });
    }
    if (lists[0].length + lists[1].length !== N * (n + 1) ** 2 || lists[1].length !== (N * n * (n + 1)) / 2) throw new Error(`${k} whole shell ${n}: ${lists[0].length} + ${lists[1].length} pieces`);
    // FULL FILM (DICTO 23 Dec: "perhaps they can build together at same time"): the moved (outward) and turned (inward) pieces of a
    // whole shell build together, one wave across the solid from the first piece over the whole phase, each turned piece arriving
    // with the moved pieces round it
    [lists[0].concat(lists[1])].forEach((list) => {
      if (!list.length) return;
      list.sort((a, b) => a.key - b.key);
      const A = T0, B = T1;
      // flight: slower and longer for few pieces (between 0.6 and 2.2 s)
      const dur = Math.min(2.2, Math.max(0.6, (4 * (B - A)) / list.length)), L = list.length;
      list.forEach((e, r) => {
        const t1 = A + dur + (B - A - dur) * (L === 1 ? 1 : Math.pow(r / (L - 1), n === 0 ? 1 : 0.9));
        const P3 = v3(e.c), u = P3.clone().normalize();
        items.push({ ki: e.ki, p: P3, from: P3.clone().addScaledVector(u, n === 0 ? 1.4 : 1.2), q0: spinQ(n === 0 ? 0.9 : 0.5), t0: t1 - dur, t1, shell: n, turned: e.tu, cur: new THREE.Vector3() });
        EVENTS.push({ t: +t1.toFixed(4), solid: k, shell: n, piece: e.i, turned: e.tu });
      });
    });
  }
  // reach of the structure after each phase (farthest corner from the centre), in the solid's own units (circumradius 1)
  const reachOf = (it) => Math.max(...KINDS[it.ki].V.map((w) => v3(w).sub(v3(KINDS[it.ki].c)).add(it.p).length()));
  const reach = [0, 1, 2].map((n) => Math.max(...items.filter((it) => it.shell <= n).map(reachOf)));
  // the Platonic shell's facet planes: the normals of the pieces' hexagons (on the solid's faces) and, per whole shell, the outermost
  // hexagon plane offset (all equal by symmetry; the largest is taken)
  const NRM = [], H = [-1, -1, -1];
  for (const it of items) {
    const K = KINDS[it.ki], P = S.pieces[K.i];
    P.f.forEach((f, fi) => { if (P.c[fi] !== 'hex') return;
      const Q = f.map((i) => v3(K.V[i]).sub(v3(K.c)).add(it.p)), m = Q.reduce((a, b) => a.add(b), new THREE.Vector3()).divideScalar(Q.length);
      const nv = new THREE.Vector3().subVectors(Q[1], Q[0]).cross(new THREE.Vector3().subVectors(Q[2], Q[0])).normalize(); if (nv.dot(m) < 0) nv.negate();
      if (!NRM.some((w) => w.dot(nv) > 0.9999)) NRM.push(nv);
      H[it.shell] = Math.max(H[it.shell], nv.dot(m)); });
  }
  if (NRM.length > 20 || H.some((h) => h <= 0)) throw new Error(`${k}: facet planes ${NRM.length}, offsets ${H}`);
  const own = { edgeK: { value: 1 }, fade: { value: 1 }, face: { value: 0 }, edge: { value: 0 }, N: { value: NRM.concat(Array(20 - NRM.length).fill(new THREE.Vector3())) }, NN: { value: NRM.length }, H: { value: H[0] }, Hs: H };
  const group = new THREE.Group(); scene.add(group);
  const kindAttr = new THREE.InstancedBufferAttribute(new Float32Array(items.length), 1); kindAttr.setUsage(THREE.DynamicDrawUsage);
  const geo = TEMPLATE.clone(); geo.setAttribute('kindI', kindAttr);
  const glass = new THREE.InstancedMesh(geo, glassMaterial(own), items.length); glass.frustumCulled = false; group.add(glass);
  const light = new THREE.InstancedMesh(geo, lightMaterial(own), items.length); light.instanceMatrix = glass.instanceMatrix; light.frustumCulled = false; group.add(light);
  glass.count = light.count = 0;
  // ghost: the solid's edges as soft lines in its element colour (a thin line over a wide faint one)
  const segs = []; S.edges.forEach(([a, b]) => segs.push(...S.corners[a], ...S.corners[b]));
  const ghost = new THREE.Group(); scene.add(ghost);
  const lineMats = [[6, 0.16], [2, 0.8]].map(([w, a]) => {
    const m = new LineMaterial({ color: ELEMENT_LINE[k], linewidth: w * SC, transparent: true, opacity: a, depthTest: false, depthWrite: false });
    m.resolution.set(W, H); m.userData.a = a;
    const g = new LineSegmentsGeometry(); g.setPositions(segs);
    const l = new LineSegments2(g, m); l.frustumCulled = false; ghost.add(l); return m;
  });
  // BUILDING BLOCK (DICTO 29 Dec: "heptahedra should only be in one position as a placeholder, the rest should be wire frames, only
  // the building one shows, to show what is the building block"): the waiting solids keep their wire outlines; while a solid is out
  // at the front building, one of its own heptahedra (its first core piece) holds its empty place in the row, in its jewel colour,
  // and fades as the built solid comes back
  const block = new THREE.Group(); scene.add(block);
  const hOwn = { edgeK: { value: 1 }, fade: { value: 0 }, face: { value: 0.0008 }, edge: { value: 0.01 }, N: own.N, NN: { value: 0 }, H: { value: 1e9 } };
  const hAttr = new THREE.InstancedBufferAttribute(new Float32Array([K0]), 1), hGeo = TEMPLATE.clone(); hGeo.setAttribute('kindI', hAttr);
  const hR = Math.max(...KINDS[K0].V.map((w) => v3(w).sub(v3(KINDS[K0].c)).length()));
  const hGlass = new THREE.InstancedMesh(hGeo, glassMaterial(hOwn), 1), hLight = new THREE.InstancedMesh(hGeo, lightMaterial(hOwn), 1);
  hLight.instanceMatrix = hGlass.instanceMatrix; const bS = Math.cbrt(BLOCK_V / volOf(K0)); hGlass.setMatrixAt(0, new THREE.Matrix4().makeScale(bS, bS, bS));
  hGlass.frustumCulled = hLight.frustumCulled = false; block.add(hGlass, hLight);
  // the solid's own tilt (a three-quarter view), the same for its ghost, so the outline becomes the core it stands for
  const tilt = new THREE.Quaternion().setFromEuler(new THREE.Euler(0.42, 0.3 + 0.37 * si, 0.12));
  SOL[k] = { si, items, reach, own, group, glass, light, kindAttr, ghost, lineMats, hOwn, block, tilt, pass: p, built: 0 };
});
EVENTS.sort((a, b) => a.t - b.t);

// ---------- motion ----------
// one slow turn for everything (eased to rest at both ends of the film)
const theta = new Float64Array(NF + 2);
for (let f = 1; f <= NF + 1; f++) theta[f] = theta[f - 1] + (0.12 * ease((f - 0.5) / FPS)) / FPS;
const thetaAt = (t) => { const x = Math.min(NF, Math.max(0, t * FPS)), i = Math.floor(x); return lerp(theta[i], theta[i + 1], x - i); };
// the front framing: the structure's reach is fitted to R_FRONT, zooming out as each shell builds
function frontScale(S, t) {
  const p = S.pass, [r0, r1, r2] = S.reach;
  const r = lerp(r0 * 1.05, r1, smooth(p.shell1[0] - 0.5, lerp(p.shell1[0], p.shell1[1], 0.6), t)) + (r2 - r1) * smooth(p.shell2[0] - 0.5, lerp(p.shell2[0], p.shell2[1], 0.6), t);
  return R_FRONT / r;
}
// where a solid's group is at time t (position, scale), and its ghost's state
function placeSolid(S, t) {
  const p = S.pass, slotScale = GHOST_R * 1.05 / S.reach[2], slot = SLOT[S.si];
  const q = S.tilt.clone().premultiply(new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0, 1, 0), thetaAt(t)));
  S.group.quaternion.copy(q); S.ghost.quaternion.copy(q);
  if (t < p.back[0]) { S.group.position.copy(FRONT); S.group.scale.setScalar(frontScale(S, t)); }
  else { const u = easeInOut(clamp01((t - p.back[0]) / BACK)); S.group.position.lerpVectors(FRONT, slot, u); S.group.scale.setScalar(lerp(frontScale(S, p.back[0]), slotScale, u)); }
  // ghost: appears in the opening (one by one), comes forward with its solid and fades out as it arrives
  const g0 = lerp(OPEN.ghosts[0], OPEN.ghosts[1], S.si / 4), appear = smooth(g0, g0 + 1.2, t);
  const u = clamp01((t - p.fwd[0]) / FWD), e = easeInOut(u);
  S.ghost.position.lerpVectors(slot, FRONT, e); S.ghost.scale.setScalar(lerp(GHOST_R, frontScale(S, p.fwd[1]), e));
  const a = appear * (1 - smooth(0.35, 1.0, u));
  S.ghost.visible = a > 0.002; S.lineMats.forEach((m) => { m.opacity = m.userData.a * a; });
  S.block.position.copy(slot); S.block.scale.setScalar(GHOST_R); S.block.quaternion.copy(q);
  const b = smooth(p.fwd[0] + 0.6, p.fwd[0] + 2.0, t) * (1 - smooth(p.back[0], p.back[0] + 0.7 * BACK, t));
  S.block.visible = b > 0.002; S.hOwn.fade.value = b;
  // the facet planes of the shell now building (the core's until shell 1 starts, and so on)
  S.own.H.value = S.own.Hs[t >= p.shell2[0] ? 2 : t >= p.shell1[0] ? 1 : 0];
}
function updatePieces(S, t, camLocal) {
  const vis = []; let built = 0;
  for (const it of S.items) {
    if (t <= it.t0) continue;
    it.u = clamp01((t - it.t0) / (it.t1 - it.t0)); it.e = easeOut(it.u); built += it.u;
    it.cur.lerpVectors(it.from, it.p, it.e); it.d2 = it.cur.distanceToSquared(camLocal); vis.push(it);
  }
  vis.sort((a, b) => b.d2 - a.d2);   // far to near: the see-through layers blend in depth order
  const M = new THREE.Matrix4(), Sv = new THREE.Vector3(), Qv = new THREE.Quaternion(), I = new THREE.Quaternion();
  vis.forEach((it, i) => {
    Qv.slerpQuaternions(it.q0, I, it.e); const sc = smooth(0, 0.35, it.u); Sv.set(sc, sc, sc);
    M.compose(it.cur, Qv, Sv); S.glass.setMatrixAt(i, M); S.kindAttr.array[i] = it.ki;
  });
  S.glass.count = S.light.count = vis.length; S.glass.instanceMatrix.needsUpdate = true; S.kindAttr.needsUpdate = true;
  S.built = built;
}

// ---------- the number row (drawn over the frame) ----------
const out = document.createElement('canvas'); out.width = W; out.height = H;
const ctx = out.getContext('2d');
const mark = await new Promise((res) => { const im = new Image(); im.onload = () => res(im); im.onerror = () => res(null); im.src = './dicto-mark.png'; });
const FONT = 'Lato, "DejaVu Sans", "Liberation Sans", sans-serif';
await Promise.all([`300 ${30 * SC}px ${FONT}`, `400 ${46 * SC}px ${FONT}`, `italic 300 ${20 * SC}px ${FONT}`].map((f) => document.fonts.load(f).catch(() => null)));
const hex = (c) => `#${c.toString(16).padStart(6, '0')}`;
function drawRow(t) {
  for (const k of ORDER) {
    const p = PASS[k], T = TERMS.solids[k];
    const on = smooth(p.fwd[0] + 1.0, p.fwd[0] + 2.5, t) * (1 - smooth(p.back[0] + 0.3, p.back[0] + 2.0, t));
    if (on <= 0.002) continue;
    ctx.save(); ctx.textBaseline = 'alphabetic';
    // the label: plain, light, centred
    ctx.font = `300 ${30 * SC}px ${FONT}`; ctx.textAlign = 'center'; ctx.globalAlpha = 0.85 * on; ctx.fillStyle = '#d9dae2';
    ctx.fillText(`${T.name}: ${TERMS.label}`, W / 2, H - 112 * SC);
    // the numbers: each term appears in its place as its shell completes and stays (the full row is centred, so nothing moves)
    ctx.font = `400 ${46 * SC}px ${FONT}`; ctx.textAlign = 'left';
    const parts = T.terms.map((x, i) => (i ? `, ${x}` : `${x}`)), wd = parts.map((s) => ctx.measureText(s).width), total = wd.reduce((a, b) => a + b, 0);
    let x = W / 2 - total / 2; const y = H - 52 * SC;
    parts.forEach((s, i) => {
      const a = smooth(p.terms[i], p.terms[i] + 0.8, t);
      if (a > 0.002) { ctx.globalAlpha = a * on; ctx.fillStyle = hex(ELEMENT_LINE[k]); ctx.fillText(s, x, y + (1 - a) * 8 * SC); }
      x += wd[i];
    });
    if (TERMS.provisional) {   // only while terms.json marks the values provisional (false since the exact recount)
      ctx.font = `italic 300 ${20 * SC}px ${FONT}`; ctx.globalAlpha = 0.7 * on * smooth(p.terms[0], p.terms[0] + 0.8, t); ctx.fillStyle = '#9a9ba6';
      ctx.fillText('provisional', x + 18 * SC, y);
    }
    ctx.restore();
  }
  if (mark) { ctx.save(); ctx.globalAlpha = 0.55; const s = 64 * SC; ctx.drawImage(mark, W - s - 40 * SC, H - s - 36 * SC, s, s); ctx.restore(); }
}

// ---------- one frame ----------
const composer = new EffectComposer(renderer);
composer.setPixelRatio(1); composer.setSize(W, H);
composer.addPass(new RenderPass(scene, camera));
composer.addPass(new UnrealBloomPass(new THREE.Vector2(W, H), 0.15, 0.4, 0.9));
composer.addPass(new OutputPass());
function draw(t) {
  const order = [];
  for (const k of ORDER) {
    const S = SOL[k]; placeSolid(S, t); S.group.updateMatrixWorld(); S.ghost.updateMatrixWorld(); S.block.updateMatrixWorld();
    updatePieces(S, t, S.group.worldToLocal(camera.position.clone()));
    S.own.edge.value = Math.min(0.01, 0.25 / Math.pow(Math.max(1, S.built), 0.7)); S.own.face.value = S.own.edge.value * 0.08;
    // edges thin out as the pieces get small on screen (shell 2, and the built solids at the back)
    const sz = S.group.scale.x / S.group.position.distanceTo(camera.position) / (1 / 8);
    S.own.edgeK.value = Math.min(1, Math.max(0.3, Math.pow(sz, 0.8)));
    order.push([S.group.position.distanceTo(camera.position), S.group], [S.ghost.position.distanceTo(camera.position) + 1e-3, S.ghost], [S.block.position.distanceTo(camera.position) + 2e-3, S.block]);
  }
  // far to near between the solids and ghosts too (all drawn without depth test)
  order.sort((a, b) => b[0] - a[0]);
  order.forEach(([, o], i) => { if (o.isGroup && o.children[0]?.isInstancedMesh && o.children.length === 2) { o.children[0].renderOrder = 2 * i; o.children[1].renderOrder = 2 * i + 1; } else o.children.forEach((c) => { c.renderOrder = 2 * i; }); });
  GLOW.light.value.set(0.25, 0.75, 0.6).normalize().applyQuaternion(camera.quaternion);
  starMat.uniforms.time.value = t;
  composer.render();
  ctx.globalAlpha = 1; ctx.drawImage(renderer.domElement, 0, 0); drawRow(t);
}
window.TIMELINE = { fps: FPS, tEnd: T_END, frames: NF, open: OPEN, passages: PASS, terms: TERMS, events: EVENTS };
window.FILM = { frames: NF, tEnd: T_END, pieces: Object.fromEntries(ORDER.map((k) => [k, SOL[k].items.length])), reach: Object.fromEntries(ORDER.map((k) => [k, SOL[k].reach.map((x) => +x.toFixed(4))])), passages: PASS };
window.renderFrame = (f) => { draw(f / FPS); return out.toDataURL('image/png'); };
window.FILM_READY = true;

// ---------- playing in a browser: the loop (forward, then backwards); space pauses, arrows step 5 s ----------
if (!RENDER) {
  Object.assign(document.body.style, { margin: 0, background: '#000', overflow: 'hidden' });
  Object.assign(out.style, { width: '100vw', height: '100vh', objectFit: 'contain', display: 'block' });
  document.body.appendChild(out);
  let loopT = +(Q.get('t') ?? 0), paused = false, last = performance.now();
  addEventListener('keydown', (e) => {
    if (e.code === 'Space') paused = !paused;
    if (e.code === 'ArrowRight') loopT += 5; if (e.code === 'ArrowLeft') loopT -= 5;
  });
  const tick = (now) => {
    if (!paused) loopT += (now - last) / 1000; last = now;
    const L = 2 * T_END, x = ((loopT % L) + L) % L;
    draw(x <= T_END ? x : L - x);
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}
