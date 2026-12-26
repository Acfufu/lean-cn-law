## 慈善组织何时能要求受益人改正、解除协议并要求返还财产？

[《中华人民共和国慈善法》第59、60、81条](https://mzt.fj.gov.cn/mgj/flfg/202409/t20240906_6513071.htm)（cn_06_024，2023-12-29 修正，[主席令第十六号](https://www.mod.gov.cn/gfbw/qwfb/16277105.html)规定修改决定自 2024-09-05 施行）。固定正文见 corpus/national/cn_06_024/articles。

模块 `CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid`，命名空间 `CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid`。本模块复用 TrustsAndProperty 与 InformationDisclosure。

假设某慈善组织与受益人约定本期最多用 100 元。协议有效，其他使用偏离和其他严重违约均已排除。支出 100 元不触发改正权，100.01 元可要求改正。是否拒不改正待核时，解除并要求返还的权利仍待核。支出 99.99 元时，如果约定必须用足 100 元，结论就会改变。上限和定额来自个案协议，法律没有在这里设定统一金额。

| 条款与抽取记录 | 核对与输出 | 全称证明 |
| --- | --- | --- |
| 第59条第1款 i_90[0–1] | principles、exclusion 分别核公开、公平、公正与禁止指定。管理人员的利害关系和直接或变相指定须结合判断，单有关系不等于指定。 | `selection_status` |
| 第60条第1款 i_91[0] | signing 核对根据需要可以签约及双方权利义务、用途、数额、使用方式等。按需签约依据与有效协议分开。amountMismatch 按分比较，等额符合，超额偏离，少用取决于是否须用足。 | `amount_status`、`shortfall` |
| 第60条第2款 i_92[0–2] | stewardship 分开珍惜资助与按约使用。cure 将“其”按原记录还原为受益人。未按约使用或其他严重违约均可要求改正，recovery 再核同一事项拒不改正。 | `assessment_status`、`settlement_status`、`settlement_rights`、`over_limit` |
| 第81条第1款 i_127[0] | notice 面向慈善组织及慈善信托受托人，逐人列出资助标准、工作流程、工作规范中的漏告项与待查项，两者可同时存在。 | `notice_review_status` |

`assessment_status` 与 `settlement_status` 分别核对一般协议和金额结算的五项输出。即使实际用量待查，若有效协议和其他严重违约已证实，仍可要求改正。此时若已排除其他使用偏离，是否未按约使用仍待核。

选择或告知瑕疵不在模型中自动否定协议。第81条的“等”保留其他信息。利害关系、协议效力与解释、同一核算时点、严重性及拒不改正均须另查。settle 只处理上限或定额，性质不明但确定二者择一可输入待核。其他条款用 assess 录入偏离，证据不足保留待定。未成立协议仅排除此项协议救济。权利成立不推定已经行使，模型不算返还金额或行政责任。

复现时在仓库根目录运行以下命令。第一步仅预检，第二步检查叶模块及投影。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_06_024 --articles 59 60 81 --file CnLaw/Semantics/Social/CharityLaw/BeneficiaryAid.lean
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid
```
