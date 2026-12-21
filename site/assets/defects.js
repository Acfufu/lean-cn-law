/* LEAN-CHINA-LAW Interactive Defect Review Center (ZH / EN)
   Zero dependencies, strict HTML escaping, URL query sync, responsive pagination. */
(function () {
  var PAGE_SIZE = 25;
  var rootEl = document.getElementById("defectsApp");
  if (!rootEl) return;

  var isEn = (document.documentElement.lang || "").toLowerCase().indexOf("en") === 0;
  var ledgerUrl = rootEl.getAttribute("data-ledger-url") || "../assets/defects_ledger.json";

  var TAXONOMY_LABELS = {
    legislativeDefect: isEn ? "Legislative Defect" : "立法技术瑕疵",
    interpretiveGap: isEn ? "Interpretive Gap" : "待补解释空白",
    constructiveLeave: isEn ? "Constructive Leave" : "立法有意留白",
    falsePositive: isEn ? "False Positive / Premise Flaw" : "模型前提偏差或误报"
  };

  var practice = document.getElementById("filterPractice");
  var records = null;

  function verdict(item) {
    var row = records && records[item.primary_id];
    return row && row.id === item.id ? row : null;
  }

  var state = {
    practice: "all",
    data: null,
    bucket: "all",
    department: "all",
    proof: "all",
    channel: "all",
    query: "",
    page: 1
  };

  function esc(str) {
    return String(str == null ? "" : str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function readQueryParams() {
    try {
      var params = new URLSearchParams(window.location.search || "");
      var b = params.get("bucket");
      if (b === "confirmed" || b === "candidate_to_review" || b === "resolved_false_positive" || b === "all") state.bucket = b;
      var d = params.get("dept");
      if (d) state.department = d;
      var p = params.get("proof");
      if (p === "proved" || p === "doctrinal" || p === "all") state.proof = p;
      var c = params.get("channel");
      if (c) state.channel = c;
      var assessment = params.get("practice");
      if (practice && Array.from(practice.options).some(opt => opt.value === assessment)) state.practice = assessment;
      var q = params.get("q");
      if (q) state.query = q;
    } catch (e) {}
  }

  function writeQueryParams() {
    try {
      var params = new URLSearchParams();
      if (state.bucket !== "all") params.set("bucket", state.bucket);
      if (state.department !== "all") params.set("dept", state.department);
      if (state.proof !== "all") params.set("proof", state.proof);
      if (state.channel !== "all") params.set("channel", state.channel);
      if (state.practice !== "all") params.set("practice", state.practice);
      if (state.query.trim()) params.set("q", state.query.trim());
      var qs = params.toString();
      var nextUrl = window.location.pathname + (qs ? "?" + qs : "");
      window.history.replaceState(null, "", nextUrl);
    } catch (e) {}
  }

  function channelLabel(chKey) {
    var chMap = (state.data && state.data.channels) || {};
    var entry = chMap[chKey];
    if (!entry) return chKey;
    return isEn ? entry.en : entry.zh;
  }

  function deptLabel(item) {
    return isEn ? (item.department_en || item.department) : item.department;
  }

  function filterItems() {
    if (!state.data || !Array.isArray(state.data.items)) return [];
    var q = state.query.trim().toLowerCase();
    return state.data.items.filter(function (item) {
      if (state.bucket !== "all" && item.review_bucket !== state.bucket) return false;
      if (state.department !== "all" && item.department !== state.department) return false;
      if (state.proof === "proved" && !item.has_lean_proof) return false;
      if (state.proof === "doctrinal" && item.has_lean_proof) return false;
      if (state.channel !== "all" && (item.source_channels || []).indexOf(state.channel) === -1) return false;
      var row = verdict(item);
      if (state.practice !== "all" && (row ? row.slug : "missing") !== state.practice) return false;
      if (q) {
        var hay = [
          item.citation_zh,
          item.law,
          item.department,
          item.department_en,
          item.title_zh,
          item.summary_zh,
          item.summary_en,
          item.counterexample_zh,
          item.quote,
          item.lean_file,
          item.primary_id,
          row && [row.claim_tested, row.scope, row.reason, row.limits].join(" "),
          (item.lean_theorems || []).join(" ")
        ].join(" ").toLowerCase();
        if (hay.indexOf(q) === -1) return false;
      }
      return true;
    });
  }

  function renderItemHtml(item) {
    var isConfirmed = item.review_bucket === "confirmed";
    var isDismissed = item.review_bucket === "resolved_false_positive";
    var isReviewed = isConfirmed || isDismissed;
    var bucketBadge = isReviewed
      ? '<span class="defect-badge is-confirmed">' +
        (isDismissed
          ? (isEn ? "Dismissed" : "已复核排除")
          : (isEn ? "Reviewed" : "已复核")) +
        (item.taxonomy && TAXONOMY_LABELS[item.taxonomy]
          ? " · " + esc(TAXONOMY_LABELS[item.taxonomy])
          : "") +
        "</span>"
      : '<span class="defect-badge is-candidate">' +
        (isEn ? "Awaiting review" : "待复核") +
        "</span>";

    var proofBadge = "";
    if (item.has_lean_proof && item.lean_file_url) {
      var thmCount = (item.lean_theorems || []).length;
      proofBadge =
        '<span class="defect-badge is-proved"><a href="' +
        esc(item.lean_file_url) +
        '" target="_blank" rel="noopener">' +
        (isEn
          ? "Lean 4 Proved (" + thmCount + " thm" + (thmCount === 1 ? "" : "s") + ") ↗"
          : "已附 Lean 4 数学证明（" + thmCount + " 条定理）↗") +
        "</a></span>";
    } else {
      proofBadge =
        '<span class="defect-badge is-doctrinal">' +
        (isEn ? "No Lean proof attached" : "未附 Lean 证明") +
        "</span>";
    }

    // Some ledger titles are just the first sentence or a clipped copy of the summary.
    var titleIsExcerpt = item.summary_zh.startsWith(item.title_zh.replace(/…$/, ""));
    var heading = titleIsExcerpt ? item.citation_zh : item.title_zh;
    var citation = titleIsExcerpt ? "" :
      '<span class="defect-citation">' + esc(item.citation_zh) + '</span>';
    var channelsStr = (item.source_channels || []).map(channelLabel).join(" · ");
    var quoteHtml = item.quote
      ? '<blockquote class="defect-quote">' + esc(item.quote) + "</blockquote>"
      : "";

    var summaryText = isEn && item.summary_en ? item.summary_en : item.summary_zh;
    var secondaryZh =
      isEn && item.summary_en && item.summary_zh
        ? '<p class="defect-summary" style="color:var(--ink-muted);font-size:14.5px">' + esc(item.summary_zh) + "</p>"
        : "";

    var counterHtml = item.counterexample_zh
      ? '<div class="defect-counterexample"><strong>' +
        (isEn ? "Example " : "算例　") +
        "</strong>" +
        esc(item.counterexample_zh) +
        "</div>"
      : "";

    var theoremsHtml = "";
    if (item.has_lean_proof && item.lean_theorems && item.lean_theorems.length > 0) {
      var thmLis = item.lean_theorems
        .map(function (t) {
          return "<li>" + esc(t) + "</li>";
        })
        .join("");
      theoremsHtml =
        '<p class="defect-proof-note">' +
        (isEn
          ? "Underlying Lean 4 proof index (for technical verification; legal reviewers do not need to read code):"
          : "底层机器证明索引（供核对数学证明的技术协作者查看，法学复核无需阅读代码）：") +
        "</p>" +
        '<p><code>' + esc(item.lean_file) + '</code></p><ul>' +
        thmLis +
        "</ul>";
    }

    var primaryBtnLabel = isReviewed
      ? (isEn ? "Comment on this finding →" : "补充或质疑这条结论 →")
      : (isEn ? "Review this question →" : "核对这条线索 →");

    var formLinkHtml = !isReviewed && item.review_form_url
      ? '<a class="defect-secondary-link" href="' +
        esc(item.review_form_url) +
        '" target="_blank" rel="noopener">' +
        (isEn ? "Open Structured Review Form ↗" : "填写结构化复核表单 ↗") +
        "</a>"
      : "";

    var officialLinkHtml = item.official_url
      ? '<a class="defect-secondary-link" href="' +
        esc(item.official_url) +
        '" target="_blank" rel="noopener">' +
        (isEn ? "Source Provision Text ↗" : "核对条文原文 ↗") +
        "</a>"
      : "";

    return (
      '<article class="defect-row">' +
      '  <div class="defect-meta">' +
      citation +
      "    <span>" + esc(deptLabel(item)) + "</span>" +
      '    <span class="defect-sep" aria-hidden="true">·</span>' +
      "    " + bucketBadge +
      '    <span class="defect-sep" aria-hidden="true">·</span>' +
      "    " + proofBadge +
      "  </div>" +
      '  <h2 class="defect-title" lang="zh">' + esc(heading) + "</h2>" +
      '  <p class="defect-summary">' + esc(summaryText) + "</p>" +
      "  " + secondaryZh +
      "  " + counterHtml +
      '<details class="defect-evidence"><summary>' +
      (isEn ? "View sources and evidence" : "查看线索来源和核对材料") +
      "</summary><p>" + esc(channelsStr) + "</p>" +
      quoteHtml + theoremsHtml + "</details>" +
      (records ? window.practiceDetails(verdict(item), false) : "") +
      '  <div class="defect-actions">' +
      '    <a class="defect-review-btn" href="' + esc(item.review_url) + '" target="_blank" rel="noopener">' + esc(primaryBtnLabel) + "</a>" +
      "    " + formLinkHtml +
      "    " + officialLinkHtml +
      "  </div>" +
      "</article>"
    );
  }

  function renderPagination(totalItems, totalPages) {
    var nav = document.getElementById("defectsPagination");
    if (!nav) return;
    if (totalPages <= 1) {
      nav.innerHTML = "";
      return;
    }
    var startIdx = (state.page - 1) * PAGE_SIZE + 1;
    var endIdx = Math.min(totalItems, state.page * PAGE_SIZE);
    var info = isEn
      ? "Showing " + startIdx + "–" + endIdx + " of " + totalItems + " (Page " + state.page + " / " + totalPages + ")"
      : "第 " + startIdx + "–" + endIdx + " 条，共 " + totalItems + " 条（第 " + state.page + " / " + totalPages + " 页）";

    var btns = [];
    btns.push(
      '<button class="defects-page-btn" type="button" data-page="' +
        (state.page - 1) +
        '"' +
        (state.page <= 1 ? " disabled" : "") +
        ">" +
        (isEn ? "← Prev" : "← 上一页") +
        "</button>"
    );

    var windowStart = Math.max(1, state.page - 2);
    var windowEnd = Math.min(totalPages, state.page + 2);
    if (windowStart > 1) {
      btns.push('<button class="defects-page-btn" type="button" data-page="1">1</button>');
      if (windowStart > 2) btns.push('<span style="padding:0 4px;color:var(--ink-muted)">…</span>');
    }
    for (var p = windowStart; p <= windowEnd; p++) {
      btns.push(
        '<button class="defects-page-btn' +
          (p === state.page ? " is-current" : "") +
          '" type="button" data-page="' +
          p +
          '">' +
          p +
          "</button>"
      );
    }
    if (windowEnd < totalPages) {
      if (windowEnd < totalPages - 1) btns.push('<span style="padding:0 4px;color:var(--ink-muted)">…</span>');
      btns.push('<button class="defects-page-btn" type="button" data-page="' + totalPages + '">' + totalPages + "</button>");
    }

    btns.push(
      '<button class="defects-page-btn" type="button" data-page="' +
        (state.page + 1) +
        '"' +
        (state.page >= totalPages ? " disabled" : "") +
        ">" +
        (isEn ? "Next →" : "下一页 →") +
        "</button>"
    );

    nav.innerHTML =
      '<div style="font-size:14px;color:var(--ink-muted)">' +
      esc(info) +
      '</div><div class="defects-page-btns">' +
      btns.join("") +
      "</div>";

    Array.prototype.forEach.call(nav.querySelectorAll("button[data-page]"), function (btn) {
      btn.addEventListener("click", function () {
        var nextPage = parseInt(btn.getAttribute("data-page"), 10);
        if (!isNaN(nextPage) && nextPage >= 1 && nextPage <= totalPages && nextPage !== state.page) {
          state.page = nextPage;
          renderList();
          var topAnchor = document.getElementById("defectsFiltersAnchor");
          if (topAnchor && topAnchor.scrollIntoView) {
            topAnchor.scrollIntoView({ behavior: "smooth", block: "start" });
          }
        }
      });
    });
  }

  function advancedFilterCount() {
    return [state.proof, state.channel, state.practice].filter(value => value !== "all").length;
  }

  function renderList() {
    const count = advancedFilterCount();
    const badge = document.getElementById("activeFilters");
    if (badge) badge.textContent = count ? " (" + count + ")" : "";

    var filtered = filterItems();
    var totalItems = filtered.length;
    var totalPages = Math.max(1, Math.ceil(totalItems / PAGE_SIZE));
    if (state.page > totalPages) state.page = 1;

    var start = (state.page - 1) * PAGE_SIZE;
    var pageItems = filtered.slice(start, start + PAGE_SIZE);

    var statusEl = document.getElementById("defectsStatusText");
    if (statusEl) {
      var provedInView = filtered.filter(function (x) { return x.has_lean_proof; }).length;
      statusEl.textContent = isEn
        ? "Matched " + totalItems + " entries (" + provedInView + " with Lean 4 proofs)"
        : "当前筛选命中 " + totalItems + " 条（其中 " + provedInView + " 条已附 Lean 4 数学证明）";
    }

    var listEl = document.getElementById("defectsList");
    if (listEl) {
      if (pageItems.length === 0) {
        listEl.innerHTML =
          '<p class="defects-empty">' +
          (isEn
            ? "No entries match your current filters. Try resetting filters or broadening the search keyword."
            : "当前筛选条件下暂无匹配条目，可点击“重置筛选”或放宽关键词后重试。") +
          "</p>";
      } else {
        listEl.innerHTML = pageItems.map(renderItemHtml).join("");
      }
    }

    renderPagination(totalItems, totalPages);
    writeQueryParams();
  }

  function syncControlsFromState() {
    if (practice) practice.value = state.practice;
    Array.prototype.forEach.call(document.querySelectorAll(".defects-tab"), function (tab) {
      var isAct = tab.getAttribute("data-bucket") === state.bucket;
      tab.classList.toggle("is-active", isAct);
      tab.setAttribute("aria-pressed", isAct ? "true" : "false");
    });
    var deptSel = document.getElementById("filterDept");
    if (deptSel) deptSel.value = state.department;
    var proofSel = document.getElementById("filterProof");
    if (proofSel) proofSel.value = state.proof;
    var chanSel = document.getElementById("filterChannel");
    if (chanSel) chanSel.value = state.channel;
    var searchInp = document.getElementById("filterSearch");
    if (searchInp) searchInp.value = state.query;
  }

  function populateDropdowns(data) {
    var s = data.summary || {};
    var tabAll = document.getElementById("tabCountAll");
    var tabConf = document.getElementById("tabCountConfirmed");
    var tabCand = document.getElementById("tabCountCandidate");
    var tabDismissed = document.getElementById("tabCountDismissed");
    if (tabAll) tabAll.textContent = String(s.total_deduplicated || 0);
    if (tabConf) tabConf.textContent = String(s.confirmed_total || 0);
    if (tabDismissed) tabDismissed.textContent = String(s.resolved_false_positive_total || 0);
    if (tabCand) tabCand.textContent = String(s.candidate_to_review_total || 0);

    var deptSel = document.getElementById("filterDept");
    if (deptSel && Array.isArray(data.by_department)) {
      data.by_department.forEach(function (d) {
        var opt = document.createElement("option");
        opt.value = d.department;
        opt.textContent =
          (isEn ? d.department_en : d.department) + " (" + d.total + ")";
        deptSel.appendChild(opt);
      });
    }

    var chanSel = document.getElementById("filterChannel");
    if (chanSel && data.channels) {
      var counts = (s && s.channel_dedup_presence) || {};
      Object.keys(data.channels).forEach(function (chKey) {
        var opt = document.createElement("option");
        opt.value = chKey;
        var lbl = isEn ? data.channels[chKey].en : data.channels[chKey].zh;
        var cnt = counts[chKey] != null ? " (" + counts[chKey] + ")" : "";
        opt.textContent = lbl + cnt;
        chanSel.appendChild(opt);
      });
    }
  }

  function bindEvents() {
    if (practice) practice.addEventListener("change", function () {
      state.practice = practice.value;
      state.page = 1;
      renderList();
    });
    Array.prototype.forEach.call(document.querySelectorAll(".defects-tab"), function (tab) {
      tab.addEventListener("click", function () {
        state.bucket = tab.getAttribute("data-bucket") || "all";
        state.page = 1;
        syncControlsFromState();
        renderList();
      });
    });

    var deptSel = document.getElementById("filterDept");
    if (deptSel) {
      deptSel.addEventListener("change", function () {
        state.department = deptSel.value;
        state.page = 1;
        renderList();
      });
    }

    var proofSel = document.getElementById("filterProof");
    if (proofSel) {
      proofSel.addEventListener("change", function () {
        state.proof = proofSel.value;
        state.page = 1;
        renderList();
      });
    }

    var chanSel = document.getElementById("filterChannel");
    if (chanSel) {
      chanSel.addEventListener("change", function () {
        state.channel = chanSel.value;
        state.page = 1;
        renderList();
      });
    }

    var searchInp = document.getElementById("filterSearch");
    if (searchInp) {
      var timer = null;
      searchInp.addEventListener("input", function () {
        if (timer) clearTimeout(timer);
        timer = setTimeout(function () {
          state.query = searchInp.value;
          state.page = 1;
          renderList();
        }, 120);
      });
    }

    var resetBtn = document.getElementById("filterReset");
    if (resetBtn) {
      resetBtn.addEventListener("click", function () {
        state.bucket = "all";
        state.department = "all";
        state.proof = "all";
        state.channel = "all";
        state.query = "";
        state.practice = "all";
        state.page = 1;
        syncControlsFromState();
        renderList();
      });
    }
  }

  readQueryParams();
  bindEvents();

  function load(url) {
    return fetch(url).then(function (resp) {
      if (!resp.ok) throw new Error("HTTP " + resp.status);
      return resp.json();
    });
  }

  Promise.all([load(ledgerUrl), load(ledgerUrl.replace(/[^/]+$/, "practice.json")).catch(() => null)])
    .then(function ([data, assessments]) {
      records = assessments;
      if (!records && practice) {
        practice.disabled = true;
        practice.options[0].textContent = isEn ? "Assessments unavailable" : "实务材料加载失败";
        state.practice = "all";
      }
      state.data = data;
      populateDropdowns(data);
      const more = document.getElementById("moreFilters");
      if (more && advancedFilterCount()) more.open = true;
      syncControlsFromState();
      renderList();
    })
    .catch(function (err) {
      var listEl = document.getElementById("defectsList");
      if (listEl) {
        listEl.innerHTML =
          '<p class="defects-empty">' +
          (isEn
            ? "Could not load defects_ledger.json (" + esc(err && err.message) + "). Please serve site/ over HTTP or visit https://lean-cn-law.com/en/defects/index.html."
            : "未能加载复核清单数据（" + esc(err && err.message) + "）。如在本地预览，请通过 HTTP 服务打开 site/ 目录，或访问线上门户 https://lean-cn-law.com/defects/index.html。") +
          "</p>";
      }
    });
})();
