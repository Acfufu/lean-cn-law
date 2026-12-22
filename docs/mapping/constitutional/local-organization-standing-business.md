## 地方人大常委会换届、联名提出议案与质询案及人事程序

模块 `CnLaw.Semantics.Constitutional.LocalOrganization.StandingBusiness`，命名空间 `CnLaw.Semantics.LocalOrganization.StandingBusiness`。

[《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》](https://wb.flk.npc.gov.cn/flfg/PDF/44f2b4433377411b91c4ea4e29ef34df.pdf)（`cn_02_001`）于 2022-03-11 第六次修正并公布，[2022-03-12 施行](https://www.court.gov.cn/zixun/xiangqing/350581.html)。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf)列此版本。2026-12-19 核对公报及[新华社受权发布文本](https://www.xinhuanet.com/politics/2022-03/12/c_1128462891.htm)，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/地方各级人民代表大会和地方各级人民政府组织法` 一致。检索未见 2026-08-28 后通过的修改或废止决定。

| 条款项 | 判断范围与边界 | 定理 |
| --- | --- | --- |
| 48 | 任期随本级人大。任期已满、下届本级人大尚未选出新常委会时，原常委会仍行权。新常委会选出即结束，选出情况不明则待核。 | `standing_handover_status`, `standing_holdover_iff` |
| 52.3 | 本级常委会组成人员联名，县级至少 3 人，省、自治区、直辖市、自治州、设区的市至少 5 人。“以上”含本数。层级未分清时，2 人不足，3、4 人待核，5、6 人达标。 | `standing_joint_bands`, `standing_joint_neighbors`, `standing_joint_bad_counts` |
| 52.3 | 议案还须属本级常委会职权。主任会议可直接决定是否提请审议。选择先交有关专门委员会的路径时，作决定前须完成审议并提出报告。达标不保证提请。 | `standing_motion_conditions`, `standing_review_order` |
| 53.1 | 质询案适用相同联名人数，另须在常委会会议期间书面提出，写明对象、问题和内容。受质询机关是否在本款范围内另核。县级 3 人会外提出，即使文书齐备也不符合会期要求。 | `standing_inquiry_conditions` |
| 52.3、53.1 | 总数为 0 或联名多于在任总数，两类提出判断均待核。单纯缺数时，若其他必要条件已明确不满足，仍可否定该路径，否则待核。 | `standing_inconsistent_filings`, `standing_missing_signatures` |
| 54.2.3 | 主任会议对议案、决定草案或决议草案暂不交付表决时须提出下一步处理意见。已提出意见会消除待办状态，仍保留触发记录。 | `standing_deferred_followup` |
| 55 | 主任因健康不能工作或缺位即有推选事由。常委会须从副主任中推选 1 人，0 人和 2 人均不合。符合条件的代理在主任恢复健康或人大选出新主任时结束。 | `standing_deputy_count`, `standing_deputy_neighbors`, `standing_proxy_selection`, `standing_proxy_endpoints` |
| 56.2 | 代表资格审查委员会主任委员、副主任委员和委员的人选须为常委会组成人员，由主任会议提名。提名合格而常委会任命待核时，只确认前一步。 | `standing_credentials_stages` |
| 52.3、56.2 | 否认审议却确认审议后报告，或否认提名却确认提名后任命，相应程序待核。 | `standing_conflicting_sequence` |
| 48、52–56 | 适用主体、事项或记录一致性未确认时，各程序入口均返回未决。单独的人数检查不认定主体资格。 | `standing_unverified_scope` |

联名人数按本级不同在任组成人员计，层级未分清限于已知属于两档之一。质询对象须另核为本级人民政府及其工作部门、监察委员会、人民法院或人民检察院。时间顺序由外部记录核定。代理的起始事由和此后终止事件分别取证。未决表示事实不足、记录冲突或超出范围，否定只针对所核条件。

本专题不判断第 51 条会议出席和表决票数，不推断质询答复、个人任期、免职效力或法律责任。上述边界未显示有依据的竞争解释或立法缺陷。
