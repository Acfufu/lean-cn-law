## 商业银行何时开始接管，谁负责组织或监督清算？

模块 `CnLaw.Semantics.CivilCommercial.CommercialBank.TakeoverAndExit`，命名空间 `CnLaw.Semantics.CommercialBank.TakeoverAndExit`。

[《中华人民共和国商业银行法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html)（cn_03_008）于2015-08-29第二次修正并公布，2015-10-01起施行。所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/商业银行法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)记载2015年修正。截至2026-12-19，未检出2026-08-28之后通过的本法修废决定。

这里的监管机构指国务院银行业监督管理机构。接管条件成立只说明可以接管。即使已经接管，也不能单凭接管认定银行终止。

| 条款 | 核验边界 | 证明 |
| --- | --- | --- |
| 第64条第1款 | 信用危机已发生或可能发生，且严重影响存款人利益，监管机构才具备本款接管条件。可能性未核定不能当作已证实的风险。 | `bank_takeover_conditions`、`bank_takeover_wrong_parties` |
| 第66条第1、2款 | 接管组织行使经营管理权的起点取决定实施日。相差 −1、0、1 日依次为未到、已到、已到。日差缺失则未定。 | `bank_takeover_day`、`bank_takeover_missing`、`bank_takeover_adjacent` |
| 第69条第1款 | 因分立、合并或章程事由需要解散，银行即须向监管机构申请，附理由及清偿计划。尚未获批时，申请义务仍可成立，解散所需的批准条件尚未满足。 | `bank_dissolution_application`、`bank_dissolution_unverified` |
| 第69条第2款 | 单独考察解散路径，实际解散触发监管机构监督清算的职责，也构成终止事由。不能从批准推定已经解散。 | `bank_exit_dissolution_effect` |
| 第70条 | 监管机构依法及时组织成立清算组，须查银行被撤销且原因为吊销经营许可证。银行已被撤销、原因未明时，终止有据，该项组织职责仍待核。 | `bank_exit_revocation`、`bank_exit_distinct_triggers` |
| 第71条第1款 | 不能支付到期债务与监管同意须并存。即使两项齐备，法院组织成立清算组仍取决于实际破产宣告。仅有此路径时，终止事由也随宣告变化。 | `bank_exit_declaration`、`bank_exit_declaration_effect`、`bank_exit_other_parties` |
| 第72条 | 结合前三条分别规定的清算路径，将“和”理解为列举。任一事由成立即有终止依据。全部否定才排除，其他情形待核。 | `bank_exit_alternatives`、`bank_exit_unknown_bank` |

各项判断针对同一商业银行。主体不符或未确认时，个案输出未定。事实冲突时，输入者将有争议的事实标为未定。合取中已否定的必要条件、析取中已证实的任一事由仍能决定结果。第66条输入为观察日减实施日的整数日差，只判断起点是否已到。

本专题不判断接管是否仍在持续、申请材料是否已提交、宣告效力、清偿金额或顺位、法人消灭日期。第71条第2款未建模。证明范围限表中判断，未认定法律缺陷。
