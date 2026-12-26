import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.Interpretation
import CnLaw.Semantics.Administrative.PlaOfficerRank.PlaOfficerGradesAndPosts

/-!
# 《中国人民解放军军官军衔条例》首次授予、晋级、降级与附则（第13至26条、第29至35条）

## 法源与版别
- 法律标识：`cn_04_012`（1994 年 5 月 12 日第八届全国人大常委会第七次会议修正并公布施行）。
- 文本核对：与固定官方镜像 `lexifina/china-law@8cfb75cf`（`法律/中国人民解放军军官军衔条例/第013条.md` 至 `第026条.md`、
  `第029条.md` 至 `第035条.md`）逐字一致。
- 与既有模块分工：第 1 至 12 条见 `PlaOfficerGradesAndPosts.lean`；第 27、28 条保留既有模块
  `CnLaw.Semantics.Administrative.PlaOfficerRank.RankLoss` 不动。

## 建模导航与核心发现
1. **第 13–16 条（首次授予依据、学历初授与三级批准权限）**：
   - 证明第 15 条第（一）项的学历初授不对称性：在 6 类学历通道中，**仅大学专科毕业**允许按总政治部规定向上授予更高一级（中尉），
     本科、硕士、博士的裁量替代衔均低于默认衔一级，中专与研究生班未获硕士学位无裁量替代衔。
2. **第 17–23 条（平时/战时晋级期限、公历周年算术、逐级晋升、违纪延期、职务提升提前晋升与晋级批准权限）**：
   - 第 17 条平时晋级期限（2 年 / 3 年 / 4 年）全部采用 `CnLaw.Kernel.TimePeriod.Ymd.addYearsClamped?` 精确公历年计算
     （如闰日 `2024-02-29` 加 2 年截断至 `2026-02-28`，加 4 年为 `2028-02-29`），并将院校学习时间计入期限；
   - 第 23 条对比第 16 条，证明专业技术军官晋升上校、少校/中校及副营职晋升少校时，晋级批准权限均低于同级军衔首次授予权限一档。
3. **第 24–26 条（不胜任下调、违纪降级、少尉豁免与多解释显性分歧）**：
   - 第 24 条“调整军衔的批准权限与其原军衔的批准权限相同”：对经第 23 条第（二）项晋升为专业技术上校的军官，
     按第 16 条首次授予权限（军委主席）理解与按实际原授晋权限（大军区级单位正职首长）理解在权限主体上产生分歧，
     以 `.unverified` 双 `Interpretation.Candidate` 及 `DisagreeOn` 显性证出；
   - 第 25 条“军衔降级的批准权限与首次批准授予该级军衔的权限相同”：对“该级军衔”指降级前原军衔还是降级后军衔存在双读，
     在“上校降至中校”情形下（军委主席 vs 大军区级正职首长）以双 `Candidate` 及 `DisagreeOn` 显性证出，并证明少尉法定豁免降级。
4. **第 29–35 条（标志式样、相符佩带义务、分立衔制授权与施行日边界）**：
   - 覆盖军委标志颁布权、佩带相符义务、预备役/士兵/武警另行规定、两总部实施办法及 1994-05-12 修正施行边界。
-/

namespace CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.PlaOfficerLifecycle

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel CnLaw.TimePeriod CnLaw.Interpretation
open CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.PlaOfficerGradesAndPosts

/-! ## 第四章 现役军官军衔的首次授予（第13至16条） -/

/-- 第 13 条：军事/政治/后勤或专业技术任一轨道的授衔均须落入对应职务等级编制军衔范围内。 -/
@[legal_model] structure Art13GrantCheckInput where
  militaryPost : Option MilitaryPost
  techPost : Option TechPostTier
  proposedRank : OfficerRank
  deriving DecidableEq, Repr

/-- 第 13 条：军官军衔按照军官职务等级编制军衔授予。 -/
@[legal_model] def art13GrantWithinBandModel : LegalModel (Art13GrantCheckInput → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 13, "1"⟩ "军官军衔按照军官职务等级编制军衔授予。")
    "拟授军衔须落入已核定职务等级对应的编制军衔闭区间；未核定职务等级时保持未决，同时误填互斥两类职务亦不擅自推断。"
    "军委职务（第 10 条）及院校毕业初授（第 15 条第（一）项）另依专项条文核对。"
    (fun i =>
      match i.militaryPost, i.techPost with
      | some mp, none =>
        let b := militaryPostBand mp
        FactStatus.ofBool (decide (officerRankLevel b.minRank ≤ officerRankLevel i.proposedRank ∧
          officerRankLevel i.proposedRank ≤ officerRankLevel b.maxRank))
      | none, some tp =>
        FactStatus.ofBool (inTechPostBand tp i.proposedRank)
      | _, _ => .undetermined)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 11, "1"⟩ "军事、政治、后勤军官实行下列职务等级编制军衔：\n人民解放军总参谋长、总政治部主任：上将；\n正大军区职：上将、中将；\n副大军区职：中将、少将；\n正军职：少将、中将；\n副军职：少将、大校；\n正师职：大校、少将；\n副师职（正旅职）：上校、大校；\n正团职（副旅职）：上校、中校；\n副团职：中校、少校；\n正营职：少校、中校；\n副营职：上尉、少校；\n正连职：上尉、中尉；\n副连职：中尉、上尉；\n排职：少尉、中尉。") "第 11 条提供军事/政治/后勤职务编制幅度。",
       .related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 12, "1"⟩ "专业技术军官实行下列职务等级编制军衔：\n高级专业技术职务：中将至少校；\n中级专业技术职务：大校至上尉；\n初级专业技术职务：中校至少尉。") "第 12 条提供专业技术职务编制幅度。"])
    (externalFacts := ["军官已核定的唯一职务轨道与职务等级。"])

/-- 第 13 条全称双轨边界定理：全称刻画军政后职务、专业技术职务、双轨冲突及职务未核定四类情形。 -/
theorem art13_division_full_band_boundary (mp : MilitaryPost) (tp : TechPostTier) (r : OfficerRank) :
    (art13GrantWithinBandModel.expected ⟨some mp, none, r⟩ =
      FactStatus.ofBool (decide (officerRankLevel (militaryPostBand mp).minRank ≤ officerRankLevel r ∧
        officerRankLevel r ≤ officerRankLevel (militaryPostBand mp).maxRank))) ∧
    (art13GrantWithinBandModel.expected ⟨none, some tp, r⟩ =
      FactStatus.ofBool (inTechPostBand tp r)) ∧
    art13GrantWithinBandModel.expected ⟨none, none, r⟩ = .undetermined ∧
    art13GrantWithinBandModel.expected ⟨some mp, some tp, r⟩ = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 第 14 条：授予军官军衔的五项法定依据。 -/
@[legal_model] structure Art14GrantBasisFacts where
  currentPost : FactStatus
  moralAndAbility : FactStatus
  workAchievement : FactStatus
  revolutionaryContribution : FactStatus
  militaryServiceHistory : FactStatus
  deriving DecidableEq, Repr

/-- 第 14 条：授予军官军衔以所任职务、德才表现、工作实绩、对革命事业的贡献和在军队中服役的经历为依据。 -/
@[legal_model] def art14GrantBasisModel : LegalModel (Art14GrantBasisFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 14, "1"⟩ "授予军官军衔以军官所任职务、德才表现、工作实绩、对革命事业的贡献和在军队中服役的经历为依据。")
    "授衔综合评审须核验所任职务、德才表现、工作实绩、革命事业贡献与军队服役经历五项法定依据。"
    "反映综合评价要件，不取代具体审批权限与职务编制幅度限制。"
    (fun f => FactStatus.all [f.currentPost, f.moralAndAbility, f.workAchievement,
      f.revolutionaryContribution, f.militaryServiceHistory])
    (externalFacts := ["五项法定授衔依据的考核核定状态。"])

/-- 第 14 条五项依据严格合取全称三态充要定理（成立、否定与未决保真）。 -/
theorem art14_five_bases_iff (f : Art14GrantBasisFacts) :
    (art14GrantBasisModel.expected f = .established ↔
      f.currentPost = .established ∧
      f.moralAndAbility = .established ∧
      f.workAchievement = .established ∧
      f.revolutionaryContribution = .established ∧
      f.militaryServiceHistory = .established) ∧
    (art14GrantBasisModel.expected f = .negated ↔
      f.currentPost = .negated ∨
      f.moralAndAbility = .negated ∨
      f.workAchievement = .negated ∨
      f.revolutionaryContribution = .negated ∨
      f.militaryServiceHistory = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art14GrantBasisModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art14GrantBasisModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 15 条第（一）项明列的六类初任军官学历/学位情形。 -/
@[legal_model, legal_non_action] inductive GraduateEducationTrack where
  /-- 军队中等专业学校毕业。 -/
  | militarySecondaryTech
  /-- 大学专科毕业。 -/
  | associateDegree
  /-- 大学本科毕业。 -/
  | bachelorDegree
  /-- 获得硕士学位。 -/
  | masterDegree
  /-- 研究生班毕业，未获得硕士学位。 -/
  | graduateClassNoMaster
  /-- 获得博士学位。 -/
  | doctorateDegree
  deriving DecidableEq, Repr

/-- 第 15 条第（一）项：六类学历/学位初授通道清单。 -/
@[legal_model] def art15EducationTracksModel : LegalModel (List GraduateEducationTrack) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 15, "1"⟩ "初任军官职务的人员依照下列规定首次授予军衔：\n（一）军队中等专业学校毕业的，授予少尉军衔；\n大学专科毕业的，授予少尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；\n大学本科毕业的，授予中尉军衔，可以按照人民解放军总政治部的有关规定授予少尉军衔；\n获得硕士学位的，授予上尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；研究生班毕业，未获得硕士学位的，授予中尉军衔；\n获得博士学位的，授予少校军衔，可以按照人民解放军总政治部的有关规定授予上尉军衔。\n（二）战时士兵被任命为军官职务的，按照军官职务等级编制军衔，授予相应的军衔。\n（三）军队文职干部和非军事部门的人员被任命为军官职务的，按照军官职务等级编制军衔，授予相应的军衔。")
    "第 15 条第（一）项列明六类院校毕业或学位获得人员的初授默认军衔及按总政治部规定的裁量替代军衔。"
    "第（二）（三）项战时士兵与文职干部/非军事部门人员任命为军官的，回归职务等级编制军衔授予。"
    [.militarySecondaryTech, .associateDegree, .bachelorDegree,
     .masterDegree, .graduateClassNoMaster, .doctorateDegree]

@[legal_model] def art15EducationTrackMap : EnumerationMapping art15EducationTracksModel :=
  art15EducationTracksModel.mapAtoms
    [("军队中等专业学校毕业", .militarySecondaryTech),
     ("大学专科毕业", .associateDegree),
     ("大学本科毕业", .bachelorDegree),
     ("获得硕士学位", .masterDegree),
     ("研究生班毕业，未获得硕士学位", .graduateClassNoMaster),
     ("获得博士学位", .doctorateDegree)]

/-- 第 15 条第（一）项学历初授结果：默认授予军衔与总政治部规定下的可选裁量军衔。 -/
@[legal_model] structure Art15GraduateGrantSpec where
  defaultRank : OfficerRank
  gpdDiscretionaryRank : Option OfficerRank
  deriving DecidableEq, Repr

/-- 第 15 条第（一）项：各学历/学位对应的默认军衔及总政治部裁量替代军衔。 -/
@[legal_model] def art15GraduateGrantModel :
    LegalModel (GraduateEducationTrack → Art15GraduateGrantSpec) :=
  art15EducationTracksModel.withExpected
    (fun track => match track with
      | .militarySecondaryTech => ⟨.shaowei, none⟩
      | .associateDegree => ⟨.shaowei, some .zhongwei⟩
      | .bachelorDegree => ⟨.zhongwei, some .shaowei⟩
      | .masterDegree => ⟨.shangwei, some .zhongwei⟩
      | .graduateClassNoMaster => ⟨.zhongwei, none⟩
      | .doctorateDegree => ⟨.shaoxiao, some .shangwei⟩)
    "大学专科默认少尉但可上浮授中尉；本科、硕士、博士默认中尉/上尉/少校但可下浮授低一级；中专与研究生班未获硕士学位固定授少尉与中尉。"
    "是否适用总政治部有关规定须另行核验外部规范与个案条件。"

/-- 第 15 条结构不对称定理：六类学历通道中，当且仅当为大学专科毕业时，总政治部裁量替代军衔严格高于默认军衔；
本科、硕士、博士的裁量替代军衔均严格低于默认军衔。 -/
theorem art15_associate_only_upward_discretion (t : GraduateEducationTrack) :
    ((∃ alt, (art15GraduateGrantModel.expected t).gpdDiscretionaryRank = some alt ∧
      officerRankLevel (art15GraduateGrantModel.expected t).defaultRank < officerRankLevel alt) ↔
      t = .associateDegree) ∧
    ((∃ alt, (art15GraduateGrantModel.expected t).gpdDiscretionaryRank = some alt ∧
      officerRankLevel alt < officerRankLevel (art15GraduateGrantModel.expected t).defaultRank) ↔
      t = .bachelorDegree ∨ t = .masterDegree ∨ t = .doctorateDegree) := by
  cases t <;> decide

/-- 第 15 条第（二）（三）项明列的按职务等级编制初授军衔的特殊人员来源。 -/
@[legal_model, legal_non_action] inductive Art15PostBandEntrySource where
  /-- 战时士兵被任命为军官职务。 -/
  | wartimeSoldier
  /-- 军队文职干部被任命为军官职务。 -/
  | militaryCivilianCadre
  /-- 非军事部门的人员被任命为军官职务。 -/
  | nonMilitaryPersonnel
  deriving DecidableEq, Repr

@[legal_model] def art15PostBandEntriesModel : LegalModel (List Art15PostBandEntrySource) :=
  art15EducationTracksModel.withExpected
    [.wartimeSoldier, .militaryCivilianCadre, .nonMilitaryPersonnel]
    "战时士兵、军队文职干部及非军事部门人员被任命为军官职务的，均按军官职务等级编制军衔授予相应军衔。"
    "战时士兵须同时满足战时状态与任命为军官职务两项前提。"

@[legal_model] def art15PostBandEntryMap : EnumerationMapping art15PostBandEntriesModel :=
  art15PostBandEntriesModel.mapAtoms
    [("战时士兵", .wartimeSoldier),
     ("军队文职干部", .militaryCivilianCadre),
     ("非军事部门的人员", .nonMilitaryPersonnel)]

/-- 第 15 条第（二）（三）项综合准入核验（战时士兵额外核验战时事实）。 -/
@[legal_model] def art15SpecialEntryEligibleModel :
    LegalModel (Art15PostBandEntrySource → FactStatus → FactStatus → FactStatus → FactStatus) :=
  art15EducationTracksModel.withExpected
    (fun src appointedAsOfficer isWartime withinPostBand =>
      let wartimeGate := match src with
        | .wartimeSoldier => isWartime
        | .militaryCivilianCadre | .nonMilitaryPersonnel => .established
      FactStatus.all [appointedAsOfficer, wartimeGate, withinPostBand])
    "战时士兵初授军官军衔须同时核定战时条件、军官职务任命与编制幅度；文职干部与非军事部门人员无需战时条件。"
    "不推定非战时士兵不得通过其他法定渠道提干，仅刻画第 15 条第（二）（三）项本身。"

/-- 第 15 条第（二）（三）项全称战时门控与三态保真定理。 -/
theorem art15_wartime_soldier_requires_wartime (src : Art15PostBandEntrySource)
    (app wt wb : FactStatus) :
    (art15SpecialEntryEligibleModel.expected src app wt wb = .established ↔
      app = .established ∧ wb = .established ∧
      (src = .wartimeSoldier → wt = .established)) ∧
    art15SpecialEntryEligibleModel.expected .wartimeSoldier .established .undetermined .established = .undetermined ∧
    art15SpecialEntryEligibleModel.expected .wartimeSoldier .established .negated .established = .negated := by
  refine ⟨?_, rfl, rfl⟩
  cases src <;> cases app <;> cases wt <;> cases wb <;> decide

/-- 第 16 条明列的首次授予军官军衔三级批准权限主体。 -/
@[legal_model, legal_non_action] inductive InitialGrantAuthority where
  /-- 中央军事委员会主席。 -/
  | cmcChairman
  /-- 人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长。 -/
  | theaterLevelHead
  /-- 集团军或者其他有军官职务任免权的军级单位的正职首长。 -/
  | corpsLevelHead
  deriving DecidableEq, Repr

/-- 第 16 条：三级首次授予批准主体清单。 -/
@[legal_model] def art16AuthoritiesModel : LegalModel (List InitialGrantAuthority) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 16, "1"⟩ "首次授予军官军衔，依照下列规定的权限予以批准：\n（一）上将、中将、少将、大校、上校，由中央军事委员会主席批准授予；\n（二）中校、少校，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准授予；\n（三）上尉、中尉、少尉，由集团军或者其他有军官职务任免权的军级单位的正职首长批准授予。")
    "首次授予军官军衔按三级权限划分：上校以上由军委主席批准，中校、少校由大军区级单位正职首长批准，尉官由有任免权的军级单位正职首长批准。"
    "第 25 条军衔降级、第 27 条第 1 款取消军衔及第 28 条第 3 款刑满重新授衔均转致本条权限。"
    [.cmcChairman, .theaterLevelHead, .corpsLevelHead]

@[legal_model] def art16AuthorityMap : EnumerationMapping art16AuthoritiesModel :=
  art16AuthoritiesModel.mapAtoms
    [("中央军事委员会主席", .cmcChairman),
     ("人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长", .theaterLevelHead),
     ("集团军或者其他有军官职务任免权的军级单位的正职首长", .corpsLevelHead)]

/-- 第 16 条：按首次授予军衔等级映射对应批准权限主体。 -/
@[legal_model] def initialGrantAuthorityOf : OfficerRank → InitialGrantAuthority
  | .shangjiang | .zhongjiang | .shaojiang | .daxiao | .shangxiao => .cmcChairman
  | .zhongxiao | .shaoxiao => .theaterLevelHead
  | .shangwei | .zhongwei | .shaowei => .corpsLevelHead

@[legal_model] def art16ApprovalModel : LegalModel (OfficerRank → InitialGrantAuthority) :=
  art16AuthoritiesModel.withExpected
    initialGrantAuthorityOf
    "将官与大校、上校归中央军委主席；中校、少校归大军区级正职首长；上尉、中尉、少尉归有任免权的军级正职首长。"
    "军衔等级完整覆盖十级，无遗漏无重叠。"

/-- 第 16 条三分划分充要定理。 -/
theorem art16_initial_grant_authority_partition (r : OfficerRank) :
    (art16ApprovalModel.expected r = .cmcChairman ↔ 6 ≤ officerRankLevel r) ∧
    (art16ApprovalModel.expected r = .theaterLevelHead ↔
      officerRankLevel r = 4 ∨ officerRankLevel r = 5) ∧
    (art16ApprovalModel.expected r = .corpsLevelHead ↔ officerRankLevel r ≤ 3) := by
  cases r <;> decide

/-! ## 第五章 现役军官军衔的晋级（第17至23条） -/

/-- 第 17 条平时晋级期限结果（固定公历年数或大校以上选升，不含上将无上一级）。 -/
@[legal_auxiliary "第17条平时晋级期限的结构化判定输出"]
inductive PeacetimeInterval where
  | fixedYears (years : Nat)
  | selectionBased
  | topRank
  deriving DecidableEq, Repr

/-- 第 17 条平时晋级期限函数：区分大学专科以上毕业（少尉晋中尉 2 年）与其他（3 年），
中尉至大校各 4 年，大校以上选升。 -/
@[legal_model] def peacetimePromotionInterval (current : OfficerRank) (collegeOrAbove : Bool) :
    PeacetimeInterval :=
  match current with
  | .shaowei => .fixedYears (if collegeOrAbove then 2 else 3)
  | .zhongwei | .shangwei | .shaoxiao | .zhongxiao | .shangxiao => .fixedYears 4
  | .daxiao | .shaojiang | .zhongjiang => .selectionBased
  | .shangjiang => .topRank

/-- 第 17 条精确公历年到期日计算（使用 `TimePeriod.Ymd.addYearsClamped?`，含院校学习时间且零固定天数近似）。 -/
@[legal_model] structure Art17IntervalInput where
  currentRank : OfficerRank
  collegeOrAbove : Bool
  grantDate : Ymd
  /-- 平时为 `false`，战时为 `true`（战时可按中央军委规定缩短期限）。 -/
  isWartime : Bool
  /-- 军官在院校学习的时间是否已被错误扣除（法定必须计入，不得扣除）。 -/
  academyStudyExcluded : Bool
  deriving DecidableEq, Repr

/-- 第 17 条精确公历到期日结果：返回到期日（选升/顶衔/无效日期或战时另定返回 `none`）及是否违规扣除院校学习时间。 -/
@[legal_model] structure Art17ScheduleResult where
  dueDate : Option Ymd
  shorteningAllowedInWartime : Bool
  academyTimeRuleViolated : Bool
  deriving DecidableEq, Repr

/-- 第 17 条：平时晋级公历期限、战时缩短授权及院校学习时间计入期限规则。 -/
@[legal_model] def art17PromotionIntervalModel : LegalModel (Art17IntervalInput → Art17ScheduleResult) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 17, "1"⟩ "军官军衔按照下列期限晋级：\n（一）平时军官军衔晋级的期限：少尉晋升中尉，大学专科以上毕业的为二年，其他为三年；中尉晋升上尉、上尉晋升少校、少校晋升中校、中校晋升上校、上校晋升大校各为四年；大校以上军衔晋级为选升，以军官所任职务、德才表现和对国防建设的贡献为依据；\n（二）战时军官军衔晋级的期限可以缩短，具体办法由中央军事委员会根据战时情况规定。")
    "平时少尉晋中尉为 2 年（大专以上）或 3 年（其他），中尉至大校每级 4 年，均以公历年精确计算；大校以上为选升；战时可由军委缩短；院校学习时间计入晋级期限，不得扣除。"
    "采用 `Ymd.addYearsClamped?` 处理闰日（2 月 29 日在非闰年截断为 2 月 28 日），不采用 365 天近似。"
    (fun i =>
      let due :=
        if i.isWartime || i.academyStudyExcluded then none
        else
          match peacetimePromotionInterval i.currentRank i.collegeOrAbove with
          | .fixedYears yrs => i.grantDate.addYearsClamped? yrs
          | .selectionBased | .topRank => none
      ⟨due, i.isWartime, i.academyStudyExcluded⟩)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 17, "2"⟩ "军官在院校学习的时间，计算在军衔晋级的期限内。") "第 2 款明确军官在院校学习的时间计入晋级期限。"])
    (assumptions := ["平时固定年期限采用公历周年对应日，无对应闰日时取当月最后一日。"])
    (externalFacts := ["现行军衔授予日期、学历层级、平时/战时状态及院校学习经历。"])

/-- 第 17 条全称三输出字段与公历闰日边界定理：完整约束 `dueDate`、`shorteningAllowedInWartime` 与 `academyTimeRuleViolated` 三分量。 -/
theorem art17_calendar_leap_day_and_selection_boundary (i : Art17IntervalInput) :
    (art17PromotionIntervalModel.expected i).shorteningAllowedInWartime = i.isWartime ∧
    (art17PromotionIntervalModel.expected i).academyTimeRuleViolated = i.academyStudyExcluded ∧
    (i.isWartime = true ∨ i.academyStudyExcluded = true →
      (art17PromotionIntervalModel.expected i).dueDate = none) ∧
    art17PromotionIntervalModel.expected ⟨.shaowei, true, ⟨2024, 2, 29⟩, false, false⟩ =
      ⟨some ⟨2026, 2, 28⟩, false, false⟩ ∧
    art17PromotionIntervalModel.expected ⟨.shaowei, false, ⟨2024, 2, 29⟩, false, false⟩ =
      ⟨some ⟨2027, 2, 28⟩, false, false⟩ ∧
    art17PromotionIntervalModel.expected ⟨.zhongwei, false, ⟨2024, 2, 29⟩, false, false⟩ =
      ⟨some ⟨2028, 2, 29⟩, false, false⟩ ∧
    art17PromotionIntervalModel.expected ⟨.daxiao, true, ⟨2024, 3, 1⟩, false, false⟩ =
      ⟨none, false, false⟩ := by
  refine ⟨rfl, rfl, ?_, rfl, rfl, rfl, rfl⟩
  intro h
  rcases h with hw | ha
  · simp [art17PromotionIntervalModel, LegalModel.literal, hw]
  · simp [art17PromotionIntervalModel, LegalModel.literal, ha]

/-- 第 18 条：一般按期逐级晋升判定（核验目标军衔恰高一级且达到期限或具有法定提前事由）。 -/
@[legal_model] structure Art18StepPromotionInput where
  currentRank : OfficerRank
  targetRank : OfficerRank
  intervalReached : FactStatus
  statutoryEarlyException : FactStatus
  deriving DecidableEq, Repr

/-- 第 18 条：军官军衔一般应当按照规定的期限逐级晋升。 -/
@[legal_model] def art18StepPromotionModel : LegalModel (Art18StepPromotionInput → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 18, "1"⟩ "军官军衔一般应当按照规定的期限逐级晋升。")
    "一般晋级须严格满足目标军衔比现衔高一级且期限届满；存在第 20 条或第 21 条法定提前晋升事由时可依法提前，但不混淆一般规则与例外。"
    "逐级指 `officerRankLevel target = officerRankLevel current + 1`；越级提升须另具法定依据（如第 20 条职务大幅提升补足下限）。"
    (fun i =>
      let oneStep := FactStatus.ofBool (decide (officerRankLevel i.targetRank = officerRankLevel i.currentRank + 1))
      oneStep.and (i.intervalReached.or i.statutoryEarlyException))
    (externalFacts := ["晋级期限届满情况及是否存在法定提前晋升事由。"])

/-- 第 18 条逐级步进全称三态刻画（成立、否定与未决保真）：跨两级恒否定，升一级时严格遵循到期或提前例外析取。 -/
theorem art18_step_promotion_exact (c t : OfficerRank) (reached exc : FactStatus) :
    (art18StepPromotionModel.expected ⟨c, t, reached, exc⟩ = .established ↔
      officerRankLevel t = officerRankLevel c + 1 ∧
      (reached = .established ∨ exc = .established)) ∧
    (art18StepPromotionModel.expected ⟨c, t, reached, exc⟩ = .negated ↔
      officerRankLevel t ≠ officerRankLevel c + 1 ∨
      (reached = .negated ∧ exc = .negated)) := by
  have hor : reached.or exc = .established ↔ reached = .established ∨ exc = .established := by
    cases reached <;> cases exc <;> decide
  have hand_neg : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  constructor
  · by_cases h : officerRankLevel t = officerRankLevel c + 1
    · simp [art18StepPromotionModel, LegalModel.literal, h, FactStatus.ofBool,
        FactStatus.and_eq_established_iff, hor]
    · simp [art18StepPromotionModel, LegalModel.literal, h, FactStatus.ofBool,
        FactStatus.and_eq_established_iff]
  · by_cases h : officerRankLevel t = officerRankLevel c + 1
    · simp [art18StepPromotionModel, LegalModel.literal, h, FactStatus.ofBool, hand_neg,
        FactStatus.or_eq_negated_iff]
    · simp [art18StepPromotionModel, LegalModel.literal, h, FactStatus.ofBool, hand_neg]

/-- 第 19 条：期满违纪不够晋级条件时的法定处置（延期晋级或者退出现役）。 -/
@[legal_model] structure Art19DisciplinaryDelayInput where
  intervalExpired : FactStatus
  violatedMilitaryDiscipline : FactStatus
  belowCmcPromotionConditions : FactStatus
  deriving DecidableEq, Repr

/-- 第 19 条：军官军衔晋级的期限届满，因违犯军纪，按照中央军事委员会的有关规定不够晋级条件的，延期晋级或者退出现役。 -/
@[legal_model] def art19DelayOrRetireModel : LegalModel (Art19DisciplinaryDelayInput → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 19, "1"⟩ "军官军衔晋级的期限届满，因违犯军纪，按照中央军事委员会的有关规定不够晋级条件的，延期晋级或者退出现役。")
    "期限届满、违犯军纪且依中央军委有关规定不够晋级条件三项同时成立时，触发延期晋级或者退出现役后果。"
    "具体选择延期晋级还是退出现役属军队主管部门依军委规定的裁量范围，本模型不擅自二选一。"
    (fun i => FactStatus.all [i.intervalExpired, i.violatedMilitaryDiscipline, i.belowCmcPromotionConditions])
    (externalFacts := ["晋级期限是否届满、是否违犯军纪及是否不够中央军委晋级条件。"])

/-- 第 19 条三要件合取全称三态充要定理（成立、否定与未决保真）。 -/
theorem art19_delay_or_retire_iff (i : Art19DisciplinaryDelayInput) :
    (art19DelayOrRetireModel.expected i = .established ↔
      i.intervalExpired = .established ∧
      i.violatedMilitaryDiscipline = .established ∧
      i.belowCmcPromotionConditions = .established) ∧
    (art19DelayOrRetireModel.expected i = .negated ↔
      i.intervalExpired = .negated ∨
      i.violatedMilitaryDiscipline = .negated ∨
      i.belowCmcPromotionConditions = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art19DelayOrRetireModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art19DelayOrRetireModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 20 条职务提升提前晋升结果（支持军政后职务与专业技术职务双轨道）。 -/
@[legal_model] structure Art20EarlyPromoteResult where
  triggered : FactStatus
  targetFloorRank : Option OfficerRank
  deriving DecidableEq, Repr

/-- 第 20 条输入：职务提升事实、现军衔及新任职务。 -/
@[legal_model] structure Art20EarlyPromoteInput where
  postPromoted : FactStatus
  currentRank : OfficerRank
  newMilitaryPost : Option MilitaryPost
  newTechPost : Option TechPostTier
  deriving DecidableEq, Repr

/-- 第 20 条：军官由于职务提升，其军衔低于新任职务等级编制军衔的最低军衔的，提前晋升至新任职务等级编制军衔的最低军衔。 -/
@[legal_model] def art20EarlyPromoteToFloorModel :
    LegalModel (Art20EarlyPromoteInput → Art20EarlyPromoteResult) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 20, "1"⟩ "军官由于职务提升，其军衔低于新任职务等级编制军衔的最低军衔的，提前晋升至新任职务等级编制军衔的最低军衔。")
    "仅当职务提升事实成立且现军衔严格低于新任职务编制最低军衔时，强制提前晋升至该最低军衔；等于或高于下限时无论提升事实是否核定均不触发。"
    "严格区分 `<` 与 `≤`；不将第 11 条主衔误作最低军衔。"
    (fun i =>
      let floor? : Option OfficerRank :=
        match i.newMilitaryPost, i.newTechPost with
        | some mp, none => some (militaryPostBand mp).minRank
        | none, some tp => some (techPostBand tp).1
        | _, _ => none
      match floor? with
      | none => ⟨.undetermined, none⟩
      | some fl =>
        if officerRankLevel i.currentRank < officerRankLevel fl then
          match i.postPromoted with
          | .established => ⟨.established, some fl⟩
          | .negated => ⟨.negated, none⟩
          | .undetermined => ⟨.undetermined, some fl⟩
        else
          ⟨.negated, none⟩)
    (methods := [.literal, .systematic])
    (externalFacts := ["职务提升事实、原军衔与新任职务等级。"])

/-- 第 20 条全称双输出字段与三态保真定理：对任意军政后职务、原军衔与职务提升三态事实完整刻画 `triggered` 与 `targetFloorRank`，
并验证上尉升正连职（下限中尉）不触发。 -/
theorem art20_floor_promotion_boundaries (f : FactStatus) (r : OfficerRank) (mp : MilitaryPost) :
    (officerRankLevel r < officerRankLevel (militaryPostBand mp).minRank →
      art20EarlyPromoteToFloorModel.expected ⟨f, r, some mp, none⟩ =
        match f with
        | .established => ⟨.established, some (militaryPostBand mp).minRank⟩
        | .negated => ⟨.negated, none⟩
        | .undetermined => ⟨.undetermined, some (militaryPostBand mp).minRank⟩) ∧
    (officerRankLevel (militaryPostBand mp).minRank ≤ officerRankLevel r →
      art20EarlyPromoteToFloorModel.expected ⟨f, r, some mp, none⟩ = ⟨.negated, none⟩) ∧
    art20EarlyPromoteToFloorModel.expected ⟨f, r, none, none⟩ = ⟨.undetermined, none⟩ ∧
    art20EarlyPromoteToFloorModel.expected ⟨f, .shangwei, some .companyFull, none⟩ = ⟨.negated, none⟩ := by
  refine ⟨?_, ?_, rfl, rfl⟩
  · intro h
    cases f <;> simp [art20EarlyPromoteToFloorModel, LegalModel.literal, h]
  · intro h
    have hn : ¬ officerRankLevel r < officerRankLevel (militaryPostBand mp).minRank := Nat.not_lt.mpr h
    simp [art20EarlyPromoteToFloorModel, LegalModel.literal, hn]

/-- 第 21 条：作战或工作中建立突出功绩可提前晋级。 -/
@[legal_model] structure Art21MeritEarlyInput where
  outstandingInCombat : FactStatus
  outstandingInWork : FactStatus
  currentRank : OfficerRank
  deriving DecidableEq, Repr

/-- 第 21 条：军官在作战或者工作中建立突出功绩的，其军衔可以提前晋级。 -/
@[legal_model] def art21MeritEarlyPromotionModel : LegalModel (Art21MeritEarlyInput → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 21, "1"⟩ "军官在作战或者工作中建立突出功绩的，其军衔可以提前晋级。")
    "在作战或工作中任一方面建立突出功绩且尚未达最高衔上将时，具备提前晋级的法定裁量资格。"
    "原文为“可以提前晋级”，属授权性裁量资格，不推出必然晋级义务。"
    (fun i =>
      let belowTop := FactStatus.ofBool (decide (i.currentRank ≠ .shangjiang))
      belowTop.and (i.outstandingInCombat.or i.outstandingInWork))
    (externalFacts := ["作战或工作突出功绩认定及现军衔等级。"])

/-- 第 21 条全称三态析取与顶衔边界定理：对任意军衔与作战/工作功绩三态事实完整刻画成立、否定与未决保真。 -/
theorem art21_merit_disjunction_and_top_bound (c w : FactStatus) (r : OfficerRank) :
    (art21MeritEarlyPromotionModel.expected ⟨c, w, r⟩ = .established ↔
      r ≠ .shangjiang ∧ (c = .established ∨ w = .established)) ∧
    (art21MeritEarlyPromotionModel.expected ⟨c, w, r⟩ = .negated ↔
      r = .shangjiang ∨ (c = .negated ∧ w = .negated)) ∧
    (r ≠ .shangjiang →
      art21MeritEarlyPromotionModel.expected ⟨.negated, .undetermined, r⟩ = .undetermined) := by
  cases r <;> cases c <;> cases w <;> decide

/-- 第 22 条：被决定任命为中央军委副主席、委员职务的军官晋升为上将的，由中央军委主席授予上将军衔。 -/
@[legal_model] structure Art22CmcPromotionInput where
  appointedOffice : Option CmcOffice
  isOfficer : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art22CmcShangjiangGrantModel :
    LegalModel (Art22CmcPromotionInput → FactStatus × Option InitialGrantAuthority) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 22, "1"⟩ "被决定任命为中央军事委员会副主席、委员职务的军官晋升为上将的，由中央军事委员会主席授予上将军衔。")
    "军官被决定任命为军委副主席或委员晋升上将时，由中央军委主席授予；军委主席职务适用第 10 条不授衔，不落入本条。"
    "与第 10 条第 1 款保持一致，绝不对军委主席职务触发上将授予。"
    (fun i =>
      match i.appointedOffice with
      | some .viceChairman | some .member =>
        match i.isOfficer with
        | .established => (.established, some .cmcChairman)
        | .negated => (.negated, none)
        | .undetermined => (.undetermined, some .cmcChairman)
      | some .chairman => (.negated, none)
      | none => (.undetermined, none))
    (externalFacts := ["军委职务任命决定与军官身份。"])

/-- 第 22 条全称双分量与第 10 条衔接定理：对全部 `Option CmcOffice × FactStatus` 完整刻画触发状态与授予主体。 -/
theorem art22_cmc_vice_and_member_only (o : Option CmcOffice) (f : FactStatus) :
    art22CmcShangjiangGrantModel.expected ⟨o, f⟩ =
      match o with
      | some .viceChairman | some .member =>
        match f with
        | .established => (.established, some .cmcChairman)
        | .negated => (.negated, none)
        | .undetermined => (.undetermined, some .cmcChairman)
      | some .chairman => (.negated, none)
      | none => (.undetermined, none) := by
  cases o with
  | none => rfl
  | some c => cases c <;> cases f <;> rfl

/-- 第 23 条晋级批准权限主体（在一般情形下按军官职务任免权限，三项但书分别明确指定首长层级）。 -/
@[legal_model, legal_non_action] inductive PromotionApprovalAuthority where
  /-- 按军官职务的任免权限批准（一般原则）。 -/
  | postAppointmentAuthority
  /-- 中央军事委员会主席批准（第（一）项）。 -/
  | cmcChairman
  /-- 各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准（第（二）项）。 -/
  | theaterLevelHead
  /-- 集团军或者其他有军官职务任免权的军级单位的正职首长批准（第（三）项）。 -/
  | corpsLevelHead
  deriving DecidableEq, Repr

@[legal_model] def art23PromotionAuthoritiesModel : LegalModel (List PromotionApprovalAuthority) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 23, "1"⟩ "本法第二十二条规定以外的军官军衔的晋级，按照军官职务的任免权限批准。但是，下列军官军衔晋级，按照以下规定批准：\n（一）副师职（正旅职）军官晋升为大校的，专业技术军官晋升为大校、少将、中将的，由中央军事委员会主席批准；\n（二）专业技术军官晋升为上校的，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准；\n（三）副营职军官晋升为少校的，专业技术军官晋升为少校、中校的，由集团军或者其他有军官职务任免权的军级单位的正职首长批准。")
    "第 23 条确立第 22 条以外晋级原则上按军官职务任免权限批准，并以三项但书对特定职务与专业技术军官晋级设定专门批准权限。"
    "对专业技术军官晋升上校、中校、少校及副营职晋升少校，审批层级低于第 16 条同级首次授予权限。"
    [.postAppointmentAuthority, .cmcChairman, .theaterLevelHead, .corpsLevelHead]

@[legal_model] def art23PromotionAuthorityMap : EnumerationMapping art23PromotionAuthoritiesModel :=
  art23PromotionAuthoritiesModel.mapAtoms
    [("军官职务的任免权限", .postAppointmentAuthority),
     ("中央军事委员会主席", .cmcChairman),
     ("人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长", .theaterLevelHead),
     ("集团军或者其他有军官职务任免权的军级单位的正职首长", .corpsLevelHead)]

/-- 第 23 条晋级批准权限输入。 -/
@[legal_model] structure Art23PromotionInput where
  isSpecializedTechnical : Bool
  militaryPost : Option MilitaryPost
  targetRank : OfficerRank
  deriving DecidableEq, Repr

/-- 第 23 条晋级批准权限计算函数。 -/
@[legal_model] def art23PromotionAuthority (i : Art23PromotionInput) : PromotionApprovalAuthority :=
  if i.isSpecializedTechnical then
    match i.targetRank with
    | .daxiao | .shaojiang | .zhongjiang => .cmcChairman
    | .shangxiao => .theaterLevelHead
    | .shaoxiao | .zhongxiao => .corpsLevelHead
    | _ => .postAppointmentAuthority
  else
    match i.militaryPost, i.targetRank with
    | some .divisionDeputyOrBrigadeFull, .daxiao => .cmcChairman
    | some .battalionDeputy, .shaoxiao => .corpsLevelHead
    | _, _ => .postAppointmentAuthority

@[legal_model] def art23PromotionApprovalModel :
    LegalModel (Art23PromotionInput → PromotionApprovalAuthority) :=
  art23PromotionAuthoritiesModel.withExpected
    art23PromotionAuthority
    "专业技术军官晋升大校/少将/中将及副师职晋升大校归军委主席；专业技术晋升上校归大军区级；专业技术晋升少校/中校及副营职晋升少校归军级；其余按职务任免权限。"
    "第 22 条军委副主席、委员晋升上将适用第 22 条专条，不在本条范围。"

/-- 第 23 条全称分支刻画与第 16 条权限下移对照定理：全称覆盖专业技术军官与非专业技术军官全部三项但书与一般原则，
并显性对照专业技术上校/中校/少校与副营职少校相对第 16 条首授权限的下移。 -/
theorem art23_vs_art16_authority_downgrade (i : Art23PromotionInput) :
    (art23PromotionApprovalModel.expected i =
      if i.isSpecializedTechnical then
        match i.targetRank with
        | .daxiao | .shaojiang | .zhongjiang => .cmcChairman
        | .shangxiao => .theaterLevelHead
        | .shaoxiao | .zhongxiao => .corpsLevelHead
        | _ => .postAppointmentAuthority
      else
        match i.militaryPost, i.targetRank with
        | some .divisionDeputyOrBrigadeFull, .daxiao => .cmcChairman
        | some .battalionDeputy, .shaoxiao => .corpsLevelHead
        | _, _ => .postAppointmentAuthority) ∧
    (art16ApprovalModel.expected .shangxiao = .cmcChairman ∧
     art23PromotionApprovalModel.expected ⟨true, none, .shangxiao⟩ = .theaterLevelHead) ∧
    (art16ApprovalModel.expected .zhongxiao = .theaterLevelHead ∧
     art23PromotionApprovalModel.expected ⟨true, none, .zhongxiao⟩ = .corpsLevelHead) ∧
    (art16ApprovalModel.expected .shaoxiao = .theaterLevelHead ∧
     art23PromotionApprovalModel.expected ⟨false, some .battalionDeputy, .shaoxiao⟩ = .corpsLevelHead) ∧
    art23PromotionApprovalModel.expected ⟨false, some .divisionDeputyOrBrigadeFull, .daxiao⟩ = .cmcChairman ∧
    art23PromotionApprovalModel.expected ⟨true, none, .daxiao⟩ = .cmcChairman := by
  exact ⟨rfl, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, rfl, rfl⟩

/-! ## 第六章 现役军官军衔的降级（第24至26条；第27、28条保留既有模块不动） -/

/-- 第 24 条不胜任下调输入（含是否因不胜任被调任下级职务及原军衔的实际获取途径）。 -/
@[legal_model] structure Art24DownwardAdjustInput where
  reassignedForIncompetence : FactStatus
  currentRank : OfficerRank
  newMilitaryPost : Option MilitaryPost
  newTechPost : Option TechPostTier
  /-- 原军衔实际批准主体（例如专业技术上校经第 23 条第（二）项晋升时为大军区级正职首长）。 -/
  actualPriorApprover : InitialGrantAuthority
  deriving DecidableEq, Repr

/-- 第 24 条不胜任下调结果。 -/
@[legal_model] structure Art24DownwardAdjustResult where
  triggered : FactStatus
  targetCeilingRank : Option OfficerRank
  approvalAuthority : Option InitialGrantAuthority
  deriving DecidableEq, Repr

/-- 第 24 条内部辅助计算：区分按第 16 条同级首次授予权限理解还是按实际原授晋权限理解。 -/
@[legal_auxiliary "第24条双解释候选共用的下调判定核心计算"]
def computeArt24 (useActualPrior : Bool) (i : Art24DownwardAdjustInput) : Art24DownwardAdjustResult :=
  let ceiling? : Option OfficerRank :=
    match i.newMilitaryPost, i.newTechPost with
    | some mp, none => some (militaryPostBand mp).maxRank
    | none, some tp => some (techPostBand tp).2
    | _, _ => none
  let auth := if useActualPrior then i.actualPriorApprover else initialGrantAuthorityOf i.currentRank
  match ceiling? with
  | none => ⟨.undetermined, none, none⟩
  | some ceil =>
    if officerRankLevel ceil < officerRankLevel i.currentRank then
      match i.reassignedForIncompetence with
      | .established => ⟨.established, some ceil, some auth⟩
      | .negated => ⟨.negated, none, none⟩
      | .undetermined => ⟨.undetermined, some ceil, some auth⟩
    else
      ⟨.negated, none, none⟩

/-- 第 24 条读法甲（参照第 16 条原军衔首次授予权限）：以原军衔对应的第 16 条首次授予权限作为调整批准权限。 -/
@[legal_model] def art24ByArt16ReadingModel :
    LegalModel (Art24DownwardAdjustInput → Art24DownwardAdjustResult) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 24, "1"⟩ "军官因不胜任现任职务被调任下级职务，其军衔高于新任职务等级编制军衔的最高军衔的，应当调整至新任职务等级编制军衔的最高军衔。调整军衔的批准权限与其原军衔的批准权限相同。")
    "高于不含相等；因不胜任调任下级职务且超限时降至新职最高军衔。本读法将“原军衔的批准权限”统一指向第 16 条首次授予该原军衔的权限。"
    "对经第 23 条下放权限晋升的军官，本读法与“按实际原授晋权限”读法存在分歧，见下方双候选对照。"
    (computeArt24 false)
    (methods := [.literal, .systematic])
    (externalFacts := ["不胜任调任下级职务事实、原军衔与新任职务等级。"])

/-- 第 24 条读法乙（按实际原授晋权限）：沿用该军官取得原军衔时的实际法定批准主体（可能来自第 23 条晋级权限）。 -/
@[legal_model] def art24ByActualPriorReadingModel :
    LegalModel (Art24DownwardAdjustInput → Art24DownwardAdjustResult) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 24, "1"⟩ "军官因不胜任现任职务被调任下级职务，其军衔高于新任职务等级编制军衔的最高军衔的，应当调整至新任职务等级编制军衔的最高军衔。调整军衔的批准权限与其原军衔的批准权限相同。")
    "本读法按字面“与其原军衔的批准权限相同”追踪该军官原军衔实际依法获得批准的主体（含第 23 条晋级批准主体）。"
    "对第 23 条晋升专业技术上校（大军区级批准）等情形，批准主体低于第 16 条（军委主席）。"
    (computeArt24 true)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 23, "1"⟩ "本法第二十二条规定以外的军官军衔的晋级，按照军官职务的任免权限批准。但是，下列军官军衔晋级，按照以下规定批准：\n（一）副师职（正旅职）军官晋升为大校的，专业技术军官晋升为大校、少将、中将的，由中央军事委员会主席批准；\n（二）专业技术军官晋升为上校的，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准；\n（三）副营职军官晋升为少校的，专业技术军官晋升为少校、中校的，由集团军或者其他有军官职务任免权的军级单位的正职首长批准。") "第 23 条规定专业技术上校晋升由大军区级正职首长批准。"])
    (externalFacts := ["不胜任调任下级职务事实、原军衔、新任职务等级及原军衔实际批准主体。"])

/-- 第 24 条多解释候选甲（待法学复核）：原军衔批准权限按第 16 条口径确定。 -/
@[legal_auxiliary "第24条原军衔批准权限双读对照候选甲"]
def art24ByArt16Candidate : Candidate Art24DownwardAdjustInput :=
  { id := "cn_04_012_art24_prior_auth_by_art16"
    provisionId := "cn_04_012#24"
    methods := [.systematic]
    basis :=
      { kind := .statutoryText
        sourceTitle := "《中国人民解放军军官军衔条例》第24条与第16条体系对照"
        effectiveDate := some 19940512
        scopeNote := "统一按第16条首次授予权限解释“原军衔的批准权限”。" }
    status := .unverified
    applies := fun _ => True
    holds := fun i => (art24ByArt16ReadingModel.expected i).approvalAuthority = some .cmcChairman }

/-- 第 24 条多解释候选乙（待法学复核）：原军衔批准权限按实际授晋主体确定。 -/
@[legal_auxiliary "第24条原军衔批准权限双读对照候选乙"]
def art24ByActualPriorCandidate : Candidate Art24DownwardAdjustInput :=
  { id := "cn_04_012_art24_prior_auth_by_actual"
    provisionId := "cn_04_012#24"
    methods := [.literal, .systematic]
    basis :=
      { kind := .statutoryText
        sourceTitle := "《中国人民解放军军官军衔条例》第24条与第23条衔接读法"
        effectiveDate := some 19940512
        scopeNote := "按第23条实际批准该军官取得原军衔的主体解释“原军衔的批准权限”。" }
    status := .unverified
    applies := fun _ => True
    holds := fun i => (art24ByActualPriorReadingModel.expected i).approvalAuthority = some .cmcChairman }

/-- 第 24 条多解释分歧与全称精确分歧域定理（反隐藏冲突）：
1) 经第 23 条第（二）项由大军区级批准晋升的专业技术上校调任初级专业技术职务时两读法构成 `DisagreeOn`；
2) 全称刻画两候选读法在“是否须报中央军委主席批准”上分歧的精确充要域：
   当且仅当新职务上限唯一核定且原军衔严格超限、不胜任事由未否定，且按第 16 条权限与实际原批准主体恰有一方为军委主席；
3) 对任意输入，两读法的 `triggered` 与 `targetCeilingRank` 恒相等，且在 `actualPriorApprover = initialGrantAuthorityOf currentRank` 时三输出分量全等。 -/
theorem art24_prior_authority_disagreement :
    DisagreeOn (fun _ : Art24DownwardAdjustInput => True)
      art24ByArt16Candidate.holds
      art24ByActualPriorCandidate.holds ∧
    (∀ i : Art24DownwardAdjustInput,
      ((art24ByArt16Candidate.holds i ∧ ¬ art24ByActualPriorCandidate.holds i) ∨
       (¬ art24ByArt16Candidate.holds i ∧ art24ByActualPriorCandidate.holds i)) ↔
        ((art24ByArt16ReadingModel.expected i).approvalAuthority.isSome = true ∧
         ((initialGrantAuthorityOf i.currentRank = .cmcChairman) ↔
          i.actualPriorApprover ≠ .cmcChairman))) ∧
    (∀ i : Art24DownwardAdjustInput,
      (art24ByArt16ReadingModel.expected i).triggered = (art24ByActualPriorReadingModel.expected i).triggered ∧
      (art24ByArt16ReadingModel.expected i).targetCeilingRank = (art24ByActualPriorReadingModel.expected i).targetCeilingRank ∧
      (i.actualPriorApprover = initialGrantAuthorityOf i.currentRank →
        art24ByArt16ReadingModel.expected i = art24ByActualPriorReadingModel.expected i)) := by
  refine ⟨?_, ?_, ?_⟩
  · refine ⟨⟨.established, .shangxiao, none, some .junior, .theaterLevelHead⟩, trivial, Or.inl ?_⟩
    dsimp [art24ByArt16Candidate, art24ByActualPriorCandidate]
    constructor <;> decide
  · intro ⟨r, cur, mp, tp, act⟩
    dsimp [art24ByArt16Candidate, art24ByActualPriorCandidate, art24ByArt16ReadingModel,
      art24ByActualPriorReadingModel, LegalModel.literal, computeArt24]
    cases mp with
    | none =>
      cases tp with
      | none => simp
      | some tp' =>
        by_cases h : officerRankLevel (techPostBand tp').2 < officerRankLevel cur
        · cases r <;> cases cur <;> cases act <;> simp [h, initialGrantAuthorityOf]
        · simp [h]
    | some mp' =>
      cases tp with
      | some _ => simp
      | none =>
        by_cases h : officerRankLevel (militaryPostBand mp').maxRank < officerRankLevel cur
        · cases r <;> cases cur <;> cases act <;> simp [h, initialGrantAuthorityOf]
        · simp [h]
  · intro ⟨r, cur, mp, tp, act⟩
    refine ⟨?_, ?_, ?_⟩
    · cases mp <;> cases tp <;> simp [art24ByArt16ReadingModel, art24ByActualPriorReadingModel,
        LegalModel.literal, computeArt24] <;> split <;> cases r <;> rfl
    · cases mp <;> cases tp <;> simp [art24ByArt16ReadingModel, art24ByActualPriorReadingModel,
        LegalModel.literal, computeArt24] <;> split <;> cases r <;> rfl
    · intro h
      dsimp at h
      subst h
      rfl

/-- 第 24 条不触发边界：副大军区职中将因不胜任调任正军职时，因正军职上限亦为中将，不触发降衔。 -/
theorem art24_corps_full_same_ceiling_no_reduction :
    art24ByArt16ReadingModel.expected ⟨.established, .zhongjiang, some .corpsFull, none, .cmcChairman⟩ =
      ⟨.negated, none, none⟩ := rfl

/-- 第 25 条违纪降级输入（含降级前原军衔与拟降后目标军衔）。 -/
@[legal_model] structure Art25DemotionInput where
  violatedDiscipline : FactStatus
  withinCmcProvisions : FactStatus
  originalRank : OfficerRank
  demotedRank : OfficerRank
  deriving DecidableEq, Repr

/-- 第 25 条违纪降级结果：区分合法可降、少尉法定豁免、要件不成立/未决及批准权限。 -/
@[legal_model] structure Art25DemotionResult where
  eligible : FactStatus
  exemptAsShaowei : Bool
  approvalAuthority : Option InitialGrantAuthority
  deriving DecidableEq, Repr

/-- 第 25 条内部核心计算：参数 `useOriginalRankForAuth` 区分“该级军衔”指降级前原衔还是降级后新衔。 -/
@[legal_auxiliary "第25条降级权限双读共用的核心计算"]
def computeArt25 (useOriginalRankForAuth : Bool) (i : Art25DemotionInput) : Art25DemotionResult :=
  if i.originalRank == .shaowei then
    ⟨.negated, true, none⟩
  else
    let strictlyLower := FactStatus.ofBool (decide (officerRankLevel i.demotedRank < officerRankLevel i.originalRank))
    let gate := FactStatus.all [i.violatedDiscipline, i.withinCmcProvisions, strictlyLower]
    let refRank := if useOriginalRankForAuth then i.originalRank else i.demotedRank
    let auth := match gate with
      | .established | .undetermined => some (initialGrantAuthorityOf refRank)
      | .negated => none
    ⟨gate, false, auth⟩

/-- 第 25 条读法甲（“该级军衔”指降级前原军衔，与第 24 条及消防/海关条例口径一致）。 -/
@[legal_model] def art25DemotionByOriginalRankModel :
    LegalModel (Art25DemotionInput → Art25DemotionResult) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 25, "1"⟩ "军官违犯军纪的，按照中央军事委员会的有关规定，可以给予军衔降级处分。军衔降级的批准权限与首次批准授予该级军衔的权限相同。")
    "军官违犯军纪依军委规定可予军衔降级，但少尉军官明确不适用；本读法将“首次批准授予该级军衔的权限”解释为降级前原军衔对应的第 16 条首次授予权限。"
    "与第 24 条原军衔权限原则体系一致；另设读法乙对照“该级军衔”指降级后军衔的字面可能。"
    (computeArt25 true)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 25, "2"⟩ "军官军衔降级不适用于少尉军官。") "第 2 款明确排除少尉军官适用军衔降级。"])
    (externalFacts := ["违纪事实、中央军委有关规定适用性及原/拟降军衔。"])

/-- 第 25 条读法乙（“该级军衔”指降级后的目标军衔）。 -/
@[legal_model] def art25DemotionByTargetRankModel :
    LegalModel (Art25DemotionInput → Art25DemotionResult) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 25, "1"⟩ "军官违犯军纪的，按照中央军事委员会的有关规定，可以给予军衔降级处分。军衔降级的批准权限与首次批准授予该级军衔的权限相同。")
    "本读法测试将“首次批准授予该级军衔的权限”按字面理解为降级后所降致军衔的第 16 条首次授予权限。"
    "待法学复核者结合中央军委实施办法裁定“该级军衔”所指。"
    (computeArt25 false)
    (methods := [.literal])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 25, "2"⟩ "军官军衔降级不适用于少尉军官。") "第 2 款明确排除少尉军官适用军衔降级。"])
    (externalFacts := ["违纪事实、中央军委有关规定适用性及原/拟降军衔。"])

/-- 第 25 条候选甲（待法学复核）：以原军衔确定降级批准权限。 -/
@[legal_auxiliary "第25条该级军衔指代双读对照候选甲"]
def art25OriginalRankCandidate : Candidate Art25DemotionInput :=
  { id := "cn_04_012_art25_ref_original_rank"
    provisionId := "cn_04_012#25"
    methods := [.systematic]
    basis :=
      { kind := .statutoryText
        sourceTitle := "《中国人民解放军军官军衔条例》第25条第1款（按原军衔确定权限）"
        effectiveDate := some 19940512
        scopeNote := "将“该级军衔”理解为降级前的原军衔。" }
    status := .unverified
    applies := fun _ => True
    holds := fun i => (art25DemotionByOriginalRankModel.expected i).approvalAuthority = some .cmcChairman }

/-- 第 25 条候选乙（待法学复核）：以拟降后军衔确定降级批准权限。 -/
@[legal_auxiliary "第25条该级军衔指代双读对照候选乙"]
def art25TargetRankCandidate : Candidate Art25DemotionInput :=
  { id := "cn_04_012_art25_ref_demoted_rank"
    provisionId := "cn_04_012#25"
    methods := [.literal]
    basis :=
      { kind := .statutoryText
        sourceTitle := "《中国人民解放军军官军衔条例》第25条第1款（按降级后军衔确定权限）"
        effectiveDate := some 19940512
        scopeNote := "将“该级军衔”理解为降级后的军衔等级。" }
    status := .unverified
    applies := fun _ => True
    holds := fun i => (art25DemotionByTargetRankModel.expected i).approvalAuthority = some .cmcChairman }

/-- 第 25 条全称三输出字段、少尉豁免与精确分歧域定理：
1) 少尉在两读法下均恒受豁免；
2) 非少尉时两读法保持 `eligible` 与 `exemptAsShaowei` 恒一致并严格保真 `.undetermined`；
3) 全称证明两候选读法在“是否须军委主席批准”上分歧的精确充要域：
   当且仅当降级跨越上校/中校门槛（`6 ≤ officerRankLevel originalRank` 且 `officerRankLevel demotedRank ≤ 5` 且违纪与军委规定两要件均未否定）。 -/
theorem art25_shaowei_exempt_and_authority_disagreement :
    (∀ v c d,
      art25DemotionByOriginalRankModel.expected ⟨v, c, .shaowei, d⟩ = ⟨.negated, true, none⟩ ∧
      art25DemotionByTargetRankModel.expected ⟨v, c, .shaowei, d⟩ = ⟨.negated, true, none⟩) ∧
    (∀ i : Art25DemotionInput,
      ((art25OriginalRankCandidate.holds i ∧ ¬ art25TargetRankCandidate.holds i) ∨
       (¬ art25OriginalRankCandidate.holds i ∧ art25TargetRankCandidate.holds i)) ↔
        (6 ≤ officerRankLevel i.originalRank ∧ officerRankLevel i.demotedRank ≤ 5 ∧
         i.violatedDiscipline ≠ .negated ∧ i.withinCmcProvisions ≠ .negated)) ∧
    (∀ i : Art25DemotionInput,
      (art25DemotionByOriginalRankModel.expected i).eligible = (art25DemotionByTargetRankModel.expected i).eligible ∧
      (art25DemotionByOriginalRankModel.expected i).exemptAsShaowei = (art25DemotionByTargetRankModel.expected i).exemptAsShaowei) ∧
    art25DemotionByOriginalRankModel.expected ⟨.undetermined, .established, .shangxiao, .zhongxiao⟩ =
      ⟨.undetermined, false, some .cmcChairman⟩ ∧
    DisagreeOn (fun _ : Art25DemotionInput => True)
      art25OriginalRankCandidate.holds
      art25TargetRankCandidate.holds := by
  refine ⟨?_, ?_, ?_, rfl, ?_⟩
  · intro v c d
    exact ⟨rfl, rfl⟩
  · intro ⟨v, c, orig, dem⟩
    dsimp [art25OriginalRankCandidate, art25TargetRankCandidate]
    cases orig <;> cases dem <;> cases v <;> cases c <;> decide
  · intro ⟨v, c, orig, dem⟩
    cases orig <;> cases dem <;> cases v <;> cases c <;> decide
  · refine ⟨⟨.established, .established, .shangxiao, .zhongxiao⟩, trivial, Or.inl ?_⟩
    dsimp [art25OriginalRankCandidate, art25TargetRankCandidate]
    constructor <;> decide

/-- 第 26 条：降级后期限重算与改正加显著成绩缩短期限输入。 -/
@[legal_model] structure Art26PostDemotionInput where
  demotedRank : OfficerRank
  collegeOrAbove : Bool
  demotionDate : Ymd
  errorCorrected : FactStatus
  notableCombatOrWorkAchievement : FactStatus
  deriving DecidableEq, Repr

/-- 第 26 条输出：按降级后军衔重算的公历到期日（`TimePeriod` 精确年算术）及可缩短期限资格。 -/
@[legal_model] structure Art26PostDemotionResult where
  resetDueDate : Option Ymd
  eligibleForShortening : FactStatus
  deriving DecidableEq, Repr

/-- 第 26 条：降级后按降级后的军衔等级重新计算晋级期限；改正错误且在作战或工作中有显著成绩的，可以缩短期限。 -/
@[legal_model] def art26PostDemotionModel :
    LegalModel (Art26PostDemotionInput → Art26PostDemotionResult) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 26, "1"⟩ "军官军衔降级的，其军衔晋级的期限按照降级后的军衔等级重新计算。")
    "降级后自降级日期起按降级后军衔的法定公历年限重算；仅当同时核定“已改正错误”与“作战或工作有显著成绩”两项事实时，方具缩短期限裁量资格。"
    "两项要件缺一不可，不能仅凭改正错误或仅凭成绩触发缩短。"
    (fun i =>
      let due := match peacetimePromotionInterval i.demotedRank i.collegeOrAbove with
        | .fixedYears yrs => i.demotionDate.addYearsClamped? yrs
        | .selectionBased | .topRank => none
      ⟨due, i.errorCorrected.and i.notableCombatOrWorkAchievement⟩)
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 26, "2"⟩ "军官受军衔降级处分后，对所犯错误已经改正并在作战或者工作中有显著成绩的，其军衔晋级的期限可以缩短。") "第 2 款设定缩短晋级期限的双重实体前提。"])
    (externalFacts := ["降级后军衔、降级日期、学历层级、错误改正情况及作战/工作显著成绩。"])

/-- 第 26 条全称双分量、重算周期与三态保真定理：对任意降级后军衔、学历、降级日期与改正/成绩事实完整刻画两分量。 -/
theorem art26_reset_and_shortening_conjunction (i : Art26PostDemotionInput) :
    ((art26PostDemotionModel.expected i).resetDueDate =
      match peacetimePromotionInterval i.demotedRank i.collegeOrAbove with
      | .fixedYears yrs => i.demotionDate.addYearsClamped? yrs
      | .selectionBased | .topRank => none) ∧
    ((art26PostDemotionModel.expected i).eligibleForShortening = .established ↔
      i.errorCorrected = .established ∧ i.notableCombatOrWorkAchievement = .established) ∧
    ((art26PostDemotionModel.expected i).eligibleForShortening = .negated ↔
      i.errorCorrected = .negated ∨ i.notableCombatOrWorkAchievement = .negated) ∧
    (art26PostDemotionModel.expected ⟨.shaowei, true, ⟨2024, 2, 29⟩, .established, .undetermined⟩) =
      ⟨some ⟨2026, 2, 28⟩, .undetermined⟩ := by
  refine ⟨rfl, FactStatus.and_eq_established_iff _ _, ?_, rfl⟩
  cases i with
  | mk _ _ _ ec ach =>
    dsimp [art26PostDemotionModel, LegalModel.literal]
    cases ec <;> cases ach <;> decide

/-! ## 第七章 标志佩带与第八章 附则（第29至35条） -/

/-- 第 29 条：肩章、符号式样和佩带办法颁布权限核验。 -/
@[legal_model] def art29InsigniaRulemakingModel : LegalModel (FactStatus → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 29, "1"⟩ "军官军衔的肩章、符号式样和佩带办法，由中央军事委员会颁布。")
    "军官军衔肩章、符号式样和佩带办法专属中央军事委员会颁布，其他机关未经授权不得替代颁布。"
    "仅核验颁布主体是否为中央军事委员会，不审查具体式样细节。"
    (fun promulgatedByCmc => promulgatedByCmc)
    (externalFacts := ["肩章、符号式样和佩带办法是否由中央军事委员会颁布。"])

/-- 第 29 条颁布权限全称三态充要定理。 -/
theorem art29_cmc_promulgation_iff (f : FactStatus) :
    (art29InsigniaRulemakingModel.expected f = .established ↔ f = .established) ∧
    (art29InsigniaRulemakingModel.expected f = .negated ↔ f = .negated) ∧
    (art29InsigniaRulemakingModel.expected f = .undetermined ↔ f = .undetermined) :=
  ⟨Iff.rfl, Iff.rfl, Iff.rfl⟩

/-- 第 30 条：军官佩带的肩章、符号必须与其军衔相符。 -/
@[legal_model] def art30InsigniaMatchModel :
    LegalModel (OfficerRank → Option OfficerRank → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 30, "1"⟩ "军官佩带的肩章、符号必须与其军衔相符。")
    "佩带标志所标示的军衔必须与军官现行持有的军衔完全一致；佩带情况未核定时保持未决。"
    "不含对退役军官或专业技术冠名细节的额外推定。"
    (fun held worn? => match worn? with
      | none => .undetermined
      | some worn => FactStatus.ofBool (decide (held = worn)))
    (externalFacts := ["军官现行军衔与实际佩带肩章符号对应的军衔。"])

/-- 第 30 条相符义务精确充要定理。 -/
theorem art30_insignia_must_match_held_rank (held : OfficerRank) (worn? : Option OfficerRank) :
    (art30InsigniaMatchModel.expected held worn? = .established ↔ worn? = some held) ∧
    art30InsigniaMatchModel.expected held none = .undetermined := by
  constructor
  · cases worn? with
    | none => simp [art30InsigniaMatchModel, LegalModel.literal]
    | some w =>
      by_cases h : held = w
      · subst h; simp [art30InsigniaMatchModel, LegalModel.literal, FactStatus.ofBool]
      · simp [art30InsigniaMatchModel, LegalModel.literal, h, FactStatus.ofBool, Ne.symm h]
  · rfl

/-- 第 31 至 34 条明列的四项配套制度/办法授权事项。 -/
@[legal_model, legal_non_action] inductive CompanionMilitaryRegime where
  /-- 预备役军官军衔制度（第 31 条，另行规定）。 -/
  | reserveOfficerRank
  /-- 士兵军衔制度（第 32 条，国务院和中央军委规定）。 -/
  | soldierRank
  /-- 中国人民武装警察部队警衔制度（第 33 条，国务院和中央军委规定）。 -/
  | papPoliceRank
  /-- 本条例实施办法（第 34 条，总参谋部、总政治部制定，报中央军委批准后施行）。 -/
  | implementingMeasures
  deriving DecidableEq, Repr

/-- 第 31 至 34 条：四项配套衔制与实施办法清单。 -/
@[legal_model] def art31To34CompanionRegimesModel : LegalModel (List CompanionMilitaryRegime) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 31, "1"⟩ "预备役军官军衔制度，另行规定。")
    "第 31 至 34 条将预备役军官、士兵、武警警衔及本条例实施办法分别配置给不同的立法或批准层级。"
    "第 31 条未指定制定主体，第 32、33 条归国务院与中央军委共同规定，第 34 条须两总部制定并经中央军委批准。"
    [.reserveOfficerRank, .soldierRank, .papPoliceRank, .implementingMeasures]
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 32, "1"⟩ "士兵军衔制度，由国务院和中央军事委员会规定。") "第 32 条士兵军衔制度授权。",
       .related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 33, "1"⟩ "中国人民武装警察部队实行警衔制度，具体办法由国务院和中央军事委员会规定。") "第 33 条武警警衔制度授权。",
       .related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 34, "1"⟩ "人民解放军总参谋部、总政治部根据本条例制定实施办法，报中央军事委员会批准后施行。") "第 34 条实施办法制定与报批程序。"])

@[legal_model] def art31To34CompanionRegimeMap : EnumerationMapping art31To34CompanionRegimesModel :=
  art31To34CompanionRegimesModel.mapAtoms
    [("预备役军官军衔制度", .reserveOfficerRank),
     ("士兵军衔制度", .soldierRank),
     ("中国人民武装警察部队实行警衔制度", .papPoliceRank),
     ("实施办法", .implementingMeasures)]

/-- 第 31 条：预备役军官军衔由另行规定调整，不直接适用本条例现役条文。 -/
@[legal_model] def art31ReserveSeparateModel : LegalModel (FactStatus → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 31, "1"⟩ "预备役军官军衔制度，另行规定。")
    "若核定为预备役军官军衔事项，则触发另行规定分流，不套用本条例现役条款。"
    "与第 4 条服役性质分类呼应。"
    (fun isReserveRankMatter => isReserveRankMatter)
    (externalFacts := ["待判断事项是否属于预备役军官军衔制度范围。"])

theorem art31_reserve_separate_iff (f : FactStatus) :
    (art31ReserveSeparateModel.expected f = .established ↔ f = .established) ∧
    (art31ReserveSeparateModel.expected f = .negated ↔ f = .negated) ∧
    (art31ReserveSeparateModel.expected f = .undetermined ↔ f = .undetermined) :=
  ⟨Iff.rfl, Iff.rfl, Iff.rfl⟩

/-- 第 32 条：士兵军衔制度由国务院和中央军事委员会共同规定（两主体缺一不可）。 -/
@[legal_model] def art32SoldierRankRulemakingModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 32, "1"⟩ "士兵军衔制度，由国务院和中央军事委员会规定。")
    "士兵军衔制度依本条须由国务院和中央军事委员会共同规定（后续全国人大常委会 2022 年现役士兵衔级制度决定另设特别规定）。"
    "仅刻画 1994 年本条文本双主体授权结构。"
    (fun stateCouncil cmc => stateCouncil.and cmc)
    (externalFacts := ["是否经国务院及中央军事委员会共同规定。"])

theorem art32_soldier_joint_rulemaking_iff (sc cmc : FactStatus) :
    (art32SoldierRankRulemakingModel.expected sc cmc = .established ↔
      sc = .established ∧ cmc = .established) ∧
    (art32SoldierRankRulemakingModel.expected sc cmc = .negated ↔
      sc = .negated ∨ cmc = .negated) := by
  refine ⟨FactStatus.and_eq_established_iff sc cmc, ?_⟩
  cases sc <;> cases cmc <;> decide

/-- 第 33 条：武警部队警衔具体办法由国务院和中央军事委员会共同规定。 -/
@[legal_model] def art33PapRankRulemakingModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 33, "1"⟩ "中国人民武装警察部队实行警衔制度，具体办法由国务院和中央军事委员会规定。")
    "中国人民武装警察部队警衔具体办法须由国务院和中央军事委员会共同规定。"
    "明确武警部队实行警衔制度而非本条例军官军衔直接适用。"
    (fun stateCouncil cmc => stateCouncil.and cmc)
    (externalFacts := ["是否经国务院及中央军事委员会共同规定。"])

theorem art33_pap_joint_rulemaking_iff (sc cmc : FactStatus) :
    (art33PapRankRulemakingModel.expected sc cmc = .established ↔
      sc = .established ∧ cmc = .established) ∧
    (art33PapRankRulemakingModel.expected sc cmc = .negated ↔
      sc = .negated ∨ cmc = .negated) := by
  refine ⟨FactStatus.and_eq_established_iff sc cmc, ?_⟩
  cases sc <;> cases cmc <;> decide

/-- 第 34 条：总参谋部、总政治部制定实施办法并报中央军事委员会批准后施行（三要件合取）。 -/
@[legal_model] structure Art34ImplementingFacts where
  formulatedByGeneralStaff : FactStatus
  formulatedByGeneralPoliticalDept : FactStatus
  approvedByCmc : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art34ImplementingMeasuresModel : LegalModel (Art34ImplementingFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 34, "1"⟩ "人民解放军总参谋部、总政治部根据本条例制定实施办法，报中央军事委员会批准后施行。")
    "本条例实施办法须经总参谋部与总政治部共同制定，且报经中央军事委员会批准后方可施行，未经军委批准不得施行。"
    "逐字遵循 1994 年修正版机关名称，不擅自改写。"
    (fun f => FactStatus.all [f.formulatedByGeneralStaff, f.formulatedByGeneralPoliticalDept, f.approvedByCmc])
    (externalFacts := ["总参谋部与总政治部制定及中央军委批准事实。"])

theorem art34_implementing_requires_cmc_approval (f : Art34ImplementingFacts) :
    (art34ImplementingMeasuresModel.expected f = .established ↔
      f.formulatedByGeneralStaff = .established ∧
      f.formulatedByGeneralPoliticalDept = .established ∧
      f.approvedByCmc = .established) ∧
    (art34ImplementingMeasuresModel.expected f = .negated ↔
      f.formulatedByGeneralStaff = .negated ∨
      f.formulatedByGeneralPoliticalDept = .negated ∨
      f.approvedByCmc = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art34ImplementingMeasuresModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art34ImplementingMeasuresModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 35 条：本条例自公布之日起施行（1994 年 5 月 12 日修正版公布并施行日期边界）。 -/
@[legal_model] def art35AmendedEditionEffectiveModel : LegalModel (Option Ymd → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 35, "1"⟩ "本条例自公布之日起施行。")
    "1994 年修正文本自 1994 年 5 月 12 日公布之日起施行；早于该日不适用修正后文本，日期无效或缺失保持否定或未决。"
    "原 1988 年文本公布施行日为 1988 年 7 月 1 日，本模型核验现行 1994-05-12 修正版边界。"
    (fun d? => match d? with
      | none => .undetermined
      | some d =>
        if !d.valid then .negated
        else FactStatus.ofBool ((⟨1994, 5, 12⟩ : Ymd).le d))
    (externalFacts := ["待适用法律事实的发生日期。"])

/-- 第 35 条全称施行日三态边界定理：全称刻画任意 `Option Ymd` 的成立、否定与未决充要条件，并验证 1994-05-11/12 临界日。 -/
theorem art35_effective_date_boundary (d? : Option Ymd) :
    (art35AmendedEditionEffectiveModel.expected d? = .established ↔
      ∃ d, d? = some d ∧ d.valid = true ∧ (⟨1994, 5, 12⟩ : Ymd).le d = true) ∧
    (art35AmendedEditionEffectiveModel.expected d? = .negated ↔
      ∃ d, d? = some d ∧ (d.valid = false ∨ (⟨1994, 5, 12⟩ : Ymd).le d = false)) ∧
    (art35AmendedEditionEffectiveModel.expected d? = .undetermined ↔ d? = none) ∧
    art35AmendedEditionEffectiveModel.expected (some ⟨1994, 5, 11⟩) = .negated ∧
    art35AmendedEditionEffectiveModel.expected (some ⟨1994, 5, 12⟩) = .established := by
  refine ⟨?_, ?_, ?_, rfl, rfl⟩
  · cases d? with
    | none => simp [art35AmendedEditionEffectiveModel, LegalModel.literal]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨1994, 5, 12⟩ : Ymd).le d <;>
        simp [art35AmendedEditionEffectiveModel, LegalModel.literal, hv, hle, FactStatus.ofBool]
  · cases d? with
    | none => simp [art35AmendedEditionEffectiveModel, LegalModel.literal]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨1994, 5, 12⟩ : Ymd).le d <;>
        simp [art35AmendedEditionEffectiveModel, LegalModel.literal, hv, hle, FactStatus.ofBool]
  · cases d? with
    | none => simp [art35AmendedEditionEffectiveModel, LegalModel.literal]
    | some d =>
      cases hv : d.valid <;> cases hle : (⟨1994, 5, 12⟩ : Ymd).le d <;>
        simp [art35AmendedEditionEffectiveModel, LegalModel.literal, hv, hle, FactStatus.ofBool]

/-! ## 逐条原文—规则机器核验（NormVerify）完整原文映射 -/

/-- 第 13 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt13P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt13P1Scope : LegalModel (List NVArt13P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 13) "1" "军官军衔按照军官职务等级编制军衔授予。")
    "第 13 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 13 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt13P1Mapping : LegalModel.EnumerationMapping nvArt13P1Scope :=
  nvArt13P1Scope.mapSingle "军官军衔按照军官职务等级编制军衔授予。"

/-- 第 14 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt14P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt14P1Scope : LegalModel (List NVArt14P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 14) "1" "授予军官军衔以军官所任职务、德才表现、工作实绩、对革命事业的贡献和在军队中服役的经历为依据。")
    "第 14 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 14 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt14P1Mapping : LegalModel.EnumerationMapping nvArt14P1Scope :=
  nvArt14P1Scope.mapSingle "授予军官军衔以军官所任职务、德才表现、工作实绩、对革命事业的贡献和在军队中服役的经历为依据。"

/-- 第 15 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt15P1Clause where
  | clause1
  | clause2
  deriving DecidableEq, Repr

@[legal_model] def nvArt15P1Scope : LegalModel (List NVArt15P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 15) "1" "初任军官职务的人员依照下列规定首次授予军衔：\n（一）军队中等专业学校毕业的，授予少尉军衔；")
    "第 15 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 15 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2]

@[legal_model] def nvArt15P1Mapping : LegalModel.EnumerationMapping nvArt15P1Scope :=
  nvArt15P1Scope.mapAtoms
    [("初任军官职务的人员依照下列规定首次授予军衔：", .clause1),
     ("（一）军队中等专业学校毕业的，授予少尉军衔；", .clause2)]

/-- 第 15 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt15P2Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt15P2Scope : LegalModel (List NVArt15P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 15) "2" "大学专科毕业的，授予少尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；")
    "第 15 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 15 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt15P2Mapping : LegalModel.EnumerationMapping nvArt15P2Scope :=
  nvArt15P2Scope.mapSingle "大学专科毕业的，授予少尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；"

/-- 第 15 条第 3 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt15P3Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt15P3Scope : LegalModel (List NVArt15P3Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 15) "3" "大学本科毕业的，授予中尉军衔，可以按照人民解放军总政治部的有关规定授予少尉军衔；")
    "第 15 条第 3 款完整原文条款范围逐字映射。"
    "仅用于核对第 15 条第 3 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt15P3Mapping : LegalModel.EnumerationMapping nvArt15P3Scope :=
  nvArt15P3Scope.mapSingle "大学本科毕业的，授予中尉军衔，可以按照人民解放军总政治部的有关规定授予少尉军衔；"

/-- 第 15 条第 4 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt15P4Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt15P4Scope : LegalModel (List NVArt15P4Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 15) "4" "获得硕士学位的，授予上尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；研究生班毕业，未获得硕士学位的，授予中尉军衔；")
    "第 15 条第 4 款完整原文条款范围逐字映射。"
    "仅用于核对第 15 条第 4 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt15P4Mapping : LegalModel.EnumerationMapping nvArt15P4Scope :=
  nvArt15P4Scope.mapSingle "获得硕士学位的，授予上尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；研究生班毕业，未获得硕士学位的，授予中尉军衔；"

/-- 第 15 条第 5 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt15P5Clause where
  | clause1
  | clause2
  | clause3
  deriving DecidableEq, Repr

@[legal_model] def nvArt15P5Scope : LegalModel (List NVArt15P5Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 15) "5" "获得博士学位的，授予少校军衔，可以按照人民解放军总政治部的有关规定授予上尉军衔。\n（二）战时士兵被任命为军官职务的，按照军官职务等级编制军衔，授予相应的军衔。\n（三）军队文职干部和非军事部门的人员被任命为军官职务的，按照军官职务等级编制军衔，授予相应的军衔。")
    "第 15 条第 5 款完整原文条款范围逐字映射。"
    "仅用于核对第 15 条第 5 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2, .clause3]

@[legal_model] def nvArt15P5Mapping : LegalModel.EnumerationMapping nvArt15P5Scope :=
  nvArt15P5Scope.mapAtoms
    [("获得博士学位的，授予少校军衔，可以按照人民解放军总政治部的有关规定授予上尉军衔。", .clause1),
     ("（二）战时士兵被任命为军官职务的，按照军官职务等级编制军衔，授予相应的军衔。", .clause2),
     ("（三）军队文职干部和非军事部门的人员被任命为军官职务的，按照军官职务等级编制军衔，授予相应的军衔。", .clause3)]

/-- 第 16 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt16P1Clause where
  | clause1
  | clause2
  | clause3
  | clause4
  deriving DecidableEq, Repr

@[legal_model] def nvArt16P1Scope : LegalModel (List NVArt16P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 16) "1" "首次授予军官军衔，依照下列规定的权限予以批准：\n（一）上将、中将、少将、大校、上校，由中央军事委员会主席批准授予；\n（二）中校、少校，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准授予；\n（三）上尉、中尉、少尉，由集团军或者其他有军官职务任免权的军级单位的正职首长批准授予。")
    "第 16 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 16 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2, .clause3, .clause4]

@[legal_model] def nvArt16P1Mapping : LegalModel.EnumerationMapping nvArt16P1Scope :=
  nvArt16P1Scope.mapAtoms
    [("首次授予军官军衔，依照下列规定的权限予以批准：", .clause1),
     ("（一）上将、中将、少将、大校、上校，由中央军事委员会主席批准授予；", .clause2),
     ("（二）中校、少校，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准授予；", .clause3),
     ("（三）上尉、中尉、少尉，由集团军或者其他有军官职务任免权的军级单位的正职首长批准授予。", .clause4)]

/-- 第 17 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt17P1Clause where
  | clause1
  | clause2
  | clause3
  deriving DecidableEq, Repr

@[legal_model] def nvArt17P1Scope : LegalModel (List NVArt17P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 17) "1" "军官军衔按照下列期限晋级：\n（一）平时军官军衔晋级的期限：少尉晋升中尉，大学专科以上毕业的为二年，其他为三年；中尉晋升上尉、上尉晋升少校、少校晋升中校、中校晋升上校、上校晋升大校各为四年；大校以上军衔晋级为选升，以军官所任职务、德才表现和对国防建设的贡献为依据；\n（二）战时军官军衔晋级的期限可以缩短，具体办法由中央军事委员会根据战时情况规定。")
    "第 17 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 17 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2, .clause3]

@[legal_model] def nvArt17P1Mapping : LegalModel.EnumerationMapping nvArt17P1Scope :=
  nvArt17P1Scope.mapAtoms
    [("军官军衔按照下列期限晋级：", .clause1),
     ("（一）平时军官军衔晋级的期限：少尉晋升中尉，大学专科以上毕业的为二年，其他为三年；中尉晋升上尉、上尉晋升少校、少校晋升中校、中校晋升上校、上校晋升大校各为四年；大校以上军衔晋级为选升，以军官所任职务、德才表现和对国防建设的贡献为依据；", .clause2),
     ("（二）战时军官军衔晋级的期限可以缩短，具体办法由中央军事委员会根据战时情况规定。", .clause3)]

/-- 第 17 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt17P2Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt17P2Scope : LegalModel (List NVArt17P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 17) "2" "军官在院校学习的时间，计算在军衔晋级的期限内。")
    "第 17 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 17 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt17P2Mapping : LegalModel.EnumerationMapping nvArt17P2Scope :=
  nvArt17P2Scope.mapSingle "军官在院校学习的时间，计算在军衔晋级的期限内。"

/-- 第 18 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt18P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt18P1Scope : LegalModel (List NVArt18P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 18) "1" "军官军衔一般应当按照规定的期限逐级晋升。")
    "第 18 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 18 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt18P1Mapping : LegalModel.EnumerationMapping nvArt18P1Scope :=
  nvArt18P1Scope.mapSingle "军官军衔一般应当按照规定的期限逐级晋升。"

/-- 第 19 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt19P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt19P1Scope : LegalModel (List NVArt19P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 19) "1" "军官军衔晋级的期限届满，因违犯军纪，按照中央军事委员会的有关规定不够晋级条件的，延期晋级或者退出现役。")
    "第 19 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 19 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt19P1Mapping : LegalModel.EnumerationMapping nvArt19P1Scope :=
  nvArt19P1Scope.mapSingle "军官军衔晋级的期限届满，因违犯军纪，按照中央军事委员会的有关规定不够晋级条件的，延期晋级或者退出现役。"

/-- 第 20 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt20P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt20P1Scope : LegalModel (List NVArt20P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 20) "1" "军官由于职务提升，其军衔低于新任职务等级编制军衔的最低军衔的，提前晋升至新任职务等级编制军衔的最低军衔。")
    "第 20 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 20 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt20P1Mapping : LegalModel.EnumerationMapping nvArt20P1Scope :=
  nvArt20P1Scope.mapSingle "军官由于职务提升，其军衔低于新任职务等级编制军衔的最低军衔的，提前晋升至新任职务等级编制军衔的最低军衔。"

/-- 第 21 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt21P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt21P1Scope : LegalModel (List NVArt21P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 21) "1" "军官在作战或者工作中建立突出功绩的，其军衔可以提前晋级。")
    "第 21 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 21 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt21P1Mapping : LegalModel.EnumerationMapping nvArt21P1Scope :=
  nvArt21P1Scope.mapSingle "军官在作战或者工作中建立突出功绩的，其军衔可以提前晋级。"

/-- 第 22 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt22P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt22P1Scope : LegalModel (List NVArt22P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 22) "1" "被决定任命为中央军事委员会副主席、委员职务的军官晋升为上将的，由中央军事委员会主席授予上将军衔。")
    "第 22 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 22 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt22P1Mapping : LegalModel.EnumerationMapping nvArt22P1Scope :=
  nvArt22P1Scope.mapSingle "被决定任命为中央军事委员会副主席、委员职务的军官晋升为上将的，由中央军事委员会主席授予上将军衔。"

/-- 第 23 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt23P1Clause where
  | clause1
  | clause2
  | clause3
  | clause4
  deriving DecidableEq, Repr

@[legal_model] def nvArt23P1Scope : LegalModel (List NVArt23P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 23) "1" "本法第二十二条规定以外的军官军衔的晋级，按照军官职务的任免权限批准。但是，下列军官军衔晋级，按照以下规定批准：\n（一）副师职（正旅职）军官晋升为大校的，专业技术军官晋升为大校、少将、中将的，由中央军事委员会主席批准；\n（二）专业技术军官晋升为上校的，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准；\n（三）副营职军官晋升为少校的，专业技术军官晋升为少校、中校的，由集团军或者其他有军官职务任免权的军级单位的正职首长批准。")
    "第 23 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 23 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2, .clause3, .clause4]

@[legal_model] def nvArt23P1Mapping : LegalModel.EnumerationMapping nvArt23P1Scope :=
  nvArt23P1Scope.mapAtoms
    [("本法第二十二条规定以外的军官军衔的晋级，按照军官职务的任免权限批准。但是，下列军官军衔晋级，按照以下规定批准：", .clause1),
     ("（一）副师职（正旅职）军官晋升为大校的，专业技术军官晋升为大校、少将、中将的，由中央军事委员会主席批准；", .clause2),
     ("（二）专业技术军官晋升为上校的，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准；", .clause3),
     ("（三）副营职军官晋升为少校的，专业技术军官晋升为少校、中校的，由集团军或者其他有军官职务任免权的军级单位的正职首长批准。", .clause4)]

/-- 第 24 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt24P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt24P1Scope : LegalModel (List NVArt24P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 24) "1" "军官因不胜任现任职务被调任下级职务，其军衔高于新任职务等级编制军衔的最高军衔的，应当调整至新任职务等级编制军衔的最高军衔。调整军衔的批准权限与其原军衔的批准权限相同。")
    "第 24 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 24 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt24P1Mapping : LegalModel.EnumerationMapping nvArt24P1Scope :=
  nvArt24P1Scope.mapSingle "军官因不胜任现任职务被调任下级职务，其军衔高于新任职务等级编制军衔的最高军衔的，应当调整至新任职务等级编制军衔的最高军衔。调整军衔的批准权限与其原军衔的批准权限相同。"

/-- 第 25 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt25P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt25P1Scope : LegalModel (List NVArt25P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 25) "1" "军官违犯军纪的，按照中央军事委员会的有关规定，可以给予军衔降级处分。军衔降级的批准权限与首次批准授予该级军衔的权限相同。")
    "第 25 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 25 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt25P1Mapping : LegalModel.EnumerationMapping nvArt25P1Scope :=
  nvArt25P1Scope.mapSingle "军官违犯军纪的，按照中央军事委员会的有关规定，可以给予军衔降级处分。军衔降级的批准权限与首次批准授予该级军衔的权限相同。"

/-- 第 25 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt25P2Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt25P2Scope : LegalModel (List NVArt25P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 25) "2" "军官军衔降级不适用于少尉军官。")
    "第 25 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 25 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt25P2Mapping : LegalModel.EnumerationMapping nvArt25P2Scope :=
  nvArt25P2Scope.mapSingle "军官军衔降级不适用于少尉军官。"

/-- 第 26 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt26P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt26P1Scope : LegalModel (List NVArt26P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 26) "1" "军官军衔降级的，其军衔晋级的期限按照降级后的军衔等级重新计算。")
    "第 26 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 26 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt26P1Mapping : LegalModel.EnumerationMapping nvArt26P1Scope :=
  nvArt26P1Scope.mapSingle "军官军衔降级的，其军衔晋级的期限按照降级后的军衔等级重新计算。"

/-- 第 26 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt26P2Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt26P2Scope : LegalModel (List NVArt26P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 26) "2" "军官受军衔降级处分后，对所犯错误已经改正并在作战或者工作中有显著成绩的，其军衔晋级的期限可以缩短。")
    "第 26 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 26 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt26P2Mapping : LegalModel.EnumerationMapping nvArt26P2Scope :=
  nvArt26P2Scope.mapSingle "军官受军衔降级处分后，对所犯错误已经改正并在作战或者工作中有显著成绩的，其军衔晋级的期限可以缩短。"

/-- 第 29 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt29P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt29P1Scope : LegalModel (List NVArt29P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 29) "1" "军官军衔的肩章、符号式样和佩带办法，由中央军事委员会颁布。")
    "第 29 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 29 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt29P1Mapping : LegalModel.EnumerationMapping nvArt29P1Scope :=
  nvArt29P1Scope.mapSingle "军官军衔的肩章、符号式样和佩带办法，由中央军事委员会颁布。"

/-- 第 30 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt30P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt30P1Scope : LegalModel (List NVArt30P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 30) "1" "军官佩带的肩章、符号必须与其军衔相符。")
    "第 30 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 30 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt30P1Mapping : LegalModel.EnumerationMapping nvArt30P1Scope :=
  nvArt30P1Scope.mapSingle "军官佩带的肩章、符号必须与其军衔相符。"

/-- 第 31 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt31P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt31P1Scope : LegalModel (List NVArt31P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 31) "1" "预备役军官军衔制度，另行规定。")
    "第 31 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 31 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt31P1Mapping : LegalModel.EnumerationMapping nvArt31P1Scope :=
  nvArt31P1Scope.mapSingle "预备役军官军衔制度，另行规定。"

/-- 第 32 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt32P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt32P1Scope : LegalModel (List NVArt32P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 32) "1" "士兵军衔制度，由国务院和中央军事委员会规定。")
    "第 32 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 32 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt32P1Mapping : LegalModel.EnumerationMapping nvArt32P1Scope :=
  nvArt32P1Scope.mapSingle "士兵军衔制度，由国务院和中央军事委员会规定。"

/-- 第 33 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt33P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt33P1Scope : LegalModel (List NVArt33P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 33) "1" "中国人民武装警察部队实行警衔制度，具体办法由国务院和中央军事委员会规定。")
    "第 33 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 33 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt33P1Mapping : LegalModel.EnumerationMapping nvArt33P1Scope :=
  nvArt33P1Scope.mapSingle "中国人民武装警察部队实行警衔制度，具体办法由国务院和中央军事委员会规定。"

/-- 第 34 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt34P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt34P1Scope : LegalModel (List NVArt34P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 34) "1" "人民解放军总参谋部、总政治部根据本条例制定实施办法，报中央军事委员会批准后施行。")
    "第 34 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 34 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt34P1Mapping : LegalModel.EnumerationMapping nvArt34P1Scope :=
  nvArt34P1Scope.mapSingle "人民解放军总参谋部、总政治部根据本条例制定实施办法，报中央军事委员会批准后施行。"

/-- 第 35 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt35P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt35P1Scope : LegalModel (List NVArt35P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 35) "1" "本条例自公布之日起施行。")
    "第 35 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 35 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt35P1Mapping : LegalModel.EnumerationMapping nvArt35P1Scope :=
  nvArt35P1Scope.mapSingle "本条例自公布之日起施行。"

/-! ## 逐条原文—规则类型化核验投影（第 13 至 26 条、第 29 至 35 条，共 38 条规范） -/

/-- 第 15、16、17、23、24、25 条分句与分项细目核验分类。 -/
@[legal_model, legal_non_action] inductive LifecycleSubClause where
  | art15SecSchoolGrant
  | art15PhdGrant
  | art16Tier1CmcChair
  | art16Tier2TheaterChief
  | art16Tier3CorpsChief
  | art17PeacetimeLt2
  | art17PeacetimeFourYr
  | art17PeacetimeSeniorCol
  | art17WartimeShortening
  | art23DefaultAppointAuthority
  | art23Tier1CmcChair
  | art23Tier2TheaterChief
  | art23Tier3CorpsChief
  | art24IncompetentAdjustment
  | art24AdjustmentAuthority
  | art25DisciplinaryDemotion
  | art25DemotionAuthority
  deriving DecidableEq, Repr

@[norm_projection] def nvArt13P1Projection : LegalModel.EnumerationProjection nvArt13P1Scope :=
  nvArt13P1Mapping.statement .procedure "军官"
    (decode := nvArt13P1Mapping.decodeExact "按照军官职务等级编制军衔授予军衔"
      "军官军衔按照军官职务等级编制军衔授予。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt14P1Projection : LegalModel.EnumerationProjection nvArt14P1Scope :=
  nvArt14P1Mapping.statement .procedure "授予军官军衔的机关"
    (decode := nvArt14P1Mapping.decodeExact "以军官所任职务、德才表现、工作实绩、对革命事业的贡献和在军队中服役的经历为依据授予军衔"
      "授予军官军衔以军官所任职务、德才表现、工作实绩、对革命事业的贡献和在军队中服役的经历为依据。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt15P1SecScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 15) "1" "军队中等专业学校毕业的，授予少尉军衔；")
    "第 15 条第 1 款军队中等专业学校毕业初授少尉分句核验模型。"
    "仅核对第 15 条第 1 款中专毕业初授正文；导语与项标由 nvArt15P1Mapping 完整逐字覆盖。"
    [.art15SecSchoolGrant]

@[legal_model] def nvArt15P1SecMapping : LegalModel.EnumerationMapping nvArt15P1SecScope :=
  nvArt15P1SecScope.mapSingleExplicit "军队中等专业学校毕业的，授予少尉军衔；" [.art15SecSchoolGrant]

@[norm_projection] def nvArt15P1SecProjection : LegalModel.EnumerationProjection nvArt15P1SecScope :=
  nvArt15P1SecMapping.statement .procedure "初任军官职务的人员"
    (decode := nvArt15P1SecMapping.decodeExact "军队中等专业学校毕业的，授予少尉军衔"
      "军队中等专业学校毕业的，授予少尉军衔；")
    (prerequisites := ["军队中等专业学校毕业"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt15P2Projection : LegalModel.EnumerationProjection nvArt15P2Scope :=
  nvArt15P2Mapping.statement .procedure "初任军官职务的人员"
    (decode := nvArt15P2Mapping.decodeExact "大学专科毕业的，授予少尉军衔，可以按照总政治部有关规定授予中尉军衔"
      "大学专科毕业的，授予少尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；")
    (prerequisites := ["大学专科毕业"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt15P3Projection : LegalModel.EnumerationProjection nvArt15P3Scope :=
  nvArt15P3Mapping.statement .procedure "初任军官职务的人员"
    (decode := nvArt15P3Mapping.decodeExact "大学本科毕业的，授予中尉军衔，可以按照总政治部有关规定授予少尉军衔"
      "大学本科毕业的，授予中尉军衔，可以按照人民解放军总政治部的有关规定授予少尉军衔；")
    (prerequisites := ["大学本科毕业"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt15P4Projection : LegalModel.EnumerationProjection nvArt15P4Scope :=
  nvArt15P4Mapping.statement .procedure "初任军官职务的人员"
    (decode := nvArt15P4Mapping.decodeExact "获得硕士学位的，授予上尉军衔，可以按照总政治部有关规定授予中尉军衔；研究生班毕业未获得硕士学位的，授予中尉军衔"
      "获得硕士学位的，授予上尉军衔，可以按照人民解放军总政治部的有关规定授予中尉军衔；研究生班毕业，未获得硕士学位的，授予中尉军衔；")
    (prerequisites := ["获得硕士学位", "研究生班毕业未获得硕士学位"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt15P5PhdScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 15) "5" "获得博士学位的，授予少校军衔，可以按照人民解放军总政治部的有关规定授予上尉军衔。")
    "第 15 条第 5 款博士学位初授少校及替代授上尉分句核验模型。"
    "仅核对第 15 条第 5 款博士初授正文；第（二）（三）项原文由 nvArt15P5Mapping 完整逐字覆盖。"
    [.art15PhdGrant]

@[legal_model] def nvArt15P5PhdMapping : LegalModel.EnumerationMapping nvArt15P5PhdScope :=
  nvArt15P5PhdScope.mapSingleExplicit "获得博士学位的，授予少校军衔，可以按照人民解放军总政治部的有关规定授予上尉军衔。" [.art15PhdGrant]

@[norm_projection] def nvArt15P5PhdProjection : LegalModel.EnumerationProjection nvArt15P5PhdScope :=
  nvArt15P5PhdMapping.statement .procedure "初任军官职务的人员"
    (decode := nvArt15P5PhdMapping.decodeExact "获得博士学位的，授予少校军衔，可以按照总政治部有关规定授予上尉军衔"
      "获得博士学位的，授予少校军衔，可以按照人民解放军总政治部的有关规定授予上尉军衔。")
    (prerequisites := ["获得博士学位"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt16P1Tier1Scope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 16) "1" "上将、中将、少将、大校、上校，由中央军事委员会主席批准授予；")
    "第 16 条第 1 款第（一）项中央军委主席批准初授权限核验模型。"
    "仅核对第 16 条第 1 款第（一）项正文；导语与项标由 nvArt16P1Mapping 完整逐字覆盖。"
    [.art16Tier1CmcChair]

@[legal_model] def nvArt16P1Tier1Mapping : LegalModel.EnumerationMapping nvArt16P1Tier1Scope :=
  nvArt16P1Tier1Scope.mapSingleExplicit "上将、中将、少将、大校、上校，由中央军事委员会主席批准授予；" [.art16Tier1CmcChair]

@[norm_projection] def nvArt16P1Tier1Projection : LegalModel.EnumerationProjection nvArt16P1Tier1Scope :=
  nvArt16P1Tier1Mapping.statement .authority "中央军事委员会主席"
    (decode := nvArt16P1Tier1Mapping.decodeExact "批准授予上将、中将、少将、大校、上校军衔"
      "上将、中将、少将、大校、上校，由中央军事委员会主席批准授予；")
    (prerequisites := ["首次授予军官军衔"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt16P1Tier2Scope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 16) "1" "中校、少校，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准授予；")
    "第 16 条第 1 款第（二）项大军区级单位正职首长批准初授权限核验模型。"
    "仅核对第 16 条第 1 款第（二）项正文。"
    [.art16Tier2TheaterChief]

@[legal_model] def nvArt16P1Tier2Mapping : LegalModel.EnumerationMapping nvArt16P1Tier2Scope :=
  nvArt16P1Tier2Scope.mapSingleExplicit "中校、少校，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准授予；" [.art16Tier2TheaterChief]

@[norm_projection] def nvArt16P1Tier2Projection : LegalModel.EnumerationProjection nvArt16P1Tier2Scope :=
  nvArt16P1Tier2Mapping.statement .authority "人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长"
    (decode := nvArt16P1Tier2Mapping.decodeExact "批准授予中校、少校军衔"
      "中校、少校，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准授予；")
    (prerequisites := ["首次授予军官军衔"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt16P1Tier3Scope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 16) "1" "上尉、中尉、少尉，由集团军或者其他有军官职务任免权的军级单位的正职首长批准授予。")
    "第 16 条第 1 款第（三）项军级单位正职首长批准初授权限核验模型。"
    "仅核对第 16 条第 1 款第（三）项正文。"
    [.art16Tier3CorpsChief]

@[legal_model] def nvArt16P1Tier3Mapping : LegalModel.EnumerationMapping nvArt16P1Tier3Scope :=
  nvArt16P1Tier3Scope.mapSingleExplicit "上尉、中尉、少尉，由集团军或者其他有军官职务任免权的军级单位的正职首长批准授予。" [.art16Tier3CorpsChief]

@[norm_projection] def nvArt16P1Tier3Projection : LegalModel.EnumerationProjection nvArt16P1Tier3Scope :=
  nvArt16P1Tier3Mapping.statement .authority "集团军或者其他有军官职务任免权的军级单位的正职首长"
    (decode := nvArt16P1Tier3Mapping.decodeExact "批准授予上尉、中尉、少尉军衔"
      "上尉、中尉、少尉，由集团军或者其他有军官职务任免权的军级单位的正职首长批准授予。")
    (prerequisites := ["首次授予军官军衔"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt17P1Lt2Scope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 17) "1" "少尉晋升中尉，大学专科以上毕业的为二年，其他为三年；")
    "第 17 条第 1 款少尉晋升中尉平时晋级期限核验模型。"
    "仅核对第 17 条第 1 款少尉晋升中尉分句；导语与项首由 nvArt17P1Mapping 完整逐字覆盖。"
    [.art17PeacetimeLt2]

@[legal_model] def nvArt17P1Lt2Mapping : LegalModel.EnumerationMapping nvArt17P1Lt2Scope :=
  nvArt17P1Lt2Scope.mapSingleExplicit "少尉晋升中尉，大学专科以上毕业的为二年，其他为三年；" [.art17PeacetimeLt2]

@[norm_projection] def nvArt17P1Lt2Projection : LegalModel.EnumerationProjection nvArt17P1Lt2Scope :=
  nvArt17P1Lt2Mapping.statement .procedure "军官"
    (decode := nvArt17P1Lt2Mapping.decodeExact "少尉晋升中尉，大学专科以上毕业的为二年，其他为三年"
      "少尉晋升中尉，大学专科以上毕业的为二年，其他为三年；")
    (prerequisites := ["平时军官军衔晋级"])
    (proceduralTiming := some "平时")
    (quantityConstraint := some "大学专科以上毕业的为二年，其他为三年")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt17P1FourYrScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 17) "1" "中尉晋升上尉、上尉晋升少校、少校晋升中校、中校晋升上校、上校晋升大校各为四年；")
    "第 17 条第 1 款中尉至大校五年阶平时四年晋级期限核验模型。"
    "仅核对第 17 条第 1 款中尉至大校各为四年分句。"
    [.art17PeacetimeFourYr]

@[legal_model] def nvArt17P1FourYrMapping : LegalModel.EnumerationMapping nvArt17P1FourYrScope :=
  nvArt17P1FourYrScope.mapSingleExplicit "中尉晋升上尉、上尉晋升少校、少校晋升中校、中校晋升上校、上校晋升大校各为四年；" [.art17PeacetimeFourYr]

@[norm_projection] def nvArt17P1FourYrProjection : LegalModel.EnumerationProjection nvArt17P1FourYrScope :=
  nvArt17P1FourYrMapping.statement .procedure "军官"
    (decode := nvArt17P1FourYrMapping.decodeExact "中尉晋升上尉、上尉晋升少校、少校晋升中校、中校晋升上校、上校晋升大校各为四年"
      "中尉晋升上尉、上尉晋升少校、少校晋升中校、中校晋升上校、上校晋升大校各为四年；")
    (prerequisites := ["平时军官军衔晋级"])
    (proceduralTiming := some "平时")
    (quantityConstraint := some "各为四年")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt17P1SeniorColScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 17) "1" "大校以上军衔晋级为选升，以军官所任职务、德才表现和对国防建设的贡献为依据；")
    "第 17 条第 1 款大校以上军衔选升依据核验模型。"
    "仅核对第 17 条第 1 款大校以上选升分句。"
    [.art17PeacetimeSeniorCol]

@[legal_model] def nvArt17P1SeniorColMapping : LegalModel.EnumerationMapping nvArt17P1SeniorColScope :=
  nvArt17P1SeniorColScope.mapSingleExplicit "大校以上军衔晋级为选升，以军官所任职务、德才表现和对国防建设的贡献为依据；" [.art17PeacetimeSeniorCol]

@[norm_projection] def nvArt17P1SeniorColProjection : LegalModel.EnumerationProjection nvArt17P1SeniorColScope :=
  nvArt17P1SeniorColMapping.statement .procedure "大校以上军官"
    (decode := nvArt17P1SeniorColMapping.decodeExact "军衔晋级为选升，以军官所任职务、德才表现和对国防建设的贡献为依据"
      "大校以上军衔晋级为选升，以军官所任职务、德才表现和对国防建设的贡献为依据；")
    (prerequisites := ["平时军官军衔晋级"])
    (proceduralTiming := some "平时")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt17P1WartimeScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 17) "1" "战时军官军衔晋级的期限可以缩短，具体办法由中央军事委员会根据战时情况规定。")
    "第 17 条第 1 款第（二）项战时缩短晋级期限核验模型。"
    "仅核对第 17 条第 1 款第（二）项正文。"
    [.art17WartimeShortening]

@[legal_model] def nvArt17P1WartimeMapping : LegalModel.EnumerationMapping nvArt17P1WartimeScope :=
  nvArt17P1WartimeScope.mapSingleExplicit "战时军官军衔晋级的期限可以缩短，具体办法由中央军事委员会根据战时情况规定。" [.art17WartimeShortening]

@[norm_projection] def nvArt17P1WartimeProjection : LegalModel.EnumerationProjection nvArt17P1WartimeScope :=
  nvArt17P1WartimeMapping.statement .procedure "中央军事委员会"
    (decode := nvArt17P1WartimeMapping.decodeExact "规定战时军官军衔晋级缩短期限的具体办法"
      "战时军官军衔晋级的期限可以缩短，具体办法由中央军事委员会根据战时情况规定。")
    (prerequisites := ["战时军官军衔晋级"])
    (proceduralTiming := some "战时")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt17P2Projection : LegalModel.EnumerationProjection nvArt17P2Scope :=
  nvArt17P2Mapping.statement .procedure "军官"
    (decode := nvArt17P2Mapping.decodeExact "在院校学习的时间计算在军衔晋级的期限内"
      "军官在院校学习的时间，计算在军衔晋级的期限内。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt18P1Projection : LegalModel.EnumerationProjection nvArt18P1Scope :=
  nvArt18P1Mapping.statement .procedure "军官"
    (decode := nvArt18P1Mapping.decodeExact "一般应当按照规定的期限逐级晋升军衔"
      "军官军衔一般应当按照规定的期限逐级晋升。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt19P1Projection : LegalModel.EnumerationProjection nvArt19P1Scope :=
  nvArt19P1Mapping.statement .procedure "军官"
    (decode := nvArt19P1Mapping.decodeExact "因违犯军纪不够晋级条件的，延期晋级或者退出现役"
      "军官军衔晋级的期限届满，因违犯军纪，按照中央军事委员会的有关规定不够晋级条件的，延期晋级或者退出现役。")
    (prerequisites := ["军衔晋级期限届满", "因违犯军纪按照中央军事委员会有关规定不够晋级条件"])
    (proceduralTiming := some "期限届满")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt20P1Projection : LegalModel.EnumerationProjection nvArt20P1Scope :=
  nvArt20P1Mapping.statement .procedure "军官"
    (decode := nvArt20P1Mapping.decodeExact "提前晋升至新任职务等级编制军衔的最低军衔"
      "军官由于职务提升，其军衔低于新任职务等级编制军衔的最低军衔的，提前晋升至新任职务等级编制军衔的最低军衔。")
    (prerequisites := ["由于职务提升", "其军衔低于新任职务等级编制军衔的最低军衔"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt21P1Projection : LegalModel.EnumerationProjection nvArt21P1Scope :=
  nvArt21P1Mapping.statement .permission "军官"
    (decode := nvArt21P1Mapping.decodeExact "其军衔可以提前晋级"
      "军官在作战或者工作中建立突出功绩的，其军衔可以提前晋级。")
    (prerequisites := ["在作战或者工作中建立突出功绩"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt22P1Projection : LegalModel.EnumerationProjection nvArt22P1Scope :=
  nvArt22P1Mapping.statement .authority "中央军事委员会主席"
    (decode := nvArt22P1Mapping.decodeExact "授予上将军衔"
      "被决定任命为中央军事委员会副主席、委员职务的军官晋升为上将的，由中央军事委员会主席授予上将军衔。")
    (prerequisites := ["被决定任命为中央军事委员会副主席、委员职务的军官晋升为上将"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt23P1DefaultScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 23) "1" "本法第二十二条规定以外的军官军衔的晋级，按照军官职务的任免权限批准。")
    "第 23 条第 1 款一般按职务任免权限批准晋级前句核验模型。"
    "仅核对第 23 条第 1 款一般规则前句；转折导语与项标由 nvArt23P1Mapping 完整逐字覆盖。"
    [.art23DefaultAppointAuthority]

@[legal_model] def nvArt23P1DefaultMapping : LegalModel.EnumerationMapping nvArt23P1DefaultScope :=
  nvArt23P1DefaultScope.mapSingleExplicit "本法第二十二条规定以外的军官军衔的晋级，按照军官职务的任免权限批准。" [.art23DefaultAppointAuthority]

@[norm_projection] def nvArt23P1DefaultProjection : LegalModel.EnumerationProjection nvArt23P1DefaultScope :=
  nvArt23P1DefaultMapping.statement .procedure "军官"
    (decode := nvArt23P1DefaultMapping.decodeExact "按照军官职务的任免权限批准军衔晋级"
      "本法第二十二条规定以外的军官军衔的晋级，按照军官职务的任免权限批准。")
    (prerequisites := ["本法第二十二条规定以外的军官军衔的晋级"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt23P1Tier1Scope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 23) "1" "副师职（正旅职）军官晋升为大校的，专业技术军官晋升为大校、少将、中将的，由中央军事委员会主席批准；")
    "第 23 条第 1 款第（一）项中央军委主席批准晋级特别规则核验模型。"
    "仅核对第 23 条第 1 款第（一）项正文。"
    [.art23Tier1CmcChair]

@[legal_model] def nvArt23P1Tier1Mapping : LegalModel.EnumerationMapping nvArt23P1Tier1Scope :=
  nvArt23P1Tier1Scope.mapSingleExplicit "副师职（正旅职）军官晋升为大校的，专业技术军官晋升为大校、少将、中将的，由中央军事委员会主席批准；" [.art23Tier1CmcChair]

@[norm_projection] def nvArt23P1Tier1Projection : LegalModel.EnumerationProjection nvArt23P1Tier1Scope :=
  nvArt23P1Tier1Mapping.statement .authority "中央军事委员会主席"
    (decode := nvArt23P1Tier1Mapping.decodeExact "批准副师职（正旅职）军官晋升为大校，专业技术军官晋升为大校、少将、中将"
      "副师职（正旅职）军官晋升为大校的，专业技术军官晋升为大校、少将、中将的，由中央军事委员会主席批准；")
    (prerequisites := ["副师职（正旅职）军官晋升为大校", "专业技术军官晋升为大校、少将、中将"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt23P1Tier2Scope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 23) "1" "专业技术军官晋升为上校的，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准；")
    "第 23 条第 1 款第（二）项大军区级单位正职首长批准专业技术上校晋级核验模型。"
    "仅核对第 23 条第 1 款第（二）项正文。"
    [.art23Tier2TheaterChief]

@[legal_model] def nvArt23P1Tier2Mapping : LegalModel.EnumerationMapping nvArt23P1Tier2Scope :=
  nvArt23P1Tier2Scope.mapSingleExplicit "专业技术军官晋升为上校的，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准；" [.art23Tier2TheaterChief]

@[norm_projection] def nvArt23P1Tier2Projection : LegalModel.EnumerationProjection nvArt23P1Tier2Scope :=
  nvArt23P1Tier2Mapping.statement .authority "人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长"
    (decode := nvArt23P1Tier2Mapping.decodeExact "批准专业技术军官晋升为上校"
      "专业技术军官晋升为上校的，由人民解放军各总部、大军区、军兵种或者其他相当于大军区级单位的正职首长批准；")
    (prerequisites := ["专业技术军官晋升为上校"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt23P1Tier3Scope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 23) "1" "副营职军官晋升为少校的，专业技术军官晋升为少校、中校的，由集团军或者其他有军官职务任免权的军级单位的正职首长批准。")
    "第 23 条第 1 款第（三）项军级单位正职首长批准晋级特别规则核验模型。"
    "仅核对第 23 条第 1 款第（三）项正文。"
    [.art23Tier3CorpsChief]

@[legal_model] def nvArt23P1Tier3Mapping : LegalModel.EnumerationMapping nvArt23P1Tier3Scope :=
  nvArt23P1Tier3Scope.mapSingleExplicit "副营职军官晋升为少校的，专业技术军官晋升为少校、中校的，由集团军或者其他有军官职务任免权的军级单位的正职首长批准。" [.art23Tier3CorpsChief]

@[norm_projection] def nvArt23P1Tier3Projection : LegalModel.EnumerationProjection nvArt23P1Tier3Scope :=
  nvArt23P1Tier3Mapping.statement .authority "集团军或者其他有军官职务任免权的军级单位的正职首长"
    (decode := nvArt23P1Tier3Mapping.decodeExact "批准副营职军官晋升为少校，专业技术军官晋升为少校、中校"
      "副营职军官晋升为少校的，专业技术军官晋升为少校、中校的，由集团军或者其他有军官职务任免权的军级单位的正职首长批准。")
    (prerequisites := ["副营职军官晋升为少校", "专业技术军官晋升为少校、中校"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt24P1AdjustScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 24) "1" "军官因不胜任现任职务被调任下级职务，其军衔高于新任职务等级编制军衔的最高军衔的，应当调整至新任职务等级编制军衔的最高军衔。")
    "第 24 条第 1 款不胜任调任下级职务时调整军衔前句核验模型。"
    "仅核对第 24 条第 1 款军衔调整义务前句。"
    [.art24IncompetentAdjustment]

@[legal_model] def nvArt24P1AdjustMapping : LegalModel.EnumerationMapping nvArt24P1AdjustScope :=
  nvArt24P1AdjustScope.mapSingleExplicit "军官因不胜任现任职务被调任下级职务，其军衔高于新任职务等级编制军衔的最高军衔的，应当调整至新任职务等级编制军衔的最高军衔。" [.art24IncompetentAdjustment]

@[norm_projection] def nvArt24P1AdjustProjection : LegalModel.EnumerationProjection nvArt24P1AdjustScope :=
  nvArt24P1AdjustMapping.statement .duty "军官"
    (decode := nvArt24P1AdjustMapping.decodeExact "应当调整至新任职务等级编制军衔的最高军衔"
      "军官因不胜任现任职务被调任下级职务，其军衔高于新任职务等级编制军衔的最高军衔的，应当调整至新任职务等级编制军衔的最高军衔。")
    (prerequisites := ["因不胜任现任职务被调任下级职务", "其军衔高于新任职务等级编制军衔的最高军衔"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt24P1AuthScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 24) "1" "调整军衔的批准权限与其原军衔的批准权限相同。")
    "第 24 条第 1 款调整军衔批准权限后句核验模型。"
    "仅核对第 24 条第 1 款批准权限转致后句。"
    [.art24AdjustmentAuthority]

@[legal_model] def nvArt24P1AuthMapping : LegalModel.EnumerationMapping nvArt24P1AuthScope :=
  nvArt24P1AuthScope.mapSingleExplicit "调整军衔的批准权限与其原军衔的批准权限相同。" [.art24AdjustmentAuthority]

@[norm_projection] def nvArt24P1AuthProjection : LegalModel.EnumerationProjection nvArt24P1AuthScope :=
  nvArt24P1AuthMapping.statement .procedure "批准机关"
    (decode := nvArt24P1AuthMapping.decodeExact "调整军衔的批准权限与其原军衔的批准权限相同"
      "调整军衔的批准权限与其原军衔的批准权限相同。")
    (prerequisites := ["调整军衔"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt25P1DemoteScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 25) "1" "军官违犯军纪的，按照中央军事委员会的有关规定，可以给予军衔降级处分。")
    "第 25 条第 1 款违犯军纪给予军衔降级处分前句核验模型。"
    "仅核对第 25 条第 1 款降级处分前句。"
    [.art25DisciplinaryDemotion]

@[legal_model] def nvArt25P1DemoteMapping : LegalModel.EnumerationMapping nvArt25P1DemoteScope :=
  nvArt25P1DemoteScope.mapSingleExplicit "军官违犯军纪的，按照中央军事委员会的有关规定，可以给予军衔降级处分。" [.art25DisciplinaryDemotion]

@[norm_projection] def nvArt25P1DemoteProjection : LegalModel.EnumerationProjection nvArt25P1DemoteScope :=
  nvArt25P1DemoteMapping.statement .permission "有权批准军衔降级的机关"
    (decode := nvArt25P1DemoteMapping.decodeExact "给予军衔降级处分"
      "军官违犯军纪的，按照中央军事委员会的有关规定，可以给予军衔降级处分。")
    (prerequisites := ["军官违犯军纪", "按照中央军事委员会的有关规定"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt25P1AuthScope : LegalModel (List LifecycleSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 25) "1" "军衔降级的批准权限与首次批准授予该级军衔的权限相同。")
    "第 25 条第 1 款军衔降级批准权限后句核验模型。"
    "仅核对第 25 条第 1 款降级批准权限后句。"
    [.art25DemotionAuthority]

@[legal_model] def nvArt25P1AuthMapping : LegalModel.EnumerationMapping nvArt25P1AuthScope :=
  nvArt25P1AuthScope.mapSingleExplicit "军衔降级的批准权限与首次批准授予该级军衔的权限相同。" [.art25DemotionAuthority]

@[norm_projection] def nvArt25P1AuthProjection : LegalModel.EnumerationProjection nvArt25P1AuthScope :=
  nvArt25P1AuthMapping.statement .procedure "军衔降级的批准机关"
    (decode := nvArt25P1AuthMapping.decodeExact "批准权限与首次批准授予该级军衔的权限相同"
      "军衔降级的批准权限与首次批准授予该级军衔的权限相同。")
    (prerequisites := ["给予军衔降级处分"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt25P2Projection : LegalModel.EnumerationProjection nvArt25P2Scope :=
  nvArt25P2Mapping.statement .exemption "少尉军官"
    (decode := nvArt25P2Mapping.decodeExact "不适用军衔降级"
      "军官军衔降级不适用于少尉军官。")
    (prerequisites := ["军官军衔降级"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt26P1Projection : LegalModel.EnumerationProjection nvArt26P1Scope :=
  nvArt26P1Mapping.statement .procedure "被军衔降级的军官"
    (decode := nvArt26P1Mapping.decodeExact "军衔晋级期限按照降级后的军衔等级重新计算"
      "军官军衔降级的，其军衔晋级的期限按照降级后的军衔等级重新计算。")
    (prerequisites := ["军官军衔降级"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt26P2Projection : LegalModel.EnumerationProjection nvArt26P2Scope :=
  nvArt26P2Mapping.statement .permission "有权批准军衔晋级的机关"
    (decode := nvArt26P2Mapping.decodeExact "缩短军衔晋级期限"
      "军官受军衔降级处分后，对所犯错误已经改正并在作战或者工作中有显著成绩的，其军衔晋级的期限可以缩短。")
    (prerequisites := ["军官受军衔降级处分后", "对所犯错误已经改正", "在作战或者工作中有显著成绩"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt29P1Projection : LegalModel.EnumerationProjection nvArt29P1Scope :=
  nvArt29P1Mapping.statement .authority "中央军事委员会"
    (decode := nvArt29P1Mapping.decodeExact "颁布军官军衔的肩章、符号式样和佩带办法"
      "军官军衔的肩章、符号式样和佩带办法，由中央军事委员会颁布。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt30P1Projection : LegalModel.EnumerationProjection nvArt30P1Scope :=
  nvArt30P1Mapping.statement .duty "军官"
    (decode := nvArt30P1Mapping.decodeExact "佩带的肩章、符号必须与其军衔相符"
      "军官佩带的肩章、符号必须与其军衔相符。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt31P1Projection : LegalModel.EnumerationProjection nvArt31P1Scope :=
  nvArt31P1Mapping.statement .other "预备役军官"
    (decode := nvArt31P1Mapping.decodeExact "军衔制度另行规定"
      "预备役军官军衔制度，另行规定。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt32P1Projection : LegalModel.EnumerationProjection nvArt32P1Scope :=
  nvArt32P1Mapping.statement .authority "国务院和中央军事委员会"
    (decode := nvArt32P1Mapping.decodeExact "规定士兵军衔制度"
      "士兵军衔制度，由国务院和中央军事委员会规定。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt33P1Projection : LegalModel.EnumerationProjection nvArt33P1Scope :=
  nvArt33P1Mapping.statement .authority "国务院和中央军事委员会"
    (decode := nvArt33P1Mapping.decodeExact "规定中国人民武装警察部队实行警衔制度的具体办法"
      "中国人民武装警察部队实行警衔制度，具体办法由国务院和中央军事委员会规定。")
    (prerequisites := ["中国人民武装警察部队实行警衔制度"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt34P1Projection : LegalModel.EnumerationProjection nvArt34P1Scope :=
  nvArt34P1Mapping.statement .procedure "人民解放军总参谋部、总政治部"
    (decode := nvArt34P1Mapping.decodeExact "根据本条例制定实施办法，报中央军事委员会批准后施行"
      "人民解放军总参谋部、总政治部根据本条例制定实施办法，报中央军事委员会批准后施行。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt35P1Projection : LegalModel.EnumerationProjection nvArt35P1Scope :=
  nvArt35P1Mapping.statement .effect "本条例"
    (decode := nvArt35P1Mapping.decodeExact "自公布之日起施行"
      "本条例自公布之日起施行。")
    (proceduralTiming := some "自公布之日起")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

end CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.PlaOfficerLifecycle
