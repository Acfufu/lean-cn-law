## 青藏高原污染跨区，谁应联合执法，谁能请求修复？

模块 `CnLaw.Semantics.Ecology.QinghaiTibetPlateau.Enforcement`，命名空间 `CnLaw.Semantics.QinghaiTibetPlateau.Enforcement`。

[《中华人民共和国青藏高原生态保护法》](https://www.mee.gov.cn/home/ztbd/2022/sthjpf/fgbzjd/202308/t20230818_1038871.shtml)（`cn_07_023`）于2023-04-26通过，依第63条自2023-09-01施行。[全国人大现行有效法律目录第26页](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=26)列为2023年通过。2026-08-15施行的[《中华人民共和国生态环境法典》](https://www.mee.gov.cn/ywgz/fgbz/fl/202603/t20260313_1146496.shtml)第882条援引本法，第1242条所列同时废止的法律不含本法。采用固定镜像 `lexifina/china-law@8cfb75cf` 的通过日版别，核对第48、49、59条全部五款。

一宗污染违法案件跨行政区域，未造成他人损害，但违反国家规定造成高原生态环境损害。即使案件不重大，县级政府也在联合执法主体范围内。个人可依法举报、控告。只具举报人身份，不能据此取得第59条第2款的修复请求权。法律规定的组织可以向侵权人提出请求。这个例子见 `cross_border_pollution`。

| 条款 | 核查内容 | 定理 |
| --- | --- | --- |
| 48.1 | 国务院有关部门或高原县级以上地方政府有关部门逐项查分工。监督检查、查处违法、依法公开信息、完善公众参与程序互不替代。 | `supervision_by_measure` |
| 48.2 | 对单位或个人，违法行为涉及污染环境或破坏生态任一种即可。举报和控告均不以本人受损为前提。 | `complaint_scope` |
| 49.1 | 增列高原县级以上地方政府本身。能力建设、科技化、信息化、建立协调机制不等候个案。把重大、跨区、敏感区读作三类并列的违法案件，任一类触发依法联合执法。 | `institutional_duties`、`joint_trigger`、`joint_excluded`、`county_government`、`department_rank`、`sensitive_area_controls` |
| 59.1 | 污染或破坏造成他人损害，侵权人承担侵权责任。即使举报对象已明确，仍须核对致害事实。 | `report_to_tort`、`remedies_by_measure` |
| 59.2 | 国家规定的机关或法律规定的组织须核违反国家规定及由此造成的高原生态环境损害。可请求侵权人修复、赔偿损失和相关费用。 | `report_without_restoration`、`cross_border_pollution` |

每次查本法地域内同一事项。违法性、主体及分工、案型、损害因果均由外部证据或有权机关确认。层级与县级比较，等于即纳入，未核记 `none`。证据不足或冲突记未定。跨区未核而敏感区已确认时，案型仍成立。否定只排除所问条款的这一项。模型不决定能否递交线索、牵头机关、责任数额、请求是否获支持或刑事移送。

在仓库根目录运行 `lake env lean CnLaw/Semantics/Ecology/QinghaiTibetPlateau/Enforcement.lean` 复核证明。用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_023 --articles 48 49 59` 对照原文与抽取字段。五款依次对应 `oversightProjection`、`complaintsProjection`、`enforcementProjection`、`privateHarmProjection`、`ecoClaimsProjection`。第49条案型在事项字段内，第59条两款各有独立前提。

模块末尾的例子固定重大这一特征，排除跨区和敏感区。违法性待核时，联合执法与举报对象范围都待核。确认违法后，联合执法义务成立。例中污染已造成他人损害，第59条第1款的责任成立。即使请求人是国家规定的机关，若已排除违反国家规定与生态环境损害之间的因果联系，第2款的修复请求条件仍不成立。
