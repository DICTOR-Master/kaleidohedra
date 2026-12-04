// The Stars (DICTO 2026-12-04), through the real UI: opened from Polyhedraverse's DICTO Heptahedra family (touch, iPad 820×1180) and by
// link; each view's corner counts; Pull apart, Lift the upper half (c and h only), See-through, Down the axis and Sonar colours; the
// panel on a phone (390×844) and a desktop (1440×900). No page errors. Screenshots in $SHOTS (default /tmp/hepta-stars-shots).
// A protected preview: set VERCEL_OIDC_TOKEN (e.g. through `vercel env run`) and it is sent as the trusted-source header.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-stars-shots';
const headers = process.env.VERCEL_OIDC_TOKEN ? { 'x-vercel-trusted-oidc-idp-token': process.env.VERCEL_OIDC_TOKEN } : {};
mkdirSync(SH, { recursive: true });
const P = '#worldheptaStars-panel';
const b = await chromium.launch();
let checks = 0;
const log = [];
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; log.push(`ok  ${msg}`); };
async function newPage(viewport, touch) {
  const ctx = await b.newContext({ viewport, hasTouch: touch, isMobile: touch, extraHTTPHeaders: headers });
  return ctx.newPage();
}
async function open(page, query) {
  const errors = []; page.on('pageerror', (e) => errors.push(String(e))); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  await page.goto(`${BASE}/index.html?probe${query}`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  return errors;
}
async function keep(page) { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); } }
const probe = (page) => page.evaluate(() => window.__heptaStarsProbe());
const shot = (page, name) => page.screenshot({ path: `${SH}/${name}.png` });

// 1. From the DICTO Heptahedra family, by touch
{
  const page = await newPage({ width: 820, height: 1180 }, true);
  const errors = await open(page, '&site=polyhedraverse');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
  const card = page.locator('[data-hepta-stars]').first();
  ok(await card.count() === 1, 'family: the Stars card is in the DICTO Heptahedra family');
  ok(await page.evaluate(() => document.querySelector('[data-section="kits-hepta"] .dim-wizard-grid')?.children[1]?.hasAttribute('data-hepta-stars')), 'family: second, after the Heptahedron Slider');
  await shot(page, '00-family-card');
  await card.scrollIntoViewIfNeeded(); await card.tap(); await page.waitForTimeout(500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  const tapKind = async (k) => { await page.tap(`${P} [data-hs-kind="${k}"]`); await page.waitForTimeout(800); };
  const COUNTS = { ch: { T: 48, O: 48 }, c: { T: 24, O: 24 }, h: { T: 24, O: 24 }, cube: { C: 48 }, perm: { P: 24 } };
  for (const k of ['ch', 'c', 'h', 'cube', 'perm']) {
    await tapKind(k);
    const pr = await probe(page);
    ok(pr.kind === k && Object.keys(COUNTS[k]).length === Object.keys(pr.drawn).length && Object.entries(COUNTS[k]).every(([x, n]) => pr.drawn[x] === n), `${k}: corners ${JSON.stringify(pr.drawn)}`);
    ok(await page.locator(`${P} .hs-lift-row`).isVisible() === ['ch', 'c', 'h'].includes(k), `${k}: Lift shown only for c and h`);
    ok(pr.lineWidths.every((w) => w >= 1.5), `${k}: edges ≥ 1.5 px`);
    await shot(page, `ipad-${k}`);
  }
  await tapKind('ch');
  await page.locator(`${P} [data-hs-apart]`).fill('500'); await page.waitForTimeout(500);
  await page.locator(`${P} [data-hs-lift]`).fill('700'); await page.waitForTimeout(500);
  { const pr = await probe(page); ok(Math.abs(pr.apart - 0.5) < 1e-9 && Math.abs(pr.lift - 0.7) < 1e-9, 'pull apart and lift move'); }
  await shot(page, 'ipad-ch-apart-lift');
  await page.tap(`${P} [data-hs-sonar]`); await page.waitForTimeout(600);
  { const pr = await probe(page); ok(pr.sonar && pr.sonarMesh && await page.locator(`${P} .hs-legend`).isVisible(), 'Sonar colours on, legend shown'); }
  ok((await page.locator(`${P} .hs-lo`).textContent()).startsWith('√6/12 ≈ 0.204'), 'legend: c/h deepest dent');
  await shot(page, 'ipad-ch-sonar');
  await page.tap(`${P} [data-hs-see]`); await page.waitForTimeout(600);
  ok((await probe(page)).glass >= 1, 'See-through: glass');
  await shot(page, 'ipad-ch-sonar-see');
  await page.tap(`${P} [data-hs-axis]`); await page.waitForTimeout(900);
  ok((await probe(page)).axis && (await page.locator(`${P} [data-hs-axis]`).textContent()) === 'Down the 3-fold axis', 'Down the 3-fold axis');
  await shot(page, 'ipad-ch-axis');
  // back to the plain look for the next routes
  for (const s of ['sonar', 'see', 'axis']) await page.tap(`${P} [data-hs-${s}]`);
  await page.locator(`${P} [data-hs-apart]`).fill('0'); await page.locator(`${P} [data-hs-lift]`).fill('0'); await page.waitForTimeout(400);
  ok(errors.length === 0, `family route: no page errors (${errors.join(' | ')})`);
  await page.context().close();
}
// 2. By link, on a desktop and a phone
for (const [name, vp, touch, q, kind] of [['desktop', { width: 1440, height: 900 }, false, 'heptastars:ch', 'ch'], ['phone', { width: 390, height: 844 }, true, 'heptastars:c', 'c'], ['phone-perm', { width: 390, height: 844 }, true, 'heptastars:perm', 'perm']]) {
  const page = await newPage(vp, touch);
  const errors = await open(page, `&site=polyhedraverse&open=${q}`);
  await page.waitForTimeout(1500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1500);
  ok((await probe(page)).kind === kind, `${name}: ?open=${q} opens ${kind}`);
  await shot(page, `${name}-${kind}`);
  await page.click(`${P} [data-hs-sonar]`); await page.waitForTimeout(800);
  await shot(page, `${name}-${kind}-sonar`);
  if (kind !== 'perm') { await page.locator(`${P} [data-hs-lift]`).fill('600'); await page.waitForTimeout(800); await shot(page, `${name}-${kind}-sonar-lift`); }
  else ok((await page.locator(`${P} [data-hs-axis]`).textContent()) === 'Down the 2-fold axis', 'perm: Down the 2-fold axis');
  ok(errors.length === 0, `${name}: no page errors (${errors.join(' | ')})`);
  await page.context().close();
}
await b.close();
console.log(log.join('\n'));
console.log(`hepta-stars: ${checks} checks passed`);
