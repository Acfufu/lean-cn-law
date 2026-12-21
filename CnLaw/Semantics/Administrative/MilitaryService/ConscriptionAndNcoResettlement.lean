import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Interpretation

/-!
# 兵役法：初次登记年度、征集年龄窗口、征集排除事由与军士退役安置分流

法源：《中华人民共和国兵役法》（2021年8月20日修订，2021年10月1日施行），
全国目录编号 `cn_04_006`，固定镜像 `lexifina/china-law@8cfb75cfc5`；
官方来源 http://www.npc.gov.cn/npc/c2/c30834/202108/t20210820_313076.html 。

配套行政法规（国务院、中央军事委员会）：
- 《征兵工作条例》（2023年修订，2023年5月1日施行）第十一条；
- 《退役军人安置条例》（2024年9月1日施行）第二十条、第二十五条、第三十六条。
另核《退役军人保障法》第二十二条、第二十四条：安置方式的适用条件交由
“相关法律法规”规定，未另设军士退休条件。

## 已建模条款
- 第十五条第一款：初次兵役登记年度；
- 第二十条：征集年龄窗口、学历放宽上限、女性与十七周岁自愿征集；
- 第五条第二、三款，第二十三条，第二十四条：免服、不得服、不征集与可以缓征；
- 第二十七条第二款，第五十四条第二至六款：军士服役上限与退役安置分流，
  并与《退役军人安置条例》第二十条、第二十五条、第三十六条逐项对照。

## 阅读导航
1. 第二十条“二十二周岁以前”是否含本数属 `interpretiveGap`。
   《民法典》第一千二百五十九条限于“民法所称”，未列“以前”，仅作立法技术参照，
   不直接适用于兵役法。含本数与不含本数均为开放的 `Interpretation.Candidate`。
2. 第五十四条第四款与条例第三十六条的退休条件有等级差异。
   第二十七条第三款涉及分级服役，单凭该款不能判定退休限制是否在授权范围内。
   初级军士达到年限或年龄门槛仅为假设输入，现实可达性待核。

## 模型边界
- 年龄、服役年数一律为已核定的整周岁、整年（`Nat`）；
  周岁于生日当日届满，不引入刑事司法解释“生日次日起算”的口径（术语相对性）。
- “军队需要”“本人自愿”“国家规定的其他条件”“服现役满规定年限”均为外部核定输入。
- 第二十条第一款后段“可以放宽”是授权上限，实际放宽幅度由每年征兵命令确定；
  本模块只刻画法律允许的最大窗口。
- 本模块不判断个案是否实际被征集或安置，不处理第十七条登记变更期限、
  第五十三条义务兵安置及第五十七条罚则。
-/

namespace CnLaw.Semantics.MilitaryService

open CnLaw CnLaw.Interpretation

/-! ## 一、第十五条第一款：初次兵役登记年度 -/

@[legal_source] def art15p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 15, "1"⟩
  quotation := "每年十二月三十一日以前年满十八周岁的男性公民，都应当按照兵役机关的安排在当年进行初次兵役登记。"

@[legal_source] def conscriptionReg11p1 : LawSource.SourceText where
  provision := ⟨.pending "conscription-work-regulation" "征兵工作条例", "2023-05-01", 11, "1"⟩
  quotation := "对本单位和本行政区域当年12月31日以前年满18周岁的男性公民进行初次兵役登记"

/--
第十五条第一款：男性公民应当进行初次兵役登记的年度。

假设“以前”含当日且周岁于生日当日届满，则出生年 `b` 的男性公民在 `b + 18` 年
（含十二月三十一日出生者）首次满足“十二月三十一日以前年满十八周岁”。
女性公民不负本款初次登记义务。
-/
@[legal_model] def mustRegisterIn (male : Bool) (birthYear year : Nat) : Bool :=
  male && year == birthYear + 18

@[legal_model] def registrationModel : LegalModel (Bool → Nat → Nat → Bool) :=
  ⟨{ source := art15p1
     methods := [.literal, .systematic]
     conclusion := "按“十二月三十一日以前”含当日的读法，男性公民在年满十八周岁的公历年度进行初次兵役登记。"
     scopeNote := "仅按年计算，无法区分十二月三十日和三十一日出生者；逾期未登记的后果见第五十七条，本模块不处理。"
     supporting := [⟨conscriptionReg11p1, .companionNorm,
       "条例以“当年12月31日以前年满18周岁的男性公民”重述同一范围，相同措辞不能独立证明含当日。"⟩]
     assumptions := ["假定截止日计入；周岁于生日当日届满；年份为公历年。"]
     externalFacts := ["出生日期及性别以户籍登记为准。"] },
   mustRegisterIn⟩

/-- 男性公民恰在出生年加十八年的年度负初次登记义务；女性公民任何年度都不负本款义务。 -/
theorem mustRegisterIn_iff (male : Bool) (b y : Nat) :
    mustRegisterIn male b y = true ↔ male = true ∧ y = b + 18 := by
  simp [mustRegisterIn]

/-- 登记年度唯一：同一男性公民不会在两个不同年度均负初次登记义务。 -/
theorem registration_year_unique (b y₁ y₂ : Nat)
    (h₁ : mustRegisterIn true b y₁ = true) (h₂ : mustRegisterIn true b y₂ = true) :
    y₁ = y₂ := by
  simp [mustRegisterIn] at h₁ h₂
  omega

/- 临界见证：2008 年出生（含 12 月 31 日出生）的男性于 2026 年登记，2025、2027 年不是初次登记年度。 -/
example :
    mustRegisterIn true 2008 2026 = true ∧
    mustRegisterIn true 2008 2025 = false ∧
    mustRegisterIn true 2008 2027 = false ∧
    mustRegisterIn false 2008 2026 = false := by
  decide

/-! ## 二、第二十条：征集年龄窗口 -/

@[legal_source] def art20p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 20, "1"⟩
  quotation := "年满十八周岁的男性公民，应当被征集服现役；当年未被征集的，在二十二周岁以前仍可以被征集服现役。普通高等学校毕业生的征集年龄可以放宽至二十四周岁，研究生的征集年龄可以放宽至二十六周岁。"

@[legal_source] def art20p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 20, "2"⟩
  quotation := "根据军队需要，可以按照前款规定征集女性公民服现役。"

@[legal_source] def art20p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 20, "3"⟩
  quotation := "根据军队需要和本人自愿，可以征集年满十七周岁未满十八周岁的公民服现役。"

/-- 第二十条第一款的学历放宽类别。类别归属（如在读研究生是否属于“研究生”）为外部核定。 -/
@[legal_model, legal_non_action] inductive Education where
  /-- 不适用学历放宽。 -/
  | standard
  /-- 普通高等学校毕业生。 -/
  | collegeGraduate
  /-- 研究生。 -/
  | postgraduate
  deriving DecidableEq, Repr

attribute [legal_auxiliary "未适用学历放宽时的默认分支，第20条未另列一种学历。"] Education.standard

/-- 法律允许的征集年龄上限周岁：一般为二十二，学历放宽最高至二十四、二十六。 -/
@[legal_model] def Education.cap : Education → Nat
  | .standard => 22
  | .collegeGraduate => 24
  | .postgraduate => 26

/--
上限周岁的两种文义读法。

- `inclusive`：含本数，该周岁届满后仍在窗口内，至下一周岁生日前（`age ≤ cap`）；
- `exclusive`：不含本数，须未满该周岁（`age < cap`）。

模型假设“放宽至”与“以前”在三档上限中共用同一种读法。
-/
@[legal_model, legal_non_action] inductive CapReading where
  | inclusive
  | exclusive
  deriving DecidableEq, Repr

attribute [legal_auxiliary "含本数是解释参数，条文未明列该读法。"] CapReading.inclusive
attribute [legal_auxiliary "不含本数是解释参数，条文未明列该读法。"] CapReading.exclusive

/-- 按读法判断整周岁年龄是否未超过上限。 -/
@[legal_model] def withinCap : CapReading → Nat → Nat → Bool
  | .inclusive, cap, age => decide (age ≤ cap)
  | .exclusive, cap, age => decide (age < cap)

/--
适用第二十三、二十四条前，调用方须按第二十一条第一款核实已初次兵役登记且初审符合征集条件。
登记年度推算不能代替身份核实。年龄窗口可单独计算。
`age` 为征集时的整周岁，成年女性与十七周岁公民的军队需要分别核定。
第五条、第二十三条、第二十四条的排除与缓征事由一并列出。
-/
@[legal_model] structure Applicant where
  age : Nat
  male : Bool
  education : Education
  volunteers : Bool
  armyNeedFemale : Bool
  armyNeedMinor : Bool
  seriousDisabilityUnfit : Bool
  deprivedPoliticalRights : Bool
  /-- 因涉嫌犯罪正在被依法监察调查、侦查、起诉、审判。 -/
  underCriminalProcess : Bool
  /-- 被判处徒刑、拘役、管制正在服刑。 -/
  servingSentence : Bool
  soleLabour : Bool
  deriving DecidableEq, Repr

/-- 第一款年龄窗口：年满十八周岁且未超过对应上限。 -/
@[legal_model] def adultWindow (r : CapReading) (a : Applicant) : Bool :=
  decide (18 ≤ a.age) && withinCap r a.education.cap a.age

/--
第二十条年龄要件：
男性在第一款窗口内；女性须另有军队需要（第二款“按照前款规定”沿用同一窗口）；
年满十七未满十八周岁者须军队需要且本人自愿（第三款，不限性别）。
-/
@[legal_model] def ageEligible (r : CapReading) (a : Applicant) : Bool :=
  (adultWindow r a && (a.male || a.armyNeedFemale)) ||
    (a.age == 17 && a.armyNeedMinor && a.volunteers)

@[legal_model] def ageEligibilityModel :
    LegalModel ((Education → Nat) × (CapReading → Nat → Nat → Bool) ×
      (CapReading → Applicant → Bool) × (CapReading → Applicant → Bool)) :=
  ⟨{ source := art20p1
     methods := [.literal, .systematic]
     conclusion := "征集年龄窗口自十八周岁起，上限一般为二十二周岁，普通高校毕业生、研究生最高可放宽至二十四、二十六周岁；“以前”是否含本数并列两种读法。"
     scopeNote := "仅判断最大窗口，不核实当年是否已征；“可以放宽”是授权上限，实际放宽幅度由征兵命令确定。"
     supporting := [⟨art20p2, .relatedProvision, "女性公民按前款窗口征集，另需军队需要。"⟩,
       ⟨art20p3, .relatedProvision, "年满十七未满十八周岁，须军队需要和本人自愿，不限性别。"⟩]
     assumptions := ["三档共用同一上限读法；年龄以征集时整周岁计；周岁于生日当日届满。"]
     externalFacts := ["军队需要、本人自愿及学历类别由征集工作机构核定。"] },
   (Education.cap, withinCap, adultWindow, ageEligible)⟩

/-- 只列第20条第1款授权放宽的两档，年限直接取自窗口计算。 -/
@[legal_model] def educationCaps : LegalModel (List (Education × Nat)) :=
  ⟨{ source := art20p1
     methods := [.literal]
     conclusion := "普通高等学校毕业生、研究生的征集年龄分别可以放宽至二十四、二十六周岁。"
     scopeNote := "仅列学历与授权上限的配对，不确定当年实际放宽幅度或是否含本数。" },
   [(.collegeGraduate, Education.collegeGraduate.cap), (.postgraduate, Education.postgraduate.cap)]⟩

@[legal_model] def educationCapsMapping : LegalModel.EnumerationMapping educationCaps :=
  { entries := [("普通高等学校毕业生的征集年龄可以放宽至二十四周岁", [(.collegeGraduate, 24)]),
      ("研究生的征集年龄可以放宽至二十六周岁", [(.postgraduate, 26)])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 含本数读法的布尔判断与 `age ≤ cap` 等价。 -/
theorem withinCap_inclusive (cap age : Nat) :
    withinCap .inclusive cap age = true ↔ age ≤ cap := by
  simp [withinCap]

/-- 不含本数读法的布尔判断与 `age < cap` 等价。 -/
theorem withinCap_exclusive (cap age : Nat) :
    withinCap .exclusive cap age = true ↔ age < cap := by
  simp [withinCap]

/-- 两种读法的精确关系：含本数读法恰比不含本数读法多出“年龄等于上限”这一点。 -/
theorem withinCap_inclusive_iff (cap age : Nat) :
    withinCap .inclusive cap age = true ↔
      withinCap .exclusive cap age = true ∨ age = cap := by
  simp [withinCap]
  omega

/-- 成年窗口只取决于年龄、学历及所选上限读法。 -/
theorem militaryAdultWindow_iff (r : CapReading) (a : Applicant) :
    adultWindow r a = true ↔ 18 ≤ a.age ∧
      (if r = .inclusive then a.age ≤ a.education.cap else a.age < a.education.cap) := by
  cases r <;> simp [adultWindow, withinCap]

/-- 成年女性须有女性征集需要。十七周岁只看该年龄的军需与自愿，不分性别。 -/
theorem militaryAgeEligible_iff (r : CapReading) (a : Applicant) :
    ageEligible r a = true ↔
      (18 ≤ a.age ∧
        (if r = .inclusive then a.age ≤ a.education.cap else a.age < a.education.cap) ∧
        (a.male = true ∨ a.armyNeedFemale = true)) ∨
      (a.age = 17 ∧ a.armyNeedMinor = true ∧ a.volunteers = true) := by
  simp [ageEligible, militaryAdultWindow_iff, and_assoc]

/-- 学历放宽单调：同一读法下，窗口按 一般 ⊆ 普通高校毕业生 ⊆ 研究生 逐级包含。 -/
theorem cap_window_monotone (r : CapReading) (age : Nat) :
    (withinCap r Education.standard.cap age = true →
      withinCap r Education.collegeGraduate.cap age = true) ∧
    (withinCap r Education.collegeGraduate.cap age = true →
      withinCap r Education.postgraduate.cap age = true) := by
  cases r <;> simp only [withinCap_inclusive, withinCap_exclusive, Education.cap] <;>
    constructor <;> intro h <;> omega

/-- 两种读法除上限周岁本身外结论完全一致（全称）。 -/
theorem readings_agree_off_cap (a : Applicant) (h : a.age ≠ a.education.cap) :
    ageEligible .inclusive a = ageEligible .exclusive a := by
  have hw : withinCap .inclusive a.education.cap a.age =
      withinCap .exclusive a.education.cap a.age := by
    simp [withinCap]
    omega
  simp [ageEligible, adultWindow, hw]

/-- 年满十七周岁通道与十八周岁窗口首尾相接、互不重叠，十七、十八周岁之间没有空档。 -/
theorem minor_channel_adjacent (r : CapReading) (a : Applicant) :
    (a.age = 17 → adultWindow r a = false) ∧
    (a.age = 18 → withinCap r a.education.cap a.age = true) := by
  constructor
  · intro h
    simp [adultWindow, h]
  · intro h
    cases r <;> cases he : a.education <;> simp [withinCap, Education.cap, h]

/-- 十六周岁及以下在任一读法、任一事实组合下均不在年龄窗口内。 -/
theorem under_seventeen_ineligible (r : CapReading) (a : Applicant) (h : a.age ≤ 16) :
    ageEligible r a = false := by
  have h1 : ¬ 18 ≤ a.age := by omega
  have h2 : (a.age == 17) = false := by
    simp
    omega
  simp [ageEligible, adultWindow, h1, h2]

/-- 无论何种学历、何种读法，二十七周岁及以上均超出法律允许的最大窗口。 -/
theorem over_max_cap_ineligible (r : CapReading) (a : Applicant) (h : 27 ≤ a.age) :
    ageEligible r a = false := by
  have hw : withinCap r a.education.cap a.age = false := by
    rw [← Bool.not_eq_true]
    cases r <;> simp only [withinCap_inclusive, withinCap_exclusive] <;>
      cases a.education <;> simp only [Education.cap] <;> omega
  have h2 : (a.age == 17) = false := by
    simp
    omega
  simp [ageEligible, adultWindow, hw, h2]

/- 年龄临界见证：17/18、21/22/23、24/25、26/27 及女性与十七周岁通道的条件组合。 -/
example :
    let baseApplicant : Applicant :=
      { age := 20
        male := true
        education := .standard
        volunteers := false
        armyNeedFemale := false
        armyNeedMinor := false
        seriousDisabilityUnfit := false
        deprivedPoliticalRights := false
        underCriminalProcess := false
        servingSentence := false
        soleLabour := false }
    ageEligible .inclusive baseApplicant = true ∧
    ageEligible .inclusive { baseApplicant with age := 17 } = false ∧
    ageEligible .inclusive { baseApplicant with age := 17, armyNeedMinor := true } = false ∧
    ageEligible .inclusive { baseApplicant with age := 17, volunteers := true } = false ∧
    ageEligible .inclusive
      { baseApplicant with age := 17, volunteers := true, armyNeedMinor := true } = true ∧
    ageEligible .exclusive { baseApplicant with age := 18 } = true ∧
    ageEligible .exclusive { baseApplicant with age := 21 } = true ∧
    ageEligible .inclusive { baseApplicant with age := 22 } = true ∧
    ageEligible .exclusive { baseApplicant with age := 22 } = false ∧
    ageEligible .inclusive { baseApplicant with age := 23 } = false ∧
    ageEligible .inclusive
      { baseApplicant with age := 24, education := .collegeGraduate } = true ∧
    ageEligible .inclusive
      { baseApplicant with age := 25, education := .collegeGraduate } = false ∧
    ageEligible .inclusive
      { baseApplicant with age := 26, education := .postgraduate } = true ∧
    ageEligible .exclusive
      { baseApplicant with age := 26, education := .postgraduate } = false ∧
    ageEligible .inclusive
      { baseApplicant with age := 27, education := .postgraduate } = false ∧
    ageEligible .inclusive { baseApplicant with age := 19, male := false } = false ∧
    ageEligible .exclusive
      { baseApplicant with age := 19, male := false, armyNeedMinor := true, volunteers := true } = false ∧
    ageEligible .inclusive { baseApplicant with age := 19, male := false, armyNeedFemale := true } = true ∧
    ageEligible .inclusive { baseApplicant with male := false } = false ∧
    ageEligible .inclusive { baseApplicant with male := false, armyNeedFemale := true } = true ∧
    ageEligible .inclusive
      { baseApplicant with
        male := false
        age := 17
        volunteers := true
        armyNeedMinor := true } = true := by
  decide

/-! ### 两种读法作为候选解释并列 -/

/-- 两种读法同据第二十条第一款，均未经有权解释确认；均保留为开放候选。 -/
@[legal_model] def capCandidate (id : String) (r : CapReading) : Candidate Applicant where
  id := id
  provisionId := "cn_04_006#art20p1"
  methods := [.literal]
  basis := { kind := .doctrinalOpinion
             sourceTitle := "兵役法第二十条第一款“以前”“放宽至”文义（作者整理，开放候选）"
             effectiveDate := some 20211001 }
  status := .admissibleOpen
  applies := fun _ => True
  holds := fun a => ageEligible r a = true

@[legal_model] def capCandidates : List (Candidate Applicant) :=
  [capCandidate "inclusive" .inclusive, capCandidate "exclusive" .exclusive]

/-- 候选以第20条第1款的同一窗口为基础，两种读法均保持开放。 -/
@[legal_model] def capCandidatesModel :
    LegalModel ((String → CapReading → Candidate Applicant) × List (Candidate Applicant)) :=
  ⟨{ ageEligibilityModel.reading with
     conclusion := "对“以前”和“放宽至”并列含本数与不含本数两种文义读法，分别调用同一年龄判断。"
     scopeNote := "仅比较候选读法，不将任一候选视为有权解释。" },
   (capCandidate, capCandidates)⟩

/- 二十周岁时两种读法一致，可得确定结论（非空：至少一个候选适格）。 -/
example :
    let baseApplicant : Applicant :=
      { age := 20
        male := true
        education := .standard
        volunteers := false
        armyNeedFemale := false
        armyNeedMinor := false
        seriousDisabilityUnfit := false
        deprivedPoliticalRights := false
        underCriminalProcess := false
        servingSentence := false
        soleLabour := false }
    ConclusionAt capCandidates 20261213 baseApplicant True := by
  dsimp only
  refine ⟨⟨capCandidate "inclusive" .inclusive, by simp [capCandidates], ?_⟩, ?_⟩
  · simp [Candidate.eligibleAt, Candidate.isCurrent, CandidateStatus.inCurrentRuleSet,
      AuthorityBasis.activeOn, capCandidate]
  · intro cand hmem _
    simp [capCandidates] at hmem
    rcases hmem with rfl | rfl <;> simp [capCandidate] <;> decide

/-- 二十二周岁的一般应征男性：两种适格读法结论相反，不能形成确定结论（分歧定理）。 -/
theorem no_conclusion_at_cap (outcome : Prop) :
    let baseApplicant : Applicant :=
      { age := 20
        male := true
        education := .standard
        volunteers := false
        armyNeedFemale := false
        armyNeedMinor := false
        seriousDisabilityUnfit := false
        deprivedPoliticalRights := false
        underCriminalProcess := false
        servingSentence := false
        soleLabour := false }
    ¬ ConclusionAt capCandidates 20261213 { baseApplicant with age := 22 } outcome := by
  intro baseApplicant h
  have hi := h.2 (capCandidate "inclusive" .inclusive) (by simp [capCandidates])
    (by simp [Candidate.eligibleAt, Candidate.isCurrent, CandidateStatus.inCurrentRuleSet,
      AuthorityBasis.activeOn, capCandidate])
  have he := h.2 (capCandidate "exclusive" .exclusive) (by simp [capCandidates])
    (by simp [Candidate.eligibleAt, Candidate.isCurrent, CandidateStatus.inCurrentRuleSet,
      AuthorityBasis.activeOn, capCandidate])
  have t : ageEligible .inclusive { baseApplicant with age := 22 } = true := by decide
  have f : ageEligible .exclusive { baseApplicant with age := 22 } = false := by decide
  simp only [capCandidate] at hi he
  rw [t] at hi
  rw [f] at he
  simp at hi he
  exact he hi

/-- 两种读法在一般应征男性的共同适用域上构成真实分歧（以二十二周岁为见证）。 -/
theorem cap_readings_disagree :
    DisagreeOn (fun a : Applicant => a.education = .standard ∧ a.male = true)
      (fun a => ageEligible .inclusive a = true)
      (fun a => ageEligible .exclusive a = true) := by
    let baseApplicant : Applicant :=
      { age := 22
        male := true
        education := .standard
        volunteers := false
        armyNeedFemale := false
        armyNeedMinor := false
        seriousDisabilityUnfit := false
        deprivedPoliticalRights := false
        underCriminalProcess := false
        servingSentence := false
        soleLabour := false }
    exact ⟨baseApplicant, ⟨rfl, rfl⟩, Or.inl ⟨by decide, by decide⟩⟩

/-! ## 三、第五条、第二十三条、第二十四条：免服、不得服、不征集与缓征 -/

@[legal_source] def art5p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 5, "2"⟩
  quotation := "有严重生理缺陷或者严重残疾不适合服兵役的公民，免服兵役。"

@[legal_source] def art5p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 5, "3"⟩
  quotation := "依照法律被剥夺政治权利的公民，不得服兵役。"

@[legal_source] def art23 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 23, "1"⟩
  quotation := "应征公民是维持家庭生活唯一劳动力的，可以缓征。"

@[legal_source] def art24 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 24, "1"⟩
  quotation := "应征公民因涉嫌犯罪正在被依法监察调查、侦查、起诉、审判或者被判处徒刑、拘役、管制正在服刑的，不征集。"

/-- 第五条第三款：不得服兵役。 -/
@[legal_model] def barred (a : Applicant) : Bool := a.deprivedPoliticalRights

/-- 第五条第二款：免服兵役。 -/
@[legal_model] def exempt (a : Applicant) : Bool := a.seriousDisabilityUnfit

/-- 第二十四条：两类不征集事由（因涉嫌犯罪正在被依法监察调查、侦查、起诉、审判；被判处徒刑、拘役、管制正在服刑）。 -/
@[legal_model] def notConscripted (a : Applicant) : Bool :=
  a.underCriminalProcess || a.servingSentence

/-- 可被征集：年龄要件满足，且无不得服、免服、不征集事由。 -/
@[legal_model] def conscriptable (r : CapReading) (a : Applicant) : Bool :=
  ageEligible r a && !barred a && !exempt a && !notConscripted a

/--
第二十三条：可以缓征。“可以”是授权而非强制，
缓征的可得性以可被征集为前提，本身不消灭被征集的资格。
-/
@[legal_model] def deferralAvailable (r : CapReading) (a : Applicant) : Bool :=
  conscriptable r a && a.soleLabour

@[legal_model] def exclusionModel :
    LegalModel ((Applicant → Bool) × (Applicant → Bool) × (Applicant → Bool) ×
      (CapReading → Applicant → Bool)) :=
  ⟨{ source := art24
     methods := [.literal, .systematic]
     conclusion := "不得服兵役、免服兵役与不征集事由任一成立即不征集。"
     scopeNote := "适用第二十四条前须外部核实第二十一条第一款的初登和初审资格；不判断第二十四条程序结束后的再次征集。"
     supporting := [⟨art5p2, .relatedProvision, "免服兵役事由。"⟩,
       ⟨art5p3, .relatedProvision, "不得服兵役事由。"⟩]
     externalFacts := ["是否“不适合服兵役”及程序、服刑状态由有关机关认定。"] },
   (barred, exempt, notConscripted, conscriptable)⟩

@[legal_model] def deferralModel : LegalModel (CapReading → Applicant → Bool) :=
  ⟨{ source := art23
     methods := [.literal, .systematic]
     conclusion := "应征公民是维持家庭生活唯一劳动力的，可以缓征；“可以”为授权，缓征以可被征集为前提。"
     scopeNote := "以已初次登记且初审符合征集条件为调用前提（第二十一条第一款）。只判断缓征是否可得，不判断征集机构是否实际决定缓征。"
     supporting := [⟨art24, .relatedProvision, "不征集事由与缓征并列，二者法律效果不同。"⟩]
     externalFacts := ["是否“维持家庭生活唯一劳动力”由有关机关认定。"] },
   deferralAvailable⟩

/-- 不得服兵役只取决于是否依法被剥夺政治权利。 -/
theorem militaryBarred_eq (a : Applicant) : barred a = a.deprivedPoliticalRights := rfl

/-- 免服兵役只取决于第五条第二款所列不适服役事实。 -/
theorem militaryExempt_eq (a : Applicant) : exempt a = a.seriousDisabilityUnfit := rfl

/-- 第二十四条只核对法定刑事程序和服刑状态。 -/
theorem militaryNotConscripted_iff (a : Applicant) :
    notConscripted a = true ↔ a.underCriminalProcess = true ∨ a.servingSentence = true := by
  simp [notConscripted]

/-- 对已核实身份的应征公民，可征且为维持家庭生活的唯一劳动力，恰好可以缓征。 -/
theorem militaryDeferralAvailable_iff (r : CapReading) (a : Applicant) :
    deferralAvailable r a = true ↔ conscriptable r a = true ∧ a.soleLabour = true := by
  simp [deferralAvailable]

/-- 可被征集的完整刻画（全称）。 -/
theorem conscriptable_iff (r : CapReading) (a : Applicant) :
    conscriptable r a = true ↔
      ageEligible r a = true ∧ a.deprivedPoliticalRights = false ∧
        a.seriousDisabilityUnfit = false ∧ a.underCriminalProcess = false ∧
        a.servingSentence = false := by
  obtain ⟨age, male, edu, vol, nf, nm, dis, dep, proc, serv, sole⟩ := a
  cases dep <;> cases dis <;> cases proc <;> cases serv <;>
    simp [conscriptable, barred, exempt, notConscripted]

/-- 任一排除事由都独立阻断征集，与年龄和读法无关。 -/
theorem each_exclusion_blocks (r : CapReading) (a : Applicant) :
    (a.deprivedPoliticalRights = true → conscriptable r a = false) ∧
    (a.seriousDisabilityUnfit = true → conscriptable r a = false) ∧
    (a.underCriminalProcess = true → conscriptable r a = false) ∧
    (a.servingSentence = true → conscriptable r a = false) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> intro h <;>
    simp [conscriptable, barred, exempt, notConscripted, h]

/-- 缓征可得蕴含可被征集；缓征不是排除事由。 -/
theorem deferral_presupposes_conscriptable (r : CapReading) (a : Applicant)
    (h : deferralAvailable r a = true) : conscriptable r a = true := by
  simp [deferralAvailable] at h
  exact h.1

/- 排除与缓征见证：各事由单独翻转即改变结论；唯一劳动力不改变可被征集。 -/
example :
    let baseApplicant : Applicant :=
      { age := 20
        male := true
        education := .standard
        volunteers := false
        armyNeedFemale := false
        armyNeedMinor := false
        seriousDisabilityUnfit := false
        deprivedPoliticalRights := false
        underCriminalProcess := false
        servingSentence := false
        soleLabour := false }
    conscriptable .inclusive baseApplicant = true ∧
    deferralAvailable .inclusive baseApplicant = false ∧
    barred { baseApplicant with deprivedPoliticalRights := true } = true ∧
    exempt { baseApplicant with deprivedPoliticalRights := true } = false ∧
    barred { baseApplicant with seriousDisabilityUnfit := true } = false ∧
    exempt { baseApplicant with seriousDisabilityUnfit := true } = true ∧
    conscriptable .inclusive { baseApplicant with deprivedPoliticalRights := true } = false ∧
    conscriptable .inclusive { baseApplicant with seriousDisabilityUnfit := true } = false ∧
    conscriptable .inclusive { baseApplicant with underCriminalProcess := true } = false ∧
    conscriptable .inclusive { baseApplicant with servingSentence := true } = false ∧
    (conscriptable .inclusive { baseApplicant with soleLabour := true } = true ∧
      deferralAvailable .inclusive { baseApplicant with soleLabour := true } = true) ∧
    deferralAvailable .inclusive { baseApplicant with soleLabour := true, age := 23 } = false := by
  decide

/-! ## 四、第二十七条第二、三款与第五十四条：军士服役上限与退役安置分流

[《中华人民共和国兵役法》第二十七条原文（2021年修订）](https://www.gfbzb.gov.cn/zbbm/zcfg/byfg/202108/20210821/2100962138.html)
第三款仅作体系解释依据。
-/

@[legal_source] def art27p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 27, "2"⟩
  quotation := "军士实行分级服现役制度。军士服现役的期限一般不超过三十年，年龄不超过五十五周岁。"

@[legal_source] def art27p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 27, "3"⟩
  quotation := "军士分级服现役的办法和直接从非军事部门招收军士的办法，按照国家和军队有关规定执行。"

@[legal_source] def art54p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 54, "2"⟩
  quotation := "军士退出现役，服现役满规定年限的，采取逐月领取退役金方式予以妥善安置。"

@[legal_source] def art54p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 54, "3"⟩
  quotation := "军士退出现役，服现役满十二年或者符合国家规定的其他条件的，由安置地的县级以上地方人民政府安排工作；"

@[legal_source] def art54p4 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 54, "4"⟩
  quotation := "军士服现役满三十年或者年满五十五周岁或者符合国家规定的其他条件的，作退休安置。"

@[legal_source] def art54p5 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 54, "5"⟩
  quotation := "因战、因公、因病致残的军士退出现役，按照国家规定的评定残疾等级采取安排工作、退休、供养等方式予以妥善安置；符合安排工作条件的，根据本人自愿，也可以选择自主就业。"

@[legal_source] def art54p6 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_006", "2021-10-01", 54, "6"⟩
  quotation := "军士退出现役，不符合本条第二款至第五款规定条件的，依照本法第五十三条规定的自主就业方式予以妥善安置。"

@[legal_source] def resettlementReg20p1 : LawSource.SourceText where
  provision := ⟨.pending "veterans-resettlement-regulation" "退役军人安置条例", "2024-09-01", 20, "1"⟩
  quotation := "退役军士不符合逐月领取退役金、安排工作、退休、供养条件的，退役义务兵不符合安排工作、供养条件的，以自主就业方式安置。"

@[legal_source] def resettlementReg25p1 : LawSource.SourceText where
  provision := ⟨.pending "veterans-resettlement-regulation" "退役军人安置条例", "2024-09-01", 25, "1"⟩
  quotation := "(一)军士服现役满12年的；"

@[legal_source] def resettlementReg36 : LawSource.SourceText where
  provision := ⟨.pending "veterans-resettlement-regulation" "退役军人安置条例", "2024-09-01", 36, "1"⟩
  quotation := "中级以上军士退出现役，符合下列条件之一的，作退休安置："

@[legal_source] def resettlementReg36Item1 : LawSource.SourceText where
  provision := ⟨.pending "veterans-resettlement-regulation" "退役军人安置条例", "2024-09-01", 36, "1"⟩
  quotation := "(一)退出现役时年满55周岁的；"

@[legal_source] def resettlementReg36Item2 : LawSource.SourceText where
  provision := ⟨.pending "veterans-resettlement-regulation" "退役军人安置条例", "2024-09-01", 36, "1"⟩
  quotation := "(二)服现役满30年的；"

@[legal_source] def resettlementReg38p1 : LawSource.SourceText where
  provision := ⟨.pending "veterans-resettlement-regulation" "退役军人安置条例", "2024-09-01", 38, "1"⟩
  quotation := "被评定为1级至4级残疾等级的初级军士和义务兵退出现役的，由国家供养终身。"

@[legal_source] def resettlementReg38p2 : LawSource.SourceText where
  provision := ⟨.pending "veterans-resettlement-regulation" "退役军人安置条例", "2024-09-01", 38, "2"⟩
  quotation := "因战、因公致残被评定为1级至4级残疾等级的中级以上军士，本人自愿放弃退休安置的，可以选择由国家供养终身。"

/-- 军士等级。法律第五十四条不区分等级；条例第三十六条以“中级以上”为退休前提。 -/
@[legal_model, legal_non_action] inductive NcoGrade where
  | junior
  | intermediateOrAbove
  deriving DecidableEq, Repr

attribute [legal_auxiliary "初级表示未达条例第36条中级以上门槛的对照组，条文未明列。"] NcoGrade.junior

@[legal_model] def listedRetirementGrade : LegalModel (List NcoGrade) :=
  ⟨{ source := resettlementReg36
     methods := [.literal]
     conclusion := "第三十六条以中级以上军士为适用对象。"
     scopeNote := "仅列本条主体范围，达到等级门槛本身不足以取得退休安置。" },
   [.intermediateOrAbove]⟩

@[legal_model] def retirementGradeMapping : LegalModel.EnumerationMapping listedRetirementGrade :=
  { entries := [("中级以上军士", [.intermediateOrAbove])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/--
退出现役军士的已核定事实。

- `years`：服现役整年数（第二十九条自批准入伍之日起算）；
- `age`：退出现役时整周岁；
- `meetsMonthlyTerm`：服现役满逐月领取退役金的“规定年限”（法律未定数值）；
- `otherWorkCondition`：第五十四条第三款“国家规定的其他条件”，
  对应条例第二十五条第一款第二至六项；
- `otherRetireCondition`：第五十四条第四款“国家规定的其他条件”，
  已按条例第三十六条第三、四项及其等级限定由外部核定；
- `disabled`：因战、因公、因病致残（第五十四条第五款）；
- `supportQualified`：独立核定的条例第三十八条国家供养资格。致残不当然符合供养条件，两者不能互换。
-/
@[legal_model] structure Nco where
  years : Nat
  age : Nat
  grade : NcoGrade
  meetsMonthlyTerm : Bool
  otherWorkCondition : Bool
  otherRetireCondition : Bool
  disabled : Bool
  supportQualified : Bool
  deriving DecidableEq, Repr

/-- 法律第五十四条第二款：逐月领取退役金条件。 -/
@[legal_model] def lawMonthly (n : Nco) : Bool := n.meetsMonthlyTerm

/-- 法律第五十四条第三款：安排工作条件。 -/
@[legal_model] def lawAssigned (n : Nco) : Bool :=
  decide (12 ≤ n.years) || n.otherWorkCondition

/-- 法律第五十四条第四款：退休条件，不区分军士等级。 -/
@[legal_model] def lawRetire (n : Nco) : Bool :=
  decide (30 ≤ n.years) || decide (55 ≤ n.age) || n.otherRetireCondition

/-- 法律第五十四条第六款：按致残即进入第五款分流的读法判断兜底。 -/
@[legal_model] def lawSelfEmployed (n : Nco) : Bool :=
  !(lawMonthly n || lawAssigned n || lawRetire n || n.disabled)

/-- 条例第二十五条第一款：安排工作条件（第一项 12 年与其余各项）。 -/
@[legal_model] def regAssigned (n : Nco) : Bool :=
  decide (12 ≤ n.years) || n.otherWorkCondition

/-- 条例第三十六条：退休条件，第一、二项限于中级以上军士。 -/
@[legal_model] def regRetire (n : Nco) : Bool :=
  (n.grade == .intermediateOrAbove && (decide (55 ≤ n.age) || decide (30 ≤ n.years))) ||
    n.otherRetireCondition

/-- 条例第二十条第一款：不符合逐月领取退役金、安排工作、退休、供养条件的，自主就业。 -/
@[legal_model] def regSelfEmployed (n : Nco) : Bool :=
  !(lawMonthly n || regAssigned n || regRetire n || n.supportQualified)

@[legal_model] def lawRetireModel : LegalModel (Nco → Bool) :=
  ⟨{ source := art54p4
     methods := [.literal, .systematic]
     conclusion := "军士服现役满三十年、年满五十五周岁或符合国家规定的其他条件之一，即作退休安置，法律未限定军士等级。"
     scopeNote := "仅判断退休条件是否满足；多种安置条件同时满足时的取舍法律未明定，本模型不排序。"
     supporting := [⟨art27p2, .relatedProvision, "三十年、五十五周岁同为军士一般服役上限。"⟩,
       ⟨resettlementReg36, .companionNorm,
         "条例按等级具体化本款一般规则，将三十年、五十五周岁两项适用于中级以上军士。"⟩]
     assumptions := ["服役年数、年龄均取整。"]
     externalFacts := ["“国家规定的其他条件”及军士等级由安置机关核定。"] },
   lawRetire⟩

@[legal_model] def regRetireModel : LegalModel ((Nco → NcoGrade) × (Nco → Bool)) :=
  ⟨{ source := resettlementReg36
     methods := [.literal, .systematic]
     conclusion := "条例仅对中级以上军士适用年满五十五周岁、服现役满三十年两项退休条件。"
     scopeNote := "仅比较文本条件，不判断授权范围，不判断初级军士实际能否达到服役上限。"
     supporting := [⟨resettlementReg36Item1, .companionNorm, "第一项：年满55周岁。"⟩,
       ⟨resettlementReg36Item2, .companionNorm, "第二项：服现役满30年。"⟩,
       ⟨art54p4, .relatedProvision, "上位法规定军士退休的一般条件。"⟩,
       ⟨art27p3, .relatedProvision, "本款涉及分级服役办法，不能单独据此认定退休等级限制在授权范围内。"⟩]
     externalFacts := ["军士等级（初级或中级以上）由部队核定。"] },
   (Nco.grade, regRetire)⟩

@[legal_model] def fallbackModel : LegalModel (Nco → Bool) :=
  ⟨{ source := art54p6
     methods := [.literal]
     conclusion := "不符合第二至五款任一条件的军士以自主就业方式安置。"
     scopeNote := "本模型采用致残即进入第五十四条第五款分流的读法。另一读法要求按评定等级确有相应安置方式，因公致残7级且无其他安置条件的初级军士仍可落入第六款。两种读法均未定论，不据此认定立法缺陷，亦不判断本人自愿选择。"
     supporting := [⟨art54p5, .relatedProvision, "第五款列明致残原因及按评定等级安置的方式。"⟩,
       ⟨resettlementReg20p1, .companionNorm, "条例另以供养资格排除兜底。"⟩]
     externalFacts := ["因战、因公、因病致残事实由外部核定。"] },
   lawSelfEmployed⟩

@[legal_model] def monthlyModel : LegalModel (Nco → Bool) :=
  ⟨{ source := art54p2
     methods := [.literal]
     conclusion := "服现役满规定年限的军士，逐月领取退役金。"
     scopeNote := "法律未定“规定年限”数值，本模型以外部核定结果为输入。"
     externalFacts := ["逐月领取退役金的规定年限及是否满足。"] },
   lawMonthly⟩

@[legal_model] def assignedModel : LegalModel ((Nco → Bool) × (Nco → Bool)) :=
  ⟨{ source := art54p3
     methods := [.literal]
     conclusion := "军士服现役满十二年或符合国家规定的其他条件的，安排工作；条例第二十五条第一款与此等价。"
     scopeNote := "不判断本人选择自主就业或条例第三十五条不予安排工作的情形。"
     supporting := [⟨resettlementReg25p1, .companionNorm, "条例安排工作第一项同为十二年。"⟩]
     externalFacts := ["条例第二十五条第一款第二至六项事实。"] },
   (lawAssigned, regAssigned)⟩

@[legal_model] def regFallbackModel : LegalModel (Nco → Bool) :=
  ⟨{ source := resettlementReg20p1
     methods := [.literal]
     conclusion := "退役军士不符合逐月领取退役金、安排工作、退休、供养条件的，以自主就业方式安置。"
     scopeNote := "配套行政法规对照；退休条件按条例第三十六条的等级限定计算。"
     supporting := [⟨art54p6, .relatedProvision, "上位法对应兜底条款。"⟩,
       ⟨resettlementReg38p1, .relatedProvision, "初级军士残疾等级为1至4级的，由国家供养终身。"⟩,
       ⟨resettlementReg38p2, .relatedProvision, "中级以上军士因战、因公致残1至4级且自愿放弃退休安置的，可选择国家供养。"⟩]
     externalFacts := ["残疾等级、致残原因、自愿放弃退休安置的事实及第三十八条供养资格须由外部核定。"] },
   regSelfEmployed⟩

/-- 安排工作条件：法律与条例在全部输入上等价（同为十二年及其他条件）。 -/
theorem assigned_equivalent (n : Nco) : lawAssigned n = regAssigned n := rfl

/-- 条例退休条件从不超出法律：凡条例作退休安置者，法律亦作退休安置。 -/
theorem regRetire_implies_lawRetire (n : Nco) (h : regRetire n = true) :
    lawRetire n = true := by
  obtain ⟨years, age, grade, m, w, o, d, s⟩ := n
  cases grade <;> cases o <;> simp [regRetire, lawRetire, decide_eq_true_eq] at h ⊢ <;> omega

/-- 中级以上军士：法律与条例的退休条件完全一致。 -/
theorem retire_agree_intermediate (n : Nco) (hg : n.grade = .intermediateOrAbove) :
    lawRetire n = regRetire n := by
  simp only [lawRetire, regRetire, hg]
  cases n.otherRetireCondition <;> cases decide (30 ≤ n.years) <;>
    cases decide (55 ≤ n.age) <;> rfl

/--
按等级具体化的作用范围（全称）：一般规则与条例的退休条件判断结果不同，
当且仅当初级军士、不具其他退休条件，且服现役满三十年或年满五十五周岁。
-/
theorem retire_grade_specialization_iff (n : Nco) :
    lawRetire n ≠ regRetire n ↔
      n.grade = .junior ∧ n.otherRetireCondition = false ∧
        (30 ≤ n.years ∨ 55 ≤ n.age) := by
  obtain ⟨years, age, grade, m, w, o, d, s⟩ := n
  by_cases h1 : 30 ≤ years <;> by_cases h2 : 55 ≤ age <;>
    cases grade <;> cases o <;> simp [lawRetire, regRetire, h1, h2]

/-- 法律层面：达到第二十七条一般服役上限（三十年或五十五周岁）的军士都满足退休条件，上限处无安置空档。 -/
theorem law_cap_reaches_retirement (n : Nco) (h : 30 ≤ n.years ∨ 55 ≤ n.age) :
    lawRetire n = true := by
  simp [lawRetire]
  omega

/-- 条例层面：初级军士即便达到同一上限，也不因年限或年龄作退休安置。 -/
theorem reg_junior_cap_not_retirement (n : Nco) (hg : n.grade = .junior)
    (ho : n.otherRetireCondition = false) : regRetire n = false := by
  simp [regRetire, hg, ho]

/-- 法律安置条件并不互斥：满三十年的军士同时满足安排工作与退休条件，法律未定取舍顺序。 -/
theorem law_conditions_overlap (n : Nco) (h : 30 ≤ n.years) :
    lawAssigned n = true ∧ lawRetire n = true := by
  constructor
  · simp [lawAssigned]
    omega
  · simp [lawRetire]
    omega

/- 年限与年龄临界见证：11/12 年、29/30 年、54/55 周岁。 -/
example :
    let baseNco : Nco :=
      { years := 10
        age := 36
        grade := .intermediateOrAbove
        meetsMonthlyTerm := false
        otherWorkCondition := false
        otherRetireCondition := false
        disabled := false
        supportQualified := false }
    lawSelfEmployed baseNco = true ∧
    lawAssigned { baseNco with years := 11 } = false ∧
    lawAssigned { baseNco with years := 12 } = true ∧
    lawRetire { baseNco with years := 29 } = false ∧
    lawRetire { baseNco with years := 30 } = true ∧
    lawRetire { baseNco with age := 54 } = false ∧
    lawRetire { baseNco with age := 55 } = true ∧
    regRetire { baseNco with years := 30 } = true ∧
    regRetire { baseNco with age := 55 } = true ∧
    lawSelfEmployed { baseNco with meetsMonthlyTerm := true } = false ∧
    lawSelfEmployed { baseNco with disabled := true } = false := by
  decide

/-
分类具体化的假设见证一：初级军士服现役满三十年、四十八周岁。
满足法律一般退休条件；条例不作退休安置，按十二年条件转入安排工作。
-/
example :
    let baseNco : Nco :=
      { years := 10
        age := 36
        grade := .intermediateOrAbove
        meetsMonthlyTerm := false
        otherWorkCondition := false
        otherRetireCondition := false
        disabled := false
        supportQualified := false }
    let n : Nco := { baseNco with grade := .junior, years := 30, age := 48 }
    lawRetire n = true ∧ regRetire n = false ∧ regAssigned n = true := by
  decide

/-
分类具体化的假设见证二：初级军士年满五十五周岁、服现役三年。
满足法律一般退休条件、不落入自主就业兜底；条例既不作退休也不安排工作，落入自主就业。
-/
example :
    let baseNco : Nco :=
      { years := 10
        age := 36
        grade := .intermediateOrAbove
        meetsMonthlyTerm := false
        otherWorkCondition := false
        otherRetireCondition := false
        disabled := false
        supportQualified := false }
    let n : Nco := { baseNco with grade := .junior, years := 3, age := 55 }
    lawRetire n = true ∧ lawSelfEmployed n = false ∧
      regRetire n = false ∧ regAssigned n = false ∧ regSelfEmployed n = true := by
  decide

/-- 逐月和安排工作判断已一致；退休判断相同且致残与供养资格取值相同时，两套兜底一致。 -/
theorem selfEmployed_agree_if_retire_agree (n : Nco) (h : lawRetire n = regRetire n)
    (hd : n.disabled = n.supportQualified) :
    lawSelfEmployed n = regSelfEmployed n := by
  simp [lawSelfEmployed, regSelfEmployed, assigned_equivalent, h, hd]

/-- 第五款另一读法：须按评定残疾等级确有相应安置方式，才排除第六款兜底。 -/
@[legal_model] def lawSelfEmployedByGrade (n : Nco) (hasPlacement : Bool) : Bool :=
  !(lawMonthly n || lawAssigned n || lawRetire n || (n.disabled && hasPlacement))

@[legal_model] def fallbackByGradeModel : LegalModel (Nco → Bool → Bool) :=
  ⟨{ source := art54p6
     methods := [.systematic]
     conclusion := "将第五款规定条件理解为致残且按评定残疾等级确有相应安置方式。"
     scopeNote := "与致残即分流的读法并列，未作取舍。仅判断兜底，不判断自愿选择。"
     supporting := [⟨art54p5, .relatedProvision, "第五款按评定残疾等级采取安排工作、退休、供养等方式。"⟩]
     externalFacts := ["致残事实、残疾等级及该等级是否确有相应安置方式由外部核定，不能仅以供养资格代替。"] },
   lawSelfEmployedByGrade⟩

/-- 按等级有安置方式才分流的读法下，逐月、工作、退休各自排除兜底。 -/
theorem militaryFallbackByGrade_iff (n : Nco) (hasPlacement : Bool) :
    lawSelfEmployedByGrade n hasPlacement = true ↔
      lawMonthly n = false ∧ lawAssigned n = false ∧ lawRetire n = false ∧
      (n.disabled = false ∨ hasPlacement = false) := by
  cases hd : n.disabled <;> cases hasPlacement <;>
    simp [lawSelfEmployedByGrade, hd, and_assoc]

/-- 第二至四款均不适用时，致残但按等级无相应安置方式，两种读法的兜底结论相反。 -/
theorem disability_readings_diverge (n : Nco) (hm : lawMonthly n = false)
    (hw : lawAssigned n = false) (hr : lawRetire n = false) (hd : n.disabled = true) :
    lawSelfEmployed n = false ∧ lawSelfEmployedByGrade n false = true := by
  simp [lawSelfEmployed, lawSelfEmployedByGrade, hm, hw, hr, hd]

/-
同为23岁、服役5年的初级军士因公致残，外部按第三十八条第一款核定4级有供养资格、7级无。
第二十五条第一款第五项仅限因战致残5至8级，第三十六条限中级以上军士。
7级样本另经核定无第五款其他安置方式。两套退休判断相同，仅致残与供养排除项不同。
-/
example :
    let grade4 : Nco :=
      { years := 5, age := 23, grade := .junior, meetsMonthlyTerm := false,
        otherWorkCondition := false, otherRetireCondition := false,
        disabled := true, supportQualified := true }
    let grade7 := { grade4 with supportQualified := false }
    regSelfEmployed grade4 = false ∧ lawSelfEmployed grade4 = false ∧
    lawSelfEmployedByGrade grade4 true = false ∧
    lawMonthly grade7 = false ∧ regAssigned grade7 = false ∧
    lawRetire grade7 = false ∧ regRetire grade7 = false ∧
    lawSelfEmployed grade7 = false ∧ regSelfEmployed grade7 = true ∧
    lawSelfEmployedByGrade grade7 false = true := by decide

/- 按法源分别核对条号，防止同条各款或条例片段错挂到相邻条文。 -/
example :
    [art5p2, art5p3, art15p1, art20p1, art20p2, art20p3, art23, art24,
      art27p2, art27p3, art54p2, art54p3, art54p4, art54p5, art54p6].map
      (fun s => s.provision.article) =
    [5, 5, 15, 20, 20, 20, 23, 24, 27, 27, 54, 54, 54, 54, 54] := rfl

example : conscriptionReg11p1.provision.article = 11 := rfl

example :
    [resettlementReg20p1, resettlementReg25p1, resettlementReg36, resettlementReg36Item1,
      resettlementReg36Item2, resettlementReg38p1, resettlementReg38p2].map
      (fun s => s.provision.article) = [20, 25, 36, 36, 36, 38, 38] := rfl

end CnLaw.Semantics.MilitaryService
