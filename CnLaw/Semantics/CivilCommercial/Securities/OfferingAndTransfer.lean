import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国证券法》股票发行与证券转让
2019-12-28 修订公布，2020-03-01 施行。第32至35条、第36条第1款、第37条。
https://scjgj.beijing.gov.cn/cxfw/flfgcxfw/qyjgl/202006/t20200621_1929571.html

先按同一次发行检查定价、代销结果、退款和备案，再对具体交易分查发行交付、
法定限售和场所。各项只回答所查条件。公开发行属性由外部核定。
-/
namespace CnLaw.Semantics.Securities.OfferingAndTransfer
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open FactStatus

/-- 溢价发行时，检查发行人与承销证券公司是否共同协商确定发行价。 -/
@[legal_model] def pricing : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 32 "1"
       "股票发行采取溢价发行的，其发行价格由发行人与承销的证券公司协商确定。"
     methods := [.literal]
     conclusion := "仅一方参与定价不足。查溢价发行中欠缺法定一方参与协商定价的情形。"
     scopeNote := "限同一股票发行价格的确定，不判断价格水平。"
     externalFacts := ["是否溢价、发行人和承销证券公司是否各自参与同一次协商并确定该价格。"] },
   fun premium issuer underwriter => premium.and (issuer.and underwriter).not⟩

theorem premium_pricing_omission (p i u : FactStatus) :
    (pricing.expected p i u = established ↔ p = established ∧ (i = negated ∨ u = negated)) ∧
    (pricing.expected p i u = negated ↔ p = negated ∨ (i = established ∧ u = established)) := by
  cases p <;> cases i <;> cases u <;> decide

/-- 同一批次的拟公开发行股数与向投资者出售股数。缺数、零分母或超出同口径总量须复核。 -/
@[legal_model] def shortfall : LegalModel (Option (Nat × Nat) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 33 "1"
       "股票发行采用代销方式，代销期限届满，向投资者出售的股票数量未达到拟公开发行股票数量百分之七十的，为发行失败。"
     methods := [.literal]
     conclusion := "未达到严格排除相等。用股数交叉相乘，避免百分比取整。"
     scopeNote := "仅查数量条件，尚需核对代销方式和期满。"
     assumptions := ["总量须为正且覆盖同口径销量。涉及超额配售等情形先核定可比数量。"] },
   fun counts => match counts with
     | none => undetermined
     | some (total, sold) =>
       if total = 0 ∨ sold > total then undetermined
       else if 10 * sold < 7 * total then established else negated⟩

theorem placement_ratio_exact (n s : Nat) :
    (shortfall.expected (some (n,s)) = established ↔ s ≤ n ∧ 100 * s < 70 * n) ∧
    (shortfall.expected (some (n,s)) = negated ↔ 0 < n ∧ s ≤ n ∧ 70 * n ≤ 100 * s) ∧
    (shortfall.expected (some (n,s)) = undetermined ↔ n = 0 ∨ n < s) := by
  simp only [shortfall]
  split <;> try split
  all_goals simp <;> omega

/-- 同一承销期的两种方式。 -/
@[legal_model, legal_non_action] inductive Method where
  | agency | firm
  deriving DecidableEq

/-- 第33条限代销。未查明方式时仍可由其他已否条件排除本项失败原因。 -/
@[legal_model] def failure :
    LegalModel (Option Method → FactStatus → Option (Nat × Nat) → FactStatus) :=
  ⟨{ source := shortfall.reading.source
     methods := [.literal]
     conclusion := "代销、期满和销量不足七成共同构成本条发行失败。"
     scopeNote := "仅判断本条失败原因，排除它不能认定发行成功。"
     externalFacts := ["承销方式、该期限是否届满及期满可比股数。"] },
   fun method expired counts =>
     let agency := match method with
       | some .agency => established
       | some .firm => negated
       | none => undetermined
     agency.and (expired.and (shortfall.expected counts))⟩

theorem agency_failure_test (m : Option Method) (e : FactStatus) (c : Option (Nat × Nat)) :
    (failure.expected m e c = established ↔
      m = some .agency ∧ e = established ∧ shortfall.expected c = established) ∧
    (failure.expected m e c = negated ↔
      m = some .firm ∨ e = negated ∨ shortfall.expected c = negated) := by
  simp only [failure]
  generalize shortfall.expected c = f
  cases m with
  | none => cases e <;> cases f <;> decide
  | some m => cases m <;> cases e <;> cases f <;> decide

theorem agency_missing_counts (m : Option Method) (e : FactStatus) :
    failure.expected m e none =
      if m = some .firm ∨ e = negated then negated else undetermined := by
  cases m with
  | none => cases e <;> decide
  | some m => cases m <;> cases e <;> decide

theorem agency_seventy_neighbors (k : Nat) (h : 0 < k) :
    failure.expected (some .agency) established (some (10*k, 7*k-1)) = established ∧
    failure.expected (some .agency) established (some (10*k, 7*k)) = negated ∧
    failure.expected (some .agency) established (some (10*k, 7*k+1)) = negated := by
  simp only [failure, shortfall]
  constructor
  · split <;> first | omega | split <;> first | omega | rfl
  constructor <;> split <;> first | omega | split <;> first | omega | rfl

/-- 对一位认购人，核查发行失败后是否仍欠发行价本金或银行同期存款利息。 -/
@[legal_model] def refundGap :
    LegalModel (Option Method → FactStatus → Option (Nat × Nat) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 33 "1"
       "发行人应当按照发行价并加算银行同期存款利息返还股票认购人。"
     supporting := [⟨failure.reading.source, .relatedProvision, "前句决定返还义务是否发生。"⟩]
     methods := [.literal, .systematic]
     conclusion := "发行失败触发返还义务，两部分均足额返还才消除本项欠付。"
     scopeNote := "限发行人向股票认购人返还，不推算利率、计息期间或责任。"
     externalFacts := ["按发行价返还及加算银行同期存款利息的实际履行分别核定。"] },
   fun m e c principal interest => (failure.expected m e c).and (principal.and interest).not⟩

theorem failed_issue_refund_balance (m : Option Method) (e p i : FactStatus) (c : Option (Nat × Nat)) :
    (refundGap.expected m e c p i = established ↔
      failure.expected m e c = established ∧ (p = negated ∨ i = negated)) ∧
    (refundGap.expected m e c p i = negated ↔
      failure.expected m e c = negated ∨ (p = established ∧ i = established)) := by
  simp only [refundGap]
  generalize failure.expected m e c = f
  cases f <;> cases p <;> cases i <;> decide

@[legal_model] def methods : LegalModel (List Method) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 34 "1"
       "公开发行股票，代销、包销期限届满，"
     methods := [.literal]
     conclusion := "两种承销方式均在备案范围内。"
     scopeNote := "只列本条所指承销期限的类别。" }, [.agency, .firm]⟩

@[legal_model] def methodTerms : LegalModel.EnumerationMapping methods :=
  { entries := [("代销", [.agency]), ("包销", [.firm])] }

/-- 公开发行股票的备案义务与到期核查所见的未按期备案分别输出。 -/
@[legal_model] def filing :
    LegalModel (FactStatus → Option Method → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 34 "1"
       "公开发行股票，代销、包销期限届满，发行人应当在规定的期限内将股票发行情况报国务院证券监督管理机构备案。"
     methods := [.literal]
     conclusion := "公开发行股票且任一明列承销期限届满即须备案，不以发行成功为条件。"
     scopeNote := "只查发行人报送股票发行情况，未自行设定备案天数。"
     externalFacts := ["公开属性、方式、期满、是否已向国务院证券监督管理机构按期备案。期限未过且尚未报送时，按期履行待核。"] },
   fun pub m expired timely =>
     let covered := match m with
       | none => undetermined
       | some x => ofBool (decide (x ∈ methods.expected))
     let due := pub.and (covered.and expired)
     (due, due.and timely.not)⟩

theorem underwriting_filing_both (m : Method) (p e t : FactStatus) :
    filing.expected p (some m) e t = (p.and e, (p.and e).and t.not) := by
  cases m <;> cases p <;> cases e <;> cases t <;> decide

theorem underwriting_method_pending (p e t : FactStatus) :
    filing.expected p none e t =
      (if p = negated ∨ e = negated then negated else undetermined,
       if p = negated ∨ e = negated ∨ t = established then negated else undetermined) := by
  cases p <;> cases e <;> cases t <;> decide

theorem unsuccessful_still_files (m : Option Method) (e t : FactStatus) (c : Option (Nat × Nat))
    (h : failure.expected m e c = established) :
    filing.expected established m e t = (established, t.not) := by
  obtain ⟨rfl, rfl, _⟩ := (agency_failure_test m e c).1.mp h
  cases t <;> rfl

/-- 依次返回买卖的必要条件与非依法发行这一独立禁因。 -/
@[legal_model] def saleChecks : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 35 "1"
       "证券交易当事人依法买卖的证券，必须是依法发行并交付的证券。"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 35 "2"
       "非依法发行的证券，不得买卖。", .relatedProvision, "第二款禁因只看发行合法性。"⟩]
     methods := [.literal, .systematic]
     conclusion := "交付不能补正非法发行，未交付也不能倒推出非法发行。"
     scopeNote := "仅核证券交易当事人所买卖证券的必要条件，不给出交易效力。"
     externalFacts := ["是否依法发行、是否交付分别查证。"] },
   fun lawful delivered => (lawful.and delivered, lawful.not)⟩

theorem sale_issuance_delivery (l d : FactStatus) :
    ((saleChecks.expected l d).1 = established ↔ l = established ∧ d = established) ∧
    ((saleChecks.expected l d).1 = negated ↔ l = negated ∨ d = negated) ∧
    (saleChecks.expected l d).2 = l.not := by
  cases l <;> cases d <;> decide

/-- 对一项具体的法律限售依据，分查是否适用和交易时点是否落在该期限内。 -/
@[legal_model] def transferBar :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 36 "1"
       "依法发行的证券，《中华人民共和国公司法》和其他法律对其转让期限有限制性规定的，在限定的期限内不得转让。"
     methods := [.literal]
     conclusion := "依法发行仍可能因适用法律的限售期而不得转让。"
     scopeNote := "仅查第一款该项依据。非依法发行的买卖禁因另查第35条。"
     assumptions := ["明确无限制却称在该限制期内时退回复核。"]
     externalFacts := ["发行合法性、公司法或其他法律有无适用限制、所查时点是否在限期内。"] },
   fun lawful restricted inside =>
     if restricted = negated ∧ inside = established then undetermined
     else lawful.and (restricted.and inside)⟩

theorem statutory_lockup_test (l r i : FactStatus) :
    (transferBar.expected l r i = established ↔ l = established ∧ r = established ∧ i = established) ∧
    (transferBar.expected l r i = negated ↔
      (r ≠ negated ∨ i ≠ established) ∧ (l = negated ∨ r = negated ∨ i = negated)) := by
  cases l <;> cases r <;> cases i <;> decide

theorem delivery_does_not_lift_lockup (l d : FactStatus)
    (h : (saleChecks.expected l d).1 = established) :
    transferBar.expected l established established = established ∧
    transferBar.expected l established negated = negated ∧
    transferBar.expected l negated established = undetermined := by
  obtain ⟨rfl, _⟩ := (sale_issuance_delivery l d).1.mp h
  exact ⟨rfl, rfl, rfl⟩

/-- 拟用场所的类别。是否具备相应资质另查。 -/
@[legal_model, legal_non_action] inductive Venue where
  | exchange | otherNational | regional
  deriving DecidableEq

@[legal_model] def publicVenues : LegalModel (List Venue) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 37 "1"
       "公开发行的证券，应当在依法设立的证券交易所上市交易或者在国务院批准的其他全国性证券交易场所交易。"
     methods := [.literal]
     conclusion := "公开发行证券应当走交易所上市交易或经批准的其他全国性场所交易路径。"
     scopeNote := "场所类别不证明上市交易或批准事实。" },
   [.exchange, .otherNational]⟩

@[legal_model] def publicTerms : LegalModel.EnumerationMapping publicVenues :=
  { entries := [("依法设立的证券交易所", [.exchange]),
                ("国务院批准的其他全国性证券交易场所", [.otherNational])] }

@[legal_model] def publicAuthority : LegalModel (List OrgId) :=
  ⟨{ source := publicVenues.reading.source
     methods := [.literal]
     conclusion := "其他全国性证券交易场所须经国务院批准。"
     scopeNote := "只定位本款批准机关。" }, [stateCouncilOrgId]⟩

@[legal_model] def publicAuthorityTerm : LegalModel.EnumerationMapping publicAuthority :=
  { entries := [("国务院", [stateCouncilOrgId])] }

@[legal_model, legal_organization_use] def publicRef : OrganizationReferences publicAuthorityTerm :=
  ⟨fun id => some (.organization id)⟩

@[legal_model] def privateVenues : LegalModel (List Venue) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 37 "2"
       "非公开发行的证券，可以在证券交易所、国务院批准的其他全国性证券交易场所、按照国务院规定设立的区域性股权市场转让。"
     methods := [.literal]
     conclusion := "非公开发行证券可在三类场所转让，区域性股权市场另有设立要求。"
     scopeNote := "仅列本款许可路径，不推定其他转让一律禁止。" },
   [.exchange, .otherNational, .regional]⟩

@[legal_model] def privateTerms : LegalModel.EnumerationMapping privateVenues :=
  { entries := [("证券交易所", [.exchange]), ("国务院批准的其他全国性证券交易场所", [.otherNational]),
                ("按照国务院规定设立的区域性股权市场", [.regional])] }

@[legal_model] def privateAuthority : LegalModel (List OrgId) :=
  ⟨{ source := privateVenues.reading.source
     methods := [.literal]
     conclusion := "国务院批准其他全国性场所，对区域性股权市场则指向国务院的设立规定。"
     scopeNote := "不把按照规定设立替换成逐个批准。" }, [stateCouncilOrgId]⟩

@[legal_model] def privateAuthorityTerm : LegalModel.EnumerationMapping privateAuthority :=
  { entries := [("国务院", [stateCouncilOrgId])] }

@[legal_model, legal_organization_use] def privateRef : OrganizationReferences privateAuthorityTerm :=
  ⟨fun id => some (.organization id)⟩

/-- 一次拟议交易。分别输出符合公开发行场所要求、落入非公开发行场所许可。
交易所项查依法设立并上市交易，非公开路径只核在交易所转让。
另两项分别查全国性场所批准与区域市场按规定设立，均针对所查场所。 -/
@[legal_model] def venueRoutes :
    LegalModel (FactStatus → Option Venue → FactStatus → (OrgId → FactStatus) →
      (OrgId → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := publicVenues.reading.source
     supporting := [⟨privateVenues.reading.source, .relatedProvision, "非公开发行证券的转让许可。"⟩]
     methods := [.literal, .systematic]
     conclusion := "按公开属性分流，每条路径还须满足本款对应的场所条件。"
     scopeNote := "逐次核对拟用的明列场所。类别未核时不认定场所合格。"
     externalFacts := ["公开属性、拟用场所、依法设立的交易所上市交易、相应机关批准或按其规定设立。"] },
   fun pub venue listed approved formed =>
     let check := fun (venues : List Venue) (exchange : FactStatus) (authority : List OrgId) =>
       match venue with
       | none => undetermined
       | some v =>
         let qualified := match v with
           | .exchange => exchange
           | .otherNational => FactStatus.all (authority.map approved)
           | .regional => FactStatus.all (authority.map formed)
         (ofBool (decide (v ∈ venues))).and qualified
     (pub.and (check publicVenues.expected listed publicAuthority.expected),
      pub.not.and (check privateVenues.expected established privateAuthority.expected))⟩

theorem venue_unknown_kind (p l : FactStatus) (a f : OrgId → FactStatus) :
    venueRoutes.expected p none l a f = (p.and undetermined, p.not.and undetermined) := rfl

theorem exchange_listing_split (p l : FactStatus) (a f : OrgId → FactStatus) :
    venueRoutes.expected p (some .exchange) l a f = (p.and l, p.not) := by
  cases p <;> cases l <;> rfl

theorem national_venue_approval (p l : FactStatus) (a f : OrgId → FactStatus) :
    venueRoutes.expected p (some .otherNational) l a f =
      (p.and (a stateCouncilOrgId), p.not.and (a stateCouncilOrgId)) := by
  simp only [venueRoutes, publicAuthority, privateAuthority, List.map, FactStatus.all]
  cases p <;> cases a stateCouncilOrgId <;> rfl

theorem regional_equity_market_split (p l : FactStatus) (a f : OrgId → FactStatus) :
    venueRoutes.expected p (some .regional) l a f =
      (negated, p.not.and (f stateCouncilOrgId)) := by
  simp only [venueRoutes, publicAuthority, privateAuthority, List.map, FactStatus.all]
  cases p <;> cases f stateCouncilOrgId <;> rfl

example : refundGap.expected (some .agency) established (some (100,69)) established negated =
    established := rfl

example : saleChecks.expected undetermined negated = (negated, undetermined) := rfl

example : publicRef.referent stateCouncilOrgId = some (.organization stateCouncilOrgId) := rfl
example : privateRef.referent stateCouncilOrgId = some (.organization stateCouncilOrgId) := rfl

-- 依正文顺序锁定主引文与全部辅引文的位置。
example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let refs := fun {α : Type} (m : LegalModel α) =>
      (loc m.reading.source, m.reading.supporting.map (fun e => loc e.source))
    [refs pricing, refs shortfall, refs failure, refs refundGap, refs methods, refs filing,
     refs saleChecks, refs transferBar, refs publicVenues, refs publicAuthority, refs venueRoutes,
     refs privateVenues, refs privateAuthority] =
    [((32,"1"),[]), ((33,"1"),[]), ((33,"1"),[]), ((33,"1"),[(33,"1")]),
     ((34,"1"),[]), ((34,"1"),[]), ((35,"1"),[(35,"2")]), ((36,"1"),[]),
     ((37,"1"),[]), ((37,"1"),[]), ((37,"1"),[(37,"2")]), ((37,"2"),[]), ((37,"2"),[])] := rfl

end CnLaw.Semantics.Securities.OfferingAndTransfer
