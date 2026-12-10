// Euclid's roofs · the 20 truncated triangles (DICTO 2026-12-09: "they are planes ... parallel pairs either side of the centre"; "yes
// add it to the app"), a view of the Euclid–Kepler–Pacioli Cell Network (world-roof-fold.js) on Euclid's roofed cube
// (euclid-roofs.js). At h = 1/φ the roofed cube is the regular dodecahedron (cube edge 2, edge 2/φ, circumradius √3). Along each of
// its 10 three-fold axes the 20 corners lie in layers 1, 3, 6, 6, 3, 1; the two six-corner layers are parallel planes at ±√3/3, and
// each is a truncated triangle: all six angles 120°, sides alternating 2/φ (a dodecahedron edge) and 2 (a pentagon diagonal; for 12
// of the 20 one of these is an edge of Euclid's cube). The slabs between the 10 pairs meet in a regular icosahedron of edge 2/φ²
// (the heart: its face planes are the 20 planes); each plane cuts the circumsphere in a small circle of angular radius arccos(1/3);
// the 60 pit walls of Vacuus-Solid (dodecahedron, 5 − 2√5) lie in the 20 planes, 3 in each, their 12 tips the heart's corners.
// Through the centre: 10 regular hexagons (side φ, across the three-fold axes, midway between each pair) and 45 irregular ones (15 mirror
// planes, 30 with two opposite pentagon diagonals). Off h = 1/φ the same six corners are no longer in one plane. Exact study: k-research studies/2026-12-09-roof-paths (layers.py,
// exact.py). Checked in tests/unit/roof-truncated-triangles.test.mjs.
import { roofVertices, roofsAt } from './euclid-roofs.js';

const PHI = (1 + Math.sqrt(5)) / 2;
export const TT_H = 1 / PHI;
const R3 = Math.sqrt(3);
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const scale = (a, s) => a.map((c) => c * s);
const unit = (a) => scale(a, 1 / Math.hypot(...a));
const centroid = (P) => scale(P.reduce(add), 1 / P.length);

// The ten three-fold axes (the directions of the corners, one of each ± pair), in the order of the study's cards (figs.py): the
// highlighted pair's axis first, so the colours below match the cards. Six pass through roof points (planes through a cube edge),
// four are the cube's diagonals (planes across a diagonal).
export const TT_AXES = [[1 / PHI, 0, PHI], [-1 / PHI, 0, PHI], [1, -1, 1], [1, 1, 1], [PHI, -1 / PHI, 0], [1, 1, -1], [0, PHI, -1 / PHI],
  [-1, 1, 1], [0, PHI, 1 / PHI], [PHI, 1 / PHI, 0]].map(unit);
// The axis colours are labels only (the cards' neutral palette, the lattice-cell label palette's first ten).
export const TT_AXIS_COLOURS = [0xd6b46a, 0x7f93a8, 0xc99e95, 0x9c7448, 0x8f8a80, 0x6f9a8d, 0xa87ca0, 0xc8c39a, 0xb8604f, 0xe3d3b8];
// The four hexagon kinds, read by their sides (DICTO 2026-12-09: "4 long sides and two short, and three long and three short"): the
// truncated triangles keep their axis colours above; the three central kinds one label colour each (neutral, no solid's colour).
export const HEX_KIND_COLOURS = { regular: 0xefe6d2, mirror: 0xd98c5f, diagonal: 0x6fb3b8 };
// The solids in the app's colours for them (as the cards): dodecahedron violet (its edges a lighter violet when shown firm), cube
// green, icosahedron blue.
export const TT_COLOURS = { dodecaFirm: 0xb593e6, dodeca: 0x8a5cc4, cube: 0x488e48, ico: 0x3a70cd, icoEdge: 0x1f3f78, wallEdge: 0x2b261e };

// a frame (u, w) in the plane perpendicular to n
const planeFrame = (n) => { const u = unit(Math.abs(n[0]) < 0.9 ? cross(n, [1, 0, 0]) : cross(n, [0, 1, 0])); return [u, cross(n, u)]; };
const around = (P, n, c) => { const [u, w] = planeFrame(n); return (i) => Math.atan2(dot(sub(P[i], c), w), dot(sub(P[i], c), u)); };

let planesCache = null;
/** The 20 planes at h = 1/φ, pair by pair (axis k: the + side, then the − side): [{ axis, side, normal, distance, corners }],
 *  corners: the six corner indices of roofVertices in order around the plane. */
export function ttPlanes() {
  if (planesCache) return planesCache;
  const V = roofVertices(TT_H), d = R3 / 3, out = [];
  TT_AXES.forEach((n, axis) => {
    for (const side of [1, -1]) {
      const normal = scale(n, side);
      const idx = V.map((_, i) => i).filter((i) => Math.abs(dot(V[i], normal) - d) < 1e-9);
      const c = scale(normal, d), ang = around(V, normal, c);
      out.push({ axis, side, normal, distance: d, corners: idx.sort((a, b) => ang(a) - ang(b)), cubeCorners: idx.filter((i) => i < 8).length });
    }
  });
  return (planesCache = out);
}
/** The heights of the 20 corners along axis k at h = 1/φ, grouped into layers (sizes from top to bottom). */
export function layerSizes(k) {
  const V = roofVertices(TT_H), hs = V.map((v) => dot(v, TT_AXES[k])).sort((a, b) => b - a), sizes = [];
  hs.forEach((x, i) => { if (i && Math.abs(x - hs[i - 1]) < 1e-9) sizes[sizes.length - 1]++; else sizes.push(1); });
  return sizes;
}

// least-squares plane of a point set: its normal is the covariance's eigenvector of least eigenvalue (Jacobi rotations, 3 × 3)
function fitPlane(P) {
  const c = centroid(P), A = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
  for (const p of P) { const q = sub(p, c); for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) A[i][j] += q[i] * q[j]; }
  const E = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];
  for (let sweep = 0; sweep < 50; sweep++) {
    let off = 0;
    for (let p = 0; p < 2; p++) for (let q = p + 1; q < 3; q++) off += A[p][q] ** 2;
    if (off < 1e-30) break;
    for (let p = 0; p < 2; p++) for (let q = p + 1; q < 3; q++) {
      if (Math.abs(A[p][q]) < 1e-300) continue;
      const th = (A[q][q] - A[p][p]) / (2 * A[p][q]), tt = Math.sign(th || 1) / (Math.abs(th) + Math.sqrt(th * th + 1));
      const cs = 1 / Math.sqrt(tt * tt + 1), sn = tt * cs;
      for (let k = 0; k < 3; k++) { const a = A[k][p], b = A[k][q]; A[k][p] = cs * a - sn * b; A[k][q] = sn * a + cs * b; }
      for (let k = 0; k < 3; k++) { const a = A[p][k], b = A[q][k]; A[p][k] = cs * a - sn * b; A[q][k] = sn * a + cs * b; }
      for (let k = 0; k < 3; k++) { const a = E[k][p], b = E[k][q]; E[k][p] = cs * a - sn * b; E[k][q] = sn * a + cs * b; }
    }
  }
  const m = [0, 1, 2].reduce((best, i) => (A[i][i] < A[best][best] ? i : best), 0);
  return { normal: unit([E[0][m], E[1][m], E[2][m]]), centre: c };
}
/** The least-squares plane of a loop ({ normal, centre }) and each corner's foot on it (the slider view draws the plane and the drops). */
export function bestFitPlane(P) { const { normal, centre } = fitPlane(P); return { normal, centre, feet: P.map((p) => sub(p, scale(normal, dot(sub(p, centre), normal)))) }; }
/** How far six corners are from lying in one plane: the largest distance from their least-squares plane (0 when flat). */
export function flatnessDefect(P) { const { normal, centre } = fitPlane(P); return Math.max(...P.map((p) => Math.abs(dot(sub(p, centre), normal)))); }

/** The 20 six-corner loops at roof height h (the corners chosen at h = 1/φ, followed along the slider): [{ axis, side, points,
 *  defect }]. Flat (defect 0) only at h = 1/φ. */
export function ttLoops(h = TT_H) {
  const V = roofVertices(h);
  return ttPlanes().map((p) => { const points = p.corners.map((i) => V[i]); return { axis: p.axis, side: p.side, points, defect: flatnessDefect(points) }; });
}

/** The solid at h: its faces (the roofs' sloped faces, in pairs and gables that make the 12 pentagons) and its 30 edges (6 ridges, 24
 *  slants; the cube's edges are face diagonals, not edges). */
export function roofedSolid(h) {
  const R = roofsAt(h), faces = R.flatMap((r) => r.faces), edges = [], seen = new Set();
  const isCube = (p) => p.every((c) => Math.abs(Math.abs(c) - 1) < 1e-12);
  const key = (p) => p.map((c) => Math.round(c * 1e9) + 0).join();
  for (const f of faces) f.forEach((a, i) => {
    const b = f[(i + 1) % f.length];
    if (Math.hypot(...sub(a, b)) < 1e-9 || (isCube(a) && isCube(b))) return;
    const k = [key(a), key(b)].sort().join('|');
    if (!seen.has(k)) { seen.add(k); edges.push([a, b]); }
  });
  return { faces, edges };
}
/** The cube's 12 edges. */
export function cubeEdges() {
  const C = roofVertices(0).slice(0, 8), E = [];
  for (let i = 0; i < 8; i++) for (let j = i + 1; j < 8; j++) if (Math.abs(Math.hypot(...sub(C[i], C[j])) - 2) < 1e-12) E.push([C[i], C[j]]);
  return E;
}
/** The 12 pentagons of the dodecahedron (h = 1/φ), each in order around its face: from each roof side, every corner in its plane. */
export function dodecaPentagons() {
  const V = roofVertices(TT_H);
  return roofsAt(TT_H).flatMap((r) => r.faces.slice(0, 2)).map((f) => {
    let n = unit(cross(sub(f[1], f[0]), sub(f[2], f[0]))); if (dot(n, f[0]) < 0) n = scale(n, -1);
    const d = dot(n, f[0]), P = V.filter((v) => Math.abs(dot(v, n) - d) < 1e-9), c = centroid(P), ang = around(P, n, c);
    return P.map((_, i) => i).sort((a, b) => ang(a) - ang(b)).map((i) => P[i]);
  });
}
export const WALL_T = 5 - 2 * Math.sqrt(5);
/** The pit walls of Vacuus-Solid (dodecahedron, 5 − 2√5): 60 triangles (an edge and the pit tip on the face's axis), each with the
 *  index of the plane (of ttPlanes) it lies in; and the 12 tips. */
export function pitWalls() {
  const F = dodecaPentagons(), tips = F.map((f) => scale(centroid(f), WALL_T)), planes = ttPlanes();
  const walls = F.flatMap((f, n) => f.map((a, i) => {
    const polygon = [a, f[(i + 1) % f.length], tips[n]];
    const plane = planes.findIndex((p) => polygon.every((q) => Math.abs(dot(q, p.normal) - p.distance) < 1e-9));
    return { polygon, plane, face: n };
  }));
  return { walls, tips };
}
/** The heart: the regular icosahedron between the 10 pairs (corners the 12 pit tips, edge 2/φ²); its faces, one in each of the 20
 *  planes ([{ polygon, plane }]), and its edges. */
export function heart() {
  const { tips } = pitWalls(), planes = ttPlanes();
  const faces = planes.map((p, plane) => {
    const P = tips.filter((v) => Math.abs(dot(v, p.normal) - p.distance) < 1e-9);
    const ang = around(P, p.normal, centroid(P));
    return { polygon: P.map((_, i) => i).sort((a, b) => ang(a) - ang(b)).map((i) => P[i]), plane };
  });
  const edges = [];
  for (let i = 0; i < 12; i++) for (let j = i + 1; j < 12; j++) if (Math.abs(Math.hypot(...sub(tips[i], tips[j])) - 2 / PHI ** 2) < 1e-9) edges.push([tips[i], tips[j]]);
  return { corners: tips, faces, edges };
}
/** Each plane's small circle on the circumsphere (radius √3): n points round it ([{ plane, axis, points }]). */
export function smallCircles(n = 96) {
  return ttPlanes().map((p, plane) => {
    const c = scale(p.normal, p.distance), r = Math.sqrt(3 - p.distance ** 2), [u, w] = planeFrame(p.normal);
    const points = Array.from({ length: n }, (_, k) => { const a = (2 * Math.PI * k) / n; return add(c, add(scale(u, r * Math.cos(a)), scale(w, r * Math.sin(a)))); });
    return { plane, axis: p.axis, points };
  });
}
/** Viewing directions as on the cards: one pair (its axis tipped 0.55 rad up), all 20 (oblique), along an axis (a hair off it). */
export function ttViewDir(kind, axis = 0) {
  const n = TT_AXES[axis];
  if (kind === 'pair') { const s = unit(cross(n, [0, 1, 0])); return unit(add(scale(n, Math.cos(0.55)), scale(cross(s, n), Math.sin(0.55)))); }
  if (kind === 'along') return unit(add(n, [0, 1e-3, 0]));
  // the stack (one axis: truncated triangle, regular hexagon, truncated triangle), drawn with its axis turned upright: seen a little
  // from above, so the three layers show as three open shapes one over another
  if (kind === 'stack') return unit([0.6, 0.42, 1]);
  return unit([0.42, 0.55, 1]);
}

// ---- the central hexagons (DICTO 2026-12-09: "hexagons that go through the centre and hexagons that don't"; "yes add the central
// hexagons to the app view"). Study: hexplanes.py, centralhex.py, axis_sections.py. ----
/** The section of the dodecahedron (h = 1/φ) by the plane n·x = d: its corners in order (corners of the solid on the plane, and the
 *  points where the plane crosses an edge), and which of them are the solid's corners. */
export function dodecaSection(n, d = 0) {
  const V = roofVertices(TT_H), { edges } = roofedSolid(TT_H), pts = [], isCorner = [];
  const near = (p) => pts.some((q) => Math.hypot(...sub(p, q)) < 1e-9);
  for (const v of V) if (Math.abs(dot(v, n) - d) < 1e-9 && !near(v)) { pts.push(v); isCorner.push(true); }
  for (const [a, b] of edges) {
    const sa = dot(a, n) - d, sb = dot(b, n) - d;
    if ((sa > 1e-9 && sb < -1e-9) || (sa < -1e-9 && sb > 1e-9)) { const p = add(a, scale(sub(b, a), sa / (sa - sb))); if (!near(p)) { pts.push(p); isCorner.push(false); } }
  }
  const c = centroid(pts), ang = around(pts, n, c), order = pts.map((_, i) => i).sort((a, b) => ang(a) - ang(b));
  return { points: order.map((i) => pts[i]), corners: order.map((i) => isCorner[i]) };
}
/** The 10 regular central hexagons, one across each three-fold axis through the centre (side φ, every angle 120°, no corner on it),
 *  midway between the axis's pair of truncated triangles: [{ axis, points }]. */
export function centralHexagons() { return TT_AXES.map((n, axis) => ({ axis, points: dodecaSection(n, 0).points })); }
let irregularCache = null;
/** The 45 irregular central hexagons, each through the centre, 4 corners and 2 edge points: 15 in mirror planes (two opposite
 *  dodecahedron edges among their sides) and 30 with two opposite pentagon diagonals. [{ kind: 'mirror' | 'diagonal', points }]. */
export function irregularCentralHexagons() {
  if (irregularCache) return irregularCache;
  const V = roofVertices(TT_H), out = [], seen = new Set();
  for (let a = 0; a < 20; a++) for (let b = a + 1; b < 20; b++) {
    const c = cross(V[a], V[b]); if (Math.hypot(...c) < 1e-9) continue;
    const n = unit(c), on = V.map((_, i) => i).filter((i) => Math.abs(dot(V[i], n)) < 1e-9), key = on.join();
    if (seen.has(key)) continue;
    seen.add(key);
    if (on.length !== 4) continue;
    const s = dodecaSection(n, 0);
    if (s.points.length !== 6) continue;
    const P = s.points, edgeSides = P.filter((p, i) => s.corners[i] && s.corners[(i + 1) % 6] && Math.abs(Math.hypot(...sub(P[(i + 1) % 6], p)) - 2 / PHI) < 1e-9).length;
    out.push({ kind: edgeSides === 2 ? 'mirror' : 'diagonal', points: P, normal: n });
  }
  return (irregularCache = out);
}

// ---- the view's toggles (DICTO 2026-12-09: "the views are all a bit too busy"): one thing at a time ----
/** The defaults: one pair of truncated triangles and the heart, nothing else (cube edges off, the roof at 1/φ is the world's). The
 *  mirror and diagonal hexagons show one cube's set at a time (ttCubeSet: 0..4, or 'all'; cube 1 = Euclid's cube); Align turns the
 *  view to see the most of them edge-on (ttAlign); Kaleidoscope (with the mirror hexagons) draws the 120 triangles (ttKaleido). */
export const TT_DEFAULTS = { ttPair: 0, ttTri: true, ttRegular: false, ttMirror: false, ttDiagonal: false, ttHeart: true, ttCircles: false, ttWalls: false,
  ttCombine: false, ttCube: false, ttStack: false, ttAlong: false, ttAlign: false, ttKaleido: false, ttCubeSet: 0 };
/** Exclusive groups: the four hexagon kinds (by their sides), and the heart, circles and walls. */
export const TT_GROUPS = [['ttTri', 'ttRegular', 'ttMirror', 'ttDiagonal'], ['ttHeart', 'ttCircles', 'ttWalls']];
/** Flip toggle k in view (changed in place). Within a group one is on at a time; with Combine, the last two turned on (order: the keys
 *  in the order they were turned on, kept by the caller). Combine off returns each group to its last one. Stack and Along exclude
 *  each other, and Align (with the mirror and diagonal hexagons) excludes both. */
export function ttToggle(view, k, order = []) {
  view[k] = !view[k];
  const G = TT_GROUPS.find((g) => g.includes(k));
  if (G) {
    const i = order.indexOf(k); if (i >= 0) order.splice(i, 1);
    if (view[k]) {
      order.push(k);
      const keep = new Set(view.ttCombine ? order.filter((x) => G.includes(x) && view[x]).slice(-2) : [k]);
      for (const x of G) if (x !== k && view[x] && !keep.has(x)) view[x] = false;
    }
  }
  if (k === 'ttCombine' && !view.ttCombine) for (const g of TT_GROUPS) {
    const on = g.filter((x) => view[x]);
    if (on.length > 1) { const last = [...order].reverse().find((x) => on.includes(x)) ?? on[0]; for (const x of on) if (x !== last) view[x] = false; }
  }
  if (k === 'ttStack' && view.ttStack) view.ttAlong = view.ttAlign = false;
  if (k === 'ttAlong' && view.ttAlong) view.ttStack = view.ttAlign = false;
  if (k === 'ttAlign' && view.ttAlign) view.ttStack = view.ttAlong = false;
  return view;
}

// ---- the central hexagons by cube (DICTO 2026-12-09: "the 2 long and 4 short networks less noisy"). Study:
// k-research studies/2026-12-09-frustruus-cube-dodeca (tension.py): the 30 diagonal-hexagon planes are exactly the diagonal mirror
// planes of the five cubes inscribed in the dodecahedron, 6 per cube; the 15 mirror hexagons lie in the dodecahedron's mirror planes,
// which are the five cubes' face-parallel mirror planes, 3 per cube. Checked in tests/unit/roof-truncated-triangles.test.mjs. ----
/** The cubes' colours, labels only (five muted hues spread round the wheel at about equal lightness, none a solid's app colour),
 *  cube 1 first. The reference cube's edges: a light grey (thin rods). */
export const CUBE_SET_COLOURS = [0x4fae9c, 0xc08a48, 0xc8708e, 0x6fa3c4, 0xa0a64c]; // teal, amber-brown, rose, slate-cyan, olive
export const CUBE_REF_EDGE = 0xd9d4c8;
let cubesCache = null;
/** The five cubes inscribed in the dodecahedron (h = 1/φ), Euclid's cube (corners (±1, ±1, ±1)) first: each is 4 of the 10
 *  three-fold axes at mutual angle arccos(1/3) (its diagonals). [{ axes, corners (8), edges (12 pairs of points), faceNormals (3, the
 *  edge directions: normals of its face-parallel mirrors), diagonalNormals (6, (e_i ± e_j)/√2: normals of its diagonal mirrors) }] */
export function fiveCubes() {
  if (cubesCache) return cubesCache;
  const A = TT_AXES, ok = (i, j) => Math.abs(Math.abs(dot(A[i], A[j])) - 1 / 3) < 1e-9, sets = [];
  for (let a = 0; a < 10; a++) for (let b = a + 1; b < 10; b++) for (let c = b + 1; c < 10; c++) for (let d = c + 1; d < 10; d++) {
    const s = [a, b, c, d]; if (s.every((i) => s.every((j) => i === j || ok(i, j)))) sets.push(s);
  }
  const euclid = sets.findIndex((s) => s.every((i) => A[i].every((x) => Math.abs(Math.abs(x) - 1 / R3) < 1e-12))); // corners (±1, ±1, ±1)
  const ordered = [sets[euclid], ...sets.filter((_, i) => i !== euclid)];
  return (cubesCache = ordered.map((axes) => {
    const corners = axes.flatMap((i) => [scale(A[i], R3), scale(A[i], -R3)]), edges = [], dirs = [];
    for (let i = 0; i < 8; i++) for (let j = i + 1; j < 8; j++) if (Math.abs(Math.hypot(...sub(corners[i], corners[j])) - 2) < 1e-9) {
      edges.push([corners[i], corners[j]]);
      const e = scale(sub(corners[j], corners[i]), 0.5);
      if (!dirs.some((x) => Math.abs(Math.abs(dot(x, e)) - 1) < 1e-9)) dirs.push(e);
    }
    const diagonalNormals = [];
    for (let i = 0; i < 3; i++) for (let j = i + 1; j < 3; j++) for (const s of [1, -1]) diagonalNormals.push(unit(add(dirs[i], scale(dirs[j], s))));
    return { axes, corners, edges, faceNormals: dirs, diagonalNormals };
  }));
}
/** Which cube a central hexagon belongs to: the cube with a mirror plane in the hexagon's plane (diagonal hexagons: a diagonal mirror;
 *  mirror hexagons: a face-parallel mirror), or −1. */
export function hexagonCube(x) {
  const par = (n) => Math.abs(Math.abs(dot(n, x.normal)) - 1) < 1e-9;
  return fiveCubes().findIndex((c) => (x.kind === 'diagonal' ? c.diagonalNormals : c.faceNormals).some(par));
}
/** The six five-fold axes: the directions of the face centres of this dodecahedron (corners (0, ±φ, ±1/φ) cyclic), which are
 *  (0, ±1, ±φ) and cyclic, one of each ± pair (checked against the pentagons' centres in the tests). */
export const FIVE_AXES = [[0, 1, PHI], [0, -1, PHI], [1, PHI, 0], [-1, PHI, 0], [PHI, 0, 1], [PHI, 0, -1]].map(unit);
/** Align (DICTO 2026-12-09: "I halved the clutter by aligning along the long hexagon of overall shape"): the direction that sees the
 *  most of the shown central hexagons edge-on (its plane contains the direction). Candidates, in this order (the first wins a tie):
 *  the shown cubes' edge directions (the long sides' direction, pentagon diagonals = cube edges), their diagonals (three-fold axes),
 *  the five-fold axes, their face diagonals. hexes: [{ normal }]; cubeSet: 0..4 or 'all'. Returns { dir, family, count, of, counts }
 *  (counts: the best count in each family). Exact counts (tests): diagonal, one cube: edge 2, diagonal 3, five-fold 0, face diagonal 1
 *  of 6; all five: 2, 6, 0, 1 of 30. Mirror, one cube: 2, 0, 1, 1 of 3; all five: 2, 3, 5, 1 of 15. */
export function ttAlign(hexes, cubeSet) {
  const C = cubeSet === 'all' ? fiveCubes() : [fiveCubes()[cubeSet]];
  const fams = [['edge', C.flatMap((c) => c.faceNormals)], ['three', C.flatMap((c) => c.axes.map((i) => TT_AXES[i]))], ['five', FIVE_AXES], ['faceDiag', C.flatMap((c) => c.diagonalNormals)]];
  const on = (d) => hexes.filter((x) => Math.abs(dot(x.normal, d)) < 1e-9).length;
  let best = null; const counts = {};
  for (const [family, D] of fams) for (const d of D) {
    const count = on(d);
    counts[family] = Math.max(counts[family] ?? 0, count);
    if (!best || count > best.count) best = { dir: d, family, count };
  }
  return { ...best, of: hexes.length, counts };
}
/** The kaleidoscope (DICTO 2026-12-09: "for the 4 long 2 short it shows four pentagons each divided by 10"): the 15 mirror planes cut
 *  each of the 12 pentagons into 10 triangles (its centre, a corner, the midpoint of an edge at that corner): 120 congruent triangles,
 *  one for each of the 120 symmetries (the Möbius triangles of the icosahedral group). [{ face, polygon: [centre, corner, midpoint] }] */
export const KALEIDO_EDGE = 0x8a8478;
export function kaleidoscopeTriangles() {
  return dodecaPentagons().flatMap((f, face) => {
    const c = centroid(f);
    return f.flatMap((a, i) => { const b = f[(i + 1) % 5], m = scale(add(a, b), 0.5); return [{ face, polygon: [c, a, m] }, { face, polygon: [c, b, m] }]; });
  });
}
