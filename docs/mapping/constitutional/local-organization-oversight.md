## 地方人大监督中，谁能提议调查，哪些报告须分别核实？

模块 `CnLaw.Semantics.Constitutional.LocalOrganization.Oversight`，命名空间 `CnLaw.Semantics.LocalOrganization.Oversight`。

[《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》](https://www.hnrd.gov.cn/content/2022/03/15/11012496.html)（`cn_02_001`）于 2022-03-11 第六次修正并公布，[2022-03-12 施行](https://www.court.gov.cn/zixun/xiangqing/350581.html)。2026-12-19 核对湖南人大网全文，所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/地方各级人民代表大会和地方各级人民政府组织法` 一致。检索 2026-08-28 后的修改决定，未见本法新修订。

| 条.款 | 核验边界 | 证明 |
| --- | --- | --- |
| 57.1 | 代表资格审查委员会须审查代表选举是否符合法律规定。只核选举材料而未查合法性，不能认定完成该项审查。 | `credentials_review_scope` |
| 58.1 | 主任会议未提议时，书面联名人数至少为全体常委会组成人员的五分之一，非整数向上取整。全体 25 人时，4 人不足，5 人和 6 人均足。主任会议提议情况不明时，足额联名仍成立。 | `inquiry_written_fifth`, `inquiry_unverified_chair`, `inquiry_adjacent_counts` |
| 58.1 | 主任会议可独立提议。缺数、总数为零或联名数超过总数时，仅联名途径未定。提议成立后仍须全体会议决定组织，明确未同意时两步合看不成立。 | `inquiry_chair_independent`, `inquiry_missing_counts`, `inquiry_inconsistent_counts` |
| 58.3 | 调查委员会应向本级常委会提出报告。已报但拟议决议未依据该报告时，报告义务已履行，决议依据不成立。作决议属可选。 | `inquiry_resolution_basis` |
| 59.3 | 市辖区、不设区的市的人大常委会在街道设立工作机构后，分别核联系辖区代表和向常委会报告。可以已联系而未报告。 | `street_contact_and_report` |
| 60.1 | 对县级以上地方人大常委会工作机构，核联系代表机制是否已建立并健全。即使有一次联系记录，缺少机制证据仍未定。 | `liaison_mechanism_test`, `street_contact_without_mechanism` |
| 66.1 | 地方政府已公开信息时，依法、及时、准确缺一不可。已知不准确即不满足，其他两项成立而准确性未知则未定。 | `local_disclosure_criteria` |
| 69.1 | 地方政府在县级以上且本级人大闭会时须向本级常委会报告。县级包括在内。已经报告仍触发义务，但不再属于尚未报告。公开信息不能替代报告证据。 | `recess_reporting_trigger`, `recess_reporting_outstanding` |

主体身份与材料一致性由外部核定，适用性未确认时返回未定。调查提议只计同一特定问题、同一本级常委会的不同成员书面联名。表中各项分别取证，不从提议推定调查委员会已经成立，也不从合法性审查推定选举合法。机制是否健全、公开是否及时须另行评价。未核人选、其他街道职责、一般报告关系或逾期责任。未发现有依据的竞争解释或立法缺陷。
