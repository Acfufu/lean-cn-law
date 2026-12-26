import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中国人民解放军军官军衔条例》总则、衔级设置与职务等级编制军衔（第1至12条）

## 法源与版别
- 法律标识：`cn_04_012`（1988 年 7 月 1 日第七届全国人大常委会第二次会议通过，
  1994 年 5 月 12 日第八届全国人大常委会第七次会议修正并公布施行）。
- 文本核对：与固定官方镜像 `lexifina/china-law@8cfb75cf`（`法律/中国人民解放军军官军衔条例/第001条.md` 至 `第012条.md`）逐字一致。
- 与既有模块分工：本模块覆盖第一章至第三章第 1 至 12 条；第四章至第八章第 13 至 26、29 至 35 条见同目录
  `PlaOfficerLifecycle.lean`；第 27、28 条保留既有模块 `CnLaw.Semantics.Administrative.PlaOfficerRank.RankLoss` 不动。

## 建模导航与核心边界
1. **第 1–4 条（总则、立法目的、军衔属性与服役性质分类）**：刻画宪法与兵役法依据、三化建设目标、
   等级/身份/荣誉三重属性，以及现役军官军衔与预备役军官军衔二分结构。
2. **第 5 条（上下级判定与职务隶属反转例外）**：军衔高者一般为上级；军衔高者在职务上隶属于军衔低者时，
   职务高者为上级；同衔且未成立职务隶属关系时正文未规定，保持 `.unspecified`，职务隶属事实未核定时保持 `.undetermined`。
3. **第 6 条（转预备役与退役冠名及保留）**：现役军官转入预备役冠以“预备役”；退役保留军衔并冠以“退役”。
4. **第 7–8 条（三等十级与军种/专业技术区分）**：将官 3 级、校官 4 级、尉官 3 级与整数 1..10 构成双射；
   专业技术军官限 9 级（排除上将）并冠以“专业技术”，海军、空军军官分别冠以“海军”“空军”。
5. **第 9–12 条（职务等级编制军衔、军委主席不授衔与编制区间交错）**：
   - 第 10 条明确中央军委实行主席负责制、**中央军委主席不授予军衔**，副主席与委员均为上将；
   - 第 11 条 14 个军事/政治/后勤职务中，证明“副大军区职”与“正军职”共享完全相同的两级集合 `{少将, 中将}`，
     “正连职”与“副连职”共享完全相同的两级集合 `{中尉, 上尉}`，仅主次列举顺序互换；
   - 第 12 条专业技术高、中、初三级职务区间高度交错，证明 `中校` 与 `少校` 同时落入全部三个技术职务等级，而 `上将` 均不落入。
-/

namespace CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.PlaOfficerGradesAndPosts

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel

/-! ## 第一章 总则（第1至6条） -/

/-- 第 1 条：制定依据核验要件（宪法依据与兵役法依据）。 -/
@[legal_model] structure LegalBasisFacts where
  constitutionBasis : FactStatus
  militaryServiceLawBasis : FactStatus
  deriving DecidableEq, Repr

/-- 第 1 条：根据《中华人民共和国宪法》和《中华人民共和国兵役法》的有关规定制定。 -/
@[legal_model] def art1LegalBasisModel : LegalModel (LegalBasisFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 1, "1"⟩ "根据《中华人民共和国宪法》和《中华人民共和国兵役法》的有关规定，制定本条例。")
    "本条例以宪法与兵役法有关规定为双重制定依据，须同时核验两项法源依据。"
    "仅刻画制定依据核对模型，不代替具体规范的合宪性或合法性审查。"
    (fun f => f.constitutionBasis.and f.militaryServiceLawBasis)
    (externalFacts := ["是否核实本条例条款对应的宪法与兵役法依据。"])

/-- 第 1 条两项法源依据为严格合取：全称刻画成立、否定与未决保真（缺一否定，其余成立而一项未决保持未决）。 -/
theorem art1_legal_basis_conjunction (f : LegalBasisFacts) :
    (art1LegalBasisModel.expected f = .established ↔
      f.constitutionBasis = .established ∧ f.militaryServiceLawBasis = .established) ∧
    (art1LegalBasisModel.expected f = .negated ↔
      f.constitutionBasis = .negated ∨ f.militaryServiceLawBasis = .negated) ∧
    art1LegalBasisModel.expected ⟨.established, .undetermined⟩ = .undetermined ∧
    art1LegalBasisModel.expected ⟨.undetermined, .established⟩ = .undetermined := by
  refine ⟨FactStatus.and_eq_established_iff _ _, ?_, rfl, rfl⟩
  cases f with
  | mk c m => cases c <;> cases m <;> decide

/-- 第 2 条：实行军官军衔制度的法定目标要件。 -/
@[legal_model] structure SystemPurposeFacts where
  strengthenConstruction : FactStatus
  facilitateCommandAndMgmt : FactStatus
  enhanceResponsibilityAndHonor : FactStatus
  deriving DecidableEq, Repr

/-- 第 2 条：加强革命化、现代化、正规化建设，有利于指挥和管理，增强责任心和荣誉感。 -/
@[legal_model] def art2PurposeModel : LegalModel (SystemPurposeFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 2, "1"⟩ "为加强中国人民解放军的革命化、现代化、正规化建设，有利于军队的指挥和管理，增强军官的责任心和荣誉感，实行军官军衔制度。")
    "实行军官军衔制度服务于三化建设、军队指挥管理以及军官责任心和荣誉感三项并行目标。"
    "属总则立法目的框架，不直接创设具体授衔或晋级资格。"
    (fun f => FactStatus.all [f.strengthenConstruction, f.facilitateCommandAndMgmt, f.enhanceResponsibilityAndHonor])
    (externalFacts := ["制度措施是否契合三项法定目标要素。"])

/-- 第 2 条三项目标要素全称三态刻画（成立、否定与未决保真）。 -/
theorem art2_purpose_conjunction (f : SystemPurposeFacts) :
    (art2PurposeModel.expected f = .established ↔
      f.strengthenConstruction = .established ∧
      f.facilitateCommandAndMgmt = .established ∧
      f.enhanceResponsibilityAndHonor = .established) ∧
    (art2PurposeModel.expected f = .negated ↔
      f.strengthenConstruction = .negated ∨
      f.facilitateCommandAndMgmt = .negated ∨
      f.enhanceResponsibilityAndHonor = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art2PurposeModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art2PurposeModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 3 条：军官军衔的三重法定属性要件。 -/
@[legal_model] structure RankNatureFacts where
  distinguishesGrade : FactStatus
  signifiesIdentityTitleAndInsignia : FactStatus
  stateHonor : FactStatus
  deriving DecidableEq, Repr

/-- 第 3 条：军官军衔是区分军官等级、表明军官身份的称号、标志和国家给予军官的荣誉。 -/
@[legal_model] def art3RankNatureModel : LegalModel (RankNatureFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 3, "1"⟩ "军官军衔是区分军官等级、表明军官身份的称号、标志和国家给予军官的荣誉。")
    "军官军衔兼具区分等级、表明身份的称号标志以及国家授予的荣誉三项核心属性。"
    "仅刻画军衔法律定性，不替代具体待遇或指挥权限规定。"
    (fun f => FactStatus.all [f.distinguishesGrade, f.signifiesIdentityTitleAndInsignia, f.stateHonor])
    (externalFacts := ["待识别称号标志是否具备三项法定军衔属性。"])

/-- 第 3 条三重法律属性全称三态刻画（成立、否定与未决保真）。 -/
theorem art3_rank_nature_iff (f : RankNatureFacts) :
    (art3RankNatureModel.expected f = .established ↔
      f.distinguishesGrade = .established ∧
      f.signifiesIdentityTitleAndInsignia = .established ∧
      f.stateHonor = .established) ∧
    (art3RankNatureModel.expected f = .negated ↔
      f.distinguishesGrade = .negated ∨
      f.signifiesIdentityTitleAndInsignia = .negated ∨
      f.stateHonor = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art3RankNatureModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art3RankNatureModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 4 条明列的按服役性质划分的两类军官军衔。 -/
@[legal_model, legal_non_action] inductive ServiceNature where
  /-- 现役军官军衔。 -/
  | active
  /-- 预备役军官军衔。 -/
  | reserve
  deriving DecidableEq, Repr

/-- 第 4 条：军官军衔按照军官的服役性质分为现役军官军衔和预备役军官军衔。 -/
@[legal_model] def art4ServiceNaturesModel : LegalModel (List ServiceNature) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 4, "1"⟩ "军官军衔按照军官的服役性质分为现役军官军衔和预备役军官军衔。")
    "军官军衔按服役性质二分为现役军官军衔与预备役军官军衔。"
    "预备役军官军衔制度另依第 31 条规定，本条例第二至七章仅规范现役军官军衔。"
    [.active, .reserve]

@[legal_model] def art4ServiceNatureMap : EnumerationMapping art4ServiceNaturesModel :=
  art4ServiceNaturesModel.mapAtoms [("现役军官军衔", .active), ("预备役军官军衔", .reserve)]

/-- 第 4 条分流判定：仅现役军官军衔直接适用本条例现役军官各章规则，预备役另行规定。 -/
@[legal_model] def art4GovernedByActiveChaptersModel : LegalModel (Option ServiceNature → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 4, "1"⟩ "军官军衔按照军官的服役性质分为现役军官军衔和预备役军官军衔。")
    "现役军官军衔直接落入本条例现役军官章节；预备役军官军衔不直接适用现役军官章节；服役性质未核定时保持未决。"
    "结合第 31 条与各章标题明确作用域边界。"
    (fun s? => match s? with
      | some .active => .established
      | some .reserve => .negated
      | none => .undetermined)
    (supporting := [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 31, "1"⟩ "预备役军官军衔制度，另行规定。") "第 31 条明示预备役军官军衔另行规定。"])
    (externalFacts := ["军官服役性质核定结果。"])

/-- 第 4 条服役性质分流完整刻画现役成立、预备役排除与未知未决三态。 -/
theorem art4_active_chapters_partition :
    art4GovernedByActiveChaptersModel.expected (some .active) = .established ∧
    art4GovernedByActiveChaptersModel.expected (some .reserve) = .negated ∧
    art4GovernedByActiveChaptersModel.expected none = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 第二章 现役军官军衔等级的设置（第7至8条，前置定义供第5、6条及后续章节共用） -/

/-- 第 7 条明列的军官军衔三等。 -/
@[legal_model, legal_non_action] inductive OfficerTier where
  /-- 将官。 -/
  | general
  /-- 校官。 -/
  | field
  /-- 尉官。 -/
  | company
  deriving DecidableEq, Repr

/-- 第 7 条明列的军官军衔十级（由高至低）。 -/
@[legal_model, legal_non_action] inductive OfficerRank where
  /-- 上将。 -/
  | shangjiang
  /-- 中将。 -/
  | zhongjiang
  /-- 少将。 -/
  | shaojiang
  /-- 大校。 -/
  | daxiao
  /-- 上校。 -/
  | shangxiao
  /-- 中校。 -/
  | zhongxiao
  /-- 少校。 -/
  | shaoxiao
  /-- 上尉。 -/
  | shangwei
  /-- 中尉。 -/
  | zhongwei
  /-- 少尉。 -/
  | shaowei
  deriving DecidableEq, Repr

/-- 第 7 条十级军官军衔的数值编码（少尉 = 1 至 上将 = 10，严格保序）。 -/
@[legal_model] def officerRankLevel : OfficerRank → Nat
  | .shangjiang => 10
  | .zhongjiang => 9
  | .shaojiang => 8
  | .daxiao => 7
  | .shangxiao => 6
  | .zhongxiao => 5
  | .shaoxiao => 4
  | .shangwei => 3
  | .zhongwei => 2
  | .shaowei => 1

/-- 第 7 条十级军官军衔所属的三等划分。 -/
@[legal_model] def officerRankTier : OfficerRank → OfficerTier
  | .shangjiang | .zhongjiang | .shaojiang => .general
  | .daxiao | .shangxiao | .zhongxiao | .shaoxiao => .field
  | .shangwei | .zhongwei | .shaowei => .company

/-- 第 7 条：军官军衔三等清单。 -/
@[legal_model] def art7TiersModel : LegalModel (List OfficerTier) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 7, "1"⟩ "军官军衔设下列三等十级：\n（一）将官：上将、中将、少将；\n（二）校官：大校、上校、中校、少校；\n（三）尉官：上尉、中尉、少尉。")
    "军官军衔分为将官、校官、尉官三等。"
    "不含士兵或文职干部级别。"
    [.general, .field, .company]

@[legal_model] def art7TierMap : EnumerationMapping art7TiersModel :=
  art7TiersModel.mapAtoms [("将官", .general), ("校官", .field), ("尉官", .company)]

/-- 第 7 条：军官军衔十级清单。 -/
@[legal_model] def art7RanksModel : LegalModel (List OfficerRank) :=
  art7TiersModel.withExpected
    [.shangjiang, .zhongjiang, .shaojiang,
     .daxiao, .shangxiao, .zhongxiao, .shaoxiao,
     .shangwei, .zhongwei, .shaowei]
    "军官军衔由高至低设上将至少尉共十级。"
    "1994 年修正案删除了原一级上将，形成现行三等十级结构。"

@[legal_model] def art7RankMap : EnumerationMapping art7RanksModel :=
  art7RanksModel.mapAtoms
    [("上将", .shangjiang), ("中将", .zhongjiang), ("少将", .shaojiang),
     ("大校", .daxiao), ("上校", .shangxiao), ("中校", .zhongxiao), ("少校", .shaoxiao),
     ("上尉", .shangwei), ("中尉", .zhongwei), ("少尉", .shaowei)]

/-- 第 7 条：十级军衔与等次、序号的完整绑定模型。 -/
@[legal_model] def art7HierarchyModel : LegalModel (OfficerRank → OfficerTier × Nat) :=
  art7TiersModel.withExpected
    (fun r => (officerRankTier r, officerRankLevel r))
    "每级军衔唯一归属将、校、尉三等之一，并按由低至高依次编号 1 至 10。"
    "数值仅用于严格比较军衔高低，不代表薪资或任职年限。"

/-- 第 7 条全称双射与三等划分定理：1 至 10 恰好一一对应十级军衔，且同时精确约束等次与等级两分量。 -/
theorem art7_ten_ranks_bijection_and_tiers (n : Nat) :
    ((∃ r : OfficerRank, (art7HierarchyModel.expected r).2 = n) ↔ 1 ≤ n ∧ n ≤ 10) ∧
    (∀ r s : OfficerRank, officerRankLevel r = officerRankLevel s ↔ r = s) ∧
    (∀ r : OfficerRank,
      ((art7HierarchyModel.expected r).1 = .general ↔ 8 ≤ (art7HierarchyModel.expected r).2) ∧
      ((art7HierarchyModel.expected r).1 = .field ↔
        4 ≤ (art7HierarchyModel.expected r).2 ∧ (art7HierarchyModel.expected r).2 ≤ 7) ∧
      ((art7HierarchyModel.expected r).1 = .company ↔ (art7HierarchyModel.expected r).2 ≤ 3)) := by
  refine ⟨?_, ?_, ?_⟩
  · constructor
    · rintro ⟨r, rfl⟩
      cases r <;> decide
    · intro h
      have hn : n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 ∨
          n = 6 ∨ n = 7 ∨ n = 8 ∨ n = 9 ∨ n = 10 := by omega
      rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
      · exact ⟨.shaowei, rfl⟩
      · exact ⟨.zhongwei, rfl⟩
      · exact ⟨.shangwei, rfl⟩
      · exact ⟨.shaoxiao, rfl⟩
      · exact ⟨.zhongxiao, rfl⟩
      · exact ⟨.shangxiao, rfl⟩
      · exact ⟨.daxiao, rfl⟩
      · exact ⟨.shaojiang, rfl⟩
      · exact ⟨.zhongjiang, rfl⟩
      · exact ⟨.shangjiang, rfl⟩
  · intro r s
    cases r <;> cases s <;> decide
  · intro r
    cases r <;> decide

/-! ## 续第一章：第 5 条（上下级判定）与第 6 条（转预备役与退役冠名） -/

/-- 第 5 条上下级判定结果（技术结果类型，区分先者为上级、后者为上级、正文未规定及事实未决）。 -/
@[legal_auxiliary "第5条上下级判定函数的结构化输出，非条文闭合词表"]
inductive SuperiorityOutcome where
  | firstSuperior
  | secondSuperior
  | unspecified
  | undetermined
  deriving DecidableEq, Repr

/-- 第 5 条上下级判定输入：两名军官的军衔及“军衔高者在职务上是否隶属于军衔低者”的三态事实。 -/
@[legal_model] structure SuperiorityInput where
  firstRank : OfficerRank
  secondRank : OfficerRank
  /-- 军衔高者在职务上是否隶属于军衔低者（当二者军衔不同时参与判定）。 -/
  higherRankSubordinateInDuty : FactStatus
  deriving DecidableEq, Repr

/-- 第 5 条：军衔高者一般为上级；军衔高者在职务上隶属于军衔低者时，职务高者（即军衔低者）为上级；
同衔且无明文规则时返回 `.unspecified`；职务隶属未核定时返回 `.undetermined`。 -/
@[legal_model] def art5SuperiorityModel : LegalModel (SuperiorityInput → SuperiorityOutcome) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 5, "1"⟩ "军衔高的军官对军衔低的军官，军衔高的为上级。当军衔高的军官在职务上隶属于军衔低的军官时，职务高的为上级。")
    "军衔不等时，若未成立职务逆向隶属则军衔高者为上级，若成立逆向职务隶属则职务高者（军衔低者）为上级，隶属未决则保持未决；同衔情形正文未规定，保持未明示。"
    "严格依本条原文，不擅自以任职资历填补同衔上下级空白。"
    (fun i =>
      let l1 := officerRankLevel i.firstRank
      let l2 := officerRankLevel i.secondRank
      if l2 < l1 then
        match i.higherRankSubordinateInDuty with
        | .established => .secondSuperior
        | .negated => .firstSuperior
        | .undetermined => .undetermined
      else if l1 < l2 then
        match i.higherRankSubordinateInDuty with
        | .established => .firstSuperior
        | .negated => .secondSuperior
        | .undetermined => .undetermined
      else
        .unspecified)
    (externalFacts := ["两名军官的现行军衔及是否存在逆向职务隶属关系。"])

/-- 第 5 条核心性质：双向刻画军衔高低时的职务隶属反转、同衔正文未规定，以及隶属事实未决保真。 -/
theorem art5_duty_override_and_equal_rank_silence (a b : OfficerRank) :
    (officerRankLevel b < officerRankLevel a →
      art5SuperiorityModel.expected ⟨a, b, .negated⟩ = .firstSuperior ∧
      art5SuperiorityModel.expected ⟨a, b, .established⟩ = .secondSuperior ∧
      art5SuperiorityModel.expected ⟨a, b, .undetermined⟩ = .undetermined) ∧
    (officerRankLevel a < officerRankLevel b →
      art5SuperiorityModel.expected ⟨a, b, .negated⟩ = .secondSuperior ∧
      art5SuperiorityModel.expected ⟨a, b, .established⟩ = .firstSuperior ∧
      art5SuperiorityModel.expected ⟨a, b, .undetermined⟩ = .undetermined) ∧
    (∀ sub : FactStatus, art5SuperiorityModel.expected ⟨a, a, sub⟩ = .unspecified) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h
    simp [art5SuperiorityModel, LegalModel.literal, h]
  · intro h
    have hnot : ¬ officerRankLevel b < officerRankLevel a := Nat.not_lt.mpr (Nat.le_of_lt h)
    simp [art5SuperiorityModel, LegalModel.literal, h, hnot]
  · intro sub
    simp [art5SuperiorityModel, LegalModel.literal]

/-- 第 6 条明列的现役军官两类去向。 -/
@[legal_model, legal_non_action] inductive PostActiveTransition where
  /-- 转入预备役。 -/
  | transferToReserve
  /-- 退役。 -/
  | retire
  deriving DecidableEq, Repr

/-- 第 6 条：现役军官两类去向列表。 -/
@[legal_model] def art6TransitionsModel : LegalModel (List PostActiveTransition) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 6, "1"⟩ "现役军官转入预备役的，在其军衔前冠以“预备役”。现役军官退役的，其军衔予以保留，在其军衔前冠以“退役”。")
    "第 6 条分别规定现役军官转入预备役与退役两种状态转换后的军衔冠名规则。"
    "不涵盖开除军籍、取消军衔或犯罪剥夺军衔情形（见第 27、28 条）。"
    [.transferToReserve, .retire]

@[legal_model] def art6TransitionMap : EnumerationMapping art6TransitionsModel :=
  art6TransitionsModel.mapAtoms [("转入预备役", .transferToReserve), ("退役", .retire)]

/-- 第 6 条冠名与保留结果。 -/
@[legal_model] structure Art6RankStatusResult where
  rankRetained : FactStatus
  prefixText : Option String
  deriving DecidableEq, Repr

/-- 第 6 条：现役军官转入预备役冠以“预备役”；退役保留其军衔并冠以“退役”。 -/
@[legal_model] def art6TransitionRuleModel :
    LegalModel (FactStatus → PostActiveTransition → Art6RankStatusResult) :=
  art6TransitionsModel.withExpected
    (fun activeOfficer tr =>
      match activeOfficer with
      | .established =>
        match tr with
        | .transferToReserve => ⟨.established, some "预备役"⟩
        | .retire => ⟨.established, some "退役"⟩
      | .negated => ⟨.negated, none⟩
      | .undetermined => ⟨.undetermined, none⟩)
    "确认现役军官身份后，转入预备役在原军衔前冠以“预备役”，退役保留军衔并冠以“退役”；现役身份未核定保持未决。"
    "仅反映第 6 条正面规则；退役后犯罪剥夺军衔另见第 28 条第 2 款。"

/-- 第 6 条冠名区分与前置现役身份门控定理。 -/
theorem art6_reserve_and_retired_prefixes :
    art6TransitionRuleModel.expected .established .transferToReserve = ⟨.established, some "预备役"⟩ ∧
    art6TransitionRuleModel.expected .established .retire = ⟨.established, some "退役"⟩ ∧
    (∀ tr, art6TransitionRuleModel.expected .undetermined tr = ⟨.undetermined, none⟩) ∧
    (∀ tr, art6TransitionRuleModel.expected .negated tr = ⟨.negated, none⟩) := by
  refine ⟨rfl, rfl, ?_, ?_⟩ <;> intro tr <;> cases tr <;> rfl

/-! ## 续第二章：第 8 条（军官类别、海军/空军与专业技术冠名及上将排除） -/

/-- 第 8 条明列的军官分类与军种区分。 -/
@[legal_model, legal_non_action] inductive OfficerCategory where
  /-- 陆军（无冠名）军事、政治、后勤军官。 -/
  | milPolLogGeneral
  /-- 海军军事、政治、后勤军官（冠以“海军”）。 -/
  | navy
  /-- 空军军事、政治、后勤军官（冠以“空军”）。 -/
  | airForce
  /-- 专业技术军官（冠以“专业技术”，不含上将）。 -/
  | specializedTechnical
  deriving DecidableEq, Repr

/-- 第 8 条：军官分类与冠名主体清单。 -/
@[legal_model] def art8CategoriesModel : LegalModel (List OfficerCategory) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 8, "1"⟩ "军官军衔依照下列规定区分：\n（一）军事、政治、后勤军官：上将、中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。\n海军、空军军官在军衔前分别冠以“海军”、“空军”。\n（二）专业技术军官：中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。在军衔前冠以“专业技术”。")
    "第 8 条区分军事/政治/后勤军官（含海军、空军冠名）与专业技术军官，并限定专业技术军官最高军衔为中将。"
    "按 1994 年条例原文，不含后期改革增设军种的冠名扩展。"
    [.milPolLogGeneral, .navy, .airForce, .specializedTechnical]

@[legal_model] def art8CategoryMap : EnumerationMapping art8CategoriesModel :=
  art8CategoriesModel.mapAtoms
    [("军事、政治、后勤军官", .milPolLogGeneral),
     ("海军", .navy),
     ("空军", .airForce),
     ("专业技术军官", .specializedTechnical)]

/-- 第 8 条合并引文逐句对照项（补齐引导句与“在军衔前冠以‘专业技术’”分句）。 -/
@[legal_model, legal_non_action] inductive Art8CombinedClause where
  | lead
  | milPolLogLine
  | navyAirPrefixLine
  | techRanksSentence
  | techPrefixSentence
  deriving DecidableEq, Repr

@[legal_model] def art8CombinedClausesScope : LegalModel (List Art8CombinedClause) :=
  art8CategoriesModel.withExpected
    [.lead, .milPolLogLine, .navyAirPrefixLine, .techRanksSentence, .techPrefixSentence]
    "第 8 条完整条文引导句及两项分句逐字对照范围。"
    "覆盖 `art8CategoriesModel` 合并引文中的全部五个原文分句。"

@[legal_model] def art8CombinedClausesMap : EnumerationMapping art8CombinedClausesScope :=
  art8CombinedClausesScope.mapAtoms
    [("军官军衔依照下列规定区分：", .lead),
     ("（一）军事、政治、后勤军官：上将、中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。", .milPolLogLine),
     ("海军、空军军官在军衔前分别冠以“海军”、“空军”。", .navyAirPrefixLine),
     ("（二）专业技术军官：中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。", .techRanksSentence),
     ("在军衔前冠以“专业技术”。", .techPrefixSentence)]

/-- 第 8 条结果：该类别军官是否可设该军衔及法定前置冠名。 -/
@[legal_model] structure Art8ClassificationResult where
  rankPermitted : Bool
  prefixText : Option String
  deriving DecidableEq, Repr

/-- 第 8 条：判定某类军官是否允许设置某级军衔及法定冠名。 -/
@[legal_model] def art8ClassificationModel :
    LegalModel (OfficerCategory → OfficerRank → Art8ClassificationResult) :=
  art8CategoriesModel.withExpected
    (fun cat rank =>
      match cat with
      | .milPolLogGeneral => ⟨true, none⟩
      | .navy => ⟨true, some "海军"⟩
      | .airForce => ⟨true, some "空军"⟩
      | .specializedTechnical => ⟨rank != .shangjiang, some "专业技术"⟩)
    "军事/政治/后勤军官覆盖全部十级（海军、空军分别冠以“海军”“空军”）；专业技术军官冠以“专业技术”且排除上将（仅九级）。"
    "仅依第 8 条原文设定合法衔级与冠名，不替代后续军兵种改革单行规定。"

/-- 第 8 条全称双分量定理：精确刻画全部四类军官与十级军衔的允许状态及法定冠名（专业技术仅排除上将）。 -/
theorem art8_technical_officer_excludes_shangjiang_only (cat : OfficerCategory) (r : OfficerRank) :
    ((art8ClassificationModel.expected .specializedTechnical r).rankPermitted = true ↔
      r ≠ .shangjiang) ∧
    (art8ClassificationModel.expected cat r =
      match cat with
      | .milPolLogGeneral => ⟨true, none⟩
      | .navy => ⟨true, some "海军"⟩
      | .airForce => ⟨true, some "空军"⟩
      | .specializedTechnical => ⟨r != .shangjiang, some "专业技术"⟩) := by
  cases cat <;> cases r <;> decide

/-! ## 第三章 现役军官职务等级编制军衔（第9至12条） -/

/-- 第 9 条：军官职务等级编制军衔基本原则的核验模型。 -/
@[legal_model] structure PostBasedEstablishmentFacts where
  isPlaActiveOfficer : FactStatus
  postGradeDetermined : FactStatus
  withinPostRankBand : FactStatus
  deriving DecidableEq, Repr

/-- 第 9 条：人民解放军实行军官职务等级编制军衔。 -/
@[legal_model] def art9PostEstablishmentModel :
    LegalModel (PostBasedEstablishmentFacts → FactStatus) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 9, "1"⟩ "人民解放军实行军官职务等级编制军衔。")
    "现役军官授衔遵循职务等级编制军衔制度，要求核定军官身份、职务等级且军衔落入对应编制幅度。"
    "具体幅度由第 10 至 12 条规定；不含军委主席不授衔的特别规定。"
    (fun f => FactStatus.all [f.isPlaActiveOfficer, f.postGradeDetermined, f.withinPostRankBand])
    (externalFacts := ["现役军官身份、核定职务等级及是否处于编制幅度内。"])

/-- 第 9 条三要素合取全称三态充要定理（成立、否定与未决保真）。 -/
theorem art9_post_establishment_iff (f : PostBasedEstablishmentFacts) :
    (art9PostEstablishmentModel.expected f = .established ↔
      f.isPlaActiveOfficer = .established ∧
      f.postGradeDetermined = .established ∧
      f.withinPostRankBand = .established) ∧
    (art9PostEstablishmentModel.expected f = .negated ↔
      f.isPlaActiveOfficer = .negated ∨
      f.postGradeDetermined = .negated ∨
      f.withinPostRankBand = .negated) := by
  have hand : ∀ a b : FactStatus, a.and b = .negated ↔ a = .negated ∨ b = .negated :=
    fun a b => by cases a <;> cases b <;> decide
  have hall : ∀ xs : List FactStatus, FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    intro xs; induction xs with
    | nil => decide
    | cons x xs ih => simp [FactStatus.all, hand, ih, eq_comm]
  constructor
  · simp only [art9PostEstablishmentModel, LegalModel.literal, FactStatus.all_eq_established_iff,
      List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq]
  · simp only [art9PostEstablishmentModel, LegalModel.literal, hall, List.mem_cons, List.not_mem_nil, or_false,
      eq_comm]

/-- 第 10 条明列的中央军事委员会三类职务。 -/
@[legal_model, legal_non_action] inductive CmcOffice where
  /-- 中央军事委员会主席（不授予军衔）。 -/
  | chairman
  /-- 中央军事委员会副主席（编制军衔为上将）。 -/
  | viceChairman
  /-- 中央军事委员会委员（编制军衔为上将）。 -/
  | member
  deriving DecidableEq, Repr

/-- 第 10 条：中央军事委员会三类职务清单。 -/
@[legal_model] def art10CmcOfficesModel : LegalModel (List CmcOffice) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 10, "1"⟩ "中华人民共和国中央军事委员会领导全国武装力量。中央军事委员会实行主席负责制。中央军事委员会主席不授予军衔。")
    "第 10 条列举中央军事委员会主席、副主席与委员三类职务。"
    "第一款确立军委主席负责制与主席不授予军衔原则；第二、三款分别规定副主席与委员编制军衔为上将。"
    [.chairman, .viceChairman, .member]
    (methods := [.literal, .systematic])
    (supporting :=
      [.related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 10, "2"⟩ "中央军事委员会副主席的职务等级编制军衔为上将。") "第二款规定副主席编制军衔为上将。",
       .related (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 10, "3"⟩ "中央军事委员会委员的职务等级编制军衔为上将。") "第三款规定委员编制军衔为上将。"])

@[legal_model] def art10CmcOfficeMap : EnumerationMapping art10CmcOfficesModel :=
  art10CmcOfficesModel.mapAtoms
    [("中央军事委员会主席", .chairman),
     ("中央军事委员会副主席", .viceChairman),
     ("中央军事委员会委员", .member)]

/-- 第 10 条：中央军委各职务的编制军衔（主席返回 `none` 表示依法不授予军衔，副主席和委员返回 `some .shangjiang`）。 -/
@[legal_model] def art10CmcRankModel : LegalModel (CmcOffice → Option OfficerRank) :=
  art10CmcOfficesModel.withExpected
    (fun office => match office with
      | .chairman => none
      | .viceChairman | .member => some .shangjiang)
    "中央军事委员会主席不授予军衔；副主席与委员的职务等级编制军衔均为单一军衔上将。"
    "`none` 明确表示法定不授衔规则，而非证据缺失。"

/-- 第 10 条核心定理：中央军委三类职务中，当且仅当为主席时不授予军衔，副主席与委员均唯一编制为上将。 -/
theorem art10_cmc_chairman_no_rank_others_shangjiang (o : CmcOffice) :
    (art10CmcRankModel.expected o = none ↔ o = .chairman) ∧
    (art10CmcRankModel.expected o = some .shangjiang ↔ o = .viceChairman ∨ o = .member) := by
  cases o <;> decide

/-- 第 11 条明列的 14 个军事、政治、后勤军官职务等级。 -/
@[legal_model, legal_non_action] inductive MilitaryPost where
  /-- 人民解放军总参谋长、总政治部主任。 -/
  | chiefOfStaffOrGpdDirector
  /-- 正大军区职。 -/
  | theaterLeaderFull
  /-- 副大军区职。 -/
  | theaterLeaderDeputy
  /-- 正军职。 -/
  | corpsFull
  /-- 副军职。 -/
  | corpsDeputy
  /-- 正师职。 -/
  | divisionFull
  /-- 副师职（正旅职）。 -/
  | divisionDeputyOrBrigadeFull
  /-- 正团职（副旅职）。 -/
  | regimentFullOrBrigadeDeputy
  /-- 副团职。 -/
  | regimentDeputy
  /-- 正营职。 -/
  | battalionFull
  /-- 副营职。 -/
  | battalionDeputy
  /-- 正连职。 -/
  | companyFull
  /-- 副连职。 -/
  | companyDeputy
  /-- 排职。 -/
  | platoon
  deriving DecidableEq, Repr

/-- 第 11 条全部 14 个军事、政治、后勤军官职务等级清单。 -/
@[legal_model] def art11MilitaryPostsModel : LegalModel (List MilitaryPost) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 11, "1"⟩ "军事、政治、后勤军官实行下列职务等级编制军衔：\n人民解放军总参谋长、总政治部主任：上将；\n正大军区职：上将、中将；\n副大军区职：中将、少将；\n正军职：少将、中将；\n副军职：少将、大校；\n正师职：大校、少将；\n副师职（正旅职）：上校、大校；\n正团职（副旅职）：上校、中校；\n副团职：中校、少校；\n正营职：少校、中校；\n副营职：上尉、少校；\n正连职：上尉、中尉；\n副连职：中尉、上尉；\n排职：少尉、中尉。")
    "第 11 条按职务由高至低列出 14 个军事、政治、后勤军官职务等级及其编制军衔。"
    "逐字保留 1994 年修正版职务称谓，不擅自映射后期军改职级称谓。"
    [.chiefOfStaffOrGpdDirector, .theaterLeaderFull, .theaterLeaderDeputy,
     .corpsFull, .corpsDeputy, .divisionFull, .divisionDeputyOrBrigadeFull,
     .regimentFullOrBrigadeDeputy, .regimentDeputy, .battalionFull,
     .battalionDeputy, .companyFull, .companyDeputy, .platoon]

@[legal_model] def art11MilitaryPostMap : EnumerationMapping art11MilitaryPostsModel :=
  art11MilitaryPostsModel.mapAtoms
    [("人民解放军总参谋长、总政治部主任", .chiefOfStaffOrGpdDirector),
     ("正大军区职", .theaterLeaderFull),
     ("副大军区职", .theaterLeaderDeputy),
     ("正军职", .corpsFull),
     ("副军职", .corpsDeputy),
     ("正师职", .divisionFull),
     ("副师职（正旅职）", .divisionDeputyOrBrigadeFull),
     ("正团职（副旅职）", .regimentFullOrBrigadeDeputy),
     ("副团职", .regimentDeputy),
     ("正营职", .battalionFull),
     ("副营职", .battalionDeputy),
     ("正连职", .companyFull),
     ("副连职", .companyDeputy),
     ("排职", .platoon)]

/-- 第 11 条单个职务的编制军衔结构：同时保留原文列举主衔（首列）、最低军衔与最高军衔。 -/
@[legal_model] structure PostRankBand where
  primaryListed : OfficerRank
  minRank : OfficerRank
  maxRank : OfficerRank
  deriving DecidableEq, Repr

/-- 第 11 条各军事、政治、后勤职务的编制军衔（含原文首列基准衔及精确最低/最高边界）。 -/
@[legal_model] def militaryPostBand : MilitaryPost → PostRankBand
  | .chiefOfStaffOrGpdDirector => ⟨.shangjiang, .shangjiang, .shangjiang⟩
  | .theaterLeaderFull => ⟨.shangjiang, .zhongjiang, .shangjiang⟩
  | .theaterLeaderDeputy => ⟨.zhongjiang, .shaojiang, .zhongjiang⟩
  | .corpsFull => ⟨.shaojiang, .shaojiang, .zhongjiang⟩
  | .corpsDeputy => ⟨.shaojiang, .daxiao, .shaojiang⟩
  | .divisionFull => ⟨.daxiao, .daxiao, .shaojiang⟩
  | .divisionDeputyOrBrigadeFull => ⟨.shangxiao, .shangxiao, .daxiao⟩
  | .regimentFullOrBrigadeDeputy => ⟨.shangxiao, .zhongxiao, .shangxiao⟩
  | .regimentDeputy => ⟨.zhongxiao, .shaoxiao, .zhongxiao⟩
  | .battalionFull => ⟨.shaoxiao, .shaoxiao, .zhongxiao⟩
  | .battalionDeputy => ⟨.shangwei, .shangwei, .shaoxiao⟩
  | .companyFull => ⟨.shangwei, .zhongwei, .shangwei⟩
  | .companyDeputy => ⟨.zhongwei, .zhongwei, .shangwei⟩
  | .platoon => ⟨.shaowei, .shaowei, .zhongwei⟩

/-- 第 11 条：军事、政治、后勤军官职务等级编制军衔绑定模型。 -/
@[legal_model] def art11MilitaryPostBandModel : LegalModel (MilitaryPost → PostRankBand) :=
  art11MilitaryPostsModel.withExpected
    militaryPostBand
    "总参谋长、总政治部主任为单一上将编制；其余 13 个职务均为相邻两级编制，并区分首列基准军衔与次列辅助军衔。"
    "首列顺序如实记录条文列举次序，最低/最高军衔用于第 20 条提前晋升与第 24 条下调调整。"

/-- 第 11 条结构定理：所有职务区间合法有序；仅总参谋长/总政治部主任为单一军衔；
且“副大军区职与正军职”“正连职与副连职”两对上下级职务具有完全相同的最低—最高军衔区间，仅首列基准衔互换。 -/
theorem art11_band_properties (p : MilitaryPost) :
    (officerRankLevel (art11MilitaryPostBandModel.expected p).minRank ≤
      officerRankLevel (art11MilitaryPostBandModel.expected p).maxRank) ∧
    ((art11MilitaryPostBandModel.expected p).minRank = (art11MilitaryPostBandModel.expected p).maxRank ↔
      p = .chiefOfStaffOrGpdDirector) ∧
    ((militaryPostBand .theaterLeaderDeputy).minRank = (militaryPostBand .corpsFull).minRank ∧
     (militaryPostBand .theaterLeaderDeputy).maxRank = (militaryPostBand .corpsFull).maxRank ∧
     (militaryPostBand .theaterLeaderDeputy).primaryListed ≠ (militaryPostBand .corpsFull).primaryListed) ∧
    ((militaryPostBand .companyFull).minRank = (militaryPostBand .companyDeputy).minRank ∧
     (militaryPostBand .companyFull).maxRank = (militaryPostBand .companyDeputy).maxRank ∧
     (militaryPostBand .companyFull).primaryListed ≠ (militaryPostBand .companyDeputy).primaryListed) := by
  cases p <;> decide

/-- 第 12 条明列的专业技术军官三级职务。 -/
@[legal_model, legal_non_action] inductive TechPostTier where
  /-- 高级专业技术职务。 -/
  | senior
  /-- 中级专业技术职务。 -/
  | intermediate
  /-- 初级专业技术职务。 -/
  | junior
  deriving DecidableEq, Repr

/-- 第 12 条：专业技术军官职务等级清单。 -/
@[legal_model] def art12TechPostsModel : LegalModel (List TechPostTier) :=
  LegalModel.literal
    (SourceText.mk ⟨.registered "cn_04_012", "1994-05-12", .ordinary 12, "1"⟩ "专业技术军官实行下列职务等级编制军衔：\n高级专业技术职务：中将至少校；\n中级专业技术职务：大校至上尉；\n初级专业技术职务：中校至少尉。")
    "专业技术军官分为高级、中级、初级三档专业技术职务，各对应一个连续闭区间军衔幅度。"
    "均不含上将，与第 8 条第（二）项一致。"
    [.senior, .intermediate, .junior]

@[legal_model] def art12TechPostMap : EnumerationMapping art12TechPostsModel :=
  art12TechPostsModel.mapAtoms
    [("高级专业技术职务", .senior),
     ("中级专业技术职务", .intermediate),
     ("初级专业技术职务", .junior)]

/-- 第 12 条：专业技术职务编制军衔的最低与最高军衔区间（闭区间）。 -/
@[legal_model] def techPostBand : TechPostTier → OfficerRank × OfficerRank
  | .senior => (.shaoxiao, .zhongjiang)
  | .intermediate => (.shangwei, .daxiao)
  | .junior => (.shaowei, .zhongxiao)

/-- 判断某级军衔是否落入某档专业技术职务的闭区间编制内。 -/
@[legal_model] def inTechPostBand (t : TechPostTier) (r : OfficerRank) : Bool :=
  let (lo, hi) := techPostBand t
  decide (officerRankLevel lo ≤ officerRankLevel r ∧ officerRankLevel r ≤ officerRankLevel hi)

/-- 第 12 条：专业技术军官职务等级编制军衔判定模型。 -/
@[legal_model] def art12TechBandModel : LegalModel (TechPostTier → OfficerRank → Bool) :=
  art12TechPostsModel.withExpected
    inTechPostBand
    "高级专业技术职务为少校至中将（6 级），中级为上尉至大校（5 级），初级为少尉至中校（5 级），均含两端。"
    "反映专业技术职务编制幅度的高度重叠特征，不据此直接决定初任或晋升具体衔级。"

/-- 第 12 条重叠与上将排除定理：`中校` 与 `少校` 是仅有的同时落入高、中、初全部三档技术职务的军衔，
且 `上将` 不落入任何一档专业技术职务。 -/
theorem art12_tech_band_triple_overlap_and_no_shangjiang (r : OfficerRank) :
    ((∀ t : TechPostTier, art12TechBandModel.expected t r = true) ↔
      r = .zhongxiao ∨ r = .shaoxiao) ∧
    (∀ t : TechPostTier, art12TechBandModel.expected t .shangjiang = false) := by
  constructor
  · constructor
    · intro h
      have h1 := h .senior
      have h2 := h .intermediate
      have h3 := h .junior
      cases r <;> simp_all [art12TechBandModel, art12TechPostsModel, LegalModel.withExpected,
        LegalModel.literal, inTechPostBand, techPostBand, officerRankLevel]
    · rintro (rfl | rfl) t <;> cases t <;> decide
  · intro t
    cases t <;> decide

/-! ## 逐条原文—规则机器核验（NormVerify）完整原文映射 -/

/-- 第 1 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt1P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt1P1Scope : LegalModel (List NVArt1P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 1) "1" "根据《中华人民共和国宪法》和《中华人民共和国兵役法》的有关规定，制定本条例。")
    "第 1 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 1 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt1P1Mapping : LegalModel.EnumerationMapping nvArt1P1Scope :=
  nvArt1P1Scope.mapSingle "根据《中华人民共和国宪法》和《中华人民共和国兵役法》的有关规定，制定本条例。"

/-- 第 2 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt2P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt2P1Scope : LegalModel (List NVArt2P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 2) "1" "为加强中国人民解放军的革命化、现代化、正规化建设，有利于军队的指挥和管理，增强军官的责任心和荣誉感，实行军官军衔制度。")
    "第 2 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 2 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt2P1Mapping : LegalModel.EnumerationMapping nvArt2P1Scope :=
  nvArt2P1Scope.mapSingle "为加强中国人民解放军的革命化、现代化、正规化建设，有利于军队的指挥和管理，增强军官的责任心和荣誉感，实行军官军衔制度。"

/-- 第 3 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt3P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt3P1Scope : LegalModel (List NVArt3P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 3) "1" "军官军衔是区分军官等级、表明军官身份的称号、标志和国家给予军官的荣誉。")
    "第 3 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 3 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt3P1Mapping : LegalModel.EnumerationMapping nvArt3P1Scope :=
  nvArt3P1Scope.mapSingle "军官军衔是区分军官等级、表明军官身份的称号、标志和国家给予军官的荣誉。"

/-- 第 4 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt4P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt4P1Scope : LegalModel (List NVArt4P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 4) "1" "军官军衔按照军官的服役性质分为现役军官军衔和预备役军官军衔。")
    "第 4 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 4 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt4P1Mapping : LegalModel.EnumerationMapping nvArt4P1Scope :=
  nvArt4P1Scope.mapSingle "军官军衔按照军官的服役性质分为现役军官军衔和预备役军官军衔。"

/-- 第 5 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt5P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt5P1Scope : LegalModel (List NVArt5P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 5) "1" "军衔高的军官对军衔低的军官，军衔高的为上级。当军衔高的军官在职务上隶属于军衔低的军官时，职务高的为上级。")
    "第 5 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 5 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt5P1Mapping : LegalModel.EnumerationMapping nvArt5P1Scope :=
  nvArt5P1Scope.mapSingle "军衔高的军官对军衔低的军官，军衔高的为上级。当军衔高的军官在职务上隶属于军衔低的军官时，职务高的为上级。"

/-- 第 6 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt6P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt6P1Scope : LegalModel (List NVArt6P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 6) "1" "现役军官转入预备役的，在其军衔前冠以“预备役”。现役军官退役的，其军衔予以保留，在其军衔前冠以“退役”。")
    "第 6 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 6 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt6P1Mapping : LegalModel.EnumerationMapping nvArt6P1Scope :=
  nvArt6P1Scope.mapSingle "现役军官转入预备役的，在其军衔前冠以“预备役”。现役军官退役的，其军衔予以保留，在其军衔前冠以“退役”。"

/-- 第 7 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt7P1Clause where
  | clause1
  | clause2
  | clause3
  | clause4
  deriving DecidableEq, Repr

@[legal_model] def nvArt7P1Scope : LegalModel (List NVArt7P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 7) "1" "军官军衔设下列三等十级：\n（一）将官：上将、中将、少将；\n（二）校官：大校、上校、中校、少校；\n（三）尉官：上尉、中尉、少尉。")
    "第 7 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 7 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2, .clause3, .clause4]

@[legal_model] def nvArt7P1Mapping : LegalModel.EnumerationMapping nvArt7P1Scope :=
  nvArt7P1Scope.mapAtoms
    [("军官军衔设下列三等十级：", .clause1),
     ("（一）将官：上将、中将、少将；", .clause2),
     ("（二）校官：大校、上校、中校、少校；", .clause3),
     ("（三）尉官：上尉、中尉、少尉。", .clause4)]

/-- 第 8 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt8P1Clause where
  | clause1
  | clause2
  deriving DecidableEq, Repr

@[legal_model] def nvArt8P1Scope : LegalModel (List NVArt8P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 8) "1" "军官军衔依照下列规定区分：\n（一）军事、政治、后勤军官：上将、中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。")
    "第 8 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 8 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2]

@[legal_model] def nvArt8P1Mapping : LegalModel.EnumerationMapping nvArt8P1Scope :=
  nvArt8P1Scope.mapAtoms
    [("军官军衔依照下列规定区分：", .clause1),
     ("（一）军事、政治、后勤军官：上将、中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。", .clause2)]

/-- 第 8 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt8P2Clause where
  | clause1
  | clause2
  deriving DecidableEq, Repr

@[legal_model] def nvArt8P2Scope : LegalModel (List NVArt8P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 8) "2" "海军、空军军官在军衔前分别冠以“海军”、“空军”。\n（二）专业技术军官：中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。在军衔前冠以“专业技术”。")
    "第 8 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 8 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1, .clause2]

@[legal_model] def nvArt8P2Mapping : LegalModel.EnumerationMapping nvArt8P2Scope :=
  nvArt8P2Scope.mapAtoms
    [("海军、空军军官在军衔前分别冠以“海军”、“空军”。", .clause1),
     ("（二）专业技术军官：中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。在军衔前冠以“专业技术”。", .clause2)]

/-- 第 9 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt9P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt9P1Scope : LegalModel (List NVArt9P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 9) "1" "人民解放军实行军官职务等级编制军衔。")
    "第 9 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 9 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt9P1Mapping : LegalModel.EnumerationMapping nvArt9P1Scope :=
  nvArt9P1Scope.mapSingle "人民解放军实行军官职务等级编制军衔。"

/-- 第 10 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt10P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt10P1Scope : LegalModel (List NVArt10P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 10) "1" "中华人民共和国中央军事委员会领导全国武装力量。中央军事委员会实行主席负责制。中央军事委员会主席不授予军衔。")
    "第 10 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 10 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt10P1Mapping : LegalModel.EnumerationMapping nvArt10P1Scope :=
  nvArt10P1Scope.mapSingle "中华人民共和国中央军事委员会领导全国武装力量。中央军事委员会实行主席负责制。中央军事委员会主席不授予军衔。"

/-- 第 10 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt10P2Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt10P2Scope : LegalModel (List NVArt10P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 10) "2" "中央军事委员会副主席的职务等级编制军衔为上将。")
    "第 10 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 10 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt10P2Mapping : LegalModel.EnumerationMapping nvArt10P2Scope :=
  nvArt10P2Scope.mapSingle "中央军事委员会副主席的职务等级编制军衔为上将。"

/-- 第 10 条第 3 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt10P3Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt10P3Scope : LegalModel (List NVArt10P3Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 10) "3" "中央军事委员会委员的职务等级编制军衔为上将。")
    "第 10 条第 3 款完整原文条款范围逐字映射。"
    "仅用于核对第 10 条第 3 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt10P3Mapping : LegalModel.EnumerationMapping nvArt10P3Scope :=
  nvArt10P3Scope.mapSingle "中央军事委员会委员的职务等级编制军衔为上将。"

/-- 第 11 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P1Scope : LegalModel (List NVArt11P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "1" "军事、政治、后勤军官实行下列职务等级编制军衔：")
    "第 11 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P1Mapping : LegalModel.EnumerationMapping nvArt11P1Scope :=
  nvArt11P1Scope.mapSingle "军事、政治、后勤军官实行下列职务等级编制军衔："

/-- 第 11 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P2Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P2Scope : LegalModel (List NVArt11P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "2" "人民解放军总参谋长、总政治部主任：上将；")
    "第 11 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P2Mapping : LegalModel.EnumerationMapping nvArt11P2Scope :=
  nvArt11P2Scope.mapSingle "人民解放军总参谋长、总政治部主任：上将；"

/-- 第 11 条第 3 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P3Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P3Scope : LegalModel (List NVArt11P3Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "3" "正大军区职：上将、中将；")
    "第 11 条第 3 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 3 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P3Mapping : LegalModel.EnumerationMapping nvArt11P3Scope :=
  nvArt11P3Scope.mapSingle "正大军区职：上将、中将；"

/-- 第 11 条第 4 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P4Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P4Scope : LegalModel (List NVArt11P4Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "4" "副大军区职：中将、少将；")
    "第 11 条第 4 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 4 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P4Mapping : LegalModel.EnumerationMapping nvArt11P4Scope :=
  nvArt11P4Scope.mapSingle "副大军区职：中将、少将；"

/-- 第 11 条第 5 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P5Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P5Scope : LegalModel (List NVArt11P5Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "5" "正军职：少将、中将；")
    "第 11 条第 5 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 5 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P5Mapping : LegalModel.EnumerationMapping nvArt11P5Scope :=
  nvArt11P5Scope.mapSingle "正军职：少将、中将；"

/-- 第 11 条第 6 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P6Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P6Scope : LegalModel (List NVArt11P6Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "6" "副军职：少将、大校；")
    "第 11 条第 6 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 6 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P6Mapping : LegalModel.EnumerationMapping nvArt11P6Scope :=
  nvArt11P6Scope.mapSingle "副军职：少将、大校；"

/-- 第 11 条第 7 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P7Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P7Scope : LegalModel (List NVArt11P7Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "7" "正师职：大校、少将；")
    "第 11 条第 7 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 7 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P7Mapping : LegalModel.EnumerationMapping nvArt11P7Scope :=
  nvArt11P7Scope.mapSingle "正师职：大校、少将；"

/-- 第 11 条第 8 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P8Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P8Scope : LegalModel (List NVArt11P8Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "8" "副师职（正旅职）：上校、大校；")
    "第 11 条第 8 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 8 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P8Mapping : LegalModel.EnumerationMapping nvArt11P8Scope :=
  nvArt11P8Scope.mapSingle "副师职（正旅职）：上校、大校；"

/-- 第 11 条第 9 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P9Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P9Scope : LegalModel (List NVArt11P9Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "9" "正团职（副旅职）：上校、中校；")
    "第 11 条第 9 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 9 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P9Mapping : LegalModel.EnumerationMapping nvArt11P9Scope :=
  nvArt11P9Scope.mapSingle "正团职（副旅职）：上校、中校；"

/-- 第 11 条第 10 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P10Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P10Scope : LegalModel (List NVArt11P10Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "10" "副团职：中校、少校；")
    "第 11 条第 10 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 10 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P10Mapping : LegalModel.EnumerationMapping nvArt11P10Scope :=
  nvArt11P10Scope.mapSingle "副团职：中校、少校；"

/-- 第 11 条第 11 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P11Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P11Scope : LegalModel (List NVArt11P11Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "11" "正营职：少校、中校；")
    "第 11 条第 11 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 11 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P11Mapping : LegalModel.EnumerationMapping nvArt11P11Scope :=
  nvArt11P11Scope.mapSingle "正营职：少校、中校；"

/-- 第 11 条第 12 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P12Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P12Scope : LegalModel (List NVArt11P12Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "12" "副营职：上尉、少校；")
    "第 11 条第 12 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 12 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P12Mapping : LegalModel.EnumerationMapping nvArt11P12Scope :=
  nvArt11P12Scope.mapSingle "副营职：上尉、少校；"

/-- 第 11 条第 13 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P13Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P13Scope : LegalModel (List NVArt11P13Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "13" "正连职：上尉、中尉；")
    "第 11 条第 13 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 13 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P13Mapping : LegalModel.EnumerationMapping nvArt11P13Scope :=
  nvArt11P13Scope.mapSingle "正连职：上尉、中尉；"

/-- 第 11 条第 14 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P14Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P14Scope : LegalModel (List NVArt11P14Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "14" "副连职：中尉、上尉；")
    "第 11 条第 14 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 14 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P14Mapping : LegalModel.EnumerationMapping nvArt11P14Scope :=
  nvArt11P14Scope.mapSingle "副连职：中尉、上尉；"

/-- 第 11 条第 15 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt11P15Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt11P15Scope : LegalModel (List NVArt11P15Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 11) "15" "排职：少尉、中尉。")
    "第 11 条第 15 款完整原文条款范围逐字映射。"
    "仅用于核对第 11 条第 15 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt11P15Mapping : LegalModel.EnumerationMapping nvArt11P15Scope :=
  nvArt11P15Scope.mapSingle "排职：少尉、中尉。"

/-- 第 12 条第 1 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt12P1Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt12P1Scope : LegalModel (List NVArt12P1Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 12) "1" "专业技术军官实行下列职务等级编制军衔：")
    "第 12 条第 1 款完整原文条款范围逐字映射。"
    "仅用于核对第 12 条第 1 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt12P1Mapping : LegalModel.EnumerationMapping nvArt12P1Scope :=
  nvArt12P1Scope.mapSingle "专业技术军官实行下列职务等级编制军衔："

/-- 第 12 条第 2 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt12P2Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt12P2Scope : LegalModel (List NVArt12P2Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 12) "2" "高级专业技术职务：中将至少校；")
    "第 12 条第 2 款完整原文条款范围逐字映射。"
    "仅用于核对第 12 条第 2 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt12P2Mapping : LegalModel.EnumerationMapping nvArt12P2Scope :=
  nvArt12P2Scope.mapSingle "高级专业技术职务：中将至少校；"

/-- 第 12 条第 3 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt12P3Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt12P3Scope : LegalModel (List NVArt12P3Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 12) "3" "中级专业技术职务：大校至上尉；")
    "第 12 条第 3 款完整原文条款范围逐字映射。"
    "仅用于核对第 12 条第 3 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt12P3Mapping : LegalModel.EnumerationMapping nvArt12P3Scope :=
  nvArt12P3Scope.mapSingle "中级专业技术职务：大校至上尉；"

/-- 第 12 条第 4 款原文分句逐字对照项。 -/
@[legal_model, legal_non_action] inductive NVArt12P4Clause where
  | clause1
  deriving DecidableEq, Repr

@[legal_model] def nvArt12P4Scope : LegalModel (List NVArt12P4Clause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 12) "4" "初级专业技术职务：中校至少尉。")
    "第 12 条第 4 款完整原文条款范围逐字映射。"
    "仅用于核对第 12 条第 4 款法定原文与模型法源逐字覆盖。"
    [.clause1]

@[legal_model] def nvArt12P4Mapping : LegalModel.EnumerationMapping nvArt12P4Scope :=
  nvArt12P4Scope.mapSingle "初级专业技术职务：中校至少尉。"

/-! ## 逐条原文—规则类型化核验投影（第 1 至 12 条，共 33 条规范） -/

/-- 第 7、8 条分句与前缀细项核验分类。 -/
@[legal_model, legal_non_action] inductive GradesSubClause where
  | art7TierLead
  | art8CategoryLead
  | art8NavyAirPrefix
  | art8TechRanksAndPrefix
  deriving DecidableEq, Repr

@[norm_projection] def nvArt1P1Projection : LegalModel.EnumerationProjection nvArt1P1Scope :=
  nvArt1P1Mapping.statement .purpose "国家"
    (decode := nvArt1P1Mapping.decodeExact "根据宪法和兵役法有关规定制定本条例"
      "根据《中华人民共和国宪法》和《中华人民共和国兵役法》的有关规定，制定本条例。")
    (territorialScope := some "中国人民解放军军官军衔")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt2P1Projection : LegalModel.EnumerationProjection nvArt2P1Scope :=
  nvArt2P1Mapping.statement .purpose "中国人民解放军"
    (decode := nvArt2P1Mapping.decodeExact "实行军官军衔制度以加强革命化、现代化、正规化建设，有利于指挥管理，增强军官责任心和荣誉感"
      "为加强中国人民解放军的革命化、现代化、正规化建设，有利于军队的指挥和管理，增强军官的责任心和荣誉感，实行军官军衔制度。")
    (territorialScope := some "中国人民解放军军官")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt3P1Projection : LegalModel.EnumerationProjection nvArt3P1Scope :=
  nvArt3P1Mapping.statement .composition "军官军衔"
    (decode := nvArt3P1Mapping.decodeExact "是区分军官等级、表明军官身份的称号、标志和国家给予军官的荣誉"
      "军官军衔是区分军官等级、表明军官身份的称号、标志和国家给予军官的荣誉。")
    (territorialScope := some "中国人民解放军军官")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt4P1Projection : LegalModel.EnumerationProjection nvArt4P1Scope :=
  nvArt4P1Mapping.statement .composition "军官军衔"
    (decode := nvArt4P1Mapping.decodeExact "按照军官的服役性质分为现役军官军衔和预备役军官军衔"
      "军官军衔按照军官的服役性质分为现役军官军衔和预备役军官军衔。")
    (territorialScope := some "中国人民解放军军官")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt5P1Projection : LegalModel.EnumerationProjection nvArt5P1Scope :=
  nvArt5P1Mapping.statement .composition "军官"
    (decode := nvArt5P1Mapping.decodeExact "军衔高的军官对军衔低的军官，军衔高的为上级；当军衔高的军官在职务上隶属于军衔低的军官时，职务高的为上级"
      "军衔高的军官对军衔低的军官，军衔高的为上级。当军衔高的军官在职务上隶属于军衔低的军官时，职务高的为上级。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt6P1Projection : LegalModel.EnumerationProjection nvArt6P1Scope :=
  nvArt6P1Mapping.statement .procedure "现役军官"
    (decode := nvArt6P1Mapping.decodeExact "转入预备役的，在其军衔前冠以“预备役”；退役的，其军衔予以保留，在其军衔前冠以“退役”"
      "现役军官转入预备役的，在其军衔前冠以“预备役”。现役军官退役的，其军衔予以保留，在其军衔前冠以“退役”。")
    (prerequisites := ["现役军官转入预备役或退役"])
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt7P1LeadScope : LegalModel (List GradesSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 7) "1" "军官军衔设下列三等十级：")
    "第 7 条第 1 款三等十级总领句核验模型。"
    "仅核对第 7 条第 1 款总领句；第（一）至（三）项原文由 nvArt7P1Mapping 完整逐字覆盖。"
    [.art7TierLead]

@[legal_model] def nvArt7P1LeadMapping : LegalModel.EnumerationMapping nvArt7P1LeadScope :=
  nvArt7P1LeadScope.mapSingleExplicit "军官军衔设下列三等十级：" [.art7TierLead]

@[norm_projection] def nvArt7P1LeadProjection : LegalModel.EnumerationProjection nvArt7P1LeadScope :=
  nvArt7P1LeadMapping.statement .composition "军官军衔"
    (decode := nvArt7P1LeadMapping.decodeExact
      "设三等十级：将官（上将、中将、少将）、校官（大校、上校、中校、少校）、尉官（上尉、中尉、少尉）"
      "军官军衔设下列三等十级：")
    (quantityConstraint := some "三等十级")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt8P1LeadScope : LegalModel (List GradesSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 8) "1" "军官军衔依照下列规定区分：")
    "第 8 条第 1 款军官军衔区分总领句核验模型。"
    "仅核对第 8 条第 1 款总领句；第（一）项原文由 nvArt8P1Mapping 完整逐字覆盖。"
    [.art8CategoryLead]

@[legal_model] def nvArt8P1LeadMapping : LegalModel.EnumerationMapping nvArt8P1LeadScope :=
  nvArt8P1LeadScope.mapSingleExplicit "军官军衔依照下列规定区分：" [.art8CategoryLead]

@[norm_projection] def nvArt8P1LeadProjection : LegalModel.EnumerationProjection nvArt8P1LeadScope :=
  nvArt8P1LeadMapping.statement .composition "军事、政治、后勤军官"
    (decode := nvArt8P1LeadMapping.decodeExact
      "军衔区分为：上将、中将、少将，大校、上校、中校、少校，上尉、中尉、少尉"
      "军官军衔依照下列规定区分：")
    (territorialScope := some "军事、政治、后勤军官")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt8P2NavyAirScope : LegalModel (List GradesSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 8) "2" "海军、空军军官在军衔前分别冠以“海军”、“空军”。")
    "第 8 条第 2 款海军、空军军官冠名规则核验模型。"
    "仅核对第 8 条第 2 款海军、空军军官冠名前句。"
    [.art8NavyAirPrefix]

@[legal_model] def nvArt8P2NavyAirMapping : LegalModel.EnumerationMapping nvArt8P2NavyAirScope :=
  nvArt8P2NavyAirScope.mapSingleExplicit "海军、空军军官在军衔前分别冠以“海军”、“空军”。" [.art8NavyAirPrefix]

@[norm_projection] def nvArt8P2NavyAirProjection : LegalModel.EnumerationProjection nvArt8P2NavyAirScope :=
  nvArt8P2NavyAirMapping.statement .composition "海军、空军军官"
    (decode := nvArt8P2NavyAirMapping.decodeExact "在军衔前分别冠以“海军”、“空军”"
      "海军、空军军官在军衔前分别冠以“海军”、“空军”。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[legal_model] def nvArt8P2TechScope : LegalModel (List GradesSubClause) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_04_012", "1994-05-12"⟩ (.ordinary 8) "2" "专业技术军官：中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。在军衔前冠以“专业技术”。")
    "第 8 条第 2 款专业技术军官九级范围与冠名规则核验模型。"
    "仅核对第 8 条第 2 款专业技术军官项正文。"
    [.art8TechRanksAndPrefix]

@[legal_model] def nvArt8P2TechMapping : LegalModel.EnumerationMapping nvArt8P2TechScope :=
  nvArt8P2TechScope.mapSingleExplicit "专业技术军官：中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。在军衔前冠以“专业技术”。" [.art8TechRanksAndPrefix]

@[norm_projection] def nvArt8P2TechProjection : LegalModel.EnumerationProjection nvArt8P2TechScope :=
  nvArt8P2TechMapping.statement .composition "专业技术军官"
    (decode := nvArt8P2TechMapping.decodeExact "军衔为中将、少将，大校、上校、中校、少校，上尉、中尉、少尉；在军衔前冠以“专业技术”"
      "专业技术军官：中将、少将，大校、上校、中校、少校，上尉、中尉、少尉。在军衔前冠以“专业技术”。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt9P1Projection : LegalModel.EnumerationProjection nvArt9P1Scope :=
  nvArt9P1Mapping.statement .other "人民解放军"
    (decode := nvArt9P1Mapping.decodeExact "实行军官职务等级编制军衔"
      "人民解放军实行军官职务等级编制军衔。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt10P1Projection : LegalModel.EnumerationProjection nvArt10P1Scope :=
  nvArt10P1Mapping.statement .authority "中华人民共和国中央军事委员会"
    (decode := nvArt10P1Mapping.decodeExact "领导全国武装力量；实行主席负责制；主席不授予军衔"
      "中华人民共和国中央军事委员会领导全国武装力量。中央军事委员会实行主席负责制。中央军事委员会主席不授予军衔。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt10P2Projection : LegalModel.EnumerationProjection nvArt10P2Scope :=
  nvArt10P2Mapping.statement .composition "中央军事委员会副主席"
    (decode := nvArt10P2Mapping.decodeExact "职务等级编制军衔为上将"
      "中央军事委员会副主席的职务等级编制军衔为上将。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt10P3Projection : LegalModel.EnumerationProjection nvArt10P3Scope :=
  nvArt10P3Mapping.statement .composition "中央军事委员会委员"
    (decode := nvArt10P3Mapping.decodeExact "职务等级编制军衔为上将"
      "中央军事委员会委员的职务等级编制军衔为上将。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P1Projection : LegalModel.EnumerationProjection nvArt11P1Scope :=
  nvArt11P1Mapping.statement .composition "军事、政治、后勤军官"
    (decode := nvArt11P1Mapping.decodeExact "实行职务等级编制军衔"
      "军事、政治、后勤军官实行下列职务等级编制军衔：")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P2Projection : LegalModel.EnumerationProjection nvArt11P2Scope :=
  nvArt11P2Mapping.statement .composition "人民解放军总参谋长、总政治部主任"
    (decode := nvArt11P2Mapping.decodeExact "职务等级编制军衔为上将"
      "人民解放军总参谋长、总政治部主任：上将；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P3Projection : LegalModel.EnumerationProjection nvArt11P3Scope :=
  nvArt11P3Mapping.statement .composition "正大军区职军官"
    (decode := nvArt11P3Mapping.decodeExact "职务等级编制军衔为上将、中将"
      "正大军区职：上将、中将；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P4Projection : LegalModel.EnumerationProjection nvArt11P4Scope :=
  nvArt11P4Mapping.statement .composition "副大军区职军官"
    (decode := nvArt11P4Mapping.decodeExact "职务等级编制军衔为中将、少将"
      "副大军区职：中将、少将；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P5Projection : LegalModel.EnumerationProjection nvArt11P5Scope :=
  nvArt11P5Mapping.statement .composition "正军职军官"
    (decode := nvArt11P5Mapping.decodeExact "职务等级编制军衔为少将、中将"
      "正军职：少将、中将；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P6Projection : LegalModel.EnumerationProjection nvArt11P6Scope :=
  nvArt11P6Mapping.statement .composition "副军职军官"
    (decode := nvArt11P6Mapping.decodeExact "职务等级编制军衔为少将、大校"
      "副军职：少将、大校；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P7Projection : LegalModel.EnumerationProjection nvArt11P7Scope :=
  nvArt11P7Mapping.statement .composition "正师职军官"
    (decode := nvArt11P7Mapping.decodeExact "职务等级编制军衔为大校、少将"
      "正师职：大校、少将；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P8Projection : LegalModel.EnumerationProjection nvArt11P8Scope :=
  nvArt11P8Mapping.statement .composition "副师职（正旅职）军官"
    (decode := nvArt11P8Mapping.decodeExact "职务等级编制军衔为上校、大校"
      "副师职（正旅职）：上校、大校；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P9Projection : LegalModel.EnumerationProjection nvArt11P9Scope :=
  nvArt11P9Mapping.statement .composition "正团职（副旅职）军官"
    (decode := nvArt11P9Mapping.decodeExact "职务等级编制军衔为上校、中校"
      "正团职（副旅职）：上校、中校；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P10Projection : LegalModel.EnumerationProjection nvArt11P10Scope :=
  nvArt11P10Mapping.statement .composition "副团职军官"
    (decode := nvArt11P10Mapping.decodeExact "职务等级编制军衔为中校、少校"
      "副团职：中校、少校；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P11Projection : LegalModel.EnumerationProjection nvArt11P11Scope :=
  nvArt11P11Mapping.statement .composition "正营职军官"
    (decode := nvArt11P11Mapping.decodeExact "职务等级编制军衔为少校、中校"
      "正营职：少校、中校；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P12Projection : LegalModel.EnumerationProjection nvArt11P12Scope :=
  nvArt11P12Mapping.statement .composition "副营职军官"
    (decode := nvArt11P12Mapping.decodeExact "职务等级编制军衔为上尉、少校"
      "副营职：上尉、少校；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P13Projection : LegalModel.EnumerationProjection nvArt11P13Scope :=
  nvArt11P13Mapping.statement .composition "正连职军官"
    (decode := nvArt11P13Mapping.decodeExact "职务等级编制军衔为上尉、中尉"
      "正连职：上尉、中尉；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P14Projection : LegalModel.EnumerationProjection nvArt11P14Scope :=
  nvArt11P14Mapping.statement .composition "副连职军官"
    (decode := nvArt11P14Mapping.decodeExact "职务等级编制军衔为中尉、上尉"
      "副连职：中尉、上尉；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt11P15Projection : LegalModel.EnumerationProjection nvArt11P15Scope :=
  nvArt11P15Mapping.statement .composition "排职军官"
    (decode := nvArt11P15Mapping.decodeExact "职务等级编制军衔为少尉、中尉"
      "排职：少尉、中尉。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt12P1Projection : LegalModel.EnumerationProjection nvArt12P1Scope :=
  nvArt12P1Mapping.statement .composition "专业技术军官"
    (decode := nvArt12P1Mapping.decodeExact "实行职务等级编制军衔"
      "专业技术军官实行下列职务等级编制军衔：")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt12P2Projection : LegalModel.EnumerationProjection nvArt12P2Scope :=
  nvArt12P2Mapping.statement .composition "高级专业技术职务军官"
    (decode := nvArt12P2Mapping.decodeExact "职务等级编制军衔为中将至少校"
      "高级专业技术职务：中将至少校；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt12P3Projection : LegalModel.EnumerationProjection nvArt12P3Scope :=
  nvArt12P3Mapping.statement .composition "中级专业技术职务军官"
    (decode := nvArt12P3Mapping.decodeExact "职务等级编制军衔为大校至上尉"
      "中级专业技术职务：大校至上尉；")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

@[norm_projection] def nvArt12P4Projection : LegalModel.EnumerationProjection nvArt12P4Scope :=
  nvArt12P4Mapping.statement .composition "初级专业技术职务军官"
    (decode := nvArt12P4Mapping.decodeExact "职务等级编制军衔为中校至少尉"
      "初级专业技术职务：中校至少尉。")
    (variants := [(fun _ => "非本款规定事项", none)])
    (wrongActors := ["非规定主体"])

end CnLaw.Semantics.Administrative.MilitaryFireCustomsRanks.PlaOfficerGradesAndPosts
