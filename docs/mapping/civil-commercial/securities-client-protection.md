## 证券开户、交收与证券服务中的客户保护

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesSettlement.ClientProtection`，命名空间 `CnLaw.Semantics.SecuritiesSettlement.ClientProtection`。

[《中华人民共和国证券法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)（cn_03_013）于2019-12-28修订公布，2020-03-01施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=1&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效。2026-12-19核对市场监管总局刊载文本，所引分句与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。检索全国人大网和政府网站，未检出2026-08-28后通过的本法修废决定。[2026-11-06修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

每次核对同一笔业务。主体或适用场景未获确认（包括明确不符）时，对该人的判断待核。其余事实分成立、否定、待核。必要条件已否定或备选条件已有一项成立时，其他未知事实不影响该项结论。下列各行只覆盖所述判断。

| 条款 | 哪些事实会改变结果 | 公开定理 |
| --- | --- | --- |
| 第157条第1款首句 | 投资者委托证券公司交易即须通过证券公司向登记结算机构申请开户。已如此申请时，义务曾触发，申请环节无缺漏。未判断实际开户。 | `sec_account_route` |
| 第158条第2款 | 登记结算机构提供净额结算时，须要求结算参与人按货银对付原则足额交付证券和资金，并提供交收担保。即使担保要求待核，已知未要求足额交付资金就足以认定要求不全。实际履行另查。 | `sec_delivery_content`、`sec_net_duty` |
| 第159条 | 登记结算机构按业务规则收取的结算资金或证券须存入专门清算交收账户，禁止强制执行。拟议用途须按业务规则、交易已成交且用于该交易清算交收。未成交则用途越界，执行禁令仍在。 | `sec_use_limits`、`sec_asset_protection` |
| 第160条第2款 | 逐项区分业务。证券投资咨询须经国务院证券监督管理机构核准，未经核准不得提供相关服务。其他证券服务须向该机构和国务院有关主管部门备案，少报一方即有缺漏。 | `sec_advice_entry`、`sec_filing_gap` |
| 第161条第1款第2项及第2款 | 咨询机构及其从业人员从事证券服务时，与委托人约定分享证券投资收益或分担损失，任一即触及禁令。由此给投资者造成损失才沿该项赔偿。其他项另查。 | `sec_sharing_terms`、`sec_sharing_liability`、`sec_sharing_no_damage` |
| 第163条第1款第二句 | 证券服务机构制作、出具的文件有虚假记载、误导性陈述或重大遗漏，致他人损失时，与委托人承担连带赔偿责任。能证明无过错则排除该责任，举证结果待核则责任待核。 | `sec_document_defects`、`sec_document_joint`、`sec_no_fault_proof` |

主体、业务、收取是否合规、文件是否属于第163条首句、遗漏的重大性、因果关系和举证结果均由外部核定。单一资产同时认作资金与证券，或已否定所查行为或瑕疵却又肯定其致损，相关综合判断均待核。这是处理证据矛盾的约定。第163条的例外不移用于第161条。未计算赔偿金额，未判断其他请求权或认定法律缺陷。
