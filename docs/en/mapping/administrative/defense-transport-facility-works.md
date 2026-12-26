## Is matching final acceptance enough for a defense addition? What limits apply to civilian use?

[National Defense Transportation Law of the People’s Republic of China](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230724_3205417.html) (`cn_04_061`), adopted 2016-09-03 and effective 2017-01-01 under Article 60. The [NPC catalogue, page 14](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=14) lists the 2016 text at administrative law entry 61. All six paragraphs of Articles 20, 21, 22 and 24 match the pinned mirror `lexifina/china-law@8cfb75cf`.

Module and namespace `CnLaw.Semantics.Administrative.DefenseTransport.FacilityWorks`.

| Articles | Test | Theorems |
| --- | --- | --- |
| 20(1)–(2) | Defense facilities need a planning basis and continuity safeguards in wartime and special peacetime circumstances. Other works must implement national defense requirements in accordance with law, use engineering and technical measures that strengthen national defense functions and improve support capacity. | `planned_iff`, `other_gap_iff` |
| 20(1)–(2) | With classification open and planning missing, the absence of engineering and technical measures that strengthen national defense functions on the other branch establishes a gap either way. If the other branch passes and there is no addition, the answer stays open. | `pending_kind_gap`, `pending_kind_split`, `basic_checks_decided_iff` |
| 21(1) | Check procedures, technical standards and specifications, and defense requirements at each stage. The relevant government defense transport authority organizes military participation in design review, final acceptance and other applicable work. Participation does not imply approval. | `standards_gap_iff`, `participation_gap_iff`, `missed_review` |
| 21(2) | Projects built to add defense functions must match the main project at design, construction and acceptance. One proven mismatch settles the issue even if another stage is unresolved. | `synchrony_iff`, `synchrony_gap_iff`, `synchrony_limits` |
| 20, 21 | Check the purpose of an addition even for other works. For defense facilities, matching all three stages cannot cure deficient acceptance standards or missing organized participation. | `works_gap_iff`, `no_works_gap_iff`, `ordinary_project_boundary`, `acceptance_boundary` |
| 22 | Defense facilities must facilitate economic and social activities when defense needs are met. If facilitation is absent and the condition remains open, so does the omission. | `access_gap_iff`, `no_access_gap_iff`, `needs_boundary` |
| 24, 22 | For any organization or individual carrying out production or other activities, interference with normal use or danger to safety suffices independently, even when facilitation was provided. | `safety_iff`, `no_prohibited_use_iff`, `access_no_waiver` |

When the facility category is open, the basic checks give a definite answer only if both branches agree on that answer. A confirmed mismatch at design or construction defeats synchrony even if acceptance matches. If all three stages match, a failure of synchrony is ruled out even when the purpose of the addition remains uncertain.

Article 22 names the facility. The management unit in the projection is a role assigned by the extraction record. This check concerns provision of access and does not assign liability. Article 24 clears both restrictions only when both interference and danger are ruled out. If one is unresolved and the other ruled out, the result remains open.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_061 --articles 20 21 22 24` from the repository root for the seven records. The two sentences of Article 21(1) separately cover duty and procedure. Replay `acceptance_boundary` at n = 2. With the other applicable checks satisfied, the main project and addition match at design (0,0), construction (1,1) and acceptance (2,2). A negative `worksGap` means no gap found here. Changing acceptance to (2,3) establishes a gap. Removing that pair leaves the result open.

Compare externally assigned period identifiers only within each stage. A difference of one carries no duration in days. Facility classification, purpose, standards, completeness of other required participation and safety effects require independent assessment. A gap does not invalidate acceptance by itself. Facilitation confers no specific use right here and does not settle changes of use under Article 23.
