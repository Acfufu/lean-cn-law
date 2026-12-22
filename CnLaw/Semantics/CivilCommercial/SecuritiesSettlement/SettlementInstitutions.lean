import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》证券登记结算机构
2019 年修订，2020-03-01 施行。第145、146条核设立，第148至150条核运营，第156条核解散。
每次核同一事项。主体身份与证据一致性先核，未确认时个案结论待核。
下文批准均专指国务院证券监督管理机构对相应事项的批准，交易场所批准另指国务院。
-/

namespace CnLaw.Semantics.SecuritiesSettlement.SettlementInstitutions
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Condition where
  | funds -- 自有资金
  | resources -- 必需场所和设施
  | further -- 监管机构另定条件
  deriving DecidableEq

@[legal_model] def conditions : LegalModel (List Condition) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 146 "1" "设立证券登记结算机构，应当具备下列条件："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 146 "1.1" "（一）自有资金不少于人民币二亿元；", .relatedProvision, "资金下限。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 146 "1.2" "（二）具有证券登记、存管和结算服务所必须的场所和设施；", .relatedProvision, "服务条件。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 146 "1.3" "（三）国务院证券监督管理机构规定的其他条件。", .relatedProvision, "其他条件。"⟩]
     conclusion := "三项累积适用，其他条件由外部核实。"
     scopeNote := "只核第一款，名称标示另查。" },
   [.funds, .resources, .further]⟩

@[legal_model] def conditionTerms : LegalModel.EnumerationMapping conditions :=
  { entries := [("自有资金不少于人民币二亿元", [.funds]),
                ("具有证券登记、存管和结算服务所必须的场所和设施", [.resources]),
                ("国务院证券监督管理机构规定的其他条件", [.further])] }

/-- 自有资金以分计，未知时仍可由其他条件明确不具备而否定合取。 -/
@[legal_model] def entryConditions :
    LegalModel (Option Nat → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := conditions.reading.source
     supporting := conditions.reading.supporting
     methods := [.literal]
     conclusion := "不少于含本数，场所和设施缺一不可。"
     scopeNote := "单查条件，不推定获批。"
     externalFacts := ["资金数额、场所与设施分别满足服务需要、其他规定条件全部满足。"] },
   fun fen site equipment further =>
     let check : Condition → FactStatus
       | .funds => match fen with
         | none => .undetermined
         | some n => .ofBool (decide (20000000000 ≤ n))
       | .resources => site.and equipment
       | .further => further
     FactStatus.all (conditions.expected.map check)⟩

theorem settlement_capital_test (n : Nat) (s e f : FactStatus) :
    (entryConditions.expected (some n) s e f = .established ↔
      n ≥ 20000000000 ∧ s = .established ∧ e = .established ∧ f = .established) ∧
    (entryConditions.expected (some n) s e f = .negated ↔
      n < 20000000000 ∨ s = .negated ∨ e = .negated ∨ f = .negated) := by
  by_cases h : 20000000000 ≤ n
  · simp only [entryConditions, conditions, h, decide_true, Nat.not_lt.mpr h]
    cases s <;> cases e <;> cases f <;> decide
  · simp only [entryConditions, conditions, h, decide_false, Nat.lt_of_not_ge h]
    cases s <;> cases e <;> cases f <;> decide

theorem settlement_capital_neighbors (s e f : FactStatus) :
    entryConditions.expected (some 19999999999) s e f = .negated ∧
    entryConditions.expected (some 20000000000) s e f = s.and (e.and f) ∧
    entryConditions.expected (some 20000000001) s e f = s.and (e.and f) := by
  cases s <;> cases e <;> cases f <;> decide

theorem settlement_missing_funds (s e f : FactStatus) :
    entryConditions.expected none s e f =
      if s = .negated ∨ e = .negated ∨ f = .negated then .negated else .undetermined := by
  cases s <;> cases e <;> cases f <;> decide

/-- 第一参数核拟设机构身份及材料一致性。批准与条件是两项独立检查。 -/
@[legal_model] def formation :
    LegalModel (FactStatus → FactStatus → Option Nat → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 145 "2" "设立证券登记结算机构必须经国务院证券监督管理机构批准。"
     methods := [.literal, .systematic]
     supporting := [⟨conditions.reading.source, .relatedProvision, "设立条件另核。"⟩] ++
       conditions.reading.supporting
     conclusion := "设立须批准，获批不能代替逐项核对设立条件。"
     scopeNote := "仅核两条的必要条件，不推论法人资格。"
     externalFacts := ["拟设对象及材料一致性、设立批准、资金和其余设立条件。"] },
   fun scope approved n s e f =>
     if scope = .established then approved.and (entryConditions.expected n s e f)
     else .undetermined⟩

theorem settlement_formation_verdict (x a : FactStatus) (n : Option Nat) (s e f : FactStatus) :
    let c := entryConditions.expected n s e f
    (formation.expected x a n s e f = .established ↔
      x = .established ∧ a = .established ∧ c = .established) ∧
    (formation.expected x a n s e f = .negated ↔
      x = .established ∧ (a = .negated ∨ c = .negated)) := by
  simp only [formation]
  generalize entryConditions.expected n s e f = c
  cases x <;> cases a <;> cases c <;> decide

@[legal_model, legal_non_action] inductive Venue where
  | exchange -- 证券交易所
  | national -- 国务院批准的其他全国性证券交易场所
  deriving DecidableEq

@[legal_model] def venues : LegalModel (List Venue) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 148 "1" "在证券交易所和国务院批准的其他全国性证券交易场所交易的证券的登记结算，应当采取全国集中统一的运营方式。"
     methods := [.literal]
     conclusion := "和连接两类场所，列举交易范围。"
     scopeNote := "按证券核查，不要求同时在两类场所交易。" },
   [.exchange, .national]⟩

@[legal_model] def venueTerms : LegalModel.EnumerationMapping venues :=
  { entries := [("证券交易所", [.exchange]), ("国务院批准的其他全国性证券交易场所", [.national])] }

@[legal_model] def centralized : LegalModel ((Venue → FactStatus) → FactStatus) :=
  ⟨{ source := venues.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 150 "1" "在证券交易所或者国务院批准的其他全国性证券交易场所交易的证券，应当全部存管在证券登记结算机构。",
       .relatedProvision, "同一场所范围在存管规则中用或者连接。"⟩]
     conclusion := "任一类交易成立即应全国集中统一运营。"
     scopeNote := "只核义务触发，不核实际履行。"
     externalFacts := ["该证券在各类场所交易的事实，含其他全国性场所获国务院批准。"] },
   fun traded => (venues.expected.map traded).foldr FactStatus.or .negated⟩

theorem settlement_venue_union (t : Venue → FactStatus) :
    (centralized.expected t = .established ↔
      t .exchange = .established ∨ t .national = .established) ∧
    (centralized.expected t = .negated ↔
      t .exchange = .negated ∧ t .national = .negated) := by
  change (FactStatus.or (t .exchange) ((t .national).or .negated) = _ ↔ _) ∧
    (FactStatus.or (t .exchange) ((t .national).or .negated) = _ ↔ _)
  cases t .exchange <;> cases t .national <;> decide

@[legal_model, legal_non_action] inductive Trustee where
  | depository -- 证券登记结算机构
  | otherQualified -- 依法从事相应业务的其他机构
  deriving DecidableEq

@[legal_model] def trustees : LegalModel (List Trustee) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 148 "2" "前款规定以外的证券，其登记、结算可以委托证券登记结算机构或者其他依法从事证券登记、结算业务的机构办理。"
     methods := [.literal]
     supporting := [⟨venues.reading.source, .relatedProvision, "前款范围。"⟩]
     conclusion := "可以委托的对象分两类，第二类另有依法从业限定。"
     scopeNote := "仅前款以外的证券。" },
   [.depository, .otherQualified]⟩

@[legal_model] def trusteeTerms : LegalModel.EnumerationMapping trustees :=
  { entries := [("证券登记结算机构", [.depository]),
                ("其他依法从事证券登记、结算业务的机构", [.otherQualified])] }

/-- 两列分别核委托证券登记结算机构、委托其他机构的依据。 -/
@[legal_model] def delegation :
    LegalModel ((Venue → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := trustees.reading.source
     methods := [.literal]
     supporting := trustees.reading.supporting
     conclusion := "仅前款以外可援此款委托，其他机构须依法从事相应业务。"
     scopeNote := "按受托路径分别问有无本款依据，不判断具体合同效力或其他委托依据。"
     externalFacts := ["各场所交易事实、其他机构依法从事相应登记结算业务。"] },
   fun t lawful =>
     let outside := (centralized.expected t).not
     let route : Trustee → FactStatus
       | .depository => outside
       | .otherQualified => outside.and lawful
     (route .depository, route .otherQualified)⟩

theorem settlement_outside_routes (t : Venue → FactStatus) (l : FactStatus) :
    delegation.expected t l =
      if centralized.expected t = .established then (.negated, .negated)
      else if centralized.expected t = .negated then (.established, l)
      else (.undetermined, if l = .negated then .negated else .undetermined) := by
  simp only [delegation]
  generalize centralized.expected t = c
  cases c <;> cases l <;> decide

@[legal_model, legal_non_action] inductive Instrument where
  | charter -- 章程
  | rules -- 业务规则
  deriving DecidableEq

@[legal_model] def instruments : LegalModel (List Instrument) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 149 "1"
        "证券登记结算机构应当依法制定章程和业务规则，并经国务院证券监督管理机构批准。"
     methods := [.literal]
     conclusion := "两份文件均须制定和报经批准。"
     scopeNote := "仅第一句，参与人遵守义务另查。" },
   [.charter, .rules]⟩

@[legal_model] def instrumentTerms : LegalModel.EnumerationMapping instruments :=
  { entries := [("章程", [.charter]), ("业务规则", [.rules])] }

@[legal_model] def governance :
    LegalModel (FactStatus → (Instrument → FactStatus) → (Instrument → FactStatus) → FactStatus) :=
  ⟨{ source := instruments.reading.source
     methods := [.literal]
     conclusion := "两份文件各自依法制定并获批才满足本句。"
     scopeNote := "首参未确认机构身份与证据一致时待核，不判断文件效力。"
     externalFacts := ["主体及材料一致性、逐件依法制定和获批事实。"] },
   fun scope made approved =>
     if scope = .established then
       FactStatus.all (instruments.expected.map fun i => (made i).and (approved i))
     else .undetermined⟩

theorem settlement_document_checks (x : FactStatus) (m a : Instrument → FactStatus) :
    (governance.expected x m a = .established ↔
      x = .established ∧ ∀ i, m i = .established ∧ a i = .established) ∧
    (governance.expected x m a = .negated ↔
      x = .established ∧ ∃ i, m i = .negated ∨ a i = .negated) := by
  rw [show (∀ i, m i = .established ∧ a i = .established) ↔
       (m .charter = .established ∧ a .charter = .established) ∧
       (m .rules = .established ∧ a .rules = .established) from
        ⟨fun h => ⟨h _, h _⟩, fun h i => by cases i <;> simp [h]⟩,
      show (∃ i, m i = .negated ∨ a i = .negated) ↔
       (m .charter = .negated ∨ a .charter = .negated) ∨
       (m .rules = .negated ∨ a .rules = .negated) from by
        constructor
        · rintro ⟨i,h⟩
          cases i
          · exact .inl h
          · exact .inr h
        · rintro (h|h)
          · exact ⟨.charter,h⟩
          · exact ⟨.rules,h⟩]
  change ( (if x = .established then (m .charter |>.and (a .charter)).and
      (((m .rules).and (a .rules)).and .established) else FactStatus.undetermined) = _ ↔ _) ∧
    ( (if x = .established then (m .charter |>.and (a .charter)).and
      (((m .rules).and (a .rules)).and .established) else FactStatus.undetermined) = _ ↔ _)
  cases x <;> cases m .charter <;> cases a .charter <;> cases m .rules <;> cases a .rules <;> decide

@[legal_model] def custodyVenues : LegalModel (List Venue) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 150 "1"
        "在证券交易所或者国务院批准的其他全国性证券交易场所交易的证券，应当全部存管在证券登记结算机构。"
     methods := [.literal]
     conclusion := "或者连接两类可独立触发全部存管要求的场所。"
     scopeNote := "不涉及第二款挪用禁令。" },
   [.exchange, .national]⟩

@[legal_model] def custodyTerms : LegalModel.EnumerationMapping custodyVenues :=
  { entries := [("证券交易所", [.exchange]), ("国务院批准的其他全国性证券交易场所", [.national])] }

/-- 返回全部存管义务及该义务下的存管缺口。 -/
@[legal_model] def custody :
    LegalModel ((Venue → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := custodyVenues.reading.source
     methods := [.literal]
     conclusion := "在任一类场所交易均须全部存管，部分存管仍有缺口。"
     scopeNote := "只核本款，缺口否定不能推出全部业务合规。"
     externalFacts := ["同一证券的交易场所、是否全部存管在证券登记结算机构。"] },
   fun t full =>
     let duty := (custodyVenues.expected.map t).foldr FactStatus.or .negated
     (duty, duty.and full.not)⟩

theorem settlement_custody_alignment (t : Venue → FactStatus) (f : FactStatus) :
    (custody.expected t f).1 = centralized.expected t ∧
    ((custody.expected t f).2 = .established ↔
      centralized.expected t = .established ∧ f = .negated) ∧
    ((custody.expected t f).2 = .negated ↔
      centralized.expected t = .negated ∨ f = .established) := by
  change centralized.expected t = centralized.expected t ∧
    ((centralized.expected t).and f.not = _ ↔ _) ∧
    ((centralized.expected t).and f.not = _ ↔ _)
  generalize centralized.expected t = d
  cases d <;> cases f <;> decide

theorem settlement_one_market (t : Venue → FactStatus)
    (h : t .exchange = .established ∨ t .national = .established) (l : FactStatus) :
    custody.expected t .negated = (.established, .established) ∧
    delegation.expected t l = (.negated, .negated) := by
  have hc := (settlement_venue_union t).1.mpr h
  have hs := settlement_custody_alignment t .negated
  exact ⟨Prod.ext (hs.1.trans hc) (hs.2.1.mpr ⟨hc, rfl⟩), by rw [settlement_outside_routes, ite_eq_left hc]⟩

/-- 首参为机构身份与材料一致性。分别返回批准要求和该要求下尚缺批准的状态。 -/
@[legal_model] def dissolution :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 156 "1"
        "证券登记结算机构申请解散，应当经国务院证券监督管理机构批准。"
     methods := [.literal]
     conclusion := "申请解散即须批准，已获批准只消除缺口。"
     scopeNote := "否认申请却确认该申请获批时待核。不判解散生效或清算完成。"
     externalFacts := ["机构身份与材料一致性、是否申请解散、该申请是否获批。"] },
   fun scope applied approved =>
     if applied = .negated ∧ approved = .established then (.undetermined, .undetermined)
     else if scope = .established then (applied, applied.and approved.not)
     else (.undetermined, .undetermined)⟩

theorem settlement_exit_review (x p a : FactStatus) :
    dissolution.expected x p a =
      if x ≠ .established ∨ (a = .established ∧ p = .negated) then (.undetermined, .undetermined)
      else if p = .negated then (.negated, .negated)
      else if a = .established then (p, .negated)
      else if p = .established ∧ a = .negated then (.established, .established)
      else (p, .undetermined) := by
  cases x <;> cases p <;> cases a <;> decide

example :
    let refs := [conditions.reading, entryConditions.reading, formation.reading,
      venues.reading, centralized.reading, trustees.reading, delegation.reading, instruments.reading,
      governance.reading, custodyVenues.reading, custody.reading, dissolution.reading]
    (refs.flatMap fun r => r.source :: r.supporting.map (·.source)).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(146,"1"), (146,"1.1"), (146,"1.2"), (146,"1.3"),
       (146,"1"), (146,"1.1"), (146,"1.2"), (146,"1.3"),
       (145,"2"), (146,"1"), (146,"1.1"), (146,"1.2"), (146,"1.3"),
       (148,"1"), (148,"1"), (150,"1"), (148,"2"), (148,"1"),
       (148,"2"), (148,"1"), (149,"1"), (149,"1"), (150,"1"), (150,"1"), (156,"1")] := by rfl

end CnLaw.Semantics.SecuritiesSettlement.SettlementInstitutions
