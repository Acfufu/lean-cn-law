## 海南自由贸易港征收征用：补偿下限、旧宅拆除重建签约门槛与应急征用全链条

> 模块 `CnLaw.Semantics.Administrative.HainanFtp.ExpropriationCompensation`，命名空间 `CnLaw.Semantics.Administrative.HainanFtp.ExpropriationCompensation`。

[模型](../../../CnLaw/Semantics/Administrative/HainanFtp/ExpropriationCompensation.lean)依据2021年12月1日海南省第六届人民代表大会常务委员会第三十一次会议通过、海南省人民代表大会常务委员会公告第105号公布、自2022年1月1日起施行的《海南自由贸易港征收征用条例》建模（待补充全国目录键 `hainan_ftp_expropriation_2022`）。

补偿费支付期限以 `PeriodSpec.months 3` 的月数 3 计量，不折算为 90 天或其他固定天数；第21条两项期限以工作日计，具体到期日尚需结合法定工作日历核定。

| 条文 | 核心规范与判定边界 | Lean 证明 |
|---|---|---|
| 第 7 条 | 旧住宅区拆除重建项目中，已签订补偿协议的专有部分面积占比与业主人数占比均不低于 90% 时，方可对未签约部分房屋实施征收。模型以 `signedArea × 10 ≥ totalArea × 9` 与 `signedOwners × 10 ≥ totalOwners × 9` 的整数交叉相乘判定，避免浮点误差；面积或人数基数缺失时 fail-closed 返回 `false`，恰好达到 90% 的端点成立。 | `double_ninety_boundary` |
| 第 12 条 | 对被征收房屋及其他不动产价值的补偿，不得低于征收决定公告之日类似不动产的市场价格；等于市场价格即满足下限，低于市场价格不满足；评估价格未定时不推定达标。 | `art12_floor_boundary` |
| 第 15 条 | 征收补偿费应在补偿协议约定期限或决定公告发布之日起三个月内全额支付到位；发生迟延的，应加计适当利息。模型以 `art15PaymentPeriod := .months 3` 计量三个月，区分按时全额支付、迟延加计利息与未全额支付三种状态；超过 3 个月即进入迟延状态。 | `art15_payment_period_months`、`art15_payment_status_boundaries` |
| 第 16 条 | 仅在调用现有储备资源后仍不足、紧急采购后仍不足时，方可依法实施征用；存在多种应对方式时，应选择有利于最大限度保护组织、个人权益的方式。模型以递进阶段枚举及四项充要前置条件判定征用启动边界，以最小侵害选择条件约束替代方式选择。 | `emergency_requisition_precondition_boundary`、`least_restrictive_choice_boundary` |
| 第 18 条 | 应急征用凭证以当场发出为原则；特别紧急情况下无法当场发出的，应在实施征用开始后 48 小时内补发。枚举映射区分当场发出与 48 小时内补发两种方式；两者均不满足时为逾期。 | `emergency_voucher_issuance_boundary` |
| 第 21 条 | 征用实施单位应自返还交接手续结束后 30 个工作日内提出征用补偿建议；补偿金额确定后 15 个工作日内作出征用补偿决定并及时支付补偿费。两项期限起算基准不同，分别以已过工作日数判定，超过 30 个工作日提出建议或超过 15 个工作日作出决定均不满足时限。 | `art21_deadline_boundary` |
| 第 22 条 | 毁损但经维修能够恢复使用功能的，按必要维修费用补偿；灭失、无法维修、经维修无法恢复使用功能或维修费用超过毁损前价值的，综合重置成本、综合成新率、净残值等因素补偿；法律法规对补偿标准另有规定的从其规定。维修可行性未查明且无其他规定时返回 `none`；存在其他规定时优先适用其他规定。 | `art22_compensation_branch_boundary`、`art22_other_law_rule_priority` |
| 跨法桥接：《外商投资法》第 20 条第 2 款、《立法法》第 84 条第 3 款 | 《外商投资法》第 20 条第 2 款征收征用四要件（公共利益需要、法律依据、法定程序、及时公平合理补偿）经 `CnLaw.Semantics.ForeignInvestment.Regime.takingCheck` 与条例第 3 条程序合法及补偿公平合理原则、第 12 条市场价下限、第 15 条三个月内全额支付及迟延利息互相印证；条例作为海南自由贸易港法规，以法律规定为依据且限于海南自由贸易港范围内实施时满足《立法法》第 84 条第 3 款特殊授权要件（`CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid`），无须另行具备全国人大或全国人大常委会授权决定，欠缺法律规定依据或超出自由贸易港范围实施时不满足该要件。 | `foreign_investment_taking_bridge`、`hainan_ftp_expropriation_art84_bridge` |

**模型边界与待法学复核事项**

- **三个月期限口径**：第 15 条三个月以 `PeriodSpec.months 3` 计量，模型不做固定天数折算；具体到期日应结合起算日及公历月末规则，通过 `CnLaw.TimePeriod` 的 `Ymd` 与期限计算接口另行核定。第 18 条 48 小时为连续自然小时；第 21 条 30 个、15 个工作日仅以已过工作日数为输入，未内置法定节假日日历。
- **第 7 条适用前提**：旧住宅区拆除重建项目是否属于城市更新范围、专有部分面积与业主总人数的核定口径，以及已签约面积、已签约人数的真实性，均为待核外部事实；本模型仅判定双占比门槛是否达到。
- **第 22 条第（二）项评估因素**：条文仅列举重置成本、综合成新率、净残值等综合因素，未规定单一算术公式；本模型只分流补偿标准，不计算具体补偿金额，亦不替代评估或协商程序。
- **跨法桥接边界**：两项桥接定理仅在现有模型口径内核对所点名的上位法条款与条例相关条款的点对点契合，不构成对条例整体合法性、全部上位法约束或个案补偿额的穷尽审查，亦不替代法学复核。
