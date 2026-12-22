import CnLaw.Semantics.Constitutional.GrassrootsAutonomy.Organizations

/-!
# 居民委员会选举中的提名、退出与委托投票

《中华人民共和国城市居民委员会组织法》2025-10-28 修订，2026-01-01 施行。
https://sfj.gz.gov.cn/ztlm/fzxc/xfks/content/post_10879159.html

第18条核对提名来源和候选人禁入事由。第15条第3款核对居民选举委员会成员的
退出义务。第19条第4款另看受托人本人是否为候选人、投票方式和委托人数。
这三个时点的身份须分别核定。三态输入中的未定表示事实尚未核实。
-/

namespace CnLaw.Semantics.Constitutional.ResidentsCommittee.ProxyConflicts
open CnLaw CnLaw.Organization
open CnLaw.Semantics.GrassrootsAutonomy (residentsFamily)

/-- 同一次提名的来源和被提名人的四类禁入事实。选民按人数去重，缺数传 none。 -/
@[legal_model] structure Nomination where
  byCommunityPartyOrganization : FactStatus
  jointVoters : Option Nat
  expelledFromParty : FactStatus
  criminalPunishment : FactStatus
  usedGangForIllegalActivity : FactStatus
  organizedOrJoinedProhibitedActivities : FactStatus

/-- 第一项为提名主体符合规定，第二项为命中不得作为候选人的情形。
两者可同时成立，均不代替最终候选人名单。 -/
@[legal_model] def nominationReview : LegalModel (Nomination → FactStatus × FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 18 "1"
       "居民委员会成员候选人由社区党组织或者十名以上选民联合提名推荐。"
     methods := [.literal]
     conclusion := "组织提名独立于联名人数，提名来源符合仍须另查禁止事由。"
     scopeNote := "不判断品行、能力等正面推荐标准、名额差额和见面安排。"
     externalFacts := ["社区党组织提名事实、联名选民人数、开除党籍、刑事处罚、利用黑恶势力从事非法活动、组织或者参加非法宗教活动或者邪教活动。"]
     supporting := [⟨residentsFamily.source .revised2025 18 "1"
       "被开除中国共产党党籍，因犯罪受过刑事处罚，利用黑恶势力从事非法活动，组织或者参加非法宗教活动或者邪教活动的，不得作为候选人。",
       .relatedProvision, "各禁止事由独立核对。"⟩] },
   fun f =>
     let joint := match f.jointVoters with
       | some n => FactStatus.ofBool (decide (10 ≤ n))
       | none => .undetermined
     (f.byCommunityPartyOrganization.or joint,
      f.expelledFromParty.or (f.criminalPunishment.or
        (f.usedGangForIllegalActivity.or f.organizedOrJoinedProhibitedActivities)))⟩

/-- 联名路线人数缺失时，组织提名成立仍足以确认来源，反之不能确认不合格。 -/
theorem nomination_source_iff (f : Nomination) :
    ((nominationReview.expected f).1 = .established ↔
      f.byCommunityPartyOrganization = .established ∨ ∃ n, f.jointVoters = some n ∧ 10 ≤ n) ∧
    ((nominationReview.expected f).1 = .negated ↔
      f.byCommunityPartyOrganization = .negated ∧ ∃ n, f.jointVoters = some n ∧ n < 10) := by
  cases h : f.jointVoters <;>
    simp [nominationReview, h, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff]

/-- 任一禁入事由确定即可判定禁止，四项均否才可排除本句禁令。 -/
theorem candidate_bar_iff (f : Nomination) :
    ((nominationReview.expected f).2 = .established ↔
      f.expelledFromParty = .established ∨ f.criminalPunishment = .established ∨
      f.usedGangForIllegalActivity = .established ∨ f.organizedOrJoinedProhibitedActivities = .established) ∧
    ((nominationReview.expected f).2 = .negated ↔
      f.expelledFromParty = .negated ∧ f.criminalPunishment = .negated ∧
      f.usedGangForIllegalActivity = .negated ∧ f.organizedOrJoinedProhibitedActivities = .negated) := by
  simp [nominationReview, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 退出的是组织选举的委员会。近亲属关系按本条个案核实，不借用别的法律的名单。 -/
@[legal_model] def mustWithdraw : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 15 "3"
       "居民选举委员会成员或者其近亲属被提名为居民委员会成员候选人的，应当退出居民选举委员会。"
     methods := [.literal]
     conclusion := "本人或近亲属被提名均触发成员的退出义务，无须等到当选。"
     scopeNote := "只判断义务是否发生，不判断是否已退出和如何递补。"
     externalFacts := ["是否为居民选举委员会成员、本人或其近亲属是否已被提名为居民委员会成员候选人。"] },
   fun member nominated relativeNominated => member.and (nominated.or relativeNominated)⟩

theorem withdrawal_iff (member self relative : FactStatus) :
    (mustWithdraw.expected member self relative = .established ↔
      member = .established ∧ (self = .established ∨ relative = .established)) ∧
    (mustWithdraw.expected member self relative = .negated ↔
      member = .negated ∨ (self = .negated ∧ relative = .negated)) := by
  simp [mustWithdraw, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 按同一场选举拟新增一名不同委托人核算。已受托人数不含本次，未知传 none。 -/
@[legal_model] structure ProxyRequest where
  residentDelegateElection : FactStatus
  absentVoter : FactStatus
  inWriting : FactStatus
  anotherVoterInCommunity : FactStatus
  recipientIsCandidate : FactStatus
  priorPrincipals : Option Nat

/-- 核对第19条第4款对本次委托的明示条件。 -/
@[legal_model] def proxyConditions : LegalModel (ProxyRequest → FactStatus) :=
  ⟨{ source := residentsFamily.source .revised2025 19 "4"
       "选举期间外出的选民，可以书面委托本社区其他选民代为投票。每一选民接受的委托不得超过三人。候选人不得接受委托投票。居民选举委员会应当公布委托人和受托人的名单。采取居民代表选举方式的，不实行委托投票。"
     methods := [.literal]
     conclusion := "居民代表选举排除委托投票。其他情形逐项核外出、书面、本社区其他选民、非候选人及受托人数。"
     scopeNote := "只查本款。每户派代表与居民代表是不同方式，户代表是否具备相应选民身份须另行核实。"
     externalFacts := ["是否居民代表选举、委托人是否选举期间外出的选民、书面形式、受托人是否本社区其他选民、其本人是否候选人、此前已接受的委托人数。"]
     supporting := [⟨residentsFamily.source .revised2025 14 "1"
       "由本社区全体有选举权的居民或者由每户派代表选举产生；根据居民意见，也可以由居民代表选举产生。",
       .relatedProvision, "区分每户派代表与居民代表选举。"⟩] },
   fun f =>
     let capacity := match f.priorPrincipals with
       | none => FactStatus.undetermined
       | some n => .ofBool (decide (n + 1 ≤ 3))
     f.residentDelegateElection.not.and (f.absentVoter.and
        (f.inWriting.and (f.anotherVoterInCommunity.and (f.recipientIsCandidate.not.and capacity))))⟩

/-- 六项条件的正反判据。缺少人数证据时，明确的其他禁令仍可排除本次委托。 -/
theorem proxy_conditions_iff (f : ProxyRequest) :
    (proxyConditions.expected f = .established ↔
      f.residentDelegateElection = .negated ∧ f.absentVoter = .established ∧
      f.inWriting = .established ∧ f.anotherVoterInCommunity = .established ∧
      f.recipientIsCandidate = .negated ∧ ∃ n, f.priorPrincipals = some n ∧ n < 3) ∧
    (proxyConditions.expected f = .negated ↔
      f.residentDelegateElection = .established ∨ f.absentVoter = .negated ∨
      f.inWriting = .negated ∨ f.anotherVoterInCommunity = .negated ∨
      f.recipientIsCandidate = .established ∨ ∃ n, f.priorPrincipals = some n ∧ 3 ≤ n) := by
  cases h : f.priorPrincipals <;>
    simp [proxyConditions, h, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
      FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
      FactStatus.ofBool_eq_established_iff, FactStatus.ofBool_eq_negated_iff] <;>
    grind

/-- 已有委托关系时，分别核实两方是否列入居民选举委员会公布的名单。 -/
@[legal_model] def publishedPair : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ proxyConditions.reading with
     conclusion := "对已成立的一组委托，公布委托人与受托人两个名字才满足该组名单要求。"
     scopeNote := "不由名单公布推断委托有效，不由一组齐全推断全名单齐全。"
     externalFacts := ["在居民选举委员会公布的名单中能否分别确认该委托人、受托人。"] },
   fun principal proxy => principal.and proxy⟩

theorem publication_iff (p a : FactStatus) :
    (publishedPair.expected p a = .established ↔ p = .established ∧ a = .established) ∧
    (publishedPair.expected p a = .negated ↔ p = .negated ∨ a = .negated) :=
  ⟨FactStatus.and_eq_established_iff p a, FactStatus.and_eq_negated_iff p a⟩

/-- 近亲属获提名触发退出，受托禁令看本人候选人身份。其他条件齐备时，
两人已委托可以再受一人，三人已委托则不行。 -/
theorem relative_and_proxy_boundary :
    mustWithdraw.expected .established .negated .established = .established ∧
    proxyConditions.expected ⟨.negated, .established, .established, .established, .negated, some 2⟩ =
      .established ∧
    proxyConditions.expected ⟨.negated, .established, .established, .established, .negated, some 3⟩ =
      .negated ∧
    proxyConditions.expected ⟨.negated, .established, .established, .established, .established, none⟩ =
      .negated := by decide

end CnLaw.Semantics.Constitutional.ResidentsCommittee.ProxyConflicts
