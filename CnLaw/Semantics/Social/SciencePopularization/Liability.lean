import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国科学技术普及法》第58、59条的同一行为核对

2024-12-25 修订公布施行，主席令第四十三号、第60条。
https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202412/t20241226_192778.html

每行对应同一行为人的一次行为。两项责任各有证据，不保证证据指向同一行为。
仅核本法各分句的适用条件，不裁定实际处分、处罚竞合或赔偿范围。
-/
namespace CnLaw.Semantics.SciencePopularization.Liability
open CnLaw CnLaw.Organization

/-- 本专题所查的责任类别。处分仅指第58条的处分。 -/
@[legal_model, legal_non_action] inductive Route where
  | discipline
  | civil
  | publicOrder
  | criminal
  deriving DecidableEq, Repr

@[legal_model] def disciplinary : LegalModel (List Route) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_017", "2024-12-25"⟩ 58 "1"
    "公职人员在科普工作中滥用职权、玩忽职守、徇私舞弊的，依法给予处分。").literalModel
    "公职人员在科普工作中有列举情形之一，依法给予处分。"
    "公职人员是处分对象，条文未指定处分机关。" [.discipline]

@[legal_model] def disciplinaryMap : LegalModel.EnumerationMapping disciplinary :=
  disciplinary.mapSingleExplicit "公职人员在科普工作中滥用职权、玩忽职守、徇私舞弊的，依法给予处分" [.discipline]

@[norm_projection] def disciplinaryProjection : LegalModel.EnumerationProjection disciplinary :=
  disciplinaryMap.statement .penalty "公职人员"
    (decode := disciplinaryMap.decodeWrapped "公职人员在科普工作中滥用职权、玩忽职守、徇私舞弊的，" "")
    (prerequisites := ["在科普工作中滥用职权、玩忽职守、徇私舞弊"])

@[legal_model] def civil : LegalModel (List Route) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_017", "2024-12-25"⟩ 59 "1"
    "违反本法规定，造成人身损害或者财产损失的，依法承担民事责任").literalModel
    "违反本法并造成任一类损害，引向民事责任。"
    "须有因果关系，不计算赔偿额。" [.civil]

@[legal_model] def civilMap : LegalModel.EnumerationMapping civil :=
  civil.mapSingleExplicit "违反本法规定，造成人身损害或者财产损失的，依法承担民事责任" [.civil]

@[norm_projection] def civilProjection : LegalModel.EnumerationProjection civil :=
  civilMap.statement .penalty "违反本法规定，造成人身损害或者财产损失的行为人"
    (decode := civilMap.decodeWrapped "违反本法规定，造成人身损害或者财产损失的，" "")
    (prerequisites := ["违反本法规定", "造成人身损害或者财产损失"])

@[legal_model] def publicOrder : LegalModel (List Route) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_017", "2024-12-25"⟩ 59 "1"
    "构成违反治安管理行为的，依法给予治安管理处罚").literalModel
    "违反本法的行为构成违反治安管理行为时转致治安管理处罚。"
    "承接本款开头，不承接民事损害条件。" [.publicOrder]

@[legal_model] def publicOrderMap : LegalModel.EnumerationMapping publicOrder :=
  publicOrder.mapSingleExplicit "构成违反治安管理行为的，依法给予治安管理处罚" [.publicOrder]

@[norm_projection] def publicOrderProjection : LegalModel.EnumerationProjection publicOrder :=
  publicOrderMap.statement .penalty "构成违反治安管理行为的行为人"
    (decode := publicOrderMap.decodeWrapped "构成违反治安管理行为的，" "")
    (prerequisites := ["违反本法规定", "构成违反治安管理行为"])

@[legal_model] def criminal : LegalModel (List Route) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_017", "2024-12-25"⟩ 59 "1"
    "构成犯罪的，依法追究刑事责任。").literalModel
    "违反本法的行为构成犯罪时转致刑事责任。"
    "承接本款开头，不以先受治安处罚为条件。" [.criminal]

@[legal_model] def criminalMap : LegalModel.EnumerationMapping criminal :=
  criminal.mapSingleExplicit "构成犯罪的，依法追究刑事责任" [.criminal]

@[norm_projection] def criminalProjection : LegalModel.EnumerationProjection criminal :=
  criminalMap.statement .penalty "构成犯罪的行为人"
    (decode := criminalMap.decodeWrapped "构成犯罪的，" "")
    (prerequisites := ["违反本法规定", "构成犯罪"])

/-- 身份按行为时核定。两种损害均指该行为造成的后果。
违反本法和两项外部构成由有权判断者分别核定，缺证或冲突的相应事实留待核实。 -/
@[legal_model] structure Incident where
  official : FactStatus
  inScienceWork : FactStatus
  abuse : FactStatus
  neglect : FactStatus
  favoritism : FactStatus
  violatesThisLaw : FactStatus
  causedInjury : FactStatus
  causedLoss : FactStatus
  publicOrderOffense : FactStatus
  crime : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def review : LegalModel (Incident → Route → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_017", "2024-12-25"⟩ 59 "1"
       "违反本法规定，造成人身损害或者财产损失的，依法承担民事责任；构成违反治安管理行为的，依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。"
     supporting := [⟨disciplinary.reading.source, .relatedProvision, "第58条另核公职人员的处分条件。"⟩]
     methods := [.literal]
     conclusion := "第59条三项共用违反本法的条件，各查本项要件。第58条独立核查。"
     scopeNote := "只判定本条转致条件，不从一项推定另一项。"
     externalFacts := ["行为时身份和工作关联、失职行为、本法违反、损害因果、治安与犯罪构成。"] },
   fun i r => match r with
   | .discipline => (i.official.and i.inScienceWork).and
       (FactStatus.any [i.abuse, i.neglect, i.favoritism])
   | .civil => i.violatesThisLaw.and (i.causedInjury.or i.causedLoss)
   | .publicOrder => i.violatesThisLaw.and i.publicOrderOffense
   | .criminal => i.violatesThisLaw.and i.crime⟩

theorem discipline_status (i : Incident) :
    (review.expected i .discipline = .established ↔
      i.official = .established ∧ i.inScienceWork = .established ∧
      (i.abuse = .established ∨ i.neglect = .established ∨ i.favoritism = .established)) ∧
    (review.expected i .discipline = .negated ↔
      i.official = .negated ∨ i.inScienceWork = .negated ∨
      (i.abuse = .negated ∧ i.neglect = .negated ∧ i.favoritism = .negated)) := by
  simp [review, FactStatus.any, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_assoc, or_assoc]

theorem civil_status (i : Incident) :
    (review.expected i .civil = .established ↔ i.violatesThisLaw = .established ∧
      (i.causedInjury = .established ∨ i.causedLoss = .established)) ∧
    (review.expected i .civil = .negated ↔ i.violatesThisLaw = .negated ∨
      (i.causedInjury = .negated ∧ i.causedLoss = .negated)) := by
  simp [review, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem public_order_status (i : Incident) :
    (review.expected i .publicOrder = .established ↔
      i.violatesThisLaw = .established ∧ i.publicOrderOffense = .established) ∧
    (review.expected i .publicOrder = .negated ↔
      i.violatesThisLaw = .negated ∨ i.publicOrderOffense = .negated) := by
  simp [review, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem criminal_status (i : Incident) :
    (review.expected i .criminal = .established ↔
      i.violatesThisLaw = .established ∧ i.crime = .established) ∧
    (review.expected i .criminal = .negated ↔
      i.violatesThisLaw = .negated ∨ i.crime = .negated) := by
  simp [review, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 查询至少一项责任。只问给定记录内是否有同一行为满足全部所查条件。
空表没有见证，不能据此推论现实中没有违法行为。 -/
@[legal_model] def sameIncident : LegalModel (List Incident → Route → List Route → FactStatus) :=
  ⟨{ review.reading with
     conclusion := "所查条件须在同一次行为上共同满足，才有同一行为的见证。"
     scopeNote := "仅检索输入记录，不决定能否并处。" },
   fun rows first rest =>
     FactStatus.any (rows.map fun i => FactStatus.all ((first :: rest).map (review.expected i)))⟩

theorem common_witness (rows : List Incident) (first : Route) (rest : List Route) :
    sameIncident.expected rows first rest = .established ↔
      ∃ i ∈ rows, ∀ r ∈ first :: rest, review.expected i r = .established := by
  simp [sameIncident, FactStatus.any_eq_established_iff, FactStatus.all_eq_established_iff]

theorem excluded_in_each (rows : List Incident) (first : Route) (rest : List Route) :
    sameIncident.expected rows first rest = .negated ↔
      ∀ i ∈ rows, ∃ r ∈ first :: rest, review.expected i r = .negated := by
  simp [sameIncident, FactStatus.any_eq_negated_iff, FactStatus.all_eq_negated_iff]
  simp only [eq_comm]

/-- 存在未被排除的行为，但没有一行能把全部所查条件坐实。 -/
theorem pending_witness (rows : List Incident) (first : Route) (rest : List Route) :
    sameIncident.expected rows first rest = .undetermined ↔
      (∃ i ∈ rows, ∀ r ∈ first :: rest, review.expected i r ≠ .negated) ∧
      (∀ i ∈ rows, ∃ r ∈ first :: rest, review.expected i r ≠ .established) := by
  have tri (s : FactStatus) : s = .undetermined ↔ s ≠ .negated ∧ s ≠ .established := by
    cases s <;> decide
  rw [tri, Ne, Ne, excluded_in_each, common_witness]
  simp only [Classical.not_forall, not_exists, exists_prop, not_and, ne_eq]

/-- 即使每行都有损害或失职的部分证据，也须逐行核对两项各自的要件。 -/
theorem discipline_and_civil (rows : List Incident) :
    sameIncident.expected rows .discipline [.civil] = .established ↔
      ∃ i ∈ rows, i.official = .established ∧ i.inScienceWork = .established ∧
        (i.abuse = .established ∨ i.neglect = .established ∨ i.favoritism = .established) ∧
        i.violatesThisLaw = .established ∧
        (i.causedInjury = .established ∨ i.causedLoss = .established) := by
  rw [common_witness]
  simp [fun i => (discipline_status i).1, fun i => (civil_status i).1, and_assoc]

/-- 一次玩忽职守未造成两类损害，另一次行为造成财产损失但没有三类失职。
两项各能找到一行，合查却不能跨行拼接。仅将第一次的损失改为待核或成立，
合查随之改变，第二次的已证损失不能替代第一次的因果证据。 -/
example :
    let a : Incident := ⟨.established, .established, .undetermined, .established, .negated,
      .established, .negated, .negated, .undetermined, .negated⟩
    let b := { a with abuse := .negated, neglect := .negated, causedLoss := .established }
    sameIncident.expected [a, b] .discipline [] = .established ∧
    sameIncident.expected [a, b] .civil [] = .established ∧
    sameIncident.expected [a, b] .discipline [.civil] = .negated ∧
    sameIncident.expected [{ a with causedLoss := .undetermined }, b]
      .discipline [.civil] = .undetermined ∧
    sameIncident.expected [{ a with causedLoss := .established }, b]
      .discipline [.civil] = .established := by decide

/-- 非公职人员没有该项处分依据。治安构成待核不阻断已核实的犯罪转致。 -/
example :
    let i : Incident := ⟨.negated, .established, .undetermined, .undetermined, .undetermined,
      .established, .negated, .negated, .undetermined, .established⟩
    review.expected i .discipline = .negated ∧ review.expected i .civil = .negated ∧
    review.expected i .publicOrder = .undetermined ∧ review.expected i .criminal = .established ∧
    review.expected { i with violatesThisLaw := .undetermined } .criminal = .undetermined ∧
    review.expected { i with violatesThisLaw := .negated } .publicOrder = .negated := by decide

/-- 只要逐行能排除科普工作关联或同时排除两类致损，就没有共同见证。
身份、行为性质和违反本法等其余事实即使待核，也不改变该结论。 -/
theorem no_splicing (rows : List Incident)
    (h : ∀ i ∈ rows, i.inScienceWork = .negated ∨
      (i.causedInjury = .negated ∧ i.causedLoss = .negated)) :
    sameIncident.expected rows .discipline [.civil] = .negated := by
  apply (excluded_in_each _ _ _).2
  intro i hi
  rcases h i hi with outside | noHarm
  · exact ⟨.discipline, by simp, (discipline_status i).2.mpr (.inr (.inl outside))⟩
  · exact ⟨.civil, by simp, (civil_status i).2.mpr (.inr noHarm)⟩

end CnLaw.Semantics.SciencePopularization.Liability
