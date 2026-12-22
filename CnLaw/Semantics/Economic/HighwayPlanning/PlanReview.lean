import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国公路法》规划的编制、报批、备案与修改
2017-11-05 施行文本，第11至16条选款。
https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml

同一道路、同一规划、同一次程序分别取证。先核专用性质与编制要求，
再查县乡备案、专用公路审核与修改程序。未知或相互冲突的单项证据记未定。
报请批准不等于已经获批。各项否定仅限于所问条件，不判规划效力。
-/

namespace CnLaw.Semantics.HighwayPlanning
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值合取的否定条件，供逐项核对缺件"]
private theorem missing (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定条件，供逐项核对替代事实"]
private theorem present (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 对同一候选单位核定建设、养护、管理和运输服务对象。 -/
@[legal_model] def dedicatedRoad :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 11 "2" "专用公路是指由企业或者其他单位建设、养护、管理，专为或者主要为本企业或者本单位提供运输服务的道路。"
     methods := [.literal]
     conclusion := "建设、养护和管理须归于同一企业或其他单位，专为或主要为该单位运输均可。"
     scopeNote := "只核该单位对应的定义要件。主要程度由外部核定，不设比例。"
     externalFacts := ["该单位建设、养护、管理，专为该单位服务、主要为该单位服务（可为非专属），两种表述分别取证。"] },
   fun built kept managed exclusive primary =>
     ((built.and kept).and managed).and (exclusive.or primary)⟩

theorem highway_dedicated_criteria (b k m e p) :
    (dedicatedRoad.expected b k m e p = .established ↔
      ((b = .established ∧ k = .established) ∧ m = .established) ∧
        (e = .established ∨ p = .established)) ∧
    (dedicatedRoad.expected b k m e p = .negated ↔
      ((b = .negated ∨ k = .negated) ∨ m = .negated) ∨
        (e = .negated ∧ p = .negated)) := by
  simp only [dedicatedRoad, FactStatus.and_eq_established_iff, present, missing,
    FactStatus.or_eq_negated_iff, and_self]

/-- 依次核编制依据和规划协调。 -/
@[legal_model] def planningBasis :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 12 "1" "公路规划应当根据国民经济和社会发展以及国防建设的需要编制，与城市建设发展规划和其他方式的交通运输发展规划相协调。"
     methods := [.literal]
     conclusion := "国民经济和社会发展需要与国防建设需要均须考虑，两个协调对象也须分别满足。"
     scopeNote := "两项结果独立，不推定已获批准。"
     externalFacts := ["依据经济社会发展需要、依据国防建设需要、与城市建设发展规划协调、与其他运输方式发展规划协调。"] },
   fun economy defence urban modes => (economy.and defence, urban.and modes)⟩

theorem highway_plan_basis (a b c d) :
    let r := planningBasis.expected a b c d
    (r.1 = .established ↔ a = .established ∧ b = .established) ∧
    (r.1 = .negated ↔ a = .negated ∨ b = .negated) ∧
    (r.2 = .established ↔ c = .established ∧ d = .established) ∧
    (r.2 = .negated ↔ c = .negated ∨ d = .negated) :=
  ⟨FactStatus.and_eq_established_iff a b, missing a b,
    FactStatus.and_eq_established_iff c d, missing c d⟩

/-- 分别追踪总体规划不符与当年建设用地漏列。 -/
@[legal_model] def landOmissions :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 13 "1" "公路建设用地规划应当符合土地利用总体规划，当年建设用地应当纳入年度建设用地计划。"
     methods := [.literal]
     conclusion := "用地规划是否符合总体规划独立核查。年度漏列还要求该地属于当年建设用地。"
     scopeNote := "只核本条两项要求，现实规划文件的适用与衔接另核。"
     externalFacts := ["符合土地利用总体规划、该地属当年建设用地、已纳入年度建设用地计划。"] },
   fun conforms current included => (conforms.not, current.and included.not)⟩

theorem highway_land_checks (a b c) :
    let r := landOmissions.expected a b c
    (r.1 = .established ↔ a = .negated) ∧ (r.1 = .negated ↔ a = .established) ∧
    (r.2 = .established ↔ b = .established ∧ c = .negated) ∧
    (r.2 = .negated ↔ b = .negated ∨ c = .established) := by
  cases a <;> cases b <;> cases c <;> decide

/-- 县道须先经本级审定再报上一级政府批准。 -/
@[legal_model] def countyApproval :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 14 "3" "县道规划由县级人民政府交通主管部门会同同级有关部门编制，经本级人民政府审定后，报上一级人民政府批准。"
     methods := [.literal]
     conclusion := "会同编制、本级审定在报批之前、上一级政府批准共同构成按本款获批。"
     scopeNote := "只核县道。顺序事实含审定和报请，不从批准倒推。"
     externalFacts := ["县级交通主管部门编制、会同同级有关部门、本级政府审定后才报上一级政府、该上一级政府批准。"] },
   fun lead joint prior approved => (lead.and joint).and (prior.and approved)⟩

/-- 乡道的编制主体与协助者不可互换。 -/
@[legal_model] def townshipApproval :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 14 "4" "乡道规划由县级人民政府交通主管部门协助乡、民族乡、镇人民政府编制，报县级人民政府批准。"
     methods := [.literal]
     conclusion := "乡级政府编制、县级交通主管部门协助并报县级政府获批，才确认按本款获批。"
     scopeNote := "只核乡道，不加县道的本级审定步骤。"
     externalFacts := ["乡、民族乡或镇政府编制、县级交通主管部门协助、报县级政府并获批准。"] },
   fun lead aid approved => lead.and (aid.and approved)⟩

/-- 第一项为备案义务触发，第二项为义务已触发而尚未向指定机关备案。 -/
@[legal_model] def localFiling :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 14 "5" "依照第三款、第四款规定批准的县道、乡道规划，应当报批准机关的上一级人民政府交通主管部门备案。"
     methods := [.literal, .systematic]
     supporting := [⟨countyApproval.reading.source, .relatedProvision, "县道按第三款核定批准。"⟩,
                    ⟨townshipApproval.reading.source, .relatedProvision, "乡道按第四款核定批准。"⟩]
     conclusion := "依对应款获批才触发本款备案，受报部门以批准机关为层级起点。"
     scopeNote := "按路类传入对应获批结果。不推定逾期或批准失效。"
     externalFacts := ["依第三款或第四款获批、已报批准机关的上一级人民政府交通主管部门备案。"] },
   fun approved filed => (approved, approved.and filed.not)⟩

theorem highway_county_filing (l j p a f) :
    let duty := (localFiling.expected (countyApproval.expected l j p a) f).1
    (duty = .established ↔ (l = .established ∧ j = .established) ∧
      (p = .established ∧ a = .established)) ∧
    (duty = .negated ↔ (l = .negated ∨ j = .negated) ∨
      (p = .negated ∨ a = .negated)) := by
  simp only [localFiling, countyApproval, FactStatus.and_eq_established_iff, missing, and_self]

theorem highway_township_filing (l h a f) :
    let duty := (localFiling.expected (townshipApproval.expected l h a) f).1
    (duty = .established ↔ l = .established ∧ h = .established ∧ a = .established) ∧
    (duty = .negated ↔ l = .negated ∨ h = .negated ∨ a = .negated) := by
  simp only [localFiling, townshipApproval, FactStatus.and_eq_established_iff, missing, and_self]

theorem highway_filing_outstanding (a f) :
    let pending := (localFiling.expected a f).2
    (pending = .established ↔ a = .established ∧ f = .negated) ∧
    (pending = .negated ↔ a = .negated ∨ f = .established) := by
  cases a <;> cases f <;> decide

/-- 由第11条定义结果进入专用公路规划程序。 -/
@[legal_model] def dedicatedReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 15 "1" "专用公路规划由专用公路的主管单位编制，经其上级主管部门审定后，报县级以上人民政府交通主管部门审核。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 11 "1" "本法对专用公路有规定的，适用于专用公路。", .relatedProvision, "本条明定专用公路规划，按第十一条适用。"⟩,
                    ⟨dedicatedRoad.reading.source, .relatedProvision, "专用性质由定义要件核定。"⟩]
     conclusion := "主管单位编制，经上级主管部门审定后再报县级以上政府交通主管部门审核。"
     scopeNote := "仅查报审步骤，不要求已获审核通过。未确认专用性质时不评价。"
     externalFacts := ["专用性质、主管单位编制、报送前已经上级主管部门审定、报送对象为县级以上政府交通主管部门且所报事项为审核。"] },
   fun dedicated drafted prior target =>
     if dedicated = .established then drafted.and (prior.and target) else .undetermined⟩

theorem highway_dedicated_submission (d r s) :
    let ok := dedicatedReview.expected .established d r s
    (ok = .established ↔ d = .established ∧ r = .established ∧ s = .established) ∧
    (ok = .negated ↔ d = .negated ∨ r = .negated ∨ s = .negated) := by
  cases d <;> cases r <;> cases s <;> decide

theorem highway_dedicated_scope (b k m e p d r s)
    (h : dedicatedRoad.expected b k m e p ≠ .established) :
    dedicatedReview.expected (dedicatedRoad.expected b k m e p) d r s = .undetermined := by
  simp [dedicatedReview, h]

/-- 供专用公路规划对照的规划类别。 -/
@[legal_model, legal_non_action] inductive NetworkPlan where
  | national | provincial | county | township
  deriving DecidableEq, Repr

@[legal_model] def comparisonPlans : LegalModel (List NetworkPlan) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 15 "2" "县级以上人民政府交通主管部门发现专用公路规划与国道、省道、县道、乡道规划有不协调的地方，应当提出修改意见"
     methods := [.literal]
     conclusion := "四类规划各自均可成为发现不协调的对照对象。"
     scopeNote := "仅列第二句的对照对象，不限缩首句的一般协调要求。" },
   [.national, .provincial, .county, .township]⟩

@[legal_model] def comparisonTerms : LegalModel.EnumerationMapping comparisonPlans :=
  { entries := [("国道", [.national]), ("省道", [.provincial]),
                ("县道", [.county]), ("乡道", [.township])] }

/-- 在专用规划中，判断所查部门是否负有提出修改意见的义务。 -/
@[legal_model] def revisionOpinion :
    LegalModel (FactStatus → (NetworkPlan → FactStatus) → FactStatus) :=
  ⟨{ source := comparisonPlans.reading.source
     methods := [.literal]
     conclusion := "适格部门发现与任一所列规划不协调即应提出修改意见。"
     scopeNote := "只问提出意见义务。未确认部门资格时不评价，不以客观不协调代替实际发现。"
     externalFacts := ["是否为县级以上人民政府交通主管部门、该部门对每类规划是否发现不协调。"] },
   fun authority found =>
     if authority = .established then
       comparisonPlans.expected.foldr (fun plan rest => (found plan).or rest) .negated
     else .undetermined⟩

theorem highway_opinion_trigger (f) :
    let duty := revisionOpinion.expected .established f
    (duty = .established ↔ f .national = .established ∨ f .provincial = .established ∨
      f .county = .established ∨ f .township = .established) ∧
    (duty = .negated ↔ f .national = .negated ∧ f .provincial = .negated ∧
      f .county = .negated ∧ f .township = .negated) := by
  simp [revisionOpinion, comparisonPlans, present, FactStatus.or_eq_negated_iff]

theorem highway_opinion_authority (a f) (h : a ≠ FactStatus.established) :
    revisionOpinion.expected a f = .undetermined := by
  simp [revisionOpinion, h]

/-- 依次列出局部手续、重大手续和分类后的程序评价。分类重叠或证据不足时不替机关选路。 -/
@[legal_model] def nationalChange :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 16 "1" "国道规划的局部调整由原编制机关决定。国道规划需要作重大修改的，由原编制机关提出修改方案，报国务院批准。"
     methods := [.literal]
     conclusion := "局部调整查原编制机关决定，重大修改查原编制机关提出方案并报国务院批准。"
     scopeNote := "只核决定或提案报批步骤，未核国务院批准结果。"
     assumptions := ["两类单独核实。仅在明确属于其中一类且排除另一类时评价所选程序。"]
     externalFacts := ["局部调整、需要重大修改、原编制机关决定、原编制机关提出方案、将该方案报国务院批准。"] },
   fun minor major decision proposal submitted =>
     (decision, proposal.and submitted, match minor, major with
     | .established, .negated => decision
     | .negated, .established => proposal.and submitted
     | _, _ => .undetermined)⟩

theorem highway_national_requirements (a b d p s) :
    let r := nationalChange.expected a b d p s
    r.1 = d ∧
    (r.2.1 = .established ↔ p = .established ∧ s = .established) ∧
    (r.2.1 = .negated ↔ p = .negated ∨ s = .negated) :=
  ⟨rfl, FactStatus.and_eq_established_iff p s, missing p s⟩

theorem highway_national_routes (d p s) :
    (nationalChange.expected .established .negated d p s).2.2 = d ∧
    ((nationalChange.expected .negated .established d p s).2.2 = .established ↔
      p = .established ∧ s = .established) ∧
    ((nationalChange.expected .negated .established d p s).2.2 = .negated ↔
      p = .negated ∨ s = .negated) :=
  ⟨rfl, FactStatus.and_eq_established_iff p s, missing p s⟩

theorem highway_national_unclassified (a b d p s)
    (h : a = b ∨ a = FactStatus.undetermined ∨ b = FactStatus.undetermined) :
    (nationalChange.expected a b d p s).2.2 = .undetermined := by
  cases a <;> cases b <;> first | rfl | simp at h

@[legal_model] def localPlans : LegalModel (List NetworkPlan) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 16 "2" "经批准的省道、县道、乡道公路规划需要修改的，由原编制机关提出修改方案，报原批准机关批准。"
     methods := [.literal]
     conclusion := "本款将三个地方路类并列，不含国道。"
     scopeNote := "仅列修改程序所涉路类，批准和修改需要另查。" },
   [.provincial, .county, .township]⟩

@[legal_model] def localTerms : LegalModel.EnumerationMapping localPlans :=
  { entries := [("省道", [.provincial]), ("县道", [.county]), ("乡道", [.township])] }

/-- 先问本款程序是否触发，再问原编制机关提出方案并报原批准机关的步骤是否齐备。 -/
@[legal_model] def localChange :
    LegalModel (NetworkPlan → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := localPlans.reading.source
     methods := [.literal]
     conclusion := "经批准且需要修改的地方三类规划须由原编制机关提出方案，报原批准机关批准。"
     scopeNote := "国道不触发本款。未触发或触发未明时不评价履行。"
     externalFacts := ["规划类别、已经批准、需要修改、原编制机关提出方案、该方案报原批准机关批准。"] },
   fun plan approved need proposed reported =>
     let duty := if plan ∈ localPlans.expected then approved.and need else FactStatus.negated
     (duty, if duty = .established then proposed.and reported else .undetermined)⟩

theorem highway_local_revision_trigger (k a n p s) :
    let duty := (localChange.expected k a n p s).1
    (duty = .established ↔ k ≠ .national ∧ a = .established ∧ n = .established) ∧
    (duty = .negated ↔ k = .national ∨ a = .negated ∨ n = .negated) := by
  cases k <;> simp [localChange, localPlans, FactStatus.and_eq_established_iff, missing]

theorem highway_local_revision_steps (k a n p s) :
    let result := (localChange.expected k a n p s).2
    (result = .established ↔ k ≠ .national ∧ a = .established ∧ n = .established ∧
      p = .established ∧ s = .established) ∧
    (result = .negated ↔ k ≠ .national ∧ a = .established ∧ n = .established ∧
      (p = .negated ∨ s = .negated)) := by
  cases k <;> cases a <;> cases n <;>
    simp [localChange, localPlans, FactStatus.and_eq_established_iff, missing]

example : dedicatedRoad.expected .established .established .established .negated .established =
    .established := rfl
example : localFiling.expected
    (countyApproval.expected .established .established .undetermined .established) .negated =
    (.undetermined, .undetermined) := rfl
example : nationalChange.expected .negated .established .established .established .negated =
    (.established, .negated, .negated) := rfl

-- 按原文顺序锁定主引与辅引的条、款。
example :
    [dedicatedRoad.reading.source, planningBasis.reading.source, landOmissions.reading.source,
     countyApproval.reading.source, townshipApproval.reading.source, localFiling.reading.source,
     dedicatedReview.reading.source, comparisonPlans.reading.source, revisionOpinion.reading.source,
     nationalChange.reading.source, localPlans.reading.source, localChange.reading.source].map
      (fun s => (s.provision.article, s.provision.paragraph)) =
    [(11,"2"), (12,"1"), (13,"1"), (14,"3"), (14,"4"), (14,"5"),
     (15,"1"), (15,"2"), (15,"2"), (16,"1"), (16,"2"), (16,"2")] := rfl

example : (localFiling.reading.supporting ++ dedicatedReview.reading.supporting).map
    (fun s => (s.source.provision.article, s.source.provision.paragraph)) =
    [(14,"3"), (14,"4"), (11,"1"), (11,"2")] := rfl

end CnLaw.Semantics.HighwayPlanning
