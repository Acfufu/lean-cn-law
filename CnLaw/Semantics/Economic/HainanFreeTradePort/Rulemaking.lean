import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 海南自由贸易港法规的制定、备案、批准与过渡办法的制定期间

《中华人民共和国海南自由贸易港法》第10、56、57条，2021-06-10公布施行。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5249174/content.html
海南省人民政府关于海南自由贸易港正式启动全岛封关的通告第一项
https://www.sanya.gov.cn/sanyasite/hnzmghnzc/202512/18b3b4bb85e148de9884afce93cadb9e.shtml
日期采用已核公历 YYYYMMDD。未知日用 none。各项输出仅判断所列条件，
肯定不代表必须立法、已经生效或不存在其他法律障碍。
-/

namespace CnLaw.Semantics.HainanFreeTradePort.Rulemaking
open CnLaw CnLaw.Organization CnLaw.TemporalValidity CnLaw.Semantics.OrganizationAuthority

/-- 第57条只查本版施行起点。 -/
@[legal_model] def commenced : LegalModel (Option Day → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_062", "2021-06-10"⟩ (.ordinary 57) "1"
    "本法自公布之日起施行。")
    "公布当日即进入施行期间。"
    "主席令第八十五号公布日为2021年6月10日。这里只比较日期，不判断日内事件先后。"
    (fun date => match date with
      | none => .undetermined
      | some d => .ofBool (decide (20210610 ≤ d)))

theorem commencement_boundary (d : Nat) :
    (commenced.expected (some d) = .established ↔ 20210610 ≤ d) ∧
    (commenced.expected (some d) = .negated ↔ d < 20210610) ∧
    commenced.expected none = .undetermined := by
  by_cases h : 20210610 ≤ d <;> simp [commenced, LegalModel.literal, FactStatus.ofBool, h] <;> omega

/-- 第10条第1款。分别核对省人大或其常委会、依据、具体需要、上位规范要求、
贸易投资及相关管理事项、实施地域。按本法已施行的日期审查。 -/
@[legal_model] def regulation : LegalModel (Option Day → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_062", "2021-06-10"⟩ (.ordinary 10) "1"
    "海南省人民代表大会及其常务委员会可以根据本法，结合海南自由贸易港建设的具体情况和实际需要，遵循宪法规定和法律、行政法规的基本原则，就贸易、投资及相关管理活动制定法规（以下称海南自由贸易港法规），在海南自由贸易港范围内实施。")
    "仅就本款列明主体、依据、需要、原则、事项和地域判断可否援引授权。"
    "省人大与其常委会按实际制定机关核对。封关不是本款规定的终点。"
    (fun d maker basis needs principles matter territory =>
      .all [commenced.expected d, maker, basis, needs, principles, matter, territory])
    (externalFacts := ["结合建设具体情况和实际需要", "遵循宪法规定和法律、行政法规基本原则", "事项与实施范围"])

theorem regulation_conditions (d : Option Day) (a b c p m t : FactStatus) :
    (regulation.expected d a b c p m t = .established ↔
      commenced.expected d = .established ∧ a = .established ∧ b = .established ∧
      c = .established ∧ p = .established ∧ m = .established ∧ t = .established) ∧
    (regulation.expected d a b c p m t = .negated ↔
      commenced.expected d = .negated ∨ a = .negated ∨ b = .negated ∨ c = .negated ∨
      p = .negated ∨ m = .negated ∨ t = .negated) := by
  simp [regulation, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff]

/-- 第10条第2款。按机关查询报备记录。
后四项分别是变通法律、变通行政法规、已说明情况、已说明理由。 -/
@[legal_model] def filing : LegalModel ((OrgId → FactStatus) → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_062", "2021-06-10"⟩ (.ordinary 10) "2"
    "海南自由贸易港法规应当报送全国人民代表大会常务委员会和国务院备案；对法律或者行政法规的规定作变通规定的，应当说明变通的情况和理由。")
    "两处均须报备。任一变通均须说明变通情况和理由。"
    "核对已识别的海南自由贸易港法规。只检查备案及说明，不评价效力。"
    (fun filed law admin circumstances reasons =>
      ((filed npcscOrgId).and (filed stateCouncilOrgId)).and ((law.or admin).not.or (circumstances.and reasons)))
    (externalFacts := ["是否构成变通", "两处报送记录及说明的覆盖范围"])

theorem filing_conditions (f : OrgId → FactStatus) (l a c r : FactStatus) :
    (filing.expected f l a c r = .established ↔
      (f npcscOrgId = .established ∧ f stateCouncilOrgId = .established) ∧
      ((l = .negated ∧ a = .negated) ∨ (c = .established ∧ r = .established))) ∧
    (filing.expected f l a c r = .negated ↔
      (f npcscOrgId = .negated ∨ f stateCouncilOrgId = .negated) ∨
      ((l = .established ∨ a = .established) ∧ (c = .negated ∨ r = .negated))) := by
  simp [filing, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

/-- 第10条第3款。每类事项的批准指已在所查生效时点之前取得相应机关批准。 -/
@[legal_model] def approval : LegalModel (FactStatus → FactStatus →
    (OrgId → FactStatus) → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_062", "2021-06-10"⟩ (.ordinary 10) "3"
    "海南自由贸易港法规涉及依法应当由全国人民代表大会及其常务委员会制定法律或者由国务院制定行政法规事项的，应当分别报全国人民代表大会常务委员会或者国务院批准后生效。")
    "法律事项对应全国人大常委会，行政法规事项对应国务院，逐类检查批准前置条件。"
    "两类均不涉及时只表示本款无障碍。复合文本分事项检查，不判定能否分割生效。"
    (fun law admin prior =>
      (law.not.or (prior npcscOrgId)).and (admin.not.or (prior stateCouncilOrgId)))
    (externalFacts := ["依法应由哪一级立法", "批准机关、批准范围及时间先后"])

theorem approval_conditions (l a : FactStatus) (f : OrgId → FactStatus) :
    (approval.expected l a f = .established ↔
      (l = .negated ∨ f npcscOrgId = .established) ∧ (a = .negated ∨ f stateCouncilOrgId = .established)) ∧
    (approval.expected l a f = .negated ↔
      (l = .established ∧ f npcscOrgId = .negated) ∨ (a = .established ∧ f stateCouncilOrgId = .negated)) := by
  simp [approval, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_established_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

/-- 两处已报且无需变通说明，仍可能缺少法律事项所需的批准。 -/
theorem filing_cannot_replace_approval (c r a : FactStatus)
    (filed prior : OrgId → FactStatus)
    (hn : filed npcscOrgId = .established) (hs : filed stateCouncilOrgId = .established)
    (missing : prior npcscOrgId = .negated) :
    filing.expected filed .negated .negated c r = .established ∧
    approval.expected .established a prior = .negated :=
  ⟨(filing_conditions ..).1.mpr ⟨⟨hn, hs⟩, .inl ⟨rfl, rfl⟩⟩,
   (approval_conditions ..).2.mpr (.inl ⟨rfl, missing⟩)⟩

/-- 相同两机关的备案记录与批准记录须分别取证。 -/
@[legal_model] def recipients : LegalModel (List OrgId) :=
  filing.withExpected [npcscOrgId, stateCouncilOrgId]
    (conclusion := "报送备案的两机关为全国人民代表大会常务委员会和国务院。")

@[legal_model] def recipientTerms : LegalModel.EnumerationMapping recipients :=
  recipients.mapAtoms [("全国人民代表大会常务委员会", npcscOrgId), ("国务院", stateCouncilOrgId)]

@[legal_model, legal_organization_use] def recipientRef : OrganizationReferences recipientTerms :=
  ⟨fun id => some (.organization id)⟩

theorem filing_one_missing (f : OrgId → FactStatus) (l a c r : FactStatus)
    (missing : ∃ id ∈ recipients.expected, f id = .negated) :
    filing.expected f l a c r = .negated := by
  apply (filing_conditions ..).2.mpr
  left
  simpa [recipients, LegalModel.withExpected] using missing

/-- 第56条。施行当日的制定行为另核是否在本法施行后。
本法规定事项、法定主体、依本法原则、职责相符、过渡性具体办法及推动建设目的分别核实。 -/
@[legal_model] def transitional : LegalModel (Option Day → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_062", "2021-06-10"⟩ (.ordinary 56) "1"
    "对本法规定的事项，在本法施行后，海南自由贸易港全岛封关运作前，国务院及其有关部门和海南省可以根据本法规定的原则，按照职责分工，制定过渡性的具体办法，推动海南自由贸易港建设。")
    "过渡性具体办法的制定授权受施行与封关两端限制，并须符合事项、主体、原则、分工和目的。"
    "只查制定时点。依海南省政府通告第一项，自2025年12月18日起全岛封关。"
    (fun date afterStart matter maker principles remit temporary purpose =>
      let withinPeriod : FactStatus := match date with
        | none => .undetermined
        | some d => if d ≥ 20251218 then .negated
          else if d = 20210610 then afterStart else commenced.expected (some d)
      .all [withinPeriod, matter, maker, principles, remit, temporary, purpose])
    (externalFacts := ["制定日及施行当日先后", "国务院、其有关部门或海南省的职责分工", "措施性质及目的"])

theorem transition_conditions (d : Nat) (h m a p r t g : FactStatus) :
    (transitional.expected (some d) h m a p r t g = .established ↔
      ((20210610 < d ∨ (d = 20210610 ∧ h = .established)) ∧ d < 20251218) ∧
      m = .established ∧ a = .established ∧ p = .established ∧ r = .established ∧
      t = .established ∧ g = .established) ∧
    (transitional.expected (some d) h m a p r t g = .negated ↔
      (d < 20210610 ∨ (d = 20210610 ∧ h = .negated) ∨ d ≥ 20251218) ∨
      m = .negated ∨ a = .negated ∨ p = .negated ∨ r = .negated ∨
      t = .negated ∨ g = .negated) := by
  simp only [transitional, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff]
  split
  · rename_i hd
    simp [hd, Nat.not_lt.mpr hd]
  · rename_i hd
    split
    · subst d
      simp
    · rename_i he
      simp [hd, he, Nat.lt_of_not_ge hd, (commencement_boundary d).1,
        (commencement_boundary d).2.1, show 20210610 ≤ d ↔ 20210610 < d from ⟨fun le => Nat.lt_of_le_of_ne le (Ne.symm he), Nat.le_of_lt⟩]

theorem transition_missing_date (h m a p r t g : FactStatus) :
    (transitional.expected none h m a p r t g = .undetermined ↔
      m ≠ .negated ∧ a ≠ .negated ∧ p ≠ .negated ∧ r ≠ .negated ∧
      t ≠ .negated ∧ g ≠ .negated) ∧
    (transitional.expected none h m a p r t g = .negated ↔
      m = .negated ∨ a = .negated ∨ p = .negated ∨ r = .negated ∨
      t = .negated ∨ g = .negated) := by
  simp [transitional, LegalModel.literal, FactStatus.all_eq_undetermined_iff,
    FactStatus.all_eq_negated_iff, eq_comm (a := FactStatus.negated)]

/-- 封关后即便其他情况未核也排除第56条路径，第10条仍可在自身条件齐备时援引。 -/
theorem closure_separates_powers (d : Nat) (hd : 20251218 ≤ d)
    (h m a p r t g : FactStatus) :
    transitional.expected (some d) h m a p r t g = .negated ∧
    regulation.expected (some d) .established .established .established
      .established .established .established = .established := by
  exact ⟨(transition_conditions ..).2.mpr (.inl (.inr (.inr hd))),
    (regulation_conditions ..).1.mpr
      ⟨(commencement_boundary d).1.mpr (by omega), rfl, rfl, rfl, rfl, rfl, rfl⟩⟩

example : filing.expected (fun id => if id = stateCouncilOrgId then .established else .negated)
    .negated .negated .established .established = .negated := by decide
example : filing.expected (fun _ => .established) .negated .established
    .established .negated = .negated := by decide
example : filing.expected (fun _ => .established) .negated .undetermined
    .established .negated = .undetermined := by decide
example : approval.expected .negated .established
    (fun id => if id = npcscOrgId then .established else .negated) = .negated := by decide
example : approval.expected .established .established
    (fun id => if id = npcscOrgId then .established else .undetermined) =
    .undetermined := by decide
example : approval.expected .established .established (fun _ => .established) =
    .established := by decide
example : transitional.expected (some 20210610) .established .established .established
    .established .established .established .established = .established := by decide
example : transitional.expected (some 20210610) .undetermined .established .established
    .established .established .established .established = .undetermined := by decide
example : transitional.expected (some 20251217) .undetermined .established .established
    .established .established .established .established = .established := by decide
example : transitional.expected (some 20251218) .established .established .established
    .established .established .established .established = .negated := by decide

/-- 五款各自的审查对象，逐一沿用相应可执行模型的法源与解释。 -/
@[legal_model, legal_non_action] inductive Question where
  | localPower | filingDuties | priorApproval | temporaryPower | effectiveDate
  deriving DecidableEq

@[legal_model] def regulationClause : LegalModel (List Question) :=
  regulation.withExpected [.localPower]

@[legal_model] def regulationMap : LegalModel.EnumerationMapping regulationClause :=
  regulationClause.mapSingleExplicit "海南省人民代表大会及其常务委员会可以根据本法，结合海南自由贸易港建设的具体情况和实际需要，遵循宪法规定和法律、行政法规的基本原则，就贸易、投资及相关管理活动制定法规（以下称海南自由贸易港法规），在海南自由贸易港范围内实施" [.localPower]

@[norm_projection] def regulationProjection : LegalModel.EnumerationProjection regulationClause :=
  regulationMap.statement .authority "海南省人民代表大会及其常务委员会"
    (decode := regulationMap.decodeWrapped "海南省人民代表大会及其常务委员会可以")
    (prerequisites := ["根据本法", "结合海南自由贸易港建设的具体情况和实际需要", "遵循宪法规定和法律、行政法规的基本原则"])
    (territorialScope := some "海南自由贸易港范围内")
    (variants := [((fun _ => "就一切事项制定法规"), none)])
    (wrongActors := ["海南省人民政府"])

@[legal_model] def filingClause : LegalModel (List Question) :=
  filing.withExpected [.filingDuties]

@[legal_model] def filingMap : LegalModel.EnumerationMapping filingClause :=
  filingClause.mapSingleExplicit "海南自由贸易港法规应当报送全国人民代表大会常务委员会和国务院备案；对法律或者行政法规的规定作变通规定的，应当说明变通的情况和理由" [.filingDuties]

@[norm_projection] def filingProjection : LegalModel.EnumerationProjection filingClause :=
  filingMap.statement .duty "海南省人民代表大会及其常务委员会"
    (decode := filingMap.decodeExact
      "将海南自由贸易港法规报送全国人民代表大会常务委员会和国务院备案；对法律或者行政法规的规定作变通规定的，应当说明变通的情况和理由"
      "海南自由贸易港法规应当报送全国人民代表大会常务委员会和国务院备案；对法律或者行政法规的规定作变通规定的，应当说明变通的情况和理由")
    (prerequisites := ["对法律或者行政法规的规定作变通规定的，应当说明变通的情况和理由"])
    (variants := [((fun _ => "将海南自由贸易港法规报送国务院备案"), none)])
    (wrongActors := ["海南省人民政府"])

@[legal_model] def approvalClause : LegalModel (List Question) :=
  approval.withExpected [.priorApproval]

@[legal_model] def approvalMap : LegalModel.EnumerationMapping approvalClause :=
  approvalClause.mapSingleExplicit "海南自由贸易港法规涉及依法应当由全国人民代表大会及其常务委员会制定法律或者由国务院制定行政法规事项的，应当分别报全国人民代表大会常务委员会或者国务院批准后生效" [.priorApproval]

@[norm_projection] def approvalProjection : LegalModel.EnumerationProjection approvalClause :=
  approvalMap.statement .procedure "海南省人民代表大会及其常务委员会"
    (prerequisites := ["涉及依法应当由全国人民代表大会及其常务委员会制定法律或者由国务院制定行政法规事项"])
    (variants := [((fun _ => "备案后生效"), none)])
    (wrongActors := ["海南省人民政府"])

@[legal_model] def transitionalClause : LegalModel (List Question) :=
  transitional.withExpected [.temporaryPower]

@[legal_model] def transitionalMap : LegalModel.EnumerationMapping transitionalClause :=
  transitionalClause.mapSingleExplicit "对本法规定的事项，在本法施行后，海南自由贸易港全岛封关运作前，国务院及其有关部门和海南省可以根据本法规定的原则，按照职责分工，制定过渡性的具体办法，推动海南自由贸易港建设" [.temporaryPower]

@[norm_projection] def transitionalProjection : LegalModel.EnumerationProjection transitionalClause :=
  transitionalMap.statement .authority "国务院及其有关部门和海南省"
    (decode := transitionalMap.decodeWrapped "对本法规定的事项，在本法施行后，海南自由贸易港全岛封关运作前，国务院及其有关部门和海南省可以")
    (prerequisites := ["本法施行后，海南自由贸易港全岛封关运作前"])
    (variants := [((fun _ => "全岛封关运作后制定过渡性的具体办法"), none)])
    (wrongActors := ["海南省人民政府"])

@[legal_model] def commencedClause : LegalModel (List Question) :=
  commenced.withExpected [.effectiveDate]

@[legal_model] def commencedMap : LegalModel.EnumerationMapping commencedClause :=
  commencedClause.mapSingleExplicit "本法自公布之日起施行" [.effectiveDate]

@[norm_projection] def commencedProjection : LegalModel.EnumerationProjection commencedClause :=
  commencedMap.statement .effect "本法"
    (decode := commencedMap.decodeWrapped "本法")
    (proceduralTiming := some "公布之日")
    (variants := [((fun _ => "自公布次日起施行"), none)])
    (wrongActors := ["海南省人民政府"])

-- 五个改写均不在对应款的词表内。拒绝解码与已识别主体不符是两类不同的负控。
example : regulationProjection.decode "就一切事项制定法规" = none := by decide +kernel
example : filingProjection.decode "将海南自由贸易港法规报送国务院备案" = none := by decide +kernel
example : approvalProjection.decode "备案后生效" = none := by decide +kernel
example : transitionalProjection.decode "全岛封关运作后制定过渡性的具体办法" = none := by decide +kernel
example : commencedProjection.decode "自公布次日起施行" = none := by decide +kernel

end CnLaw.Semantics.HainanFreeTradePort.Rulemaking
