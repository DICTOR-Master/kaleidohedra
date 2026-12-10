// Heptahedra families by destination shape (DICTO 2026-12-10): each family lists one entry per shape built, the pieces open from
// the shape's details ("Built from"), through the real UI (1400×1000).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-dest-shots';
mkdirSync(SH, { recursive: true });
const b = await chromium.launch();
let checks = 0;
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; console.log(`ok  ${msg}`); };
const page = await b.newPage({ viewport: { width: 1400, height: 1000 } });
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
await page.goto(`${BASE}/index.html?probe&site=polyhedraverse`);
await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 });
await page.keyboard.press('Enter');
await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
const d3 = page.locator('.dim-wizard-card-btn[data-dim="3D"]');
const toShapes = async () => { await page.waitForTimeout(600); if (!(await page.locator('[data-family]').count()) && await d3.count()) { await d3.first().click(); await page.waitForTimeout(900); } };
await toShapes();
const WANT = {
  ARCHIMEDEAN_HEPTAHEDRA: [['ARCH_HEPTA_TI_TI', 'FAM_HEPTA_TRUNCATED_TETRAHEDRON', 'FAM_HEPTA_CUBOCTAHEDRON', 'FAM_HEPTA_TRUNCATED_CUBE', 'FAM_HEPTA_TRUNCATED_OCTAHEDRON',
    'FAM_HEPTA_RHOMBICUBOCTAHEDRON', 'FAM_HEPTA_TRUNCATED_CUBOCTAHEDRON', 'FAM_HEPTA_SNUB_CUBE', 'FAM_HEPTA_ICOSIDODECAHEDRON', 'FAM_HEPTA_TRUNCATED_DODECAHEDRON',
    'FAM_HEPTA_RHOMBICOSIDODECAHEDRON', 'FAM_HEPTA_TRUNCATED_ICOSIDODECAHEDRON', 'FAM_HEPTA_SNUB_DODECAHEDRON'], { ARCH_HEPTA_TI_TI: 3, FAM_HEPTA_TRUNCATED_CUBOCTAHEDRON: 3 }],
  CATALAN_HEPTAHEDRA: [['CAT_HEPTA_PH_PH', 'RHOMBIC_DODECAHEDRON', 'FAM_HEPTA_TRIAKIS_TETRAHEDRON', 'FAM_HEPTA_TRIAKIS_OCTAHEDRON', 'FAM_HEPTA_TETRAKIS_HEXAHEDRON',
    'FAM_HEPTA_DELTOIDAL_ICOSITETRAHEDRON', 'FAM_HEPTA_DISDYAKIS_DODECAHEDRON', 'FAM_HEPTA_PENTAGONAL_ICOSITETRAHEDRON', 'FAM_HEPTA_RHOMBIC_TRIACONTAHEDRON',
    'FAM_HEPTA_TRIAKIS_ICOSAHEDRON', 'FAM_HEPTA_PENTAKIS_DODECAHEDRON', 'FAM_HEPTA_DELTOIDAL_HEXECONTAHEDRON', 'FAM_HEPTA_DISDYAKIS_TRIACONTAHEDRON'],
    { CAT_HEPTA_PH_PH: 5, RHOMBIC_DODECAHEDRON: 2, FAM_HEPTA_TRIAKIS_TETRAHEDRON: 3, FAM_HEPTA_DISDYAKIS_TRIACONTAHEDRON: 6 }],
  PENTA_DIE_HEPTAHEDRA: [['PENTA_DIE_HEPTA_DIE'], { PENTA_DIE_HEPTA_DIE: 7 }],
  FULLERENE_HEPTAHEDRA: [['FULL_HEPTA_C60_SOLID'], { FULL_HEPTA_C60_SOLID: 1 }],
  DICTO_HEPTAHEDRA: [['DICTO_HEPTA_D', 'DICTO_HEPTA_I', 'DICTO_HEPTA_C', 'DICTO_HEPTA_T', 'DICTO_HEPTA_O'], {}],
};
async function openFamily(fam) {
  const btn = page.locator(`[data-family="${fam}"]`).first();
  if (!(await btn.isVisible())) { const book = await btn.evaluate((e) => e.closest('.bm-book')?.querySelector('[data-book-toggle]')?.dataset.bookToggle ?? null); if (book) { await page.locator(`[data-book-toggle="${book}"]`).first().click(); await page.waitForTimeout(600); } }
  await btn.scrollIntoViewIfNeeded(); await btn.click(); await page.waitForTimeout(900);
}
const backHome = async () => { while (await page.locator('.dim-wizard-back').count() && !(await page.locator('[data-family="CATALAN_HEPTAHEDRA"]').first().isVisible().catch(() => false))) { await page.locator('.dim-wizard-back').first().click(); await page.waitForTimeout(500); } };
for (const [fam, [ids, pieces]] of Object.entries(WANT)) {
  await openFamily(fam);
  const shown = await page.locator('.dim-wizard-piece[data-action^="tool:polyShape:"]').evaluateAll((e) => e.map((x) => x.dataset.action.slice('tool:polyShape:'.length)));
  ok(shown.length === ids.length && [...shown].sort().join() === [...ids].sort().join(),   // the app sorts each list its own way
     `${fam}: ${shown.length} entr${shown.length === 1 ? 'y' : 'ies'} (${shown.join(', ')})`);
  await page.screenshot({ path: `${SH}/${fam}.png` });
  for (const [dest, n] of Object.entries(pieces)) {
    await page.locator(`.dim-wizard-piece[data-action="tool:polyShape:${dest}"]`).first().click({ modifiers: [] }).catch(() => {});
    await page.waitForTimeout(900);
    if (!(await page.locator('.poly-detail').count())) { // a card opens the shape; its details come from the info route
      const info = page.locator(`[data-detail="${dest}"], .dim-wizard-piece[data-action="tool:polyShape:${dest}"] .poly-info`).first();
      if (await info.count()) { await info.click(); await page.waitForTimeout(800); }
    }
    const got = await page.locator('.poly-detail-stats dt').evaluateAll((d) => { const i = d.findIndex((x) => /Built from/.test(x.textContent)); return i < 0 ? -1 : d[i].nextElementSibling.querySelectorAll('button').length; });
    ok(got === n, `${dest}: details list ${got} pieces under "Built from"`);
    await page.screenshot({ path: `${SH}/${dest}-details.png` });
    await page.goto(`${BASE}/index.html?probe&site=polyhedraverse`); await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 });
    await page.keyboard.press('Enter'); await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
    await toShapes();
    await openFamily(fam);
  }
  await page.goto(`${BASE}/index.html?probe&site=polyhedraverse`); await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 });
  await page.keyboard.press('Enter'); await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  await toShapes();
}
ok(errors.length === 0, `no page errors (${errors.slice(0, 2).join(' | ')})`);
await b.close();
console.log(`FINAL ok (${checks} checks)`);
