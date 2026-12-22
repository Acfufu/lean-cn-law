## 居民身份证发放期限、查验事由与信息泄露责任

[《中华人民共和国居民身份证法》](https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/fl/203777/index.html)（2012-01-01 起施行的版本，`cn_04_042`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence`。

第75日发证，延长期未知、只延长了14日和声称延长了31日，能否作出相同判断？工作人员泄露信息是否构罪尚待认定时，民事责任条件能否单独判断？

按提交登记表后已核定的日数判断发放期限，分开查验地点、查验事由与查验权限。对第19条第1款的工作人员，分别证明刑事、非犯罪处罚和致害民事责任路径何时可以排除。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第12条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L14) | 临时证申请 | 不在办证期间或没有急需，任一项查明即可排除本款申请条件。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.temporary_ineligible_iff` |
| [第12条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L18) | 已知延长日数 | 超过90日，或超过60日且地区、适当性或有效延长日数有一项明确不符，即否定及时发放。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.late_with_length_iff` |
| [第12条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L30) | 延长日数未知 | 第61至90日内，地区或适当性明确不符仍可判逾期。超过90日不再依赖这两项。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.late_without_length_iff` |
| [第12条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L41) | 记录延长超限 | 声称延长超过30日，与未核定延长日数在本发放时限判断中同值。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.excessive_extension_unusable` |
| [第15条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L45) | 查验地点 | 五类交通场所均排除，且重大活动期间或规定场所至少一项不符，才能排除地点条件。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.venue_excluded_iff` |
| [第15条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L51) | 查验事由 | 须排除其他法律事由，并且确认无需查明身份或前四类情形都已排除。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.grounds_excluded_iff` |
| [第15条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L58) | 警察查验权限 | 身份确认后，不依法履职、未先出示执法证件或事由已排除，均否定本款许可。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.inspection_excluded_iff` |
| [第19条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L63) | 信息来源 | 主体确认后，两种来源均排除、并非证载个人信息或未泄露，任一项足以排除行为。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.breach_excluded_iff` |
| [第19条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L70) | 刑事路径 | 主体已确认时，行为已排除或确认不构罪，刑事路径不成立。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.criminal_route_excluded_iff` |
| [第19条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L76) | 非犯罪处罚 | 主体已确认时，行为已排除或确认构罪，均排除本款非犯罪处罚路径。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.noncriminal_route_excluded_iff` |
| [第19条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L82) | 致害民事责任 | 主体已确认时，排除行为或排除致害均否定该路径。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.civil_route_excluded_iff` |
| [第19条](../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L88) | 尚未认定犯罪 | 行为成立但构罪待查时，前两条路径均待定，民事路径单独取决于致害认定。 | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.harm_independent_of_classification` |

沿用模型的处理方式，超过30日的延长量不自动截为30日。第15条只核第1款的查验许可，不能据此扣押。第19条不含单位行为，犯罪认定和损害因果关系由外部查明，不作处罚或赔偿计算。
