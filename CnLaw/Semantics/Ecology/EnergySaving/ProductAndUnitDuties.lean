import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国节约能源法》产品标识、认证与单位用能
2018-10-26 第二次修正并施行。第19、20条查同一用能产品，第24至26、28条查单位内部用能。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_0cfc85aa82984eb2b10a5c8b63368bf0.html

各事实按同一时点核查，证据冲突或不足记未定。履行判断只对已确认的义务主体作出。
-/

namespace CnLaw.Semantics.EnergySaving.ProductAndUnitDuties
open CnLaw CnLaw.Organization

/-- 同一经营者可兼有多种身份，逐一核定。 -/
@[legal_model, legal_non_action] inductive Role where
  | producer | importer | seller
  deriving DecidableEq

@[legal_model] def labelRoles : LegalModel (List Role) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 19 "1"
       "生产者和进口商"
     methods := [.literal]
     conclusion := "分别负担目录产品标识义务。"
     scopeNote := "仅列本分句明示范围。" },
   [.producer, .importer]⟩

@[legal_model] def labelRolesTerms : LegalModel.EnumerationMapping labelRoles where
  entries := [("生产者", [.producer]), ("进口商", [.importer])]

/-- 包装物、说明书和产品本体按各条用途区分。 -/
@[legal_model, legal_non_action] inductive Medium where
  | package | manual | product
  deriving DecidableEq

@[legal_model] def explanationMedia : LegalModel (List Medium) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 19 "1"
       "在产品包装物上或者说明书中予以说明"
     methods := [.literal]
     conclusion := "任一处说明即可满足位置要求。"
     scopeNote := "仅列本分句明示范围。" },
   [.package, .manual]⟩

@[legal_model] def explanationMediaTerms : LegalModel.EnumerationMapping explanationMedia where
  entries := [("产品包装物", [.package]), ("说明书", [.manual])]

/-- 明列选项中有一项成立即足，全部否定才否定。 -/
@[legal_auxiliary "对有限列表按三值析取归并"] def anyStatus {α : Type}
    (xs : List α) (f : α → FactStatus) : FactStatus :=
  xs.foldr (fun x acc => (f x).or acc) .negated

@[legal_model] def labelDuty : LegalModel ((Role → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 19 "1"
       "生产者和进口商应当对列入国家能源效率标识管理产品目录的用能产品标注能源效率标识，在产品包装物上或者说明书中予以说明，并按照规定报国务院市场监督管理部门和国务院管理节能工作的部门共同授权的机构备案。"
     methods := [.literal]
     conclusion := "目录内产品的生产者或进口商均须标注、说明并备案。"
     scopeNote := "输出共同义务的触发条件，非履行或责任结论。"
     externalFacts := ["各身份及产品列入目录的情况。"] },
   fun roles listed => (anyStatus labelRoles.expected roles).and listed⟩

@[legal_model] def labelPerformance : LegalModel ((Role → FactStatus) → FactStatus → FactStatus → (Medium → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 19 "1"
       "生产者和进口商应当对列入国家能源效率标识管理产品目录的用能产品标注能源效率标识，在产品包装物上或者说明书中予以说明，并按照规定报国务院市场监督管理部门和国务院管理节能工作的部门共同授权的机构备案。"
     methods := [.literal]
     conclusion := "标注、任一法定位置说明及合规备案须同时满足。"
     scopeNote := "义务未确认时不评价履行。"
     externalFacts := ["实际标注、各处说明、是否按规定向两部门共同授权机构备案。"] },
   fun roles listed marked explained filed =>
     if labelDuty.expected roles listed = .established then
       (marked.and (anyStatus explanationMedia.expected explained)).and filed
     else .undetermined⟩

@[legal_model] def saleBar : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 19 "2"
       "禁止销售应当标注而未标注能源效率标识的产品。"
     methods := [.literal]
     conclusion := "禁售取决于产品应标而未标，不要求销售人兼具生产或进口身份。"
     scopeNote := "仅查本句禁售条件，不判断标识准确性。"
     externalFacts := ["按目录及适用规定核定应标状态、实际标注。"] },
   fun required marked => required.and marked.not⟩

theorem energy_label_roles (r : Role → FactStatus) (l : FactStatus) :
    (labelDuty.expected r l = .established ↔
      (r .producer = .established ∨ r .importer = .established) ∧ l = .established) ∧
    (labelDuty.expected r l = .negated ↔
      (r .producer = .negated ∧ r .importer = .negated) ∨ l = .negated) := by
  change (( ((r .producer).or ((r .importer).or .negated)).and l = _ ↔ _) ∧
    (((r .producer).or ((r .importer).or .negated)).and l = _ ↔ _))
  cases r .producer <;> cases r .importer <;> cases l <;> decide

theorem energy_label_performance (r : Role → FactStatus) (l m f : FactStatus)
    (e : Medium → FactStatus) (h : labelDuty.expected r l = .established) :
    (labelPerformance.expected r l m e f = .established ↔
      m = .established ∧ (e .package = .established ∨ e .manual = .established) ∧ f = .established) ∧
    (labelPerformance.expected r l m e f = .negated ↔
      m = .negated ∨ (e .package = .negated ∧ e .manual = .negated) ∨ f = .negated) := by
  have eq : labelPerformance.expected r l m e f =
      (m.and ((e .package).or ((e .manual).or .negated))).and f := by
    unfold labelPerformance
    dsimp only
    rw [ite_eq_left h]
    rfl
  rw [eq]
  cases e .package <;> cases e .manual <;> cases m <;> cases f <;> decide

theorem energy_label_unconfirmed (r : Role → FactStatus) (l m f : FactStatus)
    (e : Medium → FactStatus) (h : labelDuty.expected r l ≠ .established) :
    labelPerformance.expected r l m e f = .undetermined := by
  unfold labelPerformance
  dsimp only
  rw [ite_eq_right h]

theorem energy_unmarked_sale (d m : FactStatus) :
    (saleBar.expected d m = .established ↔ d = .established ∧ m = .negated) ∧
    (saleBar.expected d m = .negated ↔ d = .negated ∨ m = .established) := by
  cases d <;> cases m <;> decide

@[legal_model] def applicants : LegalModel (List Role) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 20 "1"
       "用能产品的生产者、销售者"
     methods := [.literal]
     conclusion := "分别可以自愿申请。"
     scopeNote := "仅列本分句明示范围。" },
   [.producer, .seller]⟩

@[legal_model] def applicantsTerms : LegalModel.EnumerationMapping applicants where
  entries := [("生产者", [.producer]), ("销售者", [.seller])]

@[legal_model] def markMedia : LegalModel (List Medium) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 20 "1"
       "在用能产品或者其包装物上使用节能产品认证标志"
     methods := [.literal]
     conclusion := "标志的使用位置任选其一。"
     scopeNote := "仅列本分句明示范围。" },
   [.product, .package]⟩

@[legal_model] def markMediaTerms : LegalModel.EnumerationMapping markMedia where
  entries := [("用能产品", [.product]), ("包装物", [.package])]

@[legal_model] def application : LegalModel ((Role → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 20 "1"
       "用能产品的生产者、销售者，可以根据自愿原则，按照国家有关节能产品认证的规定，向经国务院认证认可监督管理部门认可的从事节能产品认证的机构提出节能产品认证申请；"
     methods := [.literal]
     conclusion := "主体资格、申请符合规定和受理机构资质共同限定自愿申请途径。"
     scopeNote := "不预测是否获证。"
     externalFacts := ["身份、申请合规性、机构获法定认可且从事该认证。"] },
   fun r compliant accredited =>
     ((anyStatus applicants.expected r).and compliant).and accredited⟩

@[legal_model] def markUse : LegalModel (FactStatus → FactStatus → Medium → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 20 "1"
       "经认证合格后，取得节能产品认证证书，可以在用能产品或者其包装物上使用节能产品认证标志。"
     methods := [.literal]
     conclusion := "已认证合格并取得对应证书后才有本句列明位置的使用依据。"
     scopeNote := "仅查使用真实对应标志的正面依据，不推断其他位置一概禁止。"
     externalFacts := ["使用前认证合格、其后已取得该证书。未合格却称已获证时待核。"] },
   fun passed issued place =>
     if passed = .negated ∧ issued = .established then .undetermined
     else (passed.and issued).and (FactStatus.ofBool (markMedia.expected.contains place))⟩

theorem energy_certification_route (r : Role → FactStatus) (c a : FactStatus) :
    (application.expected r c a = .established ↔
      (r .producer = .established ∨ r .seller = .established) ∧
        c = .established ∧ a = .established) ∧
    (application.expected r c a = .negated ↔
      (r .producer = .negated ∧ r .seller = .negated) ∨ c = .negated ∨ a = .negated) := by
  have eq : application.expected r c a =
      (((r .producer).or ((r .seller).or .negated)).and c).and a := rfl
  rw [eq]
  cases r .producer <;> cases r .seller <;> cases c <;> cases a <;> decide

theorem energy_certificate_location (p i : FactStatus) (x : Medium) :
    (markUse.expected p i x = .established ↔
      p = .established ∧ i = .established ∧ (x = .product ∨ x = .package)) ∧
    (markUse.expected p i x = .negated ↔
      (p ≠ .negated ∨ i ≠ .established) ∧
      (p = .negated ∨ i = .negated ∨ x = .manual)) := by
  cases p <;> cases i <;> cases x <;> decide

theorem energy_conflicting_certificate (x : Medium) :
    markUse.expected .negated .established x = .undetermined := by
  cases x <;> decide

/-- 具备使用认证标志的依据，仍可能因缺少强制标识而禁售。 -/
theorem energy_certified_still_barred (p : Medium) (h : p ≠ .manual) (m : FactStatus) :
    markUse.expected .established .established p = .established ∧
    saleBar.expected .established m = m.not := by
  cases p <;> cases m <;> first | decide | contradiction

example : saleBar.expected .established .negated = .established ∧
    markUse.expected .established .established .package = .established := by decide

/-- 节能计划与节能技术措施。 -/
@[legal_model, legal_non_action] inductive Measure where
  | plan | technology
  deriving DecidableEq

@[legal_model] def measures : LegalModel (List Measure) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 24 "1"
       "制定并实施节能计划和节能技术措施"
     methods := [.literal]
     conclusion := "两类事项均须制定并实施。"
     scopeNote := "仅列本分句明示范围。" },
   [.plan, .technology]⟩

@[legal_model] def measuresTerms : LegalModel.EnumerationMapping measures where
  entries := [("节能计划", [.plan]), ("节能技术措施", [.technology])]

@[legal_model] def implementation : LegalModel (FactStatus → (Measure → FactStatus) → (Measure → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 24 "1"
       "制定并实施节能计划和节能技术措施"
     methods := [.literal]
     conclusion := "逐类检查制定及实施，再合并两类结果。"
     scopeNote := "只核用能单位这部分履行，不推断实际降耗。"
     externalFacts := ["用能单位身份、各事项制定和实施情况。"] },
   fun unit made done =>
     if unit = .established then
       measures.expected.foldr (fun x acc => ((made x).and (done x)).and acc) .established
     else .undetermined⟩

theorem energy_measures_joint (m d : Measure → FactStatus) :
    (implementation.expected .established m d = .established ↔
      m .plan = .established ∧ d .plan = .established ∧
      m .technology = .established ∧ d .technology = .established) ∧
    (implementation.expected .established m d = .negated ↔
      m .plan = .negated ∨ d .plan = .negated ∨
      m .technology = .negated ∨ d .technology = .negated) := by
  have eq : implementation.expected .established m d =
      ((m .plan).and (d .plan)).and (((m .technology).and (d .technology)).and .established) := rfl
  rw [eq]
  cases m .plan <;> cases d .plan <;> cases m .technology <;> cases d .technology <;> decide

/-- 分别核查一个集体或个人的成绩。 -/
@[legal_model, legal_non_action] inductive Recipient where
  | collective | individual
  deriving DecidableEq

@[legal_model] def recipients : LegalModel (List Recipient) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 25 "1"
       "对节能工作取得成绩的集体、个人给予奖励"
     methods := [.literal]
     conclusion := "两类对象均按各自成绩判断。"
     scopeNote := "仅列本分句明示范围。" },
   [.collective, .individual]⟩

@[legal_model] def recipientsTerms : LegalModel.EnumerationMapping recipients where
  entries := [("集体", [.collective]), ("个人", [.individual])]

@[legal_model] def incentives : LegalModel (FactStatus → FactStatus → Recipient → (Recipient → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 25 "1"
       "用能单位应当建立节能目标责任制，对节能工作取得成绩的集体、个人给予奖励。"
     methods := [.literal]
     conclusion := "第一项查责任制是否建立，第二项查对指定对象的奖励义务是否触发。"
     scopeNote := "仅评价已核实的用能单位，不推定已经给付奖励。"
     externalFacts := ["单位身份、建制事实和各对象节能工作成绩。"] },
   fun unit system who success =>
     if unit = .established then
       (system, (FactStatus.ofBool (recipients.expected.contains who)).and (success who))
     else (.undetermined, .undetermined)⟩

theorem energy_reward_independent (s : FactStatus) (x : Recipient) (a : Recipient → FactStatus) :
    incentives.expected .established s x a = (s, a x) := by
  cases x <;> simp only [incentives, recipients] <;> first
    | cases a .individual <;> rfl
    | cases a .collective <;> rfl

/-- 节能教育与岗位节能培训按内容分类。 -/
@[legal_model, legal_non_action] inductive Instruction where
  | education | training
  deriving DecidableEq

@[legal_model] def subjects : LegalModel (List Instruction) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 26 "1"
       "节能教育和岗位节能培训"
     methods := [.literal]
     conclusion := "定期要求分别适用于两项。"
     scopeNote := "仅列本分句明示范围。" },
   [.education, .training]⟩

@[legal_model] def subjectsTerms : LegalModel.EnumerationMapping subjects where
  entries := [("节能教育", [.education]), ("岗位节能培训", [.training])]

@[legal_model] def instruction : LegalModel (FactStatus → (Instruction → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 26 "1"
       "用能单位应当定期开展节能教育和岗位节能培训。"
     methods := [.literal]
     conclusion := "两项均定期开展才满足本条。"
     scopeNote := "仅评价已核实的用能单位，不拟定周期。"
     externalFacts := ["单位身份、各项是否定期开展。"] },
   fun unit regular =>
     if unit = .established then
       subjects.expected.foldr (fun x acc => (regular x).and acc) .established
     else .undetermined⟩

theorem energy_training_both (r : Instruction → FactStatus) :
    (instruction.expected .established r = .established ↔
      r .education = .established ∧ r .training = .established) ∧
    (instruction.expected .established r = .negated ↔
      r .education = .negated ∨ r .training = .negated) := by
  have eq : instruction.expected .established r =
      (r .education).and ((r .training).and .established) := rfl
  rw [eq]
  cases r .education <;> cases r .training <;> decide

theorem energy_unit_unconfirmed (u s : FactStatus) (h : u ≠ .established)
    (m d : Measure → FactStatus) (x : Recipient) (a : Recipient → FactStatus)
    (r : Instruction → FactStatus) :
    implementation.expected u m d = .undetermined ∧
    incentives.expected u s x a = (.undetermined, .undetermined) ∧
    instruction.expected u r = .undetermined := by
  cases u <;> first | contradiction | exact ⟨rfl, rfl, rfl⟩

@[legal_model] def supply : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_07_011", "2018-10-26"⟩ 28 "1"
       "能源生产经营单位不得向本单位职工无偿提供能源。任何单位不得对能源消费实行包费制。"
     methods := [.literal]
     conclusion := "第一项查能源生产经营单位向本单位职工无偿供能，第二项独立查任何单位实行能源消费包费制。"
     scopeNote := "先核单位身份，再核特殊主体。特殊身份未成立时不评价第一项。"
     externalFacts := ["单位、能源生产经营单位、本单位职工、无偿供能、能源消费包费制。"] },
   fun unit supplier employee free flat =>
     if unit = .established then
       (if supplier = .established then employee.and free else .undetermined, flat)
     else (.undetermined, .undetermined)⟩

theorem energy_supply_bars (e f b : FactStatus) :
    let y := supply.expected .established .established e f b
    (y.1 = .established ↔ e = .established ∧ f = .established) ∧
    (y.1 = .negated ↔ e = .negated ∨ f = .negated) ∧ y.2 = b := by
  cases e <;> cases f <;> cases b <;> decide

theorem energy_flat_rate_general (p e f b : FactStatus) (h : p ≠ .established) :
    supply.expected .established p e f b = (.undetermined, b) := by
  cases p <;> first | contradiction | rfl

theorem energy_supply_unconfirmed (u p e f b : FactStatus) (h : u ≠ .established) :
    supply.expected u p e f b = (.undetermined, .undetermined) := by
  cases u <;> first | contradiction | rfl

example : supply.expected .established .negated .negated .negated .established =
    (.undetermined, .established) := rfl

example :
    let r := labelRoles.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(19, "1")] := rfl

example :
    let r := explanationMedia.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(19, "1")] := rfl

example :
    let r := labelDuty.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(19, "1")] := rfl

example :
    let r := labelPerformance.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(19, "1")] := rfl

example :
    let r := saleBar.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(19, "2")] := rfl

example :
    let r := applicants.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(20, "1")] := rfl

example :
    let r := markMedia.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(20, "1")] := rfl

example :
    let r := application.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(20, "1")] := rfl

example :
    let r := markUse.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(20, "1")] := rfl

example :
    let r := measures.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(24, "1")] := rfl

example :
    let r := implementation.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(24, "1")] := rfl

example :
    let r := recipients.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(25, "1")] := rfl

example :
    let r := incentives.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(25, "1")] := rfl

example :
    let r := subjects.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(26, "1")] := rfl

example :
    let r := instruction.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(26, "1")] := rfl

example :
    let r := supply.reading
    (r.source.provision :: r.supporting.map (fun s => s.source.provision)).map
      (fun x => (x.article, x.paragraph)) = [(28, "1")] := rfl

end CnLaw.Semantics.EnergySaving.ProductAndUnitDuties
