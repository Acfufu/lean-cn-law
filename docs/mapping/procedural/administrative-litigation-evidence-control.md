## 行政诉讼中谁来证明损害，法院能否调取和使用证据？

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.EvidenceControl`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.EvidenceControl`。

[《中华人民共和国行政诉讼法》](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250306_1958903.html)（`cn_09_002`）2017-06-27 第二次修正，2017-07-01 施行。国家统计局所载下列引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政诉讼法` 一致。

| 条.款 | 判断边界 | 证明 |
| --- | --- | --- |
| 33.2、43.3 | 即使法庭审查属实，以非法手段取得的证据仍不得作为定案根据。取得手段未明且已审查属实，两项检查的综合结果待核。 | `factual_basis_checks` `illegality_blocks_basis` `factual_basis_pending` |
| 38.2 | 行政赔偿、补偿案件中，原告无法就损害举证且原因在被告，才转由被告承担举证责任。原因排除则仍由原告举证。 | `damage_shift_test` `damage_shift_unresolved` |
| 39 | 法院可要求当事人提供或补充证据。仅要求补充也在范围内，对象身份未明时该项授权待核。 | `party_demand_scope` |
| 40 | 法院向有关行政机关、其他组织或公民调取证据时，若为证明行政行为合法，且被告作出行为时未收集该证据，则禁止调取。即使法院可以要求当事人补证，这项禁令仍成立。 | `legality_collection_bar` `judicial_collection_scope` `supplement_without_collection` |
| 42 | 可能灭失或以后难以取得，任一风险即可。拟申请人的诉讼参加人身份未明时，申请资格待核，法院仍可主动保全。 | `preservation_motion_scope` `preservation_court_scope` `preservation_without_verified_applicant` |

每次核对同一项证据。举证不能与归因分别核实。记录同时称原告能举证、被告导致其无法举证时，双方责任分配均待核。法院的权限只就所引条文判断，超出授权范围不推断其他依据下也无权。调取目的、原有收集情况、风险、真实性及取证手段由外部核实。两项定案检查均通过，仍不能推出法院必须采纳。
