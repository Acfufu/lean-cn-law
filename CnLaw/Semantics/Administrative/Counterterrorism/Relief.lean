import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国反恐怖主义法》第75、78条 伤亡待遇与财产救济
2016-01-01 施行，仅使用 2018-04-27 修正施行文本。
https://www.miit.gov.cn/jgsj/zfs/fl/art/2022/art_2c79fa5f17834377afffd4cc359392bf.html

同一事件、同一受影响主体，逐项查询。归因仅就所查损害核定。
否定只排除本项触发。未查清事实不作为反证，不推定各给付可累加。
-/
namespace CnLaw.Semantics.Counterterrorism.Relief
open CnLaw CnLaw.Organization

@[legal_source] def casualtyText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_060", "2018-04-27"⟩ (.ordinary 75) "1" "对因履行反恐怖主义工作职责或者协助、配合有关部门开展反恐怖主义工作导致伤残或者死亡的人员，按照国家有关规定给予相应的待遇。"

@[legal_source] def propertyText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_060", "2018-04-27"⟩ (.ordinary 78) "1" "公安机关、国家安全机关、中国人民解放军、中国人民武装警察部队因履行反恐怖主义职责的紧急需要，根据国家有关规定，可以征用单位和个人的财产。任务完成后应当及时归还或者恢复原状，并依照规定支付相应费用；造成损失的，应当补偿。"

@[legal_source] def damageText : LawSource.SourceText :=
  .inEdition ⟨"cn_04_060", "2018-04-27"⟩ (.ordinary 78) "2" "因开展反恐怖主义工作对有关单位和个人的合法权益造成损害的，应当依法给予赔偿、补偿。有关单位和个人有权依法请求赔偿、补偿。"

-- 第75条的权利主体是待遇对象。第78条第一款的权限与三项后果分别核验。
@[legal_model, legal_non_action] inductive Interest where
  | benefit | power | restitution | fee | lossCompensation | claim
  deriving DecidableEq

@[legal_model] def benefits : LegalModel (List Interest) :=
  casualtyText.literalModel "伤残或死亡人员的相应待遇。" "按国家有关规定，未指定给付人。"
    [.benefit]

@[legal_model] def benefitsMapping : LegalModel.EnumerationMapping benefits :=
  benefits.mapSingleExplicit "对因履行反恐怖主义工作职责或者协助、配合有关部门开展反恐怖主义工作导致伤残或者死亡的人员，按照国家有关规定给予相应的待遇。" [.benefit]

-- 精确解码对未登记的事项改写返回 none。原事项可解码时，错置主体应明确不符。
@[norm_projection] def benefitsProjection : LegalModel.EnumerationProjection benefits :=
  benefitsMapping.statement .right "因履行反恐怖主义工作职责或者协助、配合有关部门开展反恐怖主义工作导致伤残或者死亡的人员"
    (decode := benefitsMapping.decodeExact "按照国家有关规定给予相应的待遇"
      casualtyText.quotation)
    (prerequisites := ["因履行反恐怖主义工作职责或者协助、配合有关部门开展反恐怖主义工作导致伤残或者死亡"])
    (variants := [(fun _ => "仅对死亡人员给予待遇", none)])
    (wrongActors := ["有关部门"])

@[legal_model] def effects : LegalModel (List Interest) :=
  propertyText.literalModel "征用权限及归还或恢复、付费、补偿。" "权限为可以，后三项依各自条件为应当。"
    [.power, .restitution, .fee, .lossCompensation]

@[legal_model] def effectsMapping : LegalModel.EnumerationMapping effects :=
  effects.mapSingleExplicit "公安机关、国家安全机关、中国人民解放军、中国人民武装警察部队因履行反恐怖主义职责的紧急需要，根据国家有关规定，可以征用单位和个人的财产。任务完成后应当及时归还或者恢复原状，并依照规定支付相应费用；造成损失的，应当补偿。" [.power, .restitution, .fee, .lossCompensation]

@[norm_projection] def effectsProjection : LegalModel.EnumerationProjection effects :=
  effectsMapping.statement .authority "公安机关、国家安全机关、中国人民解放军、中国人民武装警察部队"
    (decode := effectsMapping.decodeExact "可以征用单位和个人的财产；任务完成后应当及时归还或者恢复原状，并依照规定支付相应费用；造成损失的，应当补偿"
      propertyText.quotation)
    (prerequisites := ["因履行反恐怖主义职责的紧急需要", "根据国家有关规定"])
    (variants := [(fun _ => "可以征用单位和个人的财产；任务完成后应当及时归还并且恢复原状，并依照规定支付相应费用；造成损失的，应当补偿", none)])
    (wrongActors := ["有关单位和个人"])

@[legal_model] def claims : LegalModel (List Interest) :=
  damageText.literalModel "有关单位和个人依法请求赔偿、补偿的权利。" "同款第一句给付义务另行核对。"
    [.claim]

@[legal_model] def claimsMapping : LegalModel.EnumerationMapping claims :=
  claims.mapSingleExplicit "因开展反恐怖主义工作对有关单位和个人的合法权益造成损害的，应当依法给予赔偿、补偿。有关单位和个人有权依法请求赔偿、补偿。" [.claim]

@[norm_projection] def claimsProjection : LegalModel.EnumerationProjection claims :=
  claimsMapping.statement .right "有关单位和个人"
    (decode := claimsMapping.decodeExact "有权依法请求赔偿、补偿"
      damageText.quotation)
    (prerequisites := ["因开展反恐怖主义工作对有关单位和个人的合法权益造成损害"])
    (variants := [(fun _ => "仅有权依法请求补偿", none)])
    (wrongActors := ["公安机关"])

/-- 同一人员、同一次结果。因果事实指所查履职或协助、配合与该结果的联系。 -/
@[legal_model] structure Injury where
  duty : FactStatus
  assistance : FactStatus
  disability : FactStatus
  death : FactStatus
  caused : FactStatus

@[legal_model] def treatment : LegalModel (Injury → FactStatus) :=
  casualtyText.literalModel "按国家有关规定给予相应待遇。"
    "仅判断待遇对象，不确定待遇项目或金额。"
    (fun i => ((i.duty.or i.assistance).and (i.disability.or i.death)).and i.caused)
    (externalFacts := ["履职或协助、配合有关部门", "伤残或死亡", "因果关系"])

theorem treatment_iff (i : Injury) :
    treatment.expected i = .established ↔
      ((i.duty = .established ∨ i.assistance = .established) ∧
        (i.disability = .established ∨ i.death = .established)) ∧
      i.caused = .established := by
  simp [treatment, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem treatment_excluded_iff (i : Injury) :
    treatment.expected i = .negated ↔
      ((i.duty = .negated ∧ i.assistance = .negated) ∨
        (i.disability = .negated ∧ i.death = .negated)) ∨ i.caused = .negated := by
  simp [treatment, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem assistance_pending_cause (d fatal : FactStatus) :
    treatment.expected ⟨d, .established, .established, fatal, .undetermined⟩ =
      .undetermined := by
  cases d <;> cases fatal <;> rfl

/-- 限同一单位或个人的财产。实际征用与本款授权分开查明。 -/
@[legal_model] structure Taking where
  listedBody : FactStatus
  urgentDutyNeed : FactStatus
  nationalRules : FactStatus
  taken : FactStatus
  completed : FactStatus
  resultingLoss : FactStatus

@[legal_model] def authority : LegalModel (Taking → FactStatus) :=
  propertyText.literalModel "列举机关可以征用，不要求实际行使。"
    "只核本款授权。"
    (fun t => (t.listedBody.and t.urgentDutyNeed).and t.nationalRules)
    (externalFacts := ["属于首句四类主体之一", "因履职紧急需要", "根据国家有关规定"])

theorem authority_iff (t : Taking) :
    authority.expected t = .established ↔
      (t.listedBody = .established ∧ t.urgentDutyNeed = .established) ∧
        t.nationalRules = .established := by
  simp [authority, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff]

theorem authority_excluded_iff (t : Taking) :
    authority.expected t = .negated ↔
      (t.listedBody = .negated ∨ t.urgentDutyNeed = .negated) ∨
        t.nationalRules = .negated := by
  simp [authority, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff]

@[legal_model] def settlement : LegalModel (Taking → FactStatus) :=
  propertyText.literalModel "任务完成后及时归还或者恢复原状，并依规定付费。"
    "只查本款征用事实已经发生的情形。无损失也须结算。"
    (fun t => t.taken.and t.completed)
    (externalFacts := ["本款征用事实", "任务完成"])

@[legal_model] def indemnity : LegalModel (Taking → FactStatus) :=
  propertyText.literalModel "征用造成损失应当补偿。"
    "核验损失补偿事由，不推定给付到期日。"
    (fun t => t.taken.and t.resultingLoss)
    (externalFacts := ["本款征用事实", "征用造成损失"])

theorem settlement_iff (t : Taking) :
    settlement.expected t = .established ↔
      t.taken = .established ∧ t.completed = .established :=
  FactStatus.and_eq_established_iff _ _

theorem indemnity_iff (t : Taking) :
    indemnity.expected t = .established ↔
      t.taken = .established ∧ t.resultingLoss = .established :=
  FactStatus.and_eq_established_iff _ _

/-- 已知征用后，结算与致损补偿的触发状态可以不同，包括任一待定。 -/
theorem distinct_triggers (t : Taking) (h : t.taken = .established) :
    settlement.expected t = t.completed ∧ indemnity.expected t = t.resultingLoss := by
  change t.taken.and t.completed = _ ∧ t.taken.and t.resultingLoss = _
  simp [h, FactStatus.established_and]

/-- 只在核验已触发义务时认定漏项。付费按规定核定，不附加天数。 -/
@[legal_model] def settlementBreach :
    LegalModel (Taking → FactStatus → FactStatus → FactStatus → FactStatus) :=
  propertyText.literalModel "未及时归还且未及时恢复原状，或未依规定支付相应费用。"
    "只查任务完成后结算义务的违反，不涵盖损失补偿履行。"
    (fun t returned restored paid =>
      (settlement.expected t).and (((returned.or restored).and paid).not))
    (externalFacts := ["及时归还", "及时恢复原状", "依规定支付相应费用"])

theorem breach_iff (t : Taking) (r s p : FactStatus) :
    settlementBreach.expected t r s p = .established ↔
      (t.taken = .established ∧ t.completed = .established) ∧
      ((r = .negated ∧ s = .negated) ∨ p = .negated) := by
  change (settlement.expected t).and _ = _ ↔ _
  rw [FactStatus.and_eq_established_iff, settlement_iff]
  rw [FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff]

theorem breach_excluded_iff (t : Taking) (r s p : FactStatus) :
    settlementBreach.expected t r s p = .negated ↔
      (t.taken = .negated ∨ t.completed = .negated) ∨
      ((r = .established ∨ s = .established) ∧ p = .established) := by
  change (t.taken.and t.completed).and _ = _ ↔ _
  rw [FactStatus.and_eq_negated_iff, FactStatus.and_eq_negated_iff]
  rw [FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

theorem restoration_suffices (t : Taking) (r : FactStatus) :
    settlementBreach.expected t r .established .established = .negated := by
  change (settlement.expected t).and _ = _
  cases settlement.expected t <;> cases r <;> rfl

/-- 同一有关单位或个人的同一项权益。损害、权益合法性与工作归因分别认定。 -/
@[legal_model] structure Harm where
  lawfulInterest : FactStatus
  damaged : FactStatus
  workCaused : FactStatus

@[legal_model] def redress : LegalModel (Harm → FactStatus) :=
  damageText.literalModel "因开展工作损害合法权益，应当依法给予赔偿、补偿。"
    "给付义务不以已经提出请求为触发条件。"
    (fun h => (h.lawfulInterest.and h.damaged).and h.workCaused)
    (externalFacts := ["合法权益", "损害", "开展工作与该损害之间的因果关系"])

theorem redress_iff (h : Harm) :
    redress.expected h = .established ↔
      (h.lawfulInterest = .established ∧ h.damaged = .established) ∧
        h.workCaused = .established := by
  simp [redress, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff]

theorem redress_excluded_iff (h : Harm) :
    redress.expected h = .negated ↔
      (h.lawfulInterest = .negated ∨ h.damaged = .negated) ∨ h.workCaused = .negated := by
  simp [redress, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff]

/-- 先按投影的利益项判断依据，再按状态筛选。对单位查询时，人员身份路径不成立。 -/
@[legal_model] def ground : LegalModel (Injury → Taking → Harm → Interest → FactStatus) :=
  damageText.literalModel "有关单位和个人可依法请求赔偿、补偿，并列查询同一事件的其他依据。"
    "请求权依本款前句受损条件判断，不以成立征用或符合伤亡待遇为前提。"
    (fun i t h item => match item with
      | .benefit => treatment.expected i
      | .power => authority.expected t
      | .restitution | .fee => settlement.expected t
      | .lossCompensation => indemnity.expected t
      | .claim => redress.expected h)
    (supporting := [⟨casualtyText, .relatedProvision, "人员待遇"⟩,
                    ⟨propertyText, .relatedProvision, "征用和后续义务"⟩])

@[legal_model] def lookup :
    LegalModel (Injury → Taking → Harm → FactStatus → List Interest) :=
  damageText.literalModel "按成立、待定或排除列出各依据。"
    "保留并存依据，未决定竞合、赔偿与补偿的选择或给付数额。"
    (fun i t h status =>
      (benefits.expected ++ effects.expected ++ claims.expected).filter
        (fun item => decide (ground.expected i t h item = status)))
    (supporting := [⟨casualtyText, .relatedProvision, "伤亡待遇"⟩,
                    ⟨propertyText, .relatedProvision, "征用事项"⟩])

theorem lookup_iff (i : Injury) (t : Taking) (h : Harm) (s : FactStatus) (k : Interest) :
    k ∈ lookup.expected i t h s ↔ ground.expected i t h k = s := by
  have mem : k ∈ benefits.expected ++ effects.expected ++ claims.expected := by
    cases k <;> decide
  change k ∈ List.filter _ _ ↔ _
  rw [List.mem_filter]
  simp only [mem, true_and, decide_eq_true_eq]

/-- 费用和返还共用任务完成节点。即使授权待核，也不把征用损失作为付费前提。 -/
theorem property_queries (i : Injury) (t : Taking) (h : Harm) (s : FactStatus) :
    (.power ∈ lookup.expected i t h s ↔
      (t.listedBody.and t.urgentDutyNeed).and t.nationalRules = s) ∧
    (.restitution ∈ lookup.expected i t h s ↔ t.taken.and t.completed = s) ∧
    (.fee ∈ lookup.expected i t h s ↔ t.taken.and t.completed = s) ∧
    (.lossCompensation ∈ lookup.expected i t h s ↔ t.taken.and t.resultingLoss = s) :=
  ⟨lookup_iff i t h s .power, lookup_iff i t h s .restitution,
   lookup_iff i t h s .fee, lookup_iff i t h s .lossCompensation⟩

theorem benefit_query (i : Injury) (t : Taking) (h : Harm) (s : FactStatus) :
    .benefit ∈ lookup.expected i t h s ↔
      ((i.duty.or i.assistance).and (i.disability.or i.death)).and i.caused = s :=
  lookup_iff i t h s .benefit

theorem claim_iff (i : Injury) (t : Taking) (h : Harm) (s : FactStatus) :
    .claim ∈ lookup.expected i t h s ↔ redress.expected h = s :=
  lookup_iff i t h s .claim

theorem concurrent_grounds (i : Injury) (t : Taking) (h : Harm) :
    (.benefit ∈ lookup.expected i t h .established ∧
      .claim ∈ lookup.expected i t h .established) ↔
      (((i.duty = .established ∨ i.assistance = .established) ∧
        (i.disability = .established ∨ i.death = .established)) ∧
        i.caused = .established) ∧
      ((h.lawfulInterest = .established ∧ h.damaged = .established) ∧
        h.workCaused = .established) := by
  rw [claim_iff, benefit_query]
  exact and_congr (treatment_iff i) (redress_iff h)

theorem no_taking (i : Injury) (t : Taking) (h : Harm) (ht : t.taken = .negated) :
    .fee ∈ lookup.expected i t h .negated ∧
    .restitution ∈ lookup.expected i t h .negated ∧
    .lossCompensation ∈ lookup.expected i t h .negated ∧
    .claim ∈ lookup.expected i t h (redress.expected h) := by
  simp only [lookup_iff]
  change t.taken.and t.completed = _ ∧ t.taken.and t.completed = _ ∧
    t.taken.and t.resultingLoss = _ ∧ redress.expected h = _
  simp [ht, FactStatus.negated_and]

-- 同一征用已致损，任务尚未完成。只确认补偿事由，未决定何时付款。
example :
    lookup.expected ⟨.negated, .negated, .negated, .negated, .negated⟩
      ⟨.established, .established, .established, .established, .negated, .established⟩
      ⟨.established, .established, .established⟩ .established =
        [.power, .lossCompensation, .claim] := by decide

-- 协助致残，征用后任务完成但无征用损失。另一项合法权益损害的归因尚待查明。
example :
    lookup.expected ⟨.negated, .established, .established, .negated, .established⟩
      ⟨.established, .established, .undetermined, .established, .established, .negated⟩
      ⟨.established, .established, .undetermined⟩ .established =
        [.benefit, .restitution, .fee] := by decide

example :
    lookup.expected ⟨.negated, .established, .established, .negated, .established⟩
      ⟨.established, .established, .undetermined, .established, .established, .negated⟩
      ⟨.established, .established, .undetermined⟩ .undetermined =
        [.power, .claim] := by decide

-- 没有伤残或死亡，也没有征用，仍可有合法权益受损请求权。
example :
    lookup.expected ⟨.established, .negated, .negated, .negated, .undetermined⟩
      ⟨.established, .negated, .established, .negated, .undetermined, .undetermined⟩
      ⟨.established, .established, .established⟩ .established = [.claim] := by decide

-- 及时归还不能代替付费。只有付费已查清而恢复原状待查时，不能认定违反。
example :
    settlementBreach.expected
      ⟨.established, .established, .established, .established, .established, .negated⟩
      .established .negated .negated = .established := by decide

example :
    settlementBreach.expected
      ⟨.established, .established, .established, .established, .established, .negated⟩
      .negated .undetermined .established = .undetermined := by decide

end CnLaw.Semantics.Counterterrorism.Relief
