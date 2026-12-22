import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》公开发行的保荐、报送与发债限制
2019-12-28 修订公布，2020-03-01 施行。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212252/content.html

第10条查应聘保荐人，第11、13、16条另查实际依法聘请后的文件义务。
第15条只算偿息门槛，第17条另查两路禁令。每次查同一发行人的同一事项。
范围输入合并主体、发行场景和证据一致性，任一不符或不明均不作范围内判断。
-/

namespace CnLaw.Semantics.SecuritiesIssuance.PublicFinancing
open CnLaw CnLaw.Organization

@[legal_auxiliary "仅在范围确认时投影三值结果"] private def scopedValue
    (scope value : FactStatus) : FactStatus :=
  if scope = .established then value else .undetermined

/-- 第10条两种点名证券与其余证券。其他证券另核法定保荐制度。 -/
@[legal_model, legal_non_action] inductive Instrument where
  | stock | convertible | other
  deriving DecidableEq

@[legal_model] def instruments : LegalModel (List Instrument) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 10 "1"
       "发行人申请公开发行股票、可转换为股票的公司债券，依法采取承销方式的，或者公开发行法律、行政法规规定实行保荐制度的其他证券的"
     methods := [.literal]
     conclusion := "按证券种类分组，承销与其他证券的保荐依据分别判断。"
     scopeNote := "其他证券只表示种类，不能推定适用保荐。" },
    [.stock, .convertible, .other]⟩

@[legal_model] def instrumentTerms : LegalModel.EnumerationMapping instruments :=
  { entries := [("股票", [.stock]), ("可转换为股票的公司债券", [.convertible]),
                ("其他证券", [.other])] }

@[legal_model] def sponsorDuty :
    LegalModel (FactStatus → Option Instrument → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 10 "1"
       "发行人申请公开发行股票、可转换为股票的公司债券，依法采取承销方式的，或者公开发行法律、行政法规规定实行保荐制度的其他证券的，应当聘请证券公司担任保荐人。"
     methods := [.literal]
     conclusion := "前两类以依法承销为条件，其他证券按法律、行政法规是否规定保荐判断。"
     scopeNote := "仅查本款聘请证券公司的义务，证券类别不明时退回核实。"
     externalFacts := ["发行人及对应公开发行场景、种类、依法承销、其他证券法定保荐依据。"] },
    fun scope kind underwriting mandate => scopedValue scope (match kind with
      | some .stock | some .convertible => underwriting
      | some .other => mandate
      | none => .undetermined)⟩

theorem securities_sponsor_routes (u m : FactStatus) :
    sponsorDuty.expected .established (some .stock) u m = u ∧
    sponsorDuty.expected .established (some .convertible) u m = u ∧
    sponsorDuty.expected .established (some .other) u m = m := by exact ⟨rfl, rfl, rfl⟩

theorem securities_sponsor_unknown (s u m : FactStatus) :
    sponsorDuty.expected s none u m = .undetermined := by cases s <;> rfl

/-- 各项分别输出追加报送义务、应报而缺件。已报送不会消灭义务的触发依据。 -/
@[legal_model] def formationExtras :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      (FactStatus × FactStatus) × (FactStatus × FactStatus)) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 11 "2"
       "依照本法规定聘请保荐人的，还应当报送保荐人出具的发行保荐书。"
     supporting := [
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 11 "1" "设立股份有限公司公开发行股票",
         .relatedProvision, "限定设立发行。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 11 "3"
         "法律、行政法规规定设立公司必须报经批准的，还应当提交相应的批准文件。",
         .relatedProvision, "另核设立批准文件。"⟩]
     methods := [.literal]
     conclusion := "依法聘请和法定须批准分别触发两项文件义务。"
     scopeNote := "仅查设立发行的追加文件，不判断批准效力。"
     externalFacts := ["设立发行范围、依法聘请、保荐书已报、依法须批准、相应批准文件已交。"] },
    fun s hired letter approval document =>
      ((scopedValue s hired, scopedValue s (hired.and letter.not)),
       (scopedValue s approval, scopedValue s (approval.and document.not)))⟩

theorem securities_formation_files (h l a d : FactStatus) :
    formationExtras.expected .established h l a d =
      ((h, h.and l.not), (a, a.and d.not)) := rfl

/-- 两项追加材料至少缺一项的确证条件。未知是否须批准不会掩盖已查明的保荐书缺失。 -/
theorem securities_formation_omission (h l a d : FactStatus) :
    let files := formationExtras.expected .established h l a d
    files.1.2.or files.2.2 = .established ↔
      (h = .established ∧ l = .negated) ∨ (a = .established ∧ d = .negated) := by
  cases h <;> cases l <;> cases a <;> cases d <;> decide

example : formationExtras.expected .established .established .established .established .negated =
    ((.established, .negated), (.established, .established)) := rfl

/-- 保荐书与承销材料分别返回义务及缺件。承销机构名称和有关协议须同时报送。 -/
@[legal_model] def shareExtras :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      (FactStatus × FactStatus) × (FactStatus × FactStatus)) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 13 "2"
       "依照本法规定聘请保荐人的，还应当报送保荐人出具的发行保荐书。依照本法规定实行承销的，还应当报送承销机构名称及有关的协议。"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 13 "1" "公司公开发行新股",
       .relatedProvision, "限定公开发行新股。"⟩]
     methods := [.literal]
     conclusion := "承销材料任一缺失即可认定该组不齐，保荐书另查。"
     scopeNote := "不把应聘当作已聘，也不评价基础文件。"
     externalFacts := ["新股公开发行范围、依法聘请、保荐书已报、依法承销、机构名称已报、有关协议已报。"] },
    fun s h l u n a =>
      ((scopedValue s h, scopedValue s (h.and l.not)),
       (scopedValue s u, scopedValue s (u.and (n.and a).not)))⟩

theorem securities_share_files (h l u n a : FactStatus) :
    shareExtras.expected .established h l u n a =
      ((h, h.and l.not), (u, u.and (n.not.or a.not))) := by
  cases n <;> cases a <;> rfl

/-- 有聘请义务却未聘请时，承销材料仍可能缺件。 -/
theorem securities_underwriting_without_appointment (name : FactStatus) :
    sponsorDuty.expected .established (some .stock) .established .undetermined = .established ∧
    shareExtras.expected .established .negated .negated .established name .negated =
      ((.negated, .negated), (.established, .established)) := by
  cases name <;> exact ⟨rfl, rfl⟩

/-- 最近三个年度可分配利润均以有符号整数分输入。一年利息为非负整数分。 -/
@[legal_model] def interestCover :
    LegalModel (FactStatus → Option (Int × Int × Int) → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 15 "1.2"
       "（二）最近三年平均可分配利润足以支付公司债券一年的利息；"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 15 "1"
       "公开发行公司债券，应当符合下列条件：", .relatedProvision, "限定公开发债。"⟩]
     methods := [.literal]
     conclusion := "足以包括相等，三年合计与一年利息的三倍比较，避免均值舍入。"
     scopeNote := "仅查偿息条件，不判断全部发行条件。"
     externalFacts := ["公开发债范围、最近三个年度的可分配利润和一年应付利息，缺数待核。"] },
    fun s profits interest => scopedValue s (match profits, interest with
      | some (x,y,z), some i => if x + y + z ≥ 3 * (i : Int) then .established else .negated
      | _, _ => .undetermined)⟩

theorem securities_interest_exact (x y z : Int) (i : Nat) :
    (interestCover.expected .established (some (x,y,z)) (some i) = .established ↔
      (i : Int) + i + i ≤ x + y + z) ∧
    (interestCover.expected .established (some (x,y,z)) (some i) = .negated ↔
      x + y + z < (i : Int) + i + i) := by
  simp [interestCover, scopedValue]
  omega

theorem securities_interest_neighbors (x y : Int) (i : Nat) :
    let z := 3 * (i : Int) - x - y
    interestCover.expected .established (some (x,y,z-1)) (some i) = .negated ∧
    interestCover.expected .established (some (x,y,z)) (some i) = .established ∧
    interestCover.expected .established (some (x,y,z+1)) (some i) = .established := by
  simp [interestCover, scopedValue]
  omega

theorem securities_interest_missing (s : FactStatus) (p : Option (Int × Int × Int)) (i : Option Nat) :
    interestCover.expected s p i = .undetermined ↔
      s ≠ .established ∨ p = none ∨ i = none := by
  cases s <;> cases p <;> cases i <;> simp [interestCover, scopedValue]
  split <;> decide

/-- 第16条第1款。其他文件指有权机关规定的全部适用文件。 -/
@[legal_model, legal_non_action] inductive BondFile where
  | license | charter | offeringTerms | additional
  deriving DecidableEq

@[legal_model] def bondFiles : LegalModel (List BondFile) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 16 "1" "报送下列文件："
     supporting := [
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 16 "1.1" "（一）公司营业执照；",
         .relatedProvision, "第一项。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 16 "1.2" "（二）公司章程；",
         .relatedProvision, "第二项。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 16 "1.3" "（三）公司债券募集办法；",
         .relatedProvision, "第三项。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 16 "1.4"
         "（四）国务院授权的部门或者国务院证券监督管理机构规定的其他文件。",
         .relatedProvision, "第四项的范围随适用规定确定。"⟩]
     methods := [.literal]
     conclusion := "四项共同组成基础报送范围。"
     scopeNote := "只列文件类别，不识别具体受理机关。" },
    [.license, .charter, .offeringTerms, .additional]⟩

@[legal_model] def bondFileTerms : LegalModel.EnumerationMapping bondFiles :=
  { entries := [("公司营业执照", [.license]), ("公司章程", [.charter]),
                ("公司债券募集办法", [.offeringTerms]), ("其他文件", [.additional])] }

/-- 先查基础文件是否齐全，再独立列出保荐书义务及缺件。 -/
@[legal_model] def bondFiling :
    LegalModel (FactStatus → (BondFile → FactStatus) → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 16 "2"
       "依照本法规定聘请保荐人的，还应当报送保荐人出具的发行保荐书。"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 16 "1"
       "申请公开发行公司债券，应当向国务院授权的部门或者国务院证券监督管理机构报送下列文件：",
       .relatedProvision, "基础文件适用于申请公开发行公司债券。"⟩]
     methods := [.literal, .systematic]
     conclusion := "依法聘请后须追加保荐书，基础文件齐全不能代替保荐书。"
     scopeNote := "按向法定机关实际报送的文件核对，不判断注册结果。"
     externalFacts := ["申请范围、各类已报齐状态（确认无其他要求时第四项满足）、依法聘请、保荐书已报。"] },
    fun s filed h l =>
      (scopedValue s (FactStatus.all (bondFiles.expected.map filed)),
       scopedValue s h, scopedValue s (h.and l.not))⟩

theorem securities_bond_filing_components (f : BondFile → FactStatus) (h l : FactStatus) :
    bondFiling.expected .established f h l =
      ((f .license).and ((f .charter).and ((f .offeringTerms).and (f .additional))),
       h, h.and l.not) := by
  simp [bondFiling, scopedValue, bondFiles, FactStatus.all, FactStatus.and_established]

theorem securities_bond_base_complete (f : BondFile → FactStatus) (h l : FactStatus) :
    (bondFiling.expected .established f h l).1 = .established ↔
      ∀ k, f k = .established := by
  rw [securities_bond_filing_components]
  simp only [FactStatus.and_eq_established_iff]
  constructor
  · rintro ⟨a,b,c,d⟩ k
    cases k <;> assumption
  · exact fun H => ⟨H _, H _, H _, H _⟩

example : bondFiling.expected .established (fun _ => .established) .established .negated =
    (.established, .established, .established) := rfl

/-- 第17条按同一违约或延付事实核定是否仍在继续。列表合并已公开发行的公司债券与其他债务。
每项对应一个已查明事件的继续状态，疑似事件尚不能排除持续时也须列入未定项。
用途变更须独立核定违反本法，不附加继续状态。 -/
@[legal_model] def repeatBondBar :
    LegalModel (FactStatus → List FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 17 "1"
       "有下列情形之一的，不得再次公开发行公司债券："
     supporting := [
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 17 "1.1"
         "（一）对已公开发行的公司债券或者其他债务有违约或者延迟支付本息的事实，仍处于继续状态；",
         .relatedProvision, "逐事件核对持续性。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 17 "1.2"
         "（二）违反本法规定，改变公开发行公司债券所募资金的用途。",
         .relatedProvision, "违法变更用途独立成项。"⟩]
     methods := [.literal]
     conclusion := "任一事件仍在继续或违法变更用途即触发禁令。"
     scopeNote := "否定只排除本条两项，不能据此发行。"
     assumptions := ["空表表示核实无相关事件。调查未尽须加入未定项。"]
     externalFacts := ["再次公开发债范围、逐事件继续状态、违法变更先前公开发债所募资金用途。"] },
    fun s events misuse => scopedValue s (events.foldr FactStatus.or misuse)⟩

theorem securities_repeat_bond_barred (events : List FactStatus) (m : FactStatus) :
    repeatBondBar.expected .established events m = .established ↔
      .established ∈ events ∨ m = .established := by
  change events.foldr FactStatus.or m = .established ↔ _
  have yes (a b : FactStatus) : a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  induction events with
  | nil => simp
  | cons x xs ih => simp only [List.foldr_cons, yes, ih, List.mem_cons, or_assoc, eq_comm (a := x)]

theorem securities_repeat_bond_clear (events : List FactStatus) (m : FactStatus) :
    repeatBondBar.expected .established events m = .negated ↔
      (∀ e ∈ events, e = .negated) ∧ m = .negated := by
  change events.foldr FactStatus.or m = .negated ↔ _
  induction events with
  | nil => simp
  | cons x xs ih => simp [FactStatus.or_eq_negated_iff, ih, and_assoc]

/-- 偿息能力足够仍不能排除再次发行禁令。 -/
theorem securities_profit_cannot_cure (i : Nat) (es : List FactStatus) :
    interestCover.expected .established (some (i,i,i)) (some i) = .established ∧
    repeatBondBar.expected .established es .established = .established := by
  exact ⟨(securities_interest_exact _ _ _ _).1.mpr (by omega),
         (securities_repeat_bond_barred _ _).mpr (.inr rfl)⟩

/-- 范围不符、未核或资料相互矛盾时，所有输出均待核。 -/
theorem securities_scope_unconfirmed (s : FactStatus) (hs : s ≠ .established)
    (k : Option Instrument) (h l u n a : FactStatus) (f : BondFile → FactStatus)
    (es : List FactStatus) :
    sponsorDuty.expected s k u a = .undetermined ∧
    formationExtras.expected s h l u n =
      ((.undetermined,.undetermined),(.undetermined,.undetermined)) ∧
    shareExtras.expected s h l u n a =
      ((.undetermined,.undetermined),(.undetermined,.undetermined)) ∧
    bondFiling.expected s f h l = (.undetermined,.undetermined,.undetermined) ∧
    repeatBondBar.expected s es a = .undetermined := by
  simp [sponsorDuty, formationExtras, shareExtras, bondFiling, repeatBondBar, scopedValue, hs]

example : repeatBondBar.expected .established [.negated,.undetermined] .negated = .undetermined := rfl
example : repeatBondBar.expected .established [.undetermined,.established] .negated = .established := rfl

-- 按条文顺序锁定主引及各自的辅引。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [instruments.reading, sponsorDuty.reading, formationExtras.reading, shareExtras.reading,
     interestCover.reading, bondFiles.reading, bondFiling.reading, repeatBondBar.reading].map positions =
      [[(10,"1")], [(10,"1")], [(11,"2"),(11,"1"),(11,"3")], [(13,"2"),(13,"1")],
       [(15,"1.2"),(15,"1")], [(16,"1"),(16,"1.1"),(16,"1.2"),(16,"1.3"),(16,"1.4")],
       [(16,"2"),(16,"1")], [(17,"1"),(17,"1.1"),(17,"1.2")]] := rfl

end CnLaw.Semantics.SecuritiesIssuance.PublicFinancing
