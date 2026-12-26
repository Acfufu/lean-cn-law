---

## 《中华人民共和国义务教育法》谁来督促入学，何时能责令监护人限期改正？

模块 `CnLaw.Semantics.Administrative.CompulsoryEducation.Attendance` · 命名空间 `CnLaw.Semantics.CompulsoryEducation.Attendance`

2026-12-26 核对[政府公布的全文](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3517364.html)和[教育部文本](https://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/202110/t20211029_575949.html)。第63条所列 2006-09-01 是修订本施行日。[主席令第二十二号](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/7106187/index.html)公布的第二次修正自 2018-12-29 施行，本专题使用该版。

孩子已依法入学，后来辍学。乡镇政府仍有防辍职责，监护人也有保障完成义务教育的义务。仅凭后来辍学，不能认定当初未依法送学。若另有新的送学义务，应按相应时点重新核实。

| 条款 | 核对内容 | 公开定理 |
|---|---|---|
| 第5条第1至4款 | 各级政府和有关部门履职保障受教育权。父母或其他法定监护人依法保证按时入学、接受并完成义务教育。依法实施义务教育的学校按规定标准完成教学任务并保证质量。社会组织和个人创造良好环境。兼具身份分别查询。 | `duties_by_role` |
| 第13条第1、2款 | 县级政府教育行政部门和乡镇政府均组织、督促入学，帮助解决困难，采取防辍措施。居委会、村委会协助政府并督促入学，不能因此行使第58条职权。 | `urging_scope`, `village_limit` |
| 第58条 | 父母或其他法定监护人身份任一成立，未依法送学且无正当理由，才触发。两种身份均排除、已依法送学或有正当理由，任一即可排除。其余待查。 | `required_iff`, `excluded_iff`, `sent_blocks`, `justification_blocks` |
| 第58条 | 当地乡镇政府或县级政府教育行政部门任一机关，须同时列入批评教育和责令限期改正两项措施。方案齐备但正当理由待查时，已知其他法定监护人未依法送学仍须待查。 | `proposal_scope`, `reason_pending` |

第5条的一般保障与第13条的具体职责按身份合并。居委会、村委会沿用已登记的组织类别。第58条另按本条列举的机关核对，地域管辖须先查明。两项措施均列入方案，不要求同时执行。

适龄及第11条的地区推迟、因身体状况申请和批准等另核，依法送学与正当理由分别输入。方案缺项只排除该方案，不解除个人责任。条文未给具体天数。[第53条第2款](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3517364.html)另规定机关未采取措施组织入学或防止辍学的责任。第13条第1款逐字匹配抽取的简写，再还原完整原句。

复现时在仓库根目录检查七款原文和模块末尾的正反例。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_008 --articles 5 13 58
lake env lean CnLaw/Semantics/Administrative/CompulsoryEducation/Attendance.lean
```
