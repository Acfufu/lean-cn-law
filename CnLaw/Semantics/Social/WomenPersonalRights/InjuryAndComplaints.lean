import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国妇女权益保障法》人身与人格侵害及投诉处理
2022-10-30 修订，2023-01-01 施行。第17、19、20、22、23、28条节选。
https://wb.flk.npc.gov.cn/flfg/PDF/7beea84685184f02979044b09caf7844.pdf

先核申诉等事项，再核侵害行为、性骚扰投诉处理及肖像使用例外。
每次针对同一妇女和同一事项。证据待核或冲突的单项事实记为未决。
否定只针对所问的触发条件或缺项，不能推出免责或其他行为合法。
-/

namespace CnLaw.Semantics.Social.WomenPersonalRights.InjuryAndComplaints
open CnLaw CnLaw.Organization FactStatus

@[legal_auxiliary "对任意有限列表按三值析取汇总逐项证据"]
private def anyOf {α : Type} (xs : List α) (f : α → FactStatus) : FactStatus :=
  xs.foldr (fun x acc => (f x).or acc) negated

@[legal_auxiliary "三值析取成立的真值表"]
private theorem orYes (x y : FactStatus) :
    x.or y = established ↔ x = established ∨ y = established := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "三值合取否定的真值表"]
private theorem andNo (x y : FactStatus) :
    x.and y = negated ↔ x = negated ∨ y = negated := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "有限列表三值析取的肯定和否定条件"]
private theorem anySpec {α : Type} (xs : List α) (f : α → FactStatus) :
    (anyOf xs f = established ↔ ∃ x ∈ xs, f x = established) ∧
    (anyOf xs f = negated ↔ ∀ x ∈ xs, f x = negated) := by
  induction xs with
  | nil => simp [anyOf]
  | cons x xs ih =>
    change ((f x).or (anyOf xs f) = established ↔ _) ∧
      ((f x).or (anyOf xs f) = negated ↔ _)
    simp [orYes, or_eq_negated_iff, ih.1, ih.2]

/-- 涉及侵害妇女权益的三种事项均可单独触发处理要求。 -/
@[legal_model, legal_non_action] inductive Filing where
  | appeal | accusation | report
  deriving DecidableEq

@[legal_model] def filings : LegalModel (List Filing) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 17 "1" "申诉、控告和检举"
     methods := [.literal]
     conclusion := "涉及侵害妇女权益的三种事项均可单独触发处理要求。"
     scopeNote := "仅列本分句明示的类别，归类须结合事实。" },
   [.appeal, .accusation, .report]⟩

@[legal_model] def filingsTerms : LegalModel.EnumerationMapping filings where
  entries := [("申诉", [.appeal]),
    ("控告", [.accusation]),
    ("检举", [.report])]

/-- 组织与个人均受干预禁令约束。 -/
@[legal_model, legal_non_action] inductive Intervenor where
  | organization | person
  deriving DecidableEq

@[legal_model] def intervenors : LegalModel (List Intervenor) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 17 "1" "任何组织和个人"
     methods := [.literal]
     conclusion := "组织与个人均受干预禁令约束。"
     scopeNote := "仅列本分句明示的类别，归类须结合事实。" },
   [.organization, .person]⟩

@[legal_model] def intervenorsTerms : LegalModel.EnumerationMapping intervenors where
  entries := [("组织", [.organization]),
    ("个人", [.person])]

/-- 分别核对有关部门的处理义务、处理缺项、任何组织或个人的干预。 -/
@[legal_model] def petition :
    LegalModel ((Filing → FactStatus) → FactStatus → FactStatus → FactStatus →
      (Intervenor → FactStatus) → (Intervenor → FactStatus) → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 17 "1"
        "对于有关侵害妇女权益的申诉、控告和检举，有关部门应当查清事实，负责处理，任何组织和个人不得压制或者打击报复。"
     methods := [.literal]
     conclusion := "部门须查清事实并负责处理。压制或打击报复的禁令不以行为人是有关部门为限。"
     scopeNote := "按事项性质核对，不附加正式受理要求。未确认属有关部门时前两问未决，第三问仍核任何组织和个人。"
     externalFacts := ["所涉事项是否属于各类侵权申诉、控告或检举、被核部门是否有关、是否查清和处理、各类主体是否压制或打击报复。"] },
   fun forms relevant investigated handled suppressed retaliated =>
     let matter := anyOf filings.expected forms
     let interference := anyOf intervenors.expected (fun k => (suppressed k).or (retaliated k))
     if relevant = established then
       (matter, matter.and (investigated.and handled).not, matter.and interference)
     else (undetermined, undetermined, matter.and interference)⟩

theorem petition_filing_trigger (f : Filing → FactStatus) (i h : FactStatus) (s r : Intervenor → FactStatus) :
    ((petition.expected f established i h s r).1 = established ↔ ∃ k, f k = established) ∧
    ((petition.expected f established i h s r).1 = negated ↔ ∀ k, f k = negated) := by
  have mem : ∀ k : Filing, k ∈ filings.expected := by intro k; cases k <;> decide
  change (anyOf filings.expected f = established ↔ _) ∧ (anyOf filings.expected f = negated ↔ _)
  simp [(anySpec filings.expected f).1, (anySpec filings.expected f).2, mem]

theorem petition_response_components (f : Filing → FactStatus) (d i h : FactStatus)
    (s r : Intervenor → FactStatus) :
    let trigger := (f .appeal).or ((f .accusation).or (f .report))
    let interference := ((s .organization).or (r .organization)).or ((s .person).or (r .person))
    petition.expected f d i h s r =
      (if d = established then trigger else undetermined,
       if d = established then trigger.and (i.not.or h.not) else undetermined,
       trigger.and interference) := by
  have neutral (a : FactStatus) : a.or negated = a := by cases a <;> rfl
  have missing : (i.and h).not = i.not.or h.not := by cases i <;> cases h <;> rfl
  cases d <;> simp [petition, filings, intervenors, anyOf, neutral, missing]

/-- 即便有关部门已履行两项要求，个人报复仍可单独命中禁令。 -/
example : petition.expected (fun k => ofBool (decide (k = .report))) established
    established established (fun _ => negated) (fun k => ofBool (decide (k = .person))) =
      (established, negated, established) := rfl

/-- 自由被剥夺或受限制均属本句列举的后果。 -/
@[legal_model, legal_non_action] inductive LibertyEffect where
  | deprivation | restriction
  deriving DecidableEq

@[legal_model] def effects : LegalModel (List LibertyEffect) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 19 "1" "剥夺或者限制"
     methods := [.literal]
     conclusion := "自由被剥夺或受限制均属本句列举的后果。"
     scopeNote := "仅列本分句明示的类别，归类须结合事实。" },
   [.deprivation, .restriction]⟩

@[legal_model] def effectsTerms : LegalModel.EnumerationMapping effects where
  entries := [("剥夺", [.deprivation]),
    ("限制", [.restriction])]

/-- 第19条首项合并两类自由侵害，次项独立核对非法搜身。 -/
@[legal_model] def liberty :
    LegalModel (FactStatus → FactStatus → (LibertyEffect → FactStatus) → FactStatus →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 19 "1"
        "禁止非法拘禁和以其他非法手段剥夺或者限制妇女的人身自由；禁止非法搜查妇女的身体。"
     methods := [.literal]
     conclusion := "非法拘禁独立成立。其他非法手段须造成剥夺或限制之一。搜身另查其非法性。"
     scopeNote := "只核对针对妇女的行为，不从搜身推定拘禁。"
     externalFacts := ["非法拘禁、其他手段的非法性及其剥夺或限制效果、是否实际搜身、该种搜查手段在本案条件下是否非法。"] },
   fun detention illicit effect search unlawful =>
     (detention.or (illicit.and (anyOf effects.expected effect)), search.and unlawful)⟩

theorem liberty_interference_conditions (d i s u : FactStatus) (f : LibertyEffect → FactStatus) :
    ((liberty.expected d i f s u).1 = established ↔
      d = established ∨ i = established ∧ (f .deprivation = established ∨ f .restriction = established)) ∧
    ((liberty.expected d i f s u).1 = negated ↔
      d = negated ∧ (i = negated ∨ f .deprivation = negated ∧ f .restriction = negated)) := by
  simp [liberty, effects, anyOf, orYes, and_eq_established_iff, or_eq_negated_iff, andNo]

theorem liberty_search_independent (d i s u : FactStatus) (f : LibertyEffect → FactStatus) :
    ((liberty.expected d i f s u).2 = established ↔ s = established ∧ u = established) ∧
    ((liberty.expected d i f s u).2 = negated ↔ s = negated ∨ u = negated) :=
  ⟨and_eq_established_iff s u, andNo s u⟩

example : liberty.expected negated established
    (fun k => ofBool (decide (k = .restriction))) established undetermined =
      (established, undetermined) := rfl

/-- 侮辱与诽谤是例示，其他方式须另核。 -/
@[legal_model, legal_non_action] inductive DignityMeans where
  | insult | defamation
  deriving DecidableEq

@[legal_model] def dignityMeans : LegalModel (List DignityMeans) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 20 "1" "侮辱、诽谤等方式"
     methods := [.literal]
     conclusion := "侮辱与诽谤是例示，其他方式须另核。"
     scopeNote := "仅列本分句明示的类别，归类须结合事实。" },
   [.insult, .defamation]⟩

@[legal_model] def dignityMeansTerms : LegalModel.EnumerationMapping dignityMeans where
  entries := [("侮辱", [.insult]),
    ("诽谤", [.defamation])]

@[legal_model] def dignity :
    LegalModel ((DignityMeans → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 20 "1"
        "禁止用侮辱、诽谤等方式损害妇女的人格尊严。"
     methods := [.literal]
     conclusion := "方式范围开放，仍须核对该行为是否损害妇女人格尊严。"
     scopeNote := "其他方式须经外部判断属于本句范围，不以主观不悦直接代入损害。"
     externalFacts := ["同一行为的方式、该行为所致人格尊严损害。"] },
   fun means other harm => ((anyOf dignityMeans.expected means).or other).and harm⟩

theorem dignity_injury_conditions (f : DignityMeans → FactStatus) (o h : FactStatus) :
    (dignity.expected f o h = established ↔
      (f .insult = established ∨ f .defamation = established ∨ o = established) ∧ h = established) ∧
    (dignity.expected f o h = negated ↔
      (f .insult = negated ∧ f .defamation = negated ∧ o = negated) ∨ h = negated) := by
  simp [dignity, dignityMeans, anyOf, orYes, and_eq_established_iff, or_eq_negated_iff,
    andNo, or_assoc, and_assoc]

theorem dignity_other_means (o : FactStatus) :
    dignity.expected (fun _ => negated) o established = o := by cases o <;> rfl

/-- 被拐卖或被绑架任一身份事实即足。 -/
@[legal_model, legal_non_action] inductive VictimStatus where
  | trafficked | abducted
  deriving DecidableEq

@[legal_model] def victimGrounds : LegalModel (List VictimStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 22 "1" "被拐卖、绑架的妇女"
     methods := [.literal]
     conclusion := "被拐卖或被绑架任一身份事实即足。"
     scopeNote := "仅列本分句明示的类别，归类须结合事实。" },
   [.trafficked, .abducted]⟩

@[legal_model] def victimGroundsTerms : LegalModel.EnumerationMapping victimGrounds where
  entries := [("被拐卖", [.trafficked]),
    ("绑架", [.abducted])]

@[legal_model] def rescue :
    LegalModel ((VictimStatus → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 22 "1"
        "禁止收买被拐卖、绑架的妇女；禁止阻碍解救被拐卖、绑架的妇女。"
     methods := [.literal]
     conclusion := "两项禁令共享受害情形。阻碍解救不以行为人收买妇女为条件。"
     scopeNote := "限收买和阻碍解救，不认定犯罪构成。"
     externalFacts := ["同一妇女被拐卖或绑架，以及针对她的收买、阻碍解救事实。"] },
   fun victim purchase obstruct =>
     let covered := anyOf victimGrounds.expected victim
     (covered.and purchase, covered.and obstruct)⟩

theorem trafficking_rescue_branches (v : VictimStatus → FactStatus) (p b : FactStatus) :
    rescue.expected v p b =
      (((v .trafficked).and p).or ((v .abducted).and p),
       ((v .trafficked).and b).or ((v .abducted).and b)) := by
  let x := v .trafficked
  let y := v .abducted
  change (((x.or (y.or negated)).and p), (x.or (y.or negated)).and b) =
    ((x.and p).or (y.and p), (x.and b).or (y.and b))
  generalize x = a, y = c
  cases a <;> cases c <;> cases p <;> cases b <;> rfl

theorem rescue_obstruction_without_purchase (t : FactStatus) :
    rescue.expected (fun k => if k = .abducted then established else t) negated established =
      (negated, established) := by cases t <;> rfl

/-- 按同一接收者是否属于有关单位或国家机关核对职责。 -/
@[legal_model, legal_non_action] inductive Recipient where
  | unit | organ
  deriving DecidableEq

@[legal_model] def recipients : LegalModel (List Recipient) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 23 "2" "有关单位和国家机关"
     methods := [.literal]
     conclusion := "按同一接收者是否属于有关单位或国家机关核对职责。"
     scopeNote := "仅列本分句明示的类别，归类须结合事实。" },
   [.unit, .organ]⟩

@[legal_model] def recipientsTerms : LegalModel.EnumerationMapping recipients where
  entries := [("有关单位", [.unit]),
    ("国家机关", [.organ])]

/-- 单凭主体和收件事实判断义务，不以履行记录反推收到投诉。 -/
@[legal_model] def receiptDuty : LegalModel ((Recipient → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 23 "2"
        "接到投诉的有关单位和国家机关应当及时处理，并书面告知处理结果。"
     methods := [.literal]
     conclusion := "主体已核定时，接到本款投诉即触发两项义务。"
     scopeNote := "仅问法定触发条件，主体不符或未核时未决。"
     externalFacts := ["接收者身份和接诉事实。"] },
   fun role received =>
     if anyOf recipients.expected role = established then received else undetermined⟩

theorem harassment_receipt_trigger (f : Recipient → FactStatus) (r : FactStatus) :
    receiptDuty.expected f r =
      if f .unit = established ∨ f .organ = established then r else undetermined := by
  simp [receiptDuty, recipients, anyOf, orYes]

/-- 三项依次是接诉义务触发、及时处理缺项、书面告知处理结果缺项。 -/
@[legal_model] def complaint :
    LegalModel ((Recipient → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 23 "2"
        "接到投诉的有关单位和国家机关应当及时处理，并书面告知处理结果。"
     methods := [.literal]
     conclusion := "接到本款投诉即负两项义务，无须先认定性骚扰成立。及时处理与书面告知分别核查。"
     scopeNote := "只核本款接诉方，主体不符或未核时不作判断。缺项在可以评价履行时核定。"
     assumptions := ["履行记录仅指对这次投诉的回应。否认收件却确认有回应时，整组记录待核。"]
     externalFacts := ["主体归类、收到本款投诉、是否及时处理、是否书面告知处理结果。"] },
   fun role received timely written =>
     let trigger := receiptDuty.expected role received
     if trigger = negated ∧ timely.or written = established then
       (undetermined, undetermined, undetermined)
     else if anyOf recipients.expected role = established then
       (trigger, trigger.and timely.not, trigger.and written.not)
     else (undetermined, undetermined, undetermined)⟩

theorem harassment_receipt_duties (f : Recipient → FactStatus) (r t w : FactStatus) :
    complaint.expected f r t w =
      if (f .unit = established ∨ f .organ = established) ∧
          ¬ (r = negated ∧ (t = established ∨ w = established)) then
        (r, t.not.and r, w.not.and r)
      else (undetermined, undetermined, undetermined) := by
  have comm (a b : FactStatus) : a.and b = b.and a := by cases a <;> cases b <;> rfl
  by_cases h : f .unit = established ∨ f .organ = established
  · simp [complaint, harassment_receipt_trigger, recipients, anyOf, orYes, h, comm r]
    cases r <;> cases t <;> cases w <;> decide
  · simp [complaint, harassment_receipt_trigger, recipients, anyOf, orYes, h]

theorem harassment_inconsistent_receipt (f : Recipient → FactStatus) (t w : FactStatus)
    (h : t = established ∨ w = established) :
    complaint.expected f negated t w = (undetermined, undetermined, undetermined) := by
  rw [harassment_receipt_duties]
  simp [h]

theorem harassment_written_result (u t : FactStatus) :
    complaint.expected (fun k => if k = .organ then established else u) established t negated =
      (established, t.not, established) := by cases u <;> cases t <;> rfl

example : complaint.expected (fun _ => established) undetermined negated negated =
    (undetermined, undetermined, undetermined) := rfl

example : complaint.expected (fun _ => negated) established negated negated =
    (undetermined, undetermined, undetermined) := rfl

/-- 九种形式均能进入审查，“等”保留其他形式。 -/
@[legal_model, legal_non_action] inductive Medium where
  | ad | mark | window | paper | journal | book | audiovisual | electronic | network
  deriving DecidableEq

@[legal_model] def media : LegalModel (List Medium) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 28 "3" "广告、商标、展览橱窗、报纸、期刊、图书、音像制品、电子出版物、网络等形式"
     methods := [.literal]
     conclusion := "九种形式均能进入审查，“等”保留其他形式。"
     scopeNote := "仅列本分句明示的类别，归类须结合事实。" },
   [.ad, .mark, .window, .paper, .journal, .book, .audiovisual, .electronic, .network]⟩

@[legal_model] def mediaTerms : LegalModel.EnumerationMapping media where
  entries := [("广告", [.ad]),
    ("商标", [.mark]),
    ("展览橱窗", [.window]),
    ("报纸", [.paper]),
    ("期刊", [.journal]),
    ("图书", [.book]),
    ("音像制品", [.audiovisual]),
    ("电子出版物", [.electronic]),
    ("网络", [.network])]

/-- 各形式的事实指实际以该形式使用该妇女肖像。例外须适用于这次使用。 -/
@[legal_model] def portrait :
    LegalModel ((Medium → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 28 "3"
        "未经本人同意，不得通过广告、商标、展览橱窗、报纸、期刊、图书、音像制品、电子出版物、网络等形式使用妇女肖像，但法律另有规定的除外。"
     methods := [.literal]
     conclusion := "使用行为、未经本人同意且无法律另有规定时命中本句禁令。"
     scopeNote := "其他形式须属本句范围。另有规定仅排除本句一般判断，不推定使用合法。"
     externalFacts := ["各形式的肖像使用、本人有效同意、适用于本次使用的法律例外。"] },
   fun used other consent exception =>
     ((anyOf media.expected used).or other).and (consent.or exception).not⟩

theorem portrait_use_conditions (f : Medium → FactStatus) (o c e : FactStatus) :
    (portrait.expected f o c e = established ↔
      ((∃ k, f k = established) ∨ o = established) ∧ c = negated ∧ e = negated) ∧
    (portrait.expected f o c e = negated ↔
      ((∀ k, f k = negated) ∧ o = negated) ∨ c = established ∨ e = established) := by
  have mem : ∀ k : Medium, k ∈ media.expected := by intro k; cases k <;> decide
  have n (x : FactStatus) : (x.not = established ↔ x = negated) ∧
      (x.not = negated ↔ x = established) := by cases x <;> decide
  simp [portrait, andNo, and_eq_established_iff, orYes, or_eq_negated_iff,
    (anySpec media.expected f).1, (anySpec media.expected f).2, mem,
    (n (c.or e)).1, (n (c.or e)).2]

theorem portrait_exception_pending (k : Medium) (o : FactStatus) :
    portrait.expected (fun m => ofBool (decide (m = k))) o negated undetermined =
      undetermined := by
  cases k <;> cases o <;> rfl

example : portrait.expected (fun _ => negated) established negated negated = established := rfl

-- 主法源按条款顺序锁定，所有模型均无辅助引文。
example :
    [filings.reading, intervenors.reading, petition.reading, effects.reading, liberty.reading,
      dignityMeans.reading, dignity.reading,
      victimGrounds.reading, rescue.reading, recipients.reading, receiptDuty.reading, complaint.reading, media.reading,
      portrait.reading].map (fun r =>
        ((r.source.provision.article, r.source.provision.paragraph),
          r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((17,"1"), []), ((17,"1"), []), ((17,"1"), []), ((19,"1"), []), ((19,"1"), []),
     ((20,"1"), []), ((20,"1"), []),
     ((22,"1"), []), ((22,"1"), []), ((23,"2"), []), ((23,"2"), []),
     ((23,"2"), []), ((28,"3"), []), ((28,"3"), [])] := rfl

end CnLaw.Semantics.Social.WomenPersonalRights.InjuryAndComplaints
