// R9d8-b11-20261109-v1 offscreen renderer (headless Chromium only). Derived from batch-10 render.mjs (itself from batch-09/08/07/06).
// b11: V10 R03 - selftest gains a 600 -> Medium fixture plus two failing negative controls (600 node forced onto the Regular file must be reported
//      by fontFaceMismatch; a face whose file is missing must fail the shared loaded check facesLoaded()). --pending (2 PENDING pages + 1 unchanged
//      control page) and --exp (EXP-04 candidate, R9d4 §5 six combinations, day) modes.
// b10: font = Source Han Sans CN (O/fonts). Font gate fontFaceMismatchGlyphRuns: every glyph run of a 400 text node must come from SourceHanSansCN-Regular and of a
//      600 text node from SourceHanSansCN-Medium (CDP CSS.getPlatformFontsForNode); document.fonts must report both SHSCN faces 'loaded'. Selftest page is opened
//      from selftest.html (file: base URL so the relative @font-face URLs resolve); its fallback control uses U+2717 (absent from the font, FL report §6).
// b09: R01 inkOutsideParent also checks every enclosing container while the reference is an unbounded flex/grid item (fixed child wider than its container);
//      rule variants (b09|b08|b07|noskip) evaluated side by side in --selftest (sensitivity matrix); --fixture mode (long name + large amount LAY card);
//      cardInsets evidence (outer-edge left/right insets of card children, route node rows).
// b08: R02 blockParent skips a borderless flex/grid item only when it is content-sized; R03 console file: URL notice classified as known noise (not gating);
//      R05 occlusion sample clipped to the visible ink part, DEV frame reachability uses every text node's line rects; --route mode (A-01 path card UI125/150).
// b07: all text nodes measured (not only [data-ink]); partially clipped lines are gating failures; occlusion check;
//      scrollbars painted (headless default --hide-scrollbars removed); DEV comparison cases; extended negative controls.
// Usage: node render.mjs [--all] [--compare] [--route] [--fixture] [--selftest] [--run <label>]   (writes only inside this directory)
import { chromium } from '/Users/guoyong/AI开发项目/应用/浏览器自动化/node_modules/playwright/index.mjs';
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath, pathToFileURL } from 'node:url'; import crypto from 'node:crypto';

const VERSION = 'R9d8-b12-20261110-v1';
const TOTAL_MS = 300000; // hard overall timeout -> process.exit
const killer = setTimeout(() => { console.error('TOTAL TIMEOUT', TOTAL_MS); process.exit(3); }, TOTAL_MS);
const O = path.dirname(fileURLToPath(import.meta.url));
const sha = p => crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
const argRun = process.argv.indexOf('--run'); const runLabel = argRun > 0 ? process.argv[argRun + 1] : 'run-' + new Date().toISOString().replace(/[:.]/g, '-');
const ALL = process.argv.includes('--all'), COMPARE = process.argv.includes('--compare'), ROUTE = process.argv.includes('--route'), FIXTURE = process.argv.includes('--fixture');
const PENDING = process.argv.includes('--pending'), EXP = process.argv.includes('--exp');
// b11: shared 'both faces loaded' rule (page gating and the selftest negative control use the same function)
const facesLoaded = (faces, family) => ['400', '600'].every(w => faces.some(f => f.family === family && f.weight === w && f.status === 'loaded'));

const KEY = {
  LAY_FIXTURE: ['draft-tools', 'selected-title', 'selected-footprint', 'full-legend', 'draft-map', 'path', 'forecast', 'purchase', 'bottom-actions', 'save-as', 'save', 'apply', 'palette', 'draft-list', 'fixture-card'],
  LAY: ['draft-tools', 'selected-title', 'selected-footprint', 'full-legend', 'draft-map', 'path', 'forecast', 'purchase', 'bottom-actions', 'save-as', 'save', 'apply', 'palette', 'draft-list'],
  DEV: ['page-title', 'subtitle', 'return', 'info-tabs', 'alert', 'alert-repair-line', 'device-scroll', 'device-action-dock', 'locate', 'move', 'upgrade', 'upgrade-reason', 'repair'],
  MAIN: ['tools', 'minus', 'fit', 'plus', 'layout', 'main-map', 'aside', 'income', 'path', 'summary', 'operations', 'expand'],
  PENDING: ['tools', 'main-map', 'land-note', 'aside', 'income', 'path', 'summary', 'aside-action-divider', 'operations', 'expand', 'guide', 'skip', 'tutorial'],
  EXP: ['exp-modal', 'exp-head', 'exp-title', 'exp-esc', 'exp-preview', 'exp-caption', 'exp-status', 'exp-cost', 'exp-balance', 'exp-reason-1', 'exp-reason-2', 'exp-table', 'exp-note', 'exp-foot', 'exp-back', 'exp-buy'],
};

const base22 = [...['day', 'night'].flatMap(theme => ['G3', 'G4', 'G5', 'G6', 'S3', 'U1', 'U2', 'U3'].map(kind => ({ page: 'LAY', ui: 150, theme, kind }))),
  ...[125, 150].flatMap(ui => ['day', 'night'].map(theme => ({ page: 'DEV', ui, theme }))),
  ...['off', 'on'].map(guide => ({ page: 'PENDING', ui: 100, theme: 'night', guide }))];
// B1 comparison: filter-in-scroll variant at 1280/1920 x 125/150 night (4) + current scheme at 1920 x 125/150 night (2) as side-by-side baseline.
const compare6 = [...[1280, 1920].flatMap(w => [125, 150].map(ui => ({ page: 'DEV', ui, theme: 'night', w, variant: 'filterscroll' }))),
  ...[125, 150].map(ui => ({ page: 'DEV', ui, theme: 'night', w: 1920 }))];
const default3 = [{ page: 'LAY', ui: 150, theme: 'night', kind: 'U3' }, { page: 'DEV', ui: 150, theme: 'night' }, { page: 'PENDING', ui: 100, theme: 'night', guide: 'on' }];
// b08 item 7: main-interface path card at 1280 x UI125/150 x day/night
const route4 = [125, 150].flatMap(ui => ['day', 'night'].map(theme => ({ page: 'MAIN', ui, theme })));
// b09 item 3: long-name + large-amount fixture card in the LAY palette (UI150, both themes)
const fixture2 = ['night', 'day'].map(theme => ({ page: 'LAY', ui: 150, theme, kind: 'U3', fixture: 'long' }));
// b11 item 1: only pending() changed -> the two PENDING pages; A-01-ROUTE-1280-125-day re-rendered as an unchanged control (expected byte-identical to b10)
const pending3 = [...['off', 'on'].map(guide => ({ page: 'PENDING', ui: 100, theme: 'night', guide })), { page: 'MAIN', ui: 125, theme: 'day' }];
// b11 item 2: EXP-04 candidate, R9d4.md §5 six combinations (1280/1920 x 100/125/150), day
const exp6 = [1280, 1920].flatMap(w => [100, 125, 150].map(ui => ({ page: 'EXP', ui, theme: 'day', w, ...(w === 1280 && ui === 100 ? { guide: 'on' } : {}) })));  // 1280@100 background = A-INCOME-PENDING with guide on (product EXP-04 call site)
const cases = [...(ALL ? base22 : []), ...(COMPARE ? compare6 : []), ...(ROUTE ? route4 : []), ...(FIXTURE ? fixture2 : []), ...(PENDING ? pending3 : []), ...(EXP ? exp6 : []), ...(!ALL && !COMPARE && !ROUTE && !FIXTURE && !PENDING && !EXP ? default3 : [])];
const caseId = c => (c.page === 'EXP' ? 'EXP-04' : c.page === 'MAIN' ? 'A-01-ROUTE' : c.page === 'PENDING' ? 'A-INCOME-PENDING' : c.page === 'LAY' ? 'LAY-01' : c.variant === 'filterscroll' ? 'DEV-ALERT-FILTERSCROLL' : 'DEV-ALERT') + '-' + (c.w || 1280) + '-' + c.ui + '-' + c.theme + (c.kind ? '-' + c.kind : '') + (c.guide && c.page !== 'EXP' ? '-guide-' + c.guide : '') + (c.fixture ? '-fixture-' + c.fixture : '');

// In-page measurement (runs in browser). keyIds: ids for containment.
function measure(opts) {
  const keyIds = opts.keyIds, RULE = opts.rule || 'b09';
  const R = r => [r.x, r.y, r.width, r.height].map(v => Math.round(v * 1000) / 1000);
  const VW = innerWidth, VH = innerHeight, EPS = 0.01;
  const cv = document.createElement('canvas'), ctx = cv.getContext('2d');
  const root = document.getElementById('canvas') || document.body;
  // clip ancestors: any ancestor with overflow != visible contributes its padding-box client area (scrollbar excluded)
  const clipAncestors = el => { const out = []; for (let a = el.parentElement; a && a !== root && a !== document.body; a = a.parentElement) { const s = getComputedStyle(a); if (s.overflowX !== 'visible' || s.overflowY !== 'visible') { const r = a.getBoundingClientRect(); out.push({ id: a.id || a.className, rect: [r.left + a.clientLeft, r.top + a.clientTop, a.clientWidth, a.clientHeight], scrollTop: a.scrollTop, scrollable: a.scrollHeight > a.clientHeight + 0.5 || a.scrollWidth > a.clientWidth + 0.5 }); } } return out; };
  const over = (inner, outer) => ({ left: Math.max(0, outer[0] - inner[0]), top: Math.max(0, outer[1] - inner[1]), right: Math.max(0, inner[0] + inner[2] - (outer[0] + outer[2])), bottom: Math.max(0, inner[1] + inner[3] - (outer[1] + outer[3])) });
  const maxOver = o => Math.max(o.left, o.top, o.right, o.bottom);
  const isect = (a, b) => { const x0 = Math.max(a[0], b[0]), y0 = Math.max(a[1], b[1]), x1 = Math.min(a[0] + a[2], b[0] + b[2]), y1 = Math.min(a[1] + a[3], b[1] + b[3]); return [x0, y0, Math.max(0, x1 - x0), Math.max(0, y1 - y0)]; };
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
  // 2. per-actual-line ink for EVERY non-empty text node under the root (data-ink or not)
  // reference container for a text node: walk up from its element, skipping inline boxes and content-sized flex/grid items without a visual boundary
  // (B6 bug class: a flex item span is blockified and grows with its text, so comparing ink against it can never fail).
  const isVisual = a => { const s = getComputedStyle(a); return ['BUTTON', 'INPUT'].includes(a.tagName) || ['Top', 'Right', 'Bottom', 'Left'].some(k => parseFloat(s['border' + k + 'Width']) > 0) || (s.backgroundColor !== 'rgba(0, 0, 0, 0)' && s.backgroundColor !== 'transparent') || s.backgroundImage !== 'none'; };
  // b08 R02: a borderless flex/grid item is skipped ONLY when it is content-sized (its content-box width equals the extent of its own contents within 1px).
  // A fixed-width / stretched / shrunk item is kept as the reference, so text overflowing it is reported (negative control fixedFlexItem_overflow).
  const contentSized = a => { const rg = document.createRange(); rg.selectNodeContents(a); const ext = rg.getBoundingClientRect().width; const s = getComputedStyle(a); const cw = a.getBoundingClientRect().width - ['paddingLeft', 'paddingRight', 'borderLeftWidth', 'borderRightWidth'].reduce((t, k) => t + (parseFloat(s[k]) || 0), 0); return Math.abs(ext - cw) <= 1; };
  const isFlexItem = a => /flex|grid/.test(a.parentElement ? getComputedStyle(a.parentElement).display : '');
  const isInline = a => { const d = getComputedStyle(a).display; return d === 'inline' || d === 'contents'; };
  const blockParent = el => { for (let a = el; a && a !== document.body; a = a.parentElement) { if (isInline(a)) continue; if (isFlexItem(a) && !isVisual(a) && contentSized(a)) continue; return a; } return null; }; // b08 rule
  const blockParentB07 = el => { for (let a = el; a && a !== document.body; a = a.parentElement) { if (isInline(a)) continue; if (isFlexItem(a) && !isVisual(a)) continue; return a; } return null; }; // b07 rule (sensitivity only)
  const blockParentNoSkip = el => { for (let a = el; a && a !== document.body; a = a.parentElement) { if (isInline(a)) continue; return a; } return null; }; // naive rule (sensitivity only)
  // b09 R01: reference chain = the b08 reference, plus each enclosing container (b08 rule applied from its parent) while the current reference is an
  // unbounded flex/grid item (no border/background). Ink must stay inside EVERY member. This is a superset of both the b08 reference and the b07 reference
  // (the chain ends at the first ancestor that is not an unbounded flex/grid item, which is exactly where b07 stopped), so no earlier check is relaxed.
  const refChain = el => { if (RULE === 'b07') return [blockParentB07(el)].filter(Boolean); if (RULE === 'noskip') return [blockParentNoSkip(el)].filter(Boolean);
    const first = blockParent(el); if (!first) return []; if (RULE === 'b08') return [first];
    const out = [first]; let a = first; for (let g = 0; g < 8 && a && a.parentElement && a.parentElement !== document.body && isFlexItem(a) && !isVisual(a); g++) { a = blockParent(a.parentElement); if (a) out.push(a); } return out; };
  const innerBox = par => { const pr = par.getBoundingClientRect(); return [pr.left + par.clientLeft, pr.top + par.clientTop, par.clientWidth || pr.width, par.clientHeight || pr.height]; };
  const inks = []; const obstacles = [];
  const tw = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, { acceptNode: n => n.data.trim() && !['SCRIPT', 'STYLE'].includes(n.parentElement.tagName) ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_REJECT });
  const textNodes = []; for (let n = tw.nextNode(); n; n = tw.nextNode()) textNodes.push(n);
  textNodes.forEach((tn, idx) => {
    const e = tn.parentElement; const s = getComputedStyle(e); if (!e.hasAttribute('data-tx')) e.setAttribute('data-tx', String(idx));
    ctx.font = `${s.fontStyle} ${s.fontWeight} ${s.fontSize} ${s.fontFamily}`;
    const fs = parseFloat(s.fontSize); const lhRaw = s.lineHeight; const txt = tn.data;
    const lines = []; const rg = document.createRange();
    for (let i = 0; i < txt.length; i++) {
      if (!txt[i].trim()) continue; // whitespace does not carry ink
      rg.setStart(tn, i); rg.setEnd(tn, i + 1); const rs = [...rg.getClientRects()].filter(q => q.width > 0 || q.height > 0); if (!rs.length) continue; const q = rs[0];
      let L = lines.find(l => Math.abs(l.top - q.top) < 1);
      if (!L) { L = { top: q.top, bottom: q.bottom, left: q.left, right: q.right, start: i, end: i + 1 }; lines.push(L); }
      else { L.left = Math.min(L.left, q.left); L.right = Math.max(L.right, q.right); L.bottom = Math.max(L.bottom, q.bottom); L.start = Math.min(L.start, i); L.end = Math.max(L.end, i + 1); }
    }
    const chain = refChain(e); const par = chain[0] || null; let pBox = null, cBox = null; const chainBoxes = chain.slice(1).map(innerBox);
    if (par) { const ps = getComputedStyle(par); pBox = innerBox(par);
      const pl = parseFloat(ps.paddingLeft), pt = parseFloat(ps.paddingTop), prr = parseFloat(ps.paddingRight), pbb = parseFloat(ps.paddingBottom); cBox = [pBox[0] + pl, pBox[1] + pt, pBox[2] - pl - prr, pBox[3] - pt - pbb]; }
    const clips = clipAncestors(e);
    let visRect = [0, 0, VW, VH]; for (const c of clips) visRect = isect(visRect, c.rect);
    const lineOut = lines.map((L, li) => {
      const t = txt.slice(L.start, L.end); const m = ctx.measureText(t);
      const fa = m.fontBoundingBoxAscent;
      const contentH = L.bottom - L.top; const lh = lhRaw === 'normal' ? contentH : parseFloat(lhRaw);
      const baseline = L.top + fa;
      const inkBox = [L.left - m.actualBoundingBoxLeft, baseline - m.actualBoundingBoxAscent, m.actualBoundingBoxLeft + m.actualBoundingBoxRight, m.actualBoundingBoxAscent + m.actualBoundingBoxDescent];
      const lineBox = [L.left, L.top + (contentH - lh) / 2, L.right - L.left, lh];
      const advanceBox = [L.left, lineBox[1], m.width, lh];
      const vp = over(inkBox, [0, 0, VW, VH]);
      const inkVsLine = { top: Math.max(0, lineBox[1] - inkBox[1]), bottom: Math.max(0, inkBox[1] + inkBox[3] - lineBox[1] - lineBox[3]) };
      const inkVsAdvance = { left: Math.max(0, advanceBox[0] - inkBox[0]), right: Math.max(0, inkBox[0] + inkBox[2] - advanceBox[0] - advanceBox[2]) };
      const inkVsParent = pBox ? over(inkBox, pBox) : null; const inkVsParentContent = cBox ? over(inkBox, cBox) : null; const inkVsContainers = chainBoxes.map(b => over(inkBox, b));
      const inkVsClip = clips.map(c => ({ id: c.id, scrollable: c.scrollable, overflow: over(inkBox, c.rect) }));
      const inkVisible = maxOver(vp) <= EPS && inkVsClip.every(c => maxOver(c.overflow) <= EPS);
      const vis = isect(inkBox, visRect); const intersects = vis[2] > 0.5 && vis[3] > 0.5;
      const ov = over(inkBox, visRect); const axis = [ov.left > EPS || ov.right > EPS ? 'horizontal' : null, ov.top > EPS || ov.bottom > EPS ? 'vertical' : null].filter(Boolean);
      return { line: li, text: t, lineBox: lineBox.map(v => +v.toFixed(3)), inkBox: inkBox.map(v => +v.toFixed(3)), advance: +m.width.toFixed(3), rangeWidth: +(L.right - L.left).toFixed(3), inkVsLine, inkVsAdvance, inkVsParent, inkVsContainers, inkVsParentContent, inkVsClip, viewportOverflow: vp,
        inkInLine: inkVsLine.top <= EPS && inkVsLine.bottom <= EPS,
        inkInParent: (!inkVsParent || maxOver(inkVsParent) <= EPS) && inkVsContainers.every(o => maxOver(o) <= EPS),
        inkInParentContent: !inkVsParentContent || maxOver(inkVsParentContent) <= EPS,
        inkVisible, visInk: vis.map(v => +v.toFixed(3)), partiallyClipped: !inkVisible && intersects, partialAxis: !inkVisible && intersects ? axis : [], fullyHidden: !inkVisible && !intersects, clipOverflow: ov };
    });
    const rec = { idx, dataInk: e.hasAttribute('data-ink'), element: e.tagName.toLowerCase() + (e.id ? '#' + e.id : '') + (e.className && typeof e.className === 'string' ? '.' + e.className.split(' ')[0] : ''), text: txt, target: e.dataset.target || null, rect: R(e.getBoundingClientRect()), fontFamily: s.fontFamily, fontSize: fs, fontWeight: s.fontWeight, fontSynthesis: s.fontSynthesis, lineHeight: lhRaw, whiteSpace: s.whiteSpace, color: s.color,
      lineCount: lines.length, parent: par ? (par.id || par.className || par.tagName) : null, parentChain: chain.map(a => a.id || (typeof a.className === 'string' && a.className) || a.tagName), rule: RULE, parentInnerBox: pBox, parentContentBox: cBox, lines: lineOut, _el: e };
    inks.push(rec);
  });
  // obstacles are clipped to their own visible area (viewport ∩ clip ancestors); fully hidden obstacles (e.g. scrolled-out list icons) are skipped
  const visPart = el => { const r = el.getBoundingClientRect(); let v = [0, 0, VW, VH]; for (const c of clipAncestors(el)) v = isect(v, c.rect); const q = isect([r.x, r.y, r.width, r.height], v); return q[2] > 0.5 && q[3] > 0.5 ? q : null; };
  for (const img of document.querySelectorAll('img.icon')) { const q = visPart(img); if (q) obstacles.push({ kind: 'icon', rect: q }); }
  for (const v of document.querySelectorAll('svg[data-vicon],svg.varrow')) { const q = visPart(v); if (q) obstacles.push({ kind: 'vector', rect: q }); }
  // 3. neighbour ink overlap (text ink vs text ink, text ink vs icon/vector icon)
  const inter = (a, b) => { const w = Math.min(a[0] + a[2], b[0] + b[2]) - Math.max(a[0], b[0]), h = Math.min(a[1] + a[3], b[1] + b[3]) - Math.max(a[1], b[1]); return w > 0.5 && h > 0.5 ? [w, h] : null; };
  const overlaps = [];
  const shown = []; inks.forEach(r => r.lines.forEach(l => { if (l.inkVisible || l.partiallyClipped) shown.push({ r, l }); }));
  for (let i = 0; i < shown.length; i++) for (let j = i + 1; j < shown.length; j++) { const A = shown[i], Bv = shown[j]; if (A.r === Bv.r) continue; const x = inter(A.l.inkBox, Bv.l.inkBox); if (x) overlaps.push({ a: A.r.text, b: Bv.r.text, overlap: x }); }
  for (const v of shown) for (const o of obstacles) { const x = inter(v.l.inkBox, o.rect); if (x) overlaps.push({ a: v.r.text, b: o.kind, rect: o.rect, overlap: x }); }
  // 4. occlusion: topmost hit-testable element at the visible ink centre must be the text's element, its ancestor or descendant
  const occluded = [];
  // b08 R05: sample point = centre of the ink part that is actually visible (ink ∩ viewport ∩ every clip ancestor), not ink ∩ viewport
  for (const { r, l } of shown) { const b = l.visInk; const cx = b[0] + b[2] / 2, cy = b[1] + b[3] / 2; const hit = document.elementFromPoint(cx, cy); if (!hit || !(hit === r._el || r._el.contains(hit) || hit.contains(r._el))) occluded.push({ text: l.text, at: [+cx.toFixed(1), +cy.toFixed(1)], hit: hit ? hit.tagName.toLowerCase() + (hit.id ? '#' + hit.id : '') + (typeof hit.className === 'string' && hit.className ? '.' + hit.className.split(' ')[0] : '') : null }); }
  // 5. vector arrows vs route nodes
  const nodes = [...document.querySelectorAll('.node')].map(n => { const r = n.getBoundingClientRect(); return [r.x, r.y, r.width, r.height]; });
  const vArrows = [...document.querySelectorAll('svg.varrow')].map(v => { const q = v.getBoundingClientRect(); const rr = [q.x, q.y, q.width, q.height]; return { dir: v.dataset.varrow, rect: rr.map(x => +x.toFixed(3)), nodeOverlaps: nodes.map(n => inter(rr, n)).filter(Boolean) }; });
  const vIcons = [...document.querySelectorAll('svg[data-vicon]')].map(v => { const q = v.getBoundingClientRect(); return { icon: v.dataset.vicon, rect: [q.x, q.y, q.width, q.height].map(x => +x.toFixed(2)), parent: v.parentElement.className || v.parentElement.id }; });
  // 6. targets
  const targets = inks.filter(r => r.target).map(r => ({ target: r.target, text: r.text, fontSize: r.fontSize, lineHeight: r.lineHeight, fontWeight: r.fontWeight, fontFamily: r.fontFamily, lines: r.lines.map(l => ({ lineBox: l.lineBox, inkBox: l.inkBox, advance: l.advance, inkInLine: l.inkInLine, inkInParent: l.inkInParent, inkVisible: l.inkVisible })) }));
  const scrolls = [...document.querySelectorAll('.scroll,.buildscroll,.list64')].map(e => { const r = e.getBoundingClientRect(); const cs = getComputedStyle(e); return { id: e.id || e.className, rect: R(r), clientHeight: e.clientHeight, scrollHeight: e.scrollHeight, clientWidth: e.clientWidth, scrollWidth: e.scrollWidth, scrollTop: e.scrollTop, horizontalOverflow: e.scrollWidth > e.clientWidth, scrollbarWidth: e.offsetWidth - e.clientWidth - e.clientLeft - (parseFloat(cs.borderRightWidth) || 0), scrollbarColor: cs.scrollbarColor }; });
  // b09 item 2: card inset evidence measured from the DOM (outer edge = border-box edge of the card; padding-box inset = outer - clientLeft)
  const r3 = v => Math.round(v * 1000) / 1000;
  const cardInsets = [...document.querySelectorAll('.box.card,.box.income,#draft-tools')].map(card => { const cr = card.getBoundingClientRect(); const bl = card.clientLeft, bt = card.clientTop;
    const kids = [...card.children].filter(k => k.tagName === 'H3' || /(^| )(node|metric|draft-first|draft-second)( |$)/.test(typeof k.className === 'string' ? k.className : ''));
    const rows = kids.map(k => { const q = k.getBoundingClientRect(); return { el: k.tagName.toLowerCase() + (typeof k.className === 'string' && k.className ? '.' + k.className.split(' ')[0] : ''), leftOuter: r3(q.left - cr.left), rightOuter: r3(cr.right - q.right), topOuter: r3(q.top - cr.top), leftPaddingBox: r3(q.left - cr.left - bl), rightPaddingBox: r3(cr.right - q.right - bl), topPaddingBox: r3(q.top - cr.top - bt) }; });
    const nodes = [...card.querySelectorAll(':scope > .node')].map(n => n.getBoundingClientRect());
    let route = null; if (nodes.length === 6) { const row = arr => { const l = Math.min(...arr.map(q => q.left)), rr = Math.max(...arr.map(q => q.right)); return { leftOuter: r3(l - cr.left), rightOuter: r3(cr.right - rr), leftPaddingBox: r3(l - cr.left - bl), rightPaddingBox: r3(cr.right - rr - bl), nodeWidth: r3(arr[0].width) }; };
      const up = row(nodes.slice(0, 3)), lo = row(nodes.slice(3)); route = { upper: up, lower: lo, outerWidth: r3(cr.width), border: bl, leftEqualsRight: Math.abs(up.leftOuter - up.rightOuter) <= 0.01 && Math.abs(lo.leftOuter - lo.rightOuter) <= 0.01 }; }
    return { id: card.id, outer: R(cr), border: [bl, bt], route, rows }; });
  const L = (pred, map) => inks.flatMap(r => r.lines.filter(l => pred(l, r)).map(l => map(l, r)));
  const failures = { // gating
    keyNotContained: containment.filter(c => !c.contained).map(c => c.id),
    inkPartiallyClipped: L(l => l.partiallyClipped, (l, r) => ({ text: l.text, dataInk: r.dataInk, axis: l.partialAxis, clipOverflow: l.clipOverflow })),
    inkOutsideLineBox: L(l => (l.inkVisible || l.partiallyClipped) && !l.inkInLine, (l, r) => ({ text: l.text, dataInk: r.dataInk, inkVsLine: l.inkVsLine })),
    inkOutsideParent: L(l => (l.inkVisible || l.partiallyClipped) && !l.inkInParent, (l, r) => ({ text: l.text, dataInk: r.dataInk, parent: r.parent, parentChain: r.parentChain, inkVsParent: l.inkVsParent, inkVsContainers: l.inkVsContainers })),
    inkPastAdvance: L(l => (l.inkVisible || l.partiallyClipped) && (l.inkVsAdvance.left > 0.5 || l.inkVsAdvance.right > 0.5), (l, r) => ({ text: l.text, dataInk: r.dataInk, inkVsAdvance: l.inkVsAdvance })),
    neighbourInkOverlaps: overlaps.length,
    occludedText: occluded,
    horizontalScrollOverflow: scrolls.filter(s => s.horizontalOverflow).map(s => s.id),
  };
  const reported = { // non-gating, reported with counts
    inkFullyHidden: L(l => l.fullyHidden, (l, r) => ({ text: l.text, dataInk: r.dataInk, clipOverflow: l.clipOverflow })),
    inkOutsideParentContentBox: L(l => l.inkVisible && !l.inkInParentContent, (l, r) => ({ text: l.text, dataInk: r.dataInk, parent: r.parent, over: l.inkVsParentContent })),
    canvasDomAdvanceMismatchOver1px: L(l => (l.inkVisible || l.partiallyClipped) && Math.abs(l.advance - l.rangeWidth) > 1, (l, r) => ({ text: l.text, advance: l.advance, rangeWidth: l.rangeWidth })),
    multiLineElements: inks.filter(r => r.lineCount > 1).map(r => ({ text: r.text, lines: r.lines.map(l => l.text) })),
    textNodes: inks.length, dataInkTextNodes: inks.filter(r => r.dataInk).length, nonDataInkTextNodes: inks.filter(r => !r.dataInk).length,
    notMeasurable: { inputPlaceholders: [...document.querySelectorAll('input[placeholder]')].map(i => i.placeholder) },
  };
  inks.forEach(r => delete r._el);
  return { vectorArrows: vArrows, vectorIcons: vIcons, geometry: window.GEOMETRY, rects: Object.fromEntries([...document.querySelectorAll('[data-rect]')].map(e => [e.id, R(e.getBoundingClientRect())])), containment, targets, overlaps, failures, reported, ink: inks, scrolls, cardInsets, detectorRule: RULE,
    images: document.images.length, missingImages: [...document.images].filter(i => !i.complete || !i.naturalWidth).map(i => i.src), deviceScale: devicePixelRatio, viewport: [VW, VH], fontsReady: document.fonts.status,
    fontFaces: [...document.fonts].map(f => ({ family: f.family, weight: f.weight, status: f.status })) };
}

async function samplePixels(page, pngPath, points) {
  const b64 = fs.readFileSync(pngPath).toString('base64');
  return page.evaluate(async ({ b64, points }) => { const img = new Image(); img.src = 'data:image/png;base64,' + b64; await img.decode(); const c = document.createElement('canvas'); c.width = img.width; c.height = img.height; const g = c.getContext('2d'); g.drawImage(img, 0, 0); return points.map(([x, y]) => { const d = g.getImageData(Math.round(x), Math.round(y), 1, 1).data; return { x: Math.round(x), y: Math.round(y), rgb: [d[0], d[1], d[2]] }; }); }, { b64, points });
}
const hex = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
function expectedIncome(x, y, w, h) { const p0 = [0, .32 * h], v = [w, .36 * h]; let t = ((x + .5 - p0[0]) * v[0] + (y + .5 - p0[1]) * v[1]) / (v[0] ** 2 + v[1] ** 2); t = Math.min(1, Math.max(0, t)); const a = hex('#223C38'), b = hex('#172B30'); return { t: +t.toFixed(4), rgb: a.map((c, i) => Math.round(c + (b[i] - c) * t)) }; }

async function fontIdentity(ctxB, page, metrics) {
  const cdp = await ctxB.newCDPSession(page); await cdp.send('DOM.enable'); await cdp.send('CSS.enable');
  const { root } = await cdp.send('DOM.getDocument', { depth: -1 });
  const { nodeIds } = await cdp.send('DOM.querySelectorAll', { nodeId: root.nodeId, selector: '[data-tx]' });
  const out = []; const tally = {};
  for (const nid of nodeIds) { const { attributes } = await cdp.send('DOM.getAttributes', { nodeId: nid }); const tx = +attributes[attributes.indexOf('data-tx') + 1]; const { fonts } = await cdp.send('CSS.getPlatformFontsForNode', { nodeId: nid }); const rec = metrics.ink.find(r => r.idx === tx); out.push({ idx: tx, text: rec?.text, dataInk: rec?.dataInk, target: rec?.target || null, fonts }); for (const f of fonts) tally[f.postScriptName || f.familyName] = (tally[f.postScriptName || f.familyName] || 0) + f.glyphCount; }
  await cdp.detach();
  // b10: expected face by computed weight (CSS 600 -> Medium, otherwise Regular)
  for (const o of out) { const rec = metrics.ink.find(r => r.idx === o.idx); o.fontWeight = rec?.fontWeight || null; o.expected = String(rec?.fontWeight) === '600' ? 'SourceHanSansCN-Medium' : 'SourceHanSansCN-Regular'; }
  const byWeight = {}; for (const o of out) for (const f of o.fonts) { const k = (o.fontWeight || '?') + ':' + (f.postScriptName || f.familyName); byWeight[k] = (byWeight[k] || 0) + f.glyphCount; }
  return { nodes: nodeIds.length, faceGlyphTally: tally, glyphTallyByCssWeight: byWeight, targets: out.filter(f => f.target), all: out,
    fontFaceMismatch: out.flatMap(f => f.fonts.filter(x => x.postScriptName !== f.expected).map(x => ({ text: f.text, dataInk: f.dataInk, fontWeight: f.fontWeight, expected: f.expected, ...x }))),
    nonSourceHan: out.flatMap(f => f.fonts.filter(x => !/^SourceHanSansCN-/.test(x.postScriptName || '')).map(x => ({ text: f.text, dataInk: f.dataInk, ...x }))) };
}

// b07 R05: drop Playwright's default --hide-scrollbars so the styled scrollbars are painted (still headless).
const browser = await chromium.launch({ headless: true, ignoreDefaultArgs: ['--hide-scrollbars'] });
const bver = browser.version();
const ctxB = await browser.newContext({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
const page = await ctxB.newPage(); page.setDefaultTimeout(30000); page.setDefaultNavigationTimeout(30000);
// b08 R03: Chromium prints one console error per file:// navigation ('Unsafe attempt to load URL file:... unique security origins'); benign, recorded as knownNoise, not gating
const isNoise = x => /^console:Unsafe attempt to load URL file:/.test(x) && /unique security origins/.test(x);
const errors = []; page.on('pageerror', e => errors.push(String(e))); page.on('console', m => { if (m.type() === 'error') errors.push('console:' + m.text()); });
const util = await ctxB.newPage(); util.setDefaultTimeout(30000);
if (process.argv.includes('--selftest')) { // negative controls: each detector must fire on its planted defect
  const css = fs.readFileSync(path.join(O, 'scene.css'), 'utf8');
  await page.goto(pathToFileURL(path.join(O, 'selftest.html')).href);
  await page.setContent(`<style>${css}</style><main id="canvas" style="width:1280px;height:720px"><section id="k-off" class="box" style="left:1250px;top:10px;width:60px;height:20px"></section>
   <div class="box scroll" id="sc" style="left:10px;top:100px;width:200px;height:50px"><div id="k-clip" style="position:relative;top:40px;height:30px">x</div></div>
   <button id="b-narrow" style="left:10px;top:200px;width:40px;height:30px;overflow:visible;justify-content:flex-start;padding:0"><span data-ink style="font-size:18px;line-height:28px">逐座升级不可用</span></button>
   <div class="box" style="left:10px;top:260px;width:300px;height:40px"><span data-ink style="font-size:20px;line-height:8px">行框过小</span></div>
   <div class="box" style="left:10px;top:320px;width:300px;height:40px"><span data-ink style="font-size:20px;line-height:28px">重叠甲</span><span data-ink style="font-size:20px;line-height:28px;margin-left:-30px">重叠乙</span></div>
   <div class="box" style="left:400px;top:320px;width:60px;height:200px"><span data-ink style="font-size:18px;line-height:24px">多行文字测量逐行盒子示例</span></div>
   <div class="box" style="left:500px;top:320px;width:200px;height:40px"><span data-ink style="font-size:30px;line-height:40px;font-style:italic">fff</span></div>
   <div class="box" style="left:10px;top:420px;width:100px;height:40px;overflow:hidden"><span data-ink style="font-size:20px;line-height:28px;white-space:nowrap">部分裁剪水平测试</span></div>
   <div class="box scroll" style="left:150px;top:420px;width:200px;height:40px"><div style="height:30px"></div><span data-ink style="font-size:20px;line-height:28px">纵向半截</span><div style="height:60px"></div></div>
   <button style="left:10px;top:480px;width:40px;height:30px;justify-content:flex-start;padding:0">非标注文字溢出</button>
   <div class="box" style="left:600px;top:420px;width:200px;height:40px"><span data-ink style="font-size:20px;line-height:28px">被遮挡文字</span></div><div class="box" style="left:600px;top:420px;width:200px;height:40px;background:#f00;z-index:5"></div>
   <div class="box" style="left:900px;top:420px;width:100px;height:40px"><span data-ink style="font-size:20px;line-height:28px">\u2717</span></div>
   <div class="box" style="left:10px;top:560px;width:500px;height:40px;display:flex;align-items:center"><div style="width:60px;flex:none"><span data-ink style="font-size:20px;line-height:28px;white-space:nowrap">固定宽弹性子项溢出</span></div></div>
   <div class="box" style="left:10px;top:620px;width:500px;height:40px;display:flex;align-items:center"><div style="flex:none"><span data-ink style="font-size:20px;line-height:28px;white-space:nowrap">内容定宽弹性子项</span></div></div>
   <div class="box" style="left:600px;top:560px;width:100px;height:40px;display:flex;align-items:center"><div style="width:300px;flex:none"><span data-ink style="font-size:20px;line-height:28px;white-space:nowrap">固定子项宽于容器</span></div></div>
   <div class="box" style="left:600px;top:620px;width:80px;height:40px;display:flex;align-items:center"><div style="flex:none"><span data-ink style="font-size:20px;line-height:28px;white-space:nowrap">内容定宽溢出容器</span></div></div>
   <div class="box" style="left:1000px;top:560px;width:260px;height:40px"><span data-ink class="w6" style="font-size:20px;line-height:28px">六百字重夹具</span></div>
   <div class="box" style="left:1000px;top:620px;width:260px;height:40px"><span data-ink style="font-family:SHSCNWRONG;font-weight:600;font-size:20px;line-height:28px">六百错面对照</span></div></main>
   <style>@font-face{font-family:SHSCNWRONG;src:url('fonts/SourceHanSansCN-Regular.otf') format('opentype');font-weight:600}@font-face{font-family:SHSCNMISSING;src:url('fonts/__absent_b11_negative_control__.otf') format('opentype');font-weight:600}@font-face{font-family:SHSCNMISSING;src:url('fonts/SourceHanSansCN-Regular.otf') format('opentype');font-weight:400}</style>`);
  await page.evaluate(async () => { await document.fonts.load('400 20px SHSCN'); await document.fonts.load('600 20px SHSCN'); await document.fonts.load('600 20px SHSCNWRONG'); await document.fonts.load('400 20px SHSCNMISSING').catch(() => {}); await document.fonts.load('600 20px SHSCNMISSING').catch(() => {}); await document.fonts.ready; });
  const fontsLoadedSelftest = await page.evaluate(() => [...document.fonts].map(f => ({ family: f.family, weight: f.weight, status: f.status })));
  const evalRule = async rule => page.evaluate(measure, { keyIds: ['k-off', 'k-clip'], rule });
  const r = await evalRule('b09');
  const fi = await fontIdentity(ctxB, page, r);
  const f = r.failures; const T = a => a.map(x => x.text);
  const ml = r.reported.multiLineElements.find(m => m.text === '多行文字测量逐行盒子示例');
  const parentChecks = fx => { const P = T(fx.inkOutsideParent); return {
    parent_dataInk_逐座升级不可用: P.includes('逐座升级不可用'),
    parent_nonDataInk_非标注文字溢出: fx.inkOutsideParent.some(x => x.text === '非标注文字溢出' && x.dataInk === false),
    fixedFlexItem_overflow: P.includes('固定宽弹性子项溢出'),
    fixedItemWiderThanContainer: P.includes('固定子项宽于容器'),
    contentSizedFlexItem_overflowContainer: P.includes('内容定宽溢出容器'),
    contentSizedFlexItem_noFalsePositive: !P.includes('内容定宽弹性子项') && !T(fx.inkPartiallyClipped).includes('内容定宽弹性子项') }; };
  const checks = {
    keyNotContained_both: f.keyNotContained.length === 2,
    lineBox_行框过小: T(f.inkOutsideLineBox).includes('行框过小'),
    advance_italic_fff: T(f.inkPastAdvance).includes('fff'),
    overlap_甲乙: r.overlaps.some(o => o.a === '重叠甲' && o.b === '重叠乙'),
    multiLine_exactly4_and_text_preserved: !!ml && ml.lines.length === 4 && ml.lines.join('') === ml.text,
    partial_horizontal: f.inkPartiallyClipped.some(x => x.text === '部分裁剪水平测试' && x.axis.includes('horizontal')),
    partial_vertical_scroll: f.inkPartiallyClipped.some(x => x.text === '纵向半截' && x.axis.includes('vertical')),
    occlusion: T(f.occludedText).includes('被遮挡文字'),
    fontFallback_missingGlyph_U2717: fi.fontFaceMismatch.some(x => x.text === '\u2717'),
    fontFaces_loaded_SHSCN_400_600: facesLoaded(fontsLoadedSelftest, 'SHSCN'),
    font_control_text_uses_SourceHan: fi.all.filter(x => x.text && !['\u2717', '六百字重夹具', '六百错面对照'].includes(x.text)).every(x => x.fonts.length > 0 && x.fonts.every(g => g.postScriptName === 'SourceHanSansCN-Regular')),
    // b11 (V10 R03): positive 600 fixture -> Medium face, not reported
    w6_fixture_600_uses_Medium: fi.all.some(x => x.text === '六百字重夹具' && String(x.fontWeight) === '600' && x.fonts.length > 0 && x.fonts.every(g => g.postScriptName === 'SourceHanSansCN-Medium')) && !fi.fontFaceMismatch.some(x => x.text === '六百字重夹具'),
    // b11 (V10 R03) negative control: a 600 node whose @font-face resolves to the Regular file MUST be reported (expected Medium, got Regular)
    w6_negative_wrongFace_reported: fi.fontFaceMismatch.some(x => x.text === '六百错面对照' && x.expected === 'SourceHanSansCN-Medium' && x.postScriptName === 'SourceHanSansCN-Regular'),
    // b11 (V10 R03) negative control: the shared loaded rule MUST fail for a family whose 600 file is absent
    loadedCheck_negative_missingFace_fails: facesLoaded(fontsLoadedSelftest, 'SHSCNMISSING') === false && fontsLoadedSelftest.some(f => f.family === 'SHSCNMISSING' && f.weight === '600' && f.status === 'error'),
    ...parentChecks(f),
  };
  const pass = Object.values(checks).every(Boolean);
  // b09 R01/R04: sensitivity matrix - same fixtures, four reference rules. Expected values state which rule each control discriminates.
  const matrix = {}; for (const rule of ['b09', 'b08', 'b07', 'noskip']) { const rr = rule === 'b09' ? r : await evalRule(rule); matrix[rule] = { ...parentChecks(rr.failures), otherGatingCountsUnchanged: { inkOutsideLineBox: rr.failures.inkOutsideLineBox.length, inkPastAdvance: rr.failures.inkPastAdvance.length, inkPartiallyClipped: rr.failures.inkPartiallyClipped.length, occludedText: rr.failures.occludedText.length, overlaps: rr.overlaps.length } }; }
  const expected = {
    parent_dataInk_逐座升级不可用: { b09: true, b08: true, b07: true, noskip: false, note: 'span inside a flex button is blockified and content-sized; a never-skip rule stops at the span (the original B6 bug class); discriminates noskip. (selftest1 expected noskip=true - designer expectation error, corrected in selftest2)' },
    parent_nonDataInk_非标注文字溢出: { b09: true, b08: true, b07: true, noskip: true, note: 'visual parent (button); not rule-dependent' },
    fixedFlexItem_overflow: { b09: true, b08: true, b07: false, noskip: true, note: 'B7 skipped every borderless flex item (R9d8-B07-R02); discriminates b07' },
    fixedItemWiderThanContainer: { b09: true, b08: false, b07: true, noskip: false, note: 'R9d8-B08-R01 blind spot: fixed child wider than its flex container, text inside the child; discriminates b08/noskip' },
    contentSizedFlexItem_overflowContainer: { b09: true, b08: true, b07: true, noskip: false, note: 'R9d8-B08-R04: the content-sized skip clause is what makes this fire (a rule that never skips misses it); discriminates noskip' },
    contentSizedFlexItem_noFalsePositive: { b09: true, b08: true, b07: true, noskip: true, note: 'false-positive guard only; true under every rule, NOT evidence that rules differ' } };
  const matrixMatches = Object.fromEntries(Object.entries(expected).map(([k, e]) => [k, ['b09', 'b08', 'b07', 'noskip'].every(rule => matrix[rule][k] === e[rule])]));
  const otherSame = ['b08', 'b07', 'noskip'].every(rule => JSON.stringify(matrix[rule].otherGatingCountsUnchanged) === JSON.stringify(matrix.b09.otherGatingCountsUnchanged));
  fs.writeFileSync(path.join(O, 'selftest-rule-sensitivity.json'), JSON.stringify({ at: new Date().toISOString(), browser: bver, version: VERSION, rules: { b09: 'b08 reference + enclosing containers while the reference is an unbounded flex/grid item (used for all pages)', b08: 'skip borderless flex/grid item only when content-sized', b07: 'skip every borderless flex/grid item', noskip: 'never skip (naive baseline)' }, matrix, expected, matrixMatches, allExpectationsMet: Object.values(matrixMatches).every(Boolean), nonParentDetectorCountsIdenticalAcrossRules: otherSame }, null, 1));
  const res = { checks, keyNotContained: f.keyNotContained, inkOutsideLineBox: T(f.inkOutsideLineBox), inkOutsideParent: f.inkOutsideParent.map(x => ({ text: x.text, dataInk: x.dataInk, parentChain: x.parentChain })), inkPastAdvance: T(f.inkPastAdvance), neighbourInkOverlaps: r.overlaps.map(o => o.a + '|' + o.b), multiLine: r.reported.multiLineElements, inkPartiallyClipped: f.inkPartiallyClipped, occludedText: f.occludedText, fontFaceMismatch: fi.fontFaceMismatch, fontsLoaded: fontsLoadedSelftest, glyphTallyByCssWeight: fi.glyphTallyByCssWeight };
  const passAll = pass && Object.values(matrixMatches).every(Boolean) && otherSame;
  console.log(JSON.stringify({ selftest: pass ? 'PASS' : 'FAIL', checks, sensitivity: { matrixMatches, otherSame } }, null, 1));
  fs.writeFileSync(path.join(O, 'selftest-negative-controls.json'), JSON.stringify({ at: new Date().toISOString(), browser: bver, version: VERSION, rule: 'b09', passRule: 'every entry of checks must be true (advance and exact line count are part of PASS); contentSizedFlexItem_noFalsePositive is a false-positive guard only', pass, sensitivityAllExpectationsMet: Object.values(matrixMatches).every(Boolean), res }, null, 1));
  await browser.close(); clearTimeout(killer); process.exit(passAll ? 0 : 4);
}
const srcHashes = Object.fromEntries(['scene.html', 'scene.js', 'scene.css', 'inputs.json', 'prepare.py', 'render.mjs', 'fonts/SourceHanSansCN-Regular.otf', 'fonts/SourceHanSansCN-Medium.otf'].map(x => [x, sha(path.join(O, x))]));
const all = [];
for (const c of cases) {
  const id = caseId(c); const W = c.w || 1280, H = W === 1920 ? 1080 : 720;
  const t0 = Date.now(); errors.length = 0;
  await page.setViewportSize({ width: W, height: H });
  const q = { ...c }; await page.goto(pathToFileURL(path.join(O, 'scene.html')).href + '?' + new URLSearchParams(q));
  await page.waitForFunction(() => document.documentElement.dataset.ready === '1');
  await page.evaluate(async () => { await document.fonts.ready; await Promise.all([...document.images].map(i => i.decode().catch(() => {}))); });
  const fontLoadEvidence = await page.evaluate(() => ({ status: document.fonts.status, faces: [...document.fonts].map(f => ({ family: f.family, weight: f.weight, style: f.style, status: f.status })), check400: document.fonts.check('400 16px SHSCN'), check600: document.fonts.check('600 16px SHSCN'), bodyFamily: getComputedStyle(document.body).fontFamily, bodySynthesis: getComputedStyle(document.body).fontSynthesis }));
  const keyIds = KEY[c.page === 'LAY' && c.fixture ? 'LAY_FIXTURE' : c.page].filter(k => !(c.page === 'PENDING' && c.guide !== 'on' && ['guide', 'skip', 'tutorial'].includes(k)));
  const metrics = await page.evaluate(measure, { keyIds, rule: 'b09' });
  metrics.platformFonts = await fontIdentity(ctxB, page, metrics); metrics.fontLoadEvidence = fontLoadEvidence;
  const fontsLoadedOK = facesLoaded(fontLoadEvidence.faces, 'SHSCN');
  const dir = path.join(O, 'runs', runLabel, 'pages', id); fs.mkdirSync(dir, { recursive: true });
  const png = path.join(dir, 'mockup.png'); await page.screenshot({ path: png });
  // b11 EXP: the background (main interface) lies under the modal mask by design, so its text is 'occluded' and may 'overlap' modal ink. After the
  // screenshot, a second measure runs with only #exp-mask + #exp-modal kept; occlusion / neighbour-overlap gates for EXP pages use that modal-only pass.
  // The full-page values stay in measurements (failures / overlaps) and in reported.backgroundUnderMask.
  if (c.page === 'EXP') { await page.evaluate(() => { for (const el of [...document.getElementById('canvas').children]) if (!['exp-mask', 'exp-modal'].includes(el.id)) el.remove(); });
    const mo = await page.evaluate(measure, { keyIds, rule: 'b09' });
    metrics.modalOnly = { method: 'background removed after screenshot; same detector (b09 rule)', failures: Object.fromEntries(Object.entries(mo.failures).map(([k, v]) => [k, Array.isArray(v) ? v.length : v])), overlaps: mo.overlaps, occludedText: mo.failures.occludedText, keyNotContained: mo.failures.keyNotContained, textNodes: mo.reported.textNodes }; }
  // scrollbar paint evidence (R05): sample thumb and track pixels in each scrollable container's gutter
  const sbPts = []; for (const s of metrics.scrolls.filter(s => s.scrollHeight > s.clientHeight && s.scrollbarWidth > 0)) { const xr = s.rect[0] + s.rect[2] - s.scrollbarWidth / 2 - 1; const thumbLen = s.clientHeight * s.clientHeight / s.scrollHeight; sbPts.push({ id: s.id, scrollbarWidth: s.scrollbarWidth, thumbLenApprox: +thumbLen.toFixed(1), thumb: [xr, s.rect[1] + Math.min(thumbLen / 2, 30) + 2], track: [xr, s.rect[1] + s.clientHeight - 6] }); }
  for (const sp of sbPts) { const [a, b] = await samplePixels(util, png, [sp.thumb, sp.track]); sp.thumbRGB = a.rgb; sp.trackRGB = b.rgb; sp.distinct = Math.max(...a.rgb.map((v, i) => Math.abs(v - b.rgb[i]))) > 24; }
  metrics.scrollbarPaint = sbPts;
  const extraPngs = [];
  if (c.page === 'DEV') { // scroll evidence: full content reachability incl. horizontal fit
    const sc = await page.evaluate(() => { const e = document.getElementById('device-scroll'); return { max: e.scrollHeight - e.clientHeight, ch: e.clientHeight }; });
    const step = Math.max(40, sc.ch - 64); const stops = [0]; for (let y = step; y < sc.max; y += step) stops.push(y); if (stops.at(-1) !== sc.max && sc.max > 0) stops.push(sc.max);
    for (const [k, y] of stops.entries()) { await page.evaluate(y => { document.getElementById('device-scroll').scrollTop = y; }, y); const p = path.join(dir, `scroll-${k}-top${y}.png`); if (k > 0) await page.screenshot({ path: p }); else fs.copyFileSync(png, p);
      // b08 R05: every non-empty text node in the scroll body (not only [data-ink]); fully visible = every line rect of the text node inside the scroll client box.
      // Line rects are layout (advance x line) boxes; ink ⊂ line box and ink ⊂ advance+0.5 are gated separately (inkOutsideLineBox / inkPastAdvance).
      const vis = await page.evaluate(() => { const e = document.getElementById('device-scroll'), r = e.getBoundingClientRect(), L = r.left + e.clientLeft, T = r.top + e.clientTop; const tw = document.createTreeWalker(e, NodeFilter.SHOW_TEXT, { acceptNode: n => n.data.trim() ? 1 : 2 }); const out = []; let i = 0; for (let n = tw.nextNode(); n; n = tw.nextNode(), i++) { const rg = document.createRange(); rg.selectNodeContents(n); const qs = [...rg.getClientRects()].filter(q => q.width > 0 && q.height > 0); if (qs.length && qs.every(q => q.top >= T - .01 && q.bottom <= T + e.clientHeight + .01 && q.left >= L - .01 && q.right <= L + e.clientWidth + .01)) out.push(i + ':' + n.data); } return out; });
      extraPngs.push({ png: path.relative(O, p), scrollTop: y, sha256: sha(p), fullyVisibleTexts: vis }); }
    await page.evaluate(() => { document.getElementById('device-scroll').scrollTop = 0; });
    const allTexts = await page.evaluate(() => { const tw = document.createTreeWalker(document.getElementById('device-scroll'), NodeFilter.SHOW_TEXT, { acceptNode: n => n.data.trim() ? 1 : 2 }); const out = []; let i = 0; for (let n = tw.nextNode(); n; n = tw.nextNode(), i++) out.push(i + ':' + n.data); return out; });
    const seen = new Set(extraPngs.flatMap(f => f.fullyVisibleTexts));
    const firstScreen = extraPngs[0].fullyVisibleTexts;
    metrics.scrollEvidence = { method: 'b08: all text nodes, line rects inside scroll client box', scrollMax: sc.max, clientHeight: sc.ch, step, frames: extraPngs, totalTextsInScroll: allTexts.length, firstScreenFullyVisible: firstScreen, firstScreenCount: firstScreen.length, neverFullyVisibleInAnyFrame: allTexts.filter(t => !seen.has(t)) };
  }
  if (c.page === 'PENDING') {
    const pts = [[967, 145], [975, 136], [1040, 136], [1115, 136], [1190, 136], [1255, 136], [975, 219], [1040, 219], [1115, 219], [1190, 219], [1255, 219], [1264, 210]];
    const got = await samplePixels(util, png, pts);
    metrics.incomeGradientPixelCheck = got.map(g => { const e = expectedIncome(g.x - 964, g.y - 134, 303, 88); return { ...g, expected: e.rgb, t: e.t, maxAbsDiff: Math.max(...g.rgb.map((v, i) => Math.abs(v - e.rgb[i]))) }; });
    const [dv] = await samplePixels(util, png, [[1100, 621]]); metrics.dividerY621Pixel = { ...dv, expected: hex('#3B535C') };
  }
  metrics.id = id; metrics.condition = c; metrics.renderedAt = new Date().toISOString(); metrics.browser = bver; metrics.sourceHashes = srcHashes; metrics.errorsAll = errors.slice(); metrics.knownNoise = errors.filter(isNoise); metrics.errors = errors.filter(x => !isNoise(x)); metrics.elapsedMs = Date.now() - t0; metrics.pngSHA256 = sha(png);
  fs.writeFileSync(path.join(dir, 'measurements.json'), JSON.stringify(metrics, null, 1));
  const f = metrics.failures, rp = metrics.reported;
  const latest = path.join(O, 'pages', id); fs.rmSync(latest, { recursive: true, force: true }); fs.cpSync(dir, latest, { recursive: true });
  const gating = { keyNotContained: f.keyNotContained.length, inkPartiallyClipped: f.inkPartiallyClipped.length, inkOutsideLineBox: f.inkOutsideLineBox.length, inkOutsideParent: f.inkOutsideParent.length, inkPastAdvance: f.inkPastAdvance.length, neighbourInkOverlaps: c.page === 'EXP' ? metrics.modalOnly.failures.neighbourInkOverlaps : f.neighbourInkOverlaps, occludedText: c.page === 'EXP' ? metrics.modalOnly.failures.occludedText : f.occludedText.length, ...(c.page === 'EXP' ? { modalOnlyKeyNotContained: metrics.modalOnly.failures.keyNotContained, modalOnlyInkOutsideParent: metrics.modalOnly.failures.inkOutsideParent, modalOnlyInkPartiallyClipped: metrics.modalOnly.failures.inkPartiallyClipped } : {}), horizontalScrollOverflow: f.horizontalScrollOverflow.length, missingImages: metrics.missingImages.length, fontFaceMismatchGlyphRuns: metrics.platformFonts.fontFaceMismatch.length, sourceHanFacesNotLoaded: fontsLoadedOK ? 0 : 1, neverFullyVisibleInAnyFrame: metrics.scrollEvidence ? metrics.scrollEvidence.neverFullyVisibleInAnyFrame.length : 0 };
  const entry = { id, condition: c, viewport: [W, H], png: `pages/${id}/mockup.png`, runPng: path.relative(O, png), sha256: metrics.pngSHA256, measurements: `pages/${id}/measurements.json`, measurementsSHA256: sha(path.join(dir, 'measurements.json')), extraPngs: extraPngs.map(({ fullyVisibleTexts, ...x }) => x), errors: metrics.errors.length, knownNoise: metrics.knownNoise.length,
    gating, gatingPass: Object.values(gating).every(v => v === 0),
    reported: { backgroundUnderMask: c.page === 'EXP' ? { occludedText: f.occludedText.length, neighbourInkOverlaps: f.neighbourInkOverlaps } : null, inkFullyHidden: rp.inkFullyHidden.length, inkOutsideParentContentBox: rp.inkOutsideParentContentBox.length, canvasDomAdvanceMismatchOver1px: rp.canvasDomAdvanceMismatchOver1px.length, textNodes: rp.textNodes, dataInkTextNodes: rp.dataInkTextNodes, nonDataInkTextNodes: rp.nonDataInkTextNodes, notMeasurable: rp.notMeasurable, scrollbarPaint: metrics.scrollbarPaint.map(s => ({ id: s.id, w: s.scrollbarWidth, distinct: s.distinct })), faceGlyphTally: metrics.platformFonts.faceGlyphTally, glyphTallyByCssWeight: metrics.platformFonts.glyphTallyByCssWeight, fontLoad: { faces: fontLoadEvidence.faces, check400: fontLoadEvidence.check400, check600: fontLoadEvidence.check600 } } };
  all.push(entry); console.log(JSON.stringify({ id, gatingPass: entry.gatingPass, gating, reported: { ...entry.reported, faceGlyphTally: undefined } }));
}
await browser.close();
const mode = [ALL && 'all22', COMPARE && 'compare6', ROUTE && 'route4', FIXTURE && 'fixture2', PENDING && 'pending3', EXP && 'exp6'].filter(Boolean).join('+') || 'default3';
const manifest = { version: VERSION, status: 'review-candidate', run: runLabel, mode, engineRun: false, visibleGUI: false, renderer: 'Playwright headless Chromium (chromium.launch({headless:true, ignoreDefaultArgs:["--hide-scrollbars"]}))', browserVersion: bver, deviceScaleFactor: 1,
  font: JSON.parse(fs.readFileSync(path.join(O, 'inputs.json'))).font, inputHashes: srcHashes, generatedAt: new Date().toISOString(), entries: all };
fs.mkdirSync(path.join(O, 'runs'), { recursive: true });
fs.writeFileSync(path.join(O, 'runs', runLabel + '.json'), JSON.stringify(manifest, null, 1));
fs.writeFileSync(path.join(O, `render-manifest-${mode}.json`), JSON.stringify(manifest, null, 1));
clearTimeout(killer); process.exit(0);
