// The RT heptahedron and its mirror twin in Polyhedraverse (DICTO 2026-12-09: "add app pieces"), through the real UI on the
// Polyhedraverse door: 3D → Catalan heptahedra lists both pieces after the RD's two, by name; each piece opens to its details.
// SHOTS: where the screenshots go (rt-heptahedron-*.png).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SHOTS = process.env.SHOTS ?? '/tmp';
const VP = { width: 820, height: 1180 };
const IDS = ['PENTA_DIE_HEPTA_RT_H', 'PENTA_DIE_HEPTA_RT_H_TWIN'], NAMES = ['RT heptahedron', 'RT heptahedron (mirror twin)'];

const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: VP, hasTouch: true, isMobile: true, deviceScaleFactor: 1 });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
page.on('console', (m) => { if (m.type() === 'error' && !/favicon|Failed to load resource|Ignored attempt to cancel a touch/.test(m.text())) errors.push(m.text()); });
page.on('dialog', (d) => d.accept());
const openFamily = async () => {
  await page.goto(`${BASE}/index.html?site=polyhedraverse&probe`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="CATALAN_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const fam = page.locator('[data-family="CATALAN_HEPTAHEDRA"]').first(); await fam.scrollIntoViewIfNeeded();
  await fam.tap(); await page.waitForTimeout(1200);
};
await openFamily();
const ids = await page.$$eval('.dim-wizard-body [data-action^="tool:polyShape:"]', (els) => els.map((e) => e.dataset.action.replace('tool:polyShape:', '')));
const at = ids.indexOf(IDS[0]);
assert.ok(at > 0 && ids[at + 1] === IDS[1], `both RT pieces listed together: ${ids.join(', ')}`);
assert.ok(ids.indexOf('PENTA_DIE_HEPTA_RD_H') >= 0 && ids.indexOf('PENTA_DIE_HEPTA_RD_H') < at, 'after the RD pieces');
const labels = await page.$$eval('.dim-wizard-body [data-action^="tool:polyShape:PENTA_DIE_HEPTA_RT_H"] .dim-wizard-label', (els) => els.map((e) => e.textContent.trim()));
assert.deepEqual(labels, NAMES, 'names in the list');
await page.locator(`[data-action="tool:polyShape:${IDS[0]}"]`).first().scrollIntoViewIfNeeded(); await page.waitForTimeout(500);
await page.screenshot({ path: `${SHOTS}/rt-heptahedron-family-list.png` });
for (const [k, id] of IDS.entries()) {
  if (k) await openFamily();
  const c = page.locator(`[data-action="tool:polyShape:${id}"]`).first(); await c.scrollIntoViewIfNeeded(); await c.tap(); await page.waitForTimeout(1500);
  assert.equal((await page.textContent('.poly-detail-name')).trim(), NAMES[k]);
  await page.screenshot({ path: `${SHOTS}/rt-heptahedron-${k ? 'twin' : 'piece'}-opened.png` });
}
assert.deepEqual(errors, [], 'no page errors');
console.log('rt heptahedron shots: all checks pass');
await browser.close();
