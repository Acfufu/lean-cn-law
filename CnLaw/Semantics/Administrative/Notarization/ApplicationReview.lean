import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Administrative.Notarization.Practice
import CnLaw.Semantics.Administrative.LawyersAndNotarization.NotaryProcedureAndLiability

/-!
# 《中华人民共和国公证法》第25至27条　不动产遗嘱可在住所地申请，能委托他人办理吗？
2017-09-01 第二次修正，2018-01-01 施行。按修正日定位固定全文。
https://sfj.beijing.gov.cn/sfj/zwgk/2024zcwj/744120751/fl91/744123068/index.html
地点与代办共用同一遗嘱事实。受理另据实际记录，补充权限不决定受理。
-/

namespace CnLaw.Semantics.Administrative.Notarization.ApplicationReview
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Notarization.Practice
open CnLaw.Semantics.Administrative.LawyersAndNotarization.NotaryProcedureAndLiability

@[legal_model, legal_non_action] inductive PropertySite where
  | situs
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Submission where
  | truthful | genuine | lawful | sufficient
  deriving DecidableEq

@[legal_model, legal_non_action] inductive SupplementGround where
  | insufficient
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Notice where
  | meaning | consequences | recordedAndFiled
  deriving DecidableEq

@[legal_model] def ordinaryPlaces : LegalModel (List Link) :=
  .literal (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 25) "1"
    "自然人、法人或者其他组织申请办理公证，可以向住所地、经常居住地、行为地或者事实发生地的公证机构提出。")
    "一般地点有一项相符即可。" "只核候选机构与申请的地点联系。"
    [.domicile, .residence, .act, .fact]

@[legal_model] def ordinaryPlacesTerms : LegalModel.EnumerationMapping ordinaryPlaces :=
  ordinaryPlaces.mapEntries
    [("自然人、法人或者其他组织申请办理公证，可以向住所地", [.domicile]),
     ("经常居住地", [.residence]),
     ("行为地", [.act]),
     ("或者事实发生地的公证机构提出", [.fact])]

@[norm_projection] def ordinaryPlacesProjection : LegalModel.EnumerationProjection ordinaryPlaces :=
  ordinaryPlacesTerms.statement .permission "自然人、法人或者其他组织"
    (decode := fun text => do
      let a ← ordinaryPlacesTerms.decodeExact
        "向住所地、经常居住地、行为地或者事实发生地的公证机构提出公证申请" "自然人、法人或者其他组织申请办理公证，可以向住所地" text
      let b ← ordinaryPlacesTerms.decode "经常居住地"
      let c ← ordinaryPlacesTerms.decode "行为地"
      let d ← ordinaryPlacesTerms.decode "或者事实发生地的公证机构提出"
      return a ++ b ++ c ++ d)
    (prerequisites := ["申请办理公证"])

@[legal_model] def propertyPlace : LegalModel (List PropertySite) :=
  .literal (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 25) "2"
    "申请办理涉及不动产的公证，应当向不动产所在地的公证机构提出；申请办理涉及不动产的委托、声明、赠与、遗嘱的公证，可以适用前款规定。")
    "涉及不动产时核对所在地。" "同时保留本款后句的选择。"
    [.situs]

@[legal_model] def propertyPlaceTerms : LegalModel.EnumerationMapping propertyPlace :=
  propertyPlace.mapSingleExplicit "申请办理涉及不动产的公证，应当向不动产所在地的公证机构提出" [.situs]

@[norm_projection] def propertyPlaceProjection : LegalModel.EnumerationProjection propertyPlace :=
  propertyPlaceTerms.statement .duty "申请办理涉及不动产公证的当事人"
    (decode := propertyPlaceTerms.decodeExact
      "向不动产所在地的公证机构提出申请" "申请办理涉及不动产的公证，应当向不动产所在地的公证机构提出")
    (prerequisites := ["申请办理涉及不动产的公证"])
    (paragraphRelations := [.duty, .permission])

@[legal_model] def additionalChoice : LegalModel (List Matter) :=
  .literal (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 25) "2"
    "申请办理涉及不动产的公证，应当向不动产所在地的公证机构提出；申请办理涉及不动产的委托、声明、赠与、遗嘱的公证，可以适用前款规定。")
    "四类事项可选第一款地点。" "委托是公证事项的种类。"
    [.mandate, .declaration, .gift, .will]

@[legal_model] def additionalChoiceTerms : LegalModel.EnumerationMapping additionalChoice :=
  additionalChoice.mapEntries
    [("申请办理涉及不动产的委托", [.mandate]),
     ("声明", [.declaration]),
     ("赠与", [.gift]),
     ("遗嘱的公证，可以适用前款规定", [.will])]

@[norm_projection] def additionalChoiceProjection : LegalModel.EnumerationProjection additionalChoice :=
  additionalChoiceTerms.statement .permission "申请办理涉及不动产的委托、声明、赠与、遗嘱公证的当事人"
    (decode := fun text => do
      let a ← additionalChoiceTerms.decodeExact
        "适用前款规定向住所地、经常居住地、行为地或者事实发生地的公证机构提出申请" "申请办理涉及不动产的委托" text
      let b ← additionalChoiceTerms.decode "声明"
      let c ← additionalChoiceTerms.decode "赠与"
      let d ← additionalChoiceTerms.decode "遗嘱的公证，可以适用前款规定"
      return a ++ b ++ c ++ d)
    (prerequisites := ["申请办理涉及不动产的委托、声明、赠与、遗嘱的公证"])
    (paragraphRelations := [.duty, .permission])

@[legal_model] def personalCases : LegalModel (List PersonalAppearanceMatter) :=
  .literal (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 26) "1"
    "自然人、法人或者其他组织可以委托他人办理公证，但遗嘱、生存、收养关系等应当由本人办理公证的除外。")
    "允许委托办理，但排除应由本人办理的事项。" "其他本人办理事由须另核。"
    [.will, .survival, .adoption, .otherPersonalMatter]

@[legal_model] def personalCasesTerms : LegalModel.EnumerationMapping personalCases :=
  personalCases.mapEntries
    [("自然人、法人或者其他组织可以委托他人办理公证，但遗嘱", [.will]),
     ("生存", [.survival]),
     ("收养关系", [.adoption]),
     ("等应当由本人办理公证的除外", [.otherPersonalMatter])]

@[norm_projection] def personalCasesProjection : LegalModel.EnumerationProjection personalCases :=
  personalCasesTerms.statement .permission "自然人、法人或者其他组织"
    (decode := fun text => do
      let a ← personalCasesTerms.decodeExact
        "委托他人办理公证" "自然人、法人或者其他组织可以委托他人办理公证，但遗嘱" text
      let b ← personalCasesTerms.decode "生存"
      let c ← personalCasesTerms.decode "收养关系"
      let d ← personalCasesTerms.decode "等应当由本人办理公证的除外"
      return a ++ b ++ c ++ d)
    (exceptions := ["遗嘱、生存、收养关系等应当由本人办理公证的"])

@[legal_model] def submission : LegalModel (List Submission) :=
  .literal (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 27) "1"
    "申请办理公证的当事人应当向公证机构如实说明申请公证的事项的有关情况，提供真实、合法、充分的证明材料；提供的证明材料不充分的，公证机构可以要求补充。")
    "如实说明与三项材料要求须同时满足。" "申请人各项履行事实分别核定。"
    [.truthful, .genuine, .lawful, .sufficient]

@[legal_model] def submissionTerms : LegalModel.EnumerationMapping submission :=
  submission.mapEntries
    [("申请办理公证的当事人应当向公证机构如实说明申请公证的事项的有关情况", [.truthful]),
     ("提供真实", [.genuine]),
     ("合法", [.lawful]),
     ("充分的证明材料", [.sufficient])]

@[norm_projection] def submissionProjection : LegalModel.EnumerationProjection submission :=
  submissionTerms.statement .duty "申请办理公证的当事人"
    (decode := fun text => do
      let a ← submissionTerms.decodeExact
        "向公证机构如实说明申请公证的事项的有关情况，提供真实、合法、充分的证明材料" "申请办理公证的当事人应当向公证机构如实说明申请公证的事项的有关情况" text
      let b ← submissionTerms.decode "提供真实"
      let c ← submissionTerms.decode "合法"
      let d ← submissionTerms.decode "充分的证明材料"
      return a ++ b ++ c ++ d)
    (prerequisites := ["申请办理公证"])
    (paragraphRelations := [.duty, .authority])

@[legal_model] def supplement : LegalModel (List SupplementGround) :=
  .literal (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 27) "1"
    "申请办理公证的当事人应当向公证机构如实说明申请公证的事项的有关情况，提供真实、合法、充分的证明材料；提供的证明材料不充分的，公证机构可以要求补充。")
    "材料不充分时有权要求补充。" "只核本款授权，不认定已经要求补充。"
    [.insufficient]

@[legal_model] def supplementTerms : LegalModel.EnumerationMapping supplement :=
  supplement.mapSingleExplicit "提供的证明材料不充分的，公证机构可以要求补充" [.insufficient]

@[norm_projection] def supplementProjection : LegalModel.EnumerationProjection supplement :=
  supplementTerms.statement .authority "公证机构"
    (decode := supplementTerms.decodeExact
      "要求当事人补充证明材料" "提供的证明材料不充分的，公证机构可以要求补充")
    (prerequisites := ["当事人提供的证明材料不充分"])
    (paragraphRelations := [.duty, .authority])

@[legal_model] def notice : LegalModel (List Notice) :=
  .literal (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 27) "2"
    "公证机构受理公证申请后，应当告知当事人申请公证事项的法律意义和可能产生的法律后果，并将告知内容记录存档。")
    "受理后须告知法律意义及可能后果，并记录存档。" "受理另核，只有受理成立时才核实履行情况。"
    [.meaning, .consequences, .recordedAndFiled]

@[legal_model] def noticeTerms : LegalModel.EnumerationMapping notice :=
  notice.mapEntries
    [("公证机构受理公证申请后，应当告知当事人申请公证事项的法律意义", [.meaning]),
     ("和可能产生的法律后果", [.consequences]),
     ("并将告知内容记录存档", [.recordedAndFiled])]

@[norm_projection] def noticeProjection : LegalModel.EnumerationProjection notice :=
  noticeTerms.statement .duty "公证机构"
    (decode := fun text => do
      let a ← noticeTerms.decodeExact
        "告知当事人申请公证事项的法律意义和可能产生的法律后果，并将告知内容记录存档" "公证机构受理公证申请后，应当告知当事人申请公证事项的法律意义" text
      let b ← noticeTerms.decode "和可能产生的法律后果"
      let c ← noticeTerms.decode "并将告知内容记录存档"
      return a ++ b ++ c)
    (prerequisites := ["受理公证申请后"])
    (proceduralTiming := some "受理公证申请后")

/-- 同一申请。其他须本人办理的情形由外部核实，未核时保留未定。 -/
@[legal_model] structure Filing where
  realEstate : FactStatus
  atProperty : FactStatus
  place : Link → FactStatus
  kind : Matter → FactStatus
  survival : FactStatus
  adoption : FactStatus
  otherPersonal : FactStatus
  usesAgent : FactStatus

@[legal_model] def location : LegalModel (Filing → FactStatus) :=
  venue.atSource propertyPlace.reading.source (fun f =>
    let general := FactStatus.any (ordinaryPlaces.expected.map f.place)
    let extra := FactStatus.any (additionalChoice.expected.map f.kind)
    let site := FactStatus.any (propertyPlace.expected.map fun | .situs => f.atProperty)
    let specific := site.or (extra.and general)
    match f.realEstate with
    | .established => specific
    | .negated => general
    | .undetermined => if specific = general then general else .undetermined)
    (supporting := [⟨ordinaryPlaces.reading.source, .relatedProvision, "第二款回指第一款普通申请地。"⟩])

@[legal_model] def representation : LegalModel (Filing → FactStatus) :=
  personalCases.withExpected fun f =>
    let personal := FactStatus.any (personalCases.expected.map fun
      | .will => f.kind .will
      | .survival => f.survival
      | .adoption => f.adoption
      | .otherPersonalMatter => f.otherPersonal)
    (f.usesAgent.and personal).not

/-- 仅核地点和代办两项，不给出受理决定。 -/
@[legal_model] def filingRoute : LegalModel (Filing → FactStatus) :=
  location.atSource location.reading.source
    (fun f => (location.expected f).and (representation.expected f))
    (conclusion := "地点有据且代办方式未触犯本人办理例外。")
    (scopeNote := "仅第25至26条，不判断授权手续。")
    (supporting := [⟨ordinaryPlaces.reading.source, .relatedProvision, "一般地点。"⟩,
      ⟨personalCases.reading.source, .relatedProvision, "地点选择不扩大代办许可。"⟩])

theorem location_alignment (f : Filing) :
    location.expected f = venue.expected f.realEstate f.atProperty f.place f.kind := by
  have h : f.atProperty.or .negated = f.atProperty := by cases f.atProperty <;> rfl
  simp only [location, LegalModel.atSource, propertyPlace, LegalModel.literal, List.map, FactStatus.any, h]
  rfl

/-- 本人办理例外待核时，本人自行申办可排除代办问题，实际委托则仍待核。 -/
theorem open_exception (f : Filing) (w : f.kind .will = .negated)
    (s : f.survival = .negated) (a : f.adoption = .negated)
    (u : f.otherPersonal = .undetermined) :
    representation.expected f =
      if f.usesAgent = .negated then .established else .undetermined := by
  simp only [representation, LegalModel.withExpected, personalCases, LegalModel.literal,
    List.map, w, s, a, u]
  cases f.usesAgent <;> rfl

theorem route_characterization (f : Filing) :
    filingRoute.expected f =
      (venue.expected f.realEstate f.atProperty f.place f.kind).and
        (f.usesAgent.and (FactStatus.any
          [f.kind .will, f.survival, f.adoption, f.otherPersonal])).not := by
  change (location.expected f).and (representation.expected f) = _
  rw [location_alignment]
  rfl

/-- 遗嘱共用同一事实，普通地点足够时不受所在地和不动产事实待核影响。 -/
theorem will_route (f : Filing) (w : f.kind .will = .established)
    (p : f.place .domicile = .established) :
    location.expected f = .established ∧ filingRoute.expected f = f.usesAgent.not := by
  have anyYes (a : FactStatus) : a.or .established = .established := by cases a <;> rfl
  have yesAny (a : FactStatus) : FactStatus.established.or a = .established := rfl
  have both : FactStatus.established.and .established = .established := rfl
  have h : venue.expected f.realEstate f.atProperty f.place f.kind = .established := by
    cases f.realEstate <;>
      simp [venue, links, exceptions, w, p, anyYes, yesAny, both]
  rw [location_alignment, route_characterization, h, w]
  cases f.usesAgent <;> exact ⟨rfl, rfl⟩

/-- 补充与否只看充分性。告知和存档按同一次申请的实际受理状态分流。 -/
@[legal_model] structure RecordFacts where
  applicant : Submission → FactStatus
  accepted : FactStatus
  office : Notice → FactStatus

@[legal_model] def applicantPerformance : LegalModel (RecordFacts → FactStatus) :=
  submission.withExpected fun f => FactStatus.all (submission.expected.map f.applicant)

@[legal_model] def mayRequest : LegalModel (RecordFacts → FactStatus) :=
  supplement.withExpected fun f =>
    FactStatus.any (supplement.expected.map fun | .insufficient => (f.applicant .sufficient).not)

@[legal_model, legal_non_action] inductive NoticeReview where
  | beforeAcceptance
  | acceptanceUnknown
  | afterAcceptance (performance : FactStatus)
  deriving DecidableEq

/-- 第27条第2款的时点条件。左列是受理证据，右列是可返回的核验状态。 -/
@[legal_model] def acceptanceCases : LegalModel (List (FactStatus × NoticeReview)) :=
  notice.withExpected
    [(.negated, .beforeAcceptance), (.undetermined, .acceptanceUnknown),
     (.established, .afterAcceptance .established),
     (.established, .afterAcceptance .negated),
     (.established, .afterAcceptance .undetermined)]
    "只有受理已确认时才评价告知存档的履行情况。"
    "未受理和受理待核是触发条件的取值，不是条文另设的处理决定。"

@[legal_model] def acceptanceTerms : LegalModel.EnumerationMapping acceptanceCases :=
  acceptanceCases.mapSingle "公证机构受理公证申请后"

@[legal_model] def reviewNotice : LegalModel (RecordFacts → NoticeReview) :=
  notice.withExpected fun f =>
    match f.accepted with
    | .negated => .beforeAcceptance
    | .undetermined => .acceptanceUnknown
    | .established => .afterAcceptance (FactStatus.all (notice.expected.map f.office))

theorem supplement_boundary (f : RecordFacts) :
    mayRequest.expected f = (f.applicant .sufficient).not ∧
    (mayRequest.expected f = .established → applicantPerformance.expected f = .negated) := by
  have h : mayRequest.expected f = (f.applicant .sufficient).not := by
    simp only [mayRequest, LegalModel.withExpected, supplement, LegalModel.literal, List.map, FactStatus.any]
    cases f.applicant .sufficient <;> rfl
  refine ⟨h, ?_⟩
  rw [h]
  intro insufficient
  have e : f.applicant .sufficient = .negated := by
    cases hs : f.applicant .sufficient <;> rw [hs] at insufficient <;> first | rfl | contradiction
  simp [applicantPerformance, LegalModel.withExpected, submission, LegalModel.literal,
    FactStatus.all, FactStatus.and_eq_negated_iff, e]

theorem applicant_characterization (f : RecordFacts) :
    applicantPerformance.expected f =
      FactStatus.all [f.applicant .truthful, f.applicant .genuine,
        f.applicant .lawful, f.applicant .sufficient] := by rfl

theorem notice_stages (f : RecordFacts) :
    reviewNotice.expected f =
      match f.accepted with
      | .negated => .beforeAcceptance
      | .undetermined => .acceptanceUnknown
      | .established => .afterAcceptance (FactStatus.all
          [f.office .meaning, f.office .consequences, f.office .recordedAndFiled]) := by
  cases f with
  | mk a accepted n => cases accepted <;> rfl

/-- 从告知核验结果可准确还原受理证据，即使履行情况待核。 -/
theorem acceptance_recovery (f : RecordFacts) (s : FactStatus) :
    (s, reviewNotice.expected f) ∈ acceptanceCases.expected ↔ s = f.accepted := by
  rw [notice_stages]
  cases f.accepted <;> cases s <;>
    cases FactStatus.all [f.office .meaning, f.office .consequences, f.office .recordedAndFiled] <;>
    decide

/-- 已受理时，细分后的核验与原合并字段模型相容。 -/
theorem accepted_alignment (f : RecordFacts) (h : f.accepted = .established) :
    let old := art27DisclosureAndArchiving.expected
      ⟨f.applicant .truthful,
        FactStatus.all [f.applicant .genuine, f.applicant .lawful, f.applicant .sufficient],
        f.accepted, (f.office .meaning).and (f.office .consequences), f.office .recordedAndFiled⟩
    applicantPerformance.expected f = old.1 ∧
      reviewNotice.expected f = .afterAcceptance old.2 := by
  dsimp only
  rw [notice_stages, h]
  constructor
  · rfl
  · simp only [art27DisclosureAndArchiving, FactStatus.all]
    cases f.office .meaning <;> cases f.office .consequences <;>
      cases f.office .recordedAndFiled <;> rfl

theorem accepted_omission (f : RecordFacts) (h : f.accepted = .established) :
    reviewNotice.expected f = .afterAcceptance .negated ↔
      f.office .meaning = .negated ∨ f.office .consequences = .negated ∨
      f.office .recordedAndFiled = .negated := by
  rw [notice_stages, h]
  simp [FactStatus.all, FactStatus.and_eq_negated_iff]

/- 全部投影的解码结果与办证检查实际使用的清单一致。 -/
example : ordinaryPlacesProjection.decode
    "向住所地、经常居住地、行为地或者事实发生地的公证机构提出公证申请" =
    some ordinaryPlaces.expected := by decide +kernel

example : propertyPlaceProjection.decode
    "向不动产所在地的公证机构提出申请" =
    some propertyPlace.expected := by decide +kernel

example : additionalChoiceProjection.decode
    "适用前款规定向住所地、经常居住地、行为地或者事实发生地的公证机构提出申请" =
    some additionalChoice.expected := by decide +kernel

example : personalCasesProjection.decode
    "委托他人办理公证" =
    some personalCases.expected := by decide +kernel

example : submissionProjection.decode
    "向公证机构如实说明申请公证的事项的有关情况，提供真实、合法、充分的证明材料" =
    some submission.expected := by decide +kernel

example : supplementProjection.decode
    "要求当事人补充证明材料" =
    some supplement.expected := by decide +kernel

example : noticeProjection.decode
    "告知当事人申请公证事项的法律意义和可能产生的法律后果，并将告知内容记录存档" =
    some notice.expected := by decide +kernel

example : personalCasesProjection.decode "委托他人办理遗嘱公证" = none ∧
    supplementProjection.decode "应当要求当事人补充证明材料" = none ∧
    noticeProjection.decode "告知当事人申请公证事项的法律意义和可能产生的法律后果" = none := by
  decide +kernel

-- 所在地待核不妨碍遗嘱人本人在住所地申请。
example : filingRoute.expected
    ⟨.established, .undetermined, (fun | .domicile => .established | _ => .negated),
      (fun | .will => .established | _ => .negated),
      .negated, .negated, .undetermined, .negated⟩ = .established := by decide

-- 不动产遗嘱在住所地由他人代办，地点成立但代办受限。
example : filingRoute.expected
    ⟨.established, .negated, (fun | .domicile => .established | _ => .negated),
      (fun | .will => .established | _ => .negated),
      .negated, .negated, .undetermined, .established⟩ = .negated := by decide

-- 不动产赠与可选行为地，仍须另查有无其他本人办理事由。
example (other : FactStatus) : filingRoute.expected
    ⟨.established, .negated, (fun | .act => .established | _ => .negated),
      (fun | .gift => .established | _ => .negated),
      .negated, .negated, other, .established⟩ = other.not := by
  cases other <;> decide

-- 若无第二款四类事由，行为地不能替代不动产所在地。
example : filingRoute.expected
    ⟨.established, .negated, (fun | .act => .established | _ => .negated),
      (fun _ => .negated), .negated, .negated, .undetermined, .negated⟩ = .negated := by decide

-- 材料合法性已否定，充分性仍独立决定补充权限。未存档也不抹去受理待核状态。
example (s : FactStatus) :
    let f : RecordFacts := ⟨(fun | .lawful => .negated | .sufficient => s | _ => .established),
      .undetermined, (fun | .recordedAndFiled => .negated | _ => .established)⟩
    applicantPerformance.expected f = .negated ∧ mayRequest.expected f = s.not ∧
      reviewNotice.expected f = .acceptanceUnknown := by
  cases s <;> decide

-- 已受理且材料不足，补充权限与告知义务并存。存档不能替代后果告知。
example (c : FactStatus) :
    let f : RecordFacts := ⟨(fun | .sufficient => .negated | _ => .undetermined),
      .established, (fun | .consequences => c | _ => .established)⟩
    mayRequest.expected f = .established ∧ reviewNotice.expected f = .afterAcceptance c := by
  cases c <;> decide

end CnLaw.Semantics.Administrative.Notarization.ApplicationReview
