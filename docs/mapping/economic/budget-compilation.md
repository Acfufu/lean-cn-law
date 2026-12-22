## 预算编制时怎样查漏项和混编

模块 `CnLaw.Semantics.Economic.Budget.Compilation`，命名空间 `CnLaw.Semantics.Budget.Compilation`。

[《中华人民共和国预算法》](https://jsca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_bd23a5e439e5447fb88b1d8bb98b9118.html)（`cn_05_019`，2018-12-29 第二次修正并施行）。2026-12-19 核对下列引文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/预算法` 一致。[辽宁省审计厅转载文本](https://sjt.ln.gov.cn/sjt/sjzc/flfg/2026092410042787974/index.shtml)仍列该版。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 4(2) | 政府收入和支出分别逐笔核查。两份清单都已证实穷尽且各笔均纳入才通过。即使另一侧尚未查清，一笔确定遗漏就足以否定。 | `budget_both_sides`、`budget_known_omission` |
| 5(2) | 四类预算逐类查完整和独立。政府性基金、国有资本经营、社会保险基金预算另查与一般公共预算的衔接。前项通过，国有资本经营预算的衔接仍可能未决。 | `budget_four_books`、`budget_three_links` |
| 8(1) | 本部门预算和所属各单位预算都须纳入。本部门已纳入、单位清单为空时，确认无所属单位则通过，未查清则未决。 | `budget_unit_roster`、`budget_empty_roster` |
| 9(2) | 两笔分属不同基金项目且不加区分地合编，构成混编。另查所审项目是否依据收入情况、实际支出需要并做到以收定支。这三项均满足仍可能混编。 | `budget_fund_pooling`、`budget_fund_bases` |
| 10(2) | 按收支平衡原则编制且未列赤字时，仍须安排资金调入一般公共预算。安排未核则未决，确认没有安排则不满足。实际划款另查。 | `budget_capital_requirements` |
| 11(2) | 统筹层次或社保项目任一不同，都须区分编制。合编时即使项目相同，层次不同仍构成混编，层次未核则混编未决。第二项要求所查两笔未混编且预算平衡。 | `budget_insurance_dimensions`、`budget_insurance_joint`、`budget_same_project_contrast` |

每次只查同一年度、归属已核定的记录。事实未查明或证据冲突时，该项未决。清单缺少穷尽证明只表示范围待核。第9、11条只对所选两笔查混编，保留分项的汇总不算混编。要排查整份预算，须核遍相关记录对。

参照[《中华人民共和国预算法实施条例》](https://app.www.gov.cn/govdata/gov/202008/20/461993/article.html)（第97条规定自2020-10-01施行）第3、35至39条，基金预算编制还涉及上年结余等来源，社会保险基金须考虑精算平衡。以收定支、平衡及衔接均由外部核定，不按当年本级收入和支出简单相减，也不设调入比例。以上证明限于所列条件。
