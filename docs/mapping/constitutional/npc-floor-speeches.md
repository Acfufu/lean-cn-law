---

## 代表第二次发言能讲多久，获准延长后还能再讲一次吗？

模块与命名空间均为 `CnLaw.Semantics.Constitutional.AssemblyProcedure.FloorSpeeches`。

[《中华人民共和国全国人民代表大会议事规则》第55至58条，公报第397页](https://wb.flk.npc.gov.cn/flfg/PDF/6c66e14c2746400999c77f801eccf56f.pdf#page=7)于1989年4月4日通过，2021年3月11日修正。[主席令第七十四号](https://www.bjrd.gov.cn/zyfb/zt/13jqgrdschybjthdztbd/wjbg/202103/t20210312_2305616.html)公布的修改决定自2021年3月12日施行。本文限该修正版（`cn_02_014`）。

同一名代表在大会全体会议上临时第二次发言，即使获大会执行主席许可，讲到第301秒仍超过上限。在主席团会议上，代表团推选的代表就同一议题第二次发言可讲600秒。讲到601秒时，须核实会议主持人是否许可这段延长、延长幅度是否适当。两项都确认也不能据此取得第三次发言机会。

| 条款 | [模型](../../../CnLaw/Semantics/Constitutional/AssemblyProcedure/FloorSpeeches.lean)核对的问题 | 定理 |
| --- | --- | --- |
| 第55条 | 代表身份与全国人大会议属性共同决定保护范围。偏题不会使发言失去本条保护，表决也受保护。 | `protection_scope`、`protected_despite_departure` |
| 第56条 | 对发言，将代表身份、会议属性与未围绕会议确定议题三项合取。表决的偏题状态恒为否定。 | `departure_status`、`departure_iff` |
| 第57条第1、2款 | 全体会议每人按此前次数取600或300秒，均含端点。会前向秘书处报名和大会执行主席安排顺序分别核对。会中临时请求改核大会执行主席许可。类别不明时，结论相同才采纳，否则待核。超次或超时两路均否定。 | `plenary_status`、`plenary_iff`、`temporary_second`、`request_status`、`pending_request_iff` |
| 第58条第1句 | 主席团成员、代表团团长、代表团推选的代表按人、每次主席团会议、同一议题计次。三类身份任一成立即满足身份条件。输入该人该次会议的既往议题编号列表，其他议题不消耗本议题次数。两次的通常上限分别为900秒和600秒，均含端点。 | `other_topic`、`presidium_status`、`presidium_iff` |
| 第58条第2句 | 超过通常上限才核对主持人许可和延长幅度是否适当，延长只影响时长。超时须两项延长条件均成立。 | `no_third_turn`、`pending_extension` |

全体会议第二次发言300秒，代表未报名，大会执行主席未安排常规顺序，但已许可临时发言。按临时请求核对为成立，按常规请求为否定，类别待核时结论未定。改为301秒，两条路径均否定。全体会议按代表本人计次，模型不因换议题重新计次。

`protection` 分别返回保护和偏题状态。`requestReview` 与 `presidium` 只判断对应程序、次数和时长条件。事实分成立、否定、未定三态。代表团推选的代表在同次主席团会议就同一议题第二次发言601秒，主持人已许可但适当性待核时，结论未定。若明确不适当，许可也不足以满足延长条件。若已明确拒绝许可，即使适当性待核，延长条件也不满足。次数、整秒时长与议题同一性需先核定，不明时不能补零。模型不认定议题实质、会议处分、其他法律责任或延长的统一幅度。

复现时在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_014 --articles 55 56 57 58`，对照固定语料与六条抽取记录。运行 `lake env lean CnLaw/Semantics/Constitutional/AssemblyProcedure/FloorSpeeches.lean` 可核对定理和文内正反例。[定理登记](../../../data/semantic_coverage/npc-floor-speeches.json)按主要条号各记一次。

第57条第2款的抽取事项只写常规程序，完整引文还包括临时请求。临时许可由 `impromptu` 依后半句独立建模，不能从抽取事项单独推出。第57条第1款及第58条首句的“每人”由计数范围落实。第58条两句分别投影，主持人负责许可。原文与字段对照不能代替法学复核。
