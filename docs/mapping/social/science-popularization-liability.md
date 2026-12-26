## 科普工作中玩忽职守，能否据另一次行为造成的损失认定民事责任？

[《中华人民共和国科学技术普及法》（主席令第四十三号）](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202412/t20241226_192778.html)于 2024-12-25 修订公布，依第60条当日施行。核对同版固定语料第58、59条各第1款。

`cn_06_017` · 模块 `CnLaw.Semantics.Social.SciencePopularization.Liability` · 命名空间 `CnLaw.Semantics.SciencePopularization.Liability`

假设同一公职人员两次违反本法。第一次在科普工作中玩忽职守，没有造成两类损害。第二次造成财产损失，但三类失职均已排除。分别查处分和民事责任，各有一次行为满足条件。合查没有一次行为同时满足两项条件。只把第一次的财产损失因果关系改成待核，合查就转为待核。若确认该次行为也造成财产损失，合查才成立。

| 条款 | `review` 逐次核对的事实和后果 | 定理 |
| --- | --- | --- |
| 第58条第1款 | 行为时为公职人员，在科普工作中滥用职权、玩忽职守、徇私舞弊任一成立，即依法给予处分。公职人员是受处分者。 | `discipline_status` |
| 第59条第1款第一分句 | 违反本法并造成人身损害或财产损失，依法承担民事责任。 | `civil_status` |
| 同款第二分句 | 违反本法且构成违反治安管理行为，依法给予治安管理处罚。 | `public_order_status` |
| 同款第三分句 | 违反本法且构成犯罪，依法追究刑事责任。 | `criminal_status` |
| 第58、59条合查 | `sameIncident` 查至少一项。只要一行全部成立即命中，逐行都有一项明确否定则无共同依据，其余待核。 | `common_witness`、`excluded_in_each`、`pending_witness`、`discipline_and_civil`、`no_splicing` |

第59条三种责任共用款首的违反本法条件，后两个分句不承接民事损害要件。身份、工作关联、行为性质、违反本法、损害因果和外部构成均另核，缺证或冲突留待核实。合取有一项否定即否定，析取有一项成立即成立。空记录只表示表内无见证。模型不判断赔偿额、处分机关、处罚竞合或是否实际并处。

在仓库根目录运行下列命令可复验模块内的两组例证和逐款引文预检。正式整条结论以 NormVerify 为准。

```sh
lake env lean CnLaw/Semantics/Social/SciencePopularization/Liability.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_06_017 --articles 58 59 --file CnLaw/Semantics/Social/SciencePopularization/Liability.lean
```
