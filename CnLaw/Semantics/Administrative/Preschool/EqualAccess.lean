import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Administrative.Preschool.AdmissionSupport
import CnLaw.Semantics.Administrative.PublicServices.Education

/-!
# 《中华人民共和国学前教育法》第13至15条 · 平等接受教育与入园筛查
2024-11-08 通过，自 2025-06-01 施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html
逐名儿童核验。证据欠缺或冲突的单项保留未定。适龄、必要性、及时性及照顾内容由外部核实。
-/

namespace CnLaw.Semantics.Administrative.Preschool.EqualAccess
open CnLaw CnLaw.Organization CnLaw.Semantics.PublicServices.Kindergarten
open CnLaw.Organization.FactStatus

/-- 分别标识明列权益、保护原则、实施要求和入园规则。 -/
@[legal_model, legal_non_action] inductive Safeguard where
  | life | health | respect | protectionAndCare | equalAccess
  | bestInterests | specialProtection | priority
  | developmentAndInterests | dignity | listen | understand | equalTreatment
  | participation | development
  | localMeasures | workArea | homeArea | testBan | healthException
  | promptNotice | specialCare
  deriving DecidableEq, Repr

@[legal_model] def rights : LegalModel (List Safeguard) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 13) "1"
    "学前儿童享有生命安全和身心健康、得到尊重和保护照料、依法平等接受学前教育等权利。").literalModel
    "明列权益逐项记录，平等接受教育不替代安全和照料。"
    "仅列明示内容，等字保留其他权利。"
    [.life, .health, .respect, .protectionAndCare, .equalAccess]

@[legal_model] def rightsMap : LegalModel.EnumerationMapping rights :=
  rights.mapEntries
    [("学前儿童享有生命安全和身心健康", [.life, .health]),
     ("得到尊重和保护照料", [.respect, .protectionAndCare]),
     ("依法平等接受学前教育等权利", [.equalAccess])]

-- 下列改写句均超出各自的解码词表，负控要求待定。原句错置主体则应明确不匹配。
@[norm_projection] def rightsProjection : LegalModel.EnumerationProjection rights :=
  rightsMap.statement .right "学前儿童"
    (decode := rightsMap.decodeParts "、" ["学前儿童", "", ""])
    (variants := [(fun _ => "享有生命安全和身心健康、得到尊重和保护照料", none)])
    (wrongActors := ["幼儿园"])

@[legal_model] def priority : LegalModel (List Safeguard) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 13) "2"
    "学前教育应当坚持最有利于学前儿童的原则，给予学前儿童特殊、优先保护。").literalModel
    "最有利原则与特殊、优先保护均须核对。"
    "不从原则推出特定园的录取顺序。"
    [.bestInterests, .specialProtection, .priority]

@[legal_model] def priorityMap : LegalModel.EnumerationMapping priority :=
  priority.mapEntries
    [("学前教育应当坚持最有利于学前儿童的原则", [.bestInterests]),
     ("给予学前儿童特殊、优先保护", [.specialProtection, .priority])]

@[norm_projection] def priorityProjection : LegalModel.EnumerationProjection priority :=
  priorityMap.statement .purpose "学前教育"
    (decode := priorityMap.decodeParts "，" ["学前教育", ""])
    (variants := [(fun _ => "应当坚持最有利于学前儿童的原则，给予学前儿童特殊保护", none)])
    (wrongActors := ["幼儿园"])

@[legal_model] def practice : LegalModel (List Safeguard) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 14) "1"
    "实施学前教育应当从学前儿童身心发展特点和利益出发，尊重学前儿童人格尊严，倾听、了解学前儿童的意见，平等对待每一个学前儿童，鼓励、引导学前儿童参与家庭、社会和文化生活，促进学前儿童获得全面发展。").literalModel
    "逐名核对实施要求，听取意见与了解意见分别取证。"
    "参与项合核鼓励与引导参与三类生活，促进发展不要求结果保证。"
    [.developmentAndInterests, .dignity, .listen, .understand, .equalTreatment, .participation, .development]

@[legal_model] def practiceMap : LegalModel.EnumerationMapping practice :=
  practice.mapEntries
    [("实施学前教育应当从学前儿童身心发展特点和利益出发", [.developmentAndInterests]),
     ("尊重学前儿童人格尊严", [.dignity]),
     ("倾听、了解学前儿童的意见", [.listen, .understand]),
     ("平等对待每一个学前儿童", [.equalTreatment]),
     ("鼓励、引导学前儿童参与家庭、社会和文化生活", [.participation]),
     ("促进学前儿童获得全面发展", [.development])]

@[norm_projection] def practiceProjection : LegalModel.EnumerationProjection practice :=
  practiceMap.statement .purpose "实施学前教育"
    (decode := practiceMap.decodeParts "，" ["实施学前教育", "", "", "", "", ""])
    (variants := [(fun _ => "应当从学前儿童身心发展特点和利益出发，尊重学前儿童人格尊严，倾听学前儿童的意见，平等对待每一个学前儿童，鼓励、引导学前儿童参与家庭、社会和文化生活，促进学前儿童获得全面发展", none)])
    (wrongActors := ["幼儿园"])

@[legal_model] def nearby : LegalModel (List Safeguard) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 15) "1"
    "地方各级人民政府应当采取措施，推动适龄儿童在其父母或者其他监护人的工作或者居住的地区方便就近接受学前教育。").literalModel
    "工作地和居住地均可构成就近措施的地域联系。"
    "核查某项措施与适龄儿童的联系，不推定指定园学位。"
    [.localMeasures, .workArea, .homeArea]

@[legal_model] def nearbyMap : LegalModel.EnumerationMapping nearby :=
  nearby.mapEntries
    [("地方各级人民政府应当采取措施", [.localMeasures]),
     ("推动适龄儿童在其父母或者其他监护人的工作或者居住的地区方便就近接受学前教育", [.workArea, .homeArea])]

@[norm_projection] def nearbyProjection : LegalModel.EnumerationProjection nearby :=
  nearbyMap.statement .duty "地方各级人民政府"
    (decode := nearbyMap.decodeParts "，" ["地方各级人民政府", ""])
    (variants := [(fun _ => "应当采取措施，推动适龄儿童在其父母或者其他监护人的工作和居住的地区方便就近接受学前教育", none)])
    (wrongActors := ["幼儿园"])

@[legal_model] def screen : LegalModel (List Safeguard) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 15) "2"
    "学前儿童入幼儿园接受学前教育，除必要的身体健康检查外，幼儿园不得对其组织任何形式的考试或者测试。").literalModel
    "必要体检例外只及该次检查，不能豁免另行组织的测试。"
    "仅查入园考试或测试，必要性由外部核实。"
    [.healthException, .testBan]

@[legal_model] def screenMap : LegalModel.EnumerationMapping screen :=
  screen.mapSingleExplicit
    "学前儿童入幼儿园接受学前教育，除必要的身体健康检查外，幼儿园不得对其组织任何形式的考试或者测试"
    [.healthException, .testBan]

@[norm_projection] def screenProjection : LegalModel.EnumerationProjection screen :=
  screenMap.statement .prohibition "幼儿园"
    (decode := screenMap.decodeExact
      "不得对学前儿童组织任何形式的考试或者测试"
      "学前儿童入幼儿园接受学前教育，除必要的身体健康检查外，幼儿园不得对其组织任何形式的考试或者测试")
    (prerequisites := ["学前儿童入幼儿园接受学前教育"])
    (exceptions := ["必要的身体健康检查"])
    (variants := [(fun _ => "可以组织入园测试", none)])
    (wrongActors := ["父母或者其他监护人"])

@[legal_model] def notice : LegalModel (List Safeguard) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 15) "3"
    "学前儿童因特异体质、特定疾病等有特殊需求的，父母或者其他监护人应当及时告知幼儿园").literalModel
    "有特殊需求时监护方须及时告知园方。"
    "原因不限于特异体质或特定疾病，不自定期限。"
    [.promptNotice]

@[legal_model] def noticeMap : LegalModel.EnumerationMapping notice :=
  notice.mapSingleExplicit
    "学前儿童因特异体质、特定疾病等有特殊需求的，父母或者其他监护人应当及时告知幼儿园"
    [.promptNotice]

@[norm_projection] def noticeProjection : LegalModel.EnumerationProjection notice :=
  noticeMap.statement .duty "父母或者其他监护人"
    (decode := noticeMap.decodeExact
      "应当及时告知幼儿园"
      "学前儿童因特异体质、特定疾病等有特殊需求的，父母或者其他监护人应当及时告知幼儿园")
    (prerequisites := ["学前儿童因特异体质、特定疾病等有特殊需求"])
    (proceduralTiming := some "及时")
    (variants := [(fun _ => "可以及时告知幼儿园", none)])
    (wrongActors := ["幼儿园"])

@[legal_model] def care : LegalModel (List Safeguard) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_080", "2024-11-08"⟩ (.ordinary 15) "3"
    "幼儿园应当予以特殊照顾。").literalModel
    "同款的特殊需求触发园方特殊照顾义务。"
    "不以监护人已及时告知为明文前提，不判断归责。"
    [.specialCare]

@[legal_model] def careMap : LegalModel.EnumerationMapping care :=
  care.mapSingleExplicit
    "幼儿园应当予以特殊照顾"
    [.specialCare]

@[norm_projection] def careProjection : LegalModel.EnumerationProjection care :=
  careMap.statement .duty "幼儿园"
    (decode := careMap.decodeExact
      "应当予以特殊照顾"
      "幼儿园应当予以特殊照顾")
    (prerequisites := ["学前儿童因特异体质、特定疾病等有特殊需求"])
    (variants := [(fun _ => "应当在获告知后予以特殊照顾", none)])
    (wrongActors := ["父母或者其他监护人"])

/-- 第13条。按证据状态取回各项，区分未落实和待查。 -/
@[legal_model] def review : LegalModel ((Safeguard → FactStatus) → FactStatus → List Safeguard) :=
  rights.withRelatedSources [(priority.reading.source, "同时核查保护原则。")]
    (fun evidence status =>
      (rights.expected ++ priority.expected).filter fun k => decide (evidence k = status))

theorem review_iff (e : Safeguard → FactStatus) (s : FactStatus) (k : Safeguard) :
    k ∈ review.expected e s ↔
      (k = .life ∨ k = .health ∨ k = .respect ∨ k = .protectionAndCare ∨
       k = .equalAccess ∨ k = .bestInterests ∨ k = .specialProtection ∨ k = .priority) ∧
      e k = s := by
  change k ∈ ([Safeguard.life, .health, .respect, .protectionAndCare, .equalAccess,
    .bestInterests, .specialProtection, .priority].filter fun x => decide (e x = s)) ↔ _
  simp

/-- 第14条。前提为正在实施学前教育，原有倾听、了解和平等待遇核验继续使用。 -/
@[legal_model] def implementation : LegalModel ((Safeguard → FactStatus) → FactStatus) :=
  practice.withExpected fun e =>
    let voice := AdmissionSupport.childVoice.expected .established (e .listen)
      (e .understand) (e .equalTreatment)
    ((e .developmentAndInterests).and (e .dignity)).and
      (voice.and ((e .participation).and (e .development)))

theorem implementation_iff (e : Safeguard → FactStatus) :
    (implementation.expected e = .established ↔
      (e .developmentAndInterests = .established ∧ e .dignity = .established) ∧
      ((e .listen = .established ∧ e .understand = .established) ∧
        e .equalTreatment = .established) ∧
      (e .participation = .established ∧ e .development = .established)) ∧
    (implementation.expected e = .negated ↔
      (e .developmentAndInterests = .negated ∨ e .dignity = .negated) ∨
      ((e .listen = .negated ∨ e .understand = .negated) ∨ e .equalTreatment = .negated) ∨
      (e .participation = .negated ∨ e .development = .negated)) := by
  simp [implementation, LegalModel.withExpected, AdmissionSupport.childVoice,
    AdmissionSupport.assess, and_eq_established_iff, and_eq_negated_iff]

/-- 同一儿童有平等接受教育的权益，不能据此推定每项实施要求已满足。 -/
theorem equality_insufficient (e : Safeguard → FactStatus)
    (h : e .equalAccess = .established) (d : e .dignity = .negated) :
    .equalAccess ∈ review.expected e .established ∧ implementation.expected e = .negated := by
  exact ⟨(review_iff ..).2 ⟨by decide, h⟩, (implementation_iff e).2.mpr (.inl (.inr d))⟩

/-- 第15条第1款。对地方政府某一措施，核实推动方便就近入园及其地域联系。 -/
@[legal_model] def localLink : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  nearby.withExpected fun measure work home => measure.and (work.or home)

theorem local_link_iff (m w h : FactStatus) :
    (localLink.expected m w h = .established ↔
      m = .established ∧ (w = .established ∨ h = .established)) ∧
    (localLink.expected m w h = .negated ↔
      m = .negated ∨ (w = .negated ∧ h = .negated)) := by
  simp [localLink, LegalModel.withExpected, and_eq_established_iff, and_eq_negated_iff,
    or_eq_established_iff, or_eq_negated_iff]

/-- 第15条第2款。同一儿童入园时园方组织的全组检查和测试。
未分类项目（含清单可能缺项）用 none。周岁与入小学状态在此处已有证据。 -/
@[legal_model] def screening :
    LegalModel (Nat → Bool → List (Option Activity) → FactStatus) :=
  screen.withRelatedSources
    [(.inEdition ⟨"cn_04_080", "2024-11-08"⟩ 2 "2"
      "本法所称学前教育，是指由幼儿园等学前教育机构对三周岁到入小学前的儿童（以下称学前儿童）实施的保育和教育。",
      "儿童范围以第二条为准。")]
    (fun age started xs =>
      if xs.any (fun x => x.any (prohibited age started)) then .established
      else if preschool age started && xs.contains none then .undetermined else .negated)

theorem screening_result (age : Nat) (started : Bool) (xs : List (Option Activity)) :
    screening.expected age started xs =
      if 3 ≤ age ∧ started = false ∧
        (some .unnecessaryHealthTest ∈ xs ∨ some .otherEntranceTest ∈ xs) then .established
      else if 3 ≤ age ∧ started = false ∧ none ∈ xs then .undetermined else .negated := by
  have hit : xs.any (fun x => x.any (prohibited age started)) = true ↔
      3 ≤ age ∧ started = false ∧
        (some .unnecessaryHealthTest ∈ xs ∨ some .otherEntranceTest ∈ xs) := by
    rw [List.any_eq_true]
    constructor
    · rintro ⟨_ | t, ht, hp⟩
      · contradiction
      obtain ⟨a, b, rfl | rfl⟩ := (test_scope age started t).mp hp
      · exact ⟨a, b, .inl ht⟩
      · exact ⟨a, b, .inr ht⟩
    · rintro ⟨a, b, h | h⟩
      · exact ⟨_, h, (test_scope ..).mpr ⟨a, b, .inl rfl⟩⟩
      · exact ⟨_, h, (test_scope ..).mpr ⟨a, b, .inr rfl⟩⟩
  simp only [screening, LegalModel.withRelatedSources, hit, Bool.and_eq_true, preschool,
    decide_eq_true_eq, Bool.not_eq_true', List.contains_iff_mem, and_assoc]

/-- 第15条第3款。按所查缺口的证据状态列出相应事项。 -/
@[legal_model] def shortfalls :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → List Safeguard) :=
  notice.withRelatedSources [(care.reading.source, "同一特殊需求下的照顾义务。")]
    (fun needs timely provided status =>
      (if needs.and timely.not = status then notice.expected else []) ++
      (if needs.and provided.not = status then care.expected else []))
    "缺口指有特殊需求且相应履行事实被否定，待核与排除分别返回。"

theorem independent_duties (n t p s : FactStatus) (k : Safeguard) :
    k ∈ shortfalls.expected n t p s ↔
      (k = .promptNotice ∧ n.and t.not = s) ∨ (k = .specialCare ∧ n.and p.not = s) := by
  change k ∈ ((if n.and t.not = s then [Safeguard.promptNotice] else []) ++
    (if n.and p.not = s then [.specialCare] else [])) ↔ _
  split <;> split <;> simp_all

theorem care_gap (n t p : FactStatus) :
    (.specialCare ∈ shortfalls.expected n t p .established ↔
      n = .established ∧ p = .negated) ∧
    (.specialCare ∈ shortfalls.expected n t p .negated ↔
      n = .negated ∨ p = .established) := by
  simp [independent_duties, and_eq_established_iff, and_eq_negated_iff,
    not_eq_established_iff, not_eq_negated_iff]

theorem notice_gap (n t p : FactStatus) :
    (.promptNotice ∈ shortfalls.expected n t p .established ↔
      n = .established ∧ t = .negated) ∧
    (.promptNotice ∈ shortfalls.expected n t p .negated ↔
      n = .negated ∨ t = .established) := by
  simp [independent_duties, and_eq_established_iff, and_eq_negated_iff,
    not_eq_established_iff, not_eq_negated_iff]

/-- 单独核实平等待遇和听取意见后，仍须独立核查特殊照顾。 -/
theorem equal_treatment_with_care_gap (l u e t n p : FactStatus) :
    (AdmissionSupport.childVoice.expected .established l u e = .established ∧
      .specialCare ∈ shortfalls.expected n t p .established) ↔
    ((l = .established ∧ u = .established) ∧ e = .established) ∧
      n = .established ∧ p = .negated := by
  rw [(care_gap n t p).1, (AdmissionSupport.preschool_voice_checks ..).1]
  simp

example : screening.expected 3 false [some .necessaryHealthCheck, none,
    some .otherEntranceTest] = .established ∧
    screening.expected 3 false [some .necessaryHealthCheck, none] = .undetermined ∧
    screening.expected 3 false [some .necessaryHealthCheck] = .negated ∧
    screening.expected 3 false [some .necessaryHealthCheck, some .otherEntranceTest] = .established ∧
    screening.expected 2 false [some .otherEntranceTest] = .negated ∧
    screening.expected 7 false [some .unnecessaryHealthTest] = .established ∧
    screening.expected 7 true [some .unnecessaryHealthTest] = .negated := by decide

example : shortfalls.expected .established .negated .negated .established =
    [.promptNotice, .specialCare] ∧
    shortfalls.expected .established .negated .undetermined .undetermined = [.specialCare] ∧
    shortfalls.expected .established .negated .established .established = [.promptNotice] ∧
    shortfalls.expected .established .undetermined .negated .established = [.specialCare] ∧
    shortfalls.expected .undetermined .negated .established .undetermined = [.promptNotice] ∧
    localLink.expected .established .established .negated = .established ∧
    localLink.expected .established .undetermined .negated = .undetermined := by decide

end CnLaw.Semantics.Administrative.Preschool.EqualAccess
