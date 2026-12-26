import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国枪支管理法》第4、20条的监督分工
2015-04-24 第二次修正并施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_03a88157bf8a49c19f6b35a2e3ce5c19.html
区分机关间监督和企业检查。只核职权、义务的适用范围，不推定个案承办权。
-/

namespace CnLaw.Semantics.FirearmsControl.Oversight
open CnLaw CnLaw.Organization

/-- 条文规定的职权或义务类型，不表示已经实施某行为。 -/
@[legal_model, legal_non_action] inductive Mandate where
  | national | territorial | hierarchy | periodicDuty | residentPower
  deriving DecidableEq, Repr

-- 词表覆盖原文分句。错主体可明确比出不符，词表外的谓词改写应拒绝解码。
@[legal_model] def national : LegalModel (List Mandate) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_030", "2015-04-24"⟩ (.ordinary 4) "1"
    "国务院公安部门主管全国的枪支管理工作。").literalModel
    "全国主管归国务院公安部门。" "第4条第1款第1分句。" [.national]

@[legal_model] def nationalMap : LegalModel.EnumerationMapping national :=
  national.mapSingleExplicit "国务院公安部门主管全国的枪支管理工作" [.national]

@[norm_projection] def nationalProjection : LegalModel.EnumerationProjection national :=
  nationalMap.statement .authority "国务院公安部门"
    (decode := nationalMap.decodeWrapped "国务院公安部门")
    (territorialScope := some "全国")
    (wrongActors := ["地方各级人民政府公安机关"])
    (variants := [(fun _ => "主管本行政区域内的枪支管理工作", none)])

@[legal_model] def territorial : LegalModel (List Mandate) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_030", "2015-04-24"⟩ (.ordinary 4) "1"
    "县级以上地方各级人民政府公安机关主管本行政区域内的枪支管理工作。").literalModel
    "县级本级包括在地方主管范围内，限本行政区域。" "第4条第1款第2分句。" [.territorial]

@[legal_model] def localMap : LegalModel.EnumerationMapping territorial :=
  territorial.mapSingleExplicit "县级以上地方各级人民政府公安机关主管本行政区域内的枪支管理工作" [.territorial]

@[norm_projection] def localProjection : LegalModel.EnumerationProjection territorial :=
  localMap.statement .authority "县级以上地方各级人民政府公安机关"
    (decode := localMap.decodeWrapped "县级以上地方各级人民政府公安机关")
    (territorialScope := some "本行政区域内")
    (wrongActors := ["县级以上地方各级人民政府"])
    (variants := [(fun _ => "主管全国的枪支管理工作", none)])

@[legal_model] def hierarchy : LegalModel (List Mandate) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_030", "2015-04-24"⟩ (.ordinary 4) "1"
    "上级人民政府公安机关监督下级人民政府公安机关的枪支管理工作。").literalModel
    "监督方向从上级公安机关到下级公安机关。" "第4条第1款第3分句。" [.hierarchy]

@[legal_model] def hierarchyMap : LegalModel.EnumerationMapping hierarchy :=
  hierarchy.mapSingleExplicit "上级人民政府公安机关监督下级人民政府公安机关的枪支管理工作" [.hierarchy]

@[norm_projection] def hierarchyProjection : LegalModel.EnumerationProjection hierarchy :=
  hierarchyMap.statement .authority "上级人民政府公安机关"
    (decode := hierarchyMap.decodeWrapped "上级人民政府公安机关")
    (wrongActors := ["下级人民政府公安机关"])
    (variants := [(fun _ => "监督上级人民政府公安机关的枪支管理工作", none)])

@[legal_model] def periodicDuty : LegalModel (List Mandate) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_030", "2015-04-24"⟩ (.ordinary 20) "1"
    "公安机关对制造、配售民用枪支的企业制造、配售、储存和帐册登记等情况，必须进行定期检查").literalModel
    "制造或配售企业均在定期检查义务范围。" "第20条第1款第1分句。" [.periodicDuty]

@[legal_model] def periodicDutyMap : LegalModel.EnumerationMapping periodicDuty :=
  periodicDuty.mapSingleExplicit "公安机关对制造、配售民用枪支的企业制造、配售、储存和帐册登记等情况，必须进行定期检查" [.periodicDuty]

@[norm_projection] def periodicDutyProjection : LegalModel.EnumerationProjection periodicDuty :=
  periodicDutyMap.statement .duty "公安机关"
    (decode := periodicDutyMap.decodeExact
      "对制造、配售民用枪支的企业制造、配售、储存和帐册登记等情况进行定期检查"
      "公安机关对制造、配售民用枪支的企业制造、配售、储存和帐册登记等情况，必须进行定期检查")
    (wrongActors := ["企业"])
    (variants := [(fun _ => "仅对制造企业进行定期检查", none)])

@[legal_model] def residentPower : LegalModel (List Mandate) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_030", "2015-04-24"⟩ (.ordinary 20) "1"
    "必要时，可以派专人驻厂对制造企业进行监督、检查。").literalModel
    "必要时对制造企业有驻厂监督检查的裁量权。" "第20条第1款第2分句。" [.residentPower]

@[legal_model] def residentPowerMap : LegalModel.EnumerationMapping residentPower :=
  residentPower.mapSingleExplicit "必要时，可以派专人驻厂对制造企业进行监督、检查" [.residentPower]

@[norm_projection] def residentPowerProjection : LegalModel.EnumerationProjection residentPower :=
  residentPowerMap.statement .authority "公安机关"
    (decode := residentPowerMap.decodeWrapped "必要时，可以")
    (prerequisites := ["必要时"])
    (wrongActors := ["制造企业"])
    (variants := [(fun _ => "派专人驻厂对配售企业进行监督、检查", none)])

/-- 同一公安机关。地方身份与层级分别核实，none 表示与县级的比较未定。
上下级关系指本机关相对于另一被监督公安机关，不能从地域重合推定。 -/
@[legal_model] structure Agency where
  stateCouncilDepartment : FactStatus
  localGovernmentPolice : FactStatus
  relativeToCounty : Option Ordering
  inArea : FactStatus
  superiorToTarget : FactStatus
  deriving DecidableEq, Repr

/-- 同一企业，两个身份均指第20条的民用范围，分别记录，双肯定不表示获准自行销售。 -/
@[legal_model] structure Enterprise where
  maker : FactStatus
  seller : FactStatus
  necessity : FactStatus
  deriving DecidableEq, Repr

/-- 逐项返回法律依据的适用状态，权限成立仍由机关决定是否行使。 -/
@[legal_model] def applies : LegalModel (Agency → Enterprise → Mandate → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_030", "2015-04-24"⟩ (.ordinary 4) "1"
    "国务院公安部门主管全国的枪支管理工作。县级以上地方各级人民政府公安机关主管本行政区域内的枪支管理工作。上级人民政府公安机关监督下级人民政府公安机关的枪支管理工作。").literalModel
    "分别核全国主管、地方属地主管、层级监督和公安机关两类企业检查依据。"
    "限定本法适用且公安机关身份已核实。企业检查只问法定对象与必要性，不分派案件。"
    (fun a e rule => match rule with
      | .national => a.stateCouncilDepartment
      | .territorial =>
        let level : FactStatus := match a.relativeToCounty with
          | some .lt => .negated
          | some .eq | some .gt => .established
          | none => .undetermined
        a.localGovernmentPolice.and (level.and a.inArea)
      | .hierarchy => a.superiorToTarget
      | .periodicDuty => e.maker.or e.seller
      | .residentPower => e.maker.and e.necessity)
    (methods := [.literal, .systematic])
    (supporting := [⟨.inEdition ⟨"cn_04_030", "2015-04-24"⟩ (.ordinary 20) "1"
      "公安机关对制造、配售民用枪支的企业制造、配售、储存和帐册登记等情况，必须进行定期检查；必要时，可以派专人驻厂对制造企业进行监督、检查。",
      .relatedProvision, "企业定期检查为义务，必要时驻厂监督检查为权限。"⟩])
    (externalFacts := ["机关身份、层级、属地和上下级关系。", "企业身份及驻厂必要性。"])

theorem authority_roles (a : Agency) (e : Enterprise) :
    national.expected.map (applies.expected a e) = [a.stateCouncilDepartment] ∧
    hierarchy.expected.map (applies.expected a e) = [a.superiorToTarget] := by
  exact ⟨rfl, rfl⟩

theorem local_limits (a : Agency) (e : Enterprise) :
    (applies.expected a e .territorial = .established ↔
      a.localGovernmentPolice = .established ∧
      (a.relativeToCounty = some .eq ∨ a.relativeToCounty = some .gt) ∧
      a.inArea = .established) ∧
    (applies.expected a e .territorial = .negated ↔
      a.localGovernmentPolice = .negated ∨ a.relativeToCounty = some .lt ∨
      a.inArea = .negated) := by
  simp only [applies, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]
  cases a.relativeToCounty with
  | none => simp
  | some r => cases r <;> simp

theorem county_boundary (e : Enterprise) (s : FactStatus) :
    let office : Agency := ⟨.negated, .established, some .eq, .established, s⟩
    territorial.expected.map (applies.expected office e) = [.established] ∧
    applies.expected { office with relativeToCounty := some .lt } e .territorial = .negated ∧
    applies.expected { office with relativeToCounty := none } e .territorial = .undetermined ∧
    applies.expected { office with inArea := .negated } e .territorial = .negated ∧
    applies.expected { office with inArea := .negated } e .hierarchy = s := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem inspection_limits (a : Agency) (e : Enterprise) :
    (applies.expected a e .periodicDuty = .established ↔
      e.maker = .established ∨ e.seller = .established) ∧
    (applies.expected a e .periodicDuty = .negated ↔
      e.maker = .negated ∧ e.seller = .negated) ∧
    (applies.expected a e .residentPower = .established ↔
      e.maker = .established ∧ e.necessity = .established) ∧
    (applies.expected a e .residentPower = .negated ↔
      e.maker = .negated ∨ e.necessity = .negated) := by
  exact ⟨FactStatus.or_eq_established_iff _ _, FactStatus.or_eq_negated_iff _ _,
    FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _⟩

/-- 定期检查成立而驻厂依据被排除的全部情形，包括两项身份均肯定但无必要性。 -/
theorem duty_without_power (a : Agency) (e : Enterprise) :
    (applies.expected a e .periodicDuty = .established ∧
     applies.expected a e .residentPower = .negated) ↔
    (e.maker = .negated ∧ e.seller = .established) ∨
    ((e.maker = .established ∨ e.seller = .established) ∧ e.necessity = .negated) := by
  rw [(inspection_limits a e).1, (inspection_limits a e).2.2.2]
  cases e.maker <;> simp [and_comm]
  exact fun h _ => h

/-- 同时核对属地主管和企业范围，保留任何未决的属地判断。 -/
theorem local_overlap (a : Agency) (e : Enterprise)
    (h : applies.expected a e .residentPower = .established) :
    applies.expected a e .periodicDuty = .established ∧
    (applies.expected a e .territorial).and (applies.expected a e .periodicDuty) =
      applies.expected a e .territorial := by
  have maker := ((inspection_limits a e).2.2.1.mp h).1
  have duty := (inspection_limits a e).1.mpr (Or.inl maker)
  refine ⟨duty, ?_⟩
  rw [duty]
  cases applies.expected a e .territorial <;> rfl

/-- 同一企业两项依据均成立，仍不能反推特定地方公安机关主管。 -/
theorem jurisdiction_independent (sales : FactStatus) (area : FactStatus) :
    let office : Agency := ⟨.negated, .established, some .eq, area, .negated⟩
    let firm : Enterprise := ⟨.established, sales, .established⟩
    applies.expected office firm .residentPower = .established ∧
    applies.expected office firm .periodicDuty = .established ∧
    applies.expected office firm .territorial = area ∧
    applies.expected office firm .hierarchy = .negated := by
  cases sales <;> cases area <;> exact ⟨rfl, rfl, rfl, rfl⟩

theorem mixed_business (a : Agency) (n : FactStatus) :
    let e : Enterprise := ⟨.established, .established, n⟩
    periodicDuty.expected.map (applies.expected a e) = [.established] ∧
    residentPower.expected.map (applies.expected a e) = [n] := by
  cases n <;> exact ⟨rfl, rfl⟩

theorem seller_cases (a : Agency) :
    let onlySeller : Enterprise := ⟨.negated, .established, .established⟩
    let uncertain := { onlySeller with maker := FactStatus.undetermined }
    applies.expected a onlySeller .periodicDuty = .established ∧
    applies.expected a onlySeller .residentPower = .negated ∧
    applies.expected a uncertain .periodicDuty = .established ∧
    applies.expected a uncertain .residentPower = .undetermined ∧
    applies.expected a { uncertain with seller := .negated } .periodicDuty = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

end CnLaw.Semantics.FirearmsControl.Oversight
