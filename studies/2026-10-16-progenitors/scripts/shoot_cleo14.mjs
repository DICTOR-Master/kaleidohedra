// node shoot_cleo.mjs -> /tmp/cleo14/*.png (render_cleo14.html + cleo-build.json from ~/cleo-hold/progenitors on :8001)
import { chromium } from 'playwright'; import fs from 'node:fs'; fs.mkdirSync('/tmp/cleo14', { recursive: true });
const b = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
async function shot(qs, name, px = 1200) { const p = await b.newPage({ viewport: { width: px, height: px } });
  await p.goto(`http://localhost:8001/progenitors/render_cleo14.html?${qs}&px=${px}`); await p.waitForFunction(() => document.title === 'ready', null, { timeout: 300000 });
  await p.screenshot({ path: `/tmp/cleo14/${name}.png` }); await p.close(); console.log(name); }
for (const k of ['KS', 'DS', 'ID', 'O']) await shot(`mode=one&k=${encodeURIComponent(k)}`, `one-${k.replace('·φ³', 'p3')}`, 500);
await b.close();
