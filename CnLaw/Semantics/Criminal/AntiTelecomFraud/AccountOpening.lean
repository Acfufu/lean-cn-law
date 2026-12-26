import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国反电信网络诈骗法》第15至17条 · 企业开户及登记协作
2022-09-02 通过，2022-12-01 施行。按已确定的法定主体分工。
开户量按同一外部计数口径；信息用途限于第16条第3款相关信息。
-/

namespace CnLaw.Semantics.AntiTelecomFraud.AccountOpening
open CnLaw CnLaw.Organization

/-- 规范中的审查项目。各表分别表示义务内容、可选权限或禁止范围。 -/
@[legal_model, legal_non_action] inductive Item where
  | diligenceSystem | beneficialOwner | riskManagement | fraudPrevention
  | excess | enhancedCheck | refusal
  | countNetwork | riskNetwork | customerLookup | openingData | riskData | otherPurpose
  | enterpriseControls | sharedRegister | onlineVerification
  | realName | supervision | priorityReview | timelySharing | diligenceSupport | ownerSupport
  deriving DecidableEq, Repr

@[legal_model] def diligence : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 15 "1"
    "银行业金融机构、非银行支付机构为客户开立银行账户、支付账户及提供支付结算服务，和与客户业务关系存续期间，应当建立客户尽职调查制度，依法识别受益所有人，采取相应风险管理措施，防范银行账户、支付账户等被用于电信网络诈骗活动。").literalModel
    "两类机构在开户、支付结算服务及业务关系存续期间负有持续防范义务。"
    "分别检验制度、识别、风险管理与防范工作，不以实际发生诈骗反推未履职。"
    [.diligenceSystem, .beneficialOwner, .riskManagement, .fraudPrevention]

@[legal_model] def diligenceMap : LegalModel.EnumerationMapping diligence :=
  diligence.mapAtoms
    [("银行业金融机构、非银行支付机构为客户开立银行账户、支付账户及提供支付结算服务，和与客户业务关系存续期间，应当建立客户尽职调查制度", .diligenceSystem), ("依法识别受益所有人", .beneficialOwner),
     ("采取相应风险管理措施", .riskManagement), ("防范银行账户、支付账户等被用于电信网络诈骗活动", .fraudPrevention)]

@[norm_projection] def diligenceProjection : LegalModel.EnumerationProjection diligence :=
  diligenceMap.statement .duty "银行业金融机构、非银行支付机构"
    (decode := diligenceMap.decodeHeadTail "，" "银行业金融机构、非银行支付机构为客户开立银行账户、支付账户及提供支付结算服务，和与客户业务关系存续期间，应当")
    (prerequisites := ["为客户开立银行账户、支付账户及提供支付结算服务", "与客户业务关系存续期间"])

/-- 分别给定办理业务与关系存续的证据，返回已触发且存在明确履职缺项的状态。 -/
@[legal_model] def diligenceGap :
    LegalModel (FactStatus → FactStatus → FactStatus → (Item → FactStatus) → FactStatus) :=
  diligence.withExpected (fun opening payment ongoing performed =>
    (FactStatus.any [opening, payment, ongoing]).and
      (FactStatus.all (diligence.expected.map performed)).not)
    "任一业务场景成立即可审查全部项目，已证缺项优先于其他项目待查。"
    "限两类法定机构。待查与已履行区分，不判定处罚。"

theorem art15_no_gap_iff (opening payment ongoing : FactStatus) (doneItem : Item → FactStatus) :
    diligenceGap.expected opening payment ongoing doneItem = .negated ↔
      (opening = .negated ∧ payment = .negated ∧ ongoing = .negated) ∨
      (doneItem .diligenceSystem = .established ∧ doneItem .beneficialOwner = .established ∧
       doneItem .riskManagement = .established ∧ doneItem .fraudPrevention = .established) := by
  change (FactStatus.any [opening, payment, ongoing]).and
    (FactStatus.all [doneItem .diligenceSystem, doneItem .beneficialOwner,
      doneItem .riskManagement, doneItem .fraudPrevention]).not = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.any, FactStatus.or_eq_negated_iff, FactStatus.all, FactStatus.and_eq_established_iff]

theorem art15_gap_iff (opening payment ongoing : FactStatus) (doneItem : Item → FactStatus) :
    diligenceGap.expected opening payment ongoing doneItem = .established ↔
      (opening = .established ∨ payment = .established ∨ ongoing = .established) ∧
      (doneItem .diligenceSystem = .negated ∨ doneItem .beneficialOwner = .negated ∨
       doneItem .riskManagement = .negated ∨ doneItem .fraudPrevention = .negated) := by
  change (FactStatus.any [opening, payment, ongoing]).and
    (FactStatus.all [doneItem .diligenceSystem, doneItem .beneficialOwner,
      doneItem .riskManagement, doneItem .fraudPrevention]).not = .established ↔ _
  simp [FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.any, FactStatus.or_eq_established_iff, FactStatus.all, FactStatus.and_eq_negated_iff]

example : diligenceGap.expected .negated .negated .established
    (fun i => if i = .beneficialOwner then .negated else .undetermined) = .established := by decide

example : diligenceGap.expected .established .negated .negated
    (fun i => if i = .beneficialOwner then .undetermined else .established) = .undetermined := by decide

@[legal_model] def quantity : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 16 "1"
    "开立银行账户、支付账户不得超出国家有关规定限制的数量。").literalModel
    "禁止超过适用上限，等于上限不触发。" "数量与口径来自国家有关规定。" [.excess]

@[legal_model] def quantityMap : LegalModel.EnumerationMapping quantity :=
  quantity.mapSingleExplicit "开立银行账户、支付账户不得超出国家有关规定限制的数量" [.excess]

@[norm_projection] def quantityProjection : LegalModel.EnumerationProjection quantity :=
  quantityMap.statement .prohibition "开立银行账户、支付账户的单位和个人"
    (decode := quantityMap.decodeExact "开立银行账户、支付账户超出国家有关规定限制的数量"
      "开立银行账户、支付账户不得超出国家有关规定限制的数量")

@[legal_model] def discretion : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 16 "2"
    "对经识别存在异常开户情形的，银行业金融机构、非银行支付机构有权加强核查或者拒绝开户。").literalModel
    "经识别有异常时，两类机构可以选择加强核查或拒绝。" "不导出必须拒绝的义务。" [.enhancedCheck, .refusal]

@[legal_model] def discretionMap : LegalModel.EnumerationMapping discretion :=
  discretion.mapAtoms [("对经识别存在异常开户情形的，银行业金融机构、非银行支付机构有权加强核查或者", .enhancedCheck), ("拒绝开户", .refusal)]

-- 并列改写不在原文词表内。只保留核查则能解码，但少了一项权限。
@[norm_projection] def discretionProjection : LegalModel.EnumerationProjection discretion :=
  discretionMap.statement .authority "银行业金融机构、非银行支付机构"
    (decode := discretionMap.decodeHeadTail "或者" "对经识别存在异常开户情形的，银行业金融机构、非银行支付机构有权" "或者")
    (prerequisites := ["经识别存在异常开户情形"])
    (wrongStatements := ["加强核查"])
    (variants := [(fun _ => "加强核查并拒绝开户", none)])

/-- none 表示权限事实待查，some [] 表示本款未赋予这两项选择。 -/
@[legal_model] structure Assessment where
  barredByCount : FactStatus
  options : Option (List Item)
  deriving DecidableEq, Repr

@[legal_model] def assess : LegalModel (Nat → Nat → Option Nat → FactStatus → Assessment) :=
  quantity.reading.source.literalModel
    "以申请全部办结后的数量检验超限，独立保留异常识别产生的选择权。"
    "加强核查不能消除数量禁止，未超限也不保证开户。"
    (fun current requested cap abnormal =>
      { barredByCount := match cap with
          | none => .undetermined
          | some n => FactStatus.ofBool (decide (n < current + requested))
        options := match abnormal with
          | .established => some discretion.expected
          | .negated => some []
          | .undetermined => none })
    (supporting := [⟨discretion.reading.source, .relatedProvision, "异常开户权限另有要件。"⟩])
    (externalFacts := ["现有数量、拟新增数量、同口径法定上限及是否经识别存在异常。"])

theorem art16_assessment (n k : Nat) (cap : Option Nat) (risk : FactStatus) :
    assess.expected n k cap risk =
      ⟨match cap with
        | none => .undetermined
        | some limit => if n + k ≤ limit then .negated else .established,
       match risk with
        | .established => some [.enhancedCheck, .refusal]
        | .negated => some []
        | .undetermined => none⟩ := by
  cases cap with
  | none => cases risk <;> rfl
  | some limit =>
    by_cases h : n + k ≤ limit <;> cases risk <;>
      simp [assess, LawSource.SourceText.literalModel, LegalModel.literal, discretion,
        FactStatus.ofBool, h, ← Nat.not_le]

theorem art16_bar_iff (current requested cap : Nat) (risk : FactStatus) :
    (assess.expected current requested (some cap) risk).barredByCount = .established ↔
      cap < current + requested := by
  rw [art16_assessment]
  simp [Nat.not_le]

theorem art16_first_excess (n k : Nat) (risk : FactStatus) :
    (assess.expected n k (some (n + k)) risk).barredByCount = .negated ∧
    (assess.expected n (k + 1) (some (n + k)) risk).barredByCount = .established := by
  constructor
  · rw [art16_assessment]
    simp
  · exact (art16_bar_iff ..).2 (by omega)

theorem art16_choices_iff (n k : Nat) (cap : Option Nat) (risk : FactStatus) :
    (assess.expected n k cap risk).options = some [.enhancedCheck, .refusal] ↔
      risk = .established := by
  rw [art16_assessment]
  cases risk <;> simp

example : assess.expected 2 1 (some 3) .undetermined = ⟨.negated, none⟩ := by decide
example : assess.expected 2 1 (some 3) .negated = ⟨.negated, some []⟩ := by decide
example : assess.expected 2 1 (some 3) .established =
    ⟨.negated, some [.enhancedCheck, .refusal]⟩ := by decide
example : assess.expected 2 2 (some 3) .negated = ⟨.established, some []⟩ := by decide
example : assess.expected 2 2 (some 3) .undetermined = ⟨.established, none⟩ := by decide
example : assess.expected 2 1 none .established =
    ⟨.undetermined, some [.enhancedCheck, .refusal]⟩ := by decide

@[legal_model] def clearing : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 16 "3"
    "中国人民银行、国务院银行业监督管理机构组织有关清算机构建立跨机构开户数量核验机制和风险信息共享机制，并为客户提供查询名下银行账户、支付账户的便捷渠道。").literalModel
    "组织清算机构建两类机制，同时提供客户名下查询渠道。"
    "查询对象限客户名下账户。" [.countNetwork, .riskNetwork, .customerLookup]

@[legal_model] def clearingMap : LegalModel.EnumerationMapping clearing :=
  clearing.mapAtoms [("中国人民银行、国务院银行业监督管理机构组织有关清算机构建立跨机构开户数量核验机制", .countNetwork),
    ("和风险信息共享机制", .riskNetwork), ("，并为客户提供查询名下银行账户、支付账户的便捷渠道", .customerLookup)]

@[norm_projection] def clearingProjection : LegalModel.EnumerationProjection clearing :=
  clearingMap.statement .duty "中国人民银行、国务院银行业监督管理机构"
    (decode := fun text => clearingMap.decodeChain
      ["中国人民银行、国务院银行业监督管理机构组织有关清算机构建立跨机构开户数量核验机制", "和风险信息共享机制"]
      ("中国人民银行、国务院银行业监督管理机构" ++ text))

@[legal_model] def reporting : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 16 "3"
    "银行业金融机构、非银行支付机构应当按照国家有关规定提供开户情况和有关风险信息。").literalModel
    "按国家有关规定提供两类信息。" "不推定具体报送对象、频率。" [.openingData, .riskData]

@[legal_model] def reportingMap : LegalModel.EnumerationMapping reporting :=
  reporting.mapAtoms [("银行业金融机构、非银行支付机构应当按照国家有关规定提供开户情况", .openingData), ("和有关风险信息", .riskData)]

@[norm_projection] def reportingProjection : LegalModel.EnumerationProjection reporting :=
  reportingMap.statement .duty "银行业金融机构、非银行支付机构"
    (decode := reportingMap.decodeParts "和" ["银行业金融机构、非银行支付机构应当", "和"])

@[legal_model] def restriction : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 16 "3"
    "相关信息不得用于反电信网络诈骗以外的其他用途。").literalModel
    "相关信息禁止他用。" "用途相符不等于取得全面使用授权。" [.otherPurpose]

@[legal_model] def restrictionMap : LegalModel.EnumerationMapping restriction :=
  restriction.mapSingleExplicit "相关信息不得用于反电信网络诈骗以外的其他用途" [.otherPurpose]

@[norm_projection] def restrictionProjection : LegalModel.EnumerationProjection restriction :=
  restrictionMap.statement .prohibition "相关信息的持有和使用者"
    (decode := restrictionMap.decodeExact "将相关信息用于反电信网络诈骗以外的其他用途"
      "相关信息不得用于反电信网络诈骗以外的其他用途")

/-- 在已发生利用的场景逐一审查各项目的，兼有反诈目的不豁免他用。 -/
@[legal_model] def misuse :
    LegalModel (FactStatus → FactStatus → List FactStatus → FactStatus) :=
  restriction.withExpected (fun related first rest =>
    related.and (FactStatus.any ((first :: rest).map FactStatus.not)))
    "任一用途已证在反电信网络诈骗之外即命中用途限制，前提是属于本款相关信息。"
    "首项与后续项分别表示各用途是否属于反电信网络诈骗，信息关联性另行认定。"

theorem art16_use_status (related first : FactStatus) (rest : List FactStatus) :
    misuse.expected related first rest =
      related.and (FactStatus.all (first :: rest)).not := by
  change related.and (FactStatus.any ((first :: rest).map FactStatus.not)) = _
  generalize first :: rest = xs
  congr 1
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [List.map_cons, FactStatus.any, FactStatus.all, ih]
    cases x <;> cases FactStatus.all xs <;> rfl

theorem art16_mixed_use (related : FactStatus) (rest : List FactStatus) :
    misuse.expected related .established (.negated :: rest) = related := by
  cases related <;> rfl

theorem art16_misuse_iff (first : FactStatus) (rest : List FactStatus) :
    misuse.expected .established first rest = .established ↔
      FactStatus.negated ∈ first :: rest := by
  change FactStatus.established.and
    (FactStatus.any ((first :: rest).map FactStatus.not)) = .established ↔ _
  simp only [FactStatus.established_and, FactStatus.any_eq_established_iff,
    exists_eq_right, List.mem_map, FactStatus.not_eq_established_iff]

example : misuse.expected .established .established [.undetermined] = .undetermined := by decide
example : misuse.expected .established .established [] = .negated := by decide

@[legal_model] def controls : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 17 "1"
    "银行业金融机构、非银行支付机构应当建立开立企业账户异常情形的风险防控机制。").literalModel
    "机构预先建立企业开户异常风险防控机制。" "不以已经识别某次异常为条件。" [.enterpriseControls]

@[legal_model] def controlsMap : LegalModel.EnumerationMapping controls :=
  controls.mapSingleExplicit "银行业金融机构、非银行支付机构应当建立开立企业账户异常情形的风险防控机制" [.enterpriseControls]

@[norm_projection] def controlsProjection : LegalModel.EnumerationProjection controls :=
  controlsMap.statement .duty "银行业金融机构、非银行支付机构"
    (decode := controlsMap.decodeWrapped "银行业金融机构、非银行支付机构应当" "")

@[legal_model] def network : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 17 "1"
    "金融、电信、市场监管、税务等有关部门建立开立企业账户相关信息共享查询系统，提供联网核查服务。").literalModel
    "有关部门建系统并提供联网核查服务。" "保留等字开放范围。" [.sharedRegister, .onlineVerification]

@[legal_model] def networkMap : LegalModel.EnumerationMapping network :=
  network.mapAtoms [("金融、电信、市场监管、税务等有关部门建立开立企业账户相关信息共享查询系统", .sharedRegister), ("提供联网核查服务", .onlineVerification)]

@[norm_projection] def networkProjection : LegalModel.EnumerationProjection network :=
  networkMap.statement .duty "金融、电信、市场监管、税务等有关部门"
    (decode := networkMap.decodeHeadTail "，" "金融、电信、市场监管、税务等有关部门")

@[legal_model] def registry : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_08_004", "2022-09-02"⟩ 17 "2"
    "市场主体登记机关应当依法对企业实名登记履行身份信息核验职责；依照规定对登记事项进行监督检查，对可能存在虚假登记、涉诈异常的企业重点监督检查，依法撤销登记的，依照前款的规定及时共享信息；为银行业金融机构、非银行支付机构进行客户尽职调查和依法识别受益所有人提供便利。").literalModel
    "常规核验监督、两类协助与附条件重点检查、撤销后及时共享分别审查。"
    "重点检查与依法撤销相互独立，不推定撤销条件或及时的天数。"
    [.realName, .supervision, .priorityReview, .timelySharing, .diligenceSupport, .ownerSupport]

@[legal_model] def registryMap : LegalModel.EnumerationMapping registry :=
  registry.mapAtoms
    [("市场主体登记机关应当依法对企业实名登记履行身份信息核验职责；", .realName),
     ("依照规定对登记事项进行监督检查，", .supervision),
     ("对可能存在虚假登记、涉诈异常的企业重点监督检查，", .priorityReview),
     ("依法撤销登记的，依照前款的规定及时共享信息；", .timelySharing),
     ("为银行业金融机构、非银行支付机构进行客户尽职调查", .diligenceSupport),
     ("和依法识别受益所有人提供便利", .ownerSupport)]

@[norm_projection] def registryProjection : LegalModel.EnumerationProjection registry :=
  registryMap.statement .duty "市场主体登记机关"
    (decode := fun text => registryMap.decodeChain
      ["市场主体登记机关应当依法对企业实名登记履行身份信息核验职责；", "依照规定对登记事项进行监督检查，",
       "对可能存在虚假登记、涉诈异常的企业重点监督检查，", "依法撤销登记的，依照前款的规定及时共享信息；",
       "为银行业金融机构、非银行支付机构进行客户尽职调查"]
      ("市场主体登记机关应当" ++ text))

/-- 按本次履职身份查询。实际部门可以兼具不同身份。 -/
@[legal_model, legal_non_action] inductive Role where
  | clearingOrganizer | financialProvider | networkDepartment | registrar
  deriving DecidableEq, Repr

@[legal_model] def clearingRole : LegalModel (List Role) :=
  clearing.withExpected [.clearingOrganizer]

@[legal_model] def clearingRoleMap : LegalModel.EnumerationMapping clearingRole :=
  clearingRole.mapSingleExplicit "中国人民银行、国务院银行业监督管理机构" [.clearingOrganizer]

@[norm_projection] def clearingRoleProjection : LegalModel.EnumerationProjection clearingRole :=
  clearingRoleMap.subject .duty "组织有关清算机构建立跨机构开户数量核验机制和风险信息共享机制，并为客户提供查询名下银行账户、支付账户的便捷渠道"

@[legal_model] def controlsRole : LegalModel (List Role) :=
  controls.withExpected [.financialProvider]

@[legal_model] def controlsRoleMap : LegalModel.EnumerationMapping controlsRole :=
  controlsRole.mapSingleExplicit "银行业金融机构、非银行支付机构" [.financialProvider]

@[norm_projection] def controlsRoleProjection : LegalModel.EnumerationProjection controlsRole :=
  controlsRoleMap.subject .duty "建立开立企业账户异常情形的风险防控机制"

@[legal_model] def networkRole : LegalModel (List Role) :=
  network.withExpected [.networkDepartment]

@[legal_model] def networkRoleMap : LegalModel.EnumerationMapping networkRole :=
  networkRole.mapSingleExplicit "金融、电信、市场监管、税务等有关部门" [.networkDepartment]

@[norm_projection] def networkRoleProjection : LegalModel.EnumerationProjection networkRole :=
  networkRoleMap.subject .duty "建立开立企业账户相关信息共享查询系统，提供联网核查服务"

@[legal_model] def registryRole : LegalModel (List Role) :=
  registry.withExpected [.registrar]

@[legal_model] def registryRoleMap : LegalModel.EnumerationMapping registryRole :=
  registryRole.mapSingleExplicit "市场主体登记机关" [.registrar]

@[norm_projection] def registryRoleProjection : LegalModel.EnumerationProjection registryRole :=
  registryRoleMap.subject .duty "依法对企业实名登记履行身份信息核验职责；依照规定对登记事项进行监督检查，对可能存在虚假登记、涉诈异常的企业重点监督检查，依法撤销登记的，依照前款的规定及时共享信息；为银行业金融机构、非银行支付机构进行客户尽职调查和依法识别受益所有人提供便利"

/-- 仅查第16条第3款与第17条的组织、报送及登记职责。 -/
@[legal_model] def institutionalDuty :
    LegalModel (Role → Item → FactStatus → FactStatus → FactStatus → FactStatus) :=
  registry.reading.source.literalModel
    "分主体查询职责。重点检查按可能虚假登记或涉诈异常分别触发，撤销后的及时共享另查。"
    "三项输入依次为可能虚假登记、涉诈异常、依法撤销登记。适用机构和企业场景已确定。"
    (fun role item possibleFalse fraudRisk revoked =>
      let items := match role with
        | .clearingOrganizer => clearing.expected
        | .financialProvider => reporting.expected ++ controls.expected
        | .networkDepartment => network.expected
        | .registrar => registry.expected
      if item ∈ items then
        match item with
        | .priorityReview => possibleFalse.or fraudRisk
        | .timelySharing => revoked
        | _ => .established
      else .negated)
    (supporting := [
      ⟨clearing.reading.source, .relatedProvision, "组织清算机构建机制和提供查询渠道。"⟩,
      ⟨reporting.reading.source, .relatedProvision, "两类机构的信息提供义务。"⟩,
      ⟨controls.reading.source, .relatedProvision, "企业开户风险防控。"⟩,
      ⟨network.reading.source, .relatedProvision, "及时共享所依托的查询系统。"⟩])

/-- 逐项列出各职责的主体和条件，其他事项不属于本查询的职责。 -/
theorem art17_duty_status (r : Role) (i : Item) (p f v : FactStatus) :
    institutionalDuty.expected r i p f v =
      match r, i with
      | .clearingOrganizer, .countNetwork | .clearingOrganizer, .riskNetwork
      | .clearingOrganizer, .customerLookup => .established
      | .financialProvider, .openingData | .financialProvider, .riskData
      | .financialProvider, .enterpriseControls => .established
      | .networkDepartment, .sharedRegister | .networkDepartment, .onlineVerification => .established
      | .registrar, .realName | .registrar, .supervision
      | .registrar, .diligenceSupport | .registrar, .ownerSupport => .established
      | .registrar, .priorityReview => p.or f
      | .registrar, .timelySharing => v
      | _, _ => .negated := by
  cases r <;> cases i <;> rfl

theorem art17_priority_iff (r : Role) (p f v : FactStatus) :
    institutionalDuty.expected r .priorityReview p f v = .established ↔
      r = .registrar ∧ (p = .established ∨ f = .established) := by
  rw [art17_duty_status]
  cases r <;> simp [FactStatus.or_eq_established_iff]

theorem art17_sharing_iff (r : Role) (p f v : FactStatus) :
    institutionalDuty.expected r .timelySharing p f v = .established ↔
      r = .registrar ∧ v = .established := by
  rw [art17_duty_status]
  cases r <;> simp

theorem art16_lookup_iff (r : Role) (p f v : FactStatus) :
    institutionalDuty.expected r .customerLookup p f v = .established ↔
      r = .clearingOrganizer := by
  rw [art17_duty_status]
  cases r <;> simp

/-- 企业登记风险不补足第16条第2款异常识别，机构防控机制在识别之前即应建立。 -/
theorem art17_controls_before_identification (n k : Nat) (cap : Option Nat) (v : FactStatus) :
    institutionalDuty.expected .financialProvider .enterpriseControls .established .negated v =
      .established ∧
    institutionalDuty.expected .registrar .priorityReview .established .negated v = .established ∧
    (assess.expected n k cap .undetermined).options = none := by
  exact ⟨rfl, rfl, rfl⟩

example :
    institutionalDuty.expected .registrar .priorityReview .undetermined .negated .established =
      .undetermined ∧
    institutionalDuty.expected .registrar .timelySharing .undetermined .negated .established =
      .established := by decide

example :
    institutionalDuty.expected .registrar .priorityReview .negated .established .undetermined =
      .established ∧
    institutionalDuty.expected .registrar .timelySharing .negated .established .undetermined =
      .undetermined := by decide

example :
    institutionalDuty.expected .financialProvider .riskData .negated .negated .negated =
      .established ∧
    institutionalDuty.expected .financialProvider .onlineVerification .negated .negated .negated =
      .negated ∧
    institutionalDuty.expected .networkDepartment .onlineVerification .negated .negated .negated =
      .established ∧
    misuse.expected .established .negated [] = .established := by decide

end CnLaw.Semantics.AntiTelecomFraud.AccountOpening
