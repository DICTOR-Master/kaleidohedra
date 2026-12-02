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
// ---- Skins (DICTO 2026-12-02 play-test: "I only want to build the structure one skin at a time ... never offer more than one shell
// out" -> "Body, then #126 shells"). Skin 0 = the body: the pieces round the first piece's centre corner (the closure of the first
// piece under the turns about that corner). Skin d = every body piece moved by d growth steps, a sum n1 a1 + n2 a2 + n3 a3 with
// n1 + n2 + n3 = d of its own steps ai = (2/3)(Xi - O) (#126, Theorem 7: (d + 1)(d + 2)/2 copies of the body, no overlaps).
// The skin on offer is the first one not yet complete; nothing farther out is ever offered.
const nearTurns = new Map();
function nearTurnMoves(shape, spec) { // turns that keep the centre corner where it is
  if (!nearTurns.has(shape)) {
    const [O] = localAxis(spec);
    nearTurns.set(shape, HEPTA_MOVES[shape].filter((m) => m.move === 'turn' && norm(sub(rotate(m.quaternion, O).map((x, k) => x + m.position[k]), O)) < 1e-6));
  }
  return nearTurns.get(shape);
}
let skinCache = { key: '', body: null };
function bodyOf(nodes, specs) {
  const n0 = nodes[0], spec = specs[n0.shape], key = JSON.stringify([n0.shape, n0.transform]);
  if (skinCache.key !== key) {
    const seen = new Map([[keyOf(spec, n0.transform), n0.transform]]), queue = [n0.transform];
    while (queue.length && seen.size < 500) {
      const t = queue.shift();
      for (const m of nearTurnMoves(n0.shape, spec)) { const u = apply(t, m), k = keyOf(spec, u); if (!seen.has(k)) { seen.set(k, u); queue.push(u); } }
    }
    skinCache = { key, body: [...seen.values()] };
  }
  return skinCache.body;
}
// DICTO 2026-12-02 ("Then option to make star skin or pit filling or both alternately"; star skin = "Flips of the last skin"):
// after a complete skin the next is chosen: 'pits' = every piece built so far moved one growth step, new pieces only (#126: the
// pits filled, shell by shell); 'star' = every piece of the last skin flipped hexagon to hexagon. A skin keeps only new pieces that overlap no
// piece of an earlier skin nor one kept before them in the same skin, so every skin can be completed.
const skinList = { key: '', skins: [] };
function nextSkin(spec, shape, prev, earlier, kind) {
  const flip = HEPTA_MOVES[shape].find((m) => m.move === 'flip'), steps = pitMoves(spec).map((m) => m.position);
  const cand = [];
  for (const t of prev) {
    if (kind === 'star') cand.push(apply(t, flip));
    else { // pits with their windows (DICTO 2026-12-02: "fill it realistically, so the window pieces in between pits, not after all
      // pits are finished"): the growth step of every piece, and every piece flipped, which fills the second half of its
      // parallelepiped (#126: the windows are the missing second halves; the hexagon's centre is the parallelepiped's centre)
      for (const v of steps) cand.push({ position: t.position.map((x, k) => x + rotate(t.quaternion, v)[k]), quaternion: t.quaternion });
      cand.push(apply(t, flip));
    }
  }
  const r = Math.max(...spec.vertices.map((v) => norm(v)));
  const seen = new Set(earlier.map((t) => keyOf(spec, t))), kept = [];
  const solids = earlier.map((t) => ({ t, s: placedSolid(spec, t.position, t.quaternion) }));
  for (const t of cand) {
    const k = keyOf(spec, t); if (seen.has(k)) continue;
    const mine = placedSolid(spec, t.position, t.quaternion);
    if (solids.some((x) => norm(sub(x.t.position, t.position)) < 2 * r + 1e-6 && solidsOverlap(x.s, mine))) continue;
    seen.add(k); kept.push(t); solids.push({ t, s: mine });
  }
  return kept;
}
function skinsUpTo(nodes, specs, plan, d) {
  const n0 = nodes[0], spec = specs[n0.shape], key = JSON.stringify([n0.shape, n0.transform]);
  if (skinList.key !== key) { skinList.key = key; skinList.skins = [{ kind: 'body', pieces: bodyOf(nodes, specs) }]; }
  const S = skinList.skins;
  // keep only the skins the plan still names (a new build, an undone choice, or a different choice drops the rest)
  let keep = 1; while (keep < S.length && keep - 1 < plan.length && S[keep].kind === plan[keep - 1]) keep++;
  S.length = keep;
  while (S.length <= d && plan[S.length - 1]) {
    const kind = plan[S.length - 1];
    // star: the last skin's pieces flipped; pits: the whole build so far moved one growth step (#126; after a star skin the growth of
    // its own pieces alone points back into the build)
    const all = S.flatMap((s) => s.pieces);
    S.push({ kind, pieces: nextSkin(spec, n0.shape, kind === 'star' ? S.at(-1).pieces : all, all, kind) });
  }
  return S;
}
/** The skin on offer: { d, kind, total, built, missing } (the first skin with a missing piece), or { d, choose: true } when skin
 *  d - 1 is complete and the kind of skin d is not chosen yet. `plan`: the chosen kinds of skins 1, 2, ... ('star' | 'pits'). */
export function heptaSkin(nodes, specs, plan = []) {
  if (!isHeptaBuild(nodes)) return null;
  const shape = nodes[0].shape, spec = specs[shape];
  const have = new Set(nodes.filter((n) => n.shape === shape).map((n) => keyOf(spec, n.transform)));
  for (let d = 0; d < 40; d++) {
    const S = skinsUpTo(nodes, specs, plan, d);
    if (d >= S.length) return { d, choose: true };
    const P = S[d].pieces, missing = P.filter((t) => !have.has(keyOf(spec, t)));
    if (missing.length) return { d, kind: S[d].kind, total: P.length, built: P.length - missing.length, missing };
  }
  return null;
}
// a point is inside a placed convex piece (with a small margin)
function inPiece(spec, P, x) {
  const c = [0, 1, 2].map((d) => P.reduce((s, v) => s + v[d], 0) / P.length);
  return spec.faces.every((f) => {
    const n = cross(sub(P[f[1]], P[f[0]]), sub(P[f[2]], P[f[0]])), side = dot(n, sub(c, P[f[0]])) > 0 ? 1 : -1;
    return side * dot(n, sub(x, P[f[0]])) > 1e-9 * norm(n);
  });
}
/** The piece of the skin on offer that goes on face `face` of build piece `k` (it touches that face; free of the build), or null
 *  (DICTO 2026-12-02: a touched side lights up and the ghost moves there when a piece of the skin goes on it). */
export function heptaSkinPieceAt(nodes, specs, plan, k, face) {
  const sk = heptaSkin(nodes, specs, plan); if (!sk || sk.choose) return null;
  const n = nodes[k], spec = specs[n.shape]; if (!spec || n.shape !== nodes[0].shape) return null;
  const P0 = placeVertices(spec.vertices, n.transform.position, n.transform.quaternion), f = spec.faces[face];
  const fc = [0, 1, 2].map((d) => f.reduce((s, i) => s + P0[i][d], 0) / f.length);
  const c0 = [0, 1, 2].map((d) => P0.reduce((s, v) => s + v[d], 0) / P0.length);
  let nrm = cross(sub(P0[f[1]], P0[f[0]]), sub(P0[f[2]], P0[f[0]])); if (dot(nrm, sub(fc, c0)) < 0) nrm = nrm.map((x) => -x);
  const edge = norm(sub(P0[f[1]], P0[f[0]])), out = nrm.map((x) => (x / norm(nrm)) * edge * 1e-3);
  const samples = [fc, ...f.map((i) => fc.map((x, d) => (x + P0[i][d]) / 2))].map((p) => p.map((x, d) => x + out[d]));
  const r = Math.max(...spec.vertices.map((v) => norm(v)));
  const built = nodes.map((b) => { const s = specs[b.shape]; return { b, solid: placedSolid(s, b.transform.position, b.transform.quaternion), r: Math.max(...s.vertices.map((v) => norm(v))) }; });
  for (const t of sk.missing) {
    const P = placeVertices(spec.vertices, t.position, t.quaternion);
    if (!samples.some((x) => inPiece(spec, P, x))) continue;
    const mine = placedSolid(spec, t.position, t.quaternion);
    if (built.some((x) => norm(sub(x.b.transform.position, t.position)) < x.r + r + 1e-6 && solidsOverlap(x.solid, mine))) continue;
    return { shape: n.shape, position: t.position, quaternion: t.quaternion, move: 'skin', skin: sk.d, kind: sk.kind, closes: 0, from: [] };
  }
  return null;
}
/** The next piece of the skin on offer, as one ghost: the missing piece nearest the build (then nearest the piece placed last),
 *  free of the build; { shape, position, quaternion, move: 'skin', skin, kind } or null. */
export function heptaNextSkinPiece(nodes, specs, plan = []) {
  const sk = heptaSkin(nodes, specs, plan); if (!sk || sk.choose) return null;
  const shape = nodes[0].shape, spec = specs[shape], r = Math.max(...spec.vertices.map((v) => norm(v)));
  const built = nodes.map((b) => { const s = specs[b.shape]; return { b, solid: placedSolid(s, b.transform.position, b.transform.quaternion), r: Math.max(...s.vertices.map((v) => norm(v))) }; });
  const last = nodes.at(-1).transform.position;
  const ranked = sk.missing.map((t) => ({ t, near: Math.min(...nodes.map((n) => norm(sub(n.transform.position, t.position)))), last: norm(sub(last, t.position)) }))
    .sort((a, b) => a.near - b.near || a.last - b.last);
  for (const { t } of ranked) {
    const mine = placedSolid(spec, t.position, t.quaternion);
    if (built.some((x) => norm(sub(x.b.transform.position, t.position)) < x.r + r + 1e-6 && solidsOverlap(x.solid, mine))) continue;
    return { shape, position: t.position, quaternion: t.quaternion, move: 'skin', skin: sk.d, kind: sk.kind, closes: 0, from: [] };
  }
  return null;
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
