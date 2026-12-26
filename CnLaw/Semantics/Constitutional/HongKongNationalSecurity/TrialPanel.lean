import CnLaw.Semantics.Constitutional.HongKongNationalSecurity.JurisdictionAndProcedure
import CnLaw.Semantics.Constitutional.HongKongNationalSecurity.MeasuresOfficeAndSupplementary
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国香港特别行政区维护国家安全法》第44至46条的审判庭组成
2020-06-30公布施行。https://wb.beijing.gov.cn/home/zwxx/zcfg/flfg/202407/t20240704_3738222.html
仅处理特区四级法院就本法所指案件提起的刑事检控程序。每次核对同一诉讼、同一事项。
-/
namespace CnLaw.Semantics.Constitutional.HongKongNationalSecurity.TrialPanel
open CnLaw CnLaw.Organization JurisdictionAndProcedure MeasuresOfficeAndSupplementary

@[legal_model, legal_non_action] inductive PanelRule where
  | designationPool
  | consultation
  | oneYear
  | designationBar
  | termination
  | ownCourt
  | residualProcedure
  | issuePower
  | threeJudges
  | juryReading
  deriving DecidableEq, Repr

@[legal_source] def art44p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_02_047", "2020-06-30"⟩ 44 "1"
    "香港特别行政区行政长官应当从裁判官、区域法院法官、高等法院原讼法庭法官、上诉法庭法官以及终审法院法官中指定若干名法官，也可从暂委或者特委法官中指定若干名法官，负责处理危害国家安全犯罪案件。行政长官在指定法官前可征询香港特别行政区维护国家安全委员会和终审法院首席法官的意见。上述指定法官任期一年。"

@[legal_model] def designationPoolText : LegalModel (List PanelRule) :=
  art44p1.literalModel "五类法官范围须指定若干名，暂委或特委亦可指定。" "第44条第1款第1句。" [.designationPool]

@[legal_model] def designationPoolTerms : LegalModel.EnumerationMapping designationPoolText :=
  designationPoolText.mapSingleExplicit
    "香港特别行政区行政长官应当从裁判官、区域法院法官、高等法院原讼法庭法官、上诉法庭法官以及终审法院法官中指定若干名法官，也可从暂委或者特委法官中指定若干名法官，负责处理危害国家安全犯罪案件" [.designationPool]

@[norm_projection] def designationPoolProjection : LegalModel.EnumerationProjection designationPoolText :=
  designationPoolTerms.statement .duty "香港特别行政区行政长官"
    (decode := designationPoolTerms.decodeExact
      "应当从裁判官、区域法院法官、高等法院原讼法庭法官、上诉法庭法官以及终审法院法官中指定若干名法官，也可从暂委或者特委法官中指定若干名法官，负责处理危害国家安全犯罪案件"
      "香港特别行政区行政长官应当从裁判官、区域法院法官、高等法院原讼法庭法官、上诉法庭法官以及终审法院法官中指定若干名法官，也可从暂委或者特委法官中指定若干名法官，负责处理危害国家安全犯罪案件")
    (paragraphRelations := [.duty, .permission, .effect])
    (territorialScope := some "指定法官范围：裁判官、区域法院法官、高等法院原讼法庭法官、上诉法庭法官以及终审法院法官；也可从暂委或者特委法官中指定")
    (quantityConstraint := some "任期一年")
    (variants := [(fun _ => "可以从裁判官、区域法院法官、高等法院原讼法庭法官、上诉法庭法官以及终审法院法官中指定若干名法官，也可从暂委或者特委法官中指定若干名法官，负责处理危害国家安全犯罪案件", none)])

@[legal_model] def consultationText : LegalModel (List PanelRule) :=
  art44p1.literalModel "征询意见属可选程序。" "第44条第1款第2句。" [.consultation]

@[legal_model] def consultationTerms : LegalModel.EnumerationMapping consultationText :=
  consultationText.mapSingleExplicit
    "行政长官在指定法官前可征询香港特别行政区维护国家安全委员会和终审法院首席法官的意见" [.consultation]

@[norm_projection] def consultationProjection : LegalModel.EnumerationProjection consultationText :=
  consultationTerms.statement .permission "香港特别行政区行政长官"
    (decode := consultationTerms.decodeExact
      "在指定法官前可征询香港特别行政区维护国家安全委员会和终审法院首席法官的意见"
      "行政长官在指定法官前可征询香港特别行政区维护国家安全委员会和终审法院首席法官的意见")
    (prerequisites := ["在指定法官前"])
    (paragraphRelations := [.duty, .permission, .effect])
    (variants := [(fun _ => "在指定法官前应当征询香港特别行政区维护国家安全委员会和终审法院首席法官的意见", none)])

@[legal_model] def oneYearText : LegalModel (List PanelRule) :=
  art44p1.literalModel "指定任期一年。" "第44条第1款第3句。" [.oneYear]

@[legal_model] def oneYearTerms : LegalModel.EnumerationMapping oneYearText :=
  oneYearText.mapSingleExplicit
    "上述指定法官任期一年" [.oneYear]

@[norm_projection] def oneYearProjection : LegalModel.EnumerationProjection oneYearText :=
  oneYearTerms.statement .effect "指定法官"
    (decode := oneYearTerms.decodeExact
      "任期一年"
      "上述指定法官任期一年")
    (paragraphRelations := [.duty, .permission, .effect])
    (quantityConstraint := some "一年")
    (variants := [(fun _ => "任期二年", none)])

@[legal_source] def art44p2 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_02_047", "2020-06-30"⟩ 44 "2"
    "凡有危害国家安全言行的，不得被指定为审理危害国家安全犯罪案件的法官。在获任指定法官期间，如有危害国家安全言行的，终止其指定法官资格。"

@[legal_model] def designationBarText : LegalModel (List PanelRule) :=
  art44p2.literalModel "法定言行阻却指定。" "第44条第2款第1句。" [.designationBar]

@[legal_model] def designationBarTerms : LegalModel.EnumerationMapping designationBarText :=
  designationBarText.mapSingleExplicit
    "凡有危害国家安全言行的，不得被指定为审理危害国家安全犯罪案件的法官" [.designationBar]

@[norm_projection] def designationBarProjection : LegalModel.EnumerationProjection designationBarText :=
  designationBarTerms.statement .prohibition "有危害国家安全言行的人"
    (decode := designationBarTerms.decodeExact
      "不得被指定为审理危害国家安全犯罪案件的法官"
      "凡有危害国家安全言行的，不得被指定为审理危害国家安全犯罪案件的法官")
    (prerequisites := ["有危害国家安全言行"])
    (paragraphRelations := [.prohibition, .effect])

@[legal_model] def terminationText : LegalModel (List PanelRule) :=
  art44p2.literalModel "任内有该言行须终止资格。" "第44条第2款第2句。" [.termination]

@[legal_model] def terminationTerms : LegalModel.EnumerationMapping terminationText :=
  terminationText.mapSingleExplicit
    "在获任指定法官期间，如有危害国家安全言行的，终止其指定法官资格" [.termination]

@[norm_projection] def terminationProjection : LegalModel.EnumerationProjection terminationText :=
  terminationTerms.statement .effect "指定法官"
    (decode := terminationTerms.decodeExact
      "终止其指定法官资格"
      "在获任指定法官期间，如有危害国家安全言行的，终止其指定法官资格")
    (prerequisites := ["在获任指定法官期间，如有危害国家安全言行的"])
    (paragraphRelations := [.prohibition, .effect])
    (proceduralTiming := some "在获任指定法官期间")

@[legal_source] def art44p3 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_02_047", "2020-06-30"⟩ 44 "3"
    "在裁判法院、区域法院、高等法院和终审法院就危害国家安全犯罪案件提起的刑事检控程序应当分别由各该法院的指定法官处理。"

@[legal_model] def ownCourtText : LegalModel (List PanelRule) :=
  art44p3.literalModel "各法院的程序分别由该院的指定法官处理。" "第44条第3款第1句。" [.ownCourt]

@[legal_model] def ownCourtTerms : LegalModel.EnumerationMapping ownCourtText :=
  ownCourtText.mapSingleExplicit
    "在裁判法院、区域法院、高等法院和终审法院就危害国家安全犯罪案件提起的刑事检控程序应当分别由各该法院的指定法官处理" [.ownCourt]

@[norm_projection] def ownCourtProjection : LegalModel.EnumerationProjection ownCourtText :=
  ownCourtTerms.statement .procedure "裁判法院、区域法院、高等法院和终审法院"
    (decode := ownCourtTerms.decodeExact
      "就危害国家安全犯罪案件提起的刑事检控程序应当分别由各该法院的指定法官处理"
      "在裁判法院、区域法院、高等法院和终审法院就危害国家安全犯罪案件提起的刑事检控程序应当分别由各该法院的指定法官处理")
    (prerequisites := ["就危害国家安全犯罪案件提起的刑事检控程序"])

@[legal_source] def art45p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_02_047", "2020-06-30"⟩ 45 "1"
    "除本法另有规定外，裁判法院、区域法院、高等法院和终审法院应当按照香港特别行政区的其他法律处理就危害国家安全犯罪案件提起的刑事检控程序。"

@[legal_model] def residualProcedureText : LegalModel (List PanelRule) :=
  art45p1.literalModel "本法另有规定优先。" "第45条第1款第1句。" [.residualProcedure]

@[legal_model] def residualProcedureTerms : LegalModel.EnumerationMapping residualProcedureText :=
  residualProcedureText.mapSingleExplicit
    "除本法另有规定外，裁判法院、区域法院、高等法院和终审法院应当按照香港特别行政区的其他法律处理就危害国家安全犯罪案件提起的刑事检控程序" [.residualProcedure]

@[norm_projection] def residualProcedureProjection : LegalModel.EnumerationProjection residualProcedureText :=
  residualProcedureTerms.statement .procedure "裁判法院、区域法院、高等法院和终审法院"
    (decode := residualProcedureTerms.decodeExact
      "应当按照香港特别行政区的其他法律处理就危害国家安全犯罪案件提起的刑事检控程序"
      "除本法另有规定外，裁判法院、区域法院、高等法院和终审法院应当按照香港特别行政区的其他法律处理就危害国家安全犯罪案件提起的刑事检控程序")
    (prerequisites := ["除本法另有规定外"])
    (exceptions := ["本法另有规定"])

@[legal_source] def art46p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_02_047", "2020-06-30"⟩ 46 "1"
    "对高等法院原讼法庭进行的就危害国家安全犯罪案件提起的刑事检控程序，律政司长可基于保护国家秘密、案件具有涉外因素或者保障陪审员及其家人的人身安全等理由，发出证书指示相关诉讼毋须在有陪审团的情况下进行审理。凡律政司长发出上述证书，高等法院原讼法庭应当在没有陪审团的情况下进行审理，并由三名法官组成审判庭。"

@[legal_model] def issuePowerText : LegalModel (List PanelRule) :=
  art46p1.literalModel "理由支持发证裁量。" "第46条第1款第1句。" [.issuePower]

@[legal_model] def issuePowerTerms : LegalModel.EnumerationMapping issuePowerText :=
  issuePowerText.mapSingleExplicit
    "对高等法院原讼法庭进行的就危害国家安全犯罪案件提起的刑事检控程序，律政司长可基于保护国家秘密、案件具有涉外因素或者保障陪审员及其家人的人身安全等理由，发出证书指示相关诉讼毋须在有陪审团的情况下进行审理" [.issuePower]

@[norm_projection] def issuePowerProjection : LegalModel.EnumerationProjection issuePowerText :=
  issuePowerTerms.statement .authority "律政司长"
    (decode := issuePowerTerms.decodeExact
      "可基于保护国家秘密、案件具有涉外因素或者保障陪审员及其家人的人身安全等理由，发出证书指示相关诉讼毋须在有陪审团的情况下进行审理"
      "对高等法院原讼法庭进行的就危害国家安全犯罪案件提起的刑事检控程序，律政司长可基于保护国家秘密、案件具有涉外因素或者保障陪审员及其家人的人身安全等理由，发出证书指示相关诉讼毋须在有陪审团的情况下进行审理")
    (wrongActors := ["行政长官"])
    (prerequisites := ["对高等法院原讼法庭进行的就危害国家安全犯罪案件提起的刑事检控程序"])
    (paragraphRelations := [.authority, .duty])

@[legal_model] def threeJudgesText : LegalModel (List PanelRule) :=
  art46p1.literalModel "已发证须无陪审团且三人审理。" "第46条第1款第2句。" [.threeJudges]

@[legal_model] def threeJudgesTerms : LegalModel.EnumerationMapping threeJudgesText :=
  threeJudgesText.mapSingleExplicit
    "凡律政司长发出上述证书，高等法院原讼法庭应当在没有陪审团的情况下进行审理，并由三名法官组成审判庭" [.threeJudges]

@[norm_projection] def threeJudgesProjection : LegalModel.EnumerationProjection threeJudgesText :=
  threeJudgesTerms.statement .duty "高等法院原讼法庭"
    (decode := threeJudgesTerms.decodeExact
      "应当在没有陪审团的情况下进行审理，并由三名法官组成审判庭"
      "凡律政司长发出上述证书，高等法院原讼法庭应当在没有陪审团的情况下进行审理，并由三名法官组成审判庭")
    (prerequisites := ["凡律政司长发出上述证书"])
    (paragraphRelations := [.authority, .duty])
    (quantityConstraint := some "三名法官")
    (variants := [(fun _ => "应当在没有陪审团的情况下进行审理，并由两名法官组成审判庭", none)])

@[legal_source] def art46p2 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_02_047", "2020-06-30"⟩ 46 "2"
    "凡律政司长发出前款规定的证书，适用于相关诉讼的香港特别行政区任何法律条文关于“陪审团”或者“陪审团的裁决”，均应当理解为指法官或者法官作为事实裁断者的职能。"

@[legal_model] def juryReadingText : LegalModel (List PanelRule) :=
  art46p2.literalModel "适用法律中的陪审团或裁决用语转指法官或其事实裁断职能。" "第46条第2款第1句。" [.juryReading]

@[legal_model] def juryReadingTerms : LegalModel.EnumerationMapping juryReadingText :=
  juryReadingText.mapSingleExplicit
    "凡律政司长发出前款规定的证书，适用于相关诉讼的香港特别行政区任何法律条文关于“陪审团”或者“陪审团的裁决”，均应当理解为指法官或者法官作为事实裁断者的职能" [.juryReading]

@[norm_projection] def juryReadingProjection : LegalModel.EnumerationProjection juryReadingText :=
  juryReadingTerms.statement .composition "香港特别行政区任何法律条文"
    (decode := juryReadingTerms.decodeExact
      "关于“陪审团”或者“陪审团的裁决”的规定，均应当理解为指法官或者法官作为事实裁断者的职能"
      "凡律政司长发出前款规定的证书，适用于相关诉讼的香港特别行政区任何法律条文关于“陪审团”或者“陪审团的裁决”，均应当理解为指法官或者法官作为事实裁断者的职能")
    (variants := [(fun s => s.replace "法官作为事实裁断者的职能" "陪审团的裁决", none)])
    (prerequisites := ["律政司长发出前款规定的证书"])
    (territorialScope := some "适用于相关诉讼")


/-- 每人只计一次。查该人在各院的实际指定记录，不从法官身份推定已获指定。
年数由外部按本次指定的起算日核定，重新指定另起算。 -/
@[legal_model] structure Seat where
  designated : HksarTrialCourt → FactStatus
  fullYears : Option Nat
  disqualifyingConductDuringTerm : FactStatus

@[legal_model] def unexpired : LegalModel (Option Nat → FactStatus) :=
  oneYearText.withExpected (fun elapsed => match elapsed with
    | none => .undetermined
    | some n => if n < designatedJudgeTermYears then .established else .negated)
    "本次指定已满一年即不在该任期内。" "不按固定天数折年。"

theorem termBoundary (n : Nat) :
    unexpired.expected (some n) = (if n = 0 then .established else .negated) ∧
    unexpired.expected none = .undetermined := by
  cases n <;> simp [unexpired, LegalModel.withExpected, designatedJudgeTermYears]

@[legal_model] def serving : LegalModel (HksarTrialCourt → Seat → FactStatus) :=
  ⟨{ source := art44p3
     methods := [.literal]
     conclusion := "获行政长官指定处理该院案件、尚在一年任期内且未触发任内资格终止，才满足本席指定要求。"
     supporting := [⟨art44p1, .relatedProvision, "法官来源、可选征询及一年任期。"⟩,
       ⟨art44p2, .relatedProvision, "指定前的禁止与任内的终止分开核实。"⟩]
     scopeNote := "指定记录按已核有效任命输入。指定前资格另由 eligibleForDesignation 判断，征询意见并非必要条件。"
     externalFacts := ["本院指定、完整经过年数和任内言行的认定。"] },
   fun court s => (s.designated court).and ((unexpired.expected s.fullYears).and
     (designationTerminated s.disqualifyingConductDuringTerm).not)⟩

theorem serving_iff (court : HksarTrialCourt) (s : Seat) :
    serving.expected court s = .established ↔
      s.designated court = .established ∧ s.fullYears = some 0 ∧
        s.disqualifyingConductDuringTerm = .negated := by
  have h : unexpired.expected s.fullYears = .established ↔ s.fullYears = some 0 := by
    cases s.fullYears with
    | none => decide
    | some n => rw [(termBoundary n).1]; simp
  simp only [serving, FactStatus.and_eq_established_iff, h,
    designationTerminated, FactStatus.not_eq_established_iff]

theorem serving_rejected_iff (court : HksarTrialCourt) (s : Seat) :
    serving.expected court s = .negated ↔
      s.designated court = .negated ∨ (∃ n, s.fullYears = some (n + 1)) ∨
        s.disqualifyingConductDuringTerm = .established := by
  have h : unexpired.expected s.fullYears = .negated ↔ ∃ n, s.fullYears = some (n + 1) := by
    cases s.fullYears with
    | none => simp [unexpired, LegalModel.withExpected]
    | some n => cases n <;> simp [unexpired, LegalModel.withExpected, designatedJudgeTermYears]
  simp only [serving, FactStatus.and_eq_negated_iff, h,
    designationTerminated, FactStatus.not_eq_negated_iff]

/-- 四院中的受理法院已知。只有高等法院须再辨是否原讼法庭。 -/
@[legal_model] structure Proceeding where
  court : HksarTrialCourt
  firstInstanceDivision : FactStatus

@[legal_model] def beforeCFI (p : Proceeding) : FactStatus :=
  if p.court = .highCourt then p.firstInstanceDivision else .negated

/-- “等”字保留其他经认定的理由。任一理由成立不等于已发证。 -/
@[legal_model] structure Grounds where
  protectSecrets : FactStatus
  foreignElement : FactStatus
  jurorOrFamilySafety : FactStatus
  otherAccepted : FactStatus

@[legal_model] def mayIssue : LegalModel (Proceeding → Grounds → FactStatus) :=
  issuePowerText.withExpected (fun p g => (beforeCFI p).and
    (g.protectSecrets.or (g.foreignElement.or (g.jurorOrFamilySafety.or g.otherAccepted))))
    "原讼法庭程序有任一法定理由时，律政司长可以发证。" "其他理由是否获认可由外部判断。"

theorem discretion_iff (p : Proceeding) (g : Grounds) :
    mayIssue.expected p g = .established ↔
      (p.court = .highCourt ∧ p.firstInstanceDivision = .established) ∧
      (g.protectSecrets = .established ∨ g.foreignElement = .established ∨
        g.jurorOrFamilySafety = .established ∨ g.otherAccepted = .established) := by
  have h : beforeCFI p = .established ↔
      p.court = .highCourt ∧ p.firstInstanceDivision = .established := by
    by_cases e : p.court = .highCourt <;> simp [beforeCFI, e]
  simp only [mayIssue, LegalModel.withExpected, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, h]

theorem discretion_excluded_iff (p : Proceeding) (g : Grounds) :
    mayIssue.expected p g = .negated ↔
      (p.court ≠ .highCourt ∨ p.firstInstanceDivision = .negated) ∨
      (g.protectSecrets = .negated ∧ g.foreignElement = .negated ∧
        g.jurorOrFamilySafety = .negated ∧ g.otherAccepted = .negated) := by
  have h : beforeCFI p = .negated ↔
      p.court ≠ .highCourt ∨ p.firstInstanceDivision = .negated := by
    by_cases e : p.court = .highCourt <;> simp [beforeCFI, e]
  simp only [mayIssue, LegalModel.withExpected, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, h]

/-- 本案第46条证书的发出事实独立输入，证书效力有争议时保留待核。 -/
@[legal_model] def special (p : Proceeding) (issued : FactStatus) : FactStatus :=
  nonJuryPanelRequired (beforeCFI p) issued

theorem special_status (p : Proceeding) (issued : FactStatus) :
    special p issued =
      if p.court ≠ .highCourt ∨ p.firstInstanceDivision = .negated ∨ issued = .negated
      then .negated
      else if p.firstInstanceDivision = .established ∧ issued = .established
      then .established else .undetermined := by
  rw [special, nonJuryPanelRequired_status]
  by_cases e : p.court = .highCourt <;> simp [beforeCFI, e]

/-- 核对同一事项，其他特别规定独立优先。 -/
@[legal_model] def residual : LegalModel (Proceeding → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art45p1
     methods := [.literal]
     conclusion := "对陪审团与审判庭组成事项，仅在第46条与其他特别规定都不适用时回到其他香港法律。"
     supporting := [⟨art46p1, .relatedProvision, "发证后的审理方式。"⟩]
     scopeNote := "第44条本院指定要求始终独立核对。不推定剩余法一定要求陪审团。"
     externalFacts := ["受理法庭、本案证书和同一事项的其他特别规定。"] },
   fun p issued other => art45ResidualLocalLaw.expected
     ⟨some p.court, (special p issued).or other⟩⟩

theorem residual_status (p : Proceeding) (issued other : FactStatus) :
    residual.expected p issued other =
      if other = .established ∨ (beforeCFI p = .established ∧ issued = .established)
      then .negated
      else if other = .negated ∧ (beforeCFI p = .negated ∨ issued = .negated)
      then .established else .undetermined := by
  change art45ResidualLocalLaw.expected ⟨some p.court, (special p issued).or other⟩ = _
  rw [(art45_other_hk_law_applies_iff_no_nsl_override _ _).1]
  unfold special
  cases beforeCFI p <;> cases issued <;> cases other <;> decide

/-- 在适用于本诉讼的香港法律中查一处用语。 -/
@[legal_model, legal_non_action] inductive Reference where
  | jury | verdict | unrelated | unresolved
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Reading where
  | judges | findingFacts | noSubstitution | pending
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第46条第2款两种用语之外的对照输入"] Reference.unrelated
attribute [legal_auxiliary "待核实所涉用语，保留输入证据缺口"] Reference.unresolved
attribute [legal_auxiliary "本款未触发或用语不在范围内时的返回状态"] Reading.noSubstitution
attribute [legal_auxiliary "证书、法庭或用语尚不足以确定转换结果"] Reading.pending

/-- 按同款中两组用语的次序配对，供解释函数直接查表。 -/
@[legal_model] def substitutions : LegalModel (List (Reference × Reading)) :=
  art46p2.literalModel "陪审团对应法官，陪审团的裁决对应法官作为事实裁断者的职能。"
    "第46条第2款，限于适用于相关诉讼的香港法律条文。"
    [(.jury, .judges), (.verdict, .findingFacts)]

@[legal_model] def substitutionTerms : LegalModel.EnumerationMapping substitutions :=
  substitutions.mapSingleExplicit
    "“陪审团”或者“陪审团的裁决”，均应当理解为指法官或者法官作为事实裁断者的职能"
    [(.jury, .judges), (.verdict, .findingFacts)]

@[legal_model] def interpret : LegalModel (Proceeding → FactStatus → Reference → Reading) :=
  juryReadingText.withExpected (fun p issued term => match special p issued, term with
    | .negated, _ | _, .unrelated => .noSubstitution
    | .established, t => (substitutions.expected.lookup t).getD .pending
    | _, _ => .pending)
    "前款证书触发两类用语的法定转换。" "只查第46条第2款，不推定无证时具体审判方式。"

theorem reading_status (p : Proceeding) (issued : FactStatus) (term : Reference) :
    interpret.expected p issued term =
      if special p issued = .negated ∨ term = .unrelated then .noSubstitution
      else if special p issued = .undetermined ∨ term = .unresolved then .pending
      else if term = .jury then .judges else .findingFacts := by
  simp only [interpret, LegalModel.withExpected]
  cases special p issued <;> cases term <;> decide

/-- 名册以同一人的稳定编号去重。none 表示名册不全，不能据此断定人数不足。 -/
@[legal_model] structure Hearing where
  roster : Option (List Nat)
  recordOf : Nat → Seat
  juryPresent : FactStatus

/-- 无证时不评本条的三人庭要求，仍可独立以 serving 核对本院指定。 -/
@[legal_model] def checkPanel : LegalModel (Proceeding → FactStatus → Hearing → Option FactStatus) :=
  ⟨{ source := art46p1
     methods := [.literal]
     conclusion := "特别要求成立时须恰有三名本院指定法官且无陪审团。"
     supporting := [⟨art44p3, .relatedProvision, "逐人核对该院指定。"⟩,
       ⟨art45p1, .relatedProvision, "本条未触发时另查其他特别规定与剩余法。"⟩]
     scopeNote := "none 仅表示本条要求不适用。证书待核时保留未定。"
     externalFacts := ["本案证书、法院、完整名册及各人指定记录、陪审团是否参加。"] },
   fun p issued h => match special p issued with
    | .negated => none
    | .undetermined => some .undetermined
    | .established => some (h.juryPresent.not.and (match h.roster with
      | none => .undetermined
      | some ids =>
        if ids.eraseDups.length = highCourtNonJuryPanelSize then
          FactStatus.all (ids.eraseDups.map fun i => serving.expected p.court (h.recordOf i))
        else .negated))⟩

theorem panel_outside_iff (p : Proceeding) (issued : FactStatus) (h : Hearing) :
    checkPanel.expected p issued h = none ↔ special p issued = .negated := by
  simp only [checkPanel]
  cases special p issued <;> simp

theorem panel_pass_iff (p : Proceeding) (issued : FactStatus) (h : Hearing) :
    checkPanel.expected p issued h = some .established ↔
      special p issued = .established ∧ h.juryPresent = .negated ∧
      ∃ ids, h.roster = some ids ∧ ids.eraseDups.length = 3 ∧
        ∀ i ∈ ids.eraseDups, serving.expected p.court (h.recordOf i) = .established := by
  simp only [checkPanel, highCourtNonJuryPanelSize]
  cases special p issued <;> simp [FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]
  cases h.roster with
  | none => simp
  | some ids =>
    by_cases e : ids.eraseDups.length = 3 <;>
      simp [e, FactStatus.all_eq_established_iff]

theorem panel_fail_iff (p : Proceeding) (issued : FactStatus) (h : Hearing) :
    checkPanel.expected p issued h = some .negated ↔
      special p issued = .established ∧ (h.juryPresent = .established ∨
      ∃ ids, h.roster = some ids ∧ (ids.eraseDups.length ≠ 3 ∨
        ∃ i ∈ ids.eraseDups, serving.expected p.court (h.recordOf i) = .negated)) := by
  simp only [checkPanel, highCourtNonJuryPanelSize]
  cases special p issued <;> simp [FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]
  cases h.roster with
  | none => simp
  | some ids =>
    by_cases e : ids.eraseDups.length = 3 <;>
      simp [e, FactStatus.all_eq_negated_iff]

theorem panel_unresolved_iff (p : Proceeding) (issued : FactStatus) (h : Hearing) :
    checkPanel.expected p issued h = some .undetermined ↔
      special p issued = .undetermined ∨
      (special p issued = .established ∧ checkPanel.expected p issued h ≠ some .negated ∧
        checkPanel.expected p issued h ≠ some .established) := by
  simp only [checkPanel]
  cases special p issued <;> simp
  generalize FactStatus.and _ _ = result
  cases result <;> decide

/-! 合成例。三名不同法官，第三人的记录可变。 -/
@[legal_auxiliary "原讼法庭程序的合成输入"]
private def trial : Proceeding := ⟨.highCourt, .established⟩

@[legal_auxiliary "行政长官仅指定该人处理所列法院的案件"]
private def appointed (court : HksarTrialCourt) : Seat :=
  ⟨fun c => if c = court then .established else .negated, some 0, .negated⟩

@[legal_auxiliary "编号三对应被核验的法官"]
private def hearing (third : Seat) : Hearing :=
  ⟨some [1,2,3], fun i => if i = 3 then third else appointed .highCourt, .negated⟩

example :
    checkPanel.expected trial .established (hearing (appointed .highCourt)) = some .established ∧
    checkPanel.expected trial .established (hearing (appointed .districtCourt)) = some .negated ∧
    checkPanel.expected trial .established
      (hearing { appointed .districtCourt with designated := fun c =>
        if c = .highCourt then .undetermined else (appointed .districtCourt).designated c }) =
        some .undetermined ∧
    checkPanel.expected trial .established
      (hearing { appointed .highCourt with fullYears := some 1 }) = some .negated ∧
    checkPanel.expected trial .established
      (hearing { appointed .highCourt with fullYears := none }) = some .undetermined ∧
    checkPanel.expected trial .established
      (hearing { appointed .highCourt with fullYears := none, disqualifyingConductDuringTerm := .established }) = some .negated := by decide

example :
    let h := hearing (appointed .highCourt)
    checkPanel.expected trial .established { h with roster := some [1,2,2] } = some .negated ∧
    checkPanel.expected trial .established { h with roster := some [1,2,3,4] } = some .negated ∧
    checkPanel.expected trial .established { h with roster := none } = some .undetermined ∧
    checkPanel.expected trial .established { h with roster := none, juryPresent := .established } = some .negated ∧
    checkPanel.expected trial .established { h with juryPresent := .established } = some .negated ∧
    checkPanel.expected trial .undetermined h = some .undetermined ∧
    checkPanel.expected trial .negated h = none := by decide

example :
    mayIssue.expected trial ⟨.negated,.negated,.negated,.established⟩ = .established ∧
    residual.expected trial .negated .negated = .established ∧
    residual.expected trial .undetermined .negated = .undetermined ∧
    residual.expected trial .undetermined .established = .negated ∧
    interpret.expected trial .established .jury = .judges ∧
    interpret.expected trial .established .unresolved = .pending ∧
    interpret.expected trial .undetermined .unrelated = .noSubstitution ∧
    interpret.expected trial .established .verdict = .findingFacts ∧
    interpret.expected trial .undetermined .jury = .pending ∧
    interpret.expected ⟨.highCourt,.negated⟩ .established .jury = .noSubstitution := by decide

end CnLaw.Semantics.Constitutional.HongKongNationalSecurity.TrialPanel
