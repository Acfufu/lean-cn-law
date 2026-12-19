## 毒品管制中的许可、报告与现场处置

[《中华人民共和国禁毒法》](https://xz.spb.gov.cn/xzyzglj/c100065/c100066/202306/18b41a8d9a364a7f95e8ca43b44051d6.shtml)（`cn_04_051`）于 2007-12-29 通过，依第 71 条自 2008-06-01 施行。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为原通过文本。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。截至 2026-12-18 未检出后续修正。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/禁毒法` 一致。

模块 `CnLaw.Semantics.Administrative.DrugControl.Precursors`，命名空间 `CnLaw.Semantics.DrugControl.Precursors`。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 19(1) | 麻醉药品药用原植物种植受管制。禁令另查种植非法性。罂粟、古柯植物、大麻植物以外，还须国家规定管制且可用于提炼加工毒品。 | `cultivation_iff`, `control_without_prohibition` |
| 19(2) | 发现非法种植后，地方政府须立即采取制止、铲除措施。村委会、居委会须及时制止、铲除并向当地公安机关报告。已完成前两项而报告待核时，委员会履行情况未定。报告状态不影响政府履行判断。三类主体只要漏了铲除这一项，均判未履行。明确未发现或发现事实待核时，两项履行情况均未定。 | `response_split`, `committee_compliance`, `government_response_eq`, `village_response_eq`, `resident_response_eq`, `response_without_confirmed_discovery` |
| 20(3) | 未经许可擅入警戒区域，警戒人员应责令立即离开。强行带离还须已经责令且拒不离开。记录一面否认命令、一面确认拒绝执行时，仅带离判断退回待核。 | `removal_iff`, `inconsistent_refusal` |
| 21(1)–(2) | 麻醉药品、精神药品的许可和查验与易制毒化学品的许可都列生产、经营、运输。仅前款列实验研究、使用、储存，仅后款列购买。只比较列名，未列不推定合法。 | `common_activities`, `distinct_activities` |
| 23(1)–(2) | 三类物质被盗、被抢、丢失或发生其他流入非法渠道情形时，案发单位立即控制、立即报警、同时依规向主管部门报告，缺一不可。公安机关接报或有证据证明可能流入非法渠道即须及时调查。对相关单位采取必要控制措施属权限。 | `incident_compliance`, `investigation_split`, `evidence_alone` |
| 26(1) | 公安机关有查缉需要，且地点和对象各符合至少一类，才确认本款检查权限。交通工具是受检对象。未确认公安机关身份时不判权限。 | `inspection_iff`, `wrong_inspector` |
| 27 | 娱乐场所是否尚未建立巡查制度与发现活动无关。发现本场所内毒品违法犯罪活动才触发立即报警。地点未核实且已发现活动时，报告义务未定。 | `venue_independence`, `venue_unknown` |
| 28 | 依法查获的毒品、吸食或注射用具、非法所得及其收益各自可触发收缴并依规处理。工具、设备、资金这一路径同时要求本人所有与直接用于实施。第三人资金若另属非法所得，仍有独立依据。 | `collection_iff`, `third_party_funds` |

第 25 条将具体办法交由国务院规定。[《麻醉药品和精神药品管理条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=1744&Query=)（2024-12-06 第三次修订）第 4、10 条分别规定管制及例外、实验研究条件和批准。[《易制毒化学品管理条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=149)（2018-09-18 第三次修订）第 2、17 条实行分类管理，第二、三类购买原则上事前备案，个人自用购买少量高锰酸钾无须备案。两条例依各自第 90、45 条自 2005-11-01 施行。第 21 条的制度列名不能直接推出每笔交易均须审批。

每次只核同一事件。单项证据缺失或冲突记未定。第 2 条的毒品属性、非法性、警戒区域范围和时效由外部核定。第 15 条规定公共场所预防责任，第 27 条仅核娱乐场所。第 28 条未写明一般发现人的送交程序。第 25 条与配套条例只作衔接，不计算处罚。
