---

## 公务员职位能否实行聘任制，履约争议如何救济

[《中华人民共和国公务员法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_6af2e9cf52224593b4dc15258bb34860.html) · cn_04_045 · 2018-12-29 修订，2019-06-01 施行。第十六章第100–105条。 [全国人大常委会公报2019年第1号](https://wb.flk.npc.gov.cn/flfg/PDF/a4eda488197f43099e611ccef594f0bd.pdf#page=11)

模块 `CnLaw.Semantics.Administrative.CivilServant.Appointment` · 命名空间 `CnLaw.Semantics.CivilServant.Appointment`

| 条文 | 判断和边界 | 定理 |
| --- | --- | --- |
| 100 | 第1款核专业性较强或辅助性、工作需要与省级以上主管部门批准。第2款排除涉密职位，即使已经批准。只判断可否采用聘任制。 | `secret_blocks` |
| 101 | 第1款按公开招聘或直接选聘分别核参照考录程序或人员条件。方式未明时两种结论一致才取该值。第2款按聘后总量核编制（人）和工资经费（分），等额通过，一项超额即否。限额信息不全且无其他否定条件时待核。 | `proposal_test`, `method_choice`, `unknown_staff`, `missing_limits` |
| 102 | 第1款签约核平等、自愿、合意、书面和双方权义，协商变更或解除单核合意。第2款对三类已发生事件独立核同级主管部门备案。未报则尚欠备案，是否已报不明则待核。两者都不改变合意判断，不推定合同效力。 | `signing_test`, `filing_independent`, `event_review` |
| 103 | 第1款核期限、职位、职责、工资、福利、保险和违约责任等明列内容。第2款合同12至60个日历月，试用可省略，约定则1至12个月，均含端点。第3款对同时提出工资制度和具体办法的方案核协议工资与中央主管部门制定。 | `listed_terms`, `duration_limits`, `span_evidence`, `omitted_or_unknown`, `uncertain_trial`, `pay_rules` |
| 104 | 只核机关管理所聘公务员是否兼据本法和聘任合同。二者缺一即不满足，未查明一项且另一项成立则待核。 | `dual_basis` |
| 105 | 第1款限本人和所在机关履约争议，从发生起60日内申请仲裁。第2款核按需由省级以上主管部门设委员会受理申请，核主管部门、聘用机关、聘任制公务员三方代表和法律专家。第3款不服裁决从接到裁决书起15日内向法院起诉。执行另核裁决生效及对方生效后不履行。 | `independent_windows`, `missing_days`, `panel_test`, `missing_representative`, `other_party` |

以下示例仅核第十六章。同一辅助职位有工作需要、已获批准且确认不涉密，直接选聘符合条件者，两项正好满额可通过，工资经费再多一分即不通过。期限按完整日历月另记余期，五年再多一点即超限。试用约定和时长均未查明时待核，若已知候选时长合规，则约定与不约定均通过区间检查。各起算点分别输入外核经过日数。日数未明且其余条件成立时待核。争议发生后第61日超出本条仲裁窗口，不能据此推知裁决书已送达或裁决生效。日历算法、特别规定、实际受理、效力与胜败均留待外核。

一年合同约定十二个月试用仅通过第103条第2款的区间检查。另查[2017年《聘任制公务员管理规定（试行）》](https://app.www.gov.cn/govdata/gov/201709/29/412630/article.html)，第10条所列直接选聘情形针对专业性较强的职位，另有工作急需、人选少、难以公开招聘和批准条件。第14条另规定首次签约试用期和领导职务聘期、试用期，第15条要求变更或解除采用书面形式，第24条还列明终止备案。上述示例不判定这些规定与修订后法律的适用关系。

固定语料核对使用 `corpus/national/cn_04_045/source.json` 及 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_045 --articles 100 101 102 103 104 105`。叶模块例证复现使用 `lake env lean CnLaw/Semantics/Administrative/CivilServant/Appointment.lean`。
