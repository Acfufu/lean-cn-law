import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国监察官法》考核、奖励与履职监督
2021-08-20 通过，2022-01-01 施行。https://jjw.bjmtg.gov.cn/jjw/c101692/202603/496ccfc1032c40b58db32f2b5e358717.shtml
第38、39、41条区分考核依据、通知复核与个人奖励。第46、47、52、55条
分别核报告、回避、处理和调离限制。每次针对同一人、同一事项和同一时点。
未核事实用三值中的未定表示。主体不符或证据冲突时不作个案结论。
-/

namespace CnLaw.Semantics.Supervisors.Oversight
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的真值表，用于拆分并列输入"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "仅在输入域及证据一致性已确认时读取计算值"]
private def checked (valid value : FactStatus) : FactStatus :=
  if valid = .established then value else .undetermined

/-! ## 年度考核记录与个人奖励 -/

/-- 年度考核等次，按原文顺序。 -/
@[legal_model, legal_non_action] inductive Grade where
  | excellent | competent | basicallyCompetent | incompetent
  deriving DecidableEq, Repr

@[legal_model] def grades : LegalModel (List Grade) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 38 "1" "优秀、称职、基本称职和不称职"
     methods := [.literal]
     conclusion := "四个年度等次相互区分。"
     scopeNote := "不将基本称职合并到称职。" },
   [.excellent, .competent, .basicallyCompetent, .incompetent]⟩

@[legal_model] def gradeTerms : LegalModel.EnumerationMapping grades where
  entries := [("优秀", [.excellent]), ("称职", [.competent]),
    ("基本称职", [.basicallyCompetent]), ("不称职", [.incompetent])]

/-- 考核结果所涉人事事项的类别，奖惩按原文合列。 -/
@[legal_model, legal_non_action] inductive Matter where
  | rank | salary | incentivesAndDiscipline | removal | demotion | dismissal
  deriving DecidableEq, Repr

@[legal_model] def matters : LegalModel (List Matter) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 38 "2"
       "调整监察官等级、工资以及监察官奖惩、免职、降职、辞退"
     methods := [.literal]
     conclusion := "等级和工资均为调整对象，另列奖惩及三类人事变动。"
     scopeNote := "仅列依据的用途，不指定具体结果。" },
   [.rank, .salary, .incentivesAndDiscipline, .removal, .demotion, .dismissal]⟩

@[legal_model] def matterTerms : LegalModel.EnumerationMapping matters where
  entries := [("调整监察官等级", [.rank]), ("工资", [.salary]), ("奖惩", [.incentivesAndDiscipline]),
    ("免职", [.removal]), ("降职", [.demotion]), ("辞退", [.dismissal])]

/-- 同一年度同一有效结果的记录可重复。空表、不同等次并存均无法确定依据。 -/
@[legal_model] def basis : LegalModel (FactStatus → List Grade → Matter → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 38 "2"
       "考核结果作为调整监察官等级、工资以及监察官奖惩、免职、降职、辞退的依据。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 38 "1"
       "年度考核结果分为优秀、称职、基本称职和不称职四个等次。", .relatedProvision, "年度结果的等次范围。"⟩]
     conclusion := "年度考核结果可作为所列各事项的依据，未设逐等次的用途限制。"
     scopeNote := "只取年度结果，不排除其他考核。不能据此直接作出人事决定。"
     assumptions := ["记录均指同一时点有效的结果，不混入被替代的旧记录。"]
     externalFacts := ["监察官身份、年度等次记录和所查人事事项。"] },
   fun officer records matter => match records with
   | [] => .undetermined
   | g :: rest => checked officer
       (if grades.expected.contains g && rest.all (· == g) && matters.expected.contains matter
        then .established else .undetermined)⟩

theorem annual_basis (g : Grade) (m : Matter) (xs : List Grade) :
    basis.expected .established (g :: xs) m = .established ↔ ∀ x ∈ xs, x = g := by
  have hg : g ∈ grades.expected := by cases g <;> decide
  have hm : m ∈ matters.expected := by cases m <;> decide
  simp [basis, checked, hg, hm, List.all_eq_true]

theorem unreliable_record (o : FactStatus) (g h : Grade) (xs : List Grade) (m : Matter)
    (ne : g ≠ h) :
    basis.expected o [] m = .undetermined ∧
    basis.expected o (g :: h :: xs) m = .undetermined := by
  simp [basis, checked, Ne.symm ne]

/-- 第一项核年度通知是否合式，第二项核对考核结果申请复核的权利。 -/
@[legal_model] def review :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 39 "1"
       "年度考核结果以书面形式通知监察官本人。监察官对考核结果如果有异议，可以申请复核。"
     methods := [.literal]
     conclusion := "年度通知须书面且向本人，异议触发可申请复核，不另要求通知合式。"
     scopeNote := "取已有年度结果的场景，不判断申请能否获支持。"
     externalFacts := ["监察官身份、同一通知是否书面、是否通知本人、是否有异议。"] },
   fun o written personal objection =>
     (checked o (written.and personal), checked o objection)⟩

theorem notice_and_review (w p objection : FactStatus) :
    (review.expected .established w p objection).2 = objection ∧
    ((review.expected .established w p objection).1 = .established ↔
      w = .established ∧ p = .established) :=
  ⟨rfl, FactStatus.and_eq_established_iff w p⟩

/-- 按第41条各项分别取证。第二项整体核实，第三、四项分别核行为与效果。 -/
@[legal_model] structure Merit where
  supervision : FactStatus
  outstandingEffect : FactStatus
  investigationOrDisposalMerit : FactStatus
  valuableRecommendation : FactStatus
  majorRiskEffect : FactStatus
  outstandingResearchOrSummary : FactStatus
  guidesWork : FactStatus
  otherMerit : FactStatus

@[legal_model] def reward : LegalModel (FactStatus → Merit → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 41 "1"
       "监察官有下列表现之一的，给予奖励："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 41 "1.1"
       "（一）履行监督职责，成效显著的；", .relatedProvision, "监督成效"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 41 "1.2"
       "（二）在调查、处置职务违法和职务犯罪工作中，做出显著成绩和贡献的；", .relatedProvision, "调查、处置工作中的成绩和贡献"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 41 "1.3"
       "（三）提出有价值的监察建议，对防止和消除重大风险隐患效果显著的；", .relatedProvision, "建议及效果"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 41 "1.4"
       "（四）研究监察理论、总结监察实践经验成果突出，对监察工作有指导作用的；", .relatedProvision, "成果及指导作用"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 41 "1.5"
       "（五）有其他功绩的。", .relatedProvision, "其他功绩"⟩]
     conclusion := "任一完整表现即可，建议有价值仍须达到重大风险隐患防消效果要求。"
     scopeNote := "限个人奖励，不选择奖励方式或核验办理手续。"
     externalFacts := ["监察官身份、各项表现及显著性、指导作用和其他功绩。"] },
   fun o f => checked o <|
     (f.supervision.and f.outstandingEffect).or (f.investigationOrDisposalMerit.or
       ((f.valuableRecommendation.and f.majorRiskEffect).or
         ((f.outstandingResearchOrSummary.and f.guidesWork).or f.otherMerit)))⟩

theorem reward_iff (f : Merit) :
    reward.expected .established f = .established ↔
      (f.supervision = .established ∧ f.outstandingEffect = .established) ∨
      f.investigationOrDisposalMerit = .established ∨
      (f.valuableRecommendation = .established ∧ f.majorRiskEffect = .established) ∨
      (f.outstandingResearchOrSummary = .established ∧ f.guidesWork = .established) ∨
      f.otherMerit = .established := by
  simp [reward, checked, either, FactStatus.and_eq_established_iff]

/-- 同为优秀，若只查第三项，效果待核与效果确证给出不同的奖励判断。 -/
theorem recommendation_effect (e : FactStatus) :
    basis.expected .established [.excellent] .incentivesAndDiscipline = .established ∧
    reward.expected .established
      ⟨.negated, .negated, .negated, .established, e, .negated, .negated, .negated⟩ = e := by
  cases e <;> decide

/-! ## 干预、接触与报告。行为人和待核报告人分别取证。 -/

/-- 两款共用的结果。登记备案只问事项，不指定登记人。 -/
@[legal_model] structure Report where
  prohibited : FactStatus
  timelyReportToSuperior : FactStatus
  registration : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def interference :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Report) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 46 "1"
       "监察官不得打听案情、过问案件、说情干预。对于上述行为，办理监察事项的监察官应当及时向上级报告。有关情况应当登记备案。"
     methods := [.literal]
     conclusion := "三类干预任一成立即须登记，办理该事项的监察官应及时上报。"
     scopeNote := "核义务发生，不核是否实际报告。报告主体不符不影响行为本身。"
     externalFacts := ["行为人监察官身份、打听、过问、说情干预、报告人是否办理本事项的监察官。"] },
   fun actor inquiry meddling intervention handler =>
     let v := checked actor (inquiry.or (meddling.or intervention))
     ⟨v, checked handler v, v⟩⟩

@[legal_model] def contact :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Report) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 46 "2"
       "办理监察事项的监察官未经批准不得接触被调查人、涉案人员及其特定关系人，或者与其进行交往。对于上述行为，知悉情况的监察官应当及时向上级报告。有关情况应当登记备案。"
     methods := [.literal]
     conclusion := "未经批准同时限定接触和交往。知情监察官须及时上报，不以其承办为限。"
     scopeNote := "每次仅查同一行为及其批准范围。对象限被调查人、涉案人员及其特定关系人。"
     externalFacts := ["行为人是否承办监察官、对法定对象的接触、交往、相应批准、报告人是否知情监察官。"] },
   fun handler meeting association approved informed =>
     let v := checked handler ((meeting.or association).and approved.not)
     ⟨v, checked informed v, v⟩⟩

theorem interference_report (a b c : FactStatus) :
    (interference.expected .established a b c .established).timelyReportToSuperior = .established ↔
      a = .established ∨ b = .established ∨ c = .established := by
  simp [interference, checked, either]

theorem contact_report (m a p : FactStatus) :
    (contact.expected .established m a p .established).timelyReportToSuperior = .established ↔
      (m = .established ∨ a = .established) ∧ p = .negated := by
  cases m <;> cases a <;> cases p <;> decide

theorem different_reporters (p : FactStatus) :
    (interference.expected .established .established .negated .negated .negated) =
      ⟨.established, .undetermined, .established⟩ ∧
    contact.expected .established .negated .established p .established =
      ⟨p.not, p.not, p.not⟩ := by
  cases p <;> decide

/-! ## 事项回避与调离保障 -/

/-- 第一项按三种关系对象分别核定。利害关系须指向所办事项。 -/
@[legal_model] structure Conflict where
  kinOfSubject : FactStatus
  kinOfInformant : FactStatus
  kinOfAccuser : FactStatus
  formerWitness : FactStatus
  personalInterest : FactStatus
  kinInterest : FactStatus
  otherImpartialityRisk : FactStatus

@[legal_model] structure Recusal where
  selfDuty : FactStatus
  requestRight : FactStatus
  authorityDuty : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def recuse :
    LegalModel (FactStatus → Conflict → FactStatus → FactStatus → Recusal) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 47 "1"
       "办理监察事项的监察官有下列情形之一的，应当自行回避，监察对象、检举人、控告人及其他有关人员也有权要求其回避；没有主动申请回避的，监察机关应当依法决定其回避："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 47 "1.1"
       "（一）是监察对象或者检举人、控告人的近亲属的；", .relatedProvision, "近亲属关系"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 47 "1.2"
       "（二）担任过本案的证人的；", .relatedProvision, "证人"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 47 "1.3"
       "（三）本人或者其近亲属与办理的监察事项有利害关系的；", .relatedProvision, "利害关系"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 47 "1.4"
       "（四）有可能影响监察事项公正处理的其他情形的。", .relatedProvision, "其他公正风险"⟩]
     conclusion := "事由之一即触发自行回避及有关人员的请求权。未主动申请时监察机关应依法决定回避，无须先有人提出要求。"
     scopeNote := "第三项输出只核未主动申请这一分支，不判断主动申请后的审批权限。"
     externalFacts := ["是否办理事项的监察官、各事由、请求人是否为监察对象、检举人、控告人或其他有关人员、是否主动申请。"] },
   fun handler f entitled applied =>
     let duty := checked handler (f.kinOfSubject.or (f.kinOfInformant.or (f.kinOfAccuser.or
       (f.formerWitness.or (f.personalInterest.or (f.kinInterest.or f.otherImpartialityRisk))))))
     ⟨duty, checked entitled duty, checked handler (duty.and applied.not)⟩⟩

theorem self_recusal (f : Conflict) (r a : FactStatus) :
    (recuse.expected .established f r a).selfDuty = .established ↔
      f.kinOfSubject = .established ∨ f.kinOfInformant = .established ∨
      f.kinOfAccuser = .established ∨ f.formerWitness = .established ∨
      f.personalInterest = .established ∨ f.kinInterest = .established ∨
      f.otherImpartialityRisk = .established := by
  simp [recuse, checked, either]

theorem authority_decision (f : Conflict) (r a : FactStatus) :
    (recuse.expected .established f r a).authorityDuty = .established ↔
      (recuse.expected .established f r a).selfDuty = .established ∧ a = .negated := by
  cases a <;> simp [recuse, checked, FactStatus.and_eq_established_iff, FactStatus.not]

theorem witness_request (a : FactStatus) :
    recuse.expected .established
      ⟨.negated, .negated, .negated, .established, .negated, .negated, .negated⟩
      .established a = ⟨.established, .established, a.not⟩ := by
  cases a <;> decide

/-- 各字段按第55条完整例外取证。任职回避需要按规定另查。 -/
@[legal_model] structure TransferGrounds where
  officeRecusal : FactStatus
  rotation : FactStatus
  reorganizationNeed : FactStatus
  unfitDueToMisconduct : FactStatus
  otherLegalGround : FactStatus

@[legal_model] def transferBar : LegalModel (FactStatus → TransferGrounds → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 55 "1"
       "除下列情形外，不得将监察官调离："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 55 "1.1"
       "（一）按规定需要任职回避的；", .relatedProvision, "任职回避"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 55 "1.2"
       "（二）按规定实行任职交流的；", .relatedProvision, "交流"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 55 "1.3"
       "（三）因机构、编制调整需要调整工作的；", .relatedProvision, "机构、编制调整"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 55 "1.4"
       "（四）因违纪违法不适合继续从事监察工作的；", .relatedProvision, "违纪违法且不适任"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 55 "1.5"
       "（五）法律规定的其他情形。", .relatedProvision, "其他法律依据"⟩]
     conclusion := "全部例外排除才确认禁止调离。例外成立只解除本条禁止。"
     scopeNote := "不由个案自行回避推出任职回避，不决定调离。"
     externalFacts := ["监察官身份和逐项核实的调离事由。"] },
   fun o f => checked o (f.officeRecusal.or (f.rotation.or (f.reorganizationNeed.or
     (f.unfitDueToMisconduct.or f.otherLegalGround)))).not⟩

theorem transfer_bar_iff (f : TransferGrounds) :
    transferBar.expected .established f = .established ↔
      f.officeRecusal = .negated ∧ f.rotation = .negated ∧ f.reorganizationNeed = .negated ∧
      f.unfitDueToMisconduct = .negated ∧ f.otherLegalGround = .negated := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  simp [transferBar, checked, hn, FactStatus.or_eq_negated_iff]

theorem recusal_without_transfer (r : FactStatus) :
    (recuse.expected .established
      ⟨.negated, .negated, .negated, .negated, .negated, .established, .negated⟩
      r .negated).authorityDuty = .established ∧
    transferBar.expected .established
      ⟨.negated, .negated, .negated, .negated, .negated⟩ = .established := by
  exact ⟨rfl, rfl⟩

/-! ## 第52条　处理与刑事责任 -/

/-- 按第一款顺序。前八项及第十项各为完整法律评价，不从部分事实推定。
第九项细分事故成因与事故后的三类行为，后者按同一事故核定。 -/
@[legal_model] structure Conduct where
  corruption : FactStatus
  supervisoryFailure : FactStatus
  improperCaseHandling : FactStatus
  abuseOfInfluence : FactStatus
  informationBreach : FactStatus
  evidenceTampering : FactStatus
  coercionOrAbuse : FactStatus
  unlawfulMeasuresOrProperty : FactStatus
  accidentInViolation : FactStatus
  concealedAfterAccident : FactStatus
  falseReportAfterAccident : FactStatus
  mishandledAfterAccident : FactStatus
  otherDutyOffense : FactStatus

@[legal_model] def listed : LegalModel (Conduct → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1"
       "监察官有下列行为之一的，依法给予处理；构成犯罪的，依法追究刑事责任："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.1"
       "（一）贪污贿赂的；", .relatedProvision, "贪污贿赂"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.2"
       "（二）不履行或者不正确履行监督职责，应当发现的问题没有发现，或者发现问题不报告、不处置，造成恶劣影响的；", .relatedProvision, "监督失责"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.3"
       "（三）未经批准、授权处置问题线索，发现重大案情隐瞒不报，或者私自留存、处理涉案材料的；", .relatedProvision, "线索、案情、材料"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.4"
       "（四）利用职权或者职务上的影响干预调查工作、以案谋私的；", .relatedProvision, "职权或职务影响"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.5"
       "（五）窃取、泄露调查工作信息，或者泄露举报事项、举报受理情况以及举报人信息的；", .relatedProvision, "信息"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.6"
       "（六）隐瞒、伪造、变造、故意损毁证据、案件材料的；", .relatedProvision, "证据和案件材料"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.7"
       "（七）对被调查人或者涉案人员逼供、诱供，或者侮辱、打骂、虐待、体罚、变相体罚的；", .relatedProvision, "逼供等行为"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.8"
       "（八）违反规定采取调查措施或者处置涉案财物的；", .relatedProvision, "调查措施、涉案财物"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.9"
       "（九）违反规定发生办案安全事故，或者发生安全事故后隐瞒不报、报告失实、处置不当的；", .relatedProvision, "事故和事后行为"⟩,
       ⟨.inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "1.10"
       "（十）其他职务违法犯罪行为。", .relatedProvision, "其他职务违法犯罪"⟩]
     conclusion := "任一项即可。事故后报告失实等不另要求事故本身系违反规定发生。"
     scopeNote := "仅判行为归类。事故后各字段均包含已发生事故及时间先后。"
     externalFacts := ["各完整项是否成立及第九项各分支。"] },
   fun f => f.corruption.or (f.supervisoryFailure.or (f.improperCaseHandling.or
     (f.abuseOfInfluence.or (f.informationBreach.or (f.evidenceTampering.or
       (f.coercionOrAbuse.or (f.unlawfulMeasuresOrProperty.or (f.accidentInViolation.or
         (f.concealedAfterAccident.or (f.falseReportAfterAccident.or
           (f.mishandledAfterAccident.or f.otherDutyOffense)))))))))))⟩

theorem listed_iff (f : Conduct) :
    listed.expected f = .established ↔
      f.corruption = .established ∨ f.supervisoryFailure = .established ∨
      f.improperCaseHandling = .established ∨ f.abuseOfInfluence = .established ∨
      f.informationBreach = .established ∨ f.evidenceTampering = .established ∨
      f.coercionOrAbuse = .established ∨ f.unlawfulMeasuresOrProperty = .established ∨
      f.accidentInViolation = .established ∨ f.concealedAfterAccident = .established ∨
      f.falseReportAfterAccident = .established ∨ f.mishandledAfterAccident = .established ∨
      f.otherDutyOffense = .established := by
  simp [listed, either]

/-- 同一行为的主体、列举项、是否构罪，以及第二款的其他行为与两项影响。 -/
@[legal_model] structure Incident where
  officer : FactStatus
  conduct : Conduct
  constitutesCrime : FactStatus
  otherMisconduct : FactStatus
  harmsImage : FactStatus
  harmsInterests : FactStatus

@[legal_model] structure Liability where
  treatment : FactStatus
  criminal : FactStatus
  corresponding : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def liability : LegalModel (Incident → Liability) :=
  ⟨{ source := .inEdition ⟨"cn_02_049", "2022-01-01"⟩ 52 "2"
       "监察官有其他违纪违法行为，影响监察官队伍形象，损害国家和人民利益的，依法追究相应责任。"
     methods := [.literal, .systematic]
     supporting := [⟨listed.reading.source, .relatedProvision, "第一款的处理与追刑条件。"⟩]
     conclusion := "第一款依法处理，构罪另追刑责。第二款其他违纪违法还须同时影响队伍形象、损害国家和人民利益。"
     scopeNote := "只核各分支触发，不指定处分种类。其他行为与第一款按同一行为互斥核对。"
     assumptions := ["同一行为同时确认为列举及其他行为时，分类冲突，三项均未定。"]
     externalFacts := ["监察官身份、第一款行为分类、该行为构罪评价、第二款其他违纪违法及其两项后果。"] },
   fun i =>
     let hit := listed.expected i.conduct
     if i.officer ≠ .established ∨ (hit = .established ∧ i.otherMisconduct = .established)
     then ⟨.undetermined, .undetermined, .undetermined⟩
     else ⟨hit, hit.and i.constitutesCrime,
       i.otherMisconduct.and (i.harmsImage.and i.harmsInterests)⟩⟩

theorem criminal_threshold (f : Conduct) (crime image interests : FactStatus) :
    (liability.expected ⟨.established, f, crime, .negated, image, interests⟩).criminal =
      .established ↔ listed.expected f = .established ∧ crime = .established := by
  simp [liability, FactStatus.and_eq_established_iff]

theorem after_accident (f : Conduct) (h : f.falseReportAfterAccident = .established)
    (crime image interests : FactStatus) :
    liability.expected ⟨.established, f, crime, .negated, image, interests⟩ =
      ⟨.established, crime, .negated⟩ := by
  have l : listed.expected f = .established := by simp [listed, either, h]
  simp [liability, l, FactStatus.established_and]
  rfl

theorem other_responsibility (f : Conduct) (h : listed.expected f = .negated)
    (crime image interests : FactStatus) :
    (liability.expected ⟨.established, f, crime, .established, image, interests⟩).corresponding =
      .established ↔ image = .established ∧ interests = .established := by
  simp [liability, h, FactStatus.and_eq_established_iff]

theorem unresolved_liability (i : Incident)
    (h : i.officer ≠ .established ∨
      (listed.expected i.conduct = .established ∧ i.otherMisconduct = .established)) :
    liability.expected i = ⟨.undetermined, .undetermined, .undetermined⟩ := by
  simp [liability, h]

example : liability.expected
    ⟨.established, ⟨.negated, .negated, .negated, .negated, .negated, .negated,
      .negated, .negated, .negated, .negated, .established, .negated, .negated⟩,
      .undetermined, .negated, .negated, .negated⟩ =
    ⟨.established, .undetermined, .negated⟩ := by decide

/-! ## 登记、要求回避与依法处理的三值条件 -/

theorem interference_registration_eq (actor inquiry meddling intervention handler : FactStatus) :
    (interference.expected actor inquiry meddling intervention handler).registration =
      if actor = .established then inquiry.or (meddling.or intervention)
      else .undetermined := rfl

theorem contact_registration_eq (handler meeting association approved informed : FactStatus) :
    (contact.expected handler meeting association approved informed).registration =
      if handler = .established then (meeting.or association).and approved.not
      else .undetermined := rfl

theorem recusal_request_eq (handler : FactStatus) (f : Conflict) (entitled applied : FactStatus) :
    (recuse.expected handler f entitled applied).requestRight =
      if handler = .established ∧ entitled = .established then
        f.kinOfSubject.or (f.kinOfInformant.or (f.kinOfAccuser.or
          (f.formerWitness.or (f.personalInterest.or (f.kinInterest.or f.otherImpartialityRisk)))))
      else .undetermined := by
  cases handler <;> cases entitled <;> rfl

theorem recusal_request_unverified (handler : FactStatus) (f : Conflict) (applied : FactStatus) :
    (recuse.expected handler f .undetermined applied).requestRight = .undetermined := by
  simp [recusal_request_eq]

-- 仅近亲属有利害关系且未主动申请。若请求权只查曾任证人，中项会误为否定。
example : recuse.expected .established
    ⟨.negated, .negated, .negated, .negated, .negated, .established, .negated⟩
    .established .negated = ⟨.established, .established, .established⟩ := by decide

theorem listed_treatment_eq (i : Incident) :
    (liability.expected i).treatment =
      let f := i.conduct
      let hit := f.corruption.or (f.supervisoryFailure.or (f.improperCaseHandling.or
        (f.abuseOfInfluence.or (f.informationBreach.or (f.evidenceTampering.or
          (f.coercionOrAbuse.or (f.unlawfulMeasuresOrProperty.or (f.accidentInViolation.or
            (f.concealedAfterAccident.or (f.falseReportAfterAccident.or
              (f.mishandledAfterAccident.or f.otherDutyOffense)))))))))))
      if i.officer ≠ .established ∨ (hit = .established ∧ i.otherMisconduct = .established)
      then .undetermined else hit := by
  change (liability.expected i).treatment =
    if i.officer ≠ .established ∨
      (listed.expected i.conduct = .established ∧ i.otherMisconduct = .established)
    then .undetermined else listed.expected i.conduct
  simp only [liability]
  split <;> rfl

-- 按法条顺序核对各模型的主法源。
example :
    [grades.reading, matters.reading, basis.reading, review.reading, reward.reading,
     interference.reading, contact.reading, recuse.reading, listed.reading,
     liability.reading, transferBar.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph)) =
    [(38, "1"), (38, "2"), (38, "2"), (39, "1"), (41, "1"),
     (46, "1"), (46, "2"), (47, "1"), (52, "1"), (52, "2"), (55, "1")] := rfl

-- 同序逐个核对辅助法源，保留空列表和第52条第二款对第一款的引用。
example :
    [grades.reading, matters.reading, basis.reading, review.reading, reward.reading,
     interference.reading, contact.reading, recuse.reading, listed.reading,
     liability.reading, transferBar.reading].map
      (fun r => r.supporting.map (fun s =>
        (s.source.provision.article, s.source.provision.paragraph))) =
    [[], [], [(38, "1")], [],
     [(41, "1.1"), (41, "1.2"), (41, "1.3"), (41, "1.4"), (41, "1.5")],
     [], [],
     [(47, "1.1"), (47, "1.2"), (47, "1.3"), (47, "1.4")],
     [(52, "1.1"), (52, "1.2"), (52, "1.3"), (52, "1.4"), (52, "1.5"),
      (52, "1.6"), (52, "1.7"), (52, "1.8"), (52, "1.9"), (52, "1.10")],
     [(52, "1")],
     [(55, "1.1"), (55, "1.2"), (55, "1.3"), (55, "1.4"), (55, "1.5")]] := rfl

end CnLaw.Semantics.Supervisors.Oversight
