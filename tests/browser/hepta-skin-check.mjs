// DICTO 2026-12-02 ("one skin at a time ... never offer more than one shell out" -> "Body, then #126 shells"; "so one can click
// away safely on one ghost until shell is complete"; "option to make star skin or pit filling or both alternately", star skin =
// "Flips of the last skin"; "never more than two types of ghost and then only after first skin complete").
// Checks of heptaSkin / heptaNextSkinPiece (src/app/hepta-rules.js), building by ghosts only, for each of D I C T O:
// body, then a star skin, a pit skin and a star skin (choices taken in turn, as "both alternately"):
// (a) one ghost while a skin is unfinished; two (one star, one pit) only when a skin is complete, never before the body is;
// (b) every skin is completed by clicking ghosts (never stuck);
// (c) skin 0 = the body recipe exactly; the first pit skin after the body has 4 x body pieces when chosen first (3 x body growth
//     copies, #126, and the body flipped into its windows; DICTO: "the window pieces in between pits");
// (e) touching a side: every piece offered there belongs to the skin on offer and touches that side; some side offers one;
// (d) no two built pieces overlap. NEGATIVE: the overlap test does catch a piece placed on top of another.
import { POLYHEDRA } from '../../src/krp-core/src/polyhedra/index.js';
import { HEPTA_KITS } from '../../src/app/hepta-moves.js';
import { heptaSkin, heptaNextSkinPiece, heptaSkinPieceAt } from '../../src/app/hepta-rules.js';
import { placeVertices, solidsOverlap, placedSolid } from '../../src/krp-core/src/assembly/overlap.js';
const key = (s, t) => placeVertices(POLYHEDRA[s].vertices, t.position, t.quaternion).map((v) => v.map((x) => (Math.round(x * 1e5) / 1e5 + 0).toFixed(5)).join(',')).sort().join(';');
const ghosts = (nodes, plan) => { const sk = heptaSkin(nodes, POLYHEDRA, plan);
  return sk.choose ? ['star', 'pits'].map((k) => ({ k, g: heptaNextSkinPiece(nodes, POLYHEDRA, [...plan, k]) })).filter((x) => x.g) : [{ k: null, g: heptaNextSkinPiece(nodes, POLYHEDRA, plan) }].filter((x) => x.g); };
function build(K, choices, maxSkins) {
  const shape = `DICTO_HEPTA_${K}`, body = HEPTA_KITS[`hepta.${K}_body`].entries;
  const nodes = [{ id: 'n0', shape, transform: { position: body[0].position, quaternion: body[0].quaternion } }], plan = [];
  let tooMany = 0, twoEarly = 0, stuck = false, sizes = [], bodyKeys = null;
  for (let steps = 0; steps < 3000; steps++) {
    const sk = heptaSkin(nodes, POLYHEDRA, plan), G = ghosts(nodes, plan);
    if (G.length > 2) tooMany++;
    if (G.length === 2 && !sk.choose) twoEarly++;
    if (sk.choose) {
      if (!bodyKeys) bodyKeys = new Set(nodes.map((n) => key(shape, n.transform)));
      sizes.push(nodes.length);
      if (plan.length >= maxSkins) break;
      const want = choices[plan.length], pick = G.find((x) => x.k === want);
      if (!pick) { stuck = true; break; }
      plan.push(want); nodes.push({ id: `n${nodes.length}`, shape, transform: { position: pick.g.position, quaternion: pick.g.quaternion } });
      continue;
    }
    if (!G.length) { stuck = true; break; }
    nodes.push({ id: `n${nodes.length}`, shape, transform: { position: G[0].g.position, quaternion: G[0].g.quaternion } });
  }
  let overlaps = 0; const S = nodes.map((n) => placedSolid(POLYHEDRA[shape], n.transform.position, n.transform.quaternion));
  for (let i = 0; i < S.length; i++) for (let j = i + 1; j < S.length; j++) if (Math.hypot(...nodes[i].transform.position.map((x, k) => x - nodes[j].transform.position[k])) < 4 && solidsOverlap(S[i], S[j])) overlaps++;
  const bodyEq = bodyKeys && bodyKeys.size === body.length && body.every((e) => bodyKeys.has(key(shape, e)));
  return { nodes, sizes, tooMany, twoEarly, stuck, overlaps, bodyEq, body: body.length, plan };
}
let ok = true;
for (const K of ['D', 'I', 'C', 'T', 'O']) {
  const r = build(K, ['star', 'pits', 'star'], 3);
  const good = !r.tooMany && !r.twoEarly && !r.stuck && !r.overlaps && r.bodyEq && r.sizes.length === 4;
  ok &&= good;
  const p = build(K, ['pits'], 1), pits3 = p.sizes[1] - p.sizes[0] === 4 * p.body && !p.stuck && !p.overlaps;
  ok &&= pits3;
  console.log(`${K}: skins ${r.plan.join(', ')}: totals after each skin ${r.sizes.join(' -> ')}; >2 ghosts ${r.tooMany}; two ghosts before a skin was complete ${r.twoEarly}; stuck ${r.stuck}; overlaps ${r.overlaps}; body = recipe ${r.bodyEq}; pit skin after the body (with windows) = 4 x body ${pits3} ${good && pits3 ? 'ok' : 'FAIL'}`);
}
{ // (e) touching a side, in the middle of a pit skin (C)
  const shape = 'DICTO_HEPTA_C', b = HEPTA_KITS['hepta.C_body'].entries;
  const nodes = b.map((e, i) => ({ id: `n${i}`, shape, transform: { position: e.position, quaternion: e.quaternion } }));
  const plan = ['pits']; for (let i = 0; i < 10; i++) { const g = heptaNextSkinPiece(nodes, POLYHEDRA, plan); nodes.push({ id: `x${i}`, shape, transform: { position: g.position, quaternion: g.quaternion } }); }
  const sk = heptaSkin(nodes, POLYHEDRA, plan), missing = new Set(sk.missing.map((t) => key(shape, t)));
  let offered = 0, wrong = 0;
  for (let k = 0; k < nodes.length; k++) for (let f = 0; f < 7; f++) { const s = heptaSkinPieceAt(nodes, POLYHEDRA, plan, k, f); if (s) { offered++; if (!missing.has(key(shape, s))) wrong++; } }
  const good = offered > 0 && !wrong; ok &&= good;
  console.log(`(e) touching sides mid pit skin: ${offered} sides offer a piece, ${wrong} offers outside the skin ${good ? 'ok' : 'FAIL'}`);
}
{ // NEGATIVE: the overlap test is not vacuous
  const s = 'DICTO_HEPTA_C', b = HEPTA_KITS['hepta.C_body'].entries[0], A = placedSolid(POLYHEDRA[s], b.position, b.quaternion), B = placedSolid(POLYHEDRA[s], b.position.map((x) => x + 0.1), b.quaternion);
  const neg = solidsOverlap(A, B); ok &&= neg; console.log(`NEGATIVE: a piece moved by 0.1 overlaps its original: ${neg}`);
}
console.log(ok ? 'FINAL ok' : 'FINAL FAIL');
