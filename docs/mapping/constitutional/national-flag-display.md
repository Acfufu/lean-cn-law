## 可以下半旗，就可以给逝者覆盖国旗吗？

[《中华人民共和国国旗法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_5e1206b52a484dfdba6ea8b76d75a7f0.html)（全国目录 `cn_02_018`）于 2020-10-17 第二次修正，[第 59 号主席令](https://www.court.gov.cn/xinshidai/xiangqing/263741.html)载明修改决定自 2021-01-01 施行。模型所引原文与固定镜像 `lexifina/china-law@8cfb75cf/法律/国旗法` 一致。第 5 条第 2 项的全国政协另起一行，全国目录骨架把第 3、4 项标作 `2.3`、`2.4`。[模型](../../../CnLaw/Semantics/Constitutional/NationalFlag/Display.lean)按该骨架定位，`2.3`、`2.4` 分别对应官方正文连续列举的第 3、4 项。

逝者仅符合对世界和平作出杰出贡献这一项时，可进入下半旗报请程序。覆盖国旗还须查其他资格。下表的否定只表示所问条件不成立，未查明或相互矛盾的证据按未定输入。[登记的定理](../../../data/semantic_coverage/national-flag-display.json)位于 `CnLaw.Semantics.NationalFlag.Display`。
模块 `CnLaw.Semantics.Constitutional.NationalFlag.Display`，命名空间 `CnLaw.Semantics.NationalFlag.Display`。

| 条款 | 判断及边界 | 证明 |
| --- | --- | --- |
| 5 第 1–4 项 | 所列场所或机构所在地有每日升挂的基础义务。机场、港口、火车站和其他边境口岸须核出境入境属性。哨所独立成立。 | `daily_grounds`、`airport_or_post` |
| 15(1) | 逝世后按职务和杰出贡献分别查依据。同一人可同时符合两组。 | `mourning_grounds` |
| 15(2) | 国家公祭可独立成立。严重自然灾害、突发公共卫生事件及其他不幸事件均查该事件是否造成特别重大伤亡。只查可下半旗的事由。 | `memorial_or_casualties` |
| 15(3)–(4) | 依第 1 款第 3、4 项或第 2 款报请时，国务院有关部门或省、自治区、直辖市人民政府先报，国务院决定。国家成立的治丧机构或国务院决定日期和场所，不能以此替代报请决定。 | `approval_iff`、`schedule_without_approval` |
| 16(1) | 逝者符合第 15 条第 1 款第 1–3 项、烈士或国家另定资格之一，举行哀悼仪式时可覆盖其遗体、灵柩或骨灰盒。仅第 4 项贡献不足。 | `covering_iff`、`fourth_item` |
| 17(3) | 确认与其他旗帜同时升挂时，中心、较高、突出三者满足其一即符合本款。未确认同时升挂时不评价位置。 | `placement_iff` |
| 18(2) | 下调前和最终降下前均先升至杆顶。旗顶距杆顶须恰为杆长的 1/3。杆长 9 时，距离 2、3、4 中仅 3 符合。 | `sequence_iff`、`third_neighbors` |
| 18(2) | 同单位整数读数缺失、杆长为 0 或距离超过杆长时，比例未定。距离等于正杆长时比例不符。已知漏掉一次到顶，即使读数缺失也可否定完整程序。 | `invalid_measurement`、`missing_measurement` |
| 19(1) | 拟升挂或使用的国旗破损、污损、褪色、不合规格，或拟倒挂、倒插、以其他有损尊严方式使用，任一即触发禁令。 | `flag_ban_iff` |
| 20 | 国旗和图案均受限制。商标、授予专利权的外观设计、商业广告各自触发。私人丧事以外仍查其他不适宜情形。 | `use_ban_iff` |
| 20 / 16(1) | 假设仅作仪式覆盖且无其他不适宜情形。第 16 条许可条件齐备时，若又认定为私人丧事，两项判断并存，综合结果待核。 | `funeral_overlap` |
| 23 | 公共场合、故意、侮辱国旗及相应方式须同时核实，保留列举以外的方式。情节较轻分流到拘留，否则转查刑责。共同条件未成立或轻重未核时不作分流。单有褪色不能推出故意。 | `common_iff`、`route_split`、`faded_without_intent` |
| 23 | 较轻分支只查公安机关拟拘留日数的上限。“以下”含 15 日，14、15 日未超，16 日超出。机关不符、日数缺失或 0 日待核。正日数是方案校验约定。 | `detention_iff`、`detention_missing`、`detention_edges` |
| 15(4) | 治丧机构或国务院任一决定即可确定下半旗日期和场所。 | `schedule_status` |
| 17(3) | 同时升挂确认后核中心、较高或突出位置，否则不评价该款。 | `placement_status` |
| 16、20 | 覆盖许可与丧事禁令同时成立时待核，否则须有许可且排除禁用。 | `funeralCheck_status` |

第 5 条第 2 项中，中国共产党中央委员会沿用已登记的机构标识，仅用于识别名称。中国共产党中央纪律检查委员会尚无独立登记，模型保留原文并单独核查其所在地，不赋予组织标识。

第 5 条每日适用，第 6 条第 1 款另列工作日升挂的机构，例如地方各级人民政府。即使按国务院部门看待外交部，其所在地仍有第 5 条的每日依据。[学校专题](national-flag.md)已处理第 6 条学校日常义务、第 7 条节日、第 13 条天气及第 14 条学校仪式。本专题不登记这 4 条，也不判断法定升降时刻、下半旗地域、外事礼仪内容、回收或实际处罚。

**待复核的事实与适用范围**。报请与决定须针对同一事由。日期和场所由不同主体分开决定时，合并决定事实留待核定。私人丧事与哀悼仪式同时成立仅为假设检验，须先查活动性质及特别规定。例如[《烈士安葬办法》](https://www.mva.gov.cn/gongkai/zfxxgkpt/zhengce/guizhang/202212/P020221222719677076346.pdf)（2022-11-30 修订，2023-02-01 施行）第 4 条另规定烈士骨灰盒或灵柩应当覆盖国旗，另有党旗、军旗使用限制。该办法未纳入计算。未据此认定法律冲突或立法缺陷。

## 外事活动下半旗时，两面旗是否就够了？

假设外事活动和下半旗安排均已核定，中国国旗正在升挂。用 7 代表中国，同一时刻另一面国旗也记为 7，且清单已核全，则没有达到第 17 条第 4 款的两国门槛。换成另一国 8 就达到门槛。若另有国别不明的旗或清单尚未核全，已知的第二国仍有效。尚无第二国证据时，这两种缺口都会使门槛待定。国别代码只作同一性比较，外部须先统一编码。

| 条款和原文投影 | 从记录到结论 | 证明 |
| --- | --- | --- |
| 17(1)–(3) · art17p1NormProjection / art17p2NormProjection / art17p3NormProjection | 分别查显著位置、列队居前和同时升挂的位置选择。其他旗帜未必是另一国的国旗。 | — |
| 17(4) · art17p4NormProjection | 按不同国家计数。未达两国门槛时不评价本款。 | `secondCountry_iff`、`secondCountry_pending`、`secondCountry_negated` |
| 18(1) · art18p1Rec0Projection / art18p1Rec1Projection / art18p1Rec2Projection | 直立旗杆的徐徐升降、升起至顶、降下不落地仍须另核。 | — |
| 18(2) · art18p2NormProjection | 首次到顶、降至停留点、再次到顶、最终降下须依次发生。确认程序还须有正杆长，旗顶距杆顶恰为杆长的三分之一。 | `loggedSequence_iff`、`loggedSequence_complete` |
| 18(2) · art18p2NormProjection | 相邻动作逆序或有效读数偏离规定比例，均可排除程序符合。回顶早于停留时，即使距离缺测也可排除。仅凭缺测或同刻读数无法判断该步先后。 | `loggedSequence_negated`、`prematureReturn` |
| 17(4)、18(2) | 确认两款同时满足，须达到两国门槛，符合外交部规定或国际惯例，并确认操作符合程序。程序明确不符可独立否定。两项外事依据均明确不符，须在达到门槛时才据此否定。其余无法确认的情形保留待定。 | `diplomaticHalfStaff_iff`、`diplomaticHalfStaff_negated` |
| 17(4)、18(2) | 对任意记录，联合确认都须能还原四个时标、杆长和距离。第二次到顶的时标必须晚于第一次。 | `diplomaticHalfStaff_records`、`diplomaticHalfStaff_twoTops` |

例如四个时标为 1、2、3、4，杆长 12，旗顶距杆顶 4，且已确认符合国际惯例。两国情况下，`diplomaticHalfStaff_iff` 确认第 17 条第 4 款与第 18 条第 2 款同时满足。只将回顶记录改成 2 则待定，只将距离改成 5 则不符。若两次到顶都记为 1，停留记为 2，回顶早于停留，程序不符。此时若再去掉停留时标，先后待核。仅凭相同时标无法认定是同一动作。时标只比较先后，不设等待时长。缺失中间时点时不跨缺口推断顺序。结果不决定下半旗授权、礼仪内容、责任或救济。

[新增见证](../../../data/semantic_coverage/cn_02_018.json)将跨条定理只记在第 18 条。仓库根目录运行下列命令可复查叶模块和原文映射。第二步只作预检。

```sh
lake env lean CnLaw/Semantics/Constitutional/NationalFlag/Display.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_018 --articles 17 18 --file CnLaw/Semantics/Constitutional/NationalFlag/Display.lean
```
