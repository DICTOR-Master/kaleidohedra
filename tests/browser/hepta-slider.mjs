// The Heptahedron Slider (DICTO 2026-12-03) and Euclid's roofs, through the real UI on a touch iPad (820×1180): the slider world opened
// from Polyhedraverse's DICTO Heptahedra family and by link; each of the five zones D I C T O at its middle (depth 0 and 3) and its
// edge, the piece counts and captions, a morph band (the piece alone); the 16-piece block; Euclid's roofs in the Euclid–Kepler–Pacioli cell world from its View menu and by link, at h = 0, 1/φ, 1 and in between.
// No page errors. Screenshots in $SHOTS (default /tmp/hepta-slider-shots).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/hepta-slider-shots';
mkdirSync(SH, { recursive: true });
const P = '#worldheptaSlider-panel', RP = '#worldrooffold-panel';
const b = await chromium.launch();
let checks = 0;
const log = [];
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; log.push(`ok  ${msg}`); };
async function open(page, query) {
  const errors = []; page.on('pageerror', (e) => errors.push(String(e))); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  await page.goto(`${BASE}/index.html?probe${query}`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  return errors;
}
async function keep(page) { for (let k = 0; k < 6; k++) { if (await page.locator('#leave-dialog:not([hidden])').count()) { await page.tap('#leave-dialog [data-choice="keep"], #leave-dialog [data-choice="continue"]'); break; } await page.waitForTimeout(200); } }
const total = (d) => Object.values(d).reduce((a, x) => a + x, 0);
const vp = { width: 820, height: 1180 };

// 1. From the DICTO Heptahedra family
{
  const page = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const errors = await open(page, '&site=polyhedraverse');
  await page.waitForSelector('.dim-wizard-overlay.open', { timeout: 15000 });
  if (!(await page.locator('[data-family="DICTO_HEPTAHEDRA"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  const f = page.locator('[data-family="DICTO_HEPTAHEDRA"]').first(); await f.scrollIntoViewIfNeeded(); await f.tap(); await page.waitForTimeout(900);
  const card = page.locator('[data-hepta-slider]').first();
  ok(await card.count() === 1, 'family: the Heptahedron Slider card is in the DICTO Heptahedra family');
  const firstKit = await page.evaluate(() => { const s = document.querySelector('[data-section="kits-hepta"] .dim-wizard-grid'); return s?.firstElementChild?.hasAttribute('data-hepta-slider'); });
  ok(firstKit, 'family: the card sits first beside the heptahedra kits');
  await page.screenshot({ path: `${SH}/00-family-card.png` });
  await card.scrollIntoViewIfNeeded(); await card.tap(); await page.waitForTimeout(500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  const probe = () => page.evaluate(() => window.__heptaSliderProbe());
  const caption = () => page.locator(`${P} .ch-param-caption`).textContent();
  const slide = async (u) => { await page.locator(`${P} .ch-param-row input`).fill(String(u)); await page.waitForTimeout(700); await page.locator(`${P} .ch-param-row input`).dispatchEvent('change'); await page.waitForTimeout(500); };
  const expand = async (d) => { await page.locator(`${P} .ch-size-row input`).fill(String(d + 1)); await page.waitForTimeout(900); };
  const view = async (v) => { await page.selectOption(`${P} [data-select="part"]`, v); await page.waitForTimeout(700); };
  const expandShown = () => page.locator(`${P} .ch-size-row`).isVisible();
  ok((await probe()).part === 'hull', 'opens on Hull');
  // each zone's middle and one edge, depth 0 and 3; body D 60, I 20, C 24, T 4, O 8; depth d holds body × (1 + 4 + … + (d + 1)²)
  const ZONES = [['D', 0, 160, 60, 'dodecahedron'], ['I', 210, 370, 20, 'icosahedron'], ['C', 420, 580, 24, 'cube'], ['T', 630, 790, 4, 'tetrahedron'], ['O', 840, 1000, 8, 'octahedron']];
  for (const [key, z0, z1, body, words] of ZONES) {
    await view('hull'); await slide((z0 + z1) / 2);
    for (const [d, f] of [[0, 1], [3, 30]]) {
      await expand(d);
      const pr = await probe(), cap = await caption();
      ok(await expandShown(), `${key}: Expand shows`);
      ok(total(pr.drawn) === body * f && (d === 0 ? pr.drawn[`hepta${key}`] === body : pr.drawn[`hepta${key}New`] === body * 16), `${key} depth ${d}: ${body * f} pieces (${JSON.stringify(pr.drawn)})`);
      ok(cap === `DICTO Heptahedron ${key} — ${words} · depth ${d} · ${(body * f).toLocaleString('en')} pieces`, `${key} depth ${d}: caption "${cap}"`);
      await page.screenshot({ path: `${SH}/zone-${key}-depth${d}.png` });
    }
    await slide(z1 === 1000 ? z0 : z1);   // the zone's edge: still this build
    ok(total((await probe()).drawn) === body * 30, `${key}: at the zone's edge still its build`);
    await expand(1);
    await view('piece'); ok(total((await probe()).drawn) === 1 && !(await expandShown()), `${key}: one piece, Expand hidden`);
    await view('tiling'); const pt = await probe();
    ok(total(pt.drawn) === 16 && pt.drawn[`hepta${key}`] === 8 && pt.drawn[`hepta${key}B`] === 8, `${key}: block 16 pieces (8 + 8 point reflections)`);
  }
  // a morph band: the piece alone, no hull, Expand hidden
  await view('hull'); await slide(185);
  { const pr = await probe(), cap = await caption();
    ok(pr.param.value === 0.5 && total(pr.drawn) === 1 && !(await expandShown()), `band D–I: the piece alone (${JSON.stringify(pr.drawn)})`);
    ok(cap.startsWith('between D (dodecahedron) and I (icosahedron)'), `band D–I: caption "${cap}"`);
    await page.screenshot({ path: `${SH}/band-D-I.png` }); }
  // pull apart in the icosahedron's zone
  await view('hull'); await slide(290);
  await page.locator(`${P} .ch-apart-row input`).fill('400'); await page.waitForTimeout(700);
  await page.screenshot({ path: `${SH}/stop-I-body-apart.png` });
  ok(errors.length === 0, `family route: no page errors (${errors.join(' | ')})`);
  await page.close();
}
// 2. By link
{
  const page = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const errors = await open(page, '&site=polyhedraverse&open=heptaslider:c:hull:2');
  await page.waitForTimeout(1500); await keep(page);
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1000);
  const pr = await page.evaluate(() => window.__heptaSliderProbe());
  ok(pr.part === 'hull' && pr.param.value === 2 && pr.size === 3 && total(pr.drawn) === 336, `link ?open=heptaslider:c:hull:2 opens the cube's build at depth 2 (${JSON.stringify(pr.drawn)})`);
  ok(errors.length === 0, `link: no page errors (${errors.join(' | ')})`);
  await page.close();
}
// 3. Euclid's roofs
{
  const page = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const errors = await open(page, '&site=kaleidohedra&open=roofFold');
  await page.waitForTimeout(1500); await keep(page);
  await page.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await page.waitForTimeout(800);
  const opts = await page.locator(`${RP} [data-select="mode"] option`).allTextContents();
  ok(opts.includes("Euclid's roofs"), `roofs: in the View menu (${opts.join(' / ')})`);
  await page.selectOption(`${RP} [data-select="mode"]`, 'roofs'); await page.waitForTimeout(900);
  const probe = () => page.evaluate(() => window.__roofFoldProbe());
  const cap = () => page.locator(`${RP} .rf-roof-caption`).textContent();
  const slide = async (u) => { await page.locator(`${RP} .rf-roof-row input`).fill(String(u)); await page.waitForTimeout(800); };
  ok(!(await page.locator(`${RP} [data-select="piece"]`).isVisible()), 'roofs: the build\'s Piece menu hides');
  for (const [u, stop, words, tag] of [[0, 'cube', 'cube', 'h0-cube'], [500, 'dodeca', 'dodecahedron (Euclid, Elements XIII.17)', 'h0.618-dodecahedron'], [1000, 'rhombic', 'rhombic dodecahedron (Kepler)', 'h1-rhombic'], [250, null, null, 'h0.309-between']]) {
    await slide(u);
    const pr = await probe(), c = await cap();
    ok(pr.roofs && pr.roofs.stop === stop && pr.roofs.roofs === 6 && pr.roofs.roofFaces === 24 && pr.roofs.cubeFaces === 6, `roofs ${tag}: 6 roofs on the cube (${JSON.stringify(pr.roofs)})`);
    ok(words ? c.endsWith(words) : !c.includes('·'), `roofs ${tag}: caption "${c}"`);
    await page.screenshot({ path: `${SH}/roofs-${tag}.png` });
  }
  await page.selectOption(`${RP} [data-select="mode"]`, 'built'); await page.waitForTimeout(600);
  ok((await probe()).roofs === null && await page.locator(`${RP} [data-select="piece"]`).isVisible(), 'roofs: back to As built, the build\'s controls return');
  ok(errors.length === 0, `roofs: no page errors (${errors.join(' | ')})`);
  await page.close();
  const p2 = await b.newPage({ viewport: vp, hasTouch: true, isMobile: true });
  const e2 = await open(p2, '&site=kaleidohedra&open=roofFold:roofs');
  await p2.waitForTimeout(1500); await keep(p2); await p2.waitForSelector(`${RP}.visible`, { timeout: 15000 }); await p2.waitForTimeout(600);
  ok((await p2.evaluate(() => window.__roofFoldProbe())).mode === 'roofs', 'roofs: ?open=roofFold:roofs opens the view');
  ok(e2.length === 0, `roofs link: no page errors (${e2.join(' | ')})`);
  await p2.close();
}
await b.close();
console.log(log.join('\n'));
console.log(`hepta-slider: ${checks} checks passed`);
