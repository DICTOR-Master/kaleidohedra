// The Heptahedron Slider (DICTO 2026-12-03): the slider's geometry (src/app/hepta-slider-geometry.js), checked independently of how
// it was built: the angle at the edge from the faces' normals, the stops' pieces matched corner to corner with the solids' own
// centre-to-face pyramids (krp-core hepta.js), the bodies' volumes against the solids', and the 16-piece block filled point by point.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { HEPTA_SLIDER_STOPS, Q_REGULAR, STOP_U, qOfU, stopOf, thetaOf, deltaOf, heptaTetrahedronAt, pieceAt, bodyAt, tilingAt } from '../../src/app/hepta-slider-geometry.js';
import { heptaTetrahedra, heptaCell } from '../../src/krp-core/src/polyhedra/hepta.js';

const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = (a) => Math.hypot(...a);
const mean = (P) => P.reduce((s, p) => s.map((x, i) => x + p[i] / P.length), [0, 0, 0]);
const near = (a, b, tol = 1e-9) => Math.abs(a - b) <= tol;
const deg = (r) => (r * 180) / Math.PI;
const IN_BETWEEN = [2.6, 3.5, 4.37, 4.9, 5.05, 5.5];

function volume({ vertices: V, faces: F }) {
  const c = mean(V);
  let v = 0;
  for (const f of F) for (let i = 1; i + 1 < f.length; i++) v += Math.abs(dot(sub(V[f[0]], c), cross(sub(V[f[i]], c), sub(V[f[i + 1]], c)))) / 6;
  return v;
}
// the planes of a convex piece, normals outward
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
const gram = (T) => [1, 2, 3].map((i) => [1, 2, 3].map((j) => dot(sub(T[i], T[0]), sub(T[j], T[0]))));

test('θ at the stops: arccos(−1/3), 90°, arccos(1/√5), 60°', () => {
  assert.ok(near(thetaOf(3), Math.acos(-1 / 3), 1e-12));
  assert.ok(near(thetaOf(4), Math.PI / 2, 1e-12));
  assert.ok(near(thetaOf(5), Math.acos(1 / Math.sqrt(5)), 1e-12));
  assert.ok(near(thetaOf(Q_REGULAR), Math.PI / 3, 1e-12));
  assert.ok(near(Q_REGULAR, 5.1043, 1e-4));
});

test('the slider: stops at their own positions, even between, ends 2.3 and 5.8', () => {
  for (const s of HEPTA_SLIDER_STOPS) { assert.equal(qOfU(STOP_U[s.key]), s.q); assert.equal(stopOf(qOfU(STOP_U[s.key])), s); }
  assert.equal(qOfU(0), 2.3); assert.equal(qOfU(1000), 5.8);
  assert.equal(stopOf(qOfU(500)), null);
  for (let u = 1; u <= 1000; u++) assert.ok(qOfU(u) > qOfU(u - 1), `increasing at ${u}`);
});

test('the tetrahedron at q: equal edges from O, equal angles θ, dihedral angle along O–X1 = 360°/q (from the face normals)', () => {
  for (const q of [...HEPTA_SLIDER_STOPS.map((s) => s.q), ...IN_BETWEEN]) {
    const T = heptaTetrahedronAt(q), [O, X1, X2, X3] = T;
    const L = norm(X1);
    for (const X of [X2, X3]) assert.ok(near(norm(X), L, 1e-12));
    for (const [A, B] of [[X1, X2], [X2, X3], [X3, X1]]) { assert.ok(near(Math.acos(dot(A, B) / L / L), thetaOf(q), 1e-9)); assert.ok(near(norm(sub(A, B)), 3, 1e-9)); }
    const n2 = cross(sub(X1, O), sub(X2, O)), n3 = cross(sub(X1, O), sub(X3, O));
    const dihedral = Math.acos(dot(n2, n3) / norm(n2) / norm(n3));
    assert.ok(near(dihedral, deltaOf(q), 1e-9), `q ${q}: dihedral ${deg(dihedral)}° vs ${360 / q}°`);
  }
});

test('the piece: 10 corners, 7 faces (3 triangles, 3 pentagons, 1 regular hexagon of edge 1), 8/9 of its tetrahedron', () => {
  for (const q of [...HEPTA_SLIDER_STOPS.map((s) => s.q), ...IN_BETWEEN]) {
    const H = pieceAt(q), T = heptaTetrahedronAt(q);
    assert.equal(H.vertices.length, 10);
    assert.deepEqual(H.faces.map((f) => f.length).sort(), [3, 3, 3, 5, 5, 5, 6]);
    const hex = H.faces.find((f) => f.length === 6);
    hex.forEach((k, i) => assert.ok(near(norm(sub(H.vertices[k], H.vertices[hex[(i + 1) % 6]])), 1, 1e-9)));
    const tet = Math.abs(dot(sub(T[1], T[0]), cross(sub(T[2], T[0]), sub(T[3], T[0])))) / 6;
    assert.ok(near(volume(H), (8 / 9) * tet, 1e-9));
  }
});

test('the stops close: every piece of the body matches the slider piece corner to corner; 4, 8, 20 pieces; volumes add to the solid', () => {
  const PHI = (1 + Math.sqrt(5)) / 2, e = 3;
  const SOLID_VOLUME = { T: e ** 3 / (6 * Math.SQRT2), O: (Math.SQRT2 / 3) * e ** 3, I: ((5 * (3 + Math.sqrt(5))) / 12) * e ** 3 };
  for (const s of HEPTA_SLIDER_STOPS.filter((x) => x.key !== 'regular')) {
    const G = gram(heptaTetrahedronAt(s.q)), Ts = heptaTetrahedra(s.key);
    assert.equal(Ts.length, s.pieces);
    for (const T of Ts) gram(T).forEach((row, i) => row.forEach((x, j) => assert.ok(near(x, G[i][j], 1e-9), `${s.key}: corner ${i},${j}`)));
    const tets = Ts.reduce((v, T) => v + Math.abs(dot(sub(T[1], T[0]), cross(sub(T[2], T[0]), sub(T[3], T[0])))) / 6, 0);
    assert.ok(near(tets, SOLID_VOLUME[s.key], 1e-9), `${s.key}: the pyramids make the solid`);
    const b = bodyAt(s.q);
    assert.equal(b.pieces.length, s.pieces); assert.equal(b.gap, null); assert.equal(b.closed, true);
    assert.ok(near(b.pieces.reduce((v, p) => v + volume(p), 0), (8 / 9) * SOLID_VOLUME[s.key], 1e-9));
  }
  // negative control: the octahedron's pyramid does not match the icosahedron's piece
  const G5 = gram(heptaTetrahedronAt(5)), G4 = gram(heptaTetrahedra('O')[0]);
  assert.ok(!near(G4[0][1], G5[0][1], 1e-3));
  assert.ok(near(PHI, 1.618033988749895, 1e-15));
});

test('between the stops (and at the regular piece): floor(q) pieces face to face round the edge, the gap 360° − floor(q)·δ', () => {
  for (const q of [...IN_BETWEEN, Q_REGULAR]) {
    const b = bodyAt(q), n = Math.floor(q);
    assert.equal(b.pieces.length, n); assert.equal(b.closed, false);
    assert.ok(near(b.gapDeg, 360 - (n * 360) / q, 1e-9));
    // piece k + 1's pentagon through X1 and X2 lies on piece k's pentagon through X1 and X3: the same five corners
    const key = (p) => p.map((x) => (Math.round(x * 1e6) + 0).toString()).join(',');
    for (let k = 0; k + 1 < n; k++) {
      const A = b.pieces[k].vertices, B = b.pieces[k + 1].vertices;
      const facX3 = [0, 1, 3, 8, 7].map((i) => key(A[i])).sort(), facX2 = [0, 1, 2, 5, 4].map((i) => key(B[i])).sort();
      assert.deepEqual(facX2, facX3, `q ${q}: pieces ${k}, ${k + 1} face to face`);
    }
    assert.ok(b.gap.vertices.length > 0);
  }
  assert.ok(near(bodyAt(Q_REGULAR).gapDeg, 360 - 5 * deg(Math.acos(1 / 3)), 1e-9));
});

test('the block fills at every value: 16 pieces, each point of the 2 × 2 × 2 parallelepipeds in exactly one', () => {
  for (const q of [...HEPTA_SLIDER_STOPS.map((s) => s.q), ...IN_BETWEEN]) {
    const B = tilingAt(q), { a } = heptaCell(heptaTetrahedronAt(q));
    assert.equal(B.length, 16);
    const cell = Math.abs(dot(a[0], cross(a[1], a[2])));
    assert.ok(near(B.reduce((v, p) => v + volume(p), 0), 8 * cell, 1e-9), `q ${q}: volumes`);
    const P = B.map(planes);
    let seed = 12345; const rnd = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);
    for (let n = 0; n < 1500; n++) {
      const s = [2 * rnd(), 2 * rnd(), 2 * rnd()], p = [0, 1, 2].map((k) => s[0] * a[0][k] + s[1] * a[1][k] + s[2] * a[2][k]);
      const inn = P.filter((pl) => inside(pl, p, -1e-9)).length, strict = P.filter((pl) => inside(pl, p, 1e-9)).length;
      assert.ok(inn >= 1, `q ${q}: a point in no piece`); assert.ok(strict <= 1, `q ${q}: a point in two pieces`);
    }
  }
});
