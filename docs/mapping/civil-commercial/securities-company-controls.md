## 证券公司按期申领许可证后能否立即经营？

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesCompany.BusinessControls`，命名空间 `CnLaw.Semantics.SecuritiesCompany.BusinessControls`。

[《中华人民共和国证券法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212252/content.html)（`cn_03_013`）于2019-12-28修订公布，2020-03-01施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)列为现行有效。2026-12-19检索未见2026-08-28后通过的新修订或废止决定。[2026-11-06修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。经网页工具逐字核对国家税务总局全文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 118(2) | 任何单位和个人未经国务院证券监督管理机构批准，以证券公司名义开展证券业务，才命中本款禁令。只用名义、未开展业务时不命中。 | `securities_name_ban_cases` |
| 119(3) | 已向该机构申请经营证券业务许可证的，从领取营业执照起核算。“十五日内”含本数，第14、15日合限，第16日逾期，缺日数待核。 | `securities_filing_day_cases`、`securities_filing_missing`、`securities_filing_endpoints` |
| 119(3)、120(1)第5项及引句 | 第15日按期申请，未领证即经营仍命中禁令。经营融资融券须持证且该项获核准，其他业务核准不能代替。 | `securities_unlicensed_cases`、`securities_margin_entry_cases`、`securities_timely_but_unlicensed` |
| 123(2) | 股东或股东的关联人任一关系成立即纳入。对该对象，客户身份、融资融券属性、符合规定全部成立才解除该笔融资禁令。任一明确为否仍禁止，其余待核。另行担保仍禁止。 | `securities_related_recipient`、`securities_related_exclusion`、`securities_separate_guarantee`、`securities_related_outside` |
| 128(2) | 经纪、承销、自营、做市、资产管理任意两类不同业务须分办。类别不明时义务待核，已知未混合仍可排除这次混合操作。同类只排除跨类组合。 | `securities_business_pairs`、`securities_business_missing`、`securities_separation_outside` |
| 129(3) | 即使自营与其他列明业务没有混合，借出本公司自营账户给他人使用仍命中禁令。 | `securities_account_cases`、`securities_unmixed_account_loan` |

每项判断分别核同一主体和事项。除第118条外，主体不符或身份未核均返回未定。证据矛盾时对相应事实输入未定。日数由外部核定起算、顺延及先后关系，缺值不代表未申请。模型只查表列条件，不判整体合法性、处罚或其他款项。

[《证券公司融资融券业务管理办法》](https://www.csrc.gov.cn/csrc/c106256/c1654005/content.shtml)第12条第2、4款另有限制信用账户开立及界定股东范围的规定。依第53条，该办法自2015-07-01公布之日起施行。办理时须另核适用规则，不把公司的关联人与股东的关联人等同。模型不推定开户资格，也不判断某项担保是否属于融资融券交易的一部分。
