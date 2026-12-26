# 同样的违法所得，医师与非医师的罚款区间何时分开？

[《中华人民共和国医师法》](https://wjw.fj.gov.cn/xxgk/fgwj/flfg/202108/t20210823_5674564.htm)，2021-08-20 通过，依第67条自 2022-03-01 施行。法源编号 `cn_04_076`。模块 `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions`，命名空间 `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions`。

假设两人各有违法所得15,000元。医师违法超注册范围执业，第57条罚款上限为30,000元。非医师违法行医，第59条罚款下限也是30,000元。所得再多一分，后者下限增加两分，两档就没有共同金额。仅凭金额无法认定身份。

第54条第三款和第59条都以实际违法所得与1万元中的较大值作为罚款基数。上下限都包含端点。每次核对一个人的一项处理，出借证书者与行医者分别取证。

| 条款 | 核验内容 | Lean 定理 |
| --- | --- | --- |
| [第54条第1款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L236) | 考试违纪等行为和严重性均为必要条件，核禁考月数。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.exam_status` |
| [第54条第2款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L245) | 申请对应性待核时，仍可单独判断撤销。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.obtain_status` |
| [第54条第3款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L255) | 已确认出借但所得未知时没收数额待核，低于两万元的罚款仍可排除。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.certificate_status` |
| [第57条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L271) | 违法性待核不能确认警告，期限越界可排除暂停方案。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.departure_status` |
| [第59条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L287) | 分别核对停止、没收所得、没收药械与罚款。身份待核不能确认非医师。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.unlicensed_status` |
| [第54条第1款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L304) | 考试违纪等行为与情节严重须同时成立。禁考整月方案为12至36个月，含两端。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.exam_months_iff` |
| [第54条第2款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L311) | 按一张资格证或执业证核对。发证卫生健康主管部门撤销该证的依据随不正当取得事实变化。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.cancellation_status` |
| [第54条第2款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L315) | 不受理仅限相应申请，期限固定36个月。对应关系待核时不能对所有申请一概拒收。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.corresponding_only` |
| [第54条第3款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L322) | 伪造、变造、买卖、出租、出借执业证书任一成立，并处罚款为基数的2至5倍。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.certificate_fine_iff` |
| [第54条第3款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L332) | 出借所得不足1万元时按实额没收，罚款保底基数不能移作没收额。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.lending_confiscation` |
| [第54条第3款](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L338) | 县级以上卫生健康主管部门责令改正。情节严重时还须吊销执业证书。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.certificate_revocation` |
| [第57条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L345) | 医师行医偏离注册地点、类别或范围，且违反本法，才适用1万至3万元并罚。所得待核不改变定额区间。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.departure_fine_iff` |
| [第57条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L357) | 县级以上卫生健康或中医药主管部门责令改正、警告、没收违法所得并处罚款。严重时暂停方案限6至12个月。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.serious_options` |
| [第57条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L366) | 情节严重时可至吊销。模型分别核对选项，不指定机关必须选择哪一项。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.departure_revocation` |
| [第59条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L372) | 非医师违法行医，由县级以上卫生健康主管部门责令停止，没收违法所得和药品、医疗器械，并处基数2至10倍罚款。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.nonphysician_fine_iff` |
| [第57条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L382) | 同一人同次行医，确认第57条罚款即排除第59条罚款。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.identity_exclusion` |
| [第59条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L391) | 同额所得下，第59条能通过而第54条第三款不能通过的金额恰好超过基数5倍且不超过10倍。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.higher_band_iff` |
| [第57条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L402) | 其余条件已核且金额落入两档交集时，身份未定使两条的罚款判断均待核。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.pending_identity` |
| [第59条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L416) | 非医师违法行医已确定，所得未知时低于2万元仍可排除，其余金额待核。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.missing_gain` |
| [第59条](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L422) | 在不同身份场景中，第57、59条存在共同罚款额当且仅当所得不超过1.5万元。 | `CnLaw.Semantics.Administrative.Physicians.PracticeSanctions.common_fine_iff` |

## 复现与边界

在仓库根目录运行 `lake env lean CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean`，查看[正反例](../../../CnLaw/Semantics/Administrative/Physicians/PracticeSanctions.lean#L434)。金额以分输入，所得待核用 `none`，确认无所得用 `some 0`。第59条事由已核且所得10,000.01元时，拟罚20,000元不通过，20,000.02元通过。

期限仅核整月方案，不计算起止日。医师身份、考虑例外后的违法性、情节严重性、所得归属和申请对应关系均须另核。否定仅表示本款不支持所问分量。模型不处理处罚竞合、救济程序或具体裁量选择。

五条三态等式覆盖全部查询。必要条件中一项明确不成立即可排除方案，即使另一项待核。任选条件中一项成立即可满足该组条件。金额端点回归以所得1万元为样本，各处理选项单独检验。
