## 《刑法》危害药品安全、危害食品安全与非法行医犯罪（第140、141、142、142条之一、143、144、149、150、336条）

[《中华人民共和国刑法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023-12-29 修正，2024-03-01 施行，`cn_08_001`）第一百四十条、第一百四十一条、第一百四十二条、第一百四十二条之一、第一百四十三条、第一百四十四条、第一百四十九条、第一百五十条、第三百三十六条；配套核对三部经官方核验的现行司法解释：
- [《最高人民法院、最高人民检察院关于办理危害药品安全刑事案件适用法律若干问题的解释》](https://www.court.gov.cn/fabu/xiangqing/348451.html)（高检发释字〔2022〕1号，2022-03-06 施行，废止法释〔2014〕14号、法释〔2017〕15号）；
- [《最高人民法院、最高人民检察院关于办理危害食品安全刑事案件适用法律若干问题的解释》](https://www.court.gov.cn/fabu/xiangqing/339531.html)（法释〔2021〕24号，2022-01-01 施行，废止法释〔2013〕12号）；
- [《最高人民法院关于审理非法行医刑事案件具体应用法律若干问题的解释》](https://www.court.gov.cn/fabu/xiangqing/33031.html)（法释〔2008〕5号，2008-05-09 施行；经[《最高人民法院关于修改〈关于审理非法行医刑事案件具体应用法律若干问题的解释〉的决定》](http://gongbao.court.gov.cn/Details/7030745e7f26d8d9ed467a314ebcbb.html)法释〔2016〕27号修正，2016-12-20 施行）。

跨 PR 条款分工：第 140、149、150 条与 #2746（`CounterfeitGoods.lean`）存在交叉，本模块专注危害药品/食品安全场景下的第 149 条兜底择一重处与第 150 条排除第 336 条单位犯罪衔接，一般伪劣商品阶梯归 `CounterfeitGoods.lean`。

模块 `CnLaw.Semantics.Criminal.GeneralProvisions.FoodAndDrugSafetyCrimes` · 命名空间 `CnLaw.Semantics.Criminal.GeneralProvisions.FoodAndDrugSafetyCrimes`。

| 条款 / 依据 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 刑法 141、142；药品解释 1–6、18 | 第141条假药罪系行为犯，零金额、零实害即入基本档；第142条劣药罪系实害犯，无严重人体健康危害时任意金额均不入罪，且药品解释第5条第3款仅援引第4条第1–5项，不含纯金额升档。同步建模医疗使用单位有偿销售/无偿提供二分与第18条民间配方及非营利自救互助安全港。 | `art141_vs_art142_entry_gate_asymmetry`, `art141_tier_classification_iff`, `art142_tier_classification_and_no_money_escalation`, `art141_art142_medical_provider_and_safe_harbor` |
| 刑法 142-1；药品解释 7、8 | 第142条之一列举四项行为，均以“足以严重危害人体健康”为入罪门；二档50万元门槛仅适用第1、2项行为，第3、4项不以纯金额升格。与第141、142条竞合时逐档从一重：第141条一档（并处罚金）重于第142条之一一档（并处或单处罚金）；第142条之一二档（3–7年）重于第141条一档；第141条二/三档与第142条一/二档均重于第142条之一二档。 | `art142_1_entry_and_tier_iff`, `art142_1_concurrence_heavier_provision_wins` |
| 刑法 143、144；食品解释 1–9、25 | 第143条为具体危险犯（须足以造成严重食物中毒或食源性疾病）且解释第4条三档全为人身实害/群体中毒，无纯金额三档通道；第144条为行为犯，金额达50万元即入三档并直接联动第141条最高死刑档。解释第3/7条“六个月以上”与第25条“二年内”均以精确格里高利历（`Ymd.addMonthsClamped? 6` 与 `Ymd.addYearsClamped? 2`）判定，拒绝 180/730 固定日数近似。 | `art143_vs_art144_entry_gate_and_death_linkage`, `art143_tier_classification_and_no_money_tier3`, `art144_tier_classification_and_toxic_substances`, `food_calendar_six_month_and_two_year_windows` |
| 食品解释 10；药品解释 10 | “明知”与“主观故意”均采用三层隔离：第一层判定法定推定因子是否触发；第二层由经查证属实的反证阻断推定通道，但不强行覆写最终综合认定为否定；第三层仅由定罪函数消费独立综合认定，异常信号与未定综合认定结合时保持未定，绝不自动定罪。 | `art144_knowing_three_layer_separation`, `drug_intent_three_layer_separation` |
| 刑法 140、149；药品解释 15、17、20；食品解释 13、21 | 第141–148条不构成但销售金额达5万元时转第140条兜底；两罪竞合时50万元（7–15年）与200万元（15年/无期）分别反超第143/142-1条二档及第141/144条二档。二倍罚金一般下限在涉案金额为0分时坍塌为0分；以互斥分项字段核算已收、可得违法收入与排除已售之未售货值，从结构上杜绝双重计价。 | `art149_fallback_and_concurrence_with_art140`, `drug_and_food_fine_floor_and_zero_collapse`, `monetary_mutual_exclusion_accounting_no_double_count` |
| 刑法 336；法释〔2008〕5号、法释〔2016〕27号 1–5 | 显式参数化 2008 版与 2016 修正版：2016 版删除原第1条第2项“个人未取得《医疗机构执业许可证》开办医疗机构”。三档覆盖1人/3人轻度残疾与1人中度以上残疾边界；第4条第2款非直接、主要原因致人死亡不入三档而可转入一档情节严重；第2条第4项两次卫生行政处罚原文未设期间窗口（与食品解释二年窗口形成跨解释不对称）；第336条第2款四类非法节育手术与解释第5条竞合逐档比较。 | `art336_edition_split_2008_vs_2016`, `art336_p1_tier_classification_and_death_causation`, `art336_repeat_admin_penalty_no_time_window_asymmetry`, `art336_p2_family_planning_surgery_and_concurrence` |
| 刑法 150；药品解释 17；食品解释 23 | 第150条涵盖第140–148条（含141、142、142-1、143、144条），实行单位判处罚金且直接责任人员 1:1 适用自然人定罪量刑标准；第336条不在第150条范围内且无单位犯罪明文，不成立单位犯罪。同步证明七罪法定最高主刑分布及三值未定要件的保守闭环。 | `art150_unit_crime_scope_and_threshold_invariance`, `art141_art144_death_penalty_ceiling_comparison`, `drug_and_food_three_valued_undetermined_preservation` |
| 食品解释 16–18；药品解释 13 | 上游涉食品非法经营罪（刑法第225条）按经营额 10万/50万 或违法所得 5万/25万 双通道分档；倒卖医保骗保药品明知达5万元入第312条，指使骗保入第266条，且上游购药人是否被追责对下游定罪完全无关。 | `food_ji_art18_illegal_business_thresholds`, `drug_ji_art13_medicare_fraud_drug_resale` |

验证结果：`lake build CnLaw.Semantics.Criminal.GeneralProvisions.FoodAndDrugSafetyCrimes`（0 错误、0 警告）；`check_time_period_hygiene.py`（0 阻塞问题）；`check_semantics_conformance.py`（`ARCHITECTURE PASS`：0 项架构问题）；`semantic_mutation_check.py --check-downstream --jobs 2`（20/20 变异拦截，0 存活）；24 条公开定理 `#print axioms` 均仅在 `{propext, Classical.choice, Quot.sound}` 范围内。全国覆盖登记见 [`data/semantic_coverage/criminal-food-drug-safety-crimes.json`](../../../data/semantic_coverage/criminal-food-drug-safety-crimes.json)。

### 实际输出与已证明范围说明

1. 各模型实际类型化输出：
   - 罪名分档模型（`art141ClassificationModel`、`art142ClassificationModel`、`art142_1ClassificationModel`、`art143ClassificationModel`、`art144ClassificationModel`、`art336P1ClassificationModel`）返回 `Option <Tier>`，区分确定不构罪（`some .notConstituted`）、确定入档与因关键三值事实/日期未定而保守挂起（`none`）；`art140ClassificationModel`、`art336P2ClassificationModel`、`foodIllegalBusinessTierModel` 返回确定档次枚举；`drugMedicareResaleModel` 返回 `Option MedicareFraudDrugRoute`。
   - 竞合模型（`art142_1ConcurrenceModel`、`art336ConcurrenceModel`、`art149FallbackAndConcurrenceModel`）基于 `PenaltyBand`（最高主刑形态、最低有期月数、拘役/管制刚性、财产刑强制性）返回 `Option ConcurrenceWinner` 或 `Art149Route`。
   - 三层主观隔离模型（`foodKnowingThreeLayerModel`、`drugIntentThreeLayerModel`）返回 `ThreeLayerKnowledgeAssessment`，分别输出 `presumptionBasisAvailable`、`rebuttalBlocksPresumption`、`presumptionChannelUsable` 与 `finalHolisticFinding`。
   - 公历期间模型（`foodDurationAtLeastSixMonthsModel`、`foodWithinTwoYearsAdminPenaltyModel`）返回 `TimeOutcome Bool`；金额与罚金模型（`twoTimesAmountFineFloorModel`、`art140FineBoundsModel`、`drugAmountAccountingModel`、`foodAmountAccountingModel`）返回精确整数分（`Nat` 或 `Nat × Nat`）；单位犯罪模型（`art150UnitCrimeModel`）返回 `UnitCrimeLiability`。
2. 普遍（`∀`）已证明范围与边界见证：
   - 全部 24 条公开定理均含对任意金额、任意案情记录、任意法定刑档、任意证据组合或任意公历日期的普遍（`∀`）刻画（涵盖入罪门不对称、第142/143条金额无关性、三层明知隔离与不变性、互斥分项单次计价等价、2008/2016 版别分流、第336条非直接原因不入三档、第150条 1:1 门槛不变性与第336条缺口、上游医保追责无关性及三值未定保守闭环）。
   - 同步固定全部关键数值 ±1 边界见证：金额 5万/10万/20万/25万/50万元 ±1 分、伤残/中毒人数 1/2/3/4/5/9/10/29/30 人、行政处罚次数 1/2 次、以及跨越 2024 闰年的 731 天“二年内”与 181/182 天“六个月以上”格里高利历边界见证；并以位置固定自检覆盖全部 44 个 `LegalModel` 主法源与全部辅助法源条号款号。
3. 未建模的外部事实与规范边界：
   - 本模块不替代以下外部司法判断：涉案药品依《药品管理法》第98条的假药/劣药行政认定或省级以上检验结论、地市级以上部门出具的“足以严重危害人体健康”“足以造成严重食物中毒”专门性意见、法医学伤残等级与死亡因果参与度鉴定、非食品原料毒害性检验、具体数额审计与货值定价方法、第140条未遂三倍货值折算、总则第52条最低罚金与被告人缴纳能力裁量、缓刑/免予刑事处罚/职业禁止/禁止令适用、共同犯罪内部分工与量刑平衡，以及跨越 2016-12-20 / 2021-03-01 / 2022-01-01 / 2022-03-06 施行节点的从旧兼从轻个案跨时选择。
