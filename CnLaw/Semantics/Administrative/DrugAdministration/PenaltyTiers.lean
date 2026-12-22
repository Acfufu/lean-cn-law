import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国药品管理法》第115、116、118、120、122、123、124条 ·
# 假劣药与许可违法罚款档次

2019年8月26日修订，2019年12月1日起施行，全法共155条。
原文逐字核对仓库固定镜像的逐条规范层
（CnLawNational.N.Administrative.S007，锚点
lexifina/china-law@8cfb75cfc5）。

本专题只核七条：第115条未取得许可证生产、销售药品
货值金额十五倍以上三十倍以下罚款；第116条生产、销售
假药同倍数罚款与情节严重后果；第118条生产、销售假药
或者生产、销售劣药且情节严重时责任人员所获收入
百分之三十以上三倍以下罚款与拘留资格；第120条知道
或者应当知道而提供储存、运输等便利条件两档罚款；
第122条伪造、变造、出租、出借、非法买卖许可证或者
药品批准证明文件两档罚款与情节严重时责任人员罚款；
第123条骗取许可五十万元以上五百万元以下罚款与情节
严重时责任人员罚款；第124条第1款列举行为货值金额
十五倍以上三十倍以下罚款及第3款未经批准进口少量
境外已合法上市药品情节较轻时减轻或者免予处罚资格。

既有登记第117条（零售劣药上限倒挂发现）与第121条
（检验结论载明）不重证，故本专题不含第117、119、
121条；第119条使用假药、劣药转致销售假药、零售劣药
处罚不在本专题内。第124条第1款镜像引文在情节严重
责任人员句中截断（止于「并」），本专题只核截断前
完整的主罚款档次，不建模该款情节严重后果；第122条
镜像引文末句无句号，引文照镜像止于「按十万元计算」。
第124条第1款列举的各项行为在镜像该项中未逐项展开，
以「有第一款列举行为之一」为外部事实，不虚构各项内容。

金额约定：货值金额、违法收入、违法所得、所获收入与
罚款区间界限均以整数分计，倍数与金额档次含本数。
「不足X的，按X计算」表示计算基数取实际金额与X的
较大者；金额为零时仍按X计算，与金额无法核定严格
区分——无法核定以无金额表示，区间无结果，不套用
下限基数冒充已核定。百分之三十下限以整数分计时取
不低于所获收入百分之三十的最小整数分。情节严重
改变罚款档次时，情节严重未定使区间无结果，不以
普通档冒充；情节严重不改变主罚款档次时，主罚款
不被情节严重未定污染。并列触发情形各有独立三态
入参，已确立分支不被其他分支未定污染。区间无结果
只表示本条触发未成立或者尚不能确定，不编码为零
罚款。责令关闭、停产停业整顿、没收、吊销证件、
禁止从事药品生产经营活动等非金额后果，除明示建模
的触发结论外不在本专题结论内；「可以」处拘留或者
减轻、免予处罚只核资格，不建模为必然处罚。
-/

namespace CnLaw.Semantics.Administrative.DrugAdministration.PenaltyTiers
open CnLaw CnLaw.Organization

/-- 罚款区间：下限与上限，均以整数分计，含本数。 -/
@[legal_model] structure FineRange where
  floorCents : Nat
  ceilingCents : Nat
  deriving DecidableEq, Repr

/-- 附带情节严重后果触发结论的罚款结果。后果结论为
三态：确立表示条文规定的情节严重后果触发成立，
被否定表示该触发不成立，未定表示尚不能确定。 -/
@[legal_model] structure SeriousConsequenceResult where
  fine : Option FineRange
  seriousConsequence : FactStatus
  deriving DecidableEq, Repr

/-- 附带责任人员罚款的主罚款结果。责任人员罚款只在
条文规定的情节严重档出现时有区间。 -/
@[legal_model] structure PersonnelFineResult where
  fine : Option FineRange
  personnelFine : Option FineRange
  deriving DecidableEq, Repr

/-- 附带拘留资格的责任人员罚款结果。拘留资格为三态：
确立表示可以由公安机关处拘留的资格成立。 -/
@[legal_model] structure DetentionFineResult where
  fine : Option FineRange
  detentionEligibility : FactStatus
  deriving DecidableEq, Repr

/-! ## 第115条：未取得许可证生产、销售药品 -/

@[legal_model] def article115 :
    LegalModel (FactStatus → FactStatus → FactStatus → Option Nat →
      Option FineRange) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 115, "1"⟩,
        "未取得药品生产许可证、药品经营许可证或者医疗机构制剂许可证生产、销售药品的，责令关闭，没收违法生产、销售的药品和违法所得，并处违法生产、销售的药品（包括已售出和未售出的药品，下同）货值金额十五倍以上三十倍以下的罚款；货值金额不足十万元的，按十万元计算。"⟩
     methods := [.literal]
     conclusion := "未取得药品生产许可证、药品经营许可证或者医疗机构制剂许可证，且生产或者销售药品任一确立时，罚款为货值金额（不足十万元按十万元计算）十五倍至三十倍。"
     scopeNote := "只核第115条罚款倍数区间与十万元计算下限；责令关闭、没收不在本结论内；货值金额无法核定时区间无结果，不套用十万元下限冒充已核定，货值金额为零则按十万元计算。"
     externalFacts := ["是否未取得药品生产许可证、药品经营许可证或者医疗机构制剂许可证",
       "是否生产药品",
       "是否销售药品",
       "违法生产、销售的药品货值金额（整数分；无法核定时无金额）"] },
   fun unlicensed producing selling valueCents =>
     match unlicensed.and (producing.or selling), valueCents with
     | .established, some value =>
         some ⟨15 * max value 10000000, 30 * max value 10000000⟩
     | _, _ => none⟩

theorem article115_each_conduct_independent (valueCents : Nat) :
    article115.expected .established .established .undetermined
        (some valueCents) =
      some ⟨15 * max valueCents 10000000, 30 * max valueCents 10000000⟩ ∧
    article115.expected .established .undetermined .established
        (some valueCents) =
      some ⟨15 * max valueCents 10000000, 30 * max valueCents 10000000⟩ := by
  exact ⟨rfl, rfl⟩

theorem article115_floor_boundary :
    article115.expected .established .established .negated (some 0) =
        some ⟨150000000, 300000000⟩ ∧
      article115.expected .established .established .negated
          (some 9999999) = some ⟨150000000, 300000000⟩ ∧
      article115.expected .established .established .negated
          (some 10000000) = some ⟨150000000, 300000000⟩ ∧
      article115.expected .established .established .negated
          (some 10000001) = some ⟨150000015, 300000030⟩ := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem article115_gates (valueCents : Nat) :
    article115.expected .negated .established .established
        (some valueCents) = none ∧
      article115.expected .undetermined .established .established
        (some valueCents) = none ∧
      article115.expected .established .negated .negated
        (some valueCents) = none ∧
      article115.expected .established .undetermined .negated
        (some valueCents) = none ∧
      article115.expected .established .established .established
        none = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem article115_range_properties (valueCents : Nat)
    (range : FineRange)
    (h : article115.expected .established .established .negated
      (some valueCents) = some range) :
    range.floorCents ≤ range.ceilingCents ∧
      range.ceilingCents = 2 * range.floorCents ∧
      150000000 ≤ range.floorCents := by
  simp only [article115] at h
  cases h
  dsimp only
  omega

/-- 第115条全称规格：未取得许可证确立且生产或者销售任一确立时，对任意货值金额罚款恒为基数（不足十万元按十万元计算）十五倍至三十倍，上限倍数与下限同锁。 -/
theorem article115_fine_full (unlicensed producing selling : FactStatus)
    (amountCents : Nat) :
    unlicensed = .established →
      (producing = .established ∨ selling = .established) →
      article115.expected unlicensed producing selling (some amountCents) =
        some ⟨15 * max amountCents 10000000,
          30 * max amountCents 10000000⟩ := by
  intro hunlicensed hconduct
  cases unlicensed <;> cases producing <;> cases selling <;>
    first | rfl | (exfalso; contradiction)

/-- 第115条无结果全称规格：触发未确立（未取得许可证未确立，或者生产与销售均未确立的任意组合）或者货值金额无法核定时，对任意其余入参区间恒无结果。 -/
theorem article115_fine_none (unlicensed producing selling : FactStatus)
    (valueCents : Option Nat) :
    (¬ (unlicensed = .established ∧
        (producing = .established ∨ selling = .established)) ∨
      valueCents = none) →
    article115.expected unlicensed producing selling valueCents = none := by
  intro h
  cases unlicensed <;> cases producing <;> cases selling <;>
    cases valueCents <;> first | rfl | (exfalso; simp at h)

/-! ## 第116条：生产、销售假药 -/

@[legal_model] def article116 :
    LegalModel (FactStatus → FactStatus → FactStatus → Option Nat →
      SeriousConsequenceResult) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 116, "1"⟩,
        "生产、销售假药的，没收违法生产、销售的药品和违法所得，责令停产停业整顿，吊销药品批准证明文件，并处违法生产、销售的药品货值金额十五倍以上三十倍以下的罚款；货值金额不足十万元的，按十万元计算；情节严重的，吊销药品生产许可证、药品经营许可证或者医疗机构制剂许可证，十年内不受理其相应申请；药品上市许可持有人为境外企业的，十年内禁止其药品进口。"⟩
     methods := [.literal]
     conclusion := "生产或者销售假药任一确立时，罚款为货值金额（不足十万元按十万元计算）十五倍至三十倍；情节严重确立时吊销许可证件等严重后果触发成立，情节严重未定不改变主罚款档次。"
     scopeNote := "只核第116条罚款倍数区间、十万元计算下限与情节严重后果触发；没收、停产停业整顿、吊销批准证明文件不在本结论内；货值金额无法核定时区间无结果，与货值金额为零按十万元计算严格区分。"
     externalFacts := ["是否生产假药",
       "是否销售假药",
       "是否属于本法第一百一十六条所称情节严重",
       "违法生产、销售的药品货值金额（整数分；无法核定时无金额）"] },
   fun producing selling serious valueCents =>
     { fine :=
         match producing.or selling, valueCents with
         | .established, some value =>
             some ⟨15 * max value 10000000, 30 * max value 10000000⟩
         | _, _ => none
       seriousConsequence := (producing.or selling).and serious }⟩

theorem article116_each_conduct_independent (valueCents : Nat) :
    (article116.expected .established .undetermined .negated
        (some valueCents)).fine =
      some ⟨15 * max valueCents 10000000, 30 * max valueCents 10000000⟩ ∧
    (article116.expected .undetermined .established .negated
        (some valueCents)).fine =
      some ⟨15 * max valueCents 10000000, 30 * max valueCents 10000000⟩ := by
  exact ⟨rfl, rfl⟩

theorem article116_serious_undetermined_keeps_fine (valueCents : Nat) :
    (article116.expected .established .negated .undetermined
        (some valueCents)).fine =
      some ⟨15 * max valueCents 10000000, 30 * max valueCents 10000000⟩ ∧
    (article116.expected .established .negated .undetermined
        (some valueCents)).seriousConsequence = .undetermined ∧
    (article116.expected .established .negated .established
        (some valueCents)).seriousConsequence = .established ∧
    (article116.expected .negated .negated .established
        (some valueCents)).seriousConsequence = .negated := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem article116_floor_boundary :
    (article116.expected .established .negated .negated (some 0)).fine =
        some ⟨150000000, 300000000⟩ ∧
      (article116.expected .established .negated .negated
          (some 10000000)).fine = some ⟨150000000, 300000000⟩ ∧
      (article116.expected .established .negated .negated
          (some 10000001)).fine = some ⟨150000015, 300000030⟩ ∧
      (article116.expected .established .negated .negated none).fine =
        none := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem article116_gates (valueCents : Nat) :
    (article116.expected .negated .negated .established
        (some valueCents)).fine = none ∧
      (article116.expected .undetermined .negated .established
        (some valueCents)).fine = none := by
  exact ⟨rfl, rfl⟩

/-- 第116条全称规格：生产或者销售假药任一确立时，对任意情节严重状态与任意货值金额，主罚款恒为基数十五倍至三十倍。 -/
theorem article116_fine_full (producing selling serious : FactStatus)
    (amountCents : Nat) :
    (producing = .established ∨ selling = .established) →
      (article116.expected producing selling serious
          (some amountCents)).fine =
        some ⟨15 * max amountCents 10000000,
          30 * max amountCents 10000000⟩ := by
  intro hconduct
  cases producing <;> cases selling <;> cases serious <;>
    first | rfl | (exfalso; simp at hconduct)

/-- 第116条无结果全称规格：生产与销售均未确立或者货值金额无法核定时，对任意情节严重状态主罚款恒无结果。 -/
theorem article116_fine_none (producing selling serious : FactStatus)
    (valueCents : Option Nat) :
    (¬ (producing = .established ∨ selling = .established) ∨
      valueCents = none) →
    (article116.expected producing selling serious valueCents).fine =
      none := by
  intro h
  cases producing <;> cases selling <;> cases serious <;>
    cases valueCents <;> first | rfl | (exfalso; simp at h)

/-- 第116条情节严重后果三态全称刻画：对任意行为、情节严重状态与任意货值金额，后果确立、被否定、未定分别与法定条件充要对应。 -/
theorem article116_serious_consequence_spec
    (producing selling serious : FactStatus) (valueCents : Option Nat) :
    ((article116.expected producing selling serious
        valueCents).seriousConsequence = .established ↔
      (producing = .established ∨ selling = .established) ∧
        serious = .established) ∧
    ((article116.expected producing selling serious
        valueCents).seriousConsequence = .negated ↔
      (producing = .negated ∧ selling = .negated) ∨
        serious = .negated) ∧
    ((article116.expected producing selling serious
        valueCents).seriousConsequence = .undetermined ↔
      ¬ ((producing = .established ∨ selling = .established) ∧
          serious = .established) ∧
        ¬ ((producing = .negated ∧ selling = .negated) ∨
          serious = .negated)) := by
  cases producing <;> cases selling <;> cases serious <;>
    simp [article116, FactStatus.or, FactStatus.and]

/-! ## 第118条：责任人员所获收入罚款与拘留资格 -/

@[legal_model] def article118 :
    LegalModel (FactStatus → FactStatus → FactStatus → Option Nat →
      DetentionFineResult) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 118, "1"⟩,
        "生产、销售假药，或者生产、销售劣药且情节严重的，对法定代表人、主要负责人、直接负责的主管人员和其他责任人员，没收违法行为发生期间自本单位所获收入，并处所获收入百分之三十以上三倍以下的罚款，终身禁止从事药品生产经营活动，并可以由公安机关处五日以上十五日以下的拘留。"⟩
     methods := [.literal]
     conclusion := "生产、销售假药确立，或者生产、销售劣药且情节严重均确立时，责任人员罚款为所获收入百分之三十至三倍，可以由公安机关处五日以上十五日以下拘留的资格成立。"
     scopeNote := "只核第118条责任人员罚款区间与拘留资格；没收所获收入、终身禁止从事药品生产经营活动不在本结论内；假药分支不以情节严重为前提，情节严重未定不污染已确立的假药分支；百分之三十下限取不低于该比例的最小整数分，所获收入无法核定时区间无结果。"
     externalFacts := ["是否生产、销售假药",
       "是否生产、销售劣药",
       "是否属于本法第一百一十八条所称情节严重",
       "法定代表人、主要负责人、直接负责的主管人员和其他责任人员违法行为发生期间自本单位所获收入（整数分；无法核定时无金额）"] },
   fun fake substandard serious incomeCents =>
     let trigger := fake.or (substandard.and serious)
     { fine :=
         match trigger, incomeCents with
         | .established, some income =>
             some ⟨(3 * income + 9) / 10, 3 * income⟩
         | _, _ => none
       detentionEligibility := trigger }⟩

theorem article118_fake_branch_not_polluted_by_serious
    (incomeCents : Nat) :
    (article118.expected .established .undetermined .undetermined
        (some incomeCents)).fine =
      some ⟨(3 * incomeCents + 9) / 10, 3 * incomeCents⟩ ∧
    (article118.expected .established .undetermined .undetermined
        (some incomeCents)).detentionEligibility = .established := by
  exact ⟨rfl, rfl⟩

theorem article118_substandard_needs_serious (incomeCents : Nat) :
    (article118.expected .negated .established .established
        (some incomeCents)).fine =
      some ⟨(3 * incomeCents + 9) / 10, 3 * incomeCents⟩ ∧
    (article118.expected .negated .established .undetermined
        (some incomeCents)).fine = none ∧
    (article118.expected .negated .established .undetermined
        (some incomeCents)).detentionEligibility = .undetermined ∧
    (article118.expected .negated .established .negated
        (some incomeCents)).fine = none ∧
    (article118.expected .negated .established .negated
        (some incomeCents)).detentionEligibility = .negated := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem article118_percent_floor_rounding :
    (article118.expected .established .negated .negated (some 0)).fine =
        some ⟨0, 0⟩ ∧
      (article118.expected .established .negated .negated (some 1)).fine =
        some ⟨1, 3⟩ ∧
      (article118.expected .established .negated .negated (some 10)).fine =
        some ⟨3, 30⟩ ∧
      (article118.expected .established .negated .negated (some 11)).fine =
        some ⟨4, 33⟩ ∧
      (article118.expected .established .negated .negated none).fine =
        none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem article118_floor_is_least_thirty_percent (incomeCents : Nat)
    (range : FineRange)
    (h : (article118.expected .established .negated .negated
      (some incomeCents)).fine = some range) :
    3 * incomeCents ≤ 10 * range.floorCents ∧
      10 * range.floorCents < 3 * incomeCents + 10 ∧
      range.ceilingCents = 3 * incomeCents := by
  simp only [article118] at h
  cases h
  dsimp only
  omega

/-- 第118条全称规格：假药分支确立，或者劣药与情节严重均确立时，对任意所获收入责任人员罚款恒为百分之三十至三倍。 -/
theorem article118_fine_full (fake substandard serious : FactStatus)
    (incomeCents : Nat) :
    (fake = .established ∨
        (substandard = .established ∧ serious = .established)) →
      (article118.expected fake substandard serious
          (some incomeCents)).fine =
        some ⟨(3 * incomeCents + 9) / 10, 3 * incomeCents⟩ := by
  intro htrigger
  cases fake <;> cases substandard <;> cases serious <;>
    first | rfl | (exfalso; simp at htrigger)

/-- 第118条无结果全称规格：触发未确立的任意组合或者所获收入无法核定时，责任人员罚款恒无结果。 -/
theorem article118_fine_none (fake substandard serious : FactStatus)
    (incomeCents : Option Nat) :
    (¬ (fake = .established ∨
        (substandard = .established ∧ serious = .established)) ∨
      incomeCents = none) →
    (article118.expected fake substandard serious incomeCents).fine =
      none := by
  intro h
  cases fake <;> cases substandard <;> cases serious <;>
    cases incomeCents <;> first | rfl | (exfalso; simp at h)

/-- 第118条拘留资格三态全称刻画：对任意入参，资格确立、被否定、未定分别与假药分支及劣药加情节严重分支的法定条件充要对应。 -/
theorem article118_detention_spec (fake substandard serious : FactStatus)
    (incomeCents : Option Nat) :
    ((article118.expected fake substandard serious
        incomeCents).detentionEligibility = .established ↔
      fake = .established ∨
        (substandard = .established ∧ serious = .established)) ∧
    ((article118.expected fake substandard serious
        incomeCents).detentionEligibility = .negated ↔
      fake = .negated ∧
        (substandard = .negated ∨ serious = .negated)) ∧
    ((article118.expected fake substandard serious
        incomeCents).detentionEligibility = .undetermined ↔
      ¬ (fake = .established ∨
          (substandard = .established ∧ serious = .established)) ∧
        ¬ (fake = .negated ∧
          (substandard = .negated ∨ serious = .negated))) := by
  have hdetention : (article118.expected fake substandard serious
        incomeCents).detentionEligibility =
      fake.or (substandard.and serious) := rfl
  rw [hdetention]
  cases fake <;> cases substandard <;> cases serious <;> decide

/-! ## 第120条：知道或者应当知道而提供便利条件 -/

@[legal_model] def article120 :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      Option Nat → Option FineRange) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 120, "1"⟩,
        "知道或者应当知道属于假药、劣药或者本法第一百二十四条第一款第一项至第五项规定的药品，而为其提供储存、运输等便利条件的，没收全部储存、运输收入，并处违法收入一倍以上五倍以下的罚款；情节严重的，并处违法收入五倍以上十五倍以下的罚款；违法收入不足五万元的，按五万元计算。"⟩
     methods := [.literal]
     conclusion := "知道或者应当知道任一确立且提供储存、运输等便利条件确立时，普通档罚款为违法收入（不足五万元按五万元计算）一倍至五倍，情节严重档五倍至十五倍，两档在五倍相接。"
     scopeNote := "只核第120条罚款两档与五万元计算下限；没收全部储存、运输收入不在本结论内；情节严重未定时档次不能确定，区间无结果；违法收入无法核定时区间无结果，与违法收入为零按五万元计算严格区分。"
     externalFacts := ["是否知道属于假药、劣药或者本法第一百二十四条第一款第一项至第五项规定的药品",
       "是否应当知道属于假药、劣药或者本法第一百二十四条第一款第一项至第五项规定的药品",
       "是否为其提供储存、运输等便利条件",
       "是否属于本法第一百二十条所称情节严重",
       "违法收入（整数分；无法核定时无金额）"] },
   fun knowing shouldKnow facilitating serious incomeCents =>
     match (knowing.or shouldKnow).and facilitating, serious, incomeCents with
     | .established, .negated, some income =>
         some ⟨max income 5000000, 5 * max income 5000000⟩
     | .established, .established, some income =>
         some ⟨5 * max income 5000000, 15 * max income 5000000⟩
     | _, _, _ => none⟩

theorem article120_each_knowledge_independent (incomeCents : Nat) :
    article120.expected .established .undetermined .established .negated
        (some incomeCents) =
      some ⟨max incomeCents 5000000, 5 * max incomeCents 5000000⟩ ∧
    article120.expected .undetermined .established .established .negated
        (some incomeCents) =
      some ⟨max incomeCents 5000000, 5 * max incomeCents 5000000⟩ := by
  exact ⟨rfl, rfl⟩

theorem article120_tiers_meet_and_floor :
    article120.expected .established .negated .established .negated
        (some 0) = some ⟨5000000, 25000000⟩ ∧
      article120.expected .established .negated .established .established
          (some 0) = some ⟨25000000, 75000000⟩ ∧
      article120.expected .established .negated .established .negated
          (some 5000000) = some ⟨5000000, 25000000⟩ ∧
      article120.expected .established .negated .established .negated
          (some 5000001) = some ⟨5000001, 25000005⟩ ∧
      article120.expected .established .negated .established .established
          (some 5000001) = some ⟨25000005, 75000015⟩ := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem article120_gates (incomeCents : Nat) :
    article120.expected .established .negated .established .undetermined
        (some incomeCents) = none ∧
      article120.expected .negated .negated .established .established
        (some incomeCents) = none ∧
      article120.expected .undetermined .negated .established .negated
        (some incomeCents) = none ∧
      article120.expected .established .negated .negated .established
        (some incomeCents) = none ∧
      article120.expected .established .negated .undetermined .negated
        (some incomeCents) = none ∧
      article120.expected .established .negated .established .negated
        none = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem article120_serious_floor_is_normal_ceiling (incomeCents : Nat)
    (normal seriousRange : FineRange)
    (hn : article120.expected .established .negated .established .negated
      (some incomeCents) = some normal)
    (hs : article120.expected .established .negated .established
      .established (some incomeCents) = some seriousRange) :
    seriousRange.floorCents = normal.ceilingCents ∧
      5000000 ≤ normal.floorCents := by
  simp only [article120] at hn hs
  cases hn
  cases hs
  dsimp only
  omega

/-- 第120条普通档全称规格：知道或者应当知道任一确立、提供便利确立且情节严重被否定时，对任意违法收入罚款恒为基数（不足五万元按五万元计算）一倍至五倍。 -/
theorem article120_normal_tier_full
    (knowing shouldKnow facilitating serious : FactStatus)
    (incomeCents : Nat) :
    (knowing = .established ∨ shouldKnow = .established) →
      facilitating = .established →
      serious = .negated →
      article120.expected knowing shouldKnow facilitating serious
          (some incomeCents) =
        some ⟨max incomeCents 5000000, 5 * max incomeCents 5000000⟩ := by
  intro hknowledge hfacilitating hserious
  cases knowing <;> cases shouldKnow <;> cases facilitating <;>
    cases serious <;> first | rfl | (exfalso; contradiction)

/-- 第120条严重档全称规格：知道或者应当知道任一确立、提供便利与情节严重均确立时，对任意违法收入罚款恒为基数五倍至十五倍，严重档上限倍数全区间锁定，不只下限衔接。 -/
theorem article120_serious_tier_full
    (knowing shouldKnow facilitating serious : FactStatus)
    (incomeCents : Nat) :
    (knowing = .established ∨ shouldKnow = .established) →
      facilitating = .established →
      serious = .established →
      article120.expected knowing shouldKnow facilitating serious
          (some incomeCents) =
        some ⟨5 * max incomeCents 5000000,
          15 * max incomeCents 5000000⟩ := by
  intro hknowledge hfacilitating hserious
  cases knowing <;> cases shouldKnow <;> cases facilitating <;>
    cases serious <;> first | rfl | (exfalso; contradiction)

/-- 第120条无结果全称规格：触发未确立、情节严重未定或者违法收入无法核定的任意组合下，区间恒无结果，不以普通档冒充。 -/
theorem article120_fine_none
    (knowing shouldKnow facilitating serious : FactStatus)
    (incomeCents : Option Nat) :
    (¬ ((knowing = .established ∨ shouldKnow = .established) ∧
        facilitating = .established) ∨
      serious = .undetermined ∨ incomeCents = none) →
    article120.expected knowing shouldKnow facilitating serious
        incomeCents = none := by
  intro h
  cases knowing <;> cases shouldKnow <;> cases facilitating <;>
    cases serious <;> cases incomeCents <;>
    first | rfl | (exfalso; simp at h)

/-- 审查异值固定对照：违法收入六万元（6000000分）时，知道或者应当知道任一单独确立的严重档均为三十万元至九十万元（30000000至90000000分），拒绝严重档上限改十四倍的八十四万元变体；普通档为六万元至三十万元，情节严重未定或者收入无法核定时无区间。 -/
theorem article120_sixty_thousand_yuan_fixed :
    article120.expected .established .negated .established .established
        (some 6000000) = some ⟨30000000, 90000000⟩ ∧
      article120.expected .negated .established .established .established
          (some 6000000) = some ⟨30000000, 90000000⟩ ∧
      article120.expected .established .negated .established .negated
          (some 6000000) = some ⟨6000000, 30000000⟩ ∧
      article120.expected .established .negated .established .undetermined
          (some 6000000) = none ∧
      article120.expected .established .negated .established .established
          none = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 第122条：许可证或者批准证明文件违法 -/

@[legal_model] def article122 :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → Option Nat → PersonnelFineResult) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 122, "1"⟩,
        "伪造、变造、出租、出借、非法买卖许可证或者药品批准证明文件的，没收违法所得，并处违法所得一倍以上五倍以下的罚款；情节严重的，并处违法所得五倍以上十五倍以下的罚款，吊销药品生产许可证、药品经营许可证、医疗机构制剂许可证或者药品批准证明文件，对法定代表人、主要负责人、直接负责的主管人员和其他责任人员，处二万元以上二十万元以下的罚款，十年内禁止从事药品生产经营活动，并可以由公安机关处五日以上十五日以下的拘留；违法所得不足十万元的，按十万元计算"⟩
     methods := [.literal]
     conclusion := "伪造、变造、出租、出借、非法买卖许可证或者药品批准证明文件任一确立时，普通档罚款为违法所得（不足十万元按十万元计算）一倍至五倍，情节严重档五倍至十五倍且责任人员罚款二万元至二十万元。"
     scopeNote := "只核第122条主罚款两档、十万元计算下限与情节严重时责任人员罚款；没收违法所得、吊销证件、十年内禁止与拘留不在本结论内；情节严重未定时主档次与责任人员罚款均无结果；违法所得无法核定时区间无结果，与违法所得为零按十万元计算严格区分；镜像引文末句无句号，照镜像引用。"
     externalFacts := ["是否伪造许可证或者药品批准证明文件",
       "是否变造许可证或者药品批准证明文件",
       "是否出租许可证或者药品批准证明文件",
       "是否出借许可证或者药品批准证明文件",
       "是否非法买卖许可证或者药品批准证明文件",
       "是否属于本法第一百二十二条所称情节严重",
       "违法所得（整数分；无法核定时无金额）"] },
   fun forging altering renting lending trading serious gainsCents =>
     let conduct := (((forging.or altering).or renting).or lending).or trading
     { fine :=
         match conduct, serious, gainsCents with
         | .established, .negated, some gains =>
             some ⟨max gains 10000000, 5 * max gains 10000000⟩
         | .established, .established, some gains =>
             some ⟨5 * max gains 10000000, 15 * max gains 10000000⟩
         | _, _, _ => none
       personnelFine :=
         match conduct.and serious with
         | .established => some ⟨2000000, 20000000⟩
         | _ => none }⟩

theorem article122_each_conduct_independent (gainsCents : Nat) :
    (article122.expected .established .undetermined .undetermined
        .undetermined .undetermined .negated (some gainsCents)).fine =
      some ⟨max gainsCents 10000000, 5 * max gainsCents 10000000⟩ ∧
    (article122.expected .undetermined .established .undetermined
        .undetermined .undetermined .negated (some gainsCents)).fine =
      some ⟨max gainsCents 10000000, 5 * max gainsCents 10000000⟩ ∧
    (article122.expected .undetermined .undetermined .established
        .undetermined .undetermined .negated (some gainsCents)).fine =
      some ⟨max gainsCents 10000000, 5 * max gainsCents 10000000⟩ ∧
    (article122.expected .undetermined .undetermined .undetermined
        .established .undetermined .negated (some gainsCents)).fine =
      some ⟨max gainsCents 10000000, 5 * max gainsCents 10000000⟩ ∧
    (article122.expected .undetermined .undetermined .undetermined
        .undetermined .established .negated (some gainsCents)).fine =
      some ⟨max gainsCents 10000000, 5 * max gainsCents 10000000⟩ := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem article122_tiers_meet_and_floor :
    (article122.expected .established .negated .negated .negated .negated
        .negated (some 0)).fine = some ⟨10000000, 50000000⟩ ∧
      (article122.expected .established .negated .negated .negated .negated
          .established (some 0)).fine = some ⟨50000000, 150000000⟩ ∧
      (article122.expected .established .negated .negated .negated .negated
          .established (some 0)).personnelFine =
        some ⟨2000000, 20000000⟩ ∧
      (article122.expected .established .negated .negated .negated .negated
          .negated (some 10000001)).fine =
        some ⟨10000001, 50000005⟩ := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem article122_gates (gainsCents : Nat) :
    (article122.expected .established .negated .negated .negated .negated
        .undetermined (some gainsCents)).fine = none ∧
      (article122.expected .established .negated .negated .negated .negated
          .undetermined (some gainsCents)).personnelFine = none ∧
      (article122.expected .established .negated .negated .negated .negated
          .negated (some gainsCents)).personnelFine = none ∧
      (article122.expected .negated .negated .negated .negated .negated
          .established (some gainsCents)).fine = none ∧
      (article122.expected .undetermined .negated .negated .negated .negated
          .negated (some gainsCents)).fine = none ∧
      (article122.expected .established .negated .negated .negated .negated
          .negated none).fine = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem article122_serious_floor_is_normal_ceiling (gainsCents : Nat)
    (normal seriousRange : FineRange)
    (hn : (article122.expected .established .negated .negated .negated
      .negated .negated (some gainsCents)).fine = some normal)
    (hs : (article122.expected .established .negated .negated .negated
      .negated .established (some gainsCents)).fine = some seriousRange) :
    seriousRange.floorCents = normal.ceilingCents ∧
      10000000 ≤ normal.floorCents := by
  simp only [article122] at hn hs
  cases hn
  cases hs
  dsimp only
  omega

/-- 第122条普通档全称规格：伪造、变造、出租、出借、非法买卖任一确立且情节严重被否定时，对任意违法所得主罚款恒为基数（不足十万元按十万元计算）一倍至五倍。 -/
theorem article122_normal_tier_full
    (forging altering renting lending trading serious : FactStatus)
    (gainsCents : Nat) :
    (forging = .established ∨ altering = .established ∨
        renting = .established ∨ lending = .established ∨
        trading = .established) →
      serious = .negated →
      (article122.expected forging altering renting lending trading serious
          (some gainsCents)).fine =
        some ⟨max gainsCents 10000000, 5 * max gainsCents 10000000⟩ := by
  intro hconduct hserious
  cases forging <;> cases altering <;> cases renting <;> cases lending <;>
    cases trading <;> cases serious <;>
    first | rfl | (exfalso; contradiction)

/-- 第122条严重档全称规格：五类行为任一确立且情节严重确立时，对任意违法所得主罚款恒为基数五倍至十五倍，严重档上限倍数全区间锁定。 -/
theorem article122_serious_tier_full
    (forging altering renting lending trading serious : FactStatus)
    (gainsCents : Nat) :
    (forging = .established ∨ altering = .established ∨
        renting = .established ∨ lending = .established ∨
        trading = .established) →
      serious = .established →
      (article122.expected forging altering renting lending trading serious
          (some gainsCents)).fine =
        some ⟨5 * max gainsCents 10000000,
          15 * max gainsCents 10000000⟩ := by
  intro hconduct hserious
  cases forging <;> cases altering <;> cases renting <;> cases lending <;>
    cases trading <;> cases serious <;>
    first | rfl | (exfalso; contradiction)

/-- 第122条责任人员罚款全称规格：五类行为任一确立且情节严重确立时，对任意违法所得（含无法核定）责任人员罚款恒为二万元至二十万元，条件独立于所得金额。 -/
theorem article122_personnel_fine_of_serious
    (forging altering renting lending trading serious : FactStatus)
    (gainsCents : Option Nat) :
    (forging = .established ∨ altering = .established ∨
        renting = .established ∨ lending = .established ∨
        trading = .established) →
      serious = .established →
      (article122.expected forging altering renting lending trading serious
          gainsCents).personnelFine = some ⟨2000000, 20000000⟩ := by
  intro hconduct hserious
  cases forging <;> cases altering <;> cases renting <;> cases lending <;>
    cases trading <;> cases serious <;>
    first | rfl | (exfalso; contradiction)

/-- 第122条责任人员罚款无结果全称规格：五类行为均未确立或者情节严重未确立的任意组合下，对任意违法所得责任人员罚款恒无结果。 -/
theorem article122_personnel_fine_none_of_not_serious
    (forging altering renting lending trading serious : FactStatus)
    (gainsCents : Option Nat) :
    ¬ ((forging = .established ∨ altering = .established ∨
          renting = .established ∨ lending = .established ∨
          trading = .established) ∧
        serious = .established) →
    (article122.expected forging altering renting lending trading serious
        gainsCents).personnelFine = none := by
  intro h
  cases forging <;> cases altering <;> cases renting <;> cases lending <;>
    cases trading <;> cases serious <;>
    first | rfl | (exfalso; simp at h)

/-- 第122条主罚款无结果全称规格：五类行为均未确立、情节严重未定或者违法所得无法核定的任意组合下，主罚款恒无结果。 -/
theorem article122_fine_none
    (forging altering renting lending trading serious : FactStatus)
    (gainsCents : Option Nat) :
    (¬ (forging = .established ∨ altering = .established ∨
          renting = .established ∨ lending = .established ∨
          trading = .established) ∨
      serious = .undetermined ∨ gainsCents = none) →
    (article122.expected forging altering renting lending trading serious
        gainsCents).fine = none := by
  intro h
  cases forging <;> cases altering <;> cases renting <;> cases lending <;>
    cases trading <;> cases serious <;> cases gainsCents <;>
    first | rfl | (exfalso; simp at h)

/-- 第122条逐行为固定对照：伪造、变造、出租、出借、非法买卖各自单独确立、情节严重确立、违法所得二十万元时，主罚款均为一百万元至三百万元且责任人员罚款均为二万元至二十万元；仅出借确立而违法所得无法核定时主罚款无结果但责任人员罚款仍成立。 -/
theorem article122_each_conduct_serious_fixed :
    (article122.expected .established .negated .negated .negated .negated
        .established (some 20000000)).fine =
        some ⟨100000000, 300000000⟩ ∧
      (article122.expected .established .negated .negated .negated .negated
          .established (some 20000000)).personnelFine =
        some ⟨2000000, 20000000⟩ ∧
      (article122.expected .negated .established .negated .negated .negated
          .established (some 20000000)).fine =
        some ⟨100000000, 300000000⟩ ∧
      (article122.expected .negated .established .negated .negated .negated
          .established (some 20000000)).personnelFine =
        some ⟨2000000, 20000000⟩ ∧
      (article122.expected .negated .negated .established .negated .negated
          .established (some 20000000)).fine =
        some ⟨100000000, 300000000⟩ ∧
      (article122.expected .negated .negated .established .negated .negated
          .established (some 20000000)).personnelFine =
        some ⟨2000000, 20000000⟩ ∧
      (article122.expected .negated .negated .negated .established .negated
          .established (some 20000000)).fine =
        some ⟨100000000, 300000000⟩ ∧
      (article122.expected .negated .negated .negated .established .negated
          .established (some 20000000)).personnelFine =
        some ⟨2000000, 20000000⟩ ∧
      (article122.expected .negated .negated .negated .negated .established
          .established (some 20000000)).fine =
        some ⟨100000000, 300000000⟩ ∧
      (article122.expected .negated .negated .negated .negated .established
          .established (some 20000000)).personnelFine =
        some ⟨2000000, 20000000⟩ ∧
      (article122.expected .negated .negated .negated .established .negated
          .established none).fine = none ∧
      (article122.expected .negated .negated .negated .established .negated
          .established none).personnelFine =
        some ⟨2000000, 20000000⟩ := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-! ## 第123条：骗取许可 -/

@[legal_model] def article123 :
    LegalModel (FactStatus → FactStatus → FactStatus →
      PersonnelFineResult) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 123, "1"⟩,
        "提供虚假的证明、数据、资料、样品或者采取其他手段骗取临床试验许可、药品生产许可、药品经营许可、医疗机构制剂许可或者药品注册等许可的，撤销相关许可，十年内不受理其相应申请，并处五十万元以上五百万元以下的罚款；情节严重的，对法定代表人、主要负责人、直接负责的主管人员和其他责任人员，处二万元以上二十万元以下的罚款，十年内禁止从事药品生产经营活动，并可以由公安机关处五日以上十五日以下的拘留。"⟩
     methods := [.literal]
     conclusion := "提供虚假的证明、数据、资料、样品或者采取其他手段骗取许可任一确立时，主罚款五十万元至五百万元；情节严重确立时另对责任人员罚款二万元至二十万元，情节严重未定不改变主罚款。"
     scopeNote := "只核第123条主罚款区间与情节严重时责任人员罚款；撤销相关许可、十年内不受理、十年内禁止与拘留不在本结论内；两类骗取手段并列独立入参。"
     externalFacts := ["是否提供虚假的证明、数据、资料、样品骗取临床试验许可、药品生产许可、药品经营许可、医疗机构制剂许可或者药品注册等许可",
       "是否采取其他手段骗取临床试验许可、药品生产许可、药品经营许可、医疗机构制剂许可或者药品注册等许可",
       "是否属于本法第一百二十三条所称情节严重"] },
   fun falseMaterials otherMeans serious =>
     let conduct := falseMaterials.or otherMeans
     { fine :=
         match conduct with
         | .established => some ⟨50000000, 500000000⟩
         | _ => none
       personnelFine :=
         match conduct.and serious with
         | .established => some ⟨2000000, 20000000⟩
         | _ => none }⟩

theorem article123_each_means_independent :
    (article123.expected .established .undetermined .negated).fine =
        some ⟨50000000, 500000000⟩ ∧
      (article123.expected .undetermined .established .negated).fine =
        some ⟨50000000, 500000000⟩ := by
  exact ⟨rfl, rfl⟩

theorem article123_serious_adds_personnel_fine :
    (article123.expected .established .negated .established).fine =
        some ⟨50000000, 500000000⟩ ∧
      (article123.expected .established .negated .established).personnelFine =
        some ⟨2000000, 20000000⟩ ∧
      (article123.expected .established .negated .negated).personnelFine =
        none := by
  exact ⟨rfl, rfl, rfl⟩

theorem article123_serious_undetermined_keeps_main_fine :
    (article123.expected .established .negated .undetermined).fine =
        some ⟨50000000, 500000000⟩ ∧
      (article123.expected .established .negated .undetermined).personnelFine =
        none ∧
      (article123.expected .negated .negated .established).fine = none ∧
      (article123.expected .undetermined .negated .established).fine =
        none ∧
      (article123.expected .negated .negated .established).personnelFine =
        none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem article123_main_ceiling_tenfold_floor (range : FineRange)
    (h : (article123.expected .established .negated .negated).fine =
      some range) :
    range.ceilingCents = 10 * range.floorCents ∧
      range.floorCents ≤ range.ceilingCents := by
  simp only [article123] at h
  cases h
  exact ⟨rfl, by decide⟩

/-- 第123条全称规格：对任意两类骗取手段与情节严重状态，主罚款与责任人员罚款的区间及无结果分支均按法定条件充要刻画，任一手段单独确立均触发。 -/
theorem article123_full_spec
    (falseMaterials otherMeans serious : FactStatus) :
    ((article123.expected falseMaterials otherMeans serious).fine =
        some ⟨50000000, 500000000⟩ ↔
      falseMaterials = .established ∨ otherMeans = .established) ∧
    ((article123.expected falseMaterials otherMeans serious).fine =
        none ↔
      ¬ (falseMaterials = .established ∨
        otherMeans = .established)) ∧
    ((article123.expected falseMaterials otherMeans serious).personnelFine =
        some ⟨2000000, 20000000⟩ ↔
      (falseMaterials = .established ∨ otherMeans = .established) ∧
        serious = .established) ∧
    ((article123.expected falseMaterials otherMeans serious).personnelFine =
        none ↔
      ¬ ((falseMaterials = .established ∨ otherMeans = .established) ∧
        serious = .established)) := by
  cases falseMaterials <;> cases otherMeans <;> cases serious <;> decide

/-! ## 第124条第1款：列举行为主罚款（镜像情节严重句截断） -/

@[legal_model] def article124Paragraph1 :
    LegalModel (FactStatus → Option Nat → Option FineRange) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 124, "1"⟩,
        "违反本法规定，有下列行为之一的，没收违法生产、进口、销售的药品和违法所得以及专门用于违法生产的原料、辅料、包装材料和生产设备，责令停产停业整顿，并处违法生产、进口、销售的药品货值金额十五倍以上三十倍以下的罚款；货值金额不足十万元的，按十万元计算；"⟩
     methods := [.literal]
     conclusion := "有第124条第1款列举行为之一确立时，罚款为货值金额（不足十万元按十万元计算）十五倍至三十倍。"
     scopeNote := "只核第124条第1款截断前完整的主罚款档次与十万元计算下限；镜像引文情节严重句止于「并」而截断，本模型不建模该款情节严重后果，也不以主档次冒充严重档；列举各项未在镜像该项展开，以有列举行为之一为外部事实；没收、停产停业整顿不在本结论内；货值金额无法核定时区间无结果，与为零按十万元计算严格区分。"
     externalFacts := ["是否违反本法规定有第一百二十四条第一款列举行为之一",
       "违法生产、进口、销售的药品货值金额（整数分；无法核定时无金额）"] },
   fun listedConduct valueCents =>
     match listedConduct, valueCents with
     | .established, some value =>
         some ⟨15 * max value 10000000, 30 * max value 10000000⟩
     | _, _ => none⟩

theorem article124Paragraph1_established (valueCents : Nat) :
    article124Paragraph1.expected .established (some valueCents) =
      some ⟨15 * max valueCents 10000000, 30 * max valueCents 10000000⟩ := rfl

theorem article124Paragraph1_floor_boundary :
    article124Paragraph1.expected .established (some 0) =
        some ⟨150000000, 300000000⟩ ∧
      article124Paragraph1.expected .established (some 10000000) =
        some ⟨150000000, 300000000⟩ ∧
      article124Paragraph1.expected .established (some 10000001) =
        some ⟨150000015, 300000030⟩ ∧
      article124Paragraph1.expected .established none = none := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem article124Paragraph1_gates (valueCents : Nat) :
    article124Paragraph1.expected .negated (some valueCents) = none ∧
      article124Paragraph1.expected .undetermined (some valueCents) =
        none := by
  exact ⟨rfl, rfl⟩

theorem article124Paragraph1_same_range_as_articles115_116
    (valueCents : Nat) :
    article124Paragraph1.expected .established (some valueCents) =
        article115.expected .established .established .negated
          (some valueCents) ∧
      article124Paragraph1.expected .established (some valueCents) =
        (article116.expected .established .negated .negated
          (some valueCents)).fine := by
  exact ⟨rfl, rfl⟩

/-- 第124条第1款无结果全称规格：列举行为未确立（被否定或者未定）或者货值金额无法核定时，对任意其余入参主罚款恒无结果；与已确立时任意货值金额的十五倍至三十倍公式合为完整规格。 -/
theorem article124Paragraph1_none_without_conduct_or_value
    (listedConduct : FactStatus) (valueCents : Option Nat) :
    (listedConduct ≠ .established ∨ valueCents = none) →
      article124Paragraph1.expected listedConduct valueCents = none := by
  intro h
  cases listedConduct <;> cases valueCents <;>
    first | rfl | (exfalso; simp at h)

/-! ## 第124条第3款：少量进口情节较轻减轻或者免予处罚 -/

@[legal_model] def article124Paragraph3 :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_007", "2019-12-01", 124, "3"⟩,
        "未经批准进口少量境外已合法上市的药品，情节较轻的，可以依法减轻或者免予处罚。"⟩
     methods := [.literal]
     conclusion := "未经批准进口少量境外已合法上市的药品且情节较轻均确立时，可以依法减轻或者免予处罚的资格成立。"
     scopeNote := "只核第124条第3款减轻或者免予处罚资格的两项合取条件；可以属裁量，不建模为必然减轻或者免予；任一项被否定时本款资格不成立，不表示必然按第1款处罚。"
     externalFacts := ["是否未经批准进口少量境外已合法上市的药品",
       "是否属于本法第一百二十四条第三款所称情节较轻"] },
   fun unapprovedSmallImport minorCircumstances =>
     unapprovedSmallImport.and minorCircumstances⟩

theorem article124Paragraph3_both_established :
    article124Paragraph3.expected .established .established =
      .established := rfl

theorem article124Paragraph3_each_negated_blocks :
    article124Paragraph3.expected .negated .undetermined = .negated ∧
      article124Paragraph3.expected .established .negated = .negated := by
  exact ⟨rfl, rfl⟩

theorem article124Paragraph3_undetermined_propagates :
    article124Paragraph3.expected .established .undetermined =
        .undetermined ∧
      article124Paragraph3.expected .undetermined .established =
        .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 第124条第3款三态全称刻画：对任意两项入参，减轻或者免予处罚资格确立、被否定、未定分别与两项合取的法定条件充要对应。 -/
theorem article124Paragraph3_full_spec
    (unapprovedSmallImport minorCircumstances : FactStatus) :
    (article124Paragraph3.expected unapprovedSmallImport
        minorCircumstances = .established ↔
      unapprovedSmallImport = .established ∧
        minorCircumstances = .established) ∧
    (article124Paragraph3.expected unapprovedSmallImport
        minorCircumstances = .negated ↔
      unapprovedSmallImport = .negated ∨
        minorCircumstances = .negated) ∧
    (article124Paragraph3.expected unapprovedSmallImport
        minorCircumstances = .undetermined ↔
      ¬ (unapprovedSmallImport = .established ∧
          minorCircumstances = .established) ∧
        ¬ (unapprovedSmallImport = .negated ∨
          minorCircumstances = .negated)) := by
  cases unapprovedSmallImport <;> cases minorCircumstances <;> decide
