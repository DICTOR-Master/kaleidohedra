// DICTO's roof pieces (2026-12-10): Euclid's roofs · four out, two in, with its partner, in the EKP world through the real UI (1400×1000): the view after the truncated triangles; the pair by default (turned, as DICTO built it); P, Q, the block (3-D checkerboard), pulled apart and together, the turn off; caption; no page errors. Screenshots in $SHOTS (default /tmp/roof-pq-shots).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/roof-pq-shots';
mkdirSync(SH, { recursive: true });
const RP = '#worldrooffold-panel';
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
await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
const EKP = '[data-action="tool:roofFoldWorld"]';
if (!(await page.locator(EKP).count())) { const d3 = page.locator('.dim-wizard-card-btn[data-dim="3D"]'); if (await d3.count()) await d3.first().click(); await page.waitForTimeout(900); }
const book = await page.locator(EKP).first().evaluate((e) => e.closest('.bm-book')?.querySelector('[data-book-toggle]')?.dataset.bookToggle ?? null);
if (book && !(await page.locator(EKP).first().isVisible())) { await page.locator(`[data-book-toggle="${book}"]`).first().click(); await page.waitForTimeout(700); }
const ekp = page.locator(EKP).first();
await ekp.scrollIntoViewIfNeeded(); await ekp.click();
await page.waitForTimeout(800); await keep(page);
await page.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await page.waitForTimeout(800);

const probe = async () => (await page.evaluate(() => window.__roofFoldProbe())).pq;
const options = await page.locator(`${RP} [data-select="mode"] option`).evaluateAll((o) => o.map((x) => [x.value, x.textContent]));
const at = options.findIndex(([v]) => v === 'roofPQ');
ok(at > 0 && options[at - 1][0] === 'roofTT', `View menu: "${options[at]?.[1]}" after the truncated triangles`);
await page.selectOption(`${RP} [data-select="mode"]`, 'roofPQ'); await page.waitForTimeout(1400);
let pr = await probe();
ok(pr && pr.show === 'pair' && pr.pieces === 'PQ' && pr.turn === true, `default: the pair, turned as DICTO built it (${JSON.stringify(pr)})`);
await page.screenshot({ path: `${SH}/pq-pair.png` });
for (const [show, pieces, faces] of [['P', 'P', 24], ['Q', 'Q', 24], ['block', 'PQQPQPPQ', 192]]) {
  await page.selectOption(`${RP} [data-select="pqShow"]`, show); await page.waitForTimeout(1200);
  pr = await probe();
  ok(pr.show === show && pr.pieces === pieces && pr.faces === faces, `${show}: pieces ${pr.pieces}, ${pr.faces} faces`);
  await page.screenshot({ path: `${SH}/pq-${show}.png` });
}
await page.locator(`${RP} .rf-pq-apart-row input`).fill('0'); await page.waitForTimeout(1000);
pr = await probe(); ok(pr.apart === 0, 'block put together (apart 0)'); await page.screenshot({ path: `${SH}/pq-block-together.png` });
await page.click(`${RP} button[data-pq="turn"]`); await page.waitForTimeout(900);
pr = await probe(); ok(pr.turn === false, 'turn off'); await page.screenshot({ path: `${SH}/pq-block-unturned.png` });
const cap = await page.locator(`${RP} .rf-pq-caption`).textContent();
ok(cap.includes('fill space'), `caption: "${cap}"`);
ok(errors.length === 0, `no page errors (${errors.join(' | ')})`);
console.log(`roof-pq: ${checks} checks ok`);
await b.close();
