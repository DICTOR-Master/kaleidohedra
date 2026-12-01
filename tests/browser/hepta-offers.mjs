// LOOK FIRST (DICTO 2 Dec: "the app currently offers irrelevant pieces and placements"): what Polyhedraverse offers after one
// DICTO Heptahedron is placed, as DICTO sees it. No assertions on content; screenshots + the offered names, read-only.
import { chromium } from 'playwright';
const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SHOTS = process.env.SHOTS ?? '/tmp', SHAPE = process.env.SHAPE ?? 'DICTO_HEPTA_C';
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 820, height: 1180 }, hasTouch: true, isMobile: true, deviceScaleFactor: 1 });
const page = await ctx.newPage(); const errors = [];
page.on('pageerror', (e) => errors.push(String(e))); page.on('dialog', (d) => d.accept());
await page.goto(`${BASE}/index.html?site=polyhedraverse&probe`);
await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
const c = page.locator(`[data-action="tool:polyShape:${SHAPE}"]`).first(); await c.scrollIntoViewIfNeeded(); await c.tap(); await page.waitForTimeout(900);
await page.tap('.poly-detail-build'); await page.waitForTimeout(3000);
for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.tap('#leave-dialog [data-choice="continue"], #leave-dialog [data-choice="keep"]'); await page.waitForTimeout(700); break; } await page.waitForTimeout(300); }
const st = async () => page.evaluate(() => { const s = window.__polyProbe?.state?.(); return s ? { nodes: s.nodes.map((n) => n.shape), keys: Object.keys(s) } : null; });
await page.screenshot({ path: `${SHOTS}/offers-0-start.png` });
await page.touchscreen.tap(410, 585); await page.waitForTimeout(2500);
console.log('after build:', JSON.stringify(await st()));
await page.locator('#poly-panel, .poly-panel').first().waitFor({ timeout: 3000 }).catch(() => {});
console.log('buttons:', (await page.locator('button:visible').allTextContents()).map((t) => t.trim()).filter(Boolean).join(' | ').slice(0, 800));
console.log('panel:', (await page.locator('.poly-panel, #poly-panel, .poly-golden').allTextContents()).map((t) => t.trim()).filter(Boolean).join(' | ').slice(0, 1500));
await page.screenshot({ path: `${SHOTS}/offers-1-hints.png` });
if (await page.locator('[data-best]').count()) {
  await page.tap('[data-best]'); await page.waitForTimeout(6000);
  console.log('best fits:', (await page.locator('[data-best-pick]').allTextContents()).join(' | '));
  await page.screenshot({ path: `${SHOTS}/offers-2-bestfits.png` });
} else console.log('no Best fits button');
console.log('page errors:', JSON.stringify(errors));
await browser.close();
