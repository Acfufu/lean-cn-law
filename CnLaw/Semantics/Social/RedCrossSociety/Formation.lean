import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 设会依据、对外代表、名誉职务与法人资格

《中华人民共和国红十字会法》第7、9、10条，2017-02-24 修订，2017-05-08 施行。
https://wjw.wuxi.gov.cn/doc/2023/02/03/3874847.shtml

逐项询问本条能否提供依据。机构种类、相对层级和聘请主体由外部核定。
缺证或冲突用 none 或 undetermined。否定限于所问依据。
-/

namespace CnLaw.Semantics.Social.RedCrossSociety.Formation
open CnLaw CnLaw.Organization

/-- 本法中的组织形态，不作具体组织的身份标识。 -/
@[legal_model, legal_non_action] inductive Form where
  | general
  | localSociety
  | industry
  deriving DecidableEq

/-- 行业设会需分别核实的两点。 -/
@[legal_model, legal_non_action] inductive Criterion where
  | nationwide
  | needed
  deriving DecidableEq

/-- 所问职位。普通会长、副会长归入 other。 -/
@[legal_model, legal_non_action] inductive Office where
  | honoraryPresident
  | honoraryVicePresident
  | other
  deriving DecidableEq

/-- 拟聘请者在总会治理中的身份。 -/
@[legal_model, legal_non_action] inductive Appointer where
  | generalCouncil
  | other
  deriving DecidableEq

attribute [legal_auxiliary "已核实职位在第九条两种名誉职务之外，职位待核用 none"] Office.other
attribute [legal_auxiliary "已核实聘请者并非总会理事会，聘请者待核用 none"] Appointer.other

@[legal_source] def nationalSource : LawSource.SourceText where
  provision := ⟨.registered "cn_06_009", "2017-02-24", .ordinary 7, "1"⟩
  quotation := "全国建立中国红十字会总会。中国红十字会总会对外代表中国红十字会。"

@[legal_model] def national : LegalModel (List Form) :=
  nationalSource.literalModel
    "全国建立总会，由总会对外代表中国红十字会。"
    "限本款直接指定的代表，不判断个案委托。"
    [.general]

@[legal_model] def nationalMap : LegalModel.EnumerationMapping national :=
  national.mapSingleExplicit
    "全国建立中国红十字会总会。中国红十字会总会对外代表中国红十字会"
    [.general]

@[norm_projection] def nationalProjection : LegalModel.EnumerationProjection national :=
  nationalMap.statement .other "全国"
    (decode := nationalMap.decodeExact
      "建立中国红十字会总会。中国红十字会总会对外代表中国红十字会"
      "全国建立中国红十字会总会。中国红十字会总会对外代表中国红十字会")

@[legal_source] def districtSource : LawSource.SourceText where
  provision := ⟨.registered "cn_06_009", "2017-02-24", .ordinary 7, "2"⟩
  quotation := "县级以上地方按行政区域建立地方各级红十字会，根据实际工作需要配备专职工作人员。"

@[legal_model] def district : LegalModel (List Ordering) :=
  districtSource.literalModel
    "按行政区域设会包括县级本级及以上，配备专职人员另看实际工作需要。"
    "比较地方层级与县级，未规定具体人数。"
    [.eq, .gt]

@[legal_model] def districtMap : LegalModel.EnumerationMapping district :=
  district.mapSingleExplicit
    "县级以上地方按行政区域建立地方各级红十字会，根据实际工作需要配备专职工作人员"
    [.eq, .gt]

@[norm_projection] def districtProjection : LegalModel.EnumerationProjection district :=
  districtMap.statement .other "县级以上地方"
    (decode := districtMap.decodeExact
      "按行政区域建立地方各级红十字会，根据实际工作需要配备专职工作人员"
      "县级以上地方按行政区域建立地方各级红十字会，根据实际工作需要配备专职工作人员")

@[legal_source] def sectorSource : LawSource.SourceText where
  provision := ⟨.registered "cn_06_009", "2017-02-24", .ordinary 7, "3"⟩
  quotation := "全国性行业根据需要可以建立行业红十字会。"

@[legal_model] def sector : LegalModel (List Criterion) :=
  sectorSource.literalModel
    "全国性行业有需要时可以设会。"
    "只问许可依据，不推出必须设会。"
    [.nationwide, .needed]

@[legal_model] def sectorMap : LegalModel.EnumerationMapping sector :=
  sector.mapSingleExplicit
    "全国性行业根据需要可以建立行业红十字会"
    [.nationwide, .needed]

@[norm_projection] def sectorProjection : LegalModel.EnumerationProjection sector :=
  sectorMap.statement .permission "全国性行业"
    (decode := sectorMap.decodeExact
      "可以建立行业红十字会"
      "全国性行业根据需要可以建立行业红十字会")
    (prerequisites := ["根据需要"])

@[legal_source] def guidanceSource : LawSource.SourceText where
  provision := ⟨.registered "cn_06_009", "2017-02-24", .ordinary 7, "4"⟩
  quotation := "上级红十字会指导下级红十字会工作。"

@[legal_model] def guidance : LegalModel (List Ordering) :=
  guidanceSource.literalModel
    "指导方必须是相对受指导方的上级。"
    "比较已核定的上下级关系，行政级别本身不能证明这种关系。"
    [.gt]

@[legal_model] def guidanceMap : LegalModel.EnumerationMapping guidance :=
  guidance.mapSingleExplicit
    "上级红十字会指导下级红十字会工作"
    [.gt]

@[norm_projection] def guidanceProjection : LegalModel.EnumerationProjection guidance :=
  guidanceMap.statement .other "上级红十字会"
    (decode := guidanceMap.decodeExact
      "指导下级红十字会工作"
      "上级红十字会指导下级红十字会工作")

@[legal_source] def honoursSource : LawSource.SourceText where
  provision := ⟨.registered "cn_06_009", "2017-02-24", .ordinary 9, "1"⟩
  quotation := "中国红十字会总会可以设名誉会长和名誉副会长。名誉会长和名誉副会长由中国红十字会总会理事会聘请。"

@[legal_model] def honours : LegalModel (List (Form × Office × Appointer)) :=
  honoursSource.literalModel
    "总会可设两种名誉职务，聘请主体均为总会理事会。"
    "按拟聘职位逐项核对，不推定必须设置或已经聘请。"
    [(.general, .honoraryPresident, .generalCouncil), (.general, .honoraryVicePresident, .generalCouncil)]

@[legal_model] def honoursMap : LegalModel.EnumerationMapping honours :=
  honours.mapSingleExplicit
    "中国红十字会总会可以设名誉会长和名誉副会长。名誉会长和名誉副会长由中国红十字会总会理事会聘请"
    [(.general, .honoraryPresident, .generalCouncil), (.general, .honoraryVicePresident, .generalCouncil)]

@[norm_projection] def honoursProjection : LegalModel.EnumerationProjection honours :=
  honoursMap.statement .permission "中国红十字会总会"
    (decode := honoursMap.decodeExact
      "可以设名誉会长和名誉副会长。名誉会长和名誉副会长由中国红十字会总会理事会聘请"
      "中国红十字会总会可以设名誉会长和名誉副会长。名誉会长和名誉副会长由中国红十字会总会理事会聘请")

/-- 本条确认社会团体法人资格的两条路径。 -/
@[legal_model, legal_non_action] inductive Basis where
  | direct
  | acquisition
  deriving DecidableEq

@[legal_source] def personalitySource : LawSource.SourceText where
  provision := ⟨.registered "cn_06_009", "2017-02-24", .ordinary 10, "1"⟩
  quotation := "中国红十字会总会具有社会团体法人资格；地方各级红十字会、行业红十字会依法取得社会团体法人资格。"

@[legal_model] def personality : LegalModel (List (Form × Basis)) :=
  personalitySource.literalModel
    "总会具有社会团体法人资格，地方和行业红十字会走依法取得路径。"
    "分别核对法定具有与依法取得，不预设登记程序。"
    [(.general, .direct), (.localSociety, .acquisition), (.industry, .acquisition)]

@[legal_model] def personalityMap : LegalModel.EnumerationMapping personality :=
  personality.mapSingleExplicit
    "中国红十字会总会具有社会团体法人资格；地方各级红十字会、行业红十字会依法取得社会团体法人资格"
    [(.general, .direct), (.localSociety, .acquisition), (.industry, .acquisition)]

@[norm_projection] def personalityProjection : LegalModel.EnumerationProjection personality :=
  personalityMap.statement .composition "中国红十字会总会"
    (decode := personalityMap.decodeExact
      "具有社会团体法人资格；地方各级红十字会、行业红十字会依法取得社会团体法人资格"
      "中国红十字会总会具有社会团体法人资格；地方各级红十字会、行业红十字会依法取得社会团体法人资格")

/-- 对单项已知候选查表，缺证不当作未列入。 -/
@[legal_auxiliary "有限表中已知值的成员判断，输入缺失时保留未定"]
private def listed {α : Type} [DecidableEq α] (values : List α) : Option α → FactStatus
  | none => .undetermined
  | some x => if x ∈ values then .established else .negated

@[legal_model] def represents : LegalModel (Option Form → FactStatus) :=
  nationalSource.literalModel "核对第七条第一款指定的对外代表。"
    "输入已存在组织的类别，不核个别行为授权。"
    (listed national.expected)

/-- 所问地方方案是否符合本款设会范围，另核专职配员是否有需要。 -/
@[legal_model] def localBasis : LegalModel (Option Ordering → FactStatus → FactStatus) :=
  districtSource.literalModel "地方层级至少为县级，且方案按行政区域设会。"
    "外部核定地方相对县级的层级和方案的区域依据。"
    (fun level byArea => (listed district.expected level).and byArea)

@[legal_model] def staffing : LegalModel (Option Ordering → FactStatus → FactStatus → FactStatus) :=
  districtSource.literalModel "在该地方设会方案下，按实际工作需要配备专职人员。"
    "仅问该方案能否据本款确认配员需要，不判断实际在岗人数。"
    (fun level byArea need => (localBasis.expected level byArea).and need)

@[legal_model] def mayForm : LegalModel ((Criterion → FactStatus) → FactStatus) :=
  sectorSource.literalModel "行业设会许可要求同时满足全国性和需要。"
    "两项分别核实，需要由外部判断。"
    (fun f => FactStatus.all (sector.expected.map f))

@[legal_model] def guides : LegalModel (Option Ordering → FactStatus) :=
  guidanceSource.literalModel "核对拟指导方相对于另一红十字会的方向。"
    "同级或反向不命中，关系待核时不推定存在上下级。"
    (listed guidance.expected)

@[legal_model] def mayCreate : LegalModel (Option Form → Option Office → FactStatus) :=
  honoursSource.literalModel "设职许可只核组织种类和职位。"
    "不以已经确定聘请者为前提。"
    (fun body post => FactStatus.any (honours.expected.map fun row =>
      (listed [row.1] body).and (listed [row.2.1] post)))

@[legal_model] def appointment :
    LegalModel (Option Form → Option Office → Option Appointer → FactStatus) :=
  honoursSource.literalModel "拟聘请方案须在同一行匹配设职主体、职位和聘请者。"
    "任一已知不符可排除相应方案，身份待核不直接否定。"
    (fun body post who => FactStatus.any (honours.expected.map fun row =>
      (listed [row.1] body).and ((listed [row.2.1] post).and
        (listed [row.2.2] who))))

@[legal_model] def hasStatus : LegalModel (Option Form → FactStatus → FactStatus) :=
  personalitySource.literalModel "总会资格由法条直接确认，其他两类另核依法取得。"
    "针对已存在的红十字会。第二输入指该会依法取得资格的核实结果，仅在对应路径使用。"
    (fun body acquired => match body with
      | none => .undetermined
      | some kind => match personality.expected.lookup kind with
        | some .direct => .established
        | some .acquisition => acquired
        | none => .undetermined)

theorem local_iff (level : Option Ordering) (area : FactStatus) :
    localBasis.expected level area = .established ↔
      (level = some .eq ∨ level = some .gt) ∧ area = .established := by
  cases level with
  | none => cases area <;> decide
  | some rank => cases rank <;> cases area <;> decide

theorem local_excluded (level : Option Ordering) (area : FactStatus) :
    localBasis.expected level area = .negated ↔ level = some .lt ∨ area = .negated := by
  cases level with
  | none => cases area <;> decide
  | some rank => cases rank <;> cases area <;> decide

theorem staffing_iff (level : Option Ordering) (area need : FactStatus) :
    staffing.expected level area need = .established ↔
      ((level = some .eq ∨ level = some .gt) ∧ area = .established) ∧
        need = .established := by
  change (localBasis.expected level area).and need = .established ↔ _
  rw [FactStatus.and_eq_established_iff, local_iff]

theorem staffing_excluded (level : Option Ordering) (area need : FactStatus) :
    staffing.expected level area need = .negated ↔
      (level = some .lt ∨ area = .negated) ∨ need = .negated := by
  change (localBasis.expected level area).and need = .negated ↔ _
  rw [FactStatus.and_eq_negated_iff, local_excluded]

theorem county_boundary (need : FactStatus) :
    staffing.expected (some .eq) .established need = need ∧
    staffing.expected (some .lt) .established need = .negated ∧
    staffing.expected none .established need = FactStatus.undetermined.and need := by
  cases need <;> decide

theorem industry_iff (f : Criterion → FactStatus) :
    mayForm.expected f = .established ↔
      f .nationwide = .established ∧ f .needed = .established := by
  change FactStatus.all [f .nationwide, f .needed] = .established ↔ _
  simp [FactStatus.all, FactStatus.and_eq_established_iff]

theorem industry_excluded (f : Criterion → FactStatus) :
    mayForm.expected f = .negated ↔
      f .nationwide = .negated ∨ f .needed = .negated := by
  change FactStatus.all [f .nationwide, f .needed] = .negated ↔ _
  simp [FactStatus.all, FactStatus.and_eq_negated_iff]

theorem direction_iff (relation : Option Ordering) :
    guides.expected relation = .established ↔ relation = some .gt := by
  cases relation with
  | none => decide
  | some r => cases r <;> decide

theorem direction_excluded (relation : Option Ordering) :
    guides.expected relation = .negated ↔ relation = some .eq ∨ relation = some .lt := by
  cases relation with
  | none => decide
  | some r => cases r <;> decide

theorem appointment_rule (body : Option Form) (post : Option Office) (who : Option Appointer) :
    appointment.expected body post who =
      (mayCreate.expected body post).and (match who with
        | some .generalCouncil => .established
        | some .other => .negated
        | none => .undetermined) := by
  cases body <;> cases post <;> cases who <;>
    repeat' first | decide | rename_i x; cases x

theorem creation_iff (body : Option Form) (post : Option Office) :
    mayCreate.expected body post = .established ↔
      body = some .general ∧
        (post = some .honoraryPresident ∨ post = some .honoraryVicePresident) := by
  cases body <;> cases post <;> repeat' first | decide | rename_i x; cases x

/-- 组织已知不符时无需推定所问职位，反向亦然。 -/
theorem creation_excluded (body : Option Form) (post : Option Office) :
    mayCreate.expected body post = .negated ↔
      body = some .localSociety ∨ body = some .industry ∨ post = some .other := by
  cases body <;> cases post <;> repeat' first | decide | rename_i x; cases x

theorem status_paths (acquired : FactStatus) :
    hasStatus.expected (some .general) acquired = .established ∧
    hasStatus.expected (some .localSociety) acquired = acquired ∧
    hasStatus.expected (some .industry) acquired = acquired ∧
    hasStatus.expected none acquired = .undetermined := by
  cases acquired <;> decide

theorem representation_iff (body : Option Form) :
    represents.expected body = .established ↔ body = some .general := by
  cases body with
  | none => decide
  | some b => cases b <;> decide

theorem representation_excluded (body : Option Form) :
    represents.expected body = .negated ↔
      body = some .localSociety ∨ body = some .industry := by
  cases body with
  | none => decide
  | some b => cases b <;> decide

/-- 法人资格已经确认而第七条没有指定其为对外代表，恰好是两类依法取得者。 -/
theorem status_without_representation (body : Option Form) (acquired : FactStatus) :
    (hasStatus.expected body acquired = .established ∧
      represents.expected body = .negated) ↔
    (body = some .localSociety ∨ body = some .industry) ∧ acquired = .established := by
  cases body with
  | none => cases acquired <;> decide
  | some b => cases b <;> cases acquired <;> decide

/-- 取得法人资格且拟聘请方案符合第九条时，设职者必为总会。
    总会不需要另证依法取得。 -/
theorem status_and_appointment (body : Option Form) (acquired : FactStatus)
    (post : Option Office) (who : Option Appointer) :
    (hasStatus.expected body acquired = .established ∧
      appointment.expected body post who = .established) ↔
    body = some .general ∧
      (post = some .honoraryPresident ∨ post = some .honoraryVicePresident) ∧
      who = some .generalCouncil := by
  rw [appointment_rule, FactStatus.and_eq_established_iff, creation_iff]
  constructor
  · rintro ⟨_, ⟨hb, hp⟩, hw⟩
    refine ⟨hb, hp, ?_⟩
    cases who with
    | none => contradiction
    | some w => cases w <;> first | rfl | contradiction
  · rintro ⟨rfl, hp, rfl⟩
    exact ⟨(status_paths acquired).1, ⟨rfl, hp⟩, rfl⟩

/-- 全国性已核实，是否需要设会仍待核。 -/
example : mayForm.expected (fun
    | .nationwide => .established
    | .needed => .undetermined) = .undetermined := by decide

/-- 县级按区域设会，配员需要不明。会已成立仍须另核法人资格。 -/
example :
    localBasis.expected (some .eq) .established = .established ∧
    staffing.expected (some .eq) .established .undetermined = .undetermined ∧
    hasStatus.expected (some .localSociety) .undetermined = .undetermined := by decide

/-- 全国性行业确有需要且行业会已依法取得资格，仍不命中总会专属的条文。 -/
example :
    mayForm.expected (fun _ => .established) = .established ∧
    hasStatus.expected (some .industry) .established = .established ∧
    represents.expected (some .industry) = .negated ∧
    appointment.expected (some .industry) (some .honoraryPresident) none = .negated := by decide

/-- 总会可设名誉副会长，须区分待查、其他聘请者与总会理事会。 -/
example :
    mayCreate.expected (some .general) (some .honoraryVicePresident) = .established ∧
    appointment.expected (some .general) (some .honoraryVicePresident) none = .undetermined ∧
    appointment.expected (some .general) (some .honoraryVicePresident)
      (some .other) = .negated ∧
    appointment.expected (some .general) (some .honoraryVicePresident)
      (some .generalCouncil) = .established := by decide

/-- 职位已排除、仅缺证和聘请者已排除分别核对。 -/
example :
    mayCreate.expected none (some .other) = .negated ∧
    mayCreate.expected (some .general) none = .undetermined ∧
    appointment.expected none none (some .other) = .negated ∧
    mayCreate.expected (some .localSociety) none = .negated := by decide

end CnLaw.Semantics.Social.RedCrossSociety.Formation
