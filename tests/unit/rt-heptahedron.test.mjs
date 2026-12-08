// The RT heptahedron and its mirror twin (DICTO 2026-12-09: "go ahead draft the paper and add app pieces"; research study
// 2026-12-08-rt-pyramid). Checked: both pieces are in the Catalan heptahedra family (not in the Penta-die family) with their names;
// the piece is the #126 cut of the tetrahedron (RT centre, rhombus centre, 3-fold corner, 5-fold corner) at RT edge 1, compared with the
// exact corner list in Q(sqrt5) (scaled); 10 corners, 7 faces (3 triangles, 3 pentagons, 1 hexagon); volume 8/9 of the tetrahedron;
// the twin is a mirror image and not a rotated copy (chiral: the signed Gram test of the three edges at the kept corner); every face
// is eligible for the free build; a twin attaches to the piece on its hexagon without overlap.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as THREE from 'three';
import { POLYHEDRA, isFaceEligibleForAttach, pentaHeptaId } from '../../src/krp-core/src/polyhedra/index.js';
import { familyIds } from '../../src/krp-core/src/polyhedra/families.js';
import { facesCongruent } from '../../src/krp-core/src/polyhedra/core.js';
import { faceAttachOptions } from '../../src/krp-core/src/assembly/faceAttach.js';
import { solidsOverlap, placedSolid } from '../../src/krp-core/src/assembly/overlap.js';
import { t } from '../../src/app/i18n.js';

const H = pentaHeptaId('RT_H'), HT = pentaHeptaId('RT_H_TWIN');
const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const PHI = (1 + Math.sqrt(5)) / 2, S = 1 / Math.sqrt(1 + PHI * PHI);
// The exact cut: tetrahedron O = 0, C = (phi^2, 0, 0), V = (phi^2, 1, 0) (3-fold corner), W = (phi^2, 0, phi) (5-fold corner).
const O = [0, 0, 0], C = [PHI * PHI, 0, 0], V = [PHI * PHI, 1, 0], W = [PHI * PHI, 0, PHI];
const third = (P, Q) => P.map((x, i) => x + (Q[i] - x) / 3);
const EXACT = [O, third(C, O), third(C, V), third(C, W), third(V, O), third(V, C), third(V, W), third(W, O), third(W, C), third(W, V)];

const volume = ({ vertices: P, faces }) => {
  const c = P.reduce((s, p) => s.map((x, i) => x + p[i] / P.length), [0, 0, 0]);
  let v = 0;
  for (const f of faces) for (let k = 1; k + 1 < f.length; k++) v += dot(sub(P[f[0]], c), cross(sub(P[f[k]], c), sub(P[f[k + 1]], c))) / 6;
  return v;
};
// sorted pairwise distances: an invariant of congruence (mirror images included)
const dists = (P) => P.flatMap((p, i) => P.slice(i + 1).map((q) => Math.hypot(...sub(p, q)))).sort((a, b) => a - b);
// the kept corner (on the three pentagons only) and its three edge vectors, ordered by length: their triple product's sign is the hand
const hand = ({ vertices: P, faces }) => {
  const kept = P.findIndex((_, i) => faces.filter((f) => f.includes(i)).every((f) => f.length === 5));
  const nb = [...new Set(faces.filter((f) => f.includes(kept)).flatMap((f) => { const j = f.indexOf(kept); return [f[(j + 1) % f.length], f[(j + f.length - 1) % f.length]]; }))];
  const e = nb.map((i) => sub(P[i], P[kept])).sort((a, b) => Math.hypot(...a) - Math.hypot(...b));
  assert.equal(e.length, 3);
  return Math.sign(dot(e[0], cross(e[1], e[2])));
};

test('RT heptahedron and twin: in the Catalan heptahedra family, not the Penta-die family; names', () => {
  const cat = familyIds('CATALAN_HEPTAHEDRA'), pen = familyIds('PENTA_DIE_HEPTAHEDRA');
  for (const id of [H, HT]) { assert.ok(POLYHEDRA[id], id); assert.ok(cat.includes(id), id); assert.ok(!pen.includes(id), id); }
  assert.equal(t('pentaHepta.name.RT_H', 'en'), 'RT heptahedron');
  assert.equal(t('pentaHepta.name.RT_H_TWIN', 'en'), 'RT heptahedron (mirror twin)');
  for (const L of ['ja', 'es', 'fr', 'ko', 'zh', 'ru']) for (const k of ['RT_H', 'RT_H_TWIN']) {
    const s = t(`pentaHepta.name.${k}`, L); assert.ok(s && !s.startsWith('pentaHepta.') && s !== t(`pentaHepta.name.${k}`, 'en'), `${L} ${k}`);
  }
});

test('RT heptahedron = the #126 cut of the exact tetrahedron, at RT edge 1', () => {
  const P = POLYHEDRA[H];
  assert.equal(P.vertices.length, 10);
  assert.deepEqual(P.faces.map((f) => f.length).sort(), [3, 3, 3, 5, 5, 5, 6]);
  const want = dists(EXACT.map((p) => p.map((x) => x * S))), got = dists(P.vertices);
  got.forEach((d, i) => assert.ok(Math.abs(d - want[i]) < 1e-12, `distance ${i}: ${d} vs ${want[i]}`));
  const tet = (PHI ** 3 / 6) * S ** 3;              // volume of (O, C, V, W) = phi^2 * 1 * phi / 6, at edge 1
  assert.ok(Math.abs(volume(P) - (8 / 9) * tet) < 1e-12, `volume ${volume(P)} vs ${(8 / 9) * tet}`);
  assert.ok(volume(P) > 0, 'faces wound outward');
  // the RT's edge (V to W) is the edge 1 of the app
  assert.ok(Math.abs(Math.hypot(...sub(V, W)) * S - 1) < 1e-15);
});

test('the twin is the mirror image, and the piece is chiral (no rotation carries one onto the other)', () => {
  const A = POLYHEDRA[H], B = POLYHEDRA[HT];
  dists(A.vertices).forEach((d, i) => assert.ok(Math.abs(d - dists(B.vertices)[i]) < 1e-12));
  assert.ok(Math.abs(volume(A) - volume(B)) < 1e-12 && volume(B) > 0);
  assert.equal(hand(A), -hand(B));
  // the three edges at the kept corner (2/3 of OC, OV, OW) have three different lengths, so no symmetry of the piece permutes them
  // and the opposite hand is a different piece
  const L = [C, V, W].map((X) => (2 / 3) * Math.hypot(...X));
  assert.ok(L[0] < L[1] && L[1] < L[2]);
});

test('every face eligible; the twin attaches on the hexagon without overlap', () => {
  for (const id of [H, HT]) assert.ok(POLYHEDRA[id].faces.every((_, k) => isFaceEligibleForAttach(POLYHEDRA[id], k)), id);
  const A = POLYHEDRA[H], B = POLYHEDRA[HT], hx = A.faces.findIndex((f) => f.length === 6);
  const inc = B.faces.map((_, k) => k).filter((k) => B.faces[k].length === 6 && facesCongruent(A.vertices, A.faces[hx], B.vertices, B.faces[k]));
  assert.ok(inc.length > 0, 'the hexagons match');
  const base = placedSolid(A);
  const opts = faceAttachOptions(A, hx, new THREE.Matrix4(), B, inc).filter((o) => !solidsOverlap(base, placedSolid(B, o.position.toArray(), o.quaternion.toArray())));
  assert.ok(opts.length > 0, 'a clean placement');
});
