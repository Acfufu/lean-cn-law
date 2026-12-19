import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国公职人员政务处分法》处分程序与复审、复核
2020-07-01 施行。第43至48、55至57条选段，联读2025-06-01施行的
《中华人民共和国监察法》修正文本和《中华人民共和国监察法实施条例》修订文本。
限监察机关办理同一公职人员的同一案件。先查立案、决定前保障和决定期限，
再查文书、送达、回避及救济。各项只判断所列条件，不推定处分效力。
日期按公历日核验上限，同日先后另核。未查清用未定，日期或人数缺证用 none。
-/
namespace CnLaw.Semantics.PublicOffice.SanctionProcedure
open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-- 普通立案宣布程序。人数只计批准后出示证件并向本人宣布的调查人员。
后两项分别核实宣布后的及时送达及向所在单位主要负责人通报。 -/
@[legal_model] def opening : LegalModel
    (FactStatus → Option Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_043", "2025-06-01"⟩ 42 "3"
        "立案调查决定应当向被调查人宣布，并通报相关组织。涉嫌严重职务违法或者职务犯罪的，应当通知被调查人家属，并向社会公开发布。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_02_043", "2025-06-01"⟩ 42 "2"
        "监察机关主要负责人依法批准立案后，应当主持召开专题会议，研究确定调查方案，决定需要采取的调查措施。", .relatedProvision, "主要负责人依法批准立案。"⟩,
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 214, "1"⟩,
         "批准立案后，应当由二名以上调查人员出示证件，向被调查人宣布立案决定。宣布立案决定后，应当及时向被调查人所在单位等相关组织送达《立案通知书》，并向被调查人所在单位主要负责人通报。"⟩, .companionNorm, "宣布人数、证件及通知顺序。"⟩,
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 326, "1"⟩,
         "本条例所称以上、以下、以内，包括本级、本数。"⟩, .companionNorm, "以上含本数。"⟩]
     conclusion := "核对主要负责人批准、至少二人宣布及两项后续通知。"
     scopeNote := "只查共同步骤，不判断专题会议、家属通知和公开发布。" },
   fun approved count delivered reported =>
     FactStatus.all [approved, (match count with
       | none => .undetermined
       | some n => .ofBool (decide (2 ≤ n))), delivered, reported]⟩

theorem opening_threshold (n : Nat) (a d r : FactStatus) :
    opening.expected a (some n) d r = .established ↔
      a = .established ∧ 2 ≤ n ∧ d = .established ∧ r = .established := by
  by_cases h : 2 ≤ n <;>
    simp [opening, FactStatus.all, FactStatus.and_eq_established_iff, h, FactStatus.ofBool]

theorem unknown_count (d r : FactStatus) :
    opening.expected .established none d r = .undetermined ↔
      d ≠ .negated ∧ r ≠ .negated := by
  cases d <;> cases r <;> decide

/-- 各事实均在决定前核实，最后一项指因申辩而加重的因果事实。 -/
@[legal_model] structure Hearing where
  factsNotified : FactStatus
  basisNotified : FactStatus
  statementHeard : FactStatus
  defenceHeard : FactStatus
  submissionsVerified : FactStatus
  recorded : FactStatus
  submissionFounded : FactStatus
  adopted : FactStatus
  aggravatedForDefence : FactStatus

@[legal_model] def hearing : LegalModel (Hearing → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 43 "1"
        "作出政务处分决定前，监察机关应当将调查认定的违法事实及拟给予政务处分的依据告知被调查人，听取被调查人的陈述和申辩，并对其陈述的事实、理由和证据进行核实，记录在案。被调查人提出的事实、理由和证据成立的，应予采纳。不得因被调查人的申辩而加重政务处分。"
     methods := [.literal]
     conclusion := "两项告知、听取陈述和申辩、核实与记录须齐备。成立的主张须采纳，禁止因申辩加重。"
     scopeNote := "逐一核对提出的事实、理由或证据。未成立不免除听取、核实和记录义务。" },
   fun h => FactStatus.all [h.factsNotified, h.basisNotified, h.statementHeard,
     h.defenceHeard, h.submissionsVerified, h.recorded,
     h.submissionFounded.not.or h.adopted, h.aggravatedForDefence.not]⟩

theorem founded_requires_adoption (h : Hearing) (hf : h.submissionFounded = .established) :
    hearing.expected h = .established ↔
      h.factsNotified = .established ∧ h.basisNotified = .established ∧
      h.statementHeard = .established ∧ h.defenceHeard = .established ∧
      h.submissionsVerified = .established ∧ h.recorded = .established ∧
      h.adopted = .established ∧ h.aggravatedForDefence = .negated := by
  have left (x : FactStatus) : FactStatus.established.not.or x = x := by cases x <;> rfl
  have neg (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  simp [hearing, hf, left, neg, FactStatus.all, FactStatus.and_eq_established_iff]

theorem defence_bar (h : Hearing) (hg : h.aggravatedForDefence = .established) :
    hearing.expected h = .negated := by
  have absorb (x : FactStatus) : x.and .negated = .negated := by cases x <;> rfl
  simp only [hearing, hg, FactStatus.all]
  change _ = FactStatus.negated
  have e : FactStatus.established.not.and .established = .negated := rfl
  simp only [e, absorb]

/-- 仅在确有应受处分违法行为的分支核对决定程序。 -/
@[legal_model] def decision : LegalModel
    (Hearing → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 44 "1.1"
        "（一）确有应受政务处分的违法行为的，根据情节轻重，按照政务处分决定权限，履行规定的审批手续后，作出政务处分决定；"
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 44 "1"
        "调查终结后，监察机关应当根据下列不同情况，分别作出处理：", .relatedProvision, "调查须已终结。"⟩,
       ⟨hearing.reading.source, .relatedProvision, "决定前的听取程序。"⟩]
     conclusion := "决定前须结束调查，满足听取程序，具备决定权限并已履行审批手续。"
     scopeNote := "只核程序，不评定情节和处分轻重，不排除另案移送。" },
   fun h closed competent approved =>
     FactStatus.all [closed, hearing.expected h, competent, approved]⟩

-- 主张不成立也须听取申辩。
example : hearing.expected ⟨.established, .established, .established, .negated,
    .established, .established, .negated, .negated, .negated⟩ = .negated := by decide

theorem decision_iff (h : Hearing) (c p a : FactStatus) :
    decision.expected h c p a = .established ↔ c = .established ∧
      hearing.expected h = .established ∧ p = .established ∧ a = .established := by
  simp [decision, FactStatus.all, FactStatus.and_eq_established_iff]

/-! ## 决定、送达及两级救济共用的公历月上限 -/

/-- 核对上限。起算事件当天办理须另查日内先后，不从同日推断倒序。
早于起算事件或证据不全均不作结论。 -/
@[legal_model] def withinMonths : LegalModel
    (DaySchedule → Nat → Option Ymd → Option Ymd → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 327, "2"⟩,
         "按照年、月计算期间的，到期月的对应日为期间的最后一日；没有对应日的，月末日为期间的最后一日。"⟩
     methods := [.systematic]
     supporting := [
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 327, "1"⟩,
         "期间以时、日、月、年计算，期间开始的时和日不算在期间以内。本条例另有规定的除外。"⟩, .relatedProvision, "起日不计。"⟩,
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 327, "3"⟩,
         "期间的最后一日是节假日的，以节假日结束的次日为期间的最后一日。但被调查人被采取责令候查、管护、留置或者禁闭措施的期间应当至期满之日为止，不得因节假日而延长。"⟩, .relatedProvision, "本专题的办理期间适用节假日顺延。"⟩,
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 326, "1"⟩,
         "本条例所称以上、以下、以内，包括本级、本数。"⟩, .relatedProvision, "以内含本数。"⟩]
     conclusion := "以对应日或月末为末日，遇节假日顺延，按日序比较且包含末日。"
     scopeNote := "限月数为正的办理期限，不用于限制人身自由的期间。"
     externalFacts := ["日历逐日标明节假日及非节假日，资料冲突或不足时不推定。"] },
   fun cal months start event =>
     match start, event with
     | some s, some d =>
       if d.valid && decide (s.toOrdinal ≤ d.toOrdinal) then
         match computePeriodEnd s (.months months) .excludeStartDay .rolloverToNextWorkday cal with
         | .determined last => .ofBool (decide (d.toOrdinal ≤ last.toOrdinal))
         | .unknown _ => .undetermined
       else .undetermined
     | _, _ => .undetermined⟩

theorem dates_missing (cal : DaySchedule) (m : Nat) (d : Option Ymd) :
    withinMonths.expected cal m none d = .undetermined ∧
    withinMonths.expected cal m d none = .undetermined := by
  cases d <;> exact ⟨rfl, rfl⟩

theorem dates_invalid (cal : DaySchedule) (m : Nat) (s d : Ymd)
    (bad : s.valid = false ∨ d.valid = false ∨ d.toOrdinal < s.toOrdinal) :
    withinMonths.expected cal m (some s) (some d) = .undetermined := by
  rcases bad with h | h | h
  · simp [withinMonths, computePeriodEnd, computeRawPeriodEnd, h]
  · simp [withinMonths, h]
  · simp [withinMonths, Nat.not_le.mpr h]

/-- 对任一已核定末日，以日序比较，包括前一日、当日与后一日。 -/
theorem calendar_bound (cal : DaySchedule) (m : Nat) (s d last : Ymd)
    (he : computePeriodEnd s (.months m) .excludeStartDay .rolloverToNextWorkday cal =
      .determined last) (hv : d.valid) (ho : s.toOrdinal ≤ d.toOrdinal) :
    withinMonths.expected cal m (some s) (some d) =
      if d.toOrdinal > last.toOrdinal then .negated else .established := by
  by_cases h : d.toOrdinal ≤ last.toOrdinal <;>
    simp [withinMonths, hv, ho, he, FactStatus.ofBool, h, show (d.toOrdinal > last.toOrdinal) ↔
      ¬ d.toOrdinal ≤ last.toOrdinal from Nat.not_le.symm]

/-- 输入依次为是否曾留置、是否立案后逃匿、立案日、解除留置日、到案日。
多种重算事件竞合而先后未核定时不选取日期。 -/
@[legal_model] def investigationStart : LegalModel
    (FactStatus → FactStatus → Option Ymd → Option Ymd → Option Ymd → Option Ymd) :=
  ⟨{ source := ⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 215, "2"⟩,
         "调查职务违法或者职务犯罪案件，对被调查人没有采取留置措施的，应当在立案后一年以内作出处理决定；对被调查人解除留置措施的，应当在解除留置措施后一年以内作出处理决定。案情重大、复杂的案件，经上一级监察机关批准，可以适当延长，但延长期限不得超过六个月。"⟩
     methods := [.literal]
     supporting := [⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 215, "3"⟩,
         "被调查人在监察机关立案调查以后逃匿的，调查期限自被调查人到案之日起重新计算。"⟩, .relatedProvision, "逃匿后到案重新计算。"⟩]
     conclusion := "未留置从立案起，解除留置从解除起，未留置而逃匿从到案重算。"
     scopeNote := "只选择起算日。冲突记录、留置与逃匿交错待核。"
     externalFacts := ["同案有效日期，未发生或未取得的事件日期留空。"] },
   fun held fled filed released returned =>
     match filed, held, fled, released, returned with
     | some s, .negated, .negated, none, none => if s.valid then some s else none
     | some s, .established, .negated, some d, none
     | some s, .negated, .established, none, some d =>
       if s.valid && d.valid && decide (s.toOrdinal ≤ d.toOrdinal) then some d else none
     | _, _, _, _, _ => none⟩

theorem restart_date (s d : Ymd) (hs : s.valid) (hd : d.valid) (h : s.toOrdinal ≤ d.toOrdinal) :
    investigationStart.expected .negated .negated (some s) none none = some s ∧
    investigationStart.expected .established .negated (some s) (some d) none = some d ∧
    investigationStart.expected .negated .established (some s) none (some d) = some d := by
  simp [investigationStart, hs, hd, h]

example : investigationStart.expected .established .negated
    (some ⟨2026, 2, 28⟩) (some ⟨2026, 2, 29⟩) none = none := by decide

example : investigationStart.expected .negated .established
    (some ⟨2026, 2, 28⟩) none (some ⟨2026, 2, 27⟩) = none := by decide

theorem unresolved_start (date : Ymd) (a b : FactStatus) (s d r : Option Ymd) :
    investigationStart.expected a b none d r = none ∧
    investigationStart.expected .established .established s d r = none ∧
    investigationStart.expected .negated .negated s (some date) r = none := by
  cases s <;> exact ⟨rfl, rfl, rfl⟩

/-- 分别核对普通一年期限及延长授权上限。延长的起算日和拟延至的日期
单独核实，可处理不足整月的延长，不把批准延长等同于自动获得六个月。 -/
@[legal_model] def investigation : LegalModel
    (DaySchedule → Option Ymd → Option Ymd → FactStatus → FactStatus → FactStatus →
      Option Ymd → Option Ymd → FactStatus × FactStatus) :=
  ⟨{ investigationStart.reading with
     conclusion := "普通一年按十二个公历月。另查重大复杂、上一级批准、适当性及延长不超过六个月。"
     scopeNote := "分别核对普通时限和延长条件，不判断实际批准了多少日。" },
   fun cal start made serious approved suitable base proposed =>
     (withinMonths.expected cal 12 start made,
      FactStatus.all [serious, approved, suitable, withinMonths.expected cal 6 base proposed])⟩

theorem extension_cap (cal : DaySchedule) (s d base proposed : Option Ymd) (a b c : FactStatus) :
    (investigation.expected cal s d a b c base proposed).2 = .established ↔
      a = .established ∧ b = .established ∧ c = .established ∧
      withinMonths.expected cal 6 base proposed = .established := by
  simp [investigation, FactStatus.all, FactStatus.and_eq_established_iff]

theorem extension_missing (cal : DaySchedule) (s d base : Option Ymd) :
    investigation.expected cal s d .established .established .established base none =
      (withinMonths.expected cal 12 s d, .undetermined) := by
  cases base <;> rfl

/-! ## 第45、46条 决定书与送达 -/

@[legal_model, legal_non_action] inductive Entry where
  | person | proof | sanction | remedy | issuer
  deriving DecidableEq

@[legal_model] def contents : LegalModel (List Entry) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "2"
        "政务处分决定书应当载明下列事项："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "2.1"
        "（一）被处分人的姓名、工作单位和职务；", .relatedProvision, "第1项。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "2.2"
        "（二）违法事实和证据；", .relatedProvision, "第2项。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "2.3"
        "（三）政务处分的种类和依据；", .relatedProvision, "第3项。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "2.4"
        "（四）不服政务处分决定，申请复审、复核的途径和期限；", .relatedProvision, "第4项。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "2.5"
        "（五）作出政务处分决定的机关名称和日期。", .relatedProvision, "第5项。"⟩]
     conclusion := "五组内容均须载明，复审和复核的途径、期限都要核实。"
     scopeNote := "每组以其全部要素核定，不判断记载是否属实。" },
   [.person, .proof, .sanction, .remedy, .issuer]⟩

@[legal_model] def contentsMapping : LegalModel.EnumerationMapping contents :=
  { entries := [
      ("被处分人的姓名、工作单位和职务", [.person]),
      ("违法事实和证据", [.proof]),
      ("政务处分的种类和依据", [.sanction]),
      ("不服政务处分决定，申请复审、复核的途径和期限", [.remedy]),
      ("作出政务处分决定的机关名称和日期", [.issuer])] }

@[legal_model] def written : LegalModel (FactStatus → (Entry → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ contents.reading with
     supporting := [⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "1"
        "决定给予政务处分的，应当制作政务处分决定书。", .relatedProvision, "决定给予处分时制作。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 45 "3"
        "政务处分决定书应当盖有作出决定的监察机关的印章。", .relatedProvision, "须有决定机关印章。"⟩]
     conclusion := "制作、五组内容及决定机关盖章缺一不可。" },
   fun made present sealedByIssuer =>
     FactStatus.all [made, .all (contents.expected.map present), sealedByIssuer]⟩

example : written.expected .established (fun e =>
    if e = .remedy then .undetermined else .established) .established = .undetermined := by decide

theorem written_iff (m stamp : FactStatus) (f : Entry → FactStatus) :
    written.expected m f stamp = .established ↔
      m = .established ∧ (∀ e, f e = .established) ∧ stamp = .established := by
  have hall (e : Entry) : e ∈ contents.expected := by cases e <;> decide
  simp [written, FactStatus.all_eq_established_iff, hall]

/-- 两个送达日分别针对本人和所在机关、单位；宣布与依身份书面告知另外核实。 -/
@[legal_model] def service : LegalModel (DaySchedule → Option Ymd → Option Ymd → Option Ymd →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 46 "1"
        "政务处分决定书应当及时送达被处分人和被处分人所在机关、单位，并在一定范围内宣布。"
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 46 "2"
        "作出政务处分决定后，监察机关应当根据被处分人的具体身份书面告知相关的机关、单位。", .relatedProvision, "另须书面告知。"⟩,
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 233, "1"⟩,
         "监察机关应当将政务处分决定书在作出后一个月以内送达被处分人和被处分人所在机关、单位，并依法履行宣布、书面告知程序。"⟩, .companionNorm, "送达期限从作出后起算。"⟩]
     conclusion := "分别核对一个月内两处送达、一定范围内宣布和依身份书面告知。"
     scopeNote := "不把送达期限套给宣布和告知。及时性的其他要求另核。" },
   fun cal made person unit announced informed =>
     FactStatus.all [withinMonths.expected cal 1 made person,
       withinMonths.expected cal 1 made unit, announced, informed]⟩

theorem service_iff (cal : DaySchedule) (m p u : Option Ymd) (a i : FactStatus) :
    service.expected cal m p u a i = .established ↔
      withinMonths.expected cal 1 m p = .established ∧
      withinMonths.expected cal 1 m u = .established ∧ a = .established ∧ i = .established := by
  simp [service, FactStatus.all, FactStatus.and_eq_established_iff]

/-! ## 第47、48条 回避事由和决定主体 -/

@[legal_model, legal_non_action] inductive Ground where
  | kin | witness | interest | other
  deriving DecidableEq

@[legal_model] def grounds : LegalModel (List Ground) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 47 "1"
        "参与公职人员违法案件调查、处理的人员有下列情形之一的，应当自行回避，被调查人、检举人及其他有关人员也有权要求其回避："
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 47 "1.1"
        "（一）是被调查人或者检举人的近亲属的；", .relatedProvision, "第1项。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 47 "1.2"
        "（二）担任过本案的证人的；", .relatedProvision, "第2项。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 47 "1.3"
        "（三）本人或者其近亲属与调查的案件有利害关系的；", .relatedProvision, "第3项。"⟩,
       ⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 47 "1.4"
        "（四）可能影响案件公正调查、处理的其他情形。", .relatedProvision, "第4项。"⟩]
     conclusion := "任一项即触发自行回避义务和有关人员要求回避的权利。"
     scopeNote := "亲属覆盖被调查人或检举人一方，利害关系覆盖本人或其近亲属，兜底项须核可能影响公正。" },
   [.kin, .witness, .interest, .other]⟩

@[legal_model] def groundsMapping : LegalModel.EnumerationMapping grounds :=
  { entries := [
      ("是被调查人或者检举人的近亲属的", [.kin]),
      ("担任过本案的证人的", [.witness]),
      ("本人或者其近亲属与调查的案件有利害关系的", [.interest]),
      ("可能影响案件公正调查、处理的其他情形", [.other])] }

@[legal_model] def recusal : LegalModel (FactStatus → (Ground → FactStatus) → FactStatus) :=
  ⟨{ grounds.reading with externalFacts := ["须确认参与调查或处理，不能从身份不明推定无须回避。"] },
   fun participant f =>
     if participant = .established then
       (FactStatus.all (grounds.expected.map fun g => (f g).not)).not
     else .undetermined⟩

example : recusal.expected .established (fun g =>
    if g = .other then .undetermined else .negated) = .undetermined := by decide

theorem recusal_iff (p : FactStatus) (f : Ground → FactStatus) :
    recusal.expected p f = .established ↔
      p = .established ∧ ∃ g, f g = .established := by
  have anyNeg (xs : List FactStatus) :
      FactStatus.all xs = .negated ↔ ∃ x ∈ xs, x = .negated := by
    have step (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
      cases x <;> cases y <;> decide
    induction xs with
    | nil => simp [FactStatus.all]
    | cons x xs ih => simp [FactStatus.all, step, ih, eq_comm]
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  have hp (x : FactStatus) : x.not = .negated ↔ x = .established := by cases x <;> decide
  have hall (g : Ground) : g ∈ grounds.expected := by cases g <;> decide
  by_cases h : p = .established <;> simp [recusal, h, hn, anyNeg, hall, hp]

/-- 在监察人员自行提出或被要求回避的场合，对照两条的上级决定条件。
分别输入是否为主要负责人、是否为另有负责职务的非主要负责人。
末项为是否把后者也纳入第48条的负责人，两种读法待复核。 -/
@[legal_model] def superior : LegalModel (FactStatus → FactStatus → Bool → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 48 "1"
        "监察机关负责人的回避，由上级监察机关决定；其他参与违法案件调查、处理人员的回避，由监察机关负责人决定。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 296, "2"⟩,
         "监察机关主要负责人的回避，由上级监察机关主要负责人决定；其他监察人员的回避，由本级监察机关主要负责人决定。"⟩, .companionNorm, "条例以主要负责人为分界。"⟩]
     conclusion := "本法由上级监察机关或本机关负责人决定，条例由上级或本级主要负责人决定。宽读兼含其他负责人，窄读依条例限主要负责人。"
     scopeNote := "限参与案件的监察人员。成立指上级路径，否定指本级路径。两种互斥身份同时成立时未定。" },
   fun principal other broad =>
     if principal = .established ∧ other = .established then .undetermined
     else if broad then principal.or other else principal⟩

/-- 同一非主要负责人的两种条件性分流。未认定任何具体副职必属负责人。 -/
theorem superior_difference :
    Interpretation.DisagreeOn
      (fun x : FactStatus × FactStatus => x.1 = .negated ∧ x.2 = .established)
      (fun x => superior.expected x.1 x.2 true = .established)
      (fun x => superior.expected x.1 x.2 false = .established) ∧
    (∀ b, superior.expected .established .established b = .undetermined) := by
  exact ⟨⟨(.negated, .established), ⟨rfl, rfl⟩, Or.inl ⟨rfl, by decide⟩⟩, fun _ => rfl⟩

example (b : Bool) : superior.expected .established .negated b = .established := by
  cases b <;> rfl

/-- 分别核对本机关和上级机关发现法定事由时的直接决定权限。 -/
@[legal_model] def direct : LegalModel
    (FactStatus → (Ground → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 48 "2"
        "监察机关或者上级监察机关发现参与违法案件调查、处理人员有应当回避情形的，可以直接决定该人员回避。"
     methods := [.systematic]
     supporting := [⟨grounds.reading.source, .relatedProvision, "应当回避的情形。"⟩]
     conclusion := "各机关发现应回避情形即可直接决定，不要求有人先提出。"
     scopeNote := "分别核发现事实。未确认参与案件时不作权限判断。" },
   fun p f localFound higherFound =>
     if p = .established then
       ((recusal.expected p f).and localFound, (recusal.expected p f).and higherFound)
     else (.undetermined, .undetermined)⟩

theorem sanction_direct_local (p : FactStatus) (f : Ground → FactStatus) (l u : FactStatus) :
    (direct.expected p f l u).1 =
      if p = .established then (recusal.expected p f).and l else .undetermined := by
  cases p <;> rfl

theorem sanction_direct_higher (p : FactStatus) (f : Ground → FactStatus) (l u : FactStatus) :
    (direct.expected p f l u).2 =
      if p = .established then (recusal.expected p f).and u else .undetermined := by
  cases p <;> rfl

theorem sanction_direct_unconfirmed (p : FactStatus) (f : Ground → FactStatus) (l u : FactStatus)
    (h : p ≠ .established) :
    direct.expected p f l u = (.undetermined, .undetermined) := by
  cases p <;> first | rfl | exact (h rfl).elim

-- 仅本级发现参与者曾作证。交换输出会把直接决定权判给上级。
example : direct.expected .established (fun g =>
    if g = .witness then .established else .negated) .established .negated =
    (.established, .negated) := by decide

theorem direct_iff (f : Ground → FactStatus) (l u : FactStatus) :
    (direct.expected .established f l u = (.established, .established)) ↔
      (∃ g, f g = .established) ∧ l = .established ∧ u = .established := by
  simp [direct, FactStatus.and_eq_established_iff, recusal_iff, and_assoc]
  exact fun x hx _ _ => ⟨x, hx⟩

/-! ## 第55至57条 复审、复核与撤销的程序事由 -/

/-- 每次只核一阶段。复审填原处分决定收件日及是否向原机关申请，
复核填复审决定收件日及是否向上一级机关申请。日期与机关身份均需外部核实。 -/
@[legal_model] structure Request where
  ownSanction : FactStatus
  dissatisfied : FactStatus
  received : Option Ymd
  applied : Option Ymd

/-- 第一项核原机关复审，第二项核上一级复核。两项分别以相应阶段的事实调用。
toIssuer、toParent 分别指向原机关、上一级机关申请。national 指国家监委复审。 -/
@[legal_model] def applications : LegalModel
    (DaySchedule → Request → Request → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 55 "1"
        "公职人员对监察机关作出的涉及本人的政务处分决定不服的，可以依法向作出决定的监察机关申请复审；公职人员对复审决定仍不服的，可以向上一级监察机关申请复核。"
     methods := [.systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_02_043", "2025-06-01"⟩ 56 "1"
        "监察对象对监察机关作出的涉及本人的处理决定不服的，可以在收到处理决定之日起一个月内，向作出决定的监察机关申请复审，复审机关应当在一个月内作出复审决定；监察对象对复审决定仍不服的，可以在收到复审决定之日起一个月内，向上一级监察机关申请复核，复核机关应当在二个月内作出复核决定。复审、复核期间，不停止原处理决定的执行。复核机关经审查，认定处理决定有错误的，原处理机关应当及时予以纠正。", .relatedProvision, "两次申请均从收到对应决定起算。"⟩,
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 241, "1"⟩,
         "监察对象对监察机关作出的涉及本人的处理决定不服的，可以在收到处理决定之日起一个月以内，向作出决定的监察机关申请复审。复审机关应当依法受理，并在受理后一个月以内作出复审决定。监察对象对复审决定仍不服的，可以在收到复审决定之日起一个月以内，向上一级监察机关申请复核。复核机关应当依法受理，并在受理后二个月以内作出复核决定。"⟩, .companionNorm, "收件与机关受理分开计期。"⟩,
       ⟨⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 241, "2"⟩,
         "上一级监察机关的复核决定和国家监察委员会的复审、复核决定为最终决定。"⟩, .companionNorm, "国家监委的复审决定已终局。"⟩]
     conclusion := "本人不服，复审向原机关，复核向上一级。各在收到相应决定起一个月内，复核另查终局性。"
     scopeNote := "分别判断两次申请的列明条件，不由首阶段申请状态推断实际复审结果。非本人案件不评价。" },
   fun cal first second toIssuer toParent national =>
     let check := fun (x : Request) (recipient available : FactStatus) =>
       if x.ownSanction = .established then
         FactStatus.all [available, x.dissatisfied, recipient,
           withinMonths.expected cal 1 x.received x.applied]
       else .undetermined
     (check first toIssuer .established,
      if national = .established ∧ toParent = .established then .undetermined
      else check second toParent national.not)⟩

-- 国家监委复审已经终局，声称又向其上一级申请的矛盾记录留待核实。
example (cal : DaySchedule) (x y : Request) (i : FactStatus) :
    (applications.expected cal x y i .established .established).2 = .undetermined := by
  simp [applications]

theorem application_split (cal : DaySchedule) (x y : Request) (i u n : FactStatus) :
    ((applications.expected cal x y i u n).1 = .established ↔
      x.ownSanction = .established ∧ x.dissatisfied = .established ∧
      i = .established ∧
      withinMonths.expected cal 1 x.received x.applied = .established) ∧
    ((applications.expected cal x y i u n).2 = .established ↔
      y.ownSanction = .established ∧ n = .negated ∧ y.dissatisfied = .established ∧
      u = .established ∧
      withinMonths.expected cal 1 y.received y.applied = .established) := by
  have neg (a : FactStatus) : a.not = .established ↔ a = .negated := by cases a <;> decide
  by_cases bad : n = .established ∧ u = .established
  · obtain ⟨rfl, rfl⟩ := bad
    by_cases h : x.ownSanction = .established <;>
      simp [applications, h, FactStatus.all, FactStatus.and_eq_established_iff]
  by_cases h : x.ownSanction = .established <;> by_cases k : y.ownSanction = .established <;>
    simp [applications, bad, h, k, FactStatus.all, FactStatus.and_eq_established_iff, neg]

/-- 对同一受理日和决定日分别试算复审、复核的决定期限。 -/
@[legal_model] def responses : LegalModel
    (DaySchedule → Option Ymd → Option Ymd → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.pending "supervision-regulation-2025" "中华人民共和国监察法实施条例", "2025-06-01", 241, "1"⟩,
         "监察对象对监察机关作出的涉及本人的处理决定不服的，可以在收到处理决定之日起一个月以内，向作出决定的监察机关申请复审。复审机关应当依法受理，并在受理后一个月以内作出复审决定。监察对象对复审决定仍不服的，可以在收到复审决定之日起一个月以内，向上一级监察机关申请复核。复核机关应当依法受理，并在受理后二个月以内作出复核决定。"⟩
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_02_043", "2025-06-01"⟩ 56 "1"
        "监察对象对监察机关作出的涉及本人的处理决定不服的，可以在收到处理决定之日起一个月内，向作出决定的监察机关申请复审，复审机关应当在一个月内作出复审决定；监察对象对复审决定仍不服的，可以在收到复审决定之日起一个月内，向上一级监察机关申请复核，复核机关应当在二个月内作出复核决定。复审、复核期间，不停止原处理决定的执行。复核机关经审查，认定处理决定有错误的，原处理机关应当及时予以纠正。", .relatedProvision, "法定月数。"⟩]
     conclusion := "从各自受理后起算，复审一个月，复核二个月。"
     scopeNote := "不拿申请日替代受理日。缺日期不推断逾期或拒绝受理。" },
   fun cal accepted made =>
     (withinMonths.expected cal 1 accepted made, withinMonths.expected cal 2 accepted made)⟩

theorem sanction_first_response (cal : DaySchedule) (accepted made : Option Ymd) :
    (responses.expected cal accepted made).1 = withinMonths.expected cal 1 accepted made := by
  rfl

theorem sanction_second_response (cal : DaySchedule) (accepted made : Option Ymd) :
    (responses.expected cal accepted made).2 = withinMonths.expected cal 2 accepted made := by
  rfl

-- 复核若也限一个月且只特许 2028-03-01，此处第二项会误判为逾期。
example : responses.expected (fun _ => .workday) (some ⟨2027, 1, 10⟩) (some ⟨2027, 3, 10⟩) =
    (.negated, .established) := by decide

/-- 任一日历只要两个原始末日均非节假日，月末受理后的同一决定日可分属两侧。 -/
theorem response_months (cal : DaySchedule)
    (feb : cal ⟨2028, 2, 29⟩ = .workday) (mar : cal ⟨2028, 3, 31⟩ = .workday) :
    responses.expected cal (some ⟨2028, 1, 31⟩) (some ⟨2028, 3, 1⟩) =
      (.negated, .established) := by
  have a := adjustForHoliday_workday_unchanged (fuel := 60) (by decide) feb
  have b := adjustForHoliday_workday_unchanged (fuel := 60) (by decide) mar
  simp only [responses]
  rw [calendar_bound cal 1 ⟨2028, 1, 31⟩ ⟨2028, 3, 1⟩ ⟨2028, 2, 29⟩ a (by decide) (by decide),
      calendar_bound cal 2 ⟨2028, 1, 31⟩ ⟨2028, 3, 1⟩ ⟨2028, 3, 31⟩ b (by decide) (by decide)]
  decide

/-- 分别核查在复审或复核期间停止执行、因提出申请而加重这两类违反。
期间结束不消灭第二项保护。 -/
@[legal_model] def violations : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 56 "1"
        "复审、复核期间，不停止原政务处分决定的执行。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 56 "2"
        "公职人员不因提出复审、复核而被加重政务处分。", .relatedProvision, "加重须查因果关系。"⟩]
     conclusion := "期间内停执触及第一款，第二款另看加重是否因提出申请。"
     scopeNote := "限已提出复审或复核的公职人员，不判断其他加重原因是否合法。" },
   fun pending stopped aggravatedForRequest => (pending.and stopped, aggravatedForRequest)⟩

theorem sanction_suspension_status (pending stopped aggravated : FactStatus) :
    (violations.expected pending stopped aggravated).1 = pending.and stopped := by
  rfl

theorem sanction_aggravation_status (pending stopped aggravated : FactStatus) :
    (violations.expected pending stopped aggravated).2 = aggravated := by
  rfl

-- 因申请加重尚待核实，不能把期间内已查明的停止执行也改成待核。
example : violations.expected .established .established .undetermined =
    (.established, .undetermined) := by decide

theorem independent_protections (p s : FactStatus) :
    (violations.expected p s .established = (.negated, .established) ↔
      p = .negated ∨ s = .negated) ∧
    (violations.expected p s .negated = (.established, .negated) ↔
      p = .established ∧ s = .established) := by
  cases p <;> cases s <;> decide

@[legal_model] def proceduralGround : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_046", "2020-07-01"⟩ 57 "1.2"
        "（二）违反法定程序，影响案件公正处理的；"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_02_046", "2020-07-01"⟩ 57 "1"
        "有下列情形之一的，复审、复核机关应当撤销原政务处分决定，重新作出决定或者责令原作出决定的监察机关重新作出决定：", .relatedProvision, "撤销并重新决定或责令重作。"⟩]
     conclusion := "须同时违反法定程序并影响案件公正处理，才满足本项撤销重作事由。"
     scopeNote := "限复审、复核机关审查。本项不成立不能排除其他事由。"
     externalFacts := ["法定程序违反及其对公正处理的影响须分别认定。"] },
   fun breach impact => breach.and impact⟩

theorem impact_required (b i : FactStatus) :
    (proceduralGround.expected b i = .established ↔ b = .established ∧ i = .established) ∧
    proceduralGround.expected .established .undetermined = .undetermined :=
  ⟨FactStatus.and_eq_established_iff b i, rfl⟩

-- 合成日历。闰年无对应日且月末为节假日时，顺延至节后首日。
example :
    let cal : DaySchedule := fun d =>
      if d = ⟨2028, 2, 29⟩ then .statutoryHoliday else .workday
    let test := responses.expected cal (some ⟨2028, 1, 31⟩)
    (test (some ⟨2028, 3, 1⟩)).1 = .established ∧
    (test (some ⟨2028, 3, 2⟩)).1 = .negated ∧
    (test (some ⟨2028, 4, 1⟩)).2 = .negated := by decide

-- 未核实复审决定收件日，不能把受理日或经过的天数当作本人收件日。
example :
    let x : Request := ⟨.established, .established, none, some ⟨2026, 9, 1⟩⟩
    (applications.expected (fun _ => .workday) x x .established .established .negated).2 =
      .undetermined := by decide

-- 交叉引用密集，核对主条和按引用顺序排列的辅助条号，避免互换法源后计算不变。
example :
    let articles := fun (r : Interpretation.Reading LawSource.SourceText) =>
      r.source.provision.article :: r.supporting.map (fun x => x.source.provision.article)
    [opening.reading, hearing.reading, decision.reading, withinMonths.reading,
     investigationStart.reading, contents.reading, written.reading, service.reading,
     grounds.reading, superior.reading, direct.reading, applications.reading,
     responses.reading, violations.reading, proceduralGround.reading].map articles =
      [[42, 42, 214, 326], [43], [44, 44, 43], [327, 327, 327, 326],
       [215, 215], [45, 45, 45, 45, 45, 45], [45, 45, 45], [46, 46, 233],
       [47, 47, 47, 47, 47], [48, 296], [48, 47], [55, 56, 241, 241],
       [241, 56], [56, 56], [57, 57]] := by rfl

end CnLaw.Semantics.PublicOffice.SanctionProcedure
