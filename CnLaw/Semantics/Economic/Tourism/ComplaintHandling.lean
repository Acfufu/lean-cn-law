import CnLaw.Semantics.Economic.Tourism.ScenicEntry

/-!
# 《中华人民共和国旅游法》监督检查、投诉处置与纠纷解决
2018-10-26 第二次修正施行。https://lyfw.mct.gov.cn/site/special/details?id=1599

第87、88、91条分别查同一次检查、同一件职责外事项和同一件投诉。
第92至94条查同一旅游者与经营者纠纷。主体不符或未明时不作个案结论。
各项行为均按实际证据输入，未查清用未定。只核所列要件，不判处罚或程序效力。
-/
namespace CnLaw.Semantics.Tourism.ComplaintHandling
open CnLaw CnLaw.Organization

/-- 只有主体及适用场景均已确认时，才报告相应的要件判断。 -/
@[legal_model] def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 依法检查下，分别核对如实说明与提供文件资料的合并要求。 -/
@[legal_model] def cooperation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 87 "1"
       "对依法实施的监督检查，有关单位和个人应当配合，如实说明情况并提供文件、资料，"
     methods := [.literal]
     conclusion := "并字连接两项积极要求，只完成其中一项不足以满足两项。"
     scopeNote := "不评价拒绝、阻碍、隐瞒或检查是否合法。"
     externalFacts := ["有关单位或个人、依法实施检查、如实说明、提供文件资料。"] },
   fun concerned lawful truthful supplied =>
     withinScope (concerned.and lawful) (truthful.and supplied)⟩

theorem tourism_inspection_pair (a l t p : FactStatus) :
    (cooperation.expected a l t p = .established ↔
      a = .established ∧ l = .established ∧ t = .established ∧ p = .established) ∧
    (cooperation.expected a l t p = .negated ↔
      a = .established ∧ l = .established ∧ (t = .negated ∨ p = .negated)) := by
  cases a <;> cases l <;> cases t <;> cases p <;> decide

/-- 只查已进入职责外移交分支的两项行动，不从投诉本身推断违法。 -/
@[legal_model] def departmentalReferral :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 88 "1"
       "县级以上人民政府旅游主管部门和有关部门，在履行监督检查职责中或者在处理举报、投诉时，发现违反本法规定行为的，应当依法及时作出处理；对不属于本部门职责范围的事项，应当及时书面通知并移交有关部门查处。"
     methods := [.literal]
     conclusion := "职责外事项的书面通知与移交须兼备。"
     scopeNote := "限所列部门在所列场合发现旅游法违法行为。不推断尚未发现违法时能否移交。"
     externalFacts := ["部门及发现违法场景、事项在职责外、及时书面通知、及时移交有关部门查处。"] },
   fun departmentCase outside written transferred =>
     withinScope (departmentCase.and outside) (written.and transferred)⟩

theorem tourism_referral_pair (d o w t : FactStatus) :
    (departmentalReferral.expected d o w t = .established ↔
      d = .established ∧ o = .established ∧ w = .established ∧ t = .established) ∧
    (departmentalReferral.expected d o w t = .negated ↔
      d = .established ∧ o = .established ∧ (w = .negated ∨ t = .negated)) := by
  cases d <;> cases o <;> cases w <;> cases t <;> decide

/-- 接诉后，第一项查处置途径，第二项查连同告知在内的履行。 -/
@[legal_model] def complaint :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 91 "1"
       "受理机构接到投诉，应当及时进行处理或者移交有关部门处理，并告知投诉者。"
     methods := [.literal]
     conclusion := "两种处置途径择一即可，并告知投诉者适用于两种途径。"
     scopeNote := "不判断机构设立、具体时限或告知方式。"
     externalFacts := ["统一受理机构已接诉、及时处理、及时移交有关部门处理、告知投诉者。"] },
   fun received handled sent informed =>
     let route := handled.or sent
     (withinScope received route, withinScope received (route.and informed))⟩

theorem tourism_complaint_route (r h s i : FactStatus) :
    ((complaint.expected r h s i).1 = .established ↔
      r = .established ∧ (h = .established ∨ s = .established)) ∧
    ((complaint.expected r h s i).1 = .negated ↔
      r = .established ∧ h = .negated ∧ s = .negated) := by
  cases r <;> cases h <;> cases s <;> cases i <;> decide

theorem tourism_complaint_notice (r h s i : FactStatus) :
    ((complaint.expected r h s i).2 = .established ↔
      r = .established ∧ (h = .established ∨ s = .established) ∧ i = .established) ∧
    ((complaint.expected r h s i).2 = .negated ↔
      r = .established ∧ ((h = .negated ∧ s = .negated) ∨ i = .negated)) := by
  cases r <;> cases h <;> cases s <;> cases i <;> decide

/-- 移交已成，两个不同主体各自仍有独立的通知或告知要求。 -/
theorem tourism_transfer_not_enough (h : FactStatus) :
    departmentalReferral.expected .established .established .negated .established = .negated ∧
    complaint.expected .established h .established .undetermined =
      (.established, .undetermined) := by
  cases h <;> decide

/-- 仲裁途径只核条文明示的协议基础。 -/
@[legal_model] def arbitration : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 92 "1.3"
       "（三）根据与旅游经营者达成的仲裁协议提请仲裁机构仲裁；"
     supporting := [⟨ScenicEntry.family.source .v2018 92 "1"
       "旅游者与旅游经营者发生纠纷，可以通过下列途径解决：", .relatedProvision, "限定当事人和纠纷。"⟩]
     methods := [.literal]
     conclusion := "提请仲裁须查双方就该纠纷达成的仲裁协议。"
     scopeNote := "不判协议效力及仲裁机构是否受理。"
     externalFacts := ["旅游者与旅游经营者发生纠纷、达成涵盖该纠纷的仲裁协议。"] },
   withinScope⟩

theorem tourism_agreement_basis (d a : FactStatus) :
    (arbitration.expected d a = .established ↔ d = .established ∧ a = .established) ∧
    (arbitration.expected d a = .negated ↔ d = .established ∧ a = .negated) := by
  cases d <;> cases a <;> decide

/-- 第93条的调解主体类别。 -/
@[legal_model, legal_non_action] inductive Mediator where
  | consumerAssociation
  | complaintOffice
  | mediationBody
  deriving DecidableEq

@[legal_model] def mediators : LegalModel (List Mediator) :=
  ⟨{ source := ScenicEntry.family.source .v2018 93 "1"
       "消费者协会、旅游投诉受理机构和有关调解组织"
     methods := [.literal]
     conclusion := "分别列出可主持调解的主体类别。"
     scopeNote := "不推定具体机构具有资格。" },
   [.consumerAssociation, .complaintOffice, .mediationBody]⟩

@[legal_model] def mediatorTerms : LegalModel.EnumerationMapping mediators where
  entries := [("消费者协会", [.consumerAssociation]), ("旅游投诉受理机构", [.complaintOffice]),
    ("有关调解组织", [.mediationBody])]

/-- 由外部核定各类别的资格。接诉本身不能代替任何一方自愿。 -/
@[legal_model] def mediation :
    LegalModel ((Mediator → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 93 "1"
       "消费者协会、旅游投诉受理机构和有关调解组织在双方自愿的基础上，依法对旅游者与旅游经营者之间的纠纷进行调解。"
     methods := [.literal]
     conclusion := "任一所列主体均需双方自愿，分别核对两方意思。"
     scopeNote := "只查自愿基础，不代替其他依法调解条件。"
     externalFacts := ["同一主体分属各类别的证据、旅游者与经营者纠纷、旅游者自愿、经营者自愿。"] },
   fun evidence dispute tourist operator =>
     let qualified := (mediators.expected.map evidence).foldr FactStatus.or .negated
     withinScope (qualified.and dispute) (tourist.and operator)⟩

theorem tourism_voluntary_mediation (e : Mediator → FactStatus) (d t o : FactStatus) :
    let listed := e .consumerAssociation = .established ∨
      e .complaintOffice = .established ∨ e .mediationBody = .established
    (mediation.expected e d t o = .established ↔
      listed ∧ d = .established ∧ t = .established ∧ o = .established) ∧
    (mediation.expected e d t o = .negated ↔
      listed ∧ d = .established ∧ (t = .negated ∨ o = .negated)) := by
  have h (a b c : FactStatus) :
      a.or (b.or (c.or .negated)) = .established ↔
        a = .established ∨ b = .established ∨ c = .established := by
    cases a <;> cases b <;> cases c <;> decide
  simp only [mediation, mediators, List.map, List.foldr, withinScope,
    FactStatus.and_eq_established_iff, h]
  have hn (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  split <;> (try simp only [FactStatus.and_eq_established_iff, hn]) <;> grind

theorem tourism_handling_without_consent (s : FactStatus) :
    complaint.expected .established .established s .established = (.established, .established) ∧
    mediation.expected (fun k => FactStatus.ofBool (decide (k = .complaintOffice)))
      .established .established .negated =
      .negated := by
  cases s <;> decide

/-- 仅核推选的共同门槛，不裁断具体程序中的代理权限。 -/
@[legal_model] def representation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 94 "1"
       "旅游者与旅游经营者发生纠纷，旅游者一方人数众多并有共同请求的，可以推选代表人"
     methods := [.literal]
     conclusion := "旅游者一方人数众多与共同请求须同时具备，推选为可选。"
     scopeNote := "不量化人数众多，不判断代表人已获推选。"
     externalFacts := ["旅游者与经营者纠纷、旅游者一方人数众多、共同请求。"] },
   fun dispute many common => withinScope dispute (many.and common)⟩

theorem tourism_representative_conditions (d m c : FactStatus) :
    (representation.expected d m c = .established ↔
      d = .established ∧ m = .established ∧ c = .established) ∧
    (representation.expected d m c = .negated ↔
      d = .established ∧ (m = .negated ∨ c = .negated)) := by
  cases d <;> cases m <;> cases c <;> decide

/-- 推选条件齐备也不能补足仲裁协议，反向亦然。 -/
theorem tourism_representative_vs_agreement (a m c : FactStatus) :
    (representation.expected .established .established .established,
     arbitration.expected .established a) = (.established, a) ∧
    (arbitration.expected .established .established = .established ∧
      (representation.expected .established m c = .negated ↔
       m = .negated ∨ c = .negated)) := by
  cases a <;> cases m <;> cases c <;> decide

example :
    [cooperation.reading, departmentalReferral.reading, complaint.reading, arbitration.reading,
     mediators.reading, mediation.reading, representation.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [((87, "1"), []), ((88, "1"), []), ((91, "1"), []), ((92, "1.3"), [(92, "1")]),
     ((93, "1"), []), ((93, "1"), []), ((94, "1"), [])] := rfl

end CnLaw.Semantics.Tourism.ComplaintHandling
