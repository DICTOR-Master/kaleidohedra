// The DICTO Heptahedra family in Polyhedraverse (DICTO 2026-11-30, paper #126), through the real UI on the Polyhedraverse door:
//  - DICTO → 3D+ → DICTO Heptahedra (#126) lists the five pieces D I C T O by their names, in DICTO's livery; the T piece's details
//    carry the #126 credit and DICTO DOI;
//  - two builds placed exactly as the app places them (krp-core faceAttach): the T piece with a truncated tetrahedron on its
//    hexagon; two O pieces meeting hexagon to hexagon (the point reflection: a parallelepiped, here a cube) and the same pair
//    moved by one lattice step, so two parallelepipeds side by side. Hints off, so only the build shows.
// SHOTS: where the screenshots go (hepta-*.png).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import * as THREE from 'three';
import { POLYHEDRA, HEPTA_TETRAHEDRON, heptaCell } from '../../src/krp-core/src/polyhedra/index.js';
import { faceAttachOptions } from '../../src/krp-core/src/assembly/faceAttach.js';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SHOTS = process.env.SHOTS ?? '/tmp';
const VP = { width: 820, height: 1180 };
const NAMES = ['D', 'I', 'C', 'T', 'O'].map((k, i) => `DICTO Heptahedron ${k} (${['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron'][i]})`);
const node = (b, shape, position, quaternion = [0, 0, 0, 1]) => b.push({ id: `n${b.length}`, shape, transform: { position, quaternion } });
const hexOf = (S) => S.faces.findIndex((f) => f.length === 6);

// T piece + truncated tetrahedron on its hexagon
const BUILD_T = (() => {
  const b = []; node(b, 'DICTO_HEPTA_T', [0, 0, 0]);
  const T = POLYHEDRA.DICTO_HEPTA_T, S = POLYHEDRA.TRUNCATED_TETRAHEDRON;
  const o = faceAttachOptions(T, hexOf(T), new THREE.Matrix4(), S, [S.faces.findIndex((f) => f.length === 6)])[0];
  node(b, 'TRUNCATED_TETRAHEDRON', o.position.toArray(), o.quaternion.toArray());
  // the whole build turned so the joint is seen from the side (the camera looks along a fixed direction)
  const G = new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(...o.position.toArray()).normalize(), new THREE.Vector3(1, -0.35, 0).normalize());
  for (const n of b) {
    n.transform.position = new THREE.Vector3(...n.transform.position).applyQuaternion(G).toArray();
    n.transform.quaternion = G.clone().multiply(new THREE.Quaternion(...n.transform.quaternion)).toArray();
  }
  return b;
})();
// O piece + its point reflection (hexagon to hexagon), and the pair again one lattice step along a1
const BUILD_O = (() => {
  const S = POLYHEDRA.DICTO_HEPTA_O, hi = hexOf(S), T = HEPTA_TETRAHEDRON.O, { a, centre } = heptaCell(T);
  const n = (v) => Math.round(v * 1e9) / 1e9;
  // the turn that is the point reflection: its corners are the piece's corners reflected through the cell centre (catalogued frame)
  const mean = (P) => P.reduce((s, p) => s.map((x, i) => x + p[i] / P.length), [0, 0, 0]);
  const Hraw = [T[0], ...[1, 2, 3].flatMap((i) => [0, 1, 2, 3].filter((j) => j !== i).map((j) => T[i].map((x, k) => (2 * x + T[j][k]) / 3)))];
  const m = mean(Hraw), cc = centre.map((x, k) => x - m[k]);
  const want = S.vertices.map((v) => v.map((x, k) => n(2 * cc[k] - x)).join(','));
  const o = faceAttachOptions(S, hi, new THREE.Matrix4(), S, [hi]).find((op) => {
    const got = S.vertices.map((v) => new THREE.Vector3(...v).applyQuaternion(op.quaternion).add(op.position).toArray().map(n).join(','));
    return got.every((g) => want.includes(g));
  });
  assert.ok(o, 'the reflection turn');
  const b = [];
  for (const t of [[0, 0, 0], a[0]]) {
    node(b, 'DICTO_HEPTA_O', t);
    node(b, 'DICTO_HEPTA_O', o.position.toArray().map((x, k) => x + t[k]), o.quaternion.toArray());
  }
  return b;
})();

const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: VP, hasTouch: true, isMobile: true, deviceScaleFactor: 1 });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
page.on('console', (m) => { if (m.type() === 'error' && !/favicon|Failed to load resource|Ignored attempt to cancel a touch/.test(m.text())) errors.push(m.text()); });
page.on('dialog', (d) => d.accept());
const keep = async () => { for (let k = 0; k < 8; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.tap('#leave-dialog [data-choice="continue"], #leave-dialog [data-choice="keep"]'); await page.waitForTimeout(700); return; } await page.waitForTimeout(400); } };
const openWizard = async () => {
  await page.goto(`${BASE}/index.html?site=polyhedraverse&probe`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
};
// ---- the family and a piece's details ----
await openWizard();
const fam = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await fam.scrollIntoViewIfNeeded();
assert.match(await fam.textContent(), /DICTO Heptahedra \(#126\)/, 'family row');
await fam.tap(); await page.waitForTimeout(1200);
const labels = await page.$$eval('.dim-wizard-body [data-action^="tool:polyShape:DICTO_HEPTA_"] .dim-wizard-label', (els) => els.map((e) => e.textContent.trim()));
assert.deepEqual(labels, NAMES, 'family list');
assert.equal(await page.locator('.dim-wizard-body [data-action^="tool:polyShape:DICTO_HEPTA_"].dicto-gold').count(), 5, "in DICTO's livery");
await page.screenshot({ path: `${SHOTS}/hepta-family.png` });
const card = page.locator('[data-action="tool:polyShape:DICTO_HEPTA_T"]').first(); await card.scrollIntoViewIfNeeded(); await card.tap(); await page.waitForTimeout(1200);
assert.equal((await page.textContent('.poly-detail-name')).trim(), NAMES[3]);
const credit = await page.textContent('[data-credit="hepta"]');
assert.ok(credit.includes('#126') && credit.includes('10.5281/zenodo.24698638') && credit.includes('Conway'), `credit: ${credit}`);
await page.screenshot({ path: `${SHOTS}/hepta-detail-T.png` });

// ---- the builds ----
for (const [name, build, shape] of [['build-O-two-parallelepipeds', BUILD_O, 'DICTO_HEPTA_O'], ['build-T-truncated-tetrahedron', BUILD_T, 'DICTO_HEPTA_T']]) {
  await page.evaluate((bld) => { for (const k of Object.keys(localStorage)) if (k.endsWith('poly-world')) localStorage.setItem(k, JSON.stringify({ version: 1, nodes: bld, connections: [], view: { hints: false } })); }, build);
  await openWizard();
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
  const c = page.locator(`[data-action="tool:polyShape:${shape}"]`).first(); await c.scrollIntoViewIfNeeded(); await c.tap(); await page.waitForTimeout(900);
  await page.tap('.poly-detail-build'); await page.waitForTimeout(2500); await keep();
  const st = await page.evaluate(() => window.__polyProbe.state());
  assert.ok(st.nodes.length >= build.length, `${name}: the build is there (${st.nodes.length})`);
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${SHOTS}/hepta-${name}.png` });
  console.log(`${name}: ${st.nodes.map((n) => n.shape).join(', ')}`);
}
assert.deepEqual(errors, [], 'no page errors');
console.log('hepta shots: all checks pass');
await browser.close();
