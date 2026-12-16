// Star Pyrochlores (world-star-pyro.js): the shipped data keeps the facts checked exactly in k-research
// (studies/2026-12-14-to-pyrochlore/scripts/app_data_star_pyro.py); here, numerically, what the world shows.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import DATA from '../../src/app/star-pyro-data.js';
import { starPyroPieces, STAR_PYRO_NETS, starPyroPreviewPoints } from '../../src/app/world-star-pyro.js';

const sub = (a, b) => a.map((x, i) => x - b[i]);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const vol = (p) => p.f.reduce((s, f) => { let v = 0; for (let i = 1; i + 1 < f.length; i++) v += dot(p.v[f[0]], cross(p.v[f[i]], p.v[f[i + 1]])); return s + v / 6; }, 0);
const edges = (p) => p.v.flatMap((a, i) => p.v.slice(i + 1).map((b) => Math.hypot(...sub(a, b))));
const close = (a, b, e = 1e-3) => Math.abs(a - b) < e;

test('every piece is closed and outward (positive volume)', () => {
  for (const n of STAR_PYRO_NETS) for (const [g, ps] of Object.entries(DATA[n])) for (const p of ps) assert.ok(vol(p) > 0, `${n} ${g} ${p.k}`);
});
test('TT star: core 184/3, limbs 64, + six grooves of 8/3 = 1000/3', () => {
  const s = starPyroPieces({ net: 'tt', fill: true, cages: false, one: true });
  const v = (k) => s.pieces.filter((p) => p.k === k).map(vol);
  assert.equal(v('core').length, 1); assert.ok(close(v('core')[0], 184 / 3));
  assert.deepEqual(v('limb').map((x) => close(x, 64)), [true, true, true, true]);
  assert.equal(v('groove').length, 6); assert.ok(v('groove').every((x) => close(x, 8 / 3)));
  assert.equal(v('small').length, 4);
  assert.ok(close(v('core')[0] + 4 * 64 + 6 * 8 / 3, 1000 / 3));
});
test('TT cages: large 2216, small 904; the four volumes sum to 3456', () => {
  const L = DATA.tt.cages.filter((p) => p.k === 'cageL').map(vol), S = DATA.tt.cages.filter((p) => p.k === 'cageS').map(vol);
  assert.ok(L.length === 4 && L.every((x) => close(x, 2216)));
  assert.ok(S.length === 4 && S.every((x) => close(x, 904)));
  assert.ok(close(1000 / 3 + 8 / 3 + 2216 + 904, 3456));
});
test('TO star: star 64, + six wedges of 4/3 = 72; small tetrahedra edge √2 (6 : 1)', () => {
  const s = starPyroPieces({ net: 'to', fill: true, one: true });
  const tot = s.pieces.filter((p) => p.k !== 'small').reduce((a, p) => a + vol(p), 0);
  assert.ok(close(tot, 72));
  assert.ok(s.pieces.filter((p) => p.k === 'wedge').every((p) => close(vol(p), 4 / 3)));
  assert.ok(s.pieces.filter((p) => p.k === 'small').every((p) => edges(p).every((e) => close(e, Math.SQRT2))));
});
test('truncated-octet pyrochlores: regular tetrahedra, edges 2 : 1 (hexagons) and 4 : 5 (triangles)', () => {
  for (const [n, ratio] of [['hex', 2], ['tri', 4 / 5]]) for (const h of ['up', 'down']) {
    const K = DATA[n][h].filter((p) => p.k === 'pyroK'), T = DATA[n][h].filter((p) => p.k === 'pyroT');
    for (const p of [...K, ...T]) { const e = edges(p); assert.ok(e.every((x) => close(x, e[0])), `${n} ${h} regular`); }
    assert.ok(close(edges(K[0])[0] / edges(T[0])[0], ratio), `${n} ratio`);
  }
});
test('hexagon pyrochlore, both halves: up and down tetrahedra round a truncated octahedron make the 8 corners of a cube', () => {
  const byCell = {};
  for (const p of [...DATA.hex.up, ...DATA.hex.down]) if (p.k === 'pyroK') (byCell[p.g.join()] ??= []).push(p);
  const both = Object.values(byCell).filter((ps) => ps.length === 2);
  assert.ok(both.length > 10);
  for (const [a, b] of both) {
    const pts = [...a.v, ...b.v], c = a.g;
    const d = pts.map((q) => sub(q, c).map(Math.abs));
    assert.ok(d.every((x) => close(x[0], d[0][0]) && close(x[1], d[0][0]) && close(x[2], d[0][0])), 'cube corners');
    assert.equal(new Set(pts.map((q) => q.join())).size, 8);
  }
});
test('views: halves and toggles choose the pieces', () => {
  const n = (v) => starPyroPieces(v).pieces.length;
  assert.equal(n({ net: 'hex', half: 'up', cells: false }), DATA.hex.up.length);
  assert.equal(n({ net: 'hex', half: 'both', cells: false }), DATA.hex.up.length + DATA.hex.down.length);
  assert.equal(n({ net: 'tri', half: 'down', cells: true }), DATA.tri.down.length + DATA.tri.cells.length);
  assert.equal(n({ net: 'tt', fill: false, cages: true, one: false }), DATA.tt.base.length + DATA.tt.cages.length);
  assert.equal(n({ net: 'tt', fill: false, cages: false, one: true }), 9);
  assert.ok(starPyroPreviewPoints().length > 12);
});
