import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 形式化范围：《中华人民共和国人民武装警察法》（2020 年修订，2020-06-21 起施行）

本模块面向全国性法律目录中尚未登记的《中华人民共和国人民武装警察法》（`cn_04_053`，
2009 年 8 月 27 日第十一届全国人民代表大会常务委员会第十次会议通过，
2020 年 6 月 20 日第十三届全国人民代表大会常务委员会第十九次会议修订，自 2020 年 6 月 21 日起施行），
对其组织指挥三轨分流、需求与业务指导层级门控、现场执法措施与紧急征用程序梯度、
内外监督任务范围边界、专用物品罚则算术边界及施行时间进行纯 Lean 4 形式化建模与性质证明。

## 已建模条款与阅读导航
1. **第 51 条**：施行时间核验，不计入深度语义覆盖（2020-06-20 未施行 vs 2020-06-21 施行）；
2. **第 10 条（参照第 2 条）**：平时单独执行任务、平时与解放军联合非战争军事行动、战时执行任务的三轨组织指挥权与中央军委授权前提；
3. **第 11 条、第 14 条**：中央国家机关、县级以上地方人民政府与执勤目标单位提出任务需求及业务指导的层级与任务边界；
4. **第 19 条第（二）项、第 20 条、第 24 条、第 25 条**：武装巡逻盘问检查四重前提、控制并移交五类法定情形、优先乘坐/通行与紧急优先使用/征用的出示证件主体升级及归还、付费与补偿的各自条件；
5. **第 4 条、第 41 条**：六大法定任务与外部监督（人民政府及其有关部门、公民、法人和其他组织）五类任务范围的严格差异（防卫作战不纳入外部监督）；
6. **第 36 条、第 45 条、第 46 条**：公安机关专属行政处罚权、1–15 日拘留区间、1–5 倍违法所得并处罚款的零违法所得坍缩边界（无定额兜底），以及第 36 条（含制式服装）与第 45 条（不含制式服装）的客体范围差异。

## 计量口径与建模约束
- **金额单位**：第 45 条违法所得与并处罚款统一采用整数“分”（`Nat`，1 元 = 100 分），杜绝浮点误差；
- **日期与期限**：施行日期采用公历 `YYYYMMDD` 整数（`20200621`）；第 45 条拘留天数采用自然数 `Nat`，
  有效拘留区间为闭区间 `[1, 15]` 日；
- **三值认识状态**：授权事实、现场指挥员同意、出示证件、紧急情况、构成犯罪等外部查明要素采用
  `CnLaw.Organization.FactStatus` 与 `Option` 表达，缺证保持 `.undetermined`，不静默推定成立或否定。

## 建模边界（未建模事项）
- 中央军事委员会另行规定的具体编设、组织指挥办法、批准权限和程序（第 9、10、12 条）以及国家有关规定中的执勤任务具体范围、费用与补偿标准（第 15、25 条）属外部配套规范；
- 第 45 条未列明“制式服装”的跨法衔接由国务院、中央军委《军服管理条例》第 19 条（武警部队现行装备制式服装及其标志服饰参照该条例执行）另行规制，本模块仅忠实刻画本法第 36 条与第 45 条的文本差异；
- 第 45 条“无违法所得”时倍比罚款区间坍缩为 `[0, 0]` 的现象如实证明，是否由《治安管理处罚法》等配套规定补充或属立法有意留白交由法学复核定性；
- 第 47 条海上维权执法（《海警法》）、第 48 条防卫作战（中央军委命令）、第 49 条戒严任务（《戒严法》）的实体细则不在本模块内展开。
-/

namespace CnLaw.Semantics.ArmedPolice
open CnLaw CnLaw.Organization

/-! ## 一、施行时间边界（第 51 条） -/

/-- 法定施行日期：2020 年 6 月 21 日（`YYYYMMDD`）。 -/
@[legal_model] def effectiveDate : Nat := 20200621

/-- 判断修订版当日是否已施行。非法公历日期一律返回 false。 -/
@[legal_model] def inForceOn (ymd : Nat) : Bool :=
  (TimePeriod.Ymd.ofDay? ymd).isSome && decide (effectiveDate ≤ ymd)

@[legal_source] def sourceArt51p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 51, "1"⟩
  quotation := "本法自2020年6月21日起施行。"

@[legal_model] def effectiveDateBinding : LegalModel (Nat × (Nat → Bool)) :=
  ⟨{ source := sourceArt51p1
     methods := [.literal]
     conclusion := "2020 年修订版《人民武装警察法》自 2020 年 6 月 21 日起施行，施行日前尚未生效，施行日当日及之后处于现行施行状态。"
     scopeNote := "仅刻画 2020 年修订版的施行起点，不涉及 2009 年旧法历史适用或个案溯及力。"
     assumptions := ["仅比较通过公历校验的 YYYYMMDD 日期。"] },
   (effectiveDate, inForceOn)⟩

/-- 第 51 条充要定理：2020 年修订版于指定日期已施行，当且仅当输入是合法公历日期且不早于 20200621。 -/
theorem art51_in_force_iff (ymd : Nat) :
    inForceOn ymd = true ↔ (TimePeriod.Ymd.ofDay? ymd).isSome = true ∧ 20200621 ≤ ymd := by
  unfold inForceOn effectiveDate
  rw [Bool.and_eq_true]
  exact and_congr Iff.rfl decide_eq_true_iff

/-- 第 51 条临界日期具体锚：2020-06-20 未施行，2020-06-21 施行。 -/
theorem art51_effective_cliff_concrete :
    inForceOn 20200620 = false ∧ inForceOn 20200621 = true := by
  decide

example : inForceOn 20200632 = false := by decide
example : inForceOn 20209999 = false := by decide
example : inForceOn 20201301 = false := by decide
example : inForceOn 20210229 = false := by decide
example : inForceOn 20240229 = true := by decide

/-! ## 二、三轨组织指挥权限分流（第 10 条，参照第 2 条） -/

/-- 第 10 条前三款区分的三类任务组织指挥场景。 -/
@[legal_model, legal_non_action] inductive CommandScenario where
  /-- 第 10 条第 1 款：平时执行任务。 -/
  | peacetimeStandalone
  /-- 第 10 条第 2 款：平时与人民解放军共同参加抢险救援、维稳处突、联合训练演习等非战争军事行动。 -/
  | peacetimeJointNonWar
  /-- 第 10 条第 3 款：战时执行任务。 -/
  | wartime
  deriving DecidableEq, Repr

/-- 第 10 条涉及的组织指挥主体及非指挥主体边界。 -/
@[legal_model, legal_non_action] inductive CommandAuthority where
  /-- 中央军事委员会。 -/
  | centralMilitaryCommission
  /-- 人民武装警察部队。 -/
  | armedPoliceForce
  /-- 战区。 -/
  | theaterCommand
  /-- 地方人民政府（不在第 10 条组织指挥主体之列）。 -/
  | localGovernment
  deriving DecidableEq, Repr

attribute [legal_auxiliary "地方人民政府不在第10条组织指挥主体明列范围内，用作军地权限隔离边界反例"]
  CommandAuthority.localGovernment

/-- 判定特定主体在指定任务场景下是否具备第 10 条规定的组织指挥权。
`cmcAuthorized` 表示该主体是否已获中央军事委员会授权；缺证时保持 `.undetermined`。 -/
@[legal_model] def art10CommandAuthorized (scenario : CommandScenario)
    (actor : Option CommandAuthority) (cmcAuthorized : FactStatus) : FactStatus :=
  match actor with
  | none => .undetermined
  | some .localGovernment => .negated
  | some .centralMilitaryCommission => .established
  | some .armedPoliceForce =>
      match scenario with
      | .peacetimeStandalone => cmcAuthorized
      | .peacetimeJointNonWar => .negated
      | .wartime => .negated
  | some .theaterCommand =>
      match scenario with
      | .peacetimeStandalone => .negated
      | .peacetimeJointNonWar => cmcAuthorized
      | .wartime => cmcAuthorized

@[legal_source] def sourceArt2p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 2, "1"⟩
  quotation := "人民武装警察部队是中华人民共和国武装力量的重要组成部分，由党中央、中央军事委员会集中统一领导。"

@[legal_source] def sourceArt10p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 10, "1"⟩
  quotation := "人民武装警察部队平时执行任务，由中央军事委员会或者中央军事委员会授权人民武装警察部队组织指挥。"

@[legal_source] def sourceArt10p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 10, "2"⟩
  quotation := "人民武装警察部队平时与人民解放军共同参加抢险救援、维稳处突、联合训练演习等非战争军事行动，由中央军事委员会授权战区指挥。"

@[legal_source] def sourceArt10p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 10, "3"⟩
  quotation := "人民武装警察部队战时执行任务，由中央军事委员会或者中央军事委员会授权战区组织指挥。"

@[legal_model] def art10CommandBinding :
    LegalModel (CommandScenario → Option CommandAuthority → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt10p1
     methods := [.literal, .systematic]
     conclusion := "平时单独任务由中央军委或其授权的武警部队组织指挥；平时与解放军共同参加非战争军事行动由中央军委授权战区指挥；战时任务由中央军委或其授权战区组织指挥；结合第 2 条，中央军委始终享有集中统一领导权，地方人民政府不具有组织指挥权。"
     scopeNote := "仅判定三轨场景下的法定组织指挥主体资格与中央军委授权前提；具体组织指挥办法与授权文件由中央军委另行规定。注意第 10 条第 2 款原文未重复‘由中央军事委员会或者’字样，本模型结合第 2 条保留中央军委的直接指挥权。"
     supporting :=
       [⟨sourceArt10p2, .relatedProvision, "第 10 条第 2 款规定平时与解放军联合非战争军事行动由中央军委授权战区指挥。"⟩,
        ⟨sourceArt10p3, .relatedProvision, "第 10 条第 3 款规定战时执行任务由中央军委或其授权战区组织指挥。"⟩,
        ⟨sourceArt2p1, .relatedProvision, "第 2 条确立党中央、中央军事委员会对武警部队的集中统一领导。"⟩]
     externalFacts := ["任务是否属平时单独、平时联合非战争军事行动或战时，以及中央军事委员会是否已作出具体授权。"] },
   art10CommandAuthorized⟩

/-- 第 10 条前三款明列的三类组织指挥场景集合。 -/
@[legal_model] def commandScenarioScope : LegalModel (List CommandScenario) :=
  ⟨art10CommandBinding.reading, [.peacetimeStandalone, .peacetimeJointNonWar, .wartime]⟩

/-- 第 10 条三类组织指挥场景词项映射。 -/
@[legal_model] def commandScenarioMapping : LegalModel.EnumerationMapping commandScenarioScope :=
  { entries :=
      [("平时执行任务", [.peacetimeStandalone]),
       ("平时与人民解放军共同参加抢险救援、维稳处突、联合训练演习等非战争军事行动", [.peacetimeJointNonWar]),
       ("战时执行任务", [.wartime])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 10 条明列的三类组织指挥主体集合。 -/
@[legal_model] def commandAuthorityScope : LegalModel (List CommandAuthority) :=
  ⟨art10CommandBinding.reading, [.centralMilitaryCommission, .armedPoliceForce, .theaterCommand]⟩

/-- 第 10 条组织指挥主体词项映射。 -/
@[legal_model] def commandAuthorityMapping : LegalModel.EnumerationMapping commandAuthorityScope :=
  { entries :=
      [("中央军事委员会", [.centralMilitaryCommission]),
       ("人民武装警察部队", [.armedPoliceForce]),
       ("战区", [.theaterCommand])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 10 条第 1 款定理：平时单独任务中，人民武装警察部队取得组织指挥权当且仅当已获中央军委授权。 -/
theorem art10_peacetime_armed_police_iff (auth : FactStatus) :
    art10CommandAuthorized .peacetimeStandalone (some .armedPoliceForce) auth = .established ↔
      auth = .established := by
  cases auth <;> decide

/-- 第 10 条第 2、3 款定理：平时与解放军联合非战争军事行动及战时任务中，武警部队均不具备自主组织指挥权，而战区须经中央军委授权。 -/
theorem art10_joint_and_wartime_split (auth : FactStatus) :
    art10CommandAuthorized .peacetimeJointNonWar (some .armedPoliceForce) auth = .negated ∧
    art10CommandAuthorized .wartime (some .armedPoliceForce) auth = .negated ∧
    (art10CommandAuthorized .peacetimeJointNonWar (some .theaterCommand) auth = .established ↔ auth = .established) ∧
    (art10CommandAuthorized .wartime (some .theaterCommand) auth = .established ↔ auth = .established) := by
  cases auth <;> decide

/-- 第 10 条军地隔离定理：任何任务场景下，地方人民政府均不具备组织指挥权。 -/
theorem art10_local_government_always_negated (s : CommandScenario) (auth : FactStatus) :
    art10CommandAuthorized s (some .localGovernment) auth = .negated := by
  cases s <;> cases auth <;> rfl

/-! ## 三、任务需求与业务指导的主体层级门控（第 11 条、第 14 条） -/

/-- 第 11 条、第 14 条涉及的任务需求与业务指导主体及县级以下越权边界。 -/
@[legal_model, legal_non_action] inductive CoordinationActor where
  /-- 中央国家机关。 -/
  | centralStateOrgan
  /-- 县级以上地方人民政府。 -/
  | countyOrHigherLocalGov
  /-- 县级以下地方人民政府（如乡镇人民政府，不在第 11 条、第 14 条明列主体范围内）。 -/
  | belowCountyLocalGov
  /-- 执勤目标单位。 -/
  | dutyTargetUnit
  deriving DecidableEq, Repr

attribute [legal_auxiliary "县级以下地方人民政府不在第11条、第14条‘县级以上地方人民政府’明列范围内，用作层级越权边界反例"]
  CoordinationActor.belowCountyLocalGov

/-- 第 11 条第 2、3 款及第 14 条第 1、2 款列明的协调/业务指导任务类别。 -/
@[legal_model, legal_non_action] inductive CoordinationTaskKind where
  /-- 执勤任务（第 11 条第 3 款、第 14 条第 1、2 款）。 -/
  | dutyTask
  /-- 重大活动安全保卫（第 11 条第 2 款、第 15 条第 1 款第（二）项）。 -/
  | majorEventSecurity
  /-- 处置突发社会安全事件（第 11 条第 2 款、第 14 条第 1 款）。 -/
  | socialSecurityEmergency
  /-- 防范和处置恐怖活动（第 11 条第 2 款、第 14 条第 1 款）。 -/
  | counterTerrorism
  /-- 抢险救援（第 11 条第 2 款、第 14 条第 1 款）。 -/
  | disasterRescue
  deriving DecidableEq, Repr

/-- 第 15 条第 1 款第（二）项：在本专题任务标签中，重大活动安全保卫属于执勤。 -/
@[legal_model] def isDutyTask : CoordinationTaskKind → Bool
  | .dutyTask | .majorEventSecurity => true
  | .socialSecurityEmergency | .counterTerrorism | .disasterRescue => false

/-- 第 11 条第 2、3 款：执勤目标单位向负责该执勤任务的部队提出需求。
已知非执勤任务时，即使归属未核定也否定。 -/
@[legal_model] def art11DemandEligible (actor : Option CoordinationActor)
    (task : CoordinationTaskKind) (assignedToThisUnit : FactStatus) : FactStatus :=
  match actor with
  | none => .undetermined
  | some .belowCountyLocalGov => .negated
  | some .centralStateOrgan | some .countyOrHigherLocalGov => .established
  | some .dutyTargetUnit =>
      if isDutyTask task then assignedToThisUnit else .negated

/-- 第 14 条第 1、2 款：第 1 款主体覆盖模型中的全部任务。
执勤目标单位另须核定具体工作属于第 2 款武装警卫、武装守卫、武装守护、武装警戒、
押解、押运等任务。单凭执勤类别不能确定该事实；已知否定优先，否则缺证待定。 -/
@[legal_model] def art14GuidanceEligible (actor : Option CoordinationActor)
    (task : CoordinationTaskKind) (assignedToThisUnit : FactStatus)
    (withinArt14p2 : FactStatus := .undetermined) : FactStatus :=
  match actor with
  | none => .undetermined
  | some .belowCountyLocalGov => .negated
  | some .centralStateOrgan | some .countyOrHigherLocalGov => .established
  | some .dutyTargetUnit =>
      if isDutyTask task then assignedToThisUnit.and withinArt14p2 else .negated

@[legal_source] def sourceArt11p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 11, "1"⟩
  quotation := "中央国家机关、县级以上地方人民政府应当与人民武装警察部队建立任务需求和工作协调机制。"

@[legal_source] def sourceArt11p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 11, "2"⟩
  quotation := "中央国家机关、县级以上地方人民政府因重大活动安全保卫、处置突发社会安全事件、防范和处置恐怖活动、抢险救援等需要人民武装警察部队协助的，应当按照国家有关规定提出需求。"

@[legal_source] def sourceArt11p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 11, "3"⟩
  quotation := "执勤目标单位可以向负责执勤任务的人民武装警察部队提出需求。"

@[legal_source] def sourceArt14p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 14, "1"⟩
  quotation := "中央国家机关、县级以上地方人民政府对人民武装警察部队执勤、处置突发社会安全事件、防范和处置恐怖活动、抢险救援工作进行业务指导。"

@[legal_source] def sourceArt14p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 14, "2"⟩
  quotation := "人民武装警察部队执行武装警卫、武装守卫、武装守护、武装警戒、押解、押运等任务，执勤目标单位可以对在本单位担负执勤任务的人民武装警察部队进行执勤业务指导。"

@[legal_source] def sourceArt15p1i2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 15, "1.2"⟩
  quotation := "（二）重大活动的安全保卫；"

@[legal_model] def art11Art14Binding :
    LegalModel ((Option CoordinationActor → CoordinationTaskKind → FactStatus → FactStatus) ×
      (Option CoordinationActor → CoordinationTaskKind → FactStatus → FactStatus → FactStatus)) :=
  ⟨{ source := sourceArt11p2
     methods := [.literal, .systematic]
     conclusion := "中央国家机关和县级以上地方人民政府可提出协助需求并就执勤（含重大活动安全保卫）、处突、反恐、抢险救援进行业务指导；县级以下地方人民政府无此法定主体资格；执勤目标单位可就本单位执勤任务（含重大活动安全保卫）向负责该任务的武警部队提出需求，执勤业务指导另须符合第 14 条第 2 款的任务范围。"
     scopeNote := "仅判定需求提出与业务指导的主体层级和任务范围，不替代国家有关规定的具体审批程序；提出需求与业务指导均不等同于第 10 条的组织指挥权。"
     supporting :=
       [⟨sourceArt11p1, .relatedProvision, "第 11 条第 1 款确立任务需求和工作协调机制主体。"⟩,
        ⟨sourceArt11p3, .relatedProvision, "第 11 条第 3 款限定执勤目标单位仅向负责执勤任务的武警部队提出需求。"⟩,
        ⟨sourceArt14p1, .relatedProvision, "第 14 条第 1 款规定中央国家机关和县级以上地方人民政府对四类工作的业务指导权。"⟩,
        ⟨sourceArt14p2, .relatedProvision, "第 14 条第 2 款限定执勤目标单位仅对在本单位担负执勤任务的武警部队进行执勤业务指导。"⟩,
        ⟨sourceArt15p1i2, .relatedProvision, "第 15 条第 1 款第（二）项将重大活动的安全保卫列为执勤任务之一。"⟩]
     externalFacts := ["主体行政层级及武警部队是否实际担负该执勤目标单位的执勤任务。", "具体任务是否属于第 14 条第 2 款所列武装警卫、押解、押运等任务。"] },
   (art11DemandEligible, fun a t u g => art14GuidanceEligible a t u g)⟩

/-- 第 11 条、第 14 条明列的协调与业务指导主体集合。 -/
@[legal_model] def coordinationActorScope : LegalModel (List CoordinationActor) :=
  ⟨art11Art14Binding.reading, [.centralStateOrgan, .countyOrHigherLocalGov, .dutyTargetUnit]⟩

/-- 第 11 条、第 14 条主体词项映射。 -/
@[legal_model] def coordinationActorMapping : LegalModel.EnumerationMapping coordinationActorScope :=
  { entries :=
      [("中央国家机关", [.centralStateOrgan]),
       ("县级以上地方人民政府", [.countyOrHigherLocalGov]),
       ("执勤目标单位", [.dutyTargetUnit])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 11 条、第 14 条明列的协调与业务指导任务类别集合。 -/
@[legal_model] def coordinationTaskScope : LegalModel (List CoordinationTaskKind) :=
  ⟨art11Art14Binding.reading,
   [.dutyTask, .majorEventSecurity, .socialSecurityEmergency, .counterTerrorism, .disasterRescue]⟩

/-- 第 11 条、第 14 条任务标签逐词映射，类别包含关系由 isDutyTask 表达。 -/
@[legal_model] def coordinationTaskMapping : LegalModel.EnumerationMapping coordinationTaskScope :=
  { entries :=
      [("执勤", [.dutyTask]),
       ("重大活动安全保卫", [.majorEventSecurity]),
       ("处置突发社会安全事件", [.socialSecurityEmergency]),
       ("防范和处置恐怖活动", [.counterTerrorism]),
       ("抢险救援", [.disasterRescue])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 11 条、第 14 条层级门控定理：县级以下地方人民政府既无权提出协助需求，亦无权实施业务指导。 -/
theorem art11_art14_below_county_negated (t : CoordinationTaskKind) (u g : FactStatus) :
    art11DemandEligible (some .belowCountyLocalGov) t u = .negated ∧
    art14GuidanceEligible (some .belowCountyLocalGov) t u g = .negated := by
  exact ⟨rfl, rfl⟩

/-- 第 11 条第 3 款：本单位任务归属对两种执勤标签均为必要且充分的事实条件。 -/
theorem art11_duty_target_unit_iff (t : CoordinationTaskKind) (u : FactStatus) :
    art11DemandEligible (some .dutyTargetUnit) t u = .established ↔
      (t = .dutyTask ∨ t = .majorEventSecurity) ∧ u = .established := by
  cases t <;> cases u <;> decide

/-- 第 14 条第 2 款：本单位执勤与具体任务范围须分别成立。 -/
theorem art14_duty_target_unit_iff (t : CoordinationTaskKind) (u g : FactStatus) :
    art14GuidanceEligible (some .dutyTargetUnit) t u g = .established ↔
      isDutyTask t = true ∧ u = .established ∧ g = .established := by
  cases t <;> cases u <;> cases g <;> decide

/-- 第 15 条第 1 款第（二）项：细化为重大活动安全保卫不改变第 11 条的三值结果。 -/
theorem art15_major_event_demand (u : FactStatus) :
    isDutyTask .majorEventSecurity = true ∧
    art11DemandEligible (some .dutyTargetUnit) .majorEventSecurity u = u ∧
    art11DemandEligible (some .dutyTargetUnit) .dutyTask u = u := by
  exact ⟨rfl, rfl, rfl⟩

/-- 第 14 条第 2 款：无已知否定且至少一项待核定时，指导资格待定。 -/
theorem art14_duty_target_unit_undetermined_iff (t : CoordinationTaskKind) (u g : FactStatus) :
    art14GuidanceEligible (some .dutyTargetUnit) t u g = .undetermined ↔
      isDutyTask t = true ∧ u ≠ .negated ∧ g ≠ .negated ∧
      (u = .undetermined ∨ g = .undetermined) := by
  cases t <;> cases u <;> cases g <;> decide

example : art11DemandEligible (some .dutyTargetUnit) .dutyTask .established = .established ∧
    art11DemandEligible (some .dutyTargetUnit) .majorEventSecurity .established = .established ∧
    art14GuidanceEligible (some .dutyTargetUnit) .majorEventSecurity .established = .undetermined ∧
    art14GuidanceEligible (some .dutyTargetUnit) .majorEventSecurity .established .negated = .negated ∧
    art14GuidanceEligible (some .dutyTargetUnit) .majorEventSecurity .established .established = .established := by
  decide

/-! ## 四、执法措施与紧急征用的程序前置条件梯度及事后义务（第 19、20、24、25 条） -/

/-- 第 19 条第 1 款第（二）项：武装巡逻中当场盘问、查验和检查的四重法定前提。 -/
@[legal_model] def art19p1i2PatrolCheckAuthorized
    (inArmedPatrol commanderApproved credentialShown suspicionPresent : FactStatus) : FactStatus :=
  FactStatus.all [inArmedPatrol, commanderApproved, credentialShown, suspicionPresent]

@[legal_source] def sourceArt19p1i2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 19, "1.2"⟩
  quotation := "（二）在武装巡逻中，经现场指挥员同意并出示人民武装警察证件，对有违法犯罪嫌疑的人员当场进行盘问并查验其证件，对可疑物品和交通工具进行检查；"

@[legal_model] def art19p1i2Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt19p1i2
     methods := [.literal]
     conclusion := "武装巡逻中当场盘问查验人员证件或检查可疑物品、交通工具，须同时满足处于武装巡逻中、经现场指挥员同意、出示人民武装警察证件及存在违法犯罪嫌疑或可疑对象四项前提。"
     scopeNote := "仅判定第 19 条第（二）项的法定前提是否齐备，不涉及第 19 条其余四项措施（如警戒哨卡检查）。"
     externalFacts := ["是否处于武装巡逻中、是否经现场指挥员同意、是否出示人民武装警察证件及是否存在违法犯罪嫌疑或可疑对象。"] },
   art19p1i2PatrolCheckAuthorized⟩

/-- 第 19 条第（二）项充要定理：四项前提同时查明成立时方具备当场盘问检查授权。 -/
theorem art19p1i2_patrol_check_iff (p c id s : FactStatus) :
    art19p1i2PatrolCheckAuthorized p c id s = .established ↔
      p = .established ∧ c = .established ∧ id = .established ∧ s = .established := by
  cases p <;> cases c <;> cases id <;> cases s <;> decide

/-- 第 20 条明列的五类应当及时予以控制并移交有管辖权机关处理的情形。 -/
@[legal_model, legal_non_action] inductive Art20ControlTrigger where
  /-- （一）正在实施犯罪的。 -/
  | committingCrime
  /-- （二）通缉在案的。 -/
  | wantedPerson
  /-- （三）违法携带危及公共安全物品的。 -/
  | illegalDangerousItem
  /-- （四）正在实施危害执勤目标安全行为的。 -/
  | endangeringDutyTarget
  /-- （五）以暴力、威胁等方式阻碍人民武装警察执行任务的。 -/
  | violentOrThreateningObstruction
  deriving DecidableEq, Repr

/-- 第 20 条：执行任务时发现五类情形之一且经现场指挥员同意，应当及时予以控制并移交有管辖权的机关处理。 -/
@[legal_model] def art20ControlAndTransferDuty (onDuty : FactStatus)
    (trigger : Option Art20ControlTrigger) (commanderApproved : FactStatus) : FactStatus :=
  let triggerStatus : FactStatus :=
    match trigger with
    | none => .negated
    | some _ => .established
  FactStatus.all [onDuty, triggerStatus, commanderApproved]

@[legal_source] def sourceArt20 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 20, "1"⟩
  quotation := "人民武装警察执行任务时，发现有下列情形的人员，经现场指挥员同意，应当及时予以控制并移交公安机关、国家安全机关或者其他有管辖权的机关处理：（一）正在实施犯罪的；（二）通缉在案的；（三）违法携带危及公共安全物品的；（四）正在实施危害执勤目标安全行为的；（五）以暴力、威胁等方式阻碍人民武装警察执行任务的。"

@[legal_model] def art20Binding :
    LegalModel (FactStatus → Option Art20ControlTrigger → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt20
     methods := [.literal]
     conclusion := "人民武装警察执行任务时发现五类法定情形之一且经现场指挥员同意的，应当及时控制并移交公安机关、国家安全机关或者其他有管辖权的机关处理，无独立行政处罚或羁押裁决权。"
     scopeNote := "trigger = none 表示已核查不属于五类法定情形；如无法确认是否符合五类情形，应另作事实未定处理。"
     externalFacts := ["是否处于执行任务期间、人员是否符合五类法定情形之一及是否经现场指挥员同意。"] },
   art20ControlAndTransferDuty⟩

/-- 第 20 条明列的五类控制并移交触发情形集合。 -/
@[legal_model] def art20ControlTriggerScope : LegalModel (List Art20ControlTrigger) :=
  ⟨art20Binding.reading,
   [.committingCrime, .wantedPerson, .illegalDangerousItem,
    .endangeringDutyTarget, .violentOrThreateningObstruction]⟩

/-- 第 20 条五类触发情形词项映射。 -/
@[legal_model] def art20ControlTriggerMapping :
    LegalModel.EnumerationMapping art20ControlTriggerScope :=
  { entries :=
      [("正在实施犯罪的", [.committingCrime]),
       ("通缉在案的", [.wantedPerson]),
       ("违法携带危及公共安全物品的", [.illegalDangerousItem]),
       ("正在实施危害执勤目标安全行为的", [.endangeringDutyTarget]),
       ("以暴力、威胁等方式阻碍人民武装警察执行任务的", [.violentOrThreateningObstruction])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 20 条充要定理：控制并移交义务成立，当且仅当处于执行任务期间、命中五类情形之一且经现场指挥员同意。 -/
theorem art20_control_and_transfer_iff (onDuty : FactStatus)
    (trigger : Option Art20ControlTrigger) (commanderApproved : FactStatus) :
    art20ControlAndTransferDuty onDuty trigger commanderApproved = .established ↔
      onDuty = .established ∧ trigger.isSome = true ∧ commanderApproved = .established := by
  cases trigger with
  | none => cases onDuty <;> cases commanderApproved <;> decide
  | some t => cases t <;> cases onDuty <;> cases commanderApproved <;> decide

/-- 第 24 条与第 25 条对比中的出示人民武装警察证件主体。 -/
@[legal_model, legal_non_action] inductive CredentialPresenter where
  /-- 普通人民武装警察（可满足第 24 条优先乘坐公共交通工具，但不足以满足第 25 条紧急征用）。 -/
  | armedPoliceMember
  /-- 现场指挥员（同时具备人民武装警察身份与第 25 条专设的现场指挥员资格）。 -/
  | onsiteCommander
  deriving DecidableEq, Repr

/-- 第 24 条：因执行任务的紧急需要，经出示人民武装警察证件，可以优先乘坐公共交通工具。 -/
@[legal_model] def art24PriorityTransitAuthorized (urgentDutyNeed : FactStatus)
    (presenter : Option CredentialPresenter) (credentialShown : FactStatus) : FactStatus :=
  let presenterStatus : FactStatus :=
    match presenter with
    | none => .undetermined
    | some .armedPoliceMember | some .onsiteCommander => .established
  FactStatus.all [urgentDutyNeed, presenterStatus, credentialShown]

/-- 第 25 条前段：因执行任务的需要，在紧急情况下，须经**现场指挥员**出示人民武装警察证件，
方可优先使用或者依法征用个人和组织的财产物资。 -/
@[legal_model] def art25EmergencyRequisitionAuthorized (dutyNeed emergency : FactStatus)
    (presenter : Option CredentialPresenter) (credentialShown : FactStatus) : FactStatus :=
  let presenterStatus : FactStatus :=
    match presenter with
    | none => .undetermined
    | some .onsiteCommander => .established
    | some .armedPoliceMember => .negated
  FactStatus.all [dutyNeed, emergency, presenterStatus, credentialShown]

/-- 第 25 条后段：紧急优先使用或依法征用后的三项义务状态。 -/
@[legal_model] structure RequisitionPostDuty where
  /-- 应当及时归还或者恢复原状。 -/
  mustReturnOrRestore : FactStatus
  /-- 应当按照国家有关规定支付费用。 -/
  mustPayFee : FactStatus
  /-- 造成损失的，应当按照国家有关规定给予补偿。 -/
  mustCompensateLoss : FactStatus
  deriving DecidableEq, Repr

/-- 第 25 条第 1 款：任务完成决定归还或恢复原状及付费，损失决定补偿。各自缺证时保持待定。 -/
@[legal_model] def art25PostRequisitionDuty (taskCompleted lossCaused : FactStatus) :
    RequisitionPostDuty :=
  { mustReturnOrRestore := taskCompleted
    mustPayFee := taskCompleted
    mustCompensateLoss := lossCaused }

@[legal_source] def sourceArt24p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 24, "1"⟩
  quotation := "人民武装警察因执行任务的紧急需要，经出示人民武装警察证件，可以优先乘坐公共交通工具；遇交通阻碍时，优先通行。"

@[legal_source] def sourceArt25p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 25, "1"⟩
  quotation := "人民武装警察因执行任务的需要，在紧急情况下，经现场指挥员出示人民武装警察证件，可以优先使用或者依法征用个人和组织的设备、设施、场地、建筑物、交通工具以及其他物资、器材，任务完成后应当及时归还或者恢复原状，并按照国家有关规定支付费用；造成损失的，按照国家有关规定给予补偿。"

@[legal_model] def art24Art25Binding :
    LegalModel
      ((FactStatus → Option CredentialPresenter → FactStatus → FactStatus) ×
       (FactStatus → FactStatus → Option CredentialPresenter → FactStatus → FactStatus) ×
       (FactStatus → FactStatus → RequisitionPostDuty)) :=
  ⟨{ source := sourceArt25p1
     methods := [.literal, .systematic]
     conclusion := "第 24 条优先乘坐公共交通工具仅要求人民武装警察出示证件；第 25 条优先使用或依法征用个人和组织财产则将出示证件主体严格升级为现场指挥员，且任务完成后不论是否造成损失均须及时归还或恢复原状并支付费用。造成损失即应给予补偿，无须以任务完成为前提。"
     scopeNote := "支付费用与损失补偿的具体标准依国家有关规定执行；第 24 条分号后‘遇交通阻碍时，优先通行’是否同样以出示证件为前置在实务中需结合现场情形核定，本模型仅刻画前段优先乘坐的出示证件条件与第 25 条的对比。"
     supporting :=
       [⟨sourceArt24p1, .relatedProvision, "第 24 条规定人民武装警察因执行任务紧急需要出示证件优先乘坐公共交通工具。"⟩]
     externalFacts := ["是否属执行任务需要及紧急情况、出示证件人是否为现场指挥员、任务是否完成及是否造成财产损失。"] },
   (art24PriorityTransitAuthorized, art25EmergencyRequisitionAuthorized, art25PostRequisitionDuty)⟩

/-- 第 24 条、第 25 条明列的出示证件主体集合。 -/
@[legal_model] def credentialPresenterScope : LegalModel (List CredentialPresenter) :=
  ⟨art24Art25Binding.reading, [.armedPoliceMember, .onsiteCommander]⟩

/-- 第 24 条、第 25 条出示证件主体词项映射。 -/
@[legal_model] def credentialPresenterMapping :
    LegalModel.EnumerationMapping credentialPresenterScope :=
  { entries :=
      [("人民武装警察", [.armedPoliceMember]),
       ("现场指挥员", [.onsiteCommander])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 24 条与第 25 条出示证件主体升级定理：普通人民武装警察在紧急任务下出示证件可满足第 24 条优先乘坐，但对第 25 条紧急征用被否决；现场指挥员出示证件则两项均成立。 -/
theorem art24_vs_art25_credential_presenter_split :
    art24PriorityTransitAuthorized .established (some .armedPoliceMember) .established = .established ∧
    art25EmergencyRequisitionAuthorized .established .established (some .armedPoliceMember) .established = .negated ∧
    art25EmergencyRequisitionAuthorized .established .established (some .onsiteCommander) .established = .established := by
  decide

/-- 归还或恢复原状及付费仅取决于任务完成状态，补偿仅取决于损失状态。 -/
theorem art25_post_duty_return_and_fee_independent_of_loss (taskCompleted lossCaused : FactStatus) :
    (art25PostRequisitionDuty taskCompleted lossCaused).mustReturnOrRestore = taskCompleted ∧
    (art25PostRequisitionDuty taskCompleted lossCaused).mustPayFee = taskCompleted ∧
    (art25PostRequisitionDuty taskCompleted lossCaused).mustCompensateLoss = lossCaused :=
  ⟨rfl, rfl, rfl⟩

/-- 即使任务尚未完成或完成情况待核，已造成损失即应补偿。 -/
theorem art25_loss_requires_compensation (taskCompleted : FactStatus) :
    (art25PostRequisitionDuty taskCompleted .established).mustCompensateLoss = .established := rfl

/-- 损失待核时，无论任务完成情况如何，补偿义务均待定。 -/
theorem art25_loss_undetermined (taskCompleted : FactStatus) :
    (art25PostRequisitionDuty taskCompleted .undetermined).mustCompensateLoss = .undetermined := rfl

example : art25PostRequisitionDuty .negated .established =
    ⟨.negated, .negated, .established⟩ := by decide

example : art25PostRequisitionDuty .undetermined .established =
    ⟨.undetermined, .undetermined, .established⟩ := by decide

example : art25PostRequisitionDuty .established .undetermined =
    ⟨.established, .established, .undetermined⟩ := by decide

/-! ## 五、内部监察与外部监督的任务范围边界（第 4 条、第 41 条） -/

/-- 第 4 条明列的六项主要法定任务（不含兜底“以及中央军事委员会赋予的其他任务”）。 -/
@[legal_model, legal_non_action] inductive StatutoryMission where
  /-- 执勤。 -/
  | duty
  /-- 处置突发社会安全事件。 -/
  | socialSecurityEmergency
  /-- 防范和处置恐怖活动。 -/
  | counterTerrorism
  /-- 海上维权执法。 -/
  | maritimeRightsEnforcement
  /-- 抢险救援。 -/
  | disasterRescue
  /-- 防卫作战。 -/
  | defenseCombat
  deriving DecidableEq, Repr

/-- 第 41 条第 1 款：人民武装警察受中央军委监委与武警部队各级监委监督，覆盖全部法定任务。 -/
@[legal_model] def art41p1InternalSupervisionApplies (_mission : StatutoryMission) : Bool :=
  true

/-- 第 41 条第 2 款：人民政府及其有关部门、公民、法人和其他组织的外部监督，
仅明列执勤、处置突发社会安全事件、防范和处置恐怖活动、海上维权执法、抢险救援五类任务，不含防卫作战。 -/
@[legal_model] def art41p2ExternalSupervisionApplies : StatutoryMission → Bool
  | .duty => true
  | .socialSecurityEmergency => true
  | .counterTerrorism => true
  | .maritimeRightsEnforcement => true
  | .disasterRescue => true
  | .defenseCombat => false

@[legal_source] def sourceArt4p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 4, "1"⟩
  quotation := "人民武装警察部队担负执勤、处置突发社会安全事件、防范和处置恐怖活动、海上维权执法、抢险救援和防卫作战以及中央军事委员会赋予的其他任务。"

@[legal_source] def sourceArt41p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 41, "1"⟩
  quotation := "人民武装警察受中央军事委员会监察委员会、人民武装警察部队各级监察委员会的监督。"

@[legal_source] def sourceArt41p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 41, "2"⟩
  quotation := "人民武装警察执行执勤、处置突发社会安全事件、防范和处置恐怖活动、海上维权执法、抢险救援任务，接受人民政府及其有关部门、公民、法人和其他组织的监督。"

@[legal_model] def art41SupervisionBinding :
    LegalModel ((StatutoryMission → Bool) × (StatutoryMission → Bool)) :=
  ⟨{ source := sourceArt41p2
     methods := [.literal, .systematic]
     conclusion := "第 41 条第 1 款内部监察监督覆盖全部任务，而第 41 条第 2 款外部监督仅列明第 4 条六项任务中的前五项，明确排除‘防卫作战’。"
     scopeNote := "防卫作战排除外部监督属军事作战领域的立法制度分工（constructiveLeave），仍受中央军委命令（第 48 条）与军委/武警监委内部监督（第 41 条第 1 款）约束。"
     supporting :=
       [⟨sourceArt4p1, .relatedProvision, "第 4 条列明包括防卫作战在内的六项法定任务。"⟩,
        ⟨sourceArt41p1, .relatedProvision, "第 41 条第 1 款规定中央军委监委与武警部队各级监委的全面内部监督。"⟩] },
   (art41p1InternalSupervisionApplies, art41p2ExternalSupervisionApplies)⟩

/-- 第 4 条明列的六项主要任务集合。 -/
@[legal_model] def art4MissionScope : LegalModel (List StatutoryMission) :=
  ⟨{ source := sourceArt4p1
     methods := [.literal]
     conclusion := "第 4 条明列执勤、处置突发社会安全事件、防范和处置恐怖活动、海上维权执法、抢险救援和防卫作战六项主要任务。"
     scopeNote := "不含开放兜底‘以及中央军事委员会赋予的其他任务’。" },
   [.duty, .socialSecurityEmergency, .counterTerrorism,
    .maritimeRightsEnforcement, .disasterRescue, .defenseCombat]⟩

/-- 第 4 条六项主要任务词项映射。 -/
@[legal_model] def art4MissionMapping : LegalModel.EnumerationMapping art4MissionScope :=
  { entries :=
      [("执勤", [.duty]),
       ("处置突发社会安全事件", [.socialSecurityEmergency]),
       ("防范和处置恐怖活动", [.counterTerrorism]),
       ("海上维权执法", [.maritimeRightsEnforcement]),
       ("抢险救援", [.disasterRescue]),
       ("防卫作战", [.defenseCombat])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 41 条第 2 款明列的五项外部监督任务集合。 -/
@[legal_model] def art41p2ExternalMissionScope : LegalModel (List StatutoryMission) :=
  ⟨{ source := sourceArt41p2
     methods := [.literal]
     conclusion := "第 41 条第 2 款仅将执勤、处置突发社会安全事件、防范和处置恐怖活动、海上维权执法、抢险救援五项任务纳入外部监督范围。"
     scopeNote := "防卫作战不在本款明列范围内。" },
   [.duty, .socialSecurityEmergency, .counterTerrorism,
    .maritimeRightsEnforcement, .disasterRescue]⟩

/-- 第 41 条第 2 款五项外部监督任务词项映射。 -/
@[legal_model] def art41p2ExternalMissionMapping :
    LegalModel.EnumerationMapping art41p2ExternalMissionScope :=
  { entries :=
      [("执勤", [.duty]),
       ("处置突发社会安全事件", [.socialSecurityEmergency]),
       ("防范和处置恐怖活动", [.counterTerrorism]),
       ("海上维权执法", [.maritimeRightsEnforcement]),
       ("抢险救援", [.disasterRescue])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 4 条与第 41 条第 2 款范围对比定理：外部监督成立当且仅当任务不是防卫作战。 -/
theorem art41p2_excludes_defense_combat (m : StatutoryMission) :
    art41p2ExternalSupervisionApplies m = true ↔ m ≠ .defenseCombat := by
  cases m <;> decide

/-- 第 41 条内外监督差异定理：存在受内部监察监督但不受第 41 条第 2 款外部监督的法定任务（即防卫作战）。 -/
theorem art41_internal_strictly_broader_than_external :
    art41p1InternalSupervisionApplies .defenseCombat = true ∧
    art41p2ExternalSupervisionApplies .defenseCombat = false := by
  decide

/-! ## 六、专用物品罚则、第 36 条与第 45 条客体差异及零违法所得罚款坍缩（第 36、45、46 条） -/

/-- 第 36 条监制配备的五类武警专用物品。 -/
@[legal_model, legal_non_action] inductive ArmedPoliceItemKind where
  /-- 专用标志。 -/
  | exclusiveEmblem
  /-- 制式服装（第 36 条明列，但第 45 条未列明）。 -/
  | standardUniform
  /-- 警械装备。 -/
  | policeEquipment
  /-- 证件。 -/
  | credential
  /-- 印章。 -/
  | officialSeal
  deriving DecidableEq, Repr

/-- 第 45 条行政处罚主体与非处罚主体边界。 -/
@[legal_model, legal_non_action] inductive SanctionAuthority where
  /-- 公安机关（第 45 条法定处罚主体）。 -/
  | publicSecurityOrgan
  /-- 人民武装警察部队自身（不在第 45 条行政处罚主体明列范围内）。 -/
  | armedPoliceInternal
  deriving DecidableEq, Repr

attribute [legal_auxiliary "人民武装警察部队自身不在第45条行政处罚主体‘公安机关’明列范围内，用作处罚主体越权反例"]
  SanctionAuthority.armedPoliceInternal

/-- 精确整数“分”罚款区间（`minFen` 至 `maxFen` 分）。 -/
@[legal_model] structure FineRangeFen where
  /-- 最低罚款额（分）。 -/
  minFen : Nat
  /-- 最高罚款额（分）。 -/
  maxFen : Nat
  deriving DecidableEq, Repr

@[legal_source] def sourceArt36p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 36, "1"⟩
  quotation := "人民武装警察部队的专用标志、制式服装、警械装备、证件、印章，按照中央军事委员会有关规定监制和配备。"

@[legal_source] def sourceArt45p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 45, "1"⟩
  quotation := "非法制造、买卖、持有、使用人民武装警察部队专用标志、警械装备、证件、印章的，由公安机关处十五日以下拘留或者警告，可以并处违法所得一倍以上五倍以下的罚款。"

@[legal_source] def sourceArt46p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_053", "2020-06-21", 46, "1"⟩
  quotation := "违反本法规定，构成犯罪的，依法追究刑事责任。"

/-- 第 36 条明列的五类监制配备物品集合（含制式服装）。 -/
@[legal_model] def art36SupervisedItems : LegalModel (List ArmedPoliceItemKind) :=
  ⟨{ source := sourceArt36p1
     methods := [.literal]
     conclusion := "第 36 条将专用标志、制式服装、警械装备、证件、印章五类物品均纳入中央军事委员会有关规定监制和配备范围。"
     scopeNote := "仅刻画监制配备客体清单，不涉及具体监制技术标准。" },
   [.exclusiveEmblem, .standardUniform, .policeEquipment, .credential, .officialSeal]⟩

/-- 第 36 条五类物品词项映射。 -/
@[legal_model] def art36SupervisedItemsMapping :
    LegalModel.EnumerationMapping art36SupervisedItems :=
  { entries :=
      [("专用标志", [.exclusiveEmblem]),
       ("制式服装", [.standardUniform]),
       ("警械装备", [.policeEquipment]),
       ("证件", [.credential]),
       ("印章", [.officialSeal])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 45 条明列的四类受行政处罚保护物品集合（未列明制式服装）。 -/
@[legal_model] def art45PenalizedItems : LegalModel (List ArmedPoliceItemKind) :=
  ⟨{ source := sourceArt45p1
     methods := [.literal]
     conclusion := "第 45 条仅列明专用标志、警械装备、证件、印章四类物品，未列明第 36 条中的‘制式服装’。"
     scopeNote := "配套行政法规《军服管理条例》第 19 条已规定武警部队现行装备制式服装及其标志服饰参照该条例执行，本模型仅忠实记录本法第 45 条文本范围，不推定本条直接覆盖制式服装。" },
   [.exclusiveEmblem, .policeEquipment, .credential, .officialSeal]⟩

/-- 第 45 条四类物品词项映射。 -/
@[legal_model] def art45PenalizedItemsMapping :
    LegalModel.EnumerationMapping art45PenalizedItems :=
  { entries :=
      [("专用标志", [.exclusiveEmblem]),
       ("警械装备", [.policeEquipment]),
       ("证件", [.credential]),
       ("印章", [.officialSeal])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 45 条行政处罚主体与客体资格判定：须由公安机关对第 45 条明列四类物品作出处罚。 -/
@[legal_model] def art45PenaltyAuthorized (authority : Option SanctionAuthority)
    (item : ArmedPoliceItemKind) : FactStatus :=
  match authority with
  | none => .undetermined
  | some .armedPoliceInternal => .negated
  | some .publicSecurityOrgan => FactStatus.ofBool (art45PenalizedItems.expected.contains item)

/-- 第 45 条主罚拘留天数合法性校验：“十五日以下拘留”对应正整数闭区间 `[1, 15]` 日。 -/
@[legal_model] def art45DetentionDaysValid (days : Nat) : Bool :=
  decide (1 ≤ days ∧ days ≤ 15)

/-- 第 45 条并处罚款区间（单位：分）：“违法所得一倍以上五倍以下”，无定额兜底条款。 -/
@[legal_model] def art45FineRangeFen (illegalGainFen : Nat) : FineRangeFen :=
  { minFen := illegalGainFen
    maxFen := 5 * illegalGainFen }

@[legal_model] def art45SanctionBinding :
    LegalModel ((Option SanctionAuthority → ArmedPoliceItemKind → FactStatus) ×
      (Nat → Bool) × (Nat → FineRangeFen)) :=
  ⟨{ source := sourceArt45p1
     methods := [.literal]
     conclusion := "第 45 条授权公安机关对涉专用标志、警械装备、证件、印章的非法制造、买卖、持有、使用行为处 1 至 15 日拘留或警告，并可并处违法所得 1 倍至 5 倍罚款；武警部队无自身行政处罚权，且本条未设无违法所得时的定额兜底罚款。"
     scopeNote := "违法所得以整数分计量；当违法所得为 0 分（如单纯非法持有、使用而无金钱获利）时，按本条文义计算的并处罚款区间坍缩为 [0, 0]，不擅自添加法定原文之外的兜底数额。"
     assumptions := ["拘留天数以正整数日计量，‘十五日以下’含 15 日上限且下限为 1 日。",
       "违法所得与罚款均以整数分（1 元 = 100 分）精确表示。"]
     externalFacts := ["行为是否构成非法制造、买卖、持有、使用，以及实际违法所得数额。"] },
   (art45PenaltyAuthorized, art45DetentionDaysValid, art45FineRangeFen)⟩

/-- 第 45 条明列的行政处罚主体集合。 -/
@[legal_model] def sanctionAuthorityScope : LegalModel (List SanctionAuthority) :=
  ⟨art45SanctionBinding.reading, [.publicSecurityOrgan]⟩

/-- 第 45 条处罚主体词项映射。 -/
@[legal_model] def sanctionAuthorityMapping :
    LegalModel.EnumerationMapping sanctionAuthorityScope :=
  { entries := [("公安机关", [.publicSecurityOrgan])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 46 条：违反本法规定且构成犯罪的，依法追究刑事责任。 -/
@[legal_model] def art46CriminalLiabilityAttached
    (violatedLaw constitutesCrime : FactStatus) : FactStatus :=
  FactStatus.all [violatedLaw, constitutesCrime]

@[legal_model] def art46Binding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt46p1
     methods := [.literal]
     conclusion := "违反本法规定且达到刑事犯罪构成要件的，依法追究刑事责任。"
     scopeNote := "具体罪名与量刑依《中华人民共和国刑法》另行核验。"
     externalFacts := ["行为是否违反本法规定以及是否构成刑法规定的犯罪。"] },
   art46CriminalLiabilityAttached⟩

/-- 第 36 条与第 45 条客体范围差异定理：制式服装属于第 36 条监制配备物品，但不属于第 45 条直接列明的处罚客体。 -/
theorem art36_vs_art45_uniform_item_split :
    art36SupervisedItems.expected.contains .standardUniform = true ∧
    art45PenalizedItems.expected.contains .standardUniform = false ∧
    art45PenaltyAuthorized (some .publicSecurityOrgan) .standardUniform = .negated := by
  decide

/-- 第 45 条处罚主体排他定理：武警部队自身对任何物品均不具备第 45 条行政处罚权。 -/
theorem art45_armed_police_cannot_self_sanction (item : ArmedPoliceItemKind) :
    art45PenaltyAuthorized (some .armedPoliceInternal) item = .negated := by
  cases item <;> rfl

/-- 第 45 条拘留天数充要定理：拘留天数合法当且仅当 `1 ≤ days ∧ days ≤ 15`。 -/
theorem art45_detention_days_valid_iff (days : Nat) :
    art45DetentionDaysValid days = true ↔ 1 ≤ days ∧ days ≤ 15 := by
  simp [art45DetentionDaysValid, decide_eq_true_eq]

/-- 第 45 条并处罚款以实际违法所得为基数，任意所得分值均直接确定上下限。 -/
theorem art45_fine_endpoints_exact (gain : Nat) :
    (art45SanctionBinding.expected.2.2 gain).minFen = gain ∧
    (art45SanctionBinding.expected.2.2 gain).maxFen = 5 * gain := by
  exact ⟨rfl, rfl⟩

/-- 第 45 条罚款区间良构定理：对任意违法所得，最低罚款额均不超过最高罚款额。 -/
theorem art45_fine_range_well_formed (gain : Nat) :
    (art45FineRangeFen gain).minFen ≤ (art45FineRangeFen gain).maxFen := by
  simp [art45FineRangeFen]
  omega

/-- 第 45 条罚款区间单调定理：违法所得不减时，最低罚款额与最高罚款额均单调不减，无倒挂。 -/
theorem art45_fine_monotone {g₁ g₂ : Nat} (h : g₁ ≤ g₂) :
    (art45FineRangeFen g₁).minFen ≤ (art45FineRangeFen g₂).minFen ∧
    (art45FineRangeFen g₁).maxFen ≤ (art45FineRangeFen g₂).maxFen := by
  simp [art45FineRangeFen]
  omega

/-- 第 45 条零违法所得坍缩反例定理（反隐藏冲突）：当违法所得为 0 分（如单纯非法持有、使用而无金钱获利）时，
1–5 倍并处罚款区间坍缩为 `[0, 0]`，本条文本不含任何定额罚款兜底。 -/
theorem art45_zero_gain_fine_collapse :
    art45FineRangeFen 0 = ⟨0, 0⟩ := by
  rfl

/-- 第 45 条正违法所得下限严格为正定理：只要存在正违法所得（哪怕 1 分），并处罚款下限严格大于 0 且上限为下限 5 倍。 -/
theorem art45_positive_gain_strictly_positive_fine (gain : Nat) (h : 0 < gain) :
    0 < (art45FineRangeFen gain).minFen ∧
    (art45FineRangeFen gain).maxFen = 5 * (art45FineRangeFen gain).minFen := by
  simp [art45FineRangeFen]
  omega

/-- 第 46 条充要定理：追究刑事责任前提成立，当且仅当违反本法与构成犯罪两项事实均已查明。 -/
theorem art46_criminal_liability_iff (v c : FactStatus) :
    art46CriminalLiabilityAttached v c = .established ↔ v = .established ∧ c = .established := by
  cases v <;> cases c <;> decide

/-! ## 七、匿名边界与缺证回归样例 -/

/-- 第 10 条缺证与边界回归：未知主体与未知授权均保留 `.undetermined`，不静默推定。 -/
example :
    art10CommandAuthorized .peacetimeStandalone none .established = .undetermined ∧
    art10CommandAuthorized .peacetimeStandalone (some .armedPoliceForce) .undetermined = .undetermined ∧
    art10CommandAuthorized .peacetimeStandalone (some .theaterCommand) .established = .negated ∧
    art10CommandAuthorized .peacetimeJointNonWar (some .theaterCommand) .negated = .negated := by
  decide

/-- 第 19 条第（二）项、第 20 条缺证与遗漏前提回归。 -/
example :
    art19p1i2PatrolCheckAuthorized .established .established .negated .established = .negated ∧
    art19p1i2PatrolCheckAuthorized .established .undetermined .established .established = .undetermined ∧
    art20ControlAndTransferDuty .established (some .committingCrime) .negated = .negated ∧
    art20ControlAndTransferDuty .established none .established = .negated := by
  decide

/-- 第 45 条拘留与罚款边界数值回归（0/1/15/16 日；0 分/1 分/10000 元）。 -/
example :
    art45DetentionDaysValid 0 = false ∧
    art45DetentionDaysValid 1 = true ∧
    art45DetentionDaysValid 15 = true ∧
    art45DetentionDaysValid 16 = false ∧
    art45FineRangeFen 1 = ⟨1, 5⟩ ∧
    art45FineRangeFen 1000000 = ⟨1000000, 5000000⟩ := by
  decide

/-- 所得超过一万元一分时，以一万元封顶会使下限少一分、上限少五分。 -/
example :
    let m := min 1000001 1000000
    art45SanctionBinding.expected.2.2 1000001 = ⟨1000001, 5000005⟩ ∧
    art45SanctionBinding.expected.2.2 1000001 ≠ ⟨m, 5 * m⟩ := by
  decide

/-- 第 10 条的具名指挥机关。此处只复用身份，指挥条件仍由本法判定。 -/
@[legal_model, legal_organization_use] def commandAuthorityRefs :
    OrganizationReferences commandAuthorityMapping :=
  ⟨fun
    | .centralMilitaryCommission => some (.organization OrganizationAuthority.centralMilitaryCommissionOrgId)
    | _ => none⟩

/-- 第 45 条的公安机关是机关类别，具体处罚机关的身份另行核实。 -/
@[legal_model, legal_organization_use] def sanctionAuthorityRefs :
    OrganizationReferences sanctionAuthorityMapping :=
  ⟨fun
    | .publicSecurityOrgan => some (.organizationType OrganizationAuthority.publicSecurityType)
    | .armedPoliceInternal => none⟩

/-- 按专题核对引文的条号，防止条号偏移后仍沿用原来的证明。 -/
example :
    [sourceArt51p1, sourceArt2p1, sourceArt10p1, sourceArt10p2, sourceArt10p3,
     sourceArt11p1, sourceArt11p2, sourceArt11p3, sourceArt14p1, sourceArt14p2,
     sourceArt15p1i2, sourceArt19p1i2, sourceArt20, sourceArt24p1, sourceArt25p1,
     sourceArt4p1, sourceArt41p1, sourceArt41p2, sourceArt36p1, sourceArt45p1,
     sourceArt46p1].map (fun src => src.provision.article) =
    [51, 2, 10, 10, 10, 11, 11, 11, 14, 14, 15, 19, 20, 24, 25, 4, 41, 41, 36, 45, 46] := by
  rfl

/-- 第 10 条指向具名机关，第 45 条指向机关类别。 -/
example :
    commandAuthorityRefs.referent .centralMilitaryCommission =
      some (.organization OrganizationAuthority.centralMilitaryCommissionOrgId) ∧
    sanctionAuthorityRefs.referent .publicSecurityOrgan =
      some (.organizationType OrganizationAuthority.publicSecurityType) := by
  exact ⟨rfl, rfl⟩

end CnLaw.Semantics.ArmedPolice
