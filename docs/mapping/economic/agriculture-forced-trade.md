---

## 农业法：村委会强迫农民按指定渠道销售，损害未查清时能否要求停止侵害？

模块 `CnLaw.Semantics.Economic.Agriculture.ForcedTrade`，命名空间 `CnLaw.Semantics.Economic.Agriculture.ForcedTrade`。

[《中华人民共和国农业法》第72条、第90条](https://nyt.hubei.gov.cn/bmdt/ztzl/wqzt/qwpf/201910/t20191029_118244.shtml)按[2012-12-28 修改决定](https://jjjcz.mee.gov.cn/djfg/gjflfg/fl/201212/t20121201_444469.html)自 2013-01-01 施行的版本核对。[2026-08-28 修订本第115条](https://fgs.moa.gov.cn/flfg/202608/t20260831_6487167.htm)规定新版自 2027-01-01 施行。调用者先选定版本。本专题不处理跨期行为。

假设农业产业化经营中，村委会强迫农民按指定渠道销售农产品。项目干涉待核，另已查明同一行为侵害该农民的其他合法权益。即使损害因果待核，停止侵害和恢复原状均成立，一般赔偿待核。若改为自愿销售，且无其他干预或违反本法情形，仅指定渠道不能触发这条责任路径。

| 固定语料与投影 | 输入和输出 | 定理 |
|---|---|---|
| 第72条第1款 i_143，art72Projection | 各级政府、农村集体经济组织、村委会任一归责，过程属于结构调整、产业化经营、土地承包经营权流转等，受害方属农民范围。土地承包经营权受侵、干涉自主项目、强迫购买指定生产资料、强迫按指定渠道销售各自判断。 | `art72_all_branches`、`art72_channel_independence` |
| 第90条第1款 i_173，art90p1Projection | 上述任一路径或另有违反本法情形，且同一行为侵害农民或农业生产经营组织权益。土地承包经营权受侵可直接复用。停止、恢复并列，赔偿另核造成损失或损害。 | `art90_general_routes`、`art90_land_suffices`、`art90_channel_relief` |
| 第90条第2款 i_174，art90p2Projection | 另核国家工作人员个人侵权，利用职务便利或以其他名义均可。赔偿损失依据与所在单位或上级主管机关给予行政处分并列。 | `art90_worker_routes` |

第72条的主体和过程约束全部四项。抽取事项保留过程，省去三处“不得”。解码先核对过程，再按禁止类型逐处还原。第90条两款分别核对前提并还原“应当”。第1款抽取的主体是对行为人的概括，第2款明确要求国家工作人员身份。

强迫和指定已证实，权益受侵仍待核时，停止和恢复也待核。若权益受侵成立、已排除因果损害，停止和恢复仍成立，第1款赔偿不成立。本模型判断法定义务，未判断具体请求程序。

沿用 FarmerBurdens 第98条农民范围（含国有农场等实行承包经营的职工）。组织自身仅进入第90条受害方范围。第90条第2款按独立分句读取，个人赔偿输出仅标识法条依据，不能推出存在可支付损失或与第1款重复计赔。具体归责、开放过程、有效权益、损害与因果、赔偿额及处分种类均需外部判断。未定保留待核，合取有明确否定即否，析取有成立即成立。

复现时在仓库根目录执行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_015 --articles 72 90` 和 `lake env lean CnLaw/Semantics/Economic/Agriculture/ForcedTrade.lean`。在 `CnLaw.Semantics.Economic.Agriculture.ForcedTrade` 中依次以成立、待核、成立、待核调用 `channelCase`，用 `assess` 查询 `.sale`、`.cessation`、`.restoration`、`.damages`，依次为成立、成立、成立、待核。
