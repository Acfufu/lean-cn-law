import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国禁毒法》第三章的管制与现场处置
2007-12-29 通过，2008-06-01 施行。第19、20条核种植与警戒，第21、23条核
制度范围与流失处置，第26至28条核检查、巡查报告与收缴。每次评价同一事件、
主体和对象。证据冲突的单项填未定，否定仅指本项条件不成立，不推出免责。
https://xz.spb.gov.cn/xzyzglj/c100065/c100066/202306/18b41a8d9a364a7f95e8ca43b44051d6.shtml
-/

namespace CnLaw.Semantics.DrugControl.Precursors
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans
open CnLaw.Semantics.Shared.ActionVocabulary (Action)

/-- 未确认主体或适用场景时不作个案评价。 -/
@[legal_model] def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_auxiliary "三值析取成立的通用等价式"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_model, legal_non_action] inductive Crop where
  | poppy | coca | cannabis
  deriving DecidableEq

@[legal_model] def crops : LegalModel (List Crop) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 19 "1"
        "罂粟、古柯植物、大麻植物"
     methods := [.literal]
     conclusion := "逐名列出三类，其他原植物另核两项条件。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [.poppy, .coca, .cannabis]⟩

@[legal_model] def cropsTerms : LegalModel.EnumerationMapping crops :=
  { entries := [("罂粟", [.poppy]),
                ("古柯植物", [.coca]),
                ("大麻植物", [.cannabis])] }

/-- 已确认正在种植。药用原植物管制与非法种植禁令分别判断。 -/
@[legal_model] def cultivation :
    LegalModel (FactStatus → (Crop → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 19 "1"
        "国家对麻醉药品药用原植物种植实行管制。禁止非法种植罂粟、古柯植物、大麻植物以及国家规定管制的可以用于提炼加工毒品的其他原植物。"
     methods := [.literal]
     conclusion := "管制本身不证明非法。其他原植物须国家规定管制且可以用于提炼加工毒品。"
     scopeNote := "只核种植，不处理种子、幼苗的流通。"
     externalFacts := ["麻醉药品药用原植物属性、各列名种属、国家管制、提炼加工可能性及种植非法性。"] },
   fun medicinal identified controlled usable illegal =>
     let named := (crops.expected.map identified).foldr FactStatus.or .negated
     (medicinal, illegal.and (named.or (controlled.and usable)))⟩

theorem cultivation_iff (m c u i : FactStatus) (f : Crop → FactStatus) :
    (cultivation.expected m f c u i).2 = .established ↔
      i = .established ∧ ((∃ x, f x = .established) ∨ c = .established ∧ u = .established) := by
  simp only [cultivation, crops, List.map, List.foldr, FactStatus.and_eq_established_iff, either]
  have h : (∃ x, f x = .established) ↔
      f .poppy = .established ∨ f .coca = .established ∨ f .cannabis = .established := by
    constructor
    · rintro ⟨x, hx⟩
      cases x <;> simp [hx]
    · rintro (hp | hc | ha)
      · exact ⟨.poppy, hp⟩
      · exact ⟨.coca, hc⟩
      · exact ⟨.cannabis, ha⟩
  simp [h]

theorem control_without_prohibition (f : Crop → FactStatus) (c u : FactStatus) :
    cultivation.expected .established f c u .negated = (.established, .negated) := rfl

@[legal_model] def governments : LegalModel (List OrgType) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 19 "2"
        "地方各级人民政府"
     methods := [.literal]
     conclusion := "各地方层级均在内。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [localGovernmentType]⟩

@[legal_model] def governmentsTerms : LegalModel.EnumerationMapping governments :=
  { entries := [("地方各级人民政府", [localGovernmentType])] }

@[legal_model, legal_organization_use] def governmentsRefs : OrganizationReferences governmentsTerms :=
  ⟨fun t => some (.organizationType t)⟩

@[legal_model] def committees : LegalModel (List OrgType) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 19 "2"
        "村民委员会、居民委员会"
     methods := [.literal]
     conclusion := "两种委员会承担相同的制止、铲除和报告义务。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [villageCommitteeType, residentCommitteeType]⟩

@[legal_model] def committeesTerms : LegalModel.EnumerationMapping committees :=
  { entries := [("村民委员会", [villageCommitteeType]),
                ("居民委员会", [residentCommitteeType])] }

@[legal_model, legal_organization_use] def committeesRefs : OrganizationReferences committeesTerms :=
  ⟨fun t => some (.organizationType t)⟩

/-- 两项分别核政府立即采取措施、委员会及时处置并报告的履行情况。 -/
@[legal_model] def response :
    LegalModel (OrgType → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 19 "2"
        "地方各级人民政府发现非法种植毒品原植物的，应当立即采取措施予以制止、铲除。村民委员会、居民委员会发现非法种植毒品原植物的，应当及时予以制止、铲除，并向当地公安机关报告。"
     methods := [.literal]
     conclusion := "政府立即采取制止、铲除措施。两委及时制止、铲除，还须向当地公安机关报告。"
     scopeNote := "只评价发现非法种植后的履行。另一类主体的履行问题留未定。"
     externalFacts := ["发现非法种植、按对应时效制止和铲除或采取相应措施、向当地公安机关报告。"] },
   fun actor found stop uproot report =>
     let measures := stop.and uproot
     (withinScope (found.and (.ofBool (governments.expected.contains actor))) measures,
      withinScope (found.and (.ofBool (committees.expected.contains actor))) (measures.and report))⟩

theorem response_split (r : FactStatus) :
    let check := fun a => response.expected a .established .established .established r
    check localGovernmentType = (.established, .undetermined) ∧
    check villageCommitteeType = (.undetermined, r) ∧
    check residentCommitteeType = (.undetermined, r) := by
  cases r <;> decide

theorem committee_compliance (s u r : FactStatus) :
    (response.expected villageCommitteeType .established s u r).2 = .established ↔
      (s = .established ∧ u = .established) ∧ r = .established := by
  change (s.and u).and r = .established ↔ _
  simp only [FactStatus.and_eq_established_iff]

/-- 已发现时，政府履行只取决于两项措施，报告状态不影响结果。 -/
theorem government_response_eq (s u r : FactStatus) :
    response.expected localGovernmentType .established s u r =
      (s.and u, .undetermined) := by
  rfl

theorem village_response_eq (s u r : FactStatus) :
    response.expected villageCommitteeType .established s u r =
      (.undetermined, (s.and u).and r) := by
  rfl

theorem resident_response_eq (s u r : FactStatus) :
    response.expected residentCommitteeType .established s u r =
      (.undetermined, (s.and u).and r) := by
  rfl

/-- 明确未发现或发现事实待核时，两项履行情况均不作判断。 -/
theorem response_without_confirmed_discovery (actor : OrgType) (found s u r : FactStatus)
    (h : found ≠ .established) :
    response.expected actor found s u r = (.undetermined, .undetermined) := by
  simp only [response, withinScope, FactStatus.and_eq_established_iff, h, false_and, ite_false]

-- 居委会仅漏铲除。只查制止和报告会把第二项误判为已履行。
example : (response.expected residentCommitteeType .established .established
    .negated .established).2 = .negated := by
  rfl

-- 政府已采取制止措施但未采取铲除措施。只查制止会把第一项误判为已履行。
example : (response.expected localGovernmentType .established .established
    .negated .established).1 = .negated := by
  rfl

/-- 先核警戒人员责令立即离开的条件，再核强行带离。拒绝专指拒不执行该命令。 -/
@[legal_model] def removal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 20 "3"
        "未经许可，擅自进入国家确定的麻醉药品药用原植物种植企业的提取加工场所或者国家设立的麻醉药品储存仓库等警戒区域的，由警戒人员责令其立即离开；拒不离开的，强行带离现场。"
     methods := [.literal]
     conclusion := "未经许可擅入警戒区域触发责令离开，已经责令且拒不离开才进入强行带离阶段。"
     scopeNote := "等警戒区域按开放范围核定。没有命令却记录拒绝时，带离条件未决。"
     externalFacts := ["警戒人员、警戒区域、未经许可擅入、已责令立即离开、拒不离开。"] },
   fun guard zone intrusion ordered refusal =>
     let trigger := zone.and intrusion
     (withinScope guard trigger, withinScope guard
       (if ordered = .negated ∧ refusal = .established then .undetermined
        else trigger.and (ordered.and refusal)))⟩

theorem removal_iff (z i o r : FactStatus) :
    (removal.expected .established z i o r).2 = .established ↔
      (z = .established ∧ i = .established) ∧ o = .established ∧ r = .established := by
  cases z <;> cases i <;> cases o <;> cases r <;> decide

theorem inconsistent_refusal (z i : FactStatus) :
    removal.expected .established z i .negated .established = (z.and i, .undetermined) := rfl

/-- 两款所列活动的并集。经营与购买分别核对。 -/
@[legal_model, legal_action] inductive Activity where
  | experiment | production | business | use | storage | transport | purchase
  deriving DecidableEq

@[legal_model] def medicines : LegalModel (List Activity) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 21 "1"
        "实验研究、生产、经营、使用、储存、运输"
     methods := [.literal]
     conclusion := "麻醉药品、精神药品的许可和查验覆盖六类活动。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [.experiment, .production, .business, .use, .storage, .transport]⟩

@[legal_model] def medicinesTerms : LegalModel.EnumerationMapping medicines :=
  { entries := [("实验研究", [.experiment]),
                ("生产", [.production]),
                ("经营", [.business]),
                ("使用", [.use]),
                ("储存", [.storage]),
                ("运输", [.transport])] }

@[legal_model] def precursors : LegalModel (List Activity) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 21 "2"
        "生产、经营、购买、运输"
     methods := [.literal]
     conclusion := "易制毒化学品的许可制度列明四类活动。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [.production, .business, .purchase, .transport]⟩

@[legal_model] def precursorsTerms : LegalModel.EnumerationMapping precursors :=
  { entries := [("生产", [.production]),
                ("经营", [.business]),
                ("购买", [.purchase]),
                ("运输", [.transport])] }

@[legal_model] def activityActions : LegalModel (Activity → List Action) :=
  ⟨{ source := medicines.reading.source
     supporting := [⟨precursors.reading.source, .relatedProvision, "补入购买及两款共有活动。"⟩]
     methods := [.literal]
     conclusion := "实验研究对应研究，经营对应经营管理，其余按开展相关活动记录。"
     scopeNote := "共享动作只作上位归类，具体活动仍由本条区分。" },
   fun
   | .experiment => [.research]
   | .business => [.manage]
   | _ => [.conduct]⟩

/-- 分别查询同一活动在两个物质范围内的制度列名，结果不表示个案审批。 -/
@[legal_model] def regimes : LegalModel (Activity → Bool × Bool) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 21 "1"
        "国家对麻醉药品和精神药品实行管制，对麻醉药品和精神药品的实验研究、生产、经营、使用、储存、运输实行许可和查验制度。"
     supporting := [⟨.inEdition ⟨"cn_04_051", "2008-06-01"⟩ 21 "2"
        "国家对易制毒化学品的生产、经营、购买、运输实行许可制度。", .relatedProvision, "易制毒化学品仅就本款核许可制度列名。"⟩]
     methods := [.literal]
     conclusion := "对比药品许可和查验与易制毒化学品许可的活动范围。"
     scopeNote := "不从未列名推定合法，也不从许可制度推定逐笔审批。第25条所指具体办法另查。" },
   fun a => (medicines.expected.contains a, precursors.expected.contains a)⟩

theorem common_activities (a : Activity) :
    regimes.expected a = (true, true) ↔
      a = .production ∨ a = .business ∨ a = .transport := by
  cases a <;> decide

theorem distinct_activities (a : Activity) :
    (regimes.expected a = (false, true) ↔ a = .purchase) ∧
    (regimes.expected a = (true, false) ↔
      a = .experiment ∨ a = .use ∨ a = .storage) := by
  cases a <;> decide

/-- 案发单位的三项履行事实分别包含法定时点和报告对象。 -/
@[legal_model] def incident :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 23 "1"
        "发生麻醉药品、精神药品和易制毒化学品被盗、被抢、丢失或者其他流入非法渠道的情形，案发单位应当立即采取必要的控制措施，并立即向公安机关报告，同时依照规定向有关主管部门报告。"
     methods := [.literal]
     conclusion := "发生所列事件后，立即控制、立即报警、同时依规向有关主管部门报告须一并履行。"
     scopeNote := "只核案发单位的履行，不由报警推定公安机关已接报。"
     externalFacts := ["案发单位身份，三类物质被盗、被抢、丢失或其他流入非法渠道事件，三项履行情况。"] },
   fun unit event control police authority =>
     withinScope (unit.and event) ((control.and police).and authority)⟩

theorem incident_compliance (c p a : FactStatus) :
    incident.expected .established .established c p a = .established ↔
      (c = .established ∧ p = .established) ∧ a = .established := by
  change (c.and p).and a = .established ↔ _
  simp only [FactStatus.and_eq_established_iff]

/-- 及时调查义务与对相关单位采取必要控制措施的权限。 -/
@[legal_model] def investigation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 23 "2"
        "公安机关接到报告后，或者有证据证明麻醉药品、精神药品和易制毒化学品可能流入非法渠道的，应当及时开展调查，并可以对相关单位采取必要的控制措施。"
     methods := [.literal]
     conclusion := "接报与有证据证明可能流入非法渠道择一即可。调查为义务，控制为权限。"
     scopeNote := "第二项只查拟采取的措施，不认定必须实施。"
     externalFacts := ["公安机关身份、接报、法定证据、目标单位相关性、措施必要性。"] },
   fun police received evidence related necessary =>
     let trigger := received.or evidence
     (withinScope police trigger, withinScope police (trigger.and (related.and necessary)))⟩

theorem investigation_split (r e a n : FactStatus) :
    let result := investigation.expected .established r e a n
    (result.1 = .established ↔ r = .established ∨ e = .established) ∧
    (result.2 = .established ↔ (r = .established ∨ e = .established) ∧
      a = .established ∧ n = .established) := by
  simp only [investigation, withinScope, ite_true, true_and, FactStatus.and_eq_established_iff, either]

theorem evidence_alone (r : FactStatus) :
    investigation.expected .established r .established .established .undetermined =
      (.established, .undetermined) := by
  cases r <;> decide

@[legal_model, legal_non_action] inductive Site where
  | border | artery | port | airport | railway | coach | pier
  deriving DecidableEq

@[legal_model] def sites : LegalModel (List Site) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 26 "1"
        "边境地区、交通要道、口岸以及飞机场、火车站、长途汽车站、码头"
     methods := [.literal]
     conclusion := "同一地点符合任一列名类别即可。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [.border, .artery, .port, .airport, .railway, .coach, .pier]⟩

@[legal_model] def sitesTerms : LegalModel.EnumerationMapping sites :=
  { entries := [("边境地区", [.border]),
                ("交通要道", [.artery]),
                ("口岸", [.port]),
                ("飞机场", [.airport]),
                ("火车站", [.railway]),
                ("长途汽车站", [.coach]),
                ("码头", [.pier])] }

@[legal_model, legal_non_action] inductive Target where
  | traveler | article | cargo | vehicle
  deriving DecidableEq

@[legal_model] def targets : LegalModel (List Target) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 26 "1"
        "来往人员、物品、货物以及交通工具"
     methods := [.literal]
     conclusion := "交通工具属于检查对象。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [.traveler, .article, .cargo, .vehicle]⟩

@[legal_model] def targetsTerms : LegalModel.EnumerationMapping targets :=
  { entries := [("来往人员", [.traveler]),
                ("物品", [.article]),
                ("货物", [.cargo]),
                ("交通工具", [.vehicle])] }

@[legal_auxiliary "在有限表中合并可重叠类别的三值证据"]
private def anyEvidence {α : Type} (xs : List α) (f : α → FactStatus) :=
  (xs.map f).foldr FactStatus.or .negated

@[legal_auxiliary "有限表上三值析取与存在量词的等价式"]
private theorem anyEvidence_iff {α : Type} (xs : List α) (f : α → FactStatus) :
    anyEvidence xs f = .established ↔ ∃ x ∈ xs, f x = .established := by
  induction xs with
  | nil => simp [anyEvidence]
  | cons x xs ih =>
    change (f x).or (anyEvidence xs f) = .established ↔ _
    simp [either, ih]

/-- 仅核公安机关对毒品和易制毒化学品的检查权限。 -/
@[legal_model] def inspection :
    LegalModel (FactStatus → FactStatus → (Site → FactStatus) → (Target → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 26 "1"
        "公安机关根据查缉毒品的需要，可以在边境地区、交通要道、口岸以及飞机场、火车站、长途汽车站、码头对来往人员、物品、货物以及交通工具进行毒品和易制毒化学品检查"
     methods := [.literal]
     conclusion := "须有查缉毒品需要，地点与对象各须命中至少一类。"
     scopeNote := "只核公安机关可以检查的条件，配合、海关和邮政检查另论。"
     externalFacts := ["公安机关身份、查缉需要、地点和对象各类别证据。"] },
   fun police need place target =>
     withinScope police (need.and
       ((anyEvidence sites.expected place).and (anyEvidence targets.expected target)))⟩

theorem inspection_iff (n : FactStatus) (p : Site → FactStatus) (t : Target → FactStatus) :
    inspection.expected .established n p t = .established ↔
      n = .established ∧ (∃ x ∈ sites.expected, p x = .established) ∧
        ∃ y ∈ targets.expected, t y = .established := by
  simp only [inspection, withinScope, ite_true, FactStatus.and_eq_established_iff, anyEvidence_iff]

theorem wrong_inspector (a n : FactStatus) (p : Site → FactStatus) (t : Target → FactStatus)
    (h : a ≠ .established) : inspection.expected a n p t = .undetermined := by
  simp [inspection, withinScope, h]

example : inspection.expected .established .established
    (fun s => .ofBool (s == .pier)) (fun t => .ofBool (t == .vehicle)) = .established := by decide

/-- 第一项是巡查制度尚未建立，第二项是发现后立即报告义务的触发。 -/
@[legal_model] def venue :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 27 "1"
        "娱乐场所应当建立巡查制度，发现娱乐场所内有毒品违法犯罪活动的，应当立即向公安机关报告。"
     methods := [.literal]
     conclusion := "建立巡查制度不以发现为前提。发现本场所内毒品违法犯罪活动才触发立即报警。"
     scopeNote := "限娱乐场所，不判断经营管理人员处罚。"
     externalFacts := ["娱乐场所身份、制度已建立、发现毒品违法犯罪活动、活动在本场所内。"] },
   fun entertainment patrol found inside =>
     (withinScope entertainment patrol.not, withinScope entertainment (found.and inside))⟩

theorem venue_independence (p f i : FactStatus) :
    let result := venue.expected .established p f i
    (result.1 = .established ↔ p = .negated) ∧
    (result.2 = .established ↔ f = .established ∧ i = .established) := by
  cases p <;> cases f <;> cases i <;> decide

theorem venue_unknown (p : FactStatus) :
    venue.expected .established p .established .undetermined = (p.not, .undetermined) := rfl

@[legal_model, legal_non_action] inductive Asset where
  | tool | equipment | funds
  deriving DecidableEq

@[legal_model] def assets : LegalModel (List Asset) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 28 "1"
        "工具、设备、资金"
     methods := [.literal]
     conclusion := "末组的本人所有和直接用于实施行为两项限定适用于三类财物。"
     scopeNote := "仅核本款列名范围，个案归类另核。" },
   [.tool, .equipment, .funds]⟩

@[legal_model] def assetsTerms : LegalModel.EnumerationMapping assets :=
  { entries := [("工具", [.tool]),
                ("设备", [.equipment]),
                ("资金", [.funds])] }

/-- 各项对同一物分别核证。不同依据可以重叠。 -/
@[legal_model] structure Recovery where
  lawfullyFoundDrug : FactStatus
  consumptionUtensil : FactStatus -- 吸食、注射毒品的用具
  illicitProceeds : FactStatus -- 毒品违法犯罪的非法所得
  gains : FactStatus -- 上述非法所得的收益
  kind : Asset → FactStatus
  own : FactStatus -- 实施行为的本人所有
  direct : FactStatus -- 直接用于实施毒品违法犯罪行为

@[legal_model] def collection : LegalModel (Recovery → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_051", "2008-06-01"⟩ 28 "1"
        "对依法查获的毒品，吸食、注射毒品的用具，毒品违法犯罪的非法所得及其收益，以及直接用于实施毒品违法犯罪行为的本人所有的工具、设备、资金，应当收缴，依照规定处理。"
     methods := [.literal]
     conclusion := "各组独立触发收缴并依规处理。末组同时要求财物种类、本人所有及直接用于实施。"
     scopeNote := "只判物的收缴依据，不认定处置主体、查获程序或具体移交方式。"
     externalFacts := ["各组完整事实，末组的种类、所有权与直接用途。毒品属性有争议时留未定。"] },
   fun f => f.lawfullyFoundDrug.or (f.consumptionUtensil.or (f.illicitProceeds.or
     (f.gains.or ((anyEvidence assets.expected f.kind).and (f.own.and f.direct)))))⟩

theorem collection_iff (f : Recovery) :
    collection.expected f = .established ↔
      f.lawfullyFoundDrug = .established ∨ f.consumptionUtensil = .established ∨
      f.illicitProceeds = .established ∨ f.gains = .established ∨
      (∃ x ∈ assets.expected, f.kind x = .established) ∧
        f.own = .established ∧ f.direct = .established := by
  simp only [collection, either, FactStatus.and_eq_established_iff, anyEvidence_iff]

/-- 同一笔第三人资金如另属非法所得，仍有独立收缴依据。 -/
theorem third_party_funds (income : FactStatus) :
    collection.expected ⟨.negated, .negated, income, .negated,
      fun k => .ofBool (k == .funds), .negated, .established⟩ = income := by
  cases income <;> decide

example : collection.expected ⟨.negated, .negated, .negated, .negated,
    fun k => .ofBool (k == .equipment), .undetermined, .established⟩ = .undetermined := by decide

-- 回归核对各组条款位置，尤其避免将两款的活动表或两类主体错接。
example :
    [crops.reading.source, cultivation.reading.source, governments.reading.source,
     committees.reading.source, response.reading.source, removal.reading.source,
     medicines.reading.source, precursors.reading.source, regimes.reading.source,
     incident.reading.source, investigation.reading.source, sites.reading.source,
     targets.reading.source, inspection.reading.source, venue.reading.source,
     assets.reading.source, collection.reading.source].map
      (fun s => (s.provision.article, s.provision.paragraph)) =
    [(19,"1"), (19,"1"), (19,"2"), (19,"2"), (19,"2"), (20,"3"),
     (21,"1"), (21,"2"), (21,"1"), (23,"1"), (23,"2"), (26,"1"),
     (26,"1"), (26,"1"), (27,"1"), (28,"1"), (28,"1")] := by decide

example : regimes.reading.supporting.map (·.source.provision) =
    [precursors.reading.source.provision] := by decide

example : governmentsRefs.referent localGovernmentType = some (.organizationType localGovernmentType) ∧
    committeesRefs.referent residentCommitteeType = some (.organizationType residentCommitteeType) ∧
    committeesRefs.referent villageCommitteeType = some (.organizationType villageCommitteeType) := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.DrugControl.Precursors
