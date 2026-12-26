## When does removing overvotes conceal an excess ballot count?

Module `CnLaw.Semantics.Constitutional.Election.BallotCount`, namespace `CnLaw.Semantics.Constitutional.Election.BallotCount`.

[Electoral Law of the People's Republic of China for the National People's Congress and Local People's Congresses at All Levels](https://www.gjxfj.gov.cn/2020-10/17/c_139960643.htm) (cn_02_002), seventh amendment of 17 October 2020, [effective 18 October](https://www.court.gov.cn/xinshidai/xiangqing/263741.html). [Article 44, both paragraphs, Gazette p. 821](https://wb.flk.npc.gov.cn/flfg/PDF/806564dfba8d4e23bf132d25a01035fe.pdf#page=6).

Two voters, two seats and three confirmed ballots with 2, 1 and 3 selections. The third ballot is void. Three ballots exceed two voters, but counting only the two remaining ballots hides the excess. Classification can come first if the original count is preserved. Neither paragraph prescribes an order. In light of the reconciliation in Article 43 and the separate tests in Article 44, the model counts all ballots cast, including overvotes. The filtered count serves as a comparison.

| Paragraph and projection | Test | Theorems |
| --- | --- | --- |
| 1, `totalProjection` | The election fails this test only when ballots cast T exceed voters P. Equality passes. | `total_boundary` |
| 2, `paperProjection` | A ballot is void in full only if its selections exceed seats S under this test. Retained K and discarded D satisfy T = K + D regardless of order. | `paper_boundary`, `classification`, `partition_count`, `reorder` |
| 1–2 | A miss occurs exactly when K ≤ P < T, equivalently 0 < T − P ≤ D. If K > P the original count also fails. Starting with K retained ballots and K ≤ P, the first miss takes P − K + 1 additional overvotes, even with different numbers of selections. | `missed_iff`, `lost_margin`, `still_excess`, `batch_miss`, `first_miss` |
| 1–2 | Adding one overvote at equality reverses the original outcome. Even given P and S, the retained sequence cannot always recover that outcome. | `same_record`, `no_reconstruction`, `lost_paper_pair` |
| 2, 1 | Retained selections total at most S × K and, if the original count passes, at most S × P. With two voters and two seats, three ballots selecting one each fit capacity but exceed turnout. Two ballots selecting 2 and 3 pass the count with one void ballot. | `kept_capacity`, `turnout_capacity`, `separate_limits` |
| 1–2 | If T ≤ P and the minimum selections required by the ranking fit the retained total, the aggregate bound in `Procedure.capacity` follows. A candidate still needs at most P votes and fewer than P if someone ranks higher. This does not establish feasibility. | `ranking_capacity` |
| 1–2 | For one seat, two candidates and no write-ins, let A, B, N and D count ballots choosing only A, only B, neither and both. The excess is missed exactly when A + B + N ≤ P < A + B + N + D. | `four_counts`, `four_missed` |
| 1–2 | `reviewTotal` awaits turnout and a complete batch. An unreadable ballot still counts if cast. `reviewPaper` awaits known selections and a positive seat count. A confirmed zero differs from an unreadable ballot. | `pending`, `independent_checks` |

Each check independently passes, fails or awaits facts. Arithmetic includes zero. Verify the batch, turnout, positive seats and marks for one election. Keep rounds separate and distinguish turnout from registration and seats from candidate count. Other choices, abstentions and proxy facts under Articles 41–42 require separate verification. Neither paragraph states an exception. Other grounds of invalidity, Article 45 turnout and election thresholds and Article 46 confirmation remain outside scope. See [single seat](single-seat-election.md) and [ranking capacity](election-procedure.md).

The [single-seat comparison](../../../../CnLaw/Examples/ElectionBallotCount.lean) specializes these counts to the existing Papers type. Its single_counts identifies T with cast and D with both. Its single_excess applies excess_iff only for a positive electorate of at least P.
