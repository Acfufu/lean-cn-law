## 节能监管、地方标准与用能限制

模块 `CnLaw.Semantics.Ecology.EnergyStandards.SupervisionAndLimits`，命名空间 `CnLaw.Semantics.EnergyStandards`。

[《中华人民共和国节约能源法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_0cfc85aa82984eb2b10a5c8b63368bf0.html)（`cn_07_011`）按[第二次修正决定](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)自公布日 2018-10-26 施行。2026-12-19 核对市场监管总局网页，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/节约能源法` 一致。[有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列至 2018 年修正。检索 2026-08-28 后的修改决定，未发现新版通过或废止。[2026-11-06 修改十五部法律的决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html)未涉及本法。

条款以“条.款”标注。各行只核所列问题。事实不明或证据冲突记待核，某项禁令未命中不表示取得许可。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 10.2 | 县级以上地方政府有关部门只对职责内事项负责。未接受同级节能主管部门指导不消灭职责。主体不符或未明时两项待核，职责未确认时不评价接受指导情况。 | `energy_local_mandate` |
| 12.2 | 履行节能监管职责且相对人为监管对象时即禁止收费。未收与是否收费不明分别使实际违反为否、待核。实际履职须单独查明。 | `energy_fee_conditions` |
| 13.4 | 省级地方节能标准严于适用的强制性国家标准、行业标准且本法无特别规定时，须由省级政府报经国务院批准。仅报未获批不算完成。确认未报却记载该次获批，完成情况待核。 | `energy_approval_exception` · `energy_submission_result` |
| 14.2 | 省级建设主管部门根据本地实际，严于国家标准或行业标准之一即可满足该款制定条件。已制定后分查向国务院标准化主管部门和建设主管部门备案，两处缺一即未齐。一般报批例外已确认时，仍可能少一处备案。 | `energy_building_basis` · `energy_dual_filing` · `energy_special_filing` |
| 16.2 | 对适用限额的生产单位，用同一单位、共同正分母的分子比较实际单位产品能耗和限额。恰等与低1均未超过，高1才超过。限额为0时自然数减法止于0。缺值或不可比时两项待核。超限已知而部门权限未确认时，只确定超限，责令限期治理仍待核。 | `energy_quota_comparison` · `energy_quota_neighbors` · `energy_quota_missing` |
| 17.1 | 生产、进口、销售用能产品或设备的禁令以明令淘汰或强制能效不达标为由。使用禁令只列明令淘汰的用能设备和生产工艺。设备不达标但淘汰状态未知时，前者成立，后者待核。类别未知则两项待核，兼具属性逐类核。 | `energy_object_bars` · `energy_equipment_split` · `energy_category_missing` |

第13条的比较基准、本法是否另有规定均由外部核定。第14条的备案事实不自动证明第13条例外成立。第16条不设具体治理天数，第17条的设备能效另查，不能用生产单位超限替代。这里没有认定立法缺陷。
