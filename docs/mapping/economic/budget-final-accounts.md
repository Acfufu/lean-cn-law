## 决算草案由谁编制，代编后由谁审查批准

模块 `CnLaw.Semantics.Economic.Budget.FinalAccounts`，命名空间 `CnLaw.Semantics.Budget.FinalAccounts`。

[《中华人民共和国预算法》](https://sjt.ln.gov.cn/sjt/sjzc/flfg/2026092410042787974/index.shtml)（`cn_05_019`）于 2018-12-29 第二次修正并施行。2026-12-19 核对辽宁省审计厅和[尉犁县政府转载文本](https://www.yuli.gov.cn/xjylx/c111578/202209/4343f28e8ed24131b802c78dd46f0090.shtml)，下列所引各款与固定镜像 `lexifina/china-law@8cfb75cf/法律/预算法` 一致。检索 2026-08-28 以后的修法信息，未见新版通过。

每次只查同一年度、同一级决算。先按法定机关取证，其他主体的行为不能替代。归属不明或证据矛盾时，该事实待核。并列要件全部成立才确认，任一明确为否即可否定该组合，其余待核。审查和批准分开取证，未获批准本身不能证明违法。

| 条款 | 核验问题和边界 | 证明 |
| --- | --- | --- |
| 20(2) | 全国人大常委会审查中央决算后，还要查批准记录。 | `central_accounts_decision` |
| 21(2,3) | 县级以上地方查本级人大常委会，乡、民族乡、镇查本级人大。两类记录分开输入。 | `local_accounts_decision`、`township_accounts_decision` |
| 22(1,4) | 全国人大财经委初审并提出意见。县、自治县、不设区的市、市辖区由本级人大常委会有关工作机构研究提出意见。各自另查常委会审查批准。 | `central_accounts_stages`、`county_accounts_stages` |
| 22(3) | 设区的市、自治州已设专委会时，查有关专委会初审及意见。未设时查常委会有关工作机构研究及意见。两项输出各问该路径是否适用且已完成。即使工作机构两项行为均已证实，设立情况不明时替代路径仍待核。 | `city_accounts_committee`、`city_accounts_substitute`、`city_accounts_unknown_body` |
| 23(1)、24(1)、25(1,2) | 中央查国务院编制与国务院财政部门具体编制，县级以上地方查本级政府与本级财政部门相应分工。可以是同一编制过程。即使两项和审查都已核实，批准仍可待核。 | `central_accounts_drafting`、`local_accounts_drafting`、`accounts_drafted_not_yet_approved` |
| 24(3)、21(3) | 省级政府批准且拟代编者为上一级政府，才确认符合乡镇代编条件。另查是否报乡镇人大及该人大是否审查批准。获准不推定已代编，报送不推定批准。 | `township_accounts_permission`、`township_accounts_retained`、`township_accounts_no_transfer` |

仅核表中职权及行为组合。未核邀请代表、反馈印发、实际先后和决算批复期限。路径未成立不能直接认定失职。未发现需要并列处理的竞争解释或可据此认定的立法缺陷。
