import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Shared.FixedFine
import CnLaw.Semantics.Social.EmploymentPromotion.Services

/-!
# 中华人民共和国就业促进法（cn_06_019）第64、65条职业中介责任
2008-01-01 施行，采用 2015-04-24 修正施行文本。
https://www.gjxfj.gov.cn/2015-04/24/c_139960051.htm

每次核对同一主体、行为及其违法所得。分别报告两条的依据，不合并金额。
第64条先按两种解释分别查证照，再查特别规定与实际行为。
第65条区分中介和服务对象。只评价法条规定的通常后果。
-/
namespace CnLaw.Semantics.EmploymentPromotion.AgencySanctions
open CnLaw CnLaw.Organization FactStatus

/-- 许可和登记均取行为时合法有效状态。申请不等于获准。
擅营须有实际职业中介活动，不包含对证照组合的预判。 -/
@[legal_model] structure Practice where
  registered : FactStatus
  licensed : FactStatus
  unauthorizedActivity : FactStatus
  foreignInvestment : FactStatus
  overseasPlacement : FactStatus
  foreignRule : FactStatus
  overseasRule : FactStatus

/-- bothMissing 选双缺说，另一读法沿用第40条一般禁令的未兼备标准。 -/
@[legal_model] def credentialGap (bothMissing : Bool) (r l : FactStatus) : FactStatus :=
  if bothMissing then r.not.and l.not else Services.barred.expected r l

@[legal_model] def readings : LegalModel
    (Interpretation.Candidate (FactStatus × FactStatus) ×
     Interpretation.Candidate (FactStatus × FactStatus)) :=
  ⟨{ source := EqualRecruitment.family.source .v2015 64 "1"
       "违反本法规定，未经许可和登记，擅自从事职业中介活动的，由劳动行政部门或者其他主管部门依法予以关闭；有违法所得的，没收违法所得，并处一万元以上五万元以下的罚款。"
     supporting := [Services.barred.asRelatedSupport "第40条第3款的一般禁令。"]
     methods := [.literal, .systematic]
     conclusion := "检验证照未兼备与两者均无两种解释能否区分。"
     scopeNote := "只比较证照事实明确的情形，不选定处罚解释。"
     externalFacts := ["执业时登记和许可的效力。"] },
   ({ id := "eitherAbsent"
      provisionId := "cn_06_019/2015-04-24/64/1"
      methods := [.systematic]
      basis := { kind := .statutoryText, sourceTitle := "就业促进法第40条第3款及第64条" }
      status := .unverified
      applies := fun x => x.1 ≠ undetermined ∧ x.2 ≠ undetermined
      holds := fun x => credentialGap false x.1 x.2 = established },
    { id := "bothAbsent"
      provisionId := "cn_06_019/2015-04-24/64/1"
      methods := [.literal]
      basis := { kind := .statutoryText, sourceTitle := "就业促进法第64条" }
      status := .unverified
      applies := fun x => x.1 ≠ undetermined ∧ x.2 ≠ undetermined
      holds := fun x => credentialGap true x.1 x.2 = established })⟩

theorem single_gap :
    Interpretation.DisagreeOn (fun x => readings.expected.1.applies x ∧ readings.expected.2.applies x)
      readings.expected.1.holds readings.expected.2.holds := by
  exact ⟨(established, negated), ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩,
    Or.inl ⟨rfl, by intro h; cases h⟩⟩

@[legal_model] def closureRule : LegalModel (Bool → Practice → FactStatus) :=
  ⟨{ source := readings.reading.source
     supporting := [Services.ordinary.asRelatedSupport "第40条第4款就具体事项转致。",
       Services.barred.asRelatedSupport "一般准入规则。"]
     methods := [.literal, .systematic]
     conclusion := "擅营且满足相应证照缺失标准时，由劳动行政部门或者其他主管部门依法关闭。"
     scopeNote := "不另要求合法机构资格。特别规定适用或待查时暂不判断证照缺失。"
     assumptions := ["按指定解释核对违反本法的擅营，单缺一项须并列查看两说。"]
     externalFacts := ["登记、许可、擅营事实，两类机构属性与各自覆盖本事项的国家特别规定。"] },
   fun bothMissing f => f.unauthorizedActivity.and
     (Services.ordinary.expected f.foreignInvestment f.overseasPlacement f.foreignRule
       f.overseasRule (credentialGap bothMissing f.registered f.licensed))⟩

theorem closure_iff (b : Bool) (f : Practice) :
    closureRule.expected b f = established ↔
      f.unauthorizedActivity = established ∧
      (f.foreignInvestment = negated ∨ f.foreignRule = negated) ∧
      (f.overseasPlacement = negated ∨ f.overseasRule = negated) ∧
      (if b then f.registered = negated ∧ f.licensed = negated
       else f.registered = negated ∨ f.licensed = negated) := by
  simp only [closureRule, and_eq_established_iff, Services.ordinary, or_eq_negated_iff,
    and_eq_negated_iff, credentialGap]
  split <;> cases b <;>
    simp_all [Services.barred_iff, and_eq_established_iff, not_eq_established_iff] <;> grind

theorem closure_excluded (b : Bool) (f : Practice) :
    closureRule.expected b f = negated ↔
      f.unauthorizedActivity = negated ∨
      ((f.foreignInvestment = negated ∨ f.foreignRule = negated) ∧
       (f.overseasPlacement = negated ∨ f.overseasRule = negated)) ∧
      (if b then f.registered = established ∨ f.licensed = established
       else f.registered = established ∧ f.licensed = established) := by
  simp only [closureRule, and_eq_negated_iff, Services.ordinary, or_eq_negated_iff,
    credentialGap]
  split <;> cases b <;>
    simp_all [Services.barred, not_eq_negated_iff, and_eq_established_iff, and_eq_negated_iff] <;> grind

theorem referral_pending (b : Bool) (f : Practice)
    (h : (f.foreignInvestment ≠ negated ∧ f.foreignRule ≠ negated) ∨
         (f.overseasPlacement ≠ negated ∧ f.overseasRule ≠ negated)) :
    closureRule.expected b f =
      if f.unauthorizedActivity = negated then negated else undetermined := by
  simp only [closureRule, Services.ordinary, or_eq_negated_iff, and_eq_negated_iff]
  rw [ite_eq_right (by grind)]
  cases f.unauthorizedActivity <;> rfl

/-- 只计一说肯定而另一说否定，未定不算否定。 -/
theorem opposite_orders (f : Practice) :
    (closureRule.expected false f = established ∧ closureRule.expected true f = negated) ↔
    f.unauthorizedActivity = established ∧
    (f.foreignInvestment = negated ∨ f.foreignRule = negated) ∧
    (f.overseasPlacement = negated ∨ f.overseasRule = negated) ∧
    ((f.registered = established ∧ f.licensed = negated) ∨
     (f.registered = negated ∧ f.licensed = established)) := by
  rw [closure_iff, closure_excluded]
  simp only [Bool.false_eq_true, ↓reduceIte]
  grind

/-- 在同次服务中核查用人单位证照。末三项的客体均为职业中介许可证。 -/
@[legal_model] structure Conduct where
  agency : FactStatus
  falseInfo : FactStatus
  servedEmployer : FactStatus
  employerLacksCredentials : FactStatus
  forgery : FactStatus
  alteration : FactStatus
  transfer : FactStatus

@[legal_model] def correctionRule : LegalModel (Conduct → FactStatus) :=
  ⟨{ source := EqualRecruitment.family.source .v2015 65 "1"
       "违反本法规定，职业中介机构提供虚假就业信息，为无合法证照的用人单位提供职业中介服务，伪造、涂改、转让职业中介许可证的，由劳动行政部门或者其他主管部门责令改正；有违法所得的，没收违法所得，并处一万元以上五万元以下的罚款；情节严重的，吊销职业中介许可证。"
     methods := [.literal, .systematic]
     conclusion := "职业中介机构实施任一列明违法行为，由劳动行政部门或者其他主管部门责令改正。"
     assumptions := ["按本法第41条前三项的分列结构择一，许可证三种行为也各自足够。"]
     scopeNote := "只查本条列举行为。扣证、收押金本身不触发本条。不添加拒不改正前提。"
     externalFacts := ["机构身份、提供虚假就业信息、向同一无合法证照用人单位提供职业中介服务和各项许可证行为。"] },
   fun c => c.agency.and (c.falseInfo.or ((c.servedEmployer.and c.employerLacksCredentials).or
     (c.forgery.or (c.alteration.or c.transfer))))⟩

theorem correction_iff (c : Conduct) :
    correctionRule.expected c = established ↔ c.agency = established ∧
      (c.falseInfo = established ∨
       (c.servedEmployer = established ∧ c.employerLacksCredentials = established) ∨
       c.forgery = established ∨ c.alteration = established ∨ c.transfer = established) := by
  simp only [correctionRule, and_eq_established_iff, or_eq_established_iff]

theorem correction_excluded (c : Conduct) :
    correctionRule.expected c = negated ↔ c.agency = negated ∨
      (c.falseInfo = negated ∧
       (c.servedEmployer = negated ∨ c.employerLacksCredentials = negated) ∧
       c.forgery = negated ∧ c.alteration = negated ∧ c.transfer = negated) := by
  simp only [correctionRule, and_eq_negated_iff, or_eq_negated_iff]

/-- 没收并罚作为不可拆选的一组后果。金额未知不妨碍判断所得存在。
拟罚金额按分，零表示拟省略罚款。 -/
@[legal_model] structure Recovery where
  confiscateAndFine : FactStatus
  proposal : Option FixedFine.Result
  deriving DecidableEq, Repr

@[legal_model] def recoveryRule : LegalModel (FactStatus → FactStatus → Nat → Recovery) :=
  ⟨{ source := closureRule.reading.source
     supporting := [correctionRule.asRelatedSupport "两条均规定有违法所得的没收并处同一幅度罚款。"]
     methods := [.literal]
     conclusion := "本条基础行为成立且有对应违法所得，没收违法所得并处一万元以上五万元以下罚款。"
     scopeNote := "每条单独核验。只判断通常幅度，不决定没收数额、实际罚额或处罚竞合。"
     externalFacts := ["本条前段判断、该行为的违法所得是否存在、罚款方案（分）。"] },
   fun ground gain fen =>
     let duty := ground.and gain
     ⟨duty, if duty = established then some (FixedFine.inspect (.band false 10000 50000) fen)
            else none⟩⟩

@[legal_model] def agencyRecovery : LegalModel (Conduct → FactStatus → Nat → Recovery) :=
  ⟨{ source := correctionRule.reading.source
     methods := [.literal, .systematic]
     conclusion := "第65条所列行为有违法所得的，没收违法所得，并处一万元以上五万元以下罚款。"
     scopeNote := "按分核验通常罚款幅度。无需等待实际改正或严重情节认定。"
     externalFacts := ["机构身份和行为、该行为有无违法所得、拟罚金额（分）。"] },
   fun c gain fen => recoveryRule.expected (correctionRule.expected c) gain fen⟩

@[legal_model] def revocationRule : LegalModel (Conduct → FactStatus → FactStatus) :=
  ⟨{ source := correctionRule.reading.source
     methods := [.literal]
     conclusion := "第65条列明违法行为情节严重的，吊销职业中介许可证。"
     scopeNote := "与所得条件分开。实际有无可吊销的有效证件及其归属另核。"
     externalFacts := ["机构身份及行为、该行为的严重程度。"] },
   fun c serious => (correctionRule.expected c).and serious⟩

theorem recovery_cases (ground gain : FactStatus) (n : Nat) :
    let r := recoveryRule.expected ground gain n
    (r.confiscateAndFine = established ↔ ground = established ∧ gain = established) ∧
    (r.confiscateAndFine = negated ↔ ground = negated ∨ gain = negated) ∧
    (r.proposal = none ↔ r.confiscateAndFine ≠ established) ∧
    (r.proposal = some .requiredButOmitted ↔ r.confiscateAndFine = established ∧ n = 0) ∧
    (r.proposal = some .below ↔ r.confiscateAndFine = established ∧ 0 < n ∧ n < 1000000) ∧
    (r.proposal = some .within ↔ r.confiscateAndFine = established ∧ 1000000 ≤ n ∧ n ≤ 5000000) ∧
    (r.proposal = some .above ↔ r.confiscateAndFine = established ∧ 5000000 < n) := by
  refine ⟨and_eq_established_iff _ _, and_eq_negated_iff _ _, ?_⟩
  by_cases h : ground.and gain = established
  · simp [recoveryRule, h, FixedFine.inspect] <;> (repeat' split) <;> simp_all <;> omega
  · simp [recoveryRule, h]

theorem agency_recovery_cases (c : Conduct) (g : FactStatus) (n : Nat) :
    agencyRecovery.expected c g n =
      ⟨(correctionRule.expected c).and g,
       if correctionRule.expected c = established ∧ g = established then
         some (FixedFine.inspect (.band false 10000 50000) n)
       else none⟩ := by
  simp only [agencyRecovery, recoveryRule, and_eq_established_iff]

private theorem within_iff (ground g : FactStatus) (n : Nat) :
    (recoveryRule.expected ground g n).proposal = some .within ↔
      ground = established ∧ g = established ∧ 1000000 ≤ n ∧ n ≤ 5000000 := by
  have h := recovery_cases ground g n
  rw [h.2.2.2.2.2.1, h.1, and_assoc]

theorem practice_fine (b : Bool) (f : Practice) (g : FactStatus) (n : Nat) :
    (recoveryRule.expected (closureRule.expected b f) g n).proposal = some .within ↔
      closureRule.expected b f = established ∧ g = established ∧
      1000000 ≤ n ∧ n ≤ 5000000 := by
  exact within_iff _ _ _

theorem agency_consequences (c : Conduct) (g s : FactStatus) (n : Nat) :
    ((recoveryRule.expected (correctionRule.expected c) g n).proposal = some .within ↔
      correctionRule.expected c = established ∧ g = established ∧
      1000000 ≤ n ∧ n ≤ 5000000) ∧
    (revocationRule.expected c s = established ↔
      correctionRule.expected c = established ∧ s = established) ∧
    (revocationRule.expected c s = negated ↔
      correctionRule.expected c = negated ∨ s = negated) := by
  refine ⟨?_, and_eq_established_iff _ _, and_eq_negated_iff _ _⟩
  exact within_iff _ _ _

/-- 第65条两种后果一项成立、另一项明确排除。待核不足以排除。 -/
theorem separate_sanctions (c : Conduct) (g s : FactStatus) (n : Nat) :
    let duty := (agencyRecovery.expected c g n).confiscateAndFine
    let revoke := revocationRule.expected c s
    ((duty = established ∧ revoke = negated) ↔
      correctionRule.expected c = established ∧ g = established ∧ s = negated) ∧
    ((duty = negated ∧ revoke = established) ↔
      correctionRule.expected c = established ∧ g = negated ∧ s = established) := by
  simp only [agency_recovery_cases, revocationRule, and_eq_established_iff, and_eq_negated_iff]
  grind

/-- 一项已证时，其余行为未查清不阻断改正。严重与所得可独立待定。 -/
theorem alteration_alone (c : Conduct) (ha : c.agency = established)
    (ht : c.alteration = established) (g s : FactStatus) (n : Nat) :
    correctionRule.expected c = established ∧
    (recoveryRule.expected (correctionRule.expected c) g n).confiscateAndFine = g ∧
    revocationRule.expected c s = s := by
  have h := (correction_iff c).2 ⟨ha, .inr (.inr (.inr (.inl ht)))⟩
  simp [revocationRule, recoveryRule, h, established_and]

example :
    let f : Practice := ⟨negated, undetermined, established, negated, negated, undetermined, undetermined⟩
    closureRule.expected false f = established ∧
    closureRule.expected true f = undetermined ∧
    closureRule.expected true { f with registered := established } = negated := by decide

example (k : Nat) :
    let f : Practice := ⟨established, negated, established, negated, negated, undetermined, undetermined⟩
    Services.sequenceTest.expected (some k) (some (k+1)) = established ∧
    closureRule.expected false f = established ∧ closureRule.expected true f = negated ∧
    closureRule.expected false { f with unauthorizedActivity := negated } = negated :=
  ⟨(Services.request_insufficient k negated).1, rfl, rfl, rfl⟩

example :
    let f : Practice := ⟨negated, negated, established, established, negated, negated, negated⟩
    closureRule.expected true f = established ∧
    closureRule.expected true { f with foreignRule := established } = undetermined ∧
    closureRule.expected false { f with foreignRule := undetermined } = undetermined := by decide

example :
    let c : Conduct := ⟨established, negated, established, negated, negated, negated, negated⟩
    correctionRule.expected c = negated ∧
    correctionRule.expected { c with employerLacksCredentials := undetermined } = undetermined ∧
    correctionRule.expected { c with employerLacksCredentials := established } = established ∧
    correctionRule.expected { c with agency := undetermined, transfer := established } = undetermined := by decide

example :
    let c : Conduct := ⟨established, negated, negated, negated, negated, established, negated⟩
    let check := agencyRecovery.expected c
    check negated 1000000 = ⟨negated, none⟩ ∧ revocationRule.expected c established = established ∧
    check undetermined 1000000 = ⟨undetermined, none⟩ ∧ revocationRule.expected c negated = negated ∧
    check established 5000001 = ⟨established, some .above⟩ ∧
    check established 0 = ⟨established, some .requiredButOmitted⟩ ∧
    check established 1000000 = ⟨established, some .within⟩ ∧
    revocationRule.expected c undetermined = undetermined := by decide

/-- 同一机构提供虚假就业信息且有对应所得，只改变严重程度。 -/
example :
    let c : Conduct := ⟨established, established, negated, negated, negated, negated, negated⟩
    let outcomes := fun s => ((agencyRecovery.expected c established 5000000).confiscateAndFine,
                              revocationRule.expected c s)
    outcomes negated = (established, negated) ∧
    outcomes undetermined = (established, undetermined) ∧
    outcomes established = (established, established) := by decide

example :
    [0, 999999, 1000000, 1000001, 4999999, 5000000, 5000001].map
      (fun n => (recoveryRule.expected established established n).proposal) =
    [some .requiredButOmitted, some .below, some .within, some .within,
     some .within, some .within, some .above] := by decide

/-! 第64、65条按分号对照。抽取记录 i_97 的主体标签补有“单位或个人”，
仅复现机器标签，原文未列这几个字。i_98 的前提列表只供对照，择一见 correctionRule。 -/
@[legal_model, legal_non_action] inductive PenaltyClause where
  | practiceGround
  | conductGround
  | proceedsClause
  | seriousClause
  deriving DecidableEq, Repr

@[legal_model] def art64Clauses : LegalModel (List PenaltyClause) :=
  closureRule.reading.source.literalModel "擅自执业的关闭及有违法所得时的没收并罚。"
    "第64条两段，证照解释另核。" [.practiceGround, .proceedsClause]

@[legal_model] def art64Terms : LegalModel.EnumerationMapping art64Clauses :=
  art64Clauses.mapAtoms [
    ("违反本法规定，未经许可和登记，擅自从事职业中介活动的，由劳动行政部门或者其他主管部门依法予以关闭", .practiceGround),
    ("有违法所得的，没收违法所得，并处一万元以上五万元以下的罚款", .proceedsClause)]

@[norm_projection] def art64Projection : LegalModel.EnumerationProjection art64Clauses :=
  art64Terms.statement .penalty "未经许可和登记，擅自从事职业中介活动的单位或个人"
    (decode := art64Terms.decodeHeadTail "；" "违反本法规定，未经许可和登记，擅自从事职业中介活动的，" "")
    (prerequisites := ["违反本法规定", "未经许可和登记", "擅自从事职业中介活动"])
    (quantityConstraint := some "一万元以上五万元以下")
    (variants := [(fun t => t.replace "依法予以关闭" "责令改正", none),
                  (fun t => t.replace "并处" "可以并处", none),
                  (fun t => t.replace "一万元以上" "超过一万元", none)])

@[legal_model] def art65Clauses : LegalModel (List PenaltyClause) :=
  correctionRule.reading.source.literalModel "责令改正、所得处理及严重情节吊证。"
    "第65条三段，分别核对所得与情节。" [.conductGround, .proceedsClause, .seriousClause]

@[legal_model] def art65Terms : LegalModel.EnumerationMapping art65Clauses :=
  art65Clauses.mapAtoms [
    ("违反本法规定，职业中介机构提供虚假就业信息，为无合法证照的用人单位提供职业中介服务，伪造、涂改、转让职业中介许可证的，由劳动行政部门或者其他主管部门责令改正", .conductGround),
    ("有违法所得的，没收违法所得，并处一万元以上五万元以下的罚款", .proceedsClause),
    ("情节严重的，吊销职业中介许可证", .seriousClause)]

@[norm_projection] def art65Projection : LegalModel.EnumerationProjection art65Clauses :=
  art65Terms.statement .penalty "职业中介机构"
    (decode := art65Terms.decodeHeadTail "；"
      "违反本法规定，职业中介机构提供虚假就业信息，为无合法证照的用人单位提供职业中介服务，伪造、涂改、转让职业中介许可证的，" "")
    (prerequisites := ["违反本法规定", "提供虚假就业信息", "为无合法证照的用人单位提供职业中介服务", "伪造、涂改、转让职业中介许可证"])
    (quantityConstraint := some "一万元以上五万元以下")
    (variants := [(fun t => t.replace "责令改正" "依法予以关闭", none),
                  (fun t => t.replace "有违法所得" "拒不改正", none),
                  (fun t => t.replace "情节严重" "有违法所得且情节严重", none),
                  (fun t => t.replace "五万元以下" "不足五万元", none)])

/-- 同一主体两项基础行为均已核定，只有改正项的违法所得已查明。 -/
example :
    let f : Practice := ⟨negated, negated, established, negated, negated, undetermined, undetermined⟩
    let c : Conduct := ⟨established, established, negated, negated, negated, negated, negated⟩
    closureRule.expected true f = established ∧ correctionRule.expected c = established ∧
    recoveryRule.expected (closureRule.expected true f) undetermined 1000000 =
      ⟨undetermined, none⟩ ∧
    agencyRecovery.expected c established 1000000 =
      ⟨established, some .within⟩ := by decide

end CnLaw.Semantics.EmploymentPromotion.AgencySanctions
