// The 120 cones (DICTO 2026-12-04: "how about new app page with tetrahedra"; study k-research/studies/2026-12-04-dodeca-cleo,
// exact in Q(√5)). The icosahedron I (corners the cyclic permutations of (0, ±1, ±φ), edge 2) and its polar dodecahedron D share
// their midsphere (radius φ): their edges cross at right angles at common midpoints. The 15 mirror planes of their symmetry cut the
// sphere into 120 triangles (Möbius triangles), each with one corner on a 5-fold axis (an I corner, a D face centre), one on a 3-fold
// axis (an I face centre, a D corner) and one on a 2-fold axis (the common edge midpoint). The cone from the centre over one triangle
// is one thin cone; a cone is named (t, x, y): I's face t, its corner x (5-fold) and the midpoint of its edge xy (2-fold).
//   D pairing: (t, x, y) with (u, x, y), u the other face on the edge xy: joined along F–m (5-fold to 2-fold) and cut by D's face
//              plane, the two make D's centre tetrahedron (centre, face centre F, edge): 60 of them.
//   I pairing: (t, x, y) with (t, y, x), joined along c–m (3-fold to 2-fold), three pairs a face; cut by I's face plane the six make
//              the Cleo-Icos (centre and one face of I): 20 of them.
// Pure geometry (no three.js), checked in tests/unit/hepta-cones.test.mjs.
const PHI = (1 + Math.sqrt(5)) / 2;
const add = (a, b) => a.map((x, i) => x + b[i]);
const scale = (a, s) => a.map((x) => x * s);
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const norm = (a) => Math.hypot(...a);
const unit = (a) => scale(a, 1 / norm(a));
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];

/** The icosahedron's 12 corners: the cyclic permutations of (0, ±1, ±φ). */
export const ICO = [];
for (const s1 of [1, -1]) for (const s2 of [1, -1]) for (let k = 0; k < 3; k++) {
  const p = [0, s1, s2 * PHI];
  ICO.push([0, 1, 2].map((i) => p[(i + 3 - k) % 3]));
}
const close = (a, b) => Math.abs(a - b) < 1e-9;
/** Its 30 edges and 20 faces (corner indices, each face counter-clockwise seen from outside). */
export const ICO_EDGES = [];
for (let i = 0; i < 12; i++) for (let j = i + 1; j < 12; j++) if (close(norm(add(ICO[i], scale(ICO[j], -1))), 2)) ICO_EDGES.push([i, j]);
const isEdge = (i, j) => ICO_EDGES.some(([a, b]) => (a === i && b === j) || (a === j && b === i));
export const ICO_FACES = [];
for (let i = 0; i < 12; i++) for (let j = i + 1; j < 12; j++) for (let k = j + 1; k < 12; k++) {
  if (!(isEdge(i, j) && isEdge(j, k) && isEdge(i, k))) continue;
  ICO_FACES.push(dot(cross(add(ICO[j], scale(ICO[i], -1)), add(ICO[k], scale(ICO[i], -1))), ICO[i]) > 0 ? [i, j, k] : [i, k, j]);
}
/** The common midradius (= φ for edge 2) and its square. */
export const MID = PHI;
const MID2 = PHI * PHI;
const mid = (x, y) => scale(add(ICO[x], ICO[y]), 1 / 2);
/** I's face centre c, D's corner over it (c ρ²/|c|², the polar of I's face plane) and D's face centre F over I's corner x (x ρ²/|x|²). */
export const faceCentre = (t) => scale(ICO_FACES[t].reduce((s, i) => add(s, ICO[i]), [0, 0, 0]), 1 / 3);
export const dodecaCorner = (t) => { const c = faceCentre(t); return scale(c, MID2 / dot(c, c)); };
export const dodecaFaceCentre = (x) => scale(ICO[x], MID2 / dot(ICO[x], ICO[x]));
const otherFace = (t, x, y) => ICO_FACES.findIndex((f, u) => u !== t && f.includes(x) && f.includes(y));

/** The 120 cones: { t, x, y, five, three, two (unit directions), hand (±1: mirror images alternate), dKey, iKey, iPair }. */
export const CONES = [];
ICO_FACES.forEach((f, t) => {
  for (const x of f) for (const y of f) {
    if (x === y) continue;
    const five = unit(ICO[x]), three = unit(faceCentre(t)), two = unit(mid(x, y));
    const u = otherFace(t, x, y);
    CONES.push({ t, x, y, u, five, three, two, hand: Math.sign(dot(cross(five, three), two)),
      dKey: `${x}-${y}`, iKey: t, iPair: `${t}:${Math.min(x, y)}-${Math.max(x, y)}` });
  }
});

/** The cone (t, x, y) cut flat by D's face plane (s = −1) or I's face plane (s = +1): the tetrahedron (O, 5-fold, 3-fold, 2-fold). */
export function coneCut(cone, side) {
  const m = mid(cone.x, cone.y);
  return side < 0 ? [[0, 0, 0], dodecaFaceCentre(cone.x), dodecaCorner(cone.t), m] : [[0, 0, 0], ICO[cone.x], faceCentre(cone.t), m];
}
/** D's centre tetrahedron for the directed edge x→y (centre, face centre F_x, D's edge over xy) and I's Cleo-Icos for face t. */
export function dodecaTetra(x, y) {
  const t = ICO_FACES.findIndex((f) => f.includes(x) && f.includes(y)), u = otherFace(t, x, y);
  return [[0, 0, 0], dodecaFaceCentre(x), dodecaCorner(t), dodecaCorner(u)];
}
export const cleoIcos = (t) => [[0, 0, 0], ...ICO_FACES[t].map((i) => ICO[i])];
export const tetraVolume = ([a, b, c, d]) => {
  const u = add(b, scale(a, -1)), v = add(c, scale(a, -1)), w = add(d, scale(a, -1));
  return Math.abs(dot(u, cross(v, w))) / 6;
};
/** The exact volumes at the common midradius: D's tetrahedron 1/6 + √5/30, the Cleo-Icos 1/2 + √5/6, ratio (5 + √5)/2 = φ√5. */
export const VOLUME = { dodeca: 1 / 6 + Math.sqrt(5) / 30, cleo: 1 / 2 + Math.sqrt(5) / 6, ratio: (5 + Math.sqrt(5)) / 2 };

/** The distance from the centre, along the unit direction d, of the cone's outer surface at pairing s ∈ [−1, 1]: the midsphere at
 *  s = 0, D's face plane at s = −1 (through F_x, normal x), I's face plane at s = +1 (through c, normal c); straight between. */
export function radiusAt(cone, d, s) {
  if (s === 0) return MID;
  const plane = s < 0 ? MID2 / dot(d, ICO[cone.x]) : (() => { const c = faceCentre(cone.t); return dot(c, c) / dot(d, c); })();
  const a = Math.abs(s);
  return (1 - a) * MID + a * plane;
}
/** The outer surface's normal at d (the sphere's at s = 0, the cutting plane's at |s| = 1, blended between). */
export function normalAt(cone, d, s) {
  if (s === 0) return d;
  const n = unit(s < 0 ? ICO[cone.x] : faceCentre(cone.t)), a = Math.abs(s);
  return unit(add(scale(d, 1 - a), scale(n, a)));
}
/** A point of the triangle by weights on its corners (5-fold, 3-fold, 2-fold), as a unit direction: on each side it runs along the
 *  great circle (the mirror) through the two corners. */
export const dirAt = (cone, w5, w3, w2) => unit(add(add(scale(cone.five, w5), scale(cone.three, w3)), scale(cone.two, w2)));

/** The three axes the view can look down, round one corner x0 = (0, 1, φ), one face t0 on it and its edge to (0, −1, φ). */
export const X0 = ICO.findIndex((p) => close(p[0], 0) && close(p[1], 1) && close(p[2], PHI));
export const Y0 = ICO.findIndex((p) => close(p[0], 0) && close(p[1], -1) && close(p[2], PHI));
export const T0 = ICO_FACES.findIndex((f, t) => f.includes(X0) && f.includes(Y0) && faceCentre(t)[0] > 0);
export const AXES = { 5: unit(ICO[X0]), 3: unit(faceCentre(T0)), 2: unit(mid(X0, Y0)) };

/** The family card's preview: the 120 triangles' sides on the midsphere (the 15 great circles), as short chords. */
export function heptaConesPreviewEdges() {
  const out = [], N = 4;
  for (const c of CONES) {
    if (c.hand < 0) continue;   // each side is shared by two triangles: one of each pair of mirror images draws them
    for (const [a, b] of [[c.five, c.three], [c.five, c.two], [c.three, c.two]]) {
      for (let k = 0; k < N; k++) {
        const p = unit(add(scale(a, 1 - k / N), scale(b, k / N))), q = unit(add(scale(a, 1 - (k + 1) / N), scale(b, (k + 1) / N)));
        out.push([p, q].map((v) => [v[0], v[2], -v[1]]));
      }
    }
  }
  return out;
}
