import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《中华人民共和国监察法》监察强制措施：责令候查、管护、留置的适用条件、期限、程序与折抵

本文件核对 2018-03-20 通过、2024-12-25 修正、自 2025-06-01 施行的《中华人民共和国监察法》（`cn_02_043`）第23条、第24条、第25条、第46条、第47条、第48条与第50条：监察机关根据案件情况可以对涉嫌严重职务违法或者职务犯罪的被调查人责令候查，责令候查最长不得超过十二个月；符合法定前提并具有法定情形之一、经依法审批的可以将被调查人留置在特定场所；对未被留置的特定人员发现存在逃跑、自杀等重大安全风险并经依法审批的可以进行管护，采取管护后至迟不得超过二十四小时送留置场所；采取强制到案、责令候查或者管护措施应当经监察机关主要负责人批准，强制到案持续时间一般不得超过十二小时、需要采取管护或者留置措施的不得超过二十四小时，不得以连续强制到案的方式变相拘禁，管护后应当在七日以内作出留置或者解除管护的决定、特殊情况下可以延长一日至三日；留置由监察机关领导人员集体研究决定并按规定报批或者备案，留置时间不得超过三个月、特殊情况下延长一次不得超过三个月，发现留置不当或者不需要继续留置的应当及时解除或者变更为责令候查；采取管护或者留置措施后应当在二十四小时以内通知所在单位和家属，收到变更申请后应当在三日以内作出决定，管护、留置一日折抵管制二日、折抵拘役、有期徒刑一日。

每个模型只覆盖条文的一个义务、禁止结构，三态取值采用强 Kleene 逻辑，具体边界由定理逐格锁定；第50条第4款的折抵为确定性算术模型。
-/

open CnLaw CnLaw.Organization

namespace CnLaw.Semantics.Constitutional.Supervision.CoerciveMeasures

/-- 第23条第1款：责令候查的适用条件 -/
@[legal_model] def art23Measure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 23 "1"
       "被调查人涉嫌严重职务违法或者职务犯罪，并有下列情形之一的，经监察机关依法审批，可以对其采取责令候查措施：\n（一）不具有本法第二十四条第一款所列情形的；\n（二）符合留置条件，但患有严重疾病、生活不能自理的，系怀孕或者正在哺乳自己婴儿的妇女，或者生活不能自理的人的唯一扶养人；\n（三）案件尚未办结，但留置期限届满或者对被留置人员不需要继续采取留置措施的；\n（四）符合留置条件，但因为案件的特殊情况或者办理案件的需要，采取责令候查措施更为适宜的。"
     methods := [.literal]
     conclusion := "被调查人涉嫌严重职务违法或者职务犯罪（`suspectedSerious`），具有第23条第1款所列四项情形之一（`groundsEnum`），并经监察机关依法审批（`approved`）的，可以对被调查人采取责令候查措施（输出）成立；任一条件明确否定时否定；无明确否定而任一条件未定时未定。"
     scopeNote := "只核第23条第1款可以责令候查的适用条件：涉嫌严重职务违法或者职务犯罪、具有四项情形之一、经监察机关依法审批。四项情形各自的事实由外部事实承载后合并为 `groundsEnum`；审批权限、程序和措施执行方式不在本模型范围。第2款被责令候查人员的义务另设模型。"
     externalFacts := [
       "被调查人涉嫌严重职务违法或者职务犯罪的事实",
       "被调查人具有本法第23条第1款所列四项情形之一的事实",
       "监察机关依法审批可以对被调查人采取责令候查措施的事实"
     ] },
   fun a b c =>
     (a.and b).and c⟩

-- `suspectedSerious`：被调查人涉嫌严重职务违法或者职务犯罪
-- `groundsEnum`：具有第23条第1款所列四项情形之一
-- `approved`：经监察机关依法审批

theorem art23_measure_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) :
    art23Measure.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established := by
  cases a <;> cases b <;> cases c <;> decide

theorem art23_measure_negated_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) :
    art23Measure.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated := by
  cases a <;> cases b <;> cases c <;> decide

theorem art23_measure_undetermined_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) :
    art23Measure.expected a b c = .undetermined ↔
      a ≠ .negated ∧ b ≠ .negated ∧ c ≠ .negated ∧ (a = .undetermined ∨ b = .undetermined ∨ c = .undetermined) := by
  cases a <;> cases b <;> cases c <;> decide

theorem art23_measure_boundaries :
    art23Measure.expected .established .established .established = .established ∧
      art23Measure.expected .negated .established .established = .negated ∧
      art23Measure.expected .undetermined .established .established = .undetermined ∧
      art23Measure.expected .established .negated .established = .negated := by
  decide

theorem art23_measure_unknown_boundaries :
    art23Measure.expected .undetermined .established .established = .undetermined ∧
      art23Measure.expected .undetermined .undetermined .established = .undetermined ∧
      art23Measure.expected .established .negated .established = .negated ∧
      art23Measure.expected .negated .undetermined .established = .negated := by
  decide
/-- 第23条第2款：被责令候查人员义务的违反 -/
@[legal_model] def art23Obligations :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 23 "2"
       "被责令候查人员应当遵守以下规定：\n（一）未经监察机关批准不得离开所居住的直辖市、设区的市的城市市区或者不设区的市、县的辖区；\n（二）住址、工作单位和联系方式发生变动的，在二十四小时以内向监察机关报告；\n（三）在接到通知的时候及时到案接受调查；\n（四）不得以任何形式干扰证人作证；\n（五）不得串供或者伪造、隐匿、毁灭证据。"
     methods := [.literal]
     conclusion := "被责令候查人员（`orderedSubject`）存在违反第23条第2款所列五项义务之一（`violatesAnyObligation`）的，违反义务（输出）成立；被责令候查主体明确否定或者未违反义务时否定；任一事实未定时未定。"
     scopeNote := "只核第23条第2款被责令候查人员对五项义务的违反：未经批准不得离开所居住的直辖市、设区的市的城市市区或者不设区的市、县的辖区；住址、工作单位和联系方式发生变动的在二十四小时以内报告；接到通知时及时到案接受调查；不得以任何形式干扰证人作证；不得串供或者伪造、隐匿、毁灭证据。五项义务违反与否分别由外部事实承载后合并为 `violatesAnyObligation`；证据认定不在本模型范围。第23条第3款违反义务情节严重的可以依法予以留置，属于留置的特别提示，不在本模型范围。"
     externalFacts := [
       "被调查人被监察机关采取责令候查措施的事实",
       "被责令候查人员存在违反第23条第2款所列五项义务之一的事实"
     ] },
   fun a b =>
     a.and b⟩

-- `orderedSubject`：被责令候查人员
-- `violatesAnyObligation`：违反第23条第2款所列五项义务之一

theorem art23_obligation_iff (a : FactStatus) (b : FactStatus) :
    art23Obligations.expected a b = .established ↔
      a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

theorem art23_obligation_negated_iff (a : FactStatus) (b : FactStatus) :
    art23Obligations.expected a b = .negated ↔
      a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

theorem art23_obligation_undetermined_iff (a : FactStatus) (b : FactStatus) :
    art23Obligations.expected a b = .undetermined ↔
      a ≠ .negated ∧ b ≠ .negated ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem art23_obligation_boundaries :
    art23Obligations.expected .established .established = .established ∧
      art23Obligations.expected .negated .established = .negated ∧
      art23Obligations.expected .undetermined .established = .undetermined ∧
      art23Obligations.expected .established .negated = .negated := by
  decide

theorem art23_obligation_unknown_boundaries :
    art23Obligations.expected .undetermined .established = .undetermined ∧
      art23Obligations.expected .undetermined .undetermined = .undetermined ∧
      art23Obligations.expected .established .negated = .negated ∧
      art23Obligations.expected .negated .undetermined = .negated := by
  decide
/-- 第24条第1款：留置措施的适用条件 -/
@[legal_model] def art24Detention :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 24 "1"
       "被调查人涉嫌贪污贿赂、失职渎职等严重职务违法或者职务犯罪，监察机关已经掌握其部分违法犯罪事实及证据，仍有重要问题需要进一步调查，并有下列情形之一的，经监察机关依法审批，可以将其留置在特定场所：（一）涉及案情重大、复杂的；（二）可能逃跑、自杀的；（三）可能串供或者伪造、隐匿、毁灭证据的；（四）可能有其他妨碍调查行为的。"
     methods := [.literal]
     conclusion := "具备第24条第1款法定前提（`statutoryPremises`）、具有所列四项情形之一（`groundsEnum`）、经监察机关依法审批（`approved`）的，可以将被调查人留置在特定场所（输出）成立；任一条件明确否定时否定；无明确否定而任一条件未定时未定。"
     scopeNote := "只核第24条第1款留置措施的适用条件：涉嫌贪污贿赂、失职渎职等严重职务违法或者职务犯罪，已掌握部分违法犯罪事实及证据，仍有重要问题需要进一步调查（合并为 `statutoryPremises`），具有四项情形之一，并经依法审批。留置时间及延长另设期限模型；对涉嫌行贿犯罪或者共同职务犯罪涉案人员的留置（第24条第2款）未单列模型，其条件依第1款处理；留置场所的设置、管理和监督（第24条第3款）不在本模型范围。"
     externalFacts := [
       "被调查人涉嫌贪污贿赂、失职渎职等严重职务违法或者职务犯罪，监察机关已经掌握其部分违法犯罪事实及证据，仍有重要问题需要进一步调查的事实",
       "被调查人具有本法第24条第1款所列情形之一的事实",
       "监察机关依法审批对被调查人采取留置措施的事实"
     ] },
   fun a b c =>
     (a.and b).and c⟩

-- `statutoryPremises`：被调查人涉嫌贪污贿赂、失职渎职等严重职务违法或者职务犯罪，监察机关已经掌握其部分违法犯罪事实及证据，仍有重要问题需要进一步调查
-- `groundsEnum`：具有第24条第1款所列四项情形之一
-- `approved`：经监察机关依法审批

theorem art24_detention_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) :
    art24Detention.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established := by
  cases a <;> cases b <;> cases c <;> decide

theorem art24_detention_negated_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) :
    art24Detention.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated := by
  cases a <;> cases b <;> cases c <;> decide

theorem art24_detention_undetermined_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) :
    art24Detention.expected a b c = .undetermined ↔
      a ≠ .negated ∧ b ≠ .negated ∧ c ≠ .negated ∧ (a = .undetermined ∨ b = .undetermined ∨ c = .undetermined) := by
  cases a <;> cases b <;> cases c <;> decide

theorem art24_detention_boundaries :
    art24Detention.expected .established .established .established = .established ∧
      art24Detention.expected .negated .established .established = .negated ∧
      art24Detention.expected .undetermined .established .established = .undetermined ∧
      art24Detention.expected .established .negated .established = .negated := by
  decide

theorem art24_detention_unknown_boundaries :
    art24Detention.expected .undetermined .established .established = .undetermined ∧
      art24Detention.expected .undetermined .undetermined .established = .undetermined ∧
      art24Detention.expected .established .negated .established = .negated ∧
      art24Detention.expected .negated .undetermined .established = .negated := by
  decide
/-- 第25条第1款：管护措施的适用条件 -/
@[legal_model] def art25Guardianship :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 25 "1"
       "对于未被留置的下列人员，监察机关发现存在逃跑、自杀等重大安全风险的，经依法审批，可以进行管护：\n（一）涉嫌严重职务违法或者职务犯罪的自动投案人员；\n（二）在接受谈话、函询、询问过程中，交代涉嫌严重职务违法或者职务犯罪问题的人员；\n（三）在接受讯问过程中，主动交代涉嫌重大职务犯罪问题的人员。"
     methods := [.literal]
     conclusion := "未被留置（`notDetained`）、属于第25条第1款所列三类人员之一（`eligiblePerson`）、发现存在逃跑、自杀等重大安全风险（`majorSafetyRisk`）并经依法审批（`approved`）的，可以进行管护（输出）成立；任一条件明确否定时否定；无明确否定而任一条件未定时未定。"
     scopeNote := "只核第25条第1款管护措施的适用条件：针对未被留置的三类人员（涉嫌严重职务违法或者职务犯罪的自动投案人员；在接受谈话、函询、询问过程中交代涉嫌严重职务违法或者职务犯罪问题的人员；在接受讯问过程中主动交代涉嫌重大职务犯罪问题的人员），发现存在逃跑、自杀等重大安全风险，并经依法审批。三类人员资格由外部事实承载并合并为 `eligiblePerson`；审批主体和程序是否合法不在本模型范围。第2款管护后送留置场所的二十四小时上限另设时间模型，第46条第4款作出决定的期限另设模型。"
     externalFacts := [
       "被调查人未被留置的事实",
       "被调查人属于本法第25条第1款所列三类人员之一的事实",
       "监察机关发现被调查人存在逃跑、自杀等重大安全风险的事实",
       "监察机关依法审批对被调查人采取管护措施的事实"
     ] },
   fun a b c d =>
     ((a.and b).and c).and d⟩

-- `notDetained`：未被留置
-- `eligiblePerson`：属于第25条第1款所列三类人员之一
-- `majorSafetyRisk`：发现存在逃跑、自杀等重大安全风险
-- `approved`：经依法审批

theorem art25_guardianship_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) (d : FactStatus) :
    art25Guardianship.expected a b c d = .established ↔
      a = .established ∧ b = .established ∧ c = .established ∧ d = .established := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem art25_guardianship_negated_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) (d : FactStatus) :
    art25Guardianship.expected a b c d = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem art25_guardianship_undetermined_iff (a : FactStatus) (b : FactStatus) (c : FactStatus) (d : FactStatus) :
    art25Guardianship.expected a b c d = .undetermined ↔
      a ≠ .negated ∧ b ≠ .negated ∧ c ≠ .negated ∧ d ≠ .negated ∧ (a = .undetermined ∨ b = .undetermined ∨ c = .undetermined ∨ d = .undetermined) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem art25_guardianship_boundaries :
    art25Guardianship.expected .established .established .established .established = .established ∧
      art25Guardianship.expected .negated .established .established .established = .negated ∧
      art25Guardianship.expected .undetermined .established .established .established = .undetermined ∧
      art25Guardianship.expected .established .negated .established .established = .negated := by
  decide

theorem art25_guardianship_unknown_boundaries :
    art25Guardianship.expected .undetermined .established .established .established = .undetermined ∧
      art25Guardianship.expected .undetermined .undetermined .established .established = .undetermined ∧
      art25Guardianship.expected .established .negated .established .established = .negated ∧
      art25Guardianship.expected .negated .undetermined .established .established = .negated := by
  decide
/-- 第25条第2款：管护后至迟二十四小时内送留置场所 -/
@[legal_model] def art25Transfer :
    LegalModel (FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 25 "2"
       "采取管护措施后，应当立即将被管护人员送留置场所，至迟不得超过二十四小时。"
     methods := [.literal]
     conclusion := "采取管护措施（`guardianshipAdopted`）后，应当立即将被管护人员送留置场所，至迟不得超过二十四小时：实际经过的小时数（`deliveryHours`）超过二十四小时的，违反成立；未超过二十四小时或者未采取管护措施的，违反否定；小时数未提供时未定。"
     scopeNote := "只核第25条第2款管护后送留置场所的二十四小时上限：`guardianshipAdopted` 表示已经采取管护措施，`deliveryHours` 为送留置场所实际经过的小时数（`none` 表示未核实）。未超过二十四小时只表示未突破该上限，不等于已经履行“立即”送达的要求；立即送达的具体要求和留置场所是否特定不在本模型范围。"
     externalFacts := [
       "监察机关已经采取管护措施的事实",
       "将被管护人员送留置场所实际经过的小时数（未核实的填 none）"
     ] },
   fun flag value =>
     match value with
     | none => .undetermined
     | some n => flag.and (FactStatus.ofBool (24 < n))⟩

-- `guardianshipAdopted`：采取管护措施
-- `deliveryHours`：将被管护人员送留置场所实际经过的小时数

theorem art25_transfer_none :
    art25Transfer.expected .established none = .undetermined ∧
      art25Transfer.expected .negated none = .undetermined ∧
      art25Transfer.expected .undetermined none = .undetermined := by
  decide

theorem art25_transfer_boundaries :
    art25Transfer.expected .established (some 24) = .negated ∧
      art25Transfer.expected .established (some 25) = .established ∧
      art25Transfer.expected .negated (some 25) = .negated ∧
      art25Transfer.expected .undetermined (some 25) = .undetermined := by
  decide

theorem art25_transfer_unknown_boundaries :
    art25Transfer.expected .undetermined (some 24) = .negated ∧
      art25Transfer.expected .established (some 0) = .negated ∧
      art25Transfer.expected .negated (some 0) = .negated := by
  decide

theorem art25_transfer_spec_none (flag : FactStatus) :
    art25Transfer.expected flag none = .undetermined := by
  cases flag <;> rfl

theorem art25_transfer_spec_some (flag : FactStatus) (n : Nat) :
    art25Transfer.expected flag (some n) = flag.and (FactStatus.ofBool (24 < n)) := by
  cases flag <;> rfl

theorem art25_transfer_over (n : Nat) (h : 24 < n) :
    art25Transfer.expected .established (some n) = .established := by
  rw [art25_transfer_spec_some, decide_eq_true h]
  rfl

theorem art25_transfer_not_over (n : Nat) (h : ¬ 24 < n) :
    art25Transfer.expected .established (some n) = .negated := by
  rw [art25_transfer_spec_some, decide_eq_false h]
  rfl
/-- 第46条第1款：采取三类措施的批准要求 -/
@[legal_model] structure Art46ApprovalOutcome where
  /-- 采取强制到案、责令候查或者管护措施时经主要负责人批准的义务成立 -/
  dutyApplies : FactStatus
  /-- 未经监察机关主要负责人批准即采取措施 -/
  violated : FactStatus

@[legal_model] def art46Approval :
    LegalModel (FactStatus → FactStatus → Art46ApprovalOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 46 "1"
       "采取强制到案、责令候查或者管护措施，应当按照规定的权限和程序，经监察机关主要负责人批准。"
     methods := [.literal]
     conclusion := "采取强制到案、责令候查或者管护措施（`measureAdopted`）时，按照规定的权限和程序经监察机关主要负责人批准（`approvedByHead`）的义务（`dutyApplies`）成立；义务成立而未经主要负责人批准的，违反（`violated`）成立；义务成立而批准情况未定时未定。"
     scopeNote := "只核第46条第1款：采取强制到案、责令候查或者管护措施，应当按照规定的权限和程序，经监察机关主要负责人批准。三项措施适用同一批准要求，权限和程序的具体内容（审批层级、文书形式等）不在本模型范围；留置措施的决定程序（第47条）另设模型。"
     externalFacts := [
       "监察机关采取强制到案、责令候查或者管护措施之一的事实",
       "经监察机关主要负责人批准的事实"
     ] },
   fun measureAdopted approvedByHead =>
     { dutyApplies := measureAdopted
       violated := measureAdopted.and approvedByHead.not }⟩

-- `measureAdopted`：采取强制到案、责令候查或者管护措施
-- `approvedByHead`：按照规定的权限和程序经监察机关主要负责人批准

theorem art46_approval_duty_iff (a b : FactStatus) :
    (art46Approval.expected a b).dutyApplies = .established ↔ a = .established := by
  cases a <;> cases b <;> decide

theorem art46_approval_duty_negated_iff (a b : FactStatus) :
    (art46Approval.expected a b).dutyApplies = .negated ↔ a = .negated := by
  cases a <;> cases b <;> decide

theorem art46_approval_duty_undetermined_iff (a b : FactStatus) :
    (art46Approval.expected a b).dutyApplies = .undetermined ↔ a = .undetermined := by
  cases a <;> cases b <;> decide

theorem art46_approval_violation_iff (a b : FactStatus) :
    (art46Approval.expected a b).violated = .established ↔ a = .established ∧ b = .negated := by
  cases a <;> cases b <;> decide

theorem art46_approval_violation_negated_iff (a b : FactStatus) :
    (art46Approval.expected a b).violated = .negated ↔ a = .negated ∨ b = .established := by
  cases a <;> cases b <;> decide

theorem art46_approval_violation_undetermined_iff (a b : FactStatus) :
    (art46Approval.expected a b).violated = .undetermined ↔
      a ≠ .negated ∧ b ≠ .established ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem art46_approval_boundaries :
    (art46Approval.expected .established .negated).violated = .established ∧
      (art46Approval.expected .established .established).violated = .negated ∧
      (art46Approval.expected .negated .negated).violated = .negated ∧
      (art46Approval.expected .established .negated).dutyApplies = .established := by
  decide

theorem art46_approval_unknown_boundaries :
    (art46Approval.expected .established .undetermined).violated = .undetermined ∧
      (art46Approval.expected .undetermined .negated).violated = .undetermined ∧
      (art46Approval.expected .undetermined .established).violated = .negated ∧
      (art46Approval.expected .undetermined .undetermined).dutyApplies = .undetermined := by
  decide

/-- 第46条第2款第一句：强制到案的持续时间上限 -/
@[legal_model] def art46ForcedAppearance :
    LegalModel (Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 46 "2"
       "强制到案持续的时间不得超过十二小时；需要采取管护或者留置措施的，强制到案持续的时间不得超过二十四小时。不得以连续强制到案的方式变相拘禁被调查人。"
     methods := [.literal]
     conclusion := "强制到案持续的时间（`durationHours`）不得超过十二小时；需要采取管护或者留置措施（`needsGuardOrDetention`）的，不得超过二十四小时。超出相应上限的，违反成立；未超出的，违反否定；小时数未提供或者是否需要采取管护、留置未定时按各阈值格给出未定或相应结果。"
     scopeNote := "只核第46条第2款第一句强制到案的持续时间上限：不需要采取管护或者留置措施的为十二小时，需要采取的为二十四小时。连续强制到案变相拘禁另设禁止模型；强制到案的程序和起算时点不在本模型范围。`durationHours` 为实际经过的小时数（`none` 表示未核实）。"
     externalFacts := [
       "强制到案实际经过的小时数（未核实的填 none）",
       "需要采取管护或者留置措施的事实（不需要的填明确否定，未确定的填未定）"
     ] },
   fun value flag =>
     match value with
     | none => .undetermined
     | some n =>
       match flag with
       | .established => FactStatus.ofBool (24 < n)
       | .negated => FactStatus.ofBool (12 < n)
       | .undetermined =>
           if 24 < n then .established
           else if 12 < n then .undetermined
           else .negated⟩

-- `durationHours`：强制到案实际经过的小时数
-- `needsGuardOrDetention`：需要采取管护或者留置措施

theorem art46_forced_boundaries :
    art46ForcedAppearance.expected none .established = .undetermined ∧
      art46ForcedAppearance.expected (some 12) .negated = .negated ∧
      art46ForcedAppearance.expected (some 13) .negated = .established ∧
      art46ForcedAppearance.expected (some 12) .established = .negated ∧
      art46ForcedAppearance.expected (some 25) .established = .established := by
  decide

theorem art46_forced_unknown_boundaries :
    art46ForcedAppearance.expected (some 13) .undetermined = .undetermined ∧
      art46ForcedAppearance.expected (some 12) .undetermined = .negated ∧
      art46ForcedAppearance.expected (some 25) .undetermined = .established ∧
      art46ForcedAppearance.expected (some 24) .established = .negated := by
  decide

theorem art46_forced_spec_none (flag : FactStatus) :
    art46ForcedAppearance.expected none flag = .undetermined := by
  cases flag <;> rfl

theorem art46_forced_spec_established (n : Nat) :
    art46ForcedAppearance.expected (some n) .established = FactStatus.ofBool (24 < n) := by
  rfl

theorem art46_forced_spec_negated (n : Nat) :
    art46ForcedAppearance.expected (some n) .negated = FactStatus.ofBool (12 < n) := by
  rfl

theorem art46_forced_spec_undetermined (n : Nat) :
    art46ForcedAppearance.expected (some n) .undetermined =
      if 24 < n then .established else if 12 < n then .undetermined else .negated := by
  rfl

theorem art46_forced_undetermined_over (n : Nat) (h : 24 < n) :
    art46ForcedAppearance.expected (some n) .undetermined = .established := by
  rw [art46_forced_spec_undetermined]
  exact ite_eq_left h

theorem art46_forced_undetermined_interval (n : Nat) (h1 : 12 < n) (h2 : ¬ 24 < n) :
    art46ForcedAppearance.expected (some n) .undetermined = .undetermined := by
  rw [art46_forced_spec_undetermined, ite_eq_right h2, ite_eq_left h1]

theorem art46_forced_undetermined_short (n : Nat) (h : ¬ 12 < n) :
    art46ForcedAppearance.expected (some n) .undetermined = .negated := by
  rw [art46_forced_spec_undetermined,
    ite_eq_right (fun h24 => h (Nat.lt_of_le_of_lt (by decide : 12 ≤ 24) h24)), ite_eq_right h]
/-- 第46条第2款第二句：不得以连续强制到案的方式变相拘禁 -/
@[legal_model] def art46Continuous :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 46 "2"
       "强制到案持续的时间不得超过十二小时；需要采取管护或者留置措施的，强制到案持续的时间不得超过二十四小时。不得以连续强制到案的方式变相拘禁被调查人。"
     methods := [.literal]
     conclusion := "以连续强制到案的方式（`continuousForcedAppearance`）变相拘禁被调查人（`disguisedDetention`）的，违反第46条第2款第二句禁止性规定（输出）成立；任一事实明确否定时否定；任一事实未定时未定。"
     scopeNote := "只核第46条第2款第二句“不得以连续强制到案的方式变相拘禁被调查人”。连续强制到案的次数、间隔以及是否构成变相拘禁由外部事实承载；变相拘禁的定性标准不在本模型范围。"
     externalFacts := [
       "以连续强制到案的方式对被调查人采取措施的事实",
       "该方式构成变相拘禁被调查人的事实"
     ] },
   fun a b =>
     a.and b⟩

-- `continuousForcedAppearance`：以连续强制到案的方式
-- `disguisedDetention`：变相拘禁被调查人

theorem art46_continuous_iff (a : FactStatus) (b : FactStatus) :
    art46Continuous.expected a b = .established ↔
      a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

theorem art46_continuous_negated_iff (a : FactStatus) (b : FactStatus) :
    art46Continuous.expected a b = .negated ↔
      a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

theorem art46_continuous_undetermined_iff (a : FactStatus) (b : FactStatus) :
    art46Continuous.expected a b = .undetermined ↔
      a ≠ .negated ∧ b ≠ .negated ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem art46_continuous_boundaries :
    art46Continuous.expected .established .established = .established ∧
      art46Continuous.expected .negated .established = .negated ∧
      art46Continuous.expected .undetermined .established = .undetermined ∧
      art46Continuous.expected .established .negated = .negated := by
  decide

theorem art46_continuous_unknown_boundaries :
    art46Continuous.expected .undetermined .established = .undetermined ∧
      art46Continuous.expected .undetermined .undetermined = .undetermined ∧
      art46Continuous.expected .established .negated = .negated ∧
      art46Continuous.expected .negated .undetermined = .negated := by
  decide
/-- 第46条第3款：责令候查最长不得超过十二个月 -/
@[legal_model] def art46RetentionLimit :
    LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 46 "3"
       "责令候查最长不得超过十二个月。"
     methods := [.literal]
     conclusion := "责令候查持续月数（`durationMonths`）超过十二个月的，违反成立；未超过十二个月的，违反否定；月数未提供时未定。"
     scopeNote := "只核第46条第3款“责令候查最长不得超过十二个月”。`durationMonths` 为责令候查实际持续的月数（`none` 表示未核实）；起算日、跨月折算和解除手续不在本模型范围。"
     externalFacts := [
       "责令候查实际持续的月数（未核实的填 none）"
     ] },
   fun value =>
     match value with
     | none => .undetermined
     | some n => FactStatus.ofBool (12 < n)⟩

-- `durationMonths`：责令候查实际持续的月数

theorem art46_retention_none :
    art46RetentionLimit.expected none = .undetermined := by
  decide

theorem art46_retention_boundaries :
    art46RetentionLimit.expected (some 12) = .negated ∧
      art46RetentionLimit.expected (some 13) = .established ∧
      art46RetentionLimit.expected (some 0) = .negated ∧
      art46RetentionLimit.expected none = .undetermined := by
  decide

theorem art46_retention_spec_none :
    art46RetentionLimit.expected none = .undetermined := by
  rfl

theorem art46_retention_spec_some (n : Nat) :
    art46RetentionLimit.expected (some n) = FactStatus.ofBool (12 < n) := by
  rfl

theorem art46_retention_over (n : Nat) (h : 12 < n) :
    art46RetentionLimit.expected (some n) = .established := by
  rw [art46_retention_spec_some, decide_eq_true h]
  rfl

theorem art46_retention_not_over (n : Nat) (h : ¬ 12 < n) :
    art46RetentionLimit.expected (some n) = .negated := by
  rw [art46_retention_spec_some, decide_eq_false h]
  rfl
/-- 第46条第4款：管护后作出决定的期限 -/
@[legal_model] def art46GuardianshipDecision :
    LegalModel (Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 46 "4"
       "采取管护措施的，应当在七日以内依法作出留置或者解除管护的决定，特殊情况下可以延长一日至三日。"
     methods := [.literal]
     conclusion := "采取管护措施后，应当在七日以内依法作出留置或者解除管护的决定，特殊情况下可以延长一日至三日。本模型只核查决定实际经过的天数（`decisionDays`）是否突破法定最宽上限：存在特殊情况（`specialCircumstances` 为肯定）时，无论实际批准延长几日，最宽上限均为十日，超过十日的违反成立、未超过十日的不认定突破最宽上限；不存在特殊情况的，最宽上限为七日，超过七日的违反成立、未超过七日的不认定突破最宽上限；天数未提供或者特殊情况未定时按各阈值格给出未定或相应结果。实际只延长一日、二日或者三日的，本次实际期限分别至第八日、第九日或者第十日，是否超过本次实际期限不在本模型结论范围。"
     scopeNote := "只核第46条第4款管护后作出留置或者解除管护决定期限的最宽上限：一般为七日以内，特殊情况下可以延长一日至三日，即无论实际批准延长几日，法定最宽上限均为十日。`decisionDays` 为采取管护措施至作出决定实际经过的天数（`none` 表示未核实）；`specialCircumstances` 只表示是否存在可以延长一日至三日的特殊情况，不表示实际已经延长至最长期限。本模型输出为“是否突破最宽上限”，不判断是否超过本次实际获准的期限（实际延长一日、二日、三日的本次期限分别为第八日、第九日、第十日，须另取实际延长量核查）；决定的内容和是否依法作出不在本模型范围。"
     externalFacts := [
       "采取管护措施至作出留置或者解除管护决定实际经过的天数（未核实的填 none）",
       "存在可以延长一日至三日的特殊情况的事实（只判断是否存在该情况，不表示已实际延长至最长期限；不存在的填明确否定，未确定的填未定）"
     ] },
   fun value flag =>
     match value with
     | none => .undetermined
     | some n =>
       match flag with
       | .established => FactStatus.ofBool (10 < n)
       | .negated => FactStatus.ofBool (7 < n)
       | .undetermined =>
           if 10 < n then .established
           else if 7 < n then .undetermined
           else .negated⟩

-- `decisionDays`：采取管护措施至作出留置或者解除管护决定实际经过的天数
-- `specialCircumstances`：存在可以延长一日至三日的特殊情况（只判断是否存在，不表示已实际延长至最长期限）

theorem art46_guardianship_boundaries :
    art46GuardianshipDecision.expected none .established = .undetermined ∧
      art46GuardianshipDecision.expected (some 7) .negated = .negated ∧
      art46GuardianshipDecision.expected (some 8) .negated = .established ∧
      art46GuardianshipDecision.expected (some 7) .established = .negated ∧
      art46GuardianshipDecision.expected (some 11) .established = .established := by
  decide

theorem art46_guardianship_unknown_boundaries :
    art46GuardianshipDecision.expected (some 8) .undetermined = .undetermined ∧
      art46GuardianshipDecision.expected (some 7) .undetermined = .negated ∧
      art46GuardianshipDecision.expected (some 11) .undetermined = .established ∧
      art46GuardianshipDecision.expected (some 10) .established = .negated := by
  decide

theorem art46_guardianship_spec_none (flag : FactStatus) :
    art46GuardianshipDecision.expected none flag = .undetermined := by
  cases flag <;> rfl

theorem art46_guardianship_spec_established (n : Nat) :
    art46GuardianshipDecision.expected (some n) .established = FactStatus.ofBool (10 < n) := by
  rfl

theorem art46_guardianship_spec_negated (n : Nat) :
    art46GuardianshipDecision.expected (some n) .negated = FactStatus.ofBool (7 < n) := by
  rfl

theorem art46_guardianship_spec_undetermined (n : Nat) :
    art46GuardianshipDecision.expected (some n) .undetermined =
      if 10 < n then .established else if 7 < n then .undetermined else .negated := by
  rfl

theorem art46_guardianship_undetermined_over (n : Nat) (h : 10 < n) :
    art46GuardianshipDecision.expected (some n) .undetermined = .established := by
  rw [art46_guardianship_spec_undetermined]
  exact ite_eq_left h

theorem art46_guardianship_undetermined_interval (n : Nat) (h1 : 7 < n) (h2 : ¬ 10 < n) :
    art46GuardianshipDecision.expected (some n) .undetermined = .undetermined := by
  rw [art46_guardianship_spec_undetermined, ite_eq_right h2, ite_eq_left h1]

theorem art46_guardianship_undetermined_short (n : Nat) (h : ¬ 7 < n) :
    art46GuardianshipDecision.expected (some n) .undetermined = .negated := by
  rw [art46_guardianship_spec_undetermined,
    ite_eq_right (fun h10 => h (Nat.lt_of_le_of_lt (by decide : 7 ≤ 10) h10)), ite_eq_right h]
/-- 第47条：留置措施的决定程序 -/
@[legal_model] structure Art47ProcedureOutcome where
  /-- 采取留置措施时完成集体研究决定和报批或者备案程序的义务成立 -/
  dutyApplies : FactStatus
  /-- 未完成集体研究决定或者未依法报批、备案即采取留置措施 -/
  violated : FactStatus

@[legal_model] def art47DetentionProcedure :
    LegalModel (FactStatus → FactStatus → Art47ProcedureOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 47 "1"
       "采取留置措施，应当由监察机关领导人员集体研究决定。设区的市级以下监察机关采取留置措施，应当报上一级监察机关批准。省级监察机关采取留置措施，应当报国家监察委员会备案。"
     methods := [.literal]
     conclusion := "采取留置措施（`detentionAdopted`）时，由监察机关领导人员集体研究决定，设区的市级以下监察机关报上一级监察机关批准，省级监察机关报国家监察委员会备案（`procedureCompleted`）的义务（`dutyApplies`）成立；义务成立而未完成相应程序的，违反（`violated`）成立；义务成立而程序完成情况未定时未定。"
     scopeNote := "只核第47条留置措施的决定程序：监察机关领导人员集体研究决定，设区的市级以下监察机关报上一级监察机关批准，省级监察机关报国家监察委员会备案。三项程序要求合并为 `procedureCompleted`，由外部事实分别核实；集体研究的具体形式、批准或者备案的文书和时限不在本模型范围。留置条件本身（第24条）另设模型。"
     externalFacts := [
       "监察机关采取留置措施的事实",
       "经监察机关领导人员集体研究决定，并按规定报上一级监察机关批准或者报国家监察委员会备案的事实"
     ] },
   fun detentionAdopted procedureCompleted =>
     { dutyApplies := detentionAdopted
       violated := detentionAdopted.and procedureCompleted.not }⟩

-- `detentionAdopted`：监察机关采取留置措施
-- `procedureCompleted`：由监察机关领导人员集体研究决定，设区的市级以下监察机关报上一级监察机关批准，省级监察机关报国家监察委员会备案

theorem art47_procedure_duty_iff (a b : FactStatus) :
    (art47DetentionProcedure.expected a b).dutyApplies = .established ↔ a = .established := by
  cases a <;> cases b <;> decide

theorem art47_procedure_duty_negated_iff (a b : FactStatus) :
    (art47DetentionProcedure.expected a b).dutyApplies = .negated ↔ a = .negated := by
  cases a <;> cases b <;> decide

theorem art47_procedure_duty_undetermined_iff (a b : FactStatus) :
    (art47DetentionProcedure.expected a b).dutyApplies = .undetermined ↔ a = .undetermined := by
  cases a <;> cases b <;> decide

theorem art47_procedure_violation_iff (a b : FactStatus) :
    (art47DetentionProcedure.expected a b).violated = .established ↔ a = .established ∧ b = .negated := by
  cases a <;> cases b <;> decide

theorem art47_procedure_violation_negated_iff (a b : FactStatus) :
    (art47DetentionProcedure.expected a b).violated = .negated ↔ a = .negated ∨ b = .established := by
  cases a <;> cases b <;> decide

theorem art47_procedure_violation_undetermined_iff (a b : FactStatus) :
    (art47DetentionProcedure.expected a b).violated = .undetermined ↔
      a ≠ .negated ∧ b ≠ .established ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem art47_procedure_boundaries :
    (art47DetentionProcedure.expected .established .negated).violated = .established ∧
      (art47DetentionProcedure.expected .established .established).violated = .negated ∧
      (art47DetentionProcedure.expected .negated .negated).violated = .negated ∧
      (art47DetentionProcedure.expected .established .negated).dutyApplies = .established := by
  decide

theorem art47_procedure_unknown_boundaries :
    (art47DetentionProcedure.expected .established .undetermined).violated = .undetermined ∧
      (art47DetentionProcedure.expected .undetermined .negated).violated = .undetermined ∧
      (art47DetentionProcedure.expected .undetermined .established).violated = .negated ∧
      (art47DetentionProcedure.expected .undetermined .undetermined).dutyApplies = .undetermined := by
  decide

/-- 第48条第1款末句：留置不当或者不需要继续留置时的解除或者变更 -/
@[legal_model] structure Art48ReleaseOutcome where
  /-- 发现留置不当或者不需要继续留置时及时解除或者变更为责令候查的义务成立 -/
  dutyApplies : FactStatus
  /-- 未及时解除或者变更为责令候查措施 -/
  violated : FactStatus

@[legal_model] def art48Release :
    LegalModel (FactStatus → FactStatus → Art48ReleaseOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 48 "1"
       "留置时间不得超过三个月。在特殊情况下，可以延长一次，延长时间不得超过三个月。省级以下监察机关采取留置措施的，延长留置时间应当报上一级监察机关批准。监察机关发现采取留置措施不当或者不需要继续采取留置措施的，应当及时解除或者变更为责令候查措施。"
     methods := [.literal]
     conclusion := "发现采取留置措施不当或者不需要继续采取留置措施（`improperOrUnnecessaryFound`）时，及时解除或者变更为责令候查措施（`releasedOrChanged`）的义务（`dutyApplies`）成立；义务成立而未及时解除或者变更的，违反（`violated`）成立；义务成立而处置情况未定时未定。"
     scopeNote := "只核第48条第1款末句“发现采取留置措施不当或者不需要继续采取留置措施的，应当及时解除或者变更为责令候查措施”。留置时间不超过三个月及特殊情况下延长一次不超过三个月另设期限模型；延长报批、第2款再延长二个月、第3款重新计算留置时间不在本专题范围；解除与变更为责令候查何者适当以及“及时”的具体时限不在本模型范围。"
     externalFacts := [
       "监察机关发现采取留置措施不当或者不需要继续采取留置措施的事实",
       "及时解除留置或者变更为责令候查措施的事实"
     ] },
   fun improperOrUnnecessaryFound releasedOrChanged =>
     { dutyApplies := improperOrUnnecessaryFound
       violated := improperOrUnnecessaryFound.and releasedOrChanged.not }⟩

-- `improperOrUnnecessaryFound`：发现采取留置措施不当或者不需要继续采取留置措施
-- `releasedOrChanged`：及时解除或者变更为责令候查措施

theorem art48_release_duty_iff (a b : FactStatus) :
    (art48Release.expected a b).dutyApplies = .established ↔ a = .established := by
  cases a <;> cases b <;> decide

theorem art48_release_duty_negated_iff (a b : FactStatus) :
    (art48Release.expected a b).dutyApplies = .negated ↔ a = .negated := by
  cases a <;> cases b <;> decide

theorem art48_release_duty_undetermined_iff (a b : FactStatus) :
    (art48Release.expected a b).dutyApplies = .undetermined ↔ a = .undetermined := by
  cases a <;> cases b <;> decide

theorem art48_release_violation_iff (a b : FactStatus) :
    (art48Release.expected a b).violated = .established ↔ a = .established ∧ b = .negated := by
  cases a <;> cases b <;> decide

theorem art48_release_violation_negated_iff (a b : FactStatus) :
    (art48Release.expected a b).violated = .negated ↔ a = .negated ∨ b = .established := by
  cases a <;> cases b <;> decide

theorem art48_release_violation_undetermined_iff (a b : FactStatus) :
    (art48Release.expected a b).violated = .undetermined ↔
      a ≠ .negated ∧ b ≠ .established ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem art48_release_boundaries :
    (art48Release.expected .established .negated).violated = .established ∧
      (art48Release.expected .established .established).violated = .negated ∧
      (art48Release.expected .negated .negated).violated = .negated ∧
      (art48Release.expected .established .negated).dutyApplies = .established := by
  decide

theorem art48_release_unknown_boundaries :
    (art48Release.expected .established .undetermined).violated = .undetermined ∧
      (art48Release.expected .undetermined .negated).violated = .undetermined ∧
      (art48Release.expected .undetermined .established).violated = .negated ∧
      (art48Release.expected .undetermined .undetermined).dutyApplies = .undetermined := by
  decide

/-- 第48条第1款前段：留置时间上限 -/
@[legal_model] def art48DetentionLimit :
    LegalModel (Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 48 "1"
       "留置时间不得超过三个月。在特殊情况下，可以延长一次，延长时间不得超过三个月。省级以下监察机关采取留置措施的，延长留置时间应当报上一级监察机关批准。监察机关发现采取留置措施不当或者不需要继续采取留置措施的，应当及时解除或者变更为责令候查措施。"
     methods := [.literal]
     conclusion := "留置时间不得超过三个月；特殊情况下可以延长一次，延长时间不得超过三个月。本模型只核查留置时间总月数（`detentionMonths`）是否突破法定最宽上限：已经依法延长一次留置时间（`extensionAdopted` 为肯定）的，无论实际延长一个月、二个月还是三个月，最宽上限合计均为六个月，超过六个月的违反成立、未超过六个月的不认定突破最宽上限；未延长（`extensionAdopted` 为否定）的，最宽上限为三个月，超过三个月的违反成立、未超过三个月的不认定突破最宽上限；月数未提供或者延长情况未定时按各阈值格给出未定或相应结果。实际延长一个月、二个月的本次期限分别为第四个月、第五个月，是否超过本次实际期限不在本模型结论范围。"
     scopeNote := "只核第48条第1款前段留置时间的最宽上限：一般不超过三个月；特殊情况下延长一次、延长不得超过三个月，即无论实际延长几日，最宽上限合计为六个月。`detentionMonths` 为留置时间总月数（`none` 表示未核实）；`extensionAdopted` 只表示是否已经依法延长一次，不表示实际延长量。本模型输出为“是否突破最宽上限”，不判断是否超过本次实际获准的延长后期限（实际延长一个月、二个月、三个月的本次期限分别为第四个月、第五个月、第六个月，须另取实际延长量核查）。省级以下延长报上一级监察机关批准、第2款再延长二个月、第3款重新计算留置时间不在本模型范围。"
     externalFacts := [
       "留置时间总月数（未核实的填 none）",
       "已经依法延长一次留置时间的事实（只判断是否已延长，不表示已实际延长至六个月的满额；未延长的填明确否定，未确定的填未定）"
     ] },
   fun value flag =>
     match value with
     | none => .undetermined
     | some n =>
       match flag with
       | .established => FactStatus.ofBool (6 < n)
       | .negated => FactStatus.ofBool (3 < n)
       | .undetermined =>
           if 6 < n then .established
           else if 3 < n then .undetermined
           else .negated⟩

-- `detentionMonths`：留置时间总月数
-- `extensionAdopted`：已经依法延长一次留置时间（只判断是否已延长，不表示已实际延长至六个月的满额）

theorem art48_limit_boundaries :
    art48DetentionLimit.expected none .established = .undetermined ∧
      art48DetentionLimit.expected (some 3) .negated = .negated ∧
      art48DetentionLimit.expected (some 4) .negated = .established ∧
      art48DetentionLimit.expected (some 3) .established = .negated ∧
      art48DetentionLimit.expected (some 7) .established = .established := by
  decide

theorem art48_limit_unknown_boundaries :
    art48DetentionLimit.expected (some 4) .undetermined = .undetermined ∧
      art48DetentionLimit.expected (some 3) .undetermined = .negated ∧
      art48DetentionLimit.expected (some 7) .undetermined = .established ∧
      art48DetentionLimit.expected (some 6) .established = .negated := by
  decide

theorem art48_limit_spec_none (flag : FactStatus) :
    art48DetentionLimit.expected none flag = .undetermined := by
  cases flag <;> rfl

theorem art48_limit_spec_established (n : Nat) :
    art48DetentionLimit.expected (some n) .established = FactStatus.ofBool (6 < n) := by
  rfl

theorem art48_limit_spec_negated (n : Nat) :
    art48DetentionLimit.expected (some n) .negated = FactStatus.ofBool (3 < n) := by
  rfl

theorem art48_limit_spec_undetermined (n : Nat) :
    art48DetentionLimit.expected (some n) .undetermined =
      if 6 < n then .established else if 3 < n then .undetermined else .negated := by
  rfl

theorem art48_limit_undetermined_over (n : Nat) (h : 6 < n) :
    art48DetentionLimit.expected (some n) .undetermined = .established := by
  rw [art48_limit_spec_undetermined]
  exact ite_eq_left h

theorem art48_limit_undetermined_interval (n : Nat) (h1 : 3 < n) (h2 : ¬ 6 < n) :
    art48DetentionLimit.expected (some n) .undetermined = .undetermined := by
  rw [art48_limit_spec_undetermined, ite_eq_right h2, ite_eq_left h1]

theorem art48_limit_undetermined_short (n : Nat) (h : ¬ 3 < n) :
    art48DetentionLimit.expected (some n) .undetermined = .negated := by
  rw [art48_limit_spec_undetermined,
    ite_eq_right (fun h6 => h (Nat.lt_of_le_of_lt (by decide : 3 ≤ 6) h6)), ite_eq_right h]
/-- 第50条第1款：采取管护或者留置措施后的通知义务 -/
@[legal_model] structure Art50NoticeOutcome where
  /-- 采取管护或者留置措施后的通知义务成立 -/
  dutyApplies : FactStatus
  /-- 未按照第50条第1款规定的时限通知所在单位和家属 -/
  violated : FactStatus

@[legal_model] def art50Notice :
    LegalModel (FactStatus → FactStatus → Art50NoticeOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 50 "1"
       "采取管护或者留置措施后，应当在二十四小时以内，通知被管护人员、被留置人员所在单位和家属，但有可能伪造、隐匿、毁灭证据，干扰证人作证或者串供等有碍调查情形的除外。有碍调查的情形消失后，应当立即通知被管护人员、被留置人员所在单位和家属。解除管护或者留置的，应当及时通知被管护人员、被留置人员所在单位和家属。"
     methods := [.literal]
     conclusion := "采取管护或者留置措施（`measureAdopted`）后，在二十四小时以内通知被管护人员、被留置人员所在单位和家属，有碍调查情形消失后立即通知，解除管护或者留置措施的及时通知（`notifiedAsRequired`）的义务（`dutyApplies`）成立；义务成立而未按上述规则通知的，违反（`violated`）成立；义务成立而通知情况未定时未定。"
     scopeNote := "只核第50条第1款的通知义务：二十四小时以内的通知、有碍调查情形的例外、有碍调查情形消失后的立即通知以及解除后的及时通知，合并为 `notifiedAsRequired`，由外部事实按适用情形核实。有碍调查情形的具体认定、通知形式和送达证据不在本模型范围。第50条第2款变更申请的决定期限另设模型；不同意变更的告知并说明理由、第3款饮食、休息、安全、医疗等保障义务不在本模型范围；第4款折抵另设模型。"
     externalFacts := [
       "采取管护或者留置措施的事实",
       "按照第50条第1款在二十四小时以内通知所在单位和家属，或者有碍调查情形消失后立即通知、解除后及时通知的事实"
     ] },
   fun measureAdopted notifiedAsRequired =>
     { dutyApplies := measureAdopted
       violated := measureAdopted.and notifiedAsRequired.not }⟩

-- `measureAdopted`：采取管护或者留置措施
-- `notifiedAsRequired`：在二十四小时以内通知被管护人员、被留置人员所在单位和家属，或者有碍调查情形消失后立即通知，解除后及时通知

theorem art50_notice_duty_iff (a b : FactStatus) :
    (art50Notice.expected a b).dutyApplies = .established ↔ a = .established := by
  cases a <;> cases b <;> decide

theorem art50_notice_duty_negated_iff (a b : FactStatus) :
    (art50Notice.expected a b).dutyApplies = .negated ↔ a = .negated := by
  cases a <;> cases b <;> decide

theorem art50_notice_duty_undetermined_iff (a b : FactStatus) :
    (art50Notice.expected a b).dutyApplies = .undetermined ↔ a = .undetermined := by
  cases a <;> cases b <;> decide

theorem art50_notice_violation_iff (a b : FactStatus) :
    (art50Notice.expected a b).violated = .established ↔ a = .established ∧ b = .negated := by
  cases a <;> cases b <;> decide

theorem art50_notice_violation_negated_iff (a b : FactStatus) :
    (art50Notice.expected a b).violated = .negated ↔ a = .negated ∨ b = .established := by
  cases a <;> cases b <;> decide

theorem art50_notice_violation_undetermined_iff (a b : FactStatus) :
    (art50Notice.expected a b).violated = .undetermined ↔
      a ≠ .negated ∧ b ≠ .established ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem art50_notice_boundaries :
    (art50Notice.expected .established .negated).violated = .established ∧
      (art50Notice.expected .established .established).violated = .negated ∧
      (art50Notice.expected .negated .negated).violated = .negated ∧
      (art50Notice.expected .established .negated).dutyApplies = .established := by
  decide

theorem art50_notice_unknown_boundaries :
    (art50Notice.expected .established .undetermined).violated = .undetermined ∧
      (art50Notice.expected .undetermined .negated).violated = .undetermined ∧
      (art50Notice.expected .undetermined .established).violated = .negated ∧
      (art50Notice.expected .undetermined .undetermined).dutyApplies = .undetermined := by
  decide

/-- 第50条第2款：收到变更申请后三日以内作出决定 -/
@[legal_model] structure Art50ChangeOutcome where
  /-- 收到变更申请后三日以内作出决定的义务成立 -/
  dutyApplies : FactStatus
  /-- 收到变更申请后未在三日以内作出决定 -/
  violated : FactStatus

@[legal_model] def art50ChangeApplication :
    LegalModel (FactStatus → FactStatus → Art50ChangeOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 50 "2"
       "被管护人员、被留置人员及其近亲属有权申请变更管护、留置措施。监察机关收到申请后，应当在三日以内作出决定；不同意变更措施的，应当告知申请人，并说明不同意的理由。"
     methods := [.literal]
     conclusion := "监察机关收到变更管护、留置措施的申请（`applicationReceived`）后，在三日以内作出决定（`decidedWithinThreeDays`）的义务（`dutyApplies`）成立；义务成立而未在三日以内作出决定的，违反（`violated`）成立；义务成立而决定情况未定时未定。"
     scopeNote := "只核第50条第2款监察机关收到变更申请后三日以内作出决定的义务。“三日以内”的起算和期间计算不在本模型范围；不同意变更的应当告知申请人并说明理由属于同款另一义务，未单列模型；变更条件和变更后的处理不在本模型范围。"
     externalFacts := [
       "监察机关收到被管护人员、被留置人员或者其近亲属提出的变更管护、留置措施申请的事实",
       "监察机关在收到申请后三日以内作出决定的事实"
     ] },
   fun applicationReceived decidedWithinThreeDays =>
     { dutyApplies := applicationReceived
       violated := applicationReceived.and decidedWithinThreeDays.not }⟩

-- `applicationReceived`：收到被管护人员、被留置人员或者其近亲属提出的变更管护、留置措施申请
-- `decidedWithinThreeDays`：在三日以内作出决定

theorem art50_change_duty_iff (a b : FactStatus) :
    (art50ChangeApplication.expected a b).dutyApplies = .established ↔ a = .established := by
  cases a <;> cases b <;> decide

theorem art50_change_duty_negated_iff (a b : FactStatus) :
    (art50ChangeApplication.expected a b).dutyApplies = .negated ↔ a = .negated := by
  cases a <;> cases b <;> decide

theorem art50_change_duty_undetermined_iff (a b : FactStatus) :
    (art50ChangeApplication.expected a b).dutyApplies = .undetermined ↔ a = .undetermined := by
  cases a <;> cases b <;> decide

theorem art50_change_violation_iff (a b : FactStatus) :
    (art50ChangeApplication.expected a b).violated = .established ↔ a = .established ∧ b = .negated := by
  cases a <;> cases b <;> decide

theorem art50_change_violation_negated_iff (a b : FactStatus) :
    (art50ChangeApplication.expected a b).violated = .negated ↔ a = .negated ∨ b = .established := by
  cases a <;> cases b <;> decide

theorem art50_change_violation_undetermined_iff (a b : FactStatus) :
    (art50ChangeApplication.expected a b).violated = .undetermined ↔
      a ≠ .negated ∧ b ≠ .established ∧ (a = .undetermined ∨ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem art50_change_boundaries :
    (art50ChangeApplication.expected .established .negated).violated = .established ∧
      (art50ChangeApplication.expected .established .established).violated = .negated ∧
      (art50ChangeApplication.expected .negated .negated).violated = .negated ∧
      (art50ChangeApplication.expected .established .negated).dutyApplies = .established := by
  decide

theorem art50_change_unknown_boundaries :
    (art50ChangeApplication.expected .established .undetermined).violated = .undetermined ∧
      (art50ChangeApplication.expected .undetermined .negated).violated = .undetermined ∧
      (art50ChangeApplication.expected .undetermined .established).violated = .negated ∧
      (art50ChangeApplication.expected .undetermined .undetermined).dutyApplies = .undetermined := by
  decide

@[legal_auxiliary "刑种：管制、拘役、有期徒刑"]
inductive OffsetSentence where
  | publicSurveillance
  | criminalDetention
  | fixedTermImprisonment
  deriving DecidableEq, Repr

@[legal_auxiliary "管护、留置一日折抵管制二日、折抵拘役、有期徒刑一日的确定性算术函数"]
def offsetDays (sentence : OffsetSentence) (days : Nat) : Nat :=
  match sentence with
  | .publicSurveillance => 2 * days
  | .criminalDetention => days
  | .fixedTermImprisonment => days

/-- 第50条第4款：管护、留置折抵管制、拘役、有期徒刑 -/
@[legal_model] def art50Offset :
    LegalModel (OffsetSentence → Nat → Nat) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 50 "4"
       "被管护人员、被留置人员涉嫌犯罪移送司法机关后，被依法判处管制、拘役或者有期徒刑的，管护、留置一日折抵管制二日，折抵拘役、有期徒刑一日。"
     methods := [.literal]
     conclusion := "被管护人员、被留置人员涉嫌犯罪移送司法机关后，被依法判处管制、拘役或者有期徒刑的，管护、留置一日折抵管制二日，折抵拘役、有期徒刑一日：按刑种（`OffsetSentence.publicSurveillance` 管制、`OffsetSentence.criminalDetention` 拘役、`OffsetSentence.fixedTermImprisonment` 有期徒刑）和管护、留置日数（`days`）计算折抵日数，管制为二倍，拘役、有期徒刑为一倍。"
     scopeNote := "只核第50条第4款的折抵计算：管护与留置同等适用，一日折抵管制二日，折抵拘役、有期徒刑一日。刑期起止和折抵后实际执行期限的计算不在本模型范围；`OffsetSentence` 为刑种的封闭归纳类型，`offsetDays` 为确定性算术函数而非三态事实模型。"
     externalFacts := [
       "被管护人员、被留置人员涉嫌犯罪移送司法机关后被依法判处管制、拘役或者有期徒刑的刑种",
       "管护、留置的实际日数"
     ] },
   offsetDays⟩

theorem art50_offset_public_surveillance (days : Nat) :
    art50Offset.expected .publicSurveillance days = 2 * days := rfl

theorem art50_offset_criminal_detention (days : Nat) :
    art50Offset.expected .criminalDetention days = days := rfl

theorem art50_offset_fixed_term (days : Nat) :
    art50Offset.expected .fixedTermImprisonment days = days := rfl

theorem art50_offset_boundaries :
    art50Offset.expected .publicSurveillance 0 = 0 ∧
      art50Offset.expected .publicSurveillance 1 = 2 ∧
      art50Offset.expected .criminalDetention 1 = 1 ∧
      art50Offset.expected .fixedTermImprisonment 3 = 3 := by
  decide
end CnLaw.Semantics.Constitutional.Supervision.CoerciveMeasures
