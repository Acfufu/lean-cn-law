import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 个人独资企业经营、分支机构和职工权益

《中华人民共和国个人独资企业法》1999-08-30 通过，2000-01-01 施行。
第13条第2款、第14条、第21至24条。以市场监管总局文本为准，第21条作“帐簿”。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_519614134f3c4afa9d7cd373b5491fdb.html

每次核对同一企业、相应分支机构或职工。证据冲突未解决的单项输入未定。
合取失败只否定所问的完整组合，不能据以作出处罚或认定其他行为合法。
-/

namespace CnLaw.Semantics.SoleProprietorship.Operations
open CnLaw CnLaw.Organization

/-- 只核对投资人以企业名义经营是否落入领照前的禁令。 -/
@[legal_model] def preLicence : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 13 "2"
       "在领取个人独资企业营业执照前，投资人不得以个人独资企业名义从事经营活动。"
     methods := [.literal]
     conclusion := "以经营时是否已领取企业执照为界，不能用签发代替领取。"
     scopeNote := "仅核投资人这一主体，不判断其他人的行为。"
     externalFacts := ["投资人身份、经营时已领照、以企业名义经营。"] },
   fun investor received inName =>
     if investor = .established then received.not.and inName else .undetermined⟩

theorem investor_prelicence_iff (i r n : FactStatus) :
    preLicence.expected i r n = .established ↔
      i = .established ∧ r = .negated ∧ n = .established := by
  cases i <;> cases r <;> cases n <;> decide

theorem prelicence_actor_unconfirmed (i r n : FactStatus) (h : i ≠ .established) :
    preLicence.expected i r n = .undetermined := by
  simp [preLicence, h]

/-- 分支机构申请人的两种资格。代理人须受该投资人委托。 -/
@[legal_model, legal_non_action] inductive Applicant where
  | investor
  | mandatedAgent
  deriving DecidableEq, Repr

@[legal_model] def applicants : LegalModel (List Applicant) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 14 "1"
       "投资人或者其委托的代理人"
     methods := [.literal]
     conclusion := "两种申请资格择一即可。"
     scopeNote := "限设立分支机构的申请。" },
   [.investor, .mandatedAgent]⟩

@[legal_model] def applicantTerms : LegalModel.EnumerationMapping applicants :=
  { entries := [("投资人", [.investor]), ("其委托的代理人", [.mandatedAgent])] }

@[legal_model] def branchSteps :
    LegalModel ((Applicant → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 14 "1"
       "个人独资企业设立分支机构，应当由投资人或者其委托的代理人向分支机构所在地的登记机关申请登记，领取营业执照。"
     methods := [.literal]
     conclusion := "申请人资格择一，向分支所在地登记机关申请及领照均须核实。"
     scopeNote := "核对两项手续齐备与否，不推定登记效力。"
     externalFacts := ["申请人的各项资格、向指定机关申请、领取分支机构执照。"] },
   fun role localApplication received =>
     let eligible := (applicants.expected.map role).foldr FactStatus.or .negated
     if eligible = .established then localApplication.and received else .undetermined⟩

theorem branch_steps_iff (q : Applicant → FactStatus) (a r : FactStatus) :
    branchSteps.expected q a r = .established ↔
      (q .investor = .established ∨ q .mandatedAgent = .established) ∧
      a = .established ∧ r = .established := by
  change (if (q .investor).or ((q .mandatedAgent).or .negated) = .established
    then a.and r else .undetermined) = .established ↔ _
  cases q .investor <;> cases q .mandatedAgent <;>
    cases a <;> cases r <;> decide

/-- 未核实任何一条申请资格时，不对该申请人作履行结论。 -/
theorem branch_applicant_unconfirmed (q : Applicant → FactStatus) (a r : FactStatus)
    (i : q .investor ≠ .established) (m : q .mandatedAgent ≠ .established) :
    branchSteps.expected q a r = .undetermined := by
  simp only [branchSteps, applicants, List.map, List.foldr]
  cases hi : q .investor <;> cases hm : q .mandatedAgent <;> first | rfl | contradiction

/-- 先核准，后向隶属企业登记机关报送登记情况。 -/
@[legal_model] def branchFiling : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 14 "2"
       "分支机构经核准登记后，应将登记情况报该分支机构隶属的个人独资企业的登记机关备案。"
     methods := [.literal]
     conclusion := "核准登记触发备案，另核报送顺序和受报机关。"
     scopeNote := "未确认核准时不评价履行，不设备案天数。"
     externalFacts := ["已核准登记、登记情况在核准后报送、报给隶属企业登记机关。"] },
   fun approved later parentOffice =>
     if approved = .established then later.and parentOffice else .undetermined⟩

theorem branch_filing_sequence (a l p : FactStatus) :
    branchFiling.expected a l p = .established ↔
      a = .established ∧ l = .established ∧ p = .established := by
  cases a <;> cases l <;> cases p <;> decide

theorem branch_filing_without_approval (a l p : FactStatus) (h : a ≠ .established) :
    branchFiling.expected a l p = .undetermined := by
  simp [branchFiling, h]

/-- 只核对所问企业是否有本款明示的责任承担依据。 -/
@[legal_model] def branchBearer : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 14 "3"
       "分支机构的民事责任由设立该分支机构的个人独资企业承担。"
     methods := [.literal]
     conclusion := "分支机构民事责任归于设立企业，本款未以备案完成为条件。"
     scopeNote := "不判断分支机构是否成立、投资人责任或其他主体责任。"
     externalFacts := ["该企业设立该分支机构、所问责任属于该分支机构的民事责任。"] },
   fun founder civil => if founder = .established then civil else .undetermined⟩

theorem branch_bearer_basis (f c : FactStatus) :
    branchBearer.expected f c = .established ↔ f = .established ∧ c = .established := by
  cases f <;> cases c <;> decide

/-- 核准后报错机关，不能据此抹去已查明的责任归属。 -/
theorem branch_misdirected_filing (l : FactStatus) :
    branchFiling.expected .established l .negated = .negated ∧
    branchBearer.expected .established .established = .established := by
  cases l <;> decide

@[legal_model] def accounts : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 21 "1"
       "个人独资企业应当依法设置会计帐簿，进行会计核算。"
     methods := [.literal]
     conclusion := "依法设帐和进行核算均需核实，设帐不能代替核算。"
     scopeNote := "仅核对两项要求，不规定会计方法。"
     externalFacts := ["依法设置会计帐簿、进行会计核算。"] },
   FactStatus.and⟩

theorem proprietor_accounts_complete (b a : FactStatus) :
    accounts.expected b a = .established ↔ b = .established ∧ a = .established :=
  FactStatus.and_eq_established_iff b a

theorem proprietor_accounts_pending (b a : FactStatus) :
    accounts.expected b a = .undetermined ↔
      (b = .undetermined ∨ a = .undetermined) ∧ b ≠ .negated ∧ a ≠ .negated := by
  cases b <;> cases a <;> decide

/-- 同一职工、同一期应发工资。时间与数额标准由外部证据核定。 -/
@[legal_model] structure Employment where
  hired : FactStatus
  lawfulContract : FactStatus
  safeWork : FactStatus
  onTime : FactStatus
  inFull : FactStatus

@[legal_model] def employeeProtection : LegalModel (Employment → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 22 "1"
       "个人独资企业招用职工的，应当依法与职工签订劳动合同，保障职工的劳动安全，按时、足额发放职工工资。"
     methods := [.literal]
     conclusion := "招用事实确定后，并核合同、安全及工资发放的时间和数额。"
     scopeNote := "未确认招用时不作履行判断，不设统一发薪日或应发额。"
     externalFacts := ["招用、依法签约、保障劳动安全、工资按时发放、工资足额发放。"] },
   fun e => if e.hired = .established then
     e.lawfulContract.and (e.safeWork.and (e.onTime.and e.inFull)) else .undetermined⟩

theorem proprietor_employee_complete (e : Employment) :
    employeeProtection.expected e = .established ↔
      e.hired = .established ∧ e.lawfulContract = .established ∧
      e.safeWork = .established ∧ e.onTime = .established ∧ e.inFull = .established := by
  by_cases h : e.hired = .established <;>
    simp [employeeProtection, h, FactStatus.and_eq_established_iff]

theorem proprietor_hiring_unconfirmed (e : Employment) (h : e.hired ≠ .established) :
    employeeProtection.expected e = .undetermined := by
  simp [employeeProtection, h]

/-- 即便合同和安全均已核实，迟付、少付各自足以否定全部履行。 -/
theorem proprietor_pay_deficiency (t f : FactStatus) :
    employeeProtection.expected ⟨.established, .established, .established, t, f⟩ = .negated ↔
      t = .negated ∨ f = .negated := by
  cases t <;> cases f <;> decide

example : employeeProtection.expected
    ⟨.established, .established, .established, .established, .undetermined⟩ = .undetermined := rfl

/-- 分开保留企业参保结果和就特定职工的合并核验结果。 -/
@[legal_model] structure InsuranceCheck where
  participation : FactStatus
  both : FactStatus
  deriving DecidableEq

@[legal_model] def insurance : LegalModel (FactStatus → FactStatus → FactStatus → InsuranceCheck) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 23 "1"
       "个人独资企业应当按照国家规定参加社会保险，为职工缴纳社会保险费。"
     methods := [.literal]
     conclusion := "企业参保可单查，确认职工身份后还须核对为其缴费。"
     scopeNote := "职工身份不明不消除企业参保要求，不计算费率。"
     externalFacts := ["按国家规定参保、职工身份、按规定为该职工缴费。"] },
   fun enrolled employee paid =>
     ⟨enrolled, if employee = .established then enrolled.and paid else .undetermined⟩⟩

/-- 职工身份和缴费情况都不改变企业参保的原始判断。 -/
theorem proprietor_insurance_participation (a e p : FactStatus) :
    (insurance.expected a e p).participation = a := by rfl

/-- 职工身份确认后，合并判断直接取参保与缴费两项事实的三值合取。 -/
theorem proprietor_insurance_confirmed_both (a p : FactStatus) :
    (insurance.expected a .established p).both = a.and p := by rfl

-- 若确认职工身份就把待核参保改为肯定，第一项会误为肯定。
example : insurance.expected .undetermined .established .undetermined =
    ⟨.undetermined, .undetermined⟩ := rfl

theorem proprietor_insurance_complete (a e p : FactStatus) :
    (insurance.expected a e p).both = .established ↔
      e = .established ∧ a = .established ∧ p = .established := by
  cases e <;> cases a <;> cases p <;> decide

theorem proprietor_insurance_scope (a e p : FactStatus) (h : e ≠ .established) :
    insurance.expected a e p = ⟨a, .undetermined⟩ := by
  simp [insurance, h]

/-- 对同一职工，即使第22条各项齐备，参保也不能代替缴费。 -/
theorem proprietor_payroll_without_contribution (e : Employment)
    (h : employeeProtection.expected e = .established) :
    insurance.expected .established e.hired .negated = ⟨.established, .negated⟩ ∧
    insurance.expected .established e.hired .undetermined = ⟨.established, .undetermined⟩ := by
  rw [((proprietor_employee_complete e).mp h).1]
  exact ⟨rfl, rfl⟩

/-- 权利类别。贷款只及申请，其他权利保留转引范围。 -/
@[legal_model, legal_non_action] inductive Entitlement where
  | loanApplication
  | landUseAcquisition
  | other
  deriving DecidableEq, Repr

@[legal_model] def rights : LegalModel (List Entitlement) :=
  ⟨{ source := .inEdition ⟨"cn_03_014", "2000-01-01"⟩ 24 "1"
       "个人独资企业可以依法申请贷款、取得土地使用权，并享有法律、行政法规规定的其他权利。"
     methods := [.literal]
     conclusion := "前两类明列，其他权利须回查法律或行政法规。"
     scopeNote := "不据贷款申请权推定获贷，不据取得资格推定已有土地使用权。" },
   [.loanApplication, .landUseAcquisition, .other]⟩

@[legal_model] def rightTerms : LegalModel.EnumerationMapping rights :=
  { entries := [("申请贷款", [.loanApplication]), ("取得土地使用权", [.landUseAcquisition]),
      ("法律、行政法规规定的其他权利", [.other])] }

@[legal_model] def entitlementBasis :
    LegalModel (Entitlement → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := rights.reading.source
     methods := [.literal]
     conclusion := "核对所问权利的依法条件，其他权利还须至少一类规定支持。"
     scopeNote := "只问本条依据是否充分，不裁判具体授信或土地权属。"
     externalFacts := ["该权利的适用条件、法律规定、行政法规规定。"] },
   fun kind conditions statute regulation =>
     match kind with
     | .loanApplication | .landUseAcquisition => conditions
     | .other => conditions.and (statute.or regulation)⟩

/-- 两类明列权利各自只取依法条件的状态，其他权利的两项法源均不影响结果。 -/
theorem proprietor_named_rights_independent (c s r : FactStatus) :
    entitlementBasis.expected .loanApplication c s r = c ∧
    entitlementBasis.expected .landUseAcquisition c s r = c := ⟨rfl, rfl⟩

-- 若两项依据都被否定时一并否决明列权利，下列两个肯定结论都会失败。
example :
    entitlementBasis.expected .loanApplication .established .negated .negated = .established ∧
    entitlementBasis.expected .landUseAcquisition .established .negated .negated = .established :=
  proprietor_named_rights_independent .established .negated .negated

theorem proprietor_other_right_basis (c s r : FactStatus) :
    entitlementBasis.expected .other c s r = .established ↔
      c = .established ∧ (s = .established ∨ r = .established) := by
  cases c <;> cases s <;> cases r <;> decide

theorem proprietor_rights_pending_source (c : FactStatus) :
    entitlementBasis.expected .loanApplication c .undetermined .negated = c ∧
    entitlementBasis.expected .landUseAcquisition c .undetermined .negated = c ∧
    entitlementBasis.expected .other c .undetermined .negated =
      (if c = .negated then .negated else .undetermined) := by
  cases c <;> decide

-- 逐一锁定主法源与辅助法源。本专题各判断均直接依据所列款次。
example :
    [preLicence.reading, applicants.reading, branchSteps.reading, branchFiling.reading,
      branchBearer.reading, accounts.reading, employeeProtection.reading, insurance.reading,
      rights.reading, entitlementBasis.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [((13,"2"),[]), ((14,"1"),[]), ((14,"1"),[]), ((14,"2"),[]), ((14,"3"),[]),
     ((21,"1"),[]), ((22,"1"),[]), ((23,"1"),[]), ((24,"1"),[]), ((24,"1"),[])] := rfl

end CnLaw.Semantics.SoleProprietorship.Operations
