# Norm–Semantics advisory verification

> **读者定位与中文说明**：**NormVerify** 是本仓库用于自动核对“逐条抽取的法条结构化规则（`Norm`）”与“手写可执行 Lean 4 语义模型（`Semantics`）”之间是否一致的工程实验工具。本页是面向形式化建模与工具链开发者的技术参考（法律复核协作者无需阅读本页，请前往 [`docs/review/README.md`](review/README.md) 或 [《疑似漏洞复核中心》](https://lean-cn-law.com/defects/index.html)）；全仓文档索引见 [`docs/README.md`](README.md)。
>
> **Reader orientation**: *NormVerify* checks consistency between extracted statutory rules (`Norm`) and hand-written executable Lean 4 semantic models (`Semantics`). This page is an engineering reference for formalization developers; legal reviewers can start at [`docs/review/README.md`](review/README.md).

See [Discussion #1023](https://github.com/lean-cn-law/lean-cn-law/discussions/1023#discussioncomment-20342865)
and [tracking issue #1641](https://github.com/lean-cn-law/lean-cn-law/issues/1641).

```sh
lake build CnLawNormVerify
lake build CnLaw.Generated.NormVerify
python3 -B scripts/norm_verify_advisory.py
```

`CnLawNormVerify` builds the law-independent library. `CnLaw.Generated.NormVerify` runs the law-specific fixtures. A new legal source supplies a dated snapshot and reviewed evidence with a typed meaning. `decodeReviewed` handles unique exact records and `compareEnumeration` compares decoded lists with multiplicity. Both leave unknown input unresolved. The strict record decoder is shared by Civil Code art. 192 and Constitution arts. 57–58. More complex projections still require separately tested legal mappings.

**文件归属。** 法律模型及术语映射、版本化来源绑定和回归均在对应 `CnLaw/Semantics/` 专题相邻文件中维护。模型按中文小节组织形式化定义、原文术语映射及纯模型回归；模型不导入全国 Norm 或回归；需要双层数据的核验模块以首行 `-- @norm-verify-advisory` 明确标记，避免进入默认生产入口和其定理清单。独立入口 `CnLaw.Generated.NormVerify` 汇集这些回归。通用库只含各法共享的比较机制。版本键采用制定或修正通过日，施行日另行记录。

This is an opt-in pilot, not a required CI check. Neither Semantics nor
CnLawNational imports this target. It demonstrates explicit edition and
paragraph bindings for the current fixtures, not automatic historical version
identification. Lookup returns candidates, not an assertion of equivalence.

- **Kernel:** retain existing applicability, exception, conflict and
  three-valued factual semantics. The legal calendar is not implemented here.
- **Semantics.Shared:** expose typed bound/basis or residual information.
  The basis is supplied by a reviewed adapter. Unknown membership stays unknown.
- **NormVerify:** join the two layers by position, report unmatched or
  incomparable cases, and check witnesses on agreed bases.
- **Python:** the M3.4 scanner and this pilot share exact numeral conversion and
  boundary vocabulary. The Python bridge only proposes evidence on explicit
  source spans; Lean checks the typed comparison, not the parsing semantics.
  The shared `parse_at` parses the selected slice as supplied. The NormVerify
  entry point rejects a selection that drops an adjacent negation; this does
  not change M3.4 scanning or attempt to interpret wider sentence context.

The fixtures cover Civil Code 192 (two prohibitions at one position), Civil Code
194 (calendar months versus an explicit 180-day approximation; a separately
reviewable residual), Constitution 34 (source candidate without a manually
paired theorem), and a synthetic day-10 strict/inclusive counterexample.
No global pairing table, model call, required status check, or legal defect
finding is introduced.

## Cross-provision regression

`CnLaw.Generated.NormVerify` links Civil Code 188(1), 188(2), and 195(1)
to the existing `CivilTimeLimits.timely_demand_restarts` theorem. The
reviewed scope covers the ordinary three-year period and its knowledge-date
origin, the twenty-year ceiling, and interruption by a timely holder demand.
It separately records that special periods, court-granted extensions, and other
grounds for interruption are not proved by this theorem. The fixture checks
candidate retrieval and a concrete capped restart with a synthetic calendar;
it does not rank the extracted rules or claim to cover either article in full.

## Acceptance matrix, revision 4

The baseline is `bdfecb13`; revision 2 adds Art. 74 (`4921fa90`), and revision 3 adds electoral allocation scope (`48d35012`). Run `lake build CnLaw.Generated.NormVerify` to check all Lean fixtures below. Lean checks execute at build time. The table names individual declarations so a reviewer can change the input and rebuild the affected module. A passed witness establishes only the fields and cases named. The [version-by-chapter inventory](../corpus/constitution-history/COVERAGE.md) separately records historical text availability and substantive Constitution coverage.

| Family | Edition and position | Model and runnable comparison | Result and outstanding evidence |
|---|---|---|---|
| Source and edition | Constitution 2018-03-11, 62(7), and authentic 2004-03-14 counterpart | Personnel fixtures, `quoteTrial`; generic `lookup` and `Lookup.decode` | Passed for this substitution. Keeping the structured action but replacing the quote with the older text preserves action agreement and fails quote agreement. The four enacted texts and five intermediate reconstructions have different provenance. Historical Norm sets for those reconstructions are unavailable here. CommitteeListFixtures.historical checks the 2004 and 2018 lists in 65 and 67(6) against their own texts, with both wrong-edition controls; only the 2018 edition has structured comparison here. |
| Logic and provenance | Constitution 2018-03-11, 61 path 1, 60 extraordinary vote and 74 path 1 | `extraordinaryGround`, Congress fixtures `compareSessionGrounds` and `extensionEvidence` | Passed for both orders of the two OR operands, a same-count AND mutation and missing/extra operands. Evaluated all four valuations. Partial for the Art. 60 vote because its quotation supplies missing structured information. For 74 path 1, DeputyProtection fixtures `agrees` and `neitherRoute` compare both phases and all nine pairs of permission evidence. Reversing conditions and a De Morgan rewrite agree; a wrong granting body, lost phase restriction or reversed polarity diverges. Missing condition/quotation gives no projection. Its positive structured permission phrases alone do not establish the negative scope. Other exception structures remain untested. |
| Enumerations | Same edition, 59 path 1 and 62(10–16) | Congress `compositionAgrees`; Legislative fixtures `Listed.completeQuotes`; substantive `otherPower` | Passed for reviewed unit permutations, missing members, repeated candidate records, a missing/extra Art. 62 quote and an externally assessed residual. This does not decide arbitrary segmentation or whether an unreviewed term denotes a residual. |
| Actor and authority | Same edition, 62(4–9), 63(1–6), 67(1,4), 89(18); Legislation Law 2023-03-13, 105 path 1 | Personnel `project`; ConstitutionAuthority `identifiedPowers`; OrganizationAuthority `compareActors` | Passed for reviewed nominator, decision, removal, office lists and the distinction between actor identity and route evidence. RepresentationEvidence.allocationRole combines the actor and scoped-duty checks on the same edited allocation. Replacing what or scope alone or together is unsupported (none), while a different known recipient disagrees (some false). sameCommittee alone measures identity only. Partial for applicability across sources; the synthetic authorization in RepresentationEvidence is bounded to its reviewed inputs. |
| Quantities and time | Constitution 2018-03-11, 60 and 64; Civil Code 2020-05-28, 194 | Congress `advanceMonths`, Legislative fixtures `vote`, Pilot `art194p2` | Partial. Reviewed inclusive and strict vote thresholds use the specified denominator; structured and quote-only inputs differ. Calendar-unit substitution, trigger changes, leap dates and working-day rules require separate evidence in each applicable comparison. |
| Consequences and terminology | Civil Code 2020-05-28, 192 paths 1 and 2; Constitution 2018-03-11, 65 path 6 | Pilot `afterExpiry` and `barDefense_not_certified_by_outcome_alone`; StandingCommitteeTerm `minorityAllocationCompliance` and fixture `allocationDuty` | Partial. Mutating the committee allocation duty to a prohibition disagrees on kind; replacing its open quantity by one seat yields no supported projection. Cross-law definitions, scoped aliases and complete effect comparisons remain unimplemented in this matrix. |
| Interpretation | Constitution 2018-03-11, 59 path 1; Electoral Law 2020-10-18, 18 | RepresentationEvidence `floorOnReviewedDay`, `meetsFloor`, `diverge` and `bindingChoices` | Passed for a conditional statutory floor and missing facts on the reviewed day. Overall appropriateness is unresolved. Opposing readings and selection by a separately supplied authority are synthetic controls. No conflict of actual legal interpretations is claimed. |

Independent reproduction of a checkpoint should report the exact revision, changed input, expected and observed verdict, and whether the tested aspect was the source binding, quotation, structured comparison or factual conclusion.

### Institutional scope across two laws

Run `lake build CnLaw.Generated.NormVerify`. Constitution 59(1), 2018-03-11, establishes NPC composition and appropriate minority representation. Electoral Law 18, amended 2020-10-17, says “全国少数民族应选全国人民代表大会代表，由全国人民代表大会常务委员会参照各少数民族的人口数和分布等情况，分配给各省、自治区、直辖市的人民代表大会选出。” Its next sentence grants “人口特少的民族，至少应有代表一人。” The reviewed companion rule concerns NPC deputies, even though the allocation authority is the Standing Committee. The two institutional identifiers and their role bindings are reviewed mappings. Whether a particular group qualifies, its seat count, and whether the allocation overall is appropriate are separate external inputs.

`scopedFloor` returns `some true` for the NPC and for the same two extracted records supplied in reversed order; `some false` for an attempted transfer of this floor to Standing Committee membership; and `none` for missing target, missing edition or deletion of the scope-bearing allocation sentence. This tests identity across roles and institutions. It supplies no universal definition of “适当” or “人口特少”. The dated application in `floorOnReviewedDay` remains confined to 2020-10-18.

For Constitution 67(2–3), run `lake build CnLaw.Generated.NormVerify`. The 2018 Norm fixture varies the actor, reserved-law object, recess condition, and missing exception. Known inputs are compared against public `otherLaw` and `npcLawChange`; an unknown finding about conflict with basic principles stays undetermined. Both editions' first four item quotations are checked separately. The boolean bridge to Legislation Law art. 10 certifies a computation for established inputs only.

Run `lake build CnLaw.Generated.NormVerify` for Constitution 67(5,7,8). Item 5 checks recess AND execution AND necessity AND a partial adjustment, for either named subject and each listed action. Item 7 checks a State Council administrative regulation, decision or order against the Constitution or law. Item 8 checks a provincial-level state power organ's local regulation or resolution against the Constitution, law or an administrative regulation. This last term denotes an instrument under review in item 7 but a comparator in item 8. A conflict with any applicable comparator suffices; missing evidence remains undetermined. Input changes test omitted qualifiers, wrong issuer, document class and comparator. The historical checks compare the three quotations with each pinned text independently.

Run `lake build CnLaw.Generated.NormVerify` for Article 67(9–13). The 2018 Norm stores recess in cond and what for items 9–10; the named nominator or submitting officer, actions and offices appear in what. Mutation controls replace the premier, change appointment to candidate selection, omit the submitting authority, extend recess to item 11 and replace provincial approval with direct appointment. The inputs do not establish individual eligibility. The historical checks pin item movements in the 2004 and 2018 texts.

Run `lake build CnLaw.Generated.NormVerify` for Constitution 67(14–17). The 2018 records encode the actor in who and their actions, subjects and qualifiers in what. The projection checks the action and subject sets with established classification inputs. Swapping the two honors preserves agreement; losing the power to prescribe, substituting the diplomatic object for ranks, or changing the actor diverges. An unreviewed agreement classification stays undetermined. The 2004 text checks the shifted items 13–16; there is no 2004 Norm comparison.

Run `lake build CnLaw.Generated.NormVerify` for Constitution 67(18–22) and the ordered 22-quotation check. Item 19 tests recess AND (armed infringement OR treaty necessity), including reversal of alternatives, an AND substitution and missing evidence. Item 21's geographic scope distinguishes an individual province-level region from a county. Item 22's Norm identifies the NPC as grantor; the separate kernel-backed test uses a **synthetic** grant, with missing, self-issued and out-of-scope controls. No real grant or state of emergency is certified.

Run `lake build CnLaw.Generated.NormVerify` for Constitution 72–73. The respectively paired roles and statutory procedure appear in what for motions; interpellation sessions are paired in cond while recipients and procedure appear in what. The extracted answer duty adds “收到质询案” in cond to operationalize “受质询的机关”; this is an extraction premise, not a separate verbatim statutory condition. Widened competence, recipients and duty bearers diverge; omitted prerequisites give no supported projection. Missing factual or procedural evidence stays undetermined.

Run `lake build CnLaw.Generated.NormVerify` for Arts. 68–71. The 2018 projection checks all seven paragraph paths, including Art. 69's duty kind and recipient, Art. 70's leadership conditions and committee name, and Art. 71's two eligible bodies, necessity, report and material scope. Swapping listed organizers is equivalent; extending the material duty to unrelated persons or treating accountability as a power diverges. Deleting the report premise yields no supported projection.

Run `lake build CnLaw.Generated.NormVerify` for Arts. 75–78. Art. 75's exemption is confined to NPC deputies' speech or votes at NPC meetings. In Art. 76(1) the flat condition does not specify which duty it qualifies; the quotation anchors the activity restriction to assistance with implementation. Arts. 77–78 require distinct evidence of the original elector and applicable law. Missing implementing-law evidence leaves case conclusions undetermined.

Run `lake build CnLaw.Generated.NormVerify` for Constitution 79–84. Art. 79 tests age 44/45/46, citizenship, voting and candidacy rights, and the authentic 1982/2004/2018 term text plus amendment 45. Art. 80 tests that promulgating a law requires a competent applicable decision concerning that act. Article 81's decision requirement attaches to the latter clause, Art. 82 delegation covers partial powers, Art. 83 uses inauguration, and Art. 84 distinguishes succession, supplementary election and temporary acting. Real appointments, decisions, treaty classifications and vacancy facts require external evidence.

State Council (arts. 85–88): run `lake build CnLaw.Generated.NormVerify`. Exact quotations agree with pinned 1982/2004/2018 text. Comparisons use 2018 extracted fields for council/executive membership (office identities, permutation, omitted or substituted office), responsibility vs power, term and meeting roles. Art. 85 institutional descriptions are quotation-only here. Organic Law art. 7 plenary membership is separately anchored to 2024; missing edition returns unknown. No historical structured Norm or individual appointment verified.

Art. 89(1–6): `lake build CnLaw.Generated.NormVerify` compares 2018 actor, enumerated action/recipient and exact quote. Reordered recipients agree; final enactment substituted for proposal, changed actor, lost division of competences or omission of ecological construction diverge. Unknown evidence remains undetermined. The basis in item 1 is text inside what, not a structured condition. Legislation Law art. 72(1), 2023 edition, corroborates the regulatory power only. Historical comparison is text-only. Item 18 remains a separate grant inquiry.

Art. 89(7–12): `lake build CnLaw.Generated.NormVerify` checks the six 2018 source quotations and express functions. Mutations distinguish conclusion from ratification, defense construction from command, and returnees from their relatives. Item 8's historical named supervision differs from the 2018 text; unlisted matters need separate applicable evidence. Historical Norms unavailable.

第89条第13–17项运行 `lake build CnLaw.Generated.NormVerify`。核对2018年真实 Norm 的原文、主体、行为、文书对象、地域及依法条件。将省级区域划分扩大到建置、局部紧急状态扩大到全国，均检出分歧；缺少具体人事行为的依据则待定。第17项的扁平条件字段不能独立表示限定所修饰的动作，须结合行为字段。1982年适用的戒严程序尚无个案模型。

第90–92条运行 `lake build CnLaw.Generated.NormVerify`。第90条第二款的条件列表漏项只判该字段与模型有差异，原引句和 what 仍保留限定。立法法（2023）第91条的部门规章制定主体更多，只比对两法重合的部门及其依据、权限范围。第91条核对独立行使与逐案批准、财政与财务收支；第92条用真实输入调换闭会条件的修饰对象。具体审计行为、其他机关或个人是否实际干涉及会议事实均需外证。

第93、94条运行 `lake build CnLaw.Generated.NormVerify`。完整对照由 `python3 -B scripts/norm_verify_advisory.py` 显式构建 `CnLaw.Generated.NormVerify`；默认 CI 中的 `scripts/verify.py` 构建 Semantics，对照用例须另跑。第79条的正式修正回归见 `CnLaw.Generated.NormVerify`，以同一届数比较两版，并检验沿用旧限额的模型会失配。草案模拟不能证明已经生效。

第95、96条运行 `lake build CnLaw.Generated.NormVerify`。地域术语映射位于 Establishment.unitFromText；通用名单比较检出错项、漏项并接受调序。抽取主体中的“县级以上”对照模型的县级以下、县级、县级以上三个取值；地域层级欠缺时保留待定。第95条第3款的转引尚未延伸为配套法的适用结论。

第97–99条使用 `lake build CnLaw.Generated.NormVerify` 或统一 NormChecks。接口在 DeputiesAndPowers 模型文件，真实记录由核验入口注入。核对1993、2004修正案及三版正文；2018结构化字段变异检出地域、层级、届期、缺失权限限定。本行政区域、适当与依法权限均须外证；删字段是结构化覆盖差异，不能单独判定法律冲突。第99条具体事项列表仅按已审核表达，未知改写待定。

第100条运行 `lake build CnLaw.Generated.NormVerify`。纯模型同文件接口核验2018 Norm 明列主体、条件和程序；调序等价、漏省级法规、漏常委会及以备案代批准均有回归；缺证待定。第100条的明列范围与具体法律授权分别核验，普通地方立法的更多条件复用既有立法法模型。

### 宪法旧作者接口迁移账

此前16个相邻 NormCheck 文件已撤销；对应真实回归的原始输入与预期仍由核验侧保存。现行接口以作者文件内的类型化模型及原文绑定为主，真实抽取的解析、编辑反例及生成装配均在核验侧，详见下节。法律覆盖另见历史覆盖账。

## 生成式核验入口

`scripts/norm_verify_registrations.json` 显式登记模型回归函数及其真实数据参数。调用装配由 `scripts/build_norm_verify.py` 按法律归属生成到各部门 NormVerify 模块，`CnLaw/Generated/NormVerify.lean` 只汇集导入；原先仍需针对实际 Norm 常量完成的人工核验定理和试验集中在 `scripts/norm_verify_witnesses.lean`，保留独立的已审核含义和证明。普通模型无需为生成入口写新的手工模块。更新命令为 `python3 scripts/build_norm_verify.py`，`python3 scripts/build_norm_verify.py --check` 检验可重复性，`lake build CnLaw.Generated.NormVerify` 执行全部核验。advisory 脚本检查生成结果，默认生产入口及必需 CI 维持原边界。

生成核验叶模块的归属：

- `CnLaw/Generated/Constitution/NormVerify.lean`：宪法本典。
- `CnLaw/Generated/CivilCommercial/NormVerify.lean`：民法典。
- `CnLaw/Generated/Constitutional/NormVerify.lean`：立法法以及宪法与选举法、国务院组织法和立法法的跨法核验。

现有立法法等生成法条模块位于模型的上游（例如 Semantics/Constitutional/Legislation/Authority 导入 Generated/Constitutional/LegislationLaw）。核验叶模块位于模型下游，因此单独生成以避免循环导入。每个回归调用及审查过的证明段在登记中有唯一归属。

核验生成入口的保留性：`data/norm_verify_required_regressions.json` 保存已审查的函数及完整参数登记基线，生成器逐项检查其仍在当前登记中（允许按法律重新归属，也允许新增核验）。移除或改变已审查调用须同步审查基线；不能仅凭生成文件新鲜度通过。生成的每组回归要求结果列表非空且每项为真。仍由独立 advisory 构建执行。

### 模型作者接口试点：宪法第96条第二款

地方机关 Establishment 模型文件只需声明法律规则、原条文与类型化范围：

```lean
def standingCommitteeScope : CnLaw.LegalModel.ScopeBinding Level where
  provision := ⟨.registered "cn_01_001", "2018-03-11", ⟨96,0⟩, "2"⟩
  quotation := "县级以上的地方各级人民代表大会设立常务委员会。"
  expected := [Level.belowCounty,.county,.aboveCounty].filter fun level =>
    requiresStandingCommittee .congress (some level) == .established
```

撰写者不填写 Norm 字段。审核来源中的 `standingTemplate` 和 `standingPhrases` 独立记录抽取表达与类型化含义；通用 `compareReviewedScope` 精确核对引句及审核记录的其他字段，比较明列范围。Generated 入口装配实际2018年 Norm，运行原有19项回归和新增范围/缺证反例。范围未知或意外字段、版本或位置欠缺均待定。其他 Norm 比较方面仍逐步迁移；此接口只核验审核过的主体范围，不推断自然语言的新解释。

旧作者接口迁移（第97–100条）：地方机关三个正式专题文件均已移除 Norm 字段及 Snapshot 操作，原有核验转入审核来源且生成入口仍调用原有登记。新声明 `indirectElectionScope`、`directElectionScope`、`electionMattersScope`、`currentTermBinding`、`budgetScope`、`provincialLegislationScope`、`cityLegislationScope` 提供原条文和类型化期望。`ValueBinding` 与 `compareReviewedValue` 可核验经审查的单值（本例届期），缺字段或缺记录待定。第99条各合取条件原有行为回归继续运行，具体事实与个案合法性仍需相应证据。这是地方机关组的迁移，不代表全仓旧接口已清理。

旧作者接口迁移完成（宪法正式模型）：地方机关三个、国务院四个、国家主席、中央军委及全国人大九个旧模型均已迁移。作者声明法律模型及类型化原文绑定；旧回归登记、真实正反输入与预期均保留在审核侧。最后十一组独立执行共243项通过，包括版本错引、同机关不同事项、缺解释/授权依据及换提名人。正式模型中未找到直接操作抽取 Norm 的剩余代码。真实 Norm 快照也已从五个手写 `NormSource` 壳移入生成装配；`scripts/norm_verify_registrations.json` 显式登记法源、通过/修正版本日、施行日、真实 Norm 模块、骨架及源文本指纹。每个快照只有一个生成归属，跨法叶模块导入该归属而非重建；普通模型不依赖此类数据。生成检查验证真实 Norm 模块的骨架依赖；Lean 核对其实际法律标识、施行日、非空定位集合与骨架指纹。骨架不含精确通过日时，版本键仍由人工审核并由既有版本化法源回归独立核对；不从施行日推定通过日。错误法律的真实记录及空记录均不能通过，错误版本返回待定。扫描只用于核对分层，不替代真实语义回归。未宣称全部条文或所有比较方面均已形式化。

### 自动发现试点（第96条第二款）

`Establishment.lean` 中原有的 `standingCommitteeScope` 直接加 `@[law_binding]`，不再为这项对照新增手写调用登记。当时的属性仅允许类型化 `ScopeBinding` / `ValueBinding`（现迁移至 `CnLaw.Kernel.LegalModel.Attributes`，新作者直接声明 `LegalModel`）。`CnLawNormVerify.Discovery` 从已编译的参与模型环境的持久属性条目读取声明，并在工具侧求值法源、版本、定位及引句；不解析 Lean 字符串源码，也不导入全国 Norm。作者模型的类型化值仍由 Lean 检查。Python 生成器先构建参加核验的普通模型，发现绑定，按既有全国骨架索引确定法律与生成叶、核对唯一的现有已审核版本快照；无法核对即不猜测。该阶段仍使用旧登记为未迁移回归提供快照及模型导入范围。自动调用第96条审核函数的参数恰为发现的绑定和同一个已有真实快照，无第二份快照或作者登记。审核端当前以 `<绑定声明名>Review` 为试点约定，真正的语义解释与正反用例仍写在既有审核来源；后续须解决未有审核函数的绑定报告为待审核及通用审核关联，不能把此约定冒充完成全部迁移。

第96条原有九项范围回归转由发现的调用执行，并加错误版本反例；95–96条其余原有回归继续通过独立旧登记调用。既有审查基线只锁住自动生成的回归调用（防止删标记而静默漏测），不是作者需维护的登记。`python3 scripts/build_norm_verify.py --check` 从实际编译环境重复发现，`python3 scripts/norm_verify_advisory.py` 构建各叶模块并执行真实对照。实际移除属性、添加重复同锚属性、改绑定版别、改类型化期望漏掉县级四种输入变异均被拒绝，恢复后通过。当前试点保守拒绝同法同版同定位同引句同类型的重复绑定；后续多个合法比较方面应明确区分，不以字面重合决定法律冲突。

覆盖建议：新增具体法律模型应提供法源绑定；纯辅助、共享组件或原文参考性文件不虚构绑定。当前只对已参与的模型/导入候选报告无属性数量，尚未按全部仓库模型分类或覆盖，也不添加必需 CI 门槛。绑定让核验知道应比较什么，并不自动证明七类语义比较已覆盖或给出新的法律解释。

法源优先：第96条第二款的原文就近内联在解释及模型绑定中；独立核验从 `standingCommitteeScope.reading.source` 取得该模型所引用的法源，而不要求作者另行声明裸法源常量。此绑定不依赖抽取数据；源尚无 Norm 时应报告未有可核对数据，而非要求先抽取或认定冲突。未找到唯一已审核快照的新增法源绑定打印 `PENDING [source/version]`；已有快照但未审核实际比较打印 `PENDING [review]`，均不冒充法律一致性结论，也不阻断这些新模型的普通编译。已经审查的调用若失去绑定或来源，既有基线仍防止其静默消失。

进一步将第98条届期 `ValueBinding Nat` 按同一流程迁移：先声明 `currentTermSource`，再以 `.ofSource` 关联模型值。原五项实测移至自动发现的审核调用，增加错误版本缺证控制，共六项通过；第96条自动调用十项通过，原相邻十六项仍保持。范围和单值是真实接入的两种声明机制，其他语义类型仍须逐类扩展。新增一个没有真实快照的历史来源绑定的实际变异可正常编译，核验报告待定且生成结果不变；改变已审核绑定的版别则被审查基线拦截。现行试点用已审查基线确定可自动运行的审核调用；它不是作者侧登记，后续需要自动收集审核侧声明，而非要求作者编辑基线。

### 七类验收账（声明发现迁移，基线 `857daafd`）

下表沿用上面的七类语义验收范围；区别既有真实对照、合成控制与自动绑定迁移，不因旧测试通过而宣称新入口全量完成。统一显式运行 `lake build CnLaw.Generated.NormVerify`，并用 `python3 scripts/norm_verify_advisory.py` 检查生成和标记；`PENDING` / `none` 不是 `some true`。本轮不新增宪法条文。

| 类别 | 已验证真实案例及独立反例 | 当前迁移及下一缺口 |
|---|---|---|
| 定位、版别、原文、引用和支持依据 | 宪法96(2)、98(1)真实2018 Norm；旧版错引、删标记必检出；62(7)真实2004引句替换（旧回归） | 96/98已通过发现；引用对象、配套法作用域和缺失引用的组合尚需迁移。不能以正确引句证明整条支持。 |
| 条件、例外、逻辑 | 74真实许可/豁免；调序、De Morgan 等价为合成模型替代，错机关、删条件、反极性须检出 | 优先74转入发现；67(5,19)的合取、析取及扁平字段证据边界再迁移。 |
| 明列、开放列举 | 65(末款)、67(6)真实2018清单；旧版文本独立；67(22)/89(18)另行授予，授权事实合成 | 优先65/67(6)发现式完整名单（等价换序、删项、重复、未知项）；兜底不能赋权，相关授权证据迁移待办。 |
| 机关、职权与授权 | 67(9–13)真实提名/提请/批准；错名、错动作、错闭会范围；立法法105真实条款 | 现有回归有效，发现式主体/授权及跨法证据仍待迁移；不凭同名判授权。 |
| 数量、单位、期限 | 98真实届期及三年/缺数量反例；60、64阈值和民法典194历月旧回归 | 单值已发现；数值等值而单位/分母/触发不同、期间日历和延长范围仍待迁移，需分别证明。 |
| 效果、跨法术语 | 65(末款)兼职禁止 vs 监督权限、74豁免、民法典192抗辩；选举法18真实范围 | 本轮核验74模态及65禁令，依旧只验证明确效果方面；跨法同义异义与适用证据仍待发现式核验。 |
| 解释与外部事实 | 59真实适当名额与选举法18明文最低；授权优先与两种读法为独立合成控制 | 缺事实/解释依据均须待定，尚需迁移至发现式入口并强化常量模型负控、作用域与真实/合成隔离。 |

本批发现式结果：第65条兼职明列12项、第67条第6项监督清单10项、第74条许可及豁免14项均通过。名单错项、漏项、重复和真实输入调序分别验证；不识别的主体/字段返回 `none`，不能当作一致。第67条第19项和第22项现在也由源先声明和绑定启动；战争状态逻辑的对照仅限抽象法定决策权限，兜底真实 Norm 只支持授权机关，个案授权日期、事项、地域等控制使用独立合成授权，不把它冒充真实决定。旧历史引文和第18、20、21项仍从原回归运行。

本批第二阶段：九项新增发现式审查调用与原两项合计11组、113项独立执行全部通过。第67(9)项提名/决定人选9项、第59条开放用语6项（另有模型反向等价证明，常量真/假均实际变异失败）、第90(2)条与2023年立法法91(1)重合规章权限15项、第60条通常选举截止日期10项。跨法绑定声明主法源及配套法源，按两份确切版本快照选择已有下游生成叶，不制造循环；两法各自主体范围不等同。删配套法源会令既有审查调用消失并被基线检出。期限定点以真实2018输入及合成日历日期区分月、日、触发、工作日缺证；不推广至未核定的工作日规则。`@[legal_source]` 从编译环境发现12个明确来源声明；新增只有法源而无绑定的变异报告待核验，纯辅助函数不冒充未通过的法律模型，未标记的25个候选模块仍为未分类而非覆盖率分母。表中其他未迁移、历史Norm缺口及全库登记清理仍待处理，不能据此宣称七类全面覆盖。

法源类型归位：`CnLaw/Kernel/LawSource.lean`（`CnLaw.LawSource`）提供 `LawIdentity`、`Provision`、`SourceText`，唯一直接依赖 `CnLaw.Kernel.Basic`；模型和迁移适配类型归入纯 `CnLaw/Kernel/LegalModel.lean`，不加载 Norm。作者只导入该纯组件，需标记时导入 `CnLaw.Kernel.LegalModel.Attributes`（只提供声明属性）。具体抽取类型、快照、来源查找、比较与诊断仍在 `CnLawNormVerify`；普通 Semantics 无需依赖它。此次所有现有类型调用与审查证明均同步迁移，不保留旧类型兼容入口。

属性模块 `CnLaw/Kernel/LegalModel/Attributes.lean` 仅注册 Lean 元数据属性，直接依赖纯 Kernel 法源和 Lean 前端；它不是正式法律模型或核验算法。正式定理清单对该唯一元属性模块认识 `initialize`，同时检查它不产生任何定理或公理（包括私有或生成声明）；仍审计全部普通模型。其他模块的命令白名单与公理审计不变。

登记状态与属性：所有作者标记统一改为 `@[law_binding]`（无旧属性别名）。`LawIdentity` 明确区分 `.registered id` 和 `.pending customKey officialTitle`；后者仍携带版别、条款及原文，即使临时键恰等于正式 ID，也只能报告待登记。全国骨架索引的正式法名精确匹配提示候选和 Norm 模块文件是否存在，明确不确认候选的版别/条款或法律含义；确认后由作者显式改为 `.registered`。已登记但无 Norm 模块、版本未复核、缺审核回归分别报告，不能相互替代。`python3 scripts/build_norm_verify.py --report` 重用仓库普通模型清单进行全库属性发现，不生成或更改文件。PR CI 以 `continue-on-error` 输出建议性报告，不引入合并门槛；实际对照仍须独立运行 `lake build CnLaw.Generated.NormVerify`。

### 第67条第5、7、8项及版本共享模式（`7b478c7b` 后）

原 `committeeReviewNormRegressions` 不再由集中 JSON 手填函数、快照和两个正文参数：三项分别声明法源及 `@[law_binding]`，由发现入口自动连接实际2018数据。2004/2018原文对照直接保留于审核函数中的已固定文本证据；审查基线由原总调用迁至三个新调用，删任何一项标记都能检出。原回归原样、换序、错项、错机关、错文种、三态事实等均保留，并增加三个独立组17、14、13项：第5项遍历四项事实的三值组合，漏必要性/漏部分条件的模型变异实际失败；第7、8项由真实 Norm 的主体、文种、上位法列表独立构造适用条件，验证“决定”与“决议”不能跨机关混用、增加错误上位法、缺证不能当作否定。将未知抵触事实直接置为否定的实际模型变异被核验拒绝。其余真实回归和历史正文未改；合成事实不代表个案已发生。

`@[legal_model]` 标出实质模型定义，发现器读取已编译绑定体中的常量引用，报告已声明的模型是否被绑定直接引用。当前13个标明的正式模型都被引用；尚未标明的模块仍为未分类，不能声称整库完成，也不误判无标记的辅助定义。未绑定标记模型仅报告待审查，不能视为法源已关联；绑定关联本身不是证明充分。

第98条保留一个稳定的届期计算模型，`fiveYearDistricts` 仅选择各版五年届期适用范围；各版法源从统一规则的 `termReading` 派生，不另声明独立法源。1982、1993、2004、2018四版各有精确声明；2004/2018共用范围并非共用版本。1993年第11条修正案提供第98条新文，不声称有独立公布的1993全文。原真实历史正文/修正案回归增加各层级独立四版期望及版本键；实际将1993乡镇改为五年、将2004法源偷换为2018都被拒绝。1982/1993/2004没有对应结构化快照，仅文本和模型对照通过，报告 `PENDING [source/version]`，不复用2018 Norm。

当前累计14组、157项发现式真实对照/独立合成控制通过；另三个历史绑定待抽取，不计入通过数。集中 JSON 从18个手工调用减为17个，剩余五个真实快照登记、专题导入及审核段归属仍须分阶段处理；既有审核调用基线不属于作者登记，不能删除其保全功能。七类矩阵中条件、抵触依据/术语范围、版本关系这一批更强，其它未迁移项仍按原表待办。

### 已有宪法模型的统一声明迁移

现有26个宪法模型模块均采用法源先声明、法律模型独立定义、类型化绑定的三层关系。发现器本批读取165个法源声明、139个绑定；127个明确标记为实质法律模型的声明均在绑定体中有直接引用。版本选择器、条款定位、纯辅助转换和复用别名不是新的独立法律模型，不另造虚假的法源。一个稳定模型可按不同版本共用计算，但法源与版本必须各自固定；新增实质规则应同样标记并建立绑定，尚无抽取时仍声明真实来源。一个原文支持多个模型时，允许对同一来源和类型声明不同的明确模型引用；同一模型重复或没有可区分引用的重复声明仍须拒绝。

本批没有扩大已形式化的条文范围。独立的实际2018宪法Norm引句审计覆盖143个现行来源声明：132个单记录精确引句、11个多记录拼接引句，未发现缺失定位或引句差异；该审计只证明文本对应，不证明模型的法律含义一致。历史版本、修正案和跨法来源不计入这个数字。尤其2018修正案第52条作为独立未登记法源，不得冒充2018宪法正文第52条。

既有14组发现式审核仍须实际运行；新增声明中110项为待审核、15项为待版本/来源（139项总数减14项已连接的审核）。其余17个旧集中审核调用继续保留真实输入和反例。此为作者侧现有宪法迁移，不是七类语义审核全量完成；待审核的模型不能据此认定与Norm一致，也不能把缺少历史结构化Norm当成错误。

### 解释绑定层（现有宪法模型迁移，第1批）

纯 Kernel 的 `Interpretation.Reading SourceText` 固定主法源、解释方法、结论与适用范围；配套条文、配套规范、有权解释和历史文本为不同用途的来源，建模假设、外部事实另列。解释方法复用 `Kernel.Interpretation`；采纳状态只在 Candidate 中维护。有权性以及冲突解释的适用、优先和效力仍依原 `InterpretiveAuthority` / `Interpretation.Candidate` 证据，绝不从作者标记推定。 `LegalModel α` 由该解释及真实类型化模型组成；`ScopeBinding.ofModel` / `ValueBinding.ofModel` 将它接到现有独立核验。这里的解释说明是可审查的溯源记录，而非机器证明解释法律正确。

第一批全国人大 `Congress` 与地方机关 `Establishment` 两个普通模型模块全部13个绑定（18个实质模型，含实际单位术语映射）完成解释声明。其余126个旧绑定在编译发现报告明确列为待解释迁移；保留旧真实核验，不能计作已有解释。逐模块迁完后移除旧作者构造，不把缺解释作为永久兼容模式。新模型应使用显式解释绑定；纯计算/通用参数化法律概念（例如开放列举、比较阈值、期间口径）可直接复用，同一通用模型在某条法上的实际法律判断必须关联对应解释。Shared 中不得藏具体某法某版未经绑定的适用规则。

第96条第二款的独立回归保留原10项范围测试，另查解释存在、删除解释、锚点不符、解释说明空白。第59条的独立回归除原6项外，直接核对该绑定引用的真实2020选举法第18条记录：主体替换、最低线变更、版本错配和缺记录都不能支持最低线推断。最低线并非适当性充分条件，现有反向等价证明要求单独的外部适当性认定；并存候选及授权选择使用原有独立合成回归，不称真实争议。作者解释声明未获确认；匹配源和说明并不证明法律解释获确认。命令：`python3 scripts/build_norm_verify.py --check`、`lake build CnLaw.Generated.NormVerify CnLawNormVerify`、`python3 scripts/norm_verify_advisory.py`。

对标：上游 [lean-us-law 的 Norm](https://github.com/lexifina/lean-us-law/blob/main/UsLaw/Kernel/Norm.lean) 已有结构化规则、引用和覆盖证明；其 README 区分数学证明、机械检查、复核读法。该公开内核目录未见本项目这样的独立解释—手写模型必需关联。 [legal-math-modeling 的 LegalModelV2](https://github.com/laubeing-droid/legal-math-modeling/blob/main/proofs/lean/juris_lean/JurisLean/LegalModelV2.lean) 有来源/准入和推理类型、`InterpretationRef` 注册名称、带版本的规则/快照记录；[InterpretationChoice](https://github.com/laubeing-droid/legal-math-modeling/blob/main/proofs/lean/juris_lean/JurisLean/RemainingClosure/InterpretationChoice.lean) 保留解释索引而不隐式择一；[Evidence.Provenance](https://github.com/laubeing-droid/legal-math-modeling/blob/main/proofs/lean/juris_lean/JurisLean/FullMath/Evidence/Provenance.lean) 有来源与实际假设依赖树。这些体现相关思想，但尚不能据此认定对方所有法律模型都逐条实施同一三层绑定。本项目沿用本地公理审计和独立人工解释审核边界。

### 解释绑定迁移第2批：宪法第97–100条及按款阅读结构

新增19个已声明且锚点匹配的解释绑定（其中四个把各版五年届期的明列范围作为实质模型单独绑定）。累计32/143个绑定、32/129个标记实质模型已完成解释声明，173个法源声明；111个绑定待解释。第98条各版仍共享 `termYears`，但 `termReading` 选择独立版本原文。1982、1993、2004历史结构化Norm缺口不改变，正文/修正案回归继续存在。第100条的普通地方立法布尔桥单独绑定2023年立法法第11条标题及80、81(1,3)、82(1–3)的真实引句；该桥只消费已核定的布尔事实，未知授权仍由原三态宪法模型保留。

发现式审核新增 `ordinaryLocalLawBridgeModelBindingReview`（17项），读取两法真实快照，核验明示主体、事项、条件、配套另有规定及支持引句，包含删例外、删条件、错版、缺记录，以及合成事实的法定保留、权限启动及兼容性控制。真实第100条引句和条件均匹配时，缺少依法权限仍须 `.undetermined`；实际删除这一前提的模型变异导致生成核验失败，恢复后通过。此并非认证个案授权。第98条发现式审核新增4项，另7项历史范围/解释状态控制在原历史回归中执行；累计15组发现式审核190项，既有旧组仍保留。发现仅为结构关联，未认证解释。

**作者文件的可读性：** 文件开头注明具体条、款、版本与未覆盖边界；正文按款（共用模型时按明确的小组）组织：法源 → 独立具名解释 → 形式化模型 → 绑定 → 紧随的模型回归。共用纯类型可前置；跨款、跨版本的模型只定义一次，每款/版的法源和解释分别记录，不因排版而复制模型。真实 Norm 回归由独立入口执行，不将全国抽取导入普通模型。已将第59–62、95–100条涉及的四个专题文件按此结构重排，原110个命名声明均保留，忽略空白、注释和标记后仅26项绑定构造改变，原模型、类型及命名定理正文未改。

### 命名空间审计及单声明模型（第3批，第65—67条相关既有模型）

`CnLaw.LawSource` 只保留法律身份、条款定位及原文；`Reading Source` 与其来源用途元数据归入既有 `CnLaw.Interpretation`，复用原 Method；不另存 CandidateStatus，**不**另建解释权威、资格或优先机制（这些仍由 Candidate / InterpretiveAuthority 判断）。`CnLaw.LegalModel α` 及旧核验适配类型归入独立纯 Kernel 模块，旧命名空间不保留兼容别名。元属性注册集中在 `CnLaw.Kernel.LegalModel.Attributes`，法源标记属于 LawSource 命名空间，模型与迁移绑定标记属于 LegalModel；正式定理清单仍仅允许这一元属性模块使用 initialize，且不允许产生定理或公理。普通模型无全国 Norm 依赖。

新作者只须声明一次关联，例如：

    @[legal_model] def incompatibilityBinding : CnLaw.LegalModel (List OfficeClass) :=
      ⟨incompatibilityReading .amended2018, incompatibleOffices .amended2018⟩

独立法源只写一次，解释引用它；从已编译的 `LegalModel` 自动发现来源、模型引用及解释。范围或单值的核验方式由审核端决定，作者不需要额外 `@[law_binding]` 或 ScopeBinding / ValueBinding 包装。旧包装仅供尚未迁移的已有声明继续运行其审核用例，最终移除，不是新的平行入口。直接声明与旧声明共用同一发现、定位和回归保全机制。

第65条末款及67(6)的2004/2018版本分别声明各版来源与解释，同一模型处理监察机关增列；第65条第6、7款、66条两款按款组织。12个直接模型声明（其中两项为历史版条件及机关职权的显式关联），累计44/145个解释绑定、41/129个标记实质定义被解释关联，101个绑定待解释迁移。第65条同一2018原文支持清单和三态条件两个真实核验，各自模型引用明确；实际另加完全重复的直接模型声明被生成器拒绝。真实第66条届期和履职延续的直接模型审核包含三态选举事实及错版/缺记录；将其来源实际换成2004年版后，既有审核基线拒绝静默失跑（该历史版只有文本没有已审核 Norm 快照），恢复后生成一致。没有新法律判断或新条文。

### 类型模型与解释状态单一化

具体宪法专题的归纳类型和记录亦承载对象分类、术语、范围、版本选择或程序输入；即使类型本身不作法律判断，也须纳入解释关联审计。现有72个归纳类型及3个记录全部标记 `@[legal_model]`。编译发现分别收集实际判断函数与表示类型，检查绑定的类型、模型定义类型以及已标记记录的字段类型依赖。共用类型不是两个判断相同的证据，因此重复判断检查仍使用判断模型引用，不因共用 OfficeClass 等类型误拒。直接 LegalModel 亦可在本声明内给出模型值，无需为了登记再命名一份纯函数。

当前75/75个标记表示类型有模型关联，其中19个有已声明的解释关联；56个仍待解释迁移。这些都是结构关联，不是类型指称范围的法律确认。跨版类型是建模全集，版本化列举或判断才给出各版实际明列范围；`OfficeClass` 的监察类别不自动属于2004版兼职限制。第65条第二至五款的既有真实抽取类别回归现在直接绑定到 `committeeOfficeTypeModel`，四个法源各自定位；构造子仅代表职务类别，不推定人数。新增10项真实核验含换序、漏项、重复、错主体、错版和缺证。实际将委员类别替换为第二个委员长而保持同样长度时，普通模型构建通过，独立核验失败；恢复后通过。

`Reading` 不再存储 `CandidateStatus`，避免与既有 `Interpretation.Candidate.status` 平行。已声明的32处冗余 `.unverified` 字段同步删除，不更改既有判断。其方法、原文、解释理由、范围、配套依据、假设和事实为溯源描述；`LegalModel.readingCompleteness` 只检查结构描述完整性（旧包装兼容期间还查锚点一致），不是解释采纳状态。Candidate 及 InterpretiveAuthority 仍是适用、权威、冲突与审查状态的唯一现有机制，未建立另一个解释状态机。

本批累计45/146个解释绑定、42/130个实质判断定义有解释关联，13个直接 LegalModel，18组发现式核验220项；101个关联仍缺解释、56个表示类型缺解释。现有声明未被视为经法律独立确认。

### 第4批：国务院第85—88条、第89条第一至十二项；简化直接声明

新增26项直接模型解释关联，已有39项直接模型、71/146项解释绑定、55/131项标记实质判断有解释关联。75个表示类型全部有模型关联，其中24个有解释关联；原来的具体法律判断保持不变。第89条以共同 `item` 计算按项、按版筛选 `functionUniverse`（代表性合法动作参数全集，非任一版职权全集）。1982/2004第六、八项与2018解释各自固定原文，历史正文检验保留，不冒充历史 Norm。第85—88条共用已有职务类型，区分国务院构成、常务会议构成、任期限制及实际事实。

作者侧缩减声明：单次使用的解释可直接写在 `@[legal_model] def ... : LegalModel α` 中；单次使用的法源也可以内联到该解释，自动发现从已编译的模型读取，不须额外标记或重复登记。已有独立、可复用的原文仍只声明一次。第4批当时统计177个具名法源声明，另有8个直接模型内联或未单独标记的唯一原文锚点；只有在实际引句核对后才有相应核验结论。国务院第86条七段组成来源直接置于一个模型解释，保留标题记录与七段实际记录的两路对照；第89条第1项配套立法法第72条也内联准确引句。现有来源及模型声明均保留。

新增三个发现式审核组32项：第86条独立核对组成（包括七段各自定位、换序、漏项、重复、错主体与错版）；第89条第八项从真实2018记录识别三类明列工作、错主体与旧版监察范围，并保持未明列事项外部依据未知；第1项实际宪法与2023立法法72(1)引句、结构字段及三态依据核验。实际将2018第八项的期望列表错误加入监察动作，以及把第86条秘书长来源换成第二个审计长，两种变异均可单独编译普通模型，却被独立生成核验拒绝；恢复后通过。累计21组252项发现式审核，75项关联待解释、51个表示类型待解释，既有审核和历史文本持续保留。不扩新增宪法条文。

### 第5批：人大常委会立法、审查、人事、决定及解释职权

迁移六个既有专题文件，按项保留原模型并内联解释（不新增宪法条文）；第67条第一、四项分别以明列职能模型关联原文，第一项为两项职能而非仅检查每个抽取项是否属于该项。第67条第一项、第四项的实际2018 Norm 两组新增14项审核：原样、第一项换序、漏掉任一职能、同数换成法律解释、错机关以及无记录、未知措辞或新条件。模型侧列表由既有 `StandingCommitteeFunction.item` 产生，核验侧独立解码已审核抽取词句再比较完整排列。实际删去模型第一项的实施监督职能，普通模型编译成功而生成核验失败；恢复后两者通过。已有2004原文见证仍保留，未称为2004 Norm 核验。

累计59个直接 LegalModel，91/148项解释关联，74/132个标记实质定义及40/75个标记表示类型有解释关联；57项绑定及35种类型仍待解释迁移。23组266项发现式审核，既有17组传统回归保留。运行 `python3 scripts/build_norm_verify.py` 与 `lake build CnLaw.Generated.NormVerify CnLawNormVerify` 可复验；所列关联和局部审核并不确认解释的法律效力。

### 第6批：主席、副主席及中央军委

第79—84、93—94条既有模型共19项迁为直接解释关联；原判定函数不变。主席任期的1982/2004两届上限与2018未明列上限分别定位，任期相等仍是独立判断。中央军委组成中的「主席，」原句不写成「主席一人」，单数职务理解为一席属于模型读法，其他两个「若干人」为明文，不能推出实有人数。第94条明列两个负责对象及负责义务，不能仅凭相同机关推导报告义务。实际2018记录新增一组8项审核，覆盖换序、漏项、重复、增加报告义务、未知机关、缺数据和错版；原1982/2004正文核验及既有负例仍保留，历史Norm未审核。累计78个直接模型，110/148个解释关联、89/132个判断与47/75种表示类型有解释关联；余38个关联及28种类型待迁移。24组274项发现式回归独立构建通过；结构关联不表示法律解释已审定。

### 第7批：国务院第89条第13—17项及第90—92条

迁移两专题原有13项绑定，其中第89条第15项区域划分列举与批准行为原来重复关联同一判断，合为一个直接 LegalModel；真实审核同时独立解码两组范围及建置／区域划分两种行为，核对对象全集与行为矩阵。2018记录新增9项，涵盖换序、漏项、等数重复、非法扩大省级建置范围、错机关、未知表述、缺证及错版。实际删除县级模型范围，普通模型编译成功、生成核验失败，恢复后通过。第90条配套立法法只比较重合部委的规章制定，未扩张宪法明列机关；第91条总理领导、依法独立及免受干涉并存，第92条闭会条件不扩大至全国人大。累计90个直接模型、122/147个解释关联、103/132个判断与59/75种表示类型有解释关联。剩25个绑定和16种类型缺解释。25组283项发现式审核独立构建通过；历史正文不冒充结构化Norm。

### 第8批：既有解释关联清零（结构覆盖，不代表法律一致性验收）

最后25项既有绑定分布在 Personnel、ListedPowers、CommitteeWork、DeputyMandate、DeputyProtection、LegislativePowers、MotionsAndQuestions、SupervisionCommissions 八个专题。将其关联到具体款项、解释范围与原有计算值；不改变实际计算函数。原来的148项降为147项是第7批将第89条第15项的重复范围/批准行为绑定归并为同一联合模型，并非漏掉一项法律判断。当前147/147项绑定有结构完整解释，132/132项标记法律判断及75/75种标记表示类型有解释关联。115项直接 LegalModel；32项既有已解释绑定仍使用迁移包装，未声称旧包装已全部撤除。自动发现的25组283项独立回归已通过；99项待审核、23项待来源/版本，均非一致结论。具体解释的权威、适用及竞争读法仍由证据解决。

七类对照的可定位入口（均在 `scripts/norm_verify_witnesses.lean`，由 `lake build CnLaw.Generated.NormVerify CnLawNormVerify` 执行）：

| 类别 | 真实 Norm 输入 | 合成改动或独立负控 | 历史/缺证限制 |
|---|---|---|---|
| 法源/版本 | `standingCommitteeScopeReview` | 删除来源、错版 | 2004等历史正文并非历史Norm |
| 条件/例外 | `protectionBindingReview`、`warDecisionBindingReview` | 错许可机关、条件改变、缺证 | 未覆盖所有复合条件 |
| 列举/兜底 | `standingItem1BindingReview`、`otherPowerBindingReview` | 漏项、等数错项、未明确授权 | 兜底不产生具体授权 |
| 机关/职权/授权 | `cabinetRouteBindingReview` | 错提名、缺提名及闭会条件 | 具体授权有效性不可从名称推断 |
| 数量/期限 | `currentTermBindingReview`、`ordinaryElectionBindingReview` | 错届期、历月/日与日期触发差异 | 老版结构化数据待核验 |
| 效果/术语 | `departmentIssuingBindingReview`、`responsibilityBindingReview` | 错范围、负责换为负责并报告 | 逐法适用证据不可省略 |
| 解释/外部事实 | `minorityRepresentationBindingReview` | 缺证、常量模型负控；不同候选读法及授权选择另有合成控制 | 不宣称存在已经证实的有权解释冲突 |

### 第9批：第64条结构化提议、表决与引句部分覆盖

按款将法源移至首次实际绑定处，复用源只声明一次；人大立法及监察委员会的文件头、模型和证明注释说明法源范围、法律含义及证明边界。第64条新增两组17项发现式独立审核：`amendmentProposalModelBindingReview` 核验实际提议机关、析取及五分之一阈值；`adoptionVoteModelBindingReview` 核验第二款全体代表严格过半数的实际结构字段，并明确第一款通过门槛只有引句保留，不冒充结构化通过。合成错机关、错分母、析取改合取、阈值变化、未知表达、缺记录、错版均有回归。实际将普通议案严格过半改为半数以上，普通模型编译通过，而生成独立核验失败；恢复后通过。仍区分独立出席门槛与票数门槛。27组300项发现式审核，97项待审核，23项待来源/版本；没有新增宪法条文。

### 第10批：第67条第2、3项的权限、条件与例外

两项真实抽取分别对应 `otherLawsModelBindingReview`、`partialNpcLawAmendmentModelBindingReview`（第3项实际结构保留闭会条件、基本原则抵触例外；制定机关和部分修改在行为文字中）。独立三态合取算法逐组比较机关、行为及外部事实；换序等价、错机关、法类别改变、漏部分变更、错制定者、闭会改开会、例外反极性、未知表达、缺记录及错版共20项。真实模型关联变异：将“部分变更”的输入忽略并固定为成立，普通模型编译成功，独立生成核验明确失败；恢复后通过。29组320项发现式核验，95项待审核、23项待来源或版本，历史2004原文见证仍保留。首次绑定处邻近法源及详细中文模型注释已用于该专题。

架构检查点同时更新既有 Agent 专项技能与中英文开发指南，根 AGENTS.md 的治理原则和入口保持不变。后续其他部门分专题迁移，尚无 Norm 保留待核验、没有强制新的默认 CI 门槛。

检查点计数口径（第10批）：编译发现报告为177个具名法源声明，另11个直接 LegalModel 中的内联或未单独标记的去重原文锚点（含主法源和配套依据）。后者按登记状态、法律身份、版别、条款路径及引句去重，并剔除已经具名的锚点，不是额外的11个独立法源声明或11项一致性结论。第4批的8个锚点后来增加了第93条组成的3个配套原文锚点；没有新增法律范围。

### 架构与文件组织检查点：旧作者包装全部移除

最后32项迁移为直接 LegalModel；此前迁移用 ScopeBinding、ValueBinding 与 law_binding 属性不再存在于 Lean 作者接口、通用核验器或发现器。范围型比较从直接模型的 List 类型识别，不按声明名或具体法律硬编码；比较的实际含义仍由审核端决定。直接关联只存一份 Reading，定位及引句从其源派生，因此以前的“缺少 Reading”及“两份锚点不一致”包装状态在类型上不再可构造。保留实质防退化测试：空白解释/方法/引句、错误版本无法定位、配套来源删除由具体证据核验检出；已登记的29组审核调用和全部320项回归仍执行。

26个既有宪法专题全部审查文件头、条款分组及来源首次使用位置；源/解释声明移近相应绑定，重复使用通过原名引用，共用跨版模型保留。对十个先定义全部模型再集中绑定的专题按条款重组，并补充类型、模型条件和证明边界的中文注释。用声明级文本对照核查672个既有声明（除旧包装声明以外计算定义和证明未改变；忽略注释和空白），177个具名法源、11个额外去重内联锚点及147项绑定均保留。发现器实际报告直接 LegalModel 147/147、解释关联147/147、标记实质判断132/132、表示类型75/75；29组独立审核、95项待审核、23项待来源/版本。实际把第96条第二款直接范围绑定删去县级，普通 Semantics 构建通过但站立委员会范围真实对照失败，恢复后独立核验通过。不新增宪法条文、历史正文或法律解释采纳结论。


### 明列接口与增量门禁

第101条原有23项真实/文本回归现由专题纯映射、自动发现的通用表达核验和独立法源见证组成，不再维护宪法专用手写核验模块。机关身份的10项合成模型回归归入原专题。第93、94、124条已为明列表示类型增加语义映射：第93条的主席单数读法和若干人数分开，按相同版别各子款核验；第94条不把比较用的报告义务当成本条明列；第124条国家及地方监察委员会的层级不推定个案事实。增量结构检查覆盖有限无载荷的归纳类型及直接明列模型；映射的同法同版支持原文与异版拒绝已有合成回归。旧模块的剩余诊断是迁移账，不是法律不一致结论。

第93条组成对照进一步以完整 `Seat × NumberSpecified` 配对作为唯一明列模型；撤销仅为构造子门禁建立的派生名单。通用门禁从实际组合值读取嵌套构造子。真实2018抽取按原样核验完整配对。错人数、缺项、等价换序及相同边缘集合但关联错配，均由通用合成回归验证；不为该条重复造反例或虚构词形。历史正文中的“主席”只是单数职务解释，不冒称写有“一人”。本例同时验证明列、数量和对象—属性关联；组合配对的 Lean 覆盖证明与独立抽取比较分开。

### 共享动作概念与具体法条读法

新增通用 `Semantics.Shared.ActionVocabulary`，其抽象动作不构成法定权限。已迁移现有宪法有限法律枚举的角色分类；动作类在各自专题用法源和解释关联共享词义，非动作类仍保留精确的明列映射。第62条第10—15项的 `listedVerbMapping`（审查、批准、改变、撤销、决定）和第67条第15项的 `committeeVerbMapping`（含决定、批准、废除）分别是本条解释，不是全局中文词典。生成核验将 `listedItem10Projection` 至 `listedItem15Projection` 和 `treatyActionProjection` 接入2018年真实结构数据。既核对动作与对象配对，也保留原文独立核验；变异包含计划换预算、决定换批准、丢失废除成分、缺少外层决定以及未知范围、无记录。不能据此声称任意动词、组合条件或一般法律解释均已自动核验。

新增/修改文件的明确动作类型必须有独立解释关联的共享适配器且法定映射值非空，每个明列模型的精确来源须由其主法源或明确支持依据覆盖；门禁使用已编译角色与类型，不用词名猜测。旧文件仍只报告诊断。具体语义分类和法源适用性仍须审阅。
