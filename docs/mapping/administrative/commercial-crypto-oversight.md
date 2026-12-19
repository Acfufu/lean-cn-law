## 商用密码采购审查、进出口与监管责任

模块 `CnLaw.Semantics.Administrative.Cryptography.CommercialOversight`，命名空间 `CnLaw.Semantics.Cryptography.CommercialOversight`。

[《中华人民共和国密码法》](https://www.sca.gov.cn/sca/xxgk/2023-06/04/content_1057225.shtml)（`cn_04_070`）于 2019-10-26 通过，依第44条自 2020-01-01 施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为 2019 年通过。2026-12-18 核对国家密码管理局正文与固定镜像 `lexifina/china-law@8cfb75cf/法律/密码法`，本模块所引文字未见异文。检索未见 2026-08-28 后修改或废止本法的决定。

| 条款 | 判断和边界 | 证明 |
| --- | --- | --- |
| 21.2 | 行政机关或其工作人员利用行政手段强制转让商用密码技术，才命中本项禁令。无需外商投资背景。 | `crypto_coercion_iff` |
| 24.1 | 从业单位开展商用密码活动，须满足有关法律、行政法规、强制性国家标准及本单位公开标准的适用技术要求。前三类均满足时，第四类可单独改变结论。 | `crypto_technical_iff`、`crypto_published_controls` |
| 27.2 | 关键信息基础设施运营者采购涉及商用密码的网络产品或服务，可能影响国家安全即须通过国家安全审查。 | `crypto_review_duty` |
| 31.2 | 监管部门及其工作人员不得要求从业单位或检测、认证机构向其披露密码相关专有信息。即使未强制转让技术，索取源代码仍可触犯该禁令。 | `crypto_demand_iff`、`crypto_demand_without_transfer` |
| 31.2 | 对履职知悉的商业秘密或个人隐私，分别检查泄露、非法向他人提供。 | `crypto_secrecy_iff` |
| 37.2 | 在须审查的采购中，实际使用未经审查或审查未通过的对象才触发责令停止使用。仅采购尚未使用不触发。同一时点同一次审查的两种瑕疵同时报真则待核。审查义务未确认时，停用条件待核。义务已确认且两种瑕疵不冲突时，按实际使用与任一瑕疵的三值合取判断。 | `crypto_stop_iff`、`crypto_review_conflict`、`crypto_before_use`、`crypto_stop_pending`、`crypto_stop_in_scope` |
| 38 | 复用第28条的范围和大众消费类例外。分别查实际进口与进口违规、实际出口与出口违规。进口事实不能与出口违规拼接。例外成立时两项制度均不适用，处罚判断均留待核实。各方向范围未确认时该项待核，范围已确认时取该方向行为与违规的三值合取。 | `crypto_trade_referral_iff`、`crypto_consumer_referral`、`crypto_cross_direction`、`crypto_import_pending`、`crypto_import_in_scope`、`crypto_export_pending`、`crypto_export_in_scope` |
| 40 | 处分须核实所列部门或单位的工作人员在密码工作中的行为。非法提供履职知悉的个人隐私已足以满足信息和行为要件，部门违反禁令不能确定个人责任。 | `crypto_staff_scope`、`crypto_privacy_discipline` |

### 证据和适用范围

每次核同一对象和时点。单项证据缺失或冲突记为未定。主体范围未经确认时不判断相应行为后果。第24条逐类检查全部适用要求，确认某类无适用要求时该类满足，适用性不明则待核。第31条与第40条共用信息与行为条件，主体分别输入。第40条只查披露分支。

[既有认证与使用模型](cryptography-regulation.md)处理第25至29条中的检测认证、应用安全性评估、进出口范围和电子政务机构认定。第27条第2款的采购审查另有条件。第37条仅新增第2款停止使用条件，不计算罚款。

[《商用密码管理条例》](https://www.mee.gov.cn/zcwj/gwywj/202305/t20230529_1031579.shtml)依第67条自 2023-07-01 施行。第40、61条可对照采购与使用的区别。第31至33条涉及清单、领证、交验和海关质疑。清单归属、具体违规事实由外部核定。模型不分配商务主管部门与海关的个案管辖，不决定放行或处罚幅度。尚待独立原文对照及法学复核，未主张立法缺陷。
