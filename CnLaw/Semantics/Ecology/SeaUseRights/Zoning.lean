import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 中华人民共和国海域使用管理法第12至14条 · 海洋功能区划
2001-10-27 通过，2002-01-01 施行。全国人大常委会公报 2001 年第 7 号
https://wb.flk.npc.gov.cn/flfg/PDF/1460f204a43b464398da60eb2d5fa838.pdf

以一份区划为单位。分别核报送手续、实批、修改与各部分公布义务。
不以报送推定实批，不以任何单一程序测试裁定区划效力。
-/

namespace CnLaw.Semantics.SeaUseRights.Zoning
open CnLaw CnLaw.Organization

/-- 区划层次。沿海市、县共用一条路径，省级包括自治区和直辖市。 -/
@[legal_model, legal_non_action] inductive Tier where
  | national | coastalProvince | coastalCityOrCounty
  deriving DecidableEq

/-- 同一份区划的送审记录。priorConsent 专指相应本级政府在报批前审核同意。 -/
@[legal_model] structure Dossier where
  priorConsent : FactStatus
  toCouncil : FactStatus
  toHomeProvince : FactStatus
  filedWithCouncilMarineDepartment : FactStatus
  deriving DecidableEq

/-- 因所列各类事由而有改变区划的需要。基础设施包括符合该项的其他大型项目。 -/
@[legal_model] structure Need where
  publicInterest : FactStatus
  defence : FactStatus
  majorInfrastructure : FactStatus
  deriving DecidableEq

@[legal_model] def national : LegalModel (Dossier → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 12) "2"
    "全国海洋功能区划，报国务院批准。").literalModel
    "全国区划报国务院批准。"
    "本款未列地方审核或备案。"
    (fun d => d.toCouncil)

@[legal_model] def provincial : LegalModel (Dossier → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 12) "3"
    "沿海省、自治区、直辖市海洋功能区划，经该省、自治区、直辖市人民政府审核同意后，报国务院批准。").literalModel
    "沿海省级先经本省级政府审核同意再报国务院。"
    "报送时点和审核同意由外部核实。"
    (fun d => d.priorConsent.and d.toCouncil)

@[legal_model] def localPlan : LegalModel (Dossier → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 12) "4"
    "沿海市、县海洋功能区划，经该市、县人民政府审核同意后，报所在的省、自治区、直辖市人民政府批准，报国务院海洋行政主管部门备案。").literalModel
    "沿海市县本级政府审核同意后报所在省级政府，另报国务院海洋行政主管部门备案。"
    "不增设备案先于批准的要求。"
    (fun d => (d.priorConsent.and d.toHomeProvince).and
      d.filedWithCouncilMarineDepartment)

/-! 第12条第2至4款分别给出区划层次。层次词项与下文核对整项手续的 Issue 分开登记。 -/

@[legal_model] def nationalTier : LegalModel (List Tier) :=
  ⟨national.reading, [.national]⟩

@[legal_model] def nationalTierMap : LegalModel.EnumerationMapping nationalTier :=
  nationalTier.mapSingle "全国海洋功能区划"

@[legal_model] def provincialTier : LegalModel (List Tier) :=
  ⟨provincial.reading, [.coastalProvince]⟩

@[legal_model] def provincialTierMap : LegalModel.EnumerationMapping provincialTier :=
  provincialTier.mapSingle "沿海省、自治区、直辖市海洋功能区划"

@[legal_model] def localPlanTier : LegalModel (List Tier) :=
  ⟨localPlan.reading, [.coastalCityOrCounty]⟩

@[legal_model] def localPlanTierMap : LegalModel.EnumerationMapping localPlanTier :=
  localPlanTier.mapSingle "沿海市、县海洋功能区划"

@[legal_model] def submission : LegalModel (Tier → Dossier → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 12) "1"
    "海洋功能区划实行分级审批。").literalModel
    "按区划层次选择法定手续。"
    "仅核报送环节，缺证不作为未办。"
    (fun t => match t with
      | .national => national.expected
      | .coastalProvince => provincial.expected
      | .coastalCityOrCounty => localPlan.expected)
    (supporting := [⟨national.reading.source, .relatedProvision, "全国。"⟩,
      ⟨provincial.reading.source, .relatedProvision, "沿海省级。"⟩,
      ⟨localPlan.reading.source, .relatedProvision, "沿海市县。"⟩])

@[legal_model] def proposal : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 13) "1"
    "海洋功能区划的修改，由原编制机关会同同级有关部门提出修改方案，报原批准机关批准；").literalModel
    "核原编制机关提出方案、同级有关部门共同提出和报原批准机关三项。"
    "针对修改方案。原机关身份逐案核定，不从层级反推。"
    (fun original joint referred => (original.and joint).and referred)

@[legal_model] def unapprovedChange : LegalModel (FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 13) "1"
    "未经批准，不得改变海洋功能区划确定的海域功能。").literalModel
    "区划确定的海域功能已改变且未经批准，命中禁止规定。"
    "批准指该次改变的批准。抽取主体不限定禁令范围。"
    (fun changed approved => changed.and approved.not)

@[legal_model] def byDocument : LegalModel (Need → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 13) "2"
    "经国务院批准，因公共利益、国防安全或者进行大型能源、交通等基础设施建设，需要改变海洋功能区划的，根据国务院的批准文件修改海洋功能区划。").literalModel
    "任一法定需要成立且经国务院批准，触发依其批准文件修改的要求。"
    "不推定已照文件修改，也不判定免除第一款。"
    (fun n approved => approved.and
      ((n.publicInterest.or n.defence).or n.majorInfrastructure))

@[legal_model] def publication : LegalModel (FactStatus → FactStatus → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_013", "2001-10-27"⟩ (.ordinary 14) "1"
    "海洋功能区划经批准后，应当向社会公布；但是，涉及国家秘密的部分除外。").literalModel
    "区划经批准后逐部分核公布义务，涉国家秘密部分除外。"
    "第二个输入为本部分涉密性。例外不直接推出禁止公开。"
    (fun approved secret => approved.and secret.not)

/-! ## 法定手续与实批分开核对 -/

theorem submission_iff (t : Tier) (d : Dossier) :
    submission.expected t d = .established ↔
      match t with
      | .national => d.toCouncil = .established
      | .coastalProvince => d.priorConsent = .established ∧ d.toCouncil = .established
      | .coastalCityOrCounty =>
        (d.priorConsent = .established ∧ d.toHomeProvince = .established) ∧
          d.filedWithCouncilMarineDepartment = .established := by
  cases t <;> simp [submission, national, provincial, localPlan, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_established_iff]

theorem submission_negated_iff (t : Tier) (d : Dossier) :
    submission.expected t d = .negated ↔
      match t with
      | .national => d.toCouncil = .negated
      | .coastalProvince => d.priorConsent = .negated ∨ d.toCouncil = .negated
      | .coastalCityOrCounty =>
        (d.priorConsent = .negated ∨ d.toHomeProvince = .negated) ∨
          d.filedWithCouncilMarineDepartment = .negated := by
  cases t <;> simp [submission, national, provincial, localPlan, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_negated_iff]

theorem wrong_recipient (f : FactStatus) :
    submission.expected .coastalProvince ⟨.established, .established, .negated, f⟩ = .established ∧
    submission.expected .coastalCityOrCounty ⟨.established, .established, .negated, f⟩ = .negated := by
  cases f <;> decide

theorem filing_status (c f : FactStatus) :
    submission.expected .coastalCityOrCounty ⟨.established, c, .established, f⟩ = f := by
  cases f <;> rfl

theorem review_first (r : FactStatus) :
    submission.expected .national ⟨r, .established, .negated, .negated⟩ = .established ∧
    submission.expected .coastalProvince ⟨r, .established, .negated, .negated⟩ = r := by
  cases r <;> decide

theorem proposal_iff (o j r : FactStatus) :
    proposal.expected o j r = .established ↔
      (o = .established ∧ j = .established) ∧ r = .established := by
  simp only [proposal, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_established_iff]

theorem proposal_negated_iff (o j r : FactStatus) :
    proposal.expected o j r = .negated ↔
      (o = .negated ∨ j = .negated) ∨ r = .negated := by
  simp only [proposal, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_negated_iff]

theorem prohibition_iff (change approval : FactStatus) :
    unapprovedChange.expected change approval = .established ↔
      change = .established ∧ approval = .negated := by
  simp only [unapprovedChange, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem prohibition_negated_iff (change approval : FactStatus) :
    unapprovedChange.expected change approval = .negated ↔
      change = .negated ∨ approval = .established := by
  simp only [unapprovedChange, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem document_iff (n : Need) (a : FactStatus) :
    byDocument.expected n a = .established ↔ a = .established ∧
      ((n.publicInterest = .established ∨ n.defence = .established) ∨
        n.majorInfrastructure = .established) := by
  simp only [byDocument, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem document_negated_iff (n : Need) (a : FactStatus) :
    byDocument.expected n a = .negated ↔ a = .negated ∨
      ((n.publicInterest = .negated ∧ n.defence = .negated) ∧
        n.majorInfrastructure = .negated) := by
  simp only [byDocument, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 对已作出的修改检查与国务院批准文件不符的情形。第三个输入为是否符合该文件。 -/
@[legal_model] def departure : LegalModel (Need → FactStatus → FactStatus → FactStatus) :=
  ⟨{ byDocument.reading with
       conclusion := "第二款适用且已作修改不符合批准文件，才确认这一偏差。"
       scopeNote := "限已修改的区划。文件内容及一致性另核，不判断修改效力。" },
    fun n a conforms => (byDocument.expected n a).and conforms.not⟩

theorem departure_iff (n : Need) (a conforms : FactStatus) :
    departure.expected n a conforms = .established ↔
      (a = .established ∧ ((n.publicInterest = .established ∨ n.defence = .established) ∨
        n.majorInfrastructure = .established)) ∧ conforms = .negated := by
  simp only [departure, FactStatus.and_eq_established_iff, document_iff,
    FactStatus.not_eq_established_iff]

theorem departure_negated_iff (n : Need) (a conforms : FactStatus) :
    departure.expected n a conforms = .negated ↔
      (a = .negated ∨ ((n.publicInterest = .negated ∧ n.defence = .negated) ∧
        n.majorInfrastructure = .negated)) ∨ conforms = .established := by
  simp only [departure, FactStatus.and_eq_negated_iff, document_negated_iff,
    FactStatus.not_eq_negated_iff]

theorem defence_document (p i c : FactStatus) :
    departure.expected ⟨p, .established, i⟩ .established c = c.not := by
  cases p <;> cases i <;> cases c <;> rfl

/-- 方案已报仍可能违法。国务院文件路径与原程序分别输出。 -/
theorem referral_is_not_approval (a : FactStatus) :
    proposal.expected .established .established .established = .established ∧
    unapprovedChange.expected .established a = a.not ∧
    byDocument.expected ⟨.negated, .undetermined, .established⟩ a = a := by
  cases a <;> decide

theorem no_special_need (a : FactStatus) :
    byDocument.expected ⟨.negated, .negated, .negated⟩ a = .negated ∧
    byDocument.expected ⟨.negated, .undetermined, .negated⟩ .established = .undetermined := by
  cases a <;> decide

/-- 按部分编号汇总已能确定须公布而尚未公布的部分。未定部分仍可单独查询。 -/
@[legal_model] def outstanding :
    LegalModel (FactStatus → (Nat → FactStatus) → (Nat → FactStatus) → List Nat → List Nat) :=
  ⟨publication.reading, fun approved secret published parts =>
    parts.filter fun i => decide (publication.expected approved (secret i) = .established ∧
      published i = .negated)⟩

theorem publication_status (a secret : FactStatus) :
    (publication.expected a secret = .established ↔
      a = .established ∧ secret = .negated) ∧
    (publication.expected a secret = .negated ↔
      a = .negated ∨ secret = .established) := by
  cases a <;> cases secret <;> decide

theorem outstanding_iff (a : FactStatus) (s p : Nat → FactStatus) (xs : List Nat) (i : Nat) :
    i ∈ outstanding.expected a s p xs ↔ i ∈ xs ∧
      (a = .established ∧ s i = .negated) ∧ p i = .negated := by
  simp [outstanding, (publication_status a (s i)).1]

theorem mixed_plan (a : FactStatus) :
    publication.expected a .established = .negated ∧
    publication.expected a .negated = a ∧
    publication.expected .established .undetermined = .undetermined := by
  cases a <;> decide

/-- 即使市县手续齐备，仍须另查实批。对确定不涉密的部分，三种输出均有见证。 -/
theorem filed_county (d : Dossier) (result : FactStatus) :
    ∃ a : FactStatus,
      submission.expected .coastalCityOrCounty
        { d with
          priorConsent := .established
          toHomeProvince := .established
          filedWithCouncilMarineDepartment := .established } = .established ∧
      publication.expected a .negated = result := by
  exact ⟨result, rfl, (mixed_plan result).2.1⟩

/-- 原区划已批，功能改变的批准情况另待核实。即使备案完成，也不能把待核当作已经批准或未经批准。 -/
example :
    submission.expected .coastalCityOrCounty
      ⟨.established, .negated, .established, .established⟩ = .established ∧
    unapprovedChange.expected .established .undetermined = .undetermined ∧
    publication.expected .established .negated = .established := by decide

example :
    outstanding.expected .established
      (fun i => if i = 1 then .established else if i = 2 then .undetermined else .negated)
      (fun i => if i = 4 then .established else .negated) [1,2,3,4] = [3] := by decide

/-! ## 原文核验。逐一绑定所核事项，抽取主体仅作记录比对。 -/

@[legal_model, legal_non_action] inductive Issue where
  | tierSystem | nationalRoute | provincialRoute | localRoute
  | proposalProcess | changeBan | documentBasis | publicationDuty
  deriving DecidableEq

@[legal_model] def submissionScope : LegalModel (List Issue) :=
  ⟨submission.reading, [.tierSystem]⟩

@[legal_model] def submissionMap : LegalModel.EnumerationMapping submissionScope :=
  submissionScope.mapSingleExplicit "海洋功能区划实行分级审批" [.tierSystem]

@[norm_projection] def submissionProjection : LegalModel.EnumerationProjection submissionScope :=
  submissionMap.statement .procedure "海洋功能区划审批机关"

@[legal_model] def nationalScope : LegalModel (List Issue) :=
  ⟨national.reading, [.nationalRoute]⟩

@[legal_model] def nationalMap : LegalModel.EnumerationMapping nationalScope :=
  nationalScope.mapSingleExplicit "全国海洋功能区划，报国务院批准" [.nationalRoute]

@[norm_projection] def nationalProjection : LegalModel.EnumerationProjection nationalScope :=
  nationalMap.statement .procedure "国务院"
    (decode := nationalMap.decodeExact
      "批准全国海洋功能区划"
      "全国海洋功能区划，报国务院批准")
    (territorialScope := some "全国")

@[legal_model] def provincialScope : LegalModel (List Issue) :=
  ⟨provincial.reading, [.provincialRoute]⟩

@[legal_model] def provincialMap : LegalModel.EnumerationMapping provincialScope :=
  provincialScope.mapSingleExplicit "沿海省、自治区、直辖市海洋功能区划，经该省、自治区、直辖市人民政府审核同意后，报国务院批准" [.provincialRoute]

@[norm_projection] def provincialProjection : LegalModel.EnumerationProjection provincialScope :=
  provincialMap.statement .procedure "沿海省、自治区、直辖市人民政府"
    (decode := provincialMap.decodeExact
      "审核同意沿海省、自治区、直辖市海洋功能区划后报国务院批准"
      "沿海省、自治区、直辖市海洋功能区划，经该省、自治区、直辖市人民政府审核同意后，报国务院批准")
    (territorialScope := some "沿海省、自治区、直辖市")

@[legal_model] def localPlanScope : LegalModel (List Issue) :=
  ⟨localPlan.reading, [.localRoute]⟩

@[legal_model] def localPlanMap : LegalModel.EnumerationMapping localPlanScope :=
  localPlanScope.mapSingleExplicit "沿海市、县海洋功能区划，经该市、县人民政府审核同意后，报所在的省、自治区、直辖市人民政府批准，报国务院海洋行政主管部门备案" [.localRoute]

@[norm_projection] def localPlanProjection : LegalModel.EnumerationProjection localPlanScope :=
  localPlanMap.statement .procedure "沿海市、县人民政府"
    (decode := localPlanMap.decodeExact
      "审核同意沿海市、县海洋功能区划后报所在的省、自治区、直辖市人民政府批准，并报国务院海洋行政主管部门备案"
      "沿海市、县海洋功能区划，经该市、县人民政府审核同意后，报所在的省、自治区、直辖市人民政府批准，报国务院海洋行政主管部门备案")
    (territorialScope := some "沿海市、县")

@[legal_model] def proposalScope : LegalModel (List Issue) :=
  ⟨proposal.reading, [.proposalProcess]⟩

@[legal_model] def proposalMap : LegalModel.EnumerationMapping proposalScope :=
  proposalScope.mapSingleExplicit "海洋功能区划的修改，由原编制机关会同同级有关部门提出修改方案，报原批准机关批准" [.proposalProcess]

@[norm_projection] def proposalProjection : LegalModel.EnumerationProjection proposalScope :=
  proposalMap.statement .procedure "原编制机关会同同级有关部门"
    (decode := proposalMap.decodeExact
      "提出修改方案，报原批准机关批准"
      "海洋功能区划的修改，由原编制机关会同同级有关部门提出修改方案，报原批准机关批准")
    (prerequisites := ["海洋功能区划需要修改"])

@[legal_model] def unapprovedChangeScope : LegalModel (List Issue) :=
  ⟨unapprovedChange.reading, [.changeBan]⟩

@[legal_model] def unapprovedChangeMap : LegalModel.EnumerationMapping unapprovedChangeScope :=
  unapprovedChangeScope.mapSingleExplicit "未经批准，不得改变海洋功能区划确定的海域功能" [.changeBan]

@[norm_projection] def unapprovedChangeProjection : LegalModel.EnumerationProjection unapprovedChangeScope :=
  unapprovedChangeMap.statement .prohibition "任何单位"
    (decode := unapprovedChangeMap.decodeExact
      "改变海洋功能区划确定的海域功能"
      "未经批准，不得改变海洋功能区划确定的海域功能")
    (prerequisites := ["未经批准"])

@[legal_model] def byDocumentScope : LegalModel (List Issue) :=
  ⟨byDocument.reading, [.documentBasis]⟩

@[legal_model] def byDocumentMap : LegalModel.EnumerationMapping byDocumentScope :=
  byDocumentScope.mapSingleExplicit "经国务院批准，因公共利益、国防安全或者进行大型能源、交通等基础设施建设，需要改变海洋功能区划的，根据国务院的批准文件修改海洋功能区划" [.documentBasis]

@[norm_projection] def byDocumentProjection : LegalModel.EnumerationProjection byDocumentScope :=
  byDocumentMap.statement .procedure "国务院"
    (decode := byDocumentMap.decodeExact
      "批准改变海洋功能区划，根据国务院的批准文件修改海洋功能区划"
      "经国务院批准，因公共利益、国防安全或者进行大型能源、交通等基础设施建设，需要改变海洋功能区划的，根据国务院的批准文件修改海洋功能区划")
    (prerequisites := ["因公共利益、国防安全或者进行大型能源、交通等基础设施建设，需要改变海洋功能区划"])

@[legal_model] def publicationScope : LegalModel (List Issue) :=
  ⟨publication.reading, [.publicationDuty]⟩

@[legal_model] def publicationMap : LegalModel.EnumerationMapping publicationScope :=
  publicationScope.mapSingleExplicit "海洋功能区划经批准后，应当向社会公布；但是，涉及国家秘密的部分除外" [.publicationDuty]

@[norm_projection] def publicationProjection : LegalModel.EnumerationProjection publicationScope :=
  publicationMap.statement .duty "海洋功能区划编制机关"
    (decode := publicationMap.decodeExact
      "向社会公布海洋功能区划"
      "海洋功能区划经批准后，应当向社会公布；但是，涉及国家秘密的部分除外")
    (prerequisites := ["海洋功能区划经批准"])
    (exceptions := ["涉及国家秘密的部分除外"])

end CnLaw.Semantics.SeaUseRights.Zoning
