// The paper's views (DICTO 2026-12-08: "views follow paper"): one scene per figure of #8, The Euclid–Kepler–Pacioli Cell
// (Version 3), drawn in the EKP world (world-roof-fold.js) from the cell's own data (roof-fold.js), in the app's colours for
// these solids. Everything is in cell units (cube ±1); the world scales by its world scale. Checked in
// tests/unit/ekp-paper-views.test.mjs.
//
// A scene is { layers, spheres, nodes, fit }:
//   layers: [{ polys: [{ polygon, offset, colour }], edges: [{ a, b, offset }], opacity, edgeColor }], one material each;
//   spheres: [{ centre, r, colour, opacity }]; nodes: [points]; fit: { centre, r, dir }.
import { PHI, roofFoldCell, roofFoldSolids, ROOF_FOLD_COLOURS as C, siteParity, turnPoint } from '../krp-core/src/geometry-extensions/roof-fold.js';

const SQ5 = Math.sqrt(5);
export const PAPER_FIGS = ['fig1', 'fig2', 'fig3', 'fig4', 'fig5', 'fig6', 'fig7', 'fig8', 'fig9', 'fig10', 'dice'];
// The five named depths of Fig. 10, t from the solid (1) to its Vacuus (0); exact strings shown as they are written in the paper.
export const PARTIAL_STOPS = [
  { key: 'solid', t: 1, exact: '1' },
  { key: 'deltoidal', t: SQ5 / 3, exact: '√5/3' },
  { key: 'excavated', t: 5 - 2 * SQ5, exact: '5 − 2√5' },
  { key: 'triakis', t: (10 - 3 * SQ5) / 11, exact: '(10 − 3√5)/11' },
  { key: 'vacuus', t: 0, exact: '0' },
];
// The slider 0..1000 is t × 1000; at a stop, t is the stop's exact value.
export const PARTIAL_STOP_U = Object.fromEntries(PARTIAL_STOPS.map((s) => [s.key, Math.round(s.t * 1000)]));
export const partialStopOfU = (u) => PARTIAL_STOPS.find((s) => PARTIAL_STOP_U[s.key] === u) ?? null;
export const partialTOfU = (u) => partialStopOfU(u)?.t ?? Math.max(0, Math.min(1000, u)) / 1000;
// §6: the cell's two fair dice. The dodecahedron's faces at 1, the cube's (or octahedron's) face planes at μ. The d18 value is
// the paper's (double precision; exact as a root of a degree-48 polynomial, #111); the d20 value exact: μ² is the larger root of
// 361x² − 390x + 45, so μ = √(195 + 66√5)/19.
export const DICE = {
  d18: { mu: 0.962978964170, exact: null, faces: 18, with: 'cube' },
  d20: { mu: Math.sqrt(195 + 66 * SQ5) / 19, exact: '√(195 + 66√5)/19', faces: 20, with: 'oct' },
};
// Fig. 4: the colours of the five perpendicular triples are labels only (the paper's neutral palette).
export const TRIPLE_COLOURS = [0xd6b46a, 0x9c7448, 0x7f93a8, 0xc99e95, 0x8f8a80];
const INSPHERE = 0xe8e0d0;

const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const scale = (a, s) => a.map((c) => c * s);
const unit = (a) => scale(a, 1 / Math.hypot(...a));
const centroid = (P) => scale(P.reduce(add), 1 / P.length);
const O = [0, 0, 0];

let solidsCache = null;
const S = () => (solidsCache ??= roofFoldSolids());
const ringEdges = (faces) => faces.flatMap((f) => f.map((a, i) => [a, f[(i + 1) % f.length]]));

/** The 15 golden rectangles of the cell's icosahedron (Fig. 4): one per pair of opposite edges, corners p, q, −p, −q (the two
 *  edges are its short sides), in 5 mutually perpendicular triples; triple 0 is the coordinate planes (Fig. 3).
 *  [{ polygon, normal, triple }]. */
export function goldenRectangles15() {
  const { ico, icoEdges } = roofFoldCell();
  const key = (p) => p.map((c) => Math.round(c * 1e9) + 0).join();
  const rects = [], seen = new Set();
  for (const [i, j] of icoEdges) {
    const p = ico[i], q = ico[j];
    const k = [key(p), key(q)].sort().join('|'), kOpp = [key(scale(p, -1)), key(scale(q, -1))].sort().join('|');
    if (seen.has(kOpp)) continue;
    seen.add(k);
    rects.push({ polygon: [p, q, scale(p, -1), scale(q, -1)], normal: unit(cross(p, q)) });
  }
  // Triples: the planes perpendicular to each other (each plane meets exactly two others at right angles).
  const perp = (a, b) => Math.abs(dot(a.normal, b.normal)) < 1e-9;
  const triples = [];
  for (const r of rects) {
    if (r.triple !== undefined) continue;
    const mates = rects.filter((s) => s !== r && perp(r, s));
    const triple = [r, ...mates];
    const coordinate = triple.every((s) => s.normal.filter((c) => Math.abs(c) > 1e-9).length === 1);
    triple.forEach((s) => { s.triple = -1; });
    if (coordinate) triples.unshift(triple); else triples.push(triple);
  }
  triples.forEach((T, n) => T.forEach((s) => { s.triple = n; }));
  return rects;
}

/** Vacuus-Solid (dodecahedron, t) of the cell's dodecahedron (Fig. 8 at t = 5 − 2√5, Fig. 10): each pentagon replaced by the
 *  five triangles from its edges to the pit tip t × the face centre. At t = 1 the tips lie in the faces (the dodecahedron); at
 *  t = 0 they meet at the centre (the fins). [{ polygon, face }] and the tips. */
export function partialVacuus(t) {
  const faces = S().dodeca.faces;
  const tips = faces.map((f) => scale(centroid(f), t));
  const walls = faces.flatMap((f, n) => f.map((a, i) => ({ polygon: [a, f[(i + 1) % f.length], tips[n]], face: n })));
  return { walls, tips, faces };
}

// Sutherland–Hodgman: keep the part of polygon P with n·x ≤ d.
function clip(P, n, d) {
  const out = [];
  for (let i = 0; i < P.length; i++) {
    const a = P[i], b = P[(i + 1) % P.length], da = dot(n, a) - d, db = dot(n, b) - d;
    if (da <= 1e-12) out.push(a);
    if ((da < -1e-12 && db > 1e-12) || (da > 1e-12 && db < -1e-12)) out.push(add(a, scale(sub(b, a), da / (da - db))));
  }
  return out;
}
/** The convex solid { x : n·x ≤ d for every plane }: its faces as polygons (outward, counter-clockwise), each tagged with its
 *  plane's index. Planes that give no face are left out. */
export function halfSpaceSolid(planes) {
  const faces = [];
  planes.forEach(([n, d], k) => {
    const u = unit(Math.abs(n[0]) < 0.9 ? cross(n, [1, 0, 0]) : cross(n, [0, 1, 0])), w = cross(n, u), c = scale(n, d), R = 50;
    let P = [add(c, add(scale(u, R), scale(w, R))), add(c, add(scale(u, -R), scale(w, R))), add(c, add(scale(u, -R), scale(w, -R))), add(c, add(scale(u, R), scale(w, -R)))];
    planes.forEach(([m, e], j) => { if (j !== k && P.length) P = clip(P, m, e); });
    // merge corners closer than 1e-9 (clipping through a vertex)
    P = P.filter((p, i) => Math.hypot(...sub(p, P[(i + 1) % P.length])) > 1e-9);
    if (P.length >= 3) faces.push({ polygon: P, plane: k });
  });
  return faces;
}
/** §6: the cell's die (d18: dodecahedron + cube; d20: dodecahedron + octahedron), dodecahedron faces at r (the cell
 *  dodecahedron's own inradius by default), the other face planes at μ r. Faces tagged 'dodeca' or the other kind. */
export function cellDie(name, r = dodecaInradius()) {
  const { mu, with: other } = DICE[name];
  const D = roofFoldCell().ico.map(unit).map((n) => [n, r]);
  const X = other === 'cube'
    ? [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]].map((n) => [n, mu * r])
    : [[1, 1, 1], [1, 1, -1], [1, -1, 1], [1, -1, -1], [-1, 1, 1], [-1, 1, -1], [-1, -1, 1], [-1, -1, -1]].map((n) => [unit(n), mu * r]);
  return halfSpaceSolid([...D, ...X]).map((f) => ({ polygon: f.polygon, kind: f.plane < 12 ? 'dodeca' : other }));
}
export const dodecaInradius = () => { const f = S().dodeca.faces[0]; return Math.hypot(...centroid(f)); };

// ---- the scenes ----
// Composition follows the paper's figures: the same panels, see-through choices and viewing directions (the scene scripts of
// studies 2026-12-04-ekp-vacuus and 2026-11-24-vacuus-build-renders give DIR for Figs. 4, 8, 9, 10; Figs. 1–3 and 5–7, from
// Version 1, are app renders with each solid's edges in its own colour). Colours stay the EKP world's own (DICTO 2026-12-08).
const DARK = 0x2b261e; // the paper's edge colour in Figs. 4 and 8–10
const DIR_APP = [0.62, 0.5, 1];          // Figs. 1–3, 5–7: the oblique view of the Version 1 renders
const DIR_V4 = [0.36, 0.30, 0.88];       // Figs. 8, 9 (left), 10 (ekp_scenes_v4.py, partial_vacuus_scenes.py)
const DIR_BLOCK = [0.42, 0.34, 0.84];    // Fig. 9 right (the 2 × 2 × 2 block)
const DIR_P15 = [0.30, 0.45, 0.84];      // Fig. 4 (pacioli15_scenes.py)
const layer = (polys, edges, opacity, edgeColor = DARK, extra = {}) => ({ polys, edges, opacity, edgeColor, ...extra });
// one solid kind at some offsets; edges in the solid's own colour unless given
const solidLayer = (kind, offsets, opacity, edgeColor = C[kind], extra = {}) => layer(
  offsets.flatMap((offset) => S()[kind].faces.map((polygon) => ({ polygon, offset, colour: C[kind] }))),
  offsets.flatMap((offset) => S()[kind].edges.map(([a, b]) => ({ a, b, offset }))),
  opacity, edgeColor, extra,
);
const edgesOnly = (kind, offsets, colour = C[kind]) => ({ ...solidLayer(kind, offsets, 0, colour), polys: [] });
const cells = (lo, hi) => { const out = []; for (let x = lo; x <= hi; x++) for (let y = lo; y <= hi; y++) for (let z = lo; z <= hi; z++) out.push([x, y, z]); return out; };
const at = (site, shift = O) => add(scale(site, 2), shift);
const pitsLayer = (t, opacity, offset = O) => { const { walls } = partialVacuus(t); return layer(walls.map((w) => ({ polygon: w.polygon, offset, colour: C.dodeca })), ringEdges(walls.map((w) => w.polygon)).map(([a, b]) => ({ a, b, offset })), opacity); };

// The camera frame of a view direction (up = y, as the paper's renderer): right, up, towards the viewer.
const frame = (dir) => { const d = unit(dir), r = unit(cross([0, 1, 0], d)); return [r, cross(d, r), d]; };
const single = (dir, layers, extra = {}) => ({ layers, spheres: [], nodes: [], dir, ...extra });
// Panels side by side (a wide screen) or one under another (a tall one), each seen along its own figure's direction: a panel
// drawn along another direction than the scene's is turned rigidly so it shows as the paper draws it. rows: [[panel, …], …];
// a panel is { layers, spheres, nodes, dir, s } (s: its size, 1 by default). Returns one scene with every coordinate absolute.
function arrange(rows, dir, aspect) {
  const [R, U, D] = frame(dir);
  const tall = aspect < 1 && rows.length === 1;
  if (tall) rows = rows[0].map((p) => [p]);
  const placed = [];
  const flat = (p, M, shift) => {
    const T = (q) => add(M(q), shift);
    const pts = [];
    const layers = p.layers.map((L) => ({ ...L,
      polys: L.polys.map((q) => { const polygon = q.polygon.map((v) => T(scale(add(v, q.offset), p.s ?? 1))); pts.push(...polygon); return { ...q, polygon, offset: O }; }),
      edges: L.edges.map((e) => { const a = T(scale(add(e.a, e.offset), p.s ?? 1)), b = T(scale(add(e.b, e.offset), p.s ?? 1)); pts.push(a, b); return { a, b, offset: O }; }) }));
    return { layers, spheres: p.spheres.map((s) => ({ ...s, centre: T(scale(s.centre, p.s ?? 1)), r: s.r * (p.s ?? 1) })), nodes: p.nodes.map((v) => T(scale(v, p.s ?? 1))), pts };
  };
  // the turn taking the panel's own frame to the scene's
  const turnOf = (pdir) => { const [r2, u2, d2] = frame(pdir); return (v) => add(add(scale(R, dot(v, r2)), scale(U, dot(v, u2))), scale(D, dot(v, d2))); };
  // sizes in the screen plane, then placement row by row
  const rowsDone = rows.map((row) => row.map((p) => {
    const M = turnOf(p.dir ?? dir), f = flat(p, M, O);
    const ext = (A) => Math.max(...f.pts.map((v) => Math.abs(dot(v, A))), ...f.spheres.map((s) => Math.abs(dot(s.centre, A)) + s.r));
    return { p, M, E: Math.max(ext(R), ext(U)) * 1.04 };
  }));
  const gap = 0.06;
  const heights = rowsDone.map((row) => Math.max(...row.map((x) => x.E)));
  const totalH = heights.reduce((a, h) => a + 2 * h, 0) * (1 + gap);
  let y = totalH / 2, W = 0;
  rowsDone.forEach((row, i) => {
    const h = heights[i] * (1 + gap); y -= h;
    const width = row.reduce((a, x) => a + 2 * x.E * (1 + gap), 0);
    W = Math.max(W, width / 2);
    let x = -width / 2;
    for (const it of row) { x += it.E * (1 + gap); placed.push(flat(it.p, it.M, add(scale(R, x), scale(U, y)))); x += it.E * (1 + gap); }
    y -= h;
  });
  // the fit: the camera's distance follows the taller of the height and the width over the screen's shape (the panel covers about
  // a fifth of the height)
  const m = Math.min(0.8, aspect);
  const r = Math.max((totalH / 2) * m / 0.8, (W * m) / aspect);
  return { layers: placed.flatMap((x) => x.layers), spheres: placed.flatMap((x) => x.spheres), nodes: placed.flatMap((x) => x.nodes), fit: { centre: O, r, dir } };
}

// Fig. 4's colours label the triples in the order the paper's script finds them (pacioli15_scenes.py: its icosahedron (0, ±1, ±φ)
// cyclic, its edges and rectangles in that order, the coordinate triple first); this gives the triple of a plane normal.
let paperTriples = null;
function paperTriple(n) {
  if (!paperTriples) {
    const I = [];
    for (const a of [1, -1]) for (const b of [1, -1]) I.push([0, a, b * PHI], [b * PHI, 0, a], [a, b * PHI, 0]);
    const E = [];
    for (let i = 0; i < 12; i++) for (let j = i + 1; j < 12; j++) if (Math.abs(Math.hypot(...sub(I[i], I[j])) - 2) < 1e-9) E.push([i, j]);
    const opp = (i) => I.findIndex((v) => Math.hypot(...add(v, I[i])) < 1e-9);
    const rects = [], seen = new Set();
    for (const [i, j] of E) { const k = [i, j, opp(i), opp(j)].sort((x, y) => x - y).join(); if (!seen.has(k)) { seen.add(k); rects.push([i, j, opp(i), opp(j)]); } }
    const nrm = rects.map((r) => unit(cross(sub(I[r[1]], I[r[0]]), sub(I[r[2]], I[r[0]]))));
    const trip = [], used = new Set();
    for (let x = 0; x < 15; x++) { if (used.has(x)) continue; const t = [x, ...nrm.map((_, y) => y).filter((y) => y !== x && Math.abs(dot(nrm[x], nrm[y])) < 1e-9)]; trip.push(t); t.forEach((y) => used.add(y)); }
    const c = trip.findIndex((t) => t.every((x) => Math.max(...nrm[x].map(Math.abs)) > 1 - 1e-9));
    trip.unshift(...trip.splice(c, 1));
    paperTriples = trip.flatMap((t, k) => t.map((x) => [nrm[x], k]));
  }
  return paperTriples.find(([m]) => Math.abs(Math.abs(dot(m, n)) - 1) < 1e-9)[1];
}

export function paperScene(fig, { u = PARTIAL_STOP_U.excavated, aspect = 1.4 } = {}) {
  const here = [O], R3 = Math.sqrt(3);
  const one = (sc, r = R3) => ({ ...sc, fit: { centre: O, r, dir: sc.dir } });
  switch (fig) {
    // Fig. 1: one cell, all on the same 20 + 12 points: the icosahedron in front, the star and the dodecahedron see-through, the cube's edges.
    case 'fig1': return one(single(DIR_APP, [solidLayer('dodeca', here, 0.22), solidLayer('star', here, 0.8), solidLayer('ico', here, 0.78, C.ico, { onTop: true }), edgesOnly('cube', here)]));
    // Fig. 2: Kepler's chain, icosahedron ⊂ octahedron ⊂ stella octangula ⊂ cube.
    case 'fig2': return one(single(DIR_APP, [solidLayer('cube', here, 0.06), solidLayer('stella', here, 0.3), solidLayer('oct', here, 0.45), solidLayer('ico', here, 0.72, C.ico, { onTop: true })]));
    // Fig. 3: Pacioli's three rectangles, corners the icosahedron (its edges), in the faint cube, with the 13 nodes.
    case 'fig3': return one({ ...single(DIR_APP, [solidLayer('cube', here, 0.05), solidLayer('rects', here, 0.82), edgesOnly('ico', here)]), nodes: roofFoldCell().nodes }, 1.45);
    // Fig. 4: (a) the coordinate triple in the see-through icosahedron, (b) all fifteen; below, the five triples.
    case 'fig4': {
      const R = goldenRectangles15();
      const plates = (rects) => layer(rects.map((r) => ({ polygon: r.polygon, offset: O, colour: TRIPLE_COLOURS[paperTriple(turnPoint(r.normal))] })), rects.flatMap((r) => r.polygon.map((a, i) => ({ a, b: r.polygon[(i + 1) % 4], offset: O }))), 1);
      const ico = (glass) => (glass ? solidLayer('ico', here, 0.16) : edgesOnly('ico', here));
      // the paper draws this icosahedron in the other of its two cube orientations (edge 2: (0, ±1, ±φ) cyclic): a quarter turn about z
      const q = (L) => ({ ...L, polys: L.polys.map((x) => ({ ...x, polygon: x.polygon.map(turnPoint) })), edges: L.edges.map((e) => ({ ...e, a: turnPoint(e.a), b: turnPoint(e.b) })) });
      const panel = (rects, glass, s) => ({ layers: [q(plates(rects)), q(ico(glass))], spheres: [], nodes: [], s });
      return arrange([[panel(R.filter((r) => r.triple === 0), true, 1), panel(R, false, 1)], [0, 1, 2, 3, 4].map((n) => panel(R.filter((r) => paperTriple(turnPoint(r.normal)) === n), false, 0.46))], DIR_P15, aspect);
    }
    // Fig. 5: a 3 × 3 × 3 block: icosahedra, dodecahedron edges, cube edges, the 13 nodes per cell.
    case 'fig5': {
      const sites = cells(-1, 1), offs = sites.map((s) => at(s));
      const nodes = sites.flatMap((s) => roofFoldCell().ico.map((p) => add(p, at(s))));
      for (const x of [-3, -1, 1, 3]) for (const y of [-3, -1, 1, 3]) for (const z of [-3, -1, 1, 3]) nodes.push([x, y, z]);
      return one({ ...single(DIR_APP, [solidLayer('ico', offs, 0.88), edgesOnly('dodeca', offs), edgesOnly('cube', offs)]), nodes }, 3.3);
    }
    // Fig. 6: two face neighbours, their see-through dodecahedra overlapping by exactly two roofs, with the two cubes' edges.
    case 'fig6': return one(single(DIR_APP, [solidLayer('dodeca', [[-1, 0, 0], [1, 0, 0]], 0.5), edgesOnly('cube', [[-1, 0, 0], [1, 0, 0]])]), 2.8);
    // Fig. 7: the EKP network, great stellated dodecahedra on the even cells, icosahedra on the odd cells (3 × 3 × 3).
    case 'fig7': {
      const sites = cells(-1, 1);
      return one(single(DIR_APP, [solidLayer('star', sites.filter((s) => siteParity(...s) === 0).map((s) => at(s)), 1), solidLayer('ico', sites.filter((s) => siteParity(...s) === 1).map((s) => at(s)), 1)]), 4.6);
    }
    // Fig. 8: Vacuus-Solid (dodecahedron, 5 − 2√5) see-through (0.30) with the icosahedron as its core; it, and its polar twin the
    // great stellated dodecahedron, each with the cube's insphere (radius 1, 0.30). Cube edges in every panel. All along DIR_V4.
    case 'fig8': {
      const t = 5 - 2 * SQ5, sphere = { centre: O, r: 1, colour: INSPHERE, opacity: 0.3 };
      const star = solidLayer('star', here, 1, DARK);
      return arrange([[
        { layers: [solidLayer('ico', here, 1, DARK), pitsLayer(t, 0.3), edgesOnly('cube', here)], spheres: [], nodes: [] },
        { layers: [pitsLayer(t, 1), edgesOnly('cube', here)], spheres: [sphere], nodes: [] },
        { layers: [star, edgesOnly('cube', here)], spheres: [sphere], nodes: [] },
      ]], DIR_V4, aspect);
    }
    // Fig. 9: one star (an even cell) with its six face-neighbour icosahedra and its cube; a 2 × 2 × 2 block about its inner corner,
    // stars see-through (0.35) on the even cells, icosahedra on the odd cells, every cube's edges (seen along DIR_BLOCK).
    case 'fig9': {
      const six = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]].map((s) => at(s));
      const block = cells(0, 1), ctr = [-1, -1, -1];
      return arrange([[
        { layers: [solidLayer('star', here, 1, DARK), solidLayer('ico', six, 1, DARK), edgesOnly('cube', here)], spheres: [], nodes: [] },
        { layers: [solidLayer('ico', block.filter((s) => siteParity(...s) === 1).map((s) => at(s, ctr)), 1, DARK), solidLayer('star', block.filter((s) => siteParity(...s) === 0).map((s) => at(s, ctr)), 0.35, DARK), edgesOnly('cube', block.map((s) => at(s, ctr)))], spheres: [], nodes: [], dir: DIR_BLOCK },
      ]], DIR_V4, aspect);
    }
    // Fig. 10: Vacuus-Solid (dodecahedron, t); the Vacuus itself (t = 0) see-through (0.32).
    case 'fig10': {
      const t = partialTOfU(u);
      const L = t === 1 ? layer(S().dodeca.faces.map((polygon) => ({ polygon, offset: O, colour: C.dodeca })), S().dodeca.edges.map(([a, b]) => ({ a, b, offset: O })), 1) : pitsLayer(t, t === 0 ? 0.32 : 1);
      return { ...one(single(DIR_V4, [L])), t };
    }
    // §6 (no figure in the paper): the cell's two fair dice, d18 (dodecahedron ∩ cube) and d20 (dodecahedron ∩ octahedron).
    case 'dice': {
      const die = (name) => { const F = cellDie(name); return { layers: [layer(F.map((f) => ({ polygon: f.polygon, offset: O, colour: C[f.kind] })), ringEdges(F.map((f) => f.polygon)).map(([a, b]) => ({ a, b, offset: O })), 1)], spheres: [], nodes: [] }; };
      return arrange([[die('d18'), die('d20')]], DIR_V4, aspect);
    }
    default: return null;
  }
}
