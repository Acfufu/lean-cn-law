import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国食品安全法》标签、上市销售与食品推荐
2025年第三次修正，2025-12-01施行。第67、68、70至73条节选。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6bff4ef87291497fa72949e1fc88efb5.html

先核标签所需信息和载体，再核内容不符、销售警示及推荐方式。
一次只查同一对象、行为和时点。输入为核实后的事实状态，证据矛盾未解时填待核。
主体或对象未确认时不作个案判断。否定仅排除所查条件，不推出许可或免责。
-/

namespace CnLaw.Semantics.FoodSafety.LabelSales
open CnLaw CnLaw.Organization

/-- 专供对象和食品类别合并为适用事实。只有主要营养成分和对应含量都列明，才满足这两项要求。 -/
@[legal_model] def nutrition :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 67 "2"
        "专供婴幼儿和其他特定人群的主辅食品，其标签还应当标明主要营养成分及其含量。"
     methods := [.literal]
     conclusion := "专供对象和食品类别合并为适用事实。只有主要营养成分和对应含量都列明，才满足这两项要求。"
     scopeNote := "输出第二款本身的缺项条件，第三款另判。"
     externalFacts := ["是否属于本款专供主辅食品（按专供婴幼儿或其他特定人群核定）、主要营养成分是否列全、相应含量是否列全。"] },
   fun special nutrients amounts =>
     special.and (nutrients.and amounts).not⟩

theorem nutrition_omission (special nutrients amounts : FactStatus) :
    (nutrition.expected special nutrients amounts = .established ↔
      special = .established ∧ (nutrients = .negated ∨ amounts = .negated)) ∧
    (nutrition.expected special nutrients amounts = .negated ↔
      special = .negated ∨ (nutrients = .established ∧ amounts = .established)) := by
  cases special <;> cases nutrients <;> cases amounts <;> decide

/-- 国家标准优先。第二款的独立检查仍可由 nutrition 取得。 -/
@[legal_model] def nutritionReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 67 "3"
        "食品安全国家标准对标签标注事项另有规定的，从其规定。"
     methods := [.literal, .systematic]
     supporting := [⟨nutrition.reading.source, .relatedProvision, "所查事项为第二款的营养标注。"⟩]
     conclusion := "对同一事项有特别规定时使用该规定下的缺项判断，适用依据待核时不直接套用第二款。"
     scopeNote := "只查询专供主辅食品的营养标注，不推算具体标准。"
     externalFacts := ["第二款适用对象、成分、含量、国家标准另有规定、依该标准是否缺项。"] },
   fun special nutrients amounts overrideRule standardGap =>
     if special = .established then
       match overrideRule with
       | .established => standardGap
       | .negated => nutrition.expected special nutrients amounts
       | .undetermined => .undetermined
     else .undetermined⟩

theorem nutrition_standard_priority (s n a g : FactStatus) :
    nutritionReview.expected s n a .established g =
      (if s = .established then g else .undetermined) ∧
    nutritionReview.expected s n a .negated g =
      (if s = .established then nutrition.expected s n a else .undetermined) ∧
    nutritionReview.expected s n a .undetermined g = .undetermined := by
  cases s <;> simp [nutritionReview]

/-- 日期和批号满足其一即可，保质期独立必需。 -/
@[legal_model] def bulk :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 68 "1"
        "食品经营者销售散装食品，应当在散装食品的容器、外包装上标明食品的名称、生产日期或者生产批号、保质期以及生产经营者名称、地址、联系方式等内容。"
     methods := [.literal]
     conclusion := "日期和批号满足其一即可，保质期独立必需。"
     scopeNote := "只查容器、外包装上的时间和批次信息，不判其他项目或标注位置争议。"
     externalFacts := ["食品经营者销售散装食品、在所查法定位置标明生产日期、生产批号、保质期。"] },
   fun sale date batch life =>
     if sale = .established then ((date.or batch).and life).not else .undetermined⟩

theorem bulk_label_gap (sale date batch life : FactStatus) :
    (bulk.expected sale date batch life = .established ↔
      sale = .established ∧ ((date = .negated ∧ batch = .negated) ∨ life = .negated)) ∧
    (bulk.expected sale date batch life = .negated ↔
      sale = .established ∧ (date = .established ∨ batch = .established) ∧ life = .established) := by
  cases sale <;> cases date <;> cases batch <;> cases life <;> decide

/-- 食品添加剂须具备的载体。 -/
@[legal_model, legal_non_action] inductive Medium where
  | label
  | manual
  | packaging
  deriving DecidableEq

@[legal_model] def media : LegalModel (List Medium) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 70 "1"
        "食品添加剂应当有标签、说明书和包装。"
     methods := [.literal]
     conclusion := "标签、说明书和包装分别核实。"
     scopeNote := "限第一句列出的载体。" },
   [.label, .manual, .packaging]⟩

@[legal_model] def mediaTerms : LegalModel.EnumerationMapping media :=
  { entries := [("标签", [.label]), ("说明书", [.manual]), ("包装", [.packaging])] }

/-- 对各项缺失取三值析取。 -/
@[legal_model] def additive : LegalModel (FactStatus → (Medium → FactStatus) → FactStatus) :=
  ⟨{ source := media.reading.source
     methods := [.literal]
     conclusion := "三个载体缺少任一即有缺项，包装不能代替说明书。"
     scopeNote := "限载体有无，不判断记载内容。"
     externalFacts := ["产品属食品添加剂、具备标签、说明书、包装。"] },
   fun product present =>
     if product = .established then
       media.expected.foldr (fun k rest => (present k).not.or rest) .negated
     else .undetermined⟩

theorem additive_media_gap (product : FactStatus) (p : Medium → FactStatus) :
    (additive.expected product p = .established ↔
      product = .established ∧ (p .label = .negated ∨ p .manual = .negated ∨ p .packaging = .negated)) ∧
    (additive.expected product p = .negated ↔
      product = .established ∧ p .label = .established ∧ p .manual = .established ∧
        p .packaging = .established) := by
  simp only [additive, media, List.foldr]
  cases product <;> cases p .label <;> cases p .manual <;> cases p .packaging <;> decide

/-- 任一载体的内容与实物不符即触发本款禁售。 -/
@[legal_model] def marketBar :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 71 "3"
        "食品和食品添加剂与其标签、说明书的内容不符的，不得上市销售。"
     methods := [.literal]
     conclusion := "任一载体的内容与实物不符即触发本款禁售。"
     scopeNote := "缺少载体本身不作为内容不符的证据，未能比对时该项待核。"
     externalFacts := ["属于食品或食品添加剂、标签内容不符、说明书内容不符。"] },
   fun product labelDiff manualDiff =>
     if product = .established then labelDiff.or manualDiff else .undetermined⟩

theorem food_mismatch_bar (product labelDiff manualDiff : FactStatus) :
    (marketBar.expected product labelDiff manualDiff = .established ↔
      product = .established ∧ (labelDiff = .established ∨ manualDiff = .established)) ∧
    (marketBar.expected product labelDiff manualDiff = .negated ↔
      product = .established ∧ labelDiff = .negated ∧ manualDiff = .negated) := by
  cases product <;> cases labelDiff <;> cases manualDiff <;> decide

/-- 缺说明书已有载体缺项，但标签比对相符且说明书无法比对时，禁售条件仍待核。 -/
theorem additive_absence_vs_mismatch (pack : FactStatus) :
    additive.expected .established (fun
      | .label => .established
      | .manual => .negated
      | .packaging => pack) = .established ∧
    marketBar.expected .established .negated .undetermined = .undetermined ∧
    marketBar.expected .established .established .undetermined = .established := by
  cases pack <;> decide

/-- 同一标签可以同时有多种要求，逐类、逐项查询。 -/
@[legal_model, legal_non_action] inductive Notice where
  | sign
  | warning
  | precaution
  deriving DecidableEq

@[legal_model] def notices : LegalModel (List Notice) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 72 "1"
        "食品经营者应当按照食品标签标示的警示标志、警示说明或者注意事项的要求销售食品。"
     methods := [.literal]
     conclusion := "三类要求分别适用，不能任选一类遵守。"
     scopeNote := "限食品标签上的销售要求。" },
   [.sign, .warning, .precaution]⟩

@[legal_model] def noticeTerms : LegalModel.EnumerationMapping notices :=
  { entries := [("警示标志", [.sign]), ("警示说明", [.warning]), ("注意事项", [.precaution])] }

/-- 分开返回该项约束是否适用、该次销售是否违反该项约束。 -/
@[legal_model] def noticeSale :
    LegalModel (FactStatus → (Notice → FactStatus) → (Notice → FactStatus) →
      Notice → FactStatus × FactStatus) :=
  ⟨{ source := notices.reading.source
     methods := [.literal]
     conclusion := "标示决定该项要求是否适用，实际销售方式决定是否遵守。"
     scopeNote := "就每类中所查的具体要求逐项判断，不推断标签本身合规。"
     externalFacts := ["食品经营者销售食品、标签有该要求、销售方式与所查要求的内容相符（独立于是否标出）。"] },
   fun sale marked follows k =>
     if sale = .established ∧ k ∈ notices.expected then
       (marked k, (marked k).and (follows k).not)
     else (.undetermined, .undetermined)⟩

theorem food_notice_effect (sale : FactStatus) (m f : Notice → FactStatus) (k : Notice) :
    noticeSale.expected sale m f k =
      if sale = .established then
        (m k, if m k = .negated ∨ f k = .established then .negated
              else if m k = .established ∧ f k = .negated then .established else .undetermined)
      else (.undetermined, .undetermined) := by
  have hk : k ∈ notices.expected := by cases k <;> decide
  simp only [noticeSale, hk, and_true]
  cases sale <;> cases m k <;> cases f k <;> decide

/-- 遵守警示标志不消除违反另一注意事项的结果。 -/
theorem food_notices_coexist (m f : Notice → FactStatus)
    (a : m .sign = .established) (b : m .precaution = .established)
    (c : f .sign = .established) (d : f .precaution = .negated) :
    noticeSale.expected .established m f .sign = (.established, .negated) ∧
    noticeSale.expected .established m f .precaution = (.established, .established) := by
  simp [food_notice_effect, a, b, c, d]

/-- 收取费用与其他牟利方式择一即可，均须关联同一次向消费者推荐食品的行为。 -/
@[legal_model] def promotion :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 73 "2"
        "消费者组织不得以收取费用或者其他牟取利益的方式向消费者推荐食品。"
     methods := [.literal]
     conclusion := "收取费用与其他牟利方式择一即可，均须关联同一次向消费者推荐食品的行为。"
     scopeNote := "仅查消费者组织所受本句禁止，不判其他主体或广告内容。"
     externalFacts := ["消费者组织身份、向消费者推荐食品、拟用或实际采用的方式收费、该方式有其他牟利安排。"] },
   fun org recommend fee gain =>
     if org = .established then recommend.and (fee.or gain) else .undetermined⟩

theorem consumer_food_promotion (org recommend fee gain : FactStatus) :
    (promotion.expected org recommend fee gain = .established ↔
      org = .established ∧ recommend = .established ∧ (fee = .established ∨ gain = .established)) ∧
    (promotion.expected org recommend fee gain = .negated ↔
      org = .established ∧ (recommend = .negated ∨ (fee = .negated ∧ gain = .negated))) := by
  cases org <;> cases recommend <;> cases fee <;> cases gain <;> decide

-- 逐个锁定主引与辅引位置。
example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [nutrition.reading, nutritionReview.reading, bulk.reading, media.reading, additive.reading,
     marketBar.reading, notices.reading, noticeSale.reading, promotion.reading].map
      (fun r => (loc r.source, r.supporting.map (fun x => loc x.source))) =
    [((67,"2"), []), ((67,"3"), [(67,"2")]), ((68,"1"), []), ((70,"1"), []), ((70,"1"), []),
     ((71,"3"), []), ((72,"1"), []), ((72,"1"), []), ((73,"2"), [])] := by rfl

end CnLaw.Semantics.FoodSafety.LabelSales
