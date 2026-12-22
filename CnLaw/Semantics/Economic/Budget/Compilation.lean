import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预算法》预算编制的完整性、独立性与衔接
2018-12-29 第二次修正并施行。第4、8条查漏项，第5条区分四类预算与三项衔接，
第9至11条分别检查基金项目、国有资本调入和社会保险分编。
https://jsca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_bd23a5e439e5447fb88b1d8bb98b9118.html

限同一年度、已核定归属的预算。每个事实按成立、否定、未核定输入，
证据冲突的事实留待核定。局部检查均不代替整份预算的合法性审查。
-/

namespace CnLaw.Semantics.Budget.Compilation
open CnLaw CnLaw.Organization

@[legal_auxiliary "把清单穷尽性证据并入逐项合取，缺少穷尽证明时追加未知项"]
private def checklist (certified : Bool) (xs : List FactStatus) : FactStatus :=
  (FactStatus.all xs).and (if certified then .established else .undetermined)

@[legal_auxiliary "任意三值合取的否定条件"]
private theorem failedAnd (x y : FactStatus) :
    x.and y = .negated ↔ x = .negated ∨ y = .negated := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "清单中存在否定项的通用判据"]
private theorem failedList (xs : List FactStatus) :
    FactStatus.all xs = .negated ↔ .negated ∈ xs := by
  induction xs with
  | nil => simp [FactStatus.all]
  | cons x xs ih => simp only [FactStatus.all, failedAnd, ih, List.mem_cons, eq_comm (a := x)]

@[legal_auxiliary "清单通过的通用判据"]
private theorem checklistPass (c : Bool) (xs : List FactStatus) :
    checklist c xs = .established ↔ c = true ∧ ∀ x ∈ xs, x = .established := by
  cases c <;> simp [checklist, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff]

@[legal_auxiliary "缺穷尽证明不能抵消已知漏项"]
private theorem checklistFail (c : Bool) (xs : List FactStatus) :
    checklist c xs = .negated ↔ .negated ∈ xs := by
  cases c <;> simp [checklist, failedAnd, failedList]

/-- 收入、支出各用一份清单，分别核定是否穷尽。 -/
@[legal_model] def governmentScope :
    LegalModel (Bool → List FactStatus → Bool → List FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 4 "2"
       "政府的全部收入和支出都应当纳入预算。"
     methods := [.literal]
     conclusion := "全部要求两侧均无漏项，任何一笔已知未纳入即不满足。"
     scopeNote := "只查政府收支纳入，不判科目和金额。"
     assumptions := ["布尔值只标记清单是否有穷尽证明，未获证明不能据此认定漏项。"]
     externalFacts := ["各笔政府收入、支出的纳入状态和两份清单的穷尽证明。"] },
   fun r xs s ys => (checklist r xs).and (checklist s ys)⟩

theorem budget_both_sides (r s : Bool) (xs ys : List FactStatus) :
    governmentScope.expected r xs s ys = .established ↔
      (r = true ∧ ∀ x ∈ xs, x = .established) ∧
      (s = true ∧ ∀ y ∈ ys, y = .established) := by
  simp only [governmentScope, FactStatus.and_eq_established_iff, checklistPass]

theorem budget_known_omission (r s : Bool) (xs ys : List FactStatus) :
    governmentScope.expected r xs s ys = .negated ↔
      .negated ∈ xs ∨ .negated ∈ ys := by
  simp only [governmentScope, failedAnd, checklistFail]

/-- 依次为一般公共、政府性基金、国有资本经营、社会保险基金预算。 -/
@[legal_model, legal_non_action] inductive Book where
  | general | fund | capital | insurance
  deriving DecidableEq

@[legal_model] def separateBooks : LegalModel (List Book) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 5 "2"
       "一般公共预算、政府性基金预算、国有资本经营预算、社会保险基金预算应当保持完整、独立。"
     methods := [.literal]
     conclusion := "四类各自负有完整和独立两项要求。"
     scopeNote := "限定第一句的核查对象。" },
   [.general, .fund, .capital, .insurance]⟩

@[legal_model] def separateTerms : LegalModel.EnumerationMapping separateBooks where
  entries := [("一般公共预算", [.general]), ("政府性基金预算", [.fund]),
    ("国有资本经营预算", [.capital]), ("社会保险基金预算", [.insurance])]

@[legal_model] def linkedBooks : LegalModel (List Book) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 5 "2"
       "政府性基金预算、国有资本经营预算、社会保险基金预算应当与一般公共预算相衔接。"
     methods := [.literal]
     conclusion := "与字之前三类为衔接主体，一般公共预算是共同对象。"
     scopeNote := "不要求一般公共预算与自身衔接。" },
   [.fund, .capital, .insurance]⟩

@[legal_model] def linkedTerms : LegalModel.EnumerationMapping linkedBooks where
  entries := [("政府性基金预算", [.fund]), ("国有资本经营预算", [.capital]),
    ("社会保险基金预算", [.insurance])]

/-- 分列完整且独立、与一般公共预算衔接两项汇总结果。 -/
@[legal_model] def bookReview :
    LegalModel ((Book → FactStatus) → (Book → FactStatus) → (Book → FactStatus) →
      FactStatus × FactStatus) :=
  ⟨{ source := separateBooks.reading.source
     supporting := [⟨linkedBooks.reading.source, .relatedProvision, "同款第二句另列衔接主体。"⟩]
     methods := [.literal]
     conclusion := "各类逐一检查完整及独立，衔接另查，不能以一项替代另一项。"
     scopeNote := "只在第二句列出的主体上查询衔接。"
     externalFacts := ["各类预算完整性、独立性及与一般公共预算衔接的核定结果。"] },
   fun complete independent linked =>
     (FactStatus.all (separateBooks.expected.map fun b => (complete b).and (independent b)),
      FactStatus.all (linkedBooks.expected.map linked))⟩

theorem budget_four_books (c i l : Book → FactStatus) :
    ((bookReview.expected c i l).1 = .established ↔
      ∀ b, c b = .established ∧ i b = .established) ∧
    ((bookReview.expected c i l).1 = .negated ↔
      ∃ b, c b = .negated ∨ i b = .negated) := by
  simp only [bookReview, FactStatus.all_eq_established_iff, failedList,
    List.mem_map, failedAnd]
  have every (b : Book) : b ∈ separateBooks.expected := by cases b <;> decide
  simp [every, FactStatus.and_eq_established_iff]

theorem budget_three_links (c i l : Book → FactStatus) :
    ((bookReview.expected c i l).2 = .established ↔
      ∀ b, b ≠ .general → l b = .established) ∧
    ((bookReview.expected c i l).2 = .negated ↔
      ∃ b, b ≠ .general ∧ l b = .negated) := by
  have other (b : Book) : b ∈ linkedBooks.expected ↔ b ≠ .general := by cases b <;> decide
  simp only [bookReview, FactStatus.all_eq_established_iff, failedList,
    List.mem_map, other]
  simp

@[legal_model] def departmentScope : LegalModel (FactStatus → Bool → List FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 8 "1"
       "各部门预算由本部门及其所属各单位预算组成。"
     methods := [.literal]
     conclusion := "本部门预算和每一所属单位预算须同时纳入。"
     scopeNote := "仅查组成部分是否齐备，不判其他资金归属。"
     assumptions := ["无所属单位须有穷尽证明，不能从空清单推知。"]
     externalFacts := ["本部门预算是否纳入、所属单位清单有无穷尽证明、各单位预算是否纳入。"] },
   fun own certified units => own.and (checklist certified units)⟩

theorem budget_unit_roster (o : FactStatus) (c : Bool) (us : List FactStatus) :
    (departmentScope.expected o c us = .established ↔
      o = .established ∧ c = true ∧ ∀ u ∈ us, u = .established) ∧
    (departmentScope.expected o c us = .negated ↔ o = .negated ∨ .negated ∈ us) := by
  simp only [departmentScope, FactStatus.and_eq_established_iff, checklistPass,
    failedAnd, checklistFail, iff_self, and_self]

theorem budget_empty_roster (o : FactStatus) :
    departmentScope.expected o true [] = o ∧
    (departmentScope.expected o false [] = .undetermined ↔ o ≠ .negated) := by
  cases o <;> decide

/-- 前项查两笔是否跨基金项目混编，后项查所审项目的编制依据及以收定支。 -/
@[legal_model] def fundReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 9 "2"
       "政府性基金预算应当根据基金项目收入情况和实际支出需要，按基金项目编制，做到以收定支。"
     methods := [.literal]
     conclusion := "项目不同且未区分编制即有混编。收入情况和实际需要都须考虑，另查以收定支。"
     scopeNote := "混编指编制时抹去项目区分，不包括保留分项的汇总。只查所选记录对和所审项目。"
     externalFacts := ["两笔所属项目是否不同、是否不分项合编。","所审项目是否依据收入情况、依据实际需要、做到以收定支。"] },
   fun different pooled revenue need constrained =>
     (different.and pooled, FactStatus.all [revenue, need, constrained])⟩

theorem budget_fund_pooling (d p r n k : FactStatus) :
    ((fundReview.expected d p r n k).1 = .established ↔ d = .established ∧ p = .established) ∧
    ((fundReview.expected d p r n k).1 = .negated ↔ d = .negated ∨ p = .negated) := by
  exact ⟨FactStatus.and_eq_established_iff d p, failedAnd d p⟩

theorem budget_fund_bases (d p r n k : FactStatus) :
    ((fundReview.expected d p r n k).2 = .established ↔
      r = .established ∧ n = .established ∧ k = .established) ∧
    ((fundReview.expected d p r n k).2 = .negated ↔
      r = .negated ∨ n = .negated ∨ k = .negated) := by
  simp only [fundReview]
  cases r <;> cases n <;> cases k <;> decide

/-- 核对编制原则、赤字列示和调入安排，均针对同一草案。 -/
@[legal_model] def capitalReview : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 10 "2"
       "国有资本经营预算应当按照收支平衡的原则编制，不列赤字，并安排资金调入一般公共预算。"
     methods := [.literal]
     conclusion := "列赤字是反向条件，没有列赤字仍须核对平衡原则和调入安排。"
     scopeNote := "调入按预算安排核查，不以实际划款替代，不设比例。"
     externalFacts := ["是否按平衡原则编制、是否列赤字、是否安排资金调入一般公共预算。"] },
   fun balanced deficit transfer => FactStatus.all [balanced, deficit.not, transfer]⟩

theorem budget_capital_requirements (b d t : FactStatus) :
    (capitalReview.expected b d t = .established ↔
      b = .established ∧ d = .negated ∧ t = .established) ∧
    (capitalReview.expected b d t = .negated ↔
      b = .negated ∨ d = .established ∨ t = .negated) := by
  cases b <;> cases d <;> cases t <;> decide

/-- 首项查两笔社保记录有无混编，次项查未混编且预算平衡。 -/
@[legal_model] def insuranceReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 11 "2"
       "社会保险基金预算应当按照统筹层次和社会保险项目分别编制，做到收支平衡。"
     methods := [.literal]
     conclusion := "分别编制须保留两个维度，任一不同而不加区分即有混编。另核平衡，不以平衡抵消混编。"
     scopeNote := "第二项只查所审预算平衡且所查两笔没有混编，不推出其他记录合规。"
     externalFacts := ["统筹层次是否不同、项目是否不同、是否不加区分合编、所审预算是否平衡。"] },
   fun level project pooled balance =>
     let mixed := (level.or project).and pooled
     (mixed, mixed.not.and balance)⟩

theorem budget_insurance_dimensions (l j p b : FactStatus) :
    ((insuranceReview.expected l j p b).1 = .established ↔
      (l = .established ∨ j = .established) ∧ p = .established) ∧
    ((insuranceReview.expected l j p b).1 = .negated ↔
      (l = .negated ∧ j = .negated) ∨ p = .negated) := by
  simp only [insuranceReview, FactStatus.and_eq_established_iff, failedAnd,
    FactStatus.or_eq_negated_iff]
  cases l <;> cases j <;> cases p <;> decide

theorem budget_insurance_joint (l j p b : FactStatus) :
    ((insuranceReview.expected l j p b).2 = .established ↔
      ((l = .negated ∧ j = .negated) ∨ p = .negated) ∧ b = .established) ∧
    ((insuranceReview.expected l j p b).2 = .negated ↔
      ((l = .established ∨ j = .established) ∧ p = .established) ∨ b = .negated) := by
  cases l <;> cases j <;> cases p <;> cases b <;> decide

/-- 同一项目内合编，社保还要看统筹层次。政府性基金的项目检查没有这一维度。 -/
theorem budget_same_project_contrast (l r n k b : FactStatus) :
    (fundReview.expected .negated .established r n k).1 = .negated ∧
    (insuranceReview.expected l .negated .established b).1 = l := by
  cases l <;> exact ⟨rfl, rfl⟩

-- 不掌握收支全集和确认没有收支的结果不同。
example : governmentScope.expected false [] true [] = .undetermined ∧
    governmentScope.expected true [] true [] = .established := by decide

-- 即使四类完整、独立，某一类衔接未核也不能判定全部衔接。
example : bookReview.expected (fun _ => .established) (fun _ => .established)
    (fun b => if b = .capital then .undetermined else .established) =
      (.established, .undetermined) := by decide

example : fundReview.expected .established .established .established .established .established =
    (.established, .established) := by decide

example : capitalReview.expected .established .negated .undetermined = .undetermined ∧
    capitalReview.expected .established .negated .negated = .negated := by decide

example : insuranceReview.expected .established .undetermined .established .established =
    (.established, .negated) := by decide

-- 锁定各主引及其辅助依据的条、款和顺序。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let locate := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (pos r.source, r.supporting.map fun e => pos e.source)
    [locate governmentScope.reading, locate separateBooks.reading, locate linkedBooks.reading,
     locate bookReview.reading, locate departmentScope.reading, locate fundReview.reading,
     locate capitalReview.reading, locate insuranceReview.reading] =
    [((4,"2"), []), ((5,"2"), []), ((5,"2"), []), ((5,"2"), [(5,"2")]),
     ((8,"1"), []), ((9,"2"), []), ((10,"2"), []), ((11,"2"), [])] := rfl

end CnLaw.Semantics.Budget.Compilation
