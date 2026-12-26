import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 中华人民共和国母婴保健法第32、33、37条
2017-11-04 第二次修正，次日施行。只判断本法所列门槛和责任。
https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992827.html
-/
namespace CnLaw.Semantics.Social.MaternalInfantHealth.Practice
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Clause where
  | facility | ban | diagnostic | local | discipline
  deriving DecidableEq

@[legal_source] def art32p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_011", "2017-11-04", ArticleId.ordinary 32, "1"⟩
  quotation := "医疗保健机构依照本法规定开展婚前医学检查、遗传病诊断、产前诊断以及施行结扎手术和终止妊娠手术的，必须符合国务院卫生行政部门规定的条件和技术标准，并经县级以上地方人民政府卫生行政部门许可。"

@[legal_model] def facilityModel : LegalModel (List Clause) :=
  art32p1.literalModel "必须符合国务院卫生行政部门规定的条件和技术标准，并经县级以上地方人民政府卫生行政部门许可。" "限第32条第1款。" [.facility]

@[legal_model] def facilityMap : LegalModel.EnumerationMapping facilityModel :=
  facilityModel.mapSingleExplicit "医疗保健机构依照本法规定开展婚前医学检查、遗传病诊断、产前诊断以及施行结扎手术和终止妊娠手术的，必须符合国务院卫生行政部门规定的条件和技术标准，并经县级以上地方人民政府卫生行政部门许可" [.facility]

@[norm_projection] def facilityProjection : LegalModel.EnumerationProjection facilityModel :=
  facilityMap.statement .duty "医疗保健机构"
    (decode := facilityMap.decodeExact "必须符合国务院卫生行政部门规定的条件和技术标准，并经县级以上地方人民政府卫生行政部门许可"
      "医疗保健机构依照本法规定开展婚前医学检查、遗传病诊断、产前诊断以及施行结扎手术和终止妊娠手术的，必须符合国务院卫生行政部门规定的条件和技术标准，并经县级以上地方人民政府卫生行政部门许可")
    (prerequisites := ["开展婚前医学检查、遗传病诊断、产前诊断以及施行结扎手术和终止妊娠手术"])

@[legal_source] def art32p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_011", "2017-11-04", ArticleId.ordinary 32, "2"⟩
  quotation := "严禁采用技术手段对胎儿进行性别鉴定，但医学上确有需要的除外。"

@[legal_model] def banModel : LegalModel (List Clause) :=
  art32p2.literalModel "严禁采用技术手段对胎儿进行性别鉴定。" "限第32条第2款。" [.ban]

@[legal_model] def banMap : LegalModel.EnumerationMapping banModel :=
  banModel.mapSingleExplicit "严禁采用技术手段对胎儿进行性别鉴定，但医学上确有需要的除外" [.ban]

@[norm_projection] def banProjection : LegalModel.EnumerationProjection banModel :=
  banMap.statement .prohibition "任何机构和个人"
    (decode := banMap.decodeExact "严禁采用技术手段对胎儿进行性别鉴定"
      "严禁采用技术手段对胎儿进行性别鉴定，但医学上确有需要的除外")
    (exceptions := ["医学上确有需要"])

@[legal_source] def art33p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_011", "2017-11-04", ArticleId.ordinary 33, "1"⟩
  quotation := "从事本法规定的遗传病诊断、产前诊断的人员，必须经过省、自治区、直辖市人民政府卫生行政部门的考核，并取得相应的合格证书。"

@[legal_model] def diagnosticModel : LegalModel (List Clause) :=
  art33p1.literalModel "必须经过省、自治区、直辖市人民政府卫生行政部门的考核，并取得相应的合格证书。" "限第33条第1款。" [.diagnostic]

@[legal_model] def diagnosticMap : LegalModel.EnumerationMapping diagnosticModel :=
  diagnosticModel.mapSingleExplicit "从事本法规定的遗传病诊断、产前诊断的人员，必须经过省、自治区、直辖市人民政府卫生行政部门的考核，并取得相应的合格证书" [.diagnostic]

@[norm_projection] def diagnosticProjection : LegalModel.EnumerationProjection diagnosticModel :=
  diagnosticMap.statement .duty "从事本法规定的遗传病诊断、产前诊断的人员"
    (decode := diagnosticMap.decodeExact "必须经过省、自治区、直辖市人民政府卫生行政部门的考核，并取得相应的合格证书"
      "从事本法规定的遗传病诊断、产前诊断的人员，必须经过省、自治区、直辖市人民政府卫生行政部门的考核，并取得相应的合格证书")

@[legal_source] def art33p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_011", "2017-11-04", ArticleId.ordinary 33, "2"⟩
  quotation := "从事本法规定的婚前医学检查、施行结扎手术和终止妊娠手术的人员，必须经过县级以上地方人民政府卫生行政部门的考核，并取得相应的合格证书。"

@[legal_model] def localModel : LegalModel (List Clause) :=
  art33p2.literalModel "必须经过县级以上地方人民政府卫生行政部门的考核，并取得相应的合格证书。" "限第33条第2款。" [.local]

@[legal_model] def localMap : LegalModel.EnumerationMapping localModel :=
  localModel.mapSingleExplicit "从事本法规定的婚前医学检查、施行结扎手术和终止妊娠手术的人员，必须经过县级以上地方人民政府卫生行政部门的考核，并取得相应的合格证书" [.local]

@[norm_projection] def localProjection : LegalModel.EnumerationProjection localModel :=
  localMap.statement .duty "从事本法规定的婚前医学检查、施行结扎手术和终止妊娠手术的人员"
    (decode := localMap.decodeExact "必须经过县级以上地方人民政府卫生行政部门的考核，并取得相应的合格证书"
      "从事本法规定的婚前医学检查、施行结扎手术和终止妊娠手术的人员，必须经过县级以上地方人民政府卫生行政部门的考核，并取得相应的合格证书")

@[legal_source] def art37p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_06_011", "2017-11-04", ArticleId.ordinary 37, "1"⟩
  quotation := "从事母婴保健工作的人员违反本法规定，出具有关虚假医学证明或者进行胎儿性别鉴定的，由医疗保健机构或者卫生行政部门根据情节给予行政处分；情节严重的，依法取消执业资格。"

@[legal_model] def disciplineModel : LegalModel (List Clause) :=
  art37p1.literalModel "由医疗保健机构或者卫生行政部门根据情节给予行政处分；情节严重的，依法取消执业资格。" "限第37条第1款。" [.discipline]

@[legal_model] def disciplineMap : LegalModel.EnumerationMapping disciplineModel :=
  disciplineModel.mapSingleExplicit "从事母婴保健工作的人员违反本法规定，出具有关虚假医学证明或者进行胎儿性别鉴定的，由医疗保健机构或者卫生行政部门根据情节给予行政处分；情节严重的，依法取消执业资格" [.discipline]

@[norm_projection] def disciplineProjection : LegalModel.EnumerationProjection disciplineModel :=
  disciplineMap.statement .penalty "从事母婴保健工作的人员"
    (decode := disciplineMap.decodeExact "由医疗保健机构或者卫生行政部门根据情节给予行政处分；情节严重的，依法取消执业资格"
      "从事母婴保健工作的人员违反本法规定，出具有关虚假医学证明或者进行胎儿性别鉴定的，由医疗保健机构或者卫生行政部门根据情节给予行政处分；情节严重的，依法取消执业资格")
    (prerequisites := ["违反本法规定", "出具有关虚假医学证明或者进行胎儿性别鉴定"])

/-- 对一项已纳入两条列举范围的业务核查。 -/
@[legal_model, legal_non_action] inductive Service where
  | genetic | prenatal | premarital | ligation | termination
  deriving DecidableEq

@[legal_model] def services : LegalModel (List Service) :=
  art32p1.literalModel "逐项核查机构和人员。" "本法明列五项业务。"
    [.premarital, .genetic, .prenatal, .ligation, .termination]

@[legal_model] def servicesMap : LegalModel.EnumerationMapping services :=
  services.mapAtoms [("婚前医学检查", .premarital), ("遗传病诊断", .genetic),
    ("产前诊断", .prenatal), ("结扎手术", .ligation), ("终止妊娠手术", .termination)]

/-- 相应地方卫生行政部门实际完成许可或考核的最高层级。
absent 表示已排除相应层级的许可或考核，none 表示尚未查明。 -/
@[legal_model, legal_non_action] inductive Level where
  | absent | county | city | province
  deriving DecidableEq

attribute [legal_auxiliary "已确认没有相应层级的许可或考核，区别于层级待核的 none"] Level.absent

@[legal_model] def localLevels : LegalModel (List Level) :=
  art33p2.literalModel "县级以上地方机关包含县级本级及其上级。" "仅区分县、地市、省三个层次。"
    [.county, .city, .province]

@[legal_model] def localLevelsMap : LegalModel.EnumerationMapping localLevels :=
  localLevels.mapSingleExplicit "县级以上地方人民政府卫生行政部门" [.county, .city, .province]

@[legal_model] def authority (provinceOnly : Bool) : Option Level → FactStatus
  | none => .undetermined
  | some .absent => .negated
  | some .province => .established
  | some .county | some .city => if provinceOnly then .negated else .established

@[legal_model] def institution (conditions standards : FactStatus) (permit : Option Level) :=
  (conditions.and standards).and (authority false permit)

@[legal_model] def practitioner (s : Service) (exam : Option Level) (certificate : FactStatus) :=
  (authority (decide (s = .genetic ∨ s = .prenatal)) exam).and certificate

@[legal_model] def access (s : Service) (conditions standards : FactStatus)
    (permit exam : Option Level) (certificate : FactStatus) :=
  (institution conditions standards permit).and (practitioner s exam certificate)

@[legal_model] def accessRule :=
  LegalModel.mk { source := art32p1
                  supporting := [⟨art33p1, .relatedProvision, "两类诊断人员的省级考核。"⟩,
                    ⟨art33p2, .relatedProvision, "其余三类人员的县级以上考核。"⟩]
                  methods := [.literal, .systematic]
                  conclusion := "机构须符合规定条件和技术标准并获许可，人员另须经相应考核并持相应证书。"
                  scopeNote := "仅核查列举业务在两条下的必要条件，不推定具体许可权限。"
                  externalFacts := ["国务院卫生行政部门规定的条件和标准是否满足、许可和考核机关、相应合格证书。"] }
    access

-- 许可与考核同型，逐参数核对规则实际收到的层级。
example (s : Service) (c t : FactStatus) (permit exam : Option Level) (k : FactStatus) :
    accessRule.expected s c t permit exam k = access s c t permit exam k := rfl

theorem institution_status (c t : FactStatus) (p : Option Level) :
    institution c t p =
      if c = .negated ∨ t = .negated ∨ p = some .absent then .negated
      else if c = .undetermined ∨ t = .undetermined ∨ p = none then .undetermined
      else .established := by
  cases p with
  | none => cases c <;> cases t <;> decide
  | some l => cases l <;> cases c <;> cases t <;> decide

theorem practitioner_status (s : Service) (e : Option Level) (k : FactStatus) :
    practitioner s e k =
      if e = some .absent ∨ k = .negated ∨
        ((s = .prenatal ∨ s = .genetic) ∧ (e = some .county ∨ e = some .city))
      then .negated else if e = none then .undetermined else k := by
  cases e with
  | none => cases s <;> cases k <;> decide
  | some l => cases l <;> cases s <;> cases k <;> decide

theorem access_iff (s : Service) (c t : FactStatus) (p e : Option Level) (k : FactStatus) :
    access s c t p e k = .established ↔
      (c = .established ∧ t = .established ∧
        (p = some .county ∨ p = some .city ∨ p = some .province)) ∧
      (k = .established ∧ (e = some .province ∨
        ((s = .premarital ∨ s = .ligation ∨ s = .termination) ∧
          (e = some .county ∨ e = some .city)))) := by
  rw [access, FactStatus.and_eq_established_iff]
  apply and_congr
  · rw [institution, FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff,
        and_assoc]
    cases p with
    | none => simp [authority]
    | some l => cases l <;> simp [authority]
  · cases e with
    | none => cases s <;> cases k <;> decide
    | some l => cases l <;> cases s <;> cases k <;> decide

theorem access_pending (s : Service) (c t : FactStatus) (p e : Option Level) (k : FactStatus) :
    access s c t p e k = .undetermined ↔
      institution c t p ≠ .negated ∧ practitioner s e k ≠ .negated ∧
      (institution c t p = .undetermined ∨ practitioner s e k = .undetermined) := by
  unfold access
  cases institution c t p <;> cases practitioner s e k <;> decide

example :
    accessRule.expected .prenatal .established .established
      (some .province) (some .province) .established = .established ∧
    accessRule.expected .prenatal .established .established
      (some .province) (some .county) .established = .negated ∧
    access .premarital .established .established (some .county) (some .county) .established = .established ∧
    access .genetic .established .established none (some .province) .established = .undetermined ∧
    access .prenatal .established .established (some .absent) (some .province) .established = .negated := by
  decide

/-- 同一人员。falseProof 指违反本法出具有关虚假医学证明。
identification 是对胎儿进行性别鉴定，technical 仅指该次手段。
otherBreach 是该次鉴定另有违反本法的依据，不能填入无关违法。 -/
@[legal_model] structure CaseFacts where
  worker : FactStatus
  falseProof : FactStatus
  identification : FactStatus
  technical : FactStatus
  need : FactStatus
  otherBreach : FactStatus
  serious : FactStatus

@[legal_model] def forbidden (f : CaseFacts) :=
  f.identification.and (f.technical.and f.need.not)

@[legal_model] def discipline (f : CaseFacts) :=
  f.worker.and (f.falseProof.or ((forbidden f).or (f.identification.and f.otherBreach)))

@[legal_model] def cancellation (f : CaseFacts) :=
  (discipline f).and f.serious

@[legal_model] def banRule :=
  LegalModel.mk { source := art32p2, methods := [.literal]
                  conclusion := "严禁任何主体采用技术手段鉴定胎儿性别，医学上确有需要的除外。"
                  scopeNote := "排除本款禁止不等于全面许可。"
                  externalFacts := ["是否鉴定、技术手段、医学必要性。"] } forbidden

@[legal_model] def disciplineRule :=
  LegalModel.mk { source := art37p1
                  supporting := [⟨art32p2, .relatedProvision, "鉴定违法的一种依据及其例外。"⟩]
                  methods := [.literal, .systematic]
                  conclusion := "从事母婴保健工作的人员任一列举违法成立，由医疗保健机构或者卫生行政部门根据情节给予行政处分，严重时依法取消执业资格。"
                  scopeNote := "只判触发，不选处分种类、机关或推定已经执行。"
                  externalFacts := ["人员身份、虚假证明违法性、鉴定事实及违法依据、情节严重程度。"] }
    (discipline, cancellation)

-- 核对禁止规则的医学例外以及处分规则的两个输出，避免把取消资格和处分的触发条件混同。
example (f : CaseFacts) : banRule.expected f = forbidden f := rfl

example (f : CaseFacts) :
    ((disciplineRule.expected).1 f, (disciplineRule.expected).2 f) =
      (discipline f, (discipline f).and f.serious) := rfl

theorem forbidden_status (f : CaseFacts) :
    forbidden f =
      if f.need = .established ∨ f.identification = .negated ∨ f.technical = .negated
      then .negated else if f.need = .negated ∧ f.identification = .established ∧
        f.technical = .established then .established else .undetermined := by
  obtain ⟨_, _, i, t, n, _, _⟩ := f
  cases i <;> cases t <;> cases n <;> rfl

theorem discipline_iff (f : CaseFacts) :
    discipline f = .established ↔ f.worker = .established ∧
      (f.falseProof = .established ∨
        ((f.identification = .established ∧
          f.technical = .established ∧ f.need = .negated) ∨
        (f.identification = .established ∧ f.otherBreach = .established))) := by
  simp only [discipline, forbidden, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem discipline_negated_iff (f : CaseFacts) :
    discipline f = .negated ↔ f.worker = .negated ∨
      (f.falseProof = .negated ∧
        ((f.identification = .negated ∨ f.technical = .negated ∨ f.need = .established) ∧
         (f.identification = .negated ∨ f.otherBreach = .negated))) := by
  simp only [discipline, forbidden, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem discipline_pending_iff (f : CaseFacts) :
    discipline f = .undetermined ↔
      (f.worker = .undetermined ∧ (f.falseProof ≠ .negated ∨ forbidden f ≠ .negated ∨
        (f.identification ≠ .negated ∧ f.otherBreach ≠ .negated))) ∨
      (f.worker ≠ .negated ∧
        f.falseProof.or ((forbidden f).or (f.identification.and f.otherBreach)) = .undetermined) := by
  rw [discipline, FactStatus.and_eq_undetermined_iff]
  simp only [Ne, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]
  grind

theorem cancellation_status (f : CaseFacts) :
    cancellation f =
      if discipline f = .negated ∨ f.serious = .negated then .negated
      else if discipline f = .established then f.serious else .undetermined := by
  unfold cancellation
  cases discipline f <;> cases f.serious <;> decide

/-- 无其他违法依据时，医学需要待核既不证明违法，也不排除违法。 -/
theorem need_controls (need severe : FactStatus) :
    let f : CaseFacts := ⟨.established, .negated, .established, .established,
      need, .negated, severe⟩
    discipline f = need.not ∧ cancellation f = need.not.and severe := by
  cases need <;> cases severe <;> decide

theorem independent_proof (f : CaseFacts) (hw : f.worker = .established)
    (hp : f.falseProof = .established) :
    discipline f = .established ∧ cancellation f = f.serious := by
  have h := (discipline_iff f).mpr ⟨hw, Or.inl hp⟩
  refine ⟨h, ?_⟩
  rw [cancellation, h]
  cases f.serious <;> rfl

example :
    let f : CaseFacts := ⟨.established, .negated, .established, .established,
      .established, .negated, .established⟩
    banRule.expected f = .negated ∧
    disciplineRule.expected.2 f = .negated ∧
    disciplineRule.expected.1 { f with need := .negated, serious := .negated } = .established ∧
    disciplineRule.expected.2 { f with need := .negated, serious := .negated } = .negated ∧
    cancellation { f with otherBreach := .established } = .established ∧
    discipline { f with need := .undetermined } = .undetermined ∧
    discipline { f with worker := .negated, need := .negated } = .negated ∧
    cancellation { f with falseProof := .established, serious := .undetermined } = .undetermined := by
  decide

end CnLaw.Semantics.Social.MaternalInfantHealth.Practice
