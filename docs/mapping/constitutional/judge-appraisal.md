# 法官年度考核为基本称职，能否申请复核和晋升工资档次？

对考核结果有异议，法官可以申请复核。基本称职的年度结果可以作为调整工资的依据，但没有达到第59条第2款列明的晋档等次。称职和优秀满足这一项条件，是否晋档还要依规定办理。

[《中华人民共和国法官法》及主席令第二十七号](https://fgw.sh.gov.cn/cmsres/ba/ba3e00dc12b746e2b976406314cf6e0f/efd8e542836561fe73c3d4b87b57fd82.pdf) 第1、8、9、12页，2019-04-23修订，2019-10-01施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) 截至2026-08-28列明2019年修订。固定语料为 `corpus/national/cn_02_026/source.json`，镜像版本 `8cfb75cf`。

[模型](../../../CnLaw/Semantics/Constitutional/JudgeSelection/Appraisal.lean)与命名空间均为 `CnLaw.Semantics.Constitutional.JudgeSelection.Appraisal`。[登记分片](../../../data/semantic_coverage/judge-appraisal.json)中每个定理只登记一次。复用[第42条](judge-selection-recusal.md)的四档等次和结果用途。

| 条款及抽取记录 | 如何核对 | 证明 |
| --- | --- | --- |
| 第38条 i_57 | 法院设委员会，委员会负责本院法官考核。按证据状态查询程序清单。 | `checklist_iff` |
| 第39条两款 i_58、i_59 | 总人数5至9含两端，主任须为本院院长。人数未知但主任明确不符，仍可排除。 | `president_and_size`、`absent_count` |
| 第40条 i_60 | 全面、客观、公正，平时和年度考核须结合。 | `combined_required` |
| 第41条 i_61 | 查审判工作实绩、职业道德、专业水平、工作能力、审判作风。另核实绩是否为重点，权重留待外部判断。 | `focus_separate` |
| 第43条同款两句 i_64[0]、[1] | 书面、通知本人分别核实。异议触发申请权，不附加收到书面通知的条件。 | `review_independent` |
| 第59条第1款 i_88 | 定期增资制度和个人晋档分开核查。 | `periodic_and_basic` |
| 第59条第2款 i_89 | 年度记录与引用逐对核对。所有可能配对须一致支持同一侧。 | `salary_distinction`、`candidate_consensus`、`conflicting_record` |

例如，7人委员会由本院院长任主任，考核结果仅口头通知本人。人数和主任符合，书面通知缺失。法官提出异议可申请复核。若年度记录和引用均为基本称职，晋档等次条件不满足。若可能是称职或基本称职，则待核。若可能是优秀或称职且各配对内部一致，则等次条件满足。主体及年度范围须外部核实，不能列全可能配对时传空表。模型不裁定程序瑕疵的效力、复核期限和结果或工资金额。

在仓库根目录用已有依赖复现，第43条两项投影都引用整款，分别核对通知义务和申请复核的权利及前提。测试区分主体明确不符和改写后无法识别两种情况。整条覆盖另由生成核验确认。

```sh
python3 -B scripts/article_dedup_index.py --lookup cn_02_026
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_026 --articles 38 39 40 41 43 59
lake env lean CnLaw/Semantics/Constitutional/JudgeSelection/Appraisal.lean
```
