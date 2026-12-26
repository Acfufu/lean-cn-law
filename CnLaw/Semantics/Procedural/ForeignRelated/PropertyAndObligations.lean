import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《涉外民事关系法律适用法》第五章至第七章（第 36 至 50 条）

版本：2010-10-28 通过，2011-04-01 施行（`corpus/foreign_related_civil_law.md`，法律标识
`cn_03_022`）。本模块覆盖第 36 至 50 条：物权（36 至 40）、债权（41 至 47）、
知识产权（48 至 50）。第 31 至 35 条继承规则已由
`CnLaw.Semantics.Procedural.ForeignRelated.Succession` 覆盖，本模块不重复。

## 建模口径

- 第 36 至 40 条：不动产物权取所在地法；动产物权、运输中动产物权先依当事人选择，
  未选择时分别取法律事实发生时动产所在地法、运输目的地法；有价证券的权利实现地法
  与最密切联系法并列候选；权利质权取质权设立地法。
- 第 41 条：合同先依协议选择；未选择时，特征履行方经常居所地法与其他最密切联系
  法并列候选。
- 第 42、43、45 条：消费者合同、劳动合同、产品责任的保护性偏移以 Bool 或候选
  集合表达；消费者、劳动者的选择与经营活动、工作地是否难以确定由外部核定。
- 第 44 条：侵权责任在侵权行为地法、共同经常居所地法之间按条文顺序；侵权行为发生后
  的协议选择优先。
- 第 46、48、50 条：人格权网络侵权、知识产权归属与内容、知识产权侵权责任取被请求
  保护地法（第 46 条为被侵权人经常居所地法）；第 50 条另有侵权后协议选择法院地法。
- 第 47 条：不当得利、无因管理先依协议选择，再依共同经常居所地法，最后取发生地法。
- 第 49 条：知识产权转让和许可使用先依协议选择，未选择时转致本法合同规定，本模块
  以第 41 条的候选结果作为输入接口，不另立合同规则。

零 `sorry`、`admit`、`native_decide`、自定义 `axiom`；公理仅
`{propext, Classical.choice, Quot.sound}`。
-/

namespace CnLaw.Semantics.Procedural.ForeignRelated.PropertyAndObligations

open CnLaw
open CnLaw.LawSource
open CnLaw.LegalModel

variable {Law : Type}

/-! ## 法源 -/

@[legal_source] def statuteText : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 36, "0"⟩
  quotation := "不动产物权，适用不动产所在地法律。"

@[legal_source] def art37 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 37, "0"⟩
  quotation := "当事人可以协议选择动产物权适用的法律。当事人没有选择的，适用法律事实发生时动产所在地法律。"

@[legal_source] def art38 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 38, "0"⟩
  quotation := "当事人可以协议选择运输中动产物权发生变更适用的法律。当事人没有选择的，适用运输目的地法律。"

@[legal_source] def art39 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 39, "0"⟩
  quotation := "有价证券，适用有价证券权利实现地法律或者其他与该有价证券有最密切联系的法律。"

@[legal_source] def art40 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 40, "0"⟩
  quotation := "权利质权，适用质权设立地法律。"

@[legal_source] def art41 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 41, "0"⟩
  quotation := "当事人可以协议选择合同适用的法律。当事人没有选择的，适用履行义务最能体现该合同特征的一方当事人经常居所地法律或者其他与该合同有最密切联系的法律。"

@[legal_source] def art42 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 42, "0"⟩
  quotation := "消费者合同，适用消费者经常居所地法律；消费者选择适用商品、服务提供地法律或者经营者在消费者经常居所地没有从事相关经营活动的，适用商品、服务提供地法律。"

@[legal_source] def art43 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 43, "0"⟩
  quotation := "劳动合同，适用劳动者工作地法律；难以确定劳动者工作地的，适用用人单位主营业地法律。劳务派遣，可以适用劳务派出地法律。"

@[legal_source] def art44 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 44, "0"⟩
  quotation := "侵权责任，适用侵权行为地法律，但当事人有共同经常居所地的，适用共同经常居所地法律。侵权行为发生后，当事人协议选择适用法律的，按照其协议。"

@[legal_source] def art45 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 45, "0"⟩
  quotation := "产品责任，适用被侵权人经常居所地法律；被侵权人选择适用侵权人主营业地法律、损害发生地法律的，或者侵权人在被侵权人经常居所地没有从事相关经营活动的，适用侵权人主营业地法律或者损害发生地法律。"

@[legal_source] def art46 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 46, "0"⟩
  quotation := "通过网络或者采用其他方式侵害姓名权、肖像权、名誉权、隐私权等人格权的，适用被侵权人经常居所地法律。"

@[legal_source] def art47 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 47, "0"⟩
  quotation := "不当得利、无因管理，适用当事人协议选择适用的法律。当事人没有选择的，适用当事人共同经常居所地法律；没有共同经常居所地的，适用不当得利、无因管理发生地法律。"

@[legal_source] def art48 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 48, "0"⟩
  quotation := "知识产权的归属和内容，适用被请求保护地法律。"

@[legal_source] def art49 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 49, "0"⟩
  quotation := "当事人可以协议选择知识产权转让和许可使用适用的法律。当事人没有选择的，适用本法对合同的有关规定。"

@[legal_source] def art50 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 50, "0"⟩
  quotation := "知识产权的侵权责任，适用被请求保护地法律，当事人也可以在侵权行为发生后协议选择适用法院地法律。"

/-! ## 通用工具 -/

/-- 依序取第一个已核定的候选法域。 -/
@[legal_auxiliary "候选法域优先级工具，本身不作法律判断"]
def firstSome (a b : Option Law) : Option Law :=
  match a with
  | some l => some l
  | none => b

/-! ## 第 36 条：不动产物权 -/

/-- 第 36 条：不动产物权适用不动产所在地法律。 -/
@[legal_model] def immovablePropertyLaw (situs : Option Law) : Option Law :=
  situs

theorem immovablePropertyLaw_eq (s : Option Law) : immovablePropertyLaw s = s := rfl

theorem immovablePropertyLaw_some_iff (s : Option Law) (l : Law) :
    immovablePropertyLaw s = some l ↔ s = some l := Iff.rfl

theorem immovablePropertyLaw_none_iff (s : Option Law) :
    immovablePropertyLaw s = none ↔ s = none := Iff.rfl

/-! ## 第 37 条：动产物权 -/

/-- 第 37 条：动产物权先依当事人协议选择；未选择时适用法律事实发生时动产所在地法。 -/
@[legal_model] def movablePropertyLaw (chosen situsAtFact : Option Law) : Option Law :=
  firstSome chosen situsAtFact

theorem movablePropertyLaw_chosen (l : Law) (s : Option Law) :
    movablePropertyLaw (some l) s = some l := rfl

theorem movablePropertyLaw_noChoice (s : Option Law) :
    movablePropertyLaw none s = s := rfl

theorem movablePropertyLaw_none_iff (c s : Option Law) :
    movablePropertyLaw c s = none ↔ c = none ∧ s = none := by
  cases c <;> cases s <;> simp [movablePropertyLaw, firstSome]

theorem movablePropertyLaw_some_iff (c s : Option Law) (l : Law) :
    movablePropertyLaw c s = some l ↔ c = some l ∨ (c = none ∧ s = some l) := by
  cases c <;> cases s <;> simp [movablePropertyLaw, firstSome]

/-! ## 第 38 条：运输中动产物权发生变更 -/

/-- 第 38 条：运输中动产物权变更先依协议选择；未选择时适用运输目的地法。 -/
@[legal_model] def transportedPropertyLaw (chosen destination : Option Law) : Option Law :=
  firstSome chosen destination

theorem transportedPropertyLaw_chosen (l : Law) (d : Option Law) :
    transportedPropertyLaw (some l) d = some l := rfl

theorem transportedPropertyLaw_noChoice (d : Option Law) :
    transportedPropertyLaw none d = d := rfl

theorem transportedPropertyLaw_none_iff (c d : Option Law) :
    transportedPropertyLaw c d = none ↔ c = none ∧ d = none := by
  cases c <;> cases d <;> simp [transportedPropertyLaw, firstSome]

theorem transportedPropertyLaw_some_iff (c d : Option Law) (l : Law) :
    transportedPropertyLaw c d = some l ↔ c = some l ∨ (c = none ∧ d = some l) := by
  cases c <;> cases d <;> simp [transportedPropertyLaw, firstSome]

/-! ## 第 39 条：有价证券 -/

/-- 第 39 条：有价证券准据法的两个并列候选：权利实现地法、最密切联系法。 -/
@[legal_model] def securitiesCandidates (realization closest : Law) : List Law :=
  [realization, closest]

theorem securitiesCandidates_mem_iff (a b x : Law) :
    x ∈ securitiesCandidates a b ↔ x = a ∨ x = b := by
  simp [securitiesCandidates]

theorem securitiesCandidates_realization_mem (a b : Law) :
    a ∈ securitiesCandidates a b := by simp [securitiesCandidates]

theorem securitiesCandidates_closest_mem (a b : Law) :
    b ∈ securitiesCandidates a b := by simp [securitiesCandidates]

theorem securitiesCandidates_length (a b : Law) :
    (securitiesCandidates a b).length = 2 := rfl

/-! ## 第 40 条：权利质权 -/

/-- 第 40 条：权利质权适用质权设立地法律。 -/
@[legal_model] def pledgeLaw (placeOfCreation : Option Law) : Option Law :=
  placeOfCreation

theorem pledgeLaw_eq (p : Option Law) : pledgeLaw p = p := rfl

theorem pledgeLaw_some_iff (p : Option Law) (l : Law) :
    pledgeLaw p = some l ↔ p = some l := Iff.rfl

theorem pledgeLaw_none_iff (p : Option Law) :
    pledgeLaw p = none ↔ p = none := Iff.rfl

/-! ## 第 41 条：合同 -/

/-- 第 41 条：合同先依当事人协议选择；未选择时，特征履行方经常居所地法与其他
最密切联系法并列候选。 -/
@[legal_model] def contractCandidates (chosen : Option Law)
    (characteristicPerformanceHabitual closest : Law) : List Law :=
  match chosen with
  | some l => [l]
  | none => [characteristicPerformanceHabitual, closest]

theorem contractCandidates_chosen_eq (l a b : Law) :
    contractCandidates (some l) a b = [l] := rfl

theorem contractCandidates_none_eq (a b : Law) :
    contractCandidates none a b = [a, b] := rfl

theorem contractCandidates_chosen_mem_iff (l a b x : Law) :
    x ∈ contractCandidates (some l) a b ↔ x = l := by simp [contractCandidates]

theorem contractCandidates_none_mem_iff (a b x : Law) :
    x ∈ contractCandidates none a b ↔ x = a ∨ x = b := by simp [contractCandidates]

theorem contractCandidates_chosen_length (l a b : Law) :
    (contractCandidates (some l) a b).length = 1 := rfl

theorem contractCandidates_none_length (a b : Law) :
    (contractCandidates none a b).length = 2 := rfl

/-! ## 第 42 条：消费者合同 -/

/-- 第 42 条：消费者合同原则上适用消费者经常居所地法；消费者选择商品、服务提供地法，
或者经营者在消费者经常居所地未从事相关经营活动的，适用商品、服务提供地法。 -/
@[legal_model] def consumerContractLaw (consumerHabitual providerPlace : Option Law)
    (consumerChoseProviderPlace operatorNoBusinessAtConsumer : Bool) : Option Law :=
  if consumerChoseProviderPlace || operatorNoBusinessAtConsumer then providerPlace
  else consumerHabitual

theorem consumerContractLaw_default (c p : Option Law) :
    consumerContractLaw c p false false = c := by simp [consumerContractLaw]

theorem consumerContractLaw_consumerChose (c p : Option Law) :
    consumerContractLaw c p true false = p := by simp [consumerContractLaw]

theorem consumerContractLaw_noBusiness (c p : Option Law) :
    consumerContractLaw c p false true = p := by simp [consumerContractLaw]

theorem consumerContractLaw_iff (c p : Option Law) (chose noBusiness : Bool) (l : Law) :
    consumerContractLaw c p chose noBusiness = some l ↔
      ((chose || noBusiness) = true ∧ p = some l) ∨
        ((chose || noBusiness) = false ∧ c = some l) := by
  by_cases h : (chose || noBusiness) = true <;> simp [consumerContractLaw, h]

theorem consumerContractLaw_noBusiness_beatsHabitual (c p : Option Law) :
    consumerContractLaw c p true true = p := by simp [consumerContractLaw]

/-! ## 第 43 条：劳动合同 -/

/-- 第 43 条：劳动合同适用劳动者工作地法；难以确定工作地的，适用用人单位主营业地法；
劳务派遣的，可以适用劳务派出地法（由外部确认派遣并决定适用派出地法）。已确认派遣且
决定适用派出地法时，派出地法优先于一般规则，工作地是否可确定不构成该路径的前提。 -/
@[legal_model] def laborContractLaw (workplace employerPrincipal dispatchPlace : Option Law)
    (workplaceDetermined dispatched chooseDispatchPlace : Bool) : Option Law :=
  if dispatched && chooseDispatchPlace then dispatchPlace
  else if !workplaceDetermined then employerPrincipal
  else workplace

theorem laborContractLaw_workplace (w e d : Option Law) :
    laborContractLaw w e d true false false = w := by simp [laborContractLaw]

theorem laborContractLaw_hardToDetermine (w e d : Option Law) :
    laborContractLaw w e d false false false = e := by simp [laborContractLaw]

theorem laborContractLaw_dispatch (w e d : Option Law) :
    laborContractLaw w e d true true true = d := by simp [laborContractLaw]

theorem laborContractLaw_dispatchHardToDetermine (w e d : Option Law) :
    laborContractLaw w e d false true true = d := by simp [laborContractLaw]

example : laborContractLaw (Law := Nat) none (some 2) (some 3) false true true = some 3 := rfl

theorem laborContractLaw_dispatchNoChoice (w e d : Option Law) :
    laborContractLaw w e d true true false = w := by simp [laborContractLaw]

theorem laborContractLaw_iff (w e d : Option Law) (determined dispatched choose : Bool)
    (l : Law) :
    laborContractLaw w e d determined dispatched choose = some l ↔
      ((dispatched && choose) = true ∧ d = some l) ∨
        ((dispatched && choose) = false ∧ (!determined) = true ∧ e = some l) ∨
          ((dispatched && choose) = false ∧ (!determined) = false ∧ w = some l) := by
  cases dispatched <;> cases choose <;> cases determined <;> simp [laborContractLaw]

/-! ## 第 44 条：侵权责任 -/

/-- 第 44 条：侵权责任在侵权行为地法、共同经常居所地法之间按条文优先序，
侵权行为发生后的协议选择优先。 -/
@[legal_model] def tortLaw (agreement commonResidence tortPlace : Option Law) : Option Law :=
  firstSome agreement (firstSome commonResidence tortPlace)

theorem tortLaw_agreement (l : Law) (r t : Option Law) :
    tortLaw (some l) r t = some l := rfl

theorem tortLaw_commonResidence (l : Law) (t : Option Law) :
    tortLaw none (some l) t = some l := rfl

theorem tortLaw_tortPlace (l : Law) :
    tortLaw none none (some l) = some l := rfl

theorem tortLaw_none_iff (a r t : Option Law) :
    tortLaw a r t = none ↔ a = none ∧ r = none ∧ t = none := by
  cases a <;> cases r <;> cases t <;> simp [tortLaw, firstSome]

theorem tortLaw_some_iff (a r t : Option Law) (l : Law) :
    tortLaw a r t = some l ↔
      a = some l ∨ (a = none ∧ r = some l) ∨ (a = none ∧ r = none ∧ t = some l) := by
  cases a <;> cases r <;> cases t <;> simp [tortLaw, firstSome]

/-! ## 第 45 条：产品责任 -/

/-- 第 45 条：产品责任原则上适用被侵权人经常居所地法；被侵权人选择侵权人主营业地法、
损害发生地法，或者侵权人在被侵权人经常居所地未从事相关经营活动的，两个法域并列
候选。 -/
@[legal_model] def productLiabilityCandidates (injuredHabitual operatorPrincipal damagePlace : Law)
    (injuredChoiceOrNoBusiness : Bool) : List Law :=
  if injuredChoiceOrNoBusiness then [operatorPrincipal, damagePlace] else [injuredHabitual]

theorem productLiabilityCandidates_default (i o d : Law) :
    productLiabilityCandidates i o d false = [i] := by simp [productLiabilityCandidates]

theorem productLiabilityCandidates_switch (i o d : Law) :
    productLiabilityCandidates i o d true = [o, d] := by simp [productLiabilityCandidates]

theorem productLiabilityCandidates_default_mem_iff (i o d x : Law) :
    x ∈ productLiabilityCandidates i o d false ↔ x = i := by
  simp [productLiabilityCandidates]

theorem productLiabilityCandidates_switch_mem_iff (i o d x : Law) :
    x ∈ productLiabilityCandidates i o d true ↔ x = o ∨ x = d := by
  simp [productLiabilityCandidates]

theorem productLiabilityCandidates_default_length (i o d : Law) :
    (productLiabilityCandidates i o d false).length = 1 := rfl

theorem productLiabilityCandidates_switch_length (i o d : Law) :
    (productLiabilityCandidates i o d true).length = 2 := rfl

/-! ## 第 46 条：人格权侵权 -/

/-- 第 46 条：通过网络或者采用其他方式侵害人格权的，适用被侵权人经常居所地法律。 -/
@[legal_model] def personalityTortLaw (injuredHabitual : Option Law) : Option Law :=
  injuredHabitual

theorem personalityTortLaw_eq (h : Option Law) : personalityTortLaw h = h := rfl

theorem personalityTortLaw_some_iff (h : Option Law) (l : Law) :
    personalityTortLaw h = some l ↔ h = some l := Iff.rfl

theorem personalityTortLaw_none_iff (h : Option Law) :
    personalityTortLaw h = none ↔ h = none := Iff.rfl

/-! ## 第 47 条：不当得利、无因管理 -/

/-- 第 47 条：不当得利、无因管理先依协议选择；未选择时依次适用共同经常居所地法、
发生地法。 -/
@[legal_model] def unjustEnrichmentNegotiorumLaw (chosen commonResidence occurrence : Option Law) :
    Option Law :=
  firstSome chosen (firstSome commonResidence occurrence)

theorem unjustEnrichmentNegotiorumLaw_chosen (l : Law) (r o : Option Law) :
    unjustEnrichmentNegotiorumLaw (some l) r o = some l := rfl

theorem unjustEnrichmentNegotiorumLaw_commonResidence (l : Law) (o : Option Law) :
    unjustEnrichmentNegotiorumLaw none (some l) o = some l := rfl

theorem unjustEnrichmentNegotiorumLaw_occurrence (l : Law) :
    unjustEnrichmentNegotiorumLaw none none (some l) = some l := rfl

theorem unjustEnrichmentNegotiorumLaw_none_iff (c r o : Option Law) :
    unjustEnrichmentNegotiorumLaw c r o = none ↔ c = none ∧ r = none ∧ o = none := by
  cases c <;> cases r <;> cases o <;> simp [unjustEnrichmentNegotiorumLaw, firstSome]

theorem unjustEnrichmentNegotiorumLaw_some_iff (c r o : Option Law) (l : Law) :
    unjustEnrichmentNegotiorumLaw c r o = some l ↔
      c = some l ∨ (c = none ∧ r = some l) ∨ (c = none ∧ r = none ∧ o = some l) := by
  cases c <;> cases r <;> cases o <;> simp [unjustEnrichmentNegotiorumLaw, firstSome]

/-! ## 第 48 条：知识产权的归属和内容 -/

/-- 第 48 条：知识产权的归属和内容适用被请求保护地法律。 -/
@[legal_model] def ipOwnershipLaw (protectedPlace : Option Law) : Option Law :=
  protectedPlace

theorem ipOwnershipLaw_eq (p : Option Law) : ipOwnershipLaw p = p := rfl

theorem ipOwnershipLaw_some_iff (p : Option Law) (l : Law) :
    ipOwnershipLaw p = some l ↔ p = some l := Iff.rfl

theorem ipOwnershipLaw_none_iff (p : Option Law) :
    ipOwnershipLaw p = none ↔ p = none := Iff.rfl

/-! ## 第 49 条：知识产权转让和许可使用 -/

/-- 第 49 条：知识产权转让和许可使用先依协议选择；未选择时转致本法合同规定，
以第 41 条的候选结果作为输入接口。 -/
@[legal_model] def ipTransferCandidates (chosen : Option Law) (contractCandidates : List Law) :
    List Law :=
  match chosen with
  | some l => [l]
  | none => contractCandidates

theorem ipTransferCandidates_chosen_eq (l : Law) (cs : List Law) :
    ipTransferCandidates (some l) cs = [l] := rfl

theorem ipTransferCandidates_none_eq (cs : List Law) :
    ipTransferCandidates none cs = cs := rfl

theorem ipTransferCandidates_chosen_mem_iff (l x : Law) (cs : List Law) :
    x ∈ ipTransferCandidates (some l) cs ↔ x = l := by simp [ipTransferCandidates]

theorem ipTransferCandidates_none_mem_iff (x : Law) (cs : List Law) :
    x ∈ ipTransferCandidates none cs ↔ x ∈ cs := by simp [ipTransferCandidates]

theorem ipTransferCandidates_none_length (cs : List Law) :
    (ipTransferCandidates none cs).length = cs.length := rfl

/-! ## 第 50 条：知识产权的侵权责任 -/

/-- 第 50 条：知识产权侵权责任适用被请求保护地法；侵权行为发生后，当事人可以
协议选择适用法院地法律。 -/
@[legal_model] def ipInfringementLaw (protectedPlace forum : Option Law)
    (agreedForumAfterTort : Bool) : Option Law :=
  if agreedForumAfterTort then forum else protectedPlace

theorem ipInfringementLaw_protectedPlace (p f : Option Law) :
    ipInfringementLaw p f false = p := by simp [ipInfringementLaw]

theorem ipInfringementLaw_agreedForum (p f : Option Law) :
    ipInfringementLaw p f true = f := by simp [ipInfringementLaw]

theorem ipInfringementLaw_iff (p f : Option Law) (agreed : Bool) (l : Law) :
    ipInfringementLaw p f agreed = some l ↔
      (agreed = true ∧ f = some l) ∨ (agreed = false ∧ p = some l) := by
  by_cases h : agreed = true <;> simp [ipInfringementLaw, h]

/-! ## 模块判断统一登记与完整模型 -/

/-- 本模块全部实质判断的统一登记。 -/
@[legal_model] def moduleJudgments {Law : Type} :=
  (@immovablePropertyLaw Law, @movablePropertyLaw Law, @transportedPropertyLaw Law,
   @securitiesCandidates Law, @pledgeLaw Law, @contractCandidates Law, @consumerContractLaw Law,
   @laborContractLaw Law, @tortLaw Law, @productLiabilityCandidates Law,
   @personalityTortLaw Law, @unjustEnrichmentNegotiorumLaw Law, @ipOwnershipLaw Law,
   @ipTransferCandidates Law, @ipInfringementLaw Law)

/-- 完整法律模型：模型值即 `moduleJudgments` 登记的判断元组，法源、解释方法与外部事实分层登记。 -/
@[legal_model] def statuteModel :=
  LegalModel.mk
    { source := statuteText, methods := [.literal, .systematic]
      conclusion := "物权、债权与知识产权：不动产物权、权利质权取所在地法，动产物权与运输中物权先依选择再取事实发生时所在地或运输目的地；合同、侵权、不当得利、无因管理按条文阶梯或并列候选确定；消费者合同、劳动合同按保护性规则在消费者/劳动者连结点与提供地、工作地、营业地之间选择，产品责任仅输出被侵权人经常居所地法或并列的侵权人主营业地法、损害发生地法候选清单，不认定并列候选中的实际适用法；知识产权归属、内容与侵权取被请求保护地法，转让许可先依选择再转致合同规则。"
      scopeNote := "只建模第 36 至 50 条的连结点选择与转致接口；最密切联系、特征履行、弱者/消费者/劳动者保护条件、侵权行为发生后的协议均由外部核定，并列候选不强行排序；第 45 条的并列候选不替代个案实际适用法的认定。"
      supporting :=
        [⟨art37, .relatedProvision, "第 37 条规定动产物权的协议选择与事实发生时所在地连结点。"⟩,
         ⟨art38, .relatedProvision, "第 38 条规定运输中动产物权变更的协议选择与目的地连结点。"⟩,
         ⟨art39, .relatedProvision, "第 39 条规定有价证券的权利实现地与最密切联系并列候选。"⟩,
         ⟨art40, .relatedProvision, "第 40 条规定权利质权的设立地连结点。"⟩,
         ⟨art41, .relatedProvision, "第 41 条规定合同的协议选择、特征履行地与最密切联系候选。"⟩,
         ⟨art42, .relatedProvision, "第 42 条规定消费者合同的保护性偏移。"⟩,
         ⟨art43, .relatedProvision, "第 43 条规定劳动合同的工作地、主营业地与派出地连结点。"⟩,
         ⟨art44, .relatedProvision, "第 44 条规定侵权责任的协议、共同经常居所地与行为地连结点。"⟩,
         ⟨art45, .relatedProvision, "第 45 条规定产品责任的保护性候选。"⟩,
         ⟨art46, .relatedProvision, "第 46 条规定人格权侵权的被侵权人经常居所地连结点。"⟩,
         ⟨art47, .relatedProvision, "第 47 条规定不当得利、无因管理的协议、共同经常居所地与发生地连结点。"⟩,
         ⟨art48, .relatedProvision, "第 48 条规定知识产权归属与内容的被请求保护地连结点。"⟩,
         ⟨art49, .relatedProvision, "第 49 条规定知识产权转让许可的协议选择与合同规定转致。"⟩,
         ⟨art50, .relatedProvision, "第 50 条规定知识产权侵权的被请求保护地及法院地协议选择。"⟩]
      assumptions :=
        ["不动产所在地、动产所在地、运输目的地、质权设立地、特征履行方经常居所地、最密切联系地、工作地、用人单位主营业地、派出地、侵权行为地、共同经常居所地、被侵权人经常居所地、被请求保护地、法院地等均为外部核定的法域。",
         "第 42 条的消费者选择与经营活动、第 43 条的工作地难以确定、第 45 条的被侵权人选择与经营活动由外部提供。",
         "第 44、50 条侵权行为发生后的协议选择是否成立由外部核定；第 49 条未选择时直接以第 41 条合同规则的结果为接口。"]
      externalFacts :=
        ["不动产所在地", "动产物权的协议选择", "法律事实发生时动产所在地", "运输中动产物权变更的协议选择",
         "运输目的地", "有价证券权利实现地", "最密切联系地", "质权设立地", "合同的协议选择",
         "履行义务最能体现合同特征的一方经常居所地", "消费者经常居所地", "商品、服务提供地",
         "消费者是否选择提供地法", "经营者是否在消费者经常居所地从事相关经营活动", "劳动者工作地",
         "工作地是否难以确定", "用人单位主营业地", "是否劳务派遣", "劳务派出地", "侵权行为地",
         "当事人共同经常居所地", "侵权行为发生后的协议选择", "被侵权人经常居所地", "侵权人主营业地",
         "损害发生地", "被侵权人的选择或侵权人是否在经常居所地经营", "侵权人主营业地或损害发生地",
         "不当得利、无因管理的协议选择", "当事人共同经常居所地", "不当得利、无因管理发生地",
         "被请求保护地", "知识产权转让许可的协议选择", "侵权行为发生后的法院地协议选择"] }
    (@moduleJudgments String)

end CnLaw.Semantics.Procedural.ForeignRelated.PropertyAndObligations
