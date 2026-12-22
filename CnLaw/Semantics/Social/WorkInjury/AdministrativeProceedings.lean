import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 工伤认定行政诉讼的中止、更正和后续裁判

《最高人民法院关于审理工伤保险行政案件若干问题的规定》第2、9条，
法释〔2014〕9号，2014年4月21日通过，6月18日公布，9月1日起施行。
原文见 corpus/work_injury_admin_interp.md，个案时间效力另核。
仅判断本规定相应程序事由，不决定是否构成工伤或应支付的待遇。
-/

namespace CnLaw.Semantics.WorkInjury.AdministrativeProceedings

open CnLaw CnLaw.Organization

/-! ## 第2条 法院受理后发现先前程序 -/

/-- 一项记录对应同一主体的一次申请或起诉。主体须为本行政案件的原告或第三人。
先后顺序相对于提起行政诉讼，不能改用行政案件受理日，同日顺序不明则待核。 -/
@[legal_model] structure Proceeding where
  plaintiffOrThirdParty : FactStatus
  employmentRelationshipAtIssue : FactStatus
  arbitrationOrCivilSuit : FactStatus
  beforeAdministrativeFiling : FactStatus

@[legal_model] def qualifying (p : Proceeding) : FactStatus :=
  p.plaintiffOrThirdParty.and (p.employmentRelationshipAtIssue.and
    (p.arbitrationOrCivilSuit.and p.beforeAdministrativeFiling))

/-- 只将法院受理后发现的记录列入。尚未查全且未发现符合条件的记录时保留未定。 -/
@[legal_model] def mustStay : LegalModel (FactStatus → Bool → List Proceeding → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "work_injury_admin_interp", "2014-06-18", .ordinary 2, "1"⟩
                 quotation := "人民法院受理工伤认定行政案件后，发现原告或者第三人在提起行政诉讼前已经就是否存在劳动关系申请劳动仲裁或者提起民事诉讼的，应当中止行政案件的审理。" }
     methods := [.literal]
     conclusion := "受理后发现原告或第三人在提起行政诉讼前已就劳动关系存在与否申请劳动仲裁或提起民事诉讼，应当中止审理。"
     scopeNote := "仅核对本条的中止事由，不判断何时恢复。不能把不同程序的当事人、争点或时间拼成符合条件的一项。"
     assumptions := ["完整性仅决定能否从没有找到符合条件的记录推出本条事由不成立。"]
     externalFacts := ["法院受理、受理后发现的程序及记录完整性、各程序的主体、争点、类别和先后。"] },
   fun accepted complete records =>
     accepted.and ((FactStatus.any (records.map qualifying)).or
       (if complete then .negated else .undetermined))⟩

theorem qualifying_iff (p : Proceeding) :
    (qualifying p = .established ↔
      p.plaintiffOrThirdParty = .established ∧ p.employmentRelationshipAtIssue = .established ∧
      p.arbitrationOrCivilSuit = .established ∧ p.beforeAdministrativeFiling = .established) ∧
    (qualifying p = .negated ↔ p.plaintiffOrThirdParty = .negated ∨
      p.employmentRelationshipAtIssue = .negated ∨ p.arbitrationOrCivilSuit = .negated ∨
      p.beforeAdministrativeFiling = .negated) := by
  simp only [qualifying, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem stay_iff (a : FactStatus) (complete : Bool) (ps : List Proceeding) :
    mustStay.expected a complete ps = .established ↔
      a = .established ∧ ∃ p ∈ ps, qualifying p = .established := by
  cases complete <;> simp [mustStay, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.any_eq_established_iff]

theorem stay_negated_iff (a : FactStatus) (complete : Bool) (ps : List Proceeding) :
    mustStay.expected a complete ps = .negated ↔
      a = .negated ∨ ((∀ p ∈ ps, qualifying p = .negated) ∧ complete = true) := by
  cases complete <;> simp [mustStay, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.any_eq_negated_iff]

theorem empty_records :
    mustStay.expected .established false [] = .undetermined ∧
    mustStay.expected .established true [] = .negated := by decide

/-- 先前程序争点不符，争点相符的另案却在行政起诉之后。 -/
theorem separate_proceedings :
    mustStay.expected .established true
      [⟨.established, .negated, .established, .established⟩,
       ⟨.established, .established, .established, .negated⟩] = .negated := by decide

/-! ## 第9条 社会保险行政部门的更正权限及法院裁判 -/

/-- 每项因果只针对对应行为。不能用一方的隐瞒与另一方提交材料的因果互相替代。 -/
@[legal_model] structure Conduct where
  concealed : FactStatus
  concealmentCausedError : FactStatus
  falseMaterial : FactStatus
  materialCausedError : FactStatus

@[legal_model] def causal (c : Conduct) : FactStatus :=
  (c.concealed.and c.concealmentCausedError).or (c.falseMaterial.and c.materialCausedError)

@[legal_model] def mayCorrect : LegalModel (FactStatus → Conduct → Conduct → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "work_injury_admin_interp", "2014-06-18", .ordinary 9, "1"⟩
                 quotation := "因工伤认定申请人或者用人单位隐瞒有关情况或者提供虚假材料，导致工伤认定错误的，社会保险行政部门可以在诉讼中依法予以更正。" }
     methods := [.literal]
     conclusion := "诉讼中，工伤认定申请人或用人单位隐瞒情况或提供虚假材料导致认定错误，社会保险行政部门可依法更正。"
     scopeNote := "输出是本款的更正权限，不推断必须更正或已经更正。"
     externalFacts := ["是否处于诉讼中、申请人与用人单位各自行为及其导致工伤认定错误的因果。"] },
   fun pending applicant employer => pending.and ((causal applicant).or (causal employer))⟩

theorem causal_iff (c : Conduct) :
    (causal c = .established ↔
      (c.concealed = .established ∧ c.concealmentCausedError = .established) ∨
      (c.falseMaterial = .established ∧ c.materialCausedError = .established)) ∧
    (causal c = .negated ↔
      (c.concealed = .negated ∨ c.concealmentCausedError = .negated) ∧
      (c.falseMaterial = .negated ∨ c.materialCausedError = .negated)) := by
  simp only [causal, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, iff_self, and_self]

theorem correction_iff (p : FactStatus) (a e : Conduct) :
    (mayCorrect.expected p a e = .established ↔
      p = .established ∧ (causal a = .established ∨ causal e = .established)) ∧
    (mayCorrect.expected p a e = .negated ↔
      p = .negated ∨ (causal a = .negated ∧ causal e = .negated)) := by
  simp only [mayCorrect, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, iff_self, and_self]

/-- 第一项应当判决确认违法，第二项可以驳回诉讼请求。只问原告是否申请撤诉。 -/
@[legal_model] def afterCorrection : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "work_injury_admin_interp", "2014-06-18", .ordinary 9, "2"⟩
                 quotation := "工伤认定依法更正后，原告不申请撤诉，社会保险行政部门在作出原工伤认定时有过错的，人民法院应当判决确认违法；社会保险行政部门无过错的，人民法院可以驳回原告诉讼请求。" }
     methods := [.literal]
     conclusion := "依法更正后原告不申请撤诉，原工伤认定有过错则应确认违法，无过错则可以驳回原告诉讼请求。"
     scopeNote := "未申请撤诉和法院是否准许撤诉不同。无过错分支保留裁量，不预判判决结果。"
     externalFacts := ["工伤认定已依法更正、原告申请撤诉、社会保险行政部门作原认定时有过错。"] },
   fun corrected withdrawal fault =>
     let review := corrected.and withdrawal.not
     (review.and fault, review.and fault.not)⟩

theorem dispositions_iff (c w f : FactStatus) :
    let out := afterCorrection.expected c w f
    (out.1 = .established ↔ (c = .established ∧ w = .negated) ∧ f = .established) ∧
    (out.1 = .negated ↔ (c = .negated ∨ w = .established) ∨ f = .negated) ∧
    (out.2 = .established ↔ (c = .established ∧ w = .negated) ∧ f = .negated) ∧
    (out.2 = .negated ↔ (c = .negated ∨ w = .established) ∨ f = .established) := by
  simp only [afterCorrection, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

theorem fault_separates (f : FactStatus) :
    afterCorrection.expected .established .negated f = (f, f.not) := by
  cases f <;> decide

theorem permission_without_correction (fault : FactStatus) :
    mayCorrect.expected .established ⟨.established, .established, .negated, .negated⟩
      ⟨.negated, .negated, .negated, .negated⟩ = .established ∧
    afterCorrection.expected .negated .negated fault = (.negated, .negated) := by
  cases fault <;> decide

theorem provision_locations :
    [mustStay.provision, mayCorrect.provision, afterCorrection.provision].map
      (fun p => (p.article, p.paragraph)) =
    [(.ordinary 2, "1"), (.ordinary 9, "1"), (.ordinary 9, "2")] := by decide

end CnLaw.Semantics.WorkInjury.AdministrativeProceedings
