import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国畜牧法》种畜禽进口、交易凭证与运输检查
2022-10-30 修订，2023-03-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_a0ccfd3dfa904c05833fbf9733c0f62d.html

按业务顺序查第32、30、33、63、64、51条。每次就同一批次、同一环节核实。
除显式输入的适用范围外，各函数只问该环节列出的条件。证据冲突的单项填未定。
不据局部条件推定批准、整体交易合法或具体处罚。
-/

namespace CnLaw.Semantics.AnimalHusbandry.TradeQuarantine
open CnLaw CnLaw.Organization

/-! ## 申请材料与首次进口的追加要求 -/

/-- 同一申请时点，持证与因无种畜禽而未获证不能同时成立。 -/
@[legal_model] def application :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 32 "1" "申请进口种畜禽的，应当持有种畜禽生产经营许可证。因没有种畜禽而未取得种畜禽生产经营许可证的，应当提供省、自治区、直辖市人民政府农业农村主管部门的说明文件。"
     methods := [.literal]
     conclusion := "通常持证。因没有种畜禽而未取得许可证时，核查省级农业农村主管部门的说明文件。"
     scopeNote := "仅核申请进口种畜禽的这一组材料，不推断批准文件效力。"
     externalFacts := ["持证、因没有种畜禽而未获证、已提供法定说明文件。"] },
   fun licensed reason document =>
     if licensed = .established ∧ reason = .established then .undetermined
     else licensed.or (reason.and document)⟩

theorem unlicensed_documents (r d : FactStatus) :
    application.expected .negated r d = .established ↔
      r = .established ∧ d = .established := by
  cases r <;> cases d <;> decide

theorem licence_conflict (d : FactStatus) :
    application.expected .established .established d = .undetermined ∧
    application.expected .established .negated d = .established := by
  cases d <;> decide

/-- 评估是否进行和技术要求是否符合，分别取证。 -/
@[legal_model] def importChecks :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 32 "2" "进口的种畜禽应当符合国务院农业农村主管部门规定的技术要求。首次进口的种畜禽还应当由国家畜禽遗传资源委员会进行种用性能的评估。"
     methods := [.literal]
     conclusion := "技术要求普遍适用，首次进口还须委员会评估种用性能。"
     scopeNote := "只核进口种畜禽的这两项，不加评估结论或先后顺序条件。"
     externalFacts := ["符合国务院农业农村主管部门规定的技术要求、首次进口、国家畜禽遗传资源委员会已作种用性能评估。"] },
   fun technical first assessed => technical.and (first.not.or assessed)⟩

theorem import_checks_iff (t f a : FactStatus) :
    importChecks.expected t f a = .established ↔
      t = .established ∧ (f = .negated ∨ a = .established) := by
  cases t <;> cases f <;> cases a <;> decide

theorem missing_assessment (f : FactStatus) :
    importChecks.expected .established f .negated = f.not := by
  cases f <;> rfl

/-! ## 销售时随附的文件和向购买者提供的资料 -/

/-- 第三个事实专指本次销售对象属于种畜，不能由种畜禽身份直接推出。 -/
@[legal_model] def breedingPapers :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 30 "1" "销售种畜禽时，应当附具种畜禽场出具的种畜禽合格证明、动物卫生监督机构出具的检疫证明，销售的种畜还应当附具种畜禽场出具的家畜系谱。"
     methods := [.literal]
     conclusion := "两证共需，家畜系谱只对销售的种畜追加。"
     scopeNote := "限种畜禽销售，单查附具文件，不判断种用标准。"
     externalFacts := ["附种畜禽场合格证明、附动物卫生监督机构检疫证明、属于种畜、附种畜禽场家畜系谱。"] },
   fun quality quarantine livestock pedigree =>
     (quality.and quarantine).and (livestock.not.or pedigree)⟩

theorem breeding_papers_iff (c q l p : FactStatus) :
    breedingPapers.expected c q l p = .established ↔
      (c = .established ∧ q = .established) ∧ (l = .negated ∨ p = .established) := by
  simp only [breedingPapers, FactStatus.and_eq_established_iff]
  have hp : l.not.or p = .established ↔ l = .negated ∨ p = .established := by
    cases l <;> cases p <;> decide
  rw [hp]

theorem pedigree_boundary (l : FactStatus) :
    breedingPapers.expected .established .established l .negated = l.not := by
  cases l <;> rfl

@[legal_model, legal_non_action] inductive BuyerItem where
  | performance
  | immunisation
  | husbandry
  | advice
  | quarantine
  deriving DecidableEq, Repr

@[legal_model] def buyerItems : LegalModel (List BuyerItem) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 33 "1" "销售商品代仔畜、雏禽的，应当向购买者提供其销售的商品代仔畜、雏禽的主要生产性能指标、免疫情况、饲养技术要求和有关咨询服务，并附具动物卫生监督机构出具的检疫证明。"
     methods := [.literal]
     conclusion := "向购买者提供的四项内容和随附检疫证明分别核对。"
     scopeNote := "仅限销售商品代仔畜、雏禽。" },
   [.performance, .immunisation, .husbandry, .advice, .quarantine]⟩

@[legal_model] def buyerTerms : LegalModel.EnumerationMapping buyerItems where
  entries := [("主要生产性能指标", [.performance]), ("免疫情况", [.immunisation]),
    ("饲养技术要求", [.husbandry]), ("有关咨询服务", [.advice]),
    ("动物卫生监督机构出具的检疫证明", [.quarantine])]

@[legal_model] def buyerDelivery :
    LegalModel (FactStatus → (BuyerItem → FactStatus) → FactStatus) :=
  ⟨{ buyerItems.reading with
     conclusion := "确认属于该类销售后，四项提供与一项附证须齐备。"
     externalFacts := ["销售对象适格、各项实际提供或附具情况。"] },
   fun sale check =>
     if sale = .established then FactStatus.all (buyerItems.expected.map check)
     else .undetermined⟩

theorem buyer_delivery_iff (sale : FactStatus) (check : BuyerItem → FactStatus) :
    buyerDelivery.expected sale check = .established ↔
      sale = .established ∧ ∀ i, check i = .established := by
  cases sale <;> simp [buyerDelivery, FactStatus.all_eq_established_iff]
  constructor
  · intro h i
    apply h
    cases i <;> simp [buyerItems]
  · intro h i _
    exact h i

example : buyerDelivery.expected .established
    (fun i => if i = .advice then .negated else .established) = .negated := by decide

/-! ## 交易条件与种畜禽销售 -/

@[legal_model] def tradeStandards : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 63 "1" "进行交易的畜禽应当符合农产品质量安全标准和国务院有关部门规定的技术要求。"
     methods := [.literal]
     conclusion := "质量安全标准和技术要求均须符合。"
     scopeNote := "只查进行交易的畜禽，不判断标识。"
     externalFacts := ["符合农产品质量安全标准、符合国务院有关部门规定的技术要求。"] },
   fun quality technical => quality.and technical⟩

@[legal_model] def markBan : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 63 "2" "国务院农业农村主管部门规定应当加施标识而没有标识的畜禽，不得销售、收购。"
     methods := [.literal]
     conclusion := "应加标识且没有标识时，销售、收购均受禁止。"
     scopeNote := "仅判断该项禁令，标识真伪另查。"
     externalFacts := ["国务院农业农村主管部门规定应加标识、实际有标识。"] },
   fun required present => required.and present.not⟩

theorem standards_and_ban (q t r m : FactStatus) :
    (tradeStandards.expected q t = .established ∧ markBan.expected r m = .established) ↔
      (q = .established ∧ t = .established) ∧ r = .established ∧ m = .negated := by
  simp only [tradeStandards, markBan, FactStatus.and_eq_established_iff]
  cases m <;> simp [FactStatus.not]

theorem missing_mark (r : FactStatus) :
    markBan.expected r .negated = r ∧ markBan.expected r .established = .negated := by
  cases r <;> decide

/-- 对同一笔种畜禽销售分别核查附证和标识禁令。 -/
@[legal_model] def saleChecks :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := markBan.reading.source
     supporting := [⟨breedingPapers.reading.source, .relatedProvision, "另核种畜禽销售文件。"⟩]
     methods := [.systematic]
     conclusion := "种畜禽文件齐备不能替代畜禽标识，已有标识也不补足检疫证明。"
     scopeNote := "仅核同时属于交易畜禽和种畜禽的销售，不将活体的标识要求推及遗传材料。"
     externalFacts := ["合格证明、检疫证明、属种畜、家畜系谱、应加标识、有标识，均按相应条款核实。"] },
   fun c q l p r m => (breedingPapers.expected c q l p, markBan.expected r m)⟩

theorem sale_checks_papers (c q l p r m : FactStatus) :
    (saleChecks.expected c q l p r m).1 = breedingPapers.expected c q l p := by
  rfl

theorem sale_checks_mark_ban (c q l p r m : FactStatus) :
    (saleChecks.expected c q l p r m).2 = markBan.expected r m := by
  rfl

-- 六项均成立时，交换两列会得到（否，是），两列都取文件判断会得到（是，是）。
example : saleChecks.expected .established .established .established .established
    .established .established = (.established, .negated) := by
  apply Prod.ext
  · rw [sale_checks_papers]
    exact (breeding_papers_iff _ _ _ _).2 ⟨⟨rfl, rfl⟩, Or.inr rfl⟩
  · rw [sale_checks_mark_ban]
    exact (missing_mark .established).2

theorem papers_with_ban (l : FactStatus) :
    saleChecks.expected .established .established l .established .established .negated =
      (.established, .established) := by
  cases l <;> rfl

theorem mark_cannot_replace_quarantine (r c l p : FactStatus) :
    saleChecks.expected c .negated l p r .established = (.negated, .negated) := by
  cases r <;> cases c <;> rfl

/-! ## 运输中的照护、检查和蜂群重复检疫 -/

@[legal_model] def transport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 64 "1" "运输畜禽，应当符合法律、行政法规和国务院农业农村主管部门规定的动物防疫条件，采取措施保护畜禽安全，并为运输的畜禽提供必要的空间和饲喂饮水条件。"
     methods := [.literal]
     conclusion := "防疫、安全措施、必要空间和饲喂饮水条件须同时具备。"
     scopeNote := "限畜禽运输，防疫条件需另据适用规范核定。"
     externalFacts := ["符合法定防疫条件、已采取安全措施、必要空间、饲喂条件、饮水条件。"] },
   fun prevention safety space feed water =>
     FactStatus.all [prevention, safety, space, feed, water]⟩

theorem transport_iff (d s p f w : FactStatus) :
    transport.expected d s p f w = .established ↔
      d = .established ∧ s = .established ∧ p = .established ∧
      f = .established ∧ w = .established := by
  simp [transport, FactStatus.all, FactStatus.and_eq_established_iff]

@[legal_model] def inspection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 64 "2" "有关部门对运输中的畜禽进行检查，应当有法律、行政法规的依据。"
     methods := [.literal]
     conclusion := "有关部门检查运输中的畜禽须能在法律或行政法规中找到依据。"
     scopeNote := "只核依据层级，不据此认定检查程序合法。"
     externalFacts := ["属于有关部门对运输中畜禽的检查、法律依据、行政法规依据。"] },
   fun applicable law regulation =>
     if applicable = .established then law.or regulation else .undetermined⟩

theorem inspection_iff (a l r : FactStatus) :
    inspection.expected a l r = .established ↔
      a = .established ∧ (l = .established ∨ r = .established) := by
  cases a <;> cases l <;> cases r <;> decide

/-- 输出分别为凭规定格式的证明运输、有效期内禁止重复检疫。 -/
@[legal_model] def beeTransit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_037", "2023-03-01"⟩ 51 "2" "养蜂生产者在国内转地放蜂，凭国务院农业农村主管部门统一格式印制的检疫证明运输蜂群，在检疫证明有效期内不得重复检疫。"
     methods := [.literal]
     conclusion := "分别核凭证运输和该证明有效期内的重复检疫禁令。"
     scopeNote := "有效期由外部核定。未确认凭该证运输时不推断能否重复检疫。"
     externalFacts := ["养蜂生产者在国内转地放蜂运输蜂群、凭规定格式检疫证明运输、处于该证有效期内。"] },
   fun applicable paper current =>
     if applicable = .established then
       (paper, if paper = .established then current else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem repeat_ban_iff (a p v : FactStatus) :
    (beeTransit.expected a p v).2 = .established ↔
      a = .established ∧ p = .established ∧ v = .established := by
  cases a <;> cases p <;> cases v <;> decide

theorem bee_transit_with_certificate (v : FactStatus) :
    beeTransit.expected .established .established v = (.established, v) := by
  rfl

-- 已过期时第二列为否定，不能与有效期未核实时的待核混同。
example : beeTransit.expected .established .established .negated =
    (.established, .negated) := bee_transit_with_certificate .negated

theorem uncertain_paper (v : FactStatus) :
    beeTransit.expected .established .undetermined v = (.undetermined, .undetermined) ∧
    beeTransit.expected .established .negated v = (.negated, .undetermined) := by
  cases v <;> decide

theorem outside_scope (a b c l r : FactStatus) (ha : a ≠ .established)
    (hb : b ≠ .established) (hc : c ≠ .established) (f : BuyerItem → FactStatus) :
    inspection.expected a l r = .undetermined ∧
    beeTransit.expected b l r = (.undetermined, .undetermined) ∧
    buyerDelivery.expected c f = .undetermined := by
  simp [inspection, beeTransit, buyerDelivery, ha, hb, hc]

example : beeTransit.expected .established .established .undetermined =
    (.established, .undetermined) := by decide

-- 防止相邻条款错引，并核对销售联查所用的两处依据。
example :
    ([application.reading.source, importChecks.reading.source, breedingPapers.reading.source,
      buyerItems.reading.source, tradeStandards.reading.source, markBan.reading.source,
      saleChecks.reading.source, transport.reading.source, inspection.reading.source,
      beeTransit.reading.source] ++ saleChecks.reading.supporting.map (·.source)).map
        (fun s => (s.provision.article, s.provision.paragraph)) =
      [(32, "1"), (32, "2"), (30, "1"), (33, "1"), (63, "1"), (63, "2"),
       (63, "2"), (64, "1"), (64, "2"), (51, "2"), (30, "1")] := by
  rfl

end CnLaw.Semantics.AnimalHusbandry.TradeQuarantine
