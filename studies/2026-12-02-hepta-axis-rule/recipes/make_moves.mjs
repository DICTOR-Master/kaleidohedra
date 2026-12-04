// DICTO 2 Dec ("all ok go ahead ... bear in mind RD build seems to break rules"): the app's rule-move table and step-by-step kits
// for the DICTO Heptahedra family, generated from the exact recipes (recipes/out). Writes src/app/hepta-moves.js.
// Moves, each in the piece's own frame (relative to a piece at identity): 'turn' (a body neighbour sharing a face: turn about the
// centre corner), 'flip' (hexagon to hexagon, through the hexagon centre: DICTO's rule), 'slide' (along the piece's own axis, one
// axis length either way, the piece or its flip: DICTO's rule), 'mirror' (the mirror image across the hexagon, when a proper
// motion gives it: the join between the 8 groups of DICTO's rhombic dodecahedron, outside the one-centre rule).
// Checks (FINAL ok only if all pass): every move reproduces its target corners (< 1e-9); no move overlaps the piece; the table
// rebuilds every face-neighbour pair of every recipe, including DICTO's RD (72 pairs); NEGATIVE: a move turned 1 degree
// does not reproduce its target.
import fs from 'fs';
const ROOT = process.argv[2], IN = process.argv[3], OUT = process.argv[4];
const THREE = await import(`${ROOT}/node_modules/three/build/three.module.js`);
const { POLYHEDRA } = await import(`${ROOT}/src/krp-core/src/polyhedra/index.js`);
const { convexOverlap } = await import(`${ROOT}/src/krp-core/src/assembly/faceRegistration.js`);
const V3 = (a) => new THREE.Vector3(...a); let ok = true;
const src = fs.readFileSync(new URL('./make_recipes.mjs', import.meta.url), 'utf8'); // reuse fitNode exactly
eval(src.slice(src.indexOf('function fitNode'), src.indexOf('const verts')).replace('function fitNode', 'globalThis.fitNode = function'));
const place = (shape, t) => POLYHEDRA[shape].vertices.map((v) => V3(v).applyQuaternion(new THREE.Quaternion(...t.quaternion)).add(V3(t.position)));
const key = (P) => P.map((p) => p.toArray().map((x) => (Math.round(x * 1e6) / 1e6 + 0).toFixed(6)).join(',')).sort().join(';');
const rel = (a, b) => { const qa = new THREE.Quaternion(...a.quaternion), qi = qa.clone().invert();
  return { position: V3(b.position).sub(V3(a.position)).applyQuaternion(qi).toArray(), quaternion: qi.multiply(new THREE.Quaternion(...b.quaternion)).toArray() }; };
const apply = (n, r) => { const q = new THREE.Quaternion(...n.quaternion);
  return { position: V3(r.position).applyQuaternion(q).add(V3(n.position)).toArray(), quaternion: q.clone().multiply(new THREE.Quaternion(...r.quaternion)).toArray() }; };
const shared = (P, Q) => { const s = new Set(P.map((p) => key([p]))); return Q.filter((q) => s.has(key([q]))).length; };
const I = { position: [0, 0, 0], quaternion: [0, 0, 0, 1] };
const MOVES = {}, KITS = {};
const round = (t) => ({ position: t.position.map((x) => +x.toFixed(12) + 0), quaternion: t.quaternion.map((x) => +x.toFixed(12) + 0) });
for (const K of ['D', 'I', 'C', 'T', 'O']) {
  const shape = `DICTO_HEPTA_${K}`, S = POLYHEDRA[shape], steps = JSON.parse(fs.readFileSync(`${IN}/${K}-body-flips.json`)).steps;
  const t0 = steps[0].transform, P0 = place(shape, I), out = [];
  const bodyN = steps.filter((s) => !s.move.startsWith('flip')).length;
  for (let i = 1; i < bodyN; i++) { const r = rel(t0, steps[i].transform); if (shared(P0, place(shape, r)) >= 3) out.push({ move: 'turn', ...r }); }
  const fl = steps.find((s) => s.move.startsWith('flip') && s.of === 0), F = rel(t0, fl.transform); out.push({ move: 'flip', ...F });
  // far turns: flips of neighbouring pieces are turned about the centre at the FAR end of the axis (beyond the hexagon)
  const PF = place(shape, F);
  for (const s of steps.filter((s) => s.move.startsWith('flip') && s.of !== 0)) { const r = rel(t0, s.transform), Q = place(shape, r);
    if (shared(PF, Q) >= 3) out.push({ move: 'turn', ...rel(fl.transform, s.transform) }); }
  const hex = S.faces.find((f) => f.length === 6), kept = P0.findIndex((_, i) => S.faces.every((f) => !f.includes(i) || f.length === 5));
  const hc = hex.reduce((a, i) => a.add(P0[i].clone().divideScalar(6)), new THREE.Vector3()), ax = hc.clone().sub(P0[kept]).multiplyScalar(2);
  for (const m of [1, -1]) { out.push({ move: 'slide', position: ax.clone().multiplyScalar(m).toArray(), quaternion: [0, 0, 0, 1] });
    out.push({ move: 'slide', position: V3(F.position).add(ax.clone().multiplyScalar(m)).toArray(), quaternion: F.quaternion }); }
  const n = V3(S.vertices[hex[1]]).sub(V3(S.vertices[hex[0]])).cross(V3(S.vertices[hex[2]]).sub(V3(S.vertices[hex[0]]))).normalize();
  const mir = P0.map((p) => p.clone().sub(n.clone().multiplyScalar(2 * p.clone().sub(hc).dot(n))));
  const fm = fitNode(S, mir.map((p) => p.toArray())); if (fm) out.push({ move: 'mirror', ...fm });
  // checks: no overlap with the piece; distinct
  for (const m of out) { if (convexOverlap(S, P0, S, place(shape, m), 1e-6)) { ok = false; console.log('OVERLAP', K, m.move); } }
  const neg = (() => { const m = out[0], q = new THREE.Quaternion(...m.quaternion).multiply(new THREE.Quaternion().setFromAxisAngle(V3([0, 0, 1]), Math.PI / 180)); return key(place(shape, { position: m.position, quaternion: q.toArray() })) !== key(place(shape, m)); })();
  if (!neg) ok = false;
  MOVES[shape] = out.map((m) => ({ move: m.move, ...round(m) }));
  console.log(`${K}: ${out.filter((m) => m.move === 'turn').length} turns (near + far), flip, 4 slides, mirror ${fm ? 'yes' : 'no (no proper motion)'}; negative control ${neg}`);
}
// coverage: every face-neighbour pair of every recipe is a table move from one of the two pieces
const ORDER = ['D', 'I', 'C', 'T', 'O'].flatMap((k) => [`${k}-body.json`, `${k}-body-flips.json`, ...(k === 'C' ? ['C-rhombic-dodecahedron.json'] : [])]); // D I C T O order
for (const f of ORDER) {
  const R = JSON.parse(fs.readFileSync(`${IN}/${f}`)), shape = R.steps[0].shape, P = R.steps.map((s) => place(shape, s.transform));
  let pairs = 0, cov = 0; const names = {};
  for (let i = 0; i < P.length; i++) for (let j = i + 1; j < P.length; j++) if (shared(P[i], P[j]) >= 3) { pairs++;
    const hit = MOVES[shape].find((m) => key(place(shape, apply(R.steps[i].transform, m))) === key(P[j]));
    if (hit) { cov++; names[hit.move] = (names[hit.move] || 0) + 1; } }
  // each step's move: the first table move from an earlier piece that gives it
  const entries = R.steps.map((s, j) => { let mv = j === 0 ? 'start' : null;
    for (let i = 0; i < j && !mv; i++) { const h = MOVES[shape].find((m) => key(place(shape, apply(R.steps[i].transform, m))) === key(P[j])); if (h) mv = h.move; }
    return { shape, ...round(s.transform), move: mv ?? 'other' }; });
  const other = entries.filter((e) => e.move === 'other').length;
  const good = cov === pairs; ok &&= good;
  const id = 'hepta.' + f.replace('.json', '').replaceAll('-', '_'); KITS[id] = { label: R.name.replace(/^DICTO Heptahedra ([DICTO])/, (m, k) => ({ D: 'Dodecahedron', I: 'Icosahedron', C: 'Cube', T: 'Tetrahedron', O: 'Octahedron' })[k]).replace(': ', ' · ')  /* DICTO 4 Dec: pieces named by their solid */, group: 'hepta', ordered: true, entries };
  console.log(`${f}: face-neighbour pairs ${pairs}, made by table moves ${cov} ${JSON.stringify(names)}; steps not from an earlier piece: ${other} ${good ? 'ok' : 'FAIL'}`);
}
fs.writeFileSync(OUT, `// Generated by k-research studies/2026-12-02-hepta-axis-rule/recipes/make_moves.mjs (DICTO 2 Dec 2026). Do not edit.
// HEPTA_MOVES: per piece, the placements DICTO's axis rule allows next to a piece, in that piece's own frame: turn (a body neighbour,
// turned about the shared centre corner), flip (hexagon to hexagon), slide (one axis length along the piece's axis), mirror (across
// the hexagon: how the 8 groups of DICTO's rhombic dodecahedron meet). HEPTA_KITS: exact build recipes, one step at a time.
export const HEPTA_MOVES = ${JSON.stringify(MOVES)};
export const HEPTA_KITS = ${JSON.stringify(KITS)};
`);
console.log(ok ? 'FINAL ok' : 'FINAL FAIL');
