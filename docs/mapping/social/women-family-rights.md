---

## 妇女的家庭财产权、监护与抚养

模块 `CnLaw.Semantics.Social.WomenFamilyRights.PropertyAndChildren`，命名空间 `CnLaw.Semantics.Social.WomenFamilyRights.PropertyAndChildren`。

[《中华人民共和国妇女权益保障法》](https://gzca.miit.gov.cn/zwgk/zcwj/zcfg/art/2022/art_47b4c78a8f52484587e1b198c52fa909.html)（`cn_06_007`）于[2022-10-30 修订公布，2023-01-01 施行](https://wb.flk.npc.gov.cn/flfg/PDF/7beea84685184f02979044b09caf7844.pdf#page=1)。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23)列有该版。2026-12-19 检索，未发现 2026-08-28 后通过的新修订。下列引文所在款与固定镜像 `lexifina/china-law@8cfb75cf/法律/妇女权益保障法` 一致。

| 条款 | 核验场景与边界 | 定理 |
| --- | --- | --- |
| 55(2) | 申请本款不动产登记即触发列明义务。登记簿已列全享有权利的家庭成员，权属证书漏列一人，仍有缺漏。 | `rural_listing_gap` |
| 55(2) | 征收补偿安置或征用补偿协议须列入享有相关权益的妇女并记载权益内容。已列名而内容未核时，前一项无缺漏，后一项待核。 | `rural_compensation_gaps` |
| 58(2) | 对丧偶妇女依法处分本人继承的财产，分别核查处分是否受保护、组织或个人是否干涉该处分。干涉未核不影响已确认的处分权。 | `widow_protected_act` |
| 59 | 丧偶儿媳对公婆尽主要赡养义务即具第一顺序资格。子女代位继承只影响两者是否并存。身份不符或未核时，两项均未决。 | `widow_rank_independent`、`widow_relation_unconfirmed` |
| 58(2), 59 | 即使上述资格和代位继承并存，仍须查明她是否继承了拟处分的具体财产。 | `widow_rank_before_disposition` |
| 66(2) | 女方要求在权属证书上署名，两类财产均须夫妻共同所有。只有动产还须能联名登记。仅核署名请求权，不判断更正或异议登记。 | `spousal_name_scope`、`spousal_name_asset_split` |
| 70(2) | 对未成年子女，父亲死亡、无监护能力或因其他情形不能担任监护人，任一成立即禁止干涉母亲监护权。其他情形须核实不能担任。 | `maternal_guardian_bar` |
| 71 | 离婚处理未成年子女抚养问题时，女方丧失生育能力并提出抚养要求，还须符合最有利于未成年子女的条件，才应优先考虑该要求。 | `maternal_priority_limits` |
| 70(2), 71 | 父亲无监护能力时，母亲的监护权受保护。其余抚养要件已满足但子女利益未核时，优先考虑仍未决。 | `maternal_guardianship_vs_priority` |

每次只核同一事件和对象。事实未核或证据冲突时，该事实记为未决。其他事实已足以决定结果的，仍可作出判断。否定只针对所问条件，不能据此推定允许干涉。主要赡养、依法处分及子女利益由外部核定。模型不分配遗产，也不决定子女由谁直接抚养。
