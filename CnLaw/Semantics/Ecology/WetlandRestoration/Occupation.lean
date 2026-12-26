import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 建设项目选址与擅占国家重要湿地
《中华人民共和国湿地保护法》第19、52条，2021-12-24通过，2022-06-01施行。
https://www.forestry.gov.cn/c/www/gkbmgz/300024.jhtml
-/

namespace CnLaw.Semantics.Ecology.WetlandRestoration.Occupation
open CnLaw CnLaw.Organization
open FactStatus

@[legal_model, legal_non_action] inductive Requirement where
  | strictControl | nationalBan | avoid | minimize | mitigate
  | centralOpinion | localOpinion | stop | removeNew | restoreOrRemedy | areaFine | court
  deriving DecidableEq, Repr

@[legal_model] def control : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_020", "2021-12-24"⟩ (.ordinary 19) "1"
    "国家严格控制占用湿地。").literalModel
    "严格控制占用是国家层面的要求。" "不单独推出个案禁令。"
    [.strictControl]

@[legal_model] def controlMap : LegalModel.EnumerationMapping control :=
  control.mapSingleExplicit "国家严格控制占用湿地。" [.strictControl]

@[norm_projection] def controlProjection : LegalModel.EnumerationProjection control :=
  controlMap.statement .purpose "国家"
    (decode := controlMap.decodeWrapped "国家" "。")

@[legal_model] def restriction : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_020", "2021-12-24"⟩ (.ordinary 19) "2"
    "禁止占用国家重要湿地，国家重大项目、防灾减灾项目、重要水利及保护设施项目、湿地保护项目等除外。").literalModel
    "国家重要湿地占用禁令受列举和其他依法核定的例外限制。" "只判断本款禁令，不确认批准。"
    [.nationalBan]

@[legal_model] def restrictionMap : LegalModel.EnumerationMapping restriction :=
  restriction.mapSingleExplicit "禁止占用国家重要湿地，国家重大项目、防灾减灾项目、重要水利及保护设施项目、湿地保护项目等除外。" [.nationalBan]

@[norm_projection] def restrictionProjection : LegalModel.EnumerationProjection restriction :=
  restrictionMap.statement .prohibition "任何单位或个人"
    (decode := restrictionMap.decodeWrapped "" "，国家重大项目、防灾减灾项目、重要水利及保护设施项目、湿地保护项目等除外。")
    (exceptions := ["国家重大项目", "防灾减灾项目", "重要水利及保护设施项目", "湿地保护项目等"])

@[legal_model] def siting : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_020", "2021-12-24"⟩ (.ordinary 19) "3"
    "建设项目选址、选线应当避让湿地，无法避让的应当尽量减少占用，并采取必要措施减轻对湿地生态功能的不利影响。").literalModel
    "能避让应避让，无法避让时减占和减损须兼备。" "查同一选址或选线方案。"
    [.avoid, .minimize, .mitigate]

@[legal_model] def sitingMap : LegalModel.EnumerationMapping siting :=
  siting.mapSingleExplicit "建设项目选址、选线应当避让湿地，无法避让的应当尽量减少占用，并采取必要措施减轻对湿地生态功能的不利影响。" [.avoid, .minimize, .mitigate]

@[norm_projection] def sitingProjection : LegalModel.EnumerationProjection siting :=
  sitingMap.statement .duty "建设项目选址、选线"
    (decode := sitingMap.decodeWrapped "建设项目选址、选线" "。")

@[legal_model] def review : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_020", "2021-12-24"⟩ (.ordinary 19) "4"
    "建设项目规划选址、选线审批或者核准时，涉及国家重要湿地的，应当征求国务院林业草原主管部门的意见；涉及省级重要湿地或者一般湿地的，应当按照管理权限，征求县级以上地方人民政府授权的部门的意见。").literalModel
    "按涉及范围分别征求中央和地方意见。" "审批或核准阶段，可同时涉及多处湿地。"
    [.centralOpinion, .localOpinion]

@[legal_model] def reviewMap : LegalModel.EnumerationMapping review :=
  review.mapSingleExplicit "建设项目规划选址、选线审批或者核准时，涉及国家重要湿地的，应当征求国务院林业草原主管部门的意见；涉及省级重要湿地或者一般湿地的，应当按照管理权限，征求县级以上地方人民政府授权的部门的意见。" [.centralOpinion, .localOpinion]

@[norm_projection] def reviewProjection : LegalModel.EnumerationProjection review :=
  reviewMap.statement .procedure "建设项目规划选址、选线审批或者核准机关"
    (decode := reviewMap.decodeWrapped "建设项目规划选址、选线审批或者核准时，" "。")
    (prerequisites := ["建设项目规划选址、选线审批或者核准时涉及湿地"])

/-- 第52条只有一款。两条抽取记录共享原文，各按自身关系核验。 -/
@[legal_source] def article52Source : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_07_020", "2021-12-24"⟩ (.ordinary 52) "1"
    "违反本法规定，建设项目擅自占用国家重要湿地的，由县级以上人民政府林业草原等有关主管部门按照职责分工责令停止违法行为，限期拆除在非法占用的湿地上新建的建筑物、构筑物和其他设施，修复湿地或者采取其他补救措施，按照违法占用湿地的面积，处每平方米一千元以上一万元以下罚款；违法行为人不停止建设或者逾期不拆除的，由作出行政处罚决定的部门依法申请人民法院强制执行。"

@[legal_model] def sanction : LegalModel (List Requirement) :=
  article52Source.literalModel
    "责停、限拆、修复或其他补救与按面积处罚并行。" "建设项目违法擅占须独立认定，面积仅计违法占用部分。"
    [.stop, .removeNew, .restoreOrRemedy, .areaFine]

@[legal_model] def sanctionMap : LegalModel.EnumerationMapping sanction :=
  sanction.mapSingleExplicit "违反本法规定，建设项目擅自占用国家重要湿地的，由县级以上人民政府林业草原等有关主管部门按照职责分工责令停止违法行为，限期拆除在非法占用的湿地上新建的建筑物、构筑物和其他设施，修复湿地或者采取其他补救措施，按照违法占用湿地的面积，处每平方米一千元以上一万元以下罚款；" [.stop, .removeNew, .restoreOrRemedy, .areaFine]

@[norm_projection] def sanctionProjection : LegalModel.EnumerationProjection sanction :=
  sanctionMap.statement .penalty "县级以上人民政府林业草原等有关主管部门"
    (decode := sanctionMap.decodeWrapped "违反本法规定，建设项目擅自占用国家重要湿地的，由县级以上人民政府林业草原等有关主管部门" "；")
    (paragraphRelations := [.penalty, .procedure])
    (prerequisites := ["违反本法规定，建设项目擅自占用国家重要湿地"])
    (quantityConstraint := some "每平方米一千元以上一万元以下罚款")

@[legal_model] def execution : LegalModel (List Requirement) :=
  article52Source.literalModel
    "不停止建设或逾期不拆除任一成立即具备本条申请事由。" "仅查同一处罚决定下的本条事由，其他法定程序与法院裁判另核。"
    [.court]

@[legal_model] def executionMap : LegalModel.EnumerationMapping execution :=
  execution.mapSingleExplicit "违法行为人不停止建设或者逾期不拆除的，由作出行政处罚决定的部门依法申请人民法院强制执行。" [.court]

@[norm_projection] def executionProjection : LegalModel.EnumerationProjection execution :=
  executionMap.statement .procedure "作出行政处罚决定的部门"
    (decode := executionMap.decodeWrapped "违法行为人不停止建设或者逾期不拆除的，由作出行政处罚决定的部门" "。")
    (paragraphRelations := [.penalty, .procedure])
    (prerequisites := ["违法行为人不停止建设或者逾期不拆除"])

example : restrictionProjection.decode "禁止占用国家重要湿地" = some [.nationalBan] ∧
    restrictionProjection.decode "禁止占用湿地" = none ∧
    executionProjection.decode "依法申请人民法院强制执行" = some [.court] ∧
    executionProjection.decode "依法自行强制执行" = none := by decide +kernel

/-- 第19条第2款，依次核定国家重要属性、四项明列项目和“等”的其他例外。 -/
@[legal_model] def prohibited :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus) :=
  restriction.withExpected fun national major disaster water protection other =>
    national.and (FactStatus.any [major, disaster, water, protection, other]).not

theorem prohibition_iff (n m d w p o : FactStatus) :
    prohibited.expected n m d w p o = .established ↔
      n = .established ∧ m = .negated ∧ d = .negated ∧ w = .negated ∧
      p = .negated ∧ o = .negated := by
  simp [prohibited, LegalModel.withExpected, and_eq_established_iff,
    not_eq_established_iff, FactStatus.any, or_eq_negated_iff]

theorem prohibition_excluded (n m d w p o : FactStatus) :
    prohibited.expected n m d w p o = .negated ↔
      n = .negated ∨ m = .established ∨ d = .established ∨ w = .established ∨
      p = .established ∨ o = .established := by
  simp [prohibited, LegalModel.withExpected, and_eq_negated_iff,
    not_eq_negated_iff, FactStatus.any, or_eq_established_iff]

theorem open_exception (n m w p o : FactStatus) :
    prohibited.expected n m .established w p o = .negated ∧
    prohibited.expected .established .negated .negated .negated .negated .undetermined =
      .undetermined := by
  cases n <;> cases m <;> exact ⟨rfl, rfl⟩

/-- 第19条第3款，实际避让即满足。发生占用时仅在无法避让且两项措施均具备时满足。 -/
@[legal_model] def sitingMet :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  siting.withExpected fun avoided impossible minimized mitigated =>
    avoided.or (impossible.and (minimized.and mitigated))

theorem siting_iff (a i m r : FactStatus) :
    sitingMet.expected a i m r = .established ↔
      a = .established ∨ i = .established ∧ m = .established ∧ r = .established := by
  simp [sitingMet, LegalModel.withExpected, or_eq_established_iff, and_eq_established_iff]

theorem siting_failure (a i m r : FactStatus) :
    sitingMet.expected a i m r = .negated ↔
      a = .negated ∧ (i = .negated ∨ m = .negated ∨ r = .negated) := by
  simp [sitingMet, LegalModel.withExpected, or_eq_negated_iff, and_eq_negated_iff]

theorem unavoidable_limits (r : FactStatus) :
    sitingMet.expected .negated .established .established r = r ∧
    sitingMet.expected .negated .negated .established r = .negated := by
  cases r <;> exact ⟨rfl, rfl⟩

/-- 第19条第4款，分别核对涉及的等级与有权部门征求记录。 -/
@[legal_model] def consultationMet :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  review.withExpected fun national provincial general central localOpinion =>
    (national.not.or central).and ((provincial.or general).not.or localOpinion)

theorem consultation_iff (n p g c l : FactStatus) :
    consultationMet.expected n p g c l = .established ↔
      (n = .negated ∨ c = .established) ∧
      ((p = .negated ∧ g = .negated) ∨ l = .established) := by
  simp [consultationMet, LegalModel.withExpected, and_eq_established_iff,
    or_eq_established_iff, not_eq_established_iff, or_eq_negated_iff]

theorem consultation_failure (n p g c l : FactStatus) :
    consultationMet.expected n p g c l = .negated ↔
      (n = .established ∧ c = .negated) ∨
      ((p = .established ∨ g = .established) ∧ l = .negated) := by
  simp [consultationMet, LegalModel.withExpected, and_eq_negated_iff,
    or_eq_negated_iff, not_eq_negated_iff, or_eq_established_iff]

theorem mixed_project (g l : FactStatus) :
    consultationMet.expected .established .established g .established l = l := by
  cases l <;> rfl

/-- 第52条前段，建设项目已占用的对象。违法擅占由有权主体另核。 -/
@[legal_model] def liable : LegalModel (FactStatus → FactStatus → FactStatus) :=
  sanction.withExpected fun national unlawfulUnauthorized => national.and unlawfulUnauthorized

theorem liability_iff (n u : FactStatus) :
    (liable.expected n u = .established ↔ n = .established ∧ u = .established) ∧
    (liable.expected n u = .negated ↔ n = .negated ∨ u = .negated) :=
  ⟨and_eq_established_iff n u, and_eq_negated_iff n u⟩

/-- 第19条例外不免除分级征求，也不能单独判断第52条擅占。 -/
theorem disaster_project (m w p o u : FactStatus) :
    prohibited.expected .established m .established w p o = .negated ∧
    consultationMet.expected .established .negated .negated .negated .established = .negated ∧
    liable.expected .established u = u :=
  ⟨(open_exception .established m w p o).1, rfl, established_and u⟩

/-- 已触发第52条时核对非金钱处置。限拆只及非法占地上新建设施。 -/
@[legal_model] def ordersMet :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  sanction.withExpected fun stopOrdered hasNew removalOrdered restore other =>
    (stopOrdered.and (hasNew.not.or removalOrdered)).and (restore.or other)

theorem orders_iff (s h d r o : FactStatus) :
    ordersMet.expected s h d r o = .established ↔
      (s = .established ∧ (h = .negated ∨ d = .established)) ∧
      (r = .established ∨ o = .established) := by
  simp [ordersMet, LegalModel.withExpected, and_eq_established_iff,
    or_eq_established_iff, not_eq_established_iff]

theorem orders_failure (s h d r o : FactStatus) :
    ordersMet.expected s h d r o = .negated ↔
      (s = .negated ∨ (h = .established ∧ d = .negated)) ∨
      (r = .negated ∧ o = .negated) := by
  simp [ordersMet, LegalModel.withExpected, and_eq_negated_iff,
    or_eq_negated_iff, not_eq_negated_iff]

/-- 违法面积为 numerator / (denMinusOne + 1) 平方米。零面积仅作算术检查。 -/
@[legal_model] structure Area where
  numerator : Nat
  denMinusOne : Nat
  deriving DecidableEq, Repr

/-- 第52条，金额以分计。交叉相乘保留分数面积，未知面积不输出零罚款。 -/
@[legal_model] def inBand : LegalModel (Option Area → Nat → FactStatus) :=
  sanction.withExpected fun area fen =>
    match area with
    | none => .undetermined
    | some a =>
      FactStatus.ofBool (decide (100000 * a.numerator ≤ fen * (a.denMinusOne + 1) ∧
        fen * (a.denMinusOne + 1) ≤ 1000000 * a.numerator))

@[legal_model] def applicableFine :
    LegalModel (FactStatus → FactStatus → Option Area → Nat → FactStatus) :=
  sanction.withExpected fun n u area fen =>
    (liable.expected n u).and (inBand.expected area fen)

theorem fine_iff (n u : FactStatus) (a : Area) (fen : Nat) :
    applicableFine.expected n u (some a) fen = .established ↔
      (n = .established ∧ u = .established) ∧
      100000 * a.numerator ≤ fen * (a.denMinusOne + 1) ∧
      fen * (a.denMinusOne + 1) ≤ 1000000 * a.numerator := by
  simp [applicableFine, liable, inBand, LegalModel.withExpected,
    and_eq_established_iff, ofBool_eq_established_iff]

theorem fine_excluded (n u : FactStatus) (a : Area) (fen : Nat) :
    applicableFine.expected n u (some a) fen = .negated ↔
      (n = .negated ∨ u = .negated) ∨
      fen * (a.denMinusOne + 1) < 100000 * a.numerator ∨
      1000000 * a.numerator < fen * (a.denMinusOne + 1) := by
  simp only [applicableFine, liable, inBand, LegalModel.withExpected,
    and_eq_negated_iff, ofBool_eq_negated_iff, decide_eq_false_iff_not]
  apply or_congr Iff.rfl
  omega

/-- 面积缺测时幅度待核。责任已排除则合并结果为否，其余情形待核。 -/
theorem missing_area_status (n u : FactStatus) (fen : Nat) :
    inBand.expected none fen = .undetermined ∧
    applicableFine.expected n u none fen = (n.and u).and .undetermined :=
  ⟨rfl, rfl⟩

theorem missing_area (n u : FactStatus) (fen : Nat) :
    applicableFine.expected n u none fen = .negated ↔
      n = .negated ∨ u = .negated := by
  simp [(missing_area_status n u fen).2, and_eq_negated_iff]

example : applicableFine.expected .established .established none 100000 = .undetermined ∧
    applicableFine.expected .established .established (some ⟨1, 0⟩) 100000 = .established ∧
    applicableFine.expected .established .established (some ⟨2, 0⟩) 100000 = .negated := by
  decide

/-- 任意正整数平方米，闭区间两端和各越界一分。 -/
theorem endpoints (k : Nat) (positive : 0 < k) :
    inBand.expected (some ⟨k, 0⟩) (100000 * k) = .established ∧
    inBand.expected (some ⟨k, 0⟩) (1000000 * k) = .established ∧
    inBand.expected (some ⟨k, 0⟩) (100000 * k - 1) = .negated ∧
    inBand.expected (some ⟨k, 0⟩) (1000000 * k + 1) = .negated := by
  simp [inBand, LegalModel.withExpected, ofBool_eq_established_iff, ofBool_eq_negated_iff]
  omega

example : inBand.expected (some ⟨1, 2⟩) 33333 = .negated ∧
    inBand.expected (some ⟨1, 2⟩) 33334 = .established ∧
    inBand.expected (some ⟨1, 2⟩) 333333 = .established ∧
    inBand.expected (some ⟨1, 2⟩) 333334 = .negated := by decide

/-- 第52条后段，同一处罚决定下，不停止建设和逾期不拆除分别核定。 -/
@[legal_model] def applyToCourt : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  execution.withExpected fun decision continuing overdue =>
    decision.and (continuing.or overdue)

theorem application_iff (d c o : FactStatus) :
    (applyToCourt.expected d c o = .established ↔
      d = .established ∧ (c = .established ∨ o = .established)) ∧
    (applyToCourt.expected d c o = .negated ↔
      d = .negated ∨ c = .negated ∧ o = .negated) := by
  simp [applyToCourt, LegalModel.withExpected, and_eq_established_iff,
    or_eq_established_iff, and_eq_negated_iff, or_eq_negated_iff]

theorem stopped_construction (overdue : FactStatus) :
    applyToCourt.expected .established .negated overdue = overdue ∧
    applyToCourt.expected .established .established overdue = .established := by
  cases overdue <;> exact ⟨rfl, rfl⟩

example : applyToCourt.expected .undetermined .established .negated = .undetermined ∧
    applyToCourt.expected .established .negated .undetermined = .undetermined ∧
    applyToCourt.expected .established .negated .negated = .negated := by decide

/-- 零面积时算式仅容零，不据此推定存在擅占。 -/
theorem zero_area (d fen : Nat) :
    inBand.expected (some ⟨0, d⟩) fen = .established ↔ fen = 0 := by
  simp [inBand, LegalModel.withExpected, ofBool_eq_established_iff, Nat.mul_eq_zero]

/-- 极小正面积的上界不足一分时，整分候选全部越界。不补设舍入方法。 -/
theorem below_one_fen (a d fen : Nat) (ha : 0 < a) (tiny : 1000000 * a < d + 1) :
    inBand.expected (some ⟨a, d⟩) fen = .negated := by
  simp only [inBand, LegalModel.withExpected, ofBool_eq_negated_iff, decide_eq_false_iff_not]
  intro h
  cases fen with
  | zero =>
    simp at h
    omega
  | succ k =>
    have upper := h.2
    rw [Nat.succ_mul] at upper
    omega

example : applicableFine.expected .established .undetermined (some ⟨1, 0⟩) 100000 =
    .undetermined ∧ applicableFine.expected .established .established none 0 =
    .undetermined := by decide

example : ordersMet.expected .established .established .negated .negated .established =
    .negated ∧ ordersMet.expected .established .negated .negated .negated .established =
    .established := by decide

end CnLaw.Semantics.Ecology.WetlandRestoration.Occupation
