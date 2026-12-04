// One Sphere, Two Solids (was The 120 Cones; DICTO 2026-12-04): the geometry of src/app/hepta-cones-geometry.js checked independently of how it is built: the
// icosahedron's counts; the 120 thin cones tile the sphere (their solid angles add to 4π, mirror images alternate); the dodecahedron's
// pairing gives 60 pieces of 2 cones and each is its centre tetrahedron by volume (to 1e-12); the icosahedron's pairing gives 20 pieces
// of 6 cones (3 pairs) and each is its Cleo-Icos by volume; the volumes and their ratio (5 + √5)/2; the cut surfaces at the ends of the
// Join slider lie on the face planes; and a negative control (pairing the dodecahedron's cones along the other mirror gives no piece).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { ICO, ICO_EDGES, ICO_FACES, CONES, MID, VOLUME, AXES, X0, Y0, T0, coneCut, dodecaTetra, cleoIcos, tetraVolume, radiusAt, dirAt,
  dodecaCorner, dodecaFaceCentre, heptaConesPreviewEdges } from '../../src/app/hepta-cones-geometry.js';

const R5 = Math.sqrt(5), PHI = (1 + R5) / 2;
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = (a) => Math.hypot(...a);
const near = (a, b, eps = 1e-12) => Math.abs(a - b) < eps;
const groupBy = (f) => CONES.reduce((m, c) => m.set(f(c), [...(m.get(f(c)) ?? []), c]), new Map());
// the solid angle of the spherical triangle a, b, c (unit vectors; Van Oosterom and Strackee, 1983)
const solidAngle = (a, b, c) => 2 * Math.atan2(Math.abs(dot(a, cross(b, c))), 1 + dot(a, b) + dot(b, c) + dot(c, a));

test('the icosahedron: 12 corners at distance √(1 + φ²), 30 edges of length 2, 20 faces; the common midradius is φ', () => {
  assert.equal(ICO.length, 12); assert.equal(ICO_EDGES.length, 30); assert.equal(ICO_FACES.length, 20);
  for (const p of ICO) assert.ok(near(norm(p), Math.sqrt(1 + PHI * PHI)));
  assert.ok(near(MID, PHI));
  for (const [i, j] of ICO_EDGES) assert.ok(near(norm(ICO[i].map((x, k) => (x + ICO[j][k]) / 2)), PHI));
});

test('the dodecahedron is the polar at the common midradius: its 20 corners and 12 face centres, its edges crossing at the midpoints', () => {
  const corners = ICO_FACES.map((_, t) => dodecaCorner(t));
  const R = norm(corners[0]);
  for (const c of corners) assert.ok(near(norm(c), R));
  assert.ok(near(R, Math.sqrt(3)), 'circumradius √3 (edge 2/φ)');   // the dodecahedron polar to the edge-2 icosahedron at midradius φ
  // each D edge (corners of the two faces on an I edge) has its midpoint at the I edge's midpoint
  for (const [x, y] of ICO_EDGES) {
    const [t, u] = ICO_FACES.map((f, k) => [f, k]).filter(([f]) => f.includes(x) && f.includes(y)).map(([, k]) => k);
    const m = dodecaCorner(t).map((v, k) => (v + dodecaCorner(u)[k]) / 2), mI = ICO[x].map((v, k) => (v + ICO[y][k]) / 2);
    assert.ok(norm(m.map((v, k) => v - mI[k])) < 1e-12);
    // the two edges cross at right angles
    assert.ok(near(dot(dodecaCorner(t).map((v, k) => v - dodecaCorner(u)[k]), ICO[x].map((v, k) => v - ICO[y][k])), 0));
  }
  for (let x = 0; x < 12; x++) assert.ok(near(norm(dodecaFaceCentre(x)), PHI * PHI / Math.sqrt(1 + PHI * PHI)));
});

test('120 thin cones: each with corners on a 5-, a 3- and a 2-fold axis; together they cover the sphere once (4π); mirror images alternate', () => {
  assert.equal(CONES.length, 120);
  const omega = CONES.reduce((s, c) => s + solidAngle(c.five, c.three, c.two), 0);
  assert.ok(near(omega, 4 * Math.PI, 1e-10), `solid angles add to ${omega}`);
  for (const c of CONES) assert.ok(near(solidAngle(c.five, c.three, c.two), Math.PI / 30, 1e-12), 'each is 1/120 of the sphere');
  assert.equal(CONES.filter((c) => c.hand > 0).length, 60);
  // the two cones on either side of a side are mirror images
  for (const c of CONES) {
    const dPartner = CONES.find((d) => d !== c && d.dKey === c.dKey), iPartner = CONES.find((d) => d !== c && d.iPair === c.iPair);
    assert.equal(dPartner.hand, -c.hand); assert.equal(iPartner.hand, -c.hand);
  }
});

test('the dodecahedron pairing: 60 pieces of 2 cones, each its centre tetrahedron by volume (1e-12), joined along F–m', () => {
  const pieces = groupBy((c) => c.dKey);
  assert.equal(pieces.size, 60);
  for (const [key, cs] of pieces) {
    assert.equal(cs.length, 2);
    const [x, y] = key.split('-').map(Number);
    const sum = cs.reduce((s, c) => s + tetraVolume(coneCut(c, -1)), 0);
    assert.ok(near(sum, tetraVolume(dodecaTetra(x, y))), `${key}: 2 cones = the tetrahedron`);
    assert.ok(near(sum, VOLUME.dodeca), `${key}: volume 1/6 + √5/30`);
    // the two share their 5-fold and 2-fold corners (the line F–m), not their 3-fold ones
    assert.ok(norm(cs[0].five.map((v, k) => v - cs[1].five[k])) < 1e-12 && norm(cs[0].two.map((v, k) => v - cs[1].two[k])) < 1e-12);
    assert.ok(norm(cs[0].three.map((v, k) => v - cs[1].three[k])) > 0.1);
  }
});

test('the icosahedron pairing: 20 pieces of 6 cones in 3 pairs, each its Cleo-Icos by volume (1e-12), pairs joined along c–m', () => {
  const pieces = groupBy((c) => c.iKey);
  assert.equal(pieces.size, 20);
  for (const [t, cs] of pieces) {
    assert.equal(cs.length, 6);
    assert.equal(new Set(cs.map((c) => c.iPair)).size, 3);
    const sum = cs.reduce((s, c) => s + tetraVolume(coneCut(c, 1)), 0);
    assert.ok(near(sum, tetraVolume(cleoIcos(t))), `face ${t}: 6 cones = the Cleo-Icos`);
    assert.ok(near(sum, VOLUME.cleo), `face ${t}: volume 1/2 + √5/6`);
    for (const [, pair] of groupBy((c) => c.iPair)) if (pair[0].iKey === t) {
      assert.ok(norm(pair[0].three.map((v, k) => v - pair[1].three[k])) < 1e-12 && norm(pair[0].two.map((v, k) => v - pair[1].two[k])) < 1e-12);
    }
  }
  assert.equal(2 * 60, 6 * 20);
});

test('volumes at the common midradius and their ratio (5 + √5)/2 = φ√5; per common triangle (5 + √5)/6', () => {
  assert.ok(near(VOLUME.dodeca, 1 / 6 + R5 / 30)); assert.ok(near(VOLUME.cleo, 1 / 2 + R5 / 6));
  assert.ok(near(VOLUME.cleo / VOLUME.dodeca, (5 + R5) / 2)); assert.ok(near((5 + R5) / 2, PHI * R5));
  // the whole solids: 60 tetrahedra = the dodecahedron, 20 Cleo-Icos = the icosahedron (edge 2: 5(3 + √5)/12 · 8)
  assert.ok(near(20 * VOLUME.cleo, (5 / 12) * (3 + R5) * 8));
  const c = CONES[0];
  assert.ok(near(tetraVolume(coneCut(c, 1)) / tetraVolume(coneCut(c, -1)), (5 + R5) / 6));
});

test('the Pair slider: the cones on the midsphere in the middle, on the face planes at its ends (the cut cones)', () => {
  for (const c of CONES) for (const w of [[1, 0, 0], [0, 1, 0], [0, 0, 1], [1, 1, 1], [0.2, 0.5, 0.3]]) {
    const d = dirAt(c, ...w);
    assert.ok(near(radiusAt(c, d, 0), PHI));
    // on D's face plane x·I_x = φ² and on I's face plane x·c = |c|²
    const pD = d.map((v) => v * radiusAt(c, d, -1)), pI = d.map((v) => v * radiusAt(c, d, 1));
    assert.ok(near(dot(pD, ICO[c.x]), PHI * PHI, 1e-11));
    const [, , cc] = coneCut(c, 1);
    assert.ok(near(dot(pI, cc), dot(cc, cc), 1e-11));
  }
  // the 2-fold corner stays put: both planes pass through the common edge midpoint
  for (const c of CONES) for (const s of [-1, -0.4, 0.6, 1]) assert.ok(near(radiusAt(c, c.two, s), PHI, 1e-11));
});

test('negative control: pairing the dodecahedron cones along their other side (a–m) gives no piece of the dodecahedron', () => {
  // the cone across the 3-2 side of a dodecahedron cone has a different 5-fold corner: no face centre F is shared, so the two are not
  // one centre tetrahedron of the dodecahedron
  for (const c of CONES) {
    const across = CONES.find((d) => d !== c && near(norm(d.three.map((v, k) => v - c.three[k])), 0) && near(norm(d.two.map((v, k) => v - c.two[k])), 0));
    assert.ok(across && across.dKey !== c.dKey);
  }
});

test('the axes and the preview', () => {
  assert.ok(near(dot(AXES[5], ICO[X0]) / norm(ICO[X0]), 1) && ICO_FACES[T0].includes(X0) && ICO_FACES[T0].includes(Y0));
  for (const k of [5, 3, 2]) assert.ok(near(norm(AXES[k]), 1));
  assert.equal(heptaConesPreviewEdges().length, 60 * 3 * 4);
});

// The words on screen (DICTO 4 Dec 2026: simpler wording): wedges, not cones or Möbius triangles, outside the note under More; the note
// keeps the exact mathematics in every language; DICTO's name Cleo-Icos kept.
import { t, LANG_ORDER } from '../../src/app/i18n.js';
const SHOWN = ['title', 'desc', 'view.cones', 'caption.cones', 'caption.toDodeca', 'caption.toIcosa', 'caption.dodeca', 'caption.icosa',
  'caption.both', 'pair', 'end.dodeca', 'end.cones', 'end.icosa'];
test('the words: the English lines exactly as agreed', () => {
  const en = (k) => t(`heptaCones.${k}`, 'en');
  assert.equal(en('title'), 'One Sphere, Two Solids');
  assert.equal(en('caption.cones'), "Slice a ball from its centre into 120 thin wedges. Join them in pairs and you get the dodecahedron's 60 pieces; join them in sixes and you get the icosahedron's 20.");
  assert.equal(en('pair'), 'Join');
  assert.deepEqual(['end.dodeca', 'end.cones', 'end.icosa'].map(en), ['Dodecahedron (pairs)', '120 wedges', 'Icosahedron (sixes)']);
  assert.equal(en('caption.dodeca'), '60 pieces, each two wedges.');
  assert.equal(en('caption.icosa'), '20 Cleo-Icos, each six wedges.');
  assert.equal(en('caption.both'), "Same wedges, different cuts: the icosahedron's piece holds about 3.6 times as much (exactly (5 + √5)/2).");
  assert.equal(en('link.dodecahedron'), "Cut them: Aristotle's Pyramid (dodecahedron)");
});
test('the words: no cones or Möbius triangles on screen in any language; the note keeps the exact mathematics', () => {
  const CONE = /cone|cono|cône|конус|錐|뿔|锥|möbius|mobius|メビウス|뫼비우스|默比乌斯|мёбиус/i;
  for (const L of LANG_ORDER) {
    for (const k of SHOWN) {
      const s = t(`heptaCones.${k}`, L);
      assert.ok(s && s !== `heptaCones.${k}`, `${L} ${k}: present`);
      assert.ok(!CONE.test(s), `${L} ${k}: no cones or Möbius (${s})`);
    }
    assert.ok(t('heptaCones.caption.icosa', L).includes('Cleo-Icos'), `${L}: Cleo-Icos kept`);
    const note = t('heptaCones.note', L);
    for (const x of ['1/6 + √5/30', '1/2 + √5/6', '(5 + √5)/2', '(5 + √5)/6', '1849', 'Mackay, 1962', 'Cleo-Icos**', 'Q(√5)']) assert.ok(note.includes(x), `${L} note: ${x}`);
    assert.ok(/[*]/.test(note) && CONE.test(note), `${L} note: the Möbius credit`);
  }
});
