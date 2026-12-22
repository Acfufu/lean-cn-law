## 行政案件审理中的申请与法院处理

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.HearingApplications`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.HearingApplications`。

[《中华人民共和国行政诉讼法》](https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf#page=6)（`cn_09_002`）于 2017-06-27 [第二次修正并公布](https://www.spp.gov.cn/zdgz/201706/t20170628_194097.shtml)，本版自 2017-07-01 施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至 2026-08-28 仍列该版。2026-12-19 检索全国人大网，未检得此后通过的新修订。所引公报文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政诉讼法` 一致。

| 条款 | 法院处理的条件与边界 | 定理 |
| --- | --- | --- |
| 54(1–2) | 国家秘密、个人隐私或法律另有规定任一成立，即命中公开审理的一般例外。商业秘密另查当事人申请，未申请就没有本款裁量依据。两项独立，均不直接决定是否闭庭。 | `public_exception_test`, `trade_closure_test` |
| 55(1–2) | 就审判人员，按就近修饰将可能影响公正审判限定于当事人所认的其他关系。仅有其他关系且影响未明时，当事人申请权待核。审判人员自认有其他关系就应申请回避。 | `recusal_views_distinct` |
| 55(4) | 当事人不服回避决定，已申请 0 次可申请，已申请 1 次或更多即用尽。不核决定机关。 | `recusal_review_count` |
| 57(1) | 起诉未依法支付抚恤金、最低生活保障金、工伤或医疗社会保险金，任一类即可。权利义务明确、不先执行将严重影响原告生活、原告申请缺一不可。仅申请未明时，裁量依据待核。 | `advance_payment_scope`, `advance_payment_denial` |
| 57(2) | 已有先予执行裁定，复议次数与回避分别计。本人已申请 1 次不能再申请，复议期间因复议停执仍违反本款。两类复议中，适格且不服但次数缺失，申请机会均待核。 | `advance_review_count`, `litigation_review_missing`, `advance_review_exhausted` |
| 58 | 传票条件适用于双方。无正当理由拒不到庭或未经许可中途退庭，原告可按撤诉处理，被告可缺席判决。同场同人两种记录同时成立则待核。 | `hearing_absence_routes`, `hearing_absence_conflict` |
| 60(1) | 行政赔偿、补偿或行使法律、法规规定的自由裁量权，任一类成立即可调解。三类均排除才确认不适用。 | `mediation_case_exception` |
| 60(2) | 另查自愿、合法且不损害国家利益、社会公共利益和他人合法权益。即使补偿案可调解，损害他人合法权益的方案仍不合要求。 | `mediation_terms_limits`, `mediation_private_harm` |
| 62 | 宣告判决或裁定前原告申请，由法院裁定是否准许。被告改变行为的特列情形另查原告同意。一般申请未要求被告未改变行为。未经许可退庭可能按撤诉处理，却不能替代申请。 | `withdrawal_court_referral`, `absence_without_application` |

每次核同案同一事项。主体按原告、被告、审判人员等指定位置输入，身份、事实及案由由外部核实。事实不明或证据冲突未解时填待核。复议主体或对象不适格时，申请机会待核。申请次数按同一当事人对同一决定或裁定计算，另一方也可能申请，不能用本人次数推断是否处于复议期间。

第58条只列双方各自的裁量事由，不合成最终裁判。例如法院不准撤诉后原告仍缺席，应另查[最高人民法院关于适用《中华人民共和国行政诉讼法》的解释第79条](https://www.court.gov.cn/zixun/xiangqing/80342.html)。第55条第3款扩展人员范围、回避决定权限及第56条停止执行均未在此建模。
