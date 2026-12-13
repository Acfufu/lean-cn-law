/* Review records are static. Free text never leaves the browser. */
(() => {
  "use strict";
  const $ = id => document.getElementById(id);
  const data = JSON.parse($("review-data").textContent);
  const en = document.documentElement.lang === "en";
  const t = (zh, english) => en ? english : zh;
  const root = $("review");
  const esc = value => String(value ?? "").replace(/[&<>"']/g, c =>
    ({"&":"&amp;", "<":"&lt;", ">":"&gt;", '"':"&quot;", "'":"&#39;"})[c]);
  const link = (href, text) => /^https:\/\/github\.com\//.test(href)
    ? '<a target="_blank" rel="noopener noreferrer" href="'+esc(href)+'">'+esc(text)+' ↗</a>' : "";
  const fmt = n => n.toLocaleString("en-US");
  const options = values => values.map(v => '<option value="'+esc(v[0])+'">'+esc(v[1])+'</option>').join("");
  const list = items => [...new Set(items)].sort((a,b) => a.localeCompare(b,"zh-CN"));
  const kinds = {
    duty:t("义务","Duty"), prohibition:t("禁止","Prohibition"), permission:t("许可","Permission"),
    right:t("权利","Right"), power:t("权力","Power"), exemption:t("豁免","Exemption"),
    staleName:t("机构旧称","Former name"), conflictingDefinition:t("定义差异","Definition"),
    danglingRef:t("引用待核","Reference"), refToInactive:t("引用旧法","Old reference"),
    punctuation:t("标点","Punctuation"), work:t("专题工作","Related work"),
    opinion:t("社区意见","Comment"), self:t("作者自查","Self-review"),
    independent:t("独立法学复核","Independent review"), adopted:t("维护者已采纳","Adopted"),
    claim:t("有人认领","Claimed"), objection:t("异议","Objection"), revision:t("模型已修订","Revised"),
    decision:t("已有处理结果","Decision"), confirmed:t("已复核","Reviewed"), reopened:t("重新复核","Reopened")
  };
  const questions = [
    t("原文支持结论吗？","Does the law support this reading?"),
    t("两条规定冲突吗？","Do these two provisions conflict?"),
    t("计算结果合理吗？","Does this calculation hold up?"),
    t("名称和引用对吗？","Are names and citations accurate?")
  ];
  const tabSubs = [
    t("核对条件、但书与司法解释","Check conditions & exceptions"),
    t("补充条文配对 · 非漏洞统计","Supplementary pairs · not defect count"),
    t("核对单位、上下限与临界点","Check units, caps & thresholds"),
    t("含行政法规静态检查","Incl. admin-reg static checks")
  ];
  const tabHints = [
    t("对照官方条文原文与触发情形，核查机器推导是否遗漏了适用前提、但书例外或现行司法解释。",
      "Compare the verbatim provision and concrete scenario to see whether the reading overlooks a precondition, statutory exception, or active judicial interpretation."),
    t("本栏收录补充的规范配对核对任务（含同条不同款）（并非法律漏洞统计）：请并排核对两条规定的主体、行为与时间前提，判断二者属于义务与后果、一般与例外，还是在同一情形下确有冲突。",
      "Supplementary provision pairs, including pairs within one article (not a statutory defect count): compare both provisions side by side to check whether they cover different conditions, form a rule-and-exception pair, or conflict in the same scenario."),
    t("核对条文中的金额单位、上下限与临界点，重点检查边界算例的前提在现行法下能否同时成立。",
      "Verify monetary units, floors, ceilings, and threshold transitions, and check whether the boundary assumptions can hold simultaneously under current law."),
    t("涵盖全国性法律与行政法规静态检查任务：核对条文中的机构名称、术语定义以及跨法引用是否与现行有效版本一致。",
      "Includes national-statute and administrative-regulation static checks: verify agency names, term definitions, and cross-references against current official editions.")
  ];
  const records = data.groups.flat();
  const ids = new Map();
  for(const r of records) for(const id of [r.id,...(r.aliases || [])]) ids.set(id,r);
  const groupOf = r => data.groups.findIndex(g => g.includes(r));
  const closed = r => ["confirmed","independent","adopted","decision"].includes(r.status);
  const pending = r => !closed(r);
  const pilotIds = new Set(data.pilot);
  const parts = r => [r,...(r.other || [])];
  const proof = r => parts(r).some(x=>x.proof);
  const opinion = r => r.links?.some(x=>["opinion","self","objection"].includes(x.kind));
  const byHash = () => ids.get(location.hash.slice(1));
  const heading = (title, action, url) => '<div class="rv-head"><h1>'+title+
    '</h1><a class="action-primary" href="'+url+'">'+action+' →</a></div>';
  // Only opaque keys are kept between visits. Notes stay in memory until exported.
  const storageKey = "cnlaw.review.done";
  function completed(){
    try {return new Set(JSON.parse(localStorage.getItem(storageKey) || "[]"));}
    catch {return new Set();}
  }
  let done = completed();
  function remember(row, value){
    for(const key of completed()) done.add(key);
    if(value) done.add(row.key); else done.delete(row.key);
    try {localStorage.setItem(storageKey,JSON.stringify(records.filter(r=>done.has(r.key)).map(r=>r.key)));}
    catch { /* Storage can be disabled. */ }
  }
  const claimed = r => pending(r) && r.claimed && r.status!=="reopened";
  const todo = r => pending(r) && !claimed(r) && !done.has(r.key);
  const seenKey = "cnlaw.review.seen";
  let seen = new Set();
  try {
    seen = new Set(JSON.parse(localStorage.getItem(seenKey) || "[]"));
    if(!data.practice) localStorage.setItem(seenKey,JSON.stringify(records.filter(pending).map(r=>r.key)));
  } catch { /* The queue also works offline without storage. */ }
  const fresh = r => seen.size>0 && !seen.has(r.key) && pending(r);
  const priority = r => (r.status==="reopened"?16:0)+(fresh(r)?8:0)+(r.high?4:0)+
    (pilotIds.has(r.id)?2:0)+(opinion(r)?0:1);
  const rank = (a,b) => priority(b)-priority(a);
  const title = r => r.sides ? r.sides.map(s=>s.label).join("　/　")+"　"+r.actor : r.headline;
  const feedback = r => link(data.repo+(r.sides ? "discussions/1023#discussioncomment-20350745" : "issues/"+r.issue),
    t("前往 GitHub 讨论区留言","Post in GitHub discussion"));
  const filters = records => '<select id="dep" aria-label="'+t("部门","Field")+'">'+options(
    [["",t("全部领域","All fields")],...list(records.map(r=>r.dep)).map(d=>[d,d])])+'</select>';
  const quote = s => '<blockquote lang="zh-CN">'+esc(s)+'</blockquote>';
  const para = (label, s) => s ? '<h3>'+label+'</h3><p lang="zh-CN">'+esc(s)+'</p>' : "";
  function sides(row) {
    return '<div class="rv-pair">'+row.sides.map(side => {
      const fields = [t("条件","Conditions"),t("例外","Exceptions"),t("期限","Time"),t("数量","Amount"),t("范围","Scope")];
      let body = side.matches.length === 1 ? side.matches[0].map((v,i) => {
        const value = Array.isArray(v) ? v.join(" / ") : v;
        return value ? '<p><b>'+fields[i]+'</b>　'+esc(value)+'</p>' : "";
      }).join("") : '<p>'+t("请查阅原文确认条件和例外。","Missing or ambiguous rule. Please check the source.")+'</p>';
      return '<article><h3>'+esc(side.label)+'　'+kinds[side.kind]+'</h3>'+quote(side.quote)+body+
        link(side.url,t("查阅完整条文","Full provision"))+'</article>';
    }).join("")+'</div>';
  }
  function source(r){
    return (r.quote ? quote(r.quote) : "")+
      para(t("具体情形","Example"),r.example)+para(t("另一种理解","Another reading"),r.objection)+
      para(t("待核对的推理","Reasoning to check"),r.summary!==r.example ? r.summary : "")+
      '<div class="rv-links">'+link(r.url,r.number?t("查看研究报告","Report"):t("查阅原文","Source"))+
      (r.proof ? link(data.repo+"blob/main/"+r.proof+(r.line?"#L"+r.line:""),t("查看证明","Proof")) : "")+
      (r.related || []).filter(id=>ids.has(id)&&ids.get(id)!==ids.get(r.id)).map(id=>
        '<a href="review.html#'+esc(id)+'">'+t("相关问题","Related question")+'</a>').join("")+'</div>';
  }
  function detail(r){
    const work=(r.links || []).map(l=>link(data.repo+l.source,kinds[l.kind]+" #"+l.source.split("/")[1].split("#")[0])+
      (l.pr ? "　"+link(data.repo+"pull/"+l.pr,"PR #"+l.pr) : "")+
      (l.note ? '<p>'+esc(l.note)+'</p>' : "")+(l.reason ? '<p>'+esc(l.reviewer)+" · "+esc(l.reason)+'</p>' : "")).join("　");
    return (r.sides ? sides(r) : source(r))+(r.other || []).map(x=>
      '<details class="rv-more"><summary>'+esc(x.headline || x.title)+'</summary>'+source(x)+'</details>').join("")+
      (work ? '<div class="rv-links">'+work+'</div>' : "");
  }

  function index(){
    const searchable = new Map(records.map(r=>[r.id,JSON.stringify(r).toLowerCase()]));
    const states = [[t("待复核","To review"),todo],[t("我已记录","Done on this device"),r=>pending(r)&&done.has(r.key)],
      [t("社区已复核","Reviewed by community"),closed],[t("有人认领","Claimed"),claimed],[t("全部","All"),()=>true]];
    const fields = [[t("全部材料","All evidence"),()=>true],[t("附有证明","With proofs"),proof],
      [t("有社区意见","With comments"),opinion],[t("未附证明","No linked proof"),r=>!proof(r)]];
    const pairTotal = data.groups[1].length;
    const adminTotal = data.groups[3].filter(r => r.dep === "行政法规").length;
    const ledgerTotal = data.groups[0].length + data.groups[2].length + data.groups[3].filter(r => r.dep !== "行政法规").length;
    const scopeNote = en
      ? '<p class="rv-scope-note"><strong>Counting note:</strong> These numbers track review tasks grouped by question type, not statutory defect counts. “Do these two provisions conflict?” lists <strong>'+fmt(pairTotal)+' supplementary provision pairs, including pairs within one article</strong>, and “Are names and citations accurate?” also includes '+fmt(adminTotal)+' administrative-regulation static checks. For the authoritative '+fmt(ledgerTotal)+'-item deduplicated defect ledger, visit the <a href="'+esc(data.reviewCenter)+'">Defect Review Center →</a></p>'
      : '<p class="rv-scope-note"><strong>口径说明：</strong>上方数字代表按问题归类的待核对任务数，不等同于已认定或疑似法律漏洞总数。「两条规定冲突吗？」中的 <strong>'+fmt(pairTotal)+' 组条文配对</strong>属于补充的规范配对核对任务（含同条不同款），「名称和引用对吗？」另含 '+fmt(adminTotal)+' 项行政法规静态检查；权威的 '+fmt(ledgerTotal)+' 项五通道去重缺陷台账，请见 <a href="'+esc(data.reviewCenter)+'">《疑似漏洞复核中心》→</a></p>';
    root.innerHTML=heading(t("按问题复核法条","Review Provisions by Question"),t("抽三题试试","Try 3 questions"),"pilot.html")+
      '<p class="rv-lead">'+t("点「进入核对」，写一句您发现的问题即可。您可以复制给协作者，也可以自行在 GitHub 留言。草稿留在当前页面，离开前可导出。",
        "Open an item and write even one sentence. Copy it for a collaborator or post on GitHub yourself. Export drafts before leaving this page.")+'</p>'+
      '<nav class="rv-tabs" aria-label="'+t("问题分类","Question categories")+'">'+questions.map((q,i)=>'<button><strong>'+q+'</strong><small class="rv-tab-sub">'+tabSubs[i]+'</small><span></span></button>').join("")+'</nav>'+
      scopeNote+'<p class="rv-tab-hint" id="tabHint"></p>'+
      '<div class="rv-bar rv-search"><input id="q" type="search" aria-label="'+t("搜索","Search")+
      '" placeholder="'+t("搜法名、条号或关键词","Search statute, article, or keyword")+'">'+filters(records)+
      '<select id="material" aria-label="'+t("材料","Evidence")+'">'+options(fields.map(([s],i)=>[i,s]))+'</select>'+
      '<select id="state" aria-label="'+t("进度","Status")+'">'+options(states.map(([s],i)=>[i,s]))+'</select>'+
      '<button id="clear">'+t("重置筛选","Reset")+'</button></div><div id="list"></div>'+
      '<div class="rv-pages"><button id="prev">'+t("上一页","Previous")+'</button><span id="page" aria-live="polite"></span>'+
      '<button id="next">'+t("下一页","Next")+'</button></div>'+
      '<div class="rv-links"><a href="'+esc(data.reviewCenter)+'">'+t("返回《疑似漏洞复核中心》","Back to Defect Review Center")+' →</a>'+
      link(data.repo+"blob/main/docs/"+(en?"en/":"")+"review/examples.md",t("阅读三个复核示例","Read three worked examples"))+
      link(data.repo+"discussions/1023#discussioncomment-20350745",t("参与社区讨论","Join discussion"))+'</div>';
    const tabs = root.querySelectorAll(".rv-tabs button");
    let group=0, page=0;
    function draw(n=0, target=null){
      const terms=$("q").value.toLowerCase().trim().split(/\s+/);
      const matches = r => (!target || r===target) && states[$("state").value][1](r) &&
        fields[$("material").value][1](r) && (!$("dep").value || r.dep===$("dep").value) &&
        terms.every(word=>searchable.get(r.id).includes(word));
      const groups=data.groups.map(g=>g.filter(matches));
      tabs.forEach((tab,i)=>{
        tab.setAttribute("aria-pressed",group===i);
        tab.querySelector("span").textContent=fmt(groups[i].length);
      });
      $("tabHint").textContent=tabHints[group];
      const found=groups[group].sort(rank);
      page=Math.min(n,Math.max(0,Math.ceil(found.length/12)-1));
      $("page").textContent=(page+1)+" / "+Math.max(1,Math.ceil(found.length/12));
      $("prev").disabled=!page;
      $("next").disabled=(page+1)*12>=found.length;
      $("page").parentNode.hidden=found.length<=12;
      $("list").innerHTML=found.slice(page*12,page*12+12).map(r=>{
        const label=kinds[r.status] || (claimed(r)?kinds.claim:"") || (done.has(r.key)?t("我已记录","Done by me"):fresh(r)?t("新发现","New"):"");
        return '<details class="rv-entry" id="r-'+esc(r.id)+'"><summary><span><strong>'+esc(r.title)+'</strong>'+
          '<span class="rv-desc">'+esc(title(r))+'</span></span><span class="rv-label">'+esc(label)+'</span></summary>'+
          '<div class="rv-content">'+(r.date?'<p>'+t("所列版本施行日　","Listed edition effective ")+esc(r.date)+'</p>':"")+detail(r)+
          '<div class="rv-links">'+(pending(r)?'<a class="action-primary" href="pilot.html#'+esc(r.id)+'">'+
          t("进入核对","Review this item")+' →</a>':"")+feedback(r)+'</div></div></details>';
      }).join("") || '<p>'+t("当前筛选条件下暂无待核对的问题，可点「重置筛选」或切换其他状态查看。","No matching questions under the current filters—reset filters or switch status to view more.")+'</p>';
      if(target){
        const entry=$("r-"+target.id);
        entry.open=true;
        entry.scrollIntoView();
      }
    }
    function reset(){
      $("q").value=$("dep").value="";
      $("material").value=$("state").value="0";
    }
    function route(){
      const row=byHash();
      reset();
      if(row){
        group=groupOf(row);
        $("state").value=closed(row)?"2":claimed(row)?"3":todo(row)?"0":"1";
        $("q").value=row.id;
      }
      draw(0,row);
    }
    function unlink(){
      if(location.hash){history.replaceState(null,"",location.href.split("#")[0]);$("q").value="";}
    }
    tabs.forEach((tab,i)=>tab.onclick=()=>{unlink();group=i;draw();});
    for(const id of ["q","dep","material","state"]) $(id).oninput=()=>{
      if(location.hash)history.replaceState(null,"",location.href.split("#")[0]);
      draw();
    };
    $("clear").onclick=()=>{unlink();reset();draw();};
    for(const [id,k] of [["next",1],["prev",-1]]) $(id).onclick=()=>{draw(page+k);$("q").scrollIntoView();};
    window.addEventListener("hashchange",route);
    window.addEventListener("pageshow",e=>{if(e.persisted){done=completed();draw(page);}});
    route();
  }
  function pilot(){
    const pairChoices=[["duty",t("义务与相应责任","Duty and consequence")],
      ["exception",t("一般规定与例外","General rule and exception")],
      ["separate",t("适用情形不同","Different conditions")],["compatible",t("可以同时遵守","Compatible")],
      ["priority",t("有明确的优先规定","Resolved by priority")],["conflict",t("同一情形下疑似冲突","Potential conflict")],
      ["model",t("摘录或理解有误","Reading or extraction error")],["unknown",t("材料不足，需要进一步核对","More evidence needed")]
    ];

    function choices(r){
      return r.sides ? pairChoices : [
        ["yes",t("是，原文支持","Yes, supported by text")],["no",t("否，原文不支持","No, not supported")],
        ["depends",t("需结合具体条件判断","Depends on specific conditions")],["unknown",t("材料不足，需进一步核对","More evidence needed")]
      ];
    }
    const first=byHash();
    const pool=first ? data.groups[groupOf(first)].filter(pending) : data.pilot.map(id=>ids.get(id)).filter(pending);
    const drafts=new Map();
    const version="review-2/"+data.edition;
    // The preparation file can grow when the reviewer adds an answer and exports
    // citations. Each UTF-16 unit needs at most six bytes as a JSON escape.
    const noteLimit=10000;
    const maxImportBytes=5000000+records.length*(2*noteLimit*6+10000);
    let batch=[], i=0, dirty=false, imported=false;
    root.innerHTML=heading(t("三题一轮 · 法条复核试点","Three-Question Review Pilot"),t("返回问题列表","All questions"),"review.html")+
      '<p class="rv-lead">'+t("只说一句也可以。写下您注意到的条件、例外或疑问，点「复制给协作者」即可自行转交，无需 GitHub。是否公开、如何署名由您决定。草稿仅留在当前页面，离开前请导出。",
        "One sentence is enough. Note a condition, exception or question, then copy it for a collaborator. You choose whom to send it to, whether to publish and how to be credited. No GitHub account needed. Export drafts before leaving this page.")+'</p>'+
      '<div class="rv-bar rv-travel">'+filters(pool)+'<span id="position"></span><button id="resume" hidden>'+t("返回抽题","Back to sampling")+'</button>'+
      '<button id="prev">'+t("上一题","Previous")+'</button>'+
      '<button id="next">'+t("换一题","Skip")+'</button><div id="done" role="status"></div></div>'+
      '<section id="task"><div id="case"></div><div class="rv-form">'+
      '<div id="materials" hidden><h3>'+t("AI 备料 · 待你核对","AI notes for you to verify")+'</h3><p id="preparation"></p></div>'+
      '<fieldset id="decision"></fieldset><textarea id="why" rows="3" maxlength="10000" aria-label="'+
      t("你的意见或疑问","Your comment or question")+'" placeholder="'+t("哪一句规定影响判断？可先写一句。记录完整判断时请注明依据和版本。","Which wording matters? One sentence is enough. For a full assessment, include the provision and edition.")+'"></textarea>'+
      '<div class="rv-bar"><button class="action-primary" id="handoff">'+t("复制给协作者","Copy for a collaborator")+'</button>'+
      '<button id="prepare">'+t("复制给 AI 备料","Copy question for AI research")+'</button></div>'+
      '<p class="rv-lead">'+t("给 AI 的材料只含公开题目和依据。选择判断并写明理由后，还可记下完整答案或复制意见。","The AI prompt includes only public material. Choose an assessment and add reasons to save or copy a full answer.")+'</p>'+
      '<div class="rv-bar"><button id="finish">'+t("记下这一题","Save this answer")+'</button>'+
      '<button id="copy">'+t("复制意见","Copy my comment")+'</button><span id="post"></span></div>'+
      '<p id="copyStatus" role="status"></p><textarea id="manualCopy" rows="7" readonly hidden aria-labelledby="copyStatus"></textarea></div></section>'+
      '<div id="end" hidden></div><div class="rv-bar rv-files">'+
      '<button id="save">'+t("导出我的记录","Export notes")+'</button><button id="load">'+t("导入记录","Import notes")+
      '</button><input id="file" type="file" accept=".json" hidden><select id="history" aria-label="'+t("查看记录","My notes")+
      '"></select><span id="message" role="status"></span></div>';
    const valid=x=>!!(x?.choice && x.reason.trim());
    function progress(){
      const count=[...drafts.values()].filter(x=>x.finished).length;
      const lit=count===0 ? 0 : (count-1)%3+1;
      $("done").innerHTML='<span>'+t("已记录 ","Recorded ")+count+t(" 题","")+'</span>'+
        [1,2,3].map(k=>'<i aria-hidden="true" class="'+(lit>=k?"filled":"")+'"></i>').join("")+
        (lit===3 ? '<b>'+t("一轮完成！","Round complete!")+'</b>' : "");
      $("history").innerHTML=options([["",t("回看我的记录","Revisit notes")],...[...drafts.keys()].map((id,k)=>[id,(k+1)+" · "+ids.get(id).title])]);
      $("history").hidden=$("save").disabled=!drafts.size;
    }
    function controls(){
      const draft=drafts.get(batch[i].id);
      $("handoff").disabled=!draft?.reason.trim();
      $("finish").disabled=$("copy").disabled=!valid(draft);
      $("finish").textContent=draft?.finished ? t("继续下一题 →","Continue →") : t("记下这一题","Save this answer");
    }
    function show(){
      const r=batch[i];
      clearCopy();
      $("dep").hidden=imported;
      $("resume").hidden=!imported;
      $("position").textContent=imported && r ? t("导入 ","Imported ")+(i+1)+" / "+batch.length : "";
      $("task").hidden=!r;
      $("end").hidden=!!r;
      $("prev").disabled=i===0;
      $("next").textContent=imported || drafts.get(r?.id)?.finished?t("下一题 →","Next →"):t("换一题","Skip");
      $("next").disabled=!r || (imported ? i===batch.length-1 : batch.length<2 && !drafts.get(r.id)?.finished);
      progress();
      if(!r){
        $("end").textContent=imported ? t("已到导入记录末尾，可回看或导出。","End of imported notes. Revisit or export them below.") :
          t("这一批题目已全部核对完毕，可切换其他法律部门或返回问题列表继续。","You’ve completed this set—switch fields or return to all questions to keep going.");
        return;
      }
      const draft=drafts.get(r.id);
      $("case").innerHTML='<h2 tabindex="-1">'+(r.sides?t("两条规定能同时遵守吗？","Can both rules be followed?"):questions[groupOf(r)])+'</h2><h3>'+esc(r.title)+'</h3>'+
        '<p>'+esc(r.sides ? r.actor : r.headline)+(r.date?'　·　'+t("所列版本施行日 ","Listed edition effective ")+esc(r.date):"")+'</p>'+detail(r);
      $("post").innerHTML=feedback(r);
      $("materials").hidden=!draft?.preparation;
      $("preparation").textContent=draft?.preparation || "";
      $("decision").innerHTML='<legend>'+t("你的判断","Your assessment")+'</legend>'+choices(r).map(([v,s])=>
        '<label><input type="radio" name="decision" value="'+v+'"'+(draft?.choice===v?" checked":"")+'><span>'+s+'</span></label>').join("");
      $("why").value=draft?.reason || "";
      controls();
    }
    function start(target){
      imported=false;
      batch=pool.filter(r=>!$("dep").value || r.dep===$("dep").value).filter(r=>todo(r)&&!drafts.get(r.id)?.finished);
      for(let k=batch.length-1;k>0;k--){
        const j=Math.floor(Math.random()*(k+1));
        [batch[k],batch[j]]=[batch[j],batch[k]];
      }
      batch.sort(rank);
      if(target && pending(target)) batch=[target,...batch.filter(x=>x!==target)];
      i=0;show();
    }
    function edit(){
      const row=batch[i], id=row.id, choice=$("decision").querySelector(":checked")?.value || "", reason=$("why").value;
      clearCopy();
      if(drafts.get(id)?.finished || done.has(row.key)) remember(row,false);
      if(choice || reason || drafts.get(id)?.preparation) drafts.set(id,{...drafts.get(id),id,key:row.key,choice,reason,finished:false});
      else drafts.delete(id);
      dirty=true; $("message").textContent=t("尚未导出","Not exported"); progress(); controls();
    }
    function advance(){
      if(imported){i++;show();window.scrollTo(0,0);return;}
      const next=batch.findIndex((x,k)=>k>i && !drafts.get(x.id)?.finished && todo(x));
      const wrap=batch.findIndex(x=>!drafts.get(x.id)?.finished && todo(x));
      i=next>=0?next:wrap>=0?wrap:batch.length;
      show();window.scrollTo(0,0);
    }
    $("decision").onchange=$("why").oninput=edit;
    $("dep").onchange=()=>start();
    $("resume").onclick=()=>start();
    $("next").onclick=advance;
    $("prev").onclick=()=>{i--;show();};
    $("history").onchange=()=>{
      const r=ids.get($("history").value);
      if(!r)return;
      if(imported){i=batch.indexOf(r);show();}
      else {$("dep").value="";start(r);}
      window.scrollTo(0,0);
    };
    $("finish").onclick=()=>{
      const row=batch[i],draft=drafts.get(row.id);
      if(draft.finished){advance();return;}
      draft.finished=true;dirty=true;
      remember(row,true);progress();controls();
      $("done").classList.remove("celebrate");
      void $("done").offsetWidth;
      $("done").classList.add("celebrate");
      window.scrollTo(0,0);
      $("message").textContent=t("尚未导出","Not exported");
      $("next").disabled=imported && i===batch.length-1;
      $("next").textContent=t("下一题 →","Next →");
    };
    function clearCopy(){
      $("copyStatus").textContent=$("manualCopy").value="";
      $("manualCopy").hidden=true;
    }
    async function copyText(text){
      const row=batch[i];
      clearCopy();
      try {
        await navigator.clipboard.writeText(text);
        if(batch[i]===row) $("copyStatus").textContent=t("已复制，尚未发送。","Copied. Nothing has been sent.");
      } catch {
        if(batch[i]!==row)return;
        $("copyStatus").textContent=t("请手动复制以下全文。","Please copy the full text below.");
        const box=$("manualCopy");
        box.hidden=false; box.value=text; box.focus(); box.select();
      }
    }
    function context(r){
      const links=(r.sides || parts(r)).flatMap(x=>[
        x.url, x.proof && data.repo+"blob/main/"+x.proof+(x.line?"#L"+x.line:"")
      ]).filter(Boolean);
      return [r.title,questions[groupOf(r)],title(r),t("编号 ","ID ")+r.id,
        "https://lean-cn-law.com/"+(en?"en/":"")+"review.html#"+r.id,
        r.date && t("所列版本施行日 ","Listed edition effective ")+r.date,
        t("语料版本 ","Corpus revision ")+r.edition,
        t("核对材料","Source material"),...new Set(links)].filter(Boolean);
    }
    $("prepare").onclick=()=>{
      const r=batch[i];
      return copyText([t("请核对官方原文、有效版本、例外和相关司法解释，附出处与链接，标出未核实处。只向我提一个会改变判断的具体问题，结论由我作出，暂不发布。",
        "Check official texts, applicable editions, exceptions and judicial interpretations. Cite sources and flag uncertainties. Ask me one question that could change the outcome. Leave the judgment to me and keep it private."),
        ...context(r),...(r.sides ? r.sides.map(s=>s.label+" "+s.quote) : [r.quote,r.example,r.objection,r.summary])
      ].filter(Boolean).join("\n"));
    };
    $("handoff").onclick=()=>{
      const r=batch[i], x=drafts.get(r.id);
      return copyText([t("请先和我确认是否转交、公开以及如何署名。","Check with me before forwarding, publishing or crediting me."),
        ...context(r),choices(r).find(c=>c[0]===x.choice)?.[1],t("我的原话","My own words"),x.reason
      ].filter(Boolean).join("\n"));
    };
    $("copy").onclick=()=>{
      const r=batch[i], x=drafts.get(r.id);
      return copyText([...context(r),choices(r).find(c=>c[0]===x.choice)[1],x.reason].join("\n"));
    };
    $("save").onclick=()=>{
      const payload={version,records:[...drafts.values()].map(x=>{
        const row=ids.get(x.id);
        return {...x,law:row.title,question:title(row),sources:row.sides?row.sides.map(s=>s.url):[row.url || row.proof]};
      })};
      const a=document.createElement("a");
      a.href=URL.createObjectURL(new Blob([JSON.stringify(payload,null,2)],{type:"application/json"}));
      a.download="legal-review-"+data.date+".json";a.click();
      setTimeout(()=>URL.revokeObjectURL(a.href),5000);
      dirty=false; $("message").textContent=t("已导出","Exported");
    };
    $("load").onclick=()=>$("file").click();
    $("file").onchange=async()=>{
      const file=$("file").files[0];if(!file)return;
      try {
        if(file.size>maxImportBytes)throw Error();
        const p=JSON.parse(await file.text());
        if(p.version!==version || !Array.isArray(p.records))throw Error();
        const next=new Map();
        let skipped=0;
        for(const x of p.records){
          const r=ids.get(x.id);
          if(!r || r.id!==x.id || r.key!==x.key || closed(r)){skipped++;continue;}
          if(next.has(x.id) || (x.choice!=="" && !choices(r).some(c=>c[0]===x.choice)) ||
            typeof x.reason!=="string" || x.reason.length>noteLimit || typeof x.finished!=="boolean" ||
            (x.preparation!==undefined && (typeof x.preparation!=="string" || x.preparation.length>noteLimit)) ||
            (x.finished && !valid(x))) throw Error();
          next.set(x.id,{id:x.id,key:x.key,choice:x.choice,reason:x.reason,finished:x.finished,preparation:x.preparation});
        }
        if(next.size){
          if(dirty && !confirm(t("用导入的记录替换尚未导出的内容？","Replace unexported notes?")))return;
          drafts.clear(); next.forEach((x,k)=>drafts.set(k,x));
          dirty=false; $("dep").value="";
          imported=true; batch=[...next.keys()].map(id=>ids.get(id)); i=0; show(); window.scrollTo(0,0);
        }
        $("message").textContent=t("已导入 ","Imported ")+next.size+(skipped?t(" 题（另有已复核或材料更新，已跳过 "," items (skipped ")+skipped+t(" 题）"," closed or updated)") : t(" 题"," items"));
      } catch {
        $("message").textContent=t("文件格式或版本不符，保留当前记录。","File or version mismatch. Current notes kept.");
      } finally {$("file").value="";}
    };
    window.addEventListener("beforeunload",e=>{if(dirty){e.preventDefault();e.returnValue="";}});
    if(first && closed(first)){
      location.replace("review.html#"+first.id);
      return;
    }
    start(first);
  }
  if(data.practice) pilot(); else index();

  if(location.protocol.startsWith("http")){
    async function refresh(){
      if(document.hidden || $("refresh")) return;
      try {
        const response=await fetch((en?"../":"")+"review-version.json",{cache:"no-store"});
        if(!response.ok || await response.json()===data.revision) return;
        const b=document.createElement("button");
        b.id="refresh";
        b.textContent=t("清单有变化，查看最新任务","Queue updated · Reload");
        b.onclick=()=>location.reload();
        root.prepend(b);
      } catch { /* Keep the current page usable offline. */ }
    }
    document.addEventListener("visibilitychange",refresh);
    setInterval(refresh,120000);
  }
})();
