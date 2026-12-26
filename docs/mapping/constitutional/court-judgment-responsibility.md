## 陪审员参与签署，谁对事实认定和法律适用负责？

模块 `CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility`，命名空间 `CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility`。

[司法部所载《中华人民共和国人民法院组织法》](https://xzfy.moj.gov.cn/c/2021-01-06/487594.shtml)（`cn_02_003`）于2018年10月26日修订，由主席令第十一号公布，依第59条自2019年1月1日施行。[截至2026年8月28日的现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明2018年修订。四款与仓库固定文本 `corpus/national/cn_02_003/source.json` 对照。

依第30条第1款，人民陪审员可以是合议庭组成人员。假设一名法官和两名人民陪审员已经依法组成合议庭。法院发布了本案裁判文书，法官和一名陪审员在发布前已签署。另一名陪审员若也已签署，程序链核验通过。若签署时间待查，结果待核。若确定发布时尚未签署，程序链不完整。三种情况下，第33条第1款明列的责任主体都相同。

| 条款 | 核验范围 | 定理 |
| --- | --- | --- |
| 32 第1款 | 独任看本案独任法官。合议按完整名册逐人查发布前签署，另查文书来源和法院发布。任一要素明确缺失即使其他待核也足以否定整链。 | `sole_chain`、`panel_chain`、`signed_rosters_chain`、`panel_complete_iff`、`panel_pending_iff`、`missing_assessor` |
| 32 第1款、33 第1款 | 最后一名陪审员的签署可以决定整链结果。第33条第1款对事实认定和法律适用均列合议庭中的法官或独任法官。 | `assessor_signature_decisive`、`named_judges_iff` |
| 33 第2款 | 法院始终应加强内部监督。违法情形决定及时调查核实及根据违法情形依法处理两项义务是否触发。违法待核时两项也待核。 | `supervision_scope` |
| 34 第1款 | 陪审员依法参加合议庭，法定条件待核时参审依据待核。其他席位不走本条参审路径。 | `participation_scope` |

两份签齐的示例名册分别对应合议和独任，签齐后仍须核查文书来源和法院发布。四款投影对表外事项保留待核，对已识别事项的主体错配判为不符。

审理方式、名册、角色须先核清。模型不判断组成是否合法、陪审员是否另负责任、文书效力或救济。程序链不完整不能自动认定审判活动违法。违法情形独立输入，及时标准、处理措施和实际履行另核。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_003 --articles 32 33 34 --file CnLaw/Semantics/Constitutional/CourtOrganization/JudgmentResponsibility.lean` 预检四款，再用 `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility` 复核。见[模型及正反例](../../../CnLaw/Semantics/Constitutional/CourtOrganization/JudgmentResponsibility.lean)。
