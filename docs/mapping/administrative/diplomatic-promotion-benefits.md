## 驻外外交人员晋升、工资依据和家属待遇

模块 `CnLaw.Semantics.Administrative.DiplomaticService.PromotionBenefits`，命名空间 `CnLaw.Semantics.DiplomaticService.PromotionBenefits`。

[《中华人民共和国驻外外交人员法》](https://www.mfa.gov.cn/wjb_673085/zfxxgk_674865/zcfg/fl/201802/t20180214_9276668.shtml)（`cn_04_054`）于2009-10-31通过并公布，2010-01-01施行。所引外交部原文与固定镜像 `lexifina/china-law@8cfb75cf/法律/驻外外交人员法` 一致。[2026-08-28现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列2009年通过版。[2026-11-06修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。截至2026-12-18检索未见后续修废决定。

第18条核同一次职务和相应衔级晋升。第16、17条的权限结论及另定的条件、期限由外部核实。各项事实分为已确认、已否定和未决。主体不符或未查明时，个案结论未决。否定只表示本项条件未满足。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 18.1–18.3 | 三等秘书、副领事与其余列明目标分属两组。两组均核条件、期限、逐级及职务和衔级各自的权限。第二组另需驻外外交机构的晋升意见和择优。 | `dipPromo_routes`, `dipPromo_screen` |
| 18.1 | 第一组延期须经考核认定不具备条件，有驻外外交机构意见为据并经派出部门批准。若同一条件又被确认满足，延期判断未决。 | `dipPromo_delay`, `dipPromo_conflict` |
| 19 | 受处分期间不得晋升，目标职务即使未列入第18条也受此限。未列目标在其他情况下未决。 | `dipPromo_bar` |
| 35 | 驻外工资依据须查齐职务、衔级和级别。配偶是否随任不影响这项核查。 | `dipPay_basis` |
| 41.1–41.2 | 随任须经派出部门批准。实际随任的配偶在任期结束或提前调回时应同时结束随任。提前调回已核实而随任事实未明时，义务未决。 | `dipSpouse_approval`, `dipSpouse_end`, `dipSpouse_recall` |
| 42 | 随任期间配偶休假另查职务、衔级、任职年限和驻在国生活条件。仅级别未核，工资依据未齐，休假依据仍可齐备。 | `dipLeave_basis`, `dipLeave_grade` |
| 43 | 模型按国家机关和事业单位人员均须在编理解，“在编”的修饰范围待法学复核。三类企业人员及现役军人另列。配偶身份和人员资格已确认且阶段无冲突时，原单位工作安排规则适用当且仅当正在随任，或已结束随任并回国。两条路径均未确认且仍有可能适用时待核。 | `dipSpouse_staff`, `dipSpouse_workResult`, `dipSpouse_workStage`, `dipSpouse_return` |
| 43 | 逐次查原单位是否因随任开除、辞退或收费，包括补偿金、管理费等。禁令未另加回国条件。同一次随任既在持续又已结束，两项判断均未决。 | `dipSpouse_protection`, `dipSpouse_inconsistent` |
| 44 | 未随任且经派出部门批准才可赴驻外外交机构探亲。随任批准不能补足探亲批准证据。待遇核查通过须同时确认配偶身份、未随任、获准探亲，以及探亲假、旅费和补贴均按规定落实。 | `dipSpouse_visit`, `dipSpouse_benefits`, `dipSpouse_visitProvision`, `dipSpouse_distinct` |
| 45.1 | 未成年子女赴驻外外交机构随居、探亲，分别核实批准是否涵盖该目的。两者均获批但未成年事实不明时，两项均未决。 | `dipChild_approval`, `dipChild_pending` |

第35、42条只比较资料是否齐备，不据此计算工资或假期。第43条的工作安排限于所列配偶与原单位，不推定本人回国后的岗位或休假。第45条第1款按批准范围分别核实，不要求两份文件。第2款的教育保障另论。未发现足以主张立法缺陷的依据，独立原文与规则对照及法学复核待开展。
