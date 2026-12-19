import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国学位法》授予资格的取得、监督与退出
2024-04-26 通过，2025-01-01 施行。第12至16、34、35条。
https://qspfw.moe.gov.cn/html/sublaws/20240428/21723.html

依次查申请条件、分级审批、期间、自主增设和退出。限普通制度下同一申请或
同一评估对象。相互冲突的证据在对应事实填未定，不以机构资格推论个人学位。
-/

namespace CnLaw.Semantics.Administrative.Degree.Authorization
open CnLaw CnLaw.Organization

/-- 第12条的申请主体。身份未明或超出两类用 none。 -/
@[legal_model, legal_non_action] inductive Institution where
  | university
  | research
  deriving DecidableEq, Repr

@[legal_model] def applicants : LegalModel (List Institution) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 12 "1"
        "高等学校、科学研究机构申请学位授予资格，应当具备下列条件："
     methods := [.literal]
     conclusion := "两类机构都要核对共同条件。"
     scopeNote := "申请的学位层次另依第13条。" },
   [.university, .research]⟩

@[legal_model] def applicantTerms : LegalModel.EnumerationMapping applicants where
  entries := [("高等学校", [.university]), ("科学研究机构", [.research])]

/-- 每项均按所申请的资格核定。资源含其他相适应的教学科研资源。 -/
@[legal_model] structure Conditions where
  orientation : FactStatus
  educationMission : FactStatus
  nationalAndLocalNeeds : FactStatus
  higherEducationPlan : FactStatus
  staff : FactStatus
  facilities : FactStatus
  remainingResources : FactStatus
  institutionalStandard : FactStatus
  otherLegalConditions : FactStatus

@[legal_model] def prerequisites : LegalModel (Conditions → FactStatus) :=
  ⟨{ source := applicants.reading.source
     supporting := [⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 12 "1.1"
        "（一）坚持社会主义办学方向，落实立德树人根本任务；", .relatedProvision, "办学方向和任务。"⟩,
       ⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 12 "1.2"
        "（二）符合国家和地方经济社会发展需要、高等教育发展规划；", .relatedProvision, "需求和规划。"⟩,
       ⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 12 "1.3"
        "（三）具有与所申请学位授予资格相适应的师资队伍、设施设备等教学科研资源及办学水平；", .relatedProvision, "资源和水平。"⟩,
       ⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 12 "1.4"
        "（四）法律、行政法规规定的其他条件。", .relatedProvision, "其他法定条件。"⟩,
       ⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 12 "2"
        "国务院学位委员会、省级学位委员会可以根据前款规定，对申请相应学位授予资格的条件作出具体规定。", .relatedProvision, "核对适用的具体规定。"⟩]
     methods := [.literal]
     conclusion := "逐项合取，师资与设施不穷尽教学科研资源。"
     scopeNote := "只查共同条件，不直接批准。"
     externalFacts := ["适用的具体标准逐项核定。确认没有附加要求时相应项满足，未查清时未定。"] },
   fun c => c.orientation.and (c.educationMission.and (c.nationalAndLocalNeeds.and
     (c.higherEducationPlan.and (c.staff.and (c.facilities.and (c.remainingResources.and
       (c.institutionalStandard.and c.otherLegalConditions)))))))⟩

theorem degree_prerequisites_iff (c : Conditions) :
    prerequisites.expected c = .established ↔
      c.orientation = .established ∧ c.educationMission = .established ∧
      c.nationalAndLocalNeeds = .established ∧ c.higherEducationPlan = .established ∧
      c.staff = .established ∧ c.facilities = .established ∧
      c.remainingResources = .established ∧ c.institutionalStandard = .established ∧
      c.otherLegalConditions = .established := by
  simp only [prerequisites, FactStatus.and_eq_established_iff]

/-- 依次给出学士、硕博的申请依据。joint 为真时两种教育都要求；
为假时仅对科研机构试算按培养层次要求研究生教育的读法。 -/
@[legal_model] def application :
    LegalModel (Bool → Option Institution → Conditions → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 13 "1"
        "依法实施本科教育且具备本法第十二条规定条件的高等学校，可以申请学士学位授予资格。依法实施本科教育、研究生教育且具备本法第十二条规定条件的高等学校、科学研究机构，可以申请硕士、博士学位授予资格。"
     methods := [.literal, .systematic]
     supporting := [⟨prerequisites.reading.source, .relatedProvision, "共同条件。"⟩]
     conclusion := "学士限高校。硕博并列两类主体，比较教育条件一并适用与科研机构按培养层次适用。"
     scopeNote := "科研机构的学士申请在本句主体外。两种试算不裁定解释效力。"
     externalFacts := ["主体身份、依法实施本科教育及研究生教育的事实。"] },
   fun joint who c undergraduate graduate =>
     let base := prerequisites.expected c
     match who with
     | none => (.undetermined, .undetermined)
     | some .university => (base.and undergraduate, base.and (undergraduate.and graduate))
     | some .research => (.undetermined, base.and (if joint then undergraduate.and graduate else graduate))⟩

theorem degree_university_routes (j : Bool) (c : Conditions) (u g : FactStatus) :
    ((application.expected j (some .university) c u g).1 = .established ↔
      prerequisites.expected c = .established ∧ u = .established) ∧
    ((application.expected j (some .university) c u g).2 = .established ↔
      prerequisites.expected c = .established ∧ u = .established ∧ g = .established) := by
  simp [application, FactStatus.and_eq_established_iff]

theorem degree_unclassified_applicant (j : Bool) (c : Conditions) (u g : FactStatus) :
    application.expected j none c u g = (.undetermined, .undetermined) ∧
    (application.expected j (some .research) c u g).1 = .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 两种读法都保留共同条件。只要求研究生教育的读法为待核假设。 -/
theorem degree_research_routes_exact (c : Conditions) (u g : FactStatus) :
    (application.expected true (some .research) c u g).2 =
      (prerequisites.expected c).and (u.and g) ∧
    (application.expected false (some .research) c u g).2 =
      (prerequisites.expected c).and g :=
  ⟨rfl, rfl⟩

-- 仅师资不足。省略共同条件会使两种读法都误判为肯定。
example :
    let c : Conditions := ⟨.established, .established, .established, .established,
      .negated, .established, .established, .established, .established⟩
    (application.expected true (some .research) c .established .established).2 = .negated ∧
    (application.expected false (some .research) c .established .established).2 = .negated :=
  ⟨rfl, rfl⟩

/-- 只办研究生教育的科研机构。共同条件均满足时，两种读法改变申请判断。 -/
theorem degree_research_readings (c : Conditions) (h : prerequisites.expected c = .established) :
    (application.expected true (some .research) c .negated .established).2 = .negated ∧
    (application.expected false (some .research) c .negated .established).2 = .established := by
  simp only [application, h]
  exact ⟨rfl, rfl⟩

example : ∃ c, prerequisites.expected c = .established :=
  ⟨⟨.established, .established, .established, .established, .established,
    .established, .established, .established, .established⟩, rfl⟩

/-- 就同一资格核对每条路径的法定环节，报送事实含法定先后。
硕博的组织审核均另查专家评审。 -/
@[legal_model] structure RouteRecord where
  provincialApproval : FactStatus
  subsequentNationalFiling : FactStatus
  provincialReview : FactStatus
  centralEducationReview : FactStatus
  expertReview : FactStatus
  submittedForNationalApprovalAfterReview : FactStatus

@[legal_model] structure Routes where
  bachelor : FactStatus
  master : FactStatus
  doctorate : FactStatus

@[legal_model] def procedure : LegalModel (RouteRecord → Routes) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 14 "1"
        "学士学位授予资格，由省级学位委员会审批，报国务院学位委员会备案。"
     supporting := [⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 14 "2"
        "硕士学位授予资格，由省级学位委员会组织审核，报国务院学位委员会审批。", .relatedProvision, "硕士审核机关。"⟩,
       ⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 14 "3"
        "博士学位授予资格，由国务院教育行政部门组织审核，报国务院学位委员会审批。", .relatedProvision, "博士审核机关。"⟩,
       ⟨.inEdition ⟨"cn_04_079", "2025-01-01"⟩ 14 "4"
        "审核学位授予资格，应当组织专家评审。", .relatedProvision, "审核须组织专家评审。"⟩]
     methods := [.literal]
     conclusion := "分层核对省级学位委员会审批后报国务院学位委员会备案，或相应机关组织审核后报国务院学位委员会审批。"
     scopeNote := "三条路径分别试算，学士只查审批和备案。报批不证明获批。"
     externalFacts := ["省级学位委员会或国务院教育行政部门组织审核、专家评审和相应报送记录。"] },
   fun r =>
     let common := r.expertReview.and r.submittedForNationalApprovalAfterReview
     ⟨r.provincialApproval.and r.subsequentNationalFiling,
      r.provincialReview.and common, r.centralEducationReview.and common⟩⟩

theorem degree_approval_routes (r : RouteRecord) :
    ((procedure.expected r).bachelor = .established ↔ r.provincialApproval = .established ∧
      r.subsequentNationalFiling = .established) ∧
    ((procedure.expected r).master = .established ↔ r.provincialReview = .established ∧
      r.expertReview = .established ∧ r.submittedForNationalApprovalAfterReview = .established) ∧
    ((procedure.expected r).doctorate = .established ↔ r.centralEducationReview = .established ∧
      r.expertReview = .established ∧ r.submittedForNationalApprovalAfterReview = .established) := by
  simp [procedure, FactStatus.and_eq_established_iff]

theorem degree_review_authorities (a f : FactStatus) :
    let r := procedure.expected ⟨a, f, .established, .negated, .established, .established⟩
    r.master = .established ∧ r.doctorate = .negated := by
  exact ⟨rfl, rfl⟩

/-- 审批单位已作决议并公示。计入日数与公示工作日分别核定，异议只取公示期内。
第3项核对有异议而未组织复核的遗漏。 -/
@[legal_model] def publicReview :
    LegalModel (Option Nat → Option Nat → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 15 "2"
        "负责学位授予资格审批的单位应当自受理申请之日起九十日内作出决议，并向社会公示。公示期不少于十个工作日。公示期内有异议的，应当组织复核。"
     methods := [.literal]
     conclusion := "内含上限，不少于含下限。组织复核取决于期内异议，不因公示不足而略去。"
     scopeNote := "不计算日期、申请提交期限或复核结果。"
     externalFacts := ["从受理至决议依法计入日数、公示工作日数、期内异议和组织复核情况。"] },
   fun elapsed work objection reviewed =>
     (match elapsed with
      | none => .undetermined
      | some n => FactStatus.ofBool (decide (n ≤ 90)),
      match work with
      | none => .undetermined
      | some n => FactStatus.ofBool (decide (10 ≤ n)),
      objection.and reviewed.not)⟩

/-- 决议期限只看自受理起计入的日数，公示计数缺失也能判断。 -/
theorem degree_decision_time_exact (n w : Option Nat) (o r : FactStatus) :
    (publicReview.expected n w o r).1 =
      match n with
      | none => .undetermined
      | some d => if d ≤ 90 then .established else .negated := by
  cases n with
  | none => rfl
  | some d => by_cases h : d ≤ 90 <;> simp [publicReview, h, FactStatus.ofBool]

/-- 公示期限只看公示工作日数，决议计数缺失也能判断。 -/
theorem degree_notice_time_exact (n w : Option Nat) (o r : FactStatus) :
    (publicReview.expected n w o r).2.1 =
      match w with
      | none => .undetermined
      | some d => if 10 ≤ d then .established else .negated := by
  cases w with
  | none => rfl
  | some d => by_cases h : 10 ≤ d <;> simp [publicReview, h, FactStatus.ofBool]

-- 若一项缺数就将两项都置为未定，会漏掉公示不足或决议超期。
example :
    publicReview.expected none (some 9) .established .negated =
      (.undetermined, .negated, .established) ∧
    publicReview.expected (some 91) none .established .negated =
      (.negated, .undetermined, .established) :=
  ⟨rfl, rfl⟩

theorem degree_decision_notice_limits (n w : Nat) (o r : FactStatus) :
    ((publicReview.expected (some n) (some w) o r).1 = .established ↔ n ≤ 90) ∧
    ((publicReview.expected (some n) (some w) o r).2.1 = .established ↔ 10 ≤ w) := by
  by_cases hn : n ≤ 90 <;> by_cases hw : 10 ≤ w <;> simp [publicReview, hn, hw, FactStatus.ofBool]

theorem degree_notice_endpoints (o r : FactStatus) :
    publicReview.expected (some 89) (some 9) o r = (.established, .negated, o.and r.not) ∧
    publicReview.expected (some 90) (some 10) o r = (.established, .established, o.and r.not) ∧
    publicReview.expected (some 91) (some 11) o r = (.negated, .established, o.and r.not) := by
  exact ⟨rfl, rfl, rfl⟩

theorem degree_missing_counts (n : Option Nat) (o r : FactStatus) :
    (publicReview.expected none n o r).1 = .undetermined ∧
    (publicReview.expected n none o r).2 = (.undetermined, o.and r.not) := by
  exact ⟨rfl, rfl⟩

theorem degree_objection_omission (n w : Option Nat) (o r : FactStatus) :
    (publicReview.expected n w o r).2.2 = .established ↔
      o = .established ∧ r = .negated := by
  change o.and r.not = .established ↔ _
  cases o <;> cases r <;> decide

/-- 对申请自主审核的单位，分查许可条件与自主增设后应报未报的情形。
后者按实际增设事实判断，不因前段许可材料缺失而豁免。 -/
@[legal_model] def autonomous :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 16 "1"
        "符合条件的学位授予单位，经国务院学位委员会批准，可以自主开展增设硕士、博士学位授予点审核。自主增设的学位授予点，应当报国务院学位委员会审批。具体条件和办法由国务院学位委员会制定。"
     methods := [.literal]
     conclusion := "符合条件并经批准才有自主审核依据，自主增设的硕博点仍须报国务院学位委员会审批。"
     scopeNote := "限硕博点，未核实为学位授予单位时不作判断。"
     externalFacts := ["单位身份、具体条件、国务院学位委员会对自主审核的批准、实际自主增设和向国务院学位委员会报批的事实。"] },
   fun unit eligible approved added submitted =>
     if unit = .established then (eligible.and approved, added.and submitted.not) else (.undetermined, .undetermined)⟩

theorem degree_autonomous_permission (e p a r : FactStatus) :
    (autonomous.expected .established e p a r).1 = .established ↔
      e = .established ∧ p = .established := FactStatus.and_eq_established_iff e p

theorem degree_new_point_submission (e p a r : FactStatus) :
    (autonomous.expected .established e p a r).2 = .established ↔
      a = .established ∧ r = .negated := by
  change a.and r.not = .established ↔ _
  cases a <;> cases r <;> decide

/-- 已批准的单位或点。分别查限期整改与原审批单位撤销相应资格的依据。
严重时是否仍并行整改，用 cumulative 比较一般句仍适用与特别分支替代。 -/
@[legal_model] def assessment :
    LegalModel (Bool → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 34 "1"
        "国务院教育行政部门和省级学位委员会应当在各自职责范围内定期组织专家对已经批准的学位授予单位及学位授予点进行质量评估。对经质量评估确认不能保证所授学位质量的，责令限期整改；情节严重的，由原审批单位撤销相应学位授予资格。"
     methods := [.literal, .systematic]
     conclusion := "以质量评估确认不能保证质量为共同前提，情节严重触发原审批单位撤销。并列试算严重时整改是否仍适用。"
     scopeNote := "只查处理依据，不推定须先整改失败，不认定实际撤销。"
     externalFacts := ["已批准对象、评估确认不能保证质量、情节严重程度。"] },
   fun cumulative approved failed serious =>
     if approved = .established then
       (if cumulative then failed else failed.and serious.not, failed.and serious)
     else (.undetermined, .undetermined)⟩

theorem degree_quality_revocation (j : Bool) (f s : FactStatus) :
    (assessment.expected j .established f s).2 = .established ↔
      f = .established ∧ s = .established := FactStatus.and_eq_established_iff f s

/-- 已批准对象的整改依据。累计读法保留评估原值，替代读法还要求情节不严重。 -/
theorem degree_rectification_exact (f s : FactStatus) :
    (assessment.expected true .established f s).1 = f ∧
    (assessment.expected false .established f s).1 = f.and s.not :=
  ⟨rfl, rfl⟩

-- 累计读法若恒令整改，会同时误判评估明确否定和评估未明两种情形。
example :
    (assessment.expected true .established .negated .negated).1 = .negated ∧
    (assessment.expected true .established .undetermined .negated).1 = .undetermined :=
  ⟨rfl, rfl⟩

theorem degree_rectification_readings (s : FactStatus) :
    (assessment.expected true .established .established s).1 = .established ∧
    ((assessment.expected false .established .established s).1 = .established ↔
      s = .negated) ∧
    (assessment.expected true .established .established s).2 =
      (assessment.expected false .established .established s).2 := by
  cases s <;> decide

example : assessment.expected true .established .established .established =
    (.established, .established) ∧
    assessment.expected false .established .established .established =
    (.negated, .established) := by decide

/-- 限自主开展硕博点增设审核的学位授予单位。 -/
@[legal_model] def lossOfAutonomy : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 34 "2"
        "自主开展增设硕士、博士学位授予点审核的学位授予单位，研究生培养质量达不到规定标准或者学位质量管理存在严重问题的，国务院学位委员会应当撤销其自主审核资格。"
     methods := [.literal]
     conclusion := "培养不达标或管理有严重问题之一成立，国务院学位委员会应撤销自主审核资格。"
     scopeNote := "不据此撤销授予资格。"
     externalFacts := ["自主审核主体身份、培养质量、管理问题严重程度。"] },
   fun actor training management =>
     if actor = .established then training.or management else .undetermined⟩

theorem degree_autonomy_loss_iff (a t m : FactStatus) :
    lossOfAutonomy.expected a t m = .established ↔
      a = .established ∧ (t = .established ∨ m = .established) := by
  cases a <;> cases t <;> cases m <;> decide

theorem degree_distinct_qualifications (j : Bool) (m s : FactStatus) :
    lossOfAutonomy.expected .established .established m = .established ∧
    (assessment.expected j .established .undetermined s).2 ≠ .established := by
  cases j <;> cases m <;> cases s <;> decide

/-- 对拟作决定者另查权限。两项身份分别指原审批单位和国务院学位委员会，
同一机关可能兼有两种身份。主体不符时不作个案判断，事由仍可单查。 -/
@[legal_model] structure WithdrawalCase where
  approvedObject : FactStatus
  qualityFailure : FactStatus
  serious : FactStatus
  autonomousUnit : FactStatus
  trainingFailure : FactStatus
  seriousManagementProblem : FactStatus
  originalAuthority : FactStatus
  nationalCommittee : FactStatus

@[legal_model] def competentWithdrawal : LegalModel (Bool → WithdrawalCase → FactStatus × FactStatus) :=
  ⟨{ source := assessment.reading.source
     supporting := [⟨lossOfAutonomy.reading.source, .relatedProvision, "撤销自主审核资格的机关与事由。"⟩]
     methods := [.systematic]
     conclusion := "由原审批单位查授予资格撤销，由国务院学位委员会查自主审核资格撤销，不能互借权限。"
     assumptions := ["两种整改读法的撤销依据相同，取所选读法的第二项。"]
     scopeNote := "分别核对两项职权和事由，不核定决定程序及效力。"
     externalFacts := ["对同一单位分别核定两款主体、事由和拟决定机关的身份。"] },
   fun j c =>
     (if c.originalAuthority = .established then
        (assessment.expected j c.approvedObject c.qualityFailure c.serious).2 else .undetermined,
      if c.nationalCommittee = .established then
        lossOfAutonomy.expected c.autonomousUnit c.trainingFailure c.seriousManagementProblem
      else .undetermined)⟩

theorem degree_withdrawal_authorities (j : Bool) (c : WithdrawalCase) :
    ((competentWithdrawal.expected j c).1 = .established ↔
      c.originalAuthority = .established ∧ c.approvedObject = .established ∧
      c.qualityFailure = .established ∧ c.serious = .established) ∧
    ((competentWithdrawal.expected j c).2 = .established ↔
      c.nationalCommittee = .established ∧ c.autonomousUnit = .established ∧
      (c.trainingFailure = .established ∨ c.seriousManagementProblem = .established)) := by
  constructor
  · by_cases ho : c.originalAuthority = .established <;>
      by_cases ha : c.approvedObject = .established <;>
      simp [competentWithdrawal, ho, ha, assessment, FactStatus.and_eq_established_iff]
  · by_cases hn : c.nationalCommittee = .established <;>
      simp [competentWithdrawal, hn, degree_autonomy_loss_iff]

/-- 查授予单位就本单位相应点提出的申请是否有需要依据、去向是否正确。 -/
@[legal_model] def pointWithdrawal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_079", "2025-01-01"⟩ 35 "1"
        "学位授予单位可以根据本单位学科、专业需要，向原审批单位申请撤销相应学位授予点。"
     methods := [.literal]
     conclusion := "本单位学科或专业有相应需要，申请须向原审批单位提出。"
     scopeNote := "只查申请路径，不表示点已撤销或原审批单位必须批准。"
     externalFacts := ["本单位与该点的归属、学科需要、专业需要、申请接收方。"] },
   fun owner discipline specialty original =>
     if owner = .established then (discipline.or specialty).and original else .undetermined⟩

theorem degree_point_petition_iff (d p r : FactStatus) :
    pointWithdrawal.expected .established d p r = .established ↔
      (d = .established ∨ p = .established) ∧ r = .established := by
  cases d <;> cases p <;> cases r <;> decide

theorem degree_scope_unconfirmed (a x y z r : FactStatus) (h : a ≠ .established) (j : Bool) :
    autonomous.expected a x y z r = (.undetermined, .undetermined) ∧
    assessment.expected j a x y = (.undetermined, .undetermined) ∧
    lossOfAutonomy.expected a x y = .undetermined ∧
    pointWithdrawal.expected a x y z = .undetermined := by
  simp [autonomous, assessment, lossOfAutonomy, pointWithdrawal, h]

example :
    let r := applicants.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(12, "1")] := rfl

example :
    let r := prerequisites.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(12, "1"), (12, "1.1"), (12, "1.2"), (12, "1.3"), (12, "1.4"), (12, "2")] := rfl

example :
    let r := application.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(13, "1"), (12, "1")] := rfl

example :
    let r := procedure.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(14, "1"), (14, "2"), (14, "3"), (14, "4")] := rfl

example :
    let r := publicReview.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(15, "2")] := rfl

example :
    let r := autonomous.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(16, "1")] := rfl

example :
    let r := assessment.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(34, "1")] := rfl

example :
    let r := lossOfAutonomy.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(34, "2")] := rfl

example :
    let r := competentWithdrawal.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(34, "1"), (34, "2")] := rfl

example :
    let r := pointWithdrawal.reading
    (r.source.provision.article, r.source.provision.paragraph) ::
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph)) =
      [(35, "1")] := rfl

end CnLaw.Semantics.Administrative.Degree.Authorization
