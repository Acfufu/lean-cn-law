import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 证券公司的业务许可、关联融资与业务隔离

《中华人民共和国证券法》2019-12-28 修订公布，2020-03-01 施行。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212252/content.html

第118至120条分别查名义、申领和融资融券准入，第123条查特定关系人的交易，
第128、129条查混合操作和出借账户。每次核同一主体、同一事项。
事实冲突未消解时相应事实输入未定。否定一项禁令要件不推导经营合法。
-/

namespace CnLaw.Semantics.SecuritiesCompany.BusinessControls
open CnLaw CnLaw.Organization

/-- 第118条第2款适用于任何单位和个人，查已发生的活动是否落入禁令。 -/
@[legal_model] def nameBan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 118 "2"
       "未经国务院证券监督管理机构批准，任何单位和个人不得以证券公司名义开展证券业务活动。"
     methods := [.literal]
     conclusion := "名义和业务须同时具备，未经批准才命中此禁令。"
     scopeNote := "不以已经成立证券公司为条件。"
     externalFacts := ["是否获该机构批准、是否使用证券公司名义、是否开展证券业务。"] },
   fun approved named active => approved.not.and (named.and active)⟩

theorem securities_name_ban_cases (a n b : FactStatus) :
    nameBan.expected a n b =
      if a = .established ∨ n = .negated ∨ b = .negated then .negated
      else if a = .negated ∧ n = .established ∧ b = .established then .established
      else .undetermined := by
  cases a <;> cases n <;> cases b <;> decide

/-- 后续规则仅评价证券公司。主体不符或未核不作实体判断。 -/
@[legal_model] def forFirm (firm result : FactStatus) : FactStatus :=
  if firm = .established then result else .undetermined

/-- 第119条第3款首句。针对已向法定机关提出的申请，从领取营业执照起计。 -/
@[legal_model] def filingTime : LegalModel (FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 119 "3"
       "证券公司应当自领取营业执照之日起十五日内，向国务院证券监督管理机构申请经营证券业务许可证。"
     methods := [.literal]
     conclusion := "十五日内包括届满日。核申请时间，不核发证时间。"
     scopeNote := "仅查已提出申请的时限，不从缺值推定未申请。"
     externalFacts := ["证券公司身份、自领照至申请依法计入的日数。起算、顺延及先后顺序未核或矛盾时不给日数。"] },
   fun firm days => forFirm firm (match days with
     | none => .undetermined
     | some d => if d ≤ 15 then .established else .negated)⟩

theorem securities_filing_day_cases (f : FactStatus) (d : Nat) :
    filingTime.expected f (some d) =
      if f ≠ .established then .undetermined
      else if 16 ≤ d then .negated else .established := by
  cases f <;> simp [filingTime, forFirm]
  split <;> split <;> first | rfl | omega

theorem securities_filing_missing (f : FactStatus) :
    filingTime.expected f none = .undetermined := by cases f <;> rfl

theorem securities_filing_endpoints (d : Nat) (h : 14 ≤ d) (k : d ≤ 16) :
    (filingTime.expected .established (some d) = .established ↔ d = 14 ∨ d = 15) ∧
    (filingTime.expected .established (some d) = .negated ↔ d = 16) := by
  rw [securities_filing_day_cases]
  simp
  omega

/-- 无证禁令与申请及时性分别核定。 -/
@[legal_model] def unlicensed : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 119 "3"
       "未取得经营证券业务许可证，证券公司不得经营证券业务。"
     methods := [.literal]
     conclusion := "仅申请尚不满足取得许可证的要求。"
     scopeNote := "核实际经营是否命中无证禁令。"
     externalFacts := ["证券公司身份、经营时已取得经营证券业务许可证、实际经营证券业务。"] },
   fun firm licensed active => forFirm firm (licensed.not.and active)⟩

theorem securities_unlicensed_cases (f l b : FactStatus) :
    unlicensed.expected f l b =
      if f ≠ .established then .undetermined
      else if l = .established ∨ b = .negated then .negated
      else if l = .negated ∧ b = .established then .established else .undetermined := by
  cases f <;> cases l <;> cases b <;> decide

/-- 第120条第1款只取第5项，核准须具体覆盖融资融券。 -/
@[legal_model] def marginEntry : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 120 "1"
       "经国务院证券监督管理机构核准，取得经营证券业务许可证，证券公司可以经营下列部分或者全部证券业务："
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 120 "1.5" "（五）证券融资融券；",
       .relatedProvision, "只核此项业务的准入。"⟩]
     methods := [.literal]
     conclusion := "部分核准不当然覆盖融资融券，须另查本项核准与持证。"
     scopeNote := "只查本款准入条件，不评价具体交易。"
     externalFacts := ["证券公司身份、本项获核准、已取得经营证券业务许可证。"] },
   fun firm cleared licensed => forFirm firm (cleared.and licensed)⟩

theorem securities_margin_entry_cases (f c l : FactStatus) :
    marginEntry.expected f c l =
      if f ≠ .established then .undetermined
      else if c = .negated ∨ l = .negated then .negated
      else if c = .established ∧ l = .established then .established else .undetermined := by
  cases f <;> cases c <;> cases l <;> decide

/-- 末日申请后、尚未领证即经营。即使本项已经核准也不能替代许可证。 -/
theorem securities_timely_but_unlicensed (c : FactStatus) :
    filingTime.expected .established (some 15) = .established ∧
    unlicensed.expected .established .negated .established = .established ∧
    marginEntry.expected .established c .negated = .negated := by cases c <;> decide

/-- 第123条第2款的两种关系可并存。 -/
@[legal_model, legal_non_action] inductive Relation where
  | shareholder
  | affiliate
  deriving DecidableEq

@[legal_model] def recipients : LegalModel (List Relation) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 123 "2"
       "不得为其股东或者股东的关联人提供融资或者担保。"
     methods := [.literal]
     conclusion := "任一关系成立即属所列对象。"
     scopeNote := "关联人相对于该公司股东判断。" },
   [.shareholder, .affiliate]⟩

@[legal_model] def recipientTerms : LegalModel.EnumerationMapping recipients where
  entries := [("其股东", [.shareholder]), ("股东的关联人", [.affiliate])]

/-- 两类拟提供的利益。 -/
@[legal_model, legal_non_action] inductive Benefit where
  | financing
  | guarantee
  deriving DecidableEq

@[legal_model] def benefits : LegalModel (List Benefit) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 123 "2" "提供融资或者担保。"
     methods := [.literal]
     conclusion := "融资与担保各自受限，无须同时提供。"
     scopeNote := "只列受限利益类别，客户例外另核。" },
   [.financing, .guarantee]⟩

@[legal_model] def benefitTerms : LegalModel.EnumerationMapping benefits where
  entries := [("融资", [.financing]), ("担保", [.guarantee])]

/-- 是否属于本款对象。 -/
@[legal_model] def related (facts : Relation → FactStatus) : FactStatus :=
  recipients.expected.foldr (fun r rest => (facts r).or rest) .negated

/-- 对同一对象分别询问拟提供的融资及另行提供的担保是否受禁。
客户身份、该笔融资属于融资融券、符合规定分别核实。 -/
@[legal_model] def relatedRestrictions :
    LegalModel (FactStatus → (Relation → FactStatus) → FactStatus → FactStatus →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 123 "2"
       "证券公司除依照规定为其客户提供融资融券外，不得为其股东或者股东的关联人提供融资或者担保。"
     methods := [.literal]
     conclusion := "例外只及该笔合规客户融资融券，不能凭客户身份解除另笔担保禁令。"
     scopeNote := "分别输出融资和独立担保禁令。不判断担保是否构成融资融券业务的一部分。"
     externalFacts := ["证券公司身份、两种关系、客户身份、融资融券属性、该笔业务符合规定。"] },
   fun firm facts client margin compliant =>
     let target := related facts
     let exception := client.and (margin.and compliant)
     let check := fun (kind : Benefit) =>
       if kind ∈ benefits.expected then
         forFirm firm (if kind = .financing then target.and exception.not else target)
       else .undetermined
     (check .financing, check .guarantee)⟩

theorem securities_related_recipient (r : Relation → FactStatus) :
    related r =
      if r .shareholder = .established ∨ r .affiliate = .established then .established
      else if r .shareholder = .negated ∧ r .affiliate = .negated then .negated
      else .undetermined := by
  simp only [related, recipients, List.foldr]
  cases r .shareholder <;> cases r .affiliate <;> decide

theorem securities_related_exclusion (r : Relation → FactStatus) (c m p : FactStatus) :
    (relatedRestrictions.expected .established r c m p).1 =
      if related r = .negated ∨ (c = .established ∧ m = .established ∧ p = .established)
      then .negated
      else if related r = .established ∧ (c = .negated ∨ m = .negated ∨ p = .negated)
      then .established else .undetermined := by
  simp [relatedRestrictions, benefits, forFirm]
  cases related r <;> cases c <;> cases m <;> cases p <;> decide

theorem securities_separate_guarantee (r : Relation → FactStatus) (c m p : FactStatus) :
    (relatedRestrictions.expected .established r c m p).2 =
      if r .shareholder = .established ∨ r .affiliate = .established then .established
      else if r .shareholder = .negated ∧ r .affiliate = .negated then .negated
      else .undetermined := securities_related_recipient r

theorem securities_related_outside (f : FactStatus) (h : f ≠ .established)
    (r : Relation → FactStatus) (c m p : FactStatus) :
    relatedRestrictions.expected f r c m p = (.undetermined, .undetermined) := by
  simp [relatedRestrictions, benefits, forFirm, h]

example : relatedRestrictions.expected .established
    (fun r => if r = .affiliate then .established else .undetermined)
    .established .established .established = (.negated, .established) := by decide

/-- 第128条第2款列出的业务类别。 -/
@[legal_model, legal_non_action] inductive Business where
  | brokerage
  | underwriting
  | proprietary
  | marketMaking
  | assetManagement
  deriving DecidableEq

@[legal_model] def segregated : LegalModel (List Business) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 128 "2"
       "证券公司必须将其证券经纪业务、证券承销业务、证券自营业务、证券做市业务和证券资产管理业务分开办理，不得混合操作。"
     methods := [.literal]
     conclusion := "逐对检查所列不同业务，任意两类不得混合。"
     scopeNote := "仅查列明业务之间的隔离。" },
   [.brokerage, .underwriting, .proprietary, .marketMaking, .assetManagement]⟩

@[legal_model] def businessTerms : LegalModel.EnumerationMapping segregated where
  entries := [("证券经纪业务", [.brokerage]), ("证券承销业务", [.underwriting]),
    ("证券自营业务", [.proprietary]), ("证券做市业务", [.marketMaking]),
    ("证券资产管理业务", [.assetManagement])]

/-- 两笔操作的类别各自核实。分别输出跨类分办义务和混合操作命中情况。 -/
@[legal_model] def separation :
    LegalModel (FactStatus → Option Business → Option Business → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := segregated.reading.source
     methods := [.literal]
     conclusion := "类别不同即须分办，混合操作才命中所查禁令。"
     scopeNote := "同类不构成本款所查跨类组合。类别缺证或无法归入时保留未定。"
     externalFacts := ["证券公司身份、两笔操作所属类别、是否混合操作。"] },
   fun firm a b mixed =>
     let duty := match a, b with
       | some x, some y => FactStatus.ofBool ((segregated.expected.erase x).contains y)
       | _, _ => FactStatus.undetermined
     (forFirm firm duty, forFirm firm (duty.and mixed))⟩

theorem securities_business_pairs (a b : Business) (m : FactStatus) :
    separation.expected .established (some a) (some b) m =
      if a = b then (.negated, .negated) else (.established, m) := by
  cases a <;> cases b <;> cases m <;> decide

theorem securities_business_missing (b : Option Business) (m : FactStatus) :
    let result : FactStatus × FactStatus :=
      (.undetermined, if m = .negated then .negated else .undetermined)
    separation.expected .established none b m = result ∧
    separation.expected .established b none m = result := by
  cases b <;> cases m <;> exact ⟨rfl, rfl⟩

theorem securities_separation_outside (f : FactStatus) (h : f ≠ .established)
    (a b : Option Business) (m : FactStatus) :
    separation.expected f a b m = (.undetermined, .undetermined) := by
  simp [separation, forFirm, h]

/-- 第129条第3款。所查行为为借给他人使用，账户性质另核。 -/
@[legal_model] def accountLoan : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 129 "3"
       "证券公司不得将其自营账户借给他人使用。"
     methods := [.literal]
     conclusion := "须是本公司的自营账户且已借给他人使用，不以跨业务混合为条件。"
     scopeNote := "只核本款禁令，不评价其他账户。"
     externalFacts := ["证券公司身份、账户是否为其自营账户、是否借给他人使用。"] },
   fun firm own lent => forFirm firm (own.and lent)⟩

theorem securities_account_cases (f a l : FactStatus) :
    accountLoan.expected f a l =
      if f ≠ .established then .undetermined
      else if a = .negated ∨ l = .negated then .negated
      else if a = .established ∧ l = .established then .established else .undetermined := by
  cases f <;> cases a <;> cases l <;> decide

theorem securities_unmixed_account_loan (b : Business) (h : b ≠ .proprietary) :
    separation.expected .established (some .proprietary) (some b) .negated =
      (.established, .negated) ∧
    accountLoan.expected .established .established .established = .established := by
  rw [securities_business_pairs]
  simp [Ne.symm h, accountLoan, forFirm]
  <;> rfl

-- 依原文顺序锁定每一主引及辅引位置。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [nameBan.reading, filingTime.reading, unlicensed.reading, marginEntry.reading,
      recipients.reading, benefits.reading, relatedRestrictions.reading, segregated.reading,
      separation.reading, accountLoan.reading].map
      (fun r => (pos r.source, r.supporting.map (fun s => pos s.source))) =
    [((118, "2"), []), ((119, "3"), []), ((119, "3"), []),
     ((120, "1"), [(120, "1.5")]), ((123, "2"), []), ((123, "2"), []),
     ((123, "2"), []), ((128, "2"), []), ((128, "2"), []), ((129, "3"), [])] := by rfl

end CnLaw.Semantics.SecuritiesCompany.BusinessControls
