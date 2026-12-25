## 《拍卖法》拍卖标的、瑕疵告知与瑕疵责任（`CnLaw/Semantics/Economic/MarketRegulation/AuctionSubjectDisclosure.lean`）

模块 `CnLaw.Semantics.AuctionSubjectDisclosure`，命名空间 `CnLaw.Semantics.AuctionSubjectDisclosure`。

依据 `corpus/auction_law.md` 第 6、7、8、18、27、28、33、41、42、43、58、61 条（2015-04-24 第二次修正）。标的权属与可处分性、禁止买卖、审批与文物鉴定许可、瑕疵说明、评估、委托材料、免责声明等构成事实由外部三值事实核定；赔偿数额、行政处分与第四款指向的产品质量法责任不在模型内。

期间输入适用范围：第 61 条第 3 款的一年期间由 `limitationWithin` 以“依法核定的期间截止日”和“请求日”两个公历日期比较，不用固定 365 日近似。起算点为知道或者应当知道权利受到损害之日；周年对应日、闰年 2 月 29 日等无对应日时的月末规则（《民法典》第 200、202 条）、法定休假日顺延及诉讼时效中止、中断等调整（第 203 条及相应规定）均由外部依法核定后体现在截止日中，模型只判请求日是否晚于截止日。`anniversary_in_leap_year` 以 2023-03-01 至 2024-03-01 相隔 366 日的闰年周年为例：周年当日仍属期间内，次日才超期。

| 条款与边界 | 可执行定义 | 全称定理 |
|---|---|---|
| 第 6、7 条：委托人所有或依法可以处分，且不属禁止买卖范围 | `subjectRights`, `subjectEligible` | `subjectRights_iff`, `subjectEligible_iff`, `prohibited_subject_ineligible`, `no_right_no_disposal_ineligible` |
| 第 8 条第 1 款：需审批标的的拍卖前审批；违反为需审批而未批准 | `approvalSatisfied`, `approvalViolation` | `approvalSatisfied_iff`, `approvalViolation_iff` |
| 第 8 条第 2 款：文物拍卖须经住所地文物行政部门鉴定、许可 | `relicApprovalSatisfied` | `relicApprovalSatisfied_iff` |
| 第 18、27 条：拍卖人向竞买人说明瑕疵；委托人向拍卖人独立说明来源（即使无瑕疵未说明亦违约）与瑕疵 | `auctioneerNondisclosure`, `principalNondisclosure` | `auctioneerNondisclosure_iff`, `principalNondisclosure_iff`, `principal_unexplained_origin_without_defect_breaches` |
| 第 28 条：国有资产需评估的应经评估机构评估并确定保留价 | `evaluationSatisfied` | `evaluationSatisfied_iff`, `missing_evaluation_fails` |
| 第 33 条：法律、行政法规有特别条件时竞买人应具备 | `bidderConditionSatisfied` | `bidderConditionSatisfied_iff` |
| 第 41、42 条：委托人提供身份、权属或处分证明及其他资料；接受委托应签书面合同 | `principalDocuments`, `acceptanceFormalized` | `principalDocuments_iff`, `missing_identity_fails`, `acceptanceFormalized_iff`, `accepted_without_writing_fails` |
| 第 43 条第 2 款：鉴定结论与合同载明不符时可要求变更或解除 | `discrepancyRemedy` | `discrepancyRemedy_iff` |
| 第 58 条：无权处分责任；拍卖人明知时承担连带责任 | `principalSubjectLiability`, `auctioneerJointLiability` | `principalSubjectLiability_iff`, `auctioneerJointLiability_iff`, `auctioneer_unaware_no_joint_liability` |
| 第 61 条第 1 款：未说明瑕疵造成损害的赔偿责任；属委托人责任时追偿 | `defectDamages`, `auctioneerRecourse` | `defectDamages_iff`, `auctioneerRecourse_iff` |
| 第 61 条第 2 款：拍卖前声明不能保证真伪或品质的免责 | `warrantyLiability` | `warrantyLiability_iff`, `disclaimer_excludes_warranty` |
| 第 61 条第 3 款：一年期间以依法核定的截止日与请求日比较 | `limitationWithin`, `defectClaim` | `limitationWithin_iff`, `defectClaim_iff`, `claim_after_one_year_barred`, `anniversary_in_leap_year` |
