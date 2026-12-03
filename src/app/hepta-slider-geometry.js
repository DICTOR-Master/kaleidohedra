// The Heptahedron Slider (DICTO 2026-12-03: "an app with a slider that changes the Platonic solids according to changing the
// heptahedron"): the geometry of world-hepta-slider.js. One number moves the piece: q, the number of pieces round the edge O–X1 at
// the centre, q = 360°/δ with δ the tetrahedron's dihedral angle along O–X1.
//
// The piece H(θ) (paper #126, The DICTO Heptahedra): a tetrahedron O X1 X2 X3 with |OXi| equal and every angle XiOXj = θ, each Xi cut
// off a third of the way along its edges (heptaPiece in krp-core's hepta.js). cos δ = cos θ / (1 + cos θ), so
// cos θ = cos δ / (1 − cos δ): q = 3 is the tetrahedron's piece (θ = arccos(−1/3)), q = 4 the octahedron's (θ = 90°, half a cube),
// q = 5 the icosahedron's (θ = arccos(1/√5), DICTO's Cleo-Icos), and q = 2π / arccos(1/3) ≈ 5.104 the regular-tetrahedron piece
// (θ = 60°, Conway and Torquato 2006), which never closes round an edge (Aristotle's error). Every value fills space with its point
// reflection (#126, Corollary 2: the pair is the parallelepiped on (2/3)Xi).
//
// Scale as in hepta.js: |XiXj| = 3, so the hexagon is regular with edge 1 at every θ and each stop's piece is the app's own
// DICTO Heptahedron T, O or I. Checked in tests/unit/hepta-slider.test.mjs.
import { heptaPiece, heptaReflected, heptaCell, heptaTetrahedra } from '../krp-core/src/polyhedra/hepta.js';

const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const scale = (a, s) => a.map((x) => x * s);

/** The regular piece's q: 2π / arccos(1/3). */
export const Q_REGULAR = (2 * Math.PI) / Math.acos(1 / 3);
/** The stops: the three pieces that close round a centre, and the regular piece that does not. key: the solid (T, O, I) or 'regular'. */
export const HEPTA_SLIDER_STOPS = [
  { q: 3, key: 'T', pieces: 4 },
  { q: 4, key: 'O', pieces: 8 },
  { q: 5, key: 'I', pieces: 20 },
  { q: Q_REGULAR, key: 'regular', pieces: null },
];
// The slider: 0..1000, piecewise even between q = 2.3, the four stops and q = 5.8, so each stretch (even the short 5 → 5.104) has
// the same room. Near q = 2 and q = 6 the piece goes flat.
const KNOTS = [[0, 2.3], [200, 3], [400, 4], [600, 5], [800, Q_REGULAR], [1000, 5.8]];
export const STOP_U = { T: 200, O: 400, I: 600, regular: 800 };
export function qOfU(u) {
  for (let i = 1; i < KNOTS.length; i++) {
    const [u0, q0] = KNOTS[i - 1], [u1, q1] = KNOTS[i];
    if (u === u1) return q1;
    if (u <= u1) return q0 + ((q1 - q0) * (Math.max(u, u0) - u0)) / (u1 - u0);
  }
  return KNOTS[KNOTS.length - 1][1];
}
/** The stop at q (exact: only the stops' own values), or null. */
export const stopOf = (q) => HEPTA_SLIDER_STOPS.find((s) => s.q === q) ?? null;
/** δ, the dihedral angle along O–X1 (radians). */
export const deltaOf = (q) => (2 * Math.PI) / q;
/** θ, the angle between two edges at O (radians): cos θ = cos δ / (1 − cos δ). */
export function thetaOf(q) {
  const c = Math.cos(deltaOf(q));
  return Math.acos(Math.max(-1, Math.min(1, c / (1 - c))));
}
/** The tetrahedron [O, X1, X2, X3] at q: O at the origin, the three edges round the y axis, |XiXj| = 3. */
export function heptaTetrahedronAt(q) {
  const th = thetaOf(q), L = 3 / (2 * Math.sin(th / 2));
  const c2 = (1 + 2 * Math.cos(th)) / 3, ca = Math.sqrt(Math.max(0, c2)), sa = Math.sqrt(Math.max(0, 1 - c2));
  const X = [0, 1, 2].map((i) => { const a = (2 * Math.PI * i) / 3 + Math.PI / 6; return [L * sa * Math.cos(a), -L * ca, L * sa * Math.sin(a)]; });
  return [[0, 0, 0], ...X];
}
// Rotation of p about the line through the origin along unit u by angle a (Rodrigues).
function rotate(p, u, a) {
  const c = Math.cos(a), s = Math.sin(a), d = dot(u, p);
  const x = [u[1] * p[2] - u[2] * p[1], u[2] * p[0] - u[0] * p[2], u[0] * p[1] - u[1] * p[0]];
  return [0, 1, 2].map((i) => p[i] * c + x[i] * s + u[i] * d * (1 - c));
}
// The perpendicular part of p to unit u.
const perp = (p, u) => sub(p, scale(u, dot(p, u)));
/** The turn about O–X1 that carries the half-plane of X2 onto that of X3: { u, sign }. */
function edgeTurn(T) {
  const u = scale(T[1], 1 / Math.hypot(...T[1])), p2 = perp(T[2], u), p3 = perp(T[3], u);
  return { u, sign: dot(rotate(p2, u, 0.3), p3) > dot(p2, p3) ? 1 : -1 };
}

/** One piece at q: { vertices, faces } (7 faces: 3 triangles, 3 pentagons, 1 hexagon). */
export const pieceAt = (q) => heptaPiece(heptaTetrahedronAt(q));

/** The body round the centre. At q = 3, 4, 5 every piece of {3, q} (one per centre-to-face pyramid of the tetrahedron, octahedron,
 *  icosahedron: 4, 8, 20), closed; elsewhere floor(q) pieces turned by δ about O–X1 and the gap they leave, { pieces, gap, gapDeg }. */
export function bodyAt(q) {
  const st = stopOf(q);
  if (st && st.key !== 'regular') return { pieces: heptaTetrahedra(st.key).map((T) => heptaPiece(T)), gap: null, gapDeg: 0, closed: true };
  const T = heptaTetrahedronAt(q), H = heptaPiece(T), { u, sign } = edgeTurn(T), d = deltaOf(q), n = Math.floor(q + 1e-9);
  const pieces = [];
  for (let k = 0; k < n; k++) pieces.push({ vertices: H.vertices.map((v) => rotate(v, u, sign * k * d)), faces: H.faces });
  const gapAngle = 2 * Math.PI - n * d;
  // a frame for showing it: the edge O–X1 (axis) and the direction across the middle of the gap (gapMid), both unit
  const p2 = perp(T[2], u), gapMid = rotate(scale(p2, 1 / Math.hypot(...p2)), u, sign * (n * d + gapAngle / 2));
  return { pieces, gap: gapAngle > 1e-9 ? gapWedge(H, u, sign, n * d, gapAngle) : null, gapDeg: (gapAngle * 180) / Math.PI, closed: false, axis: u, gapMid };
}
// The gap: the piece's face O X1 X2 (the pentagon through the edge) swept round O–X1 from where the last piece ends to where the
// first begins, in steps of at most 4°. { vertices, faces, edges }: the outline edges only (the two pentagons and the arcs).
function gapWedge(H, u, sign, from, angle) {
  // the pentagon through O, X1 and X2: heptaPiece's vertex order is 0 = O, then (2/3)Xi + (1/3)Xj for i = 1, 2, 3 and j over the other
  // three corners (O first), so vertex 1 is X1's towards O (on the edge O–X1) and vertex 4 is X2's towards O
  const onAxis = (v) => Math.hypot(...perp(v, u)) < 1e-9;
  const face = H.faces.find((f) => f.length === 5 && f.includes(0) && f.includes(1) && f.includes(4));
  const steps = Math.max(2, Math.ceil(angle / ((4 * Math.PI) / 180)));
  const V = [], rings = [];
  for (let s = 0; s <= steps; s++) {
    const a = sign * (from + (angle * s) / steps);
    rings.push(face.map((i) => { V.push(rotate(H.vertices[i], u, a)); return V.length - 1; }));
  }
  const m = face.length, F = [[...rings[0]].reverse(), rings[steps]], E = [];
  for (let s = 0; s < steps; s++) for (let j = 0; j < m; j++) {
    const a = rings[s][j], b = rings[s][(j + 1) % m], c = rings[s + 1][(j + 1) % m], d = rings[s + 1][j];
    F.push([a, b, c, d]);
    if (!onAxis(V[a])) E.push([a, d]);
  }
  for (const r of [rings[0], rings[steps]]) for (let j = 0; j < m; j++) E.push([r[j], r[(j + 1) % m]]);
  return { vertices: V, faces: F, edges: E };
}
/** The tiling block: the 2 × 2 × 2 parallelepipeds on (2/3)Xi, each the piece and its point reflection: 16 pieces,
 *  [{ vertices, faces, half: 'piece' | 'partner', cell: [i, j, k] }]. */
export function tilingAt(q, n = 2) {
  const T = heptaTetrahedronAt(q), { a } = heptaCell(T), H = heptaPiece(T), R = heptaReflected(T), out = [];
  for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) for (let k = 0; k < n; k++) {
    const t = add(add(scale(a[0], i), scale(a[1], j)), scale(a[2], k));
    for (const [P, half] of [[H, 'piece'], [R, 'partner']]) out.push({ vertices: P.vertices.map((v) => add(v, t)), faces: P.faces, half, cell: [i, j, k] });
  }
  return out;
}
/** The slider's position for a link's stop (t, o, i, regular), or null. */
export const heptaSliderStopU = (key) => STOP_U[{ t: 'T', o: 'O', i: 'I', regular: 'regular' }[String(key).toLowerCase()]] ?? null;
/** The menu card's turning preview: the piece's edges at the icosahedron's stop. */
export function heptaSliderPreviewEdges() {
  const H = pieceAt(5), out = [];
  for (const f of H.faces) f.forEach((k, i) => { const j = f[(i + 1) % f.length]; if (k < j) out.push([H.vertices[k], H.vertices[j]]); });
  return out;
}
