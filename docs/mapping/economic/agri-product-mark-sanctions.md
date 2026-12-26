## 只销售冒用质量标志的农产品，货值正好五千元时能罚五千元吗？

模块 `CnLaw.Semantics.Economic.AgriProductQuality.MarkSanctions`，命名空间 `CnLaw.Semantics.Economic.AgriProductQuality.MarkSanctions`。

[《中华人民共和国农产品质量安全法》第42、74、81条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html)（`cn_05_038`，2022-09-02 修订，2023-01-01 施行）。

不能按第74条这样罚。假设已确认是农产品生产经营者，符合申请使用质量标志的标准，本人未冒用，却销售了冒用标志的产品。货值 4,999.99 元时，五千元在区间内。增加一分后，下限升到五万元，上限十万元。两个区间只有五万元这个共同点。若货值再多一分，五万元也低于下限。

| 条款与投影 | 核验问题 | 定理 |
| --- | --- | --- |
| 42 第1款两句 `applicationProjection`、`misuseProjection` | 沿用 `OriginLabeling.qualityMark`。达标可以申请，授权与否另查。禁令没有第74条的主体限制。抽取主体“任何单位或个人”是概括，原句只写禁止冒用。 | `eligible_seller`、`general_ban_survives` |
| 42 第2款 `protectionProjection` | 地理标志身份只识别国家加强保护管理的对象，不能单独触发第74条。 | `assessment_exact` |
| 74 全条 `sanctionProjection` | 生产经营者本人冒用，或销售且产品冒用标志。县级以上地方人民政府农业农村主管部门按职责责令改正、没收违法所得并处罚款。 | `trigger_iff`、`exclusion_iff`、`distinct_evidence` |
| 74 货值与罚款 | 全用分。低档 500000 至 5000000 分，满 500000 分按货值十至二十倍，两端均含。金额越界可以排除提案，不能据此排除违法。 | `bands_exact`、`fine_iff`、`known_value_status`、`common_fine_iff`、`seller_threshold` |
| 74 货值待查 | 已排除责任或拟罚不足五千元，提案不成立。否则待查。责任已明时，每个待定提案都有能接受和能排除它的两种货值补证。 | `missing_value`、`below_floor`、`pending_completions` |

复现时在模块命名空间内核对 `seller_threshold`，或将 `checkFine.expected ⟨.established, .established, .negated, .established, .established, .negated⟩ (some 500000) 500000` 求值，结果为 `.negated`。把货值改为 `none` 得 `.undetermined`。运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_038 --articles 42 74` 可逐款对照。

主体、标准、冒用、销售、地理标志身份和货值依外部证据。未定包括证据不足或冲突。未确认生产经营者时沿用原模型的申请判断待定。只核本条组合及拟罚范围，不估算违法所得，不判断主观过错、其他法的减免、管辖争议或具体裁量点。第53条检查措施不在本次核验内。
