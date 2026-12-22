import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》证券公司信息与监管措施
2019-12-28 修订公布，2020-03-01 施行。第137条第1款至第142条选段。
按客户查询、报送质量、委托检查、验收解除、股东出资和更换人员依次核验。
每次查同一公司、同一事项。主体或场景不符、证据冲突时，个案判断待核。
三态否定仅否定所查条件。监管机构均指国务院证券监督管理机构。
-/

namespace CnLaw.Semantics.Securities.FirmSupervision
open CnLaw CnLaw.Organization

/-- 只有确认处于所查场景才输出个案判断。 -/
@[legal_auxiliary "通用三值证据门控，范围未确认时不输出肯定或否定"] def withinScope
    (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 客户可查询的三类记录，依次对应账户信息、委托记录、交易记录。 -/
@[legal_model, legal_non_action] inductive RecordKind where
  | account | order | trade
  deriving DecidableEq

@[legal_model] def clientRecords : LegalModel (List RecordKind) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 137 "1"
        "账户信息、委托记录、交易记录"
     methods := [.literal]
     conclusion := "客户可查询的三类记录按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.account, .order, .trade]⟩

@[legal_model] def clientRecordsTerms : LegalModel.EnumerationMapping clientRecords where
  entries := [("账户信息", [.account]), ("委托记录", [.order]), ("交易记录", [.trade])]

@[legal_model] def queryAccess : LegalModel (FactStatus → FactStatus → (RecordKind → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 137 "1"
        "证券公司应当建立客户信息查询制度，确保客户能够查询其账户信息、委托记录、交易记录以及其他与接受服务或者购买产品有关的重要信息。"
     methods := [.literal]
     conclusion := "制度与三类记录、其他相关重要信息的可查询性须全部满足。其他信息按服务或产品任一关联认定。"
     scopeNote := "核验公司对特定客户的保障。各类输入表示该类全部适用信息可查，无适用信息须经确认。"
     externalFacts := ["公司与客户关系及证据一致性、制度建立、各类记录和服务相关及产品相关的其他重要信息可查性。"] },
   fun scope system access services products =>
     withinScope scope (FactStatus.all
       (system :: services :: products :: clientRecords.expected.map access))⟩

theorem broker_query_complete (s i : FactStatus) (a : RecordKind → FactStatus) (v p : FactStatus) :
    queryAccess.expected s i a v p = .established ↔
      s = .established ∧ i = .established ∧ v = .established ∧ p = .established ∧
      a .account = .established ∧ a .order = .established ∧ a .trade = .established := by
  cases s <;> simp [queryAccess, withinScope, FactStatus.all_eq_established_iff, clientRecords]

theorem broker_query_gap (i : FactStatus) (a : RecordKind → FactStatus) (v p : FactStatus) :
    queryAccess.expected .established i a v p = .negated ↔
      i = .negated ∨ v = .negated ∨ p = .negated ∨
      a .account = .negated ∨ a .order = .negated ∨ a .trade = .negated := by
  have neg (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp [queryAccess, withinScope, clientRecords, FactStatus.all, neg]

/-- 报送或提供主体，依次对应证券公司、主要股东、实际控制人。 -/
@[legal_model, legal_non_action] inductive Provider where
  | firm | major | controller
  deriving DecidableEq

@[legal_model] def providers : LegalModel (List Provider) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 138 "2"
        "证券公司及其主要股东、实际控制人"
     methods := [.literal]
     conclusion := "报送或提供主体按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.firm, .major, .controller]⟩

@[legal_model] def providersTerms : LegalModel.EnumerationMapping providers where
  entries := [("证券公司", [.firm]), ("主要股东", [.major]), ("实际控制人", [.controller])]

/-- 信息质量要求，依次对应真实、准确、完整。 -/
@[legal_model, legal_non_action] inductive Quality where
  | trueData | accurate | complete
  deriving DecidableEq

@[legal_model] def qualities : LegalModel (List Quality) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 138 "2"
        "真实、准确、完整"
     methods := [.literal]
     conclusion := "信息质量要求按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.trueData, .accurate, .complete]⟩

@[legal_model] def qualitiesTerms : LegalModel.EnumerationMapping qualities where
  entries := [("真实", [.trueData]), ("准确", [.accurate]), ("完整", [.complete])]

@[legal_model] def submissionQuality : LegalModel (FactStatus → (Provider → FactStatus) → (Quality → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 138 "2"
        "证券公司及其主要股东、实际控制人向国务院证券监督管理机构报送或者提供的信息、资料，必须真实、准确、完整。"
     methods := [.literal]
     conclusion := "任一列明身份报送或提供的资料均须同时满足三项质量要求。"
     scopeNote := "只评向监管机构实际报送或提供的资料，不判断时限。"
     externalFacts := ["报送或提供场景及证据一致性、同一主体各身份、各质量事实。"] },
   fun scope role quality =>
     let covered := (FactStatus.all (providers.expected.map fun r => (role r).not)).not
     withinScope (scope.and covered) (FactStatus.all (qualities.expected.map quality))⟩

theorem broker_submission_roles (s : FactStatus) (r : Provider → FactStatus)
    (q : Quality → FactStatus) :
    submissionQuality.expected s r q =
      if s = .established ∧ (r .firm = .established ∨ r .major = .established ∨
          r .controller = .established) then
        (q .trueData).and ((q .accurate).and (q .complete)) else .undetermined := by
  simp only [submissionQuality, providers, qualities, List.map, FactStatus.all,
    FactStatus.and_established, withinScope, FactStatus.and_eq_established_iff]
  have covered (x y z : FactStatus) :
      (x.not.and (y.not.and z.not)).not = .established ↔
        x = .established ∨ y = .established ∨ z = .established := by
    cases x <;> cases y <;> cases z <;> decide
  simp only [covered]

/-- 受托机构，依次对应会计师事务所、资产评估机构。 -/
@[legal_model, legal_non_action] inductive Expert where
  | accountant | appraiser
  deriving DecidableEq

@[legal_model] def experts : LegalModel (List Expert) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 139 "1"
        "会计师事务所、资产评估机构"
     methods := [.literal]
     conclusion := "受托机构按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.accountant, .appraiser]⟩

@[legal_model] def expertsTerms : LegalModel.EnumerationMapping experts where
  entries := [("会计师事务所", [.accountant]), ("资产评估机构", [.appraiser])]

/-- 受查事项，依次对应财务状况、内部控制状况、资产价值。 -/
@[legal_model, legal_non_action] inductive Subject where
  | finances | controls | assets
  deriving DecidableEq

@[legal_model] def subjects : LegalModel (List Subject) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 139 "1"
        "财务状况、内部控制状况、资产价值"
     methods := [.literal]
     conclusion := "受查事项按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.finances, .controls, .assets]⟩

@[legal_model] def subjectsTerms : LegalModel.EnumerationMapping subjects where
  entries := [("财务状况", [.finances]), ("内部控制状况", [.controls]), ("资产价值", [.assets])]

@[legal_model] def commissionReview : LegalModel (FactStatus → FactStatus → (Expert → FactStatus) → (Subject → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 139 "1"
        "国务院证券监督管理机构认为有必要时，可以委托会计师事务所、资产评估机构对证券公司的财务状况、内部控制状况、资产价值进行审计或者评估。"
     methods := [.literal]
     conclusion := "监管机构认为必要且事项列明时，可向列明机构委托审计或评估。"
     scopeNote := "逐一核查拟委托对象及单项内容，不认定具体执业资质或已作委托。"
     externalFacts := ["监管主体、证券公司、审计或评估场景及证据一致性，必要性判断、受托类别和事项归属。"] },
   fun scope necessary kind matter =>
     let eligible := (FactStatus.all (experts.expected.map fun k => (kind k).not)).not
     let listed := (FactStatus.all (subjects.expected.map fun m => (matter m).not)).not
     withinScope (scope.and eligible) (necessary.and listed)⟩

theorem broker_commission_scope (s n : FactStatus) (k : Expert → FactStatus)
    (m : Subject → FactStatus) :
    commissionReview.expected s n k m =
      if s = .established ∧ (k .accountant = .established ∨ k .appraiser = .established)
      then n.and ((m .finances).or ((m .controls).or (m .assets))) else .undetermined := by
  have dm (x y : FactStatus) : (x.not.and y.not).not = x.or y := by
    cases x <;> cases y <;> rfl
  have triple (x y z : FactStatus) :
      (x.not.and (y.not.and z.not)).not = x.or (y.or z) := by
    cases x <;> cases y <;> cases z <;> rfl
  simp only [commissionReview, experts, subjects, List.map, FactStatus.all,
    FactStatus.and_established, withinScope, FactStatus.and_eq_established_iff, triple, dm]
  have covered (x y : FactStatus) :
      x.or y = .established ↔ x = .established ∨ y = .established := by
    cases x <;> cases y <;> decide
  simp only [covered]

/-- 整改后的报告义务和已经触发但仍未提交的状态。 -/
@[legal_model] def correctionReport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 140 "2"
        "证券公司整改后，应当向国务院证券监督管理机构提交报告。"
     methods := [.literal]
     conclusion := "整改完成即负提交报告义务，另核该义务下是否尚未提交。"
     scopeNote := "不以验收合格作为提交前提，不从提交事实推定已验收。"
     externalFacts := ["证券公司整改场景及证据一致性、完成整改、向监管机构提交本次整改报告。"] },
   fun scope corrected filed =>
     (withinScope scope corrected, withinScope scope (corrected.and filed.not))⟩

theorem broker_report_status (s c f : FactStatus) :
    correctionReport.expected s c f =
      if s = .established then
        (c, if c = .negated ∨ f = .established then .negated
            else if c = .established ∧ f = .negated then .established else .undetermined)
      else (.undetermined, .undetermined) := by
  cases s <;> cases c <;> cases f <;> decide

/-- 验收合规项目，依次对应治理结构、合规管理、风险控制指标。 -/
@[legal_model, legal_non_action] inductive Criterion where
  | governance | compliance | risk
  deriving DecidableEq

@[legal_model] def criteria : LegalModel (List Criterion) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 140 "2"
        "治理结构、合规管理、风险控制指标"
     methods := [.literal]
     conclusion := "验收合规项目按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.governance, .compliance, .risk]⟩

@[legal_model] def criteriaTerms : LegalModel.EnumerationMapping criteria where
  entries := [("治理结构", [.governance]), ("合规管理", [.compliance]), ("风险控制指标", [.risk])]

@[legal_model] def liftDuty : LegalModel (FactStatus → FactStatus → (Criterion → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 140 "2"
        "国务院证券监督管理机构经验收，治理结构、合规管理、风险控制指标符合规定的，应当自验收完毕之日起三日内解除对其采取的前款规定的有关限制措施。"
     methods := [.literal]
     conclusion := "监管机构验收完毕且三项均合规，触发解除有关限制措施的义务。"
     scopeNote := "针对曾采取的前款有关限制措施。整改报告不能替代验收。"
     externalFacts := ["主体、措施范围及证据一致性、验收完毕、三项合规事实。"] },
   fun scope accepted meets =>
     withinScope scope (accepted.and (FactStatus.all (criteria.expected.map meets)))⟩

theorem broker_lift_trigger (s a : FactStatus) (m : Criterion → FactStatus) :
    liftDuty.expected s a m = .established ↔
      s = .established ∧ a = .established ∧ m .governance = .established ∧
      m .compliance = .established ∧ m .risk = .established := by
  cases s <;> simp [liftDuty, withinScope, FactStatus.and_eq_established_iff,
    FactStatus.all_eq_established_iff, criteria]

theorem broker_lift_blocked (a : FactStatus) (m : Criterion → FactStatus) :
    liftDuty.expected .established a m = .negated ↔
      a = .negated ∨ m .governance = .negated ∨ m .compliance = .negated ∨ m .risk = .negated := by
  simp only [liftDuty, withinScope, criteria, List.map, FactStatus.all]
  cases a <;> cases m .governance <;> cases m .compliance <;> cases m .risk <;> decide

@[legal_model] def liftTiming : LegalModel (FactStatus → FactStatus → (Criterion → FactStatus) → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 140 "2"
        "应当自验收完毕之日起三日内解除对其采取的前款规定的有关限制措施。"
     methods := [.literal]
     conclusion := "仅在解除义务触发且已知实际解除的计入日数时判断及时性，三日内含第三日。"
     supporting := [⟨liftDuty.reading.source, .relatedProvision, "解除义务的触发条件。"⟩]
     scopeNote := "从验收完毕起依法计日。同日为零。未解除、计日未核、日期矛盾均不判及时性。"
     externalFacts := ["同一解除义务的事实及从验收完毕至实际解除的法定计入日数。"] },
   fun scope accepted meets days =>
     withinScope (liftDuty.expected scope accepted meets) (match days with
       | none => .undetermined
       | some d => if d ≤ 3 then .established else .negated)⟩


/-- 已交整改报告，尚未验收。即使外部已知三项均合规，解除义务仍未触发。 -/
theorem broker_filing_before_acceptance (m : Criterion → FactStatus) :
    correctionReport.expected .established .established .established =
      (.established, .negated) ∧
    liftDuty.expected .established .negated m = .negated := by
  exact ⟨rfl, (broker_lift_blocked _ _).mpr (.inl rfl)⟩

theorem broker_lift_clock (s a : FactStatus) (m : Criterion → FactStatus) (d : Nat) :
    liftTiming.expected s a m (some d) =
      if liftDuty.expected s a m = .established then
        if 3 < d then .negated else .established
      else .undetermined := by
  by_cases h : 3 < d
  · simp [liftTiming, withinScope, h, Nat.not_le.mpr h]
  · simp [liftTiming, withinScope, h, Nat.le_of_not_gt h]

theorem broker_lift_missing (s a : FactStatus) (m : Criterion → FactStatus) :
    liftTiming.expected s a m none = .undetermined := by
  simp [liftTiming, withinScope]

theorem broker_lift_days (s a : FactStatus) (m : Criterion → FactStatus)
    (h : liftDuty.expected s a m = .established) :
    [0, 2, 3, 4].map (fun d => liftTiming.expected s a m (some d)) =
      [.established, .established, .established, .negated] := by
  simp [broker_lift_clock, h]

example : liftTiming.expected .established .established (fun _ => .established) (some 3) =
    .established := by rfl

/-- 出资瑕疵事由（按监管条件分类），依次对应虚假出资、抽逃出资。 -/
@[legal_model, legal_non_action] inductive CapitalFault where
  | falseContribution | withdrawal
  deriving DecidableEq

@[legal_model] def capitalFaults : LegalModel (List CapitalFault) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 141 "1"
        "虚假出资、抽逃出资"
     methods := [.literal]
     conclusion := "出资瑕疵事由按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.falseContribution, .withdrawal]⟩

@[legal_model] def capitalFaultsTerms : LegalModel.EnumerationMapping capitalFaults where
  entries := [("虚假出资", [.falseContribution]), ("抽逃出资", [.withdrawal])]

@[legal_model] def shareholderOrders : LegalModel (FactStatus → (CapitalFault → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 141 "1"
        "证券公司的股东有虚假出资、抽逃出资行为的，国务院证券监督管理机构应当责令其限期改正，并可责令其转让所持证券公司的股权。"
     methods := [.literal]
     conclusion := "任一行为成立，同时触发责令限期改正的义务与责令转让股权的权限。"
     scopeNote := "依次输出应当责令改正、可以责令转让。不判断实际决定或股东权利限制。"
     externalFacts := ["监管机构及证券公司股东身份、证据一致性和两项行为。"] },
   fun scope fault =>
     let trigger := withinScope scope
       (FactStatus.all (capitalFaults.expected.map fun k => (fault k).not)).not
     (trigger, trigger)⟩

theorem broker_capital_orders (s : FactStatus) (f : CapitalFault → FactStatus) :
    shareholderOrders.expected s f =
      if s = .established then
        if f .falseContribution = .established ∨ f .withdrawal = .established then
          (.established, .established)
        else if f .falseContribution = .negated ∧ f .withdrawal = .negated then
          (.negated, .negated)
        else (.undetermined, .undetermined)
      else (.undetermined, .undetermined) := by
  simp only [shareholderOrders, capitalFaults, List.map]
  cases s <;> cases f .falseContribution <;> cases f .withdrawal <;> decide

/-- 更换对象的职务，依次对应董事、监事、高级管理人员。 -/
@[legal_model, legal_non_action] inductive Office where
  | director | supervisor | senior
  deriving DecidableEq

@[legal_model] def offices : LegalModel (List Office) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 142 "1"
        "董事、监事、高级管理人员"
     methods := [.literal]
     conclusion := "更换对象的职务按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.director, .supervisor, .senior]⟩

@[legal_model] def officesTerms : LegalModel.EnumerationMapping offices where
  entries := [("董事", [.director]), ("监事", [.supervisor]), ("高级管理人员", [.senior])]

/-- 失职所致后果，依次对应重大违法违规行为、重大风险。 -/
@[legal_model, legal_non_action] inductive Consequence where
  | breach | risk
  deriving DecidableEq

@[legal_model] def consequences : LegalModel (List Consequence) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 142 "1"
        "重大违法违规行为或者重大风险"
     methods := [.literal]
     conclusion := "失职所致后果按列明词组逐项区分。"
     scopeNote := "只列本款所引范围。"
     externalFacts := ["个案归类另核。"] },
   [.breach, .risk]⟩

@[legal_model] def consequencesTerms : LegalModel.EnumerationMapping consequences where
  entries := [("重大违法违规行为", [.breach]), ("重大风险", [.risk])]

@[legal_model] def replacement : LegalModel (FactStatus → (Office → FactStatus) → FactStatus → (Consequence → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 142 "1"
        "证券公司的董事、监事、高级管理人员未能勤勉尽责，致使证券公司存在重大违法违规行为或者重大风险的，国务院证券监督管理机构可以责令证券公司予以更换。"
     methods := [.literal]
     conclusion := "列明人员未勤勉尽责并造成任一重大后果，监管机构可责令证券公司更换。"
     scopeNote := "因果输入指该行为造成相应后果。失职已否却肯定其致害时退回核实。"
     externalFacts := ["监管与公司场景、人员职务、失职及各项因果事实。"] },
   fun scope role failure caused =>
     let covered := (FactStatus.all (offices.expected.map fun k => (role k).not)).not
     let harm := (FactStatus.all (consequences.expected.map fun k => (caused k).not)).not
     if failure = .negated ∧ harm = .established then .undetermined
     else withinScope (scope.and covered) (failure.and harm)⟩

theorem broker_replacement_roles (s : FactStatus) (r : Office → FactStatus)
    (f : FactStatus) (c : Consequence → FactStatus) :
    replacement.expected s r f c =
      if s = .established ∧ (r .director = .established ∨ r .supervisor = .established ∨
          r .senior = .established) then
        if f = .negated ∧ (c .breach = .established ∨ c .risk = .established)
        then .undetermined else f.and ((c .breach).or (c .risk))
      else .undetermined := by
  have roles (x y z : FactStatus) :
      (x.not.and (y.not.and z.not)).not = .established ↔
      x = .established ∨ y = .established ∨ z = .established := by
    cases x <;> cases y <;> cases z <;> decide
  simp only [replacement, offices, consequences, List.map, FactStatus.all,
    FactStatus.and_established, withinScope, FactStatus.and_eq_established_iff, roles]
  by_cases h : s = .established ∧ (r .director = .established ∨ r .supervisor = .established ∨
      r .senior = .established) <;> simp only [h, ↓reduceIte] <;>
    cases f <;> cases c .breach <;> cases c .risk <;> decide

theorem broker_replacement_conflict (s : FactStatus) (r : Office → FactStatus)
    (c : Consequence → FactStatus) (h : c .breach = .established ∨ c .risk = .established) :
    replacement.expected s r .negated c = .undetermined := by
  simp [broker_replacement_roles, h]

/-- 无法确认主体或个案证据冲突时，条件即使明确为否也不能对该主体作结论。 -/
theorem broker_unverified_scope (s : FactStatus) (h : s ≠ .established)
    (i v p a : FactStatus) (r : RecordKind → FactStatus) (m : Criterion → FactStatus) :
    queryAccess.expected s i r v p = .undetermined ∧
    liftDuty.expected s a m = .undetermined := by
  simp [queryAccess, liftDuty, withinScope, h]

example : submissionQuality.expected .established (fun _ => .established)
    (fun q => if q = .accurate then .undetermined else .established) = .undetermined := by rfl

example : commissionReview.expected .established .established
    (fun k => if k = .appraiser then .established else .negated)
    (fun m => if m = .assets then .established else .undetermined) = .established := by rfl

example : replacement.expected .established
    (fun r => if r = .supervisor then .established else .negated)
    .established (fun k => if k = .risk then .established else .undetermined) =
      .established := by rfl

-- 逐模型锁定主引文与全部支持依据的位置。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    let refs := fun r : Interpretation.Reading LawSource.SourceText =>
      (loc r.source, r.supporting.map fun t => loc t.source)
    [clientRecords.reading,
     queryAccess.reading,
     providers.reading,
     qualities.reading,
     submissionQuality.reading,
     experts.reading,
     subjects.reading,
     commissionReview.reading,
     correctionReport.reading,
     criteria.reading,
     liftDuty.reading,
     liftTiming.reading,
     capitalFaults.reading,
     shareholderOrders.reading,
     offices.reading,
     consequences.reading,
     replacement.reading].map refs =
    [((137, "1"), []),
     ((137, "1"), []),
     ((138, "2"), []),
     ((138, "2"), []),
     ((138, "2"), []),
     ((139, "1"), []),
     ((139, "1"), []),
     ((139, "1"), []),
     ((140, "2"), []),
     ((140, "2"), []),
     ((140, "2"), []),
     ((140, "2"), [(140, "2")]),
     ((141, "1"), []),
     ((141, "1"), []),
     ((142, "1"), []),
     ((142, "1"), []),
     ((142, "1"), [])] := by rfl

end CnLaw.Semantics.Securities.FirmSupervision
