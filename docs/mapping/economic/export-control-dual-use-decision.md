## 两用物项出口申请逾期未决，能否按拒绝许可申请复议？

模块 `CnLaw.Semantics.Economic.ExportControl.DualUseDecision`，命名空间 `CnLaw.Semantics.Economic.ExportControl.DualUseDecision`。

[《中华人民共和国出口管制法》](https://www.mofcom.gov.cn/zfxxgk/gkml/art/2020/art_76b5fa416a4c42afa8af295eefffdffc.html)（`cn_05_059`）2020-10-17 通过，第49条规定自 2020-12-01 施行。[截至 2026-08-28 的有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列本法为 2020 年通过。第21、22、41条与固定语料正文一致。

假定主管部门已受理两用物项出口申请，依法核定的末日在日历上编号为12。下文数字是日期序号，不表示办理天数。第13日仍未决定，按期决定这一项已不满足，但仅凭逾期无法触发第41条。若第13日明确不予许可，有关组织或个人不服，就可以依法申请复议。此时尚无复议决定，不能把原拒绝决定当作最终裁决。

是否作出决定和是否答复须分别查证。[《中华人民共和国行政复议法》第十一条第三项](https://hunca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_719196b6d7e540dc8adbe8b009933b04.html)（2023-09-01 修订，2024-01-01 施行）另列申请行政许可时行政机关在法定期限内不予答复的情形。本模型不判断该路径是否成立，也不推论其终局性。

核定末日须查[《中华人民共和国两用物项出口管制条例》第十七条、第二十六条第二款](https://www.mofcom.gov.cn/zwgk/zcfb/art/2024/art_bf56a4c613eb47af85712117561d609e.html)（2024-12-01 施行）。一般自受理起45个工作日内决定，不予许可须书面告知申请人。需报国务院批准或报国务院、中央军事委员会批准的情形，以及向列入关注名单的进口商、最终用户出口两用物项的单项许可审查，均不受上述一般期限限制。依法组织鉴别、征询专家意见或实地核查所需时间不计入一般审查期限。不能确定适用末日时留待核实。

| 条款 | 核查内容 | 证明 |
| --- | --- | --- |
| 第21条第1款 | 向国家两用物项出口管制管理部门申请时，核查相关材料是否提交、提交是否符合法律和行政法规、内容是否真实。真实性待查且其余满足时保留未定。 | `filing_status`, `filing_iff`, `filing_unknown` |
| 第22条第1款第1句 | 核受理、单独或会同有关部门审查、依法审查和按期决定。准予与拒绝均包含末日。日期不清保留未定，末日仍未决定不提前判逾期。 | `procedure_status`, `procedure_iff`, `dated_status`, `decision_window`, `deadline_missing`, `missing_dates`, `last_day`, `overdue_pending` |
| 第22条第1款第2句 | 准予后由发证机关统一颁发出口许可证。准予且尚未发证时，全程序尚未齐备。 | `grant_effect`, `issue_iff` |
| 第41条第1款第1、2句 | 拒绝许可、有关主体和不服共同触发申请权。仅对同一争议的复议决定判断终局性。 已拒绝、确有不服且尚无复议决定时，主体关系待核则申请权待核，明确无关才排除该主体依本条申请。 | `review_status`, `review_iff`, `finality_iff`, `unresolved_decision`, `refusal_alone` |

`compliance` 分列申请和主管部门程序。单独、会同是可选方式，至少一种成立即可。已知尚未决定或已拒绝时不要求发证，决定待核时发证项也待核，不评价其他发证行为。`consequences` 分列应发证、可申请复议和已有最终裁决。输入限同一时点的相容证据，冲突项待核。不推算期限起点、扣除期间或具体天数，不判断许可实体标准、复议受理、其他救济或决定效力瑕疵。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_059 --articles 21 22 41`，再运行 `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Economic.ExportControl.DualUseDecision --articles 21 22 41`。第21、22条对应 `i_40[0]`、`i_41[0]`，第41条两句对应 `i_70[0]`、`i_70[1]`。第22条抽取事项缩写了依法审查的依据，投影精确比对该缩写和期限。审查依据另按原文核实，不能从缩写推出审查合法。

第22条同一记录分别核对程序和两种备选决定。决定词表不附个案日期，未决和待核仅说明观察时的事实状态。第41条两项投影共用整款原文，分别核对申请权和法律效果。第二句的主体是抽取标签，不据此认定管辖机关。
