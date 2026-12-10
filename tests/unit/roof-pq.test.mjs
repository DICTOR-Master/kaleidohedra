// DICTO's roof pieces P and Q (src/app/roof-pq.js): every hollow in a 3-D checkerboard is filled exactly by the facing roof of the
// neighbour (same polygons after translation), with and without the 90° turn; P has 2 hollows, Q 4; a control with Q's hollows
// unturned against turned roofs must fail.
import assert from 'node:assert/strict';
import { pieceFaces } from '../../src/app/roof-pq.js';
const key = (poly) => poly.map((p) => p.map((c) => Math.round(c * 1e9) / 1e9).join(',')).sort().join(';');
for (const turn of [true, false]) {
  const P = pieceFaces('P', { turn }), Q = pieceFaces('Q', { turn });
  assert.equal(P.filter((f) => f.part === 'in').length, 2 * 4); assert.equal(Q.filter((f) => f.part === 'in').length, 4 * 4);
  // P at the origin, Q at ±2 e_k: each P-hollow face = a Q-roof face moved by the cell offset; each Q-hollow = a P-roof moved
  for (const [A, B] of [[P, Q], [Q, P]]) for (const h of A.filter((f) => f.part === 'in')) {
    const t = [0, 0, 0]; t[h.axis] = 2 * h.sign;                    // the neighbour across this face
    const moved = B.filter((f) => f.part === 'out' && f.axis === h.axis && f.sign === -h.sign).map((f) => key(f.polygon.map((p) => p.map((c, i) => c + t[i]))));
    assert.ok(moved.includes(key(h.polygon)), `hollow (axis ${h.axis}, sign ${h.sign}, turn ${turn}) not matched`);
  }
}
// control: turned P-roofs on x would not fit unturned P-hollows
const Pt = pieceFaces('P', { turn: true }), Qu = pieceFaces('Q', { turn: false });
const h = Pt.find((f) => f.part === 'in'), t = [2 * h.sign, 0, 0];
const moved = Qu.filter((f) => f.part === 'out' && f.axis === 0 && f.sign === -h.sign).map((f) => key(f.polygon.map((p) => p.map((c, i) => c + t[i]))));
assert.ok(!moved.includes(key(h.polygon)), 'control failed: mismatched turn matched');
console.log('roof-pq: every hollow filled by the facing roof (turn on and off); control rejects a mismatched turn');
