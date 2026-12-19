## 国防供应、资产管理与动员准备

模块 `CnLaw.Semantics.Constitutional.NationalDefense.Readiness`，命名空间 `CnLaw.Semantics.NationalDefense.Readiness`。

[《中华人民共和国国防法》](https://xzca.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_b0172c706da44ac1a2b19ab25fb13a90.html)（`cn_02_031`，2020-12-26 修订，依第73条自 2021-01-01 施行）。所引片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/国防法` 一致。复用补偿专题的版别。

| 条款 | 核验范围与边界 | 证明 |
| --- | --- | --- |
| 第38条第3款 | 组织或个人承担科研生产任务、接受军事采购。把“和”读作分列两类或要求兼具，分别计算任务条件。适用时，保密、及时高效完成、质量、相应服务保障须同时满足。 | `defense_task_readings`, `defense_performance_bundle` |
| 第41条第2款 | 管理机构、占有单位或使用单位须依法管理并充分发挥效能。资产属性未确认时，履行未决。管理身份不推出处分权限。 | `defense_stewardship_iff`, `defense_asset_unconfirmed` |
| 第49条第1款 | 当且仅当确属战略物资储备，且规模、储存安全、调用便利和定期更换均达标时，第一项才判为合格。战时保障评价不影响第一项。四项合格但战时保障情况未知时，综合评价仍待核。 | `defense_stock_criteria_result`, `defense_stock_criteria_iff`, `defense_stock_wartime_independent`, `defense_stock_conditions`, `defense_stock_purpose`, `defense_stock_purpose_of_criteria` |
| 第50条第2款 | 对明列各类主体，准备未完成不以发令为条件。令后任务未完成须同时核实已发令、任务属于该主体且尚未完成。主体未确认时两项均未决。 | `mobilization_preparation_independent`, `mobilization_outstanding_task`, `mobilization_scope_pending` |
| 第54条第1款 | 企业事业组织或个人承担任一任务，逐项查是否按要求提供且质量达标。个人只承担科研生产、装备质量不合格时，本款可以判断不达标。两类任务兼具时，服务交付合格也不能弥补泄密。 | `defense_supply_quality`, `defense_single_task_contrast`, `defense_quality_without_secrecy` |
| 第56条第1款 | 公民或组织为武装力量适用活动提供便利或其他协助，任一即可。四类之外的活动是否适用另核，未明时不作履行判断。 | `defense_assistance_routes`, `defense_unlisted_pending` |

待法学复核的问题是第38条的“和”如何理解。第54条对质量明用“或者”，支持将第38条理解为分列两类主体。兼具读法仅为对照假设。只承担一类任务且读法未定时，第38条的履行评价未决。未据此认定立法缺陷。

逐一核对同一主体、事项与时点，证据冲突未解时相应事实填未定。主体归属、质量标准和保障程度等由外部核定。不判断逾期或处罚。第12、13、40、42、51条沿用既有专题。
