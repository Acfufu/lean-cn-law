## 招标投标法：法定期限、三家门槛与法律责任

模块 `CnLaw.Semantics.Economic.MarketDuties.BiddingPeriods`、`CnLaw.Semantics.Economic.MarketDuties.BiddingSanctions`，命名空间 `CnLaw.Semantics.BiddingPeriods`、`CnLaw.Semantics.BiddingSanctions`。

《中华人民共和国招标投标法》（2017 年 12 月 27 日修正，2017 年 12 月 28 日施行）的第 17、23、24、28、34、45、46、47、49、50、51、53、54、56、57、59、60 条，见 `CnLaw/Semantics/Economic/MarketDuties/BiddingPeriods.lean` 与 `BiddingSanctions.lean`。法条原文核对[北京市审计局转载的官方全文](https://sjj.beijing.gov.cn/zwxx/zcwj/xflfg/202611/t20261103_4930572.html)与固定镜像。语料 `corpus/tender_bidding_law.md` 全文收录 68 条；前两个模块的范围如下，另见文末第 43、55、64 条。

**覆盖范围。** `BiddingPeriods` 覆盖第 17、23、24、28、34、45、46、47 条的期间、三家门槛的阶段计数、时序与同日检查；`BiddingSanctions` 覆盖第 49、50、51、53、54、56、57、59、60 条的罚款区间、比例与资格限制，金额以整数“分”计，比例以交叉相乘精确比较。第 52 条由既有罚款模块覆盖，第 48、58 条已有审计缺陷定理，本专题不重复建模。“情节严重”等不确定概念由外部事实认定。全文 68 条不表示全部条文均已登记；无关条文、招标投标程序的其他阶段以及个案裁量不在本专题内。

### 条文核验定理索引

| 条文 | 核验内容与边界 | 代表性 Lean 定理 |
| --- | --- | --- |
| 17 | 三家门槛的通用计数，以及第 17 条邀请对象阶段的计数。 | `CnLaw.Semantics.BiddingPeriods.quorum_iff`, `CnLaw.Semantics.BiddingPeriods.invitationThreshold_iff` |
| 23 | 澄清或修改至迟在投标截止前十五日书面通知的期限条件。 | `CnLaw.Semantics.BiddingPeriods.clarification_iff` |
| 24 | 招标文件开始发出至投标截止最短二十日的准备期条件。 | `CnLaw.Semantics.BiddingPeriods.prep_iff` |
| 28 | 截止时刻前送达及时、后送达应拒收，恰在截止时刻保留空档；开标前递交人数与重新招标条件；邀请三家但仅两家在开标前递交应重新招标，以及评标后有效数不改变第 28 条门槛。 | `CnLaw.Semantics.BiddingPeriods.timely_iff`, `CnLaw.Semantics.BiddingPeriods.article28Threshold_iff`, `CnLaw.Semantics.BiddingPeriods.article28RetenderRequired_iff`, `CnLaw.Semantics.BiddingPeriods.article28_result_independent_of_valid_count`, `CnLaw.Semantics.BiddingPeriods.invited_three_submitted_two`, `CnLaw.Semantics.BiddingPeriods.valid_two_after_evaluation_no_article28_retender` |
| 34 | 投标截止日与开标日同日的必要但非充分检查。 | `CnLaw.Semantics.BiddingPeriods.opening_iff` |
| 45 | 定标、发出中标通知书与订约次序的合成条件。 | `CnLaw.Semantics.BiddingPeriods.combined_requires_decision_order` |
| 46 | 书面合同不先于中标通知书发出日且不晚于发出后第三十日。 | `CnLaw.Semantics.BiddingPeriods.contract_iff` |
| 47 | 书面报告不先于定标日且不晚于定标后第十五日。 | `CnLaw.Semantics.BiddingPeriods.report_iff` |
| 49 | 规避招标的罚款基数、比例与责任边界。 | `CnLaw.Semantics.BiddingSanctions.art49_iff` |
| 50 | 招标代理机构泄密或串通的罚款与资格限制边界。 | `CnLaw.Semantics.BiddingSanctions.art50Fixed_iff` |
| 51 | 限制排斥潜在投标人的罚款区间边界。 | `CnLaw.Semantics.BiddingSanctions.art51Fixed_iff` |
| 53 | 串通投标或行贿谋取中标的罚款与资格限制边界。 | `CnLaw.Semantics.BiddingSanctions.art53_iff` |
| 54 | 弄虚作假骗取中标的罚款与资格限制边界。 | `CnLaw.Semantics.BiddingSanctions.art54_iff` |
| 56 | 评标委员会成员及参加评标的有关工作人员违法行为的罚款区间边界。 | `CnLaw.Semantics.BiddingSanctions.art56Fixed_iff` |
| 57 | 招标人在推荐候选人之外定标或全部投标被否决后自行定标的千分之五至千分之十比例罚款边界。 | `CnLaw.Semantics.BiddingSanctions.art57_iff` |
| 59 | 招标人与中标人不按招投标文件订立合同或订立背离实质性内容协议的千分之五至千分之十比例罚款边界。 | `CnLaw.Semantics.BiddingSanctions.art59_iff` |
| 60 | 中标人不按合同履行义务且情节严重时取消二年至五年投标资格的年限边界（不可抗力除外）。 | `CnLaw.Semantics.BiddingSanctions.art60Ban_iff` |

### 期间与门槛（BiddingPeriods）

第 24 条要求招标文件开始发出至投标截止不少于 20 日，恰满 20 日满足；第 23 条要求澄清或修改至迟在截止前 15 日书面通知。第 46 条的订约规则同时校验先后与上限：书面合同不得先于中标通知书发出日，且不得晚于发出后第 30 日；第 47 条同样要求报告不得先于定标日、且不超过定标后第 15 日。第 45 条第 1 款要求中标人确定后发出中标通知书，因此同一项目的合成模型还要求定标日不晚于通知书发出日。`contract_iff`、`report_iff`、`combined_iff` 给出完整条件，`contract_before_notice`、`report_before_determination`、`combined_reversed_award_counterexample` 证明倒序输入被拒绝，`combined_witness` 以第 49 日定标、第 50 日通知、第 80 日订约、第 64 日报告验证合规时序（第 25 日为澄清日、第 40 日为截止日、准备期 25 日）。

**第 28 条“截止时刻”的粒度。** `timelyRule` 与 `lateRule` 接收同一精度的时间戳（例如以分钟计），不再用“日”把同一天混同为同一时刻。10:00 为截止时刻时，09:59 送达属于“截止时间前”而及时，10:01 属于“截止时间后”应拒收；恰在 10:00 送达时，第 28 条第 1 款的“前”与第 2 款的“后”均未覆盖，模型保留这一空档并明确输出既不及时也不触发拒收，而不是把当天整体视为恰好截止。`same_precision_before_equal_after` 分别验证前、等、后三种关系。

**三家门槛的计数阶段。** 邀请对象（第 17 条）、开标前实际递交投标文件的投标人数（第 28 条第 1 款）与评标后有效投标数是三个不同阶段的计数，不得互相代入。`quorumRule` 只是不指明阶段的通用“不少于三家”计数；`invitationThreshold`（源绑定 `invitationRule`）显式取 `BidderCounts.invited`，`article28Threshold` 与 `article28RetenderRequired`（源绑定 `article28QuorumRule`、`article28RetenderRule`）显式只取 `BidderCounts.submittedBeforeOpening`，`article28_result_independent_of_valid_count` 证明第 28 条的门槛与重新招标义务不随评标后有效数改变。`invited_three_submitted_two` 证明邀请三家但只有两家在开标前递交时，邀请数量达标而第 28 条投标人数不足、应当重新招标；`valid_two_after_evaluation_no_article28_retender` 与 `valid_two_result_same_as_valid_three` 证明三家在开标前按时递交、评标否决一份后仅余两家有效（另两份具有竞争性、无其他否决事由）时，第 28 条人数仍为三家达标、不因此触发第 28 条重新招标。评标后有效投标数不足三个时是否明显缺乏竞争及如何处理，由评标委员会依《评标委员会和评标方法暂行规定》第 27 条判断，本模块不代替该裁量，也不从评标后的 2 直接推出第 28 条重新招标。

**同日检查（第 34 条）。** `openingRule` 只比较招标文件确定的投标截止日与开标日是否为同一天，是必要条件而非充分条件；输入不含具体时刻，因此同日 10 时截止、11 时开标仍会通过本项检查。具体时刻、公开方式与地点预先确定另行核查。本项结论仅为同日检查，不表示具体开标时刻已符合第 34 条。

### 法律责任（BiddingSanctions）

第 49 条（规避招标）、第 50 条（招标代理机构泄露应当保密的情况和资料或与招标人、投标人串通）、第 51 条（限制排斥潜在投标人）、第 53 条（串通投标或行贿谋取中标）、第 54 条（弄虚作假骗取中标）、第 56 条（评标委员会成员及参加评标的有关工作人员违法）、第 57 条（招标人在推荐候选人之外定标或全部投标被否决后自行定标）、第 59 条（招标人与中标人不按招投标文件订立合同或订立背离实质性内容协议）、第 60 条（中标人不履行或不按合同履行义务，情节严重取消二年至五年投标资格，不可抗力除外）的定额罚款区间（第 50、51、56 条）、按项目合同金额或中标项目金额计算的千分之五至千分之十比例罚款（第 49、53、54、57、59 条）、资格限制年限（第 50、53、54、60 条）与责任人员罚款比例（第 50、53、54 条），均由 `art49_iff`、`art50Fixed_iff`、`art51Fixed_iff`、`art53_iff`、`art54_iff`、`art56Fixed_iff`、`art57_iff`、`art59_iff`、`art60Ban_iff` 等定理刻画。端点、零基数、区间外与资格年限边界另有对应 `*_edges` 定理；不确定法律概念与处罚裁量由外部认定。

**边界。** 前两个模块只判法定期间、门槛、次序、金额与比例条件，不判断个案节假日、送达在途、招标人内部审批、评标实体内容或证据真实性；外部事实以布尔或数值输入核定。

### 定标前谈判何时导致中标无效？

模块 `CnLaw.Semantics.Economic.MarketDuties.BiddingNegotiation`，命名空间 `CnLaw.Semantics.BiddingNegotiation`。

据[法律全文](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_1f79dd79321441a0831f3aed697b4535.html)第 68 条，本法自 2000 年 1 月 1 日起施行。[2017 年 12 月 27 日修正决定](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=63557)自次日起施行。设同一项目适用下列规定，招标人在确定中标人前与投标人谈判价格。

| 条款 | 判断与边界 | Lean 定理 |
| --- | --- | --- |
| 第 43 条 | 禁令也涵盖投标方案或其他实质性事项。自愿招标仍受禁令约束。确实同时不属“前”，记录精度不足则先后待核。 | `CnLaw.Semantics.BiddingNegotiation.breach_iff` |
| 第 43 条 | 谈判发生在定标同时或之后、招标人与投标人未谈判、谈判未涉及实质事项，任一情形属实即排除违反禁令。其余未能确认违反的情形待核。 | `CnLaw.Semantics.BiddingNegotiation.breach_negated_iff` |
| 第 55 条第 1 款 | 依法必须招标时，这一违法行为触发警告。对单位直接负责的主管人员和其他直接责任人员依法给予处分，处分种类另定。抽取条件只列谈判事项，模型依第 43 条另判违法。 | `CnLaw.Semantics.BiddingNegotiation.discipline_iff` |
| 第 55 条第 2 款 | 满足前款项目和行为条件后，只有影响中标结果才由本款导致中标无效。确认没有影响仍须警告。 | `CnLaw.Semantics.BiddingNegotiation.impact_controls_invalidity` |
| 第 55 条 | 警告、处分和无效共用必须招标及违法谈判要件。处分另查个人责任，无效另查影响。待核事项不自动作否。 | `CnLaw.Semantics.BiddingNegotiation.consequences_eq` |
| 第 64 条 | 两种根据触发本条义务都以依法必须招标为前提。已确定为自愿招标时，即使影响待核，也排除本条义务。 | `CnLaw.Semantics.BiddingNegotiation.recovery_eq` |
| 第 64 条 | 必须招标项目依第 55 条中标无效，或另因违反本法导致中标无效，均触发处理义务。 | `CnLaw.Semantics.BiddingNegotiation.recovery_iff` |
| 第 64 条 | 必须招标项目已确认违反谈判禁令，已排除其他无效根据但结果影响待核时，处理义务待核。 | `CnLaw.Semantics.BiddingNegotiation.unresolved_recovery` |
| 第 64 条 | 触发后可从其余投标人中依法另选符合中标条件者，或依法重招。原中标人即使符合条件，也不属其余投标人。另选者确属其余投标人但中标条件待核时，履行情况待核。 | `CnLaw.Semantics.BiddingNegotiation.fulfillment_iff` |
| 第 64 条 | 另选来源或中标条件任一不符、重招不依法或两路均未采取，均不满足。另选两项均待核、重招合法性待核或处理方式不明时保留待核。 | `CnLaw.Semantics.BiddingNegotiation.fulfillment_negated_iff` |

另选时须核查第 40 至 42 条、第 57 条的推荐和中标条件。依法必须招标的项目如所有投标均被否决，应当重新招标。仅凭排名不能认定可以递补。

项目范围、第 67 条资金方规定及社会公共利益例外须另核。第 39 条评标委员会要求澄清本身不足以认定招标人谈判。[《招标投标法实施条例》（2019 年修订）](https://xzfg.moj.gov.cn/front/law/detail?LawID=339)第 81 条的实质性影响和能否补救另核。模型不决定排名、路径优先顺序或中标整体效力。

用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_03_015 --articles 43 55 64` 检查四款记录，用 `lake env lean CnLaw/Semantics/Economic/MarketDuties/BiddingNegotiation.lean` 复现算例。
