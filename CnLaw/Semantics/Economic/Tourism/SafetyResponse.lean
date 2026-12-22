import CnLaw.Semantics.Economic.Tourism.ScenicEntry
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国旅游法》第77至82条选款：旅游安全预防与应急救助

2018-10-26 第二次修正文本。先核公共监测与返程，再核经营者培训、告知和应急，
最后区分境外请求与受助后的个人费用。每次限同一主体、同一事项和同一核查时点。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html
-/

namespace CnLaw.Semantics.Tourism.SafetyResponse
open CnLaw CnLaw.Organization

/-- 主体或核查对象不符、未核或证据矛盾时不作个案结论。范围内的否定只针对所问条件。 -/
@[legal_model] def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 分别核实监测与评估是否把旅游安全作为重要内容。 -/
@[legal_model] def safetyReview : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 77 "2"
       "县级以上人民政府及其有关部门应当将旅游安全作为突发事件监测和评估的重要内容。"
     methods := [.literal]
     conclusion := "监测与评估并列，只有两处都作为重要内容才满足本款。"
     scopeNote := "限县级以上人民政府（含县级）及其有关部门，不推定机构层级或管辖。"
     externalFacts := ["主体符合本款范围、监测中的地位、评估中的地位。"] },
   fun subject monitoring assessment => withinScope subject (monitoring.and assessment)⟩

theorem tourism_review_both (s m a : FactStatus) :
    (safetyReview.expected s m a = .established ↔
      s = .established ∧ m = .established ∧ a = .established) ∧
    (safetyReview.expected s m a = .negated ↔
      s = .established ∧ (m = .negated ∨ a = .negated)) := by
  cases s <;> cases m <;> cases a <;> decide

/-- 只查拟协助返回的地点是否落在明文范围，出发地不另要求旅游者指定。 -/
@[legal_model] def returnDestination :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 78 "2"
       "突发事件发生后，当地人民政府及其有关部门和机构应当采取措施开展救援，并协助旅游者返回出发地或者旅游者指定的合理地点。"
     methods := [.literal]
     conclusion := "指定和合理共同限定后一类地点，两类地点可以重合。"
     scopeNote := "不据此决定谁选定最终地点或负担费用。"
     externalFacts := ["是否出发地、旅游者是否指定、地点是否合理。"] },
   fun origin chosen reasonable => origin.or (chosen.and reasonable)⟩

theorem tourism_return_routes (o c r : FactStatus) :
    (returnDestination.expected o c r = .established ↔
      o = .established ∨ (c = .established ∧ r = .established)) ∧
    (returnDestination.expected o c r = .negated ↔
      o = .negated ∧ (c = .negated ∨ r = .negated)) := by
  cases o <;> cases c <;> cases r <;> decide

/-- 输出救援和协助返程的共同触发状态，以及拟议地点同时符合要求的状态。 -/
@[legal_model] def localResponse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := returnDestination.reading.source
     methods := [.literal]
     conclusion := "发生突发事件即触发两项义务，地点未定不阻断救援或协助返程。"
     scopeNote := "限当地人民政府及其有关部门和机构。不核查实际履行。"
     externalFacts := ["当地履责主体、突发事件发生、同一拟议地点的出发地属性、指定与合理性。"] },
   fun localActor emergency origin chosen reasonable =>
     (withinScope localActor emergency,
      withinScope localActor (emergency.and (returnDestination.expected origin chosen reasonable)))⟩

theorem tourism_local_response_pair (s e o c r : FactStatus) :
    localResponse.expected s e o c r =
      if s = .established then (e, e.and (returnDestination.expected o c r))
      else (.undetermined, .undetermined) := by
  cases s <;> rfl

/-- 核对某一从业人员是否属于培训对象，以及该项义务触发后是否欠缺经常性培训。 -/
@[legal_model] def rescueTraining :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 79 "2"
       "旅游经营者应当对直接为旅游者提供服务的从业人员开展经常性应急救助技能培训"
     methods := [.literal]
     conclusion := "直接服务决定本句培训范围，已开展经常性培训只影响欠缺判断。"
     scopeNote := "限旅游经营者与其从业人员，不设培训次数门槛。"
     externalFacts := ["主体关系、是否直接服务旅游者、是否开展经常性应急救助技能培训。"] },
   fun relation direct trained =>
     (withinScope relation direct, withinScope relation (direct.and trained.not))⟩

theorem tourism_training_gap (s d t : FactStatus) :
    (rescueTraining.expected s d t).1 = (if s = .established then d else .undetermined) ∧
    ((rescueTraining.expected s d t).2 = .established ↔
      s = .established ∧ d = .established ∧ t = .negated) ∧
    ((rescueTraining.expected s d t).2 = .negated ↔
      s = .established ∧ (d = .negated ∨ t = .established)) := by
  cases s <;> cases d <;> cases t <;> decide

/-- 第80条统领句。逐次核查同一次表达，不在不同通知之间拼接时间、方式和内容。 -/
@[legal_model] def safetyNotice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 80 "1"
       "旅游经营者应当就旅游活动中的下列事项，以明示的方式事先向旅游者作出说明或者警示："
     methods := [.literal]
     conclusion := "说明或警示均须事先且明示，二者可以并存。"
     scopeNote := "限已核属本条的事项。单次不满足不能排除另有合格通知。"
     externalFacts := ["经营者、旅游者和事项在范围内，是否事先、明示、作出说明、作出警示。"] },
   fun scope prior explicit explained warned =>
     withinScope scope ((prior.and explicit).and (explained.or warned))⟩

theorem tourism_notice_requirements (p x a w : FactStatus) :
    (safetyNotice.expected .established p x a w = .established ↔
      (p = .established ∧ x = .established) ∧ (a = .established ∨ w = .established)) ∧
    (safetyNotice.expected .established p x a w = .negated ↔
      (p = .negated ∨ x = .negated) ∨ (a = .negated ∧ w = .negated)) := by
  cases p <;> cases x <;> cases a <;> cases w <;> decide

theorem tourism_notice_unverified (s p x a w : FactStatus) (h : s ≠ .established) :
    safetyNotice.expected s p x a w = .undetermined := by
  cases s <;> first | rfl | contradiction

/-- 第81条的共同事件条件，独立于谁是经营者、措施是否到位。 -/
@[legal_model] def responseEvent : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 81 "1"
       "突发事件或者旅游安全事故发生后，旅游经营者应当立即采取必要的救助和处置措施，依法履行报告义务，并对旅游者作出妥善安排。"
     methods := [.literal]
     conclusion := "两类事件任一已经发生即可，不要求同时认定。"
     scopeNote := "只判事件条件，事件性质须外部核定。"
     externalFacts := ["突发事件是否发生、旅游安全事故是否发生。"] },
   fun emergency accident => emergency.or accident⟩

theorem tourism_event_alternatives (e a : FactStatus) :
    (responseEvent.expected e a = .established ↔ e = .established ∨ a = .established) ∧
    (responseEvent.expected e a = .negated ↔ e = .negated ∧ a = .negated) := by
  cases e <;> cases a <;> decide

/-- 触发与三项履行缺口。缺口为否不单独证明已履行，也可能没有触发。 -/
@[legal_model] structure ResponseCheck where
  triggered : FactStatus
  immediateGap : FactStatus
  reportGap : FactStatus
  arrangementGap : FactStatus
  deriving DecidableEq

@[legal_model] def operatorResponse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      ResponseCheck) :=
  ⟨{ source := responseEvent.reading.source
     methods := [.literal]
     conclusion := "触发后分别核对立即采取必要救助和处置措施、依法报告和妥善安排，互不替代。"
     scopeNote := "报告是否依法另核，不把立即机械折算为报告时限。"
     externalFacts := ["旅游经营者身份、两类事件、立即救助和处置是否符合要求、依法报告、妥善安排。"] },
   fun subject emergency accident immediate reported arranged =>
     let event := responseEvent.expected emergency accident
     let gap := fun done => withinScope subject (event.and (FactStatus.not done))
     ⟨withinScope subject event, gap immediate, gap reported, gap arranged⟩⟩

theorem tourism_response_checks (s e a i r t : FactStatus) :
    operatorResponse.expected s e a i r t =
      if s = .established then
        let event := responseEvent.expected e a
        ⟨event, event.and i.not, event.and r.not, event.and t.not⟩
      else ⟨.undetermined, .undetermined, .undetermined, .undetermined⟩ := by
  cases s <;> rfl

/-- 只认定旅游安全事故且已排除突发事件时，两条的触发状态相异。 -/
theorem tourism_accident_split (o c q i r t : FactStatus) :
    (localResponse.expected .established .negated o c q).1 = .negated ∧
    operatorResponse.expected .established .negated .established i r t =
      ⟨.established, i.not, r.not, t.not⟩ := by
  constructor
  · rfl
  · cases i <;> cases r <;> cases t <;> rfl

/-- 第82条第二款，境外困境与特定请求是否在驻当地机构职责内分开核定。 -/
@[legal_model] def overseasRequest :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 82 "2"
       "中国出境旅游者在境外陷于困境时，有权请求我国驻当地机构在其职责范围内给予协助和保护。"
     methods := [.literal]
     conclusion := "核查向该机构请求特定协助和保护的依据，困境须发生在境外，请求内容限于职责范围。"
     scopeNote := "限中国出境旅游者与我国驻当地机构，不判实际获助或其他请求途径。"
     externalFacts := ["请求双方身份、是否在境外、是否陷于困境、所求协助和保护是否在职责内。"] },
   fun parties abroad distress competence =>
     withinScope parties ((abroad.and distress).and competence)⟩

theorem tourism_overseas_limits (s b d k : FactStatus) :
    (overseasRequest.expected s b d k = .established ↔
      s = .established ∧ b = .established ∧ d = .established ∧ k = .established) ∧
    (overseasRequest.expected s b d k = .negated ↔
      s = .established ∧ (b = .negated ∨ d = .negated ∨ k = .negated)) := by
  cases s <;> cases b <;> cases d <;> cases k <;> decide

/-- 逐笔查受助后的支付义务，不以已请求代替已受助。 -/
@[legal_model] def rescueExpense :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 82 "3"
       "旅游者接受相关组织或者机构的救助后，应当支付应由个人承担的费用。"
     methods := [.literal]
     conclusion := "实际受助和该笔费用归个人承担缺一不可，无须先证明曾经请求。"
     scopeNote := "不限境外，不定分摊标准、金额或支付期限。"
     externalFacts := ["旅游者及相关组织或机构身份、是否已接受救助、所核费用是否应由个人承担。"] },
   fun parties received personal => withinScope parties (received.and personal)⟩

theorem tourism_expense_conditions (s h p : FactStatus) :
    (rescueExpense.expected s h p = .established ↔
      s = .established ∧ h = .established ∧ p = .established) ∧
    (rescueExpense.expected s h p = .negated ↔
      s = .established ∧ (h = .negated ∨ p = .negated)) := by
  cases s <;> cases h <;> cases p <;> decide

theorem tourism_request_before_aid (p : FactStatus) :
    overseasRequest.expected .established .established .established .established = .established ∧
    rescueExpense.expected .established .negated p = .negated := by
  cases p <;> decide

example : (localResponse.expected .established .established .negated .established .undetermined) =
    (.established, .undetermined) := rfl

example : operatorResponse.expected .established .undetermined .established
    .established .negated .undetermined =
    ⟨.established, .negated, .established, .undetermined⟩ := rfl

-- 按正文顺序固定主引与辅引位置。共用原文的不同判断分别检查。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [safetyReview.reading, returnDestination.reading, localResponse.reading,
     rescueTraining.reading, safetyNotice.reading, responseEvent.reading,
     operatorResponse.reading, overseasRequest.reading, rescueExpense.reading].map
       (fun r => (pos r.source, r.supporting.map (fun x => pos x.source))) =
    [((77, "2"), []), ((78, "2"), []), ((78, "2"), []), ((79, "2"), []),
     ((80, "1"), []), ((81, "1"), []), ((81, "1"), []), ((82, "2"), []),
     ((82, "3"), [])] := rfl

end CnLaw.Semantics.Tourism.SafetyResponse
