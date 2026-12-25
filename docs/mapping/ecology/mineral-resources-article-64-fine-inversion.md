## 矿产资源法第64条十万元临界点罚款上限倒挂与修法补丁

《中华人民共和国矿产资源法》 · cn_07_005 · 2024-11-08 修订通过、2025-07-01 施行 · 核对 2026-12-23

模块 `CnLaw.Semantics.Ecology.MineralResources.Article64FineInversion` · 命名空间 `CnLaw.Semantics.Ecology.MineralResources.Article64FineInversion`

| 条款 | 条件与边界 | 定理 |
| --- | --- | --- |
| 64(1) | 未取得采矿权开采矿产资源的：已采出矿产品且市场价值不低于 10,000,000 分（十万元）的，处市场价值三倍以上五倍以下罚款（临界点当档区间为 [30,000,000, 50,000,000] 分）；没有采出矿产品或市场价值不足 10,000,000 分的，并处十万元以上一百万元以下罚款（[10,000,000, 100,000,000] 分）；没有采出矿产品时市场价值输入参数不参与判定，其符号不作校验；市场价值为负数、是否已采出矿产品未定或违法未成立时均无区间结果；拒不停止违法行为的停业整顿资格触发成立，且负市值不污染该触发。 | `article64Paragraph1_established`, `article64Paragraph1_gates`, `article64Paragraph1_fine_characterization`, `article64Paragraph1_trigger_iff`, `article64Paragraph1_trigger_negated_iff` |
| 64(1) | 10,000,000 分（十万元）临界点罚款上限倒挂：99,999 元（9,999,900 分）罚款上限为 100,000,000 分，市值每增加一元跨过临界点、100,000 元（10,000,000 分）时上限反而为 50,000,000 分，下限由 10,000,000 分升至 30,000,000 分；凡市场价值落在 [10,000,000, 20,000,000) 分（[十万元, 二十万元)），罚款上限严格低于「没有采出矿产品」与「不足十万元」两档共用的固定档上限 100,000,000 分，自 20,000,000 分（二十万元）起倒挂消失、上限不低于 100,000,000 分；临界点当档许可罚款区间 [30,000,000, 50,000,000] 分严格包含于临界点以下一档的 [10,000,000, 100,000,000] 分。 | `article64P1CeilingFn_matches_low`, `article64P1CeilingFn_matches_high`, `article64P1_inversion_witness`, `article64P1_inversion_band`, `article64P1_recovery`, `article64P1_floor_step_at_threshold` |
| 64(1) | 修法候选补丁（非现行法）：把固定档边界由「不足十万元」调整为「不足二十万元」（对齐 1,000,000 元 ÷ 5），两档区间本身不变；补丁上限与下限函数随市场价值全称单调不减；补丁上限在二十万元处连续（199,999.99 元（19,999,999 分）与 200,000 元（20,000,000 分）同为 100,000,000 分，无上限缺口）；市值非负且不足十万元时补丁与原法上限、下限、罚款区间逐点一致；在倒挂区间 [10,000,000, 20,000,000) 分内补丁上限严格高于原法上限 5 × 市场价值。 | `article64P1PatchedCeilingFn_matches_low`, `article64P1PatchedCeilingFn_matches_high`, `article64P1PatchedCeilingFn_monotone`, `article64P1PatchedFloorFn_monotone`, `article64P1Patched_no_cliff_at_threshold`, `article64P1Patched_agrees_below_threshold`, `article64P1Patched_strict_improvement_in_band` |
| 64(2) | 超出采矿权登记的开采区域开采矿产资源的，依照前款规定处罚：罚款区间与第1款逐点一致（临界点当档 [30,000,000, 50,000,000] 分）；拒不停止违法行为的停业整顿资格触发成立；拒不停止违法行为且情节严重时原矿业权出让部门吊销其采矿许可证的资格不属于本专题结论。 | `article64Paragraph2_established`, `article64Paragraph2_fine_characterization`, `article64Paragraph2_trigger_iff` |
| 64(3) | 从事石油、天然气等矿产资源勘查活动，未在国务院自然资源主管部门规定的期限内依法取得采矿权进行开采的，依照本条第一款规定处罚：罚款区间与第1款逐点一致；停业整顿资格触发沿用第一款「拒不停止违法行为」的条件。 | `article64Paragraph3_fine_characterization`, `article64Paragraph3_trigger_iff`, `article64Paragraph3_trigger_negated_iff` |
| 64 | 在「违法行为成立」同一前提下，第2款、第3款经由引用（前款/第一款）的罚款区间与第1款逐点一致。 | `article64_tiers_identical_across_paragraphs` |

引文已对照仓库固定镜像的逐条规范层（CnLawNational.N.Ecology.S005）与 corpus/national/cn_07_005/articles/第064条.md 逐字核对；全法80条。本倒挂的点反例、倒挂区间 [10,000,000, 20,000,000) 分与补丁上限单调性已在 CnLaw/Findings/NationalSweepDiscoveries.lean 登记（mineral_art64_* 定理）；本专题不重证该登记的声明，而是在全区间模型上补齐倒挂区间与临界点下限跳变的全称刻画、补丁下限单调、补丁上限临界点连续、原边界以下与原法逐点一致与三款罚则区间一致性。罚款与市场价值以整数分计，档次含本数；市场价值为负数无区间结果；没有采出矿产品时市场价值输入参数不参与判定。责令停止违法行为与没收不属于结论；停业整顿只验证资格触发。待法学复核：矿产品市场价值核定口径、拒不停止违法行为的认定、本倒挂是否已由配套规章或执法裁量解决（Issue #447 社区检索未见回应本条档次倒挂的司法解释，复核意见已将恢复点更正为二十万元）。
