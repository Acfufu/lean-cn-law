import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国行政处罚法》执行中的票据、救济与监督
2021-01-22 修订，2021-07-15 施行。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b19dcd23188b43bead02bf3a04c316b1.html

第70、73、74、75条分别核对票据、争议期间、财物处置与纠错。
第84、85条另查涉外适用依据及短期计日。每次只问一项根据，
否定该根据不推导相反权限。事实冲突由取证端标为未定。
-/

namespace CnLaw.Semantics.AdministrativePenalty.ExecutionSafeguards
open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-- 统一制发专用票据的财政部门层级，不是收款人。 -/
@[legal_model, legal_non_action] inductive FinanceLevel where
  | central -- 国务院财政部门
  | provincial -- 省、自治区、直辖市人民政府财政部门
  deriving DecidableEq

@[legal_model] def receiptLevels : LegalModel (List FinanceLevel) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 70 "1"
        "国务院财政部门或者省、自治区、直辖市人民政府财政部门"
     methods := [.literal]
     conclusion := "按制发部门区分中央与省级两个来源，任一即可。"
     scopeNote := "只核财政部门层级，不推定某张票据真实。" },
   [.central, .provincial]⟩

@[legal_model] def receiptTerms : LegalModel.EnumerationMapping receiptLevels :=
  { entries := [("国务院财政部门", [.central]), ("省、自治区、直辖市人民政府财政部门", [.provincial])] }

/-- 第一项为出具义务，第二项为该义务已触发且已按要求出具。 -/
@[legal_model] def receiptDuty :
    LegalModel (FactStatus → (FinanceLevel → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 70 "1"
        "行政机关及其执法人员当场收缴罚款的，必须向当事人出具国务院财政部门或者省、自治区、直辖市人民政府财政部门统一制发的专用票据"
     methods := [.literal]
     conclusion := "实际当场收缴即须出具，按两种来源分别查向当事人出具的事实。"
     scopeNote := "只查出具义务及履行，不判收缴权限或拒缴权。"
     externalFacts := ["行政机关或其执法人员实际当场收缴，按层级核定向当事人出具相应统一专用票据的事实。"] },
   fun collected issued =>
     (collected, collected.and (receiptLevels.expected.foldr (fun l s => (issued l).or s) .negated))⟩

theorem penalty_receipt_performance (c : FactStatus) (i : FinanceLevel → FactStatus) :
    receiptDuty.expected c i = (c, c.and ((i .central).or (i .provincial))) := by
  change (c, c.and ((i .central).or ((i .provincial).or .negated))) = _
  cases i .provincial <;> rfl

theorem penalty_receipt_one_source (i : FinanceLevel → FactStatus) :
    (receiptDuty.expected .established i).2 = .established ↔
      i .central = .established ∨ i .provincial = .established := by
  rw [penalty_receipt_performance]
  cases i .central <;> cases i .provincial <;> decide

/-- 对同一处罚决定，分别查一般不停止执行依据与某日不计加处罚款的依据。 -/
@[legal_model] def continuedExecution : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 73 "1"
        "当事人对行政处罚决定不服，申请行政复议或者提起行政诉讼的，行政处罚不停止执行，法律另有规定的除外。"
     methods := [.literal]
     conclusion := "两种救济任一成立，且排除法律另有规定，才适用本款一般规则。"
     scopeNote := "限不服该决定的当事人。例外的具体执行效果另核。"
     externalFacts := ["已申请行政复议、已提起行政诉讼、另有适用法律规定。"] },
   fun review suit special => (review.or suit).and special.not⟩

@[legal_model] def surchargePause : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 73 "3"
        "当事人申请行政复议或者提起行政诉讼的，加处罚款的数额在行政复议或者行政诉讼期间不予计算。"
     methods := [.literal]
     conclusion := "所查日落入任一救济期间即不计，两期间重合也只判断一次。"
     scopeNote := "仅判断该日排除依据。不算金额，不由曾经申请推定仍在期间内。"
     externalFacts := ["当日是否分别在该当事人申请的行政复议、提起的行政诉讼期间。"] },
   fun duringReview duringSuit => duringReview.or duringSuit⟩

theorem penalty_execution_default (r s x : FactStatus) :
    continuedExecution.expected r s x =
      if x = .established ∨ (r = .negated ∧ s = .negated) then .negated
      else if x = .negated ∧ (r = .established ∨ s = .established) then .established
      else .undetermined := by
  cases r <;> cases s <;> cases x <;> decide

theorem penalty_pause_union (r s : FactStatus) :
    surchargePause.expected r s =
      if r = .established ∨ s = .established then .established
      else if r = .negated ∧ s = .negated then .negated else .undetermined := by
  cases r <;> cases s <;> decide

-- 复议期间的一日，一般执行与停止计加可以并存。诉讼是否提起与当日是否在诉讼期间分别核定。
theorem penalty_review_coexistence (filed during : FactStatus) :
    continuedExecution.expected .established filed .negated = .established ∧
    surchargePause.expected .established during = .established := by
  exact ⟨rfl, rfl⟩

/-- 就同一件财物，先核本款处置义务，再核有义务但两种合规途径均未采用。 -/
@[legal_model] def propertyHandling :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 74 "1"
        "除依法应当予以销毁的物品外，依法没收的非法财物必须按照国家规定公开拍卖或者按照国家有关规定处理。"
     methods := [.literal]
     conclusion := "应销毁排除本款一般处置路径。依法公开拍卖或依国家有关规定处理均满足方式要求。"
     scopeNote := "未采用仅描述核查时的状态，不判逾期或责任。"
     externalFacts := ["依法没收的非法财物、依法应销毁、符合国家规定的公开拍卖、符合国家有关规定的处理。"] },
   fun confiscated destroy auction disposal =>
     let duty := confiscated.and destroy.not
     (duty, duty.and (auction.or disposal).not)⟩

theorem penalty_property_routes (c d a p : FactStatus) :
    propertyHandling.expected c d a p =
      (c.and d.not, ((c.and d.not).and a.not).and p.not) := by
  change (c.and d.not, (c.and d.not).and (a.or p).not) = _
  cases c.and d.not <;> cases a <;> cases p <;> rfl

theorem penalty_destruction_exception (c a p : FactStatus) :
    propertyHandling.expected c .established a p = (.negated, .negated) := by
  cases c <;> rfl

theorem penalty_disposal_outstanding (c d a p : FactStatus) :
    (propertyHandling.expected c d a p).2 = .established ↔
      c = .established ∧ d = .negated ∧ a = .negated ∧ p = .negated := by
  cases c <;> cases d <;> cases a <;> cases p <;> decide

/-- 第75条第2款的监督主体。 -/
@[legal_model, legal_non_action] inductive Informant where
  | citizen -- 公民
  | legalPerson -- 法人
  | otherBody -- 其他组织
  deriving DecidableEq

@[legal_model] def informants : LegalModel (List Informant) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 75 "2" "公民、法人或者其他组织"
     methods := [.literal]
     conclusion := "三类主体均可提出，无须同时参与。"
     scopeNote := "仅指针对行政机关实施行政处罚行为的监督主体。" },
   [.citizen, .legalPerson, .otherBody]⟩

@[legal_model] def informantTerms : LegalModel.EnumerationMapping informants :=
  { entries := [("公民", [.citizen]), ("法人", [.legalPerson]), ("其他组织", [.otherBody])] }

/-- 分别问行政机关应认真审查、在该监督事项中应主动改正。 -/
@[legal_model] def oversight :
    LegalModel (Option Informant → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 75 "2"
        "公民、法人或者其他组织对行政机关实施行政处罚的行为，有权申诉或者检举；行政机关应当认真审查，发现有错误的，应当主动改正。"
     methods := [.literal]
     conclusion := "申诉或检举均触发审查。就该途径而言，主动改正还要发现错误。"
     scopeNote := "主体未核定或范围外传入空值，两项均待核。仅核本款监督事项，不判断其他途径发现错误时的义务。"
     externalFacts := ["提出者类别、已向行政机关申诉、已检举、行政机关发现错误。"] },
   fun who complaint report found =>
     match who with
     | none => (.undetermined, .undetermined)
     | some w =>
       if w ∈ informants.expected then
         let review := complaint.or report
         (review, review.and found)
       else (.undetermined, .undetermined)⟩

theorem penalty_unknown_informant (c r f : FactStatus) :
    oversight.expected none c r f = (.undetermined, .undetermined) := rfl

theorem penalty_oversight_triggers (w : Informant) (c r f : FactStatus) :
    oversight.expected (some w) c r f = (c.or r, (c.and f).or (r.and f)) := by
  have h : w ∈ informants.expected := by cases w <;> decide
  simp only [oversight, h, ite_true]
  cases c <;> cases r <;> cases f <;> rfl

theorem penalty_review_before_correction (w : Informant) (c r : FactStatus)
    (h : c = .established ∨ r = .established) (f : FactStatus) :
    oversight.expected (some w) c r f = (.established, f) := by
  have hr : c.or r = .established := by
    rcases h with h | h
    · rw [h]; rfl
    · rw [h]; cases c <;> rfl
  have hw : w ∈ informants.expected := by cases w <;> decide
  simp only [oversight, hw, ite_true, hr, FactStatus.established_and]

/-- 第84条的三类主体。未能确认属于其中一类时不据本条裁断。 -/
@[legal_model, legal_non_action] inductive ForeignParty where
  | foreigner -- 外国人
  | stateless -- 无国籍人
  | foreignBody -- 外国组织
  deriving DecidableEq

@[legal_model] def foreignParties : LegalModel (List ForeignParty) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 84 "1" "外国人、无国籍人、外国组织"
     methods := [.literal]
     conclusion := "无国籍人单列，与另两类同受本条调整。"
     scopeNote := "不判国籍或组织属性。" },
   [.foreigner, .stateless, .foreignBody]⟩

@[legal_model] def foreignTerms : LegalModel.EnumerationMapping foreignParties :=
  { entries := [("外国人", [.foreigner]), ("无国籍人", [.stateless]), ("外国组织", [.foreignBody])] }

@[legal_model] def foreignApplication :
    LegalModel (Option ForeignParty → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 84 "1"
        "外国人、无国籍人、外国组织在中华人民共和国领域内有违法行为，应当给予行政处罚的，适用本法，法律另有规定的除外。"
     methods := [.literal]
     conclusion := "对所列主体，领域内违法且应予行政处罚，并排除法律另有规定，才据本条适用本法。"
     scopeNote := "未匹配主体返回未定。否定一般依据也不判免责或域外适用。"
     assumptions := ["未核定或范围外均传入空值。"]
     externalFacts := ["主体类别、领域内违法、应予行政处罚、法律另有规定。"] },
   fun party localBreach liable special =>
     match party with
     | none => .undetermined
     | some p => if p ∈ foreignParties.expected then (localBreach.and liable).and special.not
                 else .undetermined⟩

theorem penalty_unmatched_party (b l x : FactStatus) :
    foreignApplication.expected none b l x = .undetermined := rfl

theorem penalty_foreign_basis (p : ForeignParty) (b l x : FactStatus) :
    foreignApplication.expected (some p) b l x =
      if b = .negated ∨ l = .negated ∨ x = .established then .negated
      else if b = .established ∧ l = .established ∧ x = .negated then .established
      else .undetermined := by
  have h : p ∈ foreignParties.expected := by cases p <;> decide
  simp only [foreignApplication, h, ite_true]
  cases b <;> cases l <;> cases x <;> decide

/-- 日数是条文规定的期间长度，不是已经过的天数。 -/
@[legal_model] def shortPeriods : LegalModel (List Nat) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 85 "1" "“二日”“三日”“五日”“七日”"
     methods := [.literal]
     conclusion := "按四个明示日数逐一匹配，不能连续扩展至七日。"
     scopeNote := "限本法规定。" },
   [2, 3, 5, 7]⟩

@[legal_model] def shortTerms : LegalModel.EnumerationMapping shortPeriods :=
  { entries := [("二日", [2]), ("三日", [3]), ("五日", [5]), ("七日", [7])] }

/-- 第一项判断是否明列，第二项判断按本条能否计入所查日。 -/
@[legal_model] def dayCredit : LegalModel (Nat → DayClass → Bool × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 85 "1"
        "本法中“二日”“三日”“五日”“七日”的规定是指工作日，不含法定节假日。"
     methods := [.literal]
     conclusion := "仅明列期间计工作日，排除法定节假日。其他期间不从本条推导日制。"
     scopeNote := "不选择起算日或推算届满日。"
     externalFacts := ["所查日的法定日历分类，资料缺失或冲突则未定。"] },
   fun n day =>
     let listed := shortPeriods.expected.contains n
     (listed, if listed then
       match day with
       | .workday => .established
       | .statutoryHoliday => .negated
       | .unknown | .conflict => .undetermined
     else .undetermined)⟩

theorem penalty_short_days_exact (n : Nat) (d : DayClass) :
    (dayCredit.expected n d).1 = true ↔ n = 2 ∨ n = 3 ∨ n = 5 ∨ n = 7 := by
  simp [dayCredit, shortPeriods]

theorem penalty_unlisted_days (n : Nat) (d : DayClass)
    (h : n ≠ 2 ∧ n ≠ 3 ∧ n ≠ 5 ∧ n ≠ 7) :
    dayCredit.expected n d = (false, .undetermined) := by
  simp [dayCredit, shortPeriods, h.1, h.2.1, h.2.2.1, h.2.2.2]

theorem penalty_calendar_credit (n : Nat) (h : n = 2 ∨ n = 3 ∨ n = 5 ∨ n = 7) :
    dayCredit.expected n .workday = (true, .established) ∧
    dayCredit.expected n .statutoryHoliday = (true, .negated) ∧
    dayCredit.expected n .unknown = (true, .undetermined) ∧
    dayCredit.expected n .conflict = (true, .undetermined) := by
  rcases h with rfl | rfl | rfl | rfl <;> decide

-- 只有省级统一专用票据，中央来源未核，仍足以履行。
example : receiptDuty.expected .established (fun
    | .central => .undetermined
    | .provincial => .established) = (.established, .established) := rfl

example : oversight.expected (some .citizen) .negated .established .undetermined =
    (.established, .undetermined) := rfl

-- 主引及所有辅引按原文顺序核对。
example :
    [receiptLevels.reading, receiptDuty.reading, continuedExecution.reading, surchargePause.reading,
     propertyHandling.reading, informants.reading, oversight.reading, foreignParties.reading,
     foreignApplication.reading, shortPeriods.reading, dayCredit.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [(70, "1", []), (70, "1", []), (73, "1", []), (73, "3", []), (74, "1", []),
     (75, "2", []), (75, "2", []), (84, "1", []), (84, "1", []), (85, "1", []),
     (85, "1", [])] := rfl

end CnLaw.Semantics.AdministrativePenalty.ExecutionSafeguards
