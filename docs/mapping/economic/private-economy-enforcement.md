## 涉企检查、处罚与违法执法的责任

模块 `CnLaw.Semantics.Economic.PrivateEconomy.Enforcement`，命名空间 `CnLaw.Semantics.PrivateEconomy.Enforcement`。

[《中华人民共和国民营经济促进法》](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202506/t20250609_1960123.html)（`cn_05_068`）于 2025-04-30 通过，依第78条自 2025-05-20 施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/民营经济促进法` 一致。每次只查同一事件。主体不符或未核时不作个案结论，否定只针对所查根据。

| 条款 | 事实与法律效果 | 证明 |
| --- | --- | --- |
| 50(1) | 行政机关执法中，民营经济组织的诉求合理且合法，须及时响应并处置。义务成立后，任一项明确不及时即有履行缺口。若两项均未证实迟延且仍有一项待核，缺口待核。 | `request_duty`、`request_gap_status`、`request_gap_iff`、`reply_alone` |
| 51(1) | 依法需要行政处罚或其他措施时，综合评价须在事实、性质、情节和社会危害程度上均相当。只需其他措施时也要查社会危害程度。 | `proportion_iff`、`other_measure_harm` |
| 51(1) | 对已处罚的行为，分别查是否抵触必须不罚规则、是否仅有裁量不罚根据。实际轻微危害和无危害同时确证时，两项未定。 | `imposed_first`、`mandatory_conflict`、`conflicting_harm` |
| 52(2) | 市场监管检查涉及特殊行业或重点领域，还须依法依规实行全覆盖重点监管才进入例外。凡适用通常检查要求，包括已排除特殊行业和重点领域的情形，均独立核对对象和人员双随机、抽查事项和查处结果及时公开。例外成立或未明时不判这两组履行结果。 | `ordinary_check`、`ordinary_random_status`、`ordinary_publication_status`、`exception_pending`、`independent_checks` |
| 54(2) | 纠正失信行为、消除不良影响并满足其余条件才确认可申请。另核机关履行阶段，须依法及时解除惩戒、移除或终止公示并在相关平台协同修复。 | `application_iff`、`repair_iff` |
| 60(1) | 国家机关及其工作人员依法调查或要求协助时须避免或尽量减少经营影响。即使做到这一点，限制人身自由的强制措施仍须符合法定权限、条件与程序。 | `liberty_iff`、`minimal_disruption` |
| 72(1) | 查封、扣押、冻结任一超限，或同一措施另有违反法律规定的事实，有权机关应责令改正。即使未超限，同一措施另有违法且致损也须依法赔偿。处分另查不良后果或影响以及人员责任。未确认适用时三项未定。 | `excess_remedies`、`property_compensation_status`、`property_compensation_iff`、`property_discipline`、`outside_restraint` |
| 72(2) | 违法实施异地执法也须责令改正，处分另查上述条件。异地冻结既超额又违反异地程序时可并查两款。第二款未单列赔偿，不能据此排除第一款。 | `remote_correction`、`other_remote_breach`、`overlapping_measures` |

第51条转引[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（2021 年修订，2021-07-15 施行）。复用既有处罚决定模型 `DecisionRules` 对第33条第1、2款的判断。违法行为轻微、及时改正且无危害后果，必须不罚。初次违法、实际危害后果轻微且及时改正，可以不罚。若当事人举证足以证明无主观过错，且无法律、行政法规另有规定，则必须不罚。特别规定待核时，这条无过错路径未定。模型不从无危害推定实际轻微危害，不为相当性设分值，不判从轻或减轻。

第72条复用[市场参与和涉企措施模型](private-economy-market-safeguards.md)的第62、64条判断。权限、范围、数额、时限是否超限由外部核定，未另设期限或统一通报步骤。处分逐人核实是否属于负有责任的领导人员或直接责任人员。第72条第1款未覆盖征收、征用。第24条贷款和[第67、68、73条账款](private-economy-payments.md)仍由既有专题处理。
