import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国反垄断法》滥用市场支配地位与经营者集中审查

《中华人民共和国反垄断法》2007-08-30 通过，2022-06-24 第一次修正，2022-08-01 施行，全法 70 条。
本模块按既有权威目录合批覆盖第三章（第 22—24 条）与第四章（第 25—38 条，第 26 条已由 ConcentrationFiling 登记），
共 15 条实质条文；第 37 条属分类分级审查制度建设宣示性规范，不立语义模型；第 26 条不在本专题重复登记。
逐字引文取自固定镜像 CnLawNational.N.Economic.S041 与仓库固定语料 corpus/national/cn_05_041/articles/，
并与国家市场监督管理总局公布之现行全文双向核对。
-/

namespace CnLaw.Semantics.Economic.MarketRegulation.AbuseAndConcentrationReview

open CnLaw CnLaw.Organization

/-- 第 22 条第 1 款：具有市场支配地位并实施法定列举滥用行为时，第（一）、（七）项不以“无正当理由”为要件直接触发禁令，第（二）至（六）项须同时无正当理由方触发禁令；第（七）项由执法机构认定，属开放列举。 -/
@[legal_model] def art22AbuseBar :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 22 "1"
       "禁止具有市场支配地位的经营者从事下列滥用市场支配地位的行为："
     methods := [.literal, .systematic]
     conclusion := "具有市场支配地位并实施法定列举滥用行为时，第（一）、（七）项直接触发第22条第1款禁令；第（二）至（六）项须同时无正当理由方触发禁令；第（七）项由执法机构认定，属开放列举。"
     scopeNote := "禁止规范以被禁事实成立为触发，不取反倒置；仅第（二）至（六）项包含“没有正当理由”要件，第（一）、（七）项不增设原文之外的正当理由抗辩；第（二）至（六）项正当理由未核时禁令状态保持未定，不编码为不禁止。第（七）项具体行为须由国务院反垄断执法机构另行认定，本模型不臆断穷尽。"
     externalFacts := ["经营者是否具有市场支配地位、是否实施第（一）项或第（七）项行为（无正当理由要件）、是否实施第（二）至（六）项行为、第（二）至（六）项下有无正当理由"] },
   fun dominance unconditionalAbuse justificationDefensibleAbuse justification =>
     dominance.and (unconditionalAbuse.or (justificationDefensibleAbuse.and justification.not))⟩

/-- 第 22 条第 2 款：利用数据、算法、技术或平台规则实施前款滥用行为，须同时具备支配地位、平台手段与前款对应列举项要件（第（一）、（七）项不含正当理由抗辩，第（二）至（六）项须无正当理由）。 -/
@[legal_model] def art22AlgorithmBar :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 22 "2"
       "具有市场支配地位的经营者不得利用数据和算法、技术以及平台规则等从事前款规定的滥用市场支配地位的行为。"
     methods := [.literal, .systematic]
     conclusion := "利用数据、算法、技术或平台规则实施前款滥用行为，须同时具备支配地位、平台手段与前款对应列举项要件（仅第（二）至（六）项须无正当理由）。"
     scopeNote := "本款为第1款的手段加重列举，平台手段是必要要件而非独立禁令；是否含正当理由要件严格沿用第1款第（一）（七）项与第（二）至（六）项的法定区分；「等」为开放列举，具体手段由外部核定。"
     externalFacts := ["经营者是否具有市场支配地位、是否利用数据和算法、技术、平台规则等手段、是否实施第1款第（一）（七）项行为、是否实施第1款第（二）至（六）项行为及该项下有无正当理由"] },
   fun dominance platformUse unconditionalAbuse justificationDefensibleAbuse justification =>
     dominance.and (platformUse.and (unconditionalAbuse.or (justificationDefensibleAbuse.and justification.not)))⟩

/-- 第 22 条第 3 款：相关市场内控制交易条件与阻碍影响进入能力两项择一成立，结合相关市场限定方满足支配地位定义要件。 -/
@[legal_model] def art22DominanceDefinition : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 22 "3"
       "本法所称市场支配地位，是指经营者在相关市场内具有能够控制商品价格、数量或者其他交易条件，或者能够阻碍、影响其他经营者进入相关市场能力的市场地位。"
     methods := [.literal, .systematic]
     conclusion := "相关市场内控制交易条件与阻碍影响进入能力两项择一成立，结合相关市场限定方满足支配地位定义要件。"
     scopeNote := "「相关市场」依本法第15条第2款按具体商品范围与地域范围外部核定，本专题不另建全局相关市场类型；两项能力择一即可，均否定才不满足定义。"
     externalFacts := ["相关市场的商品与地域界定、控制价格数量或其他交易条件的能力、阻碍或影响进入的能力"] },
   fun relevantMarket controlConditions entryBarrier => relevantMarket.and (controlConditions.or entryBarrier)⟩

/-- 第 23 条第 1 款：第23条要求认定支配地位时逐项依据法定列举因素，五项核心因素均纳入考量方满足完整依据门控。 -/
@[legal_model] def art23StatutoryBases : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 23 "1"
       "认定经营者具有市场支配地位，应当依据下列因素："
     methods := [.literal, .systematic]
     conclusion := "第23条要求认定支配地位时逐项依据法定列举因素，五项核心因素均纳入考量方满足完整依据门控。"
     scopeNote := "本模型刻画「是否将法定核心因素纳入依据」，不表示各因素均须对经营者不利；第（六）项「其他因素」属开放列举，未核不阻断，不得编码为必备项。"
     externalFacts := ["市场份额与竞争状况、控制销售或采购市场能力、财力和技术条件、交易依赖程度、进入难易程度、执法机构认为应考虑的其他因素"] },
   fun shareCompetition controlCapacity financialTech dependence entryDifficulty => (((shareCompetition.and controlCapacity).and financialTech).and dependence).and entryDifficulty⟩

/-- 第 24 条第 1 款：第（一）项单个经营者相关市场份额达到二分之一时，推定条件成立；采用整数交叉相乘比较，份额数据未核或分母为零保持未定。 -/
@[legal_model] def art24SingleHalf : LegalModel (Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 24 "1"
       "有下列情形之一的，可以推定经营者具有市场支配地位："
     methods := [.literal, .systematic]
     conclusion := "第（一）项单个经营者相关市场份额达到二分之一时，推定条件成立；采用整数交叉相乘比较，份额数据未核或分母为零保持未定。"
     scopeNote := "「可以推定」为裁量授权而非必然认定，第3款允许反证排除；市场份额以正分母有理数表达（shareNum / shareDen），禁止分母为零。"
     externalFacts := ["单个经营者在相关市场的市场份额数据及其核定状态"] },
   fun shareNum shareDen shareKnown => if shareKnown = .established ∧ shareDen ≠ 0 then (if 2 * shareNum ≥ shareDen then .established else .negated) else .undetermined⟩

/-- 第 24 条第 1 款：第（二）项两个经营者合计市场份额达到三分之二时，推定条件成立；仍受第2款不足十分之一排除与第3款反证约束。 -/
@[legal_model] def art24PairTwoThirds : LegalModel (Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 24 "1"
       "有下列情形之一的，可以推定经营者具有市场支配地位："
     methods := [.literal, .systematic]
     conclusion := "第（二）项两个经营者合计市场份额达到三分之二时，推定条件成立；仍受第2款不足十分之一排除与第3款反证约束。"
     scopeNote := "shareNum 为两个经营者合计份额的分子，shareDen 为正分母；合计口径由相关市场外部核定。"
     externalFacts := ["两个经营者合计市场份额数据及其核定状态"] },
   fun shareNum shareDen shareKnown => if shareKnown = .established ∧ shareDen ≠ 0 then (if 3 * shareNum ≥ 2 * shareDen then .established else .negated) else .undetermined⟩

/-- 第 24 条第 1 款：第（三）项三个经营者合计市场份额达到四分之三时，推定条件成立；仍受第2款与第3款约束。 -/
@[legal_model] def art24TripleThreeQuarters : LegalModel (Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 24 "1"
       "有下列情形之一的，可以推定经营者具有市场支配地位："
     methods := [.literal, .systematic]
     conclusion := "第（三）项三个经营者合计市场份额达到四分之三时，推定条件成立；仍受第2款与第3款约束。"
     scopeNote := "shareNum 为三个经营者合计份额的分子，shareDen 为正分母；合计口径由相关市场外部核定。"
     externalFacts := ["三个经营者合计市场份额数据及其核定状态"] },
   fun shareNum shareDen shareKnown => if shareKnown = .established ∧ shareDen ≠ 0 then (if 4 * shareNum ≥ 3 * shareDen then .established else .negated) else .undetermined⟩

/-- 第 24 条第 2 款：仅在第（二）或第（三）项情形下，个别经营者份额不足十分之一时「不应当推定」成立。 -/
@[legal_model] def art24SmallShareExclusion : LegalModel (FactStatus → Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 24 "2"
       "有前款第二项、第三项规定的情形，其中有的经营者市场份额不足十分之一的，不应当推定该经营者具有市场支配地位。"
     methods := [.literal, .systematic]
     conclusion := "仅在第（二）或第（三）项情形下，个别经营者份额不足十分之一时「不应当推定」成立。"
     scopeNote := "第2款为排除性规则：条件成立输出「不应当推定」established；条件不成立或数据未核一律输出未定，绝不反推为「应当推定」，也不越出第（二）（三）项适用。"
     externalFacts := ["是否属于第24条第1款第（二）或第（三）项情形、个别经营者市场份额数据及核定状态"] },
   fun pairOrTriple shareNum shareDen shareKnown => if pairOrTriple = .established ∧ shareKnown = .established ∧ shareDen ≠ 0 ∧ 10 * shareNum < shareDen then .established else .undetermined⟩

/-- 第 24 条第 3 款：已被推定且具有反证排除证据时，「不应当认定」成立；无反证时保持原推定，不自行认定支配地位。 -/
@[legal_model] def art24Rebuttal : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 24 "3"
       "被推定具有市场支配地位的经营者，有证据证明不具有市场支配地位的，不应当认定其具有市场支配地位。"
     methods := [.literal, .systematic]
     conclusion := "已被推定且具有反证排除证据时，「不应当认定」成立；无反证时保持原推定，不自行认定支配地位。"
     scopeNote := "本模型输出「不应当认定」这一排除状态而非支配地位本身；推定为未定时不得越级输出排除结论。"
     externalFacts := ["是否已被依法推定、是否有足以证明不具有支配地位的证据"] },
   fun presumed rebuttalEvidence => presumed.and rebuttalEvidence⟩

/-- 第 25 条第 1 款：经营者合并、取得控制权或施加决定性影响三种法定情形择一成立即构成经营者集中。 -/
@[legal_model] def art25ConcentrationForm : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 25 "1"
       "经营者集中是指下列情形："
     methods := [.literal, .systematic]
     conclusion := "经营者合并、取得控制权或施加决定性影响三种法定情形择一成立即构成经营者集中。"
     scopeNote := "本条为定义性穷尽列举（「是指下列情形」），三项采用析取主导；「控制权」与「决定性影响」依交易事实外部核定，本专题不合并为单一布尔量。"
     externalFacts := ["是否发生经营者合并、是否通过股权或资产取得控制权、是否通过合同等取得控制权或施加决定性影响"] },
   fun merger equityOrAssetControl contractInfluence => (merger.or equityOrAssetControl).or contractInfluence⟩

/-- 第 27 条第 1 款：第（一）项路径：参与集中的一个经营者拥有其他每个经营者百分之五十以上有表决权股份或资产时，本项豁免条件成立。 -/
@[legal_model] def art27SingleControllerShare : LegalModel (Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 27 "1"
       "经营者集中有下列情形之一的，可以不向国务院反垄断执法机构申报："
     methods := [.literal, .systematic]
     conclusion := "第（一）项路径：参与集中的一个经营者拥有其他每个经营者百分之五十以上有表决权股份或资产时，本项豁免条件成立。"
     scopeNote := "「百分之五十以上」含本数按 2 * shareNum ≥ shareDen 精确比较；本模型仅判定第（一）项路径，整体是否可不申报须与第（二）项析取合并。"
     externalFacts := ["一个参与经营者对其他每个经营者的有表决权股份或资产持有比例及其核定状态"] },
   fun shareNum shareDen shareKnown => if shareKnown = .established ∧ shareDen ≠ 0 then (if 2 * shareNum ≥ shareDen then .established else .negated) else .undetermined⟩

/-- 第 27 条第 1 款：第（二）项路径：每个参与经营者百分之五十以上有表决权股份或资产被同一未参与集中经营者拥有时，本项豁免条件成立。 -/
@[legal_model] def art27CommonOwnerShare : LegalModel (Nat → Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 27 "1"
       "经营者集中有下列情形之一的，可以不向国务院反垄断执法机构申报："
     methods := [.literal, .systematic]
     conclusion := "第（二）项路径：每个参与经营者百分之五十以上有表决权股份或资产被同一未参与集中经营者拥有时，本项豁免条件成立。"
     scopeNote := "「未参与集中的经营者」须外部核定；本模型仅判定第（二）项路径，未达本项门槛不等于必须申报。"
     externalFacts := ["同一未参与集中经营者对每个参与经营者的持有比例、其未参与集中身份及核定状态"] },
   fun shareNum shareDen shareKnown => if shareKnown = .established ∧ shareDen ≠ 0 then (if 2 * shareNum ≥ shareDen then .established else .negated) else .undetermined⟩

/-- 第 27 条第 1 款：第27条两项持股例外择一成立即满足「可以不申报」的法定条件。 -/
@[legal_model] def art27ExemptionPermission : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 27 "1"
       "经营者集中有下列情形之一的，可以不向国务院反垄断执法机构申报："
     methods := [.literal, .systematic]
     conclusion := "第27条两项持股例外择一成立即满足「可以不申报」的法定条件。"
     scopeNote := "「可以不申报」属裁量授权，不等于已申报、获批或禁止实施集中；两条路径均 negated 才否定本条豁免；任一 established 即整体 established，两项均非 established 且至少一项未定时整体未定。"
     externalFacts := ["第（一）项与第（二）项持股例外各自是否成立"] },
   fun routeOne routeTwo => routeOne.or routeTwo⟩

/-- 第 28 条第 1 款：申报书、竞争影响说明、集中协议与经审计上一会计年度财务会计报告四项共同构成第28条第1款列明材料要求。 -/
@[legal_model] def art28FilingMaterials : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 28 "1"
       "经营者向国务院反垄断执法机构申报集中，应当提交下列文件、资料："
     methods := [.literal, .systematic]
     conclusion := "申报书、竞争影响说明、集中协议与经审计上一会计年度财务会计报告四项共同构成第28条第1款列明材料要求。"
     scopeNote := "第（五）项「国务院反垄断执法机构规定的其他文件、资料」为开放列举，由执法机构另行规定，未核不阻断本模型；四项输入表示是否已经提交而非是否具备提交能力。"
     externalFacts := ["是否实际提交申报书、竞争影响说明、集中协议、经会计师事务所审计的上一会计年度财务会计报告、执法机构规定的其他材料"] },
   fun application impactStatement agreement auditedReport => (((application.and impactStatement).and agreement).and auditedReport)⟩

/-- 第 28 条第 2 款：申报书须载明参与集中经营者名称、住所、经营范围与预定实施集中日期四项法定事项。 -/
@[legal_model] def art28ApplicationContent : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 28 "2"
       "申报书应当载明参与集中的经营者的名称、住所、经营范围、预定实施集中的日期和国务院反垄断执法机构规定的其他事项。"
     methods := [.literal, .systematic]
     conclusion := "申报书须载明参与集中经营者名称、住所、经营范围与预定实施集中日期四项法定事项。"
     scopeNote := "「国务院反垄断执法机构规定的其他事项」为开放列举，未核不阻断；预定实施日期为外部输入，本模型不接受非法日期编码。"
     externalFacts := ["申报书是否载明名称、住所、经营范围、预定实施集中日期及执法机构规定的其他事项"] },
   fun participantNames addresses businessScopes plannedDate => (((participantNames.and addresses).and businessScopes).and plannedDate)⟩

/-- 第 29 条第 1 款：文件资料不完备且逾期未补交时，第29条「视为未申报」的法律拟制成立。 -/
@[legal_model] def art29DeemedUnfiled : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 29 "1"
       "经营者逾期未补交文件、资料的，视为未申报。"
     methods := [.literal, .systematic]
     conclusion := "文件资料不完备且逾期未补交时，第29条「视为未申报」的法律拟制成立。"
     scopeNote := "不完备是补交义务的前提，逾期是拟制未申报的必要要件；任一未核即保持未定，不得把「尚未补交」推定为「逾期」，亦不得把拟制未申报等同于撤回申报。"
     externalFacts := ["提交文件资料是否不完备、是否在执法机构规定期限内逾期未补交"] },
   fun incomplete overdue => incomplete.and overdue⟩

/-- 第 30 条第 1 款：自收到符合第28条规定的文件资料之日起三十日内为初步审查法定期限，按整数日精确计数。 -/
@[legal_model] def art30WithinThirtyDays : LegalModel (FactStatus → Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 30 "1"
       "国务院反垄断执法机构应当自收到经营者提交的符合本法第二十八条规定的文件、资料之日起三十日内，对申报的经营者集中进行初步审查，作出是否实施进一步审查的决定，并书面通知经营者。"
     methods := [.literal, .systematic]
     conclusion := "自收到符合第28条规定的文件资料之日起三十日内为初步审查法定期限，按整数日精确计数。"
     scopeNote := "起算以「收到符合第28条规定的文件、资料」为必要门控，材料未齐则期限状态未定；本模型不硬编码日历月年，不推算法定节假日顺延。"
     externalFacts := ["是否已收到符合第28条规定的完整文件资料、自收到之日起经过的整数日数"] },
   fun completeFiling elapsedDays => if completeFiling = .established then (if elapsedDays ≤ 30 then .established else .negated) else .undetermined⟩

/-- 第 30 条第 1 款：在进入第30条初步审查且执法机构尚未作出决定前，经营者实施集中受禁止。 -/
@[legal_model] def art30PreDecisionBar : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 30 "1"
       "国务院反垄断执法机构作出决定前，经营者不得实施集中。"
     methods := [.literal, .systematic]
     conclusion := "在进入第30条初步审查且执法机构尚未作出决定前，经营者实施集中受禁止。"
     scopeNote := "禁止规范以被禁状态成立为触发，不取反倒置；「作出决定前」指是否仍处于决定作出之前，决定已作出则本款禁令不适用，是否准予实施另按第30条第2款判断。"
     externalFacts := ["是否已收到符合第28条的完整申报材料、是否仍处于初步审查决定作出前"] },
   fun completeFiling pendingDecision => completeFiling.and pendingDecision⟩

/-- 第 30 条第 2 款：作出不实施进一步审查决定与三十日逾期未作决定两条路径择一成立，经营者可以实施集中。 -/
@[legal_model] def art30Clearance : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 30 "2"
       "国务院反垄断执法机构作出不实施进一步审查的决定或者逾期未作出决定的，经营者可以实施集中。"
     methods := [.literal, .systematic]
     conclusion := "作出不实施进一步审查决定与三十日逾期未作决定两条路径择一成立，经营者可以实施集中。"
     scopeNote := "「可以实施集中」为授权性许可，两项择一即可；两项均未成立或任一未定且另一未成立时保持未定，不得编码为禁止实施。"
     externalFacts := ["是否已作出不实施进一步审查决定、初步审查是否逾期未作决定"] },
   fun noFurtherReview overdue => noFurtherReview.or overdue⟩

/-- 第 31 条第 1 款：决定实施进一步审查后，自决定之日起九十日内为基准审查期限；依法书面通知延长且延长期不超过六十日的，合计审查期限为九十日加已批准延长期（最长一百五十日）。 -/
@[legal_model] def art31FurtherReviewWindow : LegalModel (FactStatus → Nat → Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 31 "1"
       "国务院反垄断执法机构决定实施进一步审查的，应当自决定之日起九十日内审查完毕，作出是否禁止经营者集中的决定，并书面通知经营者。作出禁止经营者集中的决定，应当说明理由。"
     methods := [.literal, .systematic]
     conclusion := "决定实施进一步审查后，自决定之日起九十日内为基准审查期限；依法书面通知延长且延长期不超过六十日的，合计审查期限为九十日加已批准延长期（最长一百五十日）。"
     scopeNote := "延长期以符合第31条第2款情形并经书面通知为前提，批准延长期最长不超过六十日，合计期限上限为 90 + extensionDays（最长 150 日）；第32条中止计算期间不计入经过日数，由外部核定。本模型按整数日比较，不硬编码日历月年，禁止决定须说明理由属程序义务。"
     externalFacts := ["是否决定实施进一步审查、自决定之日起经过的整数日数（不含依法中止计算期间）、依法书面通知批准的延长整数日数"] },
   fun furtherReview elapsedDays extensionDays => if furtherReview = .established then (if extensionDays ≤ 60 ∧ elapsedDays ≤ 90 + extensionDays then .established else .negated) else .undetermined⟩

/-- 第 31 条第 1 款：已进入进一步审查且处于审查期间时，经营者实施集中受禁止。 -/
@[legal_model] def art31ReviewPeriodBar : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 31 "1"
       "审查期间，经营者不得实施集中。"
     methods := [.literal, .systematic]
     conclusion := "已进入进一步审查且处于审查期间时，经营者实施集中受禁止。"
     scopeNote := "与第30条第1款决定前禁令分列，二者时段与前提不同；禁止规范恒等映射不倒置，任一前提未核即保持未定。"
     externalFacts := ["是否已决定实施进一步审查、是否仍处于进一步审查期间"] },
   fun furtherReview underReview => furtherReview.and underReview⟩

/-- 第 31 条第 2 款：经营者同意延长、材料不准确需进一步核实、申报后情况重大变化三类情形择一即满足延长期限的法定事由。 -/
@[legal_model] def art31ExtensionGrounds : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 31 "2"
       "有下列情形之一的，国务院反垄断执法机构经书面通知经营者，可以延长前款规定的审查期限，但最长不得超过六十日："
     methods := [.literal, .systematic]
     conclusion := "经营者同意延长、材料不准确需进一步核实、申报后情况重大变化三类情形择一即满足延长期限的法定事由。"
     scopeNote := "「可以延长」属裁量授权，非自动延长；须经书面通知且延长期最长六十日，该上限由 art31FurtherReviewWindow 门控。"
     externalFacts := ["经营者是否同意延长、文件资料是否不准确且需核实、申报后有关情况是否发生重大变化、是否书面通知"] },
   fun consent inaccurate changed => (consent.or inaccurate).or changed⟩

/-- 第 31 条第 3 款：进一步审查期限届满而执法机构逾期未作出决定时，经营者可以实施集中。 -/
@[legal_model] def art31Clearance : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 31 "3"
       "国务院反垄断执法机构逾期未作出决定的，经营者可以实施集中。"
     methods := [.literal, .systematic]
     conclusion := "进一步审查期限届满而执法机构逾期未作出决定时，经营者可以实施集中。"
     scopeNote := "「逾期」与「未作出决定」并列为必要条件，已作决定则不再适用本款；本款为授权许可，不推导为已获附条件批准或国家安全审查通过。"
     externalFacts := ["进一步审查是否逾期、执法机构是否已作出禁止或不予禁止决定"] },
   fun overdue decisionMade => overdue.and decisionMade.not⟩

/-- 第 32 条第 1 款：未按规定提交文件致审查无法进行、出现重大影响新情况新事实且不经核实将导致审查无法进行、或限制性条件需进一步评估且经营者提出中止请求，三类事由择一即满足中止计算期限的法定条件。 -/
@[legal_model] def art32SuspensionGrounds :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 32 "1"
       "有下列情形之一的，国务院反垄断执法机构可以决定中止计算经营者集中的审查期限，并书面通知经营者："
     methods := [.literal, .systematic]
     conclusion := "未按规定提交文件致审查无法进行、出现重大影响新情况新事实且不经核实将导致审查无法进行、或限制性条件需进一步评估且经营者提出中止请求，三类事由择一即满足中止计算期限的法定条件。"
     scopeNote := "第二项须「出现重大影响新情况新事实」与「不经核实将导致审查工作无法进行」同时成立，第三项须「进一步评估限制性条件」与「经营者提出中止请求」同时成立；「可以决定中止」属裁量授权并须书面通知，非自动中止。"
     externalFacts := ["是否未按规定提交文件致审查无法进行、是否出现重大影响新情况新事实、不经核实是否将导致审查工作无法进行、是否需进一步评估限制性条件、经营者是否提出中止请求、是否书面通知"] },
   fun missingMaterials newFacts reviewImpossibleWithoutVerification conditionEvaluation suspensionRequest =>
     (missingMaterials.or (newFacts.and reviewImpossibleWithoutVerification)).or
       (conditionEvaluation.and suspensionRequest)⟩

/-- 第 32 条第 2 款：已中止计算审查期限且中止情形消除时，审查期限继续计算的羁束义务成立。 -/
@[legal_model] def art32ClockResumption : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 32 "2"
       "自中止计算审查期限的情形消除之日起，审查期限继续计算，国务院反垄断执法机构应当书面通知经营者。"
     methods := [.literal, .systematic]
     conclusion := "已中止计算审查期限且中止情形消除时，审查期限继续计算的羁束义务成立。"
     scopeNote := "继续计算以先前已有效中止与情形消除同时成立为前提；书面通知为并列程序义务，具体起算日由外部核定，不在模型内自行推算。"
     externalFacts := ["审查期限是否已依法中止、中止计算情形是否已消除、是否已书面通知经营者"] },
   fun suspended causeRemoved => suspended.and causeRemoved⟩

/-- 第 33 条第 1 款：审查经营者集中时，市场份额及控制力、市场集中度、对市场进入和技术进步影响、对消费者和其他经营者影响、对国民经济发展影响五项法定核心因素须均纳入考量。 -/
@[legal_model] def art33ReviewFactors : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 33 "1"
       "审查经营者集中，应当考虑下列因素："
     methods := [.literal, .systematic]
     conclusion := "审查经营者集中时，市场份额及控制力、市场集中度、对市场进入和技术进步影响、对消费者和其他经营者影响、对国民经济发展影响五项法定核心因素须均纳入考量。"
     scopeNote := "本模型刻画法定因素是否纳入审查依据，而非要求五项均作不利评价；第（六）项「其他因素」为开放列举，不编码为必备条件。"
     externalFacts := ["五项法定核心因素各自是否纳入审查、执法机构认为应考虑的其他因素"] },
   fun shareControl concentration entryTech consumers nationalEconomy => (((shareControl.and concentration).and entryTech).and consumers).and nationalEconomy⟩

/-- 第 34 条第 1 款：集中具有或者可能具有排除、限制竞争效果且第34条但书证明未成立时，作出禁止决定的羁束义务成立。 -/
@[legal_model] def art34ProhibitionDuty : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 34 "1"
       "经营者集中具有或者可能具有排除、限制竞争效果的，国务院反垄断执法机构应当作出禁止经营者集中的决定。"
     methods := [.literal, .systematic]
     conclusion := "集中具有或者可能具有排除、限制竞争效果且第34条但书证明未成立时，作出禁止决定的羁束义务成立。"
     scopeNote := "「应当禁止」为羁束义务，第34条但书为「可以不予禁止」的裁量授权，二者分列于两个模型；但书成立时本款羁束禁止义务解除，但不自动等于必须不予禁止。"
     externalFacts := ["集中是否具有或可能具有排除、限制竞争效果、经营者是否证明有利影响明显大于不利影响或符合社会公共利益"] },
   fun anticompetitiveEffect publicInterestOverride => anticompetitiveEffect.and publicInterestOverride.not⟩

/-- 第 34 条第 1 款：在具有排除、限制竞争效果的前提下，经营者证明有利影响明显大于不利影响或符合社会公共利益，即满足「可以不予禁止」的裁量授权条件。 -/
@[legal_model] def art34NonProhibitionPermission : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 34 "1"
       "但是，经营者能够证明该集中对竞争产生的有利影响明显大于不利影响，或者符合社会公共利益的，国务院反垄断执法机构可以作出对经营者集中不予禁止的决定。"
     methods := [.literal, .systematic]
     conclusion := "在具有排除、限制竞争效果的前提下，经营者证明有利影响明显大于不利影响或符合社会公共利益，即满足「可以不予禁止」的裁量授权条件。"
     scopeNote := "但书两项证明事由择一即可；「可以」为裁量授权而非羁束义务，不得由本模型推出「应当不予禁止」或「已附加限制性条件」。"
     externalFacts := ["排除、限制竞争效果、有利影响明显大于不利影响的证明、社会公共利益证明"] },
   fun anticompetitiveEffect netBenefit publicInterest => anticompetitiveEffect.and (netBenefit.or publicInterest)⟩

/-- 第 35 条第 1 款：仅在集中不予禁止且需以限制性条件减少竞争不利影响时，附加限制性条件的裁量授权条件成立。 -/
@[legal_model] def art35ConditionalClearance : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 35 "1"
       "对不予禁止的经营者集中，国务院反垄断执法机构可以决定附加减少集中对竞争产生不利影响的限制性条件。"
     methods := [.literal, .systematic]
     conclusion := "仅在集中不予禁止且需以限制性条件减少竞争不利影响时，附加限制性条件的裁量授权条件成立。"
     scopeNote := "「对不予禁止的经营者集中」是必要门控，未作出不予禁止决定时条件附加权限状态保持未定；「可以决定」非羁束义务，具体条件内容由执法机构外部核定。"
     externalFacts := ["是否已作出不予禁止决定、是否存在需减少竞争不利影响而附加的限制性条件"] },
   fun notProhibited conditionNecessary => notProhibited.and conditionNecessary⟩

/-- 第 36 条第 1 款：作出禁止集中决定或附加限制性条件决定两类情形择一成立，即触发及时向社会公布的羁束义务。 -/
@[legal_model] def art36PublicationDuty : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 36 "1"
       "国务院反垄断执法机构应当将禁止经营者集中的决定或者对经营者集中附加限制性条件的决定，及时向社会公布。"
     methods := [.literal, .systematic]
     conclusion := "作出禁止集中决定或附加限制性条件决定两类情形择一成立，即触发及时向社会公布的羁束义务。"
     scopeNote := "「及时」的具体时限法条未明示，属外部核定事实，本模型不硬编码天数；两类决定均未成立时本条公布义务不触发。"
     externalFacts := ["是否作出禁止经营者集中决定、是否作出附加限制性条件决定、公布是否及时"] },
   fun prohibitionDecision conditionsDecision => prohibitionDecision.or conditionsDecision⟩

/-- 第 38 条第 1 款：外资并购或以其他方式参与经营者集中且涉及国家安全时，国家安全审查的并行义务成立。 -/
@[legal_model] def art38NationalSecurityReview : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_041", "2022-08-01"⟩ 38 "1"
       "对外资并购境内企业或者以其他方式参与经营者集中，涉及国家安全的，除依照本法规定进行经营者集中审查外，还应当按照国家有关规定进行国家安全审查。"
     methods := [.literal, .systematic]
     conclusion := "外资并购或以其他方式参与经营者集中且涉及国家安全时，国家安全审查的并行义务成立。"
     scopeNote := "国家安全审查与本法经营者集中审查为并存独立程序，前者不替代后者，后者亦不吸收前者；「按照国家有关规定」转致外部规范，本模型不臆造具体审查机关与程序。"
     externalFacts := ["是否属于外资并购境内企业或以其他方式参与经营者集中、是否涉及国家安全、国家有关规定的具体内容"] },
   fun foreignParticipation nationalSecurity => foreignParticipation.and nationalSecurity⟩

/-- 第22条第1款禁令成立的充要条件：支配地位成立，且第（一）、（七）项行为成立（不论正当理由取值）或第（二）至（六）项行为成立且无正当理由。 -/
theorem art22_abuse_bar_iff
    (dominance unconditionalAbuse justificationDefensibleAbuse justification : FactStatus) :
    art22AbuseBar.expected dominance unconditionalAbuse justificationDefensibleAbuse justification = .established ↔
      dominance = .established ∧
        (unconditionalAbuse = .established ∨
          (justificationDefensibleAbuse = .established ∧ justification = .negated)) := by
  cases dominance <;> cases unconditionalAbuse <;> cases justificationDefensibleAbuse <;> cases justification <;> decide

/-- 第22条第1款禁令明确不触发的充要条件：支配地位被否定，或第（一）、（七）项被否定且第（二）至（六）项被否定或有正当理由；第（一）、（七）项不因正当理由成立而被否定。 -/
theorem art22_abuse_bar_negated_iff
    (dominance unconditionalAbuse justificationDefensibleAbuse justification : FactStatus) :
    art22AbuseBar.expected dominance unconditionalAbuse justificationDefensibleAbuse justification = .negated ↔
      dominance = .negated ∨
        (unconditionalAbuse = .negated ∧
          (justificationDefensibleAbuse = .negated ∨ justification = .established)) := by
  cases dominance <;> cases unconditionalAbuse <;> cases justificationDefensibleAbuse <;> cases justification <;> decide

/-- 第22条第2款禁令成立的充要条件：支配地位与平台手段成立，且第（一）、（七）项行为成立或第（二）至（六）项行为成立且无正当理由。 -/
theorem art22_algorithm_bar_iff
    (dominance platformUse unconditionalAbuse justificationDefensibleAbuse justification : FactStatus) :
    art22AlgorithmBar.expected dominance platformUse unconditionalAbuse justificationDefensibleAbuse justification = .established ↔
      dominance = .established ∧ platformUse = .established ∧
        (unconditionalAbuse = .established ∨
          (justificationDefensibleAbuse = .established ∧ justification = .negated)) := by
  cases dominance <;> cases platformUse <;> cases unconditionalAbuse <;> cases justificationDefensibleAbuse <;> cases justification <;> decide

/-- 第22条第2款禁令明确不触发的充要条件：支配地位或平台手段被否定，或第（一）、（七）项被否定且第（二）至（六）项被否定或有正当理由；未核事实保持未定不塌缩。 -/
theorem art22_algorithm_bar_negated_iff
    (dominance platformUse unconditionalAbuse justificationDefensibleAbuse justification : FactStatus) :
    art22AlgorithmBar.expected dominance platformUse unconditionalAbuse justificationDefensibleAbuse justification = .negated ↔
      dominance = .negated ∨ platformUse = .negated ∨
        (unconditionalAbuse = .negated ∧
          (justificationDefensibleAbuse = .negated ∨ justification = .established)) := by
  cases dominance <;> cases platformUse <;> cases unconditionalAbuse <;> cases justificationDefensibleAbuse <;> cases justification <;> decide

/-- 第22条第（一）、（七）项与第（二）至（六）项对照：正当理由成立时，第（一）、（七）项仍触发第1、2款禁令，第（二）至（六）项则不触发；正当理由未核时保持未定。 -/
theorem art22_item1_vs_item2_justification_contrast :
    art22AbuseBar.expected .established .established .negated .established = .established ∧
    art22AbuseBar.expected .established .negated .established .established = .negated ∧
    art22AbuseBar.expected .established .negated .established .undetermined = .undetermined ∧
    art22AlgorithmBar.expected .established .established .established .negated .established = .established ∧
    art22AlgorithmBar.expected .established .established .negated .established .established = .negated ∧
    art22AlgorithmBar.expected .established .established .negated .established .undetermined = .undetermined := by
  decide

/-- 第22条第3款两项能力为择一关系：相关市场已核定时，任一能力成立即满足定义要件。 -/
theorem art22_dominance_or_dominant (relevantMarket controlConditions entryBarrier : FactStatus) :
    art22DominanceDefinition.expected relevantMarket controlConditions entryBarrier = .established ↔
      relevantMarket = .established ∧ (controlConditions = .established ∨ entryBarrier = .established) := by
  cases relevantMarket <;> cases controlConditions <;> cases entryBarrier <;> decide

/-- 第23条五项核心依据因素中任一项明确未纳入，则依据门控被否定；未核因素不视为已纳入。 -/
theorem art23_bases_fail_closed (shareCompetition controlCapacity financialTech dependence entryDifficulty : FactStatus) :
    art23StatutoryBases.expected shareCompetition controlCapacity financialTech dependence entryDifficulty = .negated ↔
      shareCompetition = .negated ∨ controlCapacity = .negated ∨ financialTech = .negated ∨ dependence = .negated ∨ entryDifficulty = .negated := by
  cases shareCompetition <;> cases controlCapacity <;> cases financialTech <;> cases dependence <;> cases entryDifficulty <;> decide

/-- 单个经营者份额恰为二分之一时第（一）项推定条件成立，低于二分之一时不成立，分母为零或份额未核时未定。 -/
theorem art24_single_half_boundary :
    art24SingleHalf.expected 1 2 .established = .established ∧
    art24SingleHalf.expected 1 3 .established = .negated ∧
    art24SingleHalf.expected 1 0 .established = .undetermined ∧
    art24SingleHalf.expected 1 2 .undetermined = .undetermined := by
  decide

/-- 两个经营者合计份额恰为三分之二时第（二）项推定条件成立，低于三分之二时不成立。 -/
theorem art24_pair_two_thirds_boundary :
    art24PairTwoThirds.expected 2 3 .established = .established ∧
    art24PairTwoThirds.expected 1 2 .established = .negated ∧
    art24PairTwoThirds.expected 2 3 .undetermined = .undetermined := by
  decide

/-- 三个经营者合计份额恰为四分之三时第（三）项推定条件成立，低于四分之三时不成立。 -/
theorem art24_triple_three_quarters_boundary :
    art24TripleThreeQuarters.expected 3 4 .established = .established ∧
    art24TripleThreeQuarters.expected 2 3 .established = .negated ∧
    art24TripleThreeQuarters.expected 0 0 .established = .undetermined := by
  decide

/-- 第24条第2款在份额不低于十分之一、情形不符或数据未核时一律保持未定，不反推为应当推定。 -/
theorem art24_small_share_no_reverse_inference (pairOrTriple shareKnown : FactStatus) (shareNum shareDen : Nat) :
    art24SmallShareExclusion.expected pairOrTriple shareNum shareDen shareKnown = .established →
      pairOrTriple = .established ∧ shareKnown = .established ∧ shareDen ≠ 0 ∧ 10 * shareNum < shareDen := by
  cases pairOrTriple <;> cases shareKnown <;> simp [art24SmallShareExclusion] <;> by_cases h0 : shareDen = 0 <;> by_cases h1 : 10 * shareNum < shareDen <;> simp [h0, h1]

/-- 第24条第3款「不应当认定」成立的充要条件为已被推定且有证据证明不具有支配地位。 -/
theorem art24_rebuttal_iff (presumed rebuttalEvidence : FactStatus) :
    art24Rebuttal.expected presumed rebuttalEvidence = .established ↔
      presumed = .established ∧ rebuttalEvidence = .established := by
  cases presumed <;> cases rebuttalEvidence <;> decide

/-- 第25条三种经营者集中情形为析取主导，任一项成立即构成集中，三项均否定才不构成。 -/
theorem art25_concentration_iff (merger equityOrAssetControl contractInfluence : FactStatus) :
    art25ConcentrationForm.expected merger equityOrAssetControl contractInfluence = .established ↔
      merger = .established ∨ equityOrAssetControl = .established ∨ contractInfluence = .established := by
  cases merger <;> cases equityOrAssetControl <;> cases contractInfluence <;> decide

/-- 第27条「百分之五十以上」含本数，两条持股例外路径择一即满足可以不申报条件，均否定才否定豁免。 -/
theorem art27_half_inclusive_and_exemption :
    art27SingleControllerShare.expected 1 2 .established = .established ∧
    art27SingleControllerShare.expected 1 3 .established = .negated ∧
    art27CommonOwnerShare.expected 1 2 .established = .established ∧
    art27CommonOwnerShare.expected 1 3 .established = .negated ∧
    art27ExemptionPermission.expected .established .negated = .established ∧
    art27ExemptionPermission.expected .negated .negated = .negated := by
  decide

/-- 两条持股路径均未核定时，第27条豁免状态保持未定，不编码为必须申报。 -/
theorem art27_undetermined_no_exemption_inference :
    art27ExemptionPermission.expected .undetermined .negated = .undetermined ∧
    art27CommonOwnerShare.expected 1 2 .undetermined = .undetermined := by
  decide

/-- 第28条第1款四项列明材料中任一项明确未提交即否定完整申报要求，未核项保持未定。 -/
theorem art28_materials_fail_closed (application impactStatement agreement auditedReport : FactStatus) :
    art28FilingMaterials.expected application impactStatement agreement auditedReport = .negated ↔
      application = .negated ∨ impactStatement = .negated ∨ agreement = .negated ∨ auditedReport = .negated := by
  cases application <;> cases impactStatement <;> cases agreement <;> cases auditedReport <;> decide

/-- 申报书四项法定载明事项中任一项明确缺失即否定第28条第2款要求。 -/
theorem art28_content_fail_closed (participantNames addresses businessScopes plannedDate : FactStatus) :
    art28ApplicationContent.expected participantNames addresses businessScopes plannedDate = .negated ↔
      participantNames = .negated ∨ addresses = .negated ∨ businessScopes = .negated ∨ plannedDate = .negated := by
  cases participantNames <;> cases addresses <;> cases businessScopes <;> cases plannedDate <;> decide

/-- 第29条「视为未申报」成立的充要条件为材料不完备且逾期未补交。 -/
theorem art29_deemed_unfiled_iff (incomplete overdue : FactStatus) :
    art29DeemedUnfiled.expected incomplete overdue = .established ↔
      incomplete = .established ∧ overdue = .established := by
  cases incomplete <;> cases overdue <;> decide

/-- 第30条初步审查三十日期限在完整材料已收到且经过日数不超过三十时成立，第三十一日不成立。 -/
theorem art30_thirty_day_window :
    art30WithinThirtyDays.expected .established 30 = .established ∧
    art30WithinThirtyDays.expected .established 31 = .negated ∧
    art30WithinThirtyDays.expected .undetermined 10 = .undetermined := by
  decide

/-- 第30条第1款实施禁令成立的充要条件为完整申报已进入初步审查且决定尚未作出。 -/
theorem art30_pre_decision_bar_iff (completeFiling pendingDecision : FactStatus) :
    art30PreDecisionBar.expected completeFiling pendingDecision = .established ↔
      completeFiling = .established ∧ pendingDecision = .established := by
  cases completeFiling <;> cases pendingDecision <;> decide

/-- 第30条第2款「可以实施集中」为两条路径析取主导，任一成立即授权实施。 -/
theorem art30_clearance_iff (noFurtherReview overdue : FactStatus) :
    art30Clearance.expected noFurtherReview overdue = .established ↔
      noFurtherReview = .established ∨ overdue = .established := by
  cases noFurtherReview <;> cases overdue <;> decide

/-- 第31条进一步审查期限边界见证：未延长时以九十日为界；依法延长 30 日时第 100、120 日仍在期限内、第 121 日超期；延长满 60 日时第 91、150 日仍在期限内、第 151 日超期；延长期超过 60 日不合法。 -/
theorem art31_review_window :
    art31FurtherReviewWindow.expected .established 90 0 = .established ∧
    art31FurtherReviewWindow.expected .established 91 0 = .negated ∧
    art31FurtherReviewWindow.expected .established 100 30 = .established ∧
    art31FurtherReviewWindow.expected .established 120 30 = .established ∧
    art31FurtherReviewWindow.expected .established 121 30 = .negated ∧
    art31FurtherReviewWindow.expected .established 91 60 = .established ∧
    art31FurtherReviewWindow.expected .established 150 60 = .established ∧
    art31FurtherReviewWindow.expected .established 151 60 = .negated ∧
    art31FurtherReviewWindow.expected .established 0 61 = .negated ∧
    art31FurtherReviewWindow.expected .undetermined 10 0 = .undetermined := by
  decide

/-- 第31条进一步审查期限在法定窗口内的全称充要条件：已决定进一步审查、延长期不超过 60 日且经过日数不超过 90 + extensionDays。 -/
theorem art31_review_window_iff (furtherReview : FactStatus) (elapsedDays extensionDays : Nat) :
    art31FurtherReviewWindow.expected furtherReview elapsedDays extensionDays = .established ↔
      furtherReview = .established ∧ extensionDays ≤ 60 ∧ elapsedDays ≤ 90 + extensionDays := by
  cases furtherReview <;> simp [art31FurtherReviewWindow] <;> by_cases h1 : extensionDays ≤ 60 <;> by_cases h2 : elapsedDays ≤ 90 + extensionDays <;> simp [h1, h2]

/-- 第31条进一步审查期限超界或延长期越权的全称充要条件。 -/
theorem art31_review_window_negated_iff (furtherReview : FactStatus) (elapsedDays extensionDays : Nat) :
    art31FurtherReviewWindow.expected furtherReview elapsedDays extensionDays = .negated ↔
      furtherReview = .established ∧ (extensionDays > 60 ∨ elapsedDays > 90 + extensionDays) := by
  cases furtherReview <;> simp [art31FurtherReviewWindow]
  by_cases h1 : extensionDays ≤ 60
  · by_cases h2 : elapsedDays ≤ 90 + extensionDays
    · simp [h1]; omega
    · simp [h1]; omega
  · simp [h1]; omega

/-- 第31条审查期间禁令成立的充要条件为已进入进一步审查且仍处于审查期间。 -/
theorem art31_review_period_bar_iff (furtherReview underReview : FactStatus) :
    art31ReviewPeriodBar.expected furtherReview underReview = .established ↔
      furtherReview = .established ∧ underReview = .established := by
  cases furtherReview <;> cases underReview <;> decide

/-- 第31条第2款三类延长事由为析取主导，任一成立即满足延长法定事由；但「可以延长」非羁束义务。 -/
theorem art31_extension_iff (consent inaccurate changed : FactStatus) :
    art31ExtensionGrounds.expected consent inaccurate changed = .established ↔
      consent = .established ∨ inaccurate = .established ∨ changed = .established := by
  cases consent <;> cases inaccurate <;> cases changed <;> decide

/-- 第31条第3款「可以实施集中」成立的充要条件为审查逾期且执法机构尚未作出决定。 -/
theorem art31_clearance_iff (overdue decisionMade : FactStatus) :
    art31Clearance.expected overdue decisionMade = .established ↔
      overdue = .established ∧ decisionMade = .negated := by
  cases overdue <;> cases decisionMade <;> decide

/-- 第32条第1款三类中止事由全称充要条件：第（二）项须重大新情况新事实与不经核实致审查无法进行同时成立，第（三）项须限制性条件评估与经营者中止请求同时成立。 -/
theorem art32_suspension_third_ground_conjunction
    (missingMaterials newFacts reviewImpossibleWithoutVerification conditionEvaluation suspensionRequest : FactStatus) :
    art32SuspensionGrounds.expected missingMaterials newFacts reviewImpossibleWithoutVerification conditionEvaluation suspensionRequest = .established ↔
      missingMaterials = .established ∨
        (newFacts = .established ∧ reviewImpossibleWithoutVerification = .established) ∨
        (conditionEvaluation = .established ∧ suspensionRequest = .established) := by
  cases missingMaterials <;> cases newFacts <;> cases reviewImpossibleWithoutVerification <;> cases conditionEvaluation <;> cases suspensionRequest <;> decide

/-- 第32条第（二）项对照：仅有重大新情况新事实但仍可继续审查时（其他事由否定）不触发中止；是否致审查无法进行未核时保持未定。 -/
theorem art32_suspension_second_ground_requires_impossibility :
    art32SuspensionGrounds.expected .negated .established .negated .negated .negated = .negated ∧
    art32SuspensionGrounds.expected .negated .established .undetermined .negated .negated = .undetermined ∧
    art32SuspensionGrounds.expected .negated .established .established .negated .negated = .established := by
  decide

/-- 第32条第2款审查期限继续计算义务成立的充要条件为已中止且中止情形已消除。 -/
theorem art32_clock_resumption_iff (suspended causeRemoved : FactStatus) :
    art32ClockResumption.expected suspended causeRemoved = .established ↔
      suspended = .established ∧ causeRemoved = .established := by
  cases suspended <;> cases causeRemoved <;> decide

/-- 第33条五项核心考量因素中任一项明确未纳入即否定完整考量门控。 -/
theorem art33_factors_fail_closed (shareControl concentration entryTech consumers nationalEconomy : FactStatus) :
    art33ReviewFactors.expected shareControl concentration entryTech consumers nationalEconomy = .negated ↔
      shareControl = .negated ∨ concentration = .negated ∨ entryTech = .negated ∨ consumers = .negated ∨ nationalEconomy = .negated := by
  cases shareControl <;> cases concentration <;> cases entryTech <;> cases consumers <;> cases nationalEconomy <;> decide

/-- 第34条前段羁束禁止义务成立的充要条件为排除限制竞争效果成立且但书证明未成立。 -/
theorem art34_duty_iff (anticompetitiveEffect publicInterestOverride : FactStatus) :
    art34ProhibitionDuty.expected anticompetitiveEffect publicInterestOverride = .established ↔
      anticompetitiveEffect = .established ∧ publicInterestOverride = .negated := by
  cases anticompetitiveEffect <;> cases publicInterestOverride <;> decide

/-- 第34条但书成立时羁束禁止义务解除而「可以不予禁止」授权成立，两者不等同于「应当不予禁止」。 -/
theorem art34_permission_discretion (anticompetitiveEffect netBenefit publicInterest publicInterestOverride : FactStatus) :
    art34NonProhibitionPermission.expected anticompetitiveEffect netBenefit publicInterest = .established ∧
    art34ProhibitionDuty.expected anticompetitiveEffect publicInterestOverride = .negated →
      (netBenefit = .established ∨ publicInterest = .established) ∧ publicInterestOverride = .established := by
  cases anticompetitiveEffect <;> cases netBenefit <;> cases publicInterest <;> cases publicInterestOverride <;> decide

/-- 第35条附加限制性条件以不予禁止决定为必要门控，未作出不予禁止决定时权限未定。 -/
theorem art35_conditions_fail_closed (notProhibited conditionNecessary : FactStatus) :
    art35ConditionalClearance.expected notProhibited conditionNecessary = .established ↔
      notProhibited = .established ∧ conditionNecessary = .established := by
  cases notProhibited <;> cases conditionNecessary <;> decide

/-- 第36条及时公布义务由禁止决定或附加限制性条件决定两类情形析取触发。 -/
theorem art36_publication_iff (prohibitionDecision conditionsDecision : FactStatus) :
    art36PublicationDuty.expected prohibitionDecision conditionsDecision = .established ↔
      prohibitionDecision = .established ∨ conditionsDecision = .established := by
  cases prohibitionDecision <;> cases conditionsDecision <;> decide

/-- 全部 31 个模型法源条号与对应法条逐字一致，未发生条号漂移。 -/
theorem source_provisions_verified :
    art22AbuseBar.provision.article = ArticleId.ordinary 22 ∧
    art22AlgorithmBar.provision.article = ArticleId.ordinary 22 ∧
    art22DominanceDefinition.provision.article = ArticleId.ordinary 22 ∧
    art23StatutoryBases.provision.article = ArticleId.ordinary 23 ∧
    art24SingleHalf.provision.article = ArticleId.ordinary 24 ∧
    art24PairTwoThirds.provision.article = ArticleId.ordinary 24 ∧
    art24TripleThreeQuarters.provision.article = ArticleId.ordinary 24 ∧
    art24SmallShareExclusion.provision.article = ArticleId.ordinary 24 ∧
    art24Rebuttal.provision.article = ArticleId.ordinary 24 ∧
    art25ConcentrationForm.provision.article = ArticleId.ordinary 25 ∧
    art27SingleControllerShare.provision.article = ArticleId.ordinary 27 ∧
    art27CommonOwnerShare.provision.article = ArticleId.ordinary 27 ∧
    art27ExemptionPermission.provision.article = ArticleId.ordinary 27 ∧
    art28FilingMaterials.provision.article = ArticleId.ordinary 28 ∧
    art28ApplicationContent.provision.article = ArticleId.ordinary 28 ∧
    art29DeemedUnfiled.provision.article = ArticleId.ordinary 29 ∧
    art30WithinThirtyDays.provision.article = ArticleId.ordinary 30 ∧
    art30PreDecisionBar.provision.article = ArticleId.ordinary 30 ∧
    art30Clearance.provision.article = ArticleId.ordinary 30 ∧
    art31FurtherReviewWindow.provision.article = ArticleId.ordinary 31 ∧
    art31ReviewPeriodBar.provision.article = ArticleId.ordinary 31 ∧
    art31ExtensionGrounds.provision.article = ArticleId.ordinary 31 ∧
    art31Clearance.provision.article = ArticleId.ordinary 31 ∧
    art32SuspensionGrounds.provision.article = ArticleId.ordinary 32 ∧
    art32ClockResumption.provision.article = ArticleId.ordinary 32 ∧
    art33ReviewFactors.provision.article = ArticleId.ordinary 33 ∧
    art34ProhibitionDuty.provision.article = ArticleId.ordinary 34 ∧
    art34NonProhibitionPermission.provision.article = ArticleId.ordinary 34 ∧
    art35ConditionalClearance.provision.article = ArticleId.ordinary 35 ∧
    art36PublicationDuty.provision.article = ArticleId.ordinary 36 ∧
    art38NationalSecurityReview.provision.article = ArticleId.ordinary 38 := by
  decide

/-- 第22条第3款两项能力均未核定时，支配地位定义要件保持未定，不塌缩为否定。 -/
theorem art22_dominance_undetermined :
    art22DominanceDefinition.expected .established .undetermined .undetermined = .undetermined := by
  decide

/-- 第24条第2款份额恰为十分之一时既非不足十分之一，也不反推为应当推定，保持未定。 -/
theorem art24_small_share_undetermined_when_not_below :
    art24SmallShareExclusion.expected .established 1 10 .established = .undetermined ∧
    art24SmallShareExclusion.expected .established 1 9 .established = .undetermined := by
  decide

/-- 第27条第（一）项持股数据未核定时保持未定，不塌缩为不满足豁免。 -/
theorem art27_single_controller_unverified_undetermined :
    art27SingleControllerShare.expected 1 2 .undetermined = .undetermined ∧
    art27CommonOwnerShare.expected 1 2 .undetermined = .undetermined := by
  decide

/-- 第38条国家安全审查义务与经营者集中构成事实分属独立判断，集中事实未核不影响国安审查并行义务成立。 -/
theorem art38_security_review_parallel :
    art38NationalSecurityReview.expected .established .established = .established ∧
    art38NationalSecurityReview.expected .established .negated = .negated ∧
    art25ConcentrationForm.expected .undetermined .undetermined .undetermined = .undetermined := by
  decide

end CnLaw.Semantics.Economic.MarketRegulation.AbuseAndConcentrationReview
