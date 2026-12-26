## 刑法 · 判决执行前的羁押怎样折抵刑期？

3 月 6 日起执行判决。清单有 8 笔记录，覆盖 3 月 1 日至 7 日，其中 2 日登记了两次。1 日已折抵，5 日记为监视居住。6 日开始计算刑期，不能再把它算到执行前。此次只计 2、3、4 日。按管制换算为 6 日，按拘役、有期徒刑各换算为 3 日。

[《中华人民共和国刑法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)第 41、44、47 条均从判决执行之日起计算刑期。[条文模型](../../../CnLaw/Semantics/Criminal/Sentencing/CustodyCredit.lean)以 2023 年 12 月 29 日修正的文本为准，分别核对起算点和折抵比例。第 47 条的抽取记录另列“判处有期徒刑”这一条件，主体与事项也作了改述。条文引文保留原文，核验抽取记录时单独比对这些字段。

模块 `CnLaw.Semantics.Criminal.Sentencing.CustodyCredit`，命名空间 `CnLaw.Semantics.CriminalCustodyCredit`。

| 条文 | 从清单到结果 | 定理 |
| --- | --- | --- |
| 第 41 条 | 管制。羁押一日折抵刑期二日。 | `art41_source`、`art41_assessment` |
| 第 44 条 | 拘役。羁押一日折抵刑期一日。 | `art44_source`、`art44_assessment` |
| 第 47 条 | 有期徒刑。羁押一日折抵刑期一日。 | `art47_source`、`art47_assessment` |
| 三条共用 | 只计执行前、未标为监视居住且未折抵的羁押日。按日去重后逐日计数与集合计数相同。 | `eligible_iff`、`eligible_nodup`、`eligible_count` |
| 三条共用 | 补录日期不会增加剩余日数。重复、重排或补入排除项不改变任何一项结果。 | `additional_dates`、`same_dates`、`excluded_date` |
| 三条共用 | 核对两个合计、剩余日数的单调性、刚好抵完与出现超额的界线、零值和三刑种对照。 | `conservation`、`remaining_antitone`、`thresholds`、`zero_custody`、`zero_term`、`worked_examples` |

### 换算日数超过待抵日数怎么办？

输入本次核算前尚待折抵的日数。实际折抵取待抵与换算日数中较小者。待抵日数扣除实际折抵后得到剩余，换算日数扣除实际折抵后得到超额。沿用上例，管制尚余 5 日时，三项依次为 5、0、1。拘役尚余 5 日时为 3、2、0。有期徒刑尚余 4 日时为 3、1、0。日数用于测试本次核算，不表示法定宣告刑的期限。

日期有效性、执行日、刑期换算、记录完整性、各日性质和归属、既往折抵均须外部核实。标记冲突留待查证。指定居所监视居住另依[《刑事诉讼法》第 76 条](https://wb.flk.npc.gov.cn/flfg/PDF/da00605597e54c3099cf628755a26e67.pdf#page=9)计算。超额只提示复查，本模型不认定跨案抵充、赔偿或实际释放日期。
