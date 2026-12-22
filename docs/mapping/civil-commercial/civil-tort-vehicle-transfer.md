## 机动车转让后发生交通事故，谁承担赔偿责任？

甲把车转让并交付给乙，乙又转让并交付给丙，两次都没办转让登记。后来这辆车发生事故造成损害，属于该车一方责任。受害人向丙请求赔偿，哪些事实需要查清？如果车辆在两次转让时都已达到报废标准，受害人能否请求甲、乙、丙承担连带责任？

模块 `CnLaw.Semantics.CivilCommercial.Tort.VehicleTransfer` · 命名空间 `CnLaw.Semantics.CivilCommercial.Tort.VehicleTransfer`。
[Lean 模型](../../../CnLaw/Semantics/CivilCommercial/Tort/VehicleTransfer.lean) · [民法典覆盖登记](../../../data/semantic_coverage/civil-tort-vehicle-transfer.json) · [English](../../en/mapping/civil-commercial/civil-tort-vehicle-transfer.md)

### 先分清一笔转让的责任与多次转让中的诉请

| 依据 | 核对的问题 | 证明 |
| --- | --- | --- |
| 民法典第1210条 | 买卖等转让和交付都已完成，尚未登记，事故致损且属该车一方责任时，受让人承担赔偿责任。单有签约记录，交付仍待查时，不能直接确认这一结论。 | `transferee_iff`, `transferee_negated_iff` |
| 民法典第1214条 | 转让时是拼装车或已达报废标准的机动车，发生交通事故造成损害，转让人和受让人承担连带责任。本条未重复列出第1210条的交付、未登记及该车一方责任条件。 | `joint_iff`, `joint_negated_iff`, `joint_independent`, `registration_boundary` |
| 侵权责任编解释（一）第20条 | 在上述第1214条情形中，转让人或受让人主张自己不知道且不应当知道该车状况，并据此请求免责，法院不予支持。核对的是抗辩内容。仅提出“不知道”时，不能反推免责成立。 | `reject_iff`, `reject_negated_iff`, `plea_boundary` |
| 道路交通事故损害赔偿解释第2条 | 多次转让未登记、事故致损且属该车一方责任时，核对请求赔偿的对象是否为最后一次转让并交付的受让人。 | `last_iff`, `last_negated_iff` |
| 同解释第4条 | 多次转让且事故致损时，核对是否为拼装车、已达报废标准或其他依法禁行的机动车，是否请求全部转让人和受让人承担连带责任。其他禁行事由的范围只用于本条。 | `all_joint_iff`, `all_joint_negated_iff`, `other_prohibition` |
| 同解释第2条与第4条对照 | 分别改变请求内容和对象。已办理登记或已排除该车一方责任时，第2条的路径不成立，第4条仍按自己的条件核对。 | `requests_independent`, `target_boundary`, `registered_or_no_side` |

### 对照两类请求

沿用开头的事实，分别假设当事人请求丙赔偿和请求甲、乙、丙承担连带责任。每行单独核对两项请求，表中“否”仅表示该项条文条件不满足。

| 车辆与请求对象 | 第2条请求丙赔偿 | 第4条请求全部当事人承担连带责任 |
| --- | --- | --- |
| 已排除拼装、达到报废标准及其他依法禁行情形 | 是 | 否 |
| 已排除拼装及达到报废标准，其他禁行依据待核 | 是 | 待核 |
| 两次转让时均已达报废标准 | 是 | 是 |
| 同上，但最后一次是否已交付给丙待核，多次转让及请求覆盖的人员仍确定 | 待核 | 是 |
| 两次均已达报废标准，确认已交付给丙，但连带请求只列乙、丙 | 是 | 否 |

两项均满足时，模型不决定请求竞合、内部追偿或赔偿金额，不能据此重复受偿。

每条规则分别证明成立与不成立的充要条件，其余情形待核。必要条件中有一项确定欠缺即可排除该路径。几项车辆类别中有一项确认即可满足类别条件。转让效力、交付顺序、车辆技术状态、禁行依据、事故致损和责任归属由外部认定。车辆状态在不同转让之间发生变化时，须另行查明各次转让及其法律效果。

### 法源与时间范围

- [《中华人民共和国民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)于2020年5月28日通过，2021年1月1日施行。[侵权责任编第1210、1214条](../../../corpus/civil_code_tort.md#L145-L153)
- [最高人民法院道路交通事故损害赔偿解释](https://www.court.gov.cn/zixun/xiangqing/282621.html)按法释〔2020〕17号修改，版本日为2020年12月23日，2021年1月1日施行。[第2、4条](../../../corpus/traffic_accident_interp1.md#L23-L27)
- [最高人民法院侵权责任编解释（一）](https://www.court.gov.cn/fabu/xiangqing/443891.html)于2023年12月18日通过，2024年9月27日施行（法释〔2024〕12号）。[第20条](../../../corpus/civil_code_tort_interp1.md#L75)

使用前须按两份解释各自的第26条判断案件的时间适用范围。模型不处理再审中的版本选择。
