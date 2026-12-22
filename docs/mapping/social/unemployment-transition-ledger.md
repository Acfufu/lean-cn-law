## 视同缴费工龄影响哪一轮，余额差错何时看不出来

模块 `CnLaw.Semantics.Social.UnemploymentInsurance.TransitionLedger`，命名空间 `CnLaw.Semantics.UnemploymentTransition`

[《社会保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)第46、50条（2018-12-29 修正，`cn_06_020`），[《失业保险条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=517)第16、17条（国务院令第258号，1999-01-22 施行），[《失业保险金申领发放办法》](https://rsj.liaoyuan.gov.cn/xxgk/zcwj/202605/t20260521_737509.html)第14、15条（2024-06-14 第三次修订），[实施《中华人民共和国社会保险法》若干规定](https://www.mct.gov.cn/preview/whhlyqyzcxxfw/zhgl/202105/t20210513_924442.html)第14条（人社部令第13号，2011-07-01 施行）。

初次核定时，实行个人缴费前按国家规定计算的工龄，按认定月数与条例发布后实缴月数合并。两段范围、重叠处理和零散天数由经办机构核实。漏计工龄恰在跨过12、60或120个月门槛时改变国家上限。三档上限依次为12、18、24个月，未满一年记零。地方实际核定另查。见 `omission_changes_limit_iff`、`first_record_iff`。

例如视同1个月、实缴59个月，核定18个月、领3个月后再就业。再次失业时新缴59个月，若申报新增13个月，旧余15个月已足以使合计封顶，新增仍超档。误把旧工龄再计一次就会漏查。反过来，漏记首轮工龄会使原本通过的整份账转为复核，当且仅当首轮核定超过实缴对应的上限。见 `omission_review_iff`、`transition_examples`。

每行依次输入当轮缴费、新增核定、已领月数。条例和办法允许合并，本模型依社会保险法合并，先封顶再扣已领。输出余额及历轮合并后、支领前距离24个月的最小差额。空表保留余额，差额初值24。超档、超领或不属本路径均转复核。见 `empty_iff`、`step_iff`、`review_iff`。

同一串后续记录下，较小期初余额通过核对且较大余额不超过24个月时，期末相差月数等于期初差额与上述最小差额中的较小者。期初不同，只有较小账也曾达到24个月，期末才相同。例如期初8与11，连续新增14、6、4并各领5、3、10后，两账余额依次为17与19、20与21、14与14。见 `surviving_difference`、`equal_balance_iff`、`convergence_examples`。

仅核对普通待遇，各轮非本人意愿中断、登记和求职要求已核实，且各轮有新增核定、已领金。期限自办理失业登记之日起算，模型不推算日期。不符合条件时保留缴费、短期再就业续领和延长待遇另查。示例只检验月数。

## 社会保险法第四十六条的核对步骤

| 法条 | 核对内容 | 定理 |
| --- | --- | --- |
| 社会保险法第四十六条、申领发放办法第十五条第一项 | 首次合并视同工龄与实缴时间，核对核定月数、再就业前已领月数及漏计影响 | `first_record_iff`、`omission_changes_limit_iff`、`omission_review_iff` |
| 社会保险法第四十六条、失业保险条例第十七条 | 逐轮核对新增期限，合并余额封顶后扣除已领月数 | `empty_iff`、`step_iff`、`review_iff` |
| 社会保险法第四十六条 | 后续记录相同时，核对初始余额差额还剩多少，以及两份账的余额何时相同 | `surviving_difference`、`equal_balance_iff` |
