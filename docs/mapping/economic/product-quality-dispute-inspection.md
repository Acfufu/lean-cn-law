## 产品质量纠纷能否直接起诉，谁能委托检验？

模块 `CnLaw.Semantics.Economic.ProductQuality.DisputeInspection`，命名空间 `CnLaw.Semantics.Economic.ProductQuality.DisputeInspection`。

[《中华人民共和国产品质量法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_cc0398e33f8d4e4fb591940fde346cea.html)（cn_05_013）第74条规定自1993-09-01施行。采用[第三次修正决定](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/7106187/index.html)公布施行的2018-12-29版。2026-12-26对照固定语料。三条各一款。

例如，买卖双方因质量问题协商不成，已有适用于该争议的有效仲裁协议。检验机构条件和能力具备，已由省级市场监管部门授权的部门考核合格，无特别规定。就相关质量问题，可沿仲裁途径申请仲裁并由处理争议的仲裁机构决定是否委托。若协议无效，直接起诉途径成立。若仅知协议已订，效力待核，两条途径都待核。

| 条文 | 规则及投影 | 定理 |
| --- | --- | --- |
| 第47条 | 当事人可协商或调解。不愿或未能以此解决，且各方达成有效协议，可申请仲裁。按分号后的独立条件理解，未订或无效可直接起诉，无须先证明协商调解失败。第69号抽取记录的三个条件分别对应三个分句，仲裁事项中的协议按原文限定为各方协议。 | `voluntary_options`、`arbitration_tests`、`suit_tests`、`exclusive_forums`、`no_agreement_no_wait` |
| 第19条 | 第31号记录第一句要求条件和能力齐备，承接前通过省级以上人民政府市场监督管理部门或其授权部门考核。第二句的机构是适用对象。法律、行政法规另有规定时改用依其审查的结果，适用性未核暂缓判断。 | `ordinary_tests`、`special_priority` |
| 第48条 | 第70号记录核仲裁机构或人民法院委托第19条机构检验有关产品质量的权限。不能从当事人申请推定已受理或必然委托。整条路径假定相应机构将依法处理，再合并入口、事项及资格。 | `commission_tests`、`path_tests`、`delegate_and_agreement` |

仅判断本法所列路径。协议对本争议的效力、特别规定及其审查结果由外部认定，不判断管辖、实际立案、检验结论或赔偿。一般合取有一项明确不成立即可排除，析取有一项成立即可满足，其余证据不足时待核。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_013 --articles 19 47 48` 核对四条记录，再用 `lake env lean CnLaw/Semantics/Economic/ProductQuality/DisputeInspection.lean` 复查上述定理。
