## 海南自由贸易港外商投资准入开放边界、跨境资金自由汇兑与政府守信践诺

> 模块 `CnLaw.Semantics.Economic.HainanFtp.ForeignInvestment`，命名空间 `CnLaw.Semantics.Economic.HainanFtp.ForeignInvestment`。

[模型](../../../CnLaw/Semantics/Economic/HainanFtp/ForeignInvestment.lean)按2025年7月30日海南省第七届人民代表大会常务委员会第十九次会议通过、海南省人民代表大会常务委员会公告第77号公布并自公布之日起施行的《海南自由贸易港外商投资条例》（待登记键 `hainan_ftp_foreign_investment_2025`）正式文本建模。

事实要件采用三值状态 `FactStatus`，未核定时保持 `.undetermined`。资金类别仅映射条例明列七项，“等”字不排除其他合法资金；限制是否“违法”属外部法律评价，合法限制（如法定外汇管理、反洗钱措施）不落入第24条第1款禁止范围。

| 条文 | 核心规范与判定边界 | Lean 证明 |
|---|---|---|
| 第3条第2款、第33条第1款 | 海南自由贸易港实施特别适用的外商投资准入负面清单：清单外适用准入前国民待遇，清单内适用特别管理措施；办理企业登记注册、项目核准或备案、行业许可等事项时触发准入负面清单审核职责。 | `admission_tracks_dichotomy`、`art33_review_obligation_triggered` |
| 第7条 | 外商投资企业依法平等适用各项支持政策；制定七类与生产经营密切相关的政策措施须进行公平竞争审查，不得直接或变相歧视外商投资企业，歧视性措施即使审查完备仍属禁止。 | `discriminatory_policy_always_prohibited`、`fair_review_required_absent_discrimination` |
| 第8条第2款 | 政府采购不得实行差别或歧视待遇、不得以不合理条件限定供应商、不得对境内生产产品和内资企业区别对待；三项禁止任一成立即破坏平等参与。 | `procurement_prohibitions_break_equal_access` |
| 第33条第2款 | 部门共享可得的投资信息不得重复要求报送，不得要求与外商投资无关的信息，不得将报送投资信息作为企业登记或其他手续前置条件。 | `art33_reporting_prohibitions` |
| 第24条第1款 | 出资、利润、资本收益、资产处置所得、知识产权许可使用费、依法获得的补偿或者赔偿、清算所得七类合法资金及收益，均可以人民币或外汇自由汇入汇出；无限制时自由汇兑，合法限制予以保留，违法限制一律禁止（含币种、数额、频次等限制）。 | `art24_all_categories_both_currencies_free`、`art24_unlawful_restriction_always_prohibited` |
| 第26条 | 行政区划调整、政府换届、机构或职能调整、相关责任人更替四类事由不得作为违约毁约或变更抗辩；仅国家利益、社会公共利益需要可依法定权限和程序改变，并须及时、公平、合理补偿；其他事由未决。 | `art26_listed_grounds_never_excuse_breach`、`art26_public_interest_lawful_iff` |
| 跨法桥接：《外商投资法》第4、20、25、34、36条；《立法法》第84条第3款 | 特别负面清单外国民待遇与《外商投资法》第4条第2款清单外国民待遇核对轨道一致，禁止领域触发第36条第1款恢复原状与违法所得没收；第26条与第25条第1、2款履行承诺及公共利益变更补偿结构同构，并与第20条第2款征收征用补偿的法定程序及及时、公平、合理要件对齐；第33条第2款与第34条第2款信息报告禁令一致；条例作为海南自由贸易港法规须依法律规定制定并限于自贸港范围内实施，方满足《立法法》第84条第3款。 | `art3_art33_admission_upper_bridge`、`art26_upper_regime_bridge`、`art26_taking_compensation_bridge`、`art33_reporting_upper_bridge`、`hainan_ftp_foreign_investment_art84_bridge` |

**模型边界与待法学复核事项**

- **第24条“等”字与“违法限制”判断**：七类资金为明列示例，其他合法资金是否同样享受自由汇兑须结合外汇管理规范核定；合法限制与违法限制的界线属外部法律评价，模型仅作三分输入，不自行判断限制合法性。
- **第26条事由竞合**：四类禁止事由与公共利益需要在个案中可能并存，须先核定实际变更主因；补偿标准仅分解为及时、公平、合理三项状态，不计算具体补偿数额。
- **跨法桥接边界**：桥接定理仅在现有模型口径内核对所点名的上位法条款与条例相关条款的点对点契合，不构成对条例整体合法性或全部上位法约束的穷尽审查，亦不替代法学复核。
