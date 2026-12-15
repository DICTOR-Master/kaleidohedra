import { chromium } from 'playwright';
const b = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--allow-file-access-from-files'] });
const page = await b.newPage({ viewport: { width: 2000, height: 1130 }, deviceScaleFactor: 1 });
page.on('console', m => { if (m.type() === 'error') console.log('ERR', m.text()); });
await page.goto('file:///tmp/hnet/nest3/rhombi.html'); await page.waitForFunction(() => window.READY === true, null, { timeout: 120000 });
await page.waitForTimeout(1500);
await page.screenshot({ path: '/tmp/hnet/nest3/rhombi.png', fullPage: true });
await page.pdf({ path: '/tmp/hnet/nest3/rhombi-raw.pdf', width: '2000px', height: '1130px', printBackground: true });
console.log('shot'); await b.close();
