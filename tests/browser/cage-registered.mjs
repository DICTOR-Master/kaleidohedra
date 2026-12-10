// C60 placements by registration (DICTO 2026-12-11): through the real build, the C60 piece's three pentagon partners and its flip attach;
// a pose that only the pairwise check allowed (an "inverted" third placement) is refused. 1400×1000, probe on.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
const BASE = process.env.BASE_URL ?? 'http://localhost:8000';
const b = await chromium.launch(), page = await b.newPage({ viewport: { width: 1400, height: 1000 } }), errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
let checks = 0; const ok = (c, m) => { assert.ok(c, m); checks++; console.log(`ok  ${m}`); };
await page.goto(`${BASE}/index.html?probe&site=polyhedraverse`); await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 });
await page.keyboard.press('Enter'); await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 }); await page.waitForTimeout(700);
await page.locator('[data-family="FULLERENE_HEPTAHEDRA"]').first().click(); await page.waitForTimeout(800);
await page.locator('.dim-wizard-piece[data-action="tool:polyShape:FULL_HEPTA_C60_SOLID"]').first().click(); await page.waitForTimeout(800);
await page.locator('.poly-detail-pair[data-shape="FULL_HEPTA_C60_K"]').first().click(); await page.waitForTimeout(800);
await page.locator('.poly-detail-build').first().click(); await page.waitForTimeout(3000);
for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); await page.waitForTimeout(600); } }
await page.mouse.click(700, 520); await page.waitForTimeout(2500);
const r = await page.evaluate(async () => { try {
  const pr = window.__polyBuildProbes.find((q) => q.count() > 0), K = 'FULL_HEPTA_C60_K';
  const first = [3, 4, 5, pr.hexFace(0)].map((fi) => pr.attach(0, fi, K));
  // on the flip (node 4): every face, how many attach (registered only); the pairwise-only poses are the ones refused
  const n = pr.count(), onFlip = [0, 1, 2, 3, 4, 5, 6].map((fi) => pr.attach(4, fi, K));
  return { first, onFlip, added: pr.count() - n }; } catch (e) { return { err: String(e.stack).slice(0, 900) }; }
});
console.log(JSON.stringify(r));
ok(r.first.every(Boolean), 'the C60 piece takes its three pentagon partners and its flip');
// on the flip, the verified build has a shell 1 copy at each of its three pit walls and nothing on its pentagons (its hexagon is taken)
ok(JSON.stringify(r.onFlip) === JSON.stringify([true, true, true, false, false, false, false]), `on the flip exactly the verified build's pieces: ${JSON.stringify(r.onFlip)}`);
ok(errors.length === 0, `no page errors (${errors.slice(0, 2).join(' | ')})`);
await b.close(); console.log(`FINAL ok (${checks} checks)`);
