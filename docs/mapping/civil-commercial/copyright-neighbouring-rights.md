## 专有出版、表演与制品保护期及技术措施

模块 `CnLaw.Semantics.CivilCommercial.IntellectualProperty.NeighbouringRights`，命名空间 `CnLaw.Semantics.NeighbouringRights`。

[《中华人民共和国著作权法》](https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html)（`cn_03_004`），2020-11-11 第三次修正，[2021-06-01 施行](https://www.ncac.gov.cn/xxfb/ywxx/202011/t20201112_47359.html)。本专题引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/著作权法` 一致。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 33 | 图书出版者须有著作权人交付出版的作品，且合同专有约定覆盖所查出版，才能据本条排除他人出版。 | `book_exclusivity_iff` |
| 34(1) | 分别核交付与出版。即使著作权人按期交付，出版者也要同时满足约定质量和期限。 | `book_publisher_performance` |
| 39(1)–(2) | 前两项涉及身份和形象。第3至6项分别涉及现场传播、录音录像、制品复制发行出租和网络传播。被许可人以这些方式使用作品，还须取得著作权人许可并付酬。 | `performer_additional_clearance` |
| 41(1)–(2) | 身份和形象两项不限期。另4项从表演发生年计算，与制品使用相同起算日和查询日时，期限判断一致。 | `performer_unlimited_items`, `performance_economic_matches_recording` |
| 41(2), 44(1) | 制品从首次制作完成年计算。两种有限期均含第50年12月30日、31日，次年1月1日已届满。缺日期、日期无效或查询早于事件均未定。 | `performer_or_recording_expiry`, `neighbouring_missing_dates`, `neighbouring_bad_dates`, `neighbouring_december_boundary` |
| 48 | 电视台播放他人视听作品只核著作权人许可和付酬，录像制作者的许可和付酬状态均不影响结果。播放他人录像制品还要核录像制作者一侧，缺其许可则手续不齐。 | `tv_video_both_clearances`, `tv_object_changes_requirements`, `tv_audiovisual_owner_only` |
| 49(1)–(3) | 权利人可为保护著作权或相关权利采取技术措施。故意避开须未经许可且无法律、行政法规例外才命中本项禁令。 | `protective_purpose_required`, `bypass_bar_conditions` |
| 50(1)–(2) | 课堂教学或科研的小量提供与非营利无障碍提供，都要求已发表且无法正常获取。依法执行公务、安全测试、加密或软件反向工程研究另核。可避开仍不得向他人提供避开技术、装置或部件，也不得侵犯其他权利。相关权利同样适用。 | `five_bypass_grounds`, `bypass_limits_both`, `bypass_test_no_supply` |
| 51(1.1)–(1.2) | 未经许可故意删改权利管理信息，技术上无法避免时适用例外。第二项只核提供者是否未经许可、是否知道或应知未经许可删改、是否仍向公众提供。第一项的三项事实均不影响第二项的肯定、否定或未定结果。 | `information_edit_exception`, `information_supply_independent`, `information_public_supply_iff`, `information_public_supply_status` |

例如，2024-02-29 的表演到 2025-01-01 才首次制作完成制品。查询 2075-01-01，表演的录制许可权已届满，制作者权利仍在期内。第33条的合同范围另核，不套用这段期限。

适用版本、主体、客体分类、技术措施的有效性和各项事实均须另核。冲突事实按未定输入。模型只判断所列要件，不认定最终侵权。第42、46条见[既有许可与付酬模型](copyright-ownership.md)。
