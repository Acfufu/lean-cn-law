import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Interpretation
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港反消费欺诈规定》消费欺诈十四类型分流、三档罚则阶梯与上位法约束（第8–14、16、18条）

- **正式法名**：《海南自由贸易港反消费欺诈规定》（待全国目录登记键 `hainan_ftp_anti_consumer_fraud_2021`）
- **法源版本**：2021年9月29日海南省第六届人民代表大会常务委员会第三十次会议通过，2021年9月30日海南省人民代表大会常务委员会公告第90号公布，自2021年11月1日起施行
- **核心结构**：
  1. 第8条（短斤缺两1种、3档罚则）、第9条（服务欺诈/掺杂掺假/封闭区域诱骗强迫/预收款4种、3档罚则）、第10条（6种转致《反不正当竞争法》）、第11条（转致《广告法》）、第12条（转致《产品质量法》《商标法》）、第13条（转致《价格法》），合为14种消费欺诈分流矩阵；
  2. 第14条交易市场开办者责任（同一市场一年内2次以上受罚触发2万元–10万元罚款，单位责任人1万元–3万元）、第16条调查阻挠拒改罚款（1千元–5万元）、第18条更严上位法优先；
  3. 第8条“二千元以下”与第9条“一万元以下”的零元含本数与1分底线两种下限读法之 `DisagreeOn` 分歧，以及三档端点重叠证明；
  4. 第8、9条“吊销营业执照”与《行政处罚法》第12条第1款常规地方性法规权限红线、《行政处罚法》第14条第2款规章设定罚款限制、《立法法》第84条第3款自贸港法规特殊授权的点对点桥接。
金额统一以人民币整数分（`Nat`）计：2千元 = `200_000`，5万元 = `5_000_000`，50万元 = `50_000_000`，1万元 = `1_000_000`，10万元 = `10_000_000`；停产停业以月数 `3` 计量。“以上”“以下”按中国制定法通例含本数。第14条“一年内”为滚动年度事实期间，本模型以受行政处罚经营者次数为输入，不自行换算日期。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.AntiConsumerFraud

open CnLaw CnLaw.LawSource CnLaw.Interpretation

@[legal_auxiliary "《海南自由贸易港反消费欺诈规定》（2021-11-01施行）标准待登记法源构造辅助"]
private def hainanFtpProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_anti_consumer_fraud_2021" "海南自由贸易港反消费欺诈规定",
   "2021-11-01", .ordinary article, paragraph⟩

/-- 罚款、没收违法所得、停产停业与责任人员罚款的结构化处罚结果（金额单位：分）。 -/
@[legal_auxiliary "消费欺诈行政处罚结构化结果表示类型，非有限法条枚举"]
structure FraudPenalty where
  minFineFen : Nat
  maxFineFen : Nat
  orderCorrection : Bool
  warning : Bool
  confiscateIllegalGains : Bool
  /-- 责令停产停业最低月数（第8、9条情节严重档为 `some 3`，其余为 `none`）。 -/
  suspensionMonthsFloor : Option Nat
  suspensionDiscretionary : Bool
  mayRevokeBusinessLicense : Bool
  /-- 经营者为单位时责任人员罚款区间（分）；无此责任时为 `none`。 -/
  responsiblePersonFine : Option (Nat × Nat)
  deriving DecidableEq, Repr

@[legal_auxiliary "结构化处罚结果的位置构造器，不承载独立法律判断"]
private def mkPenalty (lo hi : Nat) (order warn confiscate : Bool) (suspFloor : Option Nat)
    (suspDisc revoke : Bool) (resp : Option (Nat × Nat)) : FraudPenalty :=
  ⟨lo, hi, order, warn, confiscate, suspFloor, suspDisc, revoke, resp⟩

@[legal_model, legal_non_action] inductive FraudCategory where
  | shortWeightCheatingMeasure
  | serviceFalseLaborOrMaterial
  | adulterationOrFakeGoods
  | closedAreaTouristCoercion
  | prepaidFeeFraud
  | freeOrLowPriceTourFalsePromotion
  | fakeDutyFreeOrZeroTariffInfo
  | fictitiousTransactionOrFakeReviews
  | serviceFalseCommercialPromotion
  | adventureTourFalsePromotion
  | counterfeitFamousGoodsMarking
  | falseMedicalDrugDeviceAd
  | counterfeitOriginFactoryQualityMark
  | deceptivePriceMeans
  deriving DecidableEq, Repr

@[legal_model] def fraudCategories : List FraudCategory :=
  [.shortWeightCheatingMeasure, .serviceFalseLaborOrMaterial, .adulterationOrFakeGoods,
   .closedAreaTouristCoercion, .prepaidFeeFraud, .freeOrLowPriceTourFalsePromotion,
   .fakeDutyFreeOrZeroTariffInfo, .fictitiousTransactionOrFakeReviews,
   .serviceFalseCommercialPromotion, .adventureTourFalsePromotion,
   .counterfeitFamousGoodsMarking, .falseMedicalDrugDeviceAd,
   .counterfeitOriginFactoryQualityMark, .deceptivePriceMeans]

@[legal_model] def fraudCategoriesBinding : LegalModel (List FraudCategory) :=
  ⟨{ source := ⟨hainanFtpProvision 8 "1",
       "经营者销售海鲜、水果、旅游特产及其他商品时，使用不合格的计量器具、破坏计量器具准确度、将包装物重量作为商品重量或者以作弊的方式称量商品，短斤缺两的，由县级以上人民政府市场监督管理部门责令改正，给予警告，没收违法所得，对经营者处二千元以下的罚款；情节较重或者社会影响恶劣的，处二千元以上五万元以下的罚款；情节严重或者社会影响特别恶劣的，处五万元以上五十万元以下的罚款，并可以处不少于三个月的责令停产停业，直至依法吊销营业执照。"⟩,
     methods := [.literal, .systematic],
     supporting :=
       [⟨⟨hainanFtpProvision 9 "1", "经营者有下列欺诈行为之一的，由县级以上人民政府市场监督管理部门责令改正，给予警告，没收违法所得，对经营者处一万元以下的罚款；情节较重或者社会影响恶劣的，处一万元以上十万元以下的罚款；情节严重或者社会影响特别恶劣的，处十万元以上五十万元以下的罚款，并可以处不少于三个月的责令停产停业，直至依法吊销营业执照：（一）在提供海鲜代客加工、汽车维修、装饰装修等服务中，采用谎报用工用料、偷换材料、偷工减料等方式欺诈消费者的；（二）在销售的商品中掺杂、掺假，以假充真，以次充好，以不合格商品冒充合格商品欺诈消费者的；（三）在经营场所内设置相对封闭、独立区域，诱骗或者强迫旅游者购买旅游商品的；（四）在销售商品或者提供健身、美容、培训、餐饮等服务中，采用预收款等方式骗取消费者费用而不提供或者不按照约定提供商品、服务的。"⟩, .relatedProvision, "第9条明列四类消费欺诈行为。"⟩,
        ⟨⟨hainanFtpProvision 10 "1", "经营者有下列欺诈行为之一的，依照《中华人民共和国反不正当竞争法》的规定处罚：（一）借助免费或者不合理低价旅游、组织讲座、现场体验、公益活动等名义和形式进行虚假宣传，误导、欺骗消费者的；（二）发布虚假免税或者零关税商品信息，误导、欺骗消费者的；（三）以虚构交易、编造用户评价等方式进行虚假或者引人误解的商业宣传，误导、欺骗消费者的；（四）在提供婚纱摄影、海鲜餐饮、汽车租赁、房屋租赁等服务中，对其服务作虚假或者引人误解的商业宣传，误导、欺骗消费者的；（五）在提供高空、高速、水上、潜水、探险等旅游娱乐服务中，对其服务作虚假或者引人误解的商业宣传，误导、欺骗消费者的；（六）销售伪造或者冒用知名商品特有的名称、包装、装潢商品的。"⟩, .relatedProvision, "第10条明列六类转致《反不正当竞争法》的行为。"⟩,
        ⟨⟨hainanFtpProvision 11 "1", "经营者发布医疗、药品、医疗器械、保健食品等方面的虚假广告，误导、欺骗消费者的，依照《中华人民共和国广告法》的规定处罚。"⟩, .relatedProvision, "第11条转致《广告法》。"⟩,
        ⟨⟨hainanFtpProvision 12 "1", "经营者销售伪造产地，伪造或者冒用他人的厂名、厂址，伪造或者冒用认证标志等质量标志，篡改生产日期的商品，或者假冒他人注册商标销售商品或者提供服务的，分别依照《中华人民共和国产品质量法》《中华人民共和国商标法》的规定处罚。"⟩, .relatedProvision, "第12条分别转致《产品质量法》《商标法》。"⟩,
        ⟨⟨hainanFtpProvision 13 "1", "经营者向消费者提供商品或者服务时，利用虚假或者使人误解的价格手段，诱骗消费者与其进行交易的，依照《中华人民共和国价格法》等有关规定处罚。"⟩, .relatedProvision, "第13条转致《价格法》。"⟩],
     conclusion := "第8条至第13条封闭列举十四种消费欺诈分流情形：第8条1种、第9条4种适用本规定罚款阶梯；第10条6种、第11条1种、第12条1种、第13条1种分别转致相应法律处罚。",
     scopeNote := "第12条内部依行为分别适用《产品质量法》或《商标法》，路由以统一转致标记承载。",
     externalFacts := ["行为类型归属；第10–13条转致事项的构成要件分别依对应法律认定。"] },
   fraudCategories⟩

@[legal_model] def fraudCategoriesMapping :
    LegalModel.EnumerationMapping fraudCategoriesBinding :=
  { entries :=
      [("短斤缺两", [.shortWeightCheatingMeasure]),
       ("谎报用工用料", [.serviceFalseLaborOrMaterial]),
       ("掺杂、掺假", [.adulterationOrFakeGoods]),
       ("诱骗或者强迫旅游者", [.closedAreaTouristCoercion]),
       ("采用预收款等方式", [.prepaidFeeFraud]),
       ("不合理低价旅游", [.freeOrLowPriceTourFalsePromotion]),
       ("零关税商品信息", [.fakeDutyFreeOrZeroTariffInfo]),
       ("编造用户评价", [.fictitiousTransactionOrFakeReviews]),
       ("婚纱摄影", [.serviceFalseCommercialPromotion]),
       ("旅游娱乐服务", [.adventureTourFalsePromotion]),
       ("冒用知名商品", [.counterfeitFamousGoodsMarking]),
       ("医疗、药品、医疗器械", [.falseMedicalDrugDeviceAd]),
       ("伪造产地", [.counterfeitOriginFactoryQualityMark]),
       ("使人误解的价格手段", [.deceptivePriceMeans])],
    termsPresent := by decide, distinctTerms := by decide,
    distinctValues := by decide, complete := by decide }

@[legal_auxiliary "第8至13条十四种消费欺诈对应的处罚分流轨道输出，非有限法条枚举"] inductive SanctionRoute where
  | article8ShortWeightPenalty
  | article9Penalty
  | antiUnfairCompetitionLaw
  | advertisingLaw
  | productQualityOrTrademarkReferral
  | priceLaw
  deriving DecidableEq, Repr

@[legal_model] def fraudRouteOf : FraudCategory → SanctionRoute
  | .shortWeightCheatingMeasure => .article8ShortWeightPenalty
  | .serviceFalseLaborOrMaterial => .article9Penalty
  | .adulterationOrFakeGoods => .article9Penalty
  | .closedAreaTouristCoercion => .article9Penalty
  | .prepaidFeeFraud => .article9Penalty
  | .freeOrLowPriceTourFalsePromotion => .antiUnfairCompetitionLaw
  | .fakeDutyFreeOrZeroTariffInfo => .antiUnfairCompetitionLaw
  | .fictitiousTransactionOrFakeReviews => .antiUnfairCompetitionLaw
  | .serviceFalseCommercialPromotion => .antiUnfairCompetitionLaw
  | .adventureTourFalsePromotion => .antiUnfairCompetitionLaw
  | .counterfeitFamousGoodsMarking => .antiUnfairCompetitionLaw
  | .falseMedicalDrugDeviceAd => .advertisingLaw
  | .counterfeitOriginFactoryQualityMark => .productQualityOrTrademarkReferral
  | .deceptivePriceMeans => .priceLaw

@[legal_model] def fraudRouteModel : LegalModel (FraudCategory → SanctionRoute) :=
  ⟨{ source := fraudCategoriesBinding.reading.source, methods := [.literal, .systematic],
     supporting := fraudCategoriesBinding.reading.supporting,
     conclusion := "第8条短斤缺两进入第8条三档罚则，第9条四项行为进入第9条三档罚则；第10至13条分别转致《反不正当竞争法》《广告法》《产品质量法》《商标法》《价格法》。",
     scopeNote := "本路由仅判定规范适用路径，不替代转致法律的构成要件与处罚幅度计算。",
     externalFacts := ["行为是否落入各条明列类型。"] },
   fraudRouteOf⟩

theorem fraud_matrix_fourteen_and_referral_split :
    fraudCategories.length = 14 ∧
    fraudRouteModel.expected .shortWeightCheatingMeasure = .article8ShortWeightPenalty ∧
    fraudRouteModel.expected .serviceFalseLaborOrMaterial = .article9Penalty ∧
    fraudRouteModel.expected .prepaidFeeFraud = .article9Penalty ∧
    fraudRouteModel.expected .freeOrLowPriceTourFalsePromotion = .antiUnfairCompetitionLaw ∧
    fraudRouteModel.expected .falseMedicalDrugDeviceAd = .advertisingLaw ∧
    (fraudRouteModel.expected .counterfeitOriginFactoryQualityMark = .productQualityOrTrademarkReferral ∧
      fraudRouteModel.expected .deceptivePriceMeans = .priceLaw) := by
  exact ⟨by decide, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

@[legal_auxiliary "第8条、第9条一般／情节较重或社会影响恶劣／情节严重或社会影响特别恶劣三档裁量事实分类"]
inductive FraudSeverity where
  | ordinary
  | relativelySerious
  | serious
  deriving DecidableEq, Repr

@[legal_auxiliary "第8条“二千元以下”与第9条“一万元以下”罚款下限的零元含本数或1分底线读数"]
inductive LowerBoundReading where
  | zeroInclusive
  | oneFenFloor
  deriving DecidableEq, Repr

@[legal_auxiliary "“以下”罚款下限读数向分值的换算辅助"]
private def lowerFen : LowerBoundReading → Nat
  | .zeroInclusive => 0
  | .oneFenFloor => 1

@[legal_model] def article8Penalty (reading : LowerBoundReading) (severity : FraudSeverity)
    (isUnit : Bool) : FraudPenalty :=
  match severity with
  | .ordinary => mkPenalty (lowerFen reading) 200_000 true true true none false false none
  | .relativelySerious => mkPenalty 200_000 5_000_000 true true true none false false none
  | .serious => mkPenalty 5_000_000 50_000_000 true true true (some 3) true true
      (if isUnit then some (100_000, 3_000_000) else none)

@[legal_model] def article8PenaltyModel :
    LegalModel (LowerBoundReading → FraudSeverity → Bool → FraudPenalty) :=
  ⟨{ source := ⟨hainanFtpProvision 8 "1", "经营者销售海鲜、水果、旅游特产及其他商品时，使用不合格的计量器具、破坏计量器具准确度、将包装物重量作为商品重量或者以作弊的方式称量商品，短斤缺两的，由县级以上人民政府市场监督管理部门责令改正，给予警告，没收违法所得，对经营者处二千元以下的罚款；情节较重或者社会影响恶劣的，处二千元以上五万元以下的罚款；情节严重或者社会影响特别恶劣的，处五万元以上五十万元以下的罚款，并可以处不少于三个月的责令停产停业，直至依法吊销营业执照。"⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanFtpProvision 8 "2", "经营者为单位、有前款规定的行为情节严重或者社会影响特别恶劣的，除依照前款规定处罚外，对其法定代表人、主要负责人和其他直接责任人员，处一千元以上三万元以下的罚款。"⟩, .relatedProvision, "第8条第2款规定单位责任人员在情节严重档的1千元至3万元罚款。"⟩],
     conclusion := "第8条短斤缺两设三档：一般档二千元以下；情节较重或社会影响恶劣档二千元至五万元；情节严重或社会影响特别恶劣档五万元至五十万元，并可处不少于3个月责令停产停业直至吊销营业执照；单位为此时责任人员处1千元至3万元。",
     scopeNote := "罚款下限按零元含本数与1分底线两读并列；停产停业以月数3计，不折算为日数。",
     assumptions := ["金额以人民币分计；“以上”“以下”含本数。"],
     externalFacts := ["情节是否较重或严重、社会影响是否恶劣或特别恶劣；经营者是否为单位。"] },
   article8Penalty⟩

@[legal_model] def article9Penalty (reading : LowerBoundReading) (severity : FraudSeverity)
    (isUnit : Bool) : FraudPenalty :=
  match severity with
  | .ordinary => mkPenalty (lowerFen reading) 1_000_000 true true true none false false none
  | .relativelySerious => mkPenalty 1_000_000 10_000_000 true true true none false false none
  | .serious => mkPenalty 10_000_000 50_000_000 true true true (some 3) true true
      (if isUnit then some (500_000, 5_000_000) else none)

@[legal_model] def article9PenaltyModel :
    LegalModel (LowerBoundReading → FraudSeverity → Bool → FraudPenalty) :=
  ⟨{ source := ⟨hainanFtpProvision 9 "1", "经营者有下列欺诈行为之一的，由县级以上人民政府市场监督管理部门责令改正，给予警告，没收违法所得，对经营者处一万元以下的罚款；情节较重或者社会影响恶劣的，处一万元以上十万元以下的罚款；情节严重或者社会影响特别恶劣的，处十万元以上五十万元以下的罚款，并可以处不少于三个月的责令停产停业，直至依法吊销营业执照："⟩,
     methods := [.literal],
     supporting := [⟨⟨hainanFtpProvision 9 "2", "经营者为单位、有前款规定的行为情节严重或者社会影响特别恶劣的，除依照前款规定处罚外，对其法定代表人、主要负责人和其他直接责任人员，处五千元以上五万元以下的罚款。"⟩, .relatedProvision, "第9条第2款规定单位责任人员在情节严重档的5千元至5万元罚款。"⟩],
     conclusion := "第9条四项欺诈行为设三档：一般档一万元以下；情节较重或社会影响恶劣档一万元至十万元；情节严重或社会影响特别恶劣档十万元至五十万元，并可处不少于3个月责令停产停业直至吊销营业执照；单位为此时责任人员处5千元至5万元。",
     scopeNote := "罚款下限按零元含本数与1分底线两读并列；停产停业以月数3计。",
     assumptions := ["金额以人民币分计；“以上”“以下”含本数。"],
     externalFacts := ["是否属于第9条第1款四项行为；情节严重程度；经营者是否为单位。"] },
   article9Penalty⟩

theorem article8_article9_endpoint_overlaps :
    (article8PenaltyModel.expected .zeroInclusive .ordinary true).maxFineFen = 200_000 ∧ (article8PenaltyModel.expected .zeroInclusive .relativelySerious true).minFineFen = 200_000 ∧
    (article8PenaltyModel.expected .zeroInclusive .relativelySerious true).maxFineFen = 5_000_000 ∧ (article8PenaltyModel.expected .zeroInclusive .serious true).minFineFen = 5_000_000 ∧
    (article9PenaltyModel.expected .zeroInclusive .ordinary true).maxFineFen = 1_000_000 ∧ (article9PenaltyModel.expected .zeroInclusive .relativelySerious true).minFineFen = 1_000_000 ∧
    (article9PenaltyModel.expected .zeroInclusive .relativelySerious true).maxFineFen = 10_000_000 ∧ (article9PenaltyModel.expected .zeroInclusive .serious true).minFineFen = 10_000_000 := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem serious_tier_suspension_three_months :
    (article8PenaltyModel.expected .zeroInclusive .serious true).suspensionMonthsFloor = some 3 ∧ (article8PenaltyModel.expected .zeroInclusive .serious true).suspensionDiscretionary = true ∧
    (article8PenaltyModel.expected .zeroInclusive .serious true).mayRevokeBusinessLicense = true ∧ (article9PenaltyModel.expected .zeroInclusive .serious true).suspensionMonthsFloor = some 3 ∧
    (article9PenaltyModel.expected .zeroInclusive .serious true).suspensionDiscretionary = true ∧ (article9PenaltyModel.expected .zeroInclusive .serious true).mayRevokeBusinessLicense = true := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem unit_responsible_person_fines_only_in_serious_tier
    (r : LowerBoundReading) (s : FraudSeverity) (isUnit : Bool) :
    (article8PenaltyModel.expected r s isUnit).responsiblePersonFine =
      (if isUnit && decide (s = .serious) then some (100_000, 3_000_000) else none) ∧
    (article9PenaltyModel.expected r s isUnit).responsiblePersonFine =
      (if isUnit && decide (s = .serious) then some (500_000, 5_000_000) else none) := by
  cases r <;> cases s <;> cases isUnit <;> exact ⟨rfl, rfl⟩

theorem relatively_serious_no_responsible_person_fine (r : LowerBoundReading) (isUnit : Bool) :
    (article8PenaltyModel.expected r .relativelySerious isUnit).responsiblePersonFine = none ∧
    (article9PenaltyModel.expected r .relativelySerious isUnit).responsiblePersonFine = none := by
  cases r <;> cases isUnit <;> exact ⟨rfl, rfl⟩

theorem operator_fine_bounds_all_tiers (r : LowerBoundReading) (isUnit : Bool) :
    (article8PenaltyModel.expected r .ordinary isUnit).minFineFen = lowerFen r ∧
    (article8PenaltyModel.expected r .ordinary isUnit).maxFineFen = 200_000 ∧
    (article8PenaltyModel.expected r .relativelySerious isUnit).minFineFen = 200_000 ∧
    (article8PenaltyModel.expected r .relativelySerious isUnit).maxFineFen = 5_000_000 ∧
    (article8PenaltyModel.expected r .serious isUnit).minFineFen = 5_000_000 ∧
    (article8PenaltyModel.expected r .serious isUnit).maxFineFen = 50_000_000 ∧
    (article9PenaltyModel.expected r .ordinary isUnit).minFineFen = lowerFen r ∧
    (article9PenaltyModel.expected r .ordinary isUnit).maxFineFen = 1_000_000 ∧
    (article9PenaltyModel.expected r .relativelySerious isUnit).minFineFen = 1_000_000 ∧
    (article9PenaltyModel.expected r .relativelySerious isUnit).maxFineFen = 10_000_000 ∧
    (article9PenaltyModel.expected r .serious isUnit).minFineFen = 10_000_000 ∧
    (article9PenaltyModel.expected r .serious isUnit).maxFineFen = 50_000_000 := by
  cases r <;> cases isUnit <;>
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

@[legal_model] def art8FineZeroInclusive (x : Nat) : Prop := x ≤ 200_000
@[legal_model] def art8FineOneFenFloor (x : Nat) : Prop := 1 ≤ x ∧ x ≤ 200_000
@[legal_model] def art9FineZeroInclusive (x : Nat) : Prop := x ≤ 1_000_000
@[legal_model] def art9FineOneFenFloor (x : Nat) : Prop := 1 ≤ x ∧ x ≤ 1_000_000

@[legal_model] def art8FineZeroInclusiveModel : LegalModel (Nat → Prop) :=
  ⟨{ source := article8PenaltyModel.reading.source, methods := [.literal],
     conclusion := "“二千元以下”按含本数且含零元读法刻画为 0 ≤ x ≤ 200_000 分。",
     scopeNote := "仅刻画罚款下限读法。" }, art8FineZeroInclusive⟩
@[legal_model] def art8FineOneFenFloorModel : LegalModel (Nat → Prop) :=
  ⟨{ source := article8PenaltyModel.reading.source, methods := [.literal],
     conclusion := "“二千元以下”按行政处罚罚款不得为零元读法刻画为 1 ≤ x ≤ 200_000 分。",
     scopeNote := "与零元含本数读法并列，不私自择一。" }, art8FineOneFenFloor⟩

@[legal_model] def art9FineZeroInclusiveModel : LegalModel (Nat → Prop) :=
  ⟨{ source := article9PenaltyModel.reading.source, methods := [.literal],
     conclusion := "“一万元以下”按含本数且含零元读法刻画为 0 ≤ x ≤ 1_000_000 分。",
     scopeNote := "仅刻画罚款下限读法。" }, art9FineZeroInclusive⟩
@[legal_model] def art9FineOneFenFloorModel : LegalModel (Nat → Prop) :=
  ⟨{ source := article9PenaltyModel.reading.source, methods := [.literal],
     conclusion := "“一万元以下”按行政处罚罚款不得为零元读法刻画为 1 ≤ x ≤ 1_000_000 分。",
     scopeNote := "与零元含本数读法并列，不私自择一。" }, art9FineOneFenFloor⟩

theorem art8_art9_zero_vs_one_fen_disagree :
    CnLaw.Interpretation.DisagreeOn (fun x : Nat => x ≤ 200_000)
      art8FineZeroInclusive art8FineOneFenFloor ∧
    CnLaw.Interpretation.DisagreeOn (fun x : Nat => x ≤ 1_000_000)
      art9FineZeroInclusive art9FineOneFenFloor := by
  refine ⟨⟨0, by decide, Or.inl ⟨?_, ?_⟩⟩, ⟨0, by decide, Or.inl ⟨?_, ?_⟩⟩⟩
  · unfold art8FineZeroInclusive; decide
  · intro h; unfold art8FineOneFenFloor at h; omega
  · unfold art9FineZeroInclusive; decide
  · intro h; unfold art9FineOneFenFloor at h; omega

@[legal_model] def marketOperatorPenalty? (breachOfDuty : Option Bool)
    (penaltiesWithinOneYear : Nat) (isUnit : Bool) : Option FraudPenalty :=
  match breachOfDuty with
  | some true =>
      if 2 ≤ penaltiesWithinOneYear then
        some (mkPenalty 2_000_000 10_000_000 false false false none false false
          (if isUnit then some (1_000_000, 3_000_000) else none))
      else none
  | _ => none

@[legal_model] def marketOperatorPenaltyModel :
    LegalModel (Option Bool → Nat → Bool → Option FraudPenalty) :=
  ⟨{ source := ⟨hainanFtpProvision 14 "1", "交易市场开办者未依照规定履行审查、检查、制止、报告等管理义务，同一交易市场一年内出现两次以上经营者因消费欺诈受到行政处罚的，由县级以上人民政府市场监督管理部门对交易市场开办者处二万元以上十万元以下的罚款；交易市场开办者为单位的，同时对其法定代表人、主要负责人和其他直接责任人员，处一万元以上三万元以下的罚款。"⟩,
     methods := [.literal, .systematic],
     supporting := [⟨⟨hainanFtpProvision 4 "1", "交易市场开办者应当加强对本交易市场内经营者的规范管理，审查入场经营者的市场主体登记证明，与入场经营者签订反消费欺诈承诺书，定期对入场经营者进行检查，发现入场经营者有违反本规定行为的，应当及时制止并报告所在地市、县、自治县人民政府市场监督管理部门。"⟩, .relatedProvision, "第4条界定交易市场开办者的审查、检查、制止、报告等管理义务。"⟩],
     conclusion := "未履行管理义务且同一交易市场一年内出现两次以上经营者因消费欺诈受行政处罚时，开办者处2万元至10万元罚款；开办者为单位的，责任人员处1万元至3万元罚款。",
     scopeNote := "管理义务违反事实未核实（none）或未违反时fail-closed返回none；次数阈值含本数2次。",
     externalFacts := ["是否未履行管理义务；同一交易市场一年内受处罚经营者次数；开办者是否为单位。"] },
   marketOperatorPenalty?⟩

theorem article14_market_operator_exact
    (breachOfDuty : Option Bool) (penaltiesWithinOneYear : Nat) (isUnit : Bool) :
    marketOperatorPenaltyModel.expected breachOfDuty penaltiesWithinOneYear isUnit =
      if breachOfDuty = some true ∧ 2 ≤ penaltiesWithinOneYear then
        some (mkPenalty 2_000_000 10_000_000 false false false none false false
          (if isUnit then some (1_000_000, 3_000_000) else none))
      else none := by
  unfold marketOperatorPenaltyModel marketOperatorPenalty?
  cases breachOfDuty with
  | none => simp
  | some b =>
    cases b with
    | false => simp
    | true =>
      by_cases h : 2 ≤ penaltiesWithinOneYear <;> simp [h]

theorem article14_market_operator_threshold :
    (∃ d, marketOperatorPenaltyModel.expected (some true) 2 true = some d ∧ d.minFineFen = 2_000_000 ∧ d.maxFineFen = 10_000_000 ∧
      d.responsiblePersonFine = some (1_000_000, 3_000_000) ∧ d.orderCorrection = false ∧ d.warning = false) ∧
    (∃ d, marketOperatorPenaltyModel.expected (some true) 3 true = some d ∧ d.minFineFen = 2_000_000 ∧ d.maxFineFen = 10_000_000 ∧
      d.responsiblePersonFine = some (1_000_000, 3_000_000)) ∧
    marketOperatorPenaltyModel.expected (some true) 1 true = none ∧ marketOperatorPenaltyModel.expected (some false) 2 true = none ∧
    marketOperatorPenaltyModel.expected none 2 true = none ∧
    (∃ d, marketOperatorPenaltyModel.expected (some true) 2 false = some d ∧ d.responsiblePersonFine = none) := by
  exact ⟨⟨_, rfl, rfl, rfl, rfl, rfl, rfl⟩, ⟨_, rfl, rfl, rfl, rfl⟩, rfl, rfl, rfl, ⟨_, rfl, rfl⟩⟩

@[legal_model] def investigationObstructionPenalty? (obstructed : Bool)
    (refusesToCorrect : Option Bool) : Option FraudPenalty :=
  if !obstructed then none
  else match refusesToCorrect with
  | some true => some (mkPenalty 100_000 5_000_000 true false false none false false none)
  | _ => none

@[legal_model] def investigationObstructionPenaltyModel :
    LegalModel (Bool → Option Bool → Option FraudPenalty) :=
  ⟨{ source := ⟨hainanFtpProvision 16 "1", "县级以上人民政府市场监督管理等部门调查涉嫌消费欺诈行为时，有关单位或者个人应当配合，不得弄虚作假或者拒绝、阻挠。涉嫌消费欺诈的有关单位和个人在接受调查时弄虚作假或者拒绝、阻挠的，由实施调查的部门责令改正；拒不改正的，处一千元以上五万元以下的罚款。"⟩,
     methods := [.literal],
     conclusion := "接受调查时弄虚作假或者拒绝、阻挠，经责令改正而拒不改正的，处1千元至5万元罚款；未阻挠或拒改事实未成立时返回none。",
     scopeNote := "仅刻画阻挠调查且拒不改正的罚款，不涵盖其他治安或刑事后果（另见第18条）。",
     externalFacts := ["是否在调查中弄虚作假或拒绝、阻挠；是否经责令改正仍拒不改正。"] },
   investigationObstructionPenalty?⟩

theorem article16_obstruction_penalty_exact
    (obstructed : Bool) (refusesToCorrect : Option Bool) :
    investigationObstructionPenaltyModel.expected obstructed refusesToCorrect =
      if obstructed && refusesToCorrect == some true then
        some (mkPenalty 100_000 5_000_000 true false false none false false none)
      else none := by
  cases obstructed <;> cases refusesToCorrect with
  | none => rfl
  | some b => cases b <;> rfl

theorem article16_obstruction_requires_refusal_to_correct :
    (∃ d, investigationObstructionPenaltyModel.expected true (some true) = some d ∧
      d.minFineFen = 100_000 ∧ d.maxFineFen = 5_000_000 ∧ d.orderCorrection = true ∧ d.warning = false) ∧
    investigationObstructionPenaltyModel.expected true (some false) = none ∧
    investigationObstructionPenaltyModel.expected true none = none ∧
    investigationObstructionPenaltyModel.expected false (some true) = none ∧
    investigationObstructionPenaltyModel.expected false (some false) = none ∧
    investigationObstructionPenaltyModel.expected false none = none := by
  exact ⟨⟨_, rfl, rfl, rfl, rfl, rfl⟩, rfl, rfl, rfl, rfl, rfl⟩

@[legal_auxiliary "第18条上位法与他法竞合适用顺位输出分类，非有限法条枚举"] inductive GoverningLaw where
  | thisRegulation
  | otherLawPenalty
  | stricterUpperLaw
  deriving DecidableEq, Repr

@[legal_model] def resolveGoverningLaw (penalizedHere : Bool) (otherLawPenalizes : Bool)
    (upperStricter : Option Bool) : Option GoverningLaw :=
  if !penalizedHere && otherLawPenalizes then some .otherLawPenalty
  else match upperStricter with
  | some true => some .stricterUpperLaw
  | some false => if penalizedHere then some .thisRegulation else none
  | none => none

@[legal_model] def governingLawModel :
    LegalModel (Bool → Bool → Option Bool → Option GoverningLaw) :=
  ⟨{ source := ⟨hainanFtpProvision 18 "1", "违反本规定的行为，本规定未设定处罚但其他法律、法规已有处罚规定的，依照有关法律、法规的规定处罚；《中华人民共和国食品安全法》《中华人民共和国药品管理法》《中华人民共和国消费者权益保护法》等法律、法规的规定严于本规定的，依照有关法律、法规的规定执行；构成违反治安管理行为的，依照《中华人民共和国治安管理处罚法》予以处罚；构成犯罪的，依法追究刑事责任；造成人身、财产损害的，依法承担民事责任。"⟩,
     methods := [.literal, .systematic],
     conclusion := "本规定未设处罚而其他法律法规有处罚规定的，适用其他法律法规；上位法律、法规规定严于本规定的，适用更严规定；严于与否未核实（none）且无其他转致依据时返回none。",
     scopeNote := "治安管理处罚、刑事责任与民事责任按各该法律另行衔接，不在本函数内量化。",
     externalFacts := ["本规定是否设定处罚；其他法律、法规是否已有处罚规定；上位法律规定是否严于本规定。"] },
   resolveGoverningLaw⟩

theorem article18_governing_law_exact
    (penalizedHere otherLawPenalizes : Bool) (upperStricter : Option Bool) :
    governingLawModel.expected penalizedHere otherLawPenalizes upperStricter =
      if !penalizedHere && otherLawPenalizes then some .otherLawPenalty
      else match upperStricter with
      | some true => some .stricterUpperLaw
      | some false => if penalizedHere then some .thisRegulation else none
      | none => none := by
  cases penalizedHere <;> cases otherLawPenalizes <;> cases upperStricter with
  | none => rfl
  | some s => cases s <;> rfl

theorem article18_stricter_upper_law_precedence :
    governingLawModel.expected false true none = some .otherLawPenalty ∧
    governingLawModel.expected true true (some true) = some .stricterUpperLaw ∧
    governingLawModel.expected true true (some false) = some .thisRegulation ∧
    governingLawModel.expected true true none = none ∧
    governingLawModel.expected true false (some true) = some .stricterUpperLaw ∧
    governingLawModel.expected true false (some false) = some .thisRegulation ∧
    governingLawModel.expected true false none = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 桥接 1：第8、9条情节严重档的“吊销营业执照”在常规省级地方性法规权限下触及《行政处罚法》第12条第1款禁止种类，仅当海南自由贸易港法规依《海南自由贸易港法》享有变通授权时方可能越出该常规红线。 -/
theorem art8_art9_revoke_license_ultra_vires_bridge :
    let upper : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UpperPenaltyFrame :=
      { upperAlreadyPrescribes := false, allowedKinds := [], upperFineMinFen := 0,
        upperFineMaxFen := 0, ruleFineCapFen := none }
    let revokeClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .revokeBusinessLicense, behaviorWithinUpper := true,
        localFineMinFen := 0, localFineMaxFen := 0, supplementalProcedureOk := true }
    let fineClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .fine, behaviorWithinUpper := true, localFineMinFen := 5_000_000,
        localFineMaxFen := 50_000_000, supplementalProcedureOk := true }
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
        .provincialLocalRegulation upper revokeClause = [.prohibitedLocalPenaltyKind] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
        .provincialLocalRegulation upper fineClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.localRegPenaltyKindAllowed
        .revokeBusinessLicense = false ∧
    (article8PenaltyModel.expected .zeroInclusive .serious true).mayRevokeBusinessLicense = true ∧
    (article9PenaltyModel.expected .zeroInclusive .serious true).mayRevokeBusinessLicense = true := by
  decide

/-- 桥接 2：第8、9条已由省级地方性法规设定罚款后，地方政府规章不得依《行政处罚法》第14条第2款就同一违反行政管理秩序行为独立设定罚款，`DecisionRules.creation` 对地方一栏返回 `.negated`。 -/
theorem art8_art9_local_gov_rule_fine_creation_bridge :
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
        .negated .established .established .fine
        (some (article8PenaltyModel.expected .zeroInclusive .serious true).maxFineFen)
        none (some 3_000_000) = (.undetermined, .negated) ∧
    (article8PenaltyModel.expected .zeroInclusive .serious true).maxFineFen = 50_000_000 := by
  decide

/-- 桥接 3：第8、9条“吊销营业执照”作为海南自由贸易港法规须以《立法法》第84条第3款“法律规定”授权且限于自贸港范围实施；仅具全国人大或全国人大常委会授权决定而欠缺法律规定依据时不成立。 -/
theorem hainan_ftp_art84_special_authorization_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    (article8PenaltyModel.expected .zeroInclusive .serious true).mayRevokeBusinessLicense = true ∧
    (article9PenaltyModel.expected .zeroInclusive .serious true).mayRevokeBusinessLicense = true := by
  exact ⟨rfl, rfl, rfl, rfl⟩

end CnLaw.Semantics.Administrative.HainanFtp.AntiConsumerFraud