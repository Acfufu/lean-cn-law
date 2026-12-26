import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.PBOCLiability

/-!
# 《中华人民共和国中国人民银行法》第42、43条假币案件的公安处罚上限审查

2003-12-27 修正，2004-02-01 施行。逐字对照主席令第十二号所附重公布全文
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201710/t20171014_780674.html
及 corpus/national/cn_05_023/articles/ 第042、043条。版别键取固定语料的修正日。
复用 PBOCLiability 的刑行分流。一次审查限同一条下有共同刑事评价的一组行为。
-/

namespace CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.CounterfeitReview

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel
open CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.PBOCLiability

/-- 一个具体事实假设中，该行为是否发生及发生时对伪造、变造性质的认识。 -/
@[legal_model, legal_non_action] inductive Act where
  | absent | unaware | aware
  deriving DecidableEq, Repr

-- 三值编码一个具体假设中的事实，不能将未查明的行为或认识填成 absent 或 unaware。
attribute [legal_auxiliary "假设该行为未发生，用于排除该行为路径"] Act.absent
attribute [legal_auxiliary "假设行为发生但当时不知情，保留购买两读法的差异"] Act.unaware
attribute [legal_auxiliary "假设行为发生且当时知情，具体法定明知条件由 Clause 按行为分别映射"] Act.aware

/-- 仅就公安分支检查两项上限。零通过数值比较不表示可以免处或单处。 -/
@[legal_model] def withinCaps (days fen : Nat) : PoliceSanctionOutcome → Bool
  | .policeAdmin d f => decide (days ≤ d ∧ fen ≤ f)
  | _ => false

/-- 首个情形保证非空。其余情形与首个情形地位相同，逐个保留事实间的关联。 -/
@[legal_model] structure Alternatives (α : Type) where
  first : α
  rest : List α

@[legal_model] def assess {α : Type} (xs : Alternatives α) (route : α → PoliceSanctionOutcome)
    (days fen : Nat) : FactStatus :=
  let check := fun x => withinCaps days fen (route x)
  if xs.rest.all (fun x => check x == check xs.first) then
    FactStatus.ofBool (check xs.first)
  else .undetermined

@[legal_model] structure Supply where
  makeOrAlter : Bool
  sell : Bool
  transport : Act
  crime : Bool

@[legal_model] def supplyRoute (s : Supply) : PoliceSanctionOutcome :=
  art42CounterfeitSupplyLiability.expected s.makeOrAlter s.sell
    (s.transport != .absent) (s.transport == .aware) s.crime

@[legal_model] structure Demand where
  purchase : Act
  possession : Act
  use : Act
  crime : Bool

/-- 购买时的认识单独判断。另有明知持有或使用时，两读法均涵盖该独立行为。 -/
@[legal_model] def demandRoute (requireKnowledge : Bool) (s : Demand) : PoliceSanctionOutcome :=
  if s.possession == .aware || s.use == .aware then
    art43CounterfeitDemandLiability.expected requireKnowledge false true true s.crime
  else
    art43CounterfeitDemandLiability.expected requireKnowledge (s.purchase != .absent)
      false (s.purchase == .aware) s.crime

@[legal_model] def supplyReview : LegalModel (Alternatives Supply → Nat → Nat → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_023", "2003-12-27"⟩ (.ordinary 42) "1"
    "伪造、变造人民币，出售伪造、变造的人民币，或者明知是伪造、变造的人民币而运输，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，由公安机关处十五日以下拘留、一万元以下罚款。").literalModel
    "伪造、变造、出售或明知运输，尚不构成犯罪且拟拘留和罚款均未超上限，才通过本条筛查。"
    "所有备选均通过记成立，均不通过记否定，结论相异记未定。只筛公安分支和上限。"
    (fun xs => assess xs supplyRoute)
    (externalFacts := ["提供涵盖全部待定可能的非空事实集合，包括运输时认识和犯罪认定。"])

@[legal_model] def demandReview : LegalModel (Bool → Alternatives Demand → Nat → Nat → FactStatus) :=
  ⟨{ source := SourceText.inEdition ⟨"cn_05_023", "2003-12-27"⟩ (.ordinary 43) "1"
       "购买伪造、变造的人民币或者明知是伪造、变造的人民币而持有、使用，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，由公安机关处十五日以下拘留、一万元以下罚款。"
     methods := [.literal, .systematic]
     conclusion := "分别考察购买、持有及使用时的认识，非罪时核对公安机关拘留日数及罚款金额（分）的包含上限。"
     scopeNote := "两种购买读法各自对全部情形求一致意见。通过只表明本条公安分支及双上限相容。"
     assumptions := ["沿用第43条既有候选读法，false 按句法，true 要求购买时也明知。"]
     externalFacts := ["由外部完整列出可能情形，包括各行为时认识、是否构成犯罪，不预选解释。"] },
   fun r xs => assess xs (demandRoute r)⟩

/-- 任一确定结论当且仅当每个可能事实均支持该结论，包括否定结论。 -/
theorem assess_consensus_iff {α : Type} (xs : Alternatives α)
    (route : α → PoliceSanctionOutcome) (d f : Nat) (b : Bool) :
    assess xs route d f = FactStatus.ofBool b ↔
      ∀ x ∈ xs.first :: xs.rest, withinCaps d f (route x) = b := by
  by_cases h : withinCaps d f (route xs.first) = true <;> cases b <;>
    simp [assess, h, List.all_eq_true, FactStatus.ofBool] <;> split <;> simp_all

theorem art42_proposal_iff (xs : Alternatives Supply) (d f : Nat) :
    supplyReview.expected xs d f = .established ↔
      ∀ s ∈ xs.first :: xs.rest,
        (s.makeOrAlter ∨ s.sell ∨ s.transport = .aware) ∧
        s.crime = false ∧ d ≤ 15 ∧ f ≤ 1000000 := by
  refine (assess_consensus_iff xs supplyRoute d f true).trans ?_
  apply forall_congr'
  intro s
  apply forall_congr'
  intro _
  obtain ⟨m, v, t, c⟩ := s
  cases m <;> cases v <;> cases t <;> cases c <;>
    simp [supplyRoute, art42CounterfeitSupplyLiability, withinCaps]

theorem art43_proposal_iff (r : Bool) (xs : Alternatives Demand) (d f : Nat) :
    demandReview.expected r xs d f = .established ↔
      ∀ s ∈ xs.first :: xs.rest,
        (s.purchase = .aware ∨ (r = false ∧ s.purchase = .unaware) ∨
          s.possession = .aware ∨ s.use = .aware) ∧
        s.crime = false ∧ d ≤ 15 ∧ f ≤ 1000000 := by
  refine (assess_consensus_iff xs (demandRoute r) d f true).trans ?_
  apply forall_congr'
  intro s
  apply forall_congr'
  intro _
  by_cases h : s.possession = .aware ∨ s.use = .aware
  · cases hc : s.crime <;>
      simp [demandRoute, h, hc, art43CounterfeitDemandLiability, withinCaps]
  · cases hp : s.purchase <;> cases r <;> cases hc : s.crime <;>
      simp [demandRoute, h, hc, hp, art43CounterfeitDemandLiability, withinCaps]


/-- 任何一个维度超限即足以排除全部方案，无须确定其余事实或选择购买读法。 -/
theorem either_excess_excludes (s : Alternatives Supply) (t : Alternatives Demand)
    (r : Bool) (d f : Nat) (h : 15 < d ∨ 1000000 < f) :
    supplyReview.expected s d f = .negated ∧
    demandReview.expected r t d f = .negated := by
  have hn : ¬(d ≤ 15 ∧ f ≤ 1000000) := by omega
  constructor
  · apply (assess_consensus_iff s supplyRoute d f false).mpr
    intro x _
    unfold supplyRoute art42CounterfeitSupplyLiability
    dsimp only
    split
    · rfl
    · split <;> simp [withinCaps, hn]
  · apply (assess_consensus_iff t (demandRoute r) d f false).mpr
    intro x _
    have aux (b k p : Bool) :
        withinCaps d f (art43CounterfeitDemandLiability.expected r b p k x.crime) = false := by
      unfold art43CounterfeitDemandLiability
      dsimp only
      split <;> split <;> first | rfl | (split <;> simp [withinCaps, hn])
    unfold demandRoute
    split <;> apply aux

/-- 售卖已成立时运输认识无关。犯罪认定若仍有两种可能，界内方案保留未定。 -/
theorem art42_sale_crime_open (t : Act) (d f : Nat) (hd : d ≤ 15) (hf : f ≤ 1000000) :
    supplyReview.expected ⟨⟨false, true, t, false⟩, [⟨false, true, t, true⟩]⟩ d f =
      .undetermined := by
  have hh : d ≤ 15 ∧ f ≤ 1000000 := ⟨hd, hf⟩
  change assess _ supplyRoute _ _ = _
  simp [assess, supplyRoute, art42CounterfeitSupplyLiability, withinCaps, hh]

/-- 不知情购买后才知情持有，足以消除仅由购买读法产生的分歧。 -/
theorem art43_later_knowledge (r : Bool) (d f : Nat) (hd : d ≤ 15) (hf : f ≤ 1000000) :
    demandReview.expected r ⟨⟨.unaware, .aware, .absent, false⟩, []⟩ d f = .established := by
  rw [art43_proposal_iff]
  simp [hd, hf]

theorem art43_purchase_open :
    let xs : Alternatives Demand :=
      ⟨⟨.aware, .absent, .absent, false⟩, [⟨.unaware, .absent, .absent, false⟩]⟩
    demandReview.expected false xs 15 1000000 = .established ∧
    demandReview.expected true xs 15 1000000 = .undetermined := by decide

-- 仅不知情购买时两读法分歧。若明知购买只与犯罪成立同时出现，
-- 则不能把该明知与另一情形的非罪拼成可处罚的事实。
example :
    let a : Demand := ⟨.unaware, .absent, .absent, false⟩
    let b : Demand := ⟨.aware, .absent, .absent, true⟩
    demandReview.expected false ⟨a, []⟩ 15 1000000 = .established ∧
    demandReview.expected true ⟨a, []⟩ 15 1000000 = .negated ∧
    demandReview.expected false ⟨a, [b]⟩ 15 1000000 = .undetermined ∧
    demandReview.expected true ⟨a, [b]⟩ 15 1000000 = .negated := by decide

theorem art42_transport_limits :
    let xs : Alternatives Supply := ⟨⟨false, false, .aware, false⟩, []⟩
    supplyReview.expected xs 15 1000000 = .established ∧
    supplyReview.expected xs 16 1000000 = .negated ∧
    supplyReview.expected xs 15 1000001 = .negated ∧
    supplyReview.expected ⟨⟨false, false, .unaware, false⟩, []⟩ 15 1000000 = .negated := by
  decide

/-! ## 每条均为一款。主体按抽取的行为人核对，公安机关另作处罚机关。 -/

/-- 两款的构成条件、刑行分流、处罚机关和数量限制。两条的行为条件按整段前提核对。 -/
@[legal_model, legal_non_action] inductive Clause where
  | makeOrAlter | sale | knowingTransport
  | purchase | knowingPossession | knowingUse
  | criminal | noncriminal | police
  | detentionDaysAtMost (days : Nat)
  | fineFenAtMost (fen : Nat)
  deriving DecidableEq, Repr

@[legal_model] def supplyClauses : LegalModel (List Clause) :=
  supplyReview.reading.source.literalModel
    "第42条三类行为与刑事、公安两条分流，公安分支分别限定日数和金额。"
    "购买、持有和使用另见第43条。"
    [.makeOrAlter, .sale, .knowingTransport, .criminal, .noncriminal, .police,
      .detentionDaysAtMost 15, .fineFenAtMost 1000000]

@[legal_model] def demandClauses : LegalModel (List Clause) :=
  demandReview.reading.source.literalModel
    "第43条购买和明知持有、使用的刑事与公安分流，公安分支有两项上限。"
    "购买是否也要求明知交由 demandReview 的两种读法分别审查。"
    [.purchase, .knowingPossession, .knowingUse, .criminal, .noncriminal, .police,
      .detentionDaysAtMost 15, .fineFenAtMost 1000000]

@[legal_model] def supplyMap : EnumerationMapping supplyClauses :=
  supplyClauses.mapEntries
    [("伪造、变造人民币，出售伪造、变造的人民币，或者明知是伪造、变造的人民币而运输",
       [.makeOrAlter, .sale, .knowingTransport]),
     ("构成犯罪的，依法追究刑事责任；", [.criminal]),
     ("尚不构成犯罪的，由", [.noncriminal]),
     ("公安机关", [.police]),
     ("处十五日以下拘留、", [.detentionDaysAtMost 15]),
     ("一万元以下罚款", [.fineFenAtMost 1000000])]

@[legal_model] def demandMap : EnumerationMapping demandClauses :=
  demandClauses.mapEntries
    [("购买伪造、变造的人民币或者明知是伪造、变造的人民币而持有、使用",
       [.purchase, .knowingPossession, .knowingUse]),
     ("构成犯罪的，依法追究刑事责任；", [.criminal]),
     ("尚不构成犯罪的，由", [.noncriminal]),
     ("公安机关", [.police]),
     ("处十五日以下拘留、", [.detentionDaysAtMost 15]),
     ("一万元以下罚款", [.fineFenAtMost 1000000])]

@[legal_model, legal_organization_use] def supplyOrg : OrganizationReferences supplyMap :=
  supplyMap.orgRefs fun
    | .police => some (.organizationType CnLaw.Semantics.OrganizationAuthority.publicSecurityType)
    | _ => none

@[legal_model, legal_organization_use] def demandOrg : OrganizationReferences demandMap :=
  demandMap.orgRefs fun
    | .police => some (.organizationType CnLaw.Semantics.OrganizationAuthority.publicSecurityType)
    | _ => none

@[norm_projection] def supplyProjection : EnumerationProjection supplyClauses :=
  supplyMap.statement .penalty
    "伪造、变造人民币，出售伪造、变造的人民币，或者明知是伪造、变造的人民币而运输的行为人"
    (decode := fun text => do
      let terms := ["构成犯罪的，依法追究刑事责任；", "尚不构成犯罪的，由", "公安机关",
        "处十五日以下拘留、", "一万元以下罚款"]
      guard (text == String.join terms)
      let acts ← supplyMap.decode "伪造、变造人民币，出售伪造、变造的人民币，或者明知是伪造、变造的人民币而运输"
      let effects ← terms.mapM supplyMap.decode
      return acts ++ effects.flatten)
    (prerequisites := ["伪造、变造人民币，出售伪造、变造的人民币，或者明知是伪造、变造的人民币而运输"])
    (quantityConstraint := some "十五日以下拘留、一万元以下罚款")

@[norm_projection] def demandProjection : EnumerationProjection demandClauses :=
  demandMap.statement .penalty
    "购买伪造、变造的人民币或者明知是伪造、变造的人民币而持有、使用的行为人"
    (decode := fun text => do
      let terms := ["构成犯罪的，依法追究刑事责任；", "尚不构成犯罪的，由", "公安机关",
        "处十五日以下拘留、", "一万元以下罚款"]
      guard (text == String.join terms)
      let acts ← demandMap.decode "购买伪造、变造的人民币或者明知是伪造、变造的人民币而持有、使用"
      let effects ← terms.mapM demandMap.decode
      return acts ++ effects.flatten)
    (prerequisites := ["购买伪造、变造的人民币或者明知是伪造、变造的人民币而持有、使用"])
    (quantityConstraint := some "十五日以下拘留、一万元以下罚款")

/-- 刑事评价为真仍须有本条所列行为。不能把未通过公安筛查一律转成刑事追责。 -/
theorem art42_criminal_iff (s : Supply) :
    supplyRoute s = .criminalProsecution ↔
      (s.makeOrAlter ∨ s.sell ∨ s.transport = .aware) ∧ s.crime := by
  obtain ⟨m, v, t, c⟩ := s
  cases m <;> cases v <;> cases t <;> cases c <;> decide

theorem art43_criminal_iff (r : Bool) (s : Demand) :
    demandRoute r s = .criminalProsecution ↔
      (s.purchase = .aware ∨ (r = false ∧ s.purchase = .unaware) ∨
        s.possession = .aware ∨ s.use = .aware) ∧ s.crime := by
  by_cases h : s.possession = .aware ∨ s.use = .aware
  · cases hc : s.crime <;> simp [demandRoute, h, hc, art43CounterfeitDemandLiability]
  · cases hp : s.purchase <;> cases r <;> cases hc : s.crime <;>
      simp [demandRoute, h, hc, hp, art43CounterfeitDemandLiability]

/-- 对照两款相同的处分语句，检验两套不同的行为前提及类型化数值解码。 -/
theorem penalty_decoding :
    let text := "构成犯罪的，依法追究刑事责任；尚不构成犯罪的，由公安机关处十五日以下拘留、一万元以下罚款"
    supplyProjection.decode text = some supplyClauses.expected ∧
    demandProjection.decode text = some demandClauses.expected := by constructor <;> decide +kernel

-- 缺少刑事分支或改变罚款上限均不能解码成原条文。
example :
    supplyProjection.decode "尚不构成犯罪的，由公安机关处十五日以下拘留、一万元以下罚款" = none ∧
    demandProjection.decode "构成犯罪的，依法追究刑事责任；尚不构成犯罪的，由公安机关处十五日以下拘留、二万元以下罚款" = none := by
  constructor <;> decide +kernel

end CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.CounterfeitReview
