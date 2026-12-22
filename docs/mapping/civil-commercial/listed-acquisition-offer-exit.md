## 上市公司收购中，何时限制交易，何时允许股东退出？

模块 `CnLaw.Semantics.CivilCommercial.ListedAcquisition.OfferAndExit`，命名空间 `CnLaw.Semantics.ListedAcquisition.OfferAndExit`。

[《中华人民共和国证券法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html)（`cn_03_013`）于2019-12-28修订公布，2020-03-01施行。所引六条与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。2026-12-19检索官方公开资料，未检出2026-08-28后通过的修废决定。

每次核查同一收购的一个阶段。方式可以随阶段改变。约定日数合限不能证明交易时仍在收购期内。未核实或证据冲突的事实记为未定，主体不符时不判其个案责任。

| 条款 | 条件与效果 | 定理 |
|---|---|---|
| 62 | 投资者可以选用要约或协议方式。其他方式须另核合法性，方式不明或其他方式的合法性未查清时待核。 | `acquisition_route_scope` |
| 67 | 约定期限不得少于30日或超过60日，两端均含本数。29、61日不合限，30、31、59、60日合限。未查明日数时待核。 | `offer_days_range` `offer_days_neighbors` |
| 70 | 仅在要约阶段确认收购人身份后判断。期内不得卖出目标股票，买入另查形式与条件。期外本条禁令不触发，期间不明且买入两项均符合时，卖出待核，两种买入读法均不触发。 | `takeover_bans_scope` `takeover_bans_active` `takeover_bans_timing` |
| 70 | 两项偏离均查明时，恰有一项偏离才会使期内买入结论不同。只改变形式而未超出条件即可验证。 | `takeover_purchase_divergence` `takeover_single_departure` |
| 72 | 协议双方可临时委托证券登记结算机构保管协议转让的股票，并把资金存放于指定银行。只核整套可选安排。缺一项不能据此认定单项违法。 | `takeover_custody_package` |
| 74(1) | 期限届满且股权分布不符合交易所上市要求，交易所应依法终止上市。其余仍持股者有同条件出售权，收购人应承购。要约条件不明只使拟售条件的比对待核。 | `takeover_delisting_trigger` `takeover_residual_right` |
| 74(2) | 收购完成且不再具备股份有限公司条件才触发变更企业形式义务。退市时仍具备公司形态条件，便不触发该义务。 | `takeover_conversion_trigger` `takeover_delist_without_conversion` |
| 75 | 收购人所持目标股票在完成后18个公历月内限售。缺日期、无效日期、完成日及此前均待核。验证末日前后各1日和末日，2022-08-31完成，2024-02-29仍在窗口内，2024-03-01已在窗口外。 | `takeover_lock_missing` `takeover_lock_invalid` `takeover_lock_window` `takeover_lock_neighbors` |

### 待法学复核的问题与适用边界

第70条用“和”连接形式与条件。若分别禁止两种偏离，可防止收购人只改形式绕开要约。若两项共同修饰一次买入，须同时偏离才触发。两种候选均保留。[证监会公布的《上市公司收购管理办法》](https://www.csrc.gov.cn/csrc/c106256/c1653983/content.shtml)（2020年修订文本）第38条沿用这一表述，期间从公告后写到届满前。尚未据此确定唯一读法，也未认定立法缺陷。

模型只检查本法列出的条件。个案还须核对该办法第37条竞争要约例外、第44条收购完成前报告书规定的合理行权期间、第74条同一实际控制人控制的不同主体间转让及其第六章要求。第75条按不计完成日、末月对应日计入、无对应日取月末计算，未处理顺延。窗口外不推定可自由转让。
