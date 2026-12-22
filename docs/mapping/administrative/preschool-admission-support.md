## 学前教育入园支持与残疾儿童入园争议评估

模块 `CnLaw.Semantics.Administrative.Preschool.AdmissionSupport`，命名空间 `CnLaw.Semantics.Administrative.Preschool.AdmissionSupport`。[源码](../../../CnLaw/Semantics/Administrative/Preschool/AdmissionSupport.lean)。

[《中华人民共和国学前教育法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html)（`cn_04_080`）于2024-11-08通过并公布，自2025-06-01施行。[2026-08-28现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为2024年通过。2026-12-19检索全国人大网及政府网站，未检出目录日期后通过的本法修改或废止决定。表内所引段落已对照市场监管总局全文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/学前教育法` 一致。

| 条款 | 哪些事实改变判断 | 证明 |
| --- | --- | --- |
| 6(3) | 适龄儿童属于家庭经济困难儿童、孤儿、残疾儿童、农村留守儿童中任一类，即属国家普惠保障对象。四类均否而其他依据待核时，仍待核。 | `preschool_guarantee_scope`、`preschool_guarantee_exclusion` |
| 8(3) | 属地县政府已制定规划并统筹建设，若未统筹运行，三项要求仍未全部履行。 | `preschool_county_planning` |
| 9(1) | 县级及以上人民政府教育行政部门均须负责管理和业务指导。同一机关同时被标为县本级和更高层级时，履行待核。 | `preschool_management_levels` |
| 14(1) | 实施学前教育时，倾听后仍须了解该儿童的意见并平等对待。未由此推导必须采纳意见。 | `preschool_voice_checks` |
| 16(1) | 父母或其他监护人依法抚养和教育的履行可单独判断。适龄待核时，只暂缓评价为接受学前教育提供必要条件这一项。 | `preschool_family_identity`、`preschool_home_obligations` |
| 17(2) | 核实父母或其他监护人与幼儿园之间关于残疾儿童入园的争议。上级部门即使履行一般管理和指导职责，也不能据此认定其履行本款县级部门职责。 | `preschool_dispute_parties`、`preschool_handling_route`、`preschool_higher_authority` |
| 17(2) | 县级教育行政部门须会同卫生健康行政部门等单位组织全面评估。查身体状况、接受教育和适应幼儿园生活三方面是否评估，另核其余会同和评估要求。评估完成而解决情况待查时，后者仍待核。 | `preschool_review_complete`、`preschool_review_missing`、`preschool_resolution_independent` |

每次查同一事项。单项证据冲突或缺失记为待核。主体不符时不评价履行。同一人同时被确认为父母和其他监护人时，家庭义务履行和争议处理均待核。属地、适龄、其他适用依据、全面性和妥善解决由外部核定。第17条第2款分别输出处理义务是否触发、评估履行和解决履行，不预设评估结论，也不据此作入园决定。

[公共服务专题](../../../CnLaw/Semantics/Administrative/PublicServices/Education.lean)已区分第15条入园测试与第17条接收、争议处理。这里仅深化第17条第2款的当事人、机关与履行判断。
