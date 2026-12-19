import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国职业教育法》办学适用、学生待遇与证书用途
2022-04-20 修订，2022-05-01 施行。教育部正文
https://hudong.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/202204/t20220421_620064.html

先查第68条特别规定与第15条企业参与，再查第42、52条费用和资助、
第51条证书与第53条机会。每次只查同一事项，事实缺证或证据冲突记为未定。
各项条件只描述相应条款的路径，不据此裁定整体办学资格或个案责任。
-/

namespace CnLaw.Semantics.VocationalEducation.StudentAccess
open CnLaw CnLaw.Organization

@[legal_auxiliary "只对已核实适用对象输出判断，统一处理对象不符和缺证"]
private def scopedResult (subject result : FactStatus) : FactStatus :=
  if subject = .established then result else .undetermined

@[legal_auxiliary "三值否定的确证条件"]
private theorem negativeEvidence (x : FactStatus) :
    x.not = .established ↔ x = .negated := by
  cases x <;> decide

@[legal_auxiliary "三值析取的确证条件"]
private theorem positiveAlternative (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 境外组织或个人在境内举办本条两类机构之一。仅问所查事项是否按本法一般规则处理。 -/
@[legal_model] def ordinaryRule : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 68 "1"
        "境外的组织和个人在境内举办职业学校、职业培训机构，适用本法；法律、行政法规另有规定的，从其规定。"
     methods := [.literal]
     conclusion := "在本条举办情形下，法律或行政法规任一有适用的特别规定，就该事项从其规定。"
     scopeNote := "否定仅指该事项让位，其他事项及境内主体不据此排除本法。"
     externalFacts := ["境外主体境内举办职业学校或职业培训机构的事实、法律和行政法规对所查事项是否另有规定。"] },
   fun covered law regulation => scopedResult covered (law.or regulation).not⟩

theorem offshore_default_iff (c l r : FactStatus) :
    ordinaryRule.expected c l r = .established ↔
      c = .established ∧ l = .negated ∧ r = .negated := by
  cases c <;> cases l <;> cases r <;> decide

theorem offshore_override_iff (c l r : FactStatus) :
    ordinaryRule.expected c l r = .negated ↔
      c = .established ∧ (l = .established ∨ r = .established) := by
  cases c <;> cases l <;> cases r <;> decide

/-- 企业路径的两个许可分别核对相应层次和课程纳入情况。 -/
@[legal_model] def enterpriseProvision :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 15 "4"
        "其他学校、教育机构或者符合条件的企业、行业组织按照教育行政部门的统筹规划，可以实施相应层次的职业学校教育或者提供纳入人才培养方案的学分课程。"
     methods := [.literal]
     conclusion := "符合条件的企业须按统筹规划参与。实施教育看层次是否相应，提供学分课程看是否纳入人才培养方案。"
     scopeNote := "仅取企业分支，不推导设校批准或课程已获学分。"
     externalFacts := ["企业身份、资格、符合教育行政部门统筹规划、层次相应、学分课程纳入人才培养方案。"] },
   fun enterprise qualified planned level included =>
     let common := qualified.and planned
     (scopedResult enterprise (common.and level), scopedResult enterprise (common.and included))⟩

theorem enterprise_dual_permission (q p l i : FactStatus) :
    (enterpriseProvision.expected .established q p l i = (.established, .established)) ↔
      (q = .established ∧ p = .established) ∧ l = .established ∧ i = .established := by
  simp only [enterpriseProvision, scopedResult, ite_true, Prod.mk.injEq,
    FactStatus.and_eq_established_iff]
  grind

theorem enterprise_course_independent (l i : FactStatus) :
    enterpriseProvision.expected .established .established .established l i = (l, i) := by
  cases l <;> cases i <;> rfl

/-- 同一职业学校的减免义务缺口与借名违法收费分别判断。 -/
@[legal_model] def feeIssues :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 42 "1"
        "职业学校按照规定的收费标准和办法，收取学费和其他必要费用；符合国家规定条件的，应当予以减免；不得以介绍工作、安排实习实训等名义违法收取费用。"
     methods := [.literal]
     conclusion := "符合条件且未按要求减免是一项缺口。借介绍工作、安排实习实训等名义收费还要核实违法性。"
     scopeNote := "不从收费名义推定违法，不核一般收费标准或第2款社会培训收费。"
     externalFacts := ["职业学校身份、国家减免条件、按要求减免、以所列或其他涵盖名义收费、收费违法性。"] },
   fun school eligible relieved pretext unlawful =>
     (scopedResult school (eligible.and relieved.not), scopedResult school (pretext.and unlawful))⟩

theorem vocational_fee_tests (e r p u : FactStatus) :
    ((feeIssues.expected .established e r p u).1 = .established ↔
      e = .established ∧ r = .negated) ∧
    ((feeIssues.expected .established e r p u).2 = .established ↔
      p = .established ∧ u = .established) := by
  simp [feeIssues, scopedResult, FactStatus.and_eq_established_iff, negativeEvidence]

theorem placement_charge_pending (r : FactStatus) :
    feeIssues.expected .established .established r .established .undetermined =
      (r.not, .undetermined) := by
  cases r <;> rfl

/-- 两项输入分别指从对应收入按国家规定比例提取，另查提取资金用途。 -/
@[legal_model] def aidFunding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 52 "3"
        "职业学校应当按照国家有关规定从事业收入或者学费收入中提取一定比例资金，用于奖励和资助学生。"
     methods := [.literal]
     conclusion := "事业收入或学费收入任一途径按规定提取，还须用于奖励和资助学生。"
     scopeNote := "不设统一比例，不裁定个人应得数额。"
     externalFacts := ["职业学校身份、各来源按规定提取情况、资金用于奖励和资助学生。"] },
   fun school operating tuition purpose =>
     scopedResult school ((operating.or tuition).and purpose)⟩

theorem student_allocation_iff (o t p : FactStatus) :
    aidFunding.expected .established o t p = .established ↔
      (o = .established ∨ t = .established) ∧ p = .established := by
  simp [aidFunding, scopedResult, FactStatus.and_eq_established_iff, positiveAlternative]

theorem allocation_cannot_replace_relief (t p u : FactStatus) :
    aidFunding.expected .established .established t .established = .established ∧
    (feeIssues.expected .established .established .negated p u).1 = .established := by
  cases t <;> exact ⟨rfl, rfl⟩

/-- 直接接受职业学校教育的学业证书路径。 -/
@[legal_model] def academicAward :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 51 "1"
        "接受职业学校教育，达到相应学业要求，经学校考核合格的，取得相应的学业证书；"
     methods := [.literal]
     conclusion := "在学校教育路径中，达到学业要求与经学校考核合格缺一不可。"
     scopeNote := "不判断第3款培训成果路径，也不推定已经发证。"
     externalFacts := ["接受职业学校教育、达到相应学业要求、学校考核合格。"] },
   fun enrolled attained passed => scopedResult enrolled (attained.and passed)⟩

theorem school_award_conditions (a p : FactStatus) :
    academicAward.expected .established a p = .established ↔
      a = .established ∧ p = .established := by
  simp [academicAward, scopedResult, FactStatus.and_eq_established_iff]

/-- 同一次考核，按拟取得的资格或等级核定机构与考核的对应关系。 -/
@[legal_model] def specialistAward :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 51 "1"
        "经符合国家规定的专门机构考核合格的，取得相应的职业资格证书或者职业技能等级证书。"
     methods := [.literal]
     conclusion := "核对专门机构符合国家规定及相应考核合格，分别用于职业资格或职业技能等级。"
     scopeNote := "每次仅查一种相应证书，不推出一次考核取得两证。"
     externalFacts := ["专门机构身份、符合该证国家规定、通过该机构相应考核。"] },
   fun specialist qualified passed => scopedResult specialist (qualified.and passed)⟩

theorem specialist_assessment_iff (q p : FactStatus) :
    specialistAward.expected .established q p = .established ↔
      q = .established ∧ p = .established := by
  simp [specialistAward, scopedResult, FactStatus.and_eq_established_iff]

theorem distinct_vocational_assessments (q : FactStatus) :
    academicAward.expected .established .established .established = .established ∧
    specialistAward.expected .established q .negated = .negated := by
  cases q <;> exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Credential where
  | academic | training | qualification | skillLevel
  deriving DecidableEq, Repr

@[legal_model] def credentials : LegalModel (List Credential) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 51 "2"
        "学业证书、培训证书、职业资格证书和职业技能等级证书"
     methods := [.literal]
     conclusion := "依第2款分别识别四种从业凭证。"
     scopeNote := "仅列本款明示种类。" },
   [.academic, .training, .qualification, .skillLevel]⟩

@[legal_model] def credentialTerms : LegalModel.EnumerationMapping credentials where
  entries := [("学业证书", [.academic]), ("培训证书", [.training]),
    ("职业资格证书", [.qualification]), ("职业技能等级证书", [.skillLevel])]

/-- 对同一受教育者与同一从业用途，按证书种类分别核对持有和使用条件。 -/
@[legal_model] def occupationalEvidence :
    LegalModel (Credential → (Credential → FactStatus) → (Credential → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 51 "2"
        "学业证书、培训证书、职业资格证书和职业技能等级证书，按照国家有关规定，作为受教育者从业的凭证。"
     methods := [.literal]
     conclusion := "同一类证书既已持有又符合国家有关使用规定，才确认其在所查事项中的凭证作用。"
     scopeNote := "不据此判定准入、录用或证书互换。"
     externalFacts := ["逐类持证事实和适用国家规定的核验结果。"] },
   fun kind held usable => (held kind).and (usable kind)⟩

theorem occupational_evidence_same_kind (k : Credential) (h u : Credential → FactStatus) :
    occupationalEvidence.expected k h u = .established ↔
      h k = .established ∧ u k = .established := by
  simp only [occupationalEvidence, FactStatus.and_eq_established_iff]

theorem credentials_not_interchangeable (h u : Credential → FactStatus)
    (ht : h .training = .established) (ut : u .training = .negated)
    (hq : h .qualification = .negated) (uq : u .qualification = .established) :
    occupationalEvidence.expected .training h u = .negated ∧
    occupationalEvidence.expected .qualification h u = .negated := by
  simp only [occupationalEvidence, ht, ut, hq, uq]
  exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Opportunity where
  | progression | employment | development
  deriving DecidableEq, Repr

@[legal_model] def namedOpportunities : LegalModel (List Opportunity) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 53 "1"
        "升学、就业、职业发展"
     methods := [.literal]
     conclusion := "逐项区分升学、就业和职业发展。"
     scopeNote := "只列明示领域，其他方面另核。" },
   [.progression, .employment, .development]⟩

@[legal_model] def opportunityTerms : LegalModel.EnumerationMapping namedOpportunities where
  entries := [("升学", [.progression]), ("就业", [.employment]), ("职业发展", [.development])]

/-- 核查是否有任一方面机会不平等，其他方面为另已确认纳入本款的领域。 -/
@[legal_model] def opportunityGap :
    LegalModel (FactStatus → FactStatus → (Opportunity → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_029", "2022-05-01"⟩ 53 "1"
        "职业学校学生在升学、就业、职业发展等方面与同层次普通学校学生享有平等机会。"
     methods := [.literal]
     conclusion := "比较同层次两类学生的机会，任一明列方面或另核涵盖方面存在不平等即可发现差距。"
     scopeNote := "比较对象不符不作判断。录取或就业结果不同本身不足以认定机会不平等。"
     externalFacts := ["职业学校学生、同层次普通学校学生作为对照、各领域机会差距、其他方面存在差距与否。"] },
   fun vocational peer gap other =>
     scopedResult (vocational.and peer)
       (((gap .progression).or (gap .employment)).or ((gap .development).or other))⟩

theorem vocational_opportunity_gap_iff (g : Opportunity → FactStatus) (o : FactStatus) :
    opportunityGap.expected .established .established g o = .established ↔
      (g .progression = .established ∨ g .employment = .established) ∨
      g .development = .established ∨ o = .established := by
  simp only [opportunityGap, FactStatus.established_and, scopedResult, ite_true, positiveAlternative]

theorem vocational_comparator_missing (s p : FactStatus) (g : Opportunity → FactStatus)
    (o : FactStatus) (h : s ≠ .established ∨ p ≠ .established) :
    opportunityGap.expected s p g o = .undetermined := by
  have hn : s.and p ≠ .established := by
    rw [Ne, FactStatus.and_eq_established_iff]
    grind
  simp [opportunityGap, scopedResult, hn]

theorem unlisted_opportunity_matters (o : FactStatus) :
    opportunityGap.expected .established .established (fun _ => .negated) o = o := by
  cases o <;> rfl

/-- 两项许可分别受共同前提和本项条件约束。 -/
theorem enterprise_permission_components_iff (e q p l i : FactStatus) :
    ((enterpriseProvision.expected e q p l i).1 = .established ↔
      e = .established ∧ q = .established ∧ p = .established ∧ l = .established) ∧
    ((enterpriseProvision.expected e q p l i).2 = .established ↔
      e = .established ∧ q = .established ∧ p = .established ∧ i = .established) := by
  cases e <;> simp [enterpriseProvision, scopedResult, FactStatus.and_eq_established_iff,
    and_assoc]

theorem enterprise_subject_unverified (e q p l i : FactStatus) (h : e ≠ .established) :
    enterpriseProvision.expected e q p l i = (.undetermined, .undetermined) := by
  simp [enterpriseProvision, scopedResult, h]

theorem enterprise_common_denied (q p l i : FactStatus) (h : q = .negated ∨ p = .negated) :
    enterpriseProvision.expected .established q p l i = (.negated, .negated) := by
  have hc : q.and p = .negated := by
    cases q <;> cases p <;> first | rfl | simp at h
  simp only [enterpriseProvision, scopedResult, ite_true, hc]
  exact Prod.ext (by cases l <;> rfl) (by cases i <;> rfl)

/-- 共同条件没有被否定但尚缺证据时，各项只能由自己的否定证据排除。 -/
theorem enterprise_common_pending (q p l i : FactStatus)
    (hq : q ≠ .negated) (hp : p ≠ .negated)
    (h : q = .undetermined ∨ p = .undetermined) :
    enterpriseProvision.expected .established q p l i =
      (if l = .negated then .negated else .undetermined,
       if i = .negated then .negated else .undetermined) := by
  have hc : q.and p = .undetermined := by
    cases q <;> cases p <;> first | rfl | contradiction | simp at h
  simp only [enterpriseProvision, scopedResult, ite_true, hc]
  exact Prod.ext (by cases l <;> rfl) (by cases i <;> rfl)

-- 规划被否时，即使课程已纳入方案，第二项也不能改为肯定。
example : enterpriseProvision.expected .established .established .negated .established
    .established = (.negated, .negated) :=
  enterprise_common_denied _ _ _ _ (.inr rfl)

/-- 学校身份核实后，减免履行与借名收费的证据分别决定各自的三值结果。 -/
theorem vocational_fee_status (s e r p u : FactStatus) :
    feeIssues.expected s e r p u =
      (if s ≠ .established then .undetermined
       else if e = .negated ∨ r = .established then .negated
       else if e = .established ∧ r = .negated then .established else .undetermined,
       if s ≠ .established then .undetermined
       else if p = .negated ∨ u = .negated then .negated
       else if p = .established ∧ u = .established then .established else .undetermined) := by
  apply Prod.ext
  · cases s <;> cases e <;> cases r <;> rfl
  · cases s <;> cases p <;> cases u <;> rfl

-- 无借名、无违法收费也不能排除尚待核实的减免缺口。
example : feeIssues.expected .established .established .undetermined .negated .negated =
    (.undetermined, .negated) := by
  rw [vocational_fee_status]
  rfl

theorem school_award_status (s a p : FactStatus) :
    academicAward.expected s a p =
      if s ≠ .established then .undetermined
      else if a = .negated ∨ p = .negated then .negated
      else if a = .established ∧ p = .established then .established else .undetermined := by
  cases s <;> cases a <;> cases p <;> rfl

example : academicAward.expected .established .established .undetermined = .undetermined := by
  rw [school_award_status]
  rfl

theorem specialist_award_status (s q p : FactStatus) :
    specialistAward.expected s q p =
      if s ≠ .established then .undetermined
      else if q = .negated ∨ p = .negated then .negated
      else if q = .established ∧ p = .established then .established else .undetermined := by
  cases s <;> cases q <;> cases p <;> rfl

theorem vocational_evidence_negated_iff (k : Credential) (h u : Credential → FactStatus) :
    occupationalEvidence.expected k h u = .negated ↔ h k = .negated ∨ u k = .negated := by
  simp only [occupationalEvidence]
  cases h k <;> cases u k <;> decide

theorem student_allocation_negated_iff (o t p : FactStatus) :
    aidFunding.expected .established o t p = .negated ↔
      (o = .negated ∧ t = .negated) ∨ p = .negated := by
  cases o <;> cases t <;> cases p <;> decide

theorem vocational_opportunity_negated_iff (g : Opportunity → FactStatus) (o : FactStatus) :
    opportunityGap.expected .established .established g o = .negated ↔
      g .progression = .negated ∧ g .employment = .negated ∧
      g .development = .negated ∧ o = .negated := by
  simp only [opportunityGap, FactStatus.established_and, scopedResult, ite_true,
    FactStatus.or_eq_negated_iff, and_assoc]

-- 按正文顺序核对条号，特别区分证书取得与凭证用途的款次。
example :
    [enterpriseProvision.reading.source.provision.article,
     feeIssues.reading.source.provision.article,
     academicAward.reading.source.provision.article,
     specialistAward.reading.source.provision.article,
     credentials.reading.source.provision.article,
     occupationalEvidence.reading.source.provision.article,
     aidFunding.reading.source.provision.article,
     namedOpportunities.reading.source.provision.article,
     opportunityGap.reading.source.provision.article,
     ordinaryRule.reading.source.provision.article] =
      [15, 42, 51, 51, 51, 51, 52, 53, 53, 68] ∧
    [academicAward.reading.source.provision.paragraph,
     specialistAward.reading.source.provision.paragraph,
     credentials.reading.source.provision.paragraph,
     occupationalEvidence.reading.source.provision.paragraph] = ["1", "1", "2", "2"] := by
  exact ⟨rfl, rfl⟩

example : ordinaryRule.expected .established .negated .undetermined = .undetermined := by rfl
example : feeIssues.expected .negated .established .negated .established .established =
    (.undetermined, .undetermined) := by rfl
example : occupationalEvidence.expected .skillLevel (fun _ => .established)
    (fun _ => .undetermined) = .undetermined := by rfl

end CnLaw.Semantics.VocationalEducation.StudentAccess
