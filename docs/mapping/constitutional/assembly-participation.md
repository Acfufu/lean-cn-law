---

## 异地参加当地公民的活动，公安机关可否据此拘留或强行遣回？

[《中华人民共和国集会游行示威法》](https://www.gjxfj.gov.cn/2009-08/27/c_139952810.htm)（cn_02_015）于1989年10月31日通过，第36条规定自公布日起施行。[2009年8月27日修正决定](https://jjjcz.mee.gov.cn/djfg/gjflfg/fl/200908/t20090801_444401.html)自公布日起施行。2026-12-26 核对固定语料 `corpus/national/cn_02_015/articles` 的2009-08-27版。

[Participation](../../../CnLaw/Semantics/Constitutional/Assembly/Participation.lean)

模块 `CnLaw.Semantics.Constitutional.Assembly.Participation`，命名空间 `CnLaw.Semantics.Assembly.Participation`。

以下各项均须先核实活动属于第2条规定的范围。第27条的[现场处置](assembly-conduct-dispersal.md)另行判断。

一名公民到居住地以外的城市参加当地公民的游行。若已排除发动和组织，第15条禁止仍成立，第33条没有授权。若已排除发动而组织事实待核，第33条输出待核。若查明还参与组织，公安机关有拘留或强行遣回原地的选择权。模型不要求采取措施，也不裁定能否并用。

| 条款 | 同一人、同一活动的核查 | 定理 |
| --- | --- | --- |
| 15 第1款 | 公民、居住地外的城市、当地公民活动三项须同时满足。发动、组织、参加可兼具，任一即足。 | `away_iff`、`away_negated_iff`、`participant_boundary` |
| 16 第1款 | 国家机关工作人员组织或参加，还须查明活动违背法定职责、义务。单位批准不能排除本条。 | `staff_iff`、`staff_negated_iff`、`approved_staff` |
| 17 第1款 | 以国家机关、社会团体、企业或事业组织名义组织或参加，按同一单位配对核对负责人批准。每类每次核一单位。 | `approval_iff`、`approval_negated_iff`、`missing_iff`、`missing_negated_iff` |
| 33 第1款 | 地域及公民条件同第15条，行为仅列发动、组织。授权成立可推出第15条禁止成立，逆推不成立。 | `options_iff`、`no_options_iff`、`pending_options_iff`、`options_imply_ban` |
| 34 第1款 | 外国人在中国境内举行，适用本法。 | `foreign_scope_iff`、`foreign_scope_negated_iff` |
| 34 第2款 | 外国人在境内参加中国公民举行的活动，须另核主管机关批准。单位负责人批准不能替代。 | `foreign_ban_iff`、`foreign_ban_negated_iff`、`distinct_approvals` |

第17条的“社会团体”沿用同法第7条模型所引用的组织类别，仅核对名称，不推定登记状态。

事实不明或证据冲突用 `undetermined`。身份、居住地、活动归属、职责冲突和批准效力由外部核实。第17条抽取主体的“的单位”只用于对照字段，原文未据此分配责任。第34条第1款沿用抽取关系 `purpose`，计算的是适用范围。第33条输出 `none` 表示待核，`some []` 表示本条没有授权。不从本条推出拘留期限或第31条救济，也不推断其他条款的适用或活动整体合法性。

### 复现

在仓库根目录及已构建依赖的环境下运行。脚本仅作预检，正式全文核验另由 NormVerify 完成。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_015 --articles 15 16 17 33 34
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_015 --articles 15 16 17 33 34 --file CnLaw/Semantics/Constitutional/Assembly/Participation.lean
lake env lean CnLaw/Semantics/Constitutional/Assembly/Participation.lean
```
