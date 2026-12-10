// DICTO's roof pieces (DICTO 2026-12-10: "can you build the set so they connect in the app of four in two out and four out and
// two in"), a view of the Euclid–Kepler–Pacioli Cell Network (world-roof-fold.js), on Euclid's roofs at h = 1/φ (euclid-roofs.js):
//   P (DICTO's build): Euclid's roofs out on four faces (±y, ±z), the other two (±x) folded into the cube;
//   Q (the partner): roofs out on ±x, folded in on ±y, ±z.
// In a 3-D checkerboard (every neighbour of a P is a Q) they fill space: each roof enters the facing hollow. A folded-in roof is
// the roof reflected in its own face plane. `turn` (default on, as DICTO built it, 2026-12-10: "all four in are just 90 degree
// translations, which always leaves the tip of pentagon facing out so they all match"): the x-roofs (P's two folded in, and the Q
// roofs that enter them) are turned 90° about their face normal; every roof still meets a matching hollow. Neighbouring folded-in
// roofs of Q meet in one shared flat wall (study 2026-12-10-twice-truncated-dodecahedron). Cell units (cube ±1). Checked in
// tests/unit/roof-pq.test.mjs.
import { roofsAt } from './euclid-roofs.js';
const PHI = (1 + Math.sqrt(5)) / 2;
export const PQ_H = 1 / PHI;
export const PQ_SHOWS = ['P', 'Q', 'pair', 'block'];
const OUT_AXES = { P: [1, 2], Q: [0] };
// 90° about the axis k through the face centre: (x_i, x_j) -> (−x_j, x_i)
const turn90 = (p, k) => { const i = (k + 1) % 3, j = (k + 2) % 3, q = [...p]; q[i] = -p[j]; q[j] = p[i]; return q; };
const fold = (p, k, s) => { const q = [...p]; q[k] = 2 * s - p[k]; return q; };
/** The faces of piece 'P' or 'Q': [{ polygon, part: 'out' | 'in', axis, sign }]. */
export function pieceFaces(kind, { turn = true } = {}) {
  const faces = [];
  for (const r of roofsAt(PQ_H)) {
    const out = OUT_AXES[kind].includes(r.axis), turned = turn && r.axis === 0;
    for (const f of r.faces) {
      let polygon = f.map((p) => (turned ? turn90(p, r.axis) : p));
      if (!out) polygon = polygon.map((p) => fold(p, r.axis, r.sign)).reverse();
      faces.push({ polygon, part: out ? 'out' : 'in', axis: r.axis, sign: r.sign });
    }
  }
  return faces;
}
/** The pieces to draw: [{ kind, cell, offset }]; `apart` 0..1 pulls the cells apart (0 = together). */
export function pqLayout(show, apart = 0) {
  const g = 2 * (1 + 0.6 * apart);
  const cells = show === 'P' ? [[0, 0, 0]] : show === 'Q' ? [[1, 0, 0]] : show === 'pair' ? [[0, 0, 0], [1, 0, 0]]
    : [0, 1].flatMap((x) => [0, 1].flatMap((y) => [0, 1].map((z) => [x, y, z])));
  const centre = show === 'P' || show === 'Q' ? [show === 'Q' ? 1 : 0, 0, 0] : show === 'pair' ? [0.5, 0, 0] : [0.5, 0.5, 0.5];
  return cells.map((cell) => ({ kind: (cell[0] + cell[1] + cell[2]) % 2 === 0 ? 'P' : 'Q', cell, offset: cell.map((c, i) => (c - centre[i]) * g) }));
}
