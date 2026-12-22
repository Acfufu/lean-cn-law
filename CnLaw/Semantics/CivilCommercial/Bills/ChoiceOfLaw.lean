import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 同一涉外票据上不同事项的准据法
《中华人民共和国票据法》2004年8月28日修正施行，第94条、第95条第1款、第96至101条。
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5211816/content.html

按一张票据的一项争议核查。先查境内外行为，再查该事项上的条约差异和保留。
以下输出的是连接点，不直接确定国家、实体权利或实际期限。
-/

namespace CnLaw.Semantics.Bills.ChoiceOfLaw
open CnLaw CnLaw.Organization

/-- 两项地域事实分别对全部有关票据行为作存在性判断，包括列举外的有关行为。 -/
@[legal_model] def crossBorder : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_009", "2004-08-28"⟩ 94 "2"
       "前款所称涉外票据，是指出票、背书、承兑、保证、付款等行为中，既有发生在中华人民共和国境内又有发生在中华人民共和国境外的票据。"
     supporting := [⟨.inEdition ⟨"cn_03_009", "2004-08-28"⟩ 94 "1"
        "涉外票据的法律适用，依照本章的规定确定。", .relatedProvision, "第五章适用范围。"⟩]
     methods := [.literal]
     conclusion := "须有境内行为和境外行为，无须每类行为都已发生。"
     scopeNote := "仅判断本章所称涉外票据，不能由当事人国籍替代行为地点。"
     externalFacts := ["同一票据的有关行为中，境内、境外是否各有至少一次。"] },
   fun inside outside => inside.and outside⟩

theorem art94_places (i o : FactStatus) :
    (crossBorder.expected i o = .established ↔ i = .established ∧ o = .established) ∧
    (crossBorder.expected i o = .negated ↔ i = .negated ∨ o = .negated) :=
  ⟨FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _⟩

/-- 一次只查一个争点和相应条款。不同争点应分别核对是否有不同规定及保留。 -/
@[legal_model] structure CaseFacts where
  inside : FactStatus
  outside : FactStatus
  treatyDiffers : FactStatus
  reserved : FactStatus

/-- 依次判断是否优先适用条约的不同规定，是否继续用第96至101条的相应规则。 -/
@[legal_model] def routes : LegalModel (CaseFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_009", "2004-08-28"⟩ 95 "1"
       "中华人民共和国缔结或者参加的国际条约同本法有不同规定的，适用国际条约的规定。但是，中华人民共和国声明保留的条款除外。"
     supporting := [⟨crossBorder.reading.source, .relatedProvision, "两条路径都先查第94条的范围。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本章范围内，相关条约有不同规定且未声明保留时优先用该规定。没有不同规定或该条款被保留时，核对本章相应连接点。"
     scopeNote := "只处理本法已明确规定的事项，不处理第二款的共同空缺、多项条约冲突和条约本身的解释。"
     externalFacts := ["境内外行为、我国缔结或参加且涵盖该事项的条约有无不同规定、我国对该条款有无保留。"] },
   fun x =>
     let scope := crossBorder.expected x.inside x.outside
     let priority := x.treatyDiffers.and x.reserved.not
     (scope.and priority, scope.and priority.not)⟩

theorem art95_treaty (x : CaseFacts) :
    ((routes.expected x).1 = .established ↔
      (x.inside = .established ∧ x.outside = .established) ∧
      x.treatyDiffers = .established ∧ x.reserved = .negated) ∧
    ((routes.expected x).1 = .negated ↔
      (x.inside = .negated ∨ x.outside = .negated) ∨
      x.treatyDiffers = .negated ∨ x.reserved = .established) := by
  simp [routes, crossBorder, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

theorem art95_statute (x : CaseFacts) :
    ((routes.expected x).2 = .established ↔
      (x.inside = .established ∧ x.outside = .established) ∧
      (x.treatyDiffers = .negated ∨ x.reserved = .established)) ∧
    ((routes.expected x).2 = .negated ↔
      (x.inside = .negated ∨ x.outside = .negated) ∨
      x.treatyDiffers = .established ∧ x.reserved = .negated) := by
  simp [routes, crossBorder, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

/-- 债务人行为能力。输入分别问本国法下是否无或限制行为能力、行为地法下是否完全行为能力。
两项输出依次为本国法和行为地法。 -/
@[legal_model] def capacity :
    LegalModel (CaseFacts → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_009", "2004-08-28"⟩ 96 "1"
       "票据债务人的民事行为能力，适用其本国法律。"
     supporting := [
       ⟨.inEdition ⟨"cn_03_009", "2004-08-28"⟩ 96 "2"
         "票据债务人的民事行为能力，依照其本国法律为无民事行为能力或者为限制民事行为能力而依照行为地法律为完全民事行为能力的，适用行为地法律。",
         .relatedProvision, "例外须同时满足两地法律下的条件。"⟩,
       ⟨routes.reading.source, .relatedProvision, "先查条约优先与保留。"⟩,
       ⟨crossBorder.reading.source, .relatedProvision, "第94条的地域条件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "例外成立时以行为地法取代本国法。例外未明时不得径用本国法。"
     scopeNote := "仅核同一债务人在同一行为时点的能力准据法，未裁断票据行为效力。"
     externalFacts := ["本国和行为地的认定、两法对该债务人能力的评价、地域和条约事实。"] },
   fun x restricted full =>
     let useStatute := (routes.expected x).2
     let exception := restricted.and full
     (useStatute.and exception.not, useStatute.and exception)⟩

theorem art96_exception (x : CaseFacts) (r f : FactStatus) :
    let s := (routes.expected x).2
    capacity.expected x r f = (s.and (r.not.or f.not), (s.and r).and f) := by
  intro s
  change (s.and (r.and f).not, s.and (r.and f)) = _
  cases h : s <;> cases r <;> cases f <;> rfl

theorem art96_pending :
    let x : CaseFacts := ⟨.established, .established, .negated, .undetermined⟩
    capacity.expected x .established .undetermined = (.undetermined, .undetermined) ∧
    capacity.expected x .negated .undetermined = (.established, .negated) ∧
    capacity.expected x .established .established = (.negated, .established) := by decide

/-- 第97至101条分配的是争议事项。背书等四类行为的法律适用合为一个争点类别。 -/
@[legal_model, legal_non_action] inductive Question where
  | draftOrNoteEntries | chequeEntries | actLaw | recoursePeriod
  | presentationPeriod | proofForm | proofPeriod | lostInstrumentProcedure
  deriving DecidableEq, Repr

@[legal_model] def questions : LegalModel (List Question) :=
  ⟨{ source := .inEdition ⟨"cn_03_009", "2004-08-28"⟩ 97 "1"
       "汇票、本票出票时的记载事项，适用出票地法律。"
     supporting := [
       ⟨.inEdition ⟨"cn_03_009", "2004-08-28"⟩ 97 "2"
         "支票出票时的记载事项，适用出票地法律，经当事人协议，也可以适用付款地法律。",
         .relatedProvision, "支票记载事项另有协议选择。"⟩,
       ⟨.inEdition ⟨"cn_03_009", "2004-08-28"⟩ 98 "1"
         "票据的背书、承兑、付款和保证行为，适用行为地法律。",
         .relatedProvision, "分别取本次具体行为发生地。"⟩,
       ⟨.inEdition ⟨"cn_03_009", "2004-08-28"⟩ 99 "1"
         "票据追索权的行使期限，适用出票地法律。",
         .relatedProvision, "追索期间独立于提示期间。"⟩,
       ⟨.inEdition ⟨"cn_03_009", "2004-08-28"⟩ 100 "1"
         "票据的提示期限、有关拒绝证明的方式、出具拒绝证明的期限，适用付款地法律。",
         .relatedProvision, "三种事项都取付款地。"⟩,
       ⟨.inEdition ⟨"cn_03_009", "2004-08-28"⟩ 101 "1"
         "票据丧失时，失票人请求保全票据权利的程序，适用付款地法律。",
         .relatedProvision, "限失票人请求保全的程序。"⟩]
     methods := [.literal]
     conclusion := "记载事项按票种区分，追索期限、提示期限、拒绝证明和失票保全程序各自定位。"
     scopeNote := "只列第97至101条具体事项，行为能力另查第96条。" },
   [.draftOrNoteEntries, .chequeEntries, .actLaw, .recoursePeriod, .presentationPeriod,
    .proofForm, .proofPeriod, .lostInstrumentProcedure]⟩

@[legal_model] def questionTerms : LegalModel.EnumerationMapping questions :=
  { entries := [("汇票、本票出票时的记载事项", [.draftOrNoteEntries]),
      ("支票出票时的记载事项", [.chequeEntries]), ("背书、承兑、付款和保证行为", [.actLaw]),
      ("追索权的行使期限", [.recoursePeriod]), ("提示期限", [.presentationPeriod]),
      ("有关拒绝证明的方式", [.proofForm]), ("出具拒绝证明的期限", [.proofPeriod]),
      ("失票人请求保全票据权利的程序", [.lostInstrumentProcedure])] }

@[legal_model] structure Links where
  issue : FactStatus
  act : FactStatus
  payment : FactStatus
  deriving DecidableEq, Repr

/-- 三个分量表示法条给出的依据。支票协议允许另取付款地法，不表示同时适用两套法律。 -/
@[legal_model] def connectingLaws : LegalModel (CaseFacts → Question → FactStatus → Links) :=
  ⟨{ source := questions.reading.source
     supporting := questions.reading.supporting ++
       [⟨routes.reading.source, .relatedProvision, "先核本事项的条约优先。"⟩,
        ⟨crossBorder.reading.source, .relatedProvision, "须为本章所称涉外票据。"⟩]
     methods := [.literal, .systematic]
     conclusion := "出票地、行为地、付款地分别核对。仅支票出票记载事项允许协议另取付款地法。"
     scopeNote := "只输出本法连接点的依据。条约另定时不推断条约会选何地，亦不解决各地重合。"
     externalFacts := ["地域事实、条约差异和保留、争议事项、是否有选用付款地法的当事人协议。"] },
   fun x q agreement =>
     let useStatute := (routes.expected x).2
     match q with
     | .draftOrNoteEntries | .recoursePeriod => ⟨useStatute, .negated, .negated⟩
     | .chequeEntries => ⟨useStatute, .negated, useStatute.and agreement⟩
     | .actLaw => ⟨.negated, useStatute, .negated⟩
     | .presentationPeriod | .proofForm | .proofPeriod | .lostInstrumentProcedure =>
       ⟨.negated, .negated, useStatute⟩⟩

theorem art97_entries (x : CaseFacts) (a : FactStatus) :
    let s := (routes.expected x).2
    connectingLaws.expected x .draftOrNoteEntries a = ⟨s, .negated, .negated⟩ ∧
    connectingLaws.expected x .chequeEntries a = ⟨s, .negated, a.and s⟩ := by
  intro s
  refine ⟨rfl, ?_⟩
  change Links.mk s .negated (s.and a) = _
  cases h : s <;> cases a <;> rfl

theorem art98_place_of_act (x : CaseFacts) (a : FactStatus) :
    connectingLaws.expected x .actLaw a = ⟨.negated, (routes.expected x).2, .negated⟩ := by rfl

theorem art99_recourse (x : CaseFacts) (a : FactStatus) :
    connectingLaws.expected x .recoursePeriod a = ⟨(routes.expected x).2, .negated, .negated⟩ := by rfl

theorem art100_presentation_and_proof (x : CaseFacts) (a : FactStatus) :
    let due : Links := ⟨.negated, .negated, (routes.expected x).2⟩
    connectingLaws.expected x .presentationPeriod a = due ∧
    connectingLaws.expected x .proofForm a = due ∧
    connectingLaws.expected x .proofPeriod a = due := by
  exact ⟨rfl, rfl, rfl⟩

theorem art101_preservation (x : CaseFacts) (a : FactStatus) :
    connectingLaws.expected x .lostInstrumentProcedure a =
      ⟨.negated, .negated, (routes.expected x).2⟩ := by rfl

theorem art95_override (q : Question) (a r f : FactStatus) :
    let x : CaseFacts := ⟨.established, .established, .established, .negated⟩
    routes.expected x = (.established, .negated) ∧
    capacity.expected x r f = (.negated, .negated) ∧
    connectingLaws.expected x q a = ⟨.negated, .negated, .negated⟩ := by
  cases q <;> exact ⟨rfl, rfl, rfl⟩

theorem art97_reservation :
    let x : CaseFacts := ⟨.established, .established, .established, .established⟩
    connectingLaws.expected x .chequeEntries .undetermined =
      ⟨.established, .negated, .undetermined⟩ ∧
    connectingLaws.expected x .chequeEntries .established =
      ⟨.established, .negated, .established⟩ ∧
    connectingLaws.expected x .recoursePeriod .established =
      ⟨.established, .negated, .negated⟩ ∧
    connectingLaws.expected x .presentationPeriod .established =
      ⟨.negated, .negated, .established⟩ := by decide

end CnLaw.Semantics.Bills.ChoiceOfLaw
