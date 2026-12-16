/* theorem-map — by-statute browser for the 300 live statutes. */
(function () {
  'use strict';
  var X = window.EXPLAIN;
  if (!X) return;
  var EN = (document.documentElement.lang || '').toLowerCase().indexOf('en') === 0;
  var laws = X.laws || [];
  if (!laws.length) return;
  function fmt(n) { return Number(n).toLocaleString('en-US'); }
  function tn(n, one, many) { return Number(n) === 1 ? one : many; }
  var byId = {};
  laws.forEach(function (l) { byId[l.id] = l; });
  var depts = [];
  laws.forEach(function (l) { if (depts.indexOf(l.dept) < 0) depts.push(l.dept); });
  var DEPT_EN = {
    '宪法': 'Constitution',
    '宪法相关法': 'Constitutional',
    '民法商法': 'Civil & Commercial',
    '行政法': 'Administrative',
    '经济法': 'Economic',
    '社会法': 'Social',
    '生态环境法': 'Ecology & Environment',
    '刑法': 'Criminal',
    '诉讼与非诉讼程序法': 'Procedural'
  };
  var T = EN ? {
    all: 'All', showCount: function (vis, total, s) {
      return 'Showing ' + vis + ' / ' + total + ' laws · ' + s.lawsCovered + ' of ' + s.lawsTotal +
        ' live statutes have deep semantic models; ' + s.lawsUnmodeled + ' are placeholders · ' +
        fmt(s.articlesCovered) + ' / ' + fmt(s.articlesTotal) + ' articles modeled';
    },
    noModel: 'No deep model yet', modeledMeta: function (a, t) { return a + ' modeled ' + tn(a, 'article', 'articles') + ' · ' + t + ' ' + tn(t, 'theorem', 'theorems'); },
    unmodeledMeta: function (n) { return n + ' ' + tn(n, 'article', 'articles') + ' in total · 0 modeled'; },
    noMatch: 'No matching laws',
    shortLabel: 'Short title', effective: 'effective', notRecorded: 'not recorded',
    modeledCount: function (a, t) { return a + ' modeled ' + tn(a, 'article', 'articles') + ' / ' + t + ' ' + tn(t, 'theorem', 'theorems') + ' on this page'; },
    articleTotal: function (n) { return n + ' ' + tn(n, 'article', 'articles') + ' in total'; },
    unmodeledDetail: function (s) {
      return 'This law has no deep semantic model yet: there are no modeled articles, plain-language conclusions, or proof parts to show. ' +
        'The entry is kept as a progress placeholder; no statutory text or explanation is fabricated. ' +
        s.lawsCovered + ' of the ' + s.lawsTotal + ' live statutes currently have deep semantic models (' +
        fmt(s.articlesCovered) + ' / ' + fmt(s.articlesTotal) + ' articles).';
    },
    articleTabsLabel: 'Modeled articles',
    articleTab: function (n, t) { return 'Article ' + n + ' · ' + t + ' ' + tn(t, 'theorem', 'theorems'); },
    textLabel: 'Statutory text', sourceFile: 'Corpus source', textSha: 'Text SHA-256', sourceSha: 'Source file SHA-256',
    para: function (n) { return 'Para. ' + n; },
    textMissing: 'Article text missing from the embedded corpus (a release build should fail validation rather than show this).',
    provedTag: 'Proven theorem · axiom-audited', deepTag: 'Deep semantic modeling',
    descSource: 'Human-written · mapping doc ', noDesc: 'No plain-language description yet (mapping docs not yet covering this theorem)',
    usesPre: 'Uses', preCount: function (n) { return tn(n, ' prerequisite', ' prerequisites'); },
    citedBy: 'Cited by', citedCount: function (n) { return tn(n, ' conclusion', ' conclusions'); },
    leanModule: 'Lean module', atlasPath: 'Atlas path',
    parts: function (n) { return 'Proof parts · directly uses ' + n + ' concepts/theorems'; },
    seeNetwork: 'View in proof network →'
  } : {
    all: '全部', showCount: function (vis, total, s) {
      return '显示 ' + vis + ' / ' + total + ' 部 · 现行 ' + s.lawsTotal + ' 部中 ' + s.lawsCovered +
        ' 部已有深度语义模型，' + s.lawsUnmodeled + ' 部暂无（占位）· ' +
        fmt(s.articlesCovered) + ' / ' + fmt(s.articlesTotal) + ' 条法条已建模';
    },
    noModel: '暂无深度模型', modeledMeta: function (a, t) { return a + ' 条法条 · ' + t + ' 条定理'; },
    unmodeledMeta: function (n) { return '全法 ' + n + ' 条 · 已建模 0 条'; },
    noMatch: '没有匹配的法律',
    shortLabel: '简称', effective: '施行', notRecorded: '未注',
    modeledCount: function (a, t) { return '本页收录 ' + a + ' 条已建模法条 / ' + t + ' 条定理'; },
    articleTotal: function (n) { return '全法 ' + n + ' 条'; },
    unmodeledDetail: function (s) {
      return '该法目前暂无深度语义模型：没有可展示的已建模法条、白话结论或证明零件。这里保留法律条目作为进度占位，不编造原文与释义；现行 ' +
        s.lawsTotal + ' 部法律中目前 ' + s.lawsCovered + ' 部有深度语义模型（' +
        fmt(s.articlesCovered) + ' / ' + fmt(s.articlesTotal) + ' 条法条）。';
    },
    articleTabsLabel: '已建模法条',
    articleTab: function (n, t) { return '第 ' + n + ' 条 · ' + t + ' 定理'; },
    textLabel: '法条原文', sourceFile: '语料位置', textSha: '原文 SHA-256', sourceSha: '源文件 SHA-256',
    para: function (n) { return '第 ' + n + ' 款'; },
    textMissing: '本条原文缺失（正常发布构建应校验失败，不应出现此提示）。',
    provedTag: '已证明定理 · 通过公理审计', deepTag: '深度语义建模',
    descSource: '人工撰写 · 映射文档 ', noDesc: '暂无人工白话说明（映射文档尚未覆盖此定理；待补）',
    usesPre: '它用到 ', preCount: function (n) { return ' 个前提'; },
    citedBy: '被 ', citedCount: function (n) { return ' 条结论引用'; },
    leanModule: 'Lean 模块', atlasPath: '图谱路径',
    parts: function (n) { return '证明零件 · 直接用到 ' + n + ' 个概念/定理'; },
    seeNetwork: '在证明网络里看它 →'
  };

  function init() {
    var st = { dept: '', q: '', law: null, art: null };
  var els = {
    depts: document.querySelector('[data-lawdepts]'),
    list: document.querySelector('[data-lawlist]'),
    count: document.querySelector('[data-lawcount]'),
    detail: document.querySelector('[data-lawdetail]'),
    q: document.querySelector('[data-lawq]')
  };
  if (!els.depts || !els.list || !els.detail) return;

  function esc(s) {
    return String(s).replace(/[&<>"']/g, function (c) {
      return ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c];
    });
  }
  function thCount(l) {
    var n = 0;
    l.arts.forEach(function (a) { n += a.ths.length; });
    return n;
  }
  function deptLabel(d) { return EN ? (DEPT_EN[d] || d) : d; }
  var deptCounts = { '': laws.length };
  laws.forEach(function (l) { deptCounts[l.dept] = (deptCounts[l.dept] || 0) + 1; });

  function renderDepts() {
    var all = [''].concat(depts);
    els.depts.innerHTML = all.map(function (d) {
      var label = d ? deptLabel(d) : T.all;
      return '<button type="button" data-dept="' + esc(d) + '" aria-pressed="' + (d === st.dept) + '">' + esc(label) + ' ' + deptCounts[d] + '</button>';
    }).join('');
  }

  function renderList() {
    var q = st.q.trim().toLowerCase();
    var vis = laws.filter(function (l) {
      if (st.dept && l.dept !== st.dept) return false;
      if (q && (l.short + ' ' + l.title + ' ' + l.dept + ' ' + (l.deptEn || '')).toLowerCase().indexOf(q) < 0) return false;
      return true;
    });
    if (els.count) els.count.textContent = T.showCount(vis.length, laws.length, X.stats);
    els.list.innerHTML = vis.length ? vis.map(function (l) {
      return '<li><button type="button" class="lawitem' + (l.covered ? '' : ' unmodeled') + '" data-law="' + esc(l.id) + '" data-modeled="' + l.covered + '" aria-pressed="' + (l.id === st.law) + '">' +
        '<span class="li-short">' + esc(l.short) + (l.covered ? '' : '<span class="li-nomodel">' + T.noModel + '</span>') + '</span>' +
        '<span class="li-meta">' + esc(deptLabel(l.dept)) + ' · ' + (l.covered ? T.modeledMeta(l.arts.length, thCount(l)) : T.unmodeledMeta(l.articleCount)) + '</span>' +
        '</button></li>';
    }).join('') : '<li class="lawempty">' + T.noMatch + '</li>';
  }

  function renderDetail() {
    var law = byId[st.law];
    if (!law) return;
    if (!law.arts.length) {
      var hu = '<div class="lawd-head"><h3>' + esc(law.title) + '</h3>';
      hu += '<div class="lawd-meta">' + T.shortLabel + ' 《' + esc(law.short) + '》 · ' + esc(deptLabel(law.dept)) + ' · ' +
        T.articleTotal(law.articleCount) + ' · ' +
        T.effective + ' ' + esc(law.effective || T.notRecorded) + ' · ' +
        (EN ? '0 modeled articles / 0 theorems on this page' : '本页收录 0 条已建模法条 / 0 条定理') + '</div></div>';
      hu += '<div class="lawart-text"><div class="lawart-missing">' + T.unmodeledDetail(X.stats) + '</div></div>';
      els.detail.innerHTML = hu;
      return;
    }
    var art = null;
    for (var i = 0; i < law.arts.length; i++) {
      if (law.arts[i].n === st.art) { art = law.arts[i]; break; }
    }
    if (!art) { art = law.arts[0]; st.art = art.n; }
    var h = '';
    h += '<div class="lawd-head"><h3>' + esc(law.title) + '</h3>';
    h += '<div class="lawd-meta">' + T.shortLabel + ' 《' + esc(law.short) + '》 · ' + esc(deptLabel(law.dept)) + ' · ' +
      T.articleTotal(law.articleCount) + ' · ' +
      T.effective + ' ' + esc(law.effective || T.notRecorded) + ' · ' +
      T.modeledCount(law.arts.length, thCount(law)) + '</div></div>';
    h += '<div class="lawart-tabs" role="group" aria-label="' + T.articleTabsLabel + '">' + law.arts.map(function (a) {
      return '<button type="button" class="artbtn' + (a.n === art.n ? ' on' : '') + '" data-art="' + esc(a.n) + '" aria-pressed="' + (a.n === art.n) + '">' + T.articleTab(esc(a.n), a.ths.length) + '</button>';
    }).join('') + '</div>';
    var lt = X.lawText && X.lawText[law.id + ':' + art.n];
    h += '<div class="lawart-text">';
    if (lt) {
      h += '<div class="lawart-src"><strong>' + T.textLabel + ' · ' + esc(lt.header) + '</strong>' +
        '<span>' + T.sourceFile + ' <code>' + esc(lt.sourceFile) + ':' + esc(lt.sourceLine) + '</code></span>' +
        '<span>' + T.textSha + ' <code>' + esc(lt.textSha256) + '</code></span>' +
        '<span>' + T.sourceSha + ' <code>' + esc(lt.sourceSha256) + '</code></span></div>';
      lt.paragraphs.forEach(function (p) {
        h += '<p><span class="pnum">' + esc(T.para(p.no)) + '</span>' + esc(p.text) + '</p>';
        if (p.items && p.items.length) {
          h += '<ul class="lawart-items">' + p.items.map(function (it) { return '<li>' + esc(it) + '</li>'; }).join('') + '</ul>';
        }
      });
    } else {
      h += '<div class="lawart-missing">' + T.textMissing + '</div>';
    }
    h += '</div>';
    var api = window.__theoremMap;
    var E = api && api.engine ? api.engine : null;
    h += '<div class="th-list">';
    art.ths.forEach(function (t) {
      var g = X.glossary[t.name] || null;
      var idx = t.idx;
      var deps = [];
      var F = api && api.closure ? api.closure(idx) : { before: { size: 0 }, after: { size: 0 } };
      var mod = (X.modules && X.modules[t.name]) || '';
      var modCov = !!mod;
      if (E && E.IN_E) {
        E.IN_E[idx].forEach(function (e) {
          var p = E.EA[e];
          if (deps.indexOf(p) < 0) deps.push(p);
        });
        if (!mod) {
          var ri = E.ROUTE_OF ? E.ROUTE_OF[idx] : -1;
          if (E.ROUTES && E.ROUTES[ri]) mod = E.ROUTES[ri].modulePath;
        }
      }
      h += '<article class="th-card" data-th="' + esc(t.short) + '" data-idx="' + idx + '">';
      h += '<div class="th-head"><h4 class="th-title">' + esc(t.short) + '</h4><span class="th-id">' + esc(t.name) + '</span></div>';
      h += '<div class="th-tags"><span class="th-tag proved">' + T.provedTag + '</span><span class="th-tag">' + T.deepTag + '</span></div>';
      if (g && g.desc) {
        h += '<p class="th-desc">' + esc(g.desc) + '</p>';
        h += '<p class="th-src">' + T.descSource + esc(String(g.doc || '')) + '</p>';
      } else {
        h += '<div class="th-empty">' + T.noDesc + '</div>';
      }
      var modLabel = mod ? (modCov ? T.leanModule : T.atlasPath) + ' <code>' + esc(mod) + '</code>' : '';
      h += '<div class="th-meta">' + (EN
        ? '<span>' + T.usesPre + ' <b>' + F.before.size + '</b>' + T.preCount(F.before.size) + '</span><span>' + T.citedBy + ' <b>' + F.after.size + '</b>' + T.citedCount(F.after.size) + '</span>'
        : '<span>' + T.usesPre + '<b>' + F.before.size + '</b>' + T.preCount(F.before.size) + '</span><span>' + T.citedBy + '<b>' + F.after.size + '</b>' + T.citedCount(F.after.size) + '</span>') +
        (modLabel ? '<span>' + modLabel + '</span>' : '') + '</div>';
      var parts = deps.map(function (p) {
        var nm = E ? E.NNAME[p] : '';
        var label = nm.split('.').pop();
        var stt = E ? E.NST[p] : 1;
        return '<li class="part-chip" title="' + esc(nm) + '"><i class="dot s' + stt + '"></i>' + esc(label) + '</li>';
      }).join('');
      h += '<details class="th-parts"' + (art.ths.length === 1 ? ' open' : '') + '><summary>' + T.parts(deps.length) + '</summary><ul class="th-parts-ul">' + parts + '</ul></details>';
      h += '<div class="th-actions"><button type="button" data-see-network="' + idx + '">' + T.seeNetwork + '</button></div>';
      h += '</article>';
    });
    h += '</div>';
    els.detail.innerHTML = h;
  }

  function selectLaw(id) {
    if (!byId[id]) return;
    st.law = id;
    var l = byId[id];
    if (!l.arts.length) { st.art = null; renderList(); renderDetail(); return; }
    var has = function (n) { return l.arts.some(function (a) { return a.n === n; }); };
    if (id === 'cn_03_001' && has('962')) st.art = '962';
    else if (!st.art || !has(st.art)) st.art = l.arts[0].n;
    renderList();
    renderDetail();
  }

  function setTab(name) {
    document.querySelectorAll('button[data-lawtab]').forEach(function (b) {
      b.setAttribute('aria-pressed', String(b.dataset.lawtab === name));
    });
    document.querySelectorAll('[data-lawtab-panel]').forEach(function (p) {
      p.hidden = p.dataset.lawtabPanel !== name;
    });
    if (name === 'network' && window.__theoremMap) window.__theoremMap.layout();
  }

  function showNetwork(idx) {
    setTab('network');
    var api = window.__theoremMap;
    if (!api) return;
    api.showNode(idx);
    var atlasEl = document.querySelector('[data-atlas]');
    if (atlasEl && atlasEl.scrollIntoView) atlasEl.scrollIntoView({ block: 'center' });
  }

  els.depts.addEventListener('click', function (ev) {
    var b = ev.target.closest('[data-dept]');
    if (!b) return;
    st.dept = b.dataset.dept;
    els.depts.querySelectorAll('[data-dept]').forEach(function (x) {
      x.setAttribute('aria-pressed', String(x.dataset.dept === st.dept));
    });
    renderList();
  });
  els.list.addEventListener('click', function (ev) {
    var b = ev.target.closest('[data-law]');
    if (b) selectLaw(b.dataset.law);
  });
  els.detail.addEventListener('click', function (ev) {
    var ab = ev.target.closest('[data-art]');
    if (ab) { st.art = ab.dataset.art; renderDetail(); return; }
    var sn = ev.target.closest('[data-see-network]');
    if (sn) showNetwork(parseInt(sn.dataset.seeNetwork, 10));
  });
  if (els.q) els.q.addEventListener('input', function () { st.q = els.q.value; renderList(); });
  document.querySelectorAll('button[data-lawtab]').forEach(function (b) {
    b.addEventListener('click', function () { setTab(b.dataset.lawtab); });
  });

  renderDepts();
  if (byId['cn_03_001']) selectLaw('cn_03_001');
  else selectLaw(laws[0].id);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
