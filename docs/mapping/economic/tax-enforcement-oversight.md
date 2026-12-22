## 税务执法中谁须回避，谁须为检举人保密？

模块 `CnLaw.Semantics.Economic.TaxCollection.EnforcementOversight`，命名空间 `CnLaw.Semantics.TaxCollection.EnforcementOversight`。

[《中华人民共和国税收征收管理法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html)（`cn_05_012`）[第三次修正决定](https://slhp.ezhou.gov.cn/zwgk/zc/qt/202110/t20211022_434577.html)于 2015-04-24 公布施行。国家税务总局标注全文有效，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/税收征收管理法` 一致。截至 2026-12-19，查到 2026-11-06 [修订草案初审后公开征求意见](https://www.chinatax.gov.cn/chinatax/n810219/n810780/c5253346/content.html)，未查到新版通过。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 第5条第4款 | 对任何单位或个人，税务机关执行职务且执行合法才触发禁止阻挠的规定。即使存在阻挠，合法性未明时能否据此认定违反禁令仍未定。 | `tax_obstruction_conditions` |
| 第8条第5款 | 纳税人或扣缴义务人可控告和检举税务机关或税务人员的违法违纪行为。双方身份各确认一种即可，违法与违纪任一成立即有依据。身份符合且两类行为均否才否定该项依据。 | `tax_complaint_parties`、`tax_complaint_negative` |
| 第9条第3款、第8条第5款 | 只核滥用职权多征税款。确认税务人员身份、多征和导致多征的职权滥用后，扣缴义务人可据此控告和检举。只有多征事实时，职权滥用仍待查。 | `tax_excess_abuse`、`tax_excess_complaint` |
| 第10条第2款 | 确认税务机关上下级关系后，下级执法活动即属监督对象。上级已依法监督时，义务成立，尚未履行这一判断为否。 | `tax_supervision_outcomes` |
| 第12条 | 税务人员征收税款或查处税收违法案件时，与纳税人、扣缴义务人或案件本身有利害关系即须回避。只查处且仅与案件有利害关系也须回避。两类工作均否或三种关系均否才排除本条触发。 | `tax_recusal_trigger`、`tax_recusal_negative` |
| 第13条第1款、第8条第5款 | 对属于第13条的检举，收件或负责查处的机关各自须保密。未确认检举人具有第8条所列身份，收件机关仍须保密。是否泄密另查，两种机关身份均否时只否定角色条件，泄密判断未定。 | `tax_reporter_confidentiality`、`tax_reporter_before_verification` |

每次只核同一事件。身份、合法性、利害关系及实际行为由外部查明，证据冲突的事实填未定。第8、9、10、12条所需主体身份不符或未明时，个案判断未定。否定只涉及表中条件。控告检举权的依据不构成受理前须先查实的要求，提出异议本身也不能证明阻挠。

第12条将两类工作并列理解，参见同法第85条的“征收税款或者查处税收违法案件”和[实施细则第8条](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5195082/content.html)列举的具体业务及关系。两处仅供解释参照。本专题不判断其他回避事由、检举奖励、处罚或免责。
