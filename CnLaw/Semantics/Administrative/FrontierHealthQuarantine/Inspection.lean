import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国国境卫生检疫法》运输工具与货物、物品的查验和卫生处理
2024-06-28 修订，2025-01-01 施行。第9、10、15、16、18、20条节选。
https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=102318

先核对对象和地点，再区分卫生处理、签证、过境例外和移运限制。
每次针对同一对象、同一阶段。相互冲突的同一事实记未核定。
否定仅指所问条件不成立。各项都不裁判最终通关、处罚或条约优先问题。
-/
namespace CnLaw.Semantics.FrontierHealthQuarantine.Inspection
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的肯定条件"]
private theorem eitherYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定的肯定条件"]
private theorem negative (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三值判断在前提未确认时保持未决"]
private theorem guardYes (p : Prop) [Decidable p] (x : FactStatus) :
    (if p then x else .undetermined) = .established ↔ p ∧ x = .established := by
  by_cases h : p <;> simp [h]

/-! ## 第9、10条　对象、查验和地点 -/

/-- 按本法统称归类，运输设备含集装箱，物品含行李和邮包。 -/
@[legal_model, legal_non_action] inductive Cargo where
  | equipment | goods | articles | wrapping
  deriving DecidableEq

@[legal_model] def cargoKinds : LegalModel (List Cargo) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 9 "1"
       "集装箱等运输设备、货物、行李、邮包等物品及外包装（以下统称货物、物品）"
     methods := [.literal]
     conclusion := "按类核定，两个等字均保留同类其他对象。"
     scopeNote := "只展开本款统称，不把交通运输工具本身当作运输设备。" },
   [.equipment, .goods, .articles, .wrapping]⟩

@[legal_model] def cargoTerms : LegalModel.EnumerationMapping cargoKinds where
  entries := [("集装箱等运输设备", [.equipment]), ("货物", [.goods]),
              ("行李、邮包等物品", [.articles]), ("外包装", [.wrapping])]

@[legal_model] def cargoChecks :
    LegalModel ((Cargo → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 9 "1"
       "应当依法接受检疫查验，经海关准许，方可进境出境。"
     supporting := [⟨cargoKinds.reading.source, .relatedProvision, "统称范围。"⟩,
       ⟨.inEdition ⟨"cn_04_009", "2025-01-01"⟩ 9 "2"
         "享有外交、领事特权与豁免等相关待遇的人员，以及享有外交、领事特权与豁免等相关待遇的机构和人员的物品进境出境，在不影响其依法享有特权与豁免的前提下，应当依法接受检疫查验。",
         .relatedProvision, "相关物品受查须不影响依法享有的特权与豁免。"⟩]
     methods := [.literal, .systematic]
     conclusion := "在统称范围内同时核对依法接受查验和海关准许。"
     scopeNote := "仅问进出境货物、物品两项要求是否齐备。特权与豁免对查验的限制须在依法受查事实中核实。"
     externalFacts := ["各类归属、依法接受检疫查验、海关准许进境或出境。"] },
   fun kind inspected permission =>
     if (cargoKinds.expected.map kind).foldr FactStatus.or .negated = .established then
       inspected.and permission
     else .undetermined⟩

theorem cargo_clearance_pair (k : Cargo → FactStatus) (i p : FactStatus) :
    cargoChecks.expected k i p = .established ↔
      (k .equipment = .established ∨ k .goods = .established ∨
       k .articles = .established ∨ k .wrapping = .established) ∧
      i = .established ∧ p = .established := by
  simp [cargoChecks, cargoKinds, eitherYes, guardYes, FactStatus.and_eq_established_iff]

theorem cargo_scope_pending (k : Cargo → FactStatus) (i p : FactStatus)
    (h : ∀ c, k c ≠ .established) : cargoChecks.expected k i p = .undetermined := by
  simp [cargoChecks, cargoKinds, eitherYes, h]

/-- 进境、出境分别取最先到达和最后离开。 -/
@[legal_model, legal_non_action] inductive Direction where
  | inbound | outbound
  deriving DecidableEq

@[legal_model] def directions : LegalModel (List Direction) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 10 "1" "进境出境"
     methods := [.literal]
     conclusion := "进出分列。"
     scopeNote := "只指本款两种方向，过境另查。" },
   [.inbound, .outbound]⟩

@[legal_model] def directionTerms : LegalModel.EnumerationMapping directions where
  entries := [("进境", [.inbound]), ("出境", [.outbound])]

/-- 同一候选地点，依次返回运输工具、货物物品的地点条件。 -/
@[legal_model] def places :
    LegalModel (Option Direction → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 10 "1"
       "进境出境的人员、交通运输工具、货物、物品，应当分别在最先到达的口岸和最后离开的口岸接受检疫查验；货物、物品也可以在海关指定的其他地点接受检疫查验。"
     methods := [.literal]
     supporting := [⟨cargoKinds.reading.source, .relatedProvision, "货物、物品的范围。"⟩]
     conclusion := "按方向选口岸。指定其他地点只给货物、物品增加选择。"
     scopeNote := "比较通常查验地点，不处理口岸外紧急停靠。方向待核时只采纳两个方向一致的口岸判断。"
     externalFacts := ["方向、是否首抵口岸、是否末离口岸、是否经海关指定。"] },
   fun direction first last designated =>
     let port := match direction with
       | some .inbound => first
       | some .outbound => last
       | none => if first = last then first else FactStatus.undetermined
     (port, port.or designated)⟩

theorem quarantine_port_routes (f l d : FactStatus) :
    (places.expected (some .inbound) f l d).1 = f ∧
    (places.expected (some .outbound) f l d).1 = l ∧
    ((places.expected (some .inbound) f l d).2 = .established ↔ f = .established ∨ d = .established) ∧
    ((places.expected (some .outbound) f l d).2 = .established ↔ l = .established ∨ d = .established) :=
  ⟨rfl, rfl, eitherYes f d, eitherYes l d⟩

theorem designated_cargo_only (dir : Direction) :
    places.expected (some dir) .negated .negated .established = (.negated, .established) := by
  cases dir <;> rfl

theorem unknown_quarantine_direction (f l d : FactStatus) :
    (places.expected none f l d).1 = (if f = l then f else .undetermined) ∧
    ((places.expected none f l d).2 = .established ↔
      (f = .established ∧ l = .established) ∨ d = .established) := by
  cases f <;> cases l <;> cases d <;> decide

/-! ## 第15、16条　卫生处理、拒绝处理与检疫证 -/

/-- 污染、发现相关病媒生物、其他传播风险。第三项须单独核定。 -/
@[legal_model, legal_non_action] inductive Ground where
  | contamination | vector | otherRisk
  deriving DecidableEq

@[legal_model] def grounds : LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 15 "1"
       "进境出境交通运输工具有下列情形之一的，应当实施卫生处理，并接受海关监督；"
     supporting := [
       ⟨.inEdition ⟨"cn_04_009", "2025-01-01"⟩ 15 "1.1" "（一）受到检疫传染病污染；",
        .relatedProvision, "污染对象限检疫传染病。"⟩,
       ⟨.inEdition ⟨"cn_04_009", "2025-01-01"⟩ 15 "1.2" "（二）发现与人类健康有关的病媒生物；",
        .relatedProvision, "须与人类健康有关。"⟩,
       ⟨.inEdition ⟨"cn_04_009", "2025-01-01"⟩ 15 "1.3" "（三）存在传播检疫传染病风险的其他情形。",
        .relatedProvision, "其他情形仍须有传播检疫传染病风险。"⟩]
     methods := [.literal]
     conclusion := "三项并列，第三项保留开放范围。"
     scopeNote := "只列卫生处理事由。" },
   [.contamination, .vector, .otherRisk]⟩

@[legal_model] def groundTerms : LegalModel.EnumerationMapping grounds where
  entries := [("受到检疫传染病污染", [.contamination]),
              ("发现与人类健康有关的病媒生物", [.vector]),
              ("存在传播检疫传染病风险的其他情形", [.otherRisk])]

@[legal_model] def treatment : LegalModel ((Ground → FactStatus) → FactStatus) :=
  ⟨{ source := grounds.reading.source
     supporting := grounds.reading.supporting
     methods := [.literal]
     conclusion := "任一项成立即须卫生处理并接受海关监督。"
     scopeNote := "进出境交通运输工具的触发条件，由第20条转用于货物、物品。"
     externalFacts := ["对同一对象分别核定三项。"] },
   fun g => (grounds.expected.map g).foldr FactStatus.or .negated⟩

theorem sanitation_any_ground (g : Ground → FactStatus) :
    treatment.expected g = .established ↔
      g .contamination = .established ∨ g .vector = .established ∨
      g .otherRisk = .established := by
  simp [treatment, grounds, eitherYes]

theorem sanitation_no_ground (g : Ground → FactStatus) :
    treatment.expected g = .negated ↔
      g .contamination = .negated ∧ g .vector = .negated ∧ g .otherRisk = .negated := by
  simp [treatment, grounds, FactStatus.or_eq_negated_iff]

@[legal_model] def isolation :
    LegalModel ((Ground → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 15 "1"
       "必要时，海关可以会同有关部门对交通运输工具实施隔离："
     supporting := [⟨treatment.reading.source, .relatedProvision, "本款共同事由。"⟩]
     methods := [.literal]
     conclusion := "隔离另查必要性与海关会同有关部门的实施方式。"
     scopeNote := "只核拟议隔离是否符合该款条件，不导出必须隔离。"
     externalFacts := ["卫生处理事由、隔离必要性、是否由海关会同有关部门实施。"] },
   fun g necessary joint => (treatment.expected g).and (necessary.and joint)⟩

theorem conveyance_joint_isolation (g : Ground → FactStatus) (n j : FactStatus) :
    isolation.expected g n j = .established ↔
      treatment.expected g = .established ∧ n = .established ∧ j = .established := by
  simp [isolation, FactStatus.and_eq_established_iff]

@[legal_model] def departureOrder :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 15 "2"
       "外国交通运输工具的负责人拒绝实施卫生处理的，除特殊情况外，海关应当责令该交通运输工具在其监督下立即离境。"
     methods := [.literal]
     conclusion := "负责人拒绝且无特殊情况才触发海关责令在其监督下立即离境的义务。"
     scopeNote := "仅评价外国交通运输工具负责人。身份不符或未明不评价，不另加第一款事由。"
     externalFacts := ["是否为外国交通运输工具的负责人、是否拒绝、是否有特殊情况。"] },
   fun responsible refused special =>
     if responsible = .established then refused.and special.not else .undetermined⟩

theorem foreign_refusal_order (r f s : FactStatus) :
    departureOrder.expected r f s = .established ↔
      r = .established ∧ f = .established ∧ s = .negated := by
  simp [departureOrder, guardYes, FactStatus.and_eq_established_iff, negative]

theorem foreign_order_limits (r f : FactStatus) (h : r ≠ .established) :
    (∀ s, departureOrder.expected r f s = .undetermined) ∧
    departureOrder.expected .established .established .established = .negated ∧
    departureOrder.expected .established .established .undetermined = .undetermined := by
  simp [departureOrder, h] <;> decide

@[legal_model] def certificate :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 16 "1"
       "海关依据检疫医师提供的检疫查验结果，对没有传播检疫传染病风险或者已经实施有效卫生处理的交通运输工具，签发进境检疫证或者出境检疫证。"
     methods := [.literal]
     conclusion := "海关依据检疫医师提供的结果，无传播风险和已有效处理任选其一即可满足实体条件。"
     scopeNote := "只核进出境交通运输工具签证依据，不从已处理推定处理有效。"
     externalFacts := ["检疫医师提供的查验结果依据、传播检疫传染病风险、已实施有效卫生处理。"] },
   fun basis risk effective => basis.and (risk.not.or effective)⟩

theorem quarantine_certificate_basis (b r e : FactStatus) :
    certificate.expected b r e = .established ↔
      b = .established ∧ (r = .negated ∨ e = .established) := by
  simp [certificate, FactStatus.and_eq_established_iff, eitherYes, negative]

theorem quarantine_certificate_alternatives (r e : FactStatus) :
    certificate.expected .established r .established = .established ∧
    certificate.expected .established .negated e = .established ∧
    certificate.expected .undetermined r .established = .undetermined := by
  cases r <;> cases e <;> decide

/-! ## 第18条　过境时不查验的规则和补给程序 -/

@[legal_model] def transitDefault : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 18 "1"
       "海关对过境的交通运输工具不实施检疫查验，但有证据表明该交通运输工具存在传播检疫传染病风险的除外。"
     methods := [.literal]
     conclusion := "过境且已核实没有该项风险证据，方能确认本款不查验规则适用。"
     scopeNote := "仅问不查验规则。过境身份不符或待查时未决，例外不推导实际查验。"
     externalFacts := ["过境属性、是否有证据表明存在传播检疫传染病风险。"] },
   fun transit evidence => if transit = .established then evidence.not else .undetermined⟩

theorem transit_evidence_exception (t e : FactStatus) :
    (transitDefault.expected t e = .established ↔ t = .established ∧ e = .negated) ∧
    (transitDefault.expected t e = .negated ↔ t = .established ∧ e = .established) := by
  cases t <;> cases e <;> decide

@[legal_model, legal_non_action] inductive Supply where
  | fuel | water | food | provisions
  deriving DecidableEq

@[legal_model] def supplies : LegalModel (List Supply) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 18 "2"
       "添加燃料、饮用水、食品和供应品的"
     methods := [.literal]
     conclusion := "按补给品种列举。"
     scopeNote := "只取过境补给分句。" },
   [.fuel, .water, .food, .provisions]⟩

@[legal_model] def supplyTerms : LegalModel.EnumerationMapping supplies where
  entries := [("燃料", [.fuel]), ("饮用水", [.water]), ("食品", [.food]), ("供应品", [.provisions])]

@[legal_model] def replenishment :
    LegalModel (FactStatus → (Supply → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 18 "2"
       "过境的交通运输工具在中国境内不得装卸货物、物品或者上下人员；添加燃料、饮用水、食品和供应品的，应当停靠在指定地点，在海关监督下进行。"
     supporting := [⟨supplies.reading.source, .relatedProvision, "补给品种。"⟩]
     methods := [.literal]
     conclusion := "和字连接品种，添加任一种都须同时核对停靠地点和海关监督。"
     scopeNote := "仅评价境内过境补给程序。未确认过境及补给时未决，不评价装卸和人员上下。"
     externalFacts := ["境内过境、逐种添加事实、指定地点停靠、海关监督。"] },
   fun transit added designated supervised =>
     if transit.and ((supplies.expected.map added).foldr FactStatus.or .negated) = .established
     then designated.and supervised else .undetermined⟩

theorem transit_supply_checks (t : FactStatus) (a : Supply → FactStatus) (d s : FactStatus) :
    replenishment.expected t a d s = .established ↔
      (t = .established ∧ (a .fuel = .established ∨ a .water = .established ∨
       a .food = .established ∨ a .provisions = .established)) ∧
      d = .established ∧ s = .established := by
  simp [replenishment, supplies, guardYes, FactStatus.and_eq_established_iff, eitherYes]

theorem transit_water_supervision (d : FactStatus) :
    transitDefault.expected .established .negated = .established ∧
    replenishment.expected .established (fun | .water => .established | _ => .negated)
      d .negated = .negated := by
  cases d <;> decide

/-! ## 第20条　完成前的单独存放、移运和提离，无法有效处理时的退运 -/

/-- 依次返回卫生处理并受监督、单独存放、禁止移运或提离的触发状态。 -/
@[legal_model] def cargoControl :
    LegalModel ((Ground → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 20 "1"
       "对有本法第十五条第一款规定情形的货物、物品，应当实施卫生处理，并接受海关监督；卫生处理完成前，相关货物、物品应当单独存放，未经海关准许不得移运或者提离。"
     supporting := [⟨treatment.reading.source, .relatedProvision, "只转引三项情形。"⟩,
                    ⟨cargoKinds.reading.source, .relatedProvision, "统称范围。"⟩]
     methods := [.literal, .systematic]
     conclusion := "完成前须单独存放。海关准许只影响所问移运或提离的禁令。"
     scopeNote := "针对已核属本法货物、物品的对象。第一值记录处理事由，不判断是否履行。"
     externalFacts := ["该批货物、物品的三项事由、当时处理是否完成、对本次移运或提离的准许。"] },
   fun g completed permission =>
     let due := treatment.expected g
     let separate := due.and completed.not
     (due, separate, separate.and permission.not)⟩

theorem cargo_control_ground_eq (g : Ground → FactStatus) (c p : FactStatus) :
    (cargoControl.expected g c p).1 = treatment.expected g := rfl

theorem cargo_separate_storage_eq (g : Ground → FactStatus) (c p : FactStatus) :
    (cargoControl.expected g c p).2.1 = (treatment.expected g).and c.not := rfl

theorem cargo_movement_restriction_eq (g : Ground → FactStatus) (c p : FactStatus) :
    (cargoControl.expected g c p).2.2 = ((treatment.expected g).and c.not).and p.not := rfl

theorem cargo_storage_ground_pending (g : Ground → FactStatus)
    (h : treatment.expected g = .undetermined) (p : FactStatus) :
    (cargoControl.expected g .negated p).2.1 = .undetermined := by
  rw [cargo_separate_storage_eq, h]
  rfl

-- 若第二项只取 completed.not，此处会误得（否、是、否），违反 cargo_separate_storage_eq。
example : cargoControl.expected (fun _ => .negated) .negated .negated =
    (.negated, .negated, .negated) := by decide

theorem cargo_movement_bar (g : Ground → FactStatus) (c p : FactStatus) :
    (cargoControl.expected g c p).2.2 = .established ↔
      (treatment.expected g = .established ∧ c = .negated) ∧ p = .negated := by
  simp [cargoControl, FactStatus.and_eq_established_iff, negative]

theorem cargo_storage_stages (g : Ground → FactStatus)
    (h : treatment.expected g = .established) (p : FactStatus) :
    cargoControl.expected g .negated p = (.established, .established, p.not) ∧
    cargoControl.expected g .established p = (.established, .negated, .negated) ∧
    cargoControl.expected g .undetermined .negated =
      (.established, .undetermined, .undetermined) := by
  simp only [cargoControl, h]
  cases p <;> decide

@[legal_model] def returnPower : LegalModel ((Ground → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_009", "2025-01-01"⟩ 20 "2"
       "对有本法第十五条第一款规定情形但无法实施有效卫生处理的货物、物品，海关可以决定不准其进境或者出境，或者予以退运、销毁；"
     supporting := [⟨treatment.reading.source, .relatedProvision, "转引处理事由。"⟩]
     methods := [.literal, .systematic]
     conclusion := "仅核退运这一选择，要求存在转引事由且无法实施有效卫生处理。"
     scopeNote := "对已核属货物、物品者，不判断其他处置或是否实际选择退运。"
     externalFacts := ["该批对象的处理事由、能否实施有效卫生处理。"] },
   fun g feasible => (treatment.expected g).and feasible.not⟩

theorem cargo_return_conditions (g : Ground → FactStatus) (f : FactStatus) :
    returnPower.expected g f = .established ↔
      (g .contamination = .established ∨ g .vector = .established ∨
        g .otherRisk = .established) ∧ f = .negated := by
  simp [returnPower, FactStatus.and_eq_established_iff, sanitation_any_ground, negative]

theorem cargo_incomplete_not_impossible (g : Ground → FactStatus)
    (h : treatment.expected g = .established) :
    (cargoControl.expected g .negated .established).2 = (.established, .negated) ∧
    returnPower.expected g .established = .negated ∧
    returnPower.expected g .undetermined = .undetermined ∧
    returnPower.expected g .negated = .established := by
  simp only [cargoControl, returnPower, h]
  decide

example :
    let g : Ground → FactStatus := fun | .otherRisk => .undetermined | _ => .negated
    treatment.expected g = .undetermined ∧
    (cargoControl.expected g .negated .negated).2.2 = .undetermined ∧
    returnPower.expected g .negated = .undetermined := by decide

-- 按原文顺序逐一核对主引和每一组辅引的位置。
example :
    let readings := [cargoKinds.reading, cargoChecks.reading, directions.reading, places.reading,
      grounds.reading, treatment.reading, isolation.reading, departureOrder.reading,
      certificate.reading, transitDefault.reading, supplies.reading, replenishment.reading,
      cargoControl.reading, returnPower.reading]
    readings.map (fun r =>
      let position := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
      (position r.source, r.supporting.map (fun e => position e.source))) =
      [((9, "1"), []), ((9, "1"), [(9, "1"), (9, "2")]), ((10, "1"), []), ((10, "1"), [(9, "1")]),
       ((15, "1"), [(15, "1.1"), (15, "1.2"), (15, "1.3")]),
       ((15, "1"), [(15, "1.1"), (15, "1.2"), (15, "1.3")]),
       ((15, "1"), [(15, "1")]), ((15, "2"), []), ((16, "1"), []),
       ((18, "1"), []), ((18, "2"), []), ((18, "2"), [(18, "2")]),
       ((20, "1"), [(15, "1"), (9, "1")]), ((20, "2"), [(15, "1")])] := rfl

end CnLaw.Semantics.FrontierHealthQuarantine.Inspection
