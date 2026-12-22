import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国安全生产法》从业人员的保险保障、拒绝权和事故救济
2021-09-01 施行的修正文本。2026-11-06 修改决定未改第51、52、54、56、57、60条。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

先区分保险履行与合同记载，再核对作业中的指令、工会建议及事故后的不同请求。
逐次核对同一主体关系、事件与时点。证据矛盾的单项填未定，主体不符或不明保留未定。
否定仅指所问条件不成立，不判免责或处罚。
-/

namespace CnLaw.Semantics.WorkerSafeguards.WorkplaceRights
open CnLaw CnLaw.Organization
open FactStatus

@[legal_model] def injuryCover :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 51 "1"
        "生产经营单位必须依法参加工伤保险，为从业人员缴纳保险费。"
     methods := [.literal]
     conclusion := "单位须依法参保并为该从业人员缴费，缺一即未满足两项要求。"
     scopeNote := "只查两项履行，不据此认定待遇资格。"
     externalFacts := ["单位与从业人员关系、参保和缴费。"] },
   fun parties enrolled paid =>
     if parties = established then enrolled.and paid else undetermined⟩

theorem injury_cover_both (u e p : FactStatus) :
    (injuryCover.expected u e p = established ↔
      u = established ∧ e = established ∧ p = established) ∧
    (injuryCover.expected u e p = negated ↔
      u = established ∧ (e = negated ∨ p = negated)) := by
  cases u <;> cases e <;> cases p <;> decide

@[legal_model] def liabilityGap :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 51 "2"
        "国家鼓励生产经营单位投保安全生产责任保险；属于国家规定的高危行业、领域的生产经营单位，应当投保安全生产责任保险。"
     methods := [.literal]
     conclusion := "仅国家规定的高危行业、领域触发此处强制投保，另查是否未投保。"
     scopeNote := "一般鼓励不产生本句的强制投保缺口。"
     externalFacts := ["生产经营单位身份、国家规定范围的归属、安全生产责任保险投保事实。"] },
   fun entity highRisk insured =>
     if entity = established then highRisk.and insured.not else undetermined⟩

theorem liability_cover_gap (u h i : FactStatus) :
    (liabilityGap.expected u h i = established ↔
      u = established ∧ h = established ∧ i = negated) ∧
    (liabilityGap.expected u h i = negated ↔
      u = established ∧ (h = negated ∨ i = established)) := by
  cases u <;> cases h <;> cases i <;> decide

/-- 劳动合同中逐项检查的记载内容。 -/
@[legal_model, legal_non_action] inductive Clause where
  | safety | prevention | insurance
  deriving DecidableEq

@[legal_model] def clauses :
    LegalModel (List Clause) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 52 "1"
        "生产经营单位与从业人员订立的劳动合同，应当载明有关保障从业人员劳动安全、防止职业危害的事项，以及依法为从业人员办理工伤保险的事项。"
     methods := [.literal]
     conclusion := "保障劳动安全、防止职业危害和办理工伤保险分项检查。"
     scopeNote := "仅列本款要求记载的事项。" },
   [.safety, .prevention, .insurance]⟩

@[legal_model] def clauseTerms : LegalModel.EnumerationMapping clauses where
  entries := [("保障从业人员劳动安全", [.safety]), ("防止职业危害", [.prevention]),
    ("依法为从业人员办理工伤保险", [.insurance])]

@[legal_model] def contractContents :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 52 "1"
        "生产经营单位与从业人员订立的劳动合同，应当载明有关保障从业人员劳动安全、防止职业危害的事项，以及依法为从业人员办理工伤保险的事项。"
     methods := [.literal]
     conclusion := "三类事项须全部载明。"
     scopeNote := "只核单位与从业人员订立的劳动合同，不推断实际参保。"
     externalFacts := ["合同关系及三类记载事实。"] },
   fun contract safety prevention insurance =>
     if contract = established then
       FactStatus.all (clauses.expected.map fun
         | .safety => safety
         | .prevention => prevention
         | .insurance => insurance)
     else undetermined⟩

theorem worker_contract_contents (c s p i : FactStatus) :
    (contractContents.expected c s p i = established ↔
      c = established ∧ s = established ∧ p = established ∧ i = established) ∧
    (contractContents.expected c s p i = negated ↔
      c = established ∧ (s = negated ∨ p = negated ∨ i = negated)) := by
  cases c <;> cases s <;> cases p <;> cases i <;> decide

/-- 记载齐全仍可能未缴费，已参保缴费也不能补足合同漏项。 -/
theorem worker_record_and_payment (e : FactStatus) :
    (contractContents.expected established established established established,
     injuryCover.expected established e negated) = (established, negated) ∧
    (contractContents.expected established established established negated,
     injuryCover.expected established established established) = (negated, established) := by
  cases e <;> decide

/-- 两种可以独立核定的指令性质，同一指令可以兼具。 -/
@[legal_model, legal_non_action] inductive OrderGround where
  | irregular | forcedRisk
  deriving DecidableEq

@[legal_model] def grounds :
    LegalModel (List OrderGround) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 54 "1"
        "有权拒绝违章指挥和强令冒险作业。"
     methods := [.literal]
     conclusion := "和连接拒绝权的两个对象。"
     scopeNote := "限本款后半句。" },
   [.irregular, .forcedRisk]⟩

@[legal_model] def groundTerms : LegalModel.EnumerationMapping grounds where
  entries := [("违章指挥", [.irregular]), ("强令冒险作业", [.forcedRisk])]

@[legal_model] def mayRefuse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 54 "1"
        "有权拒绝违章指挥和强令冒险作业。"
     methods := [.literal]
     conclusion := "任一类指令即可拒绝，无须两类同时出现。"
     scopeNote := "不判断是否实际拒绝及事后待遇。"
     externalFacts := ["从业人员身份及所受指令的两种性质。"] },
   fun worker irregular forcedRisk =>
     if worker = established then
       grounds.expected.foldr (fun g acc =>
         (match g with
          | .irregular => irregular
          | .forcedRisk => forcedRisk).or acc) negated
     else undetermined⟩

theorem unsafe_order_refusal (w i f : FactStatus) :
    (mayRefuse.expected w i f = established ↔
      w = established ∧ (i = established ∨ f = established)) ∧
    (mayRefuse.expected w i f = negated ↔
      w = established ∧ i = negated ∧ f = negated) := by
  cases w <;> cases i <;> cases f <;> decide

@[legal_model] def treatmentGap :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 56 "1"
        "生产经营单位发生生产安全事故后，应当及时采取措施救治有关人员。"
     methods := [.literal]
     conclusion := "单位发生生产安全事故后，应及时采取救治措施，核查是否欠缺。"
     scopeNote := "不以从业人员民事赔偿权为前提，不限于从业人员。"
     externalFacts := ["生产经营单位身份、本单位事故、是否及时采取措施救治有关人员。"] },
   fun entity accident timely =>
     if entity = established then accident.and timely.not else undetermined⟩

theorem accident_treatment_gap (u a t : FactStatus) :
    (treatmentGap.expected u a t = established ↔
      u = established ∧ a = established ∧ t = negated) ∧
    (treatmentGap.expected u a t = negated ↔
      u = established ∧ (a = negated ∨ t = established)) := by
  cases u <;> cases a <;> cases t <;> decide

@[legal_model] def civilDemand :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 56 "2"
        "因生产安全事故受到损害的从业人员，除依法享有工伤保险外，依照有关民事法律尚有获得赔偿的权利的，有权提出赔偿要求。"
     methods := [.literal]
     conclusion := "因生产安全事故受损且依民法尚有赔偿权，方命中本款赔偿请求。"
     scopeNote := "不另要求工伤保险已经给付，不计算赔偿额或判定重复受偿。"
     externalFacts := ["从业人员身份、该事故所致损害、依有关民事法律尚有赔偿权。"] },
   fun worker harm residual =>
     if worker = established then harm.and residual else undetermined⟩

theorem residual_accident_claim (w h r : FactStatus) :
    (civilDemand.expected w h r = established ↔
      w = established ∧ h = established ∧ r = established) ∧
    (civilDemand.expected w h r = negated ↔
      w = established ∧ (h = negated ∨ r = negated)) := by
  cases w <;> cases h <;> cases r <;> decide

@[legal_model] def managementAndRefusal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 57 "1"
        "从业人员在作业过程中，应当严格落实岗位安全责任，遵守本单位的安全生产规章制度和操作规程，服从管理，"
     methods := [.literal, .systematic]
     supporting := [⟨mayRefuse.reading.source, .relatedProvision, "具体指令的法定拒绝权。"⟩]
     conclusion := "分别返回作业中的一般服从管理义务和针对该指令的拒绝权。一般义务不消除明文拒绝权。"
     scopeNote := "首项不判具体指令必须执行。拒绝权不以已经开始作业为前提。"
     externalFacts := ["从业人员身份、作业阶段及指令性质。"] },
   fun worker working irregular forcedRisk =>
     (if worker = established then working else undetermined,
      mayRefuse.expected worker irregular forcedRisk)⟩

theorem management_refusal_components (w a i f : FactStatus) :
    ((managementAndRefusal.expected w a i f).1 = established ↔
      w = established ∧ a = established) ∧
    ((managementAndRefusal.expected w a i f).1 = negated ↔
      w = established ∧ a = negated) ∧
    (managementAndRefusal.expected w a i f).2 = mayRefuse.expected w i f := by
  cases w <;> cases a <;> cases i <;> cases f <;> decide

/-- 即使另一性质未知或明确不存在，作业中的一般义务也不排除拒绝权。 -/
theorem on_shift_refusal (other : FactStatus) :
    managementAndRefusal.expected established established established other =
      (established, established) ∧
    managementAndRefusal.expected established established other established =
      (established, established) := by
  cases other <;> decide

@[legal_model] def unionEvacuation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 60 "2"
        "发现危及从业人员生命安全的情况时，有权向生产经营单位建议组织从业人员撤离危险场所，生产经营单位必须立即作出处理。"
     methods := [.literal]
     conclusion := "工会发现危及从业人员生命安全的情况有权建议组织撤离，提出该建议后单位必须立即处理。"
     scopeNote := "两项分别为建议权和本句的立即处理义务，不判是否必须照办或有无其他处置义务。"
     externalFacts := ["工会与生产经营单位身份、工会发现生命危险、已向单位建议组织从业人员撤离危险场所。"] },
   fun parties danger advised =>
     if parties = established then (danger, danger.and advised)
     else (undetermined, undetermined)⟩

theorem union_evacuation_stages (u d a : FactStatus) :
    (unionEvacuation.expected u d a).1 = (if u = established then d else undetermined) ∧
    ((unionEvacuation.expected u d a).2 = established ↔
      u = established ∧ d = established ∧ a = established) ∧
    ((unionEvacuation.expected u d a).2 = negated ↔
      u = established ∧ (d = negated ∨ a = negated)) := by
  cases u <;> cases d <;> cases a <;> decide

theorem union_advice_pending (a : FactStatus) :
    unionEvacuation.expected established established a = (established, a) := by
  cases a <;> rfl

example : mayRefuse.expected established negated undetermined = undetermined := rfl
example : civilDemand.expected established established negated = negated := rfl

-- 一并固定按条文排列的主引和每一项辅引。
example :
    [injuryCover.reading,
     liabilityGap.reading,
     clauses.reading,
     contractContents.reading,
     grounds.reading,
     mayRefuse.reading,
     treatmentGap.reading,
     civilDemand.reading,
     managementAndRefusal.reading,
     unionEvacuation.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun t => (t.source.provision.article, t.source.provision.paragraph))) =
    [((51, "1"), []),
     ((51, "2"), []),
     ((52, "1"), []),
     ((52, "1"), []),
     ((54, "1"), []),
     ((54, "1"), []),
     ((56, "1"), []),
     ((56, "2"), []),
     ((57, "1"), [(54, "1")]),
     ((60, "2"), [])] := rfl

end CnLaw.Semantics.WorkerSafeguards.WorkplaceRights
