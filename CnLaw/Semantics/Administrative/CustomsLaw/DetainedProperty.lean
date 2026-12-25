import CnLaw.Semantics.Administrative.CustomsLaw.SupervisionAndLiability
import CnLaw.Kernel.LegalModel.Builders

namespace CnLaw.Semantics.Administrative.CustomsLaw.DetainedProperty

open CnLaw CnLaw.Organization CnLaw.Semantics.Administrative.CustomsLaw.SupervisionAndLiability

/-! ## 第92、93条　同案同一时点的先行变卖、价款追踪和处罚执行

《中华人民共和国海关法》2021-04-29 第六次修正本，条文见
https://www.caea.gov.cn/n6760401/n6760402/c6827751/content.html 。
以下以违法调查中海关依法扣留的货物、物品或运输工具为域。两读在该域一致。
税收保全仍见 art92_vs_tax_sale_divergence。执行阶段另核资产，不能从曾被扣留推出仍可变价。
-/

open FactStatus

@[legal_auxiliary "以独立的肯定、否定条件和两者均不满足刻画任意三值结果"]
private def statusCases (v : FactStatus) (yes no : Prop) : Prop :=
  (v = established ↔ yes) ∧ (v = negated ↔ no) ∧ (v = undetermined ↔ ¬ yes ∧ ¬ no)

@[legal_auxiliary "三值穷尽引理，不含法律判断"]
private theorem statusCasesOf {v : FactStatus} {p q : Prop}
    (a : v = established ↔ p) (b : v = negated ↔ q) : statusCases v p q := by
  refine ⟨a, b, ?_⟩
  rw [← a, ← b]
  cases v <;> simp

/-- 同一标的。非货物物品指运输工具，类型不明保留待核。授权须及于本次批准人和事项。 -/
@[legal_model] structure AdvanceSaleFacts where
  goodsOrArticle : FactStatus
  dangerous : FactStatus
  unsuitableForStorage : FactStatus
  ownerRequest : FactStatus
  directDirectorApproval : FactStatus
  subordinateDirectorApproval : FactStatus
  delegatedByDirectDirector : FactStatus
  courtJudgment : FactStatus
  customsPenalty : FactStatus

/-- 依次问本次先售是否受禁令阻断、是否满足决定前但书。二者均否不产生一般处分权。 -/
@[legal_model] def advanceSaleStage : LegalModel (AdvanceSaleFacts → FactStatus × FactStatus) :=
  ⟨{ art92ScopeReadings.reading with
     conclusion := "危险或不宜久存事由限货物、物品。三类均可由所有人申请。两途均须法定关长批准。"
     scopeNote := "仅核同一违法调查扣留物的先行变卖，未核实际变卖方式是否合法。"
     externalFacts := ["标的类别、危险性、鲜活易腐易失效等不宜长期保存事实、所有人申请、批准与授权、判决与处罚决定。"] },
   fun f =>
     let decided := f.courtJudgment.or f.customsPenalty
     let r := detainedPropertyDisposalRule.expected
       ⟨.systematicPunitiveDetentionsOnly, negated, decided,
        f.goodsOrArticle.and (f.dangerous.or f.unsuitableForStorage), f.ownerRequest,
        f.directDirectorApproval.or (f.subordinateDirectorApproval.and f.delegatedByDirectDirector),
        undetermined⟩
     (r.1, decided.not.and r.2.1)⟩

theorem art92_saleStage_iff (f : AdvanceSaleFacts) :
    let qualified :=
      ((f.goodsOrArticle = established ∧
        (f.dangerous = established ∨ f.unsuitableForStorage = established)) ∨
        f.ownerRequest = established) ∧
      (f.directDirectorApproval = established ∨
        (f.subordinateDirectorApproval = established ∧ f.delegatedByDirectDirector = established))
    let excluded :=
      ((f.goodsOrArticle = negated ∨
        (f.dangerous = negated ∧ f.unsuitableForStorage = negated)) ∧ f.ownerRequest = negated) ∨
      (f.directDirectorApproval = negated ∧
        (f.subordinateDirectorApproval = negated ∨ f.delegatedByDirectDirector = negated))
    let prior := f.courtJudgment = negated ∧ f.customsPenalty = negated
    let decided := f.courtJudgment = established ∨ f.customsPenalty = established
    statusCases (advanceSaleStage.expected f).1 (prior ∧ excluded) (decided ∨ qualified) ∧
    statusCases (advanceSaleStage.expected f).2 (prior ∧ qualified) (decided ∨ excluded) := by
  constructor <;> apply statusCasesOf <;>
    simp [advanceSaleStage, detainedPropertyDisposalRule, FactStatus.and_eq_established_iff,
      FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

/-- 已先售事件的保存、通知缺口。未查到记录应填待核。通知包括售前已经通知，
售后通知能否满足程序时点要求须另核售前无法及时通知等事实。 -/
@[legal_model] def saleRecordGaps :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ art92ScopeReadings.reading with
     conclusion := "已先售并有所得时查海关保存，已先售即查是否通知所有人。"
     scopeNote := "只筛实际事件，审批疑义不消灭查核需要。不判断通知及时性、违法或责任。"
     externalFacts := ["实际先售、该次变卖有所得、海关保存该款、已通知该标的所有人。"] },
   fun sold proceeds kept notified => (sold.and (proceeds.and kept.not), sold.and notified.not)⟩

theorem art92_saleRecords_iff (s p k n : FactStatus) :
    statusCases (saleRecordGaps.expected s p k n).1
      (s = established ∧ p = established ∧ k = negated)
      (s = negated ∨ p = negated ∨ k = established) ∧
    statusCases (saleRecordGaps.expected s p k n).2
      (s = established ∧ n = negated) (s = negated ∨ n = established) := by
  constructor <;> apply statusCasesOf <;>
    simp [saleRecordGaps, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
      FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

/-- 分开记录实际先售、价款产生及售前售后通知。即使义务已履行，仍能查到保存义务的触发。
第二项只筛售后才通知的事件，须另查售前通知的可行性，不据此认定违法。 -/
@[legal_model] def saleFollowUp :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ saleRecordGaps.reading with
     conclusion := "分别核对保存义务触发、仅售后通知、保存缺口和通知缺口。"
     externalFacts := ["实际先售、该次有所得、海关保存所得、售前通知所有人、售后通知所有人。"] },
   fun sold proceeds kept before after =>
     let gaps := saleRecordGaps.expected sold proceeds kept (before.or after)
     (sold.and proceeds, sold.and (before.not.and after), gaps.1, gaps.2)⟩

theorem art92_followUp_iff (s p k b a : FactStatus) :
    let r := saleFollowUp.expected s p k b a
    statusCases r.1 (s = established ∧ p = established) (s = negated ∨ p = negated) ∧
    statusCases r.2.1 (s = established ∧ b = negated ∧ a = established)
      (s = negated ∨ b = established ∨ a = negated) ∧
    statusCases r.2.2.1 (s = established ∧ p = established ∧ k = negated)
      (s = negated ∨ p = negated ∨ k = established) ∧
    statusCases r.2.2.2 (s = established ∧ b = negated ∧ a = negated)
      (s = negated ∨ b = established ∨ a = established) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> apply statusCasesOf <;>
    simp [saleFollowUp, saleRecordGaps, FactStatus.and_eq_established_iff,
      FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

example :
    saleFollowUp.expected established established established negated established =
      (established, established, negated, negated) ∧
    saleFollowUp.expected established established established undetermined established =
      (established, undetermined, negated, negated) := by decide

/-- 第2款的没收财物与独立罚款。全额入库均专指上缴中央国库。 -/
@[legal_model] structure ConfiscationAccounts where
  listedProperty : FactStatus
  courtConfiscated : FactStatus
  customsConfiscated : FactStatus
  disposalProceeds : FactStatus
  proceedsFullyRemitted : FactStatus
  customsFine : FactStatus
  fineFullyRemitted : FactStatus

/-- 依次为依法统一处理义务、处理价款全额上缴缺口、海关罚款全额上缴缺口。 -/
@[legal_model] def confiscationAccountsRule :
    LegalModel (ConfiscationAccounts → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := enforcementPrincipleRule.reading.source.atPosition (.ordinary 92) "2"
       "人民法院判决没收或者海关决定没收的走私货物、物品、违法所得、走私运输工具、特制设备，由海关依法统一处理，所得价款和海关决定处以的罚款，全部上缴中央国库。"
     methods := [.literal]
     conclusion := "海关统一处理两类没收决定所涉列明财物。处理价款与海关罚款分别核查全部上缴中央国库。"
     scopeNote := "先售保存款不自动转为处理所得。缺口仅反映核账时状态，不推断逾期或责任。"
     externalFacts := ["是否属于本款五类、法院判决或海关决定没收、该物处理所得、海关决定处以罚款、两笔款项各自全额上缴事实。"] },
   fun f =>
     let duty := f.listedProperty.and (f.courtConfiscated.or f.customsConfiscated)
     (duty, duty.and (f.disposalProceeds.and f.proceedsFullyRemitted.not),
       f.customsFine.and f.fineFullyRemitted.not)⟩

theorem art92_confiscationAccounts_iff (f : ConfiscationAccounts) :
    let yes := f.listedProperty = established ∧
      (f.courtConfiscated = established ∨ f.customsConfiscated = established)
    let no := f.listedProperty = negated ∨
      (f.courtConfiscated = negated ∧ f.customsConfiscated = negated)
    let r := confiscationAccountsRule.expected f
    statusCases r.1 yes no ∧
    statusCases r.2.1 (yes ∧ f.disposalProceeds = established ∧ f.proceedsFullyRemitted = negated)
      (no ∨ f.disposalProceeds = negated ∨ f.proceedsFullyRemitted = established) ∧
    statusCases r.2.2 (f.customsFine = established ∧ f.fineFullyRemitted = negated)
      (f.customsFine = negated ∨ f.fineFullyRemitted = established) := by
  refine ⟨?_, ?_, ?_⟩ <;> apply statusCasesOf <;>
    simp [confiscationAccountsRule, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
      FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

@[legal_model] structure PenaltyRouteFacts where
  decidingCustoms : FactStatus
  timing : PenaltyEnforcementInput
  partyDeposit : FactStatus
  retainedForConversion : FactStatus

/-- 同一处罚决定。依次筛保证金抵缴、扣留物依法变价抵缴、申请法院强制执行。 -/
@[legal_model] def penaltyRoutes :
    LegalModel (FactStatus → PenaltyRouteFacts → FactStatus × FactStatus × FactStatus) :=
  ⟨{ penaltyEnforcementRule.reading with
     conclusion := "三路共用决定机关、逾期未履行和两项救济门槛。申请法院执行不以前两路有资产为前提。"
     scopeNote := "仅筛第93条要件。履行与救济期限须分核，不推断最终可执行、顺序或一般停止执行效力。"
     externalFacts := ["处罚决定已作出、机关同一性、逾期未履行、复议、起诉、该当事人保证金及仍可依法变价的被扣留货物物品运输工具。"] },
   fun penalty e =>
     let gate := (penalty.and e.decidingCustoms).and (penaltyEnforcementRule.expected e.timing)
     (gate.and e.partyDeposit, gate.and e.retainedForConversion, gate)⟩

theorem art93_routes_iff (p : FactStatus) (e : PenaltyRouteFacts) :
    let yes := (p = established ∧ e.decidingCustoms = established) ∧
      e.timing.overdueUnperformed = established ∧ e.timing.appliedForReconsideration = negated ∧
      e.timing.filedCourtLawsuit = negated
    let no := (p = negated ∨ e.decidingCustoms = negated) ∨
      e.timing.overdueUnperformed = negated ∨ e.timing.appliedForReconsideration = established ∨
      e.timing.filedCourtLawsuit = established
    let r := penaltyRoutes.expected p e
    statusCases r.1 (yes ∧ e.partyDeposit = established) (no ∨ e.partyDeposit = negated) ∧
    statusCases r.2.1 (yes ∧ e.retainedForConversion = established)
      (no ∨ e.retainedForConversion = negated) ∧
    statusCases r.2.2 yes no := by
  refine ⟨?_, ?_, ?_⟩ <;> apply statusCasesOf <;>
    simp [penaltyRoutes, penaltyEnforcementRule, FactStatus.and_eq_established_iff,
      FactStatus.and_eq_negated_iff, FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

/-- 若仅掌握截至当下的救济记录，另做期限证据筛查。救济已提出即排除本条路径。
尚未提出且相关期间仍开放或届满待核时，保留待核。期间适用与届满须由外部逐项核定。
此处不主张第93条明定期限长度或所有案件均须等待两种期间。 -/
@[legal_model] def penaltyRoutesByRecord :
    LegalModel (FactStatus → PenaltyRouteFacts → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ penaltyRoutes.reading with
     conclusion := "按截至核查日的记录区分尚未提出与适用期间届满仍未提出。"
     scopeNote := "仅作证据筛查。未确认相应救济窗口关闭时，不能把暂未提出当作最终未提出。"
     externalFacts := penaltyRoutes.reading.externalFacts ++
       ["截至核查日的复议、起诉记录及两项救济窗口各自是否已关闭。"] },
   fun penalty e reviewClosed suitClosed =>
     let timing : PenaltyEnforcementInput :=
       ⟨e.timing.overdueUnperformed,
        e.timing.appliedForReconsideration.or (reviewClosed.not.and undetermined),
        e.timing.filedCourtLawsuit.or (suitClosed.not.and undetermined)⟩
     penaltyRoutes.expected penalty { e with timing := timing }⟩

theorem art93_recordRoutes_iff (p : FactStatus) (e : PenaltyRouteFacts) (r l : FactStatus) :
    let yes := (p = established ∧ e.decidingCustoms = established) ∧
      e.timing.overdueUnperformed = established ∧
      (e.timing.appliedForReconsideration = negated ∧ r = established) ∧
      (e.timing.filedCourtLawsuit = negated ∧ l = established)
    let no := (p = negated ∨ e.decidingCustoms = negated) ∨
      e.timing.overdueUnperformed = negated ∨ e.timing.appliedForReconsideration = established ∨
      e.timing.filedCourtLawsuit = established
    let out := penaltyRoutesByRecord.expected p e r l
    statusCases out.1 (yes ∧ e.partyDeposit = established) (no ∨ e.partyDeposit = negated) ∧
    statusCases out.2.1 (yes ∧ e.retainedForConversion = established)
      (no ∨ e.retainedForConversion = negated) ∧
    statusCases out.2.2 yes no := by
  refine ⟨?_, ?_, ?_⟩ <;> apply statusCasesOf <;>
    simp [penaltyRoutesByRecord, penaltyRoutes, penaltyEnforcementRule,
      FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
      FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

example :
    let check := fun review closed => penaltyRoutesByRecord.expected established
      ⟨established, ⟨established, review, negated⟩, negated, established⟩ established closed
    check negated established = (negated, established, established) ∧
    check negated negated = (negated, undetermined, undetermined) ∧
    check negated undetermined = (negated, undetermined, undetermined) ∧
    check established undetermined = (negated, negated, negated) := by decide

/-- 同时点先售许可成立则处罚决定明确未作出。允许不同时点先售后处罚。 -/
theorem art93_sale_excludes_routes (f : AdvanceSaleFacts) (e : PenaltyRouteFacts)
    (h : (advanceSaleStage.expected f).2 = established) :
    penaltyRoutes.expected f.customsPenalty e = (negated, negated, negated) := by
  have hp := ((art92_saleStage_iff f).2.1.mp h).1.2
  simp [penaltyRoutes, hp, FactStatus.and]

/- 固定其他事实，只改变对象、申请或授权。 -/
example :
    let sale := fun goods request delegated =>
      advanceSaleStage.expected
        ⟨goods, negated, established, request, negated, established, delegated, negated, negated⟩
    sale established negated established = (negated, established) ∧
    sale negated negated established = (established, negated) ∧
    sale negated established undetermined = (undetermined, undetermined) ∧
    sale negated established established = (negated, established) := by decide

example :
    saleRecordGaps.expected established established undetermined negated = (undetermined, established) ∧
    saleRecordGaps.expected established negated negated undetermined = (negated, undetermined) ∧
    confiscationAccountsRule.expected
      ⟨undetermined, negated, negated, undetermined, undetermined, established, negated⟩ =
      (negated, negated, established) := by decide

example :
    let routes := fun issuer review deposit asset =>
      penaltyRoutes.expected established ⟨issuer, ⟨established, review, negated⟩, deposit, asset⟩
    routes established negated negated established = (negated, established, established) ∧
    routes established negated undetermined negated = (undetermined, negated, established) ∧
    routes established undetermined undetermined negated = (undetermined, negated, undetermined) ∧
    routes negated negated negated established = (negated, negated, negated) := by decide

/-! ### 逐记录对照

第92条第1款按两条记录各自的唯一节录定位。例外原样核对，第二项末尾的审批
不能只作用于申请路径。第2款抽取事项把罚款与价款并写，不能据此把没收当作罚款前提。
下列枚举标识文本中的规范要素，实际适用条件由上文三态模型核验。
-/

@[legal_model, legal_non_action] inductive DisposalClause where
  | detentionScope | beforeDecision | disposalBan
  | storageGround | requestGround | approval | salePermission | custody | notice
  | confiscationBasis | listedAssets | unifiedHandling | treasuryReceipts | centralTreasury
  | default | noRemedy | issuingAuthority | depositOffset | propertyOffset | judicialApplication
  deriving DecidableEq, Repr

@[legal_model] def disposalBanText : LegalModel (List DisposalClause) :=
  (enforcementPrincipleRule.reading.source.atPosition (.ordinary 92) "1"
    "海关依法扣留的货物、物品、运输工具，在人民法院判决或者海关处罚决定作出之前，不得处理。").literalModel
    "依法扣留三类对象的决定前处理禁令。" "例外与本款但书合读。"
    [.detentionScope, .beforeDecision, .disposalBan]

@[legal_model] def disposalBanMap : LegalModel.EnumerationMapping disposalBanText where
  entries :=
    [("海关依法扣留的货物、物品、运输工具", [.detentionScope]),
     ("在人民法院判决或者海关处罚决定作出之前", [.beforeDecision]),
     ("不得处理", [.disposalBan])]

@[norm_projection] def disposalBanProjection : LegalModel.EnumerationProjection disposalBanText :=
  disposalBanMap.statement .prohibition "海关"
    (prerequisites := ["在人民法院判决或者海关处罚决定作出之前"])
    (exceptions := ["危险品或者鲜活、易腐、易失效等不宜长期保存的货物、物品",
      "所有人申请先行变卖的货物、物品、运输工具，经直属海关关长或者其授权的隶属海关关长批准"])
    (proceduralTiming := some "在人民法院判决或者海关处罚决定作出之前")
    (decode := fun text => do
      let scope ← disposalBanMap.decode "海关依法扣留的货物、物品、运输工具"
      let phase ← disposalBanMap.decode "在人民法院判决或者海关处罚决定作出之前"
      let ban ← disposalBanMap.decodeExact "不得处理依法扣留的货物、物品、运输工具" "不得处理" text
      return scope ++ phase ++ ban)

@[legal_model] def advanceSaleText : LegalModel (List DisposalClause) :=
  (enforcementPrincipleRule.reading.source.atPosition (.ordinary 92) "1"
    "但是，危险品或者鲜活、易腐、易失效等不宜长期保存的货物、物品以及所有人申请先行变卖的货物、物品、运输工具，经直属海关关长或者其授权的隶属海关关长批准，可以先行依法变卖，变卖所得价款由海关保存，并通知其所有人。").literalModel
    "两项事由共用批准条件，另查保存和通知。" "保留不宜长期保存的开放范围。"
    [.storageGround, .requestGround, .approval, .salePermission, .custody, .notice]

@[legal_model] def advanceSaleMap : LegalModel.EnumerationMapping advanceSaleText where
  entries :=
    [("但是，危险品或者鲜活、易腐、易失效等不宜长期保存的货物、物品", [.storageGround]),
     ("以及所有人申请先行变卖的货物、物品、运输工具", [.requestGround]),
     ("经直属海关关长或者其授权的隶属海关关长批准", [.approval]),
     ("可以先行依法变卖", [.salePermission]), ("变卖所得价款由海关保存", [.custody]),
     ("并通知其所有人", [.notice])]

@[norm_projection] def advanceSaleProjection : LegalModel.EnumerationProjection advanceSaleText :=
  advanceSaleMap.statement .permission "海关"
    (prerequisites := ["危险品或者鲜活、易腐、易失效等不宜长期保存的货物、物品以及所有人申请先行变卖的货物、物品、运输工具",
      "经直属海关关长或者其授权的隶属海关关长批准"])
    (decode := fun text => do
      guard (text == "可以先行依法变卖，变卖所得价款由海关保存，并通知其所有人")
      let a ← advanceSaleMap.decode "但是，危险品或者鲜活、易腐、易失效等不宜长期保存的货物、物品"
      let b ← advanceSaleMap.decode "以及所有人申请先行变卖的货物、物品、运输工具"
      let c ← advanceSaleMap.decode "经直属海关关长或者其授权的隶属海关关长批准"
      let effects ← advanceSaleMap.decodeParts "，" ["", "", ""] text
      return a ++ b ++ c ++ effects)

@[legal_model] def confiscationText : LegalModel (List DisposalClause) :=
  ⟨confiscationAccountsRule.reading,
   [.confiscationBasis, .listedAssets, .unifiedHandling, .treasuryReceipts, .centralTreasury]⟩

@[legal_model] def confiscationMap : LegalModel.EnumerationMapping confiscationText where
  entries :=
    [("人民法院判决没收或者海关决定没收的", [.confiscationBasis]),
     ("走私货物、物品、违法所得、走私运输工具、特制设备", [.listedAssets]),
     ("由海关依法统一处理", [.unifiedHandling]),
     ("所得价款和海关决定处以的罚款", [.treasuryReceipts]),
     ("全部上缴中央国库", [.centralTreasury])]

@[norm_projection] def confiscationProjection : LegalModel.EnumerationProjection confiscationText :=
  confiscationMap.statement .procedure "海关"
    (prerequisites := ["人民法院判决没收或者海关决定没收"])
    (decode := fun text => do
      let [handling, payment] := text.splitOn "，" | none
      let basis ← confiscationMap.decode "人民法院判决没收或者海关决定没收的"
      let assets ← confiscationMap.decode "走私货物、物品、违法所得、走私运输工具、特制设备"
      let act ← confiscationMap.decodeExact "依法统一处理没收的走私货物、物品、违法所得、走私运输工具、特制设备"
        "由海关依法统一处理" handling
      let receipts ← confiscationMap.decodeExact "所得价款和罚款全部上缴中央国库"
        "所得价款和海关决定处以的罚款" payment
      let destination ← confiscationMap.decode "全部上缴中央国库"
      return basis ++ assets ++ act ++ receipts ++ destination)

@[legal_model] def penaltyRouteText : LegalModel (List DisposalClause) :=
  ⟨penaltyRoutes.reading,
   [.default, .noRemedy, .issuingAuthority, .depositOffset, .propertyOffset, .judicialApplication]⟩

@[legal_model] def penaltyRouteMap : LegalModel.EnumerationMapping penaltyRouteText where
  entries :=
    [("当事人逾期不履行海关的处罚决定", [.default]),
     ("又不申请复议或者向人民法院提起诉讼的", [.noRemedy]),
     ("作出处罚决定的海关", [.issuingAuthority]),
     ("可以将其保证金抵缴", [.depositOffset]),
     ("或者将其被扣留的货物、物品、运输工具依法变价抵缴", [.propertyOffset]),
     ("也可以申请人民法院强制执行", [.judicialApplication])]

@[norm_projection] def penaltyRouteProjection : LegalModel.EnumerationProjection penaltyRouteText :=
  penaltyRouteMap.statement .authority "作出处罚决定的海关"
    (prerequisites := ["当事人逾期不履行海关的处罚决定", "又不申请复议或者向人民法院提起诉讼"])
    (proceduralTiming := some "逾期")
    (decode := fun text => do
      guard (text == "可以将其保证金抵缴或者将其被扣留的货物、物品、运输工具依法变价抵缴，也可以申请人民法院强制执行")
      let [offsets, application] := text.splitOn "，" | none
      let a ← penaltyRouteMap.decode "当事人逾期不履行海关的处罚决定"
      let b ← penaltyRouteMap.decode "又不申请复议或者向人民法院提起诉讼的"
      let c ← penaltyRouteMap.decode "作出处罚决定的海关"
      let d ← penaltyRouteMap.decodeChain ["可以将其保证金抵缴"] offsets
      let e ← penaltyRouteMap.decode application
      return a ++ b ++ c ++ d ++ e)

end CnLaw.Semantics.Administrative.CustomsLaw.DetainedProperty
