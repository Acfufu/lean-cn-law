import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Shared.FixedFine

/-!
《中华人民共和国体育法》第87、114、115条。2022-06-24 修订，2023-01-01 施行。
https://www.sport.gov.cn/n10503/c24405484/content.html
每次核对同一设施、行为及限改程序。各条分别筛查，不推导并罚。
-/
namespace CnLaw.Semantics.Sports.Facilities
open CnLaw CnLaw.Organization CnLaw.TimePeriod CnLaw.Semantics.FixedFine

@[legal_source] def protectionText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_025", "2022-06-24"⟩ (.ordinary 87) "1"
    "任何单位和个人不得侵占公共体育场地设施及其建设用地，不得擅自拆除公共体育场地设施，不得擅自改变公共体育场地设施的功能、用途或者妨碍其正常使用。"

@[legal_source] def occupationText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_025", "2022-06-24"⟩ (.ordinary 87) "2"
    "因特殊需要临时占用公共体育场地设施超过十日的，应当经本级人民政府体育行政部门同意；超过三个月的，应当报上一级人民政府体育行政部门批准。"

@[legal_source] def rebuildingText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_025", "2022-06-24"⟩ (.ordinary 87) "3"
    "经批准拆除公共体育场地设施或者改变其功能、用途的，应当依照国家有关法律、行政法规的规定先行择地重建。"

@[legal_source] def damageText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_025", "2022-06-24"⟩ (.ordinary 114) "1"
    "违反本法规定，侵占、破坏公共体育场地设施的，由县级以上地方人民政府体育行政部门会同有关部门予以制止，责令改正，并可处实际损失五倍以下的罚款。"

@[legal_source] def temporaryText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_025", "2022-06-24"⟩ (.ordinary 115) "1"
    "违反本法规定，未经批准临时占用公共体育场地设施的，由县级以上地方人民政府体育行政部门会同有关部门责令限期改正；逾期未改正的，对公共体育场地设施管理单位处十万元以上五十万元以下的罚款；有违法所得的，没收违法所得。"

/-- 同一次拟议或已实施的拆改，共用该行为的批准状态。 -/
@[legal_model] structure Works where
  facilityTaken : FactStatus
  landTaken : FactStatus
  demolition : FactStatus
  functionChanged : FactStatus
  useChanged : FactStatus
  approved : FactStatus
  obstruction : FactStatus
  rebuiltElsewhereFirst : FactStatus

@[legal_model] structure Protection where
  prohibited : FactStatus
  rebuildDue : FactStatus
  rebuildMissing : FactStatus
  deriving DecidableEq

@[legal_model] def protect (w : Works) : Protection :=
  let change := w.demolition.or (w.functionChanged.or w.useChanged)
  let duty := change.and w.approved
  ⟨(w.facilityTaken.or w.landTaken).or ((change.and w.approved.not).or w.obstruction),
   duty, duty.and w.rebuiltElsewhereFirst.not⟩

@[legal_model] def protectModel : LegalModel (Works → Protection) :=
  protectionText.literalModel "侵占或妨碍独立核查。拆改擅自实施受禁止，经批准则查先行择地重建。"
    "任何单位或个人。妨碍按本款所禁妨碍核定，批准仅对应本次拆改。" protect
    (supporting := [⟨rebuildingText, .relatedProvision, "第三款要求按有关法律、行政法规先行择地重建。"⟩])
    (externalFacts := ["侵占、妨碍、拆改及批准范围、依法先行择地重建情况。"])

theorem rebuild_iff (w : Works) :
    (protect w).rebuildMissing = .established ↔
      ((w.demolition = .established ∨ w.functionChanged = .established ∨
        w.useChanged = .established) ∧ w.approved = .established) ∧
        w.rebuiltElsewhereFirst = .negated := by
  simp [protect, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff]

/-- 第114条。none 表示不罚，some 0 表示提出零额罚款，二者分开。 -/
@[legal_model] structure DamageReview where
  stopAndCorrect : FactStatus
  fineChoiceFits : FactStatus
  deriving DecidableEq

@[legal_model] def reviewDamage (w : Works) (unlawfulDamage : FactStatus)
    (lossFen proposalFen : Option Nat) : DamageReview :=
  let trigger := w.facilityTaken.or unlawfulDamage
  let fits := match proposalFen, lossFen with
    | none, _ => FactStatus.established
    | some 0, _ => .negated
    | some (_ + 1), none => .undetermined
    | some (k + 1), some loss => .ofBool (decide (k + 1 ≤ 5 * loss))
  ⟨trigger, trigger.and fits⟩

@[legal_model] def damageModel : LegalModel (Works → FactStatus → Option Nat → Option Nat → DamageReview) :=
  damageText.literalModel "违法侵占设施或破坏设施须制止并责令改正。罚款可省，正额最高为实际损失五倍。"
    "县级以上地方人民政府体育行政部门会同有关部门。仅侵占建设用地不能据此推定侵占设施。" reviewDamage
    (supporting := [⟨protectionText, .relatedProvision, "第一款所禁侵占对象分别核定。"⟩])
    (externalFacts := ["设施侵占或违法破坏、已核定实际损失和拟罚金额（分）。"])

theorem fine_cap_iff (w : Works) (d : FactStatus) (loss amount : Nat) :
    (reviewDamage w d (some loss) (some amount)).fineChoiceFits = .established ↔
      (w.facilityTaken = .established ∨ d = .established) ∧
      0 < amount ∧ amount ≤ 5 * loss := by
  cases amount <;> simp [reviewDamage, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.ofBool_eq_established_iff]

theorem omission (w : Works) (d : FactStatus) (loss : Option Nat) :
    (reviewDamage w d loss none).fineChoiceFits = (w.facilityTaken.or d) := by
  simp [reviewDamage, FactStatus.and_established]

@[legal_auxiliary "仅供反例共用的建设用地测试数据"] private def landOnly : Works :=
  ⟨.negated, .established, .negated, .negated, .negated, .undetermined, .negated, .undetermined⟩

example : (protect landOnly).prohibited = .established ∧
    (reviewDamage landOnly .negated none none).stopAndCorrect = .negated ∧
    reviewDamage landOnly .established (some 101) (some 505) = ⟨.established, .established⟩ ∧
    reviewDamage landOnly .established (some 101) (some 506) = ⟨.established, .negated⟩ ∧
    reviewDamage landOnly .established (some 0) none = ⟨.established, .established⟩ ∧
    reviewDamage landOnly .established (some 0) (some 1) = ⟨.established, .negated⟩ ∧
    reviewDamage landOnly .established none (some 0) = ⟨.established, .negated⟩ ∧
    reviewDamage landOnly .established none (some 1) = ⟨.established, .undetermined⟩ := by decide

example : let w := { landOnly with landTaken := .negated, demolition := .established, approved := .established, rebuiltElsewhereFirst := .negated }
    protect w = ⟨.negated, .established, .established⟩ ∧
    protect { w with approved := .negated } = ⟨.established, .negated, .negated⟩ := by decide

/-- 以依法核定的零日为起点，采用对应日、缺日截到月末的计期方案。 -/
@[legal_model] structure Approvals where
  localConsentDue : FactStatus
  higherApprovalDue : FactStatus
  deriving DecidableEq

@[legal_model] def approvals (specialTemporary : FactStatus) (dates : Option (Ymd × Ymd)) :
    Approvals :=
  let pending := specialTemporary.and .undetermined
  match dates with
  | none => ⟨pending, pending⟩
  | some (start, last) =>
    if start.valid && last.valid && start.le last then
      let localDue := specialTemporary.and (.ofBool (decide (start.toOrdinal + 10 < last.toOrdinal)))
      match start.addMonthsClamped? 3 with
      | some limit => ⟨localDue, specialTemporary.and (.ofBool (limit.lt last))⟩
      | none => ⟨localDue, pending⟩
    else ⟨pending, pending⟩

@[legal_model] def approvalsModel : LegalModel (FactStatus → Option (Ymd × Ymd) → Approvals) :=
  occupationText.literalModel "特殊需要临时占用超过十日查本级同意，超过三个月查上一级批准。"
    "分别输出两个门槛，不推定上级批准可替代本级同意。" approvals
    (assumptions := ["按给定零日算实际经过日数，月末缺日取当月末，不作工作日顺延。"])
    (externalFacts := ["特殊需要临时占用、计期基准日和核查末日。"])

theorem thresholds (s : FactStatus) (a b limit : Ymd)
    (valid : (a.valid && b.valid && a.le b) = true)
    (month : a.addMonthsClamped? 3 = some limit) :
    ((approvals s (some (a,b))).localConsentDue = .established ↔
      s = .established ∧ a.toOrdinal + 10 < b.toOrdinal) ∧
    ((approvals s (some (a,b))).higherApprovalDue = .established ↔
      s = .established ∧ limit.lt b = true) := by
  simp only [approvals, valid, ↓reduceIte, month]
  simp [FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff]

theorem invalid_period (a b : Ymd) (h : (a.valid && b.valid && a.le b) = false) :
    approvals .established (some (a,b)) = ⟨.undetermined, .undetermined⟩ := by
  simp only [approvals, h, Bool.false_eq_true, ↓reduceIte]
  rfl

example :
    approvals .established (some (⟨2023,11,30⟩, ⟨2023,12,10⟩)) = ⟨.negated, .negated⟩ ∧
    approvals .established (some (⟨2023,11,30⟩, ⟨2023,12,11⟩)) = ⟨.established, .negated⟩ ∧
    approvals .established (some (⟨2023,11,30⟩, ⟨2024,2,29⟩)) = ⟨.established, .negated⟩ ∧
    approvals .established (some (⟨2023,11,30⟩, ⟨2024,3,1⟩)) = ⟨.established, .established⟩ ∧
    approvals .established (some (⟨2023,11,30⟩, ⟨2024,2,30⟩)) = ⟨.undetermined, .undetermined⟩ := by decide

/-- 仅从第87条第二款向第115条移送的线索。consentCounts 表示本级同意
是否也属于第115条的批准。对其他来源已独立认定的违法占用可直接用 enforcement。 -/
@[legal_model] def referral (due : Approvals) (consent approval consentCounts : FactStatus) :=
  (due.higherApprovalDue.and approval.not).or
    ((due.localConsentDue.and consent.not).and consentCounts)

@[legal_model] def referralModel : LegalModel
    (Approvals → FactStatus → FactStatus → FactStatus → FactStatus) :=
  temporaryText.literalModel "应报上一级批准而未获批准可移送。仅缺本级同意时保留批准范围分歧。"
    "移送仅指第87条第二款提供的第115条适用依据，不推断其他占用合法。" referral
    (supporting := [⟨occupationText, .relatedProvision, "第二款分别使用同意和批准。"⟩])
    (externalFacts := ["两级手续及本级同意能否计入批准的解释选择。"])

theorem higher_controls (localDue consent reading : FactStatus) :
    referral ⟨localDue, .established⟩ consent .negated reading = .established := by
  rfl

theorem consent_only (approval reading : FactStatus) :
    referral ⟨.established, .negated⟩ .negated approval reading = reading := by
  cases reading <;> rfl

example :
    let due := approvals .established (some (⟨2023,11,30⟩, ⟨2023,12,11⟩))
    referral due .negated .negated .established = .established ∧
    referral due .negated .negated .negated = .negated ∧
    referral due .negated .negated .undetermined = .undetermined ∧
    referral due .undetermined .negated .established = .undetermined ∧
    referral due .established .negated .undetermined = .negated := by decide

/-- 逾期以同一限改令依法确定的末日为界。未发令、期限或改正证据不明分别输入。
两列没收分别对应末分句独立适用和承接逾期条件的解释。 -/
@[legal_model] structure EnforcementResult where
  orderCorrection : FactStatus
  managerFineDue : FactStatus
  managerAmountFits : FactStatus
  confiscateIndependent : FactStatus
  confiscateAfterDefault : FactStatus
  deriving DecidableEq

@[legal_model] def enforcement (unauthorized ordered expired correctedInTime proceeds : FactStatus)
    (proposalFen : Nat) : EnforcementResult :=
  let defaulted := (ordered.and expired).and correctedInTime.not
  let fine := unauthorized.and defaulted
  ⟨unauthorized, fine, fine.and (.ofBool (accepts (.band false 100000 500000) proposalFen)),
    unauthorized.and proceeds, fine.and proceeds⟩

@[legal_model] def enforcementModel : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Nat → EnforcementResult) :=
  temporaryText.literalModel "违法未经批准临时占用须限改，逾期未改罚管理单位十万至五十万元。有所得的没收并列两种句读。"
    "县级以上地方人民政府体育行政部门会同有关部门。核对同一限改令，拟罚按分，零代表未罚。" enforcement
    (externalFacts := ["未经批准违法临时占用、已责令限改、已过期限、按期改正、违法所得及拟罚额。"])

theorem manager_fine_iff (u o e c p : FactStatus) (n : Nat) :
    (enforcement u o e c p n).managerAmountFits = .established ↔
      (u = .established ∧ (o = .established ∧ e = .established) ∧ c = .negated) ∧
      10000000 ≤ n ∧ n ≤ 50000000 := by
  simp [enforcement, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, accepts_band]

theorem confiscation_split_iff (u o e c p : FactStatus) (n : Nat) :
    ((enforcement u o e c p n).confiscateIndependent = .established ∧
     (enforcement u o e c p n).confiscateAfterDefault = .negated) ↔
      (u = .established ∧ p = .established) ∧
      (o = .negated ∨ e = .negated ∨ c = .established) := by
  simp only [enforcement, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff]
  constructor
  · rintro ⟨⟨rfl,rfl⟩, h⟩
    simpa [or_assoc] using h
  · rintro ⟨⟨rfl,rfl⟩, h⟩
    simp [or_assoc, h]

theorem overdue_without_approval (l consent reading p : FactStatus) (n : Nat) :
    (enforcement (referral ⟨l, .established⟩ consent .negated reading)
      .established .established .negated p n).managerAmountFits = .established ↔
    10000000 ≤ n ∧ n ≤ 50000000 := by
  simp [manager_fine_iff, higher_controls]

example :
    let u := referral (approvals .established (some (⟨2023,11,30⟩, ⟨2024,3,1⟩)))
      .established .negated .undetermined
    let assess := enforcement u .established .established .negated .established
    (assess 9999999).managerAmountFits = .negated ∧
    (assess 10000000).managerAmountFits = .established ∧
    (assess 50000000).managerAmountFits = .established ∧
    (assess 50000001).managerAmountFits = .negated ∧
    enforcement u .established .established .established .established 10000000 =
      ⟨.established, .negated, .negated, .established, .negated⟩ ∧
    enforcement u .established .undetermined .negated .established 10000000 =
      ⟨.established, .undetermined, .undetermined, .established, .undetermined⟩ := by decide

/-- 规范效果及计量单位。各款按实际记录核对，分号后的适用条件见 enforcement。 -/
@[legal_model, legal_non_action] inductive Rule where
  | facilityAndLand | unauthorizedDemolition | unauthorizedChange | obstruction
  | localConsentOverDays (days : Nat)
  | higherApprovalOverMonths (calendarMonths : Nat)
  | priorRebuilding
  | stop | correct | optionalLossCap (multiple : Nat)
  | correctionOrder | managerBand (minYuan maxYuan : Nat) | confiscation
  deriving DecidableEq

@[legal_model] def prohibitions : LegalModel (List Rule) :=
  protectionText.literalModel "对任何单位和个人分别核对侵占、擅拆、擅改及妨碍。"
    "第87条第1款。侵占同时涵盖建设用地。"
    [.facilityAndLand, .unauthorizedDemolition, .unauthorizedChange, .obstruction]

@[legal_model] def prohibitionsMap : LegalModel.EnumerationMapping prohibitions :=
  prohibitions.mapSingleExplicit
    "任何单位和个人不得侵占公共体育场地设施及其建设用地，不得擅自拆除公共体育场地设施，不得擅自改变公共体育场地设施的功能、用途或者妨碍其正常使用"
    [.facilityAndLand, .unauthorizedDemolition, .unauthorizedChange, .obstruction]

@[norm_projection] def prohibitionProjection : LegalModel.EnumerationProjection prohibitions :=
  prohibitionsMap.statement .prohibition "任何单位和个人"
    (decode := prohibitionsMap.decodeExact
      "不得侵占公共体育场地设施及其建设用地，不得擅自拆除公共体育场地设施，不得擅自改变功能、用途或者妨碍正常使用"
      "任何单位和个人不得侵占公共体育场地设施及其建设用地，不得擅自拆除公共体育场地设施，不得擅自改变公共体育场地设施的功能、用途或者妨碍其正常使用")

@[legal_model] def levels : LegalModel (List Rule) :=
  occupationText.literalModel "超过十日与超过三个月分别对应本级同意和上一级批准。"
    "第87条第2款。限因特殊需要临时占用。"
    [.localConsentOverDays 10, .higherApprovalOverMonths 3]

@[legal_model] def levelsMap : LegalModel.EnumerationMapping levels :=
  levels.mapSingleExplicit
    "因特殊需要临时占用公共体育场地设施超过十日的，应当经本级人民政府体育行政部门同意；超过三个月的，应当报上一级人民政府体育行政部门批准"
    [.localConsentOverDays 10, .higherApprovalOverMonths 3]

@[norm_projection] def levelsProjection : LegalModel.EnumerationProjection levels :=
  levelsMap.statement .procedure "临时占用公共体育场地设施的单位或个人"
    (decode := levelsMap.decodeExact
      "临时占用超过十日的应经本级人民政府体育行政部门同意；超过三个月的应报上一级人民政府体育行政部门批准"
      "因特殊需要临时占用公共体育场地设施超过十日的，应当经本级人民政府体育行政部门同意；超过三个月的，应当报上一级人民政府体育行政部门批准")
    (prerequisites := ["因特殊需要临时占用公共体育场地设施"])
    (proceduralTiming := some "超过十日；超过三个月")
    (quantityConstraint := some "十日；三个月")
    -- 改写端点后不再是已核实的抽取语句，精确解码应返回 none。
    (variants := [(fun t => t.replace "超过十日" "达到十日", none),
                  (fun t => t.replace "超过三个月" "达到三个月", none)])
    (wrongActors := ["公共体育场地设施管理单位"])

@[legal_model] def relocation : LegalModel (List Rule) :=
  rebuildingText.literalModel "经批准拆除或改变功能、用途时依法先行择地重建。"
    "第87条第3款。仅核对义务次序。" [.priorRebuilding]

@[legal_model] def relocationMap : LegalModel.EnumerationMapping relocation :=
  relocation.mapSingleExplicit
    "经批准拆除公共体育场地设施或者改变其功能、用途的，应当依照国家有关法律、行政法规的规定先行择地重建"
    [.priorRebuilding]

@[norm_projection] def relocationProjection : LegalModel.EnumerationProjection relocation :=
  relocationMap.statement .duty "经批准拆除或改变功能、用途的单位"
    (decode := relocationMap.decodeWrapped "经批准拆除公共体育场地设施或者改变其功能、用途的，" "")
    (prerequisites := ["经批准拆除公共体育场地设施或者改变其功能、用途"])

@[legal_model] def damageRules : LegalModel (List Rule) :=
  damageText.literalModel "制止、责令改正并可按实际损失五倍以下罚款。"
    "第114条。限违法侵占、破坏公共体育场地设施。" [.stop, .correct, .optionalLossCap 5]

@[legal_model] def damageMap : LegalModel.EnumerationMapping damageRules :=
  damageRules.mapSingleExplicit
    "违反本法规定，侵占、破坏公共体育场地设施的，由县级以上地方人民政府体育行政部门会同有关部门予以制止，责令改正，并可处实际损失五倍以下的罚款"
    [.stop, .correct, .optionalLossCap 5]

@[norm_projection] def damageProjection : LegalModel.EnumerationProjection damageRules :=
  damageMap.statement .penalty "侵占、破坏公共体育场地设施的行为人"
    (decode := damageMap.decodeWrapped "违反本法规定，侵占、破坏公共体育场地设施的，")
    (prerequisites := ["违反本法规定", "侵占、破坏公共体育场地设施"])
    (quantityConstraint := some "实际损失五倍以下")

@[legal_model] def temporaryRules : LegalModel (List Rule) :=
  temporaryText.literalModel "限期改正、逾期未改罚管理单位、有所得的没收分别核对。"
    "第115条。抽取条件保留原顺序，末句适用分歧另查。"
    [.correctionOrder, .managerBand 100000 500000, .confiscation]

@[legal_model] def temporaryMap : LegalModel.EnumerationMapping temporaryRules :=
  temporaryRules.mapSingleExplicit
    "违反本法规定，未经批准临时占用公共体育场地设施的，由县级以上地方人民政府体育行政部门会同有关部门责令限期改正；逾期未改正的，对公共体育场地设施管理单位处十万元以上五十万元以下的罚款；有违法所得的，没收违法所得"
    [.correctionOrder, .managerBand 100000 500000, .confiscation]

@[norm_projection] def temporaryProjection : LegalModel.EnumerationProjection temporaryRules :=
  temporaryMap.statement .penalty "未经批准临时占用公共体育场地设施的行为人；公共体育场地设施管理单位"
    (decode := temporaryMap.decodeWrapped "违反本法规定，未经批准临时占用公共体育场地设施的，")
    (prerequisites := ["违反本法规定", "未经批准临时占用公共体育场地设施", "逾期未改正"])
    (proceduralTiming := some "限期改正；逾期未改正")
    (quantityConstraint := some "十万元以上五十万元以下")
    (wrongActors := ["未经批准临时占用公共体育场地设施的行为人"])

@[legal_auxiliary "三值合取结合律，统一保护、移送和限改后果的折叠顺序。"]
private theorem and_assoc (a b c : FactStatus) :
    (a.and b).and c = a.and (b.and c) := by cases a <;> cases b <;> cases c <;> rfl

@[legal_auxiliary "三值析取结合律，将分组的禁止情形展开为列表折叠。"]
private theorem or_assoc_status (a b c : FactStatus) :
    (a.or b).or c = a.or (b.or c) := by cases a <;> cases b <;> cases c <;> rfl

theorem protection_status (w : Works) :
    let changes := FactStatus.any [w.demolition, w.functionChanged, w.useChanged]
    protect w =
      ⟨.any [w.facilityTaken, w.landTaken, changes.and w.approved.not, w.obstruction],
       .all [changes, w.approved], .all [changes, w.approved, w.rebuiltElsewhereFirst.not]⟩ := by
  simp [protect, FactStatus.any, FactStatus.all, FactStatus.and_established,
    FactStatus.or_negated, and_assoc, or_assoc_status]

theorem damage_status (w : Works) (d : FactStatus) (loss : Option Nat) (amount : Nat) :
    reviewDamage w d loss (some amount) =
      ⟨.any [w.facilityTaken, d],
       .all [w.facilityTaken.or d, .ofBool (decide (0 < amount)),
         (loss.map fun n => FactStatus.ofBool (decide (amount ≤ 5 * n))).getD .undetermined]⟩ := by
  cases amount <;> cases loss <;>
    simp [reviewDamage, FactStatus.any, FactStatus.all, FactStatus.or_negated,
      FactStatus.and_established, FactStatus.established_and, FactStatus.negated_and,
      FactStatus.ofBool]

theorem referral_status (due : Approvals) (c a r : FactStatus) :
    referral due c a r =
      .any [.all [due.higherApprovalDue, a.not], .all [due.localConsentDue, c.not, r]] := by
  simp [referral, FactStatus.all, FactStatus.any, FactStatus.and_established,
    FactStatus.or_negated, and_assoc]

theorem enforcement_status (u o e c p : FactStatus) (n : Nat) :
    enforcement u o e c p n =
      ⟨u, .all [u, o, e, c.not],
       .all [u, o, e, c.not, .ofBool (decide (10000000 ≤ n ∧ n ≤ 50000000))],
       .all [u, p], .all [u, o, e, c.not, p]⟩ := by
  have band : accepts (.band false 100000 500000) n =
      decide (10000000 ≤ n ∧ n ≤ 50000000) := by
    apply Bool.eq_iff_iff.mpr
    simp [accepts_band]
  simp [enforcement, band, FactStatus.all, FactStatus.and_established, and_assoc]

theorem calendar_status (s : FactStatus) (a b : Ymd) :
    approvals s (some (a,b)) =
      if a.valid && b.valid && a.le b then
        ⟨s.and (.ofBool (decide (a.toOrdinal + 10 < b.toOrdinal))),
         s.and (((a.addMonthsClamped? 3).map fun m => FactStatus.ofBool (m.lt b)).getD .undetermined)⟩
      else ⟨s.and .undetermined, s.and .undetermined⟩ := by
  cases h : a.addMonthsClamped? 3 <;> simp [approvals, h]

theorem missing_period (s : FactStatus) :
    approvals s none = ⟨s.and .undetermined, s.and .undetermined⟩ := rfl

example :
    damageProjection.decode "由县级以上地方人民政府体育行政部门会同有关部门予以制止，责令改正，并可处实际损失五倍以下的罚款" =
      some damageRules.expected := by decide +kernel

example :
    temporaryProjection.decode "由县级以上地方人民政府体育行政部门会同有关部门责令限期改正；逾期未改正的，对公共体育场地设施管理单位处十万元以上五十万元以下的罚款；有违法所得的，没收违法所得" =
      some temporaryRules.expected := by decide +kernel

example :
    prohibitionProjection.decode "不得侵占公共体育场地设施及其建设用地，不得擅自拆除公共体育场地设施，不得擅自改变功能、用途或者妨碍正常使用" =
      some prohibitions.expected := by decide +kernel

example :
    levelsProjection.decode "临时占用超过十日的应经本级人民政府体育行政部门同意；超过三个月的应报上一级人民政府体育行政部门批准" =
      some levels.expected := by decide +kernel

example :
    levelsProjection.decode "临时占用达到十日的应经本级人民政府体育行政部门同意；超过三个月的应报上一级人民政府体育行政部门批准" = none ∧
    levelsProjection.decode "临时占用超过十日的应经本级人民政府体育行政部门同意；达到三个月的应报上一级人民政府体育行政部门批准" = none := by decide +kernel

example :
    relocationProjection.decode "应当依照国家有关法律、行政法规的规定先行择地重建" =
      some relocation.expected := by decide +kernel

end CnLaw.Semantics.Sports.Facilities
