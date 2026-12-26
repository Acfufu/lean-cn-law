## 基础电信服务能否用人工替代，何时可以罚款？

模块 `CnLaw.Semantics.Social.AccessibilityOversight.TelecomService`，命名空间 `CnLaw.Semantics.Social.AccessibilityOversight.TelecomService`。

[《中华人民共和国无障碍环境建设法》](https://gxca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_340a68cb6a8e45ae81c121630dd37346.html)（cn_06_029），2023-06-28 通过，依第72条自 2023-09-01 施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=97038)标示现行有效。两条均只有一款。

一名老年人办理基础电信业务。语音、大字信息服务未满足需要，经营者已提供满足需要的人工服务，第34条的义务仍然适用，但不能据此认定未履行。改成两种服务都未提供，电信主管部门就有责令限期改正的依据。假设没有其他违法事由，实际发令后已过期限且未按期改正，拟罚一万元在第67条幅度内。若人工服务证据待核，这笔罚款的依据也待核。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 34.1 | 电信业务经营者提供基础电信服务，残疾或老年身份满足其一即可。未列入这两类不能反推第2条下无权享受便利。 | `duty_scope`、`duty_excluded` |
| 34.1 | 信息服务整体是否满足个案必要的语音、大字需求由外部查明。任何一种服务满足要求就排除该项缺口，只有两种均不满足且义务成立才确认缺口。 | `breach_iff`、`breach_excluded` |
| 67.1 前段 | 核对电信主管部门权限。除第34条缺口外，同一经营者同一事项另有不依法提供无障碍信息服务的依据，也可支持限改。未发令不能直接罚款。 | `order_iff`、`order_excluded`、`independent_ground` |
| 67.1 后段 | 还需实际责令、已超过期限、未在期限内改正。期限尚未超过即不进入罚款阶段。已按期改正时，是否已过期限待核也可排除罚款。 | `fine_iff`、`fine_excluded`、`deadline_cases`、`both_measures` |
| 67.1 结合 34.1 | 以分计，一万元至十万元含两端。越界一分即排除，区间内保留依据待核。人工服务证据能改变最终结果。 | `admissible_iff`、`amount_pending`、`cent_edges`、`human_alternative` |

两条衔接以个案中第34条的未履行属于第67条所称不依法提供无障碍信息服务为解释前提。对此有争议时，不能单凭算例认定违法。按同一事项输入期限和改正证据。未规定统一天数，不推算期限起止，不判断迟延补正的效果、具体罚款数额或第66条的并用问题。复现时在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_029 --articles 34 67` 对照固定语料，再运行 `lake env lean CnLaw/Semantics/Social/AccessibilityOversight/TelecomService.lean` 核对证明。
