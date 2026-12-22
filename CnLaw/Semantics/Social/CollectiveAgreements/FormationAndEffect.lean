import CnLaw.Kernel.Organization
import CnLaw.Semantics.Social.LaborContract.Editions

/-!
# 《中华人民共和国劳动合同法》集体合同（2012 年修正，2013-07-01 施行）
第51至53条核草案、代表和订约范围，第54至56条核无异议生效、报酬下限和工会主张。
每次针对同一合同。各项输出只回答相应要件，不汇总推定合同有效或诉讼获受理。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html
-/

namespace CnLaw.Semantics.CollectiveAgreements.FormationAndEffect
open CnLaw CnLaw.Organization CnLaw.Semantics.Social.LaborContract.Editions

/-- 草案的两类审议主体。 -/
@[legal_model, legal_non_action] inductive Forum where
  | congress
  | workforce
  deriving DecidableEq

@[legal_model] def forums : LegalModel (List Forum) :=
  ⟨{ source := laborContractFamily.source .amended2012 51 "1"
        "集体合同草案应当提交职工代表大会或者全体职工讨论通过。"
     methods := [.literal]
     conclusion := "或者连接两种可选的审议主体。"
     scopeNote := "限企业集体合同草案的审议。" },
   [.congress, .workforce]⟩

@[legal_model] def forumWords : LegalModel.EnumerationMapping forums :=
  { entries := [("职工代表大会", [.congress]), ("全体职工", [.workforce])] }

/-- 每个主体分别核提交及讨论通过，人数由外部核定。 -/
@[legal_model] def draftReview :
    LegalModel ((Forum → FactStatus) → (Forum → FactStatus) → FactStatus) :=
  ⟨{ source := forums.reading.source
     methods := [.literal]
     conclusion := "同一主体下提交和讨论通过须同时成立。任一路完整即可。"
     scopeNote := "只核程序是否完成，不计算票数。"
     externalFacts := ["向各主体提交的事实和相应讨论通过结果（与是否履行提交手续分别取证）。"] },
   fun submit pass =>
     forums.expected.foldl (fun acc f => acc.or ((submit f).and (pass f))) .negated⟩

theorem collective_draft_routes (s p : Forum → FactStatus) :
    (draftReview.expected s p = .established ↔
      (s .congress = .established ∧ p .congress = .established) ∨
      (s .workforce = .established ∧ p .workforce = .established)) ∧
    (draftReview.expected s p = .negated ↔
      (s .congress = .negated ∨ p .congress = .negated) ∧
      (s .workforce = .negated ∨ p .workforce = .negated)) := by
  simp only [draftReview, forums, List.foldl]
  cases s .congress <;> cases s .workforce <;> cases p .congress <;> cases p .workforce <;> decide

/-- 已建会时核本单位工会代表；未建会时分别查上级工会指导和劳动者推举的代表签约。 -/
@[legal_model] def representation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 51 "2"
        "集体合同由工会代表企业职工一方与用人单位订立；尚未建立工会的用人单位，由上级工会指导劳动者推举的代表与用人单位订立。"
     methods := [.literal]
     conclusion := "已建会查工会代表，未建会查指导与推举。未建会却记载本单位工会签约，事实冲突待核。"
     scopeNote := "核企业职工一方的代表方式，建会状态不明时不选路。"
     externalFacts := ["已建工会、本单位工会代表职工订立、上级工会指导本次推举、劳动者推举的代表订立。"] },
   fun organized union guided elected =>
     match organized with
     | .established => union
     | .negated => if union = .established then .undetermined else guided.and elected
     | .undetermined => .undetermined⟩

theorem collective_rep_selection (o u g e : FactStatus) :
    representation.expected o u g e =
      (if o = .established then u
       else if o = .negated ∧ u ≠ .established then e.and g else .undetermined) := by
  cases o <;> cases u <;> cases g <;> cases e <;> decide

/-- 第52条专项事项的明列部分。 -/
@[legal_model, legal_non_action] inductive Subject where
  | safety
  | women
  | wageAdjustment
  deriving DecidableEq

@[legal_model] def subjects : LegalModel (List Subject) :=
  ⟨{ source := laborContractFamily.source .amended2012 52 "1"
        "企业职工一方与用人单位可以订立劳动安全卫生、女职工权益保护、工资调整机制等专项集体合同。"
     methods := [.literal]
     conclusion := "等字保留未列事项，明列三项各可单独成专项。"
     scopeNote := "只列原文示例。" },
   [.safety, .women, .wageAdjustment]⟩

@[legal_model] def subjectWords : LegalModel.EnumerationMapping subjects :=
  { entries := [("劳动安全卫生", [.safety]), ("女职工权益保护", [.women]),
      ("工资调整机制", [.wageAdjustment])] }

/-- 左支为明列事项，右支为其他事项是否属于开放范围的外部认定。 -/
@[legal_model] def specialAgreement :
    LegalModel (FactStatus → Sum Subject FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus →
      FactStatus) :=
  ⟨{ source := subjects.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨representation.reading.source, .relatedProvision, "企业职工一方的代表方式。"⟩]
     conclusion := "专项合同仍属企业集体合同，合查事项和第51条代表方式。"
     scopeNote := "仅核企业职工一方与用人单位的这两项条件，不判断草案通过。"
     externalFacts := ["双方身份、未列事项归属、建会与代表事实。"] },
   fun parties topic o u g e =>
     if parties = .established then
       let scope := match topic with
         | .inl t => FactStatus.ofBool (subjects.expected.contains t)
         | .inr other => other
       scope.and (representation.expected o u g e)
     else .undetermined⟩

theorem collective_special_listed (t : Subject) (o u g e : FactStatus) :
    specialAgreement.expected .established (.inl t) o u g e =
      representation.expected o u g e := by
  cases t <;> cases o <;> cases u <;> cases g <;> cases e <;> decide

theorem collective_special_open (other o u g e : FactStatus) :
    specialAgreement.expected .established (.inr other) o u g e =
      (representation.expected o u g e).and other := by
  change other.and (representation.expected o u g e) = _
  cases representation.expected o u g e <;> cases other <;> rfl

/-- 第53条明列的行业。 -/
@[legal_model, legal_non_action] inductive Industry where
  | construction
  | mining
  | catering
  deriving DecidableEq

@[legal_model] def industries : LegalModel (List Industry) :=
  ⟨{ source := laborContractFamily.source .amended2012 53 "1"
        "在县级以下区域内，建筑业、采矿业、餐饮服务业等行业可以由工会与企业方面代表订立行业性集体合同"
     methods := [.literal]
     conclusion := "三类行业是明列实例，等字未穷尽适用行业。"
     scopeNote := "限行业性集体合同分句。" },
   [.construction, .mining, .catering]⟩

@[legal_model] def industryWords : LegalModel.EnumerationMapping industries :=
  { entries := [("建筑业", [.construction]), ("采矿业", [.mining]), ("餐饮服务业", [.catering])] }

/-- 分别核客观范围和以指定双方订立的权限。 -/
@[legal_model] def industryAgreement :
    LegalModel (FactStatus → Sum Industry FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := industries.reading.source
     methods := [.literal]
     conclusion := "区域与行业共同限定范围。工会与企业方面代表均确认后才向双方给出本条范围判断。"
     scopeNote := "只查行业性订约，不推及区域性合同。"
     externalFacts := ["是否在县级以下区域、未列行业归属、工会与企业方面代表身份。"] },
   fun area sector union employer =>
     let eligible := area.and (match sector with
       | .inl i => FactStatus.ofBool (industries.expected.contains i)
       | .inr other => other)
     (eligible, if union.and employer = .established then eligible else .undetermined)⟩

theorem collective_industry_listed (i : Industry) (a u e : FactStatus) :
    industryAgreement.expected a (.inl i) u e =
      (a, if u = .established ∧ e = .established then a else .undetermined) := by
  cases i <;> cases a <;> cases u <;> cases e <;> decide

theorem collective_industry_open (a x u e : FactStatus) :
    industryAgreement.expected a (.inr x) u e =
      (x.and a, if u = .established ∧ e = .established then x.and a else .undetermined) := by
  cases a <;> cases x <;> cases u <;> cases e <;> decide

/-- 收件后已完整经过的法定日数。异议记录外层缺失表示未核，内层缺失表示查明确无异议；
有记录时给出首次异议时已经过的日数（收件当日为零，期内最后一日记15）。 -/
@[legal_model] def silence :
    LegalModel (Option Nat → Option (Option Nat) → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 54 "1"
        "劳动行政部门自收到集体合同文本之日起十五日内未提出异议的，集体合同即行生效。"
     methods := [.literal]
     conclusion := "届满且期内无异议才满足本句。届满后首次异议不倒推为期内异议。"
     scopeNote := "只核无异议生效路径。观察时点为日终，不判断报送是否及时或异议的后续效力。"
     assumptions := ["日序按法定期间外部折算。未来异议与截至观察日的记录相矛盾，待核。"]
     externalFacts := ["劳动行政部门收件起算的已满日数、截至观察日首次异议记录。"] },
   fun elapsed record =>
     match elapsed, record with
     | none, _ => .undetermined
     | some n, some (some d) =>
       if d > n then .undetermined
       else if d ≤ 15 then .negated else .established
     | some n, other =>
       if n < 15 then .negated
       else if other.isSome then .established else .undetermined⟩

theorem collective_first_objection (n d : Nat) :
    silence.expected (some n) (some (some d)) =
      (if n < d then .undetermined
       else if n ≥ 15 ∧ 15 < d then .established else .negated) := by
  simp only [silence]
  split
  · rfl
  · split <;> split <;> first | rfl | omega

theorem collective_silence_record (n : Nat) (r : Option (Option Nat)) :
    silence.expected none r = .undetermined ∧
    silence.expected (some n) (some none) = (if 15 ≤ n then .established else .negated) ∧
    silence.expected (some n) none = (if 15 ≤ n then .undetermined else .negated) := by
  simp [silence, ← Nat.not_le]

theorem collective_silence_boundary (k : Nat) :
    silence.expected (some 14) (some none) = .negated ∧
    silence.expected (some 15) (some none) = .established ∧
    silence.expected (some (16 + k)) (some none) = .established ∧
    silence.expected (some (16 + k)) (some (some 15)) = .negated ∧
    silence.expected (some (16 + k)) (some (some 16)) = .established := by
  simp [silence, show ¬16 + k < 15 by omega,
    show ¬16 > 16 + k by omega]

/-- 同一劳动报酬项目、同一计薪周期的整数分。每层单独核实。 -/
@[legal_model] def payFloors :
    LegalModel (Option Nat → Option Nat → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 55 "1"
        "集体合同中劳动报酬和劳动条件等标准不得低于当地人民政府规定的最低标准；用人单位与劳动者订立的劳动合同中劳动报酬和劳动条件等标准不得低于集体合同规定的标准。"
     methods := [.literal]
     conclusion := "不得低于允许相等。集体约定对当地最低标准、个人约定对集体约定分别比较。"
     scopeNote := "仅核可比的劳动报酬约定，不推算实发工资、非金额劳动条件或条款替代效力。"
     externalFacts := ["适用的当地最低标准、集体和个人合同所列标准。缺少可比数值传空。"] },
   fun minimum collective individual =>
     let meets := fun (base actual : Option Nat) =>
       match base, actual with
       | some b, some a => if a < b then FactStatus.negated else .established
       | _, _ => .undetermined
     (meets minimum collective, meets collective individual)⟩

theorem collective_pay_comparisons (m c i : Nat) :
    payFloors.expected (some m) (some c) (some i) =
      (if m ≤ c then .established else .negated,
       if c ≤ i then .established else .negated) := by
  simp [payFloors, ← Nat.not_le]

theorem collective_pay_missing (m i : Option Nat) (c : Nat) :
    payFloors.expected m none i = (.undetermined, .undetermined) ∧
    payFloors.expected none (some c) i =
      (.undetermined, match i with
        | none => .undetermined
        | some n => if c ≤ n then .established else .negated) ∧
    payFloors.expected m (some c) none =
      (match m with
        | none => .undetermined
        | some n => if n ≤ c then .established else .negated, .undetermined) := by
  cases m <;> cases i <;> simp [payFloors, ← Nat.not_le]

/-- 两层相等、上下相差一分，以及个人恰达当地标准仍低于集体约定。 -/
theorem collective_pay_one_fen (n : Nat) :
    payFloors.expected (some n) (some n) (some n) = (.established, .established) ∧
    payFloors.expected (some n) (some (n+1)) (some n) = (.established, .negated) ∧
    payFloors.expected (some (n+1)) (some n) (some (n+1)) = (.negated, .established) := by
  simp [collective_pay_comparisons]

/-- 针对工会，先核要求承担责任，再核申请仲裁、提起诉讼的本条共同前提。 -/
@[legal_model] def unionClaims :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 56 "1"
        "用人单位违反集体合同，侵犯职工劳动权益的，工会可以依法要求用人单位承担责任；因履行集体合同发生争议，经协商解决不成的，工会可以依法申请仲裁、提起诉讼。"
     methods := [.literal]
     conclusion := "违约且侵权与履行争议经协商未果分别对应两种主张，不互加条件。"
     scopeNote := "只核本条明示条件，不推出可以绕过仲裁直接起诉。"
     externalFacts := ["工会身份、单位违约、相应职工劳动权益受侵害、履行争议、就同一事项协商未果（是否属履行争议另核）。"] },
   fun union breach injury dispute failed =>
     if union = .established then (breach.and injury, dispute.and failed)
     else (.undetermined, .undetermined)⟩

theorem collective_union_claims (b i d f : FactStatus) :
    let result := unionClaims.expected .established b i d f
    ((result.1 = .established ↔ b = .established ∧ i = .established) ∧
     (result.1 = .negated ↔ b = .negated ∨ i = .negated)) ∧
    ((result.2 = .established ↔ d = .established ∧ f = .established) ∧
     (result.2 = .negated ↔ d = .negated ∨ f = .negated)) := by
  constructor
  · cases b <;> cases i <;> simp [unionClaims] <;> decide
  · cases d <;> cases f <;> simp [unionClaims] <;> decide

theorem collective_actor_unverified (a b i d f : FactStatus) (h : a ≠ .established)
    (topic : Sum Subject FactStatus) :
    unionClaims.expected a b i d f = (.undetermined, .undetermined) ∧
    specialAgreement.expected a topic b i d f = .undetermined := by
  simp [unionClaims, specialAgreement, h]

example : unionClaims.expected .established .established .established .established .undetermined =
    (.established, .undetermined) := rfl

-- 按正文顺序锁定主引及全部辅引的条、款。
example :
    [forums.reading, draftReview.reading, representation.reading, subjects.reading,
      specialAgreement.reading, industries.reading, industryAgreement.reading, silence.reading,
      payFloors.reading, unionClaims.reading].map (fun r =>
        let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
        (pos r.source, r.supporting.map (fun s => pos s.source))) =
      [((51, "1"), []), ((51, "1"), []), ((51, "2"), []), ((52, "1"), []),
       ((52, "1"), [(51, "2")]), ((53, "1"), []), ((53, "1"), []), ((54, "1"), []),
       ((55, "1"), []), ((56, "1"), [])] := rfl

end CnLaw.Semantics.CollectiveAgreements.FormationAndEffect
