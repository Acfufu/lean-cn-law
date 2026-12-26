# Prohibition Boundaries for Illegal Data Processing under Article 8(1) of the Network Data Security Regulation

[Chinese](../../../topics/economic/network-data-illegal-activities.md) · [Lean model](../../../../CnLaw/Semantics/Economic/NetworkData/IllegalDataActivities.lean) · [Mapping shard](../../mapping/economic/network-data-illegal-activities.md)

Article 8(1) of the Network Data Security Regulation (State Council Order No. 790, effective 1 January 2025) prohibits any person or organization from using network data for illegal activities and from engaging in stealing or otherwise illegally obtaining network data, illegally selling or providing network data to others, or other illegal network data processing activities ("等非法网络数据处理活动"). This topic checks only the three enumerated prohibitions in Article 8(1) with three-valued `FactStatus`.

## Model boundaries

- Compliance in this model requires that none of the three enumerated activities occurs (which does not exclude open-ended "other illegal network data processing activities" under "等非法网络数据处理活动"); any explicit occurrence is non-compliance; undetermined facts remain undetermined.
- Article 8(2) (prohibiting specialized programs/tools and knowingly providing technical support, advertising promotion, or payment settlement assistance) is outside this model; illegality, acquisition method and sale/provision are external facts.
