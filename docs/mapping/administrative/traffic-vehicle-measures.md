## 扣车后何时应退还，哪些处罚可以当场决定？

模块 `CnLaw.Semantics.Administrative.RoadTraffic.VehicleMeasures`，命名空间 `CnLaw.Semantics.RoadTraffic.VehicleMeasures`。

[《中华人民共和国道路交通安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html)（`cn_04_044`）第三次修正由[主席令第81号](https://yjglj.beijing.gov.cn/art/2021/4/29/art_9858_27506.html)于2021-04-29公布，当日施行。2026-12-19核对，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/道路交通安全法` 一致。检索2026-08-28以后的修法信息，[北京市人大常委会2026-11-17报道](https://www.bjrd.gov.cn/xwzx/fzlt/202611/t20261117_4948735.html)记载草案初审后征求意见，未检出新版通过公告。

| 条款 | 核验条件与边界 | 定理 |
| --- | --- | --- |
| 95(1) | 机动车上路，缺牌或其余标志、随车证件缺失事由任一成立，公安机关交通管理部门应扣车并通知。其余事由合并核定。实际依本条扣车后，提供相应牌证、标志或补办手续即可触发及时退还义务。 | `traffic_hold_notice_test`, `traffic_return_95_test` |
| 96(4) | 实际依本条扣车后，提供相应合法证明或补办相应手续即可。对照两案均未补办，若一案材料齐备、另一案待核，前者应及时退还，后者待核。 | `traffic_return_96_test`, `traffic_distinct_release_evidence` |
| 97(1) | 非法安装警报器或标志灯具，任一成立即触发公安机关交通管理部门强制拆除、收缴并处罚款。以上、以下均含本数，金额为200至2000元。 | `traffic_equipment_measures`, `traffic_equipment_fine_bounds` |
| 98(1) | 所有人或管理人未按规定投保机动车第三者责任强制保险，公安机关交通管理部门扣车。复查时已依规投保，原扣车依据不再支持继续扣留。原未投保已确定而补投不明，继续扣留依据待核。 | `traffic_insurance_subject`, `traffic_insurance_recheck` |
| 100(1)–(2) | 驾驶拼装或已达报废标准的机动车上路，公安机关交通管理部门应收缴并强制报废。对该次驾驶人并处罚款和吊销驾驶证。身份待核不改变车辆判断。 | `traffic_scrapping_ground`, `traffic_driver_link` |
| 107(1) | 只查交通警察对道路交通违法行为人单处罚款的情形。200元以下含本数，可当场决定并出具决定书。19999、20000、20001分依次符合、符合、超限。零值或缺值待核。 | `traffic_spot_amount_domain`, `traffic_spot_scope`, `traffic_spot_missing`, `traffic_spot_positive` |
| 97(1) / 107(1) | 两项金额条件仅在20000分相交。能否单处罚款须另核，不能由交点推定。 | `traffic_equipment_spot_intersection` |

每次只查一个依据。否定仅表示该条件不成立。扣车依据不符或未明时，退车判断待核。主体不符或未明时，投保扣车、驾驶人处罚和当场决定各自待核。模型不判断其他扣留依据、实际执行、保险罚款、出售车辆、警告或决定书内容。

单处罚款是程序核验的场景约定。参照[《道路交通安全违法行为处理程序规定》第43条](https://www.gov.cn/gbgl/55a6e5a654ef414fa29fc5042dc3dd2a/files/5de4ee8170ae41958b5ae75f27734948.pdf#page=46)，吊销驾驶证应适用一般程序。因此第100条即使拟罚200元，也不能只看金额。模型独立核算金额，对并处情形返回未决，未实现一般程序判断。
