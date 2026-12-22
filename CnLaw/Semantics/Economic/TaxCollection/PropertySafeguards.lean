import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国税收征收管理法》税基调整与财产保障
2015-04-24 修正施行，第36、41、46、47、49条及第50条第2款。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html

先核关联交易，再区分措施主体、担保告知、扣押查封文书、处分前报告和行权后果。
逐笔判断。事实冲突先记未定；否定只针对所问条件，不能推出免责或完整授权。
-/

namespace CnLaw.Semantics.TaxCollection.PropertySafeguards
open CnLaw CnLaw.Organization

/-- 同一笔关联业务的独立交易定价义务与税务机关合理调整权。 -/
@[legal_model] def pricing :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 36 "1"
       "企业或者外国企业在中国境内设立的从事生产、经营的机构、场所与其关联企业之间的业务往来，应当按照独立企业之间的业务往来收取或者支付价款、费用；不按照独立企业之间的业务往来收取或者支付价款、费用，而减少其应纳税的收入或者所得额的，税务机关有权进行合理调整。"
     methods := [.literal]
     conclusion := "定价义务不以税基减少为前提。调整须偏离独立交易且因此减少应税收入或所得额。"
     scopeNote := "仅核本条主体。已否定偏离却确认由偏离致减时，调整权待核。不算调整额。"
     externalFacts := ["企业或条定外国企业境内生产经营机构、场所资格", "关联业务往来",
       "收付价款或费用偏离独立交易", "由此造成应税收入或所得额减少"] },
   fun eligible related deviation loss =>
     if eligible = .established then
       (related, if deviation = .negated ∧ loss = .established then .undetermined
                 else related.and (deviation.and loss))
     else (.undetermined, .undetermined)⟩

theorem taxPricing_adjustment (s r d l : FactStatus) :
    ((pricing.expected s r d l).2 = .established ↔
      s = .established ∧ r = .established ∧ d = .established ∧ l = .established) ∧
    ((pricing.expected s r d l).2 = .negated ↔
      s = .established ∧ ¬ (d = .negated ∧ l = .established) ∧
      (r = .negated ∨ d = .negated ∨ l = .negated)) := by
  cases s <;> cases r <;> cases d <;> cases l <;> decide

theorem taxPricing_duty (s r d l : FactStatus) :
    (pricing.expected s r d l).1 = (if s = .established then r else .undetermined) := by
  cases s <;> rfl

/-- 只问第41条的主体禁令是否命中。不能据此判断具体保全或执行是否合法。 -/
@[legal_model] def reservedPower : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 41 "1"
       "本法第三十七条、第三十八条、第四十条规定的采取税收保全措施、强制执行措施的权力，不得由法定的税务机关以外的单位和个人行使。"
     methods := [.literal]
     conclusion := "任一所指权力由法定税务机关以外的单位或个人行使，即命中禁止。"
     scopeNote := "不审查被引各条启动条件。协助执行不当然是行使权力。"
     externalFacts := ["是否行使本条所指保全权、强制执行权", "行使者是否为法定税务机关"] },
   fun preservation enforcement authority => (preservation.or enforcement).and authority.not⟩

theorem taxReserved_prohibition (p e a : FactStatus) :
    (reservedPower.expected p e a = .established ↔
      (p = .established ∨ e = .established) ∧ a = .negated) ∧
    (reservedPower.expected p e a = .negated ↔
      (p = .negated ∧ e = .negated) ∨ a = .established) := by
  cases p <;> cases e <;> cases a <;> decide

/-- 逐一核对担保关系。第一项针对纳税人，第二项针对对应抵押权人或质权人。 -/
@[legal_model] def securityNotice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 46 "1"
       "纳税人有欠税情形而以其财产设定抵押、质押的，应当向抵押权人、质权人说明其欠税情况。抵押权人、质权人可以请求税务机关提供有关的欠税情况。"
     methods := [.literal]
     conclusion := "纳税人以自己财产设定抵押或质押且欠税，须向相应权利人说明。请求查询不以已知欠税为条件。"
     scopeNote := "按同一相对人核定权利人身份。请求权不推导答复义务或查询结果。"
     externalFacts := ["设保人纳税人身份", "欠税", "是否以其自身财产设保",
       "相对人是否就该笔担保取得抵押权、质权"] },
   fun taxpayer debt own mortgage pledge =>
     let holder := mortgage.or pledge
     (if taxpayer = .established then (debt.and own).and holder else .undetermined,
      if holder = .established then .established else .undetermined)⟩

theorem taxSecurity_disclosure (t d o m p : FactStatus) :
    ((securityNotice.expected t d o m p).1 = .established ↔
      t = .established ∧ d = .established ∧ o = .established ∧
      (m = .established ∨ p = .established)) ∧
    ((securityNotice.expected t d o m p).1 = .negated ↔
      t = .established ∧ (d = .negated ∨ o = .negated ∨
        (m = .negated ∧ p = .negated))) := by
  cases t <;> cases d <;> cases o <;> cases m <;> cases p <;> decide

theorem taxSecurity_inquiry (t d o m p : FactStatus) :
    (securityNotice.expected t d o m p).2 =
      (if m = .established ∨ p = .established then .established else .undetermined) := by
  cases m <;> cases p <;> rfl

/-- 核对扣押时应开收据、查封时应开清单，以及各自应开而未开的情形。 -/
@[legal_model] def documents :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      (FactStatus × FactStatus) × (FactStatus × FactStatus)) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 47 "1"
       "税务机关扣押商品、货物或者其他财产时，必须开付收据；查封商品、货物或者其他财产时，必须开付清单。"
     methods := [.literal]
     conclusion := "扣押与查封各自触发相应文书义务，开付另一种文书不能替代。"
     scopeNote := "限税务机关对商品、货物或其他财产采取的措施。不推断措施有效性。"
     externalFacts := ["税务机关身份", "扣押、查封分别是否发生", "相应时点是否开付收据、清单"] },
   fun tax seized sealed receipt inventory =>
     if tax = .established then
       ((seized, seized.and receipt.not), (sealed, sealed.and inventory.not))
     else ((.undetermined, .undetermined), (.undetermined, .undetermined))⟩

theorem taxDocuments_receipt (s c r i : FactStatus) :
    let out := (documents.expected .established s c r i).1
    out.1 = s ∧ (out.2 = .established ↔ s = .established ∧ r = .negated) ∧
      (out.2 = .negated ↔ s = .negated ∨ r = .established) := by
  cases s <;> cases r <;> cases c <;> cases i <;> decide

theorem taxDocuments_inventory (s c r i : FactStatus) :
    let out := (documents.expected .established s c r i).2
    out.1 = c ∧ (out.2 = .established ↔ c = .established ∧ i = .negated) ∧
      (out.2 = .negated ↔ c = .negated ∨ i = .established) := by
  cases c <;> cases i <;> cases s <;> cases r <;> decide

theorem taxDocuments_actor (t s c r i : FactStatus) (h : t ≠ .established) :
    documents.expected t s c r i =
      ((.undetermined, .undetermined), (.undetermined, .undetermined)) := by
  cases t <;> first | contradiction | rfl

/-- 欠税额以分计，未核定时不作零处理。实施细则第77、108条只限定欠税额。 -/
@[legal_model] def substantialDebt : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 49 "1"
       "欠缴税款数额较大的纳税人在处分其不动产或者大额资产之前，应当向税务机关报告。"
     methods := [.literal, .systematic]
     conclusion := "欠税达到五万元即满足数额条件，资产价值另核。"
     scopeNote := "仅作第49条欠税额判断。"
     supporting := [
       ⟨⟨⟨.pending "tax-collection-rules" "中华人民共和国税收征收管理法实施细则", "2016-02-06", 77, "1"⟩,
         "税收征管法第四十九条所称欠缴税款数额较大，是指欠缴税款５万元以上。"⟩,
         .companionNorm, "欠税额标准。"⟩,
       ⟨⟨⟨.pending "tax-collection-rules" "中华人民共和国税收征收管理法实施细则", "2016-02-06", 108, "1"⟩,
         "税收征管法及本细则所称“以上”、“以下”、“日内”、“届满”均含本数。"⟩,
         .companionNorm, "以上含本数。"⟩]
     externalFacts := ["所涉纳税人欠缴税款总额（分）。"] },
   fun amount => match amount with
     | none => .undetermined
     | some fen => if fen ≥ 5000000 then .established else .negated⟩

theorem taxDebt_threshold (n : Nat) :
    (substantialDebt.expected (some n) = .established ↔ 4999999 < n) ∧
    (substantialDebt.expected (some n) = .negated ↔ n ≤ 4999999) := by
  change ((if n ≥ 5000000 then FactStatus.established else .negated) = _ ↔ _) ∧
    ((if n ≥ 5000000 then FactStatus.established else .negated) = _ ↔ _)
  split <;> simp_all <;> omega

/-- 逐笔审查已发生的自身财产处分。第二项为应报告而未事先报告。
首次向税务机关报告相对处分的有序时点差为负才算在先；无时间证据另查是否根本未报。 -/
@[legal_model] def disposal :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus → FactStatus → Option Int →
      FactStatus × FactStatus) :=
  ⟨{ source := substantialDebt.reading.source
     methods := [.literal, .systematic]
     conclusion := "不动产与大额资产择一。应事前报告的，同时或事后首次报告仍未满足顺序要求。"
     scopeNote := "限已处分的纳税人。报告存在与时间证据矛盾时只保留义务判断。"
     externalFacts := ["纳税人资格、欠税金额（分）、不动产属性、大额资产属性",
       "是否向税务机关报告、首次报告相对处分的时点差（同一时间刻度）"] },
   fun taxpayer amount realty large filed offset =>
     let duty := (substantialDebt.expected amount).and (realty.or large)
     let missed : FactStatus := match offset with
       | none => if filed = .negated then .established else .undetermined
       | some k => if filed = .negated then .undetermined
                   else if k < 0 then .negated else .established
     if taxpayer = .established then (duty, duty.and missed)
     else (.undetermined, .undetermined)⟩

theorem taxDisposal_duty (n : Nat) (r l f : FactStatus) (k : Option Int) :
    (disposal.expected .established (some n) r l f k).1 =
      (if n ≤ 4999999 then .negated else r.or l) := by
  change FactStatus.and (if n ≥ 5000000 then .established else .negated) (r.or l) = _
  by_cases h : n ≥ 5000000
  · rw [ite_eq_left h, ite_eq_right (by omega), FactStatus.established_and]
  · rw [ite_eq_right h, ite_eq_left (by omega)]
    rfl

theorem taxDisposal_missingAmount (r l f : FactStatus) (k : Option Int) :
    (disposal.expected .established none r l f k).1 =
      (if r = .negated ∧ l = .negated then .negated else .undetermined) := by
  cases r <;> cases l <;> rfl

theorem taxDisposal_order (n : Nat) (h : 5000000 ≤ n) (l f : FactStatus) (k : Int) :
    (disposal.expected .established (some n) .established l f (some k)).2 =
      (if f = .negated then .undetermined else if k ≥ 0 then .established else .negated) := by
  simp only [disposal, substantialDebt, ge_iff_le, ite_eq_left h, ↓reduceIte]
  rw [show FactStatus.or .established l = .established by rfl, FactStatus.established_and,
    FactStatus.established_and]
  by_cases hk : k < 0
  · simp only [hk, show ¬ 0 ≤ k by omega, ↓reduceIte]
  · simp only [hk, show 0 ≤ k by omega, ↓reduceIte]

theorem taxDisposal_noTime (n : Nat) (h : 5000000 ≤ n) (r f : FactStatus) :
    (disposal.expected .established (some n) r .established f none).2 =
      (if f = .negated then .established else .undetermined) := by
  simp only [disposal, substantialDebt, ge_iff_le, ite_eq_left h, ↓reduceIte]
  rw [show FactStatus.or r .established = .established by cases r <;> rfl,
    FactStatus.established_and, FactStatus.established_and]

/-- 对所有财产及欠税证据，分别刻画可确认的漏报与可排除的漏报。
未能确定义务时，已证实事前报告仍足以排除漏报。 -/
theorem taxDisposal_omission (n : Option Nat) (r l f : FactStatus) (k : Option Int) :
    let out := disposal.expected .established n r l f k
    (out.2 = .established ↔ out.1 = .established ∧
      ((k = none ∧ f = .negated) ∨ (∃ i, k = some i ∧ 0 ≤ i ∧ f ≠ .negated))) ∧
    (out.2 = .negated ↔ out.1 = .negated ∨ (∃ i, k = some i ∧ i < 0 ∧ f ≠ .negated)) := by
  simp only [disposal, ↓reduceIte]
  generalize (substantialDebt.expected n).and (r.or l) = duty
  cases k with
  | none => cases duty <;> cases f <;> simp <;> decide
  | some i =>
    by_cases hi : i < 0
    · cases duty <;> cases f <;> simp [hi, show ¬ 0 ≤ i by omega] <;> decide
    · cases duty <;> cases f <;> simp [hi, show 0 ≤ i by omega] <;> decide

theorem taxDisposal_actor (t r l f : FactStatus) (n : Option Nat) (k : Option Int)
    (h : t ≠ .established) :
    disposal.expected t n r l f k = (.undetermined, .undetermined) := by
  cases t <;> first | contradiction | rfl

/-- 仅核第2款。分别问行权不免除规则是否及于该项未履行义务、该项应负责任。 -/
@[legal_model] def nonRelease :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 50 "2"
       "税务机关依照前款规定行使代位权、撤销权的，不免除欠缴税款的纳税人尚未履行的纳税义务和应承担的法律责任。"
     methods := [.literal]
     conclusion := "依法行使任一权利都不自行消灭未履行的纳税义务或应承担的法律责任。"
     scopeNote := "不判断行权依据、实际受偿或其他消灭事由。未命中本款不等于免除。"
     externalFacts := ["欠税纳税人身份", "税务机关依前款行使代位权、撤销权的事实分别核定",
       "所查纳税义务尚未履行、所查责任应由其承担"] },
   fun debtor subrogation revocation unpaid liable =>
     let exercised := subrogation.or revocation
     if debtor = .established then (exercised.and unpaid, exercised.and liable)
     else (.undetermined, .undetermined)⟩

theorem taxNonRelease_effects (s r u l : FactStatus) :
    let out := nonRelease.expected .established s r u l
    (out.1 = .established ↔ (s = .established ∨ r = .established) ∧ u = .established) ∧
    (out.1 = .negated ↔ (s = .negated ∧ r = .negated) ∨ u = .negated) ∧
    (out.2 = .established ↔ (s = .established ∨ r = .established) ∧ l = .established) ∧
    (out.2 = .negated ↔ (s = .negated ∧ r = .negated) ∨ l = .negated) := by
  cases s <;> cases r <;> cases u <;> cases l <;> decide

theorem taxNonRelease_actor (t s r u l : FactStatus) (h : t ≠ .established) :
    nonRelease.expected t s r u l = (.undetermined, .undetermined) := by
  cases t <;> first | contradiction | rfl

example : [4999999, 5000000, 5000001].map (fun n => substantialDebt.expected (some n)) =
    [.negated, .established, .established] := rfl

example : [-1, 0, 1].map (fun k =>
    (disposal.expected .established (some 5000000) .negated .established .established (some k)).2) =
    [.negated, .established, .established] := rfl

example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [pricing.reading, reservedPower.reading, securityNotice.reading, documents.reading,
     substantialDebt.reading, disposal.reading, nonRelease.reading].map
      (fun r => (loc r.source, r.supporting.map (fun s => loc s.source))) =
    [((36,"1"), []), ((41,"1"), []), ((46,"1"), []), ((47,"1"), []),
     ((49,"1"), [(77,"1"), (108,"1")]), ((49,"1"), []), ((50,"2"), [])] := rfl

end CnLaw.Semantics.TaxCollection.PropertySafeguards
