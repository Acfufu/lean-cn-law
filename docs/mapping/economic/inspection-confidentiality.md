---

## 商检人员涉嫌泄露商业秘密，收到检举后谁应保密？

模块 `CnLaw.Semantics.Economic.ImportExportInspection.Confidentiality`，命名空间 `CnLaw.Semantics.Economic.ImportExportInspection.Confidentiality`。

[《中华人民共和国进出口商品检验法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_c7eb1ede24c3424795bbcf3c7e6bb60a.html)（cn_05_008）第10、31、35条采用2021年4月29日[第五次修正](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html)并于当日施行的文本。第39条所列1989年8月1日是原法施行日。

某商检机构及时收集检验信息并向有关方面及时提供。一家企业检举工作人员泄露其商业秘密。机关收到检举并已依法按分工及时查处，却没有为检举人保密。即使泄露仍待查，机关的保密义务已有履行缺口。若后来查实该工作人员违反本法泄露所知悉的商业秘密，应依法给予行政处分。违法所得经核定为一分时，应没收这一分。犯罪是否成立仍需另行判断。

| 条款 | 规则、输入和输出 | 定理 |
| --- | --- | --- |
| 第10条第1款 | 国家商检部门和商检机构均适用。分别输入及时收集、及时提供、对象属于有关方面，三者齐备才确认本款要求均已履行。本模型把“及时”用于收集和提供，具体时限依个案核实。 | `performance_status`、`performance_iff`、`information_edges` |
| 第10条第2款 | 两类机关工作人员履行进出口商品检验职责时，对知悉的商业秘密负有保密义务。义务成立无需先发生泄露。 | `secrecy_status`、`secrecy_iff` |
| 第31条第1句 | 任何单位或个人都可控告、检举。按所指事项审查，两类机关或其工作人员被指违法、违纪任一即可。无需先证明本人受损。 | `reporting_status`、`reporting_iff`、`report_edges` |
| 第31条第2句 | 输入机关是否收到本条所指控告或检举。任一收到，分别查是否依法按照职责分工及时查处、是否为提出人保密。输出肯定表示该项未履行。已收悉但保密情况待查时，保密缺口待定。 | `receipt_gaps`、`pending_gaps`、`independent_protection` |
| 第35条分号前 | 就同一人、同一信息核对工作人员身份、商业秘密、知悉、泄露及违反本法。第10条履职情境用于核对保密义务，未另加为第35条要件。 | `discipline_status`、`discipline_iff`、`duty_and_liability`、`reported_but_unverified` |
| 第35条分号前的没收 | 违法泄密成立后，确认零所得不触发没收，所得存在性待查则没收待定，确定有所得但金额未知则应没收而暂不报数。正额按已核定的分值全部输出。 | `confiscation_iff`、`amount_iff`、`assessed_status`、`pending_proceeds`、`zero_and_one` |
| 第35条分号后 | 对同一违法泄密行为另核是否构成犯罪，所得多少不决定刑责。 | `prosecution_iff`、`prosecution_pending` |

第10条两款分别判断。任一必要条件被否定，该款结论即为否定。没有否定项但仍有待核项，结论待核。例如，身份、商业秘密和知悉均已确认时，履职情境待核，保密义务是否适用也待核。第31条中，对象在列、是否指控违法待核且明确未指控违纪时，权利范围待核。若已指控违纪，即使是否指控违法仍待核，也属于本句范围。

第35条以有违法所得为没收条件。待查、有所得但未计量、已核定分值描述证据状态，零分仅用于确认无所得。未决事实按三态处理。商业秘密、违法及犯罪定性、违法所得归属与计量均须外部核定。未输出金额也可能是没收依据未定。模型不决定处分种类、刑罚、非货币所得折价或其他救济。

用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_008 --articles 10 31 35` 对照固定原文及六条规范记录，再以 `lake env lean CnLaw/Semantics/Economic/ImportExportInspection/Confidentiality.lean` 复核证明。
