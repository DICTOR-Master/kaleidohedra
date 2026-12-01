// DICTO 2026-12-02: the DICTO Heptahedra rule offers and step-by-step recipes, through the real UI (branch test, not live).
// Shots: (1) one C piece, Best fits = the rule's moves, named; no Star step / DICTO Vacuus rows; (2) the recipe list in the
// family; (3) the rhombic dodecahedron recipe after 1 step and after 10 taps on its ghost.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SHOTS = process.env.SHOTS ?? '/tmp';
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 820, height: 1180 }, hasTouch: true, isMobile: true, deviceScaleFactor: 1 });
const page = await ctx.newPage(); const errors = [];
page.on('pageerror', (e) => errors.push(String(e))); page.on('dialog', (d) => d.accept());
page.on('console', (m) => { if (m.type() === 'warning') console.log('WARN', m.text()); if (m.type() === 'error' && !/favicon|Failed to load resource|Ignored attempt/.test(m.text())) errors.push(m.text()); });
const family = async () => {
  await page.goto(`${BASE}/index.html?site=polyhedraverse&probe`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
};
const keep = async () => { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.tap('#leave-dialog [data-choice="continue"], #leave-dialog [data-choice="keep"]'); await page.waitForTimeout(700); return; } await page.waitForTimeout(300); } };
// (1)
await family();
const c = page.locator('[data-action="tool:polyShape:DICTO_HEPTA_C"]').first(); await c.scrollIntoViewIfNeeded(); await c.tap(); await page.waitForTimeout(900);
await page.tap('.poly-detail-build'); await page.waitForTimeout(2500); await keep();
await page.touchscreen.tap(410, 585); await page.waitForTimeout(2000);
const rows = (await page.locator('button:visible').allTextContents()).map((t) => t.trim());
console.log('rows:', rows.filter(Boolean).join(' | '));
assert.ok(!rows.some((r) => /Star step|Vacuus/.test(r)), 'no Star step / Vacuus rows');
await page.tap('[data-best]'); await page.waitForTimeout(3000);
const offers = await page.locator('[data-best-pick]').allTextContents(); console.log('offers:', offers.join(' | '));
await page.screenshot({ path: `${SHOTS}/rule-1-offers.png` }); console.log('errors so far:', JSON.stringify(errors).slice(0, 600)); console.log('status:', await page.locator('.poly-best-status').allTextContents(), 'pressed:', await page.locator('[data-best]').getAttribute('aria-pressed'));
assert.ok(offers.some((o) => /mirror at the hexagon/.test(o)), 'the mirror is offered'); assert.ok(offers.length > 0 && offers.every((o) => /turn about|flip, hexagon|slide along|mirror at the hexagon/.test(o)), 'rule moves only');
await page.screenshot({ path: `${SHOTS}/rule-1-offers.png` });
await page.tap('[data-best-pick="0"]'); await page.waitForTimeout(1500);
console.log('after tapping offer 1:', JSON.stringify((await page.evaluate(() => window.__polyProbe.state())).nodes.length));
await page.screenshot({ path: `${SHOTS}/rule-1b-after-tap.png` });
// (2)
await family();
const kits = await page.locator('[data-section="kits-hepta"] [data-kit]').evaluateAll((els) => els.map((e) => e.dataset.kit));
console.log('recipes listed:', kits.join(', ')); assert.equal(kits.length, 11);
await page.locator('[data-section="kits-hepta"]').scrollIntoViewIfNeeded(); await page.screenshot({ path: `${SHOTS}/rule-2-recipes.png` });
// (3)
const k = page.locator('[data-kit="hepta.C_rhombic_dodecahedron"]'); await k.scrollIntoViewIfNeeded(); await k.tap(); await page.waitForTimeout(2500); await keep();
await page.waitForTimeout(1500); await page.screenshot({ path: `${SHOTS}/rule-3-rd-step1.png` });
for (let i = 0; i < 10; i++) { const g = await page.evaluate(() => window.__polyProbe.ghosts()); assert.equal(g.filter(Boolean).length, 1, 'one ghost: the next step'); await page.touchscreen.tap(g[0].x, g[0].y); await page.waitForTimeout(700); }
const n = (await page.evaluate(() => window.__polyProbe.state())).nodes.length; console.log('RD recipe after 10 ghost placements:', n);
await page.waitForTimeout(1200); await page.screenshot({ path: `${SHOTS}/rule-3-rd-step11.png` });
console.log('page errors:', JSON.stringify(errors)); assert.deepEqual(errors, []);
console.log('FINAL ok'); await browser.close();
