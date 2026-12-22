// REBUILD (22 Dec 2026): render.mjs unchanged except that it serves and renders page-v2/ (the rebuilt film) in place of page/.
// Renders frames of the Platonic heptahedra film headless (Playwright Chromium, software WebGL), deterministically: frame f = the page's
// renderFrame(f). Taken from the Penta-die film's render.mjs (studies/2026-12-06-penta-die-film). It serves the study folder (page/ and
// data/) with three.js under page/vendor/ and page/addons/.
// Usage: PW_MODULES=<node_modules dir> node scripts/render.mjs <three package dir (r185)> <out dir> <from> <to> [step] [w] [h]
//   frames from..to-1, every step-th, or a comma list of frames as <from>; files f00000.png ...; prints "PROGRESS <fraction>" lines.
//   <out dir> = --timeline <file.json>: writes the page's TIMELINE (passages, term times, every landing) instead of frames.
//   <out dir> = --serve: only serves the page (open the printed address in a browser to play the loop).
import http from 'node:http';
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { createRequire } from 'node:module';

const [threeDir, outDir, from = '0', to = '1', step = '1', w = '1920', h = '1080'] = process.argv.slice(2);
const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.png': 'image/png' };
const server = http.createServer((req, res) => {
  const u = path.normalize(decodeURIComponent(req.url.split('?')[0])).replace(/^(\.\.[/\\])+/, '');
  const file = u.startsWith('/page-v2/vendor/') ? path.join(threeDir, 'build', path.basename(u))
    : u.startsWith('/page-v2/addons/') ? path.join(threeDir, 'examples', 'jsm', u.slice('/page-v2/addons/'.length))
    : path.join(root, u === '/' ? 'page-v2/index.html' : u);
  if (!existsSync(file)) { res.writeHead(404); res.end(); return; }
  res.writeHead(200, { 'content-type': TYPES[path.extname(file)] ?? 'application/octet-stream' }); res.end(readFileSync(file));
});
await new Promise((r) => server.listen(outDir === '--serve' ? +(process.env.PORT ?? 8765) : 0, '127.0.0.1', r));
const port = server.address().port;
if (outDir === '--serve') { console.log(`playing at http://127.0.0.1:${port}/page-v2/index.html (space pauses, arrows step 5 s; ?t=seconds to start later)`); }
else {
  const { chromium } = createRequire(path.join(process.env.PW_MODULES ?? '.', 'x.js'))('playwright');
  const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const page = await browser.newPage({ viewport: { width: +w, height: +h }, deviceScaleFactor: 1 });
  page.on('console', (m) => { if (m.type() === 'error') console.log('console error:', m.text()); });
  page.on('pageerror', (e) => console.log('page error:', e.message));
  await page.goto(`http://127.0.0.1:${port}/page-v2/index.html?render=1&w=${w}&h=${h}`);
  await page.waitForFunction(() => window.FILM_READY === true, null, { timeout: 120000 });
  console.log('FILM', JSON.stringify(await page.evaluate(() => window.FILM)));
  if (outDir === '--timeline') {
    writeFileSync(from, JSON.stringify(await page.evaluate(() => window.TIMELINE)));
    console.log(`timeline written: ${from}`);
  } else {
    mkdirSync(outDir, { recursive: true });
    const a = +from.split(',')[0], b = +to, st = +step, t0 = Date.now();
    const list = from.includes(',') ? from.split(',').map(Number) : Array.from({ length: Math.ceil((b - a) / st) }, (_, i) => a + i * st);
    for (let n = 0; n < list.length; n++) { const f = list[n];
      const url = await page.evaluate((f) => window.renderFrame(f), f);
      writeFileSync(path.join(outDir, `f${String(f).padStart(5, '0')}.png`), Buffer.from(url.split(',')[1], 'base64'));
      if (n % 30 === 0) console.log(`PROGRESS ${(n / list.length).toFixed(3)} frames (frame ${f}, ${((Date.now() - t0) / 1000 / (n + 1)).toFixed(2)} s/frame)`);
    }
    console.log(`done ${list.length} frames`);
  }
  await browser.close(); server.close();
}
