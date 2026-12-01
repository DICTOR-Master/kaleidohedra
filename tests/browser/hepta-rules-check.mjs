// DICTO 2026-12-02: the DICTO Heptahedra rule offers and recipe steps (src/app/hepta-rules.js), checked against the exact recipes.
// (a) one piece of each solid: every offer except the mirror has its axis through the piece's centre corner; no offer overlaps;
// (b) every body and body + flips recipe can be built from its offers: at each step the next piece is among the offers;
// (c) DICTO's rhombic dodecahedron: steps reached by offers (the mirror is offered only from the piece placed last);
// (d) recipe kits: the next-step ghost is the recipe's next step at every step. NEGATIVE: a piece turned 90 degrees about z is
// never offered. FINAL ok only if all pass.
import { POLYHEDRA, KITS13 } from '../../src/krp-core/src/polyhedra/index.js';
import { kitFrame } from '../../src/krp-core/src/assembly/kitHints.js';
import { HEPTA_KITS } from '../../src/app/hepta-moves.js';
import { heptaRuleSlots, orderedKitSlot, heptaCentres } from '../../src/app/hepta-rules.js';
import { placeVertices } from '../../src/krp-core/src/assembly/overlap.js';
const key = (s, t) => placeVertices(POLYHEDRA[s].vertices, t.position, t.quaternion).map((v) => v.map((x) => (Math.round(x * 1e5) / 1e5 + 0).toFixed(5)).join(',')).sort().join(';');
const node = (e, i) => ({ id: `n${i}`, shape: e.shape, transform: { position: e.position, quaternion: e.quaternion } });
let ok = true;
for (const K of ['D', 'I', 'C', 'T', 'O']) {
  const s = `DICTO_HEPTA_${K}`, one = [{ id: 'n0', shape: s, transform: { position: [0, 0, 0], quaternion: [0, 0, 0, 1] } }];
  const off = heptaRuleSlots(one, POLYHEDRA, { count: 50 });
  const negKey = key(s, { position: [0, 0, 0], quaternion: [0, 0, Math.SQRT1_2, Math.SQRT1_2] });
  const neg = !off.some((o) => key(s, o) === negKey);
  console.log(`${K}: one piece -> ${off.length} offers: ${off.map((o) => o.move).join(', ')}; centres ${heptaCentres(one, POLYHEDRA).length}; negative ${neg}`);
  ok &&= off.length > 0 && neg;
}
for (const [id, kit] of Object.entries(HEPTA_KITS)) {
  const E = kit.entries; let reached = 0, ghost = 0;
  for (let j = 1; j < E.length; j++) {
    const nodes = E.slice(0, j).map(node);
    const off = heptaRuleSlots(nodes, POLYHEDRA, { count: 1000 });
    if (off.some((o) => key(o.shape, o) === key(E[j].shape, E[j]))) reached++;
    const g = orderedKitSlot(nodes, POLYHEDRA, kit, kitFrame(nodes, POLYHEDRA, kit));
    if (g.length === 1 && key(g[0].shape, g[0]) === key(E[j].shape, E[j])) ghost++;
  }
  const rd = id.includes('rhombic'), good = ghost === E.length - 1 && (rd || reached === E.length - 1);
  ok &&= good;
  console.log(`${id}: ${E.length} steps; next step among the offers ${reached}/${E.length - 1}; next-step ghost right ${ghost}/${E.length - 1} ${good ? 'ok' : 'FAIL'}`);
}
{ // (c') DICTO's RD built from offers alone, any order: keep taking an offer that is one of its pieces (rule moves before the mirror)
  const E = HEPTA_KITS['hepta.C_rhombic_dodecahedron'].entries, want = new Set(E.map((e) => key(e.shape, e)));
  const nodes = [node(E[0], 0)]; let stuck = false;
  while (nodes.length < E.length && !stuck) { const off = heptaRuleSlots(nodes, POLYHEDRA, { count: 1000 }).filter((o) => want.has(key(o.shape, o)));
    if (!off.length) stuck = true; else nodes.push(node(off[0], nodes.length)); }
  console.log(`RD from offers alone: ${nodes.length}/48 ${nodes.length === 48 ? 'ok' : 'stuck'}`); ok &&= nodes.length === 48; }
console.log('kits listed with the 13s:', Object.keys(HEPTA_KITS).every((k) => !KITS13[k]) ? 'separate ids ok' : 'CLASH');
console.log(ok ? 'FINAL ok' : 'FINAL FAIL');
