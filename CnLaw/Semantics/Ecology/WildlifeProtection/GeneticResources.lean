import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国野生动物保护法》第38、57条　国际科研合作和境外提供
2022-12-30 修订，2023-05-01 施行。2026-11-06 修改未涉及这两条。
https://www.mee.gov.cn/ywgz/fgbz/fl/202302/t20230220_1016885.shtml
每次核同一资源、同一提供行为和相关合作。冲突证据保留待核。
-/

namespace CnLaw.Semantics.WildlifeProtection.GeneticResources
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Recipient where
  | institution | person
  deriving DecidableEq

@[legal_model] def recipients : LegalModel (List Recipient) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_008", "2022-12-30"⟩ (.ordinary 38) "1"
    "禁止向境外机构或者人员提供我国特有的野生动物遗传资源。").literalModel
    "境外机构和境外人员任一类即可。" "对象限我国特有的野生动物遗传资源。"
    [.institution, .person]

@[legal_model] def recipientTerms : LegalModel.EnumerationMapping recipients :=
  recipients.mapSingleExplicit "禁止向境外机构或者人员提供我国特有的野生动物遗传资源。"
    [.institution, .person]

/-- 同款两句按原文分别选行。删去人员、删去方案或改为可并处均超出精确词表，须拒绝解码。 -/
@[norm_projection] def provisionProjection : LegalModel.EnumerationProjection recipients :=
  recipientTerms.statement .prohibition "任何单位或个人"
    (decode := recipientTerms.decodeWrapped "禁止" "。")
    (variants := [(fun _ => "向境外机构提供我国特有的野生动物遗传资源", none)])

@[legal_model, legal_non_action] inductive Requirement where
  | approval | participation | benefitPlan | compliance
  deriving DecidableEq

@[legal_model] def requirements : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_008", "2022-12-30"⟩ (.ordinary 38) "1"
    "开展国际科学研究合作的，应当依法取得批准，有我国科研机构、高等学校、企业及其研究人员实质性参与研究，按照规定提出国家共享惠益的方案，并遵守我国法律、行政法规的规定。").literalModel
    "开展合作须同时满足四项要求。" "实质性参与的主体组合由外部核定。"
    [.approval, .participation, .benefitPlan, .compliance]

@[legal_model] def requirementTerms : LegalModel.EnumerationMapping requirements :=
  requirements.mapAtoms
    [("开展国际科学研究合作的，应当依法取得批准", .approval),
     ("有我国科研机构、高等学校、企业及其研究人员实质性参与研究", .participation),
     ("按照规定提出国家共享惠益的方案", .benefitPlan),
     ("并遵守我国法律、行政法规的规定", .compliance)]

@[norm_projection] def cooperationProjection : LegalModel.EnumerationProjection requirements :=
  requirementTerms.statement .duty "开展国际科学研究合作的单位"
    (decode := requirementTerms.decodeParts "，" ["开展国际科学研究合作的，应当", "", "", ""])
    (prerequisites := ["开展国际科学研究合作"])
    (variants := [(fun _ => "依法取得批准，有我国科研机构、高等学校、企业及其研究人员实质性参与研究，并遵守我国法律、行政法规的规定", none)])

@[legal_model] def researchBreach :
    LegalModel (FactStatus → (Requirement → FactStatus) → FactStatus) :=
  requirements.reading.source.literalModel
    "合作已开展且有一项明确未满足即违反第二句。" "仅判断本句义务违反。"
    (fun active met => active.and (FactStatus.all (requirements.expected.map met)).not)
    (externalFacts := ["是否开展国际科学研究合作及各项履行证据。"])

@[legal_model] def provisionBreach :
    LegalModel (FactStatus → (Recipient → FactStatus) → FactStatus) :=
  recipients.reading.source.literalModel
    "特有资源已向任一类境外对象提供即触发禁令。" "合作批准不构成提供例外。"
    (fun unique supplied => unique.and (FactStatus.any (recipients.expected.map supplied)))
    (externalFacts := ["我国特有野生动物遗传资源属性，分别向境外机构、人员实际提供的事实。"])

@[legal_model, legal_non_action] inductive Consequence where
  | confiscation | valueFine | proceedsFine | criminal
  deriving DecidableEq

@[legal_model] def consequences : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_008", "2022-12-30"⟩ (.ordinary 57) "1"
    "违反本法第三十八条规定，向境外机构或者人员提供我国特有的野生动物遗传资源的，由县级以上人民政府野生动物保护主管部门没收野生动物及其制品和违法所得，并处野生动物及其制品价值或者违法所得一倍以上五倍以下罚款；构成犯罪的，依法追究刑事责任。").literalModel
    "主管部门没收野生动物及其制品和违法所得，并处两种基数择一计算的罚款。构成犯罪另追刑责。"
    "两种罚款路径不累加。刑事尾句在抽取的行为字段中缺失。"
    [.confiscation, .valueFine, .proceedsFine, .criminal]

@[legal_model] def consequenceTerms : LegalModel.EnumerationMapping consequences :=
  consequences.mapSingleExplicit
    "违反本法第三十八条规定，向境外机构或者人员提供我国特有的野生动物遗传资源的，由县级以上人民政府野生动物保护主管部门没收野生动物及其制品和违法所得，并处野生动物及其制品价值或者违法所得一倍以上五倍以下罚款；构成犯罪的，依法追究刑事责任。"
    [.confiscation, .valueFine, .proceedsFine, .criminal]

@[norm_projection] def penaltyProjection : LegalModel.EnumerationProjection consequences :=
  consequenceTerms.statement .penalty "县级以上人民政府野生动物保护主管部门"
    (decode := consequenceTerms.decodeExact
      "没收野生动物及其制品和违法所得，并处罚款"
      "违反本法第三十八条规定，向境外机构或者人员提供我国特有的野生动物遗传资源的，由县级以上人民政府野生动物保护主管部门没收野生动物及其制品和违法所得，并处野生动物及其制品价值或者违法所得一倍以上五倍以下罚款；构成犯罪的，依法追究刑事责任。")
    (prerequisites := ["违反本法第三十八条规定，向境外机构或者人员提供我国特有的野生动物遗传资源"])
    (variants := [(fun _ => "没收野生动物及其制品和违法所得，可以并处罚款", none)])
    (quantityConstraint := some "野生动物及其制品价值或者违法所得一倍以上五倍以下罚款")

/-- 金额以分为单位。未知基数与核定为零分分别表示。 -/
@[legal_model] def withinBand : LegalModel (Option Nat → Nat → FactStatus) :=
  consequences.reading.source.literalModel
    "按给定基数的一至五倍闭区间核对拟罚金额。" "不推定基数，不决定具体裁量。"
    (fun base fine => match base with
      | none => .undetermined
      | some n => FactStatus.ofBool (decide (n ≤ fine ∧ fine ≤ 5 * n)))
    (externalFacts := ["核定的野生动物及其制品价值或违法所得，以分计。"])

/-- 分别查询没收触发、各基数下拟罚金额是否合幅及本条追刑条件。 -/
@[legal_model] def assessment :
    LegalModel (FactStatus → (Recipient → FactStatus) → FactStatus →
      Option Nat → Option Nat → Nat → Consequence → FactStatus) :=
  consequences.reading.source.literalModel
    "第57条要求第38条第一句的提供行为。并处的罚款按各自基数核验，追刑另核犯罪成立。"
    "没收指野生动物及其制品和违法所得。罚幅判断以分计，不选基数。"
    (fun unique supplied crime value proceeds fine effect =>
      let breach := provisionBreach.expected unique supplied
      if effect ∈ consequences.expected then
        breach.and (match effect with
          | .confiscation => .established
          | .valueFine => withinBand.expected value fine
          | .proceedsFine => withinBand.expected proceeds fine
          | .criminal => crime)
      else .negated)
    (supporting := [⟨recipients.reading.source, .relatedProvision, "核对第38条明禁的提供行为。"⟩])
    (externalFacts := ["犯罪成立与否须独立认定，两个罚款基数须分别核定。"])

/-- 至少一种法定基数可支持拟罚数额，保留各自结果供复查。 -/
@[legal_model] def possibleFine :
    LegalModel (FactStatus → (Recipient → FactStatus) → Option Nat → Option Nat → Nat → FactStatus) :=
  consequences.reading.source.literalModel
    "两种基数按或连接，不能以两端之间的连续范围替代。" "只问是否存在支持该金额的路径。"
    (fun unique supplied value proceeds fine =>
      let check := assessment.expected unique supplied .undetermined value proceeds fine
      (check .valueFine).or (check .proceedsFine))

theorem research_breach_iff (active : FactStatus) (met : Requirement → FactStatus) :
    researchBreach.expected active met = .established ↔
      active = .established ∧ (met .approval = .negated ∨ met .participation = .negated ∨
        met .benefitPlan = .negated ∨ met .compliance = .negated) := by
  change active.and (FactStatus.all [met .approval, met .participation,
    met .benefitPlan, met .compliance]).not = .established ↔ _
  simp [FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.all_eq_negated_iff]
  simp [eq_comm]

theorem provision_iff (u : FactStatus) (s : Recipient → FactStatus) :
    provisionBreach.expected u s = .established ↔
      u = .established ∧ (s .institution = .established ∨ s .person = .established) := by
  change u.and (FactStatus.any [s .institution, s .person]) = .established ↔ _
  simp [FactStatus.and_eq_established_iff,
    FactStatus.any_eq_established_iff]
  simp [eq_comm]

/-- 未开展合作或四项均履行，才排除第二句的违反。 -/
theorem research_negated_iff (active : FactStatus) (met : Requirement → FactStatus) :
    researchBreach.expected active met = .negated ↔ active = .negated ∨
      (met .approval = .established ∧ met .participation = .established ∧
       met .benefitPlan = .established ∧ met .compliance = .established) := by
  change active.and (FactStatus.all [met .approval, met .participation,
    met .benefitPlan, met .compliance]).not = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.all_eq_established_iff]

theorem provision_negated_iff (u : FactStatus) (s : Recipient → FactStatus) :
    provisionBreach.expected u s = .negated ↔
      u = .negated ∨ (s .institution = .negated ∧ s .person = .negated) := by
  change u.and (FactStatus.any [s .institution, s .person]) = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff, FactStatus.any_eq_negated_iff]

/-- 犯罪事实及两种金额证据各自独立，包括事实尚未查清时的结果。 -/
theorem assessment_result (u : FactStatus) (s : Recipient → FactStatus)
    (c : FactStatus) (v p : Option Nat) (f : Nat) (e : Consequence) :
    assessment.expected u s c v p f e =
      (provisionBreach.expected u s).and (match e with
        | .confiscation => .established
        | .valueFine => withinBand.expected v f
        | .proceedsFine => withinBand.expected p f
        | .criminal => c) := by
  cases e <;> rfl

theorem penalty_split (u : FactStatus) (s : Recipient → FactStatus) (c : FactStatus)
    (v p : Option Nat) (f : Nat) :
    assessment.expected u s c v p f .confiscation = provisionBreach.expected u s ∧
    (assessment.expected u s c v p f .criminal = .established ↔
      (u = .established ∧ (s .institution = .established ∨ s .person = .established)) ∧
        c = .established) := by
  change (provisionBreach.expected u s).and .established = _ ∧
    ((provisionBreach.expected u s).and c = .established ↔ _)
  rw [FactStatus.and_established, FactStatus.and_eq_established_iff, provision_iff]
  exact ⟨rfl, Iff.rfl⟩

/-- 未按规定提出方案足以确定违反合作义务，却不能补足已排除的境外提供。 -/
theorem missing_plan_without_supply (met : Requirement → FactStatus) (h : met .benefitPlan = .negated)
    (u c : FactStatus) (v p : Option Nat) (f : Nat) (e : Consequence) :
    researchBreach.expected .established met = .established ∧
    assessment.expected u (fun _ => .negated) c v p f e = .negated := by
  refine ⟨(research_breach_iff _ _).2 ⟨rfl, .inr (.inr (.inl h))⟩, ?_⟩
  cases u <;> cases e <;> rfl

/-- 检验两句间无批准豁免。全满足输入仅作独立性测试，不认定事实可并存。 -/
theorem approval_no_exception (other c : FactStatus) (v p : Option Nat) (f : Nat) :
    researchBreach.expected .established (fun _ => .established) = .negated ∧
    assessment.expected .established (fun r => if r = .person then .established else other)
      c v p f .confiscation = .established := by
  cases other <;> exact ⟨rfl, rfl⟩

/-- 未核定时保留待核，只有基数已知才作区间内外判断。 -/
theorem band_result (base : Option Nat) (f : Nat) :
    withinBand.expected base f = match base with
      | none => .undetermined
      | some n => if n ≤ f ∧ f ≤ 5 * n then .established else .negated := by
  cases base with
  | none => rfl
  | some n =>
    change FactStatus.ofBool (decide (n ≤ f ∧ f ≤ 5 * n)) = _
    by_cases h : n ≤ f ∧ f ≤ 5 * n <;> simp [FactStatus.ofBool, h]

theorem band_iff (n f : Nat) :
    withinBand.expected (some n) f = .established ↔ n ≤ f ∧ f ≤ 5 * n := by
  simp [band_result]

theorem distinct_bases (u : FactStatus) (s : Recipient → FactStatus) (c : FactStatus)
    (h : provisionBreach.expected u s = .established) (v p f : Nat) :
    (assessment.expected u s c (some v) (some p) f .valueFine = .established ↔
      v ≤ f ∧ f ≤ 5 * v) ∧
    (assessment.expected u s c (some v) (some p) f .proceedsFine = .established ↔
      p ≤ f ∧ f ≤ 5 * p) := by
  simp [assessment_result, h, FactStatus.established_and, band_iff]

/-- 提供违法成立且至少一个已知基数支持拟罚金额，即使另一基数待核也可肯定。 -/
theorem fine_established_iff (u : FactStatus) (s : Recipient → FactStatus)
    (v p : Option Nat) (f : Nat) :
    possibleFine.expected u s v p f = .established ↔
      provisionBreach.expected u s = .established ∧
        ((∃ n, v = some n ∧ n ≤ f ∧ f ≤ 5 * n) ∨
         (∃ n, p = some n ∧ n ≤ f ∧ f ≤ 5 * n)) := by
  have inside (base : Option Nat) : withinBand.expected base f = .established ↔
      ∃ n, base = some n ∧ n ≤ f ∧ f ≤ 5 * n := by
    cases base <;> simp [band_result]
  let b := provisionBreach.expected u s
  change (b.and (withinBand.expected v f)).or (b.and (withinBand.expected p f)) = .established ↔ _
  rw [FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_established_iff, inside, inside, and_or_left]

theorem fine_union_iff (u : FactStatus) (s : Recipient → FactStatus) (v p f : Nat) :
    possibleFine.expected u s (some v) (some p) f = .established ↔
      provisionBreach.expected u s = .established ∧
        ((v ≤ f ∧ f ≤ 5 * v) ∨ (p ≤ f ∧ f ≤ 5 * p)) := by
  simp [fine_established_iff]

/-- 要排除两条罚幅路径，须排除提供违法，或两个基数都已核明且均不支持拟罚金额。 -/
theorem fine_negated_iff (u : FactStatus) (s : Recipient → FactStatus)
    (v p : Option Nat) (f : Nat) :
    possibleFine.expected u s v p f = .negated ↔
      provisionBreach.expected u s = .negated ∨
        ((∃ n, v = some n ∧ ¬ (n ≤ f ∧ f ≤ 5 * n)) ∧
         (∃ n, p = some n ∧ ¬ (n ≤ f ∧ f ≤ 5 * n))) := by
  have outside (base : Option Nat) : withinBand.expected base f = .negated ↔
      ∃ n, base = some n ∧ ¬ (n ≤ f ∧ f ≤ 5 * n) := by
    cases base <;> simp [band_result]
  let b := provisionBreach.expected u s
  change (b.and (withinBand.expected v f)).or (b.and (withinBand.expected p f)) = .negated ↔ _
  rw [FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.and_eq_negated_iff, outside, outside, or_and_left]

theorem separated_bands (u : FactStatus) (s : Recipient → FactStatus) (v p f : Nat)
    (lo : 5 * v < f) (hi : f < p) :
    possibleFine.expected u s (some v) (some p) f = .negated := by
  exact (fine_negated_iff u s _ _ f).2 (.inr
    ⟨⟨v, rfl, by omega⟩, ⟨p, rfl, by omega⟩⟩)

theorem pending_base (s : Recipient → FactStatus) (h : s .institution = .established)
    (v f : Nat) (out : 5 * v < f) :
    possibleFine.expected .established s (some v) none f = .undetermined := by
  have hb := (provision_iff .established s).2 ⟨rfl, Or.inl h⟩
  have ha : ¬ (v ≤ f ∧ f ≤ 5 * v) := by omega
  let b := provisionBreach.expected .established s
  change (b.and (FactStatus.ofBool (decide (v ≤ f ∧ f ≤ 5 * v)))).or (b.and .undetermined) = _
  unfold b
  rw [hb, decide_eq_false ha]
  rfl

/-- 已获批但未遵守法律，向境外人员提供已查实，犯罪未成立。 -/
example : researchBreach.expected .established
    (fun r => if r = .compliance then .negated else .established) = .established ∧
    (let check := assessment.expected .established
       (fun r => if r = .person then .established else .undetermined)
       .negated (some 100) none 500
     check .confiscation = .established ∧ check .criminal = .negated ∧
       check .valueFine = .established ∧ check .proceedsFine = .undetermined) := by decide

example : possibleFine.expected .established (fun _ => .established)
    (some 100) (some 502) 500 = .established ∧
    possibleFine.expected .established (fun _ => .established)
    (some 100) (some 502) 501 = .negated ∧
    possibleFine.expected .established (fun _ => .established)
    (some 100) (some 502) 502 = .established := by decide

example : possibleFine.expected .established
    (fun r => if r = .person then .established else .undetermined)
    (some 100) none 500 = .established ∧
    possibleFine.expected .established (fun _ => .established)
    none (some 100) 100 = .established ∧
    assessment.expected .established (fun _ => .established)
    .undetermined none none 100 .criminal = .undetermined := by decide

example : withinBand.expected (some 0) 0 = .established ∧
    withinBand.expected (some 0) 1 = .negated ∧
    withinBand.expected none 1 = .undetermined := by decide

/-- 提供事实未核时，违反合作义务不能替代提供证据。 -/
theorem pending_supply (c : FactStatus) (v p : Option Nat) (f : Nat) :
    researchBreach.expected .established (fun _ => .negated) = .established ∧
    assessment.expected .established
      (fun r => if r = .person then .undetermined else .negated)
      c v p f .confiscation = .undetermined := by
  exact ⟨rfl, rfl⟩

example : researchBreach.expected .established
    (fun r => if r = .participation then .undetermined else .established) = .undetermined ∧
    researchBreach.expected .undetermined (fun _ => .negated) = .undetermined ∧
    researchBreach.expected .negated (fun _ => .negated) = .negated := by decide

end CnLaw.Semantics.WildlifeProtection.GeneticResources
