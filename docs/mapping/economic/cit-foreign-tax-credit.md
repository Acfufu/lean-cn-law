---

## 境外所得税抵免，先用当年额度还是先补以前年度？

[《中华人民共和国企业所得税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193018/content.html)（`cn_05_040`，2018-12-29 第二次修正并施行）第23、24条。按[财税〔2009〕125号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5203574/content.html)第九项所述据实抵免，限额归集及间接持股认定须结合[财税〔2017〕84号](https://shanxi.chinatax.gov.cn/zcfg/detail/sx-11400-3815-1697969)另核。

模块 `CnLaw.Semantics.Economic.EnterpriseIncomeTax.ForeignCredit`，命名空间 `CnLaw.Semantics.EnterpriseIncomeTax.ForeignCredit`。

当年的抵免限额为100分，企业直接缴纳60分，另有符合条件的间接负担39分。同一限额下，即使以前年度还剩15分没有抵补，本年也最多补1分。若这笔余额来自五个纳税年度前，仍可用这1分。来自六个年度前就不可用。

| 条款 | 场景与判断 | 定理 |
|---|---|---|
| 23 第1、2项 | 对已核为来源于且发生在境外的应税所得，已有符合规定的境外完税事实。居民可进入限额审查。非居民还须设有境内机构、场所且与该所得有实际联系。若身份未定而两个附加条件均成立，两种身份的结论相同。 | `direct_yes`, `direct_no`, `direct_pending` |
| 24 | 仅核居民企业从外国企业分得的境外权益性投资收益。直接或间接控制有一个成立即满足控制条件。另一种控制待核不改变结果。只归集外国企业实缴税中由该收益实际负担的部分。 | `indirect_yes`, `indirect_no`, `indirect_pending` |
| 23，结合24 | 当年直接税额与间接负担合用一个限额。新超额和旧额抵补分列。只有第1至5个后续纳税年度、旧额为正且当年抵免后仍有余额，才有正的可抵补额。 | `current_and_excess`, `prior_in_window`, `prior_outside`, `prior_positive`, `shared_ceiling`, `last_year_fen` |

资格按确认、否定、待核分开。金额计算单独接受已核定的非负整数分，不能把待核税额当零。假定足额使用、只有一笔旧额，纳税年度间隔由外部核定，0代表同一年度。未计算所得来源、持股层级、分摊额、限额本身、多笔余额次序、简易办法或协定待遇。
