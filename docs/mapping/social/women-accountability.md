## 侵害妇女权益后，何时责令改正，何时追究个人责任？

模块 `CnLaw.Semantics.Social.WomenAccountability.CorrectionAndLiability`，命名空间 `CnLaw.Semantics.Social.WomenAccountability.CorrectionAndLiability`。

[《中华人民共和国妇女权益保障法》](https://gzca.miit.gov.cn/zwgk/zcwj/zcfg/art/2022/art_47b4c78a8f52484587e1b198c52fa909.html)（`cn_06_007`）于 2022-10-30 修订公布，2023-01-01 施行。2026-12-19 核对所引条款，与固定镜像 `lexifina/china-law@8cfb75cf/法律/妇女权益保障法` 一致。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23)列明该版。检索 2026-08-28 以来的修改决定，未发现新修订或废止。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

| 条款 | 事实与后果 | 定理 |
| --- | --- | --- |
| 79.1 | 报告义务适用且事实上未报告，才对直接负责的主管人员和其他直接责任人员依法处分。未能确认个人责任类别，结论未定。 | `women_report_personal`, `women_report_unassigned` |
| 80.2 | 学校或用人单位违法未采取必要防治措施，由此侵害妇女权益或造成恶劣社会影响，上级机关或主管部门应责令改正。对直接责任人另查拒不改正或情节严重。没有拒不改正且严重程度未明时，改正要求可以成立，处分仍待核。 | `women_prevention_results`, `women_prevention_escalation`, `women_prevention_unknown`, `women_prevention_contrast` |
| 81.1 | 住宿经营者违法未履行报告或其他所引义务，须并处罚款。先查并罚要求，再查该要求成立且拟罚数额合规。以上、以下含本数，区间为 1000000 至 5000000 分。核验 0、1 分及两端各自上下 1 分。 | `women_lodging_band`, `women_lodging_edges`, `women_lodging_scope` |
| 82.1 | 违法贬低损害妇女人格不限于大众传播媒介。对公安、网信、文化旅游、广播电视、新闻出版及其他有关部门，分别查改正和行政处罚职权。只核实前者时，处罚待核。 | `women_dignity_powers`, `women_dignity_unclassified` |
| 84.2 | 国家机关及其工作人员未依法履职，未及时制止侵害或未给受害妇女必要帮助，还须由此造成严重后果。仅有失职不足以确认直接责任人处分。 | `women_official_harm`, `women_official_scope` |
| 85.1 | 违反本法侵害妇女合法权益时，分别查其他法律法规的行政处罚规定、所致财产损失或人身损害、犯罪构成。人身损害已证即可满足民事损害条件，行政处罚转致和刑事追究仍各依其据。 | `women_parallel_grounds`, `women_parallel_injury` |

第79、81条所引第22条第2款、第26条的义务由外部核定。第81条只检验并罚要求及金额，警告、停业整顿和证照处罚的选择另核。第80条第2款的拒不改正须另查先前要求和拒绝，不能把应当责令改正当作已经责令。

按同一事件核查。证据冲突或缺失的事实记为未定。合取中明确为否的条件、析取中明确成立的条件仍能决定结果。身份无法归类或职权未获确认时，相应主体的处理结论未定。否定仅限所查条件，不推论全面免责。未发现足以认定解释冲突或立法缺陷的依据。独立原文对照和法学复核待做。
