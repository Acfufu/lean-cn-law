import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 工伤认定、伤残待遇与停止享受待遇

《中华人民共和国社会保险法》（2018-12-29 修正）第36条第1款、第37、43条。
第37条检验不予认定事由，第36条核对初次享受待遇的条件，第43条单独核对停止享受待遇事由。
每次核对同一职工、伤病和相应时点。认定记录与法定排除事由冲突时需要复核，
不在此自动撤销认定或据初始条件直接决定当前给付。
-/

namespace CnLaw.Semantics.Social.WorkInjury.BenefitStages

open CnLaw CnLaw.Organization

/-- 各字段表示相应情形导致职工本人在工作中伤亡。仅有行为而无因果关系不算。 -/
@[legal_model] structure Causes where
  intentionalCrime : FactStatus
  intoxicationOrDrugUse : FactStatus
  selfHarmOrSuicide : FactStatus
  otherStatutoryCause : FactStatus

/-- 认定事由与已有记录之间的冲突是复核信号，不直接改变记录。 -/
@[legal_model] structure RecognitionReview where
  excluded : FactStatus
  conflict : FactStatus

@[legal_model] def recognition :
    LegalModel (Causes → FactStatus → RecognitionReview) :=
  ⟨{ source := .inEdition ⟨"cn_06_020", "2018-12-29"⟩ 37 "1"
       "职工因下列情形之一导致本人在工作中伤亡的，不认定为工伤：\n（一）故意犯罪；\n（二）醉酒或者吸毒；\n（三）自残或者自杀；\n（四）法律、行政法规规定的其他情形。"
     methods := [.literal]
     conclusion := "任一法定原因成立即落入不予认定事由。若同时有肯定认定记录，提示两者冲突。"
     scopeNote := "仅检验本条排除事由。全部排除也不能自动认定工伤。冲突提示不代替法定纠错程序。"
     externalFacts := ["每项原因与伤亡的因果关系、其他法律或行政法规规定的原因、已作出的工伤认定。"] },
   fun causes recognized =>
     let excluded := causes.intentionalCrime.or
       (causes.intoxicationOrDrugUse.or (causes.selfHarmOrSuicide.or causes.otherStatutoryCause))
     ⟨excluded, excluded.and recognized⟩⟩

/-- 同一时点同一次鉴定的两项证据，分别核实是否已有丧失劳动能力的鉴定结论、
是否拒不接受鉴定。这里的拒绝指本次因拒绝而未受鉴定，不包含其他时点的情况。
一项确认时另一项应当排除，记录相互矛盾时须先核实。 -/
@[legal_model] structure Assessment where
  lossConfirmed : FactStatus
  refused : FactStatus
  consistent : (lossConfirmed = .established → refused = .negated) ∧
    (refused = .established → lossConfirmed = .negated)

/-- 初次待遇条件。不据此计算金额或判断此后是否继续享受。 -/
@[legal_model] structure InitialConditions where
  workInjuryBenefits : FactStatus
  disabilityBenefits : FactStatus

@[legal_model] def initial :
    LegalModel (FactStatus → FactStatus → FactStatus → Assessment → InitialConditions) :=
  ⟨{ source := .inEdition ⟨"cn_06_020", "2018-12-29"⟩ 36 "1"
       "职工因工作原因受到事故伤害或者患职业病，且经工伤认定的，享受工伤保险待遇；其中，经劳动能力鉴定丧失劳动能力的，享受伤残待遇。"
     methods := [.literal]
     conclusion := "因工事故伤害或职业病均须经工伤认定。伤残待遇另须经鉴定确认丧失劳动能力。"
     scopeNote := "仅核第36条第1款所列路径。按核对日是否已有符合要求的鉴定结论判断，不预判鉴定结果。"
     externalFacts := ["因工事故伤害、职业病、生效的工伤认定和相应劳动能力鉴定记录。"] },
   fun accident disease recognized assessment =>
     let basic := (accident.or disease).and recognized
     ⟨basic, basic.and assessment.lossConfirmed⟩⟩

/-- 停止享受待遇以工伤职工为前提。仅因尚无鉴定结果不推定已有拒绝行为。 -/
@[legal_model] def cessation : LegalModel (FactStatus → Assessment → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_020", "2018-12-29"⟩ 43 "1"
       "工伤职工有下列情形之一的，停止享受工伤保险待遇：\n（一）丧失享受待遇条件的；\n（二）拒不接受劳动能力鉴定的；\n（三）拒绝治疗的。"
     methods := [.literal]
     conclusion := "丧失待遇条件、拒不接受鉴定、拒绝治疗任一成立，即触发停止享受工伤保险待遇。"
     scopeNote := "限工伤职工，核对停止事由。恢复待遇、追溯时间和程序另核。"
     externalFacts := ["是否丧失待遇条件、相应鉴定状态以及是否拒绝治疗。拒绝与单纯尚未完成分开取证。"] },
   fun conditionsLost assessment treatmentRefused =>
     conditionsLost.or (assessment.refused.or treatmentRefused)⟩

theorem exclusion_exact (c : Causes) (r : FactStatus) :
    ((recognition.expected c r).excluded = .established ↔
       c.intentionalCrime = .established ∨ c.intoxicationOrDrugUse = .established ∨
       c.selfHarmOrSuicide = .established ∨ c.otherStatutoryCause = .established) ∧
    ((recognition.expected c r).excluded = .negated ↔
       c.intentionalCrime = .negated ∧ c.intoxicationOrDrugUse = .negated ∧
       c.selfHarmOrSuicide = .negated ∧ c.otherStatutoryCause = .negated) := by
  simp only [recognition, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

theorem conflict_exact (c : Causes) (r : FactStatus) :
    ((recognition.expected c r).conflict = .established ↔
       (c.intentionalCrime = .established ∨ c.intoxicationOrDrugUse = .established ∨
        c.selfHarmOrSuicide = .established ∨ c.otherStatutoryCause = .established) ∧
        r = .established) ∧
    ((recognition.expected c r).conflict = .negated ↔
       (c.intentionalCrime = .negated ∧ c.intoxicationOrDrugUse = .negated ∧
        c.selfHarmOrSuicide = .negated ∧ c.otherStatutoryCause = .negated) ∨
        r = .negated) := by
  simp only [recognition, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

theorem basic_exact (accident disease recognized : FactStatus) (a : Assessment) :
    ((initial.expected accident disease recognized a).workInjuryBenefits = .established ↔
       (accident = .established ∨ disease = .established) ∧ recognized = .established) ∧
    ((initial.expected accident disease recognized a).workInjuryBenefits = .negated ↔
       (accident = .negated ∧ disease = .negated) ∨ recognized = .negated) := by
  simp only [initial, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff, and_self]

theorem disability_exact (accident disease recognized : FactStatus) (a : Assessment) :
    ((initial.expected accident disease recognized a).disabilityBenefits = .established ↔
       ((accident = .established ∨ disease = .established) ∧ recognized = .established) ∧
       a.lossConfirmed = .established) ∧
    ((initial.expected accident disease recognized a).disabilityBenefits = .negated ↔
       ((accident = .negated ∧ disease = .negated) ∨ recognized = .negated) ∨
       a.lossConfirmed = .negated) := by
  simp [initial, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem cessation_exact (lost refusedCare : FactStatus) (a : Assessment) :
    (cessation.expected lost a refusedCare = .established ↔
       lost = .established ∨ a.refused = .established ∨ refusedCare = .established) ∧
    (cessation.expected lost a refusedCare = .negated ↔
       lost = .negated ∧ a.refused = .negated ∧ refusedCare = .negated) := by
  simp [cessation, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 同一名已认定的职业病职工，等待鉴定与拒绝鉴定都没有伤残结论，停止事由却不同。 -/
theorem waiting_vs_refusing :
    (initial.expected .negated .established .established
      ⟨.negated, .negated, by decide⟩).workInjuryBenefits = .established ∧
    (initial.expected .negated .established .established
      ⟨.negated, .negated, by decide⟩).disabilityBenefits = .negated ∧
    (initial.expected .negated .established .established ⟨.negated, .established, by decide⟩).disabilityBenefits = .negated ∧
    cessation.expected .negated ⟨.negated, .negated, by decide⟩ .negated = .negated ∧
    cessation.expected .negated ⟨.negated, .established, by decide⟩ .negated = .established := by
  decide

/-- 鉴定记录未查到时，不能把它当作已经查明正在等待鉴定。 -/
theorem missing_record :
    (initial.expected .established .undetermined .established ⟨.undetermined, .undetermined, by decide⟩).disabilityBenefits =
      .undetermined ∧
    cessation.expected .negated ⟨.undetermined, .undetermined, by decide⟩ .negated = .undetermined ∧
    cessation.expected .negated ⟨.undetermined, .undetermined, by decide⟩ .established = .established ∧
    cessation.expected .negated ⟨.undetermined, .negated, by decide⟩ .negated = .negated ∧
    (initial.expected .established .negated .established
      ⟨.undetermined, .negated, by decide⟩).disabilityBenefits = .undetermined ∧
    cessation.expected .negated ⟨.negated, .undetermined, by decide⟩ .negated = .undetermined ∧
    (initial.expected .established .negated .established
      ⟨.negated, .undetermined, by decide⟩).disabilityBenefits = .negated := by
  decide

/-- 其他法定原因已成立。认定记录不明时尚不能确认冲突，查到肯定认定才提示冲突。 -/
theorem contrary_record :
    let c : Causes := ⟨.negated, .undetermined, .negated, .established⟩
    (recognition.expected c .undetermined).excluded = .established ∧
    (recognition.expected c .undetermined).conflict = .undetermined ∧
    (recognition.expected c .established).conflict = .established := by
  decide

end CnLaw.Semantics.Social.WorkInjury.BenefitStages
