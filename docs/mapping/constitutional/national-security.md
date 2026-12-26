---

## 国家安全法 · 支持、协助行为的保护与损害救济

[《中华人民共和国国家安全法》第六章及第84条](https://www.hmo.gov.cn/2026/08/21/ARTIcuwazGbc8RA03iaXrFEu260821.shtml)（主席令第二十九号，2015-07-01 通过、公布并施行）。第80条两款、第81条与 `lexifina/china-law@8cfb75cf` 镜像正文逐字一致。
模块 `CnLaw.Semantics.Constitutional.NationalSecurity.Assistance`，命名空间 `CnLaw.Semantics.NationalSecurity`。按同一事件输入已证实、已否定或待定的事实。行为是否属于支持、协助国家安全工作，以及每一危险或损害与该行为的因果联系，均须分别核定。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 第80条第1款 | 公民或组织的相关行为受保护，无须已出现危险或损失。 | `protected_iff` |
| 第80条第2款第1句 | 支持、协助行为已核定且本人无险时，一名近亲属因此面临人身危险即可请求保护。近亲属是否因此遇险未明则待定。 | `request_iff`、`relative_controls` |
| 同句 | 条件成立时可向公安机关、国家安全机关请求。条件待定与本款未触发分开表示。 | `targets_iff` |
| 第81条 | 公民或组织因支持、协助国家安全工作遭受财产损失的，按国家有关规定给予补偿。由此造成人身伤害或死亡的，按国家有关规定给予抚恤优待。行为确定不符时两者均不触发。 | `compensation_iff`、`relief_iff`、`unrelated_excluded` |
| 第81条两分句 | 主体与行为符合时，财损与伤害并存可同时满足两项条件。死亡已证实而财损未明时，仅补偿待定。 | `separate_branches` |
| 第80条第2款第1句 | 先对同一人的危险和归因配对，再看有无一人符合。调查未穷尽且无人已证实符合时，危险要件待定。 | `linked_iff`、`danger_review_iff` |
| 第80条第2款第2句 | 区分职责待核与履行待核。职责适用时，须会同有关部门、采取措施且符合法律要求。 | `joint_review_iff` |
| 第81条 | 分别核对每项损害与行为的因果联系。符合条件的公民本人无险且无伤亡时，只改变近亲属危险和财损证据，请求保护与补偿的三态可形成全部九种组合。 | `loss_review_iff`、`independent_routes` |

第80条第2款按自然人遇险场景核对，不推定组织与其人员的关系，也不从其他法律移入近亲属范围。第2句逐机关核对。公安机关沿用仓库已有的机关类别登记，国家安全机关作为另一明列机关单独保留。会同有关部门且已采取保护措施时，合法性待核则履行待核，明确不合法则不满足本句要求。个案职责适用由外部核定，不设先申请条件，也不推定两机关须共同受理。第81条复用第80条第1款的主体和行为判断，无须先获保护决定。具体受领人、标准与能否合并给付须另核国家有关规定。请复核组织参与时受伤人员的适用范围。未据此认定法律缺陷。

例如，公民协助后，近亲属因此遇险，可以请求保护。财物确有损失但归因待核时，补偿仍待核。伤亡已排除时，抚恤优待分支不成立。空记录只有在该类调查已穷尽时才表示排除，这是输入约定，不增加法定举证义务。

[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf)列为2015年通过。依次用 `conductProjection`、`petitionProjection`、`jointProjection`、`lossProjection` 对照 S040 的 i_94[0]、i_95[0]、i_95[1]、i_96[0]。末条抽取条件合写各类损害，计算时仍分给付类型。在仓库根目录可复现文本预检和算例。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_040 --articles 80 81 --file CnLaw/Semantics/Constitutional/NationalSecurity/Assistance.lean
lake env lean CnLaw/Semantics/Constitutional/NationalSecurity/Assistance.lean
```
