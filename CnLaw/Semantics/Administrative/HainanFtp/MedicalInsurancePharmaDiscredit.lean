import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港医疗医保医药失信惩戒若干规定》三医信用监管、严重失信名单、惩戒措施与公示修复期限（第2–12、14–15条）

- **正式法名**：《海南自由贸易港医疗医保医药失信惩戒若干规定》（海南自由贸易港法规，待全国目录补充登记键 `hainan_ftp_medical_discredit_2026`）
- **法源版本**：2025年11月27日海南省第七届人民代表大会常务委员会第二十一次会议通过，2025年11月27日海南省人民代表大会常务委员会公告第91号公布，自2026年1月1日起施行
- **阅读导航**：
  1. 第3–4条：卫生健康、医疗保障、药品监督管理部门协同信用监管，相关监管、失信认定、惩戒措施、信用修复四类信息自产生之日起二十个工作日内互通共享；
  2. 第5–8条：医疗、医保、医药三领域严重失信主体名单列入条件及“较重行政处罚”四类认定标准，含医保第6条第（三）项“造成医保基金损失且一年内被处以两次以上较重行政处罚”；
  3. 第9–11条：过惩相当原则、六项加开放性兜底的失信惩戒措施及联合惩戒结果反馈；
  4. 第12、14–15条：二十个工作日内公示、三年公示期按年计算、持续状态自行为终止日起算、再犯重新计算；公示期满的停止公示与例外；据以列入的行政处罚或刑事判决变动后三个工作日内撤销；满一年且履行完毕、消除影响、未再从重处罚且惩戒期限已届满的提前移出；
  5. 与地方备案审查越权契约及《立法法》第84条第3款海南自由贸易港法规授权根基的点对点桥接。

## 共用计算口径与模型边界
- 所有“工作日”均以整数工作日计数（`Nat`），不折算为自然日或固定小时；期限均按含本数（`≤`）处理，临界点以全称定理或闭式边界定理标定。
- 公示期“三年”与“满一年”一律采用 `Ymd.addYearsClamped?` 按公历年建模（闰日按月末钳制），严禁折算为 `1095` 或 `365` 天。
- “较重行政处罚”“情节严重”“造成医保基金损失”“一年内被处以两次以上较重行政处罚”中的事实要件由外部执法与司法认定，模型只刻画其结构组合与计数边界。
- 本模型不替代具体行政处罚裁量、刑事判决效力审查及信用修复个案审核，仅刻画条文结构、期限临界与规范衔接。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.MedicalInsurancePharmaDiscredit

open CnLaw CnLaw.LawSource CnLaw.Interpretation CnLaw.TimePeriod

/-! ## 一、法源与基础辅助常量 -/

@[legal_auxiliary "地方性法规《海南自由贸易港医疗医保医药失信惩戒若干规定》（2026-01-01施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_medical_discredit_2026" "海南自由贸易港医疗医保医药失信惩戒若干规定", "2026-01-01", .ordinary article, paragraph⟩

@[legal_auxiliary "第4条信息共享法定期限：二十个工作日纯数值常量"] def sharingDeadlineWorkdays : Nat := 20
@[legal_auxiliary "第12条名单公示法定期限：二十个工作日纯数值常量"] def publicityDeadlineWorkdays : Nat := 20
@[legal_auxiliary "第14条第2款撤销列入决定法定期限：三个工作日纯数值常量"] def revocationDeadlineWorkdays : Nat := 3
@[legal_auxiliary "第12条公示期法定年数（按年建模，不折算为天数）"] def publicityPeriodYears : Nat := 3

/-! ## 二、第3–4条：三医联动信用监管主体与信息互通共享时限 -/

@[legal_model, legal_non_action] inductive CreditSupervisor where | health | medicalSecurity | drugAdministration deriving DecidableEq, Repr
@[legal_model] def creditSupervisors : List CreditSupervisor := [.health, .medicalSecurity, .drugAdministration]

@[legal_model] def creditSupervisorsBinding : LegalModel (List CreditSupervisor) :=
  ⟨{ source := ⟨hainanProvision 3 "1", "县级以上人民政府卫生健康、医疗保障、药品监督管理部门应当按照各自职责负责对信用主体实施信用监管，依法对其严重失信行为予以惩戒。"⟩, methods := [.literal],
     conclusion := "县级以上人民政府卫生健康、医疗保障、药品监督管理部门按各自职责实施信用监管并对严重失信行为予以惩戒。",
     scopeNote := "不替代省人民政府统筹管理职能及人民银行、人民法院等单位按职责参与的规定（第3条第2款、第4条）。" }, creditSupervisors⟩

@[legal_model] def creditSupervisorsMapping : LegalModel.EnumerationMapping creditSupervisorsBinding :=
  { entries := [("卫生健康", [.health]), ("医疗保障", [.medicalSecurity]), ("药品监督管理", [.drugAdministration])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }

@[legal_model, legal_non_action] inductive CreditInfoCategory where | supervision | dishonestyDetermination | sanctionMeasure | creditRepair deriving DecidableEq, Repr
@[legal_model] def creditInfoCategories : List CreditInfoCategory := [.supervision, .dishonestyDetermination, .sanctionMeasure, .creditRepair]

@[legal_model] def creditInfoCategoriesBinding : LegalModel (List CreditInfoCategory) :=
  ⟨{ source := ⟨hainanProvision 4 "2", "省人民政府卫生健康、医疗保障、药品监督管理部门统筹管理医疗医保医药信用信息，促进医疗医保医药信用信息的互联互通互认。相关监管、失信认定、惩戒措施、信用修复等信息自产生之日起二十个工作日内实现卫生健康、医疗保障、药品监督管理部门之间互通共享。"⟩, methods := [.literal],
     conclusion := "相关监管、失信认定、惩戒措施、信用修复四类信息自产生之日起二十个工作日内实现三部门之间互通共享。",
     scopeNote := "“二十个工作日”以工作日整数计，不含自然日折算；信息产生之日为外部核定事实。" }, creditInfoCategories⟩

@[legal_model] def creditInfoCategoriesMapping : LegalModel.EnumerationMapping creditInfoCategoriesBinding :=
  { entries := [("相关监管", [.supervision]), ("失信认定", [.dishonestyDetermination]), ("惩戒措施", [.sanctionMeasure]), ("信用修复", [.creditRepair])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }

/-- 工作日期间通用判定：已在期限限额 `deadline` 个工作日内（含本数）为 `true`。 -/
@[legal_model] def withinWorkingDayLimit (deadline elapsedWorkdays : Nat) : Bool := elapsedWorkdays ≤ deadline

@[legal_model] def withinWorkingDayLimitModel : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := creditInfoCategoriesBinding.reading.source, methods := [.literal],
     supporting :=
       [⟨⟨hainanProvision 12 "1", "县级以上人民政府卫生健康、医疗保障、药品监督管理部门应当自作出列入严重失信主体名单决定之日起二十个工作日内，将严重失信主体名单通过信用中国（海南）向社会公示，公示期三年。"⟩, .relatedProvision, "第12条第1款亦以“二十个工作日”为公示期限。"⟩,
        ⟨⟨hainanProvision 14 "2", "作出列入严重失信主体名单决定的县级以上人民政府卫生健康、医疗保障、药品监督管理部门应当自收到相关生效法律文书之日起三个工作日内撤销相应信用主体的列入决定"⟩, .relatedProvision, "第14条第2款以“三个工作日”为撤销列入决定期限，同属工作日整数口径。"⟩],
     conclusion := "第4条、第12条的二十个工作日与第14条第2款的三个工作日统一按含本数工作日计数，第二十一个工作日或第四个工作日即超期。",
     scopeNote := "输入 elapsedWorkdays 从法定起算日次日起算还是当日起算属期间起算细则问题；本判定仅比较已计工作日数与上限。" }, withinWorkingDayLimit⟩

/-! ## 三、第5–8条：三领域严重失信名单列入条件与较重行政处罚标准 -/

@[legal_model, legal_non_action] inductive CreditDomain where | medicalHealth | medicalSecurity | pharmaceutical deriving DecidableEq, Repr
@[legal_model] def creditDomains : List CreditDomain := [.medicalHealth, .medicalSecurity, .pharmaceutical]

@[legal_model] def creditDomainsBinding : LegalModel (List CreditDomain) :=
  ⟨{ source := ⟨hainanProvision 2 "1", "本规定所称信用主体，是指从事医疗卫生、医疗保障和医药研发、生产、流通等相关活动的自然人、法人和非法人组织。"⟩, methods := [.literal, .systematic],
     supporting :=
       [⟨⟨hainanProvision 5 "1", "信用主体违反医疗卫生领域法律法规规定，有下列情形之一的，由县级以上人民政府卫生健康主管部门依法将其列入严重失信主体名单："⟩, .relatedProvision, "第5条对应医疗卫生领域。"⟩,
        ⟨⟨hainanProvision 6 "1", "信用主体违反医保领域法律法规规定，有下列情形之一的，由县级以上人民政府医疗保障主管部门依法将其列入严重失信主体名单："⟩, .relatedProvision, "第6条对应医保领域。"⟩,
        ⟨⟨hainanProvision 7 "1", "信用主体违反医药领域法律法规规定，有下列情形之一的，由县级以上人民政府药品监督管理部门依法将其列入严重失信主体名单："⟩, .relatedProvision, "第7条对应医药领域。"⟩],
     conclusion := "第2条将信用主体活动分为医疗卫生、医疗保障、医药研发生产流通三类，分别对应第5、6、7条的分领域名单规则。",
     scopeNote := "“医药研发”在映射中代表第7条“医药领域”全部研发、生产、流通活动。" }, creditDomains⟩

@[legal_model] def creditDomainsMapping : LegalModel.EnumerationMapping creditDomainsBinding :=
  { entries := [("医疗卫生", [.medicalHealth]), ("医疗保障", [.medicalSecurity]), ("医药研发", [.pharmaceutical])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }

@[legal_model, legal_non_action] inductive HeavyPenaltyKind where | aggravatedFine | revokeLicenseOrQualification | restrictProductionOrClose | otherStatutoryHeavyPenalty deriving DecidableEq, Repr
@[legal_model] def heavyPenaltyKinds : List HeavyPenaltyKind := [.aggravatedFine, .revokeLicenseOrQualification, .restrictProductionOrClose, .otherStatutoryHeavyPenalty]

@[legal_model] def heavyPenaltyKindsBinding : LegalModel (List HeavyPenaltyKind) :=
  ⟨{ source := ⟨hainanProvision 8 "1", "本规定第五条、第六条、第七条所称较重行政处罚包括：　　（一）依照行政处罚裁量基准，按照从重处罚原则处以罚款；　　（二）吊销许可证件、执业资格；　　（三）限制开展生产经营活动、责令停产停业、责令关闭、限制从业；　　（四）法律法规规定的其他较重行政处罚。"⟩, methods := [.literal],
     conclusion := "较重行政处罚包括从重罚款、吊销许可证件或执业资格、限制生产经营或责令停产停业关闭限制从业，以及其他法定较重处罚四类。",
     scopeNote := "第8条为第5–7条各“被处以较重行政处罚的”提供统一认定口径，不自行设定具体处罚幅度。" }, heavyPenaltyKinds⟩

@[legal_model] def heavyPenaltyKindsMapping : LegalModel.EnumerationMapping heavyPenaltyKindsBinding :=
  { entries := [("按照从重处罚", [.aggravatedFine]), ("吊销许可证件", [.revokeLicenseOrQualification]), ("责令停产停业", [.restrictProductionOrClose]), ("其他较重行政处罚", [.otherStatutoryHeavyPenalty])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }

/-- 第5–7条严重失信主体名单列入的通用逻辑：构成犯罪被判处刑罚或免予刑事处罚，或违反各条明列情形被处以较重行政处罚。 -/
@[legal_model] def seriousDishonestyListing (criminalPenaltyOrExemption violationEnumerated heavierAdministrativePenalty : Bool) : Bool :=
  criminalPenaltyOrExemption || (violationEnumerated && heavierAdministrativePenalty)

@[legal_model] def seriousDishonestyListingModel : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 5 "1", "信用主体违反医疗卫生领域法律法规规定，有下列情形之一的，由县级以上人民政府卫生健康主管部门依法将其列入严重失信主体名单："⟩, methods := [.literal, .systematic],
     supporting :=
       [⟨⟨hainanProvision 6 "1", "信用主体违反医保领域法律法规规定，有下列情形之一的，由县级以上人民政府医疗保障主管部门依法将其列入严重失信主体名单："⟩, .relatedProvision, "第6条对医保领域采用“构成犯罪”与“被处以较重行政处罚”并列的相同列入结构。"⟩,
        ⟨⟨hainanProvision 7 "1", "信用主体违反医药领域法律法规规定，有下列情形之一的，由县级以上人民政府药品监督管理部门依法将其列入严重失信主体名单："⟩, .relatedProvision, "第7条对医药领域采用相同并列列入结构。"⟩],
     conclusion := "三领域名单均以“构成犯罪被判处刑罚或者免予刑事处罚”独立列入，或以“明列违法情形＋被处以较重行政处罚”并列列入；未达较重行政处罚且未构成犯罪的，不列入。",
     scopeNote := "各条兜底项“性质恶劣、情节严重、社会危害较大”仍要求被处以较重行政处罚（第5条第（十一）项、第6条第（六）项、第7条第（十）项），故统一归入“明列情形＋较重处罚”合取项。" }, seriousDishonestyListing⟩

/-- 第6条第（三）项专有列入条件：实施骗取医保基金支出以外的其他违法违规行为，造成医保基金损失，一年内被处以两次以上较重行政处罚。 -/
@[legal_model] def art6Item3Listed (outsideFundFraud fundLoss : Bool) (penaltiesWithinOneYear : Nat) : Bool :=
  outsideFundFraud && fundLoss && decide (2 ≤ penaltiesWithinOneYear)

@[legal_model] def art6Item3ListedModel : LegalModel (Bool → Bool → Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 6 "3", "信用主体违反医保领域法律法规规定，有下列情形之一的，由县级以上人民政府医疗保障主管部门依法将其列入严重失信主体名单：　　（一）构成犯罪，被判处刑罚或者免予刑事处罚的；　　（二）骗取医保基金支出，或者以骗取医保基金为目的，造成医保基金损失，被处以较重行政处罚的；　　（三）实施除骗取医保基金支出以外的其他违法违规行为，造成医保基金损失，一年内被处以两次以上较重行政处罚的；　　（四）以低于成本的药品采购报价竞标，或者以欺诈、串通投标、滥用市场支配地位等方式竞标药品采购，被处以较重行政处罚的；　　（五）使用他人医疗保障凭证冒名就医、购药，被处以较重行政处罚的；　　（六）其他违反医保领域法律法规规定，性质恶劣、情节严重、社会危害较大的违法行为，被处以较重行政处罚的。"⟩, methods := [.literal],
     conclusion := "第6条第（三）项须同时满足：属于骗取医保基金支出以外的其他违法违规行为、造成医保基金损失、一年内被处以两次以上较重行政处罚；“两次以上”含本数。",
     scopeNote := "“一年内”的时间窗口及行政处罚次数由医保执法记录外部核定；本模型只计次数阈值，未将骗取医保基金支出行为本身混入本项。" }, art6Item3Listed⟩

theorem seriousDishonestyListing_iff (c v h : Bool) :
    seriousDishonestyListing c v h = true ↔ c = true ∨ (v = true ∧ h = true) := by
  unfold seriousDishonestyListing; cases c <;> cases v <;> cases h <;> decide

theorem seriousDishonestyListing_crime_without_heavy (v : Bool) : seriousDishonestyListing true v false = true := by rfl

theorem art6Item3_requires_all_elements (outsideFundFraud fundLoss : Bool) (n : Nat) :
    art6Item3Listed outsideFundFraud fundLoss n = true ↔ outsideFundFraud = true ∧ fundLoss = true ∧ 2 ≤ n := by
  unfold art6Item3Listed; cases outsideFundFraud <;> cases fundLoss <;> simp

theorem art6Item3_threshold_boundary :
    art6Item3Listed true true 1 = false ∧ art6Item3Listed true true 2 = true ∧ art6Item3Listed true true 3 = true ∧
    art6Item3Listed false true 2 = false ∧ art6Item3Listed true false 2 = false := by decide

theorem art6Item3_composes_with_listing :
    art6Item3Listed true true 2 = true ∧ seriousDishonestyListing false (art6Item3Listed true true 2) true = true := by
  exact ⟨rfl, rfl⟩

/-! ## 四、第9–11条：失信惩戒措施、过惩相当与联合惩戒反馈 -/

@[legal_model, legal_non_action] inductive DiscreditMeasure where
  | noPriorityFacilities | keySupervisionTarget | restrictFiscalSupport | creditDeductionOrDowngrade
  | restrictGovernmentProjectsOrRaiseDeposit | restrictAwardsOrRevokeHonors | otherStatutoryMeasure deriving DecidableEq, Repr

@[legal_model] def discreditMeasures : List DiscreditMeasure :=
  [.noPriorityFacilities, .keySupervisionTarget, .restrictFiscalSupport, .creditDeductionOrDowngrade, .restrictGovernmentProjectsOrRaiseDeposit, .restrictAwardsOrRevokeHonors, .otherStatutoryMeasure]

@[legal_model] def discreditMeasuresBinding : LegalModel (List DiscreditMeasure) :=
  ⟨{ source := ⟨hainanProvision 9 "1", "对严重失信主体，除按照医疗医保医药领域法律法规规定采取市场或行业禁入（退出）、职业禁入或限制从业、限制任职、解除医保协议、取消资格等惩戒措施外，还可以采取下列失信惩戒措施：　　（一）在行政管理和公共服务中，不适用优先审评审批、告知承诺等便利措施；　　（二）列为重点监管对象，加大日常监管和查验力度，提高随机抽查的比例和频次；　　（三）限制享受政府优惠政策支持，限制申请财政性资金项目；　　（四）在公共资源交易中予以信用减分、降低信用等次；　　（五）限制参与政府投资或者政府与社会资本合作的建设项目，或者予以提高保证金比例；　　（六）限制参与表彰奖励，取消参加评先评优资格，撤销相关荣誉；　　（七）法律法规规定的其他措施。"⟩, methods := [.literal],
     conclusion := "在医疗医保医药领域既有市场或行业禁入、职业禁入或限制从业、限制任职、解除医保协议、取消资格等惩戒措施之外，第9条另列六项失信惩戒措施并以第（七）项开放性兜底，共 6+1 项。",
     scopeNote := "第9条未穷尽列举具体执行方式（如降低几等、提高保证金比例幅度），须由配套规范裁量并与第10条过惩相当原则衔接。" }, discreditMeasures⟩

@[legal_model] def discreditMeasuresMapping : LegalModel.EnumerationMapping discreditMeasuresBinding :=
  { entries := [("优先审评审批", [.noPriorityFacilities]), ("列为重点监管对象", [.keySupervisionTarget]), ("限制享受政府优惠政策", [.restrictFiscalSupport]), ("降低信用等次", [.creditDeductionOrDowngrade]), ("提高保证金比例", [.restrictGovernmentProjectsOrRaiseDeposit]), ("限制参与表彰奖励", [.restrictAwardsOrRevokeHonors]), ("规定的其他措施", [.otherStatutoryMeasure])],
    termsPresent := by decide, distinctTerms := by decide, distinctValues := by decide, complete := by decide }

/-- 第10条惩戒措施法定化、关联性与过惩相当原则。 -/
@[legal_model] def art10LawfulDetermination (statedInDecision relatedToConduct commensurate : Bool) : Bool :=
  statedInDecision && relatedToConduct && commensurate

@[legal_model] def art10LawfulDeterminationModel : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 10 "1", "作出列入严重失信主体名单决定的部门应当在决定中列明对严重失信主体采取的失信惩戒措施。　　对严重失信主体采取失信惩戒措施应当与其失信行为相关联，与其失信行为的性质、情节以及社会影响程度相适应，采取轻重适度的失信惩戒措施，确保过惩相当。"⟩, methods := [.literal, .systematic],
     conclusion := "有效惩戒决定须同时满足：在决定中列明惩戒措施、措施与失信行为相关联、措施与行为性质情节及社会影响程度相适应（过惩相当）。",
     scopeNote := "“相适应”“轻重适度”的实质裁量属外部核定，模型仅以三要件合取刻画法定约束结构。" }, art10LawfulDetermination⟩

/-- 第11条联合惩戒与结果反馈义务：对已列入的严重失信主体须采取联合惩戒措施并向作出列入决定的部门反馈。 -/
@[legal_model] def art11JointSanctionFeedback (listed sanctionTaken feedbackSent : Bool) : Bool := !listed || (sanctionTaken && feedbackSent)

@[legal_model] def art11JointSanctionFeedbackModel : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 11 "1", "县级以上人民政府卫生健康、医疗保障、药品监督管理部门应当对严重失信主体及时采取联合失信惩戒措施，并向作出列入严重失信主体名单决定的部门反馈结果。"⟩, methods := [.literal, .systematic],
     conclusion := "已列入名单的，联合惩戒合规须同时完成措施实施与向作出列入决定部门的结果反馈；未列入时该义务不触发。",
     scopeNote := "“及时”的具体时限未由本条明定，须结合第4条信息共享时限及配套细则核定。" }, art11JointSanctionFeedback⟩

theorem art9Art10Art11_measures_and_feedback :
    discreditMeasures.length = 7 ∧ art10LawfulDetermination true true true = true ∧ art10LawfulDetermination true false true = false ∧
    art11JointSanctionFeedback true true true = true ∧ art11JointSanctionFeedback true true false = false ∧ art11JointSanctionFeedback false false false = true := by decide

/-! ## 五、第12、14–15条：公示期限、撤销列入与提前移出 -/

/-- 第12条公示期限起算与三年届满计算：优先按再犯认定日重新计算；否则行为持续的，自严重失信行为终止日起算（终止日未查明时返回 `none`）；否则自列入决定日起算并加三年。 -/
@[legal_model] def art12PublicityWindow? (decisionDate : Ymd) (conductOngoing : Bool)
    (terminationDate newRecurrenceDate : Option Ymd) : Option (Ymd × Ymd) :=
  let start? : Option Ymd :=
    match newRecurrenceDate with | some d => some d | none => if conductOngoing then terminationDate else some decisionDate
  match start? with | none => none | some s => (s.addYearsClamped? publicityPeriodYears).map (fun e => (s, e))

@[legal_model] def art12PublicityWindowModel : LegalModel (Ymd → Bool → Option Ymd → Option Ymd → Option (Ymd × Ymd)) :=
  ⟨{ source := ⟨hainanProvision 12 "2", "公示期限自作出列入严重失信主体名单决定之日起计算；据以作出决定的严重失信行为处于持续状态的，公示期限自严重失信行为终止之日起计算。在公示期间再次发生应当被列入严重失信主体名单情形的，公示期限自新发生情形认定之日起重新计算。公示期限届满后不得再行公示。"⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨hainanProvision 12 "1", "县级以上人民政府卫生健康、医疗保障、药品监督管理部门应当自作出列入严重失信主体名单决定之日起二十个工作日内，将严重失信主体名单通过信用中国（海南）向社会公示，公示期三年。"⟩, .relatedProvision, "第12条第1款明定二十个工作日内公示且公示期三年。"⟩],
     conclusion := "公示期三年自列入决定之日或持续行为终止之日或新发生情形认定之日起按公历年计算；持续行为终止日缺失时 fail-closed 返回 none；再犯时优先适用重新计算起点。",
     scopeNote := "公示期届满日当日是否仍属公示期间（含本数或次日起算）未细化，本文仅输出起止日期；公示期限届满后不得再行公示。" }, art12PublicityWindow?⟩

/-- 第14条第1款公示期届满后停止公示与解除惩戒措施的二元结果。 -/
@[legal_auxiliary "第14条第1款公示期届满后停止公示与解除惩戒措施的结构化结果表示"]
structure ExpiryLiftOutcome where
  stopPublicity : Bool
  liftSanctionNow : Bool
  deferToActualSanctionPeriod : Bool
  deriving DecidableEq, Repr

@[legal_model] def art14ExpiryOutcome? (publicityExpired confirmedByListingDepartment sanctionPeriodExpired : Bool) : Option ExpiryLiftOutcome :=
  if !publicityExpired || !confirmedByListingDepartment then none
  else if sanctionPeriodExpired then some { stopPublicity := true, liftSanctionNow := true, deferToActualSanctionPeriod := false }
  else some { stopPublicity := true, liftSanctionNow := false, deferToActualSanctionPeriod := true }

@[legal_model] def art14ExpiryOutcomeModel : LegalModel (Bool → Bool → Bool → Option ExpiryLiftOutcome) :=
  ⟨{ source := ⟨hainanProvision 14 "1", "信用主体被列入严重失信主体名单的公示期届满，经作出列入严重失信主体名单决定的县级以上人民政府卫生健康、医疗保障、药品监督管理部门确认，停止公示相关信息，并解除相应失信惩戒措施。但是，依照法律法规规定实施相应失信惩戒措施期限尚未届满的，按照实际期限执行。"⟩, methods := [.literal],
     conclusion := "公示期届满且经原列入决定部门确认后应停止公示：惩戒期限已届满的同步解除惩戒；惩戒期限尚未届满的停止公示但惩戒按实际期限继续执行；未届满或未确认的不触发该条效果。",
     scopeNote := "“确认”为依申请或依职权的外部行政确认事实；未确认时保持 fail-closed。" }, art14ExpiryOutcome?⟩

/-- 第14条第2款：据以列入的行政处罚决定或刑事判决发生法定变动时，收到生效法律文书后三个工作日内应当撤销列入决定。 -/
@[legal_model] def art14MustRevoke (invalidatingEvent effectiveInstrumentReceived : Bool) : Bool := invalidatingEvent && effectiveInstrumentReceived

@[legal_model] def art14MustRevokeModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 14 "2", "列入严重失信主体名单所依据的行政处罚决定被变更导致不再具有列入情形、停止执行、被撤销、被确认违法或者无效，或者所依据的刑事判决被撤销的，作出列入严重失信主体名单决定的县级以上人民政府卫生健康、医疗保障、药品监督管理部门应当自收到相关生效法律文书之日起三个工作日内撤销相应信用主体的列入决定，停止公示相关信息，按照程序解除相关失信惩戒措施，并将相关情况以书面形式（含电子文书）告知信用主体。"⟩, methods := [.literal],
     conclusion := "据以列入的行政处罚决定被变更致不再具有列入情形、停止执行、被撤销、被确认违法或无效，或刑事判决被撤销，且已收到相关生效法律文书的，应当自收到之日起三个工作日内撤销列入决定、停止公示、解除惩戒并书面告知。",
     scopeNote := "五种变动事由统一以外部生效法律文书为准；未收到生效法律文书不启动三个工作日期间。" }, art14MustRevoke⟩

/-- 第15条提前移出：被认定为严重失信主体满一年，在公示期届满前且失信惩戒措施期限已届满，并同时满足履行完毕、消除危害后果和不良影响、未再被处以较重行政处罚或被追究刑事责任。 -/
@[legal_model] def art15EarlyRemovalEligible (listedDate applicationDate : Ymd)
    (publicityNotExpired dutiesPerformed harmsEliminated noRepeatHeavyPenalty noRepeatCriminalLiability sanctionPeriodExpired : Bool) : Bool :=
  applicationDate.valid &&
  (match listedDate.addYearsClamped? 1 with | some due => due.le applicationDate | none => false) &&
  publicityNotExpired && dutiesPerformed && harmsEliminated && noRepeatHeavyPenalty && noRepeatCriminalLiability && sanctionPeriodExpired

@[legal_model] def art15EarlyRemovalEligibleModel : LegalModel (Ymd → Ymd → Bool → Bool → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 15 "1", "信用主体被认定为严重失信主体满一年，且符合下列条件的，可以在公示期届满前通过信用中国（海南）等平台向作出列入严重失信主体名单决定的县级以上人民政府卫生健康、医疗保障、药品监督管理部门申请提前移出：　　（一）相关责任义务已经履行完毕；　　（二）已经主动消除危害后果和不良影响；　　（三）未再因违法从事医疗医保医药活动被处以较重行政处罚或者被追究刑事责任。"⟩, methods := [.literal, .systematic],
     supporting := [⟨⟨hainanProvision 15 "2", "依照法律法规规定，实施相应失信惩戒措施期限尚未届满的，不得申请提前移出。"⟩, .relatedProvision, "第15条第2款设惩戒期限届满的绝对禁止条件。"⟩],
     conclusion := "提前移出须同时满足：自认定之日起满一年（按公历年加一年计算）、仍在公示期内、责任义务履行完毕、主动消除危害后果和不良影响、未再被处以较重行政处罚且未被追究刑事责任、相应惩戒措施期限已届满；任一要件缺失均不得提前移出。",
     scopeNote := "“满一年”以认定日加一年按公历年计算（闰日按月末钳制）；“公示期届满前”与“惩戒期限届满”的冲突由第15条第2款优先阻断。" }, art15EarlyRemovalEligible⟩

theorem workday_limits_boundary :
    withinWorkingDayLimit sharingDeadlineWorkdays 20 = true ∧ withinWorkingDayLimit sharingDeadlineWorkdays 21 = false ∧
    withinWorkingDayLimit publicityDeadlineWorkdays 20 = true ∧ withinWorkingDayLimit publicityDeadlineWorkdays 21 = false ∧
    withinWorkingDayLimit revocationDeadlineWorkdays 3 = true ∧ withinWorkingDayLimit revocationDeadlineWorkdays 4 = false := by decide

theorem art12_publicity_windows :
    art12PublicityWindow? ⟨2026, 1, 1⟩ false none none = some (⟨2026, 1, 1⟩, ⟨2029, 1, 1⟩) ∧
    art12PublicityWindow? ⟨2026, 1, 1⟩ true (some ⟨2026, 6, 1⟩) none = some (⟨2026, 6, 1⟩, ⟨2029, 6, 1⟩) ∧
    art12PublicityWindow? ⟨2026, 1, 1⟩ true (some ⟨2026, 6, 1⟩) (some ⟨2027, 3, 1⟩) = some (⟨2027, 3, 1⟩, ⟨2030, 3, 1⟩) ∧
    art12PublicityWindow? ⟨2026, 1, 1⟩ true none none = none ∧
    art12PublicityWindow? ⟨2028, 2, 29⟩ false none none = some (⟨2028, 2, 29⟩, ⟨2031, 2, 28⟩) := by decide

theorem art14_expiry_and_revocation_branches :
    art14ExpiryOutcome? true true false = some ⟨true, false, true⟩ ∧ art14ExpiryOutcome? true true true = some ⟨true, true, false⟩ ∧
    art14ExpiryOutcome? true false true = none ∧ art14ExpiryOutcome? false true true = none ∧
    art14MustRevoke true true = true ∧ art14MustRevoke true false = false ∧ art14MustRevoke false true = false := by decide

theorem art15_full_year_boundary :
    art15EarlyRemovalEligible ⟨2026, 1, 1⟩ ⟨2027, 1, 1⟩ true true true true true true = true ∧
    art15EarlyRemovalEligible ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ true true true true true true = false ∧
    art15EarlyRemovalEligible ⟨2026, 1, 1⟩ ⟨2027, 2, 29⟩ true true true true true true = false := by decide

theorem art15_invalid_application_date_false (a b : Ymd) (p d h nh nc s : Bool)
    (hInv : b.valid = false) :
    art15EarlyRemovalEligible a b p d h nh nc s = false := by
  simp [art15EarlyRemovalEligible, hInv]

theorem art15_unexpired_sanction_always_blocks (a b : Ymd) (p d h nh nc : Bool) :
    art15EarlyRemovalEligible a b p d h nh nc false = false := by
  unfold art15EarlyRemovalEligible; simp

/-! ## 六、法条级点对点上位法桥接定理 -/

/-- 点对点桥接定理 1（第8–10条惩戒设定 ↔ 《行政处罚法》第12、14条地方备案审查契约与《立法法》第93条第6款权利减损约束）：省级地方性法规的许可吊销（非营业执照）与限制从业条款，补充设定程序完备时通过越权审查，未履行程序则触发缺陷；地方性法规不因减损权利本身触发仅针对规章与规范性文件的权利减损缺陷，而地方政府规章同等条款被标出。 -/
theorem art8_art10_local_legislation_and_penalty_bridge :
    let upper : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UpperPenaltyFrame :=
      { upperAlreadyPrescribes := false, allowedKinds := [], upperFineMinFen := 0, upperFineMaxFen := 0, ruleFineCapFen := none }
    let permitClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .revokeOtherPermit, behaviorWithinUpper := true, localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true }
    let procedureMissingClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { permitClause with supplementalProcedureOk := false }
    let rightsClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.RightsAndHukouClause :=
      { reducesRightsOrAddsObligations := true, hasUpperStatutoryBasis := false, addsHukouOnlyBarrier := false, hukouExplicitlyAuthorizedByUpperLaw := false }
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause .provincialLocalRegulation upper permitClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause .provincialLocalRegulation upper procedureMissingClause = [.missingSupplementalPenaltyProc] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.localRegPenaltyKindAllowed .revokeBusinessLicense = false ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkRightsAndHukouClause .provincialLocalRegulation rightsClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkRightsAndHukouClause .provincialGovRule rightsClause = [.unbackedRightsRestriction] ∧
    art10LawfulDetermination true true true = true := by decide

/-- 点对点桥接定理 2（《立法法》第84条第3款海南自由贸易港法规授权根基 ↔ 第2、6、7条三医信用惩戒规则）：海南自由贸易港法规须以法律规定为授权依据并仅在自贸港范围内实施；第6条第（三）项并列条件可纳入第5–7条统一列入结构。 -/
theorem art84_hainan_ftp_authorization_and_art6_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    seriousDishonestyListing false (art6Item3Listed true true 2) true = true := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.Administrative.HainanFtp.MedicalInsurancePharmaDiscredit
