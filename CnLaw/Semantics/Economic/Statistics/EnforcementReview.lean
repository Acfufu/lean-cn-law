import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国统计法》统计违法查处与处罚救济
2024-09-13 修正，第36、49、51条。
https://www.stats.gov.cn/xxgk/zcfggz/tjfl2020/202410/P020241211632705411409.pdf

每次核对同一违法事件。组织实施调查者和作出处罚者分别取证。
-/

namespace CnLaw.Semantics.Economic.Statistics.EnforcementReview
open CnLaw CnLaw.Organization CnLaw.LawSource

/-- 第36条列举的职能和转致。 -/
@[legal_model, legal_non_action] inductive Mandate where
  | oversight | majorCase | localCase | organizer | refer
  deriving DecidableEq, Repr

/-- 第49条的两条救济路径。 -/
@[legal_model, legal_non_action] inductive Remedy where
  | reconsideration | litigation
  deriving DecidableEq, Repr

/-- 按统计法的机关类别核对。local 限县级以上地方人民政府统计机构。 -/
@[legal_model, legal_non_action] inductive Agency where
  | bureau | dispatched | local | outside
  deriving DecidableEq, Repr

@[legal_model] def national : LegalModel (List Mandate) :=
  (SourceText.inEdition ⟨"cn_05_003", "2024-09-13"⟩ (.ordinary 36) "1"
    "国家统计局组织管理全国统计工作的监督检查，查处重大统计违法行为。").literalModel
    "全国监督检查的组织管理与重大案件查处分开核对。"
    "限第36条第1款。" [.oversight, .majorCase]

@[legal_model] def nationalTerms : LegalModel.EnumerationMapping national :=
  national.mapSingleExplicit
    "国家统计局组织管理全国统计工作的监督检查，查处重大统计违法行为"
    [.oversight, .majorCase]

@[norm_projection] def nationalProjection : LegalModel.EnumerationProjection national :=
  nationalTerms.statement .authority "国家统计局"
    (decode := nationalTerms.decodeExact
      "组织管理全国统计工作的监督检查，查处重大统计违法行为"
      "国家统计局组织管理全国统计工作的监督检查，查处重大统计违法行为")

@[legal_model] def territorial : LegalModel (List Mandate) :=
  (SourceText.inEdition ⟨"cn_05_003", "2024-09-13"⟩ (.ordinary 36) "2"
    "县级以上地方人民政府统计机构依法查处本行政区域内发生的统计违法行为。但是，国家统计局派出的调查机构组织实施的统计调查活动中发生的统计违法行为，由组织实施该项统计调查的调查机构负责查处。").literalModel
    "属地规则让位于组织实施该项调查的派出调查机构的查处职责。"
    "限第36条第2款。" [.localCase, .organizer]

@[legal_model] def territorialTerms : LegalModel.EnumerationMapping territorial :=
  territorial.mapSingleExplicit
    "县级以上地方人民政府统计机构依法查处本行政区域内发生的统计违法行为。但是，国家统计局派出的调查机构组织实施的统计调查活动中发生的统计违法行为，由组织实施该项统计调查的调查机构负责查处"
    [.localCase, .organizer]

@[norm_projection] def territorialProjection : LegalModel.EnumerationProjection territorial :=
  territorialTerms.statement .authority "县级以上地方人民政府统计机构"
    (decode := territorialTerms.decodeExact
      "依法查处本行政区域内发生的统计违法行为"
      "县级以上地方人民政府统计机构依法查处本行政区域内发生的统计违法行为。但是，国家统计局派出的调查机构组织实施的统计调查活动中发生的统计违法行为，由组织实施该项统计调查的调查机构负责查处")
    (exceptions := ["国家统计局派出的调查机构组织实施的统计调查活动中发生的统计违法行为，由组织实施该项统计调查的调查机构负责查处"])

@[legal_model] def special : LegalModel (List Mandate) :=
  (SourceText.inEdition ⟨"cn_05_003", "2024-09-13"⟩ (.ordinary 36) "3"
    "法律、行政法规对有关部门查处统计违法行为另有规定的，从其规定。").literalModel
    "对有关部门查处另有规定时转查该法律或行政法规。"
    "限第36条第3款。" [.refer]

@[legal_model] def specialTerms : LegalModel.EnumerationMapping special :=
  special.mapSingleExplicit
    "法律、行政法规对有关部门查处统计违法行为另有规定的，从其规定"
    [.refer]

@[norm_projection] def specialProjection : LegalModel.EnumerationProjection special :=
  specialTerms.statement .other "有关部门"
    (decode := specialTerms.decodeExact
      "查处统计违法行为，法律、行政法规另有规定的，从其规定"
      "法律、行政法规对有关部门查处统计违法行为另有规定的，从其规定")
    (prerequisites := ["法律、行政法规对有关部门查处统计违法行为另有规定"])

@[legal_model] def choices : LegalModel (List Remedy) :=
  (SourceText.inEdition ⟨"cn_05_003", "2024-09-13"⟩ (.ordinary 49) "1"
    "当事人对县级以上人民政府统计机构作出的行政处罚决定不服的，可以依法申请行政复议或者提起行政诉讼。").literalModel
    "当事人可依法选择行政复议或行政诉讼。"
    "限第49条第1款第一句。" [.reconsideration, .litigation]

@[legal_model] def choicesTerms : LegalModel.EnumerationMapping choices :=
  choices.mapSingleExplicit
    "当事人对县级以上人民政府统计机构作出的行政处罚决定不服的，可以依法申请行政复议或者提起行政诉讼"
    [.reconsideration, .litigation]

@[norm_projection] def choicesProjection : LegalModel.EnumerationProjection choices :=
  choicesTerms.statement .right "当事人"
    (decode := choicesTerms.decodeExact
      "对行政处罚决定不服的，可以依法申请行政复议或者提起行政诉讼"
      "当事人对县级以上人民政府统计机构作出的行政处罚决定不服的，可以依法申请行政复议或者提起行政诉讼")
    (prerequisites := ["对县级以上人民政府统计机构作出的行政处罚决定不服"])

@[legal_model] def recipient : LegalModel (List Agency) :=
  (SourceText.inEdition ⟨"cn_05_003", "2024-09-13"⟩ (.ordinary 49) "1"
    "对国家统计局派出的调查机构作出的行政处罚决定不服的，向国家统计局申请行政复议。").literalModel
    "对派出调查机构处罚申请复议时向国家统计局提出。"
    "限第49条第1款第二句。" [.bureau]

@[legal_model] def recipientTerms : LegalModel.EnumerationMapping recipient :=
  recipient.mapSingleExplicit
    "对国家统计局派出的调查机构作出的行政处罚决定不服的，向国家统计局申请行政复议"
    [.bureau]

@[norm_projection] def recipientProjection : LegalModel.EnumerationProjection recipient :=
  recipientTerms.statement .procedure "当事人"
    (decode := recipientTerms.decodeExact
      "向国家统计局申请行政复议"
      "对国家统计局派出的调查机构作出的行政处罚决定不服的，向国家统计局申请行政复议")
    (prerequisites := ["对国家统计局派出的调查机构作出的行政处罚决定不服"])

@[legal_model] def agencies : LegalModel (List Agency) :=
  (SourceText.inEdition ⟨"cn_05_003", "2024-09-13"⟩ (.ordinary 51) "1"
    "本法所称县级以上人民政府统计机构，是指国家统计局及其派出的调查机构、县级以上地方人民政府统计机构。").literalModel
    "本法定义覆盖国家统计局、其派出调查机构及县级以上地方政府统计机构。"
    "限第51条第1款。" [.bureau, .dispatched, .local]

@[legal_model] def agenciesTerms : LegalModel.EnumerationMapping agencies :=
  agencies.mapSingleExplicit
    "本法所称县级以上人民政府统计机构，是指国家统计局及其派出的调查机构、县级以上地方人民政府统计机构"
    [.bureau, .dispatched, .local]

@[norm_projection] def agenciesProjection : LegalModel.EnumerationProjection agencies :=
  agenciesTerms.statement .composition "县级以上人民政府统计机构"
    (decode := agenciesTerms.decodeExact
      "是指国家统计局及其派出的调查机构、县级以上地方人民政府统计机构"
      "本法所称县级以上人民政府统计机构，是指国家统计局及其派出的调查机构、县级以上地方人民政府统计机构")

/-- 调查活动内发生且由派出机构组织实施，编号只作同一性比较。 -/
@[legal_model, legal_non_action] inductive Origin where
  | ordinary
  | survey (organizer : Option Nat)
  | unresolved
  deriving DecidableEq, Repr

/-- 职能按机关分别查询。属地输入针对本次被核对的地方统计机构。 -/
@[legal_model, legal_non_action] inductive Inquiry where
  | nationalOversight
  | nationalCase (major : FactStatus)
  | localCase (inArea : FactStatus)
  | branchCase (branch : Nat)
  deriving DecidableEq, Repr

/-- 转查特别规定不推定具体承办机关。 -/
@[legal_model, legal_non_action] inductive Answer where
  | followOtherLaw
  | checkOtherLaw
  | applies (status : FactStatus)
  deriving DecidableEq, Repr

@[legal_model] def allocation : LegalModel (FactStatus → Origin → Inquiry → Answer) :=
  ⟨{ special.reading with
     conclusion := "组织管理全国监督检查独立于具体查处。个案另有规定先转查，否则重大性和调查来源分别控制国家和地方分支。"
     scopeNote := "另有规定指已确认适用于所问查处事项的法律或行政法规。重大与派出调查均成立时保留两项依据。"
     supporting := [⟨national.reading.source, .relatedProvision, "全国组织管理和重大案件。"⟩,
       ⟨territorial.reading.source, .relatedProvision, "属地查处及组织实施者例外。"⟩]
     externalFacts := ["特别规定是否适用、是否重大、发生地、组织实施者及事件与调查的联系。"] },
   fun other origin question => match question, other with
   | .nationalOversight, _ => .applies .established
   | _, .established => .followOtherLaw
   | _, .undetermined => .checkOtherLaw
   | .nationalCase major, .negated => .applies major
   | .localCase here, .negated => .applies (match origin with
     | .ordinary => here
     | .survey _ => .negated
     | .unresolved => here.and .undetermined)
   | .branchCase id, .negated => .applies (match origin with
     | .ordinary => .negated
     | .survey (some who) => if id = who then .established else .negated
     | .survey none | .unresolved => .undetermined)⟩

theorem priority (o : Origin) (q : Inquiry) (h : q ≠ .nationalOversight) :
    allocation.expected .established o q = .followOtherLaw ∧
    allocation.expected .undetermined o q = .checkOtherLaw := by
  cases q <;> first | exact (h rfl).elim | exact ⟨rfl, rfl⟩

theorem national_scope (o : Origin) (other major : FactStatus) :
    allocation.expected other o .nationalOversight = .applies .established ∧
    allocation.expected .negated o (.nationalCase major) = .applies major :=
  ⟨rfl, rfl⟩

theorem local_iff (o : Origin) (here : FactStatus) :
    (allocation.expected .negated o (.localCase here) = .applies .established ↔
      o = .ordinary ∧ here = .established) ∧
    (allocation.expected .negated o (.localCase here) = .applies .negated ↔
      here = .negated ∨ (∃ id, o = .survey id)) := by
  cases o <;> cases here <;> simp [allocation, FactStatus.and]

/-- 已排除第3款转致时，待核的是发生地或第2款但书的适用事实。 -/
theorem local_pending_iff (o : Origin) (here : FactStatus) :
    allocation.expected .negated o (.localCase here) = .applies .undetermined ↔
      (o = .ordinary ∧ here = .undetermined) ∨
      (o = .unresolved ∧ here ≠ .negated) := by
  cases o <;> cases here <;> simp [allocation, FactStatus.and]

theorem organizer_identity (id who : Nat) :
    allocation.expected .negated (.survey (some who)) (.branchCase id) =
      .applies (if id = who then .established else .negated) := rfl

theorem partial_origin (id : Nat) (here : FactStatus) :
    allocation.expected .negated (.survey none) (.localCase here) = .applies .negated ∧
    allocation.expected .negated (.survey none) (.branchCase id) = .applies .undetermined ∧
    allocation.expected .negated .unresolved (.branchCase id) = .applies .undetermined ∧
    allocation.expected .negated .ordinary (.branchCase id) = .applies .negated :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem concurrent_grounds :
    allocation.expected .negated (.survey (some 7)) (.nationalCase .established) = .applies .established ∧
    allocation.expected .negated (.survey (some 7)) (.localCase .established) = .applies .negated ∧
    allocation.expected .negated (.survey (some 7)) (.branchCase 7) = .applies .established ∧
    allocation.expected .negated (.survey (some 7)) (.branchCase 8) = .applies .negated := by
  decide

/-- 任一处罚机关类别的法定范围。 -/
@[legal_model] def covered : LegalModel (Agency → Bool) :=
  ⟨{ agencies.reading with
     conclusion := "逐一比对第51条明列的机构类别。"
     scopeNote := "县级纳入，乡镇统计岗位本身不在列。" },
   fun a => agencies.expected.contains a⟩

theorem covered_iff (a : Agency) :
    covered.expected a = true ↔ a = .bureau ∨ a = .dispatched ∨ a = .local := by
  cases a <;> decide

/-- 处罚机关已查明、仅查明在第51条内、连范围也未查明。 -/
@[legal_model, legal_non_action] inductive Issuer where
  | known (agency : Agency)
  | withinScope
  | unresolved
  deriving DecidableEq, Repr

/-- 对选择复议者，第49条第二句是否指定受理机关。 -/
@[legal_model, legal_non_action] inductive Destination where
  | named (agency : Agency)
  | unspecified
  | pending
  deriving DecidableEq, Repr

/-- 分开表示条文未触发、待查，以及已能列明的选择。 -/
@[legal_model, legal_non_action] inductive Relief where
  | outside
  | pending
  | available (options : List Remedy) (review : Destination)
  deriving DecidableEq, Repr

@[legal_model] def relief : LegalModel (Issuer → FactStatus → Relief) :=
  ⟨{ choices.reading with
     conclusion := "先核当事人对行政处罚决定不服和机关范围，再按实际处罚者确定复议特别指向。"
     scopeNote := "仅列本条救济选项。未指定机关不排除复议，另核法定程序。"
     supporting := [⟨recipient.reading.source, .relatedProvision, "派出调查机构处罚的复议机关。"⟩,
       ⟨agencies.reading.source, .relatedProvision, "处罚机关范围。"⟩]
     externalFacts := ["实际作出处罚的机关、当事人对该行政处罚决定不服。"] },
   fun issuer challenge =>
     let scope := match issuer with
       | .known a => if covered.expected a then FactStatus.established else .negated
       | .withinScope => .established
       | .unresolved => .undetermined
     match challenge.and scope with
     | .negated => .outside
     | .undetermined => .pending
     | .established => .available choices.expected (match issuer with
       | .known .dispatched => .named (recipient.expected.headD .outside)
       | .known _ => .unspecified
       | _ => .pending)⟩

theorem options_iff (i : Issuer) (c : FactStatus) (opts : List Remedy) (d : Destination) :
    relief.expected i c = .available opts d ↔
      c = .established ∧ opts = [.reconsideration, .litigation] ∧
      ((i = .known .dispatched ∧ d = .named .bureau) ∨
       ((i = .known .bureau ∨ i = .known .local) ∧ d = .unspecified) ∨
       (i = .withinScope ∧ d = .pending)) := by
  have opt : choices.expected = [.reconsideration, .litigation] := rfl
  have dest : recipient.expected = [.bureau] := rfl
  cases i with
  | known a => cases a <;> cases c <;>
      simp [relief, covered_iff, opt, dest, FactStatus.and] <;> grind
  | _ => cases c <;> simp [relief, opt, FactStatus.and] <;> grind

theorem outside_iff (i : Issuer) (c : FactStatus) :
    relief.expected i c = .outside ↔ c = .negated ∨ i = .known .outside := by
  cases i with
  | known a => cases a <;> cases c <;> decide
  | _ => cases c <;> decide

theorem pending_iff (i : Issuer) (c : FactStatus) :
    relief.expected i c = .pending ↔
      (c = .undetermined ∧ i ≠ .known .outside) ∨
      (c = .established ∧ i = .unresolved) := by
  cases i with
  | known a => cases a <;> cases c <;> decide
  | _ => cases c <;> decide

theorem partial_issuer :
    relief.expected .unresolved .established = .pending ∧
    relief.expected (.known .dispatched) .undetermined = .pending ∧
    relief.expected .withinScope .established = .available [.reconsideration, .litigation] .pending ∧
    relief.expected (.known .outside) .undetermined = .outside := by
  decide

/-- 同一派出机构组织的调查，复议去向仍须回到处罚决定本身。 -/
theorem decision_controls (who : Nat) :
    allocation.expected .negated (.survey (some who)) (.branchCase who) = .applies .established ∧
    relief.expected (.known .dispatched) .established =
      .available [.reconsideration, .litigation] (.named .bureau) ∧
    relief.expected (.known .local) .established =
      .available [.reconsideration, .litigation] .unspecified := by
  rw [organizer_identity, ite_eq_left rfl]
  exact ⟨rfl, rfl, rfl⟩

/- 原文中的职能和救济已由六个投影核对。以下按同一款句把具体查询和
   实际计算结果配对。7 只用作组织者和被查询机构相同的见证。 -/

attribute [legal_auxiliary "第51条列举之外的输入，仅用于排除本法定义的适用"] Agency.outside
attribute [legal_auxiliary "尚不能判断是否在派出机构组织实施的调查中发生"] Origin.unresolved
attribute [legal_auxiliary "第36条第3款特别规定适用性待查，尚未发生转致判断"] Answer.checkOtherLaw
attribute [legal_auxiliary "仅确认落入第51条定义，未查明实际处罚者类别"] Issuer.withinScope
attribute [legal_auxiliary "尚不能确认处罚者是否落入第51条定义"] Issuer.unresolved
attribute [legal_auxiliary "第49条第二句未给本类处罚指定复议机关，不排除其他依据"] Destination.unspecified
attribute [legal_auxiliary "是否为派出调查机构处罚仍待核实"] Destination.pending
attribute [legal_auxiliary "第49条触发前提已有否定证据，仅排除本条"] Relief.outside
attribute [legal_auxiliary "第49条触发前提未查清且无否定证据"] Relief.pending

@[legal_model] def nationalInquiries : LegalModel (List Inquiry) :=
  ⟨national.reading, [.nationalOversight, .nationalCase .established]⟩

@[legal_model] def nationalInquiryTerms : LegalModel.EnumerationMapping nationalInquiries :=
  nationalInquiries.mapAtoms
    [("组织管理全国统计工作的监督检查", .nationalOversight),
     ("查处重大统计违法行为", .nationalCase .established)]

@[legal_model] def territorialCases : LegalModel (List (Origin × Inquiry × Answer)) :=
  ⟨{ territorial.reading with
     scopeNote := "第36条第2款。排除另有规定，分别核对无但书情形和调查组织者同一的情形。编号仅作同一性见证。" },
   [(.ordinary, .localCase .established, allocation.expected .negated .ordinary (.localCase .established)),
    (.survey (some 7), .branchCase 7, allocation.expected .negated (.survey (some 7)) (.branchCase 7))]⟩

@[legal_model] def territorialCaseTerms : LegalModel.EnumerationMapping territorialCases :=
  territorialCases.mapAtoms
    [("县级以上地方人民政府统计机构依法查处本行政区域内发生的统计违法行为",
       (.ordinary, .localCase .established, .applies .established)),
     ("国家统计局派出的调查机构组织实施的统计调查活动中发生的统计违法行为，由组织实施该项统计调查的调查机构负责查处",
       (.survey (some 7), .branchCase 7, .applies .established))]

@[legal_model] def referral : LegalModel (List Answer) :=
  ⟨special.reading, [allocation.expected .established .unresolved (.localCase .undetermined)]⟩

@[legal_model] def referralTerms : LegalModel.EnumerationMapping referral :=
  referral.mapSingleExplicit "法律、行政法规对有关部门查处统计违法行为另有规定的，从其规定"
    [.followOtherLaw]

@[legal_model] def dispatchedRelief : LegalModel (List (Issuer × Relief)) :=
  ⟨{ recipient.reading with
     conclusion := "派出调查机构处罚仍有两种救济，选择复议时向国家统计局申请。"
     supporting := [⟨choices.reading.source, .relatedProvision, "同款第一句规定救济选择。"⟩,
       ⟨agencies.reading.source, .relatedProvision, "派出调查机构在定义范围内。"⟩] },
   [(.known .dispatched, relief.expected (.known .dispatched) .established)]⟩

@[legal_model] def dispatchedReliefTerms : LegalModel.EnumerationMapping dispatchedRelief :=
  dispatchedRelief.mapSingleExplicit
    "对国家统计局派出的调查机构作出的行政处罚决定不服的，向国家统计局申请行政复议"
    [(.known .dispatched, .available [.reconsideration, .litigation] (.named .bureau))]

end CnLaw.Semantics.Economic.Statistics.EnforcementReview
