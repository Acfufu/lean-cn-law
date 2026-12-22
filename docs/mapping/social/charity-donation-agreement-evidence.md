## 慈善捐赠协议中的交付请求、拒绝履行与用途变更

[《中华人民共和国慈善法》](https://mzt.fj.gov.cn/mgj/flfg/202409/t20240906_6513071.htm)（2024-09-05 起施行的版本，`cn_06_024`）

模块与命名空间均为 `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence`。

只有书面协议就一定能要求交付吗？拒不交付尚未核实，哪些救济仍能被明确排除？

先分开签约义务和未签约，再分别核查交付请求、拒绝后的救济及支付令。公开承诺和书面协议两条路径均排除时，请求才会因缺乏路径而被否定。用途变更另查备案与同意。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Social/Charity/DonationAgreement.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第39条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L15) | 签约与未签缺口 | 未接受或无请求即排除本条签约义务。已签也能排除未签缺口。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.signature_conditions` |
| [第40条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L23) | 指定利害关系人 | 约定场景或利害关系被排除，或直接和变相指定均排除，才否定本项。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.designation_conditions` |
| [第41条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L32) | 经济显著恶化后的例外 | 时序、严重影响、报告各有两种可能，各组须双否才排除该组。公开说明单独必需。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.hardship_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L41) | 交付请求 | 受领人、违约或逾期未交付被否定，或者媒体承诺和法定用途书面路径都被排除，才否定请求。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.demand_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L48) | 拒不交付后的救济 | 交付请求的排除条件之外，明确不存在拒不交付也能排除这一步。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.refusal_remedy_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L56) | 申请支付令 | 除实体门槛外，标的不符、有其他债务纠纷或无法送达均可直接排除。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.payment_order_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L65) | 公开承诺后拒绝事实不明 | 合格受领人已证违约和逾期，媒体承诺足以请求交付。拒绝未核时后续救济未定，但其他债务纠纷足以排除支付令。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.pending_refusal_with_other_dispute` |
| [第42条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L75) | 改正请求与进一步救济 | 违背用途或滥用被排除时两项都不成立，未拒绝改正单独排除后项。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.donor_remedy_conditions` |
| [第56条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L84) | 两类用途变更 | 方案变更只核备案，协议变更只核同意。没有对应变更需要也会否定该项合取。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.change_conditions` |
| [第56条](../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L92) | 手续不可互代 | 两项变更确需办理时，备案未核且同意已排除与相反情形的结果恰好对调。 | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.separate_procedures` |

限同一捐赠。第41条违约事实由外部核实，允许不再履行与实际行使权利分开。支付令沿用原模型的程序条件，不判断法院处理结果。第56条两项结果分别包含变更需要和手续。
