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

// The pit move (DICTO 2026-12-02, "will I be able to place in the pits" -> "yes to 7"; studies/2026-11-30-heptahedron-spacefiller
// FIVE IN EACH PIT): the pit at a cut corner X is filled by a copy moved by (2/3)(X − O), not turned. The corner of the cut triangle
// on the edge O–X is P = (2X + O)/3, so the move is P − O: the kept corner goes to P. Outside the one-centre rule, like the mirror.
const pits = new Map();
function pitMoves(spec) {
  if (!pits.has(spec)) {
    const V = spec.vertices, kept = V.findIndex((_, i) => spec.faces.every((f) => !f.includes(i) || f.length === 5));
    const nextTo = (f, i) => { const k = f.indexOf(i); return k < 0 ? [] : [f[(k + 1) % f.length], f[(k - 1 + f.length) % f.length]]; };
    const nb = new Set(spec.faces.flatMap((f) => nextTo(f, kept)));
    pits.set(spec, spec.faces.filter((f) => f.length === 3).map((f) => f.find((i) => nb.has(i)))
      .map((i) => ({ move: 'pit', position: sub(V[i], V[kept]), quaternion: [0, 0, 0, 1] })));
  }
  return pits.get(spec);
}
// a point is in a placed convex piece (with a small margin inwards)
function inPiece(spec, P, x) {
  const c = [0, 1, 2].map((k) => P.reduce((s, v) => s + v[k], 0) / P.length);
  return spec.faces.every((f) => {
    const n = cross(sub(P[f[1]], P[f[0]]), sub(P[f[2]], P[f[0]])), side = dot(n, sub(c, P[f[0]])) > 0 ? 1 : -1;
    return side * dot(n, sub(x, P[f[0]])) > 1e-9 * norm(n);
  });
}
/** DICTO 2026-12-02 ("nothing should show till you tap"): the pieces the rule puts on face `face` of build piece `k`, the rule's moves
 *  first, then the mirror and the pit move; each free of the build. [{ shape, position, quaternion, move, from: [] }]. */
export function heptaFaceSlots(nodes, specs, k, face) {
  const n = nodes[k], spec = specs[n.shape]; if (!spec || !isHeptaShape(n.shape)) return [];
  const P0 = placeVertices(spec.vertices, n.transform.position, n.transform.quaternion), f = spec.faces[face];
  const fc = [0, 1, 2].map((d) => f.reduce((s, i) => s + P0[i][d], 0) / f.length);
  const c0 = [0, 1, 2].map((d) => P0.reduce((s, v) => s + v[d], 0) / P0.length);
  let nrm = cross(sub(P0[f[1]], P0[f[0]]), sub(P0[f[2]], P0[f[0]])); if (dot(nrm, sub(fc, c0)) < 0) nrm = nrm.map((x) => -x);
  const edge = norm(sub(P0[f[1]], P0[f[0]])), out = nrm.map((x) => (x / norm(nrm)) * edge * 1e-3);
  // sample points just outside the face: its middle and halfway to each corner (a partial contact still catches one)
  const samples = [fc, ...f.map((i) => fc.map((x, d) => (x + P0[i][d]) / 2))].map((p) => p.map((x, d) => x + out[d]));
  const built = nodes.map((b) => { const s = specs[b.shape]; return { b, s, solid: placedSolid(s, b.transform.position, b.transform.quaternion), r: Math.max(...s.vertices.map((v) => norm(v))) }; });
  const seen = new Set(built.map(({ b, s }) => keyOf(s, b.transform)));
  const centres = heptaCentres(nodes, specs), r = Math.max(...spec.vertices.map((v) => norm(v)));
  const res = [];
  for (const m of [...HEPTA_MOVES[n.shape], ...pitMoves(spec)]) {
    const t = apply(n.transform, m), kk = keyOf(spec, t);
    if (seen.has(kk)) continue;
    const P = placeVertices(spec.vertices, t.position, t.quaternion);
    if (!samples.some((x) => inPiece(spec, P, x))) continue; // not on the tapped face
    if (m.move !== 'mirror' && m.move !== 'pit') {
      const ax = axisOf(spec, t), tol = 1e-4 * norm(sub(ax[1], ax[0]));
      if (!centres.some((c) => onLine(ax, c, tol))) continue; // off the rule: its axis misses the centre
    }
    const mine = placedSolid(spec, t.position, t.quaternion);
    if (built.some((x) => norm(sub(x.b.transform.position, t.position)) < x.r + r + 1e-6 && solidsOverlap(x.solid, mine))) continue;
    seen.add(kk);
    res.push({ shape: n.shape, position: t.position, quaternion: t.quaternion, move: m.move, closes: 0, from: [] });
  }
  const rank = { turn: 0, flip: 0, slide: 0, mirror: 1, pit: 2 };
  return res.sort((a, b) => rank[a.move] - rank[b.move]);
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
