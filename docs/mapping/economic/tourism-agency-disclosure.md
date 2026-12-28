## 网络经营旅行社业务与网站发布旅游经营信息

模块 `CnLaw.Semantics.Economic.Tourism.AgencyDisclosure`，命名空间 `CnLaw.Semantics.Tourism.AgencyDisclosure`。

[《中华人民共和国旅游法》](https://lyfw.mct.gov.cn/site/special/details?id=1599)（`cn_05_045`）采用 [2018-10-26 第二次修正并施行的版本](https://www.guide.gov.cn/zwgk/fdzdgknr/flfg/gjfg/content_595519)。2026-12-19 核对，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/旅游法` 一致。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)不涉及本法。检索 2026-08-28 以后公开资料，未发现通过的新版本。

本模块仅核第48条；主干既有旅行社信息、合同与告知模型见[旅行社信息](tourism-travel-information.md)等对应映射。

| 条款 | 要核实的事实与结果 | 证明 |
| --- | --- | --- |
| 48(1) | 网络经营旅行社业务时分别查许可和主页标明。即使有许可，主页未标或位置不显著仍有遗漏。经营待核时，许可与展示各自满足才排除相应欠缺，否则该项待核。 | `online_display_defect`, `online_business_pending` |
| 48(2) | 网站发布旅游经营信息即须保证真实、准确。仅发布而未经营旅行社业务，信息不准确仍可认定本款要求未满足。 | `website_accuracy_check`, `publishing_without_online_sales` |
| 48 | 主体不符、适用范围不明或材料冲突时，两项判断返回待核。 | `disclosure_scope_pending` |

**如何读结果**

第48条第1款分别输出两项欠缺，无证也要核对主页标明情况。先看义务是否触发，再看是否已触发而未履行。否定后一项可能仅因义务未触发。首个输入由核验者确认主体、范围和证据一致性，冲突时传待核。第48条第2款只核所发布信息，不判断许可。上述反例针对误读，不据此认定法律缺陷。
