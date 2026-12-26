## 仅扰乱用电秩序，能否中止供电并罚五万元？

假设用户只扰乱用电秩序，情节不严重。供电企业可以制止，电力管理部门应责令改正并给予警告。若用户拒绝改正，按本模型对第65条的理解，电力管理部门可以在责令改正、给予警告的基础上中止供电并罚五万元，也允许只采取两项基础措施。若已排除拒改，中止供电就缺少本条依据。拒改尚待查明时，该方案待定。

[《中华人民共和国电力法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_c219d97d97a348d9b08b36c3a8a2485e.html)（`cn_05_025`）第75条定原法自1996年4月1日施行。2009、2015年修正后，[第三次修正决定](https://hbj.nea.gov.cn/xxgk/fdzdgknr/hbjgfl/flwj/202311/t20231105_196016.html)于2018年12月29日公布施行，修改第25条第3款。本题按该版第32、65条逐款核对。

模块 `CnLaw.Semantics.Economic.ElectricPower.UnsafeUse`，命名空间 `CnLaw.Semantics.ElectricPower.UnsafeUse`

| 条款及抽取记录 | 输入与判断 | 定理 |
| --- | --- | --- |
| 第32条第1款 i_53 | 核用户用电身份及行为。结合第65条“或者”，将第32条“和”理解为并列禁令。供电安全、用电安全、供电秩序、用电秩序任一路径即可。 | `breach_status` |
| 第32条第2款 i_54 | 只核供电企业可制止的行为范围，四项全排除才否定。未将制止等同于中止供电。投影仅接受该记录对制止行为的确切改写。 | `intervention_status` |
| 第65条 i_111 | 电力管理部门的方案漏责令改正或漏警告均不完整。严重或拒改任一成立即可开启裁量，抽取的时间字段只限定加重措施。 | `basic_measures`、`suspension_status`、`risk_cases` |
| 第65条 i_111 | 不并罚用 none，明确并罚则按整数分检查 1 至 5,000,000，含两端。0 分和超出 1 分均排除。 | `fine_status`、`refusal_edges`、`pairing_boundary` |

`review.expected` 依次接收用户用电、同一行为的四项事实、情节严重、拒改、未中止时并罚组合的复核意见和拟议方案。复核意见未定时，仅在基础措施上并罚且其余要件齐备仍待定。已知越界或缺必需措施则直接排除。1 分是表示精度下最小正额。模型不裁断危害程度、拒改事实、组合争议、罚额适当性或停电通知程序。通知另见[供电映射](electric-power-supply.md)。

投影分别核对主体和抽取谓词。主体错配时比较不通过，陌生谓词则无法解码。负控包括把“或者”改成“并且”、把“可以中止”改成“应当中止”、把“五万元以下”改成“五万元以上”。

复现时在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_025 --articles 32,65` 和 `lake env lean CnLaw/Semantics/Economic/ElectricPower/UnsafeUse.lean`。三款均用完整引句，整条核验以生成后报告为准。
