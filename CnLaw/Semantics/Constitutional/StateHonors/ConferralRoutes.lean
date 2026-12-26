import CnLaw.Semantics.Constitutional.StateHonors.EstablishmentAndConferral

/-!
# 《中华人民共和国国家勋章和国家荣誉称号法》第六至八条
[主席令第三十八号及全文](https://www.nosta.gov.cn/pc/zh/gjkjjl/zcfg/39.shtml)
2015-12-27 通过并公布，2016-01-01 施行。对同一拟授或已授荣誉，分别询问
常规颁授的履行证据和国事活动中直接授予的许可。两者不能相互替证。
-/

namespace CnLaw.Semantics.Constitutional.StateHonors.ConferralEvidence
open CnLaw CnLaw.Organization CnLaw.LegalModel
open CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitutional.StateHonors.EstablishmentAndConferral

@[legal_model] def decidingOffice : LegalModel (List OrgId) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_041", "2015-12-27"⟩ (.ordinary 6) "1"
    "全国人民代表大会常务委员会决定授予国家勋章和国家荣誉称号。").literalModel
    "核对常规授予决定的机关。" "不审查议案、表决程序或实体资格。"
    decisionAuthority.expected

@[legal_model] def officeMap : EnumerationMapping decidingOffice :=
  decidingOffice.mapSingle "全国人民代表大会常务委员会决定授予国家勋章和国家荣誉称号"

@[legal_model, legal_organization_use] def officeRefs : OrganizationReferences officeMap :=
  officeMap.uniformOrgId npcscOrgId

@[norm_projection] def officeProjection : EnumerationProjection decidingOffice :=
  officeMap.subject .authority "决定授予国家勋章和国家荣誉称号"
    (decode := officeMap.decodeWrapped "" "决定授予国家勋章和国家荣誉称号")
    (variants := [(fun _ => "中华人民共和国主席", none)])

@[legal_model] structure DecisionEvidence where
  issuer : Option OrgId
  adopted : FactStatus
  sameRecipient : FactStatus
  /-- 核到具体荣誉，国家荣誉称号须核到同一名称。 -/
  sameHonor : FactStatus

/-- 一份被援引的决定。机关不明与已知无决定分别编码。 -/
@[legal_model] def matchingDecision : LegalModel (DecisionEvidence → FactStatus) :=
  decidingOffice.withExpected (fun d =>
    let authorized := match d.issuer with
      | none => FactStatus.undetermined
      | some o => FactStatus.ofBool (decidingOffice.expected.contains o)
    authorized.and (d.adopted.and (d.sameRecipient.and d.sameHonor)))
    (conclusion := "仅全国人大常委会已作出的同人同项授予决定可以匹配。")
    (scopeNote := "逐份检查决定指向，不从未提交文件推定未作决定。")

theorem decision_match_iff (d : DecisionEvidence) :
    (matchingDecision.expected d = .established ↔
      d.issuer = some npcscOrgId ∧ d.adopted = .established ∧
      d.sameRecipient = .established ∧ d.sameHonor = .established) ∧
    (matchingDecision.expected d = .negated ↔
      (∃ o, d.issuer = some o ∧ o ≠ npcscOrgId) ∨ d.adopted = .negated ∨
      d.sameRecipient = .negated ∨ d.sameHonor = .negated) := by
  cases d with
  | mk issuer a r h =>
    cases issuer <;>
      simp [matchingDecision, LegalModel.withExpected, decidingOffice, decisionAuthority,
        LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and_eq_established_iff,
        FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_established_iff,
        FactStatus.ofBool_eq_negated_iff]

@[legal_model] def performance : LegalModel (List CnLaw.Semantics.Shared.ActionVocabulary.Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_041", "2015-12-27"⟩ (.ordinary 7) "1"
    "中华人民共和国主席根据全国人民代表大会常务委员会的决定，向国家勋章和国家荣誉称号获得者授予国家勋章、国家荣誉称号奖章，签发证书。").literalModel
    "国家主席依决定对获得者实施颁授和签发证书两项行为。"
    "核对常规履行，不评价直接授予是否另需证书。"
    (conferralElements.expected.flatMap conferralElementActionAdapter.expected)
    (methods := [.literal, .systematic])
    (supporting := [decidingOffice.asRelatedSupport "第六条指定决定机关。"])

@[legal_model] def performanceMap : EnumerationMapping performance :=
  performance.mapSingleExplicit "中华人民共和国主席根据全国人民代表大会常务委员会的决定，向国家勋章和国家荣誉称号获得者授予国家勋章、国家荣誉称号奖章，签发证书"
    [.award, .sign, .issue]

@[norm_projection] def performanceProjection : EnumerationProjection performance :=
  performanceMap.statement .duty "中华人民共和国主席"
    (decode := performanceMap.decodeExact
      "根据全国人民代表大会常务委员会的决定，向获得者授予国家勋章、国家荣誉称号奖章，签发证书"
      "中华人民共和国主席根据全国人民代表大会常务委员会的决定，向国家勋章和国家荣誉称号获得者授予国家勋章、国家荣誉称号奖章，签发证书")
    (prerequisites := ["根据全国人民代表大会常务委员会的决定"])
    (variants := [(fun _ => "根据全国人民代表大会常务委员会的决定，向获得者授予国家勋章、国家荣誉称号奖章", none)])

/-- relied 表示颁授实际依据所核决定，不能仅凭决定存在推定。 -/
@[legal_model] def regularCompletion :
    LegalModel (DecisionEvidence → OrgId → FactStatus → (ConferralElement → FactStatus) → FactStatus) :=
  performance.withExpected (fun d actor relied done =>
    regularConferralModel.expected
      ⟨actor, (matchingDecision.expected d).and relied,
       done .conferMedalOrBadge, done .signAndIssueCertificate⟩)
    (conclusion := "匹配的决定实际作为依据，且主席颁授并签发证书，方确认常规履行完备。")

theorem regular_completion_iff (d : DecisionEvidence) (actor : OrgId) (relied : FactStatus)
    (done : ConferralElement → FactStatus) :
    (regularCompletion.expected d actor relied done = .established ↔
      actor = presidencyOrgId ∧
      ((d.issuer = some npcscOrgId ∧ d.adopted = .established ∧
        d.sameRecipient = .established ∧ d.sameHonor = .established) ∧ relied = .established) ∧
      done .conferMedalOrBadge = .established ∧ done .signAndIssueCertificate = .established) ∧
    (regularCompletion.expected d actor relied done = .negated ↔
      actor ≠ presidencyOrgId ∨
      (((∃ o, d.issuer = some o ∧ o ≠ npcscOrgId) ∨ d.adopted = .negated ∨
        d.sameRecipient = .negated ∨ d.sameHonor = .negated) ∨ relied = .negated) ∨
      done .conferMedalOrBadge = .negated ∨ done .signAndIssueCertificate = .negated) := by
  simpa only [regularCompletion, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, (decision_match_iff d).1, (decision_match_iff d).2] using
    art7_regular_conferral_iff ⟨actor, (matchingDecision.expected d).and relied,
      done .conferMedalOrBadge, done .signAndIssueCertificate⟩

@[legal_model] def directAward : LegalModel (List AwardItemKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_041", "2015-12-27"⟩ (.ordinary 8) "1"
    "中华人民共和国主席进行国事活动，可以直接授予外国政要、国际友人等人士“友谊勋章”。").literalModel
    "国事活动中直接授予限于友谊勋章，另核该勋章的实体条件。"
    "可以直接授予不产生必授义务，不推定已颁授。"
    [.friendshipMedal]
    (methods := [.literal, .systematic])
    (supporting := [.related (LawSource.SourceText.inEdition ⟨"cn_02_041", "2015-12-27"⟩
      (.ordinary 3) "2"
      "国家设立“友谊勋章”，授予在我国社会主义现代化建设和促进中外交流合作、维护世界和平中作出杰出贡献的外国人。")
      "依第三条第二款并读，直接授予不免除外国人身份及杰出贡献条件。",
      performance.asRelatedSupport "第七条常规颁授所据决定不作为直接授予的前提。"])
    (externalFacts := ["杰出贡献与等人士范围分别外部核定。"])

@[legal_model] def directMap : EnumerationMapping directAward :=
  directAward.mapSingle "中华人民共和国主席进行国事活动，可以直接授予外国政要、国际友人等人士“友谊勋章”"

@[norm_projection] def directProjection : EnumerationProjection directAward :=
  directMap.statement .permission "中华人民共和国主席"
    (decode := directMap.decodeWrapped "中华人民共和国主席进行国事活动，可以")
    (prerequisites := ["进行国事活动"])
    (proceduralTiming := some "进行国事活动时")
    (variants := [(fun _ => "直接授予外国政要、国际友人等人士“共和国勋章”", none)])

-- 对照固定抽取的主体或事项字段，确认缺项和换奖项不能解码成原规则。
example :
    officeProjection.decode "全国人民代表大会常务委员会" = some [npcscOrgId] ∧
    officeProjection.decode "中华人民共和国主席" = none ∧
    performanceProjection.decode
      "根据全国人民代表大会常务委员会的决定，向获得者授予国家勋章、国家荣誉称号奖章，签发证书" =
      some [.award, .sign, .issue] ∧
    performanceProjection.decode
      "根据全国人民代表大会常务委员会的决定，向获得者授予国家勋章、国家荣誉称号奖章" = none ∧
    directProjection.decode "直接授予外国政要、国际友人等人士“友谊勋章”" = some [.friendshipMedal] ∧
    directProjection.decode "直接授予外国政要、国际友人等人士“共和国勋章”" = none := by
  decide +kernel

/-- contribution 是第三条第二款所述领域的杰出贡献，不从外国政要身份推出。 -/
@[legal_model] def directPermission :
    LegalModel (DirectConferralFacts → FactStatus → FactStatus) :=
  directAward.withExpected (fun c contribution =>
    (directConferralModel.expected c).and contribution)
    (conclusion := "直接通道条件与杰出贡献均成立，才确认本专题所核的授予许可。")

theorem direct_permission_iff (c : DirectConferralFacts) (contribution : FactStatus) :
    (directPermission.expected c contribution = .established ↔
      (c.actor = presidencyOrgId ∧ c.duringStateAffairs = .established ∧
       c.awardKind = .friendshipMedal ∧ c.isForeignNational = .established ∧
       (c.recipientKind .foreignDignitary = .established ∨
        c.recipientKind .internationalFriend = .established ∨
        c.otherQualifiedRecipient = .established)) ∧ contribution = .established) ∧
    (directPermission.expected c contribution = .negated ↔
      (c.actor ≠ presidencyOrgId ∨ c.duringStateAffairs = .negated ∨
       c.awardKind ≠ .friendshipMedal ∨ c.isForeignNational = .negated ∨
       (c.recipientKind .foreignDignitary = .negated ∧
        c.recipientKind .internationalFriend = .negated ∧
        c.otherQualifiedRecipient = .negated)) ∨ contribution = .negated) := by
  simp only [directPermission, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, (art8_direct_conferral_iff c).1, (art8_direct_conferral_iff c).2,
    and_self]

/-- 贡献待核时，直接通道已被排除才可作否定判断。 -/
theorem contribution_pending (c : DirectConferralFacts) :
    directPermission.expected c .undetermined = .undetermined ↔
      directConferralModel.expected c ≠ .negated := by
  change (directConferralModel.expected c).and .undetermined = .undetermined ↔ _
  cases directConferralModel.expected c <;> decide

/-- 无决定时，即便直接许可成立，也不能据此认定常规履行完备。 -/
theorem separate_routes (c : DirectConferralFacts) (d : DecisionEvidence)
    (relied : FactStatus) (done : ConferralElement → FactStatus)
    (noDecision : d.adopted = .negated) (channel : directConferralModel.expected c = .established)
    (contribution : FactStatus) :
    regularCompletion.expected d c.actor relied done = .negated ∧
      directPermission.expected c contribution = contribution := by
  constructor
  · apply (regular_completion_iff d c.actor relied done).2.mpr
    exact Or.inr (Or.inl (Or.inl (Or.inr (Or.inl noDecision))))
  · change (directConferralModel.expected c).and contribution = contribution
    rw [channel]
    cases contribution <;> decide

-- 机关待核时逐一改变获授人、证书和机关证据。
example :
    let d : DecisionEvidence := ⟨none, .established, .established, .established⟩
    let check := fun e => regularCompletion.expected e presidencyOrgId .established
    check d (fun _ => .established) = .undetermined ∧
    check {d with sameRecipient := .negated} (fun _ => .established) = .negated ∧
    check d (fun | .conferMedalOrBadge => .established | .signAndIssueCertificate => .negated)
      = .negated ∧
    check {d with issuer := some presidencyOrgId} (fun _ => .established) = .negated ∧
    check {d with issuer := some npcscOrgId} (fun _ => .established) = .established := by decide

-- 已查到常委会决定，仍须核对具体荣誉和实际依据。
example :
    let d : DecisionEvidence := ⟨some npcscOrgId, .established, .established, .established⟩
    let check := fun e relied => regularCompletion.expected e presidencyOrgId relied (fun _ => .established)
    check d .undetermined = .undetermined ∧ check d .negated = .negated ∧
    check {d with sameHonor := .negated} .established = .negated := by decide

-- 两类明列身份均未成立，单独核对“等人士”、贡献及奖项。
example :
    let c : DirectConferralFacts := ⟨presidencyOrgId, .established, .friendshipMedal,
      .established, fun _ => .negated, .established⟩
    directPermission.expected c .established = .established ∧
    directPermission.expected c .undetermined = .undetermined ∧
    directPermission.expected c .negated = .negated ∧
    directPermission.expected {c with otherQualifiedRecipient := .undetermined}
      .established = .undetermined ∧
    directPermission.expected {c with awardKind := .republicMedal}
      .undetermined = .negated := by decide

-- 同一外国政要在国事活动中，未作决定与受奖人资格并不矛盾。
example :
    let c : DirectConferralFacts := ⟨presidencyOrgId, .established, .friendshipMedal,
      .established, fun | .foreignDignitary => .established | _ => .undetermined, .undetermined⟩
    let d : DecisionEvidence := ⟨none, .negated, .undetermined, .undetermined⟩
    regularCompletion.expected d c.actor .undetermined (fun _ => .established) = .negated ∧
    directPermission.expected c .established = .established ∧
    directPermission.expected c .undetermined = .undetermined ∧
    directPermission.expected {c with isForeignNational := .negated} .established = .negated ∧
    directPermission.expected {c with duringStateAffairs := .negated} .established = .negated := by
  decide

end CnLaw.Semantics.Constitutional.StateHonors.ConferralEvidence
