// The Heptahedron Slider (DICTO 2026-12-03): the slider's geometry (src/app/hepta-slider-geometry.js), checked independently of how
// it was built: the five wide zones and the narrow morph bands; each zone's piece matched corner to corner with that solid's DICTO
// Heptahedron (krp-core hepta.js); the morph's ends exact; every in-between piece half of its parallelepiped; the filled skins'
// piece counts (#126, Theorem 7: (k + 1)² per tetrahedron in skin k); no two pieces of a depth-1 build overlap (sampled points).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { HEPTA_SLIDER_KEYS, ZONES, STOP_U, ZONE, BAND, BODY, MAX_DEPTH, maxDepthOf, sOfU, stopOf, neighboursOf, skinCount, buildCount, heptaTetrahedronAt, pieceAt, buildAt, tilingAt, colourAt, MORPH_GREY, heptaSliderStopU } from '../../src/app/hepta-slider-geometry.js';
import { heptaTetrahedra, heptaPiece, heptaReflected, heptaCell, HEPTA_TETRAHEDRON, HEPTA_COLOURS } from '../../src/krp-core/src/polyhedra/hepta.js';

const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = (a) => Math.hypot(...a);
const mean = (P) => P.reduce((s, p) => s.map((x, i) => x + p[i] / P.length), [0, 0, 0]);
const det = (u, v, w) => dot(u, cross(v, w));
const orient = (T) => Math.sign(det(sub(T[1], T[0]), sub(T[2], T[0]), sub(T[3], T[0])));
const tetVol = (T) => Math.abs(det(sub(T[1], T[0]), sub(T[2], T[0]), sub(T[3], T[0]))) / 6;
function volume({ vertices: V, faces: F }) {
  const c = mean(V);
  let v = 0;
  for (const f of F) for (let i = 1; i + 1 < f.length; i++) v += Math.abs(dot(sub(V[f[0]], c), cross(sub(V[f[i]], c), sub(V[f[i + 1]], c)))) / 6;
  return v;
}
function planes({ vertices: V, faces: F }) {
  const c = mean(V);
  return F.map((f) => {
    let n = cross(sub(V[f[1]], V[f[0]]), sub(V[f[2]], V[f[0]]));
    n = n.map((x) => x / norm(n));
    if (dot(n, sub(V[f[0]], c)) < 0) n = n.map((x) => -x);
    return [n, dot(n, V[f[0]])];
  });
}
const inside = (P, p, eps) => P.every(([n, d]) => dot(n, p) <= d - eps);
// every pair of corners the same distance apart (the corners in the same order)
function sameDistances(A, B, tol = 1e-9) {
  assert.equal(A.length, B.length);
  for (let i = 0; i < A.length; i++) for (let j = i + 1; j < A.length; j++) assert.ok(Math.abs(norm(sub(A[i], A[j])) - norm(sub(B[i], B[j]))) <= tol, `corners ${i}, ${j}`);
}
let seed = 12345;
const rnd = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);

test('five wide zones D I C T O (80% of the track) and four narrow morph bands', () => {
  assert.deepEqual(HEPTA_SLIDER_KEYS, ['D', 'I', 'C', 'T', 'O']);
  assert.equal(5 * ZONE + 4 * BAND, 1000);
  assert.equal(5 * ZONE / 1000, 0.8);
  HEPTA_SLIDER_KEYS.forEach((k, i) => {
    const [z0, z1] = ZONES[k];
    for (let u = z0; u <= z1; u++) { assert.equal(sOfU(u), i); assert.equal(stopOf(sOfU(u)), k); }
    assert.equal(sOfU(STOP_U[k]), i);
    assert.equal(heptaSliderStopU(k.toLowerCase()), STOP_U[k]);
    if (i < 4) {
      const next = ZONES[HEPTA_SLIDER_KEYS[i + 1]][0];
      assert.equal(next - z1, BAND);
      let prev = i;
      for (let u = z1 + 1; u < next; u++) {
        const s = sOfU(u);
        assert.ok(s > prev && s < i + 1 && stopOf(s) === null, `band u = ${u}: s = ${s}`);
        const nb = neighboursOf(s); assert.equal(nb.a, k); assert.equal(nb.b, HEPTA_SLIDER_KEYS[i + 1]);
        prev = s;
      }
      assert.ok(Math.abs(sOfU(z1 + BAND / 2) - (i + 0.5)) < 1e-12, 'the band\'s middle is half way');
    }
  });
  assert.equal(heptaSliderStopU('regular'), null);
});

test('each zone\'s piece is that solid\'s DICTO Heptahedron, corner to corner (same orientation)', () => {
  HEPTA_SLIDER_KEYS.forEach((k, i) => {
    // hepta.js's D, I and C tetrahedra are negatively oriented as listed; the slider labels every tetrahedron positively (X2 and X3,
    // the two ends of the edge for D and C, swapped where needed: the piece has a mirror plane through O and X1)
    const K = HEPTA_TETRAHEDRON[k], B = orient(K) > 0 ? K : [K[0], K[1], K[3], K[2]], A = heptaTetrahedronAt(i);
    assert.equal(orient(A), 1);
    sameDistances(A, B);
    assert.equal(orient(A), orient(B), `${k}: orientation`);
    sameDistances(pieceAt(i).vertices, heptaPiece(B).vertices);
    assert.deepEqual(pieceAt(i).faces.map((f) => f.length).sort(), [3, 3, 3, 5, 5, 5, 6]);
    // the depth-0 build is the solid's own pieces, exactly
    const b0 = buildAt(k, 0), T = heptaTetrahedra(k);
    assert.equal(b0.length, T.length);
    b0.forEach((p, n) => assert.deepEqual(p.vertices, heptaPiece(T[n]).vertices));
    assert.equal(colourAt(i), HEPTA_COLOURS[k]);
  });
});

test('the morph: its ends are the stops exactly, it moves continuously, and it is one neutral grey', () => {
  for (let i = 0; i < 4; i++) {
    for (const [s, j] of [[i + 1e-9, i], [i + 1 - 1e-9, i + 1]]) {
      const A = heptaTetrahedronAt(s), B = heptaTetrahedronAt(j);
      for (let a = 0; a < 4; a++) for (let b = a + 1; b < 4; b++) assert.ok(Math.abs(norm(sub(A[a], A[b])) - norm(sub(B[a], B[b]))) < 1e-6, `s = ${s}`);
    }
    let last = heptaTetrahedronAt(i);
    for (let f = 0.02; f < 1; f += 0.02) {
      const T = heptaTetrahedronAt(i + f);
      for (let a = 0; a < 4; a++) assert.ok(norm(sub(T[a], last[a])) < 0.25, `continuous at s = ${i + f}`);
      // the volume goes linearly from one stop's to the next's
      const v = (1 - f) * tetVol(HEPTA_TETRAHEDRON[HEPTA_SLIDER_KEYS[i]]) + f * tetVol(HEPTA_TETRAHEDRON[HEPTA_SLIDER_KEYS[i + 1]]);
      assert.ok(Math.abs(tetVol(T) - v) < 1e-9, `volume at s = ${i + f}`);
      last = T;
    }
  }
  const ch = (x, sh) => (x >> sh) & 255;
  assert.ok([16, 8, 0].every((sh) => ch(MORPH_GREY, sh) === ch(MORPH_GREY, 16)), 'grey: equal channels');
  assert.ok(!Object.values(HEPTA_COLOURS).includes(MORPH_GREY), 'grey: no element colour');
  for (let i = 0; i < 4; i++) for (const f of [1e-9, 0.25, 0.5, 0.75, 1 - 1e-9]) assert.equal(colourAt(i + f), MORPH_GREY, `s = ${i + f}`);
});

test('every in-between piece is 8/9 of its tetrahedron and, with its point reflection, fills its parallelepiped', () => {
  for (const s of [0.3, 0.5, 1.5, 2.25, 2.5, 3.5, 3.9]) {
    const T = heptaTetrahedronAt(s), H = heptaPiece(T), R = heptaReflected(T), { a } = heptaCell(T);
    assert.ok(Math.abs(volume(H) - (8 / 9) * tetVol(T)) < 1e-9, `s = ${s}: 8/9`);
    const cell = Math.abs(det(...a));
    assert.ok(Math.abs(volume(H) + volume(R) - cell) < 1e-9, `s = ${s}: halves`);
    const PH = planes(H), PR = planes(R);
    for (let n = 0; n < 2000; n++) {
      const [x, y, z] = [rnd(), rnd(), rnd()], p = T[0].map((o, k) => o + x * a[0][k] + y * a[1][k] + z * a[2][k]);
      assert.ok(!(inside(PH, p, 1e-9) && inside(PR, p, 1e-9)), `s = ${s}: overlap`);
      assert.ok(inside(PH, p, -1e-9) || inside(PR, p, -1e-9), `s = ${s}: uncovered`);
    }
    assert.equal(tilingAt(s).length, 16);
  }
});

test('filled skins (Theorem 7): skin k holds body × (k + 1)² pieces, for every solid and depth shown', () => {
  assert.deepEqual(BODY, { D: 60, I: 20, C: 24, T: 4, O: 8 });
  for (const k of HEPTA_SLIDER_KEYS) for (let d = 0; d <= MAX_DEPTH; d++) {
    const b = buildAt(k, d);
    assert.equal(b.length, buildCount(k, d));
    for (let j = 0; j <= d; j++) {
      const skin = b.filter((p) => p.skin === j);
      assert.equal(skin.length, BODY[k] * (j + 1) ** 2, `${k} depth ${d} skin ${j}`);
      assert.equal(skin.length, skinCount(k, j));
      assert.equal(skin.filter((p) => p.window).length, BODY[k] * (j * (j + 1)) / 2, `${k} skin ${j}: windows d(d+1)/2`);
    }
  }
  assert.deepEqual([0, 1, 2, 3].map((d) => buildCount('D', d)), [60, 300, 840, 1800]);
});

test('Expand\'s deepest depth: D stops at 2 on a small screen, everything else at 3', () => {
  for (const k of HEPTA_SLIDER_KEYS) {
    assert.equal(maxDepthOf(k, false), MAX_DEPTH, `${k}, large screen`);
    assert.equal(maxDepthOf(k, true), k === 'D' ? 2 : MAX_DEPTH, `${k}, small screen`);
  }
  assert.equal(MAX_DEPTH, 3);
  assert.equal(buildCount('D', maxDepthOf('D', true)), 840);
});

test('no two pieces of a depth-1 build overlap (each piece\'s centre and 4000 sampled points)', () => {
  for (const k of HEPTA_SLIDER_KEYS) {
    const b = buildAt(k, 1), P = b.map(planes), all = b.flatMap((p) => p.vertices);
    const lo = [0, 1, 2].map((i) => Math.min(...all.map((v) => v[i]))), hi = [0, 1, 2].map((i) => Math.max(...all.map((v) => v[i])));
    const pts = [...b.map((p) => mean(p.vertices)), ...Array.from({ length: 4000 }, () => lo.map((l, i) => l + rnd() * (hi[i] - l)))];
    for (const p of pts) {
      let n = 0;
      for (const Q of P) if (inside(Q, p, 1e-7)) n++;
      assert.ok(n <= 1, `${k}: a point in ${n} pieces`);
    }
    b.forEach((p, n) => assert.ok(inside(P[n], mean(p.vertices), 1e-7)));
  }
});
