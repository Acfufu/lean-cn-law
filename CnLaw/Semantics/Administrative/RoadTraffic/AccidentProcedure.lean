import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 道路交通安全法实施条例第五章（2017-10-07 修订）
https://xzfg.moj.gov.cn/front/law/detail?LawID=75

同一事故、当事人和程序阶段内核对各项条件。外部事实由调用者核定。
成立只说明所列条件满足，待核不视为否定。程序期限使用已依法计算的非负日数。
-/

namespace CnLaw.Semantics.Administrative.RoadTraffic.AccidentProcedure
open CnLaw CnLaw.Organization

@[legal_model] def signedExit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 86, "1"⟩
                 quotation := "机动车与机动车、机动车与非机动车在道路上发生未造成人身伤亡的交通事故，当事人对事实及成因无争议的，在记录交通事故的时间、地点、对方当事人的姓名和联系方式、机动车牌号、驾驶证号、保险凭证号、碰撞部位，并共同签名后，撤离现场，自行协商损害赔偿事宜。当事人对交通事故事实及成因有争议的，应当迅速报警。" }
     methods := [.literal]
     conclusion := "机动车相互或与非机动车在道路上发生事故，无伤亡且事实及成因无争议时，须记录所列信息并共同签名后再撤离协商。"
     scopeNote := "核对撤离协商前提。八项指时间、地点、对方姓名、联系方式、机动车牌号、驾驶证号、保险凭证号及碰撞部位。"
     externalFacts := ["道路及当事人组合、伤亡、事实或成因争议、八项齐备、共同签名。"] },
   fun coveredRoadPair casualty dispute eightRecorded jointlySigned =>
     (((coveredRoadPair.and casualty.not).and dispute.not).and eightRecorded).and jointlySigned⟩

theorem signed_exit_iff (a b c d e : FactStatus) :
    (signedExit.expected a b c d e = .established ↔
      a = .established ∧ b = .negated ∧ c = .negated ∧ d = .established ∧ e = .established) ∧
    (signedExit.expected a b c d e = .negated ↔
      a = .negated ∨ b = .established ∨ c = .established ∨ d = .negated ∨ e = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide

@[legal_model] def clearBeforeTalks :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 87, "1"⟩
                 quotation := "非机动车与非机动车或者行人在道路上发生交通事故，未造成人身伤亡，且基本事实及成因清楚的，当事人应当先撤离现场，再自行协商处理损害赔偿事宜。当事人对交通事故事实及成因有争议的，应当迅速报警。" }
     methods := [.literal]
     conclusion := "非机动车相互或与行人在道路上发生事故，无伤亡且基本事实及成因清楚时，先撤离再协商。"
     scopeNote := "不套用第86条签名条件。发生争议时的报警另查。"
     externalFacts := ["道路及当事人组合、伤亡、基本事实及成因是否清楚。"] },
   fun coveredRoadPair casualty basicFactsAndCauseClear =>
     (coveredRoadPair.and casualty.not).and basicFactsAndCauseClear⟩

theorem clear_before_talks_iff (a b c : FactStatus) :
    (clearBeforeTalks.expected a b c = .established ↔
      a = .established ∧ b = .negated ∧ c = .established) ∧
    (clearBeforeTalks.expected a b c = .negated ↔
      a = .negated ∨ b = .established ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model] def moveWithoutLeaving :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 88, "1"⟩
                 quotation := "机动车发生交通事故，造成道路、供电、通讯等设施损毁的，驾驶人应当报警等候处理，不得驶离。机动车可以移动的，应当将机动车移至不妨碍交通的地点。公安机关交通管理部门应当将事故有关情况通知有关部门。" }
     methods := [.literal]
     conclusion := "机动车损毁设施触发报警等候与不得驶离义务；可移动时另触发移车避阻义务。五个分量依次核对基础义务、移车义务，以及未报警等候、驶离现场、未移车避阻三项未履行状态。"
     scopeNote := "区分义务触发与未履行状态，并分别核对移车避阻与驶离现场；不可移动时仅保留报警等候与不得驶离义务，不触发移车避阻义务；交管部门通知有关部门另查。"
     externalFacts := ["机动车事故、设施损毁、机动车可移动、已报警等候处理、已移至不妨碍交通地点、驶离现场。"] },
   fun motorCrash facilityDamage movable waitingAfterReport movedClear leftScene =>
     let baseDuty := motorCrash.and facilityDamage
     let moveDuty := baseDuty.and movable
     (baseDuty, moveDuty, baseDuty.and waitingAfterReport.not,
       baseDuty.and leftScene, moveDuty.and movedClear.not)⟩

theorem move_without_leaving_iff (m f mv w mc l : FactStatus) :
    let out := moveWithoutLeaving.expected m f mv w mc l
    (out.1 = .established ↔ m = .established ∧ f = .established) ∧
    (out.1 = .negated ↔ m = .negated ∨ f = .negated) ∧
    (out.2.1 = .established ↔ m = .established ∧ f = .established ∧ mv = .established) ∧
    (out.2.1 = .negated ↔ m = .negated ∨ f = .negated ∨ mv = .negated) ∧
    (out.2.2.1 = .established ↔ m = .established ∧ f = .established ∧ w = .negated) ∧
    (out.2.2.1 = .negated ↔ m = .negated ∨ f = .negated ∨ w = .established) ∧
    (out.2.2.2.1 = .established ↔ m = .established ∧ f = .established ∧ l = .established) ∧
    (out.2.2.2.1 = .negated ↔ m = .negated ∨ f = .negated ∨ l = .negated) ∧
    (out.2.2.2.2 = .established ↔
      m = .established ∧ f = .established ∧ mv = .established ∧ mc = .negated) ∧
    (out.2.2.2.2 = .negated ↔
      m = .negated ∨ f = .negated ∨ mv = .negated ∨ mc = .established) := by
  dsimp [moveWithoutLeaving]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · cases m <;> cases f <;> decide
  · cases m <;> cases f <;> decide
  · cases m <;> cases f <;> cases mv <;> decide
  · cases m <;> cases f <;> cases mv <;> decide
  · cases m <;> cases f <;> cases w <;> decide
  · cases m <;> cases f <;> cases w <;> decide
  · cases m <;> cases f <;> cases l <;> decide
  · cases m <;> cases f <;> cases l <;> decide
  · cases m <;> cases f <;> cases mv <;> cases mc <;> decide
  · cases m <;> cases f <;> cases mv <;> cases mc <;> decide

theorem facility_damage_distinctions :
    moveWithoutLeaving.expected .established .established .established .established .established .negated =
      (.established, .established, .negated, .negated, .negated) ∧
    moveWithoutLeaving.expected .established .established .established .negated .negated .established =
      (.established, .established, .established, .established, .established) ∧
    moveWithoutLeaving.expected .established .negated .established .negated .negated .established =
      (.negated, .negated, .negated, .negated, .negated) ∧
    moveWithoutLeaving.expected .established .established .established .established .established .established =
      (.established, .established, .negated, .established, .negated) ∧
    moveWithoutLeaving.expected .established .established .established .established .negated .negated =
      (.established, .established, .negated, .negated, .established) ∧
    moveWithoutLeaving.expected .established .established .negated .negated .negated .established =
      (.established, .negated, .established, .established, .negated) := by decide

@[legal_model] def orderClearance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 89, "1"⟩
                 quotation := "公安机关交通管理部门或者交通警察接到交通事故报警，应当及时赶赴现场，对未造成人身伤亡，事实清楚，并且机动车可以移动的，应当在记录事故情况后责令当事人撤离现场，恢复交通。对拒不撤离现场的，予以强制撤离。" }
     methods := [.literal]
     conclusion := "在接报处置现场，无伤亡、事实清楚且机动车可以移动时，记录事故情况后应责令撤离并恢复交通。"
     scopeNote := "仅核对发出撤离命令的前提。强制撤离还要查拒不撤离。"
     externalFacts := ["伤亡、事实清楚、机动车可移动、已完成记录。"] },
   fun casualty factsClear motorMovable recorded =>
     ((casualty.not.and factsClear).and motorMovable).and recorded⟩

theorem order_clearance_iff (a b c d : FactStatus) :
    (orderClearance.expected a b c d = .established ↔
      a = .negated ∧ b = .established ∧ c = .established ∧ d = .established) ∧
    (orderClearance.expected a b c d = .negated ↔
      a = .established ∨ b = .negated ∨ c = .negated ∨ d = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

@[legal_model] def onSiteMediation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 89, "2"⟩
                 quotation := "对属于前款规定情况的道路交通事故，交通警察可以适用简易程序处理，并当场出具事故认定书。当事人共同请求调解的，交通警察可以当场对损害赔偿争议进行调解。" }
     methods := [.literal]
     conclusion := "符合前款事故情形且当事人共同请求时，交警可以当场调解损害赔偿争议。"
     scopeNote := "核对当场调解权限，不把普通书面申请期间移入该分支。"
     externalFacts := ["伤亡、事实清楚、机动车可移动、共同请求。"] },
   fun casualty factsClear motorMovable jointRequest =>
     ((casualty.not.and factsClear).and motorMovable).and jointRequest⟩

theorem on_site_mediation_iff (a b c d : FactStatus) :
    (onSiteMediation.expected a b c d = .established ↔
      a = .negated ∧ b = .established ∧ c = .established ∧ d = .established) ∧
    (onSiteMediation.expected a b c d = .negated ↔
      a = .established ∨ b = .negated ∨ c = .negated ∨ d = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

@[legal_model] def insurerNotice :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 90, "1"⟩
                 quotation := "投保机动车第三者责任强制保险的机动车发生交通事故，因抢救受伤人员需要保险公司支付抢救费用的，由公安机关交通管理部门通知保险公司。" }
     methods := [.literal]
     conclusion := "投保机动车发生事故且抢救需要保险公司支付费用时，交管部门通知保险公司。"
     scopeNote := "只核对通知条件，不计算赔付金额。"
     externalFacts := ["已投保交强险、需保险公司支付抢救费用。"] },
   fun insured needsPayment => insured.and needsPayment⟩

theorem insurer_notice_iff (a b : FactStatus) :
    (insurerNotice.expected a b = .established ↔ a = .established ∧ b = .established) ∧
    (insurerNotice.expected a b = .negated ↔ a = .negated ∨ b = .negated) := by
  cases a <;> cases b <;> decide

@[legal_model] def fundNoticeBreach :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 90, "2"⟩
                 quotation := "抢救受伤人员需要道路交通事故救助基金垫付费用的，由公安机关交通管理部门通知道路交通事故社会救助基金管理机构。" }
     methods := [.literal]
     conclusion := "抢救需要基金垫付费用却未通知基金管理机构时，交管部门通知义务未履行。"
     scopeNote := "仅核对通知义务未履行，需要垫付由外部核定。保险通知和基金通知可以并存。"
     externalFacts := ["抢救需基金垫付、已通知基金管理机构。"] },
   fun needsAdvance notified => needsAdvance.and notified.not⟩

theorem notices_can_coexist (a b : FactStatus) :
    (fundNoticeBreach.expected a b = .established ↔ a = .established ∧ b = .negated) ∧
    (fundNoticeBreach.expected a b = .negated ↔ a = .negated ∨ b = .established) ∧
    insurerNotice.expected .established .established = .established ∧
    fundNoticeBreach.expected .established .negated = .established := by
  cases a <;> cases b <;> decide

@[legal_model] def assessmentBasis :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 91, "1"⟩
                 quotation := "公安机关交通管理部门应当根据交通事故当事人的行为对发生交通事故所起的作用以及过错的严重程度，确定当事人的责任。" }
     methods := [.literal]
     conclusion := "交管部门确定事故责任须同时考虑行为对事故的作用及过错严重程度。"
     scopeNote := "只核对两项依据，不推算赔偿比例。"
     externalFacts := ["已考虑行为作用、已考虑过错严重程度。"] },
   fun roleConsidered faultSeverityConsidered =>
     roleConsidered.and faultSeverityConsidered⟩

theorem assessment_basis_iff (a b : FactStatus) :
    (assessmentBasis.expected a b = .established ↔
      a = .established ∧ b = .established) ∧
    (assessmentBasis.expected a b = .negated ↔
      a = .negated ∨ b = .negated) := by
  cases a <;> cases b <;> decide

@[legal_model] def flightLiability :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 92, "1"⟩
                 quotation := "发生交通事故后当事人逃逸的，逃逸的当事人承担全部责任。但是，有证据证明对方当事人也有过错的，可以减轻责任。" }
     methods := [.literal]
     conclusion := "逃逸触发全部责任规则。有证据证明对方也有过错时，可以减轻。"
     scopeNote := "依次输出全部责任的基础条件与减责裁量入口，不自动减责。"
     externalFacts := ["逃逸、对方过错已证明。"] },
   fun fled otherFaultProved => (fled, fled.and otherFaultProved)⟩

theorem reduction_discretion (f p : FactStatus) :
    (flightLiability.expected f p).1 = f ∧
    ((flightLiability.expected f p).2 = .established ↔
      f = .established ∧ p = .established) ∧
    ((flightLiability.expected f p).2 = .negated ↔ f = .negated ∨ p = .negated) ∧
    (flightLiability.expected .established .undetermined).2 = .undetermined := by
  cases f <;> cases p <;> decide

@[legal_model] def tampering :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 92, "2"⟩
                 quotation := "当事人故意破坏、伪造现场、毁灭证据的，承担全部责任。" }
     methods := [.literal]
     conclusion := "故意破坏现场、伪造现场或毁灭证据中的任一情形触发全责。"
     scopeNote := "故意针对已核定的相应行为。不在此决定与逃逸减责分支竞合的结果。"
     externalFacts := ["相应行为的故意、破坏现场、伪造现场、毁灭证据。"] },
   fun deliberate destroyed fabricated evidenceLost =>
     deliberate.and ((destroyed.or fabricated).or evidenceLost)⟩

theorem tampering_iff (d a b c : FactStatus) :
    (tampering.expected d a b c = .established ↔
      d = .established ∧ (a = .established ∨ b = .established ∨ c = .established)) ∧
    (tampering.expected d a b c = .negated ↔
      d = .negated ∨ (a = .negated ∧ b = .negated ∧ c = .negated)) := by
  cases d <;> cases a <;> cases b <;> cases c <;> decide

@[legal_model] def findingLate :
    LegalModel (FactStatus → Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 93, "1"⟩
                 quotation := "公安机关交通管理部门对经过勘验、检查现场的交通事故应当在勘查现场之日起10日内制作交通事故认定书。对需要进行检验、鉴定的，应当在检验、鉴定结果确定之日起5日内制作交通事故认定书。" }
     methods := [.literal]
     conclusion := "经现场勘查的认定书通常按勘查日起十日，需检验鉴定时按结果确定日起五日判断逾期。"
     scopeNote := "只选相应起点。未知起点不作零日处理，日数按外部适用的计日规则提供。"
     externalFacts := ["需检验鉴定、勘查起已过日数（计至制作日，尚未制作时计至核查日）、结果确定起已过日数（计至制作日，尚未制作时计至核查日）。"] },
   fun expertNeeded surveyDays resultDays =>
     match expertNeeded, surveyDays, resultDays with
     | .established, _, some n => if 5 < n then .established else .negated
     | .negated, some n, _ => if 10 < n then .established else .negated
     | _, _, _ => .undetermined⟩

theorem finding_clocks (n : Nat) (other : Option Nat) :
    (findingLate.expected .negated (some n) other = .established ↔ 10 < n) ∧
    (findingLate.expected .established other (some n) = .established ↔ 5 < n) ∧
    (findingLate.expected .negated (some n) other = .negated ↔ n ≤ 10) ∧
    (findingLate.expected .established other (some n) = .negated ↔ n ≤ 5) ∧
    findingLate.expected .undetermined none other = .undetermined ∧
    findingLate.expected .established other none = .undetermined ∧
    findingLate.expected .negated none other = .undetermined ∧
    findingLate.expected .undetermined (some n) other = .undetermined := by
  simp [findingLate]

theorem finding_endpoints :
    findingLate.expected .negated (some 10) (some 6) = .negated ∧
    findingLate.expected .negated (some 11) none = .established ∧
    findingLate.expected .established (some 11) (some 5) = .negated ∧
    findingLate.expected .established none (some 6) = .established := by decide

@[legal_model] def writtenRequest :
    LegalModel (FactStatus → FactStatus → FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 94, "1"⟩
                 quotation := "当事人对交通事故损害赔偿有争议，各方当事人一致请求公安机关交通管理部门调解的，应当在收到交通事故认定书之日起10日内提出书面调解申请。" }
     methods := [.literal]
     conclusion := "赔偿有争议且各方一致请求交管调解时，须在收到认定书之日起十日内书面申请。"
     scopeNote := "只查争议、一致请求、书面和期间四项，起诉屏障另查第96条。"
     externalFacts := ["赔偿争议、一致请求、书面、收到认定书后已过日数。"] },
   fun dispute unanimous written receiptDays =>
     let timely : FactStatus := match receiptDays with
       | some n => if n ≤ 10 then .established else .negated
       | none => .undetermined
     ((dispute.and unanimous).and written).and timely⟩

theorem written_request_iff (d u w : FactStatus) (n : Nat) :
    (writtenRequest.expected d u w (some n) = .established ↔
      d = .established ∧ u = .established ∧ w = .established ∧ n ≤ 10) ∧
    (writtenRequest.expected d u w (some n) = .negated ↔
      d = .negated ∨ u = .negated ∨ w = .negated ∨ ¬ n ≤ 10) := by
  by_cases h : n ≤ 10 <;> cases d <;> cases u <;> cases w <;>
    simp [writtenRequest, FactStatus.and, h]

theorem missing_receipt (d u w : FactStatus) :
    writtenRequest.expected d u w none = ((d.and u).and w).and .undetermined := by rfl

@[legal_model] def startEvents :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 94, "2"⟩
                 quotation := "对交通事故致死的，调解从办理丧葬事宜结束之日起开始；对交通事故致伤的，调解从治疗终结或者定残之日起开始；对交通事故造成财产损失的，调解从确定损失之日起开始。" }
     methods := [.literal]
     conclusion := "死亡、致伤及财损的调解起点分别对应丧葬结束、治疗终结或定残、确定损失。"
     scopeNote := "分别核对三类起算事件，混合损害保留多项输出，不推定统一起算日。"
     externalFacts := ["死亡与丧葬结束、致伤与治疗终结或定残、财损与损失确定。"] },
   fun death funeralEnded injury treatmentEnded rated property lossFixed =>
     (death.and funeralEnded, injury.and (treatmentEnded.or rated), property.and lossFixed)⟩

theorem injury_alternatives (d f i t r p l : FactStatus) :
    let out := startEvents.expected d f i t r p l
    (out.1 = .established ↔ d = .established ∧ f = .established) ∧
    (out.1 = .negated ↔ d = .negated ∨ f = .negated) ∧
    (out.2.1 = .established ↔ i = .established ∧ (t = .established ∨ r = .established)) ∧
    (out.2.1 = .negated ↔ i = .negated ∨ (t = .negated ∧ r = .negated)) ∧
    (out.2.2 = .established ↔ p = .established ∧ l = .established) ∧
    (out.2.2 = .negated ↔ p = .negated ∨ l = .negated) := by
  dsimp [startEvents]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · cases d <;> cases f <;> decide
  · cases d <;> cases f <;> decide
  · cases i <;> cases t <;> cases r <;> decide
  · cases i <;> cases t <;> cases r <;> decide
  · cases p <;> cases l <;> decide
  · cases p <;> cases l <;> decide

theorem mixed_starts :
    startEvents.expected .negated .undetermined .established .undetermined .established
      .established .undetermined = (.negated, .established, .undetermined) := by decide

@[legal_model] def mediationLate :
    LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 95, "1"⟩
                 quotation := "公安机关交通管理部门调解交通事故损害赔偿争议的期限为10日。调解达成协议的，公安机关交通管理部门应当制作调解书送交各方当事人，调解书经各方当事人共同签字后生效；调解未达成协议的，公安机关交通管理部门应当制作调解终结书送交各方当事人。" }
     methods := [.literal]
     conclusion := "交管部门调解期限十日，超过十日才判逾期。"
     scopeNote := "以选定调解起点计日，不使用认定书收到日代替。"
     externalFacts := ["调解起算后经过的日数（计至调解结束日，尚未结束时计至核查日）。"] },
   fun days => match days with
     | some n => if 10 < n then .established else .negated
     | none => .undetermined⟩

theorem mediation_clock (n : Nat) :
    (mediationLate.expected (some n) = .established ↔ 10 < n) ∧
    (mediationLate.expected (some n) = .negated ↔ n ≤ 10) ∧
    mediationLate.expected none = .undetermined := by simp [mediationLate]

theorem independent_windows :
    writtenRequest.expected .established .established .established (some 10) = .established ∧
    mediationLate.expected (some 11) = .established ∧
    writtenRequest.expected .established .established .established (some 11) = .negated ∧
    mediationLate.expected (some 10) = .negated := by decide

@[legal_model] def settlementEffective :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 95, "1"⟩
                 quotation := "公安机关交通管理部门调解交通事故损害赔偿争议的期限为10日。调解达成协议的，公安机关交通管理部门应当制作调解书送交各方当事人，调解书经各方当事人共同签字后生效；调解未达成协议的，公安机关交通管理部门应当制作调解终结书送交各方当事人。" }
     methods := [.literal]
     conclusion := "调解达成协议后，制作的调解书经各方共同签字生效。"
     scopeNote := "送交义务另计。未达协议时应制作并送交调解终结书。"
     externalFacts := ["已达协议、调解书已制作、各方共同签字。"] },
   fun agreed documentMade allSigned =>
     (agreed.and documentMade).and allSigned⟩

theorem settlement_effective_iff (a b c : FactStatus) :
    (settlementEffective.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established) ∧
    (settlementEffective.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model] def litigationBar :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 96, "1"⟩
                 quotation := "对交通事故损害赔偿的争议，当事人向人民法院提起民事诉讼的，公安机关交通管理部门不再受理调解申请。" }
     methods := [.literal]
     conclusion := "赔偿争议已向法院提起民事诉讼时，交管部门不再受理调解申请。"
     scopeNote := "限普通申请阶段，诉讼事实单独核定。"
     externalFacts := ["赔偿争议、已提起民事诉讼。"] },
   fun dispute suitFiled => dispute.and suitFiled⟩

theorem litigation_bar_iff (d f : FactStatus) :
    (litigationBar.expected d f = .established ↔ d = .established ∧ f = .established) ∧
    (litigationBar.expected d f = .negated ↔ d = .negated ∨ f = .negated) := by
  cases d <;> cases f <;> decide

theorem ordinary_application_blocked (u w : FactStatus) (t : Option Nat) :
    (writtenRequest.expected .established u w t).and
      (litigationBar.expected .established .established).not = .negated := by
  cases writtenRequest.expected .established u w t <;> decide

@[legal_model] def mediationEnds :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 96, "2"⟩
                 quotation := "公安机关交通管理部门调解期间，当事人向人民法院提起民事诉讼的，调解终止。" }
     methods := [.literal]
     conclusion := "交管调解期间当事人就该争议提起民事诉讼，调解终止。"
     scopeNote := "只查已经开始的调解。"
     externalFacts := ["调解进行中、此时提起民事诉讼。"] },
   fun active civilSuitFiledNow =>
     active.and civilSuitFiledNow⟩

theorem mediation_ends_iff (a b : FactStatus) :
    (mediationEnds.expected a b = .established ↔
      a = .established ∧ b = .established) ∧
    (mediationEnds.expected a b = .negated ↔
      a = .negated ∨ b = .negated) := by
  cases a <;> cases b <;> decide

@[legal_model] def offRoadProcedure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "road_traffic_safety_law_impl",
                   "2017-10-07", .ordinary 97, "1"⟩
                 quotation := "车辆在道路以外发生交通事故，公安机关交通管理部门接到报案的，参照道路交通安全法和本条例的规定处理。" }
     supporting := [⟨{ provision := ⟨.registered "road_traffic_safety_law_impl",
                         "2017-10-07", .ordinary 97, "2"⟩
                       quotation := "车辆、行人与火车发生的交通事故以及在渡口发生的交通事故，依照国家有关规定处理。" },
                     .relatedProvision, "同条第2款对火车及渡口交通事故的特别程序除外规定"⟩]
     methods := [.literal]
     conclusion := "车辆在道路以外发生非火车、非渡口事故且交管部门接报的，参照道路交通安全法和本条例处理；涉及火车或渡口事故时排除一般参照处理，转依国家有关规定处理。"
     scopeNote := "只核对一般路外参照处理入口，并排除第97条第2款火车及渡口事故；不以道路内事故定义预先排除路外事实，不直接推定赔偿责任。"
     externalFacts := ["车辆路外事故、交管部门接报、属与火车发生或渡口交通事故。"] },
   fun vehicleAccidentOffRoad reportReceived trainOrFerry =>
     (vehicleAccidentOffRoad.and reportReceived).and trainOrFerry.not⟩

theorem off_road_procedure_iff (a b ex : FactStatus) :
    (offRoadProcedure.expected a b ex = .established ↔
      a = .established ∧ b = .established ∧ ex = .negated) ∧
    (offRoadProcedure.expected a b ex = .negated ↔
      a = .negated ∨ b = .negated ∨ ex = .established) ∧
    offRoadProcedure.expected .established .established .established = .negated ∧
    offRoadProcedure.expected .established .established .undetermined = .undetermined := by
  cases a <;> cases b <;> cases ex <;> decide

end CnLaw.Semantics.Administrative.RoadTraffic.AccidentProcedure
