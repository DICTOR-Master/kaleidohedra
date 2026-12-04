// Aristotle's Pyramid (DICTO 2026-10-21; paper #44): each Platonic solid's face pyramids fill exactly the solid (volumes add up, every
// pyramid's tip at the centre); the three fills are whole cells: 8 unit cubes of cube pyramids; 8 octet cells of 8 octahedron + 8
// tetrahedron pyramids each (equal numbers), each cell the 60° rhombohedron of volume 2 (edge √2), here edge 1; and the kit
// 'antonius.block': 8 golden rhombohedra, each 2 Cleo-Icos + 1 Antonius, Antonius 4 times the Cleo-Icos, pieces adding up to the cells.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { SOLID_KEYS, FILL_KEYS, facePyramids, fillPieces, goldenCells, pieceVolume } from '../../src/app/aristotle-geometry.js';

const close = (a, b, msg, eps = 1e-9) => assert.ok(Math.abs(a - b) < eps, `${msg}: ${a} vs ${b}`);
const sum = (P) => P.reduce((a, p) => a + pieceVolume(p), 0);
const s5 = Math.sqrt(5), PHI = (1 + s5) / 2;
const VOLUME = { dodecahedron: (15 + 7 * s5) / 4, icosahedron: 5 * PHI * PHI / 6, cube: 1, tetrahedron: Math.SQRT2 / 12, octahedron: Math.SQRT2 / 3 };
const FACES = { dodecahedron: 12, icosahedron: 20, cube: 6, tetrahedron: 4, octahedron: 8 };

test('the five in DICTO\'s order, D·I·C·T·O', () => {
  assert.deepEqual(SOLID_KEYS, ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']);
});

test('each solid is its face pyramids, tips at the centre', () => {
  for (const k of SOLID_KEYS) {
    const P = facePyramids(k);
    assert.equal(P.length, FACES[k], k);
    close(sum(P), VOLUME[k], `${k} volume`, 1e-6);
    for (const p of P) assert.ok(p.faces.slice(1).every((f) => Math.hypot(...f[0]) < 1e-9), `${k} tip at the centre`);
  }
});

test('the three fills are whole cells', () => {
  assert.deepEqual(FILL_KEYS, ['cube', 'octet', 'golden']);
  const cube = fillPieces('cube');
  assert.equal(cube.length, 48); close(sum(cube), 8, 'cube fill');
  const octet = fillPieces('octet'), O = octet.filter((p) => p.kind === 'octahedron'), T = octet.filter((p) => p.kind === 'tetrahedron');
  assert.equal(O.length, 64); assert.equal(T.length, 64, 'equal numbers');
  close(sum(octet), 8 * 2 / (2 * Math.SQRT2), 'octet: 8 cells of volume 2 at edge √2');
  close(sum(O), 8 * VOLUME.octahedron, 'octahedra'); close(sum(T), 16 * VOLUME.tetrahedron, 'tetrahedra');
  const golden = fillPieces('golden'), C = golden.filter((p) => p.kind === 'icosahedron'), A = golden.filter((p) => p.kind === 'antonius');
  assert.equal(C.length, 16); assert.equal(A.length, 8, 'two Cleo-Icos to one Antonius');
  for (const a of A) close(pieceVolume(a), 4 * pieceVolume(C[0]), 'Antonius = 4 Cleo-Icos', 1e-6);
  const cells = goldenCells();
  assert.equal(cells.length, 8);
  const cellVol = (c) => { const [a, b, d] = [1, 2, 3].map((i) => c[i].map((x, j) => x - c[0][j]));
    return Math.abs(a[0] * (b[1] * d[2] - b[2] * d[1]) - a[1] * (b[0] * d[2] - b[2] * d[0]) + a[2] * (b[0] * d[1] - b[1] * d[0])); };
  close(sum(golden), cells.reduce((s, c) => s + cellVol(c), 0), 'the pieces fill the 8 rhombohedra', 1e-6);
  for (const c of cells) close(cellVol(c), 6 * pieceVolume(C[0]), 'rhombohedron = 6 Cleo-Icos', 1e-6);
});

// The Cut slider (DICTO 2026-12-04): the face pyramids split into three-sided pyramids (cube 4 each, dodecahedron 5 each; the others
// already three-sided), then each three-sided pyramid's three outer corners are cut a third of the way along the edges: the kept piece
// is paper #126's DICTO Heptahedron (O and (2/3)Xi + (1/3)Xj), each cut corner 1/27 of its three-sided pyramid.
import { cutPieces, cutTetrahedra, cutStage, cutDepth } from '../../src/app/aristotle-geometry.js';
import { heptaPiece, heptaTetrahedra } from '../../src/krp-core/src/polyhedra/hepta.js';

const SLIM = { dodecahedron: 60, icosahedron: 20, cube: 24, tetrahedron: 4, octahedron: 8 };
const LETTER = { dodecahedron: 'D', icosahedron: 'I', cube: 'C', tetrahedron: 'T', octahedron: 'O' };
const tetVol = (T) => { const [a, b, c] = [1, 2, 3].map((i) => T[i].map((x, k) => x - T[0][k]));
  return Math.abs(a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6; };

test('Cut: the stages and the depth (exactly a third at the end)', () => {
  assert.equal(cutStage(0), 0); assert.equal(cutStage(0.25), 1); assert.equal(cutStage(0.5), 1); assert.equal(cutStage(0.75), 2); assert.equal(cutStage(1), 2);
  assert.equal(cutDepth(0.5), 0); assert.equal(cutDepth(1), 1 / 3); close(cutDepth(0.75), 1 / 6, 'half way through the cut');
});

test('Cut: piece counts per solid at each stage', () => {
  for (const k of SOLID_KEYS) {
    assert.equal(cutPieces(k, 0).length, FACES[k], `${k} at 0: its face pyramids`);
    assert.equal(cutPieces(k, 0.5).length, SLIM[k], `${k} split`);
    assert.equal(cutPieces(k, 0.5).length / FACES[k], { dodecahedron: 5, cube: 4 }[k] ?? 1, `${k}: pieces per face pyramid`);
    const full = cutPieces(k, 1);
    assert.equal(full.filter((p) => p.role === 'kept').length, SLIM[k], `${k} kept`);
    assert.equal(full.filter((p) => p.role === 'corner').length, 3 * SLIM[k], `${k} corners`);
    assert.equal(SLIM[k], heptaTetrahedra(LETTER[k]).length, `${k}: as many as #126 (D 60, I 20, C 24, T 4, O 8)`);
  }
});

test('Cut: the three-sided pyramids fill each solid; no split for T, I, O', () => {
  for (const k of SOLID_KEYS) {
    close(sum(cutPieces(k, 0.5)), VOLUME[k], `${k} volume`, 1e-9);
    const split = cutPieces(k, 0.5).some((p) => Math.hypot(...p.split) > 0);
    assert.equal(split, ['dodecahedron', 'cube'].includes(k), `${k} splits`);
  }
});

test('Cut: at full cut the kept piece is exactly #126\'s, 8/9 of its tetrahedron; each corner 1/27', () => {
  for (const k of SOLID_KEYS) {
    const full = cutPieces(k, 1), Ts = cutTetrahedra(k);
    const kept = full.filter((p) => p.role === 'kept'), corners = full.filter((p) => p.role === 'corner');
    kept.forEach((p, n) => {
      const T = Ts[n].T, want = [T[0]];
      for (let i = 1; i <= 3; i++) for (let j = 0; j <= 3; j++) if (j !== i) want.push(T[i].map((x, c) => (2 / 3) * x + (1 / 3) * T[j][c]));
      assert.equal(p.vertices.length, 10, `${k}: 10 corners`);
      p.vertices.forEach((v, i) => v.forEach((x, c) => close(x, want[i][c], `${k} vertex ${i}`, 1e-12)));
      assert.deepEqual(p.vertices, heptaPiece(T).vertices, `${k}: krp-core's #126 piece`);
      assert.equal(p.faces.length, 7, `${k}: a heptahedron`);
      assert.deepEqual(p.faces.map((f) => f.length).sort(), [3, 3, 3, 5, 5, 5, 6], `${k}: 3 triangles, 3 pentagons, 1 hexagon`);
      assert.ok(Math.hypot(...T[0]) < 1e-12, `${k}: its centre corner is the solid's centre`);
      close(pieceVolume(p), (8 / 9) * tetVol(T), `${k} kept = 8/9`, 1e-12);
    });
    corners.forEach((p, n) => close(pieceVolume(p), tetVol(Ts[n / 3 | 0].T) / 27, `${k} corner = 1/27`, 1e-12));
    close(sum(full), VOLUME[k], `${k}: kept + corners = the solid`, 1e-9);
    // congruent to #126's piece of this solid (same edge lengths up to the scale: the app's solid has edge 1, #126's edge 3)
    const edges = (V) => V.flatMap((a, i) => V.slice(i + 1).map((b) => Math.hypot(...a.map((x, c) => x - b[c])))).sort((a, b) => a - b);
    const mine = edges(kept[0].vertices), ref = edges(heptaPiece(heptaTetrahedra(LETTER[k])[0]).vertices), r = ref[ref.length - 1] / mine[mine.length - 1];
    mine.forEach((e, i) => close(e * r, ref[i], `${k}: same shape as #126's`, 1e-9));
  }
});
