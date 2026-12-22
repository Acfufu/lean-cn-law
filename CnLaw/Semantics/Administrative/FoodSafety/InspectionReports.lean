import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国食品安全法》逐批检验、委托与报告
2025-09-12 第三次修正，2025-12-01 施行。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202603/t20260325_4565776.html

第81、84至86、89、90条节选。先按单批查检验义务，再区分机构准入、
检验实施和报告形式，最后核对委托与添加剂检验。每次只查同一对象。
各入口的首项为主体及事项范围，证据矛盾或主体不符时不作个案判断。
-/

namespace CnLaw.Semantics.FoodSafety.InspectionReports
open CnLaw CnLaw.Organization

/-- 对生产企业自产的一批婴幼儿配方食品，分别查逐批检验要求与应检未检。 -/
@[legal_model] def batchCheck :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 81 "1"
        "婴幼儿配方食品生产企业应当实施从原料进厂到成品出厂的全过程质量控制，对出厂的婴幼儿配方食品实施逐批检验，保证食品安全。"
     methods := [.literal]
     conclusion := "逐批要求指向每一出厂批次。实际受检只影响漏检判断。"
     scopeNote := "出厂范围按该批是否属于出厂产品核实，不推定须等到出厂后才检验。"
     externalFacts := ["生产企业及自产婴幼儿配方食品、该批是否属出厂范围、是否已对该批实施检验。"] },
   fun producer outgoing tested =>
     if producer = .established then (outgoing, outgoing.and tested.not)
     else (.undetermined, .undetermined)⟩

theorem formula_batch_omission (o t : FactStatus) :
    (batchCheck.expected .established o t).1 = o ∧
    ((batchCheck.expected .established o t).2 = .established ↔
      o = .established ∧ t = .negated) ∧
    ((batchCheck.expected .established o t).2 = .negated ↔
      o = .negated ∨ t = .established) := by
  cases o <;> cases t <;> decide

/-- 只查一般规则的先决条件。另法有规定时，须转查该法才能判断。 -/
@[legal_model] def priorRecognition :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 84 "1"
        "食品检验机构按照国家有关认证认可的规定取得资质认定后，方可从事食品检验活动。但是，法律另有规定的除外。"
     methods := [.literal]
     conclusion := "无另法规定时，开始检验前须已依法取得资质认定。事后取得不能满足先后要求。"
     scopeNote := "只查一般准入条件，不由资质认定推出机构符合全法。"
     externalFacts := ["食品检验机构及检验事项、另法特别规定是否适用、开始前是否已依法取得认定。"] },
   fun agency special prior =>
     if agency = .established ∧ special = .negated then prior else .undetermined⟩

theorem food_recognition_timing (s p : FactStatus) :
    (priorRecognition.expected .established s p = .established ↔
      s = .negated ∧ p = .established) ∧
    (priorRecognition.expected .established s p = .negated ↔
      s = .negated ∧ p = .negated) := by
  cases s <;> cases p <;> decide

/-- 对机构检验查同一实际检验人是否经指定并独立实施。 -/
@[legal_model] def performance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 85 "1"
        "食品检验由食品检验机构指定的检验人独立进行。"
     methods := [.literal]
     conclusion := "指定关系和独立实施必须同时具备，任一明确欠缺即不满足本款。"
     scopeNote := "仅核机构检验的实施方式，不推断数据真实。"
     externalFacts := ["机构检验及实际检验人、机构指定、独立实施。"] },
   fun scope assigned independent =>
     if scope = .established then assigned.and independent else .undetermined⟩

theorem food_inspector_independence (a i : FactStatus) :
    (performance.expected .established a i = .established ↔
      a = .established ∧ i = .established) ∧
    (performance.expected .established a i = .negated ↔
      a = .negated ∨ i = .negated) := by
  cases a <;> cases i <;> decide

/-- 机构公章与检验人签章分属两方。检验人签名、盖章可并存。 -/
@[legal_model] def reportForm :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 86 "1"
        "食品检验报告应当加盖食品检验机构公章，并有检验人的签名或者盖章。"
     methods := [.literal]
     conclusion := "或者仅连接检验人的两种方式，任何一种都不能替代机构公章。"
     scopeNote := "只判断签章形式，不判断报告效力或责任。"
     externalFacts := ["机构出具的检验报告、机构公章、该检验人签名、该检验人盖章。"] },
   fun scope official signed sealed =>
     if scope = .established then official.and (signed.or sealed) else .undetermined⟩

theorem food_report_signatures (o s p : FactStatus) :
    (reportForm.expected .established o s p = .established ↔
      o = .established ∧ (s = .established ∨ p = .established)) ∧
    (reportForm.expected .established o s p = .negated ↔
      o = .negated ∨ (s = .negated ∧ p = .negated)) := by
  cases o <;> cases s <;> cases p <;> decide

/-- 两个输出分别核对自行检验与委托所选机构是否有本款依据。 -/
@[legal_model] def producerRoutes :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 89 "1"
        "食品生产企业可以自行对所生产的食品进行检验，也可以委托符合本法规定的食品检验机构进行检验。"
     methods := [.literal]
     conclusion := "对本企业生产的食品，两种途径可供选择。受托机构合规限制仅修饰委托。"
     scopeNote := "只核自产食品的两种途径，不判断企业实际选择、是否履行或其他许可依据。"
     externalFacts := ["食品生产企业、是否自产、拟受托机构是否符合本法规定。"] },
   fun producer own compliant =>
     if producer = .established then (own, own.and compliant)
     else (.undetermined, .undetermined)⟩

theorem food_producer_route_limits (own c : FactStatus) :
    (producerRoutes.expected .established own c).1 = own ∧
    ((producerRoutes.expected .established own c).2 = .established ↔
      own = .established ∧ c = .established) ∧
    ((producerRoutes.expected .established own c).2 = .negated ↔
      own = .negated ∨ c = .negated) := by
  cases own <;> cases c <;> decide

/-- 自产出厂配方食品即使有两种检验途径，仍可发生该批漏检。 -/
theorem formula_routes_without_testing (c : FactStatus) :
    producerRoutes.expected .established .established c = (.established, c) ∧
    batchCheck.expected .established .established .negated = (.established, .established) := by
  cases c <;> decide

/-- 转用机构检验的实施与签章规则，分别给出结果，避免一处缺失掩盖另一项。 -/
@[legal_model] def additiveReport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_052", "2025-12-01"⟩ 90 "1"
        "食品添加剂的检验，适用本法有关食品检验的规定。"
     methods := [.literal, .systematic]
     supporting := [⟨performance.reading.source, .relatedProvision, "机构指定和独立实施。"⟩,
                    ⟨reportForm.reading.source, .relatedProvision, "机构公章和检验人签章。"⟩]
     conclusion := "检验对象为食品添加剂时，机构检验及其报告仍分别适用实施与签章要求。"
     scopeNote := "仅查同一机构检验及所出报告，不将食品添加剂等同于食品。"
     externalFacts := ["食品添加剂机构检验及其报告、指定、独立实施、公章、检验人签名与盖章。"] },
   fun scope a i o s p => (performance.expected scope a i, reportForm.expected scope o s p)⟩

theorem additive_inspection_components (a i o s p : FactStatus) :
    let result := additiveReport.expected .established a i o s p
    ((result.1 = .established ↔ a = .established ∧ i = .established) ∧
     (result.1 = .negated ↔ a = .negated ∨ i = .negated)) ∧
    ((result.2 = .established ↔ o = .established ∧ (s = .established ∨ p = .established)) ∧
     (result.2 = .negated ↔ o = .negated ∨ (s = .negated ∧ p = .negated))) := by
  exact ⟨food_inspector_independence a i, food_report_signatures o s p⟩

theorem additive_form_without_independence (a p : FactStatus) :
    additiveReport.expected .established a .negated .established .established p =
      (.negated, .established) := by
  cases a <;> cases p <;> decide

theorem food_inspection_scope_pending (scope a i o s p : FactStatus) (h : scope ≠ .established) :
    batchCheck.expected scope a i = (.undetermined, .undetermined) ∧
    priorRecognition.expected scope a i = .undetermined ∧
    performance.expected scope a i = .undetermined ∧
    reportForm.expected scope o s p = .undetermined ∧
    producerRoutes.expected scope a i = (.undetermined, .undetermined) ∧
    additiveReport.expected scope a i o s p = (.undetermined, .undetermined) := by
  cases scope <;> first | contradiction | exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

-- 已有机构公章，检验人未签名时，盖章待查与确认未盖章的结果不同。
example : additiveReport.expected .established .established .established
    .established .negated .undetermined = (.established, .undetermined) ∧
    additiveReport.expected .established .established .established
    .established .negated .negated = (.established, .negated) := by decide

example : [batchCheck.reading, priorRecognition.reading, performance.reading,
    reportForm.reading, producerRoutes.reading, additiveReport.reading].map
    (fun r => ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((81,"1"), []), ((84,"1"), []), ((85,"1"), []), ((86,"1"), []),
     ((89,"1"), []), ((90,"1"), [(85,"1"), (86,"1")])] := rfl

end CnLaw.Semantics.FoodSafety.InspectionReports
