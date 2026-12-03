// The Stars (DICTO 2026-12-04: "we need a page in app for stars too now"). The DICTO Heptahedra cut (#126): each cell of a honeycomb
// is cut into tetrahedra from its centre, and each tetrahedron loses its three outer corners at 1/3; the corners cut at one vertex
// gather into one solid star. Four stars, from the exact constructions (hepta-stars-data.js):
//   c, h   the tetrahedral-octahedral honeycomb of close-packed layers, round an atom of a c layer and of an h layer: 48 corners
//          each, 24 from T heptahedra and 24 from O heptahedra; the h star is the c star with its upper half turned 60° about the
//          layers' normal (z);
//   cube   the cube grid, round a vertex: 48 corners;
//   perm   the bitruncated cubic honeycomb (permutahedra), round a vertex: 24 corners (scaled here to edge 1).
// Every corner keeps the star's centre as its first point, so the star is centred at the origin. The sonar range of each star (e0
// the deepest dent, e1 the farthest tip: distances from the centre, edge 1) is checked against the corners in the unit tests.
import { STAR_C, STAR_H, STAR_CUBE, STAR_PERM } from './hepta-stars-data.js';

const PERM_SCALE = 1 / Math.SQRT2;   // the permutations of (0, ±1, ±2) have edge √2
export const STARS = {
  c: { corners: STAR_C.map(([kind, v]) => ({ kind, v })), e0: Math.sqrt(6) / 12, e1: 1 / 3, axis: [0, 0, 1], fold: 3, halves: true },
  h: { corners: STAR_H.map(([kind, v]) => ({ kind, v })), e0: Math.sqrt(6) / 12, e1: 1 / 3, axis: [0, 0, 1], fold: 3, halves: true },
  cube: { corners: STAR_CUBE.map((v) => ({ kind: 'C', v })), e0: Math.SQRT2 / 6, e1: 1 / 3, axis: [0, 0, 1], fold: 4, halves: false },
  perm: { corners: STAR_PERM.map((v) => ({ kind: 'P', v: v.map((p) => p.map((x) => x * PERM_SCALE)) })), e0: Math.SQRT2 / 6, e1: Math.sqrt(10) / 6, axis: [0, 1, 0], fold: 2, halves: false },
};
// What each button shows: the c and h stars side by side, or one star alone.
export const STAR_VIEWS = { ch: ['c', 'h'], c: ['c'], h: ['h'], cube: ['cube'], perm: ['perm'] };
export const STAR_VIEW_KEYS = Object.keys(STAR_VIEWS);
// Colours: T and O the element colours (red, yellow), the cube star the cube's green, the permutahedron star a neutral blue-grey.
export const STAR_COLOURS = { T: 0xcd3e28, O: 0xe8c852, C: 0x488e48, P: 0x8796ad };

const mean = (P) => P.reduce((s, p) => s.map((x, i) => x + p[i] / P.length), [0, 0, 0]);
/** The corner's centre (its pull-apart direction) and whether it lies in the upper half (above the layer plane z = 0). */
export const cornerCentre = (c) => mean(c.v);
export const isUpper = (c) => cornerCentre(c)[2] > 1e-9;
/** The data frame has z as the axis; the scene is y-up: (x, y, z) → (x, z, −y). */
export const toScene = (p) => [p[0], p[2], -p[1]];
/** Farthest corner point from the centre (the star's radius). */
export const starRadius = (key) => Math.max(...STARS[key].corners.flatMap((c) => c.v.map((p) => Math.hypot(...p))));

/** The star's corners with the upper half turned by angle about z (the unit tests: the c star's upper half turned 60° is the h star). */
export function turnUpper(key, angle) {
  const co = Math.cos(angle), si = Math.sin(angle);
  return STARS[key].corners.map((c) => (isUpper(c) ? { ...c, v: c.v.map(([x, y, z]) => [co * x - si * y, si * x + co * y, z]) } : c));
}

/** The family card's preview: the outer edges of the c star (each corner's face opposite the centre). */
export function heptaStarsPreviewEdges() {
  const out = [];
  for (const c of STARS.c.corners) { const [, a, b, d] = c.v.map(toScene); out.push([a, b], [b, d], [d, a]); }
  return out;
}
