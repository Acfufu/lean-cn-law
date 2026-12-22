import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Establishment

/-!
# 《中华人民共和国学前教育法》财政投入与监督公开
2024-11-08 通过，2025-06-01 施行。第60、61条核投入与预算，第71至74条核监督与公开。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html

逐项核对同一期间、同一事项。主体不符或未核定时不评价其履行情况。
事实冲突的单项记未定。只复用 Level 的县级相对位置，不引入其他法律的机关权限。
-/

namespace CnLaw.Semantics.Administrative.Preschool.FiscalOversight
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (Level)

@[legal_auxiliary "仅当索引条件已确认时才返回所查值，避免把范围外输入当作否定"]
private def scopedValue (key value : FactStatus) : FactStatus :=
  if key = .established then value else .undetermined

@[legal_auxiliary "以否定优先、全真次之的独立真值表检验三值合取"]
private def joint (a b : FactStatus) : FactStatus :=
  if a = .negated ∨ b = .negated then .negated
  else if a = .established ∧ b = .established then .established
  else .undetermined

@[legal_auxiliary "任意两个三值输入上的真值表等价"]
private theorem joint_spec (a b : FactStatus) : a.and b = joint a b := by
  cases a <;> cases b <;> decide

/-- 各级人民政府的投入结构、增投及同级比例三项是否共同满足。 -/
@[legal_model] def fiscalEffort :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 60 "2"
       "各级人民政府应当优化教育财政投入支出结构，加大学前教育财政投入，确保财政性学前教育经费在同级财政性教育经费中占合理比例，"
     methods := [.literal]
     conclusion := "加大投入与同级占比合理分别核实，不能相互替代。"
     scopeNote := "不设统一百分比，不评价事业发展成效。"
     externalFacts := ["依次核定政府身份、结构优化、增投及同级财政性教育经费中的合理占比。"] },
   fun gov optimized increased reasonable =>
     scopedValue gov (optimized.and (increased.and reasonable))⟩

theorem preschool_effort_test (g o i r : FactStatus) :
    fiscalEffort.expected g o i r =
      if g = .established then joint (joint o i) r else .undetermined := by
  cases g <;> cases o <;> cases i <;> cases r <;> decide

theorem preschool_raise_alone (o : FactStatus) :
    fiscalEffort.expected .established o .established .negated = .negated := by
  cases o <;> rfl

/-- 学前教育财政补助经费分别入预算的要求。 -/
@[legal_model] def budgetEntry :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 61 "1"
       "学前教育财政补助经费按照中央与地方财政事权和支出责任划分原则，分别列入中央和地方各级预算。"
     methods := [.literal]
     conclusion := "分别列入要求中央和地方各级预算都按分工落实。"
     scopeNote := "核整体预算安排，不要求同一笔经费重复列支，不评价转移支付和省级分担机制。"
     externalFacts := ["依次核分工是否符合划分原则、中央列入、地方各级列入。"] },
   fun allocation central localBudgets =>
     allocation.and (central.and localBudgets)⟩

theorem preschool_budget_test (a c l : FactStatus) :
    budgetEntry.expected a c l =
      if a = .negated ∨ c = .negated ∨ l = .negated then .negated
      else if a = .established ∧ c = .established ∧ l = .established then .established
      else .undetermined := by
  cases a <;> cases c <;> cases l <;> decide

/-- 预算列入齐备仍不能代替第60条的合理占比。 -/
theorem preschool_budget_without_ratio :
    budgetEntry.expected .established .established .established = .established ∧
    fiscalEffort.expected .established .established .established .undetermined =
      .undetermined := by decide

/-- 预算管理和审计监督两项制度是否均已建立健全。 -/
@[legal_model] def fundControls :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 71 "1"
       "县级以上人民政府及其有关部门应当建立健全学前教育经费预算管理和审计监督制度。"
     methods := [.literal]
     conclusion := "县级以上含县级，两项制度缺一即未全部落实。"
     scopeNote := "逐个检查政府或其有关部门，不涉及经费侵占等行为。"
     externalFacts := ["政府或其有关部门身份、所属政府层级、预算管理制度、审计监督制度。"] },
   fun role level management audit =>
     match level with
     | some .county | some .aboveCounty => scopedValue role (management.and audit)
     | _ => .undetermined⟩

theorem preschool_controls_test (r : FactStatus) (l : Option Level) (a b : FactStatus) :
    fundControls.expected r l a b =
      if r = .established ∧ (l = some .county ∨ l = some .aboveCounty) then joint a b else .undetermined := by
  cases l with
  | none => simp [fundControls]
  | some k => cases k <;> cases r <;> simp [fundControls, scopedValue, joint_spec]

/-- 单查政府学前教育财政投入信息的定期公布和更新。 -/
@[legal_model] def investmentNotice :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 72 "1"
       "县级人民政府教育行政部门应当建立健全各类幼儿园基本信息备案及公示制度，利用互联网等方式定期向社会公布并更新政府学前教育财政投入"
     methods := [.literal]
     conclusion := "县级限定主体层级，公布与更新均须落实，互联网只是方式之一。"
     scopeNote := "不推定周期长度，不核备案公示制度和其他信息。"
     externalFacts := ["教育行政部门身份、所属政府层级、通过适当方式定期向社会公布及定期更新的事实。"] },
   fun role level published updated =>
     match level with
     | some .county => scopedValue role (published.and updated)
     | _ => .undetermined⟩

theorem preschool_notice_test (r : FactStatus) (l : Option Level) (a b : FactStatus) :
    investmentNotice.expected r l a b =
      if r = .established ∧ l = some .county then joint a b else .undetermined := by
  cases l with
  | none => simp [investmentNotice]
  | some k => cases k <;> cases r <;> simp [investmentNotice, scopedValue, joint_spec]

/-- 核本条督导报告是否定期向社会公开。 -/
@[legal_model] def reportAccess :
    LegalModel (FactStatus → Option Level → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 73 "1"
       "县级以上人民政府教育督导机构对学前教育工作执行法律法规情况、保育教育工作等进行督导。督导报告应当定期向社会公开。"
     methods := [.literal]
     conclusion := "县级以上含县级。报告的公开对象与周期分别核实。"
     scopeNote := "以相应督导报告为对象，不指定实际发布者，不评价督导内容。"
     externalFacts := ["出具报告的政府教育督导机构身份、所属政府层级、向社会公开、公开符合定期要求。"] },
   fun role level publicAccess regular =>
     match level with
     | some .county | some .aboveCounty => scopedValue role (publicAccess.and regular)
     | _ => .undetermined⟩

theorem preschool_report_test (r : FactStatus) (l : Option Level) (a b : FactStatus) :
    reportAccess.expected r l a b =
      if r = .established ∧ (l = some .county ∨ l = some .aboveCounty) then joint a b else .undetermined := by
  cases l with
  | none => simp [reportAccess]
  | some k => cases k <;> cases r <;> simp [reportAccess, scopedValue, joint_spec]

/-- 省级教育行政部门的评估范围及结果公布两项检查。 -/
@[legal_model] def assessmentAccess :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 74 "1"
       "省级人民政府教育行政部门应当完善幼儿园质量评估标准，健全幼儿园质量评估监测体系，将各类幼儿园纳入质量评估范畴，并向社会公布评估结果。"
     methods := [.literal]
     conclusion := "各类园均纳入与向社会公布结果并列，不以纳入推定公开。"
     scopeNote := "只核后两项，不核指南、标准与监测体系，不附加定期要求。"
     externalFacts := ["省级人民政府教育行政部门身份、各类园全部纳入、向社会公布评估结果。"] },
   fun provincial inclusive published =>
     scopedValue provincial (inclusive.and published)⟩

theorem preschool_assessment_test (p i d : FactStatus) :
    assessmentAccess.expected p i d =
      if p = .established then joint i d else .undetermined := by
  cases p <;> simp [assessmentAccess, scopedValue, joint_spec]


/-- 县级和更高层级的对照。第72条不能沿用第71、73条的层级范围。 -/
theorem preschool_county_routes (a b : FactStatus) :
    investmentNotice.expected .established (some .county) a b = joint a b ∧
    investmentNotice.expected .established (some .aboveCounty) a b = .undetermined ∧
    fundControls.expected .established (some .aboveCounty) a b = joint a b ∧
    reportAccess.expected .established (some .aboveCounty) a b = joint a b := by
  simp [preschool_notice_test, preschool_controls_test, preschool_report_test]

theorem preschool_level_missing (r a b : FactStatus) :
    investmentNotice.expected r none a b = .undetermined ∧
    fundControls.expected r none a b = .undetermined ∧
    reportAccess.expected r none a b = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

/-- 三份不同材料。即便督导报告已经定期公开，投入信息仍可能漏更新，评估结果仍可能待核。 -/
theorem preschool_disclosures_distinct :
    reportAccess.expected .established (some .county) .established .established = .established ∧
    investmentNotice.expected .established (some .county) .established .negated = .negated ∧
    assessmentAccess.expected .established .established .undetermined = .undetermined := by decide

example :
    [fiscalEffort.reading, budgetEntry.reading, fundControls.reading, investmentNotice.reading,
     reportAccess.reading, assessmentAccess.reading].map (fun r =>
       (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map (fun t => (t.source.provision.article, t.source.provision.paragraph)))) =
    [(60,"2",[]), (61,"1",[]), (71,"1",[]), (72,"1",[]), (73,"1",[]), (74,"1",[])] := rfl

end CnLaw.Semantics.Administrative.Preschool.FiscalOversight
