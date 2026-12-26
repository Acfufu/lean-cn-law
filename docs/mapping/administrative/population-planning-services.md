## 生育许可、家庭扶助与托育服务

[《中华人民共和国人口与计划生育法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202306/t20230625_3144425.html)于 [2021-08-20 第二次修正并施行](https://wb.flk.npc.gov.cn/flfg/PDF/3c59272858dc41d89ebb8d641bea5e5a.pdf)。[截至 2026-08-28 的现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明最近一次修正为 2021 年。17 处引文逐字核对北京市政府所载全文与固定镜像，未见异文。

法律编号 `cn_04_039`，模块及命名空间 `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilySupport`。证据不足或相互抵触的事实记为未决。否定结论只针对所查条件。

| 条款 | 哪个事实改变结论 | 证明 |
| --- | --- | --- |
| 18(1) | 一对夫妻拟再生育 1 人。已有 2 人时仍在一般许可内，已有 3 或 4 人时须另查依据。人数未核定则待定。 | `count_boundary`, `count_unknown` |
| 18(2–3) | 再生育和少数民族具体办法均由省、自治区、直辖市人大或其常委会规定。省政府不在这两款的授权内。一方为少数民族不直接增加名额。 | `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilySupport.maker_limits` |
| 18(2,4) | 夫妻双方户籍地省级规定不一致时，只比较能否提出同一请求，一地符合即取有利结果。规定差异未证实且结论不同则待定。已有 3 人仍可能提出请求，不推定获批。 | `favorable_iff`, `inconsistent_inputs`, `beyond_three` |
| 21(1) | 免费技术服务须同时核实育龄夫妻、实行计划生育和国家规定的基本项目。 | `free_iff` |
| 28(3) | 确认托育机构后，分查设置和服务是否均达标、是否向县级人民政府卫生健康主管部门备案。备案不能补足服务不达标。 | `nursery_compliance`, `filing_independent`、`nursery_status` |
| 31(1–4) | 一孩政策期间的自愿终身一孩承诺涉及发证。具体奖励另核实际获证和适用规定，单位执行还须法律、法规或规章指定其落实。老年人奖励扶助按当时应享资格延续。 | `employer_iff`, `issue_not_receipt`, `continued_independent` |
| 32(1) | 仅核首句。获证和其他扶助条件均成立时，独生子女意外伤残在两种读法下均满足事件条件。非意外死亡的区别见下。 | `death_difference`, `disability_suffices`、`aid_status` |
| 41(2) | 托育机构虐待婴幼儿时，直接负责的主管人员和其他直接责任人员终身不得从事婴幼儿照护服务。主体未确认或同一人被同时列为两类时待核。备案和达标不能替代责任核查。 | `ban_iff`, `ban_pending`, `filing_no_immunity` |
| 46(1) | 公民、法人或其他组织认为行政机关实施计划生育管理侵犯自身合法权益，核对依法复议或诉讼的共同前提。主体未核定则待定。不判受理、程序先后或胜诉。 | `remedy_iff`, `applicant_unknown` |

### 第 32 条待法学复核的问题

假设夫妻已获证，其他扶助条件均满足，独生子女未发生意外伤残，因非意外原因死亡。若“意外”只修饰伤残，模型判定符合扶助条件。若也修饰死亡，结论相反。[灵宝市特别扶助办事说明](https://www.lingbao.gov.cn/16000/616608864/1340512.html)列出死亡时未加意外原因限制，在该项目范围内支持前一种读法。此处只比较文义，不据此认定全国存在解释冲突或立法缺陷。

第 25、39、40 条沿用既有休假及禁令处罚专题。第 41 条只查禁业，不计算罚款，也不沿用旧版社会抚养费规则。

### 县政府要优先照顾贫困家庭，能否据此制定实施办法？

模块及命名空间 `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilyMeasures`。

一家实行计划生育的非农村贫困家庭向县政府申请社会救济。第 33 条分号后重新列明受益家庭。本模型据此单独核对贫困和实行计划生育两项家庭条件，是否承接前句的农村限制仍待法学复核。若同一家申请发展经济的培训支持，第一分句的农村条件不成立。按此读法，县政府承担优先照顾职责，第 34 条列明的制定机关却不含县政府。换成设区的市政府，还要核实事项属于第四章规定的奖励和社会保障措施、依据本法和有关法律、行政法规的规定并结合当地实际。见 `county_support_without_rulemaking`。

本节依据[2021 年 8 月 20 日公布施行的第二次修正文本](https://wb.flk.npc.gov.cn/flfg/PDF/3c59272858dc41d89ebb8d641bea5e5a.pdf)，与[北京市政府全文](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202306/t20230625_3144425.html)及固定语料逐款核对。

| 条款 | 可核查的边界 | 证明 |
| --- | --- | --- |
| 23(1) | 国家按规定奖励夫妻。夫妻身份和实行计划生育均已证实，具体奖励条件未明时仍待核。 | `reward_status` |
| 33(1) | 资金、技术、培训查实行计划生育的农村家庭发展经济。扶贫贷款、以工代赈、扶贫项目、社会救济查实行计划生育的贫困家庭。两类可并存，各自的“等”另核。机关待定时，已排除的家庭条件仍能排除该项。 | `listed_support`, `residual_limits`, `actor_limits`, `relief_without_rural_status` |
| 34(1) | 省、自治区、直辖市、设区的市、自治州的人大、常委会或政府可以制定。市是否设区待核，其他条件满足时结果待定。市辖区不在列。 | `area_limits`, `CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilyMeasures.maker_limits`, `authority_status`, `county_support_without_rulemaking` |

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_039 --articles 23 33 34` 核对整款，运行 `lake env lean CnLaw/Semantics/Administrative/PopulationPlanningServices/FamilyMeasures.lean` 复验证明。第 34 条抽取记录 i_63 的结构化字段未含章范围，整款引文与 `authority` 单独保留该限制。输出只查本条职责或授权。贫困、农村身份与未列举项目归类须另核，不推定获批、金额、文件效力。涉及行政救济时另查上文第 46 条，不能由待遇结论推定侵权。
