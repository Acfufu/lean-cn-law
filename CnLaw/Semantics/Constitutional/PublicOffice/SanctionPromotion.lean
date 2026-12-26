import CnLaw.Semantics.Constitutional.PublicOffice.SanctionChoices

/-!
# 《中华人民共和国公职人员政务处分法》第19至21条的晋升限制和撤职处理
2020-06-20 通过，2020-07-01 施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ab57f6e13fa04bb0be9401980ae52af5.html
对同一项处分逐条核对。以条号选择候选身份范围，另核本人是否属于该范围。
撤职决定的执行与拟晋升时的期内限制分别判断。
-/

namespace CnLaw.Semantics.PublicOffice.SanctionPromotion
open CnLaw CnLaw.Organization CnLaw.Semantics.PublicOffice.SanctionChoices

/-- 比较的是人事或待遇项目，岗位与岗位等级、工资档次与薪酬待遇等级分别记录。 -/
@[legal_model, legal_non_action] inductive Item where
  | office | rank | serviceRank | level | post | staffGrade | title | postGrade
  | wageStep | payGrade | wage | benefits | remuneration
  deriving DecidableEq

/-- 各条适用范围分别核实。第20条两类人员共用同一组项目。 -/
@[legal_model, legal_non_action] inductive Track where
  | civil | institution | enterprise
  deriving DecidableEq

@[legal_model] def art19Career : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 19) "1"
    "公务员以及参照《中华人民共和国公务员法》管理的人员在政务处分期内，不得晋升职务、职级、衔级和级别；").literalModel
    "第19条在政务处分期内，不得晋升职务、职级、衔级和级别。" "按该条完整主体范围核对，工资及薪酬晋档另核。"
    [.office, .rank, .serviceRank, .level]

@[legal_model] def art19CareerMapping : LegalModel.EnumerationMapping art19Career :=
  art19Career.mapSingleExplicit "公务员以及参照《中华人民共和国公务员法》管理的人员在政务处分期内，不得晋升职务、职级、衔级和级别"
    [.office, .rank, .serviceRank, .level]

@[norm_projection] def art19CareerProjection : LegalModel.EnumerationProjection art19Career :=
  art19CareerMapping.statement .prohibition "公务员以及参照《中华人民共和国公务员法》管理的人员"
    (decode := art19CareerMapping.decodeWrapped "公务员以及参照《中华人民共和国公务员法》管理的人员")
    (prerequisites := ["在政务处分期内"])

@[legal_model] def art19Subject : LegalModel (List Track) :=
  art19Career.reading.source.literalModel "第19条适用的人员范围。"
    "仅标识该条主体，个案是否属于此范围另核。" [.civil]

@[legal_model] def art19SubjectMapping : LegalModel.EnumerationMapping art19Subject :=
  art19Subject.mapSingleExplicit "公务员以及参照《中华人民共和国公务员法》管理的人员" [.civil]

@[legal_model] def art19Pay : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 19) "1"
    "其中，被记过、记大过、降级、撤职的，不得晋升工资档次。").literalModel
    "第19条不得晋升工资档次。" "其中承接同款人员和处分期，只核列举的四种处分。"
    [.wageStep]

@[legal_model] def art19PayMapping : LegalModel.EnumerationMapping art19Pay :=
  art19Pay.mapSingleExplicit "其中，被记过、记大过、降级、撤职的，不得晋升工资档次"
    [.wageStep]

@[norm_projection] def art19PayProjection : LegalModel.EnumerationProjection art19Pay :=
  art19PayMapping.statement .prohibition "被记过、记大过、降级、撤职的公务员以及参照《中华人民共和国公务员法》管理的人员"
    (decode := art19PayMapping.decodeWrapped "其中，被记过、记大过、降级、撤职的，")
    (prerequisites := ["被记过、记大过、降级、撤职"])

@[legal_model] def art19Cuts : LegalModel (List (List Item)) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 19) "1"
    "被撤职的，按照规定降低职务、职级、衔级和级别，同时降低工资和待遇。").literalModel
    "第19条按照规定降低职务、职级、衔级和级别，同时降低工资和待遇。" "外层各组须同时落实，每组至少一项，不判断具体幅度或额外措施是否合法。"
    [[.office], [.rank], [.serviceRank], [.level], [.wage], [.benefits]]

@[legal_model] def art19CutsMapping : LegalModel.EnumerationMapping art19Cuts :=
  art19Cuts.mapSingleExplicit "被撤职的，按照规定降低职务、职级、衔级和级别，同时降低工资和待遇"
    [[.office], [.rank], [.serviceRank], [.level], [.wage], [.benefits]]

@[norm_projection] def art19CutsProjection : LegalModel.EnumerationProjection art19Cuts :=
  art19CutsMapping.statement .duty "被撤职的公务员以及参照《中华人民共和国公务员法》管理的人员"
    (decode := art19CutsMapping.decodeWrapped "被撤职的，")
    (prerequisites := ["被撤职"])

@[legal_model] def art20Career : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 20) "1"
    "法律、法规授权或者受国家机关依法委托管理公共事务的组织中从事公务的人员，以及公办的教育、科研、文化、医疗卫生、体育等单位中从事管理的人员，在政务处分期内，不得晋升职务、岗位和职员等级、职称；").literalModel
    "第20条在政务处分期内，不得晋升职务、岗位和职员等级、职称。" "按该条完整主体范围核对，工资及薪酬晋档另核。"
    [.office, .post, .staffGrade, .title]

@[legal_model] def art20CareerMapping : LegalModel.EnumerationMapping art20Career :=
  art20Career.mapSingleExplicit "法律、法规授权或者受国家机关依法委托管理公共事务的组织中从事公务的人员，以及公办的教育、科研、文化、医疗卫生、体育等单位中从事管理的人员，在政务处分期内，不得晋升职务、岗位和职员等级、职称"
    [.office, .post, .staffGrade, .title]

@[norm_projection] def art20CareerProjection : LegalModel.EnumerationProjection art20Career :=
  art20CareerMapping.statement .prohibition "法律、法规授权或者受国家机关依法委托管理公共事务的组织中从事公务的人员，以及公办的教育、科研、文化、医疗卫生、体育等单位中从事管理的人员"
    (decode := art20CareerMapping.decodeWrapped "法律、法规授权或者受国家机关依法委托管理公共事务的组织中从事公务的人员，以及公办的教育、科研、文化、医疗卫生、体育等单位中从事管理的人员，")
    (prerequisites := ["在政务处分期内"])

@[legal_model] def art20Subject : LegalModel (List Track) :=
  art20Career.reading.source.literalModel "第20条适用的人员范围。"
    "仅标识该条主体，个案是否属于此范围另核。" [.institution]

@[legal_model] def art20SubjectMapping : LegalModel.EnumerationMapping art20Subject :=
  art20Subject.mapSingleExplicit "法律、法规授权或者受国家机关依法委托管理公共事务的组织中从事公务的人员，以及公办的教育、科研、文化、医疗卫生、体育等单位中从事管理的人员" [.institution]

@[legal_model] def art20Pay : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 20) "1"
    "其中，被记过、记大过、降级、撤职的，不得晋升薪酬待遇等级。").literalModel
    "第20条不得晋升薪酬待遇等级。" "其中承接同款人员和处分期，只核列举的四种处分。"
    [.payGrade]

@[legal_model] def art20PayMapping : LegalModel.EnumerationMapping art20Pay :=
  art20Pay.mapSingleExplicit "其中，被记过、记大过、降级、撤职的，不得晋升薪酬待遇等级"
    [.payGrade]

@[norm_projection] def art20PayProjection : LegalModel.EnumerationProjection art20Pay :=
  art20PayMapping.statement .prohibition "被记过、记大过、降级、撤职的上述人员"
    (decode := art20PayMapping.decodeWrapped "其中，被记过、记大过、降级、撤职的，")
    (prerequisites := ["被记过、记大过、降级、撤职"])

@[legal_model] def art20Cuts : LegalModel (List (List Item)) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 20) "1"
    "被撤职的，降低职务、岗位或者职员等级，同时降低薪酬待遇。").literalModel
    "第20条降低职务、岗位或者职员等级，同时降低薪酬待遇。" "外层各组须同时落实，每组至少一项，不判断具体幅度或额外措施是否合法。"
    [[.office, .post, .staffGrade], [.remuneration]]

@[legal_model] def art20CutsMapping : LegalModel.EnumerationMapping art20Cuts :=
  art20Cuts.mapSingleExplicit "被撤职的，降低职务、岗位或者职员等级，同时降低薪酬待遇"
    [[.office, .post, .staffGrade], [.remuneration]]

@[norm_projection] def art20CutsProjection : LegalModel.EnumerationProjection art20Cuts :=
  art20CutsMapping.statement .duty "被撤职的上述人员"
    (decode := art20CutsMapping.decodeWrapped "被撤职的，")
    (prerequisites := ["被撤职"])

@[legal_model] def art21Career : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 21) "1"
    "国有企业管理人员在政务处分期内，不得晋升职务、岗位等级和职称；").literalModel
    "第21条在政务处分期内，不得晋升职务、岗位等级和职称。" "按该条完整主体范围核对，工资及薪酬晋档另核。"
    [.office, .postGrade, .title]

@[legal_model] def art21CareerMapping : LegalModel.EnumerationMapping art21Career :=
  art21Career.mapSingleExplicit "国有企业管理人员在政务处分期内，不得晋升职务、岗位等级和职称"
    [.office, .postGrade, .title]

@[norm_projection] def art21CareerProjection : LegalModel.EnumerationProjection art21Career :=
  art21CareerMapping.statement .prohibition "国有企业管理人员"
    (decode := art21CareerMapping.decodeWrapped "国有企业管理人员")
    (prerequisites := ["在政务处分期内"])

@[legal_model] def art21Subject : LegalModel (List Track) :=
  art21Career.reading.source.literalModel "第21条适用的人员范围。"
    "仅标识该条主体，个案是否属于此范围另核。" [.enterprise]

@[legal_model] def art21SubjectMapping : LegalModel.EnumerationMapping art21Subject :=
  art21Subject.mapSingleExplicit "国有企业管理人员" [.enterprise]

@[legal_model] def art21Pay : LegalModel (List Item) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 21) "1"
    "其中，被记过、记大过、降级、撤职的，不得晋升薪酬待遇等级。").literalModel
    "第21条不得晋升薪酬待遇等级。" "其中承接同款人员和处分期，只核列举的四种处分。"
    [.payGrade]

@[legal_model] def art21PayMapping : LegalModel.EnumerationMapping art21Pay :=
  art21Pay.mapSingleExplicit "其中，被记过、记大过、降级、撤职的，不得晋升薪酬待遇等级"
    [.payGrade]

@[norm_projection] def art21PayProjection : LegalModel.EnumerationProjection art21Pay :=
  art21PayMapping.statement .prohibition "被记过、记大过、降级、撤职的国有企业管理人员"
    (decode := art21PayMapping.decodeWrapped "其中，被记过、记大过、降级、撤职的，")
    (prerequisites := ["被记过、记大过、降级、撤职"])

@[legal_model] def art21Cuts : LegalModel (List (List Item)) :=
  (LawSource.SourceText.inEdition ⟨"cn_02_046", "2020-06-20"⟩ (.ordinary 21) "1"
    "被撤职的，降低职务或者岗位等级，同时降低薪酬待遇。").literalModel
    "第21条降低职务或者岗位等级，同时降低薪酬待遇。" "外层各组须同时落实，每组至少一项，不判断具体幅度或额外措施是否合法。"
    [[.office, .postGrade], [.remuneration]]

@[legal_model] def art21CutsMapping : LegalModel.EnumerationMapping art21Cuts :=
  art21Cuts.mapSingleExplicit "被撤职的，降低职务或者岗位等级，同时降低薪酬待遇"
    [[.office, .postGrade], [.remuneration]]

@[norm_projection] def art21CutsProjection : LegalModel.EnumerationProjection art21Cuts :=
  art21CutsMapping.statement .duty "被撤职的国有企业管理人员"
    (decode := art21CutsMapping.decodeWrapped "被撤职的，")
    (prerequisites := ["被撤职"])

@[legal_model] def payGrades : LegalModel (List Grade) :=
  art19Pay.reading.source.literalModel "记过至撤职四种处分另限晋档。"
    "第20、21条列举相同，警告不在内。" [.demerit, .major, .downgrade, .removal]

@[legal_model] def payGradesMapping : LegalModel.EnumerationMapping payGrades :=
  { entries := [("记过", [.demerit]), ("记大过", [.major]), ("降级", [.downgrade]), ("撤职", [.removal])] }

/-- 按同一身份选定人事、待遇及撤职执行要求，避免交叉拼接。 -/
@[legal_model] structure Schedule where
  career : List Item
  pay : List Item
  cuts : List (List Item)

@[legal_model] def schedule : LegalModel (Track → Schedule) :=
  ⟨{ source := art19Career.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨art19Pay.reading.source, .relatedProvision, "公务员及参公人员晋档"⟩,
       ⟨art19Cuts.reading.source, .relatedProvision, "公务员及参公人员撤职"⟩,
       ⟨art20Career.reading.source, .relatedProvision, "授权或受托组织公务人员及所列公办单位管理人员"⟩,
       ⟨art20Pay.reading.source, .relatedProvision, "第20条晋档"⟩,
       ⟨art20Cuts.reading.source, .relatedProvision, "第20条撤职"⟩,
       ⟨art21Career.reading.source, .relatedProvision, "国有企业管理人员"⟩,
       ⟨art21Pay.reading.source, .relatedProvision, "第21条晋档"⟩,
       ⟨art21Cuts.reading.source, .relatedProvision, "第21条撤职"⟩,
       ⟨periods.reading.source, .relatedProvision, "第8条单项期间表，沿用各项月数"⟩,
       ⟨effects.reading.source, .relatedProvision, "决定作出即生效并起算"⟩]
     conclusion := "按主体选用同条的晋升项目、四种处分的晋档限制与撤职降低组合。"
     scopeNote := "身份有疑时逐条保留候选，不推定身份互斥，不合并处分。" },
   fun
   | .civil => ⟨art19Career.expected, art19Pay.expected, art19Cuts.expected⟩
   | .institution => ⟨art20Career.expected, art20Pay.expected, art20Cuts.expected⟩
   | .enterprise => ⟨art21Career.expected, art21Pay.expected, art21Cuts.expected⟩⟩

/-- 从决定作出日起已届满的完整日历月数。未知月数不影响开除无固定期间。 -/
@[legal_model] def inTerm : LegalModel (Grade → Option Nat → FactStatus) :=
  ⟨{ schedule.reading with
     conclusion := "单项决定已作出时，仅未满表列月数为期内。"
     scopeNote := "只计算期内，不判断期满是否自动解除。"
     externalFacts := ["假定该种处分，已满日历月数未知填 none。"] },
   fun g elapsed => match periods.expected.lookup g with
   | none => .negated
   | some limit => match elapsed with
     | none => .undetermined
     | some m => .ofBool (decide (m < limit))⟩

/-- 按候选处分逐项查询禁止晋升的依据。身份和决定作出情况均允许未定。 -/
@[legal_model] def barred : LegalModel
    (Track → FactStatus → Grade → FactStatus → Option Nat → Item → FactStatus) :=
  ⟨{ schedule.reading with
     conclusion := "期内一般晋升禁令适用于全部有期间的处分，晋档另须命中四种处分。"
     scopeNote := "否定仅表示本条期内禁令不成立，不推出可晋升。"
     externalFacts := ["本人属于该类、该项决定已经作出、已满月数和拟晋升项目。"] },
   fun t covered g made elapsed target =>
     let s := schedule.expected t
     covered.and (made.and ((inTerm.expected g elapsed).and
       (.ofBool (s.career.contains target ||
         (s.pay.contains target && payGrades.expected.contains g)))))⟩

/-- 是否应在执行本决定时按所列组合降低。不能由晋档禁止反推撤职。 -/
@[legal_model] def cutsDue : LegalModel (Grade → FactStatus → FactStatus → FactStatus) :=
  ⟨{ schedule.reading with
     conclusion := "本条所列人员被撤职时产生相应降低要求。"
     scopeNote := "只查撤职决定的原始效果，不判断事后补救。" },
   fun g covered made => covered.and (made.and (.ofBool (decide (g = .removal))))⟩

/-- 以撤职处理为前提，逐组核对实际降低情况。同步性单独核实。 -/
@[legal_model] def implemented : LegalModel (Track → (Item → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ schedule.reading with
     conclusion := "每组须有落实项目，人事项与待遇项还须同时降低。"
     scopeNote := "核对最低文字要求，不能从多个选项已落实推出额外降低有依据。"
     externalFacts := ["本人各项目按规定降低情况（按适用制度核实）及是否同时降低。"] },
   fun t lowered simultaneous =>
     simultaneous.and (.all ((schedule.expected t).cuts.map fun group =>
       .any (group.map lowered)))⟩

/-- 同一撤职决定下，核实有无未落实的最低要求。未证成缺项不等于已履行。 -/
@[legal_model] def shortfall : LegalModel
    (Track → FactStatus → Grade → FactStatus → (Item → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ schedule.reading with
     conclusion := "有撤职降低义务且执行组合确定欠缺，才确认未满足本条。"
     scopeNote := "不推导追责或救济后果。" },
   fun t c g d f s => (cutsDue.expected g c d).and (implemented.expected t f s).not⟩

/-- 独立核对单项处分的期限表，包括已满月数未知和开除无表列期间。 -/
private theorem term_status (g : Grade) (m : Option Nat) :
    inTerm.expected g m =
      let check := fun n : Nat => match m with
        | none => FactStatus.undetermined
        | some k => FactStatus.ofBool (decide (k < n))
      match g with
      | .warning => check 6
      | .demerit => check 12
      | .major => check 18
      | .downgrade | .removal => check 24
      | .expulsion => .negated := by
  cases g <;> cases m <;> rfl

theorem civil_execution (f : Item → FactStatus) (s : FactStatus) :
    implemented.expected .civil f s = .established ↔
      s = .established ∧ f .office = .established ∧ f .rank = .established ∧
      f .serviceRank = .established ∧ f .level = .established ∧
      f .wage = .established ∧ f .benefits = .established := by
  simp [implemented, schedule, art19Cuts, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.all, FactStatus.any, FactStatus.or_negated,
    FactStatus.and_eq_established_iff]

theorem institution_execution (f : Item → FactStatus) (s : FactStatus) :
    implemented.expected .institution f s = .established ↔
      s = .established ∧ (f .office = .established ∨ f .post = .established ∨
      f .staffGrade = .established) ∧ f .remuneration = .established := by
  simp [implemented, schedule, art20Cuts, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.all, FactStatus.any,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem enterprise_execution (f : Item → FactStatus) (s : FactStatus) :
    implemented.expected .enterprise f s = .established ↔
      s = .established ∧ (f .office = .established ∨ f .postGrade = .established) ∧
      f .remuneration = .established := by
  simp [implemented, schedule, art21Cuts, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.all, FactStatus.any,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 任意项目的完整三值输出。先独立列出三条的项目集合，再看处分种类。 -/
theorem promotion_status (t : Track) (c d : FactStatus) (g : Grade) (m : Option Nat) (x : Item) :
    barred.expected t c g d m x =
      let career : List Item := match t with
        | .civil => [.office, .rank, .serviceRank, .level]
        | .institution => [.office, .post, .staffGrade, .title]
        | .enterprise => [.office, .postGrade, .title]
      let pay : Item := match t with
        | .civil => .wageStep
        | _ => .payGrade
      if x ∈ career ∨ (x = pay ∧ g ∈ [Grade.demerit, .major, .downgrade, .removal])
      then c.and (d.and (inTerm.expected g m)) else .negated := by
  have kinds : payGrades.expected.contains g = decide (g ∈ [Grade.demerit, .major, .downgrade, .removal]) :=
    by cases g <;> decide
  have items : schedule.expected t = (match t with
    | .civil => ⟨[.office, .rank, .serviceRank, .level], [.wageStep], art19Cuts.expected⟩
    | .institution => ⟨[.office, .post, .staffGrade, .title], [.payGrade], art20Cuts.expected⟩
    | .enterprise => ⟨[.office, .postGrade, .title], [.payGrade], art21Cuts.expected⟩) := by
    cases t <;> rfl
  have mask (b : Bool) (a : FactStatus) :
      c.and (d.and (a.and (.ofBool b))) = if b then c.and (d.and a) else .negated := by
    cases b <;> simp [FactStatus.ofBool, FactStatus.and_negated, FactStatus.and_established]
  cases t <;> simp only [barred, items, kinds, mask, Bool.or_eq_true,
    Bool.and_eq_true, decide_eq_true_eq, List.contains_iff_mem, List.mem_singleton]

/-- 已确认主体和决定，月份未知时，四种处分的晋档限制待核，警告和开除不命中。 -/
theorem unknown_months_pay (t : Track) (g : Grade) :
    barred.expected t .established g .established none
      (match t with | .civil => .wageStep | _ => .payGrade) =
      match g with
      | .demerit | .major | .downgrade | .removal => .undetermined
      | .warning | .expulsion => .negated := by
  rw [promotion_status, term_status]
  cases t <;> cases g <;> decide

theorem wage_step_iff (g : Grade) (c d : FactStatus) (m : Option Nat) :
    barred.expected .civil c g d m .wageStep = .established ↔
      c = .established ∧ d = .established ∧ inTerm.expected g m = .established ∧
      (g = .demerit ∨ g = .major ∨ g = .downgrade ∨ g = .removal) := by
  rw [promotion_status]
  cases g <;> simp [FactStatus.and_eq_established_iff]

/-- 三条均禁止期内晋升职务。月数边界本身不证明处分已经解除。 -/
theorem office_boundary (t : Track) (g : Grade) (m : Nat) :
    barred.expected t .established g .established (some m) .office = .established ↔
      (g = .warning ∧ m < 6) ∨ (g = .demerit ∧ m < 12) ∨
      (g = .major ∧ m < 18) ∨ ((g = .downgrade ∨ g = .removal) ∧ m < 24) := by
  rw [promotion_status]
  have lift (b : Bool) : FactStatus.ofBool b = .established ↔ b = true := by cases b <;> decide
  cases t <;> cases g <;> simp [FactStatus.established_and, term_status, lift]

theorem removal_only (g : Grade) (c d : FactStatus) :
    cutsDue.expected g c d = .established ↔
      g = .removal ∧ c = .established ∧ d = .established := by
  cases g <;> cases c <;> cases d <;> decide

theorem uncertain_term (t : Track) :
    barred.expected t .established .warning .established none .office = .undetermined ∧
    barred.expected t .established .warning .established none .payGrade = .negated ∧
    barred.expected t .established .warning .established none .wageStep = .negated ∧
    barred.expected t .undetermined .removal .established (some 23) .office = .undetermined := by
  cases t <;> decide

/-- 对任意身份、决定和执行事实，分别展开三条的组合，不把未核清的降低项目当作未降。 -/
theorem shortfall_status (t : Track) (g : Grade) (c d : FactStatus)
    (f : Item → FactStatus) (s : FactStatus) :
    shortfall.expected t c g d f s =
      let reductions := match t with
        | .civil => (f .office).and ((f .rank).and ((f .serviceRank).and
            ((f .level).and ((f .wage).and (f .benefits)))))
        | .institution => ((f .office).or ((f .post).or (f .staffGrade))).and (f .remuneration)
        | .enterprise => ((f .office).or (f .postGrade)).and (f .remuneration)
      if g = .removal then (c.and d).and (s.and reductions).not else .negated := by
  cases t <;> by_cases h : g = .removal <;>
    simp [shortfall, cutsDue, h, implemented, schedule, art19Cuts, art20Cuts, art21Cuts,
      LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.all, FactStatus.any,
      FactStatus.ofBool, FactStatus.or_negated, FactStatus.and_established,
      FactStatus.and_negated, FactStatus.negated_and]

theorem enterprise_shortfall (g : Grade) (c d : FactStatus) (f : Item → FactStatus) (s : FactStatus) :
    shortfall.expected .enterprise c g d f s = .established ↔
      (g = .removal ∧ c = .established ∧ d = .established) ∧
      (s = .negated ∨ (f .office = .negated ∧ f .postGrade = .negated) ∨
       f .remuneration = .negated) := by
  rw [shortfall_status]
  by_cases h : g = .removal <;>
    simp [h, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
      FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

example : barred.expected .institution .established .demerit .established none .payGrade =
    .undetermined := by decide

/-- 同一公办单位管理人员，满五个月的警告仍限职称，晋档随处分改变。 -/
example :
    barred.expected .institution .established .warning .established (some 5) .title = .established ∧
    barred.expected .institution .established .warning .established (some 5) .payGrade = .negated ∧
    barred.expected .institution .established .demerit .established (some 5) .payGrade = .established ∧
    barred.expected .institution .established .warning .established (some 6) .title = .negated := by
  decide

/-- 同时降低职员等级与薪酬待遇满足第20条组合，不能替代第21条的岗位等级。 -/
example :
    let f := fun x : Item => FactStatus.ofBool (decide (x = .staffGrade ∨ x = .remuneration))
    implemented.expected .institution f .established = .established ∧
    implemented.expected .enterprise f .established = .negated ∧
    implemented.expected .institution f .negated = .negated := by
  decide

/-- 已降薪但人事项未核清，不能认定执行缺项。若只核实降薪且明确其余未降则不同。 -/
example :
    let f := fun x : Item => if x = .remuneration then FactStatus.established else .undetermined
    let onlyPay := fun x : Item => FactStatus.ofBool (decide (x = .remuneration))
    shortfall.expected .enterprise .established .removal .established f .undetermined = .undetermined ∧
    shortfall.expected .enterprise .established .removal .established onlyPay .undetermined = .established ∧
    shortfall.expected .enterprise .established .downgrade .established onlyPay .undetermined = .negated := by
  decide

/-- 公务员撤职，仅工资已降而待遇未降，其他项目即使全落实也有缺项。 -/
example :
    shortfall.expected .civil .established .removal .established
      (fun x => .ofBool (decide (x ≠ .benefits))) .established = .established := by
  decide

end CnLaw.Semantics.PublicOffice.SanctionPromotion
