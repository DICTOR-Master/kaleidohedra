// DICTO's axis rule in Polyhedraverse (DICTO 2026-12-02, studies/2026-12-02-hepta-axis-rule): "all pieces' axes cross the same
// centre point of the structure through the centre of the hexagons in their longest axes, and only two translations should take
// place along this axis as an alternative 180 degree flip". For a build of DICTO Heptahedra only, what Best fits offers is the
// rule's moves (hepta-moves.js, exact): turn about the centre, flip hexagon to hexagon, slide one axis length; and, named apart,
// the mirror across the hexagon, which is how the 8 groups of DICTO's rhombic dodecahedron meet (outside the one-centre rule).
// A piece's axis: its kept corner (the corner on no triangle or hexagon) to its hexagon centre.
import { HEPTA_MOVES } from './hepta-moves.js';
import { solidsOverlap, placedSolid, placeVertices } from '../krp-core/src/assembly/overlap.js';

const qmul = ([ax, ay, az, aw], [bx, by, bz, bw]) => [aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx, aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz];
const rotate = (q, v) => placeVertices([v], [0, 0, 0], q)[0];
const sub = (a, b) => a.map((x, k) => x - b[k]);
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = (a) => Math.hypot(...a);

export const isHeptaShape = (id) => !!HEPTA_MOVES[id];
export const isHeptaBuild = (nodes) => nodes.length > 0 && nodes.every((n) => isHeptaShape(n.shape));

const axes = new Map();
function localAxis(spec) { // [kept corner, hexagon centre] in the piece's own frame
  if (!axes.has(spec)) {
    const V = spec.vertices, hex = spec.faces.find((f) => f.length === 6);
    const kept = V.findIndex((_, i) => spec.faces.every((f) => !f.includes(i) || f.length === 5));
    axes.set(spec, [V[kept], [0, 1, 2].map((k) => hex.reduce((s, i) => s + V[i][k], 0) / 6)]);
  }
  return axes.get(spec);
}
const axisOf = (spec, t) => localAxis(spec).map((p) => rotate(t.quaternion, p).map((x, k) => x + t.position[k]));
const onLine = ([a, b], c, tol) => norm(cross(sub(b, a), sub(c, a))) / norm(sub(b, a)) < tol;
const keyOf = (spec, t) => placeVertices(spec.vertices, t.position, t.quaternion).map((v) => v.map((x) => (Math.round(x * 1e5) / 1e5 + 0).toFixed(5)).join(',')).sort().join(';');
const apply = (t, m) => ({ position: rotate(t.quaternion, m.position).map((x, k) => x + t.position[k]), quaternion: qmul(t.quaternion, m.quaternion) });

/** The build's centres: the first piece's kept corner, then the kept corner of any piece whose axis misses every centre so far
 *  (a piece set by a mirror starts a new group, as in DICTO's rhombic dodecahedron). */
export function heptaCentres(nodes, specs) {
  const C = [];
  for (const n of nodes) {
    const spec = specs[n.shape], ax = axisOf(spec, n.transform), tol = 1e-4 * norm(sub(ax[1], ax[0]));
    if (!C.some((c) => onLine(ax, c, tol))) C.push(ax[0]);
  }
  return C;
}

/** Rule placements next to the build, the pieces placed last first: [{ shape, position, quaternion, move, closes: 0, from: [] }]. */
export function heptaRuleSlots(nodes, specs, { count = 6 } = {}) {
  if (!isHeptaBuild(nodes)) return [];
  const built = nodes.map((n) => {
    const spec = specs[n.shape];
    return { n, spec, solid: placedSolid(spec, n.transform.position, n.transform.quaternion), r: Math.max(...spec.vertices.map((v) => norm(v))) };
  });
  const seen = new Set(built.map((b) => keyOf(b.spec, b.n.transform)));
  const centres = heptaCentres(nodes, specs);
  const out = [];
  let mirrors = 0;
  const rule = () => out.length - mirrors; // up to `count` rule moves, plus one mirror
  for (let i = built.length - 1; i >= 0 && (rule() < count || !mirrors); i--) {
    const { n, spec } = built[i];
    for (const m of HEPTA_MOVES[n.shape]) {
      if (m.move === 'mirror' ? mirrors : rule() >= count) continue; // one mirror offer: from the piece placed last whose mirror is free
      const t = apply(n.transform, m), k = keyOf(spec, t);
      if (seen.has(k)) continue;
      if (m.move !== 'mirror') {
        const ax = axisOf(spec, t), tol = 1e-4 * norm(sub(ax[1], ax[0]));
        if (!centres.some((c) => onLine(ax, c, tol))) continue; // off the rule: its axis misses the centre
      }
      const mine = placedSolid(spec, t.position, t.quaternion), r = built[i].r;
      if (built.some((b) => norm(sub(b.n.transform.position, t.position)) < b.r + r + 1e-6 && solidsOverlap(b.solid, mine))) continue;
      seen.add(k);
      if (m.move === 'mirror') mirrors++;
      out.push({ shape: n.shape, position: t.position, quaternion: t.quaternion, move: m.move, closes: 0, from: [] });
    }
  }
  // the rule's moves first, the mirror last
  return [...out.filter((s) => s.move !== 'mirror'), ...out.filter((s) => s.move === 'mirror')];
}

/** An ordered kit (a recipe): only its next step, lined up with the build by `frame` (kitFrame). */
export function orderedKitSlot(nodes, specs, kit, frame) {
  if (!frame) return [];
  const mid = (spec, p, q) => { const V = placeVertices(spec.vertices, p, q); return [0, 1, 2].map((k) => V.reduce((s, v) => s + v[k], 0) / V.length); };
  const builtMids = nodes.filter((n) => specs[n.shape]).map((n) => [n.shape, mid(specs[n.shape], n.transform.position, n.transform.quaternion)]);
  for (const e of kit.entries) {
    const position = rotate(frame.q, e.position).map((x, k) => x + frame.p[k]), quaternion = qmul(frame.q, e.quaternion);
    const c = mid(specs[e.shape], position, quaternion);
    if (builtMids.some(([s, m]) => s === e.shape && norm(sub(m, c)) < 1e-4)) continue;
    return [{ shape: e.shape, position, quaternion, move: e.move, from: [] }];
  }
  return [];
}
