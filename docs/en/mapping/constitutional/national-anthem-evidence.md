## Evidence for mandatory occasions, omissions and choice of anthem version

[Official text in Chinese](https://www.hmo.gov.cn/2026/08/21/ARTID1HoXzfgwQOKqL1VtN7c260821.shtml) · version effective 2017-10-01 · `cn_02_042`

Module and namespace are both `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence`.

At a flag raising, uncertainty about the version differs from uncertainty about whether the anthem was performed. Ruling out a duty requires excluding all nine grounds. The proofs also distinguish omissions, manner and choice of version when affirmative tests alone would leave the treatment of missing evidence open. The proofs use the [existing model](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/Performance.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 4](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L14) | Exclude every ground, including the residual one. Test meeting type and stage separately, and agency involvement and ceremony type separately. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.required_negated_iff` |
| [Art. 4](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L26) | Performance or the exclusion of all grounds rules out omission. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.omission_negated_iff` |
| [Art. 4](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L31) | Outside both opening and closing, meeting type cannot change the effect of the other grounds. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.ordinary_agenda` |
| [Art. 6](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L40) | Exclude performance or confirm both lyrics and score and rule out harm to dignity. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.manner_negated_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L46) | A confirmed lyrics mismatch makes the result track performance for every score and dignity assessment. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.lyrics_mismatch_tracks_performance` |
| [Art. 10](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L50) | No duty, no performance, a standard score or an official recording each excludes a version breach. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.version_negated_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L57) | At a flag raising, unknown performance and score with no official recording leave both omission and version breach unresolved. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.missing_performance_evidence` |
| [Art. 10](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L68) | Performance at a flag raising excludes omission. Without a standard score the status of the official recording decides the version issue. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.recording_decides_at_flag_raising` |
| [Art. 10](../../../../CnLaw/Semantics/Constitutional/NationalAnthem/PerformanceEvidence.lean#L79) | Using the standard score excludes a version breach even when the manner of performance harms dignity. | `CnLaw.Semantics.Constitutional.NationalAnthem.PerformanceEvidence.standard_score_does_not_excuse_manner` |

One occasion is assessed. Significance, comparable and residual grounds, dignity and version identity are external facts. Article 10(1) accepts at least one of the two versions under the existing reading. Special rules, duties to supply versions and sanctions are outside scope.
