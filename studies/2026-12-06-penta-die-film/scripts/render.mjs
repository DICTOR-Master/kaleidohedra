// Renders frames of the Penta-die film headless (Playwright Chromium, software WebGL), deterministically: frame f = page renderFrame(f).
// Usage: PW_MODULES=<node_modules dir> node scripts/render.mjs <three package dir (r185)> <out dir> <from> <to> [shellflips 0|1] [step] [extra query, e.g. gain=1.2]
// (frames from..to-1, every step-th, or a comma list of frames as <from>; files f00000.png ...). Prints "PROGRESS <fraction> frames" lines.
import http from 'node:http';
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { createRequire } from 'node:module';
// Playwright from a node_modules folder named by PW_MODULES (the folder that holds playwright/)
const { chromium } = createRequire(path.join(process.env.PW_MODULES ?? '.', 'x.js'))('playwright');

const [threeDir, outDir, from, to, shellflips = '1', step = '1', extra = ''] = process.argv.slice(2);
const pageDir = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'page');
mkdirSync(outDir, { recursive: true });
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json' };
const server = http.createServer((req, res) => {
  const u = decodeURIComponent(req.url.split('?')[0]);
  const file = u.startsWith('/vendor/') ? path.join(threeDir, 'build', path.basename(u))
    : u.startsWith('/addons/') ? path.join(threeDir, 'examples', 'jsm', path.normalize(u.slice(8)).replace(/^(\.\.[/\\])+/, ''))
    : path.join(pageDir, u === '/' ? 'index.html' : u);
  if (!existsSync(file)) { res.writeHead(404); res.end(); return; }
  res.writeHead(200, { 'content-type': TYPES[path.extname(file)] ?? 'application/octet-stream' }); res.end(readFileSync(file));
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const port = server.address().port;
const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const page = await browser.newPage({ viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1 });
page.on('console', (m) => { if (m.type() === 'error') console.log('console error:', m.text()); });
page.on('pageerror', (e) => console.log('page error:', e.message));
await page.goto(`http://127.0.0.1:${port}/?shellflips=${shellflips}${extra ? '&' + extra : ''}`);
await page.waitForFunction(() => window.FILM_READY === true, null, { timeout: 120000 });
console.log('FILM', JSON.stringify(await page.evaluate(() => window.FILM)));
const a = +from.split(',')[0], b = +to, st = +step, t0 = Date.now();
const list = from.includes(',') ? from.split(',').map(Number) : Array.from({ length: Math.ceil((b - a) / st) }, (_, i) => a + i * st);
for (let n = 0; n < list.length; n++) { const f = list[n];
  const url = await page.evaluate((f) => window.renderFrame(f), f);
  writeFileSync(path.join(outDir, `f${String(f).padStart(5, '0')}.png`), Buffer.from(url.split(',')[1], 'base64'));
  if (n % 30 === 0) console.log(`PROGRESS ${((f - a) / (b - a)).toFixed(3)} frames (frame ${f}, ${((Date.now() - t0) / 1000 / (n + 1)).toFixed(2)} s/frame)`);
}
console.log(`done ${a}..${b} step ${st}`);
await browser.close(); server.close();
