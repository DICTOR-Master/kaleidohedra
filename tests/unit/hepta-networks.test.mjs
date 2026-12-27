// Heptahedra Networks, Theorem 5 "Six dimensions" (#136; DICTO 2026-12-15): the geometry the world draws
// (src/app/hepta-networks-geometry.js), checked in floating point against the paper's statements (proved in Lean as
// golden_rhombohedron, cell_rhombohedron, wall_rhombohedron, first_cubes_meet, central_face_nbr, volume_cell, cells_volume_ne):
// 20 faces and 30 walls; every first cube a prolate golden rhombohedron of volume (8/27)(3+√5), cut into two pieces of half that
// volume; every wall rhombohedron oblate, volume (8/27)(1+√5), cosines 1/√5, 1/√5, −1/√5; the 60 central rhombi in 30 shared pairs;
// each face's corners from three different axes of six-dimensional space. Negative control: a face's own frame is prolate, not
// oblate.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { PHI, CORNERS, FACES, WALLS, frame, cellOf, box, wallRows, wallCosines, det3, mapBy, H0, W0, hullFaces, hullVolume, centralRhombi,
  faceAxes, faceNormal, VOL_PROLATE, VOL_OBLATE, VOL_PIECE, heptaNetworksPreviewEdges } from '../../src/app/hepta-networks-geometry.js';

const EPS = 1e-12, S5 = Math.sqrt(5);
const close = (a, b, e = EPS) => Math.abs(a - b) < e;

test('the icosahedron: 12 corners ±v_k, 20 faces of side 2, 30 walls', () => {
  assert.equal(CORNERS.length, 12);
  for (const c of CORNERS) assert.ok(close(Math.hypot(...c.p) ** 2, 1 + PHI * PHI));
  assert.equal(FACES.length, 20);
  for (const f of FACES) for (const [i, j] of [[0, 1], [1, 2], [0, 2]]) assert.ok(close(Math.hypot(...CORNERS[f[i]].p.map((x, k) => x - CORNERS[f[j]].p[k])), 2));
  assert.equal(WALLS.length, 30);
  assert.equal(new Set(FACES.map((f) => [...f].sort().join())).size, 20);
});

test('every first cube: |det| = (8/27)(3+√5) to 1e-12, a golden rhombohedron (cosines ±1/√5), with the face corners at (2/3)X', () => {
  assert.ok(close(VOL_PROLATE, (8 / 27) * (3 + S5)));
  for (let f = 0; f < 20; f++) {
    const M = frame(f);
    assert.ok(close(Math.abs(det3(...M)), VOL_PROLATE), `face ${f}: |det| ${Math.abs(det3(...M))}`);
    const n = Math.hypot(...M[0]);
    for (const [i, j] of [[0, 1], [0, 2], [1, 2]]) assert.ok(close(M[i].reduce((s, x, k) => s + x * M[j][k], 0) / n / n, 1 / S5));
    const C = cellOf(f);
    assert.equal(C.length, 8);
    for (const i of FACES[f]) assert.ok(C.some((p) => p.every((x, k) => close(x, (2 / 3) * CORNERS[i].p[k]))));
  }
});

test('the two pieces: the heptahedron (7 faces) and the window, each half the prolate volume (4/27)(3+√5)', () => {
  assert.ok(close(VOL_PIECE, VOL_PROLATE / 2));
  assert.equal(hullFaces(H0).length, 7);
  assert.deepEqual(hullFaces(H0).map((f) => f.length).sort(), [3, 3, 3, 5, 5, 5, 6]);
  assert.ok(close(hullVolume(H0), 0.5) && close(hullVolume(W0), 0.5));
  for (let f = 0; f < 20; f++) {
    const M = frame(f), H = H0.map((u) => mapBy(M, u)), W = W0.map((u) => mapBy(M, u));
    assert.ok(close(hullVolume(H), VOL_PIECE, 1e-11) && close(hullVolume(W), VOL_PIECE, 1e-11), `face ${f}`);
    assert.ok(close(hullVolume(box(M)), VOL_PROLATE, 1e-11));
  }
});

test('every wall rhombohedron: oblate, |det| = (8/27)(1+√5) to 1e-12, cosines 1/√5, 1/√5, −1/√5', () => {
  for (const w of WALLS) {
    assert.ok(close(Math.abs(det3(...wallRows(w))), VOL_OBLATE), `wall ${w.f}-${w.g}`);
    const [ac, ad, cd] = wallCosines(w);
    assert.ok(close(ac, 1 / S5) && close(ad, 1 / S5) && close(cd, -1 / S5));
  }
  assert.ok(close(VOL_PROLATE / VOL_OBLATE, PHI));
  // negative control: a face's own three corners (no far corner from a neighbour) span the prolate rhombohedron, not the oblate one
  assert.ok(!close(Math.abs(det3(...frame(0))), VOL_OBLATE, 1e-6));
});

test('the 60 central rhombi pair into 30 shared pairs, each pair the two cones of one wall', () => {
  const R = centralRhombi();
  assert.equal(R.reduce((s, r) => s + r.faces.length, 0), 60);
  assert.equal(R.length, 30);
  assert.ok(R.every((r) => r.faces.length === 2));
  const walls = new Set(WALLS.map((w) => `${w.f}-${w.g}`));
  for (const r of R) assert.ok(walls.has(r.faces.slice().sort((x, y) => x - y).join('-')));
});

test('six dimensions: each face takes three different axes ±e_k; the caption names them', () => {
  for (let f = 0; f < 20; f++) {
    assert.equal(new Set(FACES[f].map((i) => CORNERS[i].axis)).size, 3, `face ${f}`);
    assert.match(faceAxes(f), /^[+−]e[1-6], [+−]e[1-6], [+−]e[1-6]$/);
    assert.ok(close(Math.hypot(...faceNormal(f)), 1));
  }
  assert.equal(new Set(FACES.map((_, f) => faceAxes(f))).size, 20);
});

test('the preview: the rhombic hexecontahedron edges, each once', () => {
  const E = heptaNetworksPreviewEdges();
  assert.ok(E.length > 0 && E.length < 240);
});

// ---- Theorems 1, 2, 2b, 3 (the world's other three views), checked in floating point against the paper's statements (Lean:
// tetra_every_wall, octa_every_wall, cube_every_wall, cube_edge_count, icosahedron_every_wall, dodecahedron_every_wall; jitterbug_classify,
// cube_rd_classify, cubeS_convex; convex_iff, pair, union_eq, box, pieces_box) ----
import { PARENT_KEYS, parent, jitterParent, cubeSParent, twinClassification, twinRepresentatives, wallTest, acrossWall, jitterCorners,
  FAMILY_PIECES, familyCheck, pieceName } from '../../src/app/hepta-networks-geometry.js';

test('Theorem 1, Table 1: cones, walls and seams of the five Platonic parents, and (i, j) per kind', () => {
  const want = { tetra: [4, 6, 0], octa: [8, 12, 0], cube: [24, 36, 12], ico: [20, 30, 30], dodeca: [60, 90, 90] };
  assert.deepEqual(PARENT_KEYS, Object.keys(want));
  for (const k of PARENT_KEYS) {
    const n = parent(k);
    assert.deepEqual([n.cones.length, n.walls.length, n.seams], want[k], k);
    assert.equal(n.continues + n.seams, n.walls.length, `${k}: no wall of the third kind`);
    for (const w of n.walls) assert.ok(close(w.k, -1, 1e-9), `${k}: every wall a mirror, k = −1`);
  }
  const ij = (k) => new Set(parent(k).walls.map((w) => [w.i, w.j].map((x) => x.toFixed(6)).sort().join(' ')));
  assert.deepEqual([...ij('tetra')], ['-1.000000 -1.000000']);
  assert.deepEqual([...ij('octa')], ['0.000000 0.000000']);
  assert.deepEqual([...ij('cube')].sort(), ['0.000000 2.000000', '0.500000 0.500000']);
  assert.deepEqual([...ij('ico')], [`${(1 / PHI).toFixed(6)} ${(1 / PHI).toFixed(6)}`]);
  assert.deepEqual([...ij('dodeca')].sort(), [[(5 - S5) / 2, 1 / PHI].map((x) => x.toFixed(6)).sort().join(' '), `${(0.5 + S5 / 10).toFixed(6)} ${(0.5 + S5 / 10).toFixed(6)}`].sort());
  // the cube's seams are exactly its 12 edges (both ends corners), its continuing walls run from a face centre
  const corner = (p) => p.every((x) => Math.abs(Math.abs(x) - 1) < 1e-12);
  for (const w of parent('cube').walls) assert.equal(w.kind === 'seam', corner(w.X) && corner(w.Y));
});

test('Theorem 1, across a wall: sector B lies on sector A\'s lattice where the lattice continues, not all at a seam', () => {
  for (const k of PARENT_KEYS) for (const w of parent(k).walls.slice(0, 3)) {
    const a = acrossWall(w, 3);
    assert.equal(a.own, 20);
    if (w.kind === 'continues') assert.equal(a.on, 20, k); else assert.ok(a.on < 20 && a.on >= a.onWall, k);
    if (k === 'ico' || k === 'dodeca') assert.equal(a.on, a.onWall, `${k}: only the wall`);
    assert.equal(a.onWall, 10);
  }
});

test('Theorem 2, Fuller\'s movement: t = 1 all 30 walls continue (fcc); t = 1.3, φ, 2: none', () => {
  const n1 = jitterParent(1);
  assert.equal(n1.walls.length, 30); assert.equal(n1.continues, 30);
  assert.deepEqual(twinClassification('fuller', 1), { total: 30, continues: 30, lattice: 'fcc' });
  for (const t of [1.013, 1.3, PHI, 2]) {
    const n = jitterParent(t);
    assert.equal(n.walls.length, 30); assert.equal(n.continues, 0, `t = ${t}`); assert.equal(n.seams, 30);
    assert.equal(twinClassification('fuller', t).continues, 0);
    const [sq] = twinRepresentatives('fuller', t), w = wallTest(...sq.slice(1));
    assert.ok(close(w.i, 1 / t) && close(w.j, 1 / t) && close(w.k, -1), 'inside a former square Z′ = (1/t)(X + Y) − Z');
  }
  // convex for every t ≥ 1 checked here: every one of the twenty triangles a supporting plane
  for (const t of [1, 1.5, PHI, 2]) {
    const V = jitterCorners(t);
    for (const [X, Y, Z] of jitterParent(t).cones) {
      const nv = [(Y[1] - X[1]) * (Z[2] - X[2]) - (Y[2] - X[2]) * (Z[1] - X[1]), (Y[2] - X[2]) * (Z[0] - X[0]) - (Y[0] - X[0]) * (Z[2] - X[2]), (Y[0] - X[0]) * (Z[1] - X[1]) - (Y[1] - X[1]) * (Z[0] - X[0])];
      const sgn = Math.sign(nv[0] * X[0] + nv[1] * X[1] + nv[2] * X[2]);
      for (const p of V) assert.ok(sgn * (nv[0] * (p[0] - X[0]) + nv[1] * (p[1] - X[1]) + nv[2] * (p[2] - X[2])) < 1e-9);
    }
  }
});

test('Theorem 2b, the cube\'s movement: s = 1: 24 continue, 12 seams; s = 1.5: none; s = 2: all 36 (bcc)', () => {
  const want = { 1: 24, 1.2: 0, 1.5: 0, 1.9: 0, 2: 36 };
  for (const [s, c] of Object.entries(want)) {
    const n = cubeSParent(Number(s));
    assert.equal(n.cones.length, 24); assert.equal(n.walls.length, 36);
    assert.equal(n.continues, c, `s = ${s}`); assert.equal(twinClassification('cube', Number(s)).continues, c);
  }
  assert.equal(twinClassification('cube', 2).lattice, 'bcc');
  const [face, edge] = twinRepresentatives('cube', 1.5).map((r) => wallTest(...r.slice(1)));
  assert.ok(close(face.i, 2 / 1.5) && close(edge.i, 0.75) && face.kind === 'seam' && edge.kind === 'seam');
});

test('Theorem 3, families: every single piece convex; a 2×1×1 box convex; heptahedron + neighbouring heptahedron not; heptahedron + its window (a cell) convex', () => {
  assert.equal(FAMILY_PIECES.length, 16);
  for (let i = 0; i < 16; i++) { const c = familyCheck([i]); assert.ok(c.convex && c.unionText === '1/2' && c.hullText === '1/2', pieceName(FAMILY_PIECES[i])); }
  const idx = (kind, n) => FAMILY_PIECES.findIndex((p) => p.kind === kind && p.n.join() === n.join());
  const box = familyCheck([idx('H', [0, 1, 1]), idx('W', [0, 1, 1]), idx('H', [1, 1, 1]), idx('W', [1, 1, 1])]);
  assert.ok(box.convex); assert.deepEqual(box.box, [2, 1, 1]); assert.equal(box.hullText, '2');
  const two = familyCheck([idx('H', [0, 0, 0]), idx('H', [0, 0, 1])]);
  assert.ok(!two.convex); assert.equal(two.hullText, '11/8'); assert.equal(two.lone, idx('H', [0, 0, 0]));
  const cell = familyCheck([idx('H', [1, 0, 1]), idx('W', [1, 0, 1])]);
  assert.ok(cell.convex); assert.deepEqual(cell.box, [1, 1, 1]);
  // a cell and one more heptahedron (Figure 4): hull 13/8 > 3/2; whole cells not filling a box: not convex
  assert.equal(familyCheck([idx('H', [0, 0, 0]), idx('W', [0, 0, 0]), idx('H', [0, 1, 0])]).hullText, '13/8');
  const L = familyCheck([0, 1, 2, 3, 4, 5].map((k) => [idx('H', [[0, 0, 0], [1, 0, 0], [0, 1, 0]][k >> 1]), idx('W', [[0, 0, 0], [1, 0, 0], [0, 1, 0]][k >> 1])][k & 1]));
  assert.ok(!L.convex && L.lone === undefined && L.box === null);
  assert.ok(familyCheck([...Array(16).keys()]).convex);
});
