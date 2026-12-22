import CnLaw.Semantics.Economic.Price.PricingAuthority

/-!
# 同一笔报价能否同时执行政府价格、限价与冻结决定

金额均为同一计价单位的分。只检查具体文件已经明确的闭区间、最高限价和固定冻结价。
是否同时适用须逐项核实，包括后令是否取代前令。情形消除与实际解除分开取证。
-/
namespace CnLaw.Semantics.PriceExecution

open CnLaw CnLaw.Organization CnLaw.Semantics.PricingAuthority

@[legal_source] def art3p4 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_030", "1998-05-01", 3, "4"⟩
  quotation := "政府指导价，是指依照本法规定，由政府价格主管部门或者其他有关部门，按照定价权限和范围规定基准价及其浮动幅度，指导经营者制定的价格。"

@[legal_source] def art3p5 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_030", "1998-05-01", 3, "5"⟩
  quotation := "政府定价，是指依照本法规定，由政府价格主管部门或者其他有关部门，按照定价权限和范围制定的价格。"

@[legal_source] def art12p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_030", "1998-05-01", 12, "1"⟩
  quotation := "经营者进行价格活动，应当遵守法律、法规，执行依法制定的政府指导价、政府定价和法定的价格干预措施、紧急措施。"

@[legal_source] def art30p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_030", "1998-05-01", 30, "1"⟩
  quotation := "当重要商品和服务价格显著上涨或者有可能显著上涨，国务院和省、自治区、直辖市人民政府可以对部分价格采取限定差价率或者利润率、规定限价、实行提价申报制度和调价备案制度等干预措施。"

@[legal_source] def art31p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_030", "1998-05-01", 31, "1"⟩
  quotation := "当市场价格总水平出现剧烈波动等异常状态时，国务院可以在全国范围内或者部分区域内采取临时集中定价权限、部分或者全面冻结价格的紧急措施。"

@[legal_source] def art32p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_030", "1998-05-01", 32, "1"⟩
  quotation := "依照本法第三十条、第三十一条的规定实行干预措施、紧急措施的情形消除后，应当及时解除干预措施、紧急措施。"

@[legal_model] def outsideBand : LegalModel (Nat → Nat → Nat → Prop) :=
  ⟨{ source := art3p4
     methods := [.literal, .systematic]
     conclusion := "经营者依基准价与浮动幅度定价时，超出核定上下界才构成本项偏离；单一定价按两端相同核对。"
     scopeNote := "只检查金额。上下界由具体定价文件换算，含端点，不预设对称幅度、取整规则或上下界有序。"
     externalFacts := ["每单位金额上下界与实际报价，均以分计。"]
     supporting := [⟨art3p5, .relatedProvision, "政府定价的单一金额情形"⟩] },
   fun loFen hiFen quoteFen => quoteFen < loFen ∨ hiFen < quoteFen⟩

theorem within_band_iff (loFen hiFen quoteFen : Nat) :
    ¬ outsideBand.expected loFen hiFen quoteFen ↔ loFen ≤ quoteFen ∧ quoteFen ≤ hiFen := by
  change ¬ (quoteFen < loFen ∨ hiFen < quoteFen) ↔ _
  omega

theorem fixed_price_iff (fixedFen quoteFen : Nat) :
    outsideBand.expected fixedFen fixedFen quoteFen ↔ quoteFen ≠ fixedFen := by
  change quoteFen < fixedFen ∨ fixedFen < quoteFen ↔ _
  omega

@[legal_model] def listedPriceApplies : LegalModel (PricingAct → FactStatus → FactStatus) :=
  ⟨{ source := art12p1
     methods := [.systematic]
     conclusion := "按第20条列举路径核验政府价格的执行依据，须同时核明定价权限和其余合法适用条件。"
     scopeNote := "否定只排除该路径。其他授权、个案效力争议及经营者能否拒绝执行另核。"
     externalFacts := ["定价行为及目录事实", "其他制定要求与对本交易的现时适用性"]
     supporting := [⟨centralPricing.reading.source, .relatedProvision, "中央定价"⟩,
       ⟨provincialPricing.reading.source, .relatedProvision, "地方部门定价"⟩,
       ⟨cityCountyPricing.reading.source, .relatedProvision, "市县政府定价"⟩] },
   fun act rest => (pricingSubjectListed.expected act).and rest⟩

theorem listed_basis_established_iff (act : PricingAct) (rest : FactStatus) :
    listedPriceApplies.expected act rest = .established ↔
      pricingSubjectListed.expected act = .established ∧ rest = .established := by
  exact FactStatus.and_eq_established_iff _ _

theorem listed_basis_negated_iff (act : PricingAct) (rest : FactStatus) :
    listedPriceApplies.expected act rest = .negated ↔
      pricingSubjectListed.expected act = .negated ∨ rest = .negated := by
  exact FactStatus.and_eq_negated_iff _ _

theorem listed_basis_undetermined_iff (act : PricingAct) (rest : FactStatus) :
    listedPriceApplies.expected act rest = .undetermined ↔
      (pricingSubjectListed.expected act = .undetermined ∧ rest ≠ .negated) ∨
      (pricingSubjectListed.expected act ≠ .negated ∧ rest = .undetermined) := by
  exact FactStatus.and_eq_undetermined_iff _ _

theorem city_county_basis_iff (w i rest : FactStatus) (ap au : Bool) :
    listedPriceApplies.expected ⟨.cityCountyGovernment, w, i, ap, au⟩ rest = .established ↔
      (au = true ∧ w = .established) ∧ rest = .established := by
  change FactStatus.and (pricingSubjectListed.expected _) rest = _ ↔ _
  rw [FactStatus.and_eq_established_iff, city_county_pricing_iff]

@[legal_model] def departure : LegalModel (FactStatus → Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := art12p1
     methods := [.systematic]
     conclusion := "已适用且报价越界才确认该项金额未执行。"
     scopeNote := "单项金额检查，适用性未知时越界保留待核。"
     externalFacts := ["对本笔交易的适用性、上下限和报价"]
     supporting := [⟨art3p4, .relatedProvision, "指导价"⟩, ⟨art3p5, .relatedProvision, "政府定价"⟩] },
   fun applies loFen hiFen quoteFen =>
     if quoteFen < loFen ∨ hiFen < quoteFen then applies else .negated⟩

theorem departure_iff (a : FactStatus) (loFen hiFen quoteFen : Nat) :
    departure.expected a loFen hiFen quoteFen = .established ↔
      a = .established ∧ outsideBand.expected loFen hiFen quoteFen := by
  simp only [departure, outsideBand]
  split <;> simp_all

@[legal_model] def nonExecution :
    LegalModel (FactStatus → FactStatus → FactStatus → Nat → Nat → Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := art12p1
     methods := [.systematic]
     conclusion := "同一经营者的同一报价，任一现行适用的政府价格、最高限价或冻结价未执行，即命中金额偏离。"
     scopeNote := "三个适用状态分别输入。情形消除触发及时解除要求，不据此推定已解除。只检查指定金额，不涵盖提价申报等程序。"
     externalFacts := ["三项要求各自是否合法且对本笔交易仍适用", "价格区间、限价、冻结价及报价"]
     supporting := [⟨art30p1, .relatedProvision, "规定限价"⟩,
       ⟨art31p1, .relatedProvision, "冻结价格"⟩, ⟨art32p1, .relatedProvision, "及时解除"⟩] },
   fun g c f loFen hiFen capFen frozenFen quoteFen =>
     (departure.expected g loFen hiFen quoteFen).or
       ((departure.expected c 0 capFen quoteFen).or (departure.expected f frozenFen frozenFen quoteFen))⟩

theorem non_execution_iff (g c f : FactStatus) (loFen hiFen capFen frozenFen quoteFen : Nat) :
    nonExecution.expected g c f loFen hiFen capFen frozenFen quoteFen = .established ↔
      (g = .established ∧ (quoteFen < loFen ∨ hiFen < quoteFen)) ∨
      (c = .established ∧ capFen < quoteFen) ∨ (f = .established ∧ quoteFen ≠ frozenFen) := by
  simp only [nonExecution, FactStatus.or_eq_established_iff, departure_iff,
    fixed_price_iff]
  simp [outsideBand]

theorem both_lifted (g : FactStatus) (loFen hiFen capFen frozenFen quoteFen : Nat) :
    nonExecution.expected g .negated .negated loFen hiFen capFen frozenFen quoteFen =
      departure.expected g loFen hiFen quoteFen := by
  simp [nonExecution, departure, FactStatus.or_negated]

theorem city_departure_iff (w i rest : FactStatus) (ap au : Bool) (loFen hiFen quoteFen : Nat) :
    departure.expected
      (listedPriceApplies.expected ⟨.cityCountyGovernment, w, i, ap, au⟩ rest)
      loFen hiFen quoteFen = .established ↔
      ((au = true ∧ w = .established) ∧ rest = .established) ∧
        (quoteFen < loFen ∨ hiFen < quoteFen) := by
  rw [departure_iff, city_county_basis_iff]
  rfl

theorem clear_iff (g c f : FactStatus) (loFen hiFen capFen frozenFen quoteFen : Nat) :
    nonExecution.expected g c f loFen hiFen capFen frozenFen quoteFen = .negated ↔
      (g = .negated ∨ loFen ≤ quoteFen ∧ quoteFen ≤ hiFen) ∧
      (c = .negated ∨ quoteFen ≤ capFen) ∧ (f = .negated ∨ quoteFen = frozenFen) := by
  have single (a : FactStatus) (lFen uFen : Nat) :
      departure.expected a lFen uFen quoteFen = .negated ↔ a = .negated ∨ lFen ≤ quoteFen ∧ quoteFen ≤ uFen := by
    simp only [departure]
    split <;> cases a <;> simp_all <;> omega
  have same : frozenFen ≤ quoteFen ∧ quoteFen ≤ frozenFen ↔ quoteFen = frozenFen := by omega
  simp [nonExecution, FactStatus.or_eq_negated_iff, single, same]

theorem pending_iff (g c f : FactStatus) (loFen hiFen capFen frozenFen quoteFen : Nat) :
    nonExecution.expected g c f loFen hiFen capFen frozenFen quoteFen = .undetermined ↔
      (g = .undetermined ∧ (quoteFen < loFen ∨ hiFen < quoteFen) ∨
       c = .undetermined ∧ capFen < quoteFen ∨ f = .undetermined ∧ quoteFen ≠ frozenFen) ∧
      (g ≠ .established ∨ loFen ≤ quoteFen ∧ quoteFen ≤ hiFen) ∧
      (c ≠ .established ∨ quoteFen ≤ capFen) ∧ (f ≠ .established ∨ quoteFen = frozenFen) := by
  have tri (a : FactStatus) :
      a = .undetermined ↔ ¬ (a = .established) ∧ ¬ (a = .negated) := by
    cases a <;> decide
  rw [tri, non_execution_iff, clear_iff]
  cases g <;> cases c <;> cases f <;> simp <;> omega

theorem cap_after_thaw (loFen hiFen capFen frozenFen quoteFen : Nat) :
    nonExecution.expected .established .established .negated loFen hiFen capFen frozenFen quoteFen = .negated ↔
      loFen ≤ quoteFen ∧ quoteFen ≤ hiFen ∧ quoteFen ≤ capFen := by
  rw [clear_iff]
  simp [and_assoc]

theorem feasible_after_thaw (loFen hiFen capFen frozenFen : Nat) :
    (∃ quoteFen, nonExecution.expected .established .established .negated loFen hiFen capFen frozenFen quoteFen =
      .negated) ↔ loFen ≤ hiFen ∧ loFen ≤ capFen := by
  simp only [cap_after_thaw]
  exact ⟨fun ⟨_, h, u, v⟩ => ⟨Nat.le_trans h u, Nat.le_trans h v⟩,
    fun ⟨u, v⟩ => ⟨loFen, Nat.le_refl _, u, v⟩⟩

theorem feasible_with_freeze (loFen hiFen capFen frozenFen : Nat) :
    (∃ quoteFen, nonExecution.expected .established .established .established loFen hiFen capFen frozenFen quoteFen =
      .negated) ↔ loFen ≤ frozenFen ∧ frozenFen ≤ hiFen ∧ frozenFen ≤ capFen := by
  simp [clear_iff, and_assoc]
  constructor
  · rintro ⟨_, l, u, c, rfl⟩
    exact ⟨l, u, c⟩
  · rintro ⟨l, u, c⟩
    exact ⟨frozenFen, l, u, c, rfl⟩

theorem incompatible_orders (loFen hiFen capFen frozenFen : Nat) (h : capFen < frozenFen) (quoteFen : Nat) :
    nonExecution.expected .established .established .established loFen hiFen capFen frozenFen quoteFen =
      .established := by
  rw [non_execution_iff]
  by_cases e : quoteFen = frozenFen
  · exact .inr (.inl ⟨rfl, e ▸ h⟩)
  · exact .inr (.inr ⟨rfl, e⟩)

theorem freeze_after_cap_lifted (loFen hiFen capFen frozenFen quoteFen : Nat) :
    nonExecution.expected .established .negated .established loFen hiFen capFen frozenFen quoteFen = .negated ↔
      loFen ≤ quoteFen ∧ quoteFen ≤ hiFen ∧ quoteFen = frozenFen := by
  simp [clear_iff, and_assoc]

theorem uncertain_freeze (loFen hiFen capFen frozenFen quoteFen : Nat)
    (h : loFen ≤ quoteFen) (u : quoteFen ≤ hiFen) (v : quoteFen ≤ capFen) (d : quoteFen ≠ frozenFen) :
    nonExecution.expected .established .established .undetermined loFen hiFen capFen frozenFen quoteFen =
      .undetermined := by
  have hd : quoteFen < frozenFen ∨ frozenFen < quoteFen := by omega
  simp [nonExecution, departure, Nat.not_lt.mpr h, Nat.not_lt.mpr u, Nat.not_lt.mpr v, hd,
    FactStatus.or]

example : nonExecution.expected .established .established .established 90 110 100 101 100 =
    .established := by decide
example : nonExecution.expected .established .established .negated 90 110 100 101 100 =
    .negated := by decide
example : nonExecution.expected .established .negated .established 90 110 100 101 100 =
    .established := by decide

end CnLaw.Semantics.PriceExecution
