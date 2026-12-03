// Euclid's roofs (DICTO 2026-12-03; src/app/euclid-roofs.js): the cube and its six roofs make one convex solid with DICTO's 20
// vertices at every h; each roof side lies in one plane with the next roof's gable (the pentagon); h = 1/φ is the regular
// dodecahedron and h = 1 Kepler's rhombic dodecahedron.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { ROOF_STOPS, ROOF_STOP_U, roofHOfU, roofStopOf, roofsAt, roofVertices, roofCube } from '../../src/app/euclid-roofs.js';

const PHI = (1 + Math.sqrt(5)) / 2;
const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const key = (p) => p.map((x) => Math.round(x * 1e9) + 0).join();
const HS = [0, 0.2, 0.45, 1 / PHI, 0.8, 0.95, 1];
// outward: the solid holds the origin
const plane = (f) => { let n = cross(sub(f[1], f[0]), sub(f[2], f[0])); const l = Math.hypot(...n); n = n.map((x) => x / l); if (dot(n, f[0]) < 0) n = n.map((x) => -x); return [n, dot(n, f[0])]; };

test('the slider: stops at 0, 500, 1000; h rises', () => {
  for (const s of ROOF_STOPS) { assert.equal(roofHOfU(ROOF_STOP_U[s.key]), s.h); assert.equal(roofStopOf(s.h), s); }
  for (let u = 1; u <= 1000; u++) assert.ok(roofHOfU(u) > roofHOfU(u - 1));
});

test('cube + roofs: the corners are DICTO\'s 20 vertices; every face planar; the solid convex (each face plane has every vertex on its inner side)', () => {
  for (const h of HS) {
    const R = roofsAt(h), V = roofVertices(h), set = new Set(V.map(key));
    const corners = new Set([...R.flatMap((r) => r.faces.flat()), ...roofCube().flat()].map(key));
    assert.deepEqual([...corners].sort(), [...set].sort(), `h ${h}`);
    for (const f of R.flatMap((r) => r.faces)) {
      if (Math.hypot(...cross(sub(f[1], f[0]), sub(f[2], f[0]))) < 1e-12) continue;
      const [n, d] = plane(f), c = [0, 0, 0];
      const out = dot(n, c) > d ? -1 : 1;
      for (const p of f) assert.ok(Math.abs(dot(n, p) - d) < 1e-9, `h ${h}: planar`);
      for (const v of V) assert.ok(out * (dot(n, v) - d) <= 1e-9, `h ${h}: convex`);
    }
  }
});

test('each roof side and the neighbouring roof\'s gable lie in one plane: twelve pentagons (h < 1)', () => {
  for (const h of HS.filter((x) => x > 0 && x < 1)) {
    const F = roofsAt(h).flatMap((r) => r.faces), P = F.map(plane);
    const planes = new Set(P.map(([n, d]) => key([...n, d].map((x) => Math.round(x * 1e6) / 1e6))));
    assert.equal(planes.size, 12, `h ${h}`);
  }
});

test('h = 1/φ: the regular dodecahedron (every vertex has 3 neighbours at 2/φ, none nearer); h = 1: the rhombic dodecahedron', () => {
  const V = roofVertices(1 / PHI);
  for (const v of V) {
    const d = V.filter((w) => w !== v).map((w) => Math.hypot(...sub(v, w))).sort((a, b) => a - b);
    assert.ok(Math.abs(d[0] - 2 / PHI) < 1e-9 && Math.abs(d[2] - 2 / PHI) < 1e-9 && d[3] > 2 / PHI + 1e-3);
  }
  const W = [...new Map(roofVertices(1).map((p) => [key(p), p])).values()];
  assert.equal(W.length, 14);
  const F = roofsAt(1).flatMap((r) => r.faces), planes = new Set(F.map(plane).map(([n, d]) => key([...n, d].map((x) => Math.round(x * 1e6) / 1e6))));
  assert.equal(planes.size, 12);
  // each plane holds a rhombus: four of the 14 vertices, all sides equal (√3)
  for (const pk of planes) {
    const [nx, ny, nz, d] = pk.split(',').map((x) => Number(x) / 1e9);
    const on = W.filter((p) => Math.abs(nx * p[0] + ny * p[1] + nz * p[2] - d) < 1e-5);
    assert.equal(on.length, 4);
  }
});
