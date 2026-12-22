## 行政许可争议的受案范围、级别管辖与庭审保障

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.LicensingJurisdiction`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.LicensingJurisdiction`。

[《中华人民共和国行政诉讼法》](https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf)（`cn_09_002`）于 2017-06-27 第二次修正，[2017-07-01 施行](https://www.court.gov.cn/zixun/xiangqing/478981.html)。2026-12-19 核对[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_58ff765df1624075b6da5507fe438b38.html)，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政诉讼法` 一致。检索未见 2026-08-28 后通过的新修订。

| 条款项 | 如何核对 | 定理 |
| --- | --- | --- |
| 12.1.3 | 公民、法人或者其他组织申请许可后遭拒或法定期内未获答复，任一即符合本项。不服其他许可决定可单独成立。否认申请却确认对该申请拒绝或逾期未答复，整组记录待核。 | `licence_ground_yes`、`licence_ground_no`、`licence_inconsistent_application` |
| 13.1.4 | 分别输出最终裁决排除事由和许可事由能否通过这一项审查。固定行为种类相符，法律依据从否定变为未核、再到成立时，已成立的许可事由依次通过、待核、不通过。 | `licence_finality_results`、`licence_silence_finality` |
| 15.1.2、15.1.3 | 海关处理或在中院辖区内属重大、复杂案件，各自足以成立中院管辖依据。 | `licence_intermediate_routes` |
| 16 | 高院另查本辖区和该层级的重大、复杂标准。 | `licence_higher_limits` |
| 14 | 第一审行政案件仅在特别依据均否定时按基层一般规则分流。中院和高院依据可以同时检出。两者均否定时，其他特别依据未查清仍待核。 | `licence_basic_residual`、`licence_concurrent_grounds`、`licence_basic_pending` |
| 3.3 | 被诉行政机关负责人不能出庭才转入委托相应工作人员出庭的义务。已委托消除未委托状态，不能证明实际到庭。主体错误或未核时各项待核。 | `licence_appearance_switch`、`licence_wrong_capacity` |
| 9.2 | 少数民族聚居或多民族共同居住即触发法院使用当地民族通用语言、文字的义务。分别检查审理和发布法律文书时有无遗漏。 | `licence_language_dual` |
| 9.3 | 即使两类地区条件均不成立，法院仍须为不通晓当地民族通用语言、文字的诉讼参与人提供翻译。另查是否应提供而未提供。 | `licence_translation_gap`、`licence_translation_independent` |

各阶段分别核对。同一申请可先逾期后遭拒。期限是否届满由外部核定。矛盾记录待核是证据处理约定。通过所选受案条项不能推出立案，管辖判断另以第一审行政案件为对象。第 15 条第 1、4 项及其他特别依据由外部核定。模型不在多个依据间指定法院。

[最高人民法院适用本法的解释](https://www.court.gov.cn/zixun/xiangqing/80342.html)第 2、5 条供核定法律层级和中院辖区重大、复杂标准。[负责人出庭应诉规定](https://www.court.gov.cn/zixun/xiangqing/238121.html)第 8、9 条供核定不能出庭及证明材料。仅作输入核查指引。合成对照不主张现实案件存在最终裁决或管辖冲突。独立原文与规则对照、法学复核待开展。
