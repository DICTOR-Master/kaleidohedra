import * as THREE from 'three';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { POLYHEDRA } from '../../src/krp-core/src/polyhedra/index.js';
import { faceAttachOptions } from '../../src/krp-core/src/assembly/faceAttach.js';
import { cageMarksAlign, cageRecipes } from '../../src/krp-core/src/polyhedra/fullerene-contacts.js';
import { isHexFlip } from '../../src/krp-core/src/polyhedra/hepta-flip-contact.js';
import { verifiedPoseTable, isVerifiedPlacement } from '../../src/krp-core/src/assembly/truePlacements.js';
import { placedSolid, solidsOverlap } from '../../src/krp-core/src/assembly/overlap.js';
import { arrangementOf, registrations, isRegisteredPlacement } from '../../src/krp-core/src/assembly/registered.js';
// C60 (DICTO 2026-12-11): a build grown only from registered placements stays inside one verified build; the pairwise check would
// have offered placements no single verified build holds (the 'inverted' positions).
test('C60: registered growth stays in one verified build; pairwise offers more', () => {
const R = cageRecipes('C60'), entries = [...R.body, ...R.flips, ...R.shell1], K = 'FULL_HEPTA_C60_K', S = POLYHEDRA[K];
const A = arrangementOf(entries, POLYHEDRA), T = verifiedPoseTable(entries, POLYHEDRA);
const mat = (e) => new THREE.Matrix4().compose(new THREE.Vector3(...e.position), new THREE.Quaternion(...e.quaternion), new THREE.Vector3(1, 1, 1));
let seed = 7; const rnd = () => ((seed = (seed * 48271) % 2147483647) / 2147483647);
const nodes = [{ shape: K, position: R.body[0].position, quaternion: R.body[0].quaternion }];
let pairwiseExtra = 0, regTotal = 0;
for (let step = 1; step <= 30; step++) {
  const regs = registrations(A, nodes), sols = nodes.map((n) => placedSolid(S, n.position, n.quaternion));
  const offered = [];
  for (const n of nodes) for (let fi = 0; fi < 7; fi++) {
    const inc = S.faces.map((f, k) => k).filter((k) => S.faces[k].length === S.faces[fi].length);
    for (const o of faceAttachOptions(S, fi, mat(n), S, inc)) {
      const p = o.position.toArray(), q = o.quaternion.toArray(), me = placedSolid(S, p, q);
      if (sols.some((x) => solidsOverlap(x, me))) continue;      // clashes are never offered
      const reg = isRegisteredPlacement(A, regs, K, p, q);
      const pair = cageMarksAlign(S, n.position, n.quaternion, fi, S, p, q) || isHexFlip(S, n.position, n.quaternion, fi, S, p, q) || isVerifiedPlacement(T, K, n.position, n.quaternion, K, p, q);
      if (pair && !reg) pairwiseExtra++;
      if (reg) offered.push({ p, q });
    }
  }
  regTotal += offered.length;
  assert.ok(offered.length > 0, `step ${step}: something offered`);
  const pick = offered[Math.floor(rnd() * offered.length)];
  nodes.push({ shape: K, position: pick.p, quaternion: pick.q });
  assert.ok(registrations(A, nodes).length > 0, `step ${step}: inside one verified build`);
}
assert.equal(registrations(A, nodes).length, 60, 'the build fixed up to the 60 rotations');
assert.ok(pairwiseExtra > 0, 'the pairwise check offers placements outside every single verified build');
});
