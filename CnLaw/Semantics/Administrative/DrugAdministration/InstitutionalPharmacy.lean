import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国药品管理法》医疗机构药事管理
2019-08-26 修订，2019-12-01 施行。第69至74条选段。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html

依次检查人员配备、验收与禁令、保管制度、适宜性审核、拒配与后续处理、自配许可。
每次只看同一机构、同一事项。主体或场景不符、尚未核实均不作本条个案判断。
同一事实证据矛盾填未定。并列输出分别判断，不推定处罚或全面合规。
-/

namespace CnLaw.Semantics.DrugAdministration.InstitutionalPharmacy
open CnLaw CnLaw.Organization

/-- 主体和场景由外部核实。非肯定时保留未决，不从其他事实推出免责。 -/
@[legal_model] def inScope (scope answer : FactStatus) : FactStatus :=
  if scope = .established then answer else .undetermined

@[legal_auxiliary "三值合取的否定条件"]
private theorem bothNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定条件"]
private theorem eitherTrue (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_model, legal_non_action] inductive Staff where
  | pharmacist -- 药师
  | other -- 其他药学技术人员
  deriving DecidableEq

@[legal_model] def staffKinds : LegalModel (List Staff) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 69 "1" "医疗机构应当配备依法经过资格认定的药师或者其他药学技术人员"
     methods := [.literal]
     conclusion := "两类人员任选其一，均须依法经过资格认定。"
     scopeNote := "只列本分句中参与判断的类别，不推定个案事实。" },
   [.pharmacist, .other]⟩

@[legal_model] def staffKindsTerms : LegalModel.EnumerationMapping staffKinds :=
  { entries := [("药师", [.pharmacist]),
                ("其他药学技术人员", [.other])] }

/-- 按类别输入本单位是否已配备相应合资格人员。 -/
@[legal_model] def staffing : LegalModel (FactStatus → (Staff → FactStatus) → FactStatus) :=
  ⟨{ source := staffKinds.reading.source
     methods := [.literal]
     conclusion := "或者允许任一类满足配备要求，不能因另一类未知否定已有配备。"
     scopeNote := "只查配备，不查实际履职。"
     externalFacts := ["医疗机构身份、各类人员的资格及实际配备。"] },
   fun m f => inScope m ((f .pharmacist).or (f .other))⟩

theorem pharmacy_staffing_routes (m : FactStatus) (f : Staff → FactStatus) :
    (staffing.expected m f = .established ↔ m = .established ∧
      (f .pharmacist = .established ∨ f .other = .established)) ∧
    (staffing.expected m f = .negated ↔ m = .established ∧
      f .pharmacist = .negated ∧ f .other = .negated) := by
  cases m <;> simp [staffing, inScope, eitherTrue, FactStatus.or_eq_negated_iff]

@[legal_model, legal_non_action] inductive Evidence where
  | certificate -- 药品合格证明
  | marks -- 其他标识
  deriving DecidableEq

@[legal_model] def acceptanceItems : LegalModel (List Evidence) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 70 "1" "验明药品合格证明和其他标识"
     methods := [.literal]
     conclusion := "两类验明对象都要检查。"
     scopeNote := "只列本分句中参与判断的类别，不推定个案事实。" },
   [.certificate, .marks]⟩

@[legal_model] def acceptanceItemsTerms : LegalModel.EnumerationMapping acceptanceItems :=
  { entries := [("药品合格证明", [.certificate]),
                ("其他标识", [.marks])] }

/-- 输出制度与验明要求是否满足，以及不得购进和使用的禁令是否触发。 -/
@[legal_model] def intake :
    LegalModel (FactStatus → FactStatus → FactStatus → (Evidence → FactStatus) →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 70 "1"
       "医疗机构购进药品，应当建立并执行进货检查验收制度，验明药品合格证明和其他标识；不符合规定要求的，不得购进和使用。"
     methods := [.literal]
     conclusion := "建制、执行和两类验明累积。另以不符合规定要求的事实判断禁令。"
     scopeNote := "不从漏验直接推定药品不合要求，也不以验明代替客观符合性判断。"
     externalFacts := ["医疗机构购进场景、制度建立、验收程序实际落实（与制度文本分别取证）、两类实际验明情况、经独立核定的不符合规定要求事实。"] },
   fun m made used f deficient =>
     (inScope m ((made.and used).and ((f .certificate).and (f .marks))),
      inScope m deficient)⟩

theorem pharmacy_intake_checks (m a b d : FactStatus) (f : Evidence → FactStatus) :
    ((intake.expected m a b f d).1 = .established ↔ m = .established ∧
      (a = .established ∧ b = .established) ∧ f .certificate = .established ∧
      f .marks = .established) ∧
    ((intake.expected m a b f d).1 = .negated ↔ m = .established ∧
      ((a = .negated ∨ b = .negated) ∨ f .certificate = .negated ∨ f .marks = .negated)) := by
  cases m <;> simp [intake, inScope, FactStatus.and_eq_established_iff, bothNo]

theorem pharmacy_intake_bar (m a b d : FactStatus) (f : Evidence → FactStatus) :
    (intake.expected m a b f d).2 = if m = .established then d else .undetermined := by
  cases m <;> rfl

example : intake.expected .established .established .established
    (fun _ => .established) .negated = (.established, .negated) := rfl


@[legal_model, legal_non_action] inductive Setting where
  | site -- 场所
  | equipment -- 设备
  | warehouse -- 仓储设施
  | hygiene -- 卫生环境
  deriving DecidableEq

@[legal_model] def settings : LegalModel (List Setting) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 71 "1" "医疗机构应当有与所使用药品相适应的场所、设备、仓储设施和卫生环境"
     methods := [.literal]
     conclusion := "四方面均须与使用的药品相适应。"
     scopeNote := "只列本分句中参与判断的类别，不推定个案事实。" },
   [.site, .equipment, .warehouse, .hygiene]⟩

@[legal_model] def settingsTerms : LegalModel.EnumerationMapping settings :=
  { entries := [("场所", [.site]),
                ("设备", [.equipment]),
                ("仓储设施", [.warehouse]),
                ("卫生环境", [.hygiene])] }

/-- 按同一机构实际使用的药品分别评价四方面。 -/
@[legal_model] def adaptation : LegalModel (FactStatus → (Setting → FactStatus) → FactStatus) :=
  ⟨{ source := settings.reading.source
     methods := [.literal]
     conclusion := "任一方面明确不适配即不满足这组要求，其余方面未知也不能抵消。"
     scopeNote := "不从制度执行情况推定设施适配。"
     externalFacts := ["医疗机构身份，各方面是否具备且与所用药品相适应。"] },
   fun m f => inScope m (FactStatus.all (settings.expected.map f))⟩

theorem pharmacy_setting_fit (m : FactStatus) (f : Setting → FactStatus) :
    (adaptation.expected m f = .established ↔ m = .established ∧
      f .site = .established ∧ f .equipment = .established ∧
      f .warehouse = .established ∧ f .hygiene = .established) ∧
    (adaptation.expected m f = .negated ↔ m = .established ∧
      (f .site = .negated ∨ f .equipment = .negated ∨
       f .warehouse = .negated ∨ f .hygiene = .negated)) := by
  cases m <;> simp [adaptation, inScope, settings, FactStatus.all,
    FactStatus.and_eq_established_iff, bothNo]

/-- 只取第71条保管制度分句。执行指实际落实规定的保管要求，须与书面制定分别取证。 -/
@[legal_model] def storage : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 71 "1" "制定和执行药品保管制度"
     methods := [.literal]
     conclusion := "和连接两项要求，仅有书面制度不足。"
     scopeNote := "仅核医疗机构保管制度，不判场所、必要措施或药品质量。"
     externalFacts := ["医疗机构身份、制度制定及实际执行情况。"] },
   fun m made used => inScope m (made.and used)⟩

theorem pharmacy_storage_both (m a b : FactStatus) :
    (storage.expected m a b = .established ↔ m = .established ∧
      a = .established ∧ b = .established) ∧
    (storage.expected m a b = .negated ↔ m = .established ∧
      (a = .negated ∨ b = .negated)) := by
  cases m <;> simp [storage, inScope, FactStatus.and_eq_established_iff, bothNo]

@[legal_model, legal_non_action] inductive ReviewObject where
  | prescription -- 医师处方
  | order -- 用药医嘱
  deriving DecidableEq

@[legal_model] def reviewObjects : LegalModel (List ReviewObject) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 72 "1" "对医师处方、用药医嘱的适宜性进行审核。"
     methods := [.literal]
     conclusion := "处方和医嘱分别接受适宜性审核，审核其一不替代另一项。"
     scopeNote := "只列本分句中参与判断的类别，不推定个案事实。" },
   [.prescription, .order]⟩

@[legal_model] def reviewObjectsTerms : LegalModel.EnumerationMapping reviewObjects :=
  { entries := [("医师处方", [.prescription]),
                ("用药医嘱", [.order])] }

/-- 对每类具体文书分别查审核义务及漏审。无需假设两类同时出现。 -/
@[legal_model] def suitability :
    LegalModel (FactStatus → (ReviewObject → FactStatus) → (ReviewObject → FactStatus) →
      ReviewObject → FactStatus × FactStatus) :=
  ⟨{ source := reviewObjects.reading.source
     methods := [.literal]
     conclusion := "有对应文书即查该件的审核义务，实际已审只影响是否漏审。"
     scopeNote := "仅查医疗机构第1款末句，不判断审核结论或其他单位的转致适用。"
     externalFacts := ["医疗机构身份、各类待查文书是否存在、是否已审核其适宜性。"]
     assumptions := ["同一件文书不存在却报已审时，保留未决。"] },
   fun m present reviewed k =>
     if present k = .negated ∧ reviewed k = .established then
       (.undetermined, .undetermined)
     else (inScope m (present k), inScope m ((present k).and (reviewed k).not))⟩

theorem pharmacy_review_present (p r : ReviewObject → FactStatus) (k : ReviewObject)
    (h : p k = .established) :
    suitability.expected .established p r k = (.established, (r k).not) := by
  simp [suitability, h, inScope, FactStatus.established_and]

theorem pharmacy_review_missing (p r : ReviewObject → FactStatus) (k : ReviewObject)
    (h : p k ≠ .established) :
    suitability.expected .established p r k =
      if p k = .negated ∧ r k ≠ .established then (.negated, .negated)
      else if p k = .undetermined ∧ r k = .established then (.undetermined, .negated)
      else (.undetermined, .undetermined) := by
  simp only [suitability]
  generalize p k = a at *
  generalize r k = b
  cases a <;> cases b <;> simp_all [inScope] <;> rfl

example : suitability.expected .established (fun _ => .established)
    (fun | .prescription => .established | .order => .negated) .order =
      (.established, .established) := rfl

@[legal_model, legal_non_action] inductive Risk where
  | incompatible -- 配伍禁忌
  | overdose -- 超剂量
  deriving DecidableEq

@[legal_model] def prescriptionRisks : LegalModel (List Risk) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 73 "1" "对有配伍禁忌或者超剂量的处方，应当拒绝调配"
     methods := [.literal]
     conclusion := "任一风险即可触发初次拒配。"
     scopeNote := "只列本分句中参与判断的类别，不推定个案事实。" },
   [.incompatible, .overdose]⟩

@[legal_model] def prescriptionRisksTerms : LegalModel.EnumerationMapping prescriptionRisks :=
  { entries := [("配伍禁忌", [.incompatible]),
                ("超剂量", [.overdose])] }

/-- 以初次收到的处方认定风险。后续手续不倒改初次义务。 -/
@[legal_model] def dispensing :
    LegalModel (FactStatus → (Risk → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 73 "1"
       "依法经过资格认定的药师或者其他药学技术人员调配处方，应当进行核对，对处方所列药品不得擅自更改或者代用。对有配伍禁忌或者超剂量的处方，应当拒绝调配；必要时，经处方医师更正或者重新签字，方可调配。"
     methods := [.literal]
     conclusion := "任一危险触发拒配。仅就原有危险处方，必要且处方医师已更正或重新签字，才满足后续手续。"
     scopeNote := "第二项只查危险处方的后续路径。否定不禁止普通处方，肯定不保证实际安全或当然可调配。"
     externalFacts := ["依法经过资格认定的药师或其他药学技术人员调配处方的场景、原处方风险、必要性、拟再调配前处方医师已更正或已重新签字。"] },
   fun qualified f necessary corrected signed =>
     let risk := (f .incompatible).or (f .overdose)
     (inScope qualified risk, inScope qualified (risk.and (necessary.and (corrected.or signed))))⟩

theorem pharmacy_initial_refusal (m n c s : FactStatus) (f : Risk → FactStatus) :
    ((dispensing.expected m f n c s).1 = .established ↔ m = .established ∧
      (f .incompatible = .established ∨ f .overdose = .established)) ∧
    ((dispensing.expected m f n c s).1 = .negated ↔ m = .established ∧
      f .incompatible = .negated ∧ f .overdose = .negated) := by
  cases m <;> simp [dispensing, inScope, eitherTrue, FactStatus.or_eq_negated_iff]

theorem pharmacy_later_route (m n c s : FactStatus) (f : Risk → FactStatus) :
    ((dispensing.expected m f n c s).2 = .established ↔ m = .established ∧
      (f .incompatible = .established ∨ f .overdose = .established) ∧
      n = .established ∧ (c = .established ∨ s = .established)) ∧
    ((dispensing.expected m f n c s).2 = .negated ↔ m = .established ∧
      ((f .incompatible = .negated ∧ f .overdose = .negated) ∨
       n = .negated ∨ c = .negated ∧ s = .negated)) := by
  cases m <;> simp [dispensing, inScope, eitherTrue, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, bothNo]

theorem pharmacy_signature_alone (f : Risk → FactStatus) (c : FactStatus)
    (h : f .overdose = .established) :
    dispensing.expected .established f .undetermined c .established =
      (.established, .undetermined) ∧
    dispensing.expected .established f .established c .established =
      (.established, .established) := by
  simp only [dispensing, h]
  cases f .incompatible <;> cases c <;> decide

/-- 单独核对无证这一禁令条件，不判断证据之间是否相容。 -/
@[legal_model] def unlicensed : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 74 "1"
       "无医疗机构制剂许可证的，不得配制制剂。"
     methods := [.literal]
     conclusion := "已知无证才肯定本项禁令条件，持证事实未明则待核。"
     scopeNote := "仅判断无证条件，主体与证据冲突另查。"
     externalFacts := ["持有有效医疗机构制剂许可证的事实。"] },
   FactStatus.not⟩

theorem pharmacy_absence_test (l : FactStatus) :
    (unlicensed.expected l = .established ↔ l = .negated) ∧
    (unlicensed.expected l = .negated ↔ l = .established) := by
  cases l <;> decide

/-- 第一项查批准及持证，第二项查无证禁令。证件与批准针对同一机构、同一许可事项。 -/
@[legal_model] def compounding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 74 "1"
       "医疗机构配制制剂，应当经所在地省、自治区、直辖市人民政府药品监督管理部门批准，取得医疗机构制剂许可证。无医疗机构制剂许可证的，不得配制制剂。"
     methods := [.literal]
     conclusion := "批准不代替持证。无证即触发禁令，不要求另证未批准。"
     scopeNote := "只核医疗机构自行配制的许可条件和无证禁令，不判委托配制、品种或证件期限。"
     assumptions := ["声称持有有效许可证却确认同一许可未经批准时，两项均待核。"]
     externalFacts := ["医疗机构自行配制场景、所在地省级药品监督管理部门批准、是否持有有效医疗机构制剂许可证。"] },
   fun m approved licensed =>
     if approved = .negated ∧ licensed = .established then (.undetermined, .undetermined)
     else (inScope m (approved.and licensed), inScope m (unlicensed.expected licensed))⟩

theorem pharmacy_permit_matrix (a l : FactStatus) :
    compounding.expected .established a l =
      if l = .negated then (.negated, .established)
      else if l = .established then
        if a = .negated then (.undetermined, .undetermined) else (a, .negated)
      else if a = .negated then (.negated, .undetermined)
      else (.undetermined, .undetermined) := by
  cases a <;> cases l <;> decide

theorem pharmacy_outside_scope (m a b : FactStatus) (h : m ≠ .established)
    (p r : ReviewObject → FactStatus) (k : ReviewObject) :
    suitability.expected m p r k = (.undetermined, .undetermined) ∧
    compounding.expected m a b = (.undetermined, .undetermined) := by
  simp [suitability, compounding, inScope, h]

-- 按原文次序锁定所有主引与辅助引文的位置。
example :
    let readings := [staffKinds.reading,
                     staffing.reading,
                     acceptanceItems.reading,
                     intake.reading,
                     settings.reading,
                     adaptation.reading,
                     storage.reading,
                     reviewObjects.reading,
                     suitability.reading,
                     prescriptionRisks.reading,
                     dispensing.reading,
                     unlicensed.reading,
                     compounding.reading]
    (readings.flatMap (fun r => r.source :: r.supporting.map (·.source))).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(69, "1"), (69, "1"), (70, "1"), (70, "1"), (71, "1"), (71, "1"), (71, "1"), (72, "1"), (72, "1"), (73, "1"), (73, "1"), (74, "1"), (74, "1")] := rfl

end CnLaw.Semantics.DrugAdministration.InstitutionalPharmacy
