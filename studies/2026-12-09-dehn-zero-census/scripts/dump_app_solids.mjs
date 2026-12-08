// DICTO · dictospheres.com — dump the app's regular-faced solids (Platonic, Archimedean, Johnson incl. the five deltahedra, prisms,
// antiprisms) as {id, name, vertices, faces} for the Dehn-zero census. Run from the app root: node <this> <out.json>. With Claude (Anthropic).
import fs from 'node:fs';
const root = process.cwd();
const { POLYHEDRA } = await import(root + '/src/krp-core/src/polyhedra/index.js');
const { familyIds } = await import(root + '/src/krp-core/src/polyhedra/families.js');
const out = {};
for (const fam of ['PLATONIC', 'ARCHIMEDEAN', 'JOHNSON', 'PRISMS', 'ANTIPRISMS', 'DELTAHEDRA']) {
  let ids = []; try { ids = familyIds(fam); } catch (e) { console.log('no family', fam); continue; }
  for (const id of ids) {
    const s = POLYHEDRA[id]; if (!s) continue;
    out[id] = { family: fam, name: s.name, vertices: s.vertices, faces: s.faces.map((f) => f.vertices ?? f), johnson: s.johnson ?? s.jNumber ?? null };
  }
  console.log(fam, ids.length);
}
fs.writeFileSync(process.argv[2], JSON.stringify(out));
