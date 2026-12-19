## 中药材质量与经典名方制剂的申请资料

模块 `CnLaw.Semantics.Administrative.TraditionalChineseMedicine.Preparations`，命名空间 `CnLaw.Semantics.TCM.Preparations`。

[《中华人民共和国中医药法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_6955e10a898d449b8b8adb3b0f25f25d.html)（`cn_04_063`）于 2016-12-25 通过，2017-07-01 施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/中医药法` 一致。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为 2016 年通过版本。[2026-11-06 修改决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法，后续检索未见修正或废止。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 21(1)、24(2) | 国家制定技术规范、标准的环节还包括种植养殖。采集、贮存、初加工各须符合技术规范、标准和管理规定。仅凭第24条第2款无法判断种植养殖是否合规。 | `scope_difference`、`handling_iff`、`management_matters` |
| 22(1) | 中药材种植中使用剧毒或高毒农药任一档即命中禁令。排除一档而另一档不明，仍待核。 | `breach_iff`、`both_absent` |
| 58(1) | 违反禁令且情节严重，公安机关才有本条拘留裁量。逐人核对直接负责的主管人员或其他直接责任人员。两类同时确证、均未确证或机关不符时不作裁量判断。 | `discretion_iff`、`disputed_role`、`seriousness_separate` |
| 58(1) | “以上”“以下”按包含本数理解。拟处4、16日越界，5、6、14、15日合限，缺日数未定。仅检验单项幅度。 | `detention_range_iff`、`missing_days`、`duration_edges` |
| 26(1) | 中医医师查是否在村医疗机构执业，乡村医生查中药材知识和识别能力。任一路径成立后再查地产、来源、本人执业使用及其他国家规定条件。 两个导出候选仅在地产确证时适用，依次对应并列活动和连续环节，均未采纳。其余条件齐备时，仅自采未自种使前者成立、后者明确否定。 | `eligible_iff`、`practice_use_iff`、`knowledge_alone`、`collected_only_disagreement`、`tcm_separate_export`、`tcm_combined_export`、`tcm_collected_only_exports` |
| 30(2)、30(1) | 古代中医典籍记载、至今广泛应用、疗效确切、明显特色和优势均须核实。生产源自该方的中药复方制剂还须符合国家规定条件，申请药品批准文号时才有仅提供非临床安全性研究资料的依据。 | `classic_iff`、`simplified_iff`、`conditions_still_needed` |

**第26条待法学复核。** 假设在村医疗机构执业的中医医师本人采收未自种的地产药材，供本人执业使用，其他国家规定条件均满足。把顿号理解为列举可分别实施的活动时，来源条件成立。按同批药材须由本人种植并采收理解，来源条件不成立。[许昌市卫健委刊载的释义](https://xcswjw.xuchang.gov.cn/zcfg/003003/8e23ab8c-36f4-46eb-b12f-744d23492a4a.html)介绍了 2006 年通知中种植、采收、使用的表述，仅作后一读法的核查线索。该通知的现行效力及个案适用仍待核实。两种读法均未采纳，不据此认定法律缺陷。

同一事实缺证或证据矛盾记未定。必要条件已否定时，其他事实未定仍可否定该合取。主体不符不推导免责。第58条不判断实际处罚和其他法律责任。第30条的目录、国家规定条件须另核，不能据此认定全部材料齐备、免申请或当然获批。

[既有用药专题](tcm-practice.md)已核第28条市场无供应时的院内炮制、所在地设区的市级药监备案与再加工，第31条自行配制许可、受托方证照及委托方所在地省级药监备案，第32条仅用传统工艺的品种向医疗机构所在地省级药监部门备案后免制剂批准文号。第31条第3款分配双方质量责任，不能据此推出双方分别备案。品种手续可对读[《中华人民共和国药品管理法实施条例》第55条](https://www.mee.gov.cn/zcwj/gwywj/202601/t20260128_1142757.shtml)。本专题不重登记上述条文，不建模《中华人民共和国药品管理法》。
