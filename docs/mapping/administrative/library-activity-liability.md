## 馆方允许他人开展违法活动，能否据此责令关闭？

[《中华人民共和国公共图书馆法》](https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202012/t20201204_905426.html)（`cn_04_067`）第55条规定原法自2018-01-01施行。[修正决定](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)第十四项只改第51条，末段规定自公布之日起施行。本模块采用2018-10-26修正版。模块 `CnLaw.Semantics.Administrative.PublicLibrary.ActivityLiability`，命名空间 `CnLaw.Semantics.PublicLibrary.ActivityLiability`。

假设馆方允许其他组织在馆内举办活动，已查明违反法律法规，情节严重。若已排除危害国家安全和损害社会公共利益，第37条第2款禁令仍适用，第49条却没有给出关闭依据。若查明损害社会公共利益，文化主管部门应责令改正、没收违法所得，情节严重时可以责令停业整顿、关闭。严重性待核时，基础处理仍成立，加重措施待核。

| 条款 | 单一事件的判断 | 定理 |
| --- | --- | --- |
| 37(1)，联查50(1)(3)、50(3) | 同一次实际提供中，向公众提供违反有关法律、行政法规，或向未成年人提供不适宜内容，任一成立即触发改正和没收。未成年身份待核且仅靠第二途径时保留未定。 | `content_iff`、`public_route`、`minor_route`、`minor_pending`、`no_delivery` |
| 37(1)，联查50(1)(3)、50(3) | 未提供或两种情形均排除，才排除本项处理。违反义务与基础处理的判断一致，个人责任还要核实直接责任身份。本项不授权停业整顿、关闭。 | `content_review` |
| 37(2) | 按下列地点读法，馆方自行从事或允许其他组织、个人在馆内从事，且活动属于三类中的任一类，即违反禁令。只有两条行为路径均排除或三类活动均排除，才否定违反禁令。 | `ban_conditions` |
| 37(2) | 单纯允许他人在馆外活动不命中。馆方自行在馆外从事时，`thirdPartyOnly` 只限制他人活动地点，`both` 同时限制馆方。两条沿用同一读法，结果可不同。 | `outside_others`、`outside_readings` |
| 49，联查37(2) | 第49条基础处理成立必命中禁令，反向不成立。第三方在场不能证明馆方允许。 | `base_iff`、`base_implies_breach`、`other_only`、`permission_pending` |
| 49 | 只有两条行为路径均排除，或两类明列危害均排除，才否定基础处理。其他违法已经查明，不能替代对明列危害的核查。 | `base_negated_iff`、`security_cases` |
| 49 | 基础处理成立且情节严重，才可裁量停业整顿、关闭。任一条件被排除即无此权限，其余情形待核。直接负责的主管人员和其他直接责任人员另查，不以情节严重为必要条件。只有基础处理条件或直接责任身份被排除，才否定本条个人责任入口。 | `discretion_iff`、`unavailable_iff`、`serious_inside`、`seriousness_pending`、`direct_iff`、`direct_negated_iff` |

假定馆方未自行从事，已允许他人在馆内开展活动，其他违法、情节严重和个人直接责任身份均确认，损害社会公共利益已排除。两种地点读法下均违反第37条第2款。只把危害国家安全依次设为确认、待核、排除，基础处理和个人责任入口随之同向变化。第49条下的停业整顿、关闭依次为可以裁量、待核、不能据此采取。

用 `lake env lean CnLaw/Semantics/Administrative/PublicLibrary/ActivityLiability.lean` 复核。在该命名空间用 `security_cases .both .undetermined` 重放待核情形。另可核对 `other_only .both .established .negated`，再对照 `seriousness_pending .both .negated`。后例已确认损害公共利益，严重性待核。再看 `serious_inside .both .negated .undetermined`，馆方允许他人在馆内开展危害国家安全的活动，情节严重。此时即使个人直接责任待核，文化主管部门也可裁量是否责令停业整顿、关闭。

`content.expected` 只查馆方提供，第50条还包括工作人员。模型复用 [ReaderRights](library-reader-rights.md) 第50条第1、3款模型绑定的法源。`venue.expected` 按同一活动核实。不得把一场活动的严重性挪给另一场。各路径独立，否定只排除该依据。外部认定内容适宜性、违法性、危害、情节和直接责任。模型不计算违法所得，不决定实际处罚、责任形式、竞合及救济，未排除第50条第1款第5项或其他依据。
