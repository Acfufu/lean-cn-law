## Price Law — When may a fine be omitted and which base applies to continued trading?

Module `CnLaw.Semantics.Economic.Price.FineChoice`, namespace `CnLaw.Semantics.Economic.Price.FineChoice`

[Price Law of the PRC hosted by SAMR](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/jls/art/2023/art_3da9131ab041449d9af2af886ee33766.html), adopted 1997-12-29, effective 1998-05-01. The operator is within scope. Article 47, findings of violation, general mitigation or exemptions and enforcement require separate review. The [existing model](price-law-whole.md) supplies both paragraph sources and projections `art42p1Projection` and `art43p1Projection` for the operator, conditions, consequences and amounts. No new article count.

| Provision | Proposed disposition | Theorems |
|---|---|---|
| Art. 42(1) | A price marking violation requires a correction order and confiscation matching the legally confiscable gain. Zero represents omission of the optional fine. 500000 fen qualifies and 500001 fails. Unknown gain leaves review open unless the order is missing, the cap exceeded or the violation disproved. | `marking_known`, `marking_missing`, `optional_vs_required` |
| Art. 43(1) | Continued business despite a suspension order uses the relevant income. Transfer, concealment or destruction of lawfully registered and preserved property uses the affected value. Either trigger requires a fine. Test the same positive proposal against each closed interval from one to three times its own base. | `assessment_spec`, `band_known`, `band_unknown`, `separate_bases`, `zero_vs_missing` |

With both refusal and concealment established, income of one fen and property worth four fen, three fen passes only the income test and four only the property test. An unknown base leaves positive amounts pending. A known zero excludes every positive amount arithmetically. The original model leaves legal treatment pending. No exemption, substitute base or combined penalty is inferred.

Under [Articles 13 and 16 of the administrative penalty regulations](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/jls/art/2023/art_24015b958b234283ae089ee0ee426c0a.html), overpayments require prior review of refund orders, public notice where needed and confiscation upon refusal or failure to refund by the deadline. The input reflects that review and cannot simply take gross overpayments.
