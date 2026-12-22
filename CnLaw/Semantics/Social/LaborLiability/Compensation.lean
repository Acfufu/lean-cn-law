import CnLaw.Kernel.Organization
import CnLaw.Semantics.Social.LaborContract.Editions

/-!
# 《中华人民共和国劳动合同法》改正、赔偿与连带赔偿
2012 年修正，2013-07-01 施行。第 81、86、89、90、91、94 条。
先查单个事由与其所致损害，再合并可替代事由。每次固定当事人、合同和争议事件。
主体关系未确认时不作责任判断。否定只排除所查依据，不计算数额或内部追偿。
-/

namespace CnLaw.Semantics.Social.LaborLiability.Compensation
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Social.LaborContract.Editions

/-- 同一事由的发生事实和该事由造成指定对象损害的事实，分别取证。 -/
@[legal_model] structure Incident where
  occurred : FactStatus
  caused : FactStatus

/-- 已否定事件却肯定其致损时，证据冲突，不能据此判断赔偿。 -/
@[legal_model] def Incident.claim (i : Incident) : FactStatus :=
  if i.occurred = .negated ∧ i.caused = .established then .undetermined
  else i.occurred.and i.caused

/-- 单项致损成立须两项均成立。单项被排除须有否定证据且无冲突。 -/
theorem labor_incident_evidence (i : Incident) :
    (i.claim = .established ↔ i.occurred = .established ∧ i.caused = .established) ∧
    (i.claim = .negated ↔ i.caused = .negated ∨
      (i.occurred = .negated ∧ i.caused = .undetermined)) := by
  obtain ⟨o,c⟩ := i
  cases o <;> cases c <;> decide

@[legal_auxiliary "三值析取的肯定与否定条件，供多个输出复用"]
private theorem eitherFact (a b : FactStatus) :
    (a.or b = .established ↔ a = .established ∨ b = .established) ∧
    (a.or b = .negated ↔ a = .negated ∧ b = .negated) := by
  cases a <;> cases b <;> decide

/-- 文本瑕疵的两种依据。 -/
@[legal_model, legal_non_action] inductive TextGround where
  | missingTerm | noDelivery
  deriving DecidableEq, Repr

@[legal_model] def textGrounds : LegalModel (List TextGround) :=
  ⟨{ source := laborContractFamily.source .amended2012 81 "1"
        "用人单位提供的劳动合同文本未载明本法规定的劳动合同必备条款或者用人单位未将劳动合同文本交付劳动者的"
     methods := [.literal]
     conclusion := "漏载必备条款与未交付是可分别成立的事由。"
     scopeNote := "限同一用人单位与劳动者的合同文本。" },
   [.missingTerm, .noDelivery]⟩

@[legal_model] def textWords : LegalModel.EnumerationMapping textGrounds :=
  { entries := [("用人单位提供的劳动合同文本未载明本法规定的劳动合同必备条款", [.missingTerm]),
                ("用人单位未将劳动合同文本交付劳动者", [.noDelivery])] }

@[legal_model] def textRemedies :
    LegalModel (FactStatus → (TextGround → Incident) → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 81 "1"
        "用人单位提供的劳动合同文本未载明本法规定的劳动合同必备条款或者用人单位未将劳动合同文本交付劳动者的，由劳动行政部门责令改正；给劳动者造成损害的，应当承担赔偿责任。"
     methods := [.literal]
     conclusion := "任一瑕疵即应由劳动行政部门责令改正。用人单位赔偿另查该瑕疵给劳动者造成的损害。"
     scopeNote := "两项输出依次为应责令改正、应赔偿，不判断有无实际下令。"
     externalFacts := ["用人单位与劳动者身份、各瑕疵及其所致损害。"] },
   fun parties f =>
     if parties = .established then
       ((f .missingTerm).occurred.or (f .noDelivery).occurred,
        (f .missingTerm).claim.or (f .noDelivery).claim)
     else (.undetermined, .undetermined)⟩

theorem labor_text_orders (f : TextGround → Incident) :
    ((textRemedies.expected .established f).1 = .established ↔
      ∃ g, (f g).occurred = .established) ∧
    ((textRemedies.expected .established f).1 = .negated ↔
      ∀ g, (f g).occurred = .negated) := by
  change ((f .missingTerm).occurred.or (f .noDelivery).occurred = _ ↔ _) ∧
    ((f .missingTerm).occurred.or (f .noDelivery).occurred = _ ↔ _)
  rw [(eitherFact _ _).1, (eitherFact _ _).2]
  exact ⟨⟨fun h => h.elim (fun a => ⟨.missingTerm,a⟩) (fun b => ⟨.noDelivery,b⟩),
    by rintro ⟨g,h⟩; cases g <;> simp [h]⟩,
    ⟨fun h g => by cases g; exact h.1; exact h.2, fun h => ⟨h _,h _⟩⟩⟩

theorem labor_text_damage (f : TextGround → Incident) :
    ((textRemedies.expected .established f).2 = .established ↔
      ∃ g, (f g).occurred = .established ∧ (f g).caused = .established) ∧
    ((textRemedies.expected .established f).2 = .negated ↔
      ∀ g, (f g).claim = .negated) := by
  change ((f .missingTerm).claim.or (f .noDelivery).claim = _ ↔ _) ∧
    ((f .missingTerm).claim.or (f .noDelivery).claim = _ ↔ _)
  rw [(eitherFact _ _).1, (eitherFact _ _).2,
    (labor_incident_evidence _).1, (labor_incident_evidence _).1]
  exact ⟨⟨fun h => h.elim (fun a => ⟨.missingTerm,a⟩) (fun b => ⟨.noDelivery,b⟩),
    by rintro ⟨g,h⟩; cases g; exact .inl h; exact .inr h⟩,
    ⟨fun h g => by cases g; exact h.1; exact h.2, fun h => ⟨h _,h _⟩⟩⟩

/-- 每次只查一方的过错，不由相对方过错反推本方无过错。 -/
@[legal_model] def invalidity : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 86 "1"
        "劳动合同依照本法第二十六条规定被确认无效，给对方造成损害的，有过错的一方应当承担赔偿责任。"
     methods := [.literal]
     conclusion := "依法确认无效、给对方造成损害和被查一方有过错缺一不可。"
     scopeNote := "无效确认与实际损害独立取证，不判过错比例。"
     externalFacts := ["双方身份、依转引规定确认无效、给对方造成的损害、被查一方过错。"] },
   fun parties confirmed injury fault =>
     if parties = .established then confirmed.and (injury.and fault) else .undetermined⟩

theorem labor_invalidity_fault (c i f : FactStatus) :
    (invalidity.expected .established c i f = .established ↔
      c = .established ∧ i = .established ∧ f = .established) ∧
    (invalidity.expected .established c i f = .negated ↔
      c = .negated ∨ i = .negated ∨ f = .negated) := by
  cases c <;> cases i <;> cases f <;> decide

/-- 合同结束的两类法定情形。 -/
@[legal_model, legal_non_action] inductive ExitGround where
  | rescission | termination
  deriving DecidableEq, Repr

@[legal_model] def certificateKinds : LegalModel (List ExitGround) :=
  ⟨{ source := laborContractFamily.source .amended2012 89 "1" "解除或者终止劳动合同"
     methods := [.literal]
     conclusion := "两类结束情形均涉及证明。"
     scopeNote := "不认定结束是否合法。" },
   [.rescission, .termination]⟩

@[legal_model] def certificateWords : LegalModel.EnumerationMapping certificateKinds :=
  { entries := [("解除", [.rescission]), ("终止", [.termination])] }

@[legal_model] def certificate : LegalModel
    (FactStatus → (ExitGround → FactStatus) → Incident → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 89 "1"
        "用人单位违反本法规定未向劳动者出具解除或者终止劳动合同的书面证明，由劳动行政部门责令改正；给劳动者造成损害的，应当承担赔偿责任。"
     methods := [.literal]
     conclusion := "解除或终止后违法未出具书面证明触发劳动行政部门责令改正，赔偿另须该遗漏致损。"
     scopeNote := "只查同一离职事件。未发生离职却认定违法漏开离职证明时，两项待核。"
     assumptions := ["同一结束事件同时确认为解除和终止时，责任待核。"]
     externalFacts := ["双方身份、解除、终止、违法未出具证明及其给劳动者造成的损害。"] },
   fun parties ended omission =>
     let exit := (ended .rescission).or (ended .termination)
     if parties ≠ .established ∨
        (ended .rescission = .established ∧ ended .termination = .established) ∨
        (exit = .negated ∧ omission.occurred = .established) then
       (.undetermined, .undetermined)
     else (exit.and omission.occurred, (Incident.mk (exit.and omission.occurred) omission.caused).claim)⟩

theorem labor_certificate_exit (e : ExitGround → FactStatus) (i : Incident)
    (h : e .rescission = .established ∨ e .termination = .established)
    (consistent : ¬ (e .rescission = .established ∧ e .termination = .established)) :
    certificate.expected .established e i = (i.occurred, i.claim) := by
  have he := (eitherFact _ _).1.mpr h
  simp [certificate, he, consistent, FactStatus.established_and]

theorem labor_certificate_before_exit (e : ExitGround → FactStatus)
    (h : ∀ g, e g = .negated) (d : FactStatus) :
    certificate.expected .established e ⟨.established,d⟩ = (.undetermined,.undetermined) := by
  simp only [certificate, h]
  rfl

/-- 离职事实待查时不能从漏开指控反推离职。 -/
theorem labor_certificate_unverified (e : ExitGround → FactStatus)
    (h : (e .rescission).or (e .termination) = .undetermined) (d : FactStatus) :
    certificate.expected .established e ⟨.established,d⟩ =
      (.undetermined, if d = .negated then .negated else .undetermined) := by
  have consistent : ¬ (e .rescission = .established ∧ e .termination = .established) := by
    rintro ⟨a,b⟩
    rw [a,b] at h
    contradiction
  cases d <;> simp only [certificate, h, consistent] <;> decide

/-- 漏开事实未获确认时，未离职或已排除漏开均阻断改正。致损证据与否定事实冲突时赔偿待核。 -/
theorem labor_certificate_omission (e : ExitGround → FactStatus) (o d : FactStatus)
    (consistent : ¬ (e .rescission = .established ∧ e .termination = .established))
    (h : o ≠ .established) :
    certificate.expected .established e ⟨o,d⟩ =
      let breach : FactStatus := if o = .negated ∨
          (e .rescission = .negated ∧ e .termination = .negated)
        then .negated else .undetermined
      (breach, if d = .negated ∨ (breach = .negated ∧ d = .undetermined)
               then .negated else .undetermined) := by
  simp only [certificate, consistent, h]
  cases o <;> first | contradiction | (cases e .rescission <;> cases e .termination <;> cases d <;> decide)

/-- 劳动者赔偿的依据类别，后两类限定为劳动合同约定。 -/
@[legal_model, legal_non_action] inductive WorkerGround where
  | unlawfulExit | secrecy | competition
  deriving DecidableEq, Repr

@[legal_model] def workerGrounds : LegalModel (List WorkerGround) :=
  ⟨{ source := laborContractFamily.source .amended2012 90 "1"
        "劳动者违反本法规定解除劳动合同，或者违反劳动合同中约定的保密义务或者竞业限制"
     methods := [.literal]
     conclusion := "违法解除独立于两种约定义务的违反。"
     scopeNote := "仅列赔偿事由，不由存在约定推定已经违反。" },
   [.unlawfulExit, .secrecy, .competition]⟩

@[legal_model] def workerWords : LegalModel.EnumerationMapping workerGrounds :=
  { entries := [("劳动者违反本法规定解除劳动合同", [.unlawfulExit]),
                ("保密义务", [.secrecy]), ("竞业限制", [.competition])] }

@[legal_model] def workerLoss : LegalModel (FactStatus → (WorkerGround → Incident) → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 90 "1"
        "劳动者违反本法规定解除劳动合同，或者违反劳动合同中约定的保密义务或者竞业限制，给用人单位造成损失的，应当承担赔偿责任。"
     methods := [.literal]
     conclusion := "先查每个事由及由它造成的用人单位损失，任一路成立即触发劳动者赔偿。"
     scopeNote := "不判断违约金。约定义务是否有效并被违反由外部逐项核定。"
     externalFacts := ["双方身份、违法解除、违反约定保密义务、违反约定竞业限制及各自所致损失。"] },
   fun parties f =>
     if parties = .established then
       (f .unlawfulExit).claim.or ((f .secrecy).claim.or (f .competition).claim)
     else .undetermined⟩

theorem labor_worker_matching_loss (f : WorkerGround → Incident) :
    (workerLoss.expected .established f = .established ↔
      ∃ g, (f g).occurred = .established ∧ (f g).caused = .established) ∧
    (workerLoss.expected .established f = .negated ↔ ∀ g, (f g).claim = .negated) := by
  change ((f .unlawfulExit).claim.or ((f .secrecy).claim.or (f .competition).claim) = _ ↔ _) ∧
    ((f .unlawfulExit).claim.or ((f .secrecy).claim.or (f .competition).claim) = _ ↔ _)
  simp only [(eitherFact _ _).1, (eitherFact _ _).2,
    (labor_incident_evidence _).1]
  constructor
  · constructor
    · rintro (a|b|c)
      · exact ⟨.unlawfulExit,a⟩
      · exact ⟨.secrecy,b⟩
      · exact ⟨.competition,c⟩
    · rintro ⟨g,h⟩
      cases g
      · exact .inl h
      · exact .inr (.inl h)
      · exact .inr (.inr h)
  · exact ⟨fun h g => by cases g; exact h.1; exact h.2.1; exact h.2.2,
      fun h => ⟨h _,h _,h _⟩⟩

/-- 已证违法解除未致损，保密义务违反待查，即使有指向后者的损失证据也不能拼接。 -/
theorem labor_worker_no_splicing (d : FactStatus) :
    workerLoss.expected .established (fun
      | .unlawfulExit => ⟨.established,.negated⟩
      | .secrecy => ⟨.undetermined,.established⟩
      | .competition => ⟨d,.negated⟩) = .undetermined := by
  cases d <;> rfl

@[legal_model] def priorExitKinds : LegalModel (List ExitGround) :=
  ⟨{ source := laborContractFamily.source .amended2012 91 "1" "尚未解除或者终止劳动合同"
     methods := [.literal]
     conclusion := "尚未同时修饰两种结束方式，任一发生均阻断原合同存续条件。"
     scopeNote := "在招用时点核查与受损单位的原合同。" },
   [.rescission, .termination]⟩

@[legal_model] def priorExitWords : LegalModel.EnumerationMapping priorExitKinds :=
  { entries := [("解除", [.rescission]), ("终止", [.termination])] }

/-- 先输出原合同尚未结束这一条件，再输出招用单位对原单位的连带赔偿责任。 -/
@[legal_model] def recruitment : LegalModel
    (FactStatus → (ExitGround → FactStatus) → Incident → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 91 "1"
        "用人单位招用与其他用人单位尚未解除或者终止劳动合同的劳动者，给其他用人单位造成损失的，应当承担连带赔偿责任。"
     methods := [.literal]
     conclusion := "招用时原合同既未解除也未终止，且招用造成该其他用人单位损失，才触发招用单位连带赔偿。"
     scopeNote := "存续分量只查两种结束方式。主体关系包括存在与另一用人单位订立的原合同。"
     assumptions := ["同一结束事件同时确认为解除和终止时，保留字面条件，责任待核。"]
     externalFacts := ["两单位和原合同身份、招用时解除及终止状态、招用及其给原单位造成的损失。"] },
   fun parties ended hire =>
     let live := ((ended .rescission).or (ended .termination)).not
     if parties = .established then
       (live, if (ended .rescission = .established ∧ ended .termination = .established) ∨
                 (hire.occurred = .negated ∧ hire.caused = .established) then .undetermined
              else live.and hire.claim)
     else (.undetermined, .undetermined)⟩

theorem labor_prior_contract (e : ExitGround → FactStatus) (i : Incident) :
    ((recruitment.expected .established e i).1 = .established ↔
      e .rescission = .negated ∧ e .termination = .negated) ∧
    ((recruitment.expected .established e i).1 = .negated ↔
      e .rescission = .established ∨ e .termination = .established) := by
  change (((e .rescission).or (e .termination)).not = _ ↔ _) ∧
    (((e .rescission).or (e .termination)).not = _ ↔ _)
  cases e .rescission <;> cases e .termination <;> decide

theorem labor_recruit_joint (e : ExitGround → FactStatus) (i : Incident) :
    (recruitment.expected .established e i).2 = .established ↔
      (e .rescission = .negated ∧ e .termination = .negated) ∧
      i.occurred = .established ∧ i.caused = .established := by
  obtain ⟨o,d⟩ := i
  simp only [recruitment, ite_true]
  cases e .rescission <;> cases e .termination <;> cases o <;> cases d <;> decide

theorem labor_recruit_exclusion (e : ExitGround → FactStatus) (i : Incident) :
    (recruitment.expected .established e i).2 = .negated ↔
      ¬ (e .rescission = .established ∧ e .termination = .established) ∧
      ¬ (i.occurred = .negated ∧ i.caused = .established) ∧
      (e .rescission = .established ∨ e .termination = .established ∨ i.claim = .negated) := by
  obtain ⟨o,d⟩ := i
  simp only [recruitment, ite_true]
  cases e .rescission <;> cases e .termination <;> cases o <;> cases d <;> decide

theorem labor_recruit_conflict (e : ExitGround → FactStatus) :
    (recruitment.expected .established e ⟨.negated,.established⟩).2 = .undetermined := by
  simp [recruitment]

/-- 相同的结束事实冲突不支持任何一条的最终责任结论。 -/
theorem labor_exit_conflict (i : Incident) :
    certificate.expected .established (fun _ => .established) i = (.undetermined,.undetermined) ∧
    recruitment.expected .established (fun _ => .established) i = (.negated,.undetermined) := by
  exact ⟨rfl,rfl⟩

/-- 连带赔偿的两个责任主体，按同一发包关系核定。 -/
@[legal_model, legal_non_action] inductive ContractorParty where
  | awardingOrganization | individualOperator
  deriving DecidableEq, Repr

@[legal_model] def jointParties : LegalModel (List ContractorParty) :=
  ⟨{ source := laborContractFamily.source .amended2012 94 "1" "发包的组织与个人承包经营者"
     methods := [.literal]
     conclusion := "两个主体共同列为连带赔偿义务人。"
     scopeNote := "仅指本次个人承包经营的双方。" },
   [.awardingOrganization, .individualOperator]⟩

@[legal_model] def jointWords : LegalModel.EnumerationMapping jointParties :=
  { entries := [("发包的组织", [.awardingOrganization]), ("个人承包经营者", [.individualOperator])] }

@[legal_model] def contracting : LegalModel
    ((ContractorParty → FactStatus) → Incident → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 94 "1"
        "个人承包经营违反本法规定招用劳动者，给劳动者造成损害的，发包的组织与个人承包经营者承担连带赔偿责任。"
     methods := [.literal]
     conclusion := "个人承包经营违法招用并致劳动者受损，发包组织与个人承包经营者承担连带赔偿。"
     scopeNote := "只判断该对主体，不要求发包组织另有招用行为。"
     externalFacts := ["同一劳动者所涉发包组织与个人承包经营者身份、违反本法招用及其所致损害。"] },
   fun role illegalHire =>
     if role .awardingOrganization = .established ∧ role .individualOperator = .established
     then illegalHire.claim else .undetermined⟩

theorem labor_contractor_joint (r : ContractorParty → FactStatus) (i : Incident) :
    (contracting.expected r i = .established ↔
      (∀ p, r p = .established) ∧ i.occurred = .established ∧ i.caused = .established) ∧
    (contracting.expected r i = .negated ↔ (∀ p, r p = .established) ∧ i.claim = .negated) := by
  have roles : (∀ p, r p = .established) ↔
      r .awardingOrganization = .established ∧ r .individualOperator = .established :=
    ⟨fun h => ⟨h _,h _⟩, fun h p => by cases p; exact h.1; exact h.2⟩
  rw [roles, ← (labor_incident_evidence i).1]
  by_cases h : r .awardingOrganization = .established ∧ r .individualOperator = .established <;>
    simp [contracting, h]

/-- 首个参数在各条分别指该条要求的主体关系。主体不符或不明均不输出免责。 -/
theorem labor_party_unresolved (p : FactStatus) (h : p ≠ .established)
    (t : TextGround → Incident) (w : WorkerGround → Incident) (e : ExitGround → FactStatus)
    (i : Incident) (c d f : FactStatus) :
    textRemedies.expected p t = (.undetermined,.undetermined) ∧
    invalidity.expected p c d f = .undetermined ∧
    certificate.expected p e i = (.undetermined,.undetermined) ∧
    workerLoss.expected p w = .undetermined ∧
    recruitment.expected p e i = (.undetermined,.undetermined) := by
  simp [textRemedies, invalidity, certificate, workerLoss, recruitment, h]

example : textRemedies.expected .established (fun
    | .missingTerm => ⟨.negated,.negated⟩
    | .noDelivery => ⟨.established,.undetermined⟩) = (.established,.undetermined) := by rfl

example : recruitment.expected .established (fun
    | .rescission => .undetermined
    | .termination => .established) ⟨.established,.established⟩ = (.negated,.negated) := by rfl

example :
    [textGrounds.reading, textRemedies.reading, invalidity.reading, certificateKinds.reading,
      certificate.reading, workerGrounds.reading, workerLoss.reading, priorExitKinds.reading,
      recruitment.reading, jointParties.reading, contracting.reading].map (fun r =>
        (r.source :: r.supporting.map (·.source)).map
          (fun s => (s.provision.article, s.provision.paragraph))) =
      [[(81,"1")], [(81,"1")], [(86,"1")], [(89,"1")], [(89,"1")], [(90,"1")],
       [(90,"1")], [(91,"1")], [(91,"1")], [(94,"1")], [(94,"1")]] := by rfl

end CnLaw.Semantics.Social.LaborLiability.Compensation
