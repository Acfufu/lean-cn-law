import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》禁止的交易行为（2019年修订，2020-03-01施行）
第54条职务信息、第55条撤单、第56条虚假或误导性信息、第57条佣金诱导、
第58条账户借贷、第59条资金来源。每次只核同一行为及其直接相关事实。
主体须先核实。否定只针对所查路径，不能推断行为合法。冲突证据按未定输入。
-/

namespace CnLaw.Semantics.Securities.TradingControls
open CnLaw CnLaw.Organization
open FactStatus (established negated undetermined)

-- 从独立的肯定、否定条件刻画三值结果，剩余情形必为未定。
@[legal_auxiliary "三值合取的否定真值表"] private theorem andNo (a b : FactStatus) :
    a.and b = negated ↔ a = negated ∨ b = negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定真值表"] private theorem orYes (a b : FactStatus) :
    a.or b = established ↔ a = established ∨ b = established := by
  cases a <;> cases b <;> decide

@[legal_model, legal_non_action] inductive Staff where
  | venue | broker | registry | service | finance | regulator | association
  deriving DecidableEq

@[legal_model] def staff : LegalModel (List Staff) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 54 "1"
       "证券交易场所、证券公司、证券登记结算机构、证券服务机构和其他金融机构的从业人员、有关监管部门或者行业协会的工作人员"
     methods := [.literal]
     conclusion := "前五类指从业人员，后两类指工作人员，不将机构本身纳入。"
     scopeNote := "仅核本款明列范围。" },
   [.venue, .broker, .registry, .service, .finance, .regulator, .association]⟩

@[legal_model] def staffTerms : LegalModel.EnumerationMapping staff :=
  { entries := [("证券交易场所", [.venue]),
                ("证券公司", [.broker]),
                ("证券登记结算机构", [.registry]),
                ("证券服务机构", [.service]),
                ("其他金融机构", [.finance]),
                ("有关监管部门", [.regulator]),
                ("行业协会", [.association])] }

@[legal_model] def privilegedUse : LegalModel ((Staff → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 54 "1"
       "禁止证券交易场所、证券公司、证券登记结算机构、证券服务机构和其他金融机构的从业人员、有关监管部门或者行业协会的工作人员，利用因职务便利获取的内幕信息以外的其他未公开的信息，违反规定，从事与该信息相关的证券交易活动，或者明示、暗示他人从事相关交易活动。"
     methods := [.literal]
     conclusion := "至少一种身份已核实。职务便利取得、利用其他未公开信息、违反规定是三条行为路径的共同条件。"
     scopeNote := "不判断内幕交易或第2款赔偿。"
     externalFacts := ["逐类身份、因职务便利取得、所用信息未公开且不属内幕信息、违规依据及交易关联性。"] },
   fun role access useOther unpublished breach trade explicitTip implicitTip =>
     if staff.expected.any (fun x => decide (role x = established)) then
       (((access.and useOther).and unpublished).and breach).and ((trade.or explicitTip).or implicitTip)
     else undetermined⟩

-- 只有暗示路径成立，身份为行业协会工作人员，其余交易路径待查。
example : privilegedUse.expected (fun x => if x = .association then established else undetermined)
    established established established established undetermined undetermined established =
      established := by rfl

theorem securities_staff_scope (r : Staff → FactStatus) :
    staff.expected.any (fun x => decide (r x = established)) = true ↔
      ∃ x, r x = established := by
  rw [List.any_eq_true]
  constructor
  · rintro ⟨x, _, h⟩
    exact ⟨x, of_decide_eq_true h⟩
  · rintro ⟨x, h⟩
    exact ⟨x, by cases x <;> decide, decide_eq_true h⟩

theorem securities_privileged_paths (r : Staff → FactStatus) (a u w b t e i : FactStatus) :
    (privilegedUse.expected r a u w b t e i = established ↔
      (∃ x, r x = established) ∧ (((a = established ∧ u = established) ∧ w = established) ∧ b = established) ∧
        ((t = established ∨ e = established) ∨ i = established)) ∧
    (privilegedUse.expected r a u w b t e i = negated ↔
      (∃ x, r x = established) ∧ ((((a = negated ∨ u = negated) ∨ w = negated) ∨ b = negated) ∨
        (t = negated ∧ e = negated) ∧ i = negated)) := by
  simp only [privilegedUse]
  split <;> rename_i h <;> rw [securities_staff_scope] at h <;>
    simp [h, FactStatus.and_eq_established_iff, orYes, andNo,
    FactStatus.or_eq_negated_iff, and_self]

@[legal_model] def orderPattern : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 55 "1"
       "禁止任何人以下列手段操纵证券市场，影响或者意图影响证券交易价格或者证券交易量："
     methods := [.literal]
     conclusion := "第4项的撤单手段还须与价格或交易量的影响或意图相结合。"
     scopeNote := "只核第4项，不排除其他操纵手段。"
     externalFacts := ["申报不以成交为目的、频繁程度、规模、撤销该申报及操纵的影响或意图。"]
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 55 "1.4"
       "（四）不以成交为目的，频繁或者大量申报并撤销申报；", .relatedProvision, "撤单手段的构成。"⟩] },
   fun noIntentToExecute frequent large cancelled price volume intendPrice intendVolume =>
     ((noIntentToExecute.and (frequent.or large)).and cancelled).and
       ((price.or volume).or (intendPrice.or intendVolume))⟩

theorem securities_withdrawal_test (n f l c p v i j : FactStatus) :
    (orderPattern.expected n f l c p v i j = established ↔
      ((n = established ∧ (f = established ∨ l = established)) ∧ c = established) ∧
        ((p = established ∨ v = established) ∨ i = established ∨ j = established)) ∧
    (orderPattern.expected n f l c p v i j = negated ↔
      ((n = negated ∨ f = negated ∧ l = negated) ∨ c = negated) ∨
        (p = negated ∧ v = negated) ∧ i = negated ∧ j = negated) := by
  simp only [orderPattern, FactStatus.and_eq_established_iff, orYes, andNo,
    FactStatus.or_eq_negated_iff, and_self]

/-- 即使价量都未改变，意图影响交易量也足够。少了撤销事实则不能认定本项。 -/
theorem securities_intent_without_effect (f c : FactStatus) :
    orderPattern.expected established f established c negated negated negated established = c := by
  cases f <;> cases c <;> rfl

@[legal_model] def disruption : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 56 "1"
       "禁止任何单位和个人编造、传播虚假信息或者误导性信息，扰乱证券市场。"
     methods := [.literal]
     conclusion := "编造与传播各可成立，信息虚假或有误导性，另查扰乱市场。"
     scopeNote := "限同一信息及该行为造成的扰乱。" },
   fun fabricate spread falseInfo misleading disrupt =>
     ((fabricate.or spread).and (falseInfo.or misleading)).and disrupt⟩

@[legal_model] def investorClaim : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 56 "4"
       "编造、传播虚假信息或者误导性信息，扰乱证券市场，给投资者造成损失的，应当依法承担赔偿责任。"
     methods := [.literal]
     conclusion := "在第1款行为之外另查给投资者造成的损失。"
     scopeNote := "只核本款赔偿触发，不计算赔偿额。"
     externalFacts := ["投资者损失及其与行为的因果关系。"]
     supporting := [⟨disruption.reading.source, .relatedProvision, "同一扰乱行为。"⟩] },
   fun f s x m d loss => (disruption.expected f s x m d).and loss⟩

theorem securities_disruption_test (f s x m d : FactStatus) :
    (disruption.expected f s x m d = established ↔
      ((f = established ∨ s = established) ∧ (x = established ∨ m = established)) ∧ d = established) ∧
    (disruption.expected f s x m d = negated ↔
      ((f = negated ∧ s = negated) ∨ x = negated ∧ m = negated) ∨ d = negated) := by
  simp only [disruption, FactStatus.and_eq_established_iff, orYes, andNo,
    FactStatus.or_eq_negated_iff, and_self]

theorem securities_investor_claim (f s x m d l : FactStatus) :
    (investorClaim.expected f s x m d l = established ↔
      (((f = established ∨ s = established) ∧ (x = established ∨ m = established)) ∧ d = established) ∧ l = established) ∧
    (investorClaim.expected f s x m d l = negated ↔
      (((f = negated ∧ s = negated) ∨ x = negated ∧ m = negated) ∨ d = negated) ∨ l = negated) := by
  simp only [investorClaim, disruption, FactStatus.and_eq_established_iff, orYes, andNo,
    FactStatus.or_eq_negated_iff, and_self]

theorem securities_misleading_loss (loss : FactStatus) :
    disruption.expected negated established negated established established = established ∧
    investorClaim.expected negated established negated established established loss = loss := by
  cases loss <;> exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive BrokerRole where
  | firm | employee
  deriving DecidableEq

@[legal_model] def brokers : LegalModel (List BrokerRole) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 57 "1"
       "证券公司及其从业人员"
     methods := [.literal]
     conclusion := "任一身份均可。同一主体同时确认为公司和自然人从业者时须核查。"
     scopeNote := "仅核本款明列范围。" },
   [.firm, .employee]⟩

@[legal_model] def brokersTerms : LegalModel.EnumerationMapping brokers :=
  { entries := [("证券公司", [.firm]),
                ("其从业人员", [.employee])] }

@[legal_model] def churning : LegalModel ((BrokerRole → FactStatus) → FactStatus → FactStatus →
    FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 57 "1"
       "禁止证券公司及其从业人员从事下列损害客户利益的行为："
     methods := [.literal]
     conclusion := "核实主体后，查佣金目的、诱使及所涉买卖的不必要性。"
     scopeNote := "仅核第4项，将其作为列明的损害客户利益行为，不要求已经取得佣金。"
     externalFacts := ["公司或其从业人员身份、诱使客户买卖证券的目的及交易必要性。"]
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 57 "1.4"
       "（四）为牟取佣金收入，诱使客户进行不必要的证券买卖；", .relatedProvision, "目的与诱导对象。"⟩] },
   fun role commission induce unnecessary =>
     if brokers.expected.any (fun x => decide (role x = established)) &&
        !(brokers.expected.all (fun x => decide (role x = established))) then
       (commission.and induce).and unnecessary
     else undetermined⟩

@[legal_model] def clientClaim : LegalModel ((BrokerRole → FactStatus) → FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 57 "2"
       "违反前款规定给客户造成损失的，应当依法承担赔偿责任。"
     methods := [.literal]
     conclusion := "只沿佣金诱导路径核对前款违反及其造成的客户损失。"
     scopeNote := "未核实主体不下责任结论。其他项需另查。"
     externalFacts := ["客户因该行为遭受损失。"]
     supporting := [⟨churning.reading.source, .relatedProvision, "前款主体。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 57 "1.4"
       "（四）为牟取佣金收入，诱使客户进行不必要的证券买卖；", .relatedProvision, "限此项。"⟩] },
   fun role c i u loss =>
     if brokers.expected.any (fun x => decide (role x = established)) &&
        !(brokers.expected.all (fun x => decide (role x = established))) then
       (churning.expected role c i u).and loss
     else undetermined⟩

theorem securities_commission_test (r : BrokerRole → FactStatus) (c i u l : FactStatus) :
    let covered := (r .firm = established ∨ r .employee = established) ∧
      ¬ (r .firm = established ∧ r .employee = established)
    (churning.expected r c i u = established ↔
      covered ∧ (c = established ∧ i = established) ∧ u = established) ∧
    (churning.expected r c i u = negated ↔
      covered ∧ ((c = negated ∨ i = negated) ∨ u = negated)) ∧
    (clientClaim.expected r c i u l = established ↔
      covered ∧ ((c = established ∧ i = established) ∧ u = established) ∧ l = established) ∧
    (clientClaim.expected r c i u l = negated ↔
      covered ∧ (((c = negated ∨ i = negated) ∨ u = negated) ∨ l = negated)) := by
  cases hf : r .firm <;> cases he : r .employee <;>
    simp [churning, clientClaim, brokers, hf, he, FactStatus.and_eq_established_iff, andNo]

example (c i u l : FactStatus) :
    clientClaim.expected (fun _ => established) c i u l = undetermined := by rfl

theorem securities_commission_unverified (r : BrokerRole → FactStatus)
    (h : ∀ x, r x ≠ established) (c i u l : FactStatus) :
    churning.expected r c i u = undetermined ∧
    clientClaim.expected r c i u l = undetermined := by
  simp [churning, clientClaim, brokers, h]

/-- 句末交易限定修饰两支，或仅修饰紧邻的借用。两者均为待核的文义假设。 -/
@[legal_model, legal_non_action] inductive TradeScope where
  | both | borrowerOnly
  deriving DecidableEq

@[legal_model] def scopes : LegalModel (List TradeScope) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 58 "1"
       "出借自己的证券账户或者借用他人的证券账户从事证券交易"
     methods := [.literal]
     conclusion := "并列结构支持共用末尾限定，紧邻关系支持只限定借用。"
     scopeNote := "同一语段的两种分析，不表示有权机关已经采纳。" },
   [.both, .borrowerOnly]⟩

@[legal_model] def scopeTerms : LegalModel.EnumerationMapping scopes :=
  { entries := [("出借自己的证券账户或者借用他人的证券账户从事证券交易", [.both, .borrowerOnly])] }

@[legal_model] def accounts : LegalModel (TradeScope → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 58 "1"
       "任何单位和个人不得违反规定，出借自己的证券账户或者借用他人的证券账户从事证券交易。"
     methods := [.literal]
     conclusion := "同一借贷关系分别查双方违规依据。借方须交易，出借方按所选修饰范围核对。"
     scopeNote := "第一项为出借方，第二项为借用方。不选择优先读法。"
     externalFacts := ["本人账户借给他人、相对方以该账户从事证券交易及各方独立的违规依据。交易事实不预设已获出借。"] },
   fun scope loan traded lenderBreach borrowerBreach =>
     let lender := loan.and lenderBreach
     (if scope = .both then lender.and traded else lender,
      (loan.and traded).and borrowerBreach)⟩

theorem securities_account_sides (r : TradeScope) (a t l b : FactStatus) :
    ((accounts.expected r a t l b).1 = established ↔
      (a = established ∧ l = established) ∧ (r = .borrowerOnly ∨ t = established)) ∧
    ((accounts.expected r a t l b).1 = negated ↔
      (a = negated ∨ l = negated) ∨ r = .both ∧ t = negated) ∧
    ((accounts.expected r a t l b).2 = established ↔
      (a = established ∧ t = established) ∧ b = established) ∧
    ((accounts.expected r a t l b).2 = negated ↔
      (a = negated ∨ t = negated) ∨ b = negated) := by
  cases r <;> simp [accounts, andNo, FactStatus.and_eq_established_iff]

/-- 两种读法给出相反确定结论的事实域。 -/
theorem securities_loan_without_trade (a t l b : FactStatus) :
    ((accounts.expected .borrowerOnly a t l b).1 = established ∧
     (accounts.expected .both a t l b).1 = negated) ↔
      a = established ∧ l = established ∧ t = negated := by
  simp only [accounts, ↓reduceIte, reduceCtorEq, FactStatus.and_eq_established_iff, andNo]
  grind

theorem securities_account_disagreement (b : FactStatus) :
    Interpretation.DisagreeOn (fun _ : FactStatus => True)
      (fun t => (accounts.expected .borrowerOnly established t established b).1 = established)
      (fun t => (accounts.expected .both established t established b).1 = established) := by
  exact ⟨negated, trivial, Or.inl ⟨rfl, by intro h; cases h⟩⟩

example (b : FactStatus) :
    (accounts.expected .both established undetermined established b).1 = undetermined ∧
    (accounts.expected .borrowerOnly established undetermined established b).1 = established :=
  ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Fund where
  | fiscal | bank
  deriving DecidableEq

@[legal_model] def funds : LegalModel (List Fund) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 59 "2"
       "财政资金、银行信贷资金"
     methods := [.literal]
     conclusion := "两种资金分别核对，无须同时使用。"
     scopeNote := "仅核本款明列范围。" },
   [.fiscal, .bank]⟩

@[legal_model] def fundsTerms : LegalModel.EnumerationMapping funds :=
  { entries := [("财政资金", [.fiscal]),
                ("银行信贷资金", [.bank])] }

@[legal_model] def financing : LegalModel (FactStatus → (Fund → FactStatus) → (Fund → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 59 "2"
       "禁止投资者违规利用财政资金、银行信贷资金买卖证券。"
     methods := [.literal]
     conclusion := "先核投资者身份，再按资金逐笔查违规使用该来源买卖证券。"
     scopeNote := "只查第2款，不推断其他入市渠道合法。"
     externalFacts := ["每一来源均须将违规依据与实际使用该资金的证券买卖对应。"] },
   fun investor used breach =>
     if investor = established then
       (funds.expected.map fun x => (used x).and (breach x)).foldr FactStatus.or negated
     else undetermined⟩

theorem securities_funding_test (i : FactStatus) (u b : Fund → FactStatus) :
    (financing.expected i u b = established ↔ i = established ∧
      ((u .fiscal = established ∧ b .fiscal = established) ∨
       (u .bank = established ∧ b .bank = established))) ∧
    (financing.expected i u b = negated ↔ i = established ∧
      (u .fiscal = negated ∨ b .fiscal = negated) ∧
      (u .bank = negated ∨ b .bank = negated)) := by
  cases i <;> simp [financing, funds, orYes, FactStatus.or_eq_negated_iff,
    andNo, FactStatus.and_eq_established_iff]

-- 两类资金不得交叉拼接。身份已定，使用财政资金，但违规依据仅及银行信贷资金。
example : financing.expected established
    (fun x => if x = .fiscal then established else negated)
    (fun x => if x = .bank then established else negated) = negated := by rfl

-- 主引及逐项辅引按条文顺序核对。
example :
    [staff.reading, privilegedUse.reading, orderPattern.reading, disruption.reading, investorClaim.reading,
     brokers.reading, churning.reading, clientClaim.reading,
     scopes.reading, accounts.reading, funds.reading, financing.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun t => (t.source.provision.article, t.source.provision.paragraph))) =
    [((54, "1"), []),
     ((54, "1"), []),
     ((55, "1"), [(55, "1.4")]),
     ((56, "1"), []),
     ((56, "4"), [(56, "1")]),
     ((57, "1"), []),
     ((57, "1"), [(57, "1.4")]),
     ((57, "2"), [(57, "1"), (57, "1.4")]),
     ((58, "1"), []),
     ((58, "1"), []),
     ((59, "2"), []),
     ((59, "2"), [])] := by rfl

end CnLaw.Semantics.Securities.TradingControls
