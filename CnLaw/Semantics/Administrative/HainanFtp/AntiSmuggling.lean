import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Fault
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港反走私条例（试行）》封关反走私监管、罚则阶梯与刑行衔接（第12、14–19、30、34–42条）

- **正式法名**：《海南自由贸易港反走私条例（试行）》（地方性法规，待全国目录补充登记键 `hainan_ftp_anti_smuggling_2025`）
- **法源版本**：2024年9月27日海南省第七届人民代表大会常务委员会第十三次会议通过，2025年7月30日海南省人大常委会公告第76号公布，自2025年12月18日起施行（第42条同时废止《海南省反走私暂行条例》）
- **官方公布来源**：海南省人民政府 / 海南人大网公布文本（三亚市投资促进局政务公开转载 `https://syipb.sanya.gov.cn/tzcjjsite/zcwj/202508/317ab1375a1c46da9e144bd557e99983.shtml`、海南省药监局普法转载 `https://amr.hainan.gov.cn/himpa/ztzl/pfxc/dlcd/202509/t20250918_3933119.html`）
- **阅读导航**：
  1. 第15条第2款、第36条、第37条：离岛免税商品牟利再销售三类情形的刑行衔接二元分流（“代购/自购再售”直转《海关法》等，流通环节收购倒卖依是否构成走私分流）；
  2. 第37条、第38条第1款：不构成走私时的“3千元—3万元（可以处）/ 情节严重 3万元—30万元 / 货值超过30万元处等额罚款”三段幅度，及“货值超过三十万元”是否依赖“情节严重”的两读解释分歧（`interpretiveGap`）；
  3. 第39条对比第37条、第38条第1款：明知提供第18条便利行为在“不构成走私”下罚款封顶 30 万元且仅没收违法所得，与实行行为“货值等额罚款＋没收货物及工具”的责任阶梯落差；
  4. 第38条第3款（市场/平台管理责任）与第40条（拒不配合检查）：2万元/10万元/50万元与3千元/3万元/20万元罚款阶梯及治安管理处罚并行接口；
  5. 第17条、第30条：进口货物合法来源证明核查“七个工作日”与延期“最长不得超过二十日”、无主货物公告“二十日”的期限口径相对性及延期起算基准两读；
  6. 第41条、第12条第3款：“低慢小”航空器高度/速度/雷达反射面积阈值、公务/公共航空运输排除、通用机场参照适用，以及海岸线固定区域海上游乐载体定位装置豁免。

## 共用计算口径与模型边界
- 金额统一采用人民币整数**分**（`Nat`，零浮点误差）：3千元 = `300_000`，5千元 = `500_000`，2万元 = `2_000_000`，3万元 = `3_000_000`，10万元 = `10_000_000`，20万元 = `20_000_000`，30万元 = `30_000_000`，50万元 = `50_000_000`。
- “以上”“以下”依中国制定法通例（参照《民法典》第1259条口径）按含本数（`≤` / `≥`）处理；“超过”按严格大于（`>`）处理；第41条“低慢小”航空器“以下”亦采用同一口径并在边界定理中显式标定。
- 是否“构成走私”涉及《中华人民共和国海关法》第82条走私行为（含尚不构成犯罪的走私行为）及《中华人民共和国刑法》第151–155条走私犯罪构成要件与数额标准，属跨法外部认定事实（`Option Bool`）；相应分支的走私认定未查明时保持 `none`（fail-closed）。
- 本模型不替代具体执法机关的管辖划分、货值计价方法选择或个案情节严重裁量，仅刻画条文结构、数值临界与解释分歧。第37条责令停业整顿仅适用于“违法经营者”，与第38条第1款共用 `orderSuspension` 布尔字段时，第37条“违法经营者”主体资格须在外部核定。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.AntiSmuggling

open CnLaw CnLaw.LawSource CnLaw.Interpretation

/-! ## 一、法源与基础规范状态 -/

@[legal_auxiliary "地方性法规《海南自由贸易港反走私条例（试行）》（2025-12-18施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_anti_smuggling_2025" "海南自由贸易港反走私条例（试行）",
   "2025-12-18", .ordinary article, paragraph⟩

/-- 罚款与附随行政处罚裁量结果（金额单位：人民币分 `Nat`）。 -/
@[legal_auxiliary "结构化行政处罚结果表示类型，非有限法条枚举"]
structure FineDisposition where
  minFineFen : Nat
  maxFineFen : Nat
  /-- `true` 表示法条用语为“可以处”，`false` 表示“处”（必罚）。 -/
  discretionary : Bool
  /-- 是否没收涉案货物/离岛免税商品及专门用于违法活动的运输工具、设备。 -/
  confiscateGoodsAndTools : Bool
  /-- 是否没收违法所得。 -/
  confiscateIllegalGains : Bool
  /-- 是否责令停业整顿。 -/
  orderSuspension : Bool
  deriving DecidableEq, Repr

/-! ## 二、第15条第2款、第36条与第37条：离岛免税商品再销售刑行分流 -/

/-- 第15条第2款明列的三种以牟利为目的再销售离岛免税商品行为。 -/
@[legal_model, legal_non_action] inductive DutyFreeResaleMode where
  | organizedQuotaResale
  | selfQuotaResale
  | marketAcquisitionResale
  deriving DecidableEq, Repr

/-- 第36条与第37条确立的法律处置轨道：转致海关法/刑法或地方行政处罚。 -/
@[legal_model, legal_non_action] inductive DispositionTrack where
  | customsOrCriminalLaw
  | localAdministrativeSanction
  deriving DecidableEq, Repr

@[legal_model] def dutyFreeResaleModes : List DutyFreeResaleMode :=
  [.organizedQuotaResale, .selfQuotaResale, .marketAcquisitionResale]

@[legal_model] def dutyFreeResaleModesBinding : LegalModel (List DutyFreeResaleMode) :=
  ⟨{ source := ⟨hainanProvision 15 "2",
       "任何单位和个人不得以牟利为目的，采取下列行为，将已经购买、属于消费者个人使用的离岛免税商品再次销售：（一）组织利用他人离岛免税购物资格和额度分散购买离岛免税商品后销售；（二）利用自身额度购买离岛免税商品后销售；（三）在市场流通环节收购、倒卖离岛免税商品。"⟩
     methods := [.literal]
     conclusion := "第15条第2款封闭列举了“以牟利为目的”再次销售离岛免税商品的三项行为。"
     scopeNote := "仅限已经购买、属于消费者个人使用的离岛免税商品；是否具有牟利目的属外部核定事实。" },
   dutyFreeResaleModes⟩

@[legal_model] def dutyFreeResaleModesMapping :
    LegalModel.EnumerationMapping dutyFreeResaleModesBinding :=
  { entries :=
      [("组织利用他人离岛免税购物资格和额度分散购买离岛免税商品后销售", [.organizedQuotaResale]),
       ("利用自身额度购买离岛免税商品后销售", [.selfQuotaResale]),
       ("在市场流通环节收购、倒卖离岛免税商品", [.marketAcquisitionResale])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def dispositionTracks : List DispositionTrack :=
  [.customsOrCriminalLaw, .localAdministrativeSanction]

@[legal_model] def dispositionTracksBinding : LegalModel (List DispositionTrack) :=
  ⟨{ source := ⟨hainanProvision 37 "1",
       "违反本条例第十五条第二款第三项规定，在市场流通环节收购、倒卖离岛免税商品，构成走私的，依照《中华人民共和国海关法》等法律、行政法规的规定处理；不构成走私的，由公安机关、市场监督管理等部门和单位按照各自职责分工，没收收购倒卖的离岛免税商品、违法所得和专门用于违法活动的运输工具、设备，可以处三千元以上三万元以下罚款；情节严重的，处三万元以上三十万元以下罚款，货值金额超过三十万元的，处货值金额等额罚款，并责令违法经营者停业整顿。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 36 "1",
          "违反本条例第十四条，第十五条第二款第一项、第二项，第十九条规定的，依照《中华人民共和国海关法》等法律、行政法规的规定处理。"⟩,
         .relatedProvision, "第36条对第15条第2款第1项、第2项直接转致《海关法》等处理，不设地方独立行政罚款。"⟩]
     conclusion := "离岛免税再销售案件在地方条例与国家走私规范之间形成“转致海关法/刑法”与“地方行政处罚”两条处置轨道。"
     scopeNote := "走私行为（含尚不构成犯罪的走私行为，《海关法》第82条）及构成走私犯罪（《刑法》第151–155条）均归入 `customsOrCriminalLaw` 轨道，不得仅因“尚不构成犯罪”而误判入地方行政罚则；本模型只判断轨道归属。" },
   dispositionTracks⟩

@[legal_model] def dispositionTracksMapping :
    LegalModel.EnumerationMapping dispositionTracksBinding :=
  { entries :=
      [("依照《中华人民共和国海关法》等法律、行政法规的规定处理", [.customsOrCriminalLaw]),
       ("不构成走私的", [.localAdministrativeSanction])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第15条第2款、第36条与第37条离岛免税再销售处置轨道分流规则（fail-closed）。 -/
@[legal_model] def classifyOffshoreResale? (forProfit : Bool)
    (constitutesSmuggling : Option Bool) (mode : DutyFreeResaleMode) :
    Option DispositionTrack :=
  if !forProfit then none
  else match mode with
  | .organizedQuotaResale | .selfQuotaResale => some .customsOrCriminalLaw
  | .marketAcquisitionResale =>
      match constitutesSmuggling with
      | none => none
      | some true => some .customsOrCriminalLaw
      | some false => some .localAdministrativeSanction

@[legal_model] def classifyOffshoreResaleModel :
    LegalModel (Bool → Option Bool → DutyFreeResaleMode → Option DispositionTrack) :=
  ⟨{ source := dispositionTracksBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨dutyFreeResaleModesBinding.reading.source, .relatedProvision,
         "第15条第2款要求以牟利为目的。"⟩,
        ⟨⟨hainanProvision 36 "1",
          "违反本条例第十五条第二款第一项、第二项，依照《中华人民共和国海关法》等法律、行政法规的规定处理。"⟩,
         .relatedProvision, "第36条对第1、2项全额转致《海关法》等处理。"⟩]
     conclusion := "非以牟利为目的不适用第15条第2款罚则（返回 none）；第1、2项无论走私认定状态（包括未决 `none`）均直转《海关法》等处理；第3项在明确不构成走私行为（含不构成犯罪的走私行为）时进入第37条地方行政处罚，相应分支的走私认定未决时返回 none。"
     scopeNote := "须区分《海关法》第82条“尚不构成犯罪的走私行为”与《刑法》走私犯罪：只要认定构成走私行为即应传 `some true` 转致海关法等，仅明确不构成走私行为时方传 `some false`；本模型不替代海关对代购或倒卖行为的实质认定。"
     assumptions := ["“以牟利为目的”为第15条第2款各分项的共同前置要件。"]
     externalFacts := ["是否以牟利为目的；市场收购倒卖行为是否已构成《海关法》第82条走私行为或《刑法》走私犯罪。"] },
   classifyOffshoreResale?⟩

theorem classifyOffshoreResale_nonProfit_none
    (s : Option Bool) (m : DutyFreeResaleMode) :
    classifyOffshoreResale? false s m = none := by
  rfl

theorem classifyOffshoreResale_quota_always_customs (s : Option Bool) :
    classifyOffshoreResale? true s .organizedQuotaResale = some .customsOrCriminalLaw ∧
    classifyOffshoreResale? true s .selfQuotaResale = some .customsOrCriminalLaw := by
  exact ⟨rfl, rfl⟩

theorem classifyOffshoreResale_market_bifurcation :
    classifyOffshoreResale? true none .marketAcquisitionResale = none ∧
    classifyOffshoreResale? true (some true) .marketAcquisitionResale = some .customsOrCriminalLaw ∧
    classifyOffshoreResale? true (some false) .marketAcquisitionResale = some .localAdministrativeSanction := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 三、第37条与第38条第1款：30万元等额罚款触发门槛及两读解释分歧（`interpretiveGap`） -/

/-- 第37条与第38条第1款中“货值金额超过三十万元的，处货值金额等额罚款”的两种文义候选读法：
- `requiresSerious`（读法A）：该子句置于“情节严重的”所领起分句之后，须同时满足“情节严重”且货值超过 30 万元；
- `standaloneThreshold`（读法B）：“货值金额超过三十万元的”条件句自足，只要货值超过 30 万元即独立触发等额罚款与停业整顿。 -/
@[legal_auxiliary "第37条与第38条第1款“货值金额超过三十万元”条款挂靠位置的两种合法解释候选"]
inductive ThresholdReading where
  | requiresSerious
  | standaloneThreshold
  deriving DecidableEq, Repr

/-- 第37条（市场收购倒卖离岛免税商品）与第38条第1款（经营无合法来源证明进口货物）在“不构成走私”下的罚则计算模型。 -/
@[legal_model] def computeSmugglingNonCriminalFine? (reading : ThresholdReading)
    (constitutesSmuggling : Option Bool) (serious : Option Bool) (goodsValueFen : Nat) :
    Option FineDisposition :=
  match constitutesSmuggling, serious with
  | some false, some isSerious =>
      let ordinaryBand : FineDisposition :=
        { minFineFen := 300_000
          maxFineFen := 3_000_000
          discretionary := true
          confiscateGoodsAndTools := true
          confiscateIllegalGains := true
          orderSuspension := false }
      let seriousBand : FineDisposition :=
        { minFineFen := 3_000_000
          maxFineFen := 30_000_000
          discretionary := false
          confiscateGoodsAndTools := true
          confiscateIllegalGains := true
          orderSuspension := true }
      let valueEqualBand : FineDisposition :=
        { minFineFen := goodsValueFen
          maxFineFen := goodsValueFen
          discretionary := false
          confiscateGoodsAndTools := true
          confiscateIllegalGains := true
          orderSuspension := true }
      match reading with
      | .requiresSerious =>
          if !isSerious then some ordinaryBand
          else if goodsValueFen ≤ 30_000_000 then some seriousBand
          else some valueEqualBand
      | .standaloneThreshold =>
          if 30_000_000 < goodsValueFen then some valueEqualBand
          else if isSerious then some seriousBand
          else some ordinaryBand
  | _, _ => none

@[legal_model] def computeSmugglingNonCriminalFineModel :
    LegalModel (ThresholdReading → Option Bool → Option Bool → Nat → Option FineDisposition) :=
  ⟨{ source := dispositionTracksBinding.reading.source
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 38 "1",
          "违反本条例第十六条第一款规定，经营无合法来源证明进口货物，构成走私的，依照《中华人民共和国海关法》等法律、行政法规的规定处理；不构成走私的，由公安机关、市场监督管理、药品监督管理、农业农村、烟草专卖等部门和单位按照各自职责分工，没收无合法来源证明的进口货物、违法所得和专门用于违法活动的运输工具、设备，可以处三千元以上三万元以下罚款；情节严重的，处三万元以上三十万元以下罚款，货值金额超过三十万元的，处货值金额等额罚款，并责令停业整顿。"⟩,
         .relatedProvision, "第38条第1款与第37条在罚款档位、30万元等额罚款线与停业整顿条款上完全同构。"⟩]
     conclusion := "在读法A（requiresSerious）下，情节严重时前档最高 30_000_000 分（30万元）与后档最低 30_000_001 分（30万元+1分）端点相差 1 分（但最低罚额由 3_000_000 分升至 30_000_001 分，不宜泛称无断崖）；在读法B（standaloneThreshold）下，情节一般但货值跨过 30 万元边界会触发 10 倍以上骤跳断崖（最高罚款由 3_000_000 分跳至 30_000_001 分，且由“可以处”变为强制等额并责令停业整顿）。"
     scopeNote := "严格按 No-Hiding Rule 并列建模两种文义读法，不私自择一；第37条停业整顿限“违法经营者”，与第38条第1款共用 `orderSuspension` 布尔字段时，主体前提须在外部核定；且第41条未定义“货值金额”计价基准（如进货价或市场零售价），须由外部核定。"
     assumptions := ["金额统一以人民币分（Nat）计；“以上/以下”含本数，“超过”严格大于 30_000_000 分。"]
     externalFacts := ["是否构成走私；是否属“情节严重”；按法定计价口径核定的货值金额（分）。"] },
   computeSmugglingNonCriminalFine?⟩

/-- 全称 Fail-Closed 定理：相应分支走私认定未决、已构成走私行为（转致海关法/刑法）或“是否情节严重”未核定时，一律返回 `none`。 -/
theorem nonCriminalFine_none_unless_nonSmuggling_and_knownSerious
    (r : ThresholdReading) (s ser : Option Bool) (v : Nat) :
    computeSmugglingNonCriminalFine? r s ser v = none ↔ s ≠ some false ∨ ser = none := by
  unfold computeSmugglingNonCriminalFine?
  cases s with
  | none => simp
  | some b =>
    cases b with
    | true => simp
    | false =>
      cases ser with
      | none => simp
      | some isSerious =>
        cases isSerious <;> cases r
        · simp
        · by_cases hv : 30_000_000 < v <;> simp [hv]
        · by_cases hv : v ≤ 30_000_000 <;> simp [hv]
        · by_cases hv : 30_000_000 < v <;> simp [hv]

/-- 读法A下，情节严重时在 30 万元（`30_000_000` 分）→ 30 万元 + 1 分（`30_000_001` 分）边界上前档上限与后档下限相差 1 分（最低罚额仍从 `3_000_000` 分升至 `30_000_001` 分，不泛称“无断崖”），且对所有货值恒满足 `min ≤ max`。 -/
theorem readingA_continuous_and_ordered (v : Nat) (d : FineDisposition)
    (hd : computeSmugglingNonCriminalFine? .requiresSerious (some false) (some true) v = some d) :
    d.minFineFen ≤ d.maxFineFen ∧
    (∀ d0 d1,
      computeSmugglingNonCriminalFine? .requiresSerious (some false) (some true) 30_000_000 = some d0 →
      computeSmugglingNonCriminalFine? .requiresSerious (some false) (some true) 30_000_001 = some d1 →
      d0.maxFineFen = 30_000_000 ∧ d1.minFineFen = 30_000_001 ∧ d1.minFineFen - d0.maxFineFen = 1) := by
  constructor
  · by_cases hv : v ≤ 30_000_000
    · simp [computeSmugglingNonCriminalFine?, hv] at hd
      cases hd
      decide
    · simp [computeSmugglingNonCriminalFine?, hv] at hd
      cases hd
      exact Nat.le_refl v
  · intro d0 d1 h0 h1
    have eq0 : computeSmugglingNonCriminalFine? .requiresSerious (some false) (some true) 30_000_000 =
        some ⟨3_000_000, 30_000_000, false, true, true, true⟩ := rfl
    have eq1 : computeSmugglingNonCriminalFine? .requiresSerious (some false) (some true) 30_000_001 =
        some ⟨30_000_001, 30_000_001, false, true, true, true⟩ := rfl
    rw [eq0] at h0
    rw [eq1] at h1
    cases h0
    cases h1
    exact ⟨rfl, rfl, by decide⟩

/-- 读法B（`standaloneThreshold`）的 1 分断崖定理：在“情节一般”条件下，货值由 30 万元（`30_000_000` 分）增至 `30_000_001` 分时，
最低罚款骤跳 `29_700_001` 分、最高罚款骤跳 `27_000_001` 分（超过 10 倍），且由“可以处”变为强制等额并责令停业整顿。 -/
theorem readingB_nonSerious_cliff_at_300k :
    ∃ dAt dOver : FineDisposition,
      computeSmugglingNonCriminalFine? .standaloneThreshold (some false) (some false) 30_000_000 = some dAt ∧
      computeSmugglingNonCriminalFine? .standaloneThreshold (some false) (some false) 30_000_001 = some dOver ∧
      dAt.maxFineFen = 3_000_000 ∧
      dOver.minFineFen = 30_000_001 ∧
      dOver.minFineFen - dAt.minFineFen = 29_700_001 ∧
      dOver.maxFineFen - dAt.maxFineFen = 27_000_001 ∧
      dAt.discretionary = true ∧
      dOver.discretionary = false ∧
      dAt.orderSuspension = false ∧
      dOver.orderSuspension = true := by
  refine ⟨_, _, rfl, rfl, rfl, rfl, by decide, by decide, rfl, rfl, rfl, rfl⟩

/-- 读法A与读法B的竞争解释绑定及在“情节一般且货值超过 30 万元”全称域上的实质分歧（接入 `CnLaw.Interpretation.DisagreeOn`）。 -/
@[legal_model] def art37ReadingAFinesForced (v : Nat) : Prop :=
  ∃ d, computeSmugglingNonCriminalFine? .requiresSerious (some false) (some false) v = some d ∧
    d.discretionary = false

@[legal_model] def art37ReadingBFinesForced (v : Nat) : Prop :=
  ∃ d, computeSmugglingNonCriminalFine? .standaloneThreshold (some false) (some false) v = some d ∧
    d.discretionary = false

@[legal_model] def art37ReadingAFinesForcedModel : LegalModel (Nat → Prop) :=
  ⟨{ source := computeSmugglingNonCriminalFineModel.reading.source
     methods := [.systematic]
     conclusion := "读法A下，情节一般时即使货值超过 30 万元，罚款仍归入“可以处三千元以上三万元以下罚款”的裁量档。"
     scopeNote := "仅刻画不构成走私且情节一般情形下的强制罚（discretionary = false）触发谓词。" },
   art37ReadingAFinesForced⟩

@[legal_model] def art37ReadingBFinesForcedModel : LegalModel (Nat → Prop) :=
  ⟨{ source := computeSmugglingNonCriminalFineModel.reading.source
     methods := [.literal]
     conclusion := "读法B下，只要货值超过 30 万元，即使情节一般也直接落入强制等额罚款档（discretionary = false）。"
     scopeNote := "与读法A并列构成第37条与第38条第1款的解释分歧（interpretiveGap）。" },
   art37ReadingBFinesForced⟩

theorem art37_art38_full_disposition_exact
    (r : ThresholdReading) (s ser : Option Bool) (v : Nat) :
    computeSmugglingNonCriminalFine? r s ser v =
      match s, ser with
      | some false, some isSerious =>
          let ordinary : FineDisposition := ⟨300_000, 3_000_000, true, true, true, false⟩
          let serious : FineDisposition := ⟨3_000_000, 30_000_000, false, true, true, true⟩
          let equalVal : FineDisposition := ⟨v, v, false, true, true, true⟩
          match r with
          | .requiresSerious =>
              if !isSerious then some ordinary
              else if v ≤ 30_000_000 then some serious
              else some equalVal
          | .standaloneThreshold =>
              if 30_000_000 < v then some equalVal
              else if isSerious then some serious
              else some ordinary
      | _, _ => none := by
  rfl

theorem art37_readings_disagree_above_300k :
    CnLaw.Interpretation.DisagreeOn (fun v => 30_000_000 < v)
      art37ReadingAFinesForced art37ReadingBFinesForced := by
  refine ⟨30_000_001, by omega, Or.inr ⟨?_, ?_⟩⟩
  · exact ⟨_, rfl, rfl⟩
  · intro ⟨d, hd, hdisc⟩
    unfold computeSmugglingNonCriminalFine? at hd
    simp only at hd
    cases hd
    cases hdisc

/-! ## 四、第39条（第18条提供便利）vs 第37/38条第1款：实行与帮助罚则不对称 -/

/-- 第39条违反第18条“提供便利”但“不构成走私”的处罚模型：
必须具备“知道或者应当知道”主观要件；不论货值多高，最高罚款封顶 `30_000_000` 分（30万元），且不没收货物和专门运输工具。 -/
@[legal_model] def facilitatorFine? (constitutesSmuggling : Option Bool)
    (knowsOrShouldKnow : Bool) (serious : Option Bool) : Option FineDisposition :=
  if !knowsOrShouldKnow then none
  else match constitutesSmuggling, serious with
  | some false, some false =>
      some { minFineFen := 300_000
             maxFineFen := 3_000_000
             discretionary := true
             confiscateGoodsAndTools := false
             confiscateIllegalGains := true
             orderSuspension := false }
  | some false, some true =>
      some { minFineFen := 3_000_000
             maxFineFen := 30_000_000
             discretionary := false
             confiscateGoodsAndTools := false
             confiscateIllegalGains := true
             orderSuspension := true }
  | _, _ => none

@[legal_model] def facilitatorFineModel :
    LegalModel (Option Bool → Bool → Option Bool → Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 39 "1",
       "违反本条例第十八条规定，知道或者应当知道他人走私违法行为、经营无合法来源证明进口货物行为，仍为其提供便利，构成走私的，依照《中华人民共和国海关法》等法律、行政法规的规定处理；不构成走私的，由公安机关、市场监督管理、邮政管理、烟草专卖等部门和单位按照各自职责分工责令停止违法行为，没收违法所得，可以处三千元以上三万元以下罚款；情节严重的，处三万元以上三十万元以下罚款，并责令停业整顿。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 18 "1",
          "任何单位和个人不得为走私违法行为、经营无合法来源证明进口货物行为提供下列便利：（一）提供码头靠泊、装卸、运输、仓储、保管、邮寄、配送等服务；（二）提供广告或者中介服务；（三）提供虚假商品标识、包装、说明书、海关单证、合格证或者其他虚假证明材料；（四）提供贷款、资金、账号、发票等；（五）隐匿、转移、销毁有关货物、物品；（六）法律、法规规定的其他情形。"⟩,
         .relatedProvision, "第18条界定六类提供便利行为，须结合第39条“知道或者应当知道”主观前提。"⟩]
     conclusion := "第39条帮助行为在不构成走私时罚款封顶 30 万元且仅没收违法所得，未设“货值金额超过三十万元处等额罚款”条款，亦未没收货物与专门运输工具。"
     scopeNote := "此不对称可能系帮助行为责任轻于实行行为的有意阶梯（constructiveLeave），但在高货值场景下（如50万元以上不构成走私）形成显著落差，留待法学复核。"
     assumptions := ["“知道或者应当知道”缺失时返回 none，不适用第39条罚则。"]
     externalFacts := ["行为人是否明知或应知他人走私或经营无合法来源证明进口货物；是否构成走私；情节是否严重。"] },
   facilitatorFine?⟩

theorem art39_facilitator_full_disposition_exact
    (s : Option Bool) (knows : Bool) (ser : Option Bool) :
    facilitatorFine? s knows ser =
      if !knows then none
      else match s, ser with
      | some false, some false => some ⟨300_000, 3_000_000, true, false, true, false⟩
      | some false, some true => some ⟨3_000_000, 30_000_000, false, false, true, true⟩
      | _, _ => none := by
  rfl

/-- 全称不对称定理：当不构成走私、情节严重且货值超过 30 万元时，第39条提供便利者的罚款上限（30万元）严格低于
第37/38条第1款实行者的等额罚款，且不触发货物与专门工具没收。 -/
theorem facilitator_cap_strictly_below_principal_above_300k
    (r : ThresholdReading) (v : Nat) (hv : 30_000_000 < v)
    (dp df : FineDisposition)
    (hp : computeSmugglingNonCriminalFine? r (some false) (some true) v = some dp)
    (hf : facilitatorFine? (some false) true (some true) = some df) :
    df.maxFineFen < dp.minFineFen ∧
    dp.minFineFen - df.maxFineFen = v - 30_000_000 ∧
    dp.confiscateGoodsAndTools = true ∧
    df.confiscateGoodsAndTools = false := by
  unfold computeSmugglingNonCriminalFine? at hp
  unfold facilitatorFine? at hf
  simp only at hp hf
  cases hf
  cases r
  · have hle : ¬ v ≤ 30_000_000 := by omega
    simp [hle] at hp
    cases hp
    exact ⟨hv, rfl, rfl, rfl⟩
  · simp [hv] at hp
    cases hp
    exact ⟨hv, rfl, rfl, rfl⟩

/-! ## 五、第38条第3款（市场/平台责任）与第40条（拒不配合检查）阶梯规则 -/

/-- 第38条第3款市场经营管理者与电商平台经营者罚则（先责令改正，拒不改正方罚款，2万–10万 / 10万–50万）。 -/
@[legal_model] def platformDutyFine? (refusesToCorrect : Bool) (serious : Option Bool) :
    Option FineDisposition :=
  if !refusesToCorrect then none
  else match serious with
  | none => none
  | some false =>
      some { minFineFen := 2_000_000
             maxFineFen := 10_000_000
             discretionary := false
             confiscateGoodsAndTools := false
             confiscateIllegalGains := false
             orderSuspension := false }
  | some true =>
      some { minFineFen := 10_000_000
             maxFineFen := 50_000_000
             discretionary := false
             confiscateGoodsAndTools := false
             confiscateIllegalGains := false
             orderSuspension := true }

@[legal_model] def platformDutyFineModel :
    LegalModel (Bool → Option Bool → Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 38 "3",
       "违反本条例第十六条第三款规定，未指导市场内或者平台内经营者建立进货查验、索证索票、台账等制度，或者发现销售无合法来源证明进口货物未及时制止、采取必要的处置措施并履行报告义务的，由市场监督管理、药品监督管理、农业农村、烟草专卖等部门按照职责分工责令改正；拒不改正的，处二万元以上十万元以下罚款；情节严重的，处十万元以上五十万元以下罚款，并责令停业整顿。"⟩
     methods := [.literal]
     conclusion := "第38条第3款实行“先责令改正、拒不改正才处罚”的前置程序；两档在 10 万元（10_000_000 分）端点存在含本数重叠，归入情节严重档即并处责令停业整顿。"
     scopeNote := "不替代平台同时“知道或应当知道”而可能引发的第39条竞合判断。" },
   platformDutyFine?⟩

/-- 第40条拒绝配合检查罚则（责令改正、警告后逾期不改正：3千–3万 / 3万–20万，没收违法所得，另衔接治安管理处罚）。 -/
@[legal_model] def inspectionRefusalFine? (overdueUncorrected : Bool) (serious : Option Bool) :
    Option FineDisposition :=
  if !overdueUncorrected then none
  else match serious with
  | none => none
  | some false =>
      some { minFineFen := 300_000
             maxFineFen := 3_000_000
             discretionary := false
             confiscateGoodsAndTools := false
             confiscateIllegalGains := true
             orderSuspension := false }
  | some true =>
      some { minFineFen := 3_000_000
             maxFineFen := 20_000_000
             discretionary := false
             confiscateGoodsAndTools := false
             confiscateIllegalGains := true
             orderSuspension := false }

@[legal_model] def inspectionRefusalFineModel :
    LegalModel (Bool → Option Bool → Option FineDisposition) :=
  ⟨{ source := ⟨hainanProvision 40 "1",
       "违反本条例第二十六条第二款规定，单位或者个人拒绝配合有关部门检查，拒绝提供检查资料或者提供虚假资料的，由有关部门和单位责令改正，给予警告；逾期不改正的，没收违法所得，处三千元以上三万元以下罚款；情节严重的，处三万元以上二十万元以下罚款；构成违反治安管理行为的，由公安机关依法给予治安管理处罚。"⟩
     methods := [.literal]
     conclusion := "第40条以“逾期不改正”为罚款前置（未逾期改正仅责令改正、给予警告）；两档在 3 万元（3_000_000 分）端点重叠，且另行并列治安管理处罚接口。"
     scopeNote := "治安管理处罚按《中华人民共和国治安管理处罚法》另行认定。" },
   inspectionRefusalFine?⟩

theorem art38p3_platform_full_disposition_exact (refuses : Bool) (ser : Option Bool) :
    platformDutyFine? refuses ser =
      if !refuses then none
      else match ser with
      | none => none
      | some false => some ⟨2_000_000, 10_000_000, false, false, false, false⟩
      | some true => some ⟨10_000_000, 50_000_000, false, false, false, true⟩ := by
  rfl

theorem art40_inspection_full_disposition_exact (overdue : Bool) (ser : Option Bool) :
    inspectionRefusalFine? overdue ser =
      if !overdue then none
      else match ser with
      | none => none
      | some false => some ⟨300_000, 3_000_000, false, false, true, false⟩
      | some true => some ⟨3_000_000, 20_000_000, false, false, true, false⟩ := by
  rfl

theorem platform_and_inspection_overlap_endpoints :
    (∃ d1 d2,
      platformDutyFine? true (some false) = some d1 ∧
      platformDutyFine? true (some true) = some d2 ∧
      d1.maxFineFen = d2.minFineFen ∧ d1.maxFineFen = 10_000_000 ∧
      d1.orderSuspension = false ∧ d2.orderSuspension = true) ∧
    (∃ e1 e2,
      inspectionRefusalFine? true (some false) = some e1 ∧
      inspectionRefusalFine? true (some true) = some e2 ∧
      e1.maxFineFen = e2.minFineFen ∧ e1.maxFineFen = 3_000_000) := by
  exact ⟨⟨_, _, rfl, rfl, rfl, rfl, rfl, rfl⟩, ⟨_, _, rfl, rfl, rfl, rfl⟩⟩

/-! ## 六、第17条与第30条：期限口径相对性与“七个工作日 / 二十日”延期基准分歧 -/

/-- 第17条第1款与第30条并置的两种法定时间单位：明示“工作日”与未冠以“工作”的普通“日”。 -/
@[legal_model, legal_non_action] inductive PeriodUnit where
  | workingDays
  | calendarDays
  deriving DecidableEq, Repr

@[legal_model] def art17PeriodUnits : List PeriodUnit := [.workingDays, .calendarDays]

@[legal_model] def art17PeriodUnitsBinding : LegalModel (List PeriodUnit) :=
  ⟨{ source := ⟨hainanProvision 17 "1",
       "进口货物经营者应当接受有关部门和单位依法实施的监督检查，在被检查之日起七个工作日内提供相关进口货物的合法来源证明；有正当理由无法按期提供的，可以申请延期，但最长不得超过二十日。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 30 "1",
          "有关部门和单位查获涉嫌无合法来源证明进口货物以及涉案运输工具、设备等，无法查清当事人的，应当在本级人民政府门户网站或者当地主要新闻媒体上发布协助调查公告，公告期限为二十日。公告期满无当事人接受调查的，有关部门和单位应当对涉嫌无合法来源证明进口货物以及涉案运输工具、设备等予以收缴，并依法处理。"⟩,
         .relatedProvision, "第30条亦单称“二十日”而非“工作日”，与第17条“七个工作日”形成用语分工。"⟩]
     conclusion := "第17条同款并置“七个工作日”与“二十日”，显式区分工作日与非工作日表述，不得混同换算。"
     scopeNote := "普通“日”在未另规定时按自然日计算，遇法定节假日顺延适用通用期间规则。" },
   art17PeriodUnits⟩

@[legal_model] def art17PeriodUnitsMapping :
    LegalModel.EnumerationMapping art17PeriodUnitsBinding :=
  { entries :=
      [("七个工作日", [.workingDays]),
       ("二十日", [.calendarDays])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第17条第1款“可以申请延期，但最长不得超过二十日”的两种基准读法：
- `extensionSegmentCap`（读法甲）：20 日为“延期段”自身上限，总期限 = 基础 7 个工作日（折算自然日）+ 20 日；
- `totalPeriodCap`（读法乙）：20 日为自被检查之日起累计总期限封顶（总期 ≤ 20 自然日）。 -/
@[legal_auxiliary "第17条第1款“最长不得超过二十日”的起算基准候选解释"]
inductive ExtensionCapReading where
  | extensionSegmentCap
  | totalPeriodCap
  deriving DecidableEq, Repr

/-- 结合实际日历与经核定的“7个工作日”对应自然日数 `baseCalendarDays`（须满足 `7 ≤ baseCalendarDays`）与申请延期日数 `requestedExtensionDays`，
计算经批准的合法来源证明提交最长期限（总自然日数，fail-closed）。 -/
@[legal_model] def art17MaxDeadlineDays? (reading : ExtensionCapReading)
    (hasJustifiableReason : Bool) (baseCalendarDays requestedExtensionDays : Nat) :
    Option Nat :=
  if baseCalendarDays < 7 then none
  else if !hasJustifiableReason then some baseCalendarDays
  else
    let cappedExtension := min requestedExtensionDays 20
    match reading with
    | .extensionSegmentCap => some (baseCalendarDays + cappedExtension)
    | .totalPeriodCap => some (max baseCalendarDays (min (baseCalendarDays + requestedExtensionDays) 20))

@[legal_model] def art17MaxDeadlineDaysModel :
    LegalModel (ExtensionCapReading → Bool → Nat → Nat → Option Nat) :=
  ⟨{ source := art17PeriodUnitsBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "基础 7 个工作日至少占 7 个自然日（跨周末时通常为 9 个自然日以上）；正当理由申请 20 日延期时，读法甲总上限可达 29 日以上，而读法乙在不截短基础期假设下封顶于 `max baseCalendarDays 20`（净延期余量至多 11 日仅针对基础期为 9 日的情形；若基础期已达 21 日，读法乙仍返回 21 日）。"
     scopeNote := "读法乙采用 `max baseCalendarDays (min (baseCalendarDays + requestedExtensionDays) 20)`，显式包含“不得截短基础 7 个工作日”假设；不替代《行政处罚法》或国务院法定节假日日历对具体某日是否为工作日的逐日核定（具体日历计算应结合 CnLaw.Kernel.StatutoryHolidayCalendar）。"
     assumptions := ["输入 baseCalendarDays 为外部经法定工作日历折算出的“七个工作日”实际自然日数（至少 7 日）。"]
     externalFacts := ["是否存在“正当理由”；起算当日及期间内是否包含周末或国务院法定节假日。"] },
   art17MaxDeadlineDays?⟩

theorem art17_deadline_invalid_base_none (r : ExtensionCapReading) (j : Bool) (b req : Nat)
    (hb : b < 7) :
    art17MaxDeadlineDays? r j b req = none := by
  unfold art17MaxDeadlineDays?
  simp [hb]

theorem art17_max_deadline_valid_exact (r : ExtensionCapReading) (j : Bool) (b req : Nat)
    (hb : 7 ≤ b) :
    art17MaxDeadlineDays? r j b req =
      if !j then some b
      else match r with
      | .extensionSegmentCap => some (b + min req 20)
      | .totalPeriodCap => some (max b (min (b + req) 20)) := by
  have hnot : ¬ b < 7 := Nat.not_lt_of_ge hb
  unfold art17MaxDeadlineDays?
  cases j <;> cases r <;> simp [hnot]

theorem art17_deadline_readings_diverge_on_normal_workweek :
    art17MaxDeadlineDays? .extensionSegmentCap true 9 19 = some 28 ∧
    art17MaxDeadlineDays? .extensionSegmentCap true 9 20 = some 29 ∧
    art17MaxDeadlineDays? .extensionSegmentCap true 9 21 = some 29 ∧
    art17MaxDeadlineDays? .totalPeriodCap true 9 19 = some 20 ∧
    art17MaxDeadlineDays? .totalPeriodCap true 9 20 = some 20 ∧
    art17MaxDeadlineDays? .totalPeriodCap true 9 21 = some 20 ∧
    art17MaxDeadlineDays? .extensionSegmentCap false 9 21 = some 9 ∧
    art17MaxDeadlineDays? .totalPeriodCap false 9 21 = some 9 ∧
    art17MaxDeadlineDays? .totalPeriodCap true 21 20 = some 21 := by
  decide

/-! ## 七、第41条“低慢小”航空器精确界定及法定排除边界 -/

/-- 第41条第1款“低慢小”航空器精确判定：
- 单位：真高 `altitudeMeters`（米 `Nat`）、速度 `speedKmh`（千米/小时 `Nat`）、雷达反射面积 `rcsSqDecimeters`（平方分米 `Nat`，2 平方米 = `200` 平方分米）；
- 军事、警务飞行和公共航空运输飞行法定除外（恒为 `false`）；
- 通过通用机场和临时起降点从事民用飞行活动的其他航空器参照“低慢小”管理（`true`）。 -/
@[legal_model] def isLowSlowSmallAircraft (altitudeMeters speedKmh rcsSqDecimeters : Nat)
    (militaryPoliceOrPublicAir : Bool) (civilViaGeneralAirportOrTempSite : Bool) : Bool :=
  if militaryPoliceOrPublicAir then false
  else
    civilViaGeneralAirportOrTempSite ||
    altitudeMeters ≤ 1000 ||
    speedKmh ≤ 200 ||
    rcsSqDecimeters ≤ 200

@[legal_model] def isLowSlowSmallAircraftModel :
    LegalModel (Nat → Nat → Nat → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 41 "1",
       "本条例所称“低慢小”航空器，是指一般飞行高度在真高一千米以下、一般空中速度两百千米每小时以下或者雷达反射面积两平方米以下的航空器，包括有人驾驶轻型和超轻型固定翼飞机、有人驾驶轻型直升机、无人机、载人气球、飞艇、自转旋翼机、滑翔机、三角翼、滑翔伞、动力伞等类型，但从事军事、警务飞行和公共航空运输飞行的除外。通过通用机场和临时起降点从事民用飞行活动的其他航空器，参照“低慢小”航空器管理。"⟩
     methods := [.literal]
     conclusion := "从事军事、警务飞行和公共航空运输飞行的航空器绝对排除；非除外情形下，满足任一技术指标阈值或通过通用机场/临时起降点从事民用飞行均受该条监管。"
     scopeNote := "高度、速度、雷达反射面积三项“以下”均按含本数（≤）建模，若具体空管行业标准按严格小于解读则端点 1000m / 200km/h / 2㎡ 归属将反转。"
     assumptions := ["雷达反射面积折算为整数平方分米（2 平方米 = 200 平方分米）；“以下”含本数。"]
     externalFacts := ["飞行器实测飞行高度、速度、雷达反射面积、任务性质与起降场所类型。"] },
   isLowSlowSmallAircraft⟩

theorem lowSlowSmall_military_or_public_excluded (alt spd rcs : Nat) (civil : Bool) :
    isLowSlowSmallAircraft alt spd rcs true civil = false := by
  rfl

theorem lowSlowSmall_nonExcluded_iff (alt spd rcs : Nat) (civil : Bool) :
    isLowSlowSmallAircraft alt spd rcs false civil = true ↔
      civil = true ∨ alt ≤ 1000 ∨ spd ≤ 200 ∨ rcs ≤ 200 := by
  unfold isLowSlowSmallAircraft
  cases civil <;> simp [Bool.or_eq_true, decide_eq_true_eq, or_assoc]

theorem lowSlowSmall_boundary_check :
    isLowSlowSmallAircraft 900 201 201 false false = true ∧
    isLowSlowSmallAircraft 1000 201 201 false false = true ∧
    isLowSlowSmallAircraft 1001 201 201 false false = false ∧
    isLowSlowSmallAircraft 1001 199 201 false false = true ∧
    isLowSlowSmallAircraft 1001 200 201 false false = true ∧
    isLowSlowSmallAircraft 1001 201 199 false false = true ∧
    isLowSlowSmallAircraft 1001 201 200 false false = true ∧
    isLowSlowSmallAircraft 1001 201 201 false true = true := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-! ## 八、法条级点对点上位法桥接定理（《海南自由贸易港法》《立法法》《行政处罚法》） -/

/-- 点对点桥接定理 1（《海南自由贸易港反走私条例（试行）》第 15 条第 2 款、第 37 条 ↔ 《海南自由贸易港法》第 14 条第 1—2 款）：
离岛免税商品与进口货物自海南自由贸易港进入内地（“二线”）适用专门监管与原则进口手续（与内地进入自贸港的国内流通口径严格相异）；
在此基础上，第 15 条第 2 款第 3 项市场收购倒卖在“不构成走私”时归入地方行政处罚，而第 1、2 项由第 36 条直接转致《海关法》等国家法处理。 -/
theorem art15_art37_secondLine_portToMainland_bridge (s : Option Bool) :
    CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax.secondLineRegime .articles .portToMainland = .regulatedByRules ∧
    CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax.secondLineRegime .goods .portToMainland = .importProceduresInPrinciple ∧
    CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax.secondLineRegime .articles .portToMainland ≠
      CnLaw.Semantics.Economic.HainanFreeTradePort.TradeAndCustomsTax.secondLineRegime .articles .mainlandToPort ∧
    classifyOffshoreResale? true s .organizedQuotaResale = some .customsOrCriminalLaw ∧
    classifyOffshoreResale? true (some false) .marketAcquisitionResale = some .localAdministrativeSanction := by
  refine ⟨rfl, rfl, ?_, rfl, rfl⟩
  decide

/-- 点对点桥接定理 2（《海南自由贸易港反走私条例（试行）》第 37/38/39 条地方性法规罚则 ↔ 《行政处罚法》第 12、14 条与地方备案审查合约）：
在“上位法未规定且已履行补充设定程序”的给定假设下，以第 37/38 条（一般、严重两档）及第 39 条提供便利者严重档的实际输出构造待检罚款与停业整顿条款（停业条款直接锚定实际输出的 `orderSuspension = true`），核验其在 `.provincialLocalRegulation` 下不触发越权缺陷，且不受《行政处罚法》第 14 条第 2 款地方政府规章罚款限额约束；同时给出“未履行补充程序”与“上位法已有规定但超出范围”两项反控断言。
注：本桥仅验证上述显式前提下的合约接口行为，不替代对现实立法程序或个案合法性的审查。 -/
theorem art37_art39_penalty_authority_bridge
    (dOrd dSer dFac : FineDisposition)
    (hOrd : computeSmugglingNonCriminalFine? .requiresSerious (some false) (some false) 100_000 = some dOrd)
    (hSer : computeSmugglingNonCriminalFine? .requiresSerious (some false) (some true) 10_000_000 = some dSer)
    (hFac : facilitatorFine? (some false) true (some true) = some dFac) :
    let upperNone : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UpperPenaltyFrame :=
      { upperAlreadyPrescribes := false
        allowedKinds := []
        upperFineMinFen := 0
        upperFineMaxFen := 0
        ruleFineCapFen := none }
    let upperCapTenWan : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UpperPenaltyFrame :=
      { upperAlreadyPrescribes := true
        allowedKinds := [.fine]
        upperFineMinFen := 300_000
        upperFineMaxFen := 10_000_000
        ruleFineCapFen := none }
    let mkFineClause (d : FineDisposition) (procOk : Bool) :
        CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := d.minFineFen
        localFineMaxFen := d.maxFineFen
        supplementalProcedureOk := procOk }
    let mkSuspClause (_d : FineDisposition) :
        CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .businessOrPracticeRestriction
        behaviorWithinUpper := true
        localFineMinFen := 0
        localFineMaxFen := 0
        supplementalProcedureOk := true }
    dOrd.orderSuspension = false ∧
    dSer.orderSuspension = true ∧
    dFac.orderSuspension = true ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone (mkFineClause dOrd true) = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone (mkFineClause dSer true) = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone (mkFineClause dFac true) = [] ∧
    (dSer.orderSuspension = true →
      CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
        .provincialLocalRegulation upperNone (mkSuspClause dSer) = []) ∧
    (dFac.orderSuspension = true →
      CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
        .provincialLocalRegulation upperNone (mkSuspClause dFac) = []) ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone (mkFineClause dSer false) =
        [.missingSupplementalPenaltyProc] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperCapTenWan (mkFineClause dFac true) =
        [.exceedsUpperPenaltyBounds] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.localRegPenaltyKindAllowed .revokeBusinessLicense = false ∧
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .established .established .fine (some dFac.maxFineFen) none (some 3_000_000) =
      (.undetermined, .negated) := by
  unfold computeSmugglingNonCriminalFine? at hOrd hSer
  unfold facilitatorFine? at hFac
  simp only at hOrd hSer hFac
  cases hOrd; cases hSer; cases hFac
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, fun _ => rfl, fun _ => rfl, rfl, rfl, rfl, by decide⟩

/-- 点对点桥接定理 3（海南自贸港法规特殊授权根基 ↔ 《立法法》第 84 条第 3 款）：
本条例作为海南自由贸易港法规，在具备法律规定依据且限于海南自由贸易港范围内实施时，满足《立法法》第 84 条第 3 款特殊授权要件（无需再单设经济特区全国人大授权决定或浦东新区全国人大常委会授权决定），与第 37 条非走私轨道的地方治权边界互相印证。 -/
theorem hainan_ftp_legislation_law_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    classifyOffshoreResale? true (some false) .marketAcquisitionResale = some .localAdministrativeSanction := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.Administrative.HainanFtp.AntiSmuggling
