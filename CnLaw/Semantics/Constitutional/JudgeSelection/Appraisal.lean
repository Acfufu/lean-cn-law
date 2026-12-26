import CnLaw.Semantics.Constitutional.JudgeSelection.Recusal
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国法官法》第38至41、43、59条
[主席令第二十七号及正文](https://fgw.sh.gov.cn/cmsres/ba/ba3e00dc12b746e2b976406314cf6e0f/efd8e542836561fe73c3d4b87b57fd82.pdf)
2019-04-23 修订，2019-10-01 施行。第42条等次与结果用途复用 Recusal。
-/

namespace CnLaw.Semantics.Constitutional.JudgeSelection.Appraisal
open CnLaw CnLaw.Organization CnLaw.LegalModel
open CnLaw.Semantics.Constitutional.JudgeSelection.Recusal

/-- 核查事项。异议是申请事由，定期增资是制度要求，均不计入考核程序缺项。 -/
@[legal_model, legal_non_action] inductive Check where
  | formed | ownCourt | ownPresident
  | comprehensive | objective | fair | combined
  | performance | ethics | expertise | ability | conduct | performanceFocus
  | written | personal | objection | periodicSystem
  deriving DecidableEq

@[legal_model] def mandate : LegalModel (List Check) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 38 "1"
      "人民法院设立法官考评委员会，负责对本院法官的考核工作。")
    "法院设委员会，委员会对本院法官负责考核。"
    "核查设立和本院管辖两项。"
    [.formed, .ownCourt]

@[legal_model] def mandateTerms : EnumerationMapping mandate :=
  mandate.mapAtoms [("人民法院设立法官考评委员会", .formed), ("负责对本院法官的考核工作", .ownCourt)]

-- 错主体可判不符。词表外的改写无法解码，逐项检验返回 none。
@[norm_projection] def mandateProjection : EnumerationProjection mandate :=
  mandateTerms.statement .authority "人民法院"
    (decode := fun text => do
      guard (text == "设立法官考评委员会，负责对本院法官的考核工作")
      let entries ← ["人民法院设立法官考评委员会", "负责对本院法官的考核工作"].mapM mandateTerms.decode
      return entries.flatten)
    (wrongActors := ["检察机关"])
    (variants := [(fun _ => "设立法官考评委员会，负责对其他法院法官的考核工作", none)])

@[legal_model] def sizes : LegalModel (List Nat) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 39 "1"
      "法官考评委员会的组成人员为五至九人。")
    "人数包括五人和九人两个端点。"
    "核实组成人员总数，不按出席人数计算。"
    [5, 6, 7, 8, 9]

@[legal_model] def sizesTerms : EnumerationMapping sizes :=
  sizes.mapSingle "法官考评委员会的组成人员为五至九人"

@[norm_projection] def sizesProjection : EnumerationProjection sizes :=
  sizesTerms.statement .composition "法官考评委员会"
    (decode := sizesTerms.decodeWrapped "法官考评委员会的")
    (quantityConstraint := some "五至九人")
    (wrongActors := ["检察机关"])
    (variants := [(fun _ => "组成人员为五至十人", none)])

@[legal_model] def chair : LegalModel (List Check) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 39 "2"
      "法官考评委员会主任由本院院长担任。")
    "主任须为本院院长。"
    "单独核对主任身份。"
    [.ownPresident]

@[legal_model] def chairTerms : EnumerationMapping chair :=
  chair.mapSingle "法官考评委员会主任由本院院长担任"

@[norm_projection] def chairProjection : EnumerationProjection chair :=
  chairTerms.statement .composition "法官考评委员会主任"
    (decode := chairTerms.decodeWrapped "法官考评委员会主任")
    (wrongActors := ["检察机关"])
    (variants := [(fun _ => "由本院副院长担任", none)])

@[legal_model] def method : LegalModel (List Check) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 40 "1"
      "对法官的考核，应当全面、客观、公正，实行平时考核和年度考核相结合。")
    "三项标准与两种考核相结合均须核实。"
    "结合情况须核实，不能从有两份记录推定。"
    [.comprehensive, .objective, .fair, .combined]

@[legal_model] def methodTerms : EnumerationMapping method :=
  method.mapAtoms [("对法官的考核，应当全面", .comprehensive), ("客观", .objective), ("公正", .fair),
    ("实行平时考核和年度考核相结合", .combined)]

@[norm_projection] def methodProjection : EnumerationProjection method :=
  methodTerms.statement .duty "考核主体"
    (decode := fun text => do
      guard (text == "对法官的考核应当全面、客观、公正，实行平时考核和年度考核相结合")
      let entries ← ["对法官的考核，应当全面", "客观", "公正", "实行平时考核和年度考核相结合"].mapM methodTerms.decode
      return entries.flatten)
    (wrongActors := ["检察机关"])
    (variants := [(fun _ => "对法官的考核应当全面、客观、公正，只实行年度考核", none)])

@[legal_model] def content : LegalModel (List Check) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 41 "1"
      "对法官的考核内容包括：审判工作实绩、职业道德、专业水平、工作能力、审判作风。重点考核审判工作实绩。")
    "逐项查五项内容，并另查是否重点考核审判工作实绩。"
    "不封闭其他内容，不给重点设置权重。"
    [.performance, .ethics, .expertise, .ability, .conduct, .performanceFocus]

@[legal_model] def contentTerms : EnumerationMapping content :=
  content.mapAtoms [("对法官的考核内容包括：审判工作实绩", .performance), ("职业道德", .ethics),
    ("专业水平", .expertise), ("工作能力", .ability), ("审判作风", .conduct),
    ("重点考核审判工作实绩", .performanceFocus)]

@[norm_projection] def contentProjection : EnumerationProjection content :=
  contentTerms.statement .composition "法官"
    (decode := fun text => do
      guard (text == "考核内容包括审判工作实绩、职业道德、专业水平、工作能力、审判作风，重点考核审判工作实绩")
      let entries ← ["对法官的考核内容包括：审判工作实绩", "职业道德", "专业水平", "工作能力", "审判作风",
        "重点考核审判工作实绩"].mapM contentTerms.decode
      return entries.flatten)
    (wrongActors := ["法官助理"])
    (variants := [(fun _ => "考核内容包括审判工作实绩、职业道德、专业水平、工作能力、审判作风，重点考核职业道德", none)])

-- 同款两条记录共用完整原文，各按关系选取对应句。
@[legal_model] def notice : LegalModel (List Check) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 43 "1"
      "考核结果以书面形式通知法官本人。法官对考核结果如果有异议，可以申请复核。")
    "通知须书面且到本人。"
    "只核结果通知。"
    [.written, .personal]

@[legal_model] def noticeTerms : EnumerationMapping notice :=
  notice.mapSingle "考核结果以书面形式通知法官本人"

@[norm_projection] def noticeProjection : EnumerationProjection notice :=
  noticeTerms.statement .duty "考核主体"
    (decode := noticeTerms.decodeExact
      "以书面形式将考核结果通知法官本人"
      "考核结果以书面形式通知法官本人")
    (paragraphRelations := [.duty, .right])
    (wrongActors := ["检察机关"])
    (variants := [(fun _ => "以口头形式将考核结果通知法官本人", none)])

@[legal_model] def review : LegalModel (List Check) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 43 "1"
      "考核结果以书面形式通知法官本人。法官对考核结果如果有异议，可以申请复核。")
    "对结果有异议可以申请复核。"
    "仅核申请权触发事由，不预测复核结果。"
    [.objection]

@[legal_model] def reviewTerms : EnumerationMapping review :=
  review.mapSingle "法官对考核结果如果有异议，可以申请复核"

@[norm_projection] def reviewProjection : EnumerationProjection review :=
  reviewTerms.statement .right "法官"
    (decode := reviewTerms.decodeExact
      "对考核结果有异议的，可以申请复核"
      "法官对考核结果如果有异议，可以申请复核")
    (paragraphRelations := [.duty, .right])
    (prerequisites := ["对考核结果有异议"])
    (wrongActors := ["法官助理"])
    (variants := [(fun _ => "对考核结果有异议的，应当申请复核", none)])

@[legal_model] def periodic : LegalModel (List Check) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 59 "1"
      "法官实行定期增资制度。")
    "核定期增资制度。"
    "不推算个案周期、金额或晋升决定。"
    [.periodicSystem]

@[legal_model] def periodicTerms : EnumerationMapping periodic :=
  periodic.mapSingle "法官实行定期增资制度"

@[norm_projection] def periodicProjection : EnumerationProjection periodic :=
  periodicTerms.statement .other "法官"
    (decode := periodicTerms.decodeWrapped "法官")
    (wrongActors := ["法官助理"])
    (variants := [(fun _ => "实行不定期增资制度", none)])

@[legal_model] def qualifying : LegalModel (List Grade) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 59 "2"
      "经年度考核确定为优秀、称职的，可以按照规定晋升工资档次。")
    "仅优秀、称职满足本款所列年度等次条件。"
    "限按规定可以晋档，不推断必然晋档或否定其他依据。"
    [.excellent, .competent]

@[legal_model] def qualifyingTerms : EnumerationMapping qualifying :=
  qualifying.mapSingle "经年度考核确定为优秀、称职的，可以按照规定晋升工资档次"

@[norm_projection] def qualifyingProjection : EnumerationProjection qualifying :=
  qualifyingTerms.statement .permission "经年度考核确定为优秀、称职的法官"
    (decode := qualifyingTerms.decodeWrapped "经年度考核确定为优秀、称职的，可以")
    (prerequisites := ["经年度考核确定为优秀、称职"])
    (wrongActors := ["检察机关"])
    (variants := [(fun _ => "自动晋升工资档次", none)])

/-- 第38至41条及第43条第一句。按证据状态列出核查事项，人数另按总数计算。 -/
@[legal_model] def checklist : LegalModel ((Check → FactStatus) → FactStatus → List Check) :=
  LegalModel.literal mandate.reading.source
    "按考评职责、主任身份、方法、内容和通知逐项核对，保留证据未定的项目。"
    "针对一次已有结果的考核，不推定程序瑕疵使结果失效。"
    (fun evidence state =>
      (mandate.expected ++ chair.expected ++ method.expected ++ content.expected ++
        notice.expected).filter fun item => decide (evidence item = state))
    (methods := [.literal, .systematic])
    (supporting := [⟨chair.reading.source, .relatedProvision, "主任"⟩,
      ⟨method.reading.source, .relatedProvision, "方法"⟩,
      ⟨content.reading.source, .relatedProvision, "内容和重点"⟩,
      ⟨notice.reading.source, .relatedProvision, "书面通知本人"⟩])
    (externalFacts := ["各项证据由外部核实，重点判断不由分值推定。"])

/-- 第39条。总人数未明时仍可独立核对主任。 -/
@[legal_model] def composition : LegalModel (Option Nat → FactStatus → FactStatus) :=
  LegalModel.literal sizes.reading.source
    "人数和主任两项同时满足，才符合本条。任一确定不符即可排除。"
    "缺少人数记录与确认人数为零分别处理。"
    (fun count president =>
      match count with
      | none => FactStatus.undetermined.and president
      | some n => (FactStatus.ofBool (decide (n ∈ sizes.expected))).and president)
    (supporting := [⟨chair.reading.source, .relatedProvision, "本院院长担任主任。"⟩])

/-- 第43条第二句。就同一考核结果判断申请复核的事由。 -/
@[legal_model] def mayApply : LegalModel ((Check → FactStatus) → FactStatus) :=
  review.withExpected (fun evidence =>
    review.expected.foldl (fun acc item => acc.and (evidence item)) FactStatus.established)

/-- 第59条第一款只查制度本身，与某一年度能否晋档分别给出。 -/
@[legal_model] def systemCheck : LegalModel ((Check → FactStatus) → FactStatus) :=
  periodic.withExpected (fun evidence =>
    periodic.expected.foldl (fun acc item => acc.and (evidence item)) FactStatus.established)

/-- 第59条第二款。每个候选为年度档案等次及本次引用等次。
资料不全时可以给出全部仍可能的配对。空集、记录冲突或两种结论并存均待核。 -/
@[legal_model] def stepCondition : LegalModel (List (Grade × Grade) → FactStatus) :=
  LegalModel.literal qualifying.reading.source
    "只有非空候选全部支持同一判断时，才确定本款的等次条件。"
    "限同一法官的年度结果。实际办理另依规定，不从定期增资推导个人晋档。"
    (fun candidates =>
      if candidates.isEmpty then .undetermined
      else if candidates.all (fun p =>
        decide (annualBasis.expected .established p.1 p.2 .salary = .established ∧
          p.1 ∈ qualifying.expected)) then .established
      else if candidates.all (fun p =>
        decide (annualBasis.expected .established p.1 p.2 .salary = .established ∧
          p.1 ∉ qualifying.expected)) then .negated
      else .undetermined)
    (methods := [.literal, .systematic])
    (supporting := [⟨LawSource.SourceText.inEdition ⟨"cn_02_026", "2019-04-23"⟩ 42 "2"
        "考核结果作为调整法官等级、工资以及法官奖惩、免职、降职、辞退的依据。",
        .relatedProvision, "第42条工资调整的依据，沿用 annualBasis。"⟩,
      ⟨periodic.reading.source, .relatedProvision, "定期增资制度。"⟩])
    (externalFacts := ["主体和年度范围已核，未能列全可能配对时输入空表。"])

/-- 第38条至第43条所查程序项目的完备性。异议和定期增资不混入程序缺项。 -/
theorem checklist_iff (e : Check → FactStatus) (s : FactStatus) (i : Check) :
    i ∈ checklist.expected e s ↔
      i ≠ .objection ∧ i ≠ .periodicSystem ∧ e i = s := by
  unfold checklist
  simp only [LegalModel.literal, List.mem_filter, decide_eq_true_eq]
  cases i <;> simp [mandate, chair, method, content, notice, LegalModel.literal]

theorem president_and_size (n : Nat) (p : FactStatus) :
    composition.expected (some n) p = (if 5 ≤ n ∧ n ≤ 9 then p else .negated) := by
  change (FactStatus.ofBool (decide (n ∈ [5,6,7,8,9]))).and p = _
  have h : n ∈ [5,6,7,8,9] ↔ 5 ≤ n ∧ n ≤ 9 := by simp; omega
  split
  · next hc => simp [h.mpr hc]; cases p <;> rfl
  · next hc => simp [mt h.mp hc]; cases p <;> rfl

theorem absent_count (p : FactStatus) :
    composition.expected none p = (if p = .negated then .negated else .undetermined) := by
  cases p <;> decide

theorem combined_required (e : Check → FactStatus) :
    .combined ∈ checklist.expected e .negated ↔ e .combined = .negated := by
  simp [checklist_iff]

theorem focus_separate (e : Check → FactStatus) (s : FactStatus) :
    (.performance ∈ checklist.expected e s ∧ .performanceFocus ∉ checklist.expected e s) ↔
      e .performance = s ∧ e .performanceFocus ≠ s := by
  simp [checklist_iff]

theorem review_independent (e : Check → FactStatus) :
    mayApply.expected e = e .objection ∧
    (.personal ∈ checklist.expected e .negated ↔ e .personal = .negated) ∧
    (.written ∈ checklist.expected e .undetermined ↔ e .written = .undetermined) := by
  refine ⟨?_, by simp [checklist_iff]⟩
  change FactStatus.established.and (e .objection) = _
  cases e .objection <;> rfl

/-- 已知等次时，作为调整工资的依据与满足晋档条件有不同外延。 -/
theorem salary_distinction (g : Grade) :
    annualBasis.expected .established g g .salary = .established ∧
    stepCondition.expected [(g,g)] =
      (if g = .excellent ∨ g = .competent then .established else .negated) := by
  cases g <;> decide

/-- 多份证据支持同一侧时保留该侧结论；混合、缺证或不一致时待核。 -/
theorem candidate_consensus (xs : List (Grade × Grade)) :
    stepCondition.expected xs =
      (if xs = [] then .undetermined
       else if ∀ p ∈ xs, p.1 = p.2 ∧ (p.1 = .excellent ∨ p.1 = .competent)
         then .established
       else if ∀ p ∈ xs, p.1 = p.2 ∧ (p.1 = .basic ∨ p.1 = .unsatisfactory)
         then .negated
       else .undetermined) := by
  have pos (p : Grade × Grade) :
      (annualBasis.expected .established p.1 p.2 .salary = .established ∧
        p.1 ∈ qualifying.expected) ↔ p.1 = p.2 ∧ (p.1 = .excellent ∨ p.1 = .competent) := by
    obtain ⟨g,h⟩ := p
    cases g <;> cases h <;> decide
  have neg (p : Grade × Grade) :
      (annualBasis.expected .established p.1 p.2 .salary = .established ∧
        p.1 ∉ qualifying.expected) ↔ p.1 = p.2 ∧ (p.1 = .basic ∨ p.1 = .unsatisfactory) := by
    obtain ⟨g,h⟩ := p
    cases g <;> cases h <;> decide
  simp only [stepCondition, LegalModel.literal, List.isEmpty_iff, List.all_eq_true,
    decide_eq_true_eq, pos, neg]

theorem conflicting_record (g h : Grade) (hne : g ≠ h) :
    stepCondition.expected [(g,h)] = .undetermined := by
  simp [candidate_consensus, hne]

theorem periodic_and_basic (e : Check → FactStatus) :
    systemCheck.expected e = e .periodicSystem ∧
    stepCondition.expected [(.basic,.basic)] = .negated ∧
    mayApply.expected e = e .objection := by
  refine ⟨?_, (salary_distinction .basic).2, (review_independent e).1⟩
  change FactStatus.established.and (e .periodicSystem) = _
  cases e .periodicSystem <;> rfl

example : [4,5,9,10].map (fun n => composition.expected (some n) .established) =
    [.negated, .established, .established, .negated] ∧
    composition.expected (some 7) .negated = .negated ∧
    composition.expected none .established = .undetermined := by decide

example : checklist.expected (fun i =>
    if i = .performanceFocus then .negated else if i = .combined then .undetermined
    else .established) .negated = [.performanceFocus] := by decide

example : mayApply.expected (fun i => if i = .written then .negated else .established) =
    .established ∧ mayApply.expected (fun _ => .undetermined) = .undetermined := by decide

example : stepCondition.expected [] = .undetermined ∧
    stepCondition.expected [(.competent,.competent), (.excellent,.excellent)] = .established ∧
    stepCondition.expected [(.basic,.basic), (.unsatisfactory,.unsatisfactory)] = .negated ∧
    stepCondition.expected [(.competent,.competent), (.basic,.basic)] = .undetermined := by decide

-- 固定抽取语句及对照改写；另由生成核验检查主体、前提、数量和关系。
example : mandateProjection.decode "设立法官考评委员会，负责对本院法官的考核工作" =
    some mandate.expected ∧
    mandateProjection.decode "设立法官考评委员会，负责对其他法院法官的考核工作" = none := by decide

example : sizesProjection.decode "组成人员为五至九人" =
    some sizes.expected ∧
    sizesProjection.decode "组成人员为五至十人" = none := by decide

example : chairProjection.decode "由本院院长担任" =
    some chair.expected ∧
    chairProjection.decode "由本院副院长担任" = none := by decide

example : methodProjection.decode "对法官的考核应当全面、客观、公正，实行平时考核和年度考核相结合" =
    some method.expected ∧
    methodProjection.decode "对法官的考核应当全面、客观、公正，只实行年度考核" = none := by decide

example : contentProjection.decode "考核内容包括审判工作实绩、职业道德、专业水平、工作能力、审判作风，重点考核审判工作实绩" =
    some content.expected ∧
    contentProjection.decode "考核内容包括审判工作实绩、职业道德、专业水平、工作能力、审判作风，重点考核职业道德" = none := by decide +kernel

example : noticeProjection.decode "以书面形式将考核结果通知法官本人" =
    some notice.expected ∧
    noticeProjection.decode "以口头形式将考核结果通知法官本人" = none := by decide

example : reviewProjection.decode "对考核结果有异议的，可以申请复核" =
    some review.expected ∧
    reviewProjection.decode "对考核结果有异议的，应当申请复核" = none := by decide

example : periodicProjection.decode "实行定期增资制度" =
    some periodic.expected ∧
    periodicProjection.decode "实行不定期增资制度" = none := by decide

example : qualifyingProjection.decode "按照规定晋升工资档次" =
    some qualifying.expected ∧
    qualifyingProjection.decode "自动晋升工资档次" = none := by decide

end CnLaw.Semantics.Constitutional.JudgeSelection.Appraisal
