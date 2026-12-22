## 劳务派遣的岗位限制、退回与监督检查

模块 `CnLaw.Semantics.Social.DispatchOversight.PostsAndInspection`，命名空间 `CnLaw.Semantics.Social.DispatchOversight.PostsAndInspection`。

[《中华人民共和国劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（cn_06_018）[2012-12-28 修正公布，2013-07-01 起施行](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html)。2026-12-19 检索未见 2026-08-28 后通过新修订。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。市场监管总局全文所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/劳动合同法` 一致。第 74 条统领句末官网用半角冒号，镜像用全角冒号，引文止于该标点前。

岗位存续 7 个月，仍可能因辅助性符合岗位要求。查明岗位符合，也不妨碍依法检查派遣双方。下表各项分别判断，证据缺失或矛盾的事实填待核。只要另一条独立路径已经成立，就能确定该项有依据。

| 条款项 | 核验范围与边界 | Lean 证明 |
| --- | --- | --- |
| 65.2 | 限已确认的派遣关系。第 39 条与第 40 条第 1、2 项指向不同事由，按列举理解，任一成立即支持用工单位退回。三者均否只排除本款依据。有依据且实际退回，才报告另核的派遣单位解除条件，否则解除判断待核。 | `dispatch_return_grounds`、`dispatch_release_after_return` |
| 66.2 | 看岗位存续期，按自然月有余进一。“不超过”含本数，5、6 个月符合临时性，7 个月不符，期限缺证待核。 | `dispatch_post_duration`、`dispatch_post_edges` |
| 66.1–2 | 辅助岗位须非主营且服务主营。替代岗位须处于原劳动者因脱产学习、休假等不能工作的特定期间且可由他人替代。三类任一成立即可，超过 6 个月仍可走辅助路径。 | `dispatch_post_pairs`、`dispatch_post_alternatives`、`dispatch_long_auxiliary` |
| 73.2 | 地方劳动行政部门须达到县级（含）且事项在本行政区域内。 | `dispatch_local_limits` |
| 74.1.3 | 上述主体及范围确认后，派遣单位、用工单位各自遵守派遣规定的情况均可查。无需先证明违法。其他主体或超出范围时，本项检查判断待核。 | `dispatch_inspection_both` |
| 75.1 | 确认属于上述检查事项且正在检查，材料与劳动合同或集体合同任一有关即可查阅。两者均无关才否定材料关联，检查前提未确认则查阅权待核。 | `dispatch_document_links`、`dispatch_access_pending` |
| 76 | 建设、卫生、安全生产监督管理及另经核实的其他有关主管部门，均须满足县级以上和职责范围要求。仅凭“等”无法确认主体，监督范围待核。本项不判断查阅权。 | `dispatch_sector_competence`、`dispatch_other_sector` |

第 65 条转引事由与解除条件均由外部核定。另见[《劳务派遣暂行规定》](https://rst.xinjiang.gov.cn/xjrst/c112673/202203/6ec49cf36a7c4bacbc549c5079bd24a0.shtml)（第 29 条规定自 2014-03-01 施行）第 3、4、12、13 条。辅助岗位确定程序、派遣比例及其他退回依据和限制均另查。第 75 条仅核查阅材料，实地检查、配合义务与执法程序未建模。
