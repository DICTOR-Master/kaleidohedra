// Penta-die heptahedra (study; DICTO 2026-12-05: "it's a study for me"): every shape of the family can be placed and attached face to
// face in Polyhedraverse's free build, as world-poly.js does it (fittingFaces: eligible and congruent faces; faceAttachOptions; a
// placement offered only if it does not overlap the build, krp-core overlap.js), and none goes through the DICTO Heptahedra recipes
// (isHeptaShape). Checked: a Penta-die on a Penta-die's regular face and on an irregular one; every piece on a copy of itself or on
// another piece of the family; which family pieces fit on the die's own faces.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as THREE from 'three';
import { POLYHEDRA, isFaceEligibleForAttach, PENTA_HEPTA_KEYS, pentaHeptaId } from '../../src/krp-core/src/polyhedra/index.js';
import { facesCongruent } from '../../src/krp-core/src/polyhedra/core.js';
import { faceAttachOptions } from '../../src/krp-core/src/assembly/faceAttach.js';
import { solidsOverlap, placedSolid } from '../../src/krp-core/src/assembly/overlap.js';
import { isHeptaShape } from '../../src/app/hepta-rules.js';

const IDS = PENTA_HEPTA_KEYS.map(pentaHeptaId);
const fitting = (id, target, fi) => {
  const spec = POLYHEDRA[id], tf = target.faces[fi];
  return spec.faces.map((_, k) => k).filter((k) => isFaceEligibleForAttach(spec, k) && spec.faces[k].length === tf.length && facesCongruent(target.vertices, tf, spec.vertices, spec.faces[k]));
};
// clean placements of `id` on face fi of `target` placed at the origin
const clean = (id, targetId, fi) => {
  const target = POLYHEDRA[targetId], inc = fitting(id, target, fi);
  if (!inc.length) return [];
  const base = placedSolid(target);
  return faceAttachOptions(target, fi, new THREE.Matrix4(), POLYHEDRA[id], inc).filter((o) => !solidsOverlap(base, placedSolid(POLYHEDRA[id], o.position.toArray(), o.quaternion.toArray())));
};

test('free build, not the heptahedra recipes; every face eligible', () => {
  for (const id of IDS) {
    assert.ok(POLYHEDRA[id], id);
    assert.equal(isHeptaShape(id), false, id);
    assert.ok(POLYHEDRA[id].faces.every((_, k) => isFaceEligibleForAttach(POLYHEDRA[id], k)), id);
  }
});

test('a Penta-die on a Penta-die: on a regular face and on an irregular face', () => {
  const D = POLYHEDRA[pentaHeptaId('DIE')], DIE = pentaHeptaId('DIE');
  const edge = (f) => Math.hypot(...D.vertices[f[0]].map((x, i) => x - D.vertices[f[1]][i]));
  const reg = D.faces.findIndex((f) => Math.abs(edge(f) - 1) < 1e-9 && f.every((a, i) => Math.abs(Math.hypot(...D.vertices[a].map((x, k) => x - D.vertices[f[(i + 1) % 5]][k])) - 1) < 1e-9));
  const irr = D.faces.findIndex((_, i) => i !== reg && !D.faces[i].every((a, j) => Math.abs(Math.hypot(...D.vertices[a].map((x, k) => x - D.vertices[D.faces[i][(j + 1) % 5]][k])) - 1) < 1e-9));
  assert.ok(clean(DIE, DIE, reg).length > 0, 'regular face');
  assert.ok(clean(DIE, DIE, irr).length > 0, 'irregular face');
});

test('every piece attaches face to face to a copy of itself or to another piece of the family', () => {
  const report = {};
  for (const t of IDS) {
    const T = POLYHEDRA[t], ok = [];
    T.faces.forEach((_, fi) => { for (const id of IDS) if (clean(id, t, fi).length) ok.push(`${fi}:${id.replace('PENTA_DIE_HEPTA_', '')}`); });
    report[t.replace('PENTA_DIE_HEPTA_', '')] = ok;
    if (t !== pentaHeptaId('DIE')) assert.ok(ok.length > 0, `${t} takes some piece on some face`);
  }
  // the pieces meeting inside the die, face to face: two symmetry heptahedra across a mirror face; R hexagon to R hexagon
  // (the #126 point reflection); A on A', B on B' (they share faces in the die)
  const has = (t, p) => report[t].some((s) => s.endsWith(`:${p}`));
  assert.ok(has('SYM', 'SYM'), 'SYM on SYM');
  assert.ok(has('R', 'R'), 'R on R');
  assert.ok(has('A', 'A_TWIN') || has('A', 'B') || has('A', 'S'), 'A on a neighbour');
  console.log(JSON.stringify(report));
});
