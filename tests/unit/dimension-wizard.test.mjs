// Wizard parity (2026-09-24): every real placeable 3D piece on the wheels
// is listed under exactly one lattice in the wizard -- the wizard's own
// counterpart of
// almanac-data.test.mjs's coverage guarantee.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { WHEEL_PIECE, WHEEL_RD_FAMILY } from '../../src/app/pieces.js';
import { LATTICES_3D } from '../../src/app/dimension-wizard.js';

const wizardActions = LATTICES_3D.flatMap((lat) => lat.pieces.map((p) => p.action));

test('every wheel piece appears in the wizard exactly once', () => {
  const wheelActions = [...Object.values(WHEEL_PIECE.faces), ...Object.values(WHEEL_RD_FAMILY.faces)]
    .map((f) => f.action)
    .filter((a) => a && (a.startsWith('tool:pieceType:') || a === 'tool:cuboctaBuild' ));
  for (const a of new Set(wheelActions)) {
    assert.equal(wizardActions.filter((w) => w === a).length, 1, `${a} listed once`);
  }
  assert.equal(new Set(wizardActions).size, wizardActions.length, 'no duplicates');
  // Shells, Golden Rhombohedra, Euclid–Kepler–Pacioli Cell Network, DICTO FCC, the Golden Breathing Pyrochlore, the Star Pyrochlores and the Golden Bodhi
  // Pyrochlore Networks are Wizard-only, and so are the site lattices (DICTO 2026-10-17: triangular prisms, hcp, gyrated octet)
  // (the wheels have no free face).
  const WIZARD_ONLY = ['tool:pieceType:triprism', 'tool:pieceType:hcp', 'tool:pieceType:gyro', 'tool:shellsWorld', 'tool:goldenWorld', 'tool:roofFoldWorld', 'tool:sunstarWorld', 'tool:stellaJewelWorld', 'tool:breathingWorld', 'tool:starPyroWorld', 'tool:bodhiPyroWorld', 'tool:pieceType:dictofcc', 'tool:pieceType:dictoblock', 'tool:pieceType:dictohex'];
  for (const a of wizardActions.filter((w) => !WIZARD_ONLY.includes(w))) assert.ok(wheelActions.includes(a), `${a} is a real wheel action`);
});
