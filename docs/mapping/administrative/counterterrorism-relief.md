## 协助人员伤亡、财产被征用后，待遇、费用和补偿请求如何分别判断？

[《中华人民共和国反恐怖主义法》](https://www.miit.gov.cn/jgsj/zfs/fl/art/2022/art_2c79fa5f17834377afffd4cc359392bf.html)（`cn_04_060`）2015年12月27日通过，第97条规定2016年1月1日起施行。[修正决定](https://renda.bjtzh.gov.cn/renda/zlk/flfg/2026052215393447568/index.shtml)第五项修改第40、65条，2018年4月27日公布施行。只核该修正版第75、78条，与固定镜像 `8cfb75cf` 三款一致。

模块 `CnLaw.Semantics.Administrative.Counterterrorism.Relief`，定理前缀 `CnLaw.Semantics.Counterterrorism.Relief`。每次查询同一主体、同一事件。例中协助有关部门工作致残，财产确已被征用，任务完成且征用未造成损失。征用是否符合国家有关规定、另一项合法权益损害能否归因于该工作均待核。`lookup.expected` 返回成立项 `[.benefit, .restitution, .fee]`，待定项 `[.power, .claim]`，排除项 `[.lossCompensation]`。

| 条款和记录 | 事实与结论 | 定理 |
| --- | --- | --- |
| 第75条第1款 i_128 | 本人履职或协助、配合有关部门，导致伤残或死亡，按国家有关规定给予待遇。受益人是权利主体。因果待核且其余条件成立，待遇待核。 | `treatment_iff`、`treatment_excluded_iff`、`assistance_pending_cause`、`benefit_query` |
| 第78条第1款 i_132 首句 | 核定公安机关、国家安全机关、中国人民解放军、中国人民武装警察部队之一，因履职紧急需要且根据国家有关规定，才有本款征用权限。限单位或个人财产，可以不行使。 | `authority_iff`、`authority_excluded_iff` |
| 同款第二句 | 本款征用事实与授权判断分别输入。任务完成后须及时归还或恢复原状，并依规定付费。前两种方式任一及时完成即可，漏付仍违反。征用致损另生补偿事由，未设给付日期。 | `settlement_iff`、`indemnity_iff`、`distinct_triggers`、`breach_iff`、`breach_excluded_iff`、`restoration_suffices`、`property_queries` |
| 第78条第2款 i_133 | 工作造成有关单位或个人合法权益损害，应依法给予赔偿、补偿，该主体可依法请求。无需先证明征用、伤亡或已提请求。两条依据可以并存。 | `redress_iff`、`redress_excluded_iff`、`claim_iff`、`no_taking`、`concurrent_grounds`、`lookup_iff` |

三条记录依次由 `benefitsProjection`、`effectsProjection`、`claimsProjection` 对照主体、事项、前提和关系。第78条第1款抽取把两句合为权限记录，事项用分号连接，原文保留句号。第2款抽取以请求权为中心，首句给付义务由 `redress` 核验。未确认属于本款征用时保留待定。对单位不适用人员待遇。及时性、实际损害、权益合法性和因果关系均须外部核定。模型不裁断违法征用后果、赔偿与补偿如何选择、金额或能否重复给付。

三组投影对未登记的事项改写均保留待定，原事项匹配而主体错置则判为不符。征用或任务完成已被否定，或已及时归还或恢复原状且已依规定付费，均排除本项结算违反。若已触发结算且已付费，未及时归还而及时恢复与否待查，违反仍待定。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_060 --articles 75 78`，再运行 `lake env lean CnLaw/Semantics/Administrative/Counterterrorism/Relief.lean` 核对文末算例。完整原文对照另由 NormVerify 生成并编译。
