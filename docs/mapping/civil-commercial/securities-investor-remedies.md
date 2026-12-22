## 投资者保护中的拒售、举证与代表诉讼

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesInvestorProtection.DisputeRemedies`，命名空间 `CnLaw.Semantics.SecuritiesInvestorProtection.DisputeRemedies`。

[《中华人民共和国证券法》第六章](https://www.csrc.gov.cn/fujian/c105584/c1288028/content.shtml)（`cn_03_013`）所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=1&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效，2019-12-28 修订公布，2020-03-01 施行。2026-12-19 检索未见 2026-08-28 后通过的新修订或废止决定。

| 条款 | 适用条件与结果 | 定理 |
| --- | --- | --- |
| 88(2) | 购买证券或接受服务时，投资者拒绝提供信息或以其他方式未按证券公司明示要求提供信息，任一已确认即触发告知后果和按规定拒售或拒绝服务的共同义务。只查触发，未查履行。 | `securities_refusal_status` |
| 89(2) | 普通投资者与证券公司发生纠纷，证券公司即负举证义务。行为合规及不存在误导、欺诈等情形须一并证明。任一项已认定不能证明即触发相应赔偿。仅证明合规、另一项待核时赔偿待核。 | `securities_proof_burden`、`securities_proof_failure` |
| 90(3) | 公开征集股东权利，直接或变相有偿任一成立即触及禁令。两者均排除才否定该项。未判断损失或赔偿。 | `securities_solicitation_status` |
| 92(3) | 发行人未按期兑付债券本息时，债券受托管理人可以接受全部或部分持有人的委托。以自己名义代表相应持有人提起或参加民事诉讼或清算程序，还查该范围的委托是否已接受。接受情况未明时，代表条件待核。 | `securities_trustee_acceptance`、`securities_trustee_representation`、`securities_partial_mandate_pending` |
| 94(1) 后句 | 在第 89 条所查双方发生纠纷的基础上，还须属于证券业务纠纷且普通投资者请求调解，证券公司才受本句不得拒绝的约束。尚无请求时举证义务仍在。 | `securities_mediation_status`、`securities_proof_without_request` |
| 95(3) | 投资者保护机构首次参加诉讼，按有效委托的投资者去重计数。“以上”含本数，49 名不足，50、51 名达到。人数单列，主体或程序未核实仍不能判定机构能否代表。 | `securities_initial_threshold`、`securities_initial_authority`、`securities_fifty_boundary` |
| 95(3) | 代登记还须证券登记结算机构确认权利人，且该人没有明确退出。适用范围已确认时，人数缺失仍可因明确退出或明确未获确认排除该人，其余待核。个人退出不改首次人数判断。 | `securities_registration_status`、`securities_missing_count`、`securities_individual_exit` |

身份、程序、证明评价和个案事实由外部核定。主体或场景不符、未明或有冲突时，输入范围待核，个案结论未定。范围内仅否定所查依据，不推断免责。第 92 条按所查委托分别输入，部分委托不能证明已获全体委托。

第 95 条的程序背景见[最高人民法院关于证券纠纷代表人诉讼若干问题的规定](https://www.court.gov.cn/zixun/xiangqing/245501.html)第 32、34、36 条（第 42 条规定自 2020-07-31 施行）。公告期间的有效特别授权及退出声明效力由外部核定。已依法视为同意与退出事实尚未核清须分开输入。模型不计算退出期限，也不把诉中授权人数降至 50 名以下当作重新审查首次资格的事实。
