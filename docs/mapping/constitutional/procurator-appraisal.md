## 检察官考核只看年度实绩，五人委员会能否通过核查？

模块 `CnLaw.Semantics.Constitutional.ProcuratorDiscipline.Appraisal`，命名空间 `CnLaw.Semantics.ProcuratorDiscipline.Appraisal`。

[最高检公布的《中华人民共和国检察官法》](https://www.spp.gov.cn/spp/gyssshmhsh/201904/t20190423_440081.shtml)（`cn_02_027`，2019-04-23 修订，依第70条自 2019-10-01 施行）。第39条限定为本院考评委员会负责本院检察官考核。以下逐款对应固定语料 `corpus/national/cn_02_027/articles`。

即使五名委员中由本院检察长担任主任，只做年度考核、只看实绩仍有两处问题。平时考核没有结合进来，另外四项内容也没有考核。实绩应当重点考核，法律在这几条没有规定具体分值。

| 条款 | 核查方法与输出 | 定理 |
| --- | --- | --- |
| 第40条第1、2款 | 按完整名册去重计人。5至9人含两端和偶数，主任须为本院检察长。人数待核但主任已知不符时仍能否定，人数合规而主任身份未核时待定。 | `committee_iff`, `committee_rejected_iff`, `chair_pending`, `unknown_size` |
| 第41条 | 分别核实全面、客观、公正、平时与年度相结合。两套材料都在，仍需查明如何结合。已确认没有结合时，其他条件不能补足。 | `process_iff`, `no_combination` |
| 第42条第1、2句 | 实绩、职业道德、专业水平、工作能力、工作作风逐项核对，另核实实绩是否为重点。允许其他内容。`outstanding.expected` 列出尚未证实的项目。未穷尽核查时缺项待定，穷尽后缺项才否定。 | `content_iff`, `evidence_gap` |
| 第40至42条联读第44条 | 三条全部满足仍可对结果有异议。已核实本人和考核结果时，本人有异议即可申请复核，书面通知状态另查。 | `appraisal_iff`, `appraisal_rejected_iff`, `objection_even_if_complete` |

联查中，人数或主任确定不符、第41条任一要求确定未满足、穷尽核查后发现第42条缺项，任一情形都能否定。其余情形中，全部证实才肯定，否则待核。例如，五人委员会的主任合格，第41条四项均满足，材料只证实考核了实绩且以此为重点。尚未查完时待核，确认这就是全部考核内容时才否定。

同一次考核的主体、证据一致性及评价性事实由外部核实。资料矛盾时相关事实待核。内容清单只记已证实项，重复记录不补缺。清单不能单独表达部分调查中已查明的反证。这里不判断等次、结果效力及复核成败。第43、44条沿用[考核结果与复核模型](procurator-discipline.md)。

复现时在仓库根目录运行下列命令。前者检查条款与抽取记录，后者检查证明和文件末尾的例子。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_027 --articles 40 41 42 --file CnLaw/Semantics/Constitutional/ProcuratorDiscipline/Appraisal.lean
lake env lean CnLaw/Semantics/Constitutional/ProcuratorDiscipline/Appraisal.lean
```
