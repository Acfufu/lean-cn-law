## Does flying the flag at half-mast also permit draping it over the deceased?

The [National Flag Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_5e1206b52a484dfdba6ea8b76d75a7f0.html) (national catalogue `cn_02_018`) was amended for the second time on 2020-10-17. [Presidential Order No. 59](https://www.court.gov.cn/xinshidai/xiangqing/263741.html) gives 2021-01-01 as the effective date of the amendment. The excerpts match the pinned mirror `lexifina/china-law@8cfb75cf/法律/国旗法`. The national committee of the political consultative conference starts on a separate line in Article 5 item 2. The catalogue skeleton assigns items 3 and 4 to `2.3` and `2.4`. The [model](../../../../CnLaw/Semantics/Constitutional/NationalFlag/Display.lean) uses these skeleton keys, which identify items 3 and 4 in the continuous official list.

After death, an outstanding contribution to world peace alone allows referral for a half-mast decision. Draping requires a separate qualifying ground. A negative result concerns only the condition tested. Enter unresolved or contradictory evidence as unknown. The [registered theorems](../../../../data/semantic_coverage/national-flag-display.json) use the namespace `CnLaw.Semantics.NationalFlag.Display`.
Module `CnLaw.Semantics.Constitutional.NationalFlag.Display`, namespace `CnLaw.Semantics.NationalFlag.Display`.

| Article | Test and boundary | Proof |
| --- | --- | --- |
| 5 items 1–4 | Listed sites and institutional locations have a daily duty. Airports, ports, railway stations and other border crossings require entry or exit status. Border and coastal posts qualify independently. | `daily_grounds`, `airport_or_post` |
| 15(1) | After death, check offices and outstanding contributions separately. Both groups may apply. | `mourning_grounds` |
| 15(2) | A national memorial ceremony suffices independently. For severe natural disasters, public health emergencies and other misfortunes, check whether the event caused exceptionally heavy casualties. This tests grounds for discretionary display only. | `memorial_or_casualties` |
| 15(3)–(4) | For paragraph 1 items 3–4 or paragraph 2, a relevant State Council department or a provincial, autonomous region or directly administered municipal government reports first. The State Council decides. A state-established funeral body or the State Council sets the date and place. Scheduling cannot replace approval. | `approval_iff`, `schedule_without_approval` |
| 16(1) | During a mourning ceremony the flag may cover the deceased’s body, coffin or urn if the person falls under Article 15 paragraph 1 items 1–3, is a martyr or otherwise qualifies under state rules. Item 4 alone is insufficient. | `covering_iff`, `fourth_item` |
| 17(3) | When flown alongside other flags, a central, higher or prominent position suffices. Without confirmed simultaneous display, the assessment remains open. | `placement_iff` |
| 18(2) | Reach the top before lowering to half-mast and again before final descent. The gap from the flag’s top to the pole’s top must equal 1/3 of the pole length. For length 9, only 3 among gaps 2, 3 and 4 qualifies. | `sequence_iff`, `third_neighbors` |
| 18(2) | Missing integer readings in a common unit, zero length or an excessive gap leave the ratio open. A gap equal to the positive length fails. A known missed ascent defeats the full sequence even without readings. | `invalid_measurement`, `missing_measurement` |
| 19(1) | Damage, soiling, fading or failure to meet specifications bars display or use. Inverted hanging, inverted insertion and other disrespectful methods independently trigger the ban. | `flag_ban_iff` |
| 20 | The flag and its design are covered. Trademarks, patented designs and commercial advertising each trigger the ban. Check private funerals and other inappropriate circumstances separately. | `use_ban_iff` |
| 20 / 16(1) | Assume ceremonial draping alone and no other inappropriate circumstance. If Article 16 conditions hold and the event also qualifies as a private funeral, both findings stand and the combined assessment remains open. | `funeral_overlap` |
| 23 | Check public setting, intent, insult to the national flag and the means used, including unlisted means. Minor cases go to the detention branch, others to criminal review. No routing without confirmed common conditions and a severity finding. Fading alone does not establish intent. | `common_iff`, `route_split`, `faded_without_intent` |
| 23 | For minor cases check only the ceiling for detention proposed by public security organs. The inclusive 15-day cap admits 14 and 15 days and excludes 16. A different authority, missing days or 0 days leaves the check open. Positive duration is an input convention. | `detention_iff`, `detention_missing`, `detention_edges` |
| 15(4) | Either the funeral body or the State Council can decide dates and venues. | `schedule_status` |
| 17(3) | Check central, higher or prominent placement only when simultaneous display is confirmed. | `placement_status` |
| 16, 20 | Conflicting permission and prohibition stay pending. Otherwise covering requires permission without a ban. | `funeralCheck_status` |

For Article 5(2), the model uses the registered identifier of the CPC Central Committee solely to identify the name. The CPC Central Commission for Discipline Inspection has no separate registry entry. The model retains the quoted name and checks its location independently without assigning an organization identifier.

Article 5 applies every day. Article 6 paragraph 1 separately lists institutions such as local people’s governments for working days. Even as a State Council department, the Ministry of Foreign Affairs has an independent daily basis under Article 5. The [school topic](national-flag.md) covers school duties under Article 6, festivals under Article 7, weather under Article 13 and school ceremonies under Article 14. This topic does not register those 4 articles or assess prescribed times of day, geographical reach of half-mast decisions, diplomatic protocol, recovery of flags or actual sanctions.

**Facts and scope for review**. The report and decision must concern the same matter. If different bodies set the date and place separately, leave the joint finding open. A private funeral that also qualifies as a mourning ceremony is a hypothetical test. Verify the nature of the event and any special rules. For example, Article 4 of the [Measures for the Burial of Martyrs](https://www.mva.gov.cn/gongkai/zfxxgkpt/zhengce/guizhang/202212/P020221222719677076346.pdf) (revised 2022-11-30, effective 2023-02-01) requires the national flag on a martyr’s urn or coffin and separately regulates Party and military flags. The model does not compute those rules. The example establishes no statutory conflict or drafting defect.

## Do two flags suffice at a diplomatic event with a half-mast display?

Assume the diplomatic setting and the half-mast arrangement have been verified and the Chinese flag is flying. Let 7 denote China. If the complete simultaneous register shows just one more flag with code 7, Article 17(4) does not apply. Changing that code to another country, 8, reaches the threshold. An unidentified flag or an incomplete register leaves the threshold open unless a second country is already known. The caller must use consistent country identifiers.

| Provision and projection | What the evidence shows | Proof |
| --- | --- | --- |
| 17(1)–(3) · art17p1NormProjection / art17p2NormProjection / art17p3NormProjection | Check visibility, procession order and placement separately. A different flag need not represent another country. | — |
| 17(4) · art17p4NormProjection | Count distinct countries. Below the threshold, leave this paragraph unevaluated. | `secondCountry_iff`, `secondCountry_pending`, `secondCountry_negated` |
| 18(1) · art18p1Rec0Projection / art18p1Rec1Projection / art18p1Rec2Projection | Separately check slow movement on an upright pole, raising to the top and avoiding ground contact during lowering. | — |
| 18(2) · art18p2NormProjection | Check the first arrival at the top, descent to the resting position, return to the top and final lowering in strict order. Confirmation also requires a positive pole length and a gap of exactly one third of that length. | `loggedSequence_iff`, `loggedSequence_complete` |
| 18(2) · art18p2NormProjection | A reversed adjacent pair or a valid measurement off the required ratio rules out compliance with the procedure. A return before the resting point suffices even if the gap is unknown. Missing or tied timestamps alone leave the order open. | `loggedSequence_negated`, `prematureReturn` |
| 17(4) and 18(2) | Joint confirmation requires two or more countries, conformity with Ministry of Foreign Affairs rules or international practice, and a confirmed procedure. A failed procedure independently defeats confirmation. Both diplomatic routes failing counts against the result only once the threshold is met. Otherwise unresolved evidence stays open. | `diplomaticHalfStaff_iff`, `diplomaticHalfStaff_negated` |
| 17(4) and 18(2) | Joint confirmation requires all four timestamps and both measurements. The return to the top must be recorded later than the first arrival. | `diplomaticHalfStaff_records`, `diplomaticHalfStaff_twoTops` |

With timestamps 1, 2, 3, 4, a pole of length 12, a gap of 4 from the top and verified international practice, `diplomaticHalfStaff_iff` confirms both 17(4) and 18(2) in the two-country case. Changing only the return timestamp to 2 leaves the result open. Changing only the gap to 5 defeats it. If both arrivals at the top are stamped 1 and the resting point is stamped 2, the recorded return precedes the stop. If the stop time is missing instead, the order remains open. A timestamp alone cannot identify a physical action. The model compares adjacent times without imposing a waiting period or inferring order across missing steps. It does not decide authorization, the content of diplomatic protocol, liability or remedies.

The [new witnesses](../../../../data/semantic_coverage/cn_02_018.json) list the joint theorems only under Article 18. Run these commands from the repository root to check the module and preview text coverage. The second command is a preliminary check.

```sh
lake env lean CnLaw/Semantics/Constitutional/NationalFlag/Display.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_018 --articles 17 18 --file CnLaw/Semantics/Constitutional/NationalFlag/Display.lean
```
