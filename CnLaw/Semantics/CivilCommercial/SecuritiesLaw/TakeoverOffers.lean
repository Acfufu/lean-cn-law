import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》上市公司收购中的公告与要约
2019-12-28 修订公布，2020-03-01 施行。第65、66、68、69、71、73条节选。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html

从协议履行到继续收购，再查实际发出要约后的义务。每次针对同一上市公司和收购人。
首参核定相应场景与主体，不符或未核均不作判断。否定只否定所问条件。
相互矛盾的证据在录入该事实时记未定。股数用整股，时点先后由外部核定。
-/

namespace CnLaw.Semantics.SecuritiesLaw.TakeoverOffers
open CnLaw CnLaw.Organization

/-- 仅在已核定的适用域中读取结果。 -/
@[legal_auxiliary "通用三值投影，未确认输入域时不输出域内结果"]
def scopedFact (scope value : FactStatus) : FactStatus :=
  if scope = .established then value else .undetermined

/-- 达成协议后完成某一步时，已经过的法定计期日数。当天为零。
未能核定完成时间用 none。起算与顺延由外部核定。 -/
@[legal_model] def withinThree : Option Nat → FactStatus
  | none => .undetermined
  | some days => if days ≤ 3 then .established else .negated

/-- 第71条第2款。依次核定两份书面报告及公告的完成时间。 -/
@[legal_model] def disclosureTime :
    LegalModel (FactStatus → Option Nat → Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 71 "2"
       "以协议方式收购上市公司时，达成协议后，收购人必须在三日内将该收购协议向国务院证券监督管理机构及证券交易所作出书面报告，并予公告。"
     methods := [.literal]
     conclusion := "三日内包括第三日，两个对象的书面报告和公告均须按期完成。"
     scopeNote := "只核完成时点，未取得完成记录不推定逾期。"
     externalFacts := ["已达成协议的协议收购人，向国务院证券监督管理机构及证券交易所书面报告和公告各自的法定计期日数。"] },
   fun s regulator exchange notice => scopedFact s
     ((withinThree regulator).and ((withinThree exchange).and (withinThree notice)))⟩

theorem takeover_disclosure_clock (d : Option Nat) :
    withinThree d = (match d with
      | none => .undetermined
      | some n => if 4 ≤ n then .negated else .established) := by
  cases d <;> simp only [withinThree] <;> (repeat' split) <;> first | rfl | omega

theorem takeover_disclosure_complete (s : FactStatus) (a b c : Option Nat) :
    disclosureTime.expected s a b c = .established ↔ s = .established ∧
      (∃ n ≤ 3, a = some n) ∧ (∃ n ≤ 3, b = some n) ∧ (∃ n ≤ 3, c = some n) := by
  have ok (d : Option Nat) : withinThree d = .established ↔ ∃ n ≤ 3, d = some n := by
    cases d <;> simp [withinThree]
  cases s <;> simp [disclosureTime, scopedFact, FactStatus.and_eq_established_iff, ok]

theorem takeover_disclosure_late (s : FactStatus) (a b c : Option Nat) :
    disclosureTime.expected s a b c = .negated ↔ s = .established ∧
      ((∃ n > 3, a = some n) ∨ (∃ n > 3, b = some n) ∨ (∃ n > 3, c = some n)) := by
  have neg (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  have late (d : Option Nat) : withinThree d = .negated ↔ ∃ n > 3, d = some n := by
    cases d <;> simp [withinThree]
  cases s <;> simp [disclosureTime, scopedFact, neg, late]

theorem takeover_notice_neighbors (a b : Option Nat) (ha : withinThree a = .established)
    (hb : withinThree b = .established) :
    let result := disclosureTime.expected .established a b
    result (some 2) = .established ∧ result (some 3) = .established ∧
    result (some 4) = .negated ∧ result none = .undetermined := by
  simp only [disclosureTime, scopedFact, ha, hb, FactStatus.established_and, ↓reduceIte]
  exact ⟨rfl,rfl,rfl,rfl⟩

/-- 第71条。查已达成协议的收购人在拟履行时是否仍受公告前禁令约束。 -/
@[legal_model] def performanceBar : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 71 "3"
       "在公告前不得履行收购协议。"
     supporting := [⟨disclosureTime.reading.source
       , .relatedProvision, "区分书面报告与协议公告。"⟩]
     methods := [.literal, .systematic]
     conclusion := "单独报告不能解除公告前禁令。"
     scopeNote := "只查公告与履行的先后，不从按期与否推定协议效力。"
     externalFacts := ["是否为已达成协议的协议收购人，履行时协议公告是否已发生。"] },
   fun scope announced => scopedFact scope announced.not⟩

theorem takeover_performance_order (s a : FactStatus) :
    performanceBar.expected s a =
      if s ≠ .established then .undetermined
      else if a = .negated then .established
      else if a = .established then .negated else .undetermined := by
  cases s <;> cases a <;> rfl

/-- 第73条第1款。先核已收购的有表决权股份占比，不将拟继续收购的数量提前计入。 -/
@[legal_model] def agreementOffer :
    LegalModel (FactStatus → Option (Nat × Nat) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 73 "1"
       "采取协议收购方式的，收购人收购或者通过协议、其他安排与他人共同收购一个上市公司已发行的有表决权股份达到百分之三十时，继续进行收购的，应当依法向该上市公司所有股东发出收购上市公司全部或者部分股份的要约。但是，按照国务院证券监督管理机构的规定免除发出要约的除外。"
     methods := [.literal]
     conclusion := "达到含本数。达到后继续收购且无规定豁免才触发向所有股东发出要约的义务。"
     scopeNote := "只查协议路径的发出义务，不决定收购全部还是部分。"
     assumptions := ["零分母或分子超过分母时整项退回核对。缺失比例仍可由停止收购或豁免排除本款触发。"]
     externalFacts := ["协议收购人身份，单独或共同收购去重股数与已发行有表决权总股数，继续收购，依法免除。"] },
   fun s shares more exempt =>
     match shares with
     | some (n,d) =>
       if d = 0 ∨ n > d then .undetermined
       else scopedFact s ((if 10 * n ≥ 3 * d then FactStatus.established else .negated).and (more.and exempt.not))
     | none => scopedFact s (FactStatus.undetermined.and (more.and exempt.not))⟩

theorem takeover_invalid_counts (s c x : FactStatus) (n d : Nat) (h : d = 0 ∨ d < n) :
    agreementOffer.expected s (some (n,d)) c x = .undetermined := by
  change (if _ then _ else _) = _
  rw [ite_eq_left h]

theorem takeover_missing_counts (s c x : FactStatus) :
    agreementOffer.expected s none c x =
      if s = .established ∧ (c = .negated ∨ x = .established) then .negated
      else .undetermined := by
  cases s <;> cases c <;> cases x <;> rfl

theorem takeover_offer_required (s c x : FactStatus) (n d : Nat) :
    agreementOffer.expected s (some (n,d)) c x = .established ↔
      s = .established ∧ 0 < d ∧ n ≤ d ∧ 30 * d ≤ 100 * n ∧
      c = .established ∧ x = .negated := by
  simp only [agreementOffer, scopedFact]
  (repeat' split) <;> cases x <;> simp [FactStatus.not, FactStatus.and_eq_established_iff] <;> grind

theorem takeover_offer_excluded (s c x : FactStatus) (n d : Nat) :
    agreementOffer.expected s (some (n,d)) c x = .negated ↔
      s = .established ∧ 0 < d ∧ n ≤ d ∧
      (100 * n < 30 * d ∨ c = .negated ∨ x = .established) := by
  have neg (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp only [agreementOffer, scopedFact]
  (repeat' split) <;> cases x <;> simp [FactStatus.not, neg] <;> grind

/-- 每十股为一组，任意正组数均核对门槛前一股、恰达和多一股。 -/
theorem takeover_thirty_neighbors (k : Nat) (h : 0 < k) :
    let duty := fun n => agreementOffer.expected .established (some (n,10*k)) .established .negated
    duty (3*k-1) = .negated ∧ duty (3*k) = .established ∧ duty (3*k+1) = .established := by
  simp [takeover_offer_excluded, takeover_offer_required]
  omega

/-- 第66条与第73条第2款。分别核实两条路径下实际发出要约的事实。
首参只核收购人身份，路径证据允许独立待核。 -/
@[legal_model] def reportDuty : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 66 "1"
       "依照前条规定发出收购要约，收购人必须公告上市公司收购报告书"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 73 "2"
       "收购人依照前款规定以要约方式收购上市公司股份，应当遵守本法第六十五条第二款、第六十六条至第七十条的规定。",
       .relatedProvision, "协议收购转为依第73条第1款要约收购时同样适用第66条。"⟩]
     methods := [.literal, .systematic]
     conclusion := "任一路径实际依法发出要约即须公告报告书。"
     scopeNote := "只判断这两项依据，不审报告书内容。"
     externalFacts := ["收购人身份，是否依第65条或第73条第1款实际发出要约。"] },
   fun s direct converted => scopedFact s (direct.or converted)⟩

theorem takeover_report_routes (s a b : FactStatus) :
    reportDuty.expected s a b =
      if s ≠ .established then .undetermined
      else if a = .established ∨ b = .established then .established
      else if a = .negated ∧ b = .negated then .negated else .undetermined := by
  cases s <;> cases a <;> cases b <;> rfl

/-- 应发而尚未发出时，不能仅凭达到门槛推出依该要约公告报告书的义务。 -/
theorem takeover_duty_before_issue (k : Nat) (h : k > 0) :
    agreementOffer.expected .established (some (3*k,10*k)) .established .negated = .established ∧
    reportDuty.expected .established .negated .negated = .negated ∧
    reportDuty.expected .established .negated .established = .established := by
  exact ⟨(takeover_thirty_neighbors k h).2.1, rfl, rfl⟩

/-- 第65条第2款。首项为写入比例条款的义务，次项为该条款中超额条件的成就。
数对依次为股东承诺出售总股数、预定收购股数。 -/
@[legal_model] def proration :
    LegalModel (FactStatus → FactStatus → Option (Nat × Nat) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 65 "2"
       "收购上市公司部分股份的要约应当约定，被收购公司股东承诺出售的股份数额超过预定收购的股份数额的，收购人按比例进行收购。"
     methods := [.literal]
     conclusion := "部分要约先须约定，承诺数严格大于预定数才满足超额条件。"
     scopeNote := "不分配零股。预定为零不能据以认定有效的部分要约数量，保留独立的约定要求。"
     externalFacts := ["适用该款的要约收购人，是否部分要约，两项股数。"] },
   fun s part counts =>
     (scopedFact s part, scopedFact s (part.and (match counts with
       | none => .undetermined
       | some (sold,plan) => if plan = 0 then .undetermined
         else if sold > plan then .established else .negated)))⟩

theorem takeover_partial_clause (s p : FactStatus) (v : Option (Nat × Nat)) :
    (proration.expected s p v).1 = if s = .established then p else .undetermined := by
  cases s <;> rfl

theorem takeover_excess_unknown (s p : FactStatus) (n : Nat) :
    let result := if s = .established ∧ p = .negated then FactStatus.negated else .undetermined
    (proration.expected s p none).2 = result ∧
    (proration.expected s p (some (n,0))).2 = result := by
  cases s <;> cases p <;> exact ⟨rfl,rfl⟩

theorem takeover_partial_excess (s p : FactStatus) (n q : Nat) (h : 0 < q) :
    (proration.expected s p (some (n,q))).2 =
      if s ≠ .established then .undetermined
      else if n ≤ q then .negated else p := by
  simp only [proration, scopedFact, Nat.ne_of_gt h, ↓reduceIte]
  cases s <;> cases p <;> (repeat' split) <;> first | rfl | contradiction | omega

theorem takeover_partial_neighbors (q : Nat) (h : 0 < q) :
    let excess := fun n => (proration.expected .established .established (some (n,q))).2
    excess (q-1) = .negated ∧ excess q = .negated ∧ excess (q+1) = .established := by
  simp [takeover_partial_excess _ _ _ q h]

/-- 第68条。承诺期限制撤销，变更需要触发及时公告并列明具体事项的义务。 -/
@[legal_model] def offerControls :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 68 "1"
       "在收购要约确定的承诺期限内，收购人不得撤销其收购要约。收购人需要变更收购要约的，应当及时公告，载明具体变更事项"
     methods := [.literal]
     conclusion := "承诺期限内不得撤销。需要变更独立触发公告要求。"
     scopeNote := "不据公告推定变更合法，不判断禁止的变更内容。"
     externalFacts := ["要约收购人，是否在承诺期内，是否需要变更。"] },
   fun s within changeNeeded => (scopedFact s within, scopedFact s changeNeeded)⟩

theorem takeover_revocation_notice (s w c : FactStatus) :
    offerControls.expected s w c =
      if s = .established then (w,c) else (.undetermined,.undetermined) := by
  cases s <;> rfl

/-- 第69条。比较要约下两名股东所持的两份股份。
只问按股份种类区别条件的许可，以及差别待遇是否违反同类同条件要求。 -/
@[legal_model] def classTerms :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 69 "1"
       "收购要约提出的各项收购条件，适用于被收购公司的所有股东。"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 69 "2"
       "上市公司发行不同种类股份的，收购人可以针对不同种类股份提出不同的收购条件。",
       .relatedProvision, "区别限于股份种类，不依股东身份。"⟩]
     methods := [.systematic]
     conclusion := "异类可以异条件，同类股东间不能给出不同条件。"
     scopeNote := "逐对核验同类差别，不判断跨类差别的其他合法性条件。"
     externalFacts := ["同一要约收购人及可比较股份，股份是否异类，条件是否不同。"] },
   fun s different unequal => (scopedFact s different, scopedFact s (different.not.and unequal))⟩

theorem takeover_class_comparison (s d u : FactStatus) :
    classTerms.expected s d u =
      if s ≠ .established then (.undetermined,.undetermined)
      else (d, if d = .established ∨ u = .negated then .negated
               else if d = .negated ∧ u = .established then .established else .undetermined) := by
  cases s <;> cases d <;> cases u <;> rfl

example : offerControls.expected .established .established .negated = (.established,.negated) := rfl
example : classTerms.expected .established .negated .established = (.negated,.established) := rfl
example : proration.expected .established .established (some (50,50)) = (.established,.negated) := rfl

example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [proration.reading, reportDuty.reading, offerControls.reading, classTerms.reading,
     disclosureTime.reading, performanceBar.reading, agreementOffer.reading].map positions =
    [[(65,"2")], [(66,"1"),(73,"2")], [(68,"1")], [(69,"1"),(69,"2")],
     [(71,"2")], [(71,"3"),(71,"2")], [(73,"1")]] := rfl

end CnLaw.Semantics.SecuritiesLaw.TakeoverOffers
