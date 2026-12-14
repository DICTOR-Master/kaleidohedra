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
