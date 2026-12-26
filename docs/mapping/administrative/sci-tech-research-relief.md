## 项目没做成，兼任负责人的科研人员能否同时免责？

模块 `CnLaw.Semantics.Administrative.SciTechProgress.ResearchRelief`，命名空间 `CnLaw.Semantics.SciTechProgress.ResearchRelief`

[科技部公布的《中华人民共和国科学技术进步法》](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202201/t20220118_179043.html)（2021-12-24 第二次修订，第117条规定自 2022-01-01 施行）。2026-12-26 对照固定语料 cn_04_019 的第68、97条，各一款。

同一人可以分别满足两组条件。假设财政性资金设立的企业负责人也承担高风险、探索性强的研发项目，已尽责仍不能完成。在成果转化决策中，他锐意创新但出现偏差，尽到合理注意义务且未牟取非法利益。此时项目证明材料充分而监督职责未尽，只有项目失败免责成立。反过来，监督已尽而项目证据待核，决策免责成立，项目免责待定。材料足证且监督已尽时，两项免责可同时成立。

| 条款 | 判断范围 | 定理 |
| --- | --- | --- |
| 68.1 | 首句是国家鼓励政策。次句沿用 ResearchResources 的项目免责规则。承担项目的科技人员身份未获肯定，或材料足证与尽责、仍不能完成任一否定相冲突，先保留未定。其余情形中，探索性强、风险高、尽责、仍不能完成、材料足证有一否定即排除，全肯定才成立。 | `failure_negative`、`failure_pending` |
| 97.1 | 相关负责人在科技管理改革、研发、成果转化任一活动中锐意创新探索，有决策失误或偏差，须同时尽到合理注意和监督管理职责，且未牟取非法利益。任一必要条件否定优先，其余条件无否定而有待核则未定。 | `decision_iff`、`decision_negative`、`decision_pending` |
| 97.1 | 财政性资金设立按共同修饰读法约束研发机构、高校和企业，按就近读法只约束研发机构。项目资助不能代替设立资金。其他单位排除。类别未明且确定非财政设立时，共同读法排除，就近读法待核。 | `formation_boundary`、`unresolved_unit`、`enterprise_split` |
| 97.1 | 同一人兼有两种身份时，固定其余要件成立，第68条项目免责随证明力变化，第97条决策免责随监督履职情况变化。两项各可成立、否定或待核。 | `separate_relief` |
| 97.1 | 确认企业未利用财政性资金设立，其负责人在推进科技管理改革中出现决策失误，其他条件均满足。共同修饰读法排除决策免责，就近修饰读法支持免责。 | `formation_disagreement` |

两种读法供复核，未认定权威解释。第97条的结构化记录将单位与相关负责人合成主体，抽取条件漏列“锐意创新探索”，投影对齐现有四项条件，全文和执行模型保留该要件。两条均未在本条规定救济程序或数额期限。未推出其他责任成立或免除。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_019 --articles 68 97`，再用 `lake env lean CnLaw/Semantics/Administrative/SciTechProgress/ResearchRelief.lean` 检查定理和反例。
