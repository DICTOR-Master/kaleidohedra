// Penta-die ↔ Goldberg GP(2,1) (DICTO 2026-12-05): the live geometry of src/app/penta-gp-geometry.js against the study
// 2026-12-06-penta-die-goldberg-morph: the frame and the 12 five-fold normals; the parameters and all 140 labelled corners at the
// study's 21 samples t = −1, −0.9, …, 1 (to 1e-9); the Penta-die at t = 0 (110 corners, matching the study's die); counts (72 faces;
// 110 corners and 180 edges at t = 0, 140 and 210 otherwise; 30 four-face corners at t = 0 only); convexity (every corner on or inside
// every plane); the mirror symmetry P(−t) = σ P(t); the canonical end (all 210 edges tangent to the unit sphere); the layer (levels
// nested, 60 Scutoid-Frusta + 12 frusta, volumes as the study at t = ±1); and negative controls (without the sign change of eps for
// t < 0 the samples are missed; with the other hand's corner triples the corners leave the solid).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { ROT, D, DPERP, MIRROR, PENT, paramsAt, normalsAt, pentaGpAt, handOf, edgesOf, fourFaceCorners, reflect, pentaGpLayer, volumeOf,
  pentaGpPreviewEdges } from '../../src/app/penta-gp-geometry.js';

const S = JSON.parse(readFileSync(new URL('./penta-gp-samples.json', import.meta.url), 'utf8'));
const dist = (a, b) => Math.hypot(...a.map((x, k) => x - b[k]));
const maxDiff = (A, B) => Math.max(...A.map((a, i) => dist(a, B[i])));
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
// every corner on or inside every plane (margin), and on its own three planes
const insideAll = (P, tol = 1e-12) => P.labelled.every((v) => P.normals.every((n, i) => dot(n, v) <= P.depths[i] + tol));

test('the frame: the 60 rotations are a group of rotations; D, D⊥, m and the 12 five-fold normals as the study', () => {
  assert.equal(ROT.length, 60);
  for (const g of ROT) {
    for (let r = 0; r < 3; r++) for (let c = 0; c < 3; c++) assert.ok(Math.abs(dot(g[r], g[c]) - (r === c ? 1 : 0)) < 1e-15);
    const det = dot(g[0], [g[1][1] * g[2][2] - g[1][2] * g[2][1], g[1][2] * g[2][0] - g[1][0] * g[2][2], g[1][0] * g[2][1] - g[1][1] * g[2][0]]);
    assert.ok(Math.abs(det - 1) < 1e-15);
  }
  assert.ok(dist(D, S.frame.D) < 1e-15 && dist(DPERP, S.frame.Dperp) < 1e-15 && dist(MIRROR, S.frame.m) < 1e-15);
  assert.equal(PENT.length, 12);
  PENT.forEach((p, i) => assert.ok(dist(p, S.frame.pentagon_normals[i]) < 1e-15));
});

test('the parameters and all 140 corners at the 21 samples agree with the study to 1e-9 (computed live by plane intersection)', () => {
  assert.equal(S.samples.length, 21);
  let worst = 0;
  for (const s of S.samples) {
    paramsAt(s.t).forEach((x, k) => assert.ok(Math.abs(x - s.params[k]) < 1e-12, `t = ${s.t} parameter ${k}`));
    const P = pentaGpAt(s.t);
    assert.equal(P.labelled.length, 140);
    worst = Math.max(worst, maxDiff(P.labelled, s.vertices));
  }
  assert.ok(worst < 1e-9, `worst ${worst}`);
});

test('the Penta-die at t = 0: 110 corners, 72 pentagons, the same corners as the study\'s die', () => {
  const P = pentaGpAt(0);
  assert.equal(P.corners.length, 110);
  assert.equal(P.faces.length, 72);
  assert.ok(P.faces.every((f) => f.length === 5));
  assert.equal(S.die.vertices.length, 110);
  for (const v of S.die.vertices) assert.ok(P.corners.some((c) => dist(c, v) < 1e-9));
});

test('counts: 72 faces; 110 corners and 180 edges at t = 0, 140 and 210 at every other t; 30 four-face corners at t = 0 only', () => {
  for (const t of [-1, -0.75, -0.5, -0.2, -0.01, -0.001, 0, 0.001, 0.01, 0.2, 0.5, 0.75, 1]) {
    const P = pentaGpAt(t), E = edgesOf(P.faces);
    assert.equal(P.faces.length, 72);
    assert.equal(P.corners.length, t === 0 ? 110 : 140, `t = ${t}`);
    assert.equal(E.length, t === 0 ? 180 : 210, `t = ${t}`);
    assert.equal(P.corners.length - E.length + P.faces.length, 2);
    assert.equal(fourFaceCorners(P).length, t === 0 ? 30 : 0);
    assert.equal(P.newEdges.length, 30);
    const sizes = P.faces.map((f) => f.length);
    assert.ok(sizes.slice(0, 12).every((n) => n === 5) && sizes.slice(12).every((n) => n === (t === 0 ? 5 : 6)));
    assert.ok(insideAll(P), `t = ${t}: convex (every corner inside every plane)`);
    if (t !== 0) for (const [a, b] of P.newEdges) assert.ok(dist(P.labelled[a], P.labelled[b]) > 1e-6);
  }
});

test('mirror symmetry: the solid at −t is the reflection of the solid at t in the mirror of the arc D–I', () => {
  for (const t of [0.1, 0.3, 0.5, 0.7, 1]) {
    const A = pentaGpAt(t).corners.map(reflect), B = pentaGpAt(-t).corners;
    assert.equal(A.length, B.length);
    for (const a of A) assert.ok(B.some((b) => dist(a, b) < 1e-12), `t = ${t}`);
  }
});

test('the canonical end (t = ±1): every one of the 210 edges is tangent to the unit sphere', () => {
  for (const t of [1, -1]) {
    const P = pentaGpAt(t);
    for (const [a, b] of edgesOf(P.faces)) {
      const A = P.corners[a], B = P.corners[b], u = B.map((x, k) => x - A[k]);
      const lam = -dot(A, u) / dot(u, u), x = A.map((y, k) => y + lam * u[k]);
      assert.ok(Math.abs(Math.hypot(...x) - 1) < 1e-12 && lam > 0 && lam < 1);
    }
  }
});

test('the layer: levels nested, 60 Scutoid-Frusta and 12 frusta, closed cells; volumes as the study at t = ±1', () => {
  for (const t of [1, -1]) {
    const cells = pentaGpLayer(t);
    assert.equal(cells.length, 72);
    assert.equal(cells.filter((c) => c.kind === 'scutoidFrustum' && c.inner === 5 && c.outer === 6).length, 60);
    assert.equal(cells.filter((c) => c.kind === 'frustum' && c.face < 12 && c.inner === 5 && c.outer === 5).length, 12);
    const vols = cells.map((c) => volumeOf(c.tris));
    for (const v of vols.slice(12)) assert.ok(Math.abs(v - 0.1758561029) < 1e-9);
    for (const v of vols.slice(0, 12)) assert.ok(Math.abs(v - 0.1344355354) < 1e-9);
    assert.ok(Math.abs(vols.reduce((a, b) => a + b, 0) - 12.164592597767) < 1e-9);
  }
  for (const t of [0, 0.25, -0.5, 0.8]) {
    const cells = pentaGpLayer(t), vols = cells.map((c) => volumeOf(c.tris));
    assert.ok(vols.every((v) => v > 0), `t = ${t}: every cell has positive volume`);
    // each level strictly inside the next
    for (let k = 0; k < 10; k++) {
      const a = pentaGpAt((t * k) / 10, { hand: handOf(t), r: 1 + 0.06 * k }), b = pentaGpAt((t * (k + 1)) / 10, { hand: handOf(t), r: 1 + 0.06 * (k + 1) });
      assert.ok(a.labelled.every((v) => b.normals.every((n, i) => dot(n, v) < b.depths[i] - 1e-6)), `t = ${t}, level ${k}`);
    }
    // each cell's boundary closed and consistently oriented: every directed edge once, its reverse once
    for (const c of cells) {
      const key = (p) => p.map((x) => (Math.abs(x) < 5e-10 ? 0 : x).toFixed(8)).join(','), E = new Map();
      for (const [a, b, d] of c.tris) for (const [x, y] of [[a, b], [b, d], [d, a]]) { const k = `${key(x)}|${key(y)}`; E.set(k, (E.get(k) ?? 0) + 1); }
      for (const [k, n] of E) { const [x, y] = k.split('|'); assert.ok(n === 1 && E.get(`${y}|${x}`) === 1); }
    }
  }
  assert.ok(pentaGpLayer(0).every((c) => c.kind === 'frustum'));
  // the orange marks: each Scutoid-Frustum carries one new edge outside (its corner on the Penta-die inside), the frusta none
  const cells = pentaGpLayer(0.6);
  assert.ok(cells.every((c) => c.marks.length === (c.face < 12 ? 0 : 1)));
  for (const c of cells.slice(12)) assert.ok(dist(...c.marks[0].outer) > 1e-3);
});

test('negative controls: no sign change of eps for t < 0 misses the samples; the other hand\'s triples leave the solid', () => {
  const s = S.samples.find((x) => x.t === -0.5), p = paramsAt(0.5), N = normalsAt(p[0], p[1]);   // eps of the wrong sign
  const H = N.map((_, i) => (i < 12 ? p[2] : p[3]));
  const wrong = handOf(-0.5).triples.map(([i, j, k]) => {
    const M = [N[i], N[j], N[k]], h = [H[i], H[j], H[k]];
    const det = (A) => A[0][0] * (A[1][1] * A[2][2] - A[1][2] * A[2][1]) - A[0][1] * (A[1][0] * A[2][2] - A[1][2] * A[2][0]) + A[0][2] * (A[1][0] * A[2][1] - A[1][1] * A[2][0]);
    const d = det(M);
    return [0, 1, 2].map((c) => det(M.map((row, r) => row.map((x, q) => (q === c ? h[r] : x)))) / d);
  });
  assert.ok(maxDiff(wrong, s.vertices) > 1e-3);
  const P = pentaGpAt(0.5, { hand: handOf(-0.5) });
  assert.ok(!insideAll(P, 1e-9));
});

test('the family card preview: the 210 edges of the solid at t = 1/2', () => {
  assert.equal(pentaGpPreviewEdges().length, 210);
});
