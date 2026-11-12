// b10 item 5: 600-role hierarchy evidence. Builds side-by-side 2x crops (b09 PingFang 400-only | b10 Source Han Sans Regular+Medium) from the rendered PNGs.
// Headless Chromium only; reads b09 PNGs (read only), writes only O/hierarchy-600/. Usage: node crop_sheet.mjs
import { chromium } from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath, pathToFileURL } from 'node:url'; import crypto from 'node:crypto';
const killer = setTimeout(() => { console.error('TOTAL TIMEOUT'); process.exit(3); }, 120000);
const O = path.dirname(fileURLToPath(import.meta.url)); const B9 = path.join(O, '..', 'batch-09-claude-revision');
const crops = [
  { id: 'lay-right-cards', page: 'LAY-01-1280-150-night-U3', rect: [932, 76, 336, 528], note: 'LAY 150: card titles 20 Medium, path names 20 Medium vs states 18 Regular, amounts 20 Medium vs labels 18 Regular' },
  { id: 'lay-head-palette', page: 'LAY-01-1280-150-night-U3', rect: [12, 12, 912, 250], note: 'LAY 150: page title 27 Medium, selected title 21 Medium, build-card names 18 Medium, price 20 Medium' },
  { id: 'main150-aside', page: 'A-01-ROUTE-1280-150-night', rect: [936, 56, 344, 632], note: 'A-01 UI150: right-column title, card titles 20 Medium; summary values 18 Medium vs labels 18 Regular; primary button 18 Medium' },
  { id: 'main125-aside', page: 'A-01-ROUTE-1280-125-night', rect: [944, 56, 336, 632], note: 'A-01 UI125: same roles at 18/16/14' },
  { id: 'pending100-aside', page: 'A-INCOME-PENDING-1280-100-night-guide-on', rect: [950, 56, 330, 624], note: 'UI100: card titles 14 Medium, main number 16 Medium, path names 12 Medium vs states 11 Regular' },
  { id: 'pending100-guide', page: 'A-INCOME-PENDING-1280-100-night-guide-on', rect: [64, 564, 886, 116], note: 'UI100 guide: title 14 Medium vs body 12 Regular; primary button 12 Medium' },
  { id: 'dev150-alert-detail', page: 'DEV-ALERT-1280-150-night', rect: [98, 96, 1148, 470], note: 'DEV 150: page title 32 Medium, alert first line 18 Medium, repair amount 20 Medium, detail title 18 Medium' },
];
const b64 = p => 'data:image/png;base64,' + fs.readFileSync(p).toString('base64');
const browser = await chromium.launch({ headless: true });
const bver = browser.version();
const ctx = await browser.newContext({ deviceScaleFactor: 1, viewport: { width: 1400, height: 900 } });
const page = await ctx.newPage(); page.setDefaultTimeout(30000);
const outDir = path.join(O, 'hierarchy-600'); fs.mkdirSync(outDir, { recursive: true });
const records = [];
for (const c of crops) {
  const [x, y, w, h] = c.rect; const z = 2;
  const cell = (src, label) => `<div style="display:inline-block;vertical-align:top;margin:0 12px 0 0"><div style="font:14px monospace;color:#ddd;margin:4px 0">${label}</div><div style="width:${w * z}px;height:${h * z}px;overflow:hidden;position:relative;outline:1px solid #555"><img src="${src}" style="position:absolute;left:${-x * z}px;top:${-y * z}px;width:${(c.page.includes('1920') ? 1920 : 1280) * z}px;image-rendering:pixelated"></div></div>`;
  const html = `<body style="margin:8px;background:#000">${cell(b64(path.join(B9, 'pages', c.page, 'mockup.png')), 'b09 (PingFangSC-Regular, every role 400)')}${cell(b64(path.join(O, 'pages', c.page, 'mockup.png')), 'b10 (SourceHanSansCN Regular 400 + Medium for 600 roles)')}</body>`;
  await page.setViewportSize({ width: Math.min(4000, w * z * 2 + 60), height: Math.min(4000, h * z + 50) });
  await page.setContent(html); await page.evaluate(async () => { await Promise.all([...document.images].map(i => i.decode())); });
  const png = path.join(outDir, `${c.id}.png`); await page.screenshot({ path: png, fullPage: true });
  records.push({ ...c, zoom: z, png: path.relative(O, png), sha256: crypto.createHash('sha256').update(fs.readFileSync(png)).digest('hex') });
}
await browser.close();
fs.writeFileSync(path.join(outDir, 'crops.json'), JSON.stringify({ browser: bver, generatedAt: new Date().toISOString(), purpose: 'b10 item 5 hierarchy evidence (not an approval)', records }, null, 1));
console.log(JSON.stringify(records.map(r => r.png)));
clearTimeout(killer); process.exit(0);
