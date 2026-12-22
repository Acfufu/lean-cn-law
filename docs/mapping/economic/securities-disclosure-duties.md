## 证券信息何时须披露，异议由谁公开

模块 `CnLaw.Semantics.Economic.FinancialRegulation.DisclosureDuties`，命名空间 `CnLaw.Semantics.Securities.DisclosureDuties`。

[《中华人民共和国证券法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)（cn_03_013）于 2019-12-28 修订公布，2020-03-01 施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=1&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效。2026-12-19 核对，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。检索未见 2026-08-28 后通过的新修订。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 78.3 | 证券同时在境内境外公开发行、交易，义务人在境外披露该信息，触发境内同步披露。身份未确认时待核。 | `securities_domestic_trigger`、`securities_unverified_obligor` |
| 82.4 | 董事、监事、高级管理人员任一职务与证券发行文件、定期报告任一类别相配即在范围内。无法保证内容真实、准确、完整或有异议，均须在书面确认意见中发表意见并说明理由。 | `securities_opinion_scope`、`securities_explain_either` |
| 82.4 | 上述意见已提出，发行人应披露。发行人不予披露时可直接申请披露。未确认适用范围，三项均待核。明确未提出却称发行人拒绝披露该意见，后两项待核，仍单判说明义务。 | `securities_opinion_conflict`、`securities_opinion_outside`、`securities_direct_application`、`securities_opinion_evidence` |
| 83.1 | 向所有投资者同时披露与禁止提前泄露分别核查。对每项，法律或行政法规有适用的特别规定即排除该项一般规则，不据此许可泄露。 | `securities_access_exceptions` |
| 83.2 | 任何单位或个人提前获知依法须披露的信息，在依法披露前须保密。已依法披露即结束本款保密期间。 | `securities_secrecy_window` |
| 84.1 | 先核信息无需依法披露且与投资者价值判断和投资决策有关，再核不与依法披露的信息冲突、不误导投资者。即使两项限制均满足，须披露信息仍不能转为自愿披露，提前获知者仍受第83条第2款约束。 | `securities_voluntary_limits`、`securities_required_before_release` |
| 86.1 | 交易场所网站与合格媒体须同时满足渠道要求。另核发布时公司住所、交易场所两处均置备供公众查阅。两处置备齐全仍不能补足网站缺失。 | `securities_publication_pair`、`securities_missing_site` |
| 87.2 | 证券交易场所组织该证券交易且所查行为属于相应义务人的披露行为，即须监督并督促依法及时、准确披露，无须先证明违规。 | `securities_venue_scope` |

按同一证券、信息和时点核定。事实分为成立、否定和待核。相互冲突的证据按待核输入。合取中明确否定一项即可否定，析取中明确成立一项即可成立。主体或适用范围未获确认时，个案判断待核。否定仅限所查要件。

第82条将已有意见可供披露作为程序事实，不要求报告人先证明理由充分。发行人是否已拒绝须另核，暂未见披露不能自动认定拒绝。第86条逐处核对与实际发布同步的置备，发布时点无法确定时相应事实待核。媒体资格及特别规定的适用由外部核实。只核表列规则，不判断赔偿、处罚、申请结果或整章合规。尚待独立原文对照和法学复核，未提出立法缺陷。
