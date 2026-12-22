## Does an immediate enforcement decision allow nighttime execution?

The [Administrative Compulsion Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c5b6bfc45a5e45ca91b4a1ad2a1d2d93.html) (cn_04_057) was adopted on 2011-06-30 and took effect on 2012-01-01. The agency has the requisite enforcement power.

Module `CnLaw.Semantics.Administrative.Enforcement.ExecutionLimits`, namespace `CnLaw.Semantics.Administrative.Enforcement.ExecutionLimits`.

Evidence of signs of asset concealment during the demand period can justify an immediate decision under Article 37(3). Nighttime execution still requires a separate check for urgency at the time of execution. Even in an emergency, cutting off household electricity to compel compliance falls under Article 43(2).

| Provision | Facts and result | Theorem |
|---|---|---|
| Article 37(3) | During the demand period, evidence of signs of either transfer or concealment suffices. If both are ruled out, this paragraph gives no authority even if the timing remains uncertain. | `immediate_grounds` |
| Article 43(1) | The restriction covers nights and statutory holidays. Urgency lifts this restriction. For known nighttime execution with urgency unresolved, the breach remains unresolved. | `time_breach_iff` |
| Article 43(2) | Cutting off water, electricity, heating or gas, or another independently established comparable measure, must target residential life and seek to compel performance. A power cut alone does not suffice. | `utility_breach_iff` |
| Article 61(4)–(5) | Either breach in the same event requires the superior agency or relevant department to order correction. Discipline of a particular person also requires direct supervisory or other direct responsibility. | `consequences_iff` |
| Articles 37, 43 and 61 | Authority to decide immediately and nighttime urgency are separate. Urgency does not excuse household electricity cuts to compel compliance. | `immediate_decision_and_night_execution` |

Each result can be established, ruled out or unresolved. A proven method violation with personal responsibility unresolved requires correction while individual discipline remains unresolved. Ruling out both grounds leaves other grounds, the particular sanction and its implementation outside this inquiry.
