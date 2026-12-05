// Penta-die ↔ Goldberg GP(2,1) (DICTO 2026-12-05: "this would be an interesting die to change into a regular Goldberg with
// Scutoid-Frusta and back again"; study k-research/studies/2026-12-06-penta-die-goldberg-morph). Pure geometry (no three.js), checked
// in tests/unit/penta-gp.test.mjs against the study's 21 samples.
// The solid at slider value t in [-1, 1] is the intersection of 72 half-spaces n·x <= h: the 12 five-fold normals at depth h5 and the
// I-orbit of u(theta, eps) = cos eps (cos theta D + sin theta D⊥) + sin eps m at depth h6 (D = (0, φ, 1)/|·|, D⊥ toward (1, φ², 0) in
// the mirror plane of the arc D–I, m that mirror's unit normal). The four parameters run linearly in |t| from the Penta-die (t = 0) to
// the canonical GP(2,1) (t = 1, all 210 edges tangent to the unit sphere); for t < 0 eps changes sign, giving the mirror image GP(1,2).
// Every corner is computed live, exactly as the point on its three planes (corner triples of the hand: penta-gp-data.js); at t = 0 the
// two corners of each of the 30 new edges coincide (the Penta-die's 30 four-face corners), so the same labels animate continuously.
// The layer: the morph's surfaces stacked radially, level k = 0..K the solid at t·k/K scaled by 1 + 0.6 k/K, the Penta-die inside;
// one cell per face (60 Scutoid-Frusta, pentagon on the Penta-die to hexagon outside; 12 frusta on the five-fold axes), its side walls
// ruled between levels, each quadrilateral split into four triangles from its centre (as the study's scripts/layer.py).
import { ROT_CODES, P0, P1, FACES_PLUS, TRIPLES_PLUS, FACES_MINUS, TRIPLES_MINUS } from './penta-gp-data.js';

const PHI = (1 + Math.sqrt(5)) / 2;
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const unit = (a) => { const l = Math.hypot(...a); return a.map((x) => x / l); };
const VALUES = [0, 1 / 2, PHI / 2, 1 / (2 * PHI), 1];
/** The 60 rotations of I in the dice frame (3 × 3, row by row), exact from their codes. */
export const ROT = ROT_CODES.map((c) => [0, 1, 2].map((r) => [0, 1, 2].map((k) => Math.sign(c[3 * r + k]) * VALUES[Math.abs(c[3 * r + k])])));
const apply = (g, v) => g.map((row) => dot(row, v));
export const D = unit([0, PHI, 1]);
const I = unit([1, PHI * PHI, 0]);
export const DPERP = unit(I.map((x, k) => x - dot(I, D) * D[k]));
/** The unit normal of the mirror holding the arc D–I; reflecting in it carries the solid at t to the solid at −t. */
export const MIRROR = unit(cross(D, I));
export const reflect = (p) => { const s = 2 * dot(p, MIRROR); return p.map((x, k) => x - s * MIRROR[k]); };
/** The 12 five-fold normals, in the order of the faces 0–11 (the unique images of D under ROT, in ROT's order). */
export const PENT = [];
for (const g of ROT) { const w = apply(g, D); if (!PENT.some((x) => Math.max(...x.map((y, k) => Math.abs(y - w[k]))) < 1e-9)) PENT.push(w); }
/** Axes to look down: 5-fold (a pentagon's centre), 3-fold and 2-fold. */
export const AXES = { 5: D, 3: unit([1, 1, 1]), 2: [0, 0, 1] };
export const LEVELS = 10, THICK = 0.6;

/** (theta, eps, h5, h6) at slider value t: linear in |t|, eps with the sign of t. */
export function paramsAt(t) {
  const a = Math.min(1, Math.abs(t)), p = P0.map((x, k) => x + a * (P1[k] - x));
  if (t < 0) p[1] = -p[1];
  return p;
}
export function normalsAt(theta, eps) {
  const u = [0, 1, 2].map((k) => Math.cos(eps) * (Math.cos(theta) * D[k] + Math.sin(theta) * DPERP[k]) + Math.sin(eps) * MIRROR[k]);
  return [...PENT, ...ROT.map((g) => apply(g, u))];
}
// the point on three planes n·x = h (Cramer's rule)
function meet(N, H, [i, j, k]) {
  const a = N[i], b = N[j], c = N[k], bc = cross(b, c), ca = cross(c, a), ab = cross(a, b), det = dot(a, bc);
  return [0, 1, 2].map((m) => (H[i] * bc[m] + H[j] * ca[m] + H[k] * ab[m]) / det);
}
/** The hand used at t: GP(2,1) for t >= 0 (at t = 0 its labels, with the new edges of length 0), GP(1,2) for t < 0. */
export const handOf = (t) => (t < 0 ? { faces: FACES_MINUS, triples: TRIPLES_MINUS } : { faces: FACES_PLUS, triples: TRIPLES_PLUS });
// the 30 new edges of each hand: the label pairs that coincide on the Penta-die
const NEW_EDGES = new Map();
function newEdgesOf(hand) {
  if (!NEW_EDGES.has(hand.triples)) {
    const p = paramsAt(0), N = normalsAt(p[0], p[1]), H = N.map((_, i) => (i < 12 ? p[2] : p[3]));
    const V = hand.triples.map((tr) => meet(N, H, tr)), pairs = [];
    for (let a = 0; a < V.length; a++) for (let b = a + 1; b < V.length; b++) if (Math.hypot(...V[a].map((x, k) => x - V[b][k])) < 1e-9) pairs.push([a, b]);
    NEW_EDGES.set(hand.triples, pairs);
  }
  return NEW_EDGES.get(hand.triples);
}

/**
 * The solid at slider value t, computed live by plane intersection: labelled corners (140; at t = 0 the 30 new edges have length 0),
 * the 72 faces as label lists, the 30 new edges as label pairs, and the solid with coinciding corners merged (`corners`, `faces`
 * for counting and drawing: 110 corners at t = 0, 140 otherwise). Optional scale r (the layer's levels).
 */
export function pentaGpAt(t, { hand = handOf(t), r = 1 } = {}) {
  const p = paramsAt(t), N = normalsAt(p[0], p[1]), H = N.map((_, i) => r * (i < 12 ? p[2] : p[3]));
  const labelled = hand.triples.map((tr) => meet(N, H, tr));
  const newEdges = newEdgesOf(hand);
  return { t, params: p, normals: N, depths: H, labelled, labelFaces: hand.faces, newEdges, ...merged(labelled, hand.faces) };
}
// merge coinciding corners (the new edges at t = 0): the polyhedron to count and draw
function merged(V, F, tol = 1e-9) {
  const id = [], corners = [];
  for (const v of V) {
    let k = corners.findIndex((c) => Math.abs(c[0] - v[0]) < tol && Math.abs(c[1] - v[1]) < tol && Math.abs(c[2] - v[2]) < tol);
    if (k < 0) { k = corners.length; corners.push(v); }
    id.push(k);
  }
  const faces = F.map((f) => f.map((v) => id[v]).filter((v, k, a) => v !== a[(k + a.length - 1) % a.length]));
  return { corners, faces, cornerOf: id };
}
/** The edges of a face list as unique sorted pairs. */
export function edgesOf(faces) {
  const s = new Set();
  for (const f of faces) for (let k = 0; k < f.length; k++) { const a = f[k], b = f[(k + 1) % f.length]; s.add(a < b ? `${a},${b}` : `${b},${a}`); }
  return [...s].map((e) => e.split(',').map(Number));
}
/** The corners where four faces meet (the Penta-die's 30 at t = 0; none otherwise), as merged corner indices. */
export function fourFaceCorners(P) {
  const deg = new Map();
  for (const f of P.faces) for (const v of f) deg.set(v, (deg.get(v) ?? 0) + 1);
  return [...deg].filter(([, d]) => d === 4).map(([v]) => v);
}

const area = (a, b, c) => Math.hypot(...cross(b.map((x, k) => x - a[k]), c.map((x, k) => x - a[k]))) / 2;
/**
 * The layer of 72 cells between the Penta-die (inside) and the solid at t scaled by 1 + THICK (outside), the levels the solids at
 * t·k/K scaled by 1 + THICK·k/K (one hand throughout, so the labels match). Each cell: its face index, kind ('frustum' for the 12 on
 * the five-fold axes; 'scutoidFrustum' for the other 60 once t ≠ 0, when their outer end is a hexagon), its inner and outer corner
 * counts, its centre, and its closed boundary as oriented triangles (outward, as the study's layer.py; zero-area ones dropped).
 */
export function pentaGpLayer(t, K = LEVELS) {
  const hand = handOf(t);
  const levels = Array.from({ length: K + 1 }, (_, k) => pentaGpAt((t * k) / K, { hand, r: 1 + (THICK * k) / K }).labelled);
  const isNew = new Set(newEdgesOf(hand).map(([a, b]) => `${a},${b}`));
  const X0 = levels[0], XK = levels[K], close = (a, b) => Math.hypot(...a.map((x, k) => x - b[k])) < 1e-12;
  const distinct = (X, f) => { const g = f.filter((v, k) => !close(X[v], X[f[(k + f.length - 1) % f.length]])); return g.length ? g : [f[0]]; };
  return hand.faces.map((f, i) => {
    const n = f.length, tris = [], inner = distinct(X0, f), outer = distinct(XK, f);
    for (let k = 1; k < outer.length - 1; k++) tris.push([XK[outer[0]], XK[outer[k]], XK[outer[k + 1]]]);
    for (let k = 1; k < inner.length - 1; k++) tris.push([X0[inner[0]], X0[inner[k + 1]], X0[inner[k]]]);
    for (let s = 0; s < n; s++) {
      const a = f[s], b = f[(s + 1) % n];
      for (let k = 0; k < K; k++) {
        const A0 = levels[k][a], B0 = levels[k][b], A1 = levels[k + 1][a], B1 = levels[k + 1][b];
        const Q = [0, 1, 2].map((m) => (A0[m] + B0[m] + A1[m] + B1[m]) / 4);
        for (const tr of [[A0, B0, Q], [B0, B1, Q], [B1, A1, Q], [A1, A0, Q]]) if (area(...tr) > 1e-14) tris.push(tr);
      }
    }
    const centre = [0, 1, 2].map((m) => f.reduce((s, v) => s + X0[v][m] + XK[v][m], 0) / (2 * n));
    // for drawing: the two ends, the rails (each corner label's path through the levels) and the new edge (outside) with its point on the Penta-die
    const rails = f.map((v) => levels.map((X) => X[v]));
    const marks = [];
    for (let s = 0; s < n; s++) { const a = f[s], b = f[(s + 1) % n]; if (isNew.has(a < b ? `${a},${b}` : `${b},${a}`)) marks.push({ outer: [XK[a], XK[b]], inner: X0[a] }); }
    return { face: i, kind: i < 12 || outer.length === 5 ? 'frustum' : 'scutoidFrustum', inner: inner.length, outer: outer.length, centre, tris,
      innerEnd: inner.map((v) => X0[v]), outerEnd: outer.map((v) => XK[v]), rails, marks };
  });
}
/** Signed volume enclosed by oriented triangles. */
export const volumeOf = (tris) => tris.reduce((s, [a, b, c]) => s + dot(a, cross(b, c)) / 6, 0);

/** The family card's preview: the solid at t = 1/2 (12 pentagons, 60 hexagons), its edges in the scene's axes. */
export function pentaGpPreviewEdges() {
  const P = pentaGpAt(0.5), s = (v) => [v[0], v[2], -v[1]];
  return edgesOf(P.faces).map(([a, b]) => [s(P.corners[a]), s(P.corners[b])]);
}
