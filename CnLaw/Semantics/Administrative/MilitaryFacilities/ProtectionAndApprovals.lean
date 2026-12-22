import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 形式化范围：《中华人民共和国军事设施保护法》（2021 年修订，2021-08-01 起施行）

本模块面向全国性法律目录中尚未登记语义覆盖的《中华人民共和国军事设施保护法》（`cn_04_016`，
2021 年 6 月 10 日第十三届全国人民代表大会常务委员会第二十九次会议修订，中华人民共和国主席令第八十七号公布，
2021 年 8 月 1 日起施行；官方全文见中国人大网
`http://www.npc.gov.cn/npc/c2/c30834/202106/t20210610_311891.html`），对以下六组核心可执行规则进行纯 Lean 4 形式化建模与性质证明：

1. **施行日期与适用范围边界（第 72、69、70 条）**：2021-08-01 施行临界日期，以及武警部队军事设施“适用本法”与国防科技工业重要武器装备设施“参照本法有关规定执行”的规范区分；
2. **军事禁区、军事管理区及外围安全控制范围划定权限（第 11、15、19 条）**：五类区域的分级划定主体、临时军事禁区/管理区的备案与涉海事前征求意见要求，以及第 11 条与第 19 条关于“特别重要的陆地、水域军事禁区”外围安全控制范围划定主体的文义缺口与体系解释分歧（对应审计线索 `aec6dcd7991b`）；
3. **陆地/水域禁区、管理区与军民合用港口内禁止活动及审批与事前同意（第 18、23、24 条）**：水域禁区绝对禁止无审批例外、陆地禁区战区级以上审批、陆地/水域管理区军级以上审批、水域管理区水产养殖绝对禁止与捕捞“不影响军用舰船行动”条件、军民合用港口地方管理水域由军事设施管理单位事前同意；
4. **规划与建设项目征求军事机关意见的 30 日 / 90 日答复期限与审批门控（第 36 条）**：未征求意见须补充征求、审批中内容改变可能影响保护须再次征求，以及 30 日常规答复期与 延长答复通常不超过 90 日及其例外；
5. **军事设施拆除、迁建、改建、改作民用及军民合用分级审批（第 38、40 条）**：拆除/迁建/改作民用报国务院和中央军委（或其授权机关）批准 vs 改建由有关军事机关批准；军用机场/港口军民合用报国务院和中央军委批准 vs 军用码头由省级政府/国务院有关部门会同战区级军事机关批准；
6. **作战工程保护与第七章罚则对照及法条盲区（第 28、55、56 条）**：开山采石/采矿/爆破绝对禁止并没收产品和违法所得、修筑建筑物/构筑物/道路/农田水利基本建设危害安全时警告责令改正，并依“反隐藏冲突铁律”显性证出第 28 条第 1 款“采伐林木”未列入第 55 条罚则、第 28 条第 3 款未经师级以上批准对作战工程进行摄录勘测未列入第 56 条罚则的两处文义缺口（本法第 34、57 条边防海防管控设施搭建民用设施缺口已有仓内既有证明 `CnLaw.Findings.NationalAudit.Administrative.militaryFacilities_art34_art57_build_facility_gap`，不重复建模，仅在覆盖登记中补录）。

## 计量口径与建模约束
- **日期与期限**：施行日期采用公历 `YYYYMMDD` 整数（`20210801`）；第 36 条第 3 款答复期限以整数自然日（`Nat`）表达，常规上限 `30` 日、延长时通常不超过 `90` 日；
- **三值认识状态**：涉海事管理机构职权、事前征求意见、项目是否可能影响军事设施保护、是否影响军用舰船行动等需外部查明的事实采用 `CnLaw.Organization.FactStatus` 与 `Option` 表达，缺证保持 `.undetermined`，绝不静默推定成立或否定。

## 建模边界（未建模事项）
- “特别重要”“影响飞行安全”“危害军事设施安全和使用效能”“情节严重”“通常不得超过九十日”的例外正当理由等开放裁量认定作为外部输入；
- 配套行政法规《中华人民共和国军事设施保护法实施办法》（2001 年 1 月 12 日国务院、中央军委令第 298 号公布施行，截至 2026 年尚未随 2021 年母法全面修订）的具体细则、涉林木采伐适用《森林法》或本法第 60 条第（五）项/第 66 条第 2 款兜底衔接，以及刑事责任与民事赔偿数额留待外部法教义与配套规范核验。
-/

namespace CnLaw.Semantics.Administrative.MilitaryFacilities
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Shared.ActionVocabulary

/-! ## 一、施行时间与适用范围边界（第 72、69、70 条） -/

/-- 法定施行日期：2021 年 8 月 1 日（`YYYYMMDD`）。 -/
@[legal_model] def effectiveDate : Nat := 20210801

/-- 按公历 `YYYYMMDD` 判断 2021 年修订《军事设施保护法》当日是否已施行，非法日期返回 `false`。 -/
@[legal_model] def inForceOn (ymd : Nat) : Bool :=
  (TimePeriod.Ymd.ofDay? ymd).isSome && decide (effectiveDate ≤ ymd)

@[legal_source] def sourceArt72 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 72, "1"⟩
  quotation := "本法自2021年8月1日起施行。"

@[legal_model] def effectiveDateBinding : LegalModel (Nat × (Nat → Bool)) :=
  ⟨{ source := sourceArt72
     methods := [.literal]
     conclusion := "2021 年修订《军事设施保护法》自 2021 年 8 月 1 日起施行，此前尚未生效，当日及之后处于施行状态。"
     scopeNote := "仅刻画 2021 年修订文本整体施行起点，不涉及旧法时期行为的溯及力或过渡适用。"
     assumptions := ["先按公历校验 YYYYMMDD 输入，仅对合法日期比较施行起点。"] },
   (effectiveDate, inForceOn)⟩

/-- 第 72 条充要定理：2021 年修订文本于指定日期已施行，当且仅当输入是合法公历日期且不早于 20210801。 -/
theorem art72_in_force_iff (ymd : Nat) :
    inForceOn ymd = true ↔ (TimePeriod.Ymd.ofDay? ymd).isSome = true ∧ 20210801 ≤ ymd := by
  rw [inForceOn, Bool.and_eq_true]
  exact and_congr_right fun _ => decide_eq_true_iff

/-- 第 72 条临界日期具体锚：2021-07-31 未施行，2021-08-01 施行。 -/
theorem art72_effective_cliff_concrete :
    inForceOn 20210731 = false ∧ inForceOn 20210801 = true := by
  decide

-- 非法日、非法月和平年 2 月 29 日均不能触发施行判断，闰年 2 月 29 日可正常比较。
example : inForceOn 20210832 = false := by decide
example : inForceOn 20219999 = false := by decide
example : inForceOn 20211301 = false := by decide
example : inForceOn 20230229 = false := by decide
example : inForceOn 20240229 = true := by decide

/-- 第 69、70 条明列的两类特别适用对象。 -/
@[legal_model, legal_non_action] inductive SpecialFacilitySubject where
  /-- 中国人民武装警察部队所属军事设施（第 69 条）。 -/
  | armedPoliceMilitaryFacility
  /-- 国防科技工业重要武器装备的科研、生产、试验、存储等设施（第 70 条）。 -/
  | defenseTechKeyWeaponFacility
  deriving DecidableEq, Repr

/-- 第 69、70 条区分的两种规范适用方式。 -/
@[legal_model, legal_non_action] inductive ApplicationMode where
  /-- 适用本法（第 69 条）。 -/
  | directApplication
  /-- 参照本法有关规定执行（第 70 条）。 -/
  | referenceApplication
  deriving DecidableEq, Repr

/-- 第 69、70 条：武警部队所属军事设施直接适用本法；国防科技工业重要武器装备设施参照本法有关规定执行。 -/
@[legal_model] def applicationModeOf : SpecialFacilitySubject → ApplicationMode
  | .armedPoliceMilitaryFacility => .directApplication
  | .defenseTechKeyWeaponFacility => .referenceApplication

@[legal_source] def sourceArt69 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 69, "1"⟩
  quotation := "中国人民武装警察部队所属军事设施的保护，适用本法。"

@[legal_source] def sourceArt70 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 70, "1"⟩
  quotation := "国防科技工业重要武器装备的科研、生产、试验、存储等设施的保护，参照本法有关规定执行。具体办法和设施目录由国务院和中央军事委员会规定。"

@[legal_model] def specialSubjectScope : LegalModel (List SpecialFacilitySubject) :=
  ⟨{ source := sourceArt69
     methods := [.literal, .systematic]
     conclusion := "第 69 条与第 70 条分别明列武警部队所属军事设施与国防科技工业重要武器装备科研、生产、试验、存储等设施两类附则适用对象。"
     scopeNote := "仅列举附则明示的两类对象，不包含第 2 条一般军事设施列举。"
     supporting := [⟨sourceArt70, .relatedProvision, "第 70 条明列国防科技工业重要武器装备的科研、生产、试验、存储等设施。"⟩] },
   [.armedPoliceMilitaryFacility, .defenseTechKeyWeaponFacility]⟩

@[legal_model] def specialSubjectMapping : LegalModel.EnumerationMapping specialSubjectScope :=
  { entries := [("中国人民武装警察部队所属军事设施", [.armedPoliceMilitaryFacility]),
      ("国防科技工业重要武器装备的科研、生产、试验、存储等设施", [.defenseTechKeyWeaponFacility])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def applicationModeScope : LegalModel (List ApplicationMode) :=
  ⟨{ source := sourceArt69
     methods := [.literal, .systematic]
     conclusion := "第 69 条规定‘适用本法’，第 70 条规定‘参照本法有关规定执行’，二者在规范适用强度上明确区分。"
     scopeNote := "不替代国务院和中央军事委员会依第 70 条另行制定的具体办法和设施目录。"
     supporting := [⟨sourceArt70, .relatedProvision, "第 70 条规定参照本法有关规定执行。"⟩] },
   [.directApplication, .referenceApplication]⟩

@[legal_model] def applicationModeMapping : LegalModel.EnumerationMapping applicationModeScope :=
  { entries := [("适用本法", [.directApplication]),
      ("参照本法有关规定执行", [.referenceApplication])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art69Art70Binding : LegalModel (SpecialFacilitySubject → ApplicationMode) :=
  ⟨applicationModeScope.reading, applicationModeOf⟩

/-- 第 69、70 条适用强度分流定理：武警部队军事设施直接适用本法，国防科技工业重要武器装备设施仅参照执行，二者不等同。 -/
theorem art69_art70_application_mode_split :
    applicationModeOf .armedPoliceMilitaryFacility = .directApplication ∧
    applicationModeOf .defenseTechKeyWeaponFacility = .referenceApplication ∧
    applicationModeOf .armedPoliceMilitaryFacility ≠ applicationModeOf .defenseTechKeyWeaponFacility := by
  decide

/-! ## 二、军事禁区、军事管理区及安全控制范围划定权限与第 11/19 条衔接分歧（第 11、15、19 条） -/

/-- 第 11、15 条涉及的五类军事保护区域划定对象。 -/
@[legal_model, legal_non_action] inductive ZoneDelineationKind where
  /-- 一般陆地和水域的军事禁区（第 11 条第 1 款前段）。 -/
  | ordinaryLandWaterRestrictedZone
  /-- 陆地和水域的军事管理区适用第 11 条，不据第 19 条划定外围。 -/
  | landWaterAdminZone
  /-- 空中军事禁区（第 11 条第 1 款后段）。 -/
  | airRestrictedZone
  /-- 特别重要的陆地、水域军事禁区（第 11 条第 1 款后段）。 -/
  | speciallyImportantLandWaterRestrictedZone
  /-- 陆地、水域临时军事禁区、临时军事管理区（第 15 条第 1 款）。 -/
  | temporaryLandWaterZone
  deriving DecidableEq, Repr

/-- 第 11、15、19 条明列的四类区域划定主体组合。 -/
@[legal_model, legal_non_action] inductive DelineationAuthority where
  /-- 省、自治区、直辖市人民政府和有关军级以上军事机关（第 11 条第 1 款）。 -/
  | provincialAndArmyJoint
  /-- 省、自治区、直辖市人民政府、国务院有关部门和有关军级以上军事机关（第 11 条第 1 款）。 -/
  | provincialStateCouncilDeptAndArmyJoint
  /-- 国务院和中央军事委员会（第 11 条第 1 款）。 -/
  | stateCouncilAndCMC
  /-- 县级以上地方人民政府和有关团级以上军事机关（第 15 条第 1 款）。 -/
  | countyAndRegimentJoint
  deriving DecidableEq, Repr

/-- 第 11 条第 1 款与第 15 条第 1 款：判断指定划定主体组合是否有权划定该类区域范围。 -/
@[legal_model] def zoneDelineationAuthorized (z : ZoneDelineationKind) (auth : DelineationAuthority) : Bool :=
  match z, auth with
  | .ordinaryLandWaterRestrictedZone, .provincialAndArmyJoint => true
  | .ordinaryLandWaterRestrictedZone, .provincialStateCouncilDeptAndArmyJoint => true
  | .landWaterAdminZone, .provincialAndArmyJoint => true
  | .landWaterAdminZone, .provincialStateCouncilDeptAndArmyJoint => true
  | .airRestrictedZone, .stateCouncilAndCMC => true
  | .speciallyImportantLandWaterRestrictedZone, .stateCouncilAndCMC => true
  | .temporaryLandWaterZone, .countyAndRegimentJoint => true
  | _, _ => false

/-- 第 15 条第 1 款：划定陆地、水域临时军事禁区/管理区的程序要件核验（主体须为县级以上政府+团级以上军事机关、
各自向上一级机关备案、涉及有关海事管理机构职权时须在划定前征求其意见）。备案项合指双方各自备案，公告另核。 -/
@[legal_model] def art15TemporaryZoneValid (auth : Option DelineationAuthority)
    (filedWithHigherLevel involvesMaritime maritimeConsultedBeforehand : FactStatus) : FactStatus :=
  let authStatus : FactStatus :=
    match auth with
    | none => .undetermined
    | some .countyAndRegimentJoint => .established
    | some _ => .negated
  let maritimeGate : FactStatus :=
    match involvesMaritime with
    | .negated => .established
    | .undetermined => .undetermined
    | .established => maritimeConsultedBeforehand
  FactStatus.all [authStatus, filedWithHigherLevel, maritimeGate]

/-- 第 19 条第 1 款（严格文义读法）：仅授权省级人民政府与有关军事机关（或再加国务院有关部门）在
“共同划定陆地、水域军事禁区范围的同时”于禁区外围共同划定安全控制范围。
对由国务院和中央军委依第 11 条划定的“特别重要的陆地、水域军事禁区”，严格文义下既无权由省级组合共同划定主禁区，
亦未在本条文义中列明国务院和中央军委为安全控制范围划定主体（对应审计线索 `aec6dcd7991b`）。 -/
@[legal_model] def art19SecurityControlLiteralAuthorized
    (z : ZoneDelineationKind) (auth : DelineationAuthority) : Bool :=
  match z, auth with
  | .ordinaryLandWaterRestrictedZone, .provincialAndArmyJoint => true
  | .ordinaryLandWaterRestrictedZone, .provincialStateCouncilDeptAndArmyJoint => true
  | _, _ => false

/-- 第 19 条第 1 款结合第 9、11 条（体系/举轻以明重读法）：对特别重要的陆地、水域军事禁区，
国务院和中央军委在划定其禁区范围的同时一并划定外围安全控制范围。 -/
@[legal_model] def art19SecurityControlSystematicAuthorized
    (z : ZoneDelineationKind) (auth : DelineationAuthority) : Bool :=
  match z, auth with
  | .ordinaryLandWaterRestrictedZone, .provincialAndArmyJoint => true
  | .ordinaryLandWaterRestrictedZone, .provincialStateCouncilDeptAndArmyJoint => true
  | .speciallyImportantLandWaterRestrictedZone, .stateCouncilAndCMC => true
  | _, _ => false

@[legal_source] def sourceArt11p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 11, "1"⟩
  quotation := "陆地和水域的军事禁区、军事管理区的范围，由省、自治区、直辖市人民政府和有关军级以上军事机关共同划定，或者由省、自治区、直辖市人民政府、国务院有关部门和有关军级以上军事机关共同划定。空中军事禁区和特别重要的陆地、水域军事禁区的范围，由国务院和中央军事委员会划定。"

@[legal_source] def sourceArt15p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 15, "1"⟩
  quotation := "军队为执行任务设置的临时军事设施需要划定陆地、水域临时军事禁区、临时军事管理区范围的，由县级以上地方人民政府和有关团级以上军事机关共同划定，并各自向上一级机关备案。其中，涉及有关海事管理机构职权的，应当在划定前征求其意见。划定之后，由县级以上地方人民政府或者有关海事管理机构予以公告。"

@[legal_source] def sourceArt19p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 19, "1"⟩
  quotation := "在陆地、水域军事禁区内采取的防护措施不足以保证军事设施安全保密和使用效能，或者陆地、水域军事禁区内的军事设施具有重大危险因素的，省、自治区、直辖市人民政府和有关军事机关，或者省、自治区、直辖市人民政府、国务院有关部门和有关军事机关根据军事设施性质、地形和当地经济建设、社会发展情况，可以在共同划定陆地、水域军事禁区范围的同时，在禁区外围共同划定安全控制范围，并在其外沿设置安全警戒标志。"

@[legal_model] def zoneDelineationScope : LegalModel (List ZoneDelineationKind) :=
  ⟨{ source := sourceArt11p1
     methods := [.literal, .systematic]
     conclusion := "第 11 条第 1 款与第 15 条第 1 款明列一般陆地和水域禁区/管理区、空中军事禁区、特别重要的陆地/水域军事禁区以及临时陆地/水域禁区/管理区五类划定对象。"
     scopeNote := "不包括第 27 条未划入禁区/管理区的作战工程安全保护范围。"
     supporting := [⟨sourceArt15p1, .relatedProvision, "第 15 条第 1 款规定陆地、水域临时军事禁区、临时军事管理区的划定。"⟩] },
   [.ordinaryLandWaterRestrictedZone, .landWaterAdminZone, .airRestrictedZone, .speciallyImportantLandWaterRestrictedZone, .temporaryLandWaterZone]⟩

@[legal_model] def zoneDelineationMapping : LegalModel.EnumerationMapping zoneDelineationScope :=
  { entries := [("陆地和水域的军事禁区、军事管理区", [.ordinaryLandWaterRestrictedZone, .landWaterAdminZone]),
      ("空中军事禁区", [.airRestrictedZone]),
      ("特别重要的陆地、水域军事禁区", [.speciallyImportantLandWaterRestrictedZone]),
      ("陆地、水域临时军事禁区、临时军事管理区", [.temporaryLandWaterZone])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def delineationAuthorityScope : LegalModel (List DelineationAuthority) :=
  ⟨{ source := sourceArt11p1
     methods := [.literal, .systematic]
     conclusion := "第 11 条第 1 款与第 15 条第 1 款明列四类区域划定主体组合，分别对应一般区域、空中与特别重要禁区以及临时区域。"
     scopeNote := "仅刻画法定划定主体类型，不验证现实中具体机关的行政区划管辖边界。"
     supporting := [⟨sourceArt15p1, .relatedProvision, "第 15 条第 1 款规定县级以上地方人民政府和有关团级以上军事机关共同划定临时区域。"⟩] },
   [.provincialAndArmyJoint, .provincialStateCouncilDeptAndArmyJoint, .stateCouncilAndCMC, .countyAndRegimentJoint]⟩

@[legal_model] def delineationAuthorityMapping : LegalModel.EnumerationMapping delineationAuthorityScope :=
  { entries := [("省、自治区、直辖市人民政府和有关军级以上军事机关", [.provincialAndArmyJoint]),
      ("省、自治区、直辖市人民政府、国务院有关部门和有关军级以上军事机关", [.provincialStateCouncilDeptAndArmyJoint]),
      ("国务院和中央军事委员会", [.stateCouncilAndCMC]),
      ("县级以上地方人民政府和有关团级以上军事机关", [.countyAndRegimentJoint])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art11Art15Art19Binding :
    LegalModel ((ZoneDelineationKind → DelineationAuthority → Bool) ×
      (Option DelineationAuthority → FactStatus → FactStatus → FactStatus → FactStatus) ×
      (ZoneDelineationKind → DelineationAuthority → Bool) ×
      (ZoneDelineationKind → DelineationAuthority → Bool)) :=
  ⟨{ source := sourceArt19p1
     methods := [.literal, .systematic]
     conclusion := "第 11、15 条清晰划分五类区域划定权限；第 19 条第 1 款将外围安全控制范围划定绑定于省级政府与军事机关‘共同划定陆地、水域军事禁区范围的同时’，导致严格文义下对国务院和中央军委划定的特别重要陆地、水域军事禁区形成主体衔接真空，而体系读法下由国务院和中央军委一并划定，二者存在解释分歧。"
     scopeNote := "并列呈现严格文义与体系读法，不自行宣告某一种解释已获有权机关采纳；‘防护措施不足’与‘重大危险因素’属外部事实判断。"
     supporting :=
       [⟨sourceArt11p1, .relatedProvision, "第 11 条第 1 款将特别重要的陆地、水域军事禁区划定权专属配置给国务院和中央军事委员会。"⟩,
        ⟨sourceArt15p1, .relatedProvision, "第 15 条第 1 款规定临时军事禁区/管理区的划定主体、备案及涉海事前征求意见程序。"⟩]
     externalFacts := ["军事禁区是否属于‘特别重要’、是否具有重大危险因素、是否涉及海事管理机构职权及是否完成备案与公告。"] },
   (zoneDelineationAuthorized, art15TemporaryZoneValid,
     art19SecurityControlLiteralAuthorized, art19SecurityControlSystematicAuthorized)⟩

/-- 第 11、15 条区域划定权限充要定理。 -/
theorem art11_art15_delineation_authority_iff (z : ZoneDelineationKind) (auth : DelineationAuthority) :
    zoneDelineationAuthorized z auth = true ↔
      ((z = .ordinaryLandWaterRestrictedZone ∨ z = .landWaterAdminZone) ∧
        (auth = .provincialAndArmyJoint ∨ auth = .provincialStateCouncilDeptAndArmyJoint)) ∨
      ((z = .airRestrictedZone ∨ z = .speciallyImportantLandWaterRestrictedZone) ∧
        auth = .stateCouncilAndCMC) ∨
      (z = .temporaryLandWaterZone ∧ auth = .countyAndRegimentJoint) := by
  cases z <;> cases auth <;> decide

/-- 第 15 条第 1 款涉海事前征求意见强制门控定理：涉及海事管理机构职权且未在划定前征求其意见的，划定程序恒为 `.negated`。 -/
theorem art15_maritime_consultation_required (auth : Option DelineationAuthority) (filed : FactStatus) :
    art15TemporaryZoneValid auth filed .established .negated = .negated := by
  cases auth with
  | none => cases filed <;> decide
  | some a => cases a <;> cases filed <;> decide

/-- 第 11、19 条衔接真空定理（审计线索 `aec6dcd7991b`）：在严格文义读法下，无论选取哪一法定划定主体组合，
均无法同时满足第 11 条第 1 款与第 19 条第 1 款对特别重要的陆地、水域军事禁区划定外围安全控制范围的要求。 -/
theorem art11_art19_specially_important_literal_gap (auth : DelineationAuthority) :
    art19SecurityControlLiteralAuthorized .speciallyImportantLandWaterRestrictedZone auth = false := by
  cases auth <;> rfl

/-- 第 11、19 条双解释分歧定理：对特别重要的陆地、水域军事禁区由国务院和中央军委划定外围安全控制范围时，
严格文义读法返回 `false` 而体系读法返回 `true`。 -/
theorem art11_art19_literal_vs_systematic_divergence :
    art19SecurityControlLiteralAuthorized .speciallyImportantLandWaterRestrictedZone .stateCouncilAndCMC = false ∧
    art19SecurityControlSystematicAuthorized .speciallyImportantLandWaterRestrictedZone .stateCouncilAndCMC = true := by
  decide

/-! ## 三、陆地/水域禁区、管理区与军民合用港口内禁止活动及审批与事前同意（第 18、23、24 条） -/

/-- 第 18、23、24、28 条涉及的主体标记。管理单位不参与军队层级比较。 -/
@[legal_model, legal_non_action] inductive MilitaryApprovalRank where
  /-- 军事设施管理单位（第 24 条第 1 款）。 -/
  | managementUnit
  /-- 师级以上的上级主管军事机关（第 28 条第 3 款）。 -/
  | divisionOrAbove
  /-- 军级以上军事机关（第 23 条第 1、2 款）。 -/
  | armyOrAbove
  /-- 战区级以上军事机关（第 18 条第 1 款）。 -/
  | theaterCommandOrAbove
  deriving DecidableEq, Repr

/-- 管理单位没有可与军事机关比较的级别。 -/
@[legal_auxiliary "仅为军事机关提供级别序数"]
def approvalRankOrder : MilitaryApprovalRank → Option Nat
  | .managementUnit => none
  | .divisionOrAbove => some 2
  | .armyOrAbove => some 3
  | .theaterCommandOrAbove => some 4

/-- 仅比较军事机关层级，第 24 条另核特定主体的事前同意。 -/
@[legal_auxiliary "第 18、23 条的军事机关最低审批级别"]
def approvalRankMeets (required actual : MilitaryApprovalRank) : Bool :=
  match approvalRankOrder required, approvalRankOrder actual with
  | some minimum, some level => decide (minimum ≤ level)
  | _, _ => false

/-- 第 18、23、24 条区分的五类保护区域。 -/
@[legal_model, legal_non_action] inductive ProtectedAreaKind where
  /-- 陆地军事禁区（第 18 条第 1 款）。 -/
  | landRestrictedZone
  /-- 水域军事禁区（第 18 条第 2 款）。 -/
  | waterRestrictedZone
  /-- 陆地军事管理区（第 23 条第 1 款）。 -/
  | landAdminZone
  /-- 水域军事管理区（第 23 条第 2 款）。 -/
  | waterAdminZone
  /-- 划为军事管理区的军民合用港口地方管理的水域（第 24 条第 1 款）。 -/
  | dualUsePortLocalWater
  deriving DecidableEq, Repr

/-- 第 18、23、24 条规范的四类涉建涉水活动。 -/
@[legal_model, legal_non_action] inductive ZoneActivityKind where
  /-- 建造、设置非军事设施（第 18、23、24 条）。 -/
  | buildNonMilitaryFacility
  /-- 开发利用地下空间（第 18 条第 1 款、第 23 条第 1 款）。 -/
  | developUndergroundSpace
  /-- 水产养殖（第 18 条第 2 款、第 23 条第 2 款）。 -/
  | aquaculture
  /-- 捕捞（第 18 条第 2 款、第 23 条第 2 款）。 -/
  | fishing
  deriving DecidableEq, Repr

/-- 按第 18、23、24 条判断在特定保护区域内实施某项活动是否获得法定许可：
- `approvalStatus` 表示第 18、23 条是否已取得批准的查明状态（`.negated` 为未经批准，`.undetermined` 为待查明，`.established` 为已批准）；
- `approvalRank` 在 `approvalStatus = .established` 时给出审批机关层级（`none` 表示层级未查明）；
- `affectsNavalOps` 表示在水域管理区捕捞是否影响军用舰船战备、训练、执勤等行动；
- `priorUnitConsent` 仅核第 24 条地方管理水域新建前是否已征得军事设施管理单位同意，事后才同意为否，缺证待核，任何级别批文均不能代替；
- 对物理上不适用该区域的活动组合（如在陆地禁区水产养殖、在水域开发地下空间）返回 `.undetermined` 表示超出本条该款规范射程。 -/
@[legal_model] def zoneActivityPermitted (area : ProtectedAreaKind) (act : ZoneActivityKind)
    (approvalStatus : FactStatus) (approvalRank : Option MilitaryApprovalRank)
    (affectsNavalOps priorUnitConsent : FactStatus) : FactStatus :=
  let checkApproval (req : MilitaryApprovalRank) : FactStatus :=
    match approvalStatus with
    | .negated => .negated
    | .undetermined => .undetermined
    | .established =>
      match approvalRank with
      | none => .undetermined
      | some actual => FactStatus.ofBool (approvalRankMeets req actual)
  match area, act with
  | .landRestrictedZone, .buildNonMilitaryFacility => checkApproval .theaterCommandOrAbove
  | .landRestrictedZone, .developUndergroundSpace => checkApproval .theaterCommandOrAbove
  | .waterRestrictedZone, .buildNonMilitaryFacility => .negated
  | .waterRestrictedZone, .aquaculture => .negated
  | .waterRestrictedZone, .fishing => .negated
  | .landAdminZone, .buildNonMilitaryFacility => checkApproval .armyOrAbove
  | .landAdminZone, .developUndergroundSpace => checkApproval .armyOrAbove
  | .waterAdminZone, .aquaculture => .negated
  | .waterAdminZone, .buildNonMilitaryFacility => checkApproval .armyOrAbove
  | .waterAdminZone, .fishing => FactStatus.not affectsNavalOps
  | .dualUsePortLocalWater, .buildNonMilitaryFacility => priorUnitConsent
  | _, _ => .undetermined

@[legal_source] def sourceArt18p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 18, "1"⟩
  quotation := "在陆地军事禁区内，禁止建造、设置非军事设施，禁止开发利用地下空间。但是，经战区级以上军事机关批准的除外。"

@[legal_source] def sourceArt18p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 18, "2"⟩
  quotation := "在水域军事禁区内，禁止建造、设置非军事设施，禁止从事水产养殖、捕捞以及其他妨碍军用舰船行动、危害军事设施安全和使用效能的活动。"

@[legal_source] def sourceArt23p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 23, "1"⟩
  quotation := "在陆地军事管理区内，禁止建造、设置非军事设施，禁止开发利用地下空间。但是，经军级以上军事机关批准的除外。"

@[legal_source] def sourceArt23p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 23, "2"⟩
  quotation := "在水域军事管理区内，禁止从事水产养殖；未经军级以上军事机关批准，不得建造、设置非军事设施；从事捕捞或者其他活动，不得影响军用舰船的战备、训练、执勤等行动。"

@[legal_source] def sourceArt24p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 24, "1"⟩
  quotation := "划为军事管理区的军民合用港口的水域，实行军地分区管理；在地方管理的水域内需要新建非军事设施的，必须事先征得军事设施管理单位的同意。"

@[legal_source] def sourceArt28p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 28, "3"⟩
  quotation := "禁止私自开启封闭的作战工程，禁止破坏作战工程的伪装，禁止阻断进出作战工程的通道。未经作战工程管理单位师级以上的上级主管军事机关批准，不得对作战工程进行摄影、摄像、录音、勘察、测量、定位、描绘和记述，不得在作战工程内存放非军用物资器材或者从事种植、养殖等生产活动。"

@[legal_model] def militaryApprovalRankScope : LegalModel (List MilitaryApprovalRank) :=
  ⟨{ source := sourceArt18p1
     methods := [.literal, .systematic]
     conclusion := "第 18、23、24、28 条涉及以下主体：军事设施管理单位、师级以上上级主管军事机关、军级以上军事机关、战区级以上军事机关。"
     scopeNote := "第 24 条独立核对管理单位事前同意，第 28 条还须核对上级主管关系。"
     supporting :=
       [⟨sourceArt23p1, .relatedProvision, "第 23 条第 1 款规定军级以上军事机关批准。"⟩,
        ⟨sourceArt24p1, .relatedProvision, "第 24 条第 1 款规定事先征得军事设施管理单位同意。"⟩,
        ⟨sourceArt28p3, .relatedProvision, "第 28 条第 3 款规定师级以上的上级主管军事机关批准。"⟩] },
   [.managementUnit, .divisionOrAbove, .armyOrAbove, .theaterCommandOrAbove]⟩

@[legal_model] def militaryApprovalRankMapping : LegalModel.EnumerationMapping militaryApprovalRankScope :=
  { entries := [("军事设施管理单位", [.managementUnit]),
      ("师级以上的上级主管军事机关", [.divisionOrAbove]),
      ("军级以上军事机关", [.armyOrAbove]),
      ("战区级以上军事机关", [.theaterCommandOrAbove])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def protectedAreaScope : LegalModel (List ProtectedAreaKind) :=
  ⟨{ source := sourceArt18p1
     methods := [.literal, .systematic]
     conclusion := "第 18、23、24 条区分陆地军事禁区、水域军事禁区、陆地军事管理区、水域军事管理区以及划为军事管理区的军民合用港口地方管理的水域五类保护区域。"
     scopeNote := "军民合用港口水域实行军地分区管理，本枚举特指其地方管理水域的新建非军事设施规则。"
     supporting :=
       [⟨sourceArt18p2, .relatedProvision, "第 18 条第 2 款规定水域军事禁区。"⟩,
        ⟨sourceArt23p1, .relatedProvision, "第 23 条第 1 款规定陆地军事管理区。"⟩,
        ⟨sourceArt23p2, .relatedProvision, "第 23 条第 2 款规定水域军事管理区。"⟩,
        ⟨sourceArt24p1, .relatedProvision, "第 24 条第 1 款规定划为军事管理区的军民合用港口地方管理的水域。"⟩] },
   [.landRestrictedZone, .waterRestrictedZone, .landAdminZone, .waterAdminZone, .dualUsePortLocalWater]⟩

@[legal_model] def protectedAreaMapping : LegalModel.EnumerationMapping protectedAreaScope :=
  { entries := [("陆地军事禁区", [.landRestrictedZone]),
      ("水域军事禁区", [.waterRestrictedZone]),
      ("陆地军事管理区", [.landAdminZone]),
      ("水域军事管理区", [.waterAdminZone]),
      ("地方管理的水域", [.dualUsePortLocalWater])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def zoneActivityScope : LegalModel (List ZoneActivityKind) :=
  ⟨{ source := sourceArt18p1
     methods := [.literal, .systematic]
     conclusion := "第 18、23、24 条明列建造/设置非军事设施、开发利用地下空间、水产养殖与捕捞四类典型涉建涉水活动。"
     scopeNote := "第 18 条第 2 款与第 23 条第 2 款中的‘其他活动’属开放兜底，不纳入本有限明列。"
     supporting :=
       [⟨sourceArt18p2, .relatedProvision, "第 18 条第 2 款列明水产养殖与捕捞。"⟩,
        ⟨sourceArt23p1, .relatedProvision, "第 23 条第 1 款列明建造、设置非军事设施与开发利用地下空间。"⟩,
        ⟨sourceArt23p2, .relatedProvision, "第 23 条第 2 款列明水产养殖、建造/设置非军事设施与捕捞。"⟩] },
   [.buildNonMilitaryFacility, .developUndergroundSpace, .aquaculture, .fishing]⟩

@[legal_model] def zoneActivityMapping : LegalModel.EnumerationMapping zoneActivityScope :=
  { entries := [("建造、设置非军事设施", [.buildNonMilitaryFacility]),
      ("开发利用地下空间", [.developUndergroundSpace]),
      ("水产养殖", [.aquaculture]),
      ("捕捞", [.fishing])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art18Art23Art24Binding :
    LegalModel (ProtectedAreaKind → ZoneActivityKind → FactStatus → Option MilitaryApprovalRank → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt18p1
     methods := [.literal, .systematic]
     conclusion := "第 18、23、24 条确立不同的禁止与审批要求：水域禁区无审批例外；陆地禁区须战区级以上批准；陆地/水域管理区涉建须军级以上批准，水域管理区禁止养殖但允许不影响舰船行动的捕捞；军民合用港口地方管理水域新建非军事设施须事先征得军事设施管理单位同意。"
     scopeNote := "是否‘影响军用舰船的战备、训练、执勤等行动’及是否属于‘非军事设施’由外部事实核定。"
     supporting :=
       [⟨sourceArt18p2, .relatedProvision, "第 18 条第 2 款对水域军事禁区不设审批例外。"⟩,
        ⟨sourceArt23p1, .relatedProvision, "第 23 条第 1 款设定陆地军事管理区军级以上审批例外。"⟩,
        ⟨sourceArt23p2, .relatedProvision, "第 23 条第 2 款设定水域军事管理区养殖绝对禁止、建设军级以上审批与捕捞不影响行动条件。"⟩,
        ⟨sourceArt24p1, .relatedProvision, "第 24 条第 1 款对军民合用港口地方管理水域新建非军事设施要求事先征得军事设施管理单位同意。"⟩]
     externalFacts := ["管理单位是否事先同意、审批文件真实性及机关层级、捕捞活动是否影响军用舰船行动。"] },
   zoneActivityPermitted⟩

/-- 第 18 条第 2 款无审批例外定理：在水域军事禁区内，即便取得战区级以上军事机关批准且不影响舰船行动，
建造非军事设施、水产养殖与捕捞在本款文义下均恒为禁止（`.negated`）。 -/
theorem art18p2_water_restricted_no_approval_exception (s : FactStatus) (r : Option MilitaryApprovalRank) (n : FactStatus) (consent : FactStatus) :
    zoneActivityPermitted .waterRestrictedZone .buildNonMilitaryFacility s r n consent = .negated ∧
    zoneActivityPermitted .waterRestrictedZone .aquaculture s r n consent = .negated ∧
    zoneActivityPermitted .waterRestrictedZone .fishing s r n consent = .negated := by
  exact ⟨rfl, rfl, rfl⟩

/-- 第 18 条第 1 款 vs 第 23 条第 1 款陆地审批层级阶梯定理：军级以上批准在陆地管理区有效，但在陆地禁区不足（须战区级以上）；
师级以上批准在陆地管理区亦不足。 -/
theorem art18_vs_art23_land_approval_hierarchy (n : FactStatus) (consent : FactStatus) :
    zoneActivityPermitted .landRestrictedZone .buildNonMilitaryFacility .established (some .armyOrAbove) n consent = .negated ∧
    zoneActivityPermitted .landRestrictedZone .buildNonMilitaryFacility .established (some .theaterCommandOrAbove) n consent = .established ∧
    zoneActivityPermitted .landAdminZone .buildNonMilitaryFacility .established (some .armyOrAbove) n consent = .established ∧
    zoneActivityPermitted .landAdminZone .buildNonMilitaryFacility .established (some .divisionOrAbove) n consent = .negated := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 第 23 条第 2 款水域军事管理区捕捞条件充要定理：允许捕捞当且仅当已查明不影响军用舰船行动（`.negated`）。 -/
theorem art23p2_water_admin_fishing_iff (s : FactStatus) (r : Option MilitaryApprovalRank) (affects : FactStatus) (consent : FactStatus) :
    zoneActivityPermitted .waterAdminZone .fishing s r affects consent = .established ↔ affects = .negated := by
  cases affects <;> simp [zoneActivityPermitted, FactStatus.not]

/-- 第 23 条第 2 款水域军事管理区水产养殖绝对禁止定理。 -/
theorem art23p2_aquaculture_strictly_prohibited (s : FactStatus) (r : Option MilitaryApprovalRank) (affects : FactStatus) (consent : FactStatus) :
    zoneActivityPermitted .waterAdminZone .aquaculture s r affects consent = .negated := by
  rfl

/-- 第 24 条第 1 款 vs 第 23 条第 2 款主体对比定理（沿用原定理名）：在划为军事管理区的军民合用港口地方管理水域内，
军事设施管理单位事前同意满足本款要求；而在一般水域军事管理区内，仅管理单位同意不足（须军级以上批准）。 -/
theorem art24p1_dual_use_port_lower_threshold (n : FactStatus) :
    zoneActivityPermitted .dualUsePortLocalWater .buildNonMilitaryFacility .established (some .managementUnit) n .established = .established ∧
    zoneActivityPermitted .waterAdminZone .buildNonMilitaryFacility .established (some .managementUnit) n .established = .negated := by
  cases n <;> decide

/-! ## 四、规划与建设项目征求军事机关意见的 30 日 / 90 日答复期限与审批门控（第 36 条） -/

/-- 第 36 条第 3 款通常答复期限（单位：日）：常规情形 30 日，需要请示上级军事机关或需要勘察、测量、测试时可适当延长，通常不超过 90 日。 -/
@[legal_model] def art36ReplyDeadlineDays (needsSuperiorOrTesting : Bool) : Nat :=
  if needsSuperiorOrTesting then 90 else 30

/-- 第 36 条第 3 款：仅在具备延长事由且超过 90 日时，才需外部认定例外理由
能否支持延长至实际答复日。未核定时保持未决。 -/
@[legal_model] def art36ReplyTimely (needsSuperiorOrTesting : Bool) (elapsedDays : Nat)
    (exceptionJustified : FactStatus) : FactStatus :=
  if elapsedDays ≤ art36ReplyDeadlineDays needsSuperiorOrTesting then .established
  else if needsSuperiorOrTesting then exceptionJustified else .negated

/-- 第 36 条第 2 款：分别审查原方案和审批中变更是否可能影响保护。
各阶段仅在自身触发条件已否定时免于征求。已知应征而未征优先判否，
初次漏征须补充征求；其余必要事实未查明时保持未决。 -/
@[legal_model] def art36ApprovalGateStatus
    (mayAffectMilitary consulted changeMayAffect reconsulted : FactStatus) : FactStatus :=
  let checkConsultation (impact done : FactStatus) : FactStatus :=
    match impact with
    | .negated => .established
    | .undetermined => .undetermined
    | .established => done
  FactStatus.and (checkConsultation mayAffectMilitary consulted)
    (checkConsultation changeMayAffect reconsulted)

@[legal_source] def sourceArt36p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 36, "2"⟩
  quotation := "国务院有关部门或者县级以上地方人民政府有关部门审批前款规定的建设项目，应当审查征求军事机关意见的情况；对未按规定征求军事机关意见的，应当要求补充征求意见；建设项目内容在审批过程中发生的改变可能影响军事设施保护的，应当再次征求有关军事机关的意见。"

@[legal_source] def sourceArt36p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 36, "3"⟩
  quotation := "有关军事机关应当自收到征求意见函之日起三十日内提出书面答复意见；需要请示上级军事机关或者需要勘察、测量、测试的，答复时间可以适当延长，但通常不得超过九十日。"

@[legal_model] def art36Binding :
    LegalModel ((Bool → Nat) × (Bool → Nat → FactStatus → FactStatus) ×
      (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus)) :=
  ⟨{ source := sourceArt36p3
     methods := [.literal, .systematic]
     conclusion := "第 36 条第 2 款设定原方案与审批中变更各自可能影响保护时的独立征求义务；第 3 款设定 30 日常规答复期与需要请示上级或勘察/测量/测试时通常不超过 90 日的延长期限。"
     scopeNote := "‘通常不得超过九十日’中的‘通常’留有极特殊情形的弹性裁量，模型仅核验名义期限与外部认定的例外，不判断具体延长是否适当，不推定超期一律合法；不判断‘可能影响军事设施保护’的工程技术评估。"
     supporting := [⟨sourceArt36p2, .relatedProvision, "第 36 条第 2 款规定未征求意见须补充征求及变更可能影响保护时须再次征求。"⟩]
     assumptions := ["期限以收到征求意见函之日起算的整自然日数计量，含端点。"]
     externalFacts := ["原方案与审批中变更各自是否可能影响保护、两次征求情况、是否已收到征求意见函及实际经过日数、是否需要请示上级或勘察测量测试、超过 90 日的例外理由是否足以支持实际答复日。"] },
   (art36ReplyDeadlineDays, art36ReplyTimely, art36ApprovalGateStatus)⟩

/-- 第 36 条第 3 款：无延长事由须在 30 日内，有延长事由时超过 90 日须有例外支持。 -/
theorem art36p3_reply_timely_iff (ext : Bool) (d : Nat) (exc : FactStatus) :
    art36ReplyTimely ext d exc = .established ↔
      d ≤ 30 ∨ (ext = true ∧ (d ≤ 90 ∨ exc = .established)) := by
  cases ext with
  | false =>
    by_cases h : d ≤ 30 <;> simp [art36ReplyTimely, art36ReplyDeadlineDays, h]
  | true =>
    by_cases h : d ≤ 90
    · simp [art36ReplyTimely, art36ReplyDeadlineDays, h]
    · have late : ¬ d ≤ 30 := by omega
      simp [art36ReplyTimely, art36ReplyDeadlineDays, h, late]

/-- 第 36 条第 3 款：满足 30 日常规期限的答复必然满足延长情形的期限。 -/
theorem art36p3_deadline_monotone (d : Nat) (exc : FactStatus) :
    art36ReplyTimely false d exc = .established → art36ReplyTimely true d exc = .established := by
  rw [art36p3_reply_timely_iff, art36p3_reply_timely_iff]
  intro h
  exact Or.inl (by simpa using h)

/-- 第 36 条第 2 款：审批中变更可能影响保护且未再次征求时，初始事实不改变否定结论。 -/
theorem art36p2_change_without_reconsult_negated (initial consulted : FactStatus) :
    art36ApprovalGateStatus initial consulted .established .negated = .negated := by
  cases initial <;> cases consulted <;> decide

/-- 第 36 条第 2 款审批门控充要定理。 -/
theorem art36p2_approval_gate_iff (mayAffect consulted changed reconsulted : FactStatus) :
    art36ApprovalGateStatus mayAffect consulted changed reconsulted = .established ↔
      (mayAffect = .negated ∨ (mayAffect = .established ∧ consulted = .established)) ∧
      (changed = .negated ∨ (changed = .established ∧ reconsulted = .established)) := by
  cases mayAffect <;> cases consulted <;> cases changed <;> cases reconsulted <;> decide

/-- 第 36 条临界值具体锚：30/31 日、90/91 日、未征求、变更未再征求与未知变更留待定。 -/
theorem art36_cliffs_concrete :
    art36ReplyTimely false 30 .undetermined = .established ∧
    art36ReplyTimely false 31 .established = .negated ∧
    art36ReplyTimely true 90 .undetermined = .established ∧
    art36ReplyTimely true 91 .negated = .negated ∧
    art36ReplyTimely true 91 .undetermined = .undetermined ∧
    art36ReplyTimely true 91 .established = .established ∧
    art36ApprovalGateStatus .established .negated .negated .negated = .negated ∧
    art36ApprovalGateStatus .established .established .established .negated = .negated ∧
    art36ApprovalGateStatus .established .established .undetermined .negated = .undetermined := by
  decide

/-- 第 36 条第 2 款：原方案无需征求时，可能影响保护的变更仍取决于再次征求的三值事实。 -/
theorem art36p2_change_after_initial_exemption (consulted reconsulted : FactStatus) :
    art36ApprovalGateStatus .negated consulted .established reconsulted = reconsulted := by
  cases reconsulted <;> rfl

example : art36ApprovalGateStatus .negated .established .established .negated = .negated := by decide
example : art36ApprovalGateStatus .negated .negated .established .undetermined = .undetermined := by decide
example : art36ApprovalGateStatus .negated .negated .undetermined .negated = .undetermined := by decide

/-- 第 36 条第 3 款：具备延长事由且超过通常上限时，结果完整保留例外认定的三值状态。 -/
theorem art36p3_beyond_usual_limit (d : Nat) (exc : FactStatus) (h : 90 < d) :
    art36ReplyTimely true d exc = exc := by
  simp [art36ReplyTimely, art36ReplyDeadlineDays, Nat.not_le_of_gt h]

/-! ## 五、军事设施拆除、迁建、改建、改作民用及军民合用分级审批（第 38、40 条） -/

/-- 第 38 条第 1 款明列的四类军事设施处置动作。 -/
@[legal_model, legal_action] inductive FacilityDispositionAction where
  /-- 拆除。 -/
  | demolish
  /-- 迁建。 -/
  | relocate
  /-- 改作民用。 -/
  | convertToCivilian
  /-- 改建。 -/
  | reconstruct
  deriving DecidableEq, Repr

/-- 第 38 条第 1 款区分的两档审批机关。 -/
@[legal_model, legal_non_action] inductive Art38ApprovalTier where
  /-- 国务院和中央军事委员会批准或者国务院和中央军事委员会授权的机关批准。 -/
  | stateCouncilAndCMCOrAuthorized
  /-- 有关军事机关批准。 -/
  | relevantMilitaryOrgan
  deriving DecidableEq, Repr

/-- 第 38 条第 1 款：拆除、迁建、改作民用须经省级政府/国务院有关部门与战区级军事机关商定后报国务院和中央军委
（或其授权机关）批准；改建仅须由有关军事机关批准。 -/
@[legal_model] def art38RequiredApproval : FacilityDispositionAction → Art38ApprovalTier
  | .demolish => .stateCouncilAndCMCOrAuthorized
  | .relocate => .stateCouncilAndCMCOrAuthorized
  | .convertToCivilian => .stateCouncilAndCMCOrAuthorized
  | .reconstruct => .relevantMilitaryOrgan

/-- 第 40 条明列的三类实行军民合用的军事设施。 -/
@[legal_model, legal_non_action] inductive DualUseFacilityKind where
  /-- 军用机场。 -/
  | militaryAirport
  /-- 军用港口。 -/
  | militaryPort
  /-- 军用码头。 -/
  | militaryDock
  deriving DecidableEq, Repr

/-- 第 40 条区分的两档军民合用审批主体。 -/
@[legal_model, legal_non_action] inductive Art40ApprovalTier where
  /-- 国务院和中央军事委员会批准。 -/
  | stateCouncilAndCMC
  /-- 省、自治区、直辖市人民政府或者国务院有关部门会同战区级军事机关批准。 -/
  | provincialOrDeptWithTheaterCommand
  deriving DecidableEq, Repr

/-- 第 40 条：军用机场、港口实行军民合用须经国务院和中央军委批准；军用码头实行军民合用须经省级政府或国务院有关部门会同战区级军事机关批准。 -/
@[legal_model] def art40RequiredApproval : DualUseFacilityKind → Art40ApprovalTier
  | .militaryAirport => .stateCouncilAndCMC
  | .militaryPort => .stateCouncilAndCMC
  | .militaryDock => .provincialOrDeptWithTheaterCommand

@[legal_source] def sourceArt38p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 38, "1"⟩
  quotation := "县级以上地方人民政府安排建设项目或者开辟旅游景点，应当避开军事设施。确实不能避开，需要将军事设施拆除、迁建或者改作民用的，由省、自治区、直辖市人民政府或者国务院有关部门和战区级军事机关商定，并报国务院和中央军事委员会批准或者国务院和中央军事委员会授权的机关批准；需要将军事设施改建的，由有关军事机关批准。"

@[legal_source] def sourceArt40 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 40, "1"⟩
  quotation := "军用机场、港口实行军民合用的，需经国务院和中央军事委员会批准。军用码头实行军民合用的，需经省、自治区、直辖市人民政府或者国务院有关部门会同战区级军事机关批准。"

/-- 第 38 条第 1 款军事设施处置动作向共享抽象动作词汇的适配映射。 -/
@[legal_model] def facilityDispositionActionAdapter :
    LegalModel (FacilityDispositionAction → List Action) :=
  ⟨{ source := sourceArt38p1
     methods := [.literal]
     conclusion := "将第 38 条第 1 款拆除、迁建、改作民用、改建四类处置动作适配至共享抽象动作概念（废止移除或变更形态/用途）。"
     scopeNote := "仅作跨专题抽象动作概念适配，不赋予任何机关脱离本条审批要件的处置权限。" },
   fun
    | .demolish => [.abrogate]
    | .relocate => [.change]
    | .convertToCivilian => [.change]
    | .reconstruct => [.change]⟩

@[legal_model] def facilityDispositionScope : LegalModel (List FacilityDispositionAction) :=
  ⟨{ source := sourceArt38p1
     methods := [.literal]
     conclusion := "第 38 条第 1 款明列拆除、迁建、改作民用与改建四类军事设施处置动作。"
     scopeNote := "仅覆盖地方建设项目或旅游景点确实不能避开军事设施时的四类处置方式。" },
   [.demolish, .relocate, .convertToCivilian, .reconstruct]⟩

@[legal_model] def facilityDispositionMapping : LegalModel.EnumerationMapping facilityDispositionScope :=
  { entries := [("拆除", [.demolish]),
      ("迁建", [.relocate]),
      ("改作民用", [.convertToCivilian]),
      ("改建", [.reconstruct])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art38ApprovalTierScope : LegalModel (List Art38ApprovalTier) :=
  ⟨{ source := sourceArt38p1
     methods := [.literal]
     conclusion := "第 38 条第 1 款将审批层级区分为国务院和中央军委（或其授权机关）批准与有关军事机关批准两档。"
     scopeNote := "拆除、迁建、改作民用的前置省级政府/国务院有关部门与战区级军事机关商定程序须一并满足。" },
   [.stateCouncilAndCMCOrAuthorized, .relevantMilitaryOrgan]⟩

@[legal_model] def art38ApprovalTierMapping : LegalModel.EnumerationMapping art38ApprovalTierScope :=
  { entries := [("国务院和中央军事委员会批准或者国务院和中央军事委员会授权的机关批准", [.stateCouncilAndCMCOrAuthorized]),
      ("有关军事机关批准", [.relevantMilitaryOrgan])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art38Binding : LegalModel (FacilityDispositionAction → Art38ApprovalTier) :=
  ⟨art38ApprovalTierScope.reading, art38RequiredApproval⟩

@[legal_model] def dualUseFacilityScope : LegalModel (List DualUseFacilityKind) :=
  ⟨{ source := sourceArt40
     methods := [.literal]
     conclusion := "第 40 条明列军用机场、军用港口与军用码头三类实行军民合用的军事设施。"
     scopeNote := "不涵盖第 40 条未列明之其他军事设施。" },
   [.militaryAirport, .militaryPort, .militaryDock]⟩

@[legal_model] def dualUseFacilityMapping : LegalModel.EnumerationMapping dualUseFacilityScope :=
  { entries := [("军用机场", [.militaryAirport]),
      ("港口", [.militaryPort]),
      ("军用码头", [.militaryDock])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art40ApprovalTierScope : LegalModel (List Art40ApprovalTier) :=
  ⟨{ source := sourceArt40
     methods := [.literal]
     conclusion := "第 40 条将实行军民合用的审批权区分为国务院和中央军委批准，以及省级政府或国务院有关部门会同战区级军事机关批准两档。"
     scopeNote := "军用港口与军用码头适用不同审批层级。" },
   [.stateCouncilAndCMC, .provincialOrDeptWithTheaterCommand]⟩

@[legal_model] def art40ApprovalTierMapping : LegalModel.EnumerationMapping art40ApprovalTierScope :=
  { entries := [("国务院和中央军事委员会批准", [.stateCouncilAndCMC]),
      ("省、自治区、直辖市人民政府或者国务院有关部门会同战区级军事机关批准", [.provincialOrDeptWithTheaterCommand])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art40Binding : LegalModel (DualUseFacilityKind → Art40ApprovalTier) :=
  ⟨art40ApprovalTierScope.reading, art40RequiredApproval⟩

/-- 第 38 条第 1 款审批分流定理：仅“改建”适用有关军事机关批准，拆除、迁建、改作民用均须报国务院和中央军委（或其授权机关）批准。 -/
theorem art38_reconstruct_lower_than_demolish_relocate_convert (a : FacilityDispositionAction) :
    art38RequiredApproval a = .relevantMilitaryOrgan ↔ a = .reconstruct := by
  cases a <;> decide

/-- 第 40 条军民合用审批分流定理：军用机场与军用港口均须国务院和中央军委批准，军用码头则由省级政府或国务院有关部门会同战区级军事机关批准。 -/
theorem art40_airport_port_vs_dock_split (f : DualUseFacilityKind) :
    art40RequiredApproval f = .stateCouncilAndCMC ↔
      (f = .militaryAirport ∨ f = .militaryPort) := by
  cases f <;> decide

/-! ## 六、作战工程保护与第七章罚则对照及法条盲区（第 28、55、56 条） -/

/-- 第 28 条第 1 款在作战工程安全保护范围内明列的六类受限活动。 -/
@[legal_model, legal_non_action] inductive CombatZoneActivity where
  /-- 开山采石（绝对禁止）。 -/
  | quarrying
  /-- 采矿（绝对禁止）。 -/
  | mining
  /-- 爆破（绝对禁止）。 -/
  | blasting
  /-- 修筑建筑物、构筑物、道路（不得危害安全和使用效能）。 -/
  | buildingStructureRoad
  /-- 农田水利基本建设（不得危害安全和使用效能）。 -/
  | farmlandWaterConservancy
  /-- 采伐林木（第 28 条第 1 款明列不得危害安全和使用效能，但第 55 条罚则未列明）。 -/
  | treeFelling
  deriving DecidableEq, Repr

/-- 第 55 条明列的两档行政罚则结果及文义未覆盖状态。 -/
@[legal_model, legal_non_action] inductive Art55SanctionTier where
  /-- 责令停止违法行为，没收采出的产品和违法所得（第 55 条前段）。 -/
  | stopAndConfiscate
  /-- 给予警告，责令限期改正（第 55 条后段）。 -/
  | warnAndOrderRectify
  /-- 第 55 条文义未明列对应罚则。 -/
  | unlistedInArt55
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第 55 条文义未明列对应罚则的技术状态，用于显性刻画第 28 条第 1 款与第 55 条对照缺口，不代表行为合法或排除他法追责"]
  Art55SanctionTier.unlistedInArt55

/-- 第 28 条第 1 款：作战工程安全保护范围内开山采石、采矿、爆破绝对禁止；
修筑建筑物/构筑物/道路、农田水利基本建设、采伐林木在危害作战工程安全和使用效能时禁止。 -/
@[legal_model] def art28p1Prohibits (act : CombatZoneActivity) (harmsCombatWorks : Bool) : Bool :=
  match act with
  | .quarrying | .mining | .blasting => true
  | .buildingStructureRoad | .farmlandWaterConservancy | .treeFelling => harmsCombatWorks

/-- 第 55 条（严格按文义）：开山采石、采矿、爆破一律责令停止并没收产品和违法所得；
修筑建筑物/构筑物/道路或农田水利基本建设影响安全和使用效能时给予警告、责令限期改正；
第 55 条全文未列明“采伐林木”，仅就本条返回 `.unlistedInArt55`。 -/
@[legal_model] def art55SanctionLiteral (act : CombatZoneActivity) (harmsCombatWorks : Bool) : Art55SanctionTier :=
  match act with
  | .quarrying | .mining | .blasting => .stopAndConfiscate
  | .buildingStructureRoad | .farmlandWaterConservancy =>
    if harmsCombatWorks then .warnAndOrderRectify else .unlistedInArt55
  | .treeFelling => .unlistedInArt55

/-- 第 28 条第 3 款明列的五类针对作战工程的直接受限行为。 -/
@[legal_model, legal_non_action] inductive CombatWorksDirectAct where
  /-- 私自开启封闭的作战工程（绝对禁止）。 -/
  | openSealedWorks
  /-- 破坏作战工程的伪装（绝对禁止）。 -/
  | destroyCamouflage
  /-- 阻断进出作战工程的通道（绝对禁止）。 -/
  | blockAccessPassage
  /-- 对作战工程进行摄影、摄像、录音、勘察、测量、定位、描绘和记述（须师级以上批准；第 56 条未列明）。 -/
  | surveyOrRecord
  /-- 在作战工程内存放非军用物资器材或者从事种植、养殖等生产活动（须师级以上批准）。 -/
  | storeOrFarmInside
  deriving DecidableEq, Repr

/-- 第 28 条第 3 款：前三类绝对禁止（不受师级以上批准豁免），后两类未经师级以上上级主管军事机关批准禁止。 -/
@[legal_model] def art28p3Prohibits (act : CombatWorksDirectAct) (divisionApproved : Bool) : Bool :=
  match act with
  | .openSealedWorks | .destroyCamouflage | .blockAccessPassage => true
  | .surveyOrRecord | .storeOrFarmInside => !divisionApproved

/-- 第 56 条（严格按文义）：对第 28 条第 3 款私自开启、破坏伪装、阻断通道以及擅自存放物资/种植养殖责令停止、限期恢复原状；
未列明“未经批准对作战工程进行摄影、摄像、录音、勘察、测量、定位、描绘和记述”。 -/
@[legal_model] def art56PenalizesLiteral (act : CombatWorksDirectAct) (divisionApproved : Bool) : Bool :=
  match act with
  | .openSealedWorks | .destroyCamouflage | .blockAccessPassage => true
  | .storeOrFarmInside => !divisionApproved
  | .surveyOrRecord => false

@[legal_source] def sourceArt28p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 28, "1"⟩
  quotation := "划定作战工程安全保护范围，不改变原土地及土地附着物的所有权。在作战工程安全保护范围内，当地居民可以照常生产生活，但是不得进行开山采石、采矿、爆破；从事修筑建筑物、构筑物、道路和进行农田水利基本建设、采伐林木等活动，不得危害作战工程安全和使用效能。"

@[legal_source] def sourceArt55 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 55, "1"⟩
  quotation := "违反本法第二十八条第一款规定，在作战工程安全保护范围内开山采石、采矿、爆破的，由自然资源、生态环境等主管部门以及公安机关责令停止违法行为，没收采出的产品和违法所得；修筑建筑物、构筑物、道路或者进行农田水利基本建设影响作战工程安全和使用效能的，由自然资源、生态环境、交通运输、农业农村、住房和城乡建设等主管部门给予警告，责令限期改正。"

@[legal_source] def sourceArt56 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_016", "2021-08-01", 56, "1"⟩
  quotation := "违反本法第二十八条第三款规定，私自开启封闭的作战工程，破坏作战工程伪装，阻断作战工程通道，将作战工程用于存放非军用物资器材或者种植、养殖等生产活动的，由公安机关以及自然资源等主管部门责令停止违法行为，限期恢复原状。"

@[legal_model] def combatZoneActivityScope : LegalModel (List CombatZoneActivity) :=
  ⟨{ source := sourceArt28p1
     methods := [.literal]
     conclusion := "第 28 条第 1 款明列作战工程安全保护范围内的三类绝对禁止活动与三类不得危害安全和使用效能的受限活动。"
     scopeNote := "不包括‘等活动’中的其他未明列活动。" },
   [.quarrying, .mining, .blasting, .buildingStructureRoad, .farmlandWaterConservancy, .treeFelling]⟩

@[legal_model] def combatZoneActivityMapping : LegalModel.EnumerationMapping combatZoneActivityScope :=
  { entries := [("开山采石", [.quarrying]),
      ("采矿", [.mining]),
      ("爆破", [.blasting]),
      ("修筑建筑物、构筑物、道路", [.buildingStructureRoad]),
      ("农田水利基本建设", [.farmlandWaterConservancy]),
      ("采伐林木", [.treeFelling])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art55SanctionScope : LegalModel (List Art55SanctionTier) :=
  ⟨{ source := sourceArt55
     methods := [.literal]
     conclusion := "第 55 条对违反第 28 条第 1 款的行为规定两档行政处理措施，但未列明‘采伐林木’。"
     scopeNote := "仅反映第 55 条本条文义，不排除《森林法》或本法第 60 条第（五）项、第 66 条第 2 款的外部衔接。" },
   [.stopAndConfiscate, .warnAndOrderRectify]⟩

@[legal_model] def art55SanctionMapping : LegalModel.EnumerationMapping art55SanctionScope :=
  { entries := [("责令停止违法行为，没收采出的产品和违法所得", [.stopAndConfiscate]),
      ("给予警告，责令限期改正", [.warnAndOrderRectify])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art28p1Art55Binding :
    LegalModel ((CombatZoneActivity → Bool → Bool) × (CombatZoneActivity → Bool → Art55SanctionTier)) :=
  ⟨{ source := sourceArt28p1
     methods := [.literal, .systematic]
     conclusion := "第 28 条第 1 款禁止危害作战工程安全和使用效能的采伐林木活动，但第 55 条仅就前五类活动设定罚则，遗漏‘采伐林木’。"
     scopeNote := "严格按第 28 条第 1 款与第 55 条文义对照建模；是否可由《森林法》或第 60 条第（五）项/第 66 条第 2 款兜底留待法学复核。"
     supporting := [⟨sourceArt55, .relatedProvision, "第 55 条对应第 28 条第 1 款的行政处罚条款，未列明采伐林木。"⟩] },
   (art28p1Prohibits, art55SanctionLiteral)⟩

@[legal_model] def combatWorksDirectActScope : LegalModel (List CombatWorksDirectAct) :=
  ⟨{ source := sourceArt28p3
     methods := [.literal]
     conclusion := "第 28 条第 3 款明列五类针对作战工程的禁止或需师级以上批准的行为。"
     scopeNote := "将‘存放非军用物资器材或者从事种植、养殖等生产活动’合并为同一需批准且第 56 条明确对应的类别。" },
   [.openSealedWorks, .destroyCamouflage, .blockAccessPassage, .surveyOrRecord, .storeOrFarmInside]⟩

@[legal_model] def combatWorksDirectActMapping : LegalModel.EnumerationMapping combatWorksDirectActScope :=
  { entries := [("私自开启封闭的作战工程", [.openSealedWorks]),
      ("破坏作战工程的伪装", [.destroyCamouflage]),
      ("阻断进出作战工程的通道", [.blockAccessPassage]),
      ("摄影、摄像、录音、勘察、测量、定位、描绘和记述", [.surveyOrRecord]),
      ("存放非军用物资器材", [.storeOrFarmInside])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art28p3Art56Binding :
    LegalModel ((CombatWorksDirectAct → Bool → Bool) × (CombatWorksDirectAct → Bool → Bool)) :=
  ⟨{ source := sourceArt28p3
     methods := [.literal, .systematic]
     conclusion := "第 28 条第 3 款要求未经师级以上上级主管军事机关批准不得对作战工程进行摄录勘测，但第 56 条仅对开启、破坏伪装、阻断通道及存放物资/种植养殖规定责令停止与限期恢复原状，未列明非法摄录勘测。"
     scopeNote := "第 60 条第（四）项明文仅列‘军事禁区、军事管理区’，未划入两区的作战工程非法摄录是否归入第 60 条第（五）项或第 63 条第（四）项留待法学复核。"
     supporting := [⟨sourceArt56, .relatedProvision, "第 56 条对应第 28 条第 3 款的行政责令条款，未列明摄录勘测。"⟩] },
   (art28p3Prohibits, art56PenalizesLiteral)⟩

/-- 第 28 条第 1 款与第 55 条三类绝对禁止活动定理：开山采石、采矿、爆破无论是否另行证明危害结果，均被禁止并触发没收。 -/
theorem art28p1_art55_strict_acts_always_confiscated (harms : Bool) :
    art28p1Prohibits .quarrying harms = true ∧ art55SanctionLiteral .quarrying harms = .stopAndConfiscate ∧
    art28p1Prohibits .mining harms = true ∧ art55SanctionLiteral .mining harms = .stopAndConfiscate ∧
    art28p1Prohibits .blasting harms = true ∧ art55SanctionLiteral .blasting harms = .stopAndConfiscate := by
  cases harms <;> decide

/-- 第 28 条第 1 款与第 55 条“采伐林木”罚则盲区定理：危害作战工程安全的采伐林木被第 28 条第 1 款禁止，
但在第 55 条文义中未列入任何罚则档次（反隐藏冲突铁律显性证明）。 -/
theorem art28p1_art55_tree_felling_sanction_gap :
    art28p1Prohibits .treeFelling true = true ∧
    art55SanctionLiteral .treeFelling true = .unlistedInArt55 := by
  decide

/-- 第 28 条第 3 款三类绝对禁止行为无审批豁免定理。 -/
theorem art28p3_strict_acts_no_approval_exception (approved : Bool) :
    art28p3Prohibits .openSealedWorks approved = true ∧
    art28p3Prohibits .destroyCamouflage approved = true ∧
    art28p3Prohibits .blockAccessPassage approved = true := by
  cases approved <;> decide

/-- 第 28 条第 3 款与第 56 条非法摄录勘测罚则盲区定理：未经师级以上批准对未划入两区的作战工程进行摄录勘测，
为第 28 条第 3 款禁止，但第 56 条文义未予覆盖（反隐藏冲突铁律显性证明）。 -/
theorem art28p3_art56_survey_record_sanction_gap :
    art28p3Prohibits .surveyOrRecord false = true ∧
    art56PenalizesLiteral .surveyOrRecord false = false := by
  decide

/-! ## 七、分条核验及反例复验 -/

/-- 第 15 条：删掉备案项会使主体合格且不涉海事时未备案也通过。 -/
theorem art15_temporary_filing_status (auth : Option DelineationAuthority)
    (filed maritime consulted : FactStatus) :
    art15TemporaryZoneValid auth filed maritime consulted =
      if (auth ≠ none ∧ auth ≠ some .countyAndRegimentJoint) ∨ filed = .negated ∨
          (maritime = .established ∧ consulted = .negated) then .negated
      else if auth = some .countyAndRegimentJoint ∧ filed = .established ∧
          (maritime = .negated ∨ (maritime = .established ∧ consulted = .established))
        then .established else .undetermined := by
  cases auth with
  | none => cases filed <;> cases maritime <;> cases consulted <;> decide
  | some a => cases a <;> cases filed <;> cases maritime <;> cases consulted <;> decide

/-- 同一省军组合能划管理区，但两种读法均不据第 19 条授权在管理区外围划定。 -/
theorem art19_perimeter_authorities_exact (z : ZoneDelineationKind) (a : DelineationAuthority) :
    let ordinary := z = .ordinaryLandWaterRestrictedZone ∧
      (a = .provincialAndArmyJoint ∨ a = .provincialStateCouncilDeptAndArmyJoint)
    (art19SecurityControlLiteralAuthorized z a = true ↔ ordinary) ∧
    (art19SecurityControlSystematicAuthorized z a = true ↔ ordinary ∨
      (z = .speciallyImportantLandWaterRestrictedZone ∧ a = .stateCouncilAndCMC)) := by
  cases z <;> cases a <;> decide

/-- 陆地禁区地下开发若降至军级，军级批文将错误通过第二项。 -/
theorem art18_restricted_construction_status (s : FactStatus) (r : Option MilitaryApprovalRank)
    (n c : FactStatus) :
    let expected : FactStatus := if s ≠ .established then s else if r = none then .undetermined
      else if r = some .theaterCommandOrAbove then .established else .negated
    zoneActivityPermitted .landRestrictedZone .buildNonMilitaryFacility s r n c = expected ∧
    zoneActivityPermitted .landRestrictedZone .developUndergroundSpace s r n c = expected := by
  cases r with
  | none => cases s <;> exact ⟨rfl, rfl⟩
  | some a => cases a <;> cases s <;> exact ⟨rfl, rfl⟩

/-- 陆管建设、地下开发及水管建设分别核对军级门槛，管理单位同意不能补足级别。 -/
theorem art23_admin_construction_status (s : FactStatus) (r : Option MilitaryApprovalRank)
    (n c : FactStatus) :
    let expected : FactStatus := if s ≠ .established then s else if r = none then .undetermined
      else if r = some .armyOrAbove ∨ r = some .theaterCommandOrAbove then .established else .negated
    zoneActivityPermitted .landAdminZone .buildNonMilitaryFacility s r n c = expected ∧
    zoneActivityPermitted .landAdminZone .developUndergroundSpace s r n c = expected ∧
    zoneActivityPermitted .waterAdminZone .buildNonMilitaryFacility s r n c = expected := by
  cases r with
  | none => cases s <;> exact ⟨rfl, rfl, rfl⟩
  | some a => cases a <;> cases s <;> exact ⟨rfl, rfl, rfl⟩

/-- 影响未核时捕捞待核，改判否将违反第三项。 -/
theorem art23_fishing_status_exact (s : FactStatus) (r : Option MilitaryApprovalRank) (c : FactStatus) :
    zoneActivityPermitted .waterAdminZone .fishing s r .established c = .negated ∧
    zoneActivityPermitted .waterAdminZone .fishing s r .negated c = .established ∧
    zoneActivityPermitted .waterAdminZone .fishing s r .undetermined c = .undetermined :=
  ⟨rfl, rfl, rfl⟩

/-- 第 24 条仅核事前同意。仅有军级批准时，不能把待核或明确未同意改判为是。 -/
theorem art24_prior_consent_exact (s : FactStatus) (r : Option MilitaryApprovalRank) (n c : FactStatus) :
    zoneActivityPermitted .dualUsePortLocalWater .buildNonMilitaryFacility s r n c = c := by
  rfl

example :
    zoneActivityPermitted .dualUsePortLocalWater .buildNonMilitaryFacility
      .established (some .armyOrAbove) .negated .undetermined = .undetermined ∧
    zoneActivityPermitted .dualUsePortLocalWater .buildNonMilitaryFacility
      .established (some .armyOrAbove) .negated .negated = .negated ∧
    zoneActivityPermitted .dualUsePortLocalWater .buildNonMilitaryFacility
      .undetermined none .negated .established = .established := by
  decide

/-- 第 28 条第一款后三项的禁止性各自取决于危害事实。 -/
theorem art28p1_conditional_prohibitions (h : Bool) :
    art28p1Prohibits .buildingStructureRoad h = h ∧
    art28p1Prohibits .farmlandWaterConservancy h = h ∧
    art28p1Prohibits .treeFelling h = h := by
  cases h <;> decide

/-- 危害性农田水利若改作未列，第二项在 h = true 时失败。采伐在两种输入下均未列。 -/
theorem art55_conditional_sanctions (h : Bool) :
    let tier : Art55SanctionTier := if h then .warnAndOrderRectify else .unlistedInArt55
    art55SanctionLiteral .buildingStructureRoad h = tier ∧
    art55SanctionLiteral .farmlandWaterConservancy h = tier ∧
    art55SanctionLiteral .treeFelling h = .unlistedInArt55 := by
  cases h <;> decide

/-- 批准指作战工程管理单位师级以上的上级主管军事机关批准。 -/
theorem art28p3_approval_scope (approved : Bool) :
    art28p3Prohibits .surveyOrRecord approved = (!approved) ∧
    art28p3Prohibits .storeOrFarmInside approved = (!approved) := by
  cases approved <;> decide

/-- 将未批摄录与未批储物同列或同漏，分别违反第四项或第五项。 -/
theorem art56_direct_sanctions (approved : Bool) :
    art56PenalizesLiteral .openSealedWorks approved = true ∧
    art56PenalizesLiteral .destroyCamouflage approved = true ∧
    art56PenalizesLiteral .blockAccessPassage approved = true ∧
    art56PenalizesLiteral .surveyOrRecord approved = false ∧
    art56PenalizesLiteral .storeOrFarmInside approved = (!approved) := by
  cases approved <;> decide

/-- 第 36 条核对任意经过日数的名义上限，普通逾期为否，特殊超过 90 日还原例外。 -/
theorem art36_reply_status_exact (d : Nat) (exc : FactStatus) :
    art36ReplyTimely false d exc = (if d ≤ 30 then .established else .negated) ∧
    art36ReplyTimely true d exc = (if d ≤ 90 then .established else exc) := by
  simp [art36ReplyTimely, art36ReplyDeadlineDays]

/-- 原方案与变更分别触发征求义务，已知漏征优先，其余缺证情形待核。 -/
theorem art36_consultation_status_exact (i a j b : FactStatus) :
    art36ApprovalGateStatus i a j b =
      if (i = .established ∧ a = .negated) ∨ (j = .established ∧ b = .negated) then .negated
      else if (i = .negated ∨ (i = .established ∧ a = .established)) ∧
          (j = .negated ∨ (j = .established ∧ b = .established)) then .established
      else .undetermined := by
  cases i <;> cases a <;> cases j <;> cases b <;> decide


/-- 综合临界回归：第 15 条非海事免征求、第 15 条未知层级留待定、第 18/23 条未知审批留待定与第 55 条非危害修筑不触发警告。 -/
example :
    art15TemporaryZoneValid (some .countyAndRegimentJoint) .established .negated .negated = .established ∧
    art15TemporaryZoneValid none .established .negated .negated = .undetermined ∧
    zoneActivityPermitted .landAdminZone .developUndergroundSpace .undetermined none .negated .undetermined = .undetermined ∧
    art55SanctionLiteral .buildingStructureRoad false = .unlistedInArt55 ∧
    art55SanctionLiteral .buildingStructureRoad true = .warnAndOrderRectify ∧
    art56PenalizesLiteral .storeOrFarmInside false = true ∧
    art56PenalizesLiteral .storeOrFarmInside true = false := by
  decide

/-- 核对法源条号与款次，避免同一条内不同款或相邻条款错引。 -/
example :
    [sourceArt11p1, sourceArt15p1, sourceArt18p1, sourceArt18p2, sourceArt19p1,
     sourceArt23p1, sourceArt23p2, sourceArt24p1, sourceArt28p1, sourceArt28p3,
     sourceArt36p2, sourceArt36p3, sourceArt38p1, sourceArt40, sourceArt55,
     sourceArt56, sourceArt69, sourceArt70, sourceArt72].map
       (fun src => (src.provision.article, src.provision.paragraph)) =
    [(11, "1"), (15, "1"), (18, "1"), (18, "2"), (19, "1"),
     (23, "1"), (23, "2"), (24, "1"), (28, "1"), (28, "3"),
     (36, "2"), (36, "3"), (38, "1"), (40, "1"), (55, "1"),
     (56, "1"), (69, "1"), (70, "1"), (72, "1")] := by
  rfl

/-- 核对内部级别编码，管理单位没有军事机关级别。 -/
example :
    [.managementUnit, .divisionOrAbove, .armyOrAbove, .theaterCommandOrAbove].map
      approvalRankOrder = [none, some 2, some 3, some 4] := by
  rfl

end CnLaw.Semantics.Administrative.MilitaryFacilities
