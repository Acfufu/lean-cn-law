import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国铁路法》第25、26条 定价与公告
1991-05-01 起施行，采用 2015-04-24 第二次修正并施行文本。
https://www.nra.gov.cn/xxgk/gkml/ztjg/gfzd/fl/202111/t20211111_261214.shtml

每次核对一种铁路收费。第25条核费率或杂费项目、标准的制定依据，
第26条核对应实际票价、运价或杂费项目、标准的公告。公告费率不当然等于公告价格。
-/

namespace CnLaw.Semantics.Economic.Railway.Pricing
open CnLaw CnLaw.Organization
open FactStatus

/-- 依次为客票、货物、行李、包裹和客货杂费各自的项目与标准。 -/
@[legal_model, legal_non_action] inductive Charge where
  | passenger | freight | baggage | parcel
  | passengerItem | passengerStandard | freightItem | freightStandard
  deriving DecidableEq, Repr

/-- 待检验的法定依据。市场调节与企业自主制定按条文依据区分。 -/
@[legal_model, legal_non_action] inductive Basis where
  | guided | fixed | market | enterprise
  deriving DecidableEq, Repr

@[legal_model] def rates : LegalModel (List Charge) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_009", "2015-04-24"⟩ (.ordinary 25) "1"
    "铁路的旅客票价率和货物、行李的运价率实行政府指导价或者政府定价，竞争性领域实行市场调节价。").literalModel
    "三类费率在竞争性领域适用市场调节价。"
    "仅列适用竞争性分流的对象。"
    [.passenger, .freight, .baggage]

@[legal_model] def ratesMap : LegalModel.EnumerationMapping rates :=
  rates.mapSingleExplicit
    "铁路的旅客票价率和货物、行李的运价率实行政府指导价或者政府定价，竞争性领域实行市场调节价"
    [.passenger, .freight, .baggage]

-- 主体错配有明确否定结果。改写后的事项不在精确解码表中，预期为 none。
@[norm_projection] def ratesProjection : LegalModel.EnumerationProjection rates :=
  ratesMap.statement .other "政府"
    (wrongActors := ["铁路运输企业"])
    (variants := [(fun _ => "一律实行政府定价", none)])

@[legal_model] def competitiveBasis : LegalModel (List Basis) :=
  rates.reading.source.literalModel "竞争性领域实行市场调节价。" "只核三类费率的竞争性分支。抽取主体“政府”不表示由政府决定市场调节价。" [.market]

@[legal_model] def competitiveBasisMap : LegalModel.EnumerationMapping competitiveBasis :=
  competitiveBasis.mapSingleExplicit "竞争性领域实行市场调节价" [.market]

@[norm_projection] def competitiveBasisProjection : LegalModel.EnumerationProjection competitiveBasis :=
  competitiveBasisMap.statement .other "政府"
    (decode := competitiveBasisMap.decodeExact
      "铁路的旅客票价率和货物、行李的运价率实行政府指导价或者政府定价，竞争性领域实行市场调节价"
      "竞争性领域实行市场调节价")
    (wrongActors := ["铁路运输企业"])
    (variants := [(fun _ => "竞争性领域实行政府定价", none)])

@[legal_model] def catalogue : LegalModel (List Basis) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_009", "2015-04-24"⟩ (.ordinary 25) "1"
    "政府指导价、政府定价的定价权限和具体适用范围以中央政府和地方政府的定价目录为依据。").literalModel
    "两种政府价格的权限和范围均须查定价目录。"
    "由外部核定中央和地方目录对所选方式的适用。"
    [.guided, .fixed]

@[legal_model] def catalogueMap : LegalModel.EnumerationMapping catalogue :=
  catalogue.mapSingleExplicit
    "政府指导价、政府定价的定价权限和具体适用范围以中央政府和地方政府的定价目录为依据"
    [.guided, .fixed]

@[norm_projection] def catalogueProjection : LegalModel.EnumerationProjection catalogue :=
  catalogueMap.statement .other "政府"
    (wrongActors := ["铁路运输企业"])
    (variants := [(fun _ => "定价权限由企业决定", none)])

@[legal_model] def autonomous : LegalModel (List Charge) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_009", "2015-04-24"⟩ (.ordinary 25) "1"
    "铁路旅客、货物运输杂费的收费项目和收费标准，以及铁路包裹运价率由铁路运输企业自主制定。").literalModel
    "客货杂费的项目、标准及包裹运价率由企业自主制定。"
    "不据此免除公告。"
    [.passengerItem, .passengerStandard, .freightItem, .freightStandard, .parcel]

@[legal_model] def autonomousMap : LegalModel.EnumerationMapping autonomous :=
  autonomous.mapSingleExplicit
    "铁路旅客、货物运输杂费的收费项目和收费标准，以及铁路包裹运价率由铁路运输企业自主制定"
    [.passengerItem, .passengerStandard, .freightItem, .freightStandard, .parcel]

@[norm_projection] def autonomousProjection : LegalModel.EnumerationProjection autonomous :=
  autonomousMap.statement .other "铁路运输企业"
    (wrongActors := ["旅客"])
    (variants := [(fun _ => "包裹运价率由政府制定", none)])

@[legal_model] def enterpriseBasis : LegalModel (List Basis) :=
  autonomous.reading.source.literalModel "由铁路运输企业自主制定。" "只核包裹运价率与客货杂费项目、标准的制定依据。" [.enterprise]

@[legal_model] def enterpriseBasisMap : LegalModel.EnumerationMapping enterpriseBasis :=
  enterpriseBasis.mapSingleExplicit "由铁路运输企业自主制定" [.enterprise]

@[norm_projection] def enterpriseBasisProjection : LegalModel.EnumerationProjection enterpriseBasis :=
  enterpriseBasisMap.statement .other "铁路运输企业"
    (decode := enterpriseBasisMap.decodeExact
      "铁路旅客、货物运输杂费的收费项目和收费标准，以及铁路包裹运价率由铁路运输企业自主制定"
      "由铁路运输企业自主制定")
    (wrongActors := ["旅客"])
    (variants := [(fun _ => "由旅客自主制定", none)])

@[legal_model] def notice : LegalModel (List Charge) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_009", "2015-04-24"⟩ (.ordinary 26) "1"
    "铁路的旅客票价，货物、包裹、行李的运价，旅客和货物运输杂费的收费项目和收费标准，必须公告").literalModel
    "所列各项均须公告。"
    "仅核实际价格、项目与标准。铁路运输企业为抽取记录主体，原句未明列主体。"
    [.passenger, .freight, .parcel, .baggage, .passengerItem, .freightItem, .passengerStandard, .freightStandard]

@[legal_model] def noticeMap : LegalModel.EnumerationMapping notice :=
  notice.mapSingleExplicit
    "铁路的旅客票价，货物、包裹、行李的运价，旅客和货物运输杂费的收费项目和收费标准，必须公告"
    [.passenger, .freight, .parcel, .baggage, .passengerItem, .freightItem, .passengerStandard, .freightStandard]

@[norm_projection] def noticeProjection : LegalModel.EnumerationProjection notice :=
  noticeMap.statement .duty "铁路运输企业"
    (decode := noticeMap.decodeExact
      "公告铁路的旅客票价，货物、包裹、行李的运价，旅客和货物运输杂费的收费项目和收费标准"
      "铁路的旅客票价，货物、包裹、行李的运价，旅客和货物运输杂费的收费项目和收费标准，必须公告")
    (wrongActors := ["旅客"])
    (variants := [(fun _ => "仅公告旅客票价", none)])

@[legal_model] def barred : LegalModel (List FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_009", "2015-04-24"⟩ (.ordinary 26) "1"
    "未公告的不得实施。").literalModel
    "未公告即禁止实施前段所列各项。"
    "仅列触发禁令的公告事实状态。"
    [.negated]

@[legal_model] def barredMap : LegalModel.EnumerationMapping barred :=
  barred.mapSingleExplicit
    "未公告的不得实施"
    [.negated]

@[norm_projection] def barredProjection : LegalModel.EnumerationProjection barred :=
  barredMap.statement .prohibition "铁路运输企业"
    (decode := barredMap.decodeExact
      "实施未公告的旅客票价、运价、收费项目和收费标准"
      "未公告的不得实施")
    (prerequisites := ["未公告"])
    (wrongActors := ["旅客"])
    (variants := [(fun _ => "未公告也可实施", none)])


/-- 权限、范围分别指所提政府价格方式及定价主体在中央和地方目录下的审核结果。 -/
@[legal_model] def pricingBasis (charge : Charge) (basis : Basis)
    (competitive authority scope : FactStatus) : FactStatus :=
  if charge ∈ autonomous.expected then
    FactStatus.ofBool (decide (basis ∈ enterpriseBasis.expected))
  else if charge ∈ rates.expected then
    if basis ∈ catalogue.expected then competitive.not.and (authority.and scope)
    else if basis ∈ competitiveBasis.expected then competitive else .negated
  else .undetermined

@[legal_model] def pricingModel : LegalModel
    (Charge → Basis → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ (.ordinary 25) "1"
       "铁路的旅客票价率和货物、行李的运价率实行政府指导价或者政府定价，竞争性领域实行市场调节价。政府指导价、政府定价的定价权限和具体适用范围以中央政府和地方政府的定价目录为依据。铁路旅客、货物运输杂费的收费项目和收费标准，以及铁路包裹运价率由铁路运输企业自主制定。"
     methods := [.literal]
     conclusion := "包裹费率及客货杂费自主制定。其余三种费率在竞争性领域适用市场调节价，否则按目录核查政府指导价或政府定价。"
     scopeNote := "只检验所主张的条文依据，不计算具体价格，不推定企业可以自行选择政府价格方式。"
     externalFacts := ["是否属于竞争性领域，目录对拟用方式的权限和具体范围。"] },
   pricingBasis⟩

/-- 依条文逐类给出全部输入的结果，目录仅约束两种政府方式。 -/
theorem basis_by_charge (c : Charge) (b : Basis) (k a s : FactStatus) :
    pricingModel.expected c b k a s =
      (match c with
       | .passenger | .freight | .baggage =>
         match b with
         | .enterprise => .negated
         | .market => k
         | .fixed | .guided => k.not.and (a.and s)
       | .parcel | .passengerItem | .passengerStandard | .freightItem | .freightStandard =>
         if b = .enterprise then .established else .negated) := by
  cases c <;> cases b <;> rfl

theorem catalogue_boundary (k a s : FactStatus) :
    pricingModel.expected .baggage .guided k a s =
      if k = .established ∨ a = .negated ∨ s = .negated then .negated
      else if k = .negated ∧ a = .established ∧ s = .established then .established
      else .undetermined := by
  cases k <;> cases a <;> cases s <;> rfl

/-- 同一次核查可记录多项公告。核对拟实施的这一项，不能以另一项已公告代替。 -/
@[legal_model] def implementationBar (c : Charge) (published : Charge → FactStatus) :
    FactStatus :=
  if c ∈ notice.expected then
    if published c ∈ barred.expected then .established
    else if published c = .established then .negated else .undetermined
  else .negated

@[legal_model] def barModel : LegalModel (Charge → (Charge → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_009", "2015-04-24"⟩ (.ordinary 26) "1"
       "铁路的旅客票价，货物、包裹、行李的运价，旅客和货物运输杂费的收费项目和收费标准，必须公告；未公告的不得实施。"
     methods := [.literal]
     conclusion := "各项均须公告，未公告的该项不得实施。"
     scopeNote := "按拟实施对象逐项核对，排除本条禁令不代表其他实施条件已满足。"
     externalFacts := ["相应票价、运价或杂费项目、标准的公告情况。"] },
   implementationBar⟩

theorem notice_required (c : Charge) : c ∈ notice.expected := by
  cases c <;> decide

theorem bar_status (c : Charge) (p : Charge → FactStatus) :
    barModel.expected c p = (p c).not := by
  change implementationBar c p = _
  unfold implementationBar
  rw [ite_eq_left (notice_required c)]
  cases p c <;> rfl

/-- 只检验两条的定价依据和公告要求。任一项确定不合即无法同时满足。 -/
@[legal_model] def jointCheck (c : Charge) (b : Basis) (k a s : FactStatus)
    (p : Charge → FactStatus) : FactStatus :=
  (pricingModel.expected c b k a s).and (barModel.expected c p).not

@[legal_model] def jointModel : LegalModel
    (Charge → Basis → FactStatus → FactStatus → FactStatus → (Charge → FactStatus) → FactStatus) :=
  ⟨{ source := barModel.reading.source
     supporting := [⟨pricingModel.reading.source, .relatedProvision, "对照相应费率与杂费的制定依据。"⟩]
     methods := [.literal, .systematic]
     conclusion := "制定依据符合且对应价格或杂费事项已经公告才同时满足两项检查。"
     scopeNote := "仅限本两条。未核价格数值、具体公告方式或其他监管要求。" },
   jointCheck⟩

theorem joint_status (c : Charge) (b : Basis) (k a s : FactStatus) (p : Charge → FactStatus) :
    jointModel.expected c b k a s p =
      (pricingModel.expected c b k a s).and (p c) := by
  change jointCheck c b k a s p = _
  unfold jointCheck
  rw [bar_status]
  cases p c <;> rfl

theorem unpublished_blocks (c : Charge) (b : Basis) (k a s : FactStatus)
    (p : Charge → FactStatus) (h : p c = .negated) :
    jointModel.expected c b k a s p = .negated := by
  rw [joint_status, h]
  cases pricingModel.expected c b k a s <;> rfl

theorem parcel_and_baggage (k a s : FactStatus) :
    jointModel.expected .parcel .enterprise k a s (fun _ => .established) = .established ∧
    jointModel.expected .baggage .enterprise k a s (fun _ => .established) = .negated ∧
    jointModel.expected .parcel .enterprise k a s (fun _ => .undetermined) = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

theorem separate_fee_notices (k a s : FactStatus) :
    let p : Charge → FactStatus := fun c =>
      if c = .freightItem then .established else .negated
    jointModel.expected .freightItem .enterprise k a s p = .established ∧
    jointModel.expected .freightStandard .enterprise k a s p = .negated := by
  exact ⟨rfl, rfl⟩

theorem competition_priority (a s : FactStatus) :
    jointModel.expected .passenger .market .established a s (fun _ => .established) = .established ∧
    jointModel.expected .passenger .fixed .established a s (fun _ => .established) = .negated ∧
    jointModel.expected .passenger .market .negated a s (fun _ => .established) = .negated := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.Economic.Railway.Pricing
