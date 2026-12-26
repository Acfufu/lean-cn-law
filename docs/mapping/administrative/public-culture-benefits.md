# 公共文化设施符合补助条件，捐赠人就能享受税收优惠吗？

[《中华人民共和国公共文化服务保障法》](https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202012/t20201204_905423.html)于 2016-12-25 通过，依第65条自 2017-03-01 施行。 `cn_04_064`

模块 `CnLaw.Semantics.Administrative.PublicCulture.Benefits`，命名空间 `CnLaw.Semantics.Administrative.PublicCulture.Benefits`

两项利益要分开核对。比如一座公共文化设施优惠开放，公民直接向它捐赠财产用于公共文化服务。如果已确认没有经过第五十条第一款列明的渠道，设施符合第四十七条的开放条件，捐赠却不满足该款的渠道条件。实际补助还要查国家规定，税收优惠另依法核定。本模型不计算金额，也不排除其他依据。

每次列出同一事项所有仍可能的完整事实组合，保留同一组合内的事实联系。全部符合才成立，全部不符合才排除，结果不一或没有资料时待定。每行的 `none` 指已确认不属列明类别。部门按所属人民政府的层级比较。层级未明时应保留所有可能层级。

| 条款与模型 | 判断边界 | 定理 |
|---|---|---|
| [第47条](../../../CnLaw/Semantics/Administrative/PublicCulture/Benefits.lean#L50) | 免费或优惠开放符合其中一项就够。若所有可能认定均属公共文化设施，只在免费和优惠之间有分歧，仍满足本条开放条件。普通收费且无优惠的设施不满足。 | `CnLaw.Semantics.Administrative.PublicCulture.Benefits.subsidy_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.subsidy_excluded_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.subsidy_pending_iff` |
| [第50条第1款](../../../CnLaw/Semantics/Administrative/PublicCulture/Benefits.lean#L95) | 公民、法人或其他组织捐赠财产用于公共文化服务，还要核对渠道。经人民政府或其部门捐赠时，看该政府是否达到县级，县级本身也算。经公益性社会团体捐赠不受这条层级线限制。 | `CnLaw.Semantics.Administrative.PublicCulture.Benefits.tax_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.tax_excluded_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.tax_pending_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.department_threshold`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.society_independent` |
| [第50条第2款](../../../CnLaw/Semantics/Administrative/PublicCulture/Benefits.lean#L172) | 国家鼓励通过捐赠等方式设立基金，方式开放，用途须专一。兼有其他用途的计划超出该鼓励范围。设立专用基金不能补足第一款所需的捐赠渠道。 | `CnLaw.Semantics.Administrative.PublicCulture.Benefits.fund_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.fund_excluded_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.fund_pending_iff`、`CnLaw.Semantics.Administrative.PublicCulture.Benefits.dedicated_fund_cannot_replace_channel` |
| [第47条与第50条第1款](../../../CnLaw/Semantics/Administrative/PublicCulture/Benefits.lean#L206) | 即使公民已经捐赠且用途符合，改变设施开放方式和捐赠渠道两方面的证据，补助与税惠的三种判断仍有九种组合。 | `CnLaw.Semantics.Administrative.PublicCulture.Benefits.independent_benefits` |
