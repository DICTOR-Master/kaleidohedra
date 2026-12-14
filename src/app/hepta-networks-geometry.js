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
    const c = scale(on.reduce((s, m) => add(s, P[m]), [0, 0, 0]), 1 / on.length);
    const e1 = sub(P[on[0]], c), e2 = cross(nv, e1);
    on.sort((x, y) => Math.atan2(dot(sub(P[x], c), e2), dot(sub(P[x], c), e1)) - Math.atan2(dot(sub(P[y], c), e2), dot(sub(P[y], c), e1)));
    faces.push(on);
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
