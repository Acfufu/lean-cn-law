import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Administrative.FixedFines.Ecology

/-!
# 中华人民共和国深海海底区域资源勘探开发法：许可、合同履约与分级法律责任

- **官方正式法名**：《中华人民共和国深海海底区域资源勘探开发法》（全国目录 `cn_07_017`）
- **版本与施行日**：2016年2月26日第十二届全国人民代表大会常务委员会第十九次会议通过（权威版别键 `2016-02-26`），自2016年5月1日起施行（现行唯一版本，未修正）。
- **官方来源**：生态环境部 `https://www.mee.gov.cn/ywgz/fgbz/fl/202303/t20230314_1019565.shtml`（第24条引句末冒号按固定语料使用全角）。
- **本模块建模条款**：
  1. 第8条第1–4款：许可审查实质条件与60个工作日许可期限、许可+国际海底管理局合同双重前置条件、合同签订后30日备案期限及主管部门信息通报义务；
  2. 第10条第1–3款：合同转让/重大变更的事前同意、转让/变更/终止的30日备案不对称边界及主管部门及时通报义务；
  3. 第23条第1–2款：撤销许可并撤回相关文件的三项法定情形，以及仅限第（二）项的赔偿责任；
  4. 第24条：五项程序性/备案/汇交/报告/配合检查违法的2万元至10万元必处罚款区间；
  5. 第25条：未经许可或者未签订勘探、开发合同从事勘探、开发活动的责令停止、10万元至50万元罚款，有违法所得时并处没收违法所得（并与 `FixedFine.SeabedContract` 建立精确桥接证明）；
  6. 第26条：违反第9条第3款、第11条、第12条并造成特定损害时的50万元至100万元必处罚款区间及三档罚则的严格顺位。

## 共用口径与建模边界
- **精确算术**：罚款金额统一采用整数“分”（`Nat`，1元 = 100分），闭区间两端（含“以上”“以下”）按中国立法惯例均包含端点。
- **期限计数**：第8条第1款采用“工作日”（60个工作日），第8条第3款与第10条第2款采用“日”（30日）；本模型以已经外部核定的已过工作日/日数作为精确自然数输入，不自行推算公历节假日或顺延规则。
- **既有成果衔接**：第25条第1款罚款区间在 `CnLaw.Semantics.Administrative.FixedFines.Ecology`（`FixedFine.SeabedContract`）已有布尔档位模型，本模块显式导入该模块并在三值 `FactStatus` 下补齐责令停止、违法所得没收与逐条机器核验投影，并证明二者的等价桥接；第11条×第26条“可能发生事故但未造成损害”的罚则缺口见 `CnLaw.Findings.NationalAudit.Ecological`。
- **模型边界**：不判定具体主体的国家利益评估、资金技术装备实质审查标准、违法所得数额认定、刑事犯罪构成及跨法竞合裁量。
-/

namespace CnLaw.Semantics.DeepSeabed

open CnLaw CnLaw.Organization
open CnLaw.LawSource (SourceText)

/-! ## 一、第8条第1–3款：许可审查期限、双重前置条件与合同备案期限 -/

@[legal_source] def sourceArt8p1 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 8, "1"⟩
  quotation := "国务院海洋主管部门应当对申请者提交的材料进行审查，对于符合国家利益并具备资金、技术、装备等能力条件的，应当在六十个工作日内予以许可，并出具相关文件。"

@[legal_source] def sourceArt8p2 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 8, "2"⟩
  quotation := "获得许可的申请者在与国际海底管理局签订勘探、开发合同成为承包者后，方可从事勘探、开发活动。"

@[legal_source] def sourceArt8p3 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 8, "3"⟩
  quotation := "承包者应当自勘探、开发合同签订之日起三十日内，将合同副本报国务院海洋主管部门备案。"

@[legal_source] def sourceArt8p4 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 8, "4"⟩
  quotation := "国务院海洋主管部门应当将承包者及其勘探、开发的区域位置、面积等信息通报有关机关。"

/-- 第8条第1款：许可审查实质条件判定。
要求同时满足“符合国家利益”与“具备资金、技术、装备等能力条件”；任一事实未核定时保留 `.undetermined`。 -/
@[legal_model] def permitSubstantiveEligible (meetsNationalInterest hasCapability : FactStatus) : FactStatus :=
  meetsNationalInterest.and hasCapability

@[legal_model] def permitSubstantiveBinding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt8p1
     methods := [.literal]
     conclusion := "申请者同时符合国家利益并具备资金、技术、装备等能力条件的，应当予以许可；任一要件未核定时不推定满足或否定。"
     scopeNote := "仅刻画第8条第1款的并列实质条件；具体审查标准与申请材料完备性（第7条）由外部核定。"
     externalFacts := ["是否符合国家利益", "是否具备资金、技术、装备等能力条件"] },
   permitSubstantiveEligible⟩

/-- 第8条第1款：许可审查期限是否未超过六十个工作日（含第60个工作日）。 -/
@[legal_model] def permitReviewWithinDeadline (elapsedWorkingDays : Nat) : Bool :=
  decide (elapsedWorkingDays ≤ 60)

@[legal_model] def permitReviewDeadlineBinding : LegalModel (Nat → Bool) :=
  ⟨{ source := sourceArt8p1
     methods := [.literal]
     conclusion := "国务院海洋主管部门对符合条件的申请应当在六十个工作日内（含第60个工作日）予以许可。"
     scopeNote := "输入为已核定的经过工作日数；不包含节假日历算与中止/补正扣除规则。"
     assumptions := ["“六十个工作日内”包含第60个工作日当日，第61个工作日超期。"]
     externalFacts := ["受理起算日至许可作出日的实际工作日数"] },
   permitReviewWithinDeadline⟩

/-- 第8条第2款：从事深海海底区域资源勘探、开发活动的双重前置条件。
须同时取得国务院海洋主管部门许可并与国际海底管理局签订勘探、开发合同成为承包者。 -/
@[legal_model] def mayEngageExplorationOrDevelopment (hasPermit hasIsaContract : FactStatus) : FactStatus :=
  hasPermit.and hasIsaContract

/-- 许可与国际海底管理局合同缺一即否，均未排除但未齐备时待核。 -/
theorem authorization_status (permit contract : FactStatus) :
    mayEngageExplorationOrDevelopment permit contract =
      if permit = .negated ∨ contract = .negated then .negated
      else if permit = .established ∧ contract = .established then .established
      else .undetermined := by
  cases permit <;> cases contract <;> rfl

@[legal_model] def activityAuthorizationBinding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt8p2
     methods := [.literal]
     conclusion := "获得国内许可且与国际海底管理局签订勘探、开发合同成为承包者后，方可从事勘探、开发活动；缺一不可。"
     scopeNote := "仅刻画第8条第2款的正面准入双重前提；违反本款的10万至50万元罚款已在 FixedFines.SeabedContract 建模。"
     externalFacts := ["是否已获国务院海洋主管部门许可", "是否已与国际海底管理局签订有效勘探、开发合同"] },
   mayEngageExplorationOrDevelopment⟩

/-- 第8条第3款：合同副本备案是否符合自签订之日起三十日内（含第30日）的期限。 -/
@[legal_model] def contractCopyFilingTimely (filed : Bool) (elapsedDays : Nat) : Bool :=
  filed && decide (elapsedDays ≤ 30)

@[legal_model] def contractCopyFilingBinding : LegalModel (Bool → Nat → Bool) :=
  ⟨{ source := sourceArt8p3
     methods := [.literal]
     conclusion := "承包者自勘探、开发合同签订之日起三十日内（含第30日）将合同副本报国务院海洋主管部门备案方为按期履行。"
     scopeNote := "仅判定合同签订后的初次备案期限；不替代备案材料形式要件审核。"
     assumptions := ["“三十日内”包含第30日当日，第31日起超期。"]
     externalFacts := ["是否已提交合同副本备案", "自合同签订之日起经过的日数"] },
   contractCopyFilingTimely⟩

/-- 第8条第1款全称定理：实质条件成立当且仅当国家利益与能力条件均已核定成立。 -/
theorem permitReview_iff (ni cap : FactStatus) :
    permitSubstantiveEligible ni cap = .established ↔ ni = .established ∧ cap = .established := by
  cases ni <;> cases cap <;> decide

/-- 第8条第1款全称定理：许可审查按期当且仅当经过工作日数不超过60。 -/
theorem permitDeadline_iff (days : Nat) :
    permitReviewWithinDeadline days = true ↔ days ≤ 60 := by
  simp [permitReviewWithinDeadline]

/-- 第8条第2款全称定理：准许从事勘探、开发活动当且仅当同时具备许可与国际海底管理局合同。 -/
theorem authorization_iff (permit contract : FactStatus) :
    mayEngageExplorationOrDevelopment permit contract = .established ↔
      permit = .established ∧ contract = .established := by
  cases permit <;> cases contract <;> decide

/-- 第8条第3款全称定理：合同副本备案按期当且仅当已备案且经过日数不超过30日。 -/
theorem contractCopyFiling_iff (filed : Bool) (days : Nat) :
    contractCopyFilingTimely filed days = true ↔ filed = true ∧ days ≤ 30 := by
  simp [contractCopyFilingTimely]

/-- 第8条第4款：国务院海洋主管部门通报承包者及其勘探、开发区域位置、面积等信息的履行判定。 -/
@[legal_model] def contractorInfoNotification
    (oceanAuthority contractorIdentity areaLocation areaSize notifiedOrgans : FactStatus) :
    FactStatus :=
  if oceanAuthority = .established then
    FactStatus.all [contractorIdentity, areaLocation, areaSize, notifiedOrgans]
  else .undetermined

@[legal_model] def contractorInfoNotificationBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt8p4
     methods := [.literal]
     conclusion := "国务院海洋主管部门应当将承包者及勘探、开发区域位置、面积等信息通报有关机关，各项信息与通报动作均须落实。"
     scopeNote := "仅核第8条第4款明列信息要素及通报履行；“等信息”与具体“有关机关”范围由外部核定。"
     externalFacts := ["主体是否为国务院海洋主管部门", "是否包含承包者信息、区域位置、面积并已通报有关机关"] },
   contractorInfoNotification⟩

/-- 第8条第4款全称定理：信息通报义务履行成立当且仅当主体及明列三项信息与通报均确证；非主管部门或主体未核定时保持未决。 -/
theorem contractorInfoNotification_iff (a c loc sz n : FactStatus) :
    (contractorInfoNotification a c loc sz n = .established ↔
      a = .established ∧ c = .established ∧ loc = .established ∧ sz = .established ∧ n = .established) ∧
    (contractorInfoNotification a c loc sz n = .negated ↔
      a = .established ∧ (c = .negated ∨ loc = .negated ∨ sz = .negated ∨ n = .negated)) := by
  cases a <;> cases c <;> cases loc <;> cases sz <;> cases n <;> decide

/-- 第8条边界回归：60/61个工作日、30/31日及未核定事实状态。 -/
example :
    permitReviewWithinDeadline 0 = true ∧
    permitReviewWithinDeadline 60 = true ∧
    permitReviewWithinDeadline 61 = false ∧
    contractCopyFilingTimely true 0 = true ∧
    contractCopyFilingTimely true 30 = true ∧
    contractCopyFilingTimely true 31 = false ∧
    contractCopyFilingTimely false 10 = false ∧
    permitSubstantiveEligible .established .undetermined = .undetermined ∧
    mayEngageExplorationOrDevelopment .established .negated = .negated := by
  decide

/-! ## 二、第10条第1–2款：合同转让、变更与终止的事前同意及事后备案不对称边界 -/

@[legal_source] def sourceArt10p1 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 10, "1"⟩
  quotation := "承包者在转让勘探、开发合同的权利、义务前，或者在对勘探、开发合同作出重大变更前，应当报经国务院海洋主管部门同意。"

@[legal_source] def sourceArt10p2 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 10, "2"⟩
  quotation := "承包者应当自勘探、开发合同转让、变更或者终止之日起三十日内，报国务院海洋主管部门备案。"

@[legal_source] def sourceArt10p3 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 10, "3"⟩
  quotation := "国务院海洋主管部门应当及时将勘探、开发合同转让、变更或者终止的信息通报有关机关。"

/-- 第10条涉及的四类合同变动事件：
将“变更”细分为第1款明列的“重大变更”与非重大的一般变更，以精确刻画第1款事前同意与第2款事后备案的范围差异。 -/
@[legal_model, legal_non_action] inductive ContractEvent where
  | transfer
  | majorChange
  | otherChange
  | termination
  deriving DecidableEq, Repr

/-- 第10条第1款明列须事前报经同意的合同变动事件：转让、重大变更。 -/
@[legal_model] def priorConsentEvents : List ContractEvent :=
  [.transfer, .majorChange]

@[legal_model] def priorConsentEventsBinding : LegalModel (List ContractEvent) :=
  ⟨{ source := sourceArt10p1
     methods := [.literal]
     conclusion := "第10条第1款仅对合同权利义务转让与重大变更设定事前报经国务院海洋主管部门同意义务。"
     scopeNote := "未将一般变更或合同终止纳入第1款事前同意范围；是否构成“重大变更”须由外部结合规章与合同认定。"
     externalFacts := ["合同变动是否达到“重大变更”标准"] },
   priorConsentEvents⟩

@[legal_model] def priorConsentEventsMapping : LegalModel.EnumerationMapping priorConsentEventsBinding :=
  { entries := [("转让", [.transfer]), ("重大变更", [.majorChange])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第10条第2款明列须于三十日内备案的合同变动事件：转让、变更（含重大变更与非重大变更）、终止。 -/
@[legal_model] def filingEvents : List ContractEvent :=
  [.transfer, .majorChange, .otherChange, .termination]

@[legal_model] def filingEventsBinding : LegalModel (List ContractEvent) :=
  ⟨{ source := sourceArt10p2
     methods := [.literal, .systematic]
     conclusion := "第10条第2款对合同转让、变更（不限于重大变更）与终止均设定三十日内备案义务。"
     scopeNote := "结合第10条第1款，第2款中的“变更”涵盖重大变更与非重大变更两类情形。"
     supporting := [⟨sourceArt10p1, .relatedProvision, "第1款仅限定“重大变更”须事前同意，与第2款宽泛的“变更”形成体系对照。"⟩]
     assumptions := ["将“变更”拆分为 majorChange 与 otherChange 两构造子以区分两款作用域。"] },
   filingEvents⟩

@[legal_model] def filingEventsMapping : LegalModel.EnumerationMapping filingEventsBinding :=
  { entries := [("转让", [.transfer]), ("变更", [.majorChange, .otherChange]), ("终止", [.termination])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第10条第1款：某类合同变动事件是否须事前报经国务院海洋主管部门同意。 -/
@[legal_model] def requiresPriorConsent (e : ContractEvent) : Bool :=
  priorConsentEvents.contains e

@[legal_model] def requiresPriorConsentBinding : LegalModel (ContractEvent → Bool) :=
  ⟨{ source := sourceArt10p1
     methods := [.literal]
     conclusion := "仅合同转让或重大变更须事前报经同意；非重大变更与终止不触发第10条第1款事前同意义务。"
     scopeNote := "不排除国际海底管理局合同或其他规章对合同终止/一般变更另行设定的程序要求。" },
   requiresPriorConsent⟩

/-- 第10条第2款：合同转让、变更或终止后，三十日内备案是否按期履行。 -/
@[legal_model] def contractChangeFilingTimely (e : ContractEvent) (filed : Bool) (elapsedDays : Nat) : Bool :=
  filingEvents.contains e && filed && decide (elapsedDays ≤ 30)

@[legal_model] def contractChangeFilingBinding : LegalModel (ContractEvent → Bool → Nat → Bool) :=
  ⟨{ source := sourceArt10p2
     methods := [.literal]
     conclusion := "合同转让、变更（含重大与非重大变更）或终止均须自发生之日起三十日内报备案。"
     scopeNote := "仅核是否已按期备案。期限内尚未备案不等于逾期，第24条第（二）项须另核。"
     assumptions := ["“三十日内”包含第30日当日，第31日起超期。"]
     externalFacts := ["合同变动生效或终止日期与实际备案日期的间隔日数"] },
   contractChangeFilingTimely⟩

/-- 第10条第1款全称定理：须事前报经同意当且仅当事件为转让或重大变更。 -/
theorem priorConsent_iff (e : ContractEvent) :
    requiresPriorConsent e = true ↔ e = .transfer ∨ e = .majorChange := by
  cases e <;> decide

/-- 第10条第2款全称定理：任意合同变动事件均须在30日内备案。 -/
theorem changeFiling_iff (e : ContractEvent) (filed : Bool) (days : Nat) :
    contractChangeFilingTimely e filed days = true ↔ filed = true ∧ days ≤ 30 := by
  cases e <;> simp [contractChangeFilingTimely, filingEvents]

/-- 第10条第1款×第2款不对称边界定理：非重大变更与终止无须第1款事前同意，但仍受第2款30日备案约束。 -/
theorem art10_consent_filing_asymmetry :
    requiresPriorConsent .otherChange = false ∧
    requiresPriorConsent .termination = false ∧
    contractChangeFilingTimely .otherChange true 30 = true ∧
    contractChangeFilingTimely .otherChange true 31 = false ∧
    contractChangeFilingTimely .termination true 30 = true ∧
    contractChangeFilingTimely .termination true 31 = false := by
  decide

/-- 第10条第3款：国务院海洋主管部门及时通报合同转让、变更或者终止信息的履行判定。 -/
@[legal_model] def contractChangeNotification
    (oceanAuthority : FactStatus) (e : ContractEvent) (eventOccurred timelyNotified : FactStatus) :
    FactStatus :=
  if oceanAuthority = .established ∧ eventOccurred = .established then
    if filingEvents.contains e then timelyNotified else .undetermined
  else .undetermined

@[legal_model] def contractChangeNotificationBinding :
    LegalModel (FactStatus → ContractEvent → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt10p3
     methods := [.literal, .systematic]
     conclusion := "合同发生转让、变更（含重大与非重大变更）或终止时，国务院海洋主管部门应当及时将相关信息通报有关机关。"
     scopeNote := "仅核第10条第3款通报义务；“及时”的具体时限及“有关机关”名单由外部核定。"
     supporting := [⟨sourceArt10p2, .relatedProvision, "与第2款共用转让、变更、终止三类合同变动范围。"⟩]
     externalFacts := ["主体是否为国务院海洋主管部门", "合同转让/变更/终止是否已发生", "是否已及时通报有关机关"] },
   contractChangeNotification⟩

/-- 第10条第3款全称定理：任一合同变动事件确证发生时，主管部门通报履行状态由及时通报事实唯一决定。 -/
theorem contractChangeNotification_iff (a occ n : FactStatus) (e : ContractEvent) :
    (contractChangeNotification a e occ n = .established ↔
      a = .established ∧ occ = .established ∧ n = .established) ∧
    (contractChangeNotification a e occ n = .negated ↔
      a = .established ∧ occ = .established ∧ n = .negated) := by
  cases e <;> cases a <;> cases occ <;> cases n <;> decide

/-! ## 三、第23条第1–2款：撤销许可的三项事由与仅限第（二）项的赔偿责任 -/

@[legal_source] def sourceArt23p1 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 23, "1"⟩
  quotation := "违反本法第七条、第九条第二款、第十条第一款规定，有下列行为之一的，国务院海洋主管部门可以撤销许可并撤回相关文件：\n（一）提交虚假材料取得许可的；\n（二）不履行勘探、开发合同义务或者履行合同义务不符合约定的；\n（三）未经同意，转让勘探、开发合同的权利、义务或者对勘探、开发合同作出重大变更的。"

@[legal_source] def sourceArt23p2 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 23, "2"⟩
  quotation := "承包者有前款第二项行为的，还应当承担相应的赔偿责任。"

/-- 第23条第1款明列的三项可撤销许可事由。 -/
@[legal_model, legal_non_action] inductive RevocationGround where
  | falseMaterials
  | contractBreach
  | unapprovedTransferOrMajorChange
  deriving DecidableEq, Repr

@[legal_model] def revocationGrounds : List RevocationGround :=
  [.falseMaterials, .contractBreach, .unapprovedTransferOrMajorChange]

@[legal_model] def revocationGroundsBinding : LegalModel (List RevocationGround) :=
  ⟨{ source := sourceArt23p1
     methods := [.literal]
     conclusion := "第23条第1款明列三项可由国务院海洋主管部门撤销许可并撤回相关文件的违法事由。"
     scopeNote := "第23条第1款为授权性“可以撤销”规定，不自动等同于必须撤销；引述第9条第2款但仅在（二）项列举合同义务违约，未单列作业人员人身安全违约（第9条第4款另转致安全生产、劳动保护法律法规）。" },
   revocationGrounds⟩

@[legal_model] def revocationGroundsMapping : LegalModel.EnumerationMapping revocationGroundsBinding :=
  { entries :=
      [("提交虚假材料取得许可的", [.falseMaterials]),
       ("不履行勘探、开发合同义务或者履行合同义务不符合约定的", [.contractBreach]),
       ("未经同意，转让勘探、开发合同的权利、义务或者对勘探、开发合同作出重大变更的", [.unapprovedTransferOrMajorChange])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第23条第1款：具备任一法定事由时，主管机关可以撤销许可并撤回相关文件。 -/
@[legal_model] def mayRevokePermit (g : RevocationGround) : Bool :=
  revocationGrounds.contains g

@[legal_model] def mayRevokePermitBinding : LegalModel (RevocationGround → Bool) :=
  ⟨{ source := sourceArt23p1
     methods := [.literal]
     conclusion := "三项明列事由均触发国务院海洋主管部门撤销许可并撤回相关文件的裁量权限。"
     scopeNote := "仅判定撤销权限是否被触发，不裁决行政机关在具体个案中是否应当行使撤销权。" },
   mayRevokePermit⟩

/-- 第23条第2款：是否触发本款规定的“还应当承担相应的赔偿责任”。
仅前款第（二）项（合同违约）触发本款赔偿责任；第（一）（三）项不直接触发本款赔偿责任。 -/
@[legal_model] def art23MandatoryCompensation : RevocationGround → Bool
  | .contractBreach => true
  | .falseMaterials => false
  | .unapprovedTransferOrMajorChange => false

@[legal_model] def art23CompensationBinding : LegalModel (RevocationGround → Bool) :=
  ⟨{ source := sourceArt23p2
     methods := [.literal, .systematic]
     conclusion := "仅承包者有第23条第1款第（二）项行为时，依本款承担相应赔偿责任。"
     scopeNote := "不排除第（一）（三）项行为依民法典、国际海底管理局合同或其他法律产生民事或行政责任。"
     supporting := [⟨sourceArt23p1, .relatedProvision, "“前款第二项”指向第23条第1款第（二）项。"⟩] },
   art23MandatoryCompensation⟩

/-- 第23条第1款全称定理：全部三项明列事由均触发可撤销许可权限。 -/
theorem revocation_iff (g : RevocationGround) :
    mayRevokePermit g = true := by
  cases g <;> decide

/-- 第23条第2款全称定理：触发本款法定赔偿责任当且仅当事由为第（二）项合同违约。 -/
theorem compensation_iff (g : RevocationGround) :
    art23MandatoryCompensation g = true ↔ g = .contractBreach := by
  cases g <;> decide

/-! ## 四、第24条：五项程序性违法与2万元至10万元罚款区间 -/

@[legal_source] def sourceArt24 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 24, "1"⟩
  quotation := "违反本法第八条第三款、第十条第二款、第十八条、第二十条、第二十二条规定，有下列行为之一的，由国务院海洋主管部门责令改正，处二万元以上十万元以下的罚款：\n（一）未按规定将勘探、开发合同副本报备案的；\n（二）转让、变更或者终止勘探、开发合同，未按规定报备案的；\n（三）未按规定汇交有关资料副本、实物样本或者目录的；\n（四）未按规定报告履行勘探、开发合同事项的；\n（五）不协助、配合监督检查的。"

/-- 第24条明列的五项程序性/备案/汇交/报告/配合检查违法行为。 -/
@[legal_model, legal_non_action] inductive ProceduralViolation where
  | unfiledContractCopy
  | unfiledContractChangeOrTermination
  | unsubmittedDataOrSamples
  | unreportedContractPerformance
  | uncooperativeWithInspection
  deriving DecidableEq, Repr

@[legal_model] def proceduralViolations : List ProceduralViolation :=
  [.unfiledContractCopy, .unfiledContractChangeOrTermination,
   .unsubmittedDataOrSamples, .unreportedContractPerformance, .uncooperativeWithInspection]

@[legal_model] def proceduralViolationsBinding : LegalModel (List ProceduralViolation) :=
  ⟨{ source := sourceArt24
     methods := [.literal]
     conclusion := "第24条明列五项程序性义务违反行为，分别对应第8条第3款、第10条第2款、第18条、第20条、第22条。"
     scopeNote := "仅判定五项明列行为归属；各项前置义务是否已履行由外部核定。" },
   proceduralViolations⟩

@[legal_model] def proceduralViolationsMapping : LegalModel.EnumerationMapping proceduralViolationsBinding :=
  { entries :=
      [("未按规定将勘探、开发合同副本报备案的", [.unfiledContractCopy]),
       ("转让、变更或者终止勘探、开发合同，未按规定报备案的", [.unfiledContractChangeOrTermination]),
       ("未按规定汇交有关资料副本、实物样本或者目录的", [.unsubmittedDataOrSamples]),
       ("未按规定报告履行勘探、开发合同事项的", [.unreportedContractPerformance]),
       ("不协助、配合监督检查的", [.uncooperativeWithInspection])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第24条罚款金额合法性判定（单位：分，1元 = 100分）。
触发任一明列违法行为时，必处二万元（2,000,000分）以上十万元（10,000,000分）以下罚款，不得免予罚款（0分不合法）。 -/
@[legal_model] def art24FineAdmissible (v : Option ProceduralViolation) (fineFen : Nat) : Bool :=
  match v with
  | none => false
  | some k => proceduralViolations.contains k && decide (2000000 ≤ fineFen ∧ fineFen ≤ 10000000)

@[legal_model] def art24FineBinding : LegalModel (Option ProceduralViolation → Nat → Bool) :=
  ⟨{ source := sourceArt24
     methods := [.literal]
     conclusion := "存在第24条明列五项违法行为之一时，必处2万元至10万元罚款（2000000分至10000000分闭区间）；无对应违法行为时不适用本条罚款。"
     scopeNote := "仅核算本条法定罚款幅度，不替代行政处罚法关于减轻、不予处罚等一般裁量规则。"
     assumptions := ["金额以整数分表示；“二万元以上十万元以下”包含两端点。"]
     externalFacts := ["是否构成五项明列违法行为之一", "拟处或实处罚款金额（分）"] },
   art24FineAdmissible⟩

/-- 第24条全称定理：罚款合法当且仅当存在一项明列违法行为且金额落在 [2000000, 10000000] 分区间。 -/
theorem art24Fine_iff (v : Option ProceduralViolation) (fineFen : Nat) :
    art24FineAdmissible v fineFen = true ↔
      v.isSome = true ∧ 2000000 ≤ fineFen ∧ fineFen ≤ 10000000 := by
  cases v with
  | none => simp [art24FineAdmissible]
  | some k => cases k <;> simp [art24FineAdmissible, proceduralViolations]

/-- 第24条边界回归：0分（漏罚）、下限-1、下限、上限、上限+1及无违法情形。 -/
example :
    art24FineAdmissible (some .unfiledContractCopy) 0 = false ∧
    art24FineAdmissible (some .unfiledContractCopy) 1999999 = false ∧
    art24FineAdmissible (some .unfiledContractCopy) 2000000 = true ∧
    art24FineAdmissible (some .unfiledContractCopy) 10000000 = true ∧
    art24FineAdmissible (some .unfiledContractCopy) 10000001 = false ∧
    art24FineAdmissible none 5000000 = false := by
  decide

/-! ## 五、第25条：未经许可或未签订合同从事勘探、开发活动的罚则与没收违法所得 -/

@[legal_source] def sourceArt25 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 25, "1"⟩
  quotation := "违反本法第八条第二款规定，未经许可或者未签订勘探、开发合同从事深海海底区域资源勘探、开发活动的，由国务院海洋主管部门责令停止违法行为，处十万元以上五十万元以下的罚款；有违法所得的，并处没收违法所得。"

/-- 第25条三值判定：返回（责令停止并处罚款触发状态，拟处罚款金额是否合法，并处没收违法所得触发状态）。
其中 `hasPermit`、`hasIsaContract` 为是否已获许可及是否已签合同；任一被否定即构成无资质要件。 -/
@[legal_model] def art25Liability
    (engagedInActivity hasPermit hasIsaContract hasIllegalGains : FactStatus) (fineFen : Nat) :
    FactStatus × FactStatus × FactStatus :=
  let unauthorized := hasPermit.not.or hasIsaContract.not
  let trigger := engagedInActivity.and unauthorized
  let inBand := FactStatus.ofBool (decide (10000000 ≤ fineFen ∧ fineFen ≤ 50000000))
  (trigger, trigger.and inBand, trigger.and hasIllegalGains)

@[legal_model] def art25LiabilityBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Nat → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := sourceArt25
     methods := [.literal, .systematic]
     conclusion := "未经许可或未签订勘探、开发合同任一缺位而从事深海海底区域资源勘探、开发活动的，由国务院海洋主管部门责令停止违法行为并处10万元至50万元罚款（10000000至50000000分）；有违法所得的并处没收违法所得。"
     scopeNote := "仅核算本条责令停止、罚款区间与没收违法所得触发条件；不替代行政处罚法减轻或不予处罚一般裁量。"
     supporting := [⟨sourceArt8p2, .relatedProvision, "第8条第2款确立许可与国际海底管理局合同双重前置条件。"⟩]
     assumptions := ["金额以整数分表示；“十万元以上五十万元以下”包含两端点。"]
     externalFacts := ["是否从事深海海底区域资源勘探、开发活动", "是否取得许可", "是否签订勘探、开发合同", "是否存在违法所得", "拟处或实处罚款金额（分）"] },
   art25Liability⟩

/-- 第25条全称定理：触发状态、罚款合法性与违法所得没收的三值精确刻画。 -/
theorem art25Liability_iff (eng perm contract gains : FactStatus) (fineFen : Nat) :
    ((art25Liability eng perm contract gains fineFen).1 = .established ↔
      eng = .established ∧ (perm = .negated ∨ contract = .negated)) ∧
    ((art25Liability eng perm contract gains fineFen).2.1 = .established ↔
      eng = .established ∧ (perm = .negated ∨ contract = .negated) ∧
        10000000 ≤ fineFen ∧ fineFen ≤ 50000000) ∧
    ((art25Liability eng perm contract gains fineFen).2.2 = .established ↔
      eng = .established ∧ (perm = .negated ∨ contract = .negated) ∧ gains = .established) := by
  have hband : FactStatus.ofBool (decide (10000000 ≤ fineFen ∧ fineFen ≤ 50000000)) = .established ↔
      10000000 ≤ fineFen ∧ fineFen ≤ 50000000 := by
    by_cases h : 10000000 ≤ fineFen ∧ fineFen ≤ 50000000 <;> simp [h, FactStatus.ofBool]
  simp only [art25Liability, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff, hband, and_assoc, iff_self, and_self]

/-- 第25条与既有固定罚款模型 `FixedFine.SeabedContract` 的等价桥接定理。 -/
theorem art25_fixedFine_bridge (eng missingPerm missingContract : Bool) (gains : FactStatus) (fineFen : Nat) :
    (art25Liability (.ofBool eng) (.ofBool (!missingPerm)) (.ofBool (!missingContract)) gains fineFen).2.1 = .established ↔
      CnLaw.Semantics.FixedFine.accepts
        (CnLaw.Semantics.FixedFine.SeabedContract.route eng missingPerm missingContract) fineFen = true := by
  rw [(art25Liability_iff _ _ _ _ _).2.1,
    CnLaw.Semantics.FixedFine.SeabedContract.admissible_iff]
  cases eng <;> cases missingPerm <;> cases missingContract <;> simp [FactStatus.ofBool]

/-- 第25条边界回归：0分、下限-1、下限、上限、上限+1，以及无违法所得不没收与未核定状态。 -/
example :
    (art25Liability .established .negated .established .established 0).2.1 = .negated ∧
    (art25Liability .established .negated .established .established 9999999).2.1 = .negated ∧
    (art25Liability .established .negated .established .established 10000000) = (.established, .established, .established) ∧
    (art25Liability .established .established .negated .negated 50000000) = (.established, .established, .negated) ∧
    (art25Liability .established .established .negated .undetermined 50000001) = (.established, .negated, .undetermined) ∧
    (art25Liability .established .established .established .established 20000000) = (.negated, .negated, .negated) := by
  decide

/-! ## 六、第26条：环境与文物铺设物损害罚则（50万元至100万元）与三档阶梯分离 -/

@[legal_source] def sourceArt26 : SourceText where
  provision := ⟨.registered "cn_07_017", "2016-02-26", .ordinary 26, "1"⟩
  quotation := "违反本法第九条第三款、第十一条、第十二条规定，造成海洋环境污染损害或者作业区域内文物、铺设物等损害的，由国务院海洋主管部门责令停止违法行为，处五十万元以上一百万元以下的罚款；构成犯罪的，依法追究刑事责任。"

/-- 第26条引用的三项前置行为义务条文。 -/
@[legal_model, legal_non_action] inductive DamagePredicate where
  | relicOrInstallationDuty
  | emergencyResponseDuty
  | pollutionPreventionDuty
  deriving DecidableEq, Repr

@[legal_model] def damagePredicates : List DamagePredicate :=
  [.relicOrInstallationDuty, .emergencyResponseDuty, .pollutionPreventionDuty]

@[legal_model] def damagePredicatesBinding : LegalModel (List DamagePredicate) :=
  ⟨{ source := sourceArt26
     methods := [.literal]
     conclusion := "第26条的前置行为义务限定于第9条第3款、第11条与第12条三项条款。"
     scopeNote := "未引述第13条（环境基线与监测）及第14条（生物多样性保护），该范围差异留待法学复核。" },
   damagePredicates⟩

@[legal_model] def damagePredicatesMapping : LegalModel.EnumerationMapping damagePredicatesBinding :=
  { entries :=
      [("第九条第三款", [.relicOrInstallationDuty]),
       ("第十一条", [.emergencyResponseDuty]),
       ("第十二条", [.pollutionPreventionDuty])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第26条明列的两类法定损害结果。 -/
@[legal_model, legal_non_action] inductive DamageKind where
  | marinePollutionDamage
  | relicOrInstallationDamage
  deriving DecidableEq, Repr

@[legal_model] def damageKinds : List DamageKind :=
  [.marinePollutionDamage, .relicOrInstallationDamage]

@[legal_model] def damageKindsBinding : LegalModel (List DamageKind) :=
  ⟨{ source := sourceArt26
     methods := [.literal]
     conclusion := "第26条以造成海洋环境污染损害或作业区域内文物、铺设物等损害为结果要件。"
     scopeNote := "“文物、铺设物等”中的“等”字是否存在兜底扩展须由外部解释核定，本模型仅绑定明列两类损害。" },
   damageKinds⟩

@[legal_model] def damageKindsMapping : LegalModel.EnumerationMapping damageKindsBinding :=
  { entries :=
      [("海洋环境污染损害", [.marinePollutionDamage]),
       ("作业区域内文物、铺设物等损害", [.relicOrInstallationDamage])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第26条罚款金额合法性判定（单位：分）。
须同时满足违反三项前置条款之一且造成两类损害之一，必处五十万元（50,000,000分）以上一百万元（100,000,000分）以下罚款。 -/
@[legal_model] def art26FineAdmissible (pred : Option DamagePredicate) (dmg : Option DamageKind) (fineFen : Nat) : Bool :=
  match pred, dmg with
  | some p, some d =>
      damagePredicates.contains p && damageKinds.contains d &&
      decide (50000000 ≤ fineFen ∧ fineFen ≤ 100000000)
  | _, _ => false

@[legal_model] def art26FineBinding : LegalModel (Option DamagePredicate → Option DamageKind → Nat → Bool) :=
  ⟨{ source := sourceArt26
     methods := [.literal]
     conclusion := "违反第9条第3款、第11条或第12条且造成法定损害结果时，必处50万元至100万元罚款（50000000分至100000000分闭区间）；仅违约而无损害结果时不落入本条罚款。"
     scopeNote := "仅核算本条行政罚款区间；“构成犯罪的，依法追究刑事责任”的刑事追责及民事赔偿另依刑法与相关法律。"
     assumptions := ["金额以整数分表示；“五十万元以上一百万元以下”包含两端点。"]
     externalFacts := ["是否违反第9条第3款、第11条或第12条", "是否实际造成海洋环境污染损害或作业区域内文物、铺设物等损害", "拟处或实处罚款金额（分）"] },
   art26FineAdmissible⟩

/-- 第26条全称定理：罚款合法当且仅当同时具备前置违约与法定损害结果且金额落在 [50000000, 100000000] 分。 -/
theorem art26Fine_iff (pred : Option DamagePredicate) (dmg : Option DamageKind) (fineFen : Nat) :
    art26FineAdmissible pred dmg fineFen = true ↔
      pred.isSome = true ∧ dmg.isSome = true ∧ 50000000 ≤ fineFen ∧ fineFen ≤ 100000000 := by
  cases pred with
  | none => simp [art26FineAdmissible]
  | some p =>
    cases dmg with
    | none => simp [art26FineAdmissible]
    | some d =>
      cases p <;> cases d <;> simp [art26FineAdmissible, damagePredicates, damageKinds]

/-- 第26条无损害结果边界定理：即使已违反第11条等前置义务，未造成法定损害结果时，任何金额均不触发第26条罚款。 -/
theorem art26_no_damage_no_fine (p : DamagePredicate) (fineFen : Nat) :
    art26FineAdmissible (some p) none fineFen = false := by
  rfl

/-- 罚则阶梯严格分离定理：第24条（2万–10万元）与第26条（50万–100万元）的合法罚款区间严格不相交且前者严格小于后者。 -/
theorem art24_strictly_below_art26 (v : Option ProceduralViolation) (p : Option DamagePredicate)
    (d : Option DamageKind) (n24 n26 : Nat)
    (h24 : art24FineAdmissible v n24 = true) (h26 : art26FineAdmissible p d n26 = true) :
    n24 < n26 := by
  rw [art24Fine_iff] at h24
  rw [art26Fine_iff] at h26
  omega

/-- 第26条边界回归：0分、下限-1、下限、上限、上限+1，以及无损害或无违约情形。 -/
example :
    art26FineAdmissible (some .emergencyResponseDuty) (some .marinePollutionDamage) 0 = false ∧
    art26FineAdmissible (some .emergencyResponseDuty) (some .marinePollutionDamage) 49999999 = false ∧
    art26FineAdmissible (some .emergencyResponseDuty) (some .marinePollutionDamage) 50000000 = true ∧
    art26FineAdmissible (some .emergencyResponseDuty) (some .marinePollutionDamage) 100000000 = true ∧
    art26FineAdmissible (some .emergencyResponseDuty) (some .marinePollutionDamage) 100000001 = false ∧
    art26FineAdmissible (some .emergencyResponseDuty) none 50000000 = false ∧
    art26FineAdmissible none (some .marinePollutionDamage) 50000000 = false := by
  decide

/-- 三档罚则顺序定理：第24条 [2万, 10万] ≤ 第25条 [10万, 50万] ≤ 第26条 [50万, 100万]，且相邻档次在10万元与50万元处闭区间相接。 -/
theorem art24_le_art25_le_art26
    (v : Option ProceduralViolation) (eng perm contract gains : FactStatus)
    (p : Option DamagePredicate) (d : Option DamageKind) (n24 n25 n26 : Nat)
    (h24 : art24FineAdmissible v n24 = true)
    (h25 : (art25Liability eng perm contract gains n25).2.1 = .established)
    (h26 : art26FineAdmissible p d n26 = true) :
    n24 ≤ n25 ∧ n25 ≤ n26 ∧ n24 < n26 := by
  rw [art24Fine_iff] at h24
  rw [(art25Liability_iff _ _ _ _ _).2.1] at h25
  rw [art26Fine_iff] at h26
  omega

/-! ## 七、逐条机器核验投影（第8、10、23至26条） -/

/-- 本模块覆盖的 12 条规范分句标识（第8、10、23至26条）。 -/
@[legal_model, legal_non_action] inductive PermitLiabilityNormClause where
  | art8p1PermitReview
  | art8p2DualPrerequisite
  | art8p3ContractCopyFiling
  | art8p4InfoNotification
  | art10p1PriorConsent
  | art10p2ChangeFiling
  | art10p3ChangeNotification
  | art23p1PermitRevocation
  | art23p2CompensationLiability
  | art24p1ProceduralFine
  | art25p1UnauthorizedFine
  | art26p1DamageFine
  deriving DecidableEq, Repr

@[legal_model] def art8p1NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt8p1.literalModel
    "国务院海洋主管部门审查申请材料，符合国家利益和能力条件的应在六十个工作日内予以许可并出具相关文件。"
    "仅核对第8条第1款。"
    [.art8p1PermitReview]

@[legal_model] def art8p1NormMap : LegalModel.EnumerationMapping art8p1NormModel :=
  art8p1NormModel.mapSingleExplicit
    "国务院海洋主管部门应当对申请者提交的材料进行审查，对于符合国家利益并具备资金、技术、装备等能力条件的，应当在六十个工作日内予以许可，并出具相关文件。"
    [.art8p1PermitReview]

@[norm_projection] def art8p1NormProjection : LegalModel.EnumerationProjection art8p1NormModel :=
  art8p1NormMap.statement .procedure "国务院海洋主管部门"
    (decode := art8p1NormMap.decodeExact
      "对申请者提交的材料进行审查，对于符合国家利益并具备资金、技术、装备等能力条件的，应当在六十个工作日内予以许可，并出具相关文件"
      "国务院海洋主管部门应当对申请者提交的材料进行审查，对于符合国家利益并具备资金、技术、装备等能力条件的，应当在六十个工作日内予以许可，并出具相关文件。")
    (prerequisites := ["符合国家利益并具备资金、技术、装备等能力条件"])
    (proceduralTiming := some "六十个工作日内")
    (quantityConstraint := some "六十个工作日")

@[legal_model] def art8p2NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt8p2.literalModel
    "获得许可的申请者在与国际海底管理局签订勘探、开发合同成为承包者后，方可从事勘探、开发活动。"
    "仅核对第8条第2款。"
    [.art8p2DualPrerequisite]

@[legal_model] def art8p2NormMap : LegalModel.EnumerationMapping art8p2NormModel :=
  art8p2NormModel.mapSingleExplicit
    "获得许可的申请者在与国际海底管理局签订勘探、开发合同成为承包者后，方可从事勘探、开发活动。"
    [.art8p2DualPrerequisite]

@[norm_projection] def art8p2NormProjection : LegalModel.EnumerationProjection art8p2NormModel :=
  art8p2NormMap.statement .permission "获得许可的申请者"
    (decode := art8p2NormMap.decodeExact
      "在与国际海底管理局签订勘探、开发合同成为承包者后，方可从事勘探、开发活动"
      "获得许可的申请者在与国际海底管理局签订勘探、开发合同成为承包者后，方可从事勘探、开发活动。")
    (prerequisites := ["与国际海底管理局签订勘探、开发合同成为承包者"])
    (proceduralTiming := some "成为承包者后")

@[legal_model] def art8p3NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt8p3.literalModel
    "承包者应当自勘探、开发合同签订之日起三十日内将合同副本报国务院海洋主管部门备案。"
    "仅核对第8条第3款。"
    [.art8p3ContractCopyFiling]

@[legal_model] def art8p3NormMap : LegalModel.EnumerationMapping art8p3NormModel :=
  art8p3NormModel.mapSingleExplicit
    "承包者应当自勘探、开发合同签订之日起三十日内，将合同副本报国务院海洋主管部门备案。"
    [.art8p3ContractCopyFiling]

@[norm_projection] def art8p3NormProjection : LegalModel.EnumerationProjection art8p3NormModel :=
  art8p3NormMap.statement .duty "承包者"
    (decode := art8p3NormMap.decodeExact
      "应当自勘探、开发合同签订之日起三十日内，将合同副本报国务院海洋主管部门备案"
      "承包者应当自勘探、开发合同签订之日起三十日内，将合同副本报国务院海洋主管部门备案。")
    (proceduralTiming := some "自合同签订之日起三十日内")
    (quantityConstraint := some "三十日")

@[legal_model] def art8p4NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt8p4.literalModel
    "国务院海洋主管部门应当将承包者及其勘探、开发的区域位置、面积等信息通报有关机关。"
    "仅核对第8条第4款。"
    [.art8p4InfoNotification]

@[legal_model] def art8p4NormMap : LegalModel.EnumerationMapping art8p4NormModel :=
  art8p4NormModel.mapSingleExplicit
    "国务院海洋主管部门应当将承包者及其勘探、开发的区域位置、面积等信息通报有关机关。"
    [.art8p4InfoNotification]

@[norm_projection] def art8p4NormProjection : LegalModel.EnumerationProjection art8p4NormModel :=
  art8p4NormMap.statement .duty "国务院海洋主管部门"
    (decode := art8p4NormMap.decodeExact
      "应当将承包者及其勘探、开发的区域位置、面积等信息通报有关机关"
      "国务院海洋主管部门应当将承包者及其勘探、开发的区域位置、面积等信息通报有关机关。")

@[legal_model] def art10p1NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt10p1.literalModel
    "承包者在转让合同权利义务或对合同作出重大变更前应当报经国务院海洋主管部门同意。"
    "仅核对第10条第1款。"
    [.art10p1PriorConsent]

@[legal_model] def art10p1NormMap : LegalModel.EnumerationMapping art10p1NormModel :=
  art10p1NormModel.mapSingleExplicit
    "承包者在转让勘探、开发合同的权利、义务前，或者在对勘探、开发合同作出重大变更前，应当报经国务院海洋主管部门同意。"
    [.art10p1PriorConsent]

@[norm_projection] def art10p1NormProjection : LegalModel.EnumerationProjection art10p1NormModel :=
  art10p1NormMap.statement .duty "承包者"
    (decode := art10p1NormMap.decodeExact
      "在转让勘探、开发合同的权利、义务前，或者在对勘探、开发合同作出重大变更前，应当报经国务院海洋主管部门同意"
      "承包者在转让勘探、开发合同的权利、义务前，或者在对勘探、开发合同作出重大变更前，应当报经国务院海洋主管部门同意。")
    (prerequisites := ["转让勘探、开发合同的权利、义务前", "对勘探、开发合同作出重大变更前"])
    (proceduralTiming := some "转让或重大变更前")

@[legal_model] def art10p2NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt10p2.literalModel
    "承包者应当自勘探、开发合同转让、变更或者终止之日起三十日内报国务院海洋主管部门备案。"
    "仅核对第10条第2款。"
    [.art10p2ChangeFiling]

@[legal_model] def art10p2NormMap : LegalModel.EnumerationMapping art10p2NormModel :=
  art10p2NormModel.mapSingleExplicit
    "承包者应当自勘探、开发合同转让、变更或者终止之日起三十日内，报国务院海洋主管部门备案。"
    [.art10p2ChangeFiling]

@[norm_projection] def art10p2NormProjection : LegalModel.EnumerationProjection art10p2NormModel :=
  art10p2NormMap.statement .duty "承包者"
    (decode := art10p2NormMap.decodeExact
      "应当自勘探、开发合同转让、变更或者终止之日起三十日内，报国务院海洋主管部门备案"
      "承包者应当自勘探、开发合同转让、变更或者终止之日起三十日内，报国务院海洋主管部门备案。")
    (proceduralTiming := some "自合同转让、变更或者终止之日起三十日内")
    (quantityConstraint := some "三十日")

@[legal_model] def art10p3NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt10p3.literalModel
    "国务院海洋主管部门应当及时将勘探、开发合同转让、变更或者终止的信息通报有关机关。"
    "仅核对第10条第3款。"
    [.art10p3ChangeNotification]

@[legal_model] def art10p3NormMap : LegalModel.EnumerationMapping art10p3NormModel :=
  art10p3NormModel.mapSingleExplicit
    "国务院海洋主管部门应当及时将勘探、开发合同转让、变更或者终止的信息通报有关机关。"
    [.art10p3ChangeNotification]

@[norm_projection] def art10p3NormProjection : LegalModel.EnumerationProjection art10p3NormModel :=
  art10p3NormMap.statement .duty "国务院海洋主管部门"
    (decode := art10p3NormMap.decodeExact
      "应当及时将勘探、开发合同转让、变更或者终止的信息通报有关机关"
      "国务院海洋主管部门应当及时将勘探、开发合同转让、变更或者终止的信息通报有关机关。")
    (proceduralTiming := some "及时")

@[legal_model] def art23p1NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt23p1.literalModel
    "具有第23条第1款三项违法行为之一的，国务院海洋主管部门可以撤销许可并撤回相关文件。"
    "仅核对第23条第1款。"
    [.art23p1PermitRevocation]

@[legal_model] def art23p1NormMap : LegalModel.EnumerationMapping art23p1NormModel :=
  art23p1NormModel.mapSingleExplicit
    "违反本法第七条、第九条第二款、第十条第一款规定，有下列行为之一的，国务院海洋主管部门可以撤销许可并撤回相关文件：\n（一）提交虚假材料取得许可的；\n（二）不履行勘探、开发合同义务或者履行合同义务不符合约定的；\n（三）未经同意，转让勘探、开发合同的权利、义务或者对勘探、开发合同作出重大变更的。"
    [.art23p1PermitRevocation]

@[norm_projection] def art23p1NormProjection : LegalModel.EnumerationProjection art23p1NormModel :=
  art23p1NormMap.statement .penalty "国务院海洋主管部门"
    (decode := art23p1NormMap.decodeExact
      "撤销许可并撤回相关文件"
      "违反本法第七条、第九条第二款、第十条第一款规定，有下列行为之一的，国务院海洋主管部门可以撤销许可并撤回相关文件：\n（一）提交虚假材料取得许可的；\n（二）不履行勘探、开发合同义务或者履行合同义务不符合约定的；\n（三）未经同意，转让勘探、开发合同的权利、义务或者对勘探、开发合同作出重大变更的。")
    (prerequisites := ["违反本法第七条、第九条第二款、第十条第一款规定，有下列行为之一：（一）提交虚假材料取得许可的；（二）不履行勘探、开发合同义务或者履行合同义务不符合约定的；（三）未经同意，转让勘探、开发合同的权利、义务或者对勘探、开发合同作出重大变更的"])
    (joinPrintedLines := true)

@[legal_model] def art23p2NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt23p2.literalModel
    "承包者有前款第二项行为的，还应当承担相应的赔偿责任。"
    "仅核对第23条第2款。"
    [.art23p2CompensationLiability]

@[legal_model] def art23p2NormMap : LegalModel.EnumerationMapping art23p2NormModel :=
  art23p2NormModel.mapSingleExplicit
    "承包者有前款第二项行为的，还应当承担相应的赔偿责任。"
    [.art23p2CompensationLiability]

@[norm_projection] def art23p2NormProjection : LegalModel.EnumerationProjection art23p2NormModel :=
  art23p2NormMap.statement .penalty "承包者"
    (decode := art23p2NormMap.decodeExact
      "承担相应的赔偿责任"
      "承包者有前款第二项行为的，还应当承担相应的赔偿责任。")
    (prerequisites := ["有前款第二项行为（不履行勘探、开发合同义务或者履行合同义务不符合约定）"])

@[legal_model] def art24p1NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt24.literalModel
    "有第24条五项程序性违法行为之一的，由国务院海洋主管部门责令改正并处二万元以上十万元以下罚款。"
    "仅核对第24条第1款。"
    [.art24p1ProceduralFine]

@[legal_model] def art24p1NormMap : LegalModel.EnumerationMapping art24p1NormModel :=
  art24p1NormModel.mapSingleExplicit
    "违反本法第八条第三款、第十条第二款、第十八条、第二十条、第二十二条规定，有下列行为之一的，由国务院海洋主管部门责令改正，处二万元以上十万元以下的罚款：\n（一）未按规定将勘探、开发合同副本报备案的；\n（二）转让、变更或者终止勘探、开发合同，未按规定报备案的；\n（三）未按规定汇交有关资料副本、实物样本或者目录的；\n（四）未按规定报告履行勘探、开发合同事项的；\n（五）不协助、配合监督检查的。"
    [.art24p1ProceduralFine]

@[norm_projection] def art24p1NormProjection : LegalModel.EnumerationProjection art24p1NormModel :=
  art24p1NormMap.statement .penalty "国务院海洋主管部门"
    (decode := art24p1NormMap.decodeExact
      "责令改正，处二万元以上十万元以下的罚款"
      "违反本法第八条第三款、第十条第二款、第十八条、第二十条、第二十二条规定，有下列行为之一的，由国务院海洋主管部门责令改正，处二万元以上十万元以下的罚款：\n（一）未按规定将勘探、开发合同副本报备案的；\n（二）转让、变更或者终止勘探、开发合同，未按规定报备案的；\n（三）未按规定汇交有关资料副本、实物样本或者目录的；\n（四）未按规定报告履行勘探、开发合同事项的；\n（五）不协助、配合监督检查的。")
    (prerequisites := ["违反本法第八条第三款、第十条第二款、第十八条、第二十条、第二十二条规定，有下列行为之一：（一）未按规定将勘探、开发合同副本报备案的；（二）转让、变更或者终止勘探、开发合同，未按规定报备案的；（三）未按规定汇交有关资料副本、实物样本或者目录的；（四）未按规定报告履行勘探、开发合同事项的；（五）不协助、配合监督检查的"])
    (quantityConstraint := some "二万元以上十万元以下")
    (joinPrintedLines := true)

@[legal_model] def art25p1NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt25.literalModel
    "未经许可或者未签订合同从事勘探、开发活动的，责令停止并处十万元以上五十万元以下罚款；有违法所得的，并处没收违法所得。"
    "仅核对第25条第1款。"
    [.art25p1UnauthorizedFine]

@[legal_model] def art25p1NormMap : LegalModel.EnumerationMapping art25p1NormModel :=
  art25p1NormModel.mapSingleExplicit
    "违反本法第八条第二款规定，未经许可或者未签订勘探、开发合同从事深海海底区域资源勘探、开发活动的，由国务院海洋主管部门责令停止违法行为，处十万元以上五十万元以下的罚款；有违法所得的，并处没收违法所得。"
    [.art25p1UnauthorizedFine]

@[norm_projection] def art25p1NormProjection : LegalModel.EnumerationProjection art25p1NormModel :=
  art25p1NormMap.statement .penalty "国务院海洋主管部门"
    (decode := art25p1NormMap.decodeExact
      "对未经许可或者未签订勘探、开发合同从事深海海底区域资源勘探、开发活动的，责令停止违法行为，处十万元以上五十万元以下的罚款；有违法所得的，并处没收违法所得"
      "违反本法第八条第二款规定，未经许可或者未签订勘探、开发合同从事深海海底区域资源勘探、开发活动的，由国务院海洋主管部门责令停止违法行为，处十万元以上五十万元以下的罚款；有违法所得的，并处没收违法所得。")
    (prerequisites := ["违反本法第八条第二款规定", "未经许可或者未签订勘探、开发合同从事深海海底区域资源勘探、开发活动"])
    (quantityConstraint := some "十万元以上五十万元以下")

@[legal_model] def art26p1NormModel : LegalModel (List PermitLiabilityNormClause) :=
  sourceArt26.literalModel
    "违反第9条第3款、第11条、第12条造成法定损害的，责令停止并处五十万元以上一百万元以下罚款，构成犯罪依法追刑责。"
    "仅核对第26条第1款。"
    [.art26p1DamageFine]

@[legal_model] def art26p1NormMap : LegalModel.EnumerationMapping art26p1NormModel :=
  art26p1NormModel.mapSingleExplicit
    "违反本法第九条第三款、第十一条、第十二条规定，造成海洋环境污染损害或者作业区域内文物、铺设物等损害的，由国务院海洋主管部门责令停止违法行为，处五十万元以上一百万元以下的罚款；构成犯罪的，依法追究刑事责任。"
    [.art26p1DamageFine]

@[norm_projection] def art26p1NormProjection : LegalModel.EnumerationProjection art26p1NormModel :=
  art26p1NormMap.statement .penalty "国务院海洋主管部门"
    (decode := art26p1NormMap.decodeExact
      "对造成海洋环境污染损害或者作业区域内文物、铺设物等损害的，责令停止违法行为，处五十万元以上一百万元以下的罚款；构成犯罪的，依法追究刑事责任"
      "违反本法第九条第三款、第十一条、第十二条规定，造成海洋环境污染损害或者作业区域内文物、铺设物等损害的，由国务院海洋主管部门责令停止违法行为，处五十万元以上一百万元以下的罚款；构成犯罪的，依法追究刑事责任。")
    (prerequisites := ["违反本法第九条第三款、第十一条、第十二条规定", "造成海洋环境污染损害或者作业区域内文物、铺设物等损害"])
    (quantityConstraint := some "五十万元以上一百万元以下")

/-! ## 八、合同终止后的备案与继续作业（第8、10、24、25条）

固定同一作业曾签合同且该合同已经终止。另有合同是否覆盖本次作业、许可是否仍在，
均须另核。未备案仍在期限内只说明截至观察时尚未逾期。 -/

/-- 已报取首次符合要求的备案日，未报取观察日。日数从终止起依法核计。 -/
@[legal_model, legal_non_action] inductive TerminationFiling where
  | filed (day : Nat)
  | outstanding (day : Nat)
  | unknown

-- 第10条第2款明列的事件由 filingEventsMapping 绑定。以下仅标记日数的证据来源。
attribute [legal_auxiliary "首次合规备案日的计时输入，不表示已按期履行"] TerminationFiling.filed
attribute [legal_auxiliary "截至观察日尚未备案的计时输入，不表示已逾期"] TerminationFiling.outstanding
attribute [legal_auxiliary "缺少可核实的备案或观察记录，不能推定未报"] TerminationFiling.unknown

/-- 第10条第2款，仅判断是否已发生逾期，逾期补报不改写首次备案日。 -/
@[legal_model] def terminationOverdue : LegalModel (TerminationFiling → FactStatus) :=
  ⟨{ source := sourceArt10p2
     methods := [.literal]
     conclusion := "合同终止后第三十日仍可备案，超过第三十日才报或逾期仍未报，构成逾期。"
     scopeNote := "限已核实终止的合同，备案日或尚未备案的观察日不能核实时保留待定。"
     externalFacts := ["终止事实", "按规定报备案的日期或未备案的观察日期"] },
   fun evidence => match evidence with
   | .filed d => .ofBool (!contractChangeFilingTimely .termination true d)
   | .outstanding d => .ofBool (decide (30 < d))
   | .unknown => .undetermined⟩

theorem terminationOverdue_status (d : Nat) :
    let result : FactStatus := if 30 < d then .established else .negated
    terminationOverdue.expected (.filed d) = result ∧
    terminationOverdue.expected (.outstanding d) = result ∧
    terminationOverdue.expected .unknown = .undetermined := by
  have timely := changeFiling_iff .termination true d
  by_cases h : 30 < d
  · have late := Bool.eq_false_iff.mpr (fun ht => (Nat.not_le.mpr h) (timely.mp ht).2)
    simp [terminationOverdue, FactStatus.ofBool, h, late]
  · simp [terminationOverdue, FactStatus.ofBool, h, timely.mpr ⟨rfl, Nat.le_of_not_gt h⟩]

/-- 第24条第（二）项终止备案分支。输出责令改正并处罚款的事由、拟罚金额符合性。 -/
@[legal_model] def terminationSanction :
    LegalModel (TerminationFiling → Nat → FactStatus × FactStatus) :=
  ⟨{ source := sourceArt24
     methods := [.literal, .systematic]
     supporting := [⟨sourceArt10p2, .relatedProvision, "终止备案期限。"⟩]
     conclusion := "第（二）项终止备案逾期触发责令改正并处二万元至十万元罚款。"
     scopeNote := "只核本项逾期原因，不判补报后尚须改正的内容、一般减免与并罚。"
     externalFacts := ["终止备案信息", "拟罚金额（分）"] },
   fun evidence amount =>
     let late := terminationOverdue.expected evidence
     (late, late.and (.ofBool (art24FineAdmissible (some .unfiledContractChangeOrTermination) amount)))⟩

theorem terminationSanction_status (e : TerminationFiling) (n : Nat) :
    terminationSanction.expected e n =
      (terminationOverdue.expected e, if 2000000 ≤ n ∧ n ≤ 10000000 then
        terminationOverdue.expected e else .negated) := by
  have h := art24Fine_iff (some .unfiledContractChangeOrTermination) n
  simp only [Option.isSome_some, true_and] at h
  unfold terminationSanction
  by_cases b : 2000000 ≤ n ∧ n ≤ 10000000
  · simp only [ite_eq_left b, h.mpr b]
    cases terminationOverdue.expected e <;> rfl
  · have hn := Bool.eq_false_iff.mpr (mt h.mp b)
    simp only [ite_eq_right b, hn]
    cases terminationOverdue.expected e <;> rfl

/-- 原合同已终止。另一份签订并生效的国际海底管理局合同须覆盖同一作业。 -/
@[legal_model] structure AfterTermination where
  operating : FactStatus
  permit : FactStatus
  replacement : FactStatus

/-- 第8条第2款持续资格读法，独立于第25条罚则解释。 -/
@[legal_model] def continuingAuthority : LegalModel (AfterTermination → FactStatus) :=
  ⟨{ source := sourceArt8p2
     methods := [.systematic]
     supporting := [⟨sourceArt10p2, .relatedProvision, "原合同可以终止。"⟩]
     conclusion := "若要求作业时仍具备承包者资格，原合同终止后须核许可和另有的有效合同。"
     assumptions := ["承包者资格须持续至作业时。"]
     scopeNote := "不推定合同终止撤销许可或备案恢复资格。"
     externalFacts := ["许可状态", "其他覆盖本次作业的有效合同"] },
   fun c => mayEngageExplorationOrDevelopment c.permit c.replacement⟩

theorem continuingAuthority_status (c : AfterTermination) :
    continuingAuthority.expected c =
      if c.permit = .negated ∨ c.replacement = .negated then .negated
      else if c.permit = .established ∧ c.replacement = .established then .established
      else .undetermined :=
  authorization_status _ _

/-- true 检验作业时有效合同，false 只检验是否曾经签订。 -/
@[legal_model] def continuedLiability :
    LegalModel (Bool → AfterTermination → FactStatus → Nat → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := sourceArt25
     methods := [.literal, .systematic]
     supporting := [⟨sourceArt8p2, .relatedProvision, "签订合同成为承包者后方可作业。"⟩,
       ⟨sourceArt10p2, .relatedProvision, "合同终止后另有备案义务。"⟩]
     conclusion := "比较曾经签订与仍有有效合同两种读法下的停止并处罚款、金额符合性和没收。"
     scopeNote := "同一作业的原合同已签后终止。两读法均待复核，不从备案推定处罚。"
     externalFacts := ["是否继续作业", "许可", "替代合同", "违法所得有无", "拟罚金额（分）"] },
   fun current c gains n => art25Liability c.operating c.permit
     (if current then c.replacement else .established) gains n⟩

@[legal_model] def terminationReading : LegalModel (Bool → Interpretation.Candidate AfterTermination) :=
  ⟨{ source := sourceArt25
     methods := [.literal, .systematic]
     conclusion := "第25条未签订是否涵盖曾签后终止，并列两种待核读法。"
     scopeNote := "只比较停止并处罚款的触发，不以金额或所得替代触发条件。" },
   fun current => {
     id := if current then "seabed.current" else "seabed.signed"
     provisionId := "cn_07_017@2016-02-26#25.1"
     methods := if current then [.systematic] else [.literal]
     basis := { kind := .statutoryText
                sourceTitle := "中华人民共和国深海海底区域资源勘探开发法"
                effectiveDate := some 20160501
                scopeNote := if current then "结合第8条第2款核作业时合同。" else "按签订历史核验。" }
     status := .unverified
     applies := fun c => c.operating = .established
     holds := fun c => c.operating = .established ∧
       (c.permit = .negated ∨ (current = true ∧ c.replacement = .negated)) }⟩

/-- 只比较明确相反的结论，待定与肯定不算明确相反。 -/
theorem terminationSplit_iff (c : AfterTermination) (g : FactStatus) (n : Nat) :
    ((continuedLiability.expected false c g n).1 = .negated ∧
     (continuedLiability.expected true c g n).1 = .established) ↔
      c.operating = .established ∧ c.permit = .established ∧ c.replacement = .negated := by
  obtain ⟨a,p,r⟩ := c
  simp only [continuedLiability, art25Liability]
  cases a <;> cases p <;> cases r <;> decide

theorem termination_disagreement :
    Interpretation.DisagreeOn
      (fun c => (terminationReading.expected false).applies c ∧
        (terminationReading.expected true).applies c ∧ continuingAuthority.expected c = .negated)
      (terminationReading.expected false).holds (terminationReading.expected true).holds := by
  exact ⟨⟨.established, .established, .negated⟩, ⟨rfl, rfl, rfl⟩, Or.inr ⟨⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, by
    simp [terminationReading]⟩⟩

/-- 所得待核、拟罚金额越界均不改变停止事由。合同存续读法对应持续资格的否定。 -/
theorem continuedLiability_status (current : Bool) (c : AfterTermination) (g : FactStatus) (n : Nat) :
    let qualified := if current then continuingAuthority.expected c else c.permit
    let trigger := c.operating.and qualified.not
    continuedLiability.expected current c g n =
      (trigger, if 10000000 ≤ n ∧ n ≤ 50000000 then trigger else .negated, trigger.and g) := by
  have h : (c.permit.not.or (if current then c.replacement else FactStatus.established).not) =
      (if current then continuingAuthority.expected c else c.permit).not := by
    obtain ⟨a,p,r⟩ := c
    cases current <;> cases p <;> cases r <;> rfl
  simp only [continuedLiability, art25Liability, h]
  by_cases b : 10000000 ≤ n ∧ n ≤ 50000000 <;> simp only [b, decide_false,
    ite_false] <;>
    cases c.operating.and (if current then continuingAuthority.expected c else c.permit).not <;> rfl

/-- 曾签后终止、许可仍在且没有替代合同时，备案迟早只改变程序责任。
同一拟罚数额同时在两条幅度内的唯一交点为十万元，不能据此推导并罚。 -/
theorem terminationFineIntersection (d n : Nat) (g : FactStatus) :
    let c : AfterTermination := ⟨.established, .established, .negated⟩
    ((terminationSanction.expected (.filed d) n).2 = .established ∧
      (continuedLiability.expected true c g n).2.1 = .established) ↔
      30 < d ∧ n = 10000000 := by
  dsimp only
  rw [terminationSanction_status, (terminationOverdue_status d).1, continuedLiability_status]
  change ((if 2000000 ≤ n ∧ n ≤ 10000000 then
      (if 30 < d then FactStatus.established else .negated) else .negated) = .established ∧
    (if 10000000 ≤ n ∧ n ≤ 50000000 then FactStatus.established else .negated) = .established) ↔ _
  by_cases a : 2000000 ≤ n ∧ n ≤ 10000000 <;>
    by_cases b : 10000000 ≤ n ∧ n ≤ 50000000 <;>
    by_cases h : 30 < d <;> simp [a, b, h] <;> omega

example :
    terminationSanction.expected (.filed 30) 10000000 = (.negated, .negated) ∧
    terminationSanction.expected (.outstanding 30) 10000000 = (.negated, .negated) ∧
    contractChangeFilingTimely .termination false 30 = false ∧
    terminationSanction.expected (.filed 31) 10000000 = (.established, .established) ∧
    terminationSanction.expected (.outstanding 31) 10000000 = (.established, .established) ∧
    terminationSanction.expected .unknown 1999999 = (.undetermined, .negated) ∧
    terminationSanction.expected .unknown 2000000 = (.undetermined, .undetermined) := by decide

example :
    let c : AfterTermination := ⟨.established, .established, .negated⟩
    terminationSanction.expected (.filed 30) 2000000 = (.negated, .negated) ∧
    continuedLiability.expected true c .negated 10000000 = (.established, .established, .negated) ∧
    continuedLiability.expected false c .established 10000000 = (.negated, .negated, .negated) ∧
    continuedLiability.expected true c .undetermined 50000000 = (.established, .established, .undetermined) ∧
    continuedLiability.expected true c .established 50000001 = (.established, .negated, .established) ∧
    continuedLiability.expected true {c with replacement := .undetermined} .negated 10000000 =
      (.undetermined, .undetermined, .negated) ∧
    continuedLiability.expected true {c with replacement := .established} .established 10000000 =
      (.negated, .negated, .negated) ∧
    continuedLiability.expected false {c with permit := .negated} .negated 10000000 =
      (.established, .established, .negated) := by decide

/-- 两种解释与任意金额、所得输入下的执行结果一致，均未获采纳。 -/
theorem terminationReading_iff (current : Bool) (c : AfterTermination) (g : FactStatus) (n : Nat) :
    (terminationReading.expected current).status = .unverified ∧
    ((terminationReading.expected current).holds c ↔
      (continuedLiability.expected current c g n).1 = .established) := by
  constructor
  · rfl
  · simp only [continuedLiability, terminationReading, (art25Liability_iff _ _ _ _ _).1]
    cases current <;> simp

end CnLaw.Semantics.DeepSeabed
