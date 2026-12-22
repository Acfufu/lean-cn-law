## 无障碍信息服务从达标核查到限期改正的证据边界

[《中华人民共和国无障碍环境建设法》](https://hljca.miit.gov.cn/zwgk/zcwj/flfg/art/2023/art_08620fa0fb4d49db976e2de574f50130.html)（2023-09-01 起施行的版本，`cn_06_029`）

模块与命名空间均为 `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence`。

某款应用的国家标准履行情况已明确不合要求，建立时的资金来源还在核查。此时能否认定第一款义务未履行？收到限期改正命令后，期限和改正事实又分别影响哪项判断？

先区分财政资金用途和数字服务类别，再查两类标准的阶段履行。监督部分分开核对部门评估和政府公示，执法部分区分违法事由、责令改正依据与逾期通报依据。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第32条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L15) | 资金或对象不符 | 财政资金用于建立这一事实被否定，或三个对象类别均被排除，才否定本款适用。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.scope_excluded_iff` |
| [第32条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L20) | 阶段履行否定 | 须已落入本款且设计或国家信息无障碍标准至少一项阶段履行被否定。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.progress_failed_iff` |
| [第32条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L29) | 资金未查明 | 即使某标准有不利证据，资金待核时仍不判断第一款的履行。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.progress_awaits_funding` |
| [第51条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L33) | 地方要求偏低 | 清单完整性无论如何，只要且仅当存在低于国家要求的已核项，整体为否。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.floor_failed_iff` |
| [第51条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L37) | 清单待补 | 清单未核全且没有已知低于国家要求的项时只能待核。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.floor_requires_complete_inventory` |
| [第60条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L44) | 委托与公开 | 适格地方主管部门在委托、公布结果、接受监督任一步明确欠缺时，合并履行即为否。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.assessment_failed_iff` |
| [第61条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L50) | 政府公示 | 仅限适格政府，未建制度或未定期发布任一事实获证即否定合并履行。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.reports_failed_iff` |
| [第66条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L56) | 违法事由被排除 | 仅在义务适用已证实且违法不履行被否定时，事由列才为否。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.ground_excluded_iff` |
| [第66条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L62) | 排除责改依据 | 候选机关具有一项适用职权且义务已确认，排除违法不履行才足以明确否定责改依据。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.order_basis_excluded_iff` |
| [第66条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L90) | 责改依据待核 | 责改依据未肯定时，即使逾期未改的证据齐全，也暂不评价通报依据。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.criticism_awaits_basis` |
| [第66条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L98) | 命令与期限 | 否定通报依据需先确认责改依据，排除无命令却已逾期的冲突，并否定至少一项后续要件。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.criticism_excluded_iff` |
| [第66条](../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L115) | 到期后的改正状态 | 责改依据、命令和逾期已证实时，通报依据完全取决于到期未改的核定状态。 | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.criticism_tracks_noncorrection` |

第32条只涉及第一款。某项要求未达成指经核定的阶段履行不合要求，不能从当前技术测试直接推断。第66条的违法、职权、命令和逾期事实另行核定。待核和否定均只描述表内问题，不作免责判断。
