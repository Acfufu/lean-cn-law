import CnLaw.Semantics.Administrative.ServicememberStatusFull.PreferentialCareAndLiability

/-!
# 《中华人民共和国军人地位和权益保障法》第58、59条 军人家庭困难
2021年6月10日通过，2021年8月1日施行。
https://tyjrswt.hunan.gov.cn/tyjrswt/c100258/c100263/c102426/202106/t20210611_19482885.html

以同一家庭同一审查时点为单位。第58条逐事由核因果，第59条第1款逐人核困难。
只核地方人民政府和军队单位应提供的事项，不分配两者间份额，不据缺项直接认定违法。
-/

namespace CnLaw.Semantics.Administrative.ServicememberStatusFull.FamilyHardship

open CnLaw CnLaw.Organization

/-- 一行是一件候选事由与特定基本生活困难的对应关系。第一列核事由实际发生且
属自然灾害、意外事故、重大疾病等范围，第二列核该事由导致该困难，第三列核严重程度。
允许共同原因，无须证明唯一原因。 -/
@[legal_model] structure Incident where
  qualifyingOccurrence : FactStatus
  causedHardship : FactStatus
  severeBasicHardship : FactStatus
  deriving DecidableEq, Repr

/-- 对同一人配对核验身份与所遇困难。入学入托用未成年子女身份，养老用老年人身份。 -/
@[legal_model] structure Need where
  qualifyingPerson : FactStatus
  difficulty : FactStatus
  deriving DecidableEq, Repr

/-- 未列出的可能性另记三态，空记录不自动排除。 -/
@[legal_auxiliary "有限记录上的三值存在量化，余项作为递归基"]
def anyEvidence {α : Type} (test : α → FactStatus) (rest : FactStatus) :
    List α → FactStatus
  | [] => rest
  | x :: xs => (test x).or (anyEvidence test rest xs)

@[legal_auxiliary "存在量化的肯定判据"]
theorem anyEvidence_yes {α : Type} (p : α → FactStatus) (r : FactStatus) (xs : List α) :
    anyEvidence p r xs = .established ↔
      (∃ x ∈ xs, p x = .established) ∨ r = .established := by
  induction xs with
  | nil => simp [anyEvidence]
  | cons x xs ih => simp [anyEvidence, FactStatus.or_eq_established_iff, ih, or_assoc]

@[legal_auxiliary "存在量化的否定判据"]
theorem anyEvidence_no {α : Type} (p : α → FactStatus) (r : FactStatus) (xs : List α) :
    anyEvidence p r xs = .negated ↔
      (∀ x ∈ xs, p x = .negated) ∧ r = .negated := by
  induction xs with
  | nil => simp [anyEvidence]
  | cons x xs ih => simp [anyEvidence, FactStatus.or_eq_negated_iff, ih, and_assoc]

/-- 核查事项的法律性质。前三类核公共义务，末类只核国家鼓励支持范围。 -/
@[legal_model, legal_non_action] inductive Measure where
  | reliefDuty
  | condolenceDuty
  | necessaryHelpDuty
  | socialServicePolicy
  deriving DecidableEq, Repr

/-- 第58条余项指记录外仍有合格事由导致严重基本生活困难，包括“等原因”。 -/
@[legal_model] def emergencyScope : LegalModel (List Measure) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_04_075", "2021-06-10"⟩ (.ordinary 58) "1"
        "地方人民政府和军队单位对因自然灾害、意外事故、重大疾病等原因，基本生活出现严重困难的军人家庭，应当给予救助和慰问。"
     methods := [.literal]
     conclusion := "军人家庭有至少一项法定原因导致基本生活严重困难时，地方人民政府和军队单位应给予救助和慰问。"
     scopeNote := "逐项归因，不跨事件拼接发生、因果及严重程度，不设救助金额。"
     externalFacts := ["军人家庭身份、各事由及归因、基本生活困难严重程度和记录外合格情形。"] }, [.reliefDuty, .condolenceDuty]⟩

@[legal_model] def emergency :
    LegalModel (FactStatus → List Incident → FactStatus → FactStatus) :=
  ⟨emergencyScope.reading,
   fun family rows rest => family.and (anyEvidence
     (fun i : Incident => i.qualifyingOccurrence.and (i.causedHardship.and i.severeBasicHardship))
     rest rows)⟩

theorem emergency_iff (f : FactStatus) (xs : List Incident) (r : FactStatus) :
    (emergency.expected f xs r = .established ↔ f = .established ∧
      ((∃ i ∈ xs, i.qualifyingOccurrence = .established ∧ i.causedHardship = .established ∧
        i.severeBasicHardship = .established) ∨ r = .established)) ∧
    (emergency.expected f xs r = .negated ↔ f = .negated ∨
      ((∀ i ∈ xs, i.qualifyingOccurrence = .negated ∨ i.causedHardship = .negated ∨
        i.severeBasicHardship = .negated) ∧ r = .negated)) := by
  simp [emergency, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    anyEvidence_yes, anyEvidence_no]

/-- 第59条第1款最后一项涵盖其他适格困难及未列记录，不要求严重基本生活困难。 -/
@[legal_model] def helpScope : LegalModel (List Measure) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_04_075", "2021-06-10"⟩ (.ordinary 59) "1"
        "地方人民政府和军队单位对在未成年子女入学入托、老年人养老等方面遇到困难的军人家庭，应当给予必要的帮扶。"
     methods := [.literal]
     conclusion := "军人家庭遇到未成年子女入学入托、老年人养老等困难之一即触发地方人民政府和军队单位必要帮扶义务。"
     scopeNote := "核对每个困难与该人身份，不限定帮扶形式，不直接推出录取或入住资格。"
     externalFacts := ["军人家庭身份、逐人身份及入学入托或养老困难、其余适格困难。"] }, [.necessaryHelpDuty]⟩

@[legal_model] def necessaryHelp :
    LegalModel (FactStatus → List Need → List Need → FactStatus → FactStatus) :=
  ⟨helpScope.reading,
   fun family school care rest => family.and (anyEvidence
     (fun n : Need => n.qualifyingPerson.and n.difficulty) rest (school ++ care))⟩

theorem help_iff (f : FactStatus) (s c : List Need) (r : FactStatus) :
    (necessaryHelp.expected f s c r = .established ↔ f = .established ∧
      ((∃ n ∈ s ++ c, n.qualifyingPerson = .established ∧ n.difficulty = .established) ∨
        r = .established)) ∧
    (necessaryHelp.expected f s c r = .negated ↔ f = .negated ∨
      ((∀ n ∈ s ++ c, n.qualifyingPerson = .negated ∨ n.difficulty = .negated) ∧
        r = .negated)) := by
  simp only [necessaryHelp, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    anyEvidence_yes, anyEvidence_no, iff_self, and_self]

/-- 第59条第2款可在尚无实际捐助时审查拟提供的援助服务。 -/
@[legal_model] def policyScope : LegalModel (List Measure) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_04_075", "2021-06-10"⟩ (.ordinary 59) "2"
        "国家鼓励和支持企业事业单位、社会组织和其他组织以及个人为困难军人家庭提供援助服务。"
     methods := [.literal]
     conclusion := "国家鼓励和支持所列社会力量为困难军人家庭提供援助服务。"
     scopeNote := "针对所列主体的援助服务方案。困难单独核定，不从本款推导社会力量强制给付义务。"
     externalFacts := ["受助家庭的军人家庭身份和本款困难状况。"] }, [.socialServicePolicy]⟩

@[legal_model] def encouragement : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨policyScope.reading,
   fun family hardship => family.and hardship⟩

theorem encouragement_iff (f h : FactStatus) :
    (encouragement.expected f h = .established ↔ f = .established ∧ h = .established) ∧
    (encouragement.expected f h = .negated ↔ f = .negated ∨ h = .negated) :=
  ⟨FactStatus.and_eq_established_iff f h, FactStatus.and_eq_negated_iff f h⟩

-- 与既有模型对照。单一合格原因的因果已证且其余可能均排除时，沿用原判断。
open PreferentialCareAndLiability in
example (f o s : FactStatus) (cause : Art58HardshipCause) :
    emergency.expected f [⟨o, .established, s⟩] .negated =
      art58ReliefAndCondolenceDuty f cause o s := by
  cases cause <;> simp [emergency, anyEvidence, FactStatus.established_and,
    FactStatus.or_negated, art58ReliefAndCondolenceDuty]

-- 两类各一条记录，汇总前逐人核身份。政策范围与已有援助服务要约时的判断一致。
open PreferentialCareAndLiability in
example (f r h : FactStatus) (s c : Need) :
    let old := art59EvaluateAssistance f (s.qualifyingPerson.and s.difficulty)
      (c.qualifyingPerson.and c.difficulty) r h .established
    necessaryHelp.expected f [s] [c] r = old.govAndMilitaryAssistanceDuty ∧
      encouragement.expected f h = old.societyAidEncouraged := by
  simp [necessaryHelp, encouragement, anyEvidence, art59EvaluateAssistance,
    FactStatus.and_established]

@[legal_model] def emergencyMapping : LegalModel.EnumerationMapping emergencyScope :=
  emergencyScope.mapSingleExplicit
    "地方人民政府和军队单位对因自然灾害、意外事故、重大疾病等原因，基本生活出现严重困难的军人家庭，应当给予救助和慰问" [.reliefDuty, .condolenceDuty]

@[norm_projection] def emergencyProjection : LegalModel.EnumerationProjection emergencyScope :=
  emergencyMapping.statement .duty "地方人民政府和军队单位"
    (decode := emergencyMapping.decodeWrapped
      "地方人民政府和军队单位对因自然灾害、意外事故、重大疾病等原因，基本生活出现严重困难的军人家庭，应当")
    (prerequisites := ["因自然灾害、意外事故、重大疾病等原因，基本生活出现严重困难的军人家庭"])
    -- 以下改写在逐字词表外，解码应失败。错主体保留原事项，可直接比出差异。
    (variants := [(fun _ => "给予救助", none), (fun _ => "给予救助或慰问", none)])
    (wrongActors := ["地方人民政府"])

@[legal_model] def helpMapping : LegalModel.EnumerationMapping helpScope :=
  helpScope.mapSingleExplicit
    "地方人民政府和军队单位对在未成年子女入学入托、老年人养老等方面遇到困难的军人家庭，应当给予必要的帮扶" [.necessaryHelpDuty]

@[norm_projection] def helpProjection : LegalModel.EnumerationProjection helpScope :=
  helpMapping.statement .duty "地方人民政府和军队单位"
    (decode := helpMapping.decodeWrapped
      "地方人民政府和军队单位对在未成年子女入学入托、老年人养老等方面遇到困难的军人家庭，应当")
    (prerequisites := ["在未成年子女入学入托、老年人养老等方面遇到困难的军人家庭"])
    (wrongActors := ["个人"])

@[legal_model] def policyMapping : LegalModel.EnumerationMapping policyScope :=
  policyScope.mapSingleExplicit
    "国家鼓励和支持企业事业单位、社会组织和其他组织以及个人为困难军人家庭提供援助服务" [.socialServicePolicy]

@[norm_projection] def policyProjection : LegalModel.EnumerationProjection policyScope :=
  policyMapping.statement .purpose "国家"
    (decode := policyMapping.decodeWrapped "国家")
    (variants := [(fun _ => "要求企业事业单位、社会组织和其他组织以及个人为困难军人家庭提供援助服务", none)])
    (wrongActors := ["企业事业单位"])

/-- 仅记录可归于本案公共义务履行的事项。社会力量参与能否归入履行由外部核定。
必要帮扶按本案全部必要内容核实。 -/
@[legal_model] structure Delivery where
  relief : FactStatus
  condolence : FactStatus
  help : FactStatus
  deriving DecidableEq, Repr

/-- 同一家庭的并行核查。公共义务项值表示“已触发且尚未履行”，政策项值表示方案
受鼓励支持。未履行并不当然等于逾期。义务是否触发可单查 emergency 和 necessaryHelp。 -/
@[legal_model] def review :
    LegalModel (FactStatus → List Incident → FactStatus → List Need → List Need →
      FactStatus → FactStatus → Delivery → List (Measure × FactStatus)) :=
  emergency.withRelatedSources
    [(necessaryHelp.reading.source, "必要帮扶独立核对。"),
     (encouragement.reading.source, "社会援助政策不抵销公共义务。")]
    (fun f xs rem58 s c rem59 h d =>
      let due := emergency.expected f xs rem58
      let aid := necessaryHelp.expected f s c rem59
      (emergencyScope.expected ++ helpScope.expected ++ policyScope.expected).map fun m =>
        (m, match m with
          | .reliefDuty => due.and d.relief.not
          | .condolenceDuty => due.and d.condolence.not
          | .necessaryHelpDuty => aid.and d.help.not
          | .socialServicePolicy => encouragement.expected f h))
    "救助、慰问、必要帮扶各自核对尚缺事项，同时列示社会援助鼓励范围。"
    "三项履行分别核定，同一措施能否兼具多个效果留待个案认定。"

/-- 独立列出缺项判准。已履行或无义务均能排除缺项，其余证据不足时保留待核。 -/
@[legal_auxiliary "通用三态差集真值表，用于检查各分量"]
def gap : FactStatus → FactStatus → FactStatus
  | .negated, _ | _, .established => .negated
  | .established, .negated => .established
  | _, _ => .undetermined

@[legal_auxiliary "将三态差集运算还原为逐格判准"]
theorem gap_spec (x y : FactStatus) : x.and y.not = gap x y := by
  cases x <;> cases y <;> rfl

/-- 任意家庭、记录与履行状态下，三项缺口和政策范围逐项锁定，包括待核值。 -/
theorem review_exact (f : FactStatus) (xs : List Incident) (a : FactStatus)
    (s c : List Need) (b h : FactStatus) (d : Delivery) :
    review.expected f xs a s c b h d =
      [(.reliefDuty, gap (emergency.expected f xs a) d.relief),
       (.condolenceDuty, gap (emergency.expected f xs a) d.condolence),
       (.necessaryHelpDuty, gap (necessaryHelp.expected f s c b) d.help),
       (.socialServicePolicy, f.and h)] := by
  simp only [← gap_spec]
  rfl

/-- 任意附加记录下，只要已证合格事件及同一人的养老困难，救助已给仍须分别核查
慰问和帮扶。第59条第2款的困难认定不改变三项公共义务的缺口。 -/
theorem concurrent_gaps (xs : List Incident) (s c : List Need) (a b h : FactStatus) :
    review.expected .established (⟨.established, .established, .established⟩ :: xs)
      a s (⟨.established, .established⟩ :: c) b h ⟨.established, .negated, .undetermined⟩ =
      [(.reliefDuty, .negated), (.condolenceDuty, .established),
       (.necessaryHelpDuty, .undetermined), (.socialServicePolicy, h)] := by
  have hh : necessaryHelp.expected .established s (⟨.established, .established⟩ :: c) b =
      .established := by
    apply (help_iff _ _ _ _).1.mpr
    exact ⟨rfl, Or.inl ⟨⟨.established, .established⟩, by simp, rfl, rfl⟩⟩
  rw [review_exact, hh]
  simp [emergency, anyEvidence, FactStatus.established_or, FactStatus.established_and, gap]

/-- 严重但无因果与有因果但未达严重程度，不能跨行拼接。 -/
theorem separate_incidents (r : FactStatus) :
    emergency.expected .established
      [⟨.established, .negated, .established⟩, ⟨.established, .established, .negated⟩] r = r := by
  cases r <;> decide

/-- 一人的适格身份不得与另一人的困难拼接。 -/
theorem separate_people (r : FactStatus) :
    necessaryHelp.expected .established [⟨.established, .negated⟩]
      [⟨.negated, .established⟩] r = r := by
  cases r <;> decide

/-- 仅因果关系待核时，若其他事由均已排除，不能肯定或否定。 -/
theorem causation_boundary (link : FactStatus) :
    emergency.expected .established [⟨.established, link, .established⟩] .negated = link := by
  cases link <;> decide

example : review.expected .established [⟨.established, .undetermined, .established⟩]
    .negated [⟨.established, .established⟩] [] .negated .established
    ⟨.negated, .negated, .negated⟩ =
    [(.reliefDuty, .undetermined), (.condolenceDuty, .undetermined),
     (.necessaryHelpDuty, .established), (.socialServicePolicy, .established)] := by decide

end CnLaw.Semantics.Administrative.ServicememberStatusFull.FamilyHardship
