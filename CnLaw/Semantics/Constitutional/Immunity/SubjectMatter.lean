import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 外国国家在中国法院的管辖豁免例外

《中华人民共和国外国国家豁免法》第7、8、10至12条，2023年9月1日通过，2024年1月1日施行。
原文见 https://www.mfa.gov.cn/web/wjb_673085/zfxxgk_674865/zcfg/fl/202309/t20230901_11137076.shtml

第3至6条和第9条由同目录 JurisdictionConsent 核对。这里逐条检验例外的要件。
一条路径被排除不代表外国国家享有豁免。其他例外、条约与对等规则仍须单独检验。
每次以中国法院面前同一外国国家、同一请求为限。国家身份、交易定性与证据均由外部核实。
-/

namespace CnLaw.Semantics.Constitutional.Immunity.SubjectMatter

open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

/-! ## 第7条　商业性质、地域联系与审查方法 -/

@[legal_model] structure Activity where
  sovereignPower : FactStatus
  goodsOrServices : FactStatus
  investment : FactStatus
  lending : FactStatus
  otherCommercial : FactStatus

@[legal_model] def commercial : LegalModel (Activity → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 7) "2"
      "本法所称商业活动是指非行使主权权力的关于货物或者服务的交易、投资、借贷以及其他商业性质的行为。中华人民共和国的法院在认定一项行为是否属于商业活动时，应当综合考虑该行为的性质和目的。")
    "排除行使主权权力，再核对交易、投资、借贷及其他商业性质行为。"
    "各类性质是对同一行为的认定，不能仅以外国国家为一方就肯定或否定其商业性。"
    (fun a => a.sovereignPower.not.and
      (a.goodsOrServices.or (a.investment.or (a.lending.or a.otherCommercial))))
    (externalFacts := ["行为性质、目的、是否行使主权权力及所属类别。"])

theorem commercial_iff (a : Activity) :
    (commercial.expected a = .established ↔
      a.sovereignPower = .negated ∧ (a.goodsOrServices = .established ∨
        a.investment = .established ∨ a.lending = .established ∨ a.otherCommercial = .established)) ∧
    (commercial.expected a = .negated ↔
      a.sovereignPower = .established ∨ (a.goodsOrServices = .negated ∧
        a.investment = .negated ∧ a.lending = .negated ∧ a.otherCommercial = .negated)) := by
  simp only [commercial, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, and_self]

@[legal_model] def consideredBoth : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 7) "2"
      "本法所称商业活动是指非行使主权权力的关于货物或者服务的交易、投资、借贷以及其他商业性质的行为。中华人民共和国的法院在认定一项行为是否属于商业活动时，应当综合考虑该行为的性质和目的。")
    "认定商业活动时综合考虑行为的性质和目的。"
    "只问两方面是否均纳入综合考量，不规定权重，也不据此认定行为必然具有商业性。"
    (fun nature purpose => nature.and purpose)

theorem considerations_iff (n p : FactStatus) :
    (consideredBoth.expected n p = .established ↔ n = .established ∧ p = .established) ∧
    (consideredBoth.expected n p = .negated ↔ n = .negated ∨ p = .negated) :=
  ⟨FactStatus.and_eq_established_iff n p, FactStatus.and_eq_negated_iff n p⟩

@[legal_model] structure Transaction where
  act : Activity
  otherStateParty : FactStatus
  claimArisesFromAct : FactStatus
  inChina : FactStatus
  abroad : FactStatus
  directEffectInChina : FactStatus

@[legal_model] def transaction : LegalModel (Transaction → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 7) "1"
      "外国国家与包括中华人民共和国在内的其他国家的组织或者个人进行的商业活动，在中华人民共和国领域内发生，或者虽然发生在中华人民共和国领域外但在中华人民共和国领域内产生直接影响的，对于该商业活动引起的诉讼，该外国国家在中华人民共和国的法院不享有管辖豁免。")
    "相对方、诉讼关联和商业性成立时，境内发生，或境外发生并在境内产生直接影响，适用本条的例外。"
    "相对方为其他国家的组织或者个人，包括中国的组织或者个人。境内发生这一路不再要求直接影响。"
    (fun t => t.otherStateParty.and (t.claimArisesFromAct.and ((commercial.expected t.act).and
      (t.inChina.or (t.abroad.and t.directEffectInChina)))))
    (supporting := [⟨commercial.reading.source, .relatedProvision, "商业活动按第二款核实。"⟩])
    (externalFacts := ["当事人关系、请求来源、境内和境外的发生事实及境内直接影响。"])

theorem transaction_iff (t : Transaction) :
    (transaction.expected t = .established ↔
      t.otherStateParty = .established ∧ t.claimArisesFromAct = .established ∧
      commercial.expected t.act = .established ∧
      (t.inChina = .established ∨ (t.abroad = .established ∧ t.directEffectInChina = .established))) ∧
    (transaction.expected t = .negated ↔
      t.otherStateParty = .negated ∨ t.claimArisesFromAct = .negated ∨
      commercial.expected t.act = .negated ∨
      (t.inChina = .negated ∧ (t.abroad = .negated ∨ t.directEffectInChina = .negated))) := by
  simp only [transaction, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    and_self]

/-! ## 第8条　境内全部或部分履行的个人劳动、劳务合同 -/

@[legal_model] structure Work where
  individualContract : FactStatus
  claimFromContract : FactStatus
  performanceInChina : FactStatus
  specificSovereignFunction : FactStatus
  diplomat : FactStatus
  consularOfficer : FactStatus
  protectedMissionStaff : FactStatus
  otherwiseImmune : FactStatus
  nationalAtFiling : FactStatus
  habitualResidenceInChina : FactStatus
  contraryAgreement : FactStatus

@[legal_model] def workerImmunity : LegalModel (Work → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 8) "1.2"
      "（二）提供劳动或者劳务的个人是外交代表、领事官员、享有豁免的国际组织驻华代表机构工作人员或者其他享有相关豁免的人员；")
    "第二项的四类身份任一成立即满足该项。"
    "第三类限享有豁免的国际组织驻华代表机构工作人员，第四类须核实相关豁免。"
    (fun w => w.diplomat.or (w.consularOfficer.or (w.protectedMissionStaff.or w.otherwiseImmune)))

theorem worker_iff (w : Work) :
    (workerImmunity.expected w = .established ↔ w.diplomat = .established ∨
      w.consularOfficer = .established ∨ w.protectedMissionStaff = .established ∨
      w.otherwiseImmune = .established) ∧
    (workerImmunity.expected w = .negated ↔ w.diplomat = .negated ∧
      w.consularOfficer = .negated ∧ w.protectedMissionStaff = .negated ∧
      w.otherwiseImmune = .negated) := by
  simp only [workerImmunity, LegalModel.literal, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, and_self]

@[legal_model] def nationalityBar : LegalModel (Work → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 8) "1.3"
      "（三）提供劳动或者劳务的个人在提起诉讼时具有该外国国家的国籍，并且在中华人民共和国领域内没有经常居所；")
    "起诉时具有该外国国家国籍且在中国境内没有经常居所，第三项才成立。"
    "核起诉时该外国国家的国籍，不以签约时国籍、工作地点或一般住所代替法定事实。"
    (fun w => w.nationalAtFiling.and w.habitualResidenceInChina.not)

theorem nationality_iff (w : Work) :
    (nationalityBar.expected w = .established ↔
      w.nationalAtFiling = .established ∧ w.habitualResidenceInChina = .negated) ∧
    (nationalityBar.expected w = .negated ↔
      w.nationalAtFiling = .negated ∨ w.habitualResidenceInChina = .established) := by
  simp only [nationalityBar, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    and_self]

@[legal_model] def workExclusion : LegalModel (Work → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 8) "1"
      "外国国家为获得个人提供的劳动或者劳务而签订的合同全部或者部分在中华人民共和国领域内履行的，对于因该合同引起的诉讼，该外国国家在中华人民共和国的法院不享有管辖豁免，但有下列情形之一的除外：\n（一）获得个人提供的劳动或者劳务是为了履行该外国国家行使主权权力的特定职能；\n（二）提供劳动或者劳务的个人是外交代表、领事官员、享有豁免的国际组织驻华代表机构工作人员或者其他享有相关豁免的人员；\n（三）提供劳动或者劳务的个人在提起诉讼时具有该外国国家的国籍，并且在中华人民共和国领域内没有经常居所；\n（四）该外国国家与中华人民共和国另有协议。")
    "特定主权职能、受保护身份、国籍与无经常居所的组合、中外另有协议，任一成立即属除外。"
    "第四项指该外国国家与中国另有协议，不能用雇佣双方的合同条款替代。"
    (fun w => w.specificSovereignFunction.or ((workerImmunity.expected w).or
      ((nationalityBar.expected w).or w.contraryAgreement)))
    (supporting := [⟨workerImmunity.reading.source, .relatedProvision, "第二项的身份范围。"⟩,
      ⟨nationalityBar.reading.source, .relatedProvision, "第三项的两个条件须同时具备。"⟩])

theorem exclusions_iff (w : Work) :
    (workExclusion.expected w = .established ↔ w.specificSovereignFunction = .established ∨
      workerImmunity.expected w = .established ∨ nationalityBar.expected w = .established ∨
      w.contraryAgreement = .established) ∧
    (workExclusion.expected w = .negated ↔ w.specificSovereignFunction = .negated ∧
      workerImmunity.expected w = .negated ∧ nationalityBar.expected w = .negated ∧
      w.contraryAgreement = .negated) := by
  simp only [workExclusion, LegalModel.literal, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, and_self]

@[legal_model] def workContract : LegalModel (Work → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 8) "1"
      "外国国家为获得个人提供的劳动或者劳务而签订的合同全部或者部分在中华人民共和国领域内履行的，对于因该合同引起的诉讼，该外国国家在中华人民共和国的法院不享有管辖豁免，但有下列情形之一的除外：\n（一）获得个人提供的劳动或者劳务是为了履行该外国国家行使主权权力的特定职能；\n（二）提供劳动或者劳务的个人是外交代表、领事官员、享有豁免的国际组织驻华代表机构工作人员或者其他享有相关豁免的人员；\n（三）提供劳动或者劳务的个人在提起诉讼时具有该外国国家的国籍，并且在中华人民共和国领域内没有经常居所；\n（四）该外国国家与中华人民共和国另有协议。")
    "个人劳动或劳务合同的诉讼，合同全部或部分在中国境内履行且无四项除外时，命中第8条。"
    "只问本条所列例外的要件是否齐备。境内未履行或确有除外均排除这一路径，其他豁免依据另查。"
    (fun w => w.individualContract.and (w.claimFromContract.and
      (w.performanceInChina.and (workExclusion.expected w).not)))
    (externalFacts := ["合同目的、请求与合同的关系、履行地点、工作职能、人员身份、国籍、经常居所及国家间协议。"])

theorem work_iff (w : Work) :
    (workContract.expected w = .established ↔ w.individualContract = .established ∧
      w.claimFromContract = .established ∧ w.performanceInChina = .established ∧
      w.specificSovereignFunction = .negated ∧ workerImmunity.expected w = .negated ∧
      nationalityBar.expected w = .negated ∧ w.contraryAgreement = .negated) ∧
    (workContract.expected w = .negated ↔ w.individualContract = .negated ∨
      w.claimFromContract = .negated ∨ w.performanceInChina = .negated ∨
      w.specificSovereignFunction = .established ∨ workerImmunity.expected w = .established ∨
      nationalityBar.expected w = .established ∨ w.contraryAgreement = .established) := by
  simp only [workContract, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    (exclusions_iff w).1, (exclusions_iff w).2, and_self]

theorem separate_agreement_blocks (w : Work) (h : w.contraryAgreement = .established) :
    workContract.expected w = .negated :=
  (work_iff w).2.mpr (.inr (.inr (.inr (.inr (.inr (.inr h))))))

/-! ## 第10条　财产事项的三条路径 -/

/-- 各字段均指诉讼涉及该外国国家在相应事项中的权益或者义务。 -/
@[legal_model] structure PropertyClaim where
  immovable : FactStatus
  situatedInChina : FactStatus
  gift : FactStatus
  legacy : FactStatus
  succession : FactStatus
  noHeir : FactStatus
  trustAdministration : FactStatus
  bankruptcyAdministration : FactStatus
  entityLiquidation : FactStatus
  unincorporatedLiquidation : FactStatus

@[legal_model] def property : LegalModel (PropertyClaim → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 10) "1"
      "对于下列财产事项的诉讼，外国国家在中华人民共和国的法院不享有管辖豁免：\n（一）该外国国家对位于中华人民共和国领域内的不动产的任何权益或者义务；\n（二）该外国国家对动产、不动产的赠与、遗赠、继承或者因无人继承而产生的任何权益或者义务；\n（三）在管理信托财产、破产财产或者进行法人、非法人组织清算时涉及该外国国家的权益或者义务。")
    "境内不动产、赠与及继承等事由、管理或清算中涉及外国国家权益或者义务，分别判断。"
    "第二项限动产或不动产。第一项的不动产所在地条件不移用于第二项或第三项。"
    (fun p => (p.immovable.and p.situatedInChina).or
      ((p.gift.or (p.legacy.or (p.succession.or p.noHeir))).or
        (p.trustAdministration.or (p.bankruptcyAdministration.or
          (p.entityLiquidation.or p.unincorporatedLiquidation)))))
    (externalFacts := ["财产种类、所在地、取得事由、管理或清算事项及该国权益或义务。"])

theorem property_iff (p : PropertyClaim) :
    (property.expected p = .established ↔
      (p.immovable = .established ∧ p.situatedInChina = .established) ∨
      (p.gift = .established ∨ p.legacy = .established ∨ p.succession = .established ∨
        p.noHeir = .established) ∨
      p.trustAdministration = .established ∨ p.bankruptcyAdministration = .established ∨
        p.entityLiquidation = .established ∨ p.unincorporatedLiquidation = .established) ∧
    (property.expected p = .negated ↔
      (p.immovable = .negated ∨ p.situatedInChina = .negated) ∧
      (p.gift = .negated ∧ p.legacy = .negated ∧ p.succession = .negated ∧
        p.noHeir = .negated) ∧
      p.trustAdministration = .negated ∧ p.bankruptcyAdministration = .negated ∧
        p.entityLiquidation = .negated ∧ p.unincorporatedLiquidation = .negated) := by
  simp only [property, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    and_self]

/-- 诉请因遗赠而产生时，无须再证明第一项的不动产所在地。 -/
theorem legacy_suffices (p : PropertyClaim) (h : p.legacy = .established) :
    property.expected p = .established :=
  (property_iff p).1.mpr (.inr (.inl (.inr (.inl h))))

/-! ## 第11条　知识产权确权和侵权 -/

@[legal_model] structure IntellectualClaim where
  protectedInChina : FactStatus
  determinationOfStateRights : FactStatus
  infringementByState : FactStatus
  actInChina : FactStatus

@[legal_model] def intellectualRoutes : LegalModel (IntellectualClaim → FactStatus × FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 11) "1"
      "对于下列知识产权事项的诉讼，外国国家在中华人民共和国的法院不享有管辖豁免：\n（一）确定该外国国家受中华人民共和国法律保护的知识产权归属及相关权益；\n（二）该外国国家在中华人民共和国领域内侵害受中华人民共和国法律保护的知识产权及相关权益。")
    "分别核对该国知识产权归属及相关权益的确定、该国在中国境内侵害中国法保护的知识产权及相关权益。"
    "两项都须受中国法律保护。境内侵害是第二项的要求，第一项不要求发生侵害。"
    (fun p => (p.protectedInChina.and p.determinationOfStateRights,
      p.protectedInChina.and (p.infringementByState.and p.actInChina)))
    (externalFacts := ["权利及相关权益受何法保护、诉请、行为主体及侵害地点。"])

theorem intellectual_routes_exact (p : IntellectualClaim) :
    (intellectualRoutes.expected p).1 = p.protectedInChina.and p.determinationOfStateRights ∧
    (intellectualRoutes.expected p).2 =
      p.protectedInChina.and (p.infringementByState.and p.actInChina) :=
  ⟨rfl, rfl⟩

@[legal_model] def intellectual : LegalModel (IntellectualClaim → FactStatus) :=
  intellectualRoutes.withExpected
    (fun p => let r := intellectualRoutes.expected p
              r.1.or r.2)
    "两条知识产权路径任一成立，命中第11条。"

theorem intellectual_iff (p : IntellectualClaim) :
    (intellectual.expected p = .established ↔
      (p.protectedInChina = .established ∧ p.determinationOfStateRights = .established) ∨
      (p.protectedInChina = .established ∧ p.infringementByState = .established ∧
        p.actInChina = .established)) ∧
    (intellectual.expected p = .negated ↔
      (p.protectedInChina = .negated ∨ p.determinationOfStateRights = .negated) ∧
      (p.protectedInChina = .negated ∨ p.infringementByState = .negated ∨
        p.actInChina = .negated)) := by
  simp only [intellectual, LegalModel.withExpected, (intellectual_routes_exact p).1,
    (intellectual_routes_exact p).2, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    and_self]

theorem different_intellectual_routes :
    intellectualRoutes.expected ⟨.established, .established, .negated, .undetermined⟩ =
      (.established, .negated) ∧
    intellectualRoutes.expected ⟨.established, .negated, .established, .established⟩ =
      (.negated, .established) ∧
    intellectualRoutes.expected ⟨.established, .negated, .established, .undetermined⟩ =
      (.negated, .undetermined) := by
  decide

/-! ## 第12条　商事仲裁和投资仲裁的司法审查 -/

/-- 商业争议是否已按书面协议提交，与投资争端的书面同意分别核实。 -/
@[legal_model] structure Arbitration where
  otherStateParty : FactStatus
  activity : Activity
  disputeFromActivity : FactStatus
  writtenAgreement : FactStatus
  submittedUnderAgreement : FactStatus
  investmentDispute : FactStatus
  writtenStateConsent : FactStatus

@[legal_model] def arbitrationRoutes : LegalModel (Arbitration → FactStatus × FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_02_052", "2023-09-01"⟩ (.ordinary 12) "1"
      "外国国家与包括中华人民共和国在内的其他国家的组织或者个人之间的商业活动产生的争议，根据书面协议被提交仲裁的，或者外国国家通过国际投资条约等书面形式同意将其与包括中华人民共和国在内的其他国家的组织或者个人产生的投资争端提交仲裁的，对于需要法院审查的下列事项，该外国国家在中华人民共和国的法院不享有管辖豁免：\n（一）仲裁协议的效力；\n（二）仲裁裁决的承认和执行；\n（三）仲裁裁决的撤销；\n（四）法律规定的其他由中华人民共和国的法院对仲裁进行审查的事项。")
    "商业争议依书面协议提交仲裁，或外国国家以书面形式同意将投资争端提交仲裁。"
    "两项的相对方都是包括中国在内的其他国家的组织或者个人。国际投资条约是书面同意的例示。"
    (fun a =>
      (a.otherStateParty.and ((commercial.expected a.activity).and
        (a.disputeFromActivity.and (a.writtenAgreement.and a.submittedUnderAgreement))),
       a.otherStateParty.and (a.investmentDispute.and a.writtenStateConsent)))
    (supporting := [⟨commercial.reading.source, .relatedProvision, "适用商业活动定义，不移入第7条第一款的地域联系。"⟩])
    (externalFacts := ["相对方、争议与行为的联系、商事争议是否依该书面协议提交、投资争端性质和书面同意范围。"])

theorem arbitration_routes_exact (a : Arbitration) :
    (arbitrationRoutes.expected a).1 =
      a.otherStateParty.and
        ((commercial.expected a.activity).and
          (a.disputeFromActivity.and (a.writtenAgreement.and a.submittedUnderAgreement))) ∧
    (arbitrationRoutes.expected a).2 =
      a.otherStateParty.and (a.investmentDispute.and a.writtenStateConsent) :=
  ⟨rfl, rfl⟩

@[legal_model] structure ReviewMatter where
  reviewRequired : FactStatus
  agreementValidity : FactStatus
  recognitionAndEnforcement : FactStatus
  settingAside : FactStatus
  otherByLaw : FactStatus

@[legal_model] def judicialReview : LegalModel (ReviewMatter → FactStatus) :=
  arbitrationRoutes.withExpected
    (fun m => m.reviewRequired.and (m.agreementValidity.or (m.recognitionAndEnforcement.or
      (m.settingAside.or m.otherByLaw))))
    "须由法院审查，且事项为协议效力、裁决承认和执行、裁决撤销或其他法定仲裁审查事项。"
    "第四项须另有法律规定由中国法院审查。申请人希望法院审查，并不足以满足该项。"

theorem review_iff (m : ReviewMatter) :
    (judicialReview.expected m = .established ↔
      m.reviewRequired = .established ∧ (m.agreementValidity = .established ∨
      m.recognitionAndEnforcement = .established ∨ m.settingAside = .established ∨
      m.otherByLaw = .established)) ∧
    (judicialReview.expected m = .negated ↔
      m.reviewRequired = .negated ∨ (m.agreementValidity = .negated ∧
      m.recognitionAndEnforcement = .negated ∧ m.settingAside = .negated ∧
      m.otherByLaw = .negated)) := by
  simp only [judicialReview, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    and_self]

@[legal_model] def arbitration : LegalModel (Arbitration → ReviewMatter → FactStatus) :=
  arbitrationRoutes.withExpected
    (fun a m => let r := arbitrationRoutes.expected a
                (r.1.or r.2).and (judicialReview.expected m))
    "两项仲裁依据至少一项成立，且属于需要法院审查的法定事项，适用第12条。"
    "只核对管辖豁免。裁决能否得到承认和执行、能否对具体财产采取强制措施须另查。"

theorem arbitration_iff (a : Arbitration) (m : ReviewMatter) :
    (arbitration.expected a m = .established ↔
      ((a.otherStateParty = .established ∧ commercial.expected a.activity = .established ∧
        a.disputeFromActivity = .established ∧ a.writtenAgreement = .established ∧
        a.submittedUnderAgreement = .established) ∨
       (a.otherStateParty = .established ∧ a.investmentDispute = .established ∧
        a.writtenStateConsent = .established)) ∧ judicialReview.expected m = .established) ∧
    (arbitration.expected a m = .negated ↔
      ((a.otherStateParty = .negated ∨ commercial.expected a.activity = .negated ∨
        a.disputeFromActivity = .negated ∨ a.writtenAgreement = .negated ∨
        a.submittedUnderAgreement = .negated) ∧
       (a.otherStateParty = .negated ∨ a.investmentDispute = .negated ∨
        a.writtenStateConsent = .negated)) ∨ judicialReview.expected m = .negated) := by
  simp only [arbitration, LegalModel.withExpected, (arbitration_routes_exact a).1,
    (arbitration_routes_exact a).2, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    and_self]

/-- 商事提交尚未发生，不会排除另有书面同意的投资争端。缺乏法定审查事项则两路都不能适用。 -/
theorem separate_arbitration_routes :
    let award : ReviewMatter := ⟨.established, .negated, .established, .negated, .negated⟩
    let loan : Activity := ⟨.negated, .negated, .negated, .established, .negated⟩
    let trade : Arbitration :=
      ⟨.established, loan, .established, .established, .established, .negated, .undetermined⟩
    let investment : Arbitration :=
      { trade with
        submittedUnderAgreement := .negated
        investmentDispute := .established
        writtenStateConsent := .established }
    arbitrationRoutes.expected trade = (.established, .negated) ∧
    arbitrationRoutes.expected investment = (.negated, .established) ∧
    arbitration.expected trade award = .established ∧
    arbitration.expected { trade with disputeFromActivity := .negated } award = .negated ∧
    arbitration.expected
      { trade with activity := { loan with sovereignPower := .established } } award = .negated ∧
    arbitration.expected
      { trade with activity := { loan with sovereignPower := .undetermined } } award = .undetermined ∧
    arbitration.expected { trade with submittedUnderAgreement := .negated } award = .negated ∧
    arbitration.expected { trade with submittedUnderAgreement := .undetermined } award = .undetermined ∧
    arbitration.expected investment award = .established ∧
    arbitration.expected
      { investment with activity := { loan with sovereignPower := .established } } award =
        .established ∧
    arbitration.expected investment { award with recognitionAndEnforcement := .negated } = .negated := by
  decide

/-! ## 法条、抽取事项与逐项核对

第8条的抽取引文在第三项中途结束。按正式文本核四项，不将残缺的引文作为投影。
第7条第二款的认定方法、第12条的四个审查事项单独保留原文映射。
-/

@[legal_model, legal_non_action] inductive Element where
  | domesticOrDirect | nonSovereignTrade | weighNatureAndPurpose
  | domesticWork | sovereignFunction | status | nationalityAndResidence | agreement
  | propertyDispute | domesticImmovable | acquisition | administration
  | intellectualDispute | ownership | infringement
  | arbitrationDispute | validity | recognition | settingAside | otherStatutory
  deriving DecidableEq, Repr

@[legal_model] def transactionElements : LegalModel (List Element) :=
  transaction.withExpected [.domesticOrDirect]

@[legal_model] def transactionTerms : LegalModel.EnumerationMapping transactionElements :=
  transactionElements.mapAtoms [
    ("外国国家与包括中华人民共和国在内的其他国家的组织或者个人进行的商业活动，在中华人民共和国领域内发生，或者虽然发生在中华人民共和国领域外但在中华人民共和国领域内产生直接影响的，对于该商业活动引起的诉讼，该外国国家在中华人民共和国的法院不享有管辖豁免。", .domesticOrDirect)]

@[legal_model, legal_organization_use] def transactionCourt : OrganizationReferences transactionTerms :=
  ⟨fun
    | .domesticOrDirect => some (.organizationType peopleCourtType)
    | _ => none⟩

@[norm_projection] def transactionProjection : LegalModel.EnumerationProjection transactionElements :=
  { relation := .exemption
    actor := "外国国家"
    prerequisites := ["商业活动在中华人民共和国领域内发生，或者虽然发生在中华人民共和国领域外但在中华人民共和国领域内产生直接影响"]
    decode := transactionTerms.decodeExact
      "对于该商业活动引起的诉讼，在中华人民共和国的法院不享有管辖豁免"
      "外国国家与包括中华人民共和国在内的其他国家的组织或者个人进行的商业活动，在中华人民共和国领域内发生，或者虽然发生在中华人民共和国领域外但在中华人民共和国领域内产生直接影响的，对于该商业活动引起的诉讼，该外国国家在中华人民共和国的法院不享有管辖豁免。"
    auditModelOmissions := true }

@[legal_model] def commercialElements : LegalModel (List Element) :=
  commercial.withExpected [.nonSovereignTrade]

@[legal_model] def commercialTerms : LegalModel.EnumerationMapping commercialElements :=
  commercialElements.mapAtoms [
    ("本法所称商业活动是指非行使主权权力的关于货物或者服务的交易、投资、借贷以及其他商业性质的行为。", .nonSovereignTrade)]

@[norm_projection] def commercialProjection : LegalModel.EnumerationProjection commercialElements :=
  { relation := .composition
    actor := "商业活动"
    decode := commercialTerms.decodeExact
      "是指非行使主权权力的关于货物或者服务的交易、投资、借贷以及其他商业性质的行为"
      "本法所称商业活动是指非行使主权权力的关于货物或者服务的交易、投资、借贷以及其他商业性质的行为。"
    auditModelOmissions := true }

@[legal_model] def considerationElements : LegalModel (List Element) :=
  consideredBoth.withExpected [.weighNatureAndPurpose]

@[legal_model] def considerationTerms : LegalModel.EnumerationMapping considerationElements :=
  considerationElements.mapAtoms [
    ("中华人民共和国的法院在认定一项行为是否属于商业活动时，应当综合考虑该行为的性质和目的。", .weighNatureAndPurpose)]

-- 只据正式原文登记，不用截断的 i_9 判定四个除外。
@[legal_model] def workElements : LegalModel (List Element) :=
  workContract.withExpected [.domesticWork, .sovereignFunction, .status, .nationalityAndResidence, .agreement]

@[legal_model] def workTerms : LegalModel.EnumerationMapping workElements :=
  workElements.mapAtoms [
    ("外国国家为获得个人提供的劳动或者劳务而签订的合同全部或者部分在中华人民共和国领域内履行的，对于因该合同引起的诉讼，该外国国家在中华人民共和国的法院不享有管辖豁免，但有下列情形之一的除外：", .domesticWork),
    ("（一）获得个人提供的劳动或者劳务是为了履行该外国国家行使主权权力的特定职能；", .sovereignFunction),
    ("（二）提供劳动或者劳务的个人是外交代表、领事官员、享有豁免的国际组织驻华代表机构工作人员或者其他享有相关豁免的人员；", .status),
    ("（三）提供劳动或者劳务的个人在提起诉讼时具有该外国国家的国籍，并且在中华人民共和国领域内没有经常居所；", .nationalityAndResidence),
    ("（四）该外国国家与中华人民共和国另有协议。", .agreement)]

@[legal_model] def propertyElements : LegalModel (List Element) :=
  property.withExpected [.propertyDispute, .domesticImmovable, .acquisition, .administration]

@[legal_model] def propertyTerms : LegalModel.EnumerationMapping propertyElements :=
  propertyElements.mapAtoms [
    ("对于下列财产事项的诉讼，外国国家在中华人民共和国的法院不享有管辖豁免：", .propertyDispute),
    ("（一）该外国国家对位于中华人民共和国领域内的不动产的任何权益或者义务；", .domesticImmovable),
    ("（二）该外国国家对动产、不动产的赠与、遗赠、继承或者因无人继承而产生的任何权益或者义务；", .acquisition),
    ("（三）在管理信托财产、破产财产或者进行法人、非法人组织清算时涉及该外国国家的权益或者义务。", .administration)]

@[legal_model, legal_organization_use] def propertyCourt : OrganizationReferences propertyTerms :=
  ⟨fun
    | .propertyDispute => some (.organizationType peopleCourtType)
    | _ => none⟩

@[norm_projection] def propertyProjection : LegalModel.EnumerationProjection propertyElements :=
  { relation := .exemption
    actor := "外国国家"
    prerequisites := ["诉讼涉及位于中华人民共和国领域内的不动产的任何权益或者义务；动产、不动产的赠与、遗赠、继承或者因无人继承而产生的任何权益或者义务；在管理信托财产、破产财产或者进行法人、非法人组织清算时涉及该外国国家的权益或者义务"]
    joinPrintedLines := true
    decode := fun text => do
      guard (text == "对于下列财产事项的诉讼，在中华人民共和国的法院不享有管辖豁免")
      let t0 ← propertyTerms.decode "对于下列财产事项的诉讼，外国国家在中华人民共和国的法院不享有管辖豁免："
      let t1 ← propertyTerms.decode "（一）该外国国家对位于中华人民共和国领域内的不动产的任何权益或者义务；"
      let t2 ← propertyTerms.decode "（二）该外国国家对动产、不动产的赠与、遗赠、继承或者因无人继承而产生的任何权益或者义务；"
      let t3 ← propertyTerms.decode "（三）在管理信托财产、破产财产或者进行法人、非法人组织清算时涉及该外国国家的权益或者义务。"
      return t0 ++ t1 ++ t2 ++ t3
    auditModelOmissions := true }

@[legal_model] def intellectualElements : LegalModel (List Element) :=
  intellectual.withExpected [.intellectualDispute, .ownership, .infringement]

@[legal_model] def intellectualTerms : LegalModel.EnumerationMapping intellectualElements :=
  intellectualElements.mapAtoms [
    ("对于下列知识产权事项的诉讼，外国国家在中华人民共和国的法院不享有管辖豁免：", .intellectualDispute),
    ("（一）确定该外国国家受中华人民共和国法律保护的知识产权归属及相关权益；", .ownership),
    ("（二）该外国国家在中华人民共和国领域内侵害受中华人民共和国法律保护的知识产权及相关权益。", .infringement)]

@[legal_model, legal_organization_use] def intellectualCourt : OrganizationReferences intellectualTerms :=
  ⟨fun
    | .intellectualDispute => some (.organizationType peopleCourtType)
    | _ => none⟩

@[norm_projection] def intellectualProjection : LegalModel.EnumerationProjection intellectualElements :=
  { relation := .exemption
    actor := "外国国家"
    prerequisites := ["诉讼涉及确定该外国国家受中华人民共和国法律保护的知识产权归属及相关权益；该外国国家在中华人民共和国领域内侵害受中华人民共和国法律保护的知识产权及相关权益"]
    joinPrintedLines := true
    decode := fun text => do
      guard (text == "对于下列知识产权事项的诉讼，在中华人民共和国的法院不享有管辖豁免")
      let t0 ← intellectualTerms.decode "对于下列知识产权事项的诉讼，外国国家在中华人民共和国的法院不享有管辖豁免："
      let t1 ← intellectualTerms.decode "（一）确定该外国国家受中华人民共和国法律保护的知识产权归属及相关权益；"
      let t2 ← intellectualTerms.decode "（二）该外国国家在中华人民共和国领域内侵害受中华人民共和国法律保护的知识产权及相关权益。"
      return t0 ++ t1 ++ t2
    auditModelOmissions := true }

@[legal_model] def arbitrationElements : LegalModel (List Element) :=
  arbitration.withExpected [.arbitrationDispute]

@[legal_model] def arbitrationTerms : LegalModel.EnumerationMapping arbitrationElements :=
  arbitrationElements.mapAtoms [
    ("外国国家与包括中华人民共和国在内的其他国家的组织或者个人之间的商业活动产生的争议，根据书面协议被提交仲裁的，或者外国国家通过国际投资条约等书面形式同意将其与包括中华人民共和国在内的其他国家的组织或者个人产生的投资争端提交仲裁的，对于需要法院审查的下列事项，该外国国家在中华人民共和国的法院不享有管辖豁免：", .arbitrationDispute)]

@[legal_model, legal_organization_use] def arbitrationCourt : OrganizationReferences arbitrationTerms :=
  ⟨fun
    | .arbitrationDispute => some (.organizationType peopleCourtType)
    | _ => none⟩

@[norm_projection] def arbitrationProjection : LegalModel.EnumerationProjection arbitrationElements :=
  { relation := .exemption
    actor := "外国国家"
    prerequisites := ["商业活动产生的争议根据书面协议被提交仲裁，或者外国国家通过国际投资条约等书面形式同意将投资争端提交仲裁"]
    joinPrintedLines := true
    decode := arbitrationTerms.decodeExact
      "对于需要法院审查的下列事项，在中华人民共和国的法院不享有管辖豁免"
      "外国国家与包括中华人民共和国在内的其他国家的组织或者个人之间的商业活动产生的争议，根据书面协议被提交仲裁的，或者外国国家通过国际投资条约等书面形式同意将其与包括中华人民共和国在内的其他国家的组织或者个人产生的投资争端提交仲裁的，对于需要法院审查的下列事项，该外国国家在中华人民共和国的法院不享有管辖豁免："
    auditModelOmissions := true }

-- i_13 的事项未列出四个分项，以下四项按原文逐项核对。
@[legal_model] def matterElements : LegalModel (List Element) :=
  judicialReview.withExpected [.validity, .recognition, .settingAside, .otherStatutory]

@[legal_model] def matterTerms : LegalModel.EnumerationMapping matterElements :=
  matterElements.mapAtoms [
    ("（一）仲裁协议的效力；", .validity),
    ("（二）仲裁裁决的承认和执行；", .recognition),
    ("（三）仲裁裁决的撤销；", .settingAside),
    ("（四）法律规定的其他由中华人民共和国的法院对仲裁进行审查的事项。", .otherStatutory)]

/-! ## 从具体事实到结论的交叉核对 -/

-- 同是境外借款，境内直接影响有、无、待核的结果不同。主权行为不因地域联系而成为商业活动。
example :
    let loan : Activity := ⟨.negated, .negated, .negated, .established, .negated⟩
    let t : Transaction :=
      ⟨loan, .established, .established, .negated, .established, .established⟩
    transaction.expected t = .established ∧
    transaction.expected { t with directEffectInChina := .negated } = .negated ∧
    transaction.expected { t with directEffectInChina := .undetermined } = .undetermined ∧
    transaction.expected
      { t with inChina := .established, abroad := .negated, directEffectInChina := .undetermined } = .established ∧
    transaction.expected { t with act := { loan with sovereignPower := .established } } = .negated := by
  decide

-- 具有该国国籍而在中国有经常居所，第三项不成立。单独改变国家间协议也会改变结果。
example :
    let w : Work :=
      { individualContract := .established, claimFromContract := .established
        performanceInChina := .established, specificSovereignFunction := .negated
        diplomat := .negated, consularOfficer := .negated, protectedMissionStaff := .negated
        otherwiseImmune := .negated, nationalAtFiling := .established
        habitualResidenceInChina := .established, contraryAgreement := .negated }
    workContract.expected w = .established ∧
    workContract.expected { w with habitualResidenceInChina := .negated } = .negated ∧
    workContract.expected { w with habitualResidenceInChina := .undetermined } = .undetermined ∧
    workContract.expected { w with contraryAgreement := .established } = .negated ∧
    workContract.expected { w with diplomat := .established, contraryAgreement := .undetermined } =
      .negated := by
  decide

-- 地点不明时，第一项不能单独成立。独立的清算事由仍可确定。
example :
    let p : PropertyClaim :=
      ⟨.established, .undetermined, .negated, .negated, .negated, .negated,
        .negated, .negated, .negated, .negated⟩
    property.expected p = .undetermined ∧
    property.expected { p with situatedInChina := .negated } = .negated ∧
    property.expected { p with unincorporatedLiquidation := .established } = .established := by
  decide

example :
    let ref : ArticleId → String → LawSource.Provision := fun a p =>
      ⟨.registered "cn_02_052", "2023-09-01", a, p⟩
    [commercial.provision, consideredBoth.provision, transaction.provision,
     workerImmunity.provision, nationalityBar.provision, workExclusion.provision, workContract.provision,
     property.provision, intellectualRoutes.provision, intellectual.provision, arbitrationRoutes.provision,
     judicialReview.provision, arbitration.provision] =
    [ref 7 "2", ref 7 "2", ref 7 "1", ref 8 "1.2", ref 8 "1.3", ref 8 "1", ref 8 "1",
     ref 10 "1", ref 11 "1", ref 11 "1", ref 12 "1", ref 12 "1", ref 12 "1"] := by
  rfl

example :
    let court := some (OrgRef.organizationType peopleCourtType)
    transactionCourt.referent .domesticOrDirect = court ∧
    propertyCourt.referent .propertyDispute = court ∧
    intellectualCourt.referent .intellectualDispute = court ∧
    arbitrationCourt.referent .arbitrationDispute = court := by
  exact ⟨rfl, rfl, rfl, rfl⟩

-- 统领句不能代替具体审查事项，第四项也不以一般合意代替法律规定。
example :
    matterTerms.decode "（二）仲裁裁决的承认和执行；" = some [.recognition] ∧
    matterTerms.decode "（四）法律规定的其他由中华人民共和国的法院对仲裁进行审查的事项。" =
      some [.otherStatutory] ∧
    matterTerms.decode "（四）当事人约定的其他事项。" = none ∧
    workTerms.decode "（四）该外国国家与中华人民共和国另有协议。" = some [.agreement] ∧
    arbitrationProjection.decode "对于该商业活动引起的诉讼，在中华人民共和国的法院不享有管辖豁免" =
      none := by
  decide +kernel

end CnLaw.Semantics.Constitutional.Immunity.SubjectMatter
