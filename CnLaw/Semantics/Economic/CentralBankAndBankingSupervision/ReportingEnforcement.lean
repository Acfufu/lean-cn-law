import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.BankingSupervisionDuties
import CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.BankingSupervisionLiability

/-!
# 监管报送要求与逾期未改的罚款
《中华人民共和国银行业监督管理法》第33、47条，2006-10-31 修正，2007-01-01 施行。
https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=12539

逐项审查同一有权监管机构、受监管机构、资料和报送事项。先外核主体、授权及
第50、51条特别规定，分别输入两条的一般规则是否适用。否定仅排除本条路径。
第47条的报表、报告等文件资料不限于第33条列举。虚假或隐瞒重要事实另看第46条。
-/

namespace CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.ReportingEnforcement
open CnLaw CnLaw.Organization

/-- 资料按主张的第33条类别逐项归类，审计报告还须核出具人。 -/
@[legal_model, legal_non_action] inductive Material where
  | balanceSheet | incomeStatement | otherAccounting | statistics | management | audit
  deriving DecidableEq, Repr

@[legal_model] def materials : LegalModel (List Material) :=
  LegalModel.literal (.inEdition ⟨"cn_05_035", "2006-10-31"⟩ (.ordinary 33) "1"
    "银行业监督管理机构根据履行职责的需要，有权要求银行业金融机构按照规定报送资产负债表、利润表和其他财务会计、统计报表、经营管理资料以及注册会计师出具的审计报告。")
    "依履职需要按规定要求银行业金融机构报送的资料范围。"
    "其他财务会计报表保留开放分类，注册会计师出具限定审计报告。"
    [.balanceSheet, .incomeStatement, .otherAccounting, .statistics, .management, .audit]

@[legal_model] def materialsMap : LegalModel.EnumerationMapping materials :=
  materials.mapEntries [
    ("银行业监督管理机构根据履行职责的需要，有权要求银行业金融机构按照规定报送资产负债表", [.balanceSheet]),
    ("利润表和其他财务会计", [.incomeStatement, .otherAccounting]),
    ("统计报表", [.statistics]),
    ("经营管理资料以及注册会计师出具的审计报告", [.management, .audit])]

@[norm_projection] def materialsProjection : LegalModel.EnumerationProjection materials :=
  materialsMap.statement .authority "银行业监督管理机构"
    (decode := materialsMap.decodeParts "、" ["银行业监督管理机构根据履行职责的需要，有权", "", "", ""])
    (prerequisites := ["根据履行职责的需要"])
    (variants := [(fun t => t.replace "注册会计师出具的" "", none)])

/-- 类别是否符合与审计报告签发资格分开取证。 -/
@[legal_model] structure Request where
  applies33 : FactStatus
  needed : FactStatus
  prescribed : FactStatus
  category : Material
  matchesCategory : FactStatus
  byCPA : FactStatus

@[legal_model] def mayRequest : LegalModel (Request → FactStatus) :=
  materials.withExpected (fun x : Request =>
    -- applies33 单独判断本条路径，既有模型在适用域内核对其余条件。
    x.applies33.and (BankingSupervisionDuties.periodicReportSubmissionPower.expected
      .established x.needed x.prescribed
      (x.matchesCategory.and (if x.category = .audit then x.byCPA else .established))))
    (conclusion := "核对适用、履职需要、规定和资料类别，审计报告另核注册会计师出具。")

/-- 第47条不以第33条的个别要求为唯一报送依据。
requested 表示已提出具体要求，independent 表示另有适用的报送规定。
failure 核对按该事项的内容、时间和方式未提供的事实，不从监管权推出。 -/
@[legal_model] structure Record where
  request : Request
  applies47 : FactStatus
  requested : FactStatus
  independent : FactStatus
  failure : FactStatus

@[legal_model] def correction : LegalModel (Record → FactStatus) :=
  LegalModel.literal (.inEdition ⟨"cn_05_035", "2006-10-31"⟩ (.ordinary 47) "1"
    "银行业金融机构不按照规定提供报表、报告等文件、资料的，由银行业监督管理机构责令改正，逾期不改正的，处十万元以上三十万元以下罚款。")
    "核实同一事项的报送依据和未按规定提供事实后，银行业监督管理机构应责令改正。"
    "外核第47条主体及资料适用范围。两种依据可并存，具体要求路径须已依法提出。"
    (fun x : Record => x.applies47.and (x.failure.and
      (x.independent.or (x.requested.and (mayRequest.expected x.request)))))

@[legal_model, legal_non_action] inductive Stage where
  | correctionOrder | overdueCondition | overdueFine
  deriving DecidableEq, Repr

@[legal_model] def stages : LegalModel (List Stage) :=
  correction.withExpected [.correctionOrder, .overdueCondition, .overdueFine]
    (conclusion := "责令改正与逾期不改的十万元至三十万元罚款分阶段核对。")

@[legal_model] def stagesMap : LegalModel.EnumerationMapping stages :=
  stages.mapEntries [
    ("银行业金融机构不按照规定提供报表、报告等文件、资料的，由银行业监督管理机构责令改正", [.correctionOrder]),
    ("逾期不改正的", [.overdueCondition]),
    ("处十万元以上三十万元以下罚款", [.overdueFine])]

@[norm_projection] def stagesProjection : LegalModel.EnumerationProjection stages :=
  stagesMap.statement .penalty "银行业监督管理机构"
    (decode := stagesMap.decodeParts "，" ["银行业金融机构不按照规定提供报表、报告等文件、资料的，由银行业监督管理机构", "", ""])
    (prerequisites := ["银行业金融机构不按照规定提供报表、报告等文件、资料"])
    (proceduralTiming := some "逾期不改正的")
    (quantityConstraint := some "十万元以上三十万元以下罚款")
    (variants := [(fun t => t.replace "逾期不改正的，" "", none)])

/-- 以依法核定的最后可改正时点为零，正值才是逾期，单位与精度由案卷统一。
ordered 是实际已依法责令，curedByEnd 是在期限内已经改正，迟改不倒填。 -/
@[legal_model] structure FollowUp where
  ordered : FactStatus
  offset : Option Int
  curedByEnd : FactStatus

@[legal_model] def fineDue : LegalModel (Record → FollowUp → FactStatus) :=
  correction.withExpected (fun (x : Record) (y : FollowUp) =>
    let expired : FactStatus := match y.offset with
      | none => .undetermined
      | some t => if 0 < t then .established else .negated
    (correction.expected x).and (y.ordered.and (expired.and y.curedByEnd.not)))
    (conclusion := "有责令改正事由且实际已责令，超过期限仍未按期改正，才触发本条罚款。")

/-- 只核本条通常罚幅中的拟处罚款，不自动选择具体金额。 -/
@[legal_model] def amountAllowed : LegalModel (Record → FollowUp → Nat → FactStatus) :=
  fineDue.withExpected (fun (x : Record) (y : FollowUp) (amountFen : Nat) =>
    if 10000000 ≤ amountFen ∧ amountFen ≤ 30000000 then fineDue.expected x y else .negated)
    (conclusion := "触发罚款时，十万元、三十万元两端均可取。")

theorem request_bounds (x : Request) :
    (mayRequest.expected x = .established ↔
      x.applies33 = .established ∧ x.needed = .established ∧ x.prescribed = .established ∧
      x.matchesCategory = .established ∧ (x.category = .audit → x.byCPA = .established)) ∧
    (mayRequest.expected x = .negated ↔
      x.applies33 = .negated ∨ x.needed = .negated ∨ x.prescribed = .negated ∨
      x.matchesCategory = .negated ∨ x.category = .audit ∧ x.byCPA = .negated) := by
  by_cases h : x.category = .audit <;>
    simp [mayRequest, LegalModel.withExpected, h,
      BankingSupervisionDuties.periodicReportSubmissionPower, BankingSupervisionOrg.inScope,
      FactStatus.all, FactStatus.and_eq_established_iff,
      FactStatus.and_eq_negated_iff]

theorem correction_bounds (x : Record) :
    (correction.expected x = .established ↔
      x.applies47 = .established ∧ x.failure = .established ∧
        (x.independent = .established ∨
          x.requested = .established ∧ mayRequest.expected x.request = .established)) ∧
    (correction.expected x = .negated ↔
      x.applies47 = .negated ∨ x.failure = .negated ∨
        x.independent = .negated ∧
          (x.requested = .negated ∨ mayRequest.expected x.request = .negated)) := by
  simp [correction, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff]

theorem fine_bounds (x : Record) (y : FollowUp) :
    (fineDue.expected x y = .established ↔
      correction.expected x = .established ∧ y.ordered = .established ∧
      (∃ t, y.offset = some t ∧ 0 < t) ∧ y.curedByEnd = .negated) ∧
    (fineDue.expected x y = .negated ↔
      correction.expected x = .negated ∨ y.ordered = .negated ∨
      (∃ t, y.offset = some t ∧ t ≤ 0) ∨ y.curedByEnd = .established) := by
  rcases y with ⟨o, _ | t, c⟩
  · simp [fineDue, LegalModel.withExpected, FactStatus.and_eq_established_iff,
      FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]
  · by_cases h : 0 < t
    · simp [fineDue, LegalModel.withExpected, h, Int.not_le.mpr h,
        FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
        FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]
    · simp [fineDue, LegalModel.withExpected, h, Int.not_lt.mp h,
        FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem amount_bounds (x : Record) (y : FollowUp) (a : Nat) :
    amountAllowed.expected x y a =
      if a < 10000000 ∨ 30000000 < a then .negated else fineDue.expected x y := by
  change (if 10000000 ≤ a ∧ a ≤ 30000000 then fineDue.expected x y else .negated) = _
  split <;> split <;> first | rfl | omega

/-- 仅当两项合并事实已有确定值时，对照原模型的责令与整个罚幅。
不把期限待核当作尚未逾期。 -/
theorem penalty_agrees (x : Record) (y : FollowUp) (failure overdue : Bool)
    (hf : correction.expected x = if failure then .established else .negated)
    (ho : if overdue then
      y.ordered = .established ∧ (∃ t, y.offset = some t ∧ 0 < t) ∧ y.curedByEnd = .negated
    else
      y.ordered = .negated ∨ (∃ t, y.offset = some t ∧ t ≤ 0) ∨ y.curedByEnd = .established) :
    BankingSupervisionLiability.art47ReportingFailurePenalty.expected failure overdue =
      (failure, if fineDue.expected x y = .established then some ⟨10000000, 30000000⟩ else none) := by
  cases failure
  · rw [(fine_bounds x y).2.mpr (.inl hf)]
    rfl
  · cases overdue
    · rw [(fine_bounds x y).2.mpr (.inr ho)]
      rfl
    · rw [(fine_bounds x y).1.mpr ⟨hf, ho⟩]
      rfl

/-- 只依赖具体要求时，审计报告出具资格的待核一直传递到罚款；
其他资料无需这一资格。另有独立依据时，未提出个别要求也不当然免罚。 -/
theorem audit_contrast (cpa : FactStatus) :
    let r : Request := ⟨.established, .established, .established, .audit, .established, cpa⟩
    let x : Record := ⟨r, .established, .established, .negated, .established⟩
    let y : FollowUp := ⟨.established, some 1, .negated⟩
    amountAllowed.expected x y 10000000 = cpa ∧
    amountAllowed.expected { x with request := { r with category := .management } } y 10000000 =
      .established ∧
    fineDue.expected { x with requested := .negated } y = .negated ∧
    fineDue.expected { x with requested := .negated, independent := .established } y =
      .established := by
  cases cpa <;> decide

theorem deadline_contrast (r : Request) :
    let x : Record := ⟨r, .established, .negated, .established, .established⟩
    let y : FollowUp := ⟨.established, some 1, .negated⟩
    correction.expected x = .established ∧
    fineDue.expected x { y with offset := some 0 } = .negated ∧
    fineDue.expected x { y with offset := none } = .undetermined ∧
    fineDue.expected x { y with ordered := .negated } = .negated ∧
    fineDue.expected x { y with curedByEnd := .established } = .negated ∧
    amountAllowed.expected x y 9999999 = .negated ∧
    amountAllowed.expected x y 10000000 = .established ∧
    amountAllowed.expected x y 30000000 = .established ∧
    amountAllowed.expected x y 30000001 = .negated := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.ReportingEnforcement
