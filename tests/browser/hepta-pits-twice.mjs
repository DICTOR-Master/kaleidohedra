// DICTO 2 Dec (before testing the next piece): two pit skins in a row, and pits after a star skin, for D I C T O (logic, as
// hepta-skin-check): skins complete by clicking ghosts, never more than two ghosts, no overlaps; prints the totals.
import { POLYHEDRA } from '../../src/krp-core/src/polyhedra/index.js';
import { HEPTA_KITS } from '../../src/app/hepta-moves.js';
import { heptaSkin, heptaNextSkinPiece } from '../../src/app/hepta-rules.js';
import { solidsOverlap, placedSolid } from '../../src/krp-core/src/assembly/overlap.js';
const ghosts = (nodes, plan) => { const sk = heptaSkin(nodes, POLYHEDRA, plan);
  return sk.choose ? ['star', 'pits'].map((k) => ({ k, g: heptaNextSkinPiece(nodes, POLYHEDRA, [...plan, k]) })).filter((x) => x.g) : [{ k: null, g: heptaNextSkinPiece(nodes, POLYHEDRA, plan) }].filter((x) => x.g); };
let ok = true;
for (const K of ['D', 'I', 'C', 'T', 'O']) for (const choices of [['pits', 'pits'], ['star', 'pits', 'pits']]) {
  const shape = `DICTO_HEPTA_${K}`, body = HEPTA_KITS[`hepta.${K}_body`].entries;
  const nodes = [{ id: 'n0', shape, transform: { position: body[0].position, quaternion: body[0].quaternion } }], plan = [], sizes = [];
  let stuck = false, many = 0, t0 = Date.now();
  for (let i = 0; i < 4000; i++) {
    const sk = heptaSkin(nodes, POLYHEDRA, plan), G = ghosts(nodes, plan); if (G.length > 2) many++;
    if (sk.choose) { sizes.push(nodes.length); if (plan.length >= choices.length) break; const p = G.find((x) => x.k === choices[plan.length]); if (!p) { stuck = true; break; } plan.push(p.k); nodes.push({ id: `n${i}`, shape, transform: { position: p.g.position, quaternion: p.g.quaternion } }); continue; }
    if (!G.length) { stuck = true; break; }
    nodes.push({ id: `n${i}`, shape, transform: { position: G[0].g.position, quaternion: G[0].g.quaternion } });
  }
  let overlaps = 0; const S = nodes.map((n) => placedSolid(POLYHEDRA[shape], n.transform.position, n.transform.quaternion));
  for (let i = 0; i < S.length; i++) for (let j = i + 1; j < S.length; j++) if (Math.hypot(...nodes[i].transform.position.map((x, k) => x - nodes[j].transform.position[k])) < 4 && solidsOverlap(S[i], S[j])) overlaps++;
  const good = !stuck && !many && !overlaps && sizes.length === choices.length + 1; ok &&= good;
  console.log(`${K} ${choices.join(' > ')}: totals ${sizes.join(' -> ')}; stuck ${stuck}; >2 ghosts ${many}; overlaps ${overlaps}; ${((Date.now() - t0) / 1000).toFixed(0)} s ${good ? 'ok' : 'FAIL'}`);
}
console.log(ok ? 'FINAL ok' : 'FINAL FAIL');
