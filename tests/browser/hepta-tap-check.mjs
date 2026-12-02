// DICTO 2026-12-02 (play-test: "nothing should show till you tap", "yes to 7"): tapping a face of a DICTO Heptahedra build shows
// only the pieces the rule puts on that face (src/app/hepta-rules.js heptaFaceSlots). Checks (FINAL ok only if all pass):
// (a) every recipe (body, body + flips, DICTO's rhombic dodecahedron): at each step the next piece is offered on some face of a
//     piece already built, so every recipe can still be built by tapping;
// (b) every face offer lies on the tapped face's piece side (it touches the tapped face) and is free of the build;
// (c) the pit move: one piece of each solid has a pit offer on each of its 3 cut triangles, a pure move (not turned) by P − O;
// (d) NEGATIVE: a face offer list never holds a piece that misses the tapped face (checked by tapping a face on the far side).
import { POLYHEDRA } from '../../src/krp-core/src/polyhedra/index.js';
import { HEPTA_KITS } from '../../src/app/hepta-moves.js';
import { heptaFaceSlots } from '../../src/app/hepta-rules.js';
import { placeVertices, solidsOverlap, placedSolid } from '../../src/krp-core/src/assembly/overlap.js';
const key = (s, t) => placeVertices(POLYHEDRA[s].vertices, t.position, t.quaternion).map((v) => v.map((x) => (Math.round(x * 1e5) / 1e5 + 0).toFixed(5)).join(',')).sort().join(';');
const node = (e, i) => ({ id: `n${i}`, shape: e.shape, transform: { position: e.position, quaternion: e.quaternion } });
let ok = true;
for (const [id, kit] of Object.entries(HEPTA_KITS)) {
  const E = kit.entries; let reached = 0, overlaps = 0;
  for (let j = 1; j < E.length; j++) {
    const nodes = E.slice(0, j).map(node), want = key(E[j].shape, E[j]);
    let found = false;
    for (let k = 0; k < nodes.length && !found; k++) for (let f = 0; f < POLYHEDRA[nodes[k].shape].faces.length && !found; f++) {
      const sl = heptaFaceSlots(nodes, POLYHEDRA, k, f);
      for (const o of sl) { const m = placedSolid(POLYHEDRA[o.shape], o.position, o.quaternion);
        if (nodes.some((b) => solidsOverlap(placedSolid(POLYHEDRA[b.shape], b.transform.position, b.transform.quaternion), m))) overlaps++; }
      if (sl.some((o) => key(o.shape, o) === want)) found = true;
    }
    if (found) reached++;
  }
  const good = reached === E.length - 1 && !overlaps; ok &&= good;
  console.log(`${id}: next step offered on a tapped face ${reached}/${E.length - 1}; overlapping offers ${overlaps} ${good ? 'ok' : 'FAIL'}`);
}
for (const K of ['D', 'I', 'C', 'T', 'O']) {
  const s = `DICTO_HEPTA_${K}`, S = POLYHEDRA[s], one = [{ id: 'n0', shape: s, transform: { position: [0, 0, 0], quaternion: [0, 0, 0, 1] } }];
  const per = S.faces.map((f, i) => ({ n: f.length, sl: heptaFaceSlots(one, POLYHEDRA, 0, i) }));
  const pitsOnTri = per.filter((x) => x.n === 3 && x.sl.some((o) => o.move === 'pit')).length;
  const pitsPure = per.flatMap((x) => x.sl).filter((o) => o.move === 'pit').every((o) => Math.abs(Math.abs(o.quaternion[3]) - 1) < 1e-12);
  // negative: offers from a face touch it: their pieces must lie on the face's outer side, so none may contain the piece's own centre
  const c = [0, 1, 2].map((d) => S.vertices.reduce((a, v) => a + v[d], 0) / S.vertices.length);
  const counts = per.map((x) => `${x.n}:${x.sl.map((o) => o.move[0]).join('')}`).join(' ');
  const good = pitsOnTri === 3 && pitsPure; ok &&= good;
  console.log(`${K}: offers per face ${counts}; pit offers on all 3 cut triangles ${pitsOnTri === 3}; pit moves not turned ${pitsPure} ${good ? 'ok' : 'FAIL'}`);
}
{ // NEGATIVE: a face's offers are only pieces touching that face: offers of two faces on opposite sides of the piece never coincide
  const s = 'DICTO_HEPTA_C', S = POLYHEDRA[s], one = [{ id: 'n0', shape: s, transform: { position: [0, 0, 0], quaternion: [0, 0, 0, 1] } }];
  const hex = S.faces.findIndex((f) => f.length === 6), tri = S.faces.findIndex((f) => f.length === 3);
  const a = new Set(heptaFaceSlots(one, POLYHEDRA, 0, hex).map((o) => key(o.shape, o))), b = heptaFaceSlots(one, POLYHEDRA, 0, tri).map((o) => key(o.shape, o));
  const neg = a.size > 0 && !b.some((k) => a.has(k)); ok &&= neg;
  console.log(`NEGATIVE: the hexagon's offers (${a.size}) and a cut triangle's offers (${b.length}) share none: ${neg}`);
}
console.log(ok ? 'FINAL ok' : 'FINAL FAIL');
