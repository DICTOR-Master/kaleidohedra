// DICTO 2026-12-02 play-test: one ghost at a time, skin by skin; after a complete skin two ghosts (star skin, pit filling).
// Through the real UI with the mouse (PC). C piece: (1) one piece: exactly one ghost, no Best fits; (2) a click on the build places
// nothing; (3) clicking the ghost 23 times completes the body (24 pieces); (4) then exactly two ghosts; clicking the star one
// starts a star skin: one ghost again; (5) right-click removes a piece. Screenshots at each stage. FINAL ok only if all hold.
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
const hud = async () => (await page.locator('#hud-prompt').allTextContents()).join(' ').trim();
await page.goto(`${BASE}/index.html?site=polyhedraverse&probe`);
await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.click('.dim-wizard-card-btn[data-dim="3D"]');
const fam = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await fam.scrollIntoViewIfNeeded(); await fam.click(); await page.waitForTimeout(900);
const c = page.locator('[data-action="tool:polyShape:DICTO_HEPTA_C"]').first(); await c.scrollIntoViewIfNeeded(); await c.click(); await page.waitForTimeout(900);
await page.click('.poly-detail-build'); await page.waitForTimeout(2500);
for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="continue"], #leave-dialog [data-choice="keep"]'); await page.waitForTimeout(700); } }
for (const [x, y] of [[640, 330], [640, 300], [640, 360]]) { if (await count()) break; await page.mouse.click(x, y); await page.waitForTimeout(1500); }
assert.equal(await count(), 1, 'one piece placed'); await page.waitForTimeout(1200);
// (1)
let g = await ghosts(); const best = await page.locator('[data-best]:visible').count();
console.log(`(1) one piece: ghosts ${g.length}, Best fits button ${best}`); assert.equal(g.length, 1); assert.equal(best, 0);
await page.screenshot({ path: `${SHOTS}/skin-1-one-ghost.png` });
// (2) a click on the build places nothing
// a point of the built piece away from the ghost (where the see-through ghost lies in front, a click is a click on the ghost)
let p0 = null, best0 = -1; const gg = (await ghosts())[0];
for (const f of await probe('faces', 0)) { if ((await probe('facing', 0, f)) < 0.2) continue; const q = await probe('face', 0, f); const dd = Math.hypot(q.x - gg.x, q.y - gg.y); if (dd > best0) { best0 = dd; p0 = q; } }
await page.mouse.click(p0.x, p0.y); await page.waitForTimeout(900);
console.log(`(2) clicked the build: pieces ${await count()}, note "${await hud()}"`); assert.equal(await count(), 1);
// (3) click the ghost until the body is complete
for (let i = 0; i < 23; i++) { g = await ghosts(); assert.equal(g.length, 1, `one ghost at step ${i}`); await page.mouse.click(g[0].x, g[0].y); await page.waitForTimeout(450); }
await page.waitForTimeout(800);
console.log(`(3) after 23 ghost clicks: pieces ${await count()}, note "${await hud()}"`); assert.equal(await count(), 24);
await page.screenshot({ path: `${SHOTS}/skin-2-body-complete.png` });
// (4) two ghosts now; the star one (blue) starts a star skin
g = await ghosts(); console.log(`(4) ghosts after the body: ${g.length}`); assert.equal(g.length, 2);
await page.mouse.click(g[0].x, g[0].y); await page.waitForTimeout(900);
const g2 = await ghosts(); console.log(`    clicked the first: pieces ${await count()}, ghosts ${g2.length}, note "${await hud()}"`); assert.equal(await count(), 25); assert.equal(g2.length, 1);
await page.screenshot({ path: `${SHOTS}/skin-3-star-started.png` });
// (4b) DICTO: "highlight side I touch": click a side of the build; the note says whether the ghost moved there
{ let best = null, bd = -1; const gs = await ghosts();
  for (let k = 0; k < 6; k++) for (const f of await probe('faces', k)) { if ((await probe('facing', k, f)) < 0.3) continue; const q = await probe('face', k, f); const d = Math.min(...gs.map((g) => Math.hypot(q.x - g.x, q.y - g.y))); if (d > bd) { bd = d; best = q; } }
  const before = await count(); await page.mouse.click(best.x, best.y); await page.waitForTimeout(900);
  const note = await hud(), gn = await ghosts();
  console.log(`(4b) touched a side: pieces ${await count()} (was ${before}), ghosts ${gn.length}, note "${note}"`);
  assert.equal(await count(), before, 'touching places nothing'); assert.ok(/this side/.test(note), 'the note answers for the side');
  await page.screenshot({ path: `${SHOTS}/skin-4-touched.png` }); }
// (5) right-click removes
const f1 = (await probe('faces', 3))[0], p1 = await probe('face', 3, f1); await page.mouse.click(p1.x, p1.y, { button: 'right' }); await page.waitForTimeout(1200);
console.log(`(5) right-click: pieces ${await count()}`); assert.equal(await count(), 24);
// (6) DICTO: "always clearing should properly clear": Clear World, then nothing left and a new build starts fresh
await page.click('#clear-world-toggle'); await page.waitForTimeout(1500);
const gc = await ghosts(); console.log(`(6) after Clear World: pieces ${await count()}, ghosts ${gc.length}`);
await page.screenshot({ path: `${SHOTS}/skin-5-cleared.png` });
assert.equal(await count(), 0, 'no pieces after clearing'); assert.equal(gc.length, 0, 'no ghosts after clearing');
const c2 = page.locator('[data-action="tool:polyShape:DICTO_HEPTA_C"]').first();
if (await c2.count()) { await c2.scrollIntoViewIfNeeded().catch(() => {}); }
for (const [x, y] of [[640, 330], [640, 300], [640, 360]]) { if (await count()) break; await page.mouse.click(x, y); await page.waitForTimeout(1500); }
const g6 = await ghosts(); console.log(`    a new first piece: pieces ${await count()}, ghosts ${g6.length}`);
if (await count()) { const f = (await probe('faces', 0))[0], q = await probe('face', 0, f); await page.mouse.click(q.x, q.y); await page.waitForTimeout(700); console.log(`    note: "${await hud()}"`); }
await page.screenshot({ path: `${SHOTS}/skin-6-fresh.png` });
console.log('page errors:', JSON.stringify(errors)); assert.deepEqual(errors, []);
console.log('FINAL ok'); await browser.close();
