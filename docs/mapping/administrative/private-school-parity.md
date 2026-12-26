## 民办学校师生可以和谁比较权利

[《中华人民共和国民办教育促进法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_7d481035209f42e39f2b0c0557f8b9b5.html)（cn_04_040）第四章。第67条所载原施行日为2003-09-01。[主席令第二十四号](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201912/t20191211_1055760.html)公布的第三次修正自2018-12-29施行。2026-12-26核对，以下三条各一款，均与固定版一致。

模块 `CnLaw.Semantics.Administrative.PrivateEducation.Parity`，命名空间 `CnLaw.Semantics.PrivateEducation.Parity`。

| 条款与投影 | 比较方法 | 定理 |
| --- | --- | --- |
| 28(1) `peersProjection` | 民办教师对公办教师，民办受教育者对公办受教育者。身份不明保留待核，已知另一方仅属其他教职工则排除本条配对。一般地位平等仍须另查具体权利的参照对象。 | `standing_iff`、`standing_negated_iff`、`standing_without_match` |
| 32(1) `staffProjection` | 教师和其他教职工均可对照公办教职工。业务培训、职务聘任、教龄和工龄计算、表彰奖励、社会活动均明列。各项均须依法核实适用规则，列举外事项还要查是否属于“等”的范围。 | `staff_boundary`、`staff_negated_iff`、`staff_distinction` |
| 32(1) 年资 | 对同一履历，用相同单位分别计算公办计入量减民办计入量。零表示计量相同，正数表示民办少计，负数表示多计。即使教龄少计和工龄多计的数量相同，两项仍各报差额。非年资事项或仅以受教育者身份查询时不计量。身份待核或所选年资缺数时保留待核，不填零。 | `independent_service`、`service_result`、`service_boundary`、`missing_service`、`opposite_credits` |
| 34(1) `studyProjection` | 升学、就业、社会优待、参加先进评选均须公办学校同级且同类。任一已知不同即排除此样本，另一项未知也不改变。列举外事项另核。确认事项在范围内、学校同级同类且两端资格都查明后，才报告仅公办开放、仅民办开放或准入一致。 | `student_iff`、`student_negated_iff`、`public_only_iff`、`access_result`、`student_cases`、`standing_without_match` |

例如两所学校同级，公办学生可以报名参加先进评选。若学校同类且民办学生不能报名，记为仅公办开放。若学校同类但民办一侧的报名规则不明，保留待核。若种类不明，也保留待核。若种类不同，应另找样本。比较报名资格不保证获选。

每次固定一个身份、一项权利和其他相同条件。学校性质、人员归属、分类口径、规则依据与“等”所及范围须外核。缺证或证据冲突用 `none` 或 `undetermined`。年资比较只接收同单位的确切计入量，不规定折算或舍入方法。差额或准入差异供复核，不能据此直接认定侵权。两端均不开放也不能证明各自合法。
