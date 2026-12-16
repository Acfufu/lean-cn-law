/* lean-cn-law Bilingual Editorial Interactions (ZH / EN)
   - Reading progress hairline
   - Scroll-driven morphing wordmark: LEAN-CHINA-LAW <-> LEAN-CN-LAW
   - Pneuma (芒) / Ousia (荒) light/dark reading theme toggle (desktop + mobile)
   - Responsive navigation with report and project disclosures & collapsible mobile article TOC
   - Active section highlight in sticky TOC
   - Quiet Fontaine Easter Egg drawer (3-scene Neuvillette & Furina tribute) */

(function () {
  var root = document.documentElement;
  var THEME_KEY = "lean-cn-law-arkhe";
  var isEn = (root.lang || "").toLowerCase().indexOf("en") === 0;

  function syncThemeButtons(mode) {
    var btns = document.querySelectorAll(".theme-toggle");
    Array.prototype.forEach.call(btns, function (btn) {
      const dark = mode === "ousia";
      const current = isEn ? (dark ? "Ousia" : "Pneuma") : (dark ? "荒" : "芒");
      const action = isEn
        ? (dark ? "Switch to light mode (Pneuma)" : "Switch to dark mode (Ousia)")
        : (dark ? "切换为日间浅色阅读（芒）" : "切换为夜间深蓝阅读（荒）");
      btn.querySelector(".arkhe-label").textContent = current;
      btn.setAttribute("aria-label", current + (isEn ? ", " : "，") + action);
      btn.title = action;
    });
  }

  function applyTheme(mode) {
    if (mode === "ousia") {
      root.setAttribute("data-theme", "ousia");
    } else {
      root.removeAttribute("data-theme");
    }
    syncThemeButtons(mode);
  }

  function toggleTheme() {
    var next = root.getAttribute("data-theme") === "ousia" ? "pneuma" : "ousia";
    applyTheme(next);
    try {
      localStorage.setItem(THEME_KEY, next);
    } catch (e) {}
  }

  var saved = null;
  try {
    saved = localStorage.getItem(THEME_KEY);
  } catch (e) {}
  if (saved === "ousia" || saved === "pneuma") {
    applyTheme(saved);
  }

  // Enhance the existing links, including older report headers with fewer destinations.
  function setupNavigation(header) {
    const nav = header.querySelector(".header-nav");
    const theme = header.querySelector(".theme-toggle");
    const brand = header.querySelector(".brand-link");
    if (!nav || !theme || !brand) return;
    const links = Array.from(nav.querySelectorAll("a:not(.lang-switch)"));
    const home = links.find(link => link.href === brand.href);
    if (!home) return;
    const tools = document.createElement("div");
    tools.className = "nav-tools";
    const compact = window.matchMedia("(max-width: 960px)");

    function icon(path) {
      const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
      svg.setAttribute("viewBox", "0 0 24 24");
      svg.setAttribute("aria-hidden", "true");
      const stroke = document.createElementNS(svg.namespaceURI, "path");
      stroke.setAttribute("d", path);
      svg.append(stroke);
      return svg;
    }

    // Identify by destination, not translated text or position. Portable review pages use absolute URLs.
    function item(target, path, hint) {
      const link = links.find(a => target.test(a.pathname));
      if (link) {
        link.prepend(icon(path));
        if (hint) {
          const detail = document.createElement("small");
          detail.textContent = hint;
          link.append(detail);
        }
      }
      return link;
    }
    home.textContent = isEn ? "Home" : "首页";
    // Both wordmarks label the home link as the header folds on scroll.
    brand.setAttribute("aria-label", "LEAN-CHINA-LAW · LEAN-CN-LAW " + home.textContent);
    home.prepend(icon("M3 10 12 3l9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1Z"));
    const reports = [
      item(/\/public\/(?:index|phase-1)\.html$/, "M5 3h14v18H5z M9 7h6 M9 11h6 M9 15h3",
        isEn ? "Charts and everyday examples" : "用图表和生活案例读懂法律"),
      item(/\/research\/(?:index|phase-1)\.html$/, "M14 3H5v18h14V8z M14 3v5h5 M9 16v-2 M12 16v-5 M15 16v-3",
        isEn ? "Models, proofs and findings" : "查阅模型、证明与研究发现")
    ];
    const project = [
      item(/\/docs\/about-lean\.html$/, "m2 9 10-5 10 5-10 5z M6 11v6q6 5 12 0v-6 M22 9v7",
        isEn ? "How Lean checks proofs" : "了解 Lean 如何检验证明"),
      item(/\/theorem-map\/index\.html$/, "M4 12h5 M15 12h5 M9 7l6 10 M15 7 9 17 M3 12a2 2 0 1 0 4 0 2 2 0 1 0-4 0 M17 12a2 2 0 1 0 4 0 2 2 0 1 0-4 0",
        isEn ? "Proof network and statute map" : "查看证明网络与法条地图"),
      item(/\/docs\/roadmap\.html$/, "m3 5 6-2 6 2 6-2v16l-6 2-6-2-6 2z M9 3v16 M15 5v16",
        isEn ? "Milestones and next steps" : "查看阶段目标与后续计划"),
      item(/\/docs\/dashboard\.html$/, "M3 3h7v10H3z M14 3h7v6h-7z M3 17h7v4H3z M14 13h7v8h-7z",
        isEn ? "Coverage and review progress" : "追踪法律覆盖与复核进度")
    ];
    const review = item(/\/defects\/index\.html$/, "M9 5H5v16h14V5h-4 M9 3h6v4H9z M9 14l2 2 4-5");
    const contribute = item(/\/docs\/contributing\.html$/, "M4 12h16 M14 6l6 6-6 6");
    if (contribute) contribute.classList.add("nav-join");
    // Keep new destinations reachable until they have a dedicated placement.
    const placed = new Set([home, ...reports, ...project, review, contribute]);
    project.push(...links.filter(link => !placed.has(link)));
    if (review && /\/(review|pilot)\.html$/.test(location.pathname)) {
      review.setAttribute("aria-current", "location");
    }

    const language = nav.querySelector(".lang-switch");
    if (language) {
      language.prepend(icon("M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0 M3 12h18 M12 3q-8 9 0 18 8-9 0-18"));
      tools.append(language);
    }
    const menu = document.createElement("button");
    menu.className = "menu-toggle";
    menu.type = "button";
    menu.innerHTML = "<span></span><span></span>";
    nav.id = "primary-navigation";
    menu.setAttribute("aria-controls", nav.id);
    tools.append(theme, menu);
    nav.after(tools);

    function group(title, path, entries) {
      const details = document.createElement("details");
      details.name = "primary-sections";
      const summary = document.createElement("summary");
      summary.append(icon(path), title, icon("m6 9 6 6 6-6"));
      const panel = document.createElement("div");
      panel.className = "nav-panel";
      panel.append(...entries.filter(Boolean));
      details.append(summary, panel);
      if (panel.querySelector("[aria-current]")) summary.classList.add("is-current");
      return details;
    }

    function showMenu(open) {
      nav.hidden = compact.matches && !open;
      menu.setAttribute("aria-expanded", String(open));
      menu.setAttribute("aria-label", isEn ? (open ? "Close menu" : "Open menu") : (open ? "关闭导航" : "展开导航"));
    }

    function layout() {
      const mobile = compact.matches;
      header.classList.toggle("nav-compact", mobile);
      menu.hidden = !mobile;
      showMenu(false);
      if (mobile) {
        tools.after(nav);
        nav.replaceChildren(...links);
      } else {
        tools.before(nav);
        nav.replaceChildren(home,
          group(isEn ? "Reports" : "报告", "M12 6Q7 3 2 5v14q5-2 10 1 5-3 10-1V5q-5-2-10 1v14", reports),
          group(isEn ? "Project" : "项目", "m2 7 10-5 10 5-10 5z M2 12l10 5 10-5 M2 17l10 5 10-5", project));
        if (review) nav.append(review);
        if (contribute) tools.append(contribute);
      }
    }
    layout();
    compact.addEventListener("change", layout);
    header.classList.add("nav-ready");

    function dismiss(event) {
      const active = nav.querySelector("details[open]");
      const escape = event.key === "Escape";
      const follow = event.type === "click" && event.target.closest("a");
      if (active && (escape || follow || !active.contains(event.target))) {
        active.open = false;
        if (escape) active.querySelector("summary").focus();
      }
      if (compact.matches && !nav.hidden && (escape || follow ||
          (!nav.contains(event.target) && !menu.contains(event.target)))) {
        showMenu(false);
        if (escape) menu.focus();
      }
    }
    menu.addEventListener("click", () => showMenu(nav.hidden));
    document.addEventListener("click", dismiss);
    document.addEventListener("focusin", dismiss);
    document.addEventListener("keydown", event => {
      if (event.key === "Escape") dismiss(event);
    });
  }

  document.addEventListener("DOMContentLoaded", function () {
    var currentMode = root.getAttribute("data-theme") === "ousia" ? "ousia" : "pneuma";
    var header = document.querySelector(".site-header");
    if (header) setupNavigation(header);
    var themeToggle = document.getElementById("themeToggle");
    if (themeToggle) {
      themeToggle.addEventListener("click", toggleTheme);
    }
    applyTheme(currentMode);

    // One-line prompt copy button for fenced blocks preceded by <!-- copy-line-prompt -->
    Array.prototype.forEach.call(document.querySelectorAll(".prompt-copy"), function (box) {
      var btn = box.querySelector("[data-copy-line]");
      var status = box.querySelector(".prompt-copy-status");
      if (!btn || !status) return;
      var text = btn.getAttribute("data-copy-line") || "";
      var manual = null;
      var reset = null;
      function report(copied) {
        if (copied) {
          status.textContent = isEn ? "Copied. Paste it into your AI assistant." : "已复制，可直接粘贴给 AI 助手。";
          if (manual) manual.hidden = true;
        } else {
          status.textContent = isEn ? "Please copy the full text below." : "请手动复制以下全文。";
          if (!manual) {
            manual = document.createElement("textarea");
            manual.className = "prompt-copy-manual";
            manual.rows = 3;
            manual.readOnly = true;
            manual.setAttribute("aria-label", isEn ? "One-line prompt" : "一行提示词");
            box.appendChild(manual);
          }
          manual.hidden = false;
          manual.value = text;
          manual.focus();
          manual.select();
        }
        if (reset) window.clearTimeout(reset);
        reset = window.setTimeout(function () { status.textContent = ""; }, 6000);
      }
      btn.addEventListener("click", function () {
        if (!text) { status.textContent = isEn ? "No prompt to copy." : "没有可复制的提示词。"; return; }
        try {
          if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(text).then(function () { report(true); }, function () { report(false); });
          } else {
            report(false);
          }
        } catch (error) {
          report(false);
        }
      });
    });

    // Collapsible mobile TOC right below article header (visible <= 1024px)
    var asideToc = document.querySelector(".article-toc .toc-list");
    var articleHeader = document.querySelector(".article-body .article-header");
    if (asideToc && articleHeader && asideToc.children.length > 0) {
      var details = document.createElement("details");
      details.className = "mobile-toc";
      var summary = document.createElement("summary");
      summary.textContent = isEn ? "Contents" : "本文目录";
      var ul = asideToc.cloneNode(true);
      ul.removeAttribute("class");
      Array.prototype.forEach.call(ul.querySelectorAll("a"), function (a) {
        a.addEventListener("click", function () {
          details.removeAttribute("open");
        });
      });
      details.appendChild(summary);
      details.appendChild(ul);
      articleHeader.insertAdjacentElement("afterend", details);
    }

    // Scroll-driven header morph: LEAN-CHINA-LAW (top / hover) <-> LEAN-CN-LAW (scrolled)
    var bar = document.getElementById("progressBar");
    function onScrollOrResize() {
      var y = window.scrollY || document.documentElement.scrollTop || 0;
      if (header) {
        if (y > 48) {
          header.classList.add("is-compact");
        } else {
          header.classList.remove("is-compact");
        }
      }
      if (bar) {
        var max = document.documentElement.scrollHeight - window.innerHeight;
        var pct = max > 0 ? Math.min(100, Math.max(0, (y / max) * 100)) : 0;
        bar.style.width = pct.toFixed(1) + "%";
      }
    }
    window.addEventListener("scroll", onScrollOrResize, { passive: true });
    window.addEventListener("resize", onScrollOrResize, { passive: true });
    onScrollOrResize();

    // Sticky desktop TOC scrollspy
    var tocLinks = Array.prototype.slice.call(document.querySelectorAll(".article-toc .toc-list a[href^='#']"));
    if (tocLinks.length > 0 && "IntersectionObserver" in window) {
      var sections = tocLinks
        .map(function (a) {
          var id = a.getAttribute("href").slice(1);
          return { link: a, el: document.getElementById(id) };
        })
        .filter(function (item) {
          return item.el !== null;
        });

      var observer = new IntersectionObserver(
        function (entries) {
          entries.forEach(function (entry) {
            if (entry.isIntersecting) {
              tocLinks.forEach(function (l) {
                l.classList.remove("is-active");
              });
              var match = sections.find(function (s) {
                return s.el === entry.target;
              });
              if (match) match.link.classList.add("is-active");
            }
          });
        },
        { rootMargin: "-18% 0px -70% 0px", threshold: 0 }
      );

      sections.forEach(function (item) {
        observer.observe(item.el);
      });
    }

    // Interactive Fontaine Easter Egg (localized ZH / EN)
    var epigraphBtn = document.getElementById("epigraphTrigger");
    var footer = document.querySelector(".site-footer");
    if (epigraphBtn && footer) {
      var epigraphText = epigraphBtn.querySelector(".epigraph-text");
      var scenes = isEn
        ? [
            { quote: "As water flows, so justice holds its balance.", img: "figures/easter-egg-desk.jpg", alt: "Reviewing legal gazette at desk" },
            { quote: "Discretion belongs to human conscience; precision belongs to proof.", img: "figures/easter-egg-reading.jpg", alt: "Reading legal volume in library" },
            { quote: "Justice, like spring water, grows clear only after thorough filtration.", img: "figures/easter-egg-opera.jpg", alt: "Moonlit courthouse and fountain" },
            { quote: "Beneath the longest curtain, only verified reason endures unshaken.", img: "figures/easter-egg-desk.jpg", alt: "Reviewing legal gazette at desk" }
          ]
        : [
            { quote: "水之流转，法之衡平。", img: "figures/easter-egg-desk.jpg", alt: "审阅案卷插画" },
            { quote: "裁量归于人心，尺规归于明证。", img: "figures/easter-egg-reading.jpg", alt: "静读典籍插画" },
            { quote: "公正如清泉，必经澄滤而后见底。", img: "figures/easter-egg-opera.jpg", alt: "月夜歌剧院插画" },
            { quote: "漫长幕帷之下，唯有确凿之理不移。", img: "figures/easter-egg-desk.jpg", alt: "审阅案卷插画" }
          ];
      var idx = 0;
      var rootPrefix = epigraphBtn.getAttribute("data-root") || "";
      var swatchesHtml = isEn
        ? '<span class="swatch-chip"><i class="swatch-dot" style="background:#181830"></i>Indigo Robe #181830</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#1854C0"></i>Hydro Cobalt #1854C0</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#24B4CC"></i>Tidal Cyan #24B4CC</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#B49060"></i>Court Gold #B49060</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#8A6B9E"></i>Amethyst #8A6B9E</span>'
        : '<span class="swatch-chip"><i class="swatch-dot" style="background:#181830"></i>礼服午夜蓝 #181830</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#1854C0"></i>涌流宝蓝 #1854C0</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#24B4CC"></i>潮音青 #24B4CC</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#B49060"></i>审判庭鎏金 #B49060</span>' +
          '<span class="swatch-chip"><i class="swatch-dot" style="background:#8A6B9E"></i>紫罗兰眸 #8A6B9E</span>';
      var creditText = isEn
        ? "Palette, margin silhouette watermark, and Hydro crest ribbon sampled from official Neuvillette artwork; the Pneuma/Ousia theme toggle and this drawer pay non-commercial tribute to Neuvillette & Furina (Genshin Impact). Click the epigraph again to cycle scenes."
        : "全站配色、右侧立绘剪影水印与页脚水纹花带取材自那维莱特官方素材；页眉「芒 / 荒」昼夜切换与本彩蛋致敬《原神》那维莱特与芙宁娜（非商业致敬展示）。再次点击题记可切换画片与格言。";

      var drawer = document.createElement("div");
      drawer.className = "fontaine-drawer";
      drawer.setAttribute("aria-hidden", "true");
      drawer.innerHTML =
        '<div class="fontaine-panel">' +
        '  <img class="fontaine-art" id="fontaineArt" src="' + rootPrefix + scenes[0].img + '" alt="' + scenes[0].alt + '" loading="lazy">' +
        '  <div>' +
        '    <div class="fontaine-crest-strip" aria-hidden="true"></div>' +
        '    <p class="fontaine-quote" id="fontaineQuote">' + (isEn ? '"' + scenes[0].quote + '"' : "“" + scenes[0].quote + "”") + '</p>' +
        '    <div class="fontaine-swatches">' + swatchesHtml + '</div>' +
        '    <p class="fontaine-credit">' + creditText + '</p>' +
        '  </div>' +
        '</div>';
      footer.appendChild(drawer);

      var quoteEl = drawer.querySelector("#fontaineQuote");
      var artEl = drawer.querySelector("#fontaineArt");
      epigraphBtn.addEventListener("click", function () {
        var wasOpen = drawer.classList.contains("is-open");
        if (!wasOpen) {
          drawer.classList.add("is-open");
          drawer.setAttribute("aria-hidden", "false");
        } else {
          idx = (idx + 1) % scenes.length;
        }
        var sc = scenes[idx];
        epigraphBtn.classList.add("is-rippling");
        if (epigraphText) epigraphText.classList.add("is-fading");
        window.setTimeout(function () {
          if (epigraphText) {
            epigraphText.textContent = sc.quote;
            epigraphText.classList.remove("is-fading");
          }
          if (quoteEl) {
            quoteEl.textContent = isEn ? '"' + sc.quote + '"' : "“" + sc.quote + "”";
          }
          if (artEl) {
            artEl.src = rootPrefix + sc.img;
            artEl.alt = sc.alt;
          }
        }, 200);
        window.setTimeout(function () {
          epigraphBtn.classList.remove("is-rippling");
        }, 620);
      });
    }

    // Dynamic equal contributor wall (renders from site/assets/contributors.json)
    var contributorBoxes = document.querySelectorAll(".footer-contributors[data-contributors-root]");
    var wallUrl = "https://github.com/lean-cn-law/lean-cn-law/blob/main/" +
      (isEn ? "README_EN.md" : "README.md") + "#contributors";
    Array.prototype.forEach.call(contributorBoxes, function (box) {
      var link = box.querySelector(".contributor-all");
      if (link) link.href = wallUrl;
    });
    if (contributorBoxes.length > 0 && typeof window.fetch === "function") {
      var contributorsRoot = contributorBoxes[0].getAttribute("data-contributors-root") || "";
      window
        .fetch(contributorsRoot + "assets/contributors.json", { cache: "no-cache" })
        .then(function (resp) {
          if (!resp.ok) throw new Error("HTTP " + resp.status);
          return resp.json();
        })
        .then(function (data) {
          if (!data || !Array.isArray(data.contributors) || data.contributors.length === 0) return;
          Array.prototype.forEach.call(contributorBoxes, function (box) {
            var frag = document.createDocumentFragment();
            data.contributors.forEach(function (c) {
              if (!c || typeof c.login !== "string") return;
              var login = c.login.trim();
              if (!login) return;
              var href =
                typeof c.html_url === "string" && c.html_url.indexOf("https://github.com/") === 0
                  ? c.html_url
                  : "https://github.com/" + encodeURIComponent(login);
              var chip = document.createElement("a");
              chip.className = "contributor-chip";
              chip.href = href;
              chip.target = "_blank";
              chip.rel = "noopener";

              if (typeof c.avatar_url === "string" && c.avatar_url.indexOf("https://") === 0) {
                var img = document.createElement("img");
                var sep = c.avatar_url.indexOf("?") >= 0 ? "&" : "?";
                img.src = c.avatar_url + sep + "s=64";
                img.alt = login;
                img.width = 24;
                img.height = 24;
                img.loading = "lazy";
                chip.appendChild(img);
              }

              var span = document.createElement("span");
              span.textContent = "@" + login;
              chip.appendChild(span);
              frag.appendChild(chip);
            });

            var existingAll = box.querySelector(".contributor-all");
            var allLink;
            if (existingAll) {
              allLink = existingAll.cloneNode(true);
            } else {
              allLink = document.createElement("a");
              allLink.className = "contributor-all";
              allLink.target = "_blank";
              allLink.rel = "noopener";
              allLink.textContent = isEn ? "All contributors →" : "全部贡献者 →";
            }
            allLink.href = wallUrl;
            frag.appendChild(allLink);

            while (box.firstChild) {
              box.removeChild(box.firstChild);
            }
            box.appendChild(frag);
          });
        })
        .catch(function () {
          // Keep static fallback link on offline / file:// loads
        });
    }
  });
})();
