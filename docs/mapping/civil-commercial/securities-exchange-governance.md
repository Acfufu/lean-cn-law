## 证券交易所的设立、组织与集中交易准入

模块 `CnLaw.Semantics.CivilCommercial.ExchangeGovernance.OrganizationAndAccess`，命名空间 `CnLaw.Semantics.ExchangeGovernance`。

[《中华人民共和国证券法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)（cn_03_013）于 2019-12-28 修订公布，2020-03-01 施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)列为现行有效。2026-12-19 检索未见 2026-08-28 后通过的修废决定，[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。市场监管总局所载下列款文与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 96(2) | 证券交易所、国务院批准的其他全国性证券交易场所，分查国务院对设立、变更、解散的决定。有设立决定不能证明国务院已决定变更。场所无法归类时三项均待核。 | `secex_decision_scope` |
| 99(2) | 设立时先查章程是否制定。已制定或已修改，再查该次行为是否经国务院证券监督管理机构批准。即使国务院已决定设立，章程仍可能未经批准。修改时不重查设立。 | `secex_charter_checks`、`secex_independent_authorities` |
| 100 | 交易所查名称是否漏标法定字样，其他单位或个人查是否使用该名称或近似名称。仅使用近似名称也触发后者。身份不明时两项均待核。 | `secex_naming_by_identity` |
| 101(2) | 只查会员制交易所。会员共同享有权益，在交易所存续期间向会员分配财产积累仍受禁止。已知有此分配而存续状态不明，结论待核。 | `secex_distribution_cases` |
| 102(1) | 会员制交易所须同时设理事会和监事会。已知缺一，即使另一项未查明也不满足要求。 | `secex_board_pair` |
| 102(2) | 总经理名额不限于会员制。0、1、2 人中仅 1 人符合，名额未知时仍分查任命、免职是否由国务院证券监督管理机构作出。 | `secex_manager_checks`、`secex_manager_neighbors` |
| 105 | 拟进入交易所参与集中交易时，分别查参与者是否欠缺前句要求的会员资格和交易所是否不得允许该参与方式。会员制未明，非会员直接参与股票集中交易，前项待核、后项成立。换为非股票，后项不成立。 | `secex_participant_limit`、`secex_exchange_limit`、`secex_nonmember_split` |

输入按同一场所和相应事项核定。证据矛盾归入待核，缺少事件记录不推定未履行。交易所身份、近似名称、任免机关和直接参与等事实由外部核实。不适用的检查项保留未定。只核表列问题，不判断处罚、解散后财产分配或交易许可。

[《证券交易所管理办法》](https://www.csrc.gov.cn/csrc/c106256/c1653990/content.shtml)第37条另对参与集中交易提出会员要求，文字未限会员制交易所。依第95条和[证监会第192号令](https://www.csrc.gov.cn/csrc/c101834/c1496641/content.shtml)，该版自 2021-10-30 公布之日起施行。因此，第105条前句未命中仍须另查规章。此处仅说明衔接，未将规章纳入证明或登记。
