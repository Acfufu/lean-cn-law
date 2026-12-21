import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国民法典》第一百五十四至一百五十七条：恶意串通无效、无效的约束力与返还补偿责任

2020-05-28 通过、2021-01-01 施行的《中华人民共和国民法典》总则编
（`cn_03_001`，`corpus/civil_code_general.md`）第一百五十四至一百五十七条：
行为人与相对人恶意串通损害他人合法权益的民事法律行为无效；
无效或者被撤销的民事法律行为自始没有法律约束力；
部分无效不影响其他部分效力的，其他部分仍然有效；
无效、被撤销或者确定不发生效力后的返还、折价补偿、过错赔偿与法律另有规定优先。

本模块只核上述条文明列的无效事由、自始无约束力、部分无效与其他部分效力、返还/折价补偿/过错赔偿的前提；
恶意串通与损害事实、哪些部分无效及是否影响其他部分、财产能否返还/有无返还必要、
过错与损失、折价补偿数额及法律另有规定由外部事实或审理者核定。本模块不认定立法缺陷。
-/

namespace CnLaw.Semantics.CivilCommercial.InvalidConsequences

open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取成立的通用展开"]
private theorem either_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定成立的通用展开"]
private theorem not_established_iff (s : FactStatus) :
    s.not = .established ↔ s = .negated := by
  cases s <;> decide

@[legal_auxiliary "三值否定为否定的通用展开"]
private theorem not_negated_iff (s : FactStatus) :
    s.not = .negated ↔ s = .established := by
  cases s <;> decide

@[legal_auxiliary "三值合取否定的通用展开"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-! ## 一、第一百五十四条：恶意串通损害他人合法权益无效 -/

@[legal_model] structure MaliciousCollusionFacts where
  /-- 行为人与相对人恶意串通。 -/
  maliciousCollusion : FactStatus
  /-- 损害他人合法权益。 -/
  harmsOthersLawfulRights : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art154MaliciousCollusion :
    LegalModel (MaliciousCollusionFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 154 "1"
       "行为人与相对人恶意串通，损害他人合法权益的民事法律行为无效。"
     methods := [.literal]
     conclusion := "行为人与相对人恶意串通并损害他人合法权益的，民事法律行为无效；两项须同时成立。"
     scopeNote := "只核第一百五十四条无效事由；恶意串通、他人合法权益及损害事实由外部核定。"
     externalFacts := ["行为人与相对人是否恶意串通，是否损害他人合法权益。"] },
   fun f => f.maliciousCollusion.and f.harmsOthersLawfulRights⟩

theorem art154_malicious_collusion_iff (f : MaliciousCollusionFacts) :
    art154MaliciousCollusion.expected f = .established ↔
      f.maliciousCollusion = .established ∧
        f.harmsOthersLawfulRights = .established := by
  simp [art154MaliciousCollusion, FactStatus.and_eq_established_iff]

theorem art154_malicious_collusion_exact (f : MaliciousCollusionFacts) :
    art154MaliciousCollusion.expected f =
      f.maliciousCollusion.and f.harmsOthersLawfulRights := rfl

theorem art154_malicious_collusion_negated_iff (f : MaliciousCollusionFacts) :
    art154MaliciousCollusion.expected f = .negated ↔
      f.maliciousCollusion = .negated ∨
        f.harmsOthersLawfulRights = .negated := by
  simp [art154MaliciousCollusion, and_negated_iff]

theorem art154_malicious_collusion_edges :
    art154MaliciousCollusion.expected ⟨.established, .established⟩ = .established ∧
    art154MaliciousCollusion.expected ⟨.established, .negated⟩ = .negated ∧
    art154MaliciousCollusion.expected ⟨.negated, .established⟩ = .negated := by
  decide

/-! ## 二、第一百五十五条：无效或者被撤销自始没有法律约束力 -/

@[legal_model] structure InvalidEffectFacts where
  /-- 民事法律行为无效、被撤销或者确定不发生效力。 -/
  invalidOrRevoked : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art155NoBindingForce :
    LegalModel (InvalidEffectFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 155 "1"
       "无效的或者被撤销的民事法律行为自始没有法律约束力。"
     methods := [.literal]
     conclusion := "无效或者被撤销的民事法律行为自始没有法律约束力；无效或被撤销成立即产生自始无约束力。"
     scopeNote := "只核第一百五十五条自始无约束力的法律效果；无效或被撤销的原因另由其他条文判断。"
     externalFacts := ["民事法律行为是否无效或者被撤销。"] },
   fun f => f.invalidOrRevoked⟩

theorem art155_no_binding_force_iff (f : InvalidEffectFacts) :
    art155NoBindingForce.expected f = .established ↔
      f.invalidOrRevoked = .established := by
  simp [art155NoBindingForce]

theorem art155_no_binding_force_exact (f : InvalidEffectFacts) :
    art155NoBindingForce.expected f = f.invalidOrRevoked := rfl

theorem art155_no_binding_force_negated_iff (f : InvalidEffectFacts) :
    art155NoBindingForce.expected f = .negated ↔
      f.invalidOrRevoked = .negated := by
  simp [art155NoBindingForce]

theorem art155_edges :
    art155NoBindingForce.expected ⟨.established⟩ = .established ∧
    art155NoBindingForce.expected ⟨.undetermined⟩ = .undetermined ∧
    art155NoBindingForce.expected ⟨.negated⟩ = .negated := by
  decide

/-! ## 三、第一百五十六条：部分无效不影响其他部分时其他部分仍有效 -/

@[legal_model] structure PartialInvalidFacts where
  /-- 民事法律行为部分无效。 -/
  partInvalid : FactStatus
  /-- 部分无效影响其他部分效力。 -/
  affectsOtherParts : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art156PartialInvalid :
    LegalModel (PartialInvalidFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 156 "1"
       "民事法律行为部分无效，不影响其他部分效力的，其他部分仍然有效。"
     methods := [.literal]
     conclusion := "部分无效且不影响其他部分效力的，其他部分仍然有效；部分无效影响其他部分时，本句不产生其他部分仍有效的结论。"
     scopeNote := "只核第一百五十六条其他部分是否仍有效；哪些部分无效、是否影响其他部分由外部事实或审理者核定。"
     externalFacts := ["民事法律行为是否部分无效，部分无效是否影响其他部分效力。"] },
   fun f => f.partInvalid.and f.affectsOtherParts.not⟩

theorem art156_partial_invalid_iff (f : PartialInvalidFacts) :
    art156PartialInvalid.expected f = .established ↔
      f.partInvalid = .established ∧ f.affectsOtherParts = .negated := by
  unfold art156PartialInvalid
  simp only [FactStatus.and_eq_established_iff, not_established_iff]

theorem art156_partial_invalid_exact (f : PartialInvalidFacts) :
    art156PartialInvalid.expected f =
      f.partInvalid.and f.affectsOtherParts.not := rfl

theorem art156_partial_invalid_negated_iff (f : PartialInvalidFacts) :
    art156PartialInvalid.expected f = .negated ↔
      f.partInvalid = .negated ∨ f.affectsOtherParts = .established := by
  simp [art156PartialInvalid, and_negated_iff, not_negated_iff]

theorem art156_edges :
    art156PartialInvalid.expected ⟨.established, .negated⟩ = .established ∧
    art156PartialInvalid.expected ⟨.established, .established⟩ = .negated ∧
    art156PartialInvalid.expected ⟨.negated, .negated⟩ = .negated ∧
    art156PartialInvalid.expected ⟨.established, .undetermined⟩ = .undetermined ∧
    art156PartialInvalid.expected ⟨.undetermined, .negated⟩ = .undetermined := by
  decide

/-! ## 四、第一百五十七条：返还、折价补偿、过错赔偿与法律另有规定 -/

@[legal_model] structure ConsequenceFacts where
  /-- 民事法律行为无效、被撤销或者确定不发生效力。 -/
  invalidOrRevoked : FactStatus
  /-- 行为人因该行为取得财产。 -/
  propertyObtained : FactStatus
  /-- 取得的财产能够返还且有必要返还。 -/
  canReturn : FactStatus
  /-- 有过错的一方。 -/
  hasFault : FactStatus
  /-- 对方由此所受到的损失（损失存在且由该行为造成）。 -/
  lossCausedByAct : FactStatus
  /-- 法律另有规定。 -/
  specialLawGoverns : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art157Consequences :
    LegalModel (ConsequenceFacts → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_001", "2021-01-01"⟩ 157 "1"
       "民事法律行为无效、被撤销或者确定不发生效力后，行为人因该行为取得的财产，应当予以返还；不能返还或者没有必要返还的，应当折价补偿。有过错的一方应当赔偿对方由此所受到的损失；各方都有过错的，应当各自承担相应的责任。法律另有规定的，依照其规定。"
     methods := [.literal]
     conclusion := "行为无效、被撤销或者确定不发生效力后，因该行为取得的财产应当返还；不能返还或者没有必要返还的，应当折价补偿；有过错的一方应当赔偿对方由此所受到的损失；法律另有规定的依照其规定。"
     scopeNote := "三个分量依次记录返还义务、折价补偿义务与过错赔偿责任；第三分量须同时具备过错与对方由此所受损失，不以仅有过错即认定赔偿责任；法律另有规定时一般规则不直接适用。财产能否返还、有无返还必要、过错、损失是否存在及是否由该行为造成、各方过错分担由外部核定。"
     externalFacts := ["行为是否无效、被撤销或确定不发生效力，是否因该行为取得财产，是否能够或有必要返还，是否存在过错，对方是否存在由此造成的损失，法律是否另有规定。"] },
   fun f =>
     let general := f.invalidOrRevoked.and f.specialLawGoverns.not
     let returnRequired := (general.and f.propertyObtained).and f.canReturn
     let compensateAtValue := (general.and f.propertyObtained).and f.canReturn.not
     let faultLiability := (general.and f.hasFault).and f.lossCausedByAct
     (returnRequired, compensateAtValue, faultLiability)⟩

theorem art157_consequences_exact (f : ConsequenceFacts) :
    art157Consequences.expected f =
      (((f.invalidOrRevoked.and f.specialLawGoverns.not).and
          f.propertyObtained).and f.canReturn,
        ((f.invalidOrRevoked.and f.specialLawGoverns.not).and
          f.propertyObtained).and f.canReturn.not,
        ((f.invalidOrRevoked.and f.specialLawGoverns.not).and
          f.hasFault).and f.lossCausedByAct) := rfl

theorem art157_consequences_iff (f : ConsequenceFacts) :
    ((art157Consequences.expected f).1 = .established ↔
      f.invalidOrRevoked = .established ∧ f.specialLawGoverns = .negated ∧
        f.propertyObtained = .established ∧ f.canReturn = .established) ∧
    ((art157Consequences.expected f).2.1 = .established ↔
      f.invalidOrRevoked = .established ∧ f.specialLawGoverns = .negated ∧
        f.propertyObtained = .established ∧ f.canReturn = .negated) ∧
    ((art157Consequences.expected f).2.2 = .established ↔
      f.invalidOrRevoked = .established ∧ f.specialLawGoverns = .negated ∧
        f.hasFault = .established ∧ f.lossCausedByAct = .established) := by
  unfold art157Consequences
  simp only [FactStatus.and_eq_established_iff, not_established_iff]
  grind

theorem art157_consequences_negated_iff (f : ConsequenceFacts) :
    ((art157Consequences.expected f).1 = .negated ↔
      f.invalidOrRevoked = .negated ∨ f.specialLawGoverns = .established ∨
        f.propertyObtained = .negated ∨ f.canReturn = .negated) ∧
    ((art157Consequences.expected f).2.1 = .negated ↔
      f.invalidOrRevoked = .negated ∨ f.specialLawGoverns = .established ∨
        f.propertyObtained = .negated ∨ f.canReturn = .established) ∧
    ((art157Consequences.expected f).2.2 = .negated ↔
      f.invalidOrRevoked = .negated ∨ f.specialLawGoverns = .established ∨
        f.hasFault = .negated ∨ f.lossCausedByAct = .negated) := by
  simp [art157Consequences, and_negated_iff, not_negated_iff, or_assoc]

theorem art157_edges :
    ((art157Consequences.expected
      ⟨.established, .established, .established, .established, .negated, .negated⟩).1 = .established) ∧
    ((art157Consequences.expected
      ⟨.established, .established, .negated, .established, .established, .negated⟩).2.1 = .established) ∧
    ((art157Consequences.expected
      ⟨.established, .established, .negated, .established, .established, .negated⟩).2.2 = .established) ∧
    ((art157Consequences.expected
      ⟨.established, .established, .established, .established, .negated, .established⟩).1 = .negated) := by
  simp [art157Consequences, FactStatus.and, FactStatus.not]

/-- 保持其余事实相同，仅改变“由此造成的损失”：有、无、待核三组对照。 -/
theorem art157_loss_edges :
    ((art157Consequences.expected
      ⟨.established, .established, .negated, .established, .established, .negated⟩).2.2 = .established) ∧
    ((art157Consequences.expected
      ⟨.established, .established, .negated, .established, .negated, .negated⟩).2.2 = .negated) ∧
    ((art157Consequences.expected
      ⟨.established, .established, .negated, .established, .undetermined, .negated⟩).2.2 = .undetermined) := by
  decide

-- 逐模型核对主法源条号、款号与主要辅助来源，防止条文错位。
example :
    [(art154MaliciousCollusion.reading.source.provision.article.base,
        art154MaliciousCollusion.reading.source.provision.paragraph),
      (art155NoBindingForce.reading.source.provision.article.base,
        art155NoBindingForce.reading.source.provision.paragraph),
      (art156PartialInvalid.reading.source.provision.article.base,
        art156PartialInvalid.reading.source.provision.paragraph),
      (art157Consequences.reading.source.provision.article.base,
        art157Consequences.reading.source.provision.paragraph)].map (fun p => (p.1, p.2)) =
      [(154, "1"), (155, "1"), (156, "1"), (157, "1")] := rfl

example :
    [art154MaliciousCollusion.reading, art155NoBindingForce.reading,
      art156PartialInvalid.reading, art157Consequences.reading].map
        (fun r => r.supporting.map
          (fun s => (s.source.provision.article.base, s.source.provision.paragraph))) =
      [[], [], [], []] := rfl

end CnLaw.Semantics.CivilCommercial.InvalidConsequences
