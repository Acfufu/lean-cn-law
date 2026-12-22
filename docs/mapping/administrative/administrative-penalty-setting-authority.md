## 行政处罚的设定、援引与实施权限

模块 `CnLaw.Semantics.Administrative.AdministrativePenalty.SettingAuthority`，命名空间 `CnLaw.Semantics.AdministrativePenalty.SettingAuthority`。

[《中华人民共和国行政处罚法》](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b19dcd23188b43bead02bf3a04c316b1.html)（`cn_04_026`）于2021-01-22修订公布，依第86条自2021-07-15施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=11)列明该版。2026-12-19检索全国人大网和政府网站，未查到2026-08-28以后通过的本法修改或废止决定。所引分句逐款核对市场监管总局全文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政处罚法` 一致。

| 条款 | 核验边界 | 定理 |
| --- | --- | --- |
| 5(3) | 未经公布的规定不得作为处罚依据。即使已公布，其他规范性文件仍不得设定处罚。 | `penalty_publication_and_form` |
| 10(2) | 只有法律可以设定限制人身自由的处罚。法规即便不受第16条的一般禁止，也受这一限制。 | `penalty_liberty_reservation_iff`、`penalty_regulation_still_reserved` |
| 11(1)、11(3) | 行政法规为实施法律补充设定处罚，要求法律对该行为未规定处罚，且不得限制人身自由。实施目的未明而法律已有规定时，补充路径仍可排除。 | `penalty_administrative_supplement_iff` |
| 12(1)、12(3) | 地方性法规还要核对行政法规。任一上位层级已有处罚规定即排除补充路径。两层均无规定、实施目的成立且不限制人身自由时，吊销营业执照通过第11条所查实体条件，却不通过第12条。 | `penalty_local_supplement_iff`、`penalty_licence_split` |
| 16 | 同一规范性文件排除法律、法规、规章三类后，才确认一般设定禁令。恰有一类肯定则该禁令不适用，多类同时肯定或尚不能分类时待核。 | `penalty_form_bar_iff` |
| 17 | 行政机关须有处罚权且本次实施在法定职权内。行政机关身份未核定或明确不符时，本条判断未决。 | `penalty_ordinary_power_iff` |
| 18(2) | 国务院或省、自治区、直辖市人民政府可决定由一个行政机关行使有关行政机关的处罚权。核对决定内容后仍不能推定已作决定。地方政府的其他区划不在名单内。地方政府缺区划、国务院误配地方区划或机关标识无法归类时待核。 | `penalty_council_concentration`、`penalty_local_concentration`、`penalty_concentration_identity` |
| 18(3) | 限制人身自由的处罚权只能由公安机关或法律规定的其他机关行使。两类身份同时肯定时待核。即便是公安机关，第17条的具体职权仍须另查。 | `penalty_liberty_executor_iff`、`penalty_police_scope` |

每次核对同一行为和拟设处罚组合。公布情况、文件类别、上位规范有无处罚规定、实施目的、机关身份、职权和拟决定内容由外部核定。未核定事实保留未定，已足以否定必要条件的事实仍起作用。第5、10、16条输出相应禁止是否成立，其他判断输出所查条件是否满足。

第11、12条第3款仅取首句。已有处罚规定时，能否依第2款作具体规定须另核。听取意见、书面说明和备案说明也须分别核实。规章设定权限见[第13、14条专题](administrative-penalty-decision-rules.md)。本专题不推断个案处罚效力或责任。两类法规的种类限制有明文依据，未据此认定法律缺陷。
