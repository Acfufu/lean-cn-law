## 耕地占用税的地区税额、调幅、搬迁免征、补缴与其他农用地

[《中华人民共和国耕地占用税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193037/content.html)（2018-12-29 通过，2019-09-01 施行，`cn_05_053`）。模块 `CnLaw.Semantics.Economic.FarmlandOccupation.LocalRates`，命名空间 `CnLaw.Semantics.Economic.FarmlandOccupation.LocalRates`。

| 法条与证明 | 事实与结论 | 定理 |
| --- | --- | --- |
| [第3条](../../../CnLaw/Semantics/Economic/FarmlandOccupation/LocalRates.lean) | 面积按有理数输入。分母或税额为零不作普通计税，固定税额下按实际面积成比例计征。 | `charge_unavailable`, `exact_charge`, `proportional_area` |
| [第4条](../../../CnLaw/Semantics/Economic/FarmlandOccupation/LocalRates.lean) | 第1款分母零待核，一、二、三亩等号各属前一档，超过三亩才进最后一档。第2款核验省级人民政府在法定幅度内提出、同级人大常委会决定、报全国人大常委会和国务院备案以及省级平均税额不低于附表底线；附表底线为零时失败关闭，低于底线时合规否定，在底线为正且平均税额达到或超过底线时，任一程序要件被否定则合规否定，无程序要件被否定且至少一项待核才合规待核。 | `band_unavailable`, `band_boundaries`, `above_three`, `provincialRateAdoption_unavailable`, `provincialRateAdoption_compliant_iff`, `provincialRateAdoption_below_floor_negated`, `provincialRateAdoption_procedure_undetermined` |
| [第5条](../../../CnLaw/Semantics/Economic/FarmlandOccupation/LocalRates.lean) | 人均半亩本身不入围。可增部分的上限含等号，超一分即失败。 | `uplift_unavailable`, `uplift_iff`, `half_mu_excluded`, `uplift_cap` |
| [第7条第3款](../../../CnLaw/Semantics/Economic/FarmlandOccupation/LocalRates.lean) | 经批准搬迁的免征面积与减半面积之和等于实际面积，仅超原宅基地部分适用减半。 | `relocation_partition`, `relocation_full_iff`, `relocation_excess` |
| [第8条](../../../CnLaw/Semantics/Economic/FarmlandOccupation/LocalRates.lean) | 用途改变后仍享有优惠则不触发本条。优惠待核时不能自动补缴。 | `supplemental_iff`, `changed_use_pending` |
| [第12条](../../../CnLaw/Semantics/Economic/FarmlandOccupation/LocalRates.lean) | 第1、3款明列园地、林地、草地、农田水利用地、养殖水面、渔业水域滩涂及其他农用地七类地类，非农业建设应纳税而建设直接为农业生产服务的生产设施恒定不缴税。第2款降低幅度以第4条第2款当地适用税额为基准且不超过百分之五十，误用第5条上调后基数会导致误判。 | `otherAgLandCategories_count`, `otherAgLandPayable_iff`, `otherAgLandPayable_negated_iff`, `direct_ag_facility_not_payable`, `otherAgLandPayable_undetermined_propagates`, `reduction_unavailable`, `reduction_limits`, `wrong_basis` |

所引原文均对齐权威通过版本日 `2018-12-29` 并接入逐条原文—规则机器核验（NormVerify）类型化投影。第4条用相同单位的分子、分母表示人均亩数，返回每平方米的幅度端点（分），分母为零返回待定；第5条和第12条第2款共用按第4条第2款依法确定的正数基准。第4条（第1款四项子目与第2款末句）和第5条（末句程序转致）存在上游逐条规范抽取的引文截断，模块已保留完整官方原文字符映射且不伪造未抽取句段的投影。

第3条一般计税及第7条第3款搬迁面积用相同分母的平方米数，精确值按所示比例解释。搬迁限规定用地标准以内经批准搬迁的农村居民新建自用住宅，不含另有全免的情形。第8条只核补缴触发条件，未计算补缴差额。

### 搬迁住宅能减免多少，改变用途后是否还要补缴？

假设农村居民占用耕地新建自用住宅，规定用地标准为100.5平方米，实际占用恰好达到标准，原宅基地100平方米，当地适用税额每平方米1001分。经批准搬迁且不符合第7条第4款时，仅超出的0.5平方米减半计税，舍入前应缴1001/4分。按普通税额计算为201201/2分，因此减免401401/4分。若确认未经批准搬迁，同等条件下全部100.5平方米减半计税，应缴201201/4分。若第4款身份成立，即使批准情况待核也全免。

| 条款 | 判断方法 | 定理 |
| --- | --- | --- |
| 第7条第3、4款 | `housingHalfArea` 穷尽与现有证据相容的批准和身份组合，结果一致才确定半税面积。经批准且不超过原宅基地面积时，特定身份待核仍能确定全免。 | `housing_full_iff`, `housing_pending_iff`, `housing_consensus_iff`, `housing_without_special` |
| 第7条第3、4款 | `housingCharge` 依次输入实际面积、原宅基地面积、标准、每平方米的面积单位数、当地税额、搬迁批准和特定身份。单位数为零或超标准时不推算整宗税额。半税面积为正时零税额不能计价，已能确定全免则不需要税额。 | `housing_charge_unavailable`, `housing_charge_zero`, `housing_charge_exact` |
| 第7条第3款 | 经批准搬迁且无其他免征时，减免额等于当地税额的一半乘以两项面积之和。第一项为实际占用耕地面积，第二项为该面积与原宅基地面积中的较小值。 | `housing_relocation_saving` |
| 第8条 | `housingAfterChange` 依次输入面积、标准、原享第7条第1或2款优惠、用途改变、第3款除面积外的要件、其他各项优惠的综合状态。原享与改变均成立且现有优惠均排除才触发。原享或改变被否定，或任何现有优惠成立，均排除本条触发。其余待核。 | `housing_back_tax_iff`, `housing_back_tax_excluded_iff`, `housing_amount_open_but_no_trigger` |
| 第8条 | 用途已变且现有优惠全部排除时，原享第7条第1或2款优惠的事实成立则触发，待核则仍待核。确认此前仅享第3或4款优惠时不触发。 | `housing_prior_basis_after_loss` |

若同一部分原按第1或2款享受优惠，改变后符合第3款且恰达标准，即使全免身份待核、金额算不定，仍可排除第8条补缴。把标准改为100平方米，其他住宅条件成立且无其他优惠时，保留超标整宗的适用疑问。若住宅其他必要条件已被否定且其他优惠均被排除，则触发补缴。此前仅享住宅减免不在第8条明列范围，不据此判断其他依据下能否追缴。

[第7条第1、2、4、5款](farmland-occupation-exemptions.md)沿用既有免征设施、每平方米二元、特定群体和国务院酌定其他减免并备案的投影。本模块沿用第3款与第8条投影。身份、面积比较口径、当地标准和税额由外部核定，未知面积或标准不得填零，住宅计价场景排除其他加减征。[实施办法第16、17条](https://12366.chinatax.gov.cn/bzds/098/098-5-2.html)另涉留存证明资料备查、改变用途之日起30日内申报补缴。这里未计算该期限或补缴额。

可在本模块复现算例，输入 `housingCharge.expected 201 200 201 2 1001 .established .negated`。运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_053 --articles 7 8` 核对六款，构建依赖后运行 `lake env lean CnLaw/Semantics/Economic/FarmlandOccupation/LocalRates.lean` 检查证明。
