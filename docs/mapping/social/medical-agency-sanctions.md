## 医保经办机构失职和骗取基金支出，分别触发哪些责任？

模块 `CnLaw.Semantics.Social.MedicalInsurance.AgencySanctions`，命名空间 `CnLaw.Semantics.MedicalInsurance.AgencySanctions`。

[医疗保障基金使用监督管理条例](https://jdjc.mof.gov.cn/fgzd/202206/t20220614_3817705.htm)第36、37条，国务院令第735号，2021年1月15日公布，2021年5月1日起施行。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 36 | 经办机构管理制度、经办职责或定期公开有任一法定缺失，触发责令改正和相关直接责任人员处分。不能仅凭失职认定骗取。 | `correction_iff`、`nonperformance_without_fraud` |
| 37 | 须查明通过本条所指方式骗取基金支出，分别核对退回、罚款和人员处分的共同事由与可计算的区间。 | `sanctions_iff`、`band_iff`、`unavailable_iff` |
| 第37条金额 | 按正数骗取金额的二至五倍取闭区间，两端随基数严格递增。骗取一分对应二至五分。金额缺失或报零需复核，不能按零罚款处理。 | `inclusive_endpoints`、`higher_base`、`one_fen_and_missing` |
| 法源定位 | 第36条三项与第37条分别定位。 | `provision_locations` |

仅限经办机构，按分计量。适用时间、行为认定、直接责任人员和金额均须外部核实。模型不将退回额并入罚款，也不选择具体裁量金额。
