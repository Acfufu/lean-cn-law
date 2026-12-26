## 国歌法中应奏场合、漏奏与版本选择的证据边界

[《中华人民共和国国歌法》](https://www.hmo.gov.cn/2026/08/21/ARTID1HoXzfgwQOKqL1VtN7c260821.shtml)（2017-09-01 通过公布，版别 `2017-09-01`，2017-10-01 起施行，`cn_02_042`）

模块与命名空间均为 `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence`。

升旗仪式中，已经查明奏唱却没有查清版本，与连是否奏唱都不清楚，分别能排除哪些违反？

第4条的九项事由须逐一排除，才能否定应奏义务。对实际奏唱另核词谱、形式和版本。只证明何时违反，会漏掉把版本不明当作选版无误，或在奏唱情况不明时直接排除漏奏的错误。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Constitutional/NationalAnthem/Performance.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L14) | 全部应奏事由排除 | 第一项看会议类别与开闭幕阶段，第五项看机关参与及仪式性质，其他各项含兜底也须排除。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.required_negated_iff` |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L26) | 漏奏排除 | 已经奏唱，或者全部应奏事由已排除。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.omission_negated_iff` |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L31) | 只排除开幕和闭幕 | 两阶段均不适用时，无论人大或政协会议身份如何，改动会议类别不影响其余应奏依据。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.ordinary_agenda` |
| [第6条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L40) | 排除奏唱形式违反 | 未奏唱，或歌词、曲谱均符合且形式无损尊严。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.manner_negated_iff` |
| [第6条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L45) | 歌词不符已查明 | 即便曲谱和形式另待认定，歌词不符时是否违反与实际奏唱状态一致。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.lyrics_mismatch_tracks_performance` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L49) | 排除第一款选版违反 | 非应奏场合、确未奏唱、用了标准曲谱、用了官方录音，任一足够。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.version_negated_iff` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L59) | 无奏唱记录 | 升旗仪式已确认，但是否奏唱和所用曲谱均不明，未用官方录音。漏奏和选版违反都待核。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.missing_performance_evidence` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L67) | 已奏，录音身份待核 | 升旗时已奏且未用标准曲谱。排除漏奏，选版违反随录音证据在三态间变化。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.recording_decides_at_flag_raising` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L75) | 选版与尊严判断分开 | 实际使用标准演奏曲谱足以排除选版违反，仍可能以有损尊严的形式奏唱。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.standard_score_does_not_excuse_manner` |

同一场合下判断。重大性、等列及兜底事由、尊严和版本身份均由外部核定。第10条第1款沿用至少一种版本即可的解释。未处理特殊场合的其他规则、提供版本的职责或处罚。

### 同一场合有几种可能经过，能确定什么？

升国旗仪式属于第4条第（四）项。假设仅有两种可能，一种是没有奏唱，另一种是奏唱时歌词不符。两种经过都至少有一项未满足，但不能据此指认漏奏或歌词不符。若还可能使用官方录音且词谱与形式均合规，综合判断就须保留待定。

`reviewBinding` 对照[第4、6条和第10条第1款](https://www.hmo.gov.cn/2026/08/21/ARTID1HoXzfgwQOKqL1VtN7c260821.shtml)。同一场合下，调用者须列全仍可能的经过。是否奏唱不明时同时保留 `.absent` 和 `.performed`，同一经过的事实一起输入。`review` 在每个经过都至少一项未满足时返回 `.established`，全部通过时返回 `.negated`，空表、结论不一致或任一经过待核时返回 `.undetermined`。这项检查不评判证据效力或处罚。 两类经过是证据假设，法条未列举证据类型。若场合随经过变化，须分开核查。

| 法条 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L152) | 没有奏唱 | 漏奏状态与应奏义务一致，包括应奏事由仍待核的情形。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.absence_tracks_duty` |
| [第6条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L139) | 已奏时确认违反（合看第6条与第10条第1款） | 歌词或曲谱不符、形式有损尊严、应奏且两版均未用，任一足够。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.performed_shortfall_iff` |
| [第6条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L145) | 已奏时排除违反（合看第6条与第10条第1款） | 须词谱均符且形式无损尊严，并排除应奏义务或证实至少使用一版。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.performed_clear_iff` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L124) | 多种经过的共同结论 | 确认或排除综合违反，当且仅当备选非空且每个经过独立得出该结论。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.review_iff` |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L158) | 应奏但是否奏唱不明 | 若未奏和已奏各有一种可能，仅当已奏经过也存在违反才能确认综合违反，否则待核。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.omission_or_performance` |
| [第6条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L173) | 可能漏奏，也可能唱错歌词 | 应奏时两种经过都至少违反一项，依据不同。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.absence_or_wrong_lyrics` |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L179) | 升国旗仪式上能否锁定违反项 | 已奏排除漏奏，未奏排除奏唱方式与版本违反。没有一项在两种经过中都成立。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.flag_no_common_breach` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L166) | 两种经过各用一版 | 词谱相符且形式无损尊严时，两种经过都通过核查。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.alternative_versions` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L191) | 可能漏奏，也可能使用官方录音 | 应奏场合只剩未奏和已奏两种可能。已奏时歌词和曲谱均与附件相符、形式无损尊严、未用标准演奏曲谱。若已用官方录音或是否使用仍待核，综合判断均待定。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.unresolved_recording` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L213) | 任一经过尚待核 | 即使其余经过结论相同，也不得忽略待核的经过。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.pending_account` |

在仓库根目录运行 `lake env lean CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean` 可复核。第6条及第10条四款沿用 `Performance` 投影。第10条第2至4款的提供、审定录制与发布不参与现场判断。第4条已有全文映射，抽取遗漏第（六）至（九）项，仍为部分核验。
