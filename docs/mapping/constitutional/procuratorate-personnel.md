## 检察人员任免、撤换与助理转任

模块 `CnLaw.Semantics.Constitutional.Procuratorate.Personnel`，命名空间 `CnLaw.Semantics.Procuratorate.Personnel`。

[《中华人民共和国人民检察院组织法》](https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml)（`cn_02_004`）于 2018-10-26 修订，依第 53 条自 2019-01-01 施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=2)列明该版。2026-12-18 核对，所引 8 款与固定镜像 `lexifina/china-law@8cfb75cf/法律/人民检察院组织法` 一致。检索未见 2026-08-28 后修改本法的决定。

| 条款 | 改变结果的事实 | 定理 |
| --- | --- | --- |
| 37 | 最高检检察长由全国人大选举或罢免。副检察长、检察委员会委员和检察员须由检察长提请全国人大常委会任免。最高检适用范围未确认时，各职务均待核。 | `spp_personnel_routes`、`spp_personnel_scope_unresolved` |
| 38(1–2) | 通常地方院检察长由本级人大选举或罢免，还须报上一级院检察长提请其同级人大常委会批准。已提请、批准未核，结果仍未定。 | `local_chief_approval_chain`、`local_chief_awaits_approval` |
| 38(1,3) | 通常地方院另三职查本院检察长提请及本级人大常委会任免。省级院分院四职包括检察长，均查省级院检察长提请及省级人大常委会任免。职务不明时各路径均未定。 | `local_nonchief_proposal`、`provincial_branch_four_posts`、`procuratorate_unknown_post` |
| 39(2) | 全国或省级人大常委会根据本级院检察长建议，可以撤换下级院检察长、副检察长或检察委员会委员。职务未核则未定。单就检察员职务，通常任免可以完成，本款撤换列举仍不涵盖。 | `procuratorate_replacement_limits`、`replacement_missing_post`、`prosecutor_appointment_not_replacement` |
| 41(2) | 最高检员额查商有关部门和最高检确定。地方员额另查省域总量控制与动态管理。仅核实总量控制时，动态管理未核与已知未实行的结果不同。 | `procuratorate_quota_requirements`、`local_quota_dynamic_pending` |
| 42(1) | 法律职业资格与其他法定条件须兼备。初任另须遴选委员会审核专业能力。未审核时，初任、初任身份未核、非初任分别对应审核要求未满足、未定、无此项欠缺。 | `prosecutor_selection_checks`、`prosecutor_first_review_boundary` |
| 43(2) | 符合任职条件且经遴选的检察官助理可以依程序获任。任职条件齐备时，明确未经遴选则不满足前提，遴选情况不明则待核。任命记录不改变前提判断，确认整条路径完成还须核实依程序任命。身份或记录一致性未确认时两项均未定。 | `assistant_selection_before_appointment`、`selected_assistant_not_automatically_appointed`、`assistant_scope_unresolved`、`assistant_eligibility_eq`、`assistant_completion_eq` |

一次核对同一事项中的一个职务。兼任委员的检察员须按所涉职务分别查。机关层级、院别、材料一致性以及步骤是否依序发生由外部核实。任免、撤换或员额管理的主体范围未确认时，相应判断未定。否定仅表示所查条件不齐，不能据此判定任免无效。

第 38 条第 3 款单查分院明示程序，不把分院等同于第 16 条的派出机构。第 41 条不计算员额数。第 42 条只核第 1 款前两句，其他法定条件由外部核实。第 43 条的遴选与初任专业能力审核分查。上述证明不判断个案资格，也不证明整条已获独立核验。
