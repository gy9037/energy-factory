// b11: EXP-04 comparison sheets (headless Chromium). Columns: original design PR3 (old font) | product P7 (batch-7 screenshot, used only to list diffs) | b11 candidate.
// Writes only inside O/exp04. Hard timeout 120 s.
import { chromium } from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath, pathToFileURL } from 'node:url'; import crypto from 'node:crypto';
const killer = setTimeout(() => { console.error('TIMEOUT'); process.exit(3); }, 120000);
const X = path.dirname(fileURLToPath(import.meta.url)); const R = path.resolve(X, '../../../../..');
const P7 = path.join(R, 'product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b7-r2/jobs');
const PR3 = path.join(R, 'research/2026-10-30-ui-design-pack/pages-r3/EXP-04');
const u = p => pathToFileURL(p).href;
const prod = (w, s) => path.join(P7, `r3s1-shot-${w}-day/screens/EXP-04-${w}x${w === 1920 ? 1080 : 720}-${s}-day.png`);
const cand = (w, s) => path.join(X, `candidate-${w}-${s}-day.png`);
const sheets = [
  { name: 'sheet-1280-100-day.png', cols: [['原设计 PR3 1280/100/day（旧字体）', path.join(PR3, 'mockup.png')], ['产品 P7 1280/100/day（只列差异）', prod(1280, 100)], ['b11 候选 1280/100/day', cand(1280, 100)]], w: 640, h: 360 },
  { name: 'sheet-1920-100-day.png', cols: [['原设计 PR3 1920/100/day（旧字体）', path.join(PR3, 'mockup-1920-100-day.png')], ['产品 P7 1920/100/day（只列差异）', prod(1920, 100)], ['b11 候选 1920/100/day', cand(1920, 100)]], w: 640, h: 360 },
  { name: 'sheet-125-150-day.png', rows: [[1280, 125], [1280, 150], [1920, 125], [1920, 150]], w: 640, h: 360 },
];
const browser = await chromium.launch({ headless: true }); const page = await browser.newPage({ deviceScaleFactor: 1 });
const css = `<style>@font-face{font-family:SHSCN;src:url('${u(path.join(X, '../fonts/SourceHanSansCN-Regular.otf'))}')}body{margin:0;background:#222;font-family:SHSCN;color:#eee;font-size:16px}.g{display:grid;gap:8px;padding:8px}.c{display:flex;flex-direction:column;gap:4px}img{display:block;border:1px solid #555}</style>`;
const out = [];
for (const s of sheets) {
  let html;
  if (s.cols) html = `<div class="g" style="grid-template-columns:repeat(3,${s.w}px)">${s.cols.map(([t, p]) => `<div class="c"><div>${t}</div><img src="${u(p)}" style="width:${s.w}px;height:${s.h}px"></div>`).join('')}</div>`;
  else html = `<div class="g" style="grid-template-columns:repeat(2,${s.w}px)">${s.rows.map(([w, k]) => [[`产品 P7 ${w}/${k}/day（只列差异）`, prod(w, k)], [`b11 候选 ${w}/${k}/day`, cand(w, k)]].map(([t, p]) => `<div class="c"><div>${t}</div><img src="${u(p)}" style="width:${s.w}px;height:${s.h}px"></div>`).join('')).join('')}</div>`;
  const hp = path.join(X, '_sheet-' + s.name.replace('.png', '.html')); fs.writeFileSync(hp, `<!doctype html><meta charset="utf-8">${css}${html}`); await page.goto(u(hp)); // file: origin so file: images load (setContent on about:blank failed, run sheet-1)
  await page.evaluate(async () => { await document.fonts.ready; await Promise.all([...document.images].map(i => i.decode())); });
  const box = await page.evaluate(() => { const g = document.querySelector('.g').getBoundingClientRect(); return { w: Math.ceil(g.width), h: Math.ceil(g.height) }; });
  await page.setViewportSize({ width: box.w, height: box.h });
  const p = path.join(X, s.name); await page.screenshot({ path: p, fullPage: true });
  out.push({ png: 'exp04/' + s.name, sha256: crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex'), inputs: (s.cols ? s.cols.map(c => c[1]) : s.rows.flatMap(([w, k]) => [prod(w, k), cand(w, k)])).map(f => ({ path: path.relative(R, f), sha256: crypto.createHash('sha256').update(fs.readFileSync(f)).digest('hex') })) });
}
fs.writeFileSync(path.join(X, 'sheets.json'), JSON.stringify({ browser: browser.version(), note: 'comparison sheets only; product screenshots are used to list differences, not as design source', sheets: out }, null, 1));
await browser.close(); clearTimeout(killer); console.log(JSON.stringify(out.map(o => o.png))); process.exit(0);
