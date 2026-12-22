import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》证券承销的签约、销售与期限
2019-12-28 修订公布，2020-03-01 施行。第26至31条选定分句。
先分开核对发行人签约义务和选任权，再查协议内容、销售处置、承销团和日数。
事实按同一次发行、同一时点核定。主体不符或未核时不作该主体的法律判断。
否定限于所问条件，不推出免责、许可或协议无效。
-/

namespace CnLaw.Semantics.SecuritiesUnderwriting.Placement
open CnLaw CnLaw.Organization

/-- 第26条第1款。依次输入发行人身份、对象不特定、法律或行政法规要求证券公司承销。 -/
@[legal_model] def mustContract : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 26 "1"
       "发行人向不特定对象发行的证券，法律、行政法规规定应当由证券公司承销的，发行人应当同证券公司签订承销协议。"
     methods := [.literal]
     conclusion := "对象不特定与法定承销要求须同时成立，方触发本句签约义务。"
     scopeNote := "不判断是否已经签约。"
     externalFacts := ["主体和发行对象、适用于该证券的法律或行政法规要求。"] },
   fun issuer unspecified mandatory =>
     if issuer = .established then unspecified.and mandatory else .undetermined⟩

theorem underwriting_contract_trigger (i u m : FactStatus) :
    (mustContract.expected i u m = .established ↔
      i = .established ∧ u = .established ∧ m = .established) ∧
    (mustContract.expected i u m = .negated ↔
      i = .established ∧ (u = .negated ∨ m = .negated)) := by
  cases i <;> cases u <;> cases m <;> decide

/-- 第27条。合并查验同一发行人的签约义务与依法自主选任权，公开发行性质另行核定。 -/
@[legal_model] def issuerPosition :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 27 "1"
       "公开发行证券的发行人有权依法自主选择承销的证券公司。"
     supporting := [⟨mustContract.reading.source, .relatedProvision, "比较同一发行人的签约义务。"⟩]
     methods := [.literal, .systematic]
     conclusion := "公开发行中的自主选任权不以强制承销为前提，强制签约也不指定具体证券公司。"
     assumptions := ["不特定对象已确认却又明确否定公开发行时，合并判断退回核实。"]
     externalFacts := ["发行人身份、公开发行性质、对象是否不特定、法定承销要求。"]
     scopeNote := "不推定具体证券公司具备资格，不从对象范围重新认定公开发行。" },
   fun issuer publicOffer unspecified mandatory =>
     if issuer = .established then
       if unspecified = .established ∧ publicOffer = .negated then (.undetermined, .undetermined)
       else (mustContract.expected issuer unspecified mandatory, publicOffer)
     else (.undetermined, .undetermined)⟩

/-- 公开发行中，选任权可以与签约义务并存，也可在本句义务未触发时成立。 -/
theorem underwriting_public_choice (u m : FactStatus) :
    issuerPosition.expected .established .established u m = (u.and m, .established) := by
  cases u <;> cases m <;> rfl

theorem underwriting_issuer_guard (i p u m : FactStatus) :
    issuerPosition.expected i p u m =
      (if i ≠ .established ∨ (p = .negated ∧ u = .established) then
        (.undetermined, .undetermined)
       else (u.and m, p)) := by
  cases i <;> cases p <;> cases u <;> cases m <;> decide

/-- 第28条按项核对。每项内部须已核实全部适用内容。 -/
@[legal_model, legal_non_action] inductive Particular where
  | parties | securities | period | payment | fees | breach | prescribed
  deriving DecidableEq

@[legal_model] def particulars : LegalModel (List Particular) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1.1"
       "当事人的名称、住所及法定代表人姓名"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1.2"
         "代销、包销证券的种类、数量、金额及发行价格", .relatedProvision, "证券及价格。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1.3"
         "代销、包销的期限及起止日期", .relatedProvision, "期间。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1.4"
         "代销、包销的付款方式及日期", .relatedProvision, "付款。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1.5"
         "代销、包销的费用和结算办法", .relatedProvision, "费用和结算。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1.6"
         "违约责任", .relatedProvision, "违约。"⟩,
       ⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1.7"
         "国务院证券监督管理机构规定的其他事项", .relatedProvision, "其他规定事项。"⟩]
     conclusion := "按七项分别核实，第七项以适用规定为限。"
     scopeNote := "不自行补列其他事项。" },
   [.parties, .securities, .period, .payment, .fees, .breach, .prescribed]⟩

@[legal_model] def particularTerms : LegalModel.EnumerationMapping particulars where
  entries := [("当事人的名称、住所及法定代表人姓名", [.parties]),
    ("代销、包销证券的种类、数量、金额及发行价格", [.securities]),
    ("代销、包销的期限及起止日期", [.period]),
    ("代销、包销的付款方式及日期", [.payment]),
    ("代销、包销的费用和结算办法", [.fees]), ("违约责任", [.breach]),
    ("国务院证券监督管理机构规定的其他事项", [.prescribed])]

@[legal_model] def contractContents :
    LegalModel (FactStatus → (Particular → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 28 "1"
       "证券公司承销证券，应当同发行人签订代销或者包销协议，载明下列事项："
     methods := [.literal]
     supporting := ⟨particulars.reading.source, .relatedProvision, "首项。"⟩ ::
       particulars.reading.supporting
     conclusion := "逐项合取，任一项明确缺漏即不齐备。"
     scopeNote := "仅核承销证券的证券公司与发行人之间的协议内容，不判断签署。"
     externalFacts := ["证券公司承销身份、每项是否齐备。确认无其他适用要求时第七项满足，未查明则待核。"] },
   fun underwriter present =>
     if underwriter = .established then FactStatus.all (particulars.expected.map present)
     else .undetermined⟩

theorem underwriting_contents_complete (p : Particular → FactStatus) :
    contractContents.expected .established p = .established ↔ ∀ k, p k = .established := by
  change FactStatus.all (particulars.expected.map p) = .established ↔ _
  rw [FactStatus.all_eq_established_iff]
  constructor
  · intro h k
    exact h _ (List.mem_map.mpr ⟨k, by cases k <;> decide, rfl⟩)
  · intro x y hy
    obtain ⟨k, _, rfl⟩ := List.mem_map.mp hy
    exact x k

theorem underwriting_contents_missing (p : Particular → FactStatus) :
    contractContents.expected .established p = .negated ↔ ∃ k, p k = .negated := by
  have missing (xs : List FactStatus) : FactStatus.all xs = .negated ↔ .negated ∈ xs := by
    induction xs with
    | nil => decide
    | cons a xs ih =>
      have step (b : FactStatus) : a.and b = .negated ↔ a = .negated ∨ b = .negated := by
        cases a <;> cases b <;> decide
      rw [FactStatus.all, step, ih, List.mem_cons, eq_comm (a := a)]
  change FactStatus.all (particulars.expected.map p) = .negated ↔ _
  rw [missing, List.mem_map]
  exact ⟨fun ⟨k, _, h⟩ => ⟨k, h⟩, fun ⟨k, h⟩ => ⟨k, by cases k <;> decide, h⟩⟩

/-- 第29条第1款以发现为触发事实，不能从客观存在直接推定已发现。 -/
@[legal_model, legal_non_action] inductive Defect where
  | falseRecord | misleading | materialOmission
  deriving DecidableEq

@[legal_model] def defects : LegalModel (List Defect) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 29 "1"
       "虚假记载、误导性陈述或者重大遗漏"
     methods := [.literal]
     conclusion := "三类发现中任一类即足，遗漏须达到重大程度。"
     scopeNote := "限公开发行募集文件。" },
   [.falseRecord, .misleading, .materialOmission]⟩

@[legal_model] def defectTerms : LegalModel.EnumerationMapping defects where
  entries := [("虚假记载", [.falseRecord]), ("误导性陈述", [.misleading]),
    ("重大遗漏", [.materialOmission])]

/-- 各项均表示义务触发。核查涵盖真实性、准确性和完整性。 -/
@[legal_model] structure SaleDuties where
  verify : FactStatus
  prohibitSales : FactStatus
  stopImmediately : FactStatus
  correct : FactStatus
  deriving DecidableEq

@[legal_model] def sales :
    LegalModel (FactStatus → (Defect → FactStatus) → FactStatus → SaleDuties) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 29 "1"
       "证券公司承销证券，应当对公开发行募集文件的真实性、准确性、完整性进行核查。发现有虚假记载、误导性陈述或者重大遗漏的，不得进行销售活动；已经销售的，必须立即停止销售活动，并采取纠正措施。"
     methods := [.literal]
     conclusion := "核查义务先行。发现任一问题即禁售，已经销售时另须立即停销并采取纠正措施。"
     scopeNote := "核验义务触发，不认定实际履行或赔偿责任。"
     externalFacts := ["证券公司承销身份、各类问题的发现情况、是否已经销售。"] },
   fun underwriter found sold =>
     if underwriter = .established then
       let ban := (found .falseRecord).or ((found .misleading).or (found .materialOmission))
       ⟨.established, ban, ban.and sold, ban.and sold⟩
     else ⟨.undetermined, .undetermined, .undetermined, .undetermined⟩⟩

theorem underwriting_sales_ban (f : Defect → FactStatus) (s : FactStatus) :
    ((sales.expected .established f s).prohibitSales = .established ↔
      ∃ k, f k = .established) ∧
    ((sales.expected .established f s).prohibitSales = .negated ↔
      ∀ k, f k = .negated) := by
  have pos (a b : FactStatus) : a.or b = .established ↔
      a = .established ∨ b = .established := by cases a <;> cases b <;> decide
  simp only [sales, ↓reduceIte, pos, FactStatus.or_eq_negated_iff]
  constructor
  · constructor
    · rintro (h | h | h)
      · exact ⟨.falseRecord, h⟩
      · exact ⟨.misleading, h⟩
      · exact ⟨.materialOmission, h⟩
    · rintro ⟨k, h⟩
      cases k <;> simp [h]
  · exact ⟨fun ⟨a,b,c⟩ k => by cases k <;> assumption, fun h => ⟨h _, h _, h _⟩⟩

/-- 销售待核不妨碍禁售。三类均明确未发现时，也仍须核查。 -/
theorem underwriting_sales_sequence (f : Defect → FactStatus) (s : FactStatus) :
    let d := sales.expected .established f s
    d.verify = .established ∧
    (d.stopImmediately = .established ↔ (∃ k, f k = .established) ∧ s = .established) ∧
    (d.stopImmediately = .negated ↔ (∀ k, f k = .negated) ∨ s = .negated) ∧
    d.correct = d.stopImmediately := by
  have neg (a b : FactStatus) : a.and b = .negated ↔
      a = .negated ∨ b = .negated := by cases a <;> cases b <;> decide
  have h := underwriting_sales_ban f s
  dsimp only
  rw [← h.1, ← h.2]
  exact ⟨rfl, FactStatus.and_eq_established_iff _ _, neg _ _, rfl⟩

/-- 第30条中必须具备的两类承销角色，不规定各类人数。 -/
@[legal_model, legal_non_action] inductive Role where
  | lead | participant
  deriving DecidableEq

@[legal_model] def roles : LegalModel (List Role) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 30 "1"
       "主承销和参与承销的证券公司"
     methods := [.literal]
     conclusion := "和字连接两类证券公司，不能只核主承销一类。"
     scopeNote := "仅列角色。" },
   [.lead, .participant]⟩

@[legal_model] def roleTerms : LegalModel.EnumerationMapping roles where
  entries := [("主承销", [.lead]), ("参与承销的证券公司", [.participant])]

/-- 两项输出分别为组成要求是否触发、触发后是否具备两类证券公司。 -/
@[legal_model] def syndicate :
    LegalModel (FactStatus → FactStatus → (Role → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 30 "1"
       "向不特定对象发行证券聘请承销团承销的，承销团应当由主承销和参与承销的证券公司组成。"
     methods := [.literal]
     conclusion := "向不特定对象发行且聘请承销团才触发，触发后两类角色缺一不可。"
     scopeNote := "不推定必须组团，不核其他成员资格。未确认触发时不评价组成。"
     externalFacts := ["发行对象、是否聘团、各角色是否有证券公司担任。"] },
   fun unspecified hired members =>
     let trigger := unspecified.and hired
     (trigger, if trigger = .established then FactStatus.all (roles.expected.map members)
               else .undetermined)⟩

theorem underwriting_syndicate_scope (u h : FactStatus) (r : Role → FactStatus) :
    syndicate.expected u h r =
      (if u = .negated ∨ h = .negated then (.negated, .undetermined)
       else if u = .established ∧ h = .established then
         (.established, (r .lead).and (r .participant))
       else (.undetermined, .undetermined)) := by
  cases u <;> cases h <;> first | rfl | simp [syndicate, roles, FactStatus.all,
    FactStatus.and_established, show FactStatus.established.and .established = .established from rfl]

theorem underwriting_syndicate_roles (r : Role → FactStatus) :
    ((syndicate.expected .established .established r).2 = .established ↔
      ∀ k, r k = .established) ∧
    ((syndicate.expected .established .established r).2 = .negated ↔
      ∃ k, r k = .negated) := by
  have neg (a b : FactStatus) : a.and b = .negated ↔
      a = .negated ∨ b = .negated := by cases a <;> cases b <;> decide
  rw [underwriting_syndicate_scope]
  simp only [reduceCtorEq, or_self, ↓reduceIte, and_self, FactStatus.and_eq_established_iff, neg]
  constructor
  · exact ⟨fun ⟨a,b⟩ k => by cases k <;> assumption, fun h => ⟨h _, h _⟩⟩
  · constructor
    · rintro (h | h)
      · exact ⟨.lead, h⟩
      · exact ⟨.participant, h⟩
    · rintro ⟨k, h⟩
      cases k <;> simp [h]

/-- 第31条第1款。代销与包销共用同一上限。 -/
@[legal_model, legal_non_action] inductive Method where
  | agency | commitment
  deriving DecidableEq

@[legal_model] def methodsList : LegalModel (List Method) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 31 "1"
       "代销、包销"
     methods := [.literal]
     conclusion := "上限涵盖两种承销方式。"
     scopeNote := "不判断合同方式的归类。" },
   [.agency, .commitment]⟩

@[legal_model] def methodTerms : LegalModel.EnumerationMapping methodsList where
  entries := [("代销", [.agency]), ("包销", [.commitment])]

@[legal_model] def duration :
    LegalModel (Method → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 31 "1"
       "证券的代销、包销期限最长不得超过九十日。"
     methods := [.literal]
     conclusion := "不得超过允许等于九十日，只在超过时否定上限符合性。"
     scopeNote := "零日仅作数值比较，不确定期限下限或合同效力。"
     externalFacts := ["已归类的承销方式和核定的期限日数，日数未核时不推算。"] },
   fun mode days =>
     if mode ∈ methodsList.expected then
       match days with
       | none => .undetermined
       | some n => FactStatus.ofBool (decide (n ≤ 90))
     else .undetermined⟩

theorem underwriting_duration_classification (m : Method) (d : Option Nat) :
    (duration.expected m d = .established ↔ ∃ n, d = some n ∧ n < 91) ∧
    (duration.expected m d = .negated ↔ ∃ n, d = some n ∧ 90 < n) ∧
    (duration.expected m d = .undetermined ↔ d = none) := by
  cases d with
  | none => cases m <;> simp [duration, methodsList]
  | some n =>
    have h : m ∈ methodsList.expected := by cases m <;> decide
    by_cases hn : n ≤ 90
    · simp [duration, h, hn, FactStatus.ofBool] <;> omega
    · simp [duration, h, hn, FactStatus.ofBool] <;> omega

theorem underwriting_duration_endpoints (m : Method) :
    duration.expected m none = .undetermined ∧
    duration.expected m (some 0) = .established ∧
    duration.expected m (some 89) = .established ∧
    duration.expected m (some 90) = .established ∧
    duration.expected m (some 91) = .negated := by
  cases m <;> decide

/-- 第31条第2款。依次核承销身份、是否在期内、方式、自留代销证券、
预先购入包销证券、留存包销证券。后两项就同一批证券分别核查。
输出为先售认购人义务和本款对应自留禁令的违反情况。 -/
@[legal_model] def priority :
    LegalModel (FactStatus → FactStatus → Method → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 31 "2"
       "证券公司在代销、包销期内，对所代销、包销的证券应当保证先行出售给认购人，证券公司不得为本公司预留所代销的证券和预先购入并留存所包销的证券。"
     methods := [.literal]
     conclusion := "两种方式均须先售认购人。期内代销查为本公司预留，包销查预先购入与留存是否同时具备。"
     scopeNote := "仅核期内行为，未确认在期内时不评价自留。第一项不表示已履行。"
     externalFacts := ["承销身份、期内状态与方式。按方式只读相应事实，包销两要素针对同一批证券。"] },
   fun company active mode reserve advance retain =>
     if company = .established then
       (active, if active = .established then
         match mode with
         | .agency => reserve
         | .commitment => advance.and retain
       else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem underwriting_priority_modes (r a t : FactStatus) :
    priority.expected .established .established .agency r a t = (.established, r) ∧
    (priority.expected .established .established .commitment r a t).1 = .established ∧
    ((priority.expected .established .established .commitment r a t).2 = .established ↔
      a = .established ∧ t = .established) ∧
    ((priority.expected .established .established .commitment r a t).2 = .negated ↔
      a = .negated ∨ t = .negated) := by
  cases r <;> cases a <;> cases t <;> decide

theorem underwriting_priority_scope (c p r a t : FactStatus) (m : Method)
    (h : c ≠ .established ∨ p ≠ .established) :
    priority.expected c p m r a t =
      (if c = .established then p else .undetermined, .undetermined) := by
  cases c <;> cases p <;> first | rfl | simp at h

theorem underwriting_company_guard (a s : FactStatus) (p : Particular → FactStatus)
    (f : Defect → FactStatus) (ha : a ≠ .established) :
    contractContents.expected a p = .undetermined ∧
    sales.expected a f s = ⟨.undetermined, .undetermined, .undetermined, .undetermined⟩ := by
  simp [contractContents, sales, ha]

example : issuerPosition.expected .established .established .negated .established =
    (.negated, .established) := rfl
example : contractContents.expected .established
    (fun k => if k = .prescribed then .undetermined else .established) = .undetermined := rfl
example : sales.expected .established
    (fun k => if k = .misleading then .established else .undetermined) .undetermined =
    ⟨.established, .established, .undetermined, .undetermined⟩ := rfl
example : syndicate.expected .established .established
    (fun k => if k = .lead then .established else .negated) = (.established, .negated) := rfl

/- 按条文顺序锁定主引与辅引位置。 -/
example :
    ([mustContract.reading,
      issuerPosition.reading,
      particulars.reading,
      contractContents.reading,
      defects.reading,
      sales.reading,
      roles.reading,
      syndicate.reading,
      methodsList.reading,
      duration.reading,
      priority.reading]).map (fun r =>
        ((r.source.provision.article, r.source.provision.paragraph),
         r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
      [((26, "1"), []),
       ((27, "1"), [(26, "1")]),
       ((28, "1.1"), [(28, "1.2"), (28, "1.3"), (28, "1.4"), (28, "1.5"), (28, "1.6"), (28, "1.7")]),
       ((28, "1"), [(28, "1.1"), (28, "1.2"), (28, "1.3"), (28, "1.4"), (28, "1.5"), (28, "1.6"), (28, "1.7")]),
       ((29, "1"), []),
       ((29, "1"), []),
       ((30, "1"), []),
       ((30, "1"), []),
       ((31, "1"), []),
       ((31, "1"), []),
       ((31, "2"), [])] := rfl

end CnLaw.Semantics.SecuritiesUnderwriting.Placement
