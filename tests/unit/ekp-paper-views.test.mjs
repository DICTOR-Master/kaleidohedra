// The paper's views of the EKP world (DICTO 2026-12-08; src/app/ekp-paper-views.js), checked against paper #8 (Version 3):
// Fig. 4's fifteen golden rectangles, Fig. 8's and Fig. 10's Vacuus-Solid (dodecahedron, t), §6's two fair dice, every scene
// drawable, and the texts in all seven languages.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { PAPER_FIGS, PARTIAL_STOPS, PARTIAL_STOP_U, partialStopOfU, partialTOfU, goldenRectangles15, partialVacuus, cellDie, dodecaInradius, paperScene, DICE } from '../../src/app/ekp-paper-views.js';
import { roofFoldCell, roofFoldSolids } from '../../src/krp-core/src/geometry-extensions/roof-fold.js';
import { t, LANG_ORDER } from '../../src/app/i18n.js';

const PHI = (1 + Math.sqrt(5)) / 2, SQ5 = Math.sqrt(5);
const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const len = (a) => Math.hypot(...a);
const key = (p) => p.map((x) => Math.round(x * 1e8) + 0).join();
const near = (a, b, tol = 1e-9) => Math.abs(a - b) < tol;

test('Fig. 4: 15 golden rectangles, one per mirror plane, sides 2/φ² and 2/φ, carrying all 30 edges once, in 5 perpendicular triples', () => {
  const R = goldenRectangles15(), { ico, icoEdges } = roofFoldCell();
  assert.equal(R.length, 15);
  const icoSet = new Set(ico.map(key));
  const sideCount = new Map(icoEdges.map(([i, j]) => [[key(ico[i]), key(ico[j])].sort().join('|'), 0]));
  for (const r of R) {
    const P = r.polygon;
    assert.ok(near(len(sub(P[1], P[0])), 2 / PHI ** 2) && near(len(sub(P[3], P[2])), 2 / PHI ** 2), 'short sides are icosahedron edges');
    assert.ok(near(len(sub(P[2], P[1])), 2 / PHI) && near(len(sub(P[0], P[3])), 2 / PHI), 'long sides 2/φ (ratio φ)');
    assert.ok(near(dot(sub(P[1], P[0]), sub(P[2], P[1])), 0), 'right angles');
    for (const p of P) assert.ok(near(dot(p, r.normal), 0) && icoSet.has(key(p)), 'corners on the icosahedron, plane through the centre');
    // the plane is a mirror of the icosahedron
    for (const v of ico) assert.ok(icoSet.has(key(sub(v, r.normal.map((c) => 2 * dot(v, r.normal) * c)))));
    for (const [a, b] of [[P[0], P[1]], [P[2], P[3]]]) sideCount.set([key(a), key(b)].sort().join('|'), sideCount.get([key(a), key(b)].sort().join('|')) + 1);
  }
  assert.ok([...sideCount.values()].every((n) => n === 1), 'every edge the short side of exactly one rectangle');
  for (let n = 0; n < 5; n++) {
    const T = R.filter((r) => r.triple === n);
    assert.equal(T.length, 3);
    for (const a of T) for (const b of T) if (a !== b) assert.ok(near(dot(a.normal, b.normal), 0));
  }
  assert.ok(R.filter((r) => r.triple === 0).every((r) => r.normal.filter((c) => Math.abs(c) > 1e-9).length === 1), 'triple 1 is the coordinate planes (Fig. 3)');
});

test('Fig. 10: the five named depths, exact; the slider gives them exactly and snaps there', () => {
  assert.deepEqual(PARTIAL_STOPS.map((s) => s.key), ['solid', 'deltoidal', 'excavated', 'triakis', 'vacuus']);
  assert.deepEqual(PARTIAL_STOPS.map((s) => s.t), [1, SQ5 / 3, 5 - 2 * SQ5, (10 - 3 * SQ5) / 11, 0]);
  for (const s of PARTIAL_STOPS) { assert.equal(partialTOfU(PARTIAL_STOP_U[s.key]), s.t); assert.equal(partialStopOfU(PARTIAL_STOP_U[s.key]), s); }
  assert.equal(new Set(Object.values(PARTIAL_STOP_U)).size, 5);
  assert.equal(partialTOfU(400), 0.4);
  assert.equal(partialStopOfU(400), null);
});

test('Fig. 8 / Fig. 10: Vacuus-Solid (dodecahedron, 5 − 2√5) has its pit tips at the cell\'s icosahedron corners and all 90 edges 2/φ', () => {
  const { walls, tips, faces } = partialVacuus(5 - 2 * SQ5);
  assert.equal(walls.length, 60);
  assert.deepEqual(new Set(tips.map(key)), new Set(roofFoldCell().ico.map(key)));
  const edges = new Map();
  for (const w of walls) w.polygon.forEach((a, i) => { const b = w.polygon[(i + 1) % 3]; edges.set([key(a), key(b)].sort().join('|'), len(sub(a, b))); });
  assert.equal(edges.size, 90);
  for (const l of edges.values()) assert.ok(near(l, 2 / PHI, 1e-9));
  // t = 1: the tips lie in the faces (the dodecahedron); t = 0: all at the centre (the fins)
  partialVacuus(1).tips.forEach((p, n) => assert.ok(near(len(p), dodecaInradius()) && near(dot(cross(sub(faces[n][1], faces[n][0]), sub(faces[n][2], faces[n][0])), sub(p, faces[n][0])), 0)));
  for (const p of partialVacuus(0).tips) assert.ok(near(len(p), 0));
  // the cube's insphere (radius 1) is the sphere of the polarity: dodecahedron inradius × icosahedron circumradius = 1
  assert.ok(near(dodecaInradius() * len(roofFoldCell().ico[0]), 1));
});

// Solid angle of a polygon seen from the origin (Van Oosterom and Strackee, fan of triangles).
function solidAngle(P) {
  let s = 0;
  for (let i = 1; i + 1 < P.length; i++) {
    const a = P[0], b = P[i], c = P[i + 1], la = len(a), lb = len(b), lc = len(c);
    s += 2 * Math.atan2(Math.abs(dot(a, cross(b, c))), la * lb * lc + dot(a, b) * lc + dot(a, c) * lb + dot(b, c) * la);
  }
  return s;
}
test('§6: the cell\'s two dice have 18 and 20 faces of the paper\'s kinds, and every face subtends 4π/N at the paper\'s μ', () => {
  const d18 = cellDie('d18'), d20 = cellDie('d20');
  assert.equal(d18.length, 18);
  assert.deepEqual(d18.filter((f) => f.kind === 'cube').map((f) => f.polygon.length), [4, 4, 4, 4, 4, 4]);
  assert.ok(d18.filter((f) => f.kind === 'dodeca').every((f) => f.polygon.length === 6));
  assert.equal(d20.length, 20);
  assert.deepEqual(d20.filter((f) => f.kind === 'oct').map((f) => f.polygon.length), Array(8).fill(3));
  assert.ok(d20.filter((f) => f.kind === 'dodeca').every((f) => f.polygon.length === 7));
  for (const [die, N] of [[d18, 18], [d20, 20]]) {
    const total = die.reduce((s, f) => s + solidAngle(f.polygon), 0);
    assert.ok(near(total, 4 * Math.PI, 1e-9), 'the faces close up');
    for (const f of die) assert.ok(near(solidAngle(f.polygon), (4 * Math.PI) / N, 1e-9), `fair: ${solidAngle(f.polygon)} vs ${(4 * Math.PI) / N}`);
  }
  // d20 exact: μ² is the larger root of 361x² − 390x + 45; the paper's double-precision value
  const x = DICE.d20.mu ** 2;
  assert.ok(near(361 * x * x - 390 * x + 45, 0, 1e-12) && x > 390 / 722);
  assert.ok(near(DICE.d20.mu, 0.974154205934, 1e-12));
  // control: a die off the fair μ is not fair
  assert.ok(!near(solidAngle(cellDie('d18').find((f) => f.kind === 'cube').polygon), (4 * Math.PI) / 18 * 1.01, 1e-3));
});

test('every paper view gives a drawable scene with finite coordinates', () => {
  for (const fig of PAPER_FIGS) {
    const sc = paperScene(fig);
    assert.ok(sc && sc.layers.length > 0 && Number.isFinite(sc.fit.r), fig);
    for (const L of sc.layers) {
      for (const q of L.polys) assert.ok(q.polygon.length >= 3 && q.polygon.flat().concat(q.offset).every(Number.isFinite), fig);
      for (const e of L.edges) assert.ok([...e.a, ...e.b, ...e.offset].every(Number.isFinite), fig);
    }
  }
  assert.deepEqual(paperScene('fig8').spheres.map((s) => s.r), [1, 1], 'Fig. 8: the cube\'s insphere, radius 1');
  assert.equal(paperScene('fig3').nodes.length, 13, 'Fig. 3: the 13 nodes of the cell');
  assert.equal(paperScene('fig5').nodes.length, 27 * 12 + 64, 'Fig. 5: the nodes of the 3 × 3 × 3 block');
  const S = roofFoldSolids();
  assert.equal(paperScene('fig7').layers[0].polys.length, 13 * S.star.faces.length, 'Fig. 7: stars on the 13 even cells');
  assert.equal(paperScene('fig7').layers[1].polys.length, 14 * S.ico.faces.length, 'icosahedra on the 14 odd cells');
  for (const s of PARTIAL_STOPS) assert.equal(paperScene('fig10', { u: PARTIAL_STOP_U[s.key] }).t, s.t);
});

test('the paper views\' texts exist in all seven languages, his names kept', () => {
  const keys = ['group', 'buildGroup', ...PAPER_FIGS, ...PAPER_FIGS.map((f) => `cap.${f}`), 't', ...PARTIAL_STOPS.map((s) => `stop.${s.key}`)];
  for (const L of LANG_ORDER) {
    for (const k of keys) {
      const v = t(`roofFold.paper.${k}`, L);
      assert.ok(v && v !== `roofFold.paper.${k}`, `${L} ${k}`);
      if (L !== 'en') assert.notEqual(v, t(`roofFold.paper.${k}`, 'en'), `${L} ${k} translated`);
    }
    assert.match(t('roofFold.paper.cap.fig8', L), /Vacuus-Solid.*Vacuus-Polaris/s);
    assert.match(t('roofFold.paper.fig7', L), /EKP/);
    assert.match(t('roofFold.paper.cap.dice', L), /\{mu18\}|0\.96/);
  }
});
