import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国退役军人保障法》第34至36条
2020-11-11 通过，2021-01-01 施行。退役军人事务部正文
https://www.mva.gov.cn/gongkai/zfxxgkpt/fdzdgknr/fgzc/202112/t20211224_54637.html

以同一人、同次退役为单位。第34及36条个人待遇以已确认退役军人为对象。
否定只表示本项依据不足以支持所问路径。学校许可、政府组织义务和个人资格分别核对。
-/

namespace CnLaw.Semantics.VeteransProtection.Education
open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_model] def aid : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal (.inEdition ⟨"cn_06_026", "2020-11-11"⟩ (.ordinary 34) "1"
    "退役军人在接受学历教育时，按照国家有关规定享受学费和助学金资助等国家教育资助政策。")
    "实际接受学历教育且符合所查资助政策才确认该项资助适用。"
    "分项查询学费、助学金等，不推定具体金额或同时取得。"
    (fun studying policy => studying.and policy)
    (externalFacts := ["实际接受学历教育及适用的国家资助政策条件。"])

@[legal_model] def recruitment : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal (.inEdition ⟨"cn_06_026", "2020-11-11"⟩ (.ordinary 34) "2"
    "高等学校根据国家统筹安排，可以通过单列计划、单独招生等方式招考退役军人。")
    "国家统筹安排覆盖所查高校方案时，本款许可相应招考方式。"
    "单列计划、单独招生只是例示。未实施该方案不等于违反义务。"
    (fun targetsVeterans covered => targetsVeterans.and covered)
    (externalFacts := ["国家统筹安排是否覆盖所查高校招考退役军人的方案。"])

@[legal_model, legal_non_action] inductive Prior where
  | admitted | enrolled | neither
  deriving DecidableEq, Repr

/-- 每次查询一个路径。转专业限本校，考研句的主体范围单独交外部核定。 -/
@[legal_model, legal_non_action] inductive Question where
  | retainOffer | retainStatus | enter | resume | changeMajor | postgraduate
  deriving DecidableEq, Repr

@[legal_model] structure SchoolFacts where
  prior : Option Prior
  inService : FactStatus
  discharged : FactStatus
  releaseDate : Option Ymd
  actionDate : Option Ymd
  transferRules : FactStatus
  graduateScope : FactStatus
  graduateEligible : FactStatus
  graduatePolicy : FactStatus

/-- 两种起算口径作为参数。未选定时只接受一致结论。 -/
@[legal_model] def window : LegalModel
    (Option Bool → Option Ymd → Option Ymd → FactStatus) :=
  LegalModel.literal (.inEdition ⟨"cn_06_026", "2020-11-11"⟩ (.ordinary 35) "1"
    "现役军人入伍前已被普通高等学校录取或者是正在普通高等学校就学的学生，服现役期间保留入学资格或者学籍，退役后两年内允许入学或者复学，可以按照国家有关规定转入本校其他专业学习。达到报考研究生条件的，按照国家有关规定享受优惠政策。")
    "核对入学或复学日是否在退役后两年内。"
    "不裁定起算、节假日顺延或在途手续。无效日期不作逾期。"
    (fun countRelease start action =>
      match start, action with
      | some s, some d =>
        match s.addYearsClamped? 2, s.addYearsInclusive? 2 with
        | some last, some inclusiveLast =>
          if d.valid then
            let after := FactStatus.ofBool (s.lt d && d.le last)
            let including := FactStatus.ofBool (s.le d && d.le inclusiveLast)
            match countRelease with
            | some true => including
            | some false => after
            | none => if including = after then after else .undetermined
          else .undetermined
        | _, _ => .undetermined
      | _, _ => .undetermined)
    (assumptions := ["比较计入退役日与次日起算两种日历年口径，各自包含末日，缺对应日按内核月末规则。"])
    (externalFacts := ["退役日、入学或复学日以及起算口径。"])

@[legal_model] def school : LegalModel (SchoolFacts → Option Bool → Question → FactStatus) :=
  window.withExpected (fun f mode q =>
    let prior := fun (p : Prior) => match f.prior with
      | none => FactStatus.undetermined
      | some a => FactStatus.ofBool (decide (a = p))
    let validReturn := f.discharged.and (window.expected mode f.releaseDate f.actionDate)
    match q with
    | .retainOffer => (prior .admitted).and f.inService
    | .retainStatus => (prior .enrolled).and f.inService
    | .enter => (prior .admitted).and validReturn
    | .resume => (prior .enrolled).and validReturn
    | .changeMajor => ((prior .admitted).or (prior .enrolled)).and
        (f.discharged.and f.transferRules)
    | .postgraduate => f.graduateScope.and (f.graduateEligible.and f.graduatePolicy))
    "以入伍前普通高校已录取未入学或在读区分保留对象及退役后的对应路径。"
    "校内转专业另核国家规定。考研优惠另核主体范围、报考条件和政策，不将复学期限移植给它们。"

theorem aid_and_plan (study rules : FactStatus) :
    (aid.expected study rules = .established ↔ study = .established ∧ rules = .established) ∧
    (recruitment.expected .established .established = .established ∧
     aid.expected .undetermined .established = .undetermined ∧
     aid.expected .negated rules = .negated) := by
  exact ⟨FactStatus.and_eq_established_iff study rules, rfl, rfl, FactStatus.negated_and rules⟩

theorem calendar_iff (s d a b : Ymd) (ha : s.addYearsClamped? 2 = some a)
    (hb : s.addYearsInclusive? 2 = some b) (hd : d.valid = true) :
    (window.expected (some false) (some s) (some d) = .established ↔
      s.lt d = true ∧ d.le a = true) ∧
    (window.expected (some true) (some s) (some d) = .established ↔
      s.le d = true ∧ d.le b = true) := by
  simp [window, LegalModel.literal, ha, hb, hd, FactStatus.ofBool]
  <;> split <;> simp_all <;> split <;> simp_all

theorem calendar_missing (mode : Option Bool) (d : Option Ymd) :
    window.expected mode none d = .undetermined ∧
    window.expected mode d none = .undetermined := by
  cases d <;> constructor <;> rfl

theorem separate_routes (f : SchoolFacts) (mode : Option Bool) (h : f.prior = some .enrolled)
    (hd : f.discharged = .established) :
    school.expected f mode .enter = .negated ∧
    school.expected f mode .resume = window.expected mode f.releaseDate f.actionDate ∧
    school.expected f mode .changeMajor = f.transferRules ∧
    school.expected f mode .retainStatus = f.inService := by
  simp [school, LegalModel.withExpected, h, hd, FactStatus.ofBool, FactStatus.or,
    FactStatus.established_and, FactStatus.negated_and]

theorem admission_without_aid (f : SchoolFacts) (mode : Option Bool)
    (h : f.prior = some .admitted) (hd : f.discharged = .established)
    (hw : window.expected mode f.releaseDate f.actionDate = .established) :
    school.expected f mode .enter = .established ∧
    school.expected f mode .resume = .negated ∧
    aid.expected .negated .established = .negated := by
  simp [school, LegalModel.withExpected, h, hd, hw, FactStatus.ofBool, FactStatus.and]
  <;> rfl

theorem graduate_iff (f : SchoolFacts) (mode : Option Bool) :
    school.expected f mode .postgraduate = .established ↔
      f.graduateScope = .established ∧ f.graduateEligible = .established ∧
      f.graduatePolicy = .established := by
  simp [school, LegalModel.withExpected, FactStatus.and_eq_established_iff]

theorem leap_boundary :
    let check := fun mode d => window.expected mode (some ⟨2024,2,29⟩) (some d)
    check none ⟨2026,2,27⟩ = .established ∧
    check (some false) ⟨2026,2,28⟩ = .established ∧
    check (some true) ⟨2026,2,28⟩ = .established ∧
    check none ⟨2026,2,28⟩ = .established ∧
    check none ⟨2026,3,1⟩ = .negated ∧
    check none ⟨2026,2,29⟩ = .undetermined := by decide

theorem anniversary_split :
    let check := fun mode d => window.expected mode (some ⟨2023,3,1⟩) (some d)
    check none ⟨2023,3,1⟩ = .undetermined ∧
    check none ⟨2025,2,28⟩ = .established ∧
    check (some false) ⟨2025,3,1⟩ = .established ∧
    check (some true) ⟨2025,3,1⟩ = .negated ∧
    check none ⟨2025,3,1⟩ = .undetermined ∧
    check none ⟨2025,3,2⟩ = .negated := by decide

@[legal_model, legal_non_action] inductive Resource where
  | university | vocational | professional | other
  deriving DecidableEq, Repr

@[legal_model] def resources : LegalModel (List Resource) :=
  LegalModel.literal (.inEdition ⟨"cn_06_026", "2020-11-11"⟩ (.ordinary 36) "1"
    "国家依托和支持普通高等学校、职业院校（含技工院校）、专业培训机构等教育资源，为退役军人提供职业技能培训。")
    "国家提供职业技能培训所依托和支持的教育资源为开放列举。"
    "列明技工院校归入职业院校，不以名单排除其他教育资源。"
    [.university, .vocational, .professional, .other]

/-- 使用相同基准的连续日序比较查询日和本人达到法定退休年龄的日期。 -/
@[legal_model] def subsidy : LegalModel
    (Option Nat → Option Nat → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal (.inEdition ⟨"cn_06_026", "2020-11-11"⟩ (.ordinary 36) "1"
    "退役军人未达到法定退休年龄需要就业创业的，可以享受职业技能培训补贴等相应扶持政策。")
    "比较本人达到法定退休年龄之日，结合就业或创业需要判断本句扶持范围。"
    "不预设统一退休年龄、具体给付或领取次数。"
    (fun day retirement employment business =>
      let young := match day, retirement with
        | some d, some r => FactStatus.ofBool (decide (d < r))
        | _, _ => .undetermined
      young.and (employment.or business))
    (externalFacts := ["同一基准的查询日和达到法定退休年龄日，就业与创业需求。"])

@[legal_model, legal_non_action] inductive TrainingCheck where
  | organize | awardAndRefer | outstanding
  deriving DecidableEq, Repr

/-- 对组织义务核对是否依就业需求免费安排。后两项针对同一退役军人在本款培训中的考核。 -/
@[legal_model] def training : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → TrainingCheck → FactStatus) :=
  LegalModel.literal (.inEdition ⟨"cn_06_026", "2020-11-11"⟩ (.ordinary 36) "2"
    "军人退出现役，安置地人民政府应当根据就业需求组织其免费参加职业教育、技能培训，经考试考核合格的，发给相应的学历证书、职业资格证书或者职业技能等级证书并推荐就业。")
    "核对免费组织是否符合就业需求，考核合格后须兼有相应证书和就业推荐。"
    "发证和推荐待办只问是否仍缺至少一项，未推定违法、实际就业或需同时发三证。"
    (fun responsive free passed completed q => match q with
      | .organize => responsive.and free
      | .awardAndRefer => passed
      | .outstanding => passed.and completed.not)
    (externalFacts := ["是否依就业需求组织、是否免费、考核合格、相应发证及推荐是否均已完成。"])

@[legal_model] def followUp : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  training.withExpected (fun passed certificate referral =>
    training.expected .undetermined .undetermined passed (certificate.and referral) .outstanding)
    "相应证书和就业推荐必须分别取证。"

theorem subsidy_iff (d r : Nat) (e b : FactStatus) :
    subsidy.expected (some d) (some r) e b = .established ↔
      d < r ∧ (e = .established ∨ b = .established) := by
  by_cases h : d < r <;>
    simp [subsidy, LegalModel.literal, h, FactStatus.ofBool,
      FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem age_split (r : Nat) (passed : FactStatus) :
    subsidy.expected (some r) (some (r+1)) .negated .established = .established ∧
    subsidy.expected (some r) (some r) .established .undetermined = .negated ∧
    subsidy.expected (some (r+1)) (some r) .established .established = .negated ∧
    subsidy.expected (some r) none .established .negated = .undetermined ∧
    training.expected .established .established passed .negated .organize = .established ∧
    training.expected .established .negated passed .established .organize = .negated ∧
    training.expected .negated .negated passed .negated .awardAndRefer = passed := by
  simp [subsidy, training, LegalModel.literal, FactStatus.ofBool, FactStatus.and, FactStatus.or, show ¬ r + 1 < r by omega]

theorem pending_iff (p c j : FactStatus) :
    (followUp.expected p c j = .established ↔
      p = .established ∧ (c = .negated ∨ j = .negated)) ∧
    (followUp.expected p c j = .negated ↔
      p = .negated ∨ (c = .established ∧ j = .established)) := by
  cases p <;> cases c <;> cases j <;> decide

theorem late_return_training (d r : Nat) (h : r ≤ d) :
    window.expected none (some ⟨2023,3,1⟩) (some ⟨2025,3,2⟩) = .negated ∧
    subsidy.expected (some d) (some r) .established .negated = .negated ∧
    followUp.expected .established .established .negated = .established ∧
    followUp.expected .established .negated .established = .established ∧
    followUp.expected .established .established .undetermined = .undetermined ∧
    followUp.expected .negated .negated .negated = .negated := by
  refine ⟨by decide, ?_, by decide⟩
  simp [subsidy, LegalModel.literal, Nat.not_lt.mpr h, FactStatus.ofBool, FactStatus.negated_and]

theorem recruitment_iff (target plan : FactStatus) :
    (recruitment.expected target plan = .established ↔
      target = .established ∧ plan = .established) ∧
    (recruitment.expected target plan = .negated ↔
      target = .negated ∨ plan = .negated) := by
  exact ⟨FactStatus.and_eq_established_iff target plan,
    FactStatus.and_eq_negated_iff target plan⟩

/-! 原文投影。第36条第1款分别绑定前句的国家义务与后句的个人权利。 -/

attribute [legal_auxiliary "已查明两类入伍前身份均不符合，区别于身份未查明"] Prior.neither
attribute [legal_auxiliary "由合格与履行事实推算的待办状态，非条文明列的第三项义务"] TrainingCheck.outstanding

@[legal_model] def priorScope : LegalModel (List Prior) :=
  school.withExpected [.admitted, .enrolled] "入伍前的两类普通高校身份。"

@[legal_model] def priorTerms := priorScope.mapAtoms
  [("入伍前已被普通高等学校录取", .admitted), ("正在普通高等学校就学的学生", .enrolled)]

@[legal_model] def questionScope : LegalModel (List Question) :=
  school.withExpected [.retainOffer, .retainStatus, .enter, .resume, .changeMajor, .postgraduate]
    "区分服役中保留对象、退役后返校路径、校内转专业及考研优惠。"

@[legal_model] def questionTerms := questionScope.mapAtoms
  [("服现役期间保留入学资格", .retainOffer), ("或者学籍", .retainStatus),
   ("退役后两年内允许入学", .enter), ("或者复学", .resume),
   ("可以按照国家有关规定转入本校其他专业学习", .changeMajor),
   ("达到报考研究生条件的，按照国家有关规定享受优惠政策", .postgraduate)]

@[legal_model] def trainingScope : LegalModel (List TrainingCheck) :=
  training.withExpected [.organize, .awardAndRefer] "免费组织与合格后发证并推荐就业分阶段核验。"

@[legal_model] def trainingCheckTerms := trainingScope.mapAtoms
  [("军人退出现役，安置地人民政府应当根据就业需求组织其免费参加职业教育、技能培训", .organize),
   ("经考试考核合格的，发给相应的学历证书、职业资格证书或者职业技能等级证书并推荐就业", .awardAndRefer)]

@[legal_model, legal_non_action] inductive Element where
  | aidRules | tuition | grant | otherAid
  | separatePlan | separateAdmission | otherRecruitment
  | preserve | returnWithinTwoYears | majorChange | graduateConditions | preference
  | subsidyPolicy | freeTraining | exam | diploma | qualification | skillLevel | referral
  deriving DecidableEq, Repr

@[legal_model] def aidText : LegalModel (List Element) :=
  aid.withExpected [.aidRules, .tuition, .grant, .otherAid]

@[legal_model] def aidTerms := aidText.mapAtoms
  [("退役军人在接受学历教育时，按照国家有关规定享受", .aidRules), ("学费", .tuition),
   ("和助学金资助", .grant), ("等国家教育资助政策", .otherAid)]

@[norm_projection] def aidProjection :=
  aidTerms.statement .right "退役军人"
    (prerequisites := ["接受学历教育"])
    (decode := fun text => aidTerms.decodeChain
      ["退役军人在接受学历教育时，按照国家有关规定享受", "学费", "和助学金资助"]
      ("退役军人在接受学历教育时，" ++ text))

@[legal_model] def recruitmentText : LegalModel (List Element) :=
  recruitment.withExpected [.separatePlan, .separateAdmission, .otherRecruitment]

@[legal_model] def recruitmentTerms := recruitmentText.mapAtoms
  [("高等学校根据国家统筹安排，可以通过单列计划", .separatePlan), ("单独招生", .separateAdmission),
   ("等方式招考退役军人", .otherRecruitment)]

@[norm_projection] def recruitmentProjection :=
  recruitmentTerms.statement .permission "高等学校"
    (prerequisites := ["根据国家统筹安排"])
    (decode := fun text => do
      let [head, tail] := text.splitOn "、" | none
      let a ← recruitmentTerms.decodeWrapped "高等学校根据国家统筹安排，" "" head
      let b ← recruitmentTerms.decodeChain ["单独招生"] tail
      return a ++ b)

@[legal_model] def schoolText : LegalModel (List Element) :=
  school.withExpected [.preserve, .returnWithinTwoYears, .majorChange, .graduateConditions, .preference]

@[legal_model] def schoolTerms := schoolText.mapAtoms
  [("现役军人入伍前已被普通高等学校录取或者是正在普通高等学校就学的学生，服现役期间保留入学资格或者学籍", .preserve),
   ("退役后两年内允许入学或者复学", .returnWithinTwoYears),
   ("可以按照国家有关规定转入本校其他专业学习", .majorChange),
   ("达到报考研究生条件的", .graduateConditions),
   ("按照国家有关规定享受优惠政策", .preference)]

@[norm_projection] def schoolProjection :=
  schoolTerms.statement .right "入伍前已被普通高等学校录取或者是正在普通高等学校就学的学生"
    (prerequisites := ["退出现役后两年内"])
    (proceduralTiming := some "退役后两年内")
    (decode := fun text => do
      let [head, tail] := text.splitOn "。" | none
      let a ← schoolTerms.decodeParts "，"
        ["现役军人入伍前已被普通高等学校录取或者是正在普通高等学校就学的学生，", "", ""] head
      let b ← schoolTerms.decodeParts "，" ["", ""] tail
      return a ++ b)
    (variants := [(fun _ => "服现役期间保留入学资格或者学籍，退役后三年内允许入学或者复学，可以按照国家有关规定转入本校其他专业学习。达到报考研究生条件的，按照国家有关规定享受优惠政策", none)])

@[legal_model] def resourceTerms := resources.mapAtoms
  [("国家依托和支持普通高等学校", .university), ("职业院校（含技工院校）", .vocational),
   ("专业培训机构", .professional), ("等教育资源，为退役军人提供职业技能培训", .other)]

@[norm_projection] def resourceProjection :=
  resourceTerms.statement .duty "国家"
    (decode := fun text => do
      let [a,b,c] := text.splitOn "、" | none
      let x ← resourceTerms.decodeWrapped "国家" "" a
      let y ← resourceTerms.decode b
      let z ← resourceTerms.decodeChain ["专业培训机构"] c
      return x ++ y ++ z)

@[legal_model] def subsidyText : LegalModel (List Element) :=
  subsidy.withExpected [.subsidyPolicy]

@[legal_model] def subsidyTerms :=
  subsidyText.mapSingle "退役军人未达到法定退休年龄需要就业创业的，可以享受职业技能培训补贴等相应扶持政策"

@[norm_projection] def subsidyProjection :=
  subsidyTerms.statement .right "未达到法定退休年龄需要就业创业的退役军人"
    (prerequisites := ["未达到法定退休年龄需要就业创业"])
    (decode := subsidyTerms.decodeWrapped "退役军人未达到法定退休年龄需要就业创业的，")

@[legal_model] def trainingText : LegalModel (List Element) :=
  training.withExpected [.freeTraining, .exam, .diploma, .qualification, .skillLevel, .referral]

@[legal_model] def trainingTerms := trainingText.mapAtoms
  [("军人退出现役，安置地人民政府应当根据就业需求组织其免费参加职业教育、技能培训", .freeTraining),
   ("经考试考核合格的", .exam), ("发给相应的学历证书", .diploma),
   ("职业资格证书", .qualification), ("或者职业技能等级证书", .skillLevel),
   ("并推荐就业", .referral)]

@[norm_projection] def trainingProjection :=
  trainingTerms.statement .duty "安置地人民政府"
    (prerequisites := ["军人退出现役"])
    (decode := fun text => do
      let [arrange, exam, awards] := text.splitOn "，" | none
      let [first, rest] := awards.splitOn "、" | none
      let a ← trainingTerms.decodeWrapped "军人退出现役，安置地人民政府应当" "" arrange
      let b ← trainingTerms.decode exam
      let c ← trainingTerms.decode first
      let d ← trainingTerms.decodeChain ["职业资格证书", "或者职业技能等级证书"] rest
      return a ++ b ++ c ++ d)
    (variants := [(fun _ => "根据就业需求组织其免费参加职业教育、技能培训，经考试考核合格的，发给相应的学历证书、职业资格证书或者职业技能等级证书", none)])

/-! 待核与明确排除。以下从输入分别刻画各分支。 -/

theorem aid_denied (s p : FactStatus) :
    aid.expected s p = .negated ↔ s = .negated ∨ p = .negated :=
  FactStatus.and_eq_negated_iff s p

theorem calendar_consensus (s d : Option Ymd) :
    let a := window.expected (some true) s d
    let b := window.expected (some false) s d
    window.expected none s d = if a = b then a else .undetermined := by
  cases s with
  | none => rfl
  | some start =>
    cases d with
    | none => rfl
    | some day =>
      simp only [window, LegalModel.literal]
      cases start.addYearsClamped? 2 <;> cases start.addYearsInclusive? 2 <;>
        cases day.valid <;> simp
      split <;> simp_all

theorem calendar_invalid (s d : Ymd) (mode : Option Bool)
    (h : s.valid = false ∨ d.valid = false) :
    window.expected mode (some s) (some d) = .undetermined := by
  rcases h with h | h
  · simp [window, LegalModel.literal, Ymd.addYearsClamped?, h]
  · cases mode <;> simp [window, LegalModel.literal, h] <;> split <;> simp_all

theorem prior_paths (f : SchoolFacts) (m : Option Bool) :
    let due := f.discharged.and (window.expected m f.releaseDate f.actionDate)
    let route := fun (p : Prior) (v : FactStatus) =>
      if f.prior = some p then v
      else if f.prior.isSome ∨ v = .negated then FactStatus.negated else .undetermined
    school.expected f m .retainOffer = route .admitted f.inService ∧
    school.expected f m .retainStatus = route .enrolled f.inService ∧
    school.expected f m .enter = route .admitted due ∧
    school.expected f m .resume = route .enrolled due := by
  simp only [school, LegalModel.withExpected]
  generalize f.discharged.and (window.expected m f.releaseDate f.actionDate) = t
  generalize f.inService = v
  rcases f.prior with _ | ⟨_ | _ | _⟩ <;> cases v <;> cases t <;> decide

theorem other_policies (f : SchoolFacts) (m : Option Bool) :
    (school.expected f m .changeMajor = .established ↔
      (f.prior = some .admitted ∨ f.prior = some .enrolled) ∧
      f.discharged = .established ∧ f.transferRules = .established) ∧
    (school.expected f m .changeMajor = .negated ↔
      f.prior = some .neither ∨ f.discharged = .negated ∨ f.transferRules = .negated) ∧
    (school.expected f m .postgraduate = .negated ↔
      f.graduateScope = .negated ∨ f.graduateEligible = .negated ∨
      f.graduatePolicy = .negated) := by
  rcases h : f.prior with _ | ⟨_ | _ | _⟩ <;>
    simp [school, LegalModel.withExpected, h, FactStatus.ofBool, FactStatus.or,
      FactStatus.and_eq_negated_iff, FactStatus.and_eq_established_iff]

theorem subsidy_denied (d r : Nat) (e b : FactStatus) :
    subsidy.expected (some d) (some r) e b = .negated ↔
      r ≤ d ∨ (e = .negated ∧ b = .negated) := by
  by_cases h : d < r <;>
    simp [subsidy, LegalModel.literal, h, FactStatus.ofBool, ← Nat.not_lt,
      FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 复学逾期且已达到法定退休年龄。固定按需求组织，仅改变免费事实。 -/
theorem late_training_check (f : SchoolFacts) (d r : Nat) (h : r ≤ d)
    (hs : f.releaseDate = some ⟨2023,3,1⟩) (ha : f.actionDate = some ⟨2025,3,2⟩)
    (e b free passed completed : FactStatus) :
    school.expected f none .resume = .negated ∧
    subsidy.expected (some d) (some r) e b = .negated ∧
    training.expected .established free passed completed .organize = free := by
  have hw : window.expected none f.releaseDate f.actionDate = .negated := by
    rw [hs, ha]
    exact anniversary_split.2.2.2.2.2
  refine ⟨?_, ?_, FactStatus.established_and free⟩
  · simp [school, LegalModel.withExpected, hw, FactStatus.and_eq_negated_iff]
  · exact (subsidy_denied d r e b).mpr (.inl h)

theorem subsidy_missing (d r : Option Nat) (e b : FactStatus)
    (h : d = none ∨ r = none) :
    subsidy.expected d r e b =
      if e = .negated ∧ b = .negated then .negated else .undetermined := by
  rcases h with rfl | rfl
  · cases e <;> cases b <;> rfl
  · cases d <;> cases e <;> cases b <;> rfl

theorem training_status (d f p c : FactStatus) :
    (training.expected d f p c .organize = .established ↔
      d = .established ∧ f = .established) ∧
    (training.expected d f p c .organize = .negated ↔
      d = .negated ∨ f = .negated) ∧
    training.expected d f p c .awardAndRefer = p ∧
    (training.expected d f p c .outstanding = .established ↔
      p = .established ∧ c = .negated) ∧
    (training.expected d f p c .outstanding = .negated ↔
      p = .negated ∨ c = .established) := by
  cases p <;> cases c <;>
    exact ⟨FactStatus.and_eq_established_iff d f, FactStatus.and_eq_negated_iff d f,
      rfl, by simp only [training, LegalModel.literal]; decide⟩

theorem calendar_outside (s d a b : Ymd) (ha : s.addYearsClamped? 2 = some a)
    (hb : s.addYearsInclusive? 2 = some b) (hd : d.valid = true) :
    (window.expected (some false) (some s) (some d) = .negated ↔
      s.lt d = false ∨ d.le a = false) ∧
    (window.expected (some true) (some s) (some d) = .negated ↔
      s.le d = false ∨ d.le b = false) := by
  simp only [window, LegalModel.literal, ha, hb, hd, ite_true]
  cases s.lt d <;> cases d.le a <;> cases s.le d <;> cases d.le b <;> decide

/-- 已获复学许可但尚未返校，单凭许可不能确认在读资助。实际在读后仍需逐项核政策。 -/
theorem resume_and_aid (f : SchoolFacts) (m : Option Bool) (policy : FactStatus)
    (h : f.prior = some .enrolled) (hd : f.discharged = .established)
    (hw : window.expected m f.releaseDate f.actionDate = .established) :
    school.expected f m .resume = .established ∧
    aid.expected .negated policy = .negated ∧
    aid.expected .established policy = policy ∧
    aid.expected .undetermined policy =
      if policy = .negated then .negated else .undetermined := by
  refine ⟨(separate_routes f m h hd).2.1.trans hw, ?_⟩
  cases policy <;> decide

end CnLaw.Semantics.VeteransProtection.Education
