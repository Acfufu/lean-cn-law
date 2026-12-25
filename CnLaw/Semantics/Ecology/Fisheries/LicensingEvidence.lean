import CnLaw.Semantics.Ecology.Fisheries.Licensing
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Ecology.Fisheries.FisheriesLiability

/-!
# 捕捞发证、持证作业与船检顺序的否定条件

[《中华人民共和国渔业法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202609/t20260908_1165306.shtml)（2026-05-01 起施行的版本）。
第31至36条区分船网工具指标、发证层级、他国管辖海域批准、许可条件、地方限额、证载要求、核定航区与下水前检验。无船例外只涉及船证。无证和发证情况未查明分别处理。
-/

namespace CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Fisheries.Licensing

/-- 确认无需指标或申请检验前已取得指标，才排除此项顺序违反。 -/
theorem early_application_excluded_iff (r p : FactStatus) :
    premature.expected r p = .negated ↔ r = .negated ∨ p = .established := by
  cases r <;> cases p <;> decide

/-- 确无证、县级证遇规定渔场或公海、省级证遇公海，恰好穷尽层级检查为否的情形。 -/
theorem issuer_insufficient_iff (a : Option (Option Tier)) (g h : FactStatus) :
    issuer.expected a g h = .negated ↔
      a = some none ∨
      (a = some (some .county) ∧ (g = .established ∨ h = .established)) ∨
      (a = some (some .province) ∧ h = .established) := by
  rcases a with _ | _ | t
  · cases g <;> cases h <;> decide
  · cases g <;> cases h <;> decide
  · cases t <;> cases g <;> cases h <;> decide

/-- 中央证满足本项，省级证须排除公海，县级证还须排除规定渔场。 -/
theorem issuer_sufficient_iff (a : Option (Option Tier)) (g h : FactStatus) :
    issuer.expected a g h = .established ↔
      a = some (some .central) ∨
      (a = some (some .province) ∧ h = .negated) ∨
      (a = some (some .county) ∧ g = .negated ∧ h = .negated) := by
  rcases a with _ | _ | t
  · cases g <;> cases h <;> decide
  · cases g <;> cases h <;> decide
  · cases t <;> cases g <;> cases h <;> decide

/-- 排除在他国管辖海域作业或确认已获法定批准，才排除此项违反。 -/
theorem foreign_breach_excluded_iff (f a : FactStatus) :
    foreignBreach.expected f a = .negated ↔ f = .negated ∨ a = .established := by
  cases f <;> cases a <;> decide

/-- 确认不用船或三证齐备，另须渔具、方法和其他条件全部符合。 -/
theorem eligibility_passed_iff (b o : FactStatus) (d : Document → FactStatus)
    (s : Standard → FactStatus) :
    eligibility.expected b d s o = .established ↔
      (b = .negated ∨ (d .ownership = .established ∧ d .nationality = .established ∧
        d .inspection = .established)) ∧ s .gear = .established ∧
        s .method = .established ∧ o = .established := by
  simp [eligibility, documents, standards, FactStatus.all, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff, and_assoc]

/-- 船证欠缺只有确认用船时才足以否定。渔具、方法或其他条件不符均可独立否定。 -/
theorem eligibility_failed_iff (b o : FactStatus) (d : Document → FactStatus)
    (s : Standard → FactStatus) :
    eligibility.expected b d s o = .negated ↔
      (b = .established ∧ (d .ownership = .negated ∨ d .nationality = .negated ∨
        d .inspection = .negated)) ∨ s .gear = .negated ∨ s .method = .negated ∨
        o = .negated := by
  simp [eligibility, documents, standards, FactStatus.all, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff, or_assoc]

/-- 上级限额不符独立否定地方检查，不依赖用船或材料能否查清。 -/
theorem local_check_failed_iff (b o q : FactStatus) (d : Document → FactStatus)
    (s : Standard → FactStatus) :
    localCheck.expected b d s o q = .negated ↔
      (b = .established ∧ (d .ownership = .negated ∨ d .nationality = .negated ∨
        d .inspection = .negated)) ∨ s .gear = .negated ∨ s .method = .negated ∨
        o = .negated ∨ q = .negated := by
  simp [localCheck, FactStatus.and_eq_negated_iff, eligibility_failed_iff, or_assoc]

/-- 用船待查、国籍证书确认欠缺、其余非船证条件满足时，许可条件待核，限额不符仍否定地方检查。 -/
theorem missing_nationality_pending (d : Document → FactStatus) (h : d .nationality = .negated) :
    eligibility.expected .undetermined d (fun _ => .established) .established = .undetermined ∧
    localCheck.expected .undetermined d (fun _ => .established) .established .negated = .negated := by
  simp [localCheck, eligibility, standards, documents, h, FactStatus.all]
  cases d .ownership <;> cases d .inspection <;> decide

/-- 含其他证载要求在内，任一项确认违反就否定本项符合性，反之亦然。 -/
theorem terms_failed_iff (ok : Term → FactStatus) :
    compliance.expected ok = .negated ↔ ∃ t, ok t = .negated := by
  have mem (t : Term) : t ∈ terms.expected := by cases t <;> decide
  simp [compliance, FactStatus.all_eq_negated_iff, mem]

/-- 航行、作业两方面均确认未越区才排除这项违反。 -/
theorem outside_zone_excluded_iff (s w : FactStatus) :
    zoneBreach.expected s w = .negated ↔ s = .negated ∧ w = .negated :=
  FactStatus.or_eq_negated_iff s w

/-- 至少命中一类船舶且事前已经检验合格，才否定检验顺序违反。 -/
theorem inspection_breach_excluded_iff (f : VesselCase → FactStatus) (p : FactStatus) :
    inspectionBreach.expected f p = .negated ↔
      (f .built = .established ∨ f .modified = .established ∨
       f .purchased = .established ∨ f .imported = .established) ∧ p = .established := by
  simp [inspectionBreach, vessels, eq_comm (a := FactStatus.established)]
  split <;> cases p <;> simp_all [FactStatus.not]

/-! ## 第32、33条的捕捞许可核对
2025-12-27 修订，依第90条自 2026-05-01 施行。以下按固定全文的修订日登记。
第32条第1、6款各有两条记录，逐句核对不同主体。第6款前句的分号在抽取时省去。
第33条的取得条件与地方限额均不代替发证权限审查，也不决定是否实际批准。
-/

open CnLaw.Semantics.Ecology.Fisheries.FisheriesLiability

/-- 捕捞许可的制度、发证门槛、涉外要求与个人例外，限第32条。 -/
@[legal_model, legal_non_action] inductive LicenceRule where
  | licensing
  | minimum (tier : Tier)
  | foreignApproval
  | treaty
  | agreement
  | foreignLaw
  | sporadicIndividualCatch
  | resourceManagement
  deriving DecidableEq

@[legal_model] def licenceSystem : LegalModel (List LicenceRule) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_004", "2025-12-27"⟩ (.ordinary 32) "1"
    "国家对捕捞业实行捕捞许可证制度。").literalModel
    "捕捞业实行许可制度。" "结合第六款核对是否属于捕捞作业。" [.licensing]

@[legal_model] def systemMap : LegalModel.EnumerationMapping licenceSystem :=
  licenceSystem.mapSingle "国家对捕捞业实行捕捞许可证制度。"

@[norm_projection] def systemProjection : LegalModel.EnumerationProjection licenceSystem :=
  systemMap.statement .purpose "国家" (systemMap.decodeWrapped "国家" "。")

@[legal_model] def ordinaryIssue : LegalModel (List LicenceRule) :=
  (licenceSystem.reading.source.atPosition (.ordinary 32) "1"
    "捕捞许可证由县级以上人民政府渔业渔政主管部门批准发放。").literalModel
    "一般下限为县级。" "只核主管部门层级。" [.minimum .county]

@[legal_model] def ordinaryMap : LegalModel.EnumerationMapping ordinaryIssue :=
  ordinaryIssue.mapSingle "捕捞许可证由县级以上人民政府渔业渔政主管部门批准发放。"

@[norm_projection] def ordinaryProjection : LegalModel.EnumerationProjection ordinaryIssue :=
  ordinaryMap.statement .authority "县级以上人民政府渔业渔政主管部门"
    (ordinaryMap.decodeExact "批准发放捕捞许可证" ordinaryIssue.quotation)

@[legal_model] def groundIssue : LegalModel (List LicenceRule) :=
  (licenceSystem.reading.source.atPosition (.ordinary 32) "2"
    "到国务院渔业渔政主管部门规定的渔业资源渔场从事捕捞作业的，应当取得省级以上人民政府渔业渔政主管部门批准发放的捕捞许可证。").literalModel
    "规定渔场的下限为省级。" "是否属于规定渔场须另核。" [.minimum .province]

@[legal_model] def groundMap : LegalModel.EnumerationMapping groundIssue :=
  groundIssue.mapSingle "到国务院渔业渔政主管部门规定的渔业资源渔场从事捕捞作业的，应当取得省级以上人民政府渔业渔政主管部门批准发放的捕捞许可证。"

@[norm_projection] def groundProjection : LegalModel.EnumerationProjection groundIssue :=
  groundMap.statement .duty "到国务院渔业渔政主管部门规定的渔业资源渔场从事捕捞作业的单位和个人"
    (groundMap.decodeWrapped "到国务院渔业渔政主管部门规定的渔业资源渔场从事捕捞作业的，应当" "。")
    (territorialScope := some "国务院渔业渔政主管部门规定的渔业资源渔场")

@[legal_model] def oceanIssue : LegalModel (List LicenceRule) :=
  (licenceSystem.reading.source.atPosition (.ordinary 32) "3"
    "到公海从事捕捞作业的，应当取得国务院渔业渔政主管部门批准发放的捕捞许可证，遵守中华人民共和国缔结或者参加的有关条约、协定。").literalModel
    "公海作业须取得中央主管部门发放的证，另须遵守有关条约、协定。"
    "条约、协定适用及履行另核。" [.minimum .central, .treaty, .agreement]

@[legal_model] def oceanMap : LegalModel.EnumerationMapping oceanIssue where
  entries := [("到公海从事捕捞作业的，应当取得国务院渔业渔政主管部门批准发放的捕捞许可证", [.minimum .central]),
    ("遵守中华人民共和国缔结或者参加的有关条约、协定。", [.treaty, .agreement])]

@[norm_projection] def oceanProjection : LegalModel.EnumerationProjection oceanIssue :=
  oceanMap.statement .duty "到公海从事捕捞作业的单位和个人"
    (oceanMap.decodeWrappedParts "，" [("到公海从事捕捞作业的，应当", ""), ("", "。")])
    (territorialScope := some "公海")

@[legal_model] def foreignWaters : LegalModel (List LicenceRule) :=
  (licenceSystem.reading.source.atPosition (.ordinary 32) "4"
    "到他国管辖海域从事捕捞作业的，应当经国务院渔业渔政主管部门批准，遵守中华人民共和国缔结或者参加的有关条约、协定以及有关国家的法律。").literalModel
    "另查中央主管部门批准、条约、协定和有关国家的法律。"
    "不以公海许可代替批准，不推定具体条约或外国法内容。" [.foreignApproval, .treaty, .agreement, .foreignLaw]

@[legal_model] def foreignMap : LegalModel.EnumerationMapping foreignWaters where
  entries := [("到他国管辖海域从事捕捞作业的，应当经国务院渔业渔政主管部门批准", [.foreignApproval]),
    ("遵守中华人民共和国缔结或者参加的有关条约、协定以及有关国家的法律。", [.treaty, .agreement, .foreignLaw])]

@[norm_projection] def foreignProjection : LegalModel.EnumerationProjection foreignWaters :=
  foreignMap.statement .duty "到他国管辖海域从事捕捞作业的单位和个人"
    (foreignMap.decodeWrappedParts "，" [("到他国管辖海域从事捕捞作业的，应当", ""), ("", "。")])
    (territorialScope := some "他国管辖海域")

/-- 复用第70条的行为分类，只对照第32条第5款禁令，不作处罚判断。 -/
@[legal_model] def barredDealings : LegalModel (List Art70LicenseAbuse) :=
  (licenceSystem.reading.source.atPosition (.ordinary 32) "5"
    "捕捞许可证不得买卖、出租、出借或者以其他形式转让，不得涂改、伪造、变造。").literalModel
    "禁止流转以及涂改、伪造、变造，其他形式转让为开放项。" "只限捕捞许可证。"
    [.buyOrSell, .lease, .lend, .otherTransfer, .alter, .forge, .counterfeitModify]

@[legal_model] def dealingsMap : LegalModel.EnumerationMapping barredDealings where
  entries := [("捕捞许可证不得买卖、出租、出借或者以其他形式转让", [.buyOrSell, .lease, .lend, .otherTransfer]),
    ("不得涂改、伪造、变造。", [.alter, .forge, .counterfeitModify])]

@[norm_projection] def dealingsProjection : LegalModel.EnumerationProjection barredDealings :=
  dealingsMap.statement .prohibition "任何单位和个人"
    (fun text => do
      let core ← text.dropSuffix? "捕捞许可证"
      let [a, b] := core.toString.splitOn "捕捞许可证，" | none
      return (← dealingsMap.decode ("捕捞许可证不得" ++ a)) ++ (← dealingsMap.decode ("不得" ++ b ++ "。")))

@[legal_model] def smallCatch : LegalModel (List LicenceRule) :=
  (licenceSystem.reading.source.atPosition (.ordinary 32) "6"
    "个人通过娱乐性垂钓或者手工采集的方式零星获得水产品的，不属于捕捞作业，不需要申请捕捞许可证").literalModel
    "个人以两种方式之一零星获得水产品，不属于捕捞作业，免申请。"
    "不用船本身不能证明免申请。" [.sporadicIndividualCatch]

@[legal_model] def catchMap : LegalModel.EnumerationMapping smallCatch :=
  smallCatch.mapSingle "个人通过娱乐性垂钓或者手工采集的方式零星获得水产品的，不属于捕捞作业，不需要申请捕捞许可证"

@[norm_projection] def catchProjection : LegalModel.EnumerationProjection smallCatch :=
  catchMap.statement .exemption "个人" (catchMap.decodeWrapped "个人" "")
    (prerequisites := ["通过娱乐性垂钓或者手工采集的方式零星获得水产品"])
    (wrongActors := ["单位"])

@[legal_model] def management : LegalModel (List LicenceRule) :=
  (licenceSystem.reading.source.atPosition (.ordinary 32) "6"
    "县级以上地方人民政府渔业渔政主管部门应当加强管理，防止破坏渔业资源。").literalModel
    "免申请仍保留地方主管部门加强管理、防止破坏资源的职责。" "不判断履职事实。" [.resourceManagement]

@[legal_model] def managementMap : LegalModel.EnumerationMapping management :=
  management.mapSingle "县级以上地方人民政府渔业渔政主管部门应当加强管理，防止破坏渔业资源。"

@[norm_projection] def managementProjection : LegalModel.EnumerationProjection management :=
  managementMap.statement .duty "县级以上地方人民政府渔业渔政主管部门"
    (managementMap.decodeWrapped "县级以上地方人民政府渔业渔政主管部门应当" "。")

/-- 第33条第1款三项分别核实，第2款另核地方许可证与上级指标的适应性。 -/
@[legal_model, legal_non_action] inductive Requirement where
  | certificates (kinds : List Document)
  | techniques (kinds : List Standard)
  | additional
  | quotaFit
  deriving DecidableEq

@[legal_model] def acquisition : LegalModel (List Requirement) :=
  (licenceSystem.reading.source.atPosition (.ordinary 33) "1"
    "取得捕捞许可证，应当具备下列条件：\n（一）有渔业船舶所有权登记证书、国籍证书和检验证书，不使用船舶从事捕捞作业的除外；\n（二）渔具、捕捞方法符合有关规定；\n（三）国务院渔业渔政主管部门规定的其他条件。").literalModel
    "无船只免三证，仍查渔具、方法和其他条件。" "限须申请者的取得条件，不推断受理程序。"
    [.certificates [.ownership, .nationality, .inspection], .techniques [.gear, .method], .additional]

@[legal_model] def acquisitionMap : LegalModel.EnumerationMapping acquisition :=
  .ofEntries [
    ("取得捕捞许可证，应当具备下列条件：\n（一）有渔业船舶所有权登记证书、国籍证书和检验证书，不使用船舶从事捕捞作业的除外；",
      [.certificates [.ownership, .nationality, .inspection]]),
    ("（二）渔具、捕捞方法符合有关规定；", [.techniques [.gear, .method]]),
    ("（三）国务院渔业渔政主管部门规定的其他条件。", [.additional])]

@[norm_projection] def acquisitionProjection : LegalModel.EnumerationProjection acquisition :=
  acquisitionMap.statement .procedure "申请捕捞许可证的单位和个人"
    (fun text => do
      let body ← text.dropPrefix? "应当具备下列条件："
      acquisitionMap.decodeWrappedParts "；"
        [("取得捕捞许可证，应当具备下列条件：\n", "；"), ("", "；"), ("", "。")] body.toString)
    (exceptions := ["不使用船舶从事捕捞作业的除外"])
    (joinPrintedLines := true)
    (wrongActors := ["县级以上地方人民政府渔业渔政主管部门"])
    (variants := [(fun t => t.replace "，不使用船舶从事捕捞作业的除外" "", none),
      (fun t => t.replace "、捕捞方法" "", none),
      (fun t => t.replace "；（三）国务院渔业渔政主管部门规定的其他条件" "", none)])

@[legal_model] def localLimit : LegalModel (List Requirement) :=
  (licenceSystem.reading.source.atPosition (.ordinary 33) "2"
    "县级以上地方人民政府渔业渔政主管部门批准发放的捕捞许可证，应当与上级人民政府渔业渔政主管部门下达的捕捞限额指标相适应。").literalModel
    "地方发证另核与上级下达的捕捞限额指标是否相适应。"
    "仅限县级以上地方主管部门，不计算指标分配。" [.quotaFit]

@[legal_model] def limitMap : LegalModel.EnumerationMapping localLimit :=
  localLimit.mapSingle "县级以上地方人民政府渔业渔政主管部门批准发放的捕捞许可证，应当与上级人民政府渔业渔政主管部门下达的捕捞限额指标相适应。"

@[norm_projection] def limitProjection : LegalModel.EnumerationProjection localLimit :=
  limitMap.statement .duty "县级以上地方人民政府渔业渔政主管部门"
    (limitMap.decodeExact "批准发放的捕捞许可证应当与上级人民政府渔业渔政主管部门下达的捕捞限额指标相适应"
      localLimit.quotation)
    (wrongActors := ["国务院渔业渔政主管部门"])
    (variants := [(fun t => t.replace "上级" "本级", none)])

/-- 对照第32条前三款的门槛与既有层级检查。条约和协定不参与层级计算。 -/
theorem issue_thresholds (a : Option (Option Tier)) (g h : FactStatus) :
    ordinaryIssue.expected = [.minimum .county] ∧
    groundIssue.expected = [.minimum .province] ∧
    oceanIssue.expected = [.minimum .central, .treaty, .agreement] ∧
    foreignWaters.expected = [.foreignApproval, .treaty, .agreement, .foreignLaw] ∧
    issuer.expected a g h = (meets .county a).and
      ((g.not.or (meets .province a)).and (h.not.or (meets .central a))) := by
  refine ⟨rfl, rfl, rfl, rfl, ?_⟩
  simp [issuer, general, designated, highSeas, FactStatus.all, FactStatus.and_established]

/-- 第32条第5款禁止范围与既有第70条行为分类对照，保留其他形式转让。 -/
theorem prohibited_forms (x : Art70LicenseAbuse) :
    x ∈ barredDealings.expected ∧ x ∈ art70Abuses.expected := by
  cases x <;> decide

@[legal_model] def exemption :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  smallCatch.reading.source.literalModel
    "须为个人，以娱乐性垂钓或手工采集零星获得水产品。"
    "否定仅排除此款免申请情形，其他适用要件另核。"
    (fun person fishing collecting sporadic => person.and ((fishing.or collecting).and sporadic))
    (externalFacts := ["个人身份、两种获取方式和零星获得水产品的事实分别核实。"])

/-- 三个必要条件均满足才免申请。任一被排除即排除此例外。 -/
theorem exemption_bounds (p f c r : FactStatus) :
    (exemption.expected p f c r = .established ↔
      p = .established ∧ (f = .established ∨ c = .established) ∧ r = .established) ∧
    (exemption.expected p f c r = .negated ↔
      p = .negated ∨ (f = .negated ∧ c = .negated) ∨ r = .negated) := by
  simp [exemption, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 独立解释解码出的检查项。限额单项只取上级指标适应性，不重复计算取得条件。 -/
@[legal_model] def assess : LegalModel (FactStatus → (Document → FactStatus) →
    (Standard → FactStatus) → FactStatus → FactStatus → List Requirement → FactStatus) :=
  acquisition.reading.source.literalModel
    "按解码项分别核查，无船例外只在第一项内部适用。"
    "仅对两款的完整解码结果分别求值，不把任意子集当成全部取得条件。"
    (fun boat docs tech other fit xs => FactStatus.all (xs.map fun
      | .certificates ds => boat.not.or (FactStatus.all (ds.map docs))
      | .techniques ss => FactStatus.all (ss.map tech)
      | .additional => other
      | .quotaFit => fit))
    (supporting := [localLimit.asRelatedSupport "地方发证单列核对。"])
    (externalFacts := ["用船、各证、渔具、方法、其他条件和指标适应性分别由外部核实。"])

variable (b o q : FactStatus) (d : Document → FactStatus) (s : Standard → FactStatus)

private theorem all_permuted {xs ys : List Requirement} (h : xs.Perm ys)
    (f : Requirement → FactStatus) :
    FactStatus.all (xs.map f) = FactStatus.all (ys.map f) := by
  rw [FactStatus.eq_iff_established_and_negated]
  simp only [FactStatus.all_eq_established_iff, FactStatus.all_eq_negated_iff,
    (h.map f).mem_iff, and_self]

/-- 核验器按排列比较解码列表。对任意通过这一比较的两组逐款求值，第二款独立等于指标事实。 -/
theorem decoded_conditions (xs ys : List Requirement)
    (hx : xs.Perm acquisition.expected) (hy : ys.Perm localLimit.expected) :
    assess.expected b d s o q xs = eligibility.expected b d s o ∧
    assess.expected b d s o q ys = q ∧
    (assess.expected b d s o q xs).and
      (assess.expected b d s o q ys) = localCheck.expected b d s o q := by
  have perm {us vs : List Requirement} (h : us.Perm vs) :
      assess.expected b d s o q us = assess.expected b d s o q vs :=
    all_permuted h (fun
      | .certificates ds => b.not.or (FactStatus.all (ds.map d))
      | .techniques ss => FactStatus.all (ss.map s)
      | .additional => o
      | .quotaFit => q)
  rw [perm hx, perm hy]
  simp [assess, acquisition, localLimit, LawSource.SourceText.literalModel, LegalModel.literal,
    localCheck, eligibility, documents, standards, FactStatus.all, FactStatus.and_established]

/-- 限第32条第6款以外的适用前提已核实且发证部门有权的情形。
外层缺值为例外待核，内层缺值为免申请。省级仍属地方，中央不套用地方限额。 -/
@[legal_model] def licenceReview : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
    Tier → FactStatus → (Document → FactStatus) → (Standard → FactStatus) →
    FactStatus → FactStatus → Option (Option FactStatus)) :=
  smallCatch.reading.source.literalModel
    "先辨个人免申请，再按有权发证部门区分取得条件和地方限额。"
    "免申请不免管理。只核第33条，不判断是否批准、涉外义务或持证作业是否合规。"
    (fun p f c r tier boat docs tech other fit =>
      match exemption.expected p f c r with
      | .undetermined => none
      | .established => some none
      | .negated => some (some (match tier with
        | .central => assess.expected boat docs tech other fit acquisition.expected
        | .county | .province => (assess.expected boat docs tech other fit acquisition.expected).and
            (assess.expected boat docs tech other fit localLimit.expected))))
    (methods := [.literal, .systematic])
    (supporting := [acquisition.asRelatedSupport "须申请时的取得条件。",
      localLimit.asRelatedSupport "地方主管部门发证另查指标。"])
    (externalFacts := ["第六款各项事实、已核实有权发证的部门层级、第三十三条各项事实。"])

/-- 适用性待核或免申请均不输出条件判断。适用时按实际层级回到原有两套检查。 -/
theorem licence_review_cases (p f c r : FactStatus) (t : Tier) :
    licenceReview.expected p f c r t b d s o q =
      if exemption.expected p f c r = .established then some none
      else if exemption.expected p f c r = .undetermined then none
      else some (some (if t = .central then eligibility.expected b d s o
                       else localCheck.expected b d s o q)) := by
  unfold licenceReview LawSource.SourceText.literalModel LegalModel.literal
  cases h : exemption.expected p f c r <;> cases t <;>
    simp [h, assess, localLimit, LawSource.SourceText.literalModel, LegalModel.literal,
      acquisition, eligibility, documents, standards, localCheck, FactStatus.all,
      FactStatus.and_established]

/-- 地方合并待核恰在至少一项待核且另一项未确定不符时出现。 -/
theorem local_pending_iff :
    localCheck.expected b d s o q = .undetermined ↔
      (eligibility.expected b d s o = .undetermined ∧ q ≠ .negated) ∨
      (eligibility.expected b d s o ≠ .negated ∧ q = .undetermined) :=
  FactStatus.and_eq_undetermined_iff _ _

/-- 已确认不用船时，任意船证事实均不改变待核边界。分开刻画免申请待核和
取得条件待核。县级、省级另查限额，中央发证不受该指标事实影响。 -/
theorem no_vessel_pending_iff (p f c r : FactStatus) (t : Tier) :
    let review := licenceReview.expected p f c r t .negated d s o q
    let checks := [s .gear, s .method, o] ++ (if t = .central then [] else [q])
    (review = none ↔
      ¬ (p = .established ∧ (f = .established ∨ c = .established) ∧ r = .established) ∧
      ¬ (p = .negated ∨ (f = .negated ∧ c = .negated) ∨ r = .negated)) ∧
    (review = some (some .undetermined) ↔
      (p = .negated ∨ (f = .negated ∧ c = .negated) ∨ r = .negated) ∧
      .undetermined ∈ checks ∧ .negated ∉ checks) := by
  dsimp only
  rw [licence_review_cases, ← (exemption_bounds p f c r).1, ← (exemption_bounds p f c r).2]
  cases exemption.expected p f c r
  · simp
  · have values :
        (if t = .central then eligibility.expected .negated d s o
         else localCheck.expected .negated d s o q) =
        FactStatus.all ([s .gear, s .method, o] ++ (if t = .central then [] else [q])) := by
      split <;> rw [FactStatus.eq_iff_established_and_negated] <;>
        simp [localCheck, FactStatus.all, FactStatus.and_eq_established_iff,
          FactStatus.and_eq_negated_iff, eligibility_passed_iff, eligibility_failed_iff,
          and_assoc, or_assoc]
    rw [values]
    simp only [reduceCtorEq, ↓reduceIte, Option.some.injEq, FactStatus.all_eq_undetermined_iff]
    generalize ([s .gear, s .method, o] ++ (if t = .central then [] else [q])) = xs
    simp [and_comm]
    constructor
    · exact fun ⟨hu, hn⟩ => ⟨fun h => hn .negated h rfl, hu⟩
    · exact fun ⟨hn, hu⟩ => ⟨hu, fun _ h he => hn (he ▸ h)⟩
  · simp

end CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence
