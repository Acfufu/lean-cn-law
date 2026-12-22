import CnLaw.Semantics.Economic.Tourism.ScenicEntry

/-!
# 《中华人民共和国旅游法》第36至41条 · 团队陪同、导游与领队
2018-10-26 第二次修正并施行，沿用 ScenicEntry.family。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html
先核旅行社的陪同义务、个人申证资格和团队费用禁令，再核领队条件、委派与消费行为。
每次核对同一主体、同一事项。主体不符、身份未明或材料矛盾时，适用判断留待核实。
否定只排除所查条件，不推定免责。本专题不计算处罚，也不从申请资格推定持证。
-/
namespace CnLaw.Semantics.Tourism.GuideDispatch
open CnLaw CnLaw.Organization

/-- 第36条。分别核对组织出境团队、组织入境团队和接待入境团队。 -/
@[legal_model] def escortDuty :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 36 "1"
       "旅行社组织团队出境旅游或者组织、接待团队入境旅游，应当按照规定安排领队或者导游全程陪同。"
     methods := [.literal]
     conclusion := "组织出境团队或组织、接待入境团队任一成立，旅行社即须按规定安排全程陪同。"
     scopeNote := "只查义务触发，不决定应派哪类人员，也不推断已履行。"
     externalFacts := ["旅行社身份及各团队业务事实，接待出境团队本身不计入组织。"] },
   fun agency outbound inbound receive =>
     if agency = .established then outbound.or (inbound.or receive) else .undetermined⟩

theorem tour_escort_criteria (a o i r : FactStatus) :
    (escortDuty.expected a o i r = .established ↔
      a = .established ∧ (o = .established ∨ i = .established ∨ r = .established)) ∧
    (escortDuty.expected a o i r = .negated ↔
      a = .established ∧ o = .negated ∧ i = .negated ∧ r = .negated) := by
  cases a <;> cases o <;> cases i <;> cases r <;> decide

theorem tour_inbound_reception (o i : FactStatus) :
    escortDuty.expected .established o i .established = .established := by
  cases o <;> cases i <;> rfl

/-- 第37条。考试合格是两条申请途径的共同条件。 -/
@[legal_model] def guideApplication :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 37 "1"
       "参加导游资格考试成绩合格，与旅行社订立劳动合同或者在相关旅游行业组织注册的人员，可以申请取得导游证。"
     methods := [.literal]
     conclusion := "合同和注册互为替代，均不能替代考试合格。"
     scopeNote := "对同一自然人只查申请条件，不决定发证。"
     externalFacts := ["考试成绩、与旅行社的劳动合同和相关旅游行业组织注册情况。"] },
   fun pass contract registration => pass.and (contract.or registration)⟩

theorem guide_application_routes (p c r : FactStatus) :
    (guideApplication.expected p c r = .established ↔
      p = .established ∧ (c = .established ∨ r = .established)) ∧
    (guideApplication.expected p c r = .negated ↔
      p = .negated ∨ (c = .negated ∧ r = .negated)) := by
  cases p <;> cases c <;> cases r <;> decide

/-- 第38条第3款。依次输出要求垫付、向导游收费是否各自触及禁令。 -/
@[legal_model] def teamGuideFees :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 38 "3"
       "旅行社安排导游为团队旅游提供服务的，不得要求导游垫付或者向导游收取任何费用。"
     methods := [.literal]
     conclusion := "两项禁止共用团队服务安排这一前提，要求垫付不以实际支付为条件。"
     scopeNote := "不以临时聘用为前提，不处理劳动关系或应付导游的服务费。"
     externalFacts := ["旅行社与导游身份、团队服务安排、要求垫付、实际向导游收费。"] },
   fun parties team demand collect =>
     if parties = .established then (team.and demand, team.and collect)
     else (.undetermined, .undetermined)⟩

theorem team_guide_fee_tests (p t d c : FactStatus) :
    let result := teamGuideFees.expected p t d c
    (result.1 = .established ↔ p = .established ∧ t = .established ∧ d = .established) ∧
    (result.1 = .negated ↔ p = .established ∧ (t = .negated ∨ d = .negated)) ∧
    (result.2 = .established ↔ p = .established ∧ t = .established ∧ c = .established) ∧
    (result.2 = .negated ↔ p = .established ∧ (t = .negated ∨ c = .negated)) := by
  cases p <;> cases t <;> cases d <;> cases c <;> decide

theorem team_guide_advance_only (c : FactStatus) :
    teamGuideFees.expected .established .established .established c = (.established, c) := by
  cases c <;> rfl

/-- 第39条。最后两项只查同一委派社，不能拼接不同旅行社的许可与劳动合同。 -/
@[legal_model] structure LeaderFacts where
  guideCard : FactStatus
  education : FactStatus
  language : FactStatus
  experience : FactStatus
  outboundLicence : FactStatus
  employment : FactStatus

@[legal_model] def leaderConditions : LegalModel (LeaderFacts → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 39 "1"
       "从事领队业务，应当取得导游证，具有相应的学历、语言能力和旅游从业经历，并与委派其从事领队业务的取得出境旅游业务经营许可的旅行社订立劳动合同。"
     methods := [.literal]
     conclusion := "持证、三项相应条件及委派社的出境许可和与该社的劳动合同均须具备。"
     scopeNote := "只查特定委派关系下的要件。委派社未确定时其许可与合同均待核，委派本身另查。"
     externalFacts := ["持证、相应学历、语言能力、旅游从业经历及委派社许可和用工关系。"] },
   fun f => FactStatus.all [f.guideCard, f.education, f.language, f.experience,
     f.outboundLicence, f.employment]⟩

theorem tour_leader_requirements (f : LeaderFacts) :
    leaderConditions.expected f = .established ↔
      f.guideCard = .established ∧ f.education = .established ∧
      f.language = .established ∧ f.experience = .established ∧
      f.outboundLicence = .established ∧ f.employment = .established := by
  simp [leaderConditions, FactStatus.all_eq_established_iff]

theorem tour_leader_missing_condition (f : LeaderFacts) :
    leaderConditions.expected f = .negated ↔
      f.guideCard = .negated ∨ f.education = .negated ∨
      f.language = .negated ∨ f.experience = .negated ∨
      f.outboundLicence = .negated ∨ f.employment = .negated := by
  have step (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp [leaderConditions, FactStatus.all, step]

/-- 注册足以补足申证路径，却不能代替与委派社订立劳动合同。 -/
theorem guide_registration_not_leader_contract (f : LeaderFacts) :
    guideApplication.expected .established .negated .established = .established ∧
    leaderConditions.expected {f with employment := .negated} = .negated := by
  exact ⟨rfl, (tour_leader_missing_condition _).2 (by simp)⟩

theorem tour_leader_agency_pair (licence contract : FactStatus) :
    leaderConditions.expected ⟨.established, .established, .established, .established,
      licence, contract⟩ = licence.and contract := by
  cases licence <;> cases contract <;> rfl

/-- 第40条。分别问有无未经委派的服务、有无私自承揽。承揽可以先于实际服务。 -/
@[legal_model] def guideDispatch :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 40 "1"
       "导游和领队为旅游者提供服务必须接受旅行社委派，不得私自承揽导游和领队业务。"
     methods := [.literal]
     conclusion := "实际服务须接受委派，私自承揽禁令不以已开始服务为条件。"
     scopeNote := "第一项核对指定服务，第二项独立查该人员在所查期间的私自承揽行为。"
     externalFacts := ["导游或领队身份、为旅游者服务、接受该服务的旅行社委派、私自承揽业务。"] },
   fun role serving assigned privateJob =>
     if role = .established then (serving.and assigned.not, privateJob)
     else (.undetermined, .undetermined)⟩

theorem tour_dispatch_tests (r s a p : FactStatus) :
    let result := guideDispatch.expected r s a p
    (result.1 = .established ↔ r = .established ∧ s = .established ∧ a = .negated) ∧
    (result.1 = .negated ↔ r = .established ∧ (s = .negated ∨ a = .established)) ∧
    (result.2 = .established ↔ r = .established ∧ p = .established) ∧
    (result.2 = .negated ↔ r = .established ∧ p = .negated) := by
  cases r <;> cases s <;> cases a <;> cases p <;> decide

theorem tour_private_before_service (a : FactStatus) :
    guideDispatch.expected .established .negated a .established = (.negated, .established) := rfl

/-- 第41条第2款末项。按消费对象分别核对方式，避免将购物事实归给另付费项目。 -/
@[legal_model, legal_non_action] inductive PurchaseTarget where
  | shopping
  | extraProject
  deriving DecidableEq

@[legal_model] def purchaseTargets : LegalModel (List PurchaseTarget) :=
  ⟨{ source := ScenicEntry.family.source .v2018 41 "2"
       "不得诱导、欺骗、强迫或者变相强迫旅游者购物或者参加另行付费旅游项目。"
     methods := [.literal]
     conclusion := "购物和参加另行付费旅游项目分别受保护。"
     scopeNote := "限本款最后一项禁令的消费对象。" },
   [.shopping, .extraProject]⟩

@[legal_model] def purchaseTerms : LegalModel.EnumerationMapping purchaseTargets where
  entries := [("购物", [.shopping]), ("参加另行付费旅游项目", [.extraProject])]

/-- 消费行为的方式分类，同一事实可以符合多个类别。 -/
@[legal_model, legal_non_action] inductive PressureMode where
  | inducement | deception | coercion | indirectCoercion
  deriving DecidableEq

@[legal_model] def pressureModes : LegalModel (List PressureMode) :=
  ⟨{ source := purchaseTargets.reading.source
     methods := [.literal]
     conclusion := "四种方式对两类消费对象都适用，变相强迫单独核实。"
     scopeNote := "分类只供本项核对，不推定各种方式互斥。" },
   [.inducement, .deception, .coercion, .indirectCoercion]⟩

@[legal_model] def pressureTerms : LegalModel.EnumerationMapping pressureModes where
  entries := [("诱导", [.inducement]), ("欺骗", [.deception]),
    ("强迫", [.coercion]), ("变相强迫", [.indirectCoercion])]

@[legal_model] def purchasePressure :
    LegalModel (FactStatus → (PurchaseTarget → PressureMode → FactStatus) → PurchaseTarget → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 41 "2"
       "导游和领队应当严格执行旅游行程安排，不得擅自变更旅游行程或者中止服务活动，不得向旅游者索取小费，不得诱导、欺骗、强迫或者变相强迫旅游者购物或者参加另行付费旅游项目。"
     methods := [.literal]
     conclusion := "对同一消费对象，任一禁止方式成立即触及本项，未要求消费成交。"
     scopeNote := "仅判断末项，行程执行、变更、中止及索取小费另查。"
     externalFacts := ["导游或领队身份及针对旅游者各消费对象的四种行为事实。"] },
   fun role evidence target =>
     let f := evidence target
     if role = .established then
       ((f .inducement).or (f .deception)).or ((f .coercion).or (f .indirectCoercion))
     else .undetermined⟩

theorem tour_pressure_criteria (r : FactStatus) (e : PurchaseTarget → PressureMode → FactStatus)
    (t : PurchaseTarget) :
    let f := e t
    (purchasePressure.expected r e t = .established ↔ r = .established ∧
      (f .inducement = .established ∨ f .deception = .established ∨
       f .coercion = .established ∨ f .indirectCoercion = .established)) ∧
    (purchasePressure.expected r e t = .negated ↔ r = .established ∧
      f .inducement = .negated ∧ f .deception = .negated ∧
      f .coercion = .negated ∧ f .indirectCoercion = .negated) := by
  have step (a b : FactStatus) : a.or b = .established ↔
      a = .established ∨ b = .established := by cases a <;> cases b <;> decide
  cases r <;> simp [purchasePressure, step, FactStatus.or_eq_negated_iff, or_assoc, and_assoc]

theorem tour_indirect_coercion (e : PurchaseTarget → PressureMode → FactStatus) (t : PurchaseTarget)
    (h : e t .indirectCoercion = .established) :
    purchasePressure.expected .established e t = .established :=
  (tour_pressure_criteria _ _ _).1.mpr ⟨rfl, Or.inr (Or.inr (Or.inr h))⟩

/-- 两类对象逐一可查，每类都核四种方式。任一组合成立即有一项触及禁令。 -/
theorem tour_purchase_matrix (e : PurchaseTarget → PressureMode → FactStatus) :
    (∃ t ∈ purchaseTargets.expected,
      purchasePressure.expected .established e t = .established) ↔
    ∃ t : PurchaseTarget, ∃ m ∈ pressureModes.expected, e t m = .established := by
  have covers (t : PurchaseTarget) : t ∈ purchaseTargets.expected := by cases t <;> decide
  simp only [covers, true_and, (tour_pressure_criteria _ _ _).1]
  simp [pressureModes]

example :
    let e : PurchaseTarget → PressureMode → FactStatus
      | .shopping, .indirectCoercion => .undetermined
      | .extraProject, .deception => .established
      | _, _ => .negated
    (purchasePressure.expected .established e .shopping,
     purchasePressure.expected .established e .extraProject) =
      (.undetermined, .established) := rfl

-- 按原文顺序锁定每个模型的条款及全部辅助依据的位置。
example :
    let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    let locations := fun r : Interpretation.Reading LawSource.SourceText =>
      (pos r.source, r.supporting.map fun s => pos s.source)
    [locations escortDuty.reading, locations guideApplication.reading,
     locations teamGuideFees.reading, locations leaderConditions.reading,
     locations guideDispatch.reading, locations purchaseTargets.reading,
     locations pressureModes.reading, locations purchasePressure.reading] =
    [((36, "1"), []), ((37, "1"), []), ((38, "3"), []), ((39, "1"), []),
     ((40, "1"), []), ((41, "2"), []), ((41, "2"), []), ((41, "2"), [])] := rfl

end CnLaw.Semantics.Tourism.GuideDispatch
