## 民间借贷举证，原告要证明借贷关系成立还是存续？

模块 `CnLaw.Semantics.CivilCommercial.Contracts.PrivateLendingEvidence`，命名空间 `CnLaw.Semantics.PrivateLendingEvidence`。

[最高人民法院关于审理民间借贷案件适用法律若干问题的规定](https://www.court.gov.cn/zixun/xiangqing/282621.html)第14至17条，2020年12月23日第二次修正，修正文本自2021年1月1日起施行。个案适用版本和过渡规则另核。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 14 | 以债权凭证起诉，被告依基础关系抗辩或反诉并证明纠纷并非因民间借贷引起，按查明的基础关系审理。调解、和解或清算达成的债权债务协议排除该路径。 | `underlying_iff`、`underlying_negated_iff` |
| 15(1) | 原告仅凭借据等债权凭证，被告抗辩已还款，被告应举证。提供相应证据证明后，原告仍须证明借贷关系存续。 | `instrument_burdens` |
| 16 | 原告仅凭金融机构转账凭证。被告抗辩该笔转账系还旧借款或其他债务并提供相应证据证明后，原告仍须证明借贷关系成立。被告举证待核不影响其先行举证要求。 | `transfer_burdens`、`distinct_objects` |
| 15(2) | 被告抗辩借贷尚未发生且能合理说明，触发综合查证。各查证因素如何权衡另核。 | `investigation_iff` |
| 17 | 原告负有举证责任、无正当理由拒不到庭且现有证据经审查无法确认主要事实时，才触发本条不认定事由。 | `non_recognition_iff`、`non_recognition_negated_iff` |
| 法源定位 | 第14、15条各两款分别定位。 | `provision_locations` |

各输出只判断本条程序要求。特定要求未触发，不免除其他规范下的证明责任。相应证据是否足够、说明是否合理、主要事实和实体责任均由外部判断。
