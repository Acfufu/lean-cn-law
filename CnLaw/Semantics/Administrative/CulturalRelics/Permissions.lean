import CnLaw.Semantics.Administrative.CulturalRelics.Protection

/-!
# 《中华人民共和国文物保护法》核定、交换与出入境手续
2024-11-08 第二次修订，2025-03-01 施行。第23、27、57、58、77至80条。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_65ed6618f18940419446ca4e4b23b5bf.html
展览数量另据《中华人民共和国文物保护法实施条例》第48条第2款（2017-10-07 修订版）。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_081f41d0e8f04f768377b457f4a323a4.html

按同一文物或同一批展品核对。机关、地域与先后次序按字段含义外查，证据冲突记未定。
每项只核指定环节，不判断行政行为效力或最终放行结果。
-/

namespace CnLaw.Semantics.CulturalRelics.Permissions
open CnLaw CnLaw.Organization
open Protection (Grade)

@[legal_auxiliary "对三值输入作适用域检查，未确认适用时不作实体判断"]
private def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-! ## 核定公布与保护规划 -/

/-- 同一对象的手续证据。全国重点的两种确定方式均由国务院文物行政部门实施。 -/
@[legal_model] structure Record where
  selectedForMajorValueFromLocal : FactStatus
  directlyDetermined : FactStatus
  submittedAndPublishedByStateCouncil : FactStatus
  provincialDesignation : FactStatus
  filedWithStateCouncil : FactStatus
  cityOrPrefectureDesignation : FactStatus
  countyDesignation : FactStatus
  filedWithProvince : FactStatus
  countyDepartmentRegistration : FactStatus
  filedWithOwnGovernment : FactStatus
  filedWithSuperiorDepartment : FactStatus
  publiclyAnnounced : FactStatus

@[legal_model] def designation : LegalModel (Option Grade → Record → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 23 "2"
        "国务院文物行政部门在省级和设区的市级、县级文物保护单位中，选择具有重大历史、艺术、科学价值的确定为全国重点文物保护单位，或者直接确定为全国重点文物保护单位，报国务院核定公布。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_04_004", "2025-03-01"⟩ 23 "3"
        "省级文物保护单位，由省、自治区、直辖市人民政府核定公布，并报国务院备案。", .relatedProvision, "省级核定与备案。"⟩,
       ⟨.inEdition ⟨"cn_04_004", "2025-03-01"⟩ 23 "4"
        "设区的市级和县级文物保护单位，分别由设区的市、自治州人民政府和县级人民政府核定公布，并报省、自治区、直辖市人民政府备案。", .relatedProvision, "设区的市、自治州和县级政府分别核定。"⟩,
       ⟨.inEdition ⟨"cn_04_004", "2025-03-01"⟩ 23 "5"
        "未定级不可移动文物，由县级人民政府文物行政部门登记，报本级人民政府和上一级人民政府文物行政部门备案，并向社会公布。", .relatedProvision, "未定级登记与两处备案。"⟩]
     conclusion := "按拟核对的类别选取手续。直接确定无需另证从地方单位中遴选，但仍须报国务院核定公布。"
     scopeNote := "只核第2至5款。未定级与不知类别分开。"
     externalFacts := ["重大价值、核定公布、登记与实际备案对象。"] },
   fun grade r => match grade with
   | some .national => (r.selectedForMajorValueFromLocal.or r.directlyDetermined).and
       r.submittedAndPublishedByStateCouncil
   | some .provincial => r.provincialDesignation.and r.filedWithStateCouncil
   | some .city => r.cityOrPrefectureDesignation.and r.filedWithProvince
   | some .county => r.countyDesignation.and r.filedWithProvince
   | some .ungraded => FactStatus.all [r.countyDepartmentRegistration, r.filedWithOwnGovernment,
       r.filedWithSuperiorDepartment, r.publiclyAnnounced]
   | none => .undetermined⟩

theorem national_routes (r : Record) :
    designation.expected (some .national) r = .established ↔
      (r.selectedForMajorValueFromLocal = .established ∨ r.directlyDetermined = .established) ∧
      r.submittedAndPublishedByStateCouncil = .established := by
  simp only [designation, FactStatus.and_eq_established_iff]
  cases r.selectedForMajorValueFromLocal <;> cases r.directlyDetermined <;> simp [FactStatus.or]

theorem local_filings (r : Record) :
    designation.expected (some .provincial) r = r.provincialDesignation.and r.filedWithStateCouncil ∧
    designation.expected (some .city) r = r.cityOrPrefectureDesignation.and r.filedWithProvince ∧
    designation.expected (some .county) r = r.countyDesignation.and r.filedWithProvince := by
  exact ⟨rfl, rfl, rfl⟩

theorem registration_distinction (r : Record) :
    designation.expected none r = .undetermined ∧
    (designation.expected (some .ungraded) r = .established ↔
      r.countyDepartmentRegistration = .established ∧ r.filedWithOwnGovernment = .established ∧
      r.filedWithSuperiorDepartment = .established ∧ r.publiclyAnnounced = .established) := by
  simp [designation, FactStatus.all, FactStatus.and_eq_established_iff]

/-- 对已由法定部门组织编制的规划，分别核批准后公布实施、备案。 -/
@[legal_model] def plan :
    LegalModel (Option Grade → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 27 "2"
        "县级以上地方人民政府文物行政部门根据文物保护需要，组织编制本行政区域内不可移动文物的保护规划，经本级人民政府批准后公布实施，并报上一级人民政府文物行政部门备案；全国重点文物保护单位的保护规划由省、自治区、直辖市人民政府批准后公布实施，并报国务院文物行政部门备案。"
     methods := [.literal]
     conclusion := "全国重点适用专句，查省级政府批准和国务院文物行政部门备案。其余以编制部门所属政府为基准。"
     scopeNote := "不以文物核定机关替代规划批准机关。"
     externalFacts := ["编制主体及批准在公布实施之前、备案去向。"] },
   fun grade ownBefore superiorFiling provinceBefore centralFiling => match grade with
   | none => .undetermined
   | some .national => provinceBefore.and centralFiling
   | some _ => ownBefore.and superiorFiling⟩

theorem planning_authority (g : Option Grade) (a b c d : FactStatus) :
    plan.expected g a b c d = .established ↔
      (g = some .national ∧ c = .established ∧ d = .established) ∨
      (g ≠ none ∧ g ≠ some .national ∧ a = .established ∧ b = .established) := by
  cases g with
  | none => simp [plan]
  | some x => cases x <;> simp [plan, FactStatus.and_eq_established_iff]

/-- 即使同级批准和上级备案齐全，也不能据此补足全国重点所缺的省级批准。 -/
theorem planning_limits (a b c d : FactStatus) :
    plan.expected none a b c d = .undetermined ∧
    plan.expected (some .national) a b .negated d = .negated := by
  exact ⟨rfl, by cases d <;> rfl⟩

/-! ## 馆藏交换 -/

/-- 分别核实一方的国有文物收藏单位身份、依法建档、依法建立管理制度。 -/
@[legal_model] structure Party where
  stateCollection : FactStatus
  archive : FactStatus
  management : FactStatus

/-- 仅判断第58条是否对该单位产生限制。限制不成立也不等于获准。 -/
@[legal_model] def restriction : LegalModel (Party → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 58 "1"
        "未依照本法规定建立馆藏文物档案、管理制度的国有文物收藏单位，不得依照本法第五十五条至第五十七条的规定借用、交换其馆藏文物。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_004", "2025-03-01"⟩ 57 "1"
        "已经依照本法规定建立馆藏文物档案、管理制度的国有文物收藏单位之间可以交换馆藏文物；交换馆藏文物的，应当经省、自治区、直辖市人民政府文物行政部门批准，并报国务院文物行政部门备案。", .relatedProvision, "正面资格同时要求档案与管理制度。"⟩]
     conclusion := "以两项齐备为标准，缺少任一项即触发限制。"
     scopeNote := "仅核国有文物收藏单位依第55至57条借用、交换其馆藏文物的限制。" },
   fun p => withinScope p.stateCollection (p.archive.and p.management).not⟩

theorem restriction_trigger (p : Party) :
    restriction.expected p = .established ↔ p.stateCollection = .established ∧
      (p.archive = .negated ∨ p.management = .negated) := by
  obtain ⟨s,a,m⟩ := p
  cases s <;> cases a <;> cases m <;> decide

@[legal_model] def exchange : LegalModel (Party → Party → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 57 "1"
        "已经依照本法规定建立馆藏文物档案、管理制度的国有文物收藏单位之间可以交换馆藏文物；交换馆藏文物的，应当经省、自治区、直辖市人民政府文物行政部门批准，并报国务院文物行政部门备案。"
     methods := [.literal, .systematic]
     supporting := [⟨restriction.reading.source, .relatedProvision, "双方都要核查限制。"⟩]
     conclusion := "双方都需具备资格，省级文物行政部门批准与国务院文物行政部门备案缺一不可。"
     scopeNote := "只核国有文物收藏单位之间的馆藏交换。"
     externalFacts := ["双方身份与制度落实、批准和备案。"] },
   fun a b approval filing => withinScope (a.stateCollection.and b.stateCollection)
     (FactStatus.all [(restriction.expected a).not, (restriction.expected b).not, approval, filing])⟩

theorem exchange_requirements (a b : Party) (p f : FactStatus) :
    exchange.expected a b p f = .established ↔
      a.stateCollection = .established ∧ b.stateCollection = .established ∧
      a.archive = .established ∧ a.management = .established ∧
      b.archive = .established ∧ b.management = .established ∧
      p = .established ∧ f = .established := by
  have hn (x : FactStatus) : x.not.not = x := by cases x <;> rfl
  simp only [exchange, withinScope, FactStatus.and_eq_established_iff]
  split
  · rename_i h
    simp [restriction, withinScope, h.1, h.2, FactStatus.all, hn,
      FactStatus.and_eq_established_iff, and_assoc]
  · rename_i h
    grind

theorem exchange_scope (a b : Party) (p f : FactStatus)
    (h : a.stateCollection ≠ .established ∨ b.stateCollection ≠ .established) :
    exchange.expected a b p f = .undetermined := by
  have hn : ¬ (a.stateCollection = .established ∧ b.stateCollection = .established) := by
    grind
  simp [exchange, withinScope, FactStatus.and_eq_established_iff, hn]

example : exchange.expected ⟨.established,.established,.negated⟩
    ⟨.established,.established,.established⟩ .established .established = .negated := by decide

/-! ## 出境禁令与一般手续 -/

@[legal_model, legal_non_action] inductive Restricted where
  | stateOwned -- 国有
  | privatePrecious -- 非国有中的珍贵文物
  | otherListed -- 国家另禁
  deriving DecidableEq

@[legal_model] def categories : LegalModel (List Restricted) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 77 "1"
        "国有文物、非国有文物中的珍贵文物和国家禁止出境的其他文物，不得出境"
     methods := [.literal]
     conclusion := "任一类足以进入禁令审查。"
     scopeNote := "具体范围依公布规定核定。" }, [.stateOwned, .privatePrecious, .otherListed]⟩

@[legal_model] def categoryTerms : LegalModel.EnumerationMapping categories where
  entries := [("国有文物", [.stateOwned]), ("非国有文物中的珍贵文物", [.privatePrecious]),
    ("国家禁止出境的其他文物", [.otherListed])]

/-- 对同一文物，归类函数逐项提供证据。依法出展须另核全部条件。 -/
@[legal_model] def embargo :
    LegalModel ((Restricted → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 77 "1"
        "国有文物、非国有文物中的珍贵文物和国家禁止出境的其他文物，不得出境；依照本法规定出境展览，或者因特殊需要经国务院批准出境的除外。"
     supporting := [⟨.inEdition ⟨"cn_04_004", "2025-03-01"⟩ 77 "2"
        "国家禁止出境的文物的具体范围，由国务院文物行政部门规定并公布。", .relatedProvision, "具体范围按公布规定外查。"⟩]
     methods := [.literal]
     conclusion := "命中禁令范围后，依法出展或特殊需要且国务院批准均可排除本款禁令。"
     scopeNote := "禁令不成立不代替审核和海关手续。"
     externalFacts := ["同一文物的相容分类、依法出展、特殊需要与国务院相应批准。"] },
   fun member lawfulShow special council =>
     let covered := (FactStatus.all (categories.expected.map fun k => (member k).not)).not
     if member .stateOwned = .established ∧ member .privatePrecious = .established then
       .undetermined
     else covered.and (lawfulShow.or (special.and council)).not⟩

theorem embargo_conditions (m : Restricted → FactStatus) (e s c : FactStatus) :
    embargo.expected m e s c = .established ↔
      ¬ (m .stateOwned = .established ∧ m .privatePrecious = .established) ∧
      (m .stateOwned = .established ∨ m .privatePrecious = .established ∨
       m .otherListed = .established) ∧ e = .negated ∧ (s = .negated ∨ c = .negated) := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  have ha (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  have hp (x : FactStatus) : x.not = .negated ↔ x = .established := by cases x <;> decide
  simp only [embargo]
  split
  · rename_i h
    simp [h]
  · rename_i h
    simp only [h, not_false_eq_true, true_and]
    simp [categories, FactStatus.all, FactStatus.and_eq_established_iff, hn, ha, hp,
      FactStatus.or_eq_negated_iff]

theorem conflicting_title (m : Restricted → FactStatus) (e s c : FactStatus)
    (hs : m .stateOwned = .established) (hp : m .privatePrecious = .established) :
    embargo.expected m e s c = .undetermined := by
  simp [embargo, hs, hp]

example : embargo.expected (fun k => FactStatus.ofBool (k == .stateOwned))
    .negated .undetermined .established = .undetermined := by decide

/-- 一般出境的审核许可与申报放行凭证。只检查运送、邮寄、携带情形。 -/
@[legal_model] def ordinaryExit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 78 "1"
        "文物出境，应当经国务院文物行政部门指定的文物进出境审核机构审核。经审核允许出境的文物，由国务院文物行政部门颁发文物出境许可证，从国务院文物行政部门指定的口岸出境。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_004", "2025-03-01"⟩ 78 "2"
        "任何单位或者个人运送、邮寄、携带文物出境，应当向海关申报；海关凭文物出境许可证放行。", .relatedProvision, "另核向海关申报和凭证放行。"⟩]
     conclusion := "指定机构审核允许后由国务院文物行政部门发证，另核指定口岸、申报和凭该证放行。"
     scopeNote := "一般出境的手续记录，不判断展览或临时进境复出境的特别规定。" },
   fun allowed issuedAfter port declaration releasedOnPermit =>
     FactStatus.all [allowed, issuedAfter, port, declaration, releasedOnPermit]⟩

theorem exit_documents (a i p d r : FactStatus) :
    ordinaryExit.expected a i p d r = .established ↔
      a = .established ∧ i = .established ∧ p = .established ∧ d = .established ∧
      r = .established := by
  simp [ordinaryExit, FactStatus.all, FactStatus.and_eq_established_iff]

/-! ## 出境展览与临时进境 -/

/-- 一级件（套）数与展品总数同口径。超过任一门槛即须报国务院。 -/
@[legal_model] def escalation : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 79 "1"
        "文物出境展览，应当报国务院文物行政部门批准；一级文物超过国务院规定数量的，应当报国务院批准。"
     supporting := [⟨.inEdition ⟨"612", "2017-10-07"⟩ 48 "2"
        "一级文物展品超过120件(套)的，或者一级文物展品超过展品总数的20%的，应当报国务院批准。",
        .companionNorm, "实施条例规定件数与占比两条独立标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "超过不含本数。正总数下占比超过五分之一等价于一级件数的五倍大于总数。"
     scopeNote := "仅选审批层级。缺数、空批或件数矛盾时不认证整批统计。"
     assumptions := ["以件或套为统一计量单位，按同一批完整清单核定。"] },
   fun first total => match first, total with
   | some n, some t =>
     if t = 0 ∨ t < n then .undetermined else FactStatus.ofBool (decide (120 < n ∨ t < 5 * n))
   | _, _ => .undetermined⟩

theorem escalation_iff (n t : Nat) :
    escalation.expected (some n) (some t) = .established ↔
      0 < t ∧ n ≤ t ∧ (n > 120 ∨ n * 100 > t * 20) := by
  simp only [escalation, FactStatus.ofBool]
  split
  · simp; omega
  · split <;> simp_all <;> omega

theorem count_edges (t : Nat) (h : 605 ≤ t) :
    escalation.expected (some 119) (some t) = .negated ∧
    escalation.expected (some 120) (some t) = .negated ∧
    escalation.expected (some 121) (some t) = .established := by
  simp [escalation, FactStatus.ofBool, show t ≠ 0 by omega, show ¬ t < 119 by omega,
    show ¬ t < 120 by omega, show ¬ t < 121 by omega, show ¬ t < 595 by omega,
    show ¬ t < 600 by omega]

theorem share_edges (n : Nat) (lo : 0 < n) (hi : n ≤ 120) :
    escalation.expected (some n) (some (5*n-1)) = .established ∧
    escalation.expected (some n) (some (5*n)) = .negated ∧
    escalation.expected (some n) (some (5*n+1)) = .negated := by
  simp only [escalation]
  simp [FactStatus.ofBool, show ¬ 120 < n by omega, show 5*n-1 < 5*n by omega,
    show 5*n-1 ≠ 0 by omega, show 5*n ≠ 0 by omega, show ¬ 5*n-1 < n by omega,
    show ¬ 5*n < n by omega, show ¬ 5*n+1 < n by omega, show ¬ 5*n+1 < 5*n by omega]

theorem invalid_counts (x : Option Nat) (n t : Nat) :
    escalation.expected none x = .undetermined ∧ escalation.expected x none = .undetermined ∧
    (escalation.expected (some n) (some t) = .undetermined ↔ t = 0 ∨ t < n) := by
  cases x <;> simp only [escalation, true_and] <;> split <;> simp_all [FactStatus.ofBool]
  all_goals split <;> simp <;> omega

/-- 第1款只选应核对的批准文件，第2款禁展条件独立于文件。 -/
@[legal_model] def showExit :
    LegalModel (Option Nat → Option Nat → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 79 "3"
        "出境展览的文物出境，由文物进出境审核机构审核、登记。海关凭国务院文物行政部门或者国务院的批准文件放行。出境展览的文物复进境，由原审核、登记的文物进出境审核机构审核查验。"
     methods := [.literal, .systematic]
     supporting := [⟨escalation.reading.source, .relatedProvision, "按数量选批准文件。"⟩,
       ⟨.inEdition ⟨"cn_04_004", "2025-03-01"⟩ 79 "2"
        "一级文物中的孤品和易损品，禁止出境展览。", .relatedProvision, "一级孤品或一级易损品分别禁展。"⟩]
     conclusion := "按层级查放行所凭批准文件，另查机构审核、登记。禁展品不能以批文替代。"
     scopeNote := "仅核出境一程，汇总数量异常时审批路径未定。"
     externalFacts := ["同批展品中是否含一级孤品或一级易损品、审核登记、海关所凭部门或国务院批准文件。"] },
   fun n t unique fragile reviewedRegistered department council =>
     let document := match escalation.expected n t with
       | .established => council
       | .negated => department
       | .undetermined => .undetermined
     if escalation.expected n t = .undetermined ∨
        (n = some 0 ∧ (unique = .established ∨ fragile = .established)) then .undetermined
     else FactStatus.all [unique.not, fragile.not, reviewedRegistered, document]⟩

theorem forbidden_exhibits (n t : Option Nat) (u f r d c : FactStatus)
    (valid : escalation.expected n t ≠ .undetermined) (positive : n ≠ some 0)
    (h : u = .established ∨ f = .established) :
    showExit.expected n t u f r d c = .negated := by
  simp only [showExit, valid, positive, false_and, or_self, ite_false]
  rcases h with h | h
  · subst u
    rfl
  · subst f
    cases u <;> rfl

theorem uncertain_manifest (n t : Option Nat) (u f r d c : FactStatus)
    (h : escalation.expected n t = .undetermined ∨
      (n = some 0 ∧ (u = .established ∨ f = .established))) :
    showExit.expected n t u f r d c = .undetermined := by
  simp [showExit, h]

theorem approval_switch (n t : Option Nat) (d c : FactStatus) :
    showExit.expected n t .negated .negated .established d c =
      match escalation.expected n t with
      | .established => c
      | .negated => d
      | .undetermined => .undetermined := by
  cases h : escalation.expected n t <;>
    simp [showExit, h, FactStatus.all, FactStatus.and_established, FactStatus.established_and,
      FactStatus.not]

/-- 清单有效且无禁展品时，审批层级只决定核对哪份批文，两条路径均须审核、登记。 -/
theorem showExit_review_and_selected_approval (n t : Option Nat) (r d c : FactStatus)
    (valid : escalation.expected n t ≠ .undetermined) :
    showExit.expected n t .negated .negated r d c =
      r.and (if escalation.expected n t = .established then c else d) := by
  cases h : escalation.expected n t <;>
    simp [showExit, h, FactStatus.all, FactStatus.and_established, FactStatus.established_and,
      FactStatus.not] at valid ⊢

-- 一级展品占 1/4，仅有国务院批文。若升级时将审核登记固定为肯定，下列两例都会误判为通过。
example : showExit.expected (some 1) (some 4) .negated .negated .negated
    .negated .established = .negated := by decide

example : showExit.expected (some 1) (some 4) .negated .negated .undetermined
    .negated .established = .undetermined := by decide

example : showExit.expected (some 1) (some 5) .negated .negated .negated
    .established .established = .negated := by decide

/-- 临时进境的文物复出境，专查原机构身份、查验结果和许可证链条。 -/
@[legal_model] def reExport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_004", "2025-03-01"⟩ 80 "2"
        "临时进境的文物复出境，必须经原审核、登记的文物进出境审核机构审核查验；经审核查验无误的，由国务院文物行政部门颁发文物出境许可证，海关凭文物出境许可证放行。"
     methods := [.literal]
     conclusion := "须由原审核登记机构审核查验且无误，再由国务院文物行政部门发证，海关凭证放行。"
     scopeNote := "限已确认临时进境的文物复出境，不核最初进境的申报和报告。" },
   fun original verified issuedAfter releasedOnPermit =>
     FactStatus.all [original, verified, issuedAfter, releasedOnPermit]⟩

theorem original_examiner (o v i r : FactStatus) :
    reExport.expected o v i r = .established ↔
      o = .established ∧ v = .established ∧ i = .established ∧ r = .established := by
  simp [reExport, FactStatus.all, FactStatus.and_eq_established_iff]

example : reExport.expected .undetermined .established .established .established =
    .undetermined := by decide

-- 新旧版条序不同，防止只改动法源定位而计算结果不变。每组首项为主引，随后为辅引。
example :
    [designation.reading, plan.reading, restriction.reading, exchange.reading,
     categories.reading, embargo.reading, ordinaryExit.reading, escalation.reading,
     showExit.reading, reExport.reading].map (fun r =>
      (r.source :: r.supporting.map (·.source)).map
        (fun s => (s.provision.article, s.provision.paragraph))) =
    [[(23,"2"), (23,"3"), (23,"4"), (23,"5")], [(27,"2")],
     [(58,"1"), (57,"1")], [(57,"1"), (58,"1")], [(77,"1")], [(77,"1"), (77,"2")],
     [(78,"1"), (78,"2")], [(79,"1"), (48,"2")], [(79,"3"), (79,"1"), (79,"2")],
     [(80,"2")]] := by rfl

end CnLaw.Semantics.CulturalRelics.Permissions
