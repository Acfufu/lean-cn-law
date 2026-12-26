---

## 进出境动植物检疫法第三章出境检疫

[商务部所载《中华人民共和国进出境动植物检疫法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=47471)（1992-04-01 起施行，采用 2009-08-27 修正文本，`cn_05_011`）。模块及命名空间为 `CnLaw.Semantics.Economic.PlantAnimalQuarantine.Export`。

第20至22条正文与固定镜像 `lexifina/china-law@8cfb75cf` 及[上海市发改委文本](https://fgw.sh.gov.cn/cmsres/d5/d5efb79e87b3496082e637481da890d1/63f5a7f46dc96c8d08003b274d7068e7.pdf#page=5)一致。[市场监管总局另一页面](https://www.samr.gov.cn/fgs/zcfg/art/2023/art_d50ec07126d449d7b89e960fe60675c5.html)第22条第（一）项作“更改好的”，第（三）项作“有效期的”。Lean 随商务部修正文本，分别作“更改后的”“有效期限的”。

| 条款 | 同一批输出物的判断 | 公开定理 |
| --- | --- | --- |
| 第20条第1、2款 | 货主或其代理人须在出境前向口岸动植物检疫机关报检。需隔离检疫的动物另有指定场所要求。 | `filing_iff`、`agent_timing`、`site_iff` |
| 第21条 | 检疫合格或除害处理合格可准予出境。海关验放另查检疫证书或报关单印章。检疫不合格且无有效除害方法才触发末句禁止。 | `permission_iff`、`release_iff`、`prohibition_iff`、`anyListed_status`、`prohibition_status` |
| 第22条第（一）（二）项 | 对经检疫合格的货物，改换输入地须伴随检疫要求差异。换包装或由未拼装变为拼装各自足以触发货主或其代理人的重新报检义务。 | `refile_iff`、`destination_difference`、`consolidation_boundary`、`repacking_suffices` |
| 第22条第（三）项 | 将 `expired` 的结果传给 `refile`。同一起点、同一单位下须严格超过核定期限。期限未明传入未定。 | `expired_iff`、`expiry_boundary` |

原文映射覆盖第20条的输出对象与报检人、第21条的合格结果与验放凭据、第22条的三项重新报检事由。“其他检疫物”为原文明列类别，归类未明时不自动归入。下列合成对照由匿名示例或全称定理的实例核验。

**合成对照。** 期限为10个单位时，9和10均未超期，11超期。0对0也未超期。仅改换输入地而要求相同不触发，要求差异待查且无其他事由则未定。检疫不合格但有有效方法时，即使持证，处理结果待查仍不能确认验放依据。若同时录入处理合格和无有效方法等矛盾事实，两项依据可并存，应核实事实，未据此认定法律冲突。

**复核范围。** 不从第21条的准予自动推出第22条的合格认定。请核对除害后合格的证明材料及重新报检对原凭证的影响。[实施条例](https://xzfg.moj.gov.cn/front/law/detail?LawID=474&Query=)第33、35条另涉及检疫地点、启运地检疫合格后到达出境口岸的复检、换证和拼装等情形。本模型不据此决定实际放行，也不将改换运输工具等同于改换包装。

**既有线索。** 第44条复议期限见 [PR #1517](https://github.com/lean-cn-law/lean-cn-law/pull/1517) 的 `CnLaw.Findings.NationalZ3Discoveries`（`f9668a8163a3`）。`reconsideration_15day_clashes_with_art20` 比较同一起算下第16至60日，`reconsideration_patched_consistent` 为假设修法对照。两者已在 `tobacco-monopoly.json` 登记，本次仅交叉引用。

## 动物过境时，报检齐全能否排除全群禁行？

模块 `CnLaw.Semantics.Economic.PlantAnimalQuarantine.Transit`，命名空间 `CnLaw.Semantics.Economic.PlantAnimalQuarantine.Transit`。

[商务部《中华人民共和国进出境动植物检疫法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=47471)第23至25条。第50条规定自1992-04-01施行，采用2009-08-27修正本。商务部网页连排第23条两句，[市场监管总局文本](https://www.samr.gov.cn/fgs/zcfg/art/2023/art_d50ec07126d449d7b89e960fe60675c5.html)与固定语料 `cn_05_011` 均分两款。

承运人进境时持齐两份单证向口岸动植物检疫机关报检。即使一只动物检疫合格，同群查出第18条名录内的动物传染病或寄生虫病，仍须标出全群不准过境。模型保留该只动物的合格依据，提示复核，不能凭报检或个体合格推导实际放行。仅有饲料污染也不能认定全群禁行。

| 条款 | 核对内容 | 公开定理 |
| --- | --- | --- |
| 第23条第1、2款 | 要求运输动物过境须事先商得中国国家动植物检疫机关同意，指定口岸和路线均须遵守。运输工具、装载容器、饲料和铺垫材料各须符合中国动植物检疫规定。 | `itinerary_status`、`wrong_route`、`loading_status` |
| 第24条 | 过境动植物、动植物产品和其他检疫物均适用。承运人或押运人须在同一次报检持货运单和输出国家或地区政府动植物检疫机关出具的检疫证书。抽取行为字段止于进境报检，原文末句另由口岸规则核对，出境口岸不再检疫。 | `filing_status`、`entry_positive`、`entry_negative`、`split_documents`、`port_distinction` |
| 第25条第1款 | 同一病种须同时检出且在名录内。检出名录外病种与未检出名录内病种不能拼成禁行依据。 | `group_positive`、`group_negative`、`grounds_status`、`one_finding_blocks_group` |
| 第25条第2款 | 过境动物饲料受病虫害污染，可选除害、不准过境或销毁。此款未加名录门槛，模型不代选措施。污染待核时保留待定，排除污染仅排除此款触发。 | `feed_options` |
| 第25条第3款 | 尸体、排泄物、铺垫材料及其他废弃物须依动植物检疫机关规定处理，且不得擅自抛弃。抽取的承运人、物主标签不限定责任主体。 | `disposal_status` |

**复现与范围。** 在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_011 --articles 23-25`，核对八条记录。编译 `CnLaw/Semantics/Economic/PlantAnimalQuarantine/Transit.lean` 可复验文末合成例。两人各缺不同单证且无其他报检，不能确认合规，其他报检待核则结论待定。已核实一次合规报检或一项名录病检出，各自足以确定相应依据。空记录不能替代对其他可能性的核实。依规处理未明但擅自抛弃成立，仍可否定合规。名录、同群范围、合格认定及擅自与否均由外部核实。未处理第26、27条的非动物检疫、开拆卸离，也未裁断处罚、救济或条约适用。
