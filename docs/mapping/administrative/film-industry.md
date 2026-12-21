---

## 电影产业促进法 · 第五章罚则档次

[《中华人民共和国电影产业促进法》](http://www.npc.gov.cn/npc/c2/c12435/201905/t20190521_274572.html)
（`cn_04_062`，2016-11-07 第十二届全国人民代表大会常务委员会第二十四次会议通过，
依第六十条自 2017-03-01 施行，现行文本未经修正）。
[新模块](../../../CnLaw/Semantics/Administrative/FilmIndustry/Penalties.lean) 使用
`CnLaw.Semantics.FilmIndustry`。违法所得与罚款均为整数“分”，区间两端均含。
每次只核对一条的普通罚款数额；事实以违法所得和拟处罚款金额为输入。

| 条款 | 判断与边界 | 定理 |
|---|---|---|
| 分档 | 所得达到门槛适用倍数档，低于门槛适用定额档。 | `CnLaw.Semantics.FilmIndustry.admissible_iff` |
| 定额 | 可选且下限为零时只核对上限，强制定额须同时满足上下限。 | `CnLaw.Semantics.FilmIndustry.flatAllows_of_floor_zero_of_optional`、`CnLaw.Semantics.FilmIndustry.flatAllows_mandatory` |
| 临界点 | 倍数下限在门槛处等于定额上限且两个区间有效时，该金额同时满足两档。门槛和最低倍数均为正时，交集只含该金额。 | `CnLaw.Semantics.FilmIndustry.overlap_at_threshold`、`CnLaw.Semantics.FilmIndustry.overlap_unique` |
| 第47条 | 违法所得五万元以上并处五至十倍罚款；没有违法所得或者不足五万元的，可以并处二十五万元以下罚款。临界点上五倍恰为二十五万元，与定额上限衔接。 | `art47_tier_iff`、`film_art47_expected_iff` |
| 第48条 | 两种列举情形（非法转让、欺骗贿赂取得许可证等）适用与第47条相同的五至十倍 / 二十五万元以下档次。 | `film_art48_expected_iff` |
| 第49条 | 违法所得五万元以上并处十至二十倍罚款；不足五万元或无违法所得的，可以并处五十万元以下罚款。临界点上十倍恰为五十万元。 | `art49_tier_iff`、`film_art49_expected_iff` |
| 第50条 | 违法所得五万元以上并处三至五倍罚款；不足五万元或无违法所得的，可以并处十五万元以下罚款。临界点上三倍恰为十五万元。 | `art50_tier_iff`、`film_art50_expected_iff` |
| 第51条第1款 | 处五万元以上五十万元以下罚款；违法所得五十万元以上的，处一至五倍罚款。定额罚款为强制，无违法所得也不能省略为零。 | `art51_tier_iff` |
| 第51条第1款（临界点） | 违法所得恰为五十万元时，两条文义都允许五十万元：定额上限与倍数下限重合，且交集只有这一点。 | `art51_overlap_at_threshold`、`art51_overlap_unique` |
| 第51条第1款（解释分歧） | 定额条款没有“不足五十万元”的限定。`art51Model` 将两种读法都绑定到第51条第1款。替换读法与并罚读法对违法所得一百万元、拟罚一百万元给出不同结论；违法所得超过五十万元时并罚读法没有任何可满足的罚款数额。 | `art51_model_readings`、`cumulative_imp_admissible`、`art51_readings_diverge`、`art51_cumulative_unsatisfiable` |
| 第51条第2款（警告） | 在明示开场后至结束前放映广告即应警告、责令改正，不以情节严重为前提。 | `ad_warning_iff`、`film_ad_warning_expected` |
| 第51条第2款（罚款） | 罚款另需情节严重；情节严重不能弥补广告违法事实的欠缺。四项均无否定但仍有未定项时，罚款待核。 | `ad_fine_iff`、`ad_fine_requires_warning`、`film_ad_fine_expected` |
| 第51条第2款（补登记） | 既有定额证明：情节严重时处 10,000 至 50,000 元罚款，0 元视为必须处罚而未处罚。 | [#1771](https://github.com/lean-cn-law/lean-cn-law/pull/1771) 的[原证明](../../../CnLaw/Semantics/Administrative/FixedFines/Administrative.lean)（`CnLaw.Semantics.FixedFine.CinemaAds`）中 `admissible_iff`、`edges1` |
| 第52条 | 单位擅自举办涉外电影节（展）与个人擅自举办或送展，均适用五至十倍 / 二十五万元以下档次；情节严重另有五年禁止，两款禁止事项不同。第1款为主法源，第2款为关联条款。 | `film_art52_expected_iff` |
| 第49条第(三)项与第52条第2款竞合 | 个人擅自提供无证影片参展可能同时落入两条。倍数区间只在十倍处相接；不足五万元时第52条定额范围完全包含于第49条。 | `art49_art52_multiplier_touch`、`art49_art52_flat_nested` |

四组档次与广告条件的逐点回归均用匿名 `example`。并罚读法要求同一罚款数额同时满足适用的两个区间，不计算两笔罚款之和。

**临界值算例**　第47条：违法所得 50,000 元时，250,000 元（五倍）与 500,000 元（十倍）均允许，249,999.99 元不允许；不足 50,000 元时 0 元（不并处罚款）至 250,000 元允许。第51条第1款：违法所得低于 500,000 元时定额罚款为 50,000 至 500,000 元，0 元不允许；违法所得 1,000,000 元时，替换读法允许罚款 1,000,000 至 5,000,000 元，并罚读法下没有同时满足两档的金额。第51条第2款：广告违法事实成立而情节未定时，警告已成立、罚款未定。

**复核边界**　本专题只核对普通罚款数额，不涵盖取缔、没收电影片和违法所得、吊销许可证、撤销批准或证明文件、停业整顿、五年从业禁止、从重处罚及处罚程序。第47、48、52条档次相同，第52条另有单位和个人主体及五年禁止事项，均未在本专题判断。第51条第1款的两种读法只是文义分歧的并列呈现，不主张任何一种是有权解释，也不判断两笔罚款能否折抵；其定性（`interpretiveGap`、`legislativeDefect` 或 `constructiveLeave`）须交由法学复核。所引条文已与官方文本及仓库固定镜像逐字比对，未见异文。

已有的[公映审查专题](film-screening-review.md)覆盖第17至19条。本专题仅涉及第47至52条的处罚，两者条文不重叠。本专题还补登记了上表所列第51条第2款的两项既有定额罚款定理。
