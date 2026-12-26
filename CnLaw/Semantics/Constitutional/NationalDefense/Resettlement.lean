import CnLaw.Semantics.Constitutional.NationalDefense.Compensation

/-!
# 退役后谁负责及时接收安置，生活水平达到当地平均值是否足够？
《中华人民共和国国防法》第64、65条，2020-12-26 修订，2021-01-01 施行。
https://xzca.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_b0172c706da44ac1a2b19ab25fb13a90.html
-/

namespace CnLaw.Semantics.NationalDefense.Resettlement
open CnLaw CnLaw.Organization

/-- 按义务主体和保障内容区分核查项目。 -/
@[legal_model, legal_non_action] inductive Safeguard where
  | stateSystem | properPlacement | lawfulInterests
  | pension | preference | specialLiving | specialMedical
  | timelyReceptionAndPlacement | localFloor
  deriving DecidableEq

@[legal_model] def general : LegalModel (List Safeguard) :=
  defenseFamily.literalModel .revised2020 64 "1"
    "国家建立退役军人保障制度，妥善安置退役军人，维护退役军人的合法权益。"
    "国家负建立制度、妥善安置和维护合法权益之责。"
    "建制是一般义务，后两项按退役军人逐人核查。"
    [.stateSystem, .properPlacement, .lawfulInterests]

@[legal_model] def generalMapping : LegalModel.EnumerationMapping general :=
  general.mapSingleExplicit
    "国家建立退役军人保障制度，妥善安置退役军人，维护退役军人的合法权益"
    [.stateSystem, .properPlacement, .lawfulInterests]

@[norm_projection] def generalProjection : LegalModel.EnumerationProjection general :=
  generalMapping.statement .duty "国家"
    (decode := generalMapping.decodeExact
      "建立退役军人保障制度，妥善安置退役军人，维护退役军人的合法权益"
      "国家建立退役军人保障制度，妥善安置退役军人，维护退役军人的合法权益")
    (wrongActors := ["国家和社会"])
    (variants := [(fun _ => "建立退役军人保障制度，维护退役军人的合法权益", none), (fun _ => "", none)])

@[legal_model] def disability : LegalModel (List Safeguard) :=
  defenseFamily.literalModel .revised2020 65 "1"
    "国家和社会抚恤优待残疾军人，对残疾军人的生活和医疗依法给予特别保障。"
    "国家和社会对残疾军人抚恤优待，依法特别保障其生活和医疗。"
    "不附加退役或第2款的原因限制。"
    [.pension, .preference, .specialLiving, .specialMedical]

@[legal_model] def disabilityMapping : LegalModel.EnumerationMapping disability :=
  disability.mapSingleExplicit
    "国家和社会抚恤优待残疾军人，对残疾军人的生活和医疗依法给予特别保障"
    [.pension, .preference, .specialLiving, .specialMedical]

@[norm_projection] def disabilityProjection : LegalModel.EnumerationProjection disability :=
  disabilityMapping.statement .duty "国家和社会"
    (decode := disabilityMapping.decodeExact
      "抚恤优待残疾军人，对残疾军人的生活和医疗依法给予特别保障"
      "国家和社会抚恤优待残疾军人，对残疾军人的生活和医疗依法给予特别保障")
    (wrongActors := ["国家"])
    (variants := [(fun _ => "抚恤优待残疾军人，对残疾军人的生活依法给予特别保障", none), (fun _ => "", none)])

@[legal_model] def localDuties : LegalModel (List Safeguard) :=
  defenseFamily.literalModel .revised2020 65 "2"
    "因战、因公致残或者致病的残疾军人退出现役后，县级以上人民政府应当及时接收安置，并保障其生活不低于当地的平均生活水平。"
    "限定对象退役后，县级以上人民政府兼负及时接收安置和生活下限保障义务。"
    "核对人民政府身份和层级，不分配地域管辖。"
    [.timelyReceptionAndPlacement, .localFloor]
    (assumptions := ["因战、因公各自可连接致残或致病，须属同一人。"])
    (externalFacts := ["退役与残疾军人身份、各因果关系、人民政府身份及层级、及时性及同口径生活水平。"])

@[legal_model] def localMapping : LegalModel.EnumerationMapping localDuties :=
  localDuties.mapSingleExplicit
    "因战、因公致残或者致病的残疾军人退出现役后，县级以上人民政府应当及时接收安置，并保障其生活不低于当地的平均生活水平"
    [.timelyReceptionAndPlacement, .localFloor]

@[norm_projection] def localProjection : LegalModel.EnumerationProjection localDuties :=
  localMapping.statement .duty "县级以上人民政府"
    (decode := localMapping.decodeExact "及时接收安置残疾军人，并保障其生活不低于当地的平均生活水平"
      "因战、因公致残或者致病的残疾军人退出现役后，县级以上人民政府应当及时接收安置，并保障其生活不低于当地的平均生活水平")
    (prerequisites := ["因战、因公致残或者致病的残疾军人退出现役后"])
    (proceduralTiming := some "退出现役后")
    (quantityConstraint := some "不低于当地的平均生活水平")
    (wrongActors := ["县级以上人民政府民政部门"])
    (variants := [(fun _ => "及时接收安置残疾军人，并保障其生活高于当地的平均生活水平", none), (fun _ => "", none)])

/-- 逐项输入已核实或待核的因果联系，不把原因和结果跨事件拼接。 -/
@[legal_model] structure File where
  retired : FactStatus
  disabledServiceMember : FactStatus
  warDisability : FactStatus
  warIllness : FactStatus
  dutyDisability : FactStatus
  dutyIllness : FactStatus
  isGovernment : FactStatus
  level : Option Level

@[legal_model] def localScope : LegalModel (File → FactStatus) :=
  ⟨localDuties.reading, fun f =>
    let rank := match f.level with
      | none => FactStatus.undetermined
      | some .belowCounty => .negated
      | some .county | some .aboveCounty => .established
    let cause := (f.warDisability.or f.warIllness).or (f.dutyDisability.or f.dutyIllness)
    f.isGovernment.and (rank.and (f.retired.and (f.disabledServiceMember.and cause)))⟩

@[legal_model] def applies : LegalModel (File → Safeguard → FactStatus) :=
  defenseFamily.literalModel .revised2020 64 "1"
    "国家建立退役军人保障制度，妥善安置退役军人，维护退役军人的合法权益。"
    "按项目分别查明一般和特别保障，可同时适用。"
    "按同一军人核查，否定仅排除所查条款的该项目。"
    (fun f item =>
      if item ∈ general.expected then
        if item = .stateSystem then .established else f.retired
      else if item ∈ disability.expected then f.disabledServiceMember
      else if item ∈ localDuties.expected then localScope.expected f else .negated)
    (supporting := [⟨disability.reading.source, .relatedProvision, "残疾军人的保障。"⟩,
      ⟨localDuties.reading.source, .relatedProvision, "特定退役残疾军人的保障。"⟩])

theorem safeguards_by_item (f : File) (i : Safeguard) :
    applies.expected f i = match i with
      | .stateSystem => .established
      | .properPlacement | .lawfulInterests => f.retired
      | .pension | .preference | .specialLiving | .specialMedical => f.disabledServiceMember
      | .timelyReceptionAndPlacement | .localFloor => localScope.expected f := by
  cases i <;> rfl

theorem local_iff (f : File) :
    localScope.expected f = .established ↔
      f.isGovernment = .established ∧ (f.level = some .county ∨ f.level = some .aboveCounty) ∧
      f.retired = .established ∧ f.disabledServiceMember = .established ∧
      ((f.warDisability = .established ∨ f.warIllness = .established) ∨
       (f.dutyDisability = .established ∨ f.dutyIllness = .established)) := by
  simp only [localScope, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]
  cases h : f.level with
  | none => simp
  | some l => cases l <;> simp

theorem excluded_iff (f : File) :
    localScope.expected f = .negated ↔
      f.isGovernment = .negated ∨ f.level = some .belowCounty ∨ f.retired = .negated ∨
      f.disabledServiceMember = .negated ∨
      ((f.warDisability = .negated ∧ f.warIllness = .negated) ∧
       (f.dutyDisability = .negated ∧ f.dutyIllness = .negated)) := by
  simp only [localScope, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]
  cases h : f.level with
  | none => simp
  | some l => cases l <;> simp

/-- 仅区分审查结果。适用已明时保留两个项目的核查状态。 -/
@[legal_auxiliary "区别适用性待核、范围外和已进入履行核查的技术结果类型"] inductive Review where
  | outside
  | pendingScope
  | assessed (timely floorMet : FactStatus)
  deriving DecidableEq

/-- 同地区、时期与指标的可比数值，按共同尺度化为整数。缺任一项时不推定为零。 -/
@[legal_model] def review : LegalModel
    (File → FactStatus → Option Int → Option Int → Review) :=
  ⟨localDuties.reading, fun f timely actual average =>
    match applies.expected f .localFloor with
    | .negated => .outside
    | .undetermined => .pendingScope
    | .established =>
      .assessed timely (match actual, average with
        | some a, some b => FactStatus.ofBool (decide (b ≤ a))
        | _, _ => .undetermined)⟩

/-- 两项同时达标必须有可比证据。 -/
theorem both_met_iff (f : File) (t : FactStatus) (x y : Option Int) :
    review.expected f t x y = .assessed .established .established ↔
      localScope.expected f = .established ∧ t = .established ∧
      ∃ a b, x = some a ∧ y = some b ∧ b ≤ a := by
  simp only [review, safeguards_by_item]
  cases localScope.expected f <;> cases x <;> cases y <;> simp [FactStatus.ofBool]
  split <;> simp_all

theorem floor_boundary (f : File) (h : localScope.expected f = .established)
    (t : FactStatus) (a b : Int) :
    review.expected f t (some a) (some b) =
      .assessed t (if a < b then .negated else .established) := by
  simp only [review, safeguards_by_item, h]
  by_cases hab : a < b
  · simp [hab, Int.not_le.mpr hab, FactStatus.ofBool]
  · simp [hab, Int.not_lt.mp hab, FactStatus.ofBool]

theorem missing_comparison (f : File) (h : localScope.expected f = .established)
    (t : FactStatus) (x : Option Int) :
    review.expected f t x none = .assessed t .undetermined ∧
    review.expected f t none x = .assessed t .undetermined := by
  cases x <;> simp [review, safeguards_by_item, h]

theorem scope_first (f : File) (t : FactStatus) (x y : Option Int) :
    (review.expected f t x y = .pendingScope ↔ localScope.expected f = .undetermined) ∧
    (review.expected f t x y = .outside ↔ localScope.expected f = .negated) := by
  simp only [review, safeguards_by_item]
  cases localScope.expected f <;> simp

/-- 即便四种联系全部被否定，前两层保障仍分别按其本身要件判断。 -/
theorem other_cause (r d g : FactStatus) (l : Option Level) :
    let f : File := ⟨r, d, .negated, .negated, .negated, .negated, g, l⟩
    applies.expected f .properPlacement = r ∧
    applies.expected f .specialMedical = d ∧
    applies.expected f .timelyReceptionAndPlacement = .negated := by
  simp [safeguards_by_item, excluded_iff]

/-- 非残疾退役军人的一般安置不受政府层级或致病原因影响。 -/
theorem veteran_placement (f : File) (hr : f.retired = .established)
    (hd : f.disabledServiceMember = .negated) :
    applies.expected f .properPlacement = .established ∧
    applies.expected f .specialLiving = .negated ∧
    applies.expected f .localFloor = .negated := by
  simp [safeguards_by_item, excluded_iff, hr, hd]

/-- 只剩因公致病一项待核，不能以缺乏肯定材料排除义务。 -/
theorem illness_pending (t : FactStatus) (x y : Option Int) :
    review.expected ⟨.established, .established, .negated, .negated, .negated,
      .undetermined, .established, some .county⟩ t x y = .pendingScope := by rfl

-- 仅因公致病已证成，恰在县级，生活达到当地平均水平仍不能弥补迟延。
example : review.expected ⟨.established, .established, .negated, .negated,
    .negated, .established, .established, some .county⟩ .negated (some 100) (some 100) =
    .assessed .negated .established := by decide

-- 同一对象及时接收安置，低一个比较单位即未达下限。
example : review.expected ⟨.established, .established, .negated, .negated,
    .negated, .established, .established, some .county⟩ .established (some 99) (some 100) =
    .assessed .established .negated := by decide

example : review.expected ⟨.established, .established, .established, .undetermined,
    .negated, .negated, .established, some .aboveCounty⟩ .established (some 101) (some 100) =
    .assessed .established .established := by decide

example : review.expected ⟨.established, .established, .negated, .negated,
    .negated, .established, .established, some .belowCounty⟩ .established (some 100) (some 100) =
    .outside := by decide

example : review.expected ⟨.established, .established, .negated, .negated,
    .negated, .established, .established, none⟩ .established (some 100) (some 100) =
    .pendingScope := by decide

example : review.expected ⟨.negated, .established, .negated, .negated,
    .negated, .established, .established, none⟩ .established (some 100) (some 100) =
    .outside := by decide

-- 同级的非政府主体不因此承担本款的政府职责。
example : review.expected ⟨.established, .established, .negated, .negated,
    .negated, .established, .negated, some .county⟩ .established (some 100) (some 100) =
    .outside := by decide

end CnLaw.Semantics.NationalDefense.Resettlement
