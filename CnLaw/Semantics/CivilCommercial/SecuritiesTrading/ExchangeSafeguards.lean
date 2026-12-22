import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国证券法》交易方式、从业限制与投资者保护
2019年修订，2020-03-01施行。第38、39条，第40条第3款，第41条第2款，第42条第1款及第43条。
证监会江西监管局所载文本。每次核同一主体、同一交易事项，未核事实保留未定。
各项输出只回答所引条款的问题，不能合成交易许可。
-/
namespace CnLaw.Semantics.CivilCommercial.SecuritiesTrading.ExchangeSafeguards
open CnLaw CnLaw.Organization
open FactStatus
open CnLaw.TimePeriod (Ymd)

@[legal_model, legal_non_action] inductive TradingMethod where
  | central | other
  deriving DecidableEq

@[legal_model] def methodsListed : LegalModel (List TradingMethod) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 38 "1"
       "公开的集中交易方式或者国务院证券监督管理机构批准的其他方式"
     methods := [.literal]
     conclusion := "交易所上市交易须公开且集中，其他方式须经国务院证券监督管理机构批准。"
     scopeNote := "只列本款所指类别，个案归类另核。" },
   [.central, .other]⟩

@[legal_model] def methodsListedMapping : LegalModel.EnumerationMapping methodsListed where
  entries := [("公开的集中交易方式", [.central]),
              ("国务院证券监督管理机构批准的其他方式", [.other])]

@[legal_model] def methodCheck : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 38 "1"
       "证券在证券交易所上市交易，应当采用公开的集中交易方式或者国务院证券监督管理机构批准的其他方式。"
     methods := [.literal]
     conclusion := "交易所上市交易须公开且集中，其他方式须经国务院证券监督管理机构批准。"
     scopeNote := "只查交易所上市交易方式。两路分别核证，同一事项两路同时肯定视作记录矛盾。"
     externalFacts := ["是否在交易所上市交易、是否公开、是否集中、其他方式是否获法定批准。"] },
   fun applicable pub concentrated other =>
     let main := pub.and concentrated
     if applicable ≠ .established ∨ (main = .established ∧ other = .established) then
       .undetermined
     else
       main.or other⟩

theorem exchange_method_routes (a p c o : FactStatus) :
    methodCheck.expected a p c o =
      if a ≠ .established ∨ ((p = .established ∧ c = .established) ∧ o = .established) then .undetermined
      else if (p = .established ∧ c = .established) ∨ o = .established then .established
      else if (p = .negated ∨ c = .negated) ∧ o = .negated then .negated
      else .undetermined := by
  cases a <;> cases p <;> cases c <;> cases o <;> decide

@[legal_model, legal_non_action] inductive SecurityForm where
  | paper | other
  deriving DecidableEq

@[legal_model] def formsListed : LegalModel (List SecurityForm) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 39 "1"
       "纸面形式或者国务院证券监督管理机构规定的其他形式"
     methods := [.literal]
     conclusion := "纸面形式独立可用，其他形式须有国务院证券监督管理机构的规定依据。"
     scopeNote := "只列本款所指类别，个案归类另核。" },
   [.paper, .other]⟩

@[legal_model] def formsListedMapping : LegalModel.EnumerationMapping formsListed where
  entries := [("纸面形式", [.paper]),
              ("国务院证券监督管理机构规定的其他形式", [.other])]

@[legal_model] def formCheck : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 39 "1"
       "证券交易当事人买卖的证券可以采用纸面形式或者国务院证券监督管理机构规定的其他形式。"
     methods := [.literal]
     conclusion := "纸面形式独立可用，其他形式须有国务院证券监督管理机构的规定依据。"
     scopeNote := "只查证券买卖的形式依据。两路分别核证，同一事项两路同时肯定视作记录矛盾。"
     externalFacts := ["是否属于当事人买卖证券、是否纸面、其他形式有无法定规定依据。"] },
   fun applicable paper other =>
     if applicable ≠ .established ∨ (paper = .established ∧ other = .established) then
       .undetermined
     else
       paper.or other⟩

theorem security_form_routes (a p o : FactStatus) :
    formCheck.expected a p o =
      if a ≠ .established ∨ (p = .established ∧ o = .established) then .undetermined
      else if p = .established ∨ o = .established then .established
      else if p = .negated ∧ o = .negated then .negated
      else .undetermined := by
  cases a <;> cases p <;> cases o <;> decide

@[legal_model, legal_non_action] inductive EmployeePlan where
  | incentive | ownership
  deriving DecidableEq

@[legal_model] def plans : LegalModel (List EmployeePlan) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 40 "3"
       "股权激励计划或者员工持股计划"
     methods := [.literal]
     conclusion := "证券公司实施任一计划即可满足计划要件。"
     scopeNote := "只列本款所指类别，个案归类另核。" },
   [.incentive, .ownership]⟩

@[legal_model] def plansMapping : LegalModel.EnumerationMapping plans where
  entries := [("股权激励计划", [.incentive]),
              ("员工持股计划", [.ownership])]

@[legal_model, legal_non_action] inductive Equity where
  | stock | equityLike
  deriving DecidableEq

@[legal_model] def equities : LegalModel (List Equity) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 40 "3"
       "本公司股票或者其他具有股权性质的证券"
     methods := [.literal]
     conclusion := "本公司限定两类证券，具体归属另核。"
     scopeNote := "只列本款所指类别，个案归类另核。" },
   [.stock, .equityLike]⟩

@[legal_model] def equitiesMapping : LegalModel.EnumerationMapping equities where
  entries := [("本公司股票", [.stock]),
              ("其他具有股权性质的证券", [.equityLike])]

@[legal_model] def planPermission : LegalModel (FactStatus → (EmployeePlan → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 40 "3"
       "实施股权激励计划或者员工持股计划的证券公司的从业人员，可以按照国务院证券监督管理机构的规定持有、卖出本公司股票或者其他具有股权性质的证券。"
     methods := [.literal]
     conclusion := "逐笔核持有或卖出。公司实施一类计划、本公司权益证券及该行为符合监管规定须同时成立。"
     scopeNote := "仅核本款许可依据。不能据此推定买入、受赠许可或原有持仓的处置。"
     externalFacts := ["证券公司从业身份、各计划实施情况、标的是否为本公司所列证券、该次持有或卖出是否符合国务院证券监督管理机构规定。"] },
   fun employee implemented own compliant =>
     if employee = .established then
       let active := plans.expected.foldr (fun p acc => (implemented p).or acc) .negated
       (active.and own).and compliant
     else .undetermined⟩

theorem employee_equity_permission (e : FactStatus) (f : EmployeePlan → FactStatus)
    (own ok : FactStatus) :
    planPermission.expected e f own ok =
      if e ≠ .established then .undetermined
      else if own = .negated ∨ ok = .negated ∨
          (f .incentive = .negated ∧ f .ownership = .negated) then .negated
      else if own = .established ∧ ok = .established ∧
          (f .incentive = .established ∨ f .ownership = .established) then .established
      else .undetermined := by
  simp only [planPermission, plans, List.foldr]
  generalize f .incentive = i
  generalize f .ownership = o
  cases e <;> cases i <;> cases o <;> cases own <;> cases ok <;> decide

/-- 同一标的分别查持有与卖出，许可条件可以随行为不同。 -/
@[legal_model] def employeePositions :
    LegalModel (FactStatus → (EmployeePlan → FactStatus) → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := planPermission.reading.source
     methods := [.literal]
     conclusion := "持有和卖出分别适用各自监管条件，不把持有许可扩大到卖出。"
     scopeNote := "只就本款两项行为分别核许可。"
     externalFacts := ["同一从业人员、计划和标的，分别核实持有与卖出合规性。"] },
   fun e f own hold sell =>
     (planPermission.expected e f own hold, planPermission.expected e f own sell)⟩

theorem employee_sale_independent (f : EmployeePlan → FactStatus)
    (h : f .incentive = .established ∨ f .ownership = .established)
    (hold sell : FactStatus) :
    employeePositions.expected .established f .established hold sell = (hold, sell) := by
  simp only [employeePositions, employee_equity_permission]
  generalize f .incentive = i at *
  generalize f .ownership = o at *
  cases i <;> cases o <;> cases hold <;> cases sell <;> revert h <;> decide

@[legal_model, legal_non_action] inductive SecretSubject where
  | venue | broker | clearing | service | staff
  deriving DecidableEq

@[legal_model] def secretSubjects : LegalModel (List SecretSubject) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 41 "2"
       "证券交易场所、证券公司、证券登记结算机构、证券服务机构及其工作人员"
     methods := [.literal]
     conclusion := "四类机构本身及各自工作人员均受约束。"
     scopeNote := "只列本款所指类别，个案归类另核。" },
   [.venue, .broker, .clearing, .service, .staff]⟩

@[legal_model] def secretSubjectsMapping : LegalModel.EnumerationMapping secretSubjects where
  entries := [("证券交易场所", [.venue]),
              ("证券公司", [.broker]),
              ("证券登记结算机构", [.clearing]),
              ("证券服务机构", [.service]),
              ("其工作人员", [.staff])]

@[legal_model] def secretDisclosure : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 41 "2"
       "证券交易场所、证券公司、证券登记结算机构、证券服务机构及其工作人员不得泄露所知悉的商业秘密。"
     methods := [.literal]
     conclusion := "属于列明机构或其工作人员，且知悉商业秘密并泄露该秘密，才命中本款。"
     scopeNote := "机构与个人身份矛盾、主体未核或范围外保留未定。泄露事实独立于资料的秘密属性。"
     externalFacts := ["按列明机构核实机构身份或任职关系，核实所知信息是否为商业秘密及是否泄露。"] },
   fun organ staff knownSecret leaked =>
     if organ = .established ∧ staff = .established then .undetermined
     else if (organ.or staff) = .established then knownSecret.and leaked else .undetermined⟩

theorem trading_secret_disclosure (i s k l : FactStatus) :
    secretDisclosure.expected i s k l =
      if (i = .established ↔ s = .established) then .undetermined
      else if k = .negated ∨ l = .negated then .negated
      else if k = .established ∧ l = .established then .established
      else .undetermined := by
  cases i <;> cases s <;> cases k <;> cases l <;> decide

@[legal_model, legal_non_action] inductive IssueDocument where
  | audit | opinion | other
  deriving DecidableEq

@[legal_model] def documents : LegalModel (List IssueDocument) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 42 "1"
       "审计报告或者法律意见书等文件"
     methods := [.literal]
     conclusion := "除两类明列文件外，其他文件是否属于本款须另核。"
     scopeNote := "只列本款所指类别，个案归类另核。" },
   [.audit, .opinion, .other]⟩

@[legal_model] def documentsMapping : LegalModel.EnumerationMapping documents where
  entries := [("审计报告", [.audit]),
              ("法律意见书", [.opinion]),
              ("等文件", [.other])]

/-- 同一证券的承销首日、期满日和拟买卖日。缺证用整个日期组未定表示。 -/
@[legal_model] structure Window where
  first : Ymd
  last : Ymd
  trade : Ymd

@[legal_model] def blackout : LegalModel (Option Window → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 42 "1"
       "为证券发行出具审计报告或者法律意见书等文件的证券服务机构和人员，在该证券承销期内和期满后六个月内，不得买卖该证券。"
     methods := [.literal]
     conclusion := "承销首日起至期满后六个自然月末日均在禁止期内。"
     scopeNote := "单查期间。缺日期、无效日期或首尾倒置退回核实。"
     assumptions := ["按期满日加六个月，无对应日取月末，不作休假日顺延。"]
     externalFacts := ["承销首尾日、交易日。"] },
   fun dates =>
     match dates with
     | none => .undetermined
     | some w =>
       if w.first.valid && w.last.valid && w.trade.valid && w.first.le w.last then
         match w.last.addMonthsClamped? 6 with
         | none => .undetermined
         | some stop => ofBool (w.first.le w.trade && w.trade.le stop)
       else .undetermined⟩

@[legal_model] def issueTradingBar : LegalModel (FactStatus → FactStatus → Option Window → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 42 "1"
       "为证券发行出具审计报告或者法律意见书等文件的证券服务机构和人员，在该证券承销期内和期满后六个月内，不得买卖该证券。"
     methods := [.literal]
     conclusion := "为该次证券发行出具相关文件的证券服务机构和人员，在禁止期内不得买卖同一证券。"
     scopeNote := "主体与出具文件事实未确认时不判本款禁令。期间外不推定交易合法。"
     externalFacts := ["是否为相应机构或人员且为该次发行出具所列范围的文件，是否同一证券。"] },
   fun covered same dates =>
     if covered = .established then same.and (blackout.expected dates) else .undetermined⟩

theorem issue_bar_scope (c s : FactStatus) (d : Option Window) :
    issueTradingBar.expected c s d =
      if c ≠ .established then .undetermined
      else if s = .negated ∨ blackout.expected d = .negated then .negated
      else if s = .established ∧ blackout.expected d = .established then .established
      else .undetermined := by
  simp only [issueTradingBar]
  generalize blackout.expected d = v
  cases c <;> cases s <;> cases v <;> decide

theorem issue_dates_missing (c s : FactStatus) :
    issueTradingBar.expected c s none =
      if c = .established ∧ s = .negated then .negated else .undetermined := by
  cases c <;> cases s <;> decide

theorem issue_window_invalid (w : Window)
    (h : ¬ (w.first.valid ∧ w.last.valid ∧ w.trade.valid ∧ w.first.le w.last) ∨
      w.last.addMonthsClamped? 6 = none) :
    blackout.expected (some w) = .undetermined := by
  simp only [blackout, Bool.and_eq_true]
  rcases h with h | h
  · simp only [and_assoc, h, ↓reduceIte]
  · rw [h]
    split <;> rfl

/-- 同时覆盖首日、末日及其前后任意有效交易日。 -/
theorem issue_six_month_interval (w : Window) (stop : Ymd)
    (h : w.first.valid ∧ w.last.valid ∧ w.trade.valid ∧ w.first.le w.last)
    (hs : w.last.addMonthsClamped? 6 = some stop) :
    issueTradingBar.expected .established .established (some w) =
      if w.first.le w.trade ∧ w.trade.le stop then .established else .negated := by
  simp only [issueTradingBar, blackout, h.1, h.2.1, h.2.2.1, h.2.2.2, hs,
    Bool.true_and, ↓reduceIte, established_and]
  cases w.first.le w.trade <;> cases w.trade.le stop <;> decide

/-- 对任何合法且有序的承销日期，逐日检验末日前、当日、次日。
前一日与次日由日历函数核实，明确给出相邻日期的先后与有效性。 -/
theorem issue_terminal_days (a b prev stop next : Ymd)
    (hab : a.valid ∧ b.valid ∧ a.le b)
    (hs : b.addMonthsClamped? 6 = some stop)
    (_before : stop.prevDay? = some prev) (_after : stop.nextDay? = some next)
    (hp : prev.valid ∧ a.le prev ∧ prev.le stop)
    (he : stop.valid ∧ a.le stop)
    (hn : next.valid ∧ next.le stop = false) :
    blackout.expected (some ⟨a, b, prev⟩) = .established ∧
    blackout.expected (some ⟨a, b, stop⟩) = .established ∧
    blackout.expected (some ⟨a, b, next⟩) = .negated := by
  have selfLe : stop.le stop = true := by simp [Ymd.le]
  simp [blackout, hab.1, hab.2.1, hab.2.2, hs, hp.1, hp.2.1, hp.2.2, he.1, he.2,
    hn.1, hn.2, selfLe, ofBool]

-- 8月31日届满，次年2月无对应日。
example : [⟨2025, 2, 27⟩, ⟨2025, 2, 28⟩, ⟨2025, 3, 1⟩].map
    (fun t => blackout.expected (some ⟨⟨2024, 8, 1⟩, ⟨2024, 8, 31⟩, t⟩)) =
    [.established, .established, .negated] := by decide

@[legal_model, legal_non_action] inductive FeeItem where
  | item | rate | rules
  deriving DecidableEq

@[legal_model] def feeItems : LegalModel (List FeeItem) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 43 "1"
       "收费项目、收费标准和管理办法"
     methods := [.literal]
     conclusion := "三项公开要求并列，缺一项即不完整。"
     scopeNote := "只列本款所指类别，个案归类另核。" },
   [.item, .rate, .rules]⟩

@[legal_model] def feeItemsMapping : LegalModel.EnumerationMapping feeItems where
  entries := [("收费项目", [.item]),
              ("收费标准", [.rate]),
              ("管理办法", [.rules])]

@[legal_model] def feeCheck : LegalModel (FactStatus → (FeeItem → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 43 "1"
       "证券交易的收费必须合理，并公开收费项目、收费标准和管理办法。"
     methods := [.literal]
     conclusion := "分别输出公开是否完整和合理性与公开是否同时满足。"
     scopeNote := "限证券交易收费，合理性单独核实，不设价格线。"
     externalFacts := ["收费是否合理和三项分别是否公开。"] },
   fun reasonable published =>
     let complete := FactStatus.all (feeItems.expected.map published)
     (complete, reasonable.and complete)⟩

theorem trading_fee_publicity (r : FactStatus) (p : FeeItem → FactStatus) :
    (feeCheck.expected r p).1 =
      if p .item = .negated ∨ p .rate = .negated ∨ p .rules = .negated then .negated
      else if p .item = .established ∧ p .rate = .established ∧ p .rules = .established
        then .established else .undetermined := by
  simp only [feeCheck, feeItems, List.map]
  generalize p .item = i
  generalize p .rate = a
  generalize p .rules = b
  cases i <;> cases a <;> cases b <;> decide

theorem trading_fee_combined (r : FactStatus) (p : FeeItem → FactStatus) :
    (feeCheck.expected r p).2 =
      if r = .negated ∨ (feeCheck.expected r p).1 = .negated then .negated
      else if r = .established then (feeCheck.expected r p).1 else .undetermined := by
  change r.and (feeCheck.expected r p).1 = _
  generalize (feeCheck.expected r p).1 = v
  cases r <;> cases v <;> decide

-- 按原文顺序同时锁定主引和全部辅引的位置。
example : [methodsListed.reading,
    methodCheck.reading,
    formsListed.reading,
    formCheck.reading,
    plans.reading,
    equities.reading,
    planPermission.reading,
    employeePositions.reading,
    secretSubjects.reading,
    secretDisclosure.reading,
    documents.reading,
    blackout.reading,
    issueTradingBar.reading,
    feeItems.reading,
    feeCheck.reading].map (fun r =>
      ((r.source.provision.article, r.source.provision.paragraph),
       r.supporting.map (fun x => (x.source.provision.article, x.source.provision.paragraph)))) =
    [((38, "1"), []),
     ((38, "1"), []),
     ((39, "1"), []),
     ((39, "1"), []),
     ((40, "3"), []),
     ((40, "3"), []),
     ((40, "3"), []),
     ((40, "3"), []),
     ((41, "2"), []),
     ((41, "2"), []),
     ((42, "1"), []),
     ((42, "1"), []),
     ((42, "1"), []),
     ((43, "1"), []),
     ((43, "1"), [])] := by rfl

end CnLaw.Semantics.CivilCommercial.SecuritiesTrading.ExchangeSafeguards
