import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国国徽法》许可使用、特别授权、禁区、监管与法律责任（第9–13、15、17–19条）

2020 年 10 月 17 日第十三届全国人民代表大会常务委员会第二十二次会议第二次修正，修正决定自
2021 年 1 月 1 日起施行（全国目录 `cn_02_021`，官方文本锚点
`lexifina/china-law@8cfb75cfc5/法律/国徽法`）。

## 已建模条款与阅读导航
1. **第9条（主权标志物与法定货币使用）**：`art9SovereigntyAndCurrencyModel` 核对国界线界桩/界碑、领海基点标志碑、其他主权标志物及中国人民银行法定货币四类许可。
2. **第10条（证件证照、徽章核心图案与公民庄重场合佩戴）**：`art10PermittedUseModel` 区分证件证照、机关与武装力量徽章核心图案及公民庄重场合佩戴国徽徽章三款许可。
3. **第11条（外事与驻外机构对外使用两步授权）**：`art11ForeignUseApprovalModel` 核查范围、外交部规定和报国务院批准，`art11ImplementationModel` 另核实施行顺序。
4. **第12条（法定范围以外悬挂或使用联合授权）**：`art12ExtraScopeApprovalModel` 核对法定办公厅会同有关主管部门规定，`art12JointRecordModel` 逐件查找程序依据。
5. **第13条（四类禁止用途）**：`art13ProhibitedUseModel` 核对商标/专利外观设计/商业广告、日常用品与生活陈设、私人庆吊活动及国务院办公厅规定的其他禁用场合。
6. **第15条（爱国主义教育、中小学教学与新闻媒体宣传）**：`art15EducationMediaModel` 核对中小学与新闻媒体各自的双项职责。
7. **第17条（三维监督管理分工）**：`art17SupervisionModel` 区分国务院办公厅/地方各级政府统筹协调、市场监管部门管制作销售、县级政府确定部门管悬挂使用收回。
8. **第18条（侮辱国徽的刑责与公安机关十五日以下拘留分流）**：`art18InsultRouteModel` 与 `art18DetentionLimitModel` 核对公共场合、故意、侮辱国徽、五类或兜底方式、情节较轻分流及 1–15 日闭区间拘留上限（14/15/16 日边界）。
9. **第19条（1991-10-01 原施行日与 2021-01-01 二次修正施行日双时间边界）**：`art19CommencementModel` 采用 `CnLaw.TimePeriod.Ymd` 精确区分原始施行与 2020 年修正决定施行边界。

## 共用计算口径与模型边界
- 全部事实采用三态 `CnLaw.Organization.FactStatus`，未查明事实保持 `.undetermined`。
- 第 14、16 条已由 `CnLaw.Semantics.Constitutional.NationalEmblem.Display` 建模，第 1–8 条见同目录 `OfficialDisplayAndSeals`。
-/

namespace CnLaw.Semantics.Constitutional.NationalEmblem.PermittedUseProhibitionsAndLiability

open CnLaw CnLaw.Organization CnLaw.LegalModel CnLaw.TimePeriod
open CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans (localGovernmentType)

@[legal_auxiliary "三态列表析取聚合助手，空列表无肯定证据"]
private def anyOf {α : Type} (xs : List α) (f : α → FactStatus) : FactStatus :=
  xs.foldr (fun x acc => (f x).or acc) .negated

@[legal_auxiliary "三态析取肯定充要引理"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三态合取否定充要引理"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三态否定肯定充要引理"]
private theorem not_established_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三态否定之否定充要引理"]
private theorem not_negated_iff (a : FactStatus) :
    a.not = .negated ↔ a = .established := by
  cases a <;> decide

@[legal_auxiliary "三态空列表全合取不为否定引理"]
private theorem all_nil_negated : (FactStatus.all [] = .negated) ↔ False := by decide

@[legal_auxiliary "三态非空全合取否定充要引理"]
private theorem all_cons_negated (x : FactStatus) (xs : List FactStatus) :
    FactStatus.all (x :: xs) = .negated ↔ x = .negated ∨ FactStatus.all xs = .negated := by
  simp only [FactStatus.all, and_negated_iff]

@[legal_auxiliary "三态列表析取否定全称引理"]
private theorem anyOf_negated_iff {α : Type} (xs : List α) (f : α → FactStatus) :
    anyOf xs f = .negated ↔ ∀ x ∈ xs, f x = .negated := by
  induction xs with
  | nil => simp [anyOf]
  | cons x xs ih =>
    change (f x).or (anyOf xs f) = .negated ↔ _
    simp [FactStatus.or_eq_negated_iff, ih]

@[legal_auxiliary "三态列表析取肯定存在性引理"]
private theorem anyOf_established_iff {α : Type} (xs : List α) (f : α → FactStatus) :
    anyOf xs f = .established ↔ ∃ x ∈ xs, f x = .established := by
  induction xs with
  | nil => simp [anyOf]
  | cons x xs ih =>
    change (f x).or (anyOf xs f) = .established ↔ _
    simp [or_established_iff, ih]

/-! ## 第9条：主权标志物与法定货币使用国徽图案 -/

/-- 第9条明列可以使用国徽图案的四类主权标志物与法定货币。 -/
@[legal_model, legal_non_action] inductive Art9MarkerKind where
  | boundaryPostOrMonument
  | territorialSeaBasepointMonument
  | otherStateSovereigntyMarker
  | pbcLegalTender
  deriving DecidableEq, Repr

@[legal_model] def art9Markers : LegalModel (List Art9MarkerKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 9) "1"
    "标示国界线的界桩、界碑和标示领海基点方位的标志碑以及其他用于显示国家主权的标志物可以使用国徽图案。").literalModel
    "国界线界桩界碑、领海基点方位标志碑、其他显示国家主权标志物及中国人民银行发行的法定货币均可使用国徽图案。"
    "属于许可性规范（“可以使用”），不构成强制义务。"
    [.boundaryPostOrMonument, .territorialSeaBasepointMonument,
     .otherStateSovereigntyMarker, .pbcLegalTender]
    (supporting := [.related (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 9) "2" "中国人民银行发行的法定货币可以使用国徽图案。")
      "第二款许可中国人民银行发行的法定货币使用国徽图案。"])

@[legal_model] def art9MarkersMap : EnumerationMapping art9Markers :=
  art9Markers.mapAtoms
    [("标示国界线的界桩、界碑", .boundaryPostOrMonument),
     ("标示领海基点方位的标志碑", .territorialSeaBasepointMonument),
     ("其他用于显示国家主权的标志物", .otherStateSovereigntyMarker),
     ("中国人民银行发行的法定货币", .pbcLegalTender)]

@[legal_model] structure Art9UseFacts where
  markerMatch : Art9MarkerKind → FactStatus
  /-- 核验第二款货币支：须系中国人民银行发行且属于法定货币。 -/
  issuedByPbc : FactStatus
  isLegalTender : FactStatus

@[legal_model] def art9SovereigntyAndCurrencyModel : LegalModel (Art9UseFacts → FactStatus) :=
  art9Markers.withExpected
    (fun f =>
      let sovereigntyOk :=
        (f.markerMatch .boundaryPostOrMonument).or
          ((f.markerMatch .territorialSeaBasepointMonument).or
            (f.markerMatch .otherStateSovereigntyMarker))
      let currencyOk :=
        FactStatus.all [f.markerMatch .pbcLegalTender, f.issuedByPbc, f.isLegalTender]
      sovereigntyOk.or currencyOk)
    (conclusion := "三类主权标志物各自独立许可；法定货币支须同时满足中国人民银行发行与法定货币两项属性。")
    (scopeNote := "仅核第9条许可条件，不排除其他条文许可或第13条禁止用途。")

theorem art9_permitted_iff (f : Art9UseFacts) :
    (art9SovereigntyAndCurrencyModel.expected f = .established ↔
      f.markerMatch .boundaryPostOrMonument = .established ∨
      f.markerMatch .territorialSeaBasepointMonument = .established ∨
      f.markerMatch .otherStateSovereigntyMarker = .established ∨
      (f.markerMatch .pbcLegalTender = .established ∧
        f.issuedByPbc = .established ∧ f.isLegalTender = .established)) ∧
    (art9SovereigntyAndCurrencyModel.expected f = .negated ↔
      f.markerMatch .boundaryPostOrMonument = .negated ∧
      f.markerMatch .territorialSeaBasepointMonument = .negated ∧
      f.markerMatch .otherStateSovereigntyMarker = .negated ∧
      (f.markerMatch .pbcLegalTender = .negated ∨
        f.issuedByPbc = .negated ∨ f.isLegalTender = .negated)) := by
  constructor
  · simp only [art9SovereigntyAndCurrencyModel, LegalModel.withExpected, or_established_iff,
      FactStatus.all_eq_established_iff, List.mem_cons, List.not_mem_nil, or_false,
      forall_eq_or_imp, forall_eq, or_assoc]
  · simp only [art9SovereigntyAndCurrencyModel, LegalModel.withExpected, FactStatus.or_eq_negated_iff,
      all_cons_negated, all_nil_negated, or_false, and_assoc]

/-! ## 第10条：证件证照、徽章核心图案与公民庄重场合佩戴 -/

/-- 第10条三款明列可以使用国徽图案或佩戴国徽徽章的五类情形。 -/
@[legal_model, legal_non_action] inductive Art10UseKind where
  | agencyStaffOrEnforcementCredential
  | agencyIssuedLicenseOrCertificate
  | residentIdOrPassportEntryExitDoc
  | agencyOrArmedForcesCoreInsignia
  | citizenSolemnOccasionBadge
  deriving DecidableEq, Repr

@[legal_model] def art10Uses : LegalModel (List Art10UseKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 10) "1"
    "下列证件、证照可以使用国徽图案：\n（一）国家机关工作人员的工作证件、执法证件等；\n（二）国家机关颁发的营业执照、许可证书、批准证书、资格证书、权利证书等；\n（三）居民身份证，中华人民共和国护照等法定出入境证件。").literalModel
    "第10条覆盖三类证件证照、国家机关和武装力量徽章核心图案以及公民在庄重场合佩戴国徽徽章。"
    "第（一）（二）（三）项中的“等”保留同类法定证件开放性；第三款严格限定于“公民”在“庄重的场合”佩戴。"
    [.agencyStaffOrEnforcementCredential, .agencyIssuedLicenseOrCertificate,
     .residentIdOrPassportEntryExitDoc, .agencyOrArmedForcesCoreInsignia,
     .citizenSolemnOccasionBadge]
    (supporting :=
      [.related (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 10) "2" "国家机关和武装力量的徽章可以将国徽图案作为核心图案。")
        "第二款许可国家机关和武装力量徽章以国徽图案作为核心图案。",
       .related (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 10) "3" "公民在庄重的场合可以佩戴国徽徽章，表达爱国情感。")
        "第三款许可公民在庄重场合佩戴国徽徽章表达爱国情感。"])

@[legal_model] def art10UsesMap : EnumerationMapping art10Uses :=
  art10Uses.mapAtoms
    [("国家机关工作人员的工作证件、执法证件等", .agencyStaffOrEnforcementCredential),
     ("国家机关颁发的营业执照、许可证书、批准证书、资格证书、权利证书等", .agencyIssuedLicenseOrCertificate),
     ("居民身份证，中华人民共和国护照等法定出入境证件", .residentIdOrPassportEntryExitDoc),
     ("国家机关和武装力量的徽章可以将国徽图案作为核心图案", .agencyOrArmedForcesCoreInsignia),
     ("公民在庄重的场合可以佩戴国徽徽章，表达爱国情感", .citizenSolemnOccasionBadge)]

/-- 第10条许可使用核查输入。 -/
@[legal_model] structure Art10UseFacts where
  isCredentialItem1 : FactStatus
  isLicenseItem2 : FactStatus
  isIdOrPassportItem3 : FactStatus
  /-- 第10条第2款：是否将国徽图案作为国家机关或武装力量徽章的「核心图案」（不含仅作边饰等非核心用途）。 -/
  isAgencyOrArmedForcesInsignia : FactStatus
  isCitizen : FactStatus
  isSolemnOccasion : FactStatus
  isWearingEmblemBadge : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art10PermittedUseModel : LegalModel (Art10UseFacts → FactStatus) :=
  art10Uses.withExpected
    (fun f =>
      let citizenBadgeOk :=
        FactStatus.all [f.isCitizen, f.isSolemnOccasion, f.isWearingEmblemBadge]
      f.isCredentialItem1.or
        (f.isLicenseItem2.or
          (f.isIdOrPassportItem3.or
            (f.isAgencyOrArmedForcesInsignia.or citizenBadgeOk))))
    (conclusion := "三类证件证照、国家机关或武装力量徽章核心图案各自触发许可；公民佩戴国徽徽章须同时满足公民身份、庄重场合与佩戴国徽徽章三要件。")
    (scopeNote := "仅判断第10条许可；`isAgencyOrArmedForcesInsignia` 以国徽图案「作为核心图案」为核验前提，不涵盖仅作非核心边饰的用途；仍须另核第13条禁止用途边界。")

theorem art10_permitted_iff (f : Art10UseFacts) :
    (art10PermittedUseModel.expected f = .established ↔
      f.isCredentialItem1 = .established ∨
      f.isLicenseItem2 = .established ∨
      f.isIdOrPassportItem3 = .established ∨
      f.isAgencyOrArmedForcesInsignia = .established ∨
      (f.isCitizen = .established ∧
        f.isSolemnOccasion = .established ∧
        f.isWearingEmblemBadge = .established)) ∧
    (art10PermittedUseModel.expected f = .negated ↔
      f.isCredentialItem1 = .negated ∧
      f.isLicenseItem2 = .negated ∧
      f.isIdOrPassportItem3 = .negated ∧
      f.isAgencyOrArmedForcesInsignia = .negated ∧
      (f.isCitizen = .negated ∨
        f.isSolemnOccasion = .negated ∨
        f.isWearingEmblemBadge = .negated)) := by
  constructor
  · simp only [art10PermittedUseModel, LegalModel.withExpected, or_established_iff,
      FactStatus.all_eq_established_iff, List.mem_cons, List.not_mem_nil, or_false,
      forall_eq_or_imp, forall_eq]
  · simp only [art10PermittedUseModel, LegalModel.withExpected, FactStatus.or_eq_negated_iff,
      all_cons_negated, all_nil_negated, or_false]

/-! ## 第11条：外事活动与驻外机构对外使用国徽图案的两步授权程序 -/

@[legal_model] def art11Approver : LegalModel (List OrgId) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 11) "1"
    "外事活动和国家驻外使馆、领馆以及其他外交代表机构对外使用国徽图案的办法，由外交部规定，报国务院批准后施行。").literalModel
    "对外使用国徽图案的办法须经国务院批准后施行。"
    "前置起草制定主体为外交部。"
    [stateCouncilOrgId]

@[legal_model] def art11ApproverMap : EnumerationMapping art11Approver :=
  art11Approver.mapSingleExplicit "国务院" [stateCouncilOrgId]

@[legal_model, legal_organization_use] def art11ApproverRefs :
    OrganizationReferences art11ApproverMap :=
  art11ApproverMap.uniformOrgId stateCouncilOrgId

/-- 第11条对外使用办法生效程序核查输入。 -/
@[legal_model] structure Art11ForeignRuleFacts where
  isForeignAffairsOrDiplomaticUse : FactStatus
  prescribedByForeignMinistry : FactStatus
  approvedByStateCouncil : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art11ForeignUseApprovalModel : LegalModel (Art11ForeignRuleFacts → FactStatus) :=
  art11Approver.withExpected
    (fun f =>
      FactStatus.all
        [f.isForeignAffairsOrDiplomaticUse, f.prescribedByForeignMinistry, f.approvedByStateCouncil])
    (conclusion := "外事活动和驻外外交代表机构对外使用国徽图案的办法，须由外交部规定且报国务院批准后方得施行，缺一不可。")
    (scopeNote := "仅核对第11条授权与批准程序完整性，不评价办法具体条款内容。")

theorem art11_two_stage_approval_iff (f : Art11ForeignRuleFacts) :
    (art11ForeignUseApprovalModel.expected f = .established ↔
      f.isForeignAffairsOrDiplomaticUse = .established ∧
      f.prescribedByForeignMinistry = .established ∧
      f.approvedByStateCouncil = .established) ∧
    (art11ForeignUseApprovalModel.expected f = .negated ↔
      f.isForeignAffairsOrDiplomaticUse = .negated ∨
      f.prescribedByForeignMinistry = .negated ∨
      f.approvedByStateCouncil = .negated) := by
  constructor
  · simp only [art11ForeignUseApprovalModel, LegalModel.withExpected,
      FactStatus.all_eq_established_iff, List.mem_cons, List.not_mem_nil, or_false,
      forall_eq_or_imp, forall_eq]
  · simp only [art11ForeignUseApprovalModel, LegalModel.withExpected,
      all_cons_negated, all_nil_negated, or_false]

/-! ## 第12条：本法规定范围以外悬挂或使用国徽图案的联合授权 -/

/-- 第12条明列可会同有关主管部门作出规定的两家办公厅。 -/
@[legal_model, legal_non_action] inductive Art12LeadOffice where
  | npcscGeneralOffice
  | stateCouncilGeneralOffice
  deriving DecidableEq, Repr

@[legal_model] def art12LeadOffices : LegalModel (List Art12LeadOffice) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 12) "1"
    "在本法规定的范围以外需要悬挂国徽或者使用国徽图案的，由全国人民代表大会常务委员会办公厅或者国务院办公厅会同有关主管部门规定。").literalModel
    "范围以外的悬挂或使用须由全国人大常委会办公厅或国务院办公厅之一牵头，并会同有关主管部门规定。"
    "两家办公厅择一即可，但均不得绕开“会同有关主管部门”要件。"
    [.npcscGeneralOffice, .stateCouncilGeneralOffice]

@[legal_model] def art12LeadOfficesMap : EnumerationMapping art12LeadOffices :=
  art12LeadOffices.mapAtoms
    [("全国人民代表大会常务委员会办公厅", .npcscGeneralOffice),
     ("国务院办公厅", .stateCouncilGeneralOffice)]

/-- 第12条范围外特别规定核查输入。 -/
@[legal_model] structure Art12ExtraScopeFacts where
  outsideStatutoryScopeNeed : FactStatus
  leadOfficeActs : Art12LeadOffice → FactStatus
  jointlyWithCompetentDepartment : FactStatus

@[legal_model] def art12ExtraScopeApprovalModel : LegalModel (Art12ExtraScopeFacts → FactStatus) :=
  art12LeadOffices.withExpected
    (fun f =>
      FactStatus.all
        [f.outsideStatutoryScopeNeed,
         anyOf art12LeadOffices.expected f.leadOfficeActs,
         f.jointlyWithCompetentDepartment])
    (conclusion := "在本法范围以外需要悬挂国徽或使用国徽图案的，须由全国人大常委会办公厅或国务院办公厅会同有关主管部门共同规定。")
    (scopeNote := "仅判断第12条程序权限，不替代具体主管部门的实质审核。")

theorem art12_extra_scope_iff (f : Art12ExtraScopeFacts) :
    (art12ExtraScopeApprovalModel.expected f = .established ↔
      f.outsideStatutoryScopeNeed = .established ∧
      (f.leadOfficeActs .npcscGeneralOffice = .established ∨
        f.leadOfficeActs .stateCouncilGeneralOffice = .established) ∧
      f.jointlyWithCompetentDepartment = .established) ∧
    (art12ExtraScopeApprovalModel.expected f = .negated ↔
      f.outsideStatutoryScopeNeed = .negated ∨
      (f.leadOfficeActs .npcscGeneralOffice = .negated ∧
        f.leadOfficeActs .stateCouncilGeneralOffice = .negated) ∨
      f.jointlyWithCompetentDepartment = .negated) := by
  constructor
  · simp [art12ExtraScopeApprovalModel, LegalModel.withExpected, art12LeadOffices,
      LawSource.SourceText.literalModel, LegalModel.literal,
      FactStatus.all_eq_established_iff, anyOf_established_iff]
  · simp [art12ExtraScopeApprovalModel, LegalModel.withExpected, art12LeadOffices,
      LawSource.SourceText.literalModel, LegalModel.literal,
      all_cons_negated, all_nil_negated, or_false, anyOf_negated_iff]

/-- 任一办公厅单方决定而未会同有关主管部门，对任意需要性与办公厅主体均不满足第12条联合授权程序。 -/
theorem art12_unilateral_office_insufficient (need : FactStatus) (lead : Art12LeadOffice → FactStatus) :
    art12ExtraScopeApprovalModel.expected ⟨need, lead, .negated⟩ = .negated := by
  exact (art12_extra_scope_iff _).2.mpr (Or.inr (Or.inr rfl))

/-! ## 第13条：国徽及其图案的四类禁止用途 -/

/-- 第13条明列的六项禁止用途（覆盖第（一）至（四）项）。 -/
@[legal_model, legal_non_action] inductive ProhibitedEmblemUse where
  | trademark
  | patentedDesign
  | commercialAd
  | dailyGoodsOrLivingDecor
  | privateCelebrationOrMourning
  | otherStateCouncilGoBannedOccasion
  deriving DecidableEq, Repr

@[legal_model] def prohibitedEmblemUses : LegalModel (List ProhibitedEmblemUse) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 13) "1"
    "国徽及其图案不得用于：\n（一）商标、授予专利权的外观设计、商业广告；\n（二）日常用品、日常生活的陈设布置；\n（三）私人庆吊活动；\n（四）国务院办公厅规定不得使用国徽及其图案的其他场合。").literalModel
    "国徽及其图案禁止用于商标、授予专利权的外观设计、商业广告、日常用品与生活陈设布置、私人庆吊活动以及国务院办公厅规定的其他禁用场合。"
    "实物国徽与国徽图案均受本条限制；破损污损不合规格的禁挂事由见第14条。"
    [.trademark, .patentedDesign, .commercialAd, .dailyGoodsOrLivingDecor,
     .privateCelebrationOrMourning, .otherStateCouncilGoBannedOccasion]

@[legal_model] def prohibitedEmblemUsesMap : EnumerationMapping prohibitedEmblemUses :=
  prohibitedEmblemUses.mapAtoms
    [("商标", .trademark),
     ("授予专利权的外观设计", .patentedDesign),
     ("商业广告", .commercialAd),
     ("日常用品、日常生活的陈设布置", .dailyGoodsOrLivingDecor),
     ("私人庆吊活动", .privateCelebrationOrMourning),
     ("国务院办公厅规定不得使用国徽及其图案的其他场合", .otherStateCouncilGoBannedOccasion)]

@[legal_model] def art13ProhibitedUseModel :
    LegalModel ((ProhibitedEmblemUse → FactStatus) → FactStatus) :=
  prohibitedEmblemUses.withExpected
    (fun u => anyOf prohibitedEmblemUses.expected u)
    (conclusion := "四项所列六类禁用情形任一成立即触发第13条禁止。")
    (scopeNote := "全部排除本条禁因不自动创设使用许可，仍须核对第4至12条依据。")

theorem art13_prohibited_iff (u : ProhibitedEmblemUse → FactStatus) :
    (art13ProhibitedUseModel.expected u = .established ↔
      ∃ k ∈ prohibitedEmblemUses.expected, u k = .established) ∧
    (art13ProhibitedUseModel.expected u = .negated ↔
      ∀ k ∈ prohibitedEmblemUses.expected, u k = .negated) := by
  simp [art13ProhibitedUseModel, LegalModel.withExpected, anyOf_established_iff, anyOf_negated_iff]

/-! ## 第15条：爱国主义教育、中小学教学与新闻媒体宣传职责 -/

/-- 第15条规定的两类具体履责主体（中小学、新闻媒体）及其双项职责。 -/
@[legal_model, legal_non_action] inductive Art15ActorKind where
  | primarySecondarySchool
  | newsMedia
  deriving DecidableEq, Repr

@[legal_model] def art15Actors : LegalModel (List Art15ActorKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 15) "2" "中小学应当教育学生了解国徽的历史和精神内涵。").literalModel
    "中小学负责教育学生了解国徽的历史和精神内涵；新闻媒体负责积极宣传国徽知识并引导正确使用国徽及其图案。"
    "第一款确立国徽为爱国主义教育重要内容，作为整体导向。"
    [.primarySecondarySchool, .newsMedia]
    (supporting :=
      [.related (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 15) "1" "国徽应当作为爱国主义教育的重要内容。") "第一款总括定位。",
       .related (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 15) "3" "新闻媒体应当积极宣传国徽知识，引导公民和组织正确使用国徽及其图案。")
        "第三款规定新闻媒体双项宣传引导义务。"])

@[legal_model] def art15ActorsMap : EnumerationMapping art15Actors :=
  art15Actors.mapAtoms [("中小学", .primarySecondarySchool), ("新闻媒体", .newsMedia)]

@[legal_model] structure Art15EducationMediaFacts where
  isPrimarySecondarySchool : FactStatus
  teachesEmblemHistory : FactStatus
  teachesSpiritualConnotation : FactStatus
  isNewsMedia : FactStatus
  publicizesEmblemKnowledge : FactStatus
  guidesProperUse : FactStatus
  deriving DecidableEq, Repr

/-- 第15条：依次输出（中小学履行教学义务状态，新闻媒体履行宣传引导义务状态）。 -/
@[legal_model] def art15EducationMediaModel :
    LegalModel (Art15EducationMediaFacts → FactStatus × FactStatus) :=
  art15Actors.withExpected
    (fun f =>
      let schoolOk :=
        FactStatus.all [f.isPrimarySecondarySchool, f.teachesEmblemHistory, f.teachesSpiritualConnotation]
      let mediaOk :=
        FactStatus.all [f.isNewsMedia, f.publicizesEmblemKnowledge, f.guidesProperUse]
      (schoolOk, mediaOk))
    (conclusion := "中小学须同时教育学生了解国徽历史与精神内涵；新闻媒体须同时积极宣传国徽知识与引导公民和组织正确使用。")
    (scopeNote := "仅核对第15条第二、三款履责完整性，不涉及具体课程安排或行政处分。")

theorem art15_education_media_iff (f : Art15EducationMediaFacts) :
    ((art15EducationMediaModel.expected f).1 = .established ↔
      f.isPrimarySecondarySchool = .established ∧
      f.teachesEmblemHistory = .established ∧
      f.teachesSpiritualConnotation = .established) ∧
    ((art15EducationMediaModel.expected f).1 = .negated ↔
      f.isPrimarySecondarySchool = .negated ∨
      f.teachesEmblemHistory = .negated ∨
      f.teachesSpiritualConnotation = .negated) ∧
    ((art15EducationMediaModel.expected f).2 = .established ↔
      f.isNewsMedia = .established ∧
      f.publicizesEmblemKnowledge = .established ∧
      f.guidesProperUse = .established) ∧
    ((art15EducationMediaModel.expected f).2 = .negated ↔
      f.isNewsMedia = .negated ∨
      f.publicizesEmblemKnowledge = .negated ∨
      f.guidesProperUse = .negated) := by
  simp [art15EducationMediaModel, LegalModel.withExpected, FactStatus.all_eq_established_iff,
    all_cons_negated, all_nil_negated, or_false]

/-! ## 第17条：国徽管理的统筹协调与分环节监督管理分工 -/

/-- 第17条明列的四项国徽管理与监督职责类别。 -/
@[legal_model, legal_non_action] inductive EmblemSupervisionTask where
  | nationalCoordination
  | localAdminRegionCoordination
  | productionAndSaleSupervision
  | localDisplayUseRecoverySupervision
  deriving DecidableEq, Repr

@[legal_model] def emblemSupervisionTasks : LegalModel (List EmblemSupervisionTask) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 17) "1"
    "国务院办公厅统筹协调全国范围内国徽管理有关工作。地方各级人民政府统筹协调本行政区域内国徽管理有关工作。").literalModel
    "第17条将国徽管理明确划分为全国统筹、地方统筹、制作销售监管和本行政区域悬挂使用收回监管四项职能。"
    "各项职能归属不同法定主体，防止越权或监管缺位。"
    [.nationalCoordination, .localAdminRegionCoordination,
     .productionAndSaleSupervision, .localDisplayUseRecoverySupervision]
    (supporting :=
      [.related (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 17) "2" "各级人民政府市场监督管理部门对国徽的制作和销售实施监督管理。")
        "第二款指定市场监督管理部门监管制作和销售。",
       .related (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 17) "3" "县级人民政府确定的部门对本行政区域内国徽的悬挂、使用和收回实施监督管理。")
        "第三款指定县级人民政府确定的部门监管本行政区域内悬挂、使用和收回。"])

@[legal_model] def emblemSupervisionTasksMap : EnumerationMapping emblemSupervisionTasks :=
  emblemSupervisionTasks.mapAtoms
    [("统筹协调全国范围内国徽管理有关工作", .nationalCoordination),
     ("统筹协调本行政区域内国徽管理有关工作", .localAdminRegionCoordination),
     ("对国徽的制作和销售实施监督管理", .productionAndSaleSupervision),
     ("对本行政区域内国徽的悬挂、使用和收回实施监督管理", .localDisplayUseRecoverySupervision)]

/-- 第17条明列的四类法定管理监督主体。 -/
@[legal_model, legal_non_action] inductive EmblemSupervisorKind where
  | stateCouncilGeneralOffice
  | localPeopleGovernment
  | marketRegulationDept
  | countyGovDesignatedDept
  deriving DecidableEq, Repr

@[legal_model] def emblemSupervisors : LegalModel (List EmblemSupervisorKind) :=
  emblemSupervisionTasks.withExpected
    [.stateCouncilGeneralOffice, .localPeopleGovernment,
     .marketRegulationDept, .countyGovDesignatedDept]
    (conclusion := "四类主体分别对应全国统筹、地方统筹、制作销售监管及本行政区域悬挂使用收回监管。")
    (scopeNote := "仅对应第17条明列主体，具体县级政府确定的部门依地方确定文件核实。")

@[legal_model] def emblemSupervisorsMap : EnumerationMapping emblemSupervisors :=
  emblemSupervisors.mapAtoms
    [("国务院办公厅", .stateCouncilGeneralOffice),
     ("地方各级人民政府", .localPeopleGovernment),
     ("各级人民政府市场监督管理部门", .marketRegulationDept),
     ("县级人民政府确定的部门", .countyGovDesignatedDept)]

@[legal_model, legal_organization_use] def emblemSupervisorsRefs :
    OrganizationReferences emblemSupervisorsMap :=
  emblemSupervisorsMap.orgRefs fun
    | .localPeopleGovernment => some (.organizationType localGovernmentType)
    | _ => none

/-- 第17条：判断特定主体在指定地域范围内对特定国徽管理任务是否具备法定职权。 -/
@[legal_model] def art17SupervisionModel :
    LegalModel (EmblemSupervisorKind → EmblemSupervisionTask → FactStatus → FactStatus) :=
  emblemSupervisionTasks.withExpected
    (fun sup task withinJurisdiction =>
      let matchesTask := match sup, task with
        | .stateCouncilGeneralOffice, .nationalCoordination => true
        | .localPeopleGovernment, .localAdminRegionCoordination => true
        | .marketRegulationDept, .productionAndSaleSupervision => true
        | .countyGovDesignatedDept, .localDisplayUseRecoverySupervision => true
        | _, _ => false
      (FactStatus.ofBool matchesTask).and withinJurisdiction)
    (conclusion := "四类主体与四项国徽管理监督职责一一对应，且地方及县级主体须在本行政区域管辖范围内履职。")
    (scopeNote := "市场监管部门不直接取代县级确定部门的悬挂收回监管，反之亦然（除非县级政府另行指定同一部门）。")

theorem art17_supervision_division_iff (sup : EmblemSupervisorKind)
    (task : EmblemSupervisionTask) (inScope : FactStatus) :
    (art17SupervisionModel.expected sup task inScope = .established ↔
      ((sup = .stateCouncilGeneralOffice ∧ task = .nationalCoordination) ∨
       (sup = .localPeopleGovernment ∧ task = .localAdminRegionCoordination) ∨
       (sup = .marketRegulationDept ∧ task = .productionAndSaleSupervision) ∨
       (sup = .countyGovDesignatedDept ∧ task = .localDisplayUseRecoverySupervision)) ∧
      inScope = .established) ∧
    (art17SupervisionModel.expected sup task inScope = .negated ↔
      ¬ ((sup = .stateCouncilGeneralOffice ∧ task = .nationalCoordination) ∨
         (sup = .localPeopleGovernment ∧ task = .localAdminRegionCoordination) ∨
         (sup = .marketRegulationDept ∧ task = .productionAndSaleSupervision) ∨
         (sup = .countyGovDesignatedDept ∧ task = .localDisplayUseRecoverySupervision)) ∨
      inScope = .negated) := by
  cases sup <;> cases task <;> cases inScope <;> decide

/-! ## 第18条：公共场合故意侮辱国徽的刑责与十五日以下拘留分流 -/

/-- 第18条明列的五种侮辱国徽行为方式。 -/
@[legal_model, legal_action] inductive EmblemInsultMeans where
  | burn | destroy | scribble | defile | trample
  deriving DecidableEq, Repr

@[legal_model] def emblemInsultMeans : LegalModel (List EmblemInsultMeans) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 18) "1"
    "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国徽的，依法追究刑事责任；情节较轻的，由公安机关处以十五日以下拘留。").literalModel
    "第18条明列焚烧、毁损、涂划、玷污、践踏五种方式，并以“等方式”保留其他侮辱方式。"
    "须同时具备公共场合、故意与侮辱中华人民共和国国徽三项要件。"
    [.burn, .destroy, .scribble, .defile, .trample]

@[legal_model] def emblemInsultMeansMap : EnumerationMapping emblemInsultMeans :=
  emblemInsultMeans.mapAtoms
    [("焚烧", .burn), ("毁损", .destroy), ("涂划", .scribble),
     ("玷污", .defile), ("践踏", .trample)]

@[legal_model] def emblemInsultMeansActionAdapter :
    LegalModel (EmblemInsultMeans → List Shared.ActionVocabulary.Action) :=
  emblemInsultMeans.withExpected
    (fun _ => [.conduct])
    (conclusion := "五种方式在抽象动作层均属实施侮辱行为，具体主观故意与侮辱性由本条另核。")
    (scopeNote := "不从客观毁损行为直接推定故意。")

@[legal_model] def art18DetainingAuthority : LegalModel (List OrgType) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 18) "1" "公安机关").literalModel
    "情节较轻分支的行政拘留处罚主体限定为公安机关。"
    "不判断个案地域管辖。"
    [publicSecurityType]

@[legal_model] def art18DetainingAuthorityMap : EnumerationMapping art18DetainingAuthority :=
  art18DetainingAuthority.mapSingleExplicit "公安机关" [publicSecurityType]

@[legal_model, legal_organization_use] def art18DetainingAuthorityRefs :
    OrganizationReferences art18DetainingAuthorityMap :=
  art18DetainingAuthorityMap.uniformOrgType publicSecurityType

/-- 第18条公共场合故意侮辱国徽行为事实输入。 -/
@[legal_model] structure Art18ConductFacts where
  publicPlace : FactStatus
  intentional : FactStatus
  insultsNationalEmblem : FactStatus
  specifiedMeans : EmblemInsultMeans → FactStatus
  otherMeans : FactStatus

/-- 第18条共同构成要件核查。 -/
@[legal_model] def art18CommonConditionModel : LegalModel (Art18ConductFacts → FactStatus) :=
  emblemInsultMeans.withExpected
    (fun c =>
      FactStatus.all
        [c.publicPlace, c.intentional, c.insultsNationalEmblem,
         (anyOf emblemInsultMeans.expected c.specifiedMeans).or c.otherMeans])
    (conclusion := "须同时核实公共场合、故意、侮辱中华人民共和国国徽及明列五种或其他侮辱方式。")
    (scopeNote := "非公共场合或过失损毁不满足本条共同构成要件。")

/-- 第18条：在共同构成要件成立时，按“情节较轻”分流输出（依法追究刑责，公安机关拘留分支）。 -/
@[legal_model] def art18InsultRouteModel :
    LegalModel (Art18ConductFacts → FactStatus → FactStatus × FactStatus) :=
  emblemInsultMeans.withExpected
    (fun c minor =>
      let base := art18CommonConditionModel.expected c
      (base.and minor.not, base.and minor))
    (conclusion := "共同构成要件成立时，非情节较轻进入刑责轨道，情节较轻进入公安机关十五日以下拘留轨道；共同要件已否定时两轨均否定；共同要件未核实时，已被情节判断排除的分支为否定，其余分支未定。")
    (scopeNote := "不替代刑法第299条定罪量刑或治安管理处罚具体裁量；注意本条未如国歌法第15条另设“警告”选项。")

/-- 第18条共同构成要件与分流轨道全称三态刻画（显式展开 `art18CommonConditionModel` 全部要件：
公共场合、故意、侮辱国徽、五类明列方式与兜底方式，覆盖刑责与拘留两项输出及三态保护）。 -/
theorem art18_route_iff (c : Art18ConductFacts) (minor : FactStatus) :
    (art18CommonConditionModel.expected c = .established ↔
      c.publicPlace = .established ∧
      c.intentional = .established ∧
      c.insultsNationalEmblem = .established ∧
      ((∃ m ∈ emblemInsultMeans.expected, c.specifiedMeans m = .established) ∨
       c.otherMeans = .established)) ∧
    (art18CommonConditionModel.expected c = .negated ↔
      c.publicPlace = .negated ∨
      c.intentional = .negated ∨
      c.insultsNationalEmblem = .negated ∨
      ((∀ m ∈ emblemInsultMeans.expected, c.specifiedMeans m = .negated) ∧
       c.otherMeans = .negated)) ∧
    ((art18InsultRouteModel.expected c minor).1 = .established ↔
      art18CommonConditionModel.expected c = .established ∧ minor = .negated) ∧
    ((art18InsultRouteModel.expected c minor).1 = .negated ↔
      art18CommonConditionModel.expected c = .negated ∨ minor = .established) ∧
    ((art18InsultRouteModel.expected c minor).2 = .established ↔
      art18CommonConditionModel.expected c = .established ∧ minor = .established) ∧
    ((art18InsultRouteModel.expected c minor).2 = .negated ↔
      art18CommonConditionModel.expected c = .negated ∨ minor = .negated) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [art18CommonConditionModel, LegalModel.withExpected, FactStatus.all_eq_established_iff,
      or_established_iff, anyOf_established_iff]
  · simp [art18CommonConditionModel, LegalModel.withExpected, all_cons_negated, all_nil_negated, or_false,
      FactStatus.or_eq_negated_iff, anyOf_negated_iff]
  · simp [art18InsultRouteModel, LegalModel.withExpected, FactStatus.and_eq_established_iff,
      not_established_iff]
  · simp [art18InsultRouteModel, LegalModel.withExpected, and_negated_iff, not_negated_iff]
  · simp [art18InsultRouteModel, LegalModel.withExpected, FactStatus.and_eq_established_iff]
  · simp [art18InsultRouteModel, LegalModel.withExpected, and_negated_iff]

/-- 第18条较轻分支公安机关十五日以下拘留方案核查：未知机关（`none`）或 0 日/缺失日数保持未定；
已核定非公安机关或拟处 16 日及以上明确否定；公安机关 1 至 15 日合规。 -/
@[legal_model] def art18DetentionLimitModel :
    LegalModel (Option OrgType → Option Nat → FactStatus) :=
  art18DetainingAuthority.withExpected
    (fun issuer days =>
      let organOk : FactStatus := match issuer with
        | none => .undetermined
        | some o => FactStatus.ofBool (art18DetainingAuthority.expected.contains o)
      let daysOk : FactStatus := match days with
        | none => .undetermined
        | some n => if n == 0 then .undetermined else FactStatus.ofBool (decide (n ≤ 15))
      organOk.and daysOk)
    (conclusion := "“十五日以下”包含本数 15 日；公安机关拟处 1 至 15 日拘留合规；非公安机关或 16 日及以上拘留明确否定；未知机关（`none`）、0 日或缺失日数在无否定前提下保持未定。")
    (scopeNote := "独立于第18条违法构成要件检验处罚主体与拘留日数上限，不创设法定下限。")

theorem art18_detention_edges :
    art18DetentionLimitModel.expected (some publicSecurityType) (some 14) = .established ∧
    art18DetentionLimitModel.expected (some publicSecurityType) (some 15) = .established ∧
    art18DetentionLimitModel.expected (some publicSecurityType) (some 16) = .negated ∧
    art18DetentionLimitModel.expected (some localGovernmentType) (some 10) = .negated ∧
    art18DetentionLimitModel.expected none (some 10) = .undetermined ∧
    art18DetentionLimitModel.expected (some publicSecurityType) (some 0) = .undetermined ∧
    art18DetentionLimitModel.expected (some publicSecurityType) none = .undetermined := by
  decide

/-- 第18条拘留上限全称三态刻画：独立于违法构成要件，对任意可选机关与日数严格刻画合规、否定与未定三态。 -/
theorem art18_detention_limit_iff (issuer : Option OrgType) (days : Option Nat) :
    (art18DetentionLimitModel.expected issuer days = .established ↔
      issuer = some publicSecurityType ∧ ∃ n, days = some n ∧ 0 < n ∧ n ≤ 15) ∧
    (art18DetentionLimitModel.expected issuer days = .negated ↔
      (∃ o, issuer = some o ∧ o ≠ publicSecurityType) ∨
      (∃ n, days = some n ∧ 15 < n)) := by
  cases issuer with
  | none =>
    cases days with
    | none => simp [art18DetentionLimitModel, LegalModel.withExpected, FactStatus.and]
    | some n =>
      cases n with
      | zero => simp [art18DetentionLimitModel, LegalModel.withExpected, FactStatus.and]
      | succ k =>
        simp only [art18DetentionLimitModel, LegalModel.withExpected, beq_iff_eq, Nat.succ_ne_zero,
          ↓reduceIte, reduceCtorEq, false_and, iff_false, Option.some.injEq, exists_eq_left',
          exists_false, false_or]
        cases hle : decide (k + 1 ≤ 15)
        · simp_all [FactStatus.ofBool, FactStatus.and]; omega
        · simp_all [FactStatus.ofBool, FactStatus.and]
  | some o =>
    by_cases ho : o = publicSecurityType
    · subst ho
      cases days with
      | none =>
        simp [art18DetentionLimitModel, LegalModel.withExpected, art18DetainingAuthority,
          LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool, FactStatus.and]
      | some n =>
        cases n with
        | zero =>
          simp [art18DetentionLimitModel, LegalModel.withExpected, art18DetainingAuthority,
            LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool, FactStatus.and]
        | succ k =>
          simp only [art18DetentionLimitModel, LegalModel.withExpected, art18DetainingAuthority,
            LawSource.SourceText.literalModel, LegalModel.literal, List.contains_eq_mem,
            List.mem_singleton, decide_true, FactStatus.ofBool, beq_iff_eq, Nat.succ_ne_zero,
            ↓reduceIte, Option.some.injEq, true_and, exists_eq_left', Nat.zero_lt_succ]
          cases hle : decide (k + 1 ≤ 15)
          · simp_all [FactStatus.and]; omega
          · simp_all [FactStatus.and]
    · cases days with
      | none =>
        simp [art18DetentionLimitModel, LegalModel.withExpected, art18DetainingAuthority,
          LawSource.SourceText.literalModel, LegalModel.literal, ho, FactStatus.ofBool, FactStatus.and]
      | some n =>
        cases n with
        | zero =>
          simp [art18DetentionLimitModel, LegalModel.withExpected, art18DetainingAuthority,
            LawSource.SourceText.literalModel, LegalModel.literal, ho, FactStatus.ofBool, FactStatus.and]
        | succ k =>
          simp only [art18DetentionLimitModel, LegalModel.withExpected, art18DetainingAuthority,
            LawSource.SourceText.literalModel, LegalModel.literal, List.contains_eq_mem,
            List.mem_singleton, FactStatus.ofBool, beq_iff_eq, Nat.succ_ne_zero,
            ↓reduceIte, Option.some.injEq, ho, false_and, iff_false, exists_eq_left']
          cases decide (k + 1 ≤ 15) <;> simp [FactStatus.and, ho]

/-! ## 第19条：1991-10-01 原施行日与 2021-01-01 第二次修正施行日双边界 -/

/-- 第19条保留的原法施行日（1991 年 10 月 1 日）。 -/
@[legal_model] def originalCommencementDate : Ymd := ⟨1991, 10, 1⟩

/-- 2020-10-17 第二次修正决定的施行日（2021 年 1 月 1 日）。 -/
@[legal_model] def secondAmendmentEffectiveDate : Ymd := ⟨2021, 1, 1⟩

/-- 第19条：以精确 `Ymd` 分别输出（本法原施行日已到达，2020 年第二次修正版已施行）。 -/
@[legal_model] def art19CommencementModel : LegalModel (Ymd → FactStatus × FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 19) "1" "本法自1991年10月1日起施行。").literalModel
    "第19条正文保留原始施行日 1991 年 10 月 1 日，而 2020 年 10 月 17 日第二次修正决定自 2021 年 1 月 1 日起施行（例如第7条网站首页使用、第9条法定货币、第10条公民佩戴徽章及第17条监管分工均随该修正生效）。"
    "精确区分两处时间边界，避免将 1991-10-01 误当作 2020 年新增条款的生效起点；非法公历日期失败关闭为未定。"
    (fun d =>
      if !d.valid then (.undetermined, .undetermined)
      else (FactStatus.ofBool (originalCommencementDate.le d),
            FactStatus.ofBool (secondAmendmentEffectiveDate.le d)))
    (methods := [.literal, .historical])
    (assumptions := ["采用 `CnLaw.TimePeriod.Ymd` 公历日期校验，非法公历日期返回 `.undetermined`。"])
    (externalFacts := ["待核查行为或事件发生的实际公历日期。"])

theorem art19_dual_commencement_boundaries :
    art19CommencementModel.expected ⟨1991, 9, 30⟩ = (.negated, .negated) ∧
    art19CommencementModel.expected ⟨1991, 10, 1⟩ = (.established, .negated) ∧
    art19CommencementModel.expected ⟨2020, 12, 31⟩ = (.established, .negated) ∧
    art19CommencementModel.expected ⟨2021, 1, 1⟩ = (.established, .established) ∧
    art19CommencementModel.expected ⟨2021, 2, 29⟩ = (.undetermined, .undetermined) := by
  decide

/-- 第19条全称三态刻画：对任意日期 `d`，同时完整刻画原法施行与二次修正施行两项输出的成立、否定及非法日期未定保护。 -/
theorem art19_commencement_iff (d : Ymd) :
    ((art19CommencementModel.expected d).1 = .established ↔
      d.valid = true ∧ originalCommencementDate.le d = true) ∧
    ((art19CommencementModel.expected d).1 = .negated ↔
      d.valid = true ∧ originalCommencementDate.le d = false) ∧
    ((art19CommencementModel.expected d).2 = .established ↔
      d.valid = true ∧ secondAmendmentEffectiveDate.le d = true) ∧
    ((art19CommencementModel.expected d).2 = .negated ↔
      d.valid = true ∧ secondAmendmentEffectiveDate.le d = false) ∧
    (d.valid = false → art19CommencementModel.expected d = (.undetermined, .undetermined)) := by
  simp only [art19CommencementModel, LawSource.SourceText.literalModel, LegalModel.literal]
  cases hv : d.valid <;> cases h1 : originalCommencementDate.le d <;>
    cases h2 : secondAmendmentEffectiveDate.le d <;> simp [FactStatus.ofBool]

/-! ## 合成边界回归示例 -/

example :
    art11ForeignUseApprovalModel.expected ⟨.established, .established, .negated⟩ = .negated ∧
    art11ForeignUseApprovalModel.expected ⟨.established, .established, .established⟩ = .established ∧
    art10PermittedUseModel.expected
      ⟨.negated, .negated, .negated, .negated, .established, .negated, .established⟩ = .negated ∧
    art10PermittedUseModel.expected
      ⟨.negated, .negated, .negated, .negated, .established, .established, .established⟩ = .established := by
  decide

/-! ## 逐条机器核验映射与投影（第9–13、15、17–19条） -/

/-- 第9–13、15、17–19条逐条机器核验规范条款标记。 -/
@[legal_model, legal_non_action] inductive PermittedUseNormClause where
  | art9p1SovereigntyMarker
  | art9p2LegalTender
  | art10p1CredentialsLead
  | art10p2CoreInsignia
  | art10p3CitizenBadge
  | art11p1ForeignUseProcedure
  | art12p1ExtraScopeProcedure
  | art13p1ProhibitionLead
  | art15p1PatrioticEducation
  | art15p2SchoolEducation
  | art15p3MediaPublicity
  | art17p1CoordinationAuthority
  | art17p2MarketSupervision
  | art17p3DisplaySupervision
  | art18p1InsultPenalty
  | art19p1Commencement
  deriving DecidableEq, Repr

@[legal_model] def art9p1NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 9) "1"
    "标示国界线的界桩、界碑和标示领海基点方位的标志碑以及其他用于显示国家主权的标志物可以使用国徽图案。").literalModel
    "国界线界桩界碑、领海基点标志碑及其他显示国家主权标志物可以使用国徽图案。"
    "仅核对第9条第1款许可规范。"
    [.art9p1SovereigntyMarker]

@[legal_model] def art9p1NormMap : EnumerationMapping art9p1NormModel :=
  art9p1NormModel.mapSingleExplicit
    "标示国界线的界桩、界碑和标示领海基点方位的标志碑以及其他用于显示国家主权的标志物可以使用国徽图案"
    [.art9p1SovereigntyMarker]

@[norm_projection] def art9p1Projection : EnumerationProjection art9p1NormModel :=
  art9p1NormMap.statement .permission
    "标示国界线的界桩、界碑和标示领海基点方位的标志碑以及其他用于显示国家主权的标志物"
    (decode := art9p1NormMap.decodeWrapped
      "标示国界线的界桩、界碑和标示领海基点方位的标志碑以及其他用于显示国家主权的标志物可以" "")

@[legal_model] def art9p2NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 9) "2"
    "中国人民银行发行的法定货币可以使用国徽图案。").literalModel
    "中国人民银行发行的法定货币可以使用国徽图案。"
    "仅核对第9条第2款许可规范。"
    [.art9p2LegalTender]

@[legal_model] def art9p2NormMap : EnumerationMapping art9p2NormModel :=
  art9p2NormModel.mapSingleExplicit "中国人民银行发行的法定货币可以使用国徽图案"
    [.art9p2LegalTender]

@[norm_projection] def art9p2Projection : EnumerationProjection art9p2NormModel :=
  art9p2NormMap.statement .permission "中国人民银行发行的法定货币"
    (decode := art9p2NormMap.decodeWrapped "中国人民银行发行的法定货币可以" "")

@[legal_model] def art10p1LeadModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 10) "1"
    "下列证件、证照可以使用国徽图案：").literalModel
    "第10条第1款统领三类可以使用国徽图案的证件、证照。"
    "仅核对第10条第1款统领句；上游抽取未将第（一）至（三）项列入引句，三项原文映射见 `art10UsesMap`。"
    [.art10p1CredentialsLead]

@[legal_model] def art10p1LeadMap : EnumerationMapping art10p1LeadModel :=
  art10p1LeadModel.mapSingleExplicit "下列证件、证照可以使用国徽图案" [.art10p1CredentialsLead]

@[norm_projection] def art10p1LeadProjection : EnumerationProjection art10p1LeadModel :=
  art10p1LeadMap.statement .permission
    "国家机关工作人员的工作证件、执法证件等；国家机关颁发的营业执照、许可证书、批准证书、资格证书、权利证书等；居民身份证，中华人民共和国护照等法定出入境证件"
    (decode := art10p1LeadMap.decodeWrapped "下列证件、证照可以" "")

@[legal_model] def art10p2NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 10) "2"
    "国家机关和武装力量的徽章可以将国徽图案作为核心图案。").literalModel
    "国家机关和武装力量的徽章可以将国徽图案作为核心图案。"
    "仅核对第10条第2款许可规范。"
    [.art10p2CoreInsignia]

@[legal_model] def art10p2NormMap : EnumerationMapping art10p2NormModel :=
  art10p2NormModel.mapSingleExplicit "国家机关和武装力量的徽章可以将国徽图案作为核心图案"
    [.art10p2CoreInsignia]

@[norm_projection] def art10p2Projection : EnumerationProjection art10p2NormModel :=
  art10p2NormMap.statement .permission "国家机关和武装力量的徽章"
    (decode := art10p2NormMap.decodeWrapped "国家机关和武装力量的徽章可以" "")

@[legal_model] def art10p3NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 10) "3"
    "公民在庄重的场合可以佩戴国徽徽章，表达爱国情感。").literalModel
    "公民在庄重的场合可以佩戴国徽徽章表达爱国情感。"
    "仅核对第10条第3款条件许可规范。"
    [.art10p3CitizenBadge]

@[legal_model] def art10p3NormMap : EnumerationMapping art10p3NormModel :=
  art10p3NormModel.mapSingleExplicit "公民在庄重的场合可以佩戴国徽徽章，表达爱国情感"
    [.art10p3CitizenBadge]

@[norm_projection] def art10p3Projection : EnumerationProjection art10p3NormModel :=
  art10p3NormMap.statement .permission "公民"
    (decode := art10p3NormMap.decodeExact
      "在庄重的场合佩戴国徽徽章，表达爱国情感"
      "公民在庄重的场合可以佩戴国徽徽章，表达爱国情感")
    (prerequisites := ["庄重的场合"])

@[legal_model] def art11p1NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 11) "1"
    "外事活动和国家驻外使馆、领馆以及其他外交代表机构对外使用国徽图案的办法，由外交部规定，报国务院批准后施行。").literalModel
    "外事活动和驻外外交代表机构对外使用国徽图案的办法由外交部规定并报国务院批准后施行。"
    "仅核对第11条第1款授权制定与批准程序。"
    [.art11p1ForeignUseProcedure]

@[legal_model] def art11p1NormMap : EnumerationMapping art11p1NormModel :=
  art11p1NormModel.mapSingleExplicit
    "外事活动和国家驻外使馆、领馆以及其他外交代表机构对外使用国徽图案的办法，由外交部规定，报国务院批准后施行"
    [.art11p1ForeignUseProcedure]

@[norm_projection] def art11p1Projection : EnumerationProjection art11p1NormModel :=
  art11p1NormMap.statement .procedure "外交部"
    (decode := art11p1NormMap.decodeExact
      "规定外事活动和国家驻外使馆、领馆以及其他外交代表机构对外使用国徽图案的办法，报国务院批准后施行"
      "外事活动和国家驻外使馆、领馆以及其他外交代表机构对外使用国徽图案的办法，由外交部规定，报国务院批准后施行")

@[legal_model] def art12p1NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 12) "1"
    "在本法规定的范围以外需要悬挂国徽或者使用国徽图案的，由全国人民代表大会常务委员会办公厅或者国务院办公厅会同有关主管部门规定。").literalModel
    "本法规定范围以外需要悬挂国徽或使用国徽图案的，由两家办公厅之一会同有关主管部门规定。"
    "仅核对第12条第1款范围外联合授权程序。"
    [.art12p1ExtraScopeProcedure]

@[legal_model] def art12p1NormMap : EnumerationMapping art12p1NormModel :=
  art12p1NormModel.mapSingleExplicit
    "在本法规定的范围以外需要悬挂国徽或者使用国徽图案的，由全国人民代表大会常务委员会办公厅或者国务院办公厅会同有关主管部门规定"
    [.art12p1ExtraScopeProcedure]

@[norm_projection] def art12p1Projection : EnumerationProjection art12p1NormModel :=
  art12p1NormMap.statement .procedure
    "全国人民代表大会常务委员会办公厅或者国务院办公厅会同有关主管部门"
    (decode := art12p1NormMap.decodeExact
      "规定在本法规定的范围以外需要悬挂国徽或者使用国徽图案的情形"
      "在本法规定的范围以外需要悬挂国徽或者使用国徽图案的，由全国人民代表大会常务委员会办公厅或者国务院办公厅会同有关主管部门规定")
    (prerequisites := ["在本法规定的范围以外需要悬挂国徽或者使用国徽图案"])

@[legal_model] def art13p1LeadModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 13) "1"
    "国徽及其图案不得用于：").literalModel
    "第13条第1款统领四项禁止使用国徽及其图案的场合。"
    "仅核对第13条第1款统领句；上游抽取未将第（一）至（四）项列入引句，四项原文映射见 `prohibitedEmblemUsesMap`。"
    [.art13p1ProhibitionLead]

@[legal_model] def art13p1LeadMap : EnumerationMapping art13p1LeadModel :=
  art13p1LeadModel.mapSingleExplicit "国徽及其图案不得用于" [.art13p1ProhibitionLead]

@[norm_projection] def art13p1LeadProjection : EnumerationProjection art13p1LeadModel :=
  art13p1LeadMap.statement .prohibition "任何组织和个人"
    (decode := art13p1LeadMap.decodeExact
      "不得将国徽及其图案用于商标、授予专利权的外观设计、商业广告、日常用品、日常生活的陈设布置、私人庆吊活动以及国务院办公厅规定不得使用的其他场合"
      "国徽及其图案不得用于")

@[legal_model] def art15p1NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 15) "1"
    "国徽应当作为爱国主义教育的重要内容。").literalModel
    "国徽应当作为爱国主义教育的重要内容。"
    "仅核对第15条第1款爱国主义教育定位义务。"
    [.art15p1PatrioticEducation]

@[legal_model] def art15p1NormMap : EnumerationMapping art15p1NormModel :=
  art15p1NormModel.mapSingleExplicit "国徽应当作为爱国主义教育的重要内容"
    [.art15p1PatrioticEducation]

@[norm_projection] def art15p1Projection : EnumerationProjection art15p1NormModel :=
  art15p1NormMap.statement .duty "国家和社会"
    (decode := art15p1NormMap.decodeExact
      "应当将国徽作为爱国主义教育的重要内容"
      "国徽应当作为爱国主义教育的重要内容")

@[legal_model] def art15p2NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 15) "2"
    "中小学应当教育学生了解国徽的历史和精神内涵。").literalModel
    "中小学应当教育学生了解国徽的历史和精神内涵。"
    "仅核对第15条第2款中小学教育义务。"
    [.art15p2SchoolEducation]

@[legal_model] def art15p2NormMap : EnumerationMapping art15p2NormModel :=
  art15p2NormModel.mapSingleExplicit "中小学应当教育学生了解国徽的历史和精神内涵"
    [.art15p2SchoolEducation]

@[norm_projection] def art15p2Projection : EnumerationProjection art15p2NormModel :=
  art15p2NormMap.statement .duty "中小学"
    (decode := art15p2NormMap.decodeWrapped "中小学" "")

@[legal_model] def art15p3NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 15) "3"
    "新闻媒体应当积极宣传国徽知识，引导公民和组织正确使用国徽及其图案。").literalModel
    "新闻媒体应当积极宣传国徽知识并引导公民和组织正确使用国徽及其图案。"
    "仅核对第15条第3款新闻媒体宣传引导义务。"
    [.art15p3MediaPublicity]

@[legal_model] def art15p3NormMap : EnumerationMapping art15p3NormModel :=
  art15p3NormModel.mapSingleExplicit "新闻媒体应当积极宣传国徽知识，引导公民和组织正确使用国徽及其图案"
    [.art15p3MediaPublicity]

@[norm_projection] def art15p3Projection : EnumerationProjection art15p3NormModel :=
  art15p3NormMap.statement .duty "新闻媒体"
    (decode := art15p3NormMap.decodeWrapped "新闻媒体" "")

@[legal_model] def art17p1NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 17) "1"
    "国务院办公厅统筹协调全国范围内国徽管理有关工作。地方各级人民政府统筹协调本行政区域内国徽管理有关工作。").literalModel
    "国务院办公厅与地方各级人民政府分别在全国范围和本行政区域内统筹协调国徽管理工作。"
    "仅核对第17条第1款统筹协调职权。"
    [.art17p1CoordinationAuthority]

@[legal_model] def art17p1NormMap : EnumerationMapping art17p1NormModel :=
  art17p1NormModel.mapSingleExplicit
    "国务院办公厅统筹协调全国范围内国徽管理有关工作。地方各级人民政府统筹协调本行政区域内国徽管理有关工作"
    [.art17p1CoordinationAuthority]

@[norm_projection] def art17p1Projection : EnumerationProjection art17p1NormModel :=
  art17p1NormMap.statement .authority "国务院办公厅、地方各级人民政府"
    (decode := art17p1NormMap.decodeExact
      "统筹协调全国范围内或本行政区域内国徽管理有关工作"
      "国务院办公厅统筹协调全国范围内国徽管理有关工作。地方各级人民政府统筹协调本行政区域内国徽管理有关工作")
    (territorialScope := some "全国范围/本行政区域")

@[legal_model] def art17p2NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 17) "2"
    "各级人民政府市场监督管理部门对国徽的制作和销售实施监督管理。").literalModel
    "各级人民政府市场监督管理部门对国徽的制作和销售实施监督管理。"
    "仅核对第17条第2款市场监管职权。"
    [.art17p2MarketSupervision]

@[legal_model] def art17p2NormMap : EnumerationMapping art17p2NormModel :=
  art17p2NormModel.mapSingleExplicit "各级人民政府市场监督管理部门对国徽的制作和销售实施监督管理"
    [.art17p2MarketSupervision]

@[norm_projection] def art17p2Projection : EnumerationProjection art17p2NormModel :=
  art17p2NormMap.statement .authority "各级人民政府市场监督管理部门"
    (decode := art17p2NormMap.decodeWrapped "各级人民政府市场监督管理部门" "")

@[legal_model] def art17p3NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 17) "3"
    "县级人民政府确定的部门对本行政区域内国徽的悬挂、使用和收回实施监督管理。").literalModel
    "县级人民政府确定的部门对本行政区域内国徽的悬挂、使用和收回实施监督管理。"
    "仅核对第17条第3款县级确定部门监管职权。"
    [.art17p3DisplaySupervision]

@[legal_model] def art17p3NormMap : EnumerationMapping art17p3NormModel :=
  art17p3NormModel.mapSingleExplicit "县级人民政府确定的部门对本行政区域内国徽的悬挂、使用和收回实施监督管理"
    [.art17p3DisplaySupervision]

@[norm_projection] def art17p3Projection : EnumerationProjection art17p3NormModel :=
  art17p3NormMap.statement .authority "县级人民政府确定的部门"
    (decode := art17p3NormMap.decodeWrapped "县级人民政府确定的部门" "")
    (territorialScope := some "本行政区域")

@[legal_model] def art18p1NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 18) "1"
    "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国徽的，依法追究刑事责任；情节较轻的，由公安机关处以十五日以下拘留。").literalModel
    "在公共场合故意侮辱国徽的依法追究刑责，情节较轻的由公安机关处以十五日以下拘留。"
    "仅核对第18条第1款法律责任分流与十五日以下拘留上限。"
    [.art18p1InsultPenalty]

@[legal_model] def art18p1NormMap : EnumerationMapping art18p1NormModel :=
  art18p1NormModel.mapSingleExplicit
    "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国徽的，依法追究刑事责任；情节较轻的，由公安机关处以十五日以下拘留"
    [.art18p1InsultPenalty]

@[norm_projection] def art18p1Projection : EnumerationProjection art18p1NormModel :=
  art18p1NormMap.statement .penalty "在公共场合故意侮辱国徽的行为人"
    (decode := art18p1NormMap.decodeWrapped
      "在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国徽的，" "")
    (prerequisites := ["在公共场合故意以焚烧、毁损、涂划、玷污、践踏等方式侮辱中华人民共和国国徽"])
    (quantityConstraint := some "十五日以下拘留")

@[legal_model] def art19p1NormModel : LegalModel (List PermittedUseNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_021", "2020-10-17"⟩ (.ordinary 19) "1"
    "本法自1991年10月1日起施行。").literalModel
    "第19条正文保留本法自1991年10月1日起施行的原始施行日规定。"
    "仅核对第19条第1款原始施行日效力条款；2020年第二次修正决定施行日2021-01-01见 `art19CommencementModel`。"
    [.art19p1Commencement]

@[legal_model] def art19p1NormMap : EnumerationMapping art19p1NormModel :=
  art19p1NormModel.mapSingleExplicit "本法自1991年10月1日起施行" [.art19p1Commencement]

@[norm_projection] def art19p1Projection : EnumerationProjection art19p1NormModel :=
  art19p1NormMap.statement .effect "本法"
    (decode := art19p1NormMap.decodeWrapped "本法" "")
    (proceduralTiming := some "1991年10月1日")

/-! ## 第11、12条特别使用规定的证据核查

第11条第1款的“批准后施行”按同一办法的事件顺序核查。时间用同一时间轴上的
自然数刻度，闭区间表示可能时点。两事件均已发生且可独立取值时适用。
只有日期时应覆盖当日全部可能刻度。
第12条第1款按同一范围外需求逐件核查规定。记录以制定行为为单位，可综合多份材料
证明同一行为。会同须针对该件中法定办公厅的制定行为，不能从另一件移入。 -/

/-- 两事件各自的可能时点范围。缺少任一范围用外层 none 表示。 -/
@[legal_model] structure Art11Timing where
  approvalFirst : Nat
  approvalLast : Nat
  effectFirst : Nat
  effectLast : Nat

/-- 区间颠倒不产生空真结论。 -/
@[legal_model] def approvalOrder : Option Art11Timing → FactStatus
  | none => .undetermined
  | some t =>
    if t.approvalLast < t.approvalFirst ∨ t.effectLast < t.effectFirst then .undetermined
    else if t.approvalLast < t.effectFirst then .established
    else if t.effectLast ≤ t.approvalFirst then .negated
    else .undetermined

/-- 第11条第1款。批准事实本身不证明施行顺序。 -/
@[legal_model] def art11ImplementationModel :
    LegalModel (Art11ForeignRuleFacts → Option Art11Timing → FactStatus) :=
  art11p1NormModel.withExpected
    (fun f t => (art11ForeignUseApprovalModel.expected f).and (approvalOrder t))
    (conclusion := "核实对外使用范围、外交部规定和报国务院批准后，还须核实施行晚于批准。")
    (scopeNote := "核查同一办法的施行程序，不设最短等待期，不判断具体使用是否合法。")

/-- 第11条第1款。所有可能组合都严格有序才肯定，全部反向或同时才否定顺序。 -/
theorem art11_order_all_times (a b c d : Nat) (hab : a ≤ b) (hcd : c ≤ d) :
    (approvalOrder (some ⟨a,b,c,d⟩) = .established ↔
      ∀ x y : Nat, a ≤ x → x ≤ b → c ≤ y → y ≤ d → x < y) ∧
    (approvalOrder (some ⟨a,b,c,d⟩) = .negated ↔
      ∀ x y : Nat, a ≤ x → x ≤ b → c ≤ y → y ≤ d → y ≤ x) := by
  simp only [approvalOrder, Nat.not_lt_of_le hab, Nat.not_lt_of_le hcd, or_self, ite_false]
  have forward : (∀ x y : Nat, a ≤ x → x ≤ b → c ≤ y → y ≤ d → x < y) ↔ b < c :=
    ⟨fun h => h b c hab (Nat.le_refl _) (Nat.le_refl _) hcd, by intros; omega⟩
  have reverse : (∀ x y : Nat, a ≤ x → x ≤ b → c ≤ y → y ≤ d → y ≤ x) ↔ d ≤ a :=
    ⟨fun h => h a d (Nat.le_refl _) hab hcd (Nat.le_refl _), by intros; omega⟩
  rw [forward, reverse]
  by_cases h : b < c <;> by_cases k : d ≤ a <;> simp [h, k] <;> omega

/-- 第11条第1款。缺时、倒置或两种顺序均可能时均保留未定。 -/
theorem art11_order_unresolved (t : Option Art11Timing) :
    approvalOrder t = .undetermined ↔
      t = none ∨ ∃ r, t = some r ∧
        (r.approvalLast < r.approvalFirst ∨ r.effectLast < r.effectFirst ∨
          (r.effectFirst ≤ r.approvalLast ∧ r.approvalFirst < r.effectLast)) := by
  cases t with
  | none => simp [approvalOrder]
  | some r =>
    simp [approvalOrder]
    by_cases h : r.approvalLast < r.effectFirst <;>
      by_cases k : r.effectLast ≤ r.approvalFirst <;> simp [h, k] <;> omega

/-- 第11条第1款。已排除任一步时，其他步骤缺证也不能肯定程序齐备。 -/
theorem art11_implementation_iff (f : Art11ForeignRuleFacts) (t : Option Art11Timing) :
    (art11ImplementationModel.expected f t = .established ↔
      (f.isForeignAffairsOrDiplomaticUse = .established ∧
       f.prescribedByForeignMinistry = .established ∧ f.approvedByStateCouncil = .established) ∧
       approvalOrder t = .established) ∧
    (art11ImplementationModel.expected f t = .negated ↔
      (f.isForeignAffairsOrDiplomaticUse = .negated ∨
       f.prescribedByForeignMinistry = .negated ∨ f.approvedByStateCouncil = .negated) ∨
       approvalOrder t = .negated) := by
  simp only [art11ImplementationModel, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    and_negated_iff, (art11_two_stage_approval_iff f).1, (art11_two_stage_approval_iff f).2,
    iff_self, and_self]

/-- 第12条第1款。每条记录只描述一件候选规定，清单查全与否仅影响排除结论。 -/
@[legal_model] def art12JointRecordModel :
    LegalModel (List Art12ExtraScopeFacts → FactStatus → FactStatus) :=
  art12p1NormModel.withExpected
    (fun records exhaustive =>
      (anyOf records art12ExtraScopeApprovalModel.expected).or
        (if exhaustive = .established then .negated else .undetermined))
    (conclusion := "须找到同一件针对该范围外需要且由法定办公厅会同有关主管部门作出的规定。")
    (scopeNote := "清单不全时未找到不能排除。仅核查程序依据，不推导个案许可或排除禁用条款。")

/-- 第12条第1款。存在量词约束同一件规定的全部要件。 -/
theorem art12_same_record_iff (rs : List Art12ExtraScopeFacts) (full : FactStatus) :
    (art12JointRecordModel.expected rs full = .established ↔
      ∃ r ∈ rs, r.outsideStatutoryScopeNeed = .established ∧
        (r.leadOfficeActs .npcscGeneralOffice = .established ∨
         r.leadOfficeActs .stateCouncilGeneralOffice = .established) ∧
        r.jointlyWithCompetentDepartment = .established) ∧
    (art12JointRecordModel.expected rs full = .negated ↔
      (∀ r ∈ rs, r.outsideStatutoryScopeNeed = .negated ∨
        (r.leadOfficeActs .npcscGeneralOffice = .negated ∧
         r.leadOfficeActs .stateCouncilGeneralOffice = .negated) ∨
        r.jointlyWithCompetentDepartment = .negated) ∧ full = .established) := by
  cases full <;>
    simp [art12JointRecordModel, LegalModel.withExpected, or_established_iff,
      FactStatus.or_eq_negated_iff, anyOf_established_iff, anyOf_negated_iff,
      fun r => (art12_extra_scope_iff r).1, fun r => (art12_extra_scope_iff r).2]

/-- 第12条第1款。按制定行为归集后，分两批检索同一需要的全部候选来源。
两批各自的查全状态取合取。合并只能保留已有的肯定，不能拼接两个行为的要件。 -/
theorem art12_merge_searches (xs ys : List Art12ExtraScopeFacts) (fx fy : FactStatus) :
    art12JointRecordModel.expected (xs ++ ys) (fx.and fy) =
      (art12JointRecordModel.expected xs fx).or (art12JointRecordModel.expected ys fy) := by
  have ext (a b : FactStatus) :
      a = b ↔ (a = .established ↔ b = .established) ∧ (a = .negated ↔ b = .negated) := by
    cases a <;> cases b <;> decide
  rw [ext, or_established_iff, FactStatus.or_eq_negated_iff]
  simp only [art12JointRecordModel, LegalModel.withExpected, or_established_iff,
    FactStatus.or_eq_negated_iff, anyOf_established_iff, anyOf_negated_iff,
    List.mem_append, FactStatus.and_eq_established_iff]
  simp [or_and_right, exists_or, or_imp, forall_and, and_assoc, and_left_comm, and_comm]
  by_cases hx : fx = .established <;> by_cases hy : fy = .established <;> simp [hx, hy]

/-- 第12条第1款。没有合格记录时，未查全或尚有未决候选都会阻断排除。 -/
theorem art12_search_pending_iff (rs : List Art12ExtraScopeFacts) (full : FactStatus) :
    art12JointRecordModel.expected rs full = .undetermined ↔
      (∀ r ∈ rs, art12ExtraScopeApprovalModel.expected r ≠ .established) ∧
      (full ≠ .established ∨ ∃ r ∈ rs, art12ExtraScopeApprovalModel.expected r = .undetermined) := by
  have yes := anyOf_established_iff rs art12ExtraScopeApprovalModel.expected
  have no := anyOf_negated_iff rs art12ExtraScopeApprovalModel.expected
  have pending (s : FactStatus) : s = .undetermined ↔ s ≠ .established ∧ s ≠ .negated := by
    cases s <;> decide
  rw [pending]
  simp only [ne_eq, art12JointRecordModel, LegalModel.withExpected, or_established_iff,
    FactStatus.or_eq_negated_iff, yes, no]
  cases full <;> simp
  intro h
  constructor
  · rintro ⟨r, hr, hn⟩
    exact ⟨r, hr, (pending _).mpr ⟨h r hr, hn⟩⟩
  · rintro ⟨r, hr, hu⟩
    exact ⟨r, hr, ((pending _).mp hu).2⟩

/-- 第11条第1款。其余事实相同，改变施行时点或证据精度。 -/
theorem art11_timing_examples :
    let check := art11ImplementationModel.expected ⟨.established, .established, .established⟩
    check (some ⟨5,5,6,6⟩) = .established ∧
    check (some ⟨5,5,5,5⟩) = .negated ∧
    check (some ⟨5,5,4,4⟩) = .negated ∧
    check (some ⟨4,6,4,6⟩) = .undetermined ∧
    check (some ⟨4,5,5,6⟩) = .undetermined ∧
    check (some ⟨5,6,4,5⟩) = .negated ∧
    check (some ⟨4,4,7,6⟩) = .undetermined ∧
    check (some ⟨6,4,7,7⟩) = .undetermined ∧
    check none = .undetermined ∧
    art11ImplementationModel.expected ⟨.established, .established, .negated⟩ none = .negated := by
  decide

/-- 第12条第1款。清单完整也不能把甲件的办公厅与乙件的会同证据拼在一起。 -/
theorem art12_record_examples :
    let record := fun (lead joint : FactStatus) =>
      Art12ExtraScopeFacts.mk .established
        (fun o => if o = .stateCouncilGeneralOffice then lead else .negated) joint
    let splitEvidence := [record .established .negated, record .negated .established]
    art12JointRecordModel.expected [record .established .undetermined,
      record .undetermined .established] .established = .undetermined ∧
    art12JointRecordModel.expected splitEvidence .established = .negated ∧
    art12JointRecordModel.expected splitEvidence .undetermined = .undetermined ∧
    art12JointRecordModel.expected [record .established .undetermined] .established = .undetermined ∧
    art12JointRecordModel.expected (record .established .established :: splitEvidence)
      .negated = .established ∧
    art12JointRecordModel.expected [⟨.established,
      (fun o => if o = .npcscGeneralOffice then .established else .negated), .established⟩]
      .undetermined = .established ∧
    art12JointRecordModel.expected [] .negated = .undetermined ∧
    art12JointRecordModel.expected [] .established = .negated := by
  decide

end CnLaw.Semantics.Constitutional.NationalEmblem.PermittedUseProhibitionsAndLiability
