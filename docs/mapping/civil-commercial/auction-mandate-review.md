## 《中华人民共和国拍卖法》委托材料、核实与鉴定

模块 `CnLaw.Semantics.CivilCommercial.Auction.MandateReview`，命名空间 `CnLaw.Semantics.Auction.MandateReview`。

[市场监管总局全文](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html)第41至43条与 `cn_03_011` 固定版一致。原法1997-01-01施行，[第二次修正决定](https://auc.mofcom.gov.cn/auc_new/news/xwfb/2015/4/1431675702452.htm)于2015-04-24公布施行。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 41 | 身份证明必交。按拍卖人要求提交证明时，所有权或依法处分证明任一即可。其他要求的资料须逐件提交。明确缺一项即不齐，是否要求待核且两证都缺、其余材料齐全时则待核。 | `complete_file_iff`、`incomplete_file_iff`、`submission_boundaries` |
| 42 | 拍卖人须核实委托人实交的全部有关材料，包括多交的一份证明和未要求但已交的有关资料。漏核一件即有缺口。未提交的材料不算漏核。仅有口头约定或未签约，接受委托后即欠缺书面签约，未接受时不触发，接受待核时保留待核。 | `verification_gap_iff`、`verification_clear_iff`、`verification_by_field`、`writing_gap_cases`、`extra_proof_unchecked`、`additional_item_cases` |
| 43.1 | 拍卖人认为有必要时可以鉴定，仍可不行使。必要性待核时保留许可待核。 | `appraisal_options` |
| 43.2 | 鉴定结论与委托拍卖合同所载状况不符，拍卖人可要求变更或解除。相符或确定缺一侧时本款不提供依据。其余不能比较的情形待核。 | `remedies_known`、`remedies_missing`、`remedies_pending`、`appraisal_boundaries` |

限同一物品或财产权利的拍卖委托。第41条按拍卖人要求修饰证明和其他资料理解。清单不明须留待查项。交齐仍可漏核，缺交也可能实交的均已核实。核实不以接受为前提。书面签约有缺口或事前未认定鉴定必要，均不单独排除比对。标的状况由外部同义归并，编号只比相等。不推断合同效力或合同自动变更、解除。

第42条同款两句分别核对。即使是否接受委托尚待查明，首句仍要求核实实交的有关材料。已确定漏核一件时，其他材料待查不影响漏核判断。第二句以接受委托为签订书面合同的前提。

例如，委托人交了身份证明和拍卖人要求的所有权证明，后者已核实，无其他材料要求或提交。三种情况下材料都已交齐。身份证明明确未核实时有漏核，是否核实尚不清楚时漏核待查，已核实时无漏核。
