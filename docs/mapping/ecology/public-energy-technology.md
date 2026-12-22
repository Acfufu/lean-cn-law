## 节能技术推广与公共机构采购

模块 `CnLaw.Semantics.Ecology.PublicEnergy.TechnologyAndProcurement`，命名空间 `CnLaw.Semantics.PublicEnergy.TechnologyAndProcurement`。

[《中华人民共和国节约能源法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_0cfc85aa82984eb2b10a5c8b63368bf0.html)（`cn_07_011`）[第二次修正决定](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)于2018-10-26公布并施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=26)列至2018年修正。2026-12-19 核对市场监管总局正文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/节约能源法` 一致。检索2026-08-28以来的修改决定，未发现另有修订或废止。[2026-11-06修改十五部法律的决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html)未涉及本法。

推广目录已经公布，能否直接认定某产品应优先采购？两个目录的主管部门、程序与证明对象不同。下表只核所列环节，主体资格另核，证据不足保留未定。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 50(2) | 公共机构按规定审计后，仍须据结果采取提高能效的措施。已采取措施却无此依据，后一项不满足。否认采取措施却确认其依据时，后一项待核。 | `energy_audit_followup` |
| 51(1) | 公共机构采购用能产品或设备时，优先条款的列名条件与国家明令淘汰禁令分别判断。假设两项均成立，禁令仍在。 | `public_energy_purchase_scope`、`listed_equipment_still_barred` |
| 50(2)、51(1) | 公共机构身份被否定或未查清时，审计及采购判断均待核，不推断免责。 | `public_energy_unresolved` |
| 51(2) | 省级以上（含省级）政府的政府采购监督管理部门须会同同级有关部门制定并公布名录。已共同制定不能证明共同公布。 | `procurement_list_authority` |
| 56(1) | 国务院管理节能工作的部门发布技术政策大纲，须会同国务院科技主管部门。发布已证、会同未核时，程序仍待核。 | `energy_outline_cooperation` |
| 57(1) | 县级以上政府（含县级）把节能技术研发列为科技投入重点，与支持科研单位和企业开展应用研究分开核验。只支持一类不满足两类要求。 | `energy_research_support` |
| 58(1) | 国务院管理节能工作的部门会同国务院有关部门制定并公布推广目录。两环节分别查节能技术和节能产品。已共同发布大纲，仍可能缺产品目录公布。 | `energy_promotion_steps`、`outline_without_catalogue_publication` |
| 51(1)、58(1) | 两类推广目录工作均完成，候选产品的政府采购列名仍可待核。 | `promotion_not_procurement` |
| 59(1) | 县级以上政府须兼顾因地制宜、多能互补、综合利用、讲求效益，加强农业和农村节能工作并增加相关推广应用投入。任一项明确未满足，整体即不满足。 | `rural_energy_requirements`、`rural_energy_shortfall` |
| 57(1)、59(1) | 其他条件具备时，农村节能技术和产品推广投入是否增加单独决定第59条第1款的结果。研发列为重点不能替代增资。 | `rural_energy_funding` |

[财库〔2019〕9号](https://www.mof.gov.cn/gkml/caizhengwengao/wg201901/2019wg03/201907/t20190709_3293044.htm)第1、2、6点规定，自2019-04-01起按品目清单和认证证书执行优先采购、强制采购。列名条件须结合适用规则另核，不能只查旧清单。模型不决定强制采购、中标或处罚。列名与淘汰同时成立仅为合成情形，未证实实际冲突。

资金比较基期、统计范围、四项原则是否落实由外部核定。不设最低增幅，不要求技术和产品分别增资，也不判单个企业可否获得资助。
