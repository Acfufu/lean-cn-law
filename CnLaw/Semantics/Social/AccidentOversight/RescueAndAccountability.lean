import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国安全生产法》事故救援、调查与监管问责
2021-09-01 施行的修正文本，第85、87至91条选段。2026-11-06 修改未涉及所引条款。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

每次核对同一事件或统计期。主体资格未确认时不作个案判断。
相互冲突的证据在相应事实处填未定。否定只限本项条件，不推断免责。
-/

namespace CnLaw.Semantics.AccidentOversight.RescueAndAccountability
open CnLaw CnLaw.Organization

/-- 第85条第1款。第一项查义务，第二项查已触发的义务是否缺少任一履行要素。 -/
@[legal_model] def rescue :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 85 "1"
        "有关地方人民政府和负有安全生产监督管理职责的部门的负责人接到生产安全事故报告后，应当按照生产安全事故应急救援预案的要求立即赶到事故现场，组织事故抢救。"
     methods := [.literal]
     conclusion := "接报触发负责人按预案立即到场并组织抢救的义务，任一要求未满足即有履行缺口。"
     scopeNote := "仅核本款，不推定参与抢救即已及时到场。"
     externalFacts := ["有关地方政府或监管部门负责人身份、接报、按预案立即到场及按预案组织抢救。"] },
   fun leader received arrived organized =>
     if leader = .established then (received, received.and (arrived.and organized).not)
     else (.undetermined, .undetermined)⟩

theorem rescue_after_notice (a o : FactStatus) :
    rescue.expected .established .established a o =
      (.established, if a = .negated ∨ o = .negated then .established
        else if a = .established ∧ o = .established then .negated else .undetermined) := by
  cases a <;> cases o <;> decide

theorem rescue_notice_limits (l r a o : FactStatus) (h : l ≠ .established ∨ r ≠ .established) :
    rescue.expected l r a o =
      (if l ≠ .established then (.undetermined, .undetermined)
       else if r = .negated then (.negated, .negated)
       else (.undetermined, if a = .established ∧ o = .established then .negated
         else .undetermined)) := by
  revert h
  cases l <;> cases r <;> cases a <;> cases o <;> decide

/-- 第87条。分别问是否须查明有关行政部门责任、是否进入失职渎职追责转致。 -/
@[legal_model] def inquiry :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 87 "1"
        "生产经营单位发生生产安全事故，经调查确定为责任事故的，除了应当查明事故单位的责任并依法予以追究外，还应当查明对安全生产的有关事项负有审查批准和监督职责的行政部门的责任，对有失职、渎职行为的，依照本法第九十条的规定追究法律责任。"
     methods := [.literal]
     conclusion := "经调查确定为责任事故即须查明有关部门责任，转致追责另查失职、渎职行为。"
     scopeNote := "限生产经营单位生产安全事故。未确定为责任事故不排除第九十条独立适用。"
     externalFacts := ["有关事项的审查批准和监督职责、调查认定、是否存在失职或渎职。"] },
   fun department confirmed misconduct =>
     if department = .established then (confirmed, confirmed.and misconduct)
     else (.undetermined, .undetermined)⟩

theorem inquiry_before_fault (d c m : FactStatus) :
    inquiry.expected d c m =
      (if d ≠ .established then (.undetermined, .undetermined)
       else (c, if c = .negated ∨ m = .negated then .negated
         else if c = .established ∧ m = .established then .established else .undetermined)) := by
  cases d <;> cases c <;> cases m <;> decide

/-- 第88条。以任何单位和个人为域，核对对同一调查处理的妨碍。 -/
@[legal_model] def obstruction : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 88 "1"
        "任何单位和个人不得阻挠和干涉对事故的依法调查处理。"
     methods := [.literal]
     conclusion := "禁止分别约束阻挠与干涉，针对依法调查处理有任一行为即命中。"
     scopeNote := "只判断本条禁止，不判调查程序瑕疵的其他法律后果。"
     externalFacts := ["调查处理是否合法、是否阻挠、是否干涉。"] },
   fun lawful blocked interfered => lawful.and (blocked.or interfered)⟩

theorem obstruction_either_act (l b i : FactStatus) :
    obstruction.expected l b i =
      (if l = .negated ∨ (b = .negated ∧ i = .negated) then .negated
       else if l = .established ∧ (b = .established ∨ i = .established) then .established
       else .undetermined) := by
  cases l <;> cases b <;> cases i <;> decide

/-- 第89条。分别核对本期本行政区域事故统计分析和社会公布的缺漏。 -/
@[legal_model] def periodicReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 89 "1"
        "县级以上地方各级人民政府应急管理部门应当定期统计分析本行政区域内发生生产安全事故的情况，并定期向社会公布。"
     methods := [.literal]
     conclusion := "县级包括在内。两项定期要求分别核对，不能用内部统计替代社会公布。"
     scopeNote := "核对特定事故是否遗漏，不判断没有事故时的零报告制度，不设固定周期。"
     externalFacts := ["县级或更高层级地方政府应急管理部门身份、事故是否在辖区、是否按期纳入统计分析和向社会公布。"] },
   fun competent localEvent analyzed published =>
     if competent = .established then (localEvent.and analyzed.not, localEvent.and published.not)
     else (.undetermined, .undetermined)⟩

theorem periodic_local_omissions (a p : FactStatus) :
    periodicReview.expected .established .established a p =
      (a.not, p.not) := by
  cases a <;> cases p <;> decide

theorem periodic_scope_limits (c l a p : FactStatus) (h : c ≠ .established ∨ l ≠ .established) :
    periodicReview.expected c l a p =
      (if c ≠ .established then (.undetermined, .undetermined)
       else if l = .negated then (.negated, .negated)
       else (if a = .established then .negated else .undetermined,
             if p = .established then .negated else .undetermined)) := by
  revert h
  cases c <;> cases l <;> cases a <;> cases p <;> decide

/-- 第90条第1款第4项。先核降级或撤职的事由，再核刑事追责条件。 -/
@[legal_model] def inspection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 90 "1.4"
        "在监督检查中发现重大事故隐患，不依法及时处理的。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_06_016", "2021-09-01"⟩ 90 "1"
        "负有安全生产监督管理职责的部门的工作人员，有下列行为之一的，给予降级或者撤职的处分；构成犯罪的，依照刑法有关规定追究刑事责任:",
        .relatedProvision, "本款引导句规定主体和两类责任。"⟩]
     conclusion := "检查发现重大事故隐患而未依法及时处理即命中该项处分事由，追究刑责另需构成犯罪。"
     scopeNote := "不要求已经发生事故，不选择处分种类，不判断其他项或罪名。"
     externalFacts := ["监管部门工作人员身份、监督检查发现重大事故隐患、处理是否合法及时、行为是否构成犯罪。"] },
   fun staff found handled crime =>
     if staff = .established then
       let breach := found.and handled.not
       (breach, breach.and crime)
     else (.undetermined, .undetermined)⟩

theorem inspection_discipline_limits (s f h c : FactStatus) :
    (inspection.expected s f h c).1 =
      (if s ≠ .established then .undetermined
       else if f = .negated ∨ h = .established then .negated
       else if f = .established ∧ h = .negated then .established else .undetermined) := by
  cases s <;> cases f <;> cases h <;> cases c <;> decide

theorem inspection_crime_limits (s f h c : FactStatus) :
    (inspection.expected s f h c).2 =
      (if s ≠ .established then .undetermined
       else if f = .negated ∨ h = .established ∨ c = .negated then .negated
       else if f = .established ∧ h = .negated ∧ c = .established then .established
       else .undetermined) := by
  cases s <;> cases f <;> cases h <;> cases c <;> decide

/-- 两条的触发条件可以分离。即使未认定责任事故，检查失职仍可独立命中。 -/
theorem inspection_without_referral (crime : FactStatus) :
    inquiry.expected .established .negated .established = (.negated, .negated) ∧
    inspection.expected .established .established .negated crime = (.established, crime) := by
  cases crime <;> decide

/-- 第91条。按顺序返回责令改正事由、有费用应责令退还、个人处分事由。 -/
@[legal_model] def reviewAbuse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 91 "1"
        "负有安全生产监督管理职责的部门，要求被审查、验收的单位购买其指定的安全设备、器材或者其他产品的，在对安全生产事项的审查、验收中收取费用的，由其上级机关或者监察机关责令改正，责令退还收取的费用；情节严重的，对直接负责的主管人员和其他直接责任人员依法给予处分。"
     methods := [.literal]
     conclusion := "两种行为分别触发上级机关或监察机关责令改正。退还以实际收费为对象。处分另查情节严重和个人直接责任。"
     scopeNote := "不推定指定购买等于收费，不核定退费金额或处分种类。个人身份不符或未核时仅个人结论未定。"
     externalFacts := ["监管部门身份、要求被审查验收单位购买指定产品、审查验收收费、情节严重、直接负责的主管人员或其他直接责任人员身份。"] },
   fun regulator purchase charged serious direct =>
     if regulator = .established then
       let abuse := purchase.or charged
       (abuse, charged, if direct = .established then abuse.and serious else .undetermined)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem review_abuse_orders (r p f s d : FactStatus) :
    let result := reviewAbuse.expected r p f s d
    (result.1, result.2.1) =
      (if r ≠ .established then (.undetermined, .undetermined)
       else (if p = .established ∨ f = .established then .established
             else if p = .negated ∧ f = .negated then .negated else .undetermined, f)) := by
  cases r <;> cases p <;> cases f <;> rfl

theorem review_abuse_personal (r p f s d : FactStatus) :
    (reviewAbuse.expected r p f s d).2.2 =
      (if r ≠ .established ∨ d ≠ .established then .undetermined
       else if s = .negated ∨ (p = .negated ∧ f = .negated) then .negated
       else if s = .established ∧ (p = .established ∨ f = .established) then .established
       else .undetermined) := by
  cases r <;> cases d <;> simp [reviewAbuse]
  cases p <;> cases f <;> cases s <;> decide

example :
    reviewAbuse.expected .established .established .negated .undetermined .established =
      (.established, .negated, .undetermined) ∧
    periodicReview.expected .established .established .established .negated =
      (.negated, .established) ∧
    inquiry.expected .established .established .undetermined = (.established, .undetermined) := by
  decide

-- 每组首项为主引，随后按顺序核对全部辅引。
example :
    [rescue.reading, inquiry.reading, obstruction.reading, periodicReview.reading,
     inspection.reading, reviewAbuse.reading].map (fun r =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)) =
    [[(85, "1")], [(87, "1")], [(88, "1")], [(89, "1")],
     [(90, "1.4"), (90, "1")], [(91, "1")]] := by rfl

end CnLaw.Semantics.AccidentOversight.RescueAndAccountability
