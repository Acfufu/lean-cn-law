import CnLaw.Kernel.LegalModel.Attributes

/-!
国务院令第735号第13、15、38、40条及国家医保局令第7号第28、37条。
https://xzfg.moj.gov.cn/front/law/detail?LawID=676
https://www.nhsa.gov.cn/art/2026/2/13/art_173_19681.html
限2026年4月1日起，经办机构发现涉嫌违法时，就定点医药机构同一笔收费分别核验。
只考察重复收费这一行为类型。所有布尔值均指查明的事实，金额单位为分。
-/
namespace CnLaw.Semantics.MedicalDuplicateCharge
open CnLaw

@[legal_model] structure Record where
  breach : Bool
  recoveryClauseApplies : Bool
  duplicate : Bool
  loss : Nat
  organizedByImproperMeans : Bool
  otherProvenPurpose : Bool
  agreementHandled : Bool
  penaltyStillNeeded : Bool
  refusedCorrection : Bool
  seriousConsequences : Bool

/-- 仅核第13条协议追回权限，独立于行政责令退回。 -/
@[legal_model] def mayRecover (r : Record) : Bool :=
  r.breach && r.recoveryClauseApplies

/-- 经办程序所处的条件分支，每个分支可涉及多项处理。 -/
@[legal_model, legal_non_action] inductive Route where
  | outside
  | agreementRequired
  | ordinaryLoss
  | referAfterAgreement
  | referFraudThenAgreement
  deriving DecidableEq, Repr

/-- 第28条组织就医、购药情形足以认定目的，仍保留其他已证目的。 -/
@[legal_model] def route (r : Record) : Route :=
  if !r.duplicate then .outside
  else if r.loss = 0 then .agreementRequired
  else if r.organizedByImproperMeans || r.otherProvenPurpose then .referFraudThenAgreement
  else if r.agreementHandled && r.penaltyStillNeeded then .referAfterAgreement
  else .ordinaryLoss

/-- 行政后果组合。行政部门在第38条责令改正并可约谈，损失时还责令退回。
第40条转致另列，避免把第38条的约谈选项自动搬到第40条。 -/
@[legal_model, legal_non_action] inductive Response where
  | outside
  | correctMayInterview
  | correctMayInterviewAndReturn
  | fraudReturn
  deriving DecidableEq, Repr

@[legal_model] def response (r : Record) : Response :=
  match route r with
  | .outside => .outside
  | .agreementRequired => .correctMayInterview
  | .ordinaryLoss | .referAfterAgreement => .correctMayInterviewAndReturn
  | .referFraudThenAgreement => .fraudReturn

/-- 仅核通常法定幅度。骗取金额另核，缺少正数基数时无法核准拟处罚款。 -/
@[legal_model] def fineFits (r : Record) (obtained fine : Nat) : Bool :=
  match route r with
  | .outside | .agreementRequired => false
  | .ordinaryLoss | .referAfterAgreement => decide (r.loss ≤ fine ∧ fine ≤ 2 * r.loss)
  | .referFraudThenAgreement => decide (0 < obtained ∧ 2 * obtained ≤ fine ∧ fine ≤ 5 * obtained)

/-- 仅核责任部门涉基金服务暂停的条文条件和整月幅度。 -/
@[legal_model] def pauseFits (r : Record) (months : Nat) : Bool :=
  r.duplicate && (route r == .referFraudThenAgreement ||
    r.refusedCorrection || r.seriousConsequences) && decide (6 ≤ months ∧ months ≤ 12)

attribute [legal_auxiliary "未发生重复收费时退出本专题，不表示其他行为无须处理"]
  Route.outside Response.outside

@[legal_model] def procedureStates : LegalModel (List Route) :=
  ⟨{ source := ⟨⟨.pending "nhsa-order-7" "医疗保障基金使用监督管理条例实施细则", "2026-04-01", 37, "1"⟩,
          "医疗保障经办机构发现定点医药机构涉嫌违法的，应当采取下列处理措施：（一）违反条例第三十八条规定违法使用医疗保障基金，尚未造成医疗保障基金损失的，医疗保障经办机构应当按照服务协议约定作出处理；已造成医疗保障基金损失，在作出协议处理之后，还需行政处罚的，应当及时向医疗保障行政部门移送，医疗保障行政部门依法处理；（二）违反条例第四十条规定骗取医疗保障基金支出的，医疗保障经办机构应当及时向医疗保障行政部门移送案件线索。收到移送的案件线索后，医疗保障行政部门应当组织核查，符合立案条件的及时立案，经查实的，应当依法作出行政处罚。医疗保障经办机构后续还应当按照服务协议约定作出处理。"⟩
     methods := [.literal, .systematic]
     conclusion := "无损失按协议处理。一般损失区分移送条件是否齐备，骗保线索须及时移送并后续依约处理。"
     scopeNote := "一般损失分支以未满足本项移送条件为剩余情形，不排除其他移送依据。" },
   [.agreementRequired, .ordinaryLoss, .referAfterAgreement, .referFraudThenAgreement]⟩

@[legal_model] def procedureStatesTerms : LegalModel.EnumerationMapping procedureStates where
  entries := [
    ("尚未造成医疗保障基金损失的", [.agreementRequired]),
    ("已造成医疗保障基金损失", [.ordinaryLoss]),
    ("在作出协议处理之后，还需行政处罚的", [.referAfterAgreement]),
    ("违反条例第四十条规定骗取医疗保障基金支出的", [.referFraudThenAgreement])]

@[legal_model] def ordinaryResponses : LegalModel (List Response) :=
  ⟨{ source := ⟨⟨.registered "medical_security_fund_regulation", "2021-01-15", 38, "1"⟩,
          "定点医药机构有下列情形之一的，由医疗保障行政部门责令改正，并可以约谈有关负责人；造成医疗保障基金损失的，责令退回，处造成损失金额1倍以上2倍以下的罚款；拒不改正或者造成严重后果的，责令定点医药机构暂停相关责任部门6个月以上1年以下涉及医疗保障基金使用的医药服务；违反其他法律、行政法规的，由有关主管部门依法处理："⟩
     methods := [.literal, .systematic]
     conclusion := "改正与可约谈为基础组合，造成损失时还须责令退回。"
     scopeNote := "仅列第三十八条重复收费的一般处理组合，罚款与暂停另核。" },
   [.correctMayInterview, .correctMayInterviewAndReturn]⟩

@[legal_model] def ordinaryResponsesTerms : LegalModel.EnumerationMapping ordinaryResponses where
  entries := [
    ("责令改正，并可以约谈有关负责人", [.correctMayInterview]),
    ("造成医疗保障基金损失的，责令退回", [.correctMayInterviewAndReturn])]

@[legal_model] def fraudResponses : LegalModel (List Response) :=
  ⟨{ source := ⟨⟨.registered "medical_security_fund_regulation", "2021-01-15", 40, "1"⟩,
          "定点医药机构通过下列方式骗取医疗保障基金支出的，由医疗保障行政部门责令退回，处骗取金额2倍以上5倍以下的罚款；责令定点医药机构暂停相关责任部门6个月以上1年以下涉及医疗保障基金使用的医药服务，直至由医疗保障经办机构解除服务协议；有执业资格的，由有关主管部门依法吊销执业资格："⟩
     methods := [.literal, .systematic]
     conclusion := "转致第四十条后适用该条的责令退回规定。"
     scopeNote := "仅列转致后的退回责任，罚款与暂停另核。" },
   [.fraudReturn]⟩

@[legal_model] def fraudResponsesTerms : LegalModel.EnumerationMapping fraudResponses where
  entries := [
    ("由医疗保障行政部门责令退回", [.fraudReturn])]

@[legal_model] def assessment : LegalModel
    ((Record → Bool) × (Record → Route) × (Record → Nat → Nat → Bool) × (Record → Nat → Bool) × (Record → Response)) :=
  ⟨{ source := ⟨⟨.registered "medical_security_fund_regulation", "2021-01-15", 40, "2"⟩,
       "定点医药机构以骗取医疗保障基金为目的，实施了本条例第三十八条规定行为之一，造成医疗保障基金损失的，按照本条规定处理。"⟩
     methods := [.literal, .systematic]
     conclusion := "重复收费造成基金损失且具有骗取目的时转按第四十条处理，协议追回权限、移送步骤和行政罚款幅度分别核验。"
     scopeNote := "只核本次行为。行政处罚另核不罚、减轻及裁量，不裁断协议解除、执业资格或其他违法责任。"
     assumptions := ["适用实施细则的定点医药机构，按整月核暂停幅度，一年折十二个月。"]
     externalFacts := ["违约及协议约定、重复收费、组织方式、其他目的证据、损失及骗取金额、拒改、严重后果、协议处理与仍需处罚。"]
     supporting := [
       ⟨⟨⟨.registered "medical_security_fund_regulation", "2021-01-15", 13, "1"⟩,
          "定点医药机构违反服务协议的，医疗保障经办机构可以督促其履行服务协议，按照服务协议约定暂停或者不予拨付费用、追回违规费用、中止相关责任人员或者所在部门涉及医疗保障基金使用的医药服务，直至解除服务协议；定点医药机构及其相关责任人员有权进行陈述、申辩。"⟩, .relatedProvision, "违约处理权限。"⟩,
       ⟨⟨⟨.registered "medical_security_fund_regulation", "2021-01-15", 15, "1"⟩,
          "定点医药机构及其工作人员应当执行实名就医和购药管理规定，核验参保人员医疗保障凭证，按照诊疗规范提供合理、必要的医药服务，向参保人员如实出具费用单据和相关资料，不得分解住院、挂床住院，不得违反诊疗规范过度诊疗、过度检查、分解处方、超量开药、重复开药，不得重复收费、超标准收费、分解项目收费，不得串换药品、医用耗材、诊疗项目和服务设施，不得诱导、协助他人冒名或者虚假就医、购药。"⟩, .relatedProvision, "重复收费禁令。"⟩,
       ⟨ordinaryResponses.reading.source, .relatedProvision, "一般责任。"⟩,
       ⟨⟨⟨.registered "medical_security_fund_regulation", "2021-01-15", 38, "1.3"⟩,
          "（三）重复收费、超标准收费、分解项目收费；"⟩, .relatedProvision, "行为类型。"⟩,
       ⟨fraudResponses.reading.source, .relatedProvision, "转致后的责任。"⟩,
       ⟨⟨⟨.pending "nhsa-order-7" "医疗保障基金使用监督管理条例实施细则", "2026-04-01", 28, "1"⟩,
          "定点医药机构存在条例第三十八条规定的违法情形，且通过虚假宣传、违规减免费用、提供额外财物（服务）等方式组织参保人员就医、购药，应当认定定点医药机构存在条例第四十条第二款所称“以骗取医疗保障基金为目的”。"⟩, .relatedProvision, "目的认定。"⟩,
       ⟨procedureStates.reading.source, .relatedProvision, "移送顺序。"⟩] },
   (mayRecover, route, fineFits, pauseFits, response)⟩

theorem response_exact (r : Record) :
    assessment.expected.2.2.2.2 r =
      if r.duplicate = false then .outside
      else if r.loss = 0 then .correctMayInterview
      else if r.organizedByImproperMeans = true ∨ r.otherProvenPurpose = true then
        .fraudReturn
      else .correctMayInterviewAndReturn := by
  simp only [assessment, response, route, Bool.or_eq_true]
  grind

theorem recovery_iff (r : Record) :
    assessment.expected.1 r = true ↔ r.breach = true ∧ r.recoveryClauseApplies = true := by
  simp [assessment, mayRecover]

theorem route_exact (r : Record) :
    assessment.expected.2.1 r =
      if r.duplicate = false then .outside
      else if r.loss = 0 then .agreementRequired
      else if r.organizedByImproperMeans = true ∨ r.otherProvenPurpose = true then
        .referFraudThenAgreement
      else if r.agreementHandled = true ∧ r.penaltyStillNeeded = true then
        .referAfterAgreement
      else .ordinaryLoss := by
  simp [assessment, route]

theorem fraud_iff (r : Record) :
    route r = .referFraudThenAgreement ↔ r.duplicate = true ∧ 0 < r.loss ∧
      (r.organizedByImproperMeans = true ∨ r.otherProvenPurpose = true) := by
  change assessment.expected.2.1 r = _ ↔ _
  rw [route_exact]
  grind

theorem ordinary_referral_iff (r : Record) :
    route r = .referAfterAgreement ↔ r.duplicate = true ∧ 0 < r.loss ∧
      r.organizedByImproperMeans = false ∧ r.otherProvenPurpose = false ∧
      r.agreementHandled = true ∧ r.penaltyStillNeeded = true := by
  change assessment.expected.2.1 r = _ ↔ _
  rw [route_exact]
  grind

/-- 已按协议处理但无需再处罚时，一般损失不触发本项移送，行政退回仍须单独判断。 -/
theorem handled_without_penalty (r : Record) :
    let x := { r with agreementHandled := true, penaltyStillNeeded := false }
    (assessment.expected.2.1 x = .ordinaryLoss ∧
      assessment.expected.2.2.2.2 x = .correctMayInterviewAndReturn) ↔
      r.duplicate = true ∧ 0 < r.loss ∧
      r.organizedByImproperMeans = false ∧ r.otherProvenPurpose = false := by
  dsimp only
  rw [route_exact, response_exact]
  simp only
  grind

theorem fine_iff (r : Record) (obtained fine : Nat) :
    assessment.expected.2.2.1 r obtained fine = true ↔
      r.duplicate = true ∧ 0 < r.loss ∧
        (if r.organizedByImproperMeans = true ∨ r.otherProvenPurpose = true
         then 0 < obtained ∧ 2 * obtained ≤ fine ∧ fine ≤ 5 * obtained
         else r.loss ≤ fine ∧ fine ≤ 2 * r.loss) := by
  simp only [assessment, fineFits]
  have hr := route_exact r
  simp only [assessment] at hr
  rw [hr]
  grind

theorem pause_iff (r : Record) (months : Nat) :
    assessment.expected.2.2.2.1 r months = true ↔
      r.duplicate = true ∧
      ((0 < r.loss ∧ (r.organizedByImproperMeans = true ∨ r.otherProvenPurpose = true)) ∨
        r.refusedCorrection = true ∨ r.seriousConsequences = true) ∧
      6 ≤ months ∧ months ≤ 12 := by
  simp only [assessment, pauseFits, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq,
    decide_eq_true_eq, fraud_iff]
  grind
/-- 同一正数基数下，仅二倍这一点同时落入两段幅度，不能从罚款反推目的。 -/
theorem shared_endpoint (r : Record) (hd : r.duplicate = true) (hl : 0 < r.loss)
    (ho : r.organizedByImproperMeans = false) (hp : r.otherProvenPurpose = false)
    (fine : Nat) :
    (fineFits r r.loss fine = true ∧
      fineFits { r with otherProvenPurpose := true } r.loss fine = true) ↔
      fine = 2 * r.loss := by
  have h := fine_iff r r.loss fine
  have k := fine_iff { r with otherProvenPurpose := true } r.loss fine
  simp only [assessment] at h k
  rw [h, k]
  simp [hd, hl, ho, hp]
  omega

@[legal_auxiliary "仅供下列算例复用的虚构收费记录，不参与规则计算"]
private def sample : Record :=
  ⟨false, true, true, 100, false, false, false, true, false, false⟩

example : mayRecover sample = false ∧ route sample = .ordinaryLoss ∧
    route { sample with agreementHandled := true } = .referAfterAgreement ∧
    route { sample with agreementHandled := true, penaltyStillNeeded := false } = .ordinaryLoss ∧
    route { sample with duplicate := false, breach := true } = .outside ∧
    mayRecover { sample with duplicate := false, breach := true } = true := by decide

example : [99,100,200,201].map (fineFits sample 80) = [false,true,true,false] := by decide

example : let r := { sample with organizedByImproperMeans := true }
          route r = .referFraudThenAgreement ∧
          [159,160,400,401].map (fineFits r 80) = [false,true,true,false] ∧
          fineFits r 0 0 = false ∧ pauseFits r 6 = true := by decide

example : let r := { sample with loss := 0, otherProvenPurpose := true }
          route r = .agreementRequired ∧ fineFits r 100 200 = false ∧
          pauseFits r 6 = false ∧ pauseFits { r with seriousConsequences := true } 6 = true ∧
          [5,6,12,13].map (pauseFits { r with refusedCorrection := true }) =
            [false,true,true,false] := by decide

end CnLaw.Semantics.MedicalDuplicateCharge
