import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政诉讼法》诉讼参加人与代理
2017-07-01 施行版，第25条第2款、第27条、第28条首句、第29条第2款、
第30条、第31条第1款。按同一争议逐项查起诉、共同诉讼与推选、第三人上诉、
法定代理与委托人数。否定只针对该项根据，事实不清用三态表示。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html
-/

namespace CnLaw.Semantics.AdministrativeLitigation.PartyRepresentation
open CnLaw CnLaw.Organization

@[legal_auxiliary "消去三态合取的否定结果"]
private theorem andNo (x y : FactStatus) :
    x.and y = .negated ↔ x = .negated ∨ y = .negated := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "消去三态析取的肯定结果"]
private theorem orYes (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 就同一公民核对原有诉权、死亡事实与申请人的近亲属关系。 -/
@[legal_model] def kinSuit : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 25 "2"
       "有权提起诉讼的公民死亡，其近亲属可以提起诉讼。"
     methods := [.literal]
     conclusion := "原有起诉权、死亡和近亲属身份缺一不可。"
     scopeNote := "仅核近亲属据此起诉的资格，不判断申请人自身的独立诉权。"
     externalFacts := ["公民对本案的起诉权、死亡及近亲属关系。"] },
   fun standing death kin => (standing.and death).and kin⟩

theorem kin_suit_criteria (s d k : FactStatus) :
    (kinSuit.expected s d k = .established ↔
      s = .established ∧ d = .established ∧ k = .established) ∧
    (kinSuit.expected s d k = .negated ↔
      s = .negated ∨ d = .negated ∨ k = .negated) := by
  simp [kinSuit, FactStatus.and_eq_established_iff, andNo, and_assoc, or_assoc]

/-- 取人数较多一方的总人数，不合计双方。零人无法构成有效的两造记录。 -/
@[legal_model] def plurality : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 27 "1"
       "当事人一方或者双方为二人以上"
     methods := [.literal]
     conclusion := "任一方达到二人即满足人数条件，以上含本数。"
     scopeNote := "仅查人数，不推定行政行为的关系。"
     assumptions := ["人数缺失或最大值为零时未决。"]
     externalFacts := ["各方去重人数的最大值。"] },
   fun n => match n with
     | none | some 0 => .undetermined
     | some m => FactStatus.ofBool (2 ≤ m)⟩

theorem joinder_headcount (n : Option Nat) :
    (plurality.expected n = .established ↔ ∃ m, n = some m ∧ 2 ≤ m) ∧
    (plurality.expected n = .negated ↔ n = some 1) ∧
    (plurality.expected n = .undetermined ↔ n = none ∨ n = some 0) := by
  rcases n with _ | (_ | (_ | n)) <;> simp [plurality, FactStatus.ofBool]

/-- 同一行为本身足够满足事由项。同类、法院认可和当事人同意组成另一充分条件。 -/
@[legal_model] def jointCase :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 27 "1"
       "当事人一方或者双方为二人以上，因同一行政行为发生的行政案件，或者因同类行政行为发生的行政案件、人民法院认为可以合并审理并经当事人同意的，为共同诉讼。"
     methods := [.literal]
     conclusion := "人数条件共用，法院认可与当事人同意只限制同类合并路径。"
     scopeNote := "同类项核对另有同类行为的合并根据，不以同一项被否定为前提。"
     externalFacts := ["至少一方达到二人的状态、同一行为、同类事由、法院判断与当事人同意。"] },
   fun multiple same similar court consent =>
     multiple.and (same.or (similar.and (court.and consent)))⟩

theorem joinder_two_routes (n : Option Nat) (s t c a : FactStatus) :
    jointCase.expected (plurality.expected n) s t c a = .established ↔
      (∃ m, n = some m ∧ 2 ≤ m) ∧
      (s = .established ∨ t = .established ∧ c = .established ∧ a = .established) := by
  simp only [jointCase, FactStatus.and_eq_established_iff, orYes, (joinder_headcount n).1]

theorem joinder_blocked (n : Option Nat) (s t c a : FactStatus) :
    jointCase.expected (plurality.expected n) s t c a = .negated ↔
      n = some 1 ∨ s = .negated ∧ (t = .negated ∨ c = .negated ∨ a = .negated) := by
  simp only [jointCase, andNo, FactStatus.or_eq_negated_iff, (joinder_headcount n).2.1]

/-- 同时核对共同诉讼与推选。人数众多足以证明至少一方有二人，
但与双方各一人的记录相抵触时，不能据此决定推选资格。 -/
@[legal_model] def election :
    LegalModel (Option Nat → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 28 "1"
       "当事人一方人数众多的共同诉讼，可以由当事人推选代表人进行诉讼。"
     methods := [.literal, .systematic]
     supporting := [⟨jointCase.reading.source, .relatedProvision, "先核共同诉讼。"⟩]
     conclusion := "共同诉讼成立且该方人数众多时，可以推选。"
     scopeNote := "只判断推选根据，不判断是否已经选出或具体诉讼行为效力。"
     assumptions := ["双方人数最大值为零或与人数众多认定直接矛盾时，推选未决。"]
     externalFacts := ["共同诉讼所需事实和拟推选方人数众多的个案认定。"] },
   fun n same similar court consent many =>
     let multiple := plurality.expected n
     if n = some 0 ∨ (multiple = .negated ∧ many = .established) then .undetermined
     else (jointCase.expected (n.elim (multiple.or many) (fun _ => multiple)) same similar court consent).and many⟩

theorem representative_conflict (s t c a many : FactStatus) :
    election.expected (some 0) s t c a many = .undetermined ∧
    election.expected (some 1) s t c a .established = .undetermined := by
  simp [election, plurality, FactStatus.ofBool]

theorem representative_incomplete (s t c a many : FactStatus) :
    election.expected none s t c a many = (s.or (t.and (c.and a))).and many ∧
    election.expected (some 1) s t c a many =
      if many = .established then .undetermined else .negated := by
  cases many <;> simp [election, plurality, jointCase, FactStatus.ofBool] <;>
    cases (s.or (t.and (c.and a))) <;> decide

theorem representative_election_test (n : Nat) (h : 2 ≤ n) (s t c a many : FactStatus) :
    (election.expected (some n) s t c a many = .established ↔
      (s = .established ∨ t = .established ∧ c = .established ∧ a = .established) ∧
      many = .established) ∧
    (election.expected (some n) s t c a many = .negated ↔
      (s = .negated ∧ (t = .negated ∨ c = .negated ∨ a = .negated)) ∨ many = .negated) := by
  have hp := (joinder_headcount (some n)).1.mpr ⟨n, rfl, h⟩
  have hn : n ≠ 0 := by omega
  simp [election, hp, hn, jointCase, FactStatus.established_and,
    FactStatus.and_eq_established_iff, orYes, andNo, FactStatus.or_eq_negated_iff]

/-- 固定人数众多、法院同意合并，当事人拒绝时，两条路径对推选产生不同结果。 -/
theorem representative_consent_contrast (n : Nat) (h : 2 ≤ n) (t : FactStatus) :
    election.expected (some n) .established t .established .negated .established = .established ∧
    election.expected (some n) .negated .established .established .negated .established =
      .negated := by
  exact ⟨(representative_election_test n h ..).1.mpr ⟨.inl rfl, rfl⟩,
    (representative_election_test n h ..).2.mpr (.inl ⟨rfl, .inr (.inr rfl)⟩)⟩

/-- 先给出判决的影响，再对已核实的第三人给出上诉根据。 -/
@[legal_model] def thirdAppeal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 29 "2"
       "人民法院判决第三人承担义务或者减损第三人权益的，第三人有权依法提起上诉。"
     methods := [.literal]
     conclusion := "判决施加义务或减损权益均可独立支持第三人上诉。"
     scopeNote := "仅核该款根据，身份未确认时不给出个人上诉结论。"
     externalFacts := ["第三人身份、判决是否使该人承担义务、是否减损该人权益。"] },
   fun third duty loss =>
     let impact := duty.or loss
     (impact, if third = .established then impact else .undetermined)⟩

theorem third_judgment_impact (t d l : FactStatus) :
    ((thirdAppeal.expected t d l).1 = .established ↔ d = .established ∨ l = .established) ∧
    ((thirdAppeal.expected t d l).1 = .negated ↔ d = .negated ∧ l = .negated) :=
  ⟨orYes _ _, FactStatus.or_eq_negated_iff _ _⟩

theorem third_appeal_scope (t d l : FactStatus) :
    ((thirdAppeal.expected t d l).2 = .established ↔
      t = .established ∧ (d = .established ∨ l = .established)) ∧
    ((thirdAppeal.expected t d l).2 = .negated ↔
      t = .established ∧ d = .negated ∧ l = .negated) := by
  cases t <;> cases d <;> cases l <;> decide

/-- 对公民分别核查法定代理要求和法院从法定代理人中指定一人的义务。 -/
@[legal_model] def statutoryAgency :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 30 "1"
       "没有诉讼行为能力的公民，由其法定代理人代为诉讼。法定代理人互相推诿代理责任的，由人民法院指定其中一人代为诉讼。"
     methods := [.literal]
     conclusion := "无诉讼行为能力即由法定代理人代诉，互相推诿时再由法院指定其中一人。"
     scopeNote := "只核公民，不由指定义务推断已作指定。"
     externalFacts := ["公民是否有诉讼行为能力、法定代理人是否互相推诿。"] },
   fun capacity shirk => (capacity.not, capacity.not.and shirk)⟩

theorem citizen_agency_stages (c s : FactStatus) :
    ((statutoryAgency.expected c s).1 = .established ↔ c = .negated) ∧
    ((statutoryAgency.expected c s).1 = .negated ↔ c = .established) ∧
    ((statutoryAgency.expected c s).2 = .established ↔ c = .negated ∧ s = .established) ∧
    ((statutoryAgency.expected c s).2 = .negated ↔ c = .established ∨ s = .negated) := by
  cases c <;> cases s <;> decide

/-- 第31条第1款明列的委托人身份，区别于受托人。 -/
@[legal_model, legal_non_action] inductive Principal where
  | party
  | statutoryAgent
  deriving DecidableEq, Repr

@[legal_model] def principals : LegalModel (List Principal) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 31 "1" "当事人、法定代理人"
     methods := [.literal]
     conclusion := "当事人与法定代理人均列为委托人。"
     scopeNote := "仅列身份，不认定具体授权。" },
   [.party, .statutoryAgent]⟩

@[legal_model] def principalTerms : LegalModel.EnumerationMapping principals :=
  { entries := [("当事人", [.party]), ("法定代理人", [.statutoryAgent])] }

/-- 依次输出拟委托人数是否合限、是否满足本款主体与人数条件。 -/
@[legal_model] def mandate :
    LegalModel ((Principal → FactStatus) → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 31 "1"
       "当事人、法定代理人，可以委托一至二人作为诉讼代理人。"
     methods := [.literal]
     conclusion := "一至二人包含两端，任一列明身份确证即可核对委托人数。"
     scopeNote := "零人不构成委托，不表示有委托义务。身份未确认时第二项未决。"
     externalFacts := ["同一委托人在本案的身份及拟同时委托的不同代理人人数。"] },
   fun role n =>
     let withinLimit := match n with
       | none => FactStatus.undetermined
       | some m => FactStatus.ofBool (1 ≤ m && m ≤ 2)
     (withinLimit, if principals.expected.any (fun p => role p == .established)
                   then withinLimit else .undetermined)⟩

theorem mandate_count_range (role : Principal → FactStatus) (m : Nat) :
    (mandate.expected role (some m)).1 =
      if m = 1 ∨ m = 2 then .established else .negated := by
  rcases m with _ | (_ | (_ | m)) <;> simp [mandate, FactStatus.ofBool]

theorem mandate_missing_count (role : Principal → FactStatus) :
    mandate.expected role none = (.undetermined, .undetermined) := by
  simp [mandate]

theorem mandate_principal_test (role : Principal → FactStatus) (n : Option Nat) :
    (mandate.expected role n).2 =
      if role .party = .established ∨ role .statutoryAgent = .established
      then (mandate.expected role n).1 else .undetermined := by
  simp [mandate, principals]

example : mandate.expected (fun _ => .negated) (some 3) = (.negated, .undetermined) := by decide
example : statutoryAgency.expected .negated .undetermined = (.established, .undetermined) := by decide

-- 原文顺序锁定主引及辅引的条款。
example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [kinSuit.reading, plurality.reading, jointCase.reading, election.reading,
     thirdAppeal.reading, statutoryAgency.reading, principals.reading, mandate.reading].map
      (fun r => (loc r.source, r.supporting.map (fun s => loc s.source))) =
    [((25,"2"), []), ((27,"1"), []), ((27,"1"), []), ((28,"1"), [(27,"1")]),
     ((29,"2"), []), ((30,"1"), []), ((31,"1"), []), ((31,"1"), [])] := rfl

end CnLaw.Semantics.AdministrativeLitigation.PartyRepresentation
