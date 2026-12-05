// Writes page/data.json for the Penta-die film: the six building shapes (corners, faces wound outward, true-contact face colours, as the
// app's study branch) and the body (360) with its flips (360), in the recipe order, each body piece with its three shell vectors
// a_j = (2/3) X_j (X_j its tetrahedron's cut corners, die centre at 0). Shell n = every piece moved by a_i + ... (n of them, a multiset);
// the flip of a moved piece is its flip moved the same way. Check: the recipe's shell 1 (1080) is exactly the body moved by one a_j.
// Run: node scripts/dump_data.mjs <app worktree>   (read-only use of its krp-core modules)
import { writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
const root = process.argv[2];
const M = async (p) => import(pathToFileURL(`${root}/src/krp-core/src/polyhedra/${p}`).href);
const { pentaDieRecipes, pentaDieAssembly } = await M('penta-die-contacts.js');
const { PENTA_HEPTA_ADDITIONS, pentaHeptaId } = await M('penta-die-hepta.js');
const KINDS = ['R', 'S', 'A', 'B', 'A_TWIN', 'B_TWIN'];
const shapes = Object.fromEntries(KINDS.map((k) => { const s = PENTA_HEPTA_ADDITIONS[pentaHeptaId(k)]; return [k, { vertices: s.vertices, faces: s.faces, colours: s.faceColours }]; }));
const { body, shell1, flips } = pentaDieRecipes();
const { pieces } = pentaDieAssembly(), D = PENTA_HEPTA_ADDITIONS[pentaHeptaId('DIE')], V = D.vertices;
const mean = (P) => P.reduce((s, p) => s.map((x, i) => x + p[i] / P.length), [0, 0, 0]);
const cornersOf = [];
D.faces.forEach((f) => { const F = mean(f.map((i) => V[i])); f.forEach((ia, m) => cornersOf.push([F, V[ia], V[f[(m + 1) % f.length]]])); });
const kindOf = (id) => id.replace('PENTA_DIE_HEPTA_', '');
const B = body.map((e) => {
  const i = pieces.findIndex((p) => p.vertices === e.exact); if (i < 0) throw new Error('body piece not found');
  return { k: kindOf(e.shape), p: e.position, q: e.quaternion, a: cornersOf[i].map((X) => X.map((x) => +((2 / 3) * x).toFixed(12))) };
});
const Fl = flips.map((e) => ({ k: kindOf(e.shape), p: e.position, q: e.quaternion }));
// control: shell 1 from the vectors equals the recipe's shell 1 (as a set of kind + position + quaternion)
const key = (k, p, q) => `${k}|${p.map((x) => x.toFixed(6)).join(',')}|${q.map((x) => x.toFixed(6)).join(',')}`;
const mine = new Set(B.flatMap((b) => b.a.map((a) => key(b.k, b.p.map((x, i) => x + a[i]), b.q))));
const theirs = new Set(shell1.map((e) => key(kindOf(e.shape), e.position, e.quaternion)));
if (mine.size !== 1080 || theirs.size !== 1080 || [...theirs].some((s) => !mine.has(s))) throw new Error('shell 1 check failed');
writeFileSync(new URL('../page/data.json', import.meta.url), JSON.stringify({ shapes, body: B, flips: Fl }));
console.log(`shapes ${KINDS.length}, body ${B.length}, flips ${Fl.length}; shell 1 from the vectors = recipe shell 1 (1080): ok`);
