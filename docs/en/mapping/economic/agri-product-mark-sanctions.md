## Can a seller face a CNY 5,000 fine when the goods bearing a misused quality mark are worth exactly CNY 5,000?

Module `CnLaw.Semantics.Economic.AgriProductQuality.MarkSanctions`, namespace `CnLaw.Semantics.Economic.AgriProductQuality.MarkSanctions`.

[PRC Law on Agricultural Product Quality and Safety, Articles 42, 74 and 81](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html) (`cn_05_038`, revised 2022-09-02, effective 2023-01-01).

Article 74 excludes that proposal. Take a confirmed operator eligible to apply for a mark who sold goods bearing a misused mark without personally misusing it. At CNY 4,999.99 the proposed fine fits. One fen more raises the minimum to CNY 50,000 and the maximum to CNY 100,000. Only CNY 50,000 fits both bands. Another fen puts even that sum below the minimum.

| Provision and projection | Question | Proofs |
| --- | --- | --- |
| 42(1) `applicationProjection`, `misuseProjection` | Reuse `OriginLabeling.qualityMark`. Eligibility to apply leaves authorization open. The extraction supplies a general actor for the unqualified ban. Article 74 separately requires operator status. | `eligible_seller`, `general_ban_survives` |
| 42(2) `protectionProjection` | Geographical indication status identifies the products subject to stronger state protection and management. It cannot trigger the penalty alone. | `assessment_exact` |
| 74 `sanctionProjection` | Personal misuse or sale of goods bearing a misused mark triggers correction, confiscation of illegal proceeds and a fine by the competent local agriculture and rural affairs authority at county level or above. | `trigger_iff`, `exclusion_iff`, `distinct_evidence` |
| 74 amounts | In fen, the closed range is 500000 to 5000000 below 500000 and ten to twenty times value from that threshold. Rejecting a proposal leaves the underlying breach open. | `bands_exact`, `fine_iff`, `known_value_status`, `common_fine_iff`, `seller_threshold` |
| 74 missing value | An excluded trigger or a fine below CNY 5,000 rules out the proposal. Otherwise it remains pending. With a confirmed trigger each pending proposal admits both accepting and rejecting valuations. | `missing_value`, `below_floor`, `pending_completions` |

Replay `seller_threshold` in the module namespace. Evaluating `checkFine.expected ⟨.established, .established, .negated, .established, .established, .negated⟩ (some 500000) 500000` gives `.negated`. Substituting `none` for the value gives `.undetermined`. Inspect the records with `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_038 --articles 42 74`.

External evidence supplies operator status, quality, misuse, sale, geographical indication and value. Missing or conflicting facts remain open. The existing application check stays pending unless operator status is confirmed. The model leaves proceeds, fault, relief under other laws, jurisdictional disputes, the exact fine and Article 53 inspection measures outside its scope.
