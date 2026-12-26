import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Interpretation
import CnLaw.Semantics.Administrative.FireRescueRank.FireRescueGradesAndPosts

/-!
# 《中华人民共和国消防救援衔条例》首次授予、晋级、保留、调整、取消与附则（第13至16、18至20、22至24、26至28条）

## 法源与版别
- 法律标识：`cn_04_068`（2018 年 10 月 26 日通过，权威版别键 `2018-10-26`，自 2018 年 10 月 27 日起施行）。
- 文本核对：与固定官方镜像 `lexifina/china-law@8cfb75cf`（`法律/消防救援衔条例/第013条.md` 至 `第028条.md`）逐字一致。
- 与既有模块分工：第 1 至 8、10 至 12 条见 `FireRescueGradesAndPosts.lean`；第 9、17、21、25 条（消防员序列）
  保留既有模块 `CnLaw.Semantics.Administrative.FireRescueRank.Approval` 不动。

## 建模导航与核心发现
1. **第 13–15 条（授衔五依据、管理指挥/专业技术初授学历跳级与消防员初授）**：
   - 第 14 条第（一）项证明：大专与本科均授四级指挥员（第 1 级），硕士授三级指挥员（第 2 级），
     **博士直接授一级指挥员（第 4 级），跳过二级指挥员（第 3 级）**；
   - 第 15 条区分普通招录（预备消防士）、退役士兵（服役年限计入工作时间依第 12 条授衔）及社会技能/其他救援队伍招录。
2. **第 16 条与第 20 条（管理指挥/专业技术首次授予 vs 晋升批准权限的五衔偏移）**：
   - 对比第 16 条（4 档）与第 20 条（5 档），精准证明在 11 个管理指挥衔中，恰好有 5 个衔级
     （`二级指挥长`、`三级指挥长`、`一级指挥员`、`二级指挥员`、`三级指挥员`）的首次授予批准权限与晋升批准权限不同，
     且 `二级指挥长` 晋升与 `三级指挥长`/`一级指挥员` 首次授予均带有“森林消防队伍人员由森林消防队伍领导指挥机构正职领导批准”的特别分流。
3. **第 18–19、22 条（逐级晋升、四项品行与培训合格刚性门控、高校全日制学制视同工作时间但不计入工龄、重大贡献提前晋升）**：
   - 第 19 条第 2 款以精确复合输出刻画“高考统招 + 全日制大专以上 + 规定学制”时，`countsForRankWorkTime = .established` 而 `countsForSeniority = .negated`（不计入工龄）。
4. **第 23–24、26–28 条（退休保留与退出不保留、不胜任下调与第 16/20 条权限分歧、开除与有期徒刑以上刑罚取消及 2018-10-27 施行边界）**：
   - 第 24 条“调整的批准权限与原衔级的批准权限相同”对前述 5 个首授与晋升权限不同的衔级产生双读，
     以 `.unverified` 双 `Interpretation.Candidate` 与 `DisagreeOn` 显性证出在 `二级指挥长`（普通消防队伍）情形下的权限分歧；
   - 第 26 条明确开除处分或依法判处剥夺政治权利、有期徒刑以上刑罚（不设 3 年下限，区别于军官军衔条例第 28 条）均相应取消，且退休后犯罪同样适用。
-/

namespace CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.FireRescueLifecycle

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel CnLaw.TimePeriod CnLaw.Interpretation
open CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.FireRescueGradesAndPosts

/-! ## 第四章 消防救援衔的首次授予（第13至16条；第17条保留既有模块不动） -/

/-- 第 13 条：授予消防救援衔的五项法定依据。 -/
@[legal_model] structure Art13GrantBasisFacts where
  currentPost : FactStatus
  moralAndAbility : FactStatus
  educationAndDegree : FactStatus
  tenureInPost : FactStatus
  totalWorkYears : FactStatus
  deriving DecidableEq, Repr

/-- 第 13 条：授予消防救援衔以现任职务、德才表现、学历学位、任职时间和工作年限为依据。 -/
@[legal_model] def art13GrantBasisModel : LegalModel (Art13GrantBasisFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 13) "1" "授予消防救援衔，以消防救援人员现任职务、德才表现、学历学位、任职时间和工作年限为依据。")
    "授予消防救援衔须综合核验现任职务、德才表现、学历学位、任职时间与工作年限五项依据。"
    "五项均为并列法定评审依据。任一项否定时整体否定，无否定项且有待核项时整体待核。此判断不替代具体初授规则与审批权限。"
    (fun f => FactStatus.all [f.currentPost, f.moralAndAbility, f.educationAndDegree,
      f.tenureInPost, f.totalWorkYears])
    (externalFacts := ["五项法定授衔依据的核定状态。"])

theorem art13_five_bases_iff (f : Art13GrantBasisFacts) :
    (art13GrantBasisModel.expected f = .established ↔
      f.currentPost = .established ∧
      f.moralAndAbility = .established ∧
      f.educationAndDegree = .established ∧
      f.tenureInPost = .established ∧
      f.totalWorkYears = .established) ∧
    (art13GrantBasisModel.expected f = .negated ↔
      f.currentPost = .negated ∨
      f.moralAndAbility = .negated ∨
      f.educationAndDegree = .negated ∨
      f.tenureInPost = .negated ∨
      f.totalWorkYears = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art13GrantBasisModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art13GrantBasisModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 14 条第（一）项明列的普通高校毕业生学历学位档次。 -/
@[legal_model, legal_non_action] inductive FireGraduateDegree where
  /-- 大学专科学历。 -/
  | associate
  /-- 大学本科学历。 -/
  | bachelor
  /-- 硕士学位研究生。 -/
  | master
  /-- 博士学位研究生。 -/
  | doctorate
  deriving DecidableEq, Repr

/-- 第 14 条：初任管理指挥/专业技术人员的三条渠道及第（一）项四类学历学位。 -/
@[legal_model] def art14GraduateDegreesModel : LegalModel (List FireGraduateDegree) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 14) "1" "初任管理指挥人员、专业技术人员，按照下列规定首次授予消防救援衔：\n（一）从普通高等学校毕业生中招录，取得大学专科、本科学历的，授予四级指挥员消防救援衔；取得硕士学位的研究生，授予三级指挥员消防救援衔；取得博士学位的研究生，授予一级指挥员消防救援衔；\n（二）从消防员选拔任命为管理指挥人员、专业技术人员的，按照所任命的职务等级授予相应的消防救援衔；\n（三）从国家机关或者其他救援队伍调入的，或者从符合条件的社会人员中招录的，按照所任命的职务等级授予相应的消防救援衔。")
    "第 14 条第（一）项列明普通高校招录的专科、本科、硕士、博士四类学历学位初授衔级，第（二）（三）项按所任命职务等级授衔。"
    "专科与本科同授四级指挥员，博士直接授一级指挥员跳过二级指挥员。"
    [.associate, .bachelor, .master, .doctorate]

@[legal_model] def art14GraduateDegreeMap : EnumerationMapping art14GraduateDegreesModel :=
  art14GraduateDegreesModel.mapAtoms
    [("大学专科", .associate),
     ("本科", .bachelor),
     ("硕士学位", .master),
     ("博士学位", .doctorate)]

/-- 第 14 条第（一）项：普通高校毕业生初授指挥员衔级映射。 -/
@[legal_model] def art14GraduateInitialRankModel : LegalModel (FireGraduateDegree → CommanderRank) :=
  art14GraduateDegreesModel.withExpected
    (fun d => match d with
      | .associate | .bachelor => .sijiZhihuiyuan
      | .master => .sanjiZhihuiyuan
      | .doctorate => .yijiZhihuiyuan)
    "大学专科与本科均授四级指挥员，硕士授三级指挥员，博士授一级指挥员。"
    "不含第（二）（三）项按所任命职务等级授衔的选拔、调入或社会招录渠道。"

/-- 第 14 条结构特征定理：普通高校毕业生初授渠道中，专科与本科同级，且二级指挥员（level 3）无法由任一学历直接初授获得（博士直接跳至一级指挥员）。 -/
theorem art14_doctorate_skips_erji_zhihuiyuan :
    art14GraduateInitialRankModel.expected .associate = art14GraduateInitialRankModel.expected .bachelor ∧
    art14GraduateInitialRankModel.expected .doctorate = .yijiZhihuiyuan ∧
    (∀ d : FireGraduateDegree, art14GraduateInitialRankModel.expected d ≠ .erjiZhihuiyuan) := by
  refine ⟨rfl, rfl, ?_⟩
  intro d
  cases d <;> decide

/-- 第 14 条第（二）（三）项按所任命职务等级初授（覆盖消防员选拔、国家机关/其他救援队伍调入及社会人员招录）。 -/
@[legal_model, legal_non_action] inductive Art14NonGraduateEntry where
  /-- 从消防员选拔任命。 -/
  | selectedFromFirefighter
  /-- 从国家机关调入。 -/
  | transferredFromStateOrgan
  /-- 从其他救援队伍调入。 -/
  | transferredFromOtherRescueTeam
  /-- 从符合条件的社会人员中招录。 -/
  | recruitedFromSociety
  deriving DecidableEq, Repr

@[legal_model] def art14NonGraduateEntriesModel : LegalModel (List Art14NonGraduateEntry) :=
  art14GraduateDegreesModel.withExpected
    [.selectedFromFirefighter, .transferredFromStateOrgan,
     .transferredFromOtherRescueTeam, .recruitedFromSociety]
    "第 14 条第（二）（三）项四类渠道均按所任命的职务等级授予相应消防救援衔。"
    "社会人员招录须满足“符合条件”的法定前提。"

@[legal_model] def art14NonGraduateEntryMap : EnumerationMapping art14NonGraduateEntriesModel :=
  art14NonGraduateEntriesModel.mapAtoms
    [("从消防员选拔任命", .selectedFromFirefighter),
     ("国家机关", .transferredFromStateOrgan),
     ("其他救援队伍", .transferredFromOtherRescueTeam),
     ("符合条件的社会人员", .recruitedFromSociety)]

/-- 第 15 条明列的初任消防员三类招录来源。 -/
@[legal_model, legal_non_action] inductive FirefighterEntryChannel where
  /-- 高中毕业生、普通高等学校在校生或者毕业生。 -/
  | studentOrGraduate
  /-- 退役士兵（服役年限计入工作时间，按第 12 条授衔）。 -/
  | retiredSoldier
  /-- 其他救援队伍或者具备专业技能的社会人员（按相关专业工作时间比照同等条件人员授衔）。 -/
  | otherRescueOrSkilledSocial
  deriving DecidableEq, Repr

@[legal_model] def art15EntryChannelsModel : LegalModel (List FirefighterEntryChannel) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 15) "1" "初任消防员，按照下列规定首次授予消防救援衔：\n（一）从高中毕业生、普通高等学校在校生或者毕业生中招录的，授予预备消防士；\n（二）从退役士兵中招录的，其服役年限计入工作时间，按照本条例第十二条的规定，授予相应的消防救援衔；\n（三）从其他救援队伍或者具备专业技能的社会人员中招录的，根据其从事相关专业工作时间，比照国家综合性消防救援队伍中同等条件人员，授予相应的消防救援衔。")
    "第 15 条将初任消防员按来源分为普通学生/毕业生、退役士兵与专业技能/其他救援队伍三类。"
    "退役士兵直接适用第 12 条工作年限档位；社会技能人员须通过比照同等条件人员核定。"
    [.studentOrGraduate, .retiredSoldier, .otherRescueOrSkilledSocial]

@[legal_model] def art15EntryChannelMap : EnumerationMapping art15EntryChannelsModel :=
  art15EntryChannelsModel.mapAtoms
    [("高中毕业生、普通高等学校在校生或者毕业生", .studentOrGraduate),
     ("退役士兵", .retiredSoldier),
     ("其他救援队伍或者具备专业技能的社会人员", .otherRescueOrSkilledSocial)]

/-- 第 15 条第（二）项退役士兵经核准计入工作时间的日期输入：
显式区分“仅计实际服役期间（显式扣除退役日至招录基准日之间的空档）”与“经组织核准合并计入的单一连续工作时间区间”，
避免将退役后无其他可计工作的空档误并入服役年限而抬高第 12 条初授档位。 -/
@[legal_auxiliary "第15条第（二）项退役士兵服役年限与已核准计入工作时间区间的精确输入"]
inductive Art15RetiredSoldierCreditedTime where
  /-- 仅以实际服役期间计入工作时间（退役后至招录前无其他可计工作，显式扣除 `dischargeDate` 至 `recruitmentDate` 间空档）；
  核验三日期合法且 `enlistmentDate ≤ dischargeDate ≤ recruitmentDate`，仅对 `[enlistmentDate, dischargeDate]` 适用第 12 条精确公历周年分档。 -/
  | militaryServiceOnly (enlistmentDate dischargeDate recruitmentDate : Ymd)
  /-- 服役年限与其他经核准可计工作时间合并核定后的单一有效计入区间（已排除非计入空档）；
  核验三日期合法且 `creditedStart ≤ creditedEnd ≤ recruitmentDate`。 -/
  | approvedConsolidatedPeriod (creditedStart creditedEnd recruitmentDate : Ymd)
  deriving DecidableEq, Repr

/-- 将第 15 条退役士兵输入规范化为第 12 条的已核准计入工作时间区间；任一日期非法或时序倒置
（如退役早于入伍、招录基准日早于退役或计入截止日）均失败关闭返回 `none`。 -/
@[legal_auxiliary "将退役士兵服役/已核准计入时间规范化为第12条公历区间并校验时序与空档排除"]
def Art15RetiredSoldierCreditedTime.toArt12Input? :
    Art15RetiredSoldierCreditedTime → Option Art12ServiceDateInput
  | .militaryServiceOnly enlistmentDate dischargeDate recruitmentDate =>
    if enlistmentDate.valid && dischargeDate.valid && recruitmentDate.valid &&
        enlistmentDate.le dischargeDate && dischargeDate.le recruitmentDate then
      some ⟨enlistmentDate, dischargeDate⟩
    else
      none
  | .approvedConsolidatedPeriod creditedStart creditedEnd recruitmentDate =>
    if creditedStart.valid && creditedEnd.valid && recruitmentDate.valid &&
        creditedStart.le creditedEnd && creditedEnd.le recruitmentDate then
      some ⟨creditedStart, creditedEnd⟩
    else
      none

/-- 第 15 条初任消防员授衔输入：退役士兵须传入实际服役起止与招录日（显式扣除退役后空档）或已核准计入的工作时间区间，
不得将含非计入空档的“入伍日至招录日”整段计入服役年限。 -/
@[legal_model] structure Art15FirefighterInitialInput where
  channel : FirefighterEntryChannel
  /-- 仅退役士兵渠道使用：实际服役期间或经核准合并计入的工作时间区间（`none` 表示尚未核定，失败关闭返回 `none`）。 -/
  creditedServiceTime : Option Art15RetiredSoldierCreditedTime
  /-- 仅第（三）项渠道：是否已比照同等条件人员核定对应消防员衔。 -/
  comparablePeerRank : Option FirefighterRank
  deriving DecidableEq, Repr

/-- 第 15 条：按来源渠道判定初任消防员应授衔级（采用第 12 条体系互斥读法作为基准；
退役士兵仅计实际服役期间或已核准计入区间、显式排除退役后空档；日期非法、时序倒置、未核定或未比照时失败关闭返回 `none`）。 -/
@[legal_model] def art15FirefighterInitialModel :
    LegalModel (Art15FirefighterInitialInput → Option FirefighterRank) :=
  art15EntryChannelsModel.withExpected
    (fun i => match i.channel with
      | .studentOrGraduate => some .yubeiXiaofangshi
      | .retiredSoldier =>
        match i.creditedServiceTime >>= Art15RetiredSoldierCreditedTime.toArt12Input? with
        | none => none
        | some period =>
          match (art12ExclusiveBelowTwoModel.expected period).matchedRanks with
          | some [r] => some r
          | _ => none
      | .otherRescueOrSkilledSocial => i.comparablePeerRank)
    "高中及普通高校在校生或毕业生一律初授预备消防士；退役士兵仅将实际服役年限（显式扣除退役后无其他可计工作的空档）或经核准合并计入的工作时间区间按第 12 条对应授衔；其他救援队伍或技能社会人员按比照结果授衔。"
    "退役士兵在恰好满 2 周年当日同样承继第 12 条的边界双读提示；若退役早于入伍或招录日早于退役/计入截止日则失败关闭返回 none。"

/-- 第 15 条全称三渠道刻画与退役后空档回归定理：全称刻画学生/毕业生、退役士兵及社会技能三类渠道的全部输出；
验证 2015-09-01 入伍、2018-09-01 退役、2020-09-01 招录（其间无其他可计工作）仅计 3 年服役年限而初授四级消防士
（对照若误将 2015-09-01 至 2020-09-01 计为 5 年会变为三级消防士），同时验证连续服役满 5 年、已核准合并 5 年区间及倒置时序失败关闭。 -/
theorem art15_channels_boundary (i : Art15FirefighterInitialInput) :
    (art15FirefighterInitialModel.expected i =
      match i.channel with
      | .studentOrGraduate => some .yubeiXiaofangshi
      | .retiredSoldier =>
        match i.creditedServiceTime >>= Art15RetiredSoldierCreditedTime.toArt12Input? with
        | none => none
        | some period =>
          match (art12ExclusiveBelowTwoModel.expected period).matchedRanks with
          | some [r] => some r
          | _ => none
      | .otherRescueOrSkilledSocial => i.comparablePeerRank) ∧
    art15FirefighterInitialModel.expected
      ⟨.retiredSoldier, some (.militaryServiceOnly ⟨2015, 9, 1⟩ ⟨2018, 9, 1⟩ ⟨2020, 9, 1⟩), none⟩ =
      some .sijiXiaofangshi ∧
    (art12ExclusiveBelowTwoModel.expected ⟨⟨2015, 9, 1⟩, ⟨2020, 9, 1⟩⟩).matchedRanks =
      some [.sanjiXiaofangshi] ∧
    art15FirefighterInitialModel.expected
      ⟨.retiredSoldier, some (.militaryServiceOnly ⟨2015, 9, 1⟩ ⟨2020, 9, 1⟩ ⟨2020, 9, 1⟩), none⟩ =
      some .sanjiXiaofangshi ∧
    art15FirefighterInitialModel.expected
      ⟨.retiredSoldier, some (.approvedConsolidatedPeriod ⟨2015, 9, 1⟩ ⟨2020, 9, 1⟩ ⟨2020, 9, 1⟩), none⟩ =
      some .sanjiXiaofangshi ∧
    art15FirefighterInitialModel.expected
      ⟨.retiredSoldier, some (.militaryServiceOnly ⟨2015, 9, 1⟩ ⟨2020, 9, 1⟩ ⟨2019, 9, 1⟩), none⟩ =
      none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 第 15 条全称退役后空档不变性回归定理：对任意合法且满足 `enlistment ≤ discharge ≤ r1, r2` 的日期，
退役后至招录前无其他可计工作时，空档长短变化绝不改变初授消防救援衔。 -/
theorem art15_retired_soldier_post_discharge_gap_invariant
    (enlistment discharge r1 r2 : Ymd)
    (he : enlistment.valid = true) (hd : discharge.valid = true)
    (hr1 : r1.valid = true) (hr2 : r2.valid = true)
    (hed : enlistment.le discharge = true)
    (hdr1 : discharge.le r1 = true) (hdr2 : discharge.le r2 = true) :
    art15FirefighterInitialModel.expected
      ⟨.retiredSoldier, some (.militaryServiceOnly enlistment discharge r1), none⟩ =
    art15FirefighterInitialModel.expected
      ⟨.retiredSoldier, some (.militaryServiceOnly enlistment discharge r2), none⟩ := by
  simp [art15FirefighterInitialModel, LegalModel.withExpected,
    Art15RetiredSoldierCreditedTime.toArt12Input?, he, hd, hr1, hr2, hed, hdr1, hdr2]

/-- 第 16 条与第 20 条明列的管理指挥/专业技术人员批准权限主体类别（含森林消防特别分流与省级应急部门前置同意）。 -/
@[legal_model, legal_non_action] inductive CommanderApprovalAuthority where
  /-- 国务院总理。 -/
  | stateCouncilPremier
  /-- 国务院应急管理部门正职领导。 -/
  | emergencyMinistryHead
  /-- 报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准。 -/
  | provincialConcurrenceThenCorpsHead
  /-- 国务院应急管理部门森林消防队伍领导指挥机构正职领导（森林消防队伍特别分流）。 -/
  | forestFireCommandHead
  /-- 总队级单位正职领导直接批准。 -/
  | corpsHeadDirect
  /-- 支队级单位正职领导批准（仅见于第 20 条第（五）项晋升权限）。 -/
  | detachmentHead
  deriving DecidableEq, Repr

@[legal_model] def art16And20AuthoritiesModel : LegalModel (List CommanderApprovalAuthority) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 16) "1" "首次授予管理指挥人员、专业技术人员消防救援衔，按照下列规定的权限予以批准：\n（一）授予总监、副总监、助理总监，由国务院总理批准；\n（二）授予高级指挥长、一级指挥长、二级指挥长，由国务院应急管理部门正职领导批准；\n（三）授予三级指挥长、一级指挥员，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；\n（四）授予二级指挥员、三级指挥员、四级指挥员，由总队级单位正职领导批准。")
    "第 16 条与第 20 条共设定六类管理指挥/专业技术授晋批准主体（含省级应急部门同意后总队批准及森林消防队伍指挥机构正职分流）。"
    "其中支队级单位正职领导仅见于第 20 条第（五）项晋升权限，不享有首次授予批准权。"
    [.stateCouncilPremier, .emergencyMinistryHead, .provincialConcurrenceThenCorpsHead,
     .forestFireCommandHead, .corpsHeadDirect, .detachmentHead]
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1" "管理指挥人员、专业技术人员消防救援衔晋升，按照下列规定的权限予以批准：\n（一）晋升为总监、副总监、助理总监，由国务院总理批准；\n（二）晋升为高级指挥长、一级指挥长，由国务院应急管理部门正职领导批准；\n（三）晋升为二级指挥长，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；\n（四）晋升为三级指挥长、一级指挥员，由总队级单位正职领导批准；\n（五）晋升为二级指挥员、三级指挥员，由支队级单位正职领导批准。") "第 20 条增设支队级单位正职领导晋升批准权限，并将二级指挥长移入省级同意/森林消防分流档。"])

@[legal_model] def art16And20AuthorityMap : EnumerationMapping art16And20AuthoritiesModel :=
  art16And20AuthoritiesModel.mapAtoms
    [("国务院总理", .stateCouncilPremier),
     ("国务院应急管理部门正职领导", .emergencyMinistryHead),
     ("报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准", .provincialConcurrenceThenCorpsHead),
     ("国务院应急管理部门森林消防队伍领导指挥机构正职领导", .forestFireCommandHead),
     ("总队级单位正职领导批准", .corpsHeadDirect),
     ("支队级单位正职领导批准", .detachmentHead)]

/-- 第 16 条：首次授予管理指挥、专业技术人员消防救援衔批准权限（布尔参数 `isForestFire` 区分森林消防队伍）。 -/
@[legal_model] def commanderInitialAuthority (isForestFire : Bool) :
    CommanderRank → CommanderApprovalAuthority
  | .zongjian | .fuzongjian | .zhulizongjian => .stateCouncilPremier
  | .gaojiZhihuizhang | .yijiZhihuizhang | .erjiZhihuizhang => .emergencyMinistryHead
  | .sanjiZhihuizhang | .yijiZhihuiyuan =>
    if isForestFire then .forestFireCommandHead else .provincialConcurrenceThenCorpsHead
  | .erjiZhihuiyuan | .sanjiZhihuiyuan | .sijiZhihuiyuan => .corpsHeadDirect

@[legal_model] def art16InitialApprovalModel :
    LegalModel (Bool → CommanderRank → CommanderApprovalAuthority) :=
  art16And20AuthoritiesModel.withExpected
    commanderInitialAuthority
    "首次授予按四档分权，三级指挥长与一级指挥员区分普通消防救援队伍（省级同意 + 总队正职）与森林消防队伍（森林消防指挥机构正职）。"
    "全部十一级均有唯一首次授予批准主体，支队级不参与首次授予。"

/-- 第 16 条分权与无支队首授权定理。 -/
theorem art16_initial_no_detachment_and_forest_split (ff : Bool) (r : CommanderRank) :
    art16InitialApprovalModel.expected ff r ≠ .detachmentHead ∧
    (art16InitialApprovalModel.expected false .sanjiZhihuizhang = .provincialConcurrenceThenCorpsHead ∧
     art16InitialApprovalModel.expected true .sanjiZhihuizhang = .forestFireCommandHead) := by
  constructor
  · cases ff <;> cases r <;> decide
  · exact ⟨rfl, rfl⟩

/-! ## 第五章 消防救援衔的晋级（第18至20条、第22条；第21条保留既有模块不动） -/

/-- 第 18 条：消防救援衔晋升通用实质与程序要件（逐级、胜任本职、遵纪守法、廉洁奉公、作风正派、经培训合格）。 -/
@[legal_model] structure Art18PromotionGateFacts where
  isNextRankStep : FactStatus
  competentInPost : FactStatus
  lawAbidingAndDisciplined : FactStatus
  honestAndUpright : FactStatus
  uprightConduct : FactStatus
  passedRequiredTraining : FactStatus
  deriving DecidableEq, Repr

/-- 第 18 条：逐级晋升原则、四项品行胜任条件及“经培训合格后，方可晋升”刚性前置门控。 -/
@[legal_model] def art18PromotionGateModel : LegalModel (Art18PromotionGateFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 18) "1" "消防救援衔一般根据职务等级调整情况或者工作年限逐级晋升。")
    "晋升上一级消防救援衔须同时核验逐级步进、胜任本职、遵纪守法、廉洁奉公、作风正派以及培训合格六项要件；未经培训合格绝对不得晋升。"
    "重大贡献提前晋升另见第 22 条，但不免除第 18 条第 3 款的培训合格门槛（除非另行特别规定）。"
    (fun f => FactStatus.all [f.isNextRankStep, f.competentInPost, f.lawAbidingAndDisciplined,
      f.honestAndUpright, f.uprightConduct, f.passedRequiredTraining])
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 18) "2" "消防救援人员晋升上一级消防救援衔，应当胜任本职工作，遵纪守法，廉洁奉公，作风正派。") "第 2 款四项实体条件。",
       .related (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 18) "3" "消防救援人员经培训合格后，方可晋升上一级消防救援衔。") "第 3 款培训合格刚性前置条件。"])
    (externalFacts := ["晋升人员考核、品行及培训合格核定状态。"])

/-- 第 18 条六要件合取全称三态充要定理（成立、否定与未决保真）：缺任一要件（尤其是未通过培训）即阻断晋升。 -/
theorem art18_training_and_conduct_gate_iff (f : Art18PromotionGateFacts) :
    (art18PromotionGateModel.expected f = .established ↔
      f.isNextRankStep = .established ∧
      f.competentInPost = .established ∧
      f.lawAbidingAndDisciplined = .established ∧
      f.honestAndUpright = .established ∧
      f.uprightConduct = .established ∧
      f.passedRequiredTraining = .established) ∧
    (art18PromotionGateModel.expected f = .negated ↔
      f.isNextRankStep = .negated ∨
      f.competentInPost = .negated ∨
      f.lawAbidingAndDisciplined = .negated ∨
      f.honestAndUpright = .negated ∨
      f.uprightConduct = .negated ∨
      f.passedRequiredTraining = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art18PromotionGateModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art18PromotionGateModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 19 条第 2 款：消防员高校学习时间折算输入（高考统招 + 全日制大专以上 + 规定学制）。 -/
@[legal_model] structure Art19CollegeCreditInput where
  passedNationalGaokao : FactStatus
  fullTimeAssociateOrAbove : FactStatus
  withinPrescribedProgramLength : FactStatus
  deriving DecidableEq, Repr

/-- 第 19 条第 2 款双轨后果：
- `countsAsWorkTimeForRank`：按本款是否视同晋衔工作时间（三要件全成立为 `.established`，任一否定为 `.negated`，其余 `.undetermined`）；
- `countsAsSeniority`：按本款是否明确排除计入工龄（仅当三要件全成立、落入本款适用域时为 `.negated`；适用待核或明确不在本款域内时均保持 `.undetermined`，既不越域以本款排除工龄，亦不推定应计工龄）。 -/
@[legal_model] structure Art19CollegeCreditResult where
  countsAsWorkTimeForRank : FactStatus
  countsAsSeniority : FactStatus
  deriving DecidableEq, Repr

/-- 第 19 条：管理指挥/专业技术晋升一般与职务等级晋升一致；消防员按第 12 条执行，
符合三要件的高校规定学制学习时间视同工作时间但不计入工龄（仅限本款特定人员与特定期间，适用待核或域外不下确定工龄结论）。 -/
@[legal_model] def art19CollegeStudyCreditModel :
    LegalModel (Art19CollegeCreditInput → Art19CollegeCreditResult) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 19) "2" "消防员的消防救援衔晋升，按照本条例第十二条的规定执行。通过全国普通高等学校招生统一考试、取得全日制大学专科以上学历的消防员晋升消防救援衔，其按照规定学制在普通高等学校学习的时间视同工作时间，但不计入工龄。")
    "消防员同时满足高考统招、取得全日制大专以上学历且按规定学制计算时，高校学习时间视同晋衔工作时间，且本款明确排除其计入工龄；任一要件否定仅表示未获本款视同，要件待核或明确域外时本款均不对工龄作出确定排除或应计推定。"
    "将“未获本款视同”与“本款明确排除工龄”严格分立：三要件之外其他学习期间能否计入工龄须另依人事及工龄规范核定；同时关联第 1 款管理指挥/专业技术晋升一般与职务晋升一致原则。"
    (fun i =>
      let credit := FactStatus.all [i.passedNationalGaokao, i.fullTimeAssociateOrAbove,
        i.withinPrescribedProgramLength]
      let seniority := if credit = .established then .negated else .undetermined
      ⟨credit, seniority⟩)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 19) "1" "管理指挥人员、专业技术人员的消防救援衔晋升，一般与其职务等级晋升一致。") "第 1 款确立管理指挥与专业技术晋升同职务晋升一致原则。"])
    (externalFacts := ["消防员招生方式、全日制学历层次及规定学制核定状态；域外学习期间是否计工龄另依人事工龄规范核定。"])

/-- 第 19 条第 2 款全称双轨分离与适用域限定定理：
1. `countsAsWorkTimeForRank` 仅在三要件全成立时确立，任一要件否定时否定，其余保持未决；
2. `countsAsSeniority` 仅在三要件全成立时由本款明确排除为 `.negated`，在要件待核或明确域外时均为 `.undetermined`（永不为 `.established`，既不越域排除亦不推定应计）；
3. 显式核验三项齐、缺一待核、明确域外三种情形下的两个输出分量。 -/
theorem art19_college_time_counts_for_rank_never_seniority (i : Art19CollegeCreditInput) :
    ((art19CollegeStudyCreditModel.expected i).countsAsWorkTimeForRank = .established ↔
      i.passedNationalGaokao = .established ∧
      i.fullTimeAssociateOrAbove = .established ∧
      i.withinPrescribedProgramLength = .established) ∧
    ((art19CollegeStudyCreditModel.expected i).countsAsWorkTimeForRank = .negated ↔
      i.passedNationalGaokao = .negated ∨
      i.fullTimeAssociateOrAbove = .negated ∨
      i.withinPrescribedProgramLength = .negated) ∧
    ((art19CollegeStudyCreditModel.expected i).countsAsSeniority = .negated ↔
      i.passedNationalGaokao = .established ∧
      i.fullTimeAssociateOrAbove = .established ∧
      i.withinPrescribedProgramLength = .established) ∧
    ((art19CollegeStudyCreditModel.expected i).countsAsSeniority = .undetermined ↔
      ¬ (i.passedNationalGaokao = .established ∧
         i.fullTimeAssociateOrAbove = .established ∧
         i.withinPrescribedProgramLength = .established)) ∧
    (art19CollegeStudyCreditModel.expected i).countsAsSeniority ≠ .established ∧
    art19CollegeStudyCreditModel.expected ⟨.established, .established, .established⟩ =
      ⟨.established, .negated⟩ ∧
    art19CollegeStudyCreditModel.expected ⟨.established, .undetermined, .established⟩ =
      ⟨.undetermined, .undetermined⟩ ∧
    art19CollegeStudyCreditModel.expected ⟨.established, .negated, .established⟩ =
      ⟨.negated, .undetermined⟩ := by
  cases i with
  | mk g d p => cases g <;> cases d <;> cases p <;> decide

/-- 第 20 条：管理指挥、专业技术人员晋升批准权限（四级指挥员为最低衔，未列入晋升目标返回 `none`）。 -/
@[legal_model] def commanderPromotionAuthority (isForestFire : Bool) :
    CommanderRank → Option CommanderApprovalAuthority
  | .zongjian | .fuzongjian | .zhulizongjian => some .stateCouncilPremier
  | .gaojiZhihuizhang | .yijiZhihuizhang => some .emergencyMinistryHead
  | .erjiZhihuizhang =>
    some (if isForestFire then .forestFireCommandHead else .provincialConcurrenceThenCorpsHead)
  | .sanjiZhihuizhang | .yijiZhihuiyuan => some .corpsHeadDirect
  | .erjiZhihuiyuan | .sanjiZhihuiyuan => some .detachmentHead
  | .sijiZhihuiyuan => none

@[legal_model] def art20PromotionApprovalModel :
    LegalModel (Bool → CommanderRank → Option CommanderApprovalAuthority) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1" "管理指挥人员、专业技术人员消防救援衔晋升，按照下列规定的权限予以批准：\n（一）晋升为总监、副总监、助理总监，由国务院总理批准；\n（二）晋升为高级指挥长、一级指挥长，由国务院应急管理部门正职领导批准；\n（三）晋升为二级指挥长，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；\n（四）晋升为三级指挥长、一级指挥员，由总队级单位正职领导批准；\n（五）晋升为二级指挥员、三级指挥员，由支队级单位正职领导批准。")
    "晋升管理指挥/专业技术衔按五档分权：总监层归总理，高/一级指挥长归部正职，二级指挥长归省级同意后总队（或森林消防指挥机构正职），三级指挥长/一级指挥员归总队，二/三级指挥员归支队；四级指挥员为最低衔未列入。"
    "与第 16 条首次授予相比，二级指挥长至三级指挥员共五个衔级的审批主体整体下移一档。"
    commanderPromotionAuthority

/-- 第 20 条与第 16 条五衔分权偏移充要定理：
无论普通消防队伍还是森林消防队伍，首次授予权限与晋升权限不同的衔级恰好为
`二级指挥长`、`三级指挥长`、`一级指挥员`、`二级指挥员`、`三级指挥员` 五级，且四级指挥员无晋升权限项。 -/
theorem art20_vs_art16_five_ranks_shift (ff : Bool) (r : CommanderRank) :
    ((∃ a, art20PromotionApprovalModel.expected ff r = some a ∧
        a ≠ art16InitialApprovalModel.expected ff r) ↔
      r = .erjiZhihuizhang ∨ r = .sanjiZhihuizhang ∨ r = .yijiZhihuiyuan ∨
      r = .erjiZhihuiyuan ∨ r = .sanjiZhihuiyuan) ∧
    (art20PromotionApprovalModel.expected ff r = none ↔ r = .sijiZhihuiyuan) := by
  cases ff <;> cases r <;> decide

/-- 第 22 条：消防救援工作中做出重大贡献、德才表现突出的，可以提前晋升。 -/
@[legal_model] structure Art22MeritEarlyInput where
  majorContributionInFireRescue : FactStatus
  outstandingMoralAndAbility : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art22MeritEarlyModel : LegalModel (Art22MeritEarlyInput → FactStatus) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 22) "1" "消防救援人员在消防救援工作中做出重大贡献、德才表现突出的，其消防救援衔可以提前晋升。")
    "须同时具备在消防救援工作中做出重大贡献与德才表现突出两项实质前提，方具提前晋升裁量资格。"
    "两项以顿号并列为合取要件（区别于军官军衔条例第 21 条的作战/工作析取），且“可以”属裁量授权。"
    (fun i => i.majorContributionInFireRescue.and i.outstandingMoralAndAbility)
    (externalFacts := ["重大贡献与德才表现突出两项考核核定结果。"])

theorem art22_merit_requires_both (i : Art22MeritEarlyInput) :
    (art22MeritEarlyModel.expected i = .established ↔
      i.majorContributionInFireRescue = .established ∧
      i.outstandingMoralAndAbility = .established) ∧
    (art22MeritEarlyModel.expected i = .negated ↔
      i.majorContributionInFireRescue = .negated ∨
      i.outstandingMoralAndAbility = .negated) := by
  refine ⟨FactStatus.and_eq_established_iff _ _, ?_⟩
  cases i with
  | mk m o => cases m <;> cases o <;> decide

/-! ## 第六章 消防救援衔的保留、降级和取消（第23、24、26条；第25条保留既有模块不动） -/

/-- 第 23 条明列的五类离队/离职事由。 -/
@[legal_model, legal_non_action] inductive SeparationReason where
  /-- 退休（保留消防救援衔）。 -/
  | retirement
  /-- 按照国家规定退出消防救援队伍（不予保留）。 -/
  | statutoryExit
  /-- 调离（不予保留）。 -/
  | transferOut
  /-- 辞职（不予保留）。 -/
  | resignation
  /-- 被辞退（不予保留）。 -/
  | dismissal
  deriving DecidableEq, Repr

@[legal_model] def art23SeparationReasonsModel : LegalModel (List SeparationReason) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 23) "1" "消防救援人员退休后，其消防救援衔予以保留。")
    "第 23 条将退休与其他四类离队情形严格二分：退休保留消防救援衔，退出队伍、调离、辞职、被辞退均不予保留。"
    "退休后如犯罪，仍适用第 26 条取消消防救援衔。"
    [.retirement, .statutoryExit, .transferOut, .resignation, .dismissal]
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 23) "2" "消防救援人员按照国家规定退出消防救援队伍，或者调离、辞职、被辞退的，其消防救援衔不予保留。") "第 2 款列明四类不予保留的离队事由。"])

@[legal_model] def art23SeparationReasonMap : EnumerationMapping art23SeparationReasonsModel :=
  art23SeparationReasonsModel.mapAtoms
    [("退休", .retirement),
     ("按照国家规定退出消防救援队伍", .statutoryExit),
     ("调离", .transferOut),
     ("辞职", .resignation),
     ("被辞退", .dismissal)]

@[legal_model] def art23RetentionModel : LegalModel (Option SeparationReason → FactStatus) :=
  art23SeparationReasonsModel.withExpected
    (fun r? => match r? with
      | some .retirement => .established
      | some .statutoryExit | some .transferOut | some .resignation | some .dismissal => .negated
      | none => .undetermined)
    "仅退休后予以保留，其余四类离队事由均不予保留；离队事由未核定保持未决。"
    "本条未像海关关衔条例第 18 条明文写明退休不得佩带标志，佩带细则另见第 27 条国务院办法。"

theorem art23_only_retirement_retains (r : SeparationReason) :
    (art23RetentionModel.expected (some r) = .established ↔ r = .retirement) ∧
    art23RetentionModel.expected none = .undetermined := by
  cases r <;> decide

/-- 第 24 条不胜任调任下级职务的调衔输入（面向管理指挥人员一职一衔情形）。 -/
@[legal_model] structure Art24IncompetenceAdjustInput where
  reassignedForIncompetence : FactStatus
  isForestFire : Bool
  originalRank : CommanderRank
  newPost : CommanderPost
  deriving DecidableEq, Repr

/-- 第 24 条调衔输出：是否触发调衔、目标衔级及批准权限。 -/
@[legal_model] structure Art24IncompetenceAdjustResult where
  triggered : FactStatus
  targetRank : Option CommanderRank
  approvalAuthority : Option CommanderApprovalAuthority
  deriving DecidableEq, Repr

/-- 第 24 条内部共用计算：参数 `usePromotionTable` 区分“原衔级的批准权限”取第 16 条首次授予表还是第 20 条晋升表。 -/
@[legal_auxiliary "第24条原衔级批准权限双读共用的调衔计算"]
def computeArt24Fire (usePromotionTable : Bool) (i : Art24IncompetenceAdjustInput) :
    Art24IncompetenceAdjustResult :=
  let target := commanderPostRank i.newPost
  if commanderRankLevel target < commanderRankLevel i.originalRank then
    let auth :=
      if usePromotionTable then
        commanderPromotionAuthority i.isForestFire i.originalRank
      else
        some (commanderInitialAuthority i.isForestFire i.originalRank)
    match i.reassignedForIncompetence with
    | .established => ⟨.established, some target, auth⟩
    | .negated => ⟨.negated, none, none⟩
    | .undetermined => ⟨.undetermined, some target, auth⟩
  else
    ⟨.negated, none, none⟩

/-- 第 24 条读法甲（按第 16 条原衔级首次授予权限确定调整批准权限）。 -/
@[legal_model] def art24ByInitialAuthModel :
    LegalModel (Art24IncompetenceAdjustInput → Art24IncompetenceAdjustResult) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 24) "1" "消防救援人员因不胜任现任职务被调任下级职务的，其消防救援衔应当调整至相应衔级，调整的批准权限与原衔级的批准权限相同。")
    "因不胜任调任下级职务且新职对应衔严格低于原衔时，应调至新职对应衔；本读法将“原衔级的批准权限”指向第 16 条首次授予权限。"
    "对第 16 条与第 20 条权限不同的五级衔，本读法与按第 20 条晋升权限理解产生分歧，见下方双候选对照。"
    (computeArt24Fire false)
    (methods := [.literal, .systematic])
    (externalFacts := ["不胜任调任下级职务事实、队伍类别、原衔级与新职务。"])

/-- 第 24 条读法乙（按第 20 条原衔级晋升权限确定调整批准权限，适用于经晋升取得原衔者）。 -/
@[legal_model] def art24ByPromotionAuthModel :
    LegalModel (Art24IncompetenceAdjustInput → Art24IncompetenceAdjustResult) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 24) "1" "消防救援人员因不胜任现任职务被调任下级职务的，其消防救援衔应当调整至相应衔级，调整的批准权限与原衔级的批准权限相同。")
    "本读法针对经晋升取得原衔的人员，将“原衔级的批准权限”指向第 20 条晋升该原衔的批准权限。"
    "与消防员序列第 17/21/25 条所呈现的同类权限分歧完全同构。"
    (computeArt24Fire true)
    (methods := [.literal, .systematic])
    (externalFacts := ["不胜任调任下级职务事实、队伍类别、原衔级与新职务。"])

@[legal_auxiliary "第24条原衔级批准权限双读对照候选甲"]
def art24InitialAuthCandidate : Candidate Art24IncompetenceAdjustInput :=
  { id := "cn_04_068_art24_auth_by_art16"
    provisionId := "cn_04_068#24"
    methods := [.systematic]
    basis :=
      { kind := .statutoryText
        sourceTitle := "《中华人民共和国消防救援衔条例》第24条参照第16条首次授予权限"
        effectiveDate := some 20181027
        scopeNote := "统一按第 16 条确定原衔级批准权限。" }
    status := .unverified
    applies := fun _ => True
    holds := fun i => (art24ByInitialAuthModel.expected i).approvalAuthority = some .emergencyMinistryHead }

@[legal_auxiliary "第24条原衔级批准权限双读对照候选乙"]
def art24PromotionAuthCandidate : Candidate Art24IncompetenceAdjustInput :=
  { id := "cn_04_068_art24_auth_by_art20"
    provisionId := "cn_04_068#24"
    methods := [.literal, .systematic]
    basis :=
      { kind := .statutoryText
        sourceTitle := "《中华人民共和国消防救援衔条例》第24条参照第20条晋升权限"
        effectiveDate := some 20181027
        scopeNote := "对经晋升取得原衔者按第 20 条确定原衔级批准权限。" }
    status := .unverified
    applies := fun _ => True
    holds := fun i => (art24ByPromotionAuthModel.expected i).approvalAuthority = some .emergencyMinistryHead }

/-- 第 24 条全称三输出字段、未决保真与精确分歧域定理：
1) 对任意输入，两读法的 `triggered` 与 `targetRank` 恒相等；
2) 全称刻画两候选读法在“是否须报国务院应急管理部门正职领导批准”上分歧的精确充要域：
   当且仅当原衔为 `二级指挥长`、新职务对应衔严格低于二级指挥长且不胜任调任事由未否定；
3) 事由未决时严格保真 `.undetermined`。 -/
theorem art24_erji_zhihuizhang_authority_disagreement :
    DisagreeOn (fun _ : Art24IncompetenceAdjustInput => True)
      art24InitialAuthCandidate.holds
      art24PromotionAuthCandidate.holds ∧
    (∀ i : Art24IncompetenceAdjustInput,
      ((art24InitialAuthCandidate.holds i ∧ ¬ art24PromotionAuthCandidate.holds i) ∨
       (¬ art24InitialAuthCandidate.holds i ∧ art24PromotionAuthCandidate.holds i)) ↔
        (i.originalRank = .erjiZhihuizhang ∧
         commanderRankLevel (commanderPostRank i.newPost) < commanderRankLevel .erjiZhihuizhang ∧
         i.reassignedForIncompetence ≠ .negated)) ∧
    (∀ i : Art24IncompetenceAdjustInput,
      (art24ByInitialAuthModel.expected i).triggered = (art24ByPromotionAuthModel.expected i).triggered ∧
      (art24ByInitialAuthModel.expected i).targetRank = (art24ByPromotionAuthModel.expected i).targetRank) ∧
    art24ByInitialAuthModel.expected ⟨.undetermined, false, .erjiZhihuizhang, .detachmentDeputy⟩ =
      ⟨.undetermined, some .sanjiZhihuizhang, some .emergencyMinistryHead⟩ := by
  refine ⟨?_, ?_, ?_, rfl⟩
  · refine ⟨⟨.established, false, .erjiZhihuizhang, .detachmentDeputy⟩, trivial, Or.inl ?_⟩
    dsimp [art24InitialAuthCandidate, art24PromotionAuthCandidate]
    constructor <;> decide
  · intro ⟨r, ff, orig, np⟩
    dsimp [art24InitialAuthCandidate, art24PromotionAuthCandidate]
    cases r <;> cases ff <;> cases orig <;> cases np <;> decide
  · intro ⟨r, ff, orig, np⟩
    cases r <;> cases ff <;> cases orig <;> cases np <;> decide

/-- 第 26 条取消消防救援衔输入（区分在职与退休后犯罪，及开除处分与刑罚种类）。 -/
@[legal_model] structure Art26CancellationInput where
  isRetired : Bool
  dismissedByExpulsion : FactStatus
  /-- 退休分支须已合并核对犯罪事实和退休后发生这一要件。 -/
  committedCrime : FactStatus
  deprivedOfPoliticalRights : FactStatus
  /-- 依法判处有期徒刑以上刑罚（含任意期限有期徒刑、无期徒刑、死刑，不设 3 年门槛）。 -/
  fixedTermImprisonmentOrAbove : FactStatus
  deriving DecidableEq, Repr

/-- 第 26 条：受到开除处分的，以及因犯罪被依法判处剥夺政治权利或者有期徒刑以上刑罚的，其消防救援衔相应取消；退休后犯罪的同样适用。 -/
@[legal_model] def art26CancellationModel : LegalModel (Art26CancellationInput → FactStatus) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 26) "1" "消防救援人员受到开除处分的，以及因犯罪被依法判处剥夺政治权利或者有期徒刑以上刑罚的，其消防救援衔相应取消。")
    "在职人员因开除处分或犯罪被判剥夺政治权利/有期徒刑以上刑罚均触发取消；退休分支仅评价第二款转介的犯罪路径，要求退休后犯罪且符合同等刑罚门槛。"
    "注意此处为“有期徒刑以上刑罚”（任意有期徒刑即可触发），严于军官军衔条例第 28 条的“三年以上有期徒刑”。"
    (fun i =>
      let criminalTrigger := i.committedCrime.and (i.deprivedOfPoliticalRights.or i.fixedTermImprisonmentOrAbove)
      if i.isRetired then criminalTrigger
      else i.dismissedByExpulsion.or criminalTrigger)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 26) "2" "消防救援人员退休后犯罪的，适用前款规定。") "第 2 款将犯罪取消规则延伸适用于退休人员。"])
    (externalFacts := ["在职或退休身份、开除处分、犯罪与退休的先后、依法判处的刑罚及其与犯罪的对应关系。"])

/-- 第 26 条全称三态（成立、否定与未决保真）在职/退休取消定理。 -/
theorem art26_cancellation_active_and_retired (e c r imp : FactStatus) :
    (art26CancellationModel.expected ⟨false, e, c, r, imp⟩ = .established ↔
      e = .established ∨ (c = .established ∧ (r = .established ∨ imp = .established))) ∧
    (art26CancellationModel.expected ⟨true, e, c, r, imp⟩ = .established ↔
      c = .established ∧ (r = .established ∨ imp = .established)) ∧
    (art26CancellationModel.expected ⟨true, e, c, r, imp⟩ = .negated ↔
      c = .negated ∨ (r = .negated ∧ imp = .negated)) ∧
    art26CancellationModel.expected ⟨true, .negated, .established, .negated, .undetermined⟩ = .undetermined := by
  cases e <;> cases c <;> cases r <;> cases imp <;> decide

/-! ### 第23、26条 离队时的保留与退休后犯罪的转介

每行限同一次犯罪及其对应判项。比较的是犯罪发生与退休生效的顺序。
只有能确定同时才填 eq，同日而先后不明填 none。判项比较由外部核定。
判项归属未明时，相应的剥权事实填 undetermined，刑罚比较填 none。
-/
@[legal_model] structure RetirementCase where
  crime : FactStatus
  relativeToRetirement : Option Ordering
  rightsDeprivation : FactStatus
  relativeToFixedTerm : Option Ordering
  deriving DecidableEq, Repr

@[legal_model] def art26RetiredCaseModel : LegalModel (RetirementCase → FactStatus) :=
  art26CancellationModel.withExpected
    (fun c =>
      let afterRetirement : FactStatus := match c.relativeToRetirement with
        | some .gt => .established
        | some .eq | some .lt => .negated
        | none => .undetermined
      let imprisonment : FactStatus := match c.relativeToFixedTerm with
        | some .gt | some .eq => .established
        | some .lt => .negated
        | none => .undetermined
      art26CancellationModel.expected
        ⟨true, .undetermined, c.crime.and afterRetirement, c.rightsDeprivation, imprisonment⟩)
    "第26条第二款只转介退休后犯罪。对同一犯罪按第一款核对剥夺政治权利或有期徒刑以上的判项。"
    "有期徒刑本身计入。退休前犯罪不由本转介处理，判决先后不替代犯罪先后。"

theorem art26_retired_case_iff (c : RetirementCase) :
    (art26RetiredCaseModel.expected c = .established ↔
      c.crime = .established ∧ c.relativeToRetirement = some .gt ∧
        (c.rightsDeprivation = .established ∨ c.relativeToFixedTerm = some .eq ∨
          c.relativeToFixedTerm = some .gt)) ∧
    (art26RetiredCaseModel.expected c = .negated ↔
      c.crime = .negated ∨ c.relativeToRetirement = some .lt ∨
        c.relativeToRetirement = some .eq ∨
        (c.rightsDeprivation = .negated ∧ c.relativeToFixedTerm = some .lt)) := by
  rcases c with ⟨crime, _ | (_ | _ | _), rights, _ | (_ | _ | _)⟩ <;>
    simp [art26RetiredCaseModel, LegalModel.withExpected, art26CancellationModel,
      LegalModel.literal, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
      FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 完整性仅表示能否排除漏案。未核全时仍可凭已确认的一案确定转介。 -/
@[legal_model] def art26RetiredFileModel : LegalModel (Bool → List RetirementCase → FactStatus) :=
  art26RetiredCaseModel.withExpected
    (fun complete cases =>
      FactStatus.any ((if complete then .negated else .undetermined) ::
        cases.map art26RetiredCaseModel.expected))
    "第26条第二款按案适用第一款，任一案满足即触发。"
    "未查全时保留尚有其他案件的可能性。"

theorem art26_same_case_required (complete : Bool) (cs : List RetirementCase) :
    (art26RetiredFileModel.expected complete cs = .established ↔
      ∃ c ∈ cs, art26RetiredCaseModel.expected c = .established) ∧
    (art26RetiredFileModel.expected complete cs = .negated ↔
      complete = true ∧ ∀ c ∈ cs, art26RetiredCaseModel.expected c = .negated) ∧
    (art26RetiredFileModel.expected complete cs = .undetermined ↔
      (∀ c ∈ cs, art26RetiredCaseModel.expected c ≠ .established) ∧
        (complete = false ∨ ∃ c ∈ cs, art26RetiredCaseModel.expected c = .undetermined)) := by
  cases complete <;>
    simp [art26RetiredFileModel, LegalModel.withExpected, FactStatus.any_eq_established_iff,
      FactStatus.any_eq_negated_iff, FactStatus.any_eq_undetermined_iff, List.mem_map]

/-- 在卷宗任意位置加入退休前的案件，不改变第二款转介的三态结果。
案件是否查全保持不变，新增案件的判项任意。 -/
theorem art26_before_retirement_invariant (complete : Bool) (xs ys : List RetirementCase)
    (c : RetirementCase) (h : c.relativeToRetirement = some .lt) :
    art26RetiredFileModel.expected complete (xs ++ c :: ys) =
      art26RetiredFileModel.expected complete (xs ++ ys) := by
  have excluded := (art26_retired_case_iff c).2.mpr (Or.inr (Or.inl h))
  have same : FactStatus.any ((xs ++ c :: ys).map art26RetiredCaseModel.expected) =
      FactStatus.any ((xs ++ ys).map art26RetiredCaseModel.expected) := by
    induction xs with
    | nil => simp [FactStatus.any, excluded, FactStatus.negated_or]
    | cons x xs ih =>
      simp only [List.cons_append, List.map_cons, FactStatus.any, ih]
  exact congrArg (FactStatus.or (if complete then .negated else .undetermined)) same

@[legal_model] def continuingRetentionModel :
    LegalModel (Option SeparationReason → Bool → List RetirementCase → FactStatus) :=
  art23RetentionModel.withRelatedSources
    [(art26CancellationModel.reading.source, "第一款列明判项。"),
     (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 26) "2"
       "消防救援人员退休后犯罪的，适用前款规定。", "退休后犯罪转介第一款。")]
    (fun reason complete cs =>
      (art23RetentionModel.expected reason).and (art26RetiredFileModel.expected complete cs).not)
    "第23条保留的衔级在第26条第二款转介取消后不再保留。"
    "只评价该转介对离队保留的影响。离队原因待核时，案件按退休假设评价。"

theorem art23_continuing_retention_iff (r : Option SeparationReason) (b : Bool)
    (cs : List RetirementCase) :
    (continuingRetentionModel.expected r b cs = .established ↔
      r = some .retirement ∧ b = true ∧
        ∀ c ∈ cs, art26RetiredCaseModel.expected c = .negated) ∧
    (continuingRetentionModel.expected r b cs = .negated ↔
      (∃ reason, r = some reason ∧ reason ≠ .retirement) ∨
        ∃ c ∈ cs, art26RetiredCaseModel.expected c = .established) := by
  change (((art23RetentionModel.expected r).and
    (art26RetiredFileModel.expected b cs).not = .established ↔ _) ∧
    ((art23RetentionModel.expected r).and
    (art26RetiredFileModel.expected b cs).not = .negated ↔ _))
  rw [FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    (art26_same_case_required b cs).1, (art26_same_case_required b cs).2.1]
  rcases r with _ | (_ | _ | _ | _ | _) <;>
    simp [art23RetentionModel, LegalModel.withExpected]

example :
    let before : RetirementCase := ⟨.established, some .lt, .negated, some .eq⟩
    let later : RetirementCase := ⟨.established, some .gt, .negated, some .lt⟩
    let check := continuingRetentionModel.expected (some .retirement)
    check true [before, later] = .established ∧
    check false [before, later] = .undetermined ∧
    check true [{ before with relativeToRetirement := none }] = .undetermined ∧
    check true [{ before with relativeToRetirement := some .eq }] = .established ∧
    check true [{ later with relativeToFixedTerm := none }] = .undetermined ∧
    check true [{ later with rightsDeprivation := .undetermined }] = .undetermined ∧
    check true [{ later with crime := .undetermined, relativeToFixedTerm := some .eq }] = .undetermined ∧
    check false [later, { before with relativeToRetirement := some .gt }] = .negated ∧
    check false [{ later with rightsDeprivation := .established }] = .negated ∧
    continuingRetentionModel.expected (some .dismissal) false [] = .negated ∧
    check false [] = .undetermined ∧
    check true [] = .established ∧
    check true [{ later with rightsDeprivation := .undetermined, relativeToFixedTerm := none }] =
      .undetermined ∧
    continuingRetentionModel.expected none false [{ later with relativeToFixedTerm := some .gt }] =
      .negated ∧
    continuingRetentionModel.expected none true [] = .undetermined := by decide

/-! ## 第七章 附则（第27至28条） -/

/-- 第 27 条：消防救援衔标志式样和佩带办法，由国务院制定。 -/
@[legal_model] def art27InsigniaRulemakingModel : LegalModel (FactStatus → FactStatus) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 27) "1" "消防救援衔标志式样和佩带办法，由国务院制定。")
    "消防救援衔标志式样和佩带办法专属国务院制定（实务对应国务院令颁布的《消防救援衔标志式样和佩带办法》）。"
    "仅核验制定主体是否为国务院，不替代具体式样规范审查。"
    (fun enactedByStateCouncil => enactedByStateCouncil)
    (externalFacts := ["标志式样和佩带办法是否由国务院制定。"])

theorem art27_state_council_rulemaking_iff (f : FactStatus) :
    (art27InsigniaRulemakingModel.expected f = .established ↔ f = .established) ∧
    (art27InsigniaRulemakingModel.expected f = .negated ↔ f = .negated) ∧
    (art27InsigniaRulemakingModel.expected f = .undetermined ↔ f = .undetermined) :=
  ⟨Iff.rfl, Iff.rfl, Iff.rfl⟩

/-- 第 28 条：本条例自 2018 年 10 月 27 日起施行。 -/
@[legal_model] def art28EffectiveDateModel : LegalModel (Option Ymd → FactStatus) :=
  LegalModel.literal
    (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 28) "1" "本条例自2018年10月27日起施行。")
    "自 2018 年 10 月 27 日起生效；2018 年 10 月 26 日及之前否定，非法公历日期否定，日期未核定保持未决。"
    "精确使用 `TimePeriod.Ymd` 公历日期比较，区分 2018-10-26 通过日与 2018-10-27 施行日。"
    (fun d? => match d? with
      | none => .undetermined
      | some d =>
        if !d.valid then .negated
        else FactStatus.ofBool ((⟨2018, 10, 27⟩ : Ymd).le d))
    (externalFacts := ["待适用法律事实的公历发生日期。"])

/-- 第 28 条全称施行日三态边界定理：全称刻画任意 `Option Ymd` 的成立、否定与未决充要条件，并验证 2018-10-26/27 临界日。 -/
theorem art28_effective_date_boundary (d? : Option Ymd) :
    (art28EffectiveDateModel.expected d? = .established ↔
      ∃ d, d? = some d ∧ d.valid = true ∧ (⟨2018, 10, 27⟩ : Ymd).le d = true) ∧
    (art28EffectiveDateModel.expected d? = .negated ↔
      ∃ d, d? = some d ∧ (d.valid = false ∨ (⟨2018, 10, 27⟩ : Ymd).le d = false)) ∧
    (art28EffectiveDateModel.expected d? = .undetermined ↔ d? = none) ∧
    art28EffectiveDateModel.expected (some ⟨2018, 10, 26⟩) = .negated ∧
    art28EffectiveDateModel.expected (some ⟨2018, 10, 27⟩) = .established := by
  refine ⟨?_, ?_, ?_, rfl, rfl⟩
  · cases d? with
    | none => simp [art28EffectiveDateModel, LegalModel.literal]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨2018, 10, 27⟩ : Ymd).le d <;>
        simp [art28EffectiveDateModel, LegalModel.literal, hv, hle, FactStatus.ofBool]
  · cases d? with
    | none => simp [art28EffectiveDateModel, LegalModel.literal]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨2018, 10, 27⟩ : Ymd).le d <;>
        simp [art28EffectiveDateModel, LegalModel.literal, hv, hle, FactStatus.ofBool]
  · cases d? with
    | none => simp [art28EffectiveDateModel, LegalModel.literal]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨2018, 10, 27⟩ : Ymd).le d <;>
        simp [art28EffectiveDateModel, LegalModel.literal, hv, hle, FactStatus.ofBool]

/-! ## 逐条机器核验投影（第13至16、18至20、22至24、26至28条） -/

@[legal_model, legal_non_action] inductive LifecycleNormClause where
  | art13p1Basis
  | art14p1Intro
  | art14p1Item1AssocBachelorText
  | art14p1Item1Master
  | art14p1Item1Doctor
  | art14p1Item2
  | art14p1Item3
  | art15p1Intro
  | art15p1Item1
  | art15p1Item2
  | art15p1Item3
  | art16p1Intro
  | art16p1Item1
  | art16p1Item2
  | art16p1Item3
  | art16p1Item4
  | art18p1Step
  | art18p2Conduct
  | art18p3Training
  | art19p1Commander
  | art19p2Firefighter
  | art19p2CollegeCredit
  | art20p1Intro
  | art20p1Item1
  | art20p1Item2
  | art20p1Item3
  | art20p1Item4
  | art20p1Item5
  | art22p1Merit
  | art23p1Retain
  | art23p2NoRetain
  | art24p1Adjust
  | art24p1ApprovalAuthorityText
  | art26p1Cancel
  | art26p2RetiredCancel
  | art27p1Insignia
  | art28p1Effective
  deriving DecidableEq, Repr

@[legal_model] def art13p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 13) "1"
    "授予消防救援衔，以消防救援人员现任职务、德才表现、学历学位、任职时间和工作年限为依据。")
    "第十三条授衔五项法定依据逐条对照投影。"
    "仅核对第十三条。"
    [.art13p1Basis]

@[legal_model] def art13p1NormMapping : EnumerationMapping art13p1NormModel :=
  art13p1NormModel.mapSingleExplicit
    "授予消防救援衔，以消防救援人员现任职务、德才表现、学历学位、任职时间和工作年限为依据。"
    [.art13p1Basis]

@[norm_projection] def art13p1NormProjection : EnumerationProjection art13p1NormModel :=
  art13p1NormMapping.statement .procedure "授予消防救援衔的机关"
    (decode := art13p1NormMapping.decodeExact
      "以消防救援人员现任职务、德才表现、学历学位、任职时间和工作年限为依据授予消防救援衔"
      "授予消防救援衔，以消防救援人员现任职务、德才表现、学历学位、任职时间和工作年限为依据。")
    (prerequisites := ["授予消防救援衔"])

@[legal_model] def art14p1IntroModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 14) "1"
    "初任管理指挥人员、专业技术人员，按照下列规定首次授予消防救援衔：")
    "第十四条初任管理指挥人员、专业技术人员首次授衔统领句投影。"
    "仅核对第十四条统领句记录。"
    [.art14p1Intro]

@[legal_model] def art14p1IntroMapping : EnumerationMapping art14p1IntroModel :=
  art14p1IntroModel.mapSingleExplicit
    "初任管理指挥人员、专业技术人员，按照下列规定首次授予消防救援衔："
    [.art14p1Intro]

@[norm_projection] def art14p1IntroProjection : EnumerationProjection art14p1IntroModel :=
  art14p1IntroMapping.statement .procedure "初任管理指挥人员、专业技术人员"
    (decode := art14p1IntroMapping.decodeExact
      "按照学历、职务等级等规定首次授予相应消防救援衔"
      "初任管理指挥人员、专业技术人员，按照下列规定首次授予消防救援衔：")
    (prerequisites := ["初任管理指挥人员、专业技术人员"])

/-- 第十四条第一项第一分句（大专、本科学历）：上游结构化记录 `i_14[1]` 漏抽“、本科”，
仅保留逐字原文映射而不伪造遗漏本科的投影。 -/
@[legal_model] def art14p1Item1AssocBachelorTextModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 14) "1"
    "从普通高等学校毕业生中招录，取得大学专科、本科学历的，授予四级指挥员消防救援衔；")
    "第十四条第一项大专与本科学历初授四级指挥员的逐字原文映射。"
    "上游抽取记录 `i_14[1]` 在 `what` 与 `cond` 中遗漏“本科”，此处仅保留完整逐字原文映射，不构造失真投影。"
    [.art14p1Item1AssocBachelorText]

@[legal_model] def art14p1Item1AssocBachelorTextMapping :
    EnumerationMapping art14p1Item1AssocBachelorTextModel :=
  art14p1Item1AssocBachelorTextModel.mapSingleExplicit
    "从普通高等学校毕业生中招录，取得大学专科、本科学历的，授予四级指挥员消防救援衔；"
    [.art14p1Item1AssocBachelorText]

@[legal_model] def art14p1Item1MasterModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 14) "1"
    "取得硕士学位的研究生，授予三级指挥员消防救援衔；")
    "第十四条第一项硕士学位研究生初授三级指挥员逐条对照投影。"
    "仅核对第十四条第一项硕士分句。"
    [.art14p1Item1Master]

@[legal_model] def art14p1Item1MasterMapping : EnumerationMapping art14p1Item1MasterModel :=
  art14p1Item1MasterModel.mapSingleExplicit
    "取得硕士学位的研究生，授予三级指挥员消防救援衔；"
    [.art14p1Item1Master]

@[norm_projection] def art14p1Item1MasterProjection :
    EnumerationProjection art14p1Item1MasterModel :=
  art14p1Item1MasterMapping.statement .procedure
    "从普通高等学校毕业生中招录的初任管理指挥人员、专业技术人员"
    (decode := art14p1Item1MasterMapping.decodeExact
      "取得硕士学位的授予三级指挥员消防救援衔"
      "取得硕士学位的研究生，授予三级指挥员消防救援衔；")
    (prerequisites := ["从普通高等学校毕业生中招录", "取得硕士学位"])

@[legal_model] def art14p1Item1DoctorModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 14) "1"
    "取得博士学位的研究生，授予一级指挥员消防救援衔；")
    "第十四条第一项博士学位研究生初授一级指挥员逐条对照投影。"
    "仅核对第十四条第一项博士分句。"
    [.art14p1Item1Doctor]

@[legal_model] def art14p1Item1DoctorMapping : EnumerationMapping art14p1Item1DoctorModel :=
  art14p1Item1DoctorModel.mapSingleExplicit
    "取得博士学位的研究生，授予一级指挥员消防救援衔；"
    [.art14p1Item1Doctor]

@[norm_projection] def art14p1Item1DoctorProjection :
    EnumerationProjection art14p1Item1DoctorModel :=
  art14p1Item1DoctorMapping.statement .procedure
    "从普通高等学校毕业生中招录的初任管理指挥人员、专业技术人员"
    (decode := art14p1Item1DoctorMapping.decodeExact
      "取得博士学位的授予一级指挥员消防救援衔"
      "取得博士学位的研究生，授予一级指挥员消防救援衔；")
    (prerequisites := ["从普通高等学校毕业生中招录", "取得博士学位"])

@[legal_model] def art14p1Item2Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 14) "1"
    "从消防员选拔任命为管理指挥人员、专业技术人员的，按照所任命的职务等级授予相应的消防救援衔；")
    "第十四条第二项从消防员选拔任命按职务等级授衔逐条对照投影。"
    "仅核对第十四条第二项。"
    [.art14p1Item2]

@[legal_model] def art14p1Item2Mapping : EnumerationMapping art14p1Item2Model :=
  art14p1Item2Model.mapSingleExplicit
    "从消防员选拔任命为管理指挥人员、专业技术人员的，按照所任命的职务等级授予相应的消防救援衔；"
    [.art14p1Item2]

@[norm_projection] def art14p1Item2Projection : EnumerationProjection art14p1Item2Model :=
  art14p1Item2Mapping.statement .procedure "从消防员选拔任命为管理指挥人员、专业技术人员"
    (decode := art14p1Item2Mapping.decodeExact
      "按照所任命的职务等级授予相应的消防救援衔"
      "从消防员选拔任命为管理指挥人员、专业技术人员的，按照所任命的职务等级授予相应的消防救援衔；")
    (prerequisites := ["从消防员选拔任命为管理指挥人员、专业技术人员"])

@[legal_model] def art14p1Item3Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 14) "1"
    "从国家机关或者其他救援队伍调入的，或者从符合条件的社会人员中招录的，按照所任命的职务等级授予相应的消防救援衔。")
    "第十四条第三项调入或社会招录按职务等级授衔逐条对照投影。"
    "仅核对第十四条第三项。"
    [.art14p1Item3]

@[legal_model] def art14p1Item3Mapping : EnumerationMapping art14p1Item3Model :=
  art14p1Item3Model.mapSingleExplicit
    "从国家机关或者其他救援队伍调入的，或者从符合条件的社会人员中招录的，按照所任命的职务等级授予相应的消防救援衔。"
    [.art14p1Item3]

@[norm_projection] def art14p1Item3Projection : EnumerationProjection art14p1Item3Model :=
  art14p1Item3Mapping.statement .procedure
    "从国家机关或者其他救援队伍调入的，或者从符合条件的社会人员中招录的初任管理指挥人员、专业技术人员"
    (decode := art14p1Item3Mapping.decodeExact
      "按照所任命的职务等级授予相应的消防救援衔"
      "从国家机关或者其他救援队伍调入的，或者从符合条件的社会人员中招录的，按照所任命的职务等级授予相应的消防救援衔。")
    (prerequisites := ["从国家机关或者其他救援队伍调入", "或者从符合条件的社会人员中招录"])

@[legal_model] def art15p1IntroModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 15) "1"
    "初任消防员，按照下列规定首次授予消防救援衔：")
    "第十五条初任消防员首次授衔统领句投影。"
    "仅核对第十五条统领句记录。"
    [.art15p1Intro]

@[legal_model] def art15p1IntroMapping : EnumerationMapping art15p1IntroModel :=
  art15p1IntroModel.mapSingleExplicit "初任消防员，按照下列规定首次授予消防救援衔：" [.art15p1Intro]

@[norm_projection] def art15p1IntroProjection : EnumerationProjection art15p1IntroModel :=
  art15p1IntroMapping.statement .procedure "初任消防员"
    (decode := art15p1IntroMapping.decodeExact
      "按照来源不同首次授予相应消防救援衔"
      "初任消防员，按照下列规定首次授予消防救援衔：")
    (prerequisites := ["初任消防员"])

@[legal_model] def art15p1Item1Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 15) "1"
    "从高中毕业生、普通高等学校在校生或者毕业生中招录的，授予预备消防士；")
    "第十五条第一项普通招录初授预备消防士逐条对照投影。"
    "仅核对第十五条第一项。"
    [.art15p1Item1]

@[legal_model] def art15p1Item1Mapping : EnumerationMapping art15p1Item1Model :=
  art15p1Item1Model.mapSingleExplicit
    "从高中毕业生、普通高等学校在校生或者毕业生中招录的，授予预备消防士；"
    [.art15p1Item1]

@[norm_projection] def art15p1Item1Projection : EnumerationProjection art15p1Item1Model :=
  art15p1Item1Mapping.statement .procedure "从高中毕业生、普通高等学校在校生或者毕业生中招录的初任消防员"
    (decode := art15p1Item1Mapping.decodeExact
      "授予预备消防士消防救援衔"
      "从高中毕业生、普通高等学校在校生或者毕业生中招录的，授予预备消防士；")
    (prerequisites := ["从高中毕业生、普通高等学校在校生或者毕业生中招录"])

@[legal_model] def art15p1Item2Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 15) "1"
    "从退役士兵中招录的，其服役年限计入工作时间，按照本条例第十二条的规定，授予相应的消防救援衔；")
    "第十五条第二项退役士兵服役年限计入工作时间按第十二条授衔逐条对照投影。"
    "仅核对第十五条第二项。"
    [.art15p1Item2]

@[legal_model] def art15p1Item2Mapping : EnumerationMapping art15p1Item2Model :=
  art15p1Item2Model.mapSingleExplicit
    "从退役士兵中招录的，其服役年限计入工作时间，按照本条例第十二条的规定，授予相应的消防救援衔；"
    [.art15p1Item2]

@[norm_projection] def art15p1Item2Projection : EnumerationProjection art15p1Item2Model :=
  art15p1Item2Mapping.statement .procedure "从退役士兵中招录的初任消防员"
    (decode := art15p1Item2Mapping.decodeExact
      "服役年限计入工作时间，按照本条例第十二条规定授予相应消防救援衔"
      "从退役士兵中招录的，其服役年限计入工作时间，按照本条例第十二条的规定，授予相应的消防救援衔；")
    (prerequisites := ["从退役士兵中招录"])

@[legal_model] def art15p1Item3Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 15) "1"
    "从其他救援队伍或者具备专业技能的社会人员中招录的，根据其从事相关专业工作时间，比照国家综合性消防救援队伍中同等条件人员，授予相应的消防救援衔。")
    "第十五条第三项其他救援队伍或专业技能社会人员比照授衔逐条对照投影。"
    "仅核对第十五条第三项。"
    [.art15p1Item3]

@[legal_model] def art15p1Item3Mapping : EnumerationMapping art15p1Item3Model :=
  art15p1Item3Model.mapSingleExplicit
    "从其他救援队伍或者具备专业技能的社会人员中招录的，根据其从事相关专业工作时间，比照国家综合性消防救援队伍中同等条件人员，授予相应的消防救援衔。"
    [.art15p1Item3]

@[norm_projection] def art15p1Item3Projection : EnumerationProjection art15p1Item3Model :=
  art15p1Item3Mapping.statement .procedure "从其他救援队伍或者具备专业技能的社会人员中招录的初任消防员"
    (decode := art15p1Item3Mapping.decodeExact
      "根据从事相关专业工作时间，比照国家综合性消防救援队伍中同等条件人员授予相应消防救援衔"
      "从其他救援队伍或者具备专业技能的社会人员中招录的，根据其从事相关专业工作时间，比照国家综合性消防救援队伍中同等条件人员，授予相应的消防救援衔。")
    (prerequisites := ["从其他救援队伍或者具备专业技能的社会人员中招录"])

@[legal_model] def art16p1IntroModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 16) "1"
    "首次授予管理指挥人员、专业技术人员消防救援衔，按照下列规定的权限予以批准：")
    "第十六条首次授予管理指挥与专业技术衔批准权限统领句投影。"
    "仅核对第十六条统领句记录。"
    [.art16p1Intro]

@[legal_model] def art16p1IntroMapping : EnumerationMapping art16p1IntroModel :=
  art16p1IntroModel.mapSingleExplicit
    "首次授予管理指挥人员、专业技术人员消防救援衔，按照下列规定的权限予以批准："
    [.art16p1Intro]

@[norm_projection] def art16p1IntroProjection : EnumerationProjection art16p1IntroModel :=
  art16p1IntroMapping.statement .procedure "首次授予管理指挥人员、专业技术人员消防救援衔的批准机关"
    (decode := art16p1IntroMapping.decodeExact
      "按照规定的权限批准首次授予消防救援衔"
      "首次授予管理指挥人员、专业技术人员消防救援衔，按照下列规定的权限予以批准：")
    (prerequisites := ["首次授予管理指挥人员、专业技术人员消防救援衔"])

@[legal_model] def art16p1Item1Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 16) "1"
    "授予总监、副总监、助理总监，由国务院总理批准；")
    "第十六条第一项首次授予总监层由国务院总理批准逐条对照投影。"
    "仅核对第十六条第一项。"
    [.art16p1Item1]

@[legal_model] def art16p1Item1Mapping : EnumerationMapping art16p1Item1Model :=
  art16p1Item1Model.mapSingleExplicit
    "授予总监、副总监、助理总监，由国务院总理批准；"
    [.art16p1Item1]

@[norm_projection] def art16p1Item1Projection : EnumerationProjection art16p1Item1Model :=
  art16p1Item1Mapping.statement .authority "国务院总理"
    (decode := art16p1Item1Mapping.decodeExact
      "批准授予总监、副总监、助理总监消防救援衔"
      "授予总监、副总监、助理总监，由国务院总理批准；")
    (prerequisites := ["首次授予管理指挥人员、专业技术人员消防救援衔"])

@[legal_model] def art16p1Item2Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 16) "1"
    "授予高级指挥长、一级指挥长、二级指挥长，由国务院应急管理部门正职领导批准；")
    "第十六条第二项首次授予高级至二级指挥长由国务院应急管理部门正职领导批准逐条对照投影。"
    "仅核对第十六条第二项。"
    [.art16p1Item2]

@[legal_model] def art16p1Item2Mapping : EnumerationMapping art16p1Item2Model :=
  art16p1Item2Model.mapSingleExplicit
    "授予高级指挥长、一级指挥长、二级指挥长，由国务院应急管理部门正职领导批准；"
    [.art16p1Item2]

@[norm_projection] def art16p1Item2Projection : EnumerationProjection art16p1Item2Model :=
  art16p1Item2Mapping.statement .authority "国务院应急管理部门正职领导"
    (decode := art16p1Item2Mapping.decodeExact
      "批准授予高级指挥长、一级指挥长、二级指挥长消防救援衔"
      "授予高级指挥长、一级指挥长、二级指挥长，由国务院应急管理部门正职领导批准；")
    (prerequisites := ["首次授予管理指挥人员、专业技术人员消防救援衔"])

@[legal_model] def art16p1Item3Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 16) "1"
    "授予三级指挥长、一级指挥员，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；")
    "第十六条第三项首次授予三级指挥长、一级指挥员批准权限及森林消防分流逐条对照投影。"
    "仅核对第十六条第三项。"
    [.art16p1Item3]

@[legal_model] def art16p1Item3Mapping : EnumerationMapping art16p1Item3Model :=
  art16p1Item3Model.mapSingleExplicit
    "授予三级指挥长、一级指挥员，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；"
    [.art16p1Item3]

@[norm_projection] def art16p1Item3Projection : EnumerationProjection art16p1Item3Model :=
  art16p1Item3Mapping.statement .authority "总队级单位正职领导"
    (decode := art16p1Item3Mapping.decodeExact
      "报省、自治区、直辖市人民政府应急管理部门同意后批准授予三级指挥长、一级指挥员消防救援衔"
      "授予三级指挥长、一级指挥员，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；")
    (prerequisites := ["首次授予管理指挥人员、专业技术人员消防救援衔",
      "报省、自治区、直辖市人民政府应急管理部门同意"])
    (exceptions := ["森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准"])

@[legal_model] def art16p1Item4Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 16) "1"
    "授予二级指挥员、三级指挥员、四级指挥员，由总队级单位正职领导批准。")
    "第十六条第四项首次授予二至四级指挥员由总队级单位正职领导批准逐条对照投影。"
    "仅核对第十六条第四项。"
    [.art16p1Item4]

@[legal_model] def art16p1Item4Mapping : EnumerationMapping art16p1Item4Model :=
  art16p1Item4Model.mapSingleExplicit
    "授予二级指挥员、三级指挥员、四级指挥员，由总队级单位正职领导批准。"
    [.art16p1Item4]

@[norm_projection] def art16p1Item4Projection : EnumerationProjection art16p1Item4Model :=
  art16p1Item4Mapping.statement .authority "总队级单位正职领导"
    (decode := art16p1Item4Mapping.decodeExact
      "批准授予二级指挥员、三级指挥员、四级指挥员消防救援衔"
      "授予二级指挥员、三级指挥员、四级指挥员，由总队级单位正职领导批准。")
    (prerequisites := ["首次授予管理指挥人员、专业技术人员消防救援衔"])

@[legal_model] def art18p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 18) "1"
    "消防救援衔一般根据职务等级调整情况或者工作年限逐级晋升。")
    "第十八条第一款逐级晋升原则逐条对照投影。"
    "仅核对第十八条第一款。"
    [.art18p1Step]

@[legal_model] def art18p1NormMapping : EnumerationMapping art18p1NormModel :=
  art18p1NormModel.mapSingleExplicit
    "消防救援衔一般根据职务等级调整情况或者工作年限逐级晋升。"
    [.art18p1Step]

@[norm_projection] def art18p1NormProjection : EnumerationProjection art18p1NormModel :=
  art18p1NormMapping.statement .procedure "消防救援人员"
    (decode := art18p1NormMapping.decodeExact
      "消防救援衔一般根据职务等级调整情况或者工作年限逐级晋升"
      "消防救援衔一般根据职务等级调整情况或者工作年限逐级晋升。")
    (prerequisites := ["消防救援衔晋升"])

@[legal_model] def art18p2NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 18) "2"
    "消防救援人员晋升上一级消防救援衔，应当胜任本职工作，遵纪守法，廉洁奉公，作风正派。")
    "第十八条第二款晋升四项品行与胜任义务逐条对照投影。"
    "仅核对第十八条第二款。"
    [.art18p2Conduct]

@[legal_model] def art18p2NormMapping : EnumerationMapping art18p2NormModel :=
  art18p2NormModel.mapSingleExplicit
    "消防救援人员晋升上一级消防救援衔，应当胜任本职工作，遵纪守法，廉洁奉公，作风正派。"
    [.art18p2Conduct]

@[norm_projection] def art18p2NormProjection : EnumerationProjection art18p2NormModel :=
  art18p2NormMapping.statement .duty "消防救援人员"
    (decode := art18p2NormMapping.decodeExact
      "晋升上一级消防救援衔应当胜任本职工作，遵纪守法，廉洁奉公，作风正派"
      "消防救援人员晋升上一级消防救援衔，应当胜任本职工作，遵纪守法，廉洁奉公，作风正派。")
    (prerequisites := ["晋升上一级消防救援衔"])

@[legal_model] def art18p3NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 18) "3"
    "消防救援人员经培训合格后，方可晋升上一级消防救援衔。")
    "第十八条第三款培训合格前置程序逐条对照投影。"
    "仅核对第十八条第三款。"
    [.art18p3Training]

@[legal_model] def art18p3NormMapping : EnumerationMapping art18p3NormModel :=
  art18p3NormModel.mapSingleExplicit
    "消防救援人员经培训合格后，方可晋升上一级消防救援衔。"
    [.art18p3Training]

@[norm_projection] def art18p3NormProjection : EnumerationProjection art18p3NormModel :=
  art18p3NormMapping.statement .procedure "消防救援人员"
    (decode := art18p3NormMapping.decodeExact
      "经培训合格后方可晋升上一级消防救援衔"
      "消防救援人员经培训合格后，方可晋升上一级消防救援衔。")
    (prerequisites := ["晋升上一级消防救援衔"])

@[legal_model] def art19p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 19) "1"
    "管理指挥人员、专业技术人员的消防救援衔晋升，一般与其职务等级晋升一致。")
    "第十九条第一款管理指挥与专业技术人员晋升与职务晋升一致原则逐条对照投影。"
    "仅核对第十九条第一款。"
    [.art19p1Commander]

@[legal_model] def art19p1NormMapping : EnumerationMapping art19p1NormModel :=
  art19p1NormModel.mapSingleExplicit
    "管理指挥人员、专业技术人员的消防救援衔晋升，一般与其职务等级晋升一致。"
    [.art19p1Commander]

@[norm_projection] def art19p1NormProjection : EnumerationProjection art19p1NormModel :=
  art19p1NormMapping.statement .procedure "管理指挥人员、专业技术人员"
    (decode := art19p1NormMapping.decodeExact
      "消防救援衔晋升一般与其职务等级晋升一致"
      "管理指挥人员、专业技术人员的消防救援衔晋升，一般与其职务等级晋升一致。")
    (prerequisites := ["消防救援衔晋升"])

@[legal_model] def art19p2FirefighterModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 19) "2"
    "消防员的消防救援衔晋升，按照本条例第十二条的规定执行。")
    "第十九条第二款第一句消防员晋升按第十二条执行逐条对照投影。"
    "仅核对第十九条第二款第一句。"
    [.art19p2Firefighter]

@[legal_model] def art19p2FirefighterMapping : EnumerationMapping art19p2FirefighterModel :=
  art19p2FirefighterModel.mapSingleExplicit
    "消防员的消防救援衔晋升，按照本条例第十二条的规定执行。"
    [.art19p2Firefighter]

@[norm_projection] def art19p2FirefighterProjection :
    EnumerationProjection art19p2FirefighterModel :=
  art19p2FirefighterMapping.statement .procedure "消防员"
    (decode := art19p2FirefighterMapping.decodeExact
      "消防救援衔晋升按照本条例第十二条规定执行"
      "消防员的消防救援衔晋升，按照本条例第十二条的规定执行。")
    (prerequisites := ["消防员消防救援衔晋升"])

@[legal_model] def art19p2CollegeCreditModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 19) "2"
    "通过全国普通高等学校招生统一考试、取得全日制大学专科以上学历的消防员晋升消防救援衔，其按照规定学制在普通高等学校学习的时间视同工作时间，但不计入工龄。")
    "第十九条第二款第二句消防员高校规定学制学习时间视同工作时间但不计入工龄逐条对照投影。"
    "仅核对第十九条第二款第二句。"
    [.art19p2CollegeCredit]

@[legal_model] def art19p2CollegeCreditMapping : EnumerationMapping art19p2CollegeCreditModel :=
  art19p2CollegeCreditModel.mapSingleExplicit
    "通过全国普通高等学校招生统一考试、取得全日制大学专科以上学历的消防员晋升消防救援衔，其按照规定学制在普通高等学校学习的时间视同工作时间，但不计入工龄。"
    [.art19p2CollegeCredit]

@[norm_projection] def art19p2CollegeCreditProjection :
    EnumerationProjection art19p2CollegeCreditModel :=
  art19p2CollegeCreditMapping.statement .procedure
    "通过全国普通高等学校招生统一考试、取得全日制大学专科以上学历的消防员"
    (decode := art19p2CollegeCreditMapping.decodeExact
      "按照规定学制在普通高等学校学习的时间视同工作时间，但不计入工龄"
      "通过全国普通高等学校招生统一考试、取得全日制大学专科以上学历的消防员晋升消防救援衔，其按照规定学制在普通高等学校学习的时间视同工作时间，但不计入工龄。")
    (prerequisites := ["通过全国普通高等学校招生统一考试", "取得全日制大学专科以上学历", "消防救援衔晋升"])

@[legal_model] def art20p1IntroModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1"
    "管理指挥人员、专业技术人员消防救援衔晋升，按照下列规定的权限予以批准：")
    "第二十条管理指挥与专业技术衔晋升批准权限统领句投影。"
    "仅核对第二十条统领句记录。"
    [.art20p1Intro]

@[legal_model] def art20p1IntroMapping : EnumerationMapping art20p1IntroModel :=
  art20p1IntroModel.mapSingleExplicit
    "管理指挥人员、专业技术人员消防救援衔晋升，按照下列规定的权限予以批准："
    [.art20p1Intro]

@[norm_projection] def art20p1IntroProjection : EnumerationProjection art20p1IntroModel :=
  art20p1IntroMapping.statement .procedure "管理指挥人员、专业技术人员消防救援衔晋升的批准机关"
    (decode := art20p1IntroMapping.decodeExact
      "按照规定的权限批准消防救援衔晋升"
      "管理指挥人员、专业技术人员消防救援衔晋升，按照下列规定的权限予以批准：")
    (prerequisites := ["管理指挥人员、专业技术人员消防救援衔晋升"])

@[legal_model] def art20p1Item1Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1"
    "晋升为总监、副总监、助理总监，由国务院总理批准；")
    "第二十条第一项晋升总监层由国务院总理批准逐条对照投影。"
    "仅核对第二十条第一项。"
    [.art20p1Item1]

@[legal_model] def art20p1Item1Mapping : EnumerationMapping art20p1Item1Model :=
  art20p1Item1Model.mapSingleExplicit
    "晋升为总监、副总监、助理总监，由国务院总理批准；"
    [.art20p1Item1]

@[norm_projection] def art20p1Item1Projection : EnumerationProjection art20p1Item1Model :=
  art20p1Item1Mapping.statement .authority "国务院总理"
    (decode := art20p1Item1Mapping.decodeExact
      "批准晋升为总监、副总监、助理总监消防救援衔"
      "晋升为总监、副总监、助理总监，由国务院总理批准；")
    (prerequisites := ["管理指挥人员、专业技术人员消防救援衔晋升"])

@[legal_model] def art20p1Item2Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1"
    "晋升为高级指挥长、一级指挥长，由国务院应急管理部门正职领导批准；")
    "第二十条第二项晋升高级、一级指挥长由国务院应急管理部门正职领导批准逐条对照投影。"
    "仅核对第二十条第二项。"
    [.art20p1Item2]

@[legal_model] def art20p1Item2Mapping : EnumerationMapping art20p1Item2Model :=
  art20p1Item2Model.mapSingleExplicit
    "晋升为高级指挥长、一级指挥长，由国务院应急管理部门正职领导批准；"
    [.art20p1Item2]

@[norm_projection] def art20p1Item2Projection : EnumerationProjection art20p1Item2Model :=
  art20p1Item2Mapping.statement .authority "国务院应急管理部门正职领导"
    (decode := art20p1Item2Mapping.decodeExact
      "批准晋升为高级指挥长、一级指挥长消防救援衔"
      "晋升为高级指挥长、一级指挥长，由国务院应急管理部门正职领导批准；")
    (prerequisites := ["管理指挥人员、专业技术人员消防救援衔晋升"])

@[legal_model] def art20p1Item3Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1"
    "晋升为二级指挥长，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；")
    "第二十条第三项晋升二级指挥长批准权限及森林消防分流逐条对照投影。"
    "仅核对第二十条第三项。"
    [.art20p1Item3]

@[legal_model] def art20p1Item3Mapping : EnumerationMapping art20p1Item3Model :=
  art20p1Item3Model.mapSingleExplicit
    "晋升为二级指挥长，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；"
    [.art20p1Item3]

@[norm_projection] def art20p1Item3Projection : EnumerationProjection art20p1Item3Model :=
  art20p1Item3Mapping.statement .authority "总队级单位正职领导"
    (decode := art20p1Item3Mapping.decodeExact
      "报省、自治区、直辖市人民政府应急管理部门同意后批准晋升为二级指挥长消防救援衔"
      "晋升为二级指挥长，报省、自治区、直辖市人民政府应急管理部门同意后由总队级单位正职领导批准，其中森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准；")
    (prerequisites := ["管理指挥人员、专业技术人员消防救援衔晋升",
      "报省、自治区、直辖市人民政府应急管理部门同意"])
    (exceptions := ["森林消防队伍人员由国务院应急管理部门森林消防队伍领导指挥机构正职领导批准"])

@[legal_model] def art20p1Item4Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1"
    "晋升为三级指挥长、一级指挥员，由总队级单位正职领导批准；")
    "第二十条第四项晋升三级指挥长、一级指挥员由总队级单位正职领导批准逐条对照投影。"
    "仅核对第二十条第四项。"
    [.art20p1Item4]

@[legal_model] def art20p1Item4Mapping : EnumerationMapping art20p1Item4Model :=
  art20p1Item4Model.mapSingleExplicit
    "晋升为三级指挥长、一级指挥员，由总队级单位正职领导批准；"
    [.art20p1Item4]

@[norm_projection] def art20p1Item4Projection : EnumerationProjection art20p1Item4Model :=
  art20p1Item4Mapping.statement .authority "总队级单位正职领导"
    (decode := art20p1Item4Mapping.decodeExact
      "批准晋升为三级指挥长、一级指挥员消防救援衔"
      "晋升为三级指挥长、一级指挥员，由总队级单位正职领导批准；")
    (prerequisites := ["管理指挥人员、专业技术人员消防救援衔晋升"])

@[legal_model] def art20p1Item5Model : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 20) "1"
    "晋升为二级指挥员、三级指挥员，由支队级单位正职领导批准。")
    "第二十条第五项晋升二、三级指挥员由支队级单位正职领导批准逐条对照投影。"
    "仅核对第二十条第五项。"
    [.art20p1Item5]

@[legal_model] def art20p1Item5Mapping : EnumerationMapping art20p1Item5Model :=
  art20p1Item5Model.mapSingleExplicit
    "晋升为二级指挥员、三级指挥员，由支队级单位正职领导批准。"
    [.art20p1Item5]

@[norm_projection] def art20p1Item5Projection : EnumerationProjection art20p1Item5Model :=
  art20p1Item5Mapping.statement .authority "支队级单位正职领导"
    (decode := art20p1Item5Mapping.decodeExact
      "批准晋升为二级指挥员、三级指挥员消防救援衔"
      "晋升为二级指挥员、三级指挥员，由支队级单位正职领导批准。")
    (prerequisites := ["管理指挥人员、专业技术人员消防救援衔晋升"])

@[legal_model] def art22p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 22) "1"
    "消防救援人员在消防救援工作中做出重大贡献、德才表现突出的，其消防救援衔可以提前晋升。")
    "第二十二条重大贡献与德才表现突出提前晋升许可逐条对照投影。"
    "仅核对第二十二条。"
    [.art22p1Merit]

@[legal_model] def art22p1NormMapping : EnumerationMapping art22p1NormModel :=
  art22p1NormModel.mapSingleExplicit
    "消防救援人员在消防救援工作中做出重大贡献、德才表现突出的，其消防救援衔可以提前晋升。"
    [.art22p1Merit]

@[norm_projection] def art22p1NormProjection : EnumerationProjection art22p1NormModel :=
  art22p1NormMapping.statement .permission "消防救援人员"
    (decode := art22p1NormMapping.decodeExact
      "消防救援衔可以提前晋升"
      "消防救援人员在消防救援工作中做出重大贡献、德才表现突出的，其消防救援衔可以提前晋升。")
    (prerequisites := ["在消防救援工作中做出重大贡献、德才表现突出"])

@[legal_model] def art23p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 23) "1"
    "消防救援人员退休后，其消防救援衔予以保留。")
    "第二十三条第一款退休保留消防救援衔逐条对照投影。"
    "仅核对第二十三条第一款。"
    [.art23p1Retain]

@[legal_model] def art23p1NormMapping : EnumerationMapping art23p1NormModel :=
  art23p1NormModel.mapSingleExplicit
    "消防救援人员退休后，其消防救援衔予以保留。"
    [.art23p1Retain]

@[norm_projection] def art23p1NormProjection : EnumerationProjection art23p1NormModel :=
  art23p1NormMapping.statement .effect "退休的消防救援人员"
    (decode := art23p1NormMapping.decodeExact
      "消防救援衔予以保留"
      "消防救援人员退休后，其消防救援衔予以保留。")
    (prerequisites := ["消防救援人员退休"])

@[legal_model] def art23p2NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 23) "2"
    "消防救援人员按照国家规定退出消防救援队伍，或者调离、辞职、被辞退的，其消防救援衔不予保留。")
    "第二十三条第二款退出、调离、辞职、被辞退不予保留逐条对照投影。"
    "仅核对第二十三条第二款。"
    [.art23p2NoRetain]

@[legal_model] def art23p2NormMapping : EnumerationMapping art23p2NormModel :=
  art23p2NormModel.mapSingleExplicit
    "消防救援人员按照国家规定退出消防救援队伍，或者调离、辞职、被辞退的，其消防救援衔不予保留。"
    [.art23p2NoRetain]

@[norm_projection] def art23p2NormProjection : EnumerationProjection art23p2NormModel :=
  art23p2NormMapping.statement .effect "退出消防救援队伍、调离、辞职、被辞退的消防救援人员"
    (decode := art23p2NormMapping.decodeExact
      "消防救援衔不予保留"
      "消防救援人员按照国家规定退出消防救援队伍，或者调离、辞职、被辞退的，其消防救援衔不予保留。")
    (prerequisites := ["按照国家规定退出消防救援队伍", "或者调离、辞职、被辞退"])

@[legal_model] def art24p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 24) "1"
    "消防救援人员因不胜任现任职务被调任下级职务的，其消防救援衔应当调整至相应衔级，调整的批准权限与原衔级的批准权限相同。")
    "第二十四条不胜任调任下级职务调衔义务逐条对照投影。"
    "仅核对上游结构化字段已抽取的调衔义务分句；上游遗漏的后段批准权限短语另由下方未投影映射保留，以保持抽取缺口可见。"
    [.art24p1Adjust]

@[legal_model] def art24p1NormMapping : EnumerationMapping art24p1NormModel :=
  art24p1NormModel.mapSingleExplicit
    "消防救援人员因不胜任现任职务被调任下级职务的，其消防救援衔应当调整至相应衔级"
    [.art24p1Adjust]

@[norm_projection] def art24p1NormProjection : EnumerationProjection art24p1NormModel :=
  art24p1NormMapping.statement .duty "因不胜任现任职务被调任下级职务的消防救援人员"
    (decode := art24p1NormMapping.decodeExact
      "消防救援衔应当调整至相应衔级"
      "消防救援人员因不胜任现任职务被调任下级职务的，其消防救援衔应当调整至相应衔级")
    (prerequisites := ["因不胜任现任职务被调任下级职务"])

@[legal_model] def art24p1ApprovalAuthorityTextModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 24) "1"
    "消防救援人员因不胜任现任职务被调任下级职务的，其消防救援衔应当调整至相应衔级，调整的批准权限与原衔级的批准权限相同。")
    "第二十四条后段“调整的批准权限与原衔级的批准权限相同”的未投影逐字原文映射。"
    "上游抽取记录 `i_28[0]` 在结构化字段中遗漏该批准权限分句，此处保留未投影原文映射以防掩盖上游漏抽。"
    [.art24p1ApprovalAuthorityText]

@[legal_model] def art24p1ApprovalAuthorityTextMapping :
    EnumerationMapping art24p1ApprovalAuthorityTextModel :=
  art24p1ApprovalAuthorityTextModel.mapSingleExplicit
    "调整的批准权限与原衔级的批准权限相同"
    [.art24p1ApprovalAuthorityText]

@[legal_model] def art26p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 26) "1"
    "消防救援人员受到开除处分的，以及因犯罪被依法判处剥夺政治权利或者有期徒刑以上刑罚的，其消防救援衔相应取消。")
    "第二十六条第一款开除与犯罪取消消防救援衔逐条对照投影。"
    "仅核对第二十六条第一款。"
    [.art26p1Cancel]

@[legal_model] def art26p1NormMapping : EnumerationMapping art26p1NormModel :=
  art26p1NormModel.mapSingleExplicit
    "消防救援人员受到开除处分的，以及因犯罪被依法判处剥夺政治权利或者有期徒刑以上刑罚的，其消防救援衔相应取消。"
    [.art26p1Cancel]

@[norm_projection] def art26p1NormProjection : EnumerationProjection art26p1NormModel :=
  art26p1NormMapping.statement .effect "消防救援人员"
    (decode := art26p1NormMapping.decodeExact
      "其消防救援衔相应取消"
      "消防救援人员受到开除处分的，以及因犯罪被依法判处剥夺政治权利或者有期徒刑以上刑罚的，其消防救援衔相应取消。")
    (prerequisites := ["受到开除处分", "因犯罪被依法判处剥夺政治权利或者有期徒刑以上刑罚"])

@[legal_model] def art26p2NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 26) "2"
    "消防救援人员退休后犯罪的，适用前款规定。")
    "第二十六条第二款退休后犯罪适用前款取消规则逐条对照投影。"
    "仅核对第二十六条第二款。"
    [.art26p2RetiredCancel]

@[legal_model] def art26p2NormMapping : EnumerationMapping art26p2NormModel :=
  art26p2NormModel.mapSingleExplicit
    "消防救援人员退休后犯罪的，适用前款规定。"
    [.art26p2RetiredCancel]

@[norm_projection] def art26p2NormProjection : EnumerationProjection art26p2NormModel :=
  art26p2NormMapping.statement .effect "退休后犯罪的消防救援人员"
    (decode := art26p2NormMapping.decodeExact
      "适用前款规定（取消消防救援衔）"
      "消防救援人员退休后犯罪的，适用前款规定。")
    (prerequisites := ["退休后犯罪"])

@[legal_model] def art27p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 27) "1"
    "消防救援衔标志式样和佩带办法，由国务院制定。")
    "第二十七条国务院制定标志式样和佩带办法逐条对照投影。"
    "仅核对第二十七条。"
    [.art27p1Insignia]

@[legal_model] def art27p1NormMapping : EnumerationMapping art27p1NormModel :=
  art27p1NormModel.mapSingleExplicit
    "消防救援衔标志式样和佩带办法，由国务院制定。"
    [.art27p1Insignia]

@[norm_projection] def art27p1NormProjection : EnumerationProjection art27p1NormModel :=
  art27p1NormMapping.statement .authority "国务院"
    (decode := art27p1NormMapping.decodeExact
      "制定消防救援衔标志式样和佩带办法"
      "消防救援衔标志式样和佩带办法，由国务院制定。")

@[legal_model] def art28p1NormModel : LegalModel (List LifecycleNormClause) :=
  LegalModel.literal (SourceText.inEdition ⟨"cn_04_068", "2018-10-26"⟩ (.ordinary 28) "1"
    "本条例自2018年10月27日起施行。")
    "第二十八条施行日期逐条对照投影。"
    "仅核对第二十八条。"
    [.art28p1Effective]

@[legal_model] def art28p1NormMapping : EnumerationMapping art28p1NormModel :=
  art28p1NormModel.mapSingleExplicit
    "本条例自2018年10月27日起施行。"
    [.art28p1Effective]

@[norm_projection] def art28p1NormProjection : EnumerationProjection art28p1NormModel :=
  art28p1NormMapping.statement .effect "本条例"
    (decode := art28p1NormMapping.decodeExact
      "自2018年10月27日起施行"
      "本条例自2018年10月27日起施行。")
    (proceduralTiming := some "2018年10月27日")

end CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.FireRescueLifecycle
