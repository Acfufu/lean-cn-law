import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国野生动物保护法》广告、服务、运输与进出口凭证
2022-12-30 修订，2023-05-01 施行。2026-11-06 修改未涉及所引条款。
https://www.mee.gov.cn/ywgz/fgbz/fl/202302/t20230220_1016885.shtml

第32、33条比较广告与服务禁令，第34条分查随附凭证、检疫与承运查验，
第37、40条区分贸易与引种，第42条核证件行为和发放信息公开。
每次核同一对象、同一环节。事实成立、否定、待核分别输入，证据冲突按待核处理。
枚举定位待查事项，不证明行为实际发生。否定仅针对所问条件，不推导许可、免责或处罚。
-/

namespace CnLaw.Semantics.WildlifeProtection.TradeControl
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

/-! ### 广告与服务。违法性指所涉基础行为，不能从发布广告本身推出。 -/

@[legal_model, legal_action] inductive Purpose where
  | sale | purchase | use | eating
  deriving DecidableEq

@[legal_model] def animalAds : LegalModel (List Purpose) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 32 "1"
        "禁止为出售、购买、利用野生动物或者禁止使用的猎捕工具发布广告。"
     methods := [.literal]
     conclusion := "野生动物和禁用猎捕工具的广告共用三项目的。"
     scopeNote := "仅列本句明示范围。" },
   [.sale, .purchase, .use]⟩

@[legal_model] def animalAdsTerms : LegalModel.EnumerationMapping animalAds :=
  { entries := [("出售", [.sale]),
                ("购买", [.purchase]),
                ("利用", [.use])] }

@[legal_model] def productAds : LegalModel (List Purpose) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 32 "1"
        "禁止为违法出售、购买、利用野生动物制品发布广告。"
     methods := [.literal]
     conclusion := "制品广告另须核基础行为违法。"
     scopeNote := "仅列本句明示范围。" },
   [.sale, .purchase, .use]⟩

@[legal_model] def productAdsTerms : LegalModel.EnumerationMapping productAds :=
  { entries := [("出售", [.sale]),
                ("购买", [.purchase]),
                ("利用", [.use])] }

@[legal_model] def servicePurposes : LegalModel (List Purpose) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 33 "1"
        "禁止网络平台、商品交易市场、餐饮场所等，为违法出售、购买、食用及利用野生动物及其制品或者禁止使用的猎捕工具提供展示、交易、消费服务。"
     methods := [.literal]
     conclusion := "服务禁令另列食用，逐项核基础行为违法。"
     scopeNote := "仅列本句明示范围。" },
   [.sale, .purchase, .use, .eating]⟩

@[legal_model] def servicePurposesTerms : LegalModel.EnumerationMapping servicePurposes :=
  { entries := [("出售", [.sale]),
                ("购买", [.purchase]),
                ("利用", [.use]),
                ("食用", [.eating])] }

@[legal_model] def animalAdsConcepts : LegalModel (Purpose → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := animalAds.reading.source
     methods := [.literal]
     supporting := [⟨productAds.reading.source, .relatedProvision, "同类行为在该句的适用范围。"⟩,
       ⟨servicePurposes.reading.source, .relatedProvision, "同类行为在该句的适用范围。"⟩]
     conclusion := "按行为性质关联共享动作，缺少专门词项时只关联实施行为这一上位概念。"
     scopeNote := "具体行为与对象限制由各句分别确定。" },
   fun | .sale => [.sell] | _ => [.conduct]⟩

@[legal_model, legal_non_action] inductive SubjectMatter where
  | animal | prohibitedTool | product
  deriving DecidableEq

@[legal_model] def directObjects : LegalModel (List SubjectMatter) :=
  ⟨{ source := animalAds.reading.source
     methods := [.literal]
     conclusion := "两类对象均不另问基础行为是否违法。"
     scopeNote := "仅列本句明示范围。" },
   [.animal, .prohibitedTool]⟩

@[legal_model] def directObjectsTerms : LegalModel.EnumerationMapping directObjects :=
  { entries := [("野生动物", [.animal]),
                ("禁止使用的猎捕工具", [.prohibitedTool])] }

@[legal_model] def conditionalObjects : LegalModel (List SubjectMatter) :=
  ⟨{ source := productAds.reading.source
     methods := [.literal]
     conclusion := "第二句单列制品。"
     scopeNote := "仅列本句明示范围。" },
   [.product]⟩

@[legal_model] def conditionalObjectsTerms : LegalModel.EnumerationMapping conditionalObjects :=
  { entries := [("野生动物制品", [.product])] }

@[legal_model] def serviceObjects : LegalModel (List SubjectMatter) :=
  ⟨{ source := servicePurposes.reading.source
     methods := [.literal]
     conclusion := "服务禁令涵盖动物、制品和禁用猎捕工具。"
     scopeNote := "仅列本句明示范围。" },
   [.animal, .product, .prohibitedTool]⟩

@[legal_model] def serviceObjectsTerms : LegalModel.EnumerationMapping serviceObjects :=
  { entries := [("野生动物", [.animal]),
                ("制品", [.product]),
                ("禁止使用的猎捕工具", [.prohibitedTool])] }

@[legal_model, legal_non_action] inductive Venue where
  | platform | market | dining
  deriving DecidableEq

@[legal_model] def venues : LegalModel (List Venue) :=
  ⟨{ source := servicePurposes.reading.source
     methods := [.literal]
     conclusion := "三类主体明确列出。"
     scopeNote := "等字所及的其他主体另核。" },
   [.platform, .market, .dining]⟩

@[legal_model] def venuesTerms : LegalModel.EnumerationMapping venues :=
  { entries := [("网络平台", [.platform]),
                ("商品交易市场", [.market]),
                ("餐饮场所", [.dining])] }

@[legal_model, legal_non_action] inductive Service where
  | display | trading | consumption
  deriving DecidableEq

@[legal_model] def services : LegalModel (List Service) :=
  ⟨{ source := servicePurposes.reading.source
     methods := [.literal]
     conclusion := "三类服务分别判断。"
     scopeNote := "仅列本句明示范围。" },
   [.display, .trading, .consumption]⟩

@[legal_model] def servicesTerms : LegalModel.EnumerationMapping services :=
  { entries := [("展示", [.display]),
                ("交易", [.trading]),
                ("消费服务", [.consumption])] }

@[legal_model] def advertising :
    LegalModel (SubjectMatter → Purpose → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := animalAds.reading.source
     methods := [.literal]
     supporting := [⟨productAds.reading.source, .relatedProvision, "制品广告另有违法限定。"⟩]
     conclusion := "已为该目的和对象发布广告时，只有制品分支要求基础行为违法。"
     scopeNote := "仅判断本条两句禁令。"
     externalFacts := ["广告发布事实及其对象、目的的对应关系，基础行为违法性。"] },
   fun obj purpose published unlawful =>
     if obj ∈ directObjects.expected ∧ purpose ∈ animalAds.expected then published
     else if obj ∈ conditionalObjects.expected ∧ purpose ∈ productAds.expected then
       published.and unlawful
     else .negated⟩

/-- 具名场所与其他场所分别输入。其他场所须核其是否属于“等”的范围。 -/
@[legal_model] def serviceBan :
    LegalModel (Venue ⊕ FactStatus → SubjectMatter → Purpose → Service →
      FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := servicePurposes.reading.source
     methods := [.literal]
     conclusion := "须实际为违法行为提供所列服务。主体范围未定或不属时不裁断。"
     scopeNote := "只核提供服务禁令，不从中推出普遍事先审查义务。"
     externalFacts := ["主体归属、服务与该行为的实际关联、该行为违法性。"] },
   fun provider obj purpose kind supplied unlawful =>
     let covered := provider.elim (fun v => decide (v ∈ venues.expected)) (· == .established)
     if covered ∧ obj ∈ serviceObjects.expected ∧ purpose ∈ servicePurposes.expected ∧
         kind ∈ services.expected then supplied.and unlawful else .undetermined⟩

theorem wildlife_ad_split (p : Purpose) (h : p ≠ .eating) (u : FactStatus) :
    advertising.expected .animal p .established u = .established ∧
    advertising.expected .prohibitedTool p .established u = .established ∧
    advertising.expected .product p .established u = u := by
  cases p <;> cases u <;> first | decide | contradiction

theorem wildlife_product_ad_iff (p : Purpose) (a u : FactStatus) :
    advertising.expected .product p a u = .established ↔
      p ≠ .eating ∧ a = .established ∧ u = .established := by
  cases p <;> cases a <;> cases u <;> decide

theorem wildlife_service_iff (v : Venue) (o : SubjectMatter) (p : Purpose) (k : Service)
    (s u : FactStatus) :
    serviceBan.expected (.inl v) o p k s u = .established ↔
      s = .established ∧ u = .established := by
  have hv : v ∈ venues.expected := by cases v <;> decide
  have ho : o ∈ serviceObjects.expected := by cases o <;> decide
  have hp : p ∈ servicePurposes.expected := by cases p <;> decide
  have hk : k ∈ services.expected := by cases k <;> decide
  simp [serviceBan, hv, ho, hp, hk, FactStatus.and_eq_established_iff]

theorem wildlife_other_provider (v : FactStatus) (h : v ≠ .established)
    (o : SubjectMatter) (p : Purpose) (k : Service) (s u : FactStatus) :
    serviceBan.expected (.inr v) o p k s u = .undetermined := by
  cases v <;> first | rfl | contradiction

example : serviceBan.expected (.inl .platform) .animal .eating .display
    .established .undetermined = .undetermined := by decide

/-! ### 出县凭证。按同一批货物分别查适用的各类要求。 -/

@[legal_model, legal_action] inductive Movement where
  | transport | carry | post
  deriving DecidableEq

@[legal_model] def nationalMoves : LegalModel (List Movement) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 34 "1"
        "运输、携带、寄递国家重点保护野生动物及其制品，或者依照本法第二十九条第二款规定调出国家重点保护野生动物名录的野生动物及其制品出县境的，应当持有或者附有本法第二十一条、第二十五条、第二十八条或者第二十九条规定的许可证、批准文件的副本或者专用标识。"
     methods := [.literal]
     conclusion := "国家重点及相应调出对象含制品。"
     scopeNote := "仅列本句明示范围。" },
   [.transport, .carry, .post]⟩

@[legal_model] def nationalMovesTerms : LegalModel.EnumerationMapping nationalMoves :=
  { entries := [("运输", [.transport]),
                ("携带", [.carry]),
                ("寄递", [.post])] }

@[legal_model] def otherMoves : LegalModel (List Movement) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 34 "2"
        "运输、携带、寄递有重要生态、科学、社会价值的陆生野生动物和地方重点保护野生动物，或者依照本法第二十九条第二款规定调出有重要生态、科学、社会价值的陆生野生动物名录的野生动物出县境的，应当持有狩猎、人工繁育、进出口等合法来源证明或者专用标识。"
     methods := [.literal]
     conclusion := "本款列野生动物，未列制品。"
     scopeNote := "仅列本句明示范围。" },
   [.transport, .carry, .post]⟩

@[legal_model] def otherMovesTerms : LegalModel.EnumerationMapping otherMoves :=
  { entries := [("运输", [.transport]),
                ("携带", [.carry]),
                ("寄递", [.post])] }

@[legal_model] def quarantineMoves : LegalModel (List Movement) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 34 "3"
        "运输、携带、寄递前两款规定的野生动物出县境的，还应当依照《中华人民共和国动物防疫法》的规定附有检疫证明。"
     methods := [.literal]
     conclusion := "附检疫证明另限出县的动物。"
     scopeNote := "仅列本句明示范围。" },
   [.transport, .carry, .post]⟩

@[legal_model] def quarantineMovesTerms : LegalModel.EnumerationMapping quarantineMoves :=
  { entries := [("运输", [.transport]),
                ("携带", [.carry]),
                ("寄递", [.post])] }

@[legal_model] def nationalMovesConcepts : LegalModel (Movement → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := nationalMoves.reading.source
     methods := [.literal]
     supporting := [⟨otherMoves.reading.source, .relatedProvision, "同类行为在该句的适用范围。"⟩,
       ⟨quarantineMoves.reading.source, .relatedProvision, "同类行为在该句的适用范围。"⟩]
     conclusion := "按行为性质关联共享动作，缺少专门词项时只关联实施行为这一上位概念。"
     scopeNote := "具体行为与对象限制由各句分别确定。" },
   fun _ => [.conduct]⟩

@[legal_model, legal_non_action] inductive Group where
  | national | removedNational | valued | local | removedValued
  deriving DecidableEq

@[legal_model] def upperGroups : LegalModel (List Group) :=
  ⟨{ source := nationalMoves.reading.source
     methods := [.literal]
     conclusion := "调出限依第29条第2款调出，分别核动物与制品。"
     scopeNote := "仅列本句明示范围。" },
   [.national, .removedNational]⟩

@[legal_model] def upperGroupsTerms : LegalModel.EnumerationMapping upperGroups :=
  { entries := [("国家重点保护野生动物", [.national]),
                ("调出国家重点保护野生动物名录的野生动物", [.removedNational])] }

@[legal_model] def otherGroups : LegalModel (List Group) :=
  ⟨{ source := otherMoves.reading.source
     methods := [.literal]
     conclusion := "调出限依第29条第2款调出，地方重点单列。"
     scopeNote := "仅列本句明示范围。" },
   [.valued, .local, .removedValued]⟩

@[legal_model] def otherGroupsTerms : LegalModel.EnumerationMapping otherGroups :=
  { entries := [("有重要生态、科学、社会价值的陆生野生动物", [.valued]),
                ("地方重点保护野生动物", [.local]),
                ("调出有重要生态、科学、社会价值的陆生野生动物名录的野生动物", [.removedValued])] }

@[legal_model, legal_non_action] inductive ProofKind where
  | permit | approvalCopy | mark | hunt | breeding | foreignTrade
  deriving DecidableEq

@[legal_model] def nationalProofs : LegalModel (List ProofKind) :=
  ⟨{ source := nationalMoves.reading.source
     methods := [.literal]
     conclusion := "按所涉环节核相应凭证，非任意许可证。"
     scopeNote := "仅列本句明示范围。" },
   [.permit, .approvalCopy, .mark]⟩

@[legal_model] def nationalProofsTerms : LegalModel.EnumerationMapping nationalProofs :=
  { entries := [("许可证", [.permit]),
                ("批准文件的副本", [.approvalCopy]),
                ("专用标识", [.mark])] }

@[legal_model] def otherProofs : LegalModel (List ProofKind) :=
  ⟨{ source := otherMoves.reading.source
     methods := [.literal]
     conclusion := "前三种是合法来源证明的例示，另可持专用标识。"
     scopeNote := "其他合法来源证明另行核定。" },
   [.hunt, .breeding, .foreignTrade, .mark]⟩

@[legal_model] def otherProofsTerms : LegalModel.EnumerationMapping otherProofs :=
  { entries := [("狩猎", [.hunt]),
                ("人工繁育", [.breeding]),
                ("进出口", [.foreignTrade]),
                ("专用标识", [.mark])] }

/-- 索引两种句法分析，不代表两项法定事实。 -/
@[legal_auxiliary "仅作修饰范围的技术索引，法律判断统一绑定于 movementDuties"]
inductive CountyReading where
  | both | nearest
  deriving DecidableEq

/-- 输出一般凭证义务和另附检疫证明义务。animal 否定表示已核为制品。 -/
@[legal_model] def movementDuties :
    LegalModel (CountyReading → Group → Movement → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := nationalMoves.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨otherMoves.reading.source, .relatedProvision, "第二款同样并列现列与调出对象。"⟩,
       ⟨quarantineMoves.reading.source, .relatedProvision, "第三款明确回指两款动物出县。"⟩]
     conclusion := "出县境可统摄并列两段，或按就近修饰仅限调出段。检疫证明在两种分析下均限动物出县。"
     scopeNote := "对已定位的运输、携带或寄递比较两种读法，不裁定取舍，不判断其他法律的检疫义务。"
     externalFacts := ["所属组别、是否动物本身、是否出县。组别待核时须对候选组分别核算。"] },
   fun reading g move animal crossing =>
     let scope := if g ∈ upperGroups.expected ∧ move ∈ nationalMoves.expected then
         FactStatus.established
       else if g ∈ otherGroups.expected then
         if move ∈ otherMoves.expected then animal else .undetermined
       else .undetermined
     let limit := if reading = .both ∨ g = .removedNational ∨ g = .removedValued then
         crossing else .established
     (scope.and limit, if move ∈ quarantineMoves.expected then animal.and crossing else .undetermined)⟩

theorem wildlife_county_readings (g : Group) (m : Movement)
    (h : g ≠ .removedNational) (k : g ≠ .removedValued) :
    movementDuties.expected .both g m .established .negated = (.negated, .negated) ∧
    movementDuties.expected .nearest g m .established .negated = (.established, .negated) := by
  cases g <;> cases m <;> first | decide | contradiction

theorem wildlife_removed_crossing (m : Movement) (r : CountyReading) (x : FactStatus) :
    movementDuties.expected r .removedNational m .established x = (x, x) ∧
    movementDuties.expected r .removedValued m .established x = (x, x) := by
  cases m <;> cases r <;> cases x <;> decide

theorem wildlife_animal_crossing (m : Movement) (g : Group) (r : CountyReading) :
    movementDuties.expected r g m .established .established = (.established, .established) := by
  cases m <;> cases g <;> cases r <;> decide

theorem wildlife_product_crossing (g : Group) (m : Movement) (r : CountyReading) :
    movementDuties.expected r g m .negated .established =
      (if g = .national ∨ g = .removedNational then .established else .negated, .negated) := by
  cases g <;> cases m <;> cases r <;> decide

/-- 仅核两项义务均已触发的动物出县。首项核一般凭证，次项核连同检疫证明是否齐备。 -/
@[legal_model] def crossingDocuments :
    LegalModel (Group → (ProofKind → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := quarantineMoves.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨nationalProofs.reading.source, .relatedProvision, "第一款持有或附有对应凭证。"⟩,
       ⟨otherProofs.reading.source, .relatedProvision, "第二款持有合法来源证明或标识。"⟩]
     conclusion := "两款分别择一证明，检疫证明为追加要求，不能与标识互替。"
     scopeNote := "仅核前两款动物出县，不判断签发效力。"
     externalFacts := ["按本款方式持有或附有适用的有效凭证、第二款其他合法来源证明、附有检疫证明。"] },
   fun g proof other quarantine =>
     let national := g ∈ upperGroups.expected
     let kinds := if national then nationalProofs.expected else otherProofs.expected
     let docs := kinds.foldl (fun a k => a.or (proof k)) (if national then .negated else other)
     (docs, docs.and quarantine)⟩

/-- 两款各自列举可选凭证。检疫只影响合并核验，不能改变一般凭证的效力。 -/
theorem wildlife_crossing_evidence (g : Group) (f : ProofKind → FactStatus)
    (other q : FactStatus) :
    let papers := match g with
      | .national | .removedNational => ((f .permit).or (f .approvalCopy)).or (f .mark)
      | .valued | .local | .removedValued =>
        (((other.or (f .hunt)).or (f .breeding)).or (f .foreignTrade)).or (f .mark)
    crossingDocuments.expected g f other q = (papers, papers.and q) := by
  have neutral (x : FactStatus) : FactStatus.negated.or x = x := by cases x <;> rfl
  cases g <;> simp [crossingDocuments, upperGroups, nationalProofs, otherProofs, neutral]

-- 检疫已核时仍须接受单独的相应批准文件副本。
example : crossingDocuments.expected .national
    (fun | .approvalCopy => .established | _ => .negated) .negated .established =
    (.established, .established) := by decide

theorem wildlife_mark_no_substitute (g : Group) (f : ProofKind → FactStatus)
    (other q : FactStatus) (h : f .mark = .established) :
    crossingDocuments.expected g f other q = (.established, q) := by
  have absorb (a : FactStatus) : a.or (f .mark) = .established := by
    rw [h]; cases a <;> rfl
  cases g <;> simp [crossingDocuments, upperGroups, nationalProofs, otherProofs,
    absorb, FactStatus.established_and]

example : crossingDocuments.expected .national
    (fun | .approvalCopy => .established | _ => .negated) .negated .undetermined =
    (.established, .undetermined) := by decide

example : crossingDocuments.expected .removedValued
    (fun | .breeding => .established | _ => .negated) .negated .established =
    (.established, .established) := by decide

theorem wildlife_origin_routes (x : FactStatus) :
    (crossingDocuments.expected .national (fun _ => .negated) x .established).2 = .negated ∧
    (crossingDocuments.expected .local (fun _ => .negated) x .established).2 = x := by
  cases x <;> decide

@[legal_model, legal_non_action] inductive Carrier where
  | rail | road | water | air | postal | express
  deriving DecidableEq

@[legal_model] def carriers : LegalModel (List Carrier) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 34 "4"
        "铁路、道路、水运、民航、邮政、快递等企业对托运、携带、交寄野生动物及其制品的，应当查验其相关证件、文件副本或者专用标识，对不符合规定的，不得承运、寄递。"
     methods := [.literal]
     conclusion := "列举企业均须查验。"
     scopeNote := "其他企业是否属于等字范围另核。" },
   [.rail, .road, .water, .air, .postal, .express]⟩

@[legal_model] def carriersTerms : LegalModel.EnumerationMapping carriers :=
  { entries := [("铁路", [.rail]),
                ("道路", [.road]),
                ("水运", [.water]),
                ("民航", [.air]),
                ("邮政", [.postal]),
                ("快递", [.express])] }

@[legal_model, legal_action] inductive Tender where
  | consign | carry | mail
  deriving DecidableEq

@[legal_model] def tenders : LegalModel (List Tender) :=
  ⟨{ source := carriers.reading.source
     methods := [.literal]
     conclusion := "三种交付情形均涵盖制品。"
     scopeNote := "仅列本句明示范围。" },
   [.consign, .carry, .mail]⟩

@[legal_model] def tendersTerms : LegalModel.EnumerationMapping tenders :=
  { entries := [("托运", [.consign]),
                ("携带", [.carry]),
                ("交寄", [.mail])] }

@[legal_model] def tendersConcepts : LegalModel (Tender → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := tenders.reading.source
     methods := [.literal]
     conclusion := "按行为性质关联共享动作，缺少专门词项时只关联实施行为这一上位概念。"
     scopeNote := "具体行为与对象限制由各句分别确定。" },
   fun _ => [.conduct]⟩

@[legal_model] def carrierChecks :
    LegalModel (Carrier ⊕ FactStatus → Tender → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := carriers.reading.source
     methods := [.literal]
     conclusion := "查验义务随交付触发。不符合规定时另禁承运、寄递。"
     scopeNote := "依次输出查验义务与禁运，不以出县为前提，不推断实际履行。"
     externalFacts := ["企业归属、是否实际交付野生动物或制品、相关证件文件副本或标识等是否符合规定。"] },
   fun provider t tendered compliant =>
     if provider.elim (fun c => decide (c ∈ carriers.expected)) (· == .established) ∧
         t ∈ tenders.expected then (tendered, tendered.and compliant.not)
     else (.undetermined, .undetermined)⟩

theorem wildlife_carrier_split (v : Carrier) (t : Tender) (c : FactStatus) :
    carrierChecks.expected (.inl v) t .established c = (.established, c.not) := by
  cases v <;> cases t <;> cases c <;> decide

example : carrierChecks.expected (.inr .negated) .mail .established .negated =
    (.undetermined, .undetermined) := by decide

/-! ### 进出口与引种。贸易审批和引种审批分别取证。 -/

@[legal_model, legal_non_action] inductive Approver where
  | department | council
  deriving DecidableEq

@[legal_model] def approvers : LegalModel (List Approver) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 37 "2"
        "进出口列入前款名录的野生动物或者其制品，或者出口国家重点保护野生动物或者其制品的，应当经国务院野生动物保护主管部门或者国务院批准，并取得国家濒危物种进出口管理机构核发的允许进出口证明书。"
     methods := [.literal]
     conclusion := "主管部门和国务院为选择关系，证明书另须取得。"
     scopeNote := "仅列本句明示范围。" },
   [.department, .council]⟩

@[legal_model] def approversTerms : LegalModel.EnumerationMapping approvers :=
  { entries := [("国务院野生动物保护主管部门", [.department]),
                ("国务院", [.council])] }

@[legal_model, legal_organization_use] def approverRefs : OrganizationReferences approversTerms :=
  ⟨fun | .council => some (.organization stateCouncilOrgId) | .department => none⟩

@[legal_model, legal_action] inductive Direction where
  | inbound | outbound
  deriving DecidableEq

@[legal_model] def listedTrade : LegalModel (List Direction) :=
  ⟨{ source := approvers.reading.source
     methods := [.literal]
     conclusion := "进出口涵盖两个方向。"
     scopeNote := "仅列本句明示范围。" },
   [.inbound, .outbound]⟩

@[legal_model] def listedTradeTerms : LegalModel.EnumerationMapping listedTrade :=
  { entries := [("进出口", [.inbound, .outbound])] }

@[legal_model] def protectedTrade : LegalModel (List Direction) :=
  ⟨{ source := approvers.reading.source
     methods := [.literal]
     conclusion := "国家重点身份单独触发的方向只有出口。"
     scopeNote := "仅列本句明示范围。" },
   [.outbound]⟩

@[legal_model] def protectedTradeTerms : LegalModel.EnumerationMapping protectedTrade :=
  { entries := [("出口", [.outbound])] }

@[legal_model] def listedTradeConcepts : LegalModel (Direction → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := listedTrade.reading.source
     methods := [.literal]
     conclusion := "按行为性质关联共享动作，缺少专门词项时只关联实施行为这一上位概念。"
     scopeNote := "具体行为与对象限制由各句分别确定。" },
   fun _ => [.conduct]⟩

@[legal_model] def borderTrade :
    LegalModel (Direction → FactStatus → FactStatus → (Approver → FactStatus) →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := approvers.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_07_008", "2023-05-01"⟩ 37 "1"
        "中华人民共和国缔结或者参加的国际公约禁止或者限制贸易的野生动物或者其制品名录，由国家濒危物种进出口管理机构制定、调整并公布。", .relatedProvision, "名录以国家濒危物种进出口管理机构公布为准。"⟩]
     conclusion := "先核审批及取证义务，再核两种批准至少一种与证明书是否齐备。"
     scopeNote := "仅核野生动物或制品的进出口，第二项只查文件组合，不裁断通关。"
     externalFacts := ["名录、国家重点身份、各机关就该交易有效批准、取得指定机构核发的证明书。"] },
   fun d listed national approval certificate =>
     let duty := (if d ∈ listedTrade.expected then listed else FactStatus.negated).or
       (if d ∈ protectedTrade.expected then national else .negated)
     let approved := approvers.expected.foldl (fun a k => a.or (approval k)) FactStatus.negated
     (duty, approved.and certificate)⟩

theorem wildlife_border_direction (l n c : FactStatus) (a : Approver → FactStatus) :
    (borderTrade.expected .inbound l n a c).1 = l ∧
    (borderTrade.expected .outbound l n a c).1 = l.or n := by
  cases l <;> exact ⟨rfl, rfl⟩

theorem wildlife_border_documents (d : Direction) (l n c : FactStatus) (a : Approver → FactStatus) :
    (borderTrade.expected d l n a c).2 = .established ↔
      (a .department = .established ∨ a .council = .established) ∧ c = .established := by
  change ((FactStatus.negated.or (a .department)).or (a .council)).and c = .established ↔ _
  cases a .department <;> cases a .council <;> cases c <;> decide

/-- 引种人的手续齐备与是否持有进境检疫所列文件分别输出。 -/
@[legal_model] def introduction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 40 "1"
        "从境外引进野生动物物种的，应当经国务院野生动物保护主管部门批准。从境外引进列入本法第三十七条第一款名录的野生动物，还应当依法取得允许进出口证明书。海关凭进口批准文件或者允许进出口证明书办理进境检疫，并依法办理其他海关手续。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_07_008", "2023-05-01"⟩ 37 "1"
        "中华人民共和国缔结或者参加的国际公约禁止或者限制贸易的野生动物或者其制品名录，由国家濒危物种进出口管理机构制定、调整并公布。", .relatedProvision, "第一款名录限定追加取证的范围。"⟩]
     conclusion := "境外引种均须主管部门批准，列名还须证明书。海关办理本款进境检疫的两种文件择一。"
     scopeNote := "只核已确认的境外引种。本款文件条件不能替代第37条贸易要求或其他海关手续。"
     externalFacts := ["列名、引种批准、取得允许进出口证明书、持有进口批准文件。仅问有无所列文件，不推定已经向海关出示。"] },
   fun listed approval certificate importFile =>
     (approval.and (listed.not.or certificate), importFile.or certificate)⟩

/-- 名录状态只影响引种手续。海关列举文件只看进口批准文件与证明书。 -/
theorem wildlife_introduction_status (listed approval certificate importFile : FactStatus) :
    introduction.expected listed approval certificate importFile =
      (approval.and (listed.not.or certificate), importFile.or certificate) := by
  rfl

-- 名录未明且已获批准，缺两种文件时引种手续仍待核，海关列举文件确定欠缺。
example : introduction.expected .undetermined .established .negated .negated =
    (.undetermined, .negated) := by decide

theorem wildlife_introduction_listed (a c f : FactStatus) :
    (introduction.expected .established a c f).1 = .established ↔
      a = .established ∧ c = .established := by
  cases a <;> cases c <;> cases f <;> decide

theorem wildlife_introduction_unlisted (a c f : FactStatus) :
    (introduction.expected .negated a c f).1 = a ∧
    ((introduction.expected .negated a c f).2 = .established ↔
      f = .established ∨ c = .established) := by
  cases a <;> cases c <;> cases f <;> decide

theorem wildlife_customs_insufficient (a : FactStatus) :
    introduction.expected .established a .negated .established = (.negated, .established) ∧
    introduction.expected .undetermined .established .negated .established =
      (.undetermined, .established) := by
  cases a <;> decide

/-! ### 凭证流转与发放情况公开 -/

@[legal_model, legal_non_action] inductive Instrument where
  | specialHunt | hunting | breeding | mark | useApproval | certificate | borderApproval
  deriving DecidableEq

@[legal_model] def instruments : LegalModel (List Instrument) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 42 "1"
        "禁止伪造、变造、买卖、转让、租借特许猎捕证、狩猎证、人工繁育许可证及专用标识，出售、购买、利用国家重点保护野生动物及其制品的批准文件，或者允许进出口证明书、进出口等批准文件。"
     methods := [.literal]
     conclusion := "批准文件依其用途识别，末类包括依法核定的同类批准文件。"
     scopeNote := "仅列本句明示范围。" },
   [.specialHunt, .hunting, .breeding, .mark, .useApproval, .certificate, .borderApproval]⟩

@[legal_model] def instrumentsTerms : LegalModel.EnumerationMapping instruments :=
  { entries := [("特许猎捕证", [.specialHunt]),
                ("狩猎证", [.hunting]),
                ("人工繁育许可证", [.breeding]),
                ("专用标识", [.mark]),
                ("出售、购买、利用国家重点保护野生动物及其制品的批准文件", [.useApproval]),
                ("允许进出口证明书", [.certificate]),
                ("进出口等批准文件", [.borderApproval])] }

@[legal_model, legal_action] inductive Misuse where
  | forge | alter | deal | transfer | lendOrRent
  deriving DecidableEq

@[legal_model] def misuses : LegalModel (List Misuse) :=
  ⟨{ source := instruments.reading.source
     methods := [.literal]
     conclusion := "各行为独立受禁，买卖指凭证本身。"
     scopeNote := "仅列本句明示范围。" },
   [.forge, .alter, .deal, .transfer, .lendOrRent]⟩

@[legal_model] def misusesTerms : LegalModel.EnumerationMapping misuses :=
  { entries := [("伪造", [.forge]),
                ("变造", [.alter]),
                ("买卖", [.deal]),
                ("转让", [.transfer]),
                ("租借", [.lendOrRent])] }

@[legal_model] def misusesConcepts : LegalModel (Misuse → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := misuses.reading.source
     methods := [.literal]
     conclusion := "按行为性质关联共享动作，缺少专门词项时只关联实施行为这一上位概念。"
     scopeNote := "具体行为与对象限制由各句分别确定。" },
   fun | .forge => [.forge] | _ => [.conduct]⟩

@[legal_model, legal_non_action] inductive ReleaseClass where
  | licence | mark | approval
  deriving DecidableEq

@[legal_model] def releaseClasses : LegalModel (List ReleaseClass) :=
  ⟨{ source := .inEdition ⟨"cn_07_008", "2023-05-01"⟩ 42 "2"
        "前款规定的有关许可证书、专用标识、批准文件的发放有关情况，应当依法公开。"
     methods := [.literal]
     conclusion := "仅核前款所列凭证的发放有关情况。"
     scopeNote := "仅列本句明示范围。" },
   [.licence, .mark, .approval]⟩

@[legal_model] def releaseClassesTerms : LegalModel.EnumerationMapping releaseClasses :=
  { entries := [("许可证书", [.licence]),
                ("专用标识", [.mark]),
                ("批准文件", [.approval])] }

@[legal_model] def documentControl :
    LegalModel (Instrument → (Misuse → FactStatus) → (ReleaseClass → FactStatus) → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := instruments.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨releaseClasses.reading.source, .relatedProvision, "公开对象为发放有关情况。"⟩]
     conclusion := "对凭证实施禁行行为独立于发放。另查是否已有依法应公开的发放情况尚未公开。"
     scopeNote := "允许进出口证明书按许可证书归类。只核依法应公开部分，不推定应公开全部文件。"
     externalFacts := ["对该类凭证实施相应行为、按类别核实该凭证有无属于公开范围的发放情况、已依法公开。"] },
   fun doc occurred issued disclosed =>
     let kind := match doc with
       | .mark => ReleaseClass.mark
       | .useApproval | .borderApproval => .approval
       | _ => .licence
     (if doc ∈ instruments.expected then
        misuses.expected.foldl (fun a k => a.or (occurred k)) FactStatus.negated
      else .undetermined,
      if kind ∈ releaseClasses.expected then (issued kind).and disclosed.not else .undetermined)⟩

/-- 逐证件指定发放类别，允许三类事实不同。禁行行为只取决于五项行为事实。 -/
theorem wildlife_instrument_status (doc : Instrument) (o : Misuse → FactStatus)
    (issued : ReleaseClass → FactStatus) (d : FactStatus) :
    let release := match doc with
      | .specialHunt | .hunting | .breeding | .certificate => issued .licence
      | .mark => issued .mark
      | .useApproval | .borderApproval => issued .approval
    documentControl.expected doc o issued d =
      (((((o .forge).or (o .alter)).or (o .deal)).or (o .transfer)).or (o .lendOrRent),
       release.and d.not) := by
  have neutral (x : FactStatus) : FactStatus.negated.or x = x := by cases x <;> rfl
  cases doc <;> simp [documentControl, instruments, misuses, releaseClasses, neutral]

-- 狩猎证按许可证书核发放，错取批准文件会漏判未公开。
example : documentControl.expected .hunting (fun _ => .negated)
    (fun | .licence => .established | _ => .negated) .negated =
    (.negated, .established) := by decide

theorem wildlife_disclosure_pending (doc : Instrument) (o : Misuse → FactStatus) (i d : FactStatus) :
    (documentControl.expected doc o (fun _ => i) d).2 = .established ↔
      i = .established ∧ d = .negated := by
  cases doc <;> simp [documentControl, releaseClasses, FactStatus.and_eq_established_iff] <;>
    cases d <;> simp [FactStatus.not]

theorem wildlife_mark_transfer (act : Misuse) (d : FactStatus) :
    let occurrence := fun k => if k = act then FactStatus.established else FactStatus.negated
    documentControl.expected .mark occurrence (fun | .mark => .established | _ => .negated) d = (.established, d.not) ∧
    documentControl.expected .certificate occurrence (fun _ => .negated) d = (.established, .negated) := by
  cases act <;> cases d <;> decide

theorem wildlife_document_clear (doc : Instrument) (o : Misuse → FactStatus) (i d : FactStatus) :
    (documentControl.expected doc o (fun _ => i) d).1 = .negated ↔
      ∀ k, o k = .negated := by
  have h : doc ∈ instruments.expected := by cases doc <;> decide
  simp only [documentControl, h, ite_true, misuses, List.foldl, FactStatus.or_eq_negated_iff]
  constructor
  · rintro ⟨⟨⟨⟨⟨_, a⟩, b⟩, c⟩, e⟩, f⟩ k
    cases k <;> assumption
  · intro all
    simp [all]

example :
    let records := fun k => if k = ReleaseClass.approval then FactStatus.established else .negated
    let acts := fun _ : Misuse => FactStatus.negated
    (documentControl.expected .useApproval acts records .negated).2 = .established ∧
    (documentControl.expected .borderApproval acts records .negated).2 = .established := by decide

-- 分别校验主法源和跨款援引，防止条号改变而计算结果不变。
example :
    [animalAds.reading, productAds.reading, servicePurposes.reading, nationalMoves.reading,
     otherMoves.reading, quarantineMoves.reading, carriers.reading, approvers.reading,
     introduction.reading, instruments.reading, releaseClasses.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph)) =
    [(32, "1"), (32, "1"), (33, "1"), (34, "1"), (34, "2"), (34, "3"),
     (34, "4"), (37, "2"), (40, "1"), (42, "1"), (42, "2")] := by rfl

example :
    [borderTrade.reading, introduction.reading].map
      (fun r => r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [[(37, "1")], [(37, "1")]] := by rfl

end CnLaw.Semantics.WildlifeProtection.TradeControl
