// Dual-Pair Cycles (dual-cycles-geometry.js, paper #91): the world's geometry against the study's own data
// (studies/2026-11-03-dual-pairs-dimensions/data, every file with its exact checks): the nine stations of each sweep (exact μ, corners of
// the section and of the hull, the faces of each), OG and the Golden OGs, the cycles (each station inside the next, which links touch,
// the tight factors and the closing factor), and the 4D slices.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { POLYHEDRA } from '../../src/krp-core/src/polyhedra/index.js';
import { volumeOf } from '../../src/app/golden-cut-geometry.js';
import {
  PHI, PAIRS, STATIONS, GOLDEN, pair, stationMu, MU_EXACT, section, hull, ogSolid, OG_AT, OG_EXACT, faceSignature, tight, touches,
  CYCLES, buildCycle, coSlice, coSliceTiles, ttMuStar, ttMuP, TT_SLICE_F, unitSlice, solidFromCorners, ttSliceTiles, sliceDiagram,
} from '../../src/app/dual-cycles-geometry.js';

const DATA = new URL('../../studies/2026-11-03-dual-pairs-dimensions/data/', import.meta.url);
const json = (f) => JSON.parse(fs.readFileSync(new URL(f, DATA), 'utf8'));
const close = (a, b, msg, eps = 1e-9) => assert.ok(Math.abs(a - b) <= eps * Math.max(1, Math.abs(b)), `${msg}: ${a} vs ${b}`);
const FILE = { DI: 'di', CO: 'co', TT: 'tt' };
/** The study's exact numbers ("16/33 + 7/33√5", "4 - 3/2√2 + √5 - 1/2√10", "-3 + 2√5") as floats. */
function exact(s) {
  let v = 0;
  for (const m of s.replace(/ - /g, ' + -').split(' + ')) {
    const [, sg, num, , den, root] = m.trim().match(/^(-?)(\d*)(\/(\d+))?(?:√(\d+))?$/) ?? [];
    if (sg === undefined) throw new Error(`can't read ${s}`);
    v += (sg ? -1 : 1) * (num === '' ? 1 : Number(num)) / (den ? Number(den) : 1) * (root ? Math.sqrt(Number(root)) : 1);
  }
  return v;
}
// same shape: every pairwise distance, scaled by the largest, the same multiset
function similar(A, B) {
  const d = (P) => { const out = []; for (let i = 0; i < P.length; i++) for (let j = i + 1; j < P.length; j++) out.push(Math.hypot(...P[i].map((x, k) => x - P[j][k]))); const m = Math.max(...out); return out.map((x) => x / m).sort((a, b) => a - b); };
  if (A.length !== B.length) return false;
  const a = d(A), b = d(B);
  return a.every((x, i) => Math.abs(x - b[i]) < 1e-7);
}
const inside = (A, B) => tight(A, B) <= 1 + 1e-9;

test('three pairs in D·I·C·T·O order, nine stations each from the dual end to P, the golden ones the Golden Cuts', () => {
  assert.deepEqual(PAIRS, ['DI', 'CO', 'TT']);
  assert.deepEqual(STATIONS, ['Pstar', 'Ls', 'As', 'Gs', 'rect', 'G', 'A', 'L', 'P']);
  assert.deepEqual([...GOLDEN].sort(), ['G', 'Gs', 'L', 'Ls']);
});

test('each station at the study\'s exact μ (s1-sweep-*.json), the section and hull with its corners', () => {
  for (const key of PAIRS) {
    const d = json(`s1-sweep-${FILE[key]}.json`), p = pair(key);
    assert.ok(d.all_pass, `${key}: the study's checks pass`);
    close(p.r2, d.r2.float, `${key} r²`); close(p.rho2, d.rho2.float, `${key} ρ²`); close(p.R2, d.R2.float, `${key} R²`);
    assert.equal(d.stages.length, 9);
    d.stages.forEach((row, i) => {
      const st = STATIONS[i], mu = stationMu(key, st);
      assert.equal(MU_EXACT[key][i], row.mu.exact, `${key} ${st}: exact μ`);
      close(mu, row.mu.float, `${key} ${st}: μ`, 1e-12);
      close(exact(row.mu.exact), mu, `${key} ${st}: the exact string read back`, 1e-12);
      const S = section(key, mu), H = hull(key, mu, S);
      assert.equal(S.verts.length, row.corners, `${key} ${st}: corners of S(μ)`);
      assert.equal(H.verts.length, row.hull_corners, `${key} ${st}: corners of H(μ)`);
    });
    for (let i = 0; i < 8; i++) assert.ok(stationMu(key, STATIONS[i]) < stationMu(key, STATIONS[i + 1]), `${key}: μ rises along the sweep`);
  }
});

// The faces of every station: the section (cut) and the hull (wrap), by number of sides.
const FACES = {
  DI: [[{ 3: 20 }, { 5: 12 }], [{ 5: 12, 6: 20 }, { 3: 60 }], [{ 5: 12, 6: 20 }, { 3: 60 }], [{ 5: 12, 6: 20 }, { 3: 60 }], [{ 3: 20, 5: 12 }, { 4: 30 }],
    [{ 3: 20, 10: 12 }, { 3: 60 }], [{ 3: 20, 10: 12 }, { 3: 60 }], [{ 3: 20, 10: 12 }, { 3: 60 }], [{ 5: 12 }, { 3: 20 }]],
  CO: [[{ 3: 8 }, { 4: 6 }], [{ 4: 6, 6: 8 }, { 3: 24 }], [{ 4: 6, 6: 8 }, { 3: 24 }], [{ 4: 6, 6: 8 }, { 3: 24 }], [{ 3: 8, 4: 6 }, { 4: 12 }],
    [{ 3: 8, 8: 6 }, { 3: 24 }], [{ 3: 8, 8: 6 }, { 3: 24 }], [{ 3: 8, 8: 6 }, { 3: 24 }], [{ 4: 6 }, { 3: 8 }]],
  TT: [[{ 3: 4 }, { 3: 4 }], [{ 3: 4, 6: 4 }, { 3: 12 }], [{ 3: 4, 6: 4 }, { 3: 12 }], [{ 3: 4, 6: 4 }, { 3: 12 }], [{ 3: 8 }, { 4: 6 }],
    [{ 3: 4, 6: 4 }, { 3: 12 }], [{ 3: 4, 6: 4 }, { 3: 12 }], [{ 3: 4, 6: 4 }, { 3: 12 }], [{ 3: 4 }, { 3: 4 }]],
};
test('each station is the right solid: faces of the section and of the hull', () => {
  for (const key of PAIRS) STATIONS.forEach((st, i) => {
    const mu = stationMu(key, st), S = section(key, mu), H = hull(key, mu, S);
    assert.deepEqual(faceSignature(S), FACES[key][i][0], `${key} ${st}: S(μ) faces`);
    assert.deepEqual(faceSignature(H), FACES[key][i][1], `${key} ${st}: H(μ) faces`);
  });
});

test('cut faces lie on P\'s planes (green) or μP*\'s (violet); the hull is conv(P ∪ μP*), corners from both', () => {
  for (const key of PAIRS) for (const st of STATIONS) {
    const p = pair(key), mu = stationMu(key, st), S = section(key, mu), H = hull(key, mu, S);
    for (const f of S.faces) assert.ok(f.fam === 'P' || f.fam === 'S', `${key} ${st}: a cut face on a plane of P or μP*`);
    const pts = [...p.V, ...p.N.map((n) => n.map((x) => x * mu))];
    for (const x of pts) for (const f of H.faces) assert.ok(f.n[0] * x[0] + f.n[1] * x[1] + f.n[2] * x[2] <= f.d + 1e-9, `${key} ${st}: P and μP* inside H(μ)`);
    for (const v of H.verts) assert.ok(pts.some((q) => Math.hypot(v[0] - q[0], v[1] - q[1], v[2] - q[2]) < 1e-9), `${key} ${st}: every corner of H(μ) a corner of P or μP*`);
  }
  // the names that follow the toggle: at C·O's rectified stage the cut is the cuboctahedron, the wrap the rhombic dodecahedron
  const mu = stationMu('CO', 'rect'), H = hull('CO', mu);
  assert.ok(H.faces.every((f) => f.loop.length === 4) && H.verts.length === 14, 'H(2) is the RD');
});

test('the golden stations are paper #88\'s Golden Cuts; on C·O DICTO\'s Icosaxes and Unborn Axes', () => {
  const corners = (id) => POLYHEDRA[id].vertices;
  assert.ok(similar(section('CO', stationMu('CO', 'Gs')).verts, corners('DICTO_ICOSAXES')), 'Gs is Icosaxes');
  assert.ok(similar(section('CO', stationMu('CO', 'Ls')).verts, corners('DICTO_UNBORN_AXES')), 'Ls is Unborn Axes');
  close(stationMu('CO', 'Gs'), PHI, 'Icosaxes at μ = φ');
  close(stationMu('CO', 'Gs') / pair('CO').r2, PHI, 'Icosaxes: ν = φ, the one golden station with ν a power of φ');
  // at every golden station of P's side the corner sides and the remaining sides are in the golden ratio
  for (const key of PAIRS) for (const st of ['G', 'L']) {
    const S = section(key, stationMu(key, st)), L = new Set();
    for (const f of S.faces) f.loop.forEach((a, i) => L.add(Math.hypot(...a.map((x, k) => x - f.loop[(i + 1) % f.loop.length][k])).toFixed(8)));
    const [a, b] = [...L].map(Number).sort((x, y) => x - y);
    assert.equal(L.size, 2, `${key} ${st}: two edge lengths`);
    close(b / a, PHI, `${key} ${st}: long/short = φ`, 1e-7);   // the lengths were grouped to 8 places
  }
});

test('OG = Q(μ_TI, φ²) and the Lesser / Greater Golden OG: 102 corners, 60 kites, 20 regular hexagons (s4, s4c)', () => {
  const s4 = json('s4-og-dharma.json'), L = json('s4c-relatives-L.json'), G = json('s4c-relatives-G.json');
  assert.equal(OG_EXACT.og, s4.parameters.mu_TI.exact); assert.equal(OG_EXACT.lesser, L.mu.exact); assert.equal(OG_EXACT.greater, G.mu.exact);
  close(stationMu('DI', OG_AT.og), s4.parameters.mu_TI.float, 'μ_TI'); close(stationMu('DI', OG_AT.lesser), L.mu.float, '√5'); close(stationMu('DI', OG_AT.greater), G.mu.float, '(13 + 6√5)/11');
  close(pair('DI').rho2, PHI * PHI, 'ρ² = φ²');
  for (const og of ['og', 'lesser', 'greater']) {
    const Q = ogSolid(stationMu('DI', OG_AT[og]));
    assert.equal(Q.verts.length, 102, `${og}: corners`);
    assert.deepEqual(faceSignature(Q), { 4: 60, 6: 20 }, `${og}: faces`);
    for (const f of Q.faces) {
      const s = f.loop.map((a, i) => Math.hypot(...a.map((x, k) => x - f.loop[(i + 1) % f.loop.length][k])));
      if (f.loop.length === 6) { assert.equal(f.fam, 'S', `${og}: hexagons on φ²·icosahedron's planes`); assert.ok(s.every((x) => Math.abs(x - s[0]) < 1e-9), `${og}: regular hexagon`); }
      else assert.ok((Math.abs(s[0] - s[1]) < 1e-9 && Math.abs(s[2] - s[3]) < 1e-9) || (Math.abs(s[1] - s[2]) < 1e-9 && Math.abs(s[3] - s[0]) < 1e-9), `${og}: kite`);
    }
  }
});

test('DICTO\'s polar Dharma cycle (s4): the given nest, its touching links and gaps, closing at φ³', () => {
  const s4 = json('s4-og-dharma.json'), c = buildCycle('DI', 'dharma');
  assert.ok(s4.all_pass);
  close(c.stations[0].scale, s4.inner_scale_c.c_float, 'inner dodecahedron c = 3√5 − 6');
  close(c.closure, PHI ** 3, 'closure φ³'); close(c.closingScale, 3, 'closing dodecahedron 3D');
  assert.equal(c.stations.length, s4.chain_links.length);
  c.stations.forEach((st, i) => {
    const link = s4.chain_links[i];
    close(st.factor, link.tight_factor.float, `${link.from} → ${link.to}: tight factor`);
    assert.equal(st.touch, link.tight_factor.exact === '1', `${link.from} → ${link.to}: touch`);
    assert.ok(st.inside, `${link.from} inside ${link.to}`);
  });
  // touching corners as the study counts them (OG's 102 on the pentakis dodecahedron, ID's 30 on OG …)
  const n = c.stations.length;
  for (let i = 1; i < n - 1; i++) assert.equal(touches(c.stations[i].solid, c.stations[i + 1].solid), s4.chain_links[i].inner_corners_on_outer_faces, `${c.ids[i]}: corners on the next`);
  close(c.stations.reduce((k, s) => k * s.factor, c.closure), s4.closure_all_tight.float, 'closure with every link tight');
  // the Golden OGs stand in the same nest
  for (const og of ['lesser', 'greater']) {
    const g = buildCycle('DI', 'dharma', og);
    assert.ok(g.stations.every((s) => s.inside), `${og}: every station inside the next`);
    assert.deepEqual(g.stations.map((s) => s.touch), c.stations.map((s) => s.touch), `${og}: the same links touch`);
  }
});

test('the tight cycles close as the study found: D·I and C·O golden at φ, C·O through RD and TO at 2, T·T golden at φ⁶', () => {
  const s6 = { DI: json('s6-cycles-di.json'), CO: json('s6-cycles-co.json'), TT: json('s6-cycles-tt.json') }, s8 = json('s8-rd-to.json');
  const study = (id) => id.replace(/:(L|A|G)s$/, ':$1*');   // the study writes the dual side's stations L*, A*, G*
  const find = (key, target, ids) => s6[key].search_examples[target].find((e) => e.stations.slice(0, -1).join() === ids.map(study).join());
  const expect = { DI: { golden: ['phi^1'] }, CO: { golden: ['phi^1'] }, TT: { golden: ['phi^6'] } };
  for (const key of PAIRS) for (const cy of CYCLES[key]) {
    const c = buildCycle(key, cy.id);
    assert.ok(c.stations.every((s) => s.inside), `${key} ${cy.id}: each station inside the next`);
    close(c.closure, exact(cy.exactClosure), `${key} ${cy.id}: closure`);
    if (cy.given) continue;
    assert.ok(c.stations.every((s) => s.touch), `${key} ${cy.id}: every link touches`);
    let factors;
    if (key === 'CO' && cy.id === 'rdto') factors = s8.space_filler_cycles.find((e) => e.cycle.join() === 'cube,RD,TO,cube').factors;
    else {
      const ex = find(key, expect[key][cy.id][0], c.ids);
      assert.ok(ex?.exact_match, `${key} ${cy.id}: the study lists this cycle (${c.ids.join(' → ')})`);
      factors = ex.factors;
      close(exact(ex.closure), c.closure, `${key} ${cy.id}: the study's closure`);
    }
    // the study's factors: each the scale from one station to the next tight copy
    const k = c.stations.map((s, i) => (i + 1 < c.stations.length ? c.stations[i + 1].scale : c.closingScale) / s.scale);
    factors.forEach((f, i) => close(k[i], exact(f), `${key} ${cy.id}: link ${i}`));
  }
  close(stationMu('CO', 'As'), 1.5, 'TO = S(3/2)'); close(stationMu('CO', 'rect'), 2, 'RD = H(2)');
});

test('the 4D slices: C·O switches honeycomb at the cuboctahedron, the tiles are sweep stations and fill each period', () => {
  const s7 = json('s7-hyper.json');
  assert.ok(s7.all_pass);
  assert.equal(coSlice(2.5).honeycomb, 'rectTess'); assert.equal(coSlice(1.5).honeycomb, 'cell24');
  // cube side: Greater Golden Cut Cube tiles at h = 3 − μ ≈ 0.6959 (#89 Corollary D); octahedron side: Icosaxes + Unborn Axes at h = 1/φ²
  close(coSlice(stationMu('CO', 'G')).h, 0.6958864640243372, 'GGCC slice height');
  close(coSlice(stationMu('CO', 'Gs')).h, 1 / PHI ** 2, 'Icosaxes at h = 1/φ²');
  close(3 - stationMu('CO', 'Gs'), stationMu('CO', 'Ls'), 'its partner tile is Unborn Axes');
  close(3 - stationMu('CO', 'As'), stationMu('CO', 'As'), 'h = 1/2: two truncated octahedra (Kelvin)');
  // the 24-cell slice fills each BCC cell (volume 8) at every h
  for (const h of [0, 0.2, 1 / PHI ** 2, 0.5, 1 / PHI, 0.9, 1]) {
    const v = volumeOf(section('CO', 2 - h).faces.map((f) => f.loop)) + volumeOf(section('CO', 1 + h).faces.map((f) => f.loop));
    close(Math.abs(v), 8, `24-cell slice at h = ${h}: volume per BCC cell`);
  }
  for (const mu of [1.2, 2, 2.4, 3]) assert.ok(coSliceTiles(mu).length > 8, `tiles at μ = ${mu}`);
  // T·T: the unit 4-cube cut at 1 + f and 2 + f is the T*-side and T-side stations; at f = 1/φ² the Lesser GCT* and the Greater GCT
  for (const f of TT_SLICE_F.slice(1, 4)) {
    assert.ok(similar(unitSlice(1 + f), section('TT', ttMuStar(f)).verts), `T·T f = ${f}: tile at 1 + f`);
    assert.ok(similar(unitSlice(2 + f), section('TT', ttMuP(f)).verts), `T·T f = ${f}: tile at 2 + f`);
  }
  close(ttMuStar(1 / PHI ** 2), stationMu('TT', 'Ls'), 'Lesser GCT* at f = 1/φ²'); close(ttMuP(1 / PHI ** 2), stationMu('TT', 'G'), 'Greater GCT at f = 1/φ²');
  close(ttMuStar(0.5), stationMu('TT', 'As'), 'truncated T* at f = 1/2'); close(ttMuP(0.5), stationMu('TT', 'A'), 'truncated T at f = 1/2');
  close(ttMuStar(1 / PHI), stationMu('TT', 'Gs'), 'Greater GCT* at f = 1/φ'); close(ttMuP(1 / PHI), stationMu('TT', 'L'), 'Lesser GCT at f = 1/φ');
  // the slice of each unit 4-cube: its four tiles fill the cube's share (volume 1 per unit of height in 4D -> the slice's tiles, period 1)
  const vol = (s) => Math.abs(volumeOf(solidFromCorners(unitSlice(s)).faces.map((f) => f.loop)));
  for (const f of [0.1, 1 / PHI ** 2, 0.5, 0.8]) close(vol(f) + vol(1 + f) + vol(2 + f) + vol(3 + f), vol(0.5) + vol(1.5) + vol(2.5) + vol(3.5), `T·T: the four tiles together the same at every f (${f})`, 1e-9);
  assert.ok(ttSliceTiles(1 / PHI ** 2).length > 10);
  for (const [k, p] of [['CO', 2.3], ['CO', 1.6], ['TT', 0.4]]) assert.ok(sliceDiagram(k, p).cells.length > 6, `${k}: the diagram's cells`);
});
