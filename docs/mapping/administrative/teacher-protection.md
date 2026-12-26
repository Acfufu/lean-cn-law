## 教师因依法控告遭到侮辱，赔偿和责令改正能否并行？

模块 `CnLaw.Semantics.Administrative.Teachers.Protection`，命名空间 `CnLaw.Semantics.Teachers.Protection`。

假设已查明有人以侮辱方式报复依法控告的教师。即使损害尚未核实，所在单位或者上级机关仍应责令改正。查明侮辱造成损害后，还要责令赔偿损失。即使报复情节严重，第36条第1款也只允许根据具体情况给予行政处分。

[《中华人民共和国教师法》第35、36、43条](https://www.gjxfj.gov.cn/gjxfj/fgwj/flfg/webinfo/2014/05/1601761496653503.htm)自1994年1月1日起施行。[2009年8月27日修正决定](https://jjjcz.mee.gov.cn/djfg/gjflfg/fl/200908/t20090801_444401.html)第34项将第36条的刑法条号转引改为一般转引，自公布日起施行。本专题采用该修正本。2026年12月26日核对[全国人大目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=11)与固定版 `cn_04_020`，三款文字与国家信访局全文一致。[2026年10月讨论的修订草案](https://www.moe.gov.cn/jyb_xwfb/s6052/moe_838/202610/t20261017_1454897.html)未作为生效文本使用。

| 条款 | 判断依据和边界 | 定理 |
| --- | --- | --- |
| 35 | 侮辱、殴打任一成立，根据不同情况分别给予行政处分或者行政处罚。责令赔偿另须该行为造成损害，刑责转引另须情节严重且构成犯罪。仅殴打且情节不严重时，损害决定赔偿分支。 | `injury_yes`、`injury_no`、`compensation_without_severity` |
| 36.1 | 对依法提出申诉、控告、检举中任一行为的教师打击报复，即触发责令改正。仅检举成立时也一样，严重性待核只影响处分裁量的开启。 | `retaliation_yes`、`retaliation_no`、`report_alone` |
| 36.2 | 独立读法查国家工作人员身份、对教师打击报复、该行为构成犯罪。承接读法还要求前款三类依法提出行为至少一项成立。均不另加前款严重性或先行改正命令。 | `standalone_exact`、`contextual_exact` |
| 36.2 | 仅当上述三个独立条件都成立且三类依法提出行为均未证实时，两读法才在能否肯定上分开。后三项全部排除则承接读法否定，尚有待核则未定。解释选择留待复核。 | `affirmative_gap`、`readings_diverge`、`unresolved_report`、`referral_disagreement` |
| 35、36 | 开头情形中查明侮辱造成损害时，两种命令的法定条件同时满足。排除损害时，改正依据仍在。另设两种行为的犯罪构成都已核实、侮辱情节严重、报复针对依法申诉的教师，非国家工作人员仍可触发第35条刑责转引。 | `concurrent_orders`、`distinct_referrals` |

同一行为人、同一教师、同一事件分别核定各项事实。证据冲突未解记未定。任一成立足以满足择一条件，任一否定足以排除合取，其余无法确定时保留未定。仅核本条依据，不决定处分处罚选择、机关归属、竞合处置、损失额、犯罪成立或量刑。申诉处理期限见第39条，未移入报复要件。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_020 --articles 35,36` 对照三款，再运行 `lake build CnLaw.Semantics.Administrative.Teachers.Protection` 核对上述证明。
