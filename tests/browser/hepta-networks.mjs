// Heptahedra Networks, Theorem 5 "Six dimensions" (DICTO 2026-12-15), through the real UI: opened from Polyhedraverse's Heptahedra
// family (touch, iPad 820×1180) and by link (?open=heptanet, ?open=heptanet:sixd); the four steps (One cone, A wall, The centre,
// Volume) with what each draws; the wall stepper (previous / next, wrapping round the 30 walls); Pull apart; the theorem switch hidden
// while there is one theorem; edges ≥ 1.5 px; the panel on a phone (390×844) and a desktop (1440×900). No page errors. Screenshots in
// $SHOTS (default /tmp/hepta-networks-shots).
// A protected preview: set VERCEL_OIDC_TOKEN (e.g. through `vercel env run`) and it is sent as the trusted-source header.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-networks-shots';
const headers = process.env.VERCEL_OIDC_TOKEN ? { 'x-vercel-trusted-oidc-idp-token': process.env.VERCEL_OIDC_TOKEN } : {};
mkdirSync(SH, { recursive: true });
const P = '#worldheptaNetworks-panel';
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
const probe = (page) => page.evaluate(() => window.__heptaNetworksProbe());
const shot = (page, name) => page.screenshot({ path: `${SH}/${name}.png` });
// what each step draws: convex pieces by kind
const DRAWN = {
  cone: { tan: 1, glass: 1, faint: 1, guide: 1 },
  wall: { tan: 1, slate: 1, glass: 1 },
  centre: { tan: 19, slate: 1 },
  volume: { tan: 1, glass: 1, slate: 1 },
};
const same = (a, e) => Object.keys(a).length === Object.keys(e).length && Object.entries(e).every(([k, n]) => a[k] === n);

// 1. From the Heptahedra family, by touch
{
  const page = await newPage({ width: 820, height: 1180 }, true);
  const errors = await open(page, '&site=polyhedraverse');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
  const card = page.locator('[data-hepta-networks]').first();
  ok(await card.count() === 1, 'family: the Heptahedra Networks card is in the Heptahedra family');
  ok(await page.evaluate(() => document.querySelector('[data-section="kits-hepta"] .dim-wizard-grid')?.children[3]?.hasAttribute('data-hepta-networks')), 'family: fourth, after the Cones');
  await shot(page, '00-family-card');
  await card.scrollIntoViewIfNeeded(); await card.tap(); await page.waitForTimeout(500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  ok(await page.locator(`${P} .hn-theorems`).isHidden(), 'theorem switch hidden while there is one theorem');
  const tapStep = async (s) => { await page.tap(`${P} [data-hn-step="${s}"]`); await page.waitForTimeout(800); };
  for (const s of ['cone', 'wall', 'centre', 'volume']) {
    await tapStep(s);
    const pr = await probe(page);
    ok(pr.theorem === 'sixd' && pr.step === s && same(pr.drawn, DRAWN[s]), `${s}: pieces ${JSON.stringify(pr.drawn)}`);
    ok(pr.lineWidths.every((w) => w >= 1.5), `${s}: edges ≥ 1.5 px`);
    ok(await page.locator(`${P} .hn-wall-row`).isVisible() === (s === 'wall'), `${s}: wall stepper only on A wall`);
    ok(await page.locator(`${P} .hn-apart-row`).isVisible() === (s === 'centre'), `${s}: Pull apart only on The centre`);
    await shot(page, `ipad-${s}`);
  }
  await tapStep('cone');
  ok(/from the axes [+−]e\d, [+−]e\d, [+−]e\d of six-dimensional space/.test((await probe(page)).caption), 'cone: caption names three axes of six-dimensional space');
  ok((await page.locator(`${P} .hn-note`).textContent()).includes('golden_rhombohedron'), 'cone: note names golden_rhombohedron');
  await tapStep('wall');
  const w0 = (await probe(page)).wall;
  await page.tap(`${P} [data-hn-prev]`); await page.waitForTimeout(500);
  ok((await probe(page)).wall === (w0 + 29) % 30, 'wall: previous wraps round the 30 walls');
  await page.tap(`${P} [data-hn-next]`); await page.tap(`${P} [data-hn-next]`); await page.waitForTimeout(500);
  { const pr = await probe(page); ok(pr.wall === (w0 + 1) % 30 && pr.caption.includes('cos = 1/√5, 1/√5, −1/√5: oblate'), `wall ${pr.wall + 1}: caption`); }
  await shot(page, 'ipad-wall-next');
  await tapStep('centre');
  await page.locator(`${P} [data-hn-apart]`).fill('600'); await page.waitForTimeout(600);
  ok(Math.abs((await probe(page)).apart - 0.6) < 1e-9, 'centre: Pull apart moves');
  await shot(page, 'ipad-centre-apart');
  await page.locator(`${P} [data-hn-apart]`).fill('0');
  await tapStep('volume');
  { const c = (await probe(page)).caption; ok(c.includes('ratio 1.6180 = φ') && c.includes('√5 is irrational'), 'volume: ratio φ and the statement'); }
  await tapStep('cone');
  ok(errors.length === 0, `family route: no page errors (${errors.join(' | ')})`);
  await page.context().close();
}
// 2. By link, on a desktop and a phone
for (const [name, vp, touch, q] of [['desktop', { width: 1440, height: 900 }, false, 'heptanet:sixd'], ['phone', { width: 390, height: 844 }, true, 'heptanet']]) {
  const page = await newPage(vp, touch);
  const errors = await open(page, `&site=polyhedraverse&open=${q}`);
  await page.waitForTimeout(1500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1500);
  ok((await probe(page)).theorem === 'sixd', `${name}: ?open=${q} opens Theorem 5`);
  await shot(page, `${name}-cone`);
  await page.click(`${P} [data-hn-step="centre"]`); await page.waitForTimeout(800);
  await shot(page, `${name}-centre`);
  ok(errors.length === 0, `${name}: no page errors (${errors.join(' | ')})`);
  await page.context().close();
}
await b.close();
console.log(log.join('\n'));
console.log(`hepta-networks: ${checks} checks passed`);
