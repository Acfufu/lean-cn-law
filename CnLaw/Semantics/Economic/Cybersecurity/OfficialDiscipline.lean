import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国网络安全法》第32、75条（2025-10-28修正，2026-01-01施行）
https://www.cac.gov.cn/2025-12/29/c_1768735112911946.htm

同一部门、履职所得信息及被审查人。分别检验两款处分依据，不计算处分次数。
用途、责任身份、失职事由与是否构成犯罪均由外部认定。否定仅表示该依据不成立。
-/

namespace CnLaw.Semantics.Cybersecurity.OfficialDiscipline
open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel

/-- 已查明的用途组合。无其他用途须有肯定调查结论，资料不足用 none。 -/
@[legal_model, legal_non_action] inductive UseFinding where
  | unused | needOnly | otherOnly | mixed
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已查明未使用的事实对照，未发生第32条所禁的其他用途"] UseFinding.unused
attribute [legal_auxiliary "仅用于维护网络安全需要的事实对照，排除第32条禁止的其他用途"] UseFinding.needOnly

@[legal_model] def forbidden : LegalModel (List UseFinding) :=
  LegalModel.literal
    (.inEdition ⟨"cn_05_048", "2025-10-28"⟩ (.ordinary 32) "1"
      "网信部门和有关部门在履行网络安全保护职责中获取的信息，只能用于维护网络安全的需要，不得用于其他用途。")
    "只要有其他用途，即使同时用于维护网络安全的需要，也超出限制。"
    "仅核对所涉部门在履行该保护职责中取得的信息。未使用不等于有其他用途。"
    [.otherOnly, .mixed]

@[legal_model] def purposeMap : EnumerationMapping forbidden :=
  forbidden.mapSingleExplicit
    "网信部门和有关部门在履行网络安全保护职责中获取的信息，只能用于维护网络安全的需要，不得用于其他用途。"
    [.otherOnly, .mixed]

@[norm_projection] def purposeProjection : EnumerationProjection forbidden :=
  purposeMap.statement .prohibition "网信部门和有关部门"
    (decode := purposeMap.decodeExact "不得将履行网络安全保护职责中获取的信息用于其他用途"
      "网信部门和有关部门在履行网络安全保护职责中获取的信息，只能用于维护网络安全的需要，不得用于其他用途。")
    (variants := [(fun s => s.replace "不得" "可以", none)])
    (wrongActors := ["网络运营者"])

/-- 两类直接责任资格，分别核实。 -/
@[legal_model, legal_non_action] inductive Responsibility where
  | directlyInCharge | otherDirect
  deriving DecidableEq, Repr

@[legal_model] def responsible : LegalModel (List Responsibility) :=
  LegalModel.literal
    (.inEdition ⟨"cn_05_048", "2025-10-28"⟩ (.ordinary 75) "1"
      "网信部门和有关部门违反本法第三十二条规定，将在履行网络安全保护职责中获取的信息用于其他用途的，对直接负责的主管人员和其他直接责任人员依法给予处分。")
    "部门违反第三十二条时，对两类直接责任人员依法给予处分。"
    "逐人判断，不从职务名称推定直接责任。" [.directlyInCharge, .otherDirect]

@[legal_model] def responsibilityMap : EnumerationMapping responsible :=
  responsible.mapSingleExplicit
    "网信部门和有关部门违反本法第三十二条规定，将在履行网络安全保护职责中获取的信息用于其他用途的，对直接负责的主管人员和其他直接责任人员依法给予处分。"
    [.directlyInCharge, .otherDirect]

@[norm_projection] def directProjection : EnumerationProjection responsible :=
  responsibilityMap.statement .penalty "网信部门和有关部门的直接负责的主管人员和其他直接责任人员"
    (decode := responsibilityMap.decodeWrapped
      "网信部门和有关部门违反本法第三十二条规定，将在履行网络安全保护职责中获取的信息用于其他用途的，对直接负责的主管人员和其他直接责任人员" "。")
    (prerequisites := ["违反本法第三十二条规定，将在履行网络安全保护职责中获取的信息用于其他用途"])
    (variants := [(fun s => s.replace "处分" "罚款", none)])
    (wrongActors := ["网信部门和有关部门的工作人员"])

/-- 第75条第2款列举的失职违法定性。 -/
@[legal_model, legal_non_action] inductive Finding where
  | neglect | abuse | favoritism
  deriving DecidableEq, Repr

@[legal_model] def grounds : LegalModel (List Finding) :=
  LegalModel.literal
    (.inEdition ⟨"cn_05_048", "2025-10-28"⟩ (.ordinary 75) "2"
      "网信部门和有关部门的工作人员玩忽职守、滥用职权、徇私舞弊，尚不构成犯罪的，依法给予处分。")
    "工作人员具备任一所列事由且尚不构成犯罪，依法给予处分。"
    "仅限同一被审查行为，犯罪定性待核时不推定尚不构成犯罪。" [.neglect, .abuse, .favoritism]

@[legal_model] def groundsMap : EnumerationMapping grounds :=
  grounds.mapSingleExplicit
    "网信部门和有关部门的工作人员玩忽职守、滥用职权、徇私舞弊，尚不构成犯罪的，依法给予处分。"
    [.neglect, .abuse, .favoritism]

@[norm_projection] def staffProjection : EnumerationProjection grounds :=
  groundsMap.statement .penalty "网信部门和有关部门的工作人员"
    (decode := groundsMap.decodeWrapped
      "网信部门和有关部门的工作人员玩忽职守、滥用职权、徇私舞弊，尚不构成犯罪的，" "。")
    (prerequisites := ["玩忽职守、滥用职权、徇私舞弊", "尚不构成犯罪"])
    (variants := [(fun s => s.replace "处分" "警告", none)])
    (wrongActors := ["其他直接责任人员"])

@[legal_model] structure CaseFacts where
  coveredDepartment : FactStatus
  obtainedInDuty : FactStatus
  useFinding : Option UseFinding
  responsibility : Responsibility → FactStatus
  staff : FactStatus
  finding : Finding → FactStatus
  constitutesCrime : FactStatus

@[legal_model] def misuse : LegalModel (CaseFacts → FactStatus) :=
  forbidden.withExpected fun c =>
    c.coveredDepartment.and (c.obtainedInDuty.and (match c.useFinding with
      | none => .undetermined
      | some u => .ofBool (decide (u ∈ forbidden.expected))))

@[legal_model] def directDiscipline : LegalModel (CaseFacts → FactStatus) :=
  responsible.withExpected fun c =>
    (misuse.expected c).and (.any (responsible.expected.map c.responsibility))

@[legal_model] def staffDiscipline : LegalModel (CaseFacts → FactStatus) :=
  grounds.withExpected fun c =>
    c.coveredDepartment.and (c.staff.and
      ((FactStatus.any (grounds.expected.map c.finding)).and c.constitutesCrime.not))

/-- 至少有一款提供处分依据。保留两款独立结果供复核。 -/
@[legal_model] def discipline : LegalModel (CaseFacts → FactStatus) :=
  LegalModel.literal responsible.reading.source
    "逐人汇总第七十五条两款，任一成立即有处分依据。"
    "只判断本条依据，不推导处分种类、次数或刑事责任。"
    (fun c => (directDiscipline.expected c).or (staffDiscipline.expected c))
    (methods := [.literal, .systematic])
    (supporting := [.related forbidden.reading.source "第一款援引的用途限制。",
      .related grounds.reading.source "第二款独立的工作人员处分依据。"])

open FactStatus

theorem misuse_iff (c : CaseFacts) :
    (misuse.expected c = .established ↔ c.coveredDepartment = .established ∧
      c.obtainedInDuty = .established ∧
      (c.useFinding = some .otherOnly ∨ c.useFinding = some .mixed)) ∧
    (misuse.expected c = .negated ↔ c.coveredDepartment = .negated ∨
      c.obtainedInDuty = .negated ∨
      c.useFinding = some .unused ∨ c.useFinding = some .needOnly) := by
  change (FactStatus.and _ _ = _ ↔ _) ∧
    (FactStatus.and _ _ = _ ↔ _)
  simp only [and_eq_established_iff, and_eq_negated_iff]
  cases h : c.useFinding with
  | none => simp
  | some u => cases u <;> simp [forbidden, LegalModel.literal, ofBool]

theorem direct_iff (c : CaseFacts) :
    (directDiscipline.expected c = .established ↔ misuse.expected c = .established ∧
      (c.responsibility .directlyInCharge = .established ∨
       c.responsibility .otherDirect = .established)) ∧
    (directDiscipline.expected c = .negated ↔ misuse.expected c = .negated ∨
      (c.responsibility .directlyInCharge = .negated ∧
       c.responsibility .otherDirect = .negated)) := by
  simp [directDiscipline, withExpected, responsible, LegalModel.literal, FactStatus.any,
    or_negated, and_eq_established_iff, and_eq_negated_iff, or_eq_established_iff, or_eq_negated_iff]

theorem staff_iff (c : CaseFacts) :
    (staffDiscipline.expected c = .established ↔ c.coveredDepartment = .established ∧
      c.staff = .established ∧
      (c.finding .neglect = .established ∨ c.finding .abuse = .established ∨
       c.finding .favoritism = .established) ∧ c.constitutesCrime = .negated) ∧
    (staffDiscipline.expected c = .negated ↔ c.coveredDepartment = .negated ∨
      c.staff = .negated ∨
      (c.finding .neglect = .negated ∧ c.finding .abuse = .negated ∧
       c.finding .favoritism = .negated) ∨ c.constitutesCrime = .established) := by
  simp [staffDiscipline, withExpected, grounds, LegalModel.literal, FactStatus.any,
    or_negated, and_eq_established_iff, and_eq_negated_iff, or_eq_established_iff,
    or_eq_negated_iff, not_eq_established_iff, not_eq_negated_iff]

theorem discipline_iff (c : CaseFacts) :
    (discipline.expected c = .established ↔ directDiscipline.expected c = .established ∨
      staffDiscipline.expected c = .established) ∧
    (discipline.expected c = .negated ↔ directDiscipline.expected c = .negated ∧
      staffDiscipline.expected c = .negated) :=
  ⟨or_eq_established_iff _ _, or_eq_negated_iff _ _⟩

/-- 已查清有无其他用途时，无须推定是否同时用于维护网络安全的需要。 -/
theorem purpose_completions (c : CaseFacts) :
    discipline.expected {c with useFinding := some .otherOnly} =
      discipline.expected {c with useFinding := some .mixed} ∧
    discipline.expected {c with useFinding := some .unused} =
      discipline.expected {c with useFinding := some .needOnly} := by
  exact ⟨rfl, rfl⟩

/-- 第一款已满足时，犯罪认定如何变化均不影响本条至少有一项依据。 -/
theorem mixed_direct_suffices (c : CaseFacts) (dept : c.coveredDepartment = .established)
    (duty : c.obtainedInDuty = .established) (mixed : c.useFinding = some .mixed)
    (role : c.responsibility .otherDirect = .established) (crime : FactStatus) :
    discipline.expected {c with constitutesCrime := crime} = .established := by
  apply (discipline_iff _).1.mpr
  exact Or.inl ((direct_iff _).1.mpr
    ⟨(misuse_iff _).1.mpr ⟨dept, duty, Or.inr mixed⟩, Or.inr role⟩)

/-- 第一款排除时，第二款在失职成立、犯罪待核的情况下保持待核。 -/
theorem pending_crime (c : CaseFacts) (dept : c.coveredDepartment = .established)
    (purpose : c.useFinding = some .needOnly) (worker : c.staff = .established)
    (abuse : c.finding .abuse = .established) (crime : c.constitutesCrime = .undetermined) :
    discipline.expected c = .undetermined := by
  have hd := (direct_iff c).2.mpr (Or.inl ((misuse_iff c).2.mpr
    (Or.inr (Or.inr (Or.inr purpose)))))
  simp only [Ne, eq_undetermined_iff_not_established_and_not_negated, (discipline_iff c).1,
    (discipline_iff c).2, (staff_iff c).1, (staff_iff c).2]
  simp [hd, dept, worker, abuse, crime]

/-- 第一款无直接责任人资格时，不能只凭部门违反用途限制处分该人。
同一人另有徇私舞弊认定时，第二款仍可独立成立。 -/
theorem separate_bases (u : Option UseFinding) (crime : FactStatus) :
    let c : CaseFacts := ⟨.established, .established, u, fun _ => .negated,
      .established, fun f => if f = .favoritism then .established else .undetermined, crime⟩
    discipline.expected c = crime.not := by
  intro c
  have hd : directDiscipline.expected c = .negated :=
    (direct_iff c).2.mpr (Or.inr ⟨rfl, rfl⟩)
  change (directDiscipline.expected c).or (staffDiscipline.expected c) = _
  rw [hd, negated_or]
  cases crime <;> rfl

@[legal_auxiliary "仅供下列正反例复用的假设案情，不参与规则计算"]
private def sample : CaseFacts :=
  ⟨.established, .established, some .otherOnly,
    fun r => if r = .directlyInCharge then .established else .negated,
    .established, fun _ => .negated, .undetermined⟩

example : discipline.expected sample = .established := by decide
example : discipline.expected {sample with useFinding := none} = .undetermined := by decide
example : discipline.expected {sample with useFinding := none, obtainedInDuty := .negated}
    = .negated := by decide
example : discipline.expected {sample with responsibility := fun _ => .undetermined}
    = .undetermined := by decide
example : discipline.expected {sample with responsibility := fun _ => .negated}
    = .negated := by decide
example : discipline.expected {sample with
    useFinding := some .unused
    finding := fun f => if f = .neglect then .established else .negated
    constitutesCrime := .negated} = .established := by decide
example : let c := {sample with finding := fun _ => .established, constitutesCrime := .negated}
    directDiscipline.expected c = .established ∧ staffDiscipline.expected c = .established := by
  decide

example : discipline.expected {sample with
    responsibility := fun _ => .negated
    finding := fun _ => .established
    constitutesCrime := .established} = .negated := by decide
example : discipline.expected {sample with
    useFinding := none
    finding := fun _ => .established
    constitutesCrime := .negated} = .established := by decide

example : purposeProjection.decode "不得将履行网络安全保护职责中获取的信息用于其他用途" =
    some [.otherOnly, .mixed] := by decide +kernel
example : purposeProjection.decode "可以将履行网络安全保护职责中获取的信息用于其他用途" =
    none := by decide +kernel
example : directProjection.decode "依法给予处分" = some [.directlyInCharge, .otherDirect] ∧
    directProjection.decode "依法给予罚款" = none := by decide +kernel
example : staffProjection.decode "依法给予处分" = some [.neglect, .abuse, .favoritism] ∧
    staffProjection.decode "依法给予警告" = none := by decide +kernel

end CnLaw.Semantics.Cybersecurity.OfficialDiscipline
