// The paper's views (DICTO 2026-12-08: "views follow paper"): one scene per figure of #8, The Euclid–Kepler–Pacioli Cell
// (Version 3), drawn in the EKP world (world-roof-fold.js) from the cell's own data (roof-fold.js), in the app's colours for
// these solids. Everything is in cell units (cube ±1); the world scales by its world scale. Checked in
// tests/unit/ekp-paper-views.test.mjs.
//
// A scene is { layers, spheres, nodes, fit }:
//   layers: [{ polys: [{ polygon, offset, colour }], edges: [{ a, b, offset }], opacity, edgeColor }], one material each;
//   spheres: [{ centre, r, colour, opacity }]; nodes: [points]; fit: { centre, r, dir }.
import { PHI, roofFoldCell, roofFoldSolids, ROOF_FOLD_COLOURS as C, siteParity } from '../krp-core/src/geometry-extensions/roof-fold.js';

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
const layer = (polys, edges, opacity, edgeColor = 0x0b1220) => ({ polys, edges, opacity, edgeColor });
const solidLayer = (kind, offsets, opacity, colour = C[kind], s = 1) => layer(
  offsets.flatMap((offset) => S()[kind].faces.map((polygon) => ({ polygon: polygon.map((p) => scale(p, s)), offset, colour }))),
  offsets.flatMap((offset) => S()[kind].edges.map(([a, b]) => ({ a: scale(a, s), b: scale(b, s), offset }))),
  opacity,
);
const edgesOnly = (kind, offsets, colour = C[kind]) => ({ ...solidLayer(kind, offsets, 0), polys: [], edgeColor: colour });
const cells = (lo, hi) => { const out = []; for (let x = lo; x <= hi; x++) for (let y = lo; y <= hi; y++) for (let z = lo; z <= hi; z++) out.push([x, y, z]); return out; };
const at = (site, shift = O) => add(scale(site, 2), shift);

export function paperScene(fig, { u = PARTIAL_STOP_U.excavated } = {}) {
  const here = [O];
  switch (fig) {
    // Fig. 1: one cell, all on the same 20 + 12 points.
    case 'fig1': return { layers: [solidLayer('ico', here, 1), solidLayer('star', here, 0.42), solidLayer('dodeca', here, 0.16), edgesOnly('cube', here)], spheres: [], nodes: [], fit: { centre: O, r: Math.sqrt(3) } };
    // Fig. 2: Kepler's chain, icosahedron ⊂ octahedron ⊂ stella octangula ⊂ cube.
    case 'fig2': return { layers: [solidLayer('ico', here, 1), solidLayer('oct', here, 0.45), solidLayer('stella', here, 0.25), solidLayer('cube', here, 0.1)], spheres: [], nodes: [], fit: { centre: O, r: Math.sqrt(3) } };
    // Fig. 3: Pacioli's three rectangles, corners the icosahedron, in the cube, with the 13 nodes.
    case 'fig3': return { layers: [solidLayer('rects', here, 0.85), edgesOnly('ico', here), edgesOnly('cube', here)], spheres: [], nodes: roofFoldCell().nodes, fit: { centre: O, r: Math.sqrt(3) } };
    // Fig. 4: (a) the coordinate triple, (b) all fifteen, and below the five triples.
    case 'fig4': {
      const R = goldenRectangles15();
      // each panel turned the same way (a quarter of the way round y, then tipped about x) so the solids are seen obliquely while
      // the panels stay in one row facing the camera
      const [cy, sy, cx, sx] = [Math.cos(0.45), Math.sin(0.45), Math.cos(-0.35), Math.sin(-0.35)];
      const turn = ([x, y, z]) => { const x1 = cy * x + sy * z, z1 = -sy * x + cy * z; return [x1, cx * y - sx * z1, sx * y + cx * z1]; };
      const panel = (rects, offset, s) => layer(rects.map((r) => ({ polygon: r.polygon.map((p) => scale(turn(p), s)), offset, colour: TRIPLE_COLOURS[r.triple] })), [], 0.92);
      const icoAt = (offset, s) => edgesOnly('ico', [offset]).edges.map((e) => ({ ...e, a: scale(turn(e.a), s), b: scale(turn(e.b), s) }));
      const A = [-1, 0.75, 0], B = [1, 0.75, 0], small = 0.55, row = [-2, -1, 0, 1, 2].map((x) => [x * 0.95, -0.85, 0]);
      const layers = [panel(R.filter((r) => r.triple === 0), A, 1), panel(R, B, 1), ...row.map((o, n) => panel(R.filter((r) => r.triple === n), o, small))];
      layers.push({ polys: [], edges: [...icoAt(A, 1), ...icoAt(B, 1), ...row.flatMap((o) => icoAt(o, small))], opacity: 0, edgeColor: C.ico });
      return { layers, spheres: [], nodes: [], fit: { centre: [0, 0, 0], r: 2.2, dir: [0, 0, 1] } };
    }
    // Fig. 5: a 3 × 3 × 3 block: icosahedra, dodecahedron edges, cube edges, the 13 nodes per cell.
    case 'fig5': {
      const sites = cells(-1, 1), offs = sites.map((s) => at(s));
      const nodes = sites.flatMap((s) => roofFoldCell().ico.map((p) => add(p, at(s))));
      for (const x of [-3, -1, 1, 3]) for (const y of [-3, -1, 1, 3]) for (const z of [-3, -1, 1, 3]) nodes.push([x, y, z]);
      return { layers: [solidLayer('ico', offs, 1), edgesOnly('dodeca', offs), edgesOnly('cube', offs)], spheres: [], nodes, fit: { centre: O, r: 4.4 } };
    }
    // Fig. 6: two face neighbours, their dodecahedra overlapping by exactly two roofs.
    case 'fig6': return { layers: [solidLayer('dodeca', [[-1, 0, 0], [1, 0, 0]], 0.5)], spheres: [], nodes: [], fit: { centre: O, r: 2.8 } };
    // Fig. 7: the EKP network, great stellated dodecahedra on the even cells, icosahedra on the odd cells (3 × 3 × 3).
    case 'fig7': {
      const sites = cells(-1, 1);
      return { layers: [solidLayer('star', sites.filter((s) => siteParity(...s) === 0).map((s) => at(s)), 1), solidLayer('ico', sites.filter((s) => siteParity(...s) === 1).map((s) => at(s)), 1)], spheres: [], nodes: [], fit: { centre: O, r: 4.6 } };
    }
    // Fig. 8: the Vacuus-Solid (dodecahedron, 5 − 2√5), see-through with the icosahedron as its core; it and its polar twin, the
    // great stellated dodecahedron, each in the cube's insphere (radius 1). Cube edges.
    case 'fig8': {
      const L = [-3.8, 0, 0], M = [0, 0, 0], Rt = [3.8, 0, 0];
      const pits = (offset, opacity) => layer(partialVacuus(5 - 2 * SQ5).walls.map((w) => ({ polygon: w.polygon, offset, colour: C.dodeca })), ringEdges(partialVacuus(5 - 2 * SQ5).walls.map((w) => w.polygon)).map(([a, b]) => ({ a, b, offset })), opacity);
      return {
        layers: [solidLayer('ico', [L], 1), pits(L, 0.3), pits(M, 1), solidLayer('star', [Rt], 1), edgesOnly('cube', [L, M, Rt])],
        spheres: [{ centre: M, r: 1, colour: INSPHERE, opacity: 0.55 }, { centre: Rt, r: 1, colour: INSPHERE, opacity: 0.55 }],
        nodes: [], fit: { centre: O, r: 5.8, dir: [0.35, 0.3, 1] },
      };
    }
    // Fig. 9: one star (an even cell) with its six face-neighbour icosahedra; a 2 × 2 × 2 block, stars see-through on the even
    // cells, icosahedra on the odd cells.
    case 'fig9': {
      const left = [-4, 0, 0], right = [3, -1, -1];
      const six = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]].map((s) => at(s, left));
      const block = cells(0, 1);
      return {
        layers: [solidLayer('star', [left], 1), solidLayer('ico', six, 1), edgesOnly('cube', [left]),
          solidLayer('ico', block.filter((s) => siteParity(...s) === 1).map((s) => at(s, right)), 1),
          solidLayer('star', block.filter((s) => siteParity(...s) === 0).map((s) => at(s, right)), 0.45),
          edgesOnly('cube', block.map((s) => at(s, right)))],
        spheres: [], nodes: [], fit: { centre: [0, 0, 0], r: 7, dir: [0.3, 0.35, 1] },
      };
    }
    // Fig. 10: Vacuus-Solid (dodecahedron, t); the Vacuus itself (t = 0) see-through.
    case 'fig10': {
      const t = partialTOfU(u), { walls } = partialVacuus(t);
      const polys = walls.map((w) => ({ polygon: w.polygon, offset: O, colour: C.dodeca }));
      const edges = t === 1 ? S().dodeca.edges.map(([a, b]) => ({ a, b, offset: O })) : ringEdges(walls.map((w) => w.polygon)).map(([a, b]) => ({ a, b, offset: O }));
      return { layers: [layer(polys, edges, t === 0 ? 0.3 : 1)], spheres: [], nodes: [], fit: { centre: O, r: Math.sqrt(3) }, t };
    }
    // §6: the cell's two fair dice, d18 (dodecahedron ∩ cube) and d20 (dodecahedron ∩ octahedron), side by side.
    case 'dice': {
      const L = [-1.8, 0, 0], R = [1.8, 0, 0];
      const die = (name, offset) => { const F = cellDie(name); return layer(F.map((f) => ({ polygon: f.polygon, offset, colour: C[f.kind] })), ringEdges(F.map((f) => f.polygon)).map(([a, b]) => ({ a, b, offset })), 1); };
      return { layers: [die('d18', L), die('d20', R)], spheres: [], nodes: [], fit: { centre: O, r: 3.4, dir: [0.3, 0.4, 1] } };
    }
    default: return null;
  }
}
