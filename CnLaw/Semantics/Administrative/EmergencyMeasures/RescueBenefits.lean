import CnLaw.Semantics.Administrative.EmergencyResponse.FalseInformation
import CnLaw.Kernel.LegalModel.Builders

/-!
# 应急救援、协助维持秩序期间的待遇与救援伤病保障

《中华人民共和国突发事件应对法》第90、91条，2024-06-28修订，2024-11-01施行。
https://wjw.fj.gov.cn/xxgk/fgwj/flfg/202407/t20240701_6477186.htm
逐人、逐期间核对。单位的待遇保障、补助权限与政府的救援保障分别判断。
-/

namespace CnLaw.Semantics.EmergencyResponse.RescueBenefits
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Clause where
  | continuity | allowance | casualty | medical
  deriving DecidableEq, Repr

@[legal_model] def continuityClause : LegalModel (List Clause) :=
  (family.source .revised2024 90 "1"
    "公民参加应急救援工作或者协助维护社会秩序期间，其所在单位应当保证其工资待遇和福利不变，并可以按照规定给予相应补助。").literalModel
    "所在单位保证工资待遇和福利不变。" "第90条第1款前段，保留整句。" [.continuity]

@[legal_model] def continuityMap : LegalModel.EnumerationMapping continuityClause :=
  continuityClause.mapSingleExplicit
    "公民参加应急救援工作或者协助维护社会秩序期间，其所在单位应当保证其工资待遇和福利不变" [.continuity]

@[norm_projection] def continuityProjection : LegalModel.EnumerationProjection continuityClause :=
  continuityMap.statement .duty "公民所在单位"
    (variants := [(fun _ => "保证其工资待遇不变", none)])
    (decode := continuityMap.decodeWrapped "公民参加应急救援工作或者协助维护社会秩序期间，其所在单位应当" "")
    (prerequisites := ["公民参加应急救援工作或者协助维护社会秩序期间"])
    (proceduralTiming := some "参加应急救援工作或者协助维护社会秩序期间")

@[legal_model] def allowanceClause : LegalModel (List Clause) :=
  (family.source .revised2024 90 "1" "并可以按照规定给予相应补助。").literalModel
    "按规定补助属于可选措施。" "第90条第1款后段，主体及期间承接前段。" [.allowance]

@[legal_model] def allowanceMap : LegalModel.EnumerationMapping allowanceClause :=
  allowanceClause.mapSingleExplicit "并可以按照规定给予相应补助" [.allowance]

@[norm_projection] def allowanceProjection : LegalModel.EnumerationProjection allowanceClause :=
  allowanceMap.statement .permission "公民所在单位"
    (variants := [(fun _ => "应当按照规定给予相应补助", none)])
    (decode := allowanceMap.decodeExact "可以按照规定给予相应补助" "并可以按照规定给予相应补助")
    (prerequisites := ["公民参加应急救援工作或者协助维护社会秩序期间"])
    (proceduralTiming := some "参加应急救援工作或者协助维护社会秩序期间")

@[legal_model] def publicClause : LegalModel (List Clause) :=
  (family.source .revised2024 91 "1"
    "县级以上人民政府对在应急救援工作中伤亡的人员依法落实工伤待遇、抚恤或者其他保障政策，并组织做好应急救援工作中致病人员的医疗救治工作。").literalModel
    "救援伤亡的保障与救援中致病的救治分别核对。" "第91条第1款两项义务并列。"
    [.casualty, .medical]

@[legal_model] def publicMap : LegalModel.EnumerationMapping publicClause :=
  publicClause.mapEntries
    [("县级以上人民政府对在应急救援工作中伤亡的人员依法落实工伤待遇、抚恤或者其他保障政策", [.casualty]),
     ("并组织做好应急救援工作中致病人员的医疗救治工作", [.medical])]

@[norm_projection] def publicProjection : LegalModel.EnumerationProjection publicClause :=
  publicMap.statement .duty "县级以上人民政府"
    (decode := publicMap.decodeParts "，" ["县级以上人民政府对在应急救援工作中伤亡的人员", ""])
    (prerequisites := ["在应急救援工作中伤亡"])
    (wrongActors := ["公民所在单位"])
    (variants := [(fun _ => "依法落实工伤待遇、抚恤或者其他保障政策", none)])

/-- 同一公民及其所在单位的期间判断，任一活动即足够。 -/
@[legal_model] def during : LegalModel (FactStatus → FactStatus → FactStatus) :=
  continuityClause.reading.source.literalModel
    "参加应急救援工作或者协助维护社会秩序期间触发单位义务，并进入可补助范围。"
    "两种活动可重合，均不以发生伤病为前提。"
    (fun rescue order => rescue.or order)
    (externalFacts := ["所核期间是否参加应急救援、是否协助维护社会秩序。"])

/-- 同一核算口径的工资金额，以分计，另列补助不计入工资。
金额是否可比、是否属于工资待遇要素须先外核，无法确定时用 none。 -/
@[legal_model] structure Pay where
  referenceFen : Option Nat
  periodFen : Option Nat
  otherTermsUnchanged : FactStatus
  welfareUnchanged : FactStatus

@[legal_model] def amount : LegalModel (Option Nat → Option Nat → FactStatus) :=
  continuityClause.reading.source.literalModel
    "对可比工资金额作相等核对，缺失一侧即待核。"
    "只比较已认定为应保持不变的金额，不推算工资基数，不以差额直接认定违法。"
    (fun before current => match before, current with
      | some b, some c => .ofBool (decide (b = c))
      | _, _ => .undetermined)
    (externalFacts := ["同口径基准及期间工资金额，单位为分。"])

@[legal_model] def unchanged : LegalModel (Pay → FactStatus) :=
  continuityClause.reading.source.literalModel
    "金额、其他工资待遇和福利均保持不变，才确认本项履行。"
    "核对待遇本身，不用补助冲抵变动。"
    (fun p => (amount.expected p.referenceFen p.periodFen).and
      (p.otherTermsUnchanged.and p.welfareUnchanged))
    (externalFacts := ["工资的两期数据、其他工资待遇及福利的变化情况。"])

@[legal_model, legal_non_action] inductive Choice where
  | noGrant
  | grant (fen : Nat) (underRules : FactStatus)
  | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "补助选择尚未查明的证据状态，非条文列举的选择"] Choice.unknown

/-- 在适用期间内，仅核对第90条所列补助选择。 -/
@[legal_model] def allowance : LegalModel (Choice → FactStatus) :=
  allowanceClause.reading.source.literalModel
    "本条允许不发补助。发放时另核是否按规定给予相应补助。"
    "不设补助上限或下限，其他规范是否要求给付另核。"
    (fun choice => match choice with
      | .noGrant => .established
      | .grant _ underRules => underRules
      | .unknown => .undetermined)
    (supporting := [⟨continuityClause.reading.source, .relatedProvision, "所在单位及适用期间。"⟩])
    (externalFacts := ["补助选择、金额和是否按规定给予相应补助。"])

/-- 用一分作已核合规给付的实例，检验“可以”容纳两种选择。金额不设门槛。 -/
@[legal_model] def choiceScope : LegalModel (List Choice) :=
  ⟨allowance.reading,
    [Choice.noGrant, .grant 1 .established, .grant 1 .negated,
      .grant 1 .undetermined, .unknown].filter fun c => allowance.expected c == .established⟩

@[legal_model] def choiceMap : LegalModel.EnumerationMapping choiceScope :=
  choiceScope.mapSingleExplicit "可以按照规定给予相应补助" [.noGrant, .grant 1 .established]

@[legal_model] def employer : LegalModel (FactStatus → FactStatus → Pay → Choice → FactStatus) :=
  continuityClause.reading.source.literalModel
    "本条期间内，分别查待遇保持和补助选择，两项都通过才确认符合。"
    "期间不明或不在期间内不评价该方案，不把未触发视为履行。"
    (fun rescue order p choice =>
      if during.expected rescue order = .established then
        (unchanged.expected p).and (allowance.expected choice)
      else .undetermined)
    (externalFacts := ["参加救援或协助维护秩序的期间、待遇证据与补助方案。"])

/-- 只分类人民政府，县级本身在内。 -/
@[legal_model, legal_non_action] inductive Level where
  | belowCounty | county | aboveCounty | unknown
  deriving DecidableEq, Repr

attribute [legal_auxiliary "低于县级的政府在第91条主体范围之外"] Level.belowCounty
attribute [legal_auxiliary "人民政府的层级尚未查明，非政府层级"] Level.unknown

@[legal_model] structure PublicDuties where
  implementPolicy : FactStatus
  organizeTreatment : FactStatus
  deriving DecidableEq

/-- 伤、亡、致病三个输入各自包含“在应急救援工作中”的联系。
例如事后才核定病因，不要求核定时仍在救援期间。 -/
@[legal_model] def government : LegalModel
    (Level → FactStatus → FactStatus → FactStatus → PublicDuties) :=
  publicClause.reading.source.literalModel
    "县级以上人民政府对救援伤亡落实法定保障，对救援中致病组织医疗救治，两者可并存。"
    "只判本条触发。工伤待遇、抚恤或者其他保障政策的具体适用依法另核。"
    (fun level injury death illness =>
      let eligible : FactStatus := match level with
        | .county | .aboveCounty => .established
        | .belowCounty => .negated
        | .unknown => .undetermined
      ⟨eligible.and (injury.or death), eligible.and illness⟩)
    (externalFacts := ["政府层级、应急救援工作中受伤、死亡及致病情况。"])

/-- 固定救援受伤和致病均已确认，核对两项义务共同的政府层级范围。 -/
@[legal_model] def levelScope : LegalModel (List Level) :=
  ⟨government.reading,
    [Level.belowCounty, .county, .aboveCounty, .unknown].filter fun l =>
      let duties := government.expected l .established .negated .established
      duties.implementPolicy == .established && duties.organizeTreatment == .established⟩

@[legal_model] def levelMap : LegalModel.EnumerationMapping levelScope :=
  levelScope.mapSingleExplicit "县级以上人民政府" [.county, .aboveCounty]

theorem period_status (r o : FactStatus) :
    during.expected r o =
      if r = .established ∨ o = .established then .established
      else if r = .negated ∧ o = .negated then .negated else .undetermined := by
  cases r <;> cases o <;> rfl

theorem amount_status (b c : Option Nat) :
    amount.expected b c =
      if b = none ∨ c = none then .undetermined
      else if b = c then .established else .negated := by
  cases b <;> cases c <;>
    simp [amount, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.ofBool]
  split <;> simp_all

theorem continuity_iff (p : Pay) :
    (unchanged.expected p = .established ↔
      amount.expected p.referenceFen p.periodFen = .established ∧
      p.otherTermsUnchanged = .established ∧ p.welfareUnchanged = .established) ∧
    (unchanged.expected p = .negated ↔
      amount.expected p.referenceFen p.periodFen = .negated ∨
      p.otherTermsUnchanged = .negated ∨ p.welfareUnchanged = .negated) := by
  simp [unchanged, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem choice_status (fen : Nat) (rules : FactStatus) :
    allowance.expected .noGrant = .established ∧
    allowance.expected (.grant fen rules) = rules ∧
    allowance.expected .unknown = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

theorem employer_status (r o : FactStatus) (p : Pay) (c : Choice) :
    employer.expected r o p c =
      if r = .established ∨ o = .established then
        if unchanged.expected p = .negated ∨ allowance.expected c = .negated then .negated
        else if unchanged.expected p = .established ∧ allowance.expected c = .established
          then .established else .undetermined
      else .undetermined := by
  change (if during.expected r o = .established then
    (unchanged.expected p).and (allowance.expected c) else .undetermined) = _
  rw [period_status]
  by_cases h : r = .established ∨ o = .established
  · rw [ite_eq_left h, ite_eq_left h, ite_eq_left rfl]
    cases unchanged.expected p <;> cases allowance.expected c <;> rfl
  · simp [h]
    split <;> simp

/-- 同口径下，即使补助恰好补足工资差额，总额相同也不保证待遇不变。 -/
theorem exact_offset (r o : FactStatus) (w gap : Nat) (terms welfare : FactStatus)
    (active : r = .established ∨ o = .established) :
    employer.expected r o ⟨some (w + gap), some w, terms, welfare⟩ (.grant gap .established) =
      if gap = 0 then terms.and welfare else .negated := by
  change (if during.expected r o = .established then
    ((amount.expected (some (w + gap)) (some w)).and (terms.and welfare)).and .established
    else .undetermined) = _
  rw [period_status, ite_eq_left active, ite_eq_left rfl, FactStatus.and_established, amount_status]
  by_cases h : gap = 0
  · simp [h, FactStatus.established_and]
  · simp [h, FactStatus.negated_and]

/-- 县级包含在门槛内。否定结论仅限本条的触发条件。 -/
theorem government_iff (l : Level) (i d s : FactStatus) :
    ((government.expected l i d s).implementPolicy = .established ↔
      (l = .county ∨ l = .aboveCounty) ∧ (i = .established ∨ d = .established)) ∧
    ((government.expected l i d s).implementPolicy = .negated ↔
      l = .belowCounty ∨ (i = .negated ∧ d = .negated)) ∧
    ((government.expected l i d s).organizeTreatment = .established ↔
      (l = .county ∨ l = .aboveCounty) ∧ s = .established) ∧
    ((government.expected l i d s).organizeTreatment = .negated ↔
      l = .belowCounty ∨ s = .negated) := by
  cases l <;> simp [government, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 同一救援者的工资被扣而由补助补齐，同时救援致病。伤亡待核不阻断救治。 -/
theorem illness_and_offset (w gap : Nat) (positive : 0 < gap)
    (o i d terms welfare : FactStatus) :
    employer.expected .established o ⟨some (w + gap), some w, terms, welfare⟩
      (.grant gap .established) = .negated ∧
    (government.expected .county i d .established).organizeTreatment = .established := by
  constructor
  · rw [exact_offset _ _ _ _ _ _ (Or.inl rfl)]
    simp [Nat.ne_of_gt positive]
  · exact ((government_iff _ _ _ _).2.2.1).mpr ⟨Or.inl rfl, rfl⟩

/-- 仅协助维护秩序也受保障。未发补助、少一分后补足、福利变动、证据缺失分别核查。 -/
example :
    let p : Pay := ⟨some 300000, some 300000, .established, .established⟩
    employer.expected .negated .established p .noGrant = .established ∧
    employer.expected .negated .established {p with periodFen := some 299999}
      (.grant 1 .established) = .negated ∧
    employer.expected .negated .established {p with welfareUnchanged := .negated}
      (.grant 10000 .established) = .negated ∧
    employer.expected .established .undetermined {p with periodFen := none}
      .noGrant = .undetermined ∧
    employer.expected .established .undetermined {p with periodFen := none}
      (.grant 1 .negated) = .negated ∧
    employer.expected .undetermined .negated p .noGrant = .undetermined ∧
    employer.expected .established .negated p (.grant 1 .undetermined) = .undetermined ∧
    employer.expected .established .negated p (.grant 1 .negated) = .negated := by decide

/-- 县级与低于县级、仅致病、仅死亡、伤病并存和病因待核。 -/
example :
    government.expected .county .negated .negated .established = ⟨.negated, .established⟩ ∧
    government.expected .belowCounty .negated .negated .established = ⟨.negated, .negated⟩ ∧
    government.expected .aboveCounty .negated .established .negated = ⟨.established, .negated⟩ ∧
    government.expected .county .established .negated .established = ⟨.established, .established⟩ ∧
    government.expected .county .established .undetermined .undetermined =
      ⟨.established, .undetermined⟩ ∧
    government.expected .unknown .negated .negated .established = ⟨.negated, .undetermined⟩ := by decide

/-- 不能将规范抽取记录中的伤亡条件扩张到致病人员。 -/
theorem illness_only (l : Level) (h : l = .county ∨ l = .aboveCounty) (s : FactStatus) :
    government.expected l .negated .negated s = ⟨.negated, s⟩ := by
  rcases h with rfl | rfl <;> cases s <;> rfl

end CnLaw.Semantics.EmergencyResponse.RescueBenefits
