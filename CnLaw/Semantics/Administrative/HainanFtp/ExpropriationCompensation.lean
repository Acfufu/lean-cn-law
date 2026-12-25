import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Economic.ForeignInvestment.Regime
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港征收征用条例》征收补偿与应急征用全链条

- **正式法名**：《海南自由贸易港征收征用条例》（海南自由贸易港法规，待补充全国目录键 `hainan_ftp_expropriation_2022`）
- **法源版本**：2021年12月1日海南省第六届人民代表大会常务委员会第三十一次会议通过，海南省人民代表大会常务委员会公告第105号公布，自2022年1月1日起施行
- **阅读导航**：第7条旧住宅区拆除重建“双90%”签约征收门槛；第12条市场价补偿下限与第15条三个月内全额支付及迟延利息（以月数3计量，不折算固定天数）；第16、18、21条应急征用补充性、最小侵害、凭证48小时内补发、30个工作日补偿建议与15个工作日补偿决定；第22条毁损可修复与灭失不可修复两档补偿分支；《外商投资法》第20条`takingCheck`与《立法法》第84条第3款`art84SpecialAuthorizedRegValid`点对点桥接。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.ExpropriationCompensation

open CnLaw CnLaw.LawSource CnLaw.Interpretation CnLaw.Organization CnLaw.TimePeriod
open CnLaw.Semantics.ForeignInvestment.Regime

/-! ## 一、法源定位与期限常量 -/
@[legal_auxiliary "《海南自由贸易港征收征用条例》（2022-01-01施行）待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_expropriation_2022" "海南自由贸易港征收征用条例",
   "2022-01-01", .ordinary article, paragraph⟩
@[legal_auxiliary "第15条补偿费全额支付的法定月数（以月数3计量，不折算固定天数）"]
def art15PaymentMonths : Nat := 3
@[legal_auxiliary "第15条补偿费三个月支付期限的期限规格"]
def art15PaymentPeriod : PeriodSpec := .months art15PaymentMonths
@[legal_auxiliary "第18条特别紧急情况下应急征用凭证补发的法定小时上限"]
def art18VoucherMakeUpHours : Nat := 48
@[legal_auxiliary "第21条返还交接结束后提出征用补偿建议的法定工作日上限"]
def art21ProposalWorkingDays : Nat := 30
@[legal_auxiliary "第21条补偿金额确定后作出征用补偿决定的法定工作日上限"]
def art21DecisionWorkingDays : Nat := 15

/-! ## 二、第7条：旧住宅区拆除重建“双90%”签约征收门槛 -/

/-- 面积与人数双占比均不低于90%（以9/10整数交叉相乘判定，避免浮点误差）；任一基数缺失时fail-closed返回`false`。 -/
@[legal_model] def doubleNinetyThreshold (signedArea totalArea signedOwners totalOwners : Nat) : Bool :=
  totalArea != 0 && totalOwners != 0 &&
    decide (signedArea * 10 ≥ totalArea * 9 ∧ signedOwners * 10 ≥ totalOwners * 9)
@[legal_model] def doubleNinetyThresholdModel :
    LegalModel (Nat → Nat → Nat → Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 7 "1",
       "对城市更新中旧住宅区拆除重建项目，已签订补偿协议的专有部分面积和业主人数占比均不低于百分之九十的，市、县、自治县人民政府可以按照法律、行政法规及本条例有关规定对未签约部分房屋实施征收。"⟩
     methods := [.literal]
     conclusion := "已签订补偿协议的专有部分面积占比与业主人数占比均不低于百分之九十时，方可对未签约部分房屋实施征收；两项比例须同时达标。"
     scopeNote := "以整数交叉相乘 signedArea×10 ≥ totalArea×9 且 signedOwners×10 ≥ totalOwners×9 表达百分之九十，避免浮点误差并覆盖恰好百分之九十的端点。"
     assumptions := ["面积与人数以同一征收项目核定基数计量，分母为零时返回 false。"]
     externalFacts := ["已签订补偿协议的专有部分面积、专有部分总面积、已签约业主人数与业主总人数。"] },
   doubleNinetyThreshold⟩
theorem double_ninety_boundary :
    doubleNinetyThreshold 9 10 9 10 = true ∧
    doubleNinetyThreshold 9 10 8 10 = false ∧
    doubleNinetyThreshold 8 10 9 10 = false ∧
    doubleNinetyThreshold 0 0 0 0 = false := by
  decide

/-! ## 三、第12条市场价补偿下限与第15条三个月内全额支付 -/
@[legal_model] def art12CompensationFloorMet (compensation marketPrice : Nat) : Bool :=
  decide (compensation ≥ marketPrice)
@[legal_model] def art12CompensationFloorModel : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 12 "1",
       "对被征收房屋及其他不动产价值的补偿，不得低于征收决定公告之日被征收房屋及其他不动产类似不动产的市场价格。被征收房屋及其他不动产的价值，由具有相应资质的不动产价格评估机构评估确定。"⟩
     methods := [.literal]
     conclusion := "补偿金额不得低于征收决定公告之日类似不动产的市场价格；等于市场价格即满足下限。"
     scopeNote := "仅判定补偿是否低于市场价下限，不替代评估机构对市场价格的评估程序；评估价格未定时不得推定达标。"
     externalFacts := ["征收决定公告日类似不动产市场价格；具有相应资质的评估机构确定的被征收不动产价值。"] },
   art12CompensationFloorMet⟩
theorem art12_floor_boundary :
    art12CompensationFloorMet 100 100 = true ∧
    art12CompensationFloorMet 120 100 = true ∧
    art12CompensationFloorMet 99 100 = false := by
  decide

/-- 第15条补偿费支付状态分类。 -/
@[legal_auxiliary "第15条补偿费支付状态分类结果"]
inductive PaymentStatus where
  | onTimeInFull
  | delayedWithInterest
  | incomplete
  deriving DecidableEq, Repr
@[legal_model] def art15PaymentOverdue (elapsedMonths : Nat) : Bool :=
  decide (art15PaymentMonths < elapsedMonths)
@[legal_model] def art15PaymentStatus (paidInFull : Bool) (elapsedMonths : Nat) : PaymentStatus :=
  if !paidInFull then .incomplete
  else if art15PaymentOverdue elapsedMonths then .delayedWithInterest
  else .onTimeInFull
@[legal_model] def art15PaymentStatusModel : LegalModel (Bool → Nat → PaymentStatus) :=
  ⟨{ source := ⟨hainanProvision 15 "1",
       "集体土地、国有土地上房屋的征收补偿费应当在补偿协议约定的期限内或者征地补偿安置决定、房屋征收补偿决定公告发布之日起三个月内全额支付到位。发生迟延的，支付的补偿应当包括法律法规和政策规定的适当利息。"⟩
     methods := [.literal]
     conclusion := "补偿费应在协议约定期限或决定公告发布之日起三个月内全额支付；三个月以月数3计，超过3个月支付的转入迟延加计适当利息状态，未全额支付为未履行完毕。"
     scopeNote := "以 PeriodSpec.months 3 计量法定三个月，严禁折算为固定天数；协议另行约定期限时从其约定。"
     assumptions := ["elapsedMonths 为自协议期限届满或决定公告发布之月起经过的整月数。"]
     externalFacts := ["补偿是否全额支付到位；实际经过月数；协议约定期限是否另行约定。"] },
   art15PaymentStatus⟩
theorem art15_payment_period_months :
    art15PaymentPeriod = .months 3 ∧ art15PaymentMonths = 3 ∧
      art15PaymentStatus true 3 = .onTimeInFull := by
  decide
theorem art15_payment_status_boundaries :
    art15PaymentStatus true 3 = .onTimeInFull ∧
    art15PaymentStatus true 4 = .delayedWithInterest ∧
    art15PaymentStatus false 3 = .incomplete := by
  decide

/-! ## 四、第16条：应急征用补充性与最小侵害原则 -/
@[legal_auxiliary "第16条紧急征用递进阶段分类结果"]
inductive EmergencyAcquisitionStep where
  | reserveCall
  | emergencyProcurement
  | expropriation
  deriving DecidableEq, Repr
@[legal_model] def requisitionSteps : List EmergencyAcquisitionStep :=
  [.reserveCall, .emergencyProcurement, .expropriation]
@[legal_model] def requisitionStepsBinding : LegalModel (List EmergencyAcquisitionStep) :=
  ⟨{ source := ⟨hainanProvision 16 "1",
       "因抢险救灾、疫情防控等紧急需要，征用实施单位在调用现有储备资源、紧急采购后，仍无法满足紧急需要的，可以依法对组织、个人所有的不动产、动产实施征用。"⟩
     methods := [.literal]
     conclusion := "应急征用遵循“调用现有储备资源、紧急采购、实施征用”的递进顺序，仅在调用储备与紧急采购后仍无法满足紧急需要时方可征用。"
     scopeNote := "补充性要件为征用启动的必要前提，非充分条件；其他法定要件仍须个案核定。"
     externalFacts := ["是否已调用现有储备资源；调用后是否仍不足；是否已紧急采购；采购后是否仍不足。"] },
   requisitionSteps⟩
@[legal_model] def requisitionStepsMapping :
    LegalModel.EnumerationMapping requisitionStepsBinding :=
  { entries :=
      [("现有储备资源", [.reserveCall]),
       ("紧急采购", [.emergencyProcurement]),
       ("实施征用", [.expropriation])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def mayEmergencyRequisition (reserveCalled stillInsufficientAfterReserve
    procurementMade stillInsufficientAfterProcurement : Bool) : Bool :=
  reserveCalled && stillInsufficientAfterReserve && procurementMade && stillInsufficientAfterProcurement
@[legal_model] def mayEmergencyRequisitionModel :
    LegalModel (Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 16 "1",
       "因抢险救灾、疫情防控等紧急需要，征用实施单位在调用现有储备资源、紧急采购后，仍无法满足紧急需要的，可以依法对组织、个人所有的不动产、动产实施征用。"⟩
     methods := [.literal]
     conclusion := "调用现有储备资源且仍不足、紧急采购且仍不足四项条件须同时成立，方进入可以依法实施征用的判断。"
     scopeNote := "调用储备或紧急采购任一环节足以满足紧急需要时，不得启动征用。"
     externalFacts := ["调用现有储备资源后是否仍无法满足紧急需要；紧急采购后是否仍无法满足紧急需要。"] },
   mayEmergencyRequisition⟩
theorem emergency_requisition_precondition_boundary :
    mayEmergencyRequisition true true true true = true ∧
    mayEmergencyRequisition true false true true = false ∧
    mayEmergencyRequisition true true false true = false ∧
    mayEmergencyRequisition true true true false = false := by
  decide
@[legal_model] def leastRestrictiveChoiceValid (multipleMeansAvailable choseMostProtective : Bool) : Bool :=
  !multipleMeansAvailable || choseMostProtective
@[legal_model] def leastRestrictiveChoiceModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 16 "2",
       "征用组织、个人的不动产、动产应当与紧急情况可能造成社会危害的性质、程度和范围相适应。征用实施单位有多种方式可以选择应对紧急需要的，应当选择有利于最大限度保护组织、个人权益的方式。"⟩
     methods := [.literal]
     conclusion := "存在多种应对方式时，必须选择有利于最大限度保护组织、个人权益的方式；不存在替代方式时该选择要件不额外阻断。"
     scopeNote := "最小侵害原则的实质判断依赖个案手段比较，此处仅刻画“有多种方式可选时不得择权受损方式”的形式条件。"
     externalFacts := ["是否存在多种可以应对紧急需要的方式；所选方式是否最有利于保护组织、个人权益；征用是否与危害性质、程度和范围相适应。"] },
   leastRestrictiveChoiceValid⟩
theorem least_restrictive_choice_boundary :
    leastRestrictiveChoiceValid true true = true ∧
    leastRestrictiveChoiceValid true false = false ∧
    leastRestrictiveChoiceValid false false = true := by
  decide

/-! ## 五、第18条：应急征用凭证当场发出或48小时内补发 -/
@[legal_auxiliary "第18条应急征用凭证发出方式分类结果"]
inductive EmergencyVoucherMode where
  | onSite
  | within48Hours
  deriving DecidableEq, Repr
@[legal_model] def emergencyVoucherModes : List EmergencyVoucherMode :=
  [.onSite, .within48Hours]
@[legal_model] def emergencyVoucherModesBinding : LegalModel (List EmergencyVoucherMode) :=
  ⟨{ source := ⟨hainanProvision 18 "1",
       "征用实施单位应对紧急需要依法征用不动产、动产的，应当向被征用不动产、动产的组织或者个人发出应急征用凭证。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 18 "2",
          "特别紧急情况下无法当场发出应急征用凭证的，应当在实施征用开始后四十八小时内补发。"⟩,
         .relatedProvision, "第18条第2款规定特别紧急情况下自实施征用开始后四十八小时内补发凭证。"⟩]
     conclusion := "应急征用凭证以当场发出为原则；特别紧急情况下无法当场发出的，应在实施征用开始后48小时内补发。"
     scopeNote := "补发以“特别紧急情况”且“无法当场发出”为前提；凭证应载明征用依据、事由、标的名称数量规格、技术保障要求、交付时间地点与征用期限。"
     externalFacts := ["是否当场发出应急征用凭证；是否属于特别紧急情况；补发是否在实施征用开始后48小时内完成。"] },
   emergencyVoucherModes⟩
@[legal_model] def emergencyVoucherModesMapping :
    LegalModel.EnumerationMapping emergencyVoucherModesBinding :=
  { entries :=
      [("发出应急征用凭证", [.onSite]),
       ("四十八小时内补发", [.within48Hours])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def emergencyVoucherTimely (issuedOnSite supplementedWithin48Hours : Bool) : Bool :=
  issuedOnSite || supplementedWithin48Hours
@[legal_model] def emergencyVoucherTimelyModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 18 "2",
       "特别紧急情况下无法当场发出应急征用凭证的，应当在实施征用开始后四十八小时内补发。"⟩
     methods := [.literal]
     supporting :=
       [⟨⟨hainanProvision 18 "1",
          "征用实施单位应对紧急需要依法征用不动产、动产的，应当向被征用不动产、动产的组织或者个人发出应急征用凭证。"⟩,
         .relatedProvision, "第18条第1款确立当场发出凭证的一般要求。"⟩]
     conclusion := "当场发出凭证，或特别紧急情况下在实施征用开始后48小时内补发，均满足凭证发出时限；两者皆不满足时为逾期。"
     scopeNote := "48小时为自然小时连续计算，不因节假日顺延。"
     externalFacts := ["是否当场发出；是否在实施征用开始后48小时内补发。"] },
   emergencyVoucherTimely⟩
theorem emergency_voucher_issuance_boundary :
    emergencyVoucherTimely true false = true ∧
    emergencyVoucherTimely false true = true ∧
    emergencyVoucherTimely false false = false ∧
    art18VoucherMakeUpHours = 48 := by
  decide

/-! ## 六、第21条：30个工作日提出补偿建议与15个工作日作出补偿决定 -/
@[legal_model] def art21TimelineTimely (proposalDays decisionDays : Nat) : Bool :=
  decide (proposalDays ≤ art21ProposalWorkingDays ∧ decisionDays ≤ art21DecisionWorkingDays)
@[legal_model] def art21TimelineModel : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 21 "1",
       "征用实施单位应当自返还交接手续结束后三十个工作日内，主动会同有关部门对被征用不动产、动产的组织或者个人提出征用补偿建议；组织或者个人也可以自返还交接手续结束后，向征用实施单位提出补偿要求。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 21 "3",
          "征用实施单位应当在补偿金额确定后十五个工作日内作出征用补偿决定，并及时向被征用不动产、动产的组织或者个人支付补偿费。"⟩,
         .relatedProvision, "第21条第3款规定补偿金额确定后十五个工作日内作出补偿决定并及时支付。"⟩]
     conclusion := "返还交接手续结束后30个工作日内应提出补偿建议；补偿金额确定后15个工作日内应作出补偿决定。两项期限均以工作日计。"
     scopeNote := "两个期限起算基准不同：前者自返还交接手续结束，后者自补偿金额确定；本模型分别以 proposalDays 与 decisionDays 计量各自的已过工作日数。"
     externalFacts := ["返还交接手续结束日；补偿建议实际提出日；补偿金额确定日；补偿决定实际作出日；期间内法定节假日与休息日。"] },
   art21TimelineTimely⟩
theorem art21_deadline_boundary :
    art21TimelineTimely 30 15 = true ∧
    art21TimelineTimely 31 15 = false ∧
    art21TimelineTimely 30 16 = false := by
  decide

/-! ## 七、第22条：毁损可修复与灭失不可修复两档补偿分支 -/
@[legal_auxiliary "第22条财产毁损灭失补偿标准分支分类结果"]
inductive CompensationBasis where
  | necessaryRepairCost
  | reinstatementCost
  | otherwiseProvided
  deriving DecidableEq, Repr
@[legal_model] def compensationBases : List CompensationBasis :=
  [.necessaryRepairCost, .reinstatementCost, .otherwiseProvided]
@[legal_model] def compensationBasesBinding : LegalModel (List CompensationBasis) :=
  ⟨{ source := ⟨hainanProvision 22 "1",
       "造成不动产、动产毁损、灭失的，按下列标准给予补偿：（一）毁损但经维修能够恢复使用功能的，补偿金额按照必要的维修费用支出确定；（二）灭失、无法维修、经维修无法恢复使用功能或者维修费用超过财产毁损前价值的，补偿金额应当综合考虑财产重置成本、综合成新率、净残值等因素确定；（三）法律法规对补偿标准另有规定的，从其规定。"⟩
     methods := [.literal]
     conclusion := "毁损但经维修能够恢复使用功能的，按必要维修费用补偿；灭失、无法维修、经维修无法恢复使用功能或维修费用超过毁损前价值的，综合重置成本、综合成新率、净残值等因素补偿；法律法规另有规定的，从其规定。"
     scopeNote := "第（二）项未规定单一算术公式，仅列举重置成本、综合成新率、净残值等综合因素；第（三）项优先适用于特别法另有标准的情形。"
     externalFacts := ["财产是否毁损或灭失；经维修能否恢复使用功能；维修费用是否超过财产毁损前价值；法律法规是否对补偿标准另有规定。"] },
   compensationBases⟩
@[legal_model] def compensationBasesMapping :
    LegalModel.EnumerationMapping compensationBasesBinding :=
  { entries :=
      [("必要的维修费用", [.necessaryRepairCost]),
       ("重置成本", [.reinstatementCost]),
       ("另有规定的", [.otherwiseProvided])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
@[legal_model] def art22CompensationBasis? (otherLawRule : Bool)
    (repairableByRepair : Option Bool) : Option CompensationBasis :=
  if otherLawRule then some .otherwiseProvided
  else match repairableByRepair with
  | some true => some .necessaryRepairCost
  | some false => some .reinstatementCost
  | none => none
@[legal_model] def art22CompensationBasisModel :
    LegalModel (Bool → Option Bool → Option CompensationBasis) :=
  ⟨{ source := compensationBasesBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "法律法规另有规定时优先适用其他规定；无其他规定时，毁损但经维修能够恢复使用功能的按必要维修费用补偿，不能通过维修恢复使用或灭失等情形按重置成本结合综合成新率、净残值等确定；维修可行性未查明时返回 none。"
     scopeNote := "第（二）项以“灭失、无法维修、经维修无法恢复使用功能或者维修费用超过财产毁损前价值”为并列触发条件，任一成立即进入重置成本综合评估分支。"
     externalFacts := ["法律法规是否对补偿标准另有规定；财产经维修能否恢复使用功能；维修费用是否超过财产毁损前价值。"] },
   art22CompensationBasis?⟩
theorem art22_compensation_branch_boundary :
    art22CompensationBasis? false (some true) = some .necessaryRepairCost ∧
    art22CompensationBasis? false (some false) = some .reinstatementCost ∧
    art22CompensationBasis? false none = none ∧
    art22CompensationBasis? true none = some .otherwiseProvided := by
  decide
theorem art22_other_law_rule_priority (repairable : Option Bool) :
    art22CompensationBasis? true repairable = some .otherwiseProvided := by
  cases repairable <;> rfl

/-! ## 八、点对点上位法桥接定理 -/

/-- 桥接定理1（第3条、第12条、第15条 ↔ 《外商投资法》第20条第2款 `takingCheck`）：
公共利益需要、法律依据、法定程序与及时公平合理补偿四要件，与海南条例第3条程序合法及补偿公平合理原则、第12条市场价补偿下限、第15条三个月内全额支付及迟延利息互相印证。 -/
theorem foreign_investment_taking_bridge
    (t : Taking) (compensation marketPrice : Nat) (paidInFull : Bool) (elapsedMonths : Nat)
    (hCheck : takingCheck.expected t = (.established, .established))
    (hFloor : art12CompensationFloorMet compensation marketPrice = true)
    (hFull : paidInFull = true)
    (hTimely : art15PaymentOverdue elapsedMonths = false) :
    t.publicNeed = .established ∧ t.statutoryBasis = .established ∧
      t.procedure = .established ∧ t.timely = .established ∧ t.fair = .established ∧
      t.reasonable = .established ∧ compensation ≥ marketPrice ∧
      elapsedMonths ≤ art15PaymentMonths ∧
      art15PaymentStatus paidInFull elapsedMonths = .onTimeInFull := by
  have hReq := (taking_requirements t).mp hCheck
  have hFloor' : compensation ≥ marketPrice := by
    unfold art12CompensationFloorMet at hFloor
    exact of_decide_eq_true hFloor
  have hTimely' : ¬ art15PaymentMonths < elapsedMonths := by
    unfold art15PaymentOverdue at hTimely
    exact of_decide_eq_false hTimely
  have hLe : elapsedMonths ≤ art15PaymentMonths := by omega
  have hPay : art15PaymentStatus paidInFull elapsedMonths = .onTimeInFull := by
    unfold art15PaymentStatus
    rw [hFull]
    simp [hTimely]
  exact ⟨hReq.2.1.2.1, hReq.2.1.2.2, hReq.2.2.1, hReq.2.2.2.1, hReq.2.2.2.2.1,
    hReq.2.2.2.2.2, hFloor', hLe, hPay⟩

/-- 桥接定理2（本条例 ↔ 《立法法》第84条第3款 `art84SpecialAuthorizedRegValid`）：
本条例作为海南自由贸易港法规，以法律规定为依据且限于海南自由贸易港范围内实施时，满足《立法法》第84条第3款特殊授权要件，无须另行具备全国人大或全国人大常委会授权决定；欠缺法律规定依据或超出自由贸易港范围实施时不满足该要件。 -/
theorem hainan_ftp_expropriation_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .negated, .established⟩ = .negated ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .negated⟩ = .negated ∧
    doubleNinetyThreshold 9 10 9 10 = true ∧
    art15PaymentPeriod = .months 3 := by
  decide

/-! ## 九、全称防变异充要刻画（第7、12、15、16、18、21、22条核心入口） -/

theorem art7_double_ninety_iff (sa ta so to_ : Nat) :
    doubleNinetyThreshold sa ta so to_ = true ↔
      ta ≠ 0 ∧ to_ ≠ 0 ∧ sa * 10 ≥ ta * 9 ∧ so * 10 ≥ to_ * 9 := by
  simp [doubleNinetyThreshold, Bool.and_eq_true, and_assoc]

theorem art12_floor_iff (comp mkt : Nat) :
    art12CompensationFloorMet comp mkt = true ↔ comp ≥ mkt := by
  simp [art12CompensationFloorMet]

theorem art15_payment_status_exact (paid : Bool) (elapsed : Nat) :
    art15PaymentStatus paid elapsed =
      if !paid then .incomplete
      else if 3 < elapsed then .delayedWithInterest
      else .onTimeInFull := by
  cases paid with
  | false => rfl
  | true =>
    by_cases h : 3 < elapsed <;> simp [art15PaymentStatus, art15PaymentOverdue, art15PaymentMonths, h]

theorem art16_emergency_requisition_iff (r sr p sp : Bool) :
    mayEmergencyRequisition r sr p sp = true ↔
      r = true ∧ sr = true ∧ p = true ∧ sp = true := by
  cases r <;> cases sr <;> cases p <;> cases sp <;> simp [mayEmergencyRequisition]

theorem art16_least_restrictive_iff (mult prot : Bool) :
    leastRestrictiveChoiceValid mult prot = true ↔ mult = false ∨ prot = true := by
  cases mult <;> cases prot <;> simp [leastRestrictiveChoiceValid]

theorem art18_voucher_timely_iff (onSite within48 : Bool) :
    emergencyVoucherTimely onSite within48 = true ↔ onSite = true ∨ within48 = true := by
  cases onSite <;> cases within48 <;> simp [emergencyVoucherTimely]

theorem art21_timeline_timely_iff (propDays decDays : Nat) :
    art21TimelineTimely propDays decDays = true ↔ propDays ≤ 30 ∧ decDays ≤ 15 := by
  unfold art21TimelineTimely art21ProposalWorkingDays art21DecisionWorkingDays
  exact ⟨of_decide_eq_true, decide_eq_true⟩

theorem art22_compensation_basis_exact (otherLaw : Bool) (repairable : Option Bool) :
    art22CompensationBasis? otherLaw repairable =
      if otherLaw then some .otherwiseProvided
      else match repairable with
      | some true => some .necessaryRepairCost
      | some false => some .reinstatementCost
      | none => none := by
  cases otherLaw <;> cases repairable with
  | none => rfl
  | some b => cases b <;> rfl

end CnLaw.Semantics.Administrative.HainanFtp.ExpropriationCompensation
