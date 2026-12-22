import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国核安全法》放射性废物处理、处置与关闭监护
2017-09-01 通过，2018-01-01 施行。第41、44至48条。
https://www.mee.gov.cn/ywgz/fgbz/fl/202110/t20211028_958223.shtml

每次针对同一事项。先查处理要求和送交顺序，再查处置档案、关闭事由与监护，最后核对费用。
主体或适用情境未确认时不评价履行。证据缺失或冲突未解的单项取未定。
否定只针对所查条件，不推定违法、处罚或免责。
-/

namespace CnLaw.Semantics.NuclearSafety.WasteLifecycle
open CnLaw CnLaw.Organization

@[legal_auxiliary "仅在给定范围成立时显示三值结果，不定义适用范围。"]
private def scopedResult (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_auxiliary "三值合取的否定真值表。"]
private theorem andNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定真值表。"]
private theorem orYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值结果在范围保护下的肯定与否定判据。"]
private theorem scopedSpec (s x : FactStatus) :
    (scopedResult s x = .established ↔ s = .established ∧ x = .established) ∧
    (scopedResult s x = .negated ↔ s = .established ∧ x = .negated) := by
  cases s <;> cases x <;> decide

/-- 两类单位任一身份即可进入核对。 -/
@[legal_model, legal_non_action] inductive WasteRole where
  | operator | processor
  deriving DecidableEq

@[legal_model] def roles :
    LegalModel (List WasteRole) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 41 "1"
       "核设施营运单位、放射性废物处理处置单位"
     methods := [.literal]
     conclusion := "两类单位任一身份即可进入核对。"
     scopeNote := "不要求兼具身份。" },
   [.operator, .processor]⟩

@[legal_model] def rolesTerms : LegalModel.EnumerationMapping roles :=
  { entries := [("核设施营运单位", [.operator]),
                ("放射性废物处理处置单位", [.processor])] }

@[legal_model] def protection :
    LegalModel ((WasteRole → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 41 "1"
       "核设施营运单位、放射性废物处理处置单位应当对放射性废物进行减量化、无害化处理、处置，确保永久安全。"
     methods := [.literal]
     conclusion := "对该单位相应处理、处置环节同时核对减量化、无害化和永久安全要求。"
     scopeNote := "只查放射性废物，不从处理措施推定永久安全。"
     externalFacts := ["两类身份及三项要求各自的符合情况。"] },
   fun role reduced harmless safe =>
     scopedResult ((roles.expected.map role).foldr FactStatus.or .negated)
       (reduced.and (harmless.and safe))⟩

theorem waste41_protection (r : WasteRole → FactStatus) (a b c : FactStatus) :
    let covered := r .operator = .established ∨ r .processor = .established
    let result := protection.expected r a b c
    (result = .established ↔ covered ∧ a = .established ∧ b = .established ∧ c = .established) ∧
    (result = .negated ↔ covered ∧ (a = .negated ∨ b = .negated ∨ c = .negated)) := by
  simp [protection, roles, scopedSpec, orYes, FactStatus.and_eq_established_iff, andNo]

/-- 逐类核对自产固废与不能经净化排放的自产废液。 -/
@[legal_model, legal_non_action] inductive WasteStream where
  | solid | liquid
  deriving DecidableEq

@[legal_model] def streams :
    LegalModel (List WasteStream) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 44 "1"
       "放射性固体废物和不能经净化排放的放射性废液"
     methods := [.literal]
     conclusion := "逐类核对自产固废与不能经净化排放的自产废液。"
     scopeNote := "液体类别已包含排放限制，不由未净化倒推不能净化排放。" },
   [.solid, .liquid]⟩

@[legal_model] def streamsTerms : LegalModel.EnumerationMapping streams :=
  { entries := [("放射性固体废物", [.solid]),
                ("不能经净化排放的放射性废液", [.liquid])] }

@[legal_model] def delivery :
    LegalModel (FactStatus → (WasteStream → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 44 "1"
       "核设施营运单位应当对其产生的放射性固体废物和不能经净化排放的放射性废液进行处理，使其转变为稳定的、标准化的固体废物后，及时送交放射性废物处置单位处置。"
     methods := [.literal]
     conclusion := "任一类自产物存在即有处理义务。经处理转为稳定且标准化固体后，及时送交义务进入履行阶段。"
     scopeNote := "第二项仅查送交阶段是否到来，不评价实际送交或及时性。"
     externalFacts := ["营运单位、各类自产物存在、该批是否经处理转固、物料稳定性与标准化的独立检测结果。"] },
   fun operator own converted stable standard =>
     let duty := (streams.expected.map own).foldr FactStatus.or .negated
     (scopedResult operator duty,
      scopedResult operator (duty.and (converted.and (stable.and standard))))⟩

theorem waste44_delivery_stages (o : FactStatus) (f : WasteStream → FactStatus)
    (c s t : FactStatus) :
    let result := delivery.expected o f c s t
    let present := f .solid = .established ∨ f .liquid = .established
    let absent := f .solid = .negated ∧ f .liquid = .negated
    (result.1 = .established ↔ o = .established ∧ present) ∧
    (result.1 = .negated ↔ o = .established ∧ absent) ∧
    (result.2 = .established ↔ o = .established ∧ present ∧ c = .established ∧
      s = .established ∧ t = .established) ∧
    (result.2 = .negated ↔ o = .established ∧
      (absent ∨ c = .negated ∨ s = .negated ∨ t = .negated)) := by
  simp [delivery, streams, scopedSpec, orYes, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, andNo]

@[legal_model] def gas :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 44 "2"
       "核设施营运单位应当对其产生的放射性废气进行处理，达到国家放射性污染防治标准后，方可排放。"
     methods := [.literal]
     conclusion := "自产废气须处理。拟排放时分别检查此前已处理和此前已达标。"
     scopeNote := "只查本款前提，不授予排放许可。"
     externalFacts := ["营运单位、自产放射性废气、排放前已处理和已达到国家放射性污染防治标准。"] },
   fun operator own treated met =>
     (scopedResult operator own, scopedResult (operator.and own) (treated.and met))⟩

theorem waste44_gas_checks (o g t m : FactStatus) :
    let result := gas.expected o g t m
    (result.1 = .established ↔ o = .established ∧ g = .established) ∧
    (result.1 = .negated ↔ o = .established ∧ g = .negated) ∧
    (result.2 = .established ↔ (o = .established ∧ g = .established) ∧
      t = .established ∧ m = .established) ∧
    (result.2 = .negated ↔ (o = .established ∧ g = .established) ∧
      (t = .negated ∨ m = .negated)) := by
  simp [gas, scopedSpec, FactStatus.and_eq_established_iff, andNo]

@[legal_model] def disposal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 45 "1"
       "放射性废物处置单位应当按照国家放射性污染防治标准的要求，对其接收的放射性废物进行处置。"
     methods := [.literal]
     conclusion := "接收即须依标准处置。另核实际处置及其符合标准的情况。"
     scopeNote := "不以送交推定接收。"
     externalFacts := ["处置单位、已接收放射性废物、已处置、符合国家放射性污染防治标准。"] },
   fun unit received done conforms =>
     (scopedResult unit received, scopedResult (unit.and received) (done.and conforms))⟩

theorem waste45_receipt (u r d c : FactStatus) :
    let result := disposal.expected u r d c
    (result.1 = .established ↔ u = .established ∧ r = .established) ∧
    (result.1 = .negated ↔ u = .established ∧ r = .negated) ∧
    (result.2 = .established ↔ (u = .established ∧ r = .established) ∧
      d = .established ∧ c = .established) ∧
    (result.2 = .negated ↔ (u = .established ∧ r = .established) ∧
      (d = .negated ∨ c = .negated)) := by
  simp [disposal, scopedSpec, FactStatus.and_eq_established_iff, andNo]

/-- 四项明列事项及其他有关事项均须如实记录。 -/
@[legal_model, legal_non_action] inductive RecordField where
  | origin | amount | traits | location | other
  deriving DecidableEq

@[legal_model] def entries :
    LegalModel (List RecordField) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 45 "2"
       "来源、数量、特征、存放位置等与处置活动有关的事项"
     methods := [.literal]
     conclusion := "四项明列事项及其他有关事项均须如实记录。"
     scopeNote := "其他项仅在查明无其他适用事项或均已如实记录时肯定。" },
   [.origin, .amount, .traits, .location, .other]⟩

@[legal_model] def entriesTerms : LegalModel.EnumerationMapping entries :=
  { entries := [("来源", [.origin]),
                ("数量", [.amount]),
                ("特征", [.traits]),
                ("存放位置", [.location]),
                ("等与处置活动有关的事项", [.other])] }

@[legal_model] def records :
    LegalModel (FactStatus → FactStatus → (RecordField → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 45 "2"
       "放射性废物处置单位应当建立放射性废物处置情况记录档案，如实记录处置的放射性废物的来源、数量、特征、存放位置等与处置活动有关的事项。记录档案应当永久保存。"
     methods := [.literal]
     conclusion := "分别核对建档并如实记录、建档并永久保存。记录不实不能免去保存要求。"
     scopeNote := "针对已处置的放射性废物。仍在保存不能单独证明永久保存。"
     externalFacts := ["处置单位、建档、逐项记载是否属实、保存安排是否满足永久保存要求。"] },
   fun unit created truthful retained =>
     (scopedResult unit (created.and (FactStatus.all (entries.expected.map truthful))),
      scopedResult unit (created.and retained))⟩

theorem waste45_archive (u c p : FactStatus) (f : RecordField → FactStatus) :
    let result := records.expected u c f p
    (result.1 = .established ↔ u = .established ∧ c = .established ∧
      ∀ x, f x = .established) ∧
    (result.1 = .negated ↔ u = .established ∧ (c = .negated ∨ ∃ x, f x = .negated)) ∧
    (result.2 = .established ↔ u = .established ∧ c = .established ∧ p = .established) ∧
    (result.2 = .negated ↔ u = .established ∧ (c = .negated ∨ p = .negated)) := by
  have every : (∀ x, f x = .established) ↔ f .origin = .established ∧
      f .amount = .established ∧ f .traits = .established ∧ f .location = .established ∧
      f .other = .established :=
    ⟨fun h => ⟨h _, h _, h _, h _, h _⟩, fun h x => by cases x <;> simp [h]⟩
  have missing : (∃ x, f x = .negated) ↔ f .origin = .negated ∨ f .amount = .negated ∨
      f .traits = .negated ∨ f .location = .negated ∨ f .other = .negated := by
    constructor
    · rintro ⟨x, hx⟩
      cases x <;> simp [hx]
    · rintro (h|h|h|h|h) <;> exact ⟨_, h⟩
  simp [records, entries, scopedSpec, FactStatus.all, FactStatus.and_eq_established_iff,
    andNo, every, missing]

/-- 四项事由择一即可，同时触发关闭手续和永久标记要求。 -/
@[legal_model, legal_non_action] inductive Ground where
  | expiry | capacity | change | other
  deriving DecidableEq

@[legal_model] def grounds :
    LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 46 "2"
       "放射性废物处置设施有下列情形之一的，应当依法办理关闭手续，并在划定的区域设置永久性标记："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 46 "2.1"
          "（一）设计服役期届满；", .relatedProvision, "关闭事由第1项。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 46 "2.2"
          "（二）处置的放射性废物已经达到设计容量；", .relatedProvision, "关闭事由第2项。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 46 "2.3"
          "（三）所在地区的地质构造或者水文地质等条件发生重大变化，不适宜继续处置放射性废物；", .relatedProvision, "关闭事由第3项。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 46 "2.4"
          "（四）法律、行政法规规定的其他需要关闭的情形。", .relatedProvision, "关闭事由第4项。"⟩]
     conclusion := "四项事由择一即可，同时触发关闭手续和永久标记要求。"
     scopeNote := "第四项须有法律或行政法规依据。" },
   [.expiry, .capacity, .change, .other]⟩

@[legal_model] def groundsTerms : LegalModel.EnumerationMapping grounds :=
  { entries := [("设计服役期届满", [.expiry]),
                ("处置的放射性废物已经达到设计容量", [.capacity]),
                ("所在地区的地质构造或者水文地质等条件发生重大变化，不适宜继续处置放射性废物", [.change]),
                ("法律、行政法规规定的其他需要关闭的情形", [.other])] }

@[legal_model] def closure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 46 "2"
       "放射性废物处置设施有下列情形之一的，应当依法办理关闭手续，并在划定的区域设置永久性标记："
     methods := [.literal]
     supporting := grounds.reading.supporting
     conclusion := "第三项须同时具备相关条件重大变化和不适宜继续处置。两项义务共同触发。"
     scopeNote := "首项为依法办理手续，次项为在划定区域设置永久性标记。不推定已经关闭。"
     externalFacts := ["放射性废物处置设施、设计服役期届满、已达设计容量、地质构造或水文地质等条件重大变化、不适宜继续处置、其他法定事由。"] },
   fun facility expired full changed unfit other =>
     let evidence : Ground → FactStatus
       | .expiry => expired
       | .capacity => full
       | .change => changed.and unfit
       | .other => other
     let due := scopedResult facility ((grounds.expected.map evidence).foldr FactStatus.or .negated)
     (due, due)⟩

theorem waste46_closure_duties (f e c m u o : FactStatus) :
    let result := closure.expected f e c m u o
    result.1 = result.2 ∧
    (result.1 = .established ↔ f = .established ∧
      (e = .established ∨ c = .established ∨ (m = .established ∧ u = .established) ∨
        o = .established)) ∧
    (result.1 = .negated ↔ f = .established ∧ e = .negated ∧ c = .negated ∧
      (m = .negated ∨ u = .negated) ∧ o = .negated) := by
  simp [closure, grounds, scopedSpec, orYes, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, andNo]

/-- 其余三项排除后，重大变化不能代替适宜性评价。 -/
theorem waste46_suitability (u : FactStatus) :
    closure.expected .established .negated .negated .established u .negated = (u, u) := by
  cases u <;> decide

@[legal_model] def preparation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "1"
       "放射性废物处置设施关闭前，放射性废物处置单位应当编制放射性废物处置设施关闭安全监护计划，报国务院核安全监督管理部门批准。"
     methods := [.literal]
     conclusion := "关闭前既要编制计划，也要将该计划报请批准。"
     scopeNote := "只评价关闭前编制和报请，不由报请推定已获批准。"
     externalFacts := ["处置单位、关闭前由本单位编制、关闭前本单位已向国务院核安全监督管理部门报请批准。"] },
   fun unit drafted submitted => scopedResult unit (drafted.and submitted)⟩

theorem waste47_before_closure (u d s : FactStatus) :
    (preparation.expected u d s = .established ↔
      u = .established ∧ d = .established ∧ s = .established) ∧
    (preparation.expected u d s = .negated ↔
      u = .established ∧ (d = .negated ∨ s = .negated)) := by
  simp [preparation, scopedSpec, FactStatus.and_eq_established_iff, andNo]

/-- 第一项分别核对责任人和该人的责任，另核费用、措施和期限。 -/
@[legal_model, legal_non_action] inductive PlanField where
  | person | responsibility | cost | measures | period
  deriving DecidableEq

@[legal_model] def contents :
    LegalModel (List PlanField) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "2"
       "安全监护计划应当包括下列主要内容："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "2.1"
          "（一）安全监护责任人及其责任；", .relatedProvision, "计划内容第1项。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "2.2"
          "（二）安全监护费用；", .relatedProvision, "计划内容第2项。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "2.3"
          "（三）安全监护措施；", .relatedProvision, "计划内容第3项。"⟩,
       ⟨.inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "2.4"
          "（四）安全监护期限。", .relatedProvision, "计划内容第4项。"⟩]
     conclusion := "第一项分别核对责任人和该人的责任，另核费用、措施和期限。"
     scopeNote := "只查主要内容，不排除其他要求。" },
   [.person, .responsibility, .cost, .measures, .period]⟩

@[legal_model] def contentsTerms : LegalModel.EnumerationMapping contents :=
  { entries := [("安全监护责任人", [.person]),
                ("其责任", [.responsibility]),
                ("安全监护费用", [.cost]),
                ("安全监护措施", [.measures]),
                ("安全监护期限", [.period])] }

@[legal_model] def plan :
    LegalModel ((PlanField → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "2"
       "安全监护计划应当包括下列主要内容："
     methods := [.literal]
     supporting := contents.reading.supporting
     conclusion := "四项主要内容必须齐备，列明责任人不能替代载明其责任。"
     scopeNote := "不评价措施质量、费用是否充足或审批结果。"
     externalFacts := ["计划对各项内容的记载情况。"] },
   fun included => FactStatus.all (contents.expected.map included)⟩

theorem waste47_plan_contents (f : PlanField → FactStatus) :
    (plan.expected f = .established ↔ f .person = .established ∧
      f .responsibility = .established ∧ f .cost = .established ∧ f .measures = .established ∧
      f .period = .established) ∧
    (plan.expected f = .negated ↔ f .person = .negated ∨ f .responsibility = .negated ∨
      f .cost = .negated ∨ f .measures = .negated ∨ f .period = .negated) := by
  simp [plan, contents, FactStatus.all, FactStatus.and_eq_established_iff, andNo]

@[legal_model] def custody :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 47 "3"
       "放射性废物处置设施关闭后，放射性废物处置单位应当按照经批准的安全监护计划进行安全监护；经国务院核安全监督管理部门会同国务院有关部门批准后，将其交由省、自治区、直辖市人民政府进行监护管理。"
     methods := [.literal]
     conclusion := "关闭触发按经批准计划监护的义务。另查是否具备经批准的计划、是否已获移交所需的会同批准。"
     scopeNote := "只核关闭后向省级人民政府移交的批准前提，不认定实际移交、责任终止或监护履行。"
     externalFacts := ["处置单位、设施已关闭、监护计划获批、国务院核安全监督管理部门会同国务院有关部门已批准移交。"] },
   fun unit closed approved joint =>
     let scope := unit.and closed
     (scopedResult unit closed, scopedResult scope approved, scopedResult scope joint)⟩

theorem waste47_custody_stages (u c a j : FactStatus) :
    custody.expected u c a j =
      if u = .established then
        if c = .established then (.established, a, j) else (c, .undetermined, .undetermined)
      else (.undetermined, .undetermined, .undetermined) := by
  cases u <;> cases c <;> rfl

/-- 移交批准未取得，不消灭关闭后已触发的监护义务。 -/
theorem waste47_no_transfer_approval (a : FactStatus) :
    custody.expected .established .established a .negated = (.established, a, .negated) := by
  rfl

@[legal_model] def spentFuel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 48 "1"
       "核设施营运单位应当按照国家规定缴纳乏燃料处理处置费用，列入生产成本。"
     methods := [.literal]
     conclusion := "按规定缴费与列入生产成本均须满足。"
     scopeNote := "只查乏燃料处理处置费用，不推定放射性废物处置费用已预提。"
     externalFacts := ["核设施营运单位、按国家规定缴费、该费用计入生产成本。"] },
   fun operator paid booked => scopedResult operator (paid.and booked)⟩

theorem waste48_fuel_cost (u p b : FactStatus) :
    (spentFuel.expected u p b = .established ↔
      u = .established ∧ p = .established ∧ b = .established) ∧
    (spentFuel.expected u p b = .negated ↔
      u = .established ∧ (p = .negated ∨ b = .negated)) := by
  simp [spentFuel, scopedSpec, FactStatus.and_eq_established_iff, andNo]

/-- 两类费用都须预提。 -/
@[legal_model, legal_non_action] inductive Fee where
  | retirement | disposal
  deriving DecidableEq

@[legal_model] def fees :
    LegalModel (List Fee) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 48 "2"
       "核设施退役费用、放射性废物处置费用"
     methods := [.literal]
     conclusion := "两类费用都须预提。"
     scopeNote := "不含第一款的乏燃料处理处置费用。" },
   [.retirement, .disposal]⟩

@[legal_model] def feesTerms : LegalModel.EnumerationMapping fees :=
  { entries := [("核设施退役费用", [.retirement]),
                ("放射性废物处置费用", [.disposal])] }

@[legal_model] def reserve :
    LegalModel (FactStatus → (Fee → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_066", "2018-01-01"⟩ 48 "2"
       "核设施营运单位应当预提核设施退役费用、放射性废物处置费用，列入投资概算、生产成本，专门用于核设施退役、放射性废物处置。"
     methods := [.literal]
     conclusion := "逐项核对预提，再合并检查投资概算、生产成本和专用限制。"
     scopeNote := "按两类费用整体核对，不设分摊比例，不推定各项资金可以互用。"
     externalFacts := ["核设施营运单位、各项预提、按适用规则列入投资概算和生产成本、专用于核设施退役和放射性废物处置。"] },
   fun operator accrued estimate cost dedicated =>
     scopedResult operator ((FactStatus.all (fees.expected.map accrued)).and
       (estimate.and (cost.and dedicated)))⟩

theorem waste48_reserve_controls (u : FactStatus) (f : Fee → FactStatus) (e c d : FactStatus) :
    let result := reserve.expected u f e c d
    (result = .established ↔ u = .established ∧
      (f .retirement = .established ∧ f .disposal = .established) ∧
      e = .established ∧ c = .established ∧ d = .established) ∧
    (result = .negated ↔ u = .established ∧
      ((f .retirement = .negated ∨ f .disposal = .negated) ∨
        e = .negated ∨ c = .negated ∨ d = .negated)) := by
  simp [reserve, fees, scopedSpec, FactStatus.all, FactStatus.and_eq_established_iff, andNo]

-- 合成对照。稳定性仍待核时须处理，尚不能认定已到及时送交阶段。
example : delivery.expected .established (fun x => if x = .solid then .established else .undetermined)
    .established .undetermined .established = (.established, .undetermined) := by decide

example : gas.expected .negated .established .negated .negated =
    (.undetermined, .undetermined) := rfl

example : records.expected .established .established
    (fun x => if x = .other then .undetermined else .established) .negated =
    (.undetermined, .negated) := by decide

-- 已达设计容量即足够，无需等待其他事由查明。
example : closure.expected .established .undetermined .established .undetermined
    .undetermined .undetermined = (.established, .established) := by decide

example : plan.expected (fun x => if x = .responsibility then .negated else .established) =
    .negated := by decide

example : reserve.expected .established (fun _ => .established) .established
    .established .negated = .negated := by decide

-- 按条文次序逐一锁定主法源和各支持项。
example :
    [roles.reading,
     protection.reading,
     streams.reading,
     delivery.reading,
     gas.reading,
     disposal.reading,
     entries.reading,
     records.reading,
     grounds.reading,
     closure.reading,
     preparation.reading,
     contents.reading,
     plan.reading,
     custody.reading,
     spentFuel.reading,
     fees.reading,
     reserve.reading].map (fun r =>
      ((r.source.provision.article, r.source.provision.paragraph),
       r.supporting.map (fun a => (a.source.provision.article, a.source.provision.paragraph)))) =
    [((41, "1"), []),
     ((41, "1"), []),
     ((44, "1"), []),
     ((44, "1"), []),
     ((44, "2"), []),
     ((45, "1"), []),
     ((45, "2"), []),
     ((45, "2"), []),
     ((46, "2"), [(46, "2.1"), (46, "2.2"), (46, "2.3"), (46, "2.4")]),
     ((46, "2"), [(46, "2.1"), (46, "2.2"), (46, "2.3"), (46, "2.4")]),
     ((47, "1"), []),
     ((47, "2"), [(47, "2.1"), (47, "2.2"), (47, "2.3"), (47, "2.4")]),
     ((47, "2"), [(47, "2.1"), (47, "2.2"), (47, "2.3"), (47, "2.4")]),
     ((47, "3"), []),
     ((48, "1"), []),
     ((48, "2"), []),
     ((48, "2"), [])] := rfl

end CnLaw.Semantics.NuclearSafety.WasteLifecycle
