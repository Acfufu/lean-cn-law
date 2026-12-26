import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预算法》会前听取意见、预算批准与两路备案
2018-12-29 第二次修正施行。2026-12-26 核对第43、45、50条。
https://sjj.beijing.gov.cn/zwxx/zcwj/xflfg/202611/t20261103_4930559.html

同一年度、同一本级预算。层级已核实时分别检查各环节，none 输出表示该款未列此路径。
时间使用事件次序，缺值保留未定。程序欠缺不自动否定批准效力。
-/

namespace CnLaw.Semantics.Budget.ApprovalFiling
open CnLaw CnLaw.Organization

/-- higherLocal 指县级以上地方中高于县级的层级，含设区的市。 -/
@[legal_model, legal_non_action] inductive Tier where
  | central | higherLocal | county | autonomousCounty | undividedCity | urbanDistrict
  | township | ethnicTownship | town
  deriving DecidableEq

@[legal_model] def centralBudget : LegalModel (List Tier) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_019", "2018-12-29"⟩ (.ordinary 43) "1"
    "中央预算由全国人民代表大会审查和批准。")
    "中央预算由全国人大审查和批准。" "限原预算。" [.central]

@[legal_model] def centralMap : LegalModel.EnumerationMapping centralBudget :=
  centralBudget.mapSingleExplicit "中央预算由全国人民代表大会审查和批准" [.central]

@[norm_projection] def centralProjection : LegalModel.EnumerationProjection centralBudget :=
  centralMap.statement .authority "全国人民代表大会"
    (decode := centralMap.decodeExact "审查和批准中央预算" "中央预算由全国人民代表大会审查和批准")
    (wrongActors := ["全国人民代表大会常务委员会"])

@[legal_model] def localBudget : LegalModel (List Tier) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_019", "2018-12-29"⟩ (.ordinary 43) "2"
    "地方各级预算由本级人民代表大会审查和批准。")
    "地方各级原预算均由本级人大审查和批准。" "按第45条和第50条需要区分地方层级。"
    [.higherLocal, .county, .autonomousCounty, .undividedCity, .urbanDistrict,
     .township, .ethnicTownship, .town]

@[legal_model] def localMap : LegalModel.EnumerationMapping localBudget :=
  localBudget.mapSingleExplicit "地方各级预算由本级人民代表大会审查和批准"
    [.higherLocal, .county, .autonomousCounty, .undividedCity, .urbanDistrict,
     .township, .ethnicTownship, .town]

@[norm_projection] def localProjection : LegalModel.EnumerationProjection localBudget :=
  localMap.statement .authority "本级人民代表大会"
    (decode := localMap.decodeExact "审查和批准地方各级预算" "地方各级预算由本级人民代表大会审查和批准")
    (wrongActors := ["本级人民代表大会常务委员会"])

@[legal_model] def consulted : LegalModel (List Tier) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_019", "2018-12-29"⟩ (.ordinary 45) "1"
    "县、自治县、不设区的市、市辖区、乡、民族乡、镇的人民代表大会举行会议审查预算草案前，应当采用多种形式，组织本级人民代表大会代表，听取选民和社会各界的意见。")
    "七类人大应在开会审查前组织本级代表听取意见。" "未列入不推断其他法源没有要求。"
    [.county, .autonomousCounty, .undividedCity, .urbanDistrict, .township, .ethnicTownship, .town]

@[legal_model] def consultedMap : LegalModel.EnumerationMapping consulted :=
  consulted.mapSingleExplicit
    "县、自治县、不设区的市、市辖区、乡、民族乡、镇的人民代表大会举行会议审查预算草案前，应当采用多种形式，组织本级人民代表大会代表，听取选民和社会各界的意见"
    [.county, .autonomousCounty, .undividedCity, .urbanDistrict, .township, .ethnicTownship, .town]

@[norm_projection] def consultedProjection : LegalModel.EnumerationProjection consulted :=
  consultedMap.subject .procedure "采用多种形式，组织本级人民代表大会代表，听取选民和社会各界的意见"
    (decode := consultedMap.decodeWrapped ""
      "举行会议审查预算草案前，应当采用多种形式，组织本级人民代表大会代表，听取选民和社会各界的意见")
    (variants := [(fun _ => "设区的市的人民代表大会", none)])
    (prerequisites := ["举行会议审查预算草案前"])
    (wrongStatements := ["采用多种形式，组织本级人民代表大会代表，听取选民的意见"])

-- 每个引句只选中一条 duty 记录。同款另一句由独立投影核对。
@[legal_model] def direct : LegalModel (List Tier) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_019", "2018-12-29"⟩ (.ordinary 50) "1"
    "乡、民族乡、镇政府应当及时将经本级人民代表大会批准的本级预算报上一级政府备案。")
    "乡级政府及时向上一级政府报备本级已批准预算。" "第一款第一句。"
    [.township, .ethnicTownship, .town]

@[legal_model] def directMap : LegalModel.EnumerationMapping direct :=
  direct.mapSingleExplicit "乡、民族乡、镇政府应当及时将经本级人民代表大会批准的本级预算报上一级政府备案"
    [.township, .ethnicTownship, .town]

@[norm_projection] def directProjection : LegalModel.EnumerationProjection direct :=
  directMap.statement .duty "乡、民族乡、镇政府"
    (decode := directMap.decodeWrapped "乡、民族乡、镇政府应当")
    (prerequisites := ["经本级人民代表大会批准"])
    (proceduralTiming := some "及时")

@[legal_model] def combined : LegalModel (List Tier) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_019", "2018-12-29"⟩ (.ordinary 50) "1"
    "县级以上地方各级政府应当及时将经本级人民代表大会批准的本级预算及下一级政府报送备案的预算汇总，报上一级政府备案。")
    "县级以上地方政府向上报备须汇总两类材料。" "第一款第二句。"
    [.higherLocal, .county, .autonomousCounty, .undividedCity, .urbanDistrict]

@[legal_model] def combinedMap : LegalModel.EnumerationMapping combined :=
  combined.mapSingleExplicit
    "县级以上地方各级政府应当及时将经本级人民代表大会批准的本级预算及下一级政府报送备案的预算汇总，报上一级政府备案"
    [.higherLocal, .county, .autonomousCounty, .undividedCity, .urbanDistrict]

@[norm_projection] def combinedProjection : LegalModel.EnumerationProjection combined :=
  combinedMap.statement .duty "县级以上地方各级政府"
    (decode := combinedMap.decodeWrapped "县级以上地方各级政府应当")
    (prerequisites := ["经本级人民代表大会批准"])
    (proceduralTiming := some "及时")

@[legal_model] def localRecord : LegalModel (List Tier) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_019", "2018-12-29"⟩ (.ordinary 50) "2"
    "县级以上地方各级政府将下一级政府依照前款规定报送备案的预算汇总后，报本级人民代表大会常务委员会备案。")
    "县级以上地方政府汇总下级报备预算后报本级人大常委会。" "第二款第一句。"
    [.higherLocal, .county, .autonomousCounty, .undividedCity, .urbanDistrict]

@[legal_model] def localRecordMap : LegalModel.EnumerationMapping localRecord :=
  localRecord.mapSingleExplicit
    "县级以上地方各级政府将下一级政府依照前款规定报送备案的预算汇总后，报本级人民代表大会常务委员会备案"
    [.higherLocal, .county, .autonomousCounty, .undividedCity, .urbanDistrict]

@[norm_projection] def localRecordProjection : LegalModel.EnumerationProjection localRecord :=
  localRecordMap.statement .duty "县级以上地方各级政府"
    (decode := localRecordMap.decodeWrapped "县级以上地方各级政府")
    (prerequisites := ["下一级政府依照前款规定报送备案的预算汇总后"])
    (wrongActors := ["国务院"])

@[legal_model] def stateRecord : LegalModel (List Tier) :=
  LegalModel.literal (LawSource.SourceText.inEdition ⟨"cn_05_019", "2018-12-29"⟩ (.ordinary 50) "2"
    "国务院将省、自治区、直辖市政府依照前款规定报送备案的预算汇总后，报全国人民代表大会常务委员会备案。")
    "国务院汇总省级报备预算后报全国人大常委会。" "第二款第二句。" [.central]

@[legal_model] def stateRecordMap : LegalModel.EnumerationMapping stateRecord :=
  stateRecord.mapSingleExplicit
    "国务院将省、自治区、直辖市政府依照前款规定报送备案的预算汇总后，报全国人民代表大会常务委员会备案"
    [.central]

@[norm_projection] def stateRecordProjection : LegalModel.EnumerationProjection stateRecord :=
  stateRecordMap.statement .duty "国务院"
    (decode := stateRecordMap.decodeWrapped "国务院")
    (prerequisites := ["省、自治区、直辖市政府依照前款规定报送备案的预算汇总后"])
    (wrongActors := ["县级以上地方各级政府"])

@[legal_model] structure CongressEvidence where
  national : FactStatus
  sameLocal : FactStatus

/-- 对审查、批准各查一次。批准事实另供第50条核对材料。 -/
@[legal_model] def competent : LegalModel (Tier → CongressEvidence → FactStatus) :=
  LegalModel.literal centralBudget.reading.source
    "中央查全国人大，地方查本级人大。" "每次输入一项行为，常委会记录不能替代大会记录。"
    (fun t e => if t ∈ centralBudget.expected then e.national else e.sameLocal)
    (methods := [.literal, .systematic])
    (supporting := [⟨localBudget.reading.source, .relatedProvision, "地方预算的对应机关。"⟩])
    (externalFacts := ["预算归属，全国人大与地方本级人大对同一预算的该项行为。"])

@[legal_model] def reviewedAndApproved :
    LegalModel (Tier → CongressEvidence → CongressEvidence → FactStatus) :=
  LegalModel.literal localBudget.reading.source
    "须由对应人大既审查又批准。" "单查第43条两项行为，不推断决议效力。"
    (fun t review approval => (competent.expected t review).and (competent.expected t approval))
    (methods := [.literal, .systematic])
    (supporting := [⟨centralBudget.reading.source, .relatedProvision, "中央预算的对应机关。"⟩])
    (externalFacts := ["预算归属，两机关各自的审查事实、批准事实。"])

theorem congress_by_tier (t : Tier) (r a : CongressEvidence) :
    reviewedAndApproved.expected t r a = .established ↔
      (t = .central ∧ r.national = .established ∧ a.national = .established) ∨
      (t ∈ localBudget.expected ∧ r.sameLocal = .established ∧ a.sameLocal = .established) := by
  cases t <;> simp [LegalModel.literal, reviewedAndApproved, competent, centralBudget, localBudget,
    FactStatus.and_eq_established_iff]

theorem review_or_approval_missing (t : Tier) (r a : CongressEvidence) :
    reviewedAndApproved.expected t r a = .negated ↔
      (t = .central ∧ (r.national = .negated ∨ a.national = .negated)) ∨
      (t ∈ localBudget.expected ∧ (r.sameLocal = .negated ∨ a.sameLocal = .negated)) := by
  cases t <;> simp [LegalModel.literal, reviewedAndApproved, competent, centralBudget, localBudget,
    FactStatus.and_eq_negated_iff]

theorem approval_alone (t : Tier) (a : CongressEvidence) :
    reviewedAndApproved.expected t ⟨.negated, .negated⟩ a = .negated := by
  cases t <;> rfl

@[legal_auxiliary "两次事件序号可缺失，同号表示同时"]
private def earlier : Option Nat → Option Nat → FactStatus
  | some a, some b => FactStatus.ofBool (decide (a < b))
  | _, _ => .undetermined

@[legal_model] structure Consultation where
  distinctForms : Option Nat
  ownDeputiesOrganized : FactStatus
  voters : FactStatus
  publicSectors : FactStatus
  finished : Option Nat
  meeting : Option Nat

@[legal_model] def hearing : LegalModel (Tier → Consultation → Option FactStatus) :=
  LegalModel.literal consulted.reading.source
    "列明层级应在开会前用多种形式组织本级代表听取选民和社会各界意见。"
    "核对一组拟证明履行的活动。可另核更早已独立满足条件的一组活动。"
    (fun t c =>
      if t ∈ consulted.expected then
        let variety := match c.distinctForms with
          | some n => FactStatus.ofBool (decide (2 ≤ n))
          | none => FactStatus.undetermined
        some (FactStatus.all [variety, c.ownDeputiesOrganized, c.voters, c.publicSectors,
          earlier c.finished c.meeting])
      else none)
    (assumptions := ["多种按至少两种不同形式处理，具体形式是否相异由外部核实。"])
    (externalFacts := ["人大层级、去重形式数、组织本级代表、听取选民与社会各界意见、完成与开会次序。"])

theorem consultation_iff (t : Tier) (n finish meet : Nat) (d v p : FactStatus) :
    hearing.expected t ⟨some n, d, v, p, some finish, some meet⟩ = some .established ↔
      t ∈ consulted.expected ∧ 2 ≤ n ∧ d = .established ∧ v = .established ∧
      p = .established ∧ finish < meet := by
  simp only [hearing, LegalModel.literal]
  split <;> simp_all [earlier, FactStatus.all, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

theorem consultation_evidence (t : Tier) (c : Consultation) :
    hearing.expected t c = some .established ↔
      ∃ n a b, c.distinctForms = some n ∧ c.finished = some a ∧ c.meeting = some b ∧
        t ∈ consulted.expected ∧ 2 ≤ n ∧ c.ownDeputiesOrganized = .established ∧
        c.voters = .established ∧ c.publicSectors = .established ∧ a < b := by
  rcases c with ⟨n, d, v, p, a, b⟩
  cases n <;> cases a <;> cases b
  case some.some.some n a b => simpa using consultation_iff t n a b d v p
  all_goals
    simp only [hearing, LegalModel.literal]
    split <;> simp [earlier, FactStatus.all, FactStatus.and_eq_established_iff]

theorem consultation_failed (t : Tier) (c : Consultation) :
    hearing.expected t c = some .negated ↔
      t ∈ consulted.expected ∧
        ((∃ n, c.distinctForms = some n ∧ n < 2) ∨ c.ownDeputiesOrganized = .negated ∨
          c.voters = .negated ∨ c.publicSectors = .negated ∨
          ∃ a b, c.finished = some a ∧ c.meeting = some b ∧ b ≤ a) := by
  rcases c with ⟨n, d, v, p, a, b⟩
  simp only [hearing, LegalModel.literal]
  split
  · cases n <;> cases a <;> cases b <;>
      simp_all [earlier, FactStatus.all, FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]
  · simp_all

theorem county_meeting_boundary (k : Nat) :
    hearing.expected .county ⟨some 2, .established, .established, .established,
      some k, some (k+1)⟩ = some .established ∧
    hearing.expected .county ⟨some 2, .established, .established, .established,
      some k, some k⟩ = some .negated ∧
    hearing.expected .county ⟨some 2, .established, .established, .established,
      none, some k⟩ = some .undetermined := by
  simp [LegalModel.literal, hearing, consulted, earlier, FactStatus.all, FactStatus.and, FactStatus.ofBool]

/-- 完成时间缺失时，已查明漏听一类仍可排除满足；其余情形留待核实。 -/
theorem missing_time (v p : FactStatus) (k : Nat) :
    hearing.expected .town ⟨some 2, .established, v, p, none, some k⟩ =
      some (if v = .negated ∨ p = .negated then .negated else .undetermined) := by
  cases v <;> cases p <;> rfl

theorem hearing_scope (t : Tier) (c : Consultation) :
    hearing.expected t c = none ↔ t = .central ∨ t = .higherLocal := by
  cases t <;> simp [hearing, LegalModel.literal, consulted]

example :
    hearing.expected .undividedCity ⟨some 1, .established, .established, .established,
      some 1, some 2⟩ = some .negated ∧
    hearing.expected .urbanDistrict ⟨some 2, .established, .established, .negated,
      none, some 2⟩ = some .negated ∧
    hearing.expected .ethnicTownship ⟨some 2, .established, .established, .undetermined,
      some 1, some 2⟩ = some .undetermined := by decide

@[legal_model] structure UpwardFile where
  approval : CongressEvidence
  ownIncluded : FactStatus
  combinedWithLower : FactStatus
  toNextGovernment : FactStatus
  timely : FactStatus

@[legal_model] def upward : LegalModel (Tier → UpwardFile → Option FactStatus) :=
  LegalModel.literal combined.reading.source
    "地方及时向上一级政府报送本级已批准预算，县级以上地方还须汇总下一级报备预算。"
    "查报备件是否合要求，不把未获批准当作逾期。及时由外部核定。"
    (fun t f =>
      let own := FactStatus.all [competent.expected t f.approval, f.ownIncluded,
        f.toNextGovernment, f.timely]
      if t ∈ direct.expected then some own
      else if t ∈ combined.expected then some (own.and f.combinedWithLower)
      else none)
    (methods := [.literal, .systematic])
    (supporting := [⟨direct.reading.source, .relatedProvision, "乡级直报。"⟩,
      ⟨localBudget.reading.source, .relatedProvision, "本级人大批准。"⟩])
    (externalFacts := ["层级、批准事实、本级件纳入、与下级报备预算汇总、报上一级政府、及时性。"])

theorem upward_iff (t : Tier) (f : UpwardFile) :
    upward.expected t f = some .established ↔
      (t ∈ direct.expected ∨ (t ∈ combined.expected ∧ f.combinedWithLower = .established)) ∧
      f.approval.sameLocal = .established ∧ f.ownIncluded = .established ∧
      f.toNextGovernment = .established ∧ f.timely = .established := by
  cases t <;> simp [LegalModel.literal, upward, competent, direct, combined, centralBudget, FactStatus.all,
    FactStatus.and_eq_established_iff, and_comm, and_left_comm]

theorem upward_failed (t : Tier) (f : UpwardFile) :
    upward.expected t f = some .negated ↔
      t ≠ .central ∧ (f.approval.sameLocal = .negated ∨ f.ownIncluded = .negated ∨
        f.toNextGovernment = .negated ∨ f.timely = .negated ∨
        (t ∈ combined.expected ∧ f.combinedWithLower = .negated)) := by
  cases t <;> simp [LegalModel.literal, upward, competent, direct, combined, centralBudget, FactStatus.all,
    FactStatus.and_eq_negated_iff, or_assoc]

theorem township_vs_county (lower : FactStatus) :
    let f : UpwardFile := ⟨⟨.undetermined, .established⟩, .established, lower,
      .established, .established⟩
    upward.expected .township f = some .established ∧
    upward.expected .county f = some lower := by
  cases lower <;> decide

@[legal_model] structure CommitteeFile where
  lowerFiledBudgetsAggregated : FactStatus
  provincialFiledBudgetsAggregated : FactStatus
  toLocalStanding : FactStatus
  toNationalStanding : FactStatus
  aggregation : Option Nat
  submission : Option Nat

@[legal_model] def committee : LegalModel (Tier → CommitteeFile → Option FactStatus) :=
  LegalModel.literal localRecord.reading.source
    "先汇总相应报备预算，再报对应人大常委会备案。"
    "按本次汇总件核对，汇总事实须覆盖依前款报送的相应预算，不另加本级件或及时要件。"
    (fun t f =>
      let order := earlier f.aggregation f.submission
      if t ∈ localRecord.expected then
        some (FactStatus.all [f.lowerFiledBudgetsAggregated, f.toLocalStanding, order])
      else if t ∈ stateRecord.expected then
        some (FactStatus.all [f.provincialFiledBudgetsAggregated, f.toNationalStanding, order])
      else none)
    (methods := [.literal, .systematic])
    (supporting := [⟨stateRecord.reading.source, .relatedProvision, "国务院报全国人大常委会。"⟩,
      ⟨direct.reading.source, .relatedProvision, "前款乡级来件。"⟩,
      ⟨combined.reading.source, .relatedProvision, "前款县级以上地方来件。"⟩])
    (externalFacts := ["层级、下一级及省级来件汇总、报本级及全国人大常委会事实、汇总完成与报送次序。"])

theorem committee_iff (t : Tier) (l p s n : FactStatus) (a b : Nat) :
    committee.expected t ⟨l, p, s, n, some a, some b⟩ = some .established ↔
      ((t ∈ combined.expected ∧ l = .established ∧ s = .established) ∨
       (t = .central ∧ p = .established ∧ n = .established)) ∧ a < b := by
  cases t <;> simp [LegalModel.literal, committee, localRecord, stateRecord, combined, earlier, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.ofBool_eq_established_iff, and_assoc]

theorem committee_evidence (t : Tier) (f : CommitteeFile) :
    committee.expected t f = some .established ↔
      ∃ a b, f.aggregation = some a ∧ f.submission = some b ∧
        ((t ∈ combined.expected ∧ f.lowerFiledBudgetsAggregated = .established ∧
           f.toLocalStanding = .established) ∨
         (t = .central ∧ f.provincialFiledBudgetsAggregated = .established ∧
           f.toNationalStanding = .established)) ∧ a < b := by
  rcases f with ⟨l, p, s, n, a, b⟩
  cases a <;> cases b
  case some.some a b => simpa using committee_iff t l p s n a b
  all_goals cases t <;> simp [committee, LegalModel.literal, localRecord, stateRecord, earlier,
        FactStatus.all, FactStatus.and_eq_established_iff]

theorem committee_failed (t : Tier) (f : CommitteeFile) :
    committee.expected t f = some .negated ↔
      let late := ∃ a b, f.aggregation = some a ∧ f.submission = some b ∧ b ≤ a
      (t ∈ combined.expected ∧ (f.lowerFiledBudgetsAggregated = .negated ∨
        f.toLocalStanding = .negated ∨ late)) ∨
      (t = .central ∧ (f.provincialFiledBudgetsAggregated = .negated ∨
        f.toNationalStanding = .negated ∨ late)) := by
  have order : earlier f.aggregation f.submission = .negated ↔
      ∃ a b, f.aggregation = some a ∧ f.submission = some b ∧ b ≤ a := by
    cases f.aggregation <;> cases f.submission <;> simp [earlier, FactStatus.ofBool_eq_negated_iff]
  cases t <;> simp [LegalModel.literal, committee, localRecord, stateRecord, combined, FactStatus.all,
    FactStatus.and_eq_negated_iff, order]

theorem filing_routes (t : Tier) (u : UpwardFile) (c : CommitteeFile) :
    (upward.expected t u = none ↔ t = .central) ∧
    (committee.expected t c = none ↔ t ∈ direct.expected) ∧
    ((upward.expected t u).isSome && (committee.expected t c).isSome) =
      decide (t ∈ combined.expected) := by
  cases t <;> simp [LegalModel.literal, upward, committee, direct, combined, localRecord, stateRecord]

theorem county_independence (timely standing : FactStatus) :
    upward.expected .county ⟨⟨.undetermined, .established⟩, .established, .established,
      .established, timely⟩ = some timely ∧
    committee.expected .county ⟨.established, .undetermined, standing, .undetermined,
      some 3, some 4⟩ = some standing := by
  cases timely <;> cases standing <;> decide

/-- 县级会前程序有缺口与后续已核实批准、向上报备可以并存。 -/
theorem separate_stages (k : Nat) (v : FactStatus) :
    hearing.expected .county ⟨some 1, .established, v, .established, some k, some (k+1)⟩ =
      some .negated ∧
    reviewedAndApproved.expected .county ⟨.undetermined, .established⟩
      ⟨.undetermined, .established⟩ = .established ∧
    upward.expected .county ⟨⟨.undetermined, .established⟩, .established, .established,
      .established, .established⟩ = some .established := by
  exact ⟨rfl, rfl, rfl⟩

theorem missing_approval (a : FactStatus) :
    upward.expected .town ⟨⟨.established, a⟩, .established, .undetermined,
      .established, .established⟩ = some a := by
  cases a <;> decide

example :
    committee.expected .central ⟨.established, .established, .established, .negated,
      some 3, some 4⟩ = some .negated ∧
    committee.expected .central ⟨.negated, .established, .negated, .established,
      some 3, some 3⟩ = some .negated ∧
    committee.expected .central ⟨.undetermined, .established, .undetermined, .established,
      none, some 4⟩ = some .undetermined ∧
    committee.expected .central ⟨.undetermined, .established, .undetermined, .established,
      some 3, some 4⟩ = some .established := by decide

end CnLaw.Semantics.Budget.ApprovalFiling
