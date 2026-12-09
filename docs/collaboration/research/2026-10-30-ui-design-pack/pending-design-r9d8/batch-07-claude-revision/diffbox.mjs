// pixel-diff bounding boxes between two runs (headless chromium canvas decode). usage: node diffbox.mjs runA runB
import { chromium } from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const killer = setTimeout(() => { console.error('TIMEOUT'); process.exit(3); }, 120000);
const O = path.dirname(fileURLToPath(import.meta.url)); const [A, B] = process.argv.slice(2);
const b = await chromium.launch({ headless: true }); const p = await b.newPage(); p.setDefaultTimeout(30000);
const out = {};
for (const id of fs.readdirSync(path.join(O, 'runs', B, 'pages'))) for (const fn of fs.readdirSync(path.join(O, 'runs', B, 'pages', id)).filter(f => f.endsWith('.png'))) {
  const fa = path.join(O, 'runs', A, 'pages', id, fn), fb = path.join(O, 'runs', B, 'pages', id, fn); if (!fs.existsSync(fa)) continue;
  out[id + '/' + fn] = await p.evaluate(async ([a, c]) => { const ld = async s => { const i = new Image(); i.src = 'data:image/png;base64,' + s; await i.decode(); const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; const g = cv.getContext('2d'); g.drawImage(i, 0, 0); return g.getImageData(0, 0, i.width, i.height).data; };
    const x = await ld(a), y = await ld(c); let x0 = 1e9, y0 = 1e9, x1 = -1, y1 = -1, n = 0; for (let k = 0; k < x.length; k += 4) if (x[k] !== y[k] || x[k + 1] !== y[k + 1] || x[k + 2] !== y[k + 2]) { const q = k / 4, px = q % 1280, py = Math.floor(q / 1280); n++; x0 = Math.min(x0, px); y0 = Math.min(y0, py); x1 = Math.max(x1, px); y1 = Math.max(y1, py); } return n ? { changedPixels: n, bbox: [x0, y0, x1 - x0 + 1, y1 - y0 + 1] } : { changedPixels: 0 }; }, [fs.readFileSync(fa).toString('base64'), fs.readFileSync(fb).toString('base64')]);
}
await b.close(); fs.writeFileSync(path.join(O, `diff-${A}-vs-${B}.json`), JSON.stringify(out, null, 1)); console.log(JSON.stringify(out)); clearTimeout(killer); process.exit(0);
