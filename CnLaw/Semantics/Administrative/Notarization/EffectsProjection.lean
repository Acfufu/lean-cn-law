import CnLaw.Semantics.Administrative.Notarization.EffectsAndReview
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国公证法》第36至38条的效力核对
https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml
2017-09-01 修正，2018-01-01 起施行。此处以修正日定位固定全文。
旧模型以施行日标记同一文本，以下分别对照计算结果，不主张两个定位键相等。
词表列出核对事项。结构字段由投影另核，事实待查时保留三态。
-/

namespace CnLaw.Semantics.Administrative.Notarization.EffectsProjection
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Notarization.EffectsAndReview

@[legal_auxiliary "按给定的逐项取值合取有限清单，不选择法律条件。"]
private def jointly {α : Type} (value : α → FactStatus) (xs : List α) : FactStatus :=
  xs.foldr (fun x tail => (value x).and tail) .established

@[legal_model, legal_non_action] inductive ProofCondition where
  | eligible | notarized | noSufficientRebuttal
  deriving DecidableEq

@[legal_model] def proofConditions : LegalModel (List ProofCondition) :=
  evidence.atSource
    (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 36) "1"
      "经公证的民事法律行为、有法律意义的事实和文书，应当作为认定事实的根据，但有相反证据足以推翻该项公证的除外。")
    [.eligible, .notarized, .noSufficientRebuttal]

@[legal_model] def proofTerms : LegalModel.EnumerationMapping proofConditions :=
  proofConditions.mapEntries
    [("经公证的", [.notarized]),
     ("民事法律行为、有法律意义的事实和文书，应当作为认定事实的根据", [.eligible]),
     ("但有相反证据足以推翻该项公证的除外", [.noSufficientRebuttal])]

@[norm_projection] def proofProjection : LegalModel.EnumerationProjection proofConditions :=
  proofTerms.statement .effect "经公证的民事法律行为、有法律意义的事实和文书"
    (decode := fun text => do
      let scope ← proofTerms.decodeExact "作为认定事实的根据"
        "民事法律行为、有法律意义的事实和文书，应当作为认定事实的根据" text
      let certified ← proofTerms.decode "经公证的"
      let exception ← proofTerms.decode "但有相反证据足以推翻该项公证的除外"
      return scope ++ certified ++ exception)
    (exceptions := ["有相反证据足以推翻该项公证的"])

@[legal_model] def assessProof :
    LegalModel (FactStatus → FactStatus → FactStatus → List ProofCondition → FactStatus) :=
  proofConditions.withExpected fun covered certified rebuttal => jointly fun
    | .eligible => covered
    | .notarized => certified
    | .noSufficientRebuttal => rebuttal.not

theorem rebuttal_alignment (c n s : FactStatus) :
    (proofProjection.decode "作为认定事实的根据").map (assessProof.expected c n s) =
      some (evidence.expected c n s) := by
  have h : proofProjection.decode "作为认定事实的根据" =
      some [.eligible, .notarized, .noSufficientRebuttal] := by decide +kernel
  rw [h]
  cases s <;> rfl

@[legal_model, legal_non_action] inductive ApplicationCondition where
  | notarized | paymentContent | recordedConsent | eitherDefault
  deriving DecidableEq

@[legal_model] def applicationConditions : LegalModel (List ApplicationCondition) :=
  enforcement.atSource
    (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 37) "1"
      "对经公证的以给付为内容并载明债务人愿意接受强制执行承诺的债权文书，债务人不履行或者履行不适当的，债权人可以依法向有管辖权的人民法院申请执行。")
    [.notarized, .paymentContent, .recordedConsent, .eitherDefault]

@[legal_model] def applicationTerms : LegalModel.EnumerationMapping applicationConditions :=
  applicationConditions.mapEntries
    [("对经公证的", [.notarized]),
     ("以给付为内容", [.paymentContent]),
     ("并载明债务人愿意接受强制执行承诺的债权文书", [.recordedConsent]),
     ("债务人不履行或者履行不适当的，债权人可以依法向有管辖权的人民法院申请执行", [.eitherDefault])]

@[norm_projection] def applicationProjection : LegalModel.EnumerationProjection applicationConditions :=
  applicationTerms.statement .right "债权人"
    (decode := fun text => do
      let trigger ← applicationTerms.decodeExact "向有管辖权的人民法院申请执行经公证的债权文书"
        "债务人不履行或者履行不适当的，债权人可以依法向有管辖权的人民法院申请执行" text
      let certified ← applicationTerms.decode "对经公证的"
      let content ← applicationTerms.decode "以给付为内容"
      let consent ← applicationTerms.decode "并载明债务人愿意接受强制执行承诺的债权文书"
      return certified ++ content ++ consent ++ trigger)
    (prerequisites := ["债权文书经公证", "以给付为内容", "载明债务人愿意接受强制执行承诺",
      "债务人不履行或者履行不适当"])
    (proceduralTiming := some "债务人不履行或者履行不适当")

/-- performanceDue 表示以给付为内容。债权人及有管辖权的法院限定本款适用范围。 -/
@[legal_model] def assessApplication :
    LegalModel (DebtInstrument → List ApplicationCondition → FactStatus) :=
  applicationConditions.withExpected fun d => jointly fun
    | .notarized => d.certified
    | .paymentContent => d.performanceDue
    | .recordedConsent => d.undertakingRecorded
    | .eitherDefault => d.nonperformance.or d.improperPerformance

theorem application_alignment (d : DebtInstrument) :
    (applicationProjection.decode "向有管辖权的人民法院申请执行经公证的债权文书").map
      (assessApplication.expected d) = some (enforcement.expected d) := by
  have h : applicationProjection.decode "向有管辖权的人民法院申请执行经公证的债权文书" =
      some [.notarized, .paymentContent, .recordedConsent, .eitherDefault] := by decide +kernel
  have unit (a : FactStatus) : a.and .established = a := by cases a <;> rfl
  have assoc (a b c : FactStatus) : (a.and b).and c = a.and (b.and c) := by
    cases a <;> cases b <;> cases c <;> rfl
  rw [h]
  change some (d.certified.and (d.performanceDue.and (d.undertakingRecorded.and
    ((d.nonperformance.or d.improperPerformance).and .established)))) = _
  simp only [unit, enforcement, assoc]

@[legal_model, legal_non_action] inductive CourtCondition where
  | withinReview | errorConfirmed | rulingIssued | creditorServed | debtorServed | officeServed
  deriving DecidableEq

@[legal_model] def courtConditions : LegalModel (List CourtCondition) :=
  LegalModel.literal
    (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 37) "2"
      "前款规定的债权文书确有错误的，人民法院裁定不予执行，并将裁定书送达双方当事人和公证机构。")
    "前款文书进入相应审查且法院确认确有错误时应裁定不予执行。另查实际裁定与裁定书完整送达。"
    "限同一审查范围及对应裁定。前两项合取核裁定义务，后四项合取核送达完成。未核迟延责任。"
    [.withinReview, .errorConfirmed, .rulingIssued, .creditorServed, .debtorServed, .officeServed]
    (methods := [.literal, .systematic])
    (supporting := [applicationConditions.asRelatedSupport "前款确定文书范围，申请条件不能代替法院审查。"])
    (externalFacts := ["审查范围、法院对错误的认定、已作出不予执行裁定、向两方及公证机构分别送达。"])

@[legal_model] def courtTerms : LegalModel.EnumerationMapping courtConditions :=
  courtConditions.mapEntries
    [("前款规定的债权文书确有错误的", [.withinReview, .errorConfirmed]),
     ("人民法院裁定不予执行", [.rulingIssued]),
     ("并将裁定书送达双方当事人和公证机构", [.creditorServed, .debtorServed, .officeServed])]

@[norm_projection] def courtProjection : LegalModel.EnumerationProjection courtConditions :=
  courtTerms.statement .procedure "人民法院"
    (decode := fun text => do
      guard (text == "裁定不予执行并将裁定书送达双方当事人和公证机构")
      let duty ← courtTerms.decode "前款规定的债权文书确有错误的"
      let ruling ← courtTerms.decode "人民法院裁定不予执行"
      let delivery ← courtTerms.decode "并将裁定书送达双方当事人和公证机构"
      return duty ++ ruling ++ delivery)
    (prerequisites := ["前款规定的债权文书确有错误"])
    (proceduralTiming := some "债权文书确有错误")

@[legal_model] def assessCourt :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      List CourtCondition → FactStatus × FactStatus) :=
  courtConditions.withExpected fun review err ruled creditor debtor office xs =>
    let value : CourtCondition → FactStatus
      | .withinReview => review
      | .errorConfirmed => err
      | .rulingIssued => ruled
      | .creditorServed => creditor
      | .debtorServed => debtor
      | .officeServed => office
    (jointly value (xs.take 2), jointly value (xs.drop 2))

theorem court_alignment (i e r c d o : FactStatus) :
    (courtProjection.decode "裁定不予执行并将裁定书送达双方当事人和公证机构").map
      (assessCourt.expected i e r c d o) =
      some (refusal.expected i e, service.expected r c d o) := by
  have h : courtProjection.decode "裁定不予执行并将裁定书送达双方当事人和公证机构" =
      some [.withinReview, .errorConfirmed, .rulingIssued, .creditorServed,
        .debtorServed, .officeServed] := by decide +kernel
  rw [h]
  cases e <;> cases o <;> rfl

/-- 公证及给付内容已核实，履行不适当成立时，承诺状态仍决定申请条件。
在前款文书的审查范围内，双方送达均成立时，另核法院认定、实际裁定与机构送达。 -/
theorem execution_boundaries (consent other err ruled office : FactStatus) :
    (applicationProjection.decode "向有管辖权的人民法院申请执行经公证的债权文书").map
      (assessApplication.expected ⟨.established, .established, consent, other, .established⟩) =
        some consent ∧
    (courtProjection.decode "裁定不予执行并将裁定书送达双方当事人和公证机构").map
      (assessCourt.expected .established err ruled .established .established office) =
        some (err, ruled.and office) := by
  rw [application_alignment, court_alignment]
  constructor
  · cases consent <;> cases other <;> rfl
  · cases err <;> cases office <;> rfl

@[legal_model, legal_non_action] inductive FormCondition where
  | applicableRule | missingNotarization
  deriving DecidableEq

@[legal_model] def formConditions : LegalModel (List FormCondition) :=
  formRequirement.atSource
    (.inEdition ⟨"cn_04_047", "2017-09-01"⟩ (.ordinary 38) "1"
      "法律、行政法规规定未经公证的事项不具有法律效力的，依照其规定。")
    [.applicableRule, .missingNotarization]

@[legal_model] def formTerms : LegalModel.EnumerationMapping formConditions :=
  formConditions.mapEntries
    [("法律、行政法规规定", [.applicableRule]),
     ("未经公证的事项不具有法律效力的，依照其规定", [.missingNotarization])]

@[norm_projection] def formProjection : LegalModel.EnumerationProjection formConditions :=
  formTerms.statement .effect "未经公证的事项"
    (decode := fun text => do
      let missing ← formTerms.decodeExact "不具有法律效力"
        "未经公证的事项不具有法律效力的，依照其规定" text
      let rule ← formTerms.decode "法律、行政法规规定"
      return rule ++ missing)
    (prerequisites := ["法律、行政法规规定未经公证的事项不具有法律效力"])

@[legal_model] def assessForm :
    LegalModel (FactStatus → FactStatus → FactStatus → List FormCondition → FactStatus) :=
  formConditions.withExpected fun statute regulation certified => jointly fun
    | .applicableRule => statute.or regulation
    | .missingNotarization => certified.not

theorem referral_alignment (s a n : FactStatus) :
    (formProjection.decode "不具有法律效力").map (assessForm.expected s a n) =
      some (formRequirement.expected s a n) := by
  have h : formProjection.decode "不具有法律效力" =
      some [.applicableRule, .missingNotarization] := by decide +kernel
  rw [h]
  cases n <;> rfl

end CnLaw.Semantics.Administrative.Notarization.EffectsProjection
