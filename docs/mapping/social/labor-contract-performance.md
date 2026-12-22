## 劳动合同效力变化后，谁继续履行、谁支付报酬？

模块 `CnLaw.Semantics.Social.LaborContractPerformance.ContinuityAndPay`，命名空间 `CnLaw.Semantics.Social.LaborContractPerformance.ContinuityAndPay`。

[《中华人民共和国劳动合同法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html)（cn_06_018），2012-12-28 修正公布，修正决定自 2013-07-01 施行。2026-12-19 核对北京市政府刊载的正文，所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/劳动合同法` 一致。未检出 2026-08-28 后通过的新修订或修废决定。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

每次只查同一合同的用人单位和劳动者。主体不符、适用性不明或材料相互矛盾时，调用方须将范围标为不符或待核，模型返回待核。范围内区分成立、否定与未定，否定仅针对表中条件。

| 条款 | 核验边界 | Lean 证明 |
| --- | --- | --- |
| 27 | 部分无效且不影响其余部分时，该部分继续有效。条件不齐时不能反推失效。 | `lcp_remainder_path` |
| 28 | 合同被确认无效且劳动者已劳动，单位应支付报酬。同单位同岗、近岗任一有参照即可。两类均无参照也不取消支付义务，未确认触发时不评参照。 | `lcp_work_pay_trigger`, `lcp_reference_available`, `lcp_reference_inapplicable` |
| 29 | 对第27条保留的约定，逐方核查是否遗漏义务。单位有遗漏、劳动者无遗漏时，只有劳动者全面履行。效力未定，两方均待核。 | `lcp_separate_performance` |
| 30.1 | 按约定和国家规定核定单期应付额及到期时点。按整数分比较，到期已付少1分即不足，相等或多1分满足足额要求。事后补付不计入。应付为0或任一金额未知时待核。 | `lcp_pay_pending`, `lcp_pay_exact`, `lcp_pay_cent_edges` |
| 31 | 分查定额执行、直接或变相强迫加班、单位安排加班。即使无强迫，安排加班仍触发按国家有关规定付费的要求。 | `lcp_overtime_checks`, `lcp_no_pressure_still_pay`, `lcp_overtime_outside` |
| 34 | 合并、分立或另经核定属于本条的其他情形使原合同继续有效。分立已定但承继单位待查时，前者成立，后者待核。仅承继权利和义务的用人单位符合本条承继履行条件。 | `lcp_continuation_path`, `lcp_successor_check`, `lcp_succession_outside` |

部分无效本身不足以认定合同已被确认无效。第28条不计算报酬数额，第30条第2款支付令程序、第31条加班费率与补休效果均未建模。第34条的其他情形及具体承继关系须外部核定。未发现足以认定规范冲突的依据。
