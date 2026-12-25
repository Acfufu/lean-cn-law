import CnLaw.Semantics.Procedural.CriminalProcedure.Reconciliation
import CnLaw.Semantics.Procedural.CriminalProcedurePart2.JuvenileAndReconciliation
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国刑事诉讼法》第五编第二章（2018年10月26日第三次修正施行）
全国人大常委会公报 2018 年第 6 号，第288至290条
https://wb.flk.npc.gov.cn/flfg/PDF/da00605597e54c3099cf628755a26e67.pdf#page=32

先按款、句核对原文，再连接公诉案件范围、前史排除、双方实际和解、
本阶段听取与审查、首次主持制书及协议达成后的选项。仅论本人参与。
不处理代为和解、已有协议异议复审或实际处分。三态合取中已否定优先。
-/

namespace CnLaw.Semantics.Procedural.CriminalProcedurePart2.ReconciliationProcedure

open CnLaw CnLaw.Organization CnLaw.Semantics.CriminalReconciliation
open CnLaw.Semantics.Procedural.CriminalProcedurePart2.JuvenileAndReconciliation
open CnLaw.Semantics.Shared.ActionVocabulary (Action)

/-- 民间纠纷三年项、非渎职过失七年项及跨两项适用的故意犯罪排除事由。 -/
@[legal_model, legal_non_action] inductive Ground where
  | privateThree | negligentSeven | intentionalBar
  deriving DecidableEq, Repr

/-- 按主体和对象区分听取、审查、主持制书、两种建议、附加条件下不起诉和法院从宽。 -/
@[legal_model, legal_action] inductive Measure where
  | hear | review | draft
  | policeSuggestion | prosecutorSuggestion | declineMinorNoPenalty | courtLeniency
  deriving DecidableEq, Repr

@[legal_model] def entryModel : LegalModel (List Ground) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_001", "2018-10-26"⟩ (.ordinary 288) "1"
    "下列公诉案件，犯罪嫌疑人、被告人真诚悔罪，通过向被害人赔偿损失、赔礼道歉等方式获得被害人谅解，被害人自愿和解的，双方当事人可以和解：\n（一）因民间纠纷引起，涉嫌刑法分则第四章、第五章规定的犯罪案件，可能判处三年有期徒刑以下刑罚的；\n（二）除渎职犯罪以外的可能判处七年有期徒刑以下刑罚的过失犯罪案件。").literalModel
    "真诚悔罪、通过赔偿道歉等取得谅解且被害人自愿，两项至少满足一项，允许重叠。" "只核对本章公诉案件的条文分支，事实认定与裁量结果由外部提供。" [.privateThree, .negligentSeven]

@[legal_model] def entryMap : LegalModel.EnumerationMapping entryModel :=
  entryModel.mapSingleExplicit "双方当事人可以和解" [.privateThree, .negligentSeven]

/-- 第一款的共同条件同时约束两项，不能只附在民间纠纷项上。 -/
@[legal_model] def entryConditions : LegalModel.EnumerationMapping entryModel :=
  entryModel.mapSingleExplicit "下列公诉案件，犯罪嫌疑人、被告人真诚悔罪，通过向被害人赔偿损失、赔礼道歉等方式获得被害人谅解，被害人自愿和解的，双方当事人可以和解："
    [.privateThree, .negligentSeven]

/-- 独立对应两个选择项，保留各自的案件类别和刑罚上限。 -/
@[legal_model] def entryAlternatives : LegalModel.EnumerationMapping entryModel :=
  entryModel.mapEntries [
    ("（一）因民间纠纷引起，涉嫌刑法分则第四章、第五章规定的犯罪案件，可能判处三年有期徒刑以下刑罚的；", [.privateThree]),
    ("（二）除渎职犯罪以外的可能判处七年有期徒刑以下刑罚的过失犯罪案件。", [.negligentSeven])]

@[norm_projection] def entryProjection : LegalModel.EnumerationProjection entryModel :=
  entryMap.statement .permission "双方当事人"
    (decode := fun text => do
      let permitted ← entryMap.decodeExact "可以和解" "双方当事人可以和解" text
      let [intro, firstItem, secondItem] := entryModel.quotation.splitOn "\n" | none
      let common ← entryConditions.decode intro
      let firstGround ← entryAlternatives.decode firstItem
      let secondGround ← entryAlternatives.decode secondItem
      guard (common == permitted && firstGround == [.privateThree] &&
        secondGround == [.negligentSeven] && firstGround ++ secondGround == common)
      return permitted)
    (prerequisites := ["公诉案件", "犯罪嫌疑人、被告人真诚悔罪", "通过向被害人赔偿损失、赔礼道歉等方式获得被害人谅解", "被害人自愿和解", "因民间纠纷引起，涉嫌刑法分则第四章、第五章规定的犯罪案件，可能判处三年有期徒刑以下刑罚的；或者除渎职犯罪以外的可能判处七年有期徒刑以下刑罚的过失犯罪案件"])
    (territorialScope := some "公诉案件") (joinPrintedLines := true)
    (quantityConstraint := some "三年有期徒刑以下刑罚；七年有期徒刑以下刑罚")

@[legal_model] def barModel : LegalModel (List Ground) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_001", "2018-10-26"⟩ (.ordinary 288) "2"
    "犯罪嫌疑人、被告人在五年以内曾经故意犯罪的，不适用本章规定的程序。").literalModel
    "五年以内曾经故意犯罪排除本章程序。" "只核对本章公诉案件的条文分支，事实认定与裁量结果由外部提供。" [.intentionalBar]

@[legal_model] def barMap : LegalModel.EnumerationMapping barModel :=
  barModel.mapSingleExplicit "犯罪嫌疑人、被告人在五年以内曾经故意犯罪的，不适用本章规定的程序" [.intentionalBar]

@[norm_projection] def barProjection : LegalModel.EnumerationProjection barModel :=
  barMap.statement .exemption "犯罪嫌疑人、被告人"
    (decode := barMap.decodeExact "不适用本章规定的程序" "犯罪嫌疑人、被告人在五年以内曾经故意犯罪的，不适用本章规定的程序")
    (prerequisites := ["在五年以内曾经故意犯罪"])
    (territorialScope := some "公诉案件") (proceduralTiming := some "五年以内")
    (quantityConstraint := some "五年")

@[legal_model] def hearingModel : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_001", "2018-10-26"⟩ (.ordinary 289) "1"
    "双方当事人和解的，公安机关、人民检察院、人民法院应当听取当事人和其他有关人员的意见，对和解的自愿性、合法性进行审查，并主持制作和解协议书。").literalModel
    "双方已和解才触发听取与审查，主持制书另核审查结论。" "只核对本章公诉案件的条文分支，事实认定与裁量结果由外部提供。" [.hear, .review, .draft]

@[legal_model] def hearingMap : LegalModel.EnumerationMapping hearingModel :=
  hearingModel.mapSingleExplicit "双方当事人和解的，公安机关、人民检察院、人民法院应当听取当事人和其他有关人员的意见，对和解的自愿性、合法性进行审查，并主持制作和解协议书" [.hear, .review, .draft]

@[norm_projection] def hearingProjection : LegalModel.EnumerationProjection hearingModel :=
  hearingMap.statement .duty "公安机关、人民检察院、人民法院"
    (decode := hearingMap.decodeExact "听取当事人和其他有关人员的意见，对和解的自愿性、合法性进行审查，并主持制作和解协议书" "双方当事人和解的，公安机关、人民检察院、人民法院应当听取当事人和其他有关人员的意见，对和解的自愿性、合法性进行审查，并主持制作和解协议书")
    (prerequisites := ["双方当事人和解"])

@[legal_model] def policeModel : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_001", "2018-10-26"⟩ (.ordinary 290) "1"
    "对于达成和解协议的案件，公安机关可以向人民检察院提出从宽处理的建议。").literalModel
    "公安机关可向检察院建议从宽处理，不能据此决定不起诉。" "只核对本章公诉案件的条文分支，事实认定与裁量结果由外部提供。" [.policeSuggestion]

@[legal_model] def policeMap : LegalModel.EnumerationMapping policeModel :=
  policeModel.mapSingleExplicit "对于达成和解协议的案件，公安机关可以向人民检察院提出从宽处理的建议" [.policeSuggestion]

@[norm_projection] def policeProjection : LegalModel.EnumerationProjection policeModel :=
  policeMap.statement .authority "公安机关"
    (decode := policeMap.decodeExact "向人民检察院提出从宽处理的建议" "对于达成和解协议的案件，公安机关可以向人民检察院提出从宽处理的建议")
    (prerequisites := ["对于达成和解协议的案件"])

@[legal_model] def prosecutorModel : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_001", "2018-10-26"⟩ (.ordinary 290) "1"
    "人民检察院可以向人民法院提出从宽处罚的建议；对于犯罪情节轻微，不需要判处刑罚的，可以作出不起诉的决定。").literalModel
    "承接首句协议前提，轻微且无需判刑仅限制不起诉，不限制向法院建议从宽处罚。" "只核对本章公诉案件的条文分支，事实认定与裁量结果由外部提供。" [.prosecutorSuggestion, .declineMinorNoPenalty]

@[legal_model] def prosecutorMap : LegalModel.EnumerationMapping prosecutorModel :=
  prosecutorModel.mapSingleExplicit "人民检察院可以向人民法院提出从宽处罚的建议；对于犯罪情节轻微，不需要判处刑罚的，可以作出不起诉的决定" [.prosecutorSuggestion, .declineMinorNoPenalty]

@[norm_projection] def prosecutorProjection : LegalModel.EnumerationProjection prosecutorModel :=
  prosecutorMap.statement .authority "人民检察院"
    (decode := prosecutorMap.decodeExact "向人民法院提出从宽处罚的建议；对于犯罪情节轻微，不需要判处刑罚的，作出不起诉的决定" "人民检察院可以向人民法院提出从宽处罚的建议；对于犯罪情节轻微，不需要判处刑罚的，可以作出不起诉的决定")
    (prerequisites := ["对于达成和解协议的案件"])

@[legal_model] def courtModel : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_001", "2018-10-26"⟩ (.ordinary 290) "1"
    "人民法院可以依法对被告人从宽处罚。").literalModel
    "承接首句协议前提，法院可依法对被告人从宽处罚，具体量刑另核。" "只核对本章公诉案件的条文分支，事实认定与裁量结果由外部提供。" [.courtLeniency]

@[legal_model] def courtMap : LegalModel.EnumerationMapping courtModel :=
  courtModel.mapSingleExplicit "人民法院可以依法对被告人从宽处罚" [.courtLeniency]

@[norm_projection] def courtProjection : LegalModel.EnumerationProjection courtModel :=
  courtMap.statement .authority "人民法院"
    (decode := courtMap.decodeExact "依法对被告人从宽处罚" "人民法院可以依法对被告人从宽处罚")
    (prerequisites := ["对于达成和解协议的案件"])

/-- 共享词只标示动作成分。两种建议同为提交，受文机关及建议内容保留在本地类型中。 -/
@[legal_model] def actions : LegalModel (Measure → List Action) :=
  hearingModel.reading.source.literalModel
    "听取与审查分列，主持制作兼有主持与起草。两种提出建议均指提交，作出不起诉是决定，从宽处罚是法院行使职权。"
    "抽象动作不确定个案权限和处理结果。"
    (fun
      | .hear => [.hear]
      | .review => [.examine]
      | .draft => [.preside, .draft]
      | .policeSuggestion | .prosecutorSuggestion => [.submit]
      | .declineMinorNoPenalty => [.decide]
      | .courtLeniency => [.exerciseAuthority])
    (supporting := [.related policeModel.reading.source "公安向检察院提出建议。",
      .related prosecutorModel.reading.source "检察院建议或决定的对象不同。",
      .related courtModel.reading.source "法院对被告人从宽处罚。"])

/-- 对照原文动作和独立预期，连同共享词一起核对，区分两个同为提交的建议。 -/
theorem measures_by_actor :
    hearingModel.expected = [.hear, .review, .draft] ∧
    policeModel.expected = [.policeSuggestion] ∧
    prosecutorModel.expected = [.prosecutorSuggestion, .declineMinorNoPenalty] ∧
    courtModel.expected = [.courtLeniency] ∧
    (hearingModel.expected ++ policeModel.expected ++ prosecutorModel.expected ++
      courtModel.expected).map actions.expected =
      [[.hear], [.examine], [.preside, .draft], [.submit], [.submit], [.decide], [.exerciseAuthority]] := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- 第288条。案件、当事人条件已核定。前史可只查明部分，未查全时仍可由已知前史排除。 -/
@[legal_model] def admission : LegalModel (Charge → Parties → List Prior → Bool → FactStatus) :=
  entryModel.reading.source.literalModel
    "两项之一与三个共同条件均成立且未触发第二款方可适用。已知排除事由不受剩余前史影响。"
    "仅公诉案件。案件类型、刑罚评价和当事人条件待核时不调用布尔模型。"
    (fun c a ps complete =>
      (FactStatus.ofBool (eligible c a ps)).and
        (if complete then .established else .undetermined))
    (methods := [.literal, .systematic])
    (supporting := [.related barModel.reading.source "排除整个第二章程序。"])
    (assumptions := ["沿用既有刑罚分档，有期徒刑按正整数月比较36、84月闭上界。",
      "从本次犯罪回看，外部按日历月向上取整，恰五年为60，刚超过为61。"])
    (externalFacts := ["民间纠纷、涉嫌章节、过错、可能刑罚、真诚悔罪、经赔偿道歉等获谅解及被害人自愿。",
      "已查明的犯罪及故意或过失、间隔和前史是否查全。不得只查已追究记录。"])

/-- 前史查全时还原既有资格判断。未查全时，已知不符仍为否，其余待核。 -/
theorem admission_status (c : Charge) (a : Parties) (ps : List Prior) (b : Bool) :
    (admission.expected c a ps b = .established ↔ eligible c a ps = true ∧ b = true) ∧
    (admission.expected c a ps b = .negated ↔ eligible c a ps = false) ∧
    (admission.expected c a ps b = .undetermined ↔ eligible c a ps = true ∧ b = false) := by
  simp only [admission, LawSource.SourceText.literalModel, LegalModel.literal]
  cases b <;> cases eligible c a ps <;> decide

/-- 补入任何一项前史后的三态等式。故意且至多60个月即排除，其余保持原值。 -/
theorem prior_effect (c : Charge) (a : Parties) (ps : List Prior) (complete : Bool) (p : Prior) :
    admission.expected c a (p :: ps) complete =
      if p.fault = .intentional ∧ p.monthsCeil ≤ 60 then .negated
      else admission.expected c a ps complete := by
  by_cases h : p.fault = .intentional ∧ p.monthsCeil ≤ 60
  · have hb : bars p = true := by simp [bars, h.1, h.2]
    simp [admission, LawSource.SourceText.literalModel, LegalModel.literal, eligible, hb, h, FactStatus.ofBool, FactStatus.negated_and]
  · have hb : bars p = false := by
      apply Bool.eq_false_iff.mpr
      simpa [bars] using h
    simp [admission, LawSource.SourceText.literalModel, LegalModel.literal, eligible, hb, h]

/-- 本阶段双方已和解、听取完毕、审查确认自愿与合法、主持制作协议书分别取证。
协议是否达成并可作为第290条依据另核。轻微、无需判刑也各自独立。 -/
@[legal_model] structure RecordFacts where
  reconciled : FactStatus
  heard : FactStatus
  voluntary : FactStatus
  lawful : FactStatus
  drafted : FactStatus
  agreement : FactStatus
  minor : FactStatus
  noPenalty : FactStatus

/-- 第289条的首次制书路径。单独核对适格性，不以获得谅解推定双方已经和解。 -/
@[legal_model] def reviewed : LegalModel (FactStatus → RecordFacts → FactStatus) :=
  hearingModel.reading.source.literalModel
    "本章适格与双方和解触发听取及审查。完成路径还要听取当事人及其他有关人员意见、审查确认自愿合法并主持制书。"
    "仅检验本阶段完成情况。未完成不推出协议无效。"
    (fun e f => e.and (art289ReconciliationReview.expected
      ⟨f.reconciled, f.heard, f.voluntary.and f.lawful, f.drafted⟩))
    (methods := [.literal, .systematic])
    (supporting := [.related entryModel.reading.source "公诉案件和解范围。",
      .related barModel.reading.source "排除本章程序。"])
    (externalFacts := ["适格状态、实际和解、听取范围、审查结论和主持制书分别核定。"])

/-- 第289条的成立与否定边界。任一否定排除完成，其余有未决则待核。 -/
theorem reviewed_iff (e : FactStatus) (f : RecordFacts) :
    (reviewed.expected e f = .established ↔ e = .established ∧ f.reconciled = .established ∧
      f.heard = .established ∧ f.voluntary = .established ∧ f.lawful = .established ∧
      f.drafted = .established) ∧
    (reviewed.expected e f = .negated ↔ e = .negated ∨ f.reconciled = .negated ∨
      f.heard = .negated ∨ f.voluntary = .negated ∨ f.lawful = .negated ∨
      f.drafted = .negated) := by
  simp [reviewed, LawSource.SourceText.literalModel, LegalModel.literal, art289ReconciliationReview, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

/-- 第290条检察环节。分别查询这一路径是否具备建议和不起诉条件。
将程序完成状态与独立的协议依据合取，只报告沿此路径能否到达相应选项。 -/
@[legal_model] def options :
    LegalModel (Charge → Parties → List Prior → Bool → RecordFacts → Art290ReconciliationLeniencyOutcome) :=
  prosecutorModel.reading.source.literalModel
    "承接首句达成协议的条件。分号后两个追加条件仅限制不起诉，不能倒推为从宽建议条件。"
    "限第288条适格并经第289条首次制书的检察环节。首输出在此取向法院建议从宽处罚的含义。"
    (fun c a ps complete f =>
      art290ReconciliationLeniency.expected
        ⟨(reviewed.expected (admission.expected c a ps complete) f).and f.agreement,
          f.minor.and f.noPenalty⟩)
    (methods := [.literal, .systematic])
    (supporting := [.related entryModel.reading.source "公诉案件范围。",
      .related barModel.reading.source "前史排除。",
      .related hearingModel.reading.source "协议审查。",
      .related policeModel.reading.source "首句给出协议前提。"])
    (externalFacts := ["按第288、289条分别核实适格与过程。另核协议达成及效力、犯罪情节轻微、无需判刑。"])

/-- 两个输出逐项刻画。建议条件齐备时，任一追加条件待核且另一项未否定则不起诉仍待核。 -/
theorem options_iff (c : Charge) (a : Parties) (ps : List Prior) (b : Bool) (f : RecordFacts) :
    let r := reviewed.expected (admission.expected c a ps b) f
    let o := options.expected c a ps b f
    (o.agenciesMayRecommendOrImposeLeniency = .established ↔
      r = .established ∧ f.agreement = .established) ∧
    (o.agenciesMayRecommendOrImposeLeniency = .negated ↔
      r = .negated ∨ f.agreement = .negated) ∧
    (o.procuratorateMayNonProsecute = .established ↔
      r = .established ∧ f.agreement = .established ∧ f.minor = .established ∧ f.noPenalty = .established) ∧
    (o.procuratorateMayNonProsecute = .negated ↔
      r = .negated ∨ f.agreement = .negated ∨ f.minor = .negated ∨ f.noPenalty = .negated) := by
  simp [options, LawSource.SourceText.literalModel, LegalModel.literal, art290ReconciliationLeniency, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

/-- 从前史直接到不起诉选项。即使协议等事实待核，已知五年内故意犯罪仍排除此途径。 -/
theorem prior_to_decision (c : Charge) (a : Parties) (ps : List Prior) (b : Bool)
    (f : RecordFacts) (p : Prior) :
    (options.expected c a (p :: ps) b f).procuratorateMayNonProsecute =
      if p.fault = .intentional ∧ p.monthsCeil ≤ 60 then .negated
      else (options.expected c a ps b f).procuratorateMayNonProsecute := by
  simp only [options, LawSource.SourceText.literalModel, LegalModel.literal, prior_effect]
  split
  · simp [reviewed, LawSource.SourceText.literalModel, LegalModel.literal, art290ReconciliationLeniency, FactStatus.negated_and]
  · rfl

end CnLaw.Semantics.Procedural.CriminalProcedurePart2.ReconciliationProcedure
