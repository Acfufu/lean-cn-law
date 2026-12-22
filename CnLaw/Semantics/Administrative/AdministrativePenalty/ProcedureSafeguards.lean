import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政处罚法》调查、处罚效力与公开纠错
2021年修订，自2021-07-15施行。第38、40、42、43、46、48条选段。
https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html

每次核对同案同一行政处罚。分开判断无效事由、不得处罚、调查要求、
单件证据限制和公开后的义务。未核定用 undetermined，否定仅及所问条件。
-/

namespace CnLaw.Semantics.AdministrativePenalty.ProcedureSafeguards
open CnLaw CnLaw.Organization

/-- 两项主体或依据缺陷与程序无效事由并列。重大、明显针对同一程序违法。 -/
@[legal_model] def invalidity :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 38 "1"
        "行政处罚没有依据或者实施主体不具有行政主体资格的，行政处罚无效。"
     supporting := [⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 38 "2"
        "违反法定程序构成重大且明显违法的，行政处罚无效。", .relatedProvision, "程序违法另有门槛。"⟩]
     methods := [.literal]
     conclusion := "无依据、实施主体资格欠缺各自足够。程序违法须同时重大且明显。"
     scopeNote := "只查本条无效事由。人员资格与实施主体资格分开。"
     externalFacts := ["处罚依据、实施主体资格、法定程序违反及其重大性与明显性。"] },
   fun basis capacity breach serious manifest =>
     (basis.not.or capacity.not).or (breach.and (serious.and manifest))⟩

theorem penalty_invalidity_grounds (b c v s m : FactStatus) :
    (invalidity.expected b c v s m = .established ↔
      b = .negated ∨ c = .negated ∨ v = .established ∧ s = .established ∧ m = .established) ∧
    (invalidity.expected b c v s m = .negated ↔ b = .established ∧ c = .established ∧
      (v = .negated ∨ s = .negated ∨ m = .negated)) := by
  cases b <;> cases c <;> cases v <;> cases s <;> cases m <;> decide

/-- 分别按单项障碍、两项并存计算。输入是缺陷是否成立，未知不等于已查明不清。 -/
@[legal_model] def proofBar : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 40 "1"
        "违法事实不清、证据不足的，不得给予行政处罚。"
     methods := [.literal, .systematic]
     conclusion := "并列语可逐项检查事实与证据障碍，另对照把两者合读为累计条件的结果。"
     scopeNote := "仅比较禁止条件。两项评估独立输入，不预断个案中两项能否分离。"
     externalFacts := ["违法事实不清、全案证据不足。"] },
   fun unclear insufficient => (unclear.or insufficient, unclear.and insufficient)⟩

@[legal_model] def barReadings :
    LegalModel (Interpretation.Candidate (FactStatus × FactStatus) ×
      Interpretation.Candidate (FactStatus × FactStatus)) :=
  ⟨proofBar.reading,
   let separate : Interpretation.Candidate (FactStatus × FactStatus) :=
     { id := "either", provisionId := "cn_04_026/40/1"
       methods := [.systematic]
       basis := { kind := .statutoryText, sourceTitle := "《中华人民共和国行政处罚法》第四十条"
                  scopeNote := "事实查明要求与证据要求分别检查，另比较顿号连接的累计读法。" }
       status := .unverified
       applies := fun x => x.1 ≠ .undetermined ∧ x.2 ≠ .undetermined
       holds := fun x => (proofBar.expected x.1 x.2).1 = .established }
   (separate, { separate with id := "both", methods := [.literal]
                              holds := fun x => (proofBar.expected x.1 x.2).2 = .established })⟩

theorem penalty_bar_readings_diverge (x y : FactStatus) :
    (barReadings.expected.1.applies (x,y) ∧ barReadings.expected.2.applies (x,y) ∧
      barReadings.expected.1.holds (x,y) ∧ ¬ barReadings.expected.2.holds (x,y)) ↔
      (x = .established ∧ y = .negated) ∨ (x = .negated ∧ y = .established) := by
  change (_ ≠ FactStatus.undetermined ∧ _ ≠ FactStatus.undetermined) ∧
    (_ ≠ FactStatus.undetermined ∧ _ ≠ FactStatus.undetermined) ∧
    (proofBar.expected x y).1 = .established ∧ (proofBar.expected x y).2 ≠ .established ↔ _
  cases x <;> cases y <;> decide

theorem penalty_bar_outcomes (x y : FactStatus) :
    proofBar.expected x y =
      (if x = .established ∨ y = .established then .established
       else if x = .negated ∧ y = .negated then .negated else .undetermined,
       if x = .negated ∨ y = .negated then .negated
       else if x = .established ∧ y = .established then .established else .undetermined) := by
  cases x <;> cases y <;> decide

/-- 分别返回人员资格合规和一般人数规则的违反。另有法律规定时不判断特别规则。 -/
@[legal_model] def staffing :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 42 "1"
        "行政处罚应当由具有行政执法资格的执法人员实施。执法人员不得少于两人，法律另有规定的除外。"
     methods := [.literal]
     conclusion := "例外只修饰人数。一般人数违规须不足两人且法律没有另行规定。"
     scopeNote := "执法人员按实际参加者去重计数。零人无法满足由有资格者实施的要求。"
     externalFacts := ["参加者是否全部具有行政执法资格、人数、是否有适用的法律另定人数。"] },
   fun qualified count special =>
     match count with
     | none => (if qualified = .negated then .negated else .undetermined,
                special.not.and .undetermined)
     | some n => ((FactStatus.ofBool (decide (0 < n))).and qualified,
                  special.not.and (FactStatus.ofBool (decide (n < 2))))⟩

theorem penalty_staffing_count (q e : FactStatus) (n : Nat) :
    staffing.expected q (some n) e =
      (if n = 0 then .negated else q, if 2 ≤ n then .negated else e.not) := by
  cases n with
  | zero => cases e <;> rfl
  | succ n => cases n <;> cases q <;> cases e <;> rfl

theorem penalty_staffing_threshold (q e : FactStatus) :
    staffing.expected q (some 1) e = (q, e.not) ∧
    staffing.expected q (some 2) e = (q, .negated) ∧
    staffing.expected q (some 3) e = (q, .negated) := by
  simp [penalty_staffing_count]

theorem penalty_staffing_missing (q e : FactStatus) :
    staffing.expected q none e =
      (if q = .negated then .negated else .undetermined,
       if e = .established then .negated else .undetermined) := by
  cases q <;> cases e <;> decide

/-- 一人执法且法律无例外。即使确定违反程序，也须另核其重大性和明显性。 -/
theorem penalty_understaffed_effect (s m : FactStatus) :
    staffing.expected .established (some 1) .negated = (.established,.established) ∧
    invalidity.expected .established .established .established s m =
      (if s = .negated ∨ m = .negated then .negated
       else if s = .established ∧ m = .established then .established else .undetermined) := by
  cases s <;> cases m <;> decide

/-- 同一种关系判断分别接收客观事实和当事人的认识。 -/
@[legal_model] structure Ties where
  direct : FactStatus -- 直接利害关系
  other : FactStatus -- 其他关系
  risk : FactStatus -- 该其他关系可能影响公正执法

@[legal_model] def recusal : LegalModel (Ties → Ties → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 43 "1"
        "执法人员与案件有直接利害关系或者有其他关系可能影响公正执法的，应当回避。"
     supporting := [⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 43 "2"
        "当事人认为执法人员与案件有直接利害关系或者有其他关系可能影响公正执法的，有权申请回避。",
        .relatedProvision, "申请权依当事人的认识判断。"⟩]
     methods := [.literal]
     conclusion := "直接利害关系单独足够。其他关系还要有影响公正的可能。分别输出回避义务和申请权。"
     scopeNote := "同案同一执法人员，不推定实际提出申请。"
     externalFacts := ["客观关系及风险、当事人对二者的认识。"] },
   fun actual perceived =>
     let test := fun t : Ties => t.direct.or (t.other.and t.risk)
     (test actual, test perceived)⟩

theorem penalty_recusal_tests (a p : Ties) :
    (recusal.expected p a).2 = (recusal.expected a p).1 ∧
    ((recusal.expected a p).1 = .established ↔ a.direct = .established ∨
      a.other = .established ∧ a.risk = .established) ∧
    ((recusal.expected a p).1 = .negated ↔ a.direct = .negated ∧
      (a.other = .negated ∨ a.risk = .negated)) := by
  obtain ⟨d,o,r⟩ := a
  refine ⟨rfl, ?_⟩
  simp only [recusal]
  cases d <;> cases o <;> cases r <;> decide

theorem penalty_recusal_belief (o r : FactStatus) :
    recusal.expected ⟨.negated,.negated,r⟩ ⟨.established,o,r⟩ =
      (.negated,.established) := by
  cases r <;> rfl

/-- 申请已提出。检查行政机关审查、负责人决定的合规性，并判断是否仍处于不停止调查阶段。 -/
@[legal_model] def recusalProcess :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 43 "3"
        "当事人提出回避申请的，行政机关应当依法审查，由行政机关负责人决定。决定作出之前，不停止调查。"
     methods := [.literal]
     conclusion := "申请即须审查并由负责人决定。决定前不停止调查，决定后不从本句推出停止。"
     scopeNote := "仅已申请场合。第二项按决定是否作出判断，不评价决定效力或调查实际进度。"
     externalFacts := ["行政机关已依法审查、决定已作出、作决定者为该机关负责人（未决定时不取此项）。"] },
   fun reviewed decided head => (reviewed.and (decided.and head), decided.not)⟩

theorem penalty_recusal_process (r d h : FactStatus) :
    recusalProcess.expected r d h =
      (if r = .negated ∨ d = .negated ∨ h = .negated then .negated
       else if r = .established ∧ d = .established ∧ h = .established then .established
       else .undetermined, d.not) := by
  cases r <;> cases d <;> cases h <;> decide

theorem penalty_investigation_pending (r h : FactStatus) :
    recusalProcess.expected r .negated h = (.negated,.established) := by
  cases r <;> rfl

/-- 单件证据通过两项必要条件的检查。 -/
@[legal_model] def evidenceCheck : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 46 "2"
        "证据必须经查证属实，方可作为认定案件事实的根据。"
     supporting := [⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 46 "3"
        "以非法手段取得的证据，不得作为认定案件事实的根据。", .relatedProvision, "非法取得独立排除。"⟩]
     methods := [.literal]
     conclusion := "须经查证属实且排除非法取得，才通过这两项检查。"
     scopeNote := "不判断其他证据要求、证明力和全案证据是否充分。"
     externalFacts := ["已查证属实、以非法手段取得。"] },
   fun verified illegal => verified.and illegal.not⟩

theorem penalty_record_conditions (v i : FactStatus) :
    (evidenceCheck.expected v i = .established ↔ v = .established ∧ i = .negated) ∧
    (evidenceCheck.expected v i = .negated ↔ v = .negated ∨ i = .established) := by
  cases v <;> cases i <;> decide

example : evidenceCheck.expected .established .negated = .established ∧
    proofBar.expected .established .established = (.established,.established) := by decide

/-- 依法发生的决定变动或确认结果，允许同一决定有多项后续结果。 -/
@[legal_model, legal_non_action] inductive Outcome where
  | changed -- 变更
  | revoked -- 撤销
  | unlawful -- 确认违法
  | invalid -- 确认无效
  deriving DecidableEq

@[legal_model] def outcomes : LegalModel (List Outcome) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 48 "2"
        "变更、撤销、确认违法或者确认无效"
     methods := [.literal]
     conclusion := "四项分别核实，任一即可满足变动条件。"
     scopeNote := "仅限依法发生的结果。" },
   [.changed, .revoked, .unlawful, .invalid]⟩

@[legal_model] def outcomeWords : LegalModel.EnumerationMapping outcomes :=
  { entries := [("变更", [.changed]), ("撤销", [.revoked]),
                ("确认违法", [.unlawful]), ("确认无效", [.invalid])] }

/-- 决定应否公开与已经公开后是否须撤回信息并公开说明理由。 -/
@[legal_model] def disclosure :
    LegalModel (FactStatus → FactStatus → (Outcome → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 48 "1"
        "具有一定社会影响的行政处罚决定应当依法公开。"
     supporting := [⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 48 "2"
        "公开的行政处罚决定被依法变更、撤销、确认违法或者确认无效的，行政机关应当在三日内撤回行政处罚决定信息并公开说明理由。",
        .relatedProvision, "已公开后按实际发生的结果判断。"⟩]
     methods := [.literal]
     conclusion := "社会影响触发公开义务。另以实际公开与任一法定结果触发两项纠错义务。"
     scopeNote := "不把无效事由等同于已有确认无效的结果。"
     externalFacts := ["一定社会影响、实际公开、同一决定公开后的各项法定结果。"] },
   fun impact published status =>
     (impact, published.and (outcomes.expected.foldr (fun k acc => (status k).or acc) .negated))⟩

theorem penalty_disclosure_triggers (i p : FactStatus) (f : Outcome → FactStatus) :
    (disclosure.expected i p f).1 = i ∧
    ((disclosure.expected i p f).2 = .established ↔
      p = .established ∧ ∃ k, f k = .established) ∧
    ((disclosure.expected i p f).2 = .negated ↔
      p = .negated ∨ ∀ k, f k = .negated) := by
  have either (a b : FactStatus) :
      a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  have failure (a b : FactStatus) :
      a.and b = .negated ↔ a = .negated ∨ b = .negated := by
    cases a <;> cases b <;> decide
  simp only [disclosure, outcomes, List.foldr, FactStatus.and_eq_established_iff, either,
    failure, FactStatus.or_eq_negated_iff]
  constructor
  · trivial
  constructor
  · apply and_congr_right
    intro _
    constructor
    · rintro (h|h|h|h|h)
      · exact ⟨.changed,h⟩
      · exact ⟨.revoked,h⟩
      · exact ⟨.unlawful,h⟩
      · exact ⟨.invalid,h⟩
      · contradiction
    · rintro ⟨k,h⟩
      cases k <;> simp [h]
  · apply or_congr_right
    constructor
    · rintro ⟨a,b,c,d,_⟩ k
      cases k <;> assumption
    · exact fun h => ⟨h _,h _,h _,h _,trivial⟩

/-- 两项义务已触发。分别输入至实际完成时依法计入的工作日数。 -/
@[legal_model] def correctionTime :
    LegalModel (Option Nat → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 48 "2"
        "行政机关应当在三日内撤回行政处罚决定信息并公开说明理由。"
     methods := [.literal]
     conclusion := "三日内含第三日，撤回信息与公开说明理由分别查是否按期完成。"
     scopeNote := "每次只对一次法定结果计期。没有完成日数时不据此判断迟延。"
     externalFacts := ["分别核定自该结果起至撤回、公开说明时依法计入的工作日数。"] },
   fun withdrawal reasons =>
     let timely := fun d : Option Nat => match d with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (n ≤ 3))
     (timely withdrawal, timely reasons)⟩

theorem penalty_correction_days (a b : Nat) :
    correctionTime.expected (some a) (some b) =
      (if a < 4 then .established else .negated,
       if b < 4 then .established else .negated) := by
  simp only [correctionTime, FactStatus.ofBool]
  split <;> split <;> simp_all <;> omega

theorem penalty_correction_threshold (d : Option Nat) :
    (correctionTime.expected (some 2) d).1 = .established ∧
    (correctionTime.expected (some 3) d).1 = .established ∧
    (correctionTime.expected (some 4) d).1 = .negated ∧
    (correctionTime.expected d (some 2)).2 = .established ∧
    (correctionTime.expected d (some 3)).2 = .established ∧
    (correctionTime.expected d (some 4)).2 = .negated := by
  exact ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem penalty_correction_missing (d : Option Nat) :
    (correctionTime.expected none d).1 = .undetermined ∧
    (correctionTime.expected d none).2 = .undetermined ∧
    (correctionTime.expected none d).2 = (correctionTime.expected d none).1 ∧
    ((correctionTime.expected none d).2 = .established ↔ ∃ n, d = some n ∧ n ≤ 3) ∧
    ((correctionTime.expected d none).1 = .negated ↔ ∃ n, d = some n ∧ 3 < n) := by
  cases d with
  | none => simp [correctionTime]
  | some n =>
    by_cases h : n ≤ 3
    · simp [correctionTime, FactStatus.ofBool, h, Nat.not_lt.mpr h]
    · simp [correctionTime, FactStatus.ofBool, h, Nat.lt_of_not_ge h]

/-- 法源定位与计算结果分别回归。 -/
example :
    [invalidity.reading, proofBar.reading, barReadings.reading, staffing.reading,
     recusal.reading, recusalProcess.reading, evidenceCheck.reading, outcomes.reading,
     disclosure.reading, correctionTime.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((38,"1"),[(38,"2")]), ((40,"1"),[]), ((40,"1"),[]), ((42,"1"),[]),
     ((43,"1"),[(43,"2")]), ((43,"3"),[]), ((46,"2"),[(46,"3")]), ((48,"2"),[]),
     ((48,"1"),[(48,"2")]), ((48,"2"),[])] := rfl

end CnLaw.Semantics.AdministrativePenalty.ProcedureSafeguards
