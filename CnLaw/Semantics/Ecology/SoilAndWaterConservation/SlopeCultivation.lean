import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国水土保持法》第20、23、37条的坡地种植与治理
2010-12-25 修订，依第60条自 2011-03-01 施行。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193023/content.html
同一地块，坡度与地方界线以共用正分母的非负有理度表示。
-/
namespace CnLaw.Semantics.Ecology.SoilAndWaterConservation.SlopeCultivation
open CnLaw CnLaw.Organization CnLaw.Semantics.Shared.ActionVocabulary

/-- 第20条第1款。陡坡开垦种植农作物受禁垦线约束。 -/
@[legal_model] def cropActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 20 "1"
    "禁止在二十五度以上陡坡地开垦种植农作物。").literalModel
    "陡坡开垦种植农作物受禁垦线约束。" "全国线含二十五度，省级较低坡度另查。" [.constrain]

@[legal_model] def cropTerms : LegalModel.EnumerationMapping cropActions :=
  cropActions.mapSingleExplicit "禁止在二十五度以上陡坡地开垦种植农作物。" [.constrain]

@[norm_projection] def cropProjection : LegalModel.EnumerationProjection cropActions :=
  cropTerms.statement .prohibition "任何单位和个人"
    (decode := cropTerms.decodeExact "禁止在二十五度以上陡坡地开垦种植农作物"
      "禁止在二十五度以上陡坡地开垦种植农作物。")
    (territorialScope := some "二十五度以上陡坡地")

/-- 第20条第1款。经济林须科学选种、合理定规模、采取防流失措施。 -/
@[legal_model] def forestActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 20 "1"
    "在二十五度以上陡坡地种植经济林的，应当科学选择树种，合理确定规模，采取水土保持措施，防止造成水土流失。").literalModel
    "经济林须科学选种、合理定规模、采取防流失措施。" "此处二十五度不随地方禁垦线下降。" [.decide, .takeMeasure, .protect]

@[legal_model] def forestTerms : LegalModel.EnumerationMapping forestActions :=
  forestActions.mapSingleExplicit "在二十五度以上陡坡地种植经济林的，应当科学选择树种，合理确定规模，采取水土保持措施，防止造成水土流失。" [.decide, .takeMeasure, .protect]

@[norm_projection] def forestProjection : LegalModel.EnumerationProjection forestActions :=
  forestTerms.statement .duty "在二十五度以上陡坡地种植经济林的行为人"
    (decode := forestTerms.decodeExact "应当科学选择树种，合理确定规模，采取水土保持措施，防止造成水土流失"
      "在二十五度以上陡坡地种植经济林的，应当科学选择树种，合理确定规模，采取水土保持措施，防止造成水土流失。")
    (prerequisites := ["在二十五度以上陡坡地种植经济林"])

/-- 第20条第2款。省级可因地制宜降低禁垦线。 -/
@[legal_model] def provinceActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 20 "2"
    "省、自治区、直辖市根据本行政区域的实际情况，可以规定小于二十五度的禁止开垦坡度。").literalModel
    "省级可因地制宜降低禁垦线。" "同值和更高数值均不在降低授权内。" [.prescribe]

@[legal_model] def provinceTerms : LegalModel.EnumerationMapping provinceActions :=
  provinceActions.mapSingleExplicit "省、自治区、直辖市根据本行政区域的实际情况，可以规定小于二十五度的禁止开垦坡度。" [.prescribe]

@[norm_projection] def provinceProjection : LegalModel.EnumerationProjection provinceActions :=
  provinceTerms.statement .permission "省、自治区、直辖市"
    (decode := provinceTerms.decodeExact "可以规定小于二十五度的禁止开垦坡度"
      "省、自治区、直辖市根据本行政区域的实际情况，可以规定小于二十五度的禁止开垦坡度。")
    (prerequisites := ["根据本行政区域的实际情况"])

/-- 第20条第2款。当地县级政府划定并公告禁垦陡坡范围。 -/
@[legal_model] def countyActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 20 "2"
    "禁止开垦的陡坡地的范围由当地县级人民政府划定并公告。").literalModel
    "当地县级政府划定并公告禁垦陡坡范围。" "程序履行和地块归属分别核实。" [.divide, .announce]

@[legal_model] def countyTerms : LegalModel.EnumerationMapping countyActions :=
  countyActions.mapSingleExplicit "禁止开垦的陡坡地的范围由当地县级人民政府划定并公告。" [.divide, .announce]

@[norm_projection] def countyProjection : LegalModel.EnumerationProjection countyActions :=
  countyTerms.statement .authority "当地县级人民政府"
    (decode := countyTerms.decodeExact "划定并公告禁止开垦的陡坡地的范围"
      "禁止开垦的陡坡地的范围由当地县级人民政府划定并公告。")

/-- 第23条第1款。五度起对造林等活动要求水土保持措施。 -/
@[legal_model] def plantActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 23 "1"
    "在五度以上坡地植树造林、抚育幼林、种植中药材等，应当采取水土保持措施。").literalModel
    "五度起对造林等活动要求水土保持措施。" "等字开放，其他活动是否同类另核。" [.takeMeasure]

@[legal_model] def plantTerms : LegalModel.EnumerationMapping plantActions :=
  plantActions.mapSingleExplicit "在五度以上坡地植树造林、抚育幼林、种植中药材等，应当采取水土保持措施。" [.takeMeasure]

@[norm_projection] def plantProjection : LegalModel.EnumerationProjection plantActions :=
  plantTerms.statement .duty "在五度以上坡地植树造林、抚育幼林、种植中药材等的行为人"
    (decode := plantTerms.decodeExact "应当采取水土保持措施"
      "在五度以上坡地植树造林、抚育幼林、种植中药材等，应当采取水土保持措施。")
    (prerequisites := ["在五度以上坡地植树造林、抚育幼林、种植中药材等"])

/-- 第23条第2款。荒坡开垦种植农作物须同时查上下界。 -/
@[legal_model] def wasteActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 23 "2"
    "在禁止开垦坡度以下、五度以上的荒坡地开垦种植农作物，应当采取水土保持措施。").literalModel
    "荒坡开垦种植农作物须同时查上下界。" "采取措施本身不赋予开垦许可。" [.takeMeasure]

@[legal_model] def wasteTerms : LegalModel.EnumerationMapping wasteActions :=
  wasteActions.mapSingleExplicit "在禁止开垦坡度以下、五度以上的荒坡地开垦种植农作物，应当采取水土保持措施。" [.takeMeasure]

@[norm_projection] def wasteProjection : LegalModel.EnumerationProjection wasteActions :=
  wasteTerms.statement .duty "在禁止开垦坡度以下、五度以上的荒坡地开垦种植农作物的行为人"
    (decode := wasteTerms.decodeExact "应当采取水土保持措施"
      "在禁止开垦坡度以下、五度以上的荒坡地开垦种植农作物，应当采取水土保持措施。")
    (prerequisites := ["在禁止开垦坡度以下、五度以上的荒坡地开垦种植农作物"])

/-- 第23条第2款。省级因地制宜规定具体办法。 -/
@[legal_model] def rulesActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 23 "2"
    "具体办法由省、自治区、直辖市根据本行政区域的实际情况规定。").literalModel
    "省级因地制宜规定具体办法。" "不代拟地方办法或推定已制定。" [.prescribe]

@[legal_model] def rulesTerms : LegalModel.EnumerationMapping rulesActions :=
  rulesActions.mapSingleExplicit "具体办法由省、自治区、直辖市根据本行政区域的实际情况规定。" [.prescribe]

@[norm_projection] def rulesProjection : LegalModel.EnumerationProjection rulesActions :=
  rulesTerms.statement .other "省、自治区、直辖市"
    (decode := rulesTerms.decodeExact "具体办法由省、自治区、直辖市根据本行政区域的实际情况规定"
      "具体办法由省、自治区、直辖市根据本行政区域的实际情况规定。")

/-- 第37条第1款。通常按国家有关规定退耕并植树种草。 -/
@[legal_model] def retireActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 37 "1"
    "已在禁止开垦的陡坡地上开垦种植农作物的，应当按照国家有关规定退耕，植树种草；").literalModel
    "通常按国家有关规定退耕并植树种草。" "限已经开垦种植，困难情形单独核对。" [.implement, .protect]

@[legal_model] def retireTerms : LegalModel.EnumerationMapping retireActions :=
  retireActions.mapSingleExplicit "已在禁止开垦的陡坡地上开垦种植农作物的，应当按照国家有关规定退耕，植树种草；" [.implement, .protect]

@[norm_projection] def retireProjection : LegalModel.EnumerationProjection retireActions :=
  retireTerms.statement .duty "已在禁止开垦的陡坡地上开垦种植农作物的单位或个人"
    (decode := retireTerms.decodeExact "按照国家有关规定退耕，植树种草"
      "已在禁止开垦的陡坡地上开垦种植农作物的，应当按照国家有关规定退耕，植树种草；")
    (prerequisites := ["已在禁止开垦的陡坡地上开垦种植农作物"])

/-- 第37条第1款。缺地且退耕确有困难时以梯田或其他保持措施治理。 -/
@[legal_model] def terraceActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 37 "1"
    "耕地短缺、退耕确有困难的，应当修建梯田或者采取其他水土保持措施。").literalModel
    "缺地且退耕确有困难时以梯田或其他保持措施治理。" "承接本款前句的已垦禁坡，不扩至一般耕地。" [.takeMeasure]

@[legal_model] def terraceTerms : LegalModel.EnumerationMapping terraceActions :=
  terraceActions.mapSingleExplicit "耕地短缺、退耕确有困难的，应当修建梯田或者采取其他水土保持措施。" [.takeMeasure]

@[norm_projection] def terraceProjection : LegalModel.EnumerationProjection terraceActions :=
  terraceTerms.statement .duty "耕地短缺、退耕确有困难的单位或个人"
    (decode := terraceTerms.decodeExact "修建梯田或者采取其他水土保持措施"
      "耕地短缺、退耕确有困难的，应当修建梯田或者采取其他水土保持措施。")
    (prerequisites := ["耕地短缺、退耕确有困难"])

/-- 第37条第2款。坡耕地按情况采取梯田、水系整治、蓄水保土耕作、退耕等措施。 -/
@[legal_model] def adaptActions : LegalModel (List Action) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_009", "2010-12-25"⟩ 37 "2"
    "在禁止开垦坡度以下的坡耕地上开垦种植农作物的，应当根据不同情况，采取修建梯田、坡面水系整治、蓄水保土耕作或者退耕等措施。").literalModel
    "坡耕地按情况采取梯田、水系整治、蓄水保土耕作、退耕等措施。" "不加五度下限，不推定每项都须实施。" [.takeMeasure]

@[legal_model] def adaptTerms : LegalModel.EnumerationMapping adaptActions :=
  adaptActions.mapSingleExplicit "在禁止开垦坡度以下的坡耕地上开垦种植农作物的，应当根据不同情况，采取修建梯田、坡面水系整治、蓄水保土耕作或者退耕等措施。" [.takeMeasure]

@[norm_projection] def adaptProjection : LegalModel.EnumerationProjection adaptActions :=
  adaptTerms.statement .duty "在禁止开垦坡度以下的坡耕地上开垦种植农作物的单位或个人"
    (decode := adaptTerms.decodeExact "根据不同情况，采取修建梯田、坡面水系整治、蓄水保土耕作或者退耕等措施"
      "在禁止开垦坡度以下的坡耕地上开垦种植农作物的，应当根据不同情况，采取修建梯田、坡面水系整治、蓄水保土耕作或者退耕等措施。")
    (prerequisites := ["在禁止开垦坡度以下的坡耕地上开垦种植农作物"])

/-! ## 第20条。地方权限、数值界线与地块证据分开判断。 -/

/-- d 是每度的刻度数。例如 d = 10 时，199 表示 19.9 度。
lowered 为否表示确认没有适用的较低线，未定包括尚未查清地方文件。 -/
@[legal_model] def limit : LegalModel ({d : Nat // 0 < d} → FactStatus → Nat → Option Nat) :=
  provinceActions.reading.source.literalModel
    "未另降时用全国线，已核实较低规定时使用地方线。"
    "声称降低却等于或超过全国线时资料冲突，保留待核。"
    (fun d lowered k => match lowered with
      | .negated => some (25 * d.val)
      | .established => if k < 25 * d.val then some k else none
      | .undetermined => none)
    (supporting := [⟨cropActions.reading.source, .relatedProvision, "全国禁垦起点。"⟩])

theorem limit_cases (d : {n : Nat // 0 < n}) (k : Nat) :
    limit.expected d .negated k = some (25 * d.val) ∧
    (limit.expected d .established k = some k ↔ k < 25 * d.val) ∧
    (limit.expected d .established k = none ↔ 25 * d.val ≤ k) ∧
    limit.expected d .undetermined k = none := by
  by_cases h : k < 25 * d.val <;> simp [LawSource.SourceText.literalModel, LegalModel.literal, limit, h] <;> omega

/-- 同一精度下的读数和地方证据。坡度缺测保留 none。 -/
@[legal_model] structure Site where
  scale : {n : Nat // 0 < n}
  slope : Option Nat
  lowered : FactStatus
  localLine : Nat

/-- 即使地方线未明，全国线以上仍达到禁垦坡度。 -/
@[legal_model] def reaches (s : Site) : FactStatus :=
  match s.slope with
  | none => .undetermined
  | some x =>
    match limit.expected s.scale s.lowered s.localLine with
    | some k => .ofBool (decide (k ≤ x))
    | none => if 25 * s.scale.val ≤ x then .established else .undetermined

/-- 只对陡坡开垦种植农作物判该项禁止，地类由外部核实。 -/
@[legal_model] def ban : LegalModel (Site → FactStatus → FactStatus → FactStatus) :=
  cropActions.reading.source.literalModel
    "达到禁垦线且属陡坡地，禁止开垦种植农作物。"
    "不以县级公告材料缺失推定不存在禁令。"
    (fun s steep crops => (reaches s).and (steep.and crops))
    (supporting := [⟨provinceActions.reading.source, .relatedProvision, "省级可以降低禁垦线。"⟩])

theorem local_ban_iff (d : {n : Nat // 0 < n}) (k x : Nat) (h : k < 25 * d.val)
    (steep crops : FactStatus) :
    ban.expected ⟨d, some x, .established, k⟩ steep crops = .established ↔
      k ≤ x ∧ steep = .established ∧ crops = .established := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, ban, reaches, limit, h, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

theorem unresolved_line (d : {n : Nat // 0 < n}) (x k : Nat) :
    reaches ⟨d, some x, .undetermined, k⟩ =
      if 25 * d.val ≤ x then .established else .undetermined := by rfl

/-- 省级规定办法及县级划定公告分别核对当地实际情况与程序证据。 -/
@[legal_model] def implementation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  countyActions.reading.source.literalModel
    "县级须划定并公告，省级具体办法须结合当地实际。"
    "两组证据互不替代，不推断文件效力。"
    (fun marked published enacted adapted =>
      (marked.and published, enacted.and adapted))
    (supporting := [⟨rulesActions.reading.source, .relatedProvision, "第23条第2款的省级具体办法。"⟩])

theorem implementation_complete (m p e a : FactStatus) :
    implementation.expected m p e a = (.established, .established) ↔
      (m = .established ∧ p = .established) ∧ (e = .established ∧ a = .established) := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, implementation, FactStatus.and_eq_established_iff]

/-- 固定起点不引用地方线。 -/
@[legal_model] def fixedFloor (s : Site) (degrees : Nat) : FactStatus :=
  match s.slope with
  | some x => .ofBool (decide (degrees * s.scale.val ≤ x))
  | none => .undetermined

@[legal_model] def economicForest : LegalModel (Site → FactStatus → FactStatus) :=
  forestActions.reading.source.literalModel
    "二十五度以上陡坡地种经济林，触发科学选种、合理定规模、采取措施防流失的整组义务。"
    "第二参数为陡坡地种植经济林的事实，不从作物开垦推定。"
    (fun s forest => (fixedFloor s 25).and forest)

theorem forest_iff (d : {n : Nat // 0 < n}) (x k : Nat) (l f : FactStatus) :
    economicForest.expected ⟨d, some x, l, k⟩ f = .established ↔
      25 * d.val ≤ x ∧ f = .established := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, economicForest, fixedFloor, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

/-! ## 第23条与第37条共用的“以下”两种读法。true 含本数，false 严格低于。 -/

@[legal_model] def below (s : Site) (inclusive : Bool) : FactStatus :=
  if inclusive then
    match s.slope with
    | none => .undetermined
    | some x =>
      match limit.expected s.scale s.lowered s.localLine with
      | some k => .ofBool (decide (x ≤ k))
      | none => if 25 * s.scale.val < x then .negated
                else if x = 0 then .established else .undetermined
  else (reaches s).not

@[legal_model] def planting : LegalModel (Site → FactStatus → FactStatus) :=
  plantActions.reading.source.literalModel
    "五度以上坡地植树造林、抚育幼林、种植中药材等须采取水土保持措施。"
    "第二参数含坡地和所列或经确认同类的活动。"
    (fun s activity => (fixedFloor s 5).and activity)

@[legal_model] def wasteland : LegalModel (Site → Bool → FactStatus → FactStatus → FactStatus) :=
  wasteActions.reading.source.literalModel
    "荒坡地开垦种植农作物，五度起且在禁垦坡度以下触发措施义务。"
    "并列检验以下含本数与严格低于，不以履行措施解除禁令。"
    (fun s incl waste crops => ((fixedFloor s 5).and (below s incl)).and (waste.and crops))
    (supporting := [⟨provinceActions.reading.source, .relatedProvision, "上界随适用地方线调整。"⟩])

theorem planting_iff (d : {n : Nat // 0 < n}) (x k : Nat) (l a : FactStatus) :
    planting.expected ⟨d, some x, l, k⟩ a = .established ↔
      5 * d.val ≤ x ∧ a = .established := by
  simp [LawSource.SourceText.literalModel, LegalModel.literal, planting, fixedFloor, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

theorem waste_range (d : {n : Nat // 0 < n}) (x k : Nat) (h : k < 25 * d.val)
    (incl : Bool) (w c : FactStatus) :
    wasteland.expected ⟨d, some x, .established, k⟩ incl w c = .established ↔
      (5 * d.val ≤ x ∧ (if incl then x ≤ k else x < k)) ∧
      w = .established ∧ c = .established := by
  cases incl <;> simp [LawSource.SourceText.literalModel, LegalModel.literal, wasteland, fixedFloor, below, reaches, limit, h,
    FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]

/-- 任意有效地方线下，同一荒陡坡两项同时触发的精确条件。 -/
theorem overlap_iff (d : {n : Nat // 0 < n}) (x k : Nat) (h : k < 25 * d.val)
    (incl : Bool) :
    let s : Site := ⟨d, some x, .established, k⟩
    (ban.expected s .established .established = .established ∧
      wasteland.expected s incl .established .established = .established) ↔
      incl = true ∧ x = k ∧ 5 * d.val ≤ k := by
  dsimp only
  rw [local_ban_iff d k x h, waste_range d x k h]
  cases incl <;> simp <;> omega

/-! ## 第37条。已垦禁坡的治理与坡耕地的因地治理分别输出。 -/

/-- 前两项为第1款通常治理和困难替代，末项为第2款因地治理。 -/
@[legal_model] structure Response where
  retireAndRevegetate : FactStatus
  terraceOrConserve : FactStatus
  siteSpecific : FactStatus
  deriving DecidableEq, Repr

/-- already 为已开垦种植农作物，prohibitedSteep 为地块属禁垦陡坡，
farmland 为坡耕地。禁垦陡坡归属可独立查明，无须从缺失的坡度资料重新推定。 -/
@[legal_model] def treatment : LegalModel
    (Site → Bool → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Response) :=
  retireActions.reading.source.literalModel
    "已垦禁坡原则退耕并植树种草，耕地短缺且退耕确有困难时转入替代措施。另查坡耕地因地治理。"
    "按困难后句为特别安排理解。第二款不要求荒坡或达到五度。"
    (fun s incl already prohibitedSteep farmland scarce difficult =>
      let base := already.and prohibitedSteep
      let hardship := scarce.and difficult
      ⟨base.and hardship.not, base.and hardship, (already.and farmland).and (below s incl)⟩)
    (supporting := [⟨terraceActions.reading.source, .relatedProvision, "困难情形的治理选择。"⟩,
      ⟨adaptActions.reading.source, .relatedProvision, "另查第二款，不掩盖临界点重叠。"⟩,
      ⟨provinceActions.reading.source, .relatedProvision, "地方可降低禁垦坡度。"⟩])

/-- 任何坡度读法均不改变第一款两条路径的充要条件。 -/
theorem treatment_iff (s : Site) (i : Bool) (a p f c d : FactStatus) :
    let r := treatment.expected s i a p f c d
    (r.retireAndRevegetate = .established ↔
      (a = .established ∧ p = .established) ∧ (c = .negated ∨ d = .negated)) ∧
    (r.terraceOrConserve = .established ↔
      (a = .established ∧ p = .established) ∧ c = .established ∧ d = .established) ∧
    (r.siteSpecific = .established ↔
      (a = .established ∧ f = .established) ∧ below s i = .established) := by
  simp [treatment, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_negated_iff]

theorem exclusive (s : Site) (i : Bool) (a p f c d : FactStatus) :
    let r := treatment.expected s i a p f c d
    ¬ (r.retireAndRevegetate = .established ∧ r.terraceOrConserve = .established) := by
  have h := treatment_iff s i a p f c d
  dsimp only at h ⊢
  rw [h.1, h.2.1]
  rintro ⟨⟨_, hc | hd⟩, _, ec, ed⟩
  · exact FactStatus.noConfusion (hc.symm.trans ec)
  · exact FactStatus.noConfusion (hd.symm.trans ed)

/-- 三项各自完整刻画。困难待核不会默认走普通退耕。 -/
theorem treatment_status (s : Site) (i : Bool) (a p f c d : FactStatus) :
    treatment.expected s i a p f c d =
      ⟨if a = .negated ∨ p = .negated ∨ (c = .established ∧ d = .established)
        then .negated
        else if a = .established ∧ p = .established ∧ (c = .negated ∨ d = .negated)
        then .established else .undetermined,
       if a = .negated ∨ p = .negated ∨ c = .negated ∨ d = .negated then .negated
        else if a = .established ∧ p = .established ∧ c = .established ∧ d = .established
        then .established else .undetermined,
       if a = .negated ∨ f = .negated ∨ below s i = .negated then .negated
        else if a = .established ∧ f = .established ∧ below s i = .established
        then .established else .undetermined⟩ := by
  simp only [treatment, LawSource.SourceText.literalModel, LegalModel.literal, Response.mk.injEq]
  refine ⟨?_, ?_, ?_⟩
  · cases a <;> cases p <;> cases c <;> cases d <;> decide
  · cases a <;> cases p <;> cases c <;> cases d <;> decide
  · generalize below s i = b
    cases a <;> cases f <;> cases b <;> decide

/-- 第1款治理内容的履行证据，依次核按国家规定退耕、植树种草、修梯田、其他措施。
仅在相应路径已确定时评价。 -/
@[legal_model] def performance : LegalModel
    (Response → FactStatus → FactStatus → FactStatus → FactStatus → Option FactStatus) :=
  terraceActions.reading.source.literalModel
    "通常路径须同时退耕和植树种草，困难路径可修建梯田或采取其他水土保持措施。"
    "路径未决、不适用或输入互相冲突均不评价履行。"
    (fun r withdrawn green terraced other =>
      match r.retireAndRevegetate, r.terraceOrConserve with
      | .established, .negated => some (withdrawn.and green)
      | .negated, .established => some (terraced.or other)
      | _, _ => none)
    (supporting := [⟨retireActions.reading.source, .relatedProvision, "通常退耕路径。"⟩])

theorem performance_status (s : Site) (i : Bool) (f c d w g t o : FactStatus) :
    performance.expected (treatment.expected s i .established .established f c d) w g t o =
      if c = .negated ∨ d = .negated then some (w.and g)
      else if c = .established ∧ d = .established then some (t.or o) else none := by
  cases c <;> cases d <;> rfl

/-- 当地禁垦线处既是已垦禁坡又是坡耕地时，两种读法只改变第2款。 -/
theorem treatment_at_line (d : {n : Nat // 0 < n}) (k : Nat) (h : k < 25 * d.val)
    (i : Bool) (c t : FactStatus) :
    treatment.expected ⟨d, some k, .established, k⟩ i .established .established .established c t =
      ⟨(c.and t).not, c.and t, .ofBool i⟩ := by
  have same (v : FactStatus) : FactStatus.established.and v = v := by cases v <;> rfl
  cases i <;> simp [treatment, LawSource.SourceText.literalModel, LegalModel.literal,
    below, reaches, limit, h, same] <;> rfl

/-! ## 同一地块改变一项证据的反例 -/

/-- 19.9度与20度跨越地方线，经济林固定起点仍为25度。 -/
example :
    let s : Site := ⟨⟨10, by decide⟩, some 199, .established, 200⟩
    let edge := {s with slope := some 200}
    ban.expected s .established .established = .negated ∧
    wasteland.expected s false .established .established = .established ∧
    ban.expected edge .established .established = .established ∧
    economicForest.expected edge .established = .negated ∧
    economicForest.expected {s with slope := some 250} .established = .established := by decide

/-- 4.9度已垦坡耕地仍须因地治理。5度荒坡措施义务起算。 -/
example :
    let s : Site := ⟨⟨10, by decide⟩, some 49, .negated, 0⟩
    wasteland.expected s true .established .established = .negated ∧
    wasteland.expected {s with slope := some 50} true .established .established = .established ∧
    treatment.expected s false .established .negated .established .undetermined .undetermined =
      ⟨.negated, .negated, .established⟩ := by decide

/-- 仅有其他保持措施。困难证成时足够，困难被排除时不足，待核时不判。 -/
theorem alternative_only (s : Site) (i : Bool) :
    let assess := fun difficulty =>
      performance.expected
        (treatment.expected s i .established .established .undetermined .established difficulty)
        .negated .negated .negated .established
    assess .established = some .established ∧ assess .negated = some .negated ∧
      assess .undetermined = none := by exact ⟨rfl, rfl, rfl⟩

/-! ## 缺证与明确排除 -/

theorem missing_reading (d : {n : Nat // 0 < n}) (l : FactStatus) (k : Nat) (i : Bool) :
    let s : Site := ⟨d, none, l, k⟩
    reaches s = .undetermined ∧ below s i = .undetermined ∧
    planting.expected s .established = .undetermined ∧
    economicForest.expected s .established = .undetermined ∧
    wasteland.expected s i .established .established = .undetermined ∧
    ban.expected s .established .established = .undetermined := by
  cases i <;> exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem unknown_upper (d : {n : Nat // 0 < n}) (x k : Nat) (l : FactStatus)
    (h : limit.expected d l k = none) :
    let s : Site := ⟨d, some x, l, k⟩
    below s true = (if 25 * d.val < x then .negated
      else if x = 0 then .established else .undetermined) ∧
    below s false = (if 25 * d.val ≤ x then .negated else .undetermined) := by
  by_cases e : 25 * d.val ≤ x <;> simp [below, reaches, h, e, FactStatus.not]

theorem ban_excluded (s : Site) (p c : FactStatus) :
    ban.expected s p c = .negated ↔
      reaches s = .negated ∨ p = .negated ∨ c = .negated := by
  simp [ban, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff]

theorem measures_excluded (s : Site) (i : Bool) (a w c : FactStatus) :
    (planting.expected s a = .negated ↔ fixedFloor s 5 = .negated ∨ a = .negated) ∧
    (wasteland.expected s i w c = .negated ↔
      (fixedFloor s 5 = .negated ∨ below s i = .negated) ∨ w = .negated ∨ c = .negated) := by
  simp [planting, wasteland, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff]

theorem county_and_province_status (m p e a : FactStatus) :
    implementation.expected m p e a =
      (if m = .negated ∨ p = .negated then .negated
       else if m = .established ∧ p = .established then .established else .undetermined,
       if e = .negated ∨ a = .negated then .negated
       else if e = .established ∧ a = .established then .established else .undetermined) := by
  cases m <;> cases p <;> cases e <;> cases a <;> decide

/-- 第20条第1款经济林义务按选种、规模、措施及防流失要求分别核履行。
后者核预防要求，不以事后未发生流失代替。 -/
@[legal_model] def forestCompliance : LegalModel
    (Site → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Option FactStatus) :=
  forestActions.reading.source.literalModel
    "触发经济林义务后分别核科学选种、合理规模、水保措施及防流失要求。"
    "措施适当性待核时不补作肯定。"
    (fun s f species size measure prevention =>
      if economicForest.expected s f = .established then
        some ((species.and size).and (measure.and prevention)) else none)

theorem forest_status (s : Site) (f a b c d : FactStatus) :
    (economicForest.expected s f = .negated ↔ fixedFloor s 25 = .negated ∨ f = .negated) ∧
    forestCompliance.expected s f a b c d =
      if economicForest.expected s f = .established then
        some (if a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated then .negated
          else if a = .established ∧ b = .established ∧ c = .established ∧ d = .established
          then .established else .undetermined)
      else none := by
  constructor
  · simp [economicForest, LawSource.SourceText.literalModel, LegalModel.literal,
      FactStatus.and_eq_negated_iff]
  · simp only [forestCompliance, LawSource.SourceText.literalModel, LegalModel.literal]
    split
    · cases a <;> cases b <;> cases c <;> cases d <;> decide
    · rfl

/-- 仅一项为肯定、另一项为否定时才有可核履行的第1款路径。 -/
theorem performance_none_iff (r : Response) (w g t o : FactStatus) :
    performance.expected r w g t o = none ↔
      r.retireAndRevegetate = r.terraceOrConserve ∨
      r.retireAndRevegetate = .undetermined ∨ r.terraceOrConserve = .undetermined := by
  rcases r with ⟨a, b, f⟩
  cases a <;> cases b <;> simp [performance, LawSource.SourceText.literalModel, LegalModel.literal]

theorem performance_iff (r : Response) (w g t o : FactStatus) :
    let regular := r.retireAndRevegetate = .established ∧ r.terraceOrConserve = .negated
    let special := r.retireAndRevegetate = .negated ∧ r.terraceOrConserve = .established
    (performance.expected r w g t o = some .established ↔
      (regular ∧ w = .established ∧ g = .established) ∨
      (special ∧ (t = .established ∨ o = .established))) ∧
    (performance.expected r w g t o = some .negated ↔
      (regular ∧ (w = .negated ∨ g = .negated)) ∨
      (special ∧ t = .negated ∧ o = .negated)) := by
  rcases r with ⟨a, b, f⟩
  cases a <;> cases b <;> simp [performance, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 已查明是陡坡且已垦种，按适用地方线核定禁垦范围时，替代治理要求同时达到
禁垦坡度、耕地短缺、退耕确有困难。两种以下读法都不影响这一结论。 -/
theorem hardship_on_local_slope (d : {n : Nat // 0 < n}) (x k : Nat) (h : k < 25 * d.val)
    (i : Bool) (c t f : FactStatus) :
    let s : Site := ⟨d, some x, .established, k⟩
    (treatment.expected s i .established (ban.expected s .established .established)
      f c t).terraceOrConserve = .established ↔
      k ≤ x ∧ c = .established ∧ t = .established := by
  dsimp only
  rw [(treatment_iff _ _ _ _ _ _ _).2.1, local_ban_iff d k x h]
  simp

/-- 不论适用全国线或地方线，确认界线后，对两种“以下”的正反结果逐一锁定。 -/
theorem known_line_status (d : {n : Nat // 0 < n}) (x k b : Nat) (l : FactStatus)
    (h : limit.expected d l k = some b) :
    let s : Site := ⟨d, some x, l, k⟩
    reaches s = .ofBool (decide (b ≤ x)) ∧
    below s true = .ofBool (decide (x ≤ b)) ∧
    below s false = .ofBool (decide (x < b)) := by
  simp [below, reaches, h]
  by_cases e : b ≤ x
  · simp [e, Nat.not_lt.mpr e, FactStatus.ofBool, FactStatus.not]
  · simp [e, Nat.lt_of_not_ge e, FactStatus.ofBool, FactStatus.not]

/-- 地方线可低于五度。此时荒坡措施区间为空，禁令及已垦禁坡治理仍可触发。 -/
theorem line_under_five (d : {n : Nat // 0 < n}) (x k : Nat) (h : k < 5 * d.val)
    (i : Bool) (w c : FactStatus) :
    let s : Site := ⟨d, some x, .established, k⟩
    wasteland.expected s i w c = .negated ∧
      ((treatment.expected s i .established (ban.expected s .established .established)
        .undetermined .established .established).terraceOrConserve = .established ↔ k ≤ x) := by
  have hk : k < 25 * d.val := by omega
  dsimp only
  have route := hardship_on_local_slope d x k hk i .established .established .undetermined
  dsimp only at route
  rw [(measures_excluded _ _ .established _ _).2, route]
  cases i <;> simp [fixedFloor, below, reaches, limit, LawSource.SourceText.literalModel,
    LegalModel.literal, hk, FactStatus.ofBool_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.ofBool_eq_established_iff] <;> omega

end CnLaw.Semantics.Ecology.SoilAndWaterConservation.SlopeCultivation
