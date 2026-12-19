## 军官晋升、任免和退役审批分别要查什么？

模块 `CnLaw.Semantics.Administrative.ActiveOfficers.Appointment`，命名空间 `CnLaw.Semantics.Administrative.ActiveOfficers.Appointment`。

[《中华人民共和国现役军官法》](https://tyjrt.jl.gov.cn/gk/zcfg2022/zh_415516/202207/t20220711_8506832.html)（`cn_04_014`）所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/现役军官法` 一致。[2026-08-28 目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)行政法第14项列2000年修正版。[第二次修改决定](https://zfgb.fujian.gov.cn//7308)于2000-12-28公布施行，第54条保留原条例施行日1989-01-01。未查到目录截止后修改或废止本法的决定。[改革期间调整适用决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3523309.html)涉及任免、退役安置等事项。这里只核该版文字，具体试行范围和配套规定须另查。

| 条款 | 前提与边界 | 证明 |
| --- | --- | --- |
| 12(1) | 第1项至正师职由军委主席任免。副师（正旅）、正团（副旅）、高级专业技术职务归第2项所列首长。副团、正营、中级专业技术职务归集团军或其他有权军级单位正职首长。副营以下含副营及初级专业技术职务归师（旅）或其他有权同级单位正职首长。 | `officer_ordinary_authority`, `officer_special_authority` |
| 17, 18(1–2) | 平时排至军级主官含师（旅），机关、院校所列领导参照同一标准。参谋、干事、秘书、助理员、教员等逐等级计算。2年未满，3年届满，4年仍满足。现职2年、本等级3年时，教员通过，排级主官未通过。归类或所需年数不明则未定。 | `officer_tenure_iff`, `officer_tenure_edges`, `officer_tenure_missing` |
| 20(1–2) | 任职2年未过通常逐职年限，但德才优秀、实绩显著、工作需要同时成立即可具备提前事由。越职事由只看特别优秀一项，该项成立、否定或待核时，越职事由分别为成立、否定或待核。 | `officer_early_grounds`, `officer_skip_ground_exact`, `officer_early_without_skip` |
| 21 | 拟任经历、文化程度、院校培训和其余所需资格均须满足。即使特别优秀，欠缺所需培训仍未通过资格审查。 | `officer_qualification_iff`, `officer_skip_qualification` |
| 22 | 通常逐职晋升并任命还须联查最低任期、缺额、德才与资格。符合编制员额仍须符合编制职务等级。 | `officer_ordinary_appointment` |
| 48 | 任意职务和隶属状态下，退役批准权限均与任免权限相同。副大军区级单位正团职和独立师正营职均转由该单位正职首长负责。职务未核或这两类职务的关键隶属未核时不选首长。 | `officer_discharge_special`, `officer_discharge_eq_authority`, `officer_authority_missing` |
| 49(5) | 退役后，未到服现役最高年龄且基本丧失工作能力，才满足本款退休安置条件。 | `officer_capacity_retirement` |
| 49(6) | 服役、服役与工作合计各以30整年为界，年龄以50周岁为界。“满”“以上”含本数。合计少于服役年数时未定。无此冲突时，任一已知项达标即足。已知项均不足时，有缺项则待核，三项齐全才否定。 | `officer_retirement_numbers`, `officer_retirement_threshold_status`, `officer_retirement_edges`, `officer_service_alone`, `officer_partial_retirement`, `officer_retirement_missing` |
| 49(6) | 师级以上含师级，查数值、本人申请及组织批准。团级查不宜转业或其他安置及组织批准。职务未核则未定。两种读法对团级数值要求的差异见下。 | `officer_division_retirement`, `officer_regiment_retirement`, `officer_regiment_readings`, `officer_retirement_no_post` |

**待法学复核的分句范围。** 第49条第6款开头列出的条件可能统领两个职务层级，也可能仅修饰分号前的师级以上分句。假设团级军官49岁，服役与工作合计29年，服役不超过合计，不宜转业或其他安置且组织已批准。共用门槛时本款路径不成立，分开时成立。[《退役军人安置条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=1730&Query=)第12条转向规定条件，第93条规定自2024-09-01施行。仅凭该条无法选定读法。未认定法律缺陷。

每次只核同一军官。主体不符或归类冲突不传职务，单项事实待核传未定。外部核实任期计入范围、相当职务、具体任免权、资格标准和审批事实。第12条只输出首长范围。第20条例外分别判断，不推定可叠加。第21、22条只查必要条件。第49条仅查第5、6款，不以一条路径未成立排除其他安置。任职年龄和服役上限沿用既有任职与服役专题，退役事由及回避不在本题。
