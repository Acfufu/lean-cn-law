import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.NumericBounds

/-!
# 《中华人民共和国烟草专卖法》从收购到运输的主体与许可
2015-04-24 第三次修正并施行。https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_e3403edbcb0d4b469b4d430191d10030.html
第7、9、10条先分烟叶，再查同一笔收购。第12、14至16条分开核对开办、
年度超产及批零许可。第21条分别查持证和承运。均不判断处罚。
第12、15条逐件核对中央或省级批准文件，不据此认定不存在其他审批。
事实未核或证据冲突用 undetermined，分类或数量缺证用 none。
-/

namespace CnLaw.Semantics.TobaccoMonopoly.SupplyPermits
open CnLaw CnLaw.Organization CnLaw.Semantics.ComparisonConditions

@[legal_model, legal_non_action] inductive Leaf where
  | flueCured | listedSunAir | unlistedSunAir
  deriving DecidableEq, Repr

@[legal_model] def leafKinds :
    LegalModel (List Leaf) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 7 "1"
        "本法所称烟叶是指生产烟草制品所需的烤烟和名晾晒烟"
     methods := [.literal]
     conclusion := "按名录区分晾晒烟，生产用途另核。"
     scopeNote := "仅作本句的分类依据。" },
   [.flueCured, .listedSunAir]⟩

@[legal_model] def leafKindsTerms : LegalModel.EnumerationMapping leafKinds :=
  { entries := [("烤烟", [.flueCured]),
                ("名晾晒烟", [.listedSunAir])] }

@[legal_model] def marketKind :
    LegalModel (List Leaf) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 7 "2"
        "未列入名晾晒烟名录的其他晾晒烟可以在集市贸易市场出售。"
     methods := [.literal]
     conclusion := "集市出售许可指向名录外的其他晾晒烟。"
     scopeNote := "仅作本句的分类依据。" },
   [.unlistedSunAir]⟩

@[legal_model] def marketKindTerms : LegalModel.EnumerationMapping marketKind :=
  { entries := [("未列入名晾晒烟名录的其他晾晒烟", [.unlistedSunAir])] }

@[legal_model] def leafScope :
    LegalModel (Option Leaf → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 7 "1"
        "本法所称烟叶是指生产烟草制品所需的烤烟和名晾晒烟，名晾晒烟的名录由国务院烟草专卖行政主管部门规定。"
     methods := [.literal, .systematic]
     supporting := [⟨marketKind.reading.source, .relatedProvision, "集市出售不以生产用途为条件。"⟩]
     conclusion := "先查生产所需与法定品种，再独立查集市出售明文许可。"
     scopeNote := "第二项否定只说明第2款未给出该许可。"
     externalFacts := ["品种、主管部门名录归属和生产烟草制品所需事实。"] },
   fun kind needed =>
     match kind with
     | none => (needed.and .undetermined, .undetermined)
     | some k => (needed.and (.ofBool (decide (k ∈ leafKinds.expected))),
                  .ofBool (decide (k ∈ marketKind.expected)))⟩

theorem catalogue_switch (n : FactStatus) :
    leafScope.expected (some .flueCured) n = (n, .negated) ∧
    leafScope.expected (some .listedSunAir) n = (n, .negated) ∧
    leafScope.expected (some .unlistedSunAir) n = (.negated, .established) ∧
    leafScope.expected none n = (n.and .undetermined, .undetermined) := by
  cases n <;> decide

@[legal_model, legal_non_action] inductive Buyer where
  | company | entrustedUnit | otherUnit | individual
  deriving DecidableEq, Repr

@[legal_model] def contractParties :
    LegalModel (List Buyer) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 9 "2"
        "烟草公司或者其委托单位应当与烟叶种植者签订烟叶收购合同。"
     methods := [.literal]
     conclusion := "买方限公司或受其委托的单位。"
     scopeNote := "仅作本句的分类依据。" },
   [.company, .entrustedUnit]⟩

@[legal_model] def contractPartiesTerms : LegalModel.EnumerationMapping contractParties :=
  { entries := [("烟草公司", [.company]),
                ("其委托单位", [.entrustedUnit])] }

@[legal_model, legal_non_action] inductive Term where
  | area | price
  deriving DecidableEq, Repr

@[legal_model] def requiredTerms :
    LegalModel (List Term) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 9 "2"
        "烟叶收购合同应当约定烟叶种植面积、烟叶收购价格。"
     methods := [.literal]
     conclusion := "合同应同时约定两项内容。"
     scopeNote := "仅作本句的分类依据。" },
   [.area, .price]⟩

@[legal_model] def termMapping : LegalModel.EnumerationMapping requiredTerms :=
  { entries := [("烟叶种植面积", [.area]),
                ("烟叶收购价格", [.price])] }

@[legal_model] def contract :
    LegalModel (Option Buyer → FactStatus → FactStatus → (Term → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 9 "2"
        "烟草公司或者其委托单位应当与烟叶种植者签订烟叶收购合同。烟叶收购合同应当约定烟叶种植面积、烟叶收购价格。"
     methods := [.literal, .systematic]
     supporting := [⟨leafScope.reading.source, .relatedProvision, "取第一项核定标的。"⟩]
     conclusion := "第一项是本笔烟叶交易的签约义务，第二项核对与种植者签约且列齐条款。"
     scopeNote := "第二项只在主体和标的适用时评价，不判断合同效力。"
     externalFacts := ["买方、法定烟叶、与种植者签约和各项约定。"] },
   fun buyer leaf signed term =>
     let duty := leaf.and (match buyer with
       | none => .undetermined
       | some b => .ofBool (decide (b ∈ contractParties.expected)))
     (duty, if duty = .established then
       signed.and (FactStatus.all (requiredTerms.expected.map term)) else .undetermined)⟩

theorem contract_complete (b : Option Buyer) (leaf signed : FactStatus) (t : Term → FactStatus) :
    (contract.expected b leaf signed t).2 = .established ↔
      (b = some .company ∨ b = some .entrustedUnit) ∧ leaf = .established ∧
      signed = .established ∧ t .area = .established ∧ t .price = .established := by
  cases b with
  | none => cases leaf <;> simp [contract, FactStatus.and_eq_established_iff] <;> decide
  | some b =>
    cases b <;> cases leaf <;>
      simp [contract, contractParties, requiredTerms, FactStatus.ofBool, FactStatus.all, FactStatus.and_eq_established_iff] <;>
      decide

@[legal_model] def buyers :
    LegalModel (List Buyer) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 10 "1"
        "烟叶由烟草公司或者其委托单位按照国家规定的收购标准统一收购"
     methods := [.literal]
     conclusion := "统一收购主体和收购标准分别核实。"
     scopeNote := "仅作本句的分类依据。" },
   [.company, .entrustedUnit]⟩

@[legal_model] def buyersTerms : LegalModel.EnumerationMapping buyers :=
  { entries := [("烟草公司", [.company]),
                ("其委托单位", [.entrustedUnit])] }

@[legal_model] def excluded :
    LegalModel (List Buyer) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 10 "1"
        "其他单位和个人不得收购。"
     methods := [.literal]
     conclusion := "禁止收购指向其余单位和个人。"
     scopeNote := "仅作本句的分类依据。" },
   [.otherUnit, .individual]⟩

@[legal_model] def excludedTerms : LegalModel.EnumerationMapping excluded :=
  { entries := [("其他单位", [.otherUnit]),
                ("个人", [.individual])] }

@[legal_model] def purchase :
    LegalModel (Option Buyer → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 10 "1"
        "烟叶由烟草公司或者其委托单位按照国家规定的收购标准统一收购，其他单位和个人不得收购。"
     methods := [.literal, .systematic]
     supporting := [⟨leafScope.reading.source, .relatedProvision, "仅第一项成立时属于本法烟叶。"⟩]
     conclusion := "分别查其他主体收购禁令和统一收购的主体、国家标准两项条件。"
     scopeNote := "第二项不判断收购站点批准等其他要求。"
     externalFacts := ["买方、法定烟叶、符合国家收购标准。"] },
   fun buyer leaf standard =>
     match buyer with
     | none => (leaf.and .undetermined, .undetermined)
     | some b =>
       (leaf.and (.ofBool (decide (b ∈ excluded.expected))),
        if leaf = .established then
          (FactStatus.ofBool (decide (b ∈ buyers.expected))).and standard else .undetermined)⟩

theorem buyer_split (b : Buyer) (s : FactStatus) :
    purchase.expected (some b) .established s =
      if b = .company ∨ b = .entrustedUnit then (.negated, s)
      else (.established, .negated) := by
  cases b <;> cases s <;> decide

theorem unknown_buyer (s : FactStatus) (t : Term → FactStatus) :
    purchase.expected none .established s = (.undetermined, .undetermined) ∧
    contract.expected none .established s t = (.undetermined, .undetermined) := by
  constructor <;> rfl

@[legal_model] def fullPurchase :
    LegalModel (Option Buyer → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 10 "2"
        "烟草公司及其委托单位对烟叶种植者按照烟叶收购合同约定的种植面积生产的烟叶，应当按照合同约定的收购价格，全部收购，不得压级压价，并妥善处理收购烟叶发生的纠纷。"
     methods := [.literal, .systematic]
     supporting := [⟨contractParties.reading.source, .relatedProvision, "复用同一买方身份范围。"⟩]
     conclusion := "按约定面积生产触发全收义务，另核是否按约定价格全收。"
     scopeNote := "不以价格缺失免除全收义务，不评价压级压价或纠纷处理。"
     externalFacts := ["买方、烟叶范围、种植者按合同约定面积生产、实际按合同价格全收。"] },
   fun buyer leaf withinArea performed =>
     let duty := (contract.expected buyer leaf .undetermined (fun _ => .undetermined)).1.and withinArea
     (duty, if duty = .established then performed else .undetermined)⟩

theorem area_controls (b : Option Buyer) (leaf area performed : FactStatus) :
    (fullPurchase.expected b leaf area performed).1 = .established ↔
      (b = some .company ∨ b = some .entrustedUnit) ∧ leaf = .established ∧ area = .established := by
  simp only [fullPurchase, contract, FactStatus.and_eq_established_iff]
  cases b with
  | none => cases leaf <;> cases area <;> decide
  | some b => cases b <;> cases leaf <;> cases area <;> decide

/-- 只改变名录事实，其他个人的收购禁令随之改变。 -/
theorem catalogue_purchase (s : FactStatus) :
    (purchase.expected (some .individual)
      (leafScope.expected (some .listedSunAir) .established).1 s).1 = .established ∧
    (purchase.expected (some .individual)
      (leafScope.expected (some .unlistedSunAir) .established).1 s).1 = .negated ∧
    (purchase.expected (some .individual)
      (leafScope.expected none .established).1 s).1 = .undetermined := by
  cases s <;> decide

theorem agreed_price (p : FactStatus) :
    fullPurchase.expected (some .company) .established .established p = (.established, p) ∧
    fullPurchase.expected (some .company) .established .undetermined p =
      (.undetermined, .undetermined) := by
  cases p <;> decide

example : fullPurchase.expected (some .entrustedUnit) .established .established .undetermined =
    (.established, .undetermined) := by decide

@[legal_model, legal_non_action] inductive Authority where
  | central | provincial
  deriving DecidableEq, Repr

@[legal_model] def productionOffice :
    LegalModel (List Authority) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 12 "1"
        "开办烟草制品生产企业，必须经国务院烟草专卖行政主管部门批准"
     methods := [.literal]
     conclusion := "开办审批只列国务院主管部门。"
     scopeNote := "仅作本句的分类依据。" },
   [.central]⟩

@[legal_model] def productionOfficeTerms : LegalModel.EnumerationMapping productionOffice :=
  { entries := [("国务院烟草专卖行政主管部门", [.central])] }

@[legal_model] def production :
    LegalModel (Option Authority → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 12 "1"
        "开办烟草制品生产企业，必须经国务院烟草专卖行政主管部门批准，取得烟草专卖生产企业许可证，并经工商行政管理部门核准登记；其分立、合并、撤销，必须经国务院烟草专卖行政主管部门批准，并向工商行政管理部门办理变更、注销登记手续。未取得烟草专卖生产企业许可证的，工商行政管理部门不得核准登记。"
     methods := [.literal]
     conclusion := "分开核验开办所需批准、取证、登记三项和无证时禁止核准登记。"
     scopeNote := "限开办生产企业。无证已登记不能补足要件，不判断登记效力。"
     externalFacts := ["本次批准文件的机关、取得生产企业许可证、工商核准登记。未查明批准机关填空。"] },
   fun office licensed registered =>
     let approval := match office with
       | none => FactStatus.undetermined
       | some x => .ofBool (decide (x ∈ productionOffice.expected))
     (approval.and (licensed.and registered), licensed.not)⟩

theorem opening_iff (o : Option Authority) (l d : FactStatus) :
    (production.expected o l d).1 = .established ↔
      o = some .central ∧ l = .established ∧ d = .established := by
  cases o with
  | none => cases l <;> cases d <;> decide
  | some x => cases x <;> cases l <;> cases d <;> decide

theorem no_registration (o : Option Authority) (d : FactStatus) :
    production.expected o .negated d = (.negated, .established) := by
  cases o with
  | none => cases d <;> decide
  | some x => cases x <;> cases d <;> decide

@[legal_model, legal_non_action] inductive Product where
  | cigarette | cigar
  deriving DecidableEq, Repr

@[legal_model] def planProducts :
    LegalModel (List Product) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 14 "1"
        "烟草制品生产企业根据市场销售情况，需要超过年度总产量计划生产卷烟、雪茄烟，必须经国务院烟草专卖行政主管部门批准。"
     methods := [.literal]
     conclusion := "两类制品适用年度总量控制。"
     scopeNote := "仅作本句的分类依据。" },
   [.cigarette, .cigar]⟩

@[legal_model] def planProductsTerms : LegalModel.EnumerationMapping planProducts :=
  { entries := [("卷烟", [.cigarette]),
                ("雪茄烟", [.cigar])] }

@[legal_model] def annual :
    LegalModel (Option Nat → Option Nat → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 14 "1"
        "烟草制品生产企业根据市场销售情况，需要超过年度总产量计划生产卷烟、雪茄烟，必须经国务院烟草专卖行政主管部门批准。"
     methods := [.literal]
     conclusion := "拟产量严格大于计划且有市场销售需要，触发报国务院烟草专卖行政主管部门批准的要求。第二项查触发且未获该批准。"
     scopeNote := "限企业卷烟、雪茄烟年度总量。未触发本句不能推出可自行超产。"
     externalFacts := ["同一企业同一年度同一精确计量单位的计划与拟产总量、市场需要、该次中央批准。"] },
   fun plan proposed market approved =>
     let excess := match plan, proposed with
       | some n, some q => FactStatus.ofBool (decide (q > n))
       | _, _ => .undetermined
     let duty := market.and excess
     (duty, duty.and approved.not)⟩

/-- 与共享的严格上界比较使用同一口径。 -/
example (n q : Nat) :
    (annual.expected (some n) (some q) .established .negated).1 =
      .ofBool (Bound.holds ⟨.gt, n, .count, ⟨"企业年度总量", "同一单位"⟩⟩ q) := by
  exact FactStatus.established_and _

/-- 是否须报批只看市场需要和超量事实，取得批准不改变这一判断。 -/
theorem annual_approval_duty_eq (plan proposed : Option Nat) (m a : FactStatus) :
    (annual.expected plan proposed m a).1 = m.and (match plan, proposed with
      | some n, some q => FactStatus.ofBool (decide (n < q))
      | _, _ => .undetermined) := by
  cases plan <;> cases proposed <;> rfl

/-- 单独核对缺批违反。超量且有市场需要时，批准待核则违反也待核。 -/
theorem annual_missing_approval_eq (plan proposed : Option Nat) (m a : FactStatus) :
    (annual.expected plan proposed m a).2 = (m.and (match plan, proposed with
      | some n, some q => FactStatus.ofBool (decide (n < q))
      | _, _ => .undetermined)).and a.not := by
  cases plan <;> cases proposed <;> rfl

-- 若已批准且超计划至少 2 就把首项改为否，拟产 102 时会错误地得到双否。
example (a : FactStatus) :
    annual.expected (some 100) (some 100) .established a = (.negated, .negated) ∧
    annual.expected (some 100) (some 101) .established a = (.established, a.not) ∧
    annual.expected (some 100) (some 102) .established a = (.established, a.not) := by
  cases a <;> decide

example :
    annual.expected (some 100) (some 102) .established .established =
      (.established, .negated) ∧
    annual.expected (some 100) (some 102) .established .undetermined =
      (.established, .undetermined) := by decide

theorem excess_iff (n q : Nat) (m a : FactStatus) :
    (annual.expected (some n) (some q) m a).2 = .established ↔
      m = .established ∧ n < q ∧ a = .negated := by
  by_cases h : n < q
  · cases m <;> cases a <;> simp [annual, GT.gt, h] <;> decide
  · cases m <;> cases a <;> simp [annual, GT.gt, h] <;> decide

theorem plan_edges (n : Nat) (a : FactStatus) :
    annual.expected (some (n+1)) (some n) .established a = (.negated, .negated) ∧
    annual.expected (some n) (some n) .established a = (.negated, .negated) ∧
    annual.expected (some n) (some (n+1)) .established a = (.established, a.not) := by
  cases a <;> simp [annual, GT.gt, show ¬ n + 1 < n by omega] <;> decide

theorem missing_total (x : Option Nat) (m a : FactStatus) :
    (annual.expected none x m a).1 = m.and .undetermined ∧
    (annual.expected x none m a).1 = m.and .undetermined := by
  cases x <;> constructor <;> rfl

@[legal_model] def wholesaleOffices :
    LegalModel (List Authority) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 15 "1"
        "经营烟草制品批发业务的企业，必须经国务院烟草专卖行政主管部门或者省级烟草专卖行政主管部门批准"
     methods := [.literal]
     conclusion := "两级均列入，具体权限依经营地域判断。"
     scopeNote := "仅作本句的分类依据。" },
   [.central, .provincial]⟩

@[legal_model] def wholesaleOfficesTerms : LegalModel.EnumerationMapping wholesaleOffices :=
  { entries := [("国务院烟草专卖行政主管部门", [.central]),
                ("省级烟草专卖行政主管部门", [.provincial])] }

@[legal_model] def wholesale :
    LegalModel (Option Authority → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 15 "1"
        "经营烟草制品批发业务的企业，必须经国务院烟草专卖行政主管部门或者省级烟草专卖行政主管部门批准，取得烟草专卖批发企业许可证，并经工商行政管理部门核准登记。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"1679", "2023-07-20"⟩ 12 "1"
        "申请领取烟草专卖批发企业许可证，进行跨省、自治区、直辖市经营的，应当向省级烟草专卖行政主管部门提出申请，由省级烟草专卖行政主管部门审查签署意见，报国务院烟草专卖行政主管部门审批发证。",
        .companionNorm, "跨省由国务院主管部门审批发证。"⟩,
       ⟨.inEdition ⟨"1679", "2023-07-20"⟩ 12 "2"
        "申请领取烟草专卖批发企业许可证，在省、自治区、直辖市范围内经营的，应当向企业所在地烟草专卖行政主管部门提出申请，由企业所在地烟草专卖行政主管部门审查签署意见，报省级烟草专卖行政主管部门审批发证。",
        .companionNorm, "省内由省级审批发证。"⟩]
     conclusion := "依实施条例第12条按跨省与否分配审批权，再查批发证及登记。"
     scopeNote := "限烟草制品批发企业，只核审批发证层级及持证登记，不核申请与初审。"
     externalFacts := ["本次批准文件的机关、跨省级区域经营、批发许可证、工商核准登记。"] },
   fun office across licensed registered =>
     let competent := match office with
       | none => FactStatus.undetermined
       | some x => (FactStatus.ofBool (decide (x ∈ wholesaleOffices.expected))).and
           (if x = Authority.central then across else across.not)
     competent.and (licensed.and registered)⟩

theorem wholesale_iff (o : Option Authority) (c l d : FactStatus) :
    wholesale.expected o c l d = .established ↔
      ((o = some .central ∧ c = .established) ∨ (o = some .provincial ∧ c = .negated)) ∧
      l = .established ∧ d = .established := by
  cases o with
  | none => cases c <;> cases l <;> cases d <;> decide
  | some x => cases x <;> cases c <;> cases l <;> cases d <;> decide

theorem provincial_limits (c : FactStatus) :
    production.expected (some .provincial) .established .established = (.negated, .negated) ∧
    wholesale.expected (some .provincial) c .established .established = c.not := by
  cases c <;> decide

@[legal_model, legal_non_action] inductive Retailer where
  | enterprise | individual
  deriving DecidableEq, Repr

@[legal_model] def retailers :
    LegalModel (List Retailer) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 16 "1"
        "经营烟草制品零售业务的企业或者个人"
     methods := [.literal]
     conclusion := "零售申请主体同时涵盖企业与个人。"
     scopeNote := "仅作本句的分类依据。" },
   [.enterprise, .individual]⟩

@[legal_model] def retailersTerms : LegalModel.EnumerationMapping retailers :=
  { entries := [("企业", [.enterprise]),
                ("个人", [.individual])] }

/-- 顺次给出法律中的受托县工商、已设县烟草主管部门路径，
以及实施细则中的县局、地市局办理路径。每项只查相应机关条件。 -/

@[legal_model] def retail :
    LegalModel (Option Retailer → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 16 "1"
        "经营烟草制品零售业务的企业或者个人，由县级人民政府工商行政管理部门根据上一级烟草专卖行政主管部门的委托，审查批准发给烟草专卖零售许可证。已经设立县级烟草专卖行政主管部门的地方，也可以由县级烟草专卖行政主管部门审查批准发给烟草专卖零售许可证。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "stma-2020-205" "烟草专卖许可证管理办法实施细则",
          "2021-03-31", 9, "1"⟩, "申请人申请领取烟草专卖零售许可证，从事烟草制品零售业务的，由其经营场所所在地县级烟草专卖局受理、审查和审批。"⟩,
          .companionNorm, "通常办理机关。"⟩,
       ⟨⟨⟨.pending "stma-2020-205" "烟草专卖许可证管理办法实施细则",
          "2021-03-31", 9, "2"⟩, "申请人经营场所所在地未设立县级烟草专卖局的，由地市级烟草专卖局受理、审查和审批。"⟩,
          .companionNorm, "未设县局的办理机关。"⟩]
     conclusion := "也可以保留委托路径。另据细则第9条按经营场所所在地是否设县局分流。"
     scopeNote := "分列法律与细则，不推定工商职权承继或具体许可有效。"
     externalFacts := ["零售申请人身份、上一级烟草主管部门对县工商的委托、当地县级烟草主管部门设立。"] },
   fun applicant mandate county =>
     match applicant with
     | some x => if x ∈ retailers.expected then (mandate, county, county, county.not)
         else (.undetermined, .undetermined, .undetermined, .undetermined)
     | none => (.undetermined, .undetermined, .undetermined, .undetermined)⟩

theorem retail_routes (x : Retailer) (d : FactStatus) :
    retail.expected (some x) d .established = (d, .established, .established, .negated) ∧
    retail.expected (some x) d .negated = (d, .negated, .negated, .established) ∧
    retail.expected (some x) d .undetermined = (d, .undetermined, .undetermined, .undetermined) := by
  cases x <;> cases d <;> decide

theorem applicant_missing (d c : FactStatus) :
    retail.expected none d c = (.undetermined, .undetermined, .undetermined, .undetermined) := rfl

/-- 无县局、无委托时，第16条两条路径均未满足，细则仍给出地市局。 -/
theorem city_fallback (x : Retailer) :
    retail.expected (some x) .negated .negated =
      (.negated, .negated, .negated, .established) := by
  cases x <;> decide

@[legal_model, legal_non_action] inductive Issuer where
  | department | authorizedBody
  deriving DecidableEq, Repr

@[legal_model] def issuers :
    LegalModel (List Issuer) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 21 "1"
        "托运或者自运烟草专卖品必须持有烟草专卖行政主管部门或者烟草专卖行政主管部门授权的机构签发的准运证"
     methods := [.literal]
     conclusion := "授权机构须有本次签发权限。"
     scopeNote := "仅作本句的分类依据。" },
   [.department, .authorizedBody]⟩

@[legal_model] def issuersTerms : LegalModel.EnumerationMapping issuers :=
  { entries := [("烟草专卖行政主管部门", [.department]),
                ("烟草专卖行政主管部门授权的机构", [.authorizedBody])] }

@[legal_model] def transport :
    LegalModel (FactStatus → FactStatus → FactStatus → Option Issuer → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_010", "2015-04-24"⟩ 21 "1"
        "托运或者自运烟草专卖品必须持有烟草专卖行政主管部门或者烟草专卖行政主管部门授权的机构签发的准运证；无准运证的，承运人不得承运。"
     methods := [.literal]
     conclusion := "依次判断持证义务、所持凭证是否满足要求、无证时承运人禁令。自运本身不推出存在承运人。"
     scopeNote := "限烟草专卖品。证件须按本次运输核定，不能只凭纸面存在认定有效。承运人身份独立核实。"
     externalFacts := ["托运、自运、持有本次有效准运证、签发主体类别、拟承运人身份。"] },
   fun consigned self held issuer carrier =>
     let duty := consigned.or self
     let competent := match issuer with
       | none => FactStatus.undetermined
       | some x => .ofBool (decide (x ∈ issuers.expected))
     let proof := held.and competent
     (duty, if duty = .established then proof else .undetermined,
       if carrier = .established then held.not else .undetermined)⟩

theorem permit_duty (c s h k : FactStatus) (i : Option Issuer) :
    (transport.expected c s h i k).1 = .established ↔
      c = .established ∨ s = .established := by
  change c.or s = .established ↔ _
  cases c <;> cases s <;> decide

theorem issuer_check (i : Issuer) (s k : FactStatus) :
    (transport.expected .established s .established (some i) k).2.1 = .established ∧
    (transport.expected .established s .established none k).2.1 = .undetermined := by
  cases i <;> cases s <;> constructor <;> rfl

/-- 自运持证但签发方不明时，凭证是否符合要求仍待核。 -/
theorem self_transport_unknown_issuer (c k : FactStatus) :
    (transport.expected c .established .established none k).2.1 = .undetermined := by
  cases c <;> rfl

-- 仅自运时，不能把签发方缺证误判为凭证合格或不合格。
example : transport.expected .negated .established .established none .negated =
    (.established, .undetermined, .undetermined) := by decide

theorem carrier_bar (c s h k : FactStatus) (i : Option Issuer) :
    (transport.expected c s h i k).2.2 = .established ↔
      k = .established ∧ h = .negated := by
  change (if k = .established then h.not else FactStatus.undetermined) = _ ↔ _
  cases k <;> cases h <;> decide

example : transport.expected .negated .established .negated none .negated =
    (.established, .negated, .undetermined) := by decide

-- 防止相邻条文或配套规范的条号误植。这里只回归定位，判断结果由上面的定理检验。
example :
    [leafKinds.reading, marketKind.reading, leafScope.reading,
     contractParties.reading, requiredTerms.reading, contract.reading,
     buyers.reading, excluded.reading, purchase.reading, fullPurchase.reading,
     productionOffice.reading, production.reading, planProducts.reading, annual.reading,
     wholesaleOffices.reading, wholesale.reading, retailers.reading, retail.reading,
     issuers.reading, transport.reading].map (fun r => r.source.provision.article) =
      [7, 7, 7, 9, 9, 9, 10, 10, 10, 10, 12, 12, 14, 14, 15, 15, 16, 16, 21, 21] := by
  rfl

example :
    (wholesale.reading.supporting ++ retail.reading.supporting).map
      (fun s => (s.source.provision.article, s.source.provision.paragraph)) =
      [(12, "1"), (12, "2"), (9, "1"), (9, "2")] := by
  rfl

end CnLaw.Semantics.TobaccoMonopoly.SupplyPermits
