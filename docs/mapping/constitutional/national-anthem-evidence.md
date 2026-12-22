## 国歌法中应奏场合、漏奏与版本选择的证据边界

[《中华人民共和国国歌法》](https://www.hmo.gov.cn/2026/08/21/ARTID1HoXzfgwQOKqL1VtN7c260821.shtml)（2017-10-01 起施行的版本，`cn_02_042`）

模块与命名空间均为 `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence`。

升旗仪式中，已经查明奏唱却没有查清版本，与连是否奏唱都不清楚，分别能排除哪些违反？

第4条的九项事由须逐一排除，才能否定应奏义务。对实际奏唱另核词谱、形式和版本。只证明何时违反，会漏掉把版本不明当作选版无误，或在奏唱情况不明时直接排除漏奏的错误。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Constitutional/NationalAnthem/Performance.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L14) | 全部应奏事由排除 | 第一项看会议类别与开闭幕阶段，第五项看机关参与及仪式性质，其他各项含兜底也须排除。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.required_negated_iff` |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L26) | 漏奏排除 | 已经奏唱，或者全部应奏事由已排除。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.omission_negated_iff` |
| [第4条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L31) | 只排除开幕和闭幕 | 两阶段均不适用时，无论人大或政协会议身份如何，改动会议类别不影响其余应奏依据。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.ordinary_agenda` |
| [第6条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L40) | 排除奏唱形式违反 | 未奏唱，或歌词、曲谱均符合且形式无损尊严。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.manner_negated_iff` |
| [第6条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L46) | 歌词不符已查明 | 即便曲谱和形式另待认定，歌词不符时是否违反与实际奏唱状态一致。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.lyrics_mismatch_tracks_performance` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L50) | 排除第一款选版违反 | 非应奏场合、确未奏唱、用了标准曲谱、用了官方录音，任一足够。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.version_negated_iff` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L57) | 无奏唱记录 | 升旗仪式已确认，但是否奏唱和所用曲谱均不明，未用官方录音。漏奏和选版违反都待核。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.missing_performance_evidence` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L68) | 已奏，录音身份待核 | 升旗时已奏且未用标准曲谱。排除漏奏，选版违反随录音证据在三态间变化。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.recording_decides_at_flag_raising` |
| [第10条](../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L79) | 选版与尊严判断分开 | 实际使用标准演奏曲谱足以排除选版违反，仍可能以有损尊严的形式奏唱。 | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.standard_score_does_not_excuse_manner` |

同一场合下判断。重大性、等列及兜底事由、尊严和版本身份均由外部核定。第10条第1款沿用至少一种版本即可的解释。未处理特殊场合的其他规则、提供版本的职责或处罚。
