import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国刑法》证券、期货犯罪与非法支付结算、非法买卖外汇犯罪模型

主法源：《中华人民共和国刑法》（2023-12-29 第十四届全国人大常委会第七次会议《中华人民共和国刑法修正案（十二）》修正、
2024-03-01 施行现行有效文本，`cn_08_001`，版别 `"2024-03-01"`）第一编总则第30条、第45条、第99条及第二编分则
跨 PR 条款分工说明：第 191 条与 #2746（`GeneralProvisions/FinancialAndIpCrimes.lean`）存在条款交叉——
`FinancialAndIpCrimes.lean` 负责第 191 条洗钱罪一般构成与七类上游犯罪定罪量刑，本模块仅核验非法支付结算/外汇（第 225 条）与第 191 条竞合时的择一重处分流。
第三章第四节破坏金融管理秩序罪第180条（第1至4款）、第181条（第1至3款）、第182条（第1至2款，《刑法修正案（十一）》
七项操纵情形），第三章第八节扰乱市场秩序罪第225条（第3项、第4项）、第231条，并关联竞合条款第191条（洗钱罪）。

配套司法解释（均核验官方文号、施行日期与修订重公布版别）：
1. 《最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释》（原版文号
   `法释〔2012〕6号`，2012-06-01 施行；经 2026-07-24 发布的《最高人民法院、最高人民检察院关于修改〈最高人民法院、
   最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释〉的决定》《法释〔2026〕13号》
   修改并重新公布，自 `2026-07-27` 起施行；待登记标识 `fashi_2012_6`，修正重公布版别 `"2026-07-27"`；修改决定待登记
   标识 `fashi_2026_13`，版别 `"2026-07-27"`；第1条至第11条全文，含《证券法》第51条与《期货和衍生品法》第15条对接、
   第4/5条更新数额门槛、第6条第4款初步意向起算点及第9条从严阻却事由）；
2. 《最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释》（`法释〔2019〕10号`，
   `2019-07-01` 施行，待登记标识 `fashi_2019_10`，版别 `"2019-07-01"`，第1条至第12条）；
3. 《最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释》（`法释〔2019〕9号`，
   `2019-07-01` 施行，待登记标识 `fashi_2019_9`，版别 `"2019-07-01"`，第1条至第11条；明确保留并审计该解释第1条仍援引
   修十一前“刑法第一百八十二条第一款第四项”与现行第182条第1款七项序位的条文衔接滞后）；
4. 《最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释》
   （`法释〔2019〕1号`，`2019-02-01` 施行，待登记标识 `fashi_2019_1`，版别 `"2019-02-01"`，第1条至第12条）。

与上游 `CnLaw.Semantics.SecuritiesFunds.ProhibitedActs` 的分工边界：
本模块不重复建模《证券法》《证券投资基金法》项下行政禁止清单或基金关联交易表决程序，专注《刑法》及两高刑事司法解释
规定的刑事入罪门槛、升档阶梯、证据推定三层分离、无浮点整数交叉相乘比例、精确公历“二年内”期间、互斥防重复累计核算
与单位犯罪双罚制结构不对称。

主要核验模块与发现：
1. 三档自由刑整月闭区间（`0..60`、`60..120`、`60..180` 个月）、第99条本数包含、第45条单罪180个月上限与第225条
   相较第180/181(2)/182条的60个月上限差；比例罚金“一倍以上五倍以下”在零违法所得时的 `[0, 0]` 塌缩（no-hiding）与
   第181条定额罚金下限对照；基于 `CnLaw.Kernel.TimePeriod`（`Ymd.addYearsClamped? 2`）的精确公历二年期间。
2. 第180条第1款内幕交易、泄露内幕信息罪（2026-07-27 修正重公布版）：非法获取人员推定三层分离（推定前提可用性 /
   第9条阻却抗辩 / 最终综合认定，反证仅阻断推定而不强行改写最终综合认定为否定；最终认定未决时绝不入罪）、第9条2026年
   收紧的收购目的与合法书面计划但书、第6条第4款初步意向敏感期前移、第7/8/10条互斥防重复累计与未实际交易泄露人罚金基数、
   第4条一般与从重减半门槛及第5条无减半从重档的结构不对称（no-hiding）。
3. 第180条第4款利用未公开信息交易罪（老鼠仓，《法释〔2019〕10号》）：第7条第1款明文转致第180条第1款“情节特别严重”档位，
   无从重情节时证券成交额与期货保证金的完全无关性全称定理，以及拒绝混用第180条第1款与第180条第4款门槛的显式反例。
4. 第181条编造并传播虚假信息罪（单档 `0..60` 个月 + 定额罚金1万至10万元）与诱骗投资者买卖证券、期货合约罪（特殊主体门禁 +
   两档 `0..60`/`60..120` 个月 + 定额罚金1万至10万/2万至20万元）。
5. 第182条操纵证券、期货市场罪（《刑法修正案（十一）》七项行为 × 《法释〔2019〕9号》）：2019年解释援引“第四项”与修十一
   七项序位对照、无浮点整数交叉相乘（流通股 `≥10%`、累计成交量 `≥20%/≥50%`、撤单量 `≥50%` 及严格大于 `>2倍/>5倍` 限仓标准）、
   第9条第2款市场开市连续10个交易日与行为人连续交易日无关性、第5条实际控制账户第1至3项但书范围、第4条未设虚假申报撤单
   独立升档项的字面缺口（no-hiding）及第10条新三板排除范围。
6. 第225条第3、4项非法支付结算与非法买卖外汇罪（《法释〔2019〕1号》）：支付结算归第3项与外汇买卖归第4项分流、第6条互斥防重
   累计核算、第7条违法所得难以确定时按经营数额千分之一折算对零违法所得罚金塌缩的缓释（及低于1000分时的整除归零）、第3/4条
   应当认定与可以认定的精确5倍升档阶梯及公历二年行政处罚窗口、第5条与第191条洗钱罪择一重跨档翻转。
7. 单位犯罪双罚制全景审计（第30条、第180条第2款、第181条第3款、第182条第2款、第231条）：第180条第4款无单位犯罪条款的
   法定缺位（no-hiding）、第180条第2款与第181条第3款直接责任人员在情节特别严重/特别恶劣下仍封顶五年且无个人罚金的60个月落差
   （no-hiding），对照第182条第2款与第231条全额转致自然人两档量刑与1:1同额标准，以及普通非责任人员全面排除。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.SecuritiesAndForeignExchangeCrimes

open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_auxiliary "三值逻辑析取确证充要引理"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取否定充要引理"]
private theorem or_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑合取确证充要引理"]
private theorem and_established_iff (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑合取否定充要引理"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑否定确证充要引理"]
private theorem not_established_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "布尔转三值确证充要引理"]
private theorem ofBool_established_iff (p : Prop) [Decidable p] :
    FactStatus.ofBool (decide p) = .established ↔ p := by
  by_cases hp : p <;> simp [FactStatus.ofBool, hp]

@[legal_auxiliary "布尔转三值否定充要引理"]
private theorem ofBool_negated_iff (p : Prop) [Decidable p] :
    FactStatus.ofBool (decide p) = .negated ↔ ¬p := by
  by_cases hp : p <;> simp [FactStatus.ofBool, hp]

/-! ## 一、自由刑整月幅度、比例罚金零违法所得塌缩与公历“二年内”期间 -/

/-- 本模块涵盖的证券期货、非法支付结算及非法买卖外汇犯罪三档自由刑幅度。 -/
@[legal_model, legal_non_action] inductive SecFxCustodialTier where
  /-- 五年以下有期徒刑或者拘役（0..60个月） -/
  | upToFiveYearsOrDetention
  /-- 五年以上十年以下有期徒刑（60..120个月） -/
  | fiveToTenYearsFixedTerm
  /-- 五年以上有期徒刑（依第45条单罪封顶15年，即60..180个月） -/
  | fiveYearsOrMoreFixedTerm
  deriving DecidableEq, Repr

@[legal_model] def secFxCustodialTiers : LegalModel (List SecFxCustodialTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "1"
        "证券、期货交易内幕信息的知情人员或者非法获取证券、期货交易内幕信息的人员，在涉及证券的发行，证券、期货交易或者其他对证券、期货交易价格有重大影响的信息尚未公开前，买入或者卖出该证券，或者从事与该内幕信息有关的期货交易，或者泄露该信息，或者明示、暗示他人从事上述交易活动，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处违法所得一倍以上五倍以下罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 225 "1"
        "违反国家规定，有下列非法经营行为之一，扰乱市场秩序，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上有期徒刑，并处违法所得一倍以上五倍以下罚金或者没收财产：\n（一）未经许可经营法律、行政法规规定的专营、专卖物品或者其他限制买卖的物品的；\n（二）买卖进出口许可证、进出口原产地证明以及其他法律、行政法规规定的经营许可证或者批准文件的；\n（三）未经国家有关主管部门批准非法经营证券、期货、保险业务的，或者非法从事资金支付结算业务的；\n（四）其他严重扰乱市场秩序的非法经营行为。",
        .relatedProvision, "第225条情节特别严重档为处五年以上有期徒刑，单罪上限依第45条为十五年。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
        "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。",
        .relatedProvision, "第45条确立单罪有期徒刑十五年（180个月）上限。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第180、181、182、225条涉及的自由刑分为五年以下有期徒刑或者拘役、五年以上十年以下有期徒刑、五年以上有期徒刑三档。"
     scopeNote := "自由刑以整月区间刻画，其中拘役法定刑期落入 `0..60` 个月基本档下端，第45条单罪有期徒刑封顶180个月。" },
   [.upToFiveYearsOrDetention, .fiveToTenYearsFixedTerm, .fiveYearsOrMoreFixedTerm]⟩

@[legal_model] def secFxCustodialTierMapping :
    LegalModel.EnumerationMapping secFxCustodialTiers :=
  { entries := [
      ("五年以下有期徒刑或者拘役", [.upToFiveYearsOrDetention]),
      ("五年以上十年以下有期徒刑", [.fiveToTenYearsFixedTerm]),
      ("五年以上有期徒刑", [.fiveYearsOrMoreFixedTerm])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 本模块涉及的八类财产刑配置（含单位责任人员无个人罚金、比例罚金、定额罚金、普通罚金与没收财产）。 -/
@[legal_model, legal_non_action] inductive SecFxPropertyPenaltyMode where
  /-- 无个人财产刑（第180条第2款、第181条第3款单位直接责任人员） -/
  | noPersonalPropertyPenalty
  /-- 并处或者单处违法所得一倍以上五倍以下罚金 -/
  | concurrentOrStandaloneProportional1To5x
  /-- 并处违法所得一倍以上五倍以下罚金 -/
  | mandatoryConcurrentProportional1To5x
  /-- 并处或者单处一万元以上十万元以下罚金 -/
  | concurrentOrStandaloneFixed10kTo100k
  /-- 并处二万元以上二十万元以下罚金 -/
  | mandatoryConcurrentFixed20kTo200k
  /-- 并处或者单处罚金 -/
  | concurrentOrStandaloneGeneralFine
  /-- 并处罚金 -/
  | mandatoryConcurrentGeneralFine
  /-- 并处违法所得一倍以上五倍以下罚金或者没收财产 -/
  | mandatoryProportional1To5xOrConfiscation
  deriving DecidableEq, Repr

@[legal_model] def secFxPropertyPenaltyModes : LegalModel (List SecFxPropertyPenaltyMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "2"
        "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处五年以下有期徒刑或者拘役。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "1"
        "证券、期货交易内幕信息的知情人员或者非法获取证券、期货交易内幕信息的人员，在涉及证券的发行，证券、期货交易或者其他对证券、期货交易价格有重大影响的信息尚未公开前，买入或者卖出该证券，或者从事与该内幕信息有关的期货交易，或者泄露该信息，或者明示、暗示他人从事上述交易活动，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处违法所得一倍以上五倍以下罚金。",
        .relatedProvision, "第180条第1款设比例罚金（并处或单处 / 必并处）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "2"
        "证券交易所、期货交易所、证券公司、期货经纪公司的从业人员，证券业协会、期货业协会或者证券期货监督管理部门的工作人员，故意提供虚假信息或者伪造、变造、销毁交易记录，诱骗投资者买卖证券、期货合约，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金；情节特别恶劣的，处五年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金。",
        .relatedProvision, "第181条第2款设定额罚金（1万至10万 / 2万至20万）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 182 "1"
        "有下列情形之一，操纵证券、期货市场，影响证券、期货交易价格或者证券、期货交易量，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处罚金：\n（一）单独或者合谋，集中资金优势、持股或者持仓优势或者利用信息优势联合或者连续买卖的；\n（二）与他人串通，以事先约定的时间、价格和方式相互进行证券、期货交易的；\n（三）在自己实际控制的帐户之间进行证券交易，或者以自己为交易对象，自买自卖期货合约的；\n（四）不以成交为目的，频繁或者大量申报买入、卖出证券、期货合约并撤销申报的；\n（五）利用虚假或者不确定的重大信息，诱导投资者进行证券、期货交易的；\n（六）对证券、证券发行人、期货交易标的公开作出评价、预测或者投资建议，同时进行反向证券交易或者相关期货交易的；\n（七）以其他方法操纵证券、期货市场的。",
        .relatedProvision, "第182条第1款设无明文倍比与定额的并处或单处罚金及必并处罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 225 "1"
        "违反国家规定，有下列非法经营行为之一，扰乱市场秩序，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上有期徒刑，并处违法所得一倍以上五倍以下罚金或者没收财产：\n（一）未经许可经营法律、行政法规规定的专营、专卖物品或者其他限制买卖的物品的；\n（二）买卖进出口许可证、进出口原产地证明以及其他法律、行政法规规定的经营许可证或者批准文件的；\n（三）未经国家有关主管部门批准非法经营证券、期货、保险业务的，或者非法从事资金支付结算业务的；\n（四）其他严重扰乱市场秩序的非法经营行为。",
        .relatedProvision, "第225条情节特别严重档并处比例罚金或者没收财产。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本模块覆盖的证券期货与非法经营犯罪在财产刑上分为无个人财产刑、比例罚金、定额罚金、普通罚金与比例罚金或没收财产八种形态。"
     scopeNote := "仅忠实登记各条款法定财产刑类型，不替代个案罚金裁量。" },
   [.noPersonalPropertyPenalty,
    .concurrentOrStandaloneProportional1To5x,
    .mandatoryConcurrentProportional1To5x,
    .concurrentOrStandaloneFixed10kTo100k,
    .mandatoryConcurrentFixed20kTo200k,
    .concurrentOrStandaloneGeneralFine,
    .mandatoryConcurrentGeneralFine,
    .mandatoryProportional1To5xOrConfiscation]⟩

@[legal_model] def secFxPropertyPenaltyModeMapping :
    LegalModel.EnumerationMapping secFxPropertyPenaltyModes :=
  { entries := [
      ("处五年以下有期徒刑或者拘役", [.noPersonalPropertyPenalty]),
      ("并处或者单处违法所得一倍以上", [.concurrentOrStandaloneProportional1To5x]),
      ("并处违法所得一倍以上五倍以下", [.mandatoryConcurrentProportional1To5x]),
      ("并处或者单处一万元以上十万元", [.concurrentOrStandaloneFixed10kTo100k]),
      ("并处二万元以上二十万元以下罚", [.mandatoryConcurrentFixed20kTo200k]),
      ("并处或者单处罚金", [.concurrentOrStandaloneGeneralFine]),
      ("并处罚金", [.mandatoryConcurrentGeneralFine]),
      ("五倍以下罚金或者没收财产", [.mandatoryProportional1To5xOrConfiscation])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 本模块涵盖的七个罪名与子罪项标识。 -/
@[legal_model, legal_non_action] inductive SecFxOffence where
  | insiderTradingOrTipping180p1
  | misuseUndisclosedInfo180p4
  | fabricateFalseInfo181p1
  | induceInvestors181p2
  | marketManipulation182p1
  | illegalPaymentSettlement225i3
  | illegalForeignExchange225i4
  deriving DecidableEq, Repr

@[legal_model] def secFxOffences : LegalModel (List SecFxOffence) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "4"
        "证券交易所、期货交易所、证券公司、期货经纪公司、基金管理公司、商业银行、保险公司等金融机构的从业人员以及有关监管部门或者行业协会的工作人员，利用因职务便利获取的内幕信息以外的其他未公开的信息，违反规定，从事与该信息相关的证券、期货交易活动，或者明示、暗示他人从事相关交易活动，情节严重的，依照第一款的规定处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "1"
        "证券、期货交易内幕信息的知情人员或者非法获取证券、期货交易内幕信息的人员，在涉及证券的发行，证券、期货交易或者其他对证券、期货交易价格有重大影响的信息尚未公开前，买入或者卖出该证券，或者从事与该内幕信息有关的期货交易，或者泄露该信息，或者明示、暗示他人从事上述交易活动，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处违法所得一倍以上五倍以下罚金。",
        .relatedProvision, "第180条第1款内幕交易、泄露内幕信息罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "1"
        "编造并且传播影响证券、期货交易的虚假信息，扰乱证券、期货交易市场，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金。",
        .relatedProvision, "第181条第1款编造并传播证券、期货交易虚假信息罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "2"
        "证券交易所、期货交易所、证券公司、期货经纪公司的从业人员，证券业协会、期货业协会或者证券期货监督管理部门的工作人员，故意提供虚假信息或者伪造、变造、销毁交易记录，诱骗投资者买卖证券、期货合约，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金；情节特别恶劣的，处五年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金。",
        .relatedProvision, "第181条第2款诱骗投资者买卖证券、期货合约罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 182 "1"
        "有下列情形之一，操纵证券、期货市场，影响证券、期货交易价格或者证券、期货交易量，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处罚金：\n（一）单独或者合谋，集中资金优势、持股或者持仓优势或者利用信息优势联合或者连续买卖的；\n（二）与他人串通，以事先约定的时间、价格和方式相互进行证券、期货交易的；\n（三）在自己实际控制的帐户之间进行证券交易，或者以自己为交易对象，自买自卖期货合约的；\n（四）不以成交为目的，频繁或者大量申报买入、卖出证券、期货合约并撤销申报的；\n（五）利用虚假或者不确定的重大信息，诱导投资者进行证券、期货交易的；\n（六）对证券、证券发行人、期货交易标的公开作出评价、预测或者投资建议，同时进行反向证券交易或者相关期货交易的；\n（七）以其他方法操纵证券、期货市场的。",
        .relatedProvision, "第182条第1款操纵证券、期货市场罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 225 "1"
        "违反国家规定，有下列非法经营行为之一，扰乱市场秩序，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上有期徒刑，并处违法所得一倍以上五倍以下罚金或者没收财产：\n（一）未经许可经营法律、行政法规规定的专营、专卖物品或者其他限制买卖的物品的；\n（二）买卖进出口许可证、进出口原产地证明以及其他法律、行政法规规定的经营许可证或者批准文件的；\n（三）未经国家有关主管部门批准非法经营证券、期货、保险业务的，或者非法从事资金支付结算业务的；\n（四）其他严重扰乱市场秩序的非法经营行为。",
        .relatedProvision, "第225条第3项非法从事资金支付结算业务与第4项兜底项（含非法买卖外汇）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "完整列举本模块建模的七类罪名或分项：内幕交易泄露内幕信息、利用未公开信息交易、编造传播虚假信息、诱骗投资者买卖、操纵证券期货市场、非法从事资金支付结算业务及第225条第4项非法买卖外汇。"
     scopeNote := "非法买卖外汇由《法释〔2019〕1号》第2条归入刑法第225条第4项，而非第3项。" },
   [.insiderTradingOrTipping180p1, .misuseUndisclosedInfo180p4,
    .fabricateFalseInfo181p1, .induceInvestors181p2,
    .marketManipulation182p1, .illegalPaymentSettlement225i3,
    .illegalForeignExchange225i4]⟩

@[legal_model] def secFxOffenceMapping : LegalModel.EnumerationMapping secFxOffences :=
  { entries := [
      ("内幕信息的知情人员", [.insiderTradingOrTipping180p1]),
      ("内幕信息以外的其他未公开的信", [.misuseUndisclosedInfo180p4]),
      ("编造并且传播影响证券、期货交", [.fabricateFalseInfo181p1]),
      ("诱骗投资者买卖证券、期货合约", [.induceInvestors181p2]),
      ("操纵证券、期货市场", [.marketManipulation182p1]),
      ("非法从事资金支付结算业务", [.illegalPaymentSettlement225i3]),
      ("其他严重扰乱市场秩序的非法经", [.illegalForeignExchange225i4])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 证券期货及支付结算外汇犯罪法定刑档位结果。 -/
@[legal_model] structure SecFxSentenceBand where
  offence : SecFxOffence
  custodialTier : SecFxCustodialTier
  propertyPenalty : SecFxPropertyPenaltyMode
  deriving DecidableEq, Repr

/-- 三档自由刑整月闭区间上下限（第45条单罪封顶180个月，第99条以上/以下包括本数）。 -/
@[legal_model] def secFxCustodialMonthBounds : LegalModel (SecFxCustodialTier → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
        "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "第99条规定刑法所称以上、以下、以内均包括本数。"⟩]
     methods := [.literal, .systematic]
     conclusion := "五年以下有期徒刑或拘役对应 `0..60` 个月，五年以上十年以下有期徒刑对应 `60..120` 个月，五年以上有期徒刑依第45条对应 `60..180` 个月。"
     scopeNote := "仅核算单罪法定自由刑整月边界，不涉及数罪并罚第69条合并上限。" },
   fun
     | .upToFiveYearsOrDetention => (0, 60)
     | .fiveToTenYearsFixedTerm => (60, 120)
     | .fiveYearsOrMoreFixedTerm => (60, 180)⟩

/-- 判断给定整月刑期是否落入指定自由刑档位的闭区间（含本数）。 -/
@[legal_model] def secFxMonthsWithinTier : LegalModel (SecFxCustodialTier → Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
        "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。",
        .relatedProvision, "第45条单罪有期徒刑上限180个月。"⟩]
     methods := [.literal]
     conclusion := "整月刑期 `m` 落入档位 `t` 当且仅当 `lo ≤ m ∧ m ≤ hi`（两端闭区间）。"
     scopeNote := "拘役与管制不拆分子区间，仅在 `0..60` 个月基本档内按整月边界核验。" },
   fun tier months =>
     let b := secFxCustodialMonthBounds.expected tier
     decide (b.1 ≤ months ∧ months ≤ b.2)⟩

/-- 第180条第1款与第225条“违法所得一倍以上五倍以下罚金”精确整数分上下限（含零违法所得 `[0, 0]` 塌缩）。 -/
@[legal_model] def proportionalFineBoundsFen : LegalModel (Nat → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "1"
        "证券、期货交易内幕信息的知情人员或者非法获取证券、期货交易内幕信息的人员，在涉及证券的发行，证券、期货交易或者其他对证券、期货交易价格有重大影响的信息尚未公开前，买入或者卖出该证券，或者从事与该内幕信息有关的期货交易，或者泄露该信息，或者明示、暗示他人从事上述交易活动，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处违法所得一倍以上五倍以下罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 225 "1"
        "违反国家规定，有下列非法经营行为之一，扰乱市场秩序，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上有期徒刑，并处违法所得一倍以上五倍以下罚金或者没收财产：\n（一）未经许可经营法律、行政法规规定的专营、专卖物品或者其他限制买卖的物品的；\n（二）买卖进出口许可证、进出口原产地证明以及其他法律、行政法规规定的经营许可证或者批准文件的；\n（三）未经国家有关主管部门批准非法经营证券、期货、保险业务的，或者非法从事资金支付结算业务的；\n（四）其他严重扰乱市场秩序的非法经营行为。",
        .relatedProvision, "第225条同样采用违法所得一倍以上五倍以下比例罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "倍比罚金闭区间包含一倍与五倍本数。"⟩]
     methods := [.literal]
     conclusion := "违法所得为 `g` 分时，法定比例罚金区间为 `[g, 5 * g]` 分；当行为人凭成交额、保证金或次数入罪而违法所得为 `0` 分时，字面倍比区间塌缩为 `[0, 0]`。"
     scopeNote := "不做司法填补或最低定额替代；《法释〔2019〕1号》第7条的千分之一折算另行独立建模。" },
   fun gainFen => (gainFen, 5 * gainFen)⟩

/-- 第181条定额罚金精确整数分上下限（基本档1万至10万元，第2款情节特别恶劣档2万至20万元）。 -/
@[legal_model] def art181FixedFineBoundsFen : LegalModel (Bool → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "2"
        "证券交易所、期货交易所、证券公司、期货经纪公司的从业人员，证券业协会、期货业协会或者证券期货监督管理部门的工作人员，故意提供虚假信息或者伪造、变造、销毁交易记录，诱骗投资者买卖证券、期货合约，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金；情节特别恶劣的，处五年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "1"
        "编造并且传播影响证券、期货交易的虚假信息，扰乱证券、期货交易市场，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金。",
        .relatedProvision, "第181条第1款同样设一万元以上十万元以下定额罚金。"⟩]
     methods := [.literal]
     conclusion := "第181条不依赖违法所得数额，定额罚金区间分别为 `1_000_000..10_000_000` 分与 `2_000_000..20_000_000` 分，不存在零违法所得塌缩。"
     scopeNote := "仅核算自然人（及未设减半）定额罚金区间；第181条第3款单位责任人员不适用个人罚金。" },
   fun isEspeciallyEgregious =>
     if isEspeciallyEgregious then (2_000_000, 20_000_000) else (1_000_000, 10_000_000)⟩

/-- 基于 `CnLaw.Kernel.TimePeriod` 的精确公历“二年内”期间判断（对年对日，兼容闰年二月末截断与日期合法性校验，拒绝固定730天近似）。 -/
@[legal_model] def withinTwoCalendarYears : LegalModel (Ymd × Ymd → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 3, "2"⟩,
        "非法经营数额在二百五十万元以上，或者违法所得数额在五万元以上，且具有下列情形之一的，可以认定为非法经营行为“情节严重”：\n（一）曾因非法从事资金支付结算业务或者非法买卖外汇犯罪行为受过刑事追究的；\n（二）二年内因非法从事资金支付结算业务或者非法买卖外汇违法行为受过行政处罚的；\n（三）拒不交代涉案资金去向或者拒不配合追缴工作，致使赃款无法追缴的；\n（四）造成其他严重后果的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 4, "2"⟩,
          "证券交易成交额在一百万元以上，或者期货交易占用保证金数额在五十万元以上，或者获利或避免损失数额在二十五万元以上，具有下列情形之一的，应当认定为刑法第一百八十条第一款规定的“情节严重”：\n（一）证券法、期货和衍生品法规定的内幕信息的知情人实施或者与他人共同实施内幕交易行为的；\n（二）以出售或变相出售内幕信息等方式，明示、暗示他人从事与该内幕信息有关交易的；\n（三）因证券、期货犯罪行为受过刑事追究的；\n（四）二年内因证券、期货违法行为受过行政处罚的；\n（五）造成其他严重后果的。"⟩,
        .relatedProvision, "《法释〔2012〕6号》（2026-07-27 修正版）第4条第1款第4项与第2款第4项均规定“二年内”期间。"⟩,
       ⟨⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
          "2019-07-01", 6, "1"⟩,
          "利用未公开信息交易，违法所得数额在五十万元以上，或者证券交易成交额在五百万元以上，或者期货交易占用保证金数额在一百万元以上，具有下列情形之一的，应当认定为刑法第一百八十条第四款规定的“情节严重”：\n（一）以出售或者变相出售未公开信息等方式，明示、暗示他人从事相关交易活动的；\n（二）因证券、期货犯罪行为受过刑事追究的；\n（三）二年内因证券、期货违法行为受过行政处罚的；\n（四）造成恶劣社会影响或者其他严重后果的。"⟩,
        .relatedProvision, "《法释〔2019〕10号》第5条第2项与第6条第3项规定“二年内”期间。"⟩,
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 3, "1"⟩,
          "操纵证券、期货市场，违法所得数额在五十万元以上，具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节严重”：\n（一）发行人、上市公司及其董事、监事、高级管理人员、控股股东或者实际控制人实施操纵证券、期货市场行为的；\n（二）收购人、重大资产重组的交易对方及其董事、监事、高级管理人员、控股股东或者实际控制人实施操纵证券、期货市场行为的；\n（三）行为人明知操纵证券、期货市场行为被有关部门调查，仍继续实施的；\n（四）因操纵证券、期货市场行为受过刑事追究的；\n（五）二年内因操纵证券、期货市场行为受过行政处罚的；\n（六）在市场出现重大异常波动等特定时段操纵证券、期货市场的；\n（七）造成恶劣社会影响或者其他严重后果的。"⟩,
        .relatedProvision, "《法释〔2019〕9号》第3条第5项规定“二年内”期间。"⟩]
     methods := [.literal, .systematic]
     conclusion := "四部司法解释所称“二年内”统一使用公历精确期间 `Ymd.addYearsClamped? 2` 计算，要求起止日期合法、后日不早于前日且不超过前日加二年的对年对日（含闰年2月29日向非闰年2月28日截断）。"
     scopeNote := "日期非法或时序倒置一律 fail-closed 返回 `false`。" },
   fun dates =>
     match dates.1.addYearsClamped? 2 with
     | none => false
     | some exp =>
       dates.2.valid && dates.1.le dates.2 && dates.2.le exp⟩

/-- 定理1：全称刻画三档自由刑整月闭区间、第99条本数包含、第45条180个月单罪上限及第225条相较第180/181(2)/182条的60个月上限差。 -/
theorem art99_art45_secFxCustodialBounds_and_withinTier_iff :
    (∀ tier months,
      secFxMonthsWithinTier.expected tier months = true ↔
        match tier with
        | .upToFiveYearsOrDetention => months ≤ 60
        | .fiveToTenYearsFixedTerm => 60 ≤ months ∧ months ≤ 120
        | .fiveYearsOrMoreFixedTerm => 60 ≤ months ∧ months ≤ 180) ∧
    (secFxCustodialMonthBounds.expected .fiveYearsOrMoreFixedTerm).2 -
      (secFxCustodialMonthBounds.expected .fiveToTenYearsFixedTerm).2 = 60 ∧
    secFxMonthsWithinTier.expected .upToFiveYearsOrDetention 60 = true ∧
    secFxMonthsWithinTier.expected .upToFiveYearsOrDetention 61 = false ∧
    secFxMonthsWithinTier.expected .fiveToTenYearsFixedTerm 59 = false ∧
    secFxMonthsWithinTier.expected .fiveToTenYearsFixedTerm 60 = true ∧
    secFxMonthsWithinTier.expected .fiveToTenYearsFixedTerm 120 = true ∧
    secFxMonthsWithinTier.expected .fiveToTenYearsFixedTerm 121 = false ∧
    secFxMonthsWithinTier.expected .fiveYearsOrMoreFixedTerm 180 = true ∧
    secFxMonthsWithinTier.expected .fiveYearsOrMoreFixedTerm 181 = false := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro tier months
  cases tier <;> (simp only [secFxMonthsWithinTier, secFxCustodialMonthBounds]; erw [decide_eq_true_eq]; try simp)

/-- 定理2：全称刻画“违法所得一倍以上五倍以下罚金”区间及其在零违法所得时的 `[0, 0]` 塌缩（no-hiding），并与第181条定额罚金下限对照。 -/
theorem proportionalFine_1to5x_zeroGainCollapse_vs_art181_fixedFineFloor :
    (∀ gainFen, proportionalFineBoundsFen.expected gainFen = (gainFen, 5 * gainFen)) ∧
    (∀ gainFen, proportionalFineBoundsFen.expected gainFen = (0, 0) ↔ gainFen = 0) ∧
    proportionalFineBoundsFen.expected 0 = (0, 0) ∧
    proportionalFineBoundsFen.expected 1 = (1, 5) ∧
    (∀ isEgregious,
      0 < (art181FixedFineBoundsFen.expected isEgregious).1 ∧
      (art181FixedFineBoundsFen.expected isEgregious).1 <
        (art181FixedFineBoundsFen.expected isEgregious).2) ∧
    art181FixedFineBoundsFen.expected false = (1_000_000, 10_000_000) ∧
    art181FixedFineBoundsFen.expected true = (2_000_000, 20_000_000) := by
  refine ⟨?_, ?_, by decide, by decide, ?_, by decide, by decide⟩
  · intro gainFen
    rfl
  · intro gainFen
    simp [proportionalFineBoundsFen]
    omega
  · intro isEgregious
    cases isEgregious <;> decide

/-- 定理3：全称刻画公历“二年内”期间核验规则，并验证闰年跨度、非闰年对日边界、非法日期与时序倒置 fail-closed。 -/
theorem withinTwoCalendarYears_exactCalendar_leapYear_and_chronology_iff :
    (∀ d1 d2,
      withinTwoCalendarYears.expected (d1, d2) = true ↔
        ∃ exp, d1.addYearsClamped? 2 = some exp ∧
          d2.valid = true ∧ d1.le d2 = true ∧ d2.le exp = true) ∧
    withinTwoCalendarYears.expected (⟨2024, 2, 29⟩, ⟨2026, 2, 28⟩) = true ∧
    withinTwoCalendarYears.expected (⟨2024, 2, 29⟩, ⟨2026, 3, 1⟩) = false ∧
    withinTwoCalendarYears.expected (⟨2024, 3, 1⟩, ⟨2026, 3, 1⟩) = true ∧
    withinTwoCalendarYears.expected (⟨2024, 3, 1⟩, ⟨2026, 3, 2⟩) = false ∧
    withinTwoCalendarYears.expected (⟨2024, 3, 2⟩, ⟨2024, 3, 1⟩) = false ∧
    withinTwoCalendarYears.expected (⟨2025, 2, 29⟩, ⟨2026, 1, 1⟩) = false := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro d1 d2
  unfold withinTwoCalendarYears
  dsimp only
  cases h : d1.addYearsClamped? 2 with
  | none => simp
  | some exp => simp [Bool.and_eq_true, and_assoc]

/-! ## 二、第180条第1款 内幕交易、泄露内幕信息罪（《法释〔2012〕6号》2026-07-27 修正重公布版 `法释〔2026〕13号`） -/

/-- 2026-07-27 修正重公布版第1条：法定内幕信息知情人员的上位法依据（对接《证券法》第51条与《期货和衍生品法》第15条）。 -/
@[legal_model, legal_non_action] inductive InsiderStatutoryBasis where
  | securitiesLawArt51
  | futuresAndDerivativesLawArt15
  deriving DecidableEq, Repr

@[legal_model] def insiderStatutoryBases : LegalModel (List InsiderStatutoryBasis) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 1, "1"⟩,
        "下列人员应当认定为刑法第一百八十条第一款规定的“证券、期货交易内幕信息的知情人员”：\n（一）证券法第五十一条规定的内幕信息的知情人员；\n（二）期货和衍生品法第十五条规定的期货交易内幕信息的知情人员。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "3"
        "内幕信息、知情人员的范围，依照法律、行政法规的规定确定。",
        .relatedProvision, "刑法第180条第3款规定内幕信息与知情人员范围依法律、行政法规确定。"⟩,
       ⟨⟨⟨.pending "fashi_2026_13" "最高人民法院、最高人民检察院关于修改《最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释》的决定",
          "2026-07-27", 1, "1"⟩,
          "一、将第一条修改为：下列人员应当认定为刑法第一百八十条第一款规定的“证券、期货交易内幕信息的知情人员”：（一）证券法第五十一条规定的内幕信息的知情人员；（二）期货和衍生品法第十五条规定的期货交易内幕信息的知情人员。"⟩,
        .relatedProvision, "《法释〔2026〕13号》（2026-07-27 施行）将第1条更新对接至《证券法》第51条与《期货和衍生品法》第15条。"⟩]
     methods := [.literal, .systematic]
     conclusion := "2026-07-27 修正版第1条将证券、期货内幕信息知情人员分别转致《证券法》第51条与《期货和衍生品法》第15条。"
     scopeNote := "仅建模转致类别，具体知情人身份事实由上位法另行核实。" },
   [.securitiesLawArt51, .futuresAndDerivativesLawArt15]⟩

@[legal_model] def insiderStatutoryBasisMapping :
    LegalModel.EnumerationMapping insiderStatutoryBases :=
  { entries := [
      ("证券法第五十一条规定的内幕信", [.securitiesLawArt51]),
      ("期货和衍生品法第十五条规定的", [.futuresAndDerivativesLawArt15])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第2条：非法获取证券、期货交易内幕信息人员的三类认定路径。 -/
@[legal_model, legal_non_action] inductive IllegalAcquisitionChannel where
  | directImproperMeans
  | closeRelativeOrAssociateAbnormal
  | sensitivePeriodContactAbnormal
  deriving DecidableEq, Repr

@[legal_model] def illegalAcquisitionChannels : LegalModel (List IllegalAcquisitionChannel) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 2, "1"⟩,
        "具有下列行为的人员应当认定为刑法第一百八十条第一款规定的“非法获取证券、期货交易内幕信息的人员”：\n（一）利用窃取、骗取、套取、窃听、利诱、刺探或者私下交易等手段获取内幕信息的；\n（二）内幕信息知情人员的近亲属或者其他与内幕信息知情人员关系密切的人员，在内幕信息敏感期内，从事或者明示、暗示他人从事，或者泄露内幕信息导致他人从事与该内幕信息有关的证券、期货交易，相关交易行为明显异常，且无正当理由或者正当信息来源的；\n（三）在内幕信息敏感期内，与内幕信息知情人员联络、接触，从事或者明示、暗示他人从事，或者泄露内幕信息导致他人从事与该内幕信息有关的证券、期货交易，相关交易行为明显异常，且无正当理由或者正当信息来源的。"⟩
     methods := [.literal]
     conclusion := "非法获取内幕信息人员包括直接非法手段获取、近亲属或关系密切人员异常交易且无正当理由、以及敏感期内联络接触人员异常交易且无正当理由三类。"
     scopeNote := "第2、3项属司法推定路径，须与最终综合认定和阻却抗辩严格分层。" },
   [.directImproperMeans, .closeRelativeOrAssociateAbnormal, .sensitivePeriodContactAbnormal]⟩

@[legal_model] def illegalAcquisitionChannelMapping :
    LegalModel.EnumerationMapping illegalAcquisitionChannels :=
  { entries := [
      ("窃取、骗取、套取、窃听、利诱", [.directImproperMeans]),
      ("内幕信息知情人员的近亲属或者", [.closeRelativeOrAssociateAbnormal]),
      ("与内幕信息知情人员联络、接触", [.sensitivePeriodContactAbnormal])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第3条：认定“相关交易行为明显异常”的八项综合考量指标。 -/
@[legal_model, legal_non_action] inductive AbnormalTradingIndicator where
  | accountActionMatchesInfoTimeline
  | fundFlowMatchesInfoTimeline
  | tradeTimeMatchesInfoTimeline
  | tradeTimeMatchesLearningTime
  | departsFromTradingHabit
  | departsFromPublicFundamentals
  | fundLinkedToInsiderOrAcquirer
  | otherClearlyAbnormalTrading
  deriving DecidableEq, Repr

@[legal_model] def abnormalTradingIndicators : LegalModel (List AbnormalTradingIndicator) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 3, "1"⟩,
        "本解释第二条第二项、第三项规定的“相关交易行为明显异常”，要综合以下情形，从时间吻合程度、交易背离程度和利益关联程度等方面予以认定：\n（一）开户、销户、激活资金账户或者指定交易（托管）、撤销指定交易（转托管）的时间与该内幕信息形成、变化、公开时间基本一致的；\n（二）资金变化与该内幕信息形成、变化、公开时间基本一致的；\n（三）买入或者卖出与内幕信息有关的证券、期货合约时间与内幕信息的形成、变化和公开时间基本一致的；\n（四）买入或者卖出与内幕信息有关的证券、期货合约时间与获悉内幕信息的时间基本一致的；\n（五）买入或者卖出证券、期货合约行为明显与平时交易习惯不同的；\n（六）买入或者卖出证券、期货合约行为，或者集中持有证券、期货合约行为与该证券、期货公开信息反映的基本面明显背离的；\n（七）账户交易资金进出与该内幕信息知情人员或者非法获取人员有关联或者利害关系的；\n（八）其他交易行为明显异常情形。"⟩
     methods := [.literal]
     conclusion := "第3条从时间吻合、交易背离和利益关联三个维度列举八项“明显异常”综合考量情形。"
     scopeNote := "明显异常的综合评价结果作为外部事实 `FactStatus` 输入，不以单一指标机械替代综合认定。" },
   [.accountActionMatchesInfoTimeline, .fundFlowMatchesInfoTimeline,
    .tradeTimeMatchesInfoTimeline, .tradeTimeMatchesLearningTime,
    .departsFromTradingHabit, .departsFromPublicFundamentals,
    .fundLinkedToInsiderOrAcquirer, .otherClearlyAbnormalTrading]⟩

@[legal_model] def abnormalTradingIndicatorMapping :
    LegalModel.EnumerationMapping abnormalTradingIndicators :=
  { entries := [
      ("开户、销户、激活资金账户", [.accountActionMatchesInfoTimeline]),
      ("资金变化与该内幕信息形成", [.fundFlowMatchesInfoTimeline]),
      ("时间与内幕信息的形成、变化和", [.tradeTimeMatchesInfoTimeline]),
      ("时间与获悉内幕信息的时间基本", [.tradeTimeMatchesLearningTime]),
      ("明显与平时交易习惯不同的", [.departsFromTradingHabit]),
      ("公开信息反映的基本面明显背离", [.departsFromPublicFundamentals]),
      ("账户交易资金进出与该内幕信息", [.fundLinkedToInsiderOrAcquirer]),
      ("其他交易行为明显异常情形", [.otherClearlyAbnormalTrading])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 2026-07-27 修正版第9条：不属于刑法第180条第1款内幕交易的四类阻却事由。 -/
@[legal_model, legal_non_action] inductive InsiderExculpatoryGround where
  | fivePercentAcquisition
  | priorWrittenContractInstructionOrPlan
  | publiclyDisclosedByOthers
  | otherJustifiableReasonOrSource
  deriving DecidableEq, Repr

@[legal_model] def insiderExculpatoryGrounds : LegalModel (List InsiderExculpatoryGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 9, "1"⟩,
        "具有下列情形之一的，不属于刑法第一百八十条第一款规定的从事与内幕信息有关的证券、期货交易：\n（一）持有或者通过协议、其他安排与他人共同持有上市公司百分之五以上股份的自然人、法人、非法人组织收购该上市公司股份的，但交易行为明显不符合收购目的，且无正当理由的除外；\n（二）按照内幕信息形成之前或者知悉、获取内幕信息之前订立的有明确交易方式、数量、价格、时间等要素的书面合同、指令、计划从事相关证券、期货交易，且相关合同、指令、计划符合法律规定的；\n（三）依据已被他人公开披露的信息而交易的；\n（四）交易具有其他正当理由或者正当信息来源的。"⟩
     methods := [.literal]
     conclusion := "2026-07-27 修正版第9条规定四类内幕交易阻却事由，并在第1项增设“交易行为明显不符合收购目的且无正当理由的除外”、在第2项增设“明确要素且符合法律规定”的从严要件。"
     scopeNote := "第9条仅阻却内幕交易认定，不自动消灭存在独立直接证据的非法获取事实或单独泄露行为。" },
   [.fivePercentAcquisition, .priorWrittenContractInstructionOrPlan,
    .publiclyDisclosedByOthers, .otherJustifiableReasonOrSource]⟩

@[legal_model] def insiderExculpatoryGroundMapping :
    LegalModel.EnumerationMapping insiderExculpatoryGrounds :=
  { entries := [
      ("持有上市公司百分之五以上股份", [.fivePercentAcquisition]),
      ("订立的有明确交易方式、数量、", [.priorWrittenContractInstructionOrPlan]),
      ("依据已被他人公开披露的信息而", [.publiclyDisclosedByOthers]),
      ("交易具有其他正当理由或者正当", [.otherJustifiableReasonOrSource])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 2026-07-27 修正版第9条阻却事由核验输入事实（保留2026年收紧但书）。 -/
@[legal_model] structure InsiderExculpatoryFacts where
  /-- 第1项：是否属持有5%以上股份的收购人收购该上市公司股份 -/
  isFivePercentShareholderAcquiring : FactStatus
  /-- 第1项2026收紧但书：交易行为是否明显不符合收购目的 -/
  clearlyInconsistentWithAcquisitionPurpose : FactStatus
  /-- 第1项但书中的无正当理由审查：是否另具有正当理由 -/
  acquisitionHasJustifiableReason : FactStatus
  /-- 第2项：是否按形成或获悉前订立且具备明确要素的书面合同、指令、计划交易 -/
  followsPriorExplicitWrittenPlan : FactStatus
  /-- 第2项2026收紧要件：相关书面合同、指令、计划是否符合法律规定 -/
  writtenPlanCompliesWithLaw : FactStatus
  /-- 第3项：是否依据已被他人公开披露的信息交易 -/
  reliesOnPubliclyDisclosedInfo : FactStatus
  /-- 第4项：交易是否具有其他正当理由或正当信息来源 -/
  hasOtherJustifiableReasonOrSource : FactStatus
  deriving DecidableEq, Repr

/-- 核验2026-07-27修正版第9条内幕交易阻却抗辩是否成立（三值逻辑，未决事实不坍缩为否定）。 -/
@[legal_model] def evaluateArt9ExculpatoryDefense :
    LegalModel (InsiderExculpatoryFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 9, "1"⟩,
        "具有下列情形之一的，不属于刑法第一百八十条第一款规定的从事与内幕信息有关的证券、期货交易：\n（一）持有或者通过协议、其他安排与他人共同持有上市公司百分之五以上股份的自然人、法人、非法人组织收购该上市公司股份的，但交易行为明显不符合收购目的，且无正当理由的除外；\n（二）按照内幕信息形成之前或者知悉、获取内幕信息之前订立的有明确交易方式、数量、价格、时间等要素的书面合同、指令、计划从事相关证券、期货交易，且相关合同、指令、计划符合法律规定的；\n（三）依据已被他人公开披露的信息而交易的；\n（四）交易具有其他正当理由或者正当信息来源的。"⟩
     methods := [.literal]
     conclusion := "第1项须为5%以上持股收购且排除“明显不符合收购目的且无正当理由”；第2项须有事前明确要素书面计划且符合法律规定；第3、4项分别核验依据公开披露信息与其他正当理由或来源。"
     scopeNote := "采用强Kleene三值逻辑，任一要件未决时不误判为排除或定罪。" },
   fun f =>
     let item1Disqualified := f.clearlyInconsistentWithAcquisitionPurpose.and f.acquisitionHasJustifiableReason.not
     let item1 := f.isFivePercentShareholderAcquiring.and item1Disqualified.not
     let item2 := f.followsPriorExplicitWrittenPlan.and f.writtenPlanCompliesWithLaw
     let item3 := f.reliesOnPubliclyDisclosedInfo
     let item4 := f.hasOtherJustifiableReasonOrSource
     item1.or (item2.or (item3.or item4))⟩

/-- 2026-07-27 修正版第2、3、9条异常交易推定三层分离输入：将推定前提、反证阻却与最终综合认定明确解耦。 -/
@[legal_model] structure InsiderPresumptionLayerFacts where
  /-- 第2条第2、3项前置身份或行为：近亲属/关系密切人员，或在敏感期内与知情人员联络、接触 -/
  hasCloseRelationOrSensitiveContact : FactStatus
  /-- 处于内幕信息敏感期内 -/
  inSensitivePeriod : FactStatus
  /-- 第3条综合评判“相关交易行为明显异常” -/
  abnormalTradingEstablished : FactStatus
  /-- 第9条阻却抗辩事实（含第2条第2、3项“无正当理由或正当信息来源”审查） -/
  exculpatoryFacts : InsiderExculpatoryFacts
  /-- 独立综合认定结果（司法机关结合直接证据、推定与全案证据作出的最终认定，绝不由推定与反证自动覆盖） -/
  finalHolisticIllegalAcquisitionFinding : FactStatus
  deriving DecidableEq, Repr

/-- 异常交易推定三层分离评估输出。 -/
@[legal_model] structure InsiderPresumptionLayerAssessment where
  /-- 第一层：是否具备第2条第2、3项异常交易推定的可用前提（无反证阻断） -/
  presumptionBasisAvailable : Bool
  /-- 第二层：第9条阻却抗辩是否成立并阻断推定通道 -/
  rebuttalBlocksPresumption : Bool
  /-- 第三层：最终综合认定状态（保持输入独立性，反证不强行将其覆写为 `.negated`） -/
  finalHolisticFinding : FactStatus
  deriving DecidableEq, Repr

/-- 第2条第2、3项与第3、9条三层分离核验：反证仅阻断推定前提，不强行覆写最终综合认定；最终综合认定未决时下游绝不入罪。 -/
@[legal_model] def evaluateInsiderPresumptionLayers :
    LegalModel (InsiderPresumptionLayerFacts → InsiderPresumptionLayerAssessment) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 2, "1"⟩,
        "具有下列行为的人员应当认定为刑法第一百八十条第一款规定的“非法获取证券、期货交易内幕信息的人员”：\n（一）利用窃取、骗取、套取、窃听、利诱、刺探或者私下交易等手段获取内幕信息的；\n（二）内幕信息知情人员的近亲属或者其他与内幕信息知情人员关系密切的人员，在内幕信息敏感期内，从事或者明示、暗示他人从事，或者泄露内幕信息导致他人从事与该内幕信息有关的证券、期货交易，相关交易行为明显异常，且无正当理由或者正当信息来源的；\n（三）在内幕信息敏感期内，与内幕信息知情人员联络、接触，从事或者明示、暗示他人从事，或者泄露内幕信息导致他人从事与该内幕信息有关的证券、期货交易，相关交易行为明显异常，且无正当理由或者正当信息来源的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 3, "1"⟩,
          "本解释第二条第二项、第三项规定的“相关交易行为明显异常”，要综合以下情形，从时间吻合程度、交易背离程度和利益关联程度等方面予以认定：\n（一）开户、销户、激活资金账户或者指定交易（托管）、撤销指定交易（转托管）的时间与该内幕信息形成、变化、公开时间基本一致的；\n（二）资金变化与该内幕信息形成、变化、公开时间基本一致的；\n（三）买入或者卖出与内幕信息有关的证券、期货合约时间与内幕信息的形成、变化和公开时间基本一致的；\n（四）买入或者卖出与内幕信息有关的证券、期货合约时间与获悉内幕信息的时间基本一致的；\n（五）买入或者卖出证券、期货合约行为明显与平时交易习惯不同的；\n（六）买入或者卖出证券、期货合约行为，或者集中持有证券、期货合约行为与该证券、期货公开信息反映的基本面明显背离的；\n（七）账户交易资金进出与该内幕信息知情人员或者非法获取人员有关联或者利害关系的；\n（八）其他交易行为明显异常情形。"⟩,
        .relatedProvision, "第3条界定“相关交易行为明显异常”的综合考量因素。"⟩,
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 9, "1"⟩,
          "具有下列情形之一的，不属于刑法第一百八十条第一款规定的从事与内幕信息有关的证券、期货交易：\n（一）持有或者通过协议、其他安排与他人共同持有上市公司百分之五以上股份的自然人、法人、非法人组织收购该上市公司股份的，但交易行为明显不符合收购目的，且无正当理由的除外；\n（二）按照内幕信息形成之前或者知悉、获取内幕信息之前订立的有明确交易方式、数量、价格、时间等要素的书面合同、指令、计划从事相关证券、期货交易，且相关合同、指令、计划符合法律规定的；\n（三）依据已被他人公开披露的信息而交易的；\n（四）交易具有其他正当理由或者正当信息来源的。"⟩,
        .relatedProvision, "第9条阻却事由阻断第2条第2、3项异常交易推定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "严格分离推定前提可用性、阻却抗辩效应与最终综合认定三层：推定前提仅在关系/联络、敏感期、明显异常均确证且第9条阻却抗辩确证为否定时可用；阻却抗辩成立即阻断推定，但绝不强制把最终综合认定改为 `.negated`。"
     scopeNote := "下游入罪仅消费最终综合认定 `finalHolisticFinding`，绝不以 `presumptionBasisAvailable` 直接定罪。" },
   fun f =>
     let defense := evaluateArt9ExculpatoryDefense.expected f.exculpatoryFacts
     let rebuttalBlocks := decide (defense = .established)
     let basisAvail :=
       decide (f.hasCloseRelationOrSensitiveContact = .established ∧
               f.inSensitivePeriod = .established ∧
               f.abnormalTradingEstablished = .established ∧
               defense = .negated)
     { presumptionBasisAvailable := basisAvail
       rebuttalBlocksPresumption := rebuttalBlocks
       finalHolisticFinding := f.finalHolisticIllegalAcquisitionFinding }⟩

/-- 2026-07-27 修正版第6条：内幕信息形成之时的三类法定触发点（含第4款2026新增关键主体“初步意向”前移规则）。 -/
@[legal_model, legal_non_action] inductive SensitivePeriodStartTrigger where
  | statutoryMajorEventOrPolicyTime
  | formalMotionPlanningDecisionOrExecution
  | keyActorPreliminaryIntention
  deriving DecidableEq, Repr

@[legal_model] def sensitivePeriodStartTriggers : LegalModel (List SensitivePeriodStartTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 6, "4"⟩,
        "控股股东、实际控制人或者相关决策人员向关系密切人员透露形成内幕信息初步意向的时间，或者根据该初步意向进行相关交易的时间，应当视为动议的初始时间。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 6, "2"⟩,
          "证券法第八十条第二款、第八十一条第二款所列“重大事件”的发生时间，期货和衍生品法第十四条第二款规定的“政策”、“决定”等的形成时间，应当认定为内幕信息的形成之时。"⟩,
        .relatedProvision, "第6条第2款规定法定重大事件发生时间或期货政策决定形成时间。"⟩,
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 6, "3"⟩,
          "影响内幕信息形成的动议、筹划、决策或者执行人员，其动议、筹划、决策或者执行初始时间，应当认定为内幕信息的形成之时。"⟩,
        .relatedProvision, "第6条第3款规定动议、筹划、决策或执行初始时间。"⟩]
     methods := [.literal]
     conclusion := "2026-07-27修正版第6条除保留法定重大事件/政策形成时间及正式动议筹划决策执行时间外，第4款新增控股股东、实际控制人或相关决策人员向关系密切人员透露初步意向或据此交易的时间视为动议初始时间。"
     scopeNote := "内幕信息公开以国务院证券、期货监督管理机构指定的报刊、网站等媒体披露为准。" },
   [.statutoryMajorEventOrPolicyTime, .formalMotionPlanningDecisionOrExecution,
    .keyActorPreliminaryIntention]⟩

@[legal_model] def sensitivePeriodStartTriggerMapping :
    LegalModel.EnumerationMapping sensitivePeriodStartTriggers :=
  { entries := [
      ("重大事件”的发生时间", [.statutoryMajorEventOrPolicyTime]),
      ("动议、筹划、决策或者执行初始", [.formalMotionPlanningDecisionOrExecution]),
      ("形成内幕信息初步意向的时间", [.keyActorPreliminaryIntention])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第6条内幕信息敏感期起点与公开状态输入。 -/
@[legal_model] structure SensitivePeriodStartFacts where
  /-- 是否属于控股股东、实际控制人或者相关决策人员 -/
  isKeyDecisionActor : Bool
  /-- 关键主体是否向关系密切人员透露初步意向或根据初步意向交易（2026第6条第4款） -/
  disclosedOrTradedOnPreliminaryIntention : Bool
  /-- 是否已进入正式动议、筹划、决策或者执行初始阶段（第6条第3款） -/
  formalMotionStarted : Bool
  /-- 法定重大事件或期货政策决定是否已发生/形成（第6条第2款） -/
  statutoryEventOrPolicyFormed : Bool
  /-- 是否已在国务院证券、期货监督管理机构指定的报刊、网站等媒体公开披露（第6条第5款） -/
  officiallyDisclosedInDesignatedMedia : Bool
  deriving DecidableEq, Repr

/-- 核验2026-07-27修正版第6条内幕信息是否处于敏感期内及最早触发类型。 -/
@[legal_model] def evaluateArt6SensitivePeriod :
    LegalModel (SensitivePeriodStartFacts → Option SensitivePeriodStartTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 6, "1"⟩,
        "本解释所称“内幕信息敏感期”是指内幕信息自形成至公开的期间。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 6, "4"⟩,
          "控股股东、实际控制人或者相关决策人员向关系密切人员透露形成内幕信息初步意向的时间，或者根据该初步意向进行相关交易的时间，应当视为动议的初始时间。"⟩,
        .relatedProvision, "第6条第4款仅适用于控股股东、实际控制人或相关决策人员。"⟩,
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 6, "5"⟩,
          "内幕信息的公开，是指内幕信息在国务院证券、期货监督管理机构指定的报刊、网站等媒体披露。"⟩,
        .relatedProvision, "第6条第5款界定内幕信息公开终点。"⟩]
     methods := [.literal]
     conclusion := "未在指定媒体公开前，关键主体透露初步意向或据此交易、正式动议筹划决策执行、或法定重大事件/政策形成任一触发，即进入内幕信息敏感期；非关键主体的初步意向不触发第6条第4款前移。"
     scopeNote := "已依法在指定媒体公开披露后，敏感期终止，返回 `none`。" },
   fun f =>
     if f.officiallyDisclosedInDesignatedMedia then none
     else if f.isKeyDecisionActor && f.disclosedOrTradedOnPreliminaryIntention then
       some .keyActorPreliminaryIntention
     else if f.formalMotionStarted then
       some .formalMotionPlanningDecisionOrExecution
     else if f.statutoryEventOrPolicyFormed then
       some .statutoryMajorEventOrPolicyTime
     else none⟩

/-- 2026-07-27 修正版第4条第2款：减半门槛（100万/50万/25万）配套的五项从重情节。 -/
@[legal_model, legal_non_action] inductive InsiderAggravatingFactor where
  | statutoryInsiderActor
  | sellingOrDisguisedSellingInfo
  | priorSecFuturesCriminalLiability
  | adminPenaltyWithinTwoYears
  | otherSeriousConsequence
  deriving DecidableEq, Repr

@[legal_model] def insiderAggravatingFactors : LegalModel (List InsiderAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 4, "2"⟩,
        "证券交易成交额在一百万元以上，或者期货交易占用保证金数额在五十万元以上，或者获利或避免损失数额在二十五万元以上，具有下列情形之一的，应当认定为刑法第一百八十条第一款规定的“情节严重”：\n（一）证券法、期货和衍生品法规定的内幕信息的知情人实施或者与他人共同实施内幕交易行为的；\n（二）以出售或变相出售内幕信息等方式，明示、暗示他人从事与该内幕信息有关交易的；\n（三）因证券、期货犯罪行为受过刑事追究的；\n（四）二年内因证券、期货违法行为受过行政处罚的；\n（五）造成其他严重后果的。"⟩
     methods := [.literal]
     conclusion := "2026-07-27 修正版第4条第2款列明五项从重情形，与50%减半数额（证券成交额100万元、期货保证金50万元、获利或避损25万元）结合认定“情节严重”。"
     scopeNote := "第5条“情节特别严重”未设对应的50%减半从重款项。" },
   [.statutoryInsiderActor, .sellingOrDisguisedSellingInfo,
    .priorSecFuturesCriminalLiability, .adminPenaltyWithinTwoYears,
    .otherSeriousConsequence]⟩

@[legal_model] def insiderAggravatingFactorMapping :
    LegalModel.EnumerationMapping insiderAggravatingFactors :=
  { entries := [
      ("内幕信息的知情人实施或者与他", [.statutoryInsiderActor]),
      ("以出售或变相出售内幕信息等方", [.sellingOrDisguisedSellingInfo]),
      ("因证券、期货犯罪行为受过刑事", [.priorSecFuturesCriminalLiability]),
      ("二年内因证券、期货违法行为受", [.adminPenaltyWithinTwoYears]),
      ("造成其他严重后果的", [.otherSeriousConsequence])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第7、8、10条互斥防重累计与罚金基数核算输入（显式区分未经处理数额与已受处理排除数额，以及已获利益与不含利益的避免损失）。 -/
@[legal_model] structure InsiderAccountingFacts where
  /-- 未经行政或刑事处理的累计证券交易成交额（分） -/
  untreatedSecuritiesVolumeFen : Nat
  /-- 已受行政或刑事处理的证券交易成交额（分，依第7条不计入累计） -/
  alreadyProcessedSecuritiesVolumeFen : Nat
  /-- 未经行政或刑事处理的累计期货占用保证金数额（分） -/
  untreatedFuturesMarginFen : Nat
  /-- 已受行政或刑事处理的期货占用保证金数额（分，依第7条不计入累计） -/
  alreadyProcessedFuturesMarginFen : Nat
  /-- 未经处理的实际所获利益（分，与避免损失互斥） -/
  untreatedProfitFen : Nat
  /-- 未经处理的避免损失（分，不含上述所获利益，防止重复计入） -/
  untreatedAvoidedLossExclProfitFen : Nat
  /-- 已受处理的违法所得（分，依第7条不计入累计） -/
  alreadyProcessedGainFen : Nat
  /-- 行为人是否实际从事内幕交易 -/
  actorActuallyTraded : Bool
  /-- 第10条第2款：行为人未实际交易时，因泄露获悉或被明示、暗示人员从事内幕交易的违法所得（分） -/
  tippeeIllegalGainFen : Nat
  deriving DecidableEq, Repr

/-- 第7、8、10条互斥防重累计结果：`(累计成交额, 累计保证金, 违法所得, 罚金计算基数)`。 -/
@[legal_model] def computeInsiderAccounting :
    LegalModel (InsiderAccountingFacts → Nat × Nat × Nat × Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 10, "1"⟩,
        "刑法第一百八十条第一款规定的“违法所得”，是指通过内幕交易行为所获利益或者避免的损失。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 7, "1"⟩,
          "二次以上实施内幕交易或者泄露内幕信息行为，未经行政处理或者刑事处理的，应当对相关交易数额依法累计计算。"⟩,
        .relatedProvision, "第7条仅累计未经行政处理或刑事处理的交易数额。"⟩,
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 10, "2"⟩,
          "内幕信息的泄露人员或者内幕交易的明示、暗示人员未实际从事内幕交易的，其罚金数额按照因泄露而获悉内幕信息人员或者被明示、暗示人员从事内幕交易的违法所得计算。"⟩,
        .relatedProvision, "第10条第2款确定未实际交易的泄露或明示暗示人员的罚金计算基数。"⟩,
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 8, "2"⟩,
          "构成共同犯罪的，按照共同犯罪行为人的成交总额、占用保证金总额、获利或者避免损失总额定罪处罚，但判处各被告人罚金的总额应掌握在获利或者避免损失总额的一倍以上五倍以下。"⟩,
        .relatedProvision, "第8条第2款规定共同犯罪总额定罪及各被告人罚金总额一至五倍上限。"⟩]
     methods := [.literal]
     conclusion := "累计成交额、保证金与违法所得仅计入未经行政或刑事处理的部分，获利与避免损失互斥相加防重；未实际交易的泄露或明示暗示人员按被泄露/被明示暗示人员的违法所得作为罚金基数。"
     scopeNote := "共同犯罪各被告人罚金总额同样通过 `proportionalFineBoundsFen` 约束在共同违法所得总额的一倍以上五倍以下。" },
   fun a =>
     let actorGain := a.untreatedProfitFen + a.untreatedAvoidedLossExclProfitFen
     let fineBase := if a.actorActuallyTraded then actorGain else a.tippeeIllegalGainFen
     (a.untreatedSecuritiesVolumeFen, a.untreatedFuturesMarginFen, actorGain, fineBase)⟩

/-- 第180条第1款（2026-07-27 修正重公布版）入罪与量刑完整输入。 -/
@[legal_model] structure Art180p1Facts where
  /-- 是否为法定知情人员（第1条）或直接非法手段获取人员（第2条第1项） -/
  isStatutoryInsiderOrDirectAcquirer : FactStatus
  /-- 第2条第2、3项异常交易推定三层输入（入罪仅消费其中的 `finalHolisticIllegalAcquisitionFinding`） -/
  presumptionLayer : InsiderPresumptionLayerFacts
  /-- 是否处于内幕信息敏感期内 -/
  inSensitivePeriod : FactStatus
  /-- 是否实施买入/卖出证券、从事期货交易、泄露信息或明示暗示他人交易行为 -/
  committedTradingOrTippingAct : FactStatus
  /-- 互斥累计交易数额与违法所得 -/
  accounting : InsiderAccountingFacts
  /-- 二年内从事内幕交易或泄露内幕信息次数 -/
  offenceCountInTwoYears : Nat
  /-- 二年内多次实施起止公历日期（精确公历二年核验） -/
  repeatOffenceDates : Ymd × Ymd
  /-- 明示、暗示从事相关交易的人数 -/
  tippedPersonsCount : Nat
  /-- 第4条第1款第6项：其他严重情节 -/
  otherSeriousCircumstance : FactStatus
  /-- 第5条第4项：其他特别严重情节 -/
  otherEspeciallySeriousCircumstance : FactStatus
  /-- 第4条第2款第1项：法定知情人实施或与他人共同实施内幕交易 -/
  aggStatutoryInsider : FactStatus
  /-- 第4条第2款第2项：以出售或变相出售内幕信息等方式明示、暗示他人交易 -/
  aggSellingInfo : FactStatus
  /-- 第4条第2款第3项：因证券、期货犯罪行为受过刑事追究 -/
  aggPriorCrime : FactStatus
  /-- 第4条第2款第4项：受过证券、期货行政处罚（与下述公历二年日期结合） -/
  aggPriorAdminPenalty : FactStatus
  /-- 第4条第2款第4项行政处罚与本案起止公历日期 -/
  adminPenaltyDates : Ymd × Ymd
  /-- 第4条第2款第5项：造成其他严重后果 -/
  aggOtherSeriousConsequence : FactStatus
  deriving DecidableEq, Repr

/-- 第180条第1款（2026-07-27修正版第4条）“情节严重”核验。 -/
@[legal_model] def qualifiesArt180p1Serious : LegalModel (Art180p1Facts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 4, "1"⟩,
        "在内幕信息敏感期内从事或者明示、暗示他人从事或者泄露内幕信息导致他人从事与该内幕信息有关的证券、期货交易，具有下列情形之一的，应当认定为刑法第一百八十条第一款规定的“情节严重”：\n（一）证券交易成交额在二百万元以上的；\n（二）期货交易占用保证金数额在一百万元以上的；\n（三）获利或者避免损失数额在五十万元以上的；\n（四）二年内三次以上从事内幕交易或者泄露内幕信息的；\n（五）明示、暗示三人以上从事与内幕信息有关的证券、期货交易的；\n（六）具有其他严重情节的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 4, "2"⟩,
          "证券交易成交额在一百万元以上，或者期货交易占用保证金数额在五十万元以上，或者获利或避免损失数额在二十五万元以上，具有下列情形之一的，应当认定为刑法第一百八十条第一款规定的“情节严重”：\n（一）证券法、期货和衍生品法规定的内幕信息的知情人实施或者与他人共同实施内幕交易行为的；\n（二）以出售或变相出售内幕信息等方式，明示、暗示他人从事与该内幕信息有关交易的；\n（三）因证券、期货犯罪行为受过刑事追究的；\n（四）二年内因证券、期货违法行为受过行政处罚的；\n（五）造成其他严重后果的。"⟩,
        .relatedProvision, "第4条第2款确立50%减半门槛与五项从重情节结合路径。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "1"
        "证券、期货交易内幕信息的知情人员或者非法获取证券、期货交易内幕信息的人员，在涉及证券的发行，证券、期货交易或者其他对证券、期货交易价格有重大影响的信息尚未公开前，买入或者卖出该证券，或者从事与该内幕信息有关的期货交易，或者泄露该信息，或者明示、暗示他人从事上述交易活动，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处违法所得一倍以上五倍以下罚金。",
        .relatedProvision, "刑法第180条第1款基本档法定刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "主体资格须经法定知情/直接获取或三层分离后的最终综合认定确证，且排除第9条阻却事由；满足第4条第1款（200万成交额/100万保证金/50万获利避损/公历二年3次/明示暗示3人/其他）或第2款（100万/50万/25万且具备五项从重之一）即成立“情节严重”。"
     scopeNote := "仅消费 `presumptionLayer.finalHolisticIllegalAcquisitionFinding`，不以异常交易信号直接定罪。" },
   fun f =>
     let layer := evaluateInsiderPresumptionLayers.expected f.presumptionLayer
     let defense := evaluateArt9ExculpatoryDefense.expected f.presumptionLayer.exculpatoryFacts
     let actorQualified := f.isStatutoryInsiderOrDirectAcquirer.or layer.finalHolisticFinding
     let baseGate := actorQualified.and (f.inSensitivePeriod.and (f.committedTradingOrTippingAct.and defense.not))
     let acc := computeInsiderAccounting.expected f.accounting
     let secVol := acc.1
     let futMargin := acc.2.1
     let gain := acc.2.2.1
     let repeatIn2Y := withinTwoCalendarYears.expected f.repeatOffenceDates
     let adminIn2Y := withinTwoCalendarYears.expected f.adminPenaltyDates
     let para1 :=
       (FactStatus.ofBool (decide (200_000_000 ≤ secVol ∨ 100_000_000 ≤ futMargin ∨ 50_000_000 ≤ gain ∨
         (3 ≤ f.offenceCountInTwoYears ∧ repeatIn2Y = true) ∨ 3 ≤ f.tippedPersonsCount))).or
         f.otherSeriousCircumstance
     let halfAmt := FactStatus.ofBool (decide (100_000_000 ≤ secVol ∨ 50_000_000 ≤ futMargin ∨ 25_000_000 ≤ gain))
     let hasAgg :=
       f.aggStatutoryInsider.or
         (f.aggSellingInfo.or
           (f.aggPriorCrime.or
             ((f.aggPriorAdminPenalty.and (FactStatus.ofBool adminIn2Y)).or
               f.aggOtherSeriousConsequence)))
     let para2 := halfAmt.and hasAgg
     baseGate.and (para1.or para2)⟩

/-- 第180条第1款（2026-07-27修正版第5条）“情节特别严重”核验（注意：第5条无减半从重款项）。 -/
@[legal_model] def qualifiesArt180p1EspeciallySerious : LegalModel (Art180p1Facts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 5, "1"⟩,
        "在内幕信息敏感期内从事或者明示、暗示他人从事或者泄露内幕信息导致他人从事与该内幕信息有关的证券、期货交易，具有下列情形之一的，应当认定为刑法第一百八十条第一款规定的“情节特别严重”：\n（一）证券交易成交额在二千万元以上的；\n（二）期货交易占用保证金数额在一千万元以上的；\n（三）获利或者避免损失数额在五百万元以上的；\n（四）具有其他特别严重情节的。"⟩
     methods := [.literal]
     conclusion := "2026-07-27修正版第5条以第4条第1款数额的10倍（2000万成交额/1000万保证金/500万获利避损）及其他特别严重情节界定“情节特别严重”，字面未设类似第4条第2款的减半从重档。"
     scopeNote := "忠实呈现第5条无减半从重路径的字面结构，不自行创设1000万/500万/250万减半升档规则。" },
   fun f =>
     let layer := evaluateInsiderPresumptionLayers.expected f.presumptionLayer
     let defense := evaluateArt9ExculpatoryDefense.expected f.presumptionLayer.exculpatoryFacts
     let actorQualified := f.isStatutoryInsiderOrDirectAcquirer.or layer.finalHolisticFinding
     let baseGate := actorQualified.and (f.inSensitivePeriod.and (f.committedTradingOrTippingAct.and defense.not))
     let acc := computeInsiderAccounting.expected f.accounting
     let secVol := acc.1
     let futMargin := acc.2.1
     let gain := acc.2.2.1
     let tier2 :=
       (FactStatus.ofBool (decide (2_000_000_000 ≤ secVol ∨ 1_000_000_000 ≤ futMargin ∨ 500_000_000 ≤ gain))).or
         f.otherEspeciallySeriousCircumstance
     baseGate.and tier2⟩

/-- 第180条第1款量刑档位路由（含第8条第1款数额分别构成两档时择一重规则）。 -/
@[legal_model] def routeArt180p1Sentence : LegalModel (Art180p1Facts → Option SecFxSentenceBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
        "2026-07-27", 8, "1"⟩,
        "同一案件中，成交额、占用保证金额、获利或者避免损失额分别构成情节严重、情节特别严重的，按照处罚较重的数额定罪处罚。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "1"
        "证券、期货交易内幕信息的知情人员或者非法获取证券、期货交易内幕信息的人员，在涉及证券的发行，证券、期货交易或者其他对证券、期货交易价格有重大影响的信息尚未公开前，买入或者卖出该证券，或者从事与该内幕信息有关的期货交易，或者泄露该信息，或者明示、暗示他人从事上述交易活动，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处违法所得一倍以上五倍以下罚金。",
        .relatedProvision, "刑法第180条第1款两档法定刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "情节特别严重确证时优先适用五至十年有期徒刑并处1至5倍罚金；否则在情节严重确证时适用五年以下有期徒刑或拘役并处或单处1至5倍罚金；未确证或存在未决事实时返回 `none`。"
     scopeNote := "适用于自然人犯罪；单位犯罪依第180条第2款由单位犯罪评估函数单独路由。" },
   fun f =>
     if qualifiesArt180p1EspeciallySerious.expected f == .established then
       some ⟨.insiderTradingOrTipping180p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩
     else if qualifiesArt180p1Serious.expected f == .established then
       some ⟨.insiderTradingOrTipping180p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩
     else none⟩

/-- 定理4：全称证明第180条第1款异常交易推定三层分离——反证仅阻断推定前提而不强行将最终综合认定覆写为 `.negated`，且异常交易信号在最终综合认定为 `.undetermined` 时绝不入罪。 -/
theorem fashi2012No6_2026Amend_art2_3_threeLayerPresumption_and_rebuttalSeparation_iff :
    (∀ f,
      (evaluateInsiderPresumptionLayers.expected f).presumptionBasisAvailable = true ↔
        f.hasCloseRelationOrSensitiveContact = .established ∧
        f.inSensitivePeriod = .established ∧
        f.abnormalTradingEstablished = .established ∧
        evaluateArt9ExculpatoryDefense.expected f.exculpatoryFacts = .negated) ∧
    (∀ f,
      (evaluateInsiderPresumptionLayers.expected f).rebuttalBlocksPresumption = true ↔
        evaluateArt9ExculpatoryDefense.expected f.exculpatoryFacts = .established) ∧
    (∀ f,
      (evaluateInsiderPresumptionLayers.expected f).rebuttalBlocksPresumption = true →
        (evaluateInsiderPresumptionLayers.expected f).presumptionBasisAvailable = false) ∧
    (∀ f,
      (evaluateInsiderPresumptionLayers.expected f).finalHolisticFinding =
        f.finalHolisticIllegalAcquisitionFinding) ∧
    (∀ a : Art180p1Facts,
      a.isStatutoryInsiderOrDirectAcquirer = .negated →
      a.presumptionLayer.finalHolisticIllegalAcquisitionFinding = .undetermined →
      routeArt180p1Sentence.expected a = none) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro f
    simp [evaluateInsiderPresumptionLayers]
  · intro f
    simp [evaluateInsiderPresumptionLayers]
  · intro f hreb
    simp only [evaluateInsiderPresumptionLayers, decide_eq_true_eq] at hreb ⊢
    simp [hreb]
  · intro f
    rfl
  · intro a hns hund
    have hq1 : qualifiesArt180p1Serious.expected a ≠ .established := by
      intro h
      simp only [qualifiesArt180p1Serious, evaluateInsiderPresumptionLayers,
        and_established_iff, or_established_iff, hns, hund] at h
      exact absurd h.1.1 (by decide)
    have hq2 : qualifiesArt180p1EspeciallySerious.expected a ≠ .established := by
      intro h
      simp only [qualifiesArt180p1EspeciallySerious, evaluateInsiderPresumptionLayers,
        and_established_iff, or_established_iff, hns, hund] at h
      exact absurd h.1.1 (by decide)
    unfold routeArt180p1Sentence
    dsimp only
    simp [hq1, hq2]

/-- 定理5：全称刻画2026-07-27修正版第9条四项阻却抗辩，并证成2026年新增“明显不符合收购目的且无正当理由除外”与“书面合同指令计划符合法律规定”收紧要件。 -/
theorem fashi2012No6_2026Amend_art9_exculpatorySafeHarbors_and_2026TightenedProvisos_iff :
    (∀ f,
      evaluateArt9ExculpatoryDefense.expected f = .established ↔
        (f.isFivePercentShareholderAcquiring = .established ∧
          (f.clearlyInconsistentWithAcquisitionPurpose = .negated ∨
           f.acquisitionHasJustifiableReason = .established)) ∨
        (f.followsPriorExplicitWrittenPlan = .established ∧
          f.writtenPlanCompliesWithLaw = .established) ∨
        f.reliesOnPubliclyDisclosedInfo = .established ∨
        f.hasOtherJustifiableReasonOrSource = .established) ∧
    evaluateArt9ExculpatoryDefense.expected
      ⟨.established, .established, .negated, .negated, .negated, .negated, .negated⟩ = .negated ∧
    evaluateArt9ExculpatoryDefense.expected
      ⟨.established, .negated, .negated, .negated, .negated, .negated, .negated⟩ = .established ∧
    evaluateArt9ExculpatoryDefense.expected
      ⟨.negated, .negated, .negated, .established, .negated, .negated, .negated⟩ = .negated ∧
    evaluateArt9ExculpatoryDefense.expected
      ⟨.negated, .negated, .negated, .established, .established, .negated, .negated⟩ = .established := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  intro f
  unfold evaluateArt9ExculpatoryDefense
  dsimp only
  simp only [or_established_iff, and_established_iff, not_established_iff, and_negated_iff]
  constructor
  · rintro (⟨h1, h2 | h3⟩ | h | h | h)
    · exact Or.inl ⟨h1, Or.inl h2⟩
    · cases hr : f.acquisitionHasJustifiableReason <;> simp [hr, FactStatus.not] at h3
      exact Or.inl ⟨h1, Or.inr rfl⟩
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl h))
    · exact Or.inr (Or.inr (Or.inr h))
  · rintro (⟨h1, h2 | h3⟩ | h | h | h)
    · exact Or.inl ⟨h1, Or.inl h2⟩
    · exact Or.inl ⟨h1, Or.inr (by simp [h3, FactStatus.not])⟩
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl h))
    · exact Or.inr (Or.inr (Or.inr h))

/-- 定理6：全称刻画2026-07-27修正版第6条敏感期起止，并证明第6条第4款“初步意向”前移规则仅对控股股东、实际控制人或相关决策人员生效。 -/
theorem fashi2012No6_2026Amend_art6_preliminaryIntentionStart_and_sensitivePeriod_iff :
    (∀ f,
      evaluateArt6SensitivePeriod.expected f = some .keyActorPreliminaryIntention ↔
        f.officiallyDisclosedInDesignatedMedia = false ∧
        f.isKeyDecisionActor = true ∧
        f.disclosedOrTradedOnPreliminaryIntention = true) ∧
    (∀ f,
      f.officiallyDisclosedInDesignatedMedia = true →
      evaluateArt6SensitivePeriod.expected f = none) ∧
    evaluateArt6SensitivePeriod.expected ⟨false, true, false, false, false⟩ = none ∧
    evaluateArt6SensitivePeriod.expected ⟨true, true, false, false, false⟩ =
      some .keyActorPreliminaryIntention ∧
    evaluateArt6SensitivePeriod.expected ⟨false, false, true, false, false⟩ =
      some .formalMotionPlanningDecisionOrExecution ∧
    evaluateArt6SensitivePeriod.expected ⟨false, false, false, true, false⟩ =
      some .statutoryMajorEventOrPolicyTime ∧
    evaluateArt6SensitivePeriod.expected ⟨true, true, true, true, true⟩ = none := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide⟩
  · intro f
    cases hd : f.officiallyDisclosedInDesignatedMedia <;>
      cases hk : f.isKeyDecisionActor <;>
      cases hp : f.disclosedOrTradedOnPreliminaryIntention <;>
      cases hm : f.formalMotionStarted <;>
      cases hs : f.statutoryEventOrPolicyFormed <;>
      simp [evaluateArt6SensitivePeriod, hd, hk, hp, hm, hs]
  · intro f hd
    simp [evaluateArt6SensitivePeriod, hd]

/-- 定理7：全称证明第7、8、10条互斥防重累计与未实际交易泄露人罚金基数（已受行政/刑事处理数额完全无关，获利与避损单次计入，共同犯罪罚金总额不超5倍）。 -/
theorem fashi2012No6_2026Amend_art7_8_10_mutualExclusion_tipperFine_and_jointCap_iff :
    (∀ a p1 p2 p3,
      computeInsiderAccounting.expected
        { a with
          alreadyProcessedSecuritiesVolumeFen := p1
          alreadyProcessedFuturesMarginFen := p2
          alreadyProcessedGainFen := p3 } =
      computeInsiderAccounting.expected a) ∧
    (∀ inclusiveVol processedVol uMargin pMargin uProfit uAvoid pGain traded tipGain,
      processedVol ≤ inclusiveVol →
      (computeInsiderAccounting.expected
        ⟨inclusiveVol - processedVol, processedVol, uMargin, pMargin,
         uProfit, uAvoid, pGain, traded, tipGain⟩).1 + processedVol = inclusiveVol) ∧
    (∀ a,
      (computeInsiderAccounting.expected a).2.2.2 =
        if a.actorActuallyTraded then
          a.untreatedProfitFen + a.untreatedAvoidedLossExclProfitFen
        else a.tippeeIllegalGainFen) ∧
    (∀ jointTotalGain,
      proportionalFineBoundsFen.expected jointTotalGain = (jointTotalGain, 5 * jointTotalGain)) ∧
    (computeInsiderAccounting.expected ⟨0, 500_000_000, 0, 0, 0, 0, 0, false, 80_000_000⟩).2.2.2 =
      80_000_000 := by
  refine ⟨?_, ?_, ?_, ?_, by decide⟩
  · intro a p1 p2 p3
    rfl
  · intro inclusiveVol processedVol uMargin pMargin uProfit uAvoid pGain traded tipGain hle
    simp [computeInsiderAccounting]
    omega
  · intro a
    rfl
  · intro jointTotalGain
    rfl

/-- 定理8：无约束全称刻画2026-07-27修正版第180条第1款“情节严重”（第4条第1款一般门槛与第2款50%减半从重门槛）并检验 ±1 分与 ±1 次/人边界。 -/
theorem art180p1_2026Edition_serious_thresholds_and_aggravatedHalving_iff :
    (∀ f,
      qualifiesArt180p1Serious.expected f = .established ↔
        (f.isStatutoryInsiderOrDirectAcquirer = .established ∨
          f.presumptionLayer.finalHolisticIllegalAcquisitionFinding = .established) ∧
        f.inSensitivePeriod = .established ∧
        f.committedTradingOrTippingAct = .established ∧
        evaluateArt9ExculpatoryDefense.expected f.presumptionLayer.exculpatoryFacts = .negated ∧
        ((200_000_000 ≤ f.accounting.untreatedSecuritiesVolumeFen ∨
          100_000_000 ≤ f.accounting.untreatedFuturesMarginFen ∨
          50_000_000 ≤ f.accounting.untreatedProfitFen + f.accounting.untreatedAvoidedLossExclProfitFen ∨
          (3 ≤ f.offenceCountInTwoYears ∧ withinTwoCalendarYears.expected f.repeatOffenceDates = true) ∨
          3 ≤ f.tippedPersonsCount ∨
          f.otherSeriousCircumstance = .established) ∨
         ((100_000_000 ≤ f.accounting.untreatedSecuritiesVolumeFen ∨
           50_000_000 ≤ f.accounting.untreatedFuturesMarginFen ∨
           25_000_000 ≤ f.accounting.untreatedProfitFen + f.accounting.untreatedAvoidedLossExclProfitFen) ∧
          (f.aggStatutoryInsider = .established ∨
           f.aggSellingInfo = .established ∨
           f.aggPriorCrime = .established ∨
           (f.aggPriorAdminPenalty = .established ∧ withinTwoCalendarYears.expected f.adminPenaltyDates = true) ∨
           f.aggOtherSeriousConsequence = .established)))) ∧
    (let noDef : InsiderExculpatoryFacts := ⟨.negated, .negated, .negated, .negated, .negated, .negated, .negated⟩
     let layer : InsiderPresumptionLayerFacts := ⟨.negated, .established, .negated, noDef, .negated⟩
     let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let base : Art180p1Facts :=
       ⟨.established, layer, .established, .established,
        ⟨0, 0, 0, 0, 0, 0, 0, true, 0⟩, 0, d, 0, .negated, .negated,
        .negated, .negated, .negated, .negated, d, .negated⟩
     qualifiesArt180p1Serious.expected { base with accounting := ⟨199_999_999, 0, 0, 0, 0, 0, 0, true, 0⟩ } = .negated ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨200_000_000, 0, 0, 0, 0, 0, 0, true, 0⟩ } = .established ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 99_999_999, 0, 0, 0, 0, true, 0⟩ } = .negated ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 100_000_000, 0, 0, 0, 0, true, 0⟩ } = .established ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 0, 0, 49_999_999, 0, 0, true, 0⟩ } = .negated ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 0, 0, 50_000_000, 0, 0, true, 0⟩ } = .established ∧
     qualifiesArt180p1Serious.expected { base with offenceCountInTwoYears := 2 } = .negated ∧
     qualifiesArt180p1Serious.expected { base with offenceCountInTwoYears := 3 } = .established ∧
     qualifiesArt180p1Serious.expected { base with tippedPersonsCount := 2 } = .negated ∧
     qualifiesArt180p1Serious.expected { base with tippedPersonsCount := 3 } = .established ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨99_999_999, 0, 0, 0, 0, 0, 0, true, 0⟩, aggStatutoryInsider := .established } = .negated ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨100_000_000, 0, 0, 0, 0, 0, 0, true, 0⟩, aggStatutoryInsider := .established } = .established ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 49_999_999, 0, 0, 0, 0, true, 0⟩, aggSellingInfo := .established } = .negated ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 50_000_000, 0, 0, 0, 0, true, 0⟩, aggSellingInfo := .established } = .established ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 0, 0, 24_999_999, 0, 0, true, 0⟩, aggPriorCrime := .established } = .negated ∧
     qualifiesArt180p1Serious.expected { base with accounting := ⟨0, 0, 0, 0, 25_000_000, 0, 0, true, 0⟩, aggPriorCrime := .established } = .established) := by
  refine ⟨?_, by decide⟩
  intro f
  unfold qualifiesArt180p1Serious evaluateInsiderPresumptionLayers computeInsiderAccounting
  dsimp only
  simp only [and_established_iff, or_established_iff, not_established_iff,
    FactStatus.ofBool_eq_established_iff, decide_eq_true_eq, or_assoc, and_assoc]

/-- 定理9：无约束全称刻画2026-07-27修正版第180条第1款“情节特别严重”（第5条10倍门槛）与第8条第1款量刑路由，并证成第5条无减半从重档的字面非对称（no-hiding）。 -/
theorem art180p1_2026Edition_especiallySerious_10x_and_noHalvedAggravationTrack_iff :
    (∀ f,
      qualifiesArt180p1EspeciallySerious.expected f = .established ↔
        (f.isStatutoryInsiderOrDirectAcquirer = .established ∨
          f.presumptionLayer.finalHolisticIllegalAcquisitionFinding = .established) ∧
        f.inSensitivePeriod = .established ∧
        f.committedTradingOrTippingAct = .established ∧
        evaluateArt9ExculpatoryDefense.expected f.presumptionLayer.exculpatoryFacts = .negated ∧
        (2_000_000_000 ≤ f.accounting.untreatedSecuritiesVolumeFen ∨
         1_000_000_000 ≤ f.accounting.untreatedFuturesMarginFen ∨
         500_000_000 ≤ f.accounting.untreatedProfitFen + f.accounting.untreatedAvoidedLossExclProfitFen ∨
         f.otherEspeciallySeriousCircumstance = .established)) ∧
    (∀ f agg1 agg2 agg3 agg4 agg5,
      qualifiesArt180p1EspeciallySerious.expected
        { f with
          aggStatutoryInsider := agg1
          aggSellingInfo := agg2
          aggPriorCrime := agg3
          aggPriorAdminPenalty := agg4
          aggOtherSeriousConsequence := agg5 } =
      qualifiesArt180p1EspeciallySerious.expected f) ∧
    (∀ f,
      routeArt180p1Sentence.expected f =
        some ⟨.insiderTradingOrTipping180p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ↔
        qualifiesArt180p1EspeciallySerious.expected f = .established) ∧
    (let noDef : InsiderExculpatoryFacts := ⟨.negated, .negated, .negated, .negated, .negated, .negated, .negated⟩
     let layer : InsiderPresumptionLayerFacts := ⟨.negated, .established, .negated, noDef, .negated⟩
     let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let base : Art180p1Facts :=
       ⟨.established, layer, .established, .established,
        ⟨0, 0, 0, 0, 0, 0, 0, true, 0⟩, 0, d, 0, .negated, .negated,
        .established, .established, .established, .established, d, .established⟩
     routeArt180p1Sentence.expected { base with accounting := ⟨1_999_999_999, 0, 999_999_999, 0, 499_999_999, 0, 0, true, 0⟩ } =
       some ⟨.insiderTradingOrTipping180p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩ ∧
     routeArt180p1Sentence.expected { base with accounting := ⟨2_000_000_000, 0, 0, 0, 0, 0, 0, true, 0⟩ } =
       some ⟨.insiderTradingOrTipping180p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ∧
     routeArt180p1Sentence.expected { base with accounting := ⟨0, 0, 1_000_000_000, 0, 0, 0, 0, true, 0⟩ } =
       some ⟨.insiderTradingOrTipping180p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ∧
     routeArt180p1Sentence.expected { base with accounting := ⟨0, 0, 0, 0, 500_000_000, 0, 0, true, 0⟩ } =
       some ⟨.insiderTradingOrTipping180p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩) := by
  refine ⟨?_, ?_, ?_, by decide⟩
  · intro f
    unfold qualifiesArt180p1EspeciallySerious evaluateInsiderPresumptionLayers computeInsiderAccounting
    dsimp only
    simp only [and_established_iff, or_established_iff, not_established_iff,
      ofBool_established_iff, or_assoc, and_assoc]
  · intro f agg1 agg2 agg3 agg4 agg5
    rfl
  · intro f
    unfold routeArt180p1Sentence
    dsimp only
    by_cases h2 : qualifiesArt180p1EspeciallySerious.expected f = .established
    · simp [h2]
    · by_cases h1 : qualifiesArt180p1Serious.expected f = .established <;> simp [h2, h1]

/-! ## 三、第180条第4款 利用未公开信息交易罪（老鼠仓，《法释〔2019〕10号》2019-07-01 施行） -/

/-- 《法释〔2019〕10号》第1条：“内幕信息以外的其他未公开的信息”三类范围。 -/
@[legal_model, legal_non_action] inductive UndisclosedInfoCategory where
  | investmentDecisionOrTradeExecution
  | holdingsFundsOrTradingDirection
  | otherInfoAffectingTrading
  deriving DecidableEq, Repr

@[legal_model] def undisclosedInfoCategories : LegalModel (List UndisclosedInfoCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
        "2019-07-01", 1, "1"⟩,
        "刑法第一百八十条第四款规定的“内幕信息以外的其他未公开的信息”，包括下列信息：\n（一）证券、期货的投资决策、交易执行信息；\n（二）证券持仓数量及变化、资金数量及变化、交易动向信息；\n（三）其他可能影响证券、期货交易活动的信息。"⟩
     methods := [.literal]
     conclusion := "《法释〔2019〕10号》第1条将内幕信息以外的其他未公开信息界定为投资决策与交易执行、持仓与资金变化及交易动向、以及其他可能影响证券期货交易活动的信息三类。"
     scopeNote := "信息是否尚未公开及是否属于内幕信息以外的其他未公开信息作为外部事实核实。" },
   [.investmentDecisionOrTradeExecution, .holdingsFundsOrTradingDirection,
    .otherInfoAffectingTrading]⟩

@[legal_model] def undisclosedInfoCategoryMapping :
    LegalModel.EnumerationMapping undisclosedInfoCategories :=
  { entries := [
      ("投资决策、交易执行信息", [.investmentDecisionOrTradeExecution]),
      ("证券持仓数量及变化、资金数量", [.holdingsFundsOrTradingDirection]),
      ("其他可能影响证券、期货交易活", [.otherInfoAffectingTrading])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕10号》第6条与第7条第3款共同援引的四项从重情形。 -/
@[legal_model, legal_non_action] inductive UndisclosedInfoAggravatingFactor where
  | sellingOrDisguisedSellingUndisclosedInfo
  | priorSecFuturesCriminalLiability
  | adminPenaltyWithinTwoYears
  | severeSocialImpactOrConsequence
  deriving DecidableEq, Repr

@[legal_model] def undisclosedInfoAggravatingFactors :
    LegalModel (List UndisclosedInfoAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
        "2019-07-01", 6, "1"⟩,
        "利用未公开信息交易，违法所得数额在五十万元以上，或者证券交易成交额在五百万元以上，或者期货交易占用保证金数额在一百万元以上，具有下列情形之一的，应当认定为刑法第一百八十条第四款规定的“情节严重”：\n（一）以出售或者变相出售未公开信息等方式，明示、暗示他人从事相关交易活动的；\n（二）因证券、期货犯罪行为受过刑事追究的；\n（三）二年内因证券、期货违法行为受过行政处罚的；\n（四）造成恶劣社会影响或者其他严重后果的。"⟩
     methods := [.literal]
     conclusion := "《法释〔2019〕10号》第6条列明四项从重情形，既用于第6条“情节严重”减半与成交额/保证金激活路径，也由第7条第3款直接援引用于“情节特别严重”。"
     scopeNote := "无上述四项情形之一时，证券成交额与期货保证金不能单独作为入罪或升档依据。" },
   [.sellingOrDisguisedSellingUndisclosedInfo, .priorSecFuturesCriminalLiability,
    .adminPenaltyWithinTwoYears, .severeSocialImpactOrConsequence]⟩

@[legal_model] def undisclosedInfoAggravatingFactorMapping :
    LegalModel.EnumerationMapping undisclosedInfoAggravatingFactors :=
  { entries := [
      ("出售或者变相出售未公开信息", [.sellingOrDisguisedSellingUndisclosedInfo]),
      ("因证券、期货犯罪行为受过刑事", [.priorSecFuturesCriminalLiability]),
      ("二年内因证券、期货违法行为受", [.adminPenaltyWithinTwoYears]),
      ("造成恶劣社会影响或者其他严重", [.severeSocialImpactOrConsequence])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第180条第4款（利用未公开信息交易罪）完整输入事实（含第8至10条互斥防重累计与未实际交易明示暗示人员罚金基数）。 -/
@[legal_model] structure Art180p4Facts where
  /-- 是否为金融机构从业人员或有关监管部门、行业协会工作人员 -/
  isQualifiedFinancialOrRegulatorStaff : FactStatus
  /-- 是否利用因职务便利获取的内幕信息以外的其他未公开信息 -/
  usesDutyObtainedUndisclosedInfo : FactStatus
  /-- 是否违反第3条规定的法律、规章、行业规范或机构内部制度 -/
  violatesRegulationsOrInstitutionRules : FactStatus
  /-- 是否实施相关证券期货交易，或者明示、暗示他人从事相关交易活动 -/
  committedTradingOrTippingAct : FactStatus
  /-- 未经行政或刑事处理的累计证券交易成交额（分，第8条） -/
  untreatedSecuritiesVolumeFen : Nat
  /-- 未经行政或刑事处理的累计期货占用保证金数额（分，第8条） -/
  untreatedFuturesMarginFen : Nat
  /-- 行为人自行交易未经处理的违法所得（分，含获利与避损互斥总和） -/
  actorUntreatedGainFen : Nat
  /-- 被明示、暗示人员从事相关交易的违法所得（分，第9条第2款与第10条，不含行为人自行交易获利） -/
  tippeeUntreatedGainExclActorFen : Nat
  /-- 行为人是否实际从事了与未公开信息相关的证券、期货交易 -/
  actorActuallyTraded : Bool
  /-- 二年内利用未公开信息交易次数（第5条第2项） -/
  offenceCountInTwoYears : Nat
  /-- 二年内多次实施起止公历日期 -/
  repeatOffenceDates : Ymd × Ymd
  /-- 明示、暗示从事相关交易人数（第5条第3项） -/
  tippedPersonsCount : Nat
  /-- 第6条第1项：以出售或变相出售未公开信息等方式明示、暗示他人交易 -/
  aggSellingInfo : FactStatus
  /-- 第6条第2项：因证券、期货犯罪行为受过刑事追究 -/
  aggPriorCrime : FactStatus
  /-- 第6条第3项：受过证券、期货违法行为行政处罚 -/
  aggPriorAdminPenalty : FactStatus
  /-- 第6条第3项公历二年行政处罚窗口起止日期 -/
  adminPenaltyDates : Ymd × Ymd
  /-- 第6条第4项：造成恶劣社会影响或者其他严重后果 -/
  aggSevereImpactOrConsequence : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2019〕10号》第9、10条：第180条第4款总违法所得与罚金计算基数（`(总违法所得, 罚金基数)`）。 -/
@[legal_model] def computeArt180p4GainAndFineBase :
    LegalModel (Art180p4Facts → Nat × Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
        "2019-07-01", 9, "1"⟩,
        "本解释所称“违法所得”，是指行为人利用未公开信息从事与该信息相关的证券、期货交易活动所获利益或者避免的损失。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
          "2019-07-01", 9, "2"⟩,
          "行为人明示、暗示他人利用未公开信息从事相关交易活动，被明示、暗示人员从事相关交易活动所获利益或者避免的损失，应当认定为“违法所得”。"⟩,
        .relatedProvision, "第9条第2款将被明示暗示人员所获利益或避损计入违法所得。"⟩,
       ⟨⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
          "2019-07-01", 10, "1"⟩,
          "行为人未实际从事与未公开信息相关的证券、期货交易活动的，其罚金数额按照被明示、暗示人员从事相关交易活动的违法所得计算。"⟩,
        .relatedProvision, "第10条规定未实际交易者的罚金基数。"⟩]
     methods := [.literal]
     conclusion := "行为人自身与被明示暗示人员互斥违法所得之和构成总违法所得；行为人未实际交易时，罚金基数按被明示暗示人员违法所得计算。"
     scopeNote := "两项违法所得字段按定义互斥拆分，防止同一笔收益重复计入。" },
   fun f =>
     let totalGain := f.actorUntreatedGainFen + f.tippeeUntreatedGainExclActorFen
     let fineBase := if f.actorActuallyTraded then totalGain else f.tippeeUntreatedGainExclActorFen
     (totalGain, fineBase)⟩

/-- 《法释〔2019〕10号》第5、6条：第180条第4款“情节严重”核验。 -/
@[legal_model] def qualifiesArt180p4Serious : LegalModel (Art180p4Facts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
        "2019-07-01", 5, "1"⟩,
        "利用未公开信息交易，具有下列情形之一的，应当认定为刑法第一百八十条第四款规定的“情节严重”：\n（一）违法所得数额在一百万元以上的；\n（二）二年内三次以上利用未公开信息交易的；\n（三）明示、暗示三人以上从事相关交易活动的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
          "2019-07-01", 6, "1"⟩,
          "利用未公开信息交易，违法所得数额在五十万元以上，或者证券交易成交额在五百万元以上，或者期货交易占用保证金数额在一百万元以上，具有下列情形之一的，应当认定为刑法第一百八十条第四款规定的“情节严重”：\n（一）以出售或者变相出售未公开信息等方式，明示、暗示他人从事相关交易活动的；\n（二）因证券、期货犯罪行为受过刑事追究的；\n（三）二年内因证券、期货违法行为受过行政处罚的；\n（四）造成恶劣社会影响或者其他严重后果的。"⟩,
        .relatedProvision, "第6条仅在具备四项从重情形之一时开放50万违法所得、500万成交额或100万保证金路径。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "4"
        "证券交易所、期货交易所、证券公司、期货经纪公司、基金管理公司、商业银行、保险公司等金融机构的从业人员以及有关监管部门或者行业协会的工作人员，利用因职务便利获取的内幕信息以外的其他未公开的信息，违反规定，从事与该信息相关的证券、期货交易活动，或者明示、暗示他人从事相关交易活动，情节严重的，依照第一款的规定处罚。",
        .relatedProvision, "刑法第180条第4款主体、职务便利与违反规定要件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第180条第4款一般“情节严重”仅设100万元违法所得、公历二年3次或明示暗示3人三项标准，不设单独成交额或保证金标准；仅在具备第6条四项从重情节之一时，才适用50万元违法所得、500万元证券成交额或100万元期货保证金。"
     scopeNote := "未决三值构成要件不折叠为 `false`。" },
   fun f =>
     let baseGate :=
       f.isQualifiedFinancialOrRegulatorStaff.and
         (f.usesDutyObtainedUndisclosedInfo.and
           (f.violatesRegulationsOrInstitutionRules.and f.committedTradingOrTippingAct))
     let totalGain := (computeArt180p4GainAndFineBase.expected f).1
     let repeatIn2Y := withinTwoCalendarYears.expected f.repeatOffenceDates
     let adminIn2Y := withinTwoCalendarYears.expected f.adminPenaltyDates
     let art5 :=
       FactStatus.ofBool (decide (100_000_000 ≤ totalGain ∨
         (3 ≤ f.offenceCountInTwoYears ∧ repeatIn2Y = true) ∨
         3 ≤ f.tippedPersonsCount))
     let art6Amt :=
       FactStatus.ofBool (decide (50_000_000 ≤ totalGain ∨
         500_000_000 ≤ f.untreatedSecuritiesVolumeFen ∨
         100_000_000 ≤ f.untreatedFuturesMarginFen))
     let hasAgg :=
       f.aggSellingInfo.or
         (f.aggPriorCrime.or
           ((f.aggPriorAdminPenalty.and (FactStatus.ofBool adminIn2Y)).or
             f.aggSevereImpactOrConsequence))
     let art6 := art6Amt.and hasAgg
     baseGate.and (art5.or art6)⟩

/-- 《法释〔2019〕10号》第7条：第180条第4款“情节特别严重”核验（明文援引第180条第1款第二档）。 -/
@[legal_model] def qualifiesArt180p4EspeciallySerious : LegalModel (Art180p4Facts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
        "2019-07-01", 7, "1"⟩,
        "刑法第一百八十条第四款规定的“依照第一款的规定处罚”，包括该条第一款关于“情节特别严重”的规定。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
          "2019-07-01", 7, "2"⟩,
          "利用未公开信息交易，违法所得数额在一千万元以上的，应当认定为“情节特别严重”。"⟩,
        .relatedProvision, "第7条第2款一般“情节特别严重”门槛为违法所得1000万元以上。"⟩,
       ⟨⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
          "2019-07-01", 7, "3"⟩,
          "违法所得数额在五百万元以上，或者证券交易成交额在五千万元以上，或者期货交易占用保证金数额在一千万元以上，具有本解释第六条规定的四种情形之一的，应当认定为“情节特别严重”。"⟩,
        .relatedProvision, "第7条第3款从重“情节特别严重”门槛为500万违法所得、5000万成交额或1000万保证金并具备第6条情形之一。"⟩]
     methods := [.literal]
     conclusion := "《法释〔2019〕10号》第7条明确第180条第4款“依照第一款的规定处罚”包含“情节特别严重”，一般标准为违法所得1000万元以上，具备第6条从重情形之一时为违法所得500万元、证券成交额5000万元或期货保证金1000万元以上。"
     scopeNote := "对比第180条第1款第5条无减半从重档，第180条第4款第7条第3款明文设有减半/成交额/保证金从重升档。" },
   fun f =>
     let baseGate :=
       f.isQualifiedFinancialOrRegulatorStaff.and
         (f.usesDutyObtainedUndisclosedInfo.and
           (f.violatesRegulationsOrInstitutionRules.and f.committedTradingOrTippingAct))
     let totalGain := (computeArt180p4GainAndFineBase.expected f).1
     let adminIn2Y := withinTwoCalendarYears.expected f.adminPenaltyDates
     let para2 := FactStatus.ofBool (decide (1_000_000_000 ≤ totalGain))
     let para3Amt :=
       FactStatus.ofBool (decide (500_000_000 ≤ totalGain ∨
         5_000_000_000 ≤ f.untreatedSecuritiesVolumeFen ∨
         1_000_000_000 ≤ f.untreatedFuturesMarginFen))
     let hasAgg :=
       f.aggSellingInfo.or
         (f.aggPriorCrime.or
           ((f.aggPriorAdminPenalty.and (FactStatus.ofBool adminIn2Y)).or
             f.aggSevereImpactOrConsequence))
     let para3 := para3Amt.and hasAgg
     baseGate.and (para2.or para3)⟩

/-- 第180条第4款量刑档位路由（依《法释〔2019〕10号》第7条第1款完整转致第180条第1款两档法定刑）。 -/
@[legal_model] def routeArt180p4Sentence : LegalModel (Art180p4Facts → Option SecFxSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "4"
        "证券交易所、期货交易所、证券公司、期货经纪公司、基金管理公司、商业银行、保险公司等金融机构的从业人员以及有关监管部门或者行业协会的工作人员，利用因职务便利获取的内幕信息以外的其他未公开的信息，违反规定，从事与该信息相关的证券、期货交易活动，或者明示、暗示他人从事相关交易活动，情节严重的，依照第一款的规定处罚。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_10" "最高人民法院、最高人民检察院关于办理利用未公开信息交易刑事案件适用法律若干问题的解释",
          "2019-07-01", 7, "1"⟩,
          "刑法第一百八十条第四款规定的“依照第一款的规定处罚”，包括该条第一款关于“情节特别严重”的规定。"⟩,
        .relatedProvision, "司法解释明确转致覆盖第180条第1款“情节特别严重”五至十年档位。"⟩]
     methods := [.literal, .systematic]
     conclusion := "利用未公开信息交易达到情节特别严重的，依第180条第1款处五年以上十年以下有期徒刑并处1至5倍违法所得罚金；达到情节严重的，处五年以下有期徒刑或拘役并处或单处1至5倍违法所得罚金。"
     scopeNote := "仅适用于自然人；刑法第180条未为第4款设置单位犯罪条款。" },
   fun f =>
     if qualifiesArt180p4EspeciallySerious.expected f == .established then
       some ⟨.misuseUndisclosedInfo180p4, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩
     else if qualifiesArt180p4Serious.expected f == .established then
       some ⟨.misuseUndisclosedInfo180p4, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩
     else none⟩

/-- 定理10：无约束全称刻画《法释〔2019〕10号》第5、6条利用未公开信息交易“情节严重”门槛并检验 ±1 分/次/人边界。 -/
theorem art180p4_fashi2019No10_serious_thresholds_and_aggravatedTrack_iff :
    (∀ f,
      qualifiesArt180p4Serious.expected f = .established ↔
        f.isQualifiedFinancialOrRegulatorStaff = .established ∧
        f.usesDutyObtainedUndisclosedInfo = .established ∧
        f.violatesRegulationsOrInstitutionRules = .established ∧
        f.committedTradingOrTippingAct = .established ∧
        ((100_000_000 ≤ f.actorUntreatedGainFen + f.tippeeUntreatedGainExclActorFen ∨
          (3 ≤ f.offenceCountInTwoYears ∧ withinTwoCalendarYears.expected f.repeatOffenceDates = true) ∨
          3 ≤ f.tippedPersonsCount) ∨
         ((50_000_000 ≤ f.actorUntreatedGainFen + f.tippeeUntreatedGainExclActorFen ∨
           500_000_000 ≤ f.untreatedSecuritiesVolumeFen ∨
           100_000_000 ≤ f.untreatedFuturesMarginFen) ∧
          (f.aggSellingInfo = .established ∨
           f.aggPriorCrime = .established ∨
           (f.aggPriorAdminPenalty = .established ∧ withinTwoCalendarYears.expected f.adminPenaltyDates = true) ∨
           f.aggSevereImpactOrConsequence = .established)))) ∧
    (let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let base : Art180p4Facts :=
       ⟨.established, .established, .established, .established,
        0, 0, 0, 0, true, 0, d, 0, .negated, .negated, .negated, d, .negated⟩
     qualifiesArt180p4Serious.expected { base with actorUntreatedGainFen := 99_999_999 } = .negated ∧
     qualifiesArt180p4Serious.expected { base with actorUntreatedGainFen := 100_000_000 } = .established ∧
     qualifiesArt180p4Serious.expected { base with offenceCountInTwoYears := 2 } = .negated ∧
     qualifiesArt180p4Serious.expected { base with offenceCountInTwoYears := 3 } = .established ∧
     qualifiesArt180p4Serious.expected { base with tippedPersonsCount := 2 } = .negated ∧
     qualifiesArt180p4Serious.expected { base with tippedPersonsCount := 3 } = .established ∧
     qualifiesArt180p4Serious.expected { base with actorUntreatedGainFen := 49_999_999, aggSellingInfo := .established } = .negated ∧
     qualifiesArt180p4Serious.expected { base with actorUntreatedGainFen := 50_000_000, aggSellingInfo := .established } = .established ∧
     qualifiesArt180p4Serious.expected { base with untreatedSecuritiesVolumeFen := 499_999_999, aggPriorCrime := .established } = .negated ∧
     qualifiesArt180p4Serious.expected { base with untreatedSecuritiesVolumeFen := 500_000_000, aggPriorCrime := .established } = .established ∧
     qualifiesArt180p4Serious.expected { base with untreatedFuturesMarginFen := 99_999_999, aggSevereImpactOrConsequence := .established } = .negated ∧
     qualifiesArt180p4Serious.expected { base with untreatedFuturesMarginFen := 100_000_000, aggSevereImpactOrConsequence := .established } = .established) := by
  refine ⟨?_, by decide⟩
  intro f
  unfold qualifiesArt180p4Serious computeArt180p4GainAndFineBase
  dsimp only
  simp only [and_established_iff, or_established_iff,
    FactStatus.ofBool_eq_established_iff, decide_eq_true_eq, or_assoc, and_assoc]

/-- 定理11：无约束全称刻画《法释〔2019〕10号》第7条第1款转致、“情节特别严重”全部路径及量刑路由并检验 ±1 分边界。 -/
theorem art180p4_fashi2019No10_art7_referral_especiallySerious_and_sentenceRouting_iff :
    (∀ f,
      qualifiesArt180p4EspeciallySerious.expected f = .established ↔
        f.isQualifiedFinancialOrRegulatorStaff = .established ∧
        f.usesDutyObtainedUndisclosedInfo = .established ∧
        f.violatesRegulationsOrInstitutionRules = .established ∧
        f.committedTradingOrTippingAct = .established ∧
        (1_000_000_000 ≤ f.actorUntreatedGainFen + f.tippeeUntreatedGainExclActorFen ∨
         ((500_000_000 ≤ f.actorUntreatedGainFen + f.tippeeUntreatedGainExclActorFen ∨
           5_000_000_000 ≤ f.untreatedSecuritiesVolumeFen ∨
           1_000_000_000 ≤ f.untreatedFuturesMarginFen) ∧
          (f.aggSellingInfo = .established ∨
           f.aggPriorCrime = .established ∨
           (f.aggPriorAdminPenalty = .established ∧ withinTwoCalendarYears.expected f.adminPenaltyDates = true) ∨
           f.aggSevereImpactOrConsequence = .established)))) ∧
    (∀ f,
      routeArt180p4Sentence.expected f =
        some ⟨.misuseUndisclosedInfo180p4, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ↔
        qualifiesArt180p4EspeciallySerious.expected f = .established) ∧
    (let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let base : Art180p4Facts :=
       ⟨.established, .established, .established, .established,
        0, 0, 0, 0, true, 0, d, 0, .negated, .negated, .negated, d, .negated⟩
     routeArt180p4Sentence.expected { base with actorUntreatedGainFen := 999_999_999 } =
       some ⟨.misuseUndisclosedInfo180p4, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected { base with actorUntreatedGainFen := 1_000_000_000 } =
       some ⟨.misuseUndisclosedInfo180p4, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected { base with actorUntreatedGainFen := 499_999_999, aggSellingInfo := .established } =
       some ⟨.misuseUndisclosedInfo180p4, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected { base with actorUntreatedGainFen := 500_000_000, aggSellingInfo := .established } =
       some ⟨.misuseUndisclosedInfo180p4, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected { base with untreatedSecuritiesVolumeFen := 4_999_999_999, aggPriorCrime := .established } =
       some ⟨.misuseUndisclosedInfo180p4, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected { base with untreatedSecuritiesVolumeFen := 5_000_000_000, aggPriorCrime := .established } =
       some ⟨.misuseUndisclosedInfo180p4, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected { base with untreatedFuturesMarginFen := 999_999_999, aggSevereImpactOrConsequence := .established } =
       some ⟨.misuseUndisclosedInfo180p4, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected { base with untreatedFuturesMarginFen := 1_000_000_000, aggSevereImpactOrConsequence := .established } =
       some ⟨.misuseUndisclosedInfo180p4, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩) := by
  refine ⟨?_, ?_, by decide⟩
  · intro f
    unfold qualifiesArt180p4EspeciallySerious computeArt180p4GainAndFineBase
    dsimp only
    simp only [and_established_iff, or_established_iff,
      FactStatus.ofBool_eq_established_iff, decide_eq_true_eq, and_assoc]
  · intro f
    unfold routeArt180p4Sentence
    dsimp only
    by_cases h2 : qualifiesArt180p4EspeciallySerious.expected f = .established
    · simp [h2]
    · by_cases h1 : qualifiesArt180p4Serious.expected f = .established <;> simp [h2, h1]

/-- 定理12：全称证明无第6条从重情节时证券成交额与期货保证金对第180条第4款完全无关，并给出拒绝混用第180条第1款与第4款门槛的显式反例及第10条罚金基数。 -/
theorem art180p4_vs_art180p1_volumeIrrelevance_and_thresholdMixing_counterexamples :
    (∀ f secVol futMargin,
      f.aggSellingInfo = .negated →
      f.aggPriorCrime = .negated →
      f.aggPriorAdminPenalty = .negated →
      f.aggSevereImpactOrConsequence = .negated →
      routeArt180p4Sentence.expected
        { f with untreatedSecuritiesVolumeFen := secVol, untreatedFuturesMarginFen := futMargin } =
      routeArt180p4Sentence.expected f) ∧
    (∀ f,
      (computeArt180p4GainAndFineBase.expected f).2 =
        if f.actorActuallyTraded then
          f.actorUntreatedGainFen + f.tippeeUntreatedGainExclActorFen
        else f.tippeeUntreatedGainExclActorFen) ∧
    (let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let noDef : InsiderExculpatoryFacts := ⟨.negated, .negated, .negated, .negated, .negated, .negated, .negated⟩
     let layer : InsiderPresumptionLayerFacts := ⟨.negated, .established, .negated, noDef, .negated⟩
     -- 反例1：2亿元证券成交额 + 99.999999万元违法所得 + 无从重情节：第180条第1款达情节特别严重，第180条第4款不构罪
     let p1Case1 : Art180p1Facts :=
       ⟨.established, layer, .established, .established,
        ⟨20_000_000_000, 0, 0, 0, 99_999_999, 0, 0, true, 0⟩, 0, d, 0, .negated, .negated,
        .negated, .negated, .negated, .negated, d, .negated⟩
     let p4Case1 : Art180p4Facts :=
       ⟨.established, .established, .established, .established,
        20_000_000_000, 0, 99_999_999, 0, true, 0, d, 0, .negated, .negated, .negated, d, .negated⟩
     -- 反例2：50万元违法所得 + 无从重情节：第180条第1款达情节严重，第180条第4款不构罪
     let p1Case2 : Art180p1Facts :=
       ⟨.established, layer, .established, .established,
        ⟨0, 0, 0, 0, 50_000_000, 0, 0, true, 0⟩, 0, d, 0, .negated, .negated,
        .negated, .negated, .negated, .negated, d, .negated⟩
     let p4Case2 : Art180p4Facts :=
       ⟨.established, .established, .established, .established,
        0, 0, 50_000_000, 0, true, 0, d, 0, .negated, .negated, .negated, d, .negated⟩
     routeArt180p1Sentence.expected p1Case1 =
       some ⟨.insiderTradingOrTipping180p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected p4Case1 = none ∧
     routeArt180p1Sentence.expected p1Case2 =
       some ⟨.insiderTradingOrTipping180p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩ ∧
     routeArt180p4Sentence.expected p4Case2 = none ∧
     (computeArt180p4GainAndFineBase.expected { p4Case2 with actorActuallyTraded := false, tippeeUntreatedGainExclActorFen := 120_000_000 }).2 =
       120_000_000) := by
  refine ⟨?_, ?_, by decide⟩
  · intro f secVol futMargin h1 h2 h3 h4
    have hagg :
        f.aggSellingInfo.or
          (f.aggPriorCrime.or
            ((f.aggPriorAdminPenalty.and (FactStatus.ofBool (withinTwoCalendarYears.expected f.adminPenaltyDates))).or
              f.aggSevereImpactOrConsequence)) = .negated := by
      simp [h1, h2, h3, h4, FactStatus.negated_and, FactStatus.negated_or]
    have hq1 :
        qualifiesArt180p4Serious.expected
          { f with untreatedSecuritiesVolumeFen := secVol, untreatedFuturesMarginFen := futMargin } =
        qualifiesArt180p4Serious.expected f := by
      unfold qualifiesArt180p4Serious computeArt180p4GainAndFineBase
      dsimp only
      rw [hagg]
      simp [FactStatus.and_negated, FactStatus.or_negated]
    have hq2 :
        qualifiesArt180p4EspeciallySerious.expected
          { f with untreatedSecuritiesVolumeFen := secVol, untreatedFuturesMarginFen := futMargin } =
        qualifiesArt180p4EspeciallySerious.expected f := by
      unfold qualifiesArt180p4EspeciallySerious computeArt180p4GainAndFineBase
      dsimp only
      rw [hagg]
      simp [FactStatus.and_negated, FactStatus.or_negated]
    unfold routeArt180p4Sentence
    dsimp only
    rw [hq1, hq2]
  · intro f
    rfl

/-! ## 四、第181条 编造并传播虚假信息罪与诱骗投资者买卖证券、期货合约罪 -/

/-- 第181条第1款与第2款两项行为类型。 -/
@[legal_model, legal_non_action] inductive Art181ConductKind where
  | fabricateAndSpreadFalseInfo
  | staffInduceInvestorsFalseInfoOrRecords
  deriving DecidableEq, Repr

@[legal_model] def art181ConductKinds : LegalModel (List Art181ConductKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "1"
        "编造并且传播影响证券、期货交易的虚假信息，扰乱证券、期货交易市场，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "2"
        "证券交易所、期货交易所、证券公司、期货经纪公司的从业人员，证券业协会、期货业协会或者证券期货监督管理部门的工作人员，故意提供虚假信息或者伪造、变造、销毁交易记录，诱骗投资者买卖证券、期货合约，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金；情节特别恶劣的，处五年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金。",
        .relatedProvision, "第181条第2款诱骗投资者买卖证券、期货合约罪。"⟩]
     methods := [.literal]
     conclusion := "第181条分设第1款一般主体编造并传播虚假信息（单档五年以下）与第2款特定机构从业或监管人员诱骗投资者（两档最高十年）。"
     scopeNote := "第181条两款均采用定额罚金，不按违法所得倍比计算。" },
   [.fabricateAndSpreadFalseInfo, .staffInduceInvestorsFalseInfoOrRecords]⟩

@[legal_model] def art181ConductKindMapping :
    LegalModel.EnumerationMapping art181ConductKinds :=
  { entries := [
      ("编造并且传播影响证券、期货交", [.fabricateAndSpreadFalseInfo]),
      ("诱骗投资者买卖证券、期货合约", [.staffInduceInvestorsFalseInfoOrRecords])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第181条第1、2款自然人量刑核验输入事实。 -/
@[legal_model] structure Art181Facts where
  conductKind : Art181ConductKind
  /-- 第2款特殊主体：证券/期货交易所、证券/期货公司从业人员或协会、监管部门工作人员 -/
  isQualifiedStaffOrRegulator : FactStatus
  /-- 第1款要件：扰乱证券、期货交易市场 -/
  disruptsMarket : FactStatus
  /-- 造成严重后果 -/
  causesSeriousConsequence : FactStatus
  /-- 第2款加重档要件：情节特别恶劣 -/
  especiallyEgregiousCircumstance : FactStatus
  deriving DecidableEq, Repr

/-- 第181条第1、2款自然人量刑档位路由。 -/
@[legal_model] def routeArt181Sentence : LegalModel (Art181Facts → Option SecFxSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "2"
        "证券交易所、期货交易所、证券公司、期货经纪公司的从业人员，证券业协会、期货业协会或者证券期货监督管理部门的工作人员，故意提供虚假信息或者伪造、变造、销毁交易记录，诱骗投资者买卖证券、期货合约，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金；情节特别恶劣的，处五年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "1"
        "编造并且传播影响证券、期货交易的虚假信息，扰乱证券、期货交易市场，造成严重后果的，处五年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金。",
        .relatedProvision, "第181条第1款仅设一档法定刑，不含五年以上十年以下加重档。"⟩]
     methods := [.literal]
     conclusion := "第181条第1款最高仅五年以下有期徒刑或拘役并处或单处1万至10万元罚金，即使情节特别恶劣也不升档；第2款以特殊主体资格为必要门禁，依情节特别恶劣与严重后果分设两档。"
     scopeNote := "单位犯第181条前两款罪依第181条第3款由单位犯罪评估函数单独核验。" },
   fun f =>
     match f.conductKind with
     | .fabricateAndSpreadFalseInfo =>
       if f.disruptsMarket == .established && f.causesSeriousConsequence == .established then
         some ⟨.fabricateFalseInfo181p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneFixed10kTo100k⟩
       else none
     | .staffInduceInvestorsFalseInfoOrRecords =>
       if f.isQualifiedStaffOrRegulator != .established then none
       else if f.especiallyEgregiousCircumstance == .established then
         some ⟨.induceInvestors181p2, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFixed20kTo200k⟩
       else if f.causesSeriousConsequence == .established then
         some ⟨.induceInvestors181p2, .upToFiveYearsOrDetention, .concurrentOrStandaloneFixed10kTo100k⟩
       else none⟩

/-- 定理13：无约束全称刻画第181条第1款单档五年封顶与第2款特殊主体门禁及两档定额罚金阶梯。 -/
theorem art181_para1_singleTier_vs_para2_twoTier_and_specialSubjectGate_iff :
    (∀ f,
      f.conductKind = .fabricateAndSpreadFalseInfo →
      routeArt181Sentence.expected f =
        if f.disruptsMarket = .established ∧ f.causesSeriousConsequence = .established then
          some ⟨.fabricateFalseInfo181p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneFixed10kTo100k⟩
        else none) ∧
    (∀ (f : Art181Facts) e1 e2,
      f.conductKind = .fabricateAndSpreadFalseInfo →
      routeArt181Sentence.expected { f with especiallyEgregiousCircumstance := e1 } =
      routeArt181Sentence.expected { f with especiallyEgregiousCircumstance := e2 }) ∧
    (∀ f,
      f.conductKind = .staffInduceInvestorsFalseInfoOrRecords →
      f.isQualifiedStaffOrRegulator ≠ .established →
      routeArt181Sentence.expected f = none) ∧
    (∀ f,
      f.conductKind = .staffInduceInvestorsFalseInfoOrRecords →
      (routeArt181Sentence.expected f =
        some ⟨.induceInvestors181p2, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFixed20kTo200k⟩ ↔
        f.isQualifiedStaffOrRegulator = .established ∧
        f.especiallyEgregiousCircumstance = .established)) ∧
    routeArt181Sentence.expected ⟨.fabricateAndSpreadFalseInfo, .negated, .established, .established, .established⟩ =
      some ⟨.fabricateFalseInfo181p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneFixed10kTo100k⟩ ∧
    routeArt181Sentence.expected ⟨.staffInduceInvestorsFalseInfoOrRecords, .established, .negated, .established, .negated⟩ =
      some ⟨.induceInvestors181p2, .upToFiveYearsOrDetention, .concurrentOrStandaloneFixed10kTo100k⟩ ∧
    routeArt181Sentence.expected ⟨.staffInduceInvestorsFalseInfoOrRecords, .established, .negated, .established, .established⟩ =
      some ⟨.induceInvestors181p2, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFixed20kTo200k⟩ := by
  refine ⟨?_, ?_, ?_, ?_, by decide, by decide, by decide⟩
  · intro f hk
    unfold routeArt181Sentence
    dsimp only
    rw [hk]
    by_cases h1 : f.disruptsMarket = .established <;> by_cases h2 : f.causesSeriousConsequence = .established <;>
      simp [h1, h2]
  · intro f e1 e2 hk
    simp [routeArt181Sentence, hk]
  · intro f hk hns
    unfold routeArt181Sentence
    dsimp only
    rw [hk]
    simp [hns]
  · intro f hk
    unfold routeArt181Sentence
    dsimp only
    rw [hk]
    by_cases hs : f.isQualifiedStaffOrRegulator = .established <;>
      by_cases he : f.especiallyEgregiousCircumstance = .established <;>
      by_cases hc : f.causesSeriousConsequence = .established <;>
      simp [hs, he, hc]

/-! ## 五、第182条 操纵证券、期货市场罪（《刑法修正案（十一）》七项行为与《法释〔2019〕9号》） -/

/-- 现行《刑法》（2024-03-01版，含《刑法修正案（十一）》）第182条第1款七项操纵行为。 -/
@[legal_model, legal_non_action] inductive Art182StatutoryForm where
  | concentratedCapitalOrHoldingsTrading
  | prearrangedCollusiveTrading
  | washTradingControlledAccounts
  | spoofingFrequentCancel
  | falseOrUncertainInfoInducement
  | scalpingPublicRecommendationReverseTrade
  | otherManipulationMethods
  deriving DecidableEq, Repr

@[legal_model] def art182StatutoryForms : LegalModel (List Art182StatutoryForm) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 182 "1"
        "有下列情形之一，操纵证券、期货市场，影响证券、期货交易价格或者证券、期货交易量，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处罚金：\n（一）单独或者合谋，集中资金优势、持股或者持仓优势或者利用信息优势联合或者连续买卖的；\n（二）与他人串通，以事先约定的时间、价格和方式相互进行证券、期货交易的；\n（三）在自己实际控制的帐户之间进行证券交易，或者以自己为交易对象，自买自卖期货合约的；\n（四）不以成交为目的，频繁或者大量申报买入、卖出证券、期货合约并撤销申报的；\n（五）利用虚假或者不确定的重大信息，诱导投资者进行证券、期货交易的；\n（六）对证券、证券发行人、期货交易标的公开作出评价、预测或者投资建议，同时进行反向证券交易或者相关期货交易的；\n（七）以其他方法操纵证券、期货市场的。"
     methods := [.literal]
     conclusion := "经《刑法修正案（十一）》修改后的第182条第1款将操纵证券、期货市场行为由原四项扩充为七项，将虚假申报撤单、虚假不确定重大信息诱导、抢帽子反向交易单列为第4至6项，兜底项顺延为第7项。"
     scopeNote := "构成犯罪均须满足“操纵证券、期货市场，影响证券、期货交易价格或者证券、期货交易量”与“情节严重”。" },
   [.concentratedCapitalOrHoldingsTrading, .prearrangedCollusiveTrading,
    .washTradingControlledAccounts, .spoofingFrequentCancel,
    .falseOrUncertainInfoInducement, .scalpingPublicRecommendationReverseTrade,
    .otherManipulationMethods]⟩

@[legal_model] def art182StatutoryFormMapping :
    LegalModel.EnumerationMapping art182StatutoryForms :=
  { entries := [
      ("集中资金优势、持股或者持仓优", [.concentratedCapitalOrHoldingsTrading]),
      ("以事先约定的时间、价格和方式", [.prearrangedCollusiveTrading]),
      ("在自己实际控制的帐户之间进行", [.washTradingControlledAccounts]),
      ("不以成交为目的，频繁或者大量", [.spoofingFrequentCancel]),
      ("利用虚假或者不确定的重大信息", [.falseOrUncertainInfoInducement]),
      ("公开作出评价、预测或者投资建", [.scalpingPublicRecommendationReverseTrade]),
      ("以其他方法操纵证券、期货市场", [.otherManipulationMethods])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕9号》第1条列举的七项“其他方法”（注意：该2019年解释字面仍援引修十一前“刑法第一百八十二条第一款第四项”）。 -/
@[legal_model, legal_non_action] inductive Fashi2019No9Art1Form where
  | jiFalseOrUncertainInfo
  | jiScalpingReverseTrade
  | jiFakeMajorCorporateEvent
  | jiControlInfoGenerationOrDisclosure
  | jiSpoofingFrequentOrLargeCancel
  | jiCorneringSpotForFutures
  | jiOtherResidualMethods
  deriving DecidableEq, Repr

@[legal_model] def fashi2019No9Art1Forms : LegalModel (List Fashi2019No9Art1Form) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 1, "1"⟩,
        "行为人具有下列情形之一的，可以认定为刑法第一百八十二条第一款第四项规定的“以其他方法操纵证券、期货市场”：\n（一）利用虚假或者不确定的重大信息，诱导投资者作出投资决策，影响证券、期货交易价格或者证券、期货交易量，并进行相关交易或者谋取相关利益的；\n（二）通过对证券及其发行人、上市公司、期货交易标的公开作出评价、预测或者投资建议，误导投资者作出投资决策，影响证券、期货交易价格或者证券、期货交易量，并进行与其评价、预测、投资建议方向相反的证券交易或者相关期货交易的；\n（三）通过策划、实施资产收购或者重组、投资新业务、股权转让、上市公司收购等虚假重大事项，误导投资者作出投资决策，影响证券交易价格或者证券交易量，并进行相关交易或者谋取相关利益的；\n（四）通过控制发行人、上市公司信息的生成或者控制信息披露的内容、时点、节奏，误导投资者作出投资决策，影响证券交易价格或者证券交易量，并进行相关交易或者谋取相关利益的；\n（五）不以成交为目的，频繁申报、撤单或者大额申报、撤单，误导投资者作出投资决策，影响证券、期货交易价格或者证券、期货交易量，并进行与申报相反的交易或者谋取相关利益的；\n（六）通过囤积现货，影响特定期货品种市场行情，并进行相关期货交易的；\n（七）以其他方法操纵证券、期货市场的。"⟩
     methods := [.literal]
     conclusion := "《法释〔2019〕9号》第1条列举七项“其他方法”，文本仍援引修十一前刑法第182条第1款第4项；修十一后其中第1、2、5项已上升为刑法明文第5、6、4项，其余第3、4、6、7项落入现行第7项。"
     scopeNote := "忠实记录2019年司法解释与2021年刑法修正案（十一）的项序滞后，不擅自篡改解释引文。" },
   [.jiFalseOrUncertainInfo, .jiScalpingReverseTrade, .jiFakeMajorCorporateEvent,
    .jiControlInfoGenerationOrDisclosure, .jiSpoofingFrequentOrLargeCancel,
    .jiCorneringSpotForFutures, .jiOtherResidualMethods]⟩

@[legal_model] def fashi2019No9Art1FormMapping :
    LegalModel.EnumerationMapping fashi2019No9Art1Forms :=
  { entries := [
      ("利用虚假或者不确定的重大信息", [.jiFalseOrUncertainInfo]),
      ("公开作出评价、预测或者投资建", [.jiScalpingReverseTrade]),
      ("策划、实施资产收购或者重组", [.jiFakeMajorCorporateEvent]),
      ("控制信息披露的内容、时点、节", [.jiControlInfoGenerationOrDisclosure]),
      ("频繁申报、撤单或者大额申报、", [.jiSpoofingFrequentOrLargeCancel]),
      ("通过囤积现货，影响特定期货品", [.jiCorneringSpotForFutures]),
      ("以其他方法操纵证券、期货市场", [.jiOtherResidualMethods])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕9号》第1条七项与现行《刑法》第182条第1款（修十一）七项的精确映射。 -/
@[legal_model] def mapFashi2019No9Art1ToAmendmentXIArt182 :
    LegalModel (Fashi2019No9Art1Form → Art182StatutoryForm) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 1, "1"⟩,
        "行为人具有下列情形之一的，可以认定为刑法第一百八十二条第一款第四项规定的“以其他方法操纵证券、期货市场”：\n（一）利用虚假或者不确定的重大信息，诱导投资者作出投资决策，影响证券、期货交易价格或者证券、期货交易量，并进行相关交易或者谋取相关利益的；\n（二）通过对证券及其发行人、上市公司、期货交易标的公开作出评价、预测或者投资建议，误导投资者作出投资决策，影响证券、期货交易价格或者证券、期货交易量，并进行与其评价、预测、投资建议方向相反的证券交易或者相关期货交易的；\n（三）通过策划、实施资产收购或者重组、投资新业务、股权转让、上市公司收购等虚假重大事项，误导投资者作出投资决策，影响证券交易价格或者证券交易量，并进行相关交易或者谋取相关利益的；\n（四）通过控制发行人、上市公司信息的生成或者控制信息披露的内容、时点、节奏，误导投资者作出投资决策，影响证券交易价格或者证券交易量，并进行相关交易或者谋取相关利益的；\n（五）不以成交为目的，频繁申报、撤单或者大额申报、撤单，误导投资者作出投资决策，影响证券、期货交易价格或者证券、期货交易量，并进行与申报相反的交易或者谋取相关利益的；\n（六）通过囤积现货，影响特定期货品种市场行情，并进行相关期货交易的；\n（七）以其他方法操纵证券、期货市场的。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 182 "1"
        "有下列情形之一，操纵证券、期货市场，影响证券、期货交易价格或者证券、期货交易量，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处罚金：\n（一）单独或者合谋，集中资金优势、持股或者持仓优势或者利用信息优势联合或者连续买卖的；\n（二）与他人串通，以事先约定的时间、价格和方式相互进行证券、期货交易的；\n（三）在自己实际控制的帐户之间进行证券交易，或者以自己为交易对象，自买自卖期货合约的；\n（四）不以成交为目的，频繁或者大量申报买入、卖出证券、期货合约并撤销申报的；\n（五）利用虚假或者不确定的重大信息，诱导投资者进行证券、期货交易的；\n（六）对证券、证券发行人、期货交易标的公开作出评价、预测或者投资建议，同时进行反向证券交易或者相关期货交易的；\n（七）以其他方法操纵证券、期货市场的。",
        .relatedProvision, "修十一后第182条第1款第4、5、6项吸收原司法解释第1条第5、1、2项，兜底项移至第7项。"⟩]
     methods := [.systematic]
     conclusion := "司法解释第1条第5、1、2项分别对应修十一后第182条第1款第4、5、6项，第3、4、6、7项对应现行第7项兜底条款。"
     scopeNote := "仅作规范序位映射，同时保留解释第1条尚引用“第四项”的文本滞后记录。" },
   fun
     | .jiSpoofingFrequentOrLargeCancel => .spoofingFrequentCancel
     | .jiFalseOrUncertainInfo => .falseOrUncertainInfoInducement
     | .jiScalpingReverseTrade => .scalpingPublicRecommendationReverseTrade
     | .jiFakeMajorCorporateEvent => .otherManipulationMethods
     | .jiControlInfoGenerationOrDisclosure => .otherManipulationMethods
     | .jiCorneringSpotForFutures => .otherManipulationMethods
     | .jiOtherResidualMethods => .otherManipulationMethods⟩

/-- 《法释〔2019〕9号》第3条：50万元/500万元减半违法所得配套的七项从重情节。 -/
@[legal_model, legal_non_action] inductive ManipulationAggravatingFactor where
  | issuerOrControllerActor
  | acquirerOrRestructuringPartyActor
  | continuesDuringKnownInvestigation
  | priorManipulationCrime
  | adminPenaltyWithinTwoYears
  | duringAbnormalMarketVolatility
  | severeSocialImpactOrConsequence
  deriving DecidableEq, Repr

@[legal_model] def manipulationAggravatingFactors :
    LegalModel (List ManipulationAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 3, "1"⟩,
        "操纵证券、期货市场，违法所得数额在五十万元以上，具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节严重”：\n（一）发行人、上市公司及其董事、监事、高级管理人员、控股股东或者实际控制人实施操纵证券、期货市场行为的；\n（二）收购人、重大资产重组的交易对方及其董事、监事、高级管理人员、控股股东或者实际控制人实施操纵证券、期货市场行为的；\n（三）行为人明知操纵证券、期货市场行为被有关部门调查，仍继续实施的；\n（四）因操纵证券、期货市场行为受过刑事追究的；\n（五）二年内因操纵证券、期货市场行为受过行政处罚的；\n（六）在市场出现重大异常波动等特定时段操纵证券、期货市场的；\n（七）造成恶劣社会影响或者其他严重后果的。"⟩
     methods := [.literal]
     conclusion := "《法释〔2019〕9号》第3条列明七项从重情形，与违法所得50万元以上结合构成“情节严重”，并由第4条第2款援引与违法所得500万元以上结合构成“情节特别严重”。"
     scopeNote := "第5项“二年内”以公历精确期间核验。" },
   [.issuerOrControllerActor, .acquirerOrRestructuringPartyActor,
    .continuesDuringKnownInvestigation, .priorManipulationCrime,
    .adminPenaltyWithinTwoYears, .duringAbnormalMarketVolatility,
    .severeSocialImpactOrConsequence]⟩

@[legal_model] def manipulationAggravatingFactorMapping :
    LegalModel.EnumerationMapping manipulationAggravatingFactors :=
  { entries := [
      ("发行人、上市公司及其董事、监", [.issuerOrControllerActor]),
      ("收购人、重大资产重组的交易对", [.acquirerOrRestructuringPartyActor]),
      ("明知操纵证券、期货市场行为被", [.continuesDuringKnownInvestigation]),
      ("因操纵证券、期货市场行为受过", [.priorManipulationCrime]),
      ("二年内因操纵证券、期货市场行", [.adminPenaltyWithinTwoYears]),
      ("在市场出现重大异常波动等特定", [.duringAbnormalMarketVolatility]),
      ("造成恶劣社会影响或者其他严重", [.severeSocialImpactOrConsequence])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕9号》第5条：“自己实际控制的账户”五类情形（第2款但书仅适用于第1至3项）。 -/
@[legal_model, legal_non_action] inductive ControlledAccountCategory where
  | ownNameOpenedAndUsed
  | fundsTransferredAndBearsPnl
  | otherManagedOrControlledAccount
  | investmentOrAgreementDecisionPower
  | otherProvenDecisionPowerAccount
  deriving DecidableEq, Repr

@[legal_model] def controlledAccountCategories : LegalModel (List ControlledAccountCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 5, "1"⟩,
        "下列账户应当认定为刑法第一百八十二条中规定的“自己实际控制的账户”：\n（一）行为人以自己名义开户并使用的实名账户；\n（二）行为人向账户转入或者从账户转出资金，并承担实际损益的他人账户；\n（三）行为人通过第一项、第二项以外的方式管理、支配或者使用的他人账户；\n（四）行为人通过投资关系、协议等方式对账户内资产行使交易决策权的他人账户；\n（五）其他有证据证明行为人具有交易决策权的账户。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 5, "2"⟩,
          "有证据证明行为人对前款第一项至第三项账户内资产没有交易决策权的除外。"⟩,
        .relatedProvision, "第5条第2款无交易决策权反证排除仅适用于前款第1至3项。"⟩]
     methods := [.literal]
     conclusion := "第5条将实际控制账户分为前3项外观/资金/支配推定类与后2项直接决策权证明类；第2款无交易决策权除外条款仅作用于第1至3项。"
     scopeNote := "第4、5项本身以具有交易决策权为积极前提。" },
   [.ownNameOpenedAndUsed, .fundsTransferredAndBearsPnl, .otherManagedOrControlledAccount,
    .investmentOrAgreementDecisionPower, .otherProvenDecisionPowerAccount]⟩

@[legal_model] def controlledAccountCategoryMapping :
    LegalModel.EnumerationMapping controlledAccountCategories :=
  { entries := [
      ("以自己名义开户并使用的实名账", [.ownNameOpenedAndUsed]),
      ("承担实际损益的他人账户", [.fundsTransferredAndBearsPnl]),
      ("管理、支配或者使用的他人账户", [.otherManagedOrControlledAccount]),
      ("通过投资关系、协议等方式对账", [.investmentOrAgreementDecisionPower]),
      ("其他有证据证明行为人具有交易", [.otherProvenDecisionPowerAccount])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第5条实际控制账户核验输入。 -/
@[legal_model] structure ControlledAccountFacts where
  category : ControlledAccountCategory
  /-- 类别本身前提是否确证（如实名开户使用 / 转资担损益 / 支配使用 / 投资协议或证据证明有交易决策权） -/
  categoryPredicateEstablished : FactStatus
  /-- 第5条第2款：是否有证据证明行为人对账户内资产没有交易决策权 -/
  evidenceProvesNoDecisionPower : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2019〕9号》第5条实际控制账户核验（对第1至3项适用第2款反证除外，对第4、5项直接以决策权前提为准）。 -/
@[legal_model] def evaluateControlledAccountArt5 :
    LegalModel (ControlledAccountFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 5, "2"⟩,
        "有证据证明行为人对前款第一项至第三项账户内资产没有交易决策权的除外。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 5, "1"⟩,
          "下列账户应当认定为刑法第一百八十二条中规定的“自己实际控制的账户”：\n（一）行为人以自己名义开户并使用的实名账户；\n（二）行为人向账户转入或者从账户转出资金，并承担实际损益的他人账户；\n（三）行为人通过第一项、第二项以外的方式管理、支配或者使用的他人账户；\n（四）行为人通过投资关系、协议等方式对账户内资产行使交易决策权的他人账户；\n（五）其他有证据证明行为人具有交易决策权的账户。"⟩,
        .relatedProvision, "第5条第1款五类实际控制账户。"⟩]
     methods := [.literal]
     conclusion := "第1至3项账户在类别前提确证且无决策权反证确证为否定时认定为实际控制账户；第4、5项以正面决策权前提确证为准，不叠加第2款反证字段。"
     scopeNote := "三值逻辑保真，任一必要事实未决时不折叠为否定。" },
   fun f =>
     match f.category with
     | .ownNameOpenedAndUsed | .fundsTransferredAndBearsPnl | .otherManagedOrControlledAccount =>
       f.categoryPredicateEstablished.and f.evidenceProvesNoDecisionPower.not
     | .investmentOrAgreementDecisionPower | .otherProvenDecisionPowerAccount =>
       f.categoryPredicateEstablished⟩

/-- 无浮点整数交叉相乘：持股比例 ≥ 10%（`0 < totalFloat ∧ held ≤ totalFloat ∧ totalFloat ≤ 10 * held`）。 -/
@[legal_model] def meetsFloatShare10Pct : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 2, "1"⟩,
        "操纵证券、期货市场，具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节严重”：\n（一）持有或者实际控制证券的流通股份数量达到该证券的实际流通股份总量百分之十以上，实施刑法第一百八十二条第一款第一项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之二十以上的；\n（二）实施刑法第一百八十二条第一款第二项、第三项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之二十以上的；\n（三）实施本解释第一条第一项至第四项操纵证券市场行为，证券交易成交额在一千万元以上的；\n（四）实施刑法第一百八十二条第一款第一项及本解释第一条第六项操纵期货市场行为，实际控制的账户合并持仓连续十个交易日的最高值超过期货交易所限仓标准的二倍，累计成交量达到同期该期货合约总成交量百分之二十以上，且期货交易占用保证金数额在五百万元以上的；\n（五）实施刑法第一百八十二条第一款第二项、第三项及本解释第一条第一项、第二项操纵期货市场行为，实际控制的账户连续十个交易日的累计成交量达到同期该期货合约总成交量百分之二十以上，且期货交易占用保证金数额在五百万元以上的；\n（六）实施本解释第一条第五项操纵证券、期货市场行为，当日累计撤回申报量达到同期该证券、期货合约总申报量百分之五十以上，且证券撤回申报额在一千万元以上、撤回申报的期货合约占用保证金数额在五百万元以上的；\n（七）实施操纵证券、期货市场行为，违法所得数额在一百万元以上的。"⟩
     methods := [.literal]
     conclusion := "以无浮点整数交叉相乘核验“达到实际流通股份总量百分之十以上”（含本数），分母为零或持股量超过流通总量一律 fail-closed 返回 `false`。"
     scopeNote := "适用于第2条第1项与第4条第1项。" },
   fun heldShares totalFloatShares =>
     decide (0 < totalFloatShares ∧ heldShares ≤ totalFloatShares ∧ totalFloatShares ≤ heldShares * 10)⟩

/-- 无浮点整数交叉相乘：累计成交量或当日撤单量百分比（支持 20% 与 50% 精确核验，零分母或越界 fail-closed）。 -/
@[legal_model] def meetsManipulationVolumeRatioPct : LegalModel (Nat → Nat → Nat → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 4, "1"⟩,
        "具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节特别严重”：\n（一）持有或者实际控制证券的流通股份数量达到该证券的实际流通股份总量百分之十以上，实施刑法第一百八十二条第一款第一项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之五十以上的；\n（二）实施刑法第一百八十二条第一款第二项、第三项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之五十以上的；\n（三）实施本解释第一条第一项至第四项操纵证券市场行为，证券交易成交额在五千万元以上的；\n（四）实施刑法第一百八十二条第一款第一项及本解释第一条第六项操纵期货市场行为，实际控制的账户合并持仓连续十个交易日的最高值超过期货交易所限仓标准的五倍，累计成交量达到同期该期货合约总成交量百分之五十以上，且期货交易占用保证金数额在二千五百万元以上的；\n（五）实施刑法第一百八十二条第一款第二项、第三项及本解释第一条第一项、第二项操纵期货市场行为，实际控制的账户连续十个交易日的累计成交量达到同期该期货合约总成交量百分之五十以上，且期货交易占用保证金数额在二千五百万元以上的；\n（六）实施操纵证券、期货市场行为，违法所得数额在一千万元以上的。"⟩
     methods := [.literal]
     conclusion := "以 `0 < marketTotal ∧ actorVol ≤ marketTotal ∧ marketTotal * pct ≤ actorVol * 100` 精确核验 20% / 50% 占比门槛（含本数）。"
     scopeNote := "杜绝浮点舍入误差；输入 `pct` 须大于零且不超过 100。" },
   fun actorVol marketTotal pct =>
     decide (0 < marketTotal ∧ 0 < pct ∧ pct ≤ 100 ∧ actorVol ≤ marketTotal ∧
       marketTotal * pct ≤ actorVol * 100)⟩

/-- 严格大于倍数的期货限仓超限核验（“超过期货交易所限仓标准的二倍/五倍”，严格 `>` 而非 `≥`）。 -/
@[legal_model] def exceedsFuturesPositionLimitMultiple : LegalModel (Nat → Nat → Nat → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 9, "2"⟩,
        "本解释所称“连续十个交易日”，是指证券、期货市场开市交易的连续十个交易日，并非指行为人连续交易的十个交易日。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 2, "1"⟩,
          "操纵证券、期货市场，具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节严重”：\n（一）持有或者实际控制证券的流通股份数量达到该证券的实际流通股份总量百分之十以上，实施刑法第一百八十二条第一款第一项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之二十以上的；\n（二）实施刑法第一百八十二条第一款第二项、第三项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之二十以上的；\n（三）实施本解释第一条第一项至第四项操纵证券市场行为，证券交易成交额在一千万元以上的；\n（四）实施刑法第一百八十二条第一款第一项及本解释第一条第六项操纵期货市场行为，实际控制的账户合并持仓连续十个交易日的最高值超过期货交易所限仓标准的二倍，累计成交量达到同期该期货合约总成交量百分之二十以上，且期货交易占用保证金数额在五百万元以上的；\n（五）实施刑法第一百八十二条第一款第二项、第三项及本解释第一条第一项、第二项操纵期货市场行为，实际控制的账户连续十个交易日的累计成交量达到同期该期货合约总成交量百分之二十以上，且期货交易占用保证金数额在五百万元以上的；\n（六）实施本解释第一条第五项操纵证券、期货市场行为，当日累计撤回申报量达到同期该证券、期货合约总申报量百分之五十以上，且证券撤回申报额在一千万元以上、撤回申报的期货合约占用保证金数额在五百万元以上的；\n（七）实施操纵证券、期货市场行为，违法所得数额在一百万元以上的。"⟩,
        .relatedProvision, "第2条第4项与第4条第4项均使用“超过……二倍/五倍”严格不等式措辞。"⟩]
     methods := [.literal]
     conclusion := "期货合并持仓最高值须严格大于限仓标准乘以倍数（`0 < limit ∧ limit * mult < peak`），恰好等于二倍或五倍不满足“超过”。"
     scopeNote := "与刑法第99条“以上”含本数形成鲜明边界对照。" },
   fun peakPosition positionLimit mult =>
     decide (0 < positionLimit ∧ positionLimit * mult < peakPosition)⟩

/-- 第182条操纵证券、期货市场罪（《法释〔2019〕9号》第2、3、4、6、9、10条）完整核验输入。 -/
@[legal_model] structure Art182ManipulationFacts where
  /-- 操纵市场并影响交易价格或者交易量的基础要件 -/
  manipulatesAndAffectsPriceOrVolume : FactStatus
  /-- 市场标的类别：true 为期货市场，false 为证券市场 -/
  isFuturesMarket : Bool
  /-- 是否在全国中小企业股份转让系统（新三板）实施（第10条排除第2条第1、2项及第4条第1、2项） -/
  isNeeqMarket : Bool
  /-- 属于刑法第182条第1款第1项（集中资金/持股/持仓/信息优势连续买卖） -/
  isItem1Concentrated : Bool
  /-- 属于刑法第182条第1款第2、3项（约定交易 / 对倒自买自卖） -/
  isItem2Or3CollusiveOrWash : Bool
  /-- 属于《法释〔2019〕9号》第1条第1、2项（虚假信息诱导 / 抢帽子反向交易） -/
  isJiItem1Or2InfoOrScalping : Bool
  /-- 属于《法释〔2019〕9号》第1条第3、4项（虚假重大事项 / 控制信息生成披露） -/
  isJiItem3Or4FakeEventOrControlDisclosure : Bool
  /-- 属于《法释〔2019〕9号》第1条第5项（修十一第182条第1款第4项：虚假申报撤单） -/
  isJiItem5Spoofing : Bool
  /-- 属于《法释〔2019〕9号》第1条第6项（囤积现货操纵期货） -/
  isJiItem6SpotCornering : Bool
  /-- 证券、期货市场开市交易的连续交易日数（自然数交易日计数，非公历日，第9条第2款要求 ≥ 10） -/
  marketOpenConsecutiveTradingDays : Nat
  /-- 行为人自身连续交易的交易日数（第9条第2款明确“并非指行为人连续交易的十个交易日”，不作为要件） -/
  actorConsecutiveTradingDays : Nat
  /-- 持有或实际控制的证券流通股份数量 -/
  heldOrControlledFloatShares : Nat
  /-- 该证券实际流通股份总量 -/
  totalFloatShares : Nat
  /-- 连续十个市场开市交易日内行为人累计成交量 -/
  actorCumulativeVolume10d : Nat
  /-- 同期市场总成交量 -/
  marketTotalVolume10d : Nat
  /-- 证券交易成交额（分，第2条第3项 / 第4条第3项） -/
  securitiesTurnoverFen : Nat
  /-- 期货账户合并持仓连续十个交易日最高值 -/
  futuresPeakCombinedPosition10d : Nat
  /-- 期货交易所限仓标准 -/
  futuresExchangePositionLimit : Nat
  /-- 期货交易占用保证金数额（分） -/
  futuresMarginFen : Nat
  /-- 虚假申报撤单：当日累计撤回申报量 -/
  sameDayWithdrawnOrderVolume : Nat
  /-- 虚假申报撤单：同期该证券、期货合约总申报量 -/
  sameDayMarketTotalOrderVolume : Nat
  /-- 虚假申报撤单：证券撤回申报额（分） -/
  spoofingSecuritiesWithdrawnAmountFen : Nat
  /-- 虚假申报撤单：撤回申报的期货合约占用保证金数额（分） -/
  spoofingFuturesWithdrawnMarginFen : Nat
  /-- 累计未经处理的违法所得数额（分，第6、9条） -/
  untreatedIllegalGainFen : Nat
  /-- 第3条第1至4、6、7项从重情节（发行人高管/收购人/调查期继续/曾受刑事追究/异常波动时段/恶劣影响） -/
  aggNonAdminFactor : FactStatus
  /-- 第3条第5项：因操纵证券、期货市场行为受过行政处罚 -/
  aggPriorAdminPenalty : FactStatus
  /-- 第3条第5项公历二年行政处罚窗口起止日期 -/
  adminPenaltyDates : Ymd × Ymd
  deriving DecidableEq, Repr

/-- 《法释〔2019〕9号》第2、3、9、10条：第182条操纵市场“情节严重”核验。 -/
@[legal_model] def qualifiesArt182Serious : LegalModel (Art182ManipulationFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 2, "1"⟩,
        "操纵证券、期货市场，具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节严重”：\n（一）持有或者实际控制证券的流通股份数量达到该证券的实际流通股份总量百分之十以上，实施刑法第一百八十二条第一款第一项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之二十以上的；\n（二）实施刑法第一百八十二条第一款第二项、第三项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之二十以上的；\n（三）实施本解释第一条第一项至第四项操纵证券市场行为，证券交易成交额在一千万元以上的；\n（四）实施刑法第一百八十二条第一款第一项及本解释第一条第六项操纵期货市场行为，实际控制的账户合并持仓连续十个交易日的最高值超过期货交易所限仓标准的二倍，累计成交量达到同期该期货合约总成交量百分之二十以上，且期货交易占用保证金数额在五百万元以上的；\n（五）实施刑法第一百八十二条第一款第二项、第三项及本解释第一条第一项、第二项操纵期货市场行为，实际控制的账户连续十个交易日的累计成交量达到同期该期货合约总成交量百分之二十以上，且期货交易占用保证金数额在五百万元以上的；\n（六）实施本解释第一条第五项操纵证券、期货市场行为，当日累计撤回申报量达到同期该证券、期货合约总申报量百分之五十以上，且证券撤回申报额在一千万元以上、撤回申报的期货合约占用保证金数额在五百万元以上的；\n（七）实施操纵证券、期货市场行为，违法所得数额在一百万元以上的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 3, "1"⟩,
          "操纵证券、期货市场，违法所得数额在五十万元以上，具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节严重”：\n（一）发行人、上市公司及其董事、监事、高级管理人员、控股股东或者实际控制人实施操纵证券、期货市场行为的；\n（二）收购人、重大资产重组的交易对方及其董事、监事、高级管理人员、控股股东或者实际控制人实施操纵证券、期货市场行为的；\n（三）行为人明知操纵证券、期货市场行为被有关部门调查，仍继续实施的；\n（四）因操纵证券、期货市场行为受过刑事追究的；\n（五）二年内因操纵证券、期货市场行为受过行政处罚的；\n（六）在市场出现重大异常波动等特定时段操纵证券、期货市场的；\n（七）造成恶劣社会影响或者其他严重后果的。"⟩,
        .relatedProvision, "第3条规定违法所得50万元以上并具备七项从重之一成立情节严重。"⟩,
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 10, "1"⟩,
          "对于在全国中小企业股份转让系统中实施操纵证券市场行为，社会危害性大，严重破坏公平公正的市场秩序的，比照本解释的规定执行，但本解释第二条第一项、第二项和第四条第一项、第二项除外。"⟩,
        .relatedProvision, "第10条排除新三板适用第2条第1、2项。"⟩]
     methods := [.literal, .systematic]
     conclusion := "完整整合《法释〔2019〕9号》第2条七项量化路径、第3条50万元加从重路径、第9条第2款市场开市连续10个交易日及第10条新三板排除规则。"
     scopeNote := "成交量、持股量与撤单量比例全部采用无浮点整数交叉相乘。" },
   fun f =>
     let tenMarketDays := decide (10 ≤ f.marketOpenConsecutiveTradingDays)
     let vol20 := meetsManipulationVolumeRatioPct.expected f.actorCumulativeVolume10d f.marketTotalVolume10d 20
     let item1 :=
       !f.isFuturesMarket && !f.isNeeqMarket && f.isItem1Concentrated && tenMarketDays &&
       meetsFloatShare10Pct.expected f.heldOrControlledFloatShares f.totalFloatShares && vol20
     let item2 :=
       !f.isFuturesMarket && !f.isNeeqMarket && f.isItem2Or3CollusiveOrWash && tenMarketDays && vol20
     let item3 :=
       !f.isFuturesMarket && (f.isJiItem1Or2InfoOrScalping || f.isJiItem3Or4FakeEventOrControlDisclosure) &&
       decide (1_000_000_000 ≤ f.securitiesTurnoverFen)
     let item4 :=
       f.isFuturesMarket && (f.isItem1Concentrated || f.isJiItem6SpotCornering) && tenMarketDays &&
       exceedsFuturesPositionLimitMultiple.expected f.futuresPeakCombinedPosition10d f.futuresExchangePositionLimit 2 &&
       vol20 && decide (500_000_000 ≤ f.futuresMarginFen)
     let item5 :=
       f.isFuturesMarket && (f.isItem2Or3CollusiveOrWash || f.isJiItem1Or2InfoOrScalping) && tenMarketDays &&
       vol20 && decide (500_000_000 ≤ f.futuresMarginFen)
     let item6 :=
       f.isJiItem5Spoofing &&
       meetsManipulationVolumeRatioPct.expected f.sameDayWithdrawnOrderVolume f.sameDayMarketTotalOrderVolume 50 &&
       (if f.isFuturesMarket then decide (500_000_000 ≤ f.spoofingFuturesWithdrawnMarginFen)
        else decide (1_000_000_000 ≤ f.spoofingSecuritiesWithdrawnAmountFen))
     let item7 := decide (100_000_000 ≤ f.untreatedIllegalGainFen)
     let art2 := FactStatus.ofBool (item1 || item2 || item3 || item4 || item5 || item6 || item7)
     let adminIn2Y := withinTwoCalendarYears.expected f.adminPenaltyDates
     let hasAgg := f.aggNonAdminFactor.or (f.aggPriorAdminPenalty.and (FactStatus.ofBool adminIn2Y))
     let art3 := (FactStatus.ofBool (decide (50_000_000 ≤ f.untreatedIllegalGainFen))).and hasAgg
     f.manipulatesAndAffectsPriceOrVolume.and (art2.or art3)⟩

/-- 《法释〔2019〕9号》第4、9、10条：第182条操纵市场“情节特别严重”核验（注意：字面未设第2条第6项虚假申报撤单的独立升档项）。 -/
@[legal_model] def qualifiesArt182EspeciallySerious : LegalModel (Art182ManipulationFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
        "2019-07-01", 4, "2"⟩,
        "实施操纵证券、期货市场行为，违法所得数额在五百万元以上，并具有本解释第三条规定的七种情形之一的，应当认定为“情节特别严重”。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 4, "1"⟩,
          "具有下列情形之一的，应当认定为刑法第一百八十二条第一款规定的“情节特别严重”：\n（一）持有或者实际控制证券的流通股份数量达到该证券的实际流通股份总量百分之十以上，实施刑法第一百八十二条第一款第一项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之五十以上的；\n（二）实施刑法第一百八十二条第一款第二项、第三项操纵证券市场行为，连续十个交易日的累计成交量达到同期该证券总成交量百分之五十以上的；\n（三）实施本解释第一条第一项至第四项操纵证券市场行为，证券交易成交额在五千万元以上的；\n（四）实施刑法第一百八十二条第一款第一项及本解释第一条第六项操纵期货市场行为，实际控制的账户合并持仓连续十个交易日的最高值超过期货交易所限仓标准的五倍，累计成交量达到同期该期货合约总成交量百分之五十以上，且期货交易占用保证金数额在二千五百万元以上的；\n（五）实施刑法第一百八十二条第一款第二项、第三项及本解释第一条第一项、第二项操纵期货市场行为，实际控制的账户连续十个交易日的累计成交量达到同期该期货合约总成交量百分之五十以上，且期货交易占用保证金数额在二千五百万元以上的；\n（六）实施操纵证券、期货市场行为，违法所得数额在一千万元以上的。"⟩,
        .relatedProvision, "第4条第1款仅包含六项，不含第2条第6项虚假申报撤单对应的独立撤单升档项。"⟩,
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 10, "1"⟩,
          "对于在全国中小企业股份转让系统中实施操纵证券市场行为，社会危害性大，严重破坏公平公正的市场秩序的，比照本解释的规定执行，但本解释第二条第一项、第二项和第四条第一项、第二项除外。"⟩,
        .relatedProvision, "第10条排除新三板适用第4条第1、2项。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第4条第1款将成交量占比升至50%、证券成交额升至5000万、期货限仓超限升至>5倍且保证金升至2500万、违法所得升至1000万（或500万+第3条从重），但未对虚假申报撤单设置独立撤单占比/金额升档条款。"
     scopeNote := "虚假申报撤单仅能凭违法所得路径（第4条第6项或第4条第2款）进入情节特别严重，不自行补全缺项。" },
   fun f =>
     let tenMarketDays := decide (10 ≤ f.marketOpenConsecutiveTradingDays)
     let vol50 := meetsManipulationVolumeRatioPct.expected f.actorCumulativeVolume10d f.marketTotalVolume10d 50
     let item1 :=
       !f.isFuturesMarket && !f.isNeeqMarket && f.isItem1Concentrated && tenMarketDays &&
       meetsFloatShare10Pct.expected f.heldOrControlledFloatShares f.totalFloatShares && vol50
     let item2 :=
       !f.isFuturesMarket && !f.isNeeqMarket && f.isItem2Or3CollusiveOrWash && tenMarketDays && vol50
     let item3 :=
       !f.isFuturesMarket && (f.isJiItem1Or2InfoOrScalping || f.isJiItem3Or4FakeEventOrControlDisclosure) &&
       decide (5_000_000_000 ≤ f.securitiesTurnoverFen)
     let item4 :=
       f.isFuturesMarket && (f.isItem1Concentrated || f.isJiItem6SpotCornering) && tenMarketDays &&
       exceedsFuturesPositionLimitMultiple.expected f.futuresPeakCombinedPosition10d f.futuresExchangePositionLimit 5 &&
       vol50 && decide (2_500_000_000 ≤ f.futuresMarginFen)
     let item5 :=
       f.isFuturesMarket && (f.isItem2Or3CollusiveOrWash || f.isJiItem1Or2InfoOrScalping) && tenMarketDays &&
       vol50 && decide (2_500_000_000 ≤ f.futuresMarginFen)
     let item6 := decide (1_000_000_000 ≤ f.untreatedIllegalGainFen)
     let para1 := FactStatus.ofBool (item1 || item2 || item3 || item4 || item5 || item6)
     let adminIn2Y := withinTwoCalendarYears.expected f.adminPenaltyDates
     let hasAgg := f.aggNonAdminFactor.or (f.aggPriorAdminPenalty.and (FactStatus.ofBool adminIn2Y))
     let para2 := (FactStatus.ofBool (decide (500_000_000 ≤ f.untreatedIllegalGainFen))).and hasAgg
     f.manipulatesAndAffectsPriceOrVolume.and (para1.or para2)⟩

/-- 第182条操纵证券、期货市场罪自然人量刑档位路由。 -/
@[legal_model] def routeArt182Sentence : LegalModel (Art182ManipulationFacts → Option SecFxSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 182 "1"
        "有下列情形之一，操纵证券、期货市场，影响证券、期货交易价格或者证券、期货交易量，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节特别严重的，处五年以上十年以下有期徒刑，并处罚金：\n（一）单独或者合谋，集中资金优势、持股或者持仓优势或者利用信息优势联合或者连续买卖的；\n（二）与他人串通，以事先约定的时间、价格和方式相互进行证券、期货交易的；\n（三）在自己实际控制的帐户之间进行证券交易，或者以自己为交易对象，自买自卖期货合约的；\n（四）不以成交为目的，频繁或者大量申报买入、卖出证券、期货合约并撤销申报的；\n（五）利用虚假或者不确定的重大信息，诱导投资者进行证券、期货交易的；\n（六）对证券、证券发行人、期货交易标的公开作出评价、预测或者投资建议，同时进行反向证券交易或者相关期货交易的；\n（七）以其他方法操纵证券、期货市场的。"
     methods := [.literal]
     conclusion := "情节特别严重确证时适用五至十年有期徒刑并处罚金；否则情节严重确证时适用五年以下有期徒刑或拘役并处或单处罚金。"
     scopeNote := "单位犯第182条罪依第182条第2款及《法释〔2019〕9号》第8条全额转致本路由。" },
   fun f =>
     if qualifiesArt182EspeciallySerious.expected f == .established then
       some ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩
     else if qualifiesArt182Serious.expected f == .established then
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩
     else none⟩

/-- 定理14：全称证成《法释〔2019〕9号》第1条七项与《刑法修正案（十一）》第182条第1款七项的精确对应（揭示2019年解释仍援引修十一前“第四项”的序位滞后）。 -/
theorem art182_amendmentXI_vs_fashi2019No9_crosswalk_and_citationLag :
    (∀ form,
      mapFashi2019No9Art1ToAmendmentXIArt182.expected form = .otherManipulationMethods ↔
        form = .jiFakeMajorCorporateEvent ∨
        form = .jiControlInfoGenerationOrDisclosure ∨
        form = .jiCorneringSpotForFutures ∨
        form = .jiOtherResidualMethods) ∧
    mapFashi2019No9Art1ToAmendmentXIArt182.expected .jiSpoofingFrequentOrLargeCancel = .spoofingFrequentCancel ∧
    mapFashi2019No9Art1ToAmendmentXIArt182.expected .jiFalseOrUncertainInfo = .falseOrUncertainInfoInducement ∧
    mapFashi2019No9Art1ToAmendmentXIArt182.expected .jiScalpingReverseTrade = .scalpingPublicRecommendationReverseTrade := by
  refine ⟨?_, by decide, by decide, by decide⟩
  intro form
  cases form <;> simp [mapFashi2019No9Art1ToAmendmentXIArt182]

/-- 定理15：全称刻画无浮点整数交叉相乘比例（10%流通股、20%/50%成交量、50%撤单量，含零分母与分子越界 fail-closed）及期货限仓严格大于倍数（“超过”对比“以上”）。 -/
theorem art182_crossMultiply_shareVolumeWithdraw_and_strictPositionExceeds_iff :
    (∀ held total,
      meetsFloatShare10Pct.expected held total = true ↔
        0 < total ∧ held ≤ total ∧ total ≤ held * 10) ∧
    (∀ actorVol marketTotal pct,
      meetsManipulationVolumeRatioPct.expected actorVol marketTotal pct = true ↔
        0 < marketTotal ∧ 0 < pct ∧ pct ≤ 100 ∧ actorVol ≤ marketTotal ∧
        marketTotal * pct ≤ actorVol * 100) ∧
    (∀ peak limit mult,
      exceedsFuturesPositionLimitMultiple.expected peak limit mult = true ↔
        0 < limit ∧ limit * mult < peak) ∧
    meetsFloatShare10Pct.expected 100 1000 = true ∧
    meetsFloatShare10Pct.expected 99 1000 = false ∧
    meetsFloatShare10Pct.expected 10 0 = false ∧
    meetsFloatShare10Pct.expected 1001 1000 = false ∧
    meetsManipulationVolumeRatioPct.expected 200 1000 20 = true ∧
    meetsManipulationVolumeRatioPct.expected 199 1000 20 = false ∧
    meetsManipulationVolumeRatioPct.expected 500 1000 50 = true ∧
    meetsManipulationVolumeRatioPct.expected 499 1000 50 = false ∧
    meetsManipulationVolumeRatioPct.expected 1001 1000 50 = false ∧
    exceedsFuturesPositionLimitMultiple.expected 200 100 2 = false ∧
    exceedsFuturesPositionLimitMultiple.expected 201 100 2 = true ∧
    exceedsFuturesPositionLimitMultiple.expected 500 100 5 = false ∧
    exceedsFuturesPositionLimitMultiple.expected 501 100 5 = true ∧
    exceedsFuturesPositionLimitMultiple.expected 100 0 2 = false := by
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro held total; simp [meetsFloatShare10Pct]
  · intro actorVol marketTotal pct; simp [meetsManipulationVolumeRatioPct]
  · intro peak limit mult; simp [exceedsFuturesPositionLimitMultiple]

/-- 定理16：全称证明《法释〔2019〕9号》第9条第2款“连续十个交易日”以市场开市连续交易日（`Nat` ≥ 10）为准，行为人自身连续交易日数完全无关。 -/
theorem art182_fashi2019No9_art9_marketOpenTradingDays_vs_actorDaysIrrelevance :
    (∀ (f : Art182ManipulationFacts) a1 a2,
      qualifiesArt182Serious.expected { f with actorConsecutiveTradingDays := a1 } =
      qualifiesArt182Serious.expected { f with actorConsecutiveTradingDays := a2 }) ∧
    (∀ (f : Art182ManipulationFacts) a1 a2,
      qualifiesArt182EspeciallySerious.expected { f with actorConsecutiveTradingDays := a1 } =
      qualifiesArt182EspeciallySerious.expected { f with actorConsecutiveTradingDays := a2 }) ∧
    (let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let base : Art182ManipulationFacts :=
       ⟨.established, false, false, true, false, false, false, false, false,
        9, 100, 100, 1000, 200, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0, .negated, .negated, d⟩
     qualifiesArt182Serious.expected base = .negated ∧
     qualifiesArt182Serious.expected { base with marketOpenConsecutiveTradingDays := 10, actorConsecutiveTradingDays := 1 } =
       .established) := by
  refine ⟨?_, ?_, by decide⟩
  · intro f a1 a2; rfl
  · intro f a1 a2; rfl

/-- 定理17：全称刻画《法释〔2019〕9号》第5条实际控制账户认定及第2款反证除外条款仅作用于第1至3项的精确范围。 -/
theorem art182_fashi2019No9_art5_controlledAccount_rebuttalScope_iff :
    (∀ f,
      (f.category = .ownNameOpenedAndUsed ∨
       f.category = .fundsTransferredAndBearsPnl ∨
       f.category = .otherManagedOrControlledAccount) →
      (evaluateControlledAccountArt5.expected f = .established ↔
        f.categoryPredicateEstablished = .established ∧
        f.evidenceProvesNoDecisionPower = .negated)) ∧
    (∀ f,
      (f.category = .investmentOrAgreementDecisionPower ∨
       f.category = .otherProvenDecisionPowerAccount) →
      evaluateControlledAccountArt5.expected f = f.categoryPredicateEstablished) ∧
    evaluateControlledAccountArt5.expected ⟨.ownNameOpenedAndUsed, .established, .established⟩ = .negated ∧
    evaluateControlledAccountArt5.expected ⟨.ownNameOpenedAndUsed, .established, .undetermined⟩ = .undetermined ∧
    evaluateControlledAccountArt5.expected ⟨.investmentOrAgreementDecisionPower, .established, .established⟩ = .established := by
  refine ⟨?_, ?_, by decide, by decide, by decide⟩
  · intro f hcat
    rcases hcat with h | h | h <;>
      simp [evaluateControlledAccountArt5, h, and_established_iff, not_established_iff]
  · intro f hcat
    rcases hcat with h | h <;> simp [evaluateControlledAccountArt5, h]

/-- 定理18：无约束全称刻画第182条全部证券与期货分支的“情节严重”与“情节特别严重”及量刑路由，并证成《法释〔2019〕9号》第4条未设虚假申报撤单独立升档项的字面缺口（no-hiding）。 -/
theorem art182_serious_especiallySerious_allBranches_and_spoofingTier2Gap_iff :
    (∀ f,
      routeArt182Sentence.expected f =
        some ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩ ↔
        qualifiesArt182EspeciallySerious.expected f = .established) ∧
    (∀ f wVol mVol sAmt fMargin,
      qualifiesArt182EspeciallySerious.expected
        { f with
          sameDayWithdrawnOrderVolume := wVol
          sameDayMarketTotalOrderVolume := mVol
          spoofingSecuritiesWithdrawnAmountFen := sAmt
          spoofingFuturesWithdrawnMarginFen := fMargin } =
      qualifiesArt182EspeciallySerious.expected f) ∧
    (let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let base : Art182ManipulationFacts :=
       ⟨.established, false, false, false, false, false, false, false, false,
        10, 10, 0, 1000, 0, 1000, 0, 0, 100, 0, 0, 1000, 0, 0, 0, .negated, .negated, d⟩
     -- 1) 第2条第3项 / 第4条第3项 1000万 / 5000万 ±1 分
     routeArt182Sentence.expected { base with isJiItem1Or2InfoOrScalping := true, securitiesTurnoverFen := 999_999_999 } = none ∧
     routeArt182Sentence.expected { base with isJiItem1Or2InfoOrScalping := true, securitiesTurnoverFen := 1_000_000_000 } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with isJiItem1Or2InfoOrScalping := true, securitiesTurnoverFen := 4_999_999_999 } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with isJiItem1Or2InfoOrScalping := true, securitiesTurnoverFen := 5_000_000_000 } =
       some ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩ ∧
     -- 2) 第2条第4项 / 第4条第4项 期货严格 >2倍/>5倍 + 20%/50% + 500万/2500万
     routeArt182Sentence.expected { base with isFuturesMarket := true, isItem1Concentrated := true, futuresPeakCombinedPosition10d := 200, actorCumulativeVolume10d := 200, futuresMarginFen := 500_000_000 } = none ∧
     routeArt182Sentence.expected { base with isFuturesMarket := true, isItem1Concentrated := true, futuresPeakCombinedPosition10d := 201, actorCumulativeVolume10d := 200, futuresMarginFen := 500_000_000 } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with isFuturesMarket := true, isItem1Concentrated := true, futuresPeakCombinedPosition10d := 501, actorCumulativeVolume10d := 500, futuresMarginFen := 2_500_000_000 } =
       some ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩ ∧
     -- 3) 第2条第6项虚假申报撤单（50% + 1000万）入基本档，但即使100%撤单10亿元且违法所得0分仍停留基本档（no-hiding）
     routeArt182Sentence.expected { base with isJiItem5Spoofing := true, sameDayWithdrawnOrderVolume := 499, spoofingSecuritiesWithdrawnAmountFen := 1_000_000_000 } = none ∧
     routeArt182Sentence.expected { base with isJiItem5Spoofing := true, sameDayWithdrawnOrderVolume := 500, spoofingSecuritiesWithdrawnAmountFen := 1_000_000_000 } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with isJiItem5Spoofing := true, sameDayWithdrawnOrderVolume := 1000, spoofingSecuritiesWithdrawnAmountFen := 100_000_000_000 } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     -- 4) 通用违法所得 100万 / 1000万 及第3条从重 50万 / 500万 ±1 分
     routeArt182Sentence.expected { base with untreatedIllegalGainFen := 99_999_999 } = none ∧
     routeArt182Sentence.expected { base with untreatedIllegalGainFen := 100_000_000 } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with untreatedIllegalGainFen := 49_999_999, aggNonAdminFactor := .established } = none ∧
     routeArt182Sentence.expected { base with untreatedIllegalGainFen := 50_000_000, aggNonAdminFactor := .established } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with untreatedIllegalGainFen := 499_999_999, aggNonAdminFactor := .established } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with untreatedIllegalGainFen := 500_000_000, aggNonAdminFactor := .established } =
       some ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with untreatedIllegalGainFen := 1_000_000_000 } =
       some ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩) := by
  refine ⟨?_, ?_, by decide⟩
  · intro f
    unfold routeArt182Sentence
    dsimp only
    by_cases h2 : qualifiesArt182EspeciallySerious.expected f = .established
    · simp [h2]
    · by_cases h1 : qualifiesArt182Serious.expected f = .established <;> simp [h2, h1]
  · intro f wVol mVol sAmt fMargin
    rfl

/-- 定理19：全称刻画《法释〔2019〕9号》第10条新三板排除规则——排除第2条第1、2项及第4条第1、2项，但保留第2条第3、6、7项、第3条与第4条第3、6项及第2款。 -/
theorem art182_fashi2019No9_art10_neeqExclusion_scope_iff :
    (∀ f,
      f.isNeeqMarket = true →
      f.isFuturesMarket = false →
      f.isJiItem1Or2InfoOrScalping = false →
      f.isJiItem3Or4FakeEventOrControlDisclosure = false →
      f.isJiItem5Spoofing = false →
      f.untreatedIllegalGainFen < 50_000_000 →
      routeArt182Sentence.expected f = none) ∧
    (let d : Ymd × Ymd := (⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩)
     let base : Art182ManipulationFacts :=
       ⟨.established, false, true, true, true, false, false, false, false,
        10, 10, 500, 1000, 600, 1000, 0, 0, 0, 0, 0, 1000, 0, 0, 0, .negated, .negated, d⟩
     routeArt182Sentence.expected base = none ∧
     routeArt182Sentence.expected { base with isNeeqMarket := false } =
       some ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩ ∧
     routeArt182Sentence.expected { base with isJiItem1Or2InfoOrScalping := true, securitiesTurnoverFen := 1_000_000_000 } =
       some ⟨.marketManipulation182p1, .upToFiveYearsOrDetention, .concurrentOrStandaloneGeneralFine⟩) := by
  refine ⟨?_, by decide⟩
  intro f hneeq hsec h12 h34 h5 hgain
  have hlt100 : ¬ (100_000_000 ≤ f.untreatedIllegalGainFen) := by omega
  have hlt50 : ¬ (50_000_000 ≤ f.untreatedIllegalGainFen) := by omega
  have hlt1000 : ¬ (1_000_000_000 ≤ f.untreatedIllegalGainFen) := by omega
  have hlt500 : ¬ (500_000_000 ≤ f.untreatedIllegalGainFen) := by omega
  have hq1 : qualifiesArt182Serious.expected f ≠ .established := by
    intro h
    unfold qualifiesArt182Serious at h
    dsimp only at h
    simp only [and_established_iff, or_established_iff, FactStatus.ofBool_eq_established_iff,
      decide_eq_true_eq, hneeq, hsec, h12, h34, h5,
      hlt100, hlt50, Bool.not_true, Bool.false_and, Bool.and_false, Bool.false_or, Bool.or_false] at h
    exact absurd h.2 (by simp)
  have hq2 : qualifiesArt182EspeciallySerious.expected f ≠ .established := by
    intro h
    unfold qualifiesArt182EspeciallySerious at h
    dsimp only at h
    simp only [and_established_iff, or_established_iff, FactStatus.ofBool_eq_established_iff,
      decide_eq_true_eq, hneeq, hsec, h12, h34,
      hlt1000, hlt500, Bool.not_true, Bool.false_and, Bool.and_false, Bool.false_or, Bool.or_false] at h
    exact absurd h.2 (by simp)
  unfold routeArt182Sentence
  dsimp only
  simp [hq1, hq2]

/-! ## 六、第225条第3、4项 非法从事资金支付结算业务与非法买卖外汇罪（《法释〔2019〕1号》2019-02-01 施行） -/

/-- 《法释〔2019〕1号》第1条：刑法第225条第3项“非法从事资金支付结算业务”的四类方式。 -/
@[legal_model, legal_non_action] inductive IllegalPaymentMethod where
  | posOrOnlineFakeTransactionOrRefund
  | corporateAccountCashoutOrTransferToPersonal
  | chequeCashoutService
  | otherIllegalPaymentSettlement
  deriving DecidableEq, Repr

@[legal_model] def illegalPaymentMethods : LegalModel (List IllegalPaymentMethod) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 1, "1"⟩,
        "违反国家规定，具有下列情形之一的，属于刑法第二百二十五条第三项规定的“非法从事资金支付结算业务”：\n（一）使用受理终端或者网络支付接口等方法，以虚构交易、虚开价格、交易退款等非法方式向指定付款方支付货币资金的；\n（二）非法为他人提供单位银行结算账户套现或者单位银行结算账户转个人账户服务的；\n（三）非法为他人提供支票套现服务的；\n（四）其他非法从事资金支付结算业务的情形。"⟩
     methods := [.literal]
     conclusion := "《法释〔2019〕1号》第1条将虚构交易套现、公户套现或公转私服务、支票套现服务及其他非法支付结算归入刑法第225条第3项。"
     scopeNote := "仅登记法定行为形态，违反国家规定由外部事实核实。" },
   [.posOrOnlineFakeTransactionOrRefund, .corporateAccountCashoutOrTransferToPersonal,
    .chequeCashoutService, .otherIllegalPaymentSettlement]⟩

@[legal_model] def illegalPaymentMethodMapping :
    LegalModel.EnumerationMapping illegalPaymentMethods :=
  { entries := [
      ("以虚构交易、虚开价格、交易退", [.posOrOnlineFakeTransactionOrRefund]),
      ("单位银行结算账户套现或者单位", [.corporateAccountCashoutOrTransferToPersonal]),
      ("提供支票套现服务的", [.chequeCashoutService]),
      ("其他非法从事资金支付结算业务", [.otherIllegalPaymentSettlement])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕1号》第2条：非法买卖外汇两类典型方式（依法归入刑法第225条第4项）。 -/
@[legal_model, legal_non_action] inductive IllegalFxMethod where
  | scalpingBuySellFx
  | disguisedFxTrading
  deriving DecidableEq, Repr

@[legal_model] def illegalFxMethods : LegalModel (List IllegalFxMethod) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 2, "1"⟩,
        "违反国家规定，实施倒买倒卖外汇或者变相买卖外汇等非法买卖外汇行为，扰乱金融市场秩序，情节严重的，依照刑法第二百二十五条第四项的规定，以非法经营罪定罪处罚。"⟩
     methods := [.literal]
     conclusion := "倒买倒卖外汇与变相买卖外汇（如对敲型地下钱庄）均依刑法第225条第4项定非法经营罪，而非第3项。"
     scopeNote := "涉外汇数额按第11条规定依案发当日中间价折合人民币计算。" },
   [.scalpingBuySellFx, .disguisedFxTrading]⟩

@[legal_model] def illegalFxMethodMapping :
    LegalModel.EnumerationMapping illegalFxMethods :=
  { entries := [
      ("倒买倒卖外汇", [.scalpingBuySellFx]),
      ("变相买卖外汇", [.disguisedFxTrading])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕1号》第1、2条：非法支付结算归第225条第3项、非法买卖外汇归第225条第4项的精确分流。 -/
@[legal_model] def routePayFxStatutoryItem : LegalModel (Bool → SecFxOffence) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 2, "1"⟩,
        "违反国家规定，实施倒买倒卖外汇或者变相买卖外汇等非法买卖外汇行为，扰乱金融市场秩序，情节严重的，依照刑法第二百二十五条第四项的规定，以非法经营罪定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 1, "1"⟩,
          "违反国家规定，具有下列情形之一的，属于刑法第二百二十五条第三项规定的“非法从事资金支付结算业务”：\n（一）使用受理终端或者网络支付接口等方法，以虚构交易、虚开价格、交易退款等非法方式向指定付款方支付货币资金的；\n（二）非法为他人提供单位银行结算账户套现或者单位银行结算账户转个人账户服务的；\n（三）非法为他人提供支票套现服务的；\n（四）其他非法从事资金支付结算业务的情形。"⟩,
        .relatedProvision, "第1条明确非法从事资金支付结算业务属于第225条第3项。"⟩]
     methods := [.literal]
     conclusion := "非法支付结算归入刑法第225条第3项，非法买卖外汇归入刑法第225条第4项；二者共用第3、4条相同的数额与5倍升档阶梯。"
     scopeNote := "输入 `isFxTrading = true` 映射至第225条第4项，`false` 映射至第225条第3项。" },
   fun isFxTrading =>
     if isFxTrading then .illegalForeignExchange225i4 else .illegalPaymentSettlement225i3⟩

/-- 《法释〔2019〕1号》第3条第2款（及第4条第2款援引）：四项减半门槛配套从重情节。 -/
@[legal_model, legal_non_action] inductive PayFxAggravatingFactor where
  | priorPayFxCrime
  | priorPayFxAdminPenaltyWithinTwoYears
  | refusesAccountOrImpedesRecovery
  | otherSeriousConsequence
  deriving DecidableEq, Repr

@[legal_model] def payFxAggravatingFactors : LegalModel (List PayFxAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 3, "2"⟩,
        "非法经营数额在二百五十万元以上，或者违法所得数额在五万元以上，且具有下列情形之一的，可以认定为非法经营行为“情节严重”：\n（一）曾因非法从事资金支付结算业务或者非法买卖外汇犯罪行为受过刑事追究的；\n（二）二年内因非法从事资金支付结算业务或者非法买卖外汇违法行为受过行政处罚的；\n（三）拒不交代涉案资金去向或者拒不配合追缴工作，致使赃款无法追缴的；\n（四）造成其他严重后果的。"⟩
     methods := [.literal]
     conclusion := "第3条第2款列明四项从重情形，与50%减半数额结合时措辞为“可以认定”（区别于第3条第1款与第4条第1款的“应当认定”）。"
     scopeNote := "第2项“二年内”使用 `CnLaw.Kernel.TimePeriod` 公历精确期间。" },
   [.priorPayFxCrime, .priorPayFxAdminPenaltyWithinTwoYears,
    .refusesAccountOrImpedesRecovery, .otherSeriousConsequence]⟩

@[legal_model] def payFxAggravatingFactorMapping :
    LegalModel.EnumerationMapping payFxAggravatingFactors :=
  { entries := [
      ("犯罪行为受过刑事追究的", [.priorPayFxCrime]),
      ("违法行为受过行政处罚的", [.priorPayFxAdminPenaltyWithinTwoYears]),
      ("拒不交代涉案资金去向或者拒不", [.refusesAccountOrImpedesRecovery]),
      ("造成其他严重后果的", [.otherSeriousConsequence])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕1号》第3、4条严重程度认定形态（保留字面“应当认定”与“可以认定”区分）。 -/
@[legal_model, legal_non_action] inductive PayFxSeverityFinding where
  | belowThreshold
  | mandatorySerious
  | permissiveSerious
  | mandatoryEspeciallySerious
  | permissiveEspeciallySerious
  deriving DecidableEq, Repr

@[legal_model] def payFxSeverityFindings : LegalModel (List PayFxSeverityFinding) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 4, "1"⟩,
        "非法从事资金支付结算业务或者非法买卖外汇，具有下列情形之一的，应当认定为非法经营行为“情节特别严重”：\n（一）非法经营数额在二千五百万元以上的；\n（二）违法所得数额在五十万元以上的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 3, "1"⟩,
          "非法从事资金支付结算业务或者非法买卖外汇，具有下列情形之一的，应当认定为非法经营行为“情节严重”：\n（一）非法经营数额在五百万元以上的；\n（二）违法所得数额在十万元以上的。"⟩,
        .relatedProvision, "第3条第1款一般门槛为“应当认定”情节严重。"⟩,
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 3, "2"⟩,
          "非法经营数额在二百五十万元以上，或者违法所得数额在五万元以上，且具有下列情形之一的，可以认定为非法经营行为“情节严重”：\n（一）曾因非法从事资金支付结算业务或者非法买卖外汇犯罪行为受过刑事追究的；\n（二）二年内因非法从事资金支付结算业务或者非法买卖外汇违法行为受过行政处罚的；\n（三）拒不交代涉案资金去向或者拒不配合追缴工作，致使赃款无法追缴的；\n（四）造成其他严重后果的。"⟩,
        .relatedProvision, "第3条第2款从重减半门槛为“可以认定”情节严重。"⟩,
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 4, "2"⟩,
          "非法经营数额在一千二百五十万元以上，或者违法所得数额在二十五万元以上，且具有本解释第三条第二款规定的四种情形之一的，可以认定为非法经营行为“情节特别严重”。"⟩,
        .relatedProvision, "第4条第2款从重减半门槛为“可以认定”情节特别严重。"⟩]
     methods := [.literal]
     conclusion := "准确区分未达标准、应当认定情节严重、可以认定情节严重、应当认定情节特别严重、可以认定情节特别严重五种结论。"
     scopeNote := "精确保留一般门槛“应当认定”与减半从重门槛“可以认定”的法定裁量区分。" },
   [.belowThreshold, .mandatorySerious, .permissiveSerious,
    .mandatoryEspeciallySerious, .permissiveEspeciallySerious]⟩

@[legal_model] def payFxSeverityFindingMapping :
    LegalModel.EnumerationMapping payFxSeverityFindings :=
  { entries := [
      ("非法经营数额在五百万元以上的", [.mandatorySerious]),
      ("可以认定为非法经营行为“情节", [.permissiveSerious]),
      ("非法经营数额在二千五百万元以", [.mandatoryEspeciallySerious]),
      ("非法经营数额在一千二百五十万", [.permissiveEspeciallySerious]),
      ("违法所得数额在十万元以上的", [.belowThreshold])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕1号》第6、7条互斥防重累计与千分之一折算输入。 -/
@[legal_model] structure PayFxAccountingFacts where
  /-- 未经行政或刑事处理的非法支付结算经营数额（分） -/
  untreatedPaymentVolumeFen : Nat
  /-- 未经行政或刑事处理的非法买卖外汇经营数额（分，与支付结算经营数额互斥，防重算） -/
  untreatedFxVolumeExclPaymentFen : Nat
  /-- 已经行政处理或刑事处理的经营数额（分，依第6条第1款排除累计） -/
  alreadyProcessedVolumeFen : Nat
  /-- 未经处理的实际查明违法所得（分） -/
  untreatedIllegalGainExclProcessedFen : Nat
  /-- 已经行政处理或刑事处理的违法所得（分，依第6条第1款排除累计） -/
  alreadyProcessedGainFen : Nat
  /-- 第7条条件：违法所得数额是否难以确定 -/
  illegalGainDifficultToDetermine : Bool
  deriving DecidableEq, Repr

/-- 第6条互斥防重累计与第7条千分之一折算：`(累计非法经营数额, 实际/折算违法所得, 罚金一倍下限, 罚金五倍上限)`。 -/
@[legal_model] def computePayFxAccounting :
    LegalModel (PayFxAccountingFacts → Nat × Nat × Nat × Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 6, "1"⟩,
        "二次以上非法从事资金支付结算业务或者非法买卖外汇，依法应予行政处理或者刑事处理而未经处理的，非法经营数额或者违法所得数额累计计算。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 7, "1"⟩,
          "非法从事资金支付结算业务或者非法买卖外汇违法所得数额难以确定的，按非法经营数额的千分之一认定违法所得数额，依法并处或者单处违法所得一倍以上五倍以下罚金。"⟩,
        .relatedProvision, "第7条在违法所得难以确定时按经营数额千分之一认定违法所得并计算1至5倍罚金。"⟩]
     methods := [.literal]
     conclusion := "累计经营数额为未经处理的支付结算数额与互斥的外汇买卖数额之和（严格排除已处理部分）；当违法所得难以确定时，保持 `cumVol / 1000` 精确有理比例至罚金区间末端，使整数分罚金 `f` 精确满足 `cumVol ≤ 1000 * f ∧ 1000 * f ≤ 5 * cumVol`，即 `[ (cumVol + 999) / 1000, (5 * cumVol) / 1000 ]`（不先截断再乘 5）。"
     scopeNote := "仅刻画精确比例关系 `cumVol ≤ 1000 * f ≤ 5 * cumVol` 对应的整数分闭区间，不主张个案量刑的具体取整规则；第二分量 `cumVol / 1000` 为整分显示参考值，不用于计算 1–5 倍罚金上下界。" },
   fun a =>
     let cumVol := a.untreatedPaymentVolumeFen + a.untreatedFxVolumeExclPaymentFen
     if a.illegalGainDifficultToDetermine then
       (cumVol, cumVol / 1000, (cumVol + 999) / 1000, (5 * cumVol) / 1000)
     else
       let effGain := a.untreatedIllegalGainExclProcessedFen
       let fineBounds := proportionalFineBoundsFen.expected effGain
       (cumVol, effGain, fineBounds.1, fineBounds.2)⟩

/-- 第225条第3、4项非法支付结算与非法买卖外汇完整核验输入。 -/
@[legal_model] structure Art225PayFxFacts where
  /-- 是否属于非法买卖外汇（true → 第225条第4项；false → 第225条第3项非法支付结算） -/
  isFxTrading : Bool
  /-- 是否违反国家规定并扰乱金融/市场秩序 -/
  violatesStateRegulationAndDisruptsOrder : FactStatus
  /-- 互斥防重累计与第7条折算输入 -/
  accounting : PayFxAccountingFacts
  /-- 第3条第2款第1项：曾因非法支付结算或非法买卖外汇犯罪受过刑事追究 -/
  aggPriorCrime : FactStatus
  /-- 第3条第2款第2项：曾因非法支付结算或非法买卖外汇违法行为受过行政处罚 -/
  aggPriorAdminPenalty : FactStatus
  /-- 第3条第2款第2项“二年内”公历起止日期 -/
  adminPenaltyDates : Ymd × Ymd
  /-- 第3条第2款第3项：拒不交代涉案资金去向或拒不配合追缴致赃款无法追缴 -/
  aggRefusesAccountOrImpedesRecovery : FactStatus
  /-- 第3条第2款第4项：造成其他严重后果 -/
  aggOtherSeriousConsequence : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2019〕1号》第3、4、6条：严重程度五档判定（严格区分一般“应当认定”与减半从重“可以认定”并执行第6条第2款择一重规则）。 -/
@[legal_model] def evaluatePayFxSeverity :
    LegalModel (Art225PayFxFacts → FactStatus × PayFxSeverityFinding) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 3, "1"⟩,
        "非法从事资金支付结算业务或者非法买卖外汇，具有下列情形之一的，应当认定为非法经营行为“情节严重”：\n（一）非法经营数额在五百万元以上的；\n（二）违法所得数额在十万元以上的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 3, "2"⟩,
          "非法经营数额在二百五十万元以上，或者违法所得数额在五万元以上，且具有下列情形之一的，可以认定为非法经营行为“情节严重”：\n（一）曾因非法从事资金支付结算业务或者非法买卖外汇犯罪行为受过刑事追究的；\n（二）二年内因非法从事资金支付结算业务或者非法买卖外汇违法行为受过行政处罚的；\n（三）拒不交代涉案资金去向或者拒不配合追缴工作，致使赃款无法追缴的；\n（四）造成其他严重后果的。"⟩,
        .relatedProvision, "第3条第2款从重减半“可以认定”情节严重。"⟩,
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 4, "1"⟩,
          "非法从事资金支付结算业务或者非法买卖外汇，具有下列情形之一的，应当认定为非法经营行为“情节特别严重”：\n（一）非法经营数额在二千五百万元以上的；\n（二）违法所得数额在五十万元以上的。"⟩,
        .relatedProvision, "第4条第1款精确5倍升档（2500万/50万）。"⟩,
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 4, "2"⟩,
          "非法经营数额在一千二百五十万元以上，或者违法所得数额在二十五万元以上，且具有本解释第三条第二款规定的四种情形之一的，可以认定为非法经营行为“情节特别严重”。"⟩,
        .relatedProvision, "第4条第2款从重减半精确5倍升档（1250万/25万）。"⟩,
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 6, "2"⟩,
          "同一案件中，非法经营数额、违法所得数额分别构成情节严重、情节特别严重的，按照处罚较重的数额定罪处罚。"⟩,
        .relatedProvision, "第6条第2款高档优先覆盖低档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "基础要件确证时，按情节特别严重应当认定（2500万/50万）、情节特别严重可以认定（1250万/25万+从重）、情节严重应当认定（500万/10万）、情节严重可以认定（250万/5万+从重）顺序择一重判定；基础要件未决时返回 `.undetermined`。"
     scopeNote := "第4条各档门槛恰好为第3条对应门槛的5倍。" },
   fun f =>
     let acc := computePayFxAccounting.expected f.accounting
     let cumVol := acc.1
     let effGain := acc.2.1
     let adminIn2Y := withinTwoCalendarYears.expected f.adminPenaltyDates
     let hasAgg :=
       f.aggPriorCrime.or
         ((f.aggPriorAdminPenalty.and (FactStatus.ofBool adminIn2Y)).or
           (f.aggRefusesAccountOrImpedesRecovery.or f.aggOtherSeriousConsequence))
     let mandT2 := decide (2_500_000_000 ≤ cumVol ∨ 50_000_000 ≤ effGain)
     let permT2Amt := decide (1_250_000_000 ≤ cumVol ∨ 25_000_000 ≤ effGain)
     let mandT1 := decide (500_000_000 ≤ cumVol ∨ 10_000_000 ≤ effGain)
     let permT1Amt := decide (250_000_000 ≤ cumVol ∨ 5_000_000 ≤ effGain)
     if f.violatesStateRegulationAndDisruptsOrder != .established then
       (f.violatesStateRegulationAndDisruptsOrder, .belowThreshold)
     else if mandT2 then
       (.established, .mandatoryEspeciallySerious)
     else if permT2Amt && hasAgg == .established then
       (.established, .permissiveEspeciallySerious)
     else if mandT1 then
       (.established, .mandatorySerious)
     else if permT1Amt && hasAgg == .established then
       (.established, .permissiveSerious)
     else if (permT2Amt || permT1Amt) && hasAgg == .undetermined then
       (.undetermined, .belowThreshold)
     else
       (.negated, .belowThreshold)⟩

/-- 第225条第3、4项自然人量刑档位路由。 -/
@[legal_model] def routeArt225PayFxSentence : LegalModel (Art225PayFxFacts → Option SecFxSentenceBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 6, "2"⟩,
        "同一案件中，非法经营数额、违法所得数额分别构成情节严重、情节特别严重的，按照处罚较重的数额定罪处罚。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 225 "1"
        "违反国家规定，有下列非法经营行为之一，扰乱市场秩序，情节严重的，处五年以下有期徒刑或者拘役，并处或者单处违法所得一倍以上五倍以下罚金；情节特别严重的，处五年以上有期徒刑，并处违法所得一倍以上五倍以下罚金或者没收财产：\n（一）未经许可经营法律、行政法规规定的专营、专卖物品或者其他限制买卖的物品的；\n（二）买卖进出口许可证、进出口原产地证明以及其他法律、行政法规规定的经营许可证或者批准文件的；\n（三）未经国家有关主管部门批准非法经营证券、期货、保险业务的，或者非法从事资金支付结算业务的；\n（四）其他严重扰乱市场秩序的非法经营行为。",
        .relatedProvision, "第225条情节严重五年以下，情节特别严重五年以上（最高十五年）并处1至5倍罚金或没收财产。"⟩]
     methods := [.literal, .systematic]
     conclusion := "严重程度确证为情节特别严重（应当或可以）时路由至五年以上有期徒刑并处1至5倍罚金或没收财产；确证为情节严重时路由至五年以下有期徒刑或拘役并处或单处1至5倍罚金。"
     scopeNote := "同时保留第225条第3项（支付结算）与第4项（外汇买卖）的精确罪项标签。" },
   fun f =>
     let sev := evaluatePayFxSeverity.expected f
     let off := routePayFxStatutoryItem.expected f.isFxTrading
     match sev with
     | (.established, .mandatoryEspeciallySerious) | (.established, .permissiveEspeciallySerious) =>
       some ⟨off, .fiveYearsOrMoreFixedTerm, .mandatoryProportional1To5xOrConfiscation⟩
     | (.established, .mandatorySerious) | (.established, .permissiveSerious) =>
       some ⟨off, .upToFiveYearsOrDetention, .concurrentOrStandaloneProportional1To5x⟩
     | _ => none⟩

/-- 《法释〔2019〕1号》第5条：与第191条洗钱罪竞合择一重结果。 -/
@[legal_model, legal_non_action] inductive PayFxConcurrenceOutcome where
  | illegalBusinessArt225Heavier
  | moneyLaunderingArt191Heavier
  | equalCustodialCeilingCaseDiscretion
  deriving DecidableEq, Repr

@[legal_model] def payFxConcurrenceOutcomes : LegalModel (List PayFxConcurrenceOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 5, "1"⟩,
        "非法从事资金支付结算业务或者非法买卖外汇，构成非法经营罪，同时又构成刑法第一百二十条之一规定的帮助恐怖活动罪或者第一百九十一条规定的洗钱罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 191 "1"
        "为掩饰、隐瞒毒品犯罪、黑社会性质的组织犯罪、恐怖活动犯罪、走私犯罪、贪污贿赂犯罪、破坏金融管理秩序犯罪、金融诈骗犯罪的所得及其产生的收益的来源和性质，有下列行为之一的，没收实施以上犯罪的所得及其产生的收益，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金：\n（一）提供资金帐户的；\n（二）将财产转换为现金、金融票据、有价证券的；\n（三）通过转帐或者其他支付结算方式转移资金的；\n（四）跨境转移资产的；\n（五）以其他方法掩饰、隐瞒犯罪所得及其收益的来源和性质的。",
        .relatedProvision, "第191条洗钱罪基本档0..60个月，情节严重档60..120个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第225条（基本档0..60个月，特别严重60..180个月）与第191条洗钱罪（基本档0..60个月，情节严重60..120个月）竞合时，法定刑上限不相等的按高限罪名择一重处罚，同处0..60个月基本档时留待个案综合比较财产刑裁量。"
     scopeNote := "仅比较法定最高自由刑档位差，不替法院在同档基本刑内作具体财产刑轻重裁断。" },
   [.illegalBusinessArt225Heavier, .moneyLaunderingArt191Heavier,
    .equalCustodialCeilingCaseDiscretion]⟩

@[legal_model] def payFxConcurrenceOutcomeMapping :
    LegalModel.EnumerationMapping payFxConcurrenceOutcomes :=
  { entries := [
      ("构成非法经营罪", [.illegalBusinessArt225Heavier]),
      ("第一百九十一条规定的洗钱罪", [.moneyLaunderingArt191Heavier]),
      ("依照处罚较重的规定定罪处罚", [.equalCustodialCeilingCaseDiscretion])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 《法释〔2019〕1号》第5条：第225条非法经营罪与第191条洗钱罪竞合择一重评估（输入各自是否构成及是否进入第二档）。 -/
@[legal_model] structure PayFxConcurrenceFacts where
  art225Convicted : Bool
  art225EspeciallySerious : Bool
  art191Convicted : Bool
  art191Serious : Bool
  deriving DecidableEq, Repr

@[legal_model] def evaluatePayFxConcurrenceArt5 :
    LegalModel (PayFxConcurrenceFacts → Option PayFxConcurrenceOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
        "2019-02-01", 5, "1"⟩,
        "非法从事资金支付结算业务或者非法买卖外汇，构成非法经营罪，同时又构成刑法第一百二十条之一规定的帮助恐怖活动罪或者第一百九十一条规定的洗钱罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 191 "1"
        "为掩饰、隐瞒毒品犯罪、黑社会性质的组织犯罪、恐怖活动犯罪、走私犯罪、贪污贿赂犯罪、破坏金融管理秩序犯罪、金融诈骗犯罪的所得及其产生的收益的来源和性质，有下列行为之一的，没收实施以上犯罪的所得及其产生的收益，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金：\n（一）提供资金帐户的；\n（二）将财产转换为现金、金融票据、有价证券的；\n（三）通过转帐或者其他支付结算方式转移资金的；\n（四）跨境转移资产的；\n（五）以其他方法掩饰、隐瞒犯罪所得及其收益的来源和性质的。",
        .relatedProvision, "第191条情节严重上限120个月低于第225条情节特别严重上限180个月，但高于第225条情节严重上限60个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "两罪均成立时：第225条达情节特别严重（上限180个月）则第225条绝对较重；第225条仅情节严重（上限60个月）而第191条达情节严重（上限120个月）则第191条较重；两罪均处60个月基本档时返回同档个案比较。"
     scopeNote := "任一罪未构成时按单罪直接路由，不发生竞合翻转；双罪均不构成返回 `none`。" },
   fun f =>
     if !f.art225Convicted && !f.art191Convicted then none
     else if f.art225Convicted && !f.art191Convicted then some .illegalBusinessArt225Heavier
     else if !f.art225Convicted && f.art191Convicted then some .moneyLaunderingArt191Heavier
     else if f.art225EspeciallySerious then some .illegalBusinessArt225Heavier
     else if f.art191Serious then some .moneyLaunderingArt191Heavier
     else some .equalCustodialCeilingCaseDiscretion⟩

/-- 定理20：全称证明支付结算归第225条第3项、外汇买卖归第225条第4项，以及第6条互斥防重累计与已处理数额无关性。 -/
theorem fashi2019No1_art1_2_item3_vs_item4_routing_and_art6_mutualExclusion_iff :
    (∀ b,
      routePayFxStatutoryItem.expected b =
        if b then .illegalForeignExchange225i4 else .illegalPaymentSettlement225i3) ∧
    (∀ a pVol pGain,
      computePayFxAccounting.expected
        { a with alreadyProcessedVolumeFen := pVol, alreadyProcessedGainFen := pGain } =
      computePayFxAccounting.expected a) ∧
    (∀ inclusiveVol processedVol uPay uGain pGain diff,
      processedVol + uPay ≤ inclusiveVol →
      (computePayFxAccounting.expected
        ⟨uPay, inclusiveVol - processedVol - uPay, processedVol, uGain, pGain, diff⟩).1 +
        processedVol = inclusiveVol) ∧
    routePayFxStatutoryItem.expected false = .illegalPaymentSettlement225i3 ∧
    routePayFxStatutoryItem.expected true = .illegalForeignExchange225i4 := by
  refine ⟨?_, ?_, ?_, by decide, by decide⟩
  · intro b; cases b <;> rfl
  · intro a pVol pGain; rfl
  · intro inclusiveVol processedVol uPay uGain pGain diff hle
    cases diff <;> simp [computePayFxAccounting] <;> omega

/-- 定理21：全称刻画《法释〔2019〕1号》第7条千分之一精确比例罚金区间——保留有理比例至末端，
证明对任意累计经营数额 `v` 与任意整数分罚金 `f` 严格满足 `lo ≤ f ∧ f ≤ hi ↔ v ≤ 1000 * f ∧ 1000 * f ≤ 5 * v`，
并以 `v = 500_000_000`（`[500_000, 2_500_000]`）与 `v = 500_000_999`（`[500_001, 2_500_004]`）直接排斥先截断再乘 5 的旧实现 `[500_000, 2_500_000]`。 -/
theorem fashi2019No1_art7_onePerThousandGainFallback_and_zeroGainFineRescue_iff :
    (∀ a,
      a.illegalGainDifficultToDetermine = true →
      computePayFxAccounting.expected a =
        let v := a.untreatedPaymentVolumeFen + a.untreatedFxVolumeExclPaymentFen
        (v, v / 1000, (v + 999) / 1000, (5 * v) / 1000)) ∧
    (∀ (a : PayFxAccountingFacts) (fineFen : Nat),
      a.illegalGainDifficultToDetermine = true →
      let res := computePayFxAccounting.expected a
      let v := a.untreatedPaymentVolumeFen + a.untreatedFxVolumeExclPaymentFen
      (res.2.2.1 ≤ fineFen ∧ fineFen ≤ res.2.2.2 ↔
        v ≤ 1000 * fineFen ∧ 1000 * fineFen ≤ 5 * v)) ∧
    computePayFxAccounting.expected ⟨0, 0, 0, 0, 0, true⟩ = (0, 0, 0, 0) ∧
    computePayFxAccounting.expected ⟨500_000_000, 0, 0, 0, 0, true⟩ =
      (500_000_000, 500_000, 500_000, 2_500_000) ∧
    computePayFxAccounting.expected ⟨500_000_999, 0, 0, 0, 0, true⟩ =
      (500_000_999, 500_000, 500_001, 2_500_004) ∧
    (computePayFxAccounting.expected ⟨500_000_999, 0, 0, 0, 0, true⟩).2.2 ≠ (500_000, 2_500_000) := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide⟩
  · intro a hdiff
    simp [computePayFxAccounting, hdiff]
  · intro a fineFen hdiff
    simp only [computePayFxAccounting, hdiff, ite_true]
    omega

/-- 定理22：无约束全称刻画《法释〔2019〕1号》第3、4、6条全部四档门槛（应当认定 vs 可以认定、精确5倍升档、高档覆盖低档与公历二年窗口）并检验 ±1 分边界。 -/
theorem art225_fashi2019No1_5x_escalation_mandatoryVsPermissive_and_twoYearWindow_iff :
    (∀ f,
      evaluatePayFxSeverity.expected f = (.established, .mandatoryEspeciallySerious) ↔
        f.violatesStateRegulationAndDisruptsOrder = .established ∧
        (2_500_000_000 ≤ (computePayFxAccounting.expected f.accounting).1 ∨
         50_000_000 ≤ (computePayFxAccounting.expected f.accounting).2.1)) ∧
    (∀ f,
      evaluatePayFxSeverity.expected f = (.established, .permissiveEspeciallySerious) ↔
        f.violatesStateRegulationAndDisruptsOrder = .established ∧
        (computePayFxAccounting.expected f.accounting).1 < 2_500_000_000 ∧
        (computePayFxAccounting.expected f.accounting).2.1 < 50_000_000 ∧
        (1_250_000_000 ≤ (computePayFxAccounting.expected f.accounting).1 ∨
         25_000_000 ≤ (computePayFxAccounting.expected f.accounting).2.1) ∧
        (f.aggPriorCrime = .established ∨
         (f.aggPriorAdminPenalty = .established ∧ withinTwoCalendarYears.expected f.adminPenaltyDates = true) ∨
         f.aggRefusesAccountOrImpedesRecovery = .established ∨
         f.aggOtherSeriousConsequence = .established)) ∧
    (500_000_000 * 5 = 2_500_000_000 ∧ 10_000_000 * 5 = 50_000_000 ∧
     250_000_000 * 5 = 1_250_000_000 ∧ 5_000_000 * 5 = 25_000_000) ∧
    (let dIn : Ymd × Ymd := (⟨2024, 2, 29⟩, ⟨2026, 2, 28⟩)
     let dOut : Ymd × Ymd := (⟨2024, 2, 29⟩, ⟨2026, 3, 1⟩)
     let base : Art225PayFxFacts :=
       ⟨false, .established, ⟨0, 0, 0, 0, 0, false⟩,
        .negated, .negated, dIn, .negated, .negated⟩
     evaluatePayFxSeverity.expected { base with accounting := ⟨499_999_999, 0, 0, 0, 0, false⟩ } = (.negated, .belowThreshold) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨500_000_000, 0, 0, 0, 0, false⟩ } = (.established, .mandatorySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 9_999_999, 0, false⟩ } = (.negated, .belowThreshold) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 10_000_000, 0, false⟩ } = (.established, .mandatorySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨249_999_999, 0, 0, 0, 0, false⟩, aggPriorAdminPenalty := .established } = (.negated, .belowThreshold) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨250_000_000, 0, 0, 0, 0, false⟩, aggPriorAdminPenalty := .established } = (.established, .permissiveSerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨250_000_000, 0, 0, 0, 0, false⟩, aggPriorAdminPenalty := .established, adminPenaltyDates := dOut } = (.negated, .belowThreshold) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 4_999_999, 0, false⟩, aggPriorCrime := .established } = (.negated, .belowThreshold) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 5_000_000, 0, false⟩, aggPriorCrime := .established } = (.established, .permissiveSerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨2_499_999_999, 0, 0, 0, 0, false⟩ } = (.established, .mandatorySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨2_500_000_000, 0, 0, 0, 0, false⟩ } = (.established, .mandatoryEspeciallySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 49_999_999, 0, false⟩ } = (.established, .mandatorySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 50_000_000, 0, false⟩ } = (.established, .mandatoryEspeciallySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨1_249_999_999, 0, 0, 0, 0, false⟩, aggRefusesAccountOrImpedesRecovery := .established } = (.established, .mandatorySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨1_250_000_000, 0, 0, 0, 0, false⟩, aggRefusesAccountOrImpedesRecovery := .established } = (.established, .permissiveEspeciallySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 24_999_999, 0, false⟩, aggOtherSeriousConsequence := .established } = (.established, .mandatorySerious) ∧
     evaluatePayFxSeverity.expected { base with accounting := ⟨0, 0, 0, 25_000_000, 0, false⟩, aggOtherSeriousConsequence := .established } = (.established, .permissiveEspeciallySerious) ∧
     -- 第6条第2款：经营数额仅达情节严重(500万)而违法所得达情节特别严重(50万) → 按高档定罪
     routeArt225PayFxSentence.expected { base with isFxTrading := true, accounting := ⟨0, 500_000_000, 0, 50_000_000, 0, false⟩ } =
       some ⟨.illegalForeignExchange225i4, .fiveYearsOrMoreFixedTerm, .mandatoryProportional1To5xOrConfiscation⟩) := by
  refine ⟨?_, ?_, by decide, by decide⟩
  · intro f
    unfold evaluatePayFxSeverity
    dsimp only
    cases hv : f.violatesStateRegulationAndDisruptsOrder with
    | negated => simp
    | undetermined => simp
    | established =>
      have hne : (FactStatus.established != FactStatus.established) = false := rfl
      rw [hne]
      by_cases h2 : 2_500_000_000 ≤ (computePayFxAccounting.expected f.accounting).1 ∨
          50_000_000 ≤ (computePayFxAccounting.expected f.accounting).2.1
      · simp [h2]
      · simp only [h2, decide_false, Bool.false_eq_true, ↓reduceIte, true_and, iff_false]
        split <;> try simp
        split <;> try simp
        split <;> try simp
        split <;> simp
  · intro f
    unfold evaluatePayFxSeverity
    dsimp only
    cases hv : f.violatesStateRegulationAndDisruptsOrder with
    | negated => simp
    | undetermined => simp
    | established =>
      have hne : (FactStatus.established != FactStatus.established) = false := rfl
      rw [hne]
      by_cases h2 : 2_500_000_000 ≤ (computePayFxAccounting.expected f.accounting).1 ∨
          50_000_000 ≤ (computePayFxAccounting.expected f.accounting).2.1
      · simp [h2]
        intro hlt1 hlt2 _
        omega
      · have hlt : (computePayFxAccounting.expected f.accounting).1 < 2_500_000_000 ∧
            (computePayFxAccounting.expected f.accounting).2.1 < 50_000_000 := by omega
        by_cases hp2 : 1_250_000_000 ≤ (computePayFxAccounting.expected f.accounting).1 ∨
            25_000_000 ≤ (computePayFxAccounting.expected f.accounting).2.1
        · by_cases hagg :
              (f.aggPriorCrime.or
                ((f.aggPriorAdminPenalty.and (FactStatus.ofBool (withinTwoCalendarYears.expected f.adminPenaltyDates))).or
                  (f.aggRefusesAccountOrImpedesRecovery.or f.aggOtherSeriousConsequence))) = .established
          · have hagg' :
                f.aggPriorCrime = .established ∨
                (f.aggPriorAdminPenalty = .established ∧ withinTwoCalendarYears.expected f.adminPenaltyDates = true) ∨
                f.aggRefusesAccountOrImpedesRecovery = .established ∨
                f.aggOtherSeriousConsequence = .established := by
              simpa only [or_established_iff, and_established_iff, FactStatus.ofBool_eq_established_iff] using hagg
            simp [h2, hp2, hagg, hlt, hagg']
          · have hagg' :
                ¬ (f.aggPriorCrime = .established ∨
                   (f.aggPriorAdminPenalty = .established ∧ withinTwoCalendarYears.expected f.adminPenaltyDates = true) ∨
                   f.aggRefusesAccountOrImpedesRecovery = .established ∨
                   f.aggOtherSeriousConsequence = .established) := by
              simpa only [or_established_iff, and_established_iff, FactStatus.ofBool_eq_established_iff] using hagg
            simp only [h2, hp2, hagg, decide_false, decide_true, Bool.true_and, beq_iff_eq,
              Bool.false_eq_true, ↓reduceIte, hlt, hagg', and_false, iff_false]
            split <;> try simp
            split <;> try simp
            split <;> simp
        · simp only [h2, hp2, decide_false, Bool.false_and, Bool.false_eq_true, ↓reduceIte,
            hlt, false_and, and_false, iff_false]
          split <;> try simp
          split <;> try simp
          split <;> simp

/-- 定理23：全称刻画《法释〔2019〕1号》第5条第225条非法经营罪与第191条洗钱罪竞合择一重跨档翻转规则。 -/
theorem fashi2019No1_art5_concurrence_art225_vs_art191_heavierProvision_iff :
    (∀ f,
      f.art225Convicted = true →
      f.art191Convicted = true →
      evaluatePayFxConcurrenceArt5.expected f =
        if f.art225EspeciallySerious then some .illegalBusinessArt225Heavier
        else if f.art191Serious then some .moneyLaunderingArt191Heavier
        else some .equalCustodialCeilingCaseDiscretion) ∧
    evaluatePayFxConcurrenceArt5.expected ⟨true, false, true, true⟩ = some .moneyLaunderingArt191Heavier ∧
    evaluatePayFxConcurrenceArt5.expected ⟨true, true, true, true⟩ = some .illegalBusinessArt225Heavier ∧
    evaluatePayFxConcurrenceArt5.expected ⟨true, false, true, false⟩ = some .equalCustodialCeilingCaseDiscretion ∧
    evaluatePayFxConcurrenceArt5.expected ⟨false, false, false, false⟩ = none := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  intro f h225 h191
  cases h2 : f.art225EspeciallySerious <;> cases h1 : f.art191Serious <;>
    simp [evaluatePayFxConcurrenceArt5, h225, h191, h2, h1]

/-! ## 七、单位犯罪双罚制与条文非对称性全景审计（第30条、第180条第2/4款、第181条第3款、第182条第2款、第231条） -/

/-- 单位犯罪中的个人角色分类。 -/
@[legal_model, legal_non_action] inductive UnitActorRole where
  /-- 直接负责的主管人员 -/
  | directlyResponsibleSupervisor
  /-- 其他直接责任人员 -/
  | otherDirectlyResponsiblePerson
  /-- 普通非责任人员（依法不承担单位犯罪自然人刑责） -/
  | ordinaryNonResponsibleEmployee
  deriving DecidableEq, Repr

@[legal_model] def unitActorRoles : LegalModel (List UnitActorRole) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 231 "1"
        "单位犯本节第二百二十一条至第二百三十条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本节各该条的规定处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 30 "1"
        "公司、企业、事业单位、机关、团体实施的危害社会的行为，法律规定为单位犯罪的，应当负刑事责任。",
        .relatedProvision, "第30条确立单位犯罪法定主义，仅法律明文规定为单位犯罪的罪名方追究单位刑责。"⟩]
     methods := [.literal, .systematic]
     conclusion := "单位犯罪双罚制仅追究直接负责的主管人员和其他直接责任人员的个人刑责，普通非责任人员不负刑事责任。"
     scopeNote := "责任人员身份作为外部事实核实。" },
   [.directlyResponsibleSupervisor, .otherDirectlyResponsiblePerson, .ordinaryNonResponsibleEmployee]⟩

@[legal_model] def unitActorRoleMapping : LegalModel.EnumerationMapping unitActorRoles :=
  { entries := [
      ("直接负责的主管人员", [.directlyResponsibleSupervisor]),
      ("其他直接责任人员", [.otherDirectlyResponsiblePerson]),
      ("对单位判处罚金", [.ordinaryNonResponsibleEmployee])
    ]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 单位犯罪双罚制评估输出（显式揭示法定单位犯罪缺位与五年封顶落差）。 -/
@[legal_model] structure UnitDualPunishmentResult where
  /-- 法律是否对该罪明文规定了单位犯罪（第30条法定主义检查：第180条第4款为 `false`） -/
  unitStatutorilyEligible : Bool
  /-- 对单位是否判处罚金 -/
  unitFined : Bool
  /-- 对给定角色自然人的法定刑档位（普通非责任人员或法定无单位犯罪条款时为 `none`） -/
  responsiblePersonSentence : Option SecFxSentenceBand
  /-- 是否触发第180条第2款或第181条第3款的五年封顶且无个人罚金削减 -/
  cappedAtFiveYearsWithoutPersonalFine : Bool
  deriving DecidableEq, Repr

/-- 跨第180、181、182、225、231条的单位犯罪双罚制全景评估（含第180条第4款法定缺位与第180(2)/181(3)五年封顶无个人罚金审计）。 -/
@[legal_model] def evaluateSecFxUnitCrime :
    LegalModel (SecFxOffence → FactStatus → UnitActorRole → Option SecFxSentenceBand → UnitDualPunishmentResult) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 231 "1"
        "单位犯本节第二百二十一条至第二百三十条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本节各该条的规定处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 30 "1"
        "公司、企业、事业单位、机关、团体实施的危害社会的行为，法律规定为单位犯罪的，应当负刑事责任。",
        .relatedProvision, "第30条：法律未规定为单位犯罪的（如第180条第4款），不构成单位犯罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 180 "2"
        "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处五年以下有期徒刑或者拘役。",
        .relatedProvision, "第180条第2款仅指代第1款（不含后置的第4款），且对责任人员封顶五年以下且无个人罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 181 "3"
        "单位犯前两款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处五年以下有期徒刑或者拘役。",
        .relatedProvision, "第181条第3款对前两款单位责任人员统一封顶五年以下且无个人罚金，抹平第2款十年档与定额罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 182 "2"
        "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照前款的规定处罚。",
        .relatedProvision, "第182条第2款全额转致第1款两档自由刑及罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2012_6" "最高人民法院、最高人民检察院关于办理内幕交易、泄露内幕信息刑事案件具体应用法律若干问题的解释",
          "2026-07-27", 11, "1"⟩,
          "单位实施刑法第一百八十条第一款规定的行为，具有本解释第四条规定情形之一的，按照刑法第一百八十条第二款的规定定罪处罚。"⟩,
        .relatedProvision, "2026-07-27版第11条印证单位内幕交易仅对接第4条与第180条第2款五年单档。"⟩,
       ⟨⟨⟨.pending "fashi_2019_9" "最高人民法院、最高人民检察院关于办理操纵证券、期货市场刑事案件适用法律若干问题的解释",
          "2019-07-01", 8, "1"⟩,
          "单位实施刑法第一百八十二条第一款行为的，依照本解释规定的定罪量刑标准，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员定罪处罚。"⟩,
        .relatedProvision, "《法释〔2019〕9号》第8条确立1:1同额入罪量刑标准。"⟩,
       ⟨⟨⟨.pending "fashi_2019_1" "最高人民法院、最高人民检察院关于办理非法从事资金支付结算业务、非法买卖外汇刑事案件适用法律若干问题的解释",
          "2019-02-01", 9, "1"⟩,
          "单位实施本解释第一条、第二条规定的非法从事资金支付结算业务、非法买卖外汇行为，依照本解释规定的定罪量刑标准，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员定罪处罚。"⟩,
        .relatedProvision, "《法释〔2019〕1号》第9条确立1:1同额入罪量刑标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "七个子罪项呈现三类单位犯罪结构：（1）第180条第4款无法定单位犯罪条款；（2）第180条第1款与第181条第1、2款虽规定单位犯罪，但直接责任人员无论是否达情节特别严重/特别恶劣均封顶五年以下且无个人罚金；（3）第182条与第225条（第3、4项）依第182条第2款及第231条按1:1门槛全额转致自然人两档刑罚与财产刑。"
     scopeNote := "忠实暴露第180条第4款单位犯罪缺位与第180(2)/181(3)五年封顶两项字面不对称，不作越权类推。" },
   fun off unitActEstablished role naturalBand =>
     match off with
     | .misuseUndisclosedInfo180p4 =>
       { unitStatutorilyEligible := false
         unitFined := false
         responsiblePersonSentence := none
         cappedAtFiveYearsWithoutPersonalFine := false }
     | .insiderTradingOrTipping180p1 | .fabricateFalseInfo181p1 | .induceInvestors181p2 =>
       match unitActEstablished, naturalBand with
       | .established, some b =>
         let personBand :=
           match role with
           | .ordinaryNonResponsibleEmployee => none
           | .directlyResponsibleSupervisor | .otherDirectlyResponsiblePerson =>
             some ⟨b.offence, .upToFiveYearsOrDetention, .noPersonalPropertyPenalty⟩
         { unitStatutorilyEligible := true
           unitFined := true
           responsiblePersonSentence := personBand
           cappedAtFiveYearsWithoutPersonalFine := true }
       | _, _ =>
         { unitStatutorilyEligible := true
           unitFined := false
           responsiblePersonSentence := none
           cappedAtFiveYearsWithoutPersonalFine := false }
     | .marketManipulation182p1 | .illegalPaymentSettlement225i3 | .illegalForeignExchange225i4 =>
       match unitActEstablished, naturalBand with
       | .established, some b =>
         let personBand :=
           match role with
           | .ordinaryNonResponsibleEmployee => none
           | .directlyResponsibleSupervisor | .otherDirectlyResponsiblePerson => some b
         { unitStatutorilyEligible := true
           unitFined := true
           responsiblePersonSentence := personBand
           cappedAtFiveYearsWithoutPersonalFine := false }
       | _, _ =>
         { unitStatutorilyEligible := true
           unitFined := false
           responsiblePersonSentence := none
           cappedAtFiveYearsWithoutPersonalFine := false }⟩

/-- 定理24：无约束全称审计第30条、第180(2)/(4)、第181(3)、第182(2)与第231条单位犯罪三轨非对称性——证成第180条第4款单位犯罪法定缺位（no-hiding）、第180(2)/181(3)五年封顶且无个人罚金（含情节特别严重/特别恶劣下60个月落差，no-hiding）、第182(2)/231全额1:1转致及普通非责任人员全面排除。 -/
theorem unitCrime_art30_art180p4Omission_fiveYearCaps_vs_art182p2_art231_fullReferral_iff :
    (∀ act role band,
      evaluateSecFxUnitCrime.expected .misuseUndisclosedInfo180p4 act role band =
        ⟨false, false, none, false⟩) ∧
    (∀ off act band,
      (evaluateSecFxUnitCrime.expected off act .ordinaryNonResponsibleEmployee band).responsiblePersonSentence =
        none) ∧
    (∀ off role b,
      (off = .insiderTradingOrTipping180p1 ∨ off = .fabricateFalseInfo181p1 ∨ off = .induceInvestors181p2) →
      (role = .directlyResponsibleSupervisor ∨ role = .otherDirectlyResponsiblePerson) →
      evaluateSecFxUnitCrime.expected off .established role (some b) =
        ⟨true, true, some ⟨b.offence, .upToFiveYearsOrDetention, .noPersonalPropertyPenalty⟩, true⟩) ∧
    (∀ off role b,
      (off = .marketManipulation182p1 ∨ off = .illegalPaymentSettlement225i3 ∨ off = .illegalForeignExchange225i4) →
      (role = .directlyResponsibleSupervisor ∨ role = .otherDirectlyResponsiblePerson) →
      evaluateSecFxUnitCrime.expected off .established role (some b) =
        ⟨true, true, some b, false⟩) ∧
    -- 具体60个月封顶落差对照：第180条第1款与第181条第2款自然人第二档120个月在单位犯罪中降为60个月且无个人罚金
    (let b180 : SecFxSentenceBand :=
       ⟨.insiderTradingOrTipping180p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentProportional1To5x⟩
     let b181 : SecFxSentenceBand :=
       ⟨.induceInvestors181p2, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFixed20kTo200k⟩
     let b182 : SecFxSentenceBand :=
       ⟨.marketManipulation182p1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentGeneralFine⟩
     let b225 : SecFxSentenceBand :=
       ⟨.illegalPaymentSettlement225i3, .fiveYearsOrMoreFixedTerm, .mandatoryProportional1To5xOrConfiscation⟩
     evaluateSecFxUnitCrime.expected .insiderTradingOrTipping180p1 .established .directlyResponsibleSupervisor (some b180) =
       ⟨true, true, some ⟨.insiderTradingOrTipping180p1, .upToFiveYearsOrDetention, .noPersonalPropertyPenalty⟩, true⟩ ∧
     evaluateSecFxUnitCrime.expected .induceInvestors181p2 .established .otherDirectlyResponsiblePerson (some b181) =
       ⟨true, true, some ⟨.induceInvestors181p2, .upToFiveYearsOrDetention, .noPersonalPropertyPenalty⟩, true⟩ ∧
     evaluateSecFxUnitCrime.expected .marketManipulation182p1 .established .directlyResponsibleSupervisor (some b182) =
       ⟨true, true, some b182, false⟩ ∧
     evaluateSecFxUnitCrime.expected .illegalPaymentSettlement225i3 .established .directlyResponsibleSupervisor (some b225) =
       ⟨true, true, some b225, false⟩) := by
  refine ⟨?_, ?_, ?_, ?_, by decide⟩
  · intro act role band; rfl
  · intro off act band
    cases off <;> cases act <;> cases band <;> rfl
  · intro off role b hoff hrole
    rcases hoff with rfl | rfl | rfl <;> rcases hrole with rfl | rfl <;> rfl
  · intro off role b hoff hrole
    rcases hoff with rfl | rfl | rfl <;> rcases hrole with rfl | rfl <;> rfl

/-- 全部法律模型主法源与辅助法源条款定位审计：固定每个模型引用的条、款位置，防止法源错位。 -/
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)
    [secFxCustodialTiers.reading,
     secFxPropertyPenaltyModes.reading,
     secFxOffences.reading,
     secFxCustodialMonthBounds.reading,
     secFxMonthsWithinTier.reading,
     proportionalFineBoundsFen.reading,
     art181FixedFineBoundsFen.reading,
     withinTwoCalendarYears.reading,
     insiderStatutoryBases.reading,
     illegalAcquisitionChannels.reading,
     abnormalTradingIndicators.reading,
     insiderExculpatoryGrounds.reading,
     evaluateArt9ExculpatoryDefense.reading,
     evaluateInsiderPresumptionLayers.reading,
     sensitivePeriodStartTriggers.reading,
     evaluateArt6SensitivePeriod.reading,
     insiderAggravatingFactors.reading,
     computeInsiderAccounting.reading,
     qualifiesArt180p1Serious.reading,
     qualifiesArt180p1EspeciallySerious.reading,
     routeArt180p1Sentence.reading,
     undisclosedInfoCategories.reading,
     undisclosedInfoAggravatingFactors.reading,
     computeArt180p4GainAndFineBase.reading,
     qualifiesArt180p4Serious.reading,
     qualifiesArt180p4EspeciallySerious.reading,
     routeArt180p4Sentence.reading,
     art181ConductKinds.reading,
     routeArt181Sentence.reading,
     art182StatutoryForms.reading,
     fashi2019No9Art1Forms.reading,
     mapFashi2019No9Art1ToAmendmentXIArt182.reading,
     manipulationAggravatingFactors.reading,
     controlledAccountCategories.reading,
     evaluateControlledAccountArt5.reading,
     meetsFloatShare10Pct.reading,
     meetsManipulationVolumeRatioPct.reading,
     exceedsFuturesPositionLimitMultiple.reading,
     qualifiesArt182Serious.reading,
     qualifiesArt182EspeciallySerious.reading,
     routeArt182Sentence.reading,
     illegalPaymentMethods.reading,
     illegalFxMethods.reading,
     routePayFxStatutoryItem.reading,
     payFxAggravatingFactors.reading,
     payFxSeverityFindings.reading,
     computePayFxAccounting.reading,
     evaluatePayFxSeverity.reading,
     routeArt225PayFxSentence.reading,
     payFxConcurrenceOutcomes.reading,
     evaluatePayFxConcurrenceArt5.reading,
     unitActorRoles.reading,
     evaluateSecFxUnitCrime.reading].map positions =
    [[(ArticleId.ordinary 180, "1"), (ArticleId.ordinary 225, "1"), (ArticleId.ordinary 45, "1")],
     [(ArticleId.ordinary 180, "2"), (ArticleId.ordinary 180, "1"), (ArticleId.ordinary 181, "2"),
      (ArticleId.ordinary 182, "1"), (ArticleId.ordinary 225, "1")],
     [(ArticleId.ordinary 180, "4"), (ArticleId.ordinary 180, "1"), (ArticleId.ordinary 181, "1"),
      (ArticleId.ordinary 181, "2"), (ArticleId.ordinary 182, "1"), (ArticleId.ordinary 225, "1")],
     [(ArticleId.ordinary 45, "1"), (ArticleId.ordinary 99, "1")],
     [(ArticleId.ordinary 99, "1"), (ArticleId.ordinary 45, "1")],
     [(ArticleId.ordinary 180, "1"), (ArticleId.ordinary 225, "1"), (ArticleId.ordinary 99, "1")],
     [(ArticleId.ordinary 181, "2"), (ArticleId.ordinary 181, "1")],
     [(ArticleId.ordinary 3, "2"), (ArticleId.ordinary 4, "2"), (ArticleId.ordinary 6, "1"), (ArticleId.ordinary 3, "1")],
     [(ArticleId.ordinary 1, "1"), (ArticleId.ordinary 180, "3"), (ArticleId.ordinary 1, "1")],
     [(ArticleId.ordinary 2, "1")],
     [(ArticleId.ordinary 3, "1")],
     [(ArticleId.ordinary 9, "1")],
     [(ArticleId.ordinary 9, "1")],
     [(ArticleId.ordinary 2, "1"), (ArticleId.ordinary 3, "1"), (ArticleId.ordinary 9, "1")],
     [(ArticleId.ordinary 6, "4"), (ArticleId.ordinary 6, "2"), (ArticleId.ordinary 6, "3")],
     [(ArticleId.ordinary 6, "1"), (ArticleId.ordinary 6, "4"), (ArticleId.ordinary 6, "5")],
     [(ArticleId.ordinary 4, "2")],
     [(ArticleId.ordinary 10, "1"), (ArticleId.ordinary 7, "1"), (ArticleId.ordinary 10, "2"), (ArticleId.ordinary 8, "2")],
     [(ArticleId.ordinary 4, "1"), (ArticleId.ordinary 4, "2"), (ArticleId.ordinary 180, "1")],
     [(ArticleId.ordinary 5, "1")],
     [(ArticleId.ordinary 8, "1"), (ArticleId.ordinary 180, "1")],
     [(ArticleId.ordinary 1, "1")],
     [(ArticleId.ordinary 6, "1")],
     [(ArticleId.ordinary 9, "1"), (ArticleId.ordinary 9, "2"), (ArticleId.ordinary 10, "1")],
     [(ArticleId.ordinary 5, "1"), (ArticleId.ordinary 6, "1"), (ArticleId.ordinary 180, "4")],
     [(ArticleId.ordinary 7, "1"), (ArticleId.ordinary 7, "2"), (ArticleId.ordinary 7, "3")],
     [(ArticleId.ordinary 180, "4"), (ArticleId.ordinary 7, "1")],
     [(ArticleId.ordinary 181, "1"), (ArticleId.ordinary 181, "2")],
     [(ArticleId.ordinary 181, "2"), (ArticleId.ordinary 181, "1")],
     [(ArticleId.ordinary 182, "1")],
     [(ArticleId.ordinary 1, "1")],
     [(ArticleId.ordinary 1, "1"), (ArticleId.ordinary 182, "1")],
     [(ArticleId.ordinary 3, "1")],
     [(ArticleId.ordinary 5, "1"), (ArticleId.ordinary 5, "2")],
     [(ArticleId.ordinary 5, "2"), (ArticleId.ordinary 5, "1")],
     [(ArticleId.ordinary 2, "1")],
     [(ArticleId.ordinary 4, "1")],
     [(ArticleId.ordinary 9, "2"), (ArticleId.ordinary 2, "1")],
     [(ArticleId.ordinary 2, "1"), (ArticleId.ordinary 3, "1"), (ArticleId.ordinary 10, "1")],
     [(ArticleId.ordinary 4, "2"), (ArticleId.ordinary 4, "1"), (ArticleId.ordinary 10, "1")],
     [(ArticleId.ordinary 182, "1")],
     [(ArticleId.ordinary 1, "1")],
     [(ArticleId.ordinary 2, "1")],
     [(ArticleId.ordinary 2, "1"), (ArticleId.ordinary 1, "1")],
     [(ArticleId.ordinary 3, "2")],
     [(ArticleId.ordinary 4, "1"), (ArticleId.ordinary 3, "1"), (ArticleId.ordinary 3, "2"), (ArticleId.ordinary 4, "2")],
     [(ArticleId.ordinary 6, "1"), (ArticleId.ordinary 7, "1")],
     [(ArticleId.ordinary 3, "1"), (ArticleId.ordinary 3, "2"), (ArticleId.ordinary 4, "1"),
      (ArticleId.ordinary 4, "2"), (ArticleId.ordinary 6, "2")],
     [(ArticleId.ordinary 6, "2"), (ArticleId.ordinary 225, "1")],
     [(ArticleId.ordinary 5, "1"), (ArticleId.ordinary 191, "1")],
     [(ArticleId.ordinary 5, "1"), (ArticleId.ordinary 191, "1")],
     [(ArticleId.ordinary 231, "1"), (ArticleId.ordinary 30, "1")],
     [(ArticleId.ordinary 231, "1"), (ArticleId.ordinary 30, "1"), (ArticleId.ordinary 180, "2"),
      (ArticleId.ordinary 181, "3"), (ArticleId.ordinary 182, "2"), (ArticleId.ordinary 11, "1"),
      (ArticleId.ordinary 8, "1"), (ArticleId.ordinary 9, "1")]] := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.SecuritiesAndForeignExchangeCrimes
