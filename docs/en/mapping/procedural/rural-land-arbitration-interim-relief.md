## Rural land arbitration — where do preservation requests go and how can a preliminary order be enforced?

Module `CnLaw.Semantics.Procedural.RuralLandArbitration.InterimRelief` · namespace `CnLaw.Semantics.RuralLandArbitration.InterimRelief`

The [Law of the PRC on Mediation and Arbitration of Rural Land Contracting Disputes](https://www.gc.gov.cn/columns/4f61a1e9-ab0a-4d20-953b-376b1839442f/202404/24/8152307c-6088-4103-9430-b82b8a0082a2.html) (cn_09_008) was adopted on 27 June 2009 and took effect on 1 January 2010. The [catalogue of laws in force on 28 August 2026](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists the 2009 enactment. The pinned articles directory is identified by `corpus/national/cn_09_008/source.json`.

Suppose the respondent’s property is in A and evidence at risk of loss is in B. The basic people's court in A qualifies for property preservation. If its district excludes the evidence site, it fails the evidence test even if the respondent’s domicile is unknown. Moving the evidence site to A would allow both requests to go to that court. Once a party applies, the committee must forward the request. Choosing an unsuitable court leaves this duty outstanding.

If both requests have been filed, the same basic court qualifies exactly when it covers the evidence site and at least one of the respondent’s domicile and the property site. This test does not determine the court for enforcement of a preliminary order.

If a party fails to comply with an existing preliminary order, the other party may apply to court for enforcement. If that party applies but the adequacy of security is unresolved, the duty to provide security is clear and compliance remains unresolved. If security is definitely missing while filing is uncertain, the combined requirements cannot all be met, even though the duty itself is still uncertain.

| Provision | Test and limits | Theorems |
| --- | --- | --- |
| Art. 26(1)–(2) | A party may apply if the other party’s conduct or another cause could make the award impossible or difficult to enforce. The basic court must cover the respondent’s domicile or the property site. | `property_risk_cases`, `property_court_cases` |
| Art. 26(3) | For an erroneous request the applicant compensates the respondent for loss caused by property preservation. One attributable fen remains one even with 200 unrelated fen. An unknown amount differs from a confirmed zero. | `error_loss_cases` |
| Art. 41, both sentences | Possible loss or later difficulty obtaining evidence suffices to apply. Forward to the basic court at the evidence site. Both venue tests can hold together under Arts. 26 and 41. | `evidence_risk_cases`, `evidence_court_cases`, `shared_court_iff` |
| Art. 42(1) | Clear rights and obligations plus a party request allow the tribunal to maintain the status quo, restore agricultural production or stop excavation or occupation of land by preliminary order. Assess other conduct separately. | `interim_cases` |
| Art. 42(2) | If one party fails to comply with an existing order, the other may apply to court for enforcement and must give appropriate security upon applying. A separate test checks entitlement, filing and security together. | `enforcement_cases`, `security_cases`, `secured_application_cases` |

Facts may be established, negated or unresolved. One established alternative suffices. One negated necessary condition defeats the combined test. Otherwise insufficient evidence stays unresolved. Authority does not establish issuance. Causation and adequacy of security are external assessments. These articles alone do not model judicial acceptance, grant of relief or actual execution.

With dependencies built, reproduce source inspection and proof compilation below. Art. 41 uses two sentence projections. Art. 42(2) separates the right to apply from the security duty at the proviso. NormVerify separately checks whole-article coverage.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_09_008 --articles 26 41 42
lake env lean CnLaw/Semantics/Procedural/RuralLandArbitration/InterimRelief.lean
```
