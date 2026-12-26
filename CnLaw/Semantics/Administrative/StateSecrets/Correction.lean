import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国保守国家秘密法》第50、54条 · 两种纠正程序
2024-02-27 第二次修订，2024-05-01 施行。
https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_4870c40a6f8249389684d03786d41639.html

以同一机关、单位为对象。分别问通知、建议和提请义务是否触发，以及具体
提请对象是否在法定范围内。事实按同一事项核定，证据不足或冲突未决填未定。
-/
namespace CnLaw.Semantics.StateSecrets.Correction
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Decision where
  | classification | change | release
  deriving DecidableEq, Repr

@[legal_model] def decisions : LegalModel (List Decision) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_013", "2024-02-27"⟩ 50 "1"
    "保密行政管理部门发现国家秘密确定、变更或者解除不当的，应当及时通知有关机关、单位予以纠正。").literalModel
    "发现确定、变更、解除中任一种不当，均须及时通知纠正。"
    "只列第50条的三类决定。" [.classification, .change, .release]

@[legal_model] def decisionMap : LegalModel.EnumerationMapping decisions :=
  decisions.mapSingleExplicit "保密行政管理部门发现国家秘密确定、变更或者解除不当的，应当及时通知有关机关、单位予以纠正" [.classification, .change, .release]

@[norm_projection] def noticeProjection : LegalModel.EnumerationProjection decisions :=
  decisionMap.statement .duty "保密行政管理部门"
    (decode := decisionMap.decodeExact
      "及时通知有关机关、单位予以纠正"
      "保密行政管理部门发现国家秘密确定、变更或者解除不当的，应当及时通知有关机关、单位予以纠正")
    (prerequisites := ["发现国家秘密确定、变更或者解除不当"])
    (proceduralTiming := some "及时")

/-- 每项事实均指保密行政管理部门已经发现该类决定不当。 -/
@[legal_model] def notice : LegalModel ((Decision → FactStatus) → FactStatus) :=
  ⟨{ source := decisions.reading.source
     methods := [.literal]
     conclusion := "任一发现即触发及时通知有关机关、单位予以纠正的义务。"
     scopeNote := "不设固定日数，不从客观不当推定已经发现。"
     externalFacts := ["逐类核定发现及不当。"] },
   fun found => FactStatus.any (decisions.expected.map found)⟩

theorem secrecy_notice_iff (f : Decision → FactStatus) :
    notice.expected f = .established ↔ ∃ d, f d = .established := by
  change FactStatus.any _ = _ ↔ _
  rw [FactStatus.any_eq_established_iff]
  constructor
  · rintro ⟨s, hs, h⟩
    obtain ⟨d, _, rfl⟩ := List.mem_map.mp hs
    exact ⟨d, h⟩
  · rintro ⟨d, h⟩
    exact ⟨_, List.mem_map.mpr ⟨d, by cases d <;> decide, rfl⟩, h⟩

theorem no_notice_iff (f : Decision → FactStatus) :
    notice.expected f = .negated ↔ ∀ d, f d = .negated := by
  change FactStatus.any _ = _ ↔ _
  rw [FactStatus.any_eq_negated_iff]
  constructor
  · exact fun h d => h _ (List.mem_map.mpr ⟨d, by cases d <;> decide, rfl⟩)
  · intro h s hs
    obtain ⟨d, _, rfl⟩ := List.mem_map.mp hs
    exact h d

theorem pending_notice_iff (f : Decision → FactStatus) :
    notice.expected f = .undetermined ↔
      (∀ d, f d ≠ .established) ∧ ¬ (∀ d, f d = .negated) := by
  rw [FactStatus.eq_undetermined_iff_not_established_and_not_negated, Ne, Ne,
    secrecy_notice_iff, no_notice_iff, not_exists]

/-- 受提请机关按与该单位的关系和法定身份核实。other 排除前两种身份。 -/
@[legal_model, legal_non_action] inductive Recipient where
  | immediateSuperior | supervisoryCommission | other
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第54条仅列其上一级机关和监察机关。此值表示两种身份均已排除，供逐人核查时区分范围外与身份待核。"] Recipient.other

@[legal_model] def recipients : LegalModel (List Recipient) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_013", "2024-02-27"⟩ 54 "1"
    "机关、单位对违反国家保密规定的人员不依法给予处分的，保密行政管理部门应当建议纠正；对拒不纠正的，提请其上一级机关或者监察机关对该机关、单位负有责任的领导人员和直接责任人员依法予以处理。").literalModel
    "对不依法给予处分的问题应建议纠正，拒不纠正的应提请其上一级机关或者监察机关依法处理责任人员。"
    "列举受提请机关，不决定具体管辖。" [.immediateSuperior, .supervisoryCommission]

@[legal_model] def recipientMap : LegalModel.EnumerationMapping recipients :=
  recipients.mapSingleExplicit "机关、单位对违反国家保密规定的人员不依法给予处分的，保密行政管理部门应当建议纠正；对拒不纠正的，提请其上一级机关或者监察机关对该机关、单位负有责任的领导人员和直接责任人员依法予以处理"
    [.immediateSuperior, .supervisoryCommission]

@[norm_projection] def disciplineProjection : LegalModel.EnumerationProjection recipients :=
  recipientMap.statement .duty "保密行政管理部门"
    (decode := recipientMap.decodeExact
      "建议纠正；对拒不纠正的，提请其上一级机关或者监察机关对该机关、单位负有责任的领导人员和直接责任人员依法予以处理"
      "机关、单位对违反国家保密规定的人员不依法给予处分的，保密行政管理部门应当建议纠正；对拒不纠正的，提请其上一级机关或者监察机关对该机关、单位负有责任的领导人员和直接责任人员依法予以处理")
    (prerequisites := ["机关、单位对违反国家保密规定的人员不依法给予处分"])

/-- 第二项核查就该人员依法应给的处分未依法给予，不能以尚未处分直接代入。 -/
@[legal_model] def recommendation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := recipients.reading.source
     methods := [.literal]
     conclusion := "人员违反国家保密规定且有关机关、单位未依法给予应给处分，保密行政管理部门应当建议纠正。"
     scopeNote := "不代作违规定性或处分适用判断。"
     externalFacts := ["人员违规、机关或单位不依法给予处分。"] },
   fun violation failure => violation.and failure⟩

/-- 拒不纠正专指该处分问题上的拒不纠正，单纯未回复不能直接认定。 -/
@[legal_model] def referral : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := recipients.reading.source
     methods := [.literal]
     conclusion := "上述处分问题成立且拒不纠正的，应提请法定机关依法处理责任人员。"
     scopeNote := "核查提请义务，不推定提请已经作出。"
     externalFacts := ["处分问题及与之对应的拒不纠正。"] },
   fun v m refused => (recommendation.expected v m).and refused⟩

theorem advice_status (v m : FactStatus) :
    (recommendation.expected v m = .established ↔ v = .established ∧ m = .established) ∧
    (recommendation.expected v m = .negated ↔ v = .negated ∨ m = .negated) ∧
    (recommendation.expected v m = .undetermined ↔ v ≠ .negated ∧ m ≠ .negated ∧
      (v = .undetermined ∨ m = .undetermined)) := by
  cases v <;> cases m <;> decide

theorem referral_iff (v m r : FactStatus) :
    referral.expected v m r = .established ↔
      v = .established ∧ m = .established ∧ r = .established := by
  change FactStatus.and (recommendation.expected v m) r = _ ↔ _
  rw [FactStatus.and_eq_established_iff, (advice_status v m).1, and_assoc]

theorem no_referral_iff (v m r : FactStatus) :
    referral.expected v m r = .negated ↔
      v = .negated ∨ m = .negated ∨ r = .negated := by
  change FactStatus.and (recommendation.expected v m) r = _ ↔ _
  rw [FactStatus.and_eq_negated_iff, (advice_status v m).2.1, or_assoc]

theorem pending_referral_iff (v m r : FactStatus) :
    referral.expected v m r = .undetermined ↔
      v ≠ .negated ∧ m ≠ .negated ∧ r ≠ .negated ∧
      (v = .undetermined ∨ m = .undetermined ∨ r = .undetermined) := by
  cases v <;> cases m <;> cases r <;> decide

/-- 逐人核对一项拟议提请是否同时符合触发条件、机关范围和人员范围。
none 表示受提请机关身份待核。领导身份和所负责任分开查明。 -/
@[legal_model] def proposal : LegalModel
    (FactStatus → FactStatus → FactStatus → Option Recipient →
      FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := recipients.reading.source
     methods := [.literal]
     conclusion := "提请义务触发后，可向其上一级机关或监察机关提请处理负有责任的领导人员和直接责任人员。"
     scopeNote := "逐人核对，不因一人符合即免除对其他责任人员的核查。"
     externalFacts := ["违规、处分问题、拒不纠正、受提请机关身份、本单位领导身份、领导责任、直接责任。"] },
   fun v m r agency leader accountable direct =>
     let eligible := match agency with
       | none => FactStatus.undetermined
       | some a => FactStatus.ofBool (recipients.expected.contains a)
     (referral.expected v m r).and (eligible.and ((leader.and accountable).or direct))⟩

theorem proposal_iff (v m r : FactStatus) (a : Option Recipient) (l b d : FactStatus) :
    proposal.expected v m r a l b d = .established ↔
      (v = .established ∧ m = .established ∧ r = .established) ∧
      (a = some .immediateSuperior ∨ a = some .supervisoryCommission) ∧
      ((l = .established ∧ b = .established) ∨ d = .established) := by
  simp only [proposal, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    referral_iff]
  cases a with
  | none => simp
  | some a => cases a <;> simp [recipients, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool]

theorem proposal_negated_iff (v m r : FactStatus) (a : Option Recipient) (l b d : FactStatus) :
    proposal.expected v m r a l b d = .negated ↔
      (v = .negated ∨ m = .negated ∨ r = .negated) ∨ a = some .other ∨
      ((l = .negated ∨ b = .negated) ∧ d = .negated) := by
  simp only [proposal, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    no_referral_iff]
  cases a with
  | none => simp
  | some a => cases a <;> simp [recipients, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool]

theorem proposal_pending_iff (v m r : FactStatus) (a : Option Recipient) (l b d : FactStatus) :
    proposal.expected v m r a l b d = .undetermined ↔
      ¬ ((v = .established ∧ m = .established ∧ r = .established) ∧
        (a = some .immediateSuperior ∨ a = some .supervisoryCommission) ∧
        ((l = .established ∧ b = .established) ∨ d = .established)) ∧
      ¬ ((v = .negated ∨ m = .negated ∨ r = .negated) ∨ a = some .other ∨
        ((l = .negated ∨ b = .negated) ∧ d = .negated)) := by
  rw [FactStatus.eq_undetermined_iff_not_established_and_not_negated, Ne, Ne,
    proposal_iff, proposal_negated_iff]

/-- 即使解除不当已被发现，处分问题被否定时也不能启动第54条程序。 -/
theorem notice_only (f : Decision → FactStatus) (h : f .release = .established)
    (v r : FactStatus) :
    notice.expected f = .established ∧ recommendation.expected v .negated = .negated ∧
      referral.expected v .negated r = .negated := by
  exact ⟨(secrecy_notice_iff f).2 ⟨_, h⟩, (advice_status _ _).2.1.mpr (.inr rfl),
    (no_referral_iff _ _ _).2 (.inr (.inl rfl))⟩

/-- 两类问题并存。拒不纠正的证据只改变提请环节。 -/
theorem concurrent_duties (r : FactStatus) :
    notice.expected (fun | .change => .established | _ => .undetermined) = .established ∧
    recommendation.expected .established .established = .established ∧
    referral.expected .established .established r = r := by
  cases r <;> decide

-- 三类不当均被排除，仍可能须建议纠正。拒不纠正待核时，提请也待核。
example : notice.expected (fun _ => .negated) = .negated ∧
    recommendation.expected .established .established = .established ∧
    referral.expected .established .established .undetermined = .undetermined := by decide

-- 领导身份已确认且无直接责任时，领导责任成立、否定或待核分别决定本项结果。
example (b : FactStatus) :
    proposal.expected .established .established .established
      (some .immediateSuperior) .established b .negated = b := by
  cases b <;> decide

example : proposal.expected .established .established .established
    (some .supervisoryCommission) .negated .undetermined .established = .established := by decide

example : proposal.expected .established .established .established
    none .negated .undetermined .established = .undetermined := by decide

example : proposal.expected .established .established .established
    (some .other) .negated .undetermined .established = .negated := by decide

end CnLaw.Semantics.StateSecrets.Correction
