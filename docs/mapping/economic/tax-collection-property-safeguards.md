## 关联交易调整与欠税财产保障

模块 `CnLaw.Semantics.Economic.TaxCollection.PropertySafeguards`，命名空间 `CnLaw.Semantics.TaxCollection.PropertySafeguards`。

[《中华人民共和国税收征收管理法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html)（`cn_05_012`）按 2015-04-24 公布施行的[修正决定](https://slhp.ezhou.gov.cn/zwgk/zc/qt/202110/t20211022_434577.html)核对。所引主法文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/税收征收管理法` 一致。截至 2026-12-19，查到 2026-11-06 初审后[公开征求意见的修订草案](https://www.chinatax.gov.cn/chinatax/n810219/n810780/c5253346/content.html)，未查到新版通过。

| 条款 | 适用事实和结果 | 定理 |
| --- | --- | --- |
| 36 | 关联交易须按独立企业往来定价。即使没有减税效果，义务仍在。合理调整另须偏离定价且因此减少应税收入或所得额。否认偏离又确认由此减少时，调整权待核。 | `taxPricing_adjustment`, `taxPricing_duty` |
| 41 | 所指保全或强制执行权中，任一由法定税务机关以外的单位或个人行使即触发禁令。法定机关身份本身不能证明措施合法。 | `taxReserved_prohibition` |
| 46 | 欠税纳税人以自身财产设保，应向对应抵押权人或质权人说明。即使欠税未核，该权利人也可请求税务机关提供相关情况。 | `taxSecurity_disclosure`, `taxSecurity_inquiry` |
| 47 | 税务机关扣押须开收据，查封须开清单。分别判断义务与应开未开。两种措施都有而只开清单时，仍缺收据。 | `taxDocuments_receipt`, `taxDocuments_inventory`, `taxDocuments_actor` |
| 49 | 处分自身不动产或大额资产前须报告的欠税门槛为 50000 元。49999.99 元未达，50000 元和 50000.01 元均达到。金额未核且资产属于其一时，义务待核。 | `taxDebt_threshold`, `taxDisposal_duty`, `taxDisposal_missingAmount` |
| 49 | 义务成立时，首次报告与处分同时或在后均未满足要求。无时间证据且确定未报，构成漏报。否认报告却有时间记录，履行待核。能证明事前报告即可排除漏报。 | `taxDisposal_order`, `taxDisposal_noTime`, `taxDisposal_omission`, `taxDisposal_actor` |
| 50.2 | 税务机关依法行使代位权或撤销权，不因此免除尚未履行的纳税义务和应负法律责任。两者各自核定，责任未明不影响对已知未履行义务的判断。 | `taxNonRelease_effects`, `taxNonRelease_actor` |

[《中华人民共和国税收征收管理法实施细则》](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5195082/content.html)第 113 条规定自 2002-10-15 施行，采用 2016-02-06 修订文本。第 77 条限定欠税额，第 108 条明确含本数。金额以分计，大额资产另行认定。按已发生的处分核查，首次向税务机关报告的时点减去处分时点，负值才在先。时间记录本身可证明报告发生，前提是没有相反的明确证据。

第 36 条主体限企业或外国企业在中国境内设立的从事生产、经营的机构、场所。逐笔核实主体和因果关系。除第 41 条专门判断外部主体禁令外，所问主体资格不符或未核时，该主体的结论待定。第 46 条按对应担保权已设立判断，未判断登记效力或机关答复。第 50 条第 1 款转引旧《合同法》的问题已有全国审计记录，本次只以依法行权为外部事实，不判断行权条件、受偿或其他消灭事由。未触发不免除规则不能推出免责。
