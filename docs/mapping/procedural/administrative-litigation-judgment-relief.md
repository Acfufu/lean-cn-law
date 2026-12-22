## 行政诉讼中的履行、确认与变更判决

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.JudgmentRelief`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.JudgmentRelief`。

[《中华人民共和国行政诉讼法》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_58ff765df1624075b6da5507fe438b38.html)（cn_09_002）[2017-06-27 修正公布，2017-07-01 施行](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=3&secFutrsLawId=746126805381630242)。2026-12-19 核对，所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政诉讼法` 一致。检索全国人大网未见 2026-08-28 以后通过的新修订。[常委会公报](https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf)的网页提取文本在第77条第1款“涉及”后少显示一个“对”字，未核实印刷页差异。引文采用上列广东省通信管理局全文的“涉及对款额”。

法院查明被告未履行职责后，如果履行已经没有意义，应再查确认违法的条件。下表逐项判断裁判根据，成立、否定和待核分别表示该项事实组合的状态。否定一项根据不能排除其他救济。

| 条款 | 人民法院的判断与边界 | 定理 |
| --- | --- | --- |
| 72 | 经审理查明被告负有法定职责且未作所请求的行为，具备限期履行的一般根据。仅有未作事实、职责待核时，结果待核。 | `dutyOrder_findings` |
| 73 | 查明给付依法应付且由本案被告承担，具备判决给付的根据。一般履职与具体给付分别取证，不能互推。 | `paymentOrder_findings`, `duty_payment_separation` |
| 74.2.3 | 只核第2款统领句与第3项。被告不履行或拖延履行法定职责，判决履行无意义且无需撤销或判决履行，法院判决确认违法。迟延后已履行仍可满足。第72条的一般根据可同时成立，不能径行判令履行。 | `futileOrder_grounds`, `futileOrder_exclusions`, `futileOrder_overlap` |
| 75 | 原告申请确认无效，且存在主体不具资格、没有依据或其他重大且明显违法情形，判决确认无效。两例均按达到法定程度核定，其他情形待核且两例均否时，有申请仍待核。 | `nullityClaim_routes` |
| 76 | 以实际确认违法或无效判决为准，可以同时责令补救。被诉行为是否给原告造成损失待核时，依法赔偿的条件待核，补救权限不受影响。 | `declaratoryRelief_effects`, `declaratoryRelief_loss_pending` |
| 77.1 | 处罚查明显不当，其他行政行为须涉及款额确定、认定且确有错误。满足时可以变更。模型在类别未知时暂不选择标准。 | `variationPower_categories` |
| 77.2 | 拟变更加重义务或减损权益即受禁止，利害关系人同为原告且请求相反才适用例外。仅共同起诉不能解除禁止，例外本身不授予变更权。 | `adverseVariation_limits`, `variationPower_not_permission_for_harm` |

[最高人民法院关于适用《中华人民共和国行政诉讼法》的解释](https://www.court.gov.cn/zixun/xiangqing/80342.html)（2018-02-08 施行）第91至95条提示另查调查裁量、拒绝或迟延给付、申请前提、撤销之诉中的无效确认与赔偿程序。第97至99条涉及损害归责和无效标准。这些事项只作衔接，模型不确定个案最终判项、履行期限或赔偿额。未据此认定立法缺陷。
