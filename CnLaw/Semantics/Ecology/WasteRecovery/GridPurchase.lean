import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国循环经济促进法》第32、55条：少收上网电量能否证明拒购？
2018-10-26 修正。https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673624.shtml
分别核算回收履行、建设手续、电网履行和拒购责任。前两项在各自适用对象内核对。
-/
namespace CnLaw.Semantics.Ecology.WasteRecovery.GridPurchase
open CnLaw CnLaw.Organization

@[legal_model] def recovery : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_015", "2018-10-26"⟩ (.ordinary 32) "1"
      "企业应当采用先进或者适用的回收技术、工艺和设备，对生产过程中产生的余热、余压等进行综合利用。")
    "核企业采用的回收技术、工艺和设备是否先进或适用，并核生产余热、余压等是否综合利用。"
    "两种评价针对整套手段。综合利用不限于发电。"
    (fun advanced suitable utilized => (advanced.or suitable).and utilized)
    (externalFacts := ["企业生产过程和回收手段评价、实际综合利用情况"])

theorem recovery_iff (a s u : FactStatus) :
    (recovery.expected a s u = .established ↔
      (a = .established ∨ s = .established) ∧ u = .established) ∧
    (recovery.expected a s u = .negated ↔
      (a = .negated ∧ s = .negated) ∨ u = .negated) := by
  simp only [recovery, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, iff_self, and_self]

/-- 外部规范允许的手续路径。依据待核时仅输出所有候选的共识。 -/
@[legal_model, legal_non_action] inductive Route where
  | permit | filing | either | unresolved
  deriving DecidableEq, Repr
attribute [legal_auxiliary "尚未查明适用手续的证据状态"] Route.unresolved

@[legal_model] def construction : LegalModel (Route → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_015", "2018-10-26"⟩ (.ordinary 32) "2"
      "建设利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料的并网发电项目，应当依照法律和国务院的规定取得行政许可或者报送备案。")
    "适用哪种手续由法律和国务院规定决定。"
    "就本句所列并网项目核取得许可与报送备案，不以备案替代必需的许可。"
    (fun route permit filed => match route with
      | .permit => permit
      | .filing => filed
      | .either => permit.or filed
      | .unresolved => if permit = filed then permit else .undetermined)
    (externalFacts := ["项目性质、适用规范、许可取得及备案报送凭证"])

theorem unresolved_consensus (p f : FactStatus) :
    (construction.expected .unresolved p f = .established ↔
      p = .established ∧ f = .established) ∧
    (construction.expected .unresolved p f = .negated ↔
      p = .negated ∧ f = .negated) := by
  cases p <;> cases f <;> decide

theorem prescribed_routes (p f : FactStatus) :
    construction.expected .permit p f = p ∧
    construction.expected .filing p f = f ∧
    (construction.expected .either p f = .established ↔
      p = .established ∨ f = .established) := by
  exact ⟨rfl, rfl, FactStatus.or_eq_established_iff _ _⟩

theorem either_excluded (p f : FactStatus) :
    construction.expected .either p f = .negated ↔ p = .negated ∧ f = .negated :=
  FactStatus.or_eq_negated_iff _ _

theorem filing_alone :
    construction.expected .permit .negated .established = .negated ∧
    construction.expected .filing .negated .established = .established ∧
    construction.expected .either .negated .established = .established ∧
    construction.expected .unresolved .negated .established = .undetermined := by decide

/-- 同项目、同期间、同精度的上网电量和归属于该批的收购量。 -/
@[legal_model, legal_non_action] inductive Account where
  | missing
  | readings (exported acquired : Nat)
  deriving DecidableEq, Repr
attribute [legal_auxiliary "同批上网量或收购量缺证"] Account.missing
attribute [legal_auxiliary "原始计量数据对，数值来自个案台账"] Account.readings

@[legal_model, legal_non_action] inductive Balance where
  | unchecked | inconsistent | full | short (units : Nat)
  deriving DecidableEq, Repr
attribute [legal_auxiliary "缺少读数，无法对账"] Balance.unchecked
attribute [legal_auxiliary "同批收购量超过上网量，需复核数据"] Balance.inconsistent
attribute [legal_auxiliary "按读数计算出的未收差额，法条未列固定数值"] Balance.short

@[legal_model] def reconcile : Account → Balance
  | .missing => .unchecked
  | .readings e a =>
    if a > e then .inconsistent else if a = e then .full else .short (e - a)

@[legal_model] def Balance.fulfilled : Balance → FactStatus
  | .full => .established
  | .short _ => .negated
  | _ => .undetermined

@[legal_model] structure GridCase where
  gridEnterprise : FactStatus
  resourceGenerator : FactStatus
  agreement : FactStatus
  service : FactStatus
  account : Account

@[legal_model] structure GridReview where
  duty : FactStatus
  balance : Balance
  allMetInScope : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def grid : LegalModel (GridCase → GridReview) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_015", "2018-10-26"⟩ (.ordinary 32) "2"
      "电网企业应当按照国家规定，与综合利用资源发电的企业签订并网协议，提供上网服务，并全额收购并网发电项目的上网电量。")
    "按国家规定核双方身份、并网协议、上网服务及上网电量全额收购。"
    "输出义务范围、对账结果和范围内全项履行的合取。范围外不据此推定违法。"
    (fun c =>
      let d := c.gridEnterprise.and c.resourceGenerator
      let b := reconcile c.account
      ⟨d, b, d.and (c.agreement.and (c.service.and b.fulfilled))⟩)
    (externalFacts := ["双方身份与项目归属、按国家规定签约和服务的事实、同口径上网与收购记录"])

theorem shortage_iff (e a n : Nat) :
    reconcile (.readings e a) = .short n ↔ 0 < n ∧ a + n = e := by
  simp only [reconcile]
  split
  · simp <;> omega
  · split <;> simp <;> omega

/-- 未查到读数或台账矛盾时，仍可由其他已否定要件排除全项履行。 -/
theorem grid_status (c : GridCase) :
    let r := grid.expected c
    r.duty = c.gridEnterprise.and c.resourceGenerator ∧
    r.balance = reconcile c.account ∧
    r.allMetInScope = r.duty.and (c.agreement.and (c.service.and
      (match c.account with
       | .missing => .undetermined
       | .readings e a => if a < e then .negated else
           if a = e then .established else .undetermined))) := by
  refine ⟨rfl, rfl, ?_⟩
  cases c with
  | mk g r a v account =>
    cases account with
    | missing => rfl
    | readings e n =>
      rcases Nat.lt_trichotomy n e with h | h | h
      · simp [grid, LegalModel.literal, reconcile, Balance.fulfilled, h, Nat.ne_of_lt h,
          Nat.not_lt_of_ge (Nat.le_of_lt h)]
      · simp [grid, LegalModel.literal, reconcile, Balance.fulfilled, h]
      · simp [grid, LegalModel.literal, reconcile, Balance.fulfilled, h, Nat.ne_of_gt h,
          Nat.not_lt_of_ge (Nat.le_of_lt h)]

theorem performance_iff (g r s v : FactStatus) (e a : Nat) :
    (grid.expected ⟨g,r,s,v,.readings e a⟩).allMetInScope = .established ↔
      (g = .established ∧ r = .established) ∧ s = .established ∧
      v = .established ∧ a = e := by
  have h := grid_status ⟨g,r,s,v,.readings e a⟩
  rw [h.2.2, h.1]
  simp only [FactStatus.and_eq_established_iff]
  by_cases he : a = e
  · simp [he]
  · simp [he]
    split <;> simp

theorem excess_unresolved (e a : Nat) (h : e < a) :
    (reconcile (.readings e a)).fulfilled = .undetermined ∧
    (reconcile .missing).fulfilled = .undetermined := by
  simp [reconcile, h, Balance.fulfilled]

/-- 第55条所列发电来源，其他燃料须外部核定属于本条低热值燃料范围。 -/
@[legal_model, legal_non_action] inductive Source where
  | heat | pressure | coalbedGas | gangue | slime | waste
  | otherFuel (lowCalorific : FactStatus)
  | unverified
  deriving DecidableEq, Repr
attribute [legal_auxiliary "发电来源尚未查明"] Source.unverified

@[legal_model] def Source.covered : Source → FactStatus
  | .otherFuel low => low
  | .unverified => .undetermined
  | .heat | .pressure | .coalbedGas | .gangue | .slime | .waste => .established

@[legal_model] structure Refusal where
  enterpriseGenerated : FactStatus
  source : Source
  refused : FactStatus
  contraryToAct : FactStatus
  causedEnterpriseLoss : FactStatus

@[legal_model] structure Remedies where
  regulatorCorrection : FactStatus
  compensation : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def remedies : LegalModel (GridCase → Refusal → Remedies) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_07_015", "2018-10-26"⟩ (.ordinary 55) "1"
      "违反本法规定，电网企业拒不收购企业利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料生产的电力的，由国家电力监管机构责令限期改正；造成企业损失的，依法承担赔偿责任。")
    "违法拒购指定来源电力触发国家电力监管机构责令限期改正，致企业损失另负赔偿责任。"
    "责任按行为时证据核实，结算时差额不能替代拒购认定。"
    (fun c x =>
      let trigger := c.gridEnterprise.and (x.enterpriseGenerated.and
        (x.source.covered.and (x.refused.and x.contraryToAct)))
      ⟨trigger, trigger.and x.causedEnterpriseLoss⟩)
    (externalFacts := ["电网企业身份、企业发电和电力来源、拒购及其违反本法的依据、企业损失与因果关系"])

theorem remedies_iff (c : GridCase) (x : Refusal) :
    ((remedies.expected c x).regulatorCorrection = .established ↔
      c.gridEnterprise = .established ∧ x.enterpriseGenerated = .established ∧
      x.source.covered = .established ∧ x.refused = .established ∧
      x.contraryToAct = .established) ∧
    ((remedies.expected c x).compensation = .established ↔
      (remedies.expected c x).regulatorCorrection = .established ∧
      x.causedEnterpriseLoss = .established) := by
  simp only [remedies, LegalModel.literal, FactStatus.and_eq_established_iff, iff_self, and_self]

theorem correction_excluded (c : GridCase) (x : Refusal) :
    (remedies.expected c x).regulatorCorrection = .negated ↔
      c.gridEnterprise = .negated ∨ x.enterpriseGenerated = .negated ∨
      x.source.covered = .negated ∨ x.refused = .negated ∨
      x.contraryToAct = .negated := by
  simp only [remedies, LegalModel.literal, FactStatus.and_eq_negated_iff]

theorem compensation_excluded (c : GridCase) (x : Refusal) :
    (remedies.expected c x).compensation = .negated ↔
      (c.gridEnterprise = .negated ∨ x.enterpriseGenerated = .negated ∨
       x.source.covered = .negated ∨ x.refused = .negated ∨
       x.contraryToAct = .negated) ∨ x.causedEnterpriseLoss = .negated := by
  exact (FactStatus.and_eq_negated_iff (remedies.expected c x).regulatorCorrection
    x.causedEnterpriseLoss).trans (or_congr (correction_excluded c x) Iff.rfl)

@[legal_auxiliary "复用已签约且提供上网服务的测试输入，逐案替换收购记录"] def exampleGrid (a : Account) : GridCase :=
  ⟨.established,.established,.established,.established,a⟩

theorem one_unit_short (n : Nat) :
    let c := exampleGrid (.readings (n+1) n)
    (grid.expected c).balance = .short 1 ∧
    (grid.expected c).allMetInScope = .negated ∧
    remedies.expected c ⟨.established,.heat,.undetermined,.established,.established⟩ =
      ⟨.undetermined,.undetermined⟩ ∧
    remedies.expected c ⟨.established,.heat,.negated,.established,.established⟩ =
      ⟨.negated,.negated⟩ := by
  have h : reconcile (.readings (n+1) n) = .short 1 :=
    (shortage_iff _ _ _).2 ⟨by decide, rfl⟩
  simp [grid, LegalModel.literal, exampleGrid, h, Balance.fulfilled, remedies,
    Source.covered, FactStatus.and]

theorem shortfall_not_decisive (n : Nat) :
    let c := exampleGrid (.readings (n+1) n)
    remedies.expected c ⟨.established,.pressure,.established,.negated,.established⟩ =
      ⟨.negated,.negated⟩ ∧
    remedies.expected c ⟨.established,.pressure,.established,.established,.established⟩ =
      ⟨.established,.established⟩ := by
  exact ⟨rfl, rfl⟩

theorem named_sources (a : Account) :
    let r := fun source => (remedies.expected (exampleGrid a)
      ⟨.established, source, .established, .established, .undetermined⟩).regulatorCorrection
    r .coalbedGas = .established ∧ r .gangue = .established ∧
    r .slime = .established ∧ r .waste = .established ∧ r .unverified = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem loss_separation (a : Account) (loss : FactStatus) :
    remedies.expected (exampleGrid a) ⟨.established,.heat,.established,.established,loss⟩ =
      ⟨.established,loss⟩ := by
  cases loss <;> rfl

theorem other_fuel (a : Account) (low : FactStatus) :
    remedies.expected (exampleGrid a)
      ⟨.established,.otherFuel low,.established,.established,.established⟩ =
        ⟨low,low⟩ := by
  cases low <;> rfl

theorem full_without_service (n : Nat) :
    let c := { exampleGrid (.readings n n) with service := FactStatus.negated }
    (grid.expected c).balance = .full ∧
    (grid.expected c).allMetInScope = .negated := by
  simp [grid, LegalModel.literal, exampleGrid, reconcile, FactStatus.and]

/-! 逐句共享可执行规则的 reading。第32条第2款分别投影两条 duty。 -/
/-- 两条手续及其选择关系。只有适用规范确实允许任选才用 either。 -/
@[legal_model] def routes : LegalModel (List Route) :=
  ⟨construction.reading, [.permit, .filing, .either]⟩

@[legal_model] def routeTerms : LegalModel.EnumerationMapping routes :=
  routes.mapSingleExplicit "取得行政许可或者报送备案" [.permit, .filing, .either]

@[legal_model] def purchaseTarget : LegalModel (List Balance) :=
  ⟨grid.reading, [.full]⟩

@[legal_model] def purchaseTerm : LegalModel.EnumerationMapping purchaseTarget :=
  purchaseTarget.mapSingleExplicit "全额收购" [.full]

/-- 仅将已核属于本条低热值燃料范围的其他燃料列入，不能由未列名推定属于。 -/
@[legal_model] def sources : LegalModel (List Source) :=
  ⟨remedies.reading, [.heat, .pressure, .coalbedGas, .gangue, .slime, .waste,
    .otherFuel .established]⟩

@[legal_model] def sourceTerms : LegalModel.EnumerationMapping sources :=
  { entries := [
      ("余热", [.heat]), ("余压", [.pressure]), ("煤层气", [.coalbedGas]),
      ("煤矸石", [.gangue]), ("煤泥", [.slime]), ("垃圾", [.waste]),
      ("等低热值燃料", [.otherFuel .established])] }

@[legal_model, legal_non_action] inductive Clause where
  | advancedOrSuitable | comprehensiveUse | lawfulPermitOrFiling
  | nationalRules | agreement | service | fullPurchase | correction | lossCompensation
  deriving DecidableEq, Repr

@[legal_model] def recoveryClauses : LegalModel (List Clause) :=
  ⟨recovery.reading, [.advancedOrSuitable, .comprehensiveUse]⟩

@[legal_model] def recoveryTerms : LegalModel.EnumerationMapping recoveryClauses :=
  { entries := [
      ("企业应当采用先进或者适用的回收技术、工艺和设备", [.advancedOrSuitable]),
      ("对生产过程中产生的余热、余压等进行综合利用", [.comprehensiveUse])] }

@[norm_projection] def recoveryProjection : LegalModel.EnumerationProjection recoveryClauses :=
  recoveryTerms.statement .duty "企业" (decode := recoveryTerms.decodeHeadTail "，" "企业应当" "")
    (variants := [(fun _ => "采用先进且适用的回收技术、工艺和设备，对生产过程中产生的余热、余压等进行综合利用", none)])
    (wrongActors := ["价格主管部门"])

@[legal_model] def constructionClauses : LegalModel (List Clause) :=
  ⟨construction.reading, [.lawfulPermitOrFiling]⟩

@[legal_model] def constructionTerms : LegalModel.EnumerationMapping constructionClauses :=
  constructionClauses.mapSingleExplicit "建设利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料的并网发电项目，应当依照法律和国务院的规定取得行政许可或者报送备案"
    [.lawfulPermitOrFiling]

@[norm_projection] def constructionProjection : LegalModel.EnumerationProjection constructionClauses :=
  constructionTerms.statement .duty
    "建设利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料的并网发电项目的单位"
    (decode := constructionTerms.decodeWrapped "建设利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料的并网发电项目，应当" "")
    (variants := [(fun _ => "依照法律和国务院的规定取得行政许可并报送备案", none)])
    (wrongActors := ["价格主管部门"])

@[legal_model] def gridClauses : LegalModel (List Clause) :=
  ⟨grid.reading, [.nationalRules, .agreement, .service, .fullPurchase]⟩

@[legal_model] def gridTerms : LegalModel.EnumerationMapping gridClauses :=
  { entries := [
      ("电网企业应当按照国家规定", [.nationalRules]),
      ("与综合利用资源发电的企业签订并网协议", [.agreement]),
      ("提供上网服务", [.service]),
      ("并全额收购并网发电项目的上网电量", [.fullPurchase])] }

@[norm_projection] def gridProjection : LegalModel.EnumerationProjection gridClauses :=
  gridTerms.statement .duty "电网企业" (decode := gridTerms.decodeHeadTail "，" "电网企业应当" "")
    (variants := [(fun _ => "按照国家规定，与综合利用资源发电的企业签订并网协议，提供上网服务，并收购并网发电项目的上网电量", none)])
    (wrongActors := ["价格主管部门"])

@[legal_model] def remedyClauses : LegalModel (List Clause) :=
  ⟨remedies.reading, [.correction, .lossCompensation]⟩

@[legal_model] def remedyTerms : LegalModel.EnumerationMapping remedyClauses :=
  remedyClauses.mapSingleExplicit
    "违反本法规定，电网企业拒不收购企业利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料生产的电力的，由国家电力监管机构责令限期改正；造成企业损失的，依法承担赔偿责任"
    [.correction, .lossCompensation]

@[norm_projection] def remedyProjection : LegalModel.EnumerationProjection remedyClauses :=
  remedyTerms.statement .penalty "电网企业"
    (decode := remedyTerms.decodeWrapped "违反本法规定，电网企业拒不收购企业利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料生产的电力的，" "")
    (prerequisites := ["违反本法规定，拒不收购企业利用余热、余压、煤层气以及煤矸石、煤泥、垃圾等低热值燃料生产的电力"])
    (variants := [(fun _ => "由国家电力监管机构责令限期改正；依法承担赔偿责任", none)])
    (wrongActors := ["价格主管部门"])

end CnLaw.Semantics.Ecology.WasteRecovery.GridPurchase
