import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.FixedFine

/-!
# 《中华人民共和国动物防疫法》动物诊疗许可及机构防护责任
2021-01-22 第二次修订，2021-05-01 施行。第62至64条、第105条。
https://fgs.moa.gov.cn/flfg/202104/t20210425_6366545.htm
按同一对象同一时点核查。金额以分计，核定前不填零。未定事实不等同于否定。
-/
namespace CnLaw.Semantics.Economic.AnimalEpidemic.ClinicalPermit
open CnLaw CnLaw.Organization

/-- 规范位置所对应的审查问题。 -/
@[legal_model, legal_non_action] inductive Issue where
  | application | review | particulars | change | care | unlicensed | breach
  deriving DecidableEq

@[legal_source] def applicationText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_027", "2021-01-22", 62, "1"⟩
  quotation := "从事动物诊疗活动的机构，应当向县级以上地方人民政府农业农村主管部门申请动物诊疗许可证。受理申请的农业农村主管部门应当依照本法和《中华人民共和国行政许可法》的规定进行审查。经审查合格的，发给动物诊疗许可证；不合格的，应当通知申请人并说明理由。"

@[legal_model] def applicationClause : LegalModel (List Issue) :=
  LegalModel.literal applicationText "诊疗机构须向县级以上地方农业农村主管部门申请。"
    "只查申请及受文机关，不以已申请推定取证。" [.application]

@[legal_model] def applicationMapping : LegalModel.EnumerationMapping applicationClause :=
  applicationClause.mapSingleExplicit
    "从事动物诊疗活动的机构，应当向县级以上地方人民政府农业农村主管部门申请动物诊疗许可证" [.application]

@[norm_projection] def applicationProjection : LegalModel.EnumerationProjection applicationClause :=
  applicationMapping.statement .duty "从事动物诊疗活动的机构"
    (decode := applicationMapping.decodeExact
      "应当向县级以上地方人民政府农业农村主管部门申请动物诊疗许可证"
      "从事动物诊疗活动的机构，应当向县级以上地方人民政府农业农村主管部门申请动物诊疗许可证")
    (prerequisites := ["从事动物诊疗活动"])
    (wrongActors := ["受理申请的农业农村主管部门"])
    (paragraphRelations := [.duty, .procedure])

@[legal_source] def reviewText : LawSource.SourceText := applicationText

@[legal_model] def reviewClause : LegalModel (List Issue) :=
  LegalModel.literal reviewText "受理后依法审查，合格发证，不合格通知并说明理由。"
    "合格与否由外部审查认定。" [.review]

@[legal_model] def reviewMapping : LegalModel.EnumerationMapping reviewClause :=
  reviewClause.mapSingleExplicit
    "受理申请的农业农村主管部门应当依照本法和《中华人民共和国行政许可法》的规定进行审查。经审查合格的，发给动物诊疗许可证；不合格的，应当通知申请人并说明理由" [.review]

@[norm_projection] def reviewProjection : LegalModel.EnumerationProjection reviewClause :=
  reviewMapping.statement .procedure "受理申请的农业农村主管部门"
    (decode := reviewMapping.decodeExact
      "应当依照本法和《中华人民共和国行政许可法》的规定进行审查；经审查合格的，发给动物诊疗许可证；不合格的，应当通知申请人并说明理由"
      "受理申请的农业农村主管部门应当依照本法和《中华人民共和国行政许可法》的规定进行审查。经审查合格的，发给动物诊疗许可证；不合格的，应当通知申请人并说明理由")
    (prerequisites := ["受理申请"])
    (wrongActors := ["从事动物诊疗活动的机构"])
    (paragraphRelations := [.duty, .procedure])

@[legal_source] def particularsText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_027", "2021-01-22", 63, "1"⟩
  quotation := "动物诊疗许可证应当载明诊疗机构名称、诊疗活动范围、从业地点和法定代表人（负责人）等事项。"

@[legal_model] def particularsClause : LegalModel (List Issue) :=
  LegalModel.literal particularsText "名称、范围、地点及法定代表人或负责人均须载明。"
    "仅检验明列事项，不封闭等外事项。" [.particulars]

@[legal_model] def particularsMapping : LegalModel.EnumerationMapping particularsClause :=
  particularsClause.mapSingleExplicit
    "动物诊疗许可证应当载明诊疗机构名称、诊疗活动范围、从业地点和法定代表人（负责人）等事项" [.particulars]

@[norm_projection] def particularsProjection : LegalModel.EnumerationProjection particularsClause :=
  particularsMapping.statement .duty "动物诊疗许可证"
    (decode := particularsMapping.decodeExact
      "应当载明诊疗机构名称、诊疗活动范围、从业地点和法定代表人（负责人）等事项"
      "动物诊疗许可证应当载明诊疗机构名称、诊疗活动范围、从业地点和法定代表人（负责人）等事项")

@[legal_source] def changeText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_027", "2021-01-22", 63, "2"⟩
  quotation := "动物诊疗许可证载明事项变更的，应当申请变更或者换发动物诊疗许可证。"

@[legal_model] def changeClause : LegalModel (List Issue) :=
  LegalModel.literal changeText "载明事项变更应申请变更或换发。"
    "仅查是否两种申请均未提出，适用哪种手续另核。" [.change]

@[legal_model] def changeMapping : LegalModel.EnumerationMapping changeClause :=
  changeClause.mapSingleExplicit
    "动物诊疗许可证载明事项变更的，应当申请变更或者换发动物诊疗许可证" [.change]

@[norm_projection] def changeProjection : LegalModel.EnumerationProjection changeClause :=
  changeMapping.statement .duty "动物诊疗机构"
    (decode := changeMapping.decodeExact
      "应当申请变更或者换发动物诊疗许可证"
      "动物诊疗许可证载明事项变更的，应当申请变更或者换发动物诊疗许可证")
    (prerequisites := ["动物诊疗许可证载明事项变更"])

@[legal_source] def careText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_027", "2021-01-22", 64, "1"⟩
  quotation := "动物诊疗机构应当按照国务院农业农村主管部门的规定，做好诊疗活动中的卫生安全防护、消毒、隔离和诊疗废弃物处置等工作。"

@[legal_model] def careClause : LegalModel (List Issue) :=
  LegalModel.literal careText "机构按国务院农业农村主管部门规定落实四项明列工作。"
    "是否符合部门规定另核，等外工作不直接进入处罚。" [.care]

@[legal_model] def careMapping : LegalModel.EnumerationMapping careClause :=
  careClause.mapSingleExplicit
    "动物诊疗机构应当按照国务院农业农村主管部门的规定，做好诊疗活动中的卫生安全防护、消毒、隔离和诊疗废弃物处置等工作" [.care]

@[norm_projection] def careProjection : LegalModel.EnumerationProjection careClause :=
  careMapping.statement .duty "动物诊疗机构"
    (decode := careMapping.decodeExact
      "应当按照国务院农业农村主管部门的规定，做好诊疗活动中的卫生安全防护、消毒、隔离和诊疗废弃物处置等工作"
      "动物诊疗机构应当按照国务院农业农村主管部门的规定，做好诊疗活动中的卫生安全防护、消毒、隔离和诊疗废弃物处置等工作")

@[legal_source] def unlicensedText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_027", "2021-01-22", 105, "1"⟩
  quotation := "违反本法规定，未取得动物诊疗许可证从事动物诊疗活动的，由县级以上地方人民政府农业农村主管部门责令停止诊疗活动，没收违法所得，并处违法所得一倍以上三倍以下罚款；违法所得不足三万元的，并处三千元以上三万元以下罚款。"

@[legal_model] def unlicensedClause : LegalModel (List Issue) :=
  LegalModel.literal unlicensedText "无证诊疗责令停止、没收违法所得并分档罚款。"
    "不推算违法所得，不裁定减免。" [.unlicensed]

@[legal_model] def unlicensedMapping : LegalModel.EnumerationMapping unlicensedClause :=
  unlicensedClause.mapSingleExplicit
    "违反本法规定，未取得动物诊疗许可证从事动物诊疗活动的，由县级以上地方人民政府农业农村主管部门责令停止诊疗活动，没收违法所得，并处违法所得一倍以上三倍以下罚款；违法所得不足三万元的，并处三千元以上三万元以下罚款" [.unlicensed]

@[norm_projection] def unlicensedProjection : LegalModel.EnumerationProjection unlicensedClause :=
  unlicensedMapping.statement .penalty "违反本法规定，未取得动物诊疗许可证从事动物诊疗活动的违法行为人"
    (decode := unlicensedMapping.decodeExact
      "责令停止诊疗活动，没收违法所得，并处罚款"
      "违反本法规定，未取得动物诊疗许可证从事动物诊疗活动的，由县级以上地方人民政府农业农村主管部门责令停止诊疗活动，没收违法所得，并处违法所得一倍以上三倍以下罚款；违法所得不足三万元的，并处三千元以上三万元以下罚款")
    (prerequisites := ["未取得动物诊疗许可证从事动物诊疗活动"])
    (territorialScope := some "县级以上地方人民政府农业农村主管部门")
    (quantityConstraint := some "违法所得一倍以上三倍以下罚款；违法所得不足三万元的，并处三千元以上三万元以下罚款")

@[legal_source] def breachText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_027", "2021-01-22", 105, "2"⟩
  quotation := "动物诊疗机构违反本法规定，未按照规定实施卫生安全防护、消毒、隔离和处置诊疗废弃物的，由县级以上地方人民政府农业农村主管部门责令改正，处一千元以上一万元以下罚款；造成动物疫病扩散的，处一万元以上五万元以下罚款；情节严重的，吊销动物诊疗许可证。"

@[legal_model] def breachClause : LegalModel (List Issue) :=
  LegalModel.literal breachText "责令改正，扩散改变罚档，严重触发吊证。"
    "是否构成本款违法、扩散因果及严重性均须独立认定。" [.breach]

@[legal_model] def breachMapping : LegalModel.EnumerationMapping breachClause :=
  breachClause.mapSingleExplicit
    "动物诊疗机构违反本法规定，未按照规定实施卫生安全防护、消毒、隔离和处置诊疗废弃物的，由县级以上地方人民政府农业农村主管部门责令改正，处一千元以上一万元以下罚款；造成动物疫病扩散的，处一万元以上五万元以下罚款；情节严重的，吊销动物诊疗许可证" [.breach]

@[norm_projection] def breachProjection : LegalModel.EnumerationProjection breachClause :=
  breachMapping.statement .penalty "违反本法规定，未按照规定实施卫生安全防护、消毒、隔离和处置诊疗废弃物的动物诊疗机构"
    (decode := breachMapping.decodeExact
      "责令改正，处罚款；造成动物疫病扩散的，处罚款；情节严重的，吊销动物诊疗许可证"
      "动物诊疗机构违反本法规定，未按照规定实施卫生安全防护、消毒、隔离和处置诊疗废弃物的，由县级以上地方人民政府农业农村主管部门责令改正，处一千元以上一万元以下罚款；造成动物疫病扩散的，处一万元以上五万元以下罚款；情节严重的，吊销动物诊疗许可证")
    (prerequisites := ["未按照规定实施卫生安全防护、消毒、隔离和处置诊疗废弃物"])
    (territorialScope := some "县级以上地方人民政府农业农村主管部门")
    (quantityConstraint := some "一千元以上一万元以下罚款；造成动物疫病扩散的，处一万元以上五万元以下罚款")


/-- 第62条，诊疗事实、提出申请及受文机关适格。输出为申请义务未履行。 -/
@[legal_model] def missingApplication : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal applicationText "已从事诊疗且未向指定机关申请时，申请义务未履行。"
    "仅核机构申请环节。" fun active filed proper => active.and (filed.and proper).not

@[legal_model, legal_non_action] inductive ReviewResult where
  | notAccepted | reviewPending | issueDue | noticeAndReasonsDue | acceptanceUnknown
  deriving DecidableEq

/-- 受理机关按本法和行政许可法审查。受理事实与合格结论分别输入。 -/
@[legal_model] def reviewDue : LegalModel (FactStatus → FactStatus → ReviewResult) :=
  LegalModel.literal reviewText "受理触发审查，两种审查结果导出不同义务。"
    "待审不作不合格，发证义务不证明已经取证。" fun accepted passed =>
      match accepted, passed with
      | .negated, _ => .notAccepted
      | .undetermined, _ => .acceptanceUnknown
      | .established, .established => .issueDue
      | .established, .negated => .noticeAndReasonsDue
      | .established, .undetermined => .reviewPending

/-- 受理是否成立、审查进度与两种结论分别定位到原文。待核是证据状态。 -/
@[legal_model] def reviewResults : LegalModel (List ReviewResult) :=
  LegalModel.literal reviewText "按受理、审查和处理结果区分五种路径。"
    "列出各路径的可达输出，未受理仅排除本款受理后的审查路径。"
    [reviewDue.expected .negated .undetermined, reviewDue.expected .undetermined .undetermined,
     reviewDue.expected .established .undetermined, reviewDue.expected .established .established,
     reviewDue.expected .established .negated]

@[legal_model] def reviewResultMapping : LegalModel.EnumerationMapping reviewResults :=
  { entries := [("受理申请的农业农村主管部门", [.notAccepted, .acceptanceUnknown]),
                ("进行审查", [.reviewPending]),
                ("经审查合格的，发给动物诊疗许可证", [.issueDue]),
                ("不合格的，应当通知申请人并说明理由", [.noticeAndReasonsDue])] }

theorem review_routes (a p : FactStatus) :
    (reviewDue.expected a p = .issueDue ↔ a = .established ∧ p = .established) ∧
    (reviewDue.expected a p = .noticeAndReasonsDue ↔ a = .established ∧ p = .negated) ∧
    (reviewDue.expected a p = .reviewPending ↔ a = .established ∧ p = .undetermined) ∧
    (reviewDue.expected a p = .notAccepted ↔ a = .negated) ∧
    (reviewDue.expected a p = .acceptanceUnknown ↔ a = .undetermined) := by
  cases a <;> cases p <;> decide

theorem application_outcomes (a f d : FactStatus) :
    (missingApplication.expected a f d = .established ↔
      a = .established ∧ (f = .negated ∨ d = .negated)) ∧
    (missingApplication.expected a f d = .negated ↔
      a = .negated ∨ (f = .established ∧ d = .established)) := by
  cases a <;> cases f <;> cases d <;> decide

/-- 第63条，名称、范围、从业地点及法定代表人（负责人）四项。 -/
@[legal_model] def printed : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal particularsText "四类明列事项均载明才通过明列项检查。"
    "代表人或负责人按适用身份核验，等外事项另查。" fun name scope site representative =>
      FactStatus.all [name, scope, site, representative]

/-- 变更事实涵盖全部载明事项，包括明列四项之外的载明事项。 -/
@[legal_model] def missedUpdate : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal changeText "检查载明事项变更后是否既未申请变更也未申请换发。"
    "有申请仅排除全未申请，不能据此判断路径合规或旧证效力。" fun changed amendment replacement =>
      changed.and (amendment.or replacement).not

theorem change_alternatives (c a r : FactStatus) :
    (missedUpdate.expected c a r = .established ↔
      c = .established ∧ a = .negated ∧ r = .negated) ∧
    (missedUpdate.expected c a r = .negated ↔
      c = .negated ∨ a = .established ∨ r = .established) := by
  cases c <;> cases a <;> cases r <;> decide

/-- 第64条各项均按国务院农业农村主管部门规定评估。 -/
@[legal_model] def safeguards : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal careText "防护、消毒、隔离及诊疗废弃物处置分别检查。"
    "输出限明列义务，不自动认定处罚要件。" fun protection disinfection isolation disposal =>
      FactStatus.all [protection, disinfection, isolation, disposal]

theorem printed_complete (n s l r : FactStatus) :
    (printed.expected n s l r = .established ↔
      n = .established ∧ s = .established ∧ l = .established ∧ r = .established) ∧
    (printed.expected n s l r = .negated ↔
      n = .negated ∨ s = .negated ∨ l = .negated ∨ r = .negated) := by
  cases n <;> cases s <;> cases l <;> cases r <;> decide

theorem safeguard_gap (p d i w : FactStatus) :
    (safeguards.expected p d i w = .negated ↔
      p = .negated ∨ d = .negated ∨ i = .negated ∨ w = .negated) ∧
    (safeguards.expected p d i w = .established ↔
      p = .established ∧ d = .established ∧ i = .established ∧ w = .established) := by
  cases p <;> cases d <;> cases i <;> cases w <;> decide

/-- 第105条第1款。对依法应取证的诊疗活动核查实际取证，不能仅凭旧证认定。
  outside 仅排除本款直接无证路径，规章转引另核。无证诊疗已定而所得未知仍须停止、没收并罚。 -/
@[legal_model, legal_non_action] inductive PermitOrder where
  | outside | unresolved | stopConfiscateFinePending
  | stopConfiscateFine (lowerFen upperFen : Nat)
  deriving DecidableEq

@[legal_model] def permitOrder : LegalModel
    (FactStatus → FactStatus → Option Nat → PermitOrder) :=
  LegalModel.literal unlicensedText "无证诊疗责令停止、没收违法所得并罚款，不足三万元优先适用固定档。"
    "县级以上地方农业农村主管部门的一般处罚。已核违法所得按分输入。" fun active obtained gain =>
      match active.and obtained.not with
      | .negated => .outside
      | .undetermined => .unresolved
      | .established =>
        match gain with
        | none => .stopConfiscateFinePending
        | some g => if g < 3000000 then .stopConfiscateFine 300000 3000000
                    else .stopConfiscateFine g (3 * g)

/-- 以同一诊疗活动的取证状态区分适用性，再按所得是否核定及三万元界点取样。 -/
@[legal_model] def permitOrders : LegalModel (List PermitOrder) :=
  LegalModel.literal unlicensedText "无证诊疗一经确认即触发三项后果，所得决定罚款档次。"
    "前两项检查适用门槛，两档分别取三万元和少一分的实例，完整区间由 permitOrder 计算。"
    [permitOrder.expected .established .established none,
     permitOrder.expected .established .undetermined none,
     permitOrder.expected .established .negated none,
     permitOrder.expected .established .negated (some 3000000),
     permitOrder.expected .established .negated (some 2999999)]

@[legal_model] def permitOrderMapping : LegalModel.EnumerationMapping permitOrders :=
  { entries := [("未取得动物诊疗许可证从事动物诊疗活动", [.outside, .unresolved]),
                ("责令停止诊疗活动，没收违法所得，并处违法所得一倍以上三倍以下罚款", [.stopConfiscateFinePending]),
                ("违法所得一倍以上三倍以下罚款", [.stopConfiscateFine 3000000 9000000]),
                ("违法所得不足三万元的，并处三千元以上三万元以下罚款",
                  [.stopConfiscateFine 300000 3000000])] }

/-- 查询具体罚款是否为本款可选数额，未核所得时不选择档次。 -/
@[legal_model] def permitFine : LegalModel (PermitOrder → Nat → FactStatus) :=
  LegalModel.literal unlicensedText "已核罚档两端均包含，未核所得时两档均不容许低于三千元。"
    "仅评估本款一般罚款，输入取自 permitOrder。" fun order proposal =>
      match order with
      | .outside => .negated
      | .unresolved => .undetermined
      | .stopConfiscateFinePending =>
        if proposal < 300000 then .negated else .undetermined
      | .stopConfiscateFine lo hi => FactStatus.ofBool (decide (lo ≤ proposal ∧ proposal ≤ hi))

theorem order_gate (a o : FactStatus) (g : Option Nat) :
    (permitOrder.expected a o g = .outside ↔ a = .negated ∨ o = .established) ∧
    (permitOrder.expected a o g = .unresolved ↔
      (a = .undetermined ∧ o ≠ .established) ∨ (a ≠ .negated ∧ o = .undetermined)) := by
  cases a <;> cases o <;> cases g <;> simp [permitOrder, LegalModel.literal,
    FactStatus.and, FactStatus.not] <;> split <;> simp

/-- 对任意所得状态和拟罚金额，直接无证路径被排除或尚待核实的结论传至金额查询。 -/
theorem permit_fine_gate_status (a o : FactStatus) (g : Option Nat) (n : Nat) :
    ((a = .negated ∨ o = .established) →
      permitFine.expected (permitOrder.expected a o g) n = .negated) ∧
    (((a = .undetermined ∧ o ≠ .established) ∨ (a ≠ .negated ∧ o = .undetermined)) →
      permitFine.expected (permitOrder.expected a o g) n = .undetermined) := by
  constructor
  · intro h
    rw [(order_gate a o g).1.mpr h]
    rfl
  · intro h
    rw [(order_gate a o g).2.mpr h]
    rfl

/-- 无证诊疗和所得均已核定时，每一拟罚金额都能判定。 -/
theorem known_gain (g n : Nat) :
    permitFine.expected (permitOrder.expected .established .negated (some g)) n =
      if (g < 3000000 ∧ 300000 ≤ n ∧ n ≤ 3000000) ∨
         (3000000 ≤ g ∧ g ≤ n ∧ n ≤ 3 * g) then .established else .negated := by
  by_cases h : g < 3000000 <;>
    simp [permitOrder, permitFine, LegalModel.literal, FactStatus.and, FactStatus.not, h] <;>
    split <;> simp [FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff] <;> omega

theorem fine_exact (g n : Nat) :
    permitFine.expected (permitOrder.expected .established .negated (some g)) n = .established ↔
      (g < 3000000 ∧ 300000 ≤ n ∧ n ≤ 3000000) ∨
      (3000000 ≤ g ∧ g ≤ n ∧ n ≤ 3 * g) := by
  rw [known_gain]
  split <;> simp_all

theorem unknown_gain (n : Nat) :
    permitFine.expected (permitOrder.expected .established .negated none) n =
      if n < 300000 then .negated else .undetermined := by rfl

theorem one_fen_switch :
    permitOrder.expected .established .negated (some 2999999) = .stopConfiscateFine 300000 3000000 ∧
    permitOrder.expected .established .negated (some 3000000) = .stopConfiscateFine 3000000 9000000 ∧
    permitOrder.expected .established .negated (some 3000001) = .stopConfiscateFine 3000001 9000003 ∧
    permitFine.expected (permitOrder.expected .established .negated (some 0)) 300000 = .established ∧
    permitFine.expected (permitOrder.expected .established .negated (some 3000000)) 2999999 = .negated ∧
    permitFine.expected (permitOrder.expected .established .negated (some 3000001)) 9000004 = .negated := by
  decide

/-- 同一申请、同一审查结果，实际取证事实独立改变第105条路径。 -/
theorem approval_is_not_receipt (g : Nat) :
    missingApplication.expected .established .established .established = .negated ∧
    reviewDue.expected .established .established = .issueDue ∧
    permitOrder.expected .established .undetermined (some g) = .unresolved ∧
    permitOrder.expected .established .established (some g) = .outside ∧
    permitOrder.expected .established .negated (some g) ≠ .outside := by
  refine ⟨rfl, rfl, rfl, rfl, ?_⟩
  simp [permitOrder, LegalModel.literal, FactStatus.and, FactStatus.not]
  split <;> simp

/-- 第105条第2款。输入为本款违法认定、因果性扩散、严重程度、拟罚金额（分）。
输出分别为责令改正、拟罚属于本款范围、吊证。扩散待核时保留两档共同结论。 -/
@[legal_model] def hygieneOrder : LegalModel
    (FactStatus → FactStatus → FactStatus → Nat → FactStatus × FactStatus × FactStatus) :=
  LegalModel.literal breachText "违法即责令改正，造成扩散改用高档，情节严重另触发吊证。"
    "针对动物诊疗机构。吊证仅指法定触发，执行对象及处罚竞合另核。"
    (fun violation spread serious n =>
      let low := FixedFine.accepts (.band false 1000 10000) n
      let high := FixedFine.accepts (.band false 10000 50000) n
      let fits := match spread with
        | .established => FactStatus.ofBool high
        | .negated => FactStatus.ofBool low
        | .undetermined => if low = high then FactStatus.ofBool low else .undetermined
      (violation, violation.and fits, violation.and serious))
    (methods := [.literal, .systematic])
    (supporting := [⟨careText, .relatedProvision, "第64条列出防护等义务，是否构成本款违法另核。"⟩])

theorem revocation_gate (v s t : FactStatus) (n : Nat) :
    (hygieneOrder.expected v s t n).1 = v ∧
    ((hygieneOrder.expected v s t n).2.2 = .established ↔
      v = .established ∧ t = .established) ∧
    ((hygieneOrder.expected v s t n).2.2 = .negated ↔
      v = .negated ∨ t = .negated) := by
  simp only [hygieneOrder, LegalModel.literal]
  cases v <;> cases t <;> decide

theorem spread_unknown (n : Nat) (t : FactStatus) :
    (hygieneOrder.expected .established .undetermined t n).2.1 =
      if n = 1000000 then .established
      else if n < 100000 ∨ 5000000 < n then .negated else .undetermined := by
  have low := FixedFine.accepts_band false 1000 10000 n
  have high := FixedFine.accepts_band false 10000 50000 n
  simp at low high
  simp only [hygieneOrder, LegalModel.literal]
  cases l : FixedFine.accepts (.band false 1000 10000) n <;>
    cases h : FixedFine.accepts (.band false 10000 50000) n <;>
    simp [l, h, FactStatus.and, FactStatus.ofBool] at * <;> (repeat' split) <;> first | rfl | omega

/-- 对违法认定的全部三态，罚款须同时符合适用门槛与相应罚档。 -/
theorem hygiene_fine_gate (v s t : FactStatus) (n : Nat) :
    (hygieneOrder.expected v s t n).2.1 =
      v.and (if s = .established then
               if 1000000 ≤ n ∧ n ≤ 5000000 then .established else .negated
             else if s = .negated then
               if 100000 ≤ n ∧ n ≤ 1000000 then .established else .negated
             else if n = 1000000 then .established
             else if n < 100000 ∨ 5000000 < n then .negated else .undetermined) := by
  have band (a b : Nat) :
      FactStatus.ofBool (FixedFine.accepts (.band false a b) n) =
        if max 1 (a * 100) ≤ n ∧ n ≤ b * 100 then .established else .negated := by
    split <;> simp [FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff,
      ← Bool.not_eq_true, FixedFine.accepts_band, *]
  have identity (x : FactStatus) : FactStatus.established.and x = x := by cases x <;> rfl
  cases s with
  | undetermined =>
    rw [← spread_unknown n t]
    simp [hygieneOrder, LegalModel.literal, identity]
  | _ => simp [hygieneOrder, LegalModel.literal, band]

theorem hygiene_bands (n : Nat) (t : FactStatus) :
    ((hygieneOrder.expected .established .negated t n).2.1 = .established ↔
      100000 ≤ n ∧ n ≤ 1000000) ∧
    ((hygieneOrder.expected .established .established t n).2.1 = .established ↔
      1000000 ≤ n ∧ n ≤ 5000000) := by
  simp [hygiene_fine_gate, FactStatus.and] <;> (repeat' split) <;> simp_all

theorem separate_consequences :
    safeguards.expected .established .established .established .negated = .negated ∧
    hygieneOrder.expected .undetermined .established .established 5000000 =
      (.undetermined, .undetermined, .undetermined) ∧
    hygieneOrder.expected .established .negated .established 100000 =
      (.established, .established, .established) ∧
    hygieneOrder.expected .established .established .negated 100000 =
      (.established, .negated, .negated) ∧
    hygieneOrder.expected .established .undetermined .negated 1000000 =
      (.established, .established, .negated) := by decide

/-- 金额未知时的待定有实际见证。对任一不低于三千元的方案，存在能接受和不能接受的所得。 -/
theorem gain_alternatives (n : Nat) (h : 300000 ≤ n) :
    (∃ g, permitFine.expected (permitOrder.expected .established .negated (some g)) n = .established) ∧
    (∃ g, permitFine.expected (permitOrder.expected .established .negated (some g)) n = .negated) := by
  constructor
  · refine ⟨n, (fine_exact n n).2 ?_⟩
    omega
  · refine ⟨3000000 + n, ?_⟩
    rw [known_gain]
    split <;> first | rfl | omega

/-- 变更后两种申请均未提出与本次诊疗未取证须分别认定。 -/
theorem update_not_loss (gain : Option Nat) :
    missedUpdate.expected .established .negated .negated = .established ∧
    missedUpdate.expected .established .undetermined .established = .negated ∧
    missedUpdate.expected .established .undetermined .negated = .undetermined ∧
    permitOrder.expected .established .established gain = .outside ∧
    permitOrder.expected .established .undetermined gain = .unresolved := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

end CnLaw.Semantics.Economic.AnimalEpidemic.ClinicalPermit
