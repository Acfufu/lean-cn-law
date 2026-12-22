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
  const link = (href, text) => (/^https:\/\/github\.com\//.test(href) ||
      href === "https://www.cac.gov.cn/2018-03/22/c_1122572643.htm")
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
  const normQuestion = r => r.kind?.startsWith("norm_verify/");
  // A model source link is evidence for a reading, not a proof of that reading.
  const proof = r => parts(r).some(x=>x.proof && !normQuestion(x));
  const needsProof = r => !!(r.evidence?.files?.length || r.evidence?.theorems?.length ||
    [...parts(r),...(r.evidence?.extra || [])].some(x=>x.proof || x.supportFile || x.theorems?.length || x.support?.length));
  // Default Pages tracks material reviews. Explicit or partial proof metadata
  // opts the page into strict proof handling, including missing/malformed rows.
  const proofReview = Object.prototype.hasOwnProperty.call(data,"proofReview") ||
    records.some(r=>Object.prototype.hasOwnProperty.call(r,"proofVersion"));
  const tracksProof = r => proofReview && needsProof(r);
  const materialReview = t("本页未启用逐题证明版本核验。保存、回查和进度仅代表材料判断，不代表当期证明已核验。",
    "Proof-version checking is not enabled on this page. Saved answers, revisits and progress concern the material only; they do not verify the current proof.");
  const modeNotice = !proofReview && records.some(needsProof)?'<p class="rv-scope-note">'+materialReview+'</p>':"";
  const hex = (value,n) => typeof value==="string" && value.length===n && new RegExp("^[0-9a-f]{"+n+"}$").test(value);
  // Mirror coverage_parts for the public card, including evidence-only sources.
  // This checks attribution, not the compiled proof or its digest.
  function attributedProof(r){
    const e=r.evidence;
    if(!Array.isArray(e?.theorems) || !Array.isArray(e.files))return false;
    const roots=new Set(), files=new Set();
    for(const part of [...parts(r),...(e.extra || [])]){
      const file=part.proof || part.supportFile;
      const names=[...(part.theorems || []),...(part.support || [])];
      if(!file && !names.length)continue;
      if(!file || !names.length)return false;
      files.add(file);
      for(const name of names)roots.add(name);
    }
    return roots.size>0 && e.theorems.every(name=>roots.has(name)) && e.files.every(file=>files.has(file));
  }
  function basis(r){
    const v=r.proofVersion;
    const known=needsProof(r) && v && typeof v==="object" && !Array.isArray(v) &&
      v.schema==="review-proof/2" && v.state==="known" &&
      ["digest","observedDigest","graphDigest"].every(k=>hex(v[k],64)) && v.digest===v.observedDigest &&
      Array.isArray(v.gaps) && !v.gaps.length &&
      v.coverage && typeof v.coverage==="object" && !Array.isArray(v.coverage) &&
      ["graph","files","sources"].every(k=>v.coverage[k]==="verified") && attributedProof(r);
    return {id:r.id,key:r.key,edition:r.edition,state:needsProof(r)?known?"known":"unknown":"none",
      proof:known?v.digest:null};
  }
  function validBasis(b){
    return b && typeof b==="object" && !Array.isArray(b) &&
      Object.keys(b).sort().join(",")==="edition,id,key,proof,state" &&
      typeof b.id==="string" && !!b.id && hex(b.key,24) && typeof b.edition==="string" && !!b.edition &&
      (b.state==="known"?hex(b.proof,64):["none","unknown"].includes(b.state) && b.proof===null);
  }
  const equalReceipt = (a,b) => validBasis(a) && validBasis(b) &&
    ["id","key","edition","state","proof"].every(k=>a[k]===b[k]);
  const sameBasis = (a,b) => equalReceipt(a,b) && a.state!=="unknown";
  function parseNotes(text){
    const value=JSON.parse(text); // Validate syntax before inspecting member names.
    const stack=[];
    let previous;
    for(const [token] of text.matchAll(/"(?:\\.|[^"\\])*"|[{}\[\]:,]/g)){
      if(token==="{" || token==="[")stack.push(token==="{"?new Set():null);
      else if(token==="}" || token==="]")stack.pop();
      else if(token===":"){
        const key=JSON.parse(previous), keys=stack[stack.length-1];
        if(keys.has(key))throw Error("Duplicate JSON member");
        keys.add(key);
      }
      previous=token;
    }
    return value;
  }
  function reusable(x,r,edition){
    if(closed(r) || x.id!==r.id || x.key!==r.key || edition!==r.edition)return false;
    // Missing historical metadata cannot establish a current proof. Default
    // material-only reuse carries no proof association.
    return x.basis ? sameBasis(x.basis,basis(r)) : !tracksProof(r);
  }
  const completionKey = r => !tracksProof(r)?r.key:basis(r).state==="known"?
    JSON.stringify([r.id,r.key,r.edition,basis(r).proof]):null;
  const opinion = r => r.links?.some(x=>["opinion","self","objection"].includes(x.kind));
  const hashId = () => {
    const raw = location.hash.slice(1);
    if(!raw) return "";
    try { return decodeURIComponent(raw); } catch { return raw; }
  };
  const byHash = () => ids.get(hashId());
  const heading = (title, action, url) => '<div class="rv-head"><h1>'+title+
    '</h1><a class="action-primary" href="'+url+'">'+action+' →</a></div>';
  const follow = data.followUp;
  // Only completion receipts are automatic. Personal text uses explicit files;
  // the old plaintext draft store is read/deleted only by a user action.
  const storageKey = "cnlaw.review.done";
  const proofStorageKey = "cnlaw.review.proof-done/1";
  const draftStorageKey = "cnlaw.review.unverified/2";
  const validSource = p => p && typeof p==="object" && !Array.isArray(p) &&
    Object.keys(p).sort().join(",")==="repository,revision" &&
    p.repository==="lean-cn-law/lean-cn-law" && hex(p.revision,40);
  const validProofFile = p => typeof p==="string" && !!p && !p.startsWith("/") &&
    !p.includes("\\") && p.split("/").every(s=>s && s!=="." && s!=="..");
  const proofURL = (source,path) => validSource(source) && validProofFile(path)?
    "https://github.com/"+source.repository+"/blob/"+source.revision+"/"+path.split("/").map(encodeURIComponent).join("/"):null;
  const validClaim = x => x && typeof x==="object" && !Array.isArray(x) &&
    Object.keys(x).sort().join(",")==="files,repository,revision,status" && x.status==="unverified" &&
    validSource({repository:x.repository,revision:x.revision}) && Array.isArray(x.files) && x.files.every(validProofFile);
  function mergeClaims(...groups){
    const claims=groups.flat().map(x=>({repository:x.repository,revision:x.revision,
      files:[...new Set(x.files)].sort(),status:"unverified"}));
    return [...new Set(claims.map(x=>JSON.stringify(x)))].sort().map(x=>JSON.parse(x));
  }
  function reportedSources(x){
    return mergeClaims(x.sourceClaims || [],validSource(x.proofSource)?[{...x.proofSource,files:x.proofFiles || []}]:[]);
  }
  function sourceClaimsNote(claims){
    return claims?.length?'<aside class="rv-source-claims"><p>'+t(
      "外部记录所列版本（来源未核实）：未证明这些提交包含原记录的依据；同版沿用只关联当前页面核实来源。",
      "Unverified source claims from external records: these revisions have not been checked against the recorded evidence. Same-version reuse uses the current page source.")+
      '</p>'+claims.map(x=>'<p>'+esc(x.revision)+' · '+x.files.map(file=>
        link(proofURL({repository:x.repository,revision:x.revision},file),file)).join("　")+'</p>').join("")+'</aside>':"";
  }
  function stored(key){
    try {const value=JSON.parse(localStorage.getItem(key) || "[]");return Array.isArray(value)?value:[];}
    catch {return [];}
  }
  function completed(){
    const legacy=new Set(stored(storageKey).filter(x=>typeof x==="string"));
    const saved=new Set(stored(proofStorageKey).filter(x=>validBasis(x)&&x.state==="known")
      .map(x=>JSON.stringify([x.id,x.key,x.edition,x.proof])));
    return new Set(records.filter(r=>tracksProof(r)?saved.has(completionKey(r)):legacy.has(r.key))
      .map(completionKey).filter(x=>x!==null));
  }
  let done = follow ? new Set() : completed();
  function remember(row, value){
    if(follow)return;
    for(const key of completed()) done.add(key);
    const key=completionKey(row);
    if(key===null)return;
    if(value) done.add(key); else done.delete(key);
    try {
      // Edit only this receipt in the latest store. The page's recognized rows
      // are not an inventory of history; retain opaque entries and other versions.
      const store=tracksProof(row)?proofStorageKey:storageKey;
      const raw=localStorage.getItem(store), saved=raw===null?[]:JSON.parse(raw);
      if(!Array.isArray(saved))return; // Preserve an unreadable/future container.
      const receipt=tracksProof(row)?basis(row):key;
      const matches=x=>tracksProof(row)?sameBasis(x,receipt):x===key;
      if(saved.some(matches)===value)return;
      localStorage.setItem(store,JSON.stringify(value?[...saved,receipt]:saved.filter(x=>!matches(x))));
    }
    catch { /* Storage can be disabled. */ }
  }
  const claimed = r => pending(r) && r.claimed && r.status!=="reopened";
  const todo = r => pending(r) && !claimed(r) && !done.has(completionKey(r));
  const seenKey = "cnlaw.review.seen";
  let seen = new Set();
  try {
    seen = new Set(JSON.parse(localStorage.getItem(seenKey) || "[]"));
    if(!data.practice && !follow) localStorage.setItem(seenKey,JSON.stringify(records.filter(pending).map(r=>r.key)));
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
  function source(r,owner=r){
    const norm = normQuestion(r);
    return (r.quote ? quote(r.quote) : "")+
      para(t("具体情形","Example"),r.example)+para(norm?t("作答提示","Answer guidance"):t("另一种理解","Another reading"),r.objection)+
      para(norm?t("技术核对依据","Technical basis"):t("待核对的推理","Reasoning to check"),r.summary!==r.example ? r.summary : "")+
      '<div class="rv-links">'+link(r.url,r.number?t("查看研究报告","Report"):t("查阅原文","Source"))+
      (r.proof ? link((proofURL(owner.proofSource,r.proof) || data.repo+"blob/main/"+r.proof)+(r.line?"#L"+r.line:""),
        validSource(owner.proofSource)?(norm?t("固定版本模型源码","Pinned model source"):t("固定版本证明","Pinned proof source")):
          t("当前源码（浮动链接，非历史证据）","Current source (floating, not historical evidence)")) : "")+
      (r.related || []).filter(id=>ids.has(id)&&ids.get(id)!==ids.get(r.id)).map(id=>
        '<a href="review.html#'+esc(id)+'">'+t("相关问题","Related question")+'</a>').join("")+'</div>';
  }
  function detail(r){
    const work=(r.links || []).map(l=>link(data.repo+l.source,kinds[l.kind]+" #"+l.source.split("/")[1].split("#")[0])+
      (l.pr ? "　"+link(data.repo+"pull/"+l.pr,"PR #"+l.pr) : "")+
      (l.note ? '<p>'+esc(l.note)+'</p>' : "")+(l.reason ? '<p>'+esc(l.reviewer)+" · "+esc(l.reason)+'</p>' : "")).join("　");
    const version=needsProof(r)?'<p class="rv-proof-version">'+(!proofReview?materialReview:basis(r).state==="known"?
      t("本题证明依据版本：","Proof evidence version: ")+esc(basis(r).proof.slice(0,16)):
      t("证明依据版本未核实：本页尚无可验证的完整依据。请先备料，点击“导出我的记录”保存未核草稿，之后可“导入记录”只读回查；不计完成，也不会自动保存笔记。",
        "Proof evidence version unverified: this page has no fully verifiable evidence. Prepare notes, then use Export notes to save an unverified draft file and Import notes for read-only history. It is not complete; personal notes are not saved automatically."))+'</p>':"";
    return version+(r.sides ? sides(r) : source(r))+(r.other || []).map(x=>
      '<details class="rv-more"><summary>'+esc(x.headline || x.title)+'</summary>'+source(x,r)+'</details>').join("")+
      (work ? '<div class="rv-links">'+work+'</div>' : "");
  }

  function index(){
    const searchable = new Map(records.map(r=>[r.id,JSON.stringify(r).toLowerCase()]));
    const states = [[t("待复核","To review"),todo],[t("我已记录","Done on this device"),r=>pending(r)&&done.has(completionKey(r))],
      [t("社区已复核","Reviewed by community"),closed],[t("有人认领","Claimed"),claimed],[t("全部","All"),()=>true]];
    const fields = [[t("全部材料","All evidence"),()=>true],[t("附有证明","With proofs"),proof],
      [t("有社区意见","With comments"),opinion],[t("未附证明","No linked proof"),r=>!proof(r)]];
    const pairTotal = data.groups[1].length;
    const adminTotal = data.groups[3].filter(r => r.dep === "行政法规").length;
    const ledgerTotal = data.groups[0].filter(r=>!normQuestion(r)).length + data.groups[2].length + data.groups[3].filter(r => r.dep !== "行政法规").length;
    const scopeNote = follow ? "" : en
      ? '<p class="rv-scope-note"><strong>Counting note:</strong> These numbers track review tasks grouped by question type, not statutory defect counts. “Do these two provisions conflict?” lists <strong>'+fmt(pairTotal)+' supplementary provision pairs, including pairs within one article</strong>, and “Are names and citations accurate?” also includes '+fmt(adminTotal)+' administrative-regulation static checks. For the authoritative '+fmt(ledgerTotal)+'-item deduplicated defect ledger, visit the <a href="'+esc(data.reviewCenter)+'">Defect Review Center →</a></p>'
      : '<p class="rv-scope-note"><strong>口径说明：</strong>上方数字代表按问题归类的待核对任务数，不等同于已认定或疑似法律漏洞总数。「两条规定冲突吗？」中的 <strong>'+fmt(pairTotal)+' 组条文配对</strong>属于补充的规范配对核对任务（含同条不同款），「名称和引用对吗？」另含 '+fmt(adminTotal)+' 项行政法规静态检查；完整的 '+fmt(ledgerTotal)+' 项跨来源合并去重总清单，请见 <a href="'+esc(data.reviewCenter)+'">《疑似漏洞复核中心》→</a></p>';
    root.innerHTML=heading(t("按问题复核法条","Review Provisions by Question"),t("抽三题试试","Try 3 questions"),"pilot.html")+
      '<p class="rv-lead">'+t("点「进入核对」，写一句您发现的问题即可。您可以复制给协作者，也可以自行在 GitHub 留言。草稿留在当前页面，离开前可导出。",
        "Open an item and write even one sentence. Copy it for a collaborator or post on GitHub yourself. Export drafts before leaving this page.")+'</p>'+
      modeNotice+
      '<div class="rv-links"><a href="cross-review.html">'+t("交叉复核工作台","Cross-review workspace")+' →</a></div>'+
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
        const label=kinds[r.status] || (claimed(r)?kinds.claim:"") || (done.has(completionKey(r))?t("我已记录","Done by me"):fresh(r)?t("新发现","New"):"");
        return '<details class="rv-entry" id="r-'+esc(r.id)+'"><summary><span><strong>'+esc(r.title)+'</strong>'+
          '<span class="rv-desc">'+esc(title(r))+'</span></span><span class="rv-label">'+esc(label)+'</span></summary>'+
          '<div class="rv-content">'+(r.date?'<p>'+t("所列版本施行日　","Listed edition effective ")+esc(r.date)+'</p>':"")+detail(r)+
          (data.verdicts && data.verdicts[r.id] ? window.practiceDetails(data.verdicts[r.id], true) : "")+
          '<div class="rv-links">'+(pending(r)?'<a class="action-primary" href="pilot.html#'+esc(r.id)+'">'+
          t("进入核对","Review this item")+' →</a>':"")+feedback(r)+'</div></div></details>';
      }).join("") || '<p>'+t("当前筛选条件下暂无待核对的问题，可点「重置筛选」或切换其他状态查看。","No matching questions under the current filters—reset filters or switch status to view more.")+'</p>';
      if(target){
        const entry=$("r-"+target.id);
        if(entry){
          entry.open=true;
          entry.scrollIntoView();
        }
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
    // Older notes are for display only. All actions and exports read current drafts.
    let drafts=new Map();
    const previous=new Map();
    const detached=new Map(); // Original ids from an explicit file; never current questions.
    const version="review-2/"+data.edition;
    const autoSessionDrafts=!proofReview;
    const sessionDraftKey="cnlaw.review.session-drafts/1:"+data.edition+":"+
      (follow?.scope || "pilot")+":"+(typeof location!=="undefined"?location.pathname:"");
    // The preparation file can grow when the reviewer adds an answer and exports
    // citations. Each UTF-16 unit needs at most six bytes as a JSON escape.
    const noteLimit=10000;
    const maxImportBytes=5000000+records.length*(3*noteLimit*6+10000);
    let batch=[], i=0, dirty=false, imported=false, restoredTarget=null;
    function clearSessionDrafts(){
      try {
        if(typeof sessionStorage!=="undefined")sessionStorage.removeItem(sessionDraftKey);
      } catch { /* Strict privacy modes or restricted webviews can block sessionStorage. */ }
    }
    function saveSessionDrafts(activeId=""){
      if(!autoSessionDrafts)return;
      if(!drafts.size){clearSessionDrafts();return;}
      try {
        if(typeof sessionStorage!=="undefined"){
          sessionStorage.setItem(sessionDraftKey,JSON.stringify({
            version,
            activeId:activeId || batch[i]?.id || "",
            records:[...drafts.values()]
          }));
        }
      } catch { /* Keep in-memory drafts usable when storage is unavailable or full. */ }
    }
    const headingText=follow ? t("按变更重新核对","Review changed questions") :
      t("三题一轮 · 法条复核试点","Three-Question Review Pilot");
    const leadText=autoSessionDrafts
      ? t("只说一句也可以。是否转交、公开及署名由您决定，无需 GitHub。未导出的草稿会在当前会话本机暂存（数据绝不自动上传），关闭标签页前请导出文件；导入的历史意见只供回查，不计完成。",
          "One sentence is enough. You choose whom to send it to, whether to publish and how to be credited. No GitHub account needed. Unexported drafts stay locally in this tab’s session storage (never uploaded automatically)—export a file before closing; imported historical opinions are read-only and do not count as complete.")
      : t("只说一句也可以。是否转交、公开及署名由您决定，无需 GitHub。笔记不会自动保存或读回，请主动导出文件；导入的历史意见只供回查，不计完成。",
          "One sentence is enough. You choose whom to send it to, whether to publish and how to be credited. No GitHub account needed. Notes are not saved or loaded automatically: export a file yourself. Imported historical opinions are read-only and do not count as complete.");
    root.innerHTML=heading(headingText,t("返回问题列表","All questions"),"review.html")+
      '<p class="rv-lead">'+leadText+'</p>'+
      modeNotice+
      '<div class="rv-bar rv-travel">'+filters(records)+'<span id="position"></span><button id="resume" hidden>'+t("返回抽题","Back to sampling")+'</button>'+
      '<button id="prev">'+t("上一题","Previous")+'</button>'+
      '<button id="next">'+t("换一题","Skip")+'</button><div id="done" role="status"></div></div>'+
      '<section id="task"><div id="case"></div><div class="rv-form" id="answerForm">'+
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
      '</button>'+(autoSessionDrafts?'<button id="resetDrafts" type="button">'+t("清空本页草稿","Clear session drafts")+'</button>':"")+
      '<input id="file" type="file" accept=".json" hidden><select id="history" aria-label="'+t("查看记录","My notes")+
      '"></select><span id="message" role="status"></span><span id="draftStorageStatus" role="status"></span></div>';
    root.insertAdjacentHTML("beforeend",'<aside id="fileHistory" hidden></aside><details><summary>'+
      t("旧版本机草稿","Drafts saved by an earlier page version")+'</summary><p>'+
      t("旧版可能已在本机明文保存草稿。仅在您点击后读取；也可直接清除，不影响完成凭据。",
        "An earlier version may have saved plaintext drafts on this device. Read them only when you choose, or clear them without changing completion receipts.")+'</p>'+
      '<button id="readStoredDrafts">'+t("读取旧版草稿（只读）","Read old drafts (read-only)")+'</button> '+
      '<button id="clearStoredDrafts">'+t("清除旧版本机草稿","Clear old drafts from this device")+'</button></details>');
    if(follow){
      $("why").insertAdjacentHTML("afterend",'<label>'+t("公开依据（每行一条，无依据请选择材料不足）",
        "Public references (one per line; without sources choose More evidence needed)")+
        '<textarea id="refs" maxlength="10000" rows="2"></textarea></label>');
      $("save").insertAdjacentHTML("afterend",'<button id="results">'+
        t("导出整批待核结果","Export batch for verification")+'</button>');
      $("refs").oninput=edit;
      $("results").onclick=exportResults;
    }
    const valid=x=>!!(x?.choice && x.reason.trim() &&
      (!follow || x.choice==="unknown" || x.references?.trim()));
    function validRecord(x,r,edition){
      return x && typeof x.id==="string" && !!x.id && x.id.length<=256 && typeof x.key==="string" && hex(x.key,24) &&
        (x.choice==="" || (r?choices(r):[...choices({}),...pairChoices]).some(c=>c[0]===x.choice)) &&
        typeof x.reason==="string" && x.reason.length<=noteLimit && typeof x.finished==="boolean" &&
        (x.preparation===undefined || typeof x.preparation==="string" && x.preparation.length<=noteLimit) &&
        (x.edition===undefined || x.edition===edition) &&
        (x.basis===undefined || validBasis(x.basis) && x.basis.id===x.id && x.basis.key===x.key && x.basis.edition===edition) &&
        (x.proofSource===undefined || validSource(x.proofSource)) &&
        (x.proofFiles===undefined || Array.isArray(x.proofFiles) && x.proofFiles.every(validProofFile)) &&
        (x.sourceClaims===undefined || Array.isArray(x.sourceClaims) && x.sourceClaims.every(validClaim)) &&
        (x.scope===undefined || hex(x.scope,64)) &&
        (x.references===undefined || typeof x.references==="string" && x.references.length<=noteLimit) &&
        (!x.finished || !!(x.choice && x.reason.trim()));
    }
    function unverified(r){return tracksProof(r) && basis(r).state!=="known";}
    function unverifiedNotice(){
      $("draftStorageStatus").textContent=t("未核草稿仅在本页，请点击“导出我的记录”保存文件；不计完成。",
        "This unverified draft is only on this page. Use Export notes to save a file; it does not count as complete.");
    }
    function association(row){
      if(needsProof(row) && !proofReview)return {edition:row.edition};
      return {edition:row.edition,basis:basis(row),...(validSource(row.proofSource)?
        {proofSource:row.proofSource,proofFiles:row.evidence?.files || parts(row).map(x=>x.proof).filter(Boolean)}:{})};
    }
    function progress(){
      const count=[...drafts.values()].filter(x=>x.finished).length;
      const lit=count===0 ? 0 : (count-1)%3+1;
      $("done").innerHTML='<span>'+t("已记录 ","Recorded ")+count+t(" 题","")+'</span>'+
        [1,2,3].map(k=>'<i aria-hidden="true" class="'+(lit>=k?"filled":"")+'"></i>').join("")+
        (lit===3 ? '<b>'+t("一轮完成！","Round complete!")+'</b>' : "");
      const order=imported ? batch.map(r=>r.id) : [];
      const entries=[...new Set([...order,...drafts.keys(),...previous.keys()])]
        .filter(id=>drafts.has(id)||previous.has(id)).map(id=>ids.get(id));
      $("history").innerHTML=options([["",t("回看我的记录","Revisit notes")],...entries.map((r,k)=>
        [r.id,(k+1)+" · "+r.title+(previous.has(r.id)?t("（含历史记录）"," (with history)"):"")])]);
      $("history").hidden=!entries.length;
      $("save").disabled=!drafts.size;
      if($("resetDrafts"))$("resetDrafts").disabled=!drafts.size;
    }
    function keepIn(collection,x){
      const notes=collection.get(x.id) || [];
      if(notes.some(y=>y.key===x.key && y.edition===x.edition && (y.basis===x.basis || equalReceipt(y.basis,x.basis)) &&
                   y.scope===x.scope && y.references===x.references &&
                   y.choice===x.choice && y.reason===x.reason &&
                   y.finished===x.finished && y.preparation===x.preparation &&
                   JSON.stringify(reportedSources(y))===JSON.stringify(reportedSources(x))))return;
      notes.push(x);
      collection.set(x.id,notes);
    }
    function keepEarlier(x){keepIn(previous,x);}
    function showDetached(){
      $("fileHistory").hidden=!detached.size;
      $("fileHistory").innerHTML='<h3>'+t("原编号历史 · 仅从您选择的记录回查","Original-id history · from the records you chose")+'</h3><p>'+
        t("这些原主编号已转为别名或不在当前清单中，不映射为当前判断、不进入可领题、不计完成。请保留原文件。",
          "These original primary ids are now aliases or absent. They do not map to current answers, enter the available queue, or count as complete. Keep the original file.")+'</p>'+
        [...detached].map(([id,notes])=>'<article data-original-id="'+esc(id)+'"><h4>'+esc(id)+'</h4>'+
          notes.map((x,k)=>earlierDetails(null,x,k+1)).join("")+'</article>').join("");
    }
    function earlierNote(r){
      const notes=previous.get(r.id);
      if(!notes)return "";
      return '<aside id="earlier" aria-labelledby="earlierTitle"><h3 id="earlierTitle">'+
        (closed(r)?t("题目已关闭 · 历史记录仅供回查","Closed question · read-only history"):
          follow?t("历史意见需重核","Recheck earlier notes"):
          needsProof(r)?t("证明依据已变化或版本未知","Proof evidence changed or unknown"):
          t("材料或版别不再匹配","Evidence or edition no longer matches"))+'</h3><p>'+
        t("请按本页材料重新核对。历史记录仅供参考，不计入进度，也不会随新记录导出。请保留原文件。",
          "Review the evidence on this page again. Earlier notes are read-only and excluded from progress and exports. Keep the original file.")+
        '</p>'+notes.map((x,k)=>earlierDetails(r,x,k+1)).join("")+'</aside>';
    }
    function earlierDetails(r,x,n){
      const assessment=(r?choices(r):[...choices({}),...pairChoices]).find(([v])=>v===x.choice)?.[1];
      return '<details class="rv-more"><summary>'+n+' · '+
        (x.finished?t("查看原记录","View earlier answer"):t("查看原草稿","View earlier draft"))+'</summary><p>'+
        t("旧材料标识 ","Earlier evidence key ")+esc(x.key)+'</p>'+
        (x.scope?'<p style="overflow-wrap:anywhere">'+t("原批次 · ","Earlier batch · ")+esc(x.scope)+'</p>':"")+
        '<p>'+t("原语料版本 ","Earlier corpus edition ")+esc(x.edition || "—")+' · '+
        t("原证明依据版本 ","Earlier proof version ")+esc(x.basis?.state==="known"?x.basis.proof:
          t("未知","Unknown"))+'</p>'+
        (assessment?'<p>'+t("原判断　","Earlier assessment · ")+esc(assessment)+'</p>':"")+
        (x.reason?'<p><b>'+t("原意见","Earlier comment")+'</b>\n'+esc(x.reason)+'</p>':"")+
        (x.references?'<p>'+t("原依据 · ","Earlier references · ")+esc(x.references)+'</p>':"")+
        (x.preparation?'<p><b>'+t("原 AI 备料 · 未核实","Earlier AI notes · unverified")+'</b>\n'+esc(x.preparation)+'</p>':"")+
        (reportedSources(x).length?sourceClaimsNote(reportedSources(x)):
          '<p>'+t("原证明来源未核实；不以当前 main 链接替代历史证据。","Original proof source is unverified; current main links are not historical evidence.")+'</p>')+
        '</details>';
    }
    function controls(){
      const draft=drafts.get(batch[i].id);
      if(follow)$("refs").required=!!draft?.choice && draft.choice!=="unknown";
      $("handoff").disabled=!draft?.reason.trim();
      $("finish").disabled=$("copy").disabled=!valid(draft);
      $("finish").textContent=unverified(batch[i])?t("保存未核草稿","Save unverified draft"):
        draft?.finished ? t("继续下一题 →","Continue →") : t("记下这一题","Save this answer");
    }
    function reasonPanel(r){
      if(!follow)return "";
      const change=follow.changes[r.id], c=follow.comparison, gap=follow.coverage;
      const lines=[r.id+" · "+c.before+" → "+c.after,
        (change.oldKey || t("新增","New"))+" → "+r.key,
        ...change.material.map(x=>t("材料变化 · ","Changed field · ")+x),
        ...change.added.map(x=>t("新增证明 · ","Added proof · ")+x),
        ...change.paths.map(x=>t("依赖路径 · ","Dependency · ")+x.join(" → "))];
      for(const side of ["before","after"]){
        const label=side==="before"?t("变更前","Before"):t("变更后","After");
        for(const item of change.bindings?.[side] || []){
          const relation=item.relation==="binding_dependency"?t("绑定依赖","Binding dependency"):
            t("模型候选（未确认依赖）","Model candidate (dependency not confirmed)");
          lines.push([label,relation,item.binding,item.path.join(" → "),item.reasons.join(", ")].join(" · "));
        }
      }
      if(!gap.compared_declarations || gap.unlinked[r.id] || gap.unresolved[r.id])
        lines.push(t("声明覆盖不完整，不能排除其他影响。","Declaration coverage is incomplete. Other effects remain possible."));
      if(follow.excluded.length)lines.push(t("未入包题数 · ","Excluded questions · ")+follow.excluded.length);
      return '<aside style="overflow-wrap:anywhere"><h3>'+t("需要重新核对","Recheck requested")+
        '</h3>'+lines.map(x=>'<p>'+esc(x)+'</p>').join("")+'</aside>';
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
      $("answerForm").hidden=closed(r);
      const draft=drafts.get(r.id);
      $("case").innerHTML='<h2 tabindex="-1">'+(r.sides?t("两条规定能同时遵守吗？","Can both rules be followed?"):questions[groupOf(r)])+'</h2><h3>'+esc(r.title)+'</h3>'+reasonPanel(r)+
        '<p>'+esc(r.sides ? r.actor : r.headline)+(r.date?'　·　'+t("所列版本施行日 ","Listed edition effective ")+esc(r.date):"")+'</p>'+detail(r)+earlierNote(r)+sourceClaimsNote(draft?.sourceClaims);
      $("post").innerHTML=feedback(r);
      $("materials").hidden=!draft?.preparation;
      $("preparation").textContent=draft?.preparation || "";
      $("decision").innerHTML='<legend>'+t("你的判断","Your assessment")+'</legend>'+choices(r).map(([v,s])=>
        '<label><input type="radio" name="decision" value="'+v+'"'+(draft?.choice===v?" checked":"")+'><span>'+s+'</span></label>').join("");
      $("why").value=draft?.reason || "";
      if(follow)$("refs").value=draft?.references || "";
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
      if(target && (pending(target) || previous.has(target.id))) batch=[target,...batch.filter(x=>x!==target)];
      i=0;show();
    }
    function edit(){
      const row=batch[i], id=row.id, choice=$("decision").querySelector(":checked")?.value || "", reason=$("why").value;
      clearCopy();
      if(drafts.get(id)?.finished || done.has(completionKey(row))) remember(row,false);
      const references=follow ? $("refs").value : "";
      if(choice || reason || references || drafts.get(id)?.preparation)
        drafts.set(id,{...drafts.get(id),id,key:row.key,...association(row),choice,reason,finished:false,
          ...(follow ? {references,scope:follow.scope} : {})});
      else drafts.delete(id);
      if(unverified(row))unverifiedNotice();
      dirty=true; saveSessionDrafts(id); $("message").textContent=t("尚未导出","Not exported"); progress(); controls();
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
      if(imported && batch.includes(r)){i=batch.indexOf(r);show();}
      else {$("dep").value="";start(r);}
      window.scrollTo(0,0);
    };
    $("finish").onclick=()=>{
      const row=batch[i],draft=drafts.get(row.id);
      if(closed(row))return;
      if(unverified(row)){
        draft.finished=false;unverifiedNotice();progress();controls();return;
      }
      if(draft.finished){advance();return;}
      draft.finished=true;dirty=true;
      remember(row,true);saveSessionDrafts(row.id);progress();controls();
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
        x.url, x.proof && (proofURL(r.proofSource,x.proof) || data.repo+"blob/main/"+x.proof)+(x.line?"#L"+x.line:"")
      ]).filter(Boolean);
      return [r.title,questions[groupOf(r)],title(r),t("编号 ","ID ")+r.id,
        "https://lean-cn-law.com/"+(en?"en/":"")+"review.html#"+r.id,
        r.date && t("所列版本施行日 ","Listed edition effective ")+r.date,
        t("语料版本 ","Corpus revision ")+r.edition,
        needsProof(r) && (proofReview?t("证明依据版本 ","Proof evidence version ")+
          (basis(r).proof || t("未知","Unknown")):materialReview),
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
    function download(name, text, type){
      const a=document.createElement("a");
      a.href=URL.createObjectURL(new Blob([text],{type}));
      a.download=name;a.click();
      setTimeout(()=>URL.revokeObjectURL(a.href),5000);
    }
    function exportResults(){
      const rows=[];
      let bytes=new Blob([JSON.stringify({version,records:[]})]).size+1;
      for(const row of records){
        const x=drafts.get(row.id);
        if(!x?.finished || !valid(x)){
          $("message").textContent=t("请先完成并保存整批题目。缺少 ","Save every answer first. Missing ")+row.id;
          return;
        }
        const sources=(x.references || "").split("\n").map(v=>v.trim()).filter(Boolean);
        const budget=follow.changes[x.id].budget;
        const text=[x.reason,...sources.map(v=>"· "+v)].join("\n");
        bytes+=budget.size+new Blob([JSON.stringify(text)]).size;
        if(text.length+budget.units>10000 || bytes>5000000){
          $("message").textContent=t("请缩短理由和依据，再导出。超限位置 ",
            "Shorten reasons and references before export. Limit reached at ")+row.id;
          return;
        }
        rows.push(JSON.stringify({id:x.id,key:x.key,assessment:x.choice,reason:x.reason,sources}));
      }
      download("results.jsonl",rows.join("\n")+"\n","application/x-ndjson");
      dirty=false; clearSessionDrafts();
      $("message").textContent=t("请用原题包回收，另存记录以便恢复。","Import with the original batch. Export notes separately to resume.");
    }
    $("save").onclick=()=>{
      const payload={version,records:[...drafts.values()].map(x=>{
        const row=ids.get(x.id);
        return {...x,law:row.title,question:title(row),sources:row.sides?row.sides.map(s=>s.url):[row.url || row.proof]};
      })};
      download("legal-review-"+data.date+".json",JSON.stringify(payload,null,2),"application/json");
      dirty=false; clearSessionDrafts(); $("message").textContent=t("已导出","Exported");
    };
    if($("resetDrafts"))$("resetDrafts").onclick=()=>{
      drafts.clear(); dirty=false; clearSessionDrafts(); show();
      $("message").textContent=t("已清空本页暂存草稿","Cleared session drafts");
    };
    $("load").onclick=()=>$("file").click();
    $("file").onchange=async()=>{
      const file=$("file").files[0];if(!file)return;
      try {
        if(file.size>maxImportBytes)throw Error();
        const p=parseNotes(await file.text());
        if(typeof p?.version!=="string" || !p.version.startsWith("review-2/") ||
          !p.version.slice(9) || !Array.isArray(p.records))throw Error();
        const edition=p.version.slice(9);
        const next=[], current=new Map(), older=new Map(), research=new Map(), fileOnly=new Map(), seen=new Set();
        for(const x of p.records){
          if(!x || typeof x.id!=="string" || seen.has(x.id))throw Error();
          seen.add(x.id);
          const found=ids.get(x.id), r=found?.id===x.id?found:null;
          if(!validRecord(x,r,edition))throw Error();
          const claims=reportedSources(x);
          const record={id:x.id,key:x.key,edition,basis:x.basis,choice:x.choice,reason:x.reason,
            scope:x.scope,references:x.references,finished:x.finished,preparation:x.preparation,sourceClaims:claims.length?claims:undefined};
          if(!r){fileOnly.set(x.id,record);continue;}
          // A matching proof does not identify the dependency path of this batch.
          const sameScope=x.scope===follow?.scope;
          const canReuse=sameScope && reusable(x,r,edition);
          if(canReuse && x.finished && !valid(x))throw Error();
          const active=canReuse && needsProof(r)?{...record,...association(r)}:record;
          // A legacy unfinished preparation may be used as unverified research,
          // never as a human answer and never stamped with the current proof.
          const preparationOnly=sameScope && !closed(r) && x.key===r.key && edition===r.edition && !x.finished && !!x.preparation &&
            ((!canReuse && (!x.basis || x.basis.state==="unknown")) || (!x.choice && !x.reason && canReuse));
          if(preparationOnly){
            research.set(x.id,{...active,basis:canReuse?x.basis:undefined,choice:"",reason:"",finished:false});
            if(x.choice || x.reason)older.set(x.id,record);
          } else (canReuse?current:older).set(x.id,active);
          next.push(r);
        }
        if(next.length){
          // Validate the entire file before changing either collection. Importing
          // only history must never replace a new answer or clear its dirty flag.
          const existing=drafts, wasDirty=dirty;
          if(current.size){
            if(dirty && !confirm(t("用导入的记录替换尚未导出的内容？","Replace unexported notes?")))return;
            // An import replaces only the named current questions. Other
            // opinions and their unsaved state remain on this page.
            drafts=new Map([...existing,...current]);
            current.forEach(x=>{const r=ids.get(x.id);if(x.basis && needsProof(r))remember(r,x.finished);});
            dirty=wasDirty && [...existing.keys()].some(id=>!current.has(id));
          }
          // AI-only imports enrich preparation, never replace a human decision
          // or call remember(false), even when their basis is known and current.
          research.forEach((x,id)=>{
            const old=existing.get(id);
            const claims=mergeClaims(old?.sourceClaims || [],x.sourceClaims || []);
            drafts.set(id,old?{...old,preparation:x.preparation,
              sourceClaims:claims.length?claims:undefined}:x);
            if(old && wasDirty)dirty=true;
          });
          older.forEach(keepEarlier);
          if(dirty)saveSessionDrafts(); else clearSessionDrafts();
          $("dep").value="";
          imported=true; batch=next; i=0; show(); window.scrollTo(0,0);
        }
        fileOnly.forEach(x=>keepIn(detached,x));showDetached();
        $("message").textContent=t("已导入 ","Imported ")+next.length+t(" 题","")+
          (older.size?t(" · 其中只读历史记录 "," · Read-only history ")+older.size:"")+
          (fileOnly.size?t(" · 原编号只读历史 "," · Original-id read-only history ")+fileOnly.size:"")+
          (dirty?t(" · 尚有未导出的意见"," · Unexported notes remain"):"");
      } catch {
        $("message").textContent=t("文件格式或版本不符，保留当前记录。","File or version mismatch. Current notes kept.");
      } finally {$("file").value="";}
    };
    window.addEventListener("beforeunload",e=>{if(dirty){e.preventDefault();e.returnValue="";}});
    $("readStoredDrafts").onclick=()=>{
      const entries=stored(draftStorageKey);
      if(entries.some(x=>!x || x.basis?.state!=="unknown" || x.finished!==false ||
          typeof x.edition!=="string" || !validRecord(x,null,x.edition))){
        $("draftStorageStatus").textContent=t("旧版草稿格式不符，未载入。","Old draft format mismatch; nothing loaded.");return;
      }
      entries.forEach(x=>{const r=ids.get(x.id);r?.id===x.id?keepEarlier(x):keepIn(detached,x);});
      show();showDetached();
      $("draftStorageStatus").textContent=t("已按您的操作读取旧草稿，仅供回查。","Old drafts loaded at your request, for read-only reference.");
    };
    $("clearStoredDrafts").onclick=()=>{
      try {localStorage.removeItem(draftStorageKey);
        $("draftStorageStatus").textContent=t("旧版本机草稿已清除；本页已载入的历史不变。","Old stored drafts cleared; history already loaded on this page is unchanged.");}
      catch {$("draftStorageStatus").textContent=t("无法清除本机草稿。","Could not clear stored drafts.");}
    };
    function restoreSessionDrafts(){
      if(!autoSessionDrafts)return false;
      let raw=null;
      try {
        if(typeof sessionStorage!=="undefined")raw=sessionStorage.getItem(sessionDraftKey);
      } catch {return false;}
      if(!raw)return false;
      try {
        const p=parseNotes(raw);
        if(typeof p?.version!=="string" || !p.version.startsWith("review-2/") || !Array.isArray(p.records)){
          clearSessionDrafts();return false;
        }
        const savedEdition=p.version.slice(9);
        if(savedEdition!==data.edition){clearSessionDrafts();return false;}
        const restored=new Map(), seenIds=new Set();
        for(const x of p.records){
          if(!x || typeof x.id!=="string" || seenIds.has(x.id))continue;
          seenIds.add(x.id);
          const found=ids.get(x.id), r=found?.id===x.id?found:null;
          if(!r || !validRecord(x,r,savedEdition))continue;
          const claims=reportedSources(x);
          const record={id:x.id,key:x.key,edition:savedEdition,basis:x.basis,choice:x.choice,
            reason:x.reason,scope:x.scope,references:x.references,finished:x.finished,
            preparation:x.preparation,sourceClaims:claims.length?claims:undefined};
          if(x.scope===follow?.scope && reusable(x,r,savedEdition)){
            if(x.finished && !valid(x))continue;
            restored.set(x.id,record);
          } else keepEarlier(record);
        }
        if(!restored.size){clearSessionDrafts();return false;}
        drafts=restored; dirty=true;
        const preferred=typeof p.activeId==="string"?ids.get(p.activeId):null;
        if(preferred && restored.has(preferred.id) && !restored.get(preferred.id).finished && pending(preferred))
          restoredTarget=preferred;
        else for(const [id,rec] of restored){
          const r=ids.get(id);
          if(r && !rec.finished && pending(r)){restoredTarget=r;break;}
        }
        return true;
      } catch {
        clearSessionDrafts();return false;
      }
    }
    const hadSessionDrafts=restoreSessionDrafts();
    const initialTarget=first || restoredTarget;
    let pool=initialTarget && !follow ? data.groups[groupOf(initialTarget)].filter(pending) : data.pilot.map(id=>ids.get(id)).filter(pending);
    function syncPoolFilter(){
      const current=$("dep").value;
      $("dep").innerHTML=options([["",t("全部领域","All fields")],...list(pool.map(r=>r.dep)).map(d=>[d,d])]);
      if([...$("dep").options].some(o=>o.value===current))$("dep").value=current;
    }
    syncPoolFilter();
    if(first && closed(first) && !previous.has(first.id)){
      location.replace("review.html#"+first.id);
      return;
    }
    if(!follow){
      window.addEventListener("hashchange",()=>{
        const target=byHash();
        if(!target)return;
        if(closed(target) && !previous.has(target.id)){
          location.replace("review.html#"+target.id);
          return;
        }
        pool=data.groups[groupOf(target)].filter(pending);
        $("dep").value="";
        syncPoolFilter();
        start(target);
      });
    }
    start(initialTarget);
    if(hadSessionDrafts)$("message").textContent=t("已恢复本页暂存草稿（尚未导出）","Session draft restored (not exported)");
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
