import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国气象法》第13、14条　装备与器具的使用限制
2016-11-07 第三次修正并施行。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230714_3162873.html

同一拟使用时点分别核对适用身份。只汇合明确的使用障碍，另查手续和建标权限。
-/

namespace CnLaw.Semantics.Meteorology.Instruments
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Requirement where
  | technicalConformity | centralReview
  | noReview | failedReview
  | statutoryVerification
  | noVerification | failedVerification | expired
  | centralStandard | provincialStandard
  | priorAssessment
  deriving DecidableEq

@[legal_model] def equipmentTerms : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_037", "2016-11-07"⟩ 13 "1"
    "气象专用技术装备应当符合国务院气象主管机构规定的技术要求，并经国务院气象主管机构审查合格；").literalModel
    "技术符合和审查合格均须满足。" "限气象专用技术装备。" [.technicalConformity, .centralReview]

@[legal_model] def equipmentMap : LegalModel.EnumerationMapping equipmentTerms :=
  equipmentTerms.mapSingleExplicit "气象专用技术装备应当符合国务院气象主管机构规定的技术要求，并经国务院气象主管机构审查合格"
    [.technicalConformity, .centralReview]

@[norm_projection] def equipmentProjection : LegalModel.EnumerationProjection equipmentTerms :=
  equipmentMap.statement .duty "气象专用技术装备"
    (decode := equipmentMap.decodeExact "应当符合国务院气象主管机构规定的技术要求，并经国务院气象主管机构审查合格"
      "气象专用技术装备应当符合国务院气象主管机构规定的技术要求，并经国务院气象主管机构审查合格")

@[legal_model] def reviewTerms : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_037", "2016-11-07"⟩ 13 "1"
    "未经审查或者审查不合格的，不得在气象业务中使用。").literalModel
    "两种审查障碍任一即禁用。" "只限气象业务中使用。" [.noReview, .failedReview]

@[legal_model] def reviewMap : LegalModel.EnumerationMapping reviewTerms :=
  reviewTerms.mapSingleExplicit "未经审查或者审查不合格的，不得在气象业务中使用" [.noReview, .failedReview]

@[norm_projection] def reviewProjection : LegalModel.EnumerationProjection reviewTerms :=
  reviewMap.statement .prohibition "任何单位或个人"
    (decode := reviewMap.decodeExact "不得在气象业务中使用未经审查或者审查不合格的气象专用技术装备"
      "未经审查或者审查不合格的，不得在气象业务中使用")
    (prerequisites := ["未经审查或者审查不合格"])

@[legal_model] def verificationTerms : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_037", "2016-11-07"⟩ 14 "1"
    "气象计量器具应当依照《中华人民共和国计量法》的有关规定，经气象计量检定机构检定。").literalModel
    "检定须符合转引规定并由气象计量检定机构进行。" "只核检定手续。" [.statutoryVerification]

@[legal_model] def verificationMap : LegalModel.EnumerationMapping verificationTerms :=
  verificationTerms.mapSingleExplicit "气象计量器具应当依照《中华人民共和国计量法》的有关规定，经气象计量检定机构检定"
    [.statutoryVerification]

@[norm_projection] def verificationProjection : LegalModel.EnumerationProjection verificationTerms :=
  verificationMap.statement .duty "气象计量器具"
    (decode := verificationMap.decodeExact "应当依照《中华人民共和国计量法》的有关规定，经气象计量检定机构检定"
      "气象计量器具应当依照《中华人民共和国计量法》的有关规定，经气象计量检定机构检定")

@[legal_model] def meterTerms : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_037", "2016-11-07"⟩ 14 "1"
    "未经检定、检定不合格或者超过检定有效期的气象计量器具，不得使用。").literalModel
    "未检、检定不合格、超期各自阻却使用。" "限气象计量器具。" [.noVerification, .failedVerification, .expired]

@[legal_model] def meterMap : LegalModel.EnumerationMapping meterTerms :=
  meterTerms.mapSingleExplicit "未经检定、检定不合格或者超过检定有效期的气象计量器具，不得使用"
    [.noVerification, .failedVerification, .expired]

@[norm_projection] def meterProjection : LegalModel.EnumerationProjection meterTerms :=
  meterMap.statement .prohibition "任何单位或个人"
    (decode := meterMap.decodeExact "不得使用未经检定、检定不合格或者超过检定有效期的气象计量器具"
      "未经检定、检定不合格或者超过检定有效期的气象计量器具，不得使用")
    (prerequisites := ["未经检定、检定不合格或者超过检定有效期"])

@[legal_model] def standardTerms : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_037", "2016-11-07"⟩ 14 "2"
    "国务院气象主管机构和省、自治区、直辖市气象主管机构可以根据需要建立气象计量标准器具").literalModel
    "两级气象主管机构均有按需建标的权限。" "不要求联合建立。" [.centralStandard, .provincialStandard]

@[legal_model] def standardMap : LegalModel.EnumerationMapping standardTerms :=
  standardTerms.mapSingleExplicit "国务院气象主管机构和省、自治区、直辖市气象主管机构可以根据需要建立气象计量标准器具" [.centralStandard, .provincialStandard]

@[norm_projection] def standardProjection : LegalModel.EnumerationProjection standardTerms :=
  standardMap.statement .authority "国务院气象主管机构和省、自治区、直辖市气象主管机构"
    (decode := standardMap.decodeExact "可以根据需要建立气象计量标准器具"
      "国务院气象主管机构和省、自治区、直辖市气象主管机构可以根据需要建立气象计量标准器具")
    (prerequisites := ["根据需要"])

@[legal_model] def highestTerms : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_037", "2016-11-07"⟩ 14 "2"
    "其各项最高计量标准器具依照《中华人民共和国计量法》的规定，经考核合格后，方可使用。").literalModel
    "各项最高计量标准器具须先依法考核合格。" "限前句所指机构的最高标准器具。" [.priorAssessment]

@[legal_model] def highestMap : LegalModel.EnumerationMapping highestTerms :=
  highestTerms.mapSingleExplicit "其各项最高计量标准器具依照《中华人民共和国计量法》的规定，经考核合格后，方可使用"
    [.priorAssessment]

@[norm_projection] def highestProjection : LegalModel.EnumerationProjection highestTerms :=
  highestMap.statement .duty "气象计量标准器具" (prerequisites := ["经考核合格"])

/-- 已实施但结论待查，与是否实施尚待查分别记录。 -/
@[legal_auxiliary "审查、检定共用的证据形态"] inductive Examination where
  | absent
  | performed (passed : FactStatus)
  | unknown
  deriving DecidableEq

@[legal_auxiliary "从程序记录读取是否已经通过"] def Examination.pass : Examination → FactStatus
  | .absent => .negated
  | .performed result => result
  | .unknown => .undetermined

/-- 同一精度下，拟使用时刻减基准时刻。缺少足够精度时传 none。 -/
@[legal_auxiliary "共用的精确时序比较"] def strictlyLater : Option Int → FactStatus
  | none => .undetermined
  | some d => if d > 0 then .established else .negated

@[legal_model] def equipmentComplies : LegalModel (FactStatus → Examination → FactStatus) :=
  equipmentTerms.reading.source.literalModel
    "技术符合且国务院气象主管机构已审查合格，才满足前段要求。" "只查已识别的气象专用技术装备。"
    (fun technical review => technical.and review.pass)
    (externalFacts := ["是否符合规定技术要求、国务院气象主管机构的审查记录。"])

theorem compliance_status (t : FactStatus) (r : Examination) :
    equipmentComplies.expected t r =
      if t = .established ∧ r = .performed .established then .established
      else if t = .negated ∨ r = .absent ∨ r = .performed .negated then .negated
      else .undetermined := by
  cases r with
  | performed p => cases p <;> cases t <;> rfl
  | _ => cases t <;> rfl

@[legal_model] def reviewBar : LegalModel (FactStatus → FactStatus → Examination → FactStatus) :=
  reviewTerms.reading.source.literalModel
    "专用装备用于气象业务，未审或审查不合格即触发禁用。" "审查合格不代替技术符合。"
    (fun equipment business review => (equipment.and business).and review.pass.not)
    (supporting := [.related equipmentTerms.reading.source "前段确定装备及审查机关。"])
    (externalFacts := ["装备身份、用途及国务院气象主管机构的审查记录。"])

theorem review_status (e b : FactStatus) (r : Examination) :
    reviewBar.expected e b r =
      if e = .established ∧ b = .established ∧ (r = .absent ∨ r = .performed .negated)
      then .established
      else if e = .negated ∨ b = .negated ∨ r = .performed .established then .negated
      else .undetermined := by
  cases r with
  | performed p => cases p <;> cases e <;> cases b <;> rfl
  | _ => cases e <;> cases b <;> rfl

@[legal_model] def verifiedAsRequired : LegalModel (Examination → FactStatus → FactStatus → FactStatus) :=
  verificationTerms.reading.source.literalModel
    "已检定、机构适格、程序符合转引规定共同满足检定手续。" "检定结果另查，不从机构争议直接推出未经检定。"
    (fun record agency procedure => match record with
      | .absent => .negated
      | .performed _ => agency.and procedure
      | .unknown => FactStatus.undetermined.and (agency.and procedure))
    (externalFacts := ["检定记录、机构是否为气象计量检定机构、转引规定的程序要求是否满足。"])

theorem verification_status (r : Examination) (a p : FactStatus) :
    verifiedAsRequired.expected r a p =
      if r ≠ .unknown ∧ r ≠ .absent ∧ a = .established ∧ p = .established then .established
      else if r = .absent ∨ a = .negated ∨ p = .negated then .negated
      else .undetermined := by
  cases r <;> cases a <;> cases p <;> simp [verifiedAsRequired, LawSource.SourceText.literalModel,
    LegalModel.literal, FactStatus.and]

@[legal_model] def meterBar : LegalModel (FactStatus → Examination → Option Int → FactStatus) :=
  meterTerms.reading.source.literalModel
    "未检、检定不合格或使用时已过有效期，均禁止使用。" "不附加气象业务用途。有效期终点本身未超过。"
    (fun meter record elapsed => meter.and (record.pass.not.or (strictlyLater elapsed)))
    (externalFacts := ["气象计量器具身份、检定记录、使用时刻减检定有效期终点的精确差值。"])

theorem meter_status (m : FactStatus) (r : Examination) (d : Option Int) :
    meterBar.expected m r d =
      if m = .established ∧ (r = .absent ∨ r = .performed .negated ∨ d.any (fun n => decide (0 < n)) = true)
      then .established
      else if m = .negated ∨ (r = .performed .established ∧ d.any (fun n => decide (n ≤ 0)) = true)
      then .negated else .undetermined := by
  cases r with
  | performed q =>
    cases d with
    | none => cases q <;> cases m <;> rfl
    | some n =>
      by_cases h : 0 < n <;> cases q <;> cases m <;>
        simp [meterBar, LawSource.SourceText.literalModel, LegalModel.literal, strictlyLater,
          Option.any, ← Int.not_lt, h, Examination.pass, FactStatus.and, FactStatus.or, FactStatus.not]
  | _ =>
    cases d with
    | none => cases m <;> rfl
    | some n =>
      by_cases h : 0 < n <;> cases m <;>
        simp [meterBar, LawSource.SourceText.literalModel, LegalModel.literal, strictlyLater,
          Option.any, ← Int.not_lt, h, Examination.pass, FactStatus.and, FactStatus.or, FactStatus.not]

@[legal_model] def mayEstablish : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  standardTerms.reading.source.literalModel
    "国务院或省级气象主管机构根据需要可以建标。" "只判断本款授权，未要求务必建立。"
    (fun central provincial need => (central.or provincial).and need)
    (externalFacts := ["是否为国务院气象主管机构、是否为省级气象主管机构、建标需要。"])

theorem authority_status (c p n : FactStatus) :
    mayEstablish.expected c p n =
      if (c = .established ∨ p = .established) ∧ n = .established then .established
      else if (c = .negated ∧ p = .negated) ∨ n = .negated then .negated
      else .undetermined := by
  cases c <;> cases p <;> cases n <;> rfl

@[legal_model] def assessmentBar : LegalModel (FactStatus → FactStatus → Option Int → FactStatus) :=
  highestTerms.reading.source.literalModel
    "所列机构各项最高标准须有先于使用的依法考核合格结论。"
    "按本次使用所依据的考核判断，不以建标需要代替考核。"
    (fun highest passed elapsed => highest.and (passed.and (strictlyLater elapsed)).not)
    (supporting := [.related standardTerms.reading.source "确定其所指的机构范围。"])
    (externalFacts := ["是否为所列机构的各项最高计量标准器具，依法考核是否合格，使用时刻减考核结论时刻。"])

theorem assessment_status (s q : FactStatus) (d : Option Int) :
    assessmentBar.expected s q d =
      if s = .established ∧ (q = .negated ∨ d.any (fun n => decide (n ≤ 0)) = true) then .established
      else if s = .negated ∨ (q = .established ∧ d.any (fun n => decide (0 < n)) = true) then .negated
      else .undetermined := by
  cases d with
  | none => cases s <;> cases q <;> rfl
  | some n =>
    by_cases h : 0 < n <;> cases s <;> cases q <;>
      simp [assessmentBar, LawSource.SourceText.literalModel, LegalModel.literal, strictlyLater, Option.any, h,
        ← Int.not_lt, FactStatus.and, FactStatus.not]

/-- 各身份独立核实，允许重合。两个差值共用同一拟使用时刻。 -/
@[legal_model] structure ProposedUse where
  equipment : FactStatus
  business : FactStatus
  review : Examination
  meter : FactStatus
  verification : Examination
  sinceExpiry : Option Int
  highest : FactStatus
  assessmentPassed : FactStatus
  sinceAssessment : Option Int

@[legal_model] def useBar : LegalModel (ProposedUse → FactStatus) :=
  meterTerms.reading.source.literalModel
    "同一拟使用行为只要触发一项明文限制，即有使用障碍。"
    "否定只排除三项使用障碍，不等于履行全部手续，不推出许可或处罚。"
    (fun u => (reviewBar.expected u.equipment u.business u.review).or
      ((meterBar.expected u.meter u.verification u.sinceExpiry).or
        (assessmentBar.expected u.highest u.assessmentPassed u.sinceAssessment)))
    (methods := [.literal, .systematic])
    (supporting := [.related reviewBar.reading.source "业务使用的审查限制。",
      .related assessmentBar.reading.source "最高标准的额外前置考核。"])
    (externalFacts := ["同一器具各项身份、用途和各自的程序及时间证据。"])

theorem useBar_yes (u : ProposedUse) :
    useBar.expected u = .established ↔
      reviewBar.expected u.equipment u.business u.review = .established ∨
      meterBar.expected u.meter u.verification u.sinceExpiry = .established ∨
      assessmentBar.expected u.highest u.assessmentPassed u.sinceAssessment = .established := by
  change FactStatus.or _ (FactStatus.or _ _) = _ ↔ _
  rw [FactStatus.or_eq_established_iff, FactStatus.or_eq_established_iff]

theorem useBar_no (u : ProposedUse) :
    useBar.expected u = .negated ↔
      reviewBar.expected u.equipment u.business u.review = .negated ∧
      meterBar.expected u.meter u.verification u.sinceExpiry = .negated ∧
      assessmentBar.expected u.highest u.assessmentPassed u.sinceAssessment = .negated := by
  change FactStatus.or _ (FactStatus.or _ _) = _ ↔ _
  rw [FactStatus.or_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 已过有效期时，其余身份、检定结果和考核均不能消除此项障碍。 -/
theorem expiry_dominates (u : ProposedUse) (n : Int) (h : 0 < n) :
    useBar.expected { u with meter := .established, sinceExpiry := some n } = .established := by
  apply (useBar_yes _).mpr
  right
  left
  rw [meter_status]
  simp [Option.any, h]

/-- 若考核结论不早于有效期终点，任何拟使用时刻至少有一项障碍。 -/
theorem no_window (useTime expiry assessment : Int) (h : expiry ≤ assessment) (u : ProposedUse) :
    useBar.expected { u with
      meter := .established
      highest := .established
      sinceExpiry := some (useTime - expiry)
      sinceAssessment := some (useTime - assessment) }
      = .established := by
  apply (useBar_yes _).mpr
  right
  by_cases he : expiry < useTime
  · left
    rw [meter_status]
    simp [Option.any, he]
  · right
    have hp : useTime - assessment ≤ 0 := by omega
    rw [assessment_status]
    simp [Option.any, hp]

/-- 已有合格检定的最高标准，在两道时间限制下排除障碍的完整区间。 -/
theorem usable_window (expiry assessment : Int) :
    useBar.expected ⟨.negated, .undetermined, .unknown, .established,
      .performed .established, some expiry, .established, .established, some assessment⟩ = .negated ↔
      expiry ≤ 0 ∧ 0 < assessment := by
  rw [useBar_no, review_status, meter_status, assessment_status]
  by_cases he : 0 < expiry <;> by_cases ha : 0 < assessment <;>
    simp [Option.any, ← Int.not_lt, he, ha]

-- 机构和程序可核实，结果待查时手续成立，但尚不能排除禁用。
example :
    verifiedAsRequired.expected (.performed .undetermined) .established .established = .established ∧
    meterBar.expected .established (.performed .undetermined) (some 0) = .undetermined := by decide

-- 技术不符与审查结论不能互推。
example :
    equipmentComplies.expected .negated (.performed .established) = .negated ∧
    reviewBar.expected .established .established (.performed .established) = .negated ∧
    reviewBar.expected .established .negated .absent = .negated ∧
    reviewBar.expected .established .established .absent = .established := by decide

-- 最高标准已先行考核合格，仍受检定不合格的独立限制。
example : useBar.expected ⟨.undetermined, .undetermined, .unknown, .established,
    .performed .negated, none, .established, .established, some 1⟩ = .established := by decide

example : useBar.expected ⟨.established, .negated, .absent, .established,
    .performed .established, some 0, .established, .established, some 1⟩ = .negated := by decide

example : useBar.expected ⟨.negated, .undetermined, .unknown, .established,
    .performed .established, none, .negated, .undetermined, none⟩ = .undetermined := by decide

end CnLaw.Semantics.Meteorology.Instruments
