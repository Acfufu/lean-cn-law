## 安全防范、情报通报与事件处置

[《中华人民共和国反恐怖主义法》](https://www.miit.gov.cn/jgsj/zfs/fl/art/2022/art_2c79fa5f17834377afffd4cc359392bf.html)（`cn_04_060`）。模块 `CnLaw.Semantics.Administrative.Counterterrorism.Prevention`，命名空间 `CnLaw.Semantics.Counterterrorism.Prevention`。

本法自 2016-01-01 施行。[修正决定](https://renda.bjtzh.gov.cn/renda/zlk/flfg/2026052215393447568/index.shtml)自 2018-04-27 施行。所引片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/反恐怖主义法` 一致。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未修改本法。

| 条款 | 条件与效果 | 证明 |
| --- | --- | --- |
| 18 | 电信业务经营者或互联网服务提供者遇公安机关或国家安全机关依法防范、调查恐怖活动，须提供技术支持和协助。 | `assistance_iff` |
| 19(1) | 上述主体发现涉恐怖主义、极端主义内容后，须立即停传、保存记录、删除信息，并向公安机关或有关部门报告。 | `response_iff` |
| 20(1) | 物流运营单位须实行查验制度、查验客户身份，按规定安全检查物品或开封验视。禁运禁寄、重大安全隐患、客户拒绝安全查验，任一即禁运禁寄。 | `inspection_iff`、`embargo_iff` |
| 20(2) | 登记制度须覆盖客户身份和物品信息。即使查验合格，缺少物品信息登记仍不合要求。 | `registration_iff`、`inspection_without_registration` |
| 32(1) | 重点目标管理单位须落实预案措施、培训演练、专项经费、设备设施、岗位责任、风险管理和定期报告。指定机构或落实人员后仍须明确岗位职责，报告须送公安机关和有关部门。 | `safeguards_iff` |
| 32(3) | 值班监看、信息保存使用、运行维护制度与系统正常运行分别核查。视频图像保存不得少于90日，89日不足，90、91日达到下限，日数未核则未决。 | `video_iff`、`retention_iff`、`retention_limits`、`retention_short` |
| 33 | 重点目标管理单位须对重要岗位人员进行安全背景审查。主体确证后，审查义务只看岗位性质，不受适岗结论、调岗或通报影响。确认不适合后须调岗并通报公安机关。 | `counterterrorism_review_status`、`personnel_iff`、`review_before_finding` |
| 47 | 法定研判主体确认有危险且需要措施时须及时通报有关部门和单位。任一条件被否定则不触发，两者均未被否定但证据不足则待核。预警另依情况裁量，不影响通报判断。 | `counterterrorism_notice_status`、`warning_iff`、`notice_independent` |
| 57(1) | 事件发生后，发生地反恐怖主义工作领导机构须立即启动预案并确定指挥长。 | `activation_iff` |
| 58(1) | 公安机关发现疑似事件即须立即处置并向领导机构报告。事件是否发生未核时，第57条的启动履行判断仍未决。 | `police_iff`、`suspicion_only` |
| 58(3) | 确定指挥长后，现场指挥员须向其请示并报告。已启动但未确定指挥长时，第57条两项尚未落实齐全，向指挥长履职的判断留待确定后进行。 | `reporting_iff`、`before_appointment` |

主体资格、规定的检查方式、立即或定期履行情况、预警条件均由外部核实。同一事实的证据冲突时输入未决。主体不符或未核时，履行情况未决，不能据此认定免责。否定结论只针对所问要件，不推导处罚。

[既有客运与措施专题](counterterrorism-measures.md)只就第21条的长途客运证明禁供条件。该条还明列电信、互联网、金融、住宿、机动车租赁等业务经营者、服务提供者。身份不明或拒绝查验均触发禁供，单纯缺证不能证明其中任何一项。[第31条](counterterrorism.md)由公安机关会同有关部门确定重点目标，报本级领导机构备案。本专题从已核定的管理关系出发。

第61条将措施决定权交给负责应对处置的领导机构，单凭指挥长身份不能从该条推出个人决定权。该条要求明确适用时间和空间范围并向社会公布，未规定统一天数。第54条解除规则限于调查措施。上述衔接条文均不重复登记。
