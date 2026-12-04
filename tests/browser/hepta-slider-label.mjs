// The Heptahedron Slider's name on the stage (DICTO 2026-12-04: "when models show on slider there should be identification of the solid
// they pertain to"), through the real UI on a desktop and a phone: at each of the five zones and in the D–I band, with the panel open and
// folded (the panel folded after the move), in the Hull and the One piece views: the label shows the solid's name in its colour ("Dodecahedron"), or both names in the
// morph grey in a band ("Dodecahedron → Icosahedron"); it stays clear of the tools column and of the open panel, sits under the
// world's title, and is gone once the world is left. No page errors. Screenshots in $SHOTS (default /tmp/hepta-slider-label-shots).
// A protected preview: VERCEL_OIDC_TOKEN (if set) goes in the x-vercel-trusted-oidc-idp-token header.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-slider-label-shots';
mkdirSync(SH, { recursive: true });
const P = '#worldheptaSlider-panel', LBL = '#worldheptaSlider-stage-label';
const ZONES = { D: [80, 'Dodecahedron', 'rgb(138, 92, 196)'], I: [290, 'Icosahedron', 'rgb(58, 112, 205)'], C: [500, 'Cube', 'rgb(72, 142, 72)'], T: [710, 'Tetrahedron', 'rgb(205, 62, 40)'], O: [920, 'Octahedron', 'rgb(232, 200, 82)'] };
const BAND = [185, 'Dodecahedron → Icosahedron', 'rgb(160, 160, 160)'];
const headers = process.env.VERCEL_OIDC_TOKEN ? { 'x-vercel-trusted-oidc-idp-token': process.env.VERCEL_OIDC_TOKEN } : {};
const b = await chromium.launch();
let checks = 0;
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; console.log(`ok  ${msg}`); };
const overlap = (a, c) => a.x < c.x + c.width && c.x < a.x + a.width && a.y < c.y + c.height && c.y < a.y + a.height;
for (const [tag, opts] of [['desktop', { viewport: { width: 1366, height: 900 } }], ['phone', { viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true }]]) {
  const ctx = await b.newContext({ ...opts, extraHTTPHeaders: headers });
  const page = await ctx.newPage();
  const errors = []; page.on('pageerror', (e) => errors.push(String(e))); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  await page.goto(`${BASE}/index.html?site=polyhedraverse&open=heptaslider:d:hull:1`, { waitUntil: 'domcontentloaded', timeout: 60000 });
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  await page.waitForSelector('#welcome-overlay', { state: 'hidden', timeout: 15000 });
  for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); }
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  const minBtn = page.locator(`${P} .panel-min`);
  const fold = async (closed) => { if (((await minBtn.getAttribute('aria-expanded')) === 'false') !== closed) { await minBtn.click(); await page.waitForTimeout(500); } };
  const slide = async (u) => { await page.locator(`${P} .ch-param-row input`).fill(String(u)); await page.waitForTimeout(700); await page.locator(`${P} .ch-param-row input`).dispatchEvent('change'); await page.waitForTimeout(900); };
  const check = async (name, [, text, colour], panelOpen) => {
    const l = page.locator(LBL);
    ok(await l.isVisible(), `${tag} ${name}: label shown`);
    const got = await l.evaluate((el) => ({ text: el.textContent, colour: getComputedStyle(el).color, fs: parseFloat(getComputedStyle(el).fontSize) }));
    ok(got.text === text && got.colour === colour, `${tag} ${name}: "${got.text}" in ${got.colour}`);
    ok(got.fs >= 16, `${tag} ${name}: ${got.fs}px text`);
    const box = await l.boundingBox(), tools = await page.locator('#hud-tools').boundingBox(), title = await page.locator('#hud-world-row').boundingBox();
    ok(box.x >= 0 && box.x + box.width <= opts.viewport.width && box.y >= 0, `${tag} ${name}: on screen (${JSON.stringify(box)})`);
    ok(!overlap(box, tools), `${tag} ${name}: clear of the tools column`);
    ok(!title || box.y >= title.y + title.height, `${tag} ${name}: under the world's title`);
    if (panelOpen) ok(!overlap(box, await page.locator(P).boundingBox()), `${tag} ${name}: clear of the open panel`);
    await page.screenshot({ path: `${SH}/${tag}-${name}.png` });
  };
  // each position: slid to with the panel open, then the panel folded (the slider is inside the panel)
  for (const [k, z] of [...Object.entries(ZONES), ['band-DI', BAND]]) {
    await fold(false); await slide(z[0]); await check(`hull-open-${k}`, z, true);
    await fold(true); await check(`hull-closed-${k}`, z, false);
  }
  await fold(false);
  await page.selectOption(`${P} [data-select="part"]`, 'piece'); await page.waitForTimeout(700);
  await slide(ZONES.C[0]); await check('piece-open-C', ZONES.C, true);
  await slide(BAND[0]); await check('piece-open-band-DI', BAND, true);
  // Back opens the menu over the world (the world stays, as its panel does, under the menu); opening another world (the Stars, from
  // the DICTO Heptahedra family) leaves it, and the label goes
  await page.click('#hud-world-back');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 }); await page.waitForTimeout(600);
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.click('.dim-wizard-card-btn[data-dim="3D"]');
  const fam = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await fam.scrollIntoViewIfNeeded(); await fam.click(); await page.waitForTimeout(900);
  const stars = page.locator('[data-hepta-stars]').first(); await stars.scrollIntoViewIfNeeded(); await stars.click(); await page.waitForTimeout(500);
  for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); }
  await page.waitForSelector('#worldheptaStars-panel.visible', { timeout: 15000 }); await page.waitForTimeout(1200);
  ok(!(await page.locator(LBL).isVisible()), `${tag}: label gone after leaving the world (the Stars opened)`);
  await page.screenshot({ path: `${SH}/${tag}-left.png` });
  ok(errors.length === 0, `${tag}: no page errors (${errors.join(' | ')})`);
  await ctx.close();
}
await b.close();
console.log(`hepta-slider-label OK (${checks} checks)`);
