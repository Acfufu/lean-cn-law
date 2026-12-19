import CnLaw.Semantics.Administrative.StateSecrets.Terms

/-!
# 《中华人民共和国保守国家秘密法》涉密系统与人员管理
2024-02-27 修订，2024-05-01 施行。第30、31、42至45条节选。
https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_4870c40a6f8249389684d03786d41639.html
配套判断限实施条例自2024-09-01施行后的适用情形。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2024/art_8f6dddff03bf45eb907697833dab7eb9.html

先查系统保护、启用和使用行为，再查委托、任聘、在岗监督和出境。
每次针对同一事项。单项证据欠缺或互相矛盾填未定。否定仅针对所问条件。
-/
namespace CnLaw.Semantics.StateSecrets.Personnel
open CnLaw CnLaw.Organization Terms

@[legal_auxiliary "复用三值析取的成立条件，避免在各证明中展开内核分支"]
private theorem eitherYes (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-! ## 第30条　分级与启用 -/

/-- 沿用国家秘密的密级作比较尺度。最高密级和实际保护等级分别取证。 -/
@[legal_model] def protection : LegalModel (Option Grade → Option Grade → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 30 "1"
       "存储、处理国家秘密的计算机信息系统（以下简称涉密信息系统）按照涉密程度实行分级保护。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "moj-1728" "中华人民共和国保守国家秘密法实施条例", "2024-09-01", 32, "1"⟩,
       "涉密信息系统按照涉密程度分为绝密级、机密级、秘密级。机关、单位应当根据涉密信息系统存储、处理信息的最高密级确定保护等级，按照分级保护要求采取相应的安全保密防护措施。"⟩, .companionNorm, "确定等级的依据及配套防护。"⟩]
     conclusion := "保护等级按所存储、处理信息的最高密级确定，还须采取对应防护措施。"
     scopeNote := "只核对涉密信息系统的等级对应及防护，不从人员类别推定密级。"
     externalFacts := ["最高密级、保护等级、相应措施。"] },
   fun highest actual measures =>
     match highest, actual with
     | some h, some a => (FactStatus.ofBool (decide (h = a))).and measures
     | _, _ => .undetermined⟩

theorem protection_iff (h a : Grade) (m : FactStatus) :
    protection.expected (some h) (some a) m = .established ↔ h = a ∧ m = .established := by
  cases h <;> cases a <;> cases m <;> decide

theorem unknown_grade (g : Option Grade) (m : FactStatus) :
    protection.expected none g m = .undetermined ∧
    protection.expected g none m = .undetermined := by cases g <;> exact ⟨rfl, rfl⟩

/-- 以拟投入使用时点为界，两个程序事实均指此前已经完成。 -/
@[legal_model] def commissioning : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 30 "3"
       "涉密信息系统应当按照规定，经检查合格后，方可投入使用"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "moj-1728" "中华人民共和国保守国家秘密法实施条例", "2024-09-01", 33, "1"⟩,
       "涉密信息系统应当由国家保密行政管理部门设立或者授权的机构进行检测评估，并经设区的市级以上保密行政管理部门审查合格，方可投入使用。"⟩, .companionNorm, "普通测评审查要求。"⟩,
       ⟨⟨⟨.pending "moj-1728" "中华人民共和国保守国家秘密法实施条例", "2024-09-01", 33, "2"⟩,
       "公安机关、国家安全机关的涉密信息系统测评审查工作按照国家保密行政管理部门会同国务院公安、国家安全部门制定的有关规定执行。"⟩, .companionNorm, "专门规定的适用主体。"⟩]
     conclusion := "普通路径须由设立或授权的机构检测评估，且经设区的市级以上保密行政管理部门审查合格。"
     scopeNote := "公安机关、国家安全机关的系统另循专门规定。路径未明或适用专门规定时，本判断未定。"
     externalFacts := ["是否适用专门规定，同一检测机构由国家保密行政管理部门设立或授权的事实，已检测评估、已由法定层级部门审查合格。"] },
   fun special created authorized assessed passed =>
     if special = .negated then (created.or authorized).and (assessed.and passed)
     else .undetermined⟩

theorem ordinary_checks (c a e p : FactStatus) :
    commissioning.expected .negated c a e p = .established ↔
      (c = .established ∨ a = .established) ∧ e = .established ∧ p = .established := by
  simp only [commissioning, ite_true, FactStatus.and_eq_established_iff, eitherYes]

theorem ordinary_checks_negated_iff (c a e p : FactStatus) :
    commissioning.expected .negated c a e p = .negated ↔
      (c = .negated ∧ a = .negated) ∨ e = .negated ∨ p = .negated := by
  have andNo (x y : FactStatus) :
      x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp only [commissioning, ite_true, andNo, FactStatus.or_eq_negated_iff]

theorem ordinary_checks_undetermined_iff (c a e p : FactStatus) :
    commissioning.expected .negated c a e p = .undetermined ↔
      ¬ ((c = .established ∨ a = .established) ∧ e = .established ∧ p = .established) ∧
      ¬ ((c = .negated ∧ a = .negated) ∨ e = .negated ∨ p = .negated) := by
  rw [← ordinary_checks, ← ordinary_checks_negated_iff]
  cases commissioning.expected .negated c a e p <;> decide

-- 仅获授权的机构已完成检测评估。把事后才合格判为待核会违反普通路径的否定充要式。
example : commissioning.expected .negated .negated .established .established .negated = .negated := rfl
example : commissioning.expected .negated .negated .established .established .undetermined = .undetermined := rfl
example : commissioning.expected .negated .negated .established .established .established = .established := rfl

theorem special_route (s c a e p : FactStatus) (hs : s ≠ .negated) :
    commissioning.expected s c a e p = .undetermined := by simp [commissioning, hs]

/-- 等级和防护均符合，检测也已完成，仍不能以事后审查补足启用前的要求。 -/
theorem late_review (g : Grade) (a : FactStatus) :
    protection.expected (some g) (some g) .established = .established ∧
    commissioning.expected .negated .established a .established .negated = .negated := by
  cases g <;> cases a <;> decide

/-! ## 第31条　任何组织和个人的三类行为分别判断 -/

@[legal_model] def connection : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 31 "1.1"
       "（一）未按照国家保密规定和标准采取有效保密措施，将涉密信息系统、涉密信息设备接入互联网及其他公共信息网络；"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_013", "2024-05-01"⟩ 31 "1"
       "任何组织和个人不得有下列行为：", .relatedProvision, "禁止的主体和效力。"⟩]
     conclusion := "将涉密信息系统或涉密信息设备接入互联网或其他公共信息网络，且未按规定和标准采取有效保密措施，才命中本项。"
     scopeNote := "仅判断本项禁止行为，不推定其他行为合法或直接决定责任。"
     externalFacts := ["将涉密信息系统或涉密信息设备接入互联网或其他公共信息网络的事实，以及对该行为按国家保密规定和标准采取有效保密措施的情况。"] },
   fun conduct protectedByMeasures => conduct.and protectedByMeasures.not⟩

@[legal_model] def exchange : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 31 "1.2"
       "（二）未按照国家保密规定和标准采取有效保密措施，在涉密信息系统、涉密信息设备与互联网及其他公共信息网络之间进行信息交换；"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_013", "2024-05-01"⟩ 31 "1"
       "任何组织和个人不得有下列行为：", .relatedProvision, "禁止的主体和效力。"⟩]
     conclusion := "在涉密信息系统或涉密信息设备与互联网或其他公共信息网络之间交换信息，且未按规定和标准采取有效保密措施，才命中本项。"
     scopeNote := "仅判断本项禁止行为，不推定其他行为合法或直接决定责任。"
     externalFacts := ["在涉密信息系统或涉密信息设备与互联网或其他公共信息网络之间交换信息的事实，以及对该行为按国家保密规定和标准采取有效保密措施的情况。"] },
   fun conduct protectedByMeasures => conduct.and protectedByMeasures.not⟩

@[legal_model] def unclassified : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 31 "1.3"
       "（三）使用非涉密信息系统、非涉密信息设备存储或者处理国家秘密；"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_013", "2024-05-01"⟩ 31 "1"
       "任何组织和个人不得有下列行为：", .relatedProvision, "禁止的主体和效力。"⟩]
     conclusion := "存储或处理任一成立即命中本项，不引入前两项的措施条件。"
     scopeNote := "仅判断本项禁止行为，不推定其他行为合法或直接决定责任。"
     externalFacts := ["使用非涉密信息系统或非涉密信息设备存储国家秘密、处理国家秘密。"] },
   fun stored processed => stored.or processed⟩

theorem network_prohibitions (c x m n : FactStatus) :
    (connection.expected c m = .established ↔ c = .established ∧ m = .negated) ∧
    (exchange.expected x n = .established ↔ x = .established ∧ n = .negated) := by
  constructor
  · cases c <;> cases m <;> decide
  · cases x <;> cases n <;> decide

theorem independent_storage (s p : FactStatus) :
    connection.expected .established .established = .negated ∧
    exchange.expected .established .undetermined = .undetermined ∧
    (unclassified.expected s p = .established ↔ s = .established ∨ p = .established) :=
  ⟨rfl, rfl, eitherYes s p⟩

/-! ## 第42至44条　委托、任聘与在岗监督 -/

@[legal_model] def entrustment : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 42 "2"
       "机关、单位委托企业事业单位从事涉及国家秘密的业务，应当与其签订保密协议，提出保密要求，采取保密措施。"
     methods := [.literal]
     conclusion := "协议、提出要求、采取措施须分别履行。"
     scopeNote := "仅检查机关、单位委托企业事业单位从事涉密业务时的三项义务。"
     externalFacts := ["本款委托关系是否成立，与受托方签约、提出要求、采取措施。"] },
   fun covered agreement requirements measures =>
     if covered = .established then agreement.and (requirements.and measures)
     else .undetermined⟩

theorem entrustment_iff (a r m : FactStatus) :
    entrustment.expected .established a r m = .established ↔
      a = .established ∧ r = .established ∧ m = .established := by
  simp only [entrustment, ite_true, FactStatus.and_eq_established_iff]

/-- 涉密岗位人员的管理类别，依次为核心、重要、一般。 -/
@[legal_model, legal_non_action] inductive Category where
  | core | important | general
  deriving DecidableEq

@[legal_model] def categories : LegalModel (List Category) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 43 "1"
       "核心涉密人员、重要涉密人员和一般涉密人员"
     methods := [.literal]
     conclusion := "三类均属涉密人员。"
     scopeNote := "仅列人员类别，不与国家秘密的密级逐级对应。" },
   [.core, .important, .general]⟩

@[legal_model] def categoryTerms : LegalModel.EnumerationMapping categories :=
  { entries := [("核心涉密人员", [.core]), ("重要涉密人员", [.important]), ("一般涉密人员", [.general])] }

@[legal_model] def classification : LegalModel (FactStatus → Option Category → Option Category → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 43 "1"
       "在涉密岗位工作的人员（以下简称涉密人员），按照涉密程度分为核心涉密人员、重要涉密人员和一般涉密人员，实行分类管理。"
     methods := [.literal]
     conclusion := "在涉密岗位工作的人员须按涉密程度分类管理，核对实际管理类别是否与应属类别相同。"
     scopeNote := "任一类别不明或涉密岗位身份未确认时未定。"
     externalFacts := ["在涉密岗位工作、按涉密程度核定的类别、实际管理类别。"] },
   fun onPost required actual =>
     match onPost, required, actual with
     | .established, some r, some a => FactStatus.ofBool (decide (r = a))
     | _, _, _ => .undetermined⟩

theorem classification_iff (r a : Category) :
    r ∈ categories.expected ∧
    (classification.expected .established (some r) (some a) = .established ↔ r = a) := by
  cases r <;> cases a <;> decide

theorem incomplete_classification (s : FactStatus) (c : Option Category) :
    classification.expected s none c = .undetermined ∧
    classification.expected s c none = .undetermined := by
  cases s <;> cases c <;> exact ⟨rfl, rfl⟩

@[legal_model] def appointmentBar : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 43 "2"
       "任用、聘用涉密人员应当按照国家有关规定进行审查。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "moj-1728" "中华人民共和国保守国家秘密法实施条例", "2024-09-01", 50, "1"⟩,
       "机关、单位应当依法确定涉密岗位，对拟任用、聘用到涉密岗位工作的人员进行上岗前保密审查，确认其是否具备在涉密岗位工作的条件和能力。未通过保密审查的，不得任用、聘用到涉密岗位工作。"⟩, .companionNorm, "明确审查时点与未通过的效果。"⟩]
     conclusion := "对拟任用或聘用到涉密岗位者，未通过上岗前保密审查即不得任聘。"
     scopeNote := "只问此项禁止，不将通过审查视为已经任聘。"
     externalFacts := ["拟任聘到涉密岗位、已通过上岗前保密审查。"] },
   fun candidate passed =>
     if candidate = .established then passed.not else .undetermined⟩

@[legal_model] def trainingPledge : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 43 "3"
       "涉密人员应当具有良好的政治素质和品行，经过保密教育培训，具备胜任涉密岗位的工作能力和保密知识技能，签订保密承诺书，严格遵守国家保密规定，承担保密责任。"
     methods := [.literal]
     conclusion := "教育培训与签订承诺书均须落实。"
     scopeNote := "仅检查涉密人员的这两项要求，不评价政治素质、品行、能力、知识技能及实际履责。"
     externalFacts := ["经过保密教育培训、签订保密承诺书。"] },
   fun training signed => training.and signed⟩

/-- 培训和签署须同时具备，另须独立核实上岗前审查结果。 -/
theorem review_required (p t s : FactStatus) :
    (trainingPledge.expected t s = .established ↔ t = .established ∧ s = .established) ∧
    (appointmentBar.expected .established p = .established ↔ p = .negated) ∧
    (appointmentBar.expected .established p = .undetermined ↔ p = .undetermined) := by
  exact ⟨FactStatus.and_eq_established_iff t s, by cases p <;> decide⟩

@[legal_model] def oversight : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 44 "1"
       "机关、单位应当建立健全涉密人员管理制度，明确涉密人员的权利、岗位责任和要求，对涉密人员履行职责情况开展经常性的监督检查。"
     methods := [.literal]
     conclusion := "建立健全制度、明确权利、岗位责任和要求以及经常性监督检查均须落实。"
     scopeNote := "仅核对机关、单位管理涉密人员的这些工作。"
     externalFacts := ["主体及管理关系，制度健全，权利、岗位责任、要求分别明确，经常性监督检查履职情况。"] },
   fun covered system rights duties requirements checks =>
     if covered = .established then
       system.and (rights.and (duties.and (requirements.and checks)))
     else .undetermined⟩

theorem oversight_iff (s r d q c : FactStatus) :
    oversight.expected .established s r d q c = .established ↔
      s = .established ∧ r = .established ∧ d = .established ∧
      q = .established ∧ c = .established := by
  simp only [oversight, ite_true, FactStatus.and_eq_established_iff]

/-- 委托方完成三项工作不能补足用人单位的经常性检查。 -/
theorem delegation_not_oversight (s r d q : FactStatus) :
    entrustment.expected .established .established .established .established = .established ∧
    oversight.expected .established s r d q .negated = .negated := by
  cases s <;> cases r <;> cases d <;> cases q <;> decide

/-! ## 第45条　批准手续与不得批准的事由分开核验 -/

@[legal_model] def exitBar : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_013", "2024-05-01"⟩ 45 "1"
       "涉密人员出境应当经有关部门批准，有关机关认为涉密人员出境将对国家安全造成危害或者对国家利益造成重大损失的，不得批准出境。"
     methods := [.literal]
     conclusion := "有关机关认为出境将危害国家安全或对国家利益造成重大损失，任一即可阻却批准。"
     scopeNote := "只问禁止事由，不从未查到风险意见推断无风险。"
     externalFacts := ["涉密人员身份，有关机关对两类后果的判断分别是否成立。"] },
   fun staff harm majorLoss =>
     if staff = .established then harm.or majorLoss else .undetermined⟩

@[legal_model] def exitProcedure : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := exitBar.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "moj-1728" "中华人民共和国保守国家秘密法实施条例", "2024-09-01", 52, "2"⟩,
       "涉密人员出境，由机关、单位组织人事部门和保密工作机构提出意见，按照人事、外事审批权限审批。"⟩, .companionNorm, "审批意见和权限。"⟩]
     conclusion := "组织人事部门和保密工作机构均须提出意见，另核是否按人事、外事审批权限获批。"
     scopeNote := "仅查手续事实，不判断批准效力或境外报告等其他义务。"
     externalFacts := ["涉密人员身份、两个机构分别提出意见、有关部门按权限批准。"] },
   fun staff personnel security approval =>
     if staff = .established then personnel.and (security.and approval)
     else .undetermined⟩

theorem exit_bar_iff (h l : FactStatus) :
    (exitBar.expected .established h l = .established ↔
      h = .established ∨ l = .established) ∧
    (exitBar.expected .established h l = .negated ↔ h = .negated ∧ l = .negated) := by
  cases h <;> cases l <;> decide

theorem procedure_iff (p s a : FactStatus) :
    exitProcedure.expected .established p s a = .established ↔
      p = .established ∧ s = .established ∧ a = .established := by
  simp only [exitProcedure, ite_true, FactStatus.and_eq_established_iff]

/-- 反例针对“手续齐备便排除禁止”的推断。记录中的批准与法律上不得批准可并存。 -/
theorem recorded_approval_with_bar (l : FactStatus) :
    exitProcedure.expected .established .established .established .established = .established ∧
    exitBar.expected .established .established l = .established := by cases l <;> decide

/-- 分别把同一未确认状态代入各项适用前提，不要求这些事实之间存在联系。 -/
theorem scope_unknown (f a b c d e : FactStatus) (hf : f ≠ .established)
    (r t : Option Category) :
    entrustment.expected f a b c = .undetermined ∧
    classification.expected f r t = .undetermined ∧
    appointmentBar.expected f a = .undetermined ∧
    oversight.expected f a b c d e = .undetermined ∧
    exitBar.expected f a b = .undetermined ∧
    exitProcedure.expected f a b c = .undetermined := by
  cases f <;> simp [entrustment, classification, appointmentBar, oversight, exitBar, exitProcedure] at *

-- 分开检查主法与配套依据，防止相邻条号及同条不同款项错配。
example : [protection.reading.source, commissioning.reading.source, connection.reading.source,
    exchange.reading.source, unclassified.reading.source, entrustment.reading.source,
    categories.reading.source, classification.reading.source, appointmentBar.reading.source,
    trainingPledge.reading.source, oversight.reading.source, exitBar.reading.source].map
    (fun s => (s.provision.article, s.provision.paragraph)) =
    [(30, "1"), (30, "3"), (31, "1.1"), (31, "1.2"), (31, "1.3"), (42, "2"),
     (43, "1"), (43, "1"), (43, "2"), (43, "3"), (44, "1"), (45, "1")] := by decide

example : (protection.reading.supporting ++ commissioning.reading.supporting ++
    connection.reading.supporting ++ exchange.reading.supporting ++ unclassified.reading.supporting ++
    appointmentBar.reading.supporting ++ exitProcedure.reading.supporting).map
    (fun s => (s.source.provision.article, s.source.provision.paragraph)) =
    [(32, "1"), (33, "1"), (33, "2"), (31, "1"), (31, "1"), (31, "1"),
     (50, "1"), (52, "2")] := by decide

end CnLaw.Semantics.StateSecrets.Personnel
