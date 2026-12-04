// The Stars (DICTO 2026-12-04): the star data and geometry (src/app/hepta-stars-geometry.js) checked independently of how they were
// exported: corner counts and kinds; each corner a tetrahedron with the star's centre as its first point; the stated facts the world
// shows (the c star's upper half turned 60° is the h star, with a negative control; the axis named by the Down-the-axis button is a
// symmetry axis of that order); and each sonar range (the deepest dent = the nearest point of the outer surface, the farthest tip =
// the farthest corner point).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { STARS, STAR_VIEWS, STAR_VIEW_KEYS, STAR_COLOURS, isUpper, turnUpper, toScene, starRadius, heptaStarsPreviewEdges } from '../../src/app/hepta-stars-geometry.js';

const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = (a) => Math.hypot(...a);
const key = (p) => p.map((x) => (Math.abs(x) < 5e-10 ? 0 : x).toFixed(8)).join(',');
const cornerKey = (v) => v.map(key).sort().join('|');
const setOf = (corners) => new Set(corners.map((c) => cornerKey(c.v)));
const same = (A, B) => A.size === B.size && [...A].every((x) => B.has(x));
function rotate(axis, angle, p) {   // Rodrigues
  const a = axis.map((x) => x / norm(axis)), c = Math.cos(angle), s = Math.sin(angle), k = cross(a, p), d = dot(a, p);
  return p.map((x, i) => x * c + k[i] * s + a[i] * d * (1 - c));
}
// distance from the origin to a triangle (closest point; Ericson, Real-Time Collision Detection 5.1.5)
function triDist(a, b, c) {
  const p = [0, 0, 0], ab = sub(b, a), ac = sub(c, a), ap = sub(p, a), d1 = dot(ab, ap), d2 = dot(ac, ap);
  if (d1 <= 0 && d2 <= 0) return norm(a);
  const bp = sub(p, b), d3 = dot(ab, bp), d4 = dot(ac, bp);
  if (d3 >= 0 && d4 <= d3) return norm(b);
  const vc = d1 * d4 - d3 * d2;
  if (vc <= 0 && d1 >= 0 && d3 <= 0) { const v = d1 / (d1 - d3); return norm(a.map((x, i) => x + v * ab[i])); }
  const cp = sub(p, c), d5 = dot(ab, cp), d6 = dot(ac, cp);
  if (d6 >= 0 && d5 <= d6) return norm(c);
  const vb = d5 * d2 - d1 * d6;
  if (vb <= 0 && d2 >= 0 && d6 <= 0) { const w = d2 / (d2 - d6); return norm(a.map((x, i) => x + w * ac[i])); }
  const va = d3 * d6 - d5 * d4;
  if (va <= 0 && d4 - d3 >= 0 && d5 - d6 >= 0) { const w = (d4 - d3) / ((d4 - d3) + (d5 - d6)); return norm(b.map((x, i) => x + w * (c[i] - b[i]))); }
  const den = 1 / (va + vb + vc), v = vb * den, w = vc * den;
  return norm(a.map((x, i) => x + ab[i] * v + ac[i] * w));
}

test('corner counts and kinds', () => {
  const count = (k) => STARS[k].corners.reduce((m, c) => ({ ...m, [c.kind]: (m[c.kind] ?? 0) + 1 }), {});
  assert.deepEqual(count('c'), { T: 24, O: 24 });
  assert.deepEqual(count('h'), { T: 24, O: 24 });
  assert.deepEqual(count('cube'), { C: 48 });
  assert.deepEqual(count('perm'), { P: 24 });
  for (const k of Object.keys(STARS)) for (const c of STARS[k].corners) assert.ok(STAR_COLOURS[c.kind] !== undefined, `${k}: a colour for ${c.kind}`);
  assert.deepEqual(STAR_COLOURS, { T: 0xcd3e28, O: 0xe8c852, C: 0x488e48, P: 0x8796ad });
});

test('every corner is a proper tetrahedron with the star centre first, and no corner repeats', () => {
  for (const k of Object.keys(STARS)) {
    for (const c of STARS[k].corners) {
      assert.equal(c.v.length, 4);
      assert.ok(norm(c.v[0]) < 1e-12, `${k}: first point is the centre`);
      const vol = Math.abs(dot(sub(c.v[1], c.v[0]), cross(sub(c.v[2], c.v[0]), sub(c.v[3], c.v[0])))) / 6;
      assert.ok(vol > 1e-4, `${k}: corner volume ${vol}`);
    }
    assert.equal(setOf(STARS[k].corners).size, STARS[k].corners.length, `${k}: corners distinct`);
  }
});

test('the c star with its upper half turned 60° about z is the h star (negative control: unturned, it is not)', () => {
  assert.equal(STARS.c.corners.filter(isUpper).length, 24);
  assert.equal(STARS.h.corners.filter(isUpper).length, 24);
  assert.ok(STARS.c.corners.every((c) => Math.abs(c.v.reduce((s, p) => s + p[2], 0)) > 1e-6), 'no corner straddles the layer plane');
  const H = setOf(STARS.h.corners);
  assert.ok(same(setOf(turnUpper('c', Math.PI / 3)), H), '60°: the h star');
  assert.ok(same(setOf(turnUpper('c', -Math.PI / 3)), H), '−60°: the h star');
  assert.ok(!same(setOf(STARS.c.corners), H), 'unturned: not the h star');
  assert.ok(same(setOf(turnUpper('c', (2 * Math.PI) / 3)), setOf(STARS.c.corners)), '120°: the c star again');
  // the lower halves are the same
  assert.ok(same(setOf(STARS.c.corners.filter((c) => !isUpper(c))), setOf(STARS.h.corners.filter((c) => !isUpper(c)))));
  // T and O keep their kinds through the turn
  const kinds = (cs) => new Set(cs.map((c) => `${c.kind}:${cornerKey(c.v)}`));
  assert.ok(same(kinds(turnUpper('c', Math.PI / 3)), kinds(STARS.h.corners)));
});

test('Down the axis: each star\'s axis is a symmetry axis of the order the button names (and not of a higher one)', () => {
  for (const k of Object.keys(STARS)) {
    const { axis, fold, corners } = STARS[k], S = setOf(corners);
    const turned = (n) => setOf(corners.map((c) => ({ v: c.v.map((p) => rotate(axis, (2 * Math.PI) / n, p)) })));
    assert.ok(same(turned(fold), S), `${k}: ${fold}-fold about ${axis}`);
    for (const n of [fold * 2, 5, 6]) if (n !== fold) assert.ok(!same(turned(n), S), `${k}: not ${n}-fold`);
  }
});

test('sonar ranges: deepest dent and farthest tip of each star (edge 1)', () => {
  for (const k of Object.keys(STARS)) {
    const { corners, e0, e1 } = STARS[k];
    // outer faces: those in only one corner
    const seen = new Map();
    for (const c of corners) for (const f of [[0, 1, 2], [0, 1, 3], [0, 2, 3], [1, 2, 3]]) { const kk = f.map((i) => key(c.v[i])).sort().join('|'); seen.set(kk, [...(seen.get(kk) ?? []), f.map((i) => c.v[i])]); }
    const outer = [...seen.values()].filter((x) => x.length === 1).map((x) => x[0]);
    assert.equal(outer.length, corners.length, `${k}: one outer face per corner`);
    assert.ok([...seen.values()].every((x) => x.length <= 2), `${k}: every inner wall in two corners`);
    const dent = Math.min(...outer.map((t) => triDist(...t))), tip = Math.max(...outer.flat().map(norm));
    assert.ok(Math.abs(dent - e0) < 1e-12, `${k}: deepest dent ${dent} = ${e0}`);
    assert.ok(Math.abs(tip - e1) < 1e-12, `${k}: farthest tip ${tip} = ${e1}`);
    assert.ok(Math.abs(starRadius(k) - e1) < 1e-12);
  }
  assert.ok(Math.abs(STARS.c.e0 - Math.sqrt(3 / 8) / 3) < 1e-15, 'c: a third of a tetrahedron centre');
});

test('the edge-1 scale: c and h edge 1 (nearest neighbours at 1, tips at 1/3), the cube and the permutahedron edge 1', () => {
  const pts = (k) => STARS[k].corners.flatMap((c) => c.v);
  const near = (k, r) => new Set(pts(k).filter((p) => Math.abs(norm(p) - r) < 1e-9).map(key)).size;
  assert.equal(near('c', 1 / 3), 12, 'c: 12 tips = neighbours / 3');
  assert.equal(near('h', 1 / 3), 12, 'h: 12 tips');
  assert.equal(near('cube', 1 / 3), 6, 'cube: 6 neighbouring vertices / 3');
  // the permutahedron at edge 1: its 4 neighbouring vertices and 4 hexagon centres are at distance 1, so their thirds at 1/3
  assert.equal(near('perm', 1 / 3), 8, 'perm: 4 vertices + 4 hexagon centres at 1/3');
  assert.equal(near('perm', Math.SQRT2 / 6), 2, 'perm: 2 square centres');
  assert.equal(near('perm', Math.sqrt(10) / 6), 4, 'perm: 4 cell centres');
});

test('views, scene frame and preview', () => {
  assert.deepEqual(STAR_VIEW_KEYS, ['ch', 'c', 'h', 'cube', 'perm']);
  for (const v of STAR_VIEW_KEYS) for (const k of STAR_VIEWS[v]) assert.ok(STARS[k]);
  assert.deepEqual(toScene([1, 2, 3]), [1, 3, -2]);
  assert.equal(heptaStarsPreviewEdges().length, 48 * 3);
});
