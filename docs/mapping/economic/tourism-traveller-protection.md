---

## 旅游者何时可以求助，何时须配合安全措施？

模块 `CnLaw.Semantics.Economic.Tourism.TravellerProtection`，命名空间 `CnLaw.Semantics.Tourism.TravellerProtection`。

[《中华人民共和国旅游法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html)（`cn_05_045`）于 2018-10-26 第二次修正公布，[该版当日施行](https://www.yzcity.gov.cn/cnyz/whly/201811/e11b8d8215914136ac81ddbd64e257f0.shtml)。2026-12-19 核对，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/旅游法` 一致。

同一旅游者遇险后可以请求救助，同时可能负有配合义务。即使违反警示规定，也不能单凭这一点否定救助请求。以下按同一事项分别核对各项条件。

| 条款 | 事实与判断 | 定理 |
| --- | --- | --- |
| 9.1–2 | 面对旅游经营者的强制交易，即使尚未购买也可拒绝。知情权按本人购买的对象核对，经营者身份待核不妨碍这一判断。 | `traveller_trade_routes` |
| 11 | 逐项核对便利或优惠。旅游活动中，残疾人、老年人、未成年人中任一身份须与该身份的具体待遇依据匹配，也可另证其他适用依据。仅有身份且依据未明，保留待核。 | `traveller_benefit_routes` |
| 12.1–2 | 人身或财产安全遇险即可请求救助和保护。只有危险、尚无侵害时，第2款的赔偿权条件未满足。侵害成立也不据此确定赔偿人或金额。 | `traveller_danger_and_injury`, `traveller_danger_alone` |
| 13 | 在旅游活动中，分别核对是否未爱护旅游资源、未保护生态环境。已查明违反前一项时，后一项仍可待核。 | `traveller_stewardship_checks` |
| 15.2 | 国家为应对重大突发事件暂时限制旅游活动，可独立触发配合义务。另一途径同时核对实施者（有关部门、机构或旅游经营者）和措施性质（安全防范或应急处置）。 | `traveller_cooperation_routes` |
| 15.3 | 违反适用安全警示规定独立构成责任事由。只凭不配合，还须核实同一措施属于第2款。未违反警示且措施资格不明、不予配合时，事由待核。 | `traveller_responsibility_routes`, `traveller_warning_independent` |
| 12.1、15.3 | 旅游者违反警示规定且人身或财产安全遇险，救助请求权与责任事由同时成立。 | `traveller_rescue_despite_breach` |
| 16.1–2 | 出境查境外、入境查境内非法滞留。未随团也适用滞留禁令。擅自分团或脱团另须随团出境或入境。 | `traveller_crossing_checks`, `traveller_stay_without_group` |
| 9、11、12、13、15、16 | 对应主体身份未确证时，该主体的判断待核。例如出境身份未明，不能据此确认两项禁令均未违反。 | `traveller_scope_unresolved` |

主体资格包括本法适用性。事实由外部核定，证据冲突未解时将该事实记为待核。否定仅指所检查的条件不成立。第 13 条只取资源和生态两项，第 15 条第 1 款的告知和警示义务不在本次范围内，实际违反警示规定由外部核定。责任形式、份额和处罚另查。
