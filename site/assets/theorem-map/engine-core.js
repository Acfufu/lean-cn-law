/* theorem-map engine — core: data prep, palettes, drawing. */
(function () {
  'use strict';
  var MAP = window.MAP;
  var META = MAP.meta;
  var FL = MAP.fields, RL = MAP.routes, NL = MAP.nodes, EL = MAP.edges;
  var N = NL.length, E = EL.length, WW = META.world[0], WH = META.world[1];
  var TAU = Math.PI * 2;
  var FONT = 'system-ui,-apple-system,"PingFang SC","Noto Sans SC",sans-serif';
  var EN = (document.documentElement.lang || '').toLowerCase().indexOf('en') === 0;
  var PILL_USES = EN ? 'uses' : '用到';
  var PILL_CITED = EN ? 'cited by' : '引用';

  var FIELD_LABELS_EN = {
    civil: 'Civil & Commercial', social: 'Social', economic: 'Economic',
    procedural: 'Procedural', administrative: 'Administrative', infra: 'Infrastructure',
    constitutional: 'Constitutional-related', criminal: 'Criminal',
    ecology: 'Ecology & Environment', constitution: 'Constitution'
  };
  var FIELDS = FL.map(function (f) {
    return {
      id: f[0], pkey: f[1], label: EN ? (FIELD_LABELS_EN[f[0]] || f[1]) : f[1],
      count: f[2], audited: f[3], cx: f[4], cy: f[5], r: f[6], labelY: f[7]
    };
  });
  var ROUTES = RL.map(function (r) {
    var name = r[1], title = r[2];
    var mod = 'CnLaw.Semantics.' + name;
    if (name.slice(-(title.length + 1)) !== '.' + title) mod += '.' + title;
    return { f: r[0], name: name, title: title, cx: r[3], cy: r[4], r: r[5], start: r[6], n: r[7], modulePath: mod };
  });

  // ---- modeling-progress payload (progress-data.js) ----
  var PROGRESS = window.PROGRESS || null;
  var FIELD_PROG = PROGRESS ? FIELDS.map(function (f) {
    var p = PROGRESS.fields && PROGRESS.fields[f.pkey];
    return p ? { law: p.laws / (p.lawsTotal || 1), art: p.articles / (p.articlesTotal || 1), raw: p } : null;
  }) : null;
  var DEEP = null;
  if (PROGRESS && PROGRESS.byNode) {
    DEEP = new Set();
    for (var dn in PROGRESS.byNode) DEEP.add(+dn);
  }

  // ---- node arrays (flat, route order) ----
  var NX = new Float64Array(N), NY = new Float64Array(N), NSZ = new Float64Array(N);
  var NST = new Uint8Array(N), NNAME = new Array(N);
  var ROUTE_OF = new Int32Array(N), FIELD_OF = new Int32Array(N);
  var ROUTE_AUD = new Int32Array(ROUTES.length);
  var i, e, a, b;
  for (i = 0; i < N; i++) {
    NX[i] = NL[i][0]; NY[i] = NL[i][1]; NSZ[i] = NL[i][2]; NST[i] = NL[i][3]; NNAME[i] = NL[i][4];
  }
  (function () {
    var r = 0;
    for (i = 0; i < N; i++) {
      while (r + 1 < ROUTES.length && i >= ROUTES[r].start + ROUTES[r].n) r++;
      ROUTE_OF[i] = r;
      FIELD_OF[i] = ROUTES[r].f;
      if (NST[i] === 0) ROUTE_AUD[r]++;
    }
  })();

  // ---- edge arrays + adjacency ----
  var EA = new Int32Array(E), EB = new Int32Array(E);
  var ECX = new Float64Array(E), ECY = new Float64Array(E), ELEN = new Float64Array(E);
  var IN_E = new Array(N), OUT_E = new Array(N);
  for (i = 0; i < N; i++) { IN_E[i] = []; OUT_E[i] = []; }
  for (e = 0; e < E; e++) {
    a = EL[e][0]; b = EL[e][1];
    EA[e] = a; EB[e] = b;
    var dx = NX[b] - NX[a], dy = NY[b] - NY[a];
    var bow = 0.055 + ((e * 13) % 9) * 0.008;
    ECX[e] = (NX[a] + NX[b]) / 2 - dy * bow;
    ECY[e] = (NY[a] + NY[b]) / 2 + dx * bow;
    ELEN[e] = Math.sqrt(dx * dx + dy * dy);
    OUT_E[a].push(e); IN_E[b].push(e);
  }
  var DEG = new Int32Array(N), DEG_AUD = new Int32Array(N);
  var EDGES_AUD = [];
  for (e = 0; e < E; e++) {
    a = EA[e]; b = EB[e];
    DEG[a]++; DEG[b]++;
    if (NST[a] === 0 && NST[b] === 0) { DEG_AUD[a]++; DEG_AUD[b]++; EDGES_AUD.push(e); }
  }
  var CROSS = [];
  for (e = 0; e < E; e++) if (FIELD_OF[EA[e]] !== FIELD_OF[EB[e]]) CROSS.push(e);

  var CNT = [0, 0, 0];
  for (i = 0; i < N; i++) CNT[NST[i]]++;
  var LINKED_ALL = 0, LINKED_AUD = 0;
  for (i = 0; i < N; i++) { if (DEG[i] > 0) LINKED_ALL++; if (DEG_AUD[i] > 0) LINKED_AUD++; }

  // ---- palettes (canvas colours; CSS tokens live in theorem-map.css) ----
  var THEMES = {
    light: {
      pageDark: false,
      pal: {
        proved: '#1854C0', rest: '#A06A12', external: '#1E9FB5',
        upstream: '#175F85', downstream: '#855210',
        ink: '#181830', muted: '#526188', edge: '#1854C0',
        focus: '#974706', glow: '#D19139',
        wash: '#f4f8fd', paper: '#ffffff', panel: '#ffffff', panelLine: '#96b0dc'
      }
    },
    dark: {
      pageDark: true,
      pal: {
        proved: '#5B8DEF', rest: '#DFBD7E', external: '#24B4CC',
        upstream: '#71E9FF', downstream: '#FFC16A',
        ink: '#EFF5FF', muted: '#8FA7D4', edge: '#5B8DEF',
        focus: '#FFF3CA', glow: '#FFF1A6',
        wash: '#0e1830', paper: '#101a38', panel: '#101a3a', panelLine: '#3a4c7a'
      }
    }
  };

  function hexA(hex, alpha) {
    var h = hex.charAt(0) === '#' ? hex.slice(1) : hex;
    var n = parseInt(h, 16);
    return 'rgba(' + ((n >> 16) & 255) + ',' + ((n >> 8) & 255) + ',' + (n & 255) + ',' + alpha + ')';
  }
  function radial(ctx, x, y, r, color, alpha) {
    if (r <= 0.01 || alpha <= 0.002) return;
    var g = ctx.createRadialGradient(x, y, 0, x, y, r);
    g.addColorStop(0, hexA(color, alpha));
    g.addColorStop(1, hexA(color, 0));
    ctx.globalAlpha = 1;
    ctx.fillStyle = g;
    ctx.fillRect(x - r, y - r, r * 2, r * 2);
  }
  var sprites = {};
  function glowSprite(color) {
    var s = sprites[color];
    if (s) return s;
    s = document.createElement('canvas'); s.width = s.height = 40;
    var c = s.getContext('2d');
    var g = c.createRadialGradient(20, 20, 0, 20, 20, 20);
    g.addColorStop(0, hexA(color, 1));
    g.addColorStop(0.45, hexA(color, 0.42));
    g.addColorStop(1, hexA(color, 0));
    c.fillStyle = g; c.fillRect(0, 0, 40, 40);
    sprites[color] = s;
    return s;
  }
  function glide(ctx, x, y, r, color, alpha) {
    if (r <= 0.02 || alpha <= 0.002) return;
    var prev = ctx.globalAlpha;
    ctx.globalAlpha = alpha;
    ctx.drawImage(glowSprite(color), x - r, y - r, r * 2, r * 2);
    ctx.globalAlpha = prev;
  }

  // ---- closure (upstream premises BFS + downstream references BFS) ----
  var closureCache = new Map();
  function closure(idx) {
    var hit = closureCache.get(idx);
    if (hit) return hit;
    var before = new Map(), after = new Map();
    var q = [idx], qd = [0], h, j, u, du, list;
    for (h = 0; h < q.length; h++) {
      u = q[h]; du = qd[h];
      list = IN_E[u];
      for (j = 0; j < list.length; j++) {
        var p = EA[list[j]];
        if (p !== idx && !before.has(p)) { before.set(p, du + 1); q.push(p); qd.push(du + 1); }
      }
    }
    q = [idx]; qd = [0];
    for (h = 0; h < q.length; h++) {
      u = q[h]; du = qd[h];
      list = OUT_E[u];
      for (j = 0; j < list.length; j++) {
        var c = EB[list[j]];
        if (c !== idx && !after.has(c)) { after.set(c, du + 1); q.push(c); qd.push(du + 1); }
      }
    }
    var nodes = new Set();
    nodes.add(idx);
    before.forEach(function (d, n2) { nodes.add(n2); });
    after.forEach(function (d, n2) { nodes.add(n2); });
    function bd(x) { return x === idx ? 0 : before.get(x); }
    function ad(x) { return x === idx ? 0 : after.get(x); }
    var beforeItems = [], afterItems = [];
    nodes.forEach(function (uu) {
      var k;
      list = IN_E[uu];
      for (k = 0; k < list.length; k++) {
        var e1 = list[k], a1 = EA[e1];
        if (!nodes.has(a1)) continue;
        var dbt = bd(uu), dab = bd(a1);
        if (dbt !== undefined && dab !== undefined && dab > dbt) beforeItems.push([e1, dbt]);
      }
      list = OUT_E[uu];
      for (k = 0; k < list.length; k++) {
        var e2 = list[k], b1 = EB[e2];
        if (!nodes.has(b1)) continue;
        var dat = ad(uu), dab2 = ad(b1);
        if (dat !== undefined && dab2 !== undefined && dab2 > dat) afterItems.push([e2, dat]);
      }
    });
    var res = {
      node: idx, before: before, after: after, nodes: nodes,
      beforeItems: beforeItems, afterItems: afterItems,
      directIn: IN_E[idx].length, directOut: OUT_E[idx].length
    };
    if (closureCache.size > 80) closureCache.clear();
    closureCache.set(idx, res);
    return res;
  }

  // st: { scope, q, statuses:[s0,s1,s2], linkedOnly }
  function computeMatches(st) {
    var q = (st.q || '').trim().toLowerCase();
    var s0 = st.statuses[0], s1 = st.statuses[1], s2 = st.statuses[2];
    var aud = st.scope === 'audited';
    var deep = st.scope === 'deep';
    if (!q && s0 && s1 && s2 && !st.linkedOnly && !deep) return null;
    var set = new Set();
    for (var i2 = 0; i2 < N; i2++) {
      if (deep && (!DEEP || !DEEP.has(i2))) continue;
      var s = NST[i2];
      if (aud && s !== 0) continue;
      if (s === 0 && !s0) continue;
      if (s === 1 && !s1) continue;
      if (s === 2 && !s2) continue;
      if (st.linkedOnly && (aud ? DEG_AUD[i2] : DEG[i2]) <= 0) continue;
      if (q) {
        var nm = NNAME[i2].toLowerCase();
        if (nm.indexOf(q) < 0 && ROUTES[ROUTE_OF[i2]].modulePath.toLowerCase().indexOf(q) < 0) continue;
      }
      set.add(i2);
    }
    return set;
  }

  function ringArc(ctx, fd, rad, frac, wpx, alpha, color, k, trackA) {
    ctx.strokeStyle = color;
    ctx.lineWidth = wpx / k;
    ctx.globalAlpha = trackA == null ? 0.2 : trackA;
    ctx.beginPath(); ctx.arc(fd.cx, fd.cy, rad, 0, TAU); ctx.stroke();
    if (frac <= 0) return;
    ctx.globalAlpha = alpha;
    ctx.beginPath();
    ctx.arc(fd.cx, fd.cy, rad, -Math.PI / 2, -Math.PI / 2 + TAU * Math.min(1, frac));
    ctx.stroke();
  }

  // ---- base layer (field discs → route glows → edges → nodes → pinned focus) ----
  function drawBase(ctx, cssW, cssH, dpr, cam, o) {
    var pal = o.pal, k = cam.k, z = k / o.fitK, F = o.focus;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, cssW, cssH);
    ctx.save();
    ctx.translate(cam.x, cam.y);
    ctx.scale(k, k);
    var v = F ? F.nodes : o.matches;
    var scopeAud = !!o.scopeAud;
    var i, e, na, nb;

    if (z < 3) {
      for (i = 0; i < FIELDS.length; i++) {
        var fd = FIELDS[i];
        radial(ctx, fd.cx, fd.cy, fd.r * 1.4, pal.proved, 0.105);
      }
      for (i = 0; i < FIELDS.length; i++) {
        fd = FIELDS[i];
        ctx.strokeStyle = pal.proved;
        ctx.globalAlpha = 0.27; ctx.lineWidth = 0.72 / k; ctx.setLineDash([2 / k, 6 / k]);
        ctx.beginPath(); ctx.arc(fd.cx, fd.cy, fd.r * 1.035, 0, TAU); ctx.stroke();
        ctx.setLineDash([]); ctx.globalAlpha = 0.14;
        ctx.beginPath(); ctx.arc(fd.cx, fd.cy, fd.r * 1.12, -0.4, 3.8); ctx.stroke();
      }
      ctx.globalAlpha = 1;
      if (o.ring && FIELD_PROG) {
        var rm = o.ringMode || 'both';
        var rf = o.ringFade == null ? 1 : o.ringFade;
        var soft = !!o.ringSoft;
        for (i = 0; i < FIELDS.length; i++) {
          var pf = FIELD_PROG[i], fdg = FIELDS[i];
          if (!pf) continue;
          if (rm !== 'article' && pf.raw.lawsTotal) {
            if (soft) ringArc(ctx, fdg, fdg.r * 1.035, pf.law, 2.0, 0.5 * rf, pal.proved, k, 0.14 * rf);
            else ringArc(ctx, fdg, fdg.r * 1.035, pf.law, 3.4, 0.92 * rf, pal.proved, k, 0.2 * rf);
          }
          if (rm !== 'law' && pf.raw.articlesTotal) ringArc(ctx, fdg, fdg.r * 1.105, pf.art, 2.0, 0.85 * rf, pal.rest, k, 0.2 * rf);
        }
        ctx.globalAlpha = 1;
      }
    }

    for (i = 0; i < ROUTES.length; i++) {
      var rt = ROUTES[i];
      if (rt.n < 6) continue;
      if (!onScreen(rt.cx, rt.cy)) continue;
      radial(ctx, rt.cx, rt.cy, rt.r * 1.6, pal.proved, (v || z > 5) ? 0.026 : 0.13);
    }

    if (o.edgesOn) {
      ctx.strokeStyle = pal.edge;
      ctx.lineWidth = 0.65 / k;
      ctx.globalAlpha = v ? 0.022 : Math.min(0.135, 0.044 * Math.sqrt(z));
      ctx.beginPath();
      if (scopeAud) {
        for (var ai = 0; ai < EDGES_AUD.length; ai++) {
          e = EDGES_AUD[ai];
          na = EA[e]; nb = EB[e];
          if (offBoth(NX[na], NY[na], NX[nb], NY[nb])) continue;
          ctx.moveTo(NX[na], NY[na]);
          ctx.quadraticCurveTo(ECX[e], ECY[e], NX[nb], NY[nb]);
        }
      } else {
        for (e = 0; e < E; e++) {
          na = EA[e]; nb = EB[e];
          if (offBoth(NX[na], NY[na], NX[nb], NY[nb])) continue;
          ctx.moveTo(NX[na], NY[na]);
          ctx.quadraticCurveTo(ECX[e], ECY[e], NX[nb], NY[nb]);
        }
      }
      ctx.stroke();
      ctx.globalAlpha = 1;
    }

    if (!v && z < 2.8 && o.edgesOn) {
      var step = Math.max(1, Math.ceil(CROSS.length / (cssW < 720 ? 14 : 38)));
      ctx.lineWidth = 0.83 / k;
      for (var pass = 0; pass < 2; pass++) {
        ctx.strokeStyle = pass === 0 ? pal.proved : pal.rest;
        ctx.globalAlpha = 0.25;
        ctx.beginPath();
        for (i = 0; i < CROSS.length; i += step) {
          var rIdx = (i / step) | 0;
          if (((rIdx % 3) === 0) !== (pass === 1)) continue;
          e = CROSS[i]; na = EA[e]; nb = EB[e];
          if (scopeAud && (NST[na] !== 0 || NST[nb] !== 0)) continue;
          ctx.moveTo(NX[na], NY[na]);
          ctx.quadraticCurveTo(ECX[e], ECY[e], NX[nb], NY[nb]);
        }
        ctx.stroke();
      }
      ctx.globalAlpha = 1;
    }

    // nodes: Path2D buckets keyed by (state, alpha)
    var bmap = {};
    var ringPaths = ((v && v.size < 48) || z > 4) ? [new Path2D(), new Path2D(), new Path2D()] : null;
    var pw = Math.pow(z, 0.78);
    for (i = 0; i < N; i++) {
      var s = NST[i];
      if (scopeAud && s !== 0) continue;
      var sx = NX[i] * k + cam.x, sy = NY[i] * k + cam.y;
      if (sx < -20 || sx > cssW + 20 || sy < -20 || sy > cssH + 20) continue;
      var linked = (scopeAud ? DEG_AUD[i] : DEG[i]) > 0;
      var n = !v || v.has(i);
      var col = s === 0 ? pal.proved : s === 1 ? pal.external : pal.rest;
      var iso = !v && !linked;
      var isoSize = z < 2 ? 0.76 : 0.93;
      var isoOp = z < 2 ? 0.58 : 0.78;
      var c = Math.min(5.8, NSZ[i] * pw * (iso ? isoSize : 1)) / k;
      if (v && n && v.size < 160) c = Math.max(c, (F ? 2.7 : 2.25) / k);
      if ((DEG[i] >= 6 && z < 8) || (v && v.size < 120)) {
        glide(ctx, NX[i], NY[i], c * 5, col, F ? 0.45 : 0.25);
      }
      var alpha = n ? (iso ? isoOp : (s === 0 ? 0.93 : 1)) : 0.085;
      var key = s + '|' + alpha;
      var bk = bmap[key];
      if (!bk) bk = bmap[key] = { s: s, alpha: alpha, p: new Path2D() };
      bk.p.moveTo(NX[i] + c, NY[i]);
      bk.p.arc(NX[i], NY[i], c, 0, TAU);
      if (ringPaths) {
        ringPaths[s].moveTo(NX[i] + c + 2 / k, NY[i]);
        ringPaths[s].arc(NX[i], NY[i], c + 2 / k, 0, TAU);
      }
    }
    ctx.globalAlpha = 1;
    for (var bkey in bmap) {
      var bkt = bmap[bkey];
      ctx.globalAlpha = bkt.alpha;
      ctx.fillStyle = bkt.s === 0 ? pal.proved : bkt.s === 1 ? pal.external : pal.rest;
      ctx.fill(bkt.p);
    }
    if (ringPaths) {
      ctx.lineWidth = 0.75 / k;
      for (var sIdx = 0; sIdx < 3; sIdx++) {
        ctx.globalAlpha = 0.65;
        ctx.strokeStyle = sIdx === 0 ? pal.proved : sIdx === 1 ? pal.external : pal.rest;
        ctx.stroke(ringPaths[sIdx]);
      }
    }
    ctx.globalAlpha = 1;

    if (F) {
      var fx = NX[F.node], fy = NY[F.node];
      radial(ctx, fx, fy, 30 / k, pal.glow, 0.44);
      ctx.strokeStyle = pal.focus; ctx.lineWidth = 1.5 / k; ctx.globalAlpha = 1;
      ctx.beginPath(); ctx.arc(fx, fy, 12 / k, 0, TAU); ctx.stroke();
      ctx.globalAlpha = 0.5; ctx.lineWidth = 1 / k;
      ctx.beginPath(); ctx.arc(fx, fy, 17 / k, -0.55, 0.55); ctx.stroke();
      ctx.beginPath(); ctx.arc(fx, fy, 17 / k, Math.PI - 0.55, Math.PI + 0.55); ctx.stroke();
      ctx.globalAlpha = 1;
      drawFocusOnBase(ctx, F, k, pal);
    }

    ctx.restore();

    function onScreen(x, y) {
      var px = x * k + cam.x, py = y * k + cam.y;
      return px >= -20 && px <= cssW + 20 && py >= -20 && py <= cssH + 20;
    }
    function offBoth(x1, y1, x2, y2) {
      var s1 = x1 * k + cam.x, s2 = x2 * k + cam.x;
      var t1 = y1 * k + cam.y, t2 = y2 * k + cam.y;
      return (s1 < -20 && s2 < -20) || (s1 > cssW + 20 && s2 > cssW + 20) ||
             (t1 < -20 && t2 < -20) || (t1 > cssH + 20 && t2 > cssH + 20);
    }
  }

  function drawFocusOnBase(ctx, F, k, pal) {
    ctx.lineCap = 'round';
    for (var pass = 0; pass < 2; pass++) {
      ctx.strokeStyle = pass === 0 ? pal.upstream : pal.downstream;
      var items = pass === 0 ? F.beforeItems : F.afterItems;
      for (var kind = 0; kind < 2; kind++) {
        ctx.lineWidth = (kind === 0 ? 2.25 : 1.35) / k;
        ctx.globalAlpha = kind === 0 ? 0.97 : 0.62;
        ctx.beginPath();
        var any = false;
        for (var i = 0; i < items.length; i++) {
          if ((items[i][1] === 0) !== (kind === 0)) continue;
          var e = items[i][0];
          ctx.moveTo(NX[EA[e]], NY[EA[e]]);
          ctx.quadraticCurveTo(ECX[e], ECY[e], NX[EB[e]], NY[EB[e]]);
          any = true;
        }
        if (any) ctx.stroke();
      }
    }
    ctx.globalAlpha = 1;
  }

  // ---- labels (screen space; replicates goldbach Vd) ----
  function routeHasMatch(r, set) {
    for (var i = r.start; i < r.start + r.n; i++) if (set.has(i)) return true;
    return false;
  }
  function drawLabels(ctx, cssW, cssH, dpr, cam, o) {
    var k = cam.k, z = k / o.fitK, pal = o.pal, F = o.focus;
    if (z < 1.01 && !F) return;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.textBaseline = 'middle';
    ctx.lineJoin = 'round';
    var i, x, y, text, w, box, j;
    if (z < 7 && !F) {
      var cands = [];
      for (i = 0; i < ROUTES.length; i++) {
        var r = ROUTES[i];
        if (r.r * k < 26) continue;
        if (o.scopeAud && ROUTE_AUD[i] === 0) continue;
        if (o.matches && !routeHasMatch(r, o.matches)) continue;
        x = r.cx * k + cam.x; y = r.cy * k + cam.y;
        if (x < -40 || x > cssW + 40 || y < -20 || y > cssH + 20) continue;
        cands.push(r);
      }
      cands.sort(function (p, q) { return q.r - p.r; });
      var max = Math.max(5, Math.round(cssW / 78));
      var placed = [];
      ctx.font = '550 13px ' + FONT;
      for (i = 0; i < cands.length && placed.length < max; i++) {
        r = cands[i];
        text = r.title;
        x = r.cx * k + cam.x; y = r.cy * k + cam.y;
        w = ctx.measureText(text).width;
        box = [x - w / 2, y - 13, x + w / 2, y + 13];
        if (box[0] < 2 || box[2] > cssW - 2 || box[1] < 2 || box[3] > cssH - 2) continue;
        var clash = false;
        for (j = 0; j < placed.length; j++) {
          var p = placed[j];
          if (box[0] < p[2] + 6 && box[2] > p[0] - 6 && box[1] < p[3] + 4 && box[3] > p[1] - 4) { clash = true; break; }
        }
        if (clash) continue;
        placed.push(box);
        ctx.lineWidth = 5; ctx.strokeStyle = pal.paper; ctx.globalAlpha = 0.97;
        ctx.strokeText(text, x - w / 2, y);
        ctx.globalAlpha = 1; ctx.fillStyle = pal.muted;
        ctx.fillText(text, x - w / 2, y);
      }
      return;
    }
    var labels = [];
    if (F) {
      F.nodes.forEach(function (u) { labels.push(u); });
    } else {
      for (i = 0; i < N; i++) {
        if (o.scopeAud && NST[i] !== 0) continue;
        if (o.matches && !o.matches.has(i)) continue;
        labels.push(i);
      }
    }
    var placed3 = [];
    var count = 0, maxN = F ? 40 : 90;
    var roomW = cssW, roomH = cssH;
    if (F) {
      var compact = cssW < 720 && (cssW < 400 || cssH > 320);
      var panel = Math.round(compact ? Math.min(282, cssH * 0.52) : Math.min(cssW * 0.49, 336, Math.max(240, cssW * 0.36)));
      roomW = compact ? cssW : cssW - panel - 20;
      roomH = compact ? cssH - panel : cssH;
    }
    ctx.font = '550 13px ' + FONT;
    for (var li = 0; li < labels.length && count < maxN; li++) {
      i = labels[li];
      if (F && F.nodes.size > 36 && i !== F.node && z < 2) continue;
      x = NX[i] * k + cam.x; y = NY[i] * k + cam.y - 12;
      if (x < 0 || x > roomW || y < 15 || y > roomH - 5) continue;
      text = NNAME[i].split('.').pop();
      w = ctx.measureText(text).width;
      var clash2 = false;
      for (j = 0; j < placed3.length; j++) {
        var q = placed3[j];
        if (Math.abs(x - q[0]) < (w / 2 + q[1] / 2 + 4) && Math.abs(y - q[2]) < 26) { clash2 = true; break; }
      }
      if (clash2) continue;
      placed3.push([x, w, y]);
      ctx.lineWidth = 5; ctx.strokeStyle = pal.paper; ctx.globalAlpha = 0.97;
      ctx.strokeText(text, x - w / 2, y);
      ctx.globalAlpha = 1;
      ctx.fillStyle = (F && i === F.node) ? pal.rest : pal.ink;
      ctx.fillText(text, x - w / 2, y);
      count++;
    }
  }

  // goldbach Ud(): which side the tooltip panel docks on
  function panelSide(A) {
    var F = A.pinnedClosure || A.hoverClosure;
    if (!F) return 'right';
    var w = A.cssW, k = A.cam.k, cx = A.cam.x;
    var lim = Math.min(w * 0.46, 352) + 40;
    var fx = NX[F.node] * k + cx;
    if (fx < lim) return 'right';
    if (fx > w - lim) return 'left';
    var bal = 0;
    F.nodes.forEach(function (u) {
      var s = NX[u] * k + cx;
      if (s < 0 || s > w) return;
      var wt = (F.before.get(u) === 1 || F.after.get(u) === 1) ? 6 : 1;
      if (s < lim) bal += wt;
      else if (s > w - lim) bal -= wt;
    });
    if (bal !== 0) return bal > 0 ? 'right' : 'left';
    return fx < w / 2 ? 'right' : 'left';
  }

  // ---- hover preview overlay (screen-space canvas above base) ----
  function drawPreviewNow(A) {
    A.pills = 0;
    var ctx = A.pvCtx; if (!ctx) return;
    ctx.setTransform(A.dpr, 0, 0, A.dpr, 0, 0);
    ctx.clearRect(0, 0, A.cssW, A.cssH);
    var F = A.pinnedClosure || A.hoverClosure;
    if (!F) return;
    var pal = A.pal, k = A.cam.k, cam = A.cam, cssW = A.cssW, cssH = A.cssH;
    var dense = (F.beforeItems.length + F.afterItems.length) > 70;
    var i, e;
    function sx(x) { return x * k + cam.x; }
    function sy(y) { return y * k + cam.y; }

    ctx.fillStyle = pal.wash;
    ctx.globalAlpha = (IN_E[F.node].length + OUT_E[F.node].length) > 0 ? 0.8 : 0.48;
    ctx.fillRect(0, 0, cssW, cssH);
    ctx.globalAlpha = 1;
    ctx.lineCap = 'round';
    ctx.lineJoin = 'round';

    if (!dense) {
      ctx.lineWidth = 7; ctx.globalAlpha = 0.135;
      ctx.strokeStyle = pal.upstream;
      ctx.beginPath();
      for (i = 0; i < F.beforeItems.length; i++) {
        e = F.beforeItems[i][0];
        ctx.moveTo(sx(NX[EA[e]]), sy(NY[EA[e]]));
        ctx.quadraticCurveTo(sx(ECX[e]), sy(ECY[e]), sx(NX[EB[e]]), sy(NY[EB[e]]));
      }
      ctx.stroke();
      ctx.strokeStyle = pal.downstream;
      ctx.beginPath();
      for (i = 0; i < F.afterItems.length; i++) {
        e = F.afterItems[i][0];
        ctx.moveTo(sx(NX[EA[e]]), sy(NY[EA[e]]));
        ctx.quadraticCurveTo(sx(ECX[e]), sy(ECY[e]), sx(NX[EB[e]]), sy(NY[EB[e]]));
      }
      ctx.stroke();
      ctx.globalAlpha = 1;
    }

    function drawSet(items, color) {
      for (var pass = 0; pass < 2; pass++) {
        ctx.strokeStyle = color;
        ctx.lineWidth = pass === 0 ? (dense ? 1.35 : 2.25) : (dense ? 0.85 : 1.35);
        ctx.globalAlpha = pass === 0 ? 0.97 : (dense ? 0.25 : 0.68);
        ctx.beginPath();
        var any = false;
        for (var j = 0; j < items.length; j++) {
          if ((items[j][1] === 0) !== (pass === 0)) continue;
          var ee = items[j][0];
          ctx.moveTo(sx(NX[EA[ee]]), sy(NY[EA[ee]]));
          ctx.quadraticCurveTo(sx(ECX[ee]), sy(ECY[ee]), sx(NX[EB[ee]]), sy(NY[EB[ee]]));
          any = true;
        }
        if (any) ctx.stroke();
      }
      ctx.globalAlpha = 1;
    }
    drawSet(F.beforeItems, pal.upstream);
    drawSet(F.afterItems, pal.downstream);

    function arrows(items, color) {
      ctx.fillStyle = color; ctx.globalAlpha = 0.95;
      for (var j = 0; j < items.length; j++) {
        var it = items[j], isDirect = it[1] === 0, ee = it[0];
        if (ELEN[ee] * k <= 34) continue;
        if (!isDirect && dense) continue;
        var x0 = sx(NX[EA[ee]]), y0 = sy(NY[EA[ee]]);
        var x1 = sx(NX[EB[ee]]), y1 = sy(NY[EB[ee]]);
        var cx = sx(ECX[ee]), cy = sy(ECY[ee]);
        var tt = 0.62, mt = 1 - tt;
        var px = mt * mt * x0 + 2 * mt * tt * cx + tt * tt * x1;
        var py = mt * mt * y0 + 2 * mt * tt * cy + tt * tt * y1;
        var ddx = 2 * mt * (cx - x0) + 2 * tt * (x1 - cx);
        var ddy = 2 * mt * (cy - y0) + 2 * tt * (y1 - cy);
        var len = Math.sqrt(ddx * ddx + ddy * ddy) || 1;
        var ux = ddx / len, uy = ddy / len;
        var sz = isDirect ? 6 : 4.5;
        ctx.beginPath();
        ctx.moveTo(px + ux * sz * 0.55, py + uy * sz * 0.55);
        ctx.lineTo(px - uy * sz * 0.5 - ux * sz * 0.45, py + ux * sz * 0.5 - uy * sz * 0.45);
        ctx.lineTo(px + uy * sz * 0.5 - ux * sz * 0.45, py - ux * sz * 0.5 - uy * sz * 0.45);
        ctx.closePath();
        ctx.fill();
      }
      ctx.globalAlpha = 1;
    }
    arrows(F.beforeItems, pal.upstream);
    arrows(F.afterItems, pal.downstream);

    var upNodes = [], downNodes = [];
    function bd(x) { return x === F.node ? 0 : F.before.get(x); }
    function ad(x) { return x === F.node ? 0 : F.after.get(x); }
    F.nodes.forEach(function (u) {
      if (u === F.node) return;
      var b = bd(u), a2 = ad(u);
      if (b !== undefined && (a2 === undefined || b <= a2)) upNodes.push([u, b]);
      else if (a2 !== undefined) downNodes.push([u, a2]);
    });
    if (!dense) {
      ctx.fillStyle = pal.paper; ctx.globalAlpha = 1;
      ctx.beginPath();
      upNodes.concat(downNodes).forEach(function (it) {
        if (it[1] !== 1) return;
        var u = it[0], r = 6.6;
        ctx.moveTo(sx(NX[u]) + r, sy(NY[u]));
        ctx.arc(sx(NX[u]), sy(NY[u]), r, 0, TAU);
      });
      ctx.fill();
    }
    function dotSet(list, color) {
      ctx.fillStyle = color;
      for (var pass = 0; pass < 2; pass++) {
        var r2 = pass === 0 ? (dense ? 3.2 : 4.6) : (dense ? 1.85 : 3.1);
        ctx.globalAlpha = 0.95;
        ctx.beginPath();
        var any = false;
        for (var j = 0; j < list.length; j++) {
          if ((list[j][1] === 1) !== (pass === 0)) continue;
          var u = list[j][0];
          ctx.moveTo(sx(NX[u]) + r2, sy(NY[u]));
          ctx.arc(sx(NX[u]), sy(NY[u]), r2, 0, TAU);
          any = true;
        }
        if (any) ctx.fill();
      }
      ctx.globalAlpha = 1;
    }
    dotSet(upNodes, pal.upstream);
    dotSet(downNodes, pal.downstream);

    var fx = sx(NX[F.node]), fy = sy(NY[F.node]);
    radial(ctx, fx, fy, 30, pal.glow, 0.44);
    ctx.fillStyle = pal.glow; ctx.globalAlpha = 1;
    ctx.beginPath(); ctx.arc(fx, fy, 5, 0, TAU); ctx.fill();
    ctx.strokeStyle = pal.focus; ctx.lineWidth = 1.5; ctx.globalAlpha = 1;
    ctx.beginPath(); ctx.arc(fx, fy, 12, 0, TAU); ctx.stroke();
    ctx.globalAlpha = 0.5; ctx.lineWidth = 1;
    ctx.beginPath(); ctx.arc(fx, fy, 17, -0.55, 0.55); ctx.stroke();
    ctx.beginPath(); ctx.arc(fx, fy, 17, Math.PI - 0.55, Math.PI + 0.55); ctx.stroke();
    ctx.globalAlpha = 1;

    // callout pills (goldbach Gd): 前提 / 引用 pills beside the direct neighbours — hover overlay only, pinned redraws without them
    if (A.pinned === null) {
    var side = panelSide(A);
    var pwz = Math.min(cssW * 0.46, 352) + 34;
    var dL = side === 'right' ? 18 : pwz;
    var dR = side === 'right' ? cssW - pwz : cssW - 18;
    var maxPills = cssW < 925 ? 2 : 5;
    var taken = [{ x: fx - 34, y: fy, w: 68 }];
    var inE = IN_E[F.node], outE = OUT_E[F.node];
    var nearPts = [];
    for (i = 0; i < inE.length; i++) nearPts.push([sx(NX[EA[inE[i]]]), sy(NY[EA[inE[i]]])]);
    for (i = 0; i < outE.length; i++) nearPts.push([sx(NX[EB[outE[i]]]), sy(NY[EB[outE[i]]])]);
    ctx.textBaseline = 'middle';
    ctx.textAlign = 'left';
    ctx.lineWidth = 1;
    ctx.font = '550 13px ' + FONT;
    function pill(nidx, color, prefix, dir) {
      if (nidx === undefined || taken.length > maxPills) return;
      var u = sx(NX[nidx]), gy = sy(NY[nidx]);
      if (u < dL - 12 || u > dR + 12 || gy < 0 || gy > cssH) return;
      var nm = NNAME[nidx].split('.').pop();
      var cut = /[\u4e00-\u9fff]/.test(nm) ? 16 : 26;
      if (nm.length > cut) nm = nm.slice(0, cut) + '…';
      var yw = ctx.measureText(prefix).width + 18;
      var bw = yw + ctx.measureText(nm).width + 20;
      var tx = Math.abs(u - fx) < 48 ? dir : (u > fx ? 1 : -1);
      var sgn = gy < fy ? -1 : 1;
      var cands = [[tx, sgn], [tx, -sgn], [-tx, sgn], [-tx, -sgn], [tx, 2 * sgn], [tx, -2 * sgn], [-tx, 2 * sgn], [-tx, -2 * sgn]];
      for (var c = 0; c < 8; c++) {
        var ax = cands[c][0], an = cands[c][1];
        var cxs = u + ax * (Math.abs(an) * 26 + 12);
        var cys = gy + an * 48;
        var bx = ax > 0 ? cxs : cxs - bw;
        if (bx < dL || bx + bw > dR || cys < 24 || cys > cssH - 24) continue;
        var hit = false, q, tb;
        for (q = 0; q < taken.length; q++) {
          tb = taken[q];
          if (bx < tb.x + tb.w + 8 && bx + bw + 8 > tb.x && Math.abs(cys - tb.y) < 41) { hit = true; break; }
        }
        if (hit) continue;
        for (q = 0; q < nearPts.length; q++) {
          if (nearPts[q][0] > bx - 8 && nearPts[q][0] < bx + bw + 8 && Math.abs(nearPts[q][1] - cys) < 23) { hit = true; break; }
        }
        if (hit) continue;
        taken.push({ x: bx, y: cys, w: bw });
        ctx.strokeStyle = color; ctx.globalAlpha = 0.68;
        ctx.beginPath();
        ctx.moveTo(u, gy);
        ctx.lineTo(cxs - ax * 11, cys);
        ctx.lineTo(cxs, cys);
        ctx.stroke();
        ctx.globalAlpha = 0.96; ctx.fillStyle = pal.paper;
        ctx.beginPath();
        if (ctx.roundRect) ctx.roundRect(bx, cys - 15, bw, 30, 6); else ctx.rect(bx, cys - 15, bw, 30);
        ctx.fill();
        ctx.globalAlpha = 0.44; ctx.stroke();
        ctx.globalAlpha = 1; ctx.fillStyle = color;
        ctx.fillText(prefix, bx + 10, cys);
        ctx.fillStyle = pal.ink;
        ctx.fillText(nm, bx + yw + 2, cys);
        A.pills++;
        return;
      }
    }
    for (i = 0; i < Math.min(maxPills, Math.max(inE.length, outE.length)); i++) {
      if (i < inE.length) pill(EA[inE[i]], pal.upstream, PILL_USES, -1);
      if (i < outE.length) pill(EB[outE[i]], pal.downstream, PILL_CITED, 1);
    }
    }
    if (A.pinned !== null) {
      // pinned: goldbach redraws the base layer (no wash), so labels sit crisp above the dimmed map
      drawLabels(ctx, cssW, cssH, A.dpr, cam, { pal: pal, focus: F, fitK: A.fitK });
    }
    ctx.globalAlpha = 1;
  }

  // ---- particle layer (35 fps gate; focus = closure, idle = sampled edges) ----
  function drawSparks(A, t) {
    var ctx = A.sparksCtx; if (!ctx) return;
    ctx.setTransform(A.dpr, 0, 0, A.dpr, 0, 0);
    ctx.clearRect(0, 0, A.cssW, A.cssH);
    var k = A.cam.k, cam = A.cam, pal = A.pal;
    var scopeAud = A.scope === 'audited';
    var F = A.pinnedClosure || A.hoverClosure;
    var items = [], i, e;
    if (F) {
      for (i = 0; i < F.beforeItems.length; i++) items.push([F.beforeItems[i][0], F.beforeItems[i][1], -1]);
      for (i = 0; i < F.afterItems.length; i++) items.push([F.afterItems[i][0], F.afterItems[i][1], 1]);
    } else {
      var step = Math.max(1, Math.ceil(E / (A.cssW < 720 ? 26 : 72)));
      for (i = 0; i < E; i += step) {
        e = i;
        if (scopeAud && (NST[EA[e]] !== 0 || NST[EB[e]] !== 0)) continue;
        if (A.matches && !(A.matches.has(EA[e]) && A.matches.has(EB[e]))) continue;
        items.push([e, 0, 0]);
      }
    }
    if (!items.length) return;
    var focusMode = !!F;
    var tipVisible = A.tipEl && !A.tipEl.hidden;
    if (tipVisible) {
      var pr = A.plotEl.getBoundingClientRect(), tr = A.tipEl.getBoundingClientRect();
      ctx.save();
      ctx.beginPath();
      ctx.rect(0, 0, A.cssW, A.cssH);
      ctx.rect(tr.left - pr.left, tr.top - pr.top, tr.width, tr.height);
      ctx.clip('evenodd');
    }
    ctx.lineCap = 'round';
    ctx.lineWidth = focusMode ? 2.5 : (A.cssW < 720 ? 1.12 : 1.65);
    function qpt(ee, tt) {
      var mt = 1 - tt;
      var x0 = NX[EA[ee]], y0 = NY[EA[ee]], cx = ECX[ee], cy = ECY[ee], x1 = NX[EB[ee]], y1 = NY[EB[ee]];
      return [(mt * mt * x0 + 2 * mt * tt * cx + tt * tt * x1) * k + cam.x,
              (mt * mt * y0 + 2 * mt * tt * cy + tt * tt * y1) * k + cam.y];
    }
    function trail(ee, t0, t1, color, alpha) {
      t0 = Math.max(0, t0); t1 = Math.min(1, t1);
      if (t1 <= t0 + 0.001) return;
      var x0 = NX[EA[ee]], y0 = NY[EA[ee]], cx = ECX[ee], cy = ECY[ee], x1 = NX[EB[ee]], y1 = NY[EB[ee]];
      ctx.strokeStyle = color; ctx.globalAlpha = alpha;
      ctx.beginPath();
      for (var s = 0; s <= 4; s++) {
        var tt = t0 + (t1 - t0) * s / 4, mt = 1 - tt;
        var px = (mt * mt * x0 + 2 * mt * tt * cx + tt * tt * x1) * k + cam.x;
        var py = (mt * mt * y0 + 2 * mt * tt * cy + tt * tt * y1) * k + cam.y;
        if (s === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
      }
      ctx.stroke();
      ctx.globalAlpha = 1;
    }
    for (i = 0; i < items.length; i++) {
      var it = items[i];
      e = it[0]; var depth = it[1], side = it[2];
      var ax = NX[EA[e]] * k + cam.x, ay = NY[EA[e]] * k + cam.y;
      var bx = NX[EB[e]] * k + cam.x, by = NY[EB[e]] * k + cam.y;
      if ((ax < -20 && bx < -20) || (ax > A.cssW + 20 && bx > A.cssW + 20) ||
          (ay < -20 && by < -20) || (ay > A.cssH + 20 && by > A.cssH + 20)) continue;
      var ph;
      if (focusMode) ph = (t / 1750 + (i % 3) * 0.08 - side * depth * 0.23 + 10) % 1;
      else ph = (t / (3200 + (i % 14) * 191) + i * 0.61803) % 1;
      var g = Math.sin(Math.PI * ph);
      if (g <= 0.02) continue;
      var v = Math.min(0.11, (A.cssW < 720 ? 4 : 7) / Math.max(1, ELEN[e] * k));
      var col = focusMode ? (side < 0 ? pal.upstream : pal.downstream) : ((e % 4) ? pal.proved : pal.rest);
      trail(e, ph - v, ph, col, g * 0.98);
      trail(e, ph - 3 * v, ph - v, col, g * 0.32);
      var pt = qpt(e, ph);
      glide(ctx, pt[0], pt[1], focusMode ? 11 : 7, col, g * (focusMode ? 0.85 : 0.52));
    }
    if (tipVisible) ctx.restore();
  }

  window.TheoremMapEngine = {
    N: N, E: E, WW: WW, WH: WH, FIELDS: FIELDS, ROUTES: ROUTES, ROUTE_AUD: ROUTE_AUD,
    PROGRESS: PROGRESS, FIELD_PROG: FIELD_PROG, DEEP: DEEP,
    NX: NX, NY: NY, NSZ: NSZ, NST: NST, NNAME: NNAME,
    EA: EA, EB: EB, ECX: ECX, ECY: ECY, ELEN: ELEN, IN_E: IN_E, OUT_E: OUT_E,
    DEG: DEG, DEG_AUD: DEG_AUD, EDGES_AUD: EDGES_AUD, CROSS: CROSS,
    ROUTE_OF: ROUTE_OF, FIELD_OF: FIELD_OF, META: META, CNT: CNT,
    LINKED_ALL: LINKED_ALL, LINKED_AUD: LINKED_AUD,
    THEMES: THEMES, closure: closure, computeMatches: computeMatches,
    drawBase: drawBase, drawLabels: drawLabels, panelSide: panelSide,
    drawPreviewNow: drawPreviewNow, drawSparks: drawSparks,
    glowSprite: glowSprite, glide: glide, radial: radial, hexA: hexA, TAU: TAU, FONT: FONT
  };
})();
