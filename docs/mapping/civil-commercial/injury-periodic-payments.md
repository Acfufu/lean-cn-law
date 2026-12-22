## 人身损害赔偿期限届满后能否继续给付，哪些费用须一次给付？

模块 `CnLaw.Semantics.CivilCommercial.Tort.InjuryPeriodicPayments`，命名空间 `CnLaw.Semantics.Tort.InjuryPeriodicPayments`。

[最高人民法院关于审理人身损害赔偿案件适用法律若干问题的解释](https://www.court.gov.cn/zixun/xiangqing/357071.html)第19至21条，法释〔2022〕14号修改决定于2022年2月15日通过。按第24条，限定为2022年5月1日施行后发生的侵权行为引起的案件。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 19 | 超过原定期限后起诉请求继续给付相应费用，应受理。仍须核对继续护理或配制辅助器具的必要性，或没有劳动能力和生活来源。相应条件成立才输出五至十年的区间。 | `continuation_iff`、`years_iff`、`acceptance_before_evidence` |
| 20 | 请求定期给付残疾赔偿金或辅助器具费须提供担保。一审辩论终结前已发生费用、死亡赔偿金和精神损害抚慰金须一次性给付。提供担保不排除这些例外。 | `once_iff`、`consideration_iff`、`mandatory_overrides` |
| 21(1) | 采用定期金后，法律文书须明确时间、方式和每期标准。执行期间相关统计变化应适时调整金额。 | `adjustment_iff` |
| 21(2) | 按权利人实际生存年限给付定期金，不以本解释其他赔偿期限截断。 | `survival_iff` |
| 法源定位 | 核对三条四款。 | `provision_locations` |

每项费用与相应实体条件一一核实。相应担保与一次性事由排除只用于定期金裁量审查，法院仍须结合给付能力、担保情况决定。具体年限、调整额和给付日另核。
