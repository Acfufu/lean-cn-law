import CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellation
import CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCalendar

/-!
# 国内注册商标连续三年不使用撤销的举证和初次决定
《中华人民共和国商标法》2019年第四次修正，第49条第2款。
https://www.cnipa.gov.cn/art/2019/7/30/art_95_28179.html
《中华人民共和国商标法实施条例》2014年修订，第12、66条。
https://www.cnipa.gov.cn/art/2014/4/29/art_525_145963.html
《最高人民法院关于审理商标授权确权行政案件若干问题的规定》2020年修正，第26条第1款。
https://www.court.gov.cn/xinshidai/xiangqing/282641.html
-/
namespace CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkNonuseDecision
open CnLaw CnLaw.Organization CnLaw.Semantics.TrademarkCalendar
open CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellation (groundsRule)

@[legal_source] def calendarText : LawSource.SourceText where
  provision := ⟨.pending "trademark-implementation-2014" "中华人民共和国商标法实施条例", "2014-05-01", 12, "1"⟩
  quotation := "除本条第二款规定的情形外，商标法和本条例规定的各种期限开始的当日不计算在期限内。期限以年或者月计算的，以期限最后一月的相应日为期限届满日；该月无相应日的，以该月最后一日为期限届满日；期限届满日是节假日的，以节假日后的第一个工作日为期限届满日。"

@[legal_source] def noticeText : LawSource.SourceText where
  provision := ⟨.pending "trademark-implementation-2014" "中华人民共和国商标法实施条例", "2014-05-01", 66, "1"⟩
  quotation := "有商标法第四十九条规定的注册商标无正当理由连续3年不使用情形的，任何单位或者个人可以向商标局申请撤销该注册商标，提交申请时应当说明有关情况。商标局受理后应当通知商标注册人，限其自收到通知之日起2个月内提交该商标在撤销申请提出前使用的证据材料或者说明不使用的正当理由；期满未提供使用的证据材料或者证据材料无效并没有正当理由的，由商标局撤销其注册商标。"

@[legal_source] def proofText : LawSource.SourceText where
  provision := ⟨.pending "trademark-implementation-2014" "中华人民共和国商标法实施条例", "2014-05-01", 66, "2"⟩
  quotation := "前款所称使用的证据材料，包括商标注册人使用注册商标的证据材料和商标注册人许可他人使用注册商标的证据材料。"

/-- 两个原始届满日。延长指实际获准并采用三个月延长，按原收件日起算合计月数。 -/
@[legal_model] def dates (application notice : Date) (need approvedExtension : FactStatus) :
    Option Date × Option Date :=
  (notice.monthAnniversary 2,
   match need.and approvedExtension with
   | .established => application.monthAnniversary 12
   | .negated => application.monthAnniversary 9
   | .undetermined => none)

@[legal_model] def datesRule := LegalModel.mk
  { source := groundsRule.reading.source
    supporting := [⟨noticeText, .relatedProvision, "注册人收到通知另起两个月。"⟩,
      ⟨calendarText, .relatedProvision, "按相应日或月末日计算。"⟩]
    methods := [.literal, .systematic]
    conclusion := "注册人举证从收到通知起算两个月，商标局决定从收到申请起算九个月，特殊情况需要延长且经批准实际延长三个月时按十二个月计算。"
    scopeNote := "仅算初次决定及举证的原始届满日。非法日期或无法确定适用期限时该项无值。"
    assumptions := ["延长时从原收件日一次计算，节假日顺延及法定不计入期间另核。"]
    externalFacts := ["两项收件日期、特殊情况需要延长、国务院工商行政管理部门批准并实际采用延长。"] }
  dates

theorem ordinary (a n : Date) (x : FactStatus) :
    dates a n .negated x = (n.monthAnniversary 2, a.monthAnniversary 9) ∧
    dates a n x .negated = (n.monthAnniversary 2, a.monthAnniversary 9) := by
  cases x <;> exact ⟨rfl, rfl⟩

theorem extended (a n : Date) :
    dates a n .established .established = (n.monthAnniversary 2, a.monthAnniversary 12) := rfl

theorem unresolved (a n : Date) :
    dates a n .undetermined .established = (n.monthAnniversary 2, none) ∧
    dates a n .established .undetermined = (n.monthAnniversary 2, none) ∧
    dates a n .undetermined .undetermined = (n.monthAnniversary 2, none) := ⟨rfl, rfl, rfl⟩

theorem invalid_notice (a n : Date) (s e : FactStatus) (h : n.valid = false) :
    (dates a n s e).1 = none := anniversary_invalid n 2 h

theorem invalid_application (a n : Date) (s e : FactStatus) (h : a.valid = false) :
    (dates a n s e).2 = none := by
  unfold dates
  cases s.and e <;> simp [Date.monthAnniversary, h]

theorem distinct_receipts :
    dates ⟨2023, 10, 31⟩ ⟨2023, 12, 31⟩ .established .negated =
      (some ⟨2024, 2, 29⟩, some ⟨2024, 7, 31⟩) ∧
    dates ⟨2023, 10, 31⟩ ⟨2023, 12, 31⟩ .established .established =
      (some ⟨2024, 2, 29⟩, some ⟨2024, 10, 31⟩) := by decide

theorem dates_binding : datesRule.expected = dates := rfl

/-- 从原收件日一次加十二个月与分段加月可能给出不同的原始末日。 -/
theorem month_end_contrast :
    (dates ⟨2023, 5, 31⟩ ⟨2023, 6, 1⟩ .established .established).2 = some ⟨2024, 5, 31⟩ ∧
    ((dates ⟨2023, 5, 31⟩ ⟨2023, 6, 1⟩ .negated .negated).2.bind
      (fun d => d.monthAnniversary 3)) = some ⟨2024, 5, 29⟩ := by decide

@[legal_source] def useText : LawSource.SourceText where
  provision := ⟨.pending "trademark-authorization-administrative-2020"
    "最高人民法院关于审理商标授权确权行政案件若干问题的规定", "2021-01-01", 26, "1"⟩
  quotation := "商标权人自行使用、他人经许可使用以及其他不违背商标权人意志的使用，均可认定为商标法第四十九条第二款所称的使用。"

/-- 已受理并通知的撤三案件。按同一日序比较查询日和调整后的举证末日。
三类证据分别针对自行使用、许可使用及其他不违背商标权人意志的使用，均指足以证明申请前法定期间内该项商品上使用的有效证据。 -/
@[legal_model] def revoke (lastDay : Option Nat) (today : Nat)
    (owner licensee other cause : FactStatus) : FactStatus :=
  let expired := match lastDay with
    | none => FactStatus.undetermined
    | some d => FactStatus.ofBool (decide (d < today))
  expired.and (((owner.or licensee).or other).not.and cause.not)

@[legal_model] def revokeRule := LegalModel.mk
  { source := groundsRule.reading.source
    supporting := [⟨noticeText, .relatedProvision, "举证期满后核对未提供或证据无效及无正当理由。"⟩,
      ⟨proofText, .relatedProvision, "同时审查注册人和经许可的使用。"⟩,
      ⟨useText, .authoritativeInterpretation, "参照司法解释识别其他不违背商标权人意志的使用，是否采信另核。"⟩]
    methods := [.literal, .systematic]
    conclusion := "举证期满，无有效使用证据且无正当理由时，符合本项撤销条件。"
    scopeNote := "仅查已受理并通知的国内注册商标撤三案件中的一项指定商品，不判断决定生效、公告或宣告无效。"
    assumptions := ["无正当理由同时限定未提供和材料无效两种情形。末日当天仍可举证，按日查询从次日起算期满后。"]
    externalFacts := ["调整后的举证末日、查询日、三类使用证据各自的提交及采信结果、条例第67条正当理由。"] }
  revoke

theorem revoke_binding : revokeRule.expected = revoke := rfl

theorem through_last_day (d t : Nat) (o l u c : FactStatus) (h : t ≤ d) :
    revoke (some d) t o l u c = .negated := by
  simp [revoke, Nat.not_lt.mpr h, FactStatus.ofBool, FactStatus.and]

theorem after_deadline (d t : Nat) (o l u c : FactStatus) (h : d < t) :
    (revoke (some d) t o l u c = .established ↔
      o = .negated ∧ l = .negated ∧ u = .negated ∧ c = .negated) ∧
    (revoke (some d) t o l u c = .negated ↔
      o = .established ∨ l = .established ∨ u = .established ∨ c = .established) := by
  simp only [revoke, h, decide_true]
  cases o <;> cases l <;> cases u <;> cases c <;> decide

theorem missing_deadline (t : Nat) (o l u c : FactStatus) :
    revoke none t o l u c =
      if o = .established ∨ l = .established ∨ u = .established ∨ c = .established
      then .negated else .undetermined := by
  simp only [revoke]
  cases o <;> cases l <;> cases u <;> cases c <;> decide

/-- 其他三项均否时，第三类使用证据的三态各自改变期满结论。 -/
theorem other_use_after_deadline (d t : Nat) (u : FactStatus) (h : d < t) :
    revokeRule.expected (some d) t .negated .negated u .negated = u.not := by
  change revoke (some d) t .negated .negated u .negated = u.not
  simp only [revoke, h, decide_true]
  cases u <;> rfl

theorem next_day_contrasts (d : Nat) :
    revoke (some d) (d+1) .negated .negated .negated .negated = .established ∧
    revoke (some d) (d+1) .negated .established .negated .negated = .negated ∧
    revoke (some d) (d+1) .negated .undetermined .negated .negated = .undetermined ∧
    revoke (some d) (d+1) .negated .negated .established .negated = .negated ∧
    revoke (some d) (d+1) .negated .negated .undetermined .negated = .undetermined ∧
    revoke (some d) (d+1) .negated .negated .negated .established = .negated := by
  simp only [revoke, Nat.lt_succ_self, decide_true]
  decide

/-- 假定原始举证末日无须顺延，闰日当天仍能提交，次日才进入期满判断。 -/
theorem leap_day_window :
    let lastDay := (dates ⟨2023, 10, 31⟩ ⟨2023, 12, 31⟩ .negated .negated).1.map Date.dayNumber
    revoke lastDay (Date.dayNumber ⟨2024, 2, 29⟩) .negated .negated .negated .negated = .negated ∧
    revoke lastDay (Date.dayNumber ⟨2024, 3, 1⟩) .negated .negated .negated .negated = .established := by
  decide

end CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkNonuseDecision
