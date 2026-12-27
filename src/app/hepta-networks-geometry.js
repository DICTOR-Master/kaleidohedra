// Heptahedra Networks (DICTO 2026-12-15: "apps for the most recent DICTO heptahedra papers that demonstrate the proofs"): paper #136
// (DICTO DOI 10.5281/zenodo.25209516), one view per theorem. This file: the geometry of Theorem 5, "Six dimensions", from the paper's
// exact data (as the study's netfig_common.py and Figure 6's fig_rhombohedra.py; the facts are proved in Lean, the unit tests check
// them again here in floating point).
//   Icosahedron corners: the twelve ±v_k, v1 = (0,1,φ), v2 = (0,−1,φ), v3 = (1,φ,0), v4 = (−1,φ,0), v5 = (φ,0,1), v6 = (φ,0,−1);
//   corner ±v_k comes from the axis ±e_k of six-dimensional space. The 20 faces: corner triples at mutual distance 2.
//   Cone over a face (X, Y, Z): the frame map u ↦ (2/3)(u1 X + u2 Y + u3 Z); its first cube (the image of [0,1]^3) is a prolate golden
//   rhombohedron, cut by u1 + u2 + u3 = 3/2 into the heptahedron H0 and the window W0.
//   Wall: two faces sharing two corners (30); shared corner a, far corners c (of f) and d (of g): the oblate golden rhombohedron on
//   (2/3)(a, c, d) at the centre.
//   Volumes at this scale: prolate (8/27)(3+√5), oblate (8/27)(1+√5), each piece (4/27)(3+√5); prolate / oblate = φ.
export const PHI = (1 + Math.sqrt(5)) / 2;
const V6 = [[0, 1, PHI], [0, -1, PHI], [1, PHI, 0], [-1, PHI, 0], [PHI, 0, 1], [PHI, 0, -1]];
/** The twelve corners: { p, axis 1..6, sign ±1 } (+v1..+v6, then −v1..−v6). */
export const CORNERS = [1, -1].flatMap((s) => V6.map((v, k) => ({ p: v.map((x) => s * x), axis: k + 1, sign: s })));

const sub = (a, b) => a.map((x, i) => x - b[i]);
const add = (a, b) => a.map((x, i) => x + b[i]);
const scale = (a, s) => a.map((x) => x * s);
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = (a) => Math.hypot(...a);
export const det3 = (a, b, c) => dot(a, cross(b, c));

/** The 20 faces: index triples into CORNERS, at mutual distance 2, ordered outward. */
export const FACES = (() => {
  const out = [], P = CORNERS.map((c) => c.p), two = (i, j) => Math.abs(norm(sub(P[i], P[j])) - 2) < 1e-9;
  for (let i = 0; i < 12; i++) for (let j = i + 1; j < 12; j++) for (let k = j + 1; k < 12; k++) {
    if (!(two(i, j) && two(j, k) && two(i, k))) continue;
    out.push(dot(cross(sub(P[j], P[i]), sub(P[k], P[i])), P[i]) > 0 ? [i, j, k] : [i, k, j]);
  }
  return out;
})();
/** The frame of the cone over face f: its three edge vectors (2/3)X, (2/3)Y, (2/3)Z. */
export const frame = (f) => FACES[f].map((i) => scale(CORNERS[i].p, 2 / 3));
/** The frame map u ↦ (2/3)(u1 X + u2 Y + u3 Z) (rows = the frame's vectors). */
export const mapBy = (rows, u) => [0, 1, 2].map((k) => u[0] * rows[0][k] + u[1] * rows[1][k] + u[2] * rows[2][k]);
/** Unit outward normal of face f (its centroid's direction), for Pull apart. */
export const faceNormal = (f) => { const c = FACES[f].reduce((s, i) => add(s, CORNERS[i].p), [0, 0, 0]); return scale(c, 1 / norm(c)); };
/** The six-dimensional axes face f's corners come from, e.g. "+e1, +e2, +e5" (sorted by axis). */
export const faceAxes = (f) => FACES[f].map((i) => CORNERS[i]).sort((a, b) => a.axis - b.axis)
  .map((c) => `${c.sign > 0 ? '+' : '−'}e${c.axis}`).join(', ');

// The unit cube and its two pieces (in u coordinates)
export const CUBE = [0, 1].flatMap((a) => [0, 1].flatMap((b) => [0, 1].map((c) => [a, b, c])));
const HALF = [[1, 0.5, 0], [1, 0, 0.5], [0.5, 1, 0], [0, 1, 0.5], [0.5, 0, 1], [0, 0.5, 1]];
export const H0 = [[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], ...HALF];
export const W0 = [[1, 1, 1], [1, 1, 0], [1, 0, 1], [0, 1, 1], ...HALF];
/** The parallelepiped on three edge vectors (rows) at the origin: its 8 corners. */
export const box = (rows) => CUBE.map((u) => mapBy(rows, u));
export const cellOf = (f) => box(frame(f));

/** The 30 walls: { f, g, a, c, d } (a the lower-index shared corner, c the far corner of f, d of g). */
export const WALLS = (() => {
  const out = [];
  for (let f = 0; f < 20; f++) for (let g = f + 1; g < 20; g++) {
    const sh = FACES[f].filter((i) => FACES[g].includes(i)).sort((x, y) => x - y);
    if (sh.length !== 2) continue;
    out.push({ f, g, a: sh[0], c: FACES[f].find((i) => !sh.includes(i)), d: FACES[g].find((i) => !sh.includes(i)) });
  }
  return out;
})();
export const wallRows = (w) => [w.a, w.c, w.d].map((i) => scale(CORNERS[i].p, 2 / 3));
/** The three cosines of the oblate rhombohedron's edge vectors (a,c), (a,d), (c,d). */
export const wallCosines = (w) => {
  const [a, c, d] = wallRows(w), cs = (x, y) => dot(x, y) / (norm(x) * norm(y));
  return [cs(a, c), cs(a, d), cs(c, d)];
};

export const VOL_PROLATE = (8 / 27) * (3 + Math.sqrt(5));
export const VOL_OBLATE = (8 / 27) * (1 + Math.sqrt(5));
export const VOL_PIECE = (4 / 27) * (3 + Math.sqrt(5));

/** The 60 central rhombi: for each face, the three rhombi at the centre spanned by two frame vectors; grouped by their corner set. */
export function centralRhombi() {
  const key = (P) => P.map((p) => p.map((x) => (Math.abs(x) < 5e-10 ? 0 : x).toFixed(7)).join(',')).sort().join('|');
  const groups = new Map();
  for (let f = 0; f < 20; f++) {
    const M = frame(f);
    for (const [i, j] of [[0, 1], [0, 2], [1, 2]]) {
      const rh = [[0, 0, 0], M[i], add(M[i], M[j]), M[j]], k = key(rh);
      if (!groups.has(k)) groups.set(k, { rhombus: rh, faces: [] });
      groups.get(k).faces.push(f);
    }
  }
  return [...groups.values()];
}

/** Faces of the convex hull of a small point set: index lists, each ordered counter-clockwise seen from outside. */
export function hullFaces(P) {
  const n = P.length, faces = [], seen = new Set(), eps = 1e-9;
  const ctr = scale(P.reduce(add, [0, 0, 0]), 1 / n);
  for (let i = 0; i < n; i++) for (let j = i + 1; j < n; j++) for (let k = j + 1; k < n; k++) {
    let nv = cross(sub(P[j], P[i]), sub(P[k], P[i]));
    const l = norm(nv);
    if (l < eps) continue;
    nv = scale(nv, 1 / l);
    let off = dot(nv, P[i]);
    if (dot(nv, ctr) > off) { nv = scale(nv, -1); off = -off; }
    if (P.some((p) => dot(nv, p) > off + eps)) continue;
    const on = P.map((p, m) => m).filter((m) => Math.abs(dot(nv, P[m]) - off) < eps), key = on.join(',');
    if (seen.has(key)) continue;
    seen.add(key);
    // the face's polygon: the 2D convex hull of the points on its plane (monotone chain, counter-clockwise seen from outside), so a
    // point inside the face or on one of its edges (as in a union of pieces) is not taken for a corner
    const e1 = sub(P[on[1]], P[on[0]]), e1n = scale(e1, 1 / norm(e1)), e2 = cross(nv, e1n);
    const q = on.map((m) => ({ m, x: dot(P[m], e1n), y: dot(P[m], e2) })).sort((A, B) => A.x - B.x || A.y - B.y);
    const turn = (o, A, B) => (A.x - o.x) * (B.y - o.y) - (A.y - o.y) * (B.x - o.x);
    const chain = (pts) => { const h = []; for (const r of pts) { while (h.length >= 2 && turn(h[h.length - 2], h[h.length - 1], r) <= eps) h.pop(); h.push(r); } h.pop(); return h; };
    faces.push([...chain(q), ...chain([...q].reverse())].map((r) => r.m));
  }
  return faces;
}
/** Volume of a convex hull (faces from hullFaces), by fan triangles from its first point. */
export function hullVolume(P, faces = hullFaces(P)) {
  let v = 0;
  for (const f of faces) for (let t = 1; t + 1 < f.length; t++) v += det3(sub(P[f[0]], P[0]), sub(P[f[t]], P[0]), sub(P[f[t + 1]], P[0]));
  return Math.abs(v) / 6;
}

/** The family card's preview: the edges of the twenty first cubes (the rhombic hexecontahedron's), each drawn once. */
export function heptaNetworksPreviewEdges() {
  const out = [], seen = new Set(), k = (p) => p.map((x) => x.toFixed(5)).join(',');
  const E = [[0, 1], [0, 2], [0, 4], [1, 3], [1, 5], [2, 3], [2, 6], [3, 7], [4, 5], [4, 6], [5, 7], [6, 7]];
  for (let f = 0; f < 20; f++) {
    const C = cellOf(f);
    for (const [a, b] of E) { const id = [k(C[a]), k(C[b])].sort().join('/'); if (!seen.has(id)) { seen.add(id); out.push([C[a], C[b]]); } }
  }
  return out;
}

// ---- Theorems 1, 2 and 2b: parents, their cones and walls, and the whole-number test (as the study's seams_exact.py,
// netfig_common.py classify and jitterbug_path.py; here in floating point with a tolerance of 1e-9, the exact statements in Lean) ----
//   Cones: a triangular face is a cone with the centre O = 0; any other face is coned from its centre (cube, dodecahedron).
//   Wall: two cones (O, X, Y, Z), (O, X, Y, Z′) sharing two corners. Write Z′ = iX + jY + kZ: the lattice of points continues across
//   the wall when i, j are whole numbers and k = −1; when no whole i, j, k exist it is a seam; whole i, j, k with k ≠ −1 is neither
//   (it occurs in none of these parents).
const solve3 = (A, B, C, P) => { const d = det3(A, B, C); return [det3(P, B, C) / d, det3(A, P, C) / d, det3(A, B, P) / d]; };
const WHOLE = 1e-9;
export const isWhole = (x) => Math.abs(x - Math.round(x)) < WHOLE;
/** The whole-number test on a wall (O, X, Y, Z | Z′): { i, j, k, kind: 'continues' | 'seam' | 'neither' }. */
export function wallTest(X, Y, Z, Z2) {
  const [i, j, k] = solve3(X, Y, Z, Z2);
  const kind = !(isWhole(i) && isWhole(j) && isWhole(k)) ? 'seam' : Math.abs(k + 1) < WHOLE ? 'continues' : 'neither';
  return { i, j, k, kind };
}
const IP = 1 / PHI;
const PARENT_CORNERS = {
  tetra: [[1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]],
  octa: [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]],
  cube: CUBE.map((u) => u.map((x) => 2 * x - 1)),
  ico: V6.flatMap((v) => [v, v.map((x) => -x)]),
  dodeca: [...CUBE.map((u) => u.map((x) => 2 * x - 1)),
    ...[1, -1].flatMap((a) => [1, -1].flatMap((b) => [[0, a * IP, b * PHI], [a * IP, b * PHI, 0], [b * PHI, 0, a * IP]]))],
};
export const PARENT_KEYS = Object.keys(PARENT_CORNERS);
/** Cones over the faces of the convex hull of V: corner triples (points); faces that are not triangles coned from their centre. */
export function conesOf(V) {
  const out = [];
  for (const f of hullFaces(V)) {
    if (f.length === 3) { out.push(f.map((i) => V[i])); continue; }
    const c = scale(f.reduce((s, i) => add(s, V[i]), [0, 0, 0]), 1 / f.length);
    for (let a = 0; a < f.length; a++) out.push([c, V[f[a]], V[f[(a + 1) % f.length]]]);
  }
  return out;
}
const pkey = (p) => p.map((x) => (Math.abs(x) < 5e-8 ? 0 : x).toFixed(7)).join(',');
/** The walls between cones sharing two corners: { a, b (cone indices), X, Y (shared), Z (far corner of a), Z2 (of b), ...wallTest }. */
export function wallsOf(C) {
  const out = [];
  for (let a = 0; a < C.length; a++) for (let b = a + 1; b < C.length; b++) {
    const kb = C[b].map(pkey), sh = C[a].filter((p) => kb.includes(pkey(p)));
    if (sh.length !== 2) continue;
    const Z = C[a].find((p) => !sh.includes(p)), Z2 = C[b].find((p) => !sh.map(pkey).includes(pkey(p)));
    out.push({ a, b, X: sh[0], Y: sh[1], Z, Z2, ...wallTest(sh[0], sh[1], Z, Z2) });
  }
  return out;
}
const network = (V, C = conesOf(V)) => {
  const walls = wallsOf(C), seams = walls.filter((w) => w.kind === 'seam').length;
  return { V, cones: C, walls, seams, continues: walls.filter((w) => w.kind === 'continues').length };
};
/** One of the five Platonic parents (Theorem 1). */
export const parent = (key) => network(PARENT_CORNERS[key]);
/** Fuller's movement: corners (0, ±1, ±t) and their cyclic shifts; the icosahedron's twenty triangles at every t (Theorem 2). */
export const jitterCorners = (t) => [1, -1].flatMap((a) => [1, -1].flatMap((b) => { const q = [0, a, b * t]; return [q, [q[1], q[2], q[0]], [q[2], q[0], q[1]]]; }));
const JITTER_FACES = (() => {
  const V = jitterCorners(PHI), out = [];
  for (let i = 0; i < 12; i++) for (let j = i + 1; j < 12; j++) for (let k = j + 1; k < 12; k++)
    if ([[i, j], [j, k], [i, k]].every(([x, y]) => Math.abs(norm(sub(V[x], V[y])) - 2) < 1e-9)) out.push([i, j, k]);
  return out;
})();
export const jitterParent = (t) => { const V = jitterCorners(t); return network(V, JITTER_FACES.map((f) => f.map((i) => V[i]))); };
/** The cube's movement: corners (±1, ±1, ±1) and the face centres moved out to (±s, 0, 0), …; a low pyramid on each face (Theorem 2b). */
export function cubeSParent(s) {
  const V = [...PARENT_CORNERS.cube], C = [];
  for (let ax = 0; ax < 3; ax++) for (const sg of [1, -1]) {
    const apex = [0, 0, 0]; apex[ax] = sg * s; V.push(apex);
    const [p, q] = [(ax + 1) % 3, (ax + 2) % 3], ring = [[1, 1], [-1, 1], [-1, -1], [1, -1]].map(([x, y]) => { const c = [0, 0, 0]; c[ax] = sg; c[p] = x; c[q] = y; return c; });
    for (let r = 0; r < 4; r++) C.push([apex, ring[r], ring[(r + 1) % 4]]);
  }
  return network(V, C);
}
/** The proved classification of the two movements (Lean jitterbug_classify, cube_rd_classify): walls that continue at the value. */
export function twinClassification(move, x) {
  if (move === 'fuller') return x === 1 ? { total: 30, continues: 30, lattice: 'fcc' } : { total: 30, continues: 0, lattice: null };
  if (x === 1) return { total: 36, continues: 24, lattice: null };
  return x === 2 ? { total: 36, continues: 36, lattice: 'bcc' } : { total: 36, continues: 0, lattice: null };
}
/** The paper's representative walls of each movement (proofs of Theorems 2 and 2b): [label, X, Y, Z, Z′]. */
export function twinRepresentatives(move, x) {
  if (move === 'fuller') {
    const t = x;
    return [['inside a former square', [0, 1, t], [0, -1, t], [t, 0, 1], [-t, 0, 1]],
      ['triangle to former square', ...edgeRep(t)]];
  }
  const s = x;
  return [['inside a former face', [s, 0, 0], [1, 1, 1], [1, -1, 1], [1, 1, -1]], ['across a former edge', [1, 1, 1], [1, 1, -1], [s, 0, 0], [0, s, 0]]];
}
// the triangle-to-square wall of the jitterbug: a wall whose shared corners have their zero coordinate in different places (the two
// corners of a former square's diagonal, (0, 1, t) and (0, −1, t), have it in the same place)
const zeroAt = (p) => p.findIndex((x) => x === 0);
function edgeRep(t) {
  const w = jitterParent(t).walls.find((v) => zeroAt(v.X) !== zeroAt(v.Y));
  return [w.X, w.Y, w.Z, w.Z2];
}
/** Grid points of the cone (X, Y, Z) up to level L: (2/3)(n1 X + n2 Y + n3 Z), n ≥ 0, |n| ≤ L. */
export function sectorPoints(X, Y, Z, L) {
  const out = [];
  for (let a = 0; a <= L; a++) for (let b = 0; a + b <= L; b++) for (let c = 0; a + b + c <= L; c++) out.push({ n: [a, b, c], p: scale(add(add(scale(X, a), scale(Y, b)), scale(Z, c)), 2 / 3) });
  return out;
}
/** Sector a's lattice continued across the wall into cone b: its points (2/3)(aX + bY + cZ), a, b, c whole, that lie in cone b up to
 *  level L of b's frame; and how many of b's own points up to level L lie on it. */
export function acrossWall(w, L) {
  const R = 3 * L + 3, inB = [];
  for (let a = -R; a <= R; a++) for (let b = -R; b <= R; b++) for (let c = -R; c <= 0; c++) {
    const p = scale(add(add(scale(w.X, a), scale(w.Y, b)), scale(w.Z, c)), 2 / 3), u = solve3(w.X, w.Y, w.Z2, scale(p, 1.5));
    if (u.every((x) => x > -1e-9) && u[0] + u[1] + u[2] < L + 1e-9) inB.push(p);
  }
  const own = sectorPoints(w.X, w.Y, w.Z2, L), keys = new Set(inB.map(pkey));
  const on = own.filter((q) => keys.has(pkey(q.p)));
  return { inB, own: own.length, on: on.length, onWall: own.filter((q) => q.n[2] === 0).length };
}

// ---- Theorem 3: families inside a sector. The cut cube grid in its own frame (every sector is a linear image of it; affine maps keep
// convexity). A block of 2 × 2 × 2 unit cubes, each cut by σ = |n| + 3/2 into the heptahedron H_n and the window W_n: 16 pieces. A union
// of pieces is convex exactly when its volume (count / 2) equals the volume of its convex hull; all corners are halves, so the hull
// volume is a multiple of 1/48 and a tolerance of 1e-9 decides exactly. ----
export const FAMILY_PIECES = CUBE.flatMap((n) => [{ kind: 'H', n }, { kind: 'W', n }]);
export const pieceCorners = (p) => (p.kind === 'H' ? H0 : W0).map((u) => add(u, p.n));
export const pieceName = (p) => `${p.kind}(${p.n.join(',')})`;
const frac48 = (x) => { const r = Math.round(x * 48); let a = r, b = 48; const g = (m, n) => (n ? g(n, m % n) : m); const d = g(Math.abs(a), b) || 1; a /= d; b /= d; return b === 1 ? `${a}` : `${a}/${b}`; };
/** The convexity check for a set of piece indices: { count, union, hull (volumes), unionText, hullText, convex, hullP, hullF, lone, box }.
 *  lone: a piece in the set whose partner (its cell's other half) is not, when there are two or more pieces (the proof's step);
 *  box: [a, b, c] cells when the set is whole cells filling a box. */
export function familyCheck(sel) {
  const ids = [...new Set(sel)].filter((i) => i >= 0 && i < FAMILY_PIECES.length).sort((a, b) => a - b);
  if (!ids.length) return { count: 0, convex: false };
  const seen = new Map();
  for (const i of ids) for (const p of pieceCorners(FAMILY_PIECES[i])) seen.set(pkey(p), p);
  const P = [...seen.values()], F = hullFaces(P), hull = hullVolume(P, F), union = ids.length / 2;
  const convex = Math.abs(hull - union) < 1e-9;
  const lone = ids.length >= 2 ? ids.find((i) => !ids.includes(i ^ 1)) : undefined;
  let boxDims = null;
  if (lone === undefined && ids.length >= 2) {
    const cells = ids.filter((i) => i % 2 === 0).map((i) => FAMILY_PIECES[i].n);
    const lo = [0, 1, 2].map((k) => Math.min(...cells.map((n) => n[k]))), hi = [0, 1, 2].map((k) => Math.max(...cells.map((n) => n[k])));
    const dims = lo.map((x, k) => hi[k] - x + 1);
    if (dims[0] * dims[1] * dims[2] === cells.length) boxDims = dims;
  }
  return { count: ids.length, union, hull, unionText: frac48(union), hullText: frac48(hull), convex, hullP: P, hullF: F, lone, box: boxDims };
}
