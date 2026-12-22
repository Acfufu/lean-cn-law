## 地方政府与街道办事处可以依据谁的交办办理工作？

模块 `CnLaw.Semantics.Constitutional.LocalOrganization.AssignmentsAndCoordination`，命名空间 `CnLaw.Semantics.LocalOrganization.AssignmentsAndCoordination`。

[《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》](https://www.xinhuanet.com/politics/2022-03/12/c_1128462891.htm)（`cn_02_001`）于 2022-03-11 第六次修正，[2022-03-12 施行](https://www.court.gov.cn/zixun/xiangqing/350581.html)。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf)列此版。2026-12-19 检索 2026-08-28 以后的修改决定，未见本法新修订。[2026-11-06 修改十五部法律的决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html)未涉及本法。所引原文与固定镜像 `lexifina/china-law@8cfb75cf/法律/地方各级人民代表大会和地方各级人民政府组织法` 一致。

| 条款 | 核验条件与边界 | 证明 |
| --- | --- | --- |
| 73(1)(11) | 县级以上含县级。事项须属本条其他事项，交办方须为上级国家行政机关，还要确有交办。承办主体不符或未核时待定。 | `county_assignment_test`、`county_actor_unverified` |
| 76(1)(7) | 乡、民族乡、镇政府办理本条其他事项须核上级人民政府交办。分别考察县与镇，若只确认上级国家行政机关身份，其余条件成立，县的依据成立，镇的依据待核。 | `township_assignment_test`、`assignment_origin_contrast` |
| 80(1) | 县级以上地方政府拟共同建立区域协同发展工作机制，须核国家区域发展战略依据、地方实际需要、共同建立及跨行政区划。未核第二款的上级政府职责。 | `regional_mechanism_test` |
| 81 | 县级以上地方政府拟设指挥协调机制，要查事件重大性、应对需要和跨部门安排。同一县内可以满足这些条件，同时不满足第80条的跨区划条件。 | `emergency_mechanism_test`、`local_emergency_without_crossing` |
| 86 首分句 | 街道办事处在辖区内办理派出它的政府交办的工作。公共服务、公共管理、公共安全明列，其他工作须另核是否纳入。仅有交办不能替代派出关系。 | `street_assignment_test`、`street_assignment_actor`、`street_assignment_limits` |
| 88 | 乡、民族乡、镇政府和街道办事处根据实际情况建立居民列席有关会议的制度。核对实际情况依据、居民身份及会议关联。没有交办也可满足本条。 | `resident_attendance_test`、`street_attendance_without_assignment` |

每次核对一条职权或授权依据。先在外部核实机关、层级、隶属关系及事项分类。主体不符、身份缺证或记录矛盾时，主体输入留空，结果待定。主体符合后，必要条件有一项明确不成立即否定该路径，全部成立才肯定，其余待定。第86条工作类别未知时，不能用其他工作的归入证据替代分类。

模型不判断工作是否完成、机制是否必须或已经建立、街道执法权限或居民个人列席权。第73、76条只查末项，其他列举职权另核。[政府组成、决策与机构设置专题](https://github.com/lean-cn-law/lean-cn-law/pull/2854)处理第70、72、77、78、79、83、85条。
