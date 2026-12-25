import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.CivilCommercial.Company.CompanyDeregistration
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港市场主体注销条例》注销登记、简易注销、除名与依职权注销
- **正式法名**：《海南自由贸易港市场主体注销条例》
- **法源版本**：2021年12月1日海南省第六届人民代表大会常务委员会第三十一次会议通过，海南省人民代表大会常务委员会公告第100号公布，自2022年3月1日起施行（待补充全国目录登记键 `hainan_ftp_market_entity_dereg_2022`）
- **原文来源**：海南省人民代表大会常务委员会公告第100号公布文本
- **核心口径**：
  1. 第4—6条：清算结束或分支机构注销决议之日起 30 日内申请注销；形式审查当场登记、3 个工作日办结、复杂可延长 3 个工作日（合计上限 6 个工作日）；继受主体/投资主体代位办理；
  2. 第7—9条：简易注销四项前提、两类除外主体、六项具体排除情形；企业 7 日公示（届满后 20 日内申请），个体工商户无需公示（推送相关单位 10 日无异议直接注销）；
  3. 第12—18条：失联列异满 2 年除名（30 日公示、统一社会信用代码替代名称、被除名期间存续且仍须清算）；依职权注销四类满 6 个月情形、30 日公示＋10 个工作日征询、撤销依职权注销六类情形；
  4. 第20条：未依法清算造成损害承担民事责任且 3 年内不得担任董事、监事、高级管理人员。
- **时间计量**：半年、二年、三年分别以 `Ymd.addMonthsClamped? 6`、`Ymd.addYearsClamped? 2`、`Ymd.addYearsClamped? 3` 按公历月、年直接计量，不以 180/730/1095 天近似。
-/
namespace CnLaw.Semantics.Administrative.HainanFtp.MarketEntityDeregistration
open CnLaw CnLaw.LawSource CnLaw.Interpretation
open CnLaw.TimePeriod
@[legal_auxiliary "《海南自由贸易港市场主体注销条例》（2022-03-01施行）待登记法源定位辅助，仅返回条文定位"]
private def hainanDeregProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_market_entity_dereg_2022" "海南自由贸易港市场主体注销条例",
   "2022-03-01", .ordinary article, paragraph⟩

/-! ## 一、第4—6条：注销申请期限、形式审查与代位办理 -/
@[legal_model] def art5RegistrationDeadline
    (materialsComplete legalForm complex extended : Bool) : Nat :=
  if materialsComplete && legalForm then 0
  else if complex && extended then 6
  else 3
@[legal_model] def art5RegistrationDeadlineModel : LegalModel (Bool → Bool → Bool → Bool → Nat) :=
  ⟨{ source := ⟨hainanDeregProvision 5 "2", "登记机关对申请人提交的材料和信息进行形式审查。对申请材料齐全、符合法定形式的予以确认并当场登记。不能当场登记的，应当在三个工作日内予以登记；情形复杂的，经登记机关负责人批准，可以再延长三个工作日。登记机关办理注销登记手续后，市场主体终止。"⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanDeregProvision 5 "3", "申请材料不齐全或者不符合法定形式的，登记机关应当一次性告知申请人需要补正的材料。"⟩, .relatedProvision, "第5条第3款要求材料不齐全或形式不符时一次性告知补正。"⟩],
     conclusion := "材料齐全且符合法定形式的当场登记（0 个工作日）；否则 3 个工作日内登记；情形复杂并经负责人批准可再延长 3 个工作日，合计上限 6 个工作日。",
     scopeNote := "仅刻画形式审查与办理期限上限，不替代对申请材料真实性、合法性、有效性的实质判断。" },
   art5RegistrationDeadline⟩

theorem art5_deadline_le_six (m l c e : Bool) :
    art5RegistrationDeadline m l c e ≤ 6 := by
  unfold art5RegistrationDeadline
  cases m <;> cases l <;> cases c <;> cases e <;> decide

theorem art5_on_the_spot_and_three_plus_three :
    art5RegistrationDeadline true true false false = 0 ∧
    art5RegistrationDeadline true false false false = 3 ∧
    art5RegistrationDeadline false false true true = 6 ∧
    art5RegistrationDeadline false false true false = 3 := by decide
@[legal_model] def art4Art6Window : LegalModel (Nat × Nat) :=
  ⟨{ source := ⟨hainanDeregProvision 4 "3", "市场主体注销依法须经批准的，应当经批准后向登记机关申请注销登记。市场主体注销前依法应当清算的，应当自清算结束之日起三十日内申请注销登记。"⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanDeregProvision 6 "2", "注销分支机构的，应当自注销决议或者决定作出之日起三十日内向该分支机构的登记机关申请注销登记。"⟩, .relatedProvision, "第6条第2款对分支机构注销决议或决定后的申请期限同样规定为三十日。"⟩],
     conclusion := "清算结束之日起 30 日内申请注销登记；分支机构注销决议或决定作出之日起 30 日内申请注销登记。",
     scopeNote := "申请期限为自然日；依法须经批准的，须先取得批准。" }, (30, 30)⟩

theorem art4_art6_thirty_day_windows : art4Art6Window.expected = (30, 30) := by decide
@[legal_auxiliary "第6条第3款分支机构注销办理主体类型参数，非独立有限枚举清单"] inductive BranchDeregistrant where
  | branch
  | successor
  | investor
  deriving DecidableEq, Repr
@[legal_model] def art6SubrogationAllowed (parentDeregistered : Bool) (r : BranchDeregistrant) : Bool :=
  match r with
  | .branch => true
  | .successor => parentDeregistered
  | .investor => parentDeregistered
@[legal_model] def art6SubrogationModel : LegalModel (Bool → BranchDeregistrant → Bool) :=
  ⟨{ source := ⟨hainanDeregProvision 6 "3", "市场主体已经注销导致其分支机构无法办理注销登记的，该分支机构注销可以由已经注销主体的继受主体或者投资主体代为办理。"⟩,
     methods := [.literal],
     conclusion := "仅在市场主体已经注销致分支机构无法自行办理注销时，继受主体或投资主体方可代位办理；分支机构本身办理不受该前提限制。",
     scopeNote := "第19条对已注销主体出资或管理的其他市场主体亦设同类继受主体、投资主体或上级主管单位代位办理规则。" },
   art6SubrogationAllowed⟩

theorem art6_subrogation_requires_parent_deregistered (p : Bool) :
    (art6SubrogationAllowed p .successor = true ↔ p = true) ∧
    (art6SubrogationAllowed p .investor = true ↔ p = true) ∧
    art6SubrogationAllowed p .branch = true := by
  cases p <;> decide

/-! ## 二、第7—9条：简易注销程序 -/
@[legal_model, legal_non_action] inductive SimplifiedPrereq where
  | noOutstandingDebts
  | noOutstandingEmploymentDues
  | taxesSettled
  | investorWrittenCommitment
  deriving DecidableEq, Repr
@[legal_model] def simplifiedPrereqs : List SimplifiedPrereq :=
  [.noOutstandingDebts, .noOutstandingEmploymentDues, .taxesSettled, .investorWrittenCommitment]
@[legal_model] def simplifiedPrereqsBinding : LegalModel (List SimplifiedPrereq) :=
  ⟨{ source := ⟨hainanDeregProvision 7 "1", "市场主体未发生债权债务或者已将债权债务清偿完结的，未发生或者已结清清偿费用、职工工资、社会保险费用、法定补偿金、应缴纳税款（滞纳金、罚款），并由全体投资人书面承诺对上述情况的真实性承担法律责任的，可以适用简易注销程序。上市股份有限公司和涉及国家规定实施准入特别管理措施的外商投资企业除外。"⟩,
     methods := [.literal],
     conclusion := "简易注销须同时具备四项前提：债权债务结清、清偿费用及职工工资社保补偿金结清、应缴税款结清、全体投资人书面承诺；上市股份有限公司与负面清单外商投资企业除外。",
     scopeNote := "四前提须同时具备；全体投资人书面承诺对真实性承担法律责任。" }, simplifiedPrereqs⟩
@[legal_model] def simplifiedPrereqsMapping : LegalModel.EnumerationMapping simplifiedPrereqsBinding :=
  { entries := [("未发生债权债务", [.noOutstandingDebts]), ("已结清清偿费用", [.noOutstandingEmploymentDues]),
                ("应缴纳税款", [.taxesSettled]), ("全体投资人书面承诺", [.investorWrittenCommitment])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def art7SimplifiedEligible (prereqsMet isListedJointStock isNegativeListForeign : Bool) : Bool :=
  prereqsMet && !(isListedJointStock || isNegativeListForeign)
@[legal_model] def art7SimplifiedEligibleModel : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := simplifiedPrereqsBinding.reading.source, methods := [.literal],
     conclusion := "四项前提均具备且不属于上市股份有限公司或负面清单外商投资企业时，方可适用简易注销程序。",
     scopeNote := "除外主体绝对排除，不因前提具备而恢复适用简易注销。" }, art7SimplifiedEligible⟩

theorem art7_exclusions_override_prereqs (p : Bool) :
    art7SimplifiedEligible p true false = false ∧
    art7SimplifiedEligible p false true = false ∧
    art7SimplifiedEligible p false false = p := by
  cases p <;> decide
@[legal_model, legal_non_action] inductive SimplifiedExclusion where
  | licenseRevokedOrClosed
  | listedAbnormalOperations
  | equityOrAssetsEncumbered
  | branchNotDeregistered
  | investigationOrCoercionPending
  | approvalRequired
  deriving DecidableEq, Repr
@[legal_model] def simplifiedExclusions : List SimplifiedExclusion :=
  [.licenseRevokedOrClosed, .listedAbnormalOperations, .equityOrAssetsEncumbered,
   .branchNotDeregistered, .investigationOrCoercionPending, .approvalRequired]
@[legal_model] def simplifiedExclusionsBinding : LegalModel (List SimplifiedExclusion) :=
  ⟨{ source := ⟨hainanDeregProvision 8 "1", "市场主体有下列情形之一的，不适用简易注销程序：（一）依法被吊销营业执照、责令关闭、撤销的；（二）被列入经营异常名录的；（三）存在股权或者投资权益被冻结、出质或者动产抵押等情形的；（四）市场主体的分支机构未办理注销登记的；（五）有正在被立案调查或者采取行政强制、被予以行政处罚、司法协助等情形的；（六）注销依法须经批准的；（七）法律、法规规定的其他情形。"⟩,
     methods := [.literal],
     conclusion := "第8条第1款列举（一）至（六）六项具体排除情形及（七）“法律、法规规定的其他情形”兜底项；任一情形成立即不适用简易注销程序。",
     scopeNote := "本枚举及 simplifiedExclusionsMapping.complete 仅覆盖第（一）至第（六）项具体列举情形，第（七）项兜底情形由外部法律、法规核定；第8条第2款规定发现第（二）、（三）、（四）项情形时应告知市场主体待情形消失后可再次依程序公示申请。" }, simplifiedExclusions⟩
@[legal_model] def simplifiedExclusionsMapping : LegalModel.EnumerationMapping simplifiedExclusionsBinding :=
  { entries := [("被吊销营业执照", [.licenseRevokedOrClosed]), ("被列入经营异常名录", [.listedAbnormalOperations]),
                ("投资权益被冻结", [.equityOrAssetsEncumbered]), ("分支机构未办理", [.branchNotDeregistered]),
                ("正在被立案调查", [.investigationOrCoercionPending]), ("注销依法须经批准", [.approvalRequired])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art8p2ReapplyNoticeEligible : LegalModel (SimplifiedExclusion → Bool) :=
  ⟨{ source := ⟨hainanDeregProvision 8 "2", "登记机关审查市场主体简易注销登记申请时，发现其存在前款第二项、第三项、第四项规定情形的，应当告知市场主体待上述情形消失后可以再次依程序公示申请简易注销登记。"⟩,
     methods := [.literal, .systematic],
     conclusion := "仅第8条第1款第（二）、（三）、（四）项情形适用第2款“待情形消失后再次依程序公示申请”之告知规则，第（一）、（五）、（六）项不触发该告知规则。",
     scopeNote := "本函数仅针对第（一）至（六）项具体情形；第（七）项兜底情形由外部法律、法规另行核定。" },
   fun
   | .listedAbnormalOperations => true
   | .equityOrAssetsEncumbered => true
   | .branchNotDeregistered => true
   | .licenseRevokedOrClosed => false
   | .investigationOrCoercionPending => false
   | .approvalRequired => false⟩

theorem art8_six_exclusions_list :
    simplifiedExclusions.length = 6 ∧
    simplifiedExclusions.contains .listedAbnormalOperations = true := by decide

theorem art8_item_order_and_mapping_locked :
    simplifiedExclusions =
      [.licenseRevokedOrClosed, .listedAbnormalOperations, .equityOrAssetsEncumbered,
       .branchNotDeregistered, .investigationOrCoercionPending, .approvalRequired] ∧
    simplifiedExclusionsMapping.entries =
      [("被吊销营业执照", [.licenseRevokedOrClosed]),
       ("被列入经营异常名录", [.listedAbnormalOperations]),
       ("投资权益被冻结", [.equityOrAssetsEncumbered]),
       ("分支机构未办理", [.branchNotDeregistered]),
       ("正在被立案调查", [.investigationOrCoercionPending]),
       ("注销依法须经批准", [.approvalRequired])] := by
  refine ⟨rfl, rfl⟩

theorem art8p2_reapply_notice_iff (e : SimplifiedExclusion) :
    art8p2ReapplyNoticeEligible.expected e = true ↔
      e = .listedAbnormalOperations ∨ e = .equityOrAssetsEncumbered ∨ e = .branchNotDeregistered := by
  cases e <;> decide

theorem art8p2_items_2to4_vs_item6_contrast :
    art8p2ReapplyNoticeEligible.expected .listedAbnormalOperations = true ∧
    art8p2ReapplyNoticeEligible.expected .equityOrAssetsEncumbered = true ∧
    art8p2ReapplyNoticeEligible.expected .branchNotDeregistered = true ∧
    art8p2ReapplyNoticeEligible.expected .licenseRevokedOrClosed = false ∧
    art8p2ReapplyNoticeEligible.expected .investigationOrCoercionPending = false ∧
    art8p2ReapplyNoticeEligible.expected .approvalRequired = false := by
  decide
@[legal_model, legal_non_action] inductive SimplifiedPublicityMode where
  | entityPublicNotice
  | individualBusinessNoNotice
  deriving DecidableEq, Repr
@[legal_model] def simplifiedPublicityModes : List SimplifiedPublicityMode :=
  [.entityPublicNotice, .individualBusinessNoNotice]
@[legal_model] def simplifiedPublicityModesBinding : LegalModel (List SimplifiedPublicityMode) :=
  ⟨{ source := ⟨hainanDeregProvision 9 "1-2", "市场主体选择申请简易注销登记的，应当通过国家企业信用信息公示系统公示简易注销登记申请及全体投资人承诺书等信息，公示期为七日。公示期届满，相关单位、利害关系人未提出异议的，市场主体应当自公示期届满之日起二十日内向登记机关申请注销登记。\n个体工商户通过简易程序申请注销登记的，无需公示。由登记机关将个体工商户的注销登记申请推送至税务等相关单位，相关单位在十日内没有提出异议的，可以直接办理注销登记。"⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanDeregProvision 9 "2", "个体工商户通过简易程序申请注销登记的，无需公示。由登记机关将个体工商户的注销登记申请推送至税务等相关单位，相关单位在十日内没有提出异议的，可以直接办理注销登记。"⟩, .relatedProvision, "第9条第2款对个体工商户无需公示，推送相关单位十日内无异议直接注销。"⟩],
     conclusion := "企业简易注销须经七日公示，公示期满无异议的应自期满之日起二十日内申请注销登记；个体工商户无需公示。",
     scopeNote := "企业公示通过国家企业信用信息公示系统进行；个体工商户由登记机关推送相关单位征询十日后直接办理。" }, simplifiedPublicityModes⟩
@[legal_model] def simplifiedPublicityModesMapping : LegalModel.EnumerationMapping simplifiedPublicityModesBinding :=
  { entries := [("公示期为七日", [.entityPublicNotice]), ("无需公示", [.individualBusinessNoNotice])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def art9Timeline : LegalModel (Nat × Nat × Nat) :=
  ⟨{ source := simplifiedPublicityModesBinding.reading.source, methods := [.literal, .systematic],
     supporting := simplifiedPublicityModesBinding.reading.supporting,
     conclusion := "企业简易注销公示期 7 日，届满后 20 日内申请注销登记；个体工商户无需公示，相关单位 10 日内无异议即直接办理。",
     scopeNote := "7 日公示期显著短于一般注销公告及《公司法》第 240 条简易注销 20 日公示期。" }, (7, 20, 10)⟩

theorem art9_publicity_timeline :
    art9Timeline.expected = (7, 20, 10) ∧
    simplifiedPublicityModes.length = 2 := by decide

/-! ## 三、第12—18条、第20条：除名、依职权注销与责任保留 -/
@[legal_model] def art12StrikeOffDue? (listedSince : Ymd) : Option Ymd :=
  listedSince.addYearsClamped? 2
@[legal_model] def art12StrikeOffDueModel : LegalModel (Ymd → Option Ymd) :=
  ⟨{ source := ⟨hainanDeregProvision 12 "1", "市场主体因通过其登记的住所或者经营场所无法取得联系被列入经营异常名录满两年的，登记机关可以对其作出除名决定。"⟩,
     methods := [.literal],
     conclusion := "因登记住所或经营场所失联被列入经营异常名录满 2 年，是启动除名决定的前置期间要件。",
     scopeNote := "起算点为被列入经营异常名录之日；2 年按公历年份直接添加（addYearsClamped? 2），不折算为 730 天。" },
   art12StrikeOffDue?⟩

theorem art12_two_year_calendar_boundary :
    art12StrikeOffDue? ⟨2022, 3, 1⟩ = some ⟨2024, 3, 1⟩ ∧
    art12StrikeOffDue? ⟨2020, 2, 29⟩ = some ⟨2022, 2, 28⟩ := by decide
@[legal_model] def art13StrikeOffNoticeDue? (publicityStart : Ymd) : Option Ymd :=
  publicityStart.addDays? 30
@[legal_model] def art13StrikeOffNoticeDueModel : LegalModel (Ymd → Option Ymd) :=
  ⟨{ source := ⟨hainanDeregProvision 13 "1", "登记机关作出除名决定前，应当通过国家企业信用信息公示系统公示，公示期为三十日。"⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanDeregProvision 13 "2", "公示期届满，相关单位、利害关系人未提出异议的，登记机关应当作出除名决定，以统一社会信用代码代替市场主体名称，并向社会公示，但公示期届满前有下列情形之一的除外：（一）市场主体已经办理住所或者经营场所变更登记，或者提供的证据能够证明其仍在登记的住所或者经营场所经营的；（二）登记机关已经受理市场主体的注销登记申请或者市场主体已经被依法注销的；（三）法律、法规规定的其他情形。"⟩, .relatedProvision, "第13条第2款规定公示期满无异议即作除名决定，以统一社会信用代码代替名称，并设住所变更/恢复经营、已申请或已注销等例外。"⟩],
     conclusion := "除名决定前须经 30 日公示；公示期满无异议且不存在法定例外情形的，作出除名决定并以统一社会信用代码替代名称。",
     scopeNote := "公示载体为国家企业信用信息公示系统。" }, art13StrikeOffNoticeDue?⟩
@[legal_model] def art13StrikeOffConfirmed
    (noticeElapsed : Nat) (objection movedOrOperating deregAppliedOrDone otherStatutoryException : Bool) : Bool :=
  30 ≤ noticeElapsed && !objection && !movedOrOperating && !deregAppliedOrDone && !otherStatutoryException
@[legal_model] def art13StrikeOffConfirmedModel : LegalModel (Nat → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := art13StrikeOffNoticeDueModel.reading.source,
     methods := [.literal, .systematic],
     supporting := art13StrikeOffNoticeDueModel.reading.supporting,
     conclusion := "30 日公示期届满且无异议，并且不存在第13条第2款第（一）、（二）、（三）项任一法定例外情形时，方可作出除名决定。",
     scopeNote := "第（三）项“法律、法规规定的其他情形”已显式纳入 `otherStatutoryException` 外部事实输入，避免将其忽略而错误肯定除名决定。" }, art13StrikeOffConfirmed⟩

theorem art13_strike_off_confirmed_iff
    (noticeElapsed : Nat) (objection movedOrOperating deregAppliedOrDone otherStatutoryException : Bool) :
    art13StrikeOffConfirmed noticeElapsed objection movedOrOperating deregAppliedOrDone otherStatutoryException = true ↔
      30 ≤ noticeElapsed ∧ objection = false ∧ movedOrOperating = false ∧
        deregAppliedOrDone = false ∧ otherStatutoryException = false := by
  unfold art13StrikeOffConfirmed
  cases objection <;> cases movedOrOperating <;> cases deregAppliedOrDone <;>
    cases otherStatutoryException <;> simp

theorem art13_notice_boundary_and_exceptions :
    art13StrikeOffNoticeDue? ⟨2022, 3, 1⟩ = some ⟨2022, 3, 31⟩ ∧
    art13StrikeOffConfirmed 29 false false false false = false ∧
    art13StrikeOffConfirmed 30 false false false false = true ∧
    art13StrikeOffConfirmed 31 false false false false = true ∧
    art13StrikeOffConfirmed 30 true false false false = false ∧
    art13StrikeOffConfirmed 30 false true false false = false ∧
    art13StrikeOffConfirmed 30 false false true false = false ∧
    art13StrikeOffConfirmed 30 false false false true = false := by decide
@[legal_model] def art14AfterStrikeOff : LegalModel (Bool × Bool × Bool) :=
  ⟨{ source := ⟨hainanDeregProvision 14 "1", "市场主体被除名后，应当依法完成清算、办理注销登记，不得从事与清算或者注销无关的活动。被除名期间市场主体存续。"⟩,
     methods := [.literal],
     conclusion := "被除名不消灭主体资格：被除名期间市场主体存续（true），仍须依法完成清算（true），不得从事与清算或注销无关的活动（true）。",
     scopeNote := "除名仅为名称替代与登记状态处置，不是注销或主体终止。" }, (true, true, true)⟩

theorem art14_strike_off_preserves_existence_and_liquidation :
    art14AfterStrikeOff.expected = (true, true, true) := by decide
@[legal_model, legal_non_action] inductive ExOfficioGround where
  | licenseRevokedSixMonths
  | termExpiredSixMonths
  | dormancyExpired
  | struckOffSixMonths
  deriving DecidableEq, Repr
@[legal_model] def exOfficioGrounds : List ExOfficioGround :=
  [.licenseRevokedSixMonths, .termExpiredSixMonths, .dormancyExpired, .struckOffSixMonths]
@[legal_model] def exOfficioGroundsBinding : LegalModel (List ExOfficioGround) :=
  ⟨{ source := ⟨hainanDeregProvision 15 "1", "市场主体有下列情形之一的，登记机关可以对其作出依职权注销的决定，办理注销登记：（一）依法被吊销营业执照、责令关闭、撤销满六个月未申请注销登记的；（二）经营期限届满六个月未延期或者未申请注销登记的；（三）依法歇业期限届满未恢复营业或者未申请注销登记的；（四）依法被除名满六个月未申请注销登记的；（五）法律、法规规定的其他情形。"⟩,
     methods := [.literal],
     conclusion := "第15条列举四类具体依职权注销情形与第（五）项兜底：第（一）（二）（四）项均须持续满六个月，第（三）项“依法歇业期限届满未恢复营业或者未申请注销登记”无六个月等待期；且第（二）项（未延期或者未申请）、第（三）项（未恢复营业或者未申请）均为析取条件。",
     scopeNote := "具备第15条情形仅使登记机关有权启动依职权注销，最终作出决定仍须完成第16—17条30日公示及征询程序；第（五）项兜底由外部法律、法规核定。" }, exOfficioGrounds⟩
@[legal_model] def exOfficioGroundsMapping : LegalModel.EnumerationMapping exOfficioGroundsBinding :=
  { entries := [("撤销满六个月", [.licenseRevokedSixMonths]), ("经营期限届满六个月", [.termExpiredSixMonths]),
                ("歇业期限届满", [.dormancyExpired]), ("被除名满六个月", [.struckOffSixMonths])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def art15RequiresSixMonths : ExOfficioGround → Bool
  | .licenseRevokedSixMonths => true
  | .termExpiredSixMonths => true
  | .dormancyExpired => false
  | .struckOffSixMonths => true
@[legal_model] def art15RequiresSixMonthsModel : LegalModel (ExOfficioGround → Bool) :=
  ⟨{ source := exOfficioGroundsBinding.reading.source, methods := [.literal],
     conclusion := "仅第（一）（二）（四）项适用六个月等待期；第（三）项依法歇业期限届满不适用六个月等待期。",
     scopeNote := "按第15条第1款原文逐项区分是否存在“六个月”要件。" }, art15RequiresSixMonths⟩
@[legal_model] def art15SixMonthDue? (g : ExOfficioGround) (triggerDate : Ymd) : Option Ymd :=
  if art15RequiresSixMonths g then triggerDate.addMonthsClamped? 6 else none
@[legal_model] def art15SixMonthDueModel : LegalModel (ExOfficioGround → Ymd → Option Ymd) :=
  ⟨{ source := exOfficioGroundsBinding.reading.source, methods := [.literal],
     conclusion := "六个月加月接口仅适用于第（一）（二）（四）项（按公历月加6个月并月末钳制）；第（三）项歇业期满无六个月等待期，本接口返回 none。",
     scopeNote := "六个月按 addMonthsClamped? 6 直接计量，不折算为 180 天。" }, art15SixMonthDue?⟩
@[legal_model] def art15EligibleToInitiate
    (g : ExOfficioGround) (triggerDate queryDate : Ymd)
    (extendedOrResumed deregApplied : Bool) : Bool :=
  if !triggerDate.valid || !queryDate.valid then false
  else
    let timingOk :=
      if art15RequiresSixMonths g then
        match triggerDate.addMonthsClamped? 6 with
        | some due => due.le queryDate
        | none => false
      else
        triggerDate.le queryDate
    let conductOk :=
      match g with
      | .licenseRevokedSixMonths | .struckOffSixMonths => !deregApplied
      | .termExpiredSixMonths | .dormancyExpired => !extendedOrResumed || !deregApplied
    timingOk && conductOk
@[legal_model] def art15EligibleToInitiateModel :
    LegalModel (ExOfficioGround → Ymd → Ymd → Bool → Bool → Bool) :=
  ⟨{ source := exOfficioGroundsBinding.reading.source, methods := [.literal, .systematic],
     conclusion := "判定登记机关是否具备启动第15条第（一）至（四）项依职权注销之条件：第（一）（二）（四）项须满六个月，第（三）项歇业期限届满即可启动（不另等六个月）；第（二）项“未延期或者未申请”及第（三）项“未恢复营业或者未申请”均按析取判定，任一未办即满足行为要件。",
     scopeNote := "本函数仅刻画有权启动依职权注销的前提条件，不替代第16—17条30日公示、征询与异议审查程序；无效公历日返回 false。" }, art15EligibleToInitiate⟩

theorem art15_requires_six_months_iff (g : ExOfficioGround) :
    art15RequiresSixMonths g = true ↔ g ≠ .dormancyExpired := by
  cases g <;> decide

theorem art15_six_month_due_exact (g : ExOfficioGround) (d : Ymd) :
    art15SixMonthDue? g d =
      if g = .dormancyExpired then none else d.addMonthsClamped? 6 := by
  cases g <;> rfl

theorem art15_eligible_to_initiate_exact
    (g : ExOfficioGround) (triggerDate queryDate : Ymd)
    (extendedOrResumed deregApplied : Bool) :
    art15EligibleToInitiateModel.expected g triggerDate queryDate extendedOrResumed deregApplied = true ↔
      triggerDate.valid = true ∧ queryDate.valid = true ∧
      match g with
      | .licenseRevokedSixMonths | .struckOffSixMonths =>
          (∃ due, triggerDate.addMonthsClamped? 6 = some due ∧ due.le queryDate = true) ∧
            deregApplied = false
      | .termExpiredSixMonths =>
          (∃ due, triggerDate.addMonthsClamped? 6 = some due ∧ due.le queryDate = true) ∧
            (extendedOrResumed = false ∨ deregApplied = false)
      | .dormancyExpired =>
          triggerDate.le queryDate = true ∧
            (extendedOrResumed = false ∨ deregApplied = false) := by
  unfold art15EligibleToInitiateModel LegalModel.expected art15EligibleToInitiate art15RequiresSixMonths
  cases htv : triggerDate.valid <;> cases hqv : queryDate.valid <;> simp [htv, hqv]
  cases g <;> cases extendedOrResumed <;> cases deregApplied <;>
    cases triggerDate.addMonthsClamped? 6 <;> simp

theorem art15_six_month_and_four_grounds :
    exOfficioGrounds.length = 4 ∧
    art15SixMonthDue? .licenseRevokedSixMonths ⟨2022, 3, 1⟩ = some ⟨2022, 9, 1⟩ ∧
    art15SixMonthDue? .termExpiredSixMonths ⟨2022, 8, 31⟩ = some ⟨2023, 2, 28⟩ ∧
    art15SixMonthDue? .dormancyExpired ⟨2026, 3, 1⟩ = none ∧
    art15EligibleToInitiate .dormancyExpired ⟨2026, 3, 1⟩ ⟨2026, 3, 2⟩ false false = true ∧
    art15EligibleToInitiate .dormancyExpired ⟨2026, 3, 1⟩ ⟨2026, 3, 2⟩ true false = true ∧
    art15EligibleToInitiate .dormancyExpired ⟨2026, 3, 1⟩ ⟨2026, 3, 2⟩ false true = true ∧
    art15EligibleToInitiate .dormancyExpired ⟨2026, 3, 1⟩ ⟨2026, 3, 2⟩ true true = false ∧
    art15EligibleToInitiate .dormancyExpired ⟨2026, 2, 29⟩ ⟨2026, 3, 2⟩ false false = false ∧
    art15EligibleToInitiate .termExpiredSixMonths ⟨2026, 3, 1⟩ ⟨2026, 3, 2⟩ false false = false ∧
    art15EligibleToInitiate .termExpiredSixMonths ⟨2026, 3, 1⟩ ⟨2026, 9, 1⟩ false false = true ∧
    art15EligibleToInitiate .termExpiredSixMonths ⟨2026, 3, 1⟩ ⟨2026, 9, 1⟩ true false = true ∧
    art15EligibleToInitiate .termExpiredSixMonths ⟨2026, 3, 1⟩ ⟨2026, 9, 1⟩ false true = true ∧
    art15EligibleToInitiate .termExpiredSixMonths ⟨2026, 3, 1⟩ ⟨2026, 9, 1⟩ true true = false ∧
    art15EligibleToInitiate .licenseRevokedSixMonths ⟨2026, 3, 1⟩ ⟨2026, 3, 2⟩ false false = false ∧
    art15EligibleToInitiate .struckOffSixMonths ⟨2026, 3, 1⟩ ⟨2026, 4, 1⟩ false false = false ∧
    art15EligibleToInitiate .struckOffSixMonths ⟨2026, 3, 1⟩ ⟨2026, 9, 1⟩ false false = true := by decide
@[legal_model] def art16Timeline : LegalModel (Nat × Nat) :=
  ⟨{ source := ⟨hainanDeregProvision 16 "1", "登记机关依职权拟对市场主体注销的，应当通过国家企业信用信息公示系统进行公示，公示期为三十日。"⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanDeregProvision 16 "2", "公示期内，登记机关应当向自然资源和规划、人力资源和社会保障、税务、人民法院等相关单位征询市场主体是否涉及不动产权利登记、拖欠职工工资、欠缴社会保险、欠缴税款及未结涉税事项和审理、办理或者执行中的案件等情形以及情况。相关单位收到征询意见函后应当于十个工作日内书面答复。"⟩, .relatedProvision, "第16条第2款规定公示期内征询意见，相关单位应于 10 个工作日内书面答复。"⟩],
     conclusion := "依职权注销前须经 30 日公示，并在公示期内向相关单位征询意见，相关单位应在收到征询意见函后 10 个工作日内书面答复。",
     scopeNote := "公示期为自然日，征询答复期为工作日，二者不得混同。" }, (30, 10)⟩
@[legal_model] def art17ExOfficioAllowed (noticeElapsed : Nat) (liquidationOrObjection : Bool) : Bool :=
  30 ≤ noticeElapsed && !liquidationOrObjection
@[legal_model] def art17ExOfficioAllowedModel : LegalModel (Nat → Bool → Bool) :=
  ⟨{ source := ⟨hainanDeregProvision 17 "1", "公示期届满，登记机关应当作出依职权注销的决定，并向社会公布，但公示期内有下列情形之一的除外：（一）市场主体在国家企业信用信息公示系统公示清算信息或者申请注销登记的；（二）利害关系人或者相关单位提出异议的。"⟩,
     methods := [.literal],
     conclusion := "30 日公示期届满且公示期内不存在市场主体公示清算信息或申请注销登记、利害关系人或相关单位提出异议的，登记机关作出依职权注销决定。",
     scopeNote := "公示期内主动申请注销的，登记机关应依法为其办理注销登记，转入一般注销轨道。" }, art17ExOfficioAllowed⟩

theorem art16_art17_notice_consult_and_exceptions :
    art16Timeline.expected = (30, 10) ∧
    art17ExOfficioAllowed 30 false = true ∧
    art17ExOfficioAllowed 30 true = false ∧
    art17ExOfficioAllowed 29 false = false := by decide
@[legal_model, legal_non_action] inductive RevocationGround where
  | debtsNotSettled
  | liquidatorAppliesDeregistration
  | proceduralViolation
  | underlyingGroundRevoked
  | publicInterestRestoration
  | otherStatutory
  deriving DecidableEq, Repr
@[legal_model] def revocationGrounds : List RevocationGround :=
  [.debtsNotSettled, .liquidatorAppliesDeregistration, .proceduralViolation,
   .underlyingGroundRevoked, .publicInterestRestoration, .otherStatutory]
@[legal_model] def revocationGroundsBinding : LegalModel (List RevocationGround) :=
  ⟨{ source := ⟨hainanDeregProvision 18 "1", "存在下列情形之一的，登记机关或者其上级机关，根据利害关系人请求或者依照职权，应当撤销依职权注销决定：（一）利害关系人提供的人民法院、仲裁机构的生效法律文书或者其他证据能够证明被依职权注销的市场主体债权债务尚未清理完结，需要恢复该市场主体登记进行清算的；（二）清算义务人依法组织清算并申请办理注销登记的；（三）违反法定程序作出注销决定的；（四）根据本条例第十五条第一项、第四项规定作出依职权注销决定的情形被依法撤销的；（五）为了国家利益或者社会公共利益，需要恢复被依职权注销的市场主体登记的；（六）其他应当撤销的情形。"⟩,
     methods := [.literal],
     conclusion := "第18条列举六类应当撤销依职权注销决定的情形，登记机关或其上级机关依利害关系人请求或依职权撤销。",
     scopeNote := "撤销依职权注销后须恢复市场主体登记状态。" }, revocationGrounds⟩
@[legal_model] def revocationGroundsMapping : LegalModel.EnumerationMapping revocationGroundsBinding :=
  { entries := [("债权债务尚未清理", [.debtsNotSettled]), ("组织清算", [.liquidatorAppliesDeregistration]),
                ("违反法定程序", [.proceduralViolation]), ("情形被依法撤销", [.underlyingGroundRevoked]),
                ("社会公共利益", [.publicInterestRestoration]), ("其他应当撤销", [.otherStatutory])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

theorem art18_six_revocation_grounds :
    revocationGrounds.length = 6 ∧
    revocationGrounds.contains .proceduralViolation = true := by decide
@[legal_model] def art20Disqualification? (breachAndDamage : Bool) : Option Nat :=
  if breachAndDamage then some 3 else none
@[legal_model] def art20Model : LegalModel (Bool → Option Nat) :=
  ⟨{ source := ⟨hainanDeregProvision 20 "1", "清算义务人未依法履行清算、申请注销登记义务，造成损害的，应当依法承担民事责任，并三年内不得担任其他市场主体的董事、监事、高级管理人员；构成犯罪的，依法追究刑事责任。"⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanDeregProvision 20 "2", "市场主体未经清算被依法注销的，其清算义务人依法承担的组织清算义务不变。"⟩, .relatedProvision, "第20条第2款明确未经清算被注销时组织清算义务不消灭。"⟩],
     conclusion := "未依法履行清算或申请注销登记义务并造成损害的，承担民事责任且 3 年内不得担任其他市场主体董事、监事、高级管理人员；未经清算被注销的，组织清算义务不变。",
     scopeNote := "3 年按公历年直接计量，不折算为 1095 天；刑事责任另行衔接。" }, art20Disqualification?⟩

theorem art20_three_year_ban_iff (b : Bool) :
    (art20Disqualification? b = some 3 ↔ b = true) ∧ 3 * 12 = 36 := by
  cases b <;> decide

/-! ## 四、点对点上位法桥接定理 -/

/-- 《公司法》注销公告与海南自贸港简易注销公示对照：海南自贸港 7 日公示 <《公司法》第240条简易注销 20 日公示 < 一般注销公告 90 日。 -/

theorem art9_seven_day_vs_company_law_notice :
    art9Timeline.expected = (7, 20, 10) ∧
    CnLaw.Semantics.CompanyDeregistration.noticeDays = 90 ∧
    7 < 20 ∧
    20 < CnLaw.Semantics.CompanyDeregistration.noticeDays := by decide

/-- 第5条 3+3 个工作日上限（6 个工作日）与《公司法》7 个工作日受理核查期限对照。 -/

theorem art5_company_review_onTime_bridge :
    CnLaw.Semantics.CompanyDeregistration.reviewOnTime 7 = true ∧
    CnLaw.Semantics.CompanyDeregistration.reviewOnTime 8 = false ∧
    art5RegistrationDeadline false false true true = 6 ∧
    art5RegistrationDeadline false false true true ≤ 7 := by decide

/-- 第13条除名公示 30 日、第16条依职权注销公示 30 日与《公司法》失联企业公告送达 30 日口径一致。 -/

theorem art13_art16_company_deemedServed_bridge :
    CnLaw.Semantics.CompanyDeregistration.deemedServed true (some 30) = true ∧
    CnLaw.Semantics.CompanyDeregistration.deemedServed true (some 29) = false ∧
    art13StrikeOffNoticeDue? ⟨2022, 3, 1⟩ = some ⟨2022, 3, 31⟩ ∧
    art16Timeline.expected.1 = 30 := by decide

/-- 第14条主体存续、第20条清算义务与 3 年任职禁止，与《公司法》注销终止后责任保留定理对接。 -/

theorem art14_art20_company_termination_preserves_liability_bridge (d : Bool) :
    let c : CnLaw.Semantics.CompanyDeregistration.Company Nat Nat := ⟨true, 0, 0⟩
    (CnLaw.Semantics.CompanyDeregistration.deregister c).active = false ∧
    (CnLaw.Semantics.CompanyDeregistration.deregister c).formerShareholders = c.formerShareholders ∧
    (CnLaw.Semantics.CompanyDeregistration.deregister c).liquidators = c.liquidators ∧
    art14AfterStrikeOff.expected = (true, true, true) ∧
    (art20Disqualification? d = some 3 ↔ d = true) ∧ 3 * 12 = 36 := by
  dsimp only
  have h := CnLaw.Semantics.CompanyDeregistration.termination_preserves_liability
    (⟨true, 0, 0⟩ : CnLaw.Semantics.CompanyDeregistration.Company Nat Nat)
  refine ⟨h.1, h.2.1, h.2.2, ?_, ?_, ?_⟩
  · decide
  · cases d <;> decide
  · decide

/-- 第1条法源依据桥接：海南自由贸易港法规须有法律规定依据且在自贸港范围内实施，方满足《立法法》第84条第3款特殊授权要件。 -/

theorem art1_hainan_ftp_local_legislation_authorization_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    art5RegistrationDeadline true true false false = 0 := by
  exact ⟨rfl, rfl, rfl⟩
end CnLaw.Semantics.Administrative.HainanFtp.MarketEntityDeregistration
