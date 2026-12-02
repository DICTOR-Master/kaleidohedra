// DICTO 2026-12-02 play-test: "not offered pits on dodecahedron, still seems like old construction". Two ways to start a D build,
// through the real UI (PC mouse): (a) one D piece placed by hand, then the ghost clicked until the body (60) is complete: how many
// ghosts then (2 = star + pit)? (b) the D body recipe from the kits list, its ghost clicked to the end: how many ghosts then?
import { chromium } from 'playwright';
const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SHOTS = process.env.SHOTS ?? '/tmp';
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
const page = await ctx.newPage(); const errors = [];
page.on('pageerror', (e) => errors.push(String(e))); page.on('dialog', (d) => d.accept());
const probe = (f, ...a) => page.evaluate(([f, a]) => window.__polyProbe[f](...a), [f, a]);
const count = async () => (await probe('state')).nodes.length;
const ghosts = async () => (await probe('ghosts')).filter(Boolean);
const hud = async () => (await page.locator('#hud-prompt').allTextContents()).join(' ').trim();
async function family() {
  await page.goto(`${BASE}/index.html?site=polyhedraverse&probe`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.click('.dim-wizard-card-btn[data-dim="3D"]');
  const fam = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await fam.scrollIntoViewIfNeeded(); await fam.click(); await page.waitForTimeout(900);
}
const keep = async () => { for (let k = 0; k < 6; k++) if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="continue"], #leave-dialog [data-choice="keep"]'); await page.waitForTimeout(700); } };
async function clickGhosts(max) { for (let i = 0; i < max; i++) { const g = await ghosts(); if (g.length !== 1) return; await page.mouse.click(g[0].x, g[0].y); await page.waitForTimeout(350); } }
// (a)
await family();
const d = page.locator('[data-action="tool:polyShape:DICTO_HEPTA_D"]').first(); await d.scrollIntoViewIfNeeded(); await d.click(); await page.waitForTimeout(900);
await page.click('.poly-detail-build'); await page.waitForTimeout(2500); await keep();
for (const [x, y] of [[640, 330], [640, 300], [640, 360]]) { if (await count()) break; await page.mouse.click(x, y); await page.waitForTimeout(1500); }
await clickGhosts(70); await page.waitForTimeout(800);
console.log(`(a) D by hand: pieces ${await count()}, ghosts after the body ${(await ghosts()).length}, note "${await hud()}"`);
await page.screenshot({ path: `${SHOTS}/d-a-by-hand.png` });
// (b)
await page.click('#clear-world-toggle'); await page.waitForTimeout(1200);
await family();
const k = page.locator('[data-kit="hepta.D_body"]'); await k.scrollIntoViewIfNeeded(); await k.click(); await page.waitForTimeout(2500); await keep();
await page.waitForTimeout(1200); await clickGhosts(70); await page.waitForTimeout(800);
console.log(`(b) D body recipe: pieces ${await count()}, ghosts after the recipe ${(await ghosts()).length}, note "${await hud()}"`);
await page.screenshot({ path: `${SHOTS}/d-b-recipe.png` });
// (c) DICTO screenshot 2 Dec: the D body + flips recipe: no Best fits button, exactly one ghost while the recipe runs
await page.click('#clear-world-toggle'); await page.waitForTimeout(1200);
await family();
const k2 = page.locator('[data-kit="hepta.D_body_flips"]'); await k2.scrollIntoViewIfNeeded(); await k2.click(); await page.waitForTimeout(2500); await keep();
await page.waitForTimeout(1200);
await clickGhosts(70); await page.waitForTimeout(800);
const gc = await ghosts();
console.log(`(c) D body + flips recipe, body done by its ghost: pieces ${await count()}, ghosts ${gc.length} (2 = star + pit), Best fits buttons ${await page.locator('[data-best]:visible').count()}, note "${await hud()}"`);
await page.screenshot({ path: `${SHOTS}/d-c-recipe-flips.png` });
console.log('page errors:', JSON.stringify(errors));
await browser.close();
