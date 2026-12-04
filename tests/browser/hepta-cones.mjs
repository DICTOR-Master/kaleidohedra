// One Sphere, Two Solids (was The 120 Cones; DICTO 2026-12-04, simpler wording 4 Dec), through the real UI: opened from Polyhedraverse's
// Heptahedra family (touch, iPad 820×1180), third after the Stars, and by link; the words on screen (wedges, Join, the exact note under
// More); the Join slider at the cones (120, two neutral greys), the dodecahedron's end (60 pieces of 2, violet) and
// the icosahedron's end (20 pieces of 6, blue), with the joining lines drawn light; Both (one tetrahedron + one see-through Cleo-Icos);
// Pull apart, See-through, Down the 5-, 3- and 2-fold axis, Turn slowly; the link to Aristotle's Pyramid; a desktop (1440×900) and a
// phone (390×844), panel open and folded. No page errors. Screenshots in $SHOTS (default /tmp/hepta-cones-shots).
// A protected preview: set VERCEL_OIDC_TOKEN (e.g. through `vercel env run`) and it is sent as the trusted-source header.
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-cones-shots';
const headers = process.env.VERCEL_OIDC_TOKEN ? { 'x-vercel-trusted-oidc-idp-token': process.env.VERCEL_OIDC_TOKEN } : {};
mkdirSync(SH, { recursive: true });
const P = '#worldheptaCones-panel';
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
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 90000 }); await page.keyboard.press('Enter');
  return errors;
}
async function keep(page) { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.click('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); } }
const probe = (page) => page.evaluate(() => window.__heptaConesProbe());
const shot = (page, name) => page.screenshot({ path: `${SH}/${name}.png` });
const setPair = async (page, v) => { await page.locator(`${P} [data-hc-pair]`).fill(String(v)); await page.waitForTimeout(500); };
const fold = async (page, on) => {
  const folded = await page.evaluate((sel) => document.querySelector(sel)?.classList.contains('minimised'), P);
  if (!!folded !== on) { await page.click(`${P} .panel-min`); await page.waitForTimeout(500); }
  ok(await page.evaluate((sel) => document.querySelector(sel)?.classList.contains('minimised'), P) === on, `panel ${on ? 'folded' : 'open'}`);
};

// 1. From the Heptahedra family, by touch
{
  const page = await newPage({ width: 820, height: 1180 }, true);
  const errors = await open(page, '&site=polyhedraverse');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
  const card = page.locator('[data-hepta-cones]').first();
  ok(await card.count() === 1, 'family: the One Sphere, Two Solids card is in the Heptahedra family');
  ok((await card.textContent()).includes('One Sphere, Two Solids'), 'family: the card title');
  ok(await page.evaluate(() => document.querySelector('[data-section="kits-hepta"] .dim-wizard-grid')?.children[2]?.hasAttribute('data-hepta-cones')), 'family: third, after the Stars');
  await shot(page, '00-family-card');
  await card.scrollIntoViewIfNeeded(); await card.tap(); await page.waitForTimeout(500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  await page.tap(`${P} [data-hc-view="cones"]`); await page.waitForTimeout(300);
  for (const s of ['see', 'turn']) if ((await probe(page))[s]) await page.tap(`${P} [data-hc-${s}]`);
  await setPair(page, 0);
  let pr = await probe(page);
  ok(pr.stage === 'cones' && pr.drawn.left === 60 && pr.drawn.right === 60, `cones: 120 drawn ${JSON.stringify(pr.drawn)}`);
  ok(pr.colours.length === 2 && pr.colours.every((c) => c !== '#8a5cc4' && c !== '#3a70cd'), `cones: neutral ${pr.colours}`);
  ok(pr.lineWidths.every((w) => w >= 1.5), 'cones: edges ≥ 1.5 px');
  ok((await page.locator(`${P} .hc-caption`).textContent()).startsWith('Slice a ball from its centre into 120 thin wedges.'), 'cones: the opening line');
  ok((await page.locator(`${P} .hc-pair-label`).textContent()) === 'Join', 'slider: Join');
  ok((await page.locator(`${P} .hc-ends`).textContent()) === 'Dodecahedron (pairs)120 wedgesIcosahedron (sixes)', 'slider ends: pairs, 120 wedges, sixes');
  ok((await page.locator(`${P} .hc-note`).textContent()) === 'More…', 'note: folded under More');
  await page.tap(`${P} .hc-note`); await page.waitForTimeout(300);
  ok((await page.locator(`${P} .hc-note`).textContent()).includes('* Möbius, 1849.'), 'note: opened, the exact note');
  await shot(page, 'ipad-cones-note');
  await page.tap(`${P} .hc-note`); await page.waitForTimeout(300);
  ok((await page.locator(`${P} .hc-note`).textContent()) === 'More…', 'note: folded again');
  await shot(page, 'ipad-cones');
  await setPair(page, -1000);
  pr = await probe(page);
  ok(pr.stage === 'dodeca' && pr.colours.every((c) => c === '#8a5cc4') && pr.joinLines >= 1, `dodecahedron end: violet, joining lines (${pr.colours})`);
  ok((await page.locator(`${P} .hc-caption`).textContent()) === '60 pieces, each two wedges.', 'dodecahedron caption');
  ok((await page.locator(`${P} [data-hc-link]`).textContent()).includes('(dodecahedron)'), 'link: Aristotle\'s Pyramid (dodecahedron)');
  await shot(page, 'ipad-dodeca');
  await setPair(page, -500);
  ok((await probe(page)).stage === 'between', 'between: joining');
  ok((await page.locator(`${P} .hc-caption`).textContent()) === 'Joining the wedges in pairs…', 'between: joining in pairs');
  await shot(page, 'ipad-to-dodeca');
  await setPair(page, 1000);
  pr = await probe(page);
  ok(pr.stage === 'icosa' && pr.colours.every((c) => c === '#3a70cd') && pr.joinLines >= 1, `icosahedron end: blue, joining lines (${pr.colours})`);
  ok((await page.locator(`${P} .hc-caption`).textContent()) === '20 Cleo-Icos, each six wedges.', 'icosahedron caption');
  ok((await page.locator(`${P} [data-hc-link]`).textContent()).includes('(icosahedron)'), 'link: Aristotle\'s Pyramid (icosahedron)');
  await shot(page, 'ipad-icosa');
  await page.locator(`${P} [data-hc-apart]`).fill('500'); await page.waitForTimeout(500);
  ok(Math.abs((await probe(page)).apart - 0.5) < 1e-9, 'pull apart');
  await shot(page, 'ipad-icosa-apart');
  await setPair(page, -1000); await shot(page, 'ipad-dodeca-apart');
  await setPair(page, 0); await shot(page, 'ipad-cones-apart');
  await page.locator(`${P} [data-hc-apart]`).fill('0'); await page.waitForTimeout(300);
  await page.tap(`${P} [data-hc-see]`); await page.waitForTimeout(500);
  ok((await probe(page)).glass >= 1, 'See-through: glass');
  await setPair(page, -1000); await shot(page, 'ipad-dodeca-see');
  await page.tap(`${P} [data-hc-see]`); await page.waitForTimeout(300);
  for (const k of [5, 3, 2]) {
    await page.tap(`${P} [data-hc-axis="${k}"]`); await page.waitForTimeout(900);
    ok((await probe(page)).axis === k, `Down the ${k}-fold axis`);
    await shot(page, `ipad-dodeca-axis${k}`);
  }
  await page.tap(`${P} [data-hc-axis="2"]`); await page.waitForTimeout(300);
  ok((await probe(page)).axis === 0, 'axis released');
  await page.tap(`${P} [data-hc-turn]`); await page.waitForTimeout(1200);
  ok((await probe(page)).angle > 0, 'Turn slowly: turning');
  await page.tap(`${P} [data-hc-turn]`);
  await page.tap(`${P} [data-hc-view="both"]`); await page.waitForTimeout(900);
  pr = await probe(page);
  ok(pr.view === 'both' && pr.drawn.dodeca === 2 && pr.drawn.icosa === 6 && pr.glass === 1, `Both: one tetrahedron (2 cones) and one see-through Cleo-Icos (6) ${JSON.stringify(pr.drawn)}`);
  ok((await page.locator(`${P} .hc-caption`).textContent()) === 'Same wedges, different cuts: the icosahedron\'s piece holds about 3.6 times as much (exactly (5 + √5)/2).', 'Both: the caption');
  ok(!(await page.locator(`${P} .hc-pair-row`).isVisible()) && !(await page.locator(`${P} .hc-apart-row`).isVisible()), 'Both: no Join or Pull apart');
  await shot(page, 'ipad-both');
  // the link opens Aristotle's Pyramid on the dodecahedron (Kaleidohedra)
  await page.tap(`${P} [data-hc-link]`); await page.waitForTimeout(2500); await keep(page); await page.waitForTimeout(1500);
  ok(await page.locator('#worldaristotle-panel.visible').count() >= 1, 'link: Aristotle\'s Pyramid opens');
  await shot(page, 'ipad-link-aristotle');
  ok(errors.length === 0, `family route: no page errors (${errors.join(' | ')})`);
  await page.context().close();
}
// 2. By link, on a desktop and a phone, panel open and folded
for (const [name, vp, touch] of [['desktop', { width: 1440, height: 900 }, false], ['phone', { width: 390, height: 844 }, true]]) {
  for (const q of ['cones', 'dodeca', 'icosa', 'both']) {
    const page = await newPage(vp, touch);
    const errors = await open(page, `&site=polyhedraverse&open=heptacones:${q}`);
    await page.waitForTimeout(1500); await keep(page);
    await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1500);
    const pr = await probe(page);
    ok(q === 'both' ? pr.view === 'both' : pr.view === 'cones' && pr.stage === q, `${name}: ?open=heptacones:${q}`);
    await shot(page, `${name}-${q}-open`);
    await fold(page, true); await shot(page, `${name}-${q}-folded`); await fold(page, false);
    ok(errors.length === 0, `${name} ${q}: no page errors (${errors.join(' | ')})`);
    await page.context().close();
  }
}
await b.close();
console.log(log.join('\n'));
console.log(`hepta-cones: ${checks} checks passed`);
