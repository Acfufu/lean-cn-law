## 社区矫正交付、电子定位与撤销缓刑或假释

[《中华人民共和国社区矫正法》](https://www.szns.gov.cn/nsqsfj/gkmlpt/content/7/7126/post_7126759.html)（cn_04_072）于2019-12-28通过，2020-07-01施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15)行政法第72项列2019年通过文本。2026-12-17核对七条，深圳市南山区司法局公开页的逗号、分号、冒号、项号括号为半角，统一为固定镜像的全角后正文一致。引文保留镜像标点。

模块 `CnLaw.Semantics.Procedural.CommunityCorrections.Execution`，命名空间 `CnLaw.Semantics.CommunityCorrections.Execution`。按刑事执行程序编排。第49条另见既有法定期间专题。本表只覆盖列明的判断。

| 条款 | 改变哪个事实会改变结果 | 证明 |
| --- | --- | --- |
| 20 | 决定机关自生效起5日内通知、10日内送达。分别核同时抄送检察院及执行地公安机关、异地时执行地机构转送义务的触发。 | `document_limits`、`missing_document_times` |
| 21(1)–(3) | 管制、缓刑、假释由本人自生效起报到。法院决定暂予监外执行，由看守所或执行取保候审、监视居住的公安机关自收到决定起移送。监狱管理机关或公安机关批准的，由监狱或看守所自收到批准决定起移送。均为10日。主体不符时主体依据待定，仍可单查计数。 | `bearer_routes`、`handover_clock`、`unknown_handover` |
| 27(1)、29(1)第2项 | 离市县或迁居须报批，有正当理由应批准。正常工作生活需要经常跨市县可酌情简化。离市县、无正当理由、未经批准三者缺一，不能确认第2项。经常跨区事实待核不影响已确定的报批义务。 | `simplification_keeps_duty`、`absence_elements`、`travel_duties_status` |
| 29(1) | 违反禁止令、上述擅离、拒报受警告、违规受治安处罚、拟提请撤销缓刑或假释或暂予监外执行收监执行，至少一项且有县级司法行政部门负责人批准才可使用。 | `tracking_iff` |
| 29(2) | 首次与每次延长分别不超过3个月。每次还须届满、经评估仍有必要且获批。任意有限次均可逐段合限，当前无需继续使用仍须及时解除。 | `duration_iff`、`segment_boundaries`、`repeated_extensions` |
| 46(2)–(3) | 考验期犯新罪或发现宣判前漏罪由审案法院撤销。其他需撤销事由走机构建议程序。单核原审或执行地法院范围、抄送检察院、理由和证据。其他撤销事由待核时，排除新罪和漏罪也不能确认建议义务。向哪一法院送达尚待核实时，仍可独立核对抄送、理由和证据。 | `proposal_route`、`proposal_steps`、`routes_status`、`proposal_status` |
| 47、48(1)(4) | 建议同时有逃跑或社会危险可能，可提请逮捕。法院决定限48小时。逮捕后羁押与收建议书后裁定各限30日。裁定书送达机构和公安机关、抄送检察院另查。不予撤销且已逮捕须立即释放。已逮捕但裁定方向未明时，本款释放义务待核。同时提出建议且一项风险排除、另一项待核时，提请权限待核。 | `request_conditions`、`arrest_and_ruling_limits`、`unknown_limits`、`custody_first_iff`、`release_before_limit`、`release_status`、`arrest_request_status` |

计数由外部按法定起点和日历核定，0表示尚未经过一个计数单位。依“内”“不得超过”含本数，分别覆盖4/5/6、9/10/11、47/48/49、29/30/31。月按各段终点早于、等于、晚于满3个月的日期比较，不折成90日。未核或矛盾的事实传未定，计数传空。独立要件仍可决定合取或析取的结果。

### 两个30日何时会错开

- 在同一连续计日轴上，存在羁押已超限而当日裁定仍及时的日期，当且仅当实际逮捕早于法院收到建议书（`custody_first_iff`）。倒序只是算术条件。收件早于逮捕时，在逮捕后第30日裁定已逾期（`ruling_first`）。同时提出两项请求不能直接证明实际收件与执行时间。
- [刑事诉讼法第105条](https://www.samr.gov.cn/jjz/djfg/gjflfg/art/2023/art_929f3de7d593441bbe63fe0eecd05e10.html)区分节假日末日顺延与在押期间。假定先收件或同日收件，且仅裁定末日依法顺延，至该末日已经逮捕，则羁押超限恰在顺延日数大于两起点间隔时发生（`shifted_deadline`）。例如同日收件和逮捕，若裁定顺延1日，届时羁押已达31日。顺延是否适用于该案须复核，不能据此延长羁押。

[实施办法第37、46–48条](https://sfj.pds.gov.cn/contents/14247/11441.html)另涉设备和告知、一般向原审法院建议及跨省情形、提请逮捕的具体风险和证据。[刑诉法解释第544、545条](https://www.court.gov.cn/zixun/xiangqing/286491.html)与[两高两部2026-02-21修订的衔接意见第16、17点](https://sf.sz.gov.cn/szjy/xxgk/zywj/content/mpost_13040895.html)用于核对程序。适用该意见时，48小时起于法院收到提请逮捕文书及有关证据材料后。原模块不裁断个案管辖和材料完整性。听取意见及折抵见下节。所核规定未见统一延期次数上限，逐段合限不授权无限使用。以上均未认定立法缺陷。

### 羁押超过三十日，折抵也只算三十日吗？

2026-12-26 核对[主席令第四十号和《中华人民共和国社区矫正法》第46至48条、第63条](https://jyj.beijing.gov.cn/flfg/flfg/202103/t20210304_2299052.html)。固定语料采用2019-12-28通过并公布的文本，自2020-07-01起施行。

模块 `CnLaw.Semantics.Procedural.CommunityCorrections.RevocationReview`，命名空间 `CnLaw.Semantics.CommunityCorrections.RevocationReview`。导入同目录的 `Execution`。按同一事由、同一案件逐项查询 `reviewSteps.expected`。

| 条款与抽取记录 | 核对内容 | 定理 |
| --- | --- | --- |
| 46(1)–(3) i_69–71 | 刑法撤销事由由外部核定。考验期新罪或发现宣判前漏罪由审案法院撤销，书面通知原审法院和执行地机构。只通知一方即有遗漏。其他事由依原分流判断建议义务，实际提出时另查抄送、理由和证据。 | `noticeGap_iff`、`noticeClear_iff` |
| 47(1)–(2) i_72–73 | 与撤销建议同时且有逃跑或社会危险可能，机构可提请逮捕。法院决定逮捕后公安机关应执行。已决定但尚未逮捕不启动羁押计时。 | `orderBeforeArrest` |
| 48(1)–(2) i_74–75 | 收建议书后的裁定与送达沿用 `ruling`。拟撤销时应听取本人申辩及所委托律师的意见。已听本人、未听律师而委托关系待定时，是否遗漏仍待定。最终裁定不倒推此前意向。 | `hearingGap_iff`、`hearingClear_iff` |
| 48(3)–(4) i_76–77 | 撤销后公安机关须及时送交监狱或看守所。执行前被逮捕，羁押逐日折抵。裁定不撤销且已逮捕须立即释放，此分支不输出折抵日数。 | `transferGap_iff`、`transferClear_iff`、`creditDays_iff`、`creditStatus`、`creditDays_none_iff`、`excessiveCustodyCredit`、`releaseExcludesTransfer` |

假设法院收齐文书及证据后第48小时决定逮捕，公安机关执行，法院拟撤销并最终裁定撤销。若同一笔经核定的执行前羁押为31日，第47条第2款的上限检查失败，第48条第3款仍按输入给出31日。这里采用两款分开计算的文义读法。模型不认定争议羁押是否计入，不决定超期救济、剩余刑期或具体送交场所。第47条第2款末句、第48条第3款末句的公安机关字段沿用抽取记录，不据此指定折抵核算机关。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_072 --articles 46 47 48` 并编译上述叶模块。对 `rulingResult := some true`、`arrested := .established` 比较 `creditDays.expected` 的 `some 31`、`some 0` 与 `none`。日数缺失、无适用依据或依据待定均不报数，另查 `triggered r .credit` 区分。仅明确不撤销才传 `some false`，方向未知传 `none`。

已裁定撤销时，折抵依据取决于执行前实际逮捕的状态。即使日数已知，逮捕待核时依据仍待核。明确不予撤销时排除本款折抵。裁定方向未知时，只有确定未被逮捕才排除这一依据。通知、听取、送交也分别区分确认遗漏、确认无遗漏和待核。
