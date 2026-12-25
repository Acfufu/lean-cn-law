import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 中华人民共和国防沙治沙法：按方案治理、验收与第41条责任

2001年8月31日通过，2002年1月1日起施行，采用2018年10月26日修正施行文本。
生态环境部 https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673626.shtml
依次核验第28条、第29条、第41条。同一治理项目、同一治理者、同一次验收。
文末按原文分句核对主体、事项和前提。第28条第2款另涉他人活动，不进入第41条。
2026年11月6日修改决定第十项仅改本法第11、46条，此处仍按上述版别定位。
https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html
-/
namespace CnLaw.Semantics.Desertification
open CnLaw CnLaw.Organization

/-- 第28条第1款只约束从事营利性治沙的单位和个人。未查清履行情况时保留未定。 -/
@[legal_model] def planBreach (forProfit followedPlan : FactStatus) : FactStatus :=
  forProfit.and followedPlan.not

/-- 非营利或已按方案治理均排除本项违反，其余按营利性和履行证据判断。 -/
theorem planBreach_status (r p : FactStatus) :
    planBreach r p =
      if r = .established ∧ p = .negated then .established
      else if r = .negated ∨ p = .established then .negated else .undetermined := by
  cases r <;> cases p <;> decide

@[legal_source] def art28p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_07_012", "2018-10-26", 28, "1"⟩
  quotation := "从事营利性治沙活动的单位和个人，必须按照治理方案进行治理。"

@[legal_model] def planModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art28p1, methods := [.literal]
     conclusion := "营利性治沙限定义务主体，只有该主体未按方案治理才构成本款违反。"
     scopeNote := "不判断第2款对他人活动的限制。"
     externalFacts := ["活动的营利性及是否按该项目治理方案履行。"] }, planBreach⟩

theorem planBreach_iff (p f : FactStatus) :
    planBreach p f = .established ↔ p = .established ∧ f = .negated := by
  cases p <;> cases f <;> decide

/-- 未验收与验收情况不明分开。合格与不合格是同一次验收互斥的结果。 -/
@[legal_model, legal_non_action] inductive Inspection where
  | pending | passed | failed | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "尚未验收是程序进度，不是法定验收结果"] Inspection.pending
attribute [legal_auxiliary "验收情况未核实只表示证据不足"] Inspection.unknown

/-- 依次为治理者申请验收、受理治理申请的部门发证、治理者继续治理的义务触发状态。 -/
@[legal_model] structure Duties where
  applyForInspection : FactStatus
  issueCertificate : FactStatus
  continueTreatment : FactStatus

/-- completed 表示完成治理任务的事实。申请指向县级以上地方政府受理治理申请的部门。
不以申请是否已提出推断验收结果，也不以任务完成推定合格。 -/
@[legal_model] def duties (completed : FactStatus) (result : Inspection) : Duties :=
  match result with
  | .pending => ⟨completed, .negated, .negated⟩
  | .passed => ⟨completed, .established, .negated⟩
  | .failed => ⟨completed, .negated, .established⟩
  | .unknown => ⟨completed, .undetermined, .undetermined⟩

/-- 完成任务触发申请，验收合格触发发证，不合格触发继续治理，结果不明时后两项均待核。 -/
theorem duties_status (c : FactStatus) (r : Inspection) :
    duties c r = ⟨c,
      if r = .unknown then .undetermined else .ofBool (decide (r = .passed)),
      if r = .unknown then .undetermined else .ofBool (decide (r = .failed))⟩ := by
  cases r <;> rfl

@[legal_source] def art29 : LawSource.SourceText where
  provision := ⟨.registered "cn_07_012", "2018-10-26", 29, "1"⟩
  quotation := "治理者完成治理任务后，应当向县级以上地方人民政府受理治理申请的行政主管部门提出验收申请。经验收合格的，受理治理申请的行政主管部门应当发给治理合格证明文件；经验收不合格的，治理者应当继续治理。"

/-- 第29条明列合格与不合格两种验收结果。 -/
@[legal_model] def inspectionResults : LegalModel (List Inspection) :=
  ⟨{ source := art29, methods := [.literal]
     conclusion := "验收合格与验收不合格分别触发发证与继续治理义务。"
     scopeNote := "未验收和验收情况不明均不列作法定结果。" },
   [.passed, .failed]⟩

/-- 将第29条两种验收结果对应到各自的判断分支。 -/
@[legal_model] def inspectionResultTerms : LegalModel.EnumerationMapping inspectionResults :=
  { entries := [("经验收合格", [.passed]), ("经验收不合格", [.failed])] }

@[legal_model] def inspectionModel : LegalModel (FactStatus → Inspection → Duties) :=
  ⟨{ source := art29, methods := [.literal]
     conclusion := "完成任务触发申请义务，合格与不合格分别触发不同主体的后续义务。"
     scopeNote := "仅判断义务是否曾触发，不判断是否已经履行或逾期。"
     assumptions := ["一次验收只记录一个结果。"]
     externalFacts := ["治理者身份、任务完成情况、受理部门及验收结果。"] }, duties⟩

theorem duties_spec (c : FactStatus) (r : Inspection) :
    (duties c r).applyForInspection = c ∧
    ((duties c r).issueCertificate = .established ↔ r = .passed) ∧
    ((duties c r).continueTreatment = .established ↔ r = .failed) ∧
    ((duties c r).continueTreatment = .undetermined ↔ r = .unknown) := by
  cases r <;> simp [duties]

/-- 第41条两条路径共用同一法律效果。continued 表示是否按要求继续治理。
第二路径直接引用第29条的治理者，不从第一路径复制营利性要件。 -/
@[legal_model] def violation (p f : FactStatus) (r : Inspection) (continued : FactStatus) :
    FactStatus :=
  (planBreach p f).or ((duties .undetermined r).continueTreatment.and continued.not)

/-- 机关资格指县级以上地方人民政府负责受理营利性治沙申请的行政主管部门。
返回该机关责令停止违法行为、限期改正的触发状态。 -/
@[legal_model] def orderToStopAndCorrect (competent breach : FactStatus) : FactStatus :=
  competent.and breach

/-- 同一机关可以并处罚款。none 表示费用未核定，some 0 保留零基数。
以分为单位，仅检验拟并处罚款的法定倍数，不把不罚编码成零元罚款。 -/
@[legal_model] def additionalFine (order : FactStatus) (cost : Option Nat) (amount : Nat) :
    FactStatus :=
  order.and (match cost with
    | none => .undetermined
    | some c => .ofBool (decide (c ≤ amount ∧ amount ≤ 3 * c)))

@[legal_source] def art41 : LawSource.SourceText where
  provision := ⟨.registered "cn_07_012", "2018-10-26", 41, "1"⟩
  quotation := "违反本法第二十八条第一款规定，不按照治理方案进行治理的，或者违反本法第二十九条规定，经验收不合格又不按要求继续治理的，由县级以上地方人民政府负责受理营利性治沙申请的行政主管部门责令停止违法行为，限期改正，可以并处相当于治理费用一倍以上三倍以下的罚款。"

@[legal_model] def enforcementModel :=
  LegalModel.mk
    { source := art41, methods := [.literal, .systematic]
      supporting := [⟨art28p1, .relatedProvision, "第一路径限定于营利性治沙主体。"⟩,
                     ⟨art29, .relatedProvision, "第二路径只取不合格后的继续治理义务。"⟩]
      conclusion := "两路径择一即可，第二路径须同时具备验收不合格和未按要求继续治理。责令停止、限期改正与可选择的并罚分开，一倍和三倍均计入。"
      scopeNote := "仅检验本条要件与金额区间，不决定是否并罚、费用口径或其他规范下的处罚效力。"
      assumptions := ["治理费用及拟罚金额以非负整数分计。"]
      externalFacts := ["治理活动、验收及继续履行事实，机关资格及经核定的治理费用。"] }
    (violation, orderToStopAndCorrect, additionalFine)

theorem violation_iff (p f : FactStatus) (r : Inspection) (k : FactStatus) :
    violation p f r k = .established ↔
      (p = .established ∧ f = .negated) ∨ (r = .failed ∧ k = .negated) := by
  cases p <;> cases f <;> cases r <;> cases k <;> decide

theorem order_iff (a p f : FactStatus) (r : Inspection) (k : FactStatus) :
    orderToStopAndCorrect a (violation p f r k) = .established ↔
      a = .established ∧ ((p = .established ∧ f = .negated) ∨
        (r = .failed ∧ k = .negated)) := by
  rw [orderToStopAndCorrect, FactStatus.and_eq_established_iff, violation_iff]

theorem fine_iff (o : FactStatus) (c n : Nat) :
    additionalFine o (some c) n = .established ↔
      o = .established ∧ c ≤ n ∧ n ≤ 3 * c := by
  rw [additionalFine, FactStatus.and_eq_established_iff]
  by_cases h : c ≤ n ∧ n ≤ 3 * c <;> simp [h, FactStatus.ofBool]

theorem unverified_cost (o : FactStatus) (n : Nat) :
    additionalFine o none n = if o = .negated then .negated else .undetermined := by
  cases o <;> rfl

/-- 下界为零时没有更小的非负金额。区间退化不能推出可实际作出零元处罚。 -/
theorem fine_boundaries (c : Nat) :
    additionalFine .established (some c) c = .established ∧
    additionalFine .established (some c) (3*c) = .established ∧
    additionalFine .established (some c) (3*c+1) = .negated ∧
    (0 < c → additionalFine .established (some c) (c-1) = .negated) := by
  simp [additionalFine, FactStatus.ofBool, FactStatus.and,
    show c ≤ 3*c by omega, show ¬ 3*c+1 ≤ 3*c by omega]
  intro h
  simp [show ¬ c ≤ c-1 by omega]

theorem zero_cost (n : Nat) :
    additionalFine .established (some 0) n = .established ↔ n = 0 := by
  rw [fine_iff]
  simp

/-- 合成对照：按方案治理但验收失败，只改变继续履行情况。 -/
example :
    violation .established .established .failed .established = .negated ∧
    violation .established .established .failed .negated = .established ∧
    violation .established .established .failed .undetermined = .undetermined := by decide

example :
    violation .established .negated .unknown .undetermined = .established ∧
    violation .negated .negated .pending .negated = .negated ∧
    violation .negated .negated .unknown .negated = .undetermined := by decide

example :
    additionalFine .established (some 1) 0 = .negated ∧
    additionalFine .established (some 1) 2 = .established ∧
    additionalFine .established (some 1) 4 = .negated := by decide

/-! ## 治理义务与责任的逐项对照

共享动作只表示本句的行为成分。主体、条件、义务强度及并罚裁量均按该句核对。
第29条第二句的分号分隔两个结果分支，分别使用实际记录所对应的节录。
-/
open CnLaw.Semantics.Shared.ActionVocabulary

@[legal_model] def planDutyActions : LegalModel (List Action) :=
  art28p1.literalModel
    "营利性治沙单位和个人必须按方案治理。"
    "义务主体与是否履行分别取证。" [.comply]

@[legal_model] def planDutyTerms : LegalModel.EnumerationMapping planDutyActions :=
  planDutyActions.mapSingleExplicit "从事营利性治沙活动的单位和个人，必须按照治理方案进行治理。" [.comply]

@[norm_projection] def planDutyProjection : LegalModel.EnumerationProjection planDutyActions :=
  planDutyTerms.statement .duty "从事营利性治沙活动的单位和个人"
    (decode := planDutyTerms.decodeWrapped "从事营利性治沙活动的单位和个人，必须" "。")

@[legal_model] def operatorRightActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_012", "2018-10-26"⟩ 28 "2"
    "国家保护沙化土地治理者的合法权益。").literalModel
    "国家保护沙化土地治理者的合法权益。"
    "抽取从权利人一侧表述，权益是否合法须另核。" [.protect]

@[legal_model] def operatorRightTerms : LegalModel.EnumerationMapping operatorRightActions :=
  operatorRightActions.mapSingleExplicit "国家保护沙化土地治理者的合法权益。" [.protect]

@[norm_projection] def operatorRightProjection : LegalModel.EnumerationProjection operatorRightActions :=
  operatorRightTerms.statement .right "沙化土地治理者"
    (decode := operatorRightTerms.decodeExact "合法权益受国家保护" "国家保护沙化土地治理者的合法权益。")

@[legal_model] def outsideActivityActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_012", "2018-10-26"⟩ 28 "2"
    "在治理者取得合法土地权属的治理范围内，未经治理者同意，其他任何单位和个人不得从事治理或者开发利用活动。").literalModel
    "治理者取得合法土地权属的治理范围内，其他单位和个人未经同意不得治理或开发利用。"
    "两种活动择一即可。权属、范围、同意和活动事实外核，第42条责任另核。" [.conduct]

@[legal_model] def outsideActivityTerms : LegalModel.EnumerationMapping outsideActivityActions :=
  outsideActivityActions.mapSingleExplicit "在治理者取得合法土地权属的治理范围内，未经治理者同意，其他任何单位和个人不得从事治理或者开发利用活动。" [.conduct]

@[norm_projection] def outsideActivityProjection : LegalModel.EnumerationProjection outsideActivityActions :=
  outsideActivityTerms.statement .prohibition "其他任何单位和个人"
    (decode := outsideActivityTerms.decodeWrapped "在治理者取得合法土地权属的治理范围内，未经治理者同意，其他任何单位和个人" "。")
    (prerequisites := ["在治理者取得合法土地权属的治理范围内", "未经治理者同意"])

@[legal_model] def applicationActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_012", "2018-10-26"⟩ 29 "1"
    "治理者完成治理任务后，应当向县级以上地方人民政府受理治理申请的行政主管部门提出验收申请。").literalModel
    "完成任务后治理者应向受理治理申请的法定部门申请验收。"
    "只核验收申请的触发，区别于第26条开始治理前的申请。" [.submit]

@[legal_model] def applicationTerms : LegalModel.EnumerationMapping applicationActions :=
  applicationActions.mapSingleExplicit "治理者完成治理任务后，应当向县级以上地方人民政府受理治理申请的行政主管部门提出验收申请。" [.submit]

@[norm_projection] def applicationProjection : LegalModel.EnumerationProjection applicationActions :=
  applicationTerms.statement .procedure "治理者"
    (decode := applicationTerms.decodeWrapped "治理者完成治理任务后，应当" "。")
    (prerequisites := ["完成治理任务后"])
    (proceduralTiming := some "完成治理任务后")

@[legal_model] def certificateActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_012", "2018-10-26"⟩ 29 "1"
    "经验收合格的，受理治理申请的行政主管部门应当发给治理合格证明文件").literalModel
    "合格触发受理治理申请的行政主管部门发证义务。"
    "不从任务完成推定验收合格或已发证。" [.issue]

@[legal_model] def certificateTerms : LegalModel.EnumerationMapping certificateActions :=
  certificateActions.mapSingleExplicit "经验收合格的，受理治理申请的行政主管部门应当发给治理合格证明文件" [.issue]

@[norm_projection] def certificateProjection : LegalModel.EnumerationProjection certificateActions :=
  certificateTerms.statement .duty "受理治理申请的行政主管部门"
    (decode := certificateTerms.decodeWrapped "经验收合格的，受理治理申请的行政主管部门应当" "")
    (prerequisites := ["经验收合格"])

@[legal_model] def continuationActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_012", "2018-10-26"⟩ 29 "1"
    "经验收不合格的，治理者应当继续治理。").literalModel
    "验收不合格触发治理者继续治理义务。"
    "不合格与未按要求继续治理分别取证。" [.implement]

@[legal_model] def continuationTerms : LegalModel.EnumerationMapping continuationActions :=
  continuationActions.mapSingleExplicit "经验收不合格的，治理者应当继续治理。" [.implement]

@[norm_projection] def continuationProjection : LegalModel.EnumerationProjection continuationActions :=
  continuationTerms.statement .duty "治理者"
    (decode := continuationTerms.decodeWrapped "经验收不合格的，治理者应当" "。")
    (prerequisites := ["经验收不合格"])

@[legal_model] def enforcementActions : LegalModel (List Action) :=
  art41.literalModel
    "两项违法事由择一。主管部门责令停止、限期改正，可以并处治理费用一至三倍的罚款。"
    "责令与可选并罚分列。抽取主体沿用两事由的概括，不据此推定营利性或机关资格。" [.prescribe, .discipline]

@[legal_model] def enforcementTerms : LegalModel.EnumerationMapping enforcementActions :=
  enforcementActions.mapSingleExplicit "违反本法第二十八条第一款规定，不按照治理方案进行治理的，或者违反本法第二十九条规定，经验收不合格又不按要求继续治理的，由县级以上地方人民政府负责受理营利性治沙申请的行政主管部门责令停止违法行为，限期改正，可以并处相当于治理费用一倍以上三倍以下的罚款。" [.prescribe, .discipline]

@[norm_projection] def enforcementProjection : LegalModel.EnumerationProjection enforcementActions :=
  enforcementTerms.statement .penalty "违反本法第二十八条第一款规定不按照治理方案进行治理的，或者违反本法第二十九条规定经验收不合格又不按要求继续治理的单位或个人"
    (decode := enforcementTerms.decodeWrapped "违反本法第二十八条第一款规定，不按照治理方案进行治理的，或者违反本法第二十九条规定，经验收不合格又不按要求继续治理的，" "。")
    (prerequisites := ["违反本法第二十八条第一款规定，不按照治理方案进行治理", "或者违反本法第二十九条规定，经验收不合格又不按要求继续治理"])
    (quantityConstraint := some "相当于治理费用一倍以上三倍以下")


/-- 仅将本次验收三句解出的事项接回既有义务。其他动作没有这里的触发语义。 -/
@[legal_model] def inspectionTrigger : LegalModel (FactStatus → Inspection → Action → Option FactStatus) :=
  art29.literalModel "按申请、发证、继续治理三个事项分别读取同次验收的触发状态。"
    "仅适用于本款经主体和条件核对的动作。事实未定保留在 some 内。"
    (fun c r action => match action with
      | .submit => some (duties c r).applyForInspection
      | .issue => some (duties c r).issueCertificate
      | .implement => some (duties c r).continueTreatment
      | _ => none)

/-- 第29条只识别申请、发证和继续治理。即使事实待核，已识别的动作也有状态。 -/
theorem inspection_trigger_none_iff (c : FactStatus) (r : Inspection) (a : Action) :
    inspectionTrigger.expected c r a = none ↔
      a ≠ .submit ∧ a ≠ .issue ∧ a ≠ .implement := by
  constructor
  · intro h
    refine ⟨?_, ?_, ?_⟩ <;> intro e <;> subst a <;> cases h
  · rintro ⟨hs, hi, hc⟩
    cases a <;> first | rfl | contradiction

/-- 按法条顺序逐项核对。尚未验收时后两项均未触发，情况未知时均待核。 -/
theorem inspection_actions_status (c : FactStatus) (r : Inspection) :
    (applicationActions.expected ++ certificateActions.expected ++ continuationActions.expected).map
      (inspectionTrigger.expected c r) =
    [some c, some (if r = .unknown then .undetermined else .ofBool (decide (r = .passed))),
      some (if r = .unknown then .undetermined else .ofBool (decide (r = .failed)))] := by
  cases r <;> rfl

/-- 无论完成事实能否查清，继续治理义务与履行证据相结合才形成第二事由。 -/
theorem continuation_ground (c p f k : FactStatus) (r : Inspection) :
    (inspectionTrigger.expected c r .implement).map
      (fun duty => (planBreach p f).or (duty.and k.not)) = some (violation p f r k) := by
  cases r <;> rfl

/-- 排除第一事由后，验收不明但按要求继续治理已证，足以排除第二事由。 -/
theorem second_ground_undetermined_iff (p f k : FactStatus) (r : Inspection)
    (h : p = .negated ∨ f = .established) :
    violation p f r k = .undetermined ↔
      (r = .unknown ∧ k ≠ .established) ∨ (r = .failed ∧ k = .undetermined) := by
  have hn : planBreach p f = .negated := by
    simp only [planBreach, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]
    exact h
  rw [violation, hn]
  cases r <;> cases k <;> decide

end CnLaw.Semantics.Desertification
