/* lean-cn-law Bilingual Editorial Interactions (ZH / EN)
   - Reading progress hairline
   - Scroll-driven morphing wordmark: LEAN-CHINA-LAW <-> LEAN-CN-LAW
   - Pneuma (芒) / Ousia (荒) light/dark reading theme toggle (desktop + mobile)
   - Mobile navigation drawer (with 1-tap EN/中文 switcher) & collapsible mobile article TOC
   - Active section highlight in sticky TOC
   - Quiet Fontaine Easter Egg drawer (3-scene Neuvillette & Furina tribute) */

(function () {
  var root = document.documentElement;
  var THEME_KEY = "lean-cn-law-arkhe";
  var isEn = (root.lang || "").toLowerCase().indexOf("en") === 0;

  function syncThemeButtons(mode) {
    var btns = document.querySelectorAll(".theme-toggle");
    Array.prototype.forEach.call(btns, function (btn) {
      var label = btn.querySelector(".arkhe-label");
      if (label) {
        if (isEn) {
          label.textContent = mode === "ousia" ? "Ousia" : "Pneuma";
        } else {
          label.textContent = mode === "ousia" ? "荒" : "芒";
        }
      }
      btn.setAttribute(
        "aria-label",
        isEn
          ? (mode === "ousia" ? "Switch to light mode (Pneuma)" : "Switch to dark mode (Ousia)")
          : (mode === "ousia" ? "切换为日间浅色阅读（芒）" : "切换为夜间深蓝阅读（荒）")
      );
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

  document.addEventListener("DOMContentLoaded", function () {
    var currentMode = root.getAttribute("data-theme") === "ousia" ? "ousia" : "pneuma";
    var header = document.querySelector(".site-header");
    var headerInner = header ? header.querySelector(".header-inner") : null;
    var desktopNav = header ? header.querySelector(".header-nav") : null;

    // Build mobile header controls (1-tap language switch + theme toggle + 2-line menu drawer)
    if (header && headerInner && desktopNav) {
      var controls = document.createElement("div");
      controls.className = "header-mobile-controls";

      var desktopLang = desktopNav.querySelector(".lang-switch");
      if (desktopLang) {
        controls.appendChild(desktopLang.cloneNode(true));
      }

      var mobileThemeBtn = document.createElement("button");
      mobileThemeBtn.className = "theme-toggle";
      mobileThemeBtn.type = "button";
      mobileThemeBtn.innerHTML =
        '<span class="arkhe-dot"></span><span class="arkhe-label">' + (isEn ? "Pneuma" : "芒") + "</span>";
      mobileThemeBtn.addEventListener("click", toggleTheme);

      var menuBtn = document.createElement("button");
      menuBtn.className = "menu-toggle";
      menuBtn.type = "button";
      menuBtn.setAttribute("aria-label", isEn ? "Open navigation menu" : "展开导航菜单");
      menuBtn.setAttribute("aria-expanded", "false");
      menuBtn.innerHTML = "<span></span><span></span>";

      controls.appendChild(mobileThemeBtn);
      controls.appendChild(menuBtn);
      headerInner.appendChild(controls);

      var drawer = document.createElement("nav");
      drawer.className = "mobile-nav-drawer";
      drawer.setAttribute("aria-label", isEn ? "Mobile navigation" : "移动端导航");
      var drawerInner = document.createElement("div");
      drawerInner.className = "mobile-nav-inner";
      Array.prototype.forEach.call(desktopNav.querySelectorAll("a:not(.lang-switch)"), function (a) {
        var clone = a.cloneNode(true);
        clone.addEventListener("click", function () {
          header.classList.remove("is-menu-open");
          menuBtn.setAttribute("aria-expanded", "false");
        });
        drawerInner.appendChild(clone);
      });
      drawer.appendChild(drawerInner);
      header.appendChild(drawer);

      menuBtn.addEventListener("click", function () {
        var open = header.classList.toggle("is-menu-open");
        menuBtn.setAttribute("aria-expanded", open ? "true" : "false");
      });
    }

    var desktopToggle = document.getElementById("themeToggle");
    if (desktopToggle) {
      desktopToggle.addEventListener("click", toggleTheme);
    }
    applyTheme(currentMode);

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
