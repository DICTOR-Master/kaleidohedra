// Aristotle's Pyramid (DICTO 2026-10-21; paper #44) through the real UI on an iPad: in DICTO's block (Wind, Book Eight),
// opened by the ?open=aristotle link; the five solids' cards (each split into its face pyramids), the draw-apart slider, the three
// fills, the Cut slider (split, cut, the Heptahedron Slider link and its link back), and "Build it yourself" opening the Polyhedraverse kit 'antonius.block'; then the kit's own link ?open=kit:antonius.block.
// No console errors. Screenshots (SHOTS): the pyramids drawn apart, and the golden fix.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { unfold } from './menu-unfold.mjs';
const b = await chromium.launch(); const page = await b.newPage({ viewport: { width: 1024, height: 1366 }, hasTouch: true, isMobile: true });
const errors = []; page.on('pageerror', (e) => errors.push(String(e))); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
page.on('dialog', (d) => d.accept());
const SH = process.env.SHOTS ?? '/tmp', BASE = process.env.BASE_URL ?? 'http://localhost:8000', SITE = process.env.SITE ?? 'kaleidohedra';
// the wizard lists it third, after Every Mix of the Platonic Solids (#47) and The Reuleaux Platonic Solids (#45)
await page.goto(`${BASE}/index.html?site=${SITE}`);
await page.waitForSelector('#welcome-overlay', { state: 'visible' }); await page.keyboard.press('Enter');
await page.waitForSelector('.dim-wizard-overlay.open');
if (!(await page.locator('[data-action="tool:aristotleWorld"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]'); await unfold(page, 'tool:aristotleWorld');
await page.waitForTimeout(500);
const worlds = await page.evaluate(() => [...document.querySelectorAll('[data-action]')].map((e) => e.dataset.action).filter((a) => /World$/.test(a)));
// under its book in the world menu (Book Eight, paper order): after the EKP cell (#8), before the Reuleaux solids (#45)
const at = worlds.indexOf('tool:roofFoldWorld');
assert.ok(at > 0, `the EKP cell listed (${at})`);
assert.deepEqual(worlds.slice(at, at + 3), ['tool:roofFoldWorld', 'tool:aristotleWorld', 'tool:reuleauxWorld'], 'Aristotle after the EKP cell, before the Reuleaux solids (Book Eight, paper order: #8, #44, #45)');
// the link
await page.goto(`${BASE}/index.html?site=${SITE}&open=aristotle&probe`); await page.waitForTimeout(1500);
if (await page.locator('#welcome-overlay').isVisible()) await page.keyboard.press('Enter');
await page.waitForTimeout(2000);
const panel = page.locator('#worldaristotle-panel');
assert.equal(await panel.isVisible(), true, 'opened by link');
const probe = () => page.evaluate(() => window.__aristotleProbe());
if ((await probe()).mode !== 'pyramids') { await panel.locator('[data-ar-mode="pyramids"]').tap(); await page.waitForTimeout(600); }
assert.equal(await panel.locator('[data-ar-solid]').count(), 5, 'five cards');
assert.equal(await panel.locator('[data-ar="build"]').isVisible(), false, 'no kit button among the pyramids');
const FACES = { dodecahedron: 12, icosahedron: 20, cube: 6, tetrahedron: 4, octahedron: 8 };
assert.deepEqual(await panel.locator('[data-ar-solid]').evaluateAll((bs) => bs.map((x) => x.dataset.arSolid)), Object.keys(FACES), 'the cards in D·I·C·T·O order');
for (const k of Object.keys(FACES)) {
  await panel.locator(`[data-ar-solid="${k}"]`).tap(); await page.waitForTimeout(400);
  const st = await probe(); assert.equal(st.solid, k); assert.equal(st.pieces, FACES[k], `${k}: its face pyramids`);
  console.log(k, '-', await panel.locator('.ar-note').textContent());
}
assert.match(await panel.locator('[data-ar-solid="icosahedron"]').textContent(), /Cleo-Icos/, 'the Cleo-Icos named');
await panel.locator('.ar-apart-row input').fill('0'); await page.waitForTimeout(300);
assert.ok((await probe()).offset < 1e-6, 'together');
await panel.locator('.ar-apart-row input').fill('70'); await page.waitForTimeout(500);
assert.ok((await probe()).offset > 0.5, 'drawn apart');
await page.screenshot({ path: `${SH}/aristotle-shot-1.png` });
// Cut (DICTO 2026-12-04), working with Draw apart: the cube's and dodecahedron's face pyramids split into 4 and 5 three-sided pyramids
// (the other three do not split), then the three outer corners of each are cut (see-through), the kept piece #126's DICTO Heptahedron;
// the line under the view follows; at full cut a link opens the Heptahedron Slider, whose link comes back here fully cut.
const SLIM = { dodecahedron: 60, icosahedron: 20, cube: 24, tetrahedron: 4, octahedron: 8 };
const EL = { dodecahedron: '8a5cc4', icosahedron: '3a70cd', cube: '488e48', tetrahedron: 'cd3e28', octahedron: 'e8c852' };
const cut = panel.locator('.ar-cut-row input');
assert.equal(await cut.isVisible(), true, 'the Cut slider');
for (const k of Object.keys(FACES)) {
  await panel.locator(`[data-ar-solid="${k}"]`).tap(); await page.waitForTimeout(300);
  await cut.fill('0'); await page.waitForTimeout(200);
  let st = await probe(); assert.equal(st.pieces, FACES[k], `${k} cut 0`); assert.equal(st.heptaLink, false); assert.match(st.note, /fills space/);
  // element colours at every Cut (DICTO 2026-12-04: "aristotles pyramids should be in element colors")
  assert.deepEqual(st.colours, [EL[k]], `${k} cut 0: in its element colour`);
  await cut.fill('50'); await page.waitForTimeout(300);
  st = await probe(); assert.equal(st.roles.slim, SLIM[k], `${k} split`);
  assert.deepEqual(st.colours, [EL[k]], `${k} split: in its element colour`);
  assert.match(st.note, ['cube', 'dodecahedron'].includes(k) ? new RegExp(`splits into ${k === 'cube' ? 4 : 5}`) : /already three-sided/, `${k} split line`);
  await cut.fill('75'); await page.waitForTimeout(300);
  st = await probe(); assert.equal(st.roles.kept, SLIM[k]); assert.equal(st.roles.corner, 3 * SLIM[k]); assert.equal(st.heptaLink, false); assert.match(st.note, /a third of the way/);
  await cut.fill('100'); await page.waitForTimeout(300);
  st = await probe(); assert.equal(st.heptaLink, true, `${k} full cut: the link`); assert.match(st.note, /fills space by itself \(#126\)/);
  assert.deepEqual(st.colours, [EL[k]], `${k} full cut: in its element colour`);
  console.log(k, 'cut', st.roles, '-', st.note);
}
await page.screenshot({ path: `${SH}/aristotle-shot-cut.png` });
await panel.locator('[data-ar="hepta"]').tap(); await page.waitForTimeout(1500);
if (await page.locator('#leave-dialog:not([hidden])').count()) await page.tap('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]');
await page.waitForSelector('#worldheptaSlider-panel.visible', { timeout: 15000 }); await page.waitForTimeout(800);
assert.equal(await panel.isVisible(), false, 'the Heptahedron Slider opened');
const back = page.locator('#worldheptaSlider-panel [data-chains-link="tool:aristotleWorld:cut"]');
assert.equal(await back.isVisible(), true, 'the link back');
await back.tap(); await page.waitForTimeout(1500);
if (await page.locator('#leave-dialog:not([hidden])').count()) await page.tap('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]');
await page.waitForSelector('#worldaristotle-panel.visible', { timeout: 15000 }); await page.waitForTimeout(800);
assert.equal((await probe()).cut, 100, 'back here, fully cut'); assert.equal((await probe()).heptaLink, true);
await cut.fill('0'); await page.waitForTimeout(300);
// Fills
await panel.locator('[data-ar-mode="fills"]').tap(); await page.waitForTimeout(800);
assert.equal(await panel.locator('.ar-apart-row').isVisible(), false, 'no slider in Fills');
assert.equal(await panel.locator('.ar-cut-row').isVisible(), false, 'no Cut in Fills');
const KINDS = { cube: ['cube'], octet: ['octahedron', 'tetrahedron'], golden: ['icosahedron', 'antonius'] };
for (const f of ['cube', 'octet', 'golden']) {
  await panel.locator(`[data-ar-fill="${f}"]`).tap(); await page.waitForTimeout(600);
  const st = await probe(); assert.equal(st.fill, f); assert.deepEqual(st.kinds.sort(), KINDS[f].sort(), `${f}: its pieces`);
  // the cube pyramids green (two tones by cube), the octet's pyramids red and yellow; the golden fix in the app's tones, no element colour
  if (f === 'octet') assert.deepEqual(st.colours, [EL.tetrahedron, EL.octahedron].sort(), 'octet: red and yellow');
  if (f === 'cube') assert.ok(st.colours.includes(EL.cube) && st.colours.length === 2, `cube fill: green, two tones (${st.colours})`);
  if (f === 'golden') assert.ok(!st.colours.some((c) => Object.values(EL).includes(c)), `golden fix: no element colour (${st.colours})`);
  console.log(f, st.pieces, 'pieces -', await panel.locator('.ar-note').textContent());
}
await page.waitForTimeout(600);
await page.screenshot({ path: `${SH}/aristotle-shot-2.png` });
// Build it yourself: the Cleo-Icos & Antonius kit
const build = panel.locator('[data-ar="build"]');
assert.equal(await build.isVisible(), true, 'Build it yourself on the golden fix');
await build.tap(); await page.waitForTimeout(1500);
if (await page.locator('#leave-dialog:not([hidden])').count()) await page.tap('#leave-dialog [data-choice="keep"]');
await page.waitForTimeout(800);
let kitRow = await page.textContent('.poly-kit-row').catch(() => '');
console.log('build opened:', kitRow); assert.match(kitRow, /Cleo-Icos & Antonius · space filling/);
assert.equal(await panel.isVisible(), false, 'the world closed');
// the kit's own link
await page.goto(`${BASE}/index.html?site=${SITE}&open=kit:antonius.block`); await page.waitForTimeout(1500);
if (await page.locator('#welcome-overlay').isVisible()) await page.keyboard.press('Enter');
await page.waitForTimeout(2000);
kitRow = await page.textContent('.poly-kit-row').catch(() => '');
console.log('kit link opened:', kitRow); assert.match(kitRow, /Cleo-Icos & Antonius · space filling/);
assert.equal(await page.locator('.dim-wizard-overlay.open').count(), 0, 'no wizard over it');
console.log(errors.length ? 'ERRORS ' + errors.join(' | ') : 'no errors'); assert.equal(errors.length, 0);
await b.close(); console.log('aristotle OK', SITE);
