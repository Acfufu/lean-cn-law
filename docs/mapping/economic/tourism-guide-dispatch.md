## 旅行社何时须安排全程陪同，导游与领队须符合哪些条件？

模块 `CnLaw.Semantics.Economic.Tourism.GuideDispatch`，命名空间 `CnLaw.Semantics.Tourism.GuideDispatch`。

[《中华人民共和国旅游法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html)（cn_05_045）于2018-10-26第二次修正公布，[当日施行](https://www.xinhuanet.com/politics/2018-10/27/c_1123620808.htm)。所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/旅游法` 一致。截至2026-12-19，未检出2026-08-28后通过的修废决定。[2026-11-06修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

| 条款 | 判断与边界 | 证明 |
| --- | --- | --- |
| 第36条 | 旅行社仅接待入境团队，也须按规定安排领队或者导游全程陪同。组织入境团队或出境团队也各自足够。只判断义务是否触发，不决定派谁或是否已经履行。 | `tour_escort_criteria`、`tour_inbound_reception` |
| 第37条 | 考试合格后，与旅行社订立劳动合同或在相关旅游行业组织注册，任一途径即可申请。只有注册而考试未核，申请条件仍待核。 | `guide_application_routes` |
| 第38条第3款 | 旅行社安排导游服务团队时，要求垫付和向导游收费分别判断。即使未收费，要求垫付已触及禁令。无需证明导游实际垫款。 | `team_guide_fee_tests`、`team_guide_advance_only` |
| 第39条 | 持导游证、相应学历、语言能力和旅游从业经历均须具备。还须核对同一委派社的出境业务许可与劳动合同。行业注册可以支持申证，却不能替代这份合同。 | `tour_leader_requirements`、`tour_leader_missing_condition`、`guide_registration_not_leader_contract`、`tour_leader_agency_pair` |
| 第40条 | 导游或领队已经服务但委派待核，是否违反委派要求仍待核。另查所查期间是否私自承揽，即使尚未服务也可触及该禁令。 | `tour_dispatch_tests`、`tour_private_before_service` |
| 第41条第2款 | 对购物、参加另行付费旅游项目分别查诱导、欺骗、强迫、变相强迫。任一方式足够，无须成交。另付费项目已查明欺骗，购物仅变相强迫待核且其他方式排除时，前者成立，后者待核。 | `tour_pressure_criteria`、`tour_indirect_coercion`、`tour_purchase_matrix` |

事实分成立、否定和待核。材料矛盾时将相应事实记为待核。第36、38、40、41条的主体不符或未明时，相关输出均待核。第37条只核个人申证条件，不推定发证。第39条只核特定委派关系下的条件，委派社未确定时其许可和合同均记待核。相应学历、语言能力和经历由外部核实。必要条件已明确欠缺时，其他条件待核也不能补足。

第38条第1、2款的劳动与报酬问题、第41条第1款及第2款其他义务、处罚和免责均不在判断范围内。
