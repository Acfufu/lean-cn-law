import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《中华人民共和国增值税法》境内有偿交易与不征税项目

2024-12-25 通过，2026-01-01 施行。按第4条逐类定位，第6条排除，
最后核第3条的一笔境内有偿交易。适用分类已确定，各项事实仍可未定。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html
-/

namespace CnLaw.Semantics.ValueAddedTax.DomesticSupplies
open CnLaw CnLaw.Organization

/-- 依交易对象选择一种判断。每个地点或主体条件均以在境内为肯定。
不动产租赁归第二项，金融商品销售归第三项，二者不能再按第四项判断。 -/
@[legal_model, legal_non_action] inductive PlaceRule where
  | goods
  | fixedAsset
  | financial
  | other
  deriving DecidableEq

/-- 法条明列的是交易分类。地点及主体的证据状态在选定类别后另行输入。 -/
@[legal_model] def placeRules : LegalModel (List PlaceRule) :=
  ⟨{ source := .inEdition ⟨"cn_05_067", "2026-01-01"⟩ 4 "1" "在境内发生应税交易，是指下列情形："
     supporting := [
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 4 "1.1"
          "（一）销售货物的，货物的起运地或者所在地在境内；", .relatedProvision, "货物的两个地点。"⟩,
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 4 "1.2"
          "（二）销售或者租赁不动产、转让自然资源使用权的，不动产、自然资源所在地在境内；",
          .relatedProvision, "看标的所在地。"⟩,
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 4 "1.3"
          "（三）销售金融商品的，金融商品在境内发行，或者销售方为境内单位和个人；",
          .relatedProvision, "发行或销售方条件。"⟩,
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 4 "1.4"
          "（四）除本条第二项、第三项规定外，销售服务、无形资产的，服务、无形资产在境内消费，或者销售方为境内单位和个人。",
          .relatedProvision, "一般服务等的消费或销售方条件。"⟩]
     methods := [.literal]
     conclusion := "四项分别按货物、不动产或自然资源、金融商品、其余服务或无形资产取证。"
     scopeNote := "只列交易类别，不把待核证据列为一种法定交易。" },
   [.goods, .fixedAsset, .financial, .other]⟩

@[legal_model] def placeTerms : LegalModel.EnumerationMapping placeRules where
  entries := [("销售货物的", [.goods]),
              ("销售或者租赁不动产、转让自然资源使用权的", [.fixedAsset]),
              ("销售金融商品的", [.financial]),
              ("除本条第二项、第三项规定外，销售服务、无形资产的", [.other])]

/-- 确认交易分类之后，分别核对相关的境内联系。缺证时不默认否定。 -/
@[legal_model] structure PlaceEvidence where
  rule : PlaceRule
  /-- 货物的起运地。 -/
  dispatch : FactStatus := .undetermined
  /-- 货物、不动产或自然资源的所在地。 -/
  location : FactStatus := .undetermined
  /-- 金融商品的发行地。 -/
  issue : FactStatus := .undetermined
  /-- 其他服务和无形资产的消费地。 -/
  consumption : FactStatus := .undetermined
  /-- 销售方是否为境内单位或个人。 -/
  seller : FactStatus := .undetermined

@[legal_model] def domestic : LegalModel (PlaceEvidence → FactStatus) :=
  ⟨{ source := placeRules.reading.source
     supporting := placeRules.reading.supporting
     methods := [.literal]
     conclusion := "按交易类别选择地点规则。境内销售方可以独立满足第三、四项，不能替代第二项的所在地。"
     scopeNote := "只判断境内联系。消费地由外部依实施条例第4条核实，不能仅凭买方身份填写。"
     externalFacts := ["交易分类、标的所在地、起运地、发行地、消费地、销售方是否为境内单位或个人。"] },
   fun e => match e.rule with
     | .goods => e.dispatch.or e.location
     | .fixedAsset => e.location
     | .financial => e.issue.or e.seller
     | .other => e.consumption.or e.seller⟩

theorem fixed_location (e : PlaceEvidence) :
    domestic.expected {e with rule := .fixedAsset} = e.location := by
  rfl

/-- 每种二选一规则均只看对应的两项证据。任一成立就不再等待另一项。 -/
theorem alternative_places (a b : FactStatus) (e : PlaceEvidence) :
    let answer : FactStatus :=
      if a = .established ∨ b = .established then .established
      else if a = .negated ∧ b = .negated then .negated else .undetermined
    domestic.expected {e with rule := .goods, dispatch := a, location := b} = answer ∧
    domestic.expected {e with rule := .financial, issue := a, seller := b} = answer ∧
    domestic.expected {e with rule := .other, consumption := a, seller := b} = answer := by
  cases a <;> cases b <;> exact ⟨rfl, rfl, rfl⟩

/-- 每一项都针对本笔给付。员工工资须同时具备雇佣对象和报酬性质。 -/
@[legal_model] structure Receipts where
  /-- 员工向受雇单位或雇主提供服务取得工资、薪金。 -/
  wages : FactStatus
  /-- 行政事业性收费或政府性基金。 -/
  publicCharge : FactStatus
  /-- 依法征收、征用补偿。 -/
  taking : FactStatus
  /-- 存款利息。 -/
  depositInterest : FactStatus

@[legal_model] def excluded : LegalModel (Receipts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_067", "2026-01-01"⟩ 6 "1"
       "有下列情形之一的，不属于应税交易，不征收增值税："
     supporting := [
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 6 "1.1"
          "（一）员工为受雇单位或者雇主提供取得工资、薪金的服务；", .relatedProvision, "工资薪金服务。"⟩,
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 6 "1.2"
          "（二）收取行政事业性收费、政府性基金；", .relatedProvision, "特定收费和基金。"⟩,
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 6 "1.3"
          "（三）依照法律规定被征收、征用而取得补偿；", .relatedProvision, "法定补偿。"⟩,
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 6 "1.4"
          "（四）取得存款利息收入。", .relatedProvision, "仅存款利息。"⟩]
     methods := [.literal]
     conclusion := "任一排除情形确认即可认定本条不征税，全部排除后才可否定本条适用。"
     scopeNote := "只查第6条，不将不征税归为免税或零税率。"
     externalFacts := ["雇佣关系及工资、法定收费基金、征收征用和补偿、利息的存款属性。"] },
   fun x => (x.wages.or x.publicCharge).or (x.taking.or x.depositInterest)⟩

theorem exclusion_yes (x : Receipts) :
    excluded.expected x = .established ↔
      x.wages = .established ∨ x.publicCharge = .established ∨
      x.taking = .established ∨ x.depositInterest = .established := by
  simp only [excluded, FactStatus.or_eq_established_iff, or_assoc]

theorem exclusion_no (x : Receipts) :
    excluded.expected x = .negated ↔
      x.wages = .negated ∧ x.publicCharge = .negated ∧
      x.taking = .negated ∧ x.depositInterest = .negated := by
  simp only [excluded, FactStatus.or_eq_negated_iff, and_assoc]

theorem exclusion_pending (x : Receipts) :
    excluded.expected x = .undetermined ↔
      x.wages ≠ .established ∧ x.publicCharge ≠ .established ∧
      x.taking ≠ .established ∧ x.depositInterest ≠ .established ∧
      (x.wages = .undetermined ∨ x.publicCharge = .undetermined ∨
       x.taking = .undetermined ∨ x.depositInterest = .undetermined) := by
  rcases x with ⟨w,f,t,d⟩
  cases w <;> cases f <;> cases t <;> cases d <;> decide

/-- 适用于单位和个人已按第3条第2款识别的转让或提供服务行为，另查有偿性。
一笔的排除事由不能作用于同一主体的另一笔销售。 -/
@[legal_model] def ordinary : LegalModel (FactStatus → PlaceEvidence → Receipts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_067", "2026-01-01"⟩ 3 "1"
       "在中华人民共和国境内（以下简称境内）销售货物、服务、无形资产、不动产（以下称应税交易），以及进口货物的单位和个人（包括个体工商户），为增值税的纳税人，应当依照本法规定缴纳增值税。"
     supporting := [
       ⟨.inEdition ⟨"cn_05_067", "2026-01-01"⟩ 3 "2"
          "销售货物、服务、无形资产、不动产，是指有偿转让货物、不动产的所有权，有偿提供服务，有偿转让无形资产的所有权或者使用权。",
          .relatedProvision, "按相应的转让或服务类型查有偿性。"⟩,
       ⟨domestic.reading.source, .relatedProvision, "依第4条分项判断境内联系。"⟩,
       ⟨excluded.reading.source, .relatedProvision, "依第6条排除不征税事项。"⟩]
     methods := [.literal, .systematic]
     conclusion := "境内且有偿且不属第6条的已分类交易，满足这三条规定的普通销售条件。"
     scopeNote := "仅核第3、4、6条。肯定结果仍须另查符合规定的资产重组等特别不征税情形，不能直接认定最终应税。否定本途径仍须另查第5条视同交易及进口。"
     externalFacts := ["转让货物或不动产所有权、提供服务、转让无形资产所有权或使用权的定性，以及有偿性。"] },
   fun paid place x => (paid.and (domestic.expected place)).and (excluded.expected x).not⟩

theorem ordinary_yes (p : FactStatus) (s : PlaceEvidence) (x : Receipts) :
    ordinary.expected p s x = .established ↔
      p = .established ∧ domestic.expected s = .established ∧
      x.wages = .negated ∧ x.publicCharge = .negated ∧
      x.taking = .negated ∧ x.depositInterest = .negated := by
  simp only [ordinary, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    exclusion_no, and_assoc]

theorem ordinary_no (p : FactStatus) (s : PlaceEvidence) (x : Receipts) :
    ordinary.expected p s x = .negated ↔
      p = .negated ∨ domestic.expected s = .negated ∨
      x.wages = .established ∨ x.publicCharge = .established ∨
      x.taking = .established ∨ x.depositInterest = .established := by
  simp only [ordinary, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    exclusion_yes, or_assoc]

theorem ordinary_pending (p : FactStatus) (s : PlaceEvidence) (x : Receipts) :
    ordinary.expected p s x = .undetermined ↔
      p ≠ .negated ∧ domestic.expected s ≠ .negated ∧ excluded.expected x ≠ .established ∧
      (p = .undetermined ∨ domestic.expected s = .undetermined ∨
        excluded.expected x = .undetermined) := by
  simp only [ordinary]
  cases p <;> cases domestic.expected s <;> cases excluded.expected x <;> decide

/-- 境内销售方对境外不动产出租和第4条第4项其他服务产生不同结果。 -/
theorem overseas_lease_vs_service (x : Receipts) (h : excluded.expected x = .negated) :
    ordinary.expected .established {rule := .fixedAsset, location := .negated, seller := .established} x = .negated ∧
    ordinary.expected .established {rule := .other, consumption := .negated, seller := .established} x = .established := by
  simp only [ordinary, h]
  decide

/-- 无论地点事实是否已核清，工资薪金服务均被排除。 -/
theorem wages_override (p : FactStatus) (s : PlaceEvidence) (x : Receipts)
    (h : x.wages = .established) : ordinary.expected p s x = .negated :=
  (ordinary_no p s x).2 (.inr (.inr (.inl h)))

end CnLaw.Semantics.ValueAddedTax.DomesticSupplies
