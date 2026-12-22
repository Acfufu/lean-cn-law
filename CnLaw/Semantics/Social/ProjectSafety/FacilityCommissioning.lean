import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国安全生产法》建设项目安全设施与投用条件
2021-09-01 施行的修正文本。2026-11-06 修改决定未改下列条款。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

第32、33、34条分别核评价、设计报审和竣工验收。第35、37条核现场警示和设备，
第49条核施工单位分包。每次针对同一项目或对象，矛盾证据填未定。
只判断指定要求，否定不代表全面许可或免责。
-/

namespace CnLaw.Semantics.ProjectSafety.FacilityCommissioning
open CnLaw CnLaw.Organization

/-- 以下各类均指建设项目。后三类按用途划分。 -/
@[legal_model, legal_non_action] inductive ProjectKind where
  | mine -- 矿山
  | smelting -- 金属冶炼
  | production -- 生产危险物品
  | storage -- 储存危险物品
  | handling -- 装卸危险物品
  deriving DecidableEq

@[legal_model] def evaluationKinds :
    LegalModel (List ProjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 32 "1"
        "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目"
     methods := [.literal]
     conclusion := "矿山和金属冶炼各自成类。后三类均指以危险物品为对象的建设项目，允许兼项。"
     scopeNote := "只列本款所指范围，不判断个案归类。"
     externalFacts := ["具体对象与原文各类别的对应关系。"] },
   [.mine, .smelting, .production, .storage, .handling]⟩

@[legal_model] def evaluationKindsMapping : LegalModel.EnumerationMapping evaluationKinds :=
  { entries := [("矿山", [.mine]),
                ("金属冶炼", [.smelting]),
                ("生产", [.production]),
                ("储存", [.storage]),
                ("装卸", [.handling])] }

/-- 对可兼属多类的项目逐项查证，一项成立即足够。 -/
@[legal_model] def covered (ks : List ProjectKind) (f : ProjectKind → FactStatus) :=
  (ks.map f).foldr FactStatus.or .negated

@[legal_model] def evaluation :
    LegalModel ((ProjectKind → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 32 "1"
        "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目，应当按照国家有关规定进行安全评价。"
     methods := [.literal]
     conclusion := "任一项目类别成立就应按国家有关规定进行安全评价。"
     scopeNote := "只判评价义务，不推定已评价。"
     externalFacts := ["各类建设项目归属。"] },
   covered evaluationKinds.expected⟩

@[legal_auxiliary "三值析取的肯定条件，用于分解多项事实。"]
private theorem eitherYes (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 未查清的类别不会抵消已核定的类别。只有全部排除才否定触发。 -/
theorem project_evaluation_scope (f : ProjectKind → FactStatus) :
    (evaluation.expected f = .established ↔
      f .mine = .established ∨ f .smelting = .established ∨
      f .production = .established ∨ f .storage = .established ∨ f .handling = .established) ∧
    (evaluation.expected f = .negated ↔
      f .mine = .negated ∧ f .smelting = .negated ∧
      f .production = .negated ∧ f .storage = .negated ∧ f .handling = .negated) := by
  simp [evaluation, covered, evaluationKinds, eitherYes, FactStatus.or_eq_negated_iff]

@[legal_model] def reviewKinds :
    LegalModel (List ProjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 33 "2"
        "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目"
     methods := [.literal]
     conclusion := "矿山和金属冶炼各自成类。后三类均指以危险物品为对象的建设项目，允许兼项。"
     scopeNote := "只列本款所指范围，不判断个案归类。"
     externalFacts := ["具体对象与原文各类别的对应关系。"] },
   [.mine, .smelting, .production, .storage, .handling]⟩

@[legal_model] def reviewKindsMapping : LegalModel.EnumerationMapping reviewKinds :=
  { entries := [("矿山", [.mine]),
                ("金属冶炼", [.smelting]),
                ("生产", [.production]),
                ("储存", [.storage]),
                ("装卸", [.handling])] }

@[legal_model] def designReview :
    LegalModel ((ProjectKind → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 33 "2"
        "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目的安全设施设计应当按照国家有关规定报经有关部门审查"
     methods := [.literal]
     conclusion := "项目类别触发设计报审。另核应报而未按规定报经有关部门审查。"
     scopeNote := "不从已报审推定批准，也不判审查结果责任。"
     externalFacts := ["项目类别、是否已按规定报审。"] },
   fun f submitted =>
     let duty := covered reviewKinds.expected f
     (duty, duty.and submitted.not)⟩

theorem facility_review_pending (f : ProjectKind → FactStatus) (s : FactStatus) :
    (designReview.expected f s).1 = evaluation.expected f ∧
    ((designReview.expected f s).2 = .established ↔
      evaluation.expected f = .established ∧ s = .negated) ∧
    ((designReview.expected f s).2 = .negated ↔
      evaluation.expected f = .negated ∨ s = .established) := by
  change _ ∧ ((evaluation.expected f).and s.not = _ ↔ _) ∧
    ((evaluation.expected f).and s.not = _ ↔ _)
  refine ⟨rfl, ?_⟩
  cases evaluation.expected f <;> cases s <;> decide

@[legal_model] def acceptanceKinds :
    LegalModel (List ProjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 34 "2"
        "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目"
     methods := [.literal]
     conclusion := "矿山和金属冶炼各自成类。后三类均指以危险物品为对象的建设项目，允许兼项。"
     scopeNote := "只列本款所指范围，不判断个案归类。"
     externalFacts := ["具体对象与原文各类别的对应关系。"] },
   [.mine, .smelting, .production, .storage, .handling]⟩

@[legal_model] def acceptanceKindsMapping : LegalModel.EnumerationMapping acceptanceKinds :=
  { entries := [("矿山", [.mine]),
                ("金属冶炼", [.smelting]),
                ("生产", [.production]),
                ("储存", [.storage]),
                ("装卸", [.handling])] }

@[legal_model] def commissioning :
    LegalModel ((ProjectKind → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 34 "2"
        "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目竣工投入生产或者使用前，应当由建设单位负责组织对安全设施进行验收；验收合格后，方可投入生产和使用。"
     methods := [.literal]
     conclusion := "对拟投入生产或使用的竣工项目，建设单位负责组织验收。另查在该投用时点是否欠缺事先验收合格这一必要条件。"
     scopeNote := "以拟投用时点为准，不从合格反推实际组织者或其他许可。"
     externalFacts := ["项目类别、建设单位身份、竣工、投用前安全设施是否已验收合格。"] },
   fun f owner completed priorPass =>
     if owner = .established then
       let duty := (covered acceptanceKinds.expected f).and completed
       (duty, duty.and priorPass.not)
     else (.undetermined, .undetermined)⟩

theorem facility_commissioning_conditions (f : ProjectKind → FactStatus) (o c p : FactStatus) :
    ((commissioning.expected f o c p).1 = .established ↔
      o = .established ∧ evaluation.expected f = .established ∧ c = .established) ∧
    ((commissioning.expected f o c p).1 = .negated ↔
      o = .established ∧ (evaluation.expected f = .negated ∨ c = .negated)) ∧
    ((commissioning.expected f o c p).2 = .established ↔
      o = .established ∧ evaluation.expected f = .established ∧ c = .established ∧ p = .negated) ∧
    ((commissioning.expected f o c p).2 = .negated ↔
      o = .established ∧ (evaluation.expected f = .negated ∨ c = .negated ∨ p = .established)) := by
  have he : covered acceptanceKinds.expected f = evaluation.expected f := rfl
  simp only [commissioning, he]
  cases o <;> cases evaluation.expected f <;> cases c <;> cases p <;> decide

/-- 在适用项目上，未先合格、证据不足和已先合格分别产生三种结果。 -/
theorem facility_prior_acceptance (f : ProjectKind → FactStatus)
    (h : evaluation.expected f = .established) (p : FactStatus) :
    commissioning.expected f .established .established p = (.established, p.not) := by
  change ((evaluation.expected f).and .established,
    ((evaluation.expected f).and .established).and p.not) = _
  rw [h]
  cases p <;> rfl

/-- 同一有较大危险因素的场所及与之有关的对象。 -/
@[legal_model, legal_non_action] inductive WarningPoint where
  | site -- 生产经营场所
  | facility -- 有关设施
  | equipment -- 有关设备
  deriving DecidableEq

@[legal_model] def warningPoints :
    LegalModel (List WarningPoint) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 35 "1"
        "有较大危险因素的生产经营场所和有关设施、设备"
     methods := [.literal]
     conclusion := "场所和相关设施、设备分别核对，某处的标志不能替代另一处。"
     scopeNote := "只列本款所指范围，不判断个案归类。"
     externalFacts := ["具体对象与原文各类别的对应关系。"] },
   [.site, .facility, .equipment]⟩

@[legal_model] def warningPointsMapping : LegalModel.EnumerationMapping warningPoints :=
  { entries := [("生产经营场所", [.site]),
                ("设施", [.facility]),
                ("设备", [.equipment])] }

@[legal_model] def warningMissing :
    LegalModel (FactStatus → FactStatus → (WarningPoint → FactStatus) → WarningPoint → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 35 "1"
        "生产经营单位应当在有较大危险因素的生产经营场所和有关设施、设备上，设置明显的安全警示标志。"
     methods := [.literal]
     conclusion := "对所查场所或有关设施、设备，有较大危险因素且该处未设明显警示标志才命中缺项。"
     scopeNote := "每次选择实际存在且关系已核的点位，明显程度由外部认定。"
     externalFacts := ["生产经营单位身份、场所危险因素、各所查点位是否设明显安全警示标志。"] },
   fun operator hazard marked point =>
     if operator = .established ∧ point ∈ warningPoints.expected then
       hazard.and (marked point).not
     else .undetermined⟩

theorem facility_warning_local (u h : FactStatus) (m : WarningPoint → FactStatus)
    (x : WarningPoint) :
    (warningMissing.expected u h m x = .established ↔
      u = .established ∧ h = .established ∧ m x = .negated) ∧
    (warningMissing.expected u h m x = .negated ↔
      u = .established ∧ (h = .negated ∨ m x = .established)) := by
  have hx : x ∈ warningPoints.expected := by cases x <;> decide
  simp only [warningMissing, hx, and_true]
  cases u <;> cases h <;> cases m x <;> decide

example : warningMissing.expected .established .established
    (fun x => if x = .site then .established else .negated) .equipment = .established := by decide

/-- 后两类另核人身安全和危险程度。 -/
@[legal_model, legal_non_action] inductive Device where
  | vessel -- 危险物品容器
  | transport -- 危险物品运输工具
  | offshore -- 海洋石油开采特种设备
  | underground -- 矿山井下特种设备
  deriving DecidableEq

@[legal_model] def devices :
    LegalModel (List Device) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 37 "1"
        "生产经营单位使用的危险物品的容器、运输工具，以及涉及人身安全、危险性较大的海洋石油开采特种设备和矿山井下特种设备"
     methods := [.literal]
     conclusion := "危险物品限定容器和运输工具。两种特种设备共用紧邻的两项危险限定。"
     scopeNote := "只列本款所指范围，不判断个案归类。"
     externalFacts := ["具体对象与原文各类别的对应关系。"] },
   [.vessel, .transport, .offshore, .underground]⟩

@[legal_model] def devicesMapping : LegalModel.EnumerationMapping devices :=
  { entries := [("容器", [.vessel]),
                ("运输工具", [.transport]),
                ("海洋石油开采特种设备", [.offshore]),
                ("矿山井下特种设备", [.underground])] }

@[legal_model] def deviceScope :
    LegalModel (Device → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 37 "1"
        "生产经营单位使用的危险物品的容器、运输工具，以及涉及人身安全、危险性较大的海洋石油开采特种设备和矿山井下特种设备"
     methods := [.literal]
     conclusion := "容器与运输工具按危险物品用途归类。两类特种设备还须涉及人身安全且危险性较大。"
     scopeNote := "核对已归类的单件设备，不类推至其他设备。"
     externalFacts := ["设备类别、是否涉及人身安全、危险性是否较大。"] },
   fun d personal high =>
     if d ∈ devices.expected then
       match d with
       | .vessel | .transport => .established
       | .offshore | .underground => personal.and high
     else .undetermined⟩

theorem facility_device_scope (p h : FactStatus) :
    deviceScope.expected .vessel p h = .established ∧
    deviceScope.expected .transport p h = .established ∧
    deviceScope.expected .offshore p h = deviceScope.expected .underground p h ∧
    (deviceScope.expected .underground p h = .established ↔
      p = .established ∧ h = .established) ∧
    (deviceScope.expected .underground p h = .negated ↔
      p = .negated ∨ h = .negated) := by
  cases p <;> cases h <;> decide

@[legal_model, legal_non_action] inductive SafetyProof where
  | certificate -- 安全使用证
  | mark -- 安全标志
  deriving DecidableEq

@[legal_model] def proofs :
    LegalModel (List SafetyProof) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 37 "1"
        "取得安全使用证或者安全标志"
     methods := [.literal]
     conclusion := "证或标志任选其一即可满足凭证要求。"
     scopeNote := "只列本款所指范围，不判断个案归类。"
     externalFacts := ["具体对象与原文各类别的对应关系。"] },
   [.certificate, .mark]⟩

@[legal_model] def proofsMapping : LegalModel.EnumerationMapping proofs :=
  { entries := [("安全使用证", [.certificate]),
                ("安全标志", [.mark])] }

@[legal_model] def deviceReady :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      (SafetyProof → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 37 "1"
        "生产经营单位使用的危险物品的容器、运输工具，以及涉及人身安全、危险性较大的海洋石油开采特种设备和矿山井下特种设备，必须按照国家有关规定，由专业生产单位生产，并经具有专业资质的检测、检验机构检测、检验合格，取得安全使用证或者安全标志，方可投入使用。"
     methods := [.literal]
     conclusion := "专业生产、机构有专业资质、检测检验合格均必需。证和标志至少取得一种。"
     scopeNote := "单独核对投用前必要条件。适用范围另查，不输出投用许可。"
     externalFacts := ["生产经营单位身份、专业生产、机构资质、检测检验结果及投用前取得的凭证，均按国家有关规定核实。"] },
   fun operator made qualified passed has =>
     if operator = .established then
       (made.and (qualified.and passed)).and ((proofs.expected.map has).foldr FactStatus.or .negated)
     else .undetermined⟩

@[legal_auxiliary "三值合取的否定条件，分解多个必要事实。"]
private theorem bothNo (x y : FactStatus) :
    x.and y = .negated ↔ x = .negated ∨ y = .negated := by
  cases x <;> cases y <;> decide

theorem facility_device_prerequisites (u m q r : FactStatus) (h : SafetyProof → FactStatus) :
    (deviceReady.expected u m q r h = .established ↔
      u = .established ∧ (m = .established ∧ q = .established ∧ r = .established) ∧
        (h .certificate = .established ∨ h .mark = .established)) ∧
    (deviceReady.expected u m q r h = .negated ↔
      u = .established ∧ ((m = .negated ∨ q = .negated ∨ r = .negated) ∨
        (h .certificate = .negated ∧ h .mark = .negated))) := by
  cases u <;> simp [deviceReady, proofs, FactStatus.and_eq_established_iff,
    bothNo, eitherYes, FactStatus.or_eq_negated_iff]

@[legal_model] def deviceShortfall :
    LegalModel (Device → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → (SafetyProof → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 37 "1"
        "生产经营单位使用的危险物品的容器、运输工具，以及涉及人身安全、危险性较大的海洋石油开采特种设备和矿山井下特种设备，必须按照国家有关规定，由专业生产单位生产，并经具有专业资质的检测、检验机构检测、检验合格，取得安全使用证或者安全标志，方可投入使用。"
     methods := [.literal]
     conclusion := "同时核对设备适用范围和投用前缺项。即使已有凭证，其他必要条件也不可省略。"
     scopeNote := "只查本句缺项，不认定已发生违法投用。"
     externalFacts := ["同一设备的类别、危险属性、使用单位及投用前各项条件。"] },
   fun d p h u m q r evidence =>
     if u = .established then
       (deviceScope.expected d p h).and (deviceReady.expected u m q r evidence).not
     else .undetermined⟩

theorem facility_device_shortfall (d : Device) (p h u m q r : FactStatus)
    (e : SafetyProof → FactStatus) :
    (deviceShortfall.expected d p h u m q r e = .established ↔
      u = .established ∧ deviceScope.expected d p h = .established ∧
        deviceReady.expected u m q r e = .negated) ∧
    (deviceShortfall.expected d p h u m q r e = .negated ↔
      u = .established ∧ (deviceScope.expected d p h = .negated ∨
        deviceReady.expected u m q r e = .established)) := by
  simp only [deviceShortfall]
  cases deviceReady.expected u m q r e <;> cases u <;> cases deviceScope.expected d p h <;> decide

example : deviceReady.expected .established .established .undetermined .established
    (fun _ => .established) = .undetermined := by decide

@[legal_model] def contractKinds :
    LegalModel (List ProjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 49 "3"
        "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目"
     methods := [.literal]
     conclusion := "矿山和金属冶炼各自成类。后三类均指以危险物品为对象的建设项目，允许兼项。"
     scopeNote := "只列本款所指范围，不判断个案归类。"
     externalFacts := ["具体对象与原文各类别的对应关系。"] },
   [.mine, .smelting, .production, .storage, .handling]⟩

@[legal_model] def contractKindsMapping : LegalModel.EnumerationMapping contractKinds :=
  { entries := [("矿山", [.mine]),
                ("金属冶炼", [.smelting]),
                ("生产", [.production]),
                ("储存", [.storage]),
                ("装卸", [.handling])] }

@[legal_model] def unqualifiedSubcontract :
    LegalModel ((ProjectKind → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 49 "3"
        "不得将工程分包给不具备相应资质条件的单位。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_06_016", "2021-09-01"⟩ 49 "3"
       "矿山、金属冶炼建设项目和用于生产、储存、装卸危险物品的建设项目的施工单位应当加强对施工项目的安全管理", .relatedProvision, "同款前段限定项目与施工单位。"⟩]
     conclusion := "施工单位将工程分包给不具备相应资质条件的单位，命中本款末句禁止。"
     scopeNote := "只核向单位分包这一路径，不判断转包、施工资质非法转让或合同效力。"
     externalFacts := ["项目类别、施工单位身份、向单位分包工程的事实、该单位相应资质条件。"] },
   fun f contractor subcontract qualified =>
     if contractor = .established then
       ((covered contractKinds.expected f).and subcontract).and qualified.not
     else .undetermined⟩

theorem facility_subcontract_bar (f : ProjectKind → FactStatus) (c s q : FactStatus) :
    (unqualifiedSubcontract.expected f c s q = .established ↔
      c = .established ∧ (evaluation.expected f = .established ∧ s = .established) ∧
        q = .negated) ∧
    (unqualifiedSubcontract.expected f c s q = .negated ↔
      c = .established ∧ ((evaluation.expected f = .negated ∨ s = .negated) ∨
        q = .established)) := by
  have he : covered contractKinds.expected f = evaluation.expected f := rfl
  cases c <;> cases q <;> simp [unqualifiedSubcontract, he, FactStatus.and_eq_established_iff,
    bothNo, FactStatus.not]

theorem facility_subcontract_unknown (f : ProjectKind → FactStatus)
    (h : evaluation.expected f = .established) :
    unqualifiedSubcontract.expected f .established .established .undetermined = .undetermined := by
  change ((evaluation.expected f).and .established).and FactStatus.undetermined.not = _
  rw [h]
  rfl

-- 仅知装卸危险物品用途，设计已报审仍不能替代投用前验收合格。
example :
    let f : ProjectKind → FactStatus := fun k => if k = .handling then .established else .undetermined
    evaluation.expected f = .established ∧
    designReview.expected f .established = (.established, .negated) ∧
    commissioning.expected f .established .established .negated = (.established, .established) ∧
    unqualifiedSubcontract.expected f .established .established .negated = .established := by decide

-- 按条款顺序核对各模型的主引和全部辅引。
example :
    ([evaluationKinds.reading,
      evaluation.reading,
      reviewKinds.reading,
      designReview.reading,
      acceptanceKinds.reading,
      commissioning.reading,
      warningPoints.reading,
      warningMissing.reading,
      devices.reading,
      deviceScope.reading,
      proofs.reading,
      deviceReady.reading,
      deviceShortfall.reading,
      contractKinds.reading,
      unqualifiedSubcontract.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph))))) =
      [((32, "1"), []),
       ((32, "1"), []),
       ((33, "2"), []),
       ((33, "2"), []),
       ((34, "2"), []),
       ((34, "2"), []),
       ((35, "1"), []),
       ((35, "1"), []),
       ((37, "1"), []),
       ((37, "1"), []),
       ((37, "1"), []),
       ((37, "1"), []),
       ((37, "1"), []),
       ((49, "3"), []),
       ((49, "3"), [(49, "3")])] := by rfl

end CnLaw.Semantics.ProjectSafety.FacilityCommissioning
