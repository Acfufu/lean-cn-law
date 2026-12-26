## 剔除超选票后，何时会漏掉整次选举的张数超额？

模块 `CnLaw.Semantics.Constitutional.Election.BallotCount`，命名空间 `CnLaw.Semantics.Constitutional.Election.BallotCount`。

[《中华人民共和国全国人民代表大会和地方各级人民代表大会选举法》](https://www.gjxfj.gov.cn/2020-10/17/c_139960643.htm)（cn_02_002）2020-10-17 第七次修正，[次日施行](https://www.court.gov.cn/xinshidai/xiangqing/263741.html)。[第44条两款原文，公报第821页](https://wb.flk.npc.gov.cn/flfg/PDF/806564dfba8d4e23bf132d25a01035fe.pdf#page=6)。

2 人投票，应选 2 人。若确认投入的三张票分别选了 2、1、3 人，第三张作废。按原数核，3 张超过 2 人。若用剩下的 2 张核，就会漏报。先分类仍可保留原张数，两款没有指定清点顺序。结合第43条的核对对象及第44条两款的分工，这里把已投入的超选票计入原数。筛后替代只作差异测试。

| 款及投影 | 判定与证据 | 定理 |
| --- | --- | --- |
| 1，`totalProjection` | 每次选举，原张数 T 超过投票人数 P 才无效，相等也通过。 | `total_boundary` |
| 2，`paperProjection` | 每一选票所选人数超过规定应选人数 S 才整张作废。保留 K 张，超选 D 张，T = K + D，重排不改变汇总。 | `paper_boundary`、`classification`、`partition_count`、`reorder` |
| 1、2 | 漏报恰在 K ≤ P < T，即 0 < T − P ≤ D。若 K > P，原数必超。起初 K 张都未超选且 K ≤ P，再加的票若都超选，达到 P − K + 1 张即开始漏报，所选人数可以不同。 | `missed_iff`、`lost_margin`、`still_excess`、`batch_miss`、`first_miss` |
| 1、2 | 原数恰等于人数时，追加一张超选票翻转原判。即使已知 P、S，保留序列也无法总是恢复原判。 | `same_record`、`no_reconstruction`、`lost_paper_pair` |
| 2、1 | 保留票所选总人次至多 S × K。原数通过时至多 S × P，反向不成立。2 人选 2 席，三张各选一人未超人次容量，却超张数。两张分别选 2、3 人则总量通过但一张作废。 | `kept_capacity`、`turnout_capacity`、`separate_limits` |
| 1、2 | 若 T ≤ P 且排名所需最低人次不超过保留票所选总人次，`Procedure.capacity` 的总人次条件成立。仍须核个人得票不超过 P，有人排名更高时须严格少于 P。不能据此断定排名可实现。 | `ranking_capacity` |
| 1、2 | 单席、两名候选人且无人另选他人时，仅选甲、仅选乙、皆未选、双选各有 A、B、N、D 张。漏报恰在 A + B + N ≤ P < A + B + N + D。 | `four_counts`、`four_missed` |
| 1、2 | `reviewTotal` 缺人数或原票范围则待核。已投但难辨的票仍占一张。`reviewPaper` 缺所选人数、名额不明或零席时待核。已核选零人与难辨有别。 | `pending`、`independent_checks` |

两项检查各自返回通过、未通过或待核。完整序列的算术对零值也定义。应用时须核同一次选举的范围、投票人数、正席数和票面。不得混合轮次、用登记人数代替投票人数或用候选人数代替名额。第41、42条另选、弃权及委托事实另核。两款无明文但书。不处理其他废票原因、第45条参投与当选门槛或第46条结果确认。参见[单席模型](single-seat-election.md)和[排名容量](election-procedure.md)。

[单席对照示例](../../../CnLaw/Examples/ElectionBallotCount.lean)接入原有的 Papers 类型。single_counts 证明原数等于 cast，超选张数等于 both。single_excess 在全体人数为正且不少于 P 时用 excess_iff 对照原数检查。
