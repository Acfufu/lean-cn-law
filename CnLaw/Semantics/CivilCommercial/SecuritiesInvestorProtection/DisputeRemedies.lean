import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》投资者保护与争议救济
2019-12-28 修订公布，2020-03-01 施行。
https://www.csrc.gov.cn/fujian/c105584/c1288028/content.shtml
第88、89、90条分别查拒售、举证与征集禁令，第92、94、95条查受托程序、调解与代表登记。
每次只查同一事项。主体或场景不符、未明或证据冲突均不作个案结论。
否定只表示所查条件不满足，不能推出全面免责。
-/

namespace CnLaw.Semantics.SecuritiesInvestorProtection.DisputeRemedies
open CnLaw CnLaw.Organization

/-- 仅在适用域已核实时投影三值结果。 -/
@[legal_auxiliary "通用三值结果的范围检查"] private def scopedResult
    (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 第88条第2款。两项事实分别核对拒绝和其他未按明示要求提供的情形。 -/
@[legal_model] def refusalDuties :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 88 "2"
       "投资者在购买证券或者接受服务时，应当按照证券公司明示的要求提供前款所列真实信息。拒绝提供或者未按照要求提供信息的，证券公司应当告知其后果，并按照规定拒绝向其销售证券、提供服务。"
     methods := [.literal]
     conclusion := "任一路成立即共同触发告知后果和按规定拒售或拒绝服务的义务。"
     scopeNote := "只查共同触发，不评判两项履行或赔偿。"
     externalFacts := ["证券公司与投资者的购买或服务场景、明示要求及投资者的回应。"] },
   fun scope refused deficient => scopedResult scope (refused.or deficient)⟩

theorem securities_refusal_status (s r d : FactStatus) :
    refusalDuties.expected s r d =
      if s ≠ .established then .undetermined
      else if r = .established ∨ d = .established then .established
      else if r = .negated ∧ d = .negated then .negated else .undetermined := by
  cases s <;> cases r <;> cases d <;> decide

/-- 第89条第2款。首项是举证义务，次项是不能证明所触发的相应赔偿。
证明状态为否表示已认定不能证明该部分，尚在举证不作此认定。 -/
@[legal_model] def disputeProof :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 89 "2"
       "普通投资者与证券公司发生纠纷的，证券公司应当证明其行为符合法律、行政法规以及国务院证券监督管理机构的规定，不存在误导、欺诈等情形。证券公司不能证明的，应当承担相应的赔偿责任。"
     methods := [.literal]
     conclusion := "合规与不存在误导、欺诈等情形均须证明，任一确定不能证明即命中赔偿条款。"
     scopeNote := "普通投资者与证券公司纠纷。只查本款依据，不定损失数额。"
     externalFacts := ["纠纷双方身份、纠纷存在及两组证明事项的认定结果。"] },
   fun dispute compliance absence =>
     (scopedResult dispute .established, scopedResult dispute (compliance.and absence).not)⟩

theorem securities_proof_burden (s c a : FactStatus) :
    (disputeProof.expected s c a).1 =
      if s = .established then .established else .undetermined := by
  cases s <;> rfl

theorem securities_proof_failure (s c a : FactStatus) :
    (disputeProof.expected s c a).2 =
      if s ≠ .established then .undetermined
      else if c = .negated ∨ a = .negated then .established
      else if c = .established ∧ a = .established then .negated else .undetermined := by
  cases s <;> cases c <;> cases a <;> decide

/-- 第90条第3款的对价形式。 -/
@[legal_model, legal_non_action] inductive Consideration where
  | direct | disguised
  deriving DecidableEq

@[legal_model] def paymentForms : LegalModel (List Consideration) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 90 "3"
       "以有偿或者变相有偿的方式"
     methods := [.literal]
     conclusion := "直接有偿、变相有偿均在列。"
     scopeNote := "仅公开征集股东权利。" },
   [.direct, .disguised]⟩

@[legal_model] def paymentTerms : LegalModel.EnumerationMapping paymentForms :=
  { entries := [("有偿", [.direct]), ("变相有偿", [.disguised])] }

@[legal_model] def paidSolicitation :
    LegalModel (FactStatus → (Consideration → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 90 "3"
       "禁止以有偿或者变相有偿的方式公开征集股东权利。"
     methods := [.literal]
     conclusion := "任一有偿形式即触及禁令，无须另有损失。"
     scopeNote := "只查禁令，不裁判赔偿。"
     externalFacts := ["公开征集股东权利的事实和各类对价的认定。"] },
   fun solicitation paid => scopedResult solicitation
     (FactStatus.all (paymentForms.expected.map fun k => (paid k).not)).not⟩

theorem securities_solicitation_status (s : FactStatus) (p : Consideration → FactStatus) :
    paidSolicitation.expected s p =
      if s ≠ .established then .undetermined
      else if p .direct = .established ∨ p .disguised = .established then .established
      else if p .direct = .negated ∧ p .disguised = .negated then .negated
      else .undetermined := by
  change scopedResult s ((p .direct).not.and ((p .disguised).not.and .established)).not = _
  cases s <;> cases p .direct <;> cases p .disguised <;> decide

/-- 第92条第3款。委托覆盖的持有人范围。 -/
@[legal_model, legal_non_action] inductive Mandate where
  | allHolders | someHolders
  deriving DecidableEq

@[legal_model] def mandates : LegalModel (List Mandate) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 92 "3"
       "全部或者部分债券持有人的委托"
     methods := [.literal]
     conclusion := "允许部分持有人委托。"
     scopeNote := "仅债券受托管理人的受托范围。" },
   [.allHolders, .someHolders]⟩

@[legal_model] def mandateTerms : LegalModel.EnumerationMapping mandates :=
  { entries := [("全部", [.allHolders]), ("部分", [.someHolders])] }

/-- 先查可否接受委托，再查据此以自己名义代表委托人进行程序的条件。
按所查委托范围逐次输入，避免把部分委托扩大为代表全体。 -/
@[legal_model] def trusteeProceedings :
    LegalModel (FactStatus → FactStatus → Mandate → (Mandate → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 92 "3"
       "债券发行人未能按期兑付债券本息的，债券受托管理人可以接受全部或者部分债券持有人的委托，以自己名义代表债券持有人提起、参加民事诉讼或者清算程序。"
     methods := [.literal]
     conclusion := "逾期未兑付即可接受相应范围的委托，据此代表持有人还需已接受该委托。"
     scopeNote := "提起或参加民事诉讼或清算程序的共同条件，不判断受理。"
     externalFacts := ["受托管理人身份、本息未按期兑付及所查范围委托的接受情况。"] },
   fun trustee defaulted group accepted =>
     let eligible := defaulted.and (.ofBool (mandates.expected.contains group))
     (scopedResult trustee eligible, scopedResult trustee (eligible.and (accepted group)))⟩

theorem securities_trustee_acceptance (s d : FactStatus) (a : Mandate → FactStatus) (g : Mandate) :
    (trusteeProceedings.expected s d g a).1 =
      if s = .established then d else .undetermined := by
  cases s <;> cases d <;> cases g <;> rfl

theorem securities_trustee_representation (s d : FactStatus) (a : Mandate → FactStatus) (g : Mandate) :
    (trusteeProceedings.expected s d g a).2 =
      if s ≠ .established then .undetermined
      else if d = .negated ∨ a g = .negated then .negated
      else if d = .established ∧ a g = .established then .established else .undetermined := by
  change scopedResult s ((d.and (.ofBool (mandates.expected.contains g))).and (a g)) = _
  cases a g <;> cases s <;> cases d <;> cases g <;> decide

theorem securities_partial_mandate_pending (g : Mandate) :
    trusteeProceedings.expected .established .established g (fun _ => .undetermined) =
      (.established, .undetermined) := by
  cases g <;> rfl

/-- 第94条第1款后句。与第89条共用普通投资者和证券公司发生纠纷的事实。 -/
@[legal_model] def mediationBar :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 94 "1"
       "普通投资者与证券公司发生证券业务纠纷，普通投资者提出调解请求的，证券公司不得拒绝。"
     methods := [.literal]
     conclusion := "本句不得拒绝的义务还要求证券业务性质及普通投资者提出请求。"
     scopeNote := "仅查不得拒绝，不推断调解成立。"
     externalFacts := ["普通投资者与证券公司纠纷、是否涉证券业务、普通投资者是否提出调解请求。"] },
   fun dispute business request => scopedResult dispute (business.and request)⟩

theorem securities_mediation_status (s b r : FactStatus) :
    mediationBar.expected s b r =
      if s ≠ .established then .undetermined
      else if b = .established ∧ r = .established then .established
      else if b = .negated ∨ r = .negated then .negated else .undetermined := by
  cases s <;> cases b <;> cases r <;> decide

/-- 已发生证券业务纠纷时，即使尚无调解请求，仍有举证义务。 -/
theorem securities_proof_without_request (c a : FactStatus) :
    (disputeProof.expected .established c a).1 = .established ∧
    mediationBar.expected .established .established .negated = .negated ∧
    mediationBar.expected .established .established .established = .established := by
  exact ⟨rfl, rfl, rfl⟩

/-- 第95条第3款。人数取首次参加时经核实的有效委托人数，缺值与零分开。
首项只查人数，次项查所涉机构能否据此代表，末项查本款代登记条件。 -/
@[legal_model] def specialRepresentation :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 95 "3"
       "投资者保护机构受五十名以上投资者委托，可以作为代表人参加诉讼，并为经证券登记结算机构确认的权利人依照前款规定向人民法院登记，但投资者明确表示不愿意参加该诉讼的除外。"
     methods := [.literal]
     conclusion := "以上含本数。个人明确退出排除该人的代登记，不据此否定机构最初达到人数门槛。"
     scopeNote := "限首次参加与个别代登记条件，不重算诉中资格或判决效力。"
     externalFacts := ["投资者保护机构身份及适用程序、有效授权去重人数、证券登记结算机构确认、有效退出表示。"] },
   fun scope count confirmed optedOut =>
     let threshold := match count with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (50 ≤ n))
     (threshold, scopedResult scope threshold,
       scopedResult scope ((threshold.and confirmed).and optedOut.not))⟩

theorem securities_initial_threshold (s c o : FactStatus) (n : Nat) :
    (specialRepresentation.expected s (some n) c o).1 =
      if n < 50 then .negated else .established := by
  change FactStatus.ofBool (decide (50 ≤ n)) = _
  split
  · rename_i h
    simp [Nat.not_le.mpr h, FactStatus.ofBool]
  · rename_i h
    simp [Nat.le_of_not_lt h, FactStatus.ofBool]

theorem securities_initial_authority (s c o : FactStatus) (n : Nat) :
    (specialRepresentation.expected s (some n) c o).2.1 =
      if s ≠ .established then .undetermined
      else if n < 50 then .negated else .established := by
  change scopedResult s (specialRepresentation.expected s (some n) c o).1 = _
  rw [securities_initial_threshold]
  cases s <;> simp [scopedResult]

theorem securities_fifty_boundary (c o : FactStatus) :
    (specialRepresentation.expected .established (some 49) c o).2.1 = .negated ∧
    (specialRepresentation.expected .established (some 50) c o).2.1 = .established ∧
    (specialRepresentation.expected .established (some 51) c o).2.1 = .established := by
  exact ⟨rfl, rfl, rfl⟩

theorem securities_registration_status (s c o : FactStatus) (n : Nat) :
    (specialRepresentation.expected s (some n) c o).2.2 =
      if s ≠ .established then .undetermined
      else if n < 50 ∨ c = .negated ∨ o = .established then .negated
      else if c = .established ∧ o = .negated then .established else .undetermined := by
  change scopedResult s (((specialRepresentation.expected s (some n) c o).1.and c).and o.not) = _
  rw [securities_initial_threshold]
  by_cases h : n < 50 <;> simp only [h, ite_true, ite_false, true_or, false_or] <;>
    cases s <;> cases c <;> cases o <;> decide

theorem securities_missing_count (s c o : FactStatus) :
    specialRepresentation.expected s none c o =
      (.undetermined, .undetermined,
       if s = .established ∧ (c = .negated ∨ o = .established)
       then .negated else .undetermined) := by
  cases s <;> cases c <;> cases o <;> decide

/-- 满足人数、权利人已确认，退出与否仅改变代登记。 -/
theorem securities_individual_exit (n : Nat) (h : 50 ≤ n) :
    specialRepresentation.expected .established (some n) .established .established =
      (.established, .established, .negated) ∧
    specialRepresentation.expected .established (some n) .established .negated =
      (.established, .established, .established) := by
  simp [specialRepresentation, h, FactStatus.ofBool]
  <;> decide

example : refusalDuties.expected .established .undetermined .established = .established := rfl
example : disputeProof.expected .established .established .undetermined =
    (.established, .undetermined) := rfl
example : paidSolicitation.expected .established
    (fun k => if k = .disguised then .established else .negated) = .established := rfl
example : trusteeProceedings.expected .established .established .someHolders
    (fun g => if g = .someHolders then .established else .negated) =
      (.established, .established) := rfl
example : specialRepresentation.expected .established (some 50) .established .undetermined =
    (.established, .established, .undetermined) := rfl

-- 按法条顺序核对主引与全部辅引。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [refusalDuties.reading, disputeProof.reading, paymentForms.reading, paidSolicitation.reading,
     mandates.reading, trusteeProceedings.reading, mediationBar.reading,
     specialRepresentation.reading].map positions =
      [[(88,"2")], [(89,"2")], [(90,"3")], [(90,"3")], [(92,"3")], [(92,"3")],
       [(94,"1")], [(95,"3")]] := rfl

end CnLaw.Semantics.SecuritiesInvestorProtection.DisputeRemedies
