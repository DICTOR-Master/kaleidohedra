// Star Pyrochlores (DICTO 2026-12-16), through the real UI: listed once in Book One right after the Golden Breathing Pyrochlore and
// opened from there by touch (iPad); each network by link (?open=starPyro:<net>) with its piece counts; Fill the grooves, Cages, One
// star, the halves and Cells; the panel on a phone. No page errors. Screenshots in $SHOTS (default /tmp/star-pyro-shots).
import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';
import { unfold } from './menu-unfold.mjs';

const BASE = process.env.BASE_URL ?? 'http://localhost:8000', SH = process.env.SHOTS ?? '/tmp/star-pyro-shots';
mkdirSync(SH, { recursive: true });
const P = '#worldstarPyro-panel';
const b = await chromium.launch();
let checks = 0;
const ok = (cond, msg) => { assert.ok(cond, msg); checks++; console.log(`ok  ${msg}`); };
async function start(viewport, touch, query) {
  const page = await (await b.newContext({ viewport, hasTouch: touch, isMobile: touch })).newPage();
  const errors = []; page.on('pageerror', (e) => errors.push(String(e))); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  await page.goto(`${BASE}/index.html?probe${query}`);
  await page.waitForSelector('#welcome-overlay', { state: 'visible', timeout: 30000 }); await page.keyboard.press('Enter');
  return { page, errors };
}
const probe = (page) => page.evaluate(() => window.__starPyroProbe());
const shot = (page, name) => page.screenshot({ path: `${SH}/${name}.png` });
const click = async (page, sel, touch) => { const l = page.locator(`${P} ${sel}`); if (touch) await l.tap(); else await l.click(); await page.waitForTimeout(700); };

// 1. From the menu, by touch: in Book One, right after the Golden Breathing Pyrochlore, listed once
{
  const { page, errors } = await start({ width: 1024, height: 1366 }, true, '&site=kaleidohedra');
  await page.waitForSelector('.dim-wizard-overlay.open');
  if (!(await page.locator('[data-action="tool:breathingWorld"]').count())) await page.tap('.dim-wizard-card-btn[data-dim="3D"]');
  await unfold(page, 'tool:starPyroWorld');
  const order = await page.$$eval('[data-action]', (els) => els.map((e) => e.dataset.action));
  ok(order.filter((a) => a === 'tool:starPyroWorld').length === 1, 'menu: listed once');
  ok(order.indexOf('tool:starPyroWorld') === order.indexOf('tool:breathingWorld') + 1, 'menu: right after the Golden Breathing Pyrochlore');
  ok(await page.locator('.bm-book[data-book="One"] [data-action="tool:starPyroWorld"]').count() === 1, 'menu: in Book One');
  const btn = page.locator('[data-action="tool:starPyroWorld"]').first(); await btn.scrollIntoViewIfNeeded(); await btn.tap();
  await page.waitForSelector(`${P}.visible`, { timeout: 15000 }); await page.waitForTimeout(1200);
  const p = await probe(page);
  ok(p.net === 'tt' && p.drawn.core === 13 && p.drawn.limb === 52 && p.drawn.small === 28, 'opens on the TT Star Pyrochlore: 13 stars, 28 small tetrahedra');
  await shot(page, 'ipad-tt');
  ok(errors.length === 0, `menu: no page errors ${errors.join(' | ')}`);
  await page.context().close();
}
// 2. Each network by link, desktop
for (const net of ['tt', 'to', 'hex', 'tri']) {
  const { page, errors } = await start({ width: 1440, height: 900 }, false, `&open=starPyro:${net}`);
  await page.waitForSelector(`${P}.visible`, { timeout: 20000 }); await page.waitForTimeout(1500);
  let p = await probe(page);
  ok(p.net === net, `${net}: opens by link`);
  if (net === 'tt' || net === 'to') {
    await shot(page, `${net}-stars`);
    if (p.fill) await click(page, '[data-sp-fill]');
    await click(page, '[data-sp-fill]'); p = await probe(page);
    ok(p.fill && p.drawn[net === 'tt' ? 'groove' : 'wedge'] === 78, `${net}: Fill the grooves adds 6 per star`);
    await shot(page, `${net}-filled`);
    await click(page, '[data-sp-fill]');
    if (net === 'tt') {
      await click(page, '[data-sp-cages]'); p = await probe(page);
      ok(p.drawn.cageL === 4 && p.drawn.cageS === 4 && p.glass >= 2, 'tt: Cages shows the 4 large and 4 small cages, see-through');
      await shot(page, 'tt-cages');
      await click(page, '[data-sp-one]'); p = await probe(page);
      ok(p.drawn.core === 1 && p.drawn.small === 4, 'tt: One star with its 4 small tetrahedra (and the cages)');
      await shot(page, 'tt-one-cages');
      await click(page, '[data-sp-cages]'); await click(page, '[data-sp-one]');
    } else ok(await page.locator(`${P} [data-sp-cages]`).isHidden(), 'to: no Cages button');
  } else {
    for (const h of ['up', 'down', 'both']) {
      await click(page, `[data-sp-half="${h}"]`); p = await probe(page);
      ok(p.half === h && (h === 'both' ? p.drawn.pyroK > 20 : p.drawn.pyroK > 10), `${net}: ${h} half shown`);
      await shot(page, `${net}-${h}`);
    }
    if (p.cells) await click(page, '[data-sp-cells]');
    p = await probe(page); ok(!p.cells && !Object.keys(p.drawn).some((k) => k.startsWith('cell')), `${net}: Cells off hides the cells`);
    await shot(page, `${net}-both-nocells`);
    await click(page, '[data-sp-cells]'); await click(page, '[data-sp-half="up"]');
    ok(await page.locator(`${P} .sp-star-row`).isHidden(), `${net}: star buttons hidden`);
  }
  ok(errors.length === 0, `${net}: no page errors ${errors.join(' | ')}`);
  await page.context().close();
}
// 3. Phone: the panel fits and folds
{
  const { page, errors } = await start({ width: 390, height: 844 }, true, '&open=starPyro:hex');
  await page.waitForSelector(`${P}.visible`, { timeout: 20000 }); await page.waitForTimeout(1500);
  const box = await page.locator(P).boundingBox();
  ok(box && box.x >= 0 && box.x + box.width <= 390, 'phone: the panel fits the width');
  ok(await page.locator(`${P} .panel-min`).count() === 1, 'phone: the panel has its minimise chevron');
  await page.locator(`${P} .panel-min`).tap(); await page.waitForTimeout(500);
  ok(await page.locator(`${P}.minimised`).count() === 1, 'phone: the chevron folds the panel');
  await page.locator(`${P} .panel-min`).tap(); await page.waitForTimeout(500);
  await shot(page, 'phone-hex');
  ok(errors.length === 0, `phone: no page errors ${errors.join(' | ')}`);
  await page.context().close();
}
await b.close();
console.log(`${checks} checks passed`);
