import Std
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Warehouse urgency under Article 913 of the PRC Civil Code

Source: PRC Civil Code, adopted on 2020-05-28,
effective from 2021-01-01.
https://www.court.gov.cn/zixun/xiangqing/233181.html

Article 913 distinguishes the duty to demand necessary
disposition, permission for necessary emergency disposition,
and the duty of timely subsequent notification.

Articles 912 and 917 are adjacent but distinct rules.

Urgency, necessity, danger and timeliness are externally
assessed facts. This module does not determine damages,
allocate costs or establish a general immunity.
-/

namespace CnLaw.Semantics.WarehouseUrgency

@[legal_model, legal_non_action] inductive Recipient where
  | none
  | depositor
  | receiptHolder
  | other
  deriving DecidableEq, Repr

-- These are input counterstates, not recipient categories listed by the statute.
attribute [legal_auxiliary "No recipient recorded; not a statutory recipient"] Recipient.none
attribute [legal_auxiliary "Other recipient; not one of the expressly listed recipients"] Recipient.other

@[legal_model, legal_non_action] inductive PostTiming where
  | none
  | before
  | afterTimely
  | afterLate
  deriving DecidableEq, Repr

-- Noncompliant or absent timing states are retained for boundary tests.
attribute [legal_auxiliary "No subsequent notification recorded"] PostTiming.none
attribute [legal_auxiliary "Notification before disposition, not statutory subsequent timing"] PostTiming.before
attribute [legal_auxiliary "Late subsequent notification, not the timely timing specified"] PostTiming.afterLate

@[legal_model] structure Facts where
  admitted : Bool
  discovered : Bool
  deterioration : Bool
  otherDamage : Bool
  threatensOtherStorage : Bool
  urgent : Bool
  necessary : Bool
  acted : Bool
  demandTo : Recipient
  demandsNecessaryDisposition : Bool
  noticeTo : Recipient
  noticeTimely : Bool
  noticeDescribesDamage : Bool
  postTo : Recipient
  postTiming : PostTiming
  postDescribesSituation : Bool
  deriving Repr

/-- Either statutory recipient is sufficient. -/
@[legal_model] def eligible (r : Recipient) : Prop :=
  r = .depositor ∨ r = .receiptHolder

/-- Discovery of deterioration or other damage to admitted goods. -/
@[legal_model] def damageTrigger (f : Facts) : Prop :=
  f.admitted = true ∧
  f.discovered = true ∧
  (f.deterioration = true ∨ f.otherDamage = true)

/-- Article 912: ordinary timely notification. -/
@[legal_model] def noticeDuty (f : Facts) : Prop :=
  damageTrigger f

/-- Article 913: first-sentence demand duty. -/
@[legal_model] def demandDuty (f : Facts) : Prop :=
  damageTrigger f ∧
  f.threatensOtherStorage = true

/--
Alternative procedural reading:
ordinary demand is required in the nonurgent branch.
This does not make prior demand a condition of emergency
permission.
-/
@[legal_model] def ordinaryDemandDuty (f : Facts) : Prop :=
  demandDuty f ∧ f.urgent = false

/-- Article 913 permits only necessary emergency disposition. -/
@[legal_model] def emergencyPermission (f : Facts) : Prop :=
  demandDuty f ∧
  f.urgent = true ∧
  f.necessary = true

/--
Protective reading of the subsequent-notification duty:
actual disposition in the qualifying emergency triggers
notification even if its necessity is disputed or absent.
-/
@[legal_model] def postDuty (f : Facts) : Prop :=
  demandDuty f ∧
  f.urgent = true ∧
  f.acted = true

/--
Narrow alternative reading: the express subsequent duty
is attached only to authorized emergency disposition.
-/
@[legal_model] def authorizedPostDuty (f : Facts) : Prop :=
  emergencyPermission f ∧ f.acted = true

/-- A demand must request necessary disposition. -/
@[legal_model] def properDemand (f : Facts) : Prop :=
  eligible f.demandTo ∧
  f.demandsNecessaryDisposition = true

/-- The notification required by Article 912. -/
@[legal_model] def properNotice (f : Facts) : Prop :=
  eligible f.noticeTo ∧
  f.noticeTimely = true ∧
  f.noticeDescribesDamage = true

/-- A timely notification after disposition, describing the situation. -/
@[legal_model] def properPost (f : Facts) : Prop :=
  eligible f.postTo ∧
  f.postTiming = .afterTimely ∧
  f.postDescribesSituation = true

/--
Only the positive compensation ground in Article 917,
not the complete liability and exemption analysis.
-/
@[legal_model] structure LossFacts where
  inStoragePeriod : Bool
  poorCustodyCausedDamageOrLoss : Bool
  deriving Repr

@[legal_model] def positiveGround917 (l : LossFacts) : Prop :=
  l.inStoragePeriod = true ∧
  l.poorCustodyCausedDamageOrLoss = true

/-! ## Source-bound legal models

The edition is the adopted/amended date in the corpus manifest, not the
2021-01-01 commencement date. Each quotation is the complete first paragraph.
The bindings carry the existing predicates, not a second implementation.
-/

@[legal_source] def sourceArt912 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 912, "1"⟩
  quotation := "保管人发现入库仓储物有变质或者其他损坏的，应当及时通知存货人或者仓单持有人。"

@[legal_source] def sourceArt913 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 913, "1"⟩
  quotation := "保管人发现入库仓储物有变质或者其他损坏，危及其他仓储物的安全和正常保管的，应当催告存货人或者仓单持有人作出必要的处置。因情况紧急，保管人可以作出必要的处置；但是，事后应当将该情况及时通知存货人或者仓单持有人。"

@[legal_source] def sourceArt917 : CnLaw.LawSource.SourceText where
  provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 917, "1"⟩
  quotation := "储存期内，因保管不善造成仓储物毁损、灭失的，保管人应当承担赔偿责任。因仓储物本身的自然性质、包装不符合约定或者超过有效储存期造成仓储物变质、损坏的，保管人不承担赔偿责任。"

@[legal_model] def recipientBinding : CnLaw.LegalModel (List Recipient) :=
  ⟨{ source := sourceArt913, methods := [.literal]
     conclusion := "存货人、仓单持有人是条文列明的两类适格对象。"
     scopeNote := "仅列明对象类别；无通知对象和其他人保留为反例输入。"
     supporting := [⟨sourceArt912, .relatedProvision, "一般通知使用相同的对象类别。"⟩]
     externalFacts := ["实际对象是否为存货人或仓单持有人。"] },
    [.depositor, .receiptHolder]⟩

@[legal_model] def recipientMapping : CnLaw.LegalModel.EnumerationMapping recipientBinding :=
  { entries := [("存货人", [.depositor]), ("仓单持有人", [.receiptHolder])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def postTimingBinding : CnLaw.LegalModel (List PostTiming) :=
  ⟨{ source := sourceArt913, methods := [.literal]
     conclusion := "事后及时通知为本条但书明示的合规时间类别。"
     scopeNote := "不补写具体期限；未通知、事前通知和事后迟延是对照状态。"
     externalFacts := ["处置与通知先后顺序及是否及时。"] },
    [.afterTimely]⟩

@[legal_model] def postTimingMapping : CnLaw.LegalModel.EnumerationMapping postTimingBinding :=
  { entries := [("事后应当将该情况及时通知", [.afterTimely])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def eligibleBinding : CnLaw.LegalModel (Recipient → Prop) :=
  ⟨{ source := sourceArt913, methods := [.literal]
     conclusion := "存货人或仓单持有人任一适格。"
     scopeNote := "仅对象资格，不推定已通知。"
     supporting := [⟨sourceArt912, .relatedProvision, "第912条通知对象相同。"⟩]
     externalFacts := ["实际对象身份。"] },
    eligible⟩

@[legal_model] def damageTriggerBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt912, methods := [.literal]
     conclusion := "发现入库仓储物变质或其他损坏即满足本模型的损坏触发条件。"
     scopeNote := "第913条另需危及其他仓储物。"
     supporting := [⟨sourceArt913, .relatedProvision, "催告触发还需危险条件。"⟩]
     externalFacts := ["入库、发现及变质或其他损坏事实。"] },
    damageTrigger⟩

@[legal_model] def noticeDutyBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt912, methods := [.literal]
     conclusion := "发现符合条件的仓储物损坏触发及时通知义务。"
     scopeNote := "不以危及其他仓储物为前提；不推定履行或违约。"
     externalFacts := ["入库、发现及损坏事实。"] },
    noticeDuty⟩

@[legal_model] def demandDutyBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt913, methods := [.literal]
     conclusion := "发现符合条件的损坏且危及其他仓储物时触发催告义务。"
     scopeNote := "第一句独立触发读法，紧急程序是否替代催告仍待复核。"
     externalFacts := ["损坏、发现、危及其他仓储物的安全和正常保管。"] },
    demandDuty⟩

@[legal_model] def ordinaryDemandDutyBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt913, methods := [.systematic]
     conclusion := "程序替代读法只在非紧急分支保留通常催告义务。"
     scopeNote := "待复核解释，不为紧急处置增加先行催告条件。"
     externalFacts := ["危险与紧急性认定。"] },
    ordinaryDemandDuty⟩

@[legal_model] def emergencyPermissionBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt913, methods := [.literal]
     conclusion := "危险条件成立且情况紧急、具体措施必要时允许处置。"
     scopeNote := "仅本条授权；不要求已催告、等待答复或实际损失，不推定免责。"
     externalFacts := ["危险、紧急性、具体处置必要性。"] },
    emergencyPermission⟩

@[legal_model] def postDutyBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt913, methods := [.purposive]
     conclusion := "保护性读法下，实际紧急处置后仍负通知义务，即使措施并非必要。"
     scopeNote := "待复核解释；不将不必要处置变为有权处置。"
     externalFacts := ["危险、紧急性及实际处置。"] },
    postDuty⟩

@[legal_model] def authorizedPostDutyBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt913, methods := [.systematic]
     conclusion := "较窄读法将本条事后通知义务限于已经实施的授权处置。"
     scopeNote := "待复核解释；不排除其他法源下的通知义务。"
     externalFacts := ["危险、紧急性、必要性及实际处置。"] },
    authorizedPostDuty⟩

@[legal_model] def properDemandBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt913, methods := [.literal]
     conclusion := "向适格对象催告作出必要的处置。"
     scopeNote := "仅催告对象及内容条件；不推定履行其他义务。"
     externalFacts := ["实际对象及催告内容。"] },
    properDemand⟩

@[legal_model] def properNoticeBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt912, methods := [.literal]
     conclusion := "向适格对象及时通知仓储物损坏情况。"
     scopeNote := "仅一般通知履行条件，不替代处置后的通知。"
     externalFacts := ["实际对象、通知及时性及内容。"] },
    properNotice⟩

@[legal_model] def properPostBinding : CnLaw.LegalModel (Facts → Prop) :=
  ⟨{ source := sourceArt913, methods := [.literal]
     conclusion := "处置后及时向适格对象通知该情况。"
     scopeNote := "只核验对象、事后及时性和内容，不设固定期限。"
     externalFacts := ["实际对象、处置与通知先后、及时性及内容。"] },
    properPost⟩

@[legal_model] def positiveGround917Binding : CnLaw.LegalModel (LossFacts → Prop) :=
  ⟨{ source := sourceArt917, methods := [.literal]
     conclusion := "储存期内因保管不善造成仓储物毁损、灭失构成正向赔偿事由。"
     scopeNote := "仅第一句正向构成，不覆盖第二句免责、混合原因及金额；第913条授权不当然免责。"
     externalFacts := ["储存期间、保管不善及致损因果关系。"] },
    positiveGround917⟩

-- Connect the exact source-bound lists to the existing predicates.
example (r : Recipient) : eligible r ↔ r ∈ recipientBinding.expected := by
  cases r <;> simp [eligible, recipientBinding]

example (f : Facts) :
    properPost f ↔ eligible f.postTo ∧
      f.postTiming ∈ postTimingBinding.expected ∧ f.postDescribesSituation = true := by
  simp [properPost, postTimingBinding]

/-- Representative theorem covering all three Article 913 branches. -/
theorem art913_rules (f : Facts) :
    (demandDuty f ↔
      (f.admitted = true ∧
       f.discovered = true ∧
       (f.deterioration = true ∨ f.otherDamage = true)) ∧
      f.threatensOtherStorage = true) ∧
    (emergencyPermission f ↔
      demandDuty f ∧
      f.urgent = true ∧
      f.necessary = true) ∧
    (postDuty f ↔
      demandDuty f ∧
      f.urgent = true ∧
      f.acted = true) ∧
    (authorizedPostDuty f ↔
      emergencyPermission f ∧ f.acted = true) := by
  exact ⟨Iff.rfl, Iff.rfl, Iff.rfl, Iff.rfl⟩

/-- Either damage type suffices; absence of both does not. -/
theorem damage_kind_boundary (f : Facts)
    (ha : f.admitted = true)
    (hd : f.discovered = true) :
    noticeDuty
      { f with deterioration := true, otherDamage := false } ∧
    noticeDuty
      { f with deterioration := false, otherDamage := true } ∧
    ¬ noticeDuty
      { f with deterioration := false, otherDamage := false } := by
  exact
    ⟨⟨ha, hd, Or.inl rfl⟩,
     ⟨ha, hd, Or.inr rfl⟩,
     by simp [noticeDuty, damageTrigger]⟩

/-- Article 913 requires admission and discovery. -/
theorem admission_discovery_boundary (f : Facts) :
    ¬ demandDuty { f with admitted := false } ∧
    ¬ demandDuty { f with discovered := false } := by
  simp [demandDuty, damageTrigger]

/-- Article 912 can apply without the Article 913 danger. -/
theorem no_danger_only_notice (f : Facts)
    (hd : damageTrigger f)
    (hn : f.threatensOtherStorage = false) :
    noticeDuty f ∧
    ¬ demandDuty f ∧
    ¬ emergencyPermission f ∧
    ¬ postDuty f := by
  have hn' : ¬ demandDuty f := by
    simp [demandDuty, hn]
  exact ⟨hd, hn', fun h => hn' h.1, fun h => hn' h.1⟩

/-- Changing only danger changes Article 913, not Article 912. -/
theorem danger_boundary (f : Facts)
    (hd : damageTrigger f) :
    noticeDuty { f with threatensOtherStorage := true } ∧
    noticeDuty { f with threatensOtherStorage := false } ∧
    demandDuty { f with threatensOtherStorage := true } ∧
    ¬ demandDuty { f with threatensOtherStorage := false } := by
  exact
    ⟨hd, hd, ⟨hd, rfl⟩,
     by simp [demandDuty]⟩

/-- Urgency changes permission, not the first-sentence trigger. -/
theorem urgency_boundary (f : Facts)
    (hg : demandDuty f)
    (hn : f.necessary = true) :
    emergencyPermission { f with urgent := true } ∧
    ¬ emergencyPermission { f with urgent := false } ∧
    demandDuty { f with urgent := true } ∧
    ordinaryDemandDuty { f with urgent := false } ∧
    ¬ ordinaryDemandDuty { f with urgent := true } := by
  exact
    ⟨⟨hg, rfl, hn⟩,
     by simp [emergencyPermission],
     hg,
     ⟨hg, rfl⟩,
     by simp [ordinaryDemandDuty]⟩

/--
Necessity limits authority. Under the protective reading,
unnecessary actual disposition does not erase notification.
The narrower reading gives a different result.
-/
theorem necessity_boundary (f : Facts)
    (hg : demandDuty f)
    (hu : f.urgent = true)
    (ha : f.acted = true) :
    emergencyPermission { f with necessary := true } ∧
    ¬ emergencyPermission { f with necessary := false } ∧
    postDuty { f with necessary := false } ∧
    ¬ authorizedPostDuty { f with necessary := false } := by
  exact
    ⟨⟨hg, hu, rfl⟩,
     by simp [emergencyPermission],
     ⟨hg, hu, ha⟩,
     by simp [authorizedPostDuty, emergencyPermission]⟩

/-- Permission does not imply actual disposition. -/
theorem action_boundary (f : Facts)
    (hp : emergencyPermission f) :
    emergencyPermission { f with acted := false } ∧
    postDuty { f with acted := true } ∧
    ¬ postDuty { f with acted := false } := by
  exact
    ⟨hp, ⟨hp.1, hp.2.1, rfl⟩,
     by simp [postDuty]⟩

/-- Prior demand is not a condition of emergency permission. -/
theorem permission_without_prior_demand (f : Facts)
    (hp : emergencyPermission f) :
    emergencyPermission { f with demandTo := .none } ∧
    ¬ properDemand { f with demandTo := .none } := by
  exact ⟨hp, by simp [properDemand, eligible]⟩

/-- Both statutory recipients qualify; mere contact does not. -/
theorem demand_recipient_content_boundary (f : Facts) :
    properDemand
      { f with demandTo := .depositor,
               demandsNecessaryDisposition := true } ∧
    properDemand
      { f with demandTo := .receiptHolder,
               demandsNecessaryDisposition := true } ∧
    ¬ properDemand
      { f with demandTo := .other,
               demandsNecessaryDisposition := true } ∧
    ¬ properDemand
      { f with demandTo := .depositor,
               demandsNecessaryDisposition := false } := by
  simp [properDemand, eligible]

/-- Article 912 notification has independent fulfillment conditions. -/
theorem ordinary_notice_boundary (f : Facts) :
    properNotice
      { f with noticeTo := .receiptHolder,
               noticeTimely := true,
               noticeDescribesDamage := true } ∧
    ¬ properNotice
      { f with noticeTo := .receiptHolder,
               noticeTimely := false,
               noticeDescribesDamage := true } ∧
    ¬ properNotice
      { f with noticeTo := .other,
               noticeTimely := true,
               noticeDescribesDamage := true } := by
  simp [properNotice, eligible]

/-- Before, late and absent notification do not satisfy the post duty. -/
theorem post_timing_boundary (f : Facts)
    (hr : eligible f.postTo)
    (hc : f.postDescribesSituation = true) :
    properPost { f with postTiming := .afterTimely } ∧
    ¬ properPost { f with postTiming := .before } ∧
    ¬ properPost { f with postTiming := .afterLate } ∧
    ¬ properPost { f with postTiming := .none } := by
  exact
    ⟨⟨hr, rfl, hc⟩,
     by simp [properPost],
     by simp [properPost],
     by simp [properPost]⟩

/-- Subsequent notification requires an eligible recipient and content. -/
theorem post_recipient_content_boundary (f : Facts) :
    properPost
      { f with postTo := .depositor,
               postTiming := .afterTimely,
               postDescribesSituation := true } ∧
    properPost
      { f with postTo := .receiptHolder,
               postTiming := .afterTimely,
               postDescribesSituation := true } ∧
    ¬ properPost
      { f with postTo := .other,
               postTiming := .afterTimely,
               postDescribesSituation := true } ∧
    ¬ properPost
      { f with postTo := .receiptHolder,
               postTiming := .afterTimely,
               postDescribesSituation := false } := by
  simp [properPost, eligible]

/-- A compliant ordinary notification does not replace a later notice. -/
theorem notice_not_post (f : Facts)
    (hn : properNotice f)
    (hp : postDuty f) :
    properNotice { f with postTiming := .before } ∧
    postDuty { f with postTiming := .before } ∧
    ¬ properPost { f with postTiming := .before } := by
  exact ⟨hn, hp, by simp [properPost]⟩

/--
Article 913 permission is compatible with either presence
or absence of the positive Article 917 compensation ground.
-/
theorem compensation_independent (f : Facts)
    (hp : emergencyPermission f)
    (l : LossFacts)
    (hs : l.inStoragePeriod = true) :
    (emergencyPermission f ∧
      positiveGround917
        { l with poorCustodyCausedDamageOrLoss := true }) ∧
    (emergencyPermission f ∧
      ¬ positiveGround917
        { l with poorCustodyCausedDamageOrLoss := false }) := by
  exact
    ⟨⟨hp, hs, rfl⟩,
     ⟨hp, by simp [positiveGround917]⟩⟩

open CnLaw.Interpretation

/-- Compare readings on the same discovered damage to admitted goods.
Danger, urgency and necessity remain inputs to the rules. -/
@[legal_model] private def comparison (key title : String) (method : Method)
    (rule : Facts → Prop) : Candidate Facts where
  id := key
  provisionId := "cn_03_001:913"
  methods := [method]
  basis := {
    kind := .counterfactualOrDraft
    sourceTitle := title
    scopeNote := "Article 913 comparison for legal review only."
  }
  status := .unverified
  applies := damageTrigger
  holds := rule

@[legal_model] def demandCandidate : Candidate Facts :=
  comparison "warehouse-demand" "Art. 913 sentence 1 in isolation"
    .literal demandDuty

@[legal_model] def ordinaryDemandCandidate : Candidate Facts :=
  comparison "warehouse-ordinary-demand" "Art. 913 emergency procedure as a substitute"
    .systematic ordinaryDemandDuty

@[legal_model] def postCandidate : Candidate Facts :=
  comparison "warehouse-post" "Art. 913 notice to protect recipients after action"
    .purposive postDuty

@[legal_model] def authorizedPostCandidate : Candidate Facts :=
  comparison "warehouse-authorized-post" "Art. 913 notice linked to authorized action"
    .systematic authorizedPostDuty

/-! Bind the actual review candidates, reusing their rule readings.
The Candidate values retain the original unverified status and comparison domain. -/
@[legal_model] def demandCandidateBinding : CnLaw.LegalModel (Candidate Facts) :=
  ⟨demandDutyBinding.reading, demandCandidate⟩

@[legal_model] def ordinaryDemandCandidateBinding : CnLaw.LegalModel (Candidate Facts) :=
  ⟨ordinaryDemandDutyBinding.reading, ordinaryDemandCandidate⟩

@[legal_model] def postCandidateBinding : CnLaw.LegalModel (Candidate Facts) :=
  ⟨postDutyBinding.reading, postCandidate⟩

@[legal_model] def authorizedPostCandidateBinding : CnLaw.LegalModel (Candidate Facts) :=
  ⟨authorizedPostDutyBinding.reading, authorizedPostCandidate⟩

/-- The custodian acted in an emergency, but the measure was unnecessary. -/
@[legal_auxiliary "Concrete input facts for nonempty disagreement witnesses, not a legal rule"]
def emergencyWitness : Facts where
  admitted := true
  discovered := true
  deterioration := true
  otherDamage := false
  threatensOtherStorage := true
  urgent := true
  necessary := false
  acted := true
  demandTo := .none
  demandsNecessaryDisposition := false
  noticeTo := .none
  noticeTimely := false
  noticeDescribesDamage := false
  postTo := .none
  postTiming := .none
  postDescribesSituation := false

private theorem witness_damage : damageTrigger emergencyWitness :=
  ⟨rfl, rfl, Or.inl rfl⟩

/-- Keep the emergency but make the measure necessary to isolate demand. -/
theorem demand_disagreement :
    DisagreeOn damageTrigger demandCandidate.holds ordinaryDemandCandidate.holds := by
  let f := { emergencyWitness with necessary := true }
  have h := urgency_boundary f ⟨witness_damage, rfl⟩ rfl
  exact ⟨f, witness_damage, Or.inl ⟨h.2.2.1, h.2.2.2.2⟩⟩

theorem post_disagreement :
    DisagreeOn damageTrigger postCandidate.holds authorizedPostCandidate.holds := by
  have h := necessity_boundary emergencyWitness ⟨witness_damage, rfl⟩ rfl rfl
  exact ⟨emergencyWitness, witness_damage, Or.inl h.2.2⟩

theorem candidates_not_current :
    demandCandidate.isCurrent = false ∧ ordinaryDemandCandidate.isCurrent = false ∧
    postCandidate.isCurrent = false ∧ authorizedPostCandidate.isCurrent = false :=
  ⟨rfl, rfl, rfl, rfl⟩

/-! ## Regression through the bound model values -/

-- A qualifying danger without urgency triggers the demand, not emergency permission.
example :
    demandDutyBinding.expected { emergencyWitness with urgent := false } ∧
    ¬ emergencyPermissionBinding.expected { emergencyWitness with urgent := false } := by
  exact ⟨⟨witness_damage, rfl⟩,
    by simp [emergencyPermissionBinding, emergencyPermission, emergencyWitness]⟩

-- Authorized action triggers notification; permission does not require prior demand.
example :
    emergencyPermissionBinding.expected { emergencyWitness with necessary := true } ∧
    postDutyBinding.expected { emergencyWitness with necessary := true } ∧
    authorizedPostDutyBinding.expected { emergencyWitness with necessary := true } ∧
    ¬ properDemandBinding.expected { emergencyWitness with necessary := true } := by
  exact ⟨⟨⟨witness_damage, rfl⟩, rfl, rfl⟩,
    ⟨⟨witness_damage, rfl⟩, rfl, rfl⟩,
    ⟨⟨⟨witness_damage, rfl⟩, rfl, rfl⟩, rfl⟩,
    by simp [properDemandBinding, properDemand, eligible, emergencyWitness]⟩

-- An unnecessary emergency action separates the two notification readings.
example :
    ¬ emergencyPermissionBinding.expected emergencyWitness ∧
    postDutyBinding.expected emergencyWitness ∧
    ¬ authorizedPostDutyBinding.expected emergencyWitness := by
  exact (necessity_boundary emergencyWitness ⟨witness_damage, rfl⟩ rfl rfl).2

-- A timely post-action notice and a late one are different on the same facts.
example :
    properPostBinding.expected
      { emergencyWitness with
        postTo := .receiptHolder
        postTiming := .afterTimely
        postDescribesSituation := true } ∧
    ¬ properPostBinding.expected
      { emergencyWitness with
        postTo := .receiptHolder
        postTiming := .afterLate
        postDescribesSituation := true } := by
  simp [properPostBinding, properPost, eligible]

-- Both original interpretive disagreements also follow the bound candidates.
example : DisagreeOn damageTrigger demandCandidateBinding.expected.holds
    ordinaryDemandCandidateBinding.expected.holds := demand_disagreement

example : DisagreeOn damageTrigger postCandidateBinding.expected.holds
    authorizedPostCandidateBinding.expected.holds := post_disagreement

/-! ## 逐条原文—规则机器核验投影（NormVerify：《民法典》第 912、913 条） -/

open CnLaw.LegalModel

/-- 《民法典》第 912、913 条仓储物损坏一般通知、危及安全催告与紧急处置及事后通知规范要素。 -/
@[legal_model, legal_non_action]
inductive WarehouseUrgencyNormClause where
  | art912DamageDiscoveryCond
  | art912TimelyNoticeDuty
  | art913DangerDiscoveryCond
  | art913DemandNecessaryDisposition
  | art913UrgencyCond
  | art913EmergencyNecessaryDisposition
  | art913PostNoticeProviso
  | art913PostTimelyNoticeDuty
  deriving DecidableEq, Repr

@[legal_model] def art912Clauses : CnLaw.LegalModel (List WarehouseUrgencyNormClause) :=
  sourceArt912.literalModel
    "第912条规定保管人发现入库仓储物有变质或其他损坏时应当及时通知存货人或仓单持有人。"
    "对应本模块 noticeDutyBinding 与 properNoticeBinding。"
    [.art912DamageDiscoveryCond, .art912TimelyNoticeDuty]

@[legal_model] def art912ClausesMapping : EnumerationMapping art912Clauses :=
  art912Clauses.mapAtoms
    [("保管人发现入库仓储物有变质或者其他损坏的", .art912DamageDiscoveryCond),
     ("应当及时通知存货人或者仓单持有人", .art912TimelyNoticeDuty)]

@[norm_projection] def art912Projection : EnumerationProjection art912Clauses :=
  art912ClausesMapping.statement .duty "保管人"
    (prerequisites := ["发现入库仓储物有变质或者其他损坏"])
    (proceduralTiming := some "发现时")
    (decode := fun text => do
      let core ← art912ClausesMapping.decodeWrapped "应当" "" text
      let cond ← art912ClausesMapping.decode "保管人发现入库仓储物有变质或者其他损坏的"
      return cond ++ core)
    (variants := [(fun t => t.replace "仓单持有人" "承运人", none)])
    (wrongActors := ["存货人"])

@[legal_model] def art913r0Clauses : CnLaw.LegalModel (List WarehouseUrgencyNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 913, "1"⟩,
      "保管人发现入库仓储物有变质或者其他损坏，危及其他仓储物的安全和正常保管的，应当催告存货人或者仓单持有人作出必要的处置。"⟩
    "第913条第1句规定危及其他仓储物安全和正常保管时保管人应当催告作出必要处置。"
    "对应本模块 demandDutyBinding 与 properDemandBinding。"
    [.art913DangerDiscoveryCond, .art913DemandNecessaryDisposition]

@[legal_model] def art913r0Mapping : EnumerationMapping art913r0Clauses :=
  art913r0Clauses.mapAtoms
    [("保管人发现入库仓储物有变质或者其他损坏，危及其他仓储物的安全和正常保管的", .art913DangerDiscoveryCond),
     ("应当催告存货人或者仓单持有人作出必要的处置", .art913DemandNecessaryDisposition)]

@[norm_projection] def art913r0Projection : EnumerationProjection art913r0Clauses :=
  art913r0Mapping.statement .duty "保管人"
    (prerequisites := ["发现入库仓储物有变质或者其他损坏，危及其他仓储物的安全和正常保管"])
    (decode := fun text => do
      let core ← art913r0Mapping.decodeWrapped "应当" "" text
      let cond ← art913r0Mapping.decode "保管人发现入库仓储物有变质或者其他损坏，危及其他仓储物的安全和正常保管的"
      return cond ++ core)
    (variants := [(fun t => t.replace "必要的处置" "任意处置", none)])
    (wrongActors := ["存货人"])

@[legal_model] def art913r1Clauses : CnLaw.LegalModel (List WarehouseUrgencyNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 913, "1"⟩,
      "因情况紧急，保管人可以作出必要的处置；但是，事后应当将该情况及时通知存货人或者仓单持有人。"⟩
    "第913条第2句规定因情况紧急保管人可以作出必要的处置，并附带事后及时通知但书。"
    "对应本模块 emergencyPermissionBinding；但书义务另由 art913r2Projection 独立核验。"
    [.art913UrgencyCond, .art913EmergencyNecessaryDisposition, .art913PostNoticeProviso, .art913PostTimelyNoticeDuty]

@[legal_model] def art913r1Mapping : EnumerationMapping art913r1Clauses :=
  art913r1Clauses.mapAtoms
    [("因情况紧急", .art913UrgencyCond),
     ("保管人可以作出必要的处置", .art913EmergencyNecessaryDisposition),
     ("但是", .art913PostNoticeProviso),
     ("事后应当将该情况及时通知存货人或者仓单持有人", .art913PostTimelyNoticeDuty)]

@[norm_projection] def art913r1Projection : EnumerationProjection art913r1Clauses :=
  art913r1Mapping.statement .permission "保管人"
    (prerequisites := ["因情况紧急"])
    (decode := fun text => do
      let core ← art913r1Mapping.decodeWrapped "保管人可以" "" text
      let cond ← art913r1Mapping.decode "因情况紧急"
      let prov ← art913r1Mapping.decode "但是"
      let post ← art913r1Mapping.decode "事后应当将该情况及时通知存货人或者仓单持有人"
      return cond ++ core ++ prov ++ post)
    (variants := [(fun t => t.replace "必要的处置" "随意销毁", none)])
    (wrongActors := ["存货人"])

@[legal_model] def art913r2Clauses : CnLaw.LegalModel (List WarehouseUrgencyNormClause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 913, "1"⟩,
      "但是，事后应当将该情况及时通知存货人或者仓单持有人。"⟩
    "第913条第2句但书规定紧急处置后应当将该情况及时通知存货人或者仓单持有人。"
    "对应本模块 postDutyBinding、authorizedPostDutyBinding 与 properPostBinding。"
    [.art913PostNoticeProviso, .art913PostTimelyNoticeDuty]

@[legal_model] def art913r2Mapping : EnumerationMapping art913r2Clauses :=
  art913r2Clauses.mapAtoms
    [("但是", .art913PostNoticeProviso),
     ("事后应当将该情况及时通知存货人或者仓单持有人", .art913PostTimelyNoticeDuty)]

@[norm_projection] def art913r2Projection : EnumerationProjection art913r2Clauses :=
  art913r2Mapping.statement .duty "保管人"
    (prerequisites := ["作出必要的处置后"])
    (proceduralTiming := some "事后及时")
    (decode := fun text => do
      let core ← art913r2Mapping.decodeWrapped "事后应当" "" text
      let prov ← art913r2Mapping.decode "但是"
      return prov ++ core)
    (variants := [(fun t => t.replace "及时通知" "事后忽略", none)])
    (wrongActors := ["存货人"])

end CnLaw.Semantics.WarehouseUrgency
