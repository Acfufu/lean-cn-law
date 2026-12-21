import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》第六至十一条：空间效力与刑事管辖权边界

2023 年修正、2024-03-01 施行的现行《中华人民共和国刑法》总则文本
（`cn_08_001`，`corpus/criminal_law_general.md`）第六条至第十一条：
属地管辖及其行为/结果一项在境内、我国船舶航空器内犯罪、我国公民在境外犯罪、
外国人在境外对我国国家或公民犯罪、国际条约罪行普遍管辖、经外国审判后仍可追究
以及外交特权与豁免人员通过外交途径解决。

本模块只核各条明列的管辖连接点、刑期门槛与除外条件，不判断个案中行为地、
结果地、国籍、身份、条约义务范围、犯罪地法律是否处罚、外国审判及刑罚执行情况、
外交豁免范围与具体行使裁量。金额不涉及；刑期门槛以整月表示（3 年 = 36 个月）。
本模块不认定立法漏洞；不确定事实保留为 `.undetermined`。
-/

namespace CnLaw.Semantics.CriminalSpatialJurisdiction

open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取成立的通用展开"]
private theorem either_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定成立的通用展开"]
private theorem not_established_iff (s : FactStatus) :
    s.not = .established ↔ s = .negated := by
  cases s <;> decide

@[legal_auxiliary "三值合取否定的通用展开"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取否定的通用展开"]
private theorem or_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取未定的通用展开"]
private theorem and_undetermined_iff (a b : FactStatus) :
    a.and b = .undetermined ↔
      (a = .undetermined ∧ b ≠ .negated) ∨
        (b = .undetermined ∧ a ≠ .negated) := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取被否定项吸收的通用展开"]
private theorem and_negated_right (a : FactStatus) :
    a.and .negated = .negated := by
  cases a <;> rfl

@[legal_auxiliary "三值布尔提升成立条件"]
private theorem ofBool_established_iff (b : Bool) :
    FactStatus.ofBool b = .established ↔ b = true := by
  cases b <;> decide

@[legal_auxiliary "列表中任一项否定则强三值合取为否定"]
private theorem all_negated_of_mem (xs : List FactStatus) {x : FactStatus}
    (hx : x ∈ xs) (h : x = .negated) : FactStatus.all xs = .negated := by
  induction xs with
  | nil => cases hx
  | cons y ys ih =>
      rw [FactStatus.all]
      cases y with
      | negated => rfl
      | established =>
          have htail : x ∈ ys := by
            rcases List.mem_cons.mp hx with hxy | hmem
            · rw [hxy] at h; contradiction
            · exact hmem
          rw [ih htail]
          rfl
      | undetermined =>
          have htail : x ∈ ys := by
            rcases List.mem_cons.mp hx with hxy | hmem
            · rw [hxy] at h; contradiction
            · exact hmem
          rw [ih htail]
          rfl

/-! ## 一、第六条：属地管辖、船舶航空器与行为/结果一项在境内 -/

/-- 第六条第三款：犯罪行为或者结果有一项发生在领域内，即认为在领域内犯罪。 -/
@[legal_model] def art6TerritorialNexus :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 6 "3"
       "犯罪的行为或者结果有一项发生在中华人民共和国领域内的，就认为是在中华人民共和国领域内犯罪。"
     methods := [.literal]
     conclusion := "犯罪行为发生在领域内，或者犯罪结果发生在领域内，任一项成立即认为是在中华人民共和国领域内犯罪。"
     scopeNote := "只核第六条第三款的行为地/结果地连接点；行为地、结果地的具体认定及跨界网络犯罪等事实问题由外部核定。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 6 "1"
         "凡在中华人民共和国领域内犯罪的，除法律有特别规定的以外，都适用本法。",
         .relatedProvision, "第六条第一款规定领域内犯罪的适用，第三款界定“领域内犯罪”。"⟩]
     externalFacts := ["犯罪行为是否发生在领域内，犯罪结果是否发生在领域内，以及领域范围。"] },
   fun actHere resultHere => actHere.or resultHere⟩

theorem art6_territorial_nexus_iff (actHere resultHere : FactStatus) :
    art6TerritorialNexus.expected actHere resultHere = .established ↔
      actHere = .established ∨ resultHere = .established := by
  simp [art6TerritorialNexus, either_iff]

/-- 第六条第一、二款：领域内犯罪、我国船舶或航空器内犯罪，除法有特别规定外适用本法。 -/
@[legal_model] structure TerritorialFacts where
  actInTerritory : FactStatus
  resultInTerritory : FactStatus
  aboardPrcVesselOrAircraft : FactStatus
  /-- 法律有特别规定（如外交特权豁免、特别行政区制度等）；由外部核定，不自行归入。 -/
  specialStatutoryException : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art6Applicability :
    LegalModel (TerritorialFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 6 "1"
       "凡在中华人民共和国领域内犯罪的，除法律有特别规定的以外，都适用本法。"
     methods := [.literal, .systematic]
     conclusion := "领域内犯罪（行为或结果一项在领域内）或在我国船舶、航空器内犯罪的，除法有特别规定外，适用本法。"
     scopeNote := "将第六条第三款的“行为或结果一项”与第二款的船舶、航空器连接点合并为适用基础；“法律有特别规定”作为统一排除要件，其具体范围与法律冲突另核。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 6 "2"
         "凡在中华人民共和国船舶或者航空器内犯罪的，也适用本法。",
         .relatedProvision, "第六条第二款规定船舶、航空器内的适用。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 6 "3"
         "犯罪的行为或者结果有一项发生在中华人民共和国领域内的，就认为是在中华人民共和国领域内犯罪。",
         .relatedProvision, "第六条第三款规定行为或结果一项在境内即属领域内犯罪。"⟩]
     assumptions := ["“领域内”“船舶、航空器”的具体外延由外部事实判定；本模型不自行扩张到拟制领土等未在第六条明列的情形。"],
     externalFacts := ["行为地、结果地、是否在我国船舶或航空器内、是否存在法律特别规定。"] },
   fun f =>
     let territorial := f.actInTerritory.or f.resultInTerritory
     let ground := territorial.or f.aboardPrcVesselOrAircraft
     ground.and f.specialStatutoryException.not⟩

theorem art6_applicability_iff (f : TerritorialFacts) :
    art6Applicability.expected f = .established ↔
      (f.actInTerritory = .established ∨ f.resultInTerritory = .established) ∧
        f.specialStatutoryException = .negated ∨
      (f.aboardPrcVesselOrAircraft = .established ∧
        f.specialStatutoryException = .negated) := by
  unfold art6Applicability
  simp only [FactStatus.and_eq_established_iff, either_iff, not_established_iff]
  constructor
  · intro h
    rcases h with ⟨hground, hexc⟩
    rcases hground with hterr | hvessel
    · exact Or.inl ⟨hterr, hexc⟩
    · exact Or.inr ⟨hvessel, hexc⟩
  · intro h
    rcases h with ⟨hterr, hexc⟩ | ⟨hvessel, hexc⟩
    · exact ⟨Or.inl hterr, hexc⟩
    · exact ⟨Or.inr hvessel, hexc⟩

theorem art6_special_exception_blocks (f : TerritorialFacts)
    (h : f.specialStatutoryException = .established) :
    art6Applicability.expected f = .negated := by
  unfold art6Applicability
  dsimp only
  simp [h, FactStatus.not, and_negated_right]

theorem art6_edges :
    art6Applicability.expected ⟨.established, .negated, .negated, .negated⟩ = .established ∧
    art6Applicability.expected ⟨.negated, .established, .negated, .negated⟩ = .established ∧
    art6Applicability.expected ⟨.negated, .negated, .established, .negated⟩ = .established ∧
    art6Applicability.expected ⟨.negated, .negated, .negated, .negated⟩ = .negated ∧
    art6Applicability.expected ⟨.established, .negated, .negated, .established⟩ = .negated := by
  decide

/-! ## 二、第七条：中华人民共和国公民在境外犯罪 -/

@[legal_model] structure CitizenAbroadFacts where
  prcCitizen : FactStatus
  abroad : FactStatus
  offenseDefinedInCode : FactStatus
  /-- 按刑法规定的最高刑折算为有期徒刑月数；无期徒刑、死刑或非自由刑以大于 36 的上限或外部标记表示。 -/
  maxPenaltyMonths : Nat
  /-- 中华人民共和国国家工作人员或者军人。 -/
  stateFunctionaryOrMilitary : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art7Applicability :
    LegalModel (CitizenAbroadFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 7 "1"
       "中华人民共和国公民在中华人民共和国领域外犯本法规定之罪的，适用本法，但是按本法规定的最高刑为三年以下有期徒刑的，可以不予追究。"
     methods := [.literal]
     conclusion := "中华人民共和国公民在领域外犯本法规定之罪的，适用本法；最高刑为三年以下有期徒刑的，可以不予追究，但国家工作人员和军人除外。"
     scopeNote := "适用本法与“可以不予追究”的裁量分开记录：即使最高刑为三年以下有期徒刑，适用本法的前提仍成立，只是产生可能不予追究的裁量。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 7 "2"
         "中华人民共和国国家工作人员和军人在中华人民共和国领域外犯本法规定之罪的，适用本法。",
         .relatedProvision, "第七条第二款对国家工作人员和军人另作规定，排除第一款后段的可以不予追究。"⟩]
     assumptions := ["maxPenaltyMonths 为按刑法规定折算的有期徒刑月数；无期徒刑、死刑或无法折算的情形不在“三年以下”判断中，须另行处理。"],
     externalFacts := ["行为人是否中华人民共和国公民、是否在领域外犯罪、是否属于本法规定之罪、法定最高刑、是否国家工作人员或军人。"] },
   fun f =>
     FactStatus.all [f.prcCitizen, f.abroad, f.offenseDefinedInCode]⟩

@[legal_model] def art7MayDeclineProsecution :
    LegalModel (CitizenAbroadFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 7 "1"
       "中华人民共和国公民在中华人民共和国领域外犯本法规定之罪的，适用本法，但是按本法规定的最高刑为三年以下有期徒刑的，可以不予追究。"
     methods := [.literal]
     conclusion := "适用第七条第一款且法定最高刑为三年以下有期徒刑、又不属于国家工作人员或军人的，可以不予追究；最高刑恰好三年（36 个月）仍在“三年以下”范围内。"
     scopeNote := "“可以不予追究”是裁量许可而非必须不追究；国家工作人员、军人依第七条第二款仍适用本法，且不适用该但书。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 7 "2"
         "中华人民共和国国家工作人员和军人在中华人民共和国领域外犯本法规定之罪的，适用本法。",
         .relatedProvision, "国家工作人员和军人不适用第七条第一款后段的可以不予追究。"⟩]
     assumptions := ["maxPenaltyMonths 为有期徒刑最高刑的月数；36 个月以内含 36 个月。"],
     externalFacts := ["是否中华人民共和国公民、是否在领域外犯罪、是否为刑法规定之罪、法定最高刑月数、是否国家工作人员或军人。"] },
   fun f =>
     let applies := FactStatus.all [f.prcCitizen, f.abroad, f.offenseDefinedInCode]
     let atMostThree := FactStatus.ofBool (decide (f.maxPenaltyMonths ≤ 36))
     applies.and (atMostThree.and f.stateFunctionaryOrMilitary.not)⟩

theorem art7_applicability_iff (f : CitizenAbroadFacts) :
    art7Applicability.expected f = .established ↔
      f.prcCitizen = .established ∧ f.abroad = .established ∧
        f.offenseDefinedInCode = .established := by
  simp [art7Applicability, FactStatus.all_eq_established_iff]

theorem art7_may_decline_iff (f : CitizenAbroadFacts) :
    art7MayDeclineProsecution.expected f = .established ↔
      f.prcCitizen = .established ∧ f.abroad = .established ∧
        f.offenseDefinedInCode = .established ∧ f.maxPenaltyMonths ≤ 36 ∧
        f.stateFunctionaryOrMilitary = .negated := by
  unfold art7MayDeclineProsecution
  simp only [FactStatus.all_eq_established_iff, FactStatus.and_eq_established_iff,
    not_established_iff, ofBool_established_iff, decide_eq_true_eq,
    List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq]
  grind

/-- 国家工作人员或军人即使法定最高刑为三年以下，也不产生第七条第一款的可以不予追究。 -/
theorem art7_state_official_blocks_decline (m : Nat) :
    art7MayDeclineProsecution.expected
      ⟨.established, .established, .established, m, .established⟩ = .negated := by
  unfold art7MayDeclineProsecution
  dsimp only
  simp [FactStatus.not, and_negated_right]

theorem art7_penalty_boundaries :
    art7MayDeclineProsecution.expected
      ⟨.established, .established, .established, 36, .negated⟩ = .established ∧
    art7MayDeclineProsecution.expected
      ⟨.established, .established, .established, 37, .negated⟩ = .negated := by
  decide

/-! ## 三、第八条：外国人在境外对我国国家或者公民犯罪 -/

@[legal_model] structure ForeignerAbroadFacts where
  foreignNational : FactStatus
  abroad : FactStatus
  againstPrcStateOrCitizen : FactStatus
  /-- 按刑法规定的最低刑折算为有期徒刑月数；三年以上含 36 个月。 -/
  minimumPenaltyMonths : Nat
  /-- 按照犯罪地法律应受处罚（其否定即“不受处罚”的除外情形）。 -/
  punishableUnderLocalLaw : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art8MayApply :
    LegalModel (ForeignerAbroadFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 8 "1"
       "外国人在中华人民共和国领域外对中华人民共和国国家或者公民犯罪，而按本法规定的最低刑为三年以上有期徒刑的，可以适用本法，但是按照犯罪地的法律不受处罚的除外。"
     methods := [.literal]
     conclusion := "外国人在领域外对我国国家或者公民犯罪，按本法规定最低刑为三年以上有期徒刑且按犯罪地法律应受处罚的，可以适用本法；犯罪地法律不受处罚的，不适用本条。"
     scopeNote := "“可以适用”是裁量许可，不表示必须行使管辖；犯罪地法律是否处罚、最低刑与外国人身份由外部核定。"
     assumptions := ["minimumPenaltyMonths 为有期徒刑最低刑月数；三年以上含 36 个月。"],
     externalFacts := ["是否外国人、是否在领域外犯罪、是否针对中华人民共和国国家或者公民、法定最低刑月数、犯罪地法律是否处罚。"] },
   fun f =>
     let threshold := FactStatus.ofBool (decide (36 ≤ f.minimumPenaltyMonths))
     FactStatus.all [f.foreignNational, f.abroad, f.againstPrcStateOrCitizen,
       threshold, f.punishableUnderLocalLaw]⟩

theorem art8_may_apply_iff (f : ForeignerAbroadFacts) :
    art8MayApply.expected f = .established ↔
      f.foreignNational = .established ∧ f.abroad = .established ∧
        f.againstPrcStateOrCitizen = .established ∧
        (36 ≤ f.minimumPenaltyMonths) ∧ f.punishableUnderLocalLaw = .established := by
  unfold art8MayApply
  simp only [FactStatus.all_eq_established_iff, ofBool_established_iff,
    decide_eq_true_eq, List.mem_cons, List.mem_nil_iff,
    or_false, forall_eq_or_imp, forall_eq]

theorem art8_local_law_exception (f : ForeignerAbroadFacts)
    (h : f.punishableUnderLocalLaw = .negated) :
    art8MayApply.expected f = .negated := by
  have hmem : f.punishableUnderLocalLaw ∈
      [f.foreignNational, f.abroad, f.againstPrcStateOrCitizen,
        FactStatus.ofBool (decide (36 ≤ f.minimumPenaltyMonths)),
        f.punishableUnderLocalLaw] := by simp
  unfold art8MayApply
  exact (by simpa using all_negated_of_mem _ hmem h : FactStatus.all
    [f.foreignNational, f.abroad, f.againstPrcStateOrCitizen,
      FactStatus.ofBool (decide (36 ≤ f.minimumPenaltyMonths)),
      f.punishableUnderLocalLaw] = .negated)

theorem art8_penalty_boundaries :
    art8MayApply.expected
      ⟨.established, .established, .established, 36, .established⟩ = .established ∧
    art8MayApply.expected
      ⟨.established, .established, .established, 35, .established⟩ = .negated := by
  decide

/-! ## 四、第九条：国际条约罪行的普遍管辖 -/

@[legal_model] structure TreatyJurisdictionFacts where
  partyToTreaty : FactStatus
  crimeCoveredByTreaty : FactStatus
  withinAssumedTreatyObligations : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art9MayExercise :
    LegalModel (TreatyJurisdictionFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 9 "1"
       "对于中华人民共和国缔结或者参加的国际条约所规定的罪行，中华人民共和国在所承担条约义务的范围内行使刑事管辖权的，适用本法。"
     methods := [.literal]
     conclusion := "对于我国缔结或者参加的国际条约规定的罪行，在所承担条约义务范围内行使刑事管辖权的，适用本法；三项条件须同时成立。"
     scopeNote := "只核条约缔约国/参加国、条约罪行与所承担义务范围三项法定连接点；具体条约保留、罪行范围与义务内容由外部核定。"
     externalFacts := ["我国是否缔结或参加相关国际条约、行为是否属条约规定罪行、是否在所承担条约义务范围内。"] },
   fun f => FactStatus.all [f.partyToTreaty, f.crimeCoveredByTreaty, f.withinAssumedTreatyObligations]⟩

theorem art9_may_exercise_iff (f : TreatyJurisdictionFacts) :
    art9MayExercise.expected f = .established ↔
      f.partyToTreaty = .established ∧ f.crimeCoveredByTreaty = .established ∧
        f.withinAssumedTreatyObligations = .established := by
  simp [art9MayExercise, FactStatus.all_eq_established_iff]

theorem art9_edges :
    art9MayExercise.expected ⟨.established, .established, .established⟩ = .established ∧
    art9MayExercise.expected ⟨.established, .established, .negated⟩ = .negated ∧
    art9MayExercise.expected ⟨.negated, .established, .established⟩ = .negated := by
  decide

/-! ## 五、第十条：经外国审判后仍可追究与已受外国刑罚的从宽许可 -/

@[legal_model] structure ForeignTrialFacts where
  /-- 依照本法应当负刑事责任。 -/
  liableUnderThisLaw : FactStatus
  /-- 虽经外国审判（该事实不阻止本法追究，仅作记录）。 -/
  foreignTrialCompleted : FactStatus
  /-- 在外国已经受过刑罚处罚。 -/
  foreignPunishmentServed : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art10Pursuit :
    LegalModel (ForeignTrialFacts → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 10 "1"
       "凡在中华人民共和国领域外犯罪，依照本法应当负刑事责任的，虽然经过外国审判，仍然可以依照本法追究，但是在外国已经受过刑罚处罚的，可以免除或者减轻处罚。"
     methods := [.literal]
     conclusion := "领域外犯罪依照本法应当负刑事责任的，经过外国审判不妨碍依照本法追究；在外国已经受过刑罚处罚的，可以免除或者减轻处罚。"
     scopeNote := "只核第十条的外国审判不阻却追究与已受外国刑罚的从宽许可；外国判决的承认执行、一事不再理、实际刑罚折抵及是否追究的裁量另核。"
     externalFacts := ["是否在领域外犯罪、是否依照本法应当负刑事责任、是否经过外国审判、是否在外国已经受过刑罚处罚。"] },
   fun f =>
     let pursue := f.liableUnderThisLaw
     let leniency := f.liableUnderThisLaw.and f.foreignPunishmentServed
     (pursue, leniency, leniency)⟩

theorem art10_pursuit_iff (f : ForeignTrialFacts) :
    ((art10Pursuit.expected f).1 = .established ↔ f.liableUnderThisLaw = .established) ∧
    ((art10Pursuit.expected f).2.1 = .established ↔
      f.liableUnderThisLaw = .established ∧ f.foreignPunishmentServed = .established) ∧
    ((art10Pursuit.expected f).2.2 = .established ↔
      f.liableUnderThisLaw = .established ∧ f.foreignPunishmentServed = .established) := by
  unfold art10Pursuit
  simp [FactStatus.and_eq_established_iff]

/-- 外国审判事实本身不改变第十条的追究与从宽输出：无论是否经过外国审判，结论一致。 -/
theorem art10_foreign_trial_does_not_bar (f : ForeignTrialFacts) (trial : FactStatus) :
    art10Pursuit.expected { f with foreignTrialCompleted := trial } =
      art10Pursuit.expected f := rfl

/-- 第十条各分量完整三值等式：追究位精确等于应负刑责，两个从宽位精确等于应负刑责与已受外国刑罚的合取。 -/
theorem art10_components_exact (f : ForeignTrialFacts) :
    (art10Pursuit.expected f).1 = f.liableUnderThisLaw ∧
    (art10Pursuit.expected f).2.1 =
      f.liableUnderThisLaw.and f.foreignPunishmentServed ∧
    (art10Pursuit.expected f).2.2 =
      f.liableUnderThisLaw.and f.foreignPunishmentServed := by
  simp [art10Pursuit]

/-- 两个从宽许可在所有输入下相等，且其否定条件为应负刑责被否定或已受外国刑罚被否定。 -/
theorem art10_leniency_exact_and_negated (f : ForeignTrialFacts) :
    (art10Pursuit.expected f).2.1 = (art10Pursuit.expected f).2.2 ∧
    ((art10Pursuit.expected f).2.1 = .negated ↔
      f.liableUnderThisLaw = .negated ∨ f.foreignPunishmentServed = .negated) ∧
    ((art10Pursuit.expected f).2.2 = .negated ↔
      f.liableUnderThisLaw = .negated ∨ f.foreignPunishmentServed = .negated) := by
  simp [art10Pursuit, and_negated_iff]

theorem art10_leniency_undetermined_iff (f : ForeignTrialFacts) :
    ((art10Pursuit.expected f).2.1 = .undetermined ↔
      (f.liableUnderThisLaw = .undetermined ∧
          f.foreignPunishmentServed ≠ .negated) ∨
        (f.foreignPunishmentServed = .undetermined ∧
          f.liableUnderThisLaw ≠ .negated)) ∧
    ((art10Pursuit.expected f).2.2 = .undetermined ↔
      (f.liableUnderThisLaw = .undetermined ∧
          f.foreignPunishmentServed ≠ .negated) ∨
        (f.foreignPunishmentServed = .undetermined ∧
          f.liableUnderThisLaw ≠ .negated)) := by
  simp [art10Pursuit, and_undetermined_iff]

theorem art10_edges :
    (art10Pursuit.expected ⟨.established, .established, .negated⟩).1 = .established ∧
    (art10Pursuit.expected ⟨.established, .established, .established⟩).2.2 = .established ∧
    (art10Pursuit.expected ⟨.established, .negated, .negated⟩).2.1 = .negated ∧
    (art10Pursuit.expected ⟨.established, .negated, .undetermined⟩).1 = .established ∧
    (art10Pursuit.expected ⟨.established, .negated, .undetermined⟩).2.1 = .undetermined ∧
    (art10Pursuit.expected ⟨.established, .negated, .undetermined⟩).2.2 = .undetermined := by
  decide

/-! ## 六、第十一条：外交特权与豁免的外国人通过外交途径解决 -/

@[legal_model] structure DiplomaticFacts where
  foreignNational : FactStatus
  enjoysDiplomaticPrivilegesAndImmunities : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art11DiplomaticRoute :
    LegalModel (DiplomaticFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 11 "1"
       "享有外交特权和豁免权的外国人的刑事责任，通过外交途径解决。"
     methods := [.literal]
     conclusion := "外国人的刑事责任通过外交途径解决，须以该外国人享有外交特权和豁免权为前提；两项均成立时本条规定外交途径。"
     scopeNote := "只核第十一条外交途径的前提；外交特权与豁免的具体人员范围、豁免程度及与第六条法律特别规定的具体关系由外部核定，不自行扩张。"
     externalFacts := ["是否为外国人、是否实际享有外交特权和豁免权以及具体豁免范围。"] },
   fun f => f.foreignNational.and f.enjoysDiplomaticPrivilegesAndImmunities⟩

theorem art11_diplomatic_route_iff (f : DiplomaticFacts) :
    art11DiplomaticRoute.expected f = .established ↔
      f.foreignNational = .established ∧
        f.enjoysDiplomaticPrivilegesAndImmunities = .established := by
  simp [art11DiplomaticRoute, FactStatus.and_eq_established_iff]

theorem art11_edges :
    art11DiplomaticRoute.expected ⟨.established, .established⟩ = .established ∧
    art11DiplomaticRoute.expected ⟨.negated, .established⟩ = .negated ∧
    art11DiplomaticRoute.expected ⟨.established, .negated⟩ = .negated := by
  decide

-- 逐模型核对主法源条号、款号及主要辅助来源，防止条文错位。
example :
    [(art6TerritorialNexus.reading.source.provision.article.base,
        art6TerritorialNexus.reading.source.provision.paragraph),
      (art6Applicability.reading.source.provision.article.base,
        art6Applicability.reading.source.provision.paragraph),
      (art7Applicability.reading.source.provision.article.base,
        art7Applicability.reading.source.provision.paragraph),
      (art7MayDeclineProsecution.reading.source.provision.article.base,
        art7MayDeclineProsecution.reading.source.provision.paragraph),
      (art8MayApply.reading.source.provision.article.base,
        art8MayApply.reading.source.provision.paragraph),
      (art9MayExercise.reading.source.provision.article.base,
        art9MayExercise.reading.source.provision.paragraph),
      (art10Pursuit.reading.source.provision.article.base,
        art10Pursuit.reading.source.provision.paragraph),
      (art11DiplomaticRoute.reading.source.provision.article.base,
        art11DiplomaticRoute.reading.source.provision.paragraph)].map (fun p => (p.1, p.2)) =
      [(6, "3"), (6, "1"), (7, "1"), (7, "1"), (8, "1"), (9, "1"), (10, "1"),
       (11, "1")] := rfl

example :
    [art6TerritorialNexus.reading, art6Applicability.reading,
      art7Applicability.reading, art7MayDeclineProsecution.reading,
      art8MayApply.reading, art9MayExercise.reading, art10Pursuit.reading,
      art11DiplomaticRoute.reading].map
        (fun r => r.supporting.map
          (fun s => (s.source.provision.article.base, s.source.provision.paragraph))) =
      [[(6, "1")], [(6, "2"), (6, "3")], [(7, "2")], [(7, "2")], [], [], [], []] := rfl

end CnLaw.Semantics.CriminalSpatialJurisdiction
