## 证券承销中的签约、销售处置与期限

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesUnderwriting.Placement`，命名空间 `CnLaw.Semantics.SecuritiesUnderwriting.Placement`。

[《中华人民共和国证券法》](https://www.csrc.gov.cn/qinghai/c105502/c7422317/7422317/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf#page=7)（cn_03_013）于 2019-12-28 修订公布，2020-03-01 施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?body=&navbarId=3&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效。2026-12-19 检索未见 2026-08-28 后通过的新修订或废止决定，[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

下表按条、款、项定位。只核同一次发行、同一时点的事实。第 9 条公开发行分类由既有专题处理。发行人身份不符或未核时，签约义务和选任权均待核。第 26 条单独判断只查本句条件，第 27 条合并判断另查输入是否矛盾。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 26.1 | 发行人向不特定对象发行，且法律或行政法规要求证券公司承销，才触发本句签约义务。仅确认对象不特定、强制承销依据待核时，签约义务待核。 | `underwriting_contract_trigger` |
| 27 | 公开发行的发行人依法自主选择承销证券公司。即使第26条第1款的签约条件不成立，选任权仍可成立。若同时输入对象不特定和明确非公开，合并判断两项均待核。 | `underwriting_public_choice`、`underwriting_issuer_guard` |
| 28.1.1–28.1.7 | 逐项查当事人信息、证券及价格、期限及起止日期、付款、费用和结算、违约责任、其他规定事项。每项须覆盖该项全部内容。前六项齐备时，第七项未查明则待核，确认无其他适用要求则齐备。任一项明确缺漏即不齐备。 | `underwriting_contents_complete`、`underwriting_contents_missing` |
| 29.1 | 承销证券的证券公司须核查公开发行募集文件的真实性、准确性和完整性。发现虚假记载、误导性陈述或重大遗漏之一即禁售。销售情况待核时，立即停销与纠正待核，已销售时两项均触发。 | `underwriting_sales_ban`、`underwriting_sales_sequence` |
| 28–29 | 无法确认行为人是承销证券的证券公司时，协议内容与销售义务均待核。 | `underwriting_company_guard` |
| 30 | 对象不特定且聘请承销团才查组成。只有主承销证券公司、明确缺少参与承销证券公司时，两类角色不齐。 | `underwriting_syndicate_scope`、`underwriting_syndicate_roles` |
| 31.1 | “不得超过”包含上限。代销、包销均按核定日数比较，0、89、90 日未超，91 日超限，日数未知则待核。0 日只检验上限。 | `underwriting_duration_classification`、`underwriting_duration_endpoints` |
| 31.2 | 期内均须保证先售认购人。代销查为本公司预留，包销查同一批证券的预先购入及留存。仅预购、明确未留存时，包销这项禁令的违反不成立。未确认在期内时不评价自留。 | `underwriting_priority_modes`、`underwriting_priority_scope` |

承销方式、强制承销依据、具体协议各项内容和期限日数由外部核定。模型不计算起止日期，不判断协议是否签署、核查是否履行、文件瑕疵是否客观存在或是否应赔偿。第 26 条第 2、3 款和第 29 条第 2、3 款未建模。待核表示证据不足或不在本次判断范围内，不能据此认定法律存在空白。
