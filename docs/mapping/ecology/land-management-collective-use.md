## 集体经营性建设用地出租表决通过后，旧厂房就能扩建吗？

[《中华人民共和国土地管理法》第63至65条](https://www.mee.gov.cn/ywgz/fgbz/fl/201904/t20190428_701293.shtml)（cn_07_006），[2019年8月26日修改决定](https://fgs.moa.gov.cn/flfg/201908/t20190828_6323306.htm)自2020年1月1日起施行。2026年12月26日核对固定版 `corpus/national/cn_07_006/articles`。

模块 `CnLaw.Semantics.Ecology.LandManagement.CollectiveUse` · 命名空间 `CnLaw.Semantics.Ecology.LandManagement.CollectiveUse`。

假设土地所有权人拟将经营性建设用地出租给企业，两项规划确定为经营性用途且已依法登记，已签书面合同并载明全部事项。假定表决资格和程序已核实，村民会议全体6名成员中4人同意，代表票数尚未核清。此时第63条前两款所查事项已满足。如果厂房在土地利用总体规划制定前已建且不符合该规划用途，扩建仍触及第65条禁令。宗地规划用途与旧厂房用途分别核查。第65条禁令未触发时，仍不能据此认定扩建已获许可。

| 条款和规范记录 | 输入与输出 | 可复核的证明 |
| --- | --- | --- |
| 63 第1款 i_132[0,1] | 限土地所有权人以出让、出租等交单位或个人使用的集体经营性建设用地。`eligibility` 查规划和登记。`contract` 查书面签约及界址、面积、动工期限、使用期限、用途、规划条件、双方其他权利义务。 | `contract_complete`、`contract_missing`、`transaction_checks` |
| 63 第2款 i_133 | `transaction` 把表决限定于前款交易。按本集体经济组织成员的村民会议全体成员数或全体村民代表数分别计算，至少三分之二同意，任一路达标即可。用 `VotingThreshold.atLeastTwoThirds`，5人至少4票。零分母、超额票、缺证均待核。确认零票应填正基数及零同意票。 | `tally_pass`、`tally_fail`、`tally_pending`、`vote_routes`、`one_vote_difference` |
| 63 第3款 i_134 | 就转让、互换、出资、赠与或抵押分别调用 `defaultPermission`。须经出让等方式取得，法律或行政法规另有规定、所有权人与使用权人书面合同另有约定均能排除默认许可。一项已确定即足够，不能由此直接判处分无效。 | `exceptions_control` |
| 63 第4款 i_135[0,1] | `referenceApplies` 区分经营性建设用地出租与集体建设用地使用权出让、最高年限、流转等。参照同类用途国有建设用地。`rulemakerProjection` 对应国务院制定具体办法，不填入年数。 | `reference_scope` |
| 64 第1款 i_136 | 对集体建设用地使用者，任一规划用途已确认违反，`useBreach` 即肯定。 | `breach_tests` |
| 65 第1款 i_137 | `workBan` 仅查总体规划制定前已建且用途不符的建筑物、构筑物重建或扩建。仅城乡规划不符不足以触发。 | `ban_tests`、`consent_does_not_clear_extension` |

`transactionModel` 以第63条第2款为依据，回引第1款全文，合并审查规划、登记、书面合同与表决。第63条第1、4款各绑定两段连续原文，首款记录间逗号留在原文。第2款数量、第3款例外单列。第65条所有人是抽取层的主体标签，禁令按物和工程事实核查。表决资格、规划适用与冲突、开放列举、取得依据和例外内容须外部核实。交易要件未齐不能径推合同无效、处罚、拆除或救济结果。第82条处罚另见[已有专题](land-management-penalty-triggers.md)。

在仓库根目录复现叶编译及文本预检，最终整条结论以正式 NormVerify 为准。

```sh
lake env lean CnLaw/Semantics/Ecology/LandManagement/CollectiveUse.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_07_006 --articles 63 64 65 --file CnLaw/Semantics/Ecology/LandManagement/CollectiveUse.lean
```
