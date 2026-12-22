## 第三人过错导致生态环境侵权，通知参加诉讼会改变请求范围吗？

模块 `CnLaw.Semantics.CivilCommercial.Tort.EnvironmentalThirdPartyProceedings`，命名空间 `CnLaw.Semantics.Tort.EnvironmentalThirdPartyProceedings`。

[最高人民法院关于审理生态环境侵权责任纠纷案件适用法律若干问题的解释](https://www.court.gov.cn/fabu/xiangqing/508041.html)第17条第2款及第18、19条。原解释自2023年9月1日起施行，采用法释〔2026〕16号修改文本，语料版本2026年7月27日，修改自8月15日起施行。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 17(2) | 仅凭第三人过错致损这一理由，侵权人的免责或减责抗辩不获支持。 | `defence_iff` |
| 18(1)–(2) | 同时起诉两者，侵权人对全部损害负责。其无过错时第三人也对全部损害负责，其有过错时第三人按过错担责。侵权人过错未明时仅保留共同结论。 | `damages_iff`、`pending_fault` |
| 第18条追偿 | 两种追偿均须侵权人已承担责任，第二款限第三人应承担的份额。两款的追偿事由不能同时成立。 | `recourse_iff`、`separate_recourse` |
| 19(1) | 起诉第三人时须释明是否同时起诉侵权人，确认不起诉侵权人后须通知其参加诉讼。 | `participation_iff` |
| 19(2) | 只向第三人请求担责而侵权人也有过错，第三人按过错担责。即使有参加诉讼的通知，也不能据此视为同时起诉。 | `only_third_iff`、`notice_without_joint_suit` |
| 法源定位 | 逐款对应抗辩、责任范围及程序。 | `provision_locations` |

案件时间效力、第三人过错及因果另核。不将全损责任相加，不确定过错份额或实付额。通知参加的程序细节另核。
