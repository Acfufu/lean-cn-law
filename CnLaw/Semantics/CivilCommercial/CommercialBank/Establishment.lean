import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国商业银行法》设立审查（2015年修正，2015-10-01起施行）
第11条分开核对业务和名称禁令。第12、13条区分设立条件、资本底线与实缴。
第14、15条分别核对初次材料和正式申请阶段的单个股东材料。第16条查凭证顺序。
同一申请的事实由外部核定，金额为人民币分。各判断只回答所列条件，不代作许可决定。
-/

namespace CnLaw.Semantics.CommercialBank.Establishment
open CnLaw CnLaw.Organization

/-- 第11条第2款的业务禁令涉及两类主体。 -/
@[legal_model, legal_non_action] inductive Actor where
  | entity | individual
  deriving DecidableEq

@[legal_model] def actors : LegalModel (List Actor) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 11 "2" "任何单位和个人"
     methods := [.literal]
     conclusion := "业务限制同时指向单位和个人。"
     scopeNote := "名称限制另查单位身份。" }, [.entity, .individual]⟩

@[legal_model] def actorTerms : LegalModel.EnumerationMapping actors :=
  { entries := [("单位", [.entity]), ("个人", [.individual])] }

/-- 输入为身份、相应批准、是否经营所涉业务、名称是否用银行字样。 -/
@[legal_model] def prohibitions :
    LegalModel (Option Actor → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 11 "2"
       "未经国务院银行业监督管理机构批准，任何单位和个人不得从事吸收公众存款等商业银行业务，任何单位不得在名称中使用“银行”字样。"
     methods := [.literal]
     conclusion := "句首未经批准统领两项。主体必属单位或个人时，具体类别未明不妨碍核对业务。"
     scopeNote := "分别判断行为是否命中禁令。个人或身份待核时不就单位名称作结论。"
     externalFacts := ["相应批准、行为性质及名称使用事实，业务不限于吸收公众存款。"] },
   fun who approved business name =>
     (approved.not.and business, if who = some .entity then approved.not.and name else .undetermined)⟩

theorem bankEntry_bans (who : Option Actor) (a b n : FactStatus) :
    prohibitions.expected who a b n =
      (b.and a.not, if who = some .entity then n.and a.not else .undetermined) := by
  cases a <;> cases b <;> cases n <;> rfl

theorem bankEntry_name_scope (a b n : FactStatus) :
    (prohibitions.expected none a b n).2 = .undetermined ∧
    (prohibitions.expected (some .individual) a b n).2 = .undetermined ∧
    (prohibitions.expected (some .entity) .negated b n).2 = n := by
  cases n <;> exact ⟨rfl,rfl,rfl⟩

/-- 第13条明示的三种银行。 -/
@[legal_model, legal_non_action] inductive BankKind where
  | national | city | rural
  deriving DecidableEq

@[legal_model] def bankKinds : LegalModel (List BankKind) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 13 "1"
       "设立全国性商业银行的注册资本最低限额为十亿元人民币。设立城市商业银行的注册资本最低限额为一亿元人民币，设立农村商业银行的注册资本最低限额为五千万元人民币。"
     methods := [.literal]
     conclusion := "按设立类别分别取限额。"
     scopeNote := "类别外核，不从营业地点推断。" }, [.national, .city, .rural]⟩

@[legal_model] def kindTerms : LegalModel.EnumerationMapping bankKinds :=
  { entries := [("全国性商业银行", [.national]), ("城市商业银行", [.city]), ("农村商业银行", [.rural])] }

@[legal_model] def floorFen : LegalModel (BankKind → Nat) :=
  ⟨{ source := bankKinds.reading.source
     methods := [.literal]
     conclusion := "人民币元乘一百换算为分。"
     scopeNote := "只给法定底线，不认定适用的调整额。" },
   fun k => match k with
   | .national => 100_000_000_000
   | .city => 10_000_000_000
   | .rural => 5_000_000_000⟩

/-- 只核调整额下界，另查调整权限与审慎监管依据。 -/
@[legal_model] def permissibleFloor : LegalModel (BankKind → Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 13 "2"
       "国务院银行业监督管理机构根据审慎监管的要求可以调整注册资本最低限额，但不得少于前款规定的限额。"
     methods := [.literal]
     supporting := [⟨floorFen.reading.source, .relatedProvision, "前款分类型底线。"⟩]
     conclusion := "不得少于允许相等，调整权不推出已有调整。"
     scopeNote := "限国务院银行业监督管理机构按审慎监管要求拟定的金额。" },
   fun k m => if floorFen.expected k ≤ m then .established else .negated⟩

theorem bankEntry_floors (k : BankKind) (m : Nat) :
    permissibleFloor.expected k m =
      if m < (match k with
        | .national => 100000000000
        | .city => 10000000000
        | .rural => 5000000000) then .negated else .established := by
  by_cases h : m < floorFen.expected k
  · have hn := Nat.not_le.mpr h
    cases k <;> simp [permissibleFloor, floorFen] at * <;> simp_all [Nat.not_le.mpr hn]
  · have hn := Nat.le_of_not_lt h
    cases k <;> simp [permissibleFloor, floorFen] at * <;> simp_all

/-- 第二参数是已查明的适用限额（无调整时填法定额），第三参数是注册资本，末项核全额实缴。 -/
@[legal_model] def capital : LegalModel (BankKind → Option Nat → Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 13 "1" "注册资本应当是实缴资本。"
     methods := [.literal, .systematic]
     supporting := [⟨floorFen.reading.source, .relatedProvision, "按类别核最低额。"⟩,
                    ⟨permissibleFloor.reading.source, .relatedProvision, "调整不能突破底线。"⟩]
     conclusion := "低于法定额即不足。适用额不明或低于法定额时，不能据此确认达标。实缴另须成立。"
     scopeNote := "不判调整效力。金额缺失仍可单凭未实缴排除符合。"
     externalFacts := ["银行类别、依法适用的限额、注册资本及实缴情况。"] },
   fun k limit amount paid => paid.and (match amount with
     | none => .undetermined
     | some x => if x < floorFen.expected k then .negated else
       match limit with
       | none => .undetermined
       | some m => if permissibleFloor.expected k m = .established then
           (if m ≤ x then .established else .negated) else .undetermined)⟩

theorem bankEntry_capital_exact (k : BankKind) (m x : Nat) (p : FactStatus) :
    capital.expected k (some m) (some x) p =
      if x < floorFen.expected k then .negated
      else if m < floorFen.expected k then p.and .undetermined
      else if x < m then .negated else p := by
  simp only [capital, permissibleFloor]
  by_cases low : x < floorFen.expected k
  · rw [ite_eq_left low, ite_eq_left low]
    cases p <;> rfl
  by_cases bad : m < floorFen.expected k
  · simp [low, bad, Nat.not_le.mpr bad]
  by_cases short : x < m
  · simp [low, bad, Nat.le_of_not_lt bad, short, Nat.not_le.mpr short]
    cases p <;> rfl
  simp [low, bad, Nat.le_of_not_lt bad, short, Nat.le_of_not_lt short, FactStatus.and_established]

theorem bankEntry_capital_missing (k : BankKind) (m : Option Nat) (x : Nat) (p : FactStatus) :
    capital.expected k m none p = p.and .undetermined ∧
    capital.expected k none (some x) p =
      if x < floorFen.expected k then .negated else p.and .undetermined := by
  refine ⟨rfl, ?_⟩
  simp only [capital]
  split <;> cases p <;> rfl

theorem bankEntry_capital_edges (k : BankKind) (m : Nat) (h : floorFen.expected k ≤ m) :
    capital.expected k (some m) (some 0) .established = .negated ∧
    capital.expected k (some m) (some 1) .established = .negated ∧
    capital.expected k (some m) (some (m-1)) .established = .negated ∧
    capital.expected k (some m) (some m) .established = .established ∧
    capital.expected k (some m) (some (m+1)) .established = .established := by
  have hp : 1 < floorFen.expected k := by cases k <;> decide
  simp only [bankEntry_capital_exact, ite_eq_right (Nat.not_lt.mpr h)]
  repeat
    first | apply And.intro | rfl | split | omega


/-- 各项均指对应条文整项已满足，人员、设施等项内要件由外部合并核定。 -/
@[legal_model] structure Conditions where
  charter : FactStatus
  personnel : FactStatus
  governance : FactStatus
  facilities : FactStatus
  prudential : FactStatus

@[legal_model] def prerequisites :
    LegalModel (Conditions → BankKind → Option Nat → Option Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 12 "2"
       "设立商业银行，还应当符合其他审慎性条件。"
     methods := [.systematic, .literal]
     supporting := [
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 12 "1" "设立商业银行，应当具备下列条件", .relatedProvision, "各项累积。"⟩,
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 12 "1.1" "（一）有符合本法和《中华人民共和国公司法》规定的章程；", .relatedProvision, "章程。"⟩,
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 12 "1.2" "（二）有符合本法规定的注册资本最低限额；", .relatedProvision, "联查第13条。"⟩,
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 12 "1.3" "（三）有具备任职专业知识和业务工作经验的董事、高级管理人员；", .relatedProvision, "人员。"⟩,
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 12 "1.4" "（四）有健全的组织机构和管理制度；", .relatedProvision, "组织与制度。"⟩,
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 12 "1.5" "（五）有符合要求的营业场所、安全防范措施和与业务有关的其他设施。", .relatedProvision, "场所与设施。"⟩,
       ⟨capital.reading.source, .relatedProvision, "联查实缴。"⟩]
     conclusion := "还应当表示另须符合其他审慎性条件。"
     scopeNote := "只核设立条件，不推断审查批准。"
     externalFacts := ["除资本计算外逐项外核，其他审慎性条件不得默认为满足。"] },
   fun c k m x p => .all [c.charter, capital.expected k m x p, c.personnel, c.governance,
     c.facilities, c.prudential]⟩

theorem bankEntry_prerequisites (c : Conditions) (k : BankKind) (m x : Option Nat) (p : FactStatus) :
    prerequisites.expected c k m x p = .established ↔
      c.charter = .established ∧ capital.expected k m x p = .established ∧
      c.personnel = .established ∧ c.governance = .established ∧
      c.facilities = .established ∧ c.prudential = .established := by
  simp [prerequisites, FactStatus.all, FactStatus.and_eq_established_iff]

theorem bankEntry_unmet (c : Conditions) (k : BankKind) (m x : Option Nat) (p : FactStatus) :
    prerequisites.expected c k m x p = .negated ↔
      c.charter = .negated ∨ capital.expected k m x p = .negated ∨
      c.personnel = .negated ∨ c.governance = .negated ∨
      c.facilities = .negated ∨ c.prudential = .negated := by
  have neg (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp [prerequisites, FactStatus.all, neg]

theorem bankEntry_prudence (k : BankKind) (s : FactStatus) :
    prerequisites.expected ⟨.established,.established,.established,.established,s⟩ k
      (some (floorFen.expected k)) (some (floorFen.expected k)) .established = s := by
  cases k <;> cases s <;> rfl

/-- 第14条第1款第1项明列的申请书记载事项。 -/
@[legal_model, legal_non_action] inductive Particular where
  | name | location | registeredCapital | businessScope
  deriving DecidableEq

@[legal_model] def particulars : LegalModel (List Particular) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 14 "1.1" "名称、所在地、注册资本、业务范围"
     methods := [.literal]
     conclusion := "四项均应记载，等字后的其他要求另核。"
     scopeNote := "只列明示内容。" }, [.name, .location, .registeredCapital, .businessScope]⟩

@[legal_model] def particularTerms : LegalModel.EnumerationMapping particulars :=
  { entries := [("名称", [.name]), ("所在地", [.location]), ("注册资本", [.registeredCapital]),
                ("业务范围", [.businessScope])] }

/-- 初次提交。申请书五项分别核明列内容及其余应记内容。 -/
@[legal_model] structure Filing where
  letter : FactStatus
  content : Particular → FactStatus
  otherContents : FactStatus
  feasibility : FactStatus
  otherDocuments : FactStatus

@[legal_model] def initial : LegalModel (Filing → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 14 "1"
       "设立商业银行，申请人应当向国务院银行业监督管理机构提交下列文件、资料"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 14 "1.1" "（一）申请书，申请书应当载明拟设立的商业银行的名称、所在地、注册资本、业务范围等；", .relatedProvision, "等字保留其他记载要求。"⟩,
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 14 "1.2" "（二）可行性研究报告；", .relatedProvision, "另交报告。"⟩,
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 14 "1.3" "（三）国务院银行业监督管理机构规定提交的其他文件、资料。", .relatedProvision, "另查规定。"⟩]
     conclusion := "申请书的记载要求和另外两项提交要求均须满足。"
     scopeNote := "仅核设立申请人向指定机关提交的材料，不产生审查结论。"
     externalFacts := ["按同一申请核对提交及记载。已确认无额外要求时对应条件满足，未查明则未定。"] },
   fun f => .all (f.letter :: particulars.expected.map f.content ++
     [f.otherContents, f.feasibility, f.otherDocuments])⟩

theorem bankEntry_initial_complete (f : Filing) :
    initial.expected f = .established ↔ f.letter = .established ∧ f.content .name = .established ∧
      f.content .location = .established ∧ f.content .registeredCapital = .established ∧
      f.content .businessScope = .established ∧ f.otherContents = .established ∧
      f.feasibility = .established ∧ f.otherDocuments = .established := by
  simp [initial, particulars, FactStatus.all, FactStatus.and_eq_established_iff]

theorem bankEntry_initial_missing (f : Filing) :
    initial.expected f = .negated ↔ f.letter = .negated ∨ f.content .name = .negated ∨
      f.content .location = .negated ∨ f.content .registeredCapital = .negated ∨
      f.content .businessScope = .negated ∨ f.otherContents = .negated ∨
      f.feasibility = .negated ∨ f.otherDocuments = .negated := by
  have neg (a b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp [initial, particulars, FactStatus.all, neg]

theorem bankEntry_initial_open (a b : FactStatus) :
    initial.expected ⟨.established,fun _ => .established,
      a,.established,b⟩ = b.and a := by
  cases a <;> cases b <;> rfl

/-- 单个已核为股东者的持有额与注册资本，均以分计。 -/
@[legal_model] def qualifyingShare : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 15 "1.5"
       "（五）持有注册资本百分之五以上的股东的资信证明和有关资料；"
     methods := [.literal]
     conclusion := "以上含本数，持有额乘二十与注册资本直接比较。"
     scopeNote := "只核比例。零分母、持有额超过总额或缺数均待核。"
     externalFacts := ["同一股东持有额和同一申请的注册资本。"] },
   fun held total => match held, total with
   | some x, some t => if t = 0 ∨ t < x then .undetermined
                       else if t ≤ 20 * x then .established else .negated
   | _, _ => .undetermined⟩

/-- 审查已认定符合第14条才进入正式阶段。分别输出填表义务及本股东材料义务。 -/
@[legal_model] def formalDuties :
    LegalModel (FactStatus → Option Nat → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 15 "1"
       "设立商业银行的申请经审查符合本法第十四条规定的，申请人应当填写正式申请表，并提交下列文件、资料"
     methods := [.literal]
     supporting := [⟨qualifyingShare.reading.source, .relatedProvision, "第5项只涉及达到比例的股东。"⟩]
     conclusion := "填表不取决于股东比例。该股东的资信证明与有关资料须再查比例。"
     scopeNote := "只查申请人的两项义务。未进入正式阶段不触发该阶段义务。"
     externalFacts := ["审查认定符合的事实独立核定，不能用材料自查替代。"] },
   fun reviewed x t => (reviewed, reviewed.and (qualifyingShare.expected x t))⟩

theorem bankEntry_share_result (r : FactStatus) (x t : Nat) (ht : 0 < t) (hx : x ≤ t) :
    formalDuties.expected r (some x) (some t) =
      (r, if 100*x < 5*t then .negated else r) := by
  by_cases h : t ≤ 20*x
  · have hn : ¬100*x < 5*t := by omega
    simp [formalDuties, qualifyingShare, Nat.ne_of_gt ht, Nat.not_lt.mpr hx, h, hn,
      FactStatus.and_established]
  have hl : 100*x < 5*t := by omega
  simp [formalDuties, qualifyingShare, Nat.ne_of_gt ht, Nat.not_lt.mpr hx, h, hl]
  cases r <;> rfl

theorem bankEntry_share_invalid (r : FactStatus) (x t : Nat) (h : t = 0 ∨ t < x) :
    qualifyingShare.expected (some x) (some t) = .undetermined ∧
    formalDuties.expected r (some x) (some t) = (r, r.and .undetermined) := by
  simp only [formalDuties, qualifyingShare, ite_eq_left h, and_self]

theorem bankEntry_share_missing (r : FactStatus) (v : Option Nat) :
    formalDuties.expected r none v = (r, r.and .undetermined) ∧
    formalDuties.expected r v none = (r, r.and .undetermined) := by
  cases v <;> exact ⟨rfl,rfl⟩

theorem bankEntry_share_edges (n : Nat) (h : 0 < n) :
    qualifyingShare.expected (some (n-1)) (some (20*n)) = .negated ∧
    qualifyingShare.expected (some n) (some (20*n)) = .established ∧
    qualifyingShare.expected (some (n+1)) (some (20*n)) = .established := by
  simp only [qualifyingShare]
  repeat first | apply And.intro | rfl | split | omega

/-- 审查批准、批准后由法定机关发证、凭该证登记、登记领照分别核实。 -/
@[legal_model] def licensing :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 16 "1"
       "经批准设立的商业银行，由国务院银行业监督管理机构颁发经营许可证，并凭该许可证向工商行政管理部门办理登记，领取营业执照。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 11 "1"
       "设立商业银行，应当经国务院银行业监督管理机构审查批准。", .relatedProvision, "批准机关与程序。"⟩]
     conclusion := "批准触发发证义务。完整履行另需法定机关发证、凭同一许可证登记并领照。"
     scopeNote := "仅判发证义务和所述路径是否完成，不判倒序行为的效力或责任。"
     externalFacts := ["分别核实设立批准、发证、凭证登记与领照。顺序和证件同一性由外部核定。"] },
   fun approved issued registered received =>
     (approved, .all [approved, issued, registered, received])⟩

theorem bankEntry_licensing_path (a i g l : FactStatus) :
    licensing.expected a i g l = (a, (l.and g).and (i.and a)) := by
  cases a <;> cases i <;> cases g <;> cases l <;> rfl

theorem bankEntry_approval_insufficient (i l : FactStatus) :
    licensing.expected .established i .negated l = (.established,.negated) ∧
    licensing.expected .established .established .undetermined .established =
      (.established,.undetermined) := by
  cases i <;> cases l <;> exact ⟨rfl,rfl⟩

-- 身份变化只影响名称禁令。实缴与审查认定均不能从数额推出。
example : prohibitions.expected (some .individual) .negated .established .established =
    (.established,.undetermined) := rfl
example : capital.expected .city (some 10000000000) (some 10000000000) .negated = .negated := rfl
example : formalDuties.expected .undetermined (some 250000000) (some 5000000000) =
    (.undetermined,.undetermined) := rfl

-- 逐项锁定主引和辅引位置。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [actors.reading, prohibitions.reading, prerequisites.reading, bankKinds.reading,
     floorFen.reading, capital.reading, permissibleFloor.reading, particulars.reading, initial.reading,
     formalDuties.reading, qualifyingShare.reading, licensing.reading].map positions =
      [[(11,"2")], [(11,"2")],
       [(12,"2"),(12,"1"),(12,"1.1"),(12,"1.2"),(12,"1.3"),(12,"1.4"),(12,"1.5"),(13,"1")],
       [(13,"1")], [(13,"1")], [(13,"1"),(13,"1"),(13,"2")], [(13,"2"),(13,"1")],
       [(14,"1.1")], [(14,"1"),(14,"1.1"),(14,"1.2"),(14,"1.3")], [(15,"1"),(15,"1.5")],
       [(15,"1.5")], [(16,"1"),(11,"1")]] := rfl

end CnLaw.Semantics.CommercialBank.Establishment
