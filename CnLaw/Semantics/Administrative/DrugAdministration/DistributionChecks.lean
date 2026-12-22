import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国药品管理法》药品经营中的独立检查
2019年8月26日修订，2019年12月1日起施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html

第53条查总部管理，第55至57条查来源、验收和记录，第58、59条查处方与出入库。
每次核对同一主体的相应业务。单项事实缺证或证据冲突填未定。
主体或业务不在所问范围时不评价其履行或禁令，未触发特定禁止也不推出许可。
-/

namespace CnLaw.Semantics.DrugAdministration.DistributionChecks
open CnLaw CnLaw.Organization

/-- 仅在相应主体与业务均已核实时评价该分量。 -/
@[legal_model] def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 总部两项履行情况分别输出，不能以有统一制度推定已经管理门店。 -/
@[legal_model] def chainManagement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 53 "2"
       "从事药品零售连锁经营活动的企业总部，应当建立统一的质量管理制度，对所属零售企业的经营活动履行管理责任。"
     methods := [.literal]
     conclusion := "总部须同时建制并管理所属零售企业，鼓励连锁经营不减轻任一义务。"
     scopeNote := "仅评价连锁总部的两项履行情况。"
     externalFacts := ["总部身份及业务、统一制度是否建立、管理责任是否履行。"] },
   fun hq system oversight => (withinScope hq system, withinScope hq oversight)⟩

theorem drug_chain_both_duties (h s o : FactStatus) :
    chainManagement.expected h s o = (.established, .established) ↔
      h = .established ∧ s = .established ∧ o = .established := by
  cases h <;> cases s <;> cases o <;> decide

theorem drug_chain_oversight_independent (s o : FactStatus) :
    (chainManagement.expected .established s o).1 = s ∧
    (chainManagement.expected .established s o).2 = o := ⟨rfl, rfl⟩

/-- 第55条购进主体，允许同一主体兼具数种身份。 -/
@[legal_model, legal_non_action] inductive Buyer where
  | holder | manufacturer | distributor | medicalInstitution
  deriving DecidableEq, Repr

@[legal_model] def buyers : LegalModel (List Buyer) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 55 "1"
       "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构"
     methods := [.literal]
     conclusion := "四类主体均受购进来源要求约束。"
     scopeNote := "仅列购进方，不推断其供货资格。" },
   [.holder, .manufacturer, .distributor, .medicalInstitution]⟩

@[legal_model] def buyerTerms : LegalModel.EnumerationMapping buyers where
  entries := [("药品上市许可持有人", [.holder]), ("药品生产企业", [.manufacturer]),
    ("药品经营企业", [.distributor]), ("医疗机构", [.medicalInstitution])]

/-- 供货方资格路径，生产或经营资格均须落实到相应企业。 -/
@[legal_model, legal_non_action] inductive SupplierBasis where
  | holder | qualifiedManufacturer | qualifiedDistributor
  deriving DecidableEq, Repr

@[legal_model] def suppliers : LegalModel (List SupplierBasis) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 55 "1"
       "药品上市许可持有人或者具有药品生产、经营资格的企业"
     methods := [.literal]
     conclusion := "持有人或有相应生产、经营资格的企业均可构成来源依据。"
     scopeNote := "只列法定来源，具体品种及资格范围另核。" },
   [.holder, .qualifiedManufacturer, .qualifiedDistributor]⟩

@[legal_model] def supplierTerms : LegalModel.EnumerationMapping suppliers where
  entries := [("药品上市许可持有人", [.holder]),
    ("具有药品生产、经营资格的企业", [.qualifiedManufacturer, .qualifiedDistributor])]

/-- 同一笔购进。第二个输出表示违反来源要求，例外成立时无须先证供货方合格。 -/
@[legal_model] def sourcing :
    LegalModel ((Buyer → FactStatus) → FactStatus → FactStatus →
      (SupplierBasis → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 55 "1"
       "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构应当从药品上市许可持有人或者具有药品生产、经营资格的企业购进药品；但是，购进未实施审批管理的中药材除外。"
     methods := [.literal]
     conclusion := "中药材且未实施审批管理才排除来源要求。要求适用且无一合法来源才认定违反本条。"
     scopeNote := "依次返回来源要求适用、违反。仅查实际购进，不查验收。"
     externalFacts := ["购进方各身份、中药材属性、该品种是否实施审批管理及供货方各资格。"] },
   fun buyer herb approval supplier =>
     let covered := buyers.expected.foldr (fun k acc => (buyer k).or acc) .negated
     let qualified := suppliers.expected.foldr (fun k acc => (supplier k).or acc) .negated
     let required := (herb.and approval.not).not
     (withinScope covered required, withinScope covered (required.and qualified.not))⟩

@[legal_auxiliary "三值析取的肯定条件"]
private theorem orYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定与确证的关系"]
private theorem notYes (a : FactStatus) : a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三值合取的否定条件"]
private theorem andNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定与否证的关系"]
private theorem notNo (a : FactStatus) : a.not = .negated ↔ a = .established := by
  cases a <;> decide

private theorem scopedYes (a b : FactStatus) :
    withinScope a b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

theorem drug_source_breach (b : Buyer → FactStatus) (h a : FactStatus)
    (s : SupplierBasis → FactStatus) :
    (sourcing.expected b h a s).2 = .established ↔
      (b .holder = .established ∨ b .manufacturer = .established ∨
       b .distributor = .established ∨ b .medicalInstitution = .established) ∧
      (h = .negated ∨ a = .established) ∧
      s .holder = .negated ∧ s .qualifiedManufacturer = .negated ∧
      s .qualifiedDistributor = .negated := by
  simp [sourcing, buyers, suppliers, scopedYes, orYes, FactStatus.and_eq_established_iff,
    notYes, andNo, notNo, FactStatus.or_eq_negated_iff]

theorem drug_source_limits (b : Buyer → FactStatus) (h a : FactStatus)
    (s : SupplierBasis → FactStatus) :
    let covered := b .holder = .established ∨ b .manufacturer = .established ∨
      b .distributor = .established ∨ b .medicalInstitution = .established
    ((sourcing.expected b h a s).1 = .established ↔
      covered ∧ (h = .negated ∨ a = .established)) ∧
    ((sourcing.expected b h a s).1 = .negated ↔
      covered ∧ h = .established ∧ a = .negated) ∧
    ((sourcing.expected b h a s).2 = .negated ↔
      covered ∧ ((h = .established ∧ a = .negated) ∨ s .holder = .established ∨
        s .qualifiedManufacturer = .established ∨ s .qualifiedDistributor = .established)) := by
  have scopedNo (x y : FactStatus) :
      withinScope x y = .negated ↔ x = .established ∧ y = .negated := by
    cases x <;> cases y <;> decide
  simp [sourcing, buyers, suppliers, scopedYes, scopedNo, orYes, FactStatus.and_eq_established_iff,
    notYes, andNo, notNo]

theorem drug_source_unknown_approval (s : SupplierBasis → FactStatus) :
    sourcing.expected (fun _ => .established) .established .undetermined s =
      (.undetermined, if s .holder = .established ∨ s .qualifiedManufacturer = .established ∨
        s .qualifiedDistributor = .established then .negated else .undetermined) := by
  simp only [sourcing, suppliers, List.foldr]
  cases s .holder <;> cases s .qualifiedManufacturer <;> cases s .qualifiedDistributor <;> decide

/-- 进货检查的行为证据与药品是否符合规定要求分别核实。 -/
@[legal_model] structure Receipt where
  systemEstablished : FactStatus
  systemExecuted : FactStatus
  certificateVerified : FactStatus
  otherMarksVerified : FactStatus
  conforms : FactStatus

/-- 依次返回查验履行和购进、销售共同禁令是否触发。 -/
@[legal_model] def receiptCheck : LegalModel (FactStatus → Receipt → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 56 "1"
       "药品经营企业购进药品，应当建立并执行进货检查验收制度，验明药品合格证明和其他标识；不符合规定要求的，不得购进和销售。"
     methods := [.literal]
     conclusion := "建制、执行和两项验明缺一不可。不符合规定要求同时禁止购进与销售。"
     scopeNote := "检查行为不替代符合性判断，未核实符合性也不构成放行。"
     assumptions := ["未建制却声称执行了同一制度时，履行待核，仍单独判断药品符合性。"]
     externalFacts := ["经营企业进货场景、四项行为、药品是否符合规定要求。"] },
   fun scope r =>
     let performance := (r.systemEstablished.and r.systemExecuted).and
       (r.certificateVerified.and r.otherMarksVerified)
     let conflict := r.systemEstablished = .negated ∧ r.systemExecuted = .established
     (if conflict then .undetermined else withinScope scope performance,
      withinScope scope r.conforms.not)⟩

theorem drug_receipt_performance (p : FactStatus) (r : Receipt) :
    ((receiptCheck.expected p r).1 = .established ↔
      p = .established ∧ (r.systemEstablished = .established ∧ r.systemExecuted = .established) ∧
      r.certificateVerified = .established ∧ r.otherMarksVerified = .established) ∧
    ((receiptCheck.expected p r).1 = .negated ↔
      p = .established ∧ ¬(r.systemEstablished = .negated ∧ r.systemExecuted = .established) ∧
      ((r.systemEstablished = .negated ∨ r.systemExecuted = .negated) ∨
      r.certificateVerified = .negated ∨ r.otherMarksVerified = .negated)) := by
  obtain ⟨s, e, c, m, f⟩ := r
  cases p <;> cases s <;> cases e <;>
    simp [receiptCheck, withinScope, FactStatus.and_eq_established_iff, andNo]

theorem drug_receipt_prohibition (r : Receipt) :
    ((receiptCheck.expected .established r).2 = .established ↔ r.conforms = .negated) ∧
    ((receiptCheck.expected .established r).2 = .negated ↔ r.conforms = .established) := by
  simp [receiptCheck, withinScope, notYes, notNo]

/-- 第55条例外不能解除第56条的独立禁令。 -/
theorem drug_herb_exception_still_barred (b : Buyer → FactStatus)
    (hb : b .distributor = .established) (s : SupplierBasis → FactStatus) (r : Receipt)
    (bad : r.conforms = .negated) :
    sourcing.expected b .established .negated s = (.negated, .negated) ∧
    (receiptCheck.expected (b .distributor) r).2 = .established := by
  simp [sourcing, buyers, withinScope, orYes, hb, receiptCheck, bad]
  cases suppliers.expected.foldr (fun k acc => (s k).or acc) FactStatus.negated <;> decide

/-- 只查第57条首句。分别核定有无记录及其真实性、完整性。 -/
@[legal_model] def tradeRecord :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 57 "1"
       "药品经营企业购销药品，应当有真实、完整的购销记录。"
     methods := [.literal]
     conclusion := "经营企业须有记录且真实、完整，单有记录不能认定履行。"
     scopeNote := "只查首句。完整性由外部结合后句及适用规定核实，未逐字段判断。"
     assumptions := ["没有记录时其属性无从评价，若同时肯定某项属性则视为事实冲突。"]
     externalFacts := ["经营企业购销场景、记录存在、真实、完整。"] },
   fun scope present accurate complete =>
     if present = .negated ∧ (accurate = .established ∨ complete = .established) then
       .undetermined
     else withinScope scope (present.and (accurate.and complete))⟩

theorem drug_record_standards (p a c : FactStatus) :
    (tradeRecord.expected .established p a c = .established ↔
      p = .established ∧ a = .established ∧ c = .established) ∧
    (tradeRecord.expected .established p a c = .negated ↔
      (p = .negated ∧ a ≠ .established ∧ c ≠ .established) ∨
      (p ≠ .negated ∧ (a = .negated ∨ c = .negated))) := by
  cases p <;> cases a <;> cases c <;> decide

theorem drug_record_conflict (a c : FactStatus) (h : a = .established ∨ c = .established) :
    tradeRecord.expected .established .negated a c = .undetermined := by
  simp [tradeRecord, h]

/-- 固定原处方的风险，后两项只认调配前由处方医师完成的行为。 -/
@[legal_model] structure Prescription where
  incompatible : FactStatus
  overdose : FactStatus
  necessary : FactStatus
  correctedBefore : FactStatus
  signedAgainBefore : FactStatus

/-- 分别核对原处方拒配义务和危险处方转入例外所需的条件。 -/
@[legal_model] def dispensing :
    LegalModel (FactStatus → Prescription → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 58 "1"
       "对有配伍禁忌或者超剂量的处方，应当拒绝调配；必要时，经处方医师更正或者重新签字，方可调配。"
     methods := [.literal]
     conclusion := "原处方任一风险触发拒配。适用该例外还须确有必要，并在调配前由处方医师完成两种处理之一。"
     scopeNote := "仅查经营企业调配处方。例外条件具备不表示必须调配，也不代替核对等要求。"
     externalFacts := ["经营企业处方业务、原有风险、必要性、医师身份与处理先后。"] },
   fun scope r =>
     let risk := r.incompatible.or r.overdose
     let response := r.correctedBefore.or r.signedAgainBefore
     (withinScope scope risk, withinScope scope (risk.and (r.necessary.and response)))⟩

theorem drug_original_refusal (r : Prescription) :
    ((dispensing.expected .established r).1 = .established ↔
      r.incompatible = .established ∨ r.overdose = .established) ∧
    ((dispensing.expected .established r).1 = .negated ↔
      r.incompatible = .negated ∧ r.overdose = .negated) := by
  simp [dispensing, withinScope, orYes, FactStatus.or_eq_negated_iff]

theorem drug_prescriber_exception (r : Prescription) :
    ((dispensing.expected .established r).2 = .established ↔
      (r.incompatible = .established ∨ r.overdose = .established) ∧
      r.necessary = .established ∧
      (r.correctedBefore = .established ∨ r.signedAgainBefore = .established)) ∧
    ((dispensing.expected .established r).2 = .negated ↔
      (r.incompatible = .negated ∧ r.overdose = .negated) ∨
      r.necessary = .negated ∨
      (r.correctedBefore = .negated ∧ r.signedAgainBefore = .negated)) := by
  simp [dispensing, withinScope, orYes, FactStatus.and_eq_established_iff,
    andNo, FactStatus.or_eq_negated_iff]

theorem drug_resigning_needs_necessity (n i c : FactStatus) :
    dispensing.expected .established ⟨i, .established, n, c, .established⟩ =
      (.established, n) := by
  cases n <;> cases i <;> cases c <;> decide

/-- 同批药品入库、出库分别检查是否发生应查未查。尚未出库不据此认定漏查。 -/
@[legal_model] def stockChecks :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 59 "2"
       "药品入库和出库应当执行检查制度。"
     methods := [.literal]
     conclusion := "入库与出库各自触发检查，一端已经检查不能抵充另一端。"
     scopeNote := "限经营企业药品仓储场景。两项输出分别表示该环节发生且未执行检查制度。"
     externalFacts := ["仓储场景、各环节是否发生、各自检查制度执行情况。"] },
   fun scope incoming checkedIn outgoing checkedOut =>
     (withinScope scope (incoming.and checkedIn.not),
      withinScope scope (outgoing.and checkedOut.not))⟩

theorem drug_stock_omissions (i a o b : FactStatus) :
    ((stockChecks.expected .established i a o b).1 = .established ↔
      i = .established ∧ a = .negated) ∧
    ((stockChecks.expected .established i a o b).1 = .negated ↔
      i = .negated ∨ a = .established) ∧
    ((stockChecks.expected .established i a o b).2 = .established ↔
      o = .established ∧ b = .negated) ∧
    ((stockChecks.expected .established i a o b).2 = .negated ↔
      o = .negated ∨ b = .established) := by
  simp [stockChecks, withinScope, FactStatus.and_eq_established_iff, andNo, notYes, notNo]

theorem drug_stock_exit_independent (a : FactStatus) :
    stockChecks.expected .established .established a .established .negated =
      (a.not, .established) := by
  cases a <;> rfl

/-- 范围不明或不属该主体，不能把履行、禁止或漏查直接判成否定。 -/
theorem drug_distribution_outside (p : FactStatus) (hp : p ≠ .established)
    (a b c d : FactStatus) (r : Receipt) (rx : Prescription) :
    chainManagement.expected p a b = (.undetermined, .undetermined) ∧
    receiptCheck.expected p r = (.undetermined, .undetermined) ∧
    tradeRecord.expected p a b c = .undetermined ∧
    dispensing.expected p rx = (.undetermined, .undetermined) ∧
    stockChecks.expected p a b c d = (.undetermined, .undetermined) := by
  simp [chainManagement, receiptCheck, tradeRecord, dispensing, stockChecks, withinScope, hp]

example : sourcing.expected (fun _ => .negated) .negated .established
    (fun _ => .negated) = (.undetermined, .undetermined) := rfl

example : receiptCheck.expected .established
    ⟨.established, .established, .established, .established, .negated⟩ =
    (.established, .established) := rfl

example : dispensing.expected .established
    ⟨.established, .negated, .established, .negated, .negated⟩ =
    (.established, .negated) := rfl

-- 按原文顺序固定主引及全部辅引位置。
example :
    [chainManagement.reading, buyers.reading, suppliers.reading, sourcing.reading,
     receiptCheck.reading, tradeRecord.reading, dispensing.reading, stockChecks.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [(53, "2", []), (55, "1", []), (55, "1", []), (55, "1", []),
     (56, "1", []), (57, "1", []), (58, "1", []), (59, "2", [])] := rfl

end CnLaw.Semantics.DrugAdministration.DistributionChecks
