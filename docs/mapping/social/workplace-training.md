## 单位完成新设备培训后，特种作业人员还需满足哪些上岗条件？

模块 `CnLaw.Semantics.Social.WorkplaceSafety.TrainingAndEntry`，命名空间 `CnLaw.Semantics.WorkplaceSafety.TrainingAndEntry`。

[《中华人民共和国安全生产法》](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml)（`cn_06_016`）自 2002-11-01 施行，[2021-06-10 修正内容自 2021-09-01 生效](https://www.mem.gov.cn/hd/gzly/lyhf/202110/t20211013_399934.shtml)。仓库沿用该版定位。[2026-11-06 修改决定](https://www.mod.gov.cn/gfbw/qwfb/16498472.html)自公布之日起施行，修改本法第 8 条第 1 款，未涉及下表条款。2026-12-19 核对应急管理部网页和[第四次修正文本](https://nirp.chinacdc.cn/fsaqssjb/fswsfgbzsjb/fgsjb/flsjb/202611/P020261118556976283242.pdf)，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/安全生产法` 一致。第 21、25 条引导句末尾，应急管理部网页用半角冒号，镜像和第四次修正文本用全角冒号，节录止于冒号前。

每次核对同一单位、相应主体及同一次拟上岗。主体不符或身份未明，该项判断未定。证据冲突的事实填未定。第 28、30 条可分别查询，联核须先确认两种身份。限制均未命中也不等于取得上岗许可。

| 条款 | 事实与判断 | 证明 |
| --- | --- | --- |
| 21(1)(3) | 主要负责人组织制定计划后，还须实施。已制定但实施情况不明，履职未定。 | `training_plan_evidence` |
| 25(1)(2) | 逐一核对安全生产管理机构或管理人员。参与即可满足组织或参与这一要求，但未如实记录仍不满足本项。 | `training_record_evidence` |
| 27(1) | 主要负责人或安全生产管理人员均须具备与本单位业务相应的知识和管理能力。兼任者即使参与培训且如实记录，也不能据此补足管理能力或计划实施。 | `safety_competence_evidence`、`training_roles_distinct` |
| 28(1) | 从业人员未经安全生产教育和培训合格，禁止上岗。仅缺合格证据时结论未定。 | `worker_training_bar` |
| 29(1) | 采用新工艺、新技术、新材料或使用新设备，任一成立即触发单位对从业人员的专门教育培训义务。另查该义务是否已触发而未履行。全部否定才排除触发。 | `innovation_training_trigger`、`innovation_training_scope`、`innovation_training_omission` |
| 30(1) | 特种作业人员上岗前须按国家有关规定经专门安全作业培训并取得相应资格。缺一即受限。 | `special_work_bar` |
| 28(1)、29(1)、30(1) | 同属从业人员的特种作业人员，一般培训合格、专门安全作业培训、相应资格任一明确欠缺即受限。无明确欠缺但有未核事实则未定。即使单位完成新设备培训，仍不能替代相应资格。 | `combined_training_bar`、`combined_training_unresolved`、`equipment_training_no_substitute` |

仅核表内分句。身份、业务匹配、何为新工艺等变化、培训完成和资格取得均须外部核实。未评价主管部门考核、档案建立、技术防护或处罚。
