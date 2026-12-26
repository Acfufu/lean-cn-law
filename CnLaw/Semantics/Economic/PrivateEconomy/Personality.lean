import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 民营经济促进法第58、59条 · 人格权益和救济
2025-04-30 通过，2025-05-20 施行。限本版适用事件。
https://www.stats.gov.cn/gk/tjfg/xgfxfg/202506/t20250609_1960123.html
-/

namespace CnLaw.Semantics.PrivateEconomy.Personality
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Clause where
  | personal | property | autonomy | otherLawful
  | universalBar
  | internet | otherChannel | insult | defamation | otherMeans | maliciousInjury
  | management | complaints | tips | promptHandling | reporting
  | applyForCessation
  | operations | investmentFinancing | otherActivity | compensation
  deriving DecidableEq, Repr

-- 独立法源按整款登记。同款各规范共用原文，投影在模型内按抽取记录逐句定位。
@[legal_source] def generalText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_068", "2025-04-30", .ordinary 58, "1"⟩
  quotation := "民营经济组织及其经营者的人身权利、财产权利以及经营自主权等合法权益受法律保护，任何单位和个人不得侵犯。"

@[legal_model] def generalScope : LegalModel (List Clause) :=
  generalText.literalModel "人身、财产、经营自主及其他合法权益均受保护。" "限第58条第1款对应分句。"
    [.personal, .property, .autonomy, .otherLawful]

@[legal_model] def generalMap : LegalModel.EnumerationMapping generalScope :=
  generalScope.mapSingleExplicit "民营经济组织及其经营者的人身权利、财产权利以及经营自主权等合法权益受法律保护，任何单位和个人不得侵犯。"
    [.personal, .property, .autonomy, .otherLawful]

@[norm_projection] def generalProjection : LegalModel.EnumerationProjection generalScope :=
  generalMap.statement .right "民营经济组织及其经营者"
    (decode := generalMap.decodeExact
      "人身权利、财产权利以及经营自主权等合法权益受法律保护"
      "民营经济组织及其经营者的人身权利、财产权利以及经营自主权等合法权益受法律保护，任何单位和个人不得侵犯。")

@[legal_source] def invasionText : LawSource.SourceText := generalText

@[legal_model] def invasionScope : LegalModel (List Clause) :=
  ({ invasionText with quotation := "任何单位和个人不得侵犯。" } : LawSource.SourceText).literalModel
    "承接前句，禁令约束任何单位和个人。" "限第58条第1款对应分句。"
    [.universalBar]

@[legal_model] def invasionMap : LegalModel.EnumerationMapping invasionScope :=
  invasionScope.mapSingleExplicit "任何单位和个人不得侵犯。"
    [.universalBar]

@[norm_projection] def invasionProjection : LegalModel.EnumerationProjection invasionScope :=
  invasionMap.statement .prohibition "任何单位和个人"
    (decode := invasionMap.decodeExact
      "不得侵犯民营经济组织及其经营者的人身权利、财产权利以及经营自主权等合法权益"
      "任何单位和个人不得侵犯。")

@[legal_model, legal_non_action] inductive Interest where
  | orgName | orgReputation | orgHonor | operatorReputation | operatorHonor
  | privacy | personalInfo | otherPersonality
  deriving DecidableEq, Repr

@[legal_source] def interestsText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_068", "2025-04-30", .ordinary 59, "1"⟩
  quotation := "民营经济组织的名称权、名誉权、荣誉权和民营经济组织经营者的名誉权、荣誉权、隐私权、个人信息等人格权益受法律保护。"

@[legal_model] def interestsScope : LegalModel (List Interest) :=
  interestsText.literalModel "按主体区分明列人格权益，并保留其他人格权益。" "限第59条第1款对应分句。"
    [.orgName, .orgReputation, .orgHonor, .operatorReputation, .operatorHonor, .privacy, .personalInfo, .otherPersonality]

@[legal_model] def interestsMap : LegalModel.EnumerationMapping interestsScope :=
  interestsScope.mapSingleExplicit "民营经济组织的名称权、名誉权、荣誉权和民营经济组织经营者的名誉权、荣誉权、隐私权、个人信息等人格权益受法律保护。"
    [.orgName, .orgReputation, .orgHonor, .operatorReputation, .operatorHonor, .privacy, .personalInfo, .otherPersonality]

@[norm_projection] def interestsProjection : LegalModel.EnumerationProjection interestsScope :=
  interestsMap.statement .right "民营经济组织及其经营者"
    (decode := interestsMap.decodeExact
      "名称权、名誉权、荣誉权和民营经济组织经营者的名誉权、荣誉权、隐私权、个人信息等人格权益受法律保护"
      "民营经济组织的名称权、名誉权、荣誉权和民营经济组织经营者的名誉权、荣誉权、隐私权、个人信息等人格权益受法律保护。")

@[legal_source] def mediaText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_068", "2025-04-30", .ordinary 59, "2"⟩
  quotation := "任何单位和个人不得利用互联网等传播渠道，以侮辱、诽谤等方式恶意侵害民营经济组织及其经营者的人格权益。网络服务提供者应当依照有关法律法规规定，加强网络信息内容管理，建立健全投诉、举报机制，及时处置恶意侵害当事人合法权益的违法信息，并向有关主管部门报告。"

@[legal_model] def mediaScope : LegalModel (List Clause) :=
  ({ mediaText with quotation := "任何单位和个人不得利用互联网等传播渠道，以侮辱、诽谤等方式恶意侵害民营经济组织及其经营者的人格权益。" } : LawSource.SourceText).literalModel
    "传播渠道和侵害方式均开放列举，仍须恶意侵害。" "限第59条第2款对应分句。"
    [.internet, .otherChannel, .insult, .defamation, .otherMeans, .maliciousInjury]

@[legal_model] def mediaMap : LegalModel.EnumerationMapping mediaScope :=
  mediaScope.mapSingleExplicit "任何单位和个人不得利用互联网等传播渠道，以侮辱、诽谤等方式恶意侵害民营经济组织及其经营者的人格权益。"
    [.internet, .otherChannel, .insult, .defamation, .otherMeans, .maliciousInjury]

@[norm_projection] def mediaProjection : LegalModel.EnumerationProjection mediaScope :=
  mediaMap.statement .prohibition "任何单位和个人"
    (decode := mediaMap.decodeExact
      "不得利用互联网等传播渠道，以侮辱、诽谤等方式恶意侵害民营经济组织及其经营者的人格权益"
      "任何单位和个人不得利用互联网等传播渠道，以侮辱、诽谤等方式恶意侵害民营经济组织及其经营者的人格权益。")

@[legal_source] def providerText : LawSource.SourceText := mediaText

@[legal_model] def providerScope : LegalModel (List Clause) :=
  ({ providerText with quotation := "网络服务提供者应当依照有关法律法规规定，加强网络信息内容管理，建立健全投诉、举报机制，及时处置恶意侵害当事人合法权益的违法信息，并向有关主管部门报告。" } : LawSource.SourceText).literalModel
    "区分日常管理、投诉举报机制及具体违法信息的及时处置和报告。" "限第59条第2款对应分句。"
    [.management, .complaints, .tips, .promptHandling, .reporting]

@[legal_model] def providerMap : LegalModel.EnumerationMapping providerScope :=
  providerScope.mapSingleExplicit "网络服务提供者应当依照有关法律法规规定，加强网络信息内容管理，建立健全投诉、举报机制，及时处置恶意侵害当事人合法权益的违法信息，并向有关主管部门报告。"
    [.management, .complaints, .tips, .promptHandling, .reporting]

@[norm_projection] def providerProjection : LegalModel.EnumerationProjection providerScope :=
  providerMap.statement .duty "网络服务提供者"
    (decode := providerMap.decodeExact
      "应当依照有关法律法规规定，加强网络信息内容管理，建立健全投诉、举报机制，及时处置恶意侵害当事人合法权益的违法信息，并向有关主管部门报告"
      "网络服务提供者应当依照有关法律法规规定，加强网络信息内容管理，建立健全投诉、举报机制，及时处置恶意侵害当事人合法权益的违法信息，并向有关主管部门报告。")
    (proceduralTiming := some "及时")

@[legal_source] def applicationText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_068", "2025-04-30", .ordinary 59, "3"⟩
  quotation := "人格权益受到恶意侵害的民营经济组织及其经营者有权依法向人民法院申请采取责令行为人停止有关行为的措施。民营经济组织及其经营者的人格权益受到恶意侵害致使民营经济组织生产经营、投资融资等活动遭受实际损失的，侵权人依法承担赔偿责任。"

@[legal_model] def applicationScope : LegalModel (List Clause) :=
  ({ applicationText with quotation := "人格权益受到恶意侵害的民营经济组织及其经营者有权依法向人民法院申请采取责令行为人停止有关行为的措施。" } : LawSource.SourceText).literalModel
    "申请停止行为无实际损失门槛，法院是否准许另论。" "限第59条第3款对应分句。"
    [.applyForCessation]

@[legal_model] def applicationMap : LegalModel.EnumerationMapping applicationScope :=
  applicationScope.mapSingleExplicit "人格权益受到恶意侵害的民营经济组织及其经营者有权依法向人民法院申请采取责令行为人停止有关行为的措施。"
    [.applyForCessation]

@[norm_projection] def applicationProjection : LegalModel.EnumerationProjection applicationScope :=
  applicationMap.statement .right "人格权益受到恶意侵害的民营经济组织及其经营者"
    (decode := applicationMap.decodeExact
      "有权依法向人民法院申请采取责令行为人停止有关行为的措施"
      "人格权益受到恶意侵害的民营经济组织及其经营者有权依法向人民法院申请采取责令行为人停止有关行为的措施。")
    (prerequisites := ["人格权益受到恶意侵害"])

@[legal_source] def damagesText : LawSource.SourceText := applicationText

@[legal_model] def damagesScope : LegalModel (List Clause) :=
  ({ damagesText with quotation := "民营经济组织及其经营者的人格权益受到恶意侵害致使民营经济组织生产经营、投资融资等活动遭受实际损失的，侵权人依法承担赔偿责任。" } : LawSource.SourceText).literalModel
    "赔偿须恶意侵害导致组织活动实际损失，活动范围开放。" "限第59条第3款对应分句。"
    [.operations, .investmentFinancing, .otherActivity, .compensation]

@[legal_model] def damagesMap : LegalModel.EnumerationMapping damagesScope :=
  damagesScope.mapSingleExplicit "民营经济组织及其经营者的人格权益受到恶意侵害致使民营经济组织生产经营、投资融资等活动遭受实际损失的，侵权人依法承担赔偿责任。"
    [.operations, .investmentFinancing, .otherActivity, .compensation]

@[norm_projection] def damagesProjection : LegalModel.EnumerationProjection damagesScope :=
  damagesMap.statement .penalty "侵权人"
    (decode := damagesMap.decodeExact
      "依法承担赔偿责任"
      "民营经济组织及其经营者的人格权益受到恶意侵害致使民营经济组织生产经营、投资融资等活动遭受实际损失的，侵权人依法承担赔偿责任。")
    (prerequisites := ["人格权益受到恶意侵害致使民营经济组织生产经营、投资融资等活动遭受实际损失"])


/-- 主体资格和归属须另核。明列项已按权利人配对，其他项保留开放认定。 -/
@[legal_model] def protectedInterest : LegalModel (Interest → FactStatus → FactStatus → FactStatus) :=
  interestsText.literalModel "明列人格权益无须再证明属于兜底项。" "资格包括该组织或经营者身份及权益归属。"
    (fun (interest : Interest) (holder other : FactStatus) =>
      match interest with
      | .otherPersonality => holder.and other
      | _ => holder)

theorem listed_protection (i : Interest) (h : i ≠ .otherPersonality) (q o : FactStatus) :
    protectedInterest.expected i q o = q := by
  cases i <;> first | rfl | exact False.elim (h rfl)

theorem open_protection (q o : FactStatus) :
    protectedInterest.expected .otherPersonality q o =
      if q = .negated ∨ o = .negated then .negated
      else if q = .established ∧ o = .established then .established else .undetermined := by
  cases q <;> cases o <;> rfl

/-- 适用于所有合法权益。首参为受保护状态，可接第59条第1款的判断。 -/
@[legal_model] def infringement : LegalModel (FactStatus → FactStatus → FactStatus) :=
  invasionText.literalModel "任何单位和个人侵犯受保护权益即触及一般禁令。"
    "仅查本条禁令，不附加恶意或损失要件。" (fun (protectedRight act : FactStatus) => protectedRight.and act)

theorem general_status (q a : FactStatus) :
    infringement.expected q a =
      if a = .negated ∨ q = .negated then .negated
      else if a = .established ∧ q = .established then .established else .undetermined := by
  cases q <;> cases a <;> rfl

/-- 同一人格权益事件。网络以外的传播和未明列的侵害方式分别核实。 -/
@[legal_model] structure Incident where
  interest : Interest
  holder : FactStatus
  otherCovered : FactStatus
  act : FactStatus
  malice : FactStatus

@[legal_model] def mayApply : LegalModel (Incident → FactStatus) :=
  applicationText.literalModel "受恶意侵害即可依法向人民法院申请停止行为措施。"
    "只判断申请权，未判断法院是否准许。"
    (fun (x : Incident) => (infringement.expected
      (protectedInterest.expected x.interest x.holder x.otherCovered) x.act).and x.malice)
    (methods := [.systematic])
    (supporting := [⟨generalText, .relatedProvision, "一般侵害禁令"⟩,
      ⟨interestsText, .relatedProvision, "人格权益范围"⟩])

theorem application_status (x : Incident) :
    mayApply.expected x =
      ((if x.interest = .otherPersonality then x.holder.and x.otherCovered else x.holder).and
        x.act).and x.malice := by
  cases x with
  | mk i q o a m => cases i <;> rfl

/-- 明列权益的侵害已经成立时，恶意待核不影响一般禁令，本条申请权仍待核。 -/
theorem unresolved_malice (o : FactStatus) :
    let x : Incident := ⟨.orgHonor,.established,o,.established,.undetermined⟩
    infringement.expected (protectedInterest.expected x.interest x.holder x.otherCovered) x.act =
      .established ∧ mayApply.expected x = .undetermined := by
  exact ⟨rfl,rfl⟩

@[legal_model] def dissemination :
    LegalModel (Incident → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus) :=
  mediaText.literalModel "恶意侵害还须使用传播渠道及所述方式才命中本句。"
    "复用申请权共同事实门槛，不要求已经申请。"
    (fun (x : Incident) (internet otherChannel insult defamation otherMeans : FactStatus) =>
      (mayApply.expected x).and ((internet.or otherChannel).and
        (insult.or (defamation.or otherMeans))))

theorem media_status (x : Incident) (i c s d m : FactStatus) :
    dissemination.expected x i c s d m =
      (mayApply.expected x).and ((i.or c).and (s.or (d.or m))) := by rfl

theorem media_iff (x : Incident) (i c s d m : FactStatus) :
    dissemination.expected x i c s d m = .established ↔
      mayApply.expected x = .established ∧ (i = .established ∨ c = .established) ∧
        (s = .established ∨ d = .established ∨ m = .established) := by
  rw [media_status]
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 对网络服务提供者，依有关法律法规逐项查履行缺口。后两项限所涉违法信息。 -/
@[legal_model] structure ProviderReview where
  managed : FactStatus
  complaintsReady : FactStatus
  reportsReady : FactStatus
  unlawful : FactStatus
  maliciouslyHarmsParty : FactStatus
  handledPromptly : FactStatus
  reportedToAuthority : FactStatus

@[legal_model] def gaps : LegalModel (ProviderReview → FactStatus × FactStatus × FactStatus) :=
  providerText.literalModel "管理和投诉举报机制独立于个案，处置与报告不能相互代替。"
    "限网络服务提供者。及时性依有关规定外部判断。"
    (fun (x : ProviderReview) =>
      let target := x.unlawful.and x.maliciouslyHarmsParty
      ((x.managed.and (x.complaintsReady.and x.reportsReady)).not,
       target.and x.handledPromptly.not, target.and x.reportedToAuthority.not))

theorem provider_status (x : ProviderReview) :
    gaps.expected x =
      (x.managed.not.or (x.complaintsReady.not.or x.reportsReady.not),
       (x.unlawful.and x.maliciouslyHarmsParty).and x.handledPromptly.not,
       (x.unlawful.and x.maliciouslyHarmsParty).and x.reportedToAuthority.not) := by
  have dm (a b : FactStatus) : (a.and b).not = a.not.or b.not := by
    cases a <;> cases b <;> rfl
  simp only [gaps, LawSource.SourceText.literalModel, LegalModel.literal, dm]

theorem handling_without_report (a b c : FactStatus) :
    gaps.expected ⟨a,b,c,.established,.established,.established,.negated⟩ =
      (a.not.or (b.not.or c.not), .negated, .established) := by
  rw [provider_status]
  rfl

/-- 同一组织在生产经营、投资融资等活动中的实际损失。已知存在而金额待核也可输入。 -/
@[legal_model] structure Loss where
  amountFen : Option Nat
  existsIfUnquantified : FactStatus
  causedByInjury : FactStatus

@[legal_model] def compensate : LegalModel (Incident → Loss → FactStatus) :=
  damagesText.literalModel "组织活动实际损失与恶意侵害须有因果关系。"
    "金额为已核实的组织活动总损失，经营者个人损失不直接计入。无须已向法院申请。"
    (fun (x : Incident) (loss : Loss) =>
      let actual := match loss.amountFen with
        | some n => if n > 0 then FactStatus.established else .negated
        | none => loss.existsIfUnquantified
      (mayApply.expected x).and (loss.causedByInjury.and actual))

theorem quantified_status (x : Incident) (n : Nat) (u c : FactStatus) :
    compensate.expected x ⟨some n,u,c⟩ =
      if n = 0 then .negated else (mayApply.expected x).and c := by
  cases n with
  | zero => simp [compensate, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and_negated]
  | succ n => simp [compensate, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and_established]

theorem unquantified_status (x : Incident) (u c : FactStatus) :
    compensate.expected x ⟨none,u,c⟩ = (mayApply.expected x).and (c.and u) := by rfl

theorem compensation_iff (x : Incident) (loss : Loss) :
    compensate.expected x loss = .established ↔
      mayApply.expected x = .established ∧ loss.causedByInjury = .established ∧
        (match loss.amountFen with
         | none => loss.existsIfUnquantified = .established
         | some n => 0 < n) := by
  cases loss with
  | mk amount u c =>
    cases amount with
    | none => simp only [unquantified_status, FactStatus.and_eq_established_iff]
    | some n =>
      cases n with
      | zero => simp [quantified_status]
      | succ n => simp [quantified_status, FactStatus.and_eq_established_iff]

/-- 经营者隐私权受到恶意侵害。未传播不妨碍申请，损失待定只影响赔偿。 -/
theorem private_injury (o s d m : FactStatus) :
    let x : Incident := ⟨.privacy,.established,o,.established,.established⟩
    dissemination.expected x .negated .negated s d m = .negated ∧
    mayApply.expected x = .established ∧
    compensate.expected x ⟨none,.undetermined,.established⟩ = .undetermined ∧
    compensate.expected x ⟨some 0,o,.established⟩ = .negated ∧
    compensate.expected x ⟨some 1,o,.established⟩ = .established ∧
    compensate.expected x ⟨some 1,o,.negated⟩ = .negated := by
  exact ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

example : dissemination.expected ⟨.orgName,.established,.undetermined,.established,.established⟩
    .undetermined .established .undetermined .established .negated = .established := by rfl

example : gaps.expected ⟨.undetermined,.negated,.established,.negated,.undetermined,
    .undetermined,.negated⟩ = (.established,.negated,.negated) := by rfl

end CnLaw.Semantics.PrivateEconomy.Personality
