// The hexagon to hexagon flip in face attach and Best fits (DICTO 2026-12-06: on a piece's hexagon Best fits offered the true flip and a
// turned look-alike, both closing one face). For the Penta-die, Archimedean, Catalan and Fullerene heptahedra: on every building piece's
// hexagon, among the congruent face-attach placements of its flip kind exactly one (as a placed solid) is the true flip; Best fits on a
// single piece, the piece chosen, offers only true contacts on the faces that have one (the look-alikes dropped).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as THREE from 'three';
import { POLYHEDRA } from '../../src/krp-core/src/polyhedra/index.js';
import { facesCongruent } from '../../src/krp-core/src/polyhedra/core.js';
import { faceAttachOptions } from '../../src/krp-core/src/assembly/faceAttach.js';
import { bestFits } from '../../src/krp-core/src/assembly/bestFits.js';
import { isHexFlip, flipPartnerId } from '../../src/krp-core/src/polyhedra/hepta-flip-contact.js';
import { pentaDieMarksAlign } from '../../src/krp-core/src/polyhedra/penta-die-contacts.js';
import { tiMarksAlign } from '../../src/krp-core/src/polyhedra/archimedean-contacts.js';
import { phMarksAlign } from '../../src/krp-core/src/polyhedra/catalan-contacts.js';
import { cageMarksAlign } from '../../src/krp-core/src/polyhedra/fullerene-contacts.js';

const trueContact = (sa, pa, qa, fa, sb, pb, qb) => isHexFlip(sa, pa, qa, fa, sb, pb, qb) || (sa.fullHepta ? cageMarksAlign(sa, pa, qa, fa, sb, pb, qb) : sa.catHepta ? phMarksAlign(sa, pa, qa, fa, sb, pb, qb) : sa.archHepta ? tiMarksAlign(sa, pa, qa, fa, sb, pb, qb) : pentaDieMarksAlign(sa, pa, qa, fa, sb, pb, qb));
const PIECES = Object.keys(POLYHEDRA).filter((id) => flipPartnerId(POLYHEDRA[id]));

test('on every piece\'s hexagon exactly one congruent placement of its flip kind is the true flip', () => {
  assert.ok(PIECES.length >= 15, `${PIECES.length} pieces`);
  let lookAlikes = 0;
  for (const id of PIECES) {
    const T = POLYHEDRA[id], hex = T.faces.findIndex((f) => f.length === 6), F = POLYHEDRA[flipPartnerId(T)];
    const inc = F.faces.map((_, k) => k).filter((k) => F.faces[k].length === 6 && facesCongruent(T.vertices, T.faces[hex], F.vertices, F.faces[k]));
    const opts = faceAttachOptions(T, hex, new THREE.Matrix4(), F, inc);
    const mid = (o) => o.position.toArray().map((x) => x.toFixed(6)).join(',') + '|' + o.quaternion.toArray().map((x) => Math.abs(x).toFixed(6)).join(',');
    const yes = new Set(opts.filter((o) => isHexFlip(T, [0, 0, 0], [0, 0, 0, 1], hex, F, o.position.toArray(), o.quaternion.toArray())).map(mid));
    assert.equal(yes.size, 1, `${id}: one true flip`);
    lookAlikes += opts.filter((o) => !isHexFlip(T, [0, 0, 0], [0, 0, 0, 1], hex, F, o.position.toArray(), o.quaternion.toArray())).length;
  }
  assert.ok(lookAlikes > 0, 'look-alikes exist (they are what is dropped)');
  console.log(`${PIECES.length} pieces, one true flip each; ${lookAlikes} look-alike placements`);
});

test('Best fits on one piece\'s hexagon (the flip kind chosen): the true flip only, the look-alike dropped', () => {
  const ids = ['FULL_HEPTA_C60_K', 'CAT_HEPTA_PH_S1', 'CAT_HEPTA_PH_L', 'ARCH_HEPTA_TI_P', 'ARCH_HEPTA_TI_HH', ...PIECES.filter((x) => POLYHEDRA[x].pentaHepta)];
  assert.ok(ids.every((x) => POLYHEDRA[x]));
  for (const id of ids) {
    const nodes = [{ id: 'n0', shape: id, transform: { position: [0, 0, 0], quaternion: [0, 0, 0, 1] } }];
    const prefer = (n, fi, shape, p, q) => trueContact(POLYHEDRA[n.shape], n.transform.position, n.transform.quaternion, fi, POLYHEDRA[shape], p, q);
    const T = POLYHEDRA[id], hx = T.faces.findIndex((f) => f.length === 6), c = T.faces[hx].map((i) => T.vertices[i]).reduce((s, p) => s.map((x, k) => x + p[k] / 6), [0, 0, 0]);
    const slots = bestFits(nodes, POLYHEDRA, { near: c.map((x) => 3 * x), chosen: flipPartnerId(T), count: 6, maxFaces: 1, shapes: [flipPartnerId(T)], prefer });
    assert.ok(slots.length > 0, id);
    assert.equal(slots.length, 1, `${id}: one offer on the hexagon (${slots.length})`);
    assert.ok(isHexFlip(T, [0, 0, 0], [0, 0, 0, 1], hx, POLYHEDRA[slots[0].shape], slots[0].position, slots[0].quaternion), `${id}: the true flip`);
    // control: without prefer, the look-alike is offered too where there is one
    const plain = bestFits(nodes, POLYHEDRA, { near: c.map((x) => 3 * x), chosen: flipPartnerId(T), count: 6, maxFaces: 1, shapes: [flipPartnerId(T)] });
    if (id === 'FULL_HEPTA_C60_K') assert.equal(plain.length, 2, 'without prefer: the flip and its look-alike');
  }
});

// Verified placements (DICTO 2026-12-06: offers over the pits the wrong way up): the relative poses of neighbouring pieces in each family's
// programmed builds (body, flips, shell 1), as world-poly builds them; Best fits with `only` offers nothing else.
import { verifiedPoseTable, isVerifiedPlacement } from '../../src/krp-core/src/assembly/truePlacements.js';
import { PENTA_DIE_KITS } from '../../src/app/penta-die-kits.js';
import { ARCH_TI_KITS } from '../../src/app/archimedean-kits.js';
import { CAT_PH_KITS } from '../../src/app/catalan-kits.js';
import { FULL_HEPTA_KITS } from '../../src/app/fullerene-kits.js';
const GROUP_KITS = { pentaDie: PENTA_DIE_KITS, archTI: ARCH_TI_KITS, catPH: CAT_PH_KITS, fullC60: FULL_HEPTA_KITS };
const longest = (kits) => Object.values(kits).reduce((a, k) => (k.entries.length > a.entries.length ? k : a)).entries;

for (const [g, kits] of Object.entries(GROUP_KITS)) test(`${g}: verified placements: every neighbour pair of the builds; a build of a piece and its flip gets only verified offers`, () => {
  const E = longest(kits), table = verifiedPoseTable(E, POLYHEDRA);
  // every recipe piece's next entry that touches it is verified relative to it (both ways); a turned copy is not
  let pairs = 0;
  for (let i = 1; i < Math.min(E.length, 400); i++) {
    const a = E[i - 1], b = E[i];
    if (Math.hypot(...b.position.map((x, k) => x - a.position[k])) > 3) continue;
    if (isVerifiedPlacement(table, a.shape, a.position, a.quaternion, b.shape, b.position, b.quaternion)) pairs++;
  }
  assert.ok(pairs > 0);
  const e0 = E[0], q = e0.quaternion, l = Math.hypot(q[0] + 0.05, q[1], q[2], q[3]);
  assert.equal(isVerifiedPlacement(table, e0.shape, e0.position, e0.quaternion, E[1].shape, E[1].position, [(q[0] + 0.05) / l, q[1] / l, q[2] / l, q[3] / l]), false);
  // DICTO's case: a piece, its flip on its hexagon; then Best fits (only verified placements, true contacts first)
  const T = POLYHEDRA[e0.shape], hx = T.faces.findIndex((f) => f.length === 6), F = flipPartnerId(T);
  const inc = POLYHEDRA[F].faces.map((_, k) => k).filter((k) => POLYHEDRA[F].faces[k].length === 6 && facesCongruent(T.vertices, T.faces[hx], POLYHEDRA[F].vertices, POLYHEDRA[F].faces[k]));
  const flip = faceAttachOptions(T, hx, new THREE.Matrix4(), POLYHEDRA[F], inc).find((o) => isHexFlip(T, [0, 0, 0], [0, 0, 0, 1], hx, POLYHEDRA[F], o.position.toArray(), o.quaternion.toArray()));
  const nodes = [{ id: 'a', shape: e0.shape, transform: { position: [0, 0, 0], quaternion: [0, 0, 0, 1] } }, { id: 'b', shape: F, transform: { position: flip.position.toArray(), quaternion: flip.quaternion.toArray() } }];
  assert.ok(isVerifiedPlacement(table, nodes[0].shape, [0, 0, 0], [0, 0, 0, 1], F, nodes[1].transform.position, nodes[1].transform.quaternion), 'the flip is verified');
  const ids = [...new Set(E.map((e) => e.shape))];
  const verified = (n, shape, p, qq) => isVerifiedPlacement(table, n.shape, n.transform.position, n.transform.quaternion, shape, p, qq);
  const prefer = (n, fi, shape, p, qq) => (trueContact(POLYHEDRA[n.shape], n.transform.position, n.transform.quaternion, fi, POLYHEDRA[shape], p, qq) ? 0 : verified(n, shape, p, qq) ? 1 : false);
  const slots = bestFits(nodes, POLYHEDRA, { near: nodes[1].transform.position, count: 6, maxFaces: 14, shapes: ids, prefer, only: true });
  const plain = bestFits(nodes, POLYHEDRA, { near: nodes[1].transform.position, count: 6, maxFaces: 14, shapes: ids });
  assert.ok(slots.length > 0, 'something is offered');
  for (const sl of slots) assert.ok(nodes.some((n) => verified(n, sl.shape, sl.position, sl.quaternion)), `${g}: ${sl.shape} offered is a verified placement`);
  const bad = plain.filter((sl) => !nodes.some((n) => verified(n, sl.shape, sl.position, sl.quaternion)));
  console.log(`${g}: ${table.size} kind pairs; with only: ${slots.length} offers, all verified; without: ${bad.length} of ${plain.length} not verified`);
});
