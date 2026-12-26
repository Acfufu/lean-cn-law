## 实施家暴和违反保护令分别触发哪些责任？

模块 `CnLaw.Semantics.Social.DomesticViolence.Liability`，命名空间 `CnLaw.Semantics.Social.DomesticViolence.Liability`。

[《中华人民共和国反家庭暴力法》](https://xxgk.jcgov.gov.cn/szfgzbm/jcsgaj/fdzdgknr_31177/fgwj_31187/202203/t20220321_1570738.shtml)（`cn_06_023`）于2015年12月27日通过，依第38条自2016年3月1日起施行。[2026年8月28日现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为2015年通过。两条均按固定语料2015-12-27版第一款核对。

| 法条 | 要核对的问题 | 定理 |
| --- | --- | --- |
| 第33条第一款 | 加害人实施家暴后，分别核对治安违法和犯罪构成。任一路径成立都要求实施家暴，未违反保护令仍可触发治安处罚。 | `violence_paths`、`any_violence_basis`、`violence_without_breach` |
| 第34条第一款前后两段 | 被申请人违反保护令，构成犯罪依法追究刑责，尚不构成犯罪法院应当训诫。犯罪待查时两项均待定。即便未实施新的家暴，已认定的非罪违反仍须训诫。 | `mandatory_paths`、`crime_excludes_others`、`pending_crime`、`breach_without_new_violence` |
| 第34条第一款后段 | 法院仅在非罪路径内按情节轻重裁量。任何一项裁量依据成立均伴随训诫义务，无须已完成训诫。情节待查不妨碍训诫，超限可直接排除对应方案。 | `fine_limit`、`detention_limit`、`discretion_requires_admonition`、`pending_fine` |

复现时打开模块末尾算例。假定被申请人违反保护令已确认、该违反不构成犯罪、情节支持所查方案。向 `orderBasis.expected` 依次传入成立、否定、成立、罚款金额（分）、拘留日数和所查类别。分别查罚款和拘留，100000分与16日得到成立、否定，100001分与15日得到否定、成立。两个上限均含本数。零仅用于测试上限，不据此认可零额处罚。情节须逐方案评价，未选择处罚也不免除训诫。

`violenceBasis.expected` 依次核对家暴事实、治安违法构成、该家暴是否构成犯罪和所查类别。两条的犯罪判断针对各自行为。[最高法规定第12条](https://www.court.gov.cn/fabu/xiangqing/366021.html)涉及违反保护令的入罪和其他犯罪，本模型不认定具体罪名、送达效力、合并处罚或救济。第34条抽取记录的例外字段标记非罪分流，摘要未单列情节轻重，全文及模型保留该条件。
