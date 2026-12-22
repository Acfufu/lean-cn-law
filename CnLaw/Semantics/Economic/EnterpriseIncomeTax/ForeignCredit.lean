import CnLaw.Kernel.LegalModel.Attributes
import Init.Omega

/-!
# 《中华人民共和国企业所得税法》境外所得税抵免

2018-12-29 修正版第23、24条。先问一笔境外所得能否走相应抵免途径，
再就同一抵免限额内已核准归集的税额，算本年可抵额和单笔以前年度可抵补额。
资格是三态，金额计算只收已经查清的非负整数分。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193018/content.html
-/

namespace CnLaw.Semantics.EnterpriseIncomeTax.ForeignCredit
open CnLaw CnLaw.Organization

/-- 已核定属于境外应税所得并有符合规定的境外已缴税额。
居民身份否定表示已核为非居民。机构、场所及实际联系均指同一企业、同一所得。
居民不要求有这种联系。两种身份都能通过时，未查清居民身份也不妨碍本项判断。 -/
@[legal_model] def direct : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_040", "2018-12-29"⟩ 23 "1"
       "企业取得的下列所得已在境外缴纳的所得税税额，可以从其当期应纳税额中抵免，抵免限额为该项所得依照本法规定计算的应纳税额；超过抵免限额的部分，可以在以后五个年度内，用每年度抵免限额抵免当年应抵税额后的余额进行抵补："
     supporting := [
       ⟨.inEdition ⟨"cn_05_040", "2018-12-29"⟩ 23 "1.1"
          "（一）居民企业来源于中国境外的应税所得；", .relatedProvision, "居民途径。"⟩,
       ⟨.inEdition ⟨"cn_05_040", "2018-12-29"⟩ 23 "1.2"
          "（二）非居民企业在中国境内设立机构、场所，取得发生在中国境外但与该机构、场所有实际联系的应税所得。",
          .relatedProvision, "非居民的两个附加条件。"⟩,
       ⟨.inEdition ⟨"cn_05_040", "2018-12-29"⟩ 2 "1"
          "企业分为居民企业和非居民企业。", .relatedProvision, "对本法企业按两种身份分别核对。"⟩]
     methods := [.literal, .systematic]
     conclusion := "居民可直接进入限额审查，非居民还需设有境内机构、场所且境外所得与之有实际联系。"
     scopeNote := "只查主体和联系。限来源于且发生在中国境外的应税所得，不能推断实际抵免金额。"
     externalFacts := ["企业身份、境内机构或场所、该笔境外所得的实际联系及境外完税事实。"] },
   fun resident office connected => resident.or (office.and connected)⟩

theorem direct_yes (r o c : FactStatus) :
    direct.expected r o c = .established ↔
      r = .established ∨ (o = .established ∧ c = .established) := by
  cases r <;> cases o <;> cases c <;> decide

theorem direct_no (r o c : FactStatus) :
    direct.expected r o c = .negated ↔
      r = .negated ∧ (o = .negated ∨ c = .negated) := by
  cases r <;> cases o <;> cases c <;> decide

theorem direct_pending (r o c : FactStatus) :
    direct.expected r o c = .undetermined ↔
      r ≠ .established ∧ (o ≠ .established ∨ c ≠ .established) ∧
      (r = .undetermined ∨ (o ≠ .negated ∧ c ≠ .negated)) := by
  cases r <;> cases o <;> cases c <;> decide

/-- 限外国企业分配的境外收益。确认间接抵免途径仅使相应实际负担部分可以归集。
控制关系按配套规定认定，两个途径指对同一家分配企业的直接控制与间接控制。 -/
@[legal_model] def indirect :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_040", "2018-12-29"⟩ 24 "1"
       "居民企业从其直接或者间接控制的外国企业分得的来源于中国境外的股息、红利等权益性投资收益，外国企业在境外实际缴纳的所得税税额中属于该项所得负担的部分，可以作为该居民企业的可抵免境外所得税税额，在本法第二十三条规定的抵免限额内抵免。"
     supporting := [⟨direct.reading.source, .relatedProvision, "仍适用第23条的限额。"⟩]
     methods := [.literal, .systematic]
     conclusion := "限居民企业的境外权益性投资收益。直接、间接控制任一成立即可，不能把外国企业全部税款计入。"
     scopeNote := "只判定收益能否进入间接抵免审查。未计算持股层级、比例及实际分摊额。"
     externalFacts := ["居民身份、外国企业分配的境外收益是否属权益性投资收益、直接及间接控制。"] },
   fun resident equity owns controls => (resident.and equity).and (owns.or controls)⟩

theorem indirect_yes (r e d i : FactStatus) :
    indirect.expected r e d i = .established ↔
      r = .established ∧ e = .established ∧ (d = .established ∨ i = .established) := by
  cases r <;> cases e <;> cases d <;> cases i <;> decide

theorem indirect_no (r e d i : FactStatus) :
    indirect.expected r e d i = .negated ↔
      r = .negated ∨ e = .negated ∨ (d = .negated ∧ i = .negated) := by
  cases r <;> cases e <;> cases d <;> cases i <;> decide

theorem indirect_pending (r e d i : FactStatus) :
    indirect.expected r e d i = .undetermined ↔
      r ≠ .negated ∧ e ≠ .negated ∧ (d ≠ .negated ∨ i ≠ .negated) ∧
      (r = .undetermined ∨ e = .undetermined ∨ (d ≠ .established ∧ i ≠ .established)) := by
  cases r <;> cases e <;> cases d <;> cases i <;> decide

/-- 当年可用额、本年新产生的超额、以前年度一笔超限税款本年可抵补额，单位均为分。 -/
@[legal_model] structure Credit where
  current : Nat
  excess : Nat
  prior : Nat
  deriving DecidableEq

/-- 已核准的当年直接、间接税额分别填入，二者不重复且适用同一限额。
旧额为一笔尚未抵补的余额，无其他旧额竞争。年次按来源年度之后经过的纳税年度数计，
0 表示同一年度，不是以前年度，不能占用抵补额度。 -/
@[legal_model] def annual : LegalModel (Nat → Nat → Nat → Nat → Nat → Credit) :=
  ⟨{ source := direct.reading.source
     supporting := [⟨indirect.reading.source, .relatedProvision, "间接负担部分与直接已缴税额共用限额。"⟩]
     methods := [.literal, .systematic]
     conclusion := "先抵当年，超限部分另列。旧额仅在以后第一至第五个年度内使用该年剩余限额。"
     scopeNote := "限据实抵免且行使全部可用额度的场景。不计算分国或综合限额，不处理多笔旧额之间的先后。"
     externalFacts := ["同一口径下直接已缴、实际间接负担及限额，单笔未抵补额和经过的纳税年度数。"] },
   fun paid burden cap old age =>
     let used := min (paid + burden) cap
     { current := used
       excess := paid + burden - used
       prior := if 1 ≤ age ∧ age ≤ 5 then min old (cap - used) else 0 }⟩

/-- 两种税额共用一个限额。只要还有未抵的当年税额，限额就已经用满。 -/
theorem current_and_excess (p b cap old age : Nat) :
    let a := annual.expected p b cap old age
    a.current + a.excess = p + b ∧ a.current ≤ cap ∧
      (a.excess = 0 ↔ p + b ≤ cap) ∧ (a.excess > 0 → a.current = cap) := by
  simp only [annual]
  omega

/-- 有效期内先用当年额度。旧额抵补的上界同时受旧额余额和剩余限额约束。 -/
theorem prior_in_window (p b cap old age : Nat) (lo : 1 ≤ age) (hi : age ≤ 5) :
    (annual.expected p b cap old age).prior = min old (cap - (p + b)) := by
  simp only [annual, ite_eq_left (And.intro lo hi)]
  omega

theorem prior_outside (p b cap old age : Nat) (h : age = 0 ∨ 5 < age) :
    (annual.expected p b cap old age).prior = 0 := by
  simp only [annual, ite_eq_right (show ¬(1 ≤ age ∧ age ≤ 5) by omega)]

theorem prior_positive (p b cap old age : Nat) :
    (annual.expected p b cap old age).prior > 0 ↔
      1 ≤ age ∧ age ≤ 5 ∧ 0 < old ∧ p + b < cap := by
  simp only [annual]
  split <;> omega

theorem shared_ceiling (p b cap old age : Nat) :
    let a := annual.expected p b cap old age
    a.current + a.prior ≤ cap ∧ a.prior ≤ old ∧ (a.excess > 0 → a.prior = 0) := by
  simp only [annual]
  split <;> omega

/-- 同一笔旧额，第五年还剩一分可用，第六年即使有余额也不可用。 -/
theorem last_year_fen (p b : Nat) :
    annual.expected p b (p+b+1) 2 5 = ⟨p+b, 0, 1⟩ ∧
    annual.expected p b (p+b+1) 2 6 = ⟨p+b, 0, 0⟩ ∧
    annual.expected p (b+1) (p+b+1) 2 5 = ⟨p+b+1, 0, 0⟩ ∧
    annual.expected p (b+2) (p+b+1) 2 5 = ⟨p+b+1, 1, 0⟩ := by
  simp [annual, Credit.mk.injEq] <;> omega

end CnLaw.Semantics.EnterpriseIncomeTax.ForeignCredit
