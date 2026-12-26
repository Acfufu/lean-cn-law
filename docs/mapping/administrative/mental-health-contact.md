---

## 医院暂时限制探访时，谁能查病历、谁能起诉？

模块 CnLaw.Semantics.Administrative.MentalHealth.ContactAndRecords，命名空间 CnLaw.Semantics.MentalHealth.ContactAndRecords

《中华人民共和国精神卫生法》（`cn_04_059`）2012-10-26 通过，第85条规定自 2013-05-01 施行。采用[北京市卫健委公布的修正全文](https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992810.html)，本次修正依[主席令第六号](https://renda.bjtzh.gov.cn/renda/zlk/flfg/2026052215393887662/index.shtml)于 2018-04-27 施行。

住院患者处在急性发病期，医院暂时限制探访。即使患者本人查阅可能对治疗产生不利影响，按第47条但书的主语理解，监护人仍可查阅、复制。只具有近亲属身份的人不能单凭第47条查阅，却可能依第82条起诉。

| 条款 | 判断范围 | 定理 |
|---|---|---|
| 第46条第1款第1、2句 | 住院且所涉权利在通讯、会见探访者等范围内，医疗机构及其医务人员负尊重义务。在此前提下，仅暂时限制且处于急性期或以避免妨碍治疗为目的（两项理由至少一项）才排除禁令。两项理由齐备也不能支持长期限制。 | `respect_cases`、`ban_cases`、`temporary_limit_preserves_rights` |
| 第47条第1款第1句 | 医疗机构及其医务人员对病情、治疗措施、用药、约束、隔离等应记事项逐一核履行。须如实记入病历并向患者或监护人至少一方如实告知同一内容。 | `documentation_cases` |
| 第47条第1款第2、3句 | 患者本人的治疗风险待核时，其查阅、复制权待核。医疗机构拟定保存期按完整公历年计，29年不足，30年达标，期限未知保留待核。未推定起算日或届满销毁权。 | `access_cases`、`retention_cases` |
| 第82条第1款 | 患者、监护人或近亲属认为行政机关、医疗机构或其他有关单位和个人违反本法并由此侵害患者合法权益，可依法起诉。不要求先证实侵害，不判断受理或胜诉。 | `suit_cases`、`relative_can_sue_without_access` |

第47条列明患者和监护人，第82条另列近亲属。`relativeOnly` 表示不兼任监护人的近亲属，只有已排除三种身份才用 `outsider`。算例在治疗风险已排除、两项主张均具备时，逐一核对两份主体名单与相应赋权结果。

医学判断、权利范围及身份由外部核实。监护人兼近亲属按监护人求值，身份不明时分候选代入。事实按已证实、已否定、待核三值处理，合取有否定即否定，析取有肯定即肯定。未获本条赋权不排除其他依据。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_059 --articles 46 47 82`，对照六段原文，再运行 `lake env lean CnLaw/Semantics/Administrative/MentalHealth/ContactAndRecords.lean` 检查定理和文末投影前的算例。
