import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国农产品质量安全法》冷链、产地标识与销售查验
2022-09-02 修订，2023-01-01 施行。第33、35、38、40、42至44条节选。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html

按同一批产品、同一次作业或销售取证。同一事实证据矛盾或不足记未定。
先核冷链与储运，再核售前形式、标明内容及线上双方，最后区分申请资格与专门标识。
肯定、否定只回答各处所问的问题，不给出整批放行或处罚结论。
-/
namespace CnLaw.Semantics.AgriProductQuality.OriginLabeling
open CnLaw CnLaw.Organization

@[legal_auxiliary "把三值列表合取改写为对原列表逐项量化。"]
private theorem everyMapped {α : Type} (xs : List α) (f : α → FactStatus) :
    FactStatus.all (xs.map f) = .established ↔ ∀ x ∈ xs, f x = .established := by
  simp [FactStatus.all_eq_established_iff]

@[legal_auxiliary "三值析取的肯定条件。"]
private theorem eitherKnown (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第33条第2款明列的检验检测检疫对象。 -/
@[legal_model, legal_non_action] inductive ColdObject where
  | produce | packaging | vehicle | environment
  deriving DecidableEq

@[legal_model] def coldObjects : LegalModel (List ColdObject) :=
  ⟨{ source := .inEdition ⟨"cn_05_038", "2022-09-02"⟩ 33 "2"
       "执行对冷链物流农产品及其包装、运输工具、作业环境等的检验检测检疫要求"
     methods := [.literal]
     conclusion := "逐类核对各自适用的要求，等字所及的其余对象另核。"
     scopeNote := "不推定每类对象均须接受相同的检查。" },
   [.produce, .packaging, .vehicle, .environment]⟩

@[legal_model] def coldTerms : LegalModel.EnumerationMapping coldObjects :=
  { entries := [("冷链物流农产品", [.produce]), ("包装", [.packaging]),
                ("运输工具", [.vehicle]), ("作业环境", [.environment])] }

@[legal_model] def coldChecks :
    LegalModel (FactStatus → (ColdObject → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 33 "2"
       "从事农产品冷链物流的生产经营者应当依照法律、法规和有关农产品质量安全标准，加强冷链技术创新与应用、质量安全控制，执行对冷链物流农产品及其包装、运输工具、作业环境等的检验检测检疫要求，保证冷链农产品质量安全。"
     methods := [.literal]
     conclusion := "核定冷链生产经营者后，明列及其他适用对象的要求须全部执行。"
     scopeNote := "仅核检验检测检疫这一环节。主体不匹配或不明时未定。"
     externalFacts := ["主体、逐类履行、其余要求均已履行或确认再无其他要求。"] },
   fun operator checked rest => if operator = .established then
     (FactStatus.all (coldObjects.expected.map checked)).and rest else .undetermined⟩

theorem cold_chain_checks_iff (o : FactStatus) (f : ColdObject → FactStatus) (r : FactStatus) :
    coldChecks.expected o f r = .established ↔
      o = .established ∧ (∀ x, f x = .established) ∧ r = .established := by
  have h (x : ColdObject) : x ∈ coldObjects.expected := by cases x <;> decide
  cases o <;> simp [coldChecks, FactStatus.and_eq_established_iff, everyMapped, h]

theorem cold_chain_open_tail (f : ColdObject → FactStatus) (h : ∀ x, f x = .established) :
    coldChecks.expected .established f .undetermined = .undetermined := by
  rw [show f = fun _ => .established from funext h]
  rfl

/-- 第35条第2款，同一储存或运输作业涉及的器具。 -/
@[legal_model, legal_non_action] inductive Gear where
  | container | tool | equipment
  deriving DecidableEq

@[legal_model] def gearList : LegalModel (List Gear) :=
  ⟨{ source := coldObjects.reading.source.atPosition 35 "2"
       "储存、运输农产品的容器、工具和设备应当安全、无害。"
     methods := [.literal]
     conclusion := "储存和运输均核查三类器具。"
     scopeNote := "按作业中实际使用的器具核定。" },
   [.container, .tool, .equipment]⟩

@[legal_model] def gearTerms : LegalModel.EnumerationMapping gearList :=
  { entries := [("容器", [.container]), ("工具", [.tool]), ("设备", [.equipment])] }

/-- 第一项核器具，第二项核是否发生禁混行为。 -/
@[legal_model] def handling :
    LegalModel ((Gear → FactStatus) → (Gear → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 35 "2"
       "储存、运输农产品的容器、工具和设备应当安全、无害。禁止将农产品与有毒有害物质一同储存、运输，防止污染农产品。"
     methods := [.literal]
     conclusion := "安全和无害须兼具。与有毒有害物质同储或同运即命中禁止，不要求污染结果。"
     scopeNote := "仅核农产品储运，器具条件与禁混行为分别输出。"
     externalFacts := ["每类所用器具是否均安全、均无害（确认未用则该类无欠缺）、同储、同运。"] },
   fun safe harmless stored moved =>
     (FactStatus.all (gearList.expected.map fun x => (safe x).and (harmless x)), stored.or moved)⟩

theorem produce_handling_iff (s h : Gear → FactStatus) (a b : FactStatus) :
    handling.expected s h a b = (.established, .negated) ↔
      (∀ x, s x = .established ∧ h x = .established) ∧ a = .negated ∧ b = .negated := by
  have mem (x : Gear) : x ∈ gearList.expected := by cases x <;> decide
  simp [handling, everyMapped, mem, FactStatus.and_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem produce_mixing_ban (s h : Gear → FactStatus) (a b : FactStatus) :
    (handling.expected s h a b).2 = .established ↔
      a = .established ∨ b = .established := eitherKnown a b

/-- 第38条，按本次销售核实任一适格身份，收购单位与个人分列。 -/
@[legal_model, legal_non_action] inductive Seller where
  | enterprise | cooperative | buyingUnit | buyingPerson
  deriving DecidableEq

@[legal_model] def sellers : LegalModel (List Seller) :=
  ⟨{ source := coldObjects.reading.source.atPosition 38 "1"
       "农产品生产企业、农民专业合作社以及从事农产品收购的单位或者个人销售的农产品"
     methods := [.literal]
     conclusion := "收购限定同时修饰单位和个人。"
     scopeNote := "不把仅销售自产产品的普通农户自动归入收购个人。" },
   [.enterprise, .cooperative, .buyingUnit, .buyingPerson]⟩

@[legal_model] def sellerTerms : LegalModel.EnumerationMapping sellers :=
  { entries := [("农产品生产企业", [.enterprise]), ("农民专业合作社", [.cooperative]),
                ("从事农产品收购的单位或者个人", [.buyingUnit, .buyingPerson])] }

/-- 核定属于应包装或附标情形后，检查销售前是否已完成相应形式。 -/
@[legal_model] def beforeSale :
    LegalModel (Option Seller → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 38 "1"
       "农产品生产企业、农民专业合作社以及从事农产品收购的单位或者个人销售的农产品，按照规定应当包装或者附加承诺达标合格证等标识的，须经包装或者附加标识后方可销售。"
     methods := [.literal]
     conclusion := "仅在主体及按规定须包装或附标的范围均已核实时，检查两条售前路径。"
     scopeNote := "不判定特定产品可任意换用形式。范围外或不明均不作放行判断。"
     externalFacts := ["主体（未核或不符为缺值）、适用规定、售前完成适用的包装、售前完成适用的附标。"] },
   fun who required packed marked => match who with
   | none => .undetermined
   | some s => if s ∈ sellers.expected ∧ required = .established then packed.or marked
               else .undetermined⟩

theorem produce_presale_iff (w : Option Seller) (r p m : FactStatus) :
    beforeSale.expected w r p m = .established ↔
      w ≠ none ∧ r = .established ∧ (p = .established ∨ m = .established) := by
  cases w with
  | none => simp [beforeSale]
  | some s =>
    have h : s ∈ sellers.expected := by cases s <;> decide
    cases r <;> simp [beforeSale, h, eitherKnown]

theorem produce_presale_unresolved (r p m : FactStatus) (s : Seller) :
    beforeSale.expected none r p m = .undetermined ∧
    beforeSale.expected (some s) .undetermined p m = .undetermined ∧
    beforeSale.expected (some s) .negated p m = .undetermined := by
  simp [beforeSale]

/-- 包装物或标识上明列的基础信息。添加剂名称另依使用事实核对。 -/
@[legal_model, legal_non_action] inductive Detail where
  | name | origin | producer | productionDate | shelfLife | grade
  deriving DecidableEq

@[legal_model] def details : LegalModel (List Detail) :=
  ⟨{ source := coldObjects.reading.source.atPosition 38 "1"
       "包装物或者标识上应当按照规定标明产品的品名、产地、生产者、生产日期、保质期、产品质量等级等内容"
     methods := [.literal]
     conclusion := "逐项核明列六项，等字保留其他内容。"
     scopeNote := "清点明列信息，不判定特定品种可否省略某项。" },
   [.name, .origin, .producer, .productionDate, .shelfLife, .grade]⟩

@[legal_model] def detailTerms : LegalModel.EnumerationMapping details :=
  { entries := [("品名", [.name]), ("产地", [.origin]), ("生产者", [.producer]),
                ("生产日期", [.productionDate]), ("保质期", [.shelfLife]), ("产品质量等级", [.grade])] }

@[legal_model] def labelCheck :
    LegalModel ((Detail → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 38 "1"
       "包装物或者标识上应当按照规定标明产品的品名、产地、生产者、生产日期、保质期、产品质量等级等内容；使用添加剂的，还应当按照规定标明添加剂的名称。"
     methods := [.literal]
     conclusion := "分别返回六项是否齐备和使用添加剂却未按规定标名的情形是否成立。"
     scopeNote := "限适用本句的包装物或标识，不以六项齐备推定全部合规。"
     externalFacts := ["逐项标明、使用添加剂、依规标明添加剂名称。"] },
   fun shown used named => (FactStatus.all (details.expected.map shown), used.and named.not)⟩

theorem produce_label_details (f : Detail → FactStatus) (u n : FactStatus) :
    (labelCheck.expected f u n).1 = .established ↔ ∀ x, f x = .established := by
  have h (x : Detail) : x ∈ details.expected := by cases x <;> decide
  simp [labelCheck, everyMapped, h]

theorem produce_additive_omission (f : Detail → FactStatus) (u n : FactStatus) :
    (labelCheck.expected f u n).2 = .established ↔ u = .established ∧ n = .negated := by
  simp only [labelCheck]
  cases u <;> cases n <;> decide

example : labelCheck.expected (fun x => if x = .origin then .negated else .established)
    .undetermined .negated = (.negated, .undetermined) := by decide

theorem produce_packed_missing_origin (s : Seller) (f : Detail → FactStatus)
    (missing : f .origin = .negated) (m u n : FactStatus) :
    beforeSale.expected (some s) .established .established m = .established ∧
    (labelCheck.expected f u n).1 ≠ .established := by
  refine ⟨(produce_presale_iff _ _ _ _).2 ⟨by simp, rfl, Or.inl rfl⟩, ?_⟩
  intro h
  exact FactStatus.noConfusion (missing.symm.trans ((produce_label_details f u n).1 h .origin))

/-- 第40条，同一平台交易分别审查销售方与平台方。 -/
@[legal_model] def online :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 40 "1"
       "农产品生产经营者通过网络平台销售农产品的，应当依照本法和《中华人民共和国电子商务法》、《中华人民共和国食品安全法》等法律、法规的规定，严格落实质量安全责任，保证其销售的农产品符合质量安全标准。网络平台经营者应当依法加强对农产品生产经营者的管理。"
     methods := [.literal]
     conclusion := "卖方须落实责任并保证达标。平台管理单独核对，不能互相替代。"
     scopeNote := "限网络平台销售农产品的交易。未核实对应身份时该方未定。不推导具体报告程序。"
     externalFacts := ["销售方为生产经营者、落实责任、产品达标、平台经营者身份、依法加强管理。"] },
   fun seller responsible standard platform managed =>
     (if seller = .established then responsible.and standard else .undetermined,
      if platform = .established then managed else .undetermined)⟩

theorem online_produce_both_iff (s r q p m : FactStatus) :
    online.expected s r q p m = (.established, .established) ↔
      s = .established ∧ r = .established ∧ q = .established ∧
      p = .established ∧ m = .established := by
  cases s <;> cases p <;> simp [online, FactStatus.and_eq_established_iff, and_assoc]

theorem online_produce_separation (r : FactStatus) :
    online.expected .established r .negated .established .established =
      (.negated, .established) ∧
    online.expected .established .established .established .undetermined r =
      (.established, .undetermined) := by
  cases r <;> exact ⟨rfl, rfl⟩

theorem online_produce_seller_result (s r q p m : FactStatus) :
    (online.expected s r q p m).1 =
      if s = .established then r.and q else .undetermined := rfl

theorem online_produce_platform_result (s r q p m : FactStatus) :
    (online.expected s r q p m).2 =
      if p = .established then m else .undetermined := rfl

-- 若平台未管理就否定卖方履责，第一项会误变为否定。
example : online.expected .established .established .established .established .negated =
    (.established, .negated) := rfl

/-- 第42条，申请条件与禁止冒用分开。第二项查是否发生冒用。 -/
@[legal_model] def qualityMark :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 42 "1"
       "农产品质量符合国家规定的有关优质农产品标准的，农产品生产经营者可以申请使用农产品质量标志。禁止冒用农产品质量标志。"
     methods := [.literal]
     conclusion := "特定主体达到优质标准可申请。禁止冒用不以申请资格欠缺为限。"
     scopeNote := "不推定已获准使用，也不从未申请反推冒用。"
     externalFacts := ["申请人身份、符合国家规定的有关优质标准、冒用事实。"] },
   fun operator premium misuse =>
     (if operator = .established then premium else .undetermined, misuse)⟩

theorem produce_mark_eligible_misuse (o q a : FactStatus) :
    qualityMark.expected o q a = (.established, .established) ↔
      o = .established ∧ q = .established ∧ a = .established := by
  cases o <;> simp [qualityMark]

theorem produce_mark_application_result (o q a : FactStatus) :
    (qualityMark.expected o q a).1 =
      if o = .established then q else .undetermined := rfl

theorem produce_mark_misuse_result (o q a : FactStatus) :
    (qualityMark.expected o q a).2 = a := rfl

-- 若用申请资格限制冒用认定，未达优质标准时第二项会误变为否定。
example : qualityMark.expected .established .negated .established =
    (.negated, .established) := rfl

/-- 第43条，只问转基因属性已核实且未依规标识的情形是否成立。 -/
@[legal_model] def bioLabelOmission : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 43 "1"
       "属于农业转基因生物的农产品，应当按照农业转基因生物安全管理的有关规定进行标识。"
     methods := [.literal]
     conclusion := "以农业转基因生物属性和未按规定标识共同识别遗漏。"
     scopeNote := "限农产品。不以普通产地信息代替专门标识。"
     externalFacts := ["农业转基因生物属性、是否按有关规定标识。"] },
   fun gm labelled => gm.and labelled.not⟩

theorem produce_bio_omission_iff (g l : FactStatus) :
    bioLabelOmission.expected g l = .established ↔ g = .established ∧ l = .negated := by
  cases g <;> cases l <;> decide

/-- 第44条的检疫附件。 -/
@[legal_model, legal_non_action] inductive Attachment where
  | mark | certificate
  deriving DecidableEq

@[legal_model] def attachments : LegalModel (List Attachment) :=
  ⟨{ source := coldObjects.reading.source.atPosition 44 "1"
       "应当附具检疫标志、检疫证明"
     methods := [.literal]
     conclusion := "标志和证明并列，逐项检查。"
     scopeNote := "仅列检疫附件，不含承诺达标合格证。" },
   [.mark, .certificate]⟩

@[legal_model] def attachmentTerms : LegalModel.EnumerationMapping attachments :=
  { entries := [("检疫标志", [.mark]), ("检疫证明", [.certificate])] }

@[legal_model] def quarantineOmission :
    LegalModel (FactStatus → (Attachment → FactStatus) → FactStatus) :=
  ⟨{ source := coldObjects.reading.source.atPosition 44 "1"
       "依法需要实施检疫的动植物及其产品，应当附具检疫标志、检疫证明。"
     methods := [.literal]
     conclusion := "依法须检疫且缺任一附件，即成立本项遗漏。"
     scopeNote := "限动植物及其产品，否定仅指该遗漏条件不成立。"
     externalFacts := ["是否依法须检疫、各附件是否附具。"] },
   fun required has => required.and (FactStatus.all (attachments.expected.map has)).not⟩

theorem produce_quarantine_omission_iff (r : FactStatus) (f : Attachment → FactStatus) :
    quarantineOmission.expected r f = .established ↔
      r = .established ∧ (f .mark = .negated ∨ f .certificate = .negated) := by
  change r.and ((f .mark).and ((f .certificate).and .established)).not = .established ↔ _
  cases r <;> cases f .mark <;> cases f .certificate <;> decide

/-- 同时满足两种适用条件时，完成一项不能消除另一项的遗漏。 -/
theorem produce_special_labels_independent (f : Attachment → FactStatus) :
    (bioLabelOmission.expected .established .established,
     quarantineOmission.expected .established f) = (.negated, .established) ↔
      f .mark = .negated ∨ f .certificate = .negated := by
  simp only [Prod.mk.injEq, produce_quarantine_omission_iff]
  simp [bioLabelOmission, FactStatus.not, FactStatus.established_and]

theorem produce_special_labels_pending (f : Attachment → FactStatus)
    (h : f .mark = .established) (u : f .certificate = .undetermined) :
    bioLabelOmission.expected .undetermined .negated = .undetermined ∧
    quarantineOmission.expected .established f = .undetermined := by
  change _ ∧ FactStatus.and .established ((f .mark).and ((f .certificate).and .established)).not = _
  rw [h, u]
  exact ⟨rfl, rfl⟩

-- 按原文顺序同时固定主引条款和全部辅引位置。
example :
    [coldObjects.reading, coldChecks.reading, gearList.reading, handling.reading,
     sellers.reading, beforeSale.reading, details.reading, labelCheck.reading,
     online.reading, qualityMark.reading, bioLabelOmission.reading,
     attachments.reading, quarantineOmission.reading].map (fun r =>
       let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
       (pos r.source, r.supporting.map fun t => pos t.source)) =
    [((33,"2"),[]), ((33,"2"),[]), ((35,"2"),[]), ((35,"2"),[]),
     ((38,"1"),[]), ((38,"1"),[]), ((38,"1"),[]), ((38,"1"),[]),
     ((40,"1"),[]), ((42,"1"),[]), ((43,"1"),[]), ((44,"1"),[]), ((44,"1"),[])] := rfl

end CnLaw.Semantics.AgriProductQuality.OriginLabeling
