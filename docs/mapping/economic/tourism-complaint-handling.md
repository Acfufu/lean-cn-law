## 移交旅游投诉后，还须告知谁？

模块 `CnLaw.Semantics.Economic.Tourism.ComplaintHandling`，命名空间 `CnLaw.Semantics.Tourism.ComplaintHandling`。

[《中华人民共和国旅游法》](https://lyfw.mct.gov.cn/site/special/details?id=1599)（`cn_05_045`）于 2018-10-26 第二次修正，[修改决定](https://www.guide.gov.cn/zwgk/fdzdgknr/flfg/gjfg/content_595519)自公布之日起施行。2026-12-19 核对下列引文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/旅游法` 一致。检索未见 2026-08-28 后通过的新版本。

受理机构把投诉及时移交有关部门，仍须告知投诉者。部门发现违法后移交职责外事项，另有书面通知要求。两项判断分别取证，不能用一张移交记录推定两项告知均已完成。

| 条款 | 核验范围和边界 | 证明 |
| --- | --- | --- |
| 87 | 依法检查中，有关单位或个人已提供文件、资料，却未如实说明，两项积极要求未同时满足。不判断拒绝、阻碍或隐瞒。 | `tourism_inspection_pair` |
| 88 | 县级以上人民政府旅游主管部门和有关部门在检查或处理举报、投诉时发现违反本法的行为，事项在职责外，须及时书面通知并移交有关部门查处。仅核该分支，不指定书面通知对象。 | `tourism_referral_pair` |
| 91 第 2 句 | 统一受理机构接诉后，及时处理或及时移交任一成立即满足途径要求。另查告知投诉者，告知未明则即使已移交，整体履行仍未定。 | `tourism_complaint_route`、`tourism_complaint_notice`、`tourism_transfer_not_enough` |
| 92 第 1 款第 3 项 | 旅游者与旅游经营者发生纠纷，查双方是否达成涵盖该纠纷的仲裁协议。协议效力及仲裁受理另查。 | `tourism_agreement_basis` |
| 93 | 对同一类纠纷，消费者协会、旅游投诉受理机构或有关调解组织主持调解，均须双方自愿。即使投诉处理和告知均完成，经营者明确不同意时仍不具备自愿基础。 | `tourism_voluntary_mediation`、`tourism_handling_without_consent` |
| 94 | 旅游者一方人数众多且有共同请求才满足本条推选条件。即使两项齐备，仲裁协议未明时协议基础仍未定。仅核共同门槛，不判代表人权限。 | `tourism_representative_conditions`、`tourism_representative_vs_agreement` |

主体或场景不符、未明时返回未定。适用场景内，必要条件一项明确不满足即可否定组合条件，其余证据不足的情况保留未定。否定只针对所查要件，不推导免责或处罚。检查合法性、部门职责、及时性、人数众多和共同请求由外部核实。证据矛盾须先标为未定。未据此认定法律缺陷。

配套规则另查[《旅游投诉处理办法》](https://zwgk.mct.gov.cn/zfxxgkml/zcfg/bmgz/202602/t20260211_964700.html)（第 32 条规定自 2026-03-15 施行）。第 4 条涉及投诉处理机构发现涉嫌违法的情形。第 13 条规定，4 人以上以同一事由投诉同一被投诉人，构成共同投诉，可推选 1 至 3 名代表人。该人数标准限于共同投诉，本模型不将其套用到旅游法第 94 条的协商、调解、仲裁、诉讼。
