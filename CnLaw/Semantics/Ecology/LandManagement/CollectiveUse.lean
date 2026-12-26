import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.VotingThreshold

/-!
# 《中华人民共和国土地管理法》第63至65条 · 集体建设用地交易与用途限制
2019-08-26 修正，2020-01-01 施行。第63条第一、四款按规范记录原文分句。
每项实质判断沿用对应原文模型的 reading。核验交付所需要件与用地行为分别输出。
-/

namespace CnLaw.Semantics.Ecology.LandManagement.CollectiveUse
open CnLaw CnLaw.Organization

/-- 规范所审查的事项，分开交易、履行及规划限制。 -/
@[legal_model, legal_non_action] inductive Issue where
  | entry
  | writing
  | consent
  | disposition
  | benchmark
  | rulemaker
  | use
  | works
  deriving DecidableEq, Repr

@[legal_model] def entryClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 63 "1"
    "土地利用总体规划、城乡规划确定为工业、商业等经营性用途，并经依法登记的集体经营性建设用地，土地所有权人可以通过出让、出租等方式交由单位或者个人使用").literalModel
    "土地所有权人可以将符合规划经营性用途且依法登记的集体经营性建设用地交单位或个人使用。"
    "核定宗地类别及主体、出让出租等交付方式后审查两项条件，另核表决及书面合同。" [.entry]

@[legal_model] def entryMap : LegalModel.EnumerationMapping entryClause :=
  entryClause.mapSingleExplicit "土地利用总体规划、城乡规划确定为工业、商业等经营性用途，并经依法登记的集体经营性建设用地，土地所有权人可以通过出让、出租等方式交由单位或者个人使用" [.entry]

@[norm_projection] def entryProjection : LegalModel.EnumerationProjection entryClause :=
  entryMap.statement .permission "土地所有权人"
    (decode := entryMap.decodeExact "可以通过出让、出租等方式交由单位或者个人使用"
      "土地利用总体规划、城乡规划确定为工业、商业等经营性用途，并经依法登记的集体经营性建设用地，土地所有权人可以通过出让、出租等方式交由单位或者个人使用")
    (prerequisites := ["土地利用总体规划、城乡规划确定为工业、商业等经营性用途", "经依法登记的集体经营性建设用地"])

@[legal_model] def writingClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 63 "1"
    "并应当签订书面合同，载明土地界址、面积、动工期限、使用期限、土地用途、规划条件和双方其他权利义务。").literalModel
    "前述交易要求书面签约并列明七类内容。"
    "逐项核对签约及记载，缺项不直接判合同无效。" [.writing]

@[legal_model] def writingMap : LegalModel.EnumerationMapping writingClause :=
  writingClause.mapSingleExplicit "并应当签订书面合同，载明土地界址、面积、动工期限、使用期限、土地用途、规划条件和双方其他权利义务" [.writing]

@[norm_projection] def writingProjection : LegalModel.EnumerationProjection writingClause :=
  writingMap.statement .duty "土地所有权人"
    (decode := writingMap.decodeExact "应当签订书面合同，载明土地界址、面积、动工期限、使用期限、土地用途、规划条件和双方其他权利义务"
      "并应当签订书面合同，载明土地界址、面积、动工期限、使用期限、土地用途、规划条件和双方其他权利义务")
    (prerequisites := ["通过出让、出租等方式交由单位或者个人使用集体经营性建设用地"])

@[legal_model] def consentClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 63 "2"
    "前款规定的集体经营性建设用地出让、出租等，应当经本集体经济组织成员的村民会议三分之二以上成员或者三分之二以上村民代表的同意。").literalModel
    "前款出让、出租等须经成员或村民代表任一路至少三分之二同意。"
    "按各自全体人数独立计票，资格、会议程序另核，不合常理的计票留待查证。" [.consent]

@[legal_model] def consentMap : LegalModel.EnumerationMapping consentClause :=
  consentClause.mapSingleExplicit "前款规定的集体经营性建设用地出让、出租等，应当经本集体经济组织成员的村民会议三分之二以上成员或者三分之二以上村民代表的同意" [.consent]

@[norm_projection] def consentProjection : LegalModel.EnumerationProjection consentClause :=
  consentMap.statement .procedure "土地所有权人"
    (decode := consentMap.decodeExact "应当经本集体经济组织成员的村民会议三分之二以上成员或者三分之二以上村民代表的同意"
      "前款规定的集体经营性建设用地出让、出租等，应当经本集体经济组织成员的村民会议三分之二以上成员或者三分之二以上村民代表的同意")
    (prerequisites := ["集体经营性建设用地出让、出租等"])
    (quantityConstraint := some "三分之二以上成员或者三分之二以上村民代表")

@[legal_model] def dispositionClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 63 "3"
    "通过出让等方式取得的集体经营性建设用地使用权可以转让、互换、出资、赠与或者抵押，但法律、行政法规另有规定或者土地所有权人、土地使用权人签订的书面合同另有约定的除外。").literalModel
    "通过出让等方式取得的使用权原则上可以转让、互换、出资、赠与或抵押，两类另有规定或约定排除默认许可。"
    "逐一针对拟议处分审查，不推断例外内容或效力。" [.disposition]

@[legal_model] def dispositionMap : LegalModel.EnumerationMapping dispositionClause :=
  dispositionClause.mapSingleExplicit "通过出让等方式取得的集体经营性建设用地使用权可以转让、互换、出资、赠与或者抵押，但法律、行政法规另有规定或者土地所有权人、土地使用权人签订的书面合同另有约定的除外" [.disposition]

@[norm_projection] def dispositionProjection : LegalModel.EnumerationProjection dispositionClause :=
  dispositionMap.statement .permission "集体经营性建设用地使用权人"
    (decode := dispositionMap.decodeExact "可以转让、互换、出资、赠与或者抵押"
      "通过出让等方式取得的集体经营性建设用地使用权可以转让、互换、出资、赠与或者抵押，但法律、行政法规另有规定或者土地所有权人、土地使用权人签订的书面合同另有约定的除外")
    (prerequisites := ["通过出让等方式取得集体经营性建设用地使用权"])
    (exceptions := ["法律、行政法规另有规定", "土地所有权人、土地使用权人签订的书面合同另有约定"])

@[legal_model] def benchmarkClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 63 "4"
    "集体经营性建设用地的出租，集体建设用地使用权的出让及其最高年限、转让、互换、出资、赠与、抵押等，参照同类用途的国有建设用地执行。").literalModel
    "集体经营性建设用地出租及集体建设用地使用权出让、最高年限和流转等参照同类用途国有建设用地。"
    "两支范围不同，其他事项须另核，不推算具体最高年限。" [.benchmark]

@[legal_model] def benchmarkMap : LegalModel.EnumerationMapping benchmarkClause :=
  benchmarkClause.mapSingleExplicit "集体经营性建设用地的出租，集体建设用地使用权的出让及其最高年限、转让、互换、出资、赠与、抵押等，参照同类用途的国有建设用地执行" [.benchmark]

@[norm_projection] def benchmarkProjection : LegalModel.EnumerationProjection benchmarkClause :=
  benchmarkMap.statement .procedure "集体经营性建设用地出租、出让等当事人"
    (decode := benchmarkMap.decodeExact "参照同类用途的国有建设用地执行"
      "集体经营性建设用地的出租，集体建设用地使用权的出让及其最高年限、转让、互换、出资、赠与、抵押等，参照同类用途的国有建设用地执行")
    (prerequisites := ["集体经营性建设用地的出租，集体建设用地使用权的出让及其最高年限、转让、互换、出资、赠与、抵押等"])

@[legal_model] def rulemakerClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 63 "4"
    "具体办法由国务院制定。").literalModel
    "具体办法由国务院制定。"
    "仅识别制定机关，不判断具体办法内容。" [.rulemaker]

@[legal_model] def rulemakerMap : LegalModel.EnumerationMapping rulemakerClause :=
  rulemakerClause.mapSingleExplicit "具体办法由国务院制定" [.rulemaker]

@[norm_projection] def rulemakerProjection : LegalModel.EnumerationProjection rulemakerClause :=
  rulemakerMap.statement .authority "国务院"
    (decode := rulemakerMap.decodeExact "制定具体办法" "具体办法由国务院制定")

@[legal_model] def useClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 64 "1"
    "集体建设用地的使用者应当严格按照土地利用总体规划、城乡规划确定的用途使用土地。").literalModel
    "集体建设用地使用者须严格依两项规划确定的用途用地。"
    "核查实际用途是否违背任一规划，规划适用及冲突处理外置。" [.use]

@[legal_model] def useMap : LegalModel.EnumerationMapping useClause :=
  useClause.mapSingleExplicit "集体建设用地的使用者应当严格按照土地利用总体规划、城乡规划确定的用途使用土地" [.use]

@[norm_projection] def useProjection : LegalModel.EnumerationProjection useClause :=
  useMap.statement .duty "集体建设用地的使用者"
    (decode := useMap.decodeExact "严格按照土地利用总体规划、城乡规划确定的用途使用土地"
      "集体建设用地的使用者应当严格按照土地利用总体规划、城乡规划确定的用途使用土地")

@[legal_model] def worksClause : LegalModel (List Issue) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 65 "1"
    "在土地利用总体规划制定前已建的不符合土地利用总体规划确定的用途的建筑物、构筑物，不得重建、扩建。").literalModel
    "土地利用总体规划制定前已建且不符该规划用途的建筑物、构筑物禁止重建或扩建。"
    "仅审查本条禁令，不推导维修许可或拆除义务。" [.works]

@[legal_model] def worksMap : LegalModel.EnumerationMapping worksClause :=
  worksClause.mapSingleExplicit "在土地利用总体规划制定前已建的不符合土地利用总体规划确定的用途的建筑物、构筑物，不得重建、扩建" [.works]

@[norm_projection] def worksProjection : LegalModel.EnumerationProjection worksClause :=
  worksMap.statement .prohibition "建筑物、构筑物所有人"
    (decode := worksMap.decodeExact "不得重建、扩建"
      "在土地利用总体规划制定前已建的不符合土地利用总体规划确定的用途的建筑物、构筑物，不得重建、扩建")
    (prerequisites := ["在土地利用总体规划制定前已建的不符合土地利用总体规划确定的用途的建筑物、构筑物"])


/-- 在第63条第一款指定的宗地、主体及交付方式范围内核查规划与登记。 -/
@[legal_model] def eligibility : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ entryClause.reading with externalFacts := ["两项规划确定经营性用途", "依法登记"] },
    FactStatus.and⟩

@[legal_model] structure Instrument where
  signedWriting : FactStatus
  boundaries : FactStatus
  area : FactStatus
  startDeadline : FactStatus
  duration : FactStatus
  purpose : FactStatus
  planningConditions : FactStatus
  mutualTerms : FactStatus

@[legal_model] def contract : LegalModel (Instrument → FactStatus) :=
  ⟨{ writingClause.reading with externalFacts := ["书面合同签订及各记载事项"] },
    fun d => FactStatus.all [d.signedWriting, d.boundaries, d.area, d.startDeadline,
      d.duration, d.purpose, d.planningConditions, d.mutualTerms]⟩

/-- 一个表决渠道的全体人数与同意人数。没有记录留待核查，确认零票则填实数。 -/
@[legal_model] structure Count where
  total : Nat
  yes : Nat

@[legal_model] def tally : Option Count → FactStatus
  | none => .undetermined
  | some c =>
    if c.total = 0 ∨ c.total < c.yes then .undetermined
    else .ofBool (VotingThreshold.atLeastTwoThirds.meets c.yes c.total)

@[legal_model] def vote : LegalModel (Option Count → Option Count → FactStatus) :=
  ⟨{ consentClause.reading with externalFacts := ["成员全体人数与同意数", "村民代表全体人数与同意数"] },
    fun members representatives => (tally members).or (tally representatives)⟩

/-- 对第一款所述交易同时核查两款明定事项，不把要件审查当作合同效力裁判。 -/
@[legal_model] def transaction (planned registered : FactStatus) (d : Instrument)
    (members representatives : Option Count) : FactStatus :=
  (eligibility.expected planned registered).and
    ((vote.expected members representatives).and (contract.expected d))

/-- 第二款的“前款规定”对应第一款全部交易要件，表决不能替代登记或书面合同。 -/
@[legal_model] def transactionModel :
    LegalModel (FactStatus → FactStatus → Instrument → Option Count → Option Count → FactStatus) :=
  ⟨{ consentClause.reading with
      conclusion := "对前款交易合并审查规划、登记、书面合同和表决。"
      scopeNote := "限第一款所指主体、宗地和交付方式，只判断所列要件是否齐备。"
      supporting := [⟨LawSource.SourceText.inEdition ⟨"cn_07_006", "2019-08-26"⟩ 63 "1"
        "土地利用总体规划、城乡规划确定为工业、商业等经营性用途，并经依法登记的集体经营性建设用地，土地所有权人可以通过出让、出租等方式交由单位或者个人使用，并应当签订书面合同，载明土地界址、面积、动工期限、使用期限、土地用途、规划条件和双方其他权利义务。", .relatedProvision,
        "第一款规定交易范围、规划登记条件及书面合同要求。"⟩]
      externalFacts := eligibility.reading.externalFacts ++ contract.reading.externalFacts ++
        vote.reading.externalFacts },
    transaction⟩

/-- 第三款按本次拟议处分分别输入两类例外。否定仅表示不能援引默认许可。 -/
@[legal_model] def defaultPermission :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ dispositionClause.reading with
      externalFacts := ["通过出让等取得", "法律或行政法规另有规定", "所有权人与使用权人书面合同另有约定"] },
    fun acquired statutory written => acquired.and (statutory.or written).not⟩

/-- 第四款区分经营性用地出租与集体建设用地使用权事项，开放列举由外部核定。 -/
@[legal_model] def referenceApplies :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ benchmarkClause.reading with
      externalFacts := ["属于集体经营性建设用地", "事项为出租", "属于集体建设用地使用权出让、最高年限或流转等事项"] },
    fun commercial lease rightsMatter => (commercial.and lease).or rightsMatter⟩

/-- 在集体建设用地使用者范围内，输入分别为符合土地利用总体规划、城乡规划用途。 -/
@[legal_model] def useBreach : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ useClause.reading with externalFacts := ["实际使用符合土地利用总体规划", "实际使用符合城乡规划"] },
    fun land urban => (land.and urban).not⟩

/-- 既有建筑物或构筑物是否触及第65条禁令，第二参仅就土地利用总体规划用途。 -/
@[legal_model] def workBan :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ worksClause.reading with
      externalFacts := ["规划制定前已建", "建筑物或构筑物符合总体规划用途", "重建", "扩建"] },
    fun before conforms rebuild extend => (before.and conforms.not).and (rebuild.or extend)⟩

theorem tally_pass (c : Count) :
    tally (some c) = .established ↔
      0 < c.total ∧ c.yes ≤ c.total ∧ (2 * c.total + 2) / 3 ≤ c.yes := by
  simp only [tally]
  split
  · simp only [reduceCtorEq, false_iff]
    omega
  · change FactStatus.ofBool (decide (2 * c.total ≤ 3 * c.yes)) = _ ↔ _
    by_cases h : 2 * c.total ≤ 3 * c.yes <;> simp [h, FactStatus.ofBool] <;> omega

theorem tally_fail (c : Count) :
    tally (some c) = .negated ↔ 0 < c.total ∧ 3 * c.yes < 2 * c.total := by
  simp only [tally]
  split
  · simp only [reduceCtorEq, false_iff]
    omega
  · change FactStatus.ofBool (decide (2 * c.total ≤ 3 * c.yes)) = _ ↔ _
    by_cases h : 2 * c.total ≤ 3 * c.yes <;> simp [h, FactStatus.ofBool] <;> omega

/-- 无记录、零基数或同意票超过人数均不能认作已否决。 -/
theorem tally_pending (votes : Option Count) :
    tally votes = .undetermined ↔
      votes = none ∨ ∃ c, votes = some c ∧ (c.total = 0 ∨ c.total < c.yes) := by
  cases votes with
  | none => simp [tally]
  | some c =>
    simp only [tally, reduceCtorEq, false_or, Option.some.injEq, exists_eq_left']
    split <;> rename_i h
    · exact iff_of_true rfl h
    · rw [iff_false_intro h]
      cases VotingThreshold.atLeastTwoThirds.meets c.yes c.total <;> decide

theorem vote_routes (m r : Option Count) :
    (vote.expected m r = .established ↔ tally m = .established ∨ tally r = .established) ∧
    (vote.expected m r = .negated ↔ tally m = .negated ∧ tally r = .negated) :=
  ⟨FactStatus.or_eq_established_iff _ _, FactStatus.or_eq_negated_iff _ _⟩

theorem contract_complete (d : Instrument) :
    contract.expected d = .established ↔
      d.signedWriting = .established ∧ d.boundaries = .established ∧
      d.area = .established ∧ d.startDeadline = .established ∧
      d.duration = .established ∧ d.purpose = .established ∧
      d.planningConditions = .established ∧ d.mutualTerms = .established := by
  simp [contract, FactStatus.all, FactStatus.and_eq_established_iff]

theorem contract_missing (d : Instrument) :
    contract.expected d = .negated ↔
      d.signedWriting = .negated ∨ d.boundaries = .negated ∨
      d.area = .negated ∨ d.startDeadline = .negated ∨
      d.duration = .negated ∨ d.purpose = .negated ∨
      d.planningConditions = .negated ∨ d.mutualTerms = .negated := by
  simp [contract, FactStatus.all, FactStatus.and_eq_negated_iff]

theorem transaction_checks (p g : FactStatus) (d : Instrument) (m r : Option Count) :
    (transaction p g d m r = .established ↔
      (p = .established ∧ g = .established) ∧
      (tally m = .established ∨ tally r = .established) ∧ contract.expected d = .established) ∧
    (transaction p g d m r = .negated ↔
      (p = .negated ∨ g = .negated) ∨
      (tally m = .negated ∧ tally r = .negated) ∨ contract.expected d = .negated) := by
  simp only [transaction, eligibility, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, (vote_routes m r).1, (vote_routes m r).2, and_self]

theorem exceptions_control (a s w : FactStatus) :
    (defaultPermission.expected a s w = .established ↔
      a = .established ∧ s = .negated ∧ w = .negated) ∧
    (defaultPermission.expected a s w = .negated ↔
      a = .negated ∨ s = .established ∨ w = .established) := by
  cases a <;> cases s <;> cases w <;> decide

theorem reference_scope (c l r : FactStatus) :
    (referenceApplies.expected c l r = .established ↔
      (c = .established ∧ l = .established) ∨ r = .established) ∧
    (referenceApplies.expected c l r = .negated ↔
      (c = .negated ∨ l = .negated) ∧ r = .negated) := by
  cases c <;> cases l <;> cases r <;> decide

theorem breach_tests (l u : FactStatus) :
    (useBreach.expected l u = .established ↔ l = .negated ∨ u = .negated) ∧
    (useBreach.expected l u = .negated ↔ l = .established ∧ u = .established) := by
  cases l <;> cases u <;> decide

theorem ban_tests (b c r e : FactStatus) :
    (workBan.expected b c r e = .established ↔
      (b = .established ∧ c = .negated) ∧ (r = .established ∨ e = .established)) ∧
    (workBan.expected b c r e = .negated ↔
      (b = .negated ∨ c = .established) ∨ (r = .negated ∧ e = .negated)) := by
  simp [workBan, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

/-- 规划、登记和合同均满足时，任一渠道达标即可通过本模型的交易审查，但旧有不合规划建筑的扩建禁令仍独立成立。 -/
theorem consent_does_not_clear_extension (d : Instrument) (m r : Option Count)
    (hd : contract.expected d = .established)
    (hv : tally m = .established ∨ tally r = .established)
    (rebuild : FactStatus) :
    transaction .established .established d m r = .established ∧
    workBan.expected .established .negated rebuild .established = .established := by
  exact ⟨(transaction_checks _ _ _ _ _).1.mpr ⟨⟨rfl, rfl⟩, hv, hd⟩,
    (ban_tests _ _ _ _).1.mpr ⟨⟨rfl, rfl⟩, Or.inr rfl⟩⟩

/-- 即使另一渠道尚待补证，人数为三的倍数时恰达门槛与差一票产生不同结论。 -/
theorem one_vote_difference (k : Nat) (hk : 0 < k) :
    vote.expected (some ⟨3*k, 2*k⟩) none = .established ∧
    vote.expected (some ⟨3*k, 2*k-1⟩) none = .undetermined := by
  have h : tally (some ⟨3*k, 2*k-1⟩) = .negated :=
    (tally_fail _).mpr (by dsimp; omega)
  refine ⟨(vote_routes _ _).1.mpr (Or.inl ((tally_pass _).mpr (by dsimp; omega))), ?_⟩
  change (tally (some ⟨3*k, 2*k-1⟩)).or (tally none) = _
  rw [h]
  rfl

-- 成员恰达标或代表单独达标均可。5人中3票不能向下取整算通过。
example :
    let signedLease : Instrument :=
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established⟩
    transactionModel.expected .established .established signedLease (some ⟨6,4⟩) none = .established ∧
    workBan.expected .established .negated .undetermined .established = .established ∧
    transaction .established .established signedLease (some ⟨5,3⟩) (some ⟨3,2⟩) = .established ∧
    vote.expected (some ⟨5,3⟩) (some ⟨3,1⟩) = .negated ∧
    vote.expected (some ⟨6,3⟩) none = .undetermined ∧
    vote.expected (some ⟨0,0⟩) (some ⟨3,4⟩) = .undetermined := by decide

-- 缺动工期限与待核动工期限不同，缺少登记也不能靠高票补足。
example :
    let signedLease : Instrument :=
      ⟨.established, .established, .established, .established, .established,
        .established, .established, .established⟩
    transaction .established .established { signedLease with startDeadline := .negated }
      (some ⟨6,6⟩) none = .negated ∧
    transaction .established .established { signedLease with startDeadline := .undetermined }
      (some ⟨6,6⟩) none = .undetermined ∧
    transactionModel.expected .established .undetermined signedLease (some ⟨6,6⟩) none = .undetermined ∧
    transactionModel.expected .established .negated signedLease (some ⟨6,6⟩) none = .negated := by decide

-- 已确认的合同例外足以排除默认抵押许可，例外是否存在未核时不能放行。
example :
    defaultPermission.expected .established .negated .negated = .established ∧
    defaultPermission.expected .established .undetermined .established = .negated ∧
    defaultPermission.expected .established .negated .undetermined = .undetermined ∧
    referenceApplies.expected .negated .negated .established = .established ∧
    referenceApplies.expected .negated .established .negated = .negated := by decide

-- 城乡规划用途不符可触发第64条审查，不能替代第65条的总体规划不符。
example :
    useBreach.expected .established .negated = .established ∧
    workBan.expected .established .established .negated .established = .negated ∧
    workBan.expected .established .negated .negated .established = .established ∧
    workBan.expected .undetermined .negated .established .negated = .undetermined ∧
    workBan.expected .negated .negated .established .negated = .negated := by decide

end CnLaw.Semantics.Ecology.LandManagement.CollectiveUse
