// The paper's views in the Euclid–Kepler–Pacioli cell world (DICTO 2026-12-08: "views follow paper"), through the real UI on a
// desktop (1400×1000): the world opened from the menu, the "The paper" group first in the View menu, one view per figure of #8 in
// paper order with its caption, Fig. 10 at its five named depths (the slider snaps to them) and in between, and the build's views
// still there below. No page errors. Screenshots in $SHOTS (default /tmp/ekp-paper-shots).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/ekp-paper-shots';
mkdirSync(SH, { recursive: true });
const RP = '#worldrooffold-panel';
const FIGS = ['fig1', 'fig2', 'fig3', 'fig4', 'fig5', 'fig6', 'fig7', 'fig8', 'fig9', 'fig10', 'dice'];
const b = await chromium.launch();
let checks = 0;
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; console.log(`ok  ${msg}`); };
async function keep(page) { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); } }

const page = await b.newPage({ viewport: { width: 1400, height: 1000 } });
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
await page.goto(`${BASE}/index.html?probe&site=kaleidohedra`);
await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 });
await page.keyboard.press('Enter');
// the menu: the wizard's 3D card, then the EKP entry
await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
const EKP = '[data-action="tool:roofFoldWorld"]';
if (!(await page.locator(EKP).count())) { const d3 = page.locator('.dim-wizard-card-btn[data-dim="3D"]'); if (await d3.count()) await d3.first().click(); await page.waitForTimeout(900); }
// the entry sits in its book's list in the 3D section: open that book
const book = await page.locator(EKP).first().evaluate((e) => e.closest('.bm-book')?.querySelector('[data-book-toggle]')?.dataset.bookToggle ?? null);
if (book && !(await page.locator(EKP).first().isVisible())) { await page.locator(`[data-book-toggle="${book}"]`).first().click(); await page.waitForTimeout(700); }
const ekp = page.locator(EKP).first();
await ekp.scrollIntoViewIfNeeded(); await ekp.click();
await page.waitForTimeout(800); await keep(page);
await page.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await page.waitForTimeout(800);
ok(true, 'the EKP world opens from the menu');

const probe = () => page.evaluate(() => window.__roofFoldProbe());
const caption = () => page.locator(`${RP} .rf-paper-caption`).textContent();
const groups = await page.locator(`${RP} [data-select="mode"] optgroup`).evaluateAll((g) => g.map((x) => [x.label, [...x.querySelectorAll('option')].map((o) => o.value)]));
ok(groups[0][0].startsWith('The paper') && JSON.stringify(groups[0][1]) === JSON.stringify(FIGS.map((f) => `paper-${f}`)), `View menu: "The paper" first, figures in paper order (${groups[0][1].join(' ')})`);
ok(JSON.stringify(groups[1][1]) === JSON.stringify(['built', 'starIco', 'dodecaStar', 'dodecaDogstar', 'checker', 'merged', 'roofs', 'roofTT']), 'View menu: the build\'s views below (with the truncated triangles after Euclid\'s roofs)');

for (const fig of FIGS) {
  await page.selectOption(`${RP} [data-select="mode"]`, `paper-${fig}`); await page.waitForTimeout(1100);
  const pr = await probe(), cap = await caption();
  ok(pr.paper && pr.paper.fig === fig && (pr.paper.faces > 0 || fig === 'fig5'), `${fig}: drawn (${JSON.stringify(pr.paper)})`);
  ok(cap.length > 20 && !(await page.locator(`${RP} [data-select="piece"]`).isVisible()), `${fig}: caption "${cap}", the build's Piece menu hidden`);
  ok((await page.locator(`${RP} .rf-partial-row`).isVisible()) === (fig === 'fig10'), `${fig}: the t slider only in Fig. 10`);
  await page.screenshot({ path: `${SH}/${String(FIGS.indexOf(fig) + 1).padStart(2, '0')}-${fig}.png` });
}
// Fig. 10: the five named depths, the snap, and in between
await page.selectOption(`${RP} [data-select="mode"]`, 'paper-fig10'); await page.waitForTimeout(800);
const slide = async (u) => { await page.locator(`${RP} .rf-partial-row input`).fill(String(u)); await page.waitForTimeout(900); };
for (const [u, stop, words] of [[1000, 'solid', 't = 1 · the dodecahedron'], [745, 'deltoidal', 't = √5/3'], [528, 'excavated', 't = 5 − 2√5'], [299, 'triakis', 't = (10 − 3√5)/11'], [0, 'vacuus', 't = 0 · the Vacuus']]) {
  await slide(u === 1000 ? 990 : u === 0 ? 10 : u + 12); // within 20: snaps
  const pr = await probe(), cap = await caption();
  ok(pr.paper.stop === stop && cap.includes(words), `fig10 snaps to ${stop}: "${cap.split('·').slice(-2).join('·')}"`);
  await page.screenshot({ path: `${SH}/10-fig10-${stop}.png` });
}
await slide(400);
ok((await probe()).paper.stop === null && (await caption()).includes('t = 0.400'), 'fig10 between the depths: t = 0.400');
await page.screenshot({ path: `${SH}/10-fig10-t0400.png` });
// back to the build
await page.selectOption(`${RP} [data-select="mode"]`, 'built'); await page.waitForTimeout(800);
ok((await probe()).paper === null && await page.locator(`${RP} [data-select="piece"]`).isVisible() && !(await page.locator(`${RP} .rf-paper-caption`).isVisible()), 'back to As built: the build\'s controls return, no caption');
await page.screenshot({ path: `${SH}/20-built.png` });
await page.selectOption(`${RP} [data-select="mode"]`, 'roofs'); await page.waitForTimeout(800);
ok((await probe()).roofs?.roofs === 6, 'Euclid\'s roofs still works');
await page.screenshot({ path: `${SH}/21-roofs.png` });
ok(errors.length === 0, `no page errors (${errors.join(' | ')})`);

// a tall screen: the panels of Figs. 4, 8, 9 and the dice one under another (the setting is kept from the page above)
await page.setViewportSize({ width: 820, height: 1180 }); await page.waitForTimeout(500);
for (const fig of ['fig8', 'fig9']) {
  await page.selectOption(`${RP} [data-select="mode"]`, `paper-${fig}`); await page.waitForTimeout(1300);
  ok((await probe()).paper?.fig === fig, `tall screen: ${fig} drawn`);
  await page.screenshot({ path: `${SH}/tall-${fig}.png` });
}
ok(errors.length === 0, `tall screen: no page errors (${errors.join(' | ')})`);

// by link
const p2 = await b.newPage({ viewport: { width: 1400, height: 1000 } });
const e2 = [];
p2.on('pageerror', (e) => e2.push(String(e)));
await p2.goto(`${BASE}/index.html?probe&site=kaleidohedra&open=roofFold:paper`);
await p2.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await p2.keyboard.press('Enter');
await p2.waitForTimeout(1500); await keep(p2); await p2.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await p2.waitForTimeout(600);
ok((await p2.evaluate(() => window.__roofFoldProbe())).paper?.fig === 'fig1', '?open=roofFold:paper opens Fig. 1');
ok(e2.length === 0, `link: no page errors (${e2.join(' | ')})`);
console.log(`${checks} checks passed`);
await b.close();
