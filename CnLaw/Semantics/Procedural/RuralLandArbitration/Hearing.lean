import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国农村土地承包经营纠纷调解仲裁法》组庭、开庭与裁决书送达
2009-06-27 通过，2010-01-01 施行。第27至32、35、45条的部分规则。
https://xxgk.qinshui.gov.cn/xzf/qszrzyj/fdzdgknr/gzdt/202312/t20231208_1900079.shtml
《农村土地承包经营纠纷仲裁规则》第22、37、58条，依第62条自2010-01-01施行。
https://www.forestry.gov.cn/c/www/gkbmgz/300092.jhtml

按同一案件、同一轮程序判断。三值表示已证实、已否定、尚未核定。
工作日数由外部依实际日历核定，缺数不推定逾期。许可成立不代表已行使。
-/

namespace CnLaw.Semantics.RuralLandArbitration.Hearing
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的真值表"]
private theorem eitherTrue (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "三值否定的真值表"]
private theorem negativeTrue (x : FactStatus) :
    x.not = .established ↔ x = .negated := by
  cases x <;> decide

/-- 每席核实法定选定人能否选定、拟走主任指定还是法定选定人选定路径。 -/
@[legal_model] structure Seat where
  unable : FactStatus
  appointed : FactStatus
  /-- 拟由当事人选定时，分别核实申请人、被申请人是否参与选定。 -/
  byApplicant : FactStatus
  byRespondent : FactStatus

/-- 主任指定时只查不能选定。否则检查该席的两方参与情况。 -/
@[legal_model] def seatRoute (s : Seat) (a b : Bool) : FactStatus :=
  let left := if a then s.byApplicant else s.byApplicant.not
  let right := if b then s.byRespondent else s.byRespondent.not
  (s.unable.and s.appointed).or
    (((s.unable.not.and s.appointed.not).and left).and right)

/-- 普通庭的三个位置依次是双方共同选定的首席、申请人席、被申请人席。 -/
@[legal_model] def panel :
    LegalModel (Seat → Seat → Seat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 27 "1"
       "仲裁庭由三名仲裁员组成，首席仲裁员由当事人共同选定，其他二名仲裁员由当事人各自选定；当事人不能选定的，由农村土地承包仲裁委员会主任指定。"
     methods := [.literal]
     conclusion := "逐席查不能选定与主任指定是否相符。"
     scopeNote := "限三名不同仲裁员，各席非指定路径须由对应选定人选定。"
     externalFacts := ["每席不能选定的事实、拟用路径及拟参与选定的当事人，路径不明或不属两种路径填未核定。"] },
   fun chief applicant respondent =>
     ((seatRoute chief true true).and (seatRoute applicant true false)).and
       (seatRoute respondent false true)⟩

theorem rural_panel_routes (c a b : Seat) :
    panel.expected c a b = .established ↔
      ((c.unable = .established ∧ c.appointed = .established ∨
        ((c.unable = .negated ∧ c.appointed = .negated) ∧ c.byApplicant = .established) ∧
          c.byRespondent = .established) ∧
       (a.unable = .established ∧ a.appointed = .established ∨
        ((a.unable = .negated ∧ a.appointed = .negated) ∧ a.byApplicant = .established) ∧
          a.byRespondent = .negated)) ∧
      (b.unable = .established ∧ b.appointed = .established ∨
       ((b.unable = .negated ∧ b.appointed = .negated) ∧ b.byApplicant = .negated) ∧
         b.byRespondent = .established) := by
  simp [panel, seatRoute, FactStatus.and_eq_established_iff, eitherTrue, negativeTrue]

example :
    let a : Seat := ⟨.negated, .negated, .established, .negated⟩
    let b : Seat := ⟨.negated, .negated, .negated, .established⟩
    panel.expected a a b = .negated ∧
    panel.expected { a with byRespondent := .established } a b = .established := by decide

@[legal_model] def sole :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Seat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 27 "2"
       "事实清楚、权利义务关系明确、争议不大的农村土地承包经营纠纷，经双方当事人同意，可以由一名仲裁员仲裁。仲裁员由当事人共同选定或者由农村土地承包仲裁委员会主任指定。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "rural-land-arbitration-rules" "农村土地承包经营纠纷仲裁规则",
       "2010-01-01", 22, "2"⟩, "独任仲裁员由双方当事人共同选定；当事人不能选定的，由仲裁委员会主任指定。"⟩, .companionNorm, "同日施行的仲裁程序细则。"⟩]
     conclusion := "法律列共同选定和主任指定两途。先查可否独任，再依规则查指定顺序。"
     scopeNote := "第二项合并资格及规则第22条第2款，共同选定路径也要核能否选定。"
     externalFacts := ["事实清楚、权利义务关系明确、争议不大、双方同意、独任席能否共同选定、拟用路径及双方参与情况。"] },
   fun clear rights minor consent seat =>
     let eligible := ((clear.and rights).and minor).and consent
     (eligible, eligible.and (seatRoute seat true true))⟩

theorem rural_sole_consent (c r m s : FactStatus) (x : Seat) :
    (sole.expected c r m s x).1 = .established ↔
      ((c = .established ∧ r = .established) ∧ m = .established) ∧ s = .established := by
  simp only [sole, FactStatus.and_eq_established_iff]

theorem rural_sole_valid_selection (c r m s : FactStatus) (x : Seat) :
    (sole.expected c r m s x).2 = .established ↔
      (((c = .established ∧ r = .established) ∧ m = .established) ∧ s = .established) ∧
      (x.unable = .established ∧ x.appointed = .established ∨
       ((x.unable = .negated ∧ x.appointed = .negated) ∧ x.byApplicant = .established) ∧
         x.byRespondent = .established) := by
  simp [sole, seatRoute, FactStatus.and_eq_established_iff, eitherTrue, negativeTrue]

-- 双方共同选定一人不等于同意独任。若第二项只看席位路径，不同意时会把（否定，否定）误判为（否定，肯定）。
example :
    let x : Seat := ⟨.negated, .negated, .established, .established⟩
    seatRoute x true true = .established ∧
    sole.expected .established .established .established .negated x = (.negated, .negated) ∧
    sole.expected .established .established .established .undetermined x =
      (.undetermined, .undetermined) := by decide

theorem rural_sole_designation (u a b : FactStatus) :
    sole.expected .established .established .established .established ⟨u, .established, a, b⟩ =
      (.established, u) := by
  cases u <;> cases a <;> cases b <;> decide

theorem rural_sole_joint (u a b : FactStatus) :
    (sole.expected .established .established .established .established
      ⟨u, .negated, a, b⟩).2 = .established ↔
        u = .negated ∧ a = .established ∧ b = .established := by
  cases u <;> cases a <;> cases b <;> decide

/-- 四项回避事由按原项分开，允许同时成立。 -/
@[legal_model, legal_non_action] inductive Ground where
  | partyOrKin | interest | otherRisk | improperContact
  deriving DecidableEq, Repr

@[legal_model] def partyOrKin :
    LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 28 "1.1"
       "是本案当事人或者当事人、代理人的近亲属"
     methods := [.literal]
     conclusion := "按本项整体归类。"
     scopeNote := "仅识别事由类别，不推定事实。"
     externalFacts := ["具体要件在回避判断中分别核定。"] },
   [.partyOrKin]⟩

@[legal_model] def partyOrKinTerms : LegalModel.EnumerationMapping partyOrKin :=
  { entries := [("是本案当事人或者当事人、代理人的近亲属", [.partyOrKin])] }

@[legal_model] def interest :
    LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 28 "1.2"
       "与本案有利害关系"
     methods := [.literal]
     conclusion := "按本项整体归类。"
     scopeNote := "仅识别事由类别，不推定事实。"
     externalFacts := ["具体要件在回避判断中分别核定。"] },
   [.interest]⟩

@[legal_model] def interestTerms : LegalModel.EnumerationMapping interest :=
  { entries := [("与本案有利害关系", [.interest])] }

@[legal_model] def otherRisk :
    LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 28 "1.3"
       "与本案当事人、代理人有其他关系，可能影响公正仲裁"
     methods := [.literal]
     conclusion := "按本项整体归类。"
     scopeNote := "仅识别事由类别，不推定事实。"
     externalFacts := ["具体要件在回避判断中分别核定。"] },
   [.otherRisk]⟩

@[legal_model] def otherRiskTerms : LegalModel.EnumerationMapping otherRisk :=
  { entries := [("与本案当事人、代理人有其他关系，可能影响公正仲裁", [.otherRisk])] }

@[legal_model] def improperContact :
    LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 28 "1.4"
       "私自会见当事人、代理人，或者接受当事人、代理人的请客送礼"
     methods := [.literal]
     conclusion := "按本项整体归类。"
     scopeNote := "仅识别事由类别，不推定事实。"
     externalFacts := ["具体要件在回避判断中分别核定。"] },
   [.improperContact]⟩

@[legal_model] def improperContactTerms : LegalModel.EnumerationMapping improperContact :=
  { entries := [("私自会见当事人、代理人，或者接受当事人、代理人的请客送礼", [.improperContact])] }

/-- 近亲属、其他关系、会见及请客送礼的相对人均按原项限定。 -/
@[legal_model] structure Circumstances where
  party : FactStatus
  kin : FactStatus
  stake : FactStatus
  other : FactStatus
  risk : FactStatus
  privateMeeting : FactStatus
  accepted : FactStatus

@[legal_model] def recusal :
    LegalModel (Circumstances → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 28 "1"
       "仲裁员有下列情形之一的，必须回避，当事人也有权以口头或者书面方式申请其回避："
     methods := [.literal, .systematic]
     supporting := [⟨partyOrKin.reading.source, .relatedProvision, "逐项核对回避事由。"⟩,
       ⟨interest.reading.source, .relatedProvision, "逐项核对回避事由。"⟩,
       ⟨otherRisk.reading.source, .relatedProvision, "逐项核对回避事由。"⟩,
       ⟨improperContact.reading.source, .relatedProvision, "逐项核对回避事由。"⟩]
     conclusion := "任一项成立即须回避，其他关系须伴随可能影响公正仲裁。"
     scopeNote := "仅核仲裁员回避义务，不以当事人申请为前提。"
     externalFacts := ["本人为当事人、近亲属、利害关系、其他关系、公正风险、私会、接受请客送礼。"] },
   fun x =>
     let holds : Ground → FactStatus
       | .partyOrKin => x.party.or x.kin
       | .interest => x.stake
       | .otherRisk => x.other.and x.risk
       | .improperContact => x.privateMeeting.or x.accepted
     (((partyOrKin.expected ++ interest.expected ++ otherRisk.expected ++
       improperContact.expected).map holds).foldr FactStatus.or .negated)⟩

theorem rural_recusal_grounds (x : Circumstances) :
    recusal.expected x = .established ↔
      (x.party = .established ∨ x.kin = .established) ∨ x.stake = .established ∨
      (x.other = .established ∧ x.risk = .established) ∨
      (x.privateMeeting = .established ∨ x.accepted = .established) := by
  simp [recusal, partyOrKin, interest, otherRisk, improperContact,
    eitherTrue, FactStatus.and_eq_established_iff]

/-- 以首次开庭为零，事件序号允许负值。末次终结严格在首次开庭之后。
知道事由晚于提出申请的记录矛盾，不能据此判断申请合规。 -/
@[legal_model] def motion :
    LegalModel (Option (Int × Int × Int) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 28 "2"
       "当事人提出回避申请，应当说明理由，在首次开庭前提出。回避事由在首次开庭后知道的，可以在最后一次开庭终结前提出。"
     methods := [.literal]
     conclusion := "常规申请严格早于首次开庭，后知例外要求知道时已开庭且申请严格早于末次终结。"
     scopeNote := "仅查已提出的回避申请的时序及说明理由，零点表示开庭瞬间。"
     externalFacts := ["已核定的知悉、提出、终结顺序及是否说明理由。"] },
   fun order reasons => match order with
   | none => .undetermined
   | some (learned, filed, finish) =>
     if finish ≤ 0 ∨ filed < learned then .undetermined
     else if filed < 0 ∨ (0 < learned ∧ filed < finish) then reasons else .negated⟩

theorem rural_motion_window (k f e : Int) (r : FactStatus) :
    motion.expected (some (k, f, e)) r = .established ↔
      0 < e ∧ k ≤ f ∧ (f < 0 ∨ (0 < k ∧ f < e)) ∧ r = .established := by
  simp only [motion]
  split <;> grind

theorem rural_motion_missing (r : FactStatus) (k f e : Int) (bad : e ≤ 0 ∨ f < k) :
    motion.expected none r = .undetermined ∧
    motion.expected (some (k, f, e)) r = .undetermined := by
  simp [motion, bad]

theorem rural_motion_edges (e : Int) (h : 1 < e) :
    motion.expected (some (-1, -1, e)) .established = .established ∧
    motion.expected (some (0, 0, e)) .established = .negated ∧
    motion.expected (some (1, e - 1, e)) .established = .established ∧
    motion.expected (some (1, e, e)) .established = .negated ∧
    motion.expected (some (1, e + 1, e)) .established = .negated ∧
    motion.expected (some (1, 0, e)) .established = .undetermined := by
  simp [motion, show 0 < e by omega, show ¬ e ≤ 0 by omega,
    show ¬ e - 1 < 1 by omega, show ¬ e < 1 by omega, show ¬ e + 1 < 1 by omega,
    show e - 1 < e by omega, show ¬ e + 1 < e by omega]
  omega

@[legal_model] def authority :
    LegalModel (FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 29 "2"
       "仲裁员是否回避，由农村土地承包仲裁委员会主任决定；农村土地承包仲裁委员会主任担任仲裁员时，由农村土地承包仲裁委员会集体决定。"
     methods := [.literal]
     conclusion := "按被申请回避者是否为主任，依次给出主任决定权和委员会集体决定权。"
     scopeNote := "限本案仲裁员本人回避，其他主体不能据此取得权限。"
     externalFacts := ["被申请回避的仲裁员是否为主任。"] },
   fun director => (director.not, director)⟩

theorem rural_recusal_authority (d : FactStatus) :
    (authority.expected d = (.established, .negated) ↔ d = .negated) ∧
    (authority.expected d = (.negated, .established) ↔ d = .established) ∧
    (authority.expected d = (.undetermined, .undetermined) ↔ d = .undetermined) := by
  cases d <;> decide

/-- 不公开的四类事由，可同时存在。 -/
@[legal_model, legal_non_action] inductive ExceptionGround where
  | stateSecret | tradeSecret | privacy | agreement
  deriving DecidableEq, Repr

@[legal_model] def exceptions : LegalModel (List ExceptionGround) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 30 "3"
       "国家秘密、商业秘密和个人隐私以及当事人约定不公开"
     methods := [.literal]
     conclusion := "三类保密事项与当事人约定分别构成例外。"
     scopeNote := "仅限开庭公开义务。" },
   [.stateSecret, .tradeSecret, .privacy, .agreement]⟩

@[legal_model] def exceptionTerms : LegalModel.EnumerationMapping exceptions :=
  { entries := [("国家秘密", [.stateSecret]), ("商业秘密", [.tradeSecret]),
                ("个人隐私", [.privacy]), ("当事人约定不公开", [.agreement])] }

@[legal_model] def publicDuty :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 30 "3"
       "开庭应当公开，但涉及国家秘密、商业秘密和个人隐私以及当事人约定不公开的除外。"
     methods := [.literal]
     conclusion := "任一例外排除本款公开义务。"
     scopeNote := "不据此推断免于开庭或可公开出示保密证据。"
     externalFacts := ["国家秘密、商业秘密、个人隐私及约定不公开。"] },
   fun state trade privacy agreement =>
     let holds : ExceptionGround → FactStatus
       | .stateSecret => state
       | .tradeSecret => trade
       | .privacy => privacy
       | .agreement => agreement
     ((exceptions.expected.map holds).foldr FactStatus.or .negated).not⟩

theorem rural_public_duty (s t p a : FactStatus) :
    publicDuty.expected s t p a = .established ↔
      ((s = .negated ∧ t = .negated) ∧ p = .negated) ∧ a = .negated := by
  simp [publicDuty, exceptions, negativeTrue, FactStatus.or_eq_negated_iff, and_assoc]

@[legal_model] def advance :
    LegalModel (Option Nat → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 31 "1"
       "仲裁庭应当在开庭五个工作日前将开庭的时间、地点通知当事人和其他仲裁参与人。"
     methods := [.literal]
     conclusion := "距开庭至少五个工作日。分别查提前量及连同内容和对象的通知要求。"
     scopeNote := "不推定书面通知或答辩期已满。"
     externalFacts := ["各应通知对象的最短法定工作日提前量，时间、地点、当事人及其他参与人是否全覆盖。"] },
   fun days time place parties others =>
     let timely := match days with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (5 ≤ n))
     (timely, (((timely.and time).and place).and parties).and others)⟩

theorem rural_notice_timeliness (days : Option Nat) (t p a o : FactStatus) :
    (advance.expected days t p a o).1 =
      match days with
      | none => .undetermined
      | some n => if 5 ≤ n then .established else .negated := by
  cases days with
  | none => rfl
  | some n => by_cases h : 5 ≤ n <;> simp [advance, FactStatus.ofBool, h]

theorem rural_notice_complete (n : Nat) (t p a o : FactStatus) :
    (advance.expected (some n) t p a o).2 = .established ↔
      (((5 ≤ n ∧ t = .established) ∧ p = .established) ∧ a = .established) ∧
        o = .established := by
  by_cases h : 5 ≤ n <;> simp [advance, FactStatus.and_eq_established_iff, h, FactStatus.ofBool]

theorem rural_notice_edges (t p a o : FactStatus) :
    (advance.expected (some 4) t p a o).1 = .negated ∧
    (advance.expected (some 5) t p a o).1 = .established ∧
    (advance.expected (some 6) t p a o).1 = .established ∧
    (advance.expected none t p a o).1 = .undetermined ∧
    (advance.expected none t p a o).2 ≠ .established := by
  simp [advance, FactStatus.and_eq_established_iff, FactStatus.ofBool]

@[legal_model] def settlement :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 32 "1"
       "当事人申请仲裁后，可以自行和解。达成和解协议的，可以请求仲裁庭根据和解协议作出裁决书，也可以撤回仲裁申请。"
     methods := [.literal]
     conclusion := "申请后即可自行和解，达成协议才触发本条两项后续选择。"
     scopeNote := "第二项为请求依协议作裁决书或撤回申请的共同条件，不排除其他撤回依据。"
     externalFacts := ["已申请仲裁及已达成和解协议。"] },
   fun applied agreed => (applied, applied.and agreed)⟩

theorem rural_settlement_options (a g : FactStatus) :
    ((settlement.expected a g).2 = .established ↔ a = .established ∧ g = .established) ∧
    settlement.expected .established g = (.established, g) := by
  exact ⟨FactStatus.and_eq_established_iff _ _, Prod.ext rfl (FactStatus.established_and _)⟩

/-- 每次核实同一人同一庭次。不到庭与中途退庭互斥。 -/
@[legal_model] structure Attendance where
  written : FactStatus
  absent : FactStatus
  justified : FactStatus
  left : FactStatus
  permitted : FactStatus

@[legal_model] def defaultCondition (x : Attendance) : FactStatus :=
  if x.absent = .established ∧ x.left = .established then .undetermined
  else x.written.and ((x.absent.and x.justified.not).or (x.left.and x.permitted.not))

@[legal_model] def withdrawal :
    LegalModel (Attendance → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 35 "1"
       "申请人经书面通知，无正当理由不到庭或者未经仲裁庭许可中途退庭的，可以视为撤回仲裁申请。"
     methods := [.literal]
     conclusion := "书面通知为共同前提，无正当理由不到庭或未经许可中途退庭时可以视为撤回仲裁申请。"
     scopeNote := "仅就申请人，不自动产生后果。"
     externalFacts := ["书面通知、不到庭、正当理由、中途退庭及许可。"] },
   defaultCondition⟩

@[legal_model] def defaultAward :
    LegalModel (Attendance → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 35 "2"
       "被申请人经书面通知，无正当理由不到庭或者未经仲裁庭许可中途退庭的，可以缺席裁决。"
     methods := [.literal]
     conclusion := "书面通知为共同前提，无正当理由不到庭或未经许可中途退庭时可以缺席裁决。"
     scopeNote := "仅就被申请人，不自动产生后果。"
     externalFacts := ["书面通知、不到庭、正当理由、中途退庭及许可。"] },
   defaultCondition⟩

theorem rural_default_routes (x : Attendance) :
    (withdrawal.expected x = .established ↔
      ¬ (x.absent = .established ∧ x.left = .established) ∧
      x.written = .established ∧
      ((x.absent = .established ∧ x.justified = .negated) ∨
       (x.left = .established ∧ x.permitted = .negated))) ∧
    defaultAward.expected x = withdrawal.expected x := by
  refine ⟨?_, rfl⟩
  simp only [withdrawal, defaultCondition]
  split <;> simp_all [FactStatus.and_eq_established_iff, eitherTrue, negativeTrue]

theorem rural_default_independent (j p : FactStatus) :
    withdrawal.expected ⟨.established, .established, j, .negated, p⟩ = j.not ∧
    defaultAward.expected ⟨.established, .negated, j, .established, p⟩ = p.not := by
  cases j <;> cases p <;> decide

theorem rural_inconsistent_attendance (w j p : FactStatus) :
    withdrawal.expected ⟨w, .established, j, .established, p⟩ = .undetermined ∧
    defaultAward.expected ⟨w, .established, j, .established, p⟩ = .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 反请求另有明文。与视为撤回共享事实条件，无须先作撤回处理。 -/
@[legal_model] def counterclaimAward : LegalModel (FactStatus → Attendance → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "rural-land-arbitration-rules" "农村土地承包经营纠纷仲裁规则",
       "2010-01-01", 37, "2"⟩,
       "被申请人提出反请求，申请人经书面通知，无正当理由不到庭或者未经仲裁庭许可中途退庭的，仲裁庭可以就反请求缺席裁决。"⟩
     methods := [.literal, .systematic]
     supporting := [⟨withdrawal.reading.source, .relatedProvision, "本请求的申请人缺席条件。"⟩]
     conclusion := "被申请人提出反请求且原申请人满足缺席条件，才有本款许可。"
     scopeNote := "只查本款，反请求的受理另核。"
     externalFacts := ["提出反请求及原申请人的出庭情况。"] },
   fun raised applicant => raised.and (defaultCondition applicant)⟩

theorem rural_counterclaim_default (c : FactStatus) (x : Attendance) :
    (counterclaimAward.expected c x = .established ↔
      c = .established ∧ withdrawal.expected x = .established) ∧
    counterclaimAward.expected .established x = withdrawal.expected x := by
  exact ⟨FactStatus.and_eq_established_iff _ _, FactStatus.established_and _⟩

example :
    counterclaimAward.expected .established
      ⟨.established, .established, .negated, .negated, .undetermined⟩ = .established ∧
    defaultAward.expected
      ⟨.established, .negated, .undetermined, .negated, .undetermined⟩ = .negated := by decide

@[legal_model] def service :
    LegalModel (Option Nat → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_008", "2010-01-01"⟩ 45 "2"
       "农村土地承包仲裁委员会应当在裁决作出之日起三个工作日内将裁决书送达当事人，并告知当事人不服仲裁裁决的起诉权利、期限。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "rural-land-arbitration-rules" "农村土地承包经营纠纷仲裁规则",
       "2010-01-01", 58, "2"⟩, "期间以日、月、年计算，期间开始日不计算在期间内。"⟩, .companionNorm, "同日施行的仲裁程序细则。"⟩]
     conclusion := "自裁决作出起三工作日内含第三日，另核起诉权利与期限的告知。"
     scopeNote := "逐名当事人查已发生的送达。起日不计，同日稍后送达计零，不判断生效。"
     externalFacts := ["作出至送达依法计入的工作日数及两项告知。"] },
   fun days right limit =>
     let timely := match days with
       | none => FactStatus.undetermined
       | some n => FactStatus.ofBool (decide (n ≤ 3))
     (timely, (timely.and right).and limit)⟩

theorem rural_service_timeliness (days : Option Nat) (r l : FactStatus) :
    (service.expected days r l).1 =
      match days with
      | none => .undetermined
      | some n => if n ≤ 3 then .established else .negated := by
  cases days with
  | none => rfl
  | some n => by_cases h : n ≤ 3 <;> simp [service, FactStatus.ofBool, h]

theorem rural_award_service (n : Nat) (r l : FactStatus) :
    (service.expected (some n) r l).2 = .established ↔
      (n ≤ 3 ∧ r = .established) ∧ l = .established := by
  by_cases h : n ≤ 3 <;> simp [service, FactStatus.and_eq_established_iff, h, FactStatus.ofBool]

theorem rural_service_edges (r l : FactStatus) :
    (service.expected (some 0) r l).1 = .established ∧
    (service.expected (some 2) r l).1 = .established ∧
    (service.expected (some 3) r l).1 = .established ∧
    (service.expected (some 4) r l).1 = .negated ∧
    (service.expected none r l).1 = .undetermined ∧
    (service.expected none r l).2 ≠ .established := by
  simp [service, FactStatus.and_eq_established_iff, FactStatus.ofBool]

-- 同时锁定主法源与全部辅助依据的条款项。
example :
    [panel.reading,
     sole.reading,
     partyOrKin.reading,
     interest.reading,
     otherRisk.reading,
     improperContact.reading,
     recusal.reading,
     motion.reading,
     authority.reading,
     exceptions.reading,
     publicDuty.reading,
     advance.reading,
     settlement.reading,
     withdrawal.reading,
     defaultAward.reading,
     counterclaimAward.reading,
     service.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
      [((27, "1"), []),
       ((27, "2"), [(22, "2")]),
       ((28, "1.1"), []),
       ((28, "1.2"), []),
       ((28, "1.3"), []),
       ((28, "1.4"), []),
       ((28, "1"), [(28, "1.1"), (28, "1.2"), (28, "1.3"), (28, "1.4")]),
       ((28, "2"), []),
       ((29, "2"), []),
       ((30, "3"), []),
       ((30, "3"), []),
       ((31, "1"), []),
       ((32, "1"), []),
       ((35, "1"), []),
       ((35, "2"), []),
       ((37, "2"), [(35, "1")]),
       ((45, "2"), [(58, "2")])] := rfl

end CnLaw.Semantics.RuralLandArbitration.Hearing
