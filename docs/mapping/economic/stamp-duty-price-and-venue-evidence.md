## 印花税替代计价的金额来源与免税、申报证据边界

[《中华人民共和国印花税法》](https://jiangsu.chinatax.gov.cn/art/2021/6/10/art_23636_1288.html)（2022-07-01 起施行的版本，`cn_05_063`）

模块与命名空间均为 `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence`。

实际结算无法确定，政府定价口径和市场口径都有金额。怎样检验程序选对了金额？相对方资格、书立地或境内代理人待查时，又能排除哪些结论？

对每个输出金额追溯计价顺位，并用两个不同金额验证定价规则选取。再给出两类免税凭证、境内申报地点与境外扣缴分流的排除条件，防止把待查一律当成不符合。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenue.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第6条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L14) | 结算与后备金额 | 输出某金额须来自已知结算，或确认结算不能确定后按已核实的定价规则取得。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.settlement_amount_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L21) | 两种后备金额不同 | 政府定价或指导价依法适用时取相应金额，不适用时取市价，适用性待查时两者都不能选。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.different_prices_distinguish_control` |
| [第7条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L29) | 证券交易计价 | 按前一交易日收盘价确定金额，只有确认无收盘价才取面值对应金额。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.securities_amount_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L34) | 医疗采购免税 | 机构资格或采购方身份被排除即可。若只看标的，须同时排除药品和卫生材料。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.medical_excluded_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L40) | 核清卫生材料 | 合格机构采购非药品时，免税判断等于卫生材料的证据状态。药品已核实则不受该状态影响。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.supplies_after_medicine_check` |
| [第12条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L45) | 个人电子订单 | 个人身份、相对方的电子商务经营者身份、电子订单三者中有一项确定不符即可排除这项免税。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.electronic_order_excluded_iff` |
| [第13条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L50) | 排除候选申报地 | 不动产转移只看不动产所在地。其他情形下，单位看机构所在地，个人须同时排除书立地和居住地。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.domestic_venue_excluded_iff` |
| [第13条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L58) | 同一候选地两种凭证 | 该地已确认为个人居住地时，普通凭证可确认，转移不动产产权仍须独立看不动产所在地。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.residence_and_realty_diverge` |
| [第14条](../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L63) | 境外主体分流 | 查实无境内代理人才排除代理人扣缴，查实有境内代理人才排除自行申报。 | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.overseas_routes_excluded_iff` |

第6条限未列明金额的应税合同与产权转移书据。第7条限无转让价格的证券交易。外部核实书立时价格、过户登记时前一交易日、数量与整笔金额（分）。第12条只核第一款第七、八项，非营利性医疗卫生机构须依[财政部、税务总局公告2022年第22号](https://app.www.gov.cn/govdata/gov/202206/30/486707/article.html)第四部分核验批准或备案。第13、14条只核非证券凭证，境内主体身份及转移性质已知，境外主体另核申报地点。
