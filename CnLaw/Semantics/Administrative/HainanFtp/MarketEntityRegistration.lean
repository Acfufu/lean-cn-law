import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.CivilCommercial.Company.Formation
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation
/-!
# 《海南自由贸易港市场主体登记管理条例》登记确认、信用监管与罚则阶梯
- **正式法名**：《海南自由贸易港市场主体登记管理条例》（海南自由贸易港法规，待登记键 `hainan_ftp_market_entity_reg_2024`）
- **法源版本**：2023年11月24日海南省第七届人民代表大会常务委员会第七次会议通过，海南省人民代表大会常务委员会公告第23号公布，自2024年5月1日起施行（第41条同时废止2018年12月26日通过的《中国（海南）自由贸易试验区商事登记管理条例》）
- **核心规则**：
  1. 第2、19、20条规定登记确认制、前置审批与后置许可分流、当场登记及三个工作日办理期限、经批准延长三个工作日（合计不超过六个工作日）；第10、22、23条规定公示二十个工作日、变更三十日、农民专业合作社成员变更法定九十日、名称变更十五日；
  2. 第28–33条：出资认缴与 CompanyFormation 章程到期差额模型桥接；经营异常名录五类有限情形、直接责任人再次申请限制、满三年未履责转列严重违法失信名单；满一年并整改的信用修复（三十日公告期、届满次日起三十日内申请、查实之日起三个工作日内决定、异议成立终止）；虚假登记撤销或吊销后直接责任人与受委托主体三年禁业；
  3. 第35–39条：虚假登记 5万–20万元 / 情节严重 20万–100万元并吊销营业执照、单位直接责任人 5千–5万元；未按规定公示 可以处 1万–5万元 / 情节严重 5万–20万元；阻挠检查 5千–5万元并衔接治安管理处罚；托管机构与受委托主体 1万–10万元；
  4. 第35条“依法吊销营业执照”与《行政处罚法》第12条第1款禁止地方性法规设定吊销营业执照的释义分歧（`DisagreeOn`），以及备案审查、地方规章罚款设定与《立法法》第84条第3款自贸港法规授权边界桥接。
- **计算口径**：金额统一为人民币整数分（`Nat`）；“以上/以下”含本数；“年”“月”期限以法条原文单位直接建模，不折算为固定日数；工作日与自然日显式区分。
-/
namespace CnLaw.Semantics.Administrative.HainanFtp.MarketEntityRegistration
open CnLaw CnLaw.LawSource CnLaw.Interpretation
open CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
/-! ## 一、法源定位与辅助结果类型 -/
@[legal_auxiliary "地方性法规《海南自由贸易港市场主体登记管理条例》（2024-05-01施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_market_entity_reg_2024" "海南自由贸易港市场主体登记管理条例", "2024-05-01", .ordinary article, paragraph⟩
@[legal_auxiliary "结构化行政处罚裁量结果表示类型，非有限法条枚举"]
structure SanctionBand where
  minFineFen : Nat
  maxFineFen : Nat
  discretionary : Bool
  confiscateIllegalGains : Bool
  orderRectify : Bool
  revokeBusinessLicense : Bool
  deriving DecidableEq, Repr
@[legal_auxiliary "第35条单位违法时主罚与直接责任人罚并列表示结构，非独立法定枚举"]
structure FalseRegistrationSanction where
  main : SanctionBand
  responsibleMinFineFen : Nat
  responsibleMaxFineFen : Nat
  deriving DecidableEq, Repr
/-! ## 二、第2、19、20条：登记确认制、许可分流与办理时限 -/
@[legal_model] def confirmationRegistrationValid (withinAuthority lawfulProcedure : Bool) : Bool :=
  withinAuthority && lawfulProcedure
@[legal_model] def confirmationRegistrationValidModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 2 "2", "海南自由贸易港实行市场主体登记确认制。登记机关依据法定的权限和程序，对市场主体的主体资格和登记事项予以确认并公示。"⟩, methods := [.literal]
     conclusion := "登记确认制以登记机关在法定权限与法定程序内对主体资格和登记事项予以确认并公示为要件。", scopeNote := "权限与程序的具体核定属外部事实；本模型仅刻画两者合取关系。" },
   confirmationRegistrationValid⟩
theorem confirmation_registration_iff (a p : Bool) : confirmationRegistrationValid a p = true ↔ a = true ∧ p = true := by
  cases a <;> cases p <;> simp [confirmationRegistrationValid]
@[legal_model, legal_non_action] inductive PermitStage where
  | preApproval
  | postLicense
  deriving DecidableEq, Repr
@[legal_model] def permitStages : List PermitStage := [.preApproval, .postLicense]
@[legal_model] def permitStagesBinding : LegalModel (List PermitStage) :=
  ⟨{ source := ⟨hainanProvision 19 "1", "申请登记、备案事项前需要审批的，在办理登记、备案时，未提交有关批准文件或者许可证书的，不予登记、备案。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 19 "2", "申请登记、备案事项需要办理后置许可的，登记机关应当一并告知申请人。"⟩, .relatedProvision, "第2款区分后置许可并课予一并告知义务。"⟩]
     conclusion := "第19条按许可发生在登记备案前或后，分流为前置审批与后置许可两类。", scopeNote := "仅区分许可时序，具体经营项目是否属于许可事项另行核定。" },
   permitStages⟩
@[legal_model] def permitStagesMapping : LegalModel.EnumerationMapping permitStagesBinding :=
  { entries := [("需要审批的", [.preApproval]), ("办理后置许可", [.postLicense])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def art19PermitHandling (stage : PermitStage) (approvalSubmitted : Bool) : Bool :=
  match stage with
  | .preApproval => approvalSubmitted
  | .postLicense => true
@[legal_model] def art19PermitHandlingModel : LegalModel (PermitStage → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 19 "1", "申请登记、备案事项前需要审批的，在办理登记、备案时，未提交有关批准文件或者许可证书的，不予登记、备案。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 19 "2", "申请登记、备案事项需要办理后置许可的，登记机关应当一并告知申请人。"⟩, .relatedProvision, "后置许可在登记后办理，不阻断登记办理。"⟩]
     conclusion := "前置审批未提交批准文件或许可证书的不予登记（false）；已提交的可登记；后置许可事项依法办理登记并一并告知（true）。", scopeNote := "后置许可的一并告知义务为程序性要求，本模型以办理结果为 true 表示。"
     externalFacts := ["事项是否属于前置审批或后置许可；批准文件或许可证书是否提交。"] },
   art19PermitHandling⟩
theorem art19_permit_stage_routing :
    art19PermitHandling .preApproval false = false ∧
    art19PermitHandling .preApproval true = true ∧
    art19PermitHandling .postLicense false = true := by
  exact ⟨rfl, rfl, rfl⟩
@[legal_model, legal_non_action] inductive RegistrationDecisionTiming where
  | onTheSpot
  | withinThreeWorkingDays
  | extendedByThreeWorkingDays
  deriving DecidableEq, Repr
@[legal_model] def decisionTimings : List RegistrationDecisionTiming :=
  [.onTheSpot, .withinThreeWorkingDays, .extendedByThreeWorkingDays]
@[legal_model] def decisionTimingsBinding : LegalModel (List RegistrationDecisionTiming) :=
  ⟨{ source := ⟨hainanProvision 20 "2", "对申请材料齐全、符合法定形式的予以确认并当场登记。不能当场登记的，应当在三个工作日内予以登记；情形复杂的，经登记机关负责人批准，可以延长三个工作日。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 20 "3", "申请材料不齐全或者不符合法定形式的，登记机关应当一次性告知申请人需要补正的材料。"⟩, .relatedProvision, "材料不全或不符合法定形式时一次性告知补正，不进入登记办理期限。"⟩]
     conclusion := "第20条第2款设当场登记、三个工作日、经负责人批准延长三个工作日三级办理时限。", scopeNote := "情形复杂与负责人批准为延长要件；工作日按法定工作日口径另行核定。" },
   decisionTimings⟩
@[legal_model] def decisionTimingsMapping : LegalModel.EnumerationMapping decisionTimingsBinding :=
  { entries :=
      [("当场登记", [.onTheSpot]),
       ("不能当场登记", [.withinThreeWorkingDays]),
       ("延长三个工作日", [.extendedByThreeWorkingDays])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def decisionTimingWorkingDays : RegistrationDecisionTiming → Nat
  | .onTheSpot => 0
  | .withinThreeWorkingDays => 3
  | .extendedByThreeWorkingDays => 6
@[legal_model] def decisionTimingWorkingDaysModel : LegalModel (RegistrationDecisionTiming → Nat) :=
  ⟨{ source := ⟨hainanProvision 20 "2", "不能当场登记的，应当在三个工作日内予以登记；情形复杂的，经登记机关负责人批准，可以延长三个工作日。"⟩, methods := [.literal]
     conclusion := "当场登记为 0 个工作日；一般办理 3 个工作日；经批准延长 3 个工作日后合计上限为 6 个工作日。", scopeNote := "单位均为工作日；未获负责人批准的复杂情形不产生延长。" },
   decisionTimingWorkingDays⟩
theorem decision_timing_bounds :
    decisionTimingWorkingDays .onTheSpot = 0 ∧
    decisionTimingWorkingDays .withinThreeWorkingDays = 3 ∧
    decisionTimingWorkingDays .extendedByThreeWorkingDays = 6 ∧
    ∀ t, decisionTimingWorkingDays t ≤ 6 := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  intro t
  cases t <;> decide
/-! ## 三、第10、22、23条：公示、变更、合作社成员备案与名称变更期限 -/
@[legal_auxiliary "法定期限类别标签，非独立法定行为枚举"]
inductive DeadlineUnit where
  | workingDays
  | calendarDays
  deriving DecidableEq, Repr
@[legal_auxiliary "登记管理期限事项分类标签，非独立法定行为枚举"]
inductive RegistrationDeadlineKind where
  | publicityOfManagementAndLink
  | changeRegistration
  | cooperativeMemberChange
  | nameChangeAfterOrder
  deriving DecidableEq, Repr
@[legal_model] def statutoryDeadline : RegistrationDeadlineKind → Nat × DeadlineUnit
  | .publicityOfManagementAndLink => (20, .workingDays)
  | .changeRegistration => (30, .calendarDays)
  | .cooperativeMemberChange => (90, .calendarDays)
  | .nameChangeAfterOrder => (15, .calendarDays)
@[legal_model] def statutoryDeadlineModel :
    LegalModel (RegistrationDeadlineKind → Nat × DeadlineUnit) :=
  ⟨{ source := ⟨hainanProvision 10 "1", "市场主体应当在设立时或者下列事项变动之日起二十个工作日内通过国家企业信用信息公示系统（海南）向社会公示：（一）公司董事、监事、高级管理人员；（二）市场主体登记联络员；（三）外商投资企业法律文件送达接受人；（四）经营范围中的一般经营项目。"⟩, methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 22 "1", "市场主体变更登记、备案事项，应当自作出变更决议、决定或者法定变更事项发生之日起三十日内向登记机关申请。农民专业合作社（联合社）成员发生变更的，应当自本会计年度终了之日起九十日内向登记机关办理备案。"⟩, .relatedProvision, "第22条规定变更登记三十日与农民专业合作社成员变更备案九十日。"⟩,
        ⟨⟨hainanProvision 23 "1", "人民法院或者县级以上人民政府市场监督管理部门认定市场主体名称应当停止使用的，市场主体应当自收到人民法院生效的法律文书或者县级以上人民政府市场监督管理部门处理决定之日起十五日内办理名称变更登记；名称变更前，以统一社会信用代码代替其名称。"⟩, .relatedProvision, "第23条规定名称变更登记十五日。"⟩]
     conclusion := "第10条公示期二十个工作日；第22条变更登记三十日、合作社成员变更备案法条明定九十日；第23条名称变更登记十五日。", scopeNote := "期限单位显式区分工作日与自然日；九十日与三十日、十五日均为法定自然日数，按原文数值直接建模。" },
   statutoryDeadline⟩
theorem statutory_deadline_exact_values :
    statutoryDeadline .publicityOfManagementAndLink = (20, .workingDays) ∧
    statutoryDeadline .changeRegistration = (30, .calendarDays) ∧
    statutoryDeadline .cooperativeMemberChange = (90, .calendarDays) ∧
    statutoryDeadline .nameChangeAfterOrder = (15, .calendarDays) := by
  exact ⟨rfl, rfl, rfl, rfl⟩
/-! ## 四、第29–33条：经营异常名录、严重违法失信与信用修复 -/
@[legal_model, legal_non_action] inductive AbnormalListGround where
  | annualReportDefault
  | concealOrFalsify
  | unreachableAddress
  | refuseCapitalRectify
  | nameChangeMissed
  deriving DecidableEq, Repr
@[legal_model] def abnormalListGrounds : List AbnormalListGround :=
  [.annualReportDefault, .concealOrFalsify, .unreachableAddress, .refuseCapitalRectify, .nameChangeMissed]
@[legal_model] def abnormalListGroundsBinding : LegalModel (List AbnormalListGround) :=
  ⟨{ source := ⟨hainanProvision 29 "1", "县级以上人民政府市场监督管理部门应当将有下列情形之一的市场主体列入经营异常名录，并在国家企业信用信息公示系统（海南）上予以公示：（一）未按照规定期限公示年度报告或者未按照规定公示有关信息的；（二）公示信息隐瞒真实情况、弄虚作假的；（三）通过登记的住所或者经营场所无法联系、地址不存在或者违反法律、法规禁止性规定的；（四）对于公司出资期限、出资额明显异常，经市场监督管理部门责令限期改正而拒不改正的；（五）自收到人民法院生效的法律文书或者县级以上人民政府市场监督管理部门处理决定之日起十五日内，未办理名称变更登记的；（六）法律法规规定的其他情形。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 29 "2", "因前款第一、二、三、四项规定情形被列入经营异常名录的市场主体，在完成整改并移出经营异常名录前，其直接责任人不得再次申请市场主体登记。"⟩, .relatedProvision, "第2款仅对第1款第1至4项设置直接责任人再次申请限制，第5项不在其列。"⟩]
     conclusion := "第29条第1款第1至5项列举五类经营异常名录情形；第6项为法律法规其他情形的开放兜底。", scopeNote := "第6项兜底未纳入有限枚举映射；枚举仅覆盖五项具体情形。" },
   abnormalListGrounds⟩
@[legal_model] def abnormalListGroundsMapping : LegalModel.EnumerationMapping abnormalListGroundsBinding :=
  { entries :=
      [("公示年度报告", [.annualReportDefault]),
       ("隐瞒真实情况", [.concealOrFalsify]),
       ("无法联系", [.unreachableAddress]),
       ("拒不改正", [.refuseCapitalRectify]),
       ("未办理名称变更", [.nameChangeMissed])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def abnormalGroundDirectPersonBar : AbnormalListGround → Bool
  | .annualReportDefault | .concealOrFalsify | .unreachableAddress | .refuseCapitalRectify => true
  | .nameChangeMissed => false
@[legal_model] def abnormalGroundDirectPersonBarModel : LegalModel (AbnormalListGround → Bool) :=
  ⟨{ source := ⟨hainanProvision 29 "2", "因前款第一、二、三、四项规定情形被列入经营异常名录的市场主体，在完成整改并移出经营异常名录前，其直接责任人不得再次申请市场主体登记。"⟩, methods := [.literal]
     conclusion := "第1至4项情形被列入经营异常名录且未完成整改移出的，直接责任人不得再次申请登记；第5项名称变更逾期不触发该限制。", scopeNote := "是否完成整改并移出经营异常名录属外部事实。" },
   abnormalGroundDirectPersonBar⟩
@[legal_model] def seriousListEscalation (ground : AbnormalListGround) (listedYears : Nat)
    (obligationsFulfilled : Bool) : Bool :=
  abnormalGroundDirectPersonBar ground && !obligationsFulfilled && decide (3 ≤ listedYears)
@[legal_model] def seriousListEscalationModel :
    LegalModel (AbnormalListGround → Nat → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 30 "2", "因本条例第二十九条第一款第一、二、三、四项规定情形被列入经营异常名录满三年的市场主体，未按照规定履行相关义务的，由县级以上人民政府市场监督管理部门列入严重违法失信名单，并通过国家企业信用信息公示系统（海南）向社会公示。"⟩, methods := [.literal]
     conclusion := "仅第1至4项情形被列入经营异常名录满三年且未履行相关义务的，转列严重违法失信名单。", scopeNote := "满三年以年为单位直接输入，不转换为固定日数；第5项名称变更情形不适用转列。" },
   seriousListEscalation⟩
@[legal_model] def creditRepairGranted (fullYear rectified noHeavierPenalty objectionUpheld : Bool)
    (announcementDays applyDaysAfterExpiry decisionWorkingDays : Nat) : Bool :=
  announcementDays == 30 && !objectionUpheld && fullYear && rectified && noHeavierPenalty &&
    decide (applyDaysAfterExpiry ≤ 30) && decide (decisionWorkingDays ≤ 3)
@[legal_model] def creditRepairGrantedModel :
    LegalModel (Bool → Bool → Bool → Bool → Nat → Nat → Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 31 "1", "因本条例第三十条第二款规定情形被列入严重违法失信名单的市场主体，自被列入严重违法失信名单之日起满一年并按照规定完成整改、未再受到市场监督管理部门较重行政处罚的，可以通过国家企业信用信息公示系统（海南）向社会公告其履行公示义务和拟申请移出严重违法失信名单等信息，公告期为三十日。"⟩, methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 31 "2", "市场主体可以在公告期届满次日起三十日内，向作出列入决定的市场监督管理部门申请移出严重违法失信名单，市场监督管理部门应当自查实之日起三个工作日内作出移出决定。"⟩, .relatedProvision, "第2款规定公告期届满次日起三十日内申请及查实之日起三个工作日内决定。"⟩,
        ⟨⟨hainanProvision 31 "3", "公告期间，任何组织和个人可以向市场监督管理部门提出书面异议申请。经核实，异议成立的，市场监督管理部门应当终止移出程序，不予以信用修复。"⟩, .relatedProvision, "第3款规定异议成立时终止移出程序，不予以信用修复。"⟩]
     conclusion := "信用修复须同时满足列入满一年、完成整改、未再受较重行政处罚；公告期法定三十日；申请须在公告期届满次日起三十日内；决定须在查实之日起三个工作日内；异议成立即终止修复。", scopeNote := "各期限按输入核定；满一年以年为单位，不转换为固定日数。" },
   creditRepairGranted⟩
theorem credit_repair_boundaries :
    creditRepairGranted true true true false 30 30 3 = true ∧
    creditRepairGranted false true true false 30 30 3 = false ∧
    creditRepairGranted true true true false 30 31 3 = false ∧
    creditRepairGranted true true true false 30 30 4 = false ∧
    creditRepairGranted true true true false 29 30 3 = false ∧
    creditRepairGranted true true true true 30 30 3 = false := by
  decide
theorem abnormal_list_grounds_and_escalation :
    abnormalListGrounds.length = 5 ∧ abnormalGroundDirectPersonBar .nameChangeMissed = false ∧
    abnormalGroundDirectPersonBar .annualReportDefault = true ∧
    seriousListEscalation .annualReportDefault 3 false = true ∧
    seriousListEscalation .annualReportDefault 2 false = false := by decide
@[legal_model] def falseRegistrationBarYears? (registrationRevoked isDirectResponsible
    isEntrustedHandlerLiable : Bool) : Option Nat :=
  if (registrationRevoked && isDirectResponsible) || isEntrustedHandlerLiable then some 3 else none
@[legal_model] def falseRegistrationBarYearsModel :
    LegalModel (Bool → Bool → Bool → Option Nat) :=
  ⟨{ source := ⟨hainanProvision 33 "2", "因虚假市场主体登记被撤销或者营业执照被吊销的市场主体，其直接责任人自市场主体登记被撤销或者营业执照被吊销之日起三年内不得再次申请市场主体登记。"⟩, methods := [.literal]
     supporting := [⟨⟨hainanProvision 33 "3", "对虚假市场主体登记负有责任的受委托办理市场主体登记的自然人或者中介机构三年内不得再代办市场主体登记。"⟩, .relatedProvision, "第3款规定负有责任的受委托自然人或中介机构三年内不得再代办。"⟩]
     conclusion := "虚假登记被撤销或营业执照被吊销时，直接责任人三年内不得再次申请；负有责任的受委托自然人或中介机构三年内不得再代办。", scopeNote := "三年以年为单位直接返回，不转换为固定日数；虚假登记是否成立及责任归属属外部认定。" },
   falseRegistrationBarYears?⟩
theorem false_registration_bar_boundaries :
    falseRegistrationBarYears? true true false = some 3 ∧
    falseRegistrationBarYears? false true false = none ∧
    falseRegistrationBarYears? false false true = some 3 ∧
    falseRegistrationBarYears? false false false = none := by
  decide
/-! ## 五、第35–39条：行政处罚罚则阶梯 -/
@[legal_model] def falseRegistrationSanction? (serious : Option Bool) (isUnit : Bool) :
    Option FalseRegistrationSanction :=
  match serious with
  | none => none
  | some false =>
      some ⟨⟨5_000_000, 20_000_000, false, true, true, false⟩,
        if isUnit then 500_000 else 0, if isUnit then 5_000_000 else 0⟩
  | some true =>
      some ⟨⟨20_000_000, 100_000_000, false, true, true, true⟩,
        if isUnit then 500_000 else 0, if isUnit then 5_000_000 else 0⟩
@[legal_model] def falseRegistrationSanctionModel :
    LegalModel (Option Bool → Bool → Option FalseRegistrationSanction) :=
  ⟨{ source := ⟨hainanProvision 35 "1", "提交虚假材料或者采取其他欺诈手段故意隐瞒重要事实，取得市场主体登记的，由县级以上人民政府市场监督管理部门责令限期改正，没收违法所得，并处五万元以上二十万元以下的罚款；情节严重的，处二十万元以上一百万元以下的罚款，依法吊销营业执照。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 35 "2", "市场主体为单位、有前款规定行为的，对其直接责任人处五千元以上五万元以下的罚款。法律法规另有规定的，从其规定。"⟩, .relatedProvision, "第2款为单位违法时直接责任人独立罚则。"⟩]
     conclusion := "一般档必处 5万–20万元并责令改正、没收违法所得；情节严重档处 20万–100万元并依法吊销营业执照；两档在 20万元端点含本数重叠。单位违法时直接责任人另处 5千–5万元。", scopeNote := "情节是否严重未查明时 fail-closed 返回 none；单位直接责任人罚则按第2款独立并列。" },
   falseRegistrationSanction?⟩
theorem false_registration_sanction_tiers :
    falseRegistrationSanction? none true = none ∧
    (∃ d, falseRegistrationSanction? (some false) true = some d ∧
      d.main.minFineFen = 5_000_000 ∧ d.main.maxFineFen = 20_000_000 ∧
      d.main.revokeBusinessLicense = false ∧ d.responsibleMinFineFen = 500_000 ∧
      d.responsibleMaxFineFen = 5_000_000) ∧
    (∃ e, falseRegistrationSanction? (some true) true = some e ∧
      e.main.minFineFen = 20_000_000 ∧ e.main.maxFineFen = 100_000_000 ∧
      e.main.revokeBusinessLicense = true ∧ e.main.minFineFen = 20_000_000) := by
  refine ⟨rfl, ⟨_, rfl, rfl, rfl, rfl, rfl, rfl⟩, ⟨_, rfl, rfl, rfl, rfl, rfl⟩⟩
@[legal_model] def publicityViolationSanction? (serious : Option Bool) : Option SanctionBand :=
  match serious with
  | none => none
  | some false => some ⟨1_000_000, 5_000_000, true, false, true, false⟩
  | some true => some ⟨5_000_000, 20_000_000, false, false, true, false⟩
@[legal_model] def publicityViolationSanctionModel :
    LegalModel (Option Bool → Option SanctionBand) :=
  ⟨{ source := ⟨hainanProvision 36 "1", "市场主体未按照本条例规定公示有关信息或者公示信息隐瞒真实情况、弄虚作假，未留存相关材料或者留存虚假材料的，由县级以上人民政府市场监督管理部门责令限期改正，可以处一万元以上五万元以下的罚款；情节严重的，处五万元以上二十万元以下的罚款。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 36 "2", "市场主体为单位、有前款规定的行为情节严重的，对其直接责任人处五千元以上五万元以下的罚款。法律法规另有规定的，从其规定。"⟩, .relatedProvision, "第2款为单位情节严重的直接责任人独立罚则，不在本函数输出内。"⟩]
     conclusion := "一般档责令限期改正，可以处 1万–5万元；情节严重档处 5万–20万元；两档在 5万元端点含本数重叠且裁量性由可处转为必处。", scopeNote := "情节严重未查明时返回 none；单位违法情节严重的直接责任人 5千–5万元另依第2款处理。" },
   publicityViolationSanction?⟩
theorem publicity_violation_bands :
    publicityViolationSanction? none = none ∧
    (∃ d, publicityViolationSanction? (some false) = some d ∧
      d.minFineFen = 1_000_000 ∧ d.maxFineFen = 5_000_000 ∧ d.discretionary = true) ∧
    (∃ e, publicityViolationSanction? (some true) = some e ∧
      e.minFineFen = 5_000_000 ∧ e.maxFineFen = 20_000_000 ∧ e.discretionary = false) := by
  refine ⟨rfl, ⟨_, rfl, rfl, rfl, rfl⟩, ⟨_, rfl, rfl, rfl, rfl⟩⟩
@[legal_model] def inspectionObstructionSanction? (refusesEntry refusesMaterials
    providesFalseMaterial otherObstruction : Bool) : Option SanctionBand :=
  if refusesEntry || refusesMaterials || providesFalseMaterial || otherObstruction then
    some ⟨500_000, 5_000_000, false, false, false, false⟩
  else none
@[legal_model] def inspectionObstructionSanctionModel :
    LegalModel (Bool → Bool → Bool → Bool → Option SanctionBand) :=
  ⟨{ source := ⟨hainanProvision 37 "1", "市场主体违反本条例规定，有下列情形之一的，由县级以上人民政府市场监督管理部门处五千元以上五万元以下的罚款，构成违反治安管理行为的，由公安机关依法予以处罚：（一）拒绝检查人员或者其委托的专业机构进入被检查场所的；（二）拒绝向检查人员或者其委托的专业机构提供相关材料的；（三）提供虚假材料的；（四）其他阻扰、妨碍检查工作的行为，致使检查工作无法正常进行的。"⟩, methods := [.literal]
     conclusion := "四类阻挠、妨碍检查行为任一项成立，即处 5千–5万元罚款；构成违反治安管理行为的，另由公安机关依法处罚。", scopeNote := "治安管理处罚属外部衔接接口，本模型只建模罚款档；四项行为是否成立属外部事实。" },
   inspectionObstructionSanction?⟩
@[legal_model] def entrustedServiceSanction? (isTrustee : Bool) (trigger : Bool) : Option SanctionBand :=
  if !trigger then none
  else if isTrustee then some ⟨1_000_000, 10_000_000, false, false, true, false⟩
  else some ⟨1_000_000, 10_000_000, false, true, false, false⟩
@[legal_model] def entrustedServiceSanctionModel :
    LegalModel (Bool → Bool → Option SanctionBand) :=
  ⟨{ source := ⟨hainanProvision 38 "1", "托管机构违反本条例规定的，由县级以上人民政府市场监督管理部门责令限期改正，拒不改正的，处一万元以上十万元以下的罚款。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 39 "1", "受委托办理市场主体登记的自然人或者中介机构违反本条例规定的，由县级以上市场监督管理部门没收违法所得，处一万元以上十万元以下的罚款。"⟩, .relatedProvision, "第39条对受委托主体没收违法所得并处相同幅度罚款。"⟩]
     conclusion := "托管机构违反规定以责令改正、拒不改正为罚款前提，处 1万–10万元；受委托自然人或中介机构违反规定的，没收违法所得并处 1万–10万元。", scopeNote := "两条款罚款幅度相同但前置条件不同：托管机构须拒不改正，受委托主体须没收违法所得。"
     externalFacts := ["行为主体是否托管机构或受委托主体；是否拒不改正或违反条例规定。"] },
   entrustedServiceSanction?⟩
theorem inspection_and_entrusted_bounds :
    inspectionObstructionSanction? false false false false = none ∧
    (∃ d, inspectionObstructionSanction? true false false false = some d ∧
      d.minFineFen = 500_000 ∧ d.maxFineFen = 5_000_000 ∧ d.discretionary = false) ∧
    entrustedServiceSanction? true false = none ∧
    (∃ e, entrustedServiceSanction? true true = some e ∧ e.orderRectify = true ∧
      e.confiscateIllegalGains = false ∧ e.maxFineFen = 10_000_000) ∧
    (∃ f, entrustedServiceSanction? false true = some f ∧
      f.confiscateIllegalGains = true ∧ f.minFineFen = 1_000_000) := by
  refine ⟨rfl, ⟨_, rfl, rfl, rfl, rfl⟩, rfl, ⟨_, rfl, rfl, rfl, rfl⟩, ⟨_, rfl, rfl, rfl⟩⟩
/-! ## 六、第35条“依法吊销营业执照”的释义分歧（`interpretiveGap`） -/
@[legal_auxiliary "第35条吊销营业执照权限边界的备案审查基线输入"]
private def baseUpper : UpperPenaltyFrame :=
  { upperAlreadyPrescribes := false
    allowedKinds := []
    upperFineMinFen := 0
    upperFineMaxFen := 0
    ruleFineCapFen := none }
@[legal_auxiliary "第35条释义分歧对照用罚款条款基线输入"]
private def baselineClause : LocalPenaltyClause :=
  { kind := .fine
    behaviorWithinUpper := true
    localFineMinFen := 5_000_000
    localFineMaxFen := 20_000_000
    supplementalProcedureOk := true }
@[legal_model] def art35ReadingAFlagsDefect (c : LocalPenaltyClause) : Prop := checkPenaltyClause .provincialLocalRegulation baseUpper { c with kind := .revokeBusinessLicense } ≠ []
@[legal_model] def art35ReadingAFlagsDefectModel : LegalModel (LocalPenaltyClause → Prop) :=
  ⟨{ source := ⟨hainanProvision 35 "1", "提交虚假材料或者采取其他欺诈手段故意隐瞒重要事实，取得市场主体登记的，由县级以上人民政府市场监督管理部门责令限期改正，没收违法所得，并处五万元以上二十万元以下的罚款；情节严重的，处二十万元以上一百万元以下的罚款，依法吊销营业执照。"⟩, methods := [.literal, .systematic]
     conclusion := "读法A将“依法吊销营业执照”视为地方性法规独立设定吊销营业执照罚种，触发《行政处罚法》第12条第1款禁止种类缺陷。", scopeNote := "仅当地方性法规被认定无权设定吊销营业执照且无有效变通授权时才成立越权缺陷。" },
   art35ReadingAFlagsDefect⟩
@[legal_model] def art35ReadingBFlagsDefect (c : LocalPenaltyClause) : Prop := checkPenaltyClause .provincialLocalRegulation baseUpper { c with kind := .fine } ≠ []
@[legal_model] def art35ReadingBFlagsDefectModel : LegalModel (LocalPenaltyClause → Prop) :=
  ⟨{ source := ⟨hainanProvision 35 "1", "情节严重的，处二十万元以上一百万元以下的罚款，依法吊销营业执照。"⟩, methods := [.literal, .purposive]
     conclusion := "读法B将“依法”解释为转致上位法规定的吊销营业执照，条例该条自身仅设定罚款，故按罚款条款作备案审查时不产生禁止种类缺陷。", scopeNote := "该读法的合法性取决于海南自由贸易港法规变通权限与上位法授权边界，留待法学复核。" },
   art35ReadingBFlagsDefect⟩
theorem art35_revocation_readings_disagree :
    DisagreeOn (fun _ => True) art35ReadingAFlagsDefect art35ReadingBFlagsDefect := by
  refine ⟨baselineClause, trivial, Or.inl ⟨?_, ?_⟩⟩
  · unfold art35ReadingAFlagsDefect
    decide
  · unfold art35ReadingBFlagsDefect
    decide
/-! ## 七、法条级点对点上位法桥接 -/
@[legal_model] def capitalContributionGap? (due paid : Nat) : Option Nat :=
  CnLaw.Semantics.CompanyFormation.gap (CnLaw.Semantics.CompanyFormation.Contribution.charterDue due paid)
@[legal_model] def capitalContributionGapModel : LegalModel (Nat → Nat → Option Nat) :=
  ⟨{ source := ⟨hainanProvision 28 "1", "公司股东应当根据自身的实际出资能力、公司的主营项目和规模，合理认缴出资额和确定缴付期限，不得违反法律、行政法规有关最长缴付期限和注册资本实缴、注册资本最低限额等规定，不得虚报注册资本。"⟩, methods := [.literal, .systematic]
     supporting := [⟨⟨hainanProvision 28 "3", "对于公司出资期限、出资额明显异常的，市场监督管理部门可以依据相关法律法规规定责令其限期改正。"⟩, .relatedProvision, "出资期限与出资额明显异常时可责令限期改正。"⟩]
     conclusion := "第28条合理认缴与缴付期限义务，经 CompanyFormation 章程到期出资差额模型桥接，应缴未缴缺口为 due − paid。", scopeNote := "最长缴付期限、最低限额及明显异常等国家法标准属外部核定；本模型仅验证到期认缴未缴差额。" },
   capitalContributionGap?⟩
theorem art28_company_formation_bridge (due paid : Nat) (h : paid < due) :
    capitalContributionGap? due paid = some (due - paid) ∧
    ∃ g, capitalContributionGap? due paid = some g ∧ 0 < g := by
  exact ⟨rfl, due - paid, rfl, by omega⟩
theorem art35_penalty_authority_and_rule_cap_bridge
    (d : FalseRegistrationSanction)
    (hd : falseRegistrationSanction? (some false) true = some d) :
    let localFineClause : LocalPenaltyClause :=
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := d.main.minFineFen
        localFineMaxFen := d.main.maxFineFen
        supplementalProcedureOk := true }
    let localRevocationClause : LocalPenaltyClause :=
      { localFineClause with kind := .revokeBusinessLicense }
    checkPenaltyClause .provincialLocalRegulation baseUpper localFineClause = [] ∧
    UltraViresDefect.prohibitedLocalPenaltyKind ∈
      checkPenaltyClause .provincialLocalRegulation baseUpper localRevocationClause ∧
    localRegPenaltyKindAllowed .revokeBusinessLicense = false ∧
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .established .established .fine (some 100_000_000) none (some 100_000_000) =
      (.undetermined, .negated) := by
  unfold falseRegistrationSanction? at hd
  simp only at hd
  cases hd
  exact ⟨by decide, by decide, by decide, by decide⟩
theorem hainan_ftp_regulation_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    confirmationRegistrationValid true true = true := by
  exact ⟨rfl, rfl, rfl⟩
end CnLaw.Semantics.Administrative.HainanFtp.MarketEntityRegistration
