## 上市公司收购中，公告和发出要约分别在何时成为义务？

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesLaw.TakeoverOffers`，命名空间 `CnLaw.Semantics.SecuritiesLaw.TakeoverOffers`。

[《中华人民共和国证券法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)（cn_03_013）于2019-12-28修订公布，2020-03-01施行。所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。2026-12-19检索，未检出2026-08-28后通过的修废决定。[2026-11-06修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

收购人已向两处书面报告，能否在公告前履行协议？第71条仍禁止履行。即使公告迟至第4日，公告后该禁令也不再阻却履行，迟延的事实仍在。协议公告与第66条的收购报告书公告分别核验。

| 条款 | 从事实到结论 | 证明 |
|---|---|---|
| 71(2) | 从达成协议起，分别核对向国务院证券监督管理机构和证券交易所书面报告及公告的完成时间。当天记0，第2、3日均在三日内，第4日逾期。任一步已迟即否定整体按期，否则缺记录待核。起算和顺延外核。 | `takeover_disclosure_clock` `takeover_disclosure_complete` `takeover_disclosure_late` `takeover_notice_neighbors` |
| 71(3) | 在拟履行时查协议是否已经公告。先后不明则待核，公告后仍须另查其他履行条件。 | `takeover_performance_order` |
| 73(1) | 协议收购人单独或共同收购的去重股数，以已发行有表决权股份为分母。达到含30%，继续收购且无规定豁免才须向所有股东发出全部或部分要约。每10k股比较3k股及上下各1股，k为正整数。 | `takeover_offer_required` `takeover_offer_excluded` `takeover_thirty_neighbors` |
| 73(1) | 分母为0或分子超过分母，整项待核。比例缺失时，已确认停止收购或豁免仍足以排除本款触发。 | `takeover_invalid_counts` `takeover_missing_counts` |
| 66(1), 73(2) | 依第65条发出要约或依第73条第1款转为要约收购，均须公告收购报告书。仅有应发义务不能证明已发。只核这两条路径，不确定公告相对发出要约的具体时点。 | `takeover_report_routes` `takeover_duty_before_issue` |
| 65(2) | 部分要约须预先约定比例收购。股东承诺出售数严格超过预定数才触发。对任意正预定数核验少1股、相等、多1股。预定数为0或缺数时，部分要约的超额判断待核，约定义务仍单列。 | `takeover_partial_clause` `takeover_excess_unknown` `takeover_partial_excess` `takeover_partial_neighbors` |
| 68(1) | 承诺期内禁止撤销。需要变更时须及时公告并列明具体事项。没有变更需要也可能仍禁止撤销。 | `takeover_revocation_notice` |
| 69(1)–(2) | 同一要约下逐对比较。不同种类股份允许不同条件，同类股份条件不同则违反同类平等要求。条件相同时，即使种类待核也能排除这一差别。 | `takeover_class_comparison` |

主体或场景未确认或不符，返回未决。证据冲突的事实按未核定录入。否定只限所查条件。豁免资格、交易归属、股份种类和公告事实均须外核。本专题不审报告书内容、变更禁项、零股分配或其他交易限制。上述对照没有证明法律缺陷。
