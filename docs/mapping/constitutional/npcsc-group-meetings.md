## 分组审议发生分歧时谁应报告，两个组能否联组并由副委员长主持？

模块 `CnLaw.Semantics.Constitutional.NpcscRules.GroupMeetings` · 命名空间 `CnLaw.Semantics.NpcscRules.GroupMeetings` · `cn_02_012`

[《中华人民共和国全国人民代表大会常务委员会议事规则》第12至14条](https://www.hmo.gov.cn/2026/08/21/ARTIN8oeMqeizcyhnc952f5I260821.shtml)于2022年6月24日第二次修正，[修改决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3516462.html)自6月25日起施行。2026年12月26日将上述官方全文逐款与固定语料比对，所引文字一致。语料目录为 `corpus/national/cn_02_012/articles`。

分组审议中有重大意见分歧或者其他重要情况，召集人应当及时向秘书长报告。普通分歧本身不足以触发这项义务。核对履行时，只计召集人向秘书长所作的报告。仍在办理、尚不能判断是否漏报时，报告事实留待核实。

例如，出现重大意见分歧后，召集人已向秘书长报告，但及时性待查。此时报告义务已发生，是否履行到位仍待核。另经确认需要联组，第一组和第二组拟联合召开，副委员长获委员长委托主持，方案满足所查三项。若仅有第一组重复登记，组数不足。即使这两个组就是全部组，副委员长主持仍须委员长委托。其他条件已满足时，确认未委托则方案缺少主持依据，委托待查则结论待定。

| 条款 | 输入和判断 | 定理 |
| --- | --- | --- |
| 12 | 全体、分组均须安排。联组另查需要，分歧不自动证明需要。 | `meeting_basis` |
| 13.1 | 以委员长会议确定的召集人名单和当次轮值表核对主持人。即使名单缺失，已知轮值不符仍可否定。 | `rotation_iff`、`wrong_turn` |
| 13.2 | 重大意见分歧、其他重要情况任一即可。单独输出报告义务和履行缺口，后者成立表示应报而未报或迟报。 | `report_gap_iff`、`report_pending` |
| 13.3 | 核对办事机构拟订、报秘书长审定、定期调整。拟订与报审用同一事件流序号，同日可先后进行。 | `roster_iff` |
| 14.1–2 | 各组联合另核是否全体联合。分别联合逐场去重，至少两组。委员长本人主持无需委托，副委员长须获委托。 | `all_chair_iff`、`separate_vice_iff`、`single_group_fails`、`missing_groups`、`vice_pending`、`joint_plan_status` |

### 复现

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_012 --articles 12,13,14
lake env lean CnLaw/Semantics/Constitutional/NpcscRules/GroupMeetings.lean
```

模块末尾的 `example` 列出预期结果。将 `plan [1,2] .established` 的组号换成 `[1,1]` 而保留肯定结论，证明会失败。组号列表须对应一场会议的完整记录，缺失用 `none`。重大、重要、及时、定期、轮值安排及需要均由外部认定。模型不指定轮值周期，不判断决议效力或推导救济。
