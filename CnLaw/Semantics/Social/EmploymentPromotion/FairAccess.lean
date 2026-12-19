import CnLaw.Semantics.Social.EmploymentPromotion.EqualRecruitment

/-!
# 《中华人民共和国就业促进法》公平就业、培训与职业资格
采用 2015-04-24 修正施行文本，沿用平等招用专题的版别。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201912/t20191211_1031991.html

第26、28、30条分查机会、照顾、拒录理由和岗位禁令。第48至51条分查培训、
补贴和证书制度范围。每次核同一人和同一事项，事实缺证或证据冲突填未定。
否定只针对所问要件，不给出整体合法性结论。
-/
namespace CnLaw.Semantics.EmploymentPromotion.FairAccess
open CnLaw CnLaw.Organization CnLaw.Semantics.EqualRecruitment
open FactStatus

@[legal_auxiliary "三值析取的成立条件"]
private theorem anyEstablished (a b : FactStatus) :
    a.or b = established ↔ a = established ∨ b = established := by
  cases a <;> cases b <;> decide

/-- 仅在主体及相应活动已经核实时评价履行。 -/
@[legal_model] def assess (scope result : FactStatus) : FactStatus :=
  if scope = established then result else undetermined

private theorem assessed_iff (s r : FactStatus) :
    assess s r = established ↔ s = established ∧ r = established := by
  cases s <;> cases r <;> decide

/-- 两种身份分别与其活动配对。 -/
@[legal_model, legal_non_action] inductive Capacity where
  | recruitingEmployer | operatingAgency
  deriving DecidableEq

@[legal_model] def capacities : LegalModel (List Capacity) :=
  ⟨{ source := family.source .v2015 26 "1" "用人单位招用人员、职业中介机构从事职业中介活动"
     methods := [.literal]
     conclusion := "按完整主体与活动组合列出适用场景。"
     scopeNote := "只有机构身份不足以认定正在开展相应活动。" },
   [.recruitingEmployer, .operatingAgency]⟩

@[legal_model] def capacityTerms : LegalModel.EnumerationMapping capacities where
  entries := [("用人单位招用人员", [.recruitingEmployer]),
              ("职业中介机构从事职业中介活动", [.operatingAgency])]

@[legal_model] def fairProvision :
    LegalModel ((Capacity → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .v2015 26 "1"
       "用人单位招用人员、职业中介机构从事职业中介活动，应当向劳动者提供平等的就业机会和公平的就业条件，不得实施就业歧视。"
     methods := [.literal]
     conclusion := "任一场景成立即核两项积极义务与禁止歧视要求是否同时满足。"
     scopeNote := "单有未实施歧视的证据不能证明已提供公平条件。"
     externalFacts := ["各场景、平等机会、公平条件、实施就业歧视分别取证。"] },
   fun role opportunity terms discrimination =>
     assess (capacities.expected.foldr (fun c acc => (role c).or acc) negated)
       (opportunity.and (terms.and discrimination.not))⟩

theorem fair_provision_requirements (r : Capacity → FactStatus) (o t d : FactStatus) :
    fairProvision.expected r o t d = established ↔
      (r .recruitingEmployer = established ∨ r .operatingAgency = established) ∧
      o = established ∧ t = established ∧ d = negated := by
  cases d <;> simp [fairProvision, capacities, assessed_iff, anyEstablished, and_eq_established_iff,
    FactStatus.not]

/-- 第28条第2款只针对招用，不沿用第26条的全部场景。 -/
@[legal_model] def minorityCare :
    LegalModel ((Capacity → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2015 28 "2"
       "用人单位招用人员，应当依法对少数民族劳动者给予适当照顾。"
     methods := [.literal, .systematic]
     supporting := [⟨family.source .v2015 28 "1" "各民族劳动者享有平等的劳动权利。",
       .relatedProvision, "平等权利不以是否属于照顾对象为条件。"⟩]
     conclusion := "分别核对照顾义务的触发与已触发而未依法适当照顾。"
     scopeNote := "不设录用配额，不从照顾事实推定平等权利已获保障。"
     externalFacts := ["用人单位招用、少数民族劳动者身份、是否依法给予适当照顾。"] },
   fun role minority given =>
     let duty := assess (role .recruitingEmployer) minority
     (duty, assess (role .recruitingEmployer) (minority.and given.not))⟩

theorem minority_care_omission (r : Capacity → FactStatus) (m g : FactStatus) :
    (minorityCare.expected r m g).2 = established ↔
      r .recruitingEmployer = established ∧ m = established ∧ g = negated := by
  cases g <;> simp [minorityCare, assessed_iff, and_eq_established_iff, FactStatus.not]

/-- 核同一招用中平等劳动权利是否得到保障，并列报告照顾义务与遗漏。 -/
@[legal_model] def ethnicRights :
    LegalModel ((Capacity → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2015 28 "1" "各民族劳动者享有平等的劳动权利。"
     methods := [.systematic]
     supporting := [⟨minorityCare.reading.source, .relatedProvision, "另查招用中的特定照顾义务。"⟩]
     conclusion := "各民族均享有平等权利，给予适当照顾不能替代平等保障。"
     scopeNote := "仅取用人单位招用场景，不用少数民族身份筛选平等权利主体。"
     externalFacts := ["招用、平等劳动权利实际得到保障、少数民族身份及依法适当照顾情况。"] },
   fun role equal minority given =>
     (assess (role .recruitingEmployer) equal, minorityCare.expected role minority given)⟩

theorem ethnic_rights_equal_input (r : Capacity → FactStatus) (equal minority given : FactStatus)
    (h : r .recruitingEmployer = established) :
    (ethnicRights.expected r equal minority given).1 = equal := by
  simp only [ethnicRights, assess, h, ite_true]

theorem minority_care_duty_input (r : Capacity → FactStatus) (equal minority given : FactStatus)
    (h : r .recruitingEmployer = established) :
    (minorityCare.expected r minority given).1 = minority ∧
    (ethnicRights.expected r equal minority given).2.1 = minority := by
  simp only [ethnicRights, minorityCare, assess, h, ite_true, and_self]

-- 未照顾时平等保障与义务仍可同时成立，若义务还要求已照顾，第二项会误为否定。
example : ethnicRights.expected (fun c => if c = .recruitingEmployer then established else negated)
    established established negated = (established, established, established) := by rfl

theorem ethnic_care_no_substitution (r : Capacity → FactStatus) (e : FactStatus)
    (h : r .recruitingEmployer = established) :
    ethnicRights.expected r e established established = (e, established, negated) ∧
    ethnicRights.expected r e negated undetermined = (e, negated, negated) := by
  simp only [ethnicRights, minorityCare, assess, h, ite_true]
  constructor <;> rfl

theorem agency_fairness_without_care_ruling (r : Capacity → FactStatus)
    (a : r .operatingAgency = established) (h : r .recruitingEmployer ≠ established)
    (m g : FactStatus) :
    fairProvision.expected r established negated negated = negated ∧
    minorityCare.expected r m g = (undetermined, undetermined) := by
  cases e : r .recruitingEmployer <;> simp_all [fairProvision, capacities, minorityCare, assess] <;> decide

/-! ## 拒录理由和实际从事特定工作的限制 -/

@[legal_model, legal_non_action] inductive BanBasis where
  | statute | regulation | healthRule
  deriving DecidableEq

@[legal_model] def banBases : LegalModel (List BanBasis) :=
  ⟨{ source := family.source .v2015 30 "1" "法律、行政法规和国务院卫生行政部门规定"
     methods := [.literal]
     conclusion := "逐类核实适用的禁止规定，列举规范来源不要求三者重复禁止。"
     scopeNote := "部门规定限原文指定部门，不据此推定机构职权承继。" },
   [.statute, .regulation, .healthRule]⟩

@[legal_model] def banTerms : LegalModel.EnumerationMapping banBases where
  entries := [("法律", [.statute]), ("行政法规", [.regulation]),
              ("国务院卫生行政部门规定", [.healthRule])]

/-- 鉴定指曾经医学鉴定为携带者。解除事实按所查时点、同一病种核定。 -/
@[legal_model] structure Exposure where
  medicallyIdentified : FactStatus
  cured : FactStatus
  suspicionCleared : FactStatus
  spreadRisk : FactStatus
  prohibitedBy : BanBasis → FactStatus

@[legal_model] def workBar : LegalModel (Exposure → FactStatus) :=
  ⟨{ source := family.source .v2015 30 "1"
       "但是，经医学鉴定传染病病原携带者在治愈前或者排除传染嫌疑前，不得从事法律、行政法规和国务院卫生行政部门规定禁止从事的易使传染病扩散的工作。"
     methods := [.literal]
     conclusion := "把治愈和排除传染嫌疑作为替代的解除事由。仍在限制期还须易扩散且有适用禁令。"
     scopeNote := "只查本句禁业条件，不决定录用或其他法律的限制。"
     externalFacts := ["医学鉴定、治愈、排除传染嫌疑、岗位风险及各来源对该病种和岗位的有效禁令。"] },
   fun x =>
     let listed := banBases.expected.foldr (fun b acc => (x.prohibitedBy b).or acc) negated
     x.medicallyIdentified.and ((x.cured.or x.suspicionCleared).not.and (x.spreadRisk.and listed))⟩

theorem carrier_work_bar_criteria (x : Exposure) :
    workBar.expected x = established ↔
      x.medicallyIdentified = established ∧ (x.cured = negated ∧ x.suspicionCleared = negated) ∧
      x.spreadRisk = established ∧ (x.prohibitedBy .statute = established ∨
        x.prohibitedBy .regulation = established ∨ x.prohibitedBy .healthRule = established) := by
  have inv (f : FactStatus) : f.not = established ↔ f = negated := by cases f <;> decide
  simp [workBar, banBases, and_eq_established_iff, inv, or_eq_negated_iff, anyEstablished]

theorem carrier_release_either (x : Exposure)
    (h : x.cured = established ∨ x.suspicionCleared = established) :
    workBar.expected x = negated := by
  have e := (anyEstablished _ _).mpr h
  simp only [workBar, e]
  cases x.medicallyIdentified <;> rfl

/-- 单以携带身份拒录的事实与不得从事该岗位的判断分别输出。 -/
@[legal_model] def carrierReview :
    LegalModel (FactStatus → FactStatus → Exposure → FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2015 30 "1"
       "用人单位招用人员，不得以是传染病病原携带者为由拒绝录用。"
     methods := [.literal, .systematic]
     supporting := [⟨workBar.reading.source, .relatedProvision, "同条但书限制实际从事的工作。"⟩]
     conclusion := "核招用中是否出现所禁拒录理由，同时另报岗位禁令。"
     scopeNote := "不把禁业转化为普遍拒录许可，不判断混合理由的最终责任。"
     externalFacts := ["用人单位招用、确因携带身份本身拒录这一完整事实。混合理由未厘清填未定。"] },
   fun hiring refusedForStatus x => (assess hiring refusedForStatus, workBar.expected x)⟩

theorem carrier_refusal_independent (x : Exposure) (h : FactStatus) :
    carrierReview.expected established h x = (h, workBar.expected x) ∧
    carrierReview.expected negated h x = (undetermined, workBar.expected x) := by
  constructor <;> rfl

theorem carrier_risk_without_prohibition (m c s : FactStatus) :
    carrierReview.expected established established ⟨m, c, s, established, fun _ => negated⟩ =
      (established, negated) := by
  cases m <;> cases c <;> cases s <;> decide

theorem carrier_uncertain_clearance (f : BanBasis → FactStatus)
    (h : f .statute = established) :
    workBar.expected ⟨established, negated, undetermined, established, f⟩ = undetermined := by
  simp only [workBar, banBases, List.foldr, h]
  cases f .regulation <;> cases f .healthRule <;> rfl

example : carrierReview.expected established undetermined
    ⟨established, negated, negated, established, fun b =>
      if b = .regulation then established else negated⟩ = (undetermined, established) := by decide

/-! ## 培训对象、补贴与资格制度 -/

/-- 首项是对象条件，次项核负有职责的政府是否对该对象实施规定内容。 -/
@[legal_model] def preparation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2015 48 "1"
       "县级以上地方人民政府对有就业要求的初高中毕业生实行一定期限的职业教育和培训，使其取得相应的职业资格或者掌握一定的职业技能。"
     methods := [.literal]
     conclusion := "毕业和就业要求同时成立才属于该对象。教育和培训均须实施，取得资格或掌握技能是目的。"
     scopeNote := "不设统一时长，不要求先取得资格。县级以上含县级。"
     externalFacts := ["县级以上地方政府、初中或高中毕业、就业要求、是否按一定期限实施职业教育及培训。"] },
   fun authority graduate seeking education training =>
     let target := graduate.and seeking
     (target, assess (authority.and target) (education.and training))⟩

theorem preparation_target_eq (a g s e t : FactStatus) :
    (preparation.expected a g s e t).1 = g.and s := by rfl

-- 政府已实施教育但未培训，毕业生仍属对象。
example : preparation.expected established established established established negated =
    (established, negated) := by rfl

theorem preparation_delivery_criteria (a g s e t : FactStatus) :
    (preparation.expected a g s e t).2 = established ↔
      (a = established ∧ g = established ∧ s = established) ∧ e = established ∧ t = established := by
  simp only [preparation, assessed_iff, and_eq_established_iff]

theorem preparation_outside_authority (a e t : FactStatus) (h : a ≠ established) :
    preparation.expected a established established e t = (established, undetermined) := by
  cases a <;> first | contradiction | rfl

/-- 第一项只核法律写出的两个事实，第二项再核有关规定。 -/
@[legal_model] def trainingBenefit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2015 49 "1"
       "失业人员参加就业培训的，按照有关规定享受政府培训补贴。"
     methods := [.literal]
     conclusion := "失业与实际参训共同限定本句对象，享受补贴还须按有关规定核实。"
     scopeNote := "只判断本句路径，不排除其他补贴，不计算金额或认定已经支付。"
     externalFacts := ["失业、参加就业培训、适用规定的其余条件是否满足。"] },
   fun unemployed attended rules =>
     let target := unemployed.and attended
     (target, target.and rules)⟩

theorem training_benefit_target_eq (u t r : FactStatus) :
    (trainingBenefit.expected u t r).1 = u.and t := by rfl

-- 其余补贴条件不满足，仍是失业参训人员。
example : trainingBenefit.expected established established negated = (established, negated) := by rfl

theorem unemployed_training_benefit_iff (u t r : FactStatus) :
    (trainingBenefit.expected u t r).2 = established ↔
      (u = established ∧ t = established) ∧ r = established := by
  simp only [trainingBenefit, and_eq_established_iff]

theorem training_rules_pending (u t : FactStatus) :
    trainingBenefit.expected u t undetermined = (established, undetermined) ↔
      u = established ∧ t = established := by
  cases u <;> cases t <;> decide

@[legal_model] def ruralTraining :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2015 50 "1"
       "地方各级人民政府采取有效措施，组织和引导进城就业的农村劳动者参加技能培训"
     methods := [.literal]
     conclusion := "农村劳动者进城就业是对象条件。另核地方政府是否以有效措施既组织又引导参训。"
     scopeNote := "只核组织引导部分，不以个人最终参加为前提，不判断对培训机构的鼓励措施。"
     externalFacts := ["地方政府、农村劳动者、进城就业、有效组织和有效引导技能培训。"] },
   fun localGov rural urban organize guide =>
     let target := rural.and urban
     (target, assess (localGov.and target) (organize.and guide))⟩

theorem rural_training_target_eq (a r u o g : FactStatus) :
    (ruralTraining.expected a r u o g).1 = r.and u := by rfl

-- 已引导但未组织时，若把组织列为对象条件，第一项会误为否定。
example : ruralTraining.expected established established established negated established =
    (established, negated) := by rfl

theorem rural_training_delivery_iff (a r u o g : FactStatus) :
    (ruralTraining.expected a r u o g).2 = established ↔
      (a = established ∧ r = established ∧ u = established) ∧ o = established ∧ g = established := by
  simp only [ruralTraining, assessed_iff, and_eq_established_iff]

/-- 组织引导已落实且对象参加就业培训，仍须独立查明其失业状态。 -/
theorem rural_training_subsidy_distinction (r u jobless : FactStatus) :
    (ruralTraining.expected established r u established established).2 = established ∧
    (trainingBenefit.expected jobless established established).2 = undetermined ↔
      r = established ∧ u = established ∧ jobless = undetermined := by
  cases r <;> cases u <;> cases jobless <;> decide

@[legal_model, legal_non_action] inductive SafetyInterest where
  | publicSafety | health | lifeAndProperty | otherCovered
  deriving DecidableEq

@[legal_model] def interests : LegalModel (List SafetyInterest) :=
  ⟨{ source := family.source .v2015 51 "1" "公共安全、人身健康、生命财产安全等"
     methods := [.literal]
     conclusion := "前三项逐项核实，等所及其他情形须有独立依据。"
     scopeNote := "只列涉及的利益，不从一般风险推定特殊工种。" },
   [.publicSafety, .health, .lifeAndProperty, .otherCovered]⟩

@[legal_model] def interestTerms : LegalModel.EnumerationMapping interests where
  entries := [("公共安全", [.publicSafety]), ("人身健康", [.health]),
              ("生命财产安全", [.lifeAndProperty]), ("等", [.otherCovered])]

@[legal_model] def certificateSystem :
    LegalModel (FactStatus → FactStatus → (SafetyInterest → FactStatus) → FactStatus) :=
  ⟨{ source := family.source .v2015 51 "1"
       "国家对从事涉及公共安全、人身健康、生命财产安全等特殊工种的劳动者，实行职业资格证书制度，具体办法由国务院规定。"
     methods := [.literal]
     conclusion := "劳动者从事该工种、属于特殊工种、涉及所列或另有依据的同类利益须并存。"
     scopeNote := "仅核制度对象。具体办法由国务院规定，不从本条直接推出某岗位无证不得上岗。"
     externalFacts := ["实际从事、特殊工种属性、所涉利益。其他情形范围不清填未定。"] },
   fun engaged special involves =>
     engaged.and (special.and (interests.expected.foldr (fun i acc => (involves i).or acc) negated))⟩

theorem certificate_system_scope (e s : FactStatus) (f : SafetyInterest → FactStatus) :
    certificateSystem.expected e s f = established ↔
      e = established ∧ s = established ∧ (f .publicSafety = established ∨
        f .health = established ∨ f .lifeAndProperty = established ∨ f .otherCovered = established) := by
  simp [certificateSystem, interests, and_eq_established_iff, anyEstablished]

theorem certificate_unlisted_interest (s : FactStatus) :
    certificateSystem.expected established established
      (fun i => if i = .otherCovered then s else negated) = s := by
  cases s <;> decide

example : certificateSystem.expected established undetermined (fun _ => established) =
    undetermined := by decide

-- 按原文顺序逐一核对主引和辅助引文的条款位置，防止判定结果不变时误引相邻条款。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [capacities.reading, fairProvision.reading, ethnicRights.reading, minorityCare.reading,
     carrierReview.reading, banBases.reading, workBar.reading, preparation.reading,
     trainingBenefit.reading, ruralTraining.reading, interests.reading, certificateSystem.reading].map
      (fun r => (loc r.source, r.supporting.map (fun s => loc s.source))) =
    [((26, "1"), []), ((26, "1"), []),
     ((28, "1"), [(28, "2")]), ((28, "2"), [(28, "1")]),
     ((30, "1"), [(30, "1")]), ((30, "1"), []), ((30, "1"), []),
     ((48, "1"), []), ((49, "1"), []), ((50, "1"), []),
     ((51, "1"), []), ((51, "1"), [])] := by rfl

end CnLaw.Semantics.EmploymentPromotion.FairAccess
