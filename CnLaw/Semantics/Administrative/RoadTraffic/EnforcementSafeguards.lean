import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国道路交通安全法》交通执法中的人员、监督与放行条件
2021-04-29 第三次修正并施行。第78、80条分别检查上岗禁令及在岗要求，
第83条按同一案件核对回避，第85、86条分开查处职责与罚款指标禁令，
第87条区分纠正义务、轻微情形和放行前步骤。仅核所引部分。
主体或职责场景未经肯定核实，相关输出待定。其余事实按三值合取或析取。
-/

namespace CnLaw.Semantics.RoadTraffic.EnforcementSafeguards
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的肯定条件"]
private theorem anyYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取的否定条件"]
private theorem anyNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-- 分别输出禁令触发与实际违反禁令。未考核不能直接填为考核不合格。 -/
@[legal_model] def posting : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 78 "2"
       "交通警察经考核不合格的，不得上岗执行职务。"
     methods := [.literal]
     conclusion := "考核不合格即受禁令约束，违反禁令还须在该结果约束下实际上岗。"
     scopeNote := "不从未触发本句推出具备全部资格。"
     externalFacts := ["交通警察身份、适用的考核不合格结果及相应期间上岗事实。"] },
   fun officer failed deployed =>
     if officer = .established then (failed, failed.and deployed)
     else (.undetermined, .undetermined)⟩

theorem traffic_posting_breach (s f d : FactStatus) :
    ((posting.expected s f d).2 = .established ↔
      s = .established ∧ f = .established ∧ d = .established) ∧
    ((posting.expected s f d).2 = .negated ↔
      s = .established ∧ (f = .negated ∨ d = .negated)) := by
  cases s <;> cases f <;> cases d <;> decide

theorem traffic_posting_prohibition (s f d : FactStatus) :
    ((posting.expected s f d).1 = .established ↔ s = .established ∧ f = .established) ∧
    ((posting.expected s f d).1 = .negated ↔ s = .established ∧ f = .negated) := by
  cases s <;> simp [posting]

theorem traffic_unposted_ban (d : FactStatus) :
    posting.expected .established .established d = (.established, d) ∧
    (posting.expected .established .undetermined d).1 = .undetermined := by
  cases d <;> decide

/-- 执勤时的六项要求，索引表示要求的内容，值表示实际符合情况。 -/
@[legal_model, legal_non_action] inductive Standard where
  | dress | insignia | credentials | appearance | bearing | command
  deriving DecidableEq, Repr

@[legal_model] def standards : LegalModel (List Standard) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 80 "1"
       "交通警察执行职务时，应当按照规定着装，佩带人民警察标志，持有人民警察证件，保持警容严整，举止端庄，指挥规范。"
     methods := [.literal]
     conclusion := "逐项核实执勤要求，佩带标志不能替代持有证件。"
     scopeNote := "仅就执行职务时的要求，不推定执法行为效力。" },
   [.dress, .insignia, .credentials, .appearance, .bearing, .command]⟩

@[legal_model] def standardsMapping : LegalModel.EnumerationMapping standards :=
  { entries := [("按照规定着装", [.dress]), ("佩带人民警察标志", [.insignia]),
      ("持有人民警察证件", [.credentials]), ("保持警容严整", [.appearance]),
      ("举止端庄", [.bearing]), ("指挥规范", [.command])] }

@[legal_model] def onDuty : LegalModel (FactStatus → FactStatus →
    (Standard → FactStatus) → FactStatus) :=
  ⟨{ source := standards.reading.source
     methods := [.literal]
     conclusion := "已确认交通警察实际执行职务时，各项均符合才确认整体符合。"
     scopeNote := "不以通过考核为检查前提。"
     externalFacts := ["交通警察身份、实际执勤与各项符合情况，含指挥规范性。"] },
   fun officer deployed checks =>
     if officer.and deployed = .established then FactStatus.all (standards.expected.map checks)
     else .undetermined⟩

theorem traffic_duty_standards (s d : FactStatus) (c : Standard → FactStatus) :
    (onDuty.expected s d c = .established ↔ s = .established ∧ d = .established ∧
      ∀ i, c i = .established) ∧
    (onDuty.expected s d c = .negated ↔ s = .established ∧ d = .established ∧
      ∃ i, c i = .negated) := by
  have hall : ∀ i : Standard, i ∈ standards.expected := by intro i; cases i <;> decide
  by_cases h : s = .established ∧ d = .established
  · simp only [onDuty, FactStatus.and_eq_established_iff, h, ite_true,
      true_and, FactStatus.all_eq_established_iff, List.mem_map, hall]
    constructor
    · simp
    · simp [standards, FactStatus.all, anyNo]
      constructor
      · rintro (a|a|a|a|a|a)
        · exact ⟨.dress, a⟩
        · exact ⟨.insignia, a⟩
        · exact ⟨.credentials, a⟩
        · exact ⟨.appearance, a⟩
        · exact ⟨.bearing, a⟩
        · exact ⟨.command, a⟩
      · rintro ⟨i, hi⟩
        cases i <;> simp [hi]
  · simp [onDuty, FactStatus.and_eq_established_iff, h, ← and_assoc]

/-- 上岗违反禁令与在岗符合要求可以并存，后者不能消除前者。 -/
theorem traffic_failed_but_equipped (c : Standard → FactStatus)
    (h : ∀ i, c i = .established) :
    (posting.expected .established .established .established).2 = .established ∧
    onDuty.expected .established .established c = .established :=
  ⟨rfl, (traffic_duty_standards _ _ c).1.mpr ⟨rfl, rfl, h⟩⟩

/-- 本案中的关系与风险。近亲属身份和近亲属有利害关系分开核实。 -/
@[legal_model, legal_non_action] inductive Link where
  | party | kinOfParty | ownInterest | kinInterest | otherRelation | fairnessRisk
  deriving DecidableEq, Repr

@[legal_model] def partyLinks : LegalModel (List Link) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 83 "1.1"
       "（一）是本案的当事人或者当事人的近亲属；"
     methods := [.literal]
     conclusion := "本人为当事人或为当事人近亲属均属第一项。"
     scopeNote := "不要求另证公正风险。" },
   [.party, .kinOfParty]⟩

@[legal_model] def partyMapping : LegalModel.EnumerationMapping partyLinks :=
  { entries := [("本案的当事人", [.party]), ("当事人的近亲属", [.kinOfParty])] }

@[legal_model] def interestLinks : LegalModel (List Link) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 83 "1.2"
       "（二）本人或者其近亲属与本案有利害关系；"
     methods := [.literal]
     conclusion := "分别核对本人和其近亲属与案件的利害关系。"
     scopeNote := "有利害关系者不必是当事人。" },
   [.ownInterest, .kinInterest]⟩

@[legal_model] def interestMapping : LegalModel.EnumerationMapping interestLinks :=
  { entries := [("本人", [.ownInterest]), ("其近亲属与本案有利害关系", [.kinInterest])] }

@[legal_model] def fairnessLinks : LegalModel (List Link) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 83 "1.3"
       "（三）与本案当事人有其他关系，可能影响案件的公正处理。"
     methods := [.literal]
     conclusion := "其他关系和可能影响公正是同一项内的两个要件。"
     scopeNote := "风险针对所查关系，不要求实际偏袒。" },
   [.otherRelation, .fairnessRisk]⟩

@[legal_model] def fairnessMapping : LegalModel.EnumerationMapping fairnessLinks :=
  { entries := [("与本案当事人有其他关系", [.otherRelation]),
                ("可能影响案件的公正处理", [.fairnessRisk])] }

@[legal_model] def recusal : LegalModel (FactStatus → (Link → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 83 "1"
       "交通警察调查处理道路交通安全违法行为和交通事故，有下列情形之一的，应当回避："
     methods := [.literal]
     supporting := [⟨partyLinks.reading.source, .relatedProvision, "当事人身份或亲属关系。"⟩,
       ⟨interestLinks.reading.source, .relatedProvision, "本人或近亲属利害关系。"⟩,
       ⟨fairnessLinks.reading.source, .relatedProvision, "其他关系及其风险。"⟩]
     conclusion := "任一项成立即应回避，第三项的公正风险不限制前两项。"
     scopeNote := "只核调查处理违法行为或事故的交通警察，不判断回避决定程序。"
     externalFacts := ["办案身份及同一案件各项事实。风险指假定所查关系存在时对本案的潜在影响。"] },
   fun handling f =>
     if handling = .established then
       let either := fun (xs : List Link) => xs.foldr (fun i a => (f i).or a) .negated
       (either partyLinks.expected).or ((either interestLinks.expected).or
         (FactStatus.all (fairnessLinks.expected.map f)))
     else .undetermined⟩

theorem traffic_recusal_required (s : FactStatus) (f : Link → FactStatus) :
    recusal.expected s f = .established ↔ s = .established ∧
      ((f .party = .established ∨ f .kinOfParty = .established) ∨
       (f .ownInterest = .established ∨ f .kinInterest = .established) ∨
       f .otherRelation = .established ∧ f .fairnessRisk = .established) := by
  cases s <;> simp [recusal, partyLinks, interestLinks, fairnessLinks, anyYes,
    FactStatus.all, FactStatus.and_eq_established_iff]

theorem traffic_recusal_negative (s : FactStatus) (f : Link → FactStatus) :
    recusal.expected s f = .negated ↔ s = .established ∧
      ((f .party = .negated ∧ f .kinOfParty = .negated) ∧
       (f .ownInterest = .negated ∧ f .kinInterest = .negated) ∧
       (f .otherRelation = .negated ∨ f .fairnessRisk = .negated)) := by
  cases s <;> simp [recusal, partyLinks, interestLinks, fairnessLinks,
    FactStatus.or_eq_negated_iff, FactStatus.all, anyNo]

theorem traffic_other_relation_only (risk : FactStatus) :
    recusal.expected .established (fun
      | .otherRelation => .established
      | .fairnessRisk => risk
      | _ => .negated) = risk := by
  cases risk <;> rfl

/-- 查处职责以收件为起点，不把举报内容已查实倒置为启动前提。 -/
@[legal_model] def complaint : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 85 "2"
       "收到检举、控告的机关，应当依据职责及时查处。"
     methods := [.literal]
     conclusion := "对负有相应职责的机关，收到任一种即触发及时查处义务。"
     scopeNote := "限本款所涉执法问题。不判其他机关的移送义务或查处结果。"
     externalFacts := ["机关职责、是否收到检举、是否收到控告。"] },
   fun competent report accusation =>
     if competent = .established then report.or accusation else .undetermined⟩

theorem traffic_complaint_receipt (s r a : FactStatus) :
    (complaint.expected s r a = .established ↔
      s = .established ∧ (r = .established ∨ a = .established)) ∧
    (complaint.expected s r a = .negated ↔
      s = .established ∧ r = .negated ∧ a = .negated) := by
  cases s <;> cases r <;> cases a <;> decide

/-- 先核单位对交管部门下达指标，再单独核交管部门如何考核交通警察。 -/
@[legal_model] def finePressure : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 86 "1"
       "任何单位不得给公安机关交通管理部门下达或者变相下达罚款指标；公安机关交通管理部门不得以罚款数额作为考核交通警察的标准。"
     methods := [.literal]
     conclusion := "明示与变相下达各自足够，使用罚款数额考核另成一项禁止。"
     scopeNote := "两组主体关系各自核实，不推定两种行为互为因果。"
     externalFacts := ["单位对交管部门、直接或变相下达罚款指标、交管部门对交通警察、以罚款数额作为考核标准。"] },
   fun unitToDept direct disguised deptToOfficer byAmount =>
     (if unitToDept = .established then direct.or disguised else .undetermined,
      if deptToOfficer = .established then byAmount else .undetermined)⟩

theorem traffic_quota_forms (s d v t a : FactStatus) :
    ((finePressure.expected s d v t a).1 = .established ↔
      s = .established ∧ (d = .established ∨ v = .established)) ∧
    ((finePressure.expected s d v t a).1 = .negated ↔
      s = .established ∧ d = .negated ∧ v = .negated) := by
  cases s <;> simp [finePressure, anyYes, FactStatus.or_eq_negated_iff]

theorem traffic_appraisal_independent (s d v t a : FactStatus) :
    ((finePressure.expected s d v t a).2 = .established ↔
      t = .established ∧ a = .established) ∧
    ((finePressure.expected s d v t a).2 = .negated ↔
      t = .established ∧ a = .negated) := by
  cases t <;> simp [finePressure]

/-- 第87条第1款只问有无及时纠正义务，不判断是否已履行。 -/
@[legal_model] def correction : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 87 "1"
       "公安机关交通管理部门及其交通警察对道路交通安全违法行为，应当及时纠正。"
     methods := [.literal]
     conclusion := "违法行为触发纠正义务，不以影响通行为必要条件。"
     scopeNote := "只核交管部门及其交通警察。"
     externalFacts := ["执法主体、道路交通安全违法行为是否成立。"] },
   fun actor violation => if actor = .established then violation else .undetermined⟩

/-- 对同一违法行为，分别输出轻微情形是否适用及拟放行时是否已具备本句条件。
两项行为均以拟放行为观察时点，放行后的补做不能计入。 -/
@[legal_model] def releaseCheck : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 87 "2"
       "对于情节轻微，未影响道路通行的，指出违法行为，给予口头警告后放行。"
     methods := [.literal, .systematic]
     supporting := [⟨correction.reading.source, .relatedProvision, "同一执法主体与违法行为。"⟩]
     conclusion := "轻微且未影响通行时走本句程序，放行前须已指出违法行为并给予口头警告。"
     scopeNote := "违法行为或执法主体未确认时不评价该程序。不推断其他处罚或放行依据。"
     externalFacts := ["主体、违法、情节轻微、影响道路通行、放行前已指出、放行前已口头警告。"] },
   fun actor violation minor affected pointed warned =>
     if actor.and violation = .established then
       let applies := minor.and affected.not
       (applies, applies.and (pointed.and warned))
     else (.undetermined, .undetermined)⟩

theorem traffic_correction_trigger (s v : FactStatus) :
    (correction.expected s v = .established ↔ s = .established ∧ v = .established) ∧
    (correction.expected s v = .negated ↔ s = .established ∧ v = .negated) := by
  cases s <;> simp [correction]

theorem traffic_release_scope (s v m i p w : FactStatus) (h : s.and v ≠ .established) :
    releaseCheck.expected s v m i p w = (.undetermined, .undetermined) := by
  simp [releaseCheck, h]

theorem traffic_minor_route (m i p w : FactStatus) :
    let route := (releaseCheck.expected .established .established m i p w).1
    (route = .established ↔ m = .established ∧ i = .negated) ∧
    (route = .negated ↔ m = .negated ∨ i = .established) := by
  cases i <;> simp [releaseCheck, FactStatus.and_eq_established_iff, anyNo, FactStatus.not]

theorem traffic_release_steps (m i p w : FactStatus) :
    let ready := (releaseCheck.expected .established .established m i p w).2
    (ready = .established ↔ (m = .established ∧ i = .negated) ∧
      p = .established ∧ w = .established) ∧
    (ready = .negated ↔ (m = .negated ∨ i = .established) ∨
      p = .negated ∨ w = .negated) := by
  cases i <;> simp [releaseCheck, FactStatus.and_eq_established_iff, anyNo, FactStatus.not]

theorem traffic_warning_pending (w : FactStatus) :
    correction.expected .established .established = .established ∧
    releaseCheck.expected .established .established .established .negated .established w =
      (.established, w) := by
  cases w <;> decide

theorem traffic_actor_unverified (s d f r a : FactStatus) (c : Standard → FactStatus)
    (links : Link → FactStatus) (h : s ≠ .established) :
    posting.expected s f d = (.undetermined, .undetermined) ∧
    onDuty.expected s d c = .undetermined ∧ recusal.expected s links = .undetermined ∧
    complaint.expected s r a = .undetermined ∧
    finePressure.expected s r a s f = (.undetermined, .undetermined) ∧
    correction.expected s f = .undetermined := by
  simp [posting, onDuty, recusal, complaint, finePressure, correction,
    FactStatus.and_eq_established_iff, h]

example : finePressure.expected .established .negated .established .established .negated =
    (.established, .negated) := rfl

example : releaseCheck.expected .established .established .established .undetermined
    .established .established = (.undetermined, .undetermined) := rfl

-- 按条文顺序核对主引，随后核对回避三项和放行程序的辅引。
example :
    ([posting.reading.source, standards.reading.source, onDuty.reading.source,
      recusal.reading.source, partyLinks.reading.source, interestLinks.reading.source,
      fairnessLinks.reading.source, complaint.reading.source, finePressure.reading.source,
      correction.reading.source, releaseCheck.reading.source] ++
      recusal.reading.supporting.map (·.source) ++
      releaseCheck.reading.supporting.map (·.source)).map
        (fun s => (s.provision.article, s.provision.paragraph)) =
    [(78,"2"), (80,"1"), (80,"1"), (83,"1"), (83,"1.1"), (83,"1.2"), (83,"1.3"),
     (85,"2"), (86,"1"), (87,"1"), (87,"2"), (83,"1.1"), (83,"1.2"), (83,"1.3"),
     (87,"1")] := rfl

end CnLaw.Semantics.RoadTraffic.EnforcementSafeguards
