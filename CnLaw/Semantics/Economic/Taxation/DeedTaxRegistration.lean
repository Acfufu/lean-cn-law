import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 契税的纳税义务发生日、登记查验与登记前退税
《中华人民共和国契税法》2020-08-11 通过，2021-09-01 施行。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193053/content.html

第九条只处理普通权属转移合同和同性质凭证。特殊时点与其他退税依据另核。
-/

namespace CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration
open CnLaw CnLaw.Organization

/-- 两个输入只填经确认适用的依据所对应的日期。日期冲突时不自行设定优先级。 -/
@[legal_model] def accrual :
    LegalModel (Option Nat → Option Nat → Option Nat) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 9, "1"⟩,
       "契税的纳税义务发生时间，为纳税人签订土地、房屋权属转移合同的当日，或者纳税人取得其他具有土地、房屋权属转移合同性质凭证的当日。"⟩
     methods := [.literal]
     conclusion := "按适用路径取签约或取得同性质凭证当日。两路径均有确证时仅输出共同日期。"
     scopeNote := "限适用依据已核清的普通交易。无日期、路径待查或日期冲突均不作日期结论。"
     externalFacts := ["适用依据及其性质、签订合同和取得凭证的日期。尚未核清适用路径时两项均留空。"] },
   fun contract voucher => match contract, voucher with
     | some c, some v => if c = v then some c else none
     | some c, none => some c
     | none, v => v⟩

theorem single_basis (day : Nat) :
    accrual.expected (some day) none = some day ∧
    accrual.expected none (some day) = some day := by
  exact ⟨rfl, rfl⟩

theorem shared_date (c v d : Nat) :
    accrual.expected (some c) (some v) = some d ↔ c = d ∧ v = d := by
  by_cases h : c = v
  · subst v
    simp [accrual]
  · simp [accrual, h]
    omega

theorem conflict_no_priority (c v : Nat) (h : c ≠ v) :
    accrual.expected (some c) (some v) = none ∧
    accrual.expected (some v) (some c) = none := by
  simp [accrual, h, Ne.symm h]

@[legal_model] def beforeEntry : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 10, "1"⟩,
       "纳税人应当在依法办理土地、房屋权属登记手续前申报缴纳契税。"⟩
     methods := [.literal]
     conclusion := "以申报和缴纳中的较晚时刻核对两者是否都在办理登记手续前完成。"
     scopeNote := "限须申报缴纳且办理登记的情形。两个输入分别为最后完成时刻和办理登记手续时刻。"
     externalFacts := ["同一标尺上两项均完成的较晚时刻、依法办理登记手续时刻，证据不足时留空。"] },
   fun complete entry => match complete, entry with
     | some t, some e => if t < e then .established else .negated
     | _, _ => .undetermined⟩

theorem both_before (filing payment entry : Nat) :
    beforeEntry.expected (some (max filing payment)) (some entry) = .established ↔
      filing < entry ∧ payment < entry := by
  simp only [beforeEntry]
  split <;> simp <;> omega

theorem one_at_entry (a b : Nat) :
    beforeEntry.expected (some (max a b)) (some b) = .negated ∧
    beforeEntry.expected (some (max a b)) (some a) = .negated := by
  simp only [beforeEntry]
  constructor <;> split <;> first | rfl | omega

theorem missing_precision (t : Nat) :
    beforeEntry.expected none (some t) = .undetermined ∧
    beforeEntry.expected (some t) none = .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 在办理登记的场景下，查验是否完成与是否应当拒办分别核验。 -/
@[legal_model] structure RegistryResult where
  checkedEvidence : FactStatus
  mustRefuse : FactStatus

@[legal_model] def registry :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → RegistryResult) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 11, "1"⟩,
       "纳税人办理纳税事宜后，税务机关应当开具契税完税凭证。纳税人办理土地、房屋权属登记，不动产登记机构应当查验契税完税、减免税凭证或者有关信息。未按照规定缴纳契税的，不动产登记机构不予办理土地、房屋权属登记。"⟩
     methods := [.literal]
     conclusion := "登记机构查验适用的凭证或有关信息，未按规定缴纳契税须拒办。"
     scopeNote := "只核登记机构的义务。查验与依法履行纳税义务分立，不推出准予登记。"
     externalFacts := ["是否已分别查验适用的完税凭证、减免税凭证、有关信息，是否已按规定缴纳契税（含依法减免的处理）。"] },
   fun paidProof reliefProof information compliance =>
     ⟨paidProof.or (reliefProof.or information), compliance.not⟩⟩

theorem checked_iff (p r i c : FactStatus) :
    (registry.expected p r i c).checkedEvidence = .established ↔
      p = .established ∨ r = .established ∨ i = .established := by
  simp only [registry]
  cases p <;> cases r <;> cases i <;> decide

theorem refusal_iff (p r i c : FactStatus) :
    (registry.expected p r i c).mustRefuse = .established ↔ c = .negated := by
  simp only [registry]
  cases c <;> decide

theorem information_reveals_shortfall :
    (registry.expected .negated .negated .established .negated).checkedEvidence = .established ∧
    (registry.expected .negated .negated .established .negated).mustRefuse = .established := by
  exact ⟨rfl, rfl⟩

theorem relief_and_unresolved_compliance :
    (registry.expected .negated .established .negated .undetermined).checkedEvidence = .established ∧
    (registry.expected .negated .established .negated .undetermined).mustRefuse = .undetermined := by
  exact ⟨rfl, rfl⟩

@[legal_auxiliary "三值析取成立的充要条件"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 同一权属转移合同或同性质凭证的四种事由。 -/
@[legal_model] structure Grounds where
  neverEffective : FactStatus
  invalid : FactStatus
  revoked : FactStatus
  terminated : FactStatus

@[legal_model] structure RefundResult where
  mayApply : FactStatus
  processApplication : FactStatus

@[legal_model] def refund :
    LegalModel (FactStatus → FactStatus → Grounds → FactStatus → RefundResult) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 12, "1"⟩,
       "在依法办理土地、房屋权属登记前，权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除的，纳税人可以向税务机关申请退还已缴纳的税款，税务机关应当依法办理。"⟩
     methods := [.literal]
     conclusion := "登记前发生任一规定事由且存在已缴税款时可申请退还，提出该申请后税务机关应当依法办理。"
     scopeNote := "仅核本条路径，不排除其他退税依据，不判断实际退付。"
     externalFacts := ["相关事由是否在依法办理登记前发生、可供退还的已缴税款、同一合同或凭证的法律状态和实际申请事实。"] },
   fun prior paid g filed =>
     let ground := (g.neverEffective.or g.invalid).or (g.revoked.or g.terminated)
     let eligible := prior.and (paid.and ground)
     ⟨eligible, eligible.and filed⟩⟩

theorem application_iff (b p f : FactStatus) (g : Grounds) :
    (refund.expected b p g f).mayApply = .established ↔
      b = .established ∧ p = .established ∧
      ((g.neverEffective = .established ∨ g.invalid = .established) ∨
       (g.revoked = .established ∨ g.terminated = .established)) := by
  simp only [refund, FactStatus.and_eq_established_iff, either]

theorem processing_iff (b p f : FactStatus) (g : Grounds) :
    (refund.expected b p g f).processApplication = .established ↔
      (refund.expected b p g f).mayApply = .established ∧ f = .established := by
  exact FactStatus.and_eq_established_iff _ _

theorem termination_before_filing :
    let g : Grounds := ⟨.negated, .negated, .negated, .established⟩
    (refund.expected .established .established g .negated).mayApply = .established ∧
    (refund.expected .established .established g .negated).processApplication = .negated := by
  exact ⟨rfl, rfl⟩

theorem registration_boundary :
    let g : Grounds := ⟨.negated, .negated, .established, .negated⟩
    (refund.expected .negated .established g .established).mayApply = .negated ∧
    (refund.expected .undetermined .established g .established).mayApply = .undetermined := by
  exact ⟨rfl, rfl⟩

theorem no_payment (g : Grounds) (f : FactStatus) :
    (refund.expected .established .negated g f).mayApply = .negated := by
  rfl

/-! ## 逐条机器核验投影（第9–12条） -/

@[legal_model, legal_non_action] inductive DeedTaxRegNormClause where
  | art9p1AccrualTime
  | art10p1DeclareAndPayBeforeReg
  | art11p1TaxCertificate
  | art11p1RegistryCheck
  | art11p1RegistryRefusal
  | art12p1RefundApplicationRight
  | art12p1TaxAuthorityProcessRefund
  deriving DecidableEq, Repr

@[legal_model] def art9p1Model : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 9) "1"
    "契税的纳税义务发生时间，为纳税人签订土地、房屋权属转移合同的当日，或者纳税人取得其他具有土地、房屋权属转移合同性质凭证的当日。").literalModel
    "第9条界定契税纳税义务发生时间。"
    "仅核对第9条第1款。"
    [.art9p1AccrualTime]

@[legal_model] def art9p1Mapping : LegalModel.EnumerationMapping art9p1Model :=
  art9p1Model.mapSingleExplicit
    "契税的纳税义务发生时间，为纳税人签订土地、房屋权属转移合同的当日，或者纳税人取得其他具有土地、房屋权属转移合同性质凭证的当日"
    [.art9p1AccrualTime]

-- 说明：条文“为纳税人签订……”中的“为”系判断系词，纳税人为签约/取证的积极行为主体，上游定义记录忠实。
@[norm_projection] def art9p1Projection : LegalModel.EnumerationProjection art9p1Model :=
  art9p1Mapping.statement .composition "纳税人"
    (decode := art9p1Mapping.decodeExact
      "契税的纳税义务发生时间为签订土地、房屋权属转移合同的当日，或者取得其他具有土地、房屋权属转移合同性质凭证的当日"
      "契税的纳税义务发生时间，为纳税人签订土地、房屋权属转移合同的当日，或者纳税人取得其他具有土地、房屋权属转移合同性质凭证的当日")
    (territorialScope := some "契税纳税义务发生时间的确定")
    (proceduralTiming := some "签订土地、房屋权属转移合同的当日，或者取得其他具有土地、房屋权属转移合同性质凭证的当日")

@[legal_model] def art10p1Model : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 10) "1"
    "纳税人应当在依法办理土地、房屋权属登记手续前申报缴纳契税。").literalModel
    "第10条规定纳税人在办理权属登记手续前申报缴纳契税的义务。"
    "仅核对第10条第1款。"
    [.art10p1DeclareAndPayBeforeReg]

@[legal_model] def art10p1Mapping : LegalModel.EnumerationMapping art10p1Model :=
  art10p1Model.mapSingleExplicit "纳税人应当在依法办理土地、房屋权属登记手续前申报缴纳契税"
    [.art10p1DeclareAndPayBeforeReg]

@[norm_projection] def art10p1Projection : LegalModel.EnumerationProjection art10p1Model :=
  art10p1Mapping.statement .duty "纳税人"
    (decode := art10p1Mapping.decodeExact
      "申报缴纳契税"
      "纳税人应当在依法办理土地、房屋权属登记手续前申报缴纳契税")
    (prerequisites := ["在依法办理土地、房屋权属登记手续前"])
    (proceduralTiming := some "办理权属登记手续前")

@[legal_model] def art11p1FullTextModel : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 11) "1"
    "纳税人办理纳税事宜后，税务机关应当开具契税完税凭证。纳税人办理土地、房屋权属登记，不动产登记机构应当查验契税完税、减免税凭证或者有关信息。未按照规定缴纳契税的，不动产登记机构不予办理土地、房屋权属登记。").literalModel
    "第11条整款三句逐字映射。"
    "覆盖第11条第1款完税凭证开具、登记查验与未缴拒办三句。"
    [.art11p1TaxCertificate, .art11p1RegistryCheck, .art11p1RegistryRefusal]

@[legal_model] def art11p1FullTextMapping : LegalModel.EnumerationMapping art11p1FullTextModel :=
  art11p1FullTextModel.mapAtoms
    [ ("纳税人办理纳税事宜后，税务机关应当开具契税完税凭证。", .art11p1TaxCertificate)
    , ("纳税人办理土地、房屋权属登记，不动产登记机构应当查验契税完税、减免税凭证或者有关信息。", .art11p1RegistryCheck)
    , ("未按照规定缴纳契税的，不动产登记机构不予办理土地、房屋权属登记。", .art11p1RegistryRefusal) ]

@[legal_model] def art11p1Sent1Model : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 11) "1"
    "纳税人办理纳税事宜后，税务机关应当开具契税完税凭证。").literalModel
    "第11条第1句规定税务机关开具契税完税凭证的义务。"
    "仅核对第11条第1句。"
    [.art11p1TaxCertificate]

@[legal_model] def art11p1Sent1Mapping : LegalModel.EnumerationMapping art11p1Sent1Model :=
  art11p1Sent1Model.mapSingleExplicit "纳税人办理纳税事宜后，税务机关应当开具契税完税凭证"
    [.art11p1TaxCertificate]

@[norm_projection] def art11p1Sent1Projection : LegalModel.EnumerationProjection art11p1Sent1Model :=
  art11p1Sent1Mapping.statement .duty "税务机关"
    (decode := art11p1Sent1Mapping.decodeExact
      "开具契税完税凭证"
      "纳税人办理纳税事宜后，税务机关应当开具契税完税凭证")
    (prerequisites := ["纳税人办理纳税事宜后"])

@[legal_model] def art11p1Sent2Model : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 11) "1"
    "纳税人办理土地、房屋权属登记，不动产登记机构应当查验契税完税、减免税凭证或者有关信息。").literalModel
    "第11条第2句规定不动产登记机构查验完税、减免税凭证或有关信息的义务。"
    "仅核对第11条第2句。"
    [.art11p1RegistryCheck]

@[legal_model] def art11p1Sent2Mapping : LegalModel.EnumerationMapping art11p1Sent2Model :=
  art11p1Sent2Model.mapSingleExplicit
    "纳税人办理土地、房屋权属登记，不动产登记机构应当查验契税完税、减免税凭证或者有关信息"
    [.art11p1RegistryCheck]

@[norm_projection] def art11p1Sent2Projection : LegalModel.EnumerationProjection art11p1Sent2Model :=
  art11p1Sent2Mapping.statement .duty "不动产登记机构"
    (decode := art11p1Sent2Mapping.decodeExact
      "查验契税完税、减免税凭证或者有关信息"
      "纳税人办理土地、房屋权属登记，不动产登记机构应当查验契税完税、减免税凭证或者有关信息")
    (prerequisites := ["纳税人办理土地、房屋权属登记"])

@[legal_model] def art11p1Sent3Model : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 11) "1"
    "未按照规定缴纳契税的，不动产登记机构不予办理土地、房屋权属登记。").literalModel
    "第11条第3句规定未按规定缴纳契税时不动产登记机构不予办理权属登记。"
    "仅核对第11条第3句。"
    [.art11p1RegistryRefusal]

@[legal_model] def art11p1Sent3Mapping : LegalModel.EnumerationMapping art11p1Sent3Model :=
  art11p1Sent3Model.mapSingleExplicit
    "未按照规定缴纳契税的，不动产登记机构不予办理土地、房屋权属登记"
    [.art11p1RegistryRefusal]

@[norm_projection] def art11p1Sent3Projection : LegalModel.EnumerationProjection art11p1Sent3Model :=
  art11p1Sent3Mapping.statement .prohibition "不动产登记机构"
    (decode := art11p1Sent3Mapping.decodeExact
      "不予办理土地、房屋权属登记"
      "未按照规定缴纳契税的，不动产登记机构不予办理土地、房屋权属登记")
    (prerequisites := ["未按照规定缴纳契税"])

-- 第12条：拆分纳税人退税申请权（前缀）与税务机关依法办理义务（尾句），使两条上游记录独立核验互不遮蔽。
@[legal_model] def art12p1RightModel : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 12) "1"
    "在依法办理土地、房屋权属登记前，权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除的，纳税人可以向税务机关申请退还已缴纳的税款，税务机关应当依法办理。").literalModel
    "第12条前半句规定权属登记前合同失效时纳税人申请退税的权利。"
    "仅核对第12条纳税人退税申请权记录。"
    [.art12p1RefundApplicationRight]

@[legal_model] def art12p1RightMapping : LegalModel.EnumerationMapping art12p1RightModel :=
  art12p1RightModel.mapSingleExplicit
    "在依法办理土地、房屋权属登记前，权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除的，纳税人可以向税务机关申请退还已缴纳的税款"
    [.art12p1RefundApplicationRight]

@[norm_projection] def art12p1RightProjection : LegalModel.EnumerationProjection art12p1RightModel :=
  art12p1RightMapping.statement .right "纳税人"
    (decode := art12p1RightMapping.decodeExact
      "向税务机关申请退还已缴纳的税款"
      "在依法办理土地、房屋权属登记前，权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除的，纳税人可以向税务机关申请退还已缴纳的税款")
    (prerequisites := ["在依法办理土地、房屋权属登记前", "权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除"])

@[legal_model] def art12p1DutyModel : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 12) "1"
    "税务机关应当依法办理。").literalModel
    "第12条尾句规定税务机关依法办理退税的义务。"
    "仅核对第12条税务机关依法办理退税记录。"
    [.art12p1TaxAuthorityProcessRefund]

@[legal_model] def art12p1DutyMapping : LegalModel.EnumerationMapping art12p1DutyModel :=
  art12p1DutyModel.mapSingleExplicit "税务机关应当依法办理" [.art12p1TaxAuthorityProcessRefund]

@[norm_projection] def art12p1DutyProjection : LegalModel.EnumerationProjection art12p1DutyModel :=
  art12p1DutyMapping.statement .duty "税务机关"
    (decode := art12p1DutyMapping.decodeExact "依法办理退税" "税务机关应当依法办理")
    (prerequisites := ["纳税人申请退还已缴纳的税款"])

@[legal_model] def art12p1FullTextModel : LegalModel (List DeedTaxRegNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_058", "2020-08-11"⟩ (.ordinary 12) "1"
    "在依法办理土地、房屋权属登记前，权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除的，纳税人可以向税务机关申请退还已缴纳的税款，税务机关应当依法办理。").literalModel
    "第12条整款逐字映射。"
    "覆盖第12条退税申请权与税务机关依法办理义务两分句。"
    [.art12p1RefundApplicationRight, .art12p1TaxAuthorityProcessRefund]

@[legal_model] def art12p1FullTextMapping : LegalModel.EnumerationMapping art12p1FullTextModel :=
  art12p1FullTextModel.mapAtoms
    [ ("在依法办理土地、房屋权属登记前，权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除的，纳税人可以向税务机关申请退还已缴纳的税款，", .art12p1RefundApplicationRight)
    , ("税务机关应当依法办理。", .art12p1TaxAuthorityProcessRefund) ]

/-! ## 第10至12条分笔实缴证据

每行是同笔交易已确认入账且未重复计算的契税（分）和可比时刻。
缺时刻不表示未缴。同日先后不明时不填同一时刻。
-/

@[legal_model] structure Receipt where
  fen : Nat
  instant : Option Nat

/-- 对时序未明的行分别假设是否在界点前，行号按尾部长度区分。 -/
@[legal_auxiliary "按既有先后关系累加分值，未定行由外部补全函数选择"]
def subtotal (entry : Nat) (fill : Nat → Bool) : List Receipt → Nat
  | [] => 0
  | x :: xs =>
    let keep := match beforeEntry.expected x.instant (some entry) with
      | .established => true
      | .negated => false
      | .undetermined => fill xs.length
    (if keep then x.fen else 0) + subtotal entry fill xs

@[legal_auxiliary "每一种补全的分值都在全排除与全计入之间"]
private theorem bounds (e : Nat) (xs : List Receipt) (f : Nat → Bool) :
    subtotal e (fun _ => false) xs ≤ subtotal e f xs ∧
    subtotal e f xs ≤ subtotal e (fun _ => true) xs := by
  induction xs with
  | nil => exact ⟨Nat.le_refl _, Nat.le_refl _⟩
  | cons x xs ih =>
    simp only [subtotal]
    cases beforeEntry.expected x.instant (some e) <;> cases f xs.length <;> simp <;> omega

@[legal_model] def paidInTime : LegalModel (Nat → Nat → List Receipt → Bool → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 10, "1"⟩,
       "纳税人应当在依法办理土地、房屋权属登记手续前申报缴纳契税。"⟩
     methods := [.literal]
     conclusion := "确定在手续前缴纳的合计达到应缴额即满足金额条件。只有账齐且可能合计仍不足才能否定。"
     scopeNote := "限金额与先后核对，不据此推定允许分期。缺行时不设未知金额上限。"
     externalFacts := ["减免后已核定应缴分数、办理手续时刻、可归于该笔税款的实缴明细及是否齐全。"] },
   fun due e xs complete =>
     if due ≤ subtotal e (fun _ => false) xs then .established
     else if complete && decide (subtotal e (fun _ => true) xs < due) then .negated
     else .undetermined⟩

theorem payment_extremes (d e : Nat) (xs : List Receipt) (c : Bool) :
    (paidInTime.expected d e xs c = .established ↔ ∀ f, d ≤ subtotal e f xs) ∧
    (paidInTime.expected d e xs c = .negated ↔ c = true ∧ ∀ f, subtotal e f xs < d) := by
  have lo : (∀ f, d ≤ subtotal e f xs) ↔ d ≤ subtotal e (fun _ => false) xs :=
    ⟨fun h => h _, fun h f => Nat.le_trans h (bounds e xs f).1⟩
  have hi : (∀ f, subtotal e f xs < d) ↔ subtotal e (fun _ => true) xs < d :=
    ⟨fun h => h _, fun h f => Nat.lt_of_le_of_lt (bounds e xs f).2 h⟩
  rw [lo, hi]
  have h := (bounds e xs (fun _ => true)).1
  simp only [paidInTime]
  split
  · simp [show ¬ subtotal e (fun _ => true) xs < d by omega] <;> assumption
  · simp [*] <;> split <;> decide

theorem payment_open (d e : Nat) (xs : List Receipt) (c : Bool) :
    paidInTime.expected d e xs c = .undetermined ↔
      subtotal e (fun _ => false) xs < d ∧
      (c = false ∨ d ≤ subtotal e (fun _ => true) xs) := by
  cases c <;> simp [paidInTime] <;> split <;> simp [*] <;> omega

@[legal_model] def filedAndPaid :
    LegalModel (Option Nat → Nat → Nat → List Receipt → Bool → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 10, "1"⟩,
       "纳税人应当在依法办理土地、房屋权属登记手续前申报缴纳契税。"⟩
     methods := [.literal]
     conclusion := "申报及时和付款及时足额缺一不可，任一已确定不满足即不满足。"
     scopeNote := "普通须申报缴纳的交易，时刻未知与已确认迟延分开。"
     externalFacts := ["申报完成时刻、应缴额、办理手续时刻、实缴明细与齐全性。"] },
   fun filing d e xs c => (beforeEntry.expected filing (some e)).and (paidInTime.expected d e xs c)⟩

theorem filing_and_payment (t : Option Nat) (d e : Nat) (xs : List Receipt) (c : Bool) :
    let a := beforeEntry.expected t (some e)
    let b := paidInTime.expected d e xs c
    let r := filedAndPaid.expected t d e xs c
    (r = .established ↔ a = .established ∧ b = .established) ∧
    (r = .negated ↔ a = .negated ∨ b = .negated) ∧
    (r = .undetermined ↔ (a = .undetermined ∧ b ≠ .negated) ∨
      (a ≠ .negated ∧ b = .undetermined)) := by
  exact ⟨FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _,
    FactStatus.and_eq_undetermined_iff _ _⟩

-- 同时到账的一分不能计入；先后不明时只改变上界。已足额时缺行无碍。
example :
    filedAndPaid.expected none 100 8 [⟨99, some 7⟩, ⟨1, some 8⟩] true = .negated ∧
    filedAndPaid.expected (some 7) 100 8 [⟨99, some 7⟩, ⟨1, none⟩] true = .undetermined ∧
    filedAndPaid.expected (some 7) 100 8 [⟨100, some 7⟩] false = .established ∧
    filedAndPaid.expected (some 8) 100 8 [] false = .negated := by decide

/-- 查验或申请时已经确认实缴的合计，不再按登记手续时刻筛选。 -/
@[legal_auxiliary "以分为单位对已核明细求和"]
def credited (xs : List Receipt) : Nat := (xs.map Receipt.fen).sum

/-- 查验和申请各按本场景的实缴明细累加。两笔独立实缴即使同额也分别计入。 -/
theorem credited_rows :
    credited [] = 0 ∧ ∀ (x : Receipt) (xs : List Receipt),
      credited (x :: xs) = x.fen + credited xs := by
  simp [credited]

@[legal_model] structure TaxCheck where
  mustIssue : FactStatus
  registration : RegistryResult

@[legal_model] def checkAtRegistry :
    LegalModel (Nat → List Receipt → Bool → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus → TaxCheck) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 11, "1"⟩,
       "纳税人办理纳税事宜后，税务机关应当开具契税完税凭证。纳税人办理土地、房屋权属登记，不动产登记机构应当查验契税完税、减免税凭证或者有关信息。未按照规定缴纳契税的，不动产登记机构不予办理土地、房屋权属登记。"⟩
     methods := [.literal]
     conclusion := "办理纳税事宜触发开证义务。登记查验独立于拒办，确认少缴或确认其他缴纳条件未满足时须拒办。"
     scopeNote := "查验时实缴与第10条时序分开。逾期补缴的效果另核，不推定办理登记。"
     externalFacts := ["应缴额、查验时已缴明细及齐全性、已办理纳税事宜、金额以外是否按规定缴纳、三种查验事实。"] },
   fun due xs complete handled other p r i =>
     let enough := if due ≤ credited xs then FactStatus.established
                   else if complete then .negated else .undetermined
     ⟨handled, registry.expected p r i (enough.and other)⟩⟩

theorem certificate_and_check (d : Nat) (xs : List Receipt) (c : Bool)
    (h o p r i : FactStatus) :
    let result := checkAtRegistry.expected d xs c h o p r i
    result.mustIssue = h ∧
    result.registration.checkedEvidence = p.or (r.or i) := by
  exact ⟨rfl, rfl⟩

theorem refusal_by_balance (d : Nat) (xs : List Receipt) (c : Bool)
    (h o p r i : FactStatus) :
    let refuse := (checkAtRegistry.expected d xs c h o p r i).registration.mustRefuse
    (refuse = .established ↔ (credited xs < d ∧ c = true) ∨ o = .negated) ∧
    (refuse = .negated ↔ d ≤ credited xs ∧ o = .established) ∧
    (refuse = .undetermined ↔
      (credited xs < d ∧ c = false ∧ o ≠ .negated) ∨
      (d ≤ credited xs ∧ o = .undetermined)) := by
  by_cases a : d ≤ credited xs
  · cases o <;> simp [checkAtRegistry, registry, a, Nat.not_lt.mpr a] <;> decide
  · cases c <;> cases o <;> simp [checkAtRegistry, registry, a, Nat.lt_of_not_ge a] <;> decide

-- 同样查过信息，缺少一分与缺少完整记录的结论有别。金额满足仍不能代替其他核验。
example :
    (checkAtRegistry.expected 100 [⟨99, none⟩] true .undetermined .undetermined
      .negated .negated .established).registration.mustRefuse = .established ∧
    (checkAtRegistry.expected 100 [⟨99, none⟩] false .undetermined .undetermined
      .negated .negated .established).registration.mustRefuse = .undetermined ∧
    (checkAtRegistry.expected 100 [⟨100, none⟩] true .established .negated
      .established .negated .negated).registration.mustRefuse = .established := by decide

@[legal_model] structure RefundScope where
  rights : RefundResult
  exactClaimFen : Option Nat

@[legal_model] def refundByReceipts :
    LegalModel (List Receipt → Bool → FactStatus → Grounds → FactStatus → RefundScope) :=
  ⟨{ source := ⟨⟨.registered "cn_05_058", "2020-08-11", .ordinary 12, "1"⟩,
       "在依法办理土地、房屋权属登记前，权属转移合同、权属转移合同性质凭证不生效、无效、被撤销或者被解除的，纳税人可以向税务机关申请退还已缴纳的税款，税务机关应当依法办理。"⟩
     methods := [.literal]
     conclusion := "一笔正额实缴可证明已有税款。申请资格成立且明细齐全才给出可申请的确切总额。"
     scopeNote := "只计算本次可申请退还的已缴税款，排除重复及已退部分，不预判批准或退付。"
     externalFacts := ["申请场景中可供退还的实缴明细、齐全性、事由在登记前、同一合同或凭证的事由、是否申请。"] },
   fun xs complete prior grounds filed =>
     let paid := if 0 < credited xs then FactStatus.established
                 else if complete then .negated else .undetermined
     let rights := refund.expected prior paid grounds filed
     ⟨rights, if complete ∧ rights.mayApply = .established then some (credited xs) else none⟩⟩

theorem claim_exact (xs : List Receipt) (c : Bool) (b : FactStatus) (g : Grounds)
    (f : FactStatus) (n : Nat) :
    (refundByReceipts.expected xs c b g f).exactClaimFen = some n ↔
      c = true ∧ n = credited xs ∧ 0 < n ∧ b = .established ∧
      (g.neverEffective = .established ∨ g.invalid = .established ∨
       g.revoked = .established ∨ g.terminated = .established) := by
  cases c <;> by_cases a : 0 < credited xs <;>
    simp [refundByReceipts, refund, a, FactStatus.and_eq_established_iff, either] <;> grind

theorem incomplete_receipts (xs : List Receipt) (b : FactStatus) (g : Grounds)
    (f : FactStatus) :
    let out := refundByReceipts.expected xs false b g f
    out.exactClaimFen = none ∧
    out.rights = refund.expected b
      (if credited xs = 0 then .undetermined else .established) g f := by
  by_cases a : credited xs = 0 <;> simp [refundByReceipts, a, Nat.pos_iff_ne_zero]

theorem complete_receipts (xs : List Receipt) (b : FactStatus) (g : Grounds)
    (f : FactStatus) :
    (refundByReceipts.expected xs true b g f).rights =
      refund.expected b (if credited xs = 0 then .negated else .established) g f := by
  by_cases a : credited xs = 0 <;> simp [refundByReceipts, a, Nat.pos_iff_ne_zero]

-- 两个备选场景。按原交易查验尚差一分；若登记前解除，已缴的九十九分可申请退还。
example :
    let xs : List Receipt := [⟨50, some 4⟩, ⟨49, none⟩]
    let g : Grounds := ⟨.undetermined, .negated, .negated, .established⟩
    (checkAtRegistry.expected 100 xs true .undetermined .established
      .negated .negated .established).registration.mustRefuse = .established ∧
    (refundByReceipts.expected xs true .established g .negated).exactClaimFen = some 99 ∧
    (refundByReceipts.expected xs false .established g .established).rights.processApplication =
      .established ∧
    (refundByReceipts.expected xs false .established g .established).exactClaimFen = none ∧
    (refundByReceipts.expected xs true .negated g .established).rights.mayApply = .negated := by
  decide

/-- 已知到账顺序时，无论其他行怎样补全，界点前一刻计入，同刻及以后不计入。 -/
theorem receipt_cutoff (t e n : Nat) (xs : List Receipt) (f : Nat → Bool) :
    subtotal e f (⟨n, some t⟩ :: xs) =
      (if t < e then n else 0) + subtotal e f xs ∧
    beforeEntry.expected (some t) (some e) = (if t < e then .established else .negated) := by
  by_cases h : t < e <;> simp [subtotal, beforeEntry, h]

/-- 未知到账顺序的一行只扩展上界。若已确认实缴，申请范围仍按其全额累加。 -/
theorem undated_credit (e n : Nat) (xs : List Receipt) (b : FactStatus)
    (g : Grounds) (f : FactStatus) :
    let rows := (⟨n, none⟩ : Receipt) :: xs
    subtotal e (fun _ => false) rows = subtotal e (fun _ => false) xs ∧
    subtotal e (fun _ => true) rows = n + subtotal e (fun _ => true) xs ∧
    ((refundByReceipts.expected rows true b g f).exactClaimFen = some (n + credited xs) ↔
      0 < n + credited xs ∧ b = .established ∧
      (g.neverEffective = .established ∨ g.invalid = .established ∨
       g.revoked = .established ∨ g.terminated = .established)) := by
  simp [claim_exact, subtotal, beforeEntry, credited_rows.2]

-- 未知时刻各自补全，空表不产生金额。
example (e n : Nat) (xs : List Receipt) (fill : Nat → Bool) :
    subtotal e fill [] = 0 ∧
    subtotal e fill (⟨n, none⟩ :: xs) =
      (if fill xs.length then n else 0) + subtotal e fill xs := by
  simp [subtotal, beforeEntry] <;> cases fill xs.length <;> rfl

-- 两笔独立实缴各五十分。以下查验与解除为两个独立场景。
example :
    let rows : List Receipt := [⟨50, some 6⟩, ⟨50, some 7⟩]
    let g : Grounds := ⟨.negated, .negated, .negated, .established⟩
    filedAndPaid.expected (some 5) 100 8 rows true = .established ∧
    (checkAtRegistry.expected 100 rows true .established .established
      .negated .negated .established).registration.mustRefuse = .negated ∧
    (refundByReceipts.expected rows true .established g .negated).exactClaimFen = some 100 := by
  decide

end CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration
