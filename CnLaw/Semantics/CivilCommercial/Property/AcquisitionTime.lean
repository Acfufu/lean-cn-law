import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 善意判断的时点与特殊动产的交付

物权编解释（一）第17、19条，法释〔2020〕24号，2020年12月25日通过，
2021年1月1日起施行。见 corpus/civil_code_property_interp1.md。
仅在本解释适用的范围内按统一时间轴核对时点，不推导受让人实际善意或所有权归属。
-/

namespace CnLaw.Semantics.Property.AcquisitionTime

open CnLaw CnLaw.Organization

/-- 已核实的交付或登记路径。其他方式和定性未明的情形留待核实。 -/
@[legal_model, legal_non_action] inductive Mode where
  | registration
  | ordinaryDelivery
  | priorPossession
  | assignmentOfClaim
  deriving DecidableEq

@[legal_model] def basicModes : LegalModel (List Mode) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_property_interp1", "2020-12-25", .ordinary 17, "1"⟩
                 quotation := "民法典第三百一十一条第一款第一项所称的“受让人受让该不动产或者动产时”，是指依法完成不动产物权转移登记或者动产交付之时。" }
     methods := [.literal]
     conclusion := "一般时点区分登记与动产交付。"
     scopeNote := "动产交付在本组只取一般情形，第二款的两种方式另列。" },
   [.registration, .ordinaryDelivery]⟩

@[legal_model] def basicTerms : LegalModel.EnumerationMapping basicModes where
  entries := [("完成不动产物权转移登记", [.registration]), ("动产交付", [.ordinaryDelivery])]
  termsPresent := by decide +kernel
  distinctTerms := by decide +kernel

@[legal_model] def substituteModes : LegalModel (List Mode) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_property_interp1", "2020-12-25", .ordinary 17, "2"⟩
                 quotation := "当事人以民法典第二百二十六条规定的方式交付动产的，转让动产民事法律行为生效时为动产交付之时；当事人以民法典第二百二十七条规定的方式交付动产的，转让人与受让人之间有关转让返还原物请求权的协议生效时为动产交付之时。" }
     methods := [.literal]
     conclusion := "分别核对第226条与第227条交付方式。"
     scopeNote := "不扩张至其他占有安排。" },
   [.priorPossession, .assignmentOfClaim]⟩

@[legal_model] def substituteTerms : LegalModel.EnumerationMapping substituteModes where
  entries := [("民法典第二百二十六条规定的方式", [.priorPossession]),
    ("民法典第二百二十七条规定的方式", [.assignmentOfClaim])]
  termsPresent := by decide +kernel
  distinctTerms := by decide +kernel

theorem mode_coverage (m : Mode) :
    (m ∈ basicModes.expected ↔ m ∉ substituteModes.expected) := by
  cases m <;> decide

/-- 每个时刻为同一精度的序号。缺值表示不能据此确定时刻，零是有效序号。 -/
@[legal_model] structure Times where
  registrationCompleted : Option Nat
  physicalDelivery : Option Nat
  transferActEffective : Option Nat
  assignmentEffective : Option Nat
  specialRuleApplies : FactStatus
  statutoryTime : Option Nat

@[legal_model] def ordinaryTime (m : Option Mode) (t : Times) : Option Nat :=
  match m with
  | (some .registration) => t.registrationCompleted
  | (some .ordinaryDelivery) => t.physicalDelivery
  | (some .priorPossession) => t.transferActEffective
  | (some .assignmentOfClaim) => t.assignmentEffective
  | none => none

/-- 第17条。先查有无特别法律规定，再对普通登记和各交付方式分别取值。 -/
@[legal_model] def referenceTime : LegalModel (Option Mode → Times → Option Nat) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_property_interp1", "2020-12-25", .ordinary 17, "1"⟩
                 quotation := "民法典第三百一十一条第一款第一项所称的“受让人受让该不动产或者动产时”，是指依法完成不动产物权转移登记或者动产交付之时。" }
     methods := [.literal]
     conclusion := "一般按依法完成登记或交付的时点判断善意。已占有与转让返还请求权两种交付各有对应的生效时点，法律另有规定的从其规定。"
     scopeNote := "第226、227条的适用条件由外部核实。占有改定不在两种替代交付路径内。"
     supporting := [
       { source := { provision := ⟨.registered "civil_code_property_interp1", "2020-12-25", .ordinary 17, "2"⟩
                     quotation := "当事人以民法典第二百二十六条规定的方式交付动产的，转让动产民事法律行为生效时为动产交付之时；当事人以民法典第二百二十七条规定的方式交付动产的，转让人与受让人之间有关转让返还原物请求权的协议生效时为动产交付之时。" }
         role := .relatedProvision
         scopeNote := "已占有与转让返还原物请求权的交付时点。" },
       { source := { provision := ⟨.registered "civil_code_property_interp1", "2020-12-25", .ordinary 17, "3"⟩
                     quotation := "法律对不动产、动产物权的设立另有规定的，应当按照法律规定的时间认定权利人是否为善意。" }
         role := .relatedProvision
         scopeNote := "特别法律规定优先。" }]
     assumptions := ["特别规定适用情况未明时保守地留空，避免误用一般时点。"]
     externalFacts := ["路径定性、登记交付完成或法律行为生效的准确时刻、特别法适用及法定时点。"] },
   fun m t =>
     match t.specialRuleApplies with
     | .established => t.statutoryTime
     | .negated => ordinaryTime m t
     | .undetermined => none⟩

theorem ordinary_paths (t : Times) (h : t.specialRuleApplies = .negated) :
    referenceTime.expected (some .registration) t = t.registrationCompleted ∧
    referenceTime.expected (some .ordinaryDelivery) t = t.physicalDelivery ∧
    referenceTime.expected (some .priorPossession) t = t.transferActEffective ∧
    referenceTime.expected (some .assignmentOfClaim) t = t.assignmentEffective ∧
    referenceTime.expected none t = none := by
  simp [referenceTime, h, ordinaryTime]

theorem special_precedence (m : Option Mode) (t : Times) (h : t.specialRuleApplies = .established) :
    referenceTime.expected m t = t.statutoryTime := by
  simp [referenceTime, h]

theorem missing_iff (m : Option Mode) (t : Times) :
    referenceTime.expected m t = none ↔
      t.specialRuleApplies = .undetermined ∨
      (t.specialRuleApplies = .established ∧ t.statutoryTime = none) ∨
      (t.specialRuleApplies = .negated ∧ ordinaryTime m t = none) := by
  cases h : t.specialRuleApplies <;> simp [referenceTime, h]

/-- 以外部逐时核实的善意状态为输入。未取得基准时刻时不抽取其他时点的状态。 -/
@[legal_model] def atTransfer : LegalModel (Option Mode → Times → (Nat → FactStatus) → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_property_interp1", "2020-12-25", .ordinary 17, "1"⟩
                 quotation := "民法典第三百一十一条第一款第一项所称的“受让人受让该不动产或者动产时”，是指依法完成不动产物权转移登记或者动产交付之时。" }
     methods := [.literal]
     conclusion := "仅在确定核对时刻后，取该时刻的外部善意认定。"
     scopeNote := "第17条三款所定时点由基准时刻模型提供，不自行推定当事人是否知情。"
     externalFacts := ["逐时核实的善意状态及基准时刻模型所需事实。"] },
   fun m t finding =>
     match referenceTime.expected m t with
     | none => .undetermined
     | some time => finding time⟩

theorem finding_iff (m : Option Mode) (t : Times) (f : Nat → FactStatus) (s : FactStatus) :
    atTransfer.expected m t f = s ↔
      (referenceTime.expected m t = none ∧ s = .undetermined) ∨
      ∃ u, referenceTime.expected m t = some u ∧ f u = s := by
  simp only [atTransfer]
  cases referenceTime.expected m t <;> simp [eq_comm]

theorem distinct_delivery_times (x y : Nat) (f : Nat → FactStatus) (h : f x ≠ f y) :
    let t : Times := ⟨none, none, some x, some y, .negated, none⟩
    atTransfer.expected (some .priorPossession) t f ≠ atTransfer.expected (some .assignmentOfClaim) t f := by
  exact h

/-- 第19条提供第311条第一款第三项的充分事由，不由此推出价款合理或受让人善意。 -/
@[legal_model] def publicity : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_property_interp1", "2020-12-25", .ordinary 19, "1"⟩
                 quotation := "转让人将民法典第二百二十五条规定的船舶、航空器和机动车等交付给受让人的，应当认定符合民法典第三百一十一条第一款第三项规定的善意取得的条件。" }
     methods := [.literal]
     conclusion := "第225条所指船舶、航空器和机动车等由转让人交付受让人，符合第311条第一款第三项的条件。"
     scopeNote := "仅判断本条给出的充分事由。第225条对抗善意第三人的问题另核。"
     externalFacts := ["标的物属于第225条范围、已由转让人交付受让人。"] },
   fun covered delivered => covered.and delivered⟩

theorem publicity_iff (c d : FactStatus) :
    (publicity.expected c d = .established ↔ c = .established ∧ d = .established) ∧
    (publicity.expected c d = .negated ↔ c = .negated ∨ d = .negated) := by
  cases c <;> cases d <;> decide

theorem delivery_without_time (f : Nat → FactStatus) :
    publicity.expected .established .established = .established ∧
    atTransfer.expected (some .ordinaryDelivery) ⟨none, some 0, none, none, .established, none⟩ f =
      .undetermined := by
  exact ⟨rfl, rfl⟩

theorem provision_locations :
    ((referenceTime.reading.source :: referenceTime.supporting) ++
      [publicity.reading.source, basicModes.reading.source, substituteModes.reading.source,
       atTransfer.reading.source]).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 17, "1"), (.ordinary 17, "2"), (.ordinary 17, "3"), (.ordinary 19, "1"),
       (.ordinary 17, "1"), (.ordinary 17, "2"), (.ordinary 17, "1")] := by decide

end CnLaw.Semantics.Property.AcquisitionTime
