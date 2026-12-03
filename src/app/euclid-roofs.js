// Euclid's roofs (DICTO 2026-12-03), a view of the Euclid–Kepler–Pacioli Cell Network (world-roof-fold.js): one solid, a cube with
// a roof on each of its six faces, the roof height h on one slider. Vertices (±1, ±1, ±1) and the cyclic permutations of
// (0, ±(1 + h), ±(1 − h²)) (DICTO's coordinates). h = 0: the cube, each face split in two by its ridge; h = 1/φ: the regular
// dodecahedron (Euclid, Elements XIII.17, builds it so, roofs on a cube); h = 1: the ridges shrink to points and each pair of
// pentagons becomes one rhombus, Kepler's rhombic dodecahedron. In cell units (the cube is the cell's, ±1). Checked in
// tests/unit/euclid-roofs.test.mjs.
const PHI = (1 + Math.sqrt(5)) / 2;
/** The stops: h and its name's key. */
export const ROOF_STOPS = [{ h: 0, key: 'cube' }, { h: 1 / PHI, key: 'dodeca' }, { h: 1, key: 'rhombic' }];
// the slider 0..1000, even between the stops
const KNOTS = [[0, 0], [500, 1 / PHI], [1000, 1]];
export const ROOF_STOP_U = { cube: 0, dodeca: 500, rhombic: 1000 };
export function roofHOfU(u) {
  for (let i = 1; i < KNOTS.length; i++) {
    const [u0, h0] = KNOTS[i - 1], [u1, h1] = KNOTS[i];
    if (u === u1) return h1;
    if (u <= u1) return h0 + ((h1 - h0) * (Math.max(u, u0) - u0)) / (u1 - u0);
  }
  return 1;
}
export const roofStopOf = (h) => ROOF_STOPS.find((s) => s.h === h) ?? null;
/** The cube: { vertices, faces } (faces as point lists). */
export function roofCube() {
  const faces = [];
  for (let k = 0; k < 3; k++) for (const s of [1, -1]) {
    const i = (k + 1) % 3, j = (k + 2) % 3, at = (a, b) => { const p = [0, 0, 0]; p[k] = s; p[i] = a; p[j] = b; return p; };
    faces.push([at(1, 1), at(-1, 1), at(-1, -1), at(1, -1)]);
  }
  return faces;
}
/** The six roofs at h: [{ axis, sign, faces: point lists (the sloped faces: two four-sided, two triangles), ridge: [a, b] }].
 *  The roof over the face x_k = s has its ridge along axis (k + 1) mod 3: the points with that coordinate ±(1 − h²), the next 0 and
 *  x_k = s(1 + h). At h = 1 the ridge is a point and the roof a square pyramid. */
export function roofsAt(h) {
  const out = [];
  for (let k = 0; k < 3; k++) for (const s of [1, -1]) {
    const i = (k + 1) % 3, j = (k + 2) % 3;
    const at = (a, b, c) => { const p = [0, 0, 0]; p[i] = a; p[j] = b; p[k] = c; return p; };
    const r = 1 - h * h, top = s * (1 + h);
    const R1 = at(r, 0, top), R2 = at(-r, 0, top);
    const C = (a, b) => at(a, b, s);
    out.push({ axis: k, sign: s, ridge: [R1, R2], faces: [
      [C(1, 1), C(-1, 1), R2, R1],      // the side towards +j
      [C(-1, -1), C(1, -1), R1, R2],    // the side towards −j
      [C(1, -1), C(1, 1), R1],          // the gable at +i
      [C(-1, 1), C(-1, -1), R2],        // the gable at −i
    ] });
  }
  return out;
}
/** The solid's 20 vertices at h (DICTO's list). */
export function roofVertices(h) {
  const V = [];
  for (const x of [1, -1]) for (const y of [1, -1]) for (const z of [1, -1]) V.push([x, y, z]);
  for (const a of [1, -1]) for (const b of [1, -1]) {
    const p = [0, a * (1 + h), b * (1 - h * h)];
    V.push(p, [p[2], p[0], p[1]], [p[1], p[2], p[0]]);
  }
  return V;
}
