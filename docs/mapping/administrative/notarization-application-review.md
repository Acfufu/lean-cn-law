---

## 不动产遗嘱能否在住所地委托他人申办公证？材料不足和受理后如何处理？

[《中华人民共和国公证法》](https://sfj.beijing.gov.cn/sfj/zwgk/2024zcwj/744120751/fl91/744123068/index.html) · `cn_04_047` · 第二次修正 2017-09-01 · [本版施行日 2018-01-01](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=62924)

模块 `CnLaw.Semantics.Administrative.Notarization.ApplicationReview`，命名空间 `CnLaw.Semantics.Administrative.Notarization.ApplicationReview`

| 条款 | 核验内容 | 定理 |
| --- | --- | --- |
| [25.1–2](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L227) | 四个一般地点任选。涉及不动产时保留所在地，委托、声明、赠与、遗嘱还可选一般地点。涉及不动产与否未明时，只有两种判断一致才沿用。 | `location_alignment` |
| [26](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L234) | 遗嘱、生存、收养关系以外仍须外核其他本人办理事由。该事由待核时，本人自行办理可排除代办问题。 | `open_exception` |
| [25–26](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L243) | 委托作为公证事项和委托他人申办分开判断。地点和代办共用同一遗嘱事实。 | `route_characterization` |
| [25–26](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L253) | 遗嘱人在住所地申办，地点成立。本人办理通过两项检查，委托办理不通过，是否委托待核时结果待核。 | `will_route` |
| [27.1](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L304) | 本款补充权限仅由材料不充分触发。材料不充分也意味着申请人未完整履行本款义务。 | `supplement_boundary` |
| [27.1](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L318) | 如实说明及材料真实、合法、充分四项须同时满足。 | `applicant_characterization` |
| [27.2](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L323) | 仅确认受理后核对告知及存档。尚未受理和受理待核分别保留。 | `notice_stages` |
| [27.2](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L334) | 受理证据和核验结果按受理时点条件配对。即使履行待核，结果仍唯一确定受理证据状态。 | `acceptance_recovery` |
| [27.2](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L342) | 已受理时，申请人与机构的分项核验均与原合并字段计算一致。 | `accepted_alignment` |
| [27.2](../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L357) | 区分尚未受理、受理待核与受理后履行。已受理时，法律意义、可能后果、记录存档任缺一项即未完整履行。 | `accepted_omission` |

例如遗嘱人住所地与房产所在地不同，在住所地申办符合地点要求，遗嘱公证仍须本人办理。若机构实际已经受理，材料不足时可以要求补充，同时仍应告知并记录存档。受理事实另查。实际执业区域及授权手续另查。受理后的不予办理与出证期限参见[既有专题](notarization-issuance.md)。这里不判断应否受理或救济。

五款按北京市司法局文本及固定语料核对。[司法部转载](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml)第27条第一款首句在“申请公证”与“事项”之间少一“的”。旧模块 Practice 和 NotaryProcedureAndLiability 以施行日定位，定理比较相应计算结果。

在仓库根目录复现

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_047 --articles 25 26 27
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.Notarization.ApplicationReview
```
