## 行政诉讼中谁能起诉、推选代表人或委托代理人

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.PartyRepresentation`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.PartyRepresentation`。

[《中华人民共和国行政诉讼法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html)（cn_09_002）于[2017-06-27 第二次修正公布，2017-07-01 施行](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=3&secFutrsLawId=746126805381630242)。2026-12-19 核对，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政诉讼法` 一致。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列至该次修正，检索未见其后通过的新修订。

| 条.款 | 适用条件与边界 | 定理 |
| --- | --- | --- |
| 25.2 | 公民原有起诉权、死亡、申请人是其近亲属，三者缺一不可。亲属关系待核且其余成立时，资格待核。 | `kin_suit_criteria` |
| 27.1 | 取人数较多一方的人数，两边各1人不合计，2人即达标。人数缺失或为0时人数项未决。同一行为无需另取当事人合并同意。同类路径还须法院认为可以合并且当事人同意。 | `joinder_headcount`, `joinder_two_routes`, `joinder_blocked` |
| 28.1 | 最大人数为0，或双方各1人却认定人数众多，推选待核。双方各1人时，即使人数众多尚未核定，也不满足推选条件。人数缺失但已认定人数众多，可继续判断合并事由。 | `representative_conflict`, `representative_incomplete` |
| 28.1 | 最大人数至少2人时，还须共同诉讼成立且拟推选方人数众多。固定人数众多和法院认可，当事人拒绝合并时，同一行为仍可推选，仅属同类则不能。 | `representative_election_test`, `representative_consent_contrast` |
| 29.2 | 判决使该人承担义务、减损其权益，任一即满足影响条件。另核第三人身份，身份不成立或未知时个人上诉根据未决。 | `third_judgment_impact`, `third_appeal_scope` |
| 30.1 | 公民没有诉讼行为能力即由法定代理人代诉。代理人互相推诿时法院应从中指定1人。推诿待核不影响已确定的代诉要求。 | `citizen_agency_stages` |
| 31.1 | 拟同时委托1至2人合限，0人不构成委托，3人超限。人数缺失两项均未决。未确认当事人或法定代理人身份时，只判断人数。 | `mandate_count_range`, `mandate_missing_count`, `mandate_principal_test` |

[最高人民法院关于适用《中华人民共和国行政诉讼法》的解释](https://www.court.gov.cn/zixun/xiangqing/80342.html)（2018-02-08 施行）第27条第3款区分必须共同诉讼，第29条第1款将人数众多一般理解为10人以上。模型按个案输入这一认定，不把一般标准写成绝对界限。第28条仅核首句，推选资格不证明已经选出代表人或取得处分请求的同意。

起诉权和亲属关系另核。第三人上诉以判决的影响为限。第30条的指定义务不证明法院已经指定，第31条只查委托人身份与人数，不判断受托资格或授权效力。否定只排除所查根据。逐条原文与规则的独立对照和法学复核待开展。
