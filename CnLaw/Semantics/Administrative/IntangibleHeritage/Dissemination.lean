import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国非物质文化遗产法》第32至35条：宣传、教育和研究
2011-02-25 通过，2011-06-01 施行。https://whly.hebei.gov.cn/c/2024-04-08/576803.html
同一主体可具多重身份。按事项查本款的适用和履行，鼓励事项单列。
-/

namespace CnLaw.Semantics.IntangibleHeritage.Dissemination
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (Level)
open FactStatus

/-- 核验事项。政府组织工作、媒体宣传和机构直接宣传分别取证。 -/
@[legal_model, legal_non_action] inductive Point where
  | localConditions | effectiveMeasures | cultureDepartment | otherDepartments
  | organizedPublicity | organizedDisplay
  | science | protectionMethods | preservationMethods | documentation
  | projectCompilation | publication | otherEncouraged
  | educationRules | heritageEducation
  | mediaPublicity | knowledge
  | heritageCompilation | research | exchange | projectPublicity | projectDisplay
  deriving DecidableEq, Repr

@[legal_model] def government : LegalModel (List Point) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_056", "2011-02-25"⟩ (.ordinary 32) "1"
    "县级以上人民政府应当结合实际情况，采取有效措施，组织文化主管部门和其他有关部门宣传、展示非物质文化遗产代表性项目。").literalModel
    "县级以上人民政府结合实际采取有效措施，组织两类部门宣传和展示代表性项目。"
    "按整体组织工作核对，不要求每个部门各自包办两项工作。"
    [.localConditions, .effectiveMeasures, .cultureDepartment, .otherDepartments, .organizedPublicity, .organizedDisplay]

@[legal_model] def governmentMap : LegalModel.EnumerationMapping government :=
  government.mapSingleExplicit "县级以上人民政府应当结合实际情况，采取有效措施，组织文化主管部门和其他有关部门宣传、展示非物质文化遗产代表性项目"
    [.localConditions, .effectiveMeasures, .cultureDepartment, .otherDepartments, .organizedPublicity, .organizedDisplay]

@[norm_projection] def governmentProjection : LegalModel.EnumerationProjection government :=
  governmentMap.statement .duty "县级以上人民政府"
    (decode := governmentMap.decodeExact
      "结合实际情况，采取有效措施，组织文化主管部门和其他有关部门宣传、展示非物质文化遗产代表性项目"
      "县级以上人民政府应当结合实际情况，采取有效措施，组织文化主管部门和其他有关部门宣传、展示非物质文化遗产代表性项目")

@[legal_model] def policy : LegalModel (List Point) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_056", "2011-02-25"⟩ (.ordinary 33) "1"
    "国家鼓励开展与非物质文化遗产有关的科学技术研究和非物质文化遗产保护、保存方法研究，鼓励开展非物质文化遗产的记录和非物质文化遗产代表性项目的整理、出版等活动。").literalModel
    "国家鼓励科技和保护、保存方法研究，鼓励非遗记录及代表性项目整理、出版等活动。"
    "末项保留等字，是否属于其他受鼓励活动另核。鼓励不产生本款履行缺项。"
    [.science, .protectionMethods, .preservationMethods, .documentation, .projectCompilation, .publication, .otherEncouraged]

@[legal_model] def policyMap : LegalModel.EnumerationMapping policy :=
  policy.mapSingleExplicit "国家鼓励开展与非物质文化遗产有关的科学技术研究和非物质文化遗产保护、保存方法研究，鼓励开展非物质文化遗产的记录和非物质文化遗产代表性项目的整理、出版等活动"
    [.science, .protectionMethods, .preservationMethods, .documentation, .projectCompilation, .publication, .otherEncouraged]

@[norm_projection] def policyProjection : LegalModel.EnumerationProjection policy :=
  policyMap.statement .purpose "国家"
    (decode := policyMap.decodeExact
      "鼓励开展与非物质文化遗产有关的科学技术研究和非物质文化遗产保护、保存方法研究，鼓励开展非物质文化遗产的记录和非物质文化遗产代表性项目的整理、出版等活动"
      "国家鼓励开展与非物质文化遗产有关的科学技术研究和非物质文化遗产保护、保存方法研究，鼓励开展非物质文化遗产的记录和非物质文化遗产代表性项目的整理、出版等活动")

@[legal_model] def school : LegalModel (List Point) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_056", "2011-02-25"⟩ (.ordinary 34) "1"
    "学校应当按照国务院教育主管部门的规定，开展相关的非物质文化遗产教育。").literalModel
    "学校开展相关非遗教育并遵循国务院教育主管部门的规定。"
    "相关规定及符合情况由外部核定。"
    [.educationRules, .heritageEducation]

@[legal_model] def schoolMap : LegalModel.EnumerationMapping school :=
  school.mapSingleExplicit "学校应当按照国务院教育主管部门的规定，开展相关的非物质文化遗产教育"
    [.educationRules, .heritageEducation]

@[norm_projection] def schoolProjection : LegalModel.EnumerationProjection school :=
  schoolMap.statement .duty "学校"
    (decode := schoolMap.decodeExact
      "按照国务院教育主管部门的规定，开展相关的非物质文化遗产教育"
      "学校应当按照国务院教育主管部门的规定，开展相关的非物质文化遗产教育")

@[legal_model] def media : LegalModel (List Point) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_056", "2011-02-25"⟩ (.ordinary 34) "2"
    "新闻媒体应当开展非物质文化遗产代表性项目的宣传，普及非物质文化遗产知识。").literalModel
    "新闻媒体须宣传代表性项目并普及非遗知识。"
    "两项分别核实，一次报道可以同时满足两项。"
    [.mediaPublicity, .knowledge]

@[legal_model] def mediaMap : LegalModel.EnumerationMapping media :=
  media.mapSingleExplicit "新闻媒体应当开展非物质文化遗产代表性项目的宣传，普及非物质文化遗产知识"
    [.mediaPublicity, .knowledge]

@[norm_projection] def mediaProjection : LegalModel.EnumerationProjection media :=
  mediaMap.statement .duty "新闻媒体"
    (decode := mediaMap.decodeExact
      "开展非物质文化遗产代表性项目的宣传，普及非物质文化遗产知识"
      "新闻媒体应当开展非物质文化遗产代表性项目的宣传，普及非物质文化遗产知识")

@[legal_model] def institution : LegalModel (List Point) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_056", "2011-02-25"⟩ (.ordinary 35) "1"
    "图书馆、文化馆、博物馆、科技馆等公共文化机构和非物质文化遗产学术研究机构、保护机构以及利用财政性资金举办的文艺表演团体、演出场所经营单位等，应当根据各自业务范围，开展非物质文化遗产的整理、研究、学术交流和非物质文化遗产代表性项目的宣传、展示。").literalModel
    "按机构各自业务范围核非遗整理、研究、学术交流和代表性项目宣传、展示。"
    "公共文化机构、非遗学术研究机构和保护机构独立列入。财政性资金举办类别及等字范围据外部认定。"
    [.heritageCompilation, .research, .exchange, .projectPublicity, .projectDisplay]

@[legal_model] def institutionMap : LegalModel.EnumerationMapping institution :=
  institution.mapSingleExplicit "图书馆、文化馆、博物馆、科技馆等公共文化机构和非物质文化遗产学术研究机构、保护机构以及利用财政性资金举办的文艺表演团体、演出场所经营单位等，应当根据各自业务范围，开展非物质文化遗产的整理、研究、学术交流和非物质文化遗产代表性项目的宣传、展示"
    [.heritageCompilation, .research, .exchange, .projectPublicity, .projectDisplay]

@[norm_projection] def institutionProjection : LegalModel.EnumerationProjection institution :=
  institutionMap.statement .duty "图书馆、文化馆、博物馆、科技馆等公共文化机构和非物质文化遗产学术研究机构、保护机构以及利用财政性资金举办的文艺表演团体、演出场所经营单位等"
    (decode := institutionMap.decodeExact
      "根据各自业务范围，开展非物质文化遗产的整理、研究、学术交流和非物质文化遗产代表性项目的宣传、展示"
      "图书馆、文化馆、博物馆、科技馆等公共文化机构和非物质文化遗产学术研究机构、保护机构以及利用财政性资金举办的文艺表演团体、演出场所经营单位等，应当根据各自业务范围，开展非物质文化遗产的整理、研究、学术交流和非物质文化遗产代表性项目的宣传、展示")

/-- 财政性资金举办的团体、经营单位等按已核定的类别输入。与前列机构可重合。
otherCovered 保留经认定属于开放列举的其余主体，不能由名单缺席推定排除。 -/
@[legal_model] structure Profile where
  peopleGovernment : FactStatus := .undetermined
  level : Option Level := none
  isSchool : FactStatus := .undetermined
  news : FactStatus := .undetermined
  publicCulture : FactStatus := .undetermined
  heritageInstitute : FactStatus := .undetermined
  heritageProtection : FactStatus := .undetermined
  performingGroup : FactStatus := .undetermined
  venueOperator : FactStatus := .undetermined
  publiclyFounded : FactStatus := .undetermined
  otherCovered : FactStatus := .undetermined

@[legal_model] def covered : LegalModel (Profile → FactStatus) :=
  institution.reading.source.literalModel
    "前列三类独立适用。文艺表演团体、演出场所经营单位按利用财政性资金举办这一共同限定核验。"
    "仅获补助不能据此认定举办资金。等字范围、主管认定或修饰范围存疑时保留未定。"
    (fun a => ((a.publicCulture.or a.heritageInstitute).or a.heritageProtection).or
      (((a.performingGroup.or a.venueOperator).and a.publiclyFounded).or a.otherCovered))

/-- 五款恰好覆盖每个核验项一次，防止分支顺序遮蔽另一款或遗漏事项。
同一实际活动仍可提供多个不同核验项的证据。 -/
theorem point_partition (p : Point) :
    (government.expected ++ policy.expected ++ school.expected ++ media.expected ++
      institution.expected).count p = 1 := by
  cases p <;> decide

/-- 每项只有一个来源。第33条的鼓励不作为强制义务来源。 -/
@[legal_model] def dutyScope : LegalModel (Profile → (Point → FactStatus) → Point → FactStatus) :=
  institution.reading.source.literalModel
    "政府按县级起算，学校和媒体分别适用，机构还须逐项核业务范围。"
    "同一主体按各身份分别核对。否定仅指这五款未就该核验项课以义务。"
    (fun a business p =>
      if p ∈ government.expected then
        a.peopleGovernment.and (match a.level with
          | none => .undetermined
          | some .belowCounty => .negated
          | some .county | some .aboveCounty => .established)
      else if p ∈ school.expected then a.isSchool
      else if p ∈ media.expected then a.news
      else if p ∈ institution.expected then (covered.expected a).and (business p)
      else .negated)
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨government.reading.source, .relatedProvision, "政府组织事项。"⟩,
      ⟨policy.reading.source, .relatedProvision, "鼓励事项。"⟩,
      ⟨school.reading.source, .relatedProvision, "学校教育。"⟩,
      ⟨media.reading.source, .relatedProvision, "新闻媒体宣传与普及。"⟩])
    (externalFacts := ["同一主体各类身份、层级、举办资金及每一事项是否在业务范围内。"])

/-- 成果和明确未完成分别取证，缺证或相互抵触均留待核实。 -/
@[legal_model] structure Record where
  done : List Point
  absent : List Point

@[legal_model, legal_non_action] inductive Result where
  | encouraged | outside | checkScope | checkEvidence | fulfilled | missing
  deriving DecidableEq, Repr

-- 五种核验状态是适用范围与证据的组合结果，法条没有列举这些状态。
attribute [legal_auxiliary "主体或事项已核定在本款范围外"] Result.outside
attribute [legal_auxiliary "身份、层级或业务范围待核的流程状态"] Result.checkScope
attribute [legal_auxiliary "已确定适用但履行证据缺失或冲突"] Result.checkEvidence
attribute [legal_auxiliary "仅有已完成记录的核验结果，不评价整体合规性"] Result.fulfilled
attribute [legal_auxiliary "仅有明确未完成记录的核验结果，不认定违法"] Result.missing

/-- 第33条明示的国家态度，与受鼓励的活动清单分开绑定。 -/
@[legal_model] def policyEffect : LegalModel (List Result) :=
  policy.reading.source.literalModel
    "国家鼓励本条所列活动。"
    "两处鼓励共用同一标记，不排除其他条款独立设定义务。"
    [.encouraged]

@[legal_model] def policyEffectMap : LegalModel.EnumerationMapping policyEffect :=
  policyEffect.mapSingleExplicit "国家鼓励" [.encouraged]

/-- 对已归类的事项逐项输出，不把正反证据冲突变成不履行。 -/
@[legal_model] def review : LegalModel (Profile → (Point → FactStatus) → Record → Point → Result) :=
  policy.reading.source.literalModel
    "第33条只标记鼓励。其他款先定主体和事项范围，再区分已履行、明确欠缺、证据待核。"
    "鼓励标记以已核明属于该鼓励类别为限。缺项不推定处罚、过错或责任。"
    (fun a business r p =>
      if p ∈ policy.expected then policyEffect.expected.head (by decide)
      else match dutyScope.expected a business p with
        | .negated => .outside
        | .undetermined => .checkScope
        | .established =>
          match decide (p ∈ r.done), decide (p ∈ r.absent) with
          | true, false => .fulfilled
          | false, true => .missing
          | _, _ => .checkEvidence)
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨government.reading.source, .relatedProvision, "组织工作。"⟩,
      ⟨school.reading.source, .relatedProvision, "学校教育。"⟩,
      ⟨media.reading.source, .relatedProvision, "媒体工作。"⟩,
      ⟨institution.reading.source, .relatedProvision, "机构业务。"⟩])
    (externalFacts := ["同一期间、同一主体的各项肯定证据和明确否定证据。"])

/-- 按条文直接列出各项的主体与范围，独立核对适用状态和最终结果。
none 仅标记第33条鼓励事项，事实待核仍用 some .undetermined。 -/
theorem review_by_item (a : Profile) (b : Point → FactStatus) (r : Record) (p : Point) :
    let scope : Option FactStatus := match p with
      | .localConditions | .effectiveMeasures | .cultureDepartment | .otherDepartments
      | .organizedPublicity | .organizedDisplay =>
        some (a.peopleGovernment.and (match a.level with
          | none => .undetermined
          | some .belowCounty => .negated
          | some .county | some .aboveCounty => .established))
      | .science | .protectionMethods | .preservationMethods | .documentation
      | .projectCompilation | .publication | .otherEncouraged => none
      | .educationRules | .heritageEducation => some a.isSchool
      | .mediaPublicity | .knowledge => some a.news
      | .heritageCompilation | .research | .exchange | .projectPublicity | .projectDisplay =>
        let subject := ((a.publicCulture.or a.heritageInstitute).or a.heritageProtection).or
          (((a.performingGroup.or a.venueOperator).and a.publiclyFounded).or a.otherCovered)
        some (subject.and (b p))
    dutyScope.expected a b p = scope.getD .negated ∧
    review.expected a b r p =
      match scope with
      | none => .encouraged
      | some status => match status with
        | .negated => .outside
        | .undetermined => .checkScope
        | .established =>
          match decide (p ∈ r.done), decide (p ∈ r.absent) with
          | true, false => .fulfilled
          | false, true => .missing
          | _, _ => .checkEvidence := by
  cases p <;> exact ⟨rfl, rfl⟩

theorem missing_iff (a : Profile) (b : Point → FactStatus) (r : Record) (p : Point) :
    review.expected a b r p = .missing ↔
      p ∉ policy.expected ∧ dutyScope.expected a b p = .established ∧
      p ∉ r.done ∧ p ∈ r.absent := by
  by_cases hp : p ∈ policy.expected
  · simp [review, policyEffect, LawSource.SourceText.literalModel, LegalModel.literal, hp]
  · cases h : dutyScope.expected a b p <;>
      simp [review, LawSource.SourceText.literalModel, LegalModel.literal, h, hp]
    by_cases hd : p ∈ r.done <;> by_cases hn : p ∈ r.absent <;> simp [hd, hn]

theorem encouragement_only (a : Profile) (b : Point → FactStatus) (r : Record) (p : Point) :
    review.expected a b r p = .encouraged ↔ p ∈ policy.expected := by
  simp only [review, LawSource.SourceText.literalModel, LegalModel.literal]
  split
  · exact iff_of_true rfl (by assumption)
  · split <;> try split
    all_goals simp_all

theorem county_display (a : Profile) (b : Point → FactStatus) (r : Record) :
    review.expected a b r .organizedDisplay = .missing ↔
      (a.peopleGovernment = .established ∧
        (a.level = some .county ∨ a.level = some .aboveCounty)) ∧
      .organizedDisplay ∉ r.done ∧ .organizedDisplay ∈ r.absent := by
  rw [missing_iff]
  change (Point.organizedDisplay ∉ policy.expected ∧
    a.peopleGovernment.and (match a.level with
      | none => .undetermined
      | some .belowCounty => .negated
      | some .county | some .aboveCounty => .established) = .established ∧ _) ↔ _
  rw [FactStatus.and_eq_established_iff]
  have hp : Point.organizedDisplay ∉ policy.expected := by decide
  cases a.level with
  | none => simp [hp]
  | some l => cases l <;> simp [hp]

theorem covered_iff (a : Profile) :
    covered.expected a = .established ↔
      ((a.publicCulture = .established ∨ a.heritageInstitute = .established) ∨
        a.heritageProtection = .established) ∨
      (((a.performingGroup = .established ∨ a.venueOperator = .established) ∧
        a.publiclyFounded = .established) ∨ a.otherCovered = .established) := by
  simp only [covered, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff]

theorem research_gap (a : Profile) (b : Point → FactStatus) (r : Record) :
    review.expected a b r .research = .missing ↔
      (covered.expected a = .established ∧ b .research = .established) ∧
      .research ∉ r.done ∧ .research ∈ r.absent := by
  rw [missing_iff]
  have hp : Point.research ∉ policy.expected := by decide
  have hs : dutyScope.expected a b .research =
      (covered.expected a).and (b .research) := rfl
  simp [hp, hs, FactStatus.and_eq_established_iff]

/-- 一项科技研究属于鼓励范围，并不免除机构业务内的研究工作。 -/
theorem research_roles (a : Profile) (b : Point → FactStatus)
    (ha : a.heritageInstitute = .established) (hb : b .research = .established) :
    review.expected a b ⟨[], [.science, .research]⟩ .science = .encouraged ∧
    review.expected a b ⟨[], [.science, .research]⟩ .research = .missing := by
  constructor
  · rfl
  · rw [research_gap, covered_iff]
    simp [ha, hb]

/-- 第34条第2款只看新闻媒体身份。两项适用范围相同，履行证据分别核对。 -/
theorem media_boundary (a : Profile) (b : Point → FactStatus) (r : Record) :
    let expected := fun p : Point =>
      match a.news with
      | .negated => Result.outside
      | .undetermined => .checkScope
      | .established =>
        match decide (p ∈ r.done), decide (p ∈ r.absent) with
        | true, false => .fulfilled
        | false, true => .missing
        | _, _ => .checkEvidence
    review.expected a b r .mediaPublicity = expected .mediaPublicity ∧
    review.expected a b r .knowledge = expected .knowledge := by
  exact ⟨rfl, rfl⟩

/-- 兼具两种身份时，完成学校教育和项目宣传仍可能漏掉知识普及。 -/
theorem dual_role (b : Point → FactStatus) :
    let a : Profile := { isSchool := .established, news := .established }
    let r : Record := ⟨[.educationRules, .heritageEducation, .mediaPublicity], [.knowledge]⟩
    review.expected a b r .educationRules = .fulfilled ∧
    review.expected a b r .heritageEducation = .fulfilled ∧
    review.expected a b r .mediaPublicity = .fulfilled ∧
    review.expected a b r .knowledge = .missing := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem evidence_controls (b : Point → FactStatus) :
    let a : Profile := { news := .established }
    review.expected a b ⟨[], []⟩ .knowledge = .checkEvidence ∧
    review.expected a b ⟨[.knowledge], [.knowledge]⟩ .knowledge = .checkEvidence ∧
    review.expected a b ⟨[.knowledge], []⟩ .knowledge = .fulfilled ∧
    review.expected {} b ⟨[], [.knowledge]⟩ .knowledge = .checkScope := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem funding_boundary :
    let venue : Profile := {
      publicCulture := .negated, heritageInstitute := .negated,
      heritageProtection := .negated, venueOperator := .established, otherCovered := .negated }
    let check := fun (a : Profile) (v : FactStatus) =>
      review.expected a (fun _ => v) ⟨[.projectPublicity], [.projectDisplay]⟩ .projectDisplay
    check venue .established = .checkScope ∧
    check { venue with publiclyFounded := .negated } .established = .outside ∧
    check { venue with publiclyFounded := .established } .established = .missing ∧
    check { venue with publicCulture := .established, publiclyFounded := .negated }
      .established = .missing ∧
    check { venue with publiclyFounded := .established } .negated = .outside ∧
    check { venue with publiclyFounded := .established } .undetermined = .checkScope := by
  decide

theorem organization_boundary (b : Point → FactStatus) :
    let audit := fun (l : Option Level) =>
      review.expected { peopleGovernment := .established, level := l } b
        ⟨[.cultureDepartment, .organizedDisplay, .organizedPublicity], [.otherDepartments]⟩
        .otherDepartments
    audit (some .county) = .missing ∧ audit (some .aboveCounty) = .missing ∧
    audit (some .belowCounty) = .outside ∧ audit none = .checkScope := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 只核定同一机构的整理业务，不能把范围结论外推到其展示业务。 -/
theorem separate_business (a : Profile) (ha : covered.expected a = .established) :
    let b := fun p : Point => if p = .heritageCompilation then established else undetermined
    let r : Record := ⟨[], [.heritageCompilation, .projectDisplay]⟩
    review.expected a b r .heritageCompilation = .missing ∧
    review.expected a b r .projectDisplay = .checkScope := by
  simp [review, dutyScope, LawSource.SourceText.literalModel, LegalModel.literal,
    policy, government, school, media, institution, ha]
  exact ⟨rfl, rfl⟩

theorem education_boundary (b : Point → FactStatus) :
    let a : Profile := { isSchool := .established }
    let r : Record := ⟨[.heritageEducation], [.educationRules]⟩
    review.expected a b r .heritageEducation = .fulfilled ∧
    review.expected a b r .educationRules = .missing ∧
    review.expected a b ⟨[.heritageEducation], []⟩ .educationRules = .checkEvidence := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.IntangibleHeritage.Dissemination
