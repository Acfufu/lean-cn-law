import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》第41至43条 委托材料、核实及鉴定
2015-04-24 第二次修正并施行。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html

同一委托人向拍卖人委托拍卖物品或财产权利。逐件核实范围包括已提交的多余证明。
不以材料齐全推定已接受委托，不以未签书面合同推定不存在合同。
-/

namespace CnLaw.Semantics.Auction.MandateReview
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Rule where
  | supplyDuty | verificationDuty | writingDuty | appraisalPermission | contractualRemedy
  deriving DecidableEq, Repr

@[legal_model] def supplyRule : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 41 "1"
    "委托人委托拍卖物品或者财产权利，应当提供身份证明和拍卖人要求提供的拍卖标的的所有权证明或者依法可以处分拍卖标的的证明及其他资料。").literalModel
    "委托人应当提交身份证明，并按要求提交权属或合法处分证明及其他资料。" "两种证明可替代，身份证明单独核对。" [.supplyDuty]

@[legal_model] def supplyTerms : LegalModel.EnumerationMapping supplyRule :=
  supplyRule.mapSingleExplicit "委托人委托拍卖物品或者财产权利，应当提供身份证明和拍卖人要求提供的拍卖标的的所有权证明或者依法可以处分拍卖标的的证明及其他资料。" [.supplyDuty]

@[norm_projection] def supplyProjection : LegalModel.EnumerationProjection supplyRule :=
  supplyTerms.statement .duty "委托人"
    (supplyTerms.decodeWrapped "委托人委托拍卖物品或者财产权利，应当" "。")
    (prerequisites := ["委托拍卖物品或者财产权利"])

@[legal_model] def verifyRule : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 42 "1"
    "拍卖人应当对委托人提供的有关文件、资料进行核实。").literalModel
    "拍卖人应核实已交的有关文件和资料。" "核实范围随实际提交内容确定。" [.verificationDuty]

@[legal_model] def verifyTerms : LegalModel.EnumerationMapping verifyRule :=
  verifyRule.mapSingleExplicit "拍卖人应当对委托人提供的有关文件、资料进行核实。" [.verificationDuty]

-- 第42条同款两句各由完整引句唯一定位，每次只核对选中的一条义务。
@[norm_projection] def verifyProjection : LegalModel.EnumerationProjection verifyRule :=
  verifyTerms.statement .duty "拍卖人"
    (verifyTerms.decodeWrapped "拍卖人应当" "。")
    (variants := [(fun _ => "与委托人签订书面委托拍卖合同", none)])
    (wrongActors := ["委托人"])

@[legal_model] def signRule : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 42 "1"
    "拍卖人接受委托的，应当与委托人签订书面委托拍卖合同。").literalModel
    "接受委托后拍卖人应与委托人签订书面委托拍卖合同。" "只核签约形式，不判效力。" [.writingDuty]

@[legal_model] def signTerms : LegalModel.EnumerationMapping signRule :=
  signRule.mapSingleExplicit "拍卖人接受委托的，应当与委托人签订书面委托拍卖合同。" [.writingDuty]

@[norm_projection] def signProjection : LegalModel.EnumerationProjection signRule :=
  signTerms.statement .duty "拍卖人"
    (signTerms.decodeWrapped "拍卖人接受委托的，应当" "。")
    (prerequisites := ["接受委托"])
    (variants := [(fun _ => "对委托人提供的有关文件、资料进行核实", none)])
    (wrongActors := ["委托人"])

@[legal_model] def appraiseRule : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 43 "1"
    "拍卖人认为需要对拍卖标的进行鉴定的，可以进行鉴定。").literalModel
    "拍卖人认为有必要时可以鉴定。" "保留不鉴定选择。" [.appraisalPermission]

@[legal_model] def appraiseTerms : LegalModel.EnumerationMapping appraiseRule :=
  appraiseRule.mapSingleExplicit "拍卖人认为需要对拍卖标的进行鉴定的，可以进行鉴定。" [.appraisalPermission]

@[norm_projection] def appraiseProjection : LegalModel.EnumerationProjection appraiseRule :=
  appraiseTerms.statement .permission "拍卖人"
    (appraiseTerms.decodeWrapped "拍卖人认为需要对拍卖标的进行鉴定的，可以" "。")
    (prerequisites := ["认为需要对拍卖标的进行鉴定"])

@[legal_model] def requestRule : LegalModel (List Rule) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 43 "2"
    "鉴定结论与委托拍卖合同载明的拍卖标的状况不相符的，拍卖人有权要求变更或者解除合同。").literalModel
    "鉴定与合同所载状况不符时，拍卖人有权要求变更或解除合同。" "只查请求依据，不自动改变合同。" [.contractualRemedy]

@[legal_model] def requestTerms : LegalModel.EnumerationMapping requestRule :=
  requestRule.mapSingleExplicit "鉴定结论与委托拍卖合同载明的拍卖标的状况不相符的，拍卖人有权要求变更或者解除合同。" [.contractualRemedy]

@[norm_projection] def requestProjection : LegalModel.EnumerationProjection requestRule :=
  requestTerms.statement .right "拍卖人"
    (requestTerms.decodeWrapped "鉴定结论与委托拍卖合同载明的拍卖标的状况不相符的，拍卖人有权" "。")
    (prerequisites := ["鉴定结论与委托拍卖合同载明的拍卖标的状况不相符"])

/-- 同一件有关材料的提交与核实。待查提交时，无法确认有无核实欠缺。 -/
@[legal_model, legal_non_action] inductive Document where
  | absent | pending | filed (checked : FactStatus)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "逐件材料的提交及核实证据状态，不是法定材料种类"]
  Document.absent Document.pending Document.filed

@[legal_model] def Document.provided : Document → FactStatus
  | .absent => .negated
  | .pending => .undetermined
  | .filed _ => .established

@[legal_model] def Document.unchecked : Document → FactStatus
  | .absent => .negated
  | .pending => .undetermined
  | .filed checked => checked.not

/-- 其他有关资料逐项附是否要求提交。清单不明须保留待查项。 -/
@[legal_model] structure File where
  identity : Document
  proofRequested : FactStatus
  ownership : Document
  disposal : Document
  other : List (FactStatus × Document)

@[legal_model] def File.documents (f : File) : List Document :=
  f.identity :: f.ownership :: f.disposal :: f.other.map Prod.snd

/-- 第41条逐项核对。要求范围待核而已经交足时仍可确认满足。 -/
@[legal_model] def completeFile : LegalModel (File → FactStatus) :=
  supplyRule.reading.source.literalModel
    "身份必交。要求证明时所有权和合法处分证明至少交一种，其他所需资料须逐件交齐。"
    "按拍卖人要求提供修饰证明和其他资料的读法。仅查提供，不判真伪。"
    (fun f : File =>
      f.identity.provided.and
        ((f.proofRequested.not.or (f.ownership.provided.or f.disposal.provided)).and
          (FactStatus.all (f.other.map fun p => p.1.not.or p.2.provided))))
    (externalFacts := ["同一标的各材料的要求及提交情况。"])

theorem complete_file_iff (f : File) :
    completeFile.expected f = .established ↔
      f.identity.provided = .established ∧
      (f.proofRequested = .negated ∨ f.ownership.provided = .established ∨
        f.disposal.provided = .established) ∧
      ∀ p ∈ f.other, p.1 = .negated ∨ p.2.provided = .established := by
  simp only [completeFile, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.all_eq_established_iff, List.forall_mem_map]

theorem incomplete_file_iff (f : File) :
    completeFile.expected f = .negated ↔
      f.identity.provided = .negated ∨
      (f.proofRequested = .established ∧ f.ownership.provided = .negated ∧
        f.disposal.provided = .negated) ∨
      ∃ p ∈ f.other, p.1 = .established ∧ p.2.provided = .negated := by
  simp [completeFile, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.all_eq_negated_iff, List.mem_map]

/-- 第42条首句。各项均未提交时没有漏核，不能据此认定委托人交齐。 -/
@[legal_model] def verificationGap : LegalModel (File → FactStatus) :=
  verifyRule.reading.source.literalModel
    "任一实交的有关材料未经核实即有缺口，无须先接受委托。"
    "只查核实行为，不要求核实结论为真。"
    (fun f : File => FactStatus.any (f.documents.map Document.unchecked))
    (externalFacts := ["每件有关材料的提交及核实证据。"])

theorem verification_gap_iff (f : File) :
    verificationGap.expected f = .established ↔
      Document.filed .negated ∈ f.documents := by
  have h (d : Document) : d.unchecked = .established ↔ d = .filed .negated := by
    cases d with
    | filed c => cases c <;> decide
    | _ => decide
  simp [verificationGap, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.any_eq_established_iff, List.mem_map, h]

theorem verification_clear_iff (f : File) :
    verificationGap.expected f = .negated ↔
      ∀ d ∈ f.documents, d = .absent ∨ d = .filed .established := by
  have h (d : Document) : d.unchecked = .negated ↔ d = .absent ∨ d = .filed .established := by
    cases d with
    | filed c => cases c <;> decide
    | _ => decide
  simp [verificationGap, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.any_eq_negated_iff, List.mem_map, h]

/-- 直接按原始字段核对第42条首句。其他有关材料是否被要求提交不影响核实范围。 -/
theorem verification_by_field (f : File) :
    let clear := fun d : Document => d = .absent ∨ d = .filed .established
    (verificationGap.expected f = .established ↔
      f.identity = .filed .negated ∨ f.ownership = .filed .negated ∨
      f.disposal = .filed .negated ∨ ∃ p ∈ f.other, p.2 = .filed .negated) ∧
    (verificationGap.expected f = .negated ↔
      clear f.identity ∧ clear f.ownership ∧ clear f.disposal ∧ ∀ p ∈ f.other, clear p.2) := by
  simp only [verification_gap_iff, verification_clear_iff, File.documents,
    List.forall_mem_cons, List.forall_mem_map]
  simp [List.mem_map, eq_comm]

/-- 只改变已交身份证明的核实状态，交齐判断不变，漏核判断随之变化。 -/
example (c : FactStatus) :
    let f : File := ⟨.filed c, .established, .filed .established, .absent, []⟩
    completeFile.expected f = .established ∧ verificationGap.expected f = c.not := by
  cases c <;> decide

/-- 只把与委托人签署的书面委托拍卖合同计作书面履行。 -/
@[legal_model, legal_non_action] inductive Execution where
  | signedWriting | oralOnly | unsigned | pending
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于检验书面签约要求的反例与待查状态，未列作法定形式"]
  Execution.oralOnly Execution.unsigned Execution.pending

@[legal_model] def writtenForm : LegalModel (List Execution) :=
  signRule.reading.source.literalModel
    "核对拍卖人与委托人签订的书面委托拍卖合同。" "仅就本句列明的形式。" [.signedWriting]

@[legal_model] def writtenFormTerms : LegalModel.EnumerationMapping writtenForm :=
  writtenForm.mapSingleExplicit "与委托人签订书面委托拍卖合同" [.signedWriting]

@[legal_model] def writingGap : LegalModel (FactStatus → Execution → FactStatus) :=
  signRule.reading.source.literalModel
    "接受后仅口头约定或尚未签约，均欠缺本句要求的书面签约。"
    "以核查时点为准，不推断合同无效。"
    (fun (accepted : FactStatus) (form : Execution) => accepted.and
      (if form ∈ writtenForm.expected then .negated
       else if form = .pending then .undetermined else .established))
    (externalFacts := ["是否接受本次委托及签约形式。"])

theorem writing_gap_cases (a : FactStatus) (e : Execution) :
    (writingGap.expected a e = .established ↔
      a = .established ∧ (e = .oralOnly ∨ e = .unsigned)) ∧
    (writingGap.expected a e = .negated ↔ a = .negated ∨ e = .signedWriting) ∧
    (writingGap.expected a e = .undetermined ↔
      (a = .undetermined ∧ e ≠ .signedWriting) ∨ (a = .established ∧ e = .pending)) := by
  cases a <;> cases e <;> decide

/-- 提交充分与漏核可以并存。未接受委托只排除第二句的签约缺口。 -/
theorem extra_proof_unchecked (c : FactStatus) :
    let f : File := ⟨.filed c, .established, .filed .negated, .filed .established, []⟩
    completeFile.expected f = .established ∧ verificationGap.expected f = .established ∧
      writingGap.expected .negated .oralOnly = .negated := by
  cases c <;> decide

/-- 任意其他有关材料，即使未要求提交，实交后仍应逐件核实。 -/
theorem additional_item_cases (requested checked : FactStatus) :
    let f : File := ⟨.filed .established, .established, .filed .established, .absent,
      [(requested, .filed checked)]⟩
    completeFile.expected f = .established ∧ verificationGap.expected f = checked.not ∧
    completeFile.expected { f with other := [(requested, .absent)] } = requested.not ∧
    verificationGap.expected { f with other := [(requested, .absent)] } = .negated := by
  cases requested <;> cases checked <;> decide

/-- 一项待查时，另一项仍可能决定提交充分或漏核。 -/
example :
    let f : File := ⟨.filed .established, .established, .absent, .filed .established, []⟩
    completeFile.expected { f with identity := .pending } = .undetermined ∧
    completeFile.expected { f with identity := .absent, disposal := .pending } = .negated ∧
    completeFile.expected { f with ownership := .pending } = .established ∧
    verificationGap.expected { f with ownership := .pending } = .undetermined ∧
    verificationGap.expected { f with identity := .pending, disposal := .filed .negated } =
      .established := by decide

theorem submission_boundaries :
    let f : File := ⟨.filed .established, .established, .absent, .filed .established, []⟩
    completeFile.expected f = .established ∧
    completeFile.expected { f with disposal := .absent } = .negated ∧
    completeFile.expected { f with disposal := .absent, proofRequested := .undetermined } =
      .undetermined ∧
    completeFile.expected { f with disposal := .absent, proofRequested := .negated } =
      .established ∧
    completeFile.expected { f with other := [(.established, .absent)] } = .negated ∧
    verificationGap.expected { f with other := [(.established, .absent)] } = .negated ∧
    verificationGap.expected { f with other := [(.negated, .pending)] } = .undetermined := by
  decide

/-- 只表示第43条本身给出的选择。待核时保留可选事项的范围。 -/
@[legal_model, legal_non_action] inductive Entitlement where
  | appraisalPermission | amendmentClaim | terminationClaim
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Ground where
  | unavailable | unresolved (possible : List Entitlement) | permitted (options : List Entitlement)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "记录本条依据是否充分及待核选项的计算状态，不是法定权利类别"]
  Ground.unavailable Ground.unresolved Ground.permitted

@[legal_model] def appraisalOptions : LegalModel (List Entitlement) :=
  appraiseRule.reading.source.literalModel
    "拍卖人可以选择进行鉴定。" "仅列本款许可。" [.appraisalPermission]

@[legal_model] def appraisalOptionTerms : LegalModel.EnumerationMapping appraisalOptions :=
  appraisalOptions.mapSingleExplicit "可以进行鉴定" [.appraisalPermission]

@[legal_model] def claimOptions : LegalModel (List Entitlement) :=
  requestRule.reading.source.literalModel
    "拍卖人可以要求变更或者解除合同。" "两项供选择，不要求同时行使。"
    [.amendmentClaim, .terminationClaim]

@[legal_model] def claimOptionTerms : LegalModel.EnumerationMapping claimOptions :=
  LegalModel.EnumerationMapping.ofAtoms [("变更", .amendmentClaim), ("解除合同", .terminationClaim)]

@[legal_model] def appraisal : LegalModel (FactStatus → Ground) :=
  appraiseRule.reading.source.literalModel
    "拍卖人认为需要时取得鉴定许可，仍可不行使。"
    "未触发只表示本款未提供依据，不推导禁止鉴定。"
    (fun need : FactStatus => match need with
      | .established => .permitted appraisalOptions.expected
      | .negated => .unavailable
      | .undetermined => .unresolved appraisalOptions.expected)
    (externalFacts := ["拍卖人是否认为需要对该标的进行鉴定。"])

theorem appraisal_options (n : FactStatus) :
    (appraisal.expected n = .permitted [.appraisalPermission] ↔ n = .established) ∧
    (appraisal.expected n = .unavailable ↔ n = .negated) ∧
    (appraisal.expected n = .unresolved [.appraisalPermission] ↔ n = .undetermined) := by
  cases n <;> decide

/-- 同一标的完整状况经外部同义归并后的标识，编号只作相等比较。
无结论或无合同记载用 missing，无法确认有无或不能可靠比较用 pending。 -/
@[legal_model, legal_non_action] inductive Description where
  | missing | pending | known (code : Nat)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "标的状况记录的可比性与外部归一编码，不是法定标的分类"]
  Description.missing Description.pending Description.known

@[legal_model] def remedies : LegalModel (Description → Description → Ground) :=
  requestRule.reading.source.literalModel
    "鉴定结论与委托拍卖合同记载不相符，拍卖人可以要求变更或解除合同。"
    "不另以拍卖人曾认为有鉴定必要为条件。只判断本款请求权，未行使亦可。"
    (fun (result recorded : Description) =>
      match result, recorded with
      | .missing, _ | _, .missing => .unavailable
      | .known x, .known y =>
        if x = y then .unavailable else .permitted claimOptions.expected
      | _, _ => .unresolved claimOptions.expected)
    (externalFacts := ["同一标的鉴定结论及合同所载状况，按法律上可比较的完整内容编码。"])

theorem remedies_known (x y : Nat) :
    (remedies.expected (.known x) (.known y) = .permitted [.amendmentClaim, .terminationClaim] ↔
      x ≠ y) ∧
    (remedies.expected (.known x) (.known y) = .unavailable ↔ x = y) := by
  by_cases h : x = y <;> simp [remedies, claimOptions, LawSource.SourceText.literalModel, LegalModel.literal, h]

theorem remedies_missing (d : Description) :
    remedies.expected .missing d = .unavailable ∧
    remedies.expected d .missing = .unavailable := by
  cases d <;> exact ⟨rfl, rfl⟩

theorem remedies_pending (d : Description) (h : d ≠ .missing) :
    remedies.expected .pending d = .unresolved [.amendmentClaim, .terminationClaim] ∧
    remedies.expected d .pending = .unresolved [.amendmentClaim, .terminationClaim] := by
  cases d with
  | missing => exact (h rfl).elim
  | pending | known _ => exact ⟨rfl, rfl⟩

theorem appraisal_boundaries :
    appraisal.expected .established = .permitted [.appraisalPermission] ∧
    remedies.expected (.known 0) (.known 0) = .unavailable ∧
    remedies.expected (.known 0) (.known 1) = .permitted [.amendmentClaim, .terminationClaim] ∧
    remedies.expected .pending (.known 1) = .unresolved [.amendmentClaim, .terminationClaim] ∧
    remedies.expected .pending .missing = .unavailable := by decide

end CnLaw.Semantics.Auction.MandateReview
