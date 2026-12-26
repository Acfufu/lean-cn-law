import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 基础电信服务的替代履行与逾期罚款
[《中华人民共和国无障碍环境建设法》](https://gxca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_340a68cb6a8e45ae81c121630dd37346.html)
2023-06-28 通过，2023-09-01 施行。按同一经营者、同一事项核对。
-/

namespace CnLaw.Semantics.Social.AccessibilityOversight.TelecomService
open CnLaw CnLaw.Organization CnLaw.Organization.FactStatus

@[legal_source] def art34 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_029", "2023-06-28", .ordinary 34, "1"⟩
  quotation := "电信业务经营者提供基础电信服务时，应当为残疾人、老年人提供必要的语音、大字信息服务或者人工服务。"

@[legal_source] def art67 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_029", "2023-06-28", .ordinary 67, "1"⟩
  quotation := "电信业务经营者不依法提供无障碍信息服务的，由电信主管部门责令限期改正；逾期未改正的，处一万元以上十万元以下罚款。"

@[legal_model, legal_non_action] inductive Channel where
  | information
  | human
  deriving DecidableEq, Repr

@[legal_model] def channels : LegalModel (List Channel) :=
  art34.literalModel "必要的语音、大字信息服务与人工服务择一即可。"
    "按实际需要整体评价信息服务，不以具备某项设备功能推定满足需要。" [.information, .human]

@[legal_model] def channelMapping :=
  channels.mapAtoms
    [("电信业务经营者提供基础电信服务时，应当为残疾人、老年人提供必要的语音、大字信息服务", .information),
     ("或者人工服务", .human)]

@[norm_projection] def channelProjection :=
  channelMapping.statement .duty "电信业务经营者"
    (decode := channelMapping.decodeParts "或者" ["电信业务经营者提供基础电信服务时，应当", "或者"])
    (prerequisites := ["提供基础电信服务时"])
    (proceduralTiming := some "提供基础电信服务时")
    (variants := [(fun t => t.replace "或者" "和", none)])
    (wrongActors := ["电信主管部门"])

@[legal_model, legal_non_action] inductive Measure where
  | correction
  | fine
  deriving DecidableEq, Repr

@[legal_model] def measures : LegalModel (List Measure) :=
  art67.literalModel "电信主管部门责令限期改正，逾期未改正再处罚款。"
    "仅核本条两阶段，不合并第六十六条的通报批评。" [.correction, .fine]

@[legal_model] def measureMapping :=
  measures.mapAtoms
    [("电信业务经营者不依法提供无障碍信息服务的，由电信主管部门责令限期改正", .correction),
     ("逾期未改正的，处一万元以上十万元以下罚款", .fine)]

@[norm_projection] def measureProjection :=
  measureMapping.statement .penalty "电信主管部门"
    (decode := measureMapping.decodeParts "；"
      ["电信业务经营者不依法提供无障碍信息服务的，由电信主管部门", ""])
    (prerequisites := ["电信业务经营者不依法提供无障碍信息服务"])
    (proceduralTiming := some "限期")
    (quantityConstraint := some "一万元以上十万元以下")
    (variants := [(fun t => t.replace "十万元以下" "三万元以下", none)])
    (wrongActors := ["电信业务经营者"])

@[legal_model] structure Service where
  operator : FactStatus
  basic : FactStatus
  disabled : FactStatus
  elderly : FactStatus
  supplied : Channel → FactStatus

/-- 第三十四条明列的服务对象。其他有需求者的便利另见第二条第二款。 -/
@[legal_model] def Service.listedRecipient (s : Service) : FactStatus :=
  s.disabled.or s.elderly

@[legal_model] def duty : LegalModel (Service → FactStatus) :=
  art34.literalModel "基础电信服务中，残疾人、老年人任一身份即足。" "只核明列对象。"
    fun s => s.operator.and (s.basic.and s.listedRecipient)

@[legal_model] def breach : LegalModel (Service → FactStatus) :=
  art34.literalModel "适用且两种履行路径均未满足，才确认本条缺口。"
    "核查原服务发生时的履行情况，后续改正另查。"
    (fun s => (duty.expected s).and (any (channels.expected.map s.supplied)).not)
    (externalFacts := ["信息服务是否满足本次必要的语音、大字需求，人工服务是否实际满足需要。"])

theorem duty_scope (s : Service) :
    duty.expected s = .established ↔ s.operator = .established ∧ s.basic = .established ∧
      (s.disabled = .established ∨ s.elderly = .established) := by
  simp only [duty, Service.listedRecipient, LawSource.SourceText.literalModel, LegalModel.literal,
    and_eq_established_iff, or_eq_established_iff]

theorem duty_excluded (s : Service) :
    duty.expected s = .negated ↔ s.operator = .negated ∨ s.basic = .negated ∨
      (s.disabled = .negated ∧ s.elderly = .negated) := by
  simp only [duty, Service.listedRecipient, LawSource.SourceText.literalModel, LegalModel.literal,
    and_eq_negated_iff, or_eq_negated_iff]

theorem breach_iff (s : Service) :
    breach.expected s = .established ↔ duty.expected s = .established ∧
      s.supplied .information = .negated ∧ s.supplied .human = .negated := by
  simp only [breach, channels, LawSource.SourceText.literalModel, LegalModel.literal,
    List.map, any, or_negated, and_eq_established_iff, not_eq_established_iff, or_eq_negated_iff]

theorem breach_excluded (s : Service) :
    breach.expected s = .negated ↔ duty.expected s = .negated ∨
      s.supplied .information = .established ∨ s.supplied .human = .established := by
  simp only [breach, channels, LawSource.SourceText.literalModel, LegalModel.literal,
    List.map, any, or_negated, and_eq_negated_iff, not_eq_negated_iff, or_eq_established_iff]

/-- 其他依据限于同一事项中另已查明的不依法提供无障碍信息服务情形。
期限届满与否和期限内有无改正，均针对本案实际限改令。 -/
@[legal_model] structure File where
  service : Service
  otherFailure : FactStatus
  telecomAuthority : FactStatus
  ordered : FactStatus
  pastDeadline : FactStatus
  correctedInTime : FactStatus

@[legal_model] def basis : LegalModel (File → Measure → FactStatus) :=
  art67.literalModel "主管部门有责令依据不等于已发令。逾期仍未改正才进入罚款阶段。"
    "按所查机关、同一事项判断。以第三十四条未履行构成本条所称不依法提供为解释前提，保留其他依据。"
    (fun f m =>
      let ground := f.telecomAuthority.and
        ((breach.expected f.service).or (f.service.operator.and f.otherFailure))
      match m with
      | .correction => ground
      | .fine => ground.and (f.ordered.and (f.pastDeadline.and f.correctedInTime.not)))
    (externalFacts := ["其他违法依据、机关权限、限改令、是否已超过期限及期限内改正情况。"])

theorem order_iff (f : File) :
    basis.expected f .correction = .established ↔ f.telecomAuthority = .established ∧
      (breach.expected f.service = .established ∨
        (f.service.operator = .established ∧ f.otherFailure = .established)) := by
  simp only [basis, LawSource.SourceText.literalModel, LegalModel.literal,
    and_eq_established_iff, or_eq_established_iff]

theorem order_excluded (f : File) :
    basis.expected f .correction = .negated ↔ f.telecomAuthority = .negated ∨
      (breach.expected f.service = .negated ∧
        (f.service.operator = .negated ∨ f.otherFailure = .negated)) := by
  simp only [basis, LawSource.SourceText.literalModel, LegalModel.literal,
    and_eq_negated_iff, or_eq_negated_iff]

theorem fine_iff (f : File) :
    basis.expected f .fine = .established ↔ basis.expected f .correction = .established ∧
      f.ordered = .established ∧ f.pastDeadline = .established ∧
      f.correctedInTime = .negated := by
  change (basis.expected f .correction).and
    (f.ordered.and (f.pastDeadline.and f.correctedInTime.not)) = _ ↔ _
  simp only [and_eq_established_iff, not_eq_established_iff]

theorem fine_excluded (f : File) :
    basis.expected f .fine = .negated ↔ basis.expected f .correction = .negated ∨
      f.ordered = .negated ∨ f.pastDeadline = .negated ∨
      f.correctedInTime = .established := by
  change (basis.expected f .correction).and
    (f.ordered.and (f.pastDeadline.and f.correctedInTime.not)) = _ ↔ _
  simp only [and_eq_negated_iff, not_eq_negated_iff]

@[legal_model] def admissible : LegalModel (File → Nat → FactStatus) :=
  art67.literalModel "拟处罚款须有罚款依据且在一万元至十万元之间，含两端。"
    "单位为分。只判断本条通常幅度，不决定具体金额。"
    fun f fen => if 1000000 ≤ fen ∧ fen ≤ 10000000 then basis.expected f .fine else .negated

theorem admissible_iff (f : File) (n : Nat) :
    admissible.expected f n = .established ↔
      (1000000 ≤ n ∧ n ≤ 10000000) ∧ basis.expected f .fine = .established := by
  simp only [admissible, LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> rename_i h <;> simp [h]

theorem amount_pending (f : File) (n : Nat) :
    admissible.expected f n = .undetermined ↔
      (1000000 ≤ n ∧ n ≤ 10000000) ∧ basis.expected f .fine = .undetermined := by
  simp only [admissible, LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> rename_i h <;> simp [h]

theorem cent_edges (f : File) :
    admissible.expected f 999999 = .negated ∧
    admissible.expected f 1000000 = basis.expected f .fine ∧
    admissible.expected f 10000000 = basis.expected f .fine ∧
    admissible.expected f 10000001 = .negated := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 老年人身份已核实。信息服务未满足需要时，人工履行的证据可直接改变最终金额判断。 -/
theorem human_alternative (d h : FactStatus) :
    let s : Service := ⟨.established, .established, d, .established,
      fun | .information => .negated | .human => h⟩
    let f : File := ⟨s, .negated, .established, .established, .established, .negated⟩
    duty.expected s = .established ∧ admissible.expected f 1000000 = h.not := by
  cases d <;> cases h <;> decide

theorem independent_ground (s : Service) (op : s.operator = .established)
    (late fixed : FactStatus) :
    let f : File := ⟨s, .established, .established, .negated, late, fixed⟩
    basis.expected f .correction = .established ∧ basis.expected f .fine = .negated := by
  exact ⟨(order_iff _).mpr ⟨rfl, .inr ⟨op, rfl⟩⟩,
    (fine_excluded _).mpr (.inr (.inl rfl))⟩

/-- 同一残疾用户未获两种服务。期限未过、逾期证据未齐和及时改正彼此有别。 -/
theorem deadline_cases (other : FactStatus) :
    let s : Service := ⟨.established, .established, .established, .negated, fun _ => .negated⟩
    let check := fun late fixed =>
      admissible.expected ⟨s, other, .established, .established, late, fixed⟩ 10000000
    check .negated .negated = .negated ∧
    check .undetermined .negated = .undetermined ∧
    check .undetermined .established = .negated ∧
    check .established .undetermined = .undetermined ∧
    check .established .negated = .established := by
  cases other <;> decide

/-- 两项执法依据同时成立，等价于罚款阶段的全部条件成立。 -/
theorem both_measures (f : File) :
    all (measures.expected.map (basis.expected f)) = .established ↔
      basis.expected f .correction = .established ∧ f.ordered = .established ∧
        f.pastDeadline = .established ∧ f.correctedInTime = .negated := by
  simp only [measures, LawSource.SourceText.literalModel, LegalModel.literal, List.map,
    all, and_established, and_eq_established_iff, fine_iff, and_self_left]

end CnLaw.Semantics.Social.AccessibilityOversight.TelecomService
