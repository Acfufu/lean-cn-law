import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 中华人民共和国基本医疗卫生与健康促进法第62、103条 · 药品采购投标
2019-12-28 通过，2020-06-01 施行。每次只核同一投标、同一拟处罚方案。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_284ca04787a946ecbb4161718dfd04f2.html
-/

namespace CnLaw.Semantics.BasicHealthcare.DrugBidding
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive StateDuty where
  | monitoring | costSurvey | inspection | enforcement | priceOrder | procurement
  deriving DecidableEq, Repr

@[legal_model] def prices : LegalModel (List StateDuty) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_071", "2019-12-28"⟩ (.ordinary 62) "1"
    "国家建立健全药品价格监测体系，开展成本价格调查，加强药品价格监督检查，依法查处价格垄断、价格欺诈、不正当竞争等违法行为，维护药品价格秩序。").literalModel
    "价格监管各环节及秩序维护。" "依法查处对象开放列举，价格调查不能单独证明低价违法。"
    [.monitoring, .costSurvey, .inspection, .enforcement, .priceOrder]

@[legal_model] def priceTerms : LegalModel.EnumerationMapping prices :=
  prices.mapAtoms [
    ("国家建立健全药品价格监测体系，", .monitoring), ("开展成本价格调查，", .costSurvey),
    ("加强药品价格监督检查，", .inspection),
    ("依法查处价格垄断、价格欺诈、不正当竞争等违法行为，", .enforcement),
    ("维护药品价格秩序", .priceOrder)]

@[norm_projection] def priceProjection : LegalModel.EnumerationProjection prices :=
  priceTerms.statement .duty "国家"
    (decode := fun t => do
      guard (t.endsWith "维护药品价格秩序")
      priceTerms.decodeChain ["国家建立健全药品价格监测体系，", "开展成本价格调查，",
        "加强药品价格监督检查，", "依法查处价格垄断、价格欺诈、不正当竞争等违法行为，"]
        ("国家" ++ t))

@[legal_model] def procurement : LegalModel (List StateDuty) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_071", "2019-12-28"⟩ (.ordinary 62) "2"
    "国家加强药品分类采购管理和指导。").literalModel
    "国家加强分类采购管理和指导。" "与同款投标人禁令分列。" [.procurement]

@[legal_model] def procurementTerms : LegalModel.EnumerationMapping procurement :=
  procurement.mapSingle "国家加强药品分类采购管理和指导"

@[norm_projection] def procurementProjection : LegalModel.EnumerationProjection procurement :=
  procurementTerms.statement .duty "国家"
    (decode := fun t => procurementTerms.decode ("国家" ++ t))

/-- 国家两类职责互不替代。 -/
theorem procurement_separate (d : StateDuty) :
    d ∈ procurement.expected ↔ d ∉ prices.expected := by cases d <;> decide

@[legal_model, legal_non_action] inductive Ground where
  | belowCost | improperMeans
  deriving DecidableEq, Repr

@[legal_source] def banText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_04_071", "2019-12-28"⟩ (.ordinary 62) "2"
    "国家加强药品分类采购管理和指导。参加药品采购投标的投标人不得以低于成本的报价竞标，不得以欺诈、串通投标、滥用市场支配地位等方式竞标。"

@[legal_model] def grounds : LegalModel (List Ground) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_071", "2019-12-28"⟩ (.ordinary 62) "2"
    "参加药品采购投标的投标人不得以低于成本的报价竞标，不得以欺诈、串通投标、滥用市场支配地位等方式竞标。").literalModel
    "两项独立的禁止事由。" "第二项保留等外方式。" [.belowCost, .improperMeans]

@[legal_model] def groundTerms : LegalModel.EnumerationMapping grounds :=
  grounds.mapAtoms [("参加药品采购投标的投标人不得以低于成本的报价竞标，", .belowCost),
    ("不得以欺诈、串通投标、滥用市场支配地位等方式竞标", .improperMeans)]

@[norm_projection] def groundProjection : LegalModel.EnumerationProjection grounds :=
  groundTerms.statement .prohibition "参加药品采购投标的投标人"
    (decode := fun t => do
      guard (t.endsWith "不得以欺诈、串通投标、滥用市场支配地位等方式竞标")
      groundTerms.decodeChain ["参加药品采购投标的投标人不得以低于成本的报价竞标，"]
        ("参加药品采购投标的投标人" ++ t))
    (prerequisites := ["参加药品采购投标"])
    (variants := [((fun t => t.replace "低于" "不高于"), none)])

@[legal_model] structure Bid where
  participant : FactStatus
  comparableQuoteCost : Option (Nat × Nat)
  fraud : FactStatus
  collusion : FactStatus
  abuse : FactStatus
  otherProhibitedMeans : FactStatus
  deriving Repr

@[legal_model] def priceGround : LegalModel (Option (Nat × Nat) → FactStatus) :=
  banText.literalModel "报价严格低于成本。" "报价和可比成本均以分计，不能比较时不作否定。"
    (fun pair => match pair with
      | none => .undetermined
      | some (q, c) => if q < c then .established else .negated)
    (externalFacts := ["同一报价及经核实的可比成本，口径由外部确定。"])

@[legal_model] def breach : LegalModel (Bid → FactStatus) :=
  banText.literalModel "同一药品采购投标人符合任一事由即触及禁令。"
    "只判断本款适用且违反，不判断其他采购行为是否合法。"
    (fun b => b.participant.and ((priceGround.expected b.comparableQuoteCost).or
      (b.fraud.or (b.collusion.or (b.abuse.or b.otherProhibitedMeans)))))
    (externalFacts := ["投标身份，各竞标方式及等外方式是否属于本款。"])

theorem price_boundary (q c : Nat) :
    (priceGround.expected (some (q, c)) = .established ↔ q < c) ∧
    (priceGround.expected (some (q, c)) = .negated ↔ c ≤ q) := by
  change ((if q < c then FactStatus.established else .negated) = _ ↔ _) ∧
    ((if q < c then FactStatus.established else .negated) = _ ↔ _)
  split <;> simp_all <;> omega

theorem breach_iff (b : Bid) :
    breach.expected b = .established ↔ b.participant = .established ∧
      (priceGround.expected b.comparableQuoteCost = .established ∨
       b.fraud = .established ∨ b.collusion = .established ∨
       b.abuse = .established ∨ b.otherProhibitedMeans = .established) := by
  simp only [breach, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem excluded_iff (b : Bid) :
    breach.expected b = .negated ↔ b.participant = .negated ∨
      (priceGround.expected b.comparableQuoteCost = .negated ∧
       b.fraud = .negated ∧ b.collusion = .negated ∧
       b.abuse = .negated ∧ b.otherProhibitedMeans = .negated) := by
  simp only [breach, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem cost_pending (f c a o : FactStatus) :
    breach.expected ⟨.established, none, f, c, a, o⟩ = .undetermined ↔
      f ≠ .established ∧ c ≠ .established ∧ a ≠ .established ∧ o ≠ .established := by
  cases f <;> cases c <;> cases a <;> cases o <;> decide

@[legal_source] def penaltyText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_04_071", "2019-12-28"⟩ (.ordinary 103) "1"
    "违反本法规定，参加药品采购投标的投标人以低于成本的报价竞标，或者以欺诈、串通投标、滥用市场支配地位等方式竞标的，由县级以上人民政府医疗保障主管部门责令改正，没收违法所得；中标的，中标无效，处中标项目金额千分之五以上千分之十以下的罚款，对法定代表人、主要负责人、直接负责的主管人员和其他责任人员处对单位罚款数额百分之五以上百分之十以下的罚款；情节严重的，取消其二年至五年内参加药品采购投标的资格并予以公告。"

@[legal_model, legal_non_action] inductive Effect where
  | correction | confiscation | invalidAward
  | unitPerThousand (lo hi : Nat)
  | personPercent (lo hi : Nat)
  | exclusionYears (lo hi : Nat)
  | publication
  deriving DecidableEq, Repr

@[legal_model] def effects : LegalModel (List Effect) :=
  penaltyText.literalModel "改正与没收、中标后果和严重情节后果分组。"
    "由县级以上人民政府医疗保障主管部门处理，人员罚款基数为单位罚款。"
    [.correction, .confiscation, .invalidAward, .unitPerThousand 5 10,
     .personPercent 5 10, .exclusionYears 2 5, .publication]

@[legal_model] def effectTerms : LegalModel.EnumerationMapping effects :=
  effects.mapAtoms [
    ("违反本法规定，参加药品采购投标的投标人以低于成本的报价竞标，或者以欺诈、串通投标、滥用市场支配地位等方式竞标的，由县级以上人民政府医疗保障主管部门责令改正，", .correction), ("没收违法所得；", .confiscation),
    ("中标的，中标无效，", .invalidAward),
    ("处中标项目金额千分之五以上千分之十以下的罚款，", .unitPerThousand 5 10),
    ("对法定代表人、主要负责人、直接负责的主管人员和其他责任人员处对单位罚款数额百分之五以上百分之十以下的罚款；", .personPercent 5 10),
    ("情节严重的，取消其二年至五年内参加药品采购投标的资格", .exclusionYears 2 5),
    ("并予以公告", .publication)]

/-- cond 中按原抽取顺序登记，择一逻辑由 breach 判断。首项补回原文前段，机关以完整引文核对，另由 authority 核资格。 -/
@[norm_projection] def effectProjection : LegalModel.EnumerationProjection effects :=
  effectTerms.statement .penalty "参加药品采购投标的投标人"
    (decode := fun t => do
      guard (t.endsWith "并予以公告")
      let lead := "违反本法规定，参加药品采购投标的投标人以低于成本的报价竞标，或者以欺诈、串通投标、滥用市场支配地位等方式竞标的，由县级以上人民政府医疗保障主管部门"
      effectTerms.decodeChain [lead ++ "责令改正，", "没收违法所得；", "中标的，中标无效，",
        "处中标项目金额千分之五以上千分之十以下的罚款，",
        "对法定代表人、主要负责人、直接负责的主管人员和其他责任人员处对单位罚款数额百分之五以上百分之十以下的罚款；",
        "情节严重的，取消其二年至五年内参加药品采购投标的资格"]
        (lead ++ t))
    (prerequisites := ["以低于成本的报价竞标", "以欺诈、串通投标、滥用市场支配地位等方式竞标"])
    (quantityConstraint := some "中标项目金额千分之五以上千分之十以下；对单位罚款数额百分之五以上百分之十以下；取消资格二年至五年")
    (variants := [((fun t => t.replace "千分之五" "百分之五"), none),
      ((fun t => t.replace "单位罚款数额" "中标项目金额"), none),
      ((fun t => t.replace "并予以公告" ""), none)])

@[legal_model] structure Case where
  bid : Bid
  won : FactStatus
  serious : FactStatus

@[legal_model] structure Response where
  correctionAndConfiscation : FactStatus
  invalidityAndUnitFine : FactStatus
  exclusionAndPublication : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def response : LegalModel (Case → Response) :=
  penaltyText.literalModel "违反第62条即触发改正和没收，中标与情节严重分别加上相应后果。"
    "按分号并列读法。仅核处罚事由，不认定违法所得数额或处罚已执行。"
    (fun x =>
      let v := breach.expected x.bid
      ⟨v, v.and x.won, v.and x.serious⟩)
    (methods := [.literal, .systematic])
    (supporting := [⟨banText, .relatedProvision, "同一投标违反第62条第2款的事实。"⟩])
    (externalFacts := ["中标、情节严重。"])

theorem response_status (x : Case) :
    let v := breach.expected x.bid
    response.expected x = ⟨v,
      if v = .negated ∨ x.won = .negated then .negated
      else if v = .established ∧ x.won = .established then .established else .undetermined,
      if v = .negated ∨ x.serious = .negated then .negated
      else if v = .established ∧ x.serious = .established then .established else .undetermined⟩ := by
  simp only [response, LawSource.SourceText.literalModel, LegalModel.literal]
  cases breach.expected x.bid <;> cases x.won <;> cases x.serious <;> rfl

/-- 核拟作出改正、没收决定的机关和事由，不用机关身份改变违法判断。 -/
@[legal_model] def authority : LegalModel (Case → FactStatus → FactStatus → FactStatus) :=
  penaltyText.literalModel "县级以上且属人民政府医疗保障主管部门。" "不判断地域管辖或委托。"
    (fun x level department =>
      (response.expected x).correctionAndConfiscation.and (level.and department))
    (externalFacts := ["县级以上、人民政府医疗保障主管部门身份。"])

theorem authority_iff (x : Case) (l d : FactStatus) :
    authority.expected x l d = .established ↔
      breach.expected x.bid = .established ∧ l = .established ∧ d = .established := by
  simp only [authority, response, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff]

theorem authority_rejected (x : Case) (l d : FactStatus) :
    authority.expected x l d = .negated ↔
      breach.expected x.bid = .negated ∨ l = .negated ∨ d = .negated := by
  simp only [authority, response, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff]

@[legal_model] def separate : Interpretation.Candidate Case where
  id := "drug-bid-separate"
  provisionId := "cn_04_071:2019-12-28:103.1"
  methods := [.literal]
  basis := { kind := .statutoryText
             sourceTitle := "《中华人民共和国基本医疗卫生与健康促进法》第103条"
             scopeNote := "分号后情节严重独立于中标，待复核。" }
  status := .unverified
  applies := fun _ => True
  holds := fun x => (response.expected x).exclusionAndPublication = .established

@[legal_model] def nested : Interpretation.Candidate Case where
  id := "drug-bid-nested"
  provisionId := "cn_04_071:2019-12-28:103.1"
  methods := [.literal]
  basis := { kind := .counterfactualOrDraft
             sourceTitle := "第103条中标条件延及末句的限缩假设"
             scopeNote := "仅供检验这一附加条件的影响，未采纳。" }
  status := .unverified
  applies := fun _ => True
  holds := fun x =>
    ((response.expected x).invalidityAndUnitFine.and x.serious) = .established

@[legal_model] def readings : LegalModel (Case → List (Interpretation.Candidate Case)) :=
  penaltyText.literalModel "比较取消资格并公告的两种条件范围。" "只比较是否确定触发。"
    (fun _ => [separate, nested])

theorem losing_divergence (x : Case) (loss : x.won = .negated) :
    (separate.holds x ∧ ¬ nested.holds x) ↔
    breach.expected x.bid = .established ∧ x.serious = .established := by
  simp [separate, nested, response, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, loss]

theorem winner_agreement (x : Case) (win : x.won = .established) :
    separate.holds x ↔ nested.holds x := by
  simp [separate, nested, response, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, win]

@[legal_model] structure Person where
  legalRepresentative : FactStatus
  principal : FactStatus
  directlyResponsibleSupervisor : FactStatus
  otherResponsible : FactStatus

@[legal_model] def covered : LegalModel (Person → FactStatus) :=
  penaltyText.literalModel "对同一人核四类人员身份，任一即可。" "不推定一般雇员承担责任。"
    (fun p => p.legalRepresentative.or (p.principal.or
      (p.directlyResponsibleSupervisor.or p.otherResponsible)))
    (externalFacts := ["法定代表人、主要负责人、直接负责的主管人员、其他责任人员身份。"])

theorem covered_status (p : Person) :
    covered.expected p =
      if p.legalRepresentative = .established ∨ p.principal = .established ∨
        p.directlyResponsibleSupervisor = .established ∨ p.otherResponsible = .established
      then .established
      else if p.legalRepresentative = .negated ∧ p.principal = .negated ∧
        p.directlyResponsibleSupervisor = .negated ∧ p.otherResponsible = .negated
      then .negated else .undetermined := by
  rcases p with ⟨a,b,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> rfl

/-- 各金额均以分输入。项目额未知仍可单独核个人相对单位的比例。 -/
@[legal_model] def unitBand : LegalModel (Option Nat → Nat → FactStatus) :=
  penaltyText.literalModel "单位罚款在中标项目金额的千分之五至千分之十之间。"
    "仅核比例，两端包含，缺少项目额时未决。"
    (fun project u => match project with
      | none => .undetermined
      | some m => if 5*m ≤ 1000*u ∧ 1000*u ≤ 10*m then .established else .negated)

@[legal_model] def personalBand : LegalModel (Nat → Nat → FactStatus) :=
  penaltyText.literalModel "个人罚款在单位罚款的百分之五至百分之十之间。"
    "核同一方案中单位与单个人的金额，不从项目额直接定个人罚款。"
    (fun u p => if 5*u ≤ 100*p ∧ 100*p ≤ 10*u then .established else .negated)

@[legal_model] def joint : LegalModel (Case → Person → Option Nat → Nat → Nat → FactStatus) :=
  penaltyText.literalModel "中标违法、人员适格、两层比例均成立才通过两笔罚款的联合校验。"
    "仅核事由与金额，不核机关或实际裁量。不以情节严重作为罚款条件。"
    (fun x person project u p =>
      ((response.expected x).invalidityAndUnitFine.and (covered.expected person)).and
        ((unitBand.expected project u).and (personalBand.expected u p)))
    (externalFacts := ["项目金额，拟处单位罚款和个人罚款，人员身份。"])

theorem unit_bounds (m u : Nat) :
    unitBand.expected (some m) u =
      if 100*u ≤ m ∧ m ≤ 200*u then .established else .negated := by
  simp only [unitBand, LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> split <;> first | rfl | omega

theorem personal_bounds (u p : Nat) :
    personalBand.expected u p =
      if 10*p ≤ u ∧ u ≤ 20*p then .established else .negated := by
  simp only [personalBand, LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> split <;> first | rfl | omega

theorem joint_iff (x : Case) (r : Person) (m u p : Nat) :
    joint.expected x r (some m) u p = .established ↔
      (breach.expected x.bid = .established ∧ x.won = .established) ∧
      covered.expected r = .established ∧
      (100*u ≤ m ∧ m ≤ 200*u) ∧ (10*p ≤ u ∧ u ≤ 20*p) := by
  simp [joint, response, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, unit_bounds, personal_bounds, and_assoc]

/-- 即使项目金额待查，已知的人员不适格或个人比例超限仍足以否决联合方案。 -/
theorem missing_project (x : Case) (r : Person) (u p : Nat) :
    joint.expected x r none u p =
      if (response.expected x).invalidityAndUnitFine = .negated ∨
         covered.expected r = .negated ∨ u < 10*p ∨ 20*p < u
      then .negated else .undetermined := by
  simp only [joint, LawSource.SourceText.literalModel, LegalModel.literal, personal_bounds]
  have h : unitBand.expected none u = .undetermined := rfl
  rw [h]
  have hbad : (u < 10*p ∨ 20*p < u) ↔ ¬ (10*p ≤ u ∧ u ≤ 20*p) := by omega
  simp only [hbad]
  by_cases good : 10*p ≤ u ∧ u ≤ 20*p <;>
    cases (response.expected x).invalidityAndUnitFine <;> cases covered.expected r <;>
    simp [good, FactStatus.and]

/-- 消去单位额可得必要包络。仅凭包络不足以核准给定方案。 -/
theorem personal_envelope (x : Case) (r : Person) (m u p : Nat)
    (ok : joint.expected x r (some m) u p = .established) :
    1000*p ≤ m ∧ m ≤ 4000*p := by
  rw [joint_iff] at ok
  omega

/-- 对任何正规模，同一项目与同一人的同额罚款，在两种符合比例的单位罚款下可一过一拒。 -/
theorem unit_choice_matters (x : Case) (r : Person) (k : Nat) (hk : 0 < k)
    (v : breach.expected x.bid = .established) (w : x.won = .established)
    (hr : covered.expected r = .established) :
    joint.expected x r (some (4000*k)) (20*k) k = .established ∧
    unitBand.expected (some (4000*k)) (40*k) = .established ∧
    joint.expected x r (some (4000*k)) (40*k) k = .negated := by
  rw [joint_iff, unit_bounds]
  refine ⟨⟨⟨v,w⟩,hr,by omega⟩, ite_eq_left (by omega), ?_⟩
  simp only [joint, LawSource.SourceText.literalModel, LegalModel.literal, personal_bounds,
    ite_eq_right (show ¬ (10*k ≤ 40*k ∧ 40*k ≤ 20*k) by omega), FactStatus.and_negated]

/-- 以月表示拟取消资格期间，核并列读法下的期限和公告方案。 -/
@[legal_model] def exclusionPlan : LegalModel (Case → Nat → FactStatus → FactStatus) :=
  penaltyText.literalModel "严重时取消投标资格并公告，二年至五年。"
    "仅检查以整月提出的方案，不据此要求只能按月裁量，不计算起止日期。"
    (fun x months publish =>
      if 2*12 ≤ months ∧ months ≤ 5*12 then
        (response.expected x).exclusionAndPublication.and publish else .negated)
    (assumptions := ["按一年十二个月比较，含两端，情节严重与中标并列。"])

theorem exclusion_status (x : Case) (m : Nat) (a : FactStatus) :
    exclusionPlan.expected x m a =
      if m < 24 ∨ 60 < m then .negated else
        (breach.expected x.bid).and (x.serious.and a) := by
  simp only [exclusionPlan, response, LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> split
  · omega
  · cases breach.expected x.bid <;> cases x.serious <;> cases a <;> rfl
  · rfl
  · omega

theorem joint_rejected (x : Case) (r : Person) (m : Option Nat) (u p : Nat) :
    joint.expected x r m u p = .negated ↔
      breach.expected x.bid = .negated ∨ x.won = .negated ∨ covered.expected r = .negated ∨
      unitBand.expected m u = .negated ∨ personalBand.expected u p = .negated := by
  simp only [joint, response, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff, or_assoc]

/-- 等价报价，成本待核，串通独立成立，主体待核。 -/
example :
    let b : Bid := ⟨.established, some (100,100), .negated, .negated, .negated, .negated⟩
    breach.expected b = .negated ∧
    breach.expected { b with comparableQuoteCost := none } = .undetermined ∧
    breach.expected { b with comparableQuoteCost := none, collusion := .established } = .established ∧
    breach.expected { b with participant := .undetermined, collusion := .established } = .undetermined ∧
    breach.expected { b with otherProhibitedMeans := .undetermined } = .undetermined := by decide

example :
    let b : Bid := ⟨.established, some (99,100), .undetermined, .negated, .negated, .negated⟩
    let x : Case := ⟨b, .negated, .established⟩
    response.expected x = ⟨.established, .negated, .established⟩ ∧
    authority.expected x .established .established = .established ∧
    authority.expected x .established .undetermined = .undetermined ∧
    authority.expected x .established .negated = .negated ∧
    authority.expected x .undetermined .established = .undetermined ∧
    exclusionPlan.expected x 23 .established = .negated ∧
    exclusionPlan.expected x 24 .established = .established ∧
    exclusionPlan.expected x 60 .established = .established ∧
    exclusionPlan.expected x 61 .established = .negated ∧
    exclusionPlan.expected x 36 .negated = .negated ∧
    exclusionPlan.expected x 36 .undetermined = .undetermined := by decide

example :
    let x : Case := ⟨⟨.established, none, .negated, .established, .negated, .negated⟩,
      .established, .negated⟩
    let r : Person := ⟨.negated, .negated, .established, .undetermined⟩
    joint.expected x r (some 100000) 500 25 = .established ∧
    joint.expected x r (some 100000) 1000 100 = .established ∧
    joint.expected x r (some 100000) 1000 25 = .negated ∧
    joint.expected x r (some 100001) 500 25 = .negated ∧
    joint.expected x r (some 99999) 1000 100 = .negated ∧
    joint.expected x r (some 100000) 500 24 = .negated ∧
    joint.expected x r (some 100000) 500 51 = .negated ∧
    joint.expected { x with won := .negated } r (some 100000) 500 25 = .negated ∧
    joint.expected x r none 500 25 = .undetermined ∧
    joint.expected x r none 500 51 = .negated ∧
    joint.expected { x with won := .undetermined } r (some 100000) 500 25 = .undetermined := by
  decide

end CnLaw.Semantics.BasicHealthcare.DrugBidding
