import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国商业银行法》分支机构的设立、经营和迁址
2015-08-29 第二次修正，2015-10-01 施行。第19至24条选段。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html

每次核对同一商业银行的同一事项。主体与证据一致性由外部核实，未确认时
个案结论待定。各项否定仅限所问条件，不判断处罚或整体合法性。
-/

namespace CnLaw.Semantics.CommercialBank.BranchLicensing
open CnLaw CnLaw.Organization

@[legal_auxiliary "只在输入所属范围和一致性均已核实时传递结果"]
private def withinScope (ok result : FactStatus) : FactStatus :=
  if ok = .established then result else .undetermined

/-- 前项核设立批准，后项核境内按行政区划设立这一禁止情形。 -/
@[legal_model] def formation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 19 "1"
        "设立分支机构必须经国务院银行业监督管理机构审查批准。在中华人民共和国境内的分支机构，不按行政区划设立。"
     methods := [.literal]
     conclusion := "境内限定只修饰区划要求，境内外均核设立批准。"
     scopeNote := "只核这两项，不判断业务需要或境外当地法。"
     externalFacts := ["商业银行设立分支机构、法定审批、境内、按行政区划设立。"] },
   fun ok approved domestic byDistrict =>
     (withinScope ok approved, withinScope ok (domestic.and byDistrict))⟩

theorem branch_district_test (a d b : FactStatus) :
    (formation.expected .established a d b).1 = a ∧
    ((formation.expected .established a d b).2 = .established ↔
      d = .established ∧ b = .established) ∧
    ((formation.expected .established a d b).2 = .negated ↔
      d = .negated ∨ b = .negated) := by
  cases a <;> cases d <;> cases b <;> decide

/-- 同一时点、同一口径下的总行资本金和拨付总和，单位为分。 -/
@[legal_model] def capitalLimit : LegalModel (FactStatus → Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 19 "2"
        "拨付各分支机构营运资金额的总和，不得超过总行资本金总额的百分之六十。"
     methods := [.literal]
     conclusion := "不得超过允许相等。比较总和与资本金的五分之三，不逐家比较或取整。"
     scopeNote := "只核总额上限，不推定经营规模适配。汇总范围须先核定，不自行排除境外机构。"
     externalFacts := ["主体和汇总口径已核定、资本金总额、营运资金拨付总额。"] },
   fun ok capital total => withinScope ok <| match capital, total with
     | some c, some t => if 5 * t ≤ 3 * c then .established else .negated
     | _, _ => .undetermined⟩

theorem branch_cap_exact (c t : Nat) :
    capitalLimit.expected .established (some c) (some t) =
      if 100 * t > 60 * c then .negated else .established := by
  change (if 5 * t ≤ 3 * c then FactStatus.established else .negated) = _
  split <;> split <;> first | rfl | omega

theorem branch_cap_neighbors (k : Nat) :
    let c := 5 * (k + 1)
    let t := 3 * (k + 1)
    capitalLimit.expected .established (some c) (some (t - 1)) = .established ∧
    capitalLimit.expected .established (some c) (some t) = .established ∧
    capitalLimit.expected .established (some c) (some (t + 1)) = .negated := by
  dsimp only
  rw [branch_cap_exact, branch_cap_exact, branch_cap_exact]
  simp only [ite_eq_right (show ¬100 * (3 * (k + 1) - 1) > 60 * (5 * (k + 1)) by omega),
    ite_eq_right (show ¬100 * (3 * (k + 1)) > 60 * (5 * (k + 1)) by omega),
    ite_eq_left (show 100 * (3 * (k + 1) + 1) > 60 * (5 * (k + 1)) by omega), and_self]

theorem branch_cap_missing (ok : FactStatus) (x : Option Nat) :
    capitalLimit.expected ok none x = .undetermined ∧
    capitalLimit.expected ok x none = .undetermined := by
  cases ok <;> cases x <;> exact ⟨rfl, rfl⟩

example : capitalLimit.expected .established (some 0) (some 0) = .established ∧
    capitalLimit.expected .established (some 1) (some 1) = .negated := by decide


/-- 按资料涉及的对象分类，同一文件可涉及多类。 -/
@[legal_model, legal_non_action] inductive Material where
  | site | security | facilities
  deriving DecidableEq

@[legal_model] def premises : LegalModel (List Material) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 20 "1.5"
        "营业场所、安全防范措施和与业务有关的其他设施的资料；"
     methods := [.literal]
     conclusion := "按资料涉及的对象分类，同一文件可涉及多类。"
     scopeNote := "仅核第五项资料，不推定整套申请齐备或实际安全达标。" },
   [.site, .security, .facilities]⟩

@[legal_model] def premisesMapping : LegalModel.EnumerationMapping premises where
  entries := [("营业场所", [.site]),
              ("安全防范措施", [.security]),
              ("与业务有关的其他设施", [.facilities])]

@[legal_model] def premisesCheck :
    LegalModel (FactStatus → (Material → FactStatus) → FactStatus) :=
  ⟨{ source := premises.reading.source
     supporting := [⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 20 "1"
        "设立商业银行分支机构，申请人应当向国务院银行业监督管理机构提交下列文件、资料", .relatedProvision, "统领句确定主体和法律效果。"⟩]
     methods := [.literal]
     conclusion := "各类均须具备，缺一即不齐备。"
     scopeNote := "仅核第五项资料，不推定整套申请齐备或实际安全达标。"
     externalFacts := ["申请人身份及各类资料是否已向国务院银行业监督管理机构提交。"] },
   fun ok f => withinScope ok (FactStatus.all (premises.expected.map f))⟩

theorem branch_premises_criteria (f : Material → FactStatus) :
    (premisesCheck.expected .established f = .established ↔
      f .site = .established ∧ f .security = .established ∧ f .facilities = .established) ∧
    (premisesCheck.expected .established f = .negated ↔
      f .site = .negated ∨ f .security = .negated ∨ f .facilities = .negated) := by
  change (FactStatus.all [f .site, f .security, f .facilities] = .established ↔ _) ∧
    (FactStatus.all [f .site, f .security, f .facilities] = .negated ↔ _)
  cases f .site <;> cases f .security <;> cases f .facilities <;> decide

/-- 依次输出发证义务、已获发证且完成凭证登记、办妥并领取营业执照。 -/
@[legal_model] def licensing :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 21 "1"
        "经批准设立的商业银行分支机构，由国务院银行业监督管理机构颁发经营许可证，并凭该许可证向工商行政管理部门办理登记，领取营业执照。"
     supporting := [⟨formation.reading.source, .relatedProvision, "设立批准的法定机关。"⟩]
     methods := [.literal, .systematic]
     conclusion := "批准即触发发证。完成本条程序还须按序获证、凭证登记、领照。"
     scopeNote := "只查同一分支机构的程序，不从持有执照反推先前手续。"
     externalFacts := ["主体与记录一致性、批准、批准后监管机关发证、凭该证向工商行政管理部门登记、经该登记领照。各步指沿同一程序取得，后步确证与任一前步已否冲突时待核。"] },
   fun ok a issued registered received =>
     let due := (formation.expected ok a .undetermined .undetermined).1
     let filed := (due.and issued).and registered
     if (a = .negated ∧ (issued = .established ∨ registered = .established ∨ received = .established)) ∨
        (issued = .negated ∧ (registered = .established ∨ received = .established)) ∨
        (registered = .negated ∧ received = .established) then
       (.undetermined, .undetermined, .undetermined)
     else (due, withinScope ok filed, withinScope ok (filed.and received))⟩

/-- 任意后步确证而其前步已否，不能凭冲突记录认定程序已完成或未完成。 -/
theorem branch_license_conflict (a i r l : FactStatus)
    (h : (i = .established ∧ a = .negated) ∨
         (r = .established ∧ (a = .negated ∨ i = .negated)) ∨
         (l = .established ∧ (a = .negated ∨ i = .negated ∨ r = .negated))) :
    licensing.expected .established a i r l = (.undetermined, .undetermined, .undetermined) := by
  revert h
  cases a <;> cases i <;> cases r <;> cases l <;> decide

/-- 记录按序一致时，逐步区分义务、登记与领照。 -/
theorem branch_license_stages (a i r l : FactStatus)
    (h : (i = .established → a ≠ .negated) ∧
         (r = .established → a ≠ .negated ∧ i ≠ .negated) ∧
         (l = .established → a ≠ .negated ∧ i ≠ .negated ∧ r ≠ .negated)) :
    (licensing.expected .established a i r l).1 = a ∧
    ((licensing.expected .established a i r l).2.1 = .established ↔
      a = .established ∧ i = .established ∧ r = .established) ∧
    ((licensing.expected .established a i r l).2.2 = .established ↔
      a = .established ∧ i = .established ∧ r = .established ∧ l = .established) ∧
    ((licensing.expected .established a i r l).2.1 = .negated ↔
      a = .negated ∨ i = .negated ∨ r = .negated) ∧
    ((licensing.expected .established a i r l).2.2 = .negated ↔
      a = .negated ∨ i = .negated ∨ r = .negated ∨ l = .negated) := by
  revert h
  cases a <;> cases i <;> cases r <;> cases l <;> decide

/-- 财务制度同时包含全行核算、资金调度和管理层级三项要求。 -/
@[legal_model, legal_non_action] inductive FinancialRequirement where
  | accounting | funds | management
  deriving DecidableEq

@[legal_model] def finance : LegalModel (List FinancialRequirement) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 22 "1"
        "商业银行对其分支机构实行全行统一核算，统一调度资金，分级管理的财务制度。"
     methods := [.literal]
     conclusion := "财务制度同时包含全行核算、资金调度和管理层级三项要求。"
     scopeNote := "只核财务制度，不推定业务授权。" },
   [.accounting, .funds, .management]⟩

@[legal_model] def financeMapping : LegalModel.EnumerationMapping finance where
  entries := [("全行统一核算", [.accounting]),
              ("统一调度资金", [.funds]),
              ("分级管理", [.management])]

@[legal_model] def financeCheck :
    LegalModel (FactStatus → (FinancialRequirement → FactStatus) → FactStatus) :=
  ⟨{ source := finance.reading.source
     methods := [.literal]
     conclusion := "各类均须具备，缺一即不齐备。"
     scopeNote := "只核财务制度，不推定业务授权。"
     externalFacts := ["商业银行与所属分支机构关系及各项财务制度实施事实。"] },
   fun ok f => withinScope ok (FactStatus.all (finance.expected.map f))⟩

theorem branch_finance_criteria (f : FinancialRequirement → FactStatus) :
    (financeCheck.expected .established f = .established ↔
      f .accounting = .established ∧ f .funds = .established ∧ f .management = .established) ∧
    (financeCheck.expected .established f = .negated ↔
      f .accounting = .negated ∨ f .funds = .negated ∨ f .management = .negated) := by
  change (FactStatus.all [f .accounting, f .funds, f .management] = .established ↔ _) ∧
    (FactStatus.all [f .accounting, f .funds, f .management] = .negated ↔ _)
  cases f .accounting <;> cases f .funds <;> cases f .management <;> decide

/-- 设立公告义务及尚未公告。限本专题的分支机构。 -/
@[legal_model] def notice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 23 "1"
        "经批准设立的商业银行及其分支机构，由国务院银行业监督管理机构予以公告。"
     supporting := [⟨formation.reading.source, .relatedProvision, "核分支机构设立批准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "设立公告以批准为条件，无须等待领照。"
     scopeNote := "只查分支机构，不判断公告迟延。"
     externalFacts := ["分支机构、设立批准、监管机关已公告。"] },
   fun ok a announced =>
     let due := (formation.expected ok a .undetermined .undetermined).1
     (due, withinScope ok (due.and announced.not))⟩

theorem branch_notice_pending (a n : FactStatus) :
    (notice.expected .established a n).1 = a ∧
    ((notice.expected .established a n).2 = .established ↔ a = .established ∧ n = .negated) ∧
    ((notice.expected .established a n).2 = .negated ↔ a = .negated ∨ n = .established) := by
  cases a <;> cases n <;> decide

theorem branch_notice_before_registration (i : FactStatus) :
    (notice.expected .established .established .negated).2 = .established ∧
    licensing.expected .established .established i .negated .negated =
      (.established, .negated, .negated) := by
  cases i <;> decide

/-- 未开业从取得营业执照起，已开业从本次连续停业起。
输入为观察日相对各自依法核定的六个公历月届满日的日差，负值表示未满。
不输入日期，不以固定天数折月。已开业只查当前停业，不回溯先前是否逾期。 -/
@[legal_model] def revocation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Option Int → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 23 "2"
        "商业银行及其分支机构自取得营业执照之日起无正当理由超过六个月未开业的，或者开业后自行停业连续六个月以上的，由国务院银行业监督管理机构吊销其经营许可证，并予以公告。"
     methods := [.literal]
     conclusion := "超过不含届满日，以上含届满日。无正当理由仅限定未开业。满足相应条件须吊销并公告。"
     scopeNote := "限分支机构，核当前阶段的触发条件，不判断实际执行。阶段不明不选起点。"
     externalFacts := ["主体及起算事实一致、是否已开业、未开业有正当理由、开业后本次系自行连续停业、相对届满日的日差。"] },
   fun ok opened justified voluntary delta => withinScope ok <|
     match opened, delta with
     | .negated, some d => justified.not.and (if d > 0 then .established else .negated)
     | .established, some d => voluntary.and (if d ≥ 0 then .established else .negated)
     | .negated, none => justified.not.and .undetermined
     | .established, none => voluntary.and .undetermined
     | .undetermined, _ => .undetermined⟩

theorem branch_unopened_limit (j v : FactStatus) (d : Int) :
    revocation.expected .established .negated j v (some d) =
      if d ≤ 0 then .negated else j.not := by
  change j.not.and (if d > 0 then .established else .negated) = _
  split <;> split <;> first | omega | cases j <;> rfl

theorem branch_suspension_limit (j v : FactStatus) (d : Int) :
    revocation.expected .established .established j v (some d) =
      if d < 0 then .negated else v := by
  change v.and (if d ≥ 0 then .established else .negated) = _
  split <;> split <;> first | omega | cases v <;> rfl

theorem branch_six_month_neighbors (j v : FactStatus) :
    let test := fun o d => revocation.expected .established o j v (some d)
    (test .negated (-1), test .negated 0, test .negated 1) =
      (.negated, .negated, j.not) ∧
    (test .established (-1), test .established 0, test .established 1) =
      (.negated, v, v) := by
  cases j <;> cases v <;> decide

theorem branch_unknown_clock (j v : FactStatus) (d : Option Int) :
    revocation.expected .established .undetermined j v d = .undetermined ∧
    revocation.expected .established .negated j v none =
      (if j = .established then .negated else .undetermined) ∧
    revocation.expected .established .established j v none =
      (if v = .negated then .negated else .undetermined) := by
  cases j <;> cases v <;> exact ⟨rfl, rfl, rfl⟩

/-- 总行和分支行的所在地是并列的变更对象。 -/
@[legal_model, legal_non_action] inductive Location where
  | headOffice | branch
  deriving DecidableEq

@[legal_model] def relocation : LegalModel (List Location) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 24 "1.3"
        "变更总行或者分支行所在地；"
     methods := [.literal]
     conclusion := "总行和分支行的所在地是并列的变更对象。"
     scopeNote := "仅核第三项，不排除其他审批事由。" },
   [.headOffice, .branch]⟩

@[legal_model] def relocationMapping : LegalModel.EnumerationMapping relocation where
  entries := [("总行", [.headOffice]),
              ("分支行", [.branch])]

@[legal_model] def relocationCheck :
    LegalModel (FactStatus → (Location → FactStatus) → FactStatus) :=
  ⟨{ source := relocation.reading.source
     supporting := [⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 24 "1"
        "商业银行有下列变更事项之一的，应当经国务院银行业监督管理机构批准", .relatedProvision, "统领句确定主体和法律效果。"⟩]
     methods := [.literal]
     conclusion := "任一所在地变更即须报批。"
     scopeNote := "仅核第三项，不排除其他审批事由。"
     externalFacts := ["商业银行主体及各所在地是否变更。"] },
   fun ok f => withinScope ok ((relocation.expected.map f).foldr FactStatus.or .negated)⟩

theorem branch_relocation_criteria (f : Location → FactStatus) :
    (relocationCheck.expected .established f = .established ↔
      f .headOffice = .established ∨ f .branch = .established) ∧
    (relocationCheck.expected .established f = .negated ↔
      f .headOffice = .negated ∧ f .branch = .negated) := by
  change ((f .headOffice).or ((f .branch).or .negated) = .established ↔ _) ∧
    ((f .headOffice).or ((f .branch).or .negated) = .negated ↔ _)
  cases f .headOffice <;> cases f .branch <;> decide

theorem branch_unverified_scope (ok a b c d : FactStatus) (h : ok ≠ .established)
    (x y : Option Nat) (t : Option Int) (f : Material → FactStatus)
    (g : FinancialRequirement → FactStatus) (m : Location → FactStatus) :
    formation.expected ok a b c = (.undetermined, .undetermined) ∧
    capitalLimit.expected ok x y = .undetermined ∧
    premisesCheck.expected ok f = .undetermined ∧
    licensing.expected ok a b c d = (.undetermined, .undetermined, .undetermined) ∧
    financeCheck.expected ok g = .undetermined ∧
    notice.expected ok a b = (.undetermined, .undetermined) ∧
    revocation.expected ok a b c t = .undetermined ∧
    relocationCheck.expected ok m = .undetermined := by
  cases ok
  · exact (h rfl).elim
  all_goals
    refine ⟨rfl, rfl, rfl, ?_, rfl, rfl, rfl, rfl⟩
    simp only [licensing]
    split <;> rfl

-- 按条文顺序核对主引及全部辅引的位置。
example :
    let pos := fun p : LawSource.Provision => (p.article, p.paragraph)
    [formation.reading, capitalLimit.reading, premises.reading, premisesCheck.reading,
     licensing.reading, finance.reading, financeCheck.reading, notice.reading,
     revocation.reading, relocation.reading, relocationCheck.reading].map
      (fun r => (pos r.source.provision, r.supporting.map (fun e => pos e.source.provision))) =
    [((19, "1"), []), ((19, "2"), []), ((20, "1.5"), []), ((20, "1.5"), [(20, "1")]),
     ((21, "1"), [(19, "1")]), ((22, "1"), []), ((22, "1"), []), ((23, "1"), [(19, "1")]),
     ((23, "2"), []), ((24, "1.3"), []), ((24, "1.3"), [(24, "1")])] := rfl

end CnLaw.Semantics.CommercialBank.BranchLicensing
