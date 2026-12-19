## 谁能决定戒严措施，执勤人员何时可以采取强制措施

模块 `CnLaw.Semantics.Constitutional.MartialLaw.Measures`，命名空间 `CnLaw.Semantics.Constitutional.MartialLaw.Measures`。

[《中华人民共和国戒严法》](https://www.cznd.gov.cn/html/cznd/2008/KCDLKPAB_0902/7334.html)（`cn_02_028`）于 1996-03-01 通过、公布并施行。所引文字逐字核对常州市新北区政府全文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/戒严法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)仅列 1996 年通过。检索 2026-08-28 以后的决定，未发现修改或废止。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)不涉及本法。

| 条款 | 条件与边界 | 证明 |
| --- | --- | --- |
| 8 | 必要时由国务院向中央军事委员会提出，由后者决定派出人民解放军协助。提请不能代替决定，决定也不能证明人员已执行任务。 | `martial_dispatch_iff` |
| 13 | 戒严期间，实施机关可在戒严地区禁止或限制集会等聚众活动。罢工、罢市、罢课及反对戒严的活动列为可禁止对象。新闻、通讯、邮政、电信和出境入境列为管制对象。各项可重叠。 | `martial_measures_split` |
| 14 | 同一时空和主体条件下可决定交通管制。检查证件、车辆或物品还要核实已实行交通管制且人员进出该区域。 | `martial_traffic_and_curfew` |
| 15 | 实施机关可在戒严期间决定在戒严地区宵禁。宵禁期间在该宵禁区街道或其他公共场所通行，须同时持有本人身份证件与实施机关制发的特别通行证。 | `martial_curfew_decision`、`martial_missing_papers_iff` |
| 16 | 戒严期间在戒严地区，实施机关或指挥机构均可特别管理武器、弹药、管制刀具、易燃易爆物品及列明的化学危险、放射性、剧毒物品。未归入明列类别时，第 4 项的“等”不自动授权，结果未定。 | `martial_goods_roles` |
| 21(1) | 人民警察、人民武装警察、人民解放军须实际执行戒严任务才具备本款身份。 | `martial_officer_iff` |
| 23 | 执勤人员依实施机关规定可扣留违反宵禁规定者。执勤身份已确认时，清晨宵禁一结束，此后任何时点均无本条依据。结束时点未核时，依规定或违反宵禁任一要件被否定则无依据，否则待查。 | `martial_hold_iff`、`martial_hold_negated_iff`、`martial_hold_expired`、`martial_hold_undetermined_iff`、`martial_hold_end`、`martial_hold_unknown`、`martial_passage_hold` |
| 26 | 执勤人员在戒严地区遇任一列明聚众情形且阻止无效，可根据有关规定使用警械强行制止或驱散。只核这一分句。其余要件齐备时，五项均否才排除该依据，无一成立但仍有待查项则未定。 | `martial_equipment_iff`、`martial_equipment_negated_iff`、`martial_equipment_undetermined_iff` |
| 28(1) | 戒严地区内须另有一项特别紧急情形且使用警械无法制止。第 6 项须核法律或行政法规依据。仅聚众扰乱交通、无特别紧急情形时，即使警械无法制止也不满足本款。暴力抢夺武器则无须另证聚众。其余要件齐备时，六项均否才排除该依据，仅生命安全受到暴力危害待查、其余五项均否时仍未定。 | `martial_weapons_iff`、`martial_weapons_negated_iff`、`martial_weapons_undetermined_iff`、`martial_force_separation` |

每次只核同一事件。同一事实未核或证据冲突记未定，其他已成立的备选事由仍可独立满足择一条件。主体不符或未核，不对其作权限结论。第 26、28 条各项按完整情形取证，不从警械无法制止推定已实际使用，也不评价第 28 条第 2 款的遵守情况。

第 23 条从所涉行为发生后核对继续扣留。按“直至清晨宵禁结束”将结束事件作为本条依据终止点，不预设钟点。其他违反宵禁规定的情形可独立输入。扣留不推出第 24 条拘留，也不要求扣至清晨。第 3、12、17、31 条沿用已有成果。
