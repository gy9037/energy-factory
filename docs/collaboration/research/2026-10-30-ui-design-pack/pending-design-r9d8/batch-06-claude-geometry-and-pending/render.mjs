// R9d8-b06-20261108-v1 offscreen renderer (headless Chromium only). Derived from batch-05 render.mjs; B05-F02 evidence upgrade.
// Usage: node render.mjs [--all] [--run <label>]   (writes only inside this directory)
import { chromium } from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath, pathToFileURL } from 'node:url'; import crypto from 'node:crypto';

const TOTAL_MS = 240000; // hard overall timeout -> process.exit
const killer = setTimeout(() => { console.error('TOTAL TIMEOUT', TOTAL_MS); process.exit(3); }, TOTAL_MS);
const O = path.dirname(fileURLToPath(import.meta.url));
const sha = p => crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
const argRun = process.argv.indexOf('--run'); const runLabel = argRun > 0 ? process.argv[argRun + 1] : 'run-' + new Date().toISOString().replace(/[:.]/g, '-');
const ALL = process.argv.includes('--all');

const KEY = {
  LAY: ['draft-tools', 'selected-title', 'selected-footprint', 'full-legend', 'draft-map', 'path', 'forecast', 'purchase', 'bottom-actions', 'save-as', 'save', 'apply', 'palette', 'draft-list'],
  DEV: ['page-title', 'subtitle', 'return', 'info-tabs', 'alert', 'alert-repair-line', 'filter', 'device-scroll', 'device-action-dock', 'locate', 'move', 'upgrade', 'repair'],
  PENDING: ['tools', 'main-map', 'land-note', 'aside', 'income', 'path', 'summary', 'operations', 'expand', 'guide', 'skip', 'tutorial'],
};

const cases = ALL
  ? [...['day', 'night'].flatMap(theme => ['G3', 'G4', 'G5', 'G6', 'S3', 'U1', 'U2', 'U3'].map(kind => ({ page: 'LAY', ui: 150, theme, kind }))),
     ...[125, 150].flatMap(ui => ['day', 'night'].map(theme => ({ page: 'DEV', ui, theme }))),
     ...['off', 'on'].map(guide => ({ page: 'PENDING', ui: 100, theme: 'night', guide }))]
  : [{ page: 'LAY', ui: 150, theme: 'night', kind: 'U3' }, { page: 'DEV', ui: 150, theme: 'night' }, { page: 'PENDING', ui: 100, theme: 'night', guide: 'on' }];

// In-page measurement (runs in browser). keyIds: ids for containment.
function measure(keyIds) {
  const R = r => [r.x, r.y, r.width, r.height].map(v => Math.round(v * 1000) / 1000);
  const VW = 1280, VH = 720, EPS = 0.01;
  const cv = document.createElement('canvas'), ctx = cv.getContext('2d');
  // clip ancestors: any ancestor with overflow != visible (inside #canvas) contributes its padding-box (client area)
  const clipAncestors = el => { const out = []; for (let a = el.parentElement; a && a.id !== 'canvas'; a = a.parentElement) { const s = getComputedStyle(a); if (s.overflowX !== 'visible' || s.overflowY !== 'visible') { const r = a.getBoundingClientRect(); out.push({ id: a.id || a.className, rect: [r.left + a.clientLeft, r.top + a.clientTop, a.clientWidth, a.clientHeight], scrollTop: a.scrollTop }); } } return out; };
  const over = (inner, outer) => ({ left: Math.max(0, outer[0] - inner[0]), top: Math.max(0, outer[1] - inner[1]), right: Math.max(0, inner[0] + inner[2] - (outer[0] + outer[2])), bottom: Math.max(0, inner[1] + inner[3] - (outer[1] + outer[3])) });
  const maxOver = o => Math.max(o.left, o.top, o.right, o.bottom);
  // 1. key containment
  const containment = keyIds.map(id => {
    const el = document.getElementById(id); if (!el) return { id, present: false, contained: false };
    const r = R(el.getBoundingClientRect()); const vp = over(r, [0, 0, VW, VH]);
    const clips = clipAncestors(el).map(c => ({ ...c, overflow: over(r, c.rect) }));
    const ok = maxOver(vp) <= EPS && clips.every(c => maxOver(c.overflow) <= EPS) && r[2] > 0 && r[3] > 0;
    const pb = el.parentElement && el.parentElement.closest('.box'); let parentOverflow = null, inParent = true;
    if (pb && pb.id !== id) { const q = pb.getBoundingClientRect(); parentOverflow = { parent: pb.id, ...over(r, [q.x, q.y, q.width, q.height]) }; inParent = maxOver(parentOverflow) <= EPS; }
    return { id, present: true, rect: r, viewportOverflow: vp, clipAncestors: clips, parentBoxOverflow: parentOverflow, inParentBox: inParent, contained: ok && inParent };
  });
  // 2. per-actual-line ink
  const blockParent = el => { for (let a = el.parentElement; a; a = a.parentElement) { const d = getComputedStyle(a).display; if (!d.startsWith('inline') || d === 'inline-block' || d === 'inline-flex') return a; } return null; };
  const inks = []; const obstacles = [];
  const all = [...document.querySelectorAll('[data-ink]')];
  all.forEach((e, idx) => {
    const s = getComputedStyle(e); const tn = [...e.childNodes].find(n => n.nodeType === 3); if (!tn) return;
    ctx.font = `${s.fontStyle} ${s.fontWeight} ${s.fontSize} ${s.fontFamily}`;
    const fs = parseFloat(s.fontSize); const lhRaw = s.lineHeight; const txt = tn.data;
    // group characters into actual line boxes via Range.getClientRects per char
    const lines = []; const rg = document.createRange();
    for (let i = 0; i < txt.length; i++) {
      rg.setStart(tn, i); rg.setEnd(tn, i + 1); const rs = [...rg.getClientRects()].filter(q => q.width > 0 || q.height > 0); if (!rs.length) continue; const q = rs[0];
      let L = lines.find(l => Math.abs(l.top - q.top) < 1);
      if (!L) { L = { top: q.top, bottom: q.bottom, left: q.left, right: q.right, start: i, end: i + 1 }; lines.push(L); }
      else { L.left = Math.min(L.left, q.left); L.right = Math.max(L.right, q.right); L.bottom = Math.max(L.bottom, q.bottom); L.end = i + 1; }
    }
    rg.selectNodeContents(tn); const rangeLineRects = [...rg.getClientRects()].map(R);
    const par = blockParent(e); let pBox = null;
    if (par) { const pr = par.getBoundingClientRect(); pBox = [pr.left + par.clientLeft, pr.top + par.clientTop, par.clientWidth || pr.width, par.clientHeight || pr.height]; }
    const clips = clipAncestors(e);
    const lineOut = lines.map((L, li) => {
      const t = txt.slice(L.start, L.end); const m = ctx.measureText(t);
      const fa = m.fontBoundingBoxAscent, fd = m.fontBoundingBoxDescent;
      const contentH = L.bottom - L.top; const lh = lhRaw === 'normal' ? contentH : parseFloat(lhRaw);
      const baseline = L.top + fa; // content area top + font ascent
      const inkBox = [L.left - m.actualBoundingBoxLeft, baseline - m.actualBoundingBoxAscent, m.actualBoundingBoxLeft + m.actualBoundingBoxRight, m.actualBoundingBoxAscent + m.actualBoundingBoxDescent];
      const lineBox = [L.left, L.top + (contentH - lh) / 2, L.right - L.left, lh];
      const advanceBox = [L.left, lineBox[1], m.width, lh];
      const vp = over(inkBox, [0, 0, VW, VH]);
      const inkVsLine = { top: Math.max(0, lineBox[1] - inkBox[1]), bottom: Math.max(0, inkBox[1] + inkBox[3] - lineBox[1] - lineBox[3]) };
      const inkVsAdvance = { left: Math.max(0, advanceBox[0] - inkBox[0]), right: Math.max(0, inkBox[0] + inkBox[2] - advanceBox[0] - advanceBox[2]) };
      const inkVsParent = pBox ? over(inkBox, pBox) : null;
      const inkVsClip = clips.map(c => ({ id: c.id, overflow: over(inkBox, c.rect) }));
      return { line: li, text: t, lineBox: lineBox.map(v => +v.toFixed(3)), inkBox: inkBox.map(v => +v.toFixed(3)), advance: +m.width.toFixed(3), rangeWidth: +(L.right - L.left).toFixed(3), inkVsLine, inkVsAdvance, inkVsParent, inkVsClip, viewportOverflow: vp,
        inkInLine: inkVsLine.top <= EPS && inkVsLine.bottom <= EPS,
        inkInParent: !inkVsParent || maxOver(inkVsParent) <= EPS,
        inkVisible: maxOver(vp) <= EPS && inkVsClip.every(c => maxOver(c.overflow) <= EPS) };
    });
    const rec = { idx, text: txt, target: e.dataset.target || null, arrow: !!e.dataset.arrow, rect: R(e.getBoundingClientRect()), fontFamily: s.fontFamily, fontSize: fs, fontWeight: s.fontWeight, fontSynthesis: s.fontSynthesis, lineHeight: lhRaw, whiteSpace: s.whiteSpace, color: s.color,
      lineCount: lines.length, rangeLineRects, parent: par ? (par.id || par.className || par.tagName) : null, parentInnerBox: pBox, lines: lineOut };
    inks.push(rec);
  });
  for (const img of document.querySelectorAll('img.icon')) { const r = img.getBoundingClientRect(); obstacles.push({ kind: 'icon', rect: [r.x, r.y, r.width, r.height], el: img }); }
  // 3. neighbour ink overlap (text ink vs text ink, text ink vs icon) excluding ancestor/descendant
  const inter = (a, b) => { const w = Math.min(a[0] + a[2], b[0] + b[2]) - Math.max(a[0], b[0]), h = Math.min(a[1] + a[3], b[1] + b[3]) - Math.max(a[1], b[1]); return w > 0.5 && h > 0.5 ? [w, h] : null; };
  const overlaps = [];
  const visibleLines = []; inks.forEach(r => r.lines.forEach(l => { if (l.inkVisible) visibleLines.push({ r, l }); }));
  for (let i = 0; i < visibleLines.length; i++) for (let j = i + 1; j < visibleLines.length; j++) { const A = visibleLines[i], Bv = visibleLines[j]; if (A.r === Bv.r) continue; const x = inter(A.l.inkBox, Bv.l.inkBox); if (x) overlaps.push({ a: A.r.text, b: Bv.r.text, overlap: x }); }
  for (const v of visibleLines) for (const o of obstacles) { const x = inter(v.l.inkBox, o.rect); if (x) overlaps.push({ a: v.r.text, b: 'icon', iconRect: o.rect, overlap: x }); }
  // 4. arrow ink vs route nodes
  const nodes = [...document.querySelectorAll('.node')].map(n => { const r = n.getBoundingClientRect(); return [r.x, r.y, r.width, r.height]; });
  const vArrows = [...document.querySelectorAll('svg.varrow')].map(v => { const q = v.getBoundingClientRect(); const rr = [q.x, q.y, q.width, q.height]; return { dir: v.dataset.varrow, rect: rr, nodeOverlaps: nodes.map(n => inter(rr, n)).filter(Boolean) }; });
  const arrowVsNodes = inks.filter(r => r.arrow).map(r => ({ text: r.text, inkBox: r.lines[0]?.inkBox, advance: r.lines[0]?.advance, slot: r.rect, nodeOverlaps: nodes.map(n => inter(r.lines[0].inkBox, n)).filter(Boolean) }));
  // 5. targets: computed style summary
  const targets = inks.filter(r => r.target).map(r => ({ target: r.target, text: r.text, fontSize: r.fontSize, lineHeight: r.lineHeight, fontWeight: r.fontWeight, fontFamily: r.fontFamily, lines: r.lines.map(l => ({ lineBox: l.lineBox, inkBox: l.inkBox, advance: l.advance, inkInLine: l.inkInLine, inkInParent: l.inkInParent, inkVisible: l.inkVisible })) }));
  const scrolls = [...document.querySelectorAll('.scroll,.buildscroll,.list64')].map(e => ({ id: e.id || e.className, rect: R(e.getBoundingClientRect()), clientHeight: e.clientHeight, scrollHeight: e.scrollHeight, clientWidth: e.clientWidth, scrollWidth: e.scrollWidth, scrollTop: e.scrollTop }));
  const failures = {
    keyNotContained: containment.filter(c => !c.contained).map(c => c.id),
    inkOutsideLineBox: inks.flatMap(r => r.lines.filter(l => l.inkVisible && !l.inkInLine).map(l => ({ text: l.text, inkVsLine: l.inkVsLine }))),
    inkOutsideParent: inks.flatMap(r => r.lines.filter(l => l.inkVisible && !l.inkInParent).map(l => ({ text: l.text, parent: r.parent, inkVsParent: l.inkVsParent }))),
    inkPastAdvance: inks.flatMap(r => r.lines.filter(l => l.inkVisible && (l.inkVsAdvance.left > 0.5 || l.inkVsAdvance.right > 0.5)).map(l => ({ text: l.text, inkVsAdvance: l.inkVsAdvance }))),
    inkClippedOrOffscreen: inks.flatMap(r => r.lines.filter(l => !l.inkVisible).map(l => ({ text: l.text, inkBox: l.inkBox }))).length,
    neighbourInkOverlaps: overlaps.length,
    multiLineElements: inks.filter(r => r.lineCount > 1).map(r => ({ text: r.text, lines: r.lines.map(l => l.text) })),
  };
  return { vectorArrows: vArrows, geometry: window.GEOMETRY, rects: Object.fromEntries([...document.querySelectorAll('[data-rect]')].map(e => [e.id, R(e.getBoundingClientRect())])), containment, targets, arrowVsNodes, overlaps, failures, ink: inks, scrolls,
    images: document.images.length, missingImages: [...document.images].filter(i => !i.complete || !i.naturalWidth).map(i => i.src), deviceScale: devicePixelRatio, fontsReady: document.fonts.status,
    fontFaces: [...document.fonts].map(f => ({ family: f.family, weight: f.weight, status: f.status })) };
}

// pixel sampler run in a blank page: decode PNG (base64) to canvas and read pixels
async function samplePixels(page, pngPath, points) {
  const b64 = fs.readFileSync(pngPath).toString('base64');
  return page.evaluate(async ({ b64, points }) => { const img = new Image(); img.src = 'data:image/png;base64,' + b64; await img.decode(); const c = document.createElement('canvas'); c.width = img.width; c.height = img.height; const g = c.getContext('2d'); g.drawImage(img, 0, 0); return points.map(([x, y]) => { const d = g.getImageData(x, y, 1, 1).data; return { x, y, rgb: [d[0], d[1], d[2]] }; }); }, { b64, points });
}
const hex = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
function expectedIncome(x, y, w, h) { const p0 = [0, .32 * h], v = [w, .36 * h]; let t = ((x + .5 - p0[0]) * v[0] + (y + .5 - p0[1]) * v[1]) / (v[0] ** 2 + v[1] ** 2); t = Math.min(1, Math.max(0, t)); const a = hex('#223C38'), b = hex('#172B30'); return { t: +t.toFixed(4), rgb: a.map((c, i) => Math.round(c + (b[i] - c) * t)) }; }

const browser = await chromium.launch({ headless: true });
const bver = browser.version();
const ctxB = await browser.newContext({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
const page = await ctxB.newPage(); page.setDefaultTimeout(30000); page.setDefaultNavigationTimeout(30000);
const errors = []; page.on('pageerror', e => errors.push(String(e))); page.on('console', m => { if (m.type() === 'error') errors.push('console:' + m.text()); });
const util = await ctxB.newPage(); util.setDefaultTimeout(30000);
if (process.argv.includes('--selftest')) { // negative controls: each detector must fire
  const css = fs.readFileSync(path.join(O, 'scene.css'), 'utf8');
  await page.setContent(`<style>${css}</style><main id="canvas"><section id="k-off" class="box" style="left:1250px;top:10px;width:60px;height:20px"></section>
   <div class="box scroll" id="sc" style="left:10px;top:100px;width:200px;height:50px"><div id="k-clip" style="position:relative;top:40px;height:30px">x</div></div>
   <button id="b-narrow" style="left:10px;top:200px;width:40px;height:30px;overflow:visible;justify-content:flex-start;padding:0"><span data-ink style="font-size:18px;line-height:28px">逐座升级不可用</span></button>
   <div class="box" style="left:10px;top:260px;width:300px;height:40px"><span data-ink style="font-size:20px;line-height:8px">行框过小</span></div>
   <div class="box" style="left:10px;top:320px;width:300px;height:40px"><span data-ink style="font-size:20px;line-height:28px">重叠甲</span><span data-ink style="font-size:20px;line-height:28px;margin-left:-30px">重叠乙</span></div>
   <div class="box" style="left:400px;top:320px;width:60px;height:200px"><span data-ink style="font-size:18px;line-height:24px">多行文字测量逐行盒子示例</span></div>
   <div class="box" style="left:500px;top:320px;width:200px;height:40px"><span data-ink style="font-size:30px;line-height:40px;font-style:italic">fff</span></div></main>`);
  await page.evaluate(() => document.fonts.ready);
  const r = await page.evaluate(measure, ['k-off', 'k-clip']);
  const f = r.failures; const res = { keyNotContained: f.keyNotContained, inkOutsideLineBox: f.inkOutsideLineBox.map(x => x.text), inkOutsideParent: f.inkOutsideParent.map(x => x.text), inkPastAdvance: f.inkPastAdvance.map(x => x.text), neighbourInkOverlaps: r.overlaps.map(o => o.a + '|' + o.b), multiLine: f.multiLineElements };
  const pass = res.keyNotContained.length === 2 && res.inkOutsideLineBox.includes('行框过小') && res.inkOutsideParent.includes('逐座升级不可用') && res.neighbourInkOverlaps.length > 0 && res.multiLine.length > 0;
  console.log(JSON.stringify({ selftest: pass ? 'PASS' : 'FAIL', res }, null, 1));
  fs.writeFileSync(path.join(O, 'selftest-negative-controls.json'), JSON.stringify({ at: new Date().toISOString(), browser: bver, pass, res }, null, 1));
  await browser.close(); clearTimeout(killer); process.exit(pass ? 0 : 4);
}
const srcHashes = Object.fromEntries(['scene.html', 'scene.js', 'scene.css', 'inputs.json', 'prepare.py', 'render.mjs'].map(x => [x, sha(path.join(O, x))]));
const all = [];
for (const c of cases) {
  const id = `${c.page === 'PENDING' ? 'A-INCOME-PENDING' : c.page === 'LAY' ? 'LAY-01' : 'DEV-ALERT'}-1280-` + c.ui + '-' + c.theme + (c.kind ? '-' + c.kind : '') + (c.guide ? '-guide-' + c.guide : '');
  const t0 = Date.now(); errors.length = 0;
  await page.goto(pathToFileURL(path.join(O, 'scene.html')).href + '?' + new URLSearchParams(c));
  await page.waitForFunction(() => document.documentElement.dataset.ready === '1');
  await page.evaluate(async () => { await document.fonts.ready; await Promise.all([...document.images].map(i => i.decode().catch(() => {}))); });
  const keyIds = KEY[c.page].filter(k => !(c.page === 'PENDING' && c.guide !== 'on' && ['guide', 'skip', 'tutorial'].includes(k)));
  const metrics = await page.evaluate(measure, keyIds);
  // platform font identity for ALL data-ink nodes (targets flagged)
  const cdp = await ctxB.newCDPSession(page); await cdp.send('DOM.enable'); await cdp.send('CSS.enable');
  const { root } = await cdp.send('DOM.getDocument', { depth: -1 });
  const { nodeIds } = await cdp.send('DOM.querySelectorAll', { nodeId: root.nodeId, selector: '[data-ink]' });
  const fontIdentity = []; const faceTally = {};
  for (let i = 0; i < nodeIds.length; i++) { const { fonts } = await cdp.send('CSS.getPlatformFontsForNode', { nodeId: nodeIds[i] }); const rec = metrics.ink.find(r => r.idx === i); fontIdentity.push({ idx: i, text: rec?.text, target: rec?.target || null, fonts }); for (const f of fonts) faceTally[f.postScriptName || f.familyName] = (faceTally[f.postScriptName || f.familyName] || 0) + f.glyphCount; }
  await cdp.detach();
  metrics.platformFonts = { nodes: nodeIds.length, faceGlyphTally: faceTally, targets: fontIdentity.filter(f => f.target), all: fontIdentity };
  metrics.nonPingFangRegularGlyphs = fontIdentity.flatMap(f => f.fonts.filter(x => x.postScriptName !== 'PingFangSC-Regular').map(x => ({ text: f.text, ...x })));
  const dir = path.join(O, 'runs', runLabel, 'pages', id); fs.mkdirSync(dir, { recursive: true });
  const png = path.join(dir, 'mockup.png'); await page.screenshot({ path: png });
  const extraPngs = [];
  if (c.page === 'DEV') { // scroll evidence: full content reachability (separate PNGs, not first screen)
    const sc = await page.evaluate(() => { const e = document.getElementById('device-scroll'); return { max: e.scrollHeight - e.clientHeight, ch: e.clientHeight }; });
    const step = Math.max(40, sc.ch - 64); const stops = [0]; for (let y = step; y < sc.max; y += step) stops.push(y); if (stops.at(-1) !== sc.max && sc.max > 0) stops.push(sc.max); // overlapping frames (64px), frame 0 = first screen
    for (const [k, y] of stops.entries()) { await page.evaluate(y => { document.getElementById('device-scroll').scrollTop = y; }, y); const p = path.join(dir, `scroll-${k}-top${y}.png`); if (k > 0) await page.screenshot({ path: p }); else fs.copyFileSync(png, p); const vis = await page.evaluate(() => { const e = document.getElementById('device-scroll'), r = e.getBoundingClientRect(); return [...e.querySelectorAll('[data-ink]')].map((s, i) => [s, i]).filter(([s]) => { const q = s.getBoundingClientRect(); return q.top >= r.top - .01 && q.bottom <= r.top + e.clientHeight + .01; }).map(([s, i]) => i + ':' + s.textContent); }); extraPngs.push({ png: path.relative(O, p), scrollTop: y, sha256: sha(p), fullyVisibleTexts: vis }); }
    await page.evaluate(() => { document.getElementById('device-scroll').scrollTop = 0; });
    const allTexts = await page.evaluate(() => [...document.getElementById('device-scroll').querySelectorAll('[data-ink]')].map((s, i) => i + ':' + s.textContent));
    const seen = new Set(extraPngs.flatMap(f => f.fullyVisibleTexts));
    metrics.scrollEvidence = { scrollMax: sc.max, clientHeight: sc.ch, step, frames: extraPngs, totalTextsInScroll: allTexts.length, neverFullyVisibleInAnyFrame: allTexts.filter(t => !seen.has(t)) };
  }
  if (c.page === 'PENDING') { // income gradient pixel check (empty strip y=134+84..86 and y=134+2..3 inside border)
    const pts = [[967, 145], [975, 136], [1040, 136], [1115, 136], [1190, 136], [1255, 136], [975, 219], [1040, 219], [1115, 219], [1190, 219], [1255, 219], [1264, 210]];
    const got = await samplePixels(util, png, pts);
    metrics.incomeGradientPixelCheck = got.map(g => { const e = expectedIncome(g.x - 964, g.y - 134, 303, 88); return { ...g, expected: e.rgb, t: e.t, maxAbsDiff: Math.max(...g.rgb.map((v, i) => Math.abs(v - e.rgb[i]))) }; });
  }
  metrics.id = id; metrics.condition = c; metrics.renderedAt = new Date().toISOString(); metrics.browser = bver; metrics.sourceHashes = srcHashes; metrics.errors = errors.slice(); metrics.elapsedMs = Date.now() - t0; metrics.pngSHA256 = sha(png);
  fs.writeFileSync(path.join(dir, 'measurements.json'), JSON.stringify(metrics, null, 1));
  const f = metrics.failures;
  const latest = path.join(O, 'pages', id); fs.rmSync(latest, { recursive: true, force: true }); fs.cpSync(dir, latest, { recursive: true });
  const entry = { id, condition: c, png: `pages/${id}/mockup.png`, runPng: path.relative(O, png), sha256: metrics.pngSHA256, measurements: `pages/${id}/measurements.json`, measurementsSHA256: sha(path.join(dir, 'measurements.json')), extraPngs, missingImages: metrics.missingImages.length, errors: metrics.errors.length,
    summary: { keyNotContained: f.keyNotContained, inkOutsideLineBox: f.inkOutsideLineBox.length, inkOutsideParent: f.inkOutsideParent.length, inkPastAdvance: f.inkPastAdvance.length, inkClippedOrOffscreen: f.inkClippedOrOffscreen, neighbourInkOverlaps: f.neighbourInkOverlaps, nonPingFangRegularGlyphRuns: metrics.nonPingFangRegularGlyphs.length, faceGlyphTally: metrics.platformFonts.faceGlyphTally } };
  all.push(entry); console.log(JSON.stringify(entry));
}
await browser.close();
const manifest = { version: 'R9d8-b06-20261108-v1', status: 'review-candidate', run: runLabel, mode: ALL ? 'all-22' : 'default-3', engineRun: false, visibleGUI: false, renderer: 'Playwright headless Chromium (chromium.launch({headless:true}))', browserVersion: bver, deviceScaleFactor: 1, viewport: [1280, 720],
  font: JSON.parse(fs.readFileSync(path.join(O, 'inputs.json'))).font, inputHashes: srcHashes, generatedAt: new Date().toISOString(), entries: all };
fs.mkdirSync(path.join(O, 'runs'), { recursive: true });
fs.writeFileSync(path.join(O, 'runs', runLabel + '.json'), JSON.stringify(manifest, null, 1));
fs.writeFileSync(path.join(O, ALL ? 'render-manifest.json' : 'render-manifest-default3.json'), JSON.stringify(manifest, null, 1));
clearTimeout(killer); process.exit(0);
