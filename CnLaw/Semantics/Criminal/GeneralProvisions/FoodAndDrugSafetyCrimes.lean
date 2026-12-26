import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国刑法》危害药品安全、危害食品安全与非法行医犯罪（第140、141、142、142条之一、143、144、149、150、336条）

本模块形式化现行《中华人民共和国刑法》（`cn_08_001`，2023-12-29 修正，2024-03-01 施行）
分则第三章第一节危害药品、食品安全犯罪及配套兜底/竞合/单位犯罪条款（第140、141、142、
142条之一、143、144、149、150条）与第六章第五节非法行医罪、非法进行节育手术罪（第336条）。
跨 PR 条款分工说明：第 140、149、150 条与 #2746（`GeneralProvisions/CounterfeitGoods.lean`）存在条款交叉——
`CounterfeitGoods.lean` 负责伪劣产品罪通用阶梯与第 145–148 条竞合，本模块专注危害药品/食品安全场景下的第 149 条兜底择一重处与第 150 条排除第 336 条单位犯罪衔接；
配套司法解释包括：
并配套核对三部经官方核验的现行司法解释：
1. 《最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释》
   （高检发释字〔2022〕1号，2022-03-06 施行，废止法释〔2014〕14号、法释〔2017〕15号）；
2. 《最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释》
   （法释〔2021〕24号，2022-01-01 施行，废止法释〔2013〕12号）；
3. 《最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释》
   （法释〔2008〕5号，2008-05-09 施行；经《最高人民法院关于修改〈关于审理非法行医
   刑事案件具体应用法律若干问题的解释〉的决定》法释〔2016〕27号修正，2016-12-20 施行）。

核心建模范围与结构边界：
- 第141条假药罪（行为犯）与第142条劣药罪（实害犯）的入罪门槛不对称，以及两罪分档标准、
  医疗使用单位提供行为（有偿销售/无偿提供）与药品解释第18条出罪安全港；
- 第142条之一妨害药品管理罪（《刑法修正案（十一）》增设）的四项法定行为、“足以严重危害人体健康”
  入罪门、二档升格标准，以及与第141条、第142条竞合时“依照处罚较重的规定定罪处罚”的逐档比较；
- 第143条不符合安全标准的食品罪（具体危险犯）与第144条有毒、有害食品罪（行为犯 + 第141条死刑联动）
  的分档门槛、有毒有害非食品原料范围，以及食品解释第3、7、25条基于 `CnLaw.Kernel.TimePeriod`
  的精确格里高利历“六个月以上”与“二年内”期间计算（绝不用 180/730 固定日数近似）；
- 药品解释第10条“主观故意”与食品解释第10条“明知”的三层隔离模型（推定基础可用 / 反证阻断推定 /
  最终综合认定 `FactStatus`），反证阻断推定而不强行否定最终认定，且未定综合认定绝不自动定罪；
- 第149条伪劣产品罪（第140条）兜底与竞合，罚金二倍底线的零金额坍塌（no-hiding），
  以及互斥金额分项核算（防止已售金额与未售货值重复计算）；
- 第336条非法行医罪 2008 版与 2016 修正版关于“个人未取得《医疗机构执业许可证》开办医疗机构”
  的版别分流、三档量刑及死亡因果关系降档规则（非直接、主要原因不入三档）、二次行政处罚无期间限制
  （与食品解释二年窗口的跨解释不对称）、第336条第2款非法节育手术与竞合；
- 第150条单位犯罪双罚与自然人 1:1 同标准不变性，以及第150条不涵盖第336条的法定范围边界；
- 食品解释第16–18条上游非法经营数额门槛与药品解释第13条医保骗保药品倒卖及上游追责独立性。

所有金额均以整数“分”（1 元 = 100 分）精确表示；刑期上限/下限以整月表示（1 年 = 12 个月），
闭区间遵循《刑法》第99条“以上、以下包括本数”。所有外部事实与个案裁量均保留为输入参数或三值状态。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.FoodAndDrugSafetyCrimes

open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-! ## 辅助三值逻辑与公历期间工具 -/

@[legal_auxiliary "三值合取成立的通用展开"]
private theorem fs_and_est_iff (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取成立的通用展开"]
private theorem fs_or_est_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定成立的通用展开"]
private theorem fs_not_est_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三值列表全成立的通用展开"]
private theorem fs_all_est_iff (xs : List FactStatus) :
    FactStatus.all xs = .established ↔ ∀ x ∈ xs, x = .established := by
  induction xs with
  | nil => simp [FactStatus.all]
  | cons h t ih =>
    simp [FactStatus.all, fs_and_est_iff, ih]

@[legal_auxiliary "三值列表任一成立的通用展开"]
private theorem fs_any_est_iff (xs : List FactStatus) :
    FactStatus.any xs = .established ↔ ∃ x ∈ xs, x = .established := by
  induction xs with
  | nil => simp [FactStatus.any]
  | cons h t ih =>
    rw [FactStatus.any, fs_or_est_iff, ih]
    constructor
    · rintro (rfl | ⟨x, hx, rfl⟩)
      · exact ⟨.established, List.mem_cons_self, rfl⟩
      · exact ⟨.established, List.mem_cons_of_mem h hx, rfl⟩
    · rintro ⟨x, hx, rfl⟩
      rcases List.mem_cons.mp hx with rfl | hx'
      · exact Or.inl rfl
      · exact Or.inr ⟨.established, hx', rfl⟩

/-! ## 公共量刑阶梯与法定刑上限结构 -/

/-- 法定刑档次对应的最高主刑形态（用于严格比较处罚轻重，不混淆有期徒刑、无期徒刑与死刑）。 -/
@[legal_model, legal_non_action] inductive MaxCustodialKind where
  | fixedTerm (maxMonths : Nat)
  | lifeImprisonment
  | deathPenalty
  deriving DecidableEq, Repr, Inhabited

/-- 附加刑/单处罚金形态（用于同主刑上限下区分“并处罚金”重于“并处或者单处罚金”）。 -/
@[legal_model, legal_non_action] inductive PropertyPenaltyKind where
  | concurrentOrSoleFine
  | mandatoryConcurrentFine
  | concurrentFineOrConfiscation
  deriving DecidableEq, Repr, Inhabited

/-- 主刑最高形态列举模型（对应刑法第141条第1款包含有期徒刑、无期徒刑、死刑的完整梯度）。 -/
@[legal_model] def maxCustodialKindsModel : LegalModel (List MaxCustodialKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 141 "1"
       "生产、销售假药的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。"
     methods := [.literal]
     conclusion := "本专题涉及的最高主刑形态包括有期徒刑、无期徒刑与死刑三档。"
     scopeNote := "仅作主刑最高梯度枚举映射，不涵盖具体月数裁量。" },
   [.fixedTerm 36, .lifeImprisonment, .deathPenalty]⟩

@[legal_model] def maxCustodialKindsMapping : LegalModel.EnumerationMapping maxCustodialKindsModel :=
  { entries :=
      [ ("有期徒刑", [.fixedTerm 36])
      , ("无期徒刑", [.lifeImprisonment])
      , ("死刑", [.deathPenalty]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 财产刑强制程度列举模型（并处或者单处罚金 / 并处罚金 / 并处罚金或者没收财产）。 -/
@[legal_model] def propertyPenaltyKindsModel : LegalModel (List PropertyPenaltyKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 142 1) "1"
       "违反药品管理法规，有下列情形之一，足以严重危害人体健康的，处三年以下有期徒刑或者拘役，并处或者单处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金：\n（一）生产、销售国务院药品监督管理部门禁止使用的药品的；\n（二）未取得药品相关批准证明文件生产、进口药品或者明知是上述药品而销售的；\n（三）药品申请注册中提供虚假的证明、数据、资料、样品或者采取其他欺骗手段的；\n（四）编造生产、检验记录的。"
     methods := [.literal]
     conclusion := "本专题罪名配置的财产刑刚性分为并处或单处罚金、并处罚金、并处罚金或没收财产三类。"
     scopeNote := "结合同法同版第141条第1款补齐“并处罚金或者没收财产”一项。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 141 "1"
         "生产、销售假药的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。",
         .relatedProvision, "第141条第1款提供最高档“并处罚金或者没收财产”表述。"⟩] },
   [.concurrentOrSoleFine, .mandatoryConcurrentFine, .concurrentFineOrConfiscation]⟩

@[legal_model] def propertyPenaltyKindsMapping : LegalModel.EnumerationMapping propertyPenaltyKindsModel :=
  { entries :=
      [ ("并处或者单处罚金", [.concurrentOrSoleFine])
      , ("并处罚金", [.mandatoryConcurrentFine])
      , ("并处罚金或者没收财产", [.concurrentFineOrConfiscation]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 单个量刑档次的法定刑结构（闭区间，单位为整月；第45条有期徒刑一般上限15年=180个月）。 -/
@[legal_model] structure PenaltyBand where
  /-- 最低主刑月数（拘役/管制起点记 0 表示低于有期徒刑最低月数，具体由 `allowsDetention` / `allowsControl` 区分）。 -/
  minImprisonmentMonths : Nat
  /-- 是否包含管制（最低档起点更轻）。 -/
  allowsControl : Bool
  /-- 是否包含拘役。 -/
  allowsDetention : Bool
  /-- 最高主刑形态。 -/
  maxCustodial : MaxCustodialKind
  /-- 财产刑强制程度。 -/
  propertyPenalty : PropertyPenaltyKind
  deriving DecidableEq, Repr, Inhabited

@[legal_auxiliary "法定最高主刑严重程度排序键（死刑 > 无期 > 有期徒刑按月数）"]
private def maxCustodialRank : MaxCustodialKind → Nat × Nat
  | .fixedTerm m => (0, m)
  | .lifeImprisonment => (1, 0)
  | .deathPenalty => (2, 0)

@[legal_auxiliary "财产刑强制程度排序键（并处或没收财产 > 并处罚金 > 并处或单处罚金）"]
private def propertyPenaltyRank : PropertyPenaltyKind → Nat
  | .concurrentOrSoleFine => 0
  | .mandatoryConcurrentFine => 1
  | .concurrentFineOrConfiscation => 2

@[legal_auxiliary "低档自由刑起点轻重键（不包含管制/拘役更重：无拘役无管制=2，有拘役无管制=1，有管制=0）"]
private def lowerBoundRigidity (b : PenaltyBand) : Nat :=
  if b.allowsControl then 0 else if b.allowsDetention then 1 else 2

/-- 法定刑轻重字典序比较：先比最高主刑，再比最低有期徒刑月数，再比低档主刑刚性（有期 > 拘役 > 管制），
最后比财产刑刚性（没收财产/并处罚金 > 并处罚金 > 并处或单处罚金）。 -/
@[legal_model] def penaltyBandHeavier (a b : PenaltyBand) : Bool :=
  let (am1, am2) := maxCustodialRank a.maxCustodial
  let (bm1, bm2) := maxCustodialRank b.maxCustodial
  if am1 > bm1 then true
  else if am1 < bm1 then false
  else if am2 > bm2 then true
  else if am2 < bm2 then false
  else if a.minImprisonmentMonths > b.minImprisonmentMonths then true
  else if a.minImprisonmentMonths < b.minImprisonmentMonths then false
  else if lowerBoundRigidity a > lowerBoundRigidity b then true
  else if lowerBoundRigidity a < lowerBoundRigidity b then false
  else propertyPenaltyRank a.propertyPenalty > propertyPenaltyRank b.propertyPenalty

/-- 两项法定刑档次择一重罪时的选择结果（纯比较序枚举）。 -/
@[legal_model, legal_non_action] inductive ConcurrenceWinner where
  | first
  | second
  | equalSeverity
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "第一项法定刑更重之比较序结果"] ConcurrenceWinner.first
attribute [legal_auxiliary "第二项法定刑更重之比较序结果"] ConcurrenceWinner.second
attribute [legal_auxiliary "两项法定刑等重之比较序结果"] ConcurrenceWinner.equalSeverity

@[legal_model] def selectHeavierBand (a b : PenaltyBand) : ConcurrenceWinner :=
  if penaltyBandHeavier a b then .first
  else if penaltyBandHeavier b a then .second
  else .equalSeverity

/-! ## 一、第141条假药罪与第142条劣药罪：入罪门槛不对称、三档/二档标准与安全港 -/

/-- 药品解释第1条：生产、销售、提供假药、劣药应当酌情从重处罚的情形。 -/
@[legal_model] structure DrugAggravatingFactors where
  /-- （一）以孕产妇、儿童或者危重病人为主要使用对象。 -/
  vulnerablePatients : Bool
  /-- （二）属于麻醉、精神、医疗用毒性、放射性药品、生物制品，或以药品类易制毒化学品冒充其他药品。 -/
  controlledOrSpecialDrug : Bool
  /-- （三）属于注射剂药品、急救药品。 -/
  injectionOrEmergency : Bool
  /-- （四）用于应对自然灾害、事故灾难、公共卫生事件、社会安全事件等突发事件。 -/
  emergencyResponse : Bool
  /-- （五）药品使用单位及其工作人员生产、销售假药/劣药。 -/
  medicalUnitStaffSales : Bool
  /-- （六）其他应当酌情从重处罚的情形。 -/
  otherAggravating : Bool
  deriving DecidableEq, Repr, Inhabited

@[legal_model] def DrugAggravatingFactors.anyTriggered (f : DrugAggravatingFactors) : Bool :=
  f.vulnerablePatients || f.controlledOrSpecialDrug || f.injectionOrEmergency ||
    f.emergencyResponse || f.medicalUnitStaffSales || f.otherAggravating

/-- 药品解释第2条、第4条、第5条涉及的人体健康伤害与公共卫生事件事实。 -/
@[legal_model] structure DrugHarmFacts where
  /-- 致人死亡（第141条、第142条最高档）。 -/
  causedDeath : Bool
  /-- 第4条（一）：致人重度残疾以上。 -/
  causedSevereDisabilityOrAbove : Bool
  /-- 第4条（二）：造成重伤、中度残疾或者器官组织损伤导致严重功能障碍的人数。 -/
  seriousInjuryOrModDisabilityCount : Nat
  /-- 第4条（三）：造成轻度残疾或者器官组织损伤导致一般功能障碍的人数。 -/
  mildDisabilityOrGenDysfunctionCount : Nat
  /-- 第4条（四）：造成轻伤的人数。 -/
  minorInjuryCount : Nat
  /-- 第2条（四）：其他对人体健康造成严重危害的情形。 -/
  otherSeriousHealthHarm : Bool
  /-- 第3条（一）：引发较大突发公共卫生事件。 -/
  largerPublicHealthEvent : Bool
  /-- 第4条（五）：引发重大、特别重大突发公共卫生事件。 -/
  majorOrEspMajorPublicHealthEvent : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 药品解释第2条：“对人体健康造成严重危害”的统一判定（适用于第141、142、142条之一）。 -/
@[legal_model] def drugSeriousHealthHarm (h : DrugHarmFacts) : Bool :=
  h.causedDeath ||
    h.causedSevereDisabilityOrAbove ||
    h.seriousInjuryOrModDisabilityCount ≥ 1 ||
    h.mildDisabilityOrGenDysfunctionCount ≥ 1 ||
    h.minorInjuryCount ≥ 1 ||
    h.otherSeriousHealthHarm

/-- 药品解释第4条第（一）至（五）项：人身危害与公共卫生事件类的特别严重情形（第142条第3款仅援引此五项，不含金额项）。 -/
@[legal_model] def drugHarmItems1To5 (h : DrugHarmFacts) : Bool :=
  h.causedSevereDisabilityOrAbove ||
    h.seriousInjuryOrModDisabilityCount ≥ 3 ||
    h.mildDisabilityOrGenDysfunctionCount ≥ 5 ||
    h.minorInjuryCount ≥ 10 ||
    h.majorOrEspMajorPublicHealthEvent

/-- 药品解释第18条出罪安全港输入。 -/
@[legal_model] structure DrugSafeHarborFacts where
  /-- 根据民间传统配方私自加工药品或者销售上述药品。 -/
  folkTraditionalRecipe : Bool
  /-- 数量不大。 -/
  smallQuantity : Bool
  /-- 未造成他人伤害后果或者延误诊治。 -/
  noHarmOrTreatmentDelay : Bool
  /-- 不以营利为目的实施带有自救、互助性质的生产、进口、销售药品的行为。 -/
  nonProfitSelfHelpOrMutualAid : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 药品解释第18条第1款：不应当认定为犯罪的安全港判定。 -/
@[legal_model] def drugSafeHarborModel : LegalModel (DrugSafeHarborFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
         "2022-03-06", 18, "1"⟩,
       "根据民间传统配方私自加工药品或者销售上述药品，数量不大，且未造成他人伤害后果或者延误诊治的，或者不以营利为目的实施带有自救、互助性质的生产、进口、销售药品的行为，不应当认定为犯罪。"⟩
     methods := [.literal]
     conclusion := "民间传统配方私自加工/销售须同时满足“数量不大”且“未造成他人伤害后果或者延误诊治”方不以犯罪论处；不以营利为目的的自救、互助性质生产、进口、销售药品亦不应当认定为犯罪。"
     scopeNote := "仅核药品解释第18条第1款出罪条件；是否属于民间传统配方难以确定时，依第18条第2款由地市级以上药监部门出具认定意见并结合其他证据认定。"
     assumptions := ["民间配方、数量不大、无伤害或延误诊治、非营利自救互助均由司法机关查明后作为布尔输入。"]
     externalFacts := ["民间传统配方认定、数量大小评价及是否延误诊治的医学因果判断。"] },
   fun f =>
     (f.folkTraditionalRecipe && f.smallQuantity && f.noHarmOrTreatmentDelay) ||
       f.nonProfitSelfHelpOrMutualAid⟩

/-- 第141条假药罪量刑档次。 -/
@[legal_model, legal_non_action] inductive Art141Tier where
  | notConstituted
  | baseTier
  | seriousTier
  | espSeriousTier
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "未构成第141条之否定状态"] Art141Tier.notConstituted

@[legal_model] def art141TiersModel : LegalModel (List Art141Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 141 "1"
       "生产、销售假药的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。"
     methods := [.literal]
     conclusion := "刑法第141条第1款设置基本档、严重情节档、特别严重情节档三档量刑。"
     scopeNote := "仅作第141条三档结构列举映射。" },
   [.baseTier, .seriousTier, .espSeriousTier]⟩

@[legal_model] def art141TiersMapping : LegalModel.EnumerationMapping art141TiersModel :=
  { entries :=
      [ ("三年以下有期徒刑或者拘役", [.baseTier])
      , ("三年以上十年以下有期徒刑", [.seriousTier])
      , ("十年以上有期徒刑、无期徒刑", [.espSeriousTier]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第141条各档次对应的法定刑结构（刑法第141条第1款）。 -/
@[legal_model] def art141PenaltyBand : Art141Tier → Option PenaltyBand
  | .notConstituted => none
  | .baseTier => some ⟨0, false, true, .fixedTerm 36, .mandatoryConcurrentFine⟩
  | .seriousTier => some ⟨36, false, false, .fixedTerm 120, .mandatoryConcurrentFine⟩
  | .espSeriousTier => some ⟨120, false, false, .deathPenalty, .concurrentFineOrConfiscation⟩

/-- 第141条假药罪案件输入。 -/
@[legal_model] structure Art141Case where
  /-- 是否存在生产、销售或药品使用单位人员明知提供假药的行为。 -/
  hasCounterfeitConduct : Bool
  /-- 主观故意/明知的最终综合认定（三值，经第10条隔离层得出）。 -/
  subjectiveIntent : FactStatus
  /-- 生产、销售、提供假药金额（单位：分；10万元=10_000_000分，20万元=20_000_000分，50万元=50_000_000分）。 -/
  amountFen : Nat
  /-- 药品解释第1条酌情从重情节。 -/
  aggravating : DrugAggravatingFactors
  /-- 人身危害与公共卫生事件事实。 -/
  harm : DrugHarmFacts
  /-- 第3条（四）兜底情节严重认定。 -/
  otherSeriousCircumstance : Bool
  /-- 第4条（八）兜底情节特别严重认定。 -/
  otherEspSeriousCircumstance : Bool
  /-- 药品解释第18条安全港事实。 -/
  safeHarbor : DrugSafeHarborFacts
  deriving DecidableEq, Repr, Inhabited

/-- 第141条假药罪三档归类结果（三值未定时返回 `.none` 保留未定，避免沉默坍塌）。 -/
@[legal_model] def art141ClassificationModel : LegalModel (Art141Case → Option Art141Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 141 "1"
       "生产、销售假药的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。"
     methods := [.literal, .systematic]
     conclusion := "第141条假药罪为行为犯，只要实施生产、销售或提供假药行为、主观故意成立且不落入药品解释第18条安全港，即便金额为 0 且无实害即成立基本档；达到药品解释第2、3条升入二档（3–10年），达到致人死亡或第4条升入三档（10年以上/无期/死刑）。"
     scopeNote := "适用于2021-03-01《刑法修正案（十一）》及2022-03-06药品解释施行后的假药犯罪；主观故意未定时返回 none，不擅自定罪或出罪。"
     supporting := [
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 2, "1"⟩,
         "生产、销售、提供假药，具有下列情形之一的，应当认定为刑法第一百四十一条规定的“对人体健康造成严重危害”：\n（一）造成轻伤或者重伤的；\n（二）造成轻度残疾或者中度残疾的；\n（三）造成器官组织损伤导致一般功能障碍或者严重功能障碍的；\n（四）其他对人体健康造成严重危害的情形。"⟩,
         .authoritativeInterpretation, "药品解释第2条明确“对人体健康造成严重危害”的四项标准。"⟩,
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 3, "1"⟩,
         "生产、销售、提供假药，具有下列情形之一的，应当认定为刑法第一百四十一条规定的“其他严重情节”：\n（一）引发较大突发公共卫生事件的；\n（二）生产、销售、提供假药的金额二十万元以上不满五十万元的；\n（三）生产、销售、提供假药的金额十万元以上不满二十万元，并具有本解释第一条规定情形之一的；\n（四）根据生产、销售、提供的时间、数量、假药种类、对人体健康危害程度等，应当认定为情节严重的。"⟩,
         .authoritativeInterpretation, "药品解释第3条明确假药罪二档金额（20万以上不满50万；10万以上不满20万+第1条情形）及其他严重情节。"⟩,
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 4, "1"⟩,
         "生产、销售、提供假药，具有下列情形之一的，应当认定为刑法第一百四十一条规定的“其他特别严重情节”：\n（一）致人重度残疾以上的；\n（二）造成三人以上重伤、中度残疾或者器官组织损伤导致严重功能障碍的；\n（三）造成五人以上轻度残疾或者器官组织损伤导致一般功能障碍的；\n（四）造成十人以上轻伤的；\n（五）引发重大、特别重大突发公共卫生事件的；\n（六）生产、销售、提供假药的金额五十万元以上的；\n（七）生产、销售、提供假药的金额二十万元以上不满五十万元，并具有本解释第一条规定情形之一的；\n（八）根据生产、销售、提供的时间、数量、假药种类、对人体健康危害程度等，应当认定为情节特别严重的。"⟩,
         .authoritativeInterpretation, "药品解释第4条明确假药罪三档特别严重情节（50万以上；20万以上不满50万+第1条情形；伤残人数门槛等）。"⟩]
     assumptions := ["金额以整数分计；假药属性已依《药品管理法》第98条第2款核定。"]
     externalFacts := ["涉案药品是否为假药、伤残等级鉴定、突发公共卫生事件分级及兜底情节综合判断。"] },
   fun c =>
     if !c.hasCounterfeitConduct || drugSafeHarborModel.expected c.safeHarbor then
       some .notConstituted
     else
       match c.subjectiveIntent with
       | .negated => some .notConstituted
       | .undetermined => none
       | .established =>
         let agg := c.aggravating.anyTriggered
         let isEspSerious :=
           c.harm.causedDeath ||
           drugHarmItems1To5 c.harm ||
           c.amountFen ≥ 50_000_000 ||
           (c.amountFen ≥ 20_000_000 && c.amountFen < 50_000_000 && agg) ||
           c.otherEspSeriousCircumstance
         if isEspSerious then some .espSeriousTier
         else
           let isSerious :=
             drugSeriousHealthHarm c.harm ||
             c.harm.largerPublicHealthEvent ||
             (c.amountFen ≥ 20_000_000 && c.amountFen < 50_000_000) ||
             (c.amountFen ≥ 10_000_000 && c.amountFen < 20_000_000 && agg) ||
             c.otherSeriousCircumstance
           if isSerious then some .seriousTier
           else some .baseTier⟩

/-- 第142条劣药罪量刑档次（无三年以下基本档，必须对人体健康造成严重危害方入罪）。 -/
@[legal_model, legal_non_action] inductive Art142Tier where
  | notConstituted
  | seriousHarmTier
  | espSeriousConsequenceTier
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "未构成第142条之否定状态"] Art142Tier.notConstituted

@[legal_model] def art142TiersModel : LegalModel (List Art142Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 142 "1"
       "生产、销售劣药，对人体健康造成严重危害的，处三年以上十年以下有期徒刑，并处罚金；后果特别严重的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"
     methods := [.literal]
     conclusion := "刑法第142条第1款仅设“对人体健康造成严重危害”与“后果特别严重”两档。"
     scopeNote := "仅作第142条二档结构列举映射。" },
   [.seriousHarmTier, .espSeriousConsequenceTier]⟩

@[legal_model] def art142TiersMapping : LegalModel.EnumerationMapping art142TiersModel :=
  { entries :=
      [ ("对人体健康造成严重危害", [.seriousHarmTier])
      , ("后果特别严重", [.espSeriousConsequenceTier]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第142条各档次对应的法定刑结构（刑法第142条第1款）。 -/
@[legal_model] def art142PenaltyBand : Art142Tier → Option PenaltyBand
  | .notConstituted => none
  | .seriousHarmTier => some ⟨36, false, false, .fixedTerm 120, .mandatoryConcurrentFine⟩
  | .espSeriousConsequenceTier => some ⟨120, false, false, .lifeImprisonment, .concurrentFineOrConfiscation⟩

/-- 第142条劣药罪案件输入。 -/
@[legal_model] structure Art142Case where
  /-- 是否存在生产、销售或药品使用单位人员明知提供劣药的行为。 -/
  hasSubstandardConduct : Bool
  /-- 主观故意/明知的最终综合认定。 -/
  subjectiveIntent : FactStatus
  /-- 涉案劣药金额（单位：分；用于显式证明第142条不以金额入罪或升格）。 -/
  amountFen : Nat
  /-- 药品解释第1条酌情从重情节（仅在构罪后酌情从重，不触发升档）。 -/
  aggravating : DrugAggravatingFactors
  /-- 人身危害与公共卫生事件事实。 -/
  harm : DrugHarmFacts
  /-- 药品解释第18条安全港事实。 -/
  safeHarbor : DrugSafeHarborFacts
  deriving DecidableEq, Repr, Inhabited

/-- 第142条劣药罪分档模型（严格遵循第142条与药品解释第5条：无纯金额入罪、无纯金额升档）。 -/
@[legal_model] def art142ClassificationModel : LegalModel (Art142Case → Option Art142Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 142 "1"
       "生产、销售劣药，对人体健康造成严重危害的，处三年以上十年以下有期徒刑，并处罚金；后果特别严重的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"
     methods := [.literal, .systematic]
     conclusion := "第142条劣药罪为实害犯，必须满足“对人体健康造成严重危害”方入罪；依药品解释第5条第3款，“后果特别严重”仅涵盖致人死亡及第4条第（一）至（五）项，不包含第4条第（六）至（八）项的纯金额与兜底情节。"
     scopeNote := "仅核第142条本身成罪与分档；不构成第142条但销售金额五万元以上的，另依第149条第1款转入第140条生产、销售伪劣产品罪评价。"
     supporting := [
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 5, "1"⟩,
         "生产、销售、提供劣药，具有本解释第一条规定情形之一的，应当酌情从重处罚。\n生产、销售、提供劣药，具有本解释第二条规定情形之一的，应当认定为刑法第一百四十二条规定的“对人体健康造成严重危害”。\n生产、销售、提供劣药，致人死亡，或者具有本解释第四条第一项至第五项规定情形之一的，应当认定为刑法第一百四十二条规定的“后果特别严重”。"⟩,
         .authoritativeInterpretation, "药品解释第5条精准限定劣药罪二档“后果特别严重”仅援引第4条第1–5项，不含第6–8项金额与情节兜底。"⟩]
     assumptions := ["劣药属性已依《药品管理法》第98条第3款核定；第5条第1款酌情从重不影响入罪与升档门槛。"]
     externalFacts := ["劣药质量检验结论、人身伤残医学鉴定与因果关系。"] },
   fun c =>
     if !c.hasSubstandardConduct || drugSafeHarborModel.expected c.safeHarbor then
       some .notConstituted
     else
       match c.subjectiveIntent with
       | .negated => some .notConstituted
       | .undetermined => none
       | .established =>
         if c.harm.causedDeath || drugHarmItems1To5 c.harm then
           some .espSeriousConsequenceTier
         else if drugSeriousHealthHarm c.harm then
           some .seriousHarmTier
         else
           some .notConstituted⟩

/-- 药品解释第6条第2款：药品使用单位及其工作人员提供假药、劣药时的行为定性区分。 -/
@[legal_model, legal_non_action] inductive MedicalUnitProvisionKind where
  | notApplicable
  | deemedSale
  | deemedProvision
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "非药品使用单位明知提供情形"] MedicalUnitProvisionKind.notApplicable

@[legal_model] def medicalUnitProvisionKindsModel : LegalModel (List MedicalUnitProvisionKind) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
         "2022-03-06", 6, "2"⟩,
       "药品使用单位及其工作人员明知是假药、劣药而有偿提供给他人使用的，应当认定为刑法第一百四十一条、第一百四十二条规定的“销售”；无偿提供给他人使用的，应当认定为刑法第一百四十一条、第一百四十二条规定的“提供”。"⟩
     methods := [.literal]
     conclusion := "药品解释第6条第2款将药品使用单位及其工作人员提供假药、劣药区分为有偿提供（销售）与无偿提供（提供）。"
     scopeNote := "仅作第6条第2款二分枚举映射。" },
   [.deemedSale, .deemedProvision]⟩

@[legal_model] def medicalUnitProvisionKindsMapping :
    LegalModel.EnumerationMapping medicalUnitProvisionKindsModel :=
  { entries :=
      [ ("有偿提供给他人使用", [.deemedSale])
      , ("无偿提供给他人使用", [.deemedProvision]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 刑法第141条第2款、第142条第2款与药品解释第6条第2款：医疗使用单位有偿提供认定为“销售”，无偿提供认定为“提供”。 -/
@[legal_model] def medicalUnitProviderModel :
    LegalModel (Bool → FactStatus → Bool → Option MedicalUnitProvisionKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 141 "2"
       "药品使用单位的人员明知是假药而提供给他人使用的，依照前款的规定处罚。"
     methods := [.literal, .systematic]
     conclusion := "药品使用单位及其工作人员明知是假药、劣药而提供给他人使用的，有偿提供认定为“销售”，无偿提供认定为“提供”；明知未定时保留未定。"
     scopeNote := "同时对应刑法第142条第2款（劣药）与药品解释第6条第2款，影响第20条金额计价路径（销售按违法收入，提供按货值金额）。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 142 "2"
         "药品使用单位的人员明知是劣药而提供给他人使用的，依照前款的规定处罚。",
         .relatedProvision, "第142条第2款对劣药使用单位提供行为作平行规定。"⟩,
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 6, "2"⟩,
         "药品使用单位及其工作人员明知是假药、劣药而有偿提供给他人使用的，应当认定为刑法第一百四十一条、第一百四十二条规定的“销售”；无偿提供给他人使用的，应当认定为刑法第一百四十一条、第一百四十二条规定的“提供”。"⟩,
         .authoritativeInterpretation, "药品解释第6条第2款以有偿/无偿界分“销售”与“提供”。"⟩]
     externalFacts := ["行为人是否属于药品使用单位人员、提供是否收取对价以及主观明知。"] },
   fun isProvider knowing isPaid =>
     if !isProvider then some .notApplicable
     else
       match knowing with
       | .negated => some .notApplicable
       | .undetermined => none
       | .established => some (if isPaid then .deemedSale else .deemedProvision)⟩

/-- 定理1（通用 `∀` + 边界反例）：第141条假药罪与第142条劣药罪的入罪门槛严格不对称——
假药罪在零金额、零伤亡下即入基本档，无行为或主观故意否定时确定返回 `some .notConstituted`（区别于未定 `none`）；
而劣药罪在无严重人体健康危害时，无论涉案金额多大（含任意 `amt : Nat`）均不构成第142条（并拒绝“劣药金额达50万元即可入罪”的错误实现）。 -/
theorem art141_vs_art142_entry_gate_asymmetry
    (amt : Nat) (agg : DrugAggravatingFactors) :
    let noHarm : DrugHarmFacts := ⟨false, false, 0, 0, 0, false, false, false⟩
    let noAgg : DrugAggravatingFactors := ⟨false, false, false, false, false, false⟩
    let noSafe : DrugSafeHarborFacts := ⟨false, false, false, false⟩
    art141ClassificationModel.expected ⟨true, .established, 0, noAgg, noHarm, false, false, noSafe⟩
      = some .baseTier ∧
    art141ClassificationModel.expected ⟨false, .established, amt, agg, noHarm, false, false, noSafe⟩
      = some .notConstituted ∧
    art141ClassificationModel.expected ⟨true, .negated, amt, agg, noHarm, false, false, noSafe⟩
      = some .notConstituted ∧
    art142ClassificationModel.expected ⟨true, .established, amt, agg, noHarm, noSafe⟩
      = some .notConstituted ∧
    art142ClassificationModel.expected ⟨false, .established, amt, agg, noHarm, noSafe⟩
      = some .notConstituted ∧
    art142ClassificationModel.expected ⟨true, .negated, amt, agg, noHarm, noSafe⟩
      = some .notConstituted ∧
    art142ClassificationModel.expected ⟨true, .established, 50_000_000, agg, noHarm, noSafe⟩
      ≠ some .seriousHarmTier := by
  dsimp [art141ClassificationModel, art142ClassificationModel, drugSafeHarborModel,
    drugHarmItems1To5, drugSeriousHealthHarm, DrugAggravatingFactors.anyTriggered]
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, by decide⟩

/-- 定理2（通用 `∀` + ±1 分与 ±1 人数边界见证）：第141条假药罪三档归类的完整充分必要刻画，
并固定 10 万 / 20 万 / 50 万元的 ±1 分边界以及 3人/5人/10人伤残的 ±1 人数边界。 -/
theorem art141_tier_classification_iff (c : Art141Case)
    (hCond : c.hasCounterfeitConduct = true)
    (hNoSafe : drugSafeHarborModel.expected c.safeHarbor = false)
    (hInt : c.subjectiveIntent = .established) :
    (art141ClassificationModel.expected c = some .espSeriousTier ↔
      c.harm.causedDeath = true ∨
      drugHarmItems1To5 c.harm = true ∨
      c.amountFen ≥ 50_000_000 ∨
      (c.amountFen ≥ 20_000_000 ∧ c.amountFen < 50_000_000 ∧ c.aggravating.anyTriggered = true) ∨
      c.otherEspSeriousCircumstance = true) ∧
    (let noHarm : DrugHarmFacts := ⟨false, false, 0, 0, 0, false, false, false⟩
     let noAgg : DrugAggravatingFactors := ⟨false, false, false, false, false, false⟩
     let oneAgg : DrugAggravatingFactors := ⟨true, false, false, false, false, false⟩
     let noSafe : DrugSafeHarborFacts := ⟨false, false, false, false⟩
     art141ClassificationModel.expected ⟨true, .established, 9_999_999, oneAgg, noHarm, false, false, noSafe⟩ = some .baseTier ∧
     art141ClassificationModel.expected ⟨true, .established, 10_000_000, oneAgg, noHarm, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 19_999_999, noAgg, noHarm, false, false, noSafe⟩ = some .baseTier ∧
     art141ClassificationModel.expected ⟨true, .established, 20_000_000, noAgg, noHarm, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 20_000_000, oneAgg, noHarm, false, false, noSafe⟩ = some .espSeriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 49_999_999, noAgg, noHarm, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 50_000_000, noAgg, noHarm, false, false, noSafe⟩ = some .espSeriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 1, 0, 0, false, false, false⟩, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 0, 1, 0, false, false, false⟩, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 0, 0, 1, false, false, false⟩, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 2, 0, 0, false, false, false⟩, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 3, 0, 0, false, false, false⟩, false, false, noSafe⟩ = some .espSeriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 0, 4, 0, false, false, false⟩, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 0, 5, 0, false, false, false⟩, false, false, noSafe⟩ = some .espSeriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 0, 0, 9, false, false, false⟩, false, false, noSafe⟩ = some .seriousTier ∧
     art141ClassificationModel.expected ⟨true, .established, 0, noAgg, ⟨false, false, 0, 0, 10, false, false, false⟩, false, false, noSafe⟩ = some .espSeriousTier) := by
  constructor
  · simp only [art141ClassificationModel, hCond, hNoSafe, hInt, Bool.not_true, Bool.false_or,
      Bool.false_eq_true, ↓reduceIte]
    cases hEsp : (c.harm.causedDeath || drugHarmItems1To5 c.harm ||
        decide (c.amountFen ≥ 50_000_000) ||
        (decide (c.amountFen ≥ 20_000_000) && decide (c.amountFen < 50_000_000) &&
          c.aggravating.anyTriggered) ||
        c.otherEspSeriousCircumstance)
    · simp only [Bool.false_eq_true, ↓reduceIte]
      simp only [Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not] at hEsp
      constructor
      · intro hEq; split at hEq <;> cases hEq
      · rintro (h | h | h | ⟨h1, h2, h3⟩ | h)
        · exact absurd h (by simp [hEsp])
        · exact absurd h (by simp [hEsp])
        · exact False.elim (hEsp.1.1.2 h)
        · rcases hEsp.1.2 with (hA | hB) | hC
          · exact False.elim (hA h1)
          · exact False.elim (hB h2)
          · exact absurd h3 (by simp [hC])
        · exact absurd h (by simp [hEsp])
    · simp only [↓reduceIte, true_iff]
      simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hEsp
      rcases hEsp with ((((h | h) | h) | ⟨⟨h1, h2⟩, h3⟩) | h)
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
      · exact Or.inr (Or.inr (Or.inl h))
      · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨h1, h2, h3⟩)))
      · exact Or.inr (Or.inr (Or.inr (Or.inr h)))
  · decide

/-- 定理3（通用 `∀` + 无隐瞒金额不升格定理）：第142条劣药罪二档完整充要刻画，
并普遍证明 `amountFen` 与 `aggravating` 对第142条入罪和升档完全无关（反映药品解释第5条第3款仅援引第4条第1–5项）。 -/
theorem art142_tier_classification_and_no_money_escalation (c : Art142Case)
    (amt1 amt2 : Nat) (agg1 agg2 : DrugAggravatingFactors) :
    art142ClassificationModel.expected { c with amountFen := amt1, aggravating := agg1 } =
      art142ClassificationModel.expected { c with amountFen := amt2, aggravating := agg2 } ∧
    (c.hasSubstandardConduct = true →
     drugSafeHarborModel.expected c.safeHarbor = false →
     c.subjectiveIntent = .established →
     (art142ClassificationModel.expected c = some .espSeriousConsequenceTier ↔
       c.harm.causedDeath = true ∨ drugHarmItems1To5 c.harm = true) ∧
     (art142ClassificationModel.expected c = some .seriousHarmTier ↔
       c.harm.causedDeath = false ∧ drugHarmItems1To5 c.harm = false ∧
         drugSeriousHealthHarm c.harm = true)) := by
  refine ⟨rfl, fun hCond hNoSafe hInt => ?_⟩
  simp only [art142ClassificationModel, hCond, hNoSafe, hInt, Bool.not_true, Bool.false_or,
    Bool.false_eq_true, ↓reduceIte]
  cases hD : c.harm.causedDeath <;> cases h5 : drugHarmItems1To5 c.harm <;>
    cases hS : drugSeriousHealthHarm c.harm <;> simp

/-- 定理4（通用 `∀`）：药品使用单位人员提供假/劣药的有偿/无偿二分与药品解释第18条安全港出罪充要条件
（民间配方缺少“数量不大”或缺少“无伤害/延误诊治”均不得出罪）。 -/
theorem art141_art142_medical_provider_and_safe_harbor
    (f : DrugSafeHarborFacts) (isPaid : Bool) :
    (drugSafeHarborModel.expected f = true ↔
      (f.folkTraditionalRecipe = true ∧ f.smallQuantity = true ∧ f.noHarmOrTreatmentDelay = true) ∨
      f.nonProfitSelfHelpOrMutualAid = true) ∧
    (medicalUnitProviderModel.expected true .established isPaid =
      some (if isPaid then .deemedSale else .deemedProvision)) ∧
    medicalUnitProviderModel.expected true .undetermined isPaid = none ∧
    drugSafeHarborModel.expected ⟨true, true, false, false⟩ = false ∧
    drugSafeHarborModel.expected ⟨true, false, true, false⟩ = false := by
  refine ⟨?_, ?_, rfl, rfl, rfl⟩
  · cases f with
    | mk r q n s => cases r <;> cases q <;> cases n <;> cases s <;> decide
  · cases isPaid <;> rfl

/-! ## 二、第142条之一妨害药品管理罪（刑法修正案十一）与第141/142条竞合择一重罪 -/

/-- 第142条之一第1款列举的四类妨害药品管理法定行为。 -/
@[legal_model, legal_non_action] inductive Art142_1Form where
  | bannedDrug
  | unapprovedProdImportOrSale
  | falseRegistrationData
  | fabricatedProdTestRecords
  deriving DecidableEq, Repr, Inhabited

/-- 第142条之一第1款四类法定行为列举模型。 -/
@[legal_model] def art142_1FormsModel : LegalModel (List Art142_1Form) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 142 1) "1"
       "违反药品管理法规，有下列情形之一，足以严重危害人体健康的，处三年以下有期徒刑或者拘役，并处或者单处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金：\n（一）生产、销售国务院药品监督管理部门禁止使用的药品的；\n（二）未取得药品相关批准证明文件生产、进口药品或者明知是上述药品而销售的；\n（三）药品申请注册中提供虚假的证明、数据、资料、样品或者采取其他欺骗手段的；\n（四）编造生产、检验记录的。"
     methods := [.literal]
     conclusion := "刑法第142条之一第1款封闭列举四类妨害药品管理行为，且均须结合“足以严重危害人体健康”具体危险要件。"
     scopeNote := "系《刑法修正案（十一）》（2021-03-01施行）新增条文，仅适用于施行后对应行为。" },
   [.bannedDrug, .unapprovedProdImportOrSale, .falseRegistrationData, .fabricatedProdTestRecords]⟩

@[legal_model] def art142_1FormsMapping : LegalModel.EnumerationMapping art142_1FormsModel :=
  { entries :=
      [ ("禁止使用的药品", [.bannedDrug])
      , ("未取得药品相关批准证明文件", [.unapprovedProdImportOrSale])
      , ("药品申请注册中提供虚假", [.falseRegistrationData])
      , ("编造生产、检验记录", [.fabricatedProdTestRecords]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第142条之一量刑档次。 -/
@[legal_model, legal_non_action] inductive Art142_1Tier where
  | notConstituted
  | baseTier
  | seriousTier
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "未构成第142条之一之否定状态"] Art142_1Tier.notConstituted

@[legal_model] def art142_1TiersModel : LegalModel (List Art142_1Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 142 1) "1"
       "违反药品管理法规，有下列情形之一，足以严重危害人体健康的，处三年以下有期徒刑或者拘役，并处或者单处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金：\n（一）生产、销售国务院药品监督管理部门禁止使用的药品的；\n（二）未取得药品相关批准证明文件生产、进口药品或者明知是上述药品而销售的；\n（三）药品申请注册中提供虚假的证明、数据、资料、样品或者采取其他欺骗手段的；\n（四）编造生产、检验记录的。"
     methods := [.literal]
     conclusion := "刑法第142条之一第1款设置基本档（三年以下/拘役）与严重情节档（三至七年）两档。"
     scopeNote := "仅作第142条之一二档结构列举映射。" },
   [.baseTier, .seriousTier]⟩

@[legal_model] def art142_1TiersMapping : LegalModel.EnumerationMapping art142_1TiersModel :=
  { entries :=
      [ ("足以严重危害人体健康", [.baseTier])
      , ("三年以上七年以下有期徒刑", [.seriousTier]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第142条之一各档次法定刑结构（一档：三年以下/拘役，并处或者单处罚金；二档：三至七年，并处罚金）。 -/
@[legal_model] def art142_1PenaltyBand : Art142_1Tier → Option PenaltyBand
  | .notConstituted => none
  | .baseTier => some ⟨0, false, true, .fixedTerm 36, .concurrentOrSoleFine⟩
  | .seriousTier => some ⟨36, false, false, .fixedTerm 84, .mandatoryConcurrentFine⟩

/-- 第142条之一案件输入（结合药品解释第7、8条）。 -/
@[legal_model] structure Art142_1Case where
  /-- 实施的法定行为类别。 -/
  form : Art142_1Form
  /-- 主观故意最终综合认定。 -/
  subjectiveIntent : FactStatus
  /-- 药品解释第7条：“足以严重危害人体健康”具体危险要件（三值）。 -/
  sufficientToSeriouslyEndanger : FactStatus
  /-- 药品解释第8条第1款（援引第2条）：“对人体健康造成严重危害”。 -/
  harm : DrugHarmFacts
  /-- 第8条第2款第（一）（二）项：生产、销售金额（单位：分；仅对第1、2项行为升格，门槛50万元=50_000_000分）。 -/
  amountFen : Nat
  /-- 第8条第2款第（三）（四）项：注册造假或编造生产、检验记录“造成严重后果”。 -/
  causedSeriousConsequenceForForm34 : Bool
  /-- 第8条第2款第（五）项：造成恶劣社会影响或者具有其他严重情节。 -/
  severeSocialImpactOrOther : Bool
  /-- 药品解释第18条安全港。 -/
  safeHarbor : DrugSafeHarborFacts
  deriving DecidableEq, Repr, Inhabited

/-- 第142条之一妨害药品管理罪分档模型。 -/
@[legal_model] def art142_1ClassificationModel : LegalModel (Art142_1Case → Option Art142_1Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 142 1) "1"
       "违反药品管理法规，有下列情形之一，足以严重危害人体健康的，处三年以下有期徒刑或者拘役，并处或者单处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金：\n（一）生产、销售国务院药品监督管理部门禁止使用的药品的；\n（二）未取得药品相关批准证明文件生产、进口药品或者明知是上述药品而销售的；\n（三）药品申请注册中提供虚假的证明、数据、资料、样品或者采取其他欺骗手段的；\n（四）编造生产、检验记录的。"
     methods := [.literal, .systematic]
     conclusion := "第142条之一以“足以严重危害人体健康”为入罪门槛；二档升格包含第2条严重健康危害，或第8条第2款中（一）（二）项50万元以上金额、（三）（四）项造成严重后果、以及（五）项恶劣社会影响/其他严重情节。"
     scopeNote := "仅适用于2021-03-01《刑法修正案（十一）》施行后的行为；药品解释第7条列举的9项情形统一归结为 `sufficientToSeriouslyEndanger` 三值状态。"
     supporting := [
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 7, "1"⟩,
         "实施妨害药品管理的行为，具有下列情形之一的，应当认定为刑法第一百四十二条之一规定的“足以严重危害人体健康”：\n（一）生产、销售国务院药品监督管理部门禁止使用的药品，综合生产、销售的时间、数量、禁止使用原因等情节，认为具有严重危害人体健康的现实危险的；\n（二）未取得药品相关批准证明文件生产药品或者明知是上述药品而销售，涉案药品属于本解释第一条第一项至第三项规定情形的；\n（三）未取得药品相关批准证明文件生产药品或者明知是上述药品而销售，涉案药品的适应症、功能主治或者成分不明的；\n（四）未取得药品相关批准证明文件生产药品或者明知是上述药品而销售，涉案药品没有国家药品标准，且无核准的药品质量标准，但检出化学药成分的；\n（五）未取得药品相关批准证明文件进口药品或者明知是上述药品而销售，涉案药品在境外也未合法上市的；\n（六）在药物非临床研究或者药物临床试验过程中故意使用虚假试验用药品，或者瞒报与药物临床试验用药品相关的严重不良事件的；\n（七）故意损毁原始药物非临床研究数据或者药物临床试验数据，或者编造受试动物信息、受试者信息、主要试验过程记录、研究数据、检测数据等药物非临床研究数据或者药物临床试验数据，影响药品的安全性、有效性和质量可控性的；\n（八）编造生产、检验记录，影响药品的安全性、有效性和质量可控性的；\n（九）其他足以严重危害人体健康的情形。"⟩,
         .authoritativeInterpretation, "药品解释第7条逐项界定四类妨害药品管理行为构成“足以严重危害人体健康”的具体情形。"⟩,
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 8, "2"⟩,
         "实施妨害药品管理的行为，足以严重危害人体健康，并具有下列情形之一的，应当认定为刑法第一百四十二条之一规定的“有其他严重情节”：\n（一）生产、销售国务院药品监督管理部门禁止使用的药品，生产、销售的金额五十万元以上的；\n（二）未取得药品相关批准证明文件生产、进口药品或者明知是上述药品而销售，生产、销售的金额五十万元以上的；\n（三）药品申请注册中提供虚假的证明、数据、资料、样品或者采取其他欺骗手段，造成严重后果的；\n（四）编造生产、检验记录，造成严重后果的；\n（五）造成恶劣社会影响或者具有其他严重情节的情形。"⟩,
         .authoritativeInterpretation, "药品解释第8条第2款将50万元金额门槛限定于第1、2项行为，而第3、4项以“造成严重后果”升格。"⟩]
     assumptions := ["药品解释第8条第1款（实害）已蕴含足以严重危害人体健康，但本模型仍按原文显式要求 `sufficientToSeriouslyEndanger = .established` 或实际发生 `drugSeriousHealthHarm` 时须同步查明危险要件。"]
     externalFacts := ["境外是否合法上市证据、地市级以上药监部门“足以严重危害人体健康”认定意见及严重后果评估。"] },
   fun c =>
     if drugSafeHarborModel.expected c.safeHarbor then
       some .notConstituted
     else
       match c.subjectiveIntent, c.sufficientToSeriouslyEndanger with
       | .negated, _ => some .notConstituted
       | _, .negated => some .notConstituted
       | .established, .established =>
         let moneyEscalates :=
           match c.form with
           | .bannedDrug | .unapprovedProdImportOrSale => c.amountFen ≥ 50_000_000
           | .falseRegistrationData | .fabricatedProdTestRecords => false
         let form34Consequence :=
           match c.form with
           | .falseRegistrationData | .fabricatedProdTestRecords => c.causedSeriousConsequenceForForm34
           | .bannedDrug | .unapprovedProdImportOrSale => false
         if drugSeriousHealthHarm c.harm || moneyEscalates || form34Consequence || c.severeSocialImpactOrOther then
           some .seriousTier
         else
           some .baseTier
       | _, _ => none⟩

/-- 第142条之一第2款及药品解释第8条第3款：与第141条、第142条竞合时择一重罪判定。 -/
@[legal_model] def art142_1ConcurrenceModel :
    LegalModel (Art142_1Tier → Option PenaltyBand → Option ConcurrenceWinner) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 142 1) "2"
       "有前款行为，同时又构成本法第一百四十一条、第一百四十二条规定之罪或者其他犯罪的，依照处罚较重的规定定罪处罚。"
     methods := [.literal, .systematic]
     conclusion := "第142条之一与第141条、第142条竞合时，必须逐档比较法定刑轻重（主刑上限→主刑下限→财产刑强制性）：第141条基本档（并处罚金）重于第142条之一基本档（并处或单处罚金）；第142条之一二档（3–7年）重于第141条基本档（3年以下）；第141条二/三档与第142条一/二档均重于第142条之一二档。"
     scopeNote := "仅比较竞合两罪已成立档次的法定刑轻重；若任一罪未构成，返回 none（不发生想象竞合）。"
     supporting := [
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 8, "3"⟩,
         "实施刑法第一百四十二条之一规定的行为，同时又构成生产、销售、提供假药罪、生产、销售、提供劣药罪或者其他犯罪的，依照处罚较重的规定定罪处罚。"⟩,
         .authoritativeInterpretation, "药品解释第8条第3款重申第142条之一第2款的从一重处断规则。"⟩]
     externalFacts := ["具体案件是否同时构成两罪的事实构成要件。"] },
   fun t142_1 otherBand? =>
     match art142_1PenaltyBand t142_1, otherBand? with
     | some b1, some b2 => some (selectHeavierBand b1 b2)
     | _, _ => none⟩

/-- 定理5（通用 `∀` + ±1 分边界 + 第3/4项金额无关性）：第142条之一入罪门与二档升格充要刻画，
证明第1、2项在 49_999_999 vs 50_000_000 分跃升，而第3、4项在无严重后果时对任意 `amt` 均不升格。 -/
theorem art142_1_entry_and_tier_iff (c : Art142_1Case) (amt : Nat) :
    (drugSafeHarborModel.expected c.safeHarbor = false →
     c.subjectiveIntent = .established →
     c.sufficientToSeriouslyEndanger = .negated →
     art142_1ClassificationModel.expected c = some .notConstituted) ∧
    (let noHarm : DrugHarmFacts := ⟨false, false, 0, 0, 0, false, false, false⟩
     let noSafe : DrugSafeHarborFacts := ⟨false, false, false, false⟩
     art142_1ClassificationModel.expected ⟨.bannedDrug, .established, .established, noHarm, 49_999_999, false, false, noSafe⟩
       = some .baseTier ∧
     art142_1ClassificationModel.expected ⟨.bannedDrug, .established, .established, noHarm, 50_000_000, false, false, noSafe⟩
       = some .seriousTier ∧
     art142_1ClassificationModel.expected ⟨.falseRegistrationData, .established, .established, noHarm, amt, false, false, noSafe⟩
       = some .baseTier ∧
     art142_1ClassificationModel.expected ⟨.fabricatedProdTestRecords, .established, .established, noHarm, amt, false, false, noSafe⟩
       = some .baseTier) := by
  refine ⟨fun hSafe hInt hNeg => ?_, ?_⟩
  · simp [art142_1ClassificationModel, hSafe, hInt, hNeg]
  · simp [art142_1ClassificationModel, drugSafeHarborModel, drugSeriousHealthHarm]

/-- 定理6（全档穷尽比较 + 比较序反自反性与财产刑严格梯度）：
第142条之一与第141条、第142条竞合时的逐档胜出表——第141条基本档胜第142条之一基本档（并处罚金 > 并处或单处罚金），
第142条之一二档胜第141条基本档（3–7年 > 3年以下），第141条二/三档与第142条一/二档全胜第142条之一二档；
并证明 `penaltyBandHeavier` 严格反自反且财产刑梯度满足 没收财产/并处罚金 > 并处罚金 > 并处或单处罚金。 -/
theorem art142_1_concurrence_heavier_provision_wins (b : PenaltyBand) :
    penaltyBandHeavier b b = false ∧
    selectHeavierBand b b = .equalSeverity ∧
    selectHeavierBand ⟨36, false, false, .fixedTerm 120, .concurrentFineOrConfiscation⟩
      ⟨36, false, false, .fixedTerm 120, .mandatoryConcurrentFine⟩ = .first ∧
    selectHeavierBand ⟨0, false, false, .fixedTerm 36, .mandatoryConcurrentFine⟩
      ⟨0, false, true, .fixedTerm 36, .mandatoryConcurrentFine⟩ = .first ∧
    selectHeavierBand ⟨0, false, true, .fixedTerm 36, .mandatoryConcurrentFine⟩
      ⟨0, true, true, .fixedTerm 36, .mandatoryConcurrentFine⟩ = .first ∧
    selectHeavierBand ⟨60, false, false, .fixedTerm 120, .mandatoryConcurrentFine⟩
      ⟨36, false, false, .fixedTerm 120, .mandatoryConcurrentFine⟩ = .first ∧
    art142_1ConcurrenceModel.expected .baseTier (art141PenaltyBand .baseTier) = some .second ∧
    art142_1ConcurrenceModel.expected .seriousTier (art141PenaltyBand .baseTier) = some .first ∧
    art142_1ConcurrenceModel.expected .seriousTier (art141PenaltyBand .seriousTier) = some .second ∧
    art142_1ConcurrenceModel.expected .seriousTier (art141PenaltyBand .espSeriousTier) = some .second ∧
    art142_1ConcurrenceModel.expected .baseTier (art142PenaltyBand .seriousHarmTier) = some .second ∧
    art142_1ConcurrenceModel.expected .seriousTier (art142PenaltyBand .seriousHarmTier) = some .second ∧
    art142_1ConcurrenceModel.expected .seriousTier (art142PenaltyBand .espSeriousConsequenceTier) = some .second ∧
    art142_1ConcurrenceModel.expected .notConstituted (art141PenaltyBand .baseTier) = none := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · cases b with
    | mk minM ac ad maxC prop =>
      cases maxC <;> cases ac <;> cases ad <;> cases prop <;>
        simp [penaltyBandHeavier, maxCustodialRank, lowerBoundRigidity, propertyPenaltyRank]
  · cases b with
    | mk minM ac ad maxC prop =>
      cases maxC <;> cases ac <;> cases ad <;> cases prop <;>
        simp [selectHeavierBand, penaltyBandHeavier, maxCustodialRank, lowerBoundRigidity, propertyPenaltyRank]

/-! ## 三、第143条与第144条危害食品安全犯罪、公历期间窗口与“明知”三层隔离 -/

/-- 食品解释第2条、第4条、第6条、第8条涉及的人体健康伤害与食物中毒人数事实。 -/
@[legal_model] structure FoodHarmFacts where
  /-- 致人死亡（第143条三档、第144条三档联动第141条）。 -/
  causedDeath : Bool
  /-- 第4条（二）：造成重度残疾以上。 -/
  causedSevereDisabilityOrAbove : Bool
  /-- 第4条（三）：造成重伤、中度残疾或者器官组织损伤导致严重功能障碍的人数。 -/
  seriousInjuryOrModDisabilityCount : Nat
  /-- 第4条（四）：造成轻度残疾或者器官组织损伤导致一般功能障碍的人数。 -/
  mildDisabilityOrGenDysfunctionCount : Nat
  /-- 第2条（一）/ 第4条（四）：造成轻伤人数。 -/
  minorInjuryCount : Nat
  /-- 第2条（四）/ 第4条（五）：造成严重食物中毒或者其他严重食源性疾病的人数。 -/
  severeFoodPoisoningCount : Nat
  /-- 第2条（五）：其他对人体健康造成严重危害的情形。 -/
  otherSeriousHealthHarm : Bool
  /-- 第4条（六）：其他特别严重的后果。 -/
  otherEspSeriousConsequence : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 食品解释第2条：“对人体健康造成严重危害”（适用于第143条及经第6条援引的第144条）。 -/
@[legal_model] def foodSeriousHealthHarm (h : FoodHarmFacts) : Bool :=
  h.causedDeath ||
    h.causedSevereDisabilityOrAbove ||
    h.seriousInjuryOrModDisabilityCount ≥ 1 ||
    h.mildDisabilityOrGenDysfunctionCount ≥ 1 ||
    h.minorInjuryCount ≥ 1 ||
    h.severeFoodPoisoningCount ≥ 10 ||
    h.otherSeriousHealthHarm

/-- 食品解释第4条第（二）至（六）项（不含致人死亡，供第144条第8条援引）。 -/
@[legal_model] def foodEspSeriousItems2To6 (h : FoodHarmFacts) : Bool :=
  h.causedSevereDisabilityOrAbove ||
    h.seriousInjuryOrModDisabilityCount ≥ 3 ||
    h.mildDisabilityOrGenDysfunctionCount ≥ 5 ||
    h.minorInjuryCount ≥ 10 ||
    h.severeFoodPoisoningCount ≥ 30 ||
    h.otherEspSeriousConsequence

/-- 食品解释第4条完整“后果特别严重”（致人死亡 ∨ 第2–6项）。 -/
@[legal_model] def foodEspSeriousConsequence (h : FoodHarmFacts) : Bool :=
  h.causedDeath || foodEspSeriousItems2To6 h

/-- 基于 `CnLaw.Kernel.TimePeriod` 的精确格里高利历“持续时间六个月以上”判定（食品解释第3条第2项、第7条第2项）。
使用 `Ymd.addMonthsClamped? 6` 与日期序比较，绝不使用 180 天近似；日期非法或倒置时返回 `.unknown` 保守闭环。 -/
@[legal_model] def foodDurationAtLeastSixMonthsModel :
    LegalModel (Ymd → Ymd → TimeOutcome Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
         "2022-01-01", 3, "1"⟩,
       "生产、销售不符合食品安全标准的食品，具有下列情形之一的，应当认定为刑法第一百四十三条规定的“其他严重情节”：\n（一）生产、销售金额二十万元以上的；\n（二）生产、销售金额十万元以上不满二十万元，不符合食品安全标准的食品数量较大或者生产、销售持续时间六个月以上的；\n（三）生产、销售金额十万元以上不满二十万元，属于特殊医学用途配方食品、专供婴幼儿的主辅食品的；\n（四）生产、销售金额十万元以上不满二十万元，且在中小学校园、托幼机构、养老机构及周边面向未成年人、老年人销售的；\n（五）生产、销售金额十万元以上不满二十万元，曾因危害食品安全犯罪受过刑事处罚或者二年内因危害食品安全违法行为受过行政处罚的；\n（六）其他情节严重的情形。"⟩
     methods := [.literal]
     conclusion := "“生产、销售持续时间六个月以上”按起止公历日期通过 `Ymd.addMonthsClamped? 6` 严格计算，非法日期或终止日早于起始日返回 `.unknown`，不以 180 天近似。"
     scopeNote := "同时适用于食品解释第7条第2项（有毒、有害食品持续时间六个月以上）。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 7, "1"⟩,
         "生产、销售有毒、有害食品，具有下列情形之一的，应当认定为刑法第一百四十四条规定的“其他严重情节”：\n（一）生产、销售金额二十万元以上不满五十万元的；\n（二）生产、销售金额十万元以上不满二十万元，有毒、有害食品数量较大或者生产、销售持续时间六个月以上的；\n（三）生产、销售金额十万元以上不满二十万元，属于特殊医学用途配方食品、专供婴幼儿的主辅食品的；\n（四）生产、销售金额十万元以上不满二十万元，且在中小学校园、托幼机构、养老机构及周边面向未成年人、老年人销售的；\n（五）生产、销售金额十万元以上不满二十万元，曾因危害食品安全犯罪受过刑事处罚或者二年内因危害食品安全违法行为受过行政处罚的；\n（六）有毒、有害的非食品原料毒害性强或者含量高的；\n（七）其他情节严重的情形。"⟩,
         .relatedProvision, "食品解释第7条第2项沿用相同的“持续时间六个月以上”标准。"⟩]
     externalFacts := ["生产、销售行为的起止公历日期。"] },
   fun startDate endDate =>
     if !startDate.valid || !endDate.valid then
       .unknown .invalidDate
     else if endDate.lt startDate then
       .unknown .chronologyViolation
     else
       match startDate.addMonthsClamped? 6 with
       | none => .unknown .invalidDate
       | some sixMonthCutoff => .determined (sixMonthCutoff.le endDate)⟩

/-- 基于 `CnLaw.Kernel.TimePeriod` 的精确格里高利历“二年内”前科行政处罚窗口（食品解释第25条）。
以第一次行政处罚生效之日 `penaltyEffectiveDate` 加 2 个公历年（`Ymd.addYearsClamped? 2`）为截止日，
严格处理闰年（2024-02-29 顺延钳位至 2026-02-28；跨越闰年的 731 天仍在二年内），绝不以 730 天近似。 -/
@[legal_model] def foodWithinTwoYearsAdminPenaltyModel :
    LegalModel (Ymd → Ymd → TimeOutcome Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
         "2022-01-01", 25, "1"⟩,
       "本解释所称“二年内”，以第一次违法行为受到行政处罚的生效之日与又实施相应行为之日的时间间隔计算确定。"⟩
     methods := [.literal]
     conclusion := "食品解释第25条“二年内”自第一次行政处罚生效之日起算至又实施相应行为之日，以精确公历加二年（`Ymd.addYearsClamped? 2`）闭区间判定；非法日期或再犯日早于生效日返回 `.unknown`。"
     scopeNote := "仅适用于食品解释第3条第5项、第7条第5项中的“二年内因危害食品安全违法行为受过行政处罚”。"
     externalFacts := ["第一次行政处罚生效日期及再次实施危害食品安全行为的日期。"] },
   fun penaltyEffectiveDate reoffenseDate =>
     if !penaltyEffectiveDate.valid || !reoffenseDate.valid then
       .unknown .invalidDate
     else if reoffenseDate.lt penaltyEffectiveDate then
       .unknown .chronologyViolation
     else
       match penaltyEffectiveDate.addYearsClamped? 2 with
       | none => .unknown .invalidDate
       | some twoYearCutoff => .determined (reoffenseDate.le twoYearCutoff)⟩

/-- 食品解释第3条第（二）至（五）项 / 第7条第（二）至（五）项共同的 10万–<20万 加重情形输入。 -/
@[legal_model] structure FoodMidBandAggravators where
  /-- 数量较大。 -/
  largeQuantity : Bool
  /-- 生产、销售起止日期（用于精确判断持续时间是否满六个月；未提供时为 `none`）。 -/
  durationRange : Option (Ymd × Ymd)
  /-- 属于特殊医学用途配方食品、专供婴幼儿的主辅食品。 -/
  specialMedicalOrInfantFood : Bool
  /-- 在中小学校园、托幼机构、养老机构及周边面向未成年人、老年人销售。 -/
  soldAroundSchoolsOrElderlyCare : Bool
  /-- 曾因危害食品安全犯罪受过刑事处罚。 -/
  priorFoodCrimeConviction : Bool
  /-- 曾因危害食品安全违法行为受过行政处罚的生效日与再犯日（用于精确判定是否二年内；无前科为 `none`）。 -/
  priorFoodAdminPenaltyDates : Option (Ymd × Ymd)
  deriving DecidableEq, Repr, Inhabited

/-- 评估 10万–<20万 附加情节是否成立（日期非法/倒置且无其他确定成立项时保留 `.unknown`）。 -/
@[legal_model] def evalFoodMidBandAggravators (a : FoodMidBandAggravators) : TimeOutcome Bool :=
  let definiteTrue :=
    a.largeQuantity || a.specialMedicalOrInfantFood ||
      a.soldAroundSchoolsOrElderlyCare || a.priorFoodCrimeConviction
  if definiteTrue then .determined true
  else
    let durRes : TimeOutcome Bool :=
      match a.durationRange with
      | none => .determined false
      | some (s, e) => foodDurationAtLeastSixMonthsModel.expected s e
    let admRes : TimeOutcome Bool :=
      match a.priorFoodAdminPenaltyDates with
      | none => .determined false
      | some (p, r) => foodWithinTwoYearsAdminPenaltyModel.expected p r
    match durRes, admRes with
    | .determined true, _ => .determined true
    | _, .determined true => .determined true
    | .determined false, .determined false => .determined false
    | .unknown r, _ => .unknown r
    | _, .unknown r => .unknown r

/-- 第143条不符合安全标准的食品罪量刑档次。 -/
@[legal_model, legal_non_action] inductive Art143Tier where
  | notConstituted
  | baseTier
  | seriousTier
  | espSeriousTier
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "未构成第143条之否定状态"] Art143Tier.notConstituted

@[legal_model] def art143TiersModel : LegalModel (List Art143Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 143 "1"
       "生产、销售不符合食品安全标准的食品，足以造成严重食物中毒事故或者其他严重食源性疾病的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金；后果特别严重的，处七年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"
     methods := [.literal]
     conclusion := "刑法第143条设置具体危险基本档、严重危害/严重情节档、后果特别严重档三档。"
     scopeNote := "仅作第143条三档结构列举映射。" },
   [.baseTier, .seriousTier, .espSeriousTier]⟩

@[legal_model] def art143TiersMapping : LegalModel.EnumerationMapping art143TiersModel :=
  { entries :=
      [ ("足以造成严重食物中毒事故", [.baseTier])
      , ("三年以上七年以下有期徒刑", [.seriousTier])
      , ("七年以上有期徒刑或者无期徒刑", [.espSeriousTier]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第143条各档法定刑结构（一档：3年以下/拘役+罚金；二档：3–7年+罚金；三档：7年以上/无期+罚金或没收财产）。 -/
@[legal_model] def art143PenaltyBand : Art143Tier → Option PenaltyBand
  | .notConstituted => none
  | .baseTier => some ⟨0, false, true, .fixedTerm 36, .mandatoryConcurrentFine⟩
  | .seriousTier => some ⟨36, false, false, .fixedTerm 84, .mandatoryConcurrentFine⟩
  | .espSeriousTier => some ⟨84, false, false, .lifeImprisonment, .concurrentFineOrConfiscation⟩

/-- 第143条案件输入。 -/
@[legal_model] structure Art143Case where
  /-- 是否存在生产、销售不符合食品安全标准的食品的行为。 -/
  hasUnsafeFoodConduct : Bool
  /-- 主观故意最终综合认定。 -/
  subjectiveIntent : FactStatus
  /-- 食品解释第1条：“足以造成严重食物中毒事故或者其他严重食源性疾病”（具体危险入罪门，三值）。 -/
  sufficientToCausePoisoning : FactStatus
  /-- 生产、销售金额（单位：分）。 -/
  amountFen : Nat
  /-- 第3条（二）至（五）项 10万–<20万 加重情形。 -/
  midBandAggravators : FoodMidBandAggravators
  /-- 第3条（六）项兜底“其他情节严重的情形”。 -/
  otherSeriousCircumstance : Bool
  /-- 人身危害与食物中毒人数事实。 -/
  harm : FoodHarmFacts
  deriving DecidableEq, Repr, Inhabited

/-- 第143条不符合安全标准的食品罪三档归类模型。
注意：食品解释第4条“后果特别严重”全为人身伤亡与食源性疾病人数项，不包含纯金额门槛（与第144条解释第8条的50万元三档门槛严格不对称）。 -/
@[legal_model] def art143ClassificationModel : LegalModel (Art143Case → Option Art143Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 143 "1"
       "生产、销售不符合食品安全标准的食品，足以造成严重食物中毒事故或者其他严重食源性疾病的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金；后果特别严重的，处七年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"
     methods := [.literal, .systematic]
     conclusion := "第143条为具体危险犯，必须具备“足以造成严重食物中毒事故或者其他严重食源性疾病”方入罪；二档含第2条严重危害及第3条20万以上或10万–<20万加特定情节；三档“后果特别严重”依第4条全为人身实害/群体中毒，无纯金额升格通道。"
     scopeNote := "不构成第143条或与第140条竞合时，另依第149条及食品解释第13条评价；日期期间非法/倒置导致10万–<20万附加情节未定时返回 none。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 1, "1"⟩,
         "生产、销售不符合食品安全标准的食品，具有下列情形之一的，应当认定为刑法第一百四十三条规定的“足以造成严重食物中毒事故或者其他严重食源性疾病”：\n（一）含有严重超出标准限量的致病性微生物、农药残留、兽药残留、生物毒素、重金属等污染物质以及其他严重危害人体健康的物质的；\n（二）属于病死、死因不明或者检验检疫不合格的畜、禽、兽、水产动物肉类及其制品的；\n（三）属于国家为防控疾病等特殊需要明令禁止生产、销售的；\n（四）特殊医学用途配方食品、专供婴幼儿的主辅食品营养成分严重不符合食品安全标准的；\n（五）其他足以造成严重食物中毒事故或者严重食源性疾病的情形。"⟩,
         .authoritativeInterpretation, "食品解释第1条列举第143条具体危险入罪门的五项情形。"⟩,
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 2, "1"⟩,
         "生产、销售不符合食品安全标准的食品，具有下列情形之一的，应当认定为刑法第一百四十三条规定的“对人体健康造成严重危害”：\n（一）造成轻伤以上伤害的；\n（二）造成轻度残疾或者中度残疾的；\n（三）造成器官组织损伤导致一般功能障碍或者严重功能障碍的；\n（四）造成十人以上严重食物中毒或者其他严重食源性疾病的；\n（五）其他对人体健康造成严重危害的情形。"⟩,
         .authoritativeInterpretation, "食品解释第2条明确第143条（及第144条）“对人体健康造成严重危害”的五项情形。"⟩,
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 4, "1"⟩,
         "生产、销售不符合食品安全标准的食品，具有下列情形之一的，应当认定为刑法第一百四十三条规定的“后果特别严重”：\n（一）致人死亡的；\n（二）造成重度残疾以上的；\n（三）造成三人以上重伤、中度残疾或者器官组织损伤导致严重功能障碍的；\n（四）造成十人以上轻伤、五人以上轻度残疾或者器官组织损伤导致一般功能障碍的；\n（五）造成三十人以上严重食物中毒或者其他严重食源性疾病的；\n（六）其他特别严重的后果。"⟩,
         .authoritativeInterpretation, "食品解释第4条限定第143条“后果特别严重”不含纯金额项。"⟩]
     externalFacts := ["食品安全标准检验、致病危险专门性意见、中毒人数及伤残等级鉴定。"] },
   fun c =>
     if !c.hasUnsafeFoodConduct then
       some .notConstituted
     else
       match c.subjectiveIntent, c.sufficientToCausePoisoning with
       | .negated, _ => some .notConstituted
       | _, .negated => some .notConstituted
       | .established, .established =>
         if foodEspSeriousConsequence c.harm then
           some .espSeriousTier
         else if foodSeriousHealthHarm c.harm || c.amountFen ≥ 20_000_000 || c.otherSeriousCircumstance then
           some .seriousTier
         else if c.amountFen ≥ 10_000_000 && c.amountFen < 20_000_000 then
           match evalFoodMidBandAggravators c.midBandAggravators with
           | .determined true => some .seriousTier
           | .determined false => some .baseTier
           | .unknown _ => none
         else
           some .baseTier
       | _, _ => none⟩

/-- 食品解释第9条：“有毒、有害的非食品原料”的三类法定来源。 -/
@[legal_model, legal_non_action] inductive ToxicNonFoodSubstanceClass where
  | statutoryLawOrRegBanned
  | ministryPublishedListBanned
  | otherToxicOrHarmful
  deriving DecidableEq, Repr, Inhabited

/-- 食品解释第9条有毒、有害非食品原料类别列举模型。 -/
@[legal_model] def toxicSubstanceClassesModel : LegalModel (List ToxicNonFoodSubstanceClass) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
         "2022-01-01", 9, "1"⟩,
       "下列物质应当认定为刑法第一百四十四条规定的“有毒、有害的非食品原料”：\n（一）因危害人体健康，被法律、法规禁止在食品生产经营活动中添加、使用的物质；\n（二）因危害人体健康，被国务院有关部门列入《食品中可能违法添加的非食用物质名单》《保健食品中可能非法添加的物质名单》和国务院有关部门公告的禁用农药、《食品动物中禁止使用的药品及其他化合物清单》等名单上的物质；\n（三）其他有毒、有害的物质。"⟩
     methods := [.literal]
     conclusion := "食品解释第9条将“有毒、有害的非食品原料”归纳为法律/法规禁用物质、国务院有关部门禁用名单物质及其他有毒有害物质三类。"
     scopeNote := "具体物质是否属于有毒有害非食品原料难以确定时，依食品解释第24条结合鉴定意见、检验报告及行政主管部门书面意见认定。" },
   [.statutoryLawOrRegBanned, .ministryPublishedListBanned, .otherToxicOrHarmful]⟩

@[legal_model] def toxicSubstanceClassesMapping : LegalModel.EnumerationMapping toxicSubstanceClassesModel :=
  { entries :=
      [ ("法律、法规禁止", [.statutoryLawOrRegBanned])
      , ("被国务院有关部门列入", [.ministryPublishedListBanned])
      , ("其他有毒、有害的物质", [.otherToxicOrHarmful]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第144条生产、销售有毒、有害食品罪量刑档次。 -/
@[legal_model, legal_non_action] inductive Art144Tier where
  | notConstituted
  | baseTier
  | seriousTier
  | espSeriousLinkedArt141Tier
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "未构成第144条之否定状态"] Art144Tier.notConstituted

@[legal_model] def art144TiersModel : LegalModel (List Art144Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 144 "1"
       "在生产、销售的食品中掺入有毒、有害的非食品原料的，或者销售明知掺有有毒、有害的非食品原料的食品的，处五年以下有期徒刑，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处五年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，依照本法第一百四十一条的规定处罚。"
     methods := [.literal]
     conclusion := "刑法第144条设置五年以下基本档、五至十年严重档及联动第141条的特别严重档三档。"
     scopeNote := "仅作第144条三档结构列举映射。" },
   [.baseTier, .seriousTier, .espSeriousLinkedArt141Tier]⟩

@[legal_model] def art144TiersMapping : LegalModel.EnumerationMapping art144TiersModel :=
  { entries :=
      [ ("处五年以下有期徒刑", [.baseTier])
      , ("五年以上十年以下有期徒刑", [.seriousTier])
      , ("依照本法第一百四十一条", [.espSeriousLinkedArt141Tier]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第144条各档法定刑结构（一档：5年以下+罚金；二档：5–10年+罚金；三档：明确联动第141条，10年以上/无期/死刑+罚金或没收财产）。 -/
@[legal_model] def art144PenaltyBand : Art144Tier → Option PenaltyBand
  | .notConstituted => none
  | .baseTier => some ⟨0, false, false, .fixedTerm 60, .mandatoryConcurrentFine⟩
  | .seriousTier => some ⟨60, false, false, .fixedTerm 120, .mandatoryConcurrentFine⟩
  | .espSeriousLinkedArt141Tier => art141PenaltyBand .espSeriousTier

/-- 食品解释第10条“明知”三层隔离输入（严格区分推定基础可用、反证阻断与最终综合认定，绝不将推定直接喂入定罪）。 -/
@[legal_model] structure FoodKnowingEvidence where
  /-- （一）长期从事相关食品/食用农产品行业，不依法履行保障食品安全义务。 -/
  longTermIndustryBreach : Bool
  /-- （二）无合法有效购货凭证且不能提供或拒不提供来源。 -/
  noVoucherAndNoSource : Bool
  /-- （三）明显低于市场价格进货或销售且无合理原因。 -/
  abnormallyLowPriceNoReason : Bool
  /-- （四）在有关部门发出禁令或食品安全预警后继续销售。 -/
  continuedAfterBanOrWarning : Bool
  /-- （五）曾因危害食品安全受过行政或刑事处罚又实施同种行为。 -/
  priorFoodPenaltySameAct : Bool
  /-- （六）其他足以认定明知的情形。 -/
  otherSufficientBasis : Bool
  /-- “但存在相反证据并经查证属实的除外”：反证是否经查证属实（三值）。 -/
  contraryEvidenceVerified : FactStatus
  /-- 司法机关综合主客观因素作出的“明知”最终综合认定（三值，独立于推定通道）。 -/
  finalHolisticFinding : FactStatus
  deriving DecidableEq, Repr, Inhabited

/-- 三层“明知/主观故意”隔离层输出：绝不以反证强行覆写 `finalHolisticFinding` 为 `.negated`。 -/
@[legal_model] structure ThreeLayerKnowledgeAssessment where
  /-- 第一层：推定因子是否触发（存在任一法定推定基础情形）。 -/
  presumptionBasisAvailable : Bool
  /-- 第二层：经查证属实的反证是否阻断“可以推定”通道（仅阻断推定，不强行令最终认定为 `.negated`）。 -/
  rebuttalBlocksPresumption : Bool
  /-- 推定通道最终是否可用（`presumptionBasisAvailable && contraryEvidenceVerified == .negated`）。 -/
  presumptionChannelUsable : FactStatus
  /-- 第三层：供定罪构成直接消费的最终综合主观认定（透传司法机关综合认定，未经综合核定则保持 `.undetermined`）。 -/
  finalHolisticFinding : FactStatus
  deriving DecidableEq, Repr, Inhabited

/-- 食品解释第10条“明知”三层隔离评估模型。 -/
@[legal_model] def foodKnowingThreeLayerModel :
    LegalModel (FoodKnowingEvidence → ThreeLayerKnowledgeAssessment) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
         "2022-01-01", 10, "1"⟩,
       "刑法第一百四十四条规定的“明知”，应当综合行为人的认知能力、食品质量、进货或者销售的渠道及价格等主、客观因素进行认定。\n具有下列情形之一的，可以认定为刑法第一百四十四条规定的“明知”，但存在相反证据并经查证属实的除外：\n（一）长期从事相关食品、食用农产品生产、种植、养殖、销售、运输、贮存行业，不依法履行保障食品安全义务的；\n（二）没有合法有效的购货凭证，且不能提供或者拒不提供销售的相关食品来源的；\n（三）以明显低于市场价格进货或者销售且无合理原因的；\n（四）在有关部门发出禁令或者食品安全预警的情况下继续销售的；\n（五）因实施危害食品安全行为受过行政处罚或者刑事处罚，又实施同种行为的；\n（六）其他足以认定行为人明知的情形。"⟩
     methods := [.literal, .systematic]
     conclusion := "食品解释第10条“可以认定明知”仅为容许性推定基础，须分三层隔离：（1）法定推定因子是否触发；（2）相反证据经查证属实则阻断推定通道，但并不强行否定其他直接证据下的综合认定；（3）定罪模块仅消费 `finalHolisticFinding`，综合认定为 `.undetermined` 时绝不因存在异常价格等推定因子而自动定罪。"
     scopeNote := "仅适用于刑法第144条销售明知掺有有毒、有害非食品原料食品罪的主观明知审查；不得外推至其他罪名。"
     assumptions := ["第10条“可以认定”不是必致定罪的布尔捷径，最终综合认定须由审判机关在审查全案主客观证据后作出。"]
     externalFacts := ["行为人认知能力、反证查证属实与否及全案主客观综合心证。"] },
   fun e =>
     let basis :=
       e.longTermIndustryBreach || e.noVoucherAndNoSource ||
         e.abnormallyLowPriceNoReason || e.continuedAfterBanOrWarning ||
         e.priorFoodPenaltySameAct || e.otherSufficientBasis
     let blocked := e.contraryEvidenceVerified == .established
     let usable : FactStatus :=
       if !basis then .negated
       else
         match e.contraryEvidenceVerified with
         | .established => .negated
         | .negated => .established
         | .undetermined => .undetermined
     ⟨basis, blocked, usable, e.finalHolisticFinding⟩⟩

/-- 药品解释第10条“主观故意”三层隔离输入（与食品解释第10条严格分立，遵循法律术语相对性）。 -/
@[legal_model] structure DrugIntentEvidence where
  /-- （一）药品价格明显异于市场价格。 -/
  abnormalDrugPrice : Bool
  /-- （二）向不具有资质的生产者、销售者购买药品，且不能提供合法有效来历证明。 -/
  unlicensedSupplierNoProof : Bool
  /-- （三）逃避、抗拒监督检查。 -/
  evadedOrResistedInspection : Bool
  /-- （四）转移、隐匿、销毁涉案药品、进销货记录。 -/
  concealedOrDestroyedDrugsOrRecords : Bool
  /-- （五）曾因实施危害药品安全违法犯罪行为受过处罚，又实施同类行为。 -/
  priorDrugPenaltySameAct : Bool
  /-- （六）其他足以认定行为人主观故意的情形。 -/
  otherSufficientIntentBasis : Bool
  /-- “但有证据证明确实不具有故意的除外”：无故意反证是否成立（三值）。 -/
  noIntentEvidenceVerified : FactStatus
  /-- 司法机关结合从业经历、认知能力、渠道价格等作出的主观故意最终综合认定（三值）。 -/
  finalHolisticFinding : FactStatus
  deriving DecidableEq, Repr, Inhabited

/-- 药品解释第10条“主观故意”三层隔离评估模型。 -/
@[legal_model] def drugIntentThreeLayerModel :
    LegalModel (DrugIntentEvidence → ThreeLayerKnowledgeAssessment) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
         "2022-03-06", 10, "1"⟩,
       "办理生产、销售、提供假药、生产、销售、提供劣药、妨害药品管理等刑事案件，应当结合行为人的从业经历、认知能力、药品质量、进货渠道和价格、销售渠道和价格以及生产、销售方式等事实综合判断认定行为人的主观故意。具有下列情形之一的，可以认定行为人有实施相关犯罪的主观故意，但有证据证明确实不具有故意的除外：\n（一）药品价格明显异于市场价格的；\n（二）向不具有资质的生产者、销售者购买药品，且不能提供合法有效的来历证明的；\n（三）逃避、抗拒监督检查的；\n（四）转移、隐匿、销毁涉案药品、进销货记录的；\n（五）曾因实施危害药品安全违法犯罪行为受过处罚，又实施同类行为的；\n（六）其他足以认定行为人主观故意的情形。"⟩
     methods := [.literal, .systematic]
     conclusion := "药品解释第10条主观故意推定同样实行三层隔离：推定因子与反证仅决定推定通道可用性，反证成立阻断推定但不强行令最终综合认定变为 `.negated`；定罪仅消费 `finalHolisticFinding`。"
     scopeNote := "仅适用于假药罪、劣药罪与妨害药品管理罪的主观故意认定（不直接套用至食品解释或医保骗保倒卖药品第13条）。"
     externalFacts := ["行为人从业经历、认知能力、反证查证情况及全案主客观综合认定。"] },
   fun e =>
     let basis :=
       e.abnormalDrugPrice || e.unlicensedSupplierNoProof ||
         e.evadedOrResistedInspection || e.concealedOrDestroyedDrugsOrRecords ||
         e.priorDrugPenaltySameAct || e.otherSufficientIntentBasis
     let blocked := e.noIntentEvidenceVerified == .established
     let usable : FactStatus :=
       if !basis then .negated
       else
         match e.noIntentEvidenceVerified with
         | .established => .negated
         | .negated => .established
         | .undetermined => .undetermined
     ⟨basis, blocked, usable, e.finalHolisticFinding⟩⟩

/-- 第144条有毒、有害食品罪案件输入（明确区分直接掺入者与明知销售者，消费三层隔离后的 `finalHolisticFinding`）。 -/
@[legal_model] structure Art144Case where
  /-- 是否在生产、销售的食品中掺入有毒、有害非食品原料，或者销售掺有该类原料的食品。 -/
  hasToxicFoodConduct : Bool
  /-- 所涉非食品原料属于食品解释第9条之类别（无原料时为 `none`）。 -/
  substanceClass : Option ToxicNonFoodSubstanceClass
  /-- 主观明知/故意三层评估输入（销售环节必须经由 `foodKnowingThreeLayerModel` 提取 `finalHolisticFinding`）。 -/
  knowingEvidence : FoodKnowingEvidence
  /-- 生产、销售金额（单位：分）。 -/
  amountFen : Nat
  /-- 食品解释第7条（二）至（五）项 10万–<20万 加重情形。 -/
  midBandAggravators : FoodMidBandAggravators
  /-- 食品解释第7条（六）项：有毒、有害的非食品原料毒害性强或者含量高。 -/
  highToxicityOrConcentration : Bool
  /-- 食品解释第7条（七）项：其他情节严重的情形。 -/
  otherSeriousCircumstance : Bool
  /-- 人身危害与食物中毒人数事实。 -/
  harm : FoodHarmFacts
  deriving DecidableEq, Repr, Inhabited

/-- 第144条生产、销售有毒、有害食品罪三档归类模型（行为犯；三档直接联动第141条死刑档；严格消费三层隔离中的 `finalHolisticFinding`）。 -/
@[legal_model] def art144ClassificationModel : LegalModel (Art144Case → Option Art144Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 144 "1"
       "在生产、销售的食品中掺入有毒、有害的非食品原料的，或者销售明知掺有有毒、有害的非食品原料的食品的，处五年以下有期徒刑，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处五年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，依照本法第一百四十一条的规定处罚。"
     methods := [.literal, .systematic]
     conclusion := "第144条为行为犯，只要掺入或明知销售掺有第9条有毒有害非食品原料的食品，无须危险或金额门槛即入基本档（5年以下+罚金）；二档（5–10年）涵盖第6条严重危害与第7条情节；三档涵盖致人死亡、第8条50万元以上金额及第4条第2–6项，并直接联动第141条最高死刑档。明知仅消费三层隔离的最终综合认定 `finalHolisticFinding`。"
     scopeNote := "仅核第144条成罪与分档；上游专供他人生产食品之禁用原料非法经营另见食品解释第16、18条。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 6, "1"⟩,
         "生产、销售有毒、有害食品，具有本解释第二条规定情形之一的，应当认定为刑法第一百四十四条规定的“对人体健康造成严重危害”。"⟩,
         .authoritativeInterpretation, "食品解释第6条将第2条严重健康危害标准引入第144条。"⟩,
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 8, "1"⟩,
         "生产、销售有毒、有害食品，生产、销售金额五十万元以上，或者具有本解释第四条第二项至第六项规定的情形之一的，应当认定为刑法第一百四十四条规定的“其他特别严重情节”。"⟩,
         .authoritativeInterpretation, "食品解释第8条明确50万元以上金额直接触发第144条三档（联动第141条），与第143条无纯金额三档形成鲜明不对称。"⟩]
     externalFacts := ["非食品原料毒害性检验、销售者主观明知综合认定及伤亡因果关系。"] },
   fun c =>
     if !c.hasToxicFoodConduct || c.substanceClass.isNone then
       some .notConstituted
     else
       let know := foodKnowingThreeLayerModel.expected c.knowingEvidence
       match know.finalHolisticFinding with
       | .negated => some .notConstituted
       | .undetermined => none
       | .established =>
         if c.harm.causedDeath || c.amountFen ≥ 50_000_000 || foodEspSeriousItems2To6 c.harm then
           some .espSeriousLinkedArt141Tier
         else if foodSeriousHealthHarm c.harm ||
             (c.amountFen ≥ 20_000_000 && c.amountFen < 50_000_000) ||
             c.highToxicityOrConcentration ||
             c.otherSeriousCircumstance then
           some .seriousTier
         else if c.amountFen ≥ 10_000_000 && c.amountFen < 20_000_000 then
           match evalFoodMidBandAggravators c.midBandAggravators with
           | .determined true => some .seriousTier
           | .determined false => some .baseTier
           | .unknown _ => none
         else
           some .baseTier⟩

/-- 定理7（通用 `∀`）：第143条（具体危险犯）与第144条（行为犯 + 第141条死刑联动）的结构不对称——
第143条在“足以造成严重食物中毒或食源性疾病”被否定时无论金额多大均不入罪，而第144条在零金额、零伤亡下即入五年以下基本档，
且第144条三档法定刑与第141条三档死刑档完全一致。 -/
theorem art143_vs_art144_entry_gate_and_death_linkage
    (amt : Nat) (sub : ToxicNonFoodSubstanceClass) :
    let noMid : FoodMidBandAggravators := ⟨false, none, false, false, false, none⟩
    let noHarm : FoodHarmFacts := ⟨false, false, 0, 0, 0, 0, false, false⟩
    let estKnow : FoodKnowingEvidence := ⟨false, false, false, false, false, false, .negated, .established⟩
    art143ClassificationModel.expected ⟨true, .established, .negated, amt, noMid, false, noHarm⟩
      = some .notConstituted ∧
    art144ClassificationModel.expected ⟨true, some sub, estKnow, 0, noMid, false, false, noHarm⟩
      = some .baseTier ∧
    art144PenaltyBand .espSeriousLinkedArt141Tier = art141PenaltyBand .espSeriousTier ∧
    art144PenaltyBand .espSeriousLinkedArt141Tier =
      some ⟨120, false, false, .deathPenalty, .concurrentFineOrConfiscation⟩ := by
  dsimp [art143ClassificationModel, art144ClassificationModel, foodKnowingThreeLayerModel,
    foodEspSeriousItems2To6, foodSeriousHealthHarm, art144PenaltyBand, art141PenaltyBand]
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 定理8（通用 `∀` + 无隐瞒金额不入三档 + ±1 分与 ±1 中毒人数边界）：
第143条在无第4条人身实害时，对任意金额 `amt : Nat`（包括 50 万、200 万元以上）均绝不进入三档（`espSeriousTier`）；
同时证明 10万 / 20万元的 ±1 分边界以及 10人 / 30人严重食物中毒的 ±1 人数边界。 -/
theorem art143_tier_classification_and_no_money_tier3 (amt : Nat) :
    let noMid : FoodMidBandAggravators := ⟨false, none, false, false, false, none⟩
    let qtyMid : FoodMidBandAggravators := ⟨true, none, false, false, false, none⟩
    let noHarm : FoodHarmFacts := ⟨false, false, 0, 0, 0, 0, false, false⟩
    art143ClassificationModel.expected ⟨true, .established, .established, amt, noMid, false, noHarm⟩
      ≠ some .espSeriousTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 9_999_999, qtyMid, false, noHarm⟩
      = some .baseTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 10_000_000, qtyMid, false, noHarm⟩
      = some .seriousTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 19_999_999, noMid, false, noHarm⟩
      = some .baseTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 20_000_000, noMid, false, noHarm⟩
      = some .seriousTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 50_000_000, noMid, false, noHarm⟩
      = some .seriousTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 0, noMid, false, ⟨false, false, 0, 0, 0, 9, false, false⟩⟩
      = some .baseTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 0, noMid, false, ⟨false, false, 0, 0, 0, 10, false, false⟩⟩
      = some .seriousTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 0, noMid, false, ⟨false, false, 0, 0, 0, 29, false, false⟩⟩
      = some .seriousTier ∧
    art143ClassificationModel.expected ⟨true, .established, .established, 0, noMid, false, ⟨false, false, 0, 0, 0, 30, false, false⟩⟩
      = some .espSeriousTier := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  dsimp [art143ClassificationModel, foodEspSeriousConsequence, foodEspSeriousItems2To6,
    foodSeriousHealthHarm, evalFoodMidBandAggravators]
  by_cases h1 : amt ≥ 20_000_000
  · simp [h1]
  · by_cases h2 : amt ≥ 10_000_000
    · simp [h1, h2]
    · simp [h1, h2]

/-- 定理9（通用 `∀` + ±1 分边界）：第144条三档金额门槛完整刻画（10万 / 20万 / 50万元 ±1 分），
证明与第143条相反，第144条金额达到 50_000_000 分即直接进入联动第141条的三档，且无第9条原料类别时不构成本罪。 -/
theorem art144_tier_classification_and_toxic_substances (c : Art144Case)
    (sub : ToxicNonFoodSubstanceClass) :
    (c.substanceClass = none → art144ClassificationModel.expected c = some .notConstituted) ∧
    (let noMid : FoodMidBandAggravators := ⟨false, none, false, false, false, none⟩
     let schoolMid : FoodMidBandAggravators := ⟨false, none, false, true, false, none⟩
     let noHarm : FoodHarmFacts := ⟨false, false, 0, 0, 0, 0, false, false⟩
     let estKnow : FoodKnowingEvidence := ⟨false, false, false, false, false, false, .negated, .established⟩
     art144ClassificationModel.expected ⟨true, some sub, estKnow, 9_999_999, schoolMid, false, false, noHarm⟩ = some .baseTier ∧
     art144ClassificationModel.expected ⟨true, some sub, estKnow, 10_000_000, schoolMid, false, false, noHarm⟩ = some .seriousTier ∧
     art144ClassificationModel.expected ⟨true, some sub, estKnow, 19_999_999, noMid, false, false, noHarm⟩ = some .baseTier ∧
     art144ClassificationModel.expected ⟨true, some sub, estKnow, 20_000_000, noMid, false, false, noHarm⟩ = some .seriousTier ∧
     art144ClassificationModel.expected ⟨true, some sub, estKnow, 49_999_999, noMid, false, false, noHarm⟩ = some .seriousTier ∧
     art144ClassificationModel.expected ⟨true, some sub, estKnow, 50_000_000, noMid, false, false, noHarm⟩ = some .espSeriousLinkedArt141Tier) := by
  constructor
  · intro hNone
    simp [art144ClassificationModel, hNone]
  · cases sub <;> decide

/-- 定理10（通用 `∀` + 闰年/月末精确公历边界，拒绝 180/730 固定日数近似）：
食品解释第3/7条“六个月以上”与第25条“二年内”严格采用 `CnLaw.Kernel.TimePeriod`：
- 非法日期或时间倒置均保守返回 `.unknown`；
- `2023-03-01` 至 `2025-03-01` 跨越 2024 闰年共 731 天，仍精确属于“二年内”（反驳错误 730 天近似）；
- `2024-02-29` 加二年钳位至 `2026-02-28`（当天在二年内，次日 `2026-03-01` 超出二年）；
- `2023-08-31` 加六个月钳位至 `2024-02-29`（闰年 2 月末，共 182 天；前一日 `2024-02-28` 未满六个月，反驳错误 180 天近似）。 -/
theorem food_calendar_six_month_and_two_year_windows (d1 d2 : Ymd) :
    (d1.valid = false ∨ d2.valid = false →
      foodDurationAtLeastSixMonthsModel.expected d1 d2 = .unknown .invalidDate ∧
      foodWithinTwoYearsAdminPenaltyModel.expected d1 d2 = .unknown .invalidDate) ∧
    (d1.valid = true → d2.valid = true → d2.lt d1 = true →
      foodDurationAtLeastSixMonthsModel.expected d1 d2 = .unknown .chronologyViolation ∧
      foodWithinTwoYearsAdminPenaltyModel.expected d1 d2 = .unknown .chronologyViolation) ∧
    (let pLeap : Ymd := ⟨2023, 3, 1⟩
     let rLeapEnd : Ymd := ⟨2025, 3, 1⟩
     let rLeapAfter : Ymd := ⟨2025, 3, 2⟩
     rLeapEnd.toOrdinal - pLeap.toOrdinal = 731 ∧
     foodWithinTwoYearsAdminPenaltyModel.expected pLeap rLeapEnd = .determined true ∧
     foodWithinTwoYearsAdminPenaltyModel.expected pLeap rLeapAfter = .determined false ∧
     foodWithinTwoYearsAdminPenaltyModel.expected ⟨2024, 2, 29⟩ ⟨2026, 2, 28⟩ = .determined true ∧
     foodWithinTwoYearsAdminPenaltyModel.expected ⟨2024, 2, 29⟩ ⟨2026, 3, 1⟩ = .determined false ∧
     (⟨2024, 2, 28⟩ : Ymd).toOrdinal - (⟨2023, 8, 31⟩ : Ymd).toOrdinal = 181 ∧
     foodDurationAtLeastSixMonthsModel.expected ⟨2023, 8, 31⟩ ⟨2024, 2, 28⟩ = .determined false ∧
     foodDurationAtLeastSixMonthsModel.expected ⟨2023, 8, 31⟩ ⟨2024, 2, 29⟩ = .determined true) := by
  refine ⟨?_, ?_, by decide⟩
  · intro hInv
    rcases hInv with h1 | h2
    · simp [foodDurationAtLeastSixMonthsModel, foodWithinTwoYearsAdminPenaltyModel, h1]
    · simp [foodDurationAtLeastSixMonthsModel, foodWithinTwoYearsAdminPenaltyModel, h2]
  · intro hv1 hv2 hlt
    simp [foodDurationAtLeastSixMonthsModel, foodWithinTwoYearsAdminPenaltyModel, hv1, hv2, hlt]

/-- 定理11（审核强化规则：食品解释第10条“明知”三层隔离通用定理 + 反捷径反例）：
1. 反证经查证属实时阻断推定通道，但绝不强行覆写 `finalHolisticFinding`；
2. 固定 `finalHolisticFinding` 时，第144条归类结果对推定因子和反证通道的取值完全不变；
3. 反例见证：即便出现“明显低价且无购货凭证”且无反证，只要 `finalHolisticFinding = .undetermined`，
   第144条绝不自动定罪（返回 `none`），严格拒绝 `(presumption && !rebuttal)` 直接入罪的错误实现。 -/
theorem art144_knowing_three_layer_separation
    (e1 e2 : FoodKnowingEvidence) (c : Art144Case) :
    (e1.contraryEvidenceVerified = .established →
      (foodKnowingThreeLayerModel.expected e1).rebuttalBlocksPresumption = true ∧
      (foodKnowingThreeLayerModel.expected e1).presumptionChannelUsable = .negated ∧
      (foodKnowingThreeLayerModel.expected e1).finalHolisticFinding = e1.finalHolisticFinding) ∧
    (e1.finalHolisticFinding = e2.finalHolisticFinding →
      art144ClassificationModel.expected { c with knowingEvidence := e1 } =
        art144ClassificationModel.expected { c with knowingEvidence := e2 }) ∧
    (let abnormalUndetermined : FoodKnowingEvidence :=
       ⟨true, true, true, true, true, true, .negated, .undetermined⟩
     let abnormalUndetRebuttal : FoodKnowingEvidence :=
       ⟨true, false, false, false, false, false, .undetermined, .undetermined⟩
     let noBasis : FoodKnowingEvidence :=
       ⟨false, false, false, false, false, false, .undetermined, .undetermined⟩
     let noMid : FoodMidBandAggravators := ⟨false, none, false, false, false, none⟩
     let noHarm : FoodHarmFacts := ⟨false, false, 0, 0, 0, 0, false, false⟩
     (foodKnowingThreeLayerModel.expected abnormalUndetermined).presumptionBasisAvailable = true ∧
     (foodKnowingThreeLayerModel.expected abnormalUndetermined).presumptionChannelUsable = .established ∧
     (foodKnowingThreeLayerModel.expected abnormalUndetRebuttal).presumptionChannelUsable = .undetermined ∧
     (foodKnowingThreeLayerModel.expected noBasis).presumptionChannelUsable = .negated ∧
     art144ClassificationModel.expected ⟨true, some .ministryPublishedListBanned, abnormalUndetermined, 50_000_000, noMid, false, false, noHarm⟩
       = none) := by
  refine ⟨?_, ?_, by decide⟩
  · intro hReb
    simp [foodKnowingThreeLayerModel, hReb]
  · intro hEq
    simp [art144ClassificationModel, foodKnowingThreeLayerModel, hEq]

/-- 定理12（审核强化规则：药品解释第10条“主观故意”三层隔离通用定理 + 反捷径反例）：
1. 存在无故意反证时阻断推定通道，但保留 `finalHolisticFinding` 不被强行改写为 `.negated`；
2. 反例见证：全部 6 项异常信号同时触发且无反证时，若 `finalHolisticFinding = .undetermined`，
   输入第141条假药罪模型仍保持 `none`（绝不自动定罪）。 -/
theorem drug_intent_three_layer_separation (e : DrugIntentEvidence) :
    (e.noIntentEvidenceVerified = .established →
      (drugIntentThreeLayerModel.expected e).rebuttalBlocksPresumption = true ∧
      (drugIntentThreeLayerModel.expected e).presumptionChannelUsable = .negated ∧
      (drugIntentThreeLayerModel.expected e).finalHolisticFinding = e.finalHolisticFinding) ∧
    (let abnormalUndet : DrugIntentEvidence :=
       ⟨true, true, true, true, true, true, .negated, .undetermined⟩
     let abnormalUndetRebuttal : DrugIntentEvidence :=
       ⟨true, false, false, false, false, false, .undetermined, .undetermined⟩
     let noBasis : DrugIntentEvidence :=
       ⟨false, false, false, false, false, false, .undetermined, .undetermined⟩
     let noAgg : DrugAggravatingFactors := ⟨false, false, false, false, false, false⟩
     let noHarm : DrugHarmFacts := ⟨false, false, 0, 0, 0, false, false, false⟩
     let noSafe : DrugSafeHarborFacts := ⟨false, false, false, false⟩
     (drugIntentThreeLayerModel.expected abnormalUndet).presumptionChannelUsable = .established ∧
     (drugIntentThreeLayerModel.expected abnormalUndetRebuttal).presumptionChannelUsable = .undetermined ∧
     (drugIntentThreeLayerModel.expected noBasis).presumptionChannelUsable = .negated ∧
     art141ClassificationModel.expected
       ⟨true, (drugIntentThreeLayerModel.expected abnormalUndet).finalHolisticFinding,
        50_000_000, noAgg, noHarm, false, false, noSafe⟩ = none) := by
  refine ⟨?_, by decide⟩
  · intro hReb
    simp [drugIntentThreeLayerModel, hReb]

/-! ## 四、第149条伪劣产品兜底与竞合、罚金二倍底线零值坍塌与互斥金额核算 -/

/-- 第140条生产、销售伪劣产品罪四档（5万 / 20万 / 50万 / 200万元）。 -/
@[legal_model, legal_non_action] inductive Art140Tier where
  | notConstituted
  | band50kTo200k
  | band200kTo500k
  | band500kTo2M
  | band2MPlus
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "销售金额未达五万元之否定状态"] Art140Tier.notConstituted

@[legal_model] def art140TiersModel : LegalModel (List Art140Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 140 "1"
       "生产者、销售者在产品中掺杂、掺假，以假充真，以次充好或者以不合格产品冒充合格产品，销售金额五万元以上不满二十万元的，处二年以下有期徒刑或者拘役，并处或者单处销售金额百分之五十以上二倍以下罚金；销售金额二十万元以上不满五十万元的，处二年以上七年以下有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额五十万元以上不满二百万元的，处七年以上有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额二百万元以上的，处十五年有期徒刑或者无期徒刑，并处销售金额百分之五十以上二倍以下罚金或者没收财产。"
     methods := [.literal]
     conclusion := "刑法第140条按销售金额设置 5万–<20万、20万–<50万、50万–<200万、200万以上四档。"
     scopeNote := "仅作第140条四档结构列举映射。" },
   [.band50kTo200k, .band200kTo500k, .band500kTo2M, .band2MPlus]⟩

@[legal_model] def art140TiersMapping : LegalModel.EnumerationMapping art140TiersModel :=
  { entries :=
      [ ("五万元以上不满二十万元", [.band50kTo200k])
      , ("二十万元以上不满五十万元", [.band200kTo500k])
      , ("五十万元以上不满二百万元", [.band500kTo2M])
      , ("销售金额二百万元以上", [.band2MPlus]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第140条各档法定刑结构（2年以下/拘役；2–7年；7–15年；15年/无期）。 -/
@[legal_model] def art140PenaltyBand : Art140Tier → Option PenaltyBand
  | .notConstituted => none
  | .band50kTo200k => some ⟨0, false, true, .fixedTerm 24, .concurrentOrSoleFine⟩
  | .band200kTo500k => some ⟨24, false, false, .fixedTerm 84, .mandatoryConcurrentFine⟩
  | .band500kTo2M => some ⟨84, false, false, .fixedTerm 180, .mandatoryConcurrentFine⟩
  | .band2MPlus => some ⟨180, false, false, .lifeImprisonment, .concurrentFineOrConfiscation⟩

/-- 第140条按销售金额（分）分档模型。 -/
@[legal_model] def art140ClassificationModel : LegalModel (Nat → Art140Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 140 "1"
       "生产者、销售者在产品中掺杂、掺假，以假充真，以次充好或者以不合格产品冒充合格产品，销售金额五万元以上不满二十万元的，处二年以下有期徒刑或者拘役，并处或者单处销售金额百分之五十以上二倍以下罚金；销售金额二十万元以上不满五十万元的，处二年以上七年以下有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额五十万元以上不满二百万元的，处七年以上有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额二百万元以上的，处十五年有期徒刑或者无期徒刑，并处销售金额百分之五十以上二倍以下罚金或者没收财产。"
     methods := [.literal]
     conclusion := "第140条以销售金额 5万 / 20万 / 50万 / 200 万元（闭下界、开上界）划分四档，并配置销售金额 50%–200% 的罚金区间。"
     scopeNote := "仅核第140条既遂销售金额分档，用于第149条兜底转入与竞合比较；未遂货值三倍折算（2001年伪劣商品司法解释）未纳入本模块。"
     externalFacts := ["产品是否伪劣及实际销售金额查明结果。"] },
   fun salesFen =>
     if salesFen ≥ 200_000_000 then .band2MPlus
     else if salesFen ≥ 50_000_000 then .band500kTo2M
     else if salesFen ≥ 20_000_000 then .band200kTo500k
     else if salesFen ≥ 5_000_000 then .band50kTo200k
     else .notConstituted⟩

/-- 第149条兜底与竞合裁决结果。 -/
@[legal_model, legal_non_action] inductive Art149Route where
  | neitherConstituted
  | specialSectionOnly
  | fallbackToArt140 (tier : Art140Tier)
  | concurrenceSpecialWins (tier140 : Art140Tier)
  | concurrenceArt140Wins (tier140 : Art140Tier)
  | concurrenceEqualSeverity (tier140 : Art140Tier)
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "两罪均未构成之否定状态"] Art149Route.neitherConstituted
attribute [legal_auxiliary "仅构成本节特别罪名而不构成第140条之状态"] Art149Route.specialSectionOnly
attribute [legal_auxiliary "竞合两罪法定刑等重之比较边界状态"] Art149Route.concurrenceEqualSeverity

@[legal_model] def art149RoutesModel : LegalModel (List Art149Route) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 149 "1"
       "生产、销售本节第一百四十一条至第一百四十八条所列产品，不构成各该条规定的犯罪，但是销售金额在五万元以上的，依照本节第一百四十条的规定定罪处罚。"
     methods := [.literal]
     conclusion := "刑法第149条第1、2款设置不构成特别罪名转第140条兜底，以及两罪同时构成时从一重处断两类路径。"
     scopeNote := "仅作第149条核心裁决路径列举映射。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 149 "2"
         "生产、销售本节第一百四十一条至第一百四十八条所列产品，构成各该条规定的犯罪，同时又构成本节第一百四十条规定之罪的，依照处罚较重的规定定罪处罚。",
         .relatedProvision, "第149条第2款规定竞合择一重罪规则。"⟩] },
   [.fallbackToArt140 .band50kTo200k, .concurrenceSpecialWins .band50kTo200k, .concurrenceArt140Wins .band50kTo200k]⟩

@[legal_model] def art149RoutesMapping : LegalModel.EnumerationMapping art149RoutesModel :=
  { entries :=
      [ ("依照本节第一百四十条的规定", [.fallbackToArt140 .band50kTo200k])
      , ("构成各该条规定的犯罪", [.concurrenceSpecialWins .band50kTo200k])
      , ("依照处罚较重的规定定罪处罚", [.concurrenceArt140Wins .band50kTo200k]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 刑法第149条（及食品解释第13条）：第141–148条不构成时五万元以上转第140条兜底；同时构成时择一重罪。 -/
@[legal_model] def art149FallbackAndConcurrenceModel :
    LegalModel (Option PenaltyBand → Nat → Art149Route) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 149 "1"
       "生产、销售本节第一百四十一条至第一百四十八条所列产品，不构成各该条规定的犯罪，但是销售金额在五万元以上的，依照本节第一百四十条的规定定罪处罚。"
     methods := [.literal, .systematic]
     conclusion := "当第141–148条特定罪名不构成（如劣药无严重危害、不符合安全标准食品缺乏具体危险）但销售金额≥500万分（5万元）时，依第149条第1款转入第140条定罪处罚；两罪同时构成时依第149条第2款逐档择一重罪（例如销售金额≥50万元时第140条7–15年重于第143条二档3–7年及第142条之一二档3–7年）。"
     scopeNote := "仅比较特定条文法定刑档与第140条销售金额档；不替代司法机关对其他竞合罪名（如非法经营、诈骗）的全面排查。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 149 "2"
         "生产、销售本节第一百四十一条至第一百四十八条所列产品，构成各该条规定的犯罪，同时又构成本节第一百四十条规定之罪的，依照处罚较重的规定定罪处罚。",
         .relatedProvision, "第149条第2款确立第141–148条与第140条竞合时的从一重处断原则。"⟩,
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 13, "2"⟩,
         "生产、销售不符合食品安全标准的食品，无证据证明足以造成严重食物中毒事故或者其他严重食源性疾病，不构成生产、销售不符合安全标准的食品罪，但构成生产、销售伪劣产品罪，妨害动植物防疫、检疫罪等其他犯罪的，依照该其他犯罪定罪处罚。"⟩,
         .authoritativeInterpretation, "食品解释第13条第2款在食品安全领域重申无具体危险时向第140条转轨的路径。"⟩]
     externalFacts := ["销售金额是否全部符合第140条伪劣产品构成要件。"] },
   fun specialBand? salesFen =>
     let t140 := art140ClassificationModel.expected salesFen
     match specialBand?, art140PenaltyBand t140 with
     | none, none => .neitherConstituted
     | some _, none => .specialSectionOnly
     | none, some _ => .fallbackToArt140 t140
     | some bSpec, some b140 =>
       match selectHeavierBand bSpec b140 with
       | .first => .concurrenceSpecialWins t140
       | .second => .concurrenceArt140Wins t140
       | .equalSeverity => .concurrenceEqualSeverity t140⟩

/-- 药品解释第15、17条与食品解释第21条的二倍罚金一般下限模型（单位：分；适用个人、共同犯罪合计与单位犯罪合计）。 -/
@[legal_model] def twoTimesAmountFineFloorModel : LegalModel (Nat → Nat) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
         "2022-03-06", 15, "1"⟩,
       "对于犯生产、销售、提供假药罪、生产、销售、提供劣药罪、妨害药品管理罪的，应当结合被告人的犯罪数额、违法所得，综合考虑被告人缴纳罚金的能力，依法判处罚金。罚金一般应当在生产、销售、提供的药品金额二倍以上；共同犯罪的，对各共同犯罪人合计判处的罚金一般应当在生产、销售、提供的药品金额二倍以上。"⟩
     methods := [.literal]
     conclusion := "危害药品、食品安全犯罪一般应当判处涉案金额二倍以上罚金（共同犯罪及单位犯罪为合计判处金额二倍以上）；然而在涉案金额为 0 分的纯行为犯/无偿未售情形下，`2 * 0 = 0`，该二倍倍比规则自身坍塌至 0 分而不提供任何正数罚金下限（须另赖刑法总则第52条及罚金司法解释一般底线）。"
     scopeNote := "仅建模司法解释“二倍以上”比例下限函数本身及其零值坍塌现象；被告人缴纳能力及总则最低罚金数额（如一千元）属外部叠加规则。"
     supporting := [
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 17, "2"⟩,
         "单位犯罪的，对被告单位及其直接负责的主管人员、其他直接责任人员合计判处的罚金一般应当在生产、销售、提供的药品金额二倍以上。"⟩,
         .authoritativeInterpretation, "药品解释第17条第2款将二倍罚金下限扩展至单位与责任人员合计罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 21, "1"⟩,
         "犯生产、销售不符合安全标准的食品罪，生产、销售有毒、有害食品罪，一般应当依法判处生产、销售金额二倍以上的罚金。\n共同犯罪的，对各共同犯罪人合计判处的罚金一般应当在生产、销售金额的二倍以上。"⟩,
         .authoritativeInterpretation, "食品解释第21条对第143、144条规定相同的二倍罚金下限及共同犯罪合计规则。"⟩]
     externalFacts := ["被告人缴纳罚金能力及是否存在例外不适用“一般应当”的情形。"] },
   fun amountFen => 2 * amountFen⟩

/-- 第140条 50%–200% 罚金区间（整数精确计算：下限向上取整 `(salesFen + 1) / 2`，上限 `2 * salesFen`；
与整数交叉乘法条件 `salesFen ≤ 2 * fineFen ∧ fineFen ≤ 2 * salesFen` 精确充要等价）。 -/
@[legal_model] def art140FineBounds (salesFen : Nat) : Nat × Nat :=
  ((salesFen + 1) / 2, 2 * salesFen)

@[legal_model] def art140FineBoundsModel : LegalModel (Nat → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 140 "1"
       "生产者、销售者在产品中掺杂、掺假，以假充真，以次充好或者以不合格产品冒充合格产品，销售金额五万元以上不满二十万元的，处二年以下有期徒刑或者拘役，并处或者单处销售金额百分之五十以上二倍以下罚金；销售金额二十万元以上不满五十万元的，处二年以上七年以下有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额五十万元以上不满二百万元的，处七年以上有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额二百万元以上的，处十五年有期徒刑或者无期徒刑，并处销售金额百分之五十以上二倍以下罚金或者没收财产。"
     methods := [.literal]
     conclusion := "第140条四档统一配置销售金额百分之五十以上二倍以下罚金区间，在整数分域下最小合法整数罚金下限为 `(salesFen + 1) / 2`、最大合法整数罚金上限为 `2 * salesFen`，与交叉乘法 `salesFen ≤ 2 * fineFen ∧ fineFen ≤ 2 * salesFen` 精确充要等价。"
     scopeNote := "仅建模第140条选择罚金后的精确倍比边界计算，不包含第四档并处没收财产的择一裁量，也不主张个案取整方式。"
     externalFacts := ["查明的实际销售金额。"] },
   art140FineBounds⟩

/-- 审核强化规则（互斥核算防重复计价）：药品解释第20条金额互斥分项结构。
- `soldReceivedExclReceivableFen`：已销售且已实际收取的违法收入（不含应收未收、不含未售货值）；
- `soldReceivableExclReceivedFen`：已销售但尚未收取的可得违法收入（不含已收、不含未售货值）；
- `unsoldProducedOrProvidedValueExclSoldFen`：未售出但已生产或无偿提供药品的货值金额（严格排除已计入销售的同一批药品）。 -/
@[legal_model] structure DrugAmountBreakdown where
  soldReceivedExclReceivableFen : Nat
  soldReceivableExclReceivedFen : Nat
  unsoldProducedOrProvidedValueExclSoldFen : Nat
  deriving DecidableEq, Repr, Inhabited

/-- 药品解释第20条：分项互斥求和函数（销售金额 = 已收 + 可得；总涉案金额 = 销售金额 + 排除已售部分的未售生产/提供货值）。 -/
@[legal_model] def drugAmountAccountingModel : LegalModel (DrugAmountBreakdown → Nat × Nat) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
         "2022-03-06", 20, "1"⟩,
       "对于生产、提供药品的金额，以药品的货值金额计算；销售药品的金额，以所得和可得的全部违法收入计算。"⟩
     methods := [.literal]
     conclusion := "药品解释第20条区分生产/提供货值金额与销售所得/可得全部违法收入；以显式互斥字段（已收不含应收、应收不含已收、未售生产/提供货值不含已售）建模，在结构上杜绝同一批既生产又销售的药品被双重计入总额。"
     scopeNote := "返回二元组 `(销售金额, 总涉案金额)`；具体货值定价标准（标价、同类合格品市场中间价或价格认定）由外部核定。"
     externalFacts := ["各批次药品已售/未售物理边界及价格认定结论。"] },
   fun b =>
     let salesTotal := b.soldReceivedExclReceivableFen + b.soldReceivableExclReceivedFen
     let grandTotal := salesTotal + b.unsoldProducedOrProvidedValueExclSoldFen
     (salesTotal, grandTotal)⟩

/-- 食品生产、销售金额互斥分项结构（已售金额与未售货值严格互斥，防双重计价）。 -/
@[legal_model] structure FoodAmountBreakdown where
  soldAmountExclUnsoldFen : Nat
  unsoldValueExclSoldFen : Nat
  deriving DecidableEq, Repr, Inhabited

@[legal_model] def foodNetTotalAmountFen (b : FoodAmountBreakdown) : Nat :=
  b.soldAmountExclUnsoldFen + b.unsoldValueExclSoldFen

@[legal_model] def foodAmountAccountingModel : LegalModel (FoodAmountBreakdown → Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
         "2022-01-01", 21, "1"⟩,
       "犯生产、销售不符合安全标准的食品罪，生产、销售有毒、有害食品罪，一般应当依法判处生产、销售金额二倍以上的罚金。\n共同犯罪的，对各共同犯罪人合计判处的罚金一般应当在生产、销售金额的二倍以上。"⟩
     methods := [.literal, .systematic]
     conclusion := "食品“生产、销售金额”以已售金额（不含未售）与未售货值（不含已售）两项互斥字段求和，从类型结构上防止同一批食品既按已售计算又按未售货值重复计入。"
     scopeNote := "适用于食品解释第3、7、8、21条涉及的“生产、销售金额”核算。"
     externalFacts := ["已售与未售批次物理划分及货值定价结论。"] },
   foodNetTotalAmountFen⟩

/-- 定理13（通用 `∀` + ±1 分边界 + 竞合反超见证）：第149条兜底与竞合完整刻画——
1. 特定罪名不构成时，销售金额 `4_999_999` 不入罪、`5_000_000` 转入第140条一档；
2. 销售金额达到 50 万元（`50_000_000`）时，第140条三档（7–15年）严格反超第143条二档（3–7年）与第142条之一二档（3–7年）；
3. 销售金额达到 200 万元（`200_000_000`）时，第140条四档（15年/无期）严格反超第141条二档（3–10年）与第144条二档（5–10年），
   但仍轻于第141条/第144条三档死刑档。 -/
theorem art149_fallback_and_concurrence_with_art140 (salesFen : Nat) :
    (salesFen < 5_000_000 →
      art149FallbackAndConcurrenceModel.expected none salesFen = .neitherConstituted) ∧
    (salesFen ≥ 5_000_000 →
      art149FallbackAndConcurrenceModel.expected none salesFen =
        .fallbackToArt140 (art140ClassificationModel.expected salesFen)) ∧
    art149FallbackAndConcurrenceModel.expected none 4_999_999 = .neitherConstituted ∧
    art149FallbackAndConcurrenceModel.expected none 5_000_000 = .fallbackToArt140 .band50kTo200k ∧
    art149FallbackAndConcurrenceModel.expected (art143PenaltyBand .seriousTier) 50_000_000 =
      .concurrenceArt140Wins .band500kTo2M ∧
    art149FallbackAndConcurrenceModel.expected (art142_1PenaltyBand .seriousTier) 50_000_000 =
      .concurrenceArt140Wins .band500kTo2M ∧
    art149FallbackAndConcurrenceModel.expected (art141PenaltyBand .seriousTier) 200_000_000 =
      .concurrenceArt140Wins .band2MPlus ∧
    art149FallbackAndConcurrenceModel.expected (art144PenaltyBand .seriousTier) 200_000_000 =
      .concurrenceArt140Wins .band2MPlus ∧
    art149FallbackAndConcurrenceModel.expected (art141PenaltyBand .espSeriousTier) 200_000_000 =
      .concurrenceSpecialWins .band2MPlus ∧
    art149FallbackAndConcurrenceModel.expected (art144PenaltyBand .espSeriousLinkedArt141Tier) 200_000_000 =
      .concurrenceSpecialWins .band2MPlus := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro hLt
    have h1 : ¬ salesFen ≥ 200_000_000 := by omega
    have h2 : ¬ salesFen ≥ 50_000_000 := by omega
    have h3 : ¬ salesFen ≥ 20_000_000 := by omega
    have h4 : ¬ salesFen ≥ 5_000_000 := by omega
    simp [art149FallbackAndConcurrenceModel, art140ClassificationModel, art140PenaltyBand, h1, h2, h3, h4]
  · intro hGe
    simp only [art149FallbackAndConcurrenceModel, art140ClassificationModel]
    by_cases h1 : salesFen ≥ 200_000_000
    · simp [h1, art140PenaltyBand]
    · by_cases h2 : salesFen ≥ 50_000_000
      · simp [h1, h2, art140PenaltyBand]
      · by_cases h3 : salesFen ≥ 20_000_000
        · simp [h1, h2, h3, art140PenaltyBand]
        · simp [h1, h2, h3, hGe, art140PenaltyBand]

/-- 定理14（通用 `∀` + 无隐瞒零金额坍塌 + 精确 50%–200% 整数充要边界 + 奇数销售金额回归）：
药品解释第15/17条与食品解释第21条的二倍罚金底线满足精确 `2 * amt`（`2 * amt - 1` 严格低于底线），
但在 `amt = 0` 时该倍比底线坍塌为 `0`；第140条 50%–200% 罚金区间在 0 分时坍塌为 `(0, 0)`，
对任意销售金额 `amt` 与候选罚金 `fineFen` 严格满足 `lo ≤ fineFen ∧ fineFen ≤ hi ↔ amt ≤ 2 * fineFen ∧ fineFen ≤ 2 * amt`；
在偶数门槛 5,000,000 分给 `(2_500_000, 10_000_000)`，在奇数 5,000,001 分给 `(2_500_001, 10_000_002)`（直接排斥旧向下整除 `2_500_000`）。 -/
theorem drug_and_food_fine_floor_and_zero_collapse (amt fineFen : Nat) :
    (fineFen ≥ twoTimesAmountFineFloorModel.expected amt ↔ fineFen ≥ 2 * amt) ∧
    (amt > 0 → 2 * amt - 1 < twoTimesAmountFineFloorModel.expected amt) ∧
    twoTimesAmountFineFloorModel.expected 0 = 0 ∧
    art140FineBoundsModel.expected 0 = (0, 0) ∧
    art140FineBoundsModel.expected 5_000_000 = (2_500_000, 10_000_000) ∧
    art140FineBoundsModel.expected 5_000_001 = (2_500_001, 10_000_002) ∧
    (art140FineBoundsModel.expected 5_000_001).1 ≠ 5_000_001 / 2 ∧
    ((art140FineBoundsModel.expected amt).1 ≤ fineFen ∧ fineFen ≤ (art140FineBoundsModel.expected amt).2 ↔
      amt ≤ 2 * fineFen ∧ fineFen ≤ 2 * amt) := by
  dsimp [twoTimesAmountFineFloorModel, art140FineBoundsModel, art140FineBounds]
  refine ⟨Iff.rfl, ?_, rfl, rfl, rfl, rfl, by decide, ?_⟩
  · intro hPos; omega
  · omega

/-- 定理15（审核强化规则：互斥核算单次计价等价定理 + 双重计价反例）：
1. 对任意互斥分项 `b : DrugAmountBreakdown` 与总账 `inclusiveTotalFen`，当且仅当总账等于三项互斥分量之和时，
   分项核算结果与总账精确等价，杜绝任何重复计价；
2. 食品互斥核算同理；
3. 反例见证：某批已生产货值 15 万的假药全部售出得款 15 万（未售货值为 0），若错误叠加“生产货值 15 万 + 销售 15 万 = 30 万”
   会虚增跨过 20 万二档门槛，而互斥核算严格给出 15 万（未达 20 万）。 -/
theorem monetary_mutual_exclusion_accounting_no_double_count
    (db : DrugAmountBreakdown) (fb : FoodAmountBreakdown)
    (inclusiveDrugTotal inclusiveFoodTotal : Nat) :
    ((drugAmountAccountingModel.expected db).2 = inclusiveDrugTotal ↔
      db.soldReceivedExclReceivableFen + db.soldReceivableExclReceivedFen +
        db.unsoldProducedOrProvidedValueExclSoldFen = inclusiveDrugTotal) ∧
    (foodNetTotalAmountFen fb = inclusiveFoodTotal ↔
      fb.soldAmountExclUnsoldFen + fb.unsoldValueExclSoldFen = inclusiveFoodTotal) ∧
    (let singleBatchSold : DrugAmountBreakdown := ⟨15_000_000, 0, 0⟩
     let naiveDoubleCounted : Nat := 15_000_000 + 15_000_000
     (drugAmountAccountingModel.expected singleBatchSold).1 = 15_000_000 ∧
     (drugAmountAccountingModel.expected singleBatchSold).2 = 15_000_000 ∧
     (drugAmountAccountingModel.expected singleBatchSold).2 < 20_000_000 ∧
     naiveDoubleCounted ≥ 20_000_000) := by
  refine ⟨Iff.rfl, Iff.rfl, by decide⟩

/-! ## 五、第336条非法行医罪与非法进行节育手术罪：2008/2016版别分流、三档量刑、死亡因果降档与竞合 -/

/-- 非法行医司法解释版别：2008 原版（法释〔2008〕5号，2008-05-09 施行）vs 2016 修正版（法释〔2016〕27号，2016-12-20 施行）。 -/
@[legal_model, legal_non_action] inductive IllegalMedicalEdition where
  | edition2008
  | edition2016
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "法释〔2008〕5号历史版别索引"] IllegalMedicalEdition.edition2008
attribute [legal_auxiliary "法释〔2016〕27号现行修正版别索引"] IllegalMedicalEdition.edition2016

/-- 2016 修正版非法行医解释第1条列举的四类“未取得医生执业资格的人非法行医”主体情形。 -/
@[legal_model, legal_non_action] inductive UnqualifiedPracticeForm2016 where
  | noOrIllegalPhysicianCert
  | revokedPhysicianCertPeriod
  | noRuralDoctorCert
  | midwifeOutsideHomeDelivery
  deriving DecidableEq, Repr, Inhabited

/-- 2016 修正版非法行医解释第1条四项主体形态列举模型。 -/
@[legal_model] def unqualifiedPracticeForms2016Model : LegalModel (List UnqualifiedPracticeForm2016) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_27" "最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释",
         "2016-12-20", 1, "1"⟩,
       "具有下列情形之一的，应认定为刑法第三百三十六条第一款规定的“未取得医生执业资格的人非法行医”：\n（一）未取得或者以非法手段取得医师资格从事医疗活动的；\n（二）被依法吊销医师执业证书期间从事医疗活动的；\n（三）未取得乡村医生执业证书，从事乡村医疗活动的；\n（四）家庭接生员实施家庭接生以外的医疗行为的。"⟩
     methods := [.literal]
     conclusion := "2016 修正版第1条保留四项严格对应“未取得医生执业资格”的情形，已删除 2008 版原第1条第（二）项“个人未取得《医疗机构执业许可证》开办医疗机构的”。"
     scopeNote := "适用于 2016-12-20 施行后案件；2008 版与 2016 版差异另由 `art336UnqualifiedEditionModel` 显式对照。" },
   [.noOrIllegalPhysicianCert, .revokedPhysicianCertPeriod, .noRuralDoctorCert, .midwifeOutsideHomeDelivery]⟩

@[legal_model] def unqualifiedPracticeForms2016Mapping :
    LegalModel.EnumerationMapping unqualifiedPracticeForms2016Model :=
  { entries :=
      [ ("以非法手段取得医师资格", [.noOrIllegalPhysicianCert])
      , ("被依法吊销医师执业证书期间", [.revokedPhysicianCertPeriod])
      , ("未取得乡村医生执业证书", [.noRuralDoctorCert])
      , ("家庭接生员实施家庭接生以外", [.midwifeOutsideHomeDelivery]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 非法行医主体资格事实输入（区分四项个人执业资格缺失与 2008 版旧第二项“个人未取得《医疗机构执业许可证》开办医疗机构”）。 -/
@[legal_model] structure IllegalMedicalQualificationFacts where
  /-- （一）未取得或者以非法手段取得医师资格从事医疗活动。 -/
  noOrIllegalPhysicianCert : Bool
  /-- （2008原二项，2016已删除）个人未取得《医疗机构执业许可证》开办医疗机构（但行为人自身已取得医生执业资格）。 -/
  personalUnlicensedClinicOnly : Bool
  /-- （2016二项 / 2008三项）被依法吊销医师执业证书期间从事医疗活动。 -/
  revokedPhysicianCertPeriod : Bool
  /-- （2016三项 / 2008四项）未取得乡村医生执业证书从事乡村医疗活动。 -/
  noRuralDoctorCert : Bool
  /-- （2016四项 / 2008五项）家庭接生员实施家庭接生以外的医疗行为。 -/
  midwifeOutsideHomeDelivery : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 2008 版（法释〔2008〕5号）与 2016 修正版（法释〔2016〕27号）非法行医主体资格版别分流模型。 -/
@[legal_model] def art336UnqualifiedEditionModel :
    LegalModel (IllegalMedicalEdition → IllegalMedicalQualificationFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_27" "最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释",
         "2016-12-20", 1, "1"⟩,
       "具有下列情形之一的，应认定为刑法第三百三十六条第一款规定的“未取得医生执业资格的人非法行医”：\n（一）未取得或者以非法手段取得医师资格从事医疗活动的；\n（二）被依法吊销医师执业证书期间从事医疗活动的；\n（三）未取得乡村医生执业证书，从事乡村医疗活动的；\n（四）家庭接生员实施家庭接生以外的医疗行为的。"⟩
     methods := [.literal, .historical]
     conclusion := "在 2008 版下，个人未取得《医疗机构执业许可证》开办医疗机构本身落入第1条第（二）项；2016-12-20 起施行的法释〔2016〕27号明确“删除《解释》第一条第二项”，此后仅凭缺少机构执业许可证而不缺医生执业资格不再构成第336条第1款主体。"
     scopeNote := "显式按 `IllegalMedicalEdition` 区分两版语义，避免用 2016 版口径误判 2008–2016 历史文本或用旧项误判现行法。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_27_decision" "最高人民法院关于修改《关于审理非法行医刑事案件具体应用法律若干问题的解释》的决定",
           "2016-12-20", 1, "一"⟩,
         "一、删除《解释》第一条第二项。"⟩,
         .authoritativeInterpretation, "法释〔2016〕27号修改决定第一项明确删除法释〔2008〕5号原第一条第二项。"⟩,
       ⟨⟨⟨.pending "fashi_2008_5" "最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释",
           "2008-05-09", 1, "1.2"⟩,
         "（二）个人未取得《医疗机构执业许可证》开办医疗机构的；"⟩,
         .historicalText, "法释〔2008〕5号原第1条第（二）项（已于2016-12-20删除）。"⟩]
     externalFacts := ["行为发生时间对应适用版别（含从旧兼从轻跨时适用原则）及执业资格证照真实性。"] },
   fun ed f =>
     let retained4 :=
       f.noOrIllegalPhysicianCert || f.revokedPhysicianCertPeriod ||
         f.noRuralDoctorCert || f.midwifeOutsideHomeDelivery
     match ed with
     | .edition2008 => retained4 || f.personalUnlicensedClinicOnly
     | .edition2016 => retained4⟩

/-- 第336条非法行医罪 / 非法进行节育手术罪量刑档次。 -/
@[legal_model, legal_non_action] inductive Art336Tier where
  | notConstituted
  | seriousCircumstanceTier
  | seriousHealthDamageTier
  | causedDeathTier
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "未构成第336条之否定状态"] Art336Tier.notConstituted

@[legal_model] def art336TiersModel : LegalModel (List Art336Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 336 "1"
       "未取得医生执业资格的人非法行医，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；严重损害就诊人身体健康的，处三年以上十年以下有期徒刑，并处罚金；造成就诊人死亡的，处十年以上有期徒刑，并处罚金。"
     methods := [.literal]
     conclusion := "刑法第336条第1款设置情节严重、严重损害就诊人身体健康、造成就诊人死亡三档。"
     scopeNote := "仅作第336条三档结构列举映射。" },
   [.seriousCircumstanceTier, .seriousHealthDamageTier, .causedDeathTier]⟩

@[legal_model] def art336TiersMapping : LegalModel.EnumerationMapping art336TiersModel :=
  { entries :=
      [ ("情节严重", [.seriousCircumstanceTier])
      , ("严重损害就诊人身体健康", [.seriousHealthDamageTier])
      , ("造成就诊人死亡", [.causedDeathTier]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第336条各档法定刑结构（一档：3年以下/拘役/管制+并处或单处罚金；二档：3–10年+罚金；三档：10年以上有期徒刑+罚金，依第45条上限15年=180月，无无期/死刑）。 -/
@[legal_model] def art336PenaltyBand : Art336Tier → Option PenaltyBand
  | .notConstituted => none
  | .seriousCircumstanceTier => some ⟨0, true, true, .fixedTerm 36, .concurrentOrSoleFine⟩
  | .seriousHealthDamageTier => some ⟨36, false, false, .fixedTerm 120, .mandatoryConcurrentFine⟩
  | .causedDeathTier => some ⟨120, false, false, .fixedTerm 180, .mandatoryConcurrentFine⟩

/-- 第336条第1款非法行医罪案件输入（2016 现行修正版）。 -/
@[legal_model] structure Art336P1Case where
  /-- 所适用解释版别（现行案件为 `.edition2016`）。 -/
  edition : IllegalMedicalEdition
  /-- 主体未取得医生执业资格事实。 -/
  qualification : IllegalMedicalQualificationFacts
  /-- 是否造成就诊人死亡。 -/
  patientDied : Bool
  /-- 第4条因果关系认定：非法行医行为系造成就诊人死亡的直接、主要原因（三值，仅当 `patientDied = true` 时生效）。 -/
  deathDirectPrimaryCause : FactStatus
  /-- 第4条第2款：非法行医并非死亡直接、主要原因时，司法机关根据案件情况是否认定为“情节严重”。 -/
  nonDirectDeathFoundSerious : Bool
  /-- 第3条（一）：造成中度以上残疾、器官组织损伤导致严重功能障碍的就诊人数。 -/
  moderatePlusDisabilityCount : Nat
  /-- 第2条（一）/ 第3条（二）：造成轻度残疾、器官组织损伤导致一般功能障碍的就诊人数（≥1入一档，≥3入二档）。 -/
  mildDisabilityCount : Nat
  /-- 第2条（二）：造成甲类传染病传播、流行或者有传播、流行危险。 -/
  classAInfectiousSpreadOrRisk : Bool
  /-- 第2条（三）：使用假药、劣药或不符合国家规定标准的卫生材料、医疗器械，足以严重危害人体健康。 -/
  usedFakeOrBadDrugDeviceEndangering : Bool
  /-- 第2条（四）：此前因非法行医被卫生行政部门行政处罚的次数（≥2 次后再次非法行医即入“情节严重”，原文无期间限制）。 -/
  priorHealthAdminPenaltyCount : Nat
  /-- 第2条（五）：其他情节严重的情形。 -/
  otherSeriousCircumstance : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 刑法第336条第1款非法行医罪分档模型（完整覆盖解释第1、2、3、4条，含第4条第2款死亡非直接/主要原因降档规则）。 -/
@[legal_model] def art336P1ClassificationModel : LegalModel (Art336P1Case → Option Art336Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 336 "1"
       "未取得医生执业资格的人非法行医，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；严重损害就诊人身体健康的，处三年以上十年以下有期徒刑，并处罚金；造成就诊人死亡的，处十年以上有期徒刑，并处罚金。"
     methods := [.literal, .systematic]
     conclusion := "第336条第1款以“未取得医生执业资格的人非法行医”为前提，三档依次为“情节严重”（解释第2条：1人轻度残疾、甲类传染病、假劣药械危险、被卫生行政部门行政处罚两次后再犯、其他）、“严重损害就诊人身体健康”（解释第3条：1人中度以上残疾或3人以上轻度残疾）与“造成就诊人死亡”（解释第4条第1款：须系死亡直接、主要原因；第4条第2款：非直接、主要原因不入三档，可根据案件情况认定为“情节严重”）。"
     scopeNote := "第4条因果关系为 `.undetermined` 且发生就诊人死亡时返回 none，防止未查明因果关系即直接判处十年以上重刑；第2条第（四）项原文对两次卫生行政处罚未设“二年内”期限限制。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_27" "最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释",
           "2016-12-20", 2, "1"⟩,
         "具有下列情形之一的，应认定为刑法第三百三十六条第一款规定的“情节严重”：\n（一）造成就诊人轻度残疾、器官组织损伤导致一般功能障碍的；\n（二）造成甲类传染病传播、流行或者有传播、流行危险的；\n（三）使用假药、劣药或不符合国家规定标准的卫生材料、医疗器械，足以严重危害人体健康的；\n（四）非法行医被卫生行政部门行政处罚两次以后，再次非法行医的；\n（五）其他情节严重的情形。"⟩,
         .authoritativeInterpretation, "非法行医解释第2条列举五项“情节严重”标准（注意第4项无期间限制）。"⟩,
       ⟨⟨⟨.pending "fashi_2016_27" "最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释",
           "2016-12-20", 3, "1"⟩,
         "具有下列情形之一的，应认定为刑法第三百三十六条第一款规定的“严重损害就诊人身体健康”：\n（一）造成就诊人中度以上残疾、器官组织损伤导致严重功能障碍的；\n（二）造成三名以上就诊人轻度残疾、器官组织损伤导致一般功能障碍的。"⟩,
         .authoritativeInterpretation, "非法行医解释第3条以1人中度以上残疾或3人以上轻度残疾界定二档。"⟩,
       ⟨⟨⟨.pending "fashi_2016_27" "最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释",
           "2016-12-20", 4, "1"⟩,
         "非法行医行为系造成就诊人死亡的直接、主要原因的，应认定为刑法第三百三十六条第一款规定的“造成就诊人死亡”。\n非法行医行为并非造成就诊人死亡的直接、主要原因的，可不认定为刑法第三百三十六条第一款规定的“造成就诊人死亡”。但是，根据案件情况，可以认定为刑法第三百三十六条第一款规定的“情节严重”。"⟩,
         .authoritativeInterpretation, "非法行医解释第4条确立死亡因果关系的直接/主要原因门槛与非直接原因降档为“情节严重”的规则。"⟩]
     externalFacts := ["医疗事故分级标准下的伤残等级鉴定、死亡因果参与度法医学鉴定及诊疗/医疗美容活动认定。"] },
   fun c =>
     if !art336UnqualifiedEditionModel.expected c.edition c.qualification then
       some .notConstituted
     else
       let isTier2 :=
         c.moderatePlusDisabilityCount ≥ 1 || c.mildDisabilityCount ≥ 3
       let isTier1Base :=
         c.mildDisabilityCount ≥ 1 ||
         c.classAInfectiousSpreadOrRisk ||
         c.usedFakeOrBadDrugDeviceEndangering ||
         c.priorHealthAdminPenaltyCount ≥ 2 ||
         c.otherSeriousCircumstance
       if c.patientDied then
         match c.deathDirectPrimaryCause with
         | .established => some .causedDeathTier
         | .undetermined => none
         | .negated =>
           if isTier2 then some .seriousHealthDamageTier
           else if isTier1Base || c.nonDirectDeathFoundSerious then some .seriousCircumstanceTier
           else some .notConstituted
       else
         if isTier2 then some .seriousHealthDamageTier
         else if isTier1Base then some .seriousCircumstanceTier
         else some .notConstituted⟩

/-- 第336条第2款：擅自为他人进行的四类非法节育手术行为。 -/
@[legal_model, legal_non_action] inductive UnauthorizedFamilyPlanningSurgery where
  | tubalOrVasReversal
  | fakeContraceptionSurgery
  | pregnancyTerminationSurgery
  | iudRemoval
  deriving DecidableEq, Repr, Inhabited

/-- 第336条第2款四类非法节育手术列举模型。 -/
@[legal_model] def art336P2SurgeriesModel : LegalModel (List UnauthorizedFamilyPlanningSurgery) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 336 "2"
       "未取得医生执业资格的人擅自为他人进行节育复通手术、假节育手术、终止妊娠手术或者摘取宫内节育器，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；严重损害就诊人身体健康的，处三年以上十年以下有期徒刑，并处罚金；造成就诊人死亡的，处十年以上有期徒刑，并处罚金。"
     methods := [.literal]
     conclusion := "刑法第336条第2款封闭列举节育复通手术、假节育手术、终止妊娠手术、摘取宫内节育器四类行为，并配置与第1款相同的三档法定刑。"
     scopeNote := "第2款单独构成非法进行节育手术罪；其三档量刑阶梯与第336条第1款相同。" },
   [.tubalOrVasReversal, .fakeContraceptionSurgery, .pregnancyTerminationSurgery, .iudRemoval]⟩

@[legal_model] def art336P2SurgeriesMapping : LegalModel.EnumerationMapping art336P2SurgeriesModel :=
  { entries :=
      [ ("节育复通手术", [.tubalOrVasReversal])
      , ("假节育手术", [.fakeContraceptionSurgery])
      , ("终止妊娠手术", [.pregnancyTerminationSurgery])
      , ("摘取宫内节育器", [.iudRemoval]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第336条第2款分档判定输入。 -/
@[legal_model] structure Art336P2Case where
  unqualifiedActor : Bool
  surgery : Option UnauthorizedFamilyPlanningSurgery
  seriousCircumstance : Bool
  seriousHealthDamage : Bool
  causedDeath : Bool
  deriving DecidableEq, Repr, Inhabited

@[legal_model] def art336P2ClassificationModel : LegalModel (Art336P2Case → Art336Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 336 "2"
       "未取得医生执业资格的人擅自为他人进行节育复通手术、假节育手术、终止妊娠手术或者摘取宫内节育器，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；严重损害就诊人身体健康的，处三年以上十年以下有期徒刑，并处罚金；造成就诊人死亡的，处十年以上有期徒刑，并处罚金。"
     methods := [.literal]
     conclusion := "未取得医生执业资格的人擅自实施四类节育手术之一的，依造成死亡、严重损害健康、情节严重三档依次归类。"
     scopeNote := "仅建模第336条第2款三档结构；“情节严重”具体裁量未由法释〔2016〕27号单独针对第2款作出列举。"
     externalFacts := ["是否取得医生执业资格、具体手术类别及伤亡情节认定。"] },
   fun c =>
     if !c.unqualifiedActor || c.surgery.isNone then .notConstituted
     else if c.causedDeath then .causedDeathTier
     else if c.seriousHealthDamage then .seriousHealthDamageTier
     else if c.seriousCircumstance then .seriousCircumstanceTier
     else .notConstituted⟩

/-- 非法行医解释第5条：与生产、销售假药罪（第141条）、劣药罪（第142条）等竞合时择一重罪。 -/
@[legal_model] def art336ConcurrenceModel :
    LegalModel (Art336Tier → Option PenaltyBand → Option ConcurrenceWinner) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_27" "最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释",
         "2016-12-20", 5, "1"⟩,
       "实施非法行医犯罪，同时构成生产、销售假药罪，生产、销售劣药罪，诈骗罪等其他犯罪的，依照刑法处罚较重的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     conclusion := "非法行医罪与假药罪、劣药罪等竞合时逐档比较法定刑：第141条一档（拘役+并处罚金）重于第336条一档（含管制+并处或单处罚金）；第141条三档（无期/死刑）与第142条二档（无期）均重于第336条三档（最高15年有期徒刑）。"
     scopeNote := "仅比较法定刑档次轻重，不涵盖具体案情裁量。"
     externalFacts := ["同一非法行医行为是否同时满足假药罪、劣药罪或诈骗罪的构成要件。"] },
   fun t336 otherBand? =>
     match art336PenaltyBand t336, otherBand? with
     | some b336, some bOther => some (selectHeavierBand b336 bOther)
     | _, _ => none⟩

/-- 定理16（版别分流回归定理）：2008 版（法释〔2008〕5号）与 2016 修正版（法释〔2016〕27号）在
“个人仅未取得《医疗机构执业许可证》开办医疗机构（但自身有医生执业资格）”上严格相反（2008=true, 2016=false），
而在其余四项主体情形上两版完全一致。 -/
theorem art336_edition_split_2008_vs_2016 (f : IllegalMedicalQualificationFacts) :
    (f.personalUnlicensedClinicOnly = false →
      art336UnqualifiedEditionModel.expected .edition2008 f =
        art336UnqualifiedEditionModel.expected .edition2016 f) ∧
    (let licensedDoctorNoClinicPermit : IllegalMedicalQualificationFacts :=
       ⟨false, true, false, false, false⟩
     art336UnqualifiedEditionModel.expected .edition2008 licensedDoctorNoClinicPermit = true ∧
     art336UnqualifiedEditionModel.expected .edition2016 licensedDoctorNoClinicPermit = false) := by
  constructor
  · intro hNoClinic
    simp [art336UnqualifiedEditionModel, hNoClinic]
  · decide

/-- 定理17（通用 `∀` + ±1 伤残人数边界 + 死亡因果降档定理）：
1. 在 2016 版下，1人轻度残疾入一档、2人轻度残疾仍为一档、3人轻度残疾跃升二档（严重损害健康）；
2. 就诊人死亡且非法行医系直接、主要原因时入三档（10年以上）；
3. **死亡因果降档（第4条第2款）**：就诊人死亡但非法行医并非直接、主要原因（`deathDirectPrimaryCause = .negated`）时，
   绝不进入三档（`≠ some .causedDeathTier`），在无二档伤残时根据案件情况可归入一档“情节严重”（反驳忽略因果关系的错误实现）。 -/
theorem art336_p1_tier_classification_and_death_causation (c : Art336P1Case) :
    (c.patientDied = true → c.deathDirectPrimaryCause = .negated →
      art336P1ClassificationModel.expected c ≠ some .causedDeathTier) ∧
    (let q : IllegalMedicalQualificationFacts := ⟨true, false, false, false, false⟩
     art336P1ClassificationModel.expected ⟨.edition2016, q, false, .negated, false, 0, 0, false, false, 0, false⟩ = some .notConstituted ∧
     art336P1ClassificationModel.expected ⟨.edition2016, q, false, .negated, false, 0, 1, false, false, 0, false⟩ = some .seriousCircumstanceTier ∧
     art336P1ClassificationModel.expected ⟨.edition2016, q, false, .negated, false, 0, 2, false, false, 0, false⟩ = some .seriousCircumstanceTier ∧
     art336P1ClassificationModel.expected ⟨.edition2016, q, false, .negated, false, 0, 3, false, false, 0, false⟩ = some .seriousHealthDamageTier ∧
     art336P1ClassificationModel.expected ⟨.edition2016, q, false, .negated, false, 1, 0, false, false, 0, false⟩ = some .seriousHealthDamageTier ∧
     art336P1ClassificationModel.expected ⟨.edition2016, q, true, .established, false, 0, 0, false, false, 0, false⟩ = some .causedDeathTier ∧
     art336P1ClassificationModel.expected ⟨.edition2016, q, true, .negated, true, 0, 0, false, false, 0, false⟩ = some .seriousCircumstanceTier ∧
     art336P1ClassificationModel.expected ⟨.edition2016, q, true, .negated, false, 0, 0, false, false, 0, false⟩ = some .notConstituted) := by
  refine ⟨?_, by decide⟩
  intro hDied hNeg
  simp only [art336P1ClassificationModel, hDied, hNeg, ↓reduceIte]
  split
  · simp
  · split
    · simp
    · split <;> simp

/-- 定理18（无隐瞒跨解释不对称定理 + ±1 次数边界）：
非法行医解释第2条第（四）项“被卫生行政部门行政处罚两次以后，再次非法行医”以次数 `≥ 2` 为精确入罪边界（1次不构罪、2次即入一档），
且原文对前两次行政处罚未设定任何“二年内”公历期间失效窗口——与食品解释第3/7/25条严格受 2 公历年窗口约束形成明文结构不对称
（例如相隔 5 年的前科行政处罚在食品解释下不再落入二年内，但在非法行医解释第2条第4项下仍满足两次行政处罚条件）。 -/
theorem art336_repeat_admin_penalty_no_time_window_asymmetry (priorCount : Nat) :
    let q : IllegalMedicalQualificationFacts := ⟨true, false, false, false, false⟩
    (art336P1ClassificationModel.expected
       ⟨.edition2016, q, false, .negated, false, 0, 0, false, false, priorCount, false⟩ =
       some .seriousCircumstanceTier ↔ priorCount ≥ 2) ∧
    art336P1ClassificationModel.expected
      ⟨.edition2016, q, false, .negated, false, 0, 0, false, false, 1, false⟩ = some .notConstituted ∧
    art336P1ClassificationModel.expected
      ⟨.edition2016, q, false, .negated, false, 0, 0, false, false, 2, false⟩ = some .seriousCircumstanceTier ∧
    foodWithinTwoYearsAdminPenaltyModel.expected ⟨2020, 1, 1⟩ ⟨2025, 1, 2⟩ = .determined false := by
  refine ⟨?_, by decide, by decide, by decide⟩
  simp [art336P1ClassificationModel, art336UnqualifiedEditionModel]

/-- 定理19（通用 `∀` + 竞合择一重罪表）：第336条第2款四类非法节育手术的分档完整性，
以及非法行医解释第5条与第141/142条竞合时的逐档胜出关系（第141条一档胜第336条一档；第141条二档与第336条二档法定刑完全等重；
第141条三档与第142条二档严格重于第336条三档）。 -/
theorem art336_p2_family_planning_surgery_and_concurrence
    (s : UnauthorizedFamilyPlanningSurgery) :
    art336P2ClassificationModel.expected ⟨true, some s, true, false, false⟩ = .seriousCircumstanceTier ∧
    art336P2ClassificationModel.expected ⟨true, some s, true, true, false⟩ = .seriousHealthDamageTier ∧
    art336P2ClassificationModel.expected ⟨true, some s, true, true, true⟩ = .causedDeathTier ∧
    art336P2ClassificationModel.expected ⟨false, some s, true, true, true⟩ = .notConstituted ∧
    art336ConcurrenceModel.expected .seriousCircumstanceTier (art141PenaltyBand .baseTier) = some .second ∧
    art336ConcurrenceModel.expected .seriousHealthDamageTier (art141PenaltyBand .seriousTier) = some .equalSeverity ∧
    art336ConcurrenceModel.expected .causedDeathTier (art141PenaltyBand .espSeriousTier) = some .second ∧
    art336ConcurrenceModel.expected .causedDeathTier (art142PenaltyBand .espSeriousConsequenceTier) = some .second ∧
    art336ConcurrenceModel.expected .causedDeathTier (art142_1PenaltyBand .seriousTier) = some .first := by
  cases s <;> decide

/-! ## 六、第150条单位犯罪双罚与 1:1 门槛不变性、跨条文法定制高点比较与三值保守闭环 -/

/-- 本模块涵盖的七项核心罪名标识（用于第150条单位犯罪范围与法定最高刑全局比较）。 -/
@[legal_model, legal_non_action] inductive FoodDrugOrMedicalOffence where
  | art140FakeSubstandardProduct
  | art141CounterfeitDrug
  | art142SubstandardDrug
  | art142_1DrugAdminOffence
  | art143UnsafeFood
  | art144ToxicHarmfulFood
  | art336IllegalMedicalPractice
  deriving DecidableEq, Repr, Inhabited

@[legal_model] def foodDrugOrMedicalOffencesModel : LegalModel (List FoodDrugOrMedicalOffence) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 150 "1"
       "单位犯本节第一百四十条至第一百四十八条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照各该条的规定处罚。"
     methods := [.literal, .systematic]
     conclusion := "列举本专题横向比较的七项核心罪名（第三章第一节第140、141、142、142条之一、143、144条与第六章第五节第336条）。"
     scopeNote := "通过同法同版辅助法源绑定七项罪名的逐字表述。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 140 "1"
         "生产者、销售者在产品中掺杂、掺假，以假充真，以次充好或者以不合格产品冒充合格产品，销售金额五万元以上不满二十万元的，处二年以下有期徒刑或者拘役，并处或者单处销售金额百分之五十以上二倍以下罚金；销售金额二十万元以上不满五十万元的，处二年以上七年以下有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额五十万元以上不满二百万元的，处七年以上有期徒刑，并处销售金额百分之五十以上二倍以下罚金；销售金额二百万元以上的，处十五年有期徒刑或者无期徒刑，并处销售金额百分之五十以上二倍以下罚金或者没收财产。",
         .relatedProvision, "第140条伪劣产品罪原文。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 141 "1"
         "生产、销售假药的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。",
         .relatedProvision, "第141条假药罪原文。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 142 "1"
         "生产、销售劣药，对人体健康造成严重危害的，处三年以上十年以下有期徒刑，并处罚金；后果特别严重的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。",
         .relatedProvision, "第142条劣药罪原文。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 142 1) "1"
         "违反药品管理法规，有下列情形之一，足以严重危害人体健康的，处三年以下有期徒刑或者拘役，并处或者单处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金：\n（一）生产、销售国务院药品监督管理部门禁止使用的药品的；\n（二）未取得药品相关批准证明文件生产、进口药品或者明知是上述药品而销售的；\n（三）药品申请注册中提供虚假的证明、数据、资料、样品或者采取其他欺骗手段的；\n（四）编造生产、检验记录的。",
         .relatedProvision, "第142条之一妨害药品管理罪原文。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 143 "1"
         "生产、销售不符合食品安全标准的食品，足以造成严重食物中毒事故或者其他严重食源性疾病的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金；后果特别严重的，处七年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。",
         .relatedProvision, "第143条不符合安全标准的食品罪原文。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 144 "1"
         "在生产、销售的食品中掺入有毒、有害的非食品原料的，或者销售明知掺有有毒、有害的非食品原料的食品的，处五年以下有期徒刑，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处五年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，依照本法第一百四十一条的规定处罚。",
         .relatedProvision, "第144条有毒、有害食品罪原文。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 336 "1"
         "未取得医生执业资格的人非法行医，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；严重损害就诊人身体健康的，处三年以上十年以下有期徒刑，并处罚金；造成就诊人死亡的，处十年以上有期徒刑，并处罚金。",
         .relatedProvision, "第336条第1款非法行医罪原文。"⟩] },
   [.art140FakeSubstandardProduct, .art141CounterfeitDrug, .art142SubstandardDrug,
    .art142_1DrugAdminOffence, .art143UnsafeFood, .art144ToxicHarmfulFood,
    .art336IllegalMedicalPractice]⟩

@[legal_model] def foodDrugOrMedicalOffencesMapping :
    LegalModel.EnumerationMapping foodDrugOrMedicalOffencesModel :=
  { entries :=
      [ ("以假充真", [.art140FakeSubstandardProduct])
      , ("生产、销售假药", [.art141CounterfeitDrug])
      , ("生产、销售劣药", [.art142SubstandardDrug])
      , ("违反药品管理法规", [.art142_1DrugAdminOffence])
      , ("不符合食品安全标准的食品", [.art143UnsafeFood])
      , ("有毒、有害的非食品原料", [.art144ToxicHarmfulFood])
      , ("未取得医生执业资格", [.art336IllegalMedicalPractice]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 单位犯罪处罚结果结构（双罚制 vs 法定无单位犯罪主体资格）。 -/
@[legal_model] structure UnitCrimeLiability where
  /-- 法律是否明文规定该罪可由单位构成（刑法第30条 + 第150条）。 -/
  unitStatutorilyLiable : Bool
  /-- 对单位是否判处罚金。 -/
  unitFined : Bool
  /-- 对直接负责的主管人员和其他直接责任人员，是否严格适用与自然人犯罪 1:1 相同的定罪量刑标准。 -/
  officersSameNaturalThreshold : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 刑法第150条、药品解释第17条第1款、食品解释第23条：单位犯罪双罚与 1:1 自然人同标准不变性模型。
注意（no-hiding）：第150条仅覆盖第三章第一节第140条至第148条，不包含第六章第五节第336条非法行医罪。 -/
@[legal_model] def art150UnitCrimeModel :
    LegalModel (FoodDrugOrMedicalOffence → UnitCrimeLiability) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 150 "1"
       "单位犯本节第一百四十条至第一百四十八条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照各该条的规定处罚。"
     methods := [.literal, .systematic]
     conclusion := "第140、141、142、142条之一、143、144条均落入第150条“第一百四十条至第一百四十八条”范围，实行双罚制（对单位判处罚金，并对直接责任人员依照自然人犯罪 1:1 同定罪量刑标准处罚）；而第336条位于第六章第五节且无单位犯罪条款，依刑法第30条不成立单位犯罪。"
     scopeNote := "仅建模第150条法定范围及药品/食品解释第17/23条确立的 1:1 定罪量刑标准不变性；单位是否构成合法设立主体及个人盗用单位名义的实质穿透属外部事实。"
     supporting := [
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 17, "1"⟩,
         "单位犯生产、销售、提供假药罪、生产、销售、提供劣药罪、妨害药品管理罪的，对单位判处罚金，并对直接负责的主管人员和其他直接责任人员，依照本解释规定的自然人犯罪的定罪量刑标准处罚。"⟩,
         .authoritativeInterpretation, "药品解释第17条第1款明确第141、142、142条之一单位犯罪与自然人 1:1 同标准。"⟩,
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 23, "1"⟩,
         "单位实施本解释规定的犯罪的，对单位判处罚金，并对直接负责的主管人员和其他直接责任人员，依照本解释规定的定罪量刑标准处罚。"⟩,
         .authoritativeInterpretation, "食品解释第23条明确危害食品安全单位犯罪与自然人 1:1 同标准。"⟩]
     externalFacts := ["单位设立合法性、单位意志决策及责任人员分工认定。"] },
   fun off =>
     match off with
     | .art140FakeSubstandardProduct
     | .art141CounterfeitDrug
     | .art142SubstandardDrug
     | .art142_1DrugAdminOffence
     | .art143UnsafeFood
     | .art144ToxicHarmfulFood => ⟨true, true, true⟩
     | .art336IllegalMedicalPractice => ⟨false, false, false⟩⟩

/-- 各罪法定最高主刑映射（全七罪统一对照表）。 -/
@[legal_model] def offenceStatutoryMaxCustodial : FoodDrugOrMedicalOffence → MaxCustodialKind
  | .art140FakeSubstandardProduct => .lifeImprisonment
  | .art141CounterfeitDrug => .deathPenalty
  | .art142SubstandardDrug => .lifeImprisonment
  | .art142_1DrugAdminOffence => .fixedTerm 84
  | .art143UnsafeFood => .lifeImprisonment
  | .art144ToxicHarmfulFood => .deathPenalty
  | .art336IllegalMedicalPractice => .fixedTerm 180

/-- 各罪最高档法定刑带统一法源模型（绑定第140–144、336条最高档法定刑结构与 `offenceStatutoryMaxCustodial`）。 -/
@[legal_model] def offenceMaxPenaltyBandModel :
    LegalModel (FoodDrugOrMedicalOffence → MaxCustodialKind × Option PenaltyBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 144 "1"
       "在生产、销售的食品中掺入有毒、有害的非食品原料的，或者销售明知掺有有毒、有害的非食品原料的食品的，处五年以下有期徒刑，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处五年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，依照本法第一百四十一条的规定处罚。"
     methods := [.literal, .systematic]
     conclusion := "七罪中仅第141条与联动第141条的第144条最高可达死刑；第140、142、143条最高至无期徒刑；第336条最高为十年以上有期徒刑（180月）；第142条之一最高为七年有期徒刑（84月）。"
     scopeNote := "同时关联 `art140PenaltyBand` 至 `art336PenaltyBand` 各条法定刑带映射。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 141 "1"
         "生产、销售假药的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；致人死亡或者有其他特别严重情节的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。",
         .relatedProvision, "第141条三档最高死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 142 "1"
         "生产、销售劣药，对人体健康造成严重危害的，处三年以上十年以下有期徒刑，并处罚金；后果特别严重的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。",
         .relatedProvision, "第142条二档最高无期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 143 "1"
         "生产、销售不符合食品安全标准的食品，足以造成严重食物中毒事故或者其他严重食源性疾病的，处三年以下有期徒刑或者拘役，并处罚金；对人体健康造成严重危害或者有其他严重情节的，处三年以上七年以下有期徒刑，并处罚金；后果特别严重的，处七年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。",
         .relatedProvision, "第143条三档最高无期徒刑。"⟩] },
   fun off =>
     let topBand :=
       match off with
       | .art140FakeSubstandardProduct => art140PenaltyBand .band2MPlus
       | .art141CounterfeitDrug => art141PenaltyBand .espSeriousTier
       | .art142SubstandardDrug => art142PenaltyBand .espSeriousConsequenceTier
       | .art142_1DrugAdminOffence => art142_1PenaltyBand .seriousTier
       | .art143UnsafeFood => art143PenaltyBand .espSeriousTier
       | .art144ToxicHarmfulFood => art144PenaltyBand .espSeriousLinkedArt141Tier
       | .art336IllegalMedicalPractice => art336PenaltyBand .causedDeathTier
     (offenceStatutoryMaxCustodial off, topBand)⟩

/-- 定理20（通用 `∀` + 无隐瞒第336条单位犯罪缺口）：
对所有七项核心罪名 `off`，单位构成犯罪当且仅当 `off ≠ .art336IllegalMedicalPractice`；
且凡落入第150条的六罪均同时满足“对单位判处罚金”与“直接责任人员 1:1 适用自然人定罪量刑标准”（零门槛差）。 -/
theorem art150_unit_crime_scope_and_threshold_invariance (off : FoodDrugOrMedicalOffence) :
    ((art150UnitCrimeModel.expected off).unitStatutorilyLiable = true ↔
      off ≠ .art336IllegalMedicalPractice) ∧
    ((art150UnitCrimeModel.expected off).unitStatutorilyLiable = true →
      (art150UnitCrimeModel.expected off).unitFined = true ∧
      (art150UnitCrimeModel.expected off).officersSameNaturalThreshold = true) ∧
    art150UnitCrimeModel.expected .art336IllegalMedicalPractice = ⟨false, false, false⟩ := by
  cases off <;> decide

/-- 定理21（通用 `∀` 跨条文法定制高点定理）：
在七项罪名中，配置死刑最高刑的当且仅当第141条假药罪（直接）与第144条有毒有害食品罪（联动第141条）；
第140、142、143条最高至无期徒刑；第336条最高为有期徒刑（依第45条最高15年=180月，无无期与死刑）；
第142条之一最高仅为7年有期徒刑（84月）。 -/
theorem art141_art144_death_penalty_ceiling_comparison (off : FoodDrugOrMedicalOffence) :
    (offenceStatutoryMaxCustodial off = .deathPenalty ↔
      off = .art141CounterfeitDrug ∨ off = .art144ToxicHarmfulFood) ∧
    (offenceStatutoryMaxCustodial off = .lifeImprisonment ↔
      off = .art140FakeSubstandardProduct ∨ off = .art142SubstandardDrug ∨ off = .art143UnsafeFood) ∧
    offenceStatutoryMaxCustodial .art142_1DrugAdminOffence = .fixedTerm 84 ∧
    offenceStatutoryMaxCustodial .art336IllegalMedicalPractice = .fixedTerm 180 := by
  cases off <;> decide

/-- 定理22（通用 `∀` 三值未定保守闭环定理）：
关键构成要件处于 `.undetermined`（假药/劣药/妨害药品管理主观故意未定、第142条之一或第143条具体危险未定、
第144条最终综合明知未定、第336条死亡直接主要因果关系未定）时，各核心模型均严格返回 `none`，
绝不沉默坍塌为有罪或无罪。 -/
theorem drug_and_food_three_valued_undetermined_preservation
    (c141 : Art141Case) (c142 : Art142Case) (c142_1 : Art142_1Case)
    (c143 : Art143Case) (c144 : Art144Case) (c336 : Art336P1Case) :
    (c141.hasCounterfeitConduct = true → drugSafeHarborModel.expected c141.safeHarbor = false →
      c141.subjectiveIntent = .undetermined → art141ClassificationModel.expected c141 = none) ∧
    (c142.hasSubstandardConduct = true → drugSafeHarborModel.expected c142.safeHarbor = false →
      c142.subjectiveIntent = .undetermined → art142ClassificationModel.expected c142 = none) ∧
    (drugSafeHarborModel.expected c142_1.safeHarbor = false → c142_1.subjectiveIntent = .established →
      c142_1.sufficientToSeriouslyEndanger = .undetermined → art142_1ClassificationModel.expected c142_1 = none) ∧
    (c143.hasUnsafeFoodConduct = true → c143.subjectiveIntent = .established →
      c143.sufficientToCausePoisoning = .undetermined → art143ClassificationModel.expected c143 = none) ∧
    (c144.hasToxicFoodConduct = true → c144.substanceClass.isSome = true →
      c144.knowingEvidence.finalHolisticFinding = .undetermined → art144ClassificationModel.expected c144 = none) ∧
    (art336UnqualifiedEditionModel.expected c336.edition c336.qualification = true →
      c336.patientDied = true → c336.deathDirectPrimaryCause = .undetermined →
      art336P1ClassificationModel.expected c336 = none) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro h1 h2 h3; simp [art141ClassificationModel, h1, h2, h3]
  · intro h1 h2 h3; simp [art142ClassificationModel, h1, h2, h3]
  · intro h1 h2 h3; simp [art142_1ClassificationModel, h1, h2, h3]
  · intro h1 h2 h3; simp [art143ClassificationModel, h1, h2, h3]
  · intro h1 h2 h3
    cases hSub : c144.substanceClass with
    | none => simp [hSub] at h2
    | some _ => simp [art144ClassificationModel, foodKnowingThreeLayerModel, h1, hSub, h3]
  · intro h1 h2 h3; simp [art336P1ClassificationModel, h1, h2, h3]

/-! ## 七、食品解释第16–18条上游非法经营门槛与药品解释第13条医保骗保药品倒卖独立性 -/

/-- 食品解释第18条上游非法经营罪（刑法第225条）分档。 -/
@[legal_model, legal_non_action] inductive FoodIllegalBusinessTier where
  | notConstituted
  | seriousTier
  | espSeriousTier
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "未达非法经营罪数额门槛之否定状态"] FoodIllegalBusinessTier.notConstituted

@[legal_model] def foodIllegalBusinessTiersModel : LegalModel (List FoodIllegalBusinessTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
         "2022-01-01", 18, "1"⟩,
       "实施本解释规定的非法经营行为，非法经营数额在十万元以上，或者违法所得数额在五万元以上的，应当认定为刑法第二百二十五条规定的“情节严重”；非法经营数额在五十万元以上，或者违法所得数额在二十五万元以上的，应当认定为刑法第二百二十五条规定的“情节特别严重”。"⟩
     methods := [.literal]
     conclusion := "食品解释第18条对涉食品上游非法经营罪设置“情节严重”与“情节特别严重”两档。"
     scopeNote := "仅作第18条二档结构列举映射。" },
   [.seriousTier, .espSeriousTier]⟩

@[legal_model] def foodIllegalBusinessTiersMapping :
    LegalModel.EnumerationMapping foodIllegalBusinessTiersModel :=
  { entries :=
      [ ("情节严重", [.seriousTier])
      , ("情节特别严重", [.espSeriousTier]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 食品解释第16、17、18条：上游非法生产销售禁用非食品原料/禁用农兽药/私设生猪屠宰厂（场）之非法经营数额门槛。
非法经营数额 10万元（10_000_000分）或违法所得 5万元（5_000_000分）→ 情节严重；
非法经营数额 50万元（50_000_000分）或违法所得 25万元（25_000_000分）→ 情节特别严重。 -/
@[legal_model] def foodIllegalBusinessTierModel :
    LegalModel (Bool → Nat → Nat → FoodIllegalBusinessTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
         "2022-01-01", 18, "1"⟩,
       "实施本解释规定的非法经营行为，非法经营数额在十万元以上，或者违法所得数额在五万元以上的，应当认定为刑法第二百二十五条规定的“情节严重”；非法经营数额在五十万元以上，或者违法所得数额在二十五万元以上的，应当认定为刑法第二百二十五条规定的“情节特别严重”。"⟩
     methods := [.literal]
     conclusion := "食品解释第16、17条界定的涉食品上游非法经营行为（禁用原料/农兽药/饲料、私设生猪屠宰厂），依第18条以经营额 10万/50万 或违法所得 5万/25万（双通道择高）区分“情节严重”与“情节特别严重”。"
     scopeNote := "同时构成第140、143、144条等其他犯罪的，依第18条第2款从一重处断。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 16, "1"⟩,
         "以提供给他人生产、销售食品为目的，违反国家规定，生产、销售国家禁止用于食品生产、销售的非食品原料，情节严重的，依照刑法第二百二十五条的规定以非法经营罪定罪处罚。"⟩,
         .relatedProvision, "食品解释第16条第1款明确上游提供禁用非食品原料的非法经营罪路径。"⟩,
       ⟨⟨⟨.pending "fashi_2021_24" "最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释",
           "2022-01-01", 17, "1"⟩,
         "违反国家规定，私设生猪屠宰厂（场），从事生猪屠宰、销售等经营活动，情节严重的，依照刑法第二百二十五条的规定以非法经营罪定罪处罚。"⟩,
         .relatedProvision, "食品解释第17条第1款明确私设生猪屠宰厂（场）的非法经营罪路径。"⟩]
     externalFacts := ["是否违反国家规定及非法经营数额、违法所得数额审计认定。"] },
   fun hasAct turnoverFen gainFen =>
     if !hasAct then .notConstituted
     else if turnoverFen ≥ 50_000_000 || gainFen ≥ 25_000_000 then .espSeriousTier
     else if turnoverFen ≥ 10_000_000 || gainFen ≥ 5_000_000 then .seriousTier
     else .notConstituted⟩

/-- 药品解释第13条：非法收购、销售医保骗保药品定性结果。 -/
@[legal_model, legal_non_action] inductive MedicareFraudDrugRoute where
  | notConstitutedUnderArt13
  | art312ConcealmentOfProceeds
  | art266FraudInstigator
  deriving DecidableEq, Repr, Inhabited

attribute [legal_auxiliary "不构成药品解释第13条所涉两罪之状态"] MedicareFraudDrugRoute.notConstitutedUnderArt13

@[legal_model] def medicareFraudDrugRoutesModel : LegalModel (List MedicareFraudDrugRoute) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
         "2022-03-06", 13, "1"⟩,
       "明知系利用医保骗保购买的药品而非法收购、销售，金额五万元以上的，应当依照刑法第三百一十二条的规定，以掩饰、隐瞒犯罪所得罪定罪处罚；指使、教唆、授意他人利用医保骗保购买药品，进而非法收购、销售，符合刑法第二百六十六条规定的，以诈骗罪定罪处罚。"⟩
     methods := [.literal]
     conclusion := "药品解释第13条将倒卖医保骗保药品区分为掩饰、隐瞒犯罪所得罪与诈骗罪两条定罪路径。"
     scopeNote := "仅作第13条二元定性路径列举映射。" },
   [.art312ConcealmentOfProceeds, .art266FraudInstigator]⟩

@[legal_model] def medicareFraudDrugRoutesMapping :
    LegalModel.EnumerationMapping medicareFraudDrugRoutesModel :=
  { entries :=
      [ ("掩饰、隐瞒犯罪所得罪", [.art312ConcealmentOfProceeds])
      , ("以诈骗罪定罪处罚", [.art266FraudInstigator]) ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 药品解释第13条输入：明确携带 `upstreamBuyerProsecuted` 以证明第13条第2款的追责独立性。 -/
@[legal_model] structure MedicareFraudDrugCase where
  /-- 是否指使、教唆、授意他人利用医保骗保购买药品并进而非法收购、销售（且符合第266条）。 -/
  instigatedMedicareFraudMeetsArt266 : Bool
  /-- 是否明知系利用医保骗保购买的药品而非法收购、销售（综合认定三值）。 -/
  knowingResaleOfMedicareFraudDrugs : FactStatus
  /-- 非法收购、销售金额（单位：分；第312条门槛5万元=5_000_000分）。 -/
  resaleAmountFen : Nat
  /-- 上游利用医保骗保购买药品的行为人是否被追究刑事责任（第13条第2款明确其不影响下游定罪处罚）。 -/
  upstreamBuyerProsecuted : Bool
  deriving DecidableEq, Repr, Inhabited

/-- 药品解释第13条：倒卖医保骗保药品的定罪分流与上游追责独立性模型。 -/
@[legal_model] def drugMedicareResaleModel :
    LegalModel (MedicareFraudDrugCase → Option MedicareFraudDrugRoute) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
         "2022-03-06", 13, "1"⟩,
       "明知系利用医保骗保购买的药品而非法收购、销售，金额五万元以上的，应当依照刑法第三百一十二条的规定，以掩饰、隐瞒犯罪所得罪定罪处罚；指使、教唆、授意他人利用医保骗保购买药品，进而非法收购、销售，符合刑法第二百六十六条规定的，以诈骗罪定罪处罚。"⟩
     methods := [.literal]
     conclusion := "指使、教唆、授意他人骗保购药并倒卖且符合第266条的，以诈骗罪定罪处罚；仅明知系骗保药品而非法收购、销售且金额≥500万分（5万元）的，以第312条掩饰、隐瞒犯罪所得罪定罪处罚；且依第13条第2款，上游骗保购药人是否被追究刑事责任对下游定罪完全无关。"
     scopeNote := "仅核药品解释第13条定性分流与上游追责独立性；第312条、第266条具体量刑档次另属财产罪/妨害司法罪专题。"
     supporting := [
       ⟨⟨⟨.pending "gaojianfashizi_2022_1" "最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释",
           "2022-03-06", 13, "2"⟩,
         "对于利用医保骗保购买药品的行为人是否追究刑事责任，应当综合骗取医保基金的数额、手段、认罪悔罪态度等案件具体情节，依法妥当决定。利用医保骗保购买药品的行为人是否被追究刑事责任，不影响对非法收购、销售有关药品的行为人定罪处罚。"⟩,
         .authoritativeInterpretation, "药品解释第13条第2款确立上游骗保购药人追责决定与下游倒卖人定罪的完全独立性。"⟩]
     externalFacts := ["药品标志、追溯信息、收购渠道价格等主客观综合明知判断及第266条诈骗数额构成。"] },
   fun c =>
     if c.instigatedMedicareFraudMeetsArt266 then
       some .art266FraudInstigator
     else
       match c.knowingResaleOfMedicareFraudDrugs with
       | .negated => some .notConstitutedUnderArt13
       | .undetermined => none
       | .established =>
         if c.resaleAmountFen ≥ 5_000_000 then some .art312ConcealmentOfProceeds
         else some .notConstitutedUnderArt13⟩

/-- 定理23（通用 `∀` + ±1 分双通道边界）：食品解释第18条非法经营罪（刑法第225条）
四组金额门槛（经营额 10万 / 50万、违法所得 5万 / 25万）的完整充要刻画与 ±1 分跃迁见证。 -/
theorem food_ji_art18_illegal_business_thresholds (turnoverFen gainFen : Nat) :
    (foodIllegalBusinessTierModel.expected true turnoverFen gainFen = .espSeriousTier ↔
      turnoverFen ≥ 50_000_000 ∨ gainFen ≥ 25_000_000) ∧
    (foodIllegalBusinessTierModel.expected true turnoverFen gainFen = .seriousTier ↔
      turnoverFen < 50_000_000 ∧ gainFen < 25_000_000 ∧
      (turnoverFen ≥ 10_000_000 ∨ gainFen ≥ 5_000_000)) ∧
    foodIllegalBusinessTierModel.expected true 9_999_999 4_999_999 = .notConstituted ∧
    foodIllegalBusinessTierModel.expected true 10_000_000 0 = .seriousTier ∧
    foodIllegalBusinessTierModel.expected true 0 5_000_000 = .seriousTier ∧
    foodIllegalBusinessTierModel.expected true 49_999_999 24_999_999 = .seriousTier ∧
    foodIllegalBusinessTierModel.expected true 50_000_000 0 = .espSeriousTier ∧
    foodIllegalBusinessTierModel.expected true 0 25_000_000 = .espSeriousTier := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · simp [foodIllegalBusinessTierModel]
    split <;> simp_all <;> omega
  · simp [foodIllegalBusinessTierModel]
    split
    · rename_i h1; simp_all; omega
    · split <;> simp_all <;> omega

/-- 定理24（通用 `∀` 上游追责无关性 + ±1 分边界）：
药品解释第13条倒卖医保骗保药品的定罪结果对 `upstreamBuyerProsecuted` 完全不变（上游是否追责不影响下游定罪），
且明知非法收购、销售在 `4_999_999` 分不构成、`5_000_000` 分构成第312条掩饰、隐瞒犯罪所得罪。 -/
theorem drug_ji_art13_medicare_fraud_drug_resale (c : MedicareFraudDrugCase) :
    drugMedicareResaleModel.expected { c with upstreamBuyerProsecuted := true } =
      drugMedicareResaleModel.expected { c with upstreamBuyerProsecuted := false } ∧
    drugMedicareResaleModel.expected ⟨false, .established, 4_999_999, false⟩ = some .notConstitutedUnderArt13 ∧
    drugMedicareResaleModel.expected ⟨false, .established, 5_000_000, false⟩ = some .art312ConcealmentOfProceeds ∧
    drugMedicareResaleModel.expected ⟨true, .negated, 0, false⟩ = some .art266FraudInstigator ∧
    drugMedicareResaleModel.expected ⟨false, .undetermined, 5_000_000, true⟩ = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 法源条号、增设号与款号位置固定自检（防止法源位置静默变异） -/

example :
    [(maxCustodialKindsModel.reading.source.provision.article,
        maxCustodialKindsModel.reading.source.provision.paragraph),
      (propertyPenaltyKindsModel.reading.source.provision.article,
        propertyPenaltyKindsModel.reading.source.provision.paragraph),
      (drugSafeHarborModel.reading.source.provision.article,
        drugSafeHarborModel.reading.source.provision.paragraph),
      (art141TiersModel.reading.source.provision.article,
        art141TiersModel.reading.source.provision.paragraph),
      (art141ClassificationModel.reading.source.provision.article,
        art141ClassificationModel.reading.source.provision.paragraph),
      (art142TiersModel.reading.source.provision.article,
        art142TiersModel.reading.source.provision.paragraph),
      (art142ClassificationModel.reading.source.provision.article,
        art142ClassificationModel.reading.source.provision.paragraph),
      (medicalUnitProvisionKindsModel.reading.source.provision.article,
        medicalUnitProvisionKindsModel.reading.source.provision.paragraph),
      (medicalUnitProviderModel.reading.source.provision.article,
        medicalUnitProviderModel.reading.source.provision.paragraph),
      (art142_1FormsModel.reading.source.provision.article,
        art142_1FormsModel.reading.source.provision.paragraph),
      (art142_1TiersModel.reading.source.provision.article,
        art142_1TiersModel.reading.source.provision.paragraph),
      (art142_1ClassificationModel.reading.source.provision.article,
        art142_1ClassificationModel.reading.source.provision.paragraph),
      (art142_1ConcurrenceModel.reading.source.provision.article,
        art142_1ConcurrenceModel.reading.source.provision.paragraph),
      (foodDurationAtLeastSixMonthsModel.reading.source.provision.article,
        foodDurationAtLeastSixMonthsModel.reading.source.provision.paragraph),
      (foodWithinTwoYearsAdminPenaltyModel.reading.source.provision.article,
        foodWithinTwoYearsAdminPenaltyModel.reading.source.provision.paragraph),
      (art143TiersModel.reading.source.provision.article,
        art143TiersModel.reading.source.provision.paragraph),
      (art143ClassificationModel.reading.source.provision.article,
        art143ClassificationModel.reading.source.provision.paragraph),
      (toxicSubstanceClassesModel.reading.source.provision.article,
        toxicSubstanceClassesModel.reading.source.provision.paragraph),
      (art144TiersModel.reading.source.provision.article,
        art144TiersModel.reading.source.provision.paragraph),
      (foodKnowingThreeLayerModel.reading.source.provision.article,
        foodKnowingThreeLayerModel.reading.source.provision.paragraph),
      (drugIntentThreeLayerModel.reading.source.provision.article,
        drugIntentThreeLayerModel.reading.source.provision.paragraph),
      (art144ClassificationModel.reading.source.provision.article,
        art144ClassificationModel.reading.source.provision.paragraph),
      (art140TiersModel.reading.source.provision.article,
        art140TiersModel.reading.source.provision.paragraph),
      (art140ClassificationModel.reading.source.provision.article,
        art140ClassificationModel.reading.source.provision.paragraph),
      (art149RoutesModel.reading.source.provision.article,
        art149RoutesModel.reading.source.provision.paragraph),
      (art149FallbackAndConcurrenceModel.reading.source.provision.article,
        art149FallbackAndConcurrenceModel.reading.source.provision.paragraph),
      (twoTimesAmountFineFloorModel.reading.source.provision.article,
        twoTimesAmountFineFloorModel.reading.source.provision.paragraph),
      (art140FineBoundsModel.reading.source.provision.article,
        art140FineBoundsModel.reading.source.provision.paragraph),
      (drugAmountAccountingModel.reading.source.provision.article,
        drugAmountAccountingModel.reading.source.provision.paragraph),
      (foodAmountAccountingModel.reading.source.provision.article,
        foodAmountAccountingModel.reading.source.provision.paragraph),
      (unqualifiedPracticeForms2016Model.reading.source.provision.article,
        unqualifiedPracticeForms2016Model.reading.source.provision.paragraph),
      (art336UnqualifiedEditionModel.reading.source.provision.article,
        art336UnqualifiedEditionModel.reading.source.provision.paragraph),
      (art336TiersModel.reading.source.provision.article,
        art336TiersModel.reading.source.provision.paragraph),
      (art336P1ClassificationModel.reading.source.provision.article,
        art336P1ClassificationModel.reading.source.provision.paragraph),
      (art336P2SurgeriesModel.reading.source.provision.article,
        art336P2SurgeriesModel.reading.source.provision.paragraph),
      (art336P2ClassificationModel.reading.source.provision.article,
        art336P2ClassificationModel.reading.source.provision.paragraph),
      (art336ConcurrenceModel.reading.source.provision.article,
        art336ConcurrenceModel.reading.source.provision.paragraph),
      (foodDrugOrMedicalOffencesModel.reading.source.provision.article,
        foodDrugOrMedicalOffencesModel.reading.source.provision.paragraph),
      (art150UnitCrimeModel.reading.source.provision.article,
        art150UnitCrimeModel.reading.source.provision.paragraph),
      (offenceMaxPenaltyBandModel.reading.source.provision.article,
        offenceMaxPenaltyBandModel.reading.source.provision.paragraph),
      (foodIllegalBusinessTiersModel.reading.source.provision.article,
        foodIllegalBusinessTiersModel.reading.source.provision.paragraph),
      (foodIllegalBusinessTierModel.reading.source.provision.article,
        foodIllegalBusinessTierModel.reading.source.provision.paragraph),
      (medicareFraudDrugRoutesModel.reading.source.provision.article,
        medicareFraudDrugRoutesModel.reading.source.provision.paragraph),
      (drugMedicareResaleModel.reading.source.provision.article,
        drugMedicareResaleModel.reading.source.provision.paragraph)].map
        (fun p => (p.1.base, p.1.extension, p.2)) =
      [(141, .plain, "1"), (142, .inserted 1 (by decide), "1"), (18, .plain, "1"),
       (141, .plain, "1"), (141, .plain, "1"), (142, .plain, "1"), (142, .plain, "1"),
       (6, .plain, "2"), (141, .plain, "2"),
       (142, .inserted 1 (by decide), "1"), (142, .inserted 1 (by decide), "1"),
       (142, .inserted 1 (by decide), "1"), (142, .inserted 1 (by decide), "2"),
       (3, .plain, "1"), (25, .plain, "1"), (143, .plain, "1"), (143, .plain, "1"),
       (9, .plain, "1"), (144, .plain, "1"), (10, .plain, "1"), (10, .plain, "1"),
       (144, .plain, "1"), (140, .plain, "1"), (140, .plain, "1"), (149, .plain, "1"),
       (149, .plain, "1"), (15, .plain, "1"), (140, .plain, "1"), (20, .plain, "1"),
       (21, .plain, "1"), (1, .plain, "1"), (1, .plain, "1"), (336, .plain, "1"),
       (336, .plain, "1"), (336, .plain, "2"), (336, .plain, "2"), (5, .plain, "1"),
       (150, .plain, "1"), (150, .plain, "1"), (144, .plain, "1"), (18, .plain, "1"),
       (18, .plain, "1"), (13, .plain, "1"), (13, .plain, "1")] := rfl

example :
    [propertyPenaltyKindsModel.reading, art141ClassificationModel.reading,
      art142ClassificationModel.reading, medicalUnitProviderModel.reading,
      art142_1ClassificationModel.reading, art142_1ConcurrenceModel.reading,
      foodDurationAtLeastSixMonthsModel.reading, art143ClassificationModel.reading,
      art144ClassificationModel.reading, art149RoutesModel.reading,
      art149FallbackAndConcurrenceModel.reading, twoTimesAmountFineFloorModel.reading,
      art336UnqualifiedEditionModel.reading, art336P1ClassificationModel.reading,
      foodDrugOrMedicalOffencesModel.reading, art150UnitCrimeModel.reading,
      offenceMaxPenaltyBandModel.reading, foodIllegalBusinessTierModel.reading,
      drugMedicareResaleModel.reading].map
        (fun r => r.supporting.map
          (fun s => (s.source.provision.article.base, s.source.provision.paragraph))) =
      [[(141, "1")],
       [(2, "1"), (3, "1"), (4, "1")],
       [(5, "1")],
       [(142, "2"), (6, "2")],
       [(7, "1"), (8, "2")],
       [(8, "3")],
       [(7, "1")],
       [(1, "1"), (2, "1"), (4, "1")],
       [(6, "1"), (8, "1")],
       [(149, "2")],
       [(149, "2"), (13, "2")],
       [(17, "2"), (21, "1")],
       [(1, "一"), (1, "1.2")],
       [(2, "1"), (3, "1"), (4, "1")],
       [(140, "1"), (141, "1"), (142, "1"), (142, "1"), (143, "1"), (144, "1"), (336, "1")],
       [(17, "1"), (23, "1")],
       [(141, "1"), (142, "1"), (143, "1")],
       [(16, "1"), (17, "1")],
       [(13, "2")]] := rfl

end CnLaw.Semantics.Criminal.GeneralProvisions.FoodAndDrugSafetyCrimes
