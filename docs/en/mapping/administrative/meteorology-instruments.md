## When is the use of meteorological equipment or instruments barred?

Article 45 of the [Meteorology Law of the People’s Republic of China](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230714_3162873.html) (`cn_04_037`) sets 2000-01-01 as the original effective date. The version used here incorporates the third amendment of 2016-11-07. Checked on 2026-12-26.

Module `CnLaw.Semantics.Administrative.Meteorology.Instruments`, namespace `CnLaw.Semantics.Meteorology.Instruments`.

| Provision | Question for the same instrument | Theorems |
| --- | --- | --- |
| 13, first part | Specialized equipment must meet the technical requirements set by the meteorological authority under the State Council and pass that authority’s review. Check each separately. | `compliance_status` |
| 13, second part | Missing or failed review bars use of specialized equipment in meteorological operations. Technical nonconformity alone does not establish a failed review. | `review_status` |
| 14(1), first sentence | Check whether a meteorological verification institution carried out verification under the applicable Metrology Law provisions. The procedure can be established while the result remains unknown. | `verification_status` |
| 14(1), second sentence | Lack of verification, failure or use after expiry independently bars use of a meteorological measuring instrument regardless of purpose. Confirmed expiry settles the bar even if other results are unknown. | `meter_status`, `expiry_dominates` |
| 14(2), first part | The meteorological authority under the State Council and provincial-level meteorological authorities may each establish meteorological measurement standards as needed. | `authority_status` |
| 14(2), second part | Each highest standard of those authorities must first pass the statutory assessment. Ordinary verification cannot replace it. | `assessment_status` |
| 13 and 14 | One confirmed bar suffices. All three must be ruled out to exclude these restrictions. Other combinations remain unresolved. | `useBar_yes`, `useBar_no` |
| 14(1) and (2) | Where both paragraphs apply, both procedures passed and Article 13 is excluded, use must follow assessment strictly and occur no later than the verification endpoint. An assessment at or after that endpoint leaves no usable interval for those records. | `usable_window`, `no_window` |

Subtract the verification endpoint and the relevant assessment time separately from the proposed time of use in exact integer units of equal precision. Zero means actual simultaneity. If only the day is known and the sequence remains uncertain, supply an unknown interval. A pass one unit before use at the verification endpoint satisfies both timing tests. A simultaneous pass fails the prior assessment test.

Instrument classifications, procedural validity, incorporated requirements and expiry endpoints require external findings. Missing evidence does not establish that a procedure never occurred. A disputed agency or procedure alone leaves the legal status of verification for review. Evaluate the records relied upon for this use and reassess after renewal or reconsideration. Exclusion of these three bars establishes neither overall compliance nor liability under Article 36.
