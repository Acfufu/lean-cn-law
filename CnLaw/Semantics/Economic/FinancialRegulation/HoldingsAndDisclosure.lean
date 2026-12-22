import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》持股变动与信息披露
2019-12-28 修订，2020-03-01 施行。第53、63、64、79、80、81条选段。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html

先查公开前的行为限制，再查投资者首次增持与公告，最后查同一公司不同证券的报告。
三态分别表示所查要件成立、已否和未决。主体范围外不作个案处置。
-/

namespace CnLaw.Semantics.HoldingsAndDisclosure
open CnLaw CnLaw.Organization
open FactStatus

/-- 身份可以重合。 -/
@[legal_model, legal_non_action] inductive InsiderBasis where
  | informed | illicit
  deriving DecidableEq

@[legal_model] def insiderPersons : LegalModel (List InsiderBasis) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 53 "1"
        "证券交易内幕信息的知情人和非法获取内幕信息的人"
     methods := [.literal]
     conclusion := "两类主体分别受约束，无须兼具两种身份。"
     scopeNote := "仅列本款主体，知情人资格另核。" }, [.informed, .illicit]⟩

@[legal_model] def insiderTerms : LegalModel.EnumerationMapping insiderPersons where
  entries := [("证券交易内幕信息的知情人", [.informed]), ("非法获取内幕信息的人", [.illicit])]

/-- 第二项输入是所查时点是否仍在该内幕信息公开前。 -/
@[legal_model] def insiderBar : LegalModel ((InsiderBasis → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 53 "1"
        "证券交易内幕信息的知情人和非法获取内幕信息的人，在内幕信息公开前，不得买卖该公司的证券，或者泄露该信息，或者建议他人买卖该证券。"
     methods := [.literal]
     conclusion := "任一身份即可。在公开前，买卖本公司证券、泄露该信息、建议他人买卖该证券均受本款禁止。"
     scopeNote := "仅查第一款共同禁令的适用，不推断已实施行为。收购另有规定时另查第二款。"
     externalFacts := ["知情人身份、非法获取、公开时点及信息对应关系。"] },
   fun f beforePublic =>
     if (insiderPersons.expected.map f).foldr FactStatus.or negated = established then beforePublic else undetermined⟩

theorem insider_bar_scope (f : InsiderBasis → FactStatus) (b : FactStatus) :
    insiderBar.expected f b =
      if f .informed = established ∨ f .illicit = established then b else undetermined := by
  simp only [insiderBar, insiderPersons, List.map, List.foldr]
  cases f .informed <;> cases f .illicit <;> rfl

/-- 第一项仅作要件合取。第二项才是核对证据一致性后的个案结论。 -/
@[legal_model] def insiderDamages :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 53 "3"
        "内幕交易行为给投资者造成损失的，应当依法承担赔偿责任。"
     methods := [.literal]
     conclusion := "赔偿要求有内幕交易行为且该行为造成投资者损失。仅处于禁令期间不足以认定赔偿。"
     scopeNote := "因果关系肯定而行为或损失已否时，证据矛盾，个案未决。仅查本款，不计算赔偿额。"
     externalFacts := ["行为定性、投资者损失及损失归因。"] },
   fun conduct loss caused =>
     let test := conduct.and (loss.and caused)
     let conflict := caused = established ∧ (conduct = negated ∨ loss = negated)
     (test, if conflict then undetermined else test)⟩

theorem insider_loss_test (c l a : FactStatus) :
    ((insiderDamages.expected c l a).1 = established ↔
      c = established ∧ l = established ∧ a = established) ∧
    ((insiderDamages.expected c l a).1 = negated ↔
      c = negated ∨ l = negated ∨ a = negated) := by
  cases c <;> cases l <;> cases a <;> decide

theorem insider_causation_conflict (c l a : FactStatus) :
    (insiderDamages.expected c l a).2 =
      if a = established ∧ (l = negated ∨ c = negated) then undetermined
      else (insiderDamages.expected c l a).1 := by
  cases c <;> cases l <;> cases a <;> rfl

example : insiderDamages.expected established negated established =
    (negated, undetermined) := by decide

/-- 同一上市公司一次交易所增持。分母为已发行有表决权股份总数，交易前后不变。
分子均为本人或依法合并计算并去重后的有表决权股数。 -/
@[legal_model] structure HoldingStep where
  total : Nat
  prior : Nat
  current : Nat

@[legal_model] def firstCrossing : LegalModel (Option HoldingStep → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 63 "1"
        "通过证券交易所的证券交易，投资者持有或者通过协议、其他安排与他人共同持有一个上市公司已发行的有表决权股份达到百分之五时，应当在该事实发生之日起三日内，向国务院证券监督管理机构、证券交易所作出书面报告，通知该上市公司，并予公告，在上述期限内不得再行买卖该上市公司的股票，但国务院证券监督管理机构规定的情形除外。"
     methods := [.literal]
     conclusion := "从低于百分之五增至恰好或越过该线即达到。以股数交叉相乘，避免比例舍入。"
     scopeNote := "只查首次上穿。分母变化、减持和后续变动不代入本次增持。"
     externalFacts := ["交易所交易、首次增持场景、协议或其他安排下的合并范围和股数。"] },
   fun step => match step with
   | none => undetermined
   | some s =>
     if s.total = 0 ∨ s.current > s.total ∨ s.prior > s.current then undetermined
     else ofBool (decide (20 * s.prior < s.total ∧ s.total ≤ 20 * s.current))⟩

theorem voting_crossing_exact (t p c : Nat) :
    firstCrossing.expected (some ⟨t,p,c⟩) =
      if 0 < t ∧ p ≤ c ∧ c ≤ t then
        if 100 * p < 5 * t ∧ 5 * t ≤ 100 * c then established else negated
      else undetermined := by
  simp only [firstCrossing]
  by_cases h : 20 * p < t ∧ t ≤ 20 * c
  · simp only [h]
    repeat' split
    all_goals first | rfl | omega
  · simp only [h, decide_false]
    repeat' split
    all_goals first | rfl | omega

theorem voting_share_neighbors (k : Nat) (h : 0 < k) :
    firstCrossing.expected (some ⟨20*k,0,k-1⟩) = negated ∧
    firstCrossing.expected (some ⟨20*k,0,k⟩) = established ∧
    firstCrossing.expected (some ⟨20*k,0,k+1⟩) = established ∧
    firstCrossing.expected (some ⟨20*k,k,k+1⟩) = negated := by
  simp only [voting_crossing_exact]
  repeat' split
  all_goals first | exact ⟨rfl,rfl,rfl,rfl⟩ | omega

/-- 第一项是三日内书面报告、通知及公告义务的发生，第二项是观察时点的再交易禁令。
日数由事实发生起依法计入，0 表示当时，例外专指监管机构规定的禁买卖例外。 -/
@[legal_model] def crossingEffects :
    LegalModel (Option HoldingStep → Option Nat → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := firstCrossing.reading.source
     methods := [.literal]
     conclusion := "向监管机构和交易所书面报告、通知公司并公告的义务不因禁买卖例外消失。三日内包括第三日。"
     scopeNote := "只核首次达到后的义务发生及再交易限制，不判报告是否履行。"
     externalFacts := ["依法计入日数、起算及顺延、监管例外。"] },
   fun step days exempt =>
     let due := firstCrossing.expected step
     let window := match days with
       | none => undetermined
       | some d => ofBool (decide (d ≤ 3))
     (due, if due = undetermined then undetermined else due.and (window.and exempt.not))⟩

theorem crossing_ban_window (s : Option HoldingStep) (d : Nat) (e : FactStatus) :
    crossingEffects.expected s (some d) e =
      (firstCrossing.expected s,
       if firstCrossing.expected s = undetermined then undetermined
       else if 4 ≤ d ∨ e = established then negated
       else if e = negated then firstCrossing.expected s
       else if firstCrossing.expected s = negated then negated else undetermined) := by
  by_cases h : d ≤ 3
  · have hn : ¬4 ≤ d := by omega
    simp only [crossingEffects, h, hn, decide_true]
    cases firstCrossing.expected s <;> cases e <;> rfl
  · have hn : 4 ≤ d := by omega
    simp only [crossingEffects, h, hn, decide_false]
    cases firstCrossing.expected s <;> cases e <;> rfl

theorem crossing_missing_evidence (s : Option HoldingStep) (d : Option Nat) (e : FactStatus) :
    firstCrossing.expected none = undetermined ∧
    crossingEffects.expected none d e =
      (undetermined, undetermined) ∧
    crossingEffects.expected s none e =
      (firstCrossing.expected s, if firstCrossing.expected s = undetermined then undetermined
        else if e = established ∨ firstCrossing.expected s = negated
        then negated else undetermined) := by
  refine ⟨rfl, ?_, ?_⟩
  · rfl
  · simp only [crossingEffects]
    cases firstCrossing.expected s <;> cases e <;> rfl

theorem crossing_third_day (s : Option HoldingStep) (h : firstCrossing.expected s = established) :
    crossingEffects.expected s (some 2) negated = (established, established) ∧
    crossingEffects.expected s (some 3) negated = (established, established) ∧
    crossingEffects.expected s (some 4) negated = (established, negated) ∧
    crossingEffects.expected s (some 3) established = (established, negated) := by
  simp only [crossingEffects, h]
  exact ⟨rfl,rfl,rfl,rfl⟩

/-- 公告中区分持股人与所持股票，名称相同也不能替代另一栏。 -/
@[legal_model, legal_non_action] inductive NoticeField where
  | holderName | domicile | stockName | quantity
  deriving DecidableEq

@[legal_model] def holderFields : LegalModel (List NoticeField) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 64 "1.1"
        "（一）持股人的名称、住所；"
     methods := [.literal]
     conclusion := "持股人名称和住所均须列入。"
     scopeNote := "仅第一项。" }, [.holderName, .domicile]⟩

@[legal_model] def holderTerms : LegalModel.EnumerationMapping holderFields where
  entries := [("持股人的名称", [.holderName]), ("住所", [.domicile])]

@[legal_model] def stockFields : LegalModel (List NoticeField) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 64 "1.2"
        "（二）持有的股票的名称、数额；"
     methods := [.literal]
     conclusion := "股票名称和数额均须列入。"
     scopeNote := "仅第二项。" }, [.stockName, .quantity]⟩

@[legal_model] def stockTerms : LegalModel.EnumerationMapping stockFields where
  entries := [("持有的股票的名称", [.stockName]), ("数额", [.quantity])]

/-- 对已经认定依前条作出的公告，逐项核实前两项。 -/
@[legal_model] def noticeCheck : LegalModel ((NoticeField → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 64 "1"
        "依照前条规定所作的公告，应当包括下列内容："
     supporting := [⟨holderFields.reading.source, .relatedProvision, "持股人资料。"⟩,
       ⟨stockFields.reading.source, .relatedProvision, "持股标的资料。"⟩]
     methods := [.literal]
     conclusion := "前两项齐备要求四个栏目均有相应内容。"
     scopeNote := "仅核前两项，不判断第三、四项和整份公告合规性。"
     externalFacts := ["每一栏目是否具备。"] },
   fun has => FactStatus.all ((holderFields.expected ++ stockFields.expected).map has)⟩

theorem holdings_notice_complete (f : NoticeField → FactStatus) :
    noticeCheck.expected f = established ↔ ∀ k, f k = established := by
  rw [show noticeCheck.expected f = FactStatus.all [f .holderName, f .domicile,
    f .stockName, f .quantity] from rfl, all_eq_established_iff]
  constructor
  · intro h k
    cases k <;> apply h <;> simp
  · intro h x hx
    simp at hx
    rcases hx with rfl | rfl | rfl | rfl <;> apply h

theorem holdings_notice_incomplete (f : NoticeField → FactStatus) :
    noticeCheck.expected f = negated ↔ ∃ k, f k = negated := by
  have aux (a b : FactStatus) : a.and b = negated ↔ a = negated ∨ b = negated := by
    cases a <;> cases b <;> decide
  change FactStatus.all [f .holderName, f .domicile, f .stockName, f .quantity] = negated ↔ _
  simp only [FactStatus.all, aux]
  constructor
  · rintro (h|h|h|h|h)
    · exact ⟨_,h⟩
    · exact ⟨_,h⟩
    · exact ⟨_,h⟩
    · exact ⟨_,h⟩
    · contradiction
  · rintro ⟨k,h⟩
    cases k <;> simp [h]

/-- 按同一公司分别核实上市身份、公司债券上市交易及股票在获批其他全国性场所交易。 -/
@[legal_model, legal_non_action] inductive CompanyBasis where
  | listed | listedBonds | otherNationalStock
  deriving DecidableEq

@[legal_model] def regularIssuers : LegalModel (List CompanyBasis) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 79 "1"
        "上市公司、公司债券上市交易的公司、股票在国务院批准的其他全国性证券交易场所交易的公司"
     methods := [.literal]
     conclusion := "任一身份均可纳入定期报告义务主体。"
     scopeNote := "类别可重合，其他场所须满足批准及全国性要求。" },
   [.listed, .listedBonds, .otherNationalStock]⟩

@[legal_model] def regularTerms : LegalModel.EnumerationMapping regularIssuers where
  entries := [("上市公司", [.listed]), ("公司债券上市交易的公司", [.listedBonds]),
    ("股票在国务院批准的其他全国性证券交易场所交易的公司", [.otherNationalStock])]

/-- 第一项查主体范围，第二项查年度财务会计报告审计要求是否满足。 -/
@[legal_model] def annualAudit :
    LegalModel ((CompanyBasis → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 79 "1.1"
        "（一）在每一会计年度结束之日起四个月内，报送并公告年度报告，其中的年度财务会计报告应当经符合本法规定的会计师事务所审计；"
     supporting := [⟨regularIssuers.reading.source, .relatedProvision, "定期报告义务主体。"⟩]
     methods := [.literal]
     conclusion := "年度财务会计报告须已审计，且承办会计师事务所符合本法规定。"
     scopeNote := "仅核年度报告内的审计要求，不核报送和公告期限。"
     externalFacts := ["各主体资格、实际审计及承办机构资格。"] },
   fun f audited qualified =>
     let covered := (regularIssuers.expected.map f).foldr FactStatus.or negated
     (covered, if covered = established then audited.and qualified else undetermined)⟩

theorem annual_issuer_range (f : CompanyBasis → FactStatus) (a q : FactStatus) :
    ((annualAudit.expected f a q).1 = established ↔ ∃ k, f k = established) ∧
    ((annualAudit.expected f a q).1 = negated ↔ ∀ k, f k = negated) := by
  have aux (x y : FactStatus) : x.or y = established ↔ x = established ∨ y = established := by
    cases x <;> cases y <;> decide
  let b := (f .listed).or ((f .listedBonds).or ((f .otherNationalStock).or negated))
  change (b = established ↔ _) ∧ (b = negated ↔ _)
  simp only [b, aux, or_eq_negated_iff]
  constructor
  · constructor
    · rintro (h|h|h|h)
      · exact ⟨_,h⟩
      · exact ⟨_,h⟩
      · exact ⟨_,h⟩
      · contradiction
    · rintro ⟨k,h⟩
      cases k <;> simp [h]
  · constructor
    · rintro ⟨x,y,z,_⟩ k
      cases k <;> assumption
    · exact fun h => ⟨h _,h _,h _,trivial⟩

theorem annual_audit_result (f : CompanyBasis → FactStatus) (a q : FactStatus) :
    (annualAudit.expected f a q).2 =
      if (annualAudit.expected f a q).1 = established then
        if a = negated ∨ q = negated then negated
        else if a = established ∧ q = established then established else undetermined
      else undetermined := by
  simp only [annualAudit]
  cases a <;> cases q <;> rfl

/-- 同一事件分别核定股票与债券的价格影响。otherMajor 仅指所选列举以外的重大事件依据。
investorsKnow 指相应投资者已得知，不等同于内幕信息已公开。 -/
@[legal_model] structure EventEvidence where
  otherMajor : FactStatus
  priceImpactPossible : FactStatus
  investorsKnow : FactStatus

/-- 返回主体范围与立即报送临时报告并公告的义务。 -/
@[legal_model] def stockReport :
    LegalModel ((CompanyBasis → FactStatus) → FactStatus → FactStatus → EventEvidence →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 80 "1"
        "发生可能对上市公司、股票在国务院批准的其他全国性证券交易场所交易的公司的股票交易价格产生较大影响的重大事件，投资者尚未得知时，公司应当立即将有关该重大事件的情况向国务院证券监督管理机构和证券交易场所报送临时报告，并予公告，说明事件的起因、目前的状态和可能产生的法律后果。"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 80 "2.5"
        "（五）公司发生重大亏损或者重大损失；", .relatedProvision, "重大亏损和重大损失各为独立事由。"⟩]
     methods := [.literal]
     conclusion := "上市或股票在指定其他全国性场所交易的公司，重大事件可能较大影响股价且投资者尚未知悉时，须立即向证券监管机构和交易场所报送并公告。"
     scopeNote := "只判断义务触发。其他重大事件另行核定，不判断报告内容及实际履行。"
     externalFacts := ["公司身份、重大亏损、重大损失、其他重大事件依据、股价影响可能性和投资者知悉。"] },
   fun f deficit loss ev =>
     let issuer := (f .listed).or (f .otherNationalStock)
     let major := (deficit.or loss).or ev.otherMajor
     (issuer, if issuer = established then
       major.and (ev.priceImpactPossible.and ev.investorsKnow.not) else undetermined)⟩

theorem stock_report_scope (f : CompanyBasis → FactStatus) (d l : FactStatus) (v : EventEvidence) :
    stockReport.expected f d l v =
      (if f .listed = established ∨ f .otherNationalStock = established then
        (established, ((d.or l).or v.otherMajor).and (v.priceImpactPossible.and v.investorsKnow.not))
       else (if f .listed = negated ∧ f .otherNationalStock = negated then negated
             else undetermined, undetermined)) := by
  simp only [stockReport]
  cases f .listed <;> cases f .otherNationalStock <;> rfl

theorem stock_report_triggers (f : CompanyBasis → FactStatus) (d l : FactStatus) (v : EventEvidence)
    (h : f .listed = established ∨ f .otherNationalStock = established) :
    ((stockReport.expected f d l v).2 = established ↔
      (d = established ∨ l = established ∨ v.otherMajor = established) ∧
      v.priceImpactPossible = established ∧ v.investorsKnow = negated) ∧
    ((stockReport.expected f d l v).2 = negated ↔
      (d = negated ∧ l = negated ∧ v.otherMajor = negated) ∨
      v.priceImpactPossible = negated ∨ v.investorsKnow = established) := by
  rw [stock_report_scope, ite_eq_left h]
  have no (a b : FactStatus) : a.and b = negated ↔ a = negated ∨ b = negated := by
    cases a <;> cases b <;> decide
  have yes (a b : FactStatus) : a.or b = established ↔ a = established ∨ b = established := by
    cases a <;> cases b <;> decide
  simp only [no, yes, and_eq_established_iff, or_eq_negated_iff, or_assoc, and_assoc]
  cases v.investorsKnow <;> simp [FactStatus.not]

@[legal_model] def bondReport :
    LegalModel ((CompanyBasis → FactStatus) → FactStatus → EventEvidence → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 81 "1"
        "发生可能对上市交易公司债券的交易价格产生较大影响的重大事件，投资者尚未得知时，公司应当立即将有关该重大事件的情况向国务院证券监督管理机构和证券交易场所报送临时报告，并予公告，说明事件的起因、目前的状态和可能产生的法律后果。"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 81 "2.2"
        "（二）公司债券信用评级发生变化；", .relatedProvision, "信用评级变化不限定为下调。"⟩]
     methods := [.literal]
     conclusion := "上市交易公司债券发生评级变化或有其他重大事件，可能较大影响债券交易价格且投资者尚未知悉时，公司须立即向证券监管机构和交易场所报送并公告。"
     scopeNote := "仅判断该债券临时报告义务的触发，不用股票交易价格代替债券交易价格。"
     externalFacts := ["该公司债券上市交易、评级变化、其他重大事件依据、债券价格影响可能性和投资者知悉。"] },
   fun f rating ev =>
     (f .listedBonds, if f .listedBonds = established then
       (rating.or ev.otherMajor).and (ev.priceImpactPossible.and ev.investorsKnow.not)
       else undetermined)⟩

theorem bond_report_result (f : CompanyBasis → FactStatus) (r : FactStatus) (v : EventEvidence) :
    bondReport.expected f r v =
      (f .listedBonds, if f .listedBonds ≠ established then undetermined
       else if (r = negated ∧ v.otherMajor = negated) ∨ v.priceImpactPossible = negated ∨
         v.investorsKnow = established then negated
       else if (r = established ∨ v.otherMajor = established) ∧ v.priceImpactPossible = established ∧
         v.investorsKnow = negated then established else undetermined) := by
  obtain ⟨o,p,k⟩ := v
  simp only [bondReport]
  cases f .listedBonds
  · cases r <;> cases o <;> cases p <;> cases k <;> rfl
  · rfl
  · rfl

/-- 只有公司债券上市时，定期报告与债券临时报告可同时适用，股票报告仍在范围外。 -/
theorem bond_only_disclosure (a q d l o : FactStatus) (v : EventEvidence) :
    let f : CompanyBasis → FactStatus := fun k => ofBool (decide (k = .listedBonds))
    (annualAudit.expected f a q).1 = established ∧
    stockReport.expected f d l v = (negated, undetermined) ∧
    bondReport.expected f established ⟨o, established, negated⟩ = (established, established) := by
  cases o <;> exact ⟨rfl,rfl,rfl⟩

example : crossingEffects.expected (some ⟨100,4,5⟩) (some 3) established =
    (established, negated) := by decide

example : crossingEffects.expected (some ⟨100,4,5⟩) (some 3) undetermined =
    (established, undetermined) := by decide

/-- 按法条顺序锁定主引及辅引位置。 -/
example :
    let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    let refs := fun r : Interpretation.Reading LawSource.SourceText =>
      (pos r.source, r.supporting.map fun x => pos x.source)
    [refs insiderPersons.reading, refs insiderBar.reading, refs insiderDamages.reading, refs firstCrossing.reading,
     refs crossingEffects.reading, refs noticeCheck.reading, refs holderFields.reading,
     refs stockFields.reading, refs regularIssuers.reading, refs annualAudit.reading,
     refs stockReport.reading, refs bondReport.reading] =
    [((53,"1"),[]), ((53,"1"),[]), ((53,"3"),[]), ((63,"1"),[]), ((63,"1"),[]),
     ((64,"1"),[(64,"1.1"),(64,"1.2")]), ((64,"1.1"),[]), ((64,"1.2"),[]),
     ((79,"1"),[]), ((79,"1.1"),[(79,"1")]), ((80,"1"),[(80,"2.5")]),
     ((81,"1"),[(81,"2.2")])] := by rfl

end CnLaw.Semantics.HoldingsAndDisclosure
