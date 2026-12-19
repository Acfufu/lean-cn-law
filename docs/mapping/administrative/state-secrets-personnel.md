## 涉密信息系统何时可以启用，涉密人员出境何时不得批准

模块 `CnLaw.Semantics.Administrative.StateSecrets.Personnel`，命名空间 `CnLaw.Semantics.StateSecrets.Personnel`。

[《中华人民共和国保守国家秘密法》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_4870c40a6f8249389684d03786d41639.html)（`cn_04_013`）于 2024-02-27 修订，2024-05-01 施行。所引法律片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/保守国家秘密法` 一致。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列该版，[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。第 30、43、45 条的配套判断限于适用[实施条例](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2024/art_8f6dddff03bf45eb907697833dab7eb9.html)第 32、33、50、52 条的情形，条例依第 74 条自 2024-09-01 施行。

| 条款 | 核验条件与边界 | 证明 |
| --- | --- | --- |
| 30(1) | 按系统存储、处理信息的最高密级核对保护等级及相应防护。任一等级未知时未定。 | `protection_iff`、`unknown_grade` |
| 30(3) | 普通路径下，国家保密行政管理部门设立或授权的机构须已检测评估，设区的市级以上保密行政管理部门须已审查合格。两项均在启用前核对。防护到位也不能用事后审查补足。机构既非主管部门设立也未获其授权、检测评估未完成、启用前未审查合格，任一情形属实即判为否。没有确定的否定事由且证据不足以肯定时，结果待核。公安机关、国家安全机关的系统另循专门规定，适用专门规定或路径不明时未定。 | `ordinary_checks`、`ordinary_checks_negated_iff`、`ordinary_checks_undetermined_iff`、`special_route`、`late_review` |
| 31(1.1–1.3) | 任何组织和个人将涉密系统、设备接入互联网或其他公共信息网络，或在两者之间交换信息，分别查该行为是否缺少符合国家保密规定和标准的有效措施。使用非涉密系统、设备存储或处理国家秘密，任一即触及第 3 项。 | `network_prohibitions`、`independent_storage` |
| 42(2) | 机关、单位委托企业事业单位从事涉密业务，签订保密协议、提出保密要求和采取保密措施缺一不可。 | `entrustment_iff` |
| 43(1) | 按涉密程度核定核心、重要或一般涉密人员，比较实际管理类别。任一类别未知时未定。人员类别不与系统密级换算。 | `classification_iff`、`incomplete_classification` |
| 43(2–3) | 拟任聘者未通过上岗前保密审查即不得任聘，结果未核则禁令判断未定。另查涉密人员是否经过保密教育培训并签订保密承诺书。 | `review_required` |
| 44 | 机关、单位须健全制度，明确权利、岗位责任和要求，经常监督检查履职情况。完成委托手续不能替代检查。 | `oversight_iff`、`delegation_not_oversight` |
| 45 | 组织人事部门和保密工作机构分别提出意见，另查有关部门是否按人事、外事权限批准。有关机关认为出境将危害国家安全或对国家利益造成重大损失，任一即不得批准。即便记录显示已获批，禁令仍可成立。 | `exit_bar_iff`、`procedure_iff`、`recorded_approval_with_bar` |
| 42–45 | 委托关系、岗位身份、拟任聘范围、单位管理关系或出境者身份未确认时，对应的适用判断未定。 | `scope_unknown` |

同一事实缺证或证据冲突时输入未定。主管资格、措施有效性和机关判断由外部核定。仅核对表列条件，不判定整体合规、批准效力或责任。第 37 条对外提供和第 46 条脱密期管理沿用[既有专题](state-secrets-control.md)，不重复登记。第 37 条转引国家有关规定，不能单凭该条推出一律须批准。
