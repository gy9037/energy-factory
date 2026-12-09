// R9d8-b12-20261110-v1: schematic renders for the batch-12 design-decision proposals a-e (review-candidate, not approved).
// Headless Chromium only (chromium.launch({headless:true})). Writes only inside O/proposals. Hard timeout 240 s.
// a: LAY-01-1280-150-day-U3 page of this design system (scene.html), left-bottom list height variants applied in the DOM after load.
// b: local schematic (no page of this system shows the selection-panel scroll), standalone HTML.
// c: A-01 hi shell 1280@125/150 day of this system (scene.html?page=MAIN) + a schematic tutorial panel overlay at candidate rects.
// d/e: Chromium line-break measurement of help copy at the five product widths/sizes (approximation of Godot; marked inferred).
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath, pathToFileURL } from 'node:url'; import crypto from 'node:crypto';
const killer = setTimeout(() => { console.error('TOTAL TIMEOUT 240s'); process.exit(3); }, 240000);
const P = path.dirname(fileURLToPath(import.meta.url)), O = path.dirname(P);
const { chromium } = await import('/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs');
const sha = p => crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
const ONLY = process.argv[2] || 'all';
const browser = await chromium.launch({ headless: true });
const bver = browser.version();
const out = { version: 'R9d8-b12-20261110-v1', status: 'review-candidate schematics (not design pages, not approved)', browser: bver, renderedAt: new Date().toISOString(), cases: {} };
const FONT_CSS = `@font-face{font-family:SHSCN;src:url('${pathToFileURL(path.join(O, 'fonts/SourceHanSansCN-Regular.otf'))}') format('opentype');font-weight:400}
@font-face{font-family:SHSCN;src:url('${pathToFileURL(path.join(O, 'fonts/SourceHanSansCN-Medium.otf'))}') format('opentype');font-weight:600}
*{box-sizing:border-box}body{margin:0;background:#0e1b24;color:#deeaed;font-family:SHSCN;font-weight:400;font-synthesis:none}.w6{font-weight:600}`;

async function newPage(w, h) { const ctx = await browser.newContext({ viewport: { width: w, height: h }, deviceScaleFactor: 1 }); const page = await ctx.newPage(); page.setDefaultTimeout(30000); return { ctx, page }; }
// font-use proof: every element with own text -> CSS.getPlatformFontsForNode; tally by computed weight : postScriptName
async function fontProof(page) {
  const faces = await page.evaluate(async () => { await document.fonts.ready; return { faces: [...document.fonts].filter(f => f.family.replace(/"/g, '') === 'SHSCN').map(f => ({ weight: f.weight, status: f.status })), c400: document.fonts.check('400 16px SHSCN'), c600: document.fonts.check('600 16px SHSCN') }; });
  const n = await page.evaluate(() => { let i = 0; for (const el of document.querySelectorAll('body *')) { if ([...el.childNodes].some(c => c.nodeType === 3 && c.textContent.trim())) el.setAttribute('data-fp', i++); } return i; });
  const cdp = await page.context().newCDPSession(page); await cdp.send('DOM.enable'); await cdp.send('CSS.enable');
  const { root } = await cdp.send('DOM.getDocument', { depth: -1 }); const tally = {}; const mism = [];
  for (let i = 0; i < n; i++) {
    const { nodeId } = await cdp.send('DOM.querySelector', { nodeId: root.nodeId, selector: `[data-fp="${i}"]` }); if (!nodeId) continue;
    const { fonts } = await cdp.send('CSS.getPlatformFontsForNode', { nodeId });
    const { computedStyle } = await cdp.send('CSS.getComputedStyleForNode', { nodeId }); const wgt = computedStyle.find(s => s.name === 'font-weight').value;
    for (const f of fonts) { const k = wgt + ':' + f.postScriptName; tally[k] = (tally[k] || 0) + f.glyphCount; const exp = wgt === '600' ? 'SourceHanSansCN-Medium' : 'SourceHanSansCN-Regular'; if (f.postScriptName !== exp) mism.push({ i, wgt, ps: f.postScriptName, glyphs: f.glyphCount }); }
  }
  await cdp.detach(); return { ...faces, textElements: n, glyphTallyByWeight: tally, mismatches: mism };
}
async function shot(page, rel) { const f = path.join(P, rel); fs.mkdirSync(path.dirname(f), { recursive: true }); await page.screenshot({ path: f }); return { png: 'proposals/' + rel, sha256: sha(f) }; }
const sceneURL = q => pathToFileURL(path.join(O, 'scene.html')).href + '?' + q;
const INPUT = JSON.parse(fs.readFileSync(path.join(O, 'inputs.json'), 'utf8'));

// ---------------- a: left-bottom 差额 list height (LAY-01 1280@150 day U3) ----------------
if (ONLY === 'all' || ONLY === 'a') {
  const ENTRY = ['出售 · 设备编号 {id} · 散热风扇 · 等级 {level} · {真实位置} · 出售回收 ', '{金额}'];  // R9d4.md:209 template, placeholders kept literally (schematic)
  for (const [key, listH] of [['a1-keep64', 64], ['a2-list92', 92], ['a3-list120', 120]]) {
    const { ctx, page } = await newPage(1280, 720);
    await page.goto(sceneURL('page=LAY&ui=150&theme=day&w=1280&kind=U3')); await page.waitForFunction(() => document.documentElement.dataset.ready === '1');
    const m = await page.evaluate(({ listH, ENTRY }) => {
      const dl = document.getElementById('draft-list'), pal = document.getElementById('palette'), bs = document.getElementById('building-list');
      const d = listH - 64; const r0 = dl.getBoundingClientRect();
      dl.style.top = (r0.top - d) + 'px'; dl.style.height = (r0.height + d) + 'px';
      pal.style.height = (pal.getBoundingClientRect().height - d) + 'px'; bs.style.height = (280 - d) + 'px';
      const l = dl.querySelector('.list64'); l.style.height = listH + 'px'; l.style.overflow = 'hidden';
      const coin = document.querySelector('.money img, .money svg, .money .icon'); const ci = coin ? coin.outerHTML.replace(/width:\d+px;height:\d+px;/, 'width:16px;height:16px;') : '';
      const row = `<div class="lrow" style="font-size:16px;line-height:26px">${ENTRY[0]}<span style="white-space:nowrap">${ci}<span>${ENTRY[1]}</span></span></div>`;
      const lines = Math.floor((listH - 8) / 26);                       // whole-line rule: 26px line boxes (current design list role 16/26), padding 4+4
      l.innerHTML = `<div class="clip" style="height:${lines * 26}px;overflow:hidden">${row}${row.replace('{id}', '{id2}')}</div>`;
      const lr = l.getBoundingClientRect(), cr = l.querySelector('.clip').getBoundingClientRect(), br = bs.getBoundingClientRect();
      const cards = [...bs.querySelectorAll('.buildcard')].map(c => c.getBoundingClientRect()); const full = cards.filter(c => c.top >= br.top - 0.5 && c.bottom <= br.bottom + 0.5).length;
      const entryLines = Math.round(l.querySelector('.lrow').getBoundingClientRect().height / 26);
      const ep = document.querySelector('.endplace').getBoundingClientRect();
      return { listH, listRect: [lr.left, lr.top, lr.width, lr.height], visibleWholeLines: lines, blankBelowLastLine: Math.round(lr.bottom - 4 - cr.bottom), entryLinesAtThisWidth: entryLines,
        firstEntryAmountVisible: entryLines <= lines, draftListRect: [12, r0.top - d, 288, r0.height + d], paletteH: 400 - d, buildScrollH: 280 - d, fullBuildCardsVisible: full, endPlaceRect: [ep.left, ep.top, ep.width, ep.height],
        rule: 'R9d.md:45 requires >=2 full build cards at 1280@150' };
    }, { listH, ENTRY });
    const s = await shot(page, `a/${key}-LAY-01-1280-150-day-U3.png`); const fp = await fontProof(page);
    out.cases[key] = { base: 'scene.html?page=LAY&ui=150&theme=day&w=1280&kind=U3 (system page) + DOM edit of #draft-list/#palette/#building-list', ...m, ...s, fontProof: fp }; await ctx.close();
  }
}

// ---------------- b: card cut at the scroll edge (local schematic) ----------------
if (ONLY === 'all' || ONLY === 'b') {
  const node = (n, st, w, fs) => `<div class="node" style="width:${w}px"><div class="w6" style="font-size:${fs}px;line-height:${fs + 8}px">${n}</div><div style="font-size:${fs - 2}px;line-height:${fs + 6}px;color:#9fd8b0">${st}</div></div>`;
  // example geometry: E1 = 1280@100 right column (w 304, 14/21 lines, viewport cut 10px into the card top); E2 = 1920@150 (w 440, 20/28, cut inside row 2)
  const EX = { E1: { w: 304, fs: 14, lh: 21, lines: 3, vpH: 3 * 21 + 8 + 10 + 4, title: 28, nodeH: 46, gap: 8 },
               E2: { w: 440, fs: 20, lh: 28, lines: 2, vpH: 2 * 28 + 8 + 40 + 56 + 26, title: 34, nodeH: 56, gap: 10 } };
  for (const [ek, e] of Object.entries(EX)) {
    const nw = (e.w - 16 - 24) / 3;
    const card = (mode) => {   // mode: cur | head | whole
      const rowsH = e.title + 8 + e.nodeH + e.gap + e.nodeH + 8;
      const inner = `<div class="ctitle w6" style="font-size:${e.fs + 2}px;line-height:${e.title}px;height:${e.title}px">供电路径</div>
        <div class="nrow">${node('发电', '健康', nw, e.fs)}<span class="ar">→</span>${node('升压', '健康', nw, e.fs)}<span class="ar">→</span>${node('输电', '健康', nw, e.fs)}</div>
        <div class="varrow" style="height:${e.gap}px">↓</div>
        <div class="nrow">${node('接入', '健康', nw, e.fs)}<span class="ar">←</span>${node('配电', '健康', nw, e.fs)}<span class="ar">←</span>${node('降压', '健康', nw, e.fs)}</div>`;
      return `<div class="card" data-mode="${mode}" style="height:${rowsH}px">${inner}</div>`;
    };
    const textLines = Array.from({ length: e.lines }, (_, i) => `<div style="font-size:${e.fs}px;line-height:${e.lh}px">示意文字行 ${i + 1}（右栏详情）</div>`).join('');
    const col = (label, mode) => `<div class="col"><div class="lab">${label}</div><div class="vp" style="width:${e.w + 16}px;height:${e.vpH}px" data-mode="${mode}"><div class="content">${textLines}<div style="height:8px"></div>${card(mode)}</div></div><div class="note" data-note="${mode}"></div></div>`;
    const html = `<!doctype html><meta charset="utf-8"><style>${FONT_CSS}
      .wrap{display:flex;gap:28px;padding:16px 20px}.lab{font-size:13px;line-height:20px;color:#efbd76;height:44px;width:${e.w + 16}px}.note{font-size:12px;line-height:18px;color:#a2bcc6;width:${e.w + 16}px;margin-top:6px}
      .vp{position:relative;overflow:hidden;background:#13222a;border:1px dashed #56707a;padding:0 8px}.vp::after{content:'';position:absolute;left:0;right:0;bottom:0;border-bottom:2px solid #e07a6a}
      .card{position:relative;background:linear-gradient(#1a2a32,#13222a);border:1px solid #344c56;border-radius:9px;padding:0 8px;overflow:hidden}
      .nrow{display:flex;align-items:center;gap:0}.node{border:1px solid #3f6b55;border-radius:6px;background:#173229;text-align:center;height:${e.nodeH}px;display:flex;flex-direction:column;justify-content:center}
      .ar{width:12px;text-align:center;color:#9fcab8;font-size:12px}.varrow{color:#9fcab8;font-size:10px;line-height:${e.gap}px;text-align:right;padding-right:${nw / 2}px}
      .hidden{visibility:hidden}.cutopen{border-bottom-left-radius:0!important;border-bottom-right-radius:0!important;border-bottom-color:transparent!important}
      .tag{position:absolute;right:6px;top:4px;font-size:11px;color:#efbd76}</style>
      <div class="wrap">${col('现状 B0：卡背景/边框不计单位<br>（露上边框或下一排的箭头）', 'cur')}${col('B1 推荐：卡头（上边框+上内距+标题行）为整体单位；<br>箭头随其后一排；被裁处底边开口', 'head')}${col('B2：整卡放得下才显示，否则整卡隐藏', 'whole')}</div>
      <div style="position:absolute;left:20px;bottom:6px;font-size:11px;color:#81979d">局部示意（${ek === 'E1' ? '1280@100 右栏宽 304、正文 14/21' : '1920@150 右栏宽 440、正文 20/28'}）；红线 = 滚动区真实裁剪边；不是整页设计稿</div>`;
    const W = 3 * (e.w + 16) + 2 * 28 + 40, H = 16 + 44 + e.vpH + 70;
    const f = path.join(P, 'b', `_${ek}.html`); fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, html);
    const { ctx, page } = await newPage(W, H); await page.goto(pathToFileURL(f).href); await page.evaluate(async () => { await document.fonts.load('400 18px SHSCN', '字'); await document.fonts.load('600 18px SHSCN', '字'); await document.fonts.ready; if (!document.fonts.check('400 18px SHSCN') || !document.fonts.check('600 18px SHSCN')) throw new Error('SHSCN not loaded'); });
    const m = await page.evaluate(() => {
      const res = {};
      for (const vp of document.querySelectorAll('.vp')) {
        const mode = vp.dataset.mode, vr = vp.getBoundingClientRect(), clip = vr.bottom - 1;   // inner clip edge
        const card = vp.querySelector('.card'), cr = card.getBoundingClientRect();
        const title = card.querySelector('.ctitle').getBoundingClientRect(); const rows = [...card.querySelectorAll('.nrow')].map(r => r.getBoundingClientRect()); const varrow = card.querySelector('.varrow');
        // units of the current product rule (B0): text lines + leaf node rows; card frame not a unit
        let visibleUntil = clip;
        if (mode === 'head') {
          const headBottom = title.bottom;                        // card head = top border + padding + title row
          if (headBottom > clip) { card.classList.add('hidden'); visibleUntil = cr.top; }
          else { let last = headBottom; rows.forEach((r, i) => { const top = i === 1 ? varrow.getBoundingClientRect().top : r.top; if (r.bottom <= clip) last = r.bottom; else { (i === 1 ? [varrow, card.querySelectorAll('.nrow')[1]] : [card.querySelectorAll('.nrow')[i]]).forEach(x => x.classList.add('hidden')); } });
                 if (rows.some(r => r.bottom > clip)) { card.style.height = (last - cr.top + 4) + 'px'; card.classList.add('cutopen'); } visibleUntil = Math.min(clip, last + 4); }
        } else if (mode === 'whole') {
          if (cr.bottom > clip) { card.classList.add('hidden'); visibleUntil = cr.top; }
        } else {
          rows.forEach((r, i) => { if (r.bottom > clip) card.querySelectorAll('.nrow')[i].classList.add('hidden'); });
          if (title.bottom > clip) card.querySelector('.ctitle').classList.add('hidden');
          const vis = [title, ...rows].filter(r => r.bottom <= clip); visibleUntil = vis.length ? Math.max(...vis.map(r => r.bottom)) : cr.top; }
        const textBottom = Math.max(...[...vp.querySelectorAll('.content > div')].slice(0, -2).map(d => d.getBoundingClientRect().bottom));
        const blank = Math.round(clip - Math.max(visibleUntil, textBottom));
        res[mode] = { viewport: [vr.left, vr.top, vr.width, vr.height], cardTop: cr.top, clipEdge: clip, peekingFramePx: mode === 'cur' && title.bottom > clip ? Math.round(clip - cr.top) : 0, blankBelowLastUnitPx: blank };
        vp.parentElement.querySelector('.note').textContent = `空白 ${blank}px` + (res[mode].peekingFramePx ? `；露出卡边 ${res[mode].peekingFramePx}px` : '');
      }
      return res;
    });
    const s = await shot(page, `b/b-${ek}-schematic.png`); const fp = await fontProof(page);
    out.cases['b-' + ek] = { kind: 'local schematic (no selection-panel page in this system)', html: `proposals/b/_${ek}.html`, measure: m, ...s, fontProof: fp }; await ctx.close();
  }
}

// ---------------- c: tutorial panel placement 1280@125/150 (A-01 hi shell) ----------------
if (ONLY === 'all' || ONLY === 'c') {
  const tut = INPUT && null; // tutorial copy below comes from _authoring/data.json TUT pages (read-only)
  const data = JSON.parse(fs.readFileSync(path.join(O, '..', '..', '_authoring', 'data.json'), 'utf8'));
  const TUT = data.pages.filter(p => /^TUT-0\d$/.test(p.id)).map(p => ({ id: p.id, body: p.body }));
  const MAPW = { 125: 880, 150: 872 }, RIGHT = { 125: [944, 56, 336, 632], 150: [936, 56, 344, 632] };
  const PROD = { 125: [156, 45, 967.5, 630], 150: [75, 24, 1128.8, 672] };       // D9 §6 product boxes (reference only; drawn as plain rects)
  const EXPG = { 125: [80, 40, 1120, 640], 150: [40, 24, 1200, 672] };          // R9d4 §5 EXP modal values (approved), reused for option C2
  for (const ui of [125, 150]) {
    const opts = { c0: { r: PROD[ui], mask: false, label: '现状 C0：整窗居中（产品几何 D9 §6）' }, c1: { r: [72, 116, MAPW[ui] - 16, 564], mask: false, label: '方案 C1：地图列内（导航与右栏之间，工具条下）' },
      c2: { r: EXPG[ui], mask: true, label: '方案 C2：按模态处理（遮罩 + EXP 定值）' }, c3: { r: [RIGHT[ui][0] + 8, 64, RIGHT[ui][2] - 16, 616], mask: false, label: '方案 C3：停靠右栏内' } };
    for (const [ok, o] of Object.entries(opts)) {
      const { ctx, page } = await newPage(1280, 720);
      await page.goto(sceneURL(`page=MAIN&ui=${ui}&theme=day&w=1280`)); await page.waitForFunction(() => document.documentElement.dataset.ready === '1');
      const m = await page.evaluate(({ o, ui, TUT, RIGHT, MAPW }) => {
        const i = ui === 125 ? 0 : 1, body = [16, 18][i], blh = [24, 28][i], sec = [14, 16][i], title = [22, 24][i], [x, y, w, h] = o.r.map(Math.round);
        const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
        const cv = document.getElementById('canvas');
        if (o.mask) cv.insertAdjacentHTML('beforeend', `<div class="box" style="left:0;top:0;width:1280px;height:720px;background:#030C12B8;z-index:300"></div>`);
        const list = TUT.map(t => `<div class="tr" style="border-bottom:1px solid #2c434c;padding:6px 0"><div class="w6" style="font-size:${body}px;line-height:${blh}px">${t.id}</div><div style="font-size:${body}px;line-height:${blh}px;color:#c9d6da">${esc(t.body)}</div></div>`).join('');
        cv.insertAdjacentHTML('beforeend', `<section id="tut" class="box panel" style="left:${x}px;top:${y}px;width:${w}px;height:${h}px;z-index:310;background:#1b2b33;border:1px solid #4a6470;border-radius:8px;box-shadow:0 8px 24px #0009">
          <div style="position:absolute;left:0;top:0;right:0;height:${blh + 24}px;border-bottom:1px solid #344D58;display:flex;align-items:center;padding:0 24px"><span class="w6" style="font-size:${title}px;line-height:${blh}px">教程</span><span style="flex:1"></span><span style="font-size:${sec}px;color:#a2bcc6">Esc 返回</span></div>
          <div id="tutbody" style="position:absolute;left:24px;right:24px;top:${blh + 36}px;bottom:${blh + 36}px;overflow:hidden">${list}</div>
          <div style="position:absolute;left:24px;right:24px;bottom:0;height:${blh + 24}px;border-top:1px solid #344D58;display:flex;align-items:center;gap:12px"><span style="font-size:${sec}px;color:#efbd76">示意 · ${esc(o.label)}</span><span style="flex:1"></span><button style="position:relative;height:${blh + 8}px;font-size:${body}px">关闭</button></div></section>`);
        { const bd = document.getElementById('tutbody'), bb2 = bd.getBoundingClientRect(); let hid = 0;   // whole-unit rule inside the panel body: a chapter row that does not fit is hidden, never half shown
          for (const r of bd.querySelectorAll('.tr')) if (r.getBoundingClientRect().bottom > bb2.bottom + 0.5) { r.style.visibility = 'hidden'; hid++; }
          if (hid) bd.insertAdjacentHTML('afterend', `<div style="position:absolute;right:8px;top:${bb2.top - document.getElementById('tut').getBoundingClientRect().top}px;width:6px;height:${bb2.height}px;background:#14252d;border-radius:3px"><div style="height:${Math.round(bb2.height * (8 - hid) / 8)}px;background:#76939e;border-radius:3px"></div></div>`);
          window.__hiddenRows = hid; }
        const tr = document.getElementById('tut').getBoundingClientRect(), rc = RIGHT[ui];
        const ovR = Math.max(0, Math.min(tr.right, rc[0] + rc[2]) - Math.max(tr.left, rc[0])) * Math.max(0, Math.min(tr.bottom, rc[1] + rc[3]) - Math.max(tr.top, rc[1]));
        const toolbar = [64, 56, MAPW[ui], 52]; const ovT = Math.max(0, Math.min(tr.right, toolbar[0] + toolbar[2]) - Math.max(tr.left, toolbar[0])) * Math.max(0, Math.min(tr.bottom, toolbar[1] + toolbar[3]) - Math.max(tr.top, toolbar[1]));
        const bw = document.getElementById('tutbody').getBoundingClientRect().width;
        return { panel: [tr.left, tr.top, tr.width, tr.height], rightColumn: rc, rightColumnCoveredPx2: Math.round(ovR), rightColumnCoveredPct: +(100 * ovR / (rc[2] * rc[3])).toFixed(1), toolbar, toolbarCoveredPct: +(100 * ovT / (toolbar[2] * toolbar[3])).toFixed(1),
          bodyFont: body, bodyWidth: bw, chapterRowsHiddenWhole: window.__hiddenRows, cjkCharsPerLine: Math.floor(bw / body), modalMask: o.mask, statusBarOverlap: Math.max(0, tr.bottom - 688), topBarOverlap: Math.max(0, 56 - tr.top) };
      }, { o, ui, TUT, RIGHT, MAPW });
      const s = await shot(page, `c/${ok}-A-01-1280-${ui}-day-tutorial.png`); const fp = await fontProof(page);
      out.cases[`c-${ui}-${ok}`] = { base: `scene.html?page=MAIN&ui=${ui}&theme=day&w=1280 (system A-01 hi shell) + schematic tutorial panel`, label: o.label, ...m, ...s, fontProof: fp }; await ctx.close();
    }
  }
}

// ---------------- d/e: help copy line-break measurement ----------------
if (ONLY === 'all' || ONLY === 'de') {
  const spec = JSON.parse(fs.readFileSync(path.join(P, 'd', 'copy-cases.json'), 'utf8'));
  const html = `<!doctype html><meta charset="utf-8"><style>${FONT_CSS} p{margin:0;text-align:left;white-space:normal;word-break:normal;line-break:auto}</style><div id="host"></div><div id="preload" style="position:absolute;left:-999px;top:0">字<span class="w6">字</span></div>`;
  const f = path.join(P, 'd', '_measure.html'); fs.writeFileSync(f, html);
  const { ctx, page } = await newPage(1200, 800); await page.goto(pathToFileURL(f).href); await page.evaluate(async () => { await document.fonts.load('400 18px SHSCN', '字'); await document.fonts.load('600 18px SHSCN', '字'); await document.fonts.ready; if (!document.fonts.check('400 18px SHSCN') || !document.fonts.check('600 18px SHSCN')) throw new Error('SHSCN not loaded'); });
  const results = await page.evaluate(({ spec }) => {
    const UNITS = spec.units, FORBID = spec.lineStartForbidden;
    const cjk = s => {                      // approximation of product R3.cjk (D8 §2 W1): number + unit kept (NBSP / WJ, multi-char unit joined), WJ before × →, ZWSP after × before a digit, WJ after a range dash
      const u = UNITS.slice().sort((a, b) => b.length - a.length).map(x => x.replace(/[/]/g, '\\/')).join('|');
      s = s.replace(new RegExp(`(\\d)( ?)(${u})`, 'g'), (m, d, sp, un) => d + (sp ? ' ' : '⁠') + [...un].join('⁠'));
      s = s.replace(/([^\s])([×→])/g, '$1⁠$2').replace(/×(?=\d)/g, '×​').replace(/([–])/g, '$1⁠');
      return s;
    };
    const host = document.getElementById('host'); const res = [];
    for (const c of spec.cases) for (const [W, F] of spec.widths) for (const [vk, txt] of Object.entries(c.variants)) {
      const p = document.createElement('p'); p.style.width = W + 'px'; p.style.fontSize = F + 'px'; p.style.lineHeight = Math.round(F * 1.5) + 'px'; p.textContent = c.raw ? txt : cjk(txt); host.innerHTML = ''; host.appendChild(p);
      const tn = p.firstChild, rg = document.createRange(), chars = [];
      for (let i = 0; i < tn.length; i++) { const ch = tn.data[i]; if (/[⁠​]/.test(ch)) continue; rg.setStart(tn, i); rg.setEnd(tn, i + 1); const r = rg.getClientRects()[0]; if (!r) continue; chars.push({ ch, top: Math.round(r.top), left: r.left, right: r.right }); }
      const lines = []; for (const k of chars) { const L = lines[lines.length - 1]; if (!L || Math.abs(L.top - k.top) > F * 0.5) lines.push({ top: k.top, chars: [k] }); else L.chars.push(k); }
      const pl = p.getBoundingClientRect().left;
      const info = lines.map((L, i) => { const t = L.chars.map(k => k.ch).join(''); const vis = L.chars.filter(k => k.ch.trim() && k.ch !== ' '); const right = Math.max(...vis.map(k => k.right)); return { i, text: t, tailEm: +((W - (right - pl)) / F).toFixed(2), last: i === lines.length - 1 }; });
      const bad = info.filter(l => !l.last && l.tailEm >= 2).map(l => ({ line: l.i, tailEm: l.tailEm, text: l.text }));
      const starts = info.filter(l => l.i > 0 && FORBID.includes(l.text.trim()[0])).map(l => ({ line: l.i, text: l.text }));
      const lastCjk = (info[info.length - 1].text.match(/[一-鿿]/g) || []).length;
      res.push({ case: c.id, variant: vk, width: W, font: F, lines: info.length, tailsGe2em: bad, lineStartForbidden: starts, lastLine: info[info.length - 1].text, lastLineCjkChars: lastCjk, singleCharWidow: lastCjk === 1 });
    }
    return res;
  }, { spec });
  out.cases['de-measure'] = { method: 'Chromium Range rects per character; width/font pairs from D8 §2 W3; text = variant after an approximation of R3.cjk (inferred, not Godot)', results };
  // illustrative renders: d = H02 paragraph variants at 920/18 and 1041/20; e = H04/H05 paragraph-final widow at 920/18
  for (const [rel, items] of Object.entries(spec.renders)) {
    const blocks = items.map(it => { const c = spec.cases.find(x => x.id === it.case); return { label: it.label, W: it.W, F: it.F, txt: c.variants[it.variant], raw: !!c.raw }; });
    const H = 40 + blocks.length * 150; const { ctx: c2, page: p2 } = await newPage(1120, H);
    await p2.goto(pathToFileURL(f).href); await p2.evaluate(async () => { await document.fonts.load('400 18px SHSCN', '字'); await document.fonts.load('600 18px SHSCN', '字'); await document.fonts.ready; });
    await p2.evaluate(({ blocks, UNITS }) => {
      const u = UNITS.slice().sort((a, b) => b.length - a.length).map(x => x.replace(/[/]/g, '\\/')).join('|');
      const cjk = s => s.replace(new RegExp(`(\\d)( ?)(${u})`, 'g'), (m, d, sp, un) => d + (sp ? ' ' : '⁠') + [...un].join('⁠')).replace(/([^\s])([×→])/g, '$1⁠$2').replace(/×(?=\d)/g, '×​').replace(/([–])/g, '$1⁠');
      const host = document.getElementById('host'); host.style.padding = '12px 20px';
      host.innerHTML = blocks.map(b => `<div style="margin-bottom:14px"><div style="font-size:12px;line-height:18px;color:#efbd76">${b.label}</div><p style="width:${b.W}px;font-size:${b.F}px;line-height:${Math.round(b.F * 1.5)}px;outline:1px dashed #56707a;background:#13222a">${(b.raw ? b.txt : cjk(b.txt)).replace(/&/g, '&amp;').replace(/</g, '&lt;')}</p></div>`).join('') + `<div style="font-size:11px;color:#81979d">Chromium 示意（字体同产品思源 Regular）；断行为 Chromium 近似，最终以产品 Godot 实测为准</div>`;
    }, { blocks, UNITS: spec.units });
    const s = await shot(p2, rel); const fp = await fontProof(p2); out.cases['render-' + rel] = { ...s, fontProof: fp, blocks: blocks.map(b => ({ label: b.label, W: b.W, F: b.F })) }; await c2.close();
  }
  await ctx.close();
}
// e (2nd pass): Chromium does not reproduce the Godot 920/18 widow, so search a width where Chromium does produce a one-character last line
// for the product text, then show the widow-guard effect at that width (schematic of the rule, not the product width).
if (ONLY === 'e') {
  const spec = JSON.parse(fs.readFileSync(path.join(P, 'd', 'copy-cases.json'), 'utf8')); const f = path.join(P, 'd', '_measure.html');
  const { ctx, page } = await newPage(1200, 800); await page.goto(pathToFileURL(f).href); await page.evaluate(async () => { await document.fonts.load('400 18px SHSCN', '字'); await document.fonts.load('600 18px SHSCN', '字'); await document.fonts.ready; if (!document.fonts.check('400 18px SHSCN') || !document.fonts.check('600 18px SHSCN')) throw new Error('SHSCN not loaded'); });
  const found = await page.evaluate(({ spec }) => {
    const u = spec.units.slice().sort((a, b) => b.length - a.length).map(x => x.replace(/[/]/g, '\\/')).join('|');
    const cjk = s => s.replace(new RegExp(`(\\d)( ?)(${u})`, 'g'), (m, d, sp, un) => d + (sp ? ' ' : '⁠') + [...un].join('⁠')).replace(/([^\s])([×→])/g, '$1⁠$2').replace(/×(?=\d)/g, '×​').replace(/([–])/g, '$1⁠');
    const host = document.getElementById('host');
    const lay = (txt, W, F) => { const p = document.createElement('p'); p.style.cssText = `width:${W}px;font-size:${F}px;line-height:${Math.round(F * 1.5)}px`; p.textContent = cjk(txt); host.innerHTML = ''; host.appendChild(p);
      const tn = p.firstChild, rg = document.createRange(), ch = []; for (let i = 0; i < tn.length; i++) { if (/[⁠​]/.test(tn.data[i])) continue; rg.setStart(tn, i); rg.setEnd(tn, i + 1); const r = rg.getClientRects()[0]; if (r) ch.push({ c: tn.data[i], top: Math.round(r.top), right: r.right }); }
      const L = []; for (const k of ch) { const l = L[L.length - 1]; if (!l || Math.abs(l.top - k.top) > F * 0.5) L.push({ top: k.top, cs: [k] }); else l.cs.push(k); }
      const pl = p.getBoundingClientRect().left; const lines = L.map(l => ({ text: l.cs.map(k => k.c).join(''), tailEm: +((W - (Math.max(...l.cs.filter(k => k.c.trim() && k.c !== ' ').map(k => k.right)) - pl)) / F).toFixed(2) }));
      const last = lines[lines.length - 1].text; return { lines: lines.length, last, widow: (last.match(/[一-鿿]/g) || []).length === 1, tailsGe2em: lines.slice(0, -1).filter(l => l.tailEm >= 2).map(l => l.tailEm) }; };
    const res = {};
    for (const id of ['E-H04', 'E-H05']) { const c = spec.cases.find(x => x.id === id);
      for (let W = 860; W <= 1060; W++) { const a = lay(c.variants.product, W, 18); if (a.widow) { res[id] = { W, F: 18, product: a, widowGuard: lay(c.variants.widowGuard, W, 18) }; break; } } }
    return res; }, { spec });
  out.cases['e-search'] = found;
  for (const [id, r] of Object.entries(found)) {
    const c = spec.cases.find(x => x.id === id); const { ctx: c2, page: p2 } = await newPage(1120, 360); await p2.goto(pathToFileURL(f).href); await p2.evaluate(async () => { await document.fonts.load('400 18px SHSCN', '字'); await document.fonts.load('600 18px SHSCN', '字'); await document.fonts.ready; });
    await p2.evaluate(({ c, r, UNITS }) => {
      const u = UNITS.slice().sort((a, b) => b.length - a.length).map(x => x.replace(/[/]/g, '\\/')).join('|');
      const cjk = s => s.replace(new RegExp(`(\\d)( ?)(${u})`, 'g'), (m, d, sp, un) => d + (sp ? ' ' : '⁠') + [...un].join('⁠')).replace(/([^\s])([×→])/g, '$1⁠$2').replace(/×(?=\d)/g, '×​').replace(/([–])/g, '$1⁠');
      const e = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
      const host = document.getElementById('host'); host.style.padding = '12px 20px';
      host.innerHTML = ['product', 'widowGuard'].map(k => `<div style="margin-bottom:14px"><div style="font-size:12px;line-height:18px;color:#efbd76">${c.id} 段 1 · ${k === 'product' ? '现状（段末单字）' : '方案 E2：段末两字连排（只加不可断标记，不改字）'} · 宽 ${r.W} / 18</div><p style="width:${r.W}px;font-size:18px;line-height:27px;outline:1px dashed #56707a;background:#13222a">${e(cjk(c.variants[k]))}</p></div>`).join('') +
        `<div style="font-size:11px;color:#81979d">Chromium 示意：产品报告的单字出现在 Godot 920/18；Chromium 在 920 不复现，此处取 Chromium 中首个复现单字的宽度 ${r.W}px 演示规则效果，不是产品宽度</div>`;
    }, { c, r, UNITS: spec.units });
    const s = await shot(p2, `e/e-${id}-widow-W${r.W}.png`); out.cases['render-e-' + id] = { ...s, fontProof: await fontProof(p2), W: r.W }; await c2.close();
  }
  await ctx.close();
}
const mf = path.join(P, `proposals-run-${ONLY}.json`); fs.writeFileSync(mf, JSON.stringify(out, null, 1));
console.log(JSON.stringify(Object.fromEntries(Object.entries(out.cases).map(([k, v]) => [k, v.png || (v.results ? v.results.length + ' measurements' : '')]))));
await browser.close(); clearTimeout(killer);
