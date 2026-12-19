## 农产品包装完成后，还要查哪些信息和凭证？

模块 `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabeling`，命名空间 `CnLaw.Semantics.AgriProductQuality.OriginLabeling`。

[《中华人民共和国农产品质量安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html)（全国目录 `cn_05_038`）于 2022-09-02 修订，自 2023-01-01 施行。所引分句逐字核对市场监管总局全文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/农产品质量安全法` 一致。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明本次修订，后续检索未见修改本法的决定。

| 条款 | 如何核对同一批产品 | 证明 |
| --- | --- | --- |
| 33(2) | 冷链生产经营者须执行适用的检验检测检疫要求。产品、包装、运输工具、作业环境均已核实履行，其他适用要求仍不明时，整体未定。 | `cold_chain_checks_iff`、`cold_chain_open_tail` |
| 35(2) | 逐类核对储运容器、工具、设备是否安全且无害。与有毒有害物质同储或同运，即使器具合格也触及禁止，无须先证明污染。 | `produce_handling_iff`、`produce_mixing_ban` |
| 38(1) | 生产企业、农民专业合作社、收购单位或个人销售时，先核是否按规定须包装或附标，再查销售前是否已完成适用的包装或附标。主体或适用范围未确认时不作放行判断。 | `produce_presale_iff`、`produce_presale_unresolved` |
| 38(1) | 分别查品名、产地、生产者、生产日期、保质期、产品质量等级。包装完成仍可能缺产地。使用添加剂而未按规定标明名称，单独构成漏标。 | `produce_label_details`、`produce_additive_omission`、`produce_packed_missing_origin` |
| 40(1) | 双方分别核实身份。哪一方身份未获确认，该方结果就未定。身份确认后，卖方看是否落实责任且产品达标，平台看是否依法加强管理。平台未管理不改变卖方结果。 | `online_produce_both_iff`、`online_produce_separation`、`online_produce_seller_result`、`online_produce_platform_result` |
| 42(1) | 生产经营者身份未获确认时，申请资格未定。身份确认后，能否申请使用质量标志取决于是否符合国家规定的有关优质农产品标准。冒用单独核查，未达标也可能冒用。 | `produce_mark_eligible_misuse`、`produce_mark_application_result`、`produce_mark_misuse_result` |
| 43(1) | 农业转基因生物属性成立且未依规标识，才确认这项遗漏。 | `produce_bio_omission_iff` |
| 44(1) | 依法须检疫的动植物及其产品，应附检疫标志和检疫证明。缺任一件即有遗漏。转基因标识不能补缺。已有检疫标志但证明未核时，遗漏未定。 | `produce_quarantine_omission_iff`、`produce_special_labels_independent`、`produce_special_labels_pending` |

第 38 条的“按照规定”需要外部核定适用产品和相应形式。售后补标不计入售前完成。六项只查是否齐备，具体品种能否省略某项、“等”涵盖的其他内容另核。未核实或相互矛盾的同一事实记未定。已知有一项欠缺时，其他项未核也不能使该组齐备。各项判断均不决定整批可售性或处罚。

第 21、37、39 条已有[产地与安全控制专题](agri-product-safety-controls.md)，本次不重复登记。第 39 条第 2 款的收取、保存针对收购单位或个人，第 3 款要求批发市场建立健全查验等制度。第 40 条对平台规定管理义务，具体审核、报告程序须另查适用规范。为区分普通标识、质量标志和专门附件，纳入第 42–44 条。未据此认定法律缺陷或解释分歧。
