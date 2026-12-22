import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国税收征收管理法》征管违法的责任分流（2015-04-24 修正施行）
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html

依次核第77条第2款、第78至81条、第82条第2款。每次针对同一行为及相应责任主体。
先列行为要件，再查各后果。主体不符或未明时不作个案判断。事实冲突填未定。
否定只指本条所查条件不满足。犯罪评价按所查行为输入，不判罪名或实际处分。
-/

namespace CnLaw.Semantics.TaxCollection.EnforcementLiability
open CnLaw CnLaw.Organization

/-- 用肯定和否定的充要条件锁定三值，剩余情况只能是未定。 -/
@[legal_auxiliary "三值逻辑的通用规格，不涉及法律要件"]
def exactStatus (s : FactStatus) (yes no : Prop) : Prop :=
  (s = .established ↔ yes) ∧ (s = .negated ↔ no)

example : ¬ exactStatus .undetermined True False := by simp [exactStatus]

@[legal_auxiliary "三值合取的否定条件"]
private theorem andNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定条件"]
private theorem orYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第77条第2款，分别核对移交义务与实际移交。 -/
@[legal_model] def withheldReferral :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 77 "2"
        "税务人员徇私舞弊，对依法应当移交司法机关追究刑事责任的不移交，情节严重的，依法追究刑事责任。"
     methods := [.literal]
     conclusion := "已负移交义务且没有移交，还须徇私舞弊和情节严重，才触发本款追究刑责规定。"
     scopeNote := "只查税务人员。不从未移交反推有移交义务。"
     externalFacts := ["人员身份、徇私舞弊、依法应移交、已经移交、情节严重。"] },
   fun officer favour due sent serious =>
     if officer = .established then (favour.and due).and (sent.not.and serious)
     else .undetermined⟩

theorem tax_referral_omission (f d s g : FactStatus) :
    exactStatus (withheldReferral.expected .established f d s g)
      ((f = .established ∧ d = .established) ∧ s = .negated ∧ g = .established)
      ((f = .negated ∨ d = .negated) ∨ s = .established ∨ g = .negated) := by
  cases s <;> simp [exactStatus, withheldReferral, FactStatus.and_eq_established_iff,
    andNo, FactStatus.not]

theorem tax_referral_missing_duty (s : FactStatus) :
    withheldReferral.expected .established .established .undetermined s .established =
      (if s = .established then .negated else .undetermined) := by
  cases s <;> rfl

/-- 第78条分别输出退还命令、行政处分或行政处罚、赔偿、追究刑责。 -/
@[legal_model] def unauthorizedCollection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 78 "1"
        "未经税务机关依法委托征收税款的，责令退还收取的财物，依法给予行政处分或者行政处罚；致使他人合法权益受到损失的，依法承担赔偿责任；构成犯罪的，依法追究刑事责任。"
     methods := [.literal]
     conclusion := "未经依法委托而征收的，退还与行政处理不以损失或犯罪为条件。赔偿另需致损，刑责另查犯罪。"
     scopeNote := "针对须受委托的征收者。行政处理只判处分或处罚的共同根据，不选择具体种类。"
     externalFacts := ["属于受托征收制度范围、税务机关依法委托、实际征收、由此造成他人合法权益损失、构成犯罪。"] },
   fun inScope mandated collected loss crime =>
     if inScope = .established ∧ ¬ (collected = .negated ∧ loss = .established) then
       let base := mandated.not.and collected
       (base, base, base.and loss, base.and crime)
     else (.undetermined, .undetermined, .undetermined, .undetermined)⟩

theorem tax_collection_without_mandate (m t l c : FactStatus)
    (consistent : ¬ (t = .negated ∧ l = .established)) :
    let (r, a, p, k) := unauthorizedCollection.expected .established m t l c
    let yes := m = .negated ∧ t = .established
    let no := m = .established ∨ t = .negated
    exactStatus r yes no ∧ exactStatus a yes no ∧
    exactStatus p (yes ∧ l = .established) (no ∨ l = .negated) ∧
    exactStatus k (yes ∧ c = .established) (no ∨ c = .negated) := by
  simp only [unauthorizedCollection, consistent, not_false_eq_true, and_self, ite_true]
  cases m <;> simp [exactStatus, FactStatus.not,
    andNo, FactStatus.and_eq_established_iff]

/-- 否认征收却肯定该次征收致损，须先核清矛盾。 -/
theorem tax_collection_conflicting_loss (x m c : FactStatus) :
    unauthorizedCollection.expected x m .negated .established c =
      (.undetermined, .undetermined, .undetermined, .undetermined) := by
  simp [unauthorizedCollection]

theorem tax_collection_loss_independent (l c : FactStatus) :
    unauthorizedCollection.expected .established .negated .established l c =
      (.established, .established, l, c) := by
  cases l <;> cases c <;> rfl

/-- 第79条按同一措施所涉财物核查，可同时涉及必需住房和必需用品。 -/
@[legal_model] def seizureOfEssentials :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 79 "1"
        "税务机关、税务人员查封、扣押纳税人个人及其所扶养家属维持生活必需的住房和用品的，责令退还，依法给予行政处分；构成犯罪的，依法追究刑事责任。"
     methods := [.literal]
     conclusion := "查封或扣押任一受保护物即触发退还命令与处分，构成犯罪另追刑责。"
     scopeNote := "只核条文后果，不确定受处分的具体人员，不计算财产价值。"
     externalFacts := ["税务机关或税务人员、查封、扣押、纳税人个人或其所扶养家属生活必需的住房、必需用品、犯罪评价。"] },
   fun actor sealed seized home goods crime =>
     if actor = .established then
       let base := (sealed.or seized).and (home.or goods)
       (base, base, base.and crime)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem tax_seizure_remedies (s d h g c : FactStatus) :
    let (r, a, k) := seizureOfEssentials.expected .established s d h g c
    let yes := (s = .established ∨ d = .established) ∧ (h = .established ∨ g = .established)
    let no := (s = .negated ∧ d = .negated) ∨ (h = .negated ∧ g = .negated)
    exactStatus r yes no ∧ exactStatus a yes no ∧
    exactStatus k (yes ∧ c = .established) (no ∨ c = .negated) := by
  simp [exactStatus, seizureOfEssentials, andNo, orYes, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_negated_iff]

theorem tax_seizure_pending_crime (d : FactStatus) :
    seizureOfEssentials.expected .established .established d .negated .established .undetermined =
      (.established, .established, .undetermined) := by
  cases d <;> rfl

/-- 第80条仅按所引条号区分关联行为，不在此定义所引各条的构成要件。 -/
@[legal_model, legal_non_action] inductive Reference where
  | art63 | art65 | art66
  deriving DecidableEq, Repr

@[legal_model] def collusionReferences : LegalModel (List Reference) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 80 "1"
        "第六十三条、第六十五条、第六十六条"
     methods := [.literal]
     conclusion := "按本条列举的三个转引位置逐一检验，不扩大到全部涉税行为。"
     scopeNote := "仅表示条文指向，是否实施所指行为另核。" },
   [.art63, .art65, .art66]⟩

@[legal_model] def referenceTerms : LegalModel.EnumerationMapping collusionReferences :=
  { entries := [("第六十三条", [.art63]), ("第六十五条", [.art65]), ("第六十六条", [.art66])] }

/-- 唆使或协助与所涉行为按同一转引位置配对，不能跨行为拼接。 -/
@[legal_model] structure Participation where
  conduct : FactStatus
  instigated : FactStatus
  assisted : FactStatus

@[legal_model] def taxCollusion :
    LegalModel (FactStatus → FactStatus → (Reference → Participation) → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 80 "1"
        "税务人员与纳税人、扣缴义务人勾结，唆使或者协助纳税人、扣缴义务人有本法第六十三条、第六十五条、第六十六条规定的行为，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，依法给予行政处分。"
     methods := [.literal]
     conclusion := "勾结且唆使或协助实施列明行为之一，按是否构成犯罪分别查刑责和处分。"
     scopeNote := "同一税务人员与同一纳税人或扣缴义务人。仅核本条明示的两个分支。"
     externalFacts := ["双方身份、勾结、每一转引下实际行为及针对该行为的唆使和协助情况（包括提供帮助后对方未实施）、犯罪评价。"] },
   fun parties colluded facts crime =>
     let linked := collusionReferences.expected.foldr (fun ref acc =>
       let f := facts ref
       (f.conduct.and (f.instigated.or f.assisted)).or acc) FactStatus.negated
     let base := colluded.and linked
     if parties = .established then
       (base.and crime, base.and crime.not)
     else (.undetermined, .undetermined)⟩

theorem tax_collusion_links (b c : FactStatus) (f : Reference → Participation) :
    let (k, a) := taxCollusion.expected .established b f c
    let yes := b = .established ∧ ∃ i, (f i).conduct = .established ∧
      ((f i).instigated = .established ∨ (f i).assisted = .established)
    let no := b = .negated ∨ ∀ i, (f i).conduct = .negated ∨
      ((f i).instigated = .negated ∧ (f i).assisted = .negated)
    exactStatus k (yes ∧ c = .established) (no ∨ c = .negated) ∧
    exactStatus a (yes ∧ c = .negated) (no ∨ c = .established) := by
  have ex (p : Reference → Prop) : (∃ i, p i) ↔ p .art63 ∨ p .art65 ∨ p .art66 := by
    constructor
    · rintro ⟨i, h⟩
      cases i <;> simp [h]
    · rintro (h | h | h)
      · exact ⟨_, h⟩
      · exact ⟨_, h⟩
      · exact ⟨_, h⟩
  have allRefs (p : Reference → Prop) : (∀ i, p i) ↔ p .art63 ∧ p .art65 ∧ p .art66 := by
    exact ⟨fun h => ⟨h _, h _, h _⟩, fun h i => by cases i <;> simp [h]⟩
  cases c <;> simp [exactStatus, taxCollusion, collusionReferences, List.foldr, ex, allRefs,
    FactStatus.not, andNo, orYes, FactStatus.and_eq_established_iff, FactStatus.or_eq_negated_iff]

/-- 仅第一处有行为、仅第二处有协助，不能合成同一行为的协助。 -/
theorem tax_collusion_no_splicing (c : FactStatus) :
    taxCollusion.expected .established .established (fun
      | .art63 => ⟨.established, .negated, .negated⟩
      | .art65 => ⟨.negated, .negated, .established⟩
      | .art66 => ⟨.negated, .negated, .negated⟩) c = (.negated, .negated) := by
  cases c <;> rfl

example :
    taxCollusion.expected .established .established (fun
      | .art66 => ⟨.established, .undetermined, .established⟩
      | _ => ⟨.undetermined, .undetermined, .undetermined⟩) .negated =
        (.negated, .established) := rfl

/-- 第81条，其他不正当利益单独核定。依次输出刑责、尚不构成犯罪时的处分。 -/
@[legal_model] def improperBenefit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 81 "1"
        "税务人员利用职务上的便利，收受或者索取纳税人、扣缴义务人财物或者谋取其他不正当利益，构成犯罪的，依法追究刑事责任；尚不构成犯罪的，依法给予行政处分。"
     methods := [.literal]
     conclusion := "利用职务便利是共同要件。索取无需已经收受，谋取其他不正当利益也可独立满足行为条件。"
     scopeNote := "财物限纳税人或扣缴义务人的财物。仅查本条明示分支。"
     externalFacts := ["税务人员身份、利用职务便利、收受、索取、谋取其他不正当利益、犯罪评价。"] },
   fun officer office received sought other crime =>
     if officer = .established then
       let base := office.and (received.or (sought.or other))
       (base.and crime, base.and crime.not)
     else (.undetermined, .undetermined)⟩

theorem tax_benefit_branches (u r s o c : FactStatus) :
    let (k, a) := improperBenefit.expected .established u r s o c
    let yes := u = .established ∧ (r = .established ∨ s = .established ∨ o = .established)
    let no := u = .negated ∨ (r = .negated ∧ s = .negated ∧ o = .negated)
    exactStatus k (yes ∧ c = .established) (no ∨ c = .negated) ∧
    exactStatus a (yes ∧ c = .negated) (no ∨ c = .established) := by
  cases c <;> simp [exactStatus, improperBenefit, FactStatus.not, andNo, orYes,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem tax_demand_without_receipt (o c : FactStatus) :
    improperBenefit.expected .established .established .negated .established o c =
      (c, c.not) := by
  cases o <;> cases c <;> rfl

/-- 第82条第2款，调离税收工作岗位与行政处分并列。 -/
@[legal_model] def deliberateObstruction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_012", "2015-04-24"⟩ 82 "2"
        "税务人员滥用职权，故意刁难纳税人、扣缴义务人的，调离税收工作岗位，并依法给予行政处分。"
     methods := [.literal]
     conclusion := "滥用职权且故意刁难时，同时触发调离和处分，不附加税款损失条件。"
     scopeNote := "限税务人员对纳税人或扣缴义务人。不判具体处分种类。"
     externalFacts := ["双方身份、滥用职权、故意刁难。"] },
   fun parties abuse deliberate =>
     if parties = .established then
       let base := abuse.and deliberate
       (base, base)
     else (.undetermined, .undetermined)⟩

theorem tax_obstruction_dual_duty (a d : FactStatus) :
    let (move, discipline) := deliberateObstruction.expected .established a d
    move = discipline ∧ exactStatus move
      (a = .established ∧ d = .established) (a = .negated ∨ d = .negated) := by
  simp [exactStatus, deliberateObstruction, andNo, FactStatus.and_eq_established_iff]

/-- 对各条分别代入不匹配或未查明的身份，不能作免责或追责判断。 -/
theorem tax_liability_actor_scope (x a b c d e : FactStatus) (f : Reference → Participation)
    (hx : x ≠ .established) :
    withheldReferral.expected x a b c d = .undetermined ∧
    unauthorizedCollection.expected x a b c d = (.undetermined, .undetermined, .undetermined, .undetermined) ∧
    seizureOfEssentials.expected x a b c d e = (.undetermined, .undetermined, .undetermined) ∧
    taxCollusion.expected x a f b = (.undetermined, .undetermined) ∧
    improperBenefit.expected x a b c d e = (.undetermined, .undetermined) ∧
    deliberateObstruction.expected x a b = (.undetermined, .undetermined) := by
  simp [withheldReferral, unauthorizedCollection, seizureOfEssentials, taxCollusion,
    improperBenefit, deliberateObstruction, hx]

example :
    [withheldReferral.reading, unauthorizedCollection.reading, seizureOfEssentials.reading,
     collusionReferences.reading, taxCollusion.reading, improperBenefit.reading,
     deliberateObstruction.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
      [((77, "2"), []), ((78, "1"), []), ((79, "1"), []), ((80, "1"), []),
       ((80, "1"), []), ((81, "1"), []), ((82, "2"), [])] := rfl

end CnLaw.Semantics.TaxCollection.EnforcementLiability
