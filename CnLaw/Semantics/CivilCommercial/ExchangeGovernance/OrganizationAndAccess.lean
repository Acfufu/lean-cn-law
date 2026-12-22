import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国证券法》证券交易所的组织与准入
2019-12-28 修订公布，2020-03-01 施行。先查第96、99条的决定与章程批准，
再查第100至102条的名称、财产与机构，最后比较第105条的两项限制。
各项分别核对同一场所的相应事项。主体或事项超出所查范围时不作合规结论。
未核或证据冲突用未定。否定只针对所问要件，不表示取得许可或免责。
-/
namespace CnLaw.Semantics.ExchangeGovernance
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Shared.ActionVocabulary

/-- 只对范围已核实的事项给出该项履行或违反判断。 -/
@[legal_model] def withinScope (scope finding : FactStatus) : FactStatus :=
  if scope = .established then finding else .undetermined

/-- 第96条第2款的两类场所，第二类含批准限定。 -/
@[legal_model, legal_non_action] inductive Venue where
  | exchange | approvedOtherNational
  deriving DecidableEq

@[legal_model] def venues : LegalModel (List Venue) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 96 "2"
       "证券交易所、国务院批准的其他全国性证券交易场所"
     methods := [.literal]
     conclusion := "其他场所须同时具备全国性和国务院批准。"
     scopeNote := "不以交易规模推定场所类别。" },
   [.exchange, .approvedOtherNational]⟩

@[legal_model] def venueTerms : LegalModel.EnumerationMapping venues :=
  { entries := [("证券交易所", [.exchange]),
                ("国务院批准的其他全国性证券交易场所", [.approvedOtherNational])] }

@[legal_model] def decisionMaker : LegalModel (List OrgId) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 96 "2" "由国务院决定。"
     methods := [.literal]
     conclusion := "决定机关为国务院。"
     scopeNote := "仅限本款列明的场所变动。" }, [stateCouncilOrgId]⟩

@[legal_model] def makerTerm : LegalModel.EnumerationMapping decisionMaker :=
  { entries := [("国务院", [stateCouncilOrgId])] }

@[legal_model, legal_organization_use] def makerRef : OrganizationReferences makerTerm :=
  ⟨fun id => some (.organization id)⟩

/-- 分别核查设立、变更、解散的决定记录，各项针对相应事项，
可以处于不同时间。场所归类不明或相互矛盾时传 none。 -/
@[legal_model] def venueDecision :
    LegalModel (Option Venue → (OrgId → FactStatus) → (OrgId → FactStatus) →
      (OrgId → FactStatus) → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 96 "2"
       "证券交易所、国务院批准的其他全国性证券交易场所的设立、变更和解散由国务院决定。"
     methods := [.literal]
     conclusion := "三类事项各自须查国务院对该事项的决定。"
     scopeNote := "仅核决定机关。没有相应待核事项时该项记录传未定。"
     externalFacts := ["场所归类、本次事项和各机关决定记录。"] },
   fun venue formation change dissolution =>
     let check := fun (record : OrgId → FactStatus) =>
       if venue.any (fun v => venues.expected.contains v)
       then FactStatus.all (decisionMaker.expected.map record) else .undetermined
     (check formation, check change, check dissolution)⟩

theorem secex_decision_scope (v : Option Venue) (f c d : OrgId → FactStatus) :
    venueDecision.expected v f c d =
      if v = none then (.undetermined, .undetermined, .undetermined)
      else (f stateCouncilOrgId, c stateCouncilOrgId, d stateCouncilOrgId) := by
  cases v with
  | none => rfl
  | some v =>
    cases v <;> simp [venueDecision, venues, decisionMaker, FactStatus.all,
      FactStatus.and_established]

/-- 第99条第2款，章程制定与修改分别查批准。 -/
@[legal_model] def charterActs : LegalModel (List Action) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 99 "2"
       "证券交易所章程的制定和修改，必须经国务院证券监督管理机构批准。"
     methods := [.literal]
     conclusion := "制定和修改各有批准要求。"
     scopeNote := "只列章程行为。" }, [.enact, .amend]⟩

@[legal_model] def charterTerms : LegalModel.EnumerationMapping charterActs :=
  { entries := [("制定", [.enact]), ("修改", [.amend])] }

/-- 输入本次交易所章程行为、是否已实施、监管机构是否批准。
输出依次为设立时制定章程要求的履行、已实施行为的批准要求履行。
制定按设立场景核验，修改不重查设立。 -/
@[legal_model] def charter :
    LegalModel (Option Action → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 99 "2"
       "设立证券交易所必须制定章程。证券交易所章程的制定和修改，必须经国务院证券监督管理机构批准。"
     methods := [.literal]
     conclusion := "设立时有无制定章程和具体章程行为有无获批须分查。"
     scopeNote := "非交易所或事项不明传 none。未实施不评价该次行为的批准合规性。"
     externalFacts := ["本次行为和国务院证券监督管理机构对该行为的批准。"] },
   fun act done approved =>
     (if act = some .enact then done else .undetermined,
      if act.any (fun a => charterActs.expected.contains a)
      then withinScope done approved else .undetermined)⟩

theorem secex_charter_checks (a : Option Action) (d p : FactStatus) :
    charter.expected a d p =
      (if a = some .enact then d else .undetermined,
       if (a = some .enact ∨ a = some .amend) ∧ d = .established then p else .undetermined) := by
  cases a with
  | none => rfl
  | some a =>
    by_cases h : a = .enact
    · subst a; cases d <;> rfl
    by_cases k : a = .amend
    · subst a; cases d <;> rfl
    simp [charter, charterActs, h, k]

/-- 设立决定与章程批准不能互相替代。 -/
theorem secex_independent_authorities (a c d : OrgId → FactStatus) (p : FactStatus) :
    ((venueDecision.expected (some .exchange) a c d).1,
     charter.expected (some .enact) .established p) =
      (a stateCouncilOrgId, .established, p) := by
  rw [secex_decision_scope]; rfl

/-- 第100条。对单位或个人，分别查交易所漏标和其他主体冒用。
近似按是否使用近似名称核定，不由字符串相似度推断。 -/
@[legal_model] def nameViolations :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 100 "1"
       "证券交易所必须在其名称中标明证券交易所字样。其他任何单位或者个人不得使用证券交易所或者近似的名称。"
     methods := [.literal]
     conclusion := "交易所须标明法定字样，其他主体用该名称或近似名称均落入禁止范围。"
     scopeNote := "只评价与身份对应的一项。"
     externalFacts := ["交易所身份、按身份核定是否标明法定字样或使用该名称、是否使用近似名称。"] },
   fun exchange exactName similar =>
     (withinScope exchange exactName.not, withinScope exchange.not (exactName.or similar))⟩

theorem secex_naming_by_identity (e x s : FactStatus) :
    nameViolations.expected e x s =
      (if e = .established then x.not else .undetermined,
       if e ≠ .negated then .undetermined
       else if x = .established ∨ s = .established then .established
       else if x = .negated ∧ s = .negated then .negated else .undetermined) := by
  cases e <;> cases x <;> cases s <;> rfl

/-- 第101条第2款，依次查交易所身份、会员制、存续中、向会员分配该所财产积累。 -/
@[legal_model] def distributionBan :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 101 "2"
       "实行会员制的证券交易所的财产积累归会员所有，其权益由会员共同享有，在其存续期间，不得将其财产积累分配给会员。"
     methods := [.literal]
     conclusion := "会员共同享有权益不解除存续期间的分配禁令。"
     scopeNote := "核对具体分配是否命中本禁令，不判解散后的财产归属。"
     externalFacts := ["交易所身份、组织形式、分配时点和财产去向。"] },
   fun exchange memberBased active toMembers =>
     withinScope (exchange.and memberBased) (active.and toMembers)⟩

theorem secex_distribution_cases (e m a t : FactStatus) :
    distributionBan.expected e m a t =
      if e ≠ .established ∨ m ≠ .established then .undetermined
      else if a = .negated ∨ t = .negated then .negated
      else if a = .established ∧ t = .established
      then .established else .undetermined := by
  cases e <;> cases m <;> cases a <;> cases t <;> rfl

/-- 第102条第1款，两个机构不能相互替代。 -/
@[legal_model, legal_non_action] inductive Board where
  | council | supervisors
  deriving DecidableEq

@[legal_model] def boards : LegalModel (List Board) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 102 "1"
       "实行会员制的证券交易所设理事会、监事会。"
     methods := [.literal]
     conclusion := "两个机构均须设置。"
     scopeNote := "本款仅指会员制证券交易所。" }, [.council, .supervisors]⟩

@[legal_model] def boardTerms : LegalModel.EnumerationMapping boards :=
  { entries := [("理事会", [.council]), ("监事会", [.supervisors])] }

@[legal_model] def boardCompliance :
    LegalModel (FactStatus → FactStatus → (Board → FactStatus) → FactStatus) :=
  ⟨{ source := boards.reading.source
     methods := [.literal]
     conclusion := "会员制交易所缺任一机构即不满足两会设置要求。"
     scopeNote := "非会员制不据本款判断机构设置。"
     externalFacts := ["交易所身份、会员制和各机构设置情况。"] },
   fun exchange memberBased existsBoard =>
     withinScope (exchange.and memberBased) (FactStatus.all (boards.expected.map existsBoard))⟩

theorem secex_board_pair (e m : FactStatus) (b : Board → FactStatus) :
    boardCompliance.expected e m b =
      if e = .established ∧ m = .established then
        (b .council).and (b .supervisors) else .undetermined := by
  simp [boardCompliance, withinScope, FactStatus.and_eq_established_iff,
    boards, FactStatus.all, FactStatus.and_established]

/-- 第102条第2款。总经理人数按设置名额（人）计，任、免各查相应事件的机关。
未发生或未核实的任免事件传未定，不影响名额核验。 -/
@[legal_model] def manager :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 102 "2"
       "证券交易所设总经理一人，由国务院证券监督管理机构任免。"
     methods := [.literal]
     conclusion := "名额恰为一人，任命、免职均查国务院证券监督管理机构，均不限会员制。"
     scopeNote := "不以临时空缺推定名额为零。"
     externalFacts := ["交易所身份、设置名额、是否由法定监管机构任命、免职。"] },
   fun exchange slots appointment removal =>
     let count := match slots with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (n == 1)
     (withinScope exchange count, withinScope exchange appointment, withinScope exchange removal)⟩

theorem secex_manager_checks (e : FactStatus) (n : Option Nat) (a r : FactStatus) :
    manager.expected e n a r =
      if e = .established then
        (if n = none then .undetermined else if n = some 1 then .established else .negated, a, r)
      else (.undetermined, .undetermined, .undetermined) := by
  cases e <;> cases n with
  | none => rfl
  | some n => cases n with
    | zero => rfl
    | succ n => cases n <;> rfl

theorem secex_manager_neighbors (a r : FactStatus) :
    manager.expected .established (some 0) a r = (.negated, a, r) ∧
    manager.expected .established (some 1) a r = (.established, a, r) ∧
    manager.expected .established (some 2) a r = (.negated, a, r) ∧
    manager.expected .established none a r = (.undetermined, a, r) :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- 第105条。就同一拟进入交易所参与集中交易的安排，第一项查参与者是否欠缺
本条要求的会员资格，第二项查交易所是否不得允许该参加方式。未判断是否已放行。 -/
@[legal_model] def trading :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 105 "1"
       "进入实行会员制的证券交易所参与集中交易的，必须是证券交易所的会员。证券交易所不得允许非会员直接参与股票的集中交易。"
     methods := [.literal]
     conclusion := "前句限会员制且不限股票。后句另以直接参与和股票为条件，主语未限会员制。"
     scopeNote := "只查进入交易所参与集中交易的方案，第二项的否定不授予交易资格。"
     externalFacts := ["证券交易所身份、会员制、参与者是否为该所会员、是否直接参与、是否为股票。"] },
   fun exchange memberBased member direct stock =>
     (withinScope exchange (memberBased.and member.not),
      withinScope exchange ((direct.and stock).and member.not))⟩

theorem secex_participant_limit (e m u d s : FactStatus) :
    (trading.expected e m u d s).1 =
      if e ≠ .established then .undetermined
      else if m = .negated ∨ u = .established then .negated
      else if m = .established ∧ u = .negated then .established else .undetermined := by
  cases e <;> cases m <;> cases u <;> rfl

theorem secex_exchange_limit (e m u d s : FactStatus) :
    (trading.expected e m u d s).2 =
      if e ≠ .established then .undetermined
      else if d = .negated ∨ s = .negated ∨ u = .established then .negated
      else if d = .established ∧ s = .established ∧ u = .negated
      then .established else .undetermined := by
  cases e <;> cases u <;> cases d <;> cases s <;> rfl

/-- 即便会员制尚未查清，已知非会员直接参与股票集中交易也足以触发后句。 -/
theorem secex_nonmember_split (m : FactStatus) :
    trading.expected .established m .negated .established .established = (m, .established) ∧
    trading.expected .established m .negated .established .negated = (m, .negated) := by
  cases m <;> exact ⟨rfl, rfl⟩

example : (venueDecision.expected (some .approvedOtherNational)
    (fun _ => .negated) (fun _ => .established) (fun _ => .undetermined)) =
    (.negated, .established, .undetermined) := rfl
example : (venueDecision.expected (some .exchange) (fun _ => .established)
    (fun _ => .undetermined) (fun _ => .undetermined)).1 = .established ∧
    charter.expected (some .enact) .established .negated = (.established, .negated) :=
  ⟨rfl, rfl⟩
example : makerRef.referent stateCouncilOrgId = some (.organization stateCouncilOrgId) := rfl
example : charter.expected (some .amend) .established .negated =
    (.undetermined, .negated) := rfl
example : nameViolations.expected .negated .negated .established =
    (.undetermined, .established) := rfl
example : distributionBan.expected .established .established .undetermined .established =
    .undetermined := rfl
example : boardCompliance.expected .established .established
    (fun b => if b = .council then .negated else .undetermined) = .negated := rfl

-- 按原文顺序核对每个模型的主引与辅引位置。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [venues.reading, decisionMaker.reading, venueDecision.reading, charterActs.reading,
     charter.reading, nameViolations.reading, distributionBan.reading, boards.reading,
     boardCompliance.reading, manager.reading, trading.reading].map positions =
      [[(96,"2")], [(96,"2")], [(96,"2")], [(99,"2")], [(99,"2")], [(100,"1")],
       [(101,"2")], [(102,"1")], [(102,"1")], [(102,"2")], [(105,"1")]] := rfl

end CnLaw.Semantics.ExchangeGovernance
