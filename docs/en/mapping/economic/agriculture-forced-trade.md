---

## Agriculture Law — Can a farmer demand that forced sales through a designated channel stop before harm is verified?

Module `CnLaw.Semantics.Economic.Agriculture.ForcedTrade`, namespace `CnLaw.Semantics.Economic.Agriculture.ForcedTrade`.

[Articles 72 and 90 of the Agriculture Law of the PRC](https://nyt.hubei.gov.cn/bmdt/ztzl/wqzt/qwpf/201910/t20191029_118244.shtml) use the [28 December 2012 amendment](https://jjjcz.mee.gov.cn/djfg/gjflfg/fl/201212/t20121201_444469.html), effective 1 January 2013. [Article 115 of the 28 August 2026 revision](https://fgs.moa.gov.cn/flfg/202608/t20260831_6487167.htm) sets 1 January 2027 as the new effective date. Select the applicable edition externally. Conduct spanning editions is outside this model.

During agricultural industrialization a village committee compels a farmer to sell produce through a designated channel. Interference with project choice is unresolved. Infringement of another protected interest by the same conduct is established. Cessation and restoration follow even while causally linked harm remains open. General damages remain open too. With voluntary sales and all other interference and statutory breaches excluded, designation alone fails to trigger that route.

| Source and projection | Test and result | Theorems |
|---|---|---|
| Art. 72 ¶1 i_143, art72Projection | Government at any level, rural collective economic organization or village committee acting in a covered process such as restructuring, industrialization or transfer of contracted land management rights. For a covered farmer, test land infringement, project interference, forced purchase of specified inputs and forced sale through a designated channel separately. | `art72_all_branches`, `art72_channel_independence` |
| Art. 90 ¶1 i_173, art90p1Projection | Any such breach or another breach of this Law plus infringement of farmer or agricultural operator organization rights. Land infringement supplies the rights element. Cessation and restoration apply together. Damages additionally require resulting loss or harm. | `art90_general_routes`, `art90_land_suffices`, `art90_channel_relief` |
| Art. 90 ¶2 i_174, art90p2Projection | Separately establish personal infringement by a state functionary using official position or acting under another guise. Compensation basis and discipline by the employing unit or superior authority run together. | `art90_worker_routes` |

Article 72 tests the actor and process for all four prohibitions. The extracted statement retains the process but omits the three prohibitory markers. The decoder checks the process and restores each marker from the prohibition type. Article 90 checks the conditions separately and restores the mandatory wording for both paragraphs. The actor in the first record is an extraction summary. The second record specifically requires a state functionary.

If coercion and designation are established but infringement is unresolved, cessation and restoration remain unresolved. With infringement established and resulting harm ruled out, both duties still apply and general damages do not. These results address statutory duties only. They leave procedural remedies open.

FarmerBurdens supplies Article 98 coverage including qualifying contract workers on state farms. Organizations as victims enter only Article 90 here. Paragraph 2 is read independently. Its compensation basis establishes neither a payable sum nor double recovery. Attribution, open-ended process coverage, rights, causation, valuation and disciplinary choice require external assessment. Unknowns persist unless a decisive negative defeats a conjunction or a positive settles a disjunction.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_015 --articles 72 90` and `lake env lean CnLaw/Semantics/Economic/Agriculture/ForcedTrade.lean` from the repository root. In `CnLaw.Semantics.Economic.Agriculture.ForcedTrade`, pass `channelCase .established .undetermined .established .undetermined` to `assess`. Queries `.sale`, `.cessation` and `.restoration` yield `.established`, while `.damages` yields `.undetermined`.
