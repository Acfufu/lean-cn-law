## 海警可以通缉时，能否立即商请公安协助或采取技术侦查措施？

[《中华人民共和国海警法》第39、40条](https://wb.flk.npc.gov.cn/flfg/PDF/93b84b8fd97340bf86392e9d320131c3.pdf#page=5)分别规定技术侦查和通缉追捕。[主席令第七十一号](https://wb.flk.npc.gov.cn/flfg/PDF/93b84b8fd97340bf86392e9d320131c3.pdf#page=1)载明 2021-01-22 通过并公布，2021-02-01 施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至 2026-08-28 仍列本法为 2021 年通过。公报四款与固定语料 `corpus/national/cn_04_073`（镜像 8cfb75cf）文字、标点一致。

设海警正在追捕一名应当逮捕的在逃犯罪嫌疑人。即使通缉方案符合规定、追捕措施有效，海警尚未发布通缉令，第40条第2款的商请依据仍不成立。如果该人已被其他机关通缉，且追捕所必需的这项技术侦查措施已经批准，第39条第2款的条件可以成立。没有海警发布记录而发布事实尚待核实时，商请依据待核。

| 条款与抽取记录 | 核查结果 | 定理 |
| --- | --- | --- |
| 第39条第1款 i_57 | 立案后，五类犯罪任一成立，还要符合刑诉法和有关规定并经严格批准。适用范围确认后，完整方案还须按规定交由有关机关执行。范围未确认时，即使已查明未按规定交接，方案仍待核。 | `investigation_iff`、`referral_review`、`referral_pending_scope`、`referral_distinct` |
| 第39条第2款 i_58 | 在逃嫌疑人或被告人正在被追捕。被通缉、批准逮捕、决定逮捕三者任一即可满足该项条件。另查技侦批准和具体措施必需性。 | `capture_iff`、`role_boundary`、`decision_path`、`pending_warrant` |
| 第40条第1款 i_59 | 仅列应当逮捕且在逃的犯罪嫌疑人。对象符合时再查按规定发布与采取有效措施追捕归案的方案。 | `warrant_iff`、`plan_iff` |
| 第40条第2款 i_60 | 以海警实际对嫌疑人发布通缉令为据，可以商请公安协助。 | `assistance_iff`、`issuance_controls` |

依[第38条](https://www.ccg.gov.cn/zcfg/202405/t20240515_180.html)，核查海警机构办理海上发生的刑事案件。第81条规定的我国管辖海域以外执法任务，相关程序可以参照执行，适用性须另核。比较限于同一时点、同一人和同一案件。首参核实主体、适用范围及材料一致性，未确认则全部待核。身份已确定为两类之一但尚不能细分时，第39条第2款身份条件成立，第40条身份条件待核。适用范围确认后，必要条件已否定可排除该款依据，备选之一已成立无需等待其余备选。四款均保留裁量。案件归类、何谓应当逮捕、批准效力、必要性、执行交接与措施有效性由外部审查。未推断已归案、公安必须协助或措施整体合法，未处理身份变更、撤销通缉或其他法源的救济。

模块及命名空间为 `CnLaw.Semantics.Administrative.CoastGuard.Pursuit`。四项投影逐款核对许可、主体、事项、条件和范围。i_58 主体沿用海警机构。i_57 的刑诉法转引保留在整款引文中，抽取条件未单列，模型以 `criminalProcedureAndRelatedRules` 单独核查。复现命令如下。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_073 --articles 39 40
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.CoastGuard.Pursuit
```
