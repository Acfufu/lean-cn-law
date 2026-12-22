import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国商业银行法》接管起点与终止事由（2015年修正，2015-10-01施行）

第64、66条分开核验接管权限与管理权起点。第69至72条区分程序条件、
实际发生的法律事件与清算组织职责。仅核对同一商业银行的同一事项。
主体资格未获确认时，个案结论未定。事实有争议时该项填未定。
未满足某项条件不代表免责。以下“监管机构”均指国务院银行业监督管理机构。
-/

namespace CnLaw.Semantics.CommercialBank.TakeoverAndExit

open CnLaw CnLaw.Organization
open FactStatus

/-- 核验接管的客观条件。可能发生危机本身需要证据。 -/
@[legal_model] def crisisTest : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 64 "1"
       "商业银行已经或者可能发生信用危机，严重影响存款人的利益时，国务院银行业监督管理机构可以对该银行实行接管。"
     methods := [.literal]
     conclusion := "已经发生和可能发生择一，两者都受严重影响存款人利益的限定。"
     scopeNote := "只查客观条件，不推断已决定接管。"
     externalFacts := ["信用危机已发生、可能发生及对存款人利益的严重影响分别核定。"] },
   fun actual possible serious => (actual.or possible).and serious⟩

@[legal_model] def takeoverPower :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := crisisTest.reading.source
     methods := [.literal]
     conclusion := "监管机构可以选择接管，条件成就不产生必须接管的结论。"
     scopeNote := "核对特定主体的权限。"
     externalFacts := ["行为人是否为监管机构且对象是否为商业银行。"] },
   fun parties actual possible serious =>
     if parties = established then crisisTest.expected actual possible serious else undetermined⟩

theorem bank_takeover_conditions (a p s : FactStatus) :
    let result := takeoverPower.expected established a p s
    (result = established ↔ (a = established ∨ p = established) ∧ s = established) ∧
    (result = negated ↔ (a = negated ∧ p = negated) ∨ s = negated) := by
  cases a <;> cases p <;> cases s <;> decide

theorem bank_takeover_wrong_parties (q a p s : FactStatus) (h : q ≠ established) :
    takeoverPower.expected q a p s = undetermined := by
  cases q <;> first | rfl | contradiction

/-- 观察日相对接管决定实施日的有符号日差。未核定实施日或日差时用 none。 -/
@[legal_model] def commencement : LegalModel (Option Int → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 66 "1"
       "接管自接管决定实施之日起开始。"
     methods := [.literal]
     conclusion := "实施当日即达到起点，作出决定日期不能代替实施日期。"
     scopeNote := "只问起点是否已到，不判断接管是否仍在继续。"
     externalFacts := ["核定同一接管决定的实施日与观察日之差。"] },
   fun offset => match offset with
     | none => undetermined
     | some d => if d < 0 then negated else established⟩

@[legal_model] def managementStart : LegalModel (FactStatus → Option Int → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 66 "2"
       "自接管开始之日起，由接管组织行使商业银行的经营管理权力。"
     supporting := [⟨commencement.reading.source, .relatedProvision, "以第一款确定开始日。"⟩]
     methods := [.literal, .systematic]
     conclusion := "接管组织行使该行经营管理权的起点与接管起点相同。"
     scopeNote := "不据此推断目前仍有权。"
     externalFacts := ["是否为该商业银行的接管组织。"] },
   fun org d => if org = established then commencement.expected d else undetermined⟩

theorem bank_takeover_day (d : Int) :
    (managementStart.expected established (some d) = established ↔ 0 ≤ d) ∧
    (managementStart.expected established (some d) = negated ↔ d ≤ -1) := by
  change ((if d < 0 then negated else established) = established ↔ _) ∧
    ((if d < 0 then negated else established) = negated ↔ _)
  split <;> simp <;> omega

theorem bank_takeover_missing (org : FactStatus) (d : Option Int) :
    managementStart.expected org none = undetermined ∧
    (org ≠ established → managementStart.expected org d = undetermined) := by
  cases org <;> simp [managementStart, commencement]

theorem bank_takeover_adjacent (org : FactStatus) :
    [-1, 0, 1].map (fun d => managementStart.expected org (some d)) =
      if org = established then [negated, established, established]
      else [undetermined, undetermined, undetermined] := by
  cases org <;> rfl

/-- 各项事实均指因该事由需要解散，单有合并意向等不足以认定。 -/
@[legal_model, legal_non_action] inductive Ground where
  | division | merger | charter
  deriving DecidableEq

@[legal_model] def grounds : LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 69 "1"
       "商业银行因分立、合并或者出现公司章程规定的解散事由需要解散的"
     methods := [.literal]
     conclusion := "列出三类申请事由。"
     scopeNote := "限本款申请程序。" },
   [.division, .merger, .charter]⟩

@[legal_model] def groundTerms : LegalModel.EnumerationMapping grounds :=
  { entries := [("分立", [.division]), ("合并", [.merger]), ("公司章程规定的解散事由", [.charter])] }

/-- 分别查申请义务、该路径的批准前提是否已满足。 -/
@[legal_model] def dissolution :
    LegalModel (FactStatus → (Ground → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 69 "1"
       "商业银行因分立、合并或者出现公司章程规定的解散事由需要解散的，应当向国务院银行业监督管理机构提出申请，并附解散的理由和支付存款的本金和利息等债务清偿计划。经国务院银行业监督管理机构批准后解散。"
     methods := [.literal]
     conclusion := "任一事由致需解散即须向监管机构申请并附理由及清偿计划。沿此路径解散还须事先获批。"
     scopeNote := "不判断材料是否已提交，不从批准推定实际解散。"
     externalFacts := ["商业银行资格、各项因果关系、监管机构事先批准。"] },
   fun bank need prior =>
     if bank = established then
       let duty := (grounds.expected.map need).foldr FactStatus.or negated
       (duty, duty.and prior)
     else (undetermined, undetermined)⟩

theorem bank_dissolution_application (need : Ground → FactStatus) (prior : FactStatus) :
    let result := dissolution.expected established need prior
    (result.1 = established ↔ ∃ g, need g = established) ∧
    (result.1 = negated ↔ ∀ g, need g = negated) ∧
    result.2 = result.1.and prior := by
  have hex : (∃ g, need g = established) ↔
      need .division = established ∨ need .merger = established ∨ need .charter = established := by
    constructor
    · rintro ⟨g, h⟩
      cases g <;> simp [h]
    · rintro (h | h | h)
      · exact ⟨.division, h⟩
      · exact ⟨.merger, h⟩
      · exact ⟨.charter, h⟩
  have hall : (∀ g, need g = negated) ↔
      need .division = negated ∧ need .merger = negated ∧ need .charter = negated :=
    ⟨fun h => ⟨h _, h _, h _⟩, fun h g => by cases g <;> simp [h]⟩
  simp only [hex, hall, dissolution, grounds, ite_true, List.map, List.foldr]
  cases need .division <;> cases need .merger <;> cases need .charter <;> decide

theorem bank_dissolution_unverified (q : FactStatus) (h : q ≠ established)
    (need : Ground → FactStatus) (prior : FactStatus) :
    dissolution.expected q need prior = (undetermined, undetermined) := by
  cases q <;> first | rfl | contradiction

example : dissolution.expected established (fun g =>
    if g = .merger then established else undetermined) negated = (established, negated) := by rfl

/-- 以下各项查实际事件发生后，指定主体的清算职责是否触发。 -/
@[legal_model] def dissolutionOversight : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 69 "2"
       "商业银行解散的，应当依法成立清算组，进行清算，按照清偿计划及时偿还存款本金和利息等债务。国务院银行业监督管理机构监督清算过程。"
     methods := [.literal]
     conclusion := "解散触发监管机构对清算过程的监督。"
     scopeNote := "只查监督职责，不核算清偿。"
     externalFacts := ["监管机构和商业银行身份、实际解散事实。"] },
   fun parties dissolved => if parties = established then dissolved else undetermined⟩

@[legal_model] def revocationGroup :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 70 "1"
       "商业银行因吊销经营许可证被撤销的，国务院银行业监督管理机构应当依法及时组织成立清算组，进行清算，按照清偿计划及时偿还存款本金和利息等债务。"
     methods := [.literal]
     conclusion := "监管机构依法及时组织成立清算组的义务要求银行被撤销且原因为吊销经营许可证。"
     scopeNote := "只查组织职责。吊证本身不推出银行被撤销。"
     externalFacts := ["双方资格、撤销事实、所查撤销依据是否为吊销经营许可证。"] },
   fun parties revoked basis =>
     if parties = established then revoked.and basis else undetermined⟩

theorem bank_exit_revocation (r b : FactStatus) :
    (revocationGroup.expected established r b = established ↔ r = established ∧ b = established) ∧
    (revocationGroup.expected established r b = negated ↔ r = negated ∨ b = negated) := by
  cases r <;> cases b <;> decide

/-- 分别核验本句宣告前提和实际宣告触发的法院组织职责。 -/
@[legal_model] def bankruptcy :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 71 "1"
       "商业银行不能支付到期债务，经国务院银行业监督管理机构同意，由人民法院依法宣告其破产。商业银行被宣告破产的，由人民法院组织国务院银行业监督管理机构等有关部门和有关人员成立清算组，进行清算。"
     methods := [.literal]
     conclusion := "不能支付到期债务和监管同意须并存。法院组织成立清算组取决于实际被宣告破产。"
     scopeNote := "前项只查本句两项条件，不推定法院必须宣告。后项不据程序材料反推宣告效力。"
     externalFacts := ["法院及商业银行身份、到期不能支付、监管同意、具有法律效力的破产宣告。"] },
   fun parties unpaid consent declared =>
     if parties = established then (unpaid.and consent, declared)
     else (undetermined, undetermined)⟩

theorem bank_exit_declaration (u c d : FactStatus) :
    let result := bankruptcy.expected established u c d
    (result.1 = established ↔ u = established ∧ c = established) ∧
    (result.1 = negated ↔ u = negated ∨ c = negated) ∧ result.2 = d := by
  cases u <;> cases c <;> cases d <;> decide

theorem bank_exit_other_parties (q x y z : FactStatus) (h : q ≠ established) :
    dissolutionOversight.expected q x = undetermined ∧
    revocationGroup.expected q x y = undetermined ∧
    bankruptcy.expected q x y z = (undetermined, undetermined) := by
  cases q <;> first | exact ⟨rfl, rfl, rfl⟩ | contradiction

/-- 终止原因按法律状态分类，不以申请、吊证或同意代替已生效的事件。 -/
@[legal_model, legal_non_action] inductive ExitCause where
  | dissolution | revocation | bankruptcy
  deriving DecidableEq

@[legal_model] def causes : LegalModel (List ExitCause) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 72 "1"
       "商业银行因解散、被撤销和被宣告破产而终止。"
     methods := [.literal]
     conclusion := "列出三类终止事由。"
     scopeNote := "限本条明列事件。" },
   [.dissolution, .revocation, .bankruptcy]⟩

@[legal_model] def causeTerms : LegalModel.EnumerationMapping causes :=
  { entries := [("解散", [.dissolution]), ("被撤销", [.revocation]), ("被宣告破产", [.bankruptcy])] }

@[legal_model] def exitBasis : LegalModel (FactStatus → (ExitCause → FactStatus) → FactStatus) :=
  ⟨{ source := causes.reading.source
     supporting := [
       ⟨dissolutionOversight.reading.source, .relatedProvision, "解散清算。"⟩,
       ⟨revocationGroup.reading.source, .relatedProvision, "因吊证被撤销后的清算。"⟩,
       ⟨bankruptcy.reading.source, .relatedProvision, "破产宣告后的清算。"⟩]
     methods := [.literal, .systematic]
     conclusion := "前三条分别规定清算路径，和字连接并列事由，任一发生即有终止依据。"
     scopeNote := "不确定法人消灭日期或注销手续。"
     externalFacts := ["商业银行资格和各项事件是否依法发生，效力争议填未定。"] },
   fun bank occurred =>
     if bank = established then (causes.expected.map occurred).foldr FactStatus.or negated
     else undetermined⟩

theorem bank_exit_alternatives (e : ExitCause → FactStatus) :
    let result := exitBasis.expected established e
    (result = established ↔ e .dissolution = established ∨ e .revocation = established ∨
      e .bankruptcy = established) ∧
    (result = negated ↔ e .dissolution = negated ∧ e .revocation = negated ∧
      e .bankruptcy = negated) := by
  simp only [exitBasis, causes, ite_true, List.map, List.foldr]
  cases e .dissolution <;> cases e .revocation <;> cases e .bankruptcy <;> decide

theorem bank_exit_unknown_bank (q : FactStatus) (h : q ≠ established) (e : ExitCause → FactStatus) :
    exitBasis.expected q e = undetermined := by
  cases q <;> first | rfl | contradiction

/-- 即使撤销依据未查明，也可区分终止事由与特定清算职责。 -/
theorem bank_exit_distinct_triggers (d r p b u c : FactStatus) :
    let e : ExitCause → FactStatus
      | .dissolution => d
      | .revocation => r
      | .bankruptcy => p
    (exitBasis.expected established e = established ↔
      dissolutionOversight.expected established d = established ∨ r = established ∨
        (bankruptcy.expected established u c p).2 = established) ∧
    revocationGroup.expected established r b = r.and b := by
  exact ⟨(bank_exit_alternatives _).1, rfl⟩

/-- 只变动实际宣告，同时核对法院职责和终止事由。 -/
theorem bank_exit_declaration_effect (d : FactStatus) :
    bankruptcy.expected established established established d = (established, d) ∧
    exitBasis.expected established (fun g => if g = .bankruptcy then d else negated) = d := by
  cases d <;> decide

/-- 仅有解散路径时，监管监督随实际解散触发，申请获批本身不能替代该事实。 -/
theorem bank_exit_dissolution_effect (d : FactStatus) :
    dissolutionOversight.expected established d = d ∧
    exitBasis.expected established (fun g => if g = .dissolution then d else negated) = d := by
  cases d <;> decide

example : exitBasis.expected established (fun g =>
    if g = .revocation then established else negated) = established ∧
    revocationGroup.expected established established undetermined = undetermined := by decide

-- 按条款顺序固定全部主引与辅引位置。
example :
    [crisisTest.reading, takeoverPower.reading, commencement.reading, managementStart.reading,
     grounds.reading, dissolution.reading, dissolutionOversight.reading, revocationGroup.reading,
     bankruptcy.reading, causes.reading, exitBasis.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((64, "1"), []), ((64, "1"), []), ((66, "1"), []), ((66, "2"), [(66, "1")]),
     ((69, "1"), []), ((69, "1"), []), ((69, "2"), []), ((70, "1"), []),
     ((71, "1"), []), ((72, "1"), []), ((72, "1"), [(69, "2"), (70, "1"), (71, "1")])] := by rfl

end CnLaw.Semantics.CommercialBank.TakeoverAndExit
