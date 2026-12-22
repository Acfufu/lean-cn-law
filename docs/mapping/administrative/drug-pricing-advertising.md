## 药品定价、购销与广告发布

模块 `CnLaw.Semantics.Administrative.DrugAdministration.PricingAndAdvertising`，命名空间 `CnLaw.Semantics.DrugAdministration.PricingAndAdvertising`。

[《中华人民共和国药品管理法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html)（`cn_04_007`）于[2019-08-26 修订公布，2019-12-01 施行](https://wb.flk.npc.gov.cn/flfg/PDF/fbb725e9ab904c55b3d46cb9085bf8ed.pdf#page=1)。2026-12-19 核对市场监管总局正文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/药品管理法` 一致。检索 2026-08-28 以后的修改决定，未发现另有通过的新版本。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 85(1–2) | 市场调节价决定第1款定价原则及合理价格供药义务是否触发。即使不实行市场调节价，第2款仍分别查是否未制定、未标明零售价。 | `drug_pricing_routes` |
| 86(1) | 向药品价格主管部门依法提供实际购销价格和购销数量缺一即有缺口。已提供价格而数量待核，结果待核。两项齐全也不推断其他资料齐全。 | `drug_price_data_gap` |
| 87(1) | 医疗机构向患者提供所用药品价格清单和按规定如实公示常用药品价格分别核查。即使第86条两项已报且已给清单，未公示仍单独显示缺漏。 | `drug_disclosure_independent`, `drug_medical_reporting_channels` |
| 88(1) | 同一笔药品购销中的利益往来，给予或收受任一成立，且利益属回扣或其他不正当利益，即满足行为与利益条件。每条记录限一次单向转移的一项利益。若同一方同时被记为给付方和收受方，或同一利益同时被记为回扣和回扣以外的不正当利益，保留要件结果，主体结论待核。 | `drug_trade_benefit`, `drug_trade_consistency` |
| 89(1) | 核对广告主所在地省级人民政府确定的广告审查机关在发布前的批准。药品广告未经批准即禁止发布，实际发布才触及该禁令。批准待核且已发布时，两项均待核。 | `drug_ad_release_stages`, `drug_ad_no_prior_approval` |
| 90(2) | 同一药品广告表述须涉及功效或安全性，并构成断言或保证。即使输入已批准，安全性保证仍命中内容禁令。 | `drug_claim_elements`, `drug_claim_excluded`, `drug_approval_content_separate` |
| 90(3) | 非药品广告涉及药品宣传即命中本款。已有此类宣传但广告类别待核时，结果待核。 | `drug_promotion_class` |

第85、86条和第88条第1款逐款列出药品上市许可持有人、药品生产企业、药品经营企业和医疗机构。任一身份确认即可。无一身份确认时，或第87条主体未确认为医疗机构时，模型不作结论。同一事实未查清或证据矛盾时填未定。必要条件已否或备选条件之一已成立时，其他未知项不妨碍该组判断。

身份、履行情况、利益性质、有效批准和广告表述均由外部核实。已批准广告含安全性保证是合成检验场景。模型不判处罚或发布许可，不评价暴利等行为、合理用药管理、第88条第2款、第90条第1款及第2款推荐证明部分。
