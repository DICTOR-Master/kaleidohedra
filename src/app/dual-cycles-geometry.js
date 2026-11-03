// Dual-Pair Cycles (DICTO's question, 2026-11-03; paper #91, study studies/2026-11-03-dual-pairs-dimensions): the geometry of the
// world, a float port of the study's exact constructions (dp_lib.py; the exact values are the study's, checked in
// tests/unit/dual-cycles.test.mjs against its data). No three.js here, so the unit tests run it.
// A dual pair (P, P*): P = {n_f · x ≤ 1} (n_f = c_f/|c_f|², c_f a face centre), P* = conv(n_f) = {v · x ≤ 1} (v a corner of P).
//   cut   S(μ) = P ∩ μP*        = {n_f · x ≤ 1, v · x ≤ μ}   (the section of the 6D product P × P* by the flat y = x/μ)
//   wrap  H(μ) = conv(P ∪ μP*)  = μ · polar(S(μ))            (its polar)
// The three pairs in D·I·C·T·O order: the dodecahedron and icosahedron (DI), the cube and octahedron (CO), the tetrahedron and its
// polar (TT); each P has circumradius² 3 (the study's frame: D has corners (±1)³ and (0, ±1/φ, ±φ)).
// A sweep has nine stations, the dual end to P: P*, the Lesser Golden Cut of P*, its Archimedean truncation, its Greater Golden Cut,
// the rectified stage, the Greater Golden Cut of P, its Archimedean truncation, its Lesser Golden Cut, P. A corner cut at edge
// fraction x is S(μ) with μ = R² − x e²/2 (on the dual side 1/μ = R*² − x e*²/2), so every golden cut of paper #88 is a station.
// A cycle is a nest of stations, each inside the next, the last a scaled copy of the first; its closing factor is that scale.
import { hullFaces } from './platonic-mix-geometry.js';

export const PHI = (1 + Math.sqrt(5)) / 2;
export const PAIRS = ['DI', 'CO', 'TT'];
export const STATIONS = ['Pstar', 'Ls', 'As', 'Gs', 'rect', 'G', 'A', 'L', 'P'];
/** The golden stations (gold ticks and names): the Golden Cuts of P and of P* (on the cube–octahedron pair Icosaxes and Unborn Axes). */
export const GOLDEN = new Set(['Ls', 'Gs', 'G', 'L']);

const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const mul = (a, k) => [a[0] * k, a[1] * k, a[2] * k];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm2 = (a) => dot(a, a);
const unit = (a) => mul(a, 1 / Math.hypot(...a));
const mean = (P) => mul(P.reduce(add, [0, 0, 0]), 1 / P.length);

// ---- the pairs (sixd_lib.platonic) ----
const cyc = (a, b, c) => [[a, b, c], [c, a, b], [b, c, a]];
const CUBE = []; for (const x of [1, -1]) for (const y of [1, -1]) for (const z of [1, -1]) CUBE.push([x, y, z]);
const DOD = [...CUBE]; for (const s of [1, -1]) for (const t of [1, -1]) DOD.push(...cyc(0, s / PHI, t * PHI));
const TET = CUBE.filter(([x, y, z]) => x * y * z === 1);
const C_N = { 3: 1, 4: Math.SQRT2, 5: PHI };
/** The solids' names (keys of ar.solid.*): P, P*, and the faces' polygon sizes. */
export const PAIR_INFO = {
  DI: { P: 'dodecahedron', Pstar: 'icosahedron', nP: 5, nS: 3, V: DOD },
  CO: { P: 'cube', Pstar: 'octahedron', nP: 4, nS: 3, V: CUBE },
  TT: { P: 'tetrahedron', Pstar: 'tetrahedron', nP: 3, nS: 3, V: TET },
};
const pairCache = new Map();
/** A pair: corners V of P, N of P* (P = {n · x ≤ 1}), r², ρ² (midradius²), R², R*², e², e*². */
export function pair(key) {
  if (pairCache.has(key)) return pairCache.get(key);
  const info = PAIR_INFO[key], V = info.V;
  const N = hullFaces(V).map((F) => { const c = mean(F); return mul(c, 1 / norm2(c)); });
  const minD2 = (P) => { let m = Infinity; for (let i = 0; i < P.length; i++) for (let j = i + 1; j < P.length; j++) m = Math.min(m, norm2(sub(P[i], P[j]))); return m; };
  const R2 = norm2(V[0]), r2 = 1 / norm2(N[0]), e2 = minD2(V), Rs2 = norm2(N[0]), es2 = minD2(N);
  const p = { key, ...info, V, N, R2, r2, e2, Rs2, es2, rho2: R2 - e2 / 4, Vu: V.map(unit), Nu: N.map(unit) };
  pairCache.set(key, p);
  return p;
}
const xGolden = (n) => { const c = C_N[n]; return { G: PHI / (c + 2 * PHI), L: 1 / (PHI * c + 2), A: 1 / (c + 2) }; };
/** μ at each of the nine stations (Lemma 1 of the study). */
export function stationMu(key, st) {
  const p = pair(key), xp = xGolden(p.nP), xs = xGolden(p.nS);
  const muP = (x) => p.R2 - x * p.e2 / 2, muS = (x) => 1 / (p.Rs2 - x * p.es2 / 2);
  return { Pstar: muS(0), Ls: muS(xs.L), As: muS(xs.A), Gs: muS(xs.G), rect: muP(0.5), G: muP(xp.G), A: muP(xp.A), L: muP(xp.L), P: muP(0) }[st];
}
/** The exact μ of each station, as the study writes it (s1-sweep-*.json; the unit test checks them against the data). */
export const MU_EXACT = {
  DI: ['1 + 2/5√5', '√5', '24/19 + 9/19√5', '13/11 + 6/11√5', '3/2 + 1/2√5', '2 + 1/3√5', '1 + 4/5√5', '20/11 + 5/11√5', '3'],
  CO: ['1', '5/2 - 1/2√5', '3/2', '1/2 + 1/2√5', '2', '4 + 3/2√2 - √5 - 1/2√10', '1 + √2', '4 - 3/2√2 + √5 - 1/2√10', '3'],
  TT: ['1/3', '5 - 2√5', '3/5', '3/11 + 2/11√5', '1', '-3 + 2√5', '5/3', '1 + 2/5√5', '3'],
};
/** An exact number written for reading: a/b√k as a√k/b, a leading minus moved after, φ and φ² by name. */
export function prettyExact(s) {
  if (s === '1/2 + 1/2√5') return 'φ = (1 + √5)/2';
  if (s === '3/2 + 1/2√5') return 'φ² = (3 + √5)/2';
  let out = s.replace(/(\d+)\/(\d+)√(\d+)/g, (m, a, b, k) => `${a === '1' ? '' : a}√${k}/${b}`).replace(/ - /g, ' − ');
  if (out.startsWith('-')) { const m = out.match(/^-([^ ]+) \+ (.+)$/); if (m) out = `${m[2]} − ${m[1]}`; }
  return out;
}

// ---- convex solids from planes ----
// A solid is { verts, faces: [{ loop: [[x,y,z]…] (outward order), n, d, fam }], planes } with every face on its plane n · x = d (d > 0).
// fam: 'P' (a plane of P, a scaled copy of one: normal along an n_f), 'S' (a plane of μP*: normal along a corner v of P), or 'H'.
function familyOf(p, n) {
  const u = unit(n);
  if (p.Nu.some((m) => dot(m, u) > 1 - 1e-9)) return 'P';
  if (p.Vu.some((m) => dot(m, u) > 1 - 1e-9)) return 'S';
  return 'H';
}
function solve3(A, b) {
  const [a1, a2, a3] = A, det = dot(a1, cross(a2, a3));
  if (Math.abs(det) < 1e-12) return null;
  return mul(add(add(mul(cross(a2, a3), b[0]), mul(cross(a3, a1), b[1])), mul(cross(a1, a2), b[2])), 1 / det);
}
function orderAround(n, pts) {
  const c = mean(pts), u = unit(sub(pts[0], c)), w = cross(unit(n), u);
  return [...pts].sort((p, q) => Math.atan2(dot(sub(p, c), w), dot(sub(p, c), u)) - Math.atan2(dot(sub(q, c), w), dot(sub(q, c), u)));
}
/** The solid {n · x ≤ d} (origin inside): its corners, each with the planes through it, and its faces (planes with ≥ 3 corners). */
export function fromPlanes(planes, p = null) {
  const scale = Math.max(...planes.map(({ n, d }) => d / Math.hypot(...n))), eps = 1e-9 * Math.max(1, scale);
  const U = planes.map(({ n, d }) => { const l = Math.hypot(...n); return { n: mul(n, 1 / l), d: d / l }; });
  const keyOf = (x) => x.map((v) => (Math.round(v * 1e7) / 1e7 + 0).toFixed(7)).join(',');
  const verts = new Map();
  for (let i = 0; i < U.length; i++) for (let j = i + 1; j < U.length; j++) for (let k = j + 1; k < U.length; k++) {
    const x = solve3([U[i].n, U[j].n, U[k].n], [U[i].d, U[j].d, U[k].d]);
    if (!x) continue;
    let ok = true;
    for (let m = 0; m < U.length; m++) if (dot(U[m].n, x) > U[m].d + eps) { ok = false; break; }
    if (!ok) continue;
    const kx = keyOf(x);
    if (!verts.has(kx)) verts.set(kx, x);
  }
  const V = [...verts.values()];
  const on = V.map((x) => U.map((q, m) => (Math.abs(dot(q.n, x) - q.d) <= eps * 10 ? m : -1)).filter((m) => m >= 0));
  const faces = [];
  U.forEach((q, m) => {
    const idx = V.map((_, i) => i).filter((i) => on[i].includes(m));
    if (idx.length < 3) return;
    const pts = orderAround(q.n, idx.map((i) => V[i]));
    if (Math.hypot(...cross(sub(pts[1], pts[0]), sub(pts[2], pts[0]))) < 1e-12) return;
    faces.push({ loop: pts, n: q.n, d: q.d, fam: p ? (planes[m].fam ?? familyOf(p, q.n)) : 'H', plane: m });
  });
  return { verts: V, faces, on };
}

// ---- the sweep ----
/** cut: S(μ) = P ∩ μP*. Faces on P's planes fam 'P', on μP*'s planes fam 'S'. */
export function section(key, mu) {
  const p = pair(key);
  return fromPlanes([...p.N.map((n) => ({ n, d: 1, fam: 'P' })), ...p.V.map((v) => ({ n: v, d: mu, fam: 'S' }))], p);
}
/** wrap: H(μ) = conv(P ∪ μP*) = μ · polar(S(μ)): a corner μ n/d for each face of S(μ), a face for each corner x of S(μ) (plane
 *  x · y = μ). Each corner tagged 'P' (a corner of P) or 'S' (of μP*); faces on a plane of P or μP* tagged so, the others 'H'. */
export function hull(key, mu, S = section(key, mu)) {
  const p = pair(key);
  const corner = S.faces.map((f) => ({ x: mul(f.n, mu / f.d), from: f.fam === 'P' ? 'S' : 'P' }));
  const faces = S.verts.map((x, i) => {
    const inc = S.faces.map((f, k) => (S.on[i].includes(f.plane) ? k : -1)).filter((k) => k >= 0);
    if (inc.length < 3) return null;
    const pts = orderAround(x, inc.map((k) => corner[k].x));
    const tags = pts.map((q) => corner.find((c) => Math.hypot(...sub(c.x, q)) < 1e-9).from);
    const n = unit(x), d = mu / Math.hypot(...x);
    return { loop: pts, tags, n, d, fam: familyOf(p, n) };
  }).filter(Boolean);
  return { verts: corner.map((c) => c.x), faces };
}
/** OG and its golden relatives: Q(μ, ρ²) = H(μ) ∩ ρ²P* (D·I; ρ² = φ²). The hexagons on ρ²P*'s planes ('S'), the kites on H(μ)'s ('H'). */
export function ogSolid(mu, key = 'DI') {
  const p = pair(key), S = section(key, mu);
  return fromPlanes([...S.verts.map((x) => ({ n: x, d: mu, fam: 'H' })), ...p.V.map((v) => ({ n: v, d: p.rho2, fam: 'S' }))], p);
}
/** μ of OG (the truncated icosahedron's μ_TI) and of the Lesser (√5) and Greater ((13 + 6√5)/11) Golden OG: the D·I stations As, Ls, Gs. */
export const OG_AT = { og: 'As', lesser: 'Ls', greater: 'Gs' };
export const OG_EXACT = { og: '24/19 + 9/19√5', lesser: '√5', greater: '13/11 + 6/11√5' };

/** A solid scaled by k (faces keep their tags). */
export function scaled(sol, k) {
  return { verts: sol.verts.map((v) => mul(v, k)), faces: sol.faces.map((f) => ({ ...f, loop: f.loop.map((v) => mul(v, k)), d: f.d * k })) };
}
export const radius = (sol) => Math.max(...sol.verts.map((v) => Math.hypot(...v)));
/** The smallest t with A inside t·B (both convex, origin inside): the study's tight(). */
export function tight(A, B) {
  let t = 0;
  for (const a of A.verts) for (const f of B.faces) t = Math.max(t, dot(f.n, a) / f.d);
  return t;
}
/** Corners of A on B's surface (the study's touches()). */
export const touches = (A, B, eps = 1e-9) => A.verts.filter((a) => B.faces.some((f) => Math.abs(dot(f.n, a) - f.d) < eps * Math.max(1, f.d))).length;
/** Faces by number of sides, e.g. { 4: 6, 6: 8 }. */
export function faceSignature(sol) {
  const out = {};
  for (const f of sol.faces) out[f.loop.length] = (out[f.loop.length] ?? 0) + 1;
  return out;
}

// ---- the cycles ----
// A station of a cycle: { id, solid: () => solid, scale } (scale given) — or in a tight cycle the scale follows from the links: each
// station the smallest copy holding the one before (it touches it). id names it: 'S:<station>', 'H:<station>', 'Q:<og|lesser|greater>'.
export function stationSolid(key, id) {
  const [kind, st] = id.split(':');
  if (kind === 'Q') return ogSolid(stationMu(key, OG_AT[st]), key);
  const mu = stationMu(key, st);
  return kind === 'S' ? section(key, mu) : hull(key, mu);
}
/** The cycles offered for each pair (chips), from the study:
 *  D·I  DICTO's polar Dharma cycle (s4): (3/φ³)D ⊂ S(φ²) ⊂ OG ⊂ H(μ_TI) ⊂ 3D* ⊂ (3/φ²)H(φ²) ⊂ 3D, closing at φ³; the four middle stations
 *       unscaled; OG may be swapped for the Lesser or Greater Golden OG (with its own hull H(μ)).
 *       The golden cycle (s6): D ⊂ ID ⊂ Greater Golden Cut Dodecahedron ⊂ triakis icosahedron ⊂ φD, every link tight.
 *  C·O  cube ⊂ RD ⊂ 2 TO ⊂ 2 cube (s8: RD = H(2), TO = S(3/2)), closing at 2; the golden cycle cube ⊂ H(φ) ⊂ φ cube (s6).
 *  T·T  the golden cycle T ⊂ Lesser Golden Cut T* ⊂ Lesser Golden Cut T ⊂ truncated T* ⊂ φ⁶T (s6), every link tight. */
export const CYCLES = {
  DI: [
    { id: 'dharma', closure: PHI ** 3, closureLabel: 'φ³', exactClosure: '2 + √5', given: true, start: 2,   // opens on OG
      stations: [['S:P', 3 / PHI ** 3], ['S:rect', 1], ['Q:og', 1], ['H:As', 1], ['H:P', 1], ['H:rect', 3 / PHI ** 2]] },
    { id: 'golden', closure: PHI, closureLabel: 'φ', exactClosure: '1/2 + 1/2√5', stations: ['S:P', 'S:rect', 'S:G', 'H:A'] },
  ],
  CO: [
    { id: 'rdto', closure: 2, closureLabel: '2', exactClosure: '2', stations: ['S:P', 'H:rect', 'S:As'] },
    { id: 'golden', closure: PHI, closureLabel: 'φ', exactClosure: '1/2 + 1/2√5', stations: ['S:P', 'H:Gs'] },
  ],
  TT: [
    { id: 'golden', closure: PHI ** 6, closureLabel: 'φ⁶', exactClosure: '9 + 4√5', stations: ['S:P', 'S:Ls', 'S:L', 'S:As'] },
  ],
};
/** A cycle laid out: its stations inside to out, each { id, solid (scaled), scale, factor (the tight factor of the link to the next),
 *  touch (that link touches) }, and the closing factor (the last link closes on the first, scaled). og swaps OG in the Dharma cycle. */
export function buildCycle(key, cycleId, og = 'og') {
  const c = CYCLES[key].find((x) => x.id === cycleId);
  if (!c) return null;
  const ids = c.stations.map((s) => (Array.isArray(s) ? s[0] : s)).map((id) => (c.given && og !== 'og' ? id.replace('Q:og', `Q:${og}`).replace('H:As', `H:${OG_AT[og]}`) : id));
  const base = ids.map((id) => stationSolid(key, id));
  let scales;
  if (c.given) scales = c.stations.map((s) => s[1]);
  else { scales = [1]; for (let i = 1; i < base.length; i++) scales.push(scales[i - 1] * tight(base[i - 1], base[i])); }
  const solids = base.map((s, i) => scaled(s, scales[i]));
  const first = scaled(base[0], scales[0] * c.closure);
  const next = (i) => (i + 1 < solids.length ? solids[i + 1] : first);
  const stations = ids.map((id, i) => {
    const t = tight(solids[i], next(i));
    return { id, solid: solids[i], scale: scales[i], factor: t, touch: Math.abs(t - 1) < 1e-9, inside: t <= 1 + 1e-9 };
  });
  return { ...c, ids, stations, closingSolid: first, closingScale: scales[0] * c.closure };
}

// ---- the 4D slice (second view) ----
// Sliced 4D honeycombs (study s7): the slice moves through one period; each tile is a station of the sweep.
//   CO, cube side (μ ≥ 2):  the rectified tesseractic honeycomb, x4 = h = 3 − μ: tiles S(μ) = C ∩ μO at 2Z³, octahedra of radius h
//                           at the shared corners (2Z + 1)³ (#89 Corollary D);
//   CO, octahedron side (μ ≤ 2): the 24-cell honeycomb, y1 = h = 2 − μ: tiles S(μ) at 2Z³ and S(3 − μ) at 2Z³ + (1, 1, 1) (BCC);
//   TT: the tesseractic honeycomb Z⁴, slice x1 + x2 + x3 + x4 = s, s mod 1 = f: tiles at local heights f, 1 + f, 2 + f, 3 + f
//       (T*-side μ = (1 + f)/(3 − f), T-side (2 + f)/(2 − f)).
// D·I has no periodic version (rank ≥ 6), so the view is not offered for it.
export const SLICE_PAIRS = ['CO', 'TT'];
/** The T·T slice's stations by f (one period): f = 0, 1/φ², 1/2, 1/φ, 1. */
export const TT_SLICE_F = [0, 1 / PHI ** 2, 0.5, 1 / PHI, 1];
export const ttMuStar = (f) => (1 + f) / (3 - f);
export const ttMuP = (f) => (2 + f) / (2 - f);
/** CO slice: which honeycomb and its height h at sweep μ. */
export function coSlice(mu) {
  return mu >= 2 ? { honeycomb: 'rectTess', h: 3 - mu } : { honeycomb: 'cell24', h: 2 - mu };
}
/** The CO slice's tiles near the centre: [{ centre, solid, fam: 'tile'|'oct'|'tile2' }]. */
export function coSliceTiles(mu, reach = 1) {
  const out = [], C = [];
  for (let i = -reach; i <= reach; i++) for (let j = -reach; j <= reach; j++) for (let k = -reach; k <= reach; k++) C.push([2 * i, 2 * j, 2 * k]);
  const odd = [];
  for (let i = -reach; i < reach; i++) for (let j = -reach; j < reach; j++) for (let k = -reach; k < reach; k++) odd.push([2 * i + 1, 2 * j + 1, 2 * k + 1]);
  const { honeycomb, h } = coSlice(mu);
  const tile = section('CO', mu);
  for (const c of C) out.push({ centre: c, solid: tile, kind: 'tile' });
  if (honeycomb === 'rectTess') {
    if (h > 1e-9) { const p = pair('CO'), oct = fromPlanes(p.V.map((v) => ({ n: v, d: h, fam: 'S' })), p); for (const c of odd) out.push({ centre: c, solid: oct, kind: 'oct' }); }
  } else {
    const t2 = section('CO', 3 - mu);
    for (const c of odd) out.push({ centre: c, solid: t2, kind: 'tile2' });
  }
  return out;
}
// T·T: the unit 4-cube [0, 1]⁴ cut by x1 + … + x4 = σ, shown in the slice's own 3D frame (the study's basis Bt).
const BT = [[0.5, 0.5, -0.5, -0.5], [0.5, -0.5, 0.5, -0.5], [0.5, -0.5, -0.5, 0.5]];
const to3 = (x) => BT.map((b) => b[0] * x[0] + b[1] * x[1] + b[2] * x[2] + b[3] * x[3]);
/** The corners of {x ∈ [0, 1]⁴, Σx = σ} in 3D (study s7 D, unit_slice). */
export function unitSlice(sigma) {
  const pts = new Map();
  for (let i = 0; i < 4; i++) for (let m = 0; m < 8; m++) {
    const rest = [m & 1, (m >> 1) & 1, (m >> 2) & 1], t = sigma - rest[0] - rest[1] - rest[2];
    if (t < -1e-12 || t > 1 + 1e-12) continue;
    const x = [...rest]; x.splice(i, 0, Math.min(1, Math.max(0, t)));
    const y = to3(x), k = y.map((v) => v.toFixed(7)).join(',');
    if (!pts.has(k)) pts.set(k, y);
  }
  return [...pts.values()];
}
/** A convex solid from its corners (for the T·T slice tiles): hull faces, tagged by the pair's planes. */
export function solidFromCorners(V, key = 'TT') {
  const p = pair(key), c = mean(V);
  const faces = hullFaces(V).map((loop) => {
    let n = unit(cross(sub(loop[1], loop[0]), sub(loop[2], loop[0])));
    if (dot(n, sub(loop[0], c)) < 0) { n = mul(n, -1); loop = [...loop].reverse(); }
    return { loop, n, d: dot(n, loop[0]), fam: familyOf(p, n) };
  });
  return { verts: V, faces };
}
/** The T·T slice's tiles near the centre at offset f: [{ centre, solid, height }], each 4-cube's tile at its local height σ = s − Σb. */
export function ttSliceTiles(f, reach = 1) {
  const out = [], s = 2 + f, seen = new Map();
  const rng = [];
  for (let a = -reach; a <= reach + 1; a++) rng.push(a);
  for (const b0 of rng) for (const b1 of rng) for (const b2 of rng) for (const b3 of rng) {
    const sigma = s - (b0 + b1 + b2 + b3);
    if (sigma <= 1e-9 || sigma >= 4 - 1e-9) continue;
    const centre3 = to3([b0 + 0.5, b1 + 0.5, b2 + 0.5, b3 + 0.5]);
    if (Math.hypot(...centre3) > reach + 0.9) continue;
    const local = unitSlice(sigma);
    if (local.length < 4) continue;
    const off = to3([b0, b1, b2, b3]);
    const key = sigma.toFixed(6);
    if (!seen.has(key)) seen.set(key, solidFromCorners(local.map((v) => sub(v, mean(local)))));
    out.push({ centre: add(off, mean(local)), solid: seen.get(key), height: sigma });
  }
  return out;
}

// ---- where the slice sits: a 2D plane through the 4D honeycomb, its cells' cross-sections, the slice a line ----
// A cell is { c (centre, 4D), cons: [[a (4D), b]] } meaning a · (x − c) ≤ b. The plane is x = t·u + z·w (u, w orthonormal in 4D);
// each cell is cut to a polygon by clipping the box with its half-planes.
function clip(poly, A, B, C) {   // keep A·t + B·z ≤ C
  const out = [], f = (p) => A * p[0] + B * p[1] - C;
  for (let i = 0; i < poly.length; i++) {
    const p = poly[i], q = poly[(i + 1) % poly.length], fp = f(p), fq = f(q);
    if (fp <= 0) out.push(p);
    if ((fp < 0 && fq > 0) || (fp > 0 && fq < 0)) { const s = fp / (fp - fq); out.push([p[0] + s * (q[0] - p[0]), p[1] + s * (q[1] - p[1])]); }
  }
  return out;
}
const dot4 = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2] + a[3] * b[3];
function signs4() { const out = []; for (let m = 0; m < 16; m++) out.push([0, 1, 2, 3].map((i) => ((m >> i) & 1 ? -1 : 1))); return out; }
const boxCons = (r) => [0, 1, 2, 3].flatMap((i) => [-1, 1].map((s) => { const a = [0, 0, 0, 0]; a[i] = s; return [a, r]; }));
const l1Cons = (r) => signs4().map((e) => [e, r]);
/** The diagram for the pair's slice at parameter p (C·O: μ; T·T: f). */
export function sliceDiagram(key, p) {
  const cells = [];
  let u, w, h, box, up, across = 't', hLabel = 'h', honeycomb;
  if (key === 'CO') {
    const s3 = Math.sqrt(3);
    box = [-2.2 * s3, 2.2 * s3, -1.6, 2.6];
    const { honeycomb: hc, h: hh } = coSlice(p);
    honeycomb = hc; h = hh;
    if (hc === 'rectTess') {
      u = [1 / s3, 1 / s3, 1 / s3, 0]; w = [0, 0, 0, 1]; up = 'x₄';
      for (let a = -3; a <= 3; a++) for (let z = -1; z <= 2; z++) {
        cells.push({ c: [2 * a, 2 * a, 2 * a, 2 * z], cons: [...boxCons(1), ...l1Cons(3)], kind: 'a' });
        cells.push({ c: [2 * a + 1, 2 * a + 1, 2 * a + 1, 2 * z + 1], cons: l1Cons(1), kind: 'b' });
      }
    } else {
      u = [0, 1 / s3, 1 / s3, 1 / s3]; w = [1, 0, 0, 0]; up = 'y₁';
      for (let a = -3; a <= 3; a++) for (let z = -1; z <= 2; z++) {
        cells.push({ c: [2 * z, 2 * a, 2 * a, 2 * a], cons: [...boxCons(1), ...l1Cons(2)], kind: 'a' });
        cells.push({ c: [2 * z + 1, 2 * a + 1, 2 * a + 1, 2 * a + 1], cons: [...boxCons(1), ...l1Cons(2)], kind: 'b' });
      }
    }
  } else {
    honeycomb = 'tess'; up = 'Σx/2'; hLabel = 's';
    u = [0.5, 0.5, -0.5, -0.5]; w = [0.5, 0.5, 0.5, 0.5];
    h = (2 + p) / 2; box = [-2.4, 2.4, -0.1, 2.9];
    const R = [-2, -1, 0, 1, 2, 3];
    for (const b0 of R) for (const b1 of R) for (const b2 of R) for (const b3 of R) {
      const c = [b0 + 0.5, b1 + 0.5, b2 + 0.5, b3 + 0.5];
      cells.push({ c, cons: boxCons(0.5), kind: (b0 + b1 + b2 + b3) % 2 ? 'b' : 'a' });
    }
  }
  const [x0, x1, y0, y1] = box, out = [];
  for (const cell of cells) {
    let poly = [[x0, y0], [x1, y0], [x1, y1], [x0, y1]];
    for (const [a, b] of cell.cons) { poly = clip(poly, dot4(a, u), dot4(a, w), b + dot4(a, cell.c)); if (poly.length < 3) break; }
    if (poly.length >= 3) {
      let area = 0; for (let i = 0; i < poly.length; i++) { const p0 = poly[i], p1 = poly[(i + 1) % poly.length]; area += p0[0] * p1[1] - p1[0] * p0[1]; }
      if (Math.abs(area) > 1e-6) out.push({ pts: poly, kind: cell.kind });
    }
  }
  return { honeycomb, box, cells: out, h, hLabel, up, across };
}

/** The world's turning outline in the DICTO wizard: Icosaxes, the cube cut by φ times the octahedron (the golden station of the sweep). */
export function dualCyclesPreviewEdges() {
  const S = section('CO', PHI), out = [], seen = new Set();
  for (const f of S.faces) f.loop.forEach((a, i) => {
    const b = f.loop[(i + 1) % f.loop.length], k = [a, b].map((v) => v.map((x) => x.toFixed(5)).join()).sort().join('|');
    if (!seen.has(k)) { seen.add(k); out.push([a, b]); }
  });
  return out;
}
