// The Heptahedron Slider (DICTO 2026-12-03: "you adjust the heptahedra to one of five points, and then you expand, it creates a
// different hull"; "morph between stops, filled skins for expand"): the geometry of world-hepta-slider.js.
//
// Slider 1, the piece: five stops in DICTO's order D, I, C, T, O, evenly spaced (s = 0 .. 4, s = u / 250); at each stop the piece is
// that solid's DICTO Heptahedron (paper #126; krp-core hepta.js: heptaTetrahedra, heptaPiece), and between two stops it morphs. The
// morph moves the defining tetrahedron O X1 X2 X3 (kept corner O first; for D and C X1 is the face centre, X2 and X3 the ends of the
// edge, as in hepta.js; every tetrahedron labelled positively, X2 and X3 swapped where hepta.js lists it the other way, which the
// piece's mirror plane through O and X1 allows) and cuts it at a third as always, so every in-between piece is again the half of its parallelepiped on
// (2/3)(Xi − O) and fills space with its point reflection (#126, Corollary 2). The tetrahedron is moved through its shape: the Gram
// matrix G = [(Xi − O)·(Xj − O)] of each stop is scaled to det G = 1 (equal volume), the two neighbours' are mixed linearly (a mix of
// positive definite matrices stays positive definite, so the tetrahedron never goes flat), scaled back to det 1, and the volume is
// then taken linearly from one stop's to the next's, so each stop is the app's own piece at the app's own size. The tetrahedron is
// rebuilt from G (Cholesky) and turned so the face X1 X2 X3 lies level under O and X1 points the same way throughout: no spin.
//
// Slider 2, expand (#126, Theorem 7): at a stop, per tetrahedron of the solid, the pieces H + Σ ni ai (Σ n ≤ d) and the window
// pieces H′ + Σ mi ai (Σ m ≤ d − 1), H′ the point reflection of H through its parallelepiped's centre: the build filled to depth d.
// Skin k (the pieces with Σ n = k and the windows with Σ m = k − 1) holds (k + 1)² pieces per tetrahedron, so depth d holds the
// body × (1 + 4 + … + (d + 1)²). Between the stops there is no build (the five solids have 60, 20, 24, 4, 8 tetrahedra).
// Checked in tests/unit/hepta-slider.test.mjs.
import { heptaPiece, heptaReflected, heptaCell, heptaTetrahedra, HEPTA_SOLID_KEYS, HEPTA_TETRAHEDRON, HEPTA_COLOURS } from '../krp-core/src/polyhedra/hepta.js';

const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const scale = (a, s) => a.map((x) => x * s);
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const unit = (a) => scale(a, 1 / Math.hypot(...a));
const det3 = (M) => M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]);

/** The five stops, D I C T O, at s = 0 .. 4. DICTO 2026-12-03 ("wide boundary of centre of builds so if you cross over you are in
 *  next build"): the 0..1000 track is five wide zones, one per stop (ZONE = 160 each, 80% of the track), with a narrow morph band
 *  (BAND = 50) between two zones. Anywhere in a zone s is that stop's whole number (the exact piece and its build); across a band s
 *  runs from one stop to the next. */
export const HEPTA_SLIDER_KEYS = HEPTA_SOLID_KEYS;
export const ZONE = 160, BAND = 50;
/** Each zone's [start, end] on the track (ends inclusive). */
export const ZONES = Object.fromEntries(HEPTA_SLIDER_KEYS.map((k, i) => [k, [i * (ZONE + BAND), i * (ZONE + BAND) + ZONE]]));
/** The middle of each zone (where a link opens it). */
export const STOP_U = Object.fromEntries(HEPTA_SLIDER_KEYS.map((k) => [k, (ZONES[k][0] + ZONES[k][1]) / 2]));
/** The slider's value s (0..4) at track position u: a whole number inside a zone, in between across a band. */
export function sOfU(u) {
  const x = Math.max(0, Math.min(1000, u));
  for (let i = 0; i < 5; i++) {
    const [z0, z1] = ZONES[HEPTA_SLIDER_KEYS[i]];
    if (x <= z1) return x >= z0 ? i : i - 1 + (x - (z0 - BAND)) / BAND;
  }
  return 4;
}
/** The stop at s (only exact whole values), or null. */
export const stopOf = (s) => (Number.isInteger(s) && s >= 0 && s <= 4 ? HEPTA_SLIDER_KEYS[s] : null);
/** The two neighbouring stops of s and how far along from the first: { a, b, f } (at a stop a = b and f = 0). */
export function neighboursOf(s) {
  const i = Math.min(3, Math.floor(s)), f = s - i;
  if (stopOf(s)) return { a: stopOf(s), b: stopOf(s), f: 0 };
  return { a: HEPTA_SLIDER_KEYS[i], b: HEPTA_SLIDER_KEYS[i + 1], f };
}
/** The number of tetrahedra (pieces of the body) of each solid: D 60, I 20, C 24, T 4, O 8. */
export const BODY = Object.fromEntries(HEPTA_SLIDER_KEYS.map((k) => [k, heptaTetrahedra(k).length]));
/** The deepest depth shown (D's depth 3 is 1800 pieces). DICTO 2026-12-03: on a small screen (a phone) D stops at depth 2 (840
 *  pieces); the other four go to 3 on every screen. */
export const MAX_DEPTH = 3, SMALL_SCREEN_DEPTH = { D: 2 };
/** The deepest depth shown for a solid, on a small screen or not. */
export const maxDepthOf = (key, small) => (small ? SMALL_SCREEN_DEPTH[key] ?? MAX_DEPTH : MAX_DEPTH);
/** Pieces in skin k ((k + 1)² per tetrahedron) and in the build filled to depth d. */
export const skinCount = (key, k) => BODY[key] * (k + 1) ** 2;
export const buildCount = (key, d) => { let n = 0; for (let k = 0; k <= d; k++) n += skinCount(key, k); return n; };

const gram = (T) => { const v = [1, 2, 3].map((i) => sub(T[i], T[0])); return v.map((a) => v.map((b) => dot(a, b))); };
// each stop's Gram matrix at det 1, and its tetrahedron's volume
const STOP_SHAPE = Object.fromEntries(HEPTA_SLIDER_KEYS.map((k) => {
  const G = gram(HEPTA_TETRAHEDRON[k]), d = det3(G);
  return [k, { G: G.map((r) => r.map((x) => x / Math.cbrt(d))), vol: Math.sqrt(d) / 6 }];
}));
// Cholesky G = L Lᵀ: the rows of L are three vectors with those lengths and angles, lower triangular with a positive diagonal, so
// positively oriented
function cholesky(G) {
  const L = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
  for (let i = 0; i < 3; i++) for (let j = 0; j <= i; j++) {
    let s = G[i][j];
    for (let k = 0; k < j; k++) s -= L[i][k] * L[j][k];
    L[i][j] = i === j ? Math.sqrt(s) : s / L[j][j];
  }
  return L;
}
/** The tetrahedron [O, X1, X2, X3] at s, in the slider's frame: O on top (+y), the face X1 X2 X3 level below it, X1 towards +z,
 *  the mean of the four corners at the origin. At a stop it is congruent (corner to corner, same orientation) to hepta.js's. */
export function heptaTetrahedronAt(s) {
  const { a, b, f } = neighboursOf(s), A = STOP_SHAPE[a], B = STOP_SHAPE[b];
  let G = A.G.map((r, i) => r.map((x, j) => (1 - f) * x + f * B.G[i][j]));
  const g = Math.cbrt(det3(G)), vol = (1 - f) * A.vol + f * B.vol;
  G = G.map((r) => r.map((x) => x / g));                                    // det 1: volume 1/6
  const k = Math.cbrt(6 * vol), v = cholesky(G).map((r) => scale(r, k));    // volume k³/6 = vol
  // the frame: up = from the face X1 X2 X3 towards O, forward = from the face's centre towards X1, level
  const n = unit(cross(sub(v[1], v[0]), sub(v[2], v[0]))), c = scale(add(add(v[0], v[1]), v[2]), 1 / 3);
  const up = dot(n, c) > 0 ? scale(n, -1) : n, w = sub(v[0], c), fwd = unit(sub(w, scale(up, dot(w, up)))), side = cross(up, fwd);
  const P = [[0, 0, 0], ...v].map((p) => [dot(p, side), dot(p, up), dot(p, fwd)]);
  const m = scale(P.reduce(add, [0, 0, 0]), 1 / 4);
  return P.map((p) => sub(p, m));
}
/** The piece at s: { vertices, faces } (7 faces: 3 triangles, 3 pentagons, 1 hexagon). */
export const pieceAt = (s) => heptaPiece(heptaTetrahedronAt(s));

/** The build of a solid filled to depth d (#126, Theorem 7), in hepta.js's frame (the solid's centre at the origin):
 *  [{ vertices, faces, skin, window }] — skin k = Σ n for a piece, Σ m + 1 for a window piece. */
export function buildAt(key, d) {
  const out = [];
  const offsets = (k) => { const o = []; for (let i = 0; i <= k; i++) for (let j = 0; i + j <= k; j++) o.push([i, j, k - i - j]); return o; };
  for (const T of heptaTetrahedra(key)) {
    const { a } = heptaCell(T), H = heptaPiece(T), R = heptaReflected(T);
    const at = (P, n) => { const t = add(add(scale(a[0], n[0]), scale(a[1], n[1])), scale(a[2], n[2])); return P.vertices.map((v) => add(v, t)); };
    for (let k = 0; k <= d; k++) {
      for (const n of offsets(k)) out.push({ vertices: at(H, n), faces: H.faces, skin: k, window: false });
      if (k >= 1) for (const m of offsets(k - 1)) out.push({ vertices: at(R, m), faces: R.faces, skin: k, window: true });
    }
  }
  return out;
}
/** The tiling block at s: the 2 × 2 × 2 parallelepipeds on (2/3)(Xi − O), each the piece and its point reflection: 16 pieces,
 *  [{ vertices, faces, half: 'piece' | 'partner', cell: [i, j, k] }]. */
export function tilingAt(s, n = 2) {
  const T = heptaTetrahedronAt(s), { a } = heptaCell(T), H = heptaPiece(T), R = heptaReflected(T), out = [];
  for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) for (let k = 0; k < n; k++) {
    const t = add(add(scale(a[0], i), scale(a[1], j)), scale(a[2], k));
    for (const [P, half] of [[H, 'piece'], [R, 'partner']]) out.push({ vertices: P.vertices.map((v) => add(v, t)), faces: P.faces, half, cell: [i, j, k] });
  }
  return out;
}
/** The morph bands' one colour (DICTO 2026-12-03): a neutral grey, not either neighbour's. */
export const MORPH_GREY = 0xa0a0a0;
/** The colour at s: the element colour at a stop; in a morph band the neutral grey. */
export const colourAt = (s) => HEPTA_COLOURS[stopOf(s)] ?? MORPH_GREY;
/** The slider's position for a link's stop (d, i, c, t, o), or null. */
export const heptaSliderStopU = (key) => STOP_U[String(key ?? '').toUpperCase()] ?? null;
/** The menu card's turning preview: the edges of DICTO Heptahedron D. */
export function heptaSliderPreviewEdges() {
  const H = pieceAt(0), out = [];
  for (const f of H.faces) f.forEach((k, i) => { const j = f[(i + 1) % f.length]; if (k < j) out.push([H.vertices[k], H.vertices[j]]); });
  return out;
}
