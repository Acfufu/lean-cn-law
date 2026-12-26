# Network Data Security Regulation Article 8(1): Prohibition of Illegal Network Data Processing Activities

Module `CnLaw.Semantics.Economic.NetworkData.IllegalDataActivities`; namespace `CnLaw.Semantics.NetworkData.IllegalDataActivities`.

This topic verifies Article 8(1) of the Network Data Security Regulation (State Council Order No. 790, promulgated 24 September 2024, effective 1 January 2025, corpus `network_data_security_regulation`): the three enumerated prohibitions on using network data for illegal activities, illegally obtaining data, and illegally selling or providing data to others (excluding open-ended "other illegal network data processing activities" under "等非法网络数据处理活动" and Article 8(2)).

| Check | Compliance rule | Main theorems |
| --- | --- | --- |
| Article 8(1) three enumerated prohibitions (illegal use, theft/illegal acquisition, illegal sale or provision) | Compliance requires all three not to occur (without excluding open-ended "other illegal network data processing activities"); any explicit occurrence is non-compliance; undetermined facts remain undetermined | `art8_exact`, `art8_established_iff`, `art8_negated_iff` |

The three enumerated prohibitions in Article 8(1) are tracked with `FactStatus`; open-ended "other illegal network data processing activities" and Article 8(2) (specialized programs/tools and knowing support/assistance) are outside scope; illegality, acquisition method and sale/provision are external facts.
