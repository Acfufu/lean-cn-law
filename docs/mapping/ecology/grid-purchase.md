## 电网少收一单位上网电量，就要赔偿吗？

[《中华人民共和国循环经济促进法》第32、55、58条](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673624.shtml)自2009-01-01施行，本专题采用[2018-10-26修正决定第十一项及末段](https://www.guide.gov.cn/zwgk/fdzdgknr/flfg/gjfg/content_595519)对应的合并文本。[《生态环境法典》第1242条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_e81fe47c6817477da98d33f96fdd11a3.html)自2026-08-15施行，所列废止法律不含本法。[2026-08-28现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列有该修正本。本题限于固定版 cn_07_015。

假设余热发电企业与电网企业已签并网协议，电网也提供上网服务。同一项目、同一期间上网100单位，电网收购99单位。第32条第2款的全额要求尚未满足。若其他条件均成立，只有拒购待核，第55条的责令和赔偿均待核。若同时明确排除该行为造成企业损失，责令仍待核，赔偿条件已排除。若查实违法拒购，国家电力监管机构应责令限期改正。赔偿还须查明该行为造成企业损失，不以已经下令或改正期届满为前提。

模块 `CnLaw.Semantics.Ecology.WasteRecovery.GridPurchase`，命名空间 `CnLaw.Semantics.Ecology.WasteRecovery.GridPurchase`。三值分别表示已证实、已否定和未核定。

| 条款与投影 | 核对范围 | 定理 |
| --- | --- | --- |
| 32.1 recoveryProjection | 企业采用的回收技术、工艺和设备整体先进或适用，并综合利用生产产生的余热、余压等。 | `recovery_iff` |
| 32.2 第一句 constructionProjection | 对本句所列并网项目，依法律和国务院规定核许可取得或备案报送。仅有备案在许可必需时不够。只有适用规范允许任选时才按二选一判断。路径待查时，许可与备案的核对结果一致才采用。 | `prescribed_routes`、`either_excluded`、`unresolved_consensus`、`filing_alone` |
| 32.2 第二句 gridProjection | 按国家规定核电网与综合利用资源发电企业的身份、签约、服务及全额收购。全收不能补足服务缺失。 | `shortage_iff`、`grid_status`、`performance_iff`、`excess_unresolved`、`full_without_service` |
| 32.2 与 55.1 remedyProjection | 已有差额，分别改变拒购证据或违反本法的依据。跨条见证只登记第55条。 | `one_unit_short`、`shortfall_not_decisive` |
| 55.1 remedyProjection | 逐项核企业发电、来源、拒购、违法及致损。其他燃料另核是否属于本条低热值燃料范围，致损未明不影响已成立的责令。 | `remedies_iff`、`correction_excluded`、`compensation_excluded`、`named_sources`、`other_fuel`、`loss_separation` |

用同一精确最小计量单位输入自然数，分母相异先通分。全额收购的基准是上网量，厂内自用量不计入。零对零仅表示账面相等。收购量超出该批上网量或数字缺失时，数量履行待核。先读 `duty` 再读 `allMetInScope`，后者为范围与履行的合取。建设手续不充当电网义务的推定前提。第55条单查行为时证据，结算后来补齐也不能单凭账面排除曾经拒购。事实冲突须复核。

项目归属、国家规定、拒购定性、损失因果均由外部证据确定。本题不确定第46条第3款上网电价、赔偿数额或改正期限。复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_015 --articles 32 55`，对照 i_69、i_70 两句和 i_110，再用 `lake env lean CnLaw/Semantics/Ecology/WasteRecovery/GridPurchase.lean` 核定理。例中差额见 `one_unit_short 99`。
