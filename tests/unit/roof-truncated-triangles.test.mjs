// Euclid's roofs · the 20 truncated triangles (DICTO 2026-12-09; src/app/roof-truncated-triangles.js): at h = 1/φ the 20 six-corner
// layers lie in 20 planes, 10 parallel pairs at ±√3/3 across the 10 three-fold axes; each is a truncated triangle (every angle 120°,
// sides 2/φ and 2 alternating, a cube edge among the long sides of 12 of them); the heart between the pairs is a regular icosahedron
// of edge 2/φ² whose face planes are the 20 planes; the small circles have angular radius arccos(1/3); the 60 pit walls of
// Vacuus-Solid (dodecahedron, 5 − 2√5) lie 3 to a plane. Off 1/φ the six corners leave their plane.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { roofVertices } from '../../src/app/euclid-roofs.js';
import { TT_DEFAULTS, ttToggle, ttViewDir, TT_H, TT_AXES, TT_AXIS_COLOURS, centralHexagons, irregularCentralHexagons, ttPlanes, layerSizes, ttLoops, roofedSolid, cubeEdges, dodecaPentagons, pitWalls, heart, smallCircles, flatnessDefect, fiveCubes, hexagonCube, ttAlign, FIVE_AXES, CUBE_SET_COLOURS, kaleidoscopeTriangles } from '../../src/app/roof-truncated-triangles.js';

const PHI = (1 + Math.sqrt(5)) / 2, E = 1e-12;
const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const len = (a) => Math.hypot(...a);
const near = (a, b, tol = 1e-12) => Math.abs(a - b) < tol;
const V = roofVertices(TT_H);

test('the solid at h = 1/φ is the regular dodecahedron: 20 corners on the sphere √3, 30 edges of 2/φ, 12 planar pentagons', () => {
  assert.equal(TT_H, 1 / PHI);
  for (const v of V) assert.ok(near(len(v), Math.sqrt(3)));
  const { edges } = roofedSolid(TT_H);
  assert.equal(edges.length, 30);
  for (const [a, b] of edges) assert.ok(near(len(sub(a, b)), 2 / PHI));
  const F = dodecaPentagons();
  assert.equal(F.length, 12);
  for (const f of F) { assert.equal(f.length, 5); for (let i = 0; i < 5; i++) assert.ok(near(len(sub(f[i], f[(i + 1) % 5])), 2 / PHI)); }
  assert.equal(cubeEdges().length, 12);
});

test('the ten axes are the three-fold axes (corner directions), distinct; ten label colours; layers 1, 3, 6, 6, 3, 1 along each', () => {
  assert.equal(TT_AXES.length, 10); assert.equal(new Set(TT_AXIS_COLOURS).size, 10);
  for (const [k, n] of TT_AXES.entries()) {
    assert.ok(V.some((v) => near(dot(v, n), Math.sqrt(3))), `axis ${k} through a corner`);
    for (let j = 0; j < k; j++) assert.ok(Math.abs(Math.abs(dot(n, TT_AXES[j])) - 1) > 1e-6, `axes ${j}, ${k} distinct`);
    assert.deepEqual(layerSizes(k), [1, 3, 6, 6, 3, 1]);
  }
});

test('20 planes in 10 parallel pairs at ±√3/3; each six corners coplanar, every angle 120°, sides 2/φ and 2 alternating', () => {
  const P = ttPlanes();
  assert.equal(P.length, 20);
  for (let k = 0; k < 10; k++) {
    const [a, b] = [P[2 * k], P[2 * k + 1]];
    assert.ok(a.axis === k && b.axis === k && near(dot(a.normal, b.normal), -1) && near(a.distance, Math.sqrt(3) / 3));
    assert.equal(new Set([...a.corners, ...b.corners]).size, 12, 'a pair shares no corner');
  }
  let edgeKind = 0, diagKind = 0;
  const cubeE = cubeEdges(), key = (p) => p.map((c) => Math.round(c * 1e9)).join();
  const onCubeEdge = (a, b) => cubeE.some(([p, q]) => (key(p) === key(a) && key(q) === key(b)) || (key(p) === key(b) && key(q) === key(a)));
  for (const p of P) {
    assert.equal(p.corners.length, 6);
    const C = p.corners.map((i) => V[i]);
    for (const c of C) assert.ok(near(dot(c, p.normal), p.distance), 'coplanar');
    const sides = C.map((c, i) => len(sub(C[(i + 1) % 6], c)));
    const short = sides.map((s) => near(s, 2 / PHI)), long = sides.map((s) => near(s, 2));
    assert.ok(sides.every((_, i) => short[i] || long[i]), `sides ${sides}`);
    assert.ok(short.every((s, i) => s !== short[(i + 1) % 6]), 'short and long alternate');
    for (let i = 0; i < 6; i++) {
      const u = sub(C[(i + 5) % 6], C[i]), w = sub(C[(i + 1) % 6], C[i]);
      assert.ok(near(dot(u, w) / (len(u) * len(w)), -0.5, 1e-12), 'angle 120°');
    }
    const cubeSides = C.filter((c, i) => onCubeEdge(c, C[(i + 1) % 6])).length;
    if (p.cubeCorners === 2) { edgeKind++; assert.equal(cubeSides, 1, 'one cube edge (length 2) as a long side'); }
    else { diagKind++; assert.equal(p.cubeCorners, 3); assert.equal(cubeSides, 0); }
  }
  assert.deepEqual([edgeKind, diagKind], [12, 8]);
  // every corner on 6 planes
  for (let i = 0; i < 20; i++) assert.equal(P.filter((p) => p.corners.includes(i)).length, 6);
});

test('off h = 1/φ the six corners leave their plane; the diagonal ones by |1 − h − h²|/(2√3)', () => {
  assert.ok(Math.max(...ttLoops(TT_H).map((l) => l.defect)) < 1e-12);
  for (const h of [0.2, 0.4, 0.5, 0.6, 0.65, 0.8, 0.95]) {
    const L = ttLoops(h), P = ttPlanes();
    L.forEach((l, i) => {
      assert.ok(l.defect > 1e-6, `h ${h}, plane ${i}: not flat`);
      if (P[i].cubeCorners === 3) assert.ok(near(l.defect, Math.abs(1 - h - h * h) / (2 * Math.sqrt(3)), 1e-9), `h ${h}: diagonal defect ${l.defect}`);
    });
  }
  // a control: a flat hexagon reads 0
  assert.ok(flatnessDefect([[1, 0, 2], [0, 1, 2], [-1, 0, 2], [0, -1, 2], [0.5, 0.5, 2], [-0.3, 0.2, 2]]) < E);
});

test('the heart: a regular icosahedron of edge 2/φ², corners the 12 pit tips, one face in each of the 20 planes', () => {
  const H = heart();
  assert.equal(H.corners.length, 12);
  const r = len(H.corners[0]);
  for (const c of H.corners) assert.ok(near(len(c), r) && near(r, Math.sqrt(5 - 2 * Math.sqrt(5))));
  assert.equal(H.edges.length, 30);
  for (const c of H.corners) assert.equal(H.edges.filter(([a, b]) => a === c || b === c).length, 5);
  assert.equal(H.faces.length, 20);
  for (const f of H.faces) {
    assert.equal(f.polygon.length, 3);
    for (let i = 0; i < 3; i++) assert.ok(near(len(sub(f.polygon[i], f.polygon[(i + 1) % 3])), 2 / PHI ** 2));
  }
});

test('small circles of angular radius arccos(1/3) on the circumsphere √3; the pit walls 3 to a plane, every one in a plane', () => {
  for (const c of smallCircles(24)) for (const q of c.points) {
    assert.ok(near(len(q), Math.sqrt(3)));
    assert.ok(near(dot(q, ttPlanes()[c.plane].normal) / len(q), 1 / 3), 'cos of the angular radius 1/3');
  }
  const { walls } = pitWalls();
  assert.equal(walls.length, 60);
  for (const w of walls) assert.ok(w.plane >= 0);
  for (let p = 0; p < 20; p++) assert.equal(walls.filter((w) => w.plane === p).length, 3);
});

const angles = (P) => P.map((p, i) => { const u = sub(P[(i + 5) % 6], p), w = sub(P[(i + 1) % 6], p); return Math.acos(dot(u, w) / (len(u) * len(w))) * 180 / Math.PI; });
test('the 10 regular central hexagons: through the centre across each three-fold axis, side φ, every angle 120°, no corner on the plane, midway between the pair', () => {
  const H = centralHexagons(), P = ttPlanes();
  assert.equal(H.length, 10);
  for (const { axis, points } of H) {
    assert.equal(points.length, 6);
    const n = TT_AXES[axis];
    for (const q of points) assert.ok(near(dot(q, n), 0), 'through the centre, across the axis');
    for (let i = 0; i < 6; i++) assert.ok(near(len(sub(points[(i + 1) % 6], points[i])), PHI), 'side φ');
    for (const a of angles(points)) assert.ok(near(a, 120, 1e-9), `angle ${a}`);
    for (const v of V) assert.ok(Math.abs(dot(v, n)) > 0.1, 'no corner on the plane');
    // midway between the axis's pair of truncated triangles (at ±√3/3)
    const [a, b] = P.filter((p) => p.axis === axis);
    assert.ok(near(a.distance - b.distance, 0) && near(dot(a.normal, n) * a.distance + dot(b.normal, n) * b.distance, 0));
  }
});

test('the 45 irregular central hexagons: 4 corners + 2 edge points; 15 mirror planes (angles 121.72°, 116.57°), 30 with two opposite pentagon diagonals (113.61°, 132.79°)', () => {
  const H = irregularCentralHexagons();
  assert.equal(H.length, 45);
  const kinds = { mirror: 0, diagonal: 0 };
  for (const h of H) {
    kinds[h.kind]++;
    assert.equal(h.points.filter((q) => V.some((v) => len(sub(v, q)) < 1e-9)).length, 4);
    const A = [...new Set(angles(h.points).map((a) => a.toFixed(2)))].sort();
    assert.deepEqual(A, h.kind === 'mirror' ? ['116.57', '121.72'] : ['113.61', '132.79']);
    // by their sides (cube edge 2): mirror 4 long √((5 + √5)/2) + 2 short 2/φ; diagonal 2 long 2 + 4 short √((7 − √5)/2)
    const S = h.points.map((q, i) => len(sub(h.points[(i + 1) % 6], q)));
    const [long, short, nl] = h.kind === 'mirror' ? [Math.sqrt((5 + Math.sqrt(5)) / 2), 2 / PHI, 4] : [2, Math.sqrt((7 - Math.sqrt(5)) / 2), 2];
    assert.equal(S.filter((x) => near(x, long, 1e-9)).length, nl, `${h.kind}: ${nl} long`);
    assert.equal(S.filter((x) => near(x, short, 1e-9)).length, 6 - nl, `${h.kind}: ${6 - nl} short`);
  }
  assert.deepEqual(kinds, { mirror: 15, diagonal: 30 });
});

test('the view: one pair + the heart by default; one at a time in each group, Combine keeps two; stack and along exclusive', () => {
  const v = { ...TT_DEFAULTS }, order = [];
  assert.deepEqual([v.ttPair, v.ttTri, v.ttHeart, v.ttCube, v.ttRegular, v.ttMirror, v.ttDiagonal, v.ttCircles, v.ttWalls, v.ttStack], [0, true, true, false, false, false, false, false, false, false]);
  ttToggle(v, 'ttRegular', order);
  assert.ok(v.ttRegular && !v.ttTri, 'a hexagon kind turns the others off');
  ttToggle(v, 'ttCircles', order);
  assert.ok(v.ttCircles && !v.ttHeart && v.ttRegular, 'heart, circles, walls: one at a time, beside the chosen kind');
  ttToggle(v, 'ttCombine', order); ttToggle(v, 'ttMirror', order);
  assert.ok(v.ttRegular && v.ttMirror, 'Combine adds a second');
  ttToggle(v, 'ttDiagonal', order);
  assert.ok(v.ttMirror && v.ttDiagonal && !v.ttRegular, 'Combine keeps the last two');
  ttToggle(v, 'ttCombine', order);
  assert.ok(v.ttDiagonal && !v.ttMirror && !v.ttRegular, 'Combine off: the last one stays');
  ttToggle(v, 'ttAlong', order); ttToggle(v, 'ttStack', order);
  assert.ok(v.ttStack && !v.ttAlong);
  // the stack is drawn with its axis upright and seen a little from above
  const d = ttViewDir('stack');
  assert.ok(near(len(d), 1) && d[1] > 0.2 && d[1] < 0.5);
});

// the hexagons by cube (DICTO 2026-12-09: "less noisy"); study k-research studies/2026-12-09-frustruus-cube-dodeca (tension.py)
const reflect = (p, n) => { const k = 2 * dot(p, n); return p.map((x, i) => x - k * n[i]); };
const keepsSet = (P, n) => P.every((p) => P.some((q) => len(sub(reflect(p, n), q)) < 1e-9));

test('the five cubes in the dodecahedron: 8 corners each, edge 2, every corner on exactly two; cube 1 = Euclid\'s (±1, ±1, ±1)', () => {
  const C = fiveCubes();
  assert.equal(C.length, 5);
  for (const c of C) {
    assert.equal(c.corners.length, 8); assert.equal(c.edges.length, 12); assert.equal(c.faceNormals.length, 3); assert.equal(c.diagonalNormals.length, 6);
    for (const p of c.corners) assert.ok(V.some((v) => len(sub(v, p)) < 1e-9));
    for (const [a, b] of c.edges) assert.ok(near(len(sub(a, b)), 2, 1e-9));
  }
  for (const v of V) assert.equal(C.filter((c) => c.corners.some((p) => len(sub(v, p)) < 1e-9)).length, 2);
  for (const p of C[0].corners) assert.ok(p.every((x) => near(Math.abs(x), 1, 1e-12)));
  // muted label colours, none a solid's app colour (D violet, I blue, C green, T red, O yellow)
  assert.equal(new Set(CUBE_SET_COLOURS).size, 5);
});

test('the 30 diagonal hexagons = 5 × 6, the diagonal mirror planes of the five cubes; the 15 mirror hexagons = 5 × 3, their face-parallel mirrors', () => {
  const H = irregularCentralHexagons(), C = fiveCubes();
  const tally = { mirror: [0, 0, 0, 0, 0], diagonal: [0, 0, 0, 0, 0] };
  for (const x of H) {
    const c = hexagonCube(x);
    assert.ok(c >= 0, `${x.kind} hexagon without a cube`);
    tally[x.kind][c]++;
    // the hexagon's plane is a mirror of its cube; a diagonal one is not a mirror of the dodecahedron, a mirror one is
    assert.ok(keepsSet(C[c].corners, x.normal), 'a mirror of its cube');
    assert.equal(keepsSet(V, x.normal), x.kind === 'mirror', `${x.kind}: mirror of the dodecahedron? ${x.kind === 'mirror'}`);
    // exactly one cube has it as a mirror of this type
    assert.equal(C.filter((k) => (x.kind === 'diagonal' ? k.diagonalNormals : k.faceNormals).some((n) => near(Math.abs(dot(n, x.normal)), 1, 1e-9))).length, 1);
  }
  assert.deepEqual(tally, { mirror: [3, 3, 3, 3, 3], diagonal: [6, 6, 6, 6, 6] });
  // and every one of each cube's 6 diagonal and 3 face-parallel mirrors is one of the hexagons
  for (const c of C) {
    for (const n of c.diagonalNormals) assert.ok(H.some((x) => x.kind === 'diagonal' && near(Math.abs(dot(n, x.normal)), 1, 1e-9)));
    for (const n of c.faceNormals) assert.ok(H.some((x) => x.kind === 'mirror' && near(Math.abs(dot(n, x.normal)), 1, 1e-9)));
  }
});

test('Align: the edge-on counts of each kind along each candidate direction; the best direction is used', () => {
  const H = irregularCentralHexagons();
  const set = (kind, cube) => H.filter((x) => x.kind === kind && (cube === 'all' || hexagonCube(x) === cube));
  const expect = {
    diagonal: { one: [{ edge: 2, three: 3, five: 0, faceDiag: 1 }, 'three', 3, 6], all: [{ edge: 2, three: 6, five: 0, faceDiag: 1 }, 'three', 6, 30] },
    mirror: { one: [{ edge: 2, three: 0, five: 1, faceDiag: 1 }, 'edge', 2, 3], all: [{ edge: 2, three: 3, five: 5, faceDiag: 1 }, 'five', 5, 15] },
  };
  for (const kind of ['diagonal', 'mirror']) {
    for (let c = 0; c < 5; c++) { const a = ttAlign(set(kind, c), c), [counts, family, count, of] = expect[kind].one; assert.deepEqual([a.counts, a.family, a.count, a.of], [counts, family, count, of], `${kind} cube ${c + 1}`); }
    const a = ttAlign(set(kind, 'all'), 'all'), [counts, family, count, of] = expect[kind].all;
    assert.deepEqual([a.counts, a.family, a.count, a.of], [counts, family, count, of], `${kind} all five`);
    // edge-on: the direction lies in exactly count of the planes
    assert.equal(set(kind, 'all').filter((x) => near(dot(x.normal, a.dir), 0, 1e-9)).length, count);
  }
  assert.equal(FIVE_AXES.length, 6);
  // defaults and exclusions: cube 1, Align off; Align excludes the stack and the axis view
  const v = { ...TT_DEFAULTS };
  assert.deepEqual([v.ttCubeSet, v.ttAlign], [0, false]);
  ttToggle(v, 'ttAlong'); ttToggle(v, 'ttAlign');
  assert.ok(v.ttAlign && !v.ttAlong && !v.ttStack);
  ttToggle(v, 'ttStack');
  assert.ok(v.ttStack && !v.ttAlign);
});

test('the kaleidoscope: 120 triangles, 10 per pentagon, all congruent (sides R, r, 1/φ of the pentagon of side 2/φ), their sides in the 15 mirror planes', () => {
  const K = kaleidoscopeTriangles(), M = irregularCentralHexagons().filter((x) => x.kind === 'mirror').map((x) => x.normal);
  assert.equal(K.length, 120);
  const perFace = Array(12).fill(0); for (const k of K) perFace[k.face]++;
  assert.deepEqual(perFace, Array(12).fill(10));
  // pentagon of side s = 2/φ: circumradius s/(2 sin 36°), inradius s/(2 tan 36°), half side 1/φ; right angle at the midpoint
  const s = 2 / PHI, a36 = Math.PI / 5, want = [1 / PHI, s / (2 * Math.tan(a36)), s / (2 * Math.sin(a36))];
  for (const { polygon: [c, v, m] } of K) {
    const got = [len(sub(v, m)), len(sub(c, m)), len(sub(c, v))];
    got.forEach((x, i) => assert.ok(near(x, want[i], 1e-12), `side ${i}: ${x} vs ${want[i]}`));
    assert.ok(near(dot(sub(c, m), sub(v, m)), 0, 1e-12), 'right angle at the edge midpoint');
    // centre–corner and centre–midpoint lie in mirror planes through the centre of the solid
    for (const p of [v, m]) assert.ok(M.some((n) => near(dot(n, c), 0, 1e-12) && near(dot(n, p), 0, 1e-12)), 'a side in a mirror plane');
  }
  // the five-fold axes are the pentagons' centre directions; Align on all 15 mirror hexagons: a five-fold axis, 5 planes edge-on
  const F = dodecaPentagons().map((f) => { const c = f.reduce((q, p) => q.map((x, i) => x + p[i] / 5), [0, 0, 0]); return c.map((x) => x / len(c)); });
  for (const a of FIVE_AXES) assert.equal(F.filter((c) => near(Math.abs(dot(a, c)), 1, 1e-12)).length, 2);
});
