import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国军人保险法》基金支出与两类限期退回
2012-04-27 通过，2012-07-01 施行。https://www.nhsa.gov.cn/art/2012/4/27/art_104_6421.html
仅查同一案件中各条明示的后果。事实均针对本法的基金、待遇及对应行为。
-/

namespace CnLaw.Semantics.MilitaryInsurance.Recovery
open CnLaw CnLaw.Organization

/-- 第37条前段。对具体支出逐项核对。 -/
@[legal_model, legal_non_action] inductive Check where
  | earmarked | project | scope | standard
  deriving DecidableEq

/-- 第37条后段。前后三项分别记录，不假定互斥。 -/
@[legal_model, legal_action] inductive Ban where
  | embezzlement | appropriation | diversion | changeProject | expandScope | changeStandard
  deriving DecidableEq

/-- 第47条的“等”保留经认定的其他手段。 -/
@[legal_model, legal_action] inductive Means where
  | fraud | forgedProof | other
  deriving DecidableEq

/-- 按条文查询后果。两种限期退回分别保留命令机关，不预设合签手续。 -/
@[legal_model, legal_non_action] inductive Effect where
  | logisticsReturn | disciplineDirectSupervisor | disciplineOtherDirect
  | logisticsAndSocialAdministrationReturn | benefitDiscipline | criminalLiability
  deriving DecidableEq

@[legal_model] def requirements : LegalModel (List Check) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_021", "2012-04-27"⟩ 37 "1"
    "军人保险基金应当专款专用，按照规定的项目、范围和标准支出").literalModel
    "专款专用与项目、范围、标准须全部满足。" "具体规定另核。"
    [.earmarked, .project, .scope, .standard]

@[legal_model] def requirementTerms : LegalModel.EnumerationMapping requirements :=
  requirements.mapSingleExplicit "军人保险基金应当专款专用，按照规定的项目、范围和标准支出"
    [.earmarked, .project, .scope, .standard]

@[norm_projection] def requirementProjection : LegalModel.EnumerationProjection requirements :=
  requirementTerms.statement .duty "军人保险基金"
    (decode := requirementTerms.decodeExact "专款专用，按照规定的项目、范围和标准支出" "军人保险基金应当专款专用，按照规定的项目、范围和标准支出")

@[legal_model] def bans : LegalModel (List Ban) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_021", "2012-04-27"⟩ 37 "1"
    "任何单位和个人不得贪污、侵占、挪用，不得变更支出项目、扩大支出范围或者改变支出标准。").literalModel
    "任何单位和个人均受六项禁止约束。" "范围只列扩大，标准涵盖改变。"
    [.embezzlement, .appropriation, .diversion, .changeProject, .expandScope, .changeStandard]

@[legal_model] def banTerms : LegalModel.EnumerationMapping bans :=
  bans.mapSingleExplicit "任何单位和个人不得贪污、侵占、挪用，不得变更支出项目、扩大支出范围或者改变支出标准"
    [.embezzlement, .appropriation, .diversion, .changeProject, .expandScope, .changeStandard]

@[norm_projection] def banProjection : LegalModel.EnumerationProjection bans :=
  banTerms.statement .prohibition "任何单位和个人"
    (decode := banTerms.decodeExact "贪污、侵占、挪用军人保险基金，变更支出项目、扩大支出范围或者改变支出标准"
      "任何单位和个人不得贪污、侵占、挪用，不得变更支出项目、扩大支出范围或者改变支出标准")

@[legal_model] def fundEffects : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_021", "2012-04-27"⟩ 46 "1"
    "贪污、侵占、挪用军人保险基金的，由军队后勤（联勤）机关责令限期退回，对直接负责的主管人员和其他直接责任人员依法给予处分。").literalModel
    "军队后勤（联勤）机关责令限期退回，两类直接责任人员依法受处分。"
    "列出处分对象类别，不认定具体人员责任。"
    [.logisticsReturn, .disciplineDirectSupervisor, .disciplineOtherDirect]

@[legal_model] def fundTerms : LegalModel.EnumerationMapping fundEffects :=
  fundEffects.mapSingleExplicit "贪污、侵占、挪用军人保险基金的，由军队后勤（联勤）机关责令限期退回，对直接负责的主管人员和其他直接责任人员依法给予处分"
    [.logisticsReturn, .disciplineDirectSupervisor, .disciplineOtherDirect]

@[norm_projection] def fundProjection : LegalModel.EnumerationProjection fundEffects :=
  fundTerms.statement .penalty "贪污、侵占、挪用军人保险基金的单位或个人"
    (decode := fundTerms.decodeExact "责令限期退回；对直接负责的主管人员和其他直接责任人员依法给予处分"
      "贪污、侵占、挪用军人保险基金的，由军队后勤（联勤）机关责令限期退回，对直接负责的主管人员和其他直接责任人员依法给予处分")
    (prerequisites := ["贪污、侵占、挪用军人保险基金"])
    (proceduralTiming := some "限期")

@[legal_model] def benefitEffects : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_021", "2012-04-27"⟩ 47 "1"
    "以欺诈、伪造证明材料等手段骗取军人保险待遇的，由军队后勤（联勤）机关和社会保险行政部门责令限期退回，并依法给予处分。").literalModel
    "军队后勤（联勤）机关和社会保险行政部门责令限期退回，并依法给予处分。"
    "保留两机关，不套用第46条处分对象清单。"
    [.logisticsAndSocialAdministrationReturn, .benefitDiscipline]

@[legal_model] def benefitTerms : LegalModel.EnumerationMapping benefitEffects :=
  benefitEffects.mapSingleExplicit "以欺诈、伪造证明材料等手段骗取军人保险待遇的，由军队后勤（联勤）机关和社会保险行政部门责令限期退回，并依法给予处分"
    [.logisticsAndSocialAdministrationReturn, .benefitDiscipline]

@[norm_projection] def benefitProjection : LegalModel.EnumerationProjection benefitEffects :=
  benefitTerms.statement .penalty "以欺诈、伪造证明材料等手段骗取军人保险待遇的单位或个人"
    (decode := benefitTerms.decodeExact "责令限期退回；依法给予处分"
      "以欺诈、伪造证明材料等手段骗取军人保险待遇的，由军队后勤（联勤）机关和社会保险行政部门责令限期退回，并依法给予处分")
    (prerequisites := ["以欺诈、伪造证明材料等手段骗取军人保险待遇"])
    (proceduralTiming := some "限期")

@[legal_model] def criminalEffects : LegalModel (List Effect) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_021", "2012-04-27"⟩ 48 "1"
    "违反本法规定，构成犯罪的，依法追究刑事责任。").literalModel
    "违反本法且构成犯罪才触发本条。" "罪名及刑罚不在本条确定。" [.criminalLiability]

@[legal_model] def criminalTerms : LegalModel.EnumerationMapping criminalEffects :=
  criminalEffects.mapSingleExplicit "违反本法规定，构成犯罪的，依法追究刑事责任" [.criminalLiability]

@[norm_projection] def criminalProjection : LegalModel.EnumerationProjection criminalEffects :=
  criminalTerms.statement .penalty "违反本法规定构成犯罪的单位或个人"
    (decode := criminalTerms.decodeExact "依法追究刑事责任" "违反本法规定，构成犯罪的，依法追究刑事责任")
    (prerequisites := ["违反本法规定，构成犯罪"])

/-- 针对一笔支出，输入各项要求是否满足、各禁止行为是否发生。 -/
@[legal_model] def breach : LegalModel ((Check → FactStatus) → (Ban → FactStatus) → FactStatus) :=
  requirements.reading.source.literalModel
    "任何一项要求不满足或任一禁止行为发生即违反第37条。"
    "未核项目保留未定。" (fun c b =>
      (FactStatus.all (requirements.expected.map c)).not.or (FactStatus.any (bans.expected.map b)))
    (supporting := [⟨bans.reading.source, .relatedProvision, "同款禁止行为。"⟩])
    (externalFacts := ["对应支出的合规情况和各禁止行为认定。"])

@[legal_model] def taking : LegalModel (List Ban) :=
  fundEffects.reading.source.literalModel "仅贪污、侵占、挪用触发本条。"
    "不从项目、范围或标准异常推定。" [.embezzlement, .appropriation, .diversion]

@[legal_model] def takingTerms : LegalModel.EnumerationMapping taking where
  entries := [("贪污", [.embezzlement]), ("侵占", [.appropriation]), ("挪用", [.diversion])]

@[legal_model] def methodsUsed : LegalModel (List Means) :=
  benefitEffects.reading.source.literalModel "明列两种手段并保留开放项。"
    "其他手段是否属于本条由外部核实。" [.fraud, .forgedProof, .other]

@[legal_model] def methodTerms : LegalModel.EnumerationMapping methodsUsed where
  entries := [("欺诈", [.fraud]), ("伪造证明材料", [.forgedProof]), ("等手段", [.other])]

/-- 共享词汇仅表达行为类别，扩大范围的方向和具体对象由本法保留。 -/
@[legal_model] def banActions : LegalModel (Ban → List Shared.ActionVocabulary.Action) :=
  bans.reading.source.literalModel "贪污、侵占、挪用分别映射，后三项均涉及改变。"
    "不从抽象改变反推扩大范围。"
    (fun
      | .embezzlement => [.appropriate]
      | .appropriation => [.encroach]
      | .diversion => [.misappropriate]
      | .changeProject | .expandScope | .changeStandard => [.change])
    (supporting := [⟨taking.reading.source, .relatedProvision, "第46条前三类行为。"⟩])

@[legal_model] def meansActions : LegalModel (Means → List Shared.ActionVocabulary.Action) :=
  methodsUsed.reading.source.literalModel "按骗取待遇的手段分类，伪造证明材料另标伪造。"
    "其他手段只在已核属本条时纳入。"
    (fun
      | .forgedProof => [.forge, .fraudulentlyClaim]
      | .fraud | .other => [.fraudulentlyClaim])

/-- 按后果查询本条是否触发。否定只排除本条依据。 -/
@[legal_model] def underArticle (effects : List Effect) (trigger : FactStatus) (q : Effect) :
    FactStatus :=
  if q ∈ effects then trigger else .negated

@[legal_model] def fund : LegalModel ((Ban → FactStatus) → Effect → FactStatus) :=
  fundEffects.reading.source.literalModel "三种行为择一，退回命令和两类处分并列。"
    "不推算期限或数额。"
    (fun b => underArticle fundEffects.expected (FactStatus.any (taking.expected.map b)))
    (externalFacts := ["每种行为对军人保险基金是否成立。"])

@[legal_model] def benefits :
    LegalModel (FactStatus → (Means → FactStatus) → Effect → FactStatus) :=
  benefitEffects.reading.source.literalModel "取得待遇且至少一种手段与该取得有骗取关系。"
    "按每种手段单独核实，不把无关材料与另一次给付拼接。"
    (fun received linked => underArticle benefitEffects.expected
      (received.and (FactStatus.any (methodsUsed.expected.map linked))))
    (externalFacts := ["是否实际取得军人保险待遇。", "各手段是否用于骗取该笔待遇及其因果联系。"])

@[legal_model] def criminal : LegalModel (FactStatus → FactStatus → Effect → FactStatus) :=
  criminalEffects.reading.source.literalModel "同一行为违反本法且构成犯罪。"
    "适用于本法各条，须按行为分别调用。"
    (fun violation crime => underArticle criminalEffects.expected (violation.and crime))
    (externalFacts := ["本法违反事实及该行为是否构成犯罪。"])

theorem breach_iff (c b) :
    breach.expected c b = .established ↔
      (∃ i, c i = .negated) ∨ ∃ j, b j = .established := by
  simp only [breach, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.all_eq_negated_iff, FactStatus.any_eq_established_iff, List.mem_map]
  have hc (i : Check) : i ∈ requirements.expected := by cases i <;> decide
  have hb (j : Ban) : j ∈ bans.expected := by cases j <;> decide
  simp [hc, hb]

theorem clear_iff (c b) :
    breach.expected c b = .negated ↔
      (∀ i, c i = .established) ∧ ∀ j, b j = .negated := by
  simp only [breach, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.all_eq_established_iff, FactStatus.any_eq_negated_iff, List.forall_mem_map]
  have hc (i : Check) : i ∈ requirements.expected := by cases i <;> decide
  have hb (j : Ban) : j ∈ bans.expected := by cases j <;> decide
  simp [hc, hb]

/-- 对全部后果锁定命令机关与两类直接责任人员。 -/
theorem fund_scope (b : Ban → FactStatus) (q : Effect) :
    fund.expected b q =
      if q = .logisticsReturn ∨ q = .disciplineDirectSupervisor ∨ q = .disciplineOtherDirect
      then (b .embezzlement).or ((b .appropriation).or (b .diversion)) else .negated := by
  cases q <;> simp [fund, underArticle, fundEffects, taking, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.any, FactStatus.or_negated]

theorem return_implies_breach (c b) (h : fund.expected b .logisticsReturn = .established) :
    breach.expected c b = .established := by
  rw [fund_scope, ite_eq_left (Or.inl rfl), FactStatus.or_eq_established_iff,
    FactStatus.or_eq_established_iff] at h
  apply (breach_iff c b).mpr
  right
  rcases h with h | h | h
  · exact ⟨.embezzlement, h⟩
  · exact ⟨.appropriation, h⟩
  · exact ⟨.diversion, h⟩

theorem expansion_alone (c) :
    let b : Ban → FactStatus := fun i => if i = .expandScope then .established else .negated
    breach.expected c b = .established ∧ fund.expected b .logisticsReturn = .negated := by
  exact ⟨(breach_iff _ _).mpr (.inr ⟨.expandScope, rfl⟩), rfl⟩

theorem benefit_scope (r : FactStatus) (m : Means → FactStatus) (q : Effect) :
    benefits.expected r m q =
      if q = .logisticsAndSocialAdministrationReturn ∨ q = .benefitDiscipline
      then r.and ((m .fraud).or ((m .forgedProof).or (m .other))) else .negated := by
  cases q <;> simp [benefits, underArticle, benefitEffects, methodsUsed,
    LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.any, FactStatus.or_negated]

theorem benefit_return_iff (r m) :
    benefits.expected r m .logisticsAndSocialAdministrationReturn = .established ↔
      r = .established ∧ ∃ i, m i = .established := by
  rw [benefit_scope, ite_eq_left (Or.inl rfl), FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_established_iff]
  apply and_congr_right
  intro _
  constructor
  · rintro (h | h | h)
    · exact ⟨.fraud, h⟩
    · exact ⟨.forgedProof, h⟩
    · exact ⟨.other, h⟩
  · rintro ⟨i, h⟩
    cases i <;> simp [h]

theorem no_receipt (m q) : benefits.expected .negated m q = .negated := by
  rw [benefit_scope, FactStatus.negated_and, ite_self]

theorem concurrent_returns (b m) (hb : b Ban.diversion = FactStatus.established)
    (hm : m Means.forgedProof = FactStatus.established) :
    fund.expected b .logisticsReturn = .established ∧
    benefits.expected .established m .logisticsAndSocialAdministrationReturn = .established := by
  constructor
  · rw [fund_scope, ite_eq_left (Or.inl rfl), hb, FactStatus.or_established, FactStatus.or_established]
  · exact (benefit_return_iff _ _).mpr ⟨rfl, .forgedProof, hm⟩

theorem criminal_scope (v k : FactStatus) (q : Effect) :
    criminal.expected v k q = if q = .criminalLiability then v.and k else .negated := by
  cases q <;> rfl

theorem criminal_iff (v k) :
    criminal.expected v k .criminalLiability = .established ↔
      v = .established ∧ k = .established := by
  rw [criminal_scope, ite_eq_left rfl, FactStatus.and_eq_established_iff]

theorem unresolved_crime (c b) (h : fund.expected b .logisticsReturn = .established) :
    criminal.expected (breach.expected c b) .undetermined .criminalLiability = .undetermined := by
  rw [return_implies_breach c b h]
  rfl

/-- 退回事由未定时，不因其他项目违规而补足第46条。 -/
theorem pending_diversion (b : Ban → FactStatus)
    (he : b .embezzlement = .negated) (ha : b .appropriation = .negated)
    (hd : b .diversion = .undetermined) :
    fund.expected b .logisticsReturn = .undetermined := by
  rw [fund_scope, ite_eq_left (Or.inl rfl), he, ha, hd]
  rfl

example : breach.expected (fun i => if i = .standard then .undetermined else .established)
    (fun _ => .negated) = .undetermined := by decide

example : benefits.expected .undetermined (fun _ => .established)
    .logisticsAndSocialAdministrationReturn = .undetermined := by decide

example : benefits.expected .established
    (fun i => if i = .other then .undetermined else .negated)
    .logisticsAndSocialAdministrationReturn = .undetermined := by decide

example : benefits.expected .established
    (fun i => if i = .other then .established else .negated)
    .benefitDiscipline = .established := by decide

example : fund.expected (fun i => if i = .appropriation then .undetermined else .negated)
    .logisticsReturn = .undetermined := by decide

end CnLaw.Semantics.MilitaryInsurance.Recovery
