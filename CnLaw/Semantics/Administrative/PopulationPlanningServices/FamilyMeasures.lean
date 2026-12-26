import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国人口与计划生育法》第四章的家庭支持与实施权限
第23、33、34条，2021-08-20 第二次修正并施行。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202306/t20230625_3144425.html
每次查一个事项。一个项目可分别查两种支持。未知或冲突的证据留待核实。
-/
namespace CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilyMeasures
open CnLaw CnLaw.Organization CnLaw.Semantics.Constitution.LocalOrgans

@[legal_model, legal_non_action] inductive Measure where
  | funds | technology | training | otherDevelopment
  | loan | workRelief | project | socialRelief | otherPriority
  deriving DecidableEq

@[legal_model, legal_non_action] inductive ChapterProvision where
  | reward | implementingRules
  deriving DecidableEq

@[legal_model] def rewards : LegalModel (List ChapterProvision) :=
  LegalModel.literal (.inEdition ⟨"cn_04_039", "2021-08-20"⟩ 23 "1"
    "国家对实行计划生育的夫妻，按照规定给予奖励。")
    "国家按规定奖励实行计划生育的夫妻。" "具体项目另查规定。" [.reward]

@[legal_model] def rewardTerms :=
  rewards.mapSingleExplicit "国家对实行计划生育的夫妻，按照规定给予奖励。" [.reward]

@[norm_projection] def rewardProjection :=
  rewardTerms.statement .duty "国家"
    (decode := rewardTerms.decodeExact "对实行计划生育的夫妻，按照规定给予奖励"
      "国家对实行计划生育的夫妻，按照规定给予奖励。")
    (prerequisites := ["实行计划生育"]) (wrongActors := ["夫妻"])

@[legal_model] def assistance : LegalModel (List Measure) :=
  LegalModel.literal (.inEdition ⟨"cn_04_039", "2021-08-20"⟩ 33 "1"
    "地方各级人民政府对农村实行计划生育的家庭发展经济，给予资金、技术、培训等方面的支持、优惠；对实行计划生育的贫困家庭，在扶贫贷款、以工代赈、扶贫项目和社会救济等方面给予优先照顾。")
    "按分号区分发展经济的支持、优惠与扶贫等方面的优先照顾。"
    "两个等字分别开放，不相互借用兜底结论。"
    [.funds, .technology, .training, .otherDevelopment, .loan, .workRelief,
     .project, .socialRelief, .otherPriority]

@[legal_model] def assistanceTerms : LegalModel.EnumerationMapping assistance :=
  { entries := [("资金", [.funds]), ("技术", [.technology]), ("培训", [.training]),
      ("等方面的支持、优惠", [.otherDevelopment]), ("扶贫贷款", [.loan]),
      ("以工代赈", [.workRelief]), ("扶贫项目", [.project]), ("社会救济", [.socialRelief]),
      ("等方面给予优先照顾", [.otherPriority])] }

@[legal_model] def assistanceText :=
  assistance.mapSingleExplicit "地方各级人民政府对农村实行计划生育的家庭发展经济，给予资金、技术、培训等方面的支持、优惠；对实行计划生育的贫困家庭，在扶贫贷款、以工代赈、扶贫项目和社会救济等方面给予优先照顾。"
    [.funds, .technology, .training, .otherDevelopment, .loan, .workRelief,
     .project, .socialRelief, .otherPriority]

@[norm_projection] def assistanceProjection :=
  assistanceText.statement .duty "地方各级人民政府"
    (decode := assistanceText.decodeExact
      "对农村实行计划生育的家庭发展经济，给予资金、技术、培训等方面的支持、优惠；对实行计划生育的贫困家庭，在扶贫贷款、以工代赈、扶贫项目和社会救济等方面给予优先照顾"
      "地方各级人民政府对农村实行计划生育的家庭发展经济，给予资金、技术、培训等方面的支持、优惠；对实行计划生育的贫困家庭，在扶贫贷款、以工代赈、扶贫项目和社会救济等方面给予优先照顾。")
    (wrongActors := ["县级以上人民政府"])

@[legal_model] def rules : LegalModel (List ChapterProvision) :=
  LegalModel.literal (.inEdition ⟨"cn_04_039", "2021-08-20"⟩ 34 "1"
    "本章规定的奖励和社会保障措施，省、自治区、直辖市和设区的市、自治州的人民代表大会及其常务委员会或者人民政府可以依据本法和有关法律、行政法规的规定，结合当地实际情况，制定具体实施办法。")
    "只授权就第四章措施制定具体实施办法。" "可以制定，不推断已制定。" [.implementingRules]

@[legal_model] def ruleTerms :=
  rules.mapSingleExplicit "本章规定的奖励和社会保障措施，省、自治区、直辖市和设区的市、自治州的人民代表大会及其常务委员会或者人民政府可以依据本法和有关法律、行政法规的规定，结合当地实际情况，制定具体实施办法。"
    [.implementingRules]

-- i_63 的事项从“依据”开始。章范围保留在整款与下方 authority 的独立检查中。
@[norm_projection] def ruleProjection :=
  ruleTerms.statement .authority "省、自治区、直辖市和设区的市、自治州的人民代表大会及其常务委员会或者人民政府"
    (decode := ruleTerms.decodeExact
      "依据本法和有关法律、行政法规的规定，结合当地实际情况，制定具体实施办法"
      "本章规定的奖励和社会保障措施，省、自治区、直辖市和设区的市、自治州的人民代表大会及其常务委员会或者人民政府可以依据本法和有关法律、行政法规的规定，结合当地实际情况，制定具体实施办法。")
    (wrongActors := ["地方各级人民政府"])

@[legal_model] def makers : LegalModel (List OrgType) :=
  ⟨{ source := rules.reading.source
     methods := [.literal]
     conclusion := "人大、人大常委会、人民政府均列入。"
     scopeNote := "还须核查地域和事项。" },
   [localCongressType, localStandingCommitteeType, localGovernmentType]⟩

@[legal_model] def makerTerms : LegalModel.EnumerationMapping makers :=
  { entries := [("人民代表大会", [localCongressType]), ("其常务委员会", [localStandingCommitteeType]),
      ("人民政府", [localGovernmentType])] }

@[legal_model, legal_organization_use] def makerRefs : OrganizationReferences makerTerms :=
  ⟨fun org => some (.organizationType org)⟩

@[legal_model] def territories : LegalModel (List CnLaw.Semantics.Constitution.LocalOrgans.Unit) :=
  ⟨{ source := rules.reading.source
     methods := [.literal]
     conclusion := "五类行政区划。"
     scopeNote := "市必须另核设区，直辖市单列。" },
   [.province, .autonomousRegion, .municipality, .city, .autonomousPrefecture]⟩

@[legal_model] def territoryTerms : LegalModel.EnumerationMapping territories :=
  { entries := [("省", [.province]), ("自治区", [.autonomousRegion]), ("直辖市", [.municipality]),
      ("设区的市", [.city]), ("自治州", [.autonomousPrefecture])] }

/-- 奖励按夫妻核查，地方帮扶另以家庭为单位。 -/
@[legal_model] def reward : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := rewards.reading.source
     methods := [.literal]
     conclusion := "夫妻身份、实行计划生育和所查奖励规定的条件共同决定该项奖励。"
     scopeNote := "不推定任何特定金额或奖励形式。"
     externalFacts := ["所查规定的其他条件未核定时保留待定。"] },
   fun spouses planning terms => FactStatus.all [spouses, planning, terms]⟩

theorem reward_status (s p t : FactStatus) :
    (reward.expected s p t = .established ↔
      s = .established ∧ p = .established ∧ t = .established) ∧
    (reward.expected s p t = .negated ↔ s = .negated ∨ p = .negated ∨ t = .negated) ∧
    (reward.expected s p t = .undetermined ↔
      (s ≠ .negated ∧ p ≠ .negated ∧ t ≠ .negated) ∧
      (s = .undetermined ∨ p = .undetermined ∨ t = .undetermined)) := by
  cases s <;> cases p <;> cases t <;> decide

@[legal_model] structure Household where
  planning : FactStatus
  rural : FactStatus
  developingEconomy : FactStatus
  poor : FactStatus

/-- 对所查家庭和机关，按每个项目的实际用途分别核对两个“等”。
    residualDev、residualPriority 仅用于未明列项目，有权判断未取得时留待核。 -/
@[legal_model] def support : LegalModel
    (Option OrgType → Household → FactStatus → FactStatus → Measure → FactStatus) :=
  ⟨{ source := assistance.reading.source
     methods := [.literal]
     conclusion := "地方政府对农村家庭发展经济给予支持优惠，对贫困家庭给予优先照顾。"
     scopeNote := "第二分句另起对象，不承接农村或发展经济条件。只判断本条对应职责。"
     externalFacts := ["同一家庭的计生、农村、发展经济和贫困情况。", "机关类型和各未列举事项的归类。"] },
   fun actor h residualDev residualPriority m =>
     let gov := match actor with
       | none => FactStatus.undetermined
       | some a => if a = localGovernmentType then FactStatus.established else .negated
     let dev := h.rural.and h.developingEconomy
     let specific := match m with
       | .funds | .technology | .training => dev
       | .otherDevelopment => dev.and residualDev
       | .loan | .workRelief | .project | .socialRelief => h.poor
       | .otherPriority => h.poor.and residualPriority
     FactStatus.all [gov, h.planning, specific]⟩

theorem listed_support (h : Household) (x y : FactStatus) :
    let check := support.expected (some localGovernmentType) h x y
    let d := h.planning.and (h.rural.and h.developingEconomy)
    let p := h.planning.and h.poor
    check .funds = d ∧ check .technology = d ∧ check .training = d ∧
    check .loan = p ∧ check .workRelief = p ∧ check .project = p ∧ check .socialRelief = p := by
  simp [support, FactStatus.all, FactStatus.and_established, FactStatus.established_and]

theorem residual_limits (h : Household) (x y : FactStatus) :
    let check := support.expected (some localGovernmentType) h x y
    check .otherDevelopment = (check .training).and x ∧
    check .otherPriority = (check .loan).and y := by
  have assoc (a b c : FactStatus) : a.and (b.and c) = (a.and b).and c := by
    cases a <;> cases b <;> cases c <;> decide
  simp [support, FactStatus.all, FactStatus.and_established, FactStatus.established_and, assoc]

theorem actor_limits (h : Household) (x y : FactStatus) (m : Measure) (a : OrgType) :
    support.expected (some a) h x y m =
      (if a = localGovernmentType then support.expected (some localGovernmentType) h x y m
       else .negated) ∧
    support.expected none h x y m =
      FactStatus.undetermined.and (support.expected (some localGovernmentType) h x y m) := by
  by_cases ha : a = localGovernmentType <;>
    simp [support, ha, FactStatus.all, FactStatus.negated_and,
      FactStatus.established_and]

theorem relief_without_rural_status (economy spouses terms : FactStatus) :
    let h : Household := ⟨.established, .negated, economy, .established⟩
    let check := support.expected (some localGovernmentType) h .undetermined .undetermined
    check .socialRelief = .established ∧ check .training = .negated ∧
    check .otherPriority = .undetermined ∧
    reward.expected spouses h.planning terms = spouses.and terms := by
  cases spouses <;> cases terms <;> cases economy <;> decide

example : let h : Household := ⟨.established, .established, .established, .negated⟩
          let q := support.expected (some localGovernmentType) h .undetermined .established
          q .training = .established ∧ q .loan = .negated ∧
          q .otherDevelopment = .undetermined ∧ q .otherPriority = .negated := by decide

example : let h : Household := ⟨.established, .established, .established, .established⟩
          let q := support.expected (some localGovernmentType) h .negated .negated
          q .technology = .established ∧ q .project = .established := by decide

/-- 第34条只在一般市这一支核实是否设区。 -/
@[legal_model] def area : LegalModel
    (Option CnLaw.Semantics.Constitution.LocalOrgans.Unit → FactStatus → FactStatus) :=
  ⟨{ source := territories.reading.source
     methods := [.literal]
     conclusion := "设区的市和自治州分别列举，市辖区自身不因所属市设区而列入。"
     scopeNote := "行政区划类别未知用 none，不能由名称猜测。" },
   fun unit districts => match unit with
     | none => .undetermined
     | some u => (FactStatus.ofBool (territories.expected.contains u)).and
         (if u = .city then districts else .established)⟩

@[legal_model] def authority : LegalModel
    (Option OrgType → Option CnLaw.Semantics.Constitution.LocalOrgans.Unit →
      FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := rules.reading.source
     methods := [.literal]
     conclusion := "机关、区划、第四章事项、法定依据及结合当地实际均须核查。"
     scopeNote := "仅查本条授权，不评价文件效力、其他授权或是否必须制定。"
     externalFacts := ["机关和辖区对应关系按同一机关核实。", "本法和有关法律、行政法规的依据及当地实际另核。"] },
   fun actor unit districts chapter basis localFit =>
     let organ := match actor with
       | none => FactStatus.undetermined
       | some a => FactStatus.ofBool (makers.expected.contains a)
     FactStatus.all [organ, area.expected unit districts, chapter, basis, localFit]⟩

theorem area_limits (d : FactStatus) :
    area.expected (some .province) d = .established ∧
    area.expected (some .autonomousRegion) d = .established ∧
    area.expected (some .municipality) d = .established ∧
    area.expected (some .autonomousPrefecture) d = .established ∧
    area.expected (some .city) d = d ∧
    area.expected (some .municipalDistrict) d = .negated ∧
    area.expected (some .autonomousCounty) d = .negated ∧
    area.expected none d = .undetermined := by
  cases d <;> decide

theorem maker_limits (u : Option CnLaw.Semantics.Constitution.LocalOrgans.Unit)
    (d c b l : FactStatus) :
    let q := fun a => authority.expected a u d c b l
    let rest := FactStatus.all [area.expected u d, c, b, l]
    q (some localCongressType) = rest ∧ q (some localStandingCommitteeType) = rest ∧
    q (some localGovernmentType) = rest ∧ q (some localAuditType) = .negated ∧
    q none = FactStatus.undetermined.and rest := by
  dsimp [authority, FactStatus.all]
  simp [makers, localCongressType, localStandingCommitteeType, localGovernmentType,
    localAuditType, FactStatus.ofBool, FactStatus.established_and, FactStatus.negated_and]

theorem authority_status (a : OrgType) (u : CnLaw.Semantics.Constitution.LocalOrgans.Unit)
    (d c b l : FactStatus) :
    authority.expected (some a) (some u) d c b l =
      if a = localCongressType ∨ a = localStandingCommitteeType ∨ a = localGovernmentType then
        match u with
        | .province | .municipality | .autonomousRegion | .autonomousPrefecture =>
            c.and (b.and l)
        | .city => d.and (c.and (b.and l))
        | _ => .negated
      else .negated := by
  have test : (makers.expected.contains a) = true ↔
      a = localCongressType ∨ a = localStandingCommitteeType ∨ a = localGovernmentType := by
    simp [makers]
  simp only [← test]
  dsimp [authority, FactStatus.all]
  cases makers.expected.contains a <;> cases u <;>
    simp [area, territories, FactStatus.ofBool, FactStatus.and_established,
      FactStatus.established_and, FactStatus.negated_and]

example : authority.expected none none .undetermined .negated .undetermined .undetermined =
    .negated := by decide

example : authority.expected (some localGovernmentType) (some .city)
    .undetermined .established .established .established = .undetermined := by decide

theorem county_support_without_rulemaking (d b l : FactStatus) :
    let gov := some localGovernmentType
    let h : Household := ⟨.established, .negated, .undetermined, .established⟩
    support.expected gov h .undetermined .undetermined .socialRelief = .established ∧
    authority.expected gov (some .county) d .established b l = .negated ∧
    authority.expected gov (some .city) d .established b l = d.and (b.and l) := by
  cases d <;> cases b <;> cases l <;> decide

end CnLaw.Semantics.Administrative.PopulationPlanningServices.FamilyMeasures
