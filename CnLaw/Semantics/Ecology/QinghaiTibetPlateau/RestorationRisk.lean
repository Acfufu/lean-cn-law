import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国青藏高原生态保护法》矿区修复与生态风险防控
2023-04-26 通过，2023-09-01 施行。生态环境部全文
https://www.mee.gov.cn/home/ztbd/2022/sthjpf/fgbzjd/202308/t20230818_1038871.shtml

第33、34条查采挖禁令和开采方案，第36、38条查灾害防治与重大工程，
第40、41条查外来物种行为及省级风险评估。每次查高原范围内同一事项。
三值仅表示所问条件，证据冲突或不足记未定。否定单项条件不能推出许可或免责。
-/

namespace CnLaw.Semantics.QinghaiTibetPlateau.RestorationRisk
open CnLaw CnLaw.Organization

/-- 明列江河只确定河名，仍要核实源头自然保护地。 -/
@[legal_model, legal_non_action] inductive River where
  | yangtze | yellow | lancang | yarlung | nu
  deriving DecidableEq

@[legal_model] def rivers : LegalModel (List River) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 33 "1"
       "依法禁止在长江、黄河、澜沧江、雅鲁藏布江、怒江等江河源头自然保护地内从事不符合生态保护管控要求的采砂、采矿活动。"
     methods := [.literal]
     conclusion := "明列江河只确定河名，仍要核实源头自然保护地。"
     scopeNote := "仅列明文词项，不从列名推定个案事实。" },
   [.yangtze, .yellow, .lancang, .yarlung, .nu]⟩

@[legal_model] def riversMap : LegalModel.EnumerationMapping rivers where
  entries := [("长江", [.yangtze]),
              ("黄河", [.yellow]),
              ("澜沧江", [.lancang]),
              ("雅鲁藏布江", [.yarlung]),
              ("怒江", [.nu])]

/-- 采砂和采矿分别受限。 -/
@[legal_model, legal_action] inductive Extraction where
  | sand | ore
  deriving DecidableEq

@[legal_model] def extractions : LegalModel (List Extraction) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 33 "1"
       "依法禁止在长江、黄河、澜沧江、雅鲁藏布江、怒江等江河源头自然保护地内从事不符合生态保护管控要求的采砂、采矿活动。"
     methods := [.literal]
     conclusion := "采砂和采矿分别受限。"
     scopeNote := "仅列明文词项，不从列名推定个案事实。" },
   [.sand, .ore]⟩

@[legal_model] def extractionsMap : LegalModel.EnumerationMapping extractions where
  entries := [("采砂", [.sand]),
              ("采矿", [.ore])]

@[legal_model] def extractionsVocabulary : LegalModel (Extraction → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 33 "1"
       "依法禁止在长江、黄河、澜沧江、雅鲁藏布江、怒江等江河源头自然保护地内从事不符合生态保护管控要求的采砂、采矿活动。"
     methods := [.literal]
     conclusion := "各项均为实施具体行为，共享词汇仅标记实施这一上位概念。"
     scopeNote := "行为之间的区别由本条类型保留，不转移批准效力。" },
   fun _ => [.conduct]⟩

@[legal_model] def sourceBan : LegalModel (FactStatus → FactStatus → (Extraction → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 33 "1"
       "依法禁止在长江、黄河、澜沧江、雅鲁藏布江、怒江等江河源头自然保护地内从事不符合生态保护管控要求的采砂、采矿活动。"
     methods := [.literal]
     conclusion := "江河属于本句范围、地点在其源头自然保护地内、存在任一采挖行为且不符合管控要求才触发禁令。"
     scopeNote := "不把整条流域当作保护地，其他江河是否属于等字范围另核。"
     externalFacts := ["江河范围、源头保护地界址、同一受查活动的行为类别及其管控符合性。"] },
   fun river zone acts conforms =>
     river.and (zone.and (((acts .sand).or (acts .ore)).and conforms.not))⟩

/-- 明列江河仍需查区位，符合管控只排除本句禁令。 -/
theorem plateau_river_limits (r : River) (a : Extraction → FactStatus) (z c : FactStatus) :
    r ∈ rivers.expected ∧
    sourceBan.expected .established .negated a c = .negated ∧
    sourceBan.expected .established z a .established = .negated := by
  unfold sourceBan
  dsimp only
  cases r <;> cases z <;> cases a .sand <;> cases a .ore <;> exact ⟨by decide, rfl, rfl⟩

theorem plateau_extraction_iff (r z s m c : FactStatus) :
    sourceBan.expected r z (fun | .sand => s | .ore => m) c = .established ↔
      r = .established ∧ z = .established ∧
      (s = .established ∨ m = .established) ∧ c = .negated := by
  simp only [sourceBan, FactStatus.and_eq_established_iff]
  apply and_congr_right
  intro _
  apply and_congr_right
  intro _
  cases s <;> cases m <;> cases c <;> decide

example : sourceBan.expected .undetermined .established (fun _ => .established)
    .negated = .undetermined := rfl

@[legal_model] def mineOversight : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 34 "1"
       "青藏高原县级以上地方人民政府应当因地制宜采取消除地质灾害隐患、土地复垦、恢复植被、防治污染等措施，加快历史遗留矿山生态修复工作，加强对在建和运行中矿山的监督管理，督促采矿权人依法履行矿山污染防治和生态修复责任。"
     methods := [.literal]
     conclusion := "对县级以上地方政府，分别查历史遗留矿山修复推进与在建或运行中矿山监管。"
     scopeNote := "输出两项职责所涉对象，不互斥，不判断措施是否充分或采矿权人责任是否履行。"
     externalFacts := ["本款政府身份、历史遗留属性、在建、运行中。"] },
   fun localGov legacy building running =>
     if localGov = .established then (legacy, building.or running)
     else (.undetermined, .undetermined)⟩

/-- 主体适格时，修复对象只看历史遗留属性。 -/
theorem plateau_mine_restoration (legacy building running : FactStatus) :
    (mineOversight.expected .established legacy building running).1 = legacy := by rfl

/-- 在建和运行任一成立即纳入监管，两者都否定才排除。 -/
theorem plateau_mine_supervision (legacy building running : FactStatus) :
    (mineOversight.expected .established legacy building running).2 =
      building.or running := by rfl

theorem plateau_mine_subject_pending (g legacy building running : FactStatus)
    (h : g ≠ .established) :
    mineOversight.expected g legacy building running =
      (.undetermined, .undetermined) := by
  cases g <;> first | rfl | exact absurd rfl h

-- 非历史遗留矿山在建但尚未运行。若监管只看运行，第二项就会误判为否定。
example : mineOversight.expected .established .negated .established .negated =
    (.negated, .established) := rfl

/-- 确认运行中就应纳入监管，不能据此推断历史遗留属性。 -/
theorem plateau_operating_supervision (legacy building : FactStatus) :
    mineOversight.expected .established legacy building .established =
      (legacy, .established) := by cases building <;> rfl

example : mineOversight.expected .established .established .negated .negated =
    (.established, .negated) := rfl

example : mineOversight.expected .negated .established .established .negated =
    (.undetermined, .undetermined) := rfl

/-- 开采方案与矿区生态修复方案是两份分别核对的方案。 -/
@[legal_model, legal_non_action] inductive Plan where
  | mining | restoration
  deriving DecidableEq

@[legal_model] def plans : LegalModel (List Plan) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 34 "2"
       "在青藏高原开采矿产资源应当科学编制矿产资源开采方案和矿区生态修复方案。"
     methods := [.literal]
     conclusion := "开采方案与矿区生态修复方案是两份分别核对的方案。"
     scopeNote := "仅列明文词项，不从列名推定个案事实。" },
   [.mining, .restoration]⟩

@[legal_model] def plansMap : LegalModel.EnumerationMapping plans where
  entries := [("矿产资源开采方案", [.mining]),
              ("矿区生态修复方案", [.restoration])]

@[legal_model] def missingPlan : LegalModel (FactStatus → (Plan → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 34 "2"
       "在青藏高原开采矿产资源应当科学编制矿产资源开采方案和矿区生态修复方案。"
     methods := [.literal]
     conclusion := "查开采时是否欠缺任一方案的科学编制。"
     scopeNote := "不以闭矿为起算点，不判修复工程已验收。"
     externalFacts := ["是否开采、两份方案是否分别科学编制。"] },
   fun mining prepared => mining.and ((prepared .mining).and (prepared .restoration)).not⟩

/-- 即便开采方案已科学编制，修复方案未核也不能排除缺项。 -/
theorem plateau_restoration_gap (x : FactStatus) :
    missingPlan.expected .established (fun | .mining => .established | .restoration => x)
      = x.not := by cases x <;> rfl

theorem plateau_plan_deficit_iff (m p r : FactStatus) :
    missingPlan.expected m (fun | .mining => p | .restoration => r) = .established ↔
      m = .established ∧ (p = .negated ∨ r = .negated) := by
  cases m <;> cases p <;> cases r <;> decide

/-- 同一采矿活动符合保护管控，仍可单独查出修复方案缺项。 -/
theorem plateau_control_not_plan (z : FactStatus) :
    sourceBan.expected .established z (fun | .sand => .negated | .ore => .established)
      .established = .negated ∧
    missingPlan.expected .established (fun | .mining => .established | .restoration => .negated)
      = .established := by cases z <;> decide

/-- 逐种核实明列灾害，其他自然灾害另核。 -/
@[legal_model, legal_non_action] inductive Hazard where
  | quake | avalanche | icefall | torrent | collapse | slide | debris | outburst | thaw | fire | storm | drought
  deriving DecidableEq

@[legal_model] def hazards : LegalModel (List Hazard) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 36 "2"
       "地震、雪崩、冰崩、山洪、山体崩塌、滑坡、泥石流、冰湖溃决、冻土消融、森林草原火灾、暴雨（雪）、干旱"
     methods := [.literal]
     conclusion := "逐种核实明列灾害，其他自然灾害另核。"
     scopeNote := "仅列明文词项，不从列名推定个案事实。" },
   [.quake, .avalanche, .icefall, .torrent, .collapse, .slide, .debris, .outburst, .thaw, .fire, .storm, .drought]⟩

@[legal_model] def hazardsMap : LegalModel.EnumerationMapping hazards where
  entries := [("地震", [.quake]),
              ("雪崩", [.avalanche]),
              ("冰崩", [.icefall]),
              ("山洪", [.torrent]),
              ("山体崩塌", [.collapse]),
              ("滑坡", [.slide]),
              ("泥石流", [.debris]),
              ("冰湖溃决", [.outburst]),
              ("冻土消融", [.thaw]),
              ("森林草原火灾", [.fire]),
              ("暴雨（雪）", [.storm]),
              ("干旱", [.drought])]

@[legal_model] def hazardReview : LegalModel (FactStatus → (Hazard → FactStatus) → (Hazard → FactStatus) → Hazard → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 36 "2"
       "国务院有关部门和青藏高原县级以上地方人民政府及其有关部门应当加强对地震、雪崩、冰崩、山洪、山体崩塌、滑坡、泥石流、冰湖溃决、冻土消融、森林草原火灾、暴雨（雪）、干旱等自然灾害的调查评价和监测预警。"
     methods := [.literal]
     conclusion := "对同一灾种同时核查加强调查评价和加强监测预警。"
     scopeNote := "只核明列灾种。未确认属于本款责任主体时不评价其履行。"
     externalFacts := ["国务院有关部门或青藏高原县级以上地方人民政府及其有关部门的主体资格、两项工作记录。"] },
   fun responsible surveyed warned h =>
     if responsible = .established then (surveyed h).and (warned h) else .undetermined⟩

theorem plateau_hazard_pair (b : FactStatus) (s w : Hazard → FactStatus) (h : Hazard) :
    hazardReview.expected b s w h = .established ↔
      b = .established ∧ s h = .established ∧ w h = .established := by
  cases b <;> simp [hazardReview, FactStatus.and_eq_established_iff]

/-- 冻土消融预警记录不能填补冰湖溃决预警的证据缺口。 -/
example : hazardReview.expected .established (fun _ => .established)
    (fun | .thaw => .established | _ => .undetermined) .outburst = .undetermined := rfl

@[legal_model] def geology : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 36 "3"
       "在地质灾害易发区进行工程建设时，应当按照有关规定进行地质灾害危险性评估，及时采取工程治理或者搬迁避让等措施。"
     methods := [.literal]
     conclusion := "先查易发区与工程建设，再查危险性评估和及时措施是否有缺项。"
     scopeNote := "措施按开放范围整体核实，未强制同时治理和搬迁。"
     externalFacts := ["易发区、工程建设、按规定评估、已及时采取适当措施。"] },
   fun area works assessed timely =>
     let duty := area.and works
     (duty, duty.and (assessed.and timely).not)⟩

/-- 评估与及时措施的履行情况不改变义务是否触发。 -/
theorem plateau_geology_trigger (area works assessed timely : FactStatus) :
    (geology.expected area works assessed timely).1 = area.and works := by rfl

theorem plateau_geology_deficit (a w e t : FactStatus) :
    (geology.expected a w e t).2 = .established ↔
      (a = .established ∧ w = .established) ∧ (e = .negated ∨ t = .negated) := by
  simp only [geology, FactStatus.and_eq_established_iff]
  apply and_congr_right
  intro _
  cases e <;> cases t <;> decide

theorem plateau_geology_pending (e t : FactStatus) :
    (geology.expected .undetermined .established e t).1 = .undetermined := rfl

/-- 开工前本底、建设中影响、运营期变化与保护修复跟踪分别查证。 -/
@[legal_model, legal_non_action] inductive Stage where
  | baseline | construction | operation
  deriving DecidableEq

@[legal_model] def stages : LegalModel (List Stage) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 38 "1"
       "包括工程开工前的本底监测、工程建设中的生态和地质环境影响监测、工程运营期的生态和地质环境变化与保护修复跟踪监测。"
     methods := [.literal]
     conclusion := "开工前本底、建设中影响、运营期变化与保护修复跟踪分别查证。"
     scopeNote := "仅列明文词项，不从列名推定个案事实。" },
   [.baseline, .construction, .operation]⟩

@[legal_model] def stagesMap : LegalModel.EnumerationMapping stages where
  entries := [("工程开工前的本底监测", [.baseline]),
              ("工程建设中的生态和地质环境影响监测", [.construction]),
              ("工程运营期的生态和地质环境变化与保护修复跟踪监测", [.operation])]

@[legal_model] def lifeCycle : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → (Stage → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 38 "1"
       "重大工程建设可能造成生态和地质环境影响的，建设单位应当根据工程沿线生态和地质环境敏感脆弱区域状况，制定沿线生态和地质环境监测方案，开展生态和地质环境影响的全生命周期监测，包括工程开工前的本底监测、工程建设中的生态和地质环境影响监测、工程运营期的生态和地质环境变化与保护修复跟踪监测。"
     methods := [.literal]
     conclusion := "重大工程可能造成所述影响时触发义务。对建设单位回查沿线方案与三个阶段的明列监测。"
     scopeNote := "第二项为全周期回查，不把未到来的阶段记作漏做。主体未确认或义务未成立时不评价完成度。"
     externalFacts := ["重大工程、影响可能性、建设单位身份、依沿线状况制定方案、各阶段监测。"] },
   fun major possible builder plan done =>
     let duty := major.and possible
     (duty, if duty.and builder = .established then
       plan.and ((done .baseline).and ((done .construction).and (done .operation)))
     else .undetermined)⟩

/-- 先按重大工程和影响可能性判断触发，主体、方案和监测记录只用于回查履行。 -/
theorem plateau_monitoring_trigger (major possible builder plan : FactStatus)
    (done : Stage → FactStatus) :
    (lifeCycle.expected major possible builder plan done).1 = major.and possible := by rfl

theorem plateau_monitoring_chain (m p b s : FactStatus) (d : Stage → FactStatus) :
    (lifeCycle.expected m p b s d).2 = .established ↔
      ((m = .established ∧ p = .established) ∧ b = .established) ∧
      s = .established ∧ d .baseline = .established ∧
      d .construction = .established ∧ d .operation = .established := by
  simp only [lifeCycle, FactStatus.and_eq_established_iff]
  split <;> simp_all [FactStatus.and_eq_established_iff]

theorem plateau_baseline_missing (s c o : FactStatus) :
    (lifeCycle.expected .established .established .established s
      (fun | .baseline => .negated | .construction => c | .operation => o)).2 =
      .negated := by cases s <;> rfl

/-- 避让对象限于本款指明的三类地点。 -/
@[legal_model, legal_non_action] inductive Site where
  | habitat | corridor | plants
  deriving DecidableEq

@[legal_model] def sites : LegalModel (List Site) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 38 "2"
       "重大工程建设应当避让野生动物重要栖息地、迁徙洄游通道和国家重点保护野生植物的天然集中分布区"
     methods := [.literal]
     conclusion := "避让对象限于本款指明的三类地点。"
     scopeNote := "仅列明文词项，不从列名推定个案事实。" },
   [.habitat, .corridor, .plants]⟩

@[legal_model] def sitesMap : LegalModel.EnumerationMapping sites where
  entries := [("野生动物重要栖息地", [.habitat]),
              ("迁徙洄游通道", [.corridor]),
              ("国家重点保护野生植物的天然集中分布区", [.plants])]

@[legal_model] def avoidance : LegalModel (FactStatus → (Site → FactStatus) → (Site → FactStatus) → Site → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 38 "2"
       "重大工程建设应当避让野生动物重要栖息地、迁徙洄游通道和国家重点保护野生植物的天然集中分布区；无法避让的，应当采取修建野生动物通道、迁地保护等措施，避免或者减少对自然生态系统与野生动植物的影响。"
     methods := [.literal]
     conclusion := "逐处查重大工程涉及的地点。输出避让要求与无法避让时采取减损措施的要求。"
     scopeNote := "第二项不表示准予建设。无法避让未核时不选定路径。"
     externalFacts := ["重大工程、涉及该处、该处客观无法避让。"] },
   fun major touches impossible site =>
     let applies := major.and (touches site)
     (applies.and (impossible site).not, applies.and (impossible site))⟩

/-- 避让要求只取决于工程是否重大、是否涉及该处及该处是否无法避让。 -/
theorem plateau_avoidance_requirement (major : FactStatus)
    (touches impossible : Site → FactStatus) (site : Site) :
    (avoidance.expected major touches impossible site).1 =
      (major.and (touches site)).and (impossible site).not := by rfl

theorem plateau_mitigation_iff (m : FactStatus) (t i : Site → FactStatus) (x : Site) :
    (avoidance.expected m t i x).2 = .established ↔
      (m = .established ∧ t x = .established) ∧ i x = .established := by
  simp only [avoidance, FactStatus.and_eq_established_iff]

/-- 第一款的影响门槛不移入第二款。 -/
theorem plateau_avoidance_independent (b s : FactStatus) (d : Stage → FactStatus) (x : Site) :
    (lifeCycle.expected .established .negated b s d).1 = .negated ∧
    avoidance.expected .established (fun _ => .established) (fun _ => .negated) x =
      (.established, .negated) := by exact ⟨rfl, rfl⟩

theorem plateau_route_unknown (x : Site) :
    avoidance.expected .established (fun _ => .established) (fun _ => .undetermined) x =
      (.undetermined, .undetermined) := rfl

@[legal_model] def invasionControl : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 40 "1"
       "国务院有关部门和青藏高原省级人民政府按照职责分工，统筹推进区域外来入侵物种防控，实行外来物种引入审批管理，强化入侵物种口岸防控，加强外来入侵物种调查、监测、预警、控制、评估、清除、生态修复等工作。"
     methods := [.literal]
     conclusion := "按职责分别核实外来物种引入审批管理与入侵物种口岸防控两项任务。"
     scopeNote := "只查分工内的工作缺项，不从机关类别推出具体审批权。"
     externalFacts := ["属于所列机关、分工涵盖审批管理、分工涵盖口岸防控、已实行审批管理、已强化口岸防控。"] },
   fun competent approvalTask borderTask managed controlled =>
     if competent = .established then (approvalTask.and managed.not, borderTask.and controlled.not)
     else (.undetermined, .undetermined)⟩

theorem plateau_approval_deficit (g approval border managed controlled : FactStatus) :
    (invasionControl.expected g approval border managed controlled).1 =
      (if g = .established then approval.and managed.not else .undetermined) := by
  cases g <;> rfl

theorem plateau_border_deficit (g approval border managed controlled : FactStatus) :
    (invasionControl.expected g approval border managed controlled).2 =
      (if g = .established then border.and controlled.not else .undetermined) := by
  cases g <;> rfl

/-- 即使已实行审批管理，也不能抵销分工内未强化口岸防控的缺项。 -/
theorem plateau_border_assignment (g a b : FactStatus) :
    invasionControl.expected g a b .established .negated =
      (.negated, .established) ↔ g = .established ∧ b = .established := by
  cases g <;> cases a <;> cases b <;> decide

example : invasionControl.expected .established .established .undetermined .negated .negated =
    (.established, .undetermined) := rfl

/-- 引进、释放、丢弃逐项核实。 -/
@[legal_model, legal_action] inductive AlienAct where
  | introduce | release | discard
  deriving DecidableEq

@[legal_model] def alienActs : LegalModel (List AlienAct) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 40 "2"
       "任何单位和个人未经批准，不得擅自引进、释放或者丢弃外来物种。"
     methods := [.literal]
     conclusion := "引进、释放、丢弃逐项核实。"
     scopeNote := "仅列明文词项，不从列名推定个案事实。" },
   [.introduce, .release, .discard]⟩

@[legal_model] def alienActsMap : LegalModel.EnumerationMapping alienActs where
  entries := [("引进", [.introduce]),
              ("释放", [.release]),
              ("丢弃", [.discard])]

@[legal_model] def alienActsVocabulary : LegalModel (AlienAct → List Shared.ActionVocabulary.Action) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 40 "2"
       "任何单位和个人未经批准，不得擅自引进、释放或者丢弃外来物种。"
     methods := [.literal]
     conclusion := "各项均为实施具体行为，共享词汇仅标记实施这一上位概念。"
     scopeNote := "行为之间的区别由本条类型保留，不转移批准效力。" },
   fun _ => [.conduct]⟩

@[legal_model] def alienBan : LegalModel (FactStatus → (AlienAct → FactStatus) → (AlienAct → FactStatus) → AlienAct → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 40 "2"
       "任何单位和个人未经批准，不得擅自引进、释放或者丢弃外来物种。"
     methods := [.literal]
     conclusion := "对任何单位或个人逐行为查外来属性、实施行为和未经批准。擅自按无相应批准而自行实施核对。"
     scopeNote := "不要求已经构成入侵，不判审批权限或处罚。"
     externalFacts := ["外来物种、各行为的自行实施事实与批准是否覆盖该行为。"] },
   fun alien acts approved a => alien.and ((acts a).and (approved a).not)⟩

theorem plateau_alien_ban_iff (f : FactStatus) (a p : AlienAct → FactStatus) (x : AlienAct) :
    alienBan.expected f a p x = .established ↔
      f = .established ∧ a x = .established ∧ p x = .negated := by
  simp only [alienBan, FactStatus.and_eq_established_iff]
  cases p x <;> simp [FactStatus.not]

/-- 批准仅覆盖引进时，已自行释放仍命中禁令。 -/
theorem plateau_release_separate (d : FactStatus) :
    let p : AlienAct → FactStatus := fun | .introduce => .established | .release => .negated | .discard => d
    alienBan.expected .established (fun _ => .established) p .introduce = .negated ∧
    alienBan.expected .established (fun _ => .established) p .release = .established := by
  exact ⟨rfl, rfl⟩

theorem plateau_approval_unknown (x : AlienAct) :
    alienBan.expected .established (fun _ => .established) (fun _ => .undetermined) x =
      .undetermined := rfl

@[legal_model] def regionalImpact : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_023", "2023-09-01"⟩ 41 "2"
       "青藏高原省级人民政府应当开展雪山冰川冻土消融退化对区域生态系统影响的监测与风险评估。"
     methods := [.literal]
     conclusion := "省级人民政府须兼做区域生态系统影响监测与风险评估。"
     scopeNote := "只查雪山冰川冻土消融退化的区域影响，其他主体履行情况不据此评价。"
     externalFacts := ["青藏高原省级人民政府身份、影响监测和风险评估。"] },
   fun province monitoring risk =>
     if province = .established then monitoring.and risk else .undetermined⟩

theorem plateau_regional_pair (p m r : FactStatus) :
    regionalImpact.expected p m r = .established ↔
      p = .established ∧ m = .established ∧ r = .established := by
  cases p <;> simp [regionalImpact, FactStatus.and_eq_established_iff]

/-- 具备一般防灾职责不能代替省级身份。 -/
theorem plateau_provincial_scope (m r : FactStatus) :
    hazardReview.expected .established (fun _ => .established) (fun _ => .established)
      .thaw = .established ∧ regionalImpact.expected .negated m r = .undetermined := by
  exact ⟨rfl, rfl⟩

-- 按正文顺序逐一锁定主引及辅引位置。
example :
    [rivers.reading,
     extractions.reading,
     extractionsVocabulary.reading,
     sourceBan.reading,
     mineOversight.reading,
     plans.reading,
     missingPlan.reading,
     hazards.reading,
     hazardReview.reading,
     geology.reading,
     stages.reading,
     lifeCycle.reading,
     sites.reading,
     avoidance.reading,
     invasionControl.reading,
     alienActs.reading,
     alienActsVocabulary.reading,
     alienBan.reading,
     regionalImpact.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    [((33, "1"), []),
     ((33, "1"), []),
     ((33, "1"), []),
     ((33, "1"), []),
     ((34, "1"), []),
     ((34, "2"), []),
     ((34, "2"), []),
     ((36, "2"), []),
     ((36, "2"), []),
     ((36, "3"), []),
     ((38, "1"), []),
     ((38, "1"), []),
     ((38, "2"), []),
     ((38, "2"), []),
     ((40, "1"), []),
     ((40, "2"), []),
     ((40, "2"), []),
     ((40, "2"), []),
     ((41, "2"), [])] := rfl

end CnLaw.Semantics.QinghaiTibetPlateau.RestorationRisk
