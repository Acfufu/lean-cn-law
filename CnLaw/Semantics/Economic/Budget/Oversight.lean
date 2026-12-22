import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预算法》第83至88条　监督与预算执行报告
2018-12-29 第二次修正并施行。第83条限第2、3款。
https://www.jgj.sh.gov.cn/xxgk/zcwj/jfgl/20240531/1f7e63cae8304eed846521f9501ff67b.html

逐项核对同一监督事项或同一次报告。主体参数表示已核实该条指定主体及
所涉事项的一致性，否定或待核时不作实体判断。否定结果仅指所问条件不满足。
-/

namespace CnLaw.Semantics.Budget.Oversight
open CnLaw CnLaw.Organization

@[legal_auxiliary "仅在输入适用性确证后返回计算值"]
private def whenVerified (ok result : FactStatus) : FactStatus :=
  if ok = .established then result else .undetermined

@[legal_model] def localReach : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 83, "2"⟩,
        "县级以上地方各级人民代表大会及其常务委员会对本级和下级预算、决算进行监督。"⟩
     methods := [.literal]
     conclusion := "县级以上地方人大及其常委会监督本级和下级。"
     scopeNote := "按单份预算或决算判断。层级关系相互矛盾时待核。"
     externalFacts := ["机关适格、属本级、属下级。"] },
   fun actor own lower =>
     if own = .established ∧ lower = .established then .undetermined
     else whenVerified actor (own.or lower)⟩

@[legal_model] def townReach : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 83, "3"⟩,
        "乡、民族乡、镇人民代表大会对本级预算、决算进行监督。"⟩
     methods := [.literal]
     conclusion := "乡、民族乡、镇人大监督本级。"
     scopeNote := "仅核本款所列监督范围。"
     externalFacts := ["乡级人大身份及是否本级预算或决算。"] },
   fun actor own => whenVerified actor own⟩

theorem budget_local_reach (a o l : FactStatus) :
    localReach.expected a o l =
      (if a ≠ .established ∨ (o = .established ∧ l = .established) then .undetermined
       else if o = .established ∨ l = .established then .established
       else if o = .negated ∧ l = .negated then .negated else .undetermined) := by
  cases a <;> cases o <;> cases l <;> decide

theorem budget_town_reach (a o : FactStatus) :
    townReach.expected a o = (if a = .established then o else .undetermined) ∧
    localReach.expected a o .negated = townReach.expected a o := by
  cases a <;> cases o <;> decide

/-- 调查对象可同时属于重大事项和特定问题。 -/
@[legal_model, legal_non_action] inductive Ground where
  | major | specific
  deriving DecidableEq

@[legal_model] def grounds : LegalModel (List Ground) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 84, "1"⟩,
        "各级人民代表大会和县级以上各级人民代表大会常务委员会有权就预算、决算中的重大事项或者特定问题组织调查"⟩
     methods := [.literal]
     conclusion := "列出两类调查对象。"
     scopeNote := "限预算、决算事项。" },
   [.major, .specific]⟩

@[legal_model] def groundTerms : LegalModel.EnumerationMapping grounds where
  entries := [("重大事项", [.major]), ("特定问题", [.specific])]

@[legal_model] def investigate : LegalModel (FactStatus → (Ground → FactStatus) → FactStatus) :=
  ⟨{ source := grounds.reading.source
     methods := [.literal]
     conclusion := "任一类成立即满足本条组织调查的事由要求。"
     scopeNote := "仅核各级人大和县级以上人大常委会。"
     externalFacts := ["机关与事项适格、两种事由各自的认定。"] },
   fun actor f => whenVerified actor
     (grounds.expected.foldr (fun g acc => (f g).or acc) .negated)⟩

@[legal_model] def cooperate : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 84, "1"⟩,
        "各级人民代表大会和县级以上各级人民代表大会常务委员会有权就预算、决算中的重大事项或者特定问题组织调查，有关的政府、部门、单位和个人应当如实反映情况和提供必要的材料。"⟩
     methods := [.literal]
     conclusion := "反映情况须如实，必要材料也须提供。"
     scopeNote := "仅核已开展的本条调查中有关政府、部门、单位和个人的配合。"
     externalFacts := ["调查及对象适格、如实反映、提供必要材料。"] },
   fun subject truthful materials => whenVerified subject (truthful.and materials)⟩

theorem budget_investigation_grounds (a : FactStatus) (f : Ground → FactStatus) :
    investigate.expected a f =
      (if a ≠ .established then .undetermined
       else if f .major = .established ∨ f .specific = .established then .established
       else if f .major = .negated ∧ f .specific = .negated then .negated
       else .undetermined) := by
  change whenVerified a ((f .major).or ((f .specific).or .negated)) = _
  cases a <;> cases f .major <;> cases f .specific <;> decide

theorem budget_investigation_cooperation (a x y : FactStatus) :
    cooperate.expected a x y =
      (if a ≠ .established then .undetermined
       else if x = .negated ∨ y = .negated then .negated
       else if x = .established ∧ y = .established then .established else .undetermined) := by
  cases a <;> cases x <;> cases y <;> decide

@[legal_model] def replyDue : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 85, "1"⟩,
        "各级人民代表大会和县级以上各级人民代表大会常务委员会举行会议时，人民代表大会代表或者常务委员会组成人员，依照法律规定程序就预算、决算中的有关问题提出询问或者质询，受询问或者受质询的有关的政府或者财政部门必须及时给予答复。"⟩
     methods := [.literal]
     conclusion := "会议期间依法定程序提出询问或质询，触发及时答复义务。"
     scopeNote := "核对本条答复义务的触发，不判答复是否及时。"
     externalFacts := ["法定会议主体、相应代表或组成人员、受问的有关政府或财政部门及预算决算问题均适格。另核会期内、程序合法、提出询问、提出质询。"] },
   fun actors sitting procedure inquiry interpellation =>
     whenVerified actors ((sitting.and procedure).and (inquiry.or interpellation))⟩

theorem budget_reply_trigger (a s p i q : FactStatus) :
    replyDue.expected a s p i q = .established ↔
      a = .established ∧ s = .established ∧ p = .established ∧
        (i = .established ∨ q = .established) := by
  cases a <;> cases s <;> cases p <;> cases i <;> cases q <;> decide

theorem budget_reply_negative (a s p i q : FactStatus) :
    replyDue.expected a s p i q = .negated ↔
      a = .established ∧ (s = .negated ∨ p = .negated ∨
        (i = .negated ∧ q = .negated)) := by
  cases a <;> cases s <;> cases p <;> cases i <;> cases q <;> decide

@[legal_model] def window : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 86, "1"⟩,
        "国务院和县级以上地方各级政府应当在每年六月至九月期间向本级人民代表大会常务委员会报告预算执行情况。"⟩
     methods := [.literal]
     conclusion := "六月至九月包括首尾两个月。"
     scopeNote := "按所核年度的月份判断，不输入日或跨年天数。"
     externalFacts := ["报告月份，缺失或非有效月份待核。"] },
   fun month => match month with
     | none => .undetermined
     | some m => if 1 ≤ m ∧ m ≤ 12 then FactStatus.ofBool (decide (6 ≤ m ∧ m ≤ 9))
                 else .undetermined⟩

@[legal_model] def annual : LegalModel (FactStatus → Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := window.reading.source
     methods := [.literal]
     conclusion := "年度报告须在法定月份内向本级人大常委会作出。"
     scopeNote := "仅核国务院和县级以上地方各级政府的一次预算执行情况报告。"
     externalFacts := ["主体适格、月份、是否向本级人大常委会报告。"] },
   fun actor month recipient => whenVerified actor ((window.expected month).and recipient)⟩

theorem budget_window_partition (m : Nat) :
    window.expected (some m) =
      (if m = 0 ∨ 12 < m then .undetermined
       else if m < 6 ∨ 9 < m then .negated else .established) := by
  simp [window, FactStatus.ofBool]
  grind

theorem budget_annual_route (a r : FactStatus) (m : Option Nat) :
    annual.expected a m r =
      (if a = .established then r.and (window.expected m) else .undetermined) := by
  change whenVerified a ((window.expected m).and r) = _
  cases a <;> cases r <;> cases window.expected m <;> decide

theorem budget_annual_missing (a r : FactStatus) :
    annual.expected a none r =
      (if a = .established ∧ r = .negated then .negated else .undetermined) := by
  cases a <;> cases r <;> decide

theorem budget_annual_edges (r : FactStatus) :
    annual.expected .established (some 5) r = .negated ∧
    annual.expected .established (some 6) r = r ∧
    annual.expected .established (some 7) r = r ∧
    annual.expected .established (some 8) r = r ∧
    annual.expected .established (some 9) r = r ∧
    annual.expected .established (some 10) r = .negated := by
  cases r <;> decide

@[legal_model] def regular : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 87, "1"⟩,
        "各级政府监督下级政府的预算执行；下级政府应当定期向上一级政府报告预算执行情况。"⟩
     methods := [.literal]
     conclusion := "下级政府须定期向上一级政府报告预算执行情况。"
     scopeNote := "仅核报告要求。定期的具体频率由外部核实。"
     externalFacts := ["下级政府身份、符合定期要求、已报上一级政府。"] },
   fun actor periodic direct => whenVerified actor (periodic.and direct)⟩

theorem budget_regular_reporting (a x y : FactStatus) :
    regular.expected a x y =
      (if a ≠ .established then .undetermined
       else if x = .negated ∨ y = .negated then .negated
       else if x = .established ∧ y = .established then .established else .undetermined) := by
  cases a <;> cases x <;> cases y <;> decide

@[legal_model] def finance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_019", "2018-12-29", 88, "1"⟩,
        "各级政府财政部门负责监督本级各部门及其所属各单位预算管理有关工作，并向本级政府和上一级政府财政部门报告预算执行情况。"⟩
     methods := [.literal]
     conclusion := "各级均核向本级政府报告，有上一级时另核向上一级政府财政部门报告。"
     scopeNote := "按两个去向分别核验预算执行情况报告，不要求同次报送。不设上一级时第二项待核。"
     externalFacts := ["财政部门适格、存在上一级、已报本级政府、已报上一级政府财政部门。"] },
   fun actor hasUpper own superior =>
     (whenVerified actor own, whenVerified (actor.and hasUpper) superior)⟩

theorem budget_finance_recipients (a h x y : FactStatus) :
    finance.expected a h x y =
      (if a = .established then (x, if h = .established then y else .undetermined)
       else (.undetermined, .undetermined)) := by
  cases a <;> cases h <;> cases x <;> cases y <;> decide

theorem budget_finance_top (own superior : FactStatus) :
    finance.expected .established .negated own superior = (own, .undetermined) ∧
    finance.expected .established .established own superior = (own, superior) := by
  cases own <;> cases superior <;> decide

example :
    [localReach.reading.source,
     townReach.reading.source,
     grounds.reading.source,
     investigate.reading.source,
     cooperate.reading.source,
     replyDue.reading.source,
     window.reading.source,
     annual.reading.source,
     regular.reading.source,
     finance.reading.source].map
       (fun x => (x.provision.article, x.provision.paragraph)) =
    [(83, "2"), (83, "3"), (84, "1"), (84, "1"), (84, "1"), (85, "1"), (86, "1"), (86, "1"), (87, "1"), (88, "1")] := by rfl

example :
    (localReach.reading.supporting ++
     townReach.reading.supporting ++
     grounds.reading.supporting ++
     investigate.reading.supporting ++
     cooperate.reading.supporting ++
     replyDue.reading.supporting ++
     window.reading.supporting ++
     annual.reading.supporting ++
     regular.reading.supporting ++
     finance.reading.supporting).map
      (fun x => (x.source.provision.article, x.source.provision.paragraph)) = [] := by rfl

end CnLaw.Semantics.Budget.Oversight
