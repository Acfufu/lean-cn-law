## 外商投资中的平等参与、资金汇兑与技术信息保护

模块 `CnLaw.Semantics.Economic.ForeignInvestment.Protection`，命名空间 `CnLaw.Semantics.ForeignInvestment.Protection`。

[《中华人民共和国外商投资法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b8551debdf8a4ddd91a9cb1bdb80dd9e.html)（`cn_05_055`）于2019-03-15通过，2020-01-01施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=66447)标为现行有效。所引文字与固定镜像一致（`lexifina/china-law@8cfb75cf/法律/外商投资法`）。

| 条款 | 事实与边界 | 证明 |
| --- | --- | --- |
| 15(1–2) | 依法参与制定时受差别待遇，与国家制定的强制性标准适用不平等分别核查。未参与制定也可核查适用。 | `standard_application_independent`、`standard_voice_independent` |
| 16(1) | 政府采购中，具备依法竞争资格却受阻，纵使产地未明也能核查。标的平等待遇另查产品在境内生产或服务在境内提供。 | `procurement_domestic_test`、`procurement_competition_test`、`procurement_barrier_without_origin` |
| 16(1) | 外商投资企业身份未确立时，采购与标准两组判断均未决。 | `unverified_enterprise_treatment` |
| 21(1) | 外国投资者身份未确立、款项未归入明列范围或币种未明，两方向均未决。“等”未用来自动准许或排除其他款项。 | `remittance_missing_class`、`remittance_investor_scope` |
| 21(1) | 人民币和外汇均可。境内出资、利润、资本收益、资产处置所得、知识产权许可使用费及清算所得分别核汇入和汇出是否合法。补偿和赔偿也按方向分别核查，且均须依法取得。 | `remittance_award_outbound`、`remittance_award_directions`、`remittance_ordinary_directions` |
| 22(1–2) | 行政机关或其工作人员利用行政手段强制转让技术，即使知识产权侵权不成立也触及禁令。已认定侵权也不能替代行政手段要件。 | `forced_transfer_elements`、`forced_transfer_without_infringement` |
| 23(1) | 履职知悉外国投资者或外商投资企业的商业秘密即负保密义务。未泄露时，另一路径须向他人提供且该提供违法。 | `investment_secrecy_duty`、`investment_illegal_supply`、`investment_confidentiality_facts` |
| 23(1) | 行政主体无法归类时，保密判断与强制转让禁令均未决。 | `investment_unknown_actor` |
| 39(1) | 工作人员泄露或非法向他人提供履职知悉的商业秘密即触发处分，刑责另须构成犯罪。该分支事实已否定却称同一行为在此分支构成犯罪时，两项均待复核。 | `investment_staff_leak`、`investment_staff_crime`、`investment_staff_discipline_facts`、`investment_staff_criminal_facts`、`investment_staff_conflict` |
| 39(1) | 本条商业秘密分支未重列第23条权属。权属未明时，工作人员泄露或非法提供履职知悉的商业秘密仍触发处分。只知机关行为不能归责个人。 | `investment_secret_owner_pending`、`investment_supply_owner_pending`、`investment_agency_no_attribution` |

每次核同一主体和事项。否定只表示所查要件不齐。资格、地点、合法性、强制性、商业秘密属性及犯罪构成均需外部核定。第39条限外商投资工作中的商业秘密分支，不判断中标、具体罪名或其他失职行为的后果。

第20、25、26条的征收、政策承诺与投诉救济见[既有专题](foreign-investment-regime.md)。
