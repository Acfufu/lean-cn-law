---

## 禁止出境的文物质押给境外组织适用哪档罚款，何时另涉无证经营？

模块 `CnLaw.Semantics.Administrative.CulturalRelics.TradeLiability`，命名空间 `CnLaw.Semantics.CulturalRelics.TradeLiability`。

[文化和旅游部公布的《中华人民共和国文物保护法》](https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202503/t20250311_958788.html)（`cn_04_004`）于2024年11月8日第二次修订，依第101条自2025年3月1日起施行。2026年12月26日核对第69至72、88、89条，正文与固定镜像 `lexifina/china-law@8cfb75cf` 一致。

假设已核实标的属于国家禁止出境的文物，质权人为境外组织，没有另行发生禁售文物买卖。即使文物没有实际出境，第69条第3款列举的质押仍进入第88条。把相对方改为境内组织，这一路径即排除。相对方待核时保留待定。

模型按第88条第2款对两类列名主体优先适用的口径计算。若违法经营额核定为1万元，一般主体罚款为2万至10万元，文物销售单位、文物拍卖企业为5万至25万元。身份待定时保留两档。严重情节须另查，第二款的吊证由原发证机关实施。未发生商业经营，不能仅凭质押适用第89条。已查明经营，但是否未经许可擅自经营仍待核时，第89条的处罚依据也待核。

| 条款 | 逐款核对内容 | 对应定理 |
|---|---|---|
| 第69条第1至3款 | 鼓励文物收藏单位以外的公民、组织将所藏文物向文物收藏单位捐赠或出借供展览和研究。受赠单位还须尊重并遵从捐赠人意愿，妥善收藏、保管和展示。境外转让、出租、抵押、质押与禁售文物买卖分开核定。 | `donation_defect_iff`、`collection_outcomes`、`restricted_iff`、`restricted_negated_iff` |
| 第70、71条各第1、2款 | 按省级文物行政部门颁发的销售、拍卖许可分别查验。依法设立的拍卖企业经营文物拍卖时，才进入第71条第1款的许可核查。两类主体的跨业经营和交叉设立分别受禁。 | `sales_licence_iff`、`auction_licence_iff`、`separation_iff` |
| 第72条第1至4款 | 文物行政部门工作人员、收藏单位及其工作人员举办或参与举办，外商投资设立，两类主体以外的单位或个人商业经营，分别核查。 | `formation_iff`、`formation_negated_iff`、`outside_iff`、`business_outcomes` |
| 第88条第1、2款 | 两款均由县级以上政府文物行政部门没收违法所得和非法经营的文物并处罚款。一般档明示责改，专档优先，第二款未重述责改，是否承接另核。 | `ordinary_band`、`dealer_band`、`pending_identity`、`revocation_iff` |
| 第89条 | 未经许可擅自经营另查，由同级文物行政部门责令改正，给予警告或者通报批评，没收违法所得和非法经营的文物并处罚款。仅设立不足以推出经营。 | `formation_without_operation`、`unlicensed_iff`、`unlicensed_band`、`permission_pending` |
| 第88、89条 | 第88条两档互斥。分别核对没收、明示责改、警告或者通报批评、吊证。第89条另查是否未经许可擅自从事文物商业经营活动。 | `exclusive_tracks`、`enforcement_outcomes` |
| 第88、89条 | 经营额未知时不生成区间。金额已知时，适用依据待核则保留条件区间，依据已排除则无区间。 | `unknown_turnover`、`fine_outcomes` |
| 第88、89条 | 依据待核且拟罚金额在区间内，结论仍待核，越界则排除。另查第88条第2款三万元起的两端及各向外一分。 | `admissible_iff`、`band_outcome`、`dealer_limits` |

一般档不足5000元或没有经营额时为1万至5万元，专档与第89条不足3万元或没有经营额时为5万至25万元。达到各自门槛即按经营额2至10倍，含两端。恰好5000元时一般档端点不变，计罚依据已切换。29999.99元到30000元时，专档变为6万至30万元。计算使用分，零表示核定为零或无经营额，未知金额不生成区间。

第68条禁售范围、第77条出境规则及其例外与涉案文物的禁出境认定、资质、未经许可擅自经营及严重性须外部查明。按同一事项输入一致事实，有争议的要件留待核实。各款分别比较，不合计罚款，不判断第90条能否处罚单纯设立，也不裁定纠正措施的承接、个人责任、救济或最终裁量。

从仓库根目录复现原文预检，模块末尾可复核质押、借展、设立及门槛两侧算例。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_004 --articles 69 70 71 72 88 89 --file CnLaw/Semantics/Administrative/CulturalRelics/TradeLiability.lean
lake env lean CnLaw/Semantics/Administrative/CulturalRelics/TradeLiability.lean
```
