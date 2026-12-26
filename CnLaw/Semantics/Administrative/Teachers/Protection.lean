import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国教师法》第35、36条（2009-08-27 修正）
https://www.gjxfj.gov.cn/gjxfj/fgwj/flfg/webinfo/2014/05/1601761496653503.htm

逐行为人、逐教师、逐事件询问责任依据。输入的损害、严重情节和犯罪构成
须分别对应所查行为。各项结论只表示该项规范的触发状态。
-/

namespace CnLaw.Semantics.Teachers.Protection
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Response where
  | disciplineOrPenalty
  | orderCompensation
  | pursueCrime
  deriving DecidableEq

@[legal_model] def responses : LegalModel (List Response) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_020", "2009-08-27"⟩ 35 "1"
    "侮辱、殴打教师的，根据不同情况，分别给予行政处分或者行政处罚；造成损害的，责令赔偿损失；情节严重，构成犯罪的，依法追究刑事责任。").literalModel
    "侮辱或殴打教师是三个分支的共同前提。" "行政处分或行政处罚依不同情况选择。"
    [.disciplineOrPenalty, .orderCompensation, .pursueCrime]

@[legal_model] def responseTerms : LegalModel.EnumerationMapping responses :=
  { entries := [("侮辱、殴打教师的，根据不同情况，分别给予行政处分或者行政处罚", [.disciplineOrPenalty]),
                ("造成损害的，责令赔偿损失", [.orderCompensation]),
                ("情节严重，构成犯罪的，依法追究刑事责任", [.pursueCrime])] }

@[norm_projection] def responseProjection : LegalModel.EnumerationProjection responses :=
  responseTerms.statement .penalty "侮辱、殴打教师的行为人"
    (decode := responseTerms.decodeHeadTail "；" "侮辱、殴打教师的，")
    (prerequisites := ["侮辱、殴打教师"])

@[legal_model] def injury :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Response → FactStatus) :=
  responses.reading.source.literalModel
    "侮辱或殴打任一成立即进入行政处理分支，赔偿另查损害，刑责另查严重性及犯罪构成。"
    "已核对象为教师。未选择具体行政措施，未计算损失。"
    (fun insult beating harm serious crime route =>
      let act := insult.or beating
      match route with
      | .disciplineOrPenalty => act
      | .orderCompensation => act.and harm
      | .pursueCrime => act.and (serious.and crime))
    (externalFacts := ["对教师的侮辱、殴打、因该行为造成的损害、情节严重、构成犯罪。"])

theorem injury_yes (i b h s c : FactStatus) (r : Response) :
    injury.expected i b h s c r = .established ↔
      (i = .established ∨ b = .established) ∧
      (match r with
       | .disciplineOrPenalty => True
       | .orderCompensation => h = .established
       | .pursueCrime => s = .established ∧ c = .established) := by
  cases r <;> simp [injury, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem injury_no (i b h s c : FactStatus) (r : Response) :
    injury.expected i b h s c r = .negated ↔
      (i = .negated ∧ b = .negated) ∨
      (match r with
       | .disciplineOrPenalty => False
       | .orderCompensation => h = .negated
       | .pursueCrime => s = .negated ∨ c = .negated) := by
  cases r <;> simp [injury, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem compensation_without_severity (h c : FactStatus) :
    injury.expected .negated .established h .negated c .orderCompensation = h ∧
    injury.expected .negated .established h .negated c .pursueCrime = .negated := by
  cases h <;> exact ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive Remedy where
  | correctionByUnitOrSuperior
  | discretionaryDiscipline
  deriving DecidableEq

@[legal_model] def remedies : LegalModel (List Remedy) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_020", "2009-08-27"⟩ 36 "1"
    "对依法提出申诉、控告、检举的教师进行打击报复的，由其所在单位或者上级机关责令改正；情节严重的，可以根据具体情况给予行政处分。").literalModel
    "所在单位或者上级机关责令改正，情节严重时另有处分裁量。"
    "两项均以对依法申诉、控告或检举的教师打击报复为前提。" [.correctionByUnitOrSuperior, .discretionaryDiscipline]

@[legal_model] def remedyTerms : LegalModel.EnumerationMapping remedies :=
  { entries := [("对依法提出申诉、控告、检举的教师进行打击报复的，由其所在单位或者上级机关责令改正", [.correctionByUnitOrSuperior]),
                ("情节严重的，可以根据具体情况给予行政处分", [.discretionaryDiscipline])] }

@[norm_projection] def remedyProjection : LegalModel.EnumerationProjection remedies :=
  remedyTerms.statement .penalty "打击报复教师的行为人"
    (decode := remedyTerms.decodeHeadTail "；" "对依法提出申诉、控告、检举的教师进行打击报复的，")
    (prerequisites := ["对依法提出申诉、控告、检举的教师进行打击报复"])

@[legal_model] def retaliation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Remedy → FactStatus) :=
  remedies.reading.source.literalModel
    "对依法申诉、控告或检举的教师打击报复，责令改正不以情节严重为限。"
    "处分分支成立仅表示可以根据具体情况处分。"
    (fun appeal accusation report reprisal serious route =>
      let protectedAct := reprisal.and (appeal.or (accusation.or report))
      match route with
      | .correctionByUnitOrSuperior => protectedAct
      | .discretionaryDiscipline => protectedAct.and serious)
    (externalFacts := ["教师依法提出申诉、控告、检举分别核定，打击报复与情节严重分别核定。"])

theorem retaliation_yes (a g r t s : FactStatus) (m : Remedy) :
    retaliation.expected a g r t s m = .established ↔
      (t = .established ∧ (a = .established ∨ g = .established ∨ r = .established)) ∧
      (m = .correctionByUnitOrSuperior ∨ s = .established) := by
  cases m <;> simp [retaliation, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem retaliation_no (a g r t s : FactStatus) (m : Remedy) :
    retaliation.expected a g r t s m = .negated ↔
      (t = .negated ∨ (a = .negated ∧ g = .negated ∧ r = .negated)) ∨
      (m = .discretionaryDiscipline ∧ s = .negated) := by
  cases m <;> simp [retaliation, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem report_alone (s : FactStatus) :
    retaliation.expected .negated .negated .established .established s
      .correctionByUnitOrSuperior = .established ∧
    retaliation.expected .negated .negated .established .established s
      .discretionaryDiscipline = s := by
  cases s <;> exact ⟨rfl, rfl⟩

@[legal_model] def criminalResponse : LegalModel (List Response) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_020", "2009-08-27"⟩ 36 "2"
    "国家工作人员对教师打击报复构成犯罪的，依照刑法有关规定追究刑事责任。").literalModel
    "对国家工作人员的报复行为另列刑责转引。" "只投影第2款。" [.pursueCrime]

@[legal_model] def criminalTerms : LegalModel.EnumerationMapping criminalResponse :=
  criminalResponse.mapSingleExplicit "国家工作人员对教师打击报复构成犯罪的，依照刑法有关规定追究刑事责任"
    [.pursueCrime]

@[norm_projection] def criminalProjection : LegalModel.EnumerationProjection criminalResponse :=
  criminalTerms.statement .penalty "国家工作人员"
    (decode := criminalTerms.decodeWrapped "国家工作人员")
    (prerequisites := ["对教师打击报复构成犯罪"])

@[legal_model] def standalone : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  criminalResponse.reading.source.literalModel
    "按本款明列条件查国家工作人员、对教师打击报复及构成犯罪。"
    "不另加前款情节严重条件。刑法上的犯罪构成独立外核。"
    (fun official reprisal crime => official.and (reprisal.and crime))
    (externalFacts := ["国家工作人员身份、对教师打击报复、该行为构成犯罪。"])

@[legal_model] def contextual :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  criminalResponse.reading.source.literalModel
    "若承接前款对象限定，还要查教师是否依法申诉、控告或检举。"
    "并列供复核。复用改正事由，不要求先行作出改正命令。"
    (fun official a g r reprisal crime =>
      official.and ((retaliation.expected a g r reprisal .undetermined
        .correctionByUnitOrSuperior).and crime))
    (methods := [.systematic])
    (supporting := [⟨remedies.reading.source, .relatedProvision, "第1款的对象限定。"⟩])
    (assumptions := ["假定第2款教师范围承接第1款。"])
    (externalFacts := ["身份、三类依法提出行为、报复及该行为构成犯罪。"])

theorem standalone_exact (o t c : FactStatus) :
    (standalone.expected o t c = .established ↔
      o = .established ∧ t = .established ∧ c = .established) ∧
    (standalone.expected o t c = .negated ↔
      o = .negated ∨ t = .negated ∨ c = .negated) := by
  simp [standalone, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem contextual_exact (o a g r t c : FactStatus) :
    (contextual.expected o a g r t c = .established ↔
      o = .established ∧ (t = .established ∧
        (a = .established ∨ g = .established ∨ r = .established)) ∧ c = .established) ∧
    (contextual.expected o a g r t c = .negated ↔
      o = .negated ∨ (t = .negated ∨
        (a = .negated ∧ g = .negated ∧ r = .negated)) ∨ c = .negated) := by
  simp [contextual, LawSource.SourceText.literalModel, LegalModel.literal,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    retaliation_yes, retaliation_no]

theorem readings_diverge (a g r : FactStatus) :
    standalone.expected .established .established .established = .established ∧
    (contextual.expected .established a g r .established .established = .negated ↔
      a = .negated ∧ g = .negated ∧ r = .negated) := by
  simp [(contextual_exact _ _ _ _ _ _).2, (standalone_exact _ _ _).1]

theorem unresolved_report :
    contextual.expected .established .negated .negated .undetermined
      .established .established = .undetermined := by decide

/-- 同一次侮辱也是对依法控告的报复。损害未核不阻止责令改正。 -/
theorem concurrent_orders (h s : FactStatus) :
    injury.expected .established .negated h s .undetermined .orderCompensation = h ∧
    retaliation.expected .negated .established .negated .established s
      .correctionByUnitOrSuperior = .established ∧
    retaliation.expected .negated .established .negated .established s
      .discretionaryDiscipline = s := by
  cases h <;> cases s <;> decide

/-- 两种行为分别完成犯罪构成核查。国家工作人员身份只限制第36条第2款。 -/
theorem distinct_referrals (o : FactStatus) :
    injury.expected .established .negated .negated .established .established
      .pursueCrime = .established ∧
    standalone.expected o .established .established = o ∧
    contextual.expected o .established .negated .negated .established .established = o := by
  cases o <;> decide

/-- 两种读法在肯定结论上的全部差别，包括需要补证的情况。 -/
theorem affirmative_gap (o a g r t c : FactStatus) :
    (standalone.expected o t c = .established ∧
      contextual.expected o a g r t c ≠ .established) ↔
    o = .established ∧ t = .established ∧ c = .established ∧
      a ≠ .established ∧ g ≠ .established ∧ r ≠ .established := by
  simp only [ne_eq, (standalone_exact _ _ _).1, (contextual_exact _ _ _ _ _ _).1]
  constructor
  · rintro ⟨⟨ho, ht, hc⟩, hn⟩
    exact ⟨ho, ht, hc, fun ha => hn ⟨ho, ⟨ht, .inl ha⟩, hc⟩,
      fun hg => hn ⟨ho, ⟨ht, .inr (.inl hg)⟩, hc⟩,
      fun hr => hn ⟨ho, ⟨ht, .inr (.inr hr)⟩, hc⟩⟩
  · rintro ⟨ho, ht, hc, na, ng, nr⟩
    refine ⟨⟨ho, ht, hc⟩, ?_⟩
    rintro ⟨_, ⟨_, ha | hg | hr⟩, _⟩
    · exact na ha
    · exact ng hg
    · exact nr hr

/-- 三种依法提出行为均已排除时，两种读法对刑责转引给出相反结论。 -/
theorem referral_disagreement :
    Interpretation.DisagreeOn
      (fun r : FactStatus => r ≠ .undetermined)
      (fun _ => standalone.expected .established .established .established = .established)
      (fun r => contextual.expected .established .negated .negated r
        .established .established = .established) := by
  obtain ⟨yes, no⟩ := readings_diverge .negated .negated .negated
  refine ⟨.negated, by decide, .inl ⟨yes, ?_⟩⟩
  simp only [no.mpr ⟨rfl, rfl, rfl⟩]
  decide

end CnLaw.Semantics.Teachers.Protection
