## 老年人乘车游园，哪些服务缺失应当责令改正？

模块 `CnLaw.Semantics.Social.ElderFamily.TravelBenefits`，命名空间 `CnLaw.Semantics.Social.ElderFamily.TravelBenefits`。

[《中华人民共和国老年人权益保障法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html)（`cn_06_012`）按[第三次修正决定的施行条款](https://wb.flk.npc.gov.cn/flfg/PDF/19c9edd3922e4e34af9cddb3c492e398.pdf#page=1)自 2018-12-29 施行的版本核对，见[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)。第85条保留的 2013-07-01 是此前施行日。

一位刚满六十周岁的公民乘火车到公园。铁路客运未提供照顾，是否已给优待还在核实。公园收了优惠票价，已确认符合优惠开放要求。第58条第2款要求两项兼备，因此客运一项已有改正事由。第59条允许两种开放方式择一，不能仅凭收了票款要求公园改正。

| 出处 | 判定方法 | 定理 |
| --- | --- | --- |
| 第58条第1款 | 与日常生活密切相关的服务行业受倡导提供优先、优惠服务。单查倡导落实差距，即使两项都缺，也不单凭此款责令改正。抽取所用“国家”是倡导主体标签。 | `daily_gap`、`advocacy_alone` |
| 第58条第2款 | 城市公共交通、公路、铁路、水路和航空客运均查优待与照顾。任一项确定缺失即可确认履行不足。 | `transport_gap` |
| 第59条第1款 | 十类列名场所及经确认属于“等场所”的其他场所，免费开放和优惠开放均缺才确认违反。未列名场所是否纳入待核时，两种方式都缺仍待核。 | `admission_gap`、`discount_suffices` |
| 第81条第1款，结合第2条 | 复用老年人定义，公民年满六十周岁即包含在内。任一适用义务已确认违反，有关主管部门应责令改正。身份确定不符或全部项目已排除违反则否定，其余待核。 | `correction_iff`、`correction_excluded`、`correction_pending`、`rail_refusal_threshold` |

同一人每项服务分别输入类别、是否适用及表中依次列出的两项履行事实。兼营须分列，缺证或冲突填待核。空表只表示所列项目中无事由。按适用规定认定服务是否合格，不设票价、折扣比例或户籍门槛，不推定其他优待义务、处罚或已作出命令。

复现时在仓库根目录运行 `lake env lean CnLaw/Semantics/Social/ElderFamily/TravelBenefits.lean`，查看文件末尾的年龄、兼有和择一情形。运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_012 --articles 58 59 81` 对照各款抽取与固定正文。
