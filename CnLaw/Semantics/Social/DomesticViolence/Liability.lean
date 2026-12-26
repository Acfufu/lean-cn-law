import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 家暴行为与违反人身安全保护令的责任
《中华人民共和国反家庭暴力法》第33、34条，2015-12-27通过，2016-03-01施行。
https://xxgk.jcgov.gov.cn/szfgzbm/jcsgaj/fdzdgknr_31177/fgwj_31187/202203/t20220321_1570738.shtml
-/

namespace CnLaw.Semantics.Social.DomesticViolence.Liability
open CnLaw CnLaw.Organization

/-- 第33条分别指向的责任类型。 -/
@[legal_model, legal_non_action] inductive ViolenceGround where
  | publicSecurity
  | criminal
  deriving DecidableEq, Repr

@[legal_model] def violenceGrounds : LegalModel (List ViolenceGround) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_023", "2015-12-27"⟩ 33 "1"
    "加害人实施家庭暴力，构成违反治安管理行为的，依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。").literalModel
    "实施家暴后，按治安违法与犯罪各自的构成判断责任依据。"
    "分别核对转致条件，不能从两条件推出并罚。" [.publicSecurity, .criminal]

@[legal_model] def violenceMapping : LegalModel.EnumerationMapping violenceGrounds :=
  violenceGrounds.mapSingleExplicit
    "加害人实施家庭暴力，构成违反治安管理行为的，依法给予治安管理处罚；构成犯罪的，依法追究刑事责任"
    [.publicSecurity, .criminal]

@[norm_projection] def violenceProjection : LegalModel.EnumerationProjection violenceGrounds :=
  violenceMapping.statement .penalty "加害人"
    (decode := violenceMapping.decodeExact
      "实施家庭暴力构成违反治安管理行为的，给予治安管理处罚；构成犯罪的，追究刑事责任"
      "加害人实施家庭暴力，构成违反治安管理行为的，依法给予治安管理处罚；构成犯罪的，依法追究刑事责任")
    (prerequisites := ["实施家庭暴力", "构成违反治安管理行为或构成犯罪"])
    (territorialScope := some "法律责任")

@[legal_model] def violenceBasis :
    LegalModel (FactStatus → FactStatus → FactStatus → ViolenceGround → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_023", "2015-12-27"⟩ 33 "1"
    "加害人实施家庭暴力，构成违反治安管理行为的，依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。").literalModel
    "治安处罚与追究刑责分别要求实施家暴和对应构成。"
    "只判断本条依据，无须先有保护令。"
    (fun violence security crime ground =>
      violence.and (match ground with
        | .publicSecurity => security
        | .criminal => crime))
    (externalFacts := ["加害人是否实施家暴，该行为是否构成治安违法、是否构成犯罪。"])

theorem violence_paths (v s c : FactStatus) :
    violenceBasis.expected v s c .publicSecurity = v.and s ∧
    violenceBasis.expected v s c .criminal = v.and c := ⟨rfl, rfl⟩

theorem any_violence_basis (v s c : FactStatus) :
    (∃ g ∈ violenceGrounds.expected, violenceBasis.expected v s c g = .established) ↔
      v = .established ∧ (s = .established ∨ c = .established) := by
  change (∃ g ∈ [ViolenceGround.publicSecurity, .criminal], _) ↔ _
  simp only [List.mem_cons, List.not_mem_nil, or_false, or_and_right,
    exists_or, exists_eq_left, (violence_paths v s c).1, (violence_paths v s c).2,
    FactStatus.and_eq_established_iff, and_or_left]

/-- 第34条两条互斥路径下的责任及措施类别。 -/
@[legal_model, legal_non_action] inductive OrderGround where
  | criminal
  | admonition
  | fine
  | detention
  deriving DecidableEq, Repr

@[legal_model] def orderGrounds : LegalModel (List OrderGround) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_023", "2015-12-27"⟩ 34 "1"
    "被申请人违反人身安全保护令，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，人民法院应当给予训诫，可以根据情节轻重处以一千元以下罚款、十五日以下拘留。").literalModel
    "构成犯罪依法追责，尚不构成犯罪由法院训诫，罚款、拘留根据情节轻重裁量。"
    "列出各项法律效果，不推定并处。" [.criminal, .admonition, .fine, .detention]

@[legal_model] def orderMapping : LegalModel.EnumerationMapping orderGrounds :=
  orderGrounds.mapSingleExplicit
    "被申请人违反人身安全保护令，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，人民法院应当给予训诫，可以根据情节轻重处以一千元以下罚款、十五日以下拘留"
    [.criminal, .admonition, .fine, .detention]

@[norm_projection] def orderProjection : LegalModel.EnumerationProjection orderGrounds :=
  orderMapping.statement .penalty "被申请人"
    (decode := orderMapping.decodeExact
      "违反人身安全保护令构成犯罪的追究刑事责任；尚不构成犯罪的，人民法院给予训诫，可以处以罚款、拘留"
      "被申请人违反人身安全保护令，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，人民法院应当给予训诫，可以根据情节轻重处以一千元以下罚款、十五日以下拘留")
    (prerequisites := ["违反人身安全保护令"])
    (exceptions := ["尚不构成犯罪"])
    (territorialScope := some "法律责任")
    (quantityConstraint := some "一千元以下罚款、十五日以下拘留")

/-- 一次查询一项措施。情节评价针对所查的具体方案。 -/
@[legal_model] def orderBasis :
    LegalModel (FactStatus → FactStatus → FactStatus → Nat → Nat → OrderGround → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_06_023", "2015-12-27"⟩ 34 "1"
    "被申请人违反人身安全保护令，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，人民法院应当给予训诫，可以根据情节轻重处以一千元以下罚款、十五日以下拘留。").literalModel
    "刑责与非罪训诫分流。法院裁量罚款或拘留时另核情节及对应上限。"
    "前两项查法定义务，后两项只查裁量依据与上限，不决定实际处罚或最低量。"
    (fun breach crime justified fineFen days ground =>
      let noncriminal := breach.and crime.not
      match ground with
      | .criminal => breach.and crime
      | .admonition => noncriminal
      | .fine => if fineFen ≤ 100000 then noncriminal.and justified else .negated
      | .detention => if days ≤ 15 then noncriminal.and justified else .negated)
    (externalFacts := ["被申请人是否违反保护令，该违反是否构成犯罪，情节轻重是否支持所查方案，拟罚款金额（分）与拟拘留日数。"])

theorem mandatory_paths (b c j : FactStatus) (f d : Nat) :
    orderBasis.expected b c j f d .criminal = b.and c ∧
    orderBasis.expected b c j f d .admonition = b.and c.not := ⟨rfl, rfl⟩

theorem fine_limit (b c j : FactStatus) (f d : Nat) :
    orderBasis.expected b c j f d .fine =
      if 100000 < f then .negated else (b.and c.not).and j := by
  change (if f ≤ 100000 then (b.and c.not).and j else .negated) = _
  split <;> split <;> first | rfl | omega

theorem detention_limit (b c j : FactStatus) (f d : Nat) :
    orderBasis.expected b c j f d .detention =
      if 15 < d then .negated else (b.and c.not).and j := by
  change (if d ≤ 15 then (b.and c.not).and j else .negated) = _
  split <;> split <;> first | rfl | omega

theorem discretion_requires_admonition (b c j : FactStatus) (f d : Nat) :
    (orderBasis.expected b c j f d .fine = .established ∨
     orderBasis.expected b c j f d .detention = .established) ↔
    orderBasis.expected b c j f d .admonition = .established ∧
      j = .established ∧ (f ≤ 100000 ∨ d ≤ 15) := by
  rw [fine_limit, detention_limit, (mandatory_paths b c j f d).2]
  split <;> split <;> simp_all [FactStatus.and_eq_established_iff] <;> omega

theorem crime_excludes_others (b j : FactStatus) (f d : Nat) (g : OrderGround)
    (h : g ≠ .criminal) : orderBasis.expected b .established j f d g = .negated := by
  cases g with
  | criminal => exact absurd rfl h
  | admonition => rw [(mandatory_paths ..).2]; cases b <;> rfl
  | fine => rw [fine_limit]; split <;> cases b <;> rfl
  | detention => rw [detention_limit]; split <;> cases b <;> rfl

theorem pending_crime (j : FactStatus) (f d : Nat) :
    orderBasis.expected .established .undetermined j f d .criminal = .undetermined ∧
    orderBasis.expected .established .undetermined j f d .admonition = .undetermined :=
  ⟨rfl, rfl⟩

theorem breach_without_new_violence (s c : FactStatus) (g : ViolenceGround) (f d : Nat) :
    violenceBasis.expected .negated s c g = .negated ∧
    orderBasis.expected .established .negated .negated f d .admonition = .established ∧
    orderBasis.expected .established .negated .negated f d .fine = .negated ∧
    orderBasis.expected .established .negated .negated f d .detention = .negated := by
  rw [fine_limit, detention_limit]
  split <;> split <;> cases g <;> exact ⟨rfl, rfl, rfl, rfl⟩

theorem violence_without_breach (c j : FactStatus) (f d : Nat) (g : OrderGround) :
    violenceBasis.expected .established .established .negated .publicSecurity = .established ∧
    violenceBasis.expected .established .established .negated .criminal = .negated ∧
    orderBasis.expected .negated c j f d g = .negated := by
  refine ⟨rfl, rfl, ?_⟩
  cases g with
  | criminal | admonition => rfl
  | fine => rw [fine_limit]; split <;> rfl
  | detention => rw [detention_limit]; split <;> rfl

/-- 只要未越限，犯罪待查与情节待查均可阻止肯定结论。越限则无需等候事实认定。 -/
theorem pending_fine (b c j : FactStatus) (f d : Nat) :
    orderBasis.expected b c j f d .fine = .undetermined ↔
      f ≤ 100000 ∧ b ≠ .negated ∧ c ≠ .established ∧ j ≠ .negated ∧
        (b = .undetermined ∨ c = .undetermined ∨ j = .undetermined) := by
  rw [fine_limit]
  by_cases h : 100000 < f
  · simp [h, Nat.not_le.mpr h]
  · simp only [ite_eq_right h, Nat.le_of_not_lt h, true_and]
    cases b <;> cases c <;> cases j <;> decide

-- 分别检查两个方案。另一项超限不会抹去本项的裁量空间。
example :
    orderBasis.expected .established .negated .established 100000 16 .fine = .established ∧
    orderBasis.expected .established .negated .established 100000 16 .detention = .negated ∧
    orderBasis.expected .established .negated .established 100001 15 .fine = .negated ∧
    orderBasis.expected .established .negated .established 100001 15 .detention = .established := by
  decide

example :
    orderBasis.expected .established .undetermined .established 100000 15 .detention = .undetermined ∧
    orderBasis.expected .established .negated .undetermined 100000 15 .admonition = .established ∧
    orderBasis.expected .established .negated .undetermined 100000 15 .fine = .undetermined ∧
    violenceBasis.expected .established .undetermined .established .criminal = .established ∧
    violenceBasis.expected .established .undetermined .established .publicSecurity = .undetermined := by
  decide

end CnLaw.Semantics.Social.DomesticViolence.Liability
