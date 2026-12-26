---

## 国家勋章和国家荣誉称号的终身享有与撤销

[《中华人民共和国国家勋章和国家荣誉称号法》](https://hrss.qingdao.gov.cn/zcfg_47/flfggz_47/202206/t20220613_6133385.shtml)（`cn_02_041`）于 2015 年 12 月 27 日通过并公布，依第二十一条自 2016 年 1 月 1 日施行。
模块 `CnLaw.Semantics.Constitutional.StateHonors.Revocation`，命名空间 `CnLaw.Semantics.StateHonors`。

对同一在世获得者的同一项荣誉，分两步核对。各事实采用 `Organization.FactStatus`，待核与已否定分别处理。

| 条款 | 可核对的问题 | 定理 |
| --- | --- | --- |
| 第十八条 | 因犯罪被依法判处刑罚或有其他严重违法、违纪等行为，且继续享有将严重损害国家最高荣誉的声誉，才具备全国人大常委会决定撤销并公告的实体条件。 | `grounds_iff`、`grounds_negated_iff`、`harm_pending` |
| 第十三条 | 已依法撤销才适用终身享有的例外。撤销状态待核时，是否仍享有也待核。 | `enjoyment_cases`、`grounds_do_not_end_enjoyment` |

**边界复算**。已判刑但声誉要件被否定，条件不成立。未判刑但另一类行为及声誉要件均成立，条件成立。已判刑且声誉要件成立时，另一类行为待核不影响结论。此时若确认尚未撤销，仍享有该荣誉。

行为性质、声誉影响及依法撤销状态均须外部核定。模型不推算决定或公告的生效时点，不处理身后实物保管。

## 没有全国人大常委会决定，国家主席能否直接授予友谊勋章？

[《中华人民共和国国家勋章和国家荣誉称号法》第六至八条](https://www.nosta.gov.cn/pc/zh/gjkjjl/zcfg/39.shtml)（2015-12-27 公布，2016-01-01 施行）分别规定决定权限、常规颁授与直接授予。依第八条，国家主席进行国事活动时可以直接授予。下表按第三条第二款一并核对外国人身份与杰出贡献。满足这些条件仍由主席选择是否授予。

模块 `CnLaw.Semantics.Constitutional.StateHonors.ConferralRoutes`，命名空间 `CnLaw.Semantics.Constitutional.StateHonors.ConferralEvidence`。

[ConferralRoutes.lean](../../../CnLaw/Semantics/Constitutional/StateHonors/ConferralRoutes.lean) 复用 `EstablishmentAndConferral` 的机关、行为、直接通道和常规履行判据。逐条投影绑定公布版，每条均为第 1 款。

| 条款及投影 | 核对内容 | 定理 |
| --- | --- | --- |
| 第六条 `officeProjection` | 常规授予决定权归全国人大常委会。逐份核对机关、是否已决定、是否为同一人和同一项荣誉。 | `decision_match_iff` |
| 第七条 `performanceProjection` | 国家主席实际依据匹配的决定颁授勋章或奖章并签发证书。抽取中的“获得者”对应原文全称。授予与签发缺一不可，签发包含签署和颁发。 | `regular_completion_iff` |
| 第八条 `directProjection` | 国家主席进行国事活动既是前提也是时点。限友谊勋章，外国政要、国际友人和另经核实的“等人士”任一成立即可满足对象类别。 | `direct_permission_iff`、`contribution_pending`、`separate_routes` |

**复算**　在仓库运行 `lake env lean CnLaw/Semantics/Constitutional/StateHonors/ConferralRoutes.lean`，文末示例由内核判定。设一名外国政要已核实系外国人，杰出贡献成立。主席在国事活动中拟授友谊勋章，确认没有常委会决定时，常规履行不成立，直接许可成立。仅将贡献改为待核，许可待核。再改为共和国勋章，许可即被排除。反过来，常规路径即便机关待核，确认未签发证书也足以排除履行完备。

未提交决定不能推出没有决定。判断只针对所核证据，议案、表决效力、贡献评价、“等人士”归类及直接授予时证书要求均不在此裁断。第三条第二款只作解释依据。
