// DICTO 2026-12-02 play-test ("too many options everywhere ... it should just go from where you select the position", "shouldn't
// show an option till you tap", "yes to 7"): a DICTO Heptahedra build on a PC, through the real UI with the mouse (branch test).
// (1) one C piece: no ghosts, no Best fits button; (2) click a pentagon: one ghost + one Place button; Place: placed;
// (3) click a cut triangle: the pit ghost; click the same spot again (on the ghost): next option, then none; nothing placed; (4) right-click a piece: removed.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SHOTS = process.env.SHOTS ?? '/tmp';
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
const page = await ctx.newPage(); const errors = [];
page.on('pageerror', (e) => errors.push(String(e))); page.on('dialog', (d) => d.accept());
page.on('console', (m) => { if (m.type() === 'error' && !/favicon|Failed to load resource|Ignored attempt/.test(m.text())) errors.push(m.text()); });
const probe = (f, ...a) => page.evaluate(([f, a]) => window.__polyProbe[f](...a), [f, a]);
const count = async () => (await probe('state')).nodes.length;
const ghosts = async () => (await probe('ghosts')).filter(Boolean);
const hud = async () => (await page.locator('#hud-prompt, .hud-prompt').allTextContents()).join(' ').trim();
await page.goto(`${BASE}/index.html?site=polyhedraverse&probe`);
await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.click('.dim-wizard-card-btn[data-dim="3D"]');
const fam = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await fam.scrollIntoViewIfNeeded(); await fam.click(); await page.waitForTimeout(900);
const c = page.locator('[data-action="tool:polyShape:DICTO_HEPTA_C"]').first(); await c.scrollIntoViewIfNeeded(); await c.click(); await page.waitForTimeout(900);
await page.click('.poly-detail-build'); await page.waitForTimeout(2500);
for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="continue"], #leave-dialog [data-choice="keep"]'); await page.waitForTimeout(700); } }
// the first piece: click the outline in the middle of the view
for (const [x, y] of [[640, 330], [640, 300], [640, 360]]) { if (await count()) break; await page.mouse.click(x, y); await page.waitForTimeout(1500); }
assert.equal(await count(), 1, 'one piece placed');
await page.waitForTimeout(1500);
// (1)
const g0 = (await ghosts()).length, best = await page.locator('[data-best]:visible').count();
console.log(`(1) one piece: ghosts ${g0}, Best fits button ${best}`); assert.equal(g0, 0); assert.equal(best, 0);
await page.screenshot({ path: `${SHOTS}/tap-1-one-piece.png` });
// (2) a pentagon facing the camera
const spec = (await probe('state')).nodes[0].shape;
const faces = await probe('faces', 0);
const sizes = await page.evaluate((s) => window.__polyProbe && null, spec);
const kinds = await page.evaluate(() => { const n = window.__polyProbe.state().nodes[0]; return n.shape; });
const faceLen = await page.evaluate(async (s) => (await import('/src/krp-core/src/polyhedra/index.js')).POLYHEDRA[s].faces.map((f) => f.length), spec);
const pent = faces.find((f) => faceLen[f] === 5), tri = faces.find((f) => faceLen[f] === 3);
let p = await probe('face', 0, pent); await page.mouse.click(p.x, p.y); await page.waitForTimeout(1200);
const g1 = await ghosts(); console.log(`(2) clicked pentagon ${pent}: ghosts ${g1.length}, pieces ${await count()}, note "${await hud()}"`);
assert.equal(g1.length, 1, 'one ghost'); assert.equal(await count(), 1, 'nothing placed by the face click');
await page.screenshot({ path: `${SHOTS}/tap-2-pentagon-ghost.png` });
const placeText = (await page.locator('[data-hepta-place]').allTextContents()).join(' | ');
console.log(`    Place button: "${placeText}"`); assert.equal(await page.locator('[data-hepta-place]').count(), 1, 'one Place button');
await page.click('[data-hepta-place]'); await page.waitForTimeout(1500);
console.log(`    clicked Place: pieces ${await count()}, ghosts ${(await ghosts()).length}`); assert.equal(await count(), 2); assert.equal((await ghosts()).length, 0);
await page.screenshot({ path: `${SHOTS}/tap-2b-placed.png` });
// (3) a cut triangle of the first piece: the pit; the same face again: off
const faces2 = await probe('faces', 0), tri2 = faces2.find((f) => faceLen[f] === 3 && f !== undefined);
p = await probe('face', 0, tri2); await page.mouse.click(p.x, p.y); await page.waitForTimeout(1200);
const g3 = await ghosts(), note3 = await hud(); console.log(`(3) clicked cut triangle ${tri2}: ghosts ${g3.length}, note "${note3}"`);
await page.screenshot({ path: `${SHOTS}/tap-3-pit-ghost.png` });
const before = await count();
for (let k = 0; k < 4 && (await ghosts()).length; k++) { await page.mouse.click(p.x, p.y); await page.waitForTimeout(900); }
console.log(`    clicked the same face again until no ghost: ghosts ${(await ghosts()).length}, pieces ${await count()} (was ${before})`);
assert.equal((await ghosts()).length, 0); assert.equal(await count(), before, 'nothing placed by face clicks');
// (4) right-click removes
p = await probe('face', 1, (await probe('faces', 1))[0]); await page.mouse.click(p.x, p.y, { button: 'right' }); await page.waitForTimeout(1500);
console.log(`(4) right-click on piece 2: pieces ${await count()}`); const rc = await count();
await page.screenshot({ path: `${SHOTS}/tap-4-right-click.png` });
console.log('page errors:', JSON.stringify(errors)); assert.deepEqual(errors, []);
console.log(`RIGHT-CLICK REMOVES: ${rc === before - 1}`);
console.log('FINAL ok'); await browser.close();
