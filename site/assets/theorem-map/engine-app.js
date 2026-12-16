/* theorem-map engine — app: interactive atlas, camera, interactions, boot. */
(function () {
  'use strict';
  var E = window.TheoremMapEngine;
  if (!E) return;
  var N = E.N, WW = E.WW, WH = E.WH;
  var FIELDS = E.FIELDS, ROUTES = E.ROUTES, NX = E.NX, NY = E.NY, NST = E.NST, NNAME = E.NNAME;
  var META = E.META;
  var EN = (document.documentElement.lang || '').toLowerCase().indexOf('en') === 0;

  var T = EN ? {
    linked: 'Only connected', edges: 'Dependency edges',
    tipDefault: 'Hover to trace prerequisites and dependents · Click to pin · Double-click to zoom',
    tipFocused: 'Focused · ', tipHighlighted: 'Highlighted · ',
    zoomOut: 'Zoom out', zoomIn: 'Zoom in', zoomReset: 'Reset', zoomResetTitle: 'Reset to 100%',
    statusKey: ['Audited', 'Definitions & types', 'Unaudited theorems'],
    unitLaws: ' laws', unitArticles: ' articles', unitTheorems: ' theorems',
    unitDeclarations: ' declarations', unitDependencies: ' dependencies',
    chipLabel: function (label, count) { return 'Go to field ' + label + ' (' + fmt(count) + ' declarations)'; },
    progTagModeled: 'Deep semantic modeling', progTagExcluded: 'Not counted in progress',
    progRowLaws: 'Statutes', progRowArticles: 'Articles', progRowTheorems: 'Theorems',
    progTheoremUnit: 'total',
    progNoField: 'The only non-department entry among the 10 fields; no corresponding statute.',
    progSummary: function (label, pr, lp, ap) {
      return label + ' deep modeling: ' + pr.laws + '/' + pr.lawsTotal + ' statutes (' + lp + ') · ' +
        fmt(pr.articles) + '/' + fmt(pr.articlesTotal) + ' articles (' + ap + ') · ' + fmt(pr.theorems) + ' theorems';
    },
    progNone: function (label) { return label + ': not counted in deep modeling (no corresponding statute)'; },
    tags: ['Proven theorem · axiom-audited', 'Concept / definition · proof building block', 'Unaudited theorem · reference only'],
    noDesc: 'No plain-language description yet (mapping docs not yet covering)',
    sourcePrefix: 'Human-written explanation · ',
    statuteLine: function (p) { return 'Statute · 《' + esc(p[0]) + '》 Article ' + esc(p[1]) + ' · deep semantic model'; },
    statuteRef: function (p) { return '《' + p[0] + '》Art. ' + p[1]; },
    relHead: 'Citing theorems also map to', relHeadNoStatute: 'Related statutes (via theorems using it)',
    relMore: function (n) { return ' +' + (n - 3) + ' more'; },
    join: ', ',
    flowHead: ['Prerequisites it uses', 'This', 'Conclusions using it'],
    noPath: 'No dependency records (isolated declaration)',
    direct: function (a, b) { return '<span>Directly uses <b>' + fmt(a) + '</b> concepts/theorems</span><span>Directly cited by <b>' + fmt(b) + '</b> conclusions</span>'; },
    tech: 'Technical details', leanModule: 'Lean module', atlasPath: 'Atlas path',
    hintPinned: 'Pinned · Esc to unpin · Click blank to unpin',
    hintNormal: 'Click to pin · Double-click to zoom · Esc to unpin'
  } : {
    linked: '只看有依赖', edges: '依赖连线',
    tipDefault: '悬停追踪上下游 · 单击固定 · 双击放大',
    tipFocused: '已聚焦 · ', tipHighlighted: '已高亮 · ',
    zoomOut: '缩小', zoomIn: '放大', zoomReset: '复位', zoomResetTitle: '复位到 100%',
    statusKey: ['已审计', '定义与类型', '未审计定理'],
    unitLaws: '部法律', unitArticles: '条法条', unitTheorems: '条定理',
    unitDeclarations: '个声明', unitDependencies: '条依赖',
    chipLabel: function (label, count) { return '飞到领域 ' + label + '（' + fmt(count) + ' 个声明）'; },
    progTagModeled: '深度语义建模', progTagExcluded: '不计入进度',
    progRowLaws: '法律', progRowArticles: '法条', progRowTheorems: '定理',
    progTheoremUnit: '条',
    progNoField: '10 个领域中唯一的非部门项，无对应成文法',
    progSummary: function (label, pr, lp, ap) {
      return label + ' 深度建模：' + pr.laws + '/' + pr.lawsTotal + ' 部法律（' + lp + '）· ' +
        fmt(pr.articles) + '/' + fmt(pr.articlesTotal) + ' 条（' + ap + '）· ' + fmt(pr.theorems) + ' 条定理';
    },
    progNone: function (label) { return label + '：不计入深度建模（无对应成文法）'; },
    tags: ['已证明定理 · 通过公理审计', '概念 / 定义 · 证明零件', '未审计定理 · 仅供参照'],
    noDesc: '暂无人工白话释义（映射文档尚未覆盖）',
    sourcePrefix: '人工释义 · ',
    statuteLine: function (p) { return '对应法条 · 《' + esc(p[0]) + '》第 ' + esc(p[1]) + ' 条 · 深度语义模型'; },
    statuteRef: function (p) { return '《' + p[0] + '》第 ' + p[1] + ' 条'; },
    relHead: '引用它的定理还映射到', relHeadNoStatute: '关联法条（由用到它的定理反查）',
    relMore: function (n) { return ' 等 ' + n + ' 条'; },
    join: '、',
    flowHead: ['它用到的前提', '当前', '用到它的结论'],
    noPath: '暂无依赖记录（孤立声明）',
    direct: function (a, b) { return '<span>直接用到 <b>' + fmt(a) + '</b> 个概念/定理</span><span>被 <b>' + fmt(b) + '</b> 条结论直接引用</span>'; },
    tech: '技术细节', leanModule: 'Lean 模块', atlasPath: '图谱路径',
    hintPinned: '已固定 · Esc 取消 · 单击空白也可取消',
    hintNormal: '单击固定 · 双击放大 · Esc 取消'
  };

  var state = { theme: 'light', motion: true, scope: 'all' };
  var atlases = {};

  function fmt(n) { return n.toLocaleString('en-US'); }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function fitCam(cw, ch) {
    var fk = Math.min(cw / WW, ch / WH);
    return { k: fk, x: (cw - WW * fk) / 2, y: (ch - WH * fk) / 2 };
  }
  function siteTheme() {
    return document.documentElement.getAttribute('data-theme') === 'ousia' ? 'dark' : 'light';
  }
  function isVisible(A) {
    return !(A.panel && A.panel.hidden);
  }

  // ------------------------------------------------------------------ shell
  function atlasShell() {
    var h = '';
    h += '<div class="atlas-header">';
    h += '<div class="atlas-count"><b data-cn></b><span data-cnu></span><i></i><b data-ce></b><span data-ceu></span><i data-c3i hidden></i><b data-cn3 hidden></b><span data-cnu3 hidden></span></div>';
    h += '<div class="atlas-buttons"><button type="button" data-tg="linked" aria-pressed="false">' + T.linked + '</button><button type="button" data-tg="edges" aria-pressed="true">' + T.edges + '</button></div>';
    h += '</div>';
    h += '<div class="atlas-plot">';
    h += '<canvas class="atlas-canvas" data-base></canvas><div class="atlas-layers"><canvas data-preview></canvas><canvas data-sparks></canvas></div><i class="atlas-ring" data-ring hidden></i><div class="atlas-tooltip" data-tip hidden></div>';
    h += '<div data-chips></div>';
    h += '</div>';
    h += '<div class="atlas-footer">';
    h += '<div class="atlas-key" data-key></div>';
    h += '<span class="atlas-tip">' + T.tipDefault + '</span><div class="atlas-zoom"><button type="button" data-zoom="out" aria-label="' + T.zoomOut + '">−</button><span class="atlas-scale" data-scale>100%</span><button type="button" data-zoom="in" aria-label="' + T.zoomIn + '">+</button><button type="button" data-zoom="fit" aria-label="' + T.zoomReset + '" title="' + T.zoomResetTitle + '">⌂</button></div>';
    h += '</div>';
    return h;
  }

  function baseAtlas(sec, root) {
    var A = {
      sec: sec, root: root,
      scope: state.scope, q: '', statuses: [true, true, true],
      linkedOnly: false, edgesOn: true,
      cam: null, fitK: 1, cssW: 0, cssH: 0, dpr: 1, matches: null,
      hover: null, hoverClosure: null, pinned: null, pinnedClosure: null,
      baseRaf: 0, raf: 0, lastSpark: 0, scaleT: 0, drag: null,
      pal: E.THEMES[state.theme].pal
    };
    A.cnEl = root.querySelector('[data-cn]'); A.cnuEl = root.querySelector('[data-cnu]');
    A.ceEl = root.querySelector('[data-ce]'); A.ceuEl = root.querySelector('[data-ceu]');
    A.c3iEl = root.querySelector('[data-c3i]');
    A.cn3El = root.querySelector('[data-cn3]'); A.cnu3El = root.querySelector('[data-cnu3]');
    A.chipsEl = root.querySelector('[data-chips]');
    buildKey(A);
    buildChips(A);
    return A;
  }

  function buildKey(A) {
    var host = A.root.querySelector('[data-key]');
    host.innerHTML = '';
    A.keyEls = [];
    var classes = ['proved', 'external', 'rest'];
    T.statusKey.forEach(function (label, i) {
      var el = document.createElement('button');
      el.className = 'k';
      el.type = 'button';
      el.dataset.status = classes[i];
      el.innerHTML = '<span>' + label + '</span><b></b>';
      el.setAttribute('aria-pressed', 'true');
      el.addEventListener('click', function () { toggleStatus(A, i); });
      host.appendChild(el);
      A.keyEls.push(el);
    });
  }

  function pctOf(n, d) { return d ? (n / d * 100).toFixed(1) + '%' : '—'; }
  function progOf(fi) { return E.FIELD_PROG && E.FIELD_PROG[fi] ? E.FIELD_PROG[fi].raw : null; }
  function progSummary(f, pr) {
    if (!pr) return T.progNone(f.label);
    return T.progSummary(f.label, pr, pctOf(pr.laws, pr.lawsTotal), pctOf(pr.articles, pr.articlesTotal));
  }
  function chipTipHTML(fi) {
    var f = FIELDS[fi], pr = progOf(fi);
    var h = '<div class="ct-h"><b>' + esc(f.label) + '</b><span>' + (pr ? T.progTagModeled : T.progTagExcluded) + '</span></div>';
    if (pr) {
      h += '<div class="ct-row"><span>' + T.progRowLaws + '</span><b>' + pr.laws + ' / ' + pr.lawsTotal + '</b><i>' + pctOf(pr.laws, pr.lawsTotal) + '</i></div>';
      h += '<div class="ct-row"><span>' + T.progRowArticles + '</span><b>' + fmt(pr.articles) + ' / ' + fmt(pr.articlesTotal) + '</b><i>' + pctOf(pr.articles, pr.articlesTotal) + '</i></div>';
      h += '<div class="ct-row"><span>' + T.progRowTheorems + '</span><b>' + fmt(pr.theorems) + '</b><i>' + T.progTheoremUnit + '</i></div>';
    } else {
      h += '<div class="ct-row"><span>' + T.progNoField + '</span></div>';
    }
    return h;
  }
  function showChipTip(A, fi) {
    var el = A.chipEls[fi]; if (!el || !A.chipTipEl) return;
    var tip = A.chipTipEl;
    tip.innerHTML = chipTipHTML(fi);
    tip.hidden = false;
    var tw = tip.offsetWidth, th = tip.offsetHeight, pad = 4;
    var above = el.offsetTop + 18 + th > A.cssH - pad;
    var tx = el.offsetLeft;
    tx = Math.min(Math.max(tx, pad + tw / 2), A.cssW - pad - tw / 2);
    tip.style.left = tx.toFixed(1) + 'px';
    tip.style.top = (el.offsetTop + (above ? -18 : 18)).toFixed(1) + 'px';
    tip.classList.toggle('above', above);
  }
  function hideChipTip(A) {
    if (A.chipTipEl) A.chipTipEl.hidden = true;
  }

  function buildChips(A) {
    A.chipEls = [];
    A.chipW = [];
    FIELDS.forEach(function (f, fi) {
      var el = document.createElement('button');
      el.className = 'atlas-field';
      el.type = 'button';
      var pr = progOf(fi);
      el.innerHTML = '<strong>' + esc(f.label) + '</strong><span>' + fmt(f.count) + '</span>' +
        '<em class="atlas-prog">' + (pr ? pr.laws + '/' + pr.lawsTotal : '—') + '</em>';
      el.setAttribute('aria-label', T.chipLabel(f.label, f.count) + ' · ' + progSummary(f, pr));
      el.addEventListener('click', function (ev) { ev.stopPropagation(); flyToField(A, f); });
      el.addEventListener('pointerenter', function () { showChipTip(A, fi); });
      el.addEventListener('pointerleave', function () { hideChipTip(A); });
      el.addEventListener('focus', function () { showChipTip(A, fi); });
      el.addEventListener('blur', function () { hideChipTip(A); });
      el.style.display = 'none';
      A.chipsEl.appendChild(el);
      A.chipEls.push(el);
    });
    var tip = document.createElement('div');
    tip.className = 'atlas-chip-tip';
    tip.hidden = true;
    A.chipsEl.appendChild(tip);
    A.chipTipEl = tip;
  }

  function updateChips(A) {
    hideChipTip(A);
    var k = A.cam.k, cam = A.cam, pad = 4;
    for (var i = 0; i < FIELDS.length; i++) {
      var f = FIELDS[i], el = A.chipEls[i];
      var x = f.cx * k + cam.x, y = f.labelY * k + cam.y;
      if (x < -30 || x > A.cssW + 30 || y < -20 || y > A.cssH + 20) { el.style.display = 'none'; continue; }
      el.style.display = '';
      if (A.chipW[i] == null) A.chipW[i] = el.offsetWidth;
      var w = A.chipW[i];
      if (w) x = Math.min(Math.max(x, pad + w / 2), A.cssW - pad - w / 2);
      el.style.left = x.toFixed(1) + 'px';
      el.style.top = y.toFixed(1) + 'px';
    }
  }

  function updateCounts(A) {
    var aud = A.scope === 'audited';
    var deep = A.scope === 'deep' && !!E.PROGRESS;
    var t = E.PROGRESS ? E.PROGRESS.totals : null;
    if (A.cn3El) A.c3iEl.hidden = A.cn3El.hidden = A.cnu3El.hidden = !deep;
    if (deep) {
      A.cnEl.textContent = t.lawsCovered + '/' + t.laws;
      A.cnuEl.textContent = T.unitLaws;
      A.ceEl.textContent = fmt(t.articlesCovered);
      A.ceuEl.textContent = T.unitArticles;
      A.cn3El.textContent = fmt(t.theorems);
      A.cnu3El.textContent = T.unitTheorems;
    } else {
      A.cnEl.textContent = fmt(aud ? META.audited : META.nodes);
      A.cnuEl.textContent = aud ? T.unitTheorems : T.unitDeclarations;
      A.ceEl.textContent = fmt(aud ? META.edgesAuditedOnly : META.edges);
      A.ceuEl.textContent = T.unitDependencies;
    }
    var cnt = deep ? [t.theorems, 0, 0] : aud ? [META.audited, 0, 0] : [META.audited, META.defs, META.extraTheorems];
    A.keyEls.forEach(function (el, i) {
      var c = cnt[i];
      el.style.display = c ? '' : 'none';
      if (c) el.querySelector('b').textContent = fmt(c);
    });
  }

  // ------------------------------------------------------------------ layout
  function layout(A) {
    if (!A || !isVisible(A)) return;
    var pr = A.plotEl.getBoundingClientRect();
    if (pr.width < 10 || pr.height < 10) return;
    var cw = Math.round(pr.width), ch = Math.round(pr.height);
    var oldCam = A.cam, oldW = A.cssW, oldH = A.cssH, oldZ = oldCam ? oldCam.k / A.fitK : 1;
    var ocx, ocy;
    if (oldCam) { ocx = (oldW / 2 - oldCam.x) / oldCam.k; ocy = (oldH / 2 - oldCam.y) / oldCam.k; }
    A.cssW = cw; A.cssH = ch; A.dpr = Math.min(2, window.devicePixelRatio || 1);
    A.fitK = Math.min(cw / WW, ch / WH);
    if (oldCam && oldZ > 1.001) {
      var z = Math.max(1, Math.min(64, oldZ));
      A.cam = { k: A.fitK * z, x: cw / 2 - ocx * A.fitK * z, y: ch / 2 - ocy * A.fitK * z };
    } else {
      A.cam = fitCam(cw, ch);
    }
    [A.base, A.pv, A.sparks].forEach(function (c) {
      c.width = Math.round(cw * A.dpr); c.height = Math.round(ch * A.dpr);
    });
    A.matches = E.computeMatches({ scope: A.scope, q: A.q, statuses: A.statuses, linkedOnly: A.linkedOnly });
    updateCounts(A);
    drawBaseNow(A);
    E.drawPreviewNow(A);
    updateChips(A);
    updateRing(A);
    updateScale(A);
    updateTooltip(A);
    scheduleSpark(A);
  }

  function atlasOpts(A) {
    var fade = A.scope === 'deep' ? 1 : (A.scope === 'audited' ? 0.12 : 0.5);
    return {
      pal: A.pal, scopeAud: A.scope === 'audited', matches: A.matches,
      edgesOn: A.edgesOn, focus: A.pinnedClosure, fitK: A.fitK,
      ring: true, ringMode: 'both', ringSoft: true, ringFade: fade
    };
  }

  function drawBaseNow(A) {
    var o = atlasOpts(A);
    E.drawBase(A.baseCtx, A.cssW, A.cssH, A.dpr, A.cam, o);
    E.drawLabels(A.baseCtx, A.cssW, A.cssH, A.dpr, A.cam, o);
  }

  function updateRing(A) {
    var F = A.pinnedClosure || A.hoverClosure;
    var el = A.ringEl; if (!el) return;
    if (!F) { el.hidden = true; return; }
    el.hidden = false;
    el.style.left = (NX[F.node] * A.cam.k + A.cam.x).toFixed(1) + 'px';
    el.style.top = (NY[F.node] * A.cam.k + A.cam.y).toFixed(1) + 'px';
  }

  function updateScale(A) {
    if (!A.scaleEl) return;
    clearTimeout(A.scaleT);
    A.scaleT = setTimeout(function () {
      var z = A.cam.k / A.fitK;
      A.scaleEl.textContent = Math.round(z * 100) + '%';
      if (A.btnOut) A.btnOut.disabled = z <= 1.001;
      if (A.btnIn) A.btnIn.disabled = z >= 63.99;
    }, 100);
  }

  // ------------------------------------------------------------------ tooltip
  function modulePathOf(idx) { return ROUTES[E.ROUTE_OF[idx]].modulePath; }

  function flowSVG(F) {
    var W = 310, H = 88, CX = 155, CY = 44;
    function layers(map) {
      var out = [], maxD = 0;
      map.forEach(function (d) { if (d > maxD) maxD = d; });
      maxD = Math.min(maxD, 3);
      for (var d = 1; d <= maxD; d++) out.push([]);
      map.forEach(function (d, idx) {
        if (d >= 1 && d <= maxD && out[d - 1].length < 8) out[d - 1].push(idx);
      });
      return out;
    }
    var bl = layers(F.before), al = layers(F.after);
    var depthMax = Math.max(bl.length, al.length, 1);
    var maxLen = 1;
    bl.concat(al).forEach(function (l) { if (l.length > maxLen) maxLen = l.length; });
    var sw = Math.max(1, Math.min(3, 26 / maxLen));
    var total = 0;
    bl.forEach(function (l) { total += l.length; });
    al.forEach(function (l) { total += l.length; });
    var dense = total > 90;
    var op = dense ? 0.31 : 0.68;
    var s = '<svg viewBox="0 0 ' + W + ' ' + H + '" role="img" aria-hidden="true">';
    function side(list, dir) {
      var str = '';
      for (var d = 0; d < list.length; d++) {
        var l = list[d], e2 = d + 1;
        var x = Math.round(CX + dir * e2 * 142 / depthMax);
        var len = l.length, ys = [];
        for (var j = 0; j < len; j++) {
          ys.push(CY + (j - (len - 1) / 2) * Math.min(28, 68 / Math.max(1, len - 1)));
        }
        for (j = 0; j < len; j++) {
          var y = ys[j].toFixed(1);
          var dpath = dir < 0
            ? 'M' + x + ' ' + y + ' C' + (x + 30) + ' ' + y + ' ' + (CX - 30) + ' ' + CY + ' ' + CX + ' ' + CY
            : 'M' + CX + ' ' + CY + ' C' + (CX + 30) + ' ' + CY + ' ' + (x - 30) + ' ' + y + ' ' + x + ' ' + y;
          str += '<path class="fl-edge ' + (dir < 0 ? 'fl-up' : 'fl-down') + '" d="' + dpath + '" stroke-width="' + (dense ? sw * 0.7 : sw) + '" opacity="' + op + '"/>';
        }
        for (j = 0; j < len; j++) {
          str += '<circle class="' + (dir < 0 ? 'fl-up' : 'fl-down') + '" cx="' + x + '" cy="' + ys[j].toFixed(1) + '" r="2.4" opacity="' + (dense ? 0.45 : 0.85) + '"/>';
        }
      }
      return str;
    }
    s += side(bl, -1) + side(al, 1);
    s += '<circle class="fl-bg" cx="' + CX + '" cy="' + CY + '" r="10"/>';
    s += '<circle class="fl-core" cx="' + CX + '" cy="' + CY + '" r="5"/>';
    if (!dense && total > 0) {
      var firstX = Math.round(CX + (bl.length ? -142 : 142) / depthMax);
      var rd = bl.length
        ? 'M' + firstX + ' ' + CY + ' C' + (firstX + 30) + ' ' + CY + ' ' + (CX - 30) + ' ' + CY + ' ' + CX + ' ' + CY
        : 'M' + CX + ' ' + CY + ' C' + (CX + 30) + ' ' + CY + ' ' + (firstX - 30) + ' ' + CY + ' ' + firstX + ' ' + CY;
      s += '<path class="atlas-runner ' + (bl.length ? 'fl-up' : 'fl-down') + '" d="' + rd + '" stroke-width="2.25"/>';
    }
    s += '</svg>';
    return s;
  }

  function tipSide(A) { return E.panelSide(A); }

  function updateTipText(A) {
    var el = A.tipTextEl; if (!el) return;
    if (A.pinned !== null && A.pinnedClosure) {
      el.textContent = T.tipFocused + fmt(A.pinnedClosure.nodes.size);
      el.dataset.active = '';
    } else if (A.hoverClosure) {
      el.textContent = T.tipHighlighted + fmt(A.hoverClosure.nodes.size);
      el.dataset.active = '';
    } else {
      el.textContent = T.tipDefault;
      delete el.dataset.active;
    }
  }

  function plainRelStatutes(F) {
    var P = E.PROGRESS && E.PROGRESS.byNode;
    if (!P) return [];
    var seen = {}, out = [];
    F.after.forEach(function (d, u) {
      var p = P[u]; if (!p) return;
      var k = p[0] + '|' + p[1];
      if (seen[k]) return;
      seen[k] = 1; out.push(p);
    });
    return out;
  }

  function plainTooltipHTML(A, F, idx) {
    var G = (window.EXPLAIN && window.EXPLAIN.glossary) || {};
    var g = G[NNAME[idx]] || null;
    var pst = E.PROGRESS && E.PROGRESS.byNode ? E.PROGRESS.byNode[idx] : null;
    var short = NNAME[idx].split('.').pop();
    var html = '';
    html += '<div class="atlas-tag">' + T.tags[NST[idx]] + '</div>';
    html += '<div class="atlas-name" title="' + esc(NNAME[idx]) + '">' + esc(short) + '</div>';
    if (g && g.desc) {
      var d = g.desc.length > 170 ? g.desc.slice(0, 170) + '…' : g.desc;
      html += '<p class="atlas-plain">' + esc(d) + '</p>';
      html += '<p class="atlas-src">' + T.sourcePrefix + esc(String(g.doc || '')) + '</p>';
    } else {
      html += '<div class="atlas-plain-empty">' + T.noDesc + '</div>';
    }
    if (pst) html += '<p class="atlas-statute">' + T.statuteLine(pst) + '</p>';
    var rel = plainRelStatutes(F).filter(function (p) { return !(pst && p[0] === pst[0] && p[1] === pst[1]); });
    var relTxt = rel.map(function (p) { return T.statuteRef(p); });
    if (relTxt.length) {
      var head = pst ? T.relHead : T.relHeadNoStatute;
      var more = relTxt.length > 3 ? T.relMore(relTxt.length) : '';
      html += '<p class="' + (pst ? 'atlas-plain-rel' : 'atlas-statute') + '">' + head + ' · ' + esc(relTxt.slice(0, 3).join(T.join) + more) + '</p>';
    }
    if (F.beforeItems.length + F.afterItems.length > 0) {
      html += '<div class="atlas-flow"><div class="atlas-flow-head"><span>' + T.flowHead[0] + ' <b>' + fmt(F.before.size) + '</b></span><span>' + T.flowHead[1] + '</span><span>' + T.flowHead[2] + ' <b>' + fmt(F.after.size) + '</b></span></div>' + flowSVG(F) + '</div>';
    } else {
      html += '<div class="atlas-no-path">' + T.noPath + '</div>';
    }
    html += '<div class="atlas-direct">' + T.direct(F.directIn, F.directOut) + '</div>';
    var mod = window.EXPLAIN && window.EXPLAIN.modules ? window.EXPLAIN.modules[NNAME[idx]] : null;
    html += '<div class="atlas-tech"><span>' + T.tech + '</span><code>' + esc(NNAME[idx]).replace(/\./g, '.<wbr>') + '</code>' + (mod
      ? '<span>' + T.leanModule + '</span><code>' + esc(mod).replace(/\./g, '.<wbr>') + '</code>'
      : '<span>' + T.atlasPath + '</span><code>' + esc(modulePathOf(idx)).replace(/\./g, '.<wbr>') + '</code>') + '</div>';
    html += '<div class="atlas-hover-hint">' + (A.pinned !== null ? T.hintPinned : T.hintNormal) + '</div>';
    return html;
  }

  function updateTooltip(A) {
    updateTipText(A);
    var F = A.pinnedClosure || A.hoverClosure;
    var el = A.tipEl; if (!el) return;
    if (!F) { el.hidden = true; return; }
    el.innerHTML = plainTooltipHTML(A, F, F.node);
    el.dataset.side = tipSide(A);
    el.hidden = false;
  }

  // ------------------------------------------------------------------ camera & focus
  function scheduleBase(A) {
    if (A.baseRaf) return;
    A.baseRaf = requestAnimationFrame(function () {
      A.baseRaf = 0;
      if (A.cssW < 10) return;
      drawBaseNow(A);
      E.drawPreviewNow(A);
      updateChips(A);
      updateRing(A);
      updateScale(A);
      updateTooltip(A);
    });
  }

  function afterCam(A) {
    A.hover = null; A.hoverClosure = null;
    scheduleBase(A);
    scheduleSpark(A);
  }

  function focusCam(A, F) {
    var w = A.cssW, h = A.cssH;
    var compact = w < 720 && (w < 400 || h > 320);
    var panel = Math.round(compact ? Math.min(282, h * 0.52) : Math.min(w * 0.49, 336, Math.max(240, w * 0.36)));
    var rw = compact ? w : w - panel - 20;
    var rh = compact ? h - panel : h;
    var x0 = NX[F.node], x1 = x0, y0 = NY[F.node], y1 = y0;
    F.nodes.forEach(function (u) {
      if (NX[u] < x0) x0 = NX[u];
      if (NX[u] > x1) x1 = NX[u];
      if (NY[u] < y0) y0 = NY[u];
      if (NY[u] > y1) y1 = NY[u];
    });
    var zx = (rw - Math.min(62, rw * 0.2)) / Math.max(1e-6, (x1 - x0) * A.fitK);
    var zy = (rh - Math.min(54, rh * 0.32)) / Math.max(1e-6, (y1 - y0) * A.fitK);
    var z = Math.max(1, Math.min(64, Math.min(compact ? 12 : 6, zx, zy)));
    var k = A.fitK * z;
    return { k: k, x: rw / 2 - (x0 + x1) / 2 * k, y: rh / 2 - (y0 + y1) / 2 * k };
  }

  function cancelCamTween(A) {
    if (A.camRaf) { cancelAnimationFrame(A.camRaf); A.camRaf = 0; }
  }

  function setCam(A, cam, animate) {
    cancelCamTween(A);
    if (!animate || !state.motion) { A.cam = cam; afterCam(A); return; }
    var cam0 = { k: A.cam.k, x: A.cam.x, y: A.cam.y }, t0 = 0;
    function step(t) {
      if (!t0) t0 = t;
      var p = Math.min(1, (t - t0) / 660);
      var e = p < 0.5 ? 4 * p * p * p : 1 - Math.pow(-2 * p + 2, 3) / 2;
      A.cam = { k: cam0.k + (cam.k - cam0.k) * e, x: cam0.x + (cam.x - cam0.x) * e, y: cam0.y + (cam.y - cam0.y) * e };
      scheduleBase(A);
      if (p < 1) A.camRaf = requestAnimationFrame(step);
      else { A.camRaf = 0; A.cam = cam; afterCam(A); }
    }
    A.camRaf = requestAnimationFrame(step);
  }

  function zoomTarget(A, z, mx, my) {
    z = Math.max(1, Math.min(64, z));
    var k = A.fitK * z;
    var wx = (mx - A.cam.x) / A.cam.k, wy = (my - A.cam.y) / A.cam.k;
    return { k: k, x: mx - wx * k, y: my - wy * k };
  }

  function zoomAt(A, z, mx, my) {
    cancelCamTween(A);
    A.cam = zoomTarget(A, z, mx, my);
    afterCam(A);
  }

  function flyToField(A, f) {
    cancelCamTween(A);
    var target = Math.min(A.cssW / (f.r * 2.7), A.cssH / (f.r * 2.7));
    target = Math.max(A.fitK, Math.min(A.fitK * 64, target));
    A.cam = { k: target, x: A.cssW / 2 - f.cx * target, y: A.cssH / 2 - f.cy * target };
    afterCam(A);
  }

  function hitNode(A, mx, my) {
    var wx = (mx - A.cam.x) / A.cam.k, wy = (my - A.cam.y) / A.cam.k;
    var rad = 10 / A.cam.k, bd = rad * rad, best = null;
    var scopeAud = A.scope === 'audited';
    var F = A.pinnedClosure;
    var allowed = F ? F.nodes : A.matches;
    for (var i = 0; i < N; i++) {
      if (scopeAud && NST[i] !== 0) continue;
      if (allowed && !allowed.has(i)) continue;
      var dx = NX[i] - wx, dy = NY[i] - wy, d = dx * dx + dy * dy;
      if (d <= bd) { bd = d; best = i; }
    }
    return best;
  }

  function redrawFocus(A) {
    drawBaseNow(A);
    E.drawPreviewNow(A);
    updateRing(A);
    updateTooltip(A);
    updateChips(A);
  }

  function pin(A, idx) {
    A.pinned = idx;
    A.pinnedClosure = E.closure(idx);
    A.hover = null; A.hoverClosure = null;
    redrawFocus(A);
    setCam(A, focusCam(A, A.pinnedClosure), true);
    scheduleSpark(A);
  }

  function unpin(A) {
    if (A.pinned === null) return;
    A.pinned = null; A.pinnedClosure = null;
    redrawFocus(A);
    setCam(A, fitCam(A.cssW, A.cssH), true);
    scheduleSpark(A);
  }

  function toggleStatus(A, st) {
    A.statuses[st] = !A.statuses[st];
    A.keyEls[st].setAttribute('aria-pressed', String(A.statuses[st]));
    A.matches = E.computeMatches({ scope: A.scope, q: A.q, statuses: A.statuses, linkedOnly: A.linkedOnly });
    A.hover = null; A.hoverClosure = null;
    drawBaseNow(A); E.drawPreviewNow(A); updateRing(A); updateTooltip(A); scheduleSpark(A);
  }

  // ------------------------------------------------------------------ particles
  function clearSparks(A) {
    if (!A.sparksCtx) return;
    A.sparksCtx.setTransform(1, 0, 0, 1, 0, 0);
    A.sparksCtx.clearRect(0, 0, A.sparks.width, A.sparks.height);
  }
  function frame(A, t) {
    A.raf = 0;
    if (!state.motion || !isVisible(A) || A.cssW < 10) return;
    if (t - A.lastSpark >= 1000 / 35) { A.lastSpark = t; E.drawSparks(A, t); }
    A.raf = requestAnimationFrame(function (tt) { frame(A, tt); });
  }
  function scheduleSpark(A) {
    if (A.raf) { cancelAnimationFrame(A.raf); A.raf = 0; }
    if (!state.motion || !isVisible(A)) { clearSparks(A); return; }
    if (!A.sparksCtx || A.cssW < 10) return;
    A.lastSpark = 0;
    A.raf = requestAnimationFrame(function (tt) { frame(A, tt); });
  }

  // ------------------------------------------------------------------ setters
  function syncScopeButtons() {
    document.querySelectorAll('button[data-scope]').forEach(function (b) {
      b.setAttribute('aria-pressed', String(b.dataset.scope === state.scope));
    });
  }

  function recompute(A) {
    A.matches = E.computeMatches({ scope: A.scope, q: A.q, statuses: A.statuses, linkedOnly: A.linkedOnly });
  }

  function setScope(v) {
    if (v !== 'all' && v !== 'audited' && v !== 'deep') return;
    state.scope = v;
    syncScopeButtons();
    var A = activeAtlas();
    if (!A) return;
    A.scope = v;
    var wasPinned = A.pinned !== null;
    cancelCamTween(A);
    A.pinned = null; A.pinnedClosure = null; A.hover = null; A.hoverClosure = null;
    if (wasPinned && A.cssW >= 10) A.cam = fitCam(A.cssW, A.cssH);
    recompute(A);
    updateCounts(A);
    if (A.cssW >= 10 && isVisible(A)) {
      drawBaseNow(A); E.drawPreviewNow(A); updateChips(A); updateRing(A); updateTooltip(A);
      scheduleSpark(A);
    } else if (isVisible(A)) {
      layout(A);
    }
  }

  function applyTheme(theme) {
    theme = theme === 'dark' ? 'dark' : 'light';
    if (theme === state.theme) return;
    state.theme = theme;
    Object.keys(atlases).forEach(function (k) {
      var A = atlases[k];
      A.pal = E.THEMES[theme].pal;
      if (A.cssW >= 10 && isVisible(A)) {
        drawBaseNow(A); E.drawPreviewNow(A); updateTooltip(A);
        scheduleSpark(A);
      }
    });
  }

  function setMotion(on) {
    state.motion = !!on;
    document.documentElement.setAttribute('data-motion', state.motion ? 'true' : 'false');
    Object.keys(atlases).forEach(function (k) {
      var A = atlases[k];
      if (state.motion) scheduleSpark(A);
      else { if (A.raf) { cancelAnimationFrame(A.raf); A.raf = 0; } clearSparks(A); }
    });
  }

  // ------------------------------------------------------------------ mount & wiring
  function mountInteractive(host, sec) {
    var root = host.querySelector('[data-atlas]');
    if (!root) return null;
    root.innerHTML = atlasShell();
    var A = baseAtlas(sec, root);
    A.panel = host.querySelector('[data-lawtab-panel="network"]') || sec;
    A.plotEl = root.querySelector('.atlas-plot');
    A.base = root.querySelector('[data-base]'); A.baseCtx = A.base.getContext('2d');
    A.pv = root.querySelector('[data-preview]'); A.pvCtx = A.pv.getContext('2d');
    A.sparks = root.querySelector('[data-sparks]'); A.sparksCtx = A.sparks.getContext('2d');
    A.ringEl = root.querySelector('[data-ring]');
    A.tipEl = root.querySelector('[data-tip]');
    A.scaleEl = root.querySelector('[data-scale]');
    A.tipTextEl = root.querySelector('.atlas-tip');
    A.btnOut = root.querySelector('[data-zoom="out"]');
    A.btnIn = root.querySelector('[data-zoom="in"]');
    A.qEl = host.querySelector('[data-q]');
    wireInteractive(A);
    return A;
  }

  function wireInteractive(A) {
    var base = A.base;
    base.addEventListener('wheel', function (ev) {
      ev.preventDefault();
      var r = base.getBoundingClientRect();
      var z = A.cam.k / A.fitK * Math.exp(-ev.deltaY * 0.0015);
      zoomAt(A, z, ev.clientX - r.left, ev.clientY - r.top);
    }, { passive: false });
    base.addEventListener('pointerdown', function (ev) {
      if (ev.button !== 0) return;
      cancelCamTween(A);
      A.drag = { x: ev.clientX, y: ev.clientY, cx: A.cam.x, cy: A.cam.y, moved: false };
      try { base.setPointerCapture(ev.pointerId); } catch (e) {}
    });
    base.addEventListener('pointermove', function (ev) {
      if (A.drag) {
        var dx = ev.clientX - A.drag.x, dy = ev.clientY - A.drag.y;
        if (!A.drag.moved && Math.abs(dx) + Math.abs(dy) > 4) { A.drag.moved = true; base.classList.add('grabbing'); }
        if (A.drag.moved) {
          A.cam = { k: A.cam.k, x: A.drag.cx + dx, y: A.drag.cy + dy };
          scheduleBase(A);
        }
        return;
      }
      if (A.pinned !== null) return;
      var r = base.getBoundingClientRect();
      var id = hitNode(A, ev.clientX - r.left, ev.clientY - r.top);
      if (id !== A.hover) {
        A.hover = id;
        A.hoverClosure = id === null ? null : E.closure(id);
        E.drawPreviewNow(A);
        updateRing(A); updateTooltip(A);
        base.style.cursor = id === null ? '' : 'pointer';
      }
    });
    base.addEventListener('pointerup', function (ev) {
      if (!A.drag) return;
      var moved = A.drag.moved; A.drag = null;
      base.classList.remove('grabbing');
      if (moved) return;
      var r = base.getBoundingClientRect();
      var id = hitNode(A, ev.clientX - r.left, ev.clientY - r.top);
      if (id !== null) {
        if (A.pinned === id) unpin(A); else pin(A, id);
      } else if (A.pinned !== null) unpin(A);
    });
    base.addEventListener('pointercancel', function () { A.drag = null; base.classList.remove('grabbing'); });
    base.addEventListener('pointerleave', function () {
      if (A.drag || A.pinned !== null) return;
      if (A.hover !== null) {
        A.hover = null; A.hoverClosure = null;
        E.drawPreviewNow(A); updateRing(A); updateTooltip(A);
        base.style.cursor = '';
      }
    });
    base.addEventListener('dblclick', function (ev) {
      ev.preventDefault();
      var r = base.getBoundingClientRect();
      var mx = ev.clientX - r.left, my = ev.clientY - r.top;
      var wx = (mx - A.cam.x) / A.cam.k, wy = (my - A.cam.y) / A.cam.k;
      var z = Math.max(1, Math.min(64, A.cam.k / A.fitK * 2.6));
      var k = A.fitK * z;
      cancelCamTween(A);
      setCam(A, { k: k, x: A.cssW / 2 - wx * k, y: A.cssH / 2 - wy * k }, true);
    });
    A.root.querySelectorAll('[data-tg]').forEach(function (b) {
      b.addEventListener('click', function () {
        var on = b.getAttribute('aria-pressed') !== 'true';
        b.setAttribute('aria-pressed', String(on));
        if (b.dataset.tg === 'linked') {
          A.linkedOnly = on;
          recompute(A);
        } else {
          A.edgesOn = on;
        }
        drawBaseNow(A); E.drawPreviewNow(A); updateTooltip(A); scheduleSpark(A);
      });
    });
    var zo = A.root.querySelector('[data-zoom="out"]');
    var zi = A.root.querySelector('[data-zoom="in"]');
    var zf = A.root.querySelector('[data-zoom="fit"]');
    if (zo) zo.addEventListener('click', function () { setCam(A, zoomTarget(A, A.cam.k / A.fitK / 1.8, A.cssW / 2, A.cssH / 2), true); });
    if (zi) zi.addEventListener('click', function () { setCam(A, zoomTarget(A, A.cam.k / A.fitK * 1.8, A.cssW / 2, A.cssH / 2), true); });
    if (zf) zf.addEventListener('click', function () { setCam(A, fitCam(A.cssW, A.cssH), true); });
    if (A.qEl) A.qEl.addEventListener('input', function () {
      A.q = A.qEl.value;
      recompute(A);
      A.hover = null; A.hoverClosure = null;
      drawBaseNow(A); E.drawPreviewNow(A); updateRing(A); updateTooltip(A); scheduleSpark(A);
    });
  }

  document.addEventListener('keydown', function (ev) {
    var A = activeAtlas();
    if (!A || !isVisible(A)) return;
    var tag = (ev.target && ev.target.tagName) || '';
    if (tag === 'INPUT' || tag === 'TEXTAREA') {
      if (ev.key === 'Escape' && ev.target === A.qEl) ev.target.blur();
      return;
    }
    if (ev.key === 'Escape') {
      if (A.pinned !== null) unpin(A);
      else if (A.hover !== null) {
        A.hover = null; A.hoverClosure = null;
        E.drawPreviewNow(A); updateRing(A); updateTooltip(A);
      } else if (A.cam.k / A.fitK > 1.01) {
        setCam(A, fitCam(A.cssW, A.cssH), true);
      }
    } else if (ev.key === '/' && A.qEl) {
      ev.preventDefault(); A.qEl.focus();
    } else if (ev.key === '+' || ev.key === '=') {
      setCam(A, zoomTarget(A, A.cam.k / A.fitK * 1.8, A.cssW / 2, A.cssH / 2), true);
    } else if (ev.key === '-') {
      setCam(A, zoomTarget(A, A.cam.k / A.fitK / 1.8, A.cssW / 2, A.cssH / 2), true);
    } else if (ev.key === '0') {
      setCam(A, fitCam(A.cssW, A.cssH), true);
    }
  });

  // ------------------------------------------------------------------ public API
  function activeAtlas() { return atlases.main || null; }
  function apiLayout() { var A = activeAtlas(); if (A) layout(A); }
  function apiPin(idx) {
    var A = activeAtlas();
    idx = Number(idx);
    if (!A || !isFinite(idx) || idx < 0 || idx >= N) return;
    if (A.cssW < 10) layout(A);
    if (A.cssW < 10) return;
    pin(A, idx);
  }
  function apiUnpin() { var A = activeAtlas(); if (A) unpin(A); }
  function showNode(idx) {
    var A = activeAtlas();
    if (!A) return;
    if (A.qEl && A.qEl.value) A.qEl.value = '';
    A.q = '';
    if (state.scope !== 'deep') {
      state.scope = 'deep';
      syncScopeButtons();
    }
    A.scope = 'deep';
    cancelCamTween(A);
    A.pinned = null; A.pinnedClosure = null; A.hover = null; A.hoverClosure = null;
    recompute(A);
    if (A.cssW < 10) layout(A);
    if (A.cssW < 10) return;
    A.cam = fitCam(A.cssW, A.cssH);
    drawBaseNow(A); E.drawPreviewNow(A); updateCounts(A); updateChips(A); updateRing(A); updateTooltip(A);
    var num = Number(idx);
    if (isFinite(num) && num >= 0 && num < N) pin(A, num);
    else scheduleSpark(A);
  }

  // ------------------------------------------------------------------ boot
  function boot() {
    var host = document.querySelector('[data-theorem-map]');
    if (!host || !host.querySelector('[data-atlas]')) return;
    var sec = host.querySelector('[data-lawtab-panel="network"]') || host;
    state.theme = siteTheme();
    setMotion(!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches));
    var A = mountInteractive(host, sec);
    if (!A) return;
    atlases.main = A;
    syncScopeButtons();
    document.querySelectorAll('button[data-scope]').forEach(function (b) {
      b.addEventListener('click', function () { setScope(b.dataset.scope); });
    });
    window.addEventListener('resize', function () {
      clearTimeout(A.resizeT);
      A.resizeT = setTimeout(function () { layout(A); }, 150);
    });
    if (window.MutationObserver) {
      new MutationObserver(function () { applyTheme(siteTheme()); })
        .observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
    }
    if (window.matchMedia) {
      var mq = window.matchMedia('(prefers-reduced-motion: reduce)');
      var onChange = function () { setMotion(!mq.matches); };
      if (mq.addEventListener) mq.addEventListener('change', onChange);
      else if (mq.addListener) mq.addListener(onChange);
    }
    if (window.ResizeObserver) {
      var roT = 0;
      new ResizeObserver(function () {
        clearTimeout(roT);
        roT = setTimeout(function () { layout(A); }, 120);
      }).observe(A.plotEl);
    }
    updateCounts(A);
    layout(A);
    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(function () {
        A.chipW = [];
        updateChips(A);
      });
    }
    window.__theoremMap = {
      state: state,
      atlas: A,
      atlases: atlases,
      setScope: setScope,
      layout: apiLayout,
      pin: apiPin,
      unpin: apiUnpin,
      showNode: showNode,
      closure: E.closure,
      computeMatches: E.computeMatches,
      engine: E
    };
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot);
  else boot();
})();
