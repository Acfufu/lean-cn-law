import CnLaw.Semantics.Economic.Tourism.ScenicEntry

/-!
# 《中华人民共和国旅游法》订约、行程单与双向信息义务
2018-10-26 第二次修正并施行。第52、57、59至62条。
https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202105/t20210526_924763.html

每次核对同一主体、旅游者和业务。先查保密与订约，再查行程单、合同记载、
保险提示和两阶段告知。相互冲突的证据由输入方标为未定，不推算合同效力或制裁。
-/

namespace CnLaw.Semantics.Tourism.TravelInformation
open CnLaw CnLaw.Organization

/-- duty 为义务触发，gap 为义务触发且该项未履行。 -/
@[legal_model] structure Check where
  duty : FactStatus
  gap : FactStatus
  deriving DecidableEq

/-- 先核主体。范围外或身份未核时，不对该主体作肯定或否定评价。 -/
@[legal_model] def assess (actor trigger performed : FactStatus) : Check :=
  if actor = .established then ⟨trigger, trigger.and performed.not⟩
  else ⟨.undetermined, .undetermined⟩

/-- 对旅游经营者在经营中获得的一条信息，分别核实信息性质和取得场合。 -/
@[legal_model] def confidentiality :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Check) :=
  ⟨{ source := ScenicEntry.family.source .v2018 52 "1"
       "旅游经营者对其在经营活动中知悉的旅游者个人信息，应当予以保密。"
     methods := [.literal]
     conclusion := "信息属于旅游者个人信息且在经营活动中知悉才触发本条保密义务。"
     scopeNote := "限本条，不推定其他信息可公开。"
     externalFacts := ["旅游经营者身份、旅游者个人信息属性、经营中知悉、是否保密。"] },
   fun operator personal business kept => assess operator (personal.and business) kept⟩

theorem travel_privacy_scope (personal business kept : FactStatus) :
    let r := confidentiality.expected .established personal business kept
    (r.duty = .established ↔ personal = .established ∧ business = .established) ∧
    (r.duty = .negated ↔ personal = .negated ∨ business = .negated) ∧
    (r.gap = .established ↔ personal = .established ∧ business = .established ∧ kept = .negated) ∧
    (r.gap = .negated ↔ personal = .negated ∨ business = .negated ∨ kept = .established) := by
  cases personal <;> cases business <;> cases kept <;> decide

/-- 组织和安排按同一旅游活动的整体业务事实核定。 -/
@[legal_model] def contracting : LegalModel (FactStatus → FactStatus → FactStatus → Check) :=
  ⟨{ source := ScenicEntry.family.source .v2018 57 "1"
       "旅行社组织和安排旅游活动，应当与旅游者订立合同。"
     methods := [.literal]
     conclusion := "组织和安排旅游活动触发订约义务，已订约只消除未履行这一项。"
     scopeNote := "不以团队旅游或包价为前提，不判断合同形式。"
     externalFacts := ["旅行社身份、组织和安排旅游活动、与旅游者订立合同。"] },
   assess⟩

theorem travel_contract_gap (activity made : FactStatus) :
    let r := contracting.expected .established activity made
    r.duty = activity ∧ (r.gap = .established ↔ activity = .established ∧ made = .negated) ∧
      (r.gap = .negated ↔ activity = .negated ∨ made = .established) := by
  cases activity <;> cases made <;> decide

/-- 已核定的行程单提供时刻减行程开始时刻，用同一精度的有符号时间差。
缺少可比较的时刻只表示时序不明。本判断限已提供的行程单。 -/
@[legal_model] def itinerary : LegalModel (FactStatus → Option Int → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 59 "1"
       "旅行社应当在旅游行程开始前向旅游者提供旅游行程单。"
     methods := [.literal]
     conclusion := "开始前要求提供时刻严格早于开始时刻。"
     scopeNote := "只核旅行社向旅游者提供行程单的时序，不判行程单内容或合同效力。"
     externalFacts := ["旅行社身份、提供与开始的时刻差。"] },
   fun agency delta =>
     if agency = .established then
       match delta with
       | some d => FactStatus.ofBool (decide (d < 0))
       | none => .undetermined
     else .undetermined⟩

theorem travel_sheet_order (d : Int) :
    (itinerary.expected .established (some d) = .established ↔ d < 0) ∧
    (itinerary.expected .established (some d) = .negated ↔ 0 ≤ d) := by
  by_cases h : d < 0 <;> simp [itinerary, FactStatus.ofBool, h] <;> omega

theorem travel_sheet_ticks (start : Int) :
    itinerary.expected .established (some (start - 1 - start)) = .established ∧
    itinerary.expected .established (some (start - start)) = .negated ∧
    itinerary.expected .established (some (start + 1 - start)) = .negated :=
  ⟨(travel_sheet_order _).1.mpr (by omega), (travel_sheet_order _).2.mpr (by omega),
    (travel_sheet_order _).2.mpr (by omega)⟩

theorem travel_sheet_missing (agency : FactStatus) :
    itinerary.expected agency none = .undetermined := by cases agency <;> decide

/-- 第60条第一款要求记载基本信息的双方。 -/
@[legal_model, legal_non_action] inductive SaleParty where
  | principal | agent
  deriving DecidableEq

@[legal_model] def saleParties : LegalModel (List SaleParty) :=
  ⟨{ source := ScenicEntry.family.source .v2018 60 "1"
       "应当在包价旅游合同中载明委托社和代理社的基本信息。"
     methods := [.literal]
     conclusion := "双方均须列明，按委托社、代理社的顺序返回。"
     scopeNote := "仅列明信息对象，触发条件另核。" },
   [.principal, .agent]⟩

@[legal_model] def partyMap : LegalModel.EnumerationMapping saleParties where
  entries := [("委托社", [.principal]), ("代理社", [.agent])]

@[legal_model] def agencyDetails :
    LegalModel (FactStatus → FactStatus → FactStatus → (SaleParty → FactStatus) → List Check) :=
  ⟨{ source := ScenicEntry.family.source .v2018 60 "1"
       "旅行社委托其他旅行社代理销售包价旅游产品并与旅游者订立包价旅游合同的，应当在包价旅游合同中载明委托社和代理社的基本信息。"
     methods := [.literal]
     conclusion := "委托代理销售与订立包价旅游合同并列，须分别载明两社基本信息。"
     scopeNote := "不判断签约代表权限。"
     externalFacts := ["旅行社身份、委托其他旅行社代理销售包价旅游产品、该交易与旅游者订立包价旅游合同、两社各自基本信息是否载明。"] },
   fun agency delegated signed recorded =>
     saleParties.expected.map (fun party => assess agency (delegated.and signed) (recorded party))⟩

theorem travel_sale_dual_record (delegated signed : FactStatus) (recorded : SaleParty → FactStatus) :
    let due := delegated.and signed
    agencyDetails.expected .established delegated signed recorded =
      [⟨due, due.and (recorded .principal).not⟩, ⟨due, due.and (recorded .agent).not⟩] ∧
    (due = .established ↔ delegated = .established ∧ signed = .established) ∧
    (due = .negated ↔ delegated = .negated ∨ signed = .negated) := by
  refine ⟨rfl, FactStatus.and_eq_established_iff _ _, ?_⟩
  cases delegated <;> cases signed <;> decide

@[legal_model] def localDetails : LegalModel (FactStatus → FactStatus → FactStatus → Check) :=
  ⟨{ source := ScenicEntry.family.source .v2018 60 "2"
       "旅行社依照本法规定将包价旅游合同中的接待业务委托给地接社履行的，应当在包价旅游合同中载明地接社的基本信息。"
     methods := [.literal]
     conclusion := "依法委托接待业务触发地接社信息记载，不要求兼有代理销售。"
     scopeNote := "不评价不合法委托的其他后果。"
     externalFacts := ["旅行社身份、依本法委托地接社履行包价旅游合同接待业务、合同已载明该社基本信息。"] },
   fun agency reception recorded => assess agency reception recorded⟩

@[legal_model] def guideFee : LegalModel (FactStatus → FactStatus → FactStatus → Check) :=
  ⟨{ source := ScenicEntry.family.source .v2018 60 "3"
       "安排导游为旅游者提供服务的，应当在包价旅游合同中载明导游服务费用。"
     methods := [.literal]
     conclusion := "安排导游服务即须载明费用，独立于两种委托。"
     scopeNote := "限包价旅游合同，不判断费用实付。"
     externalFacts := ["旅行社身份、安排导游为旅游者服务、合同载明导游服务费用。"] },
   fun agency arranged recorded => assess agency arranged recorded⟩

theorem travel_host_guide_gaps (host guide x y : FactStatus) :
    let a := localDetails.expected .established host x
    let b := guideFee.expected .established guide y
    (a.duty = host ∧ (a.gap = .established ↔ host = .established ∧ x = .negated) ∧
      (a.gap = .negated ↔ host = .negated ∨ x = .established)) ∧
    (b.duty = guide ∧ (b.gap = .established ↔ guide = .established ∧ y = .negated) ∧
      (b.gap = .negated ↔ guide = .negated ∨ y = .established)) :=
  ⟨travel_contract_gap host x, travel_contract_gap guide y⟩

@[legal_model] def reminder : LegalModel (FactStatus → FactStatus → FactStatus → Check) :=
  ⟨{ source := ScenicEntry.family.source .v2018 61 "1"
       "旅行社应当提示参加团队旅游的旅游者按照规定投保人身意外伤害保险。"
     methods := [.literal]
     conclusion := "参加团队旅游触发提示义务，是否实际投保不代替提示。"
     scopeNote := "不判断保险合同成立。"
     externalFacts := ["旅行社身份、旅游者参加团队旅游、已提示按规定投保人身意外伤害保险。"] },
   fun agency group notified => assess agency group notified⟩

theorem travel_group_reminder (group notified : FactStatus) :
    let r := reminder.expected .established group notified
    r.duty = group ∧ (r.gap = .established ↔ group = .established ∧ notified = .negated) ∧
      (r.gap = .negated ↔ group = .negated ∨ notified = .established) :=
  travel_contract_gap group notified

/-- 第62条第一款按项核验。第四项含开放列举，第五项须另查法律、法规。 -/
@[legal_model, legal_non_action] inductive Matter where
  | unsuitable | safety | relief | destination | otherRequired
  deriving DecidableEq

@[legal_model] def matters : LegalModel (List Matter) :=
  ⟨{ source := ScenicEntry.family.source .v2018 62 "1" "订立包价旅游合同时，旅行社应当向旅游者告知下列事项："
     supporting := [
       ⟨ScenicEntry.family.source .v2018 62 "1.1" "（一）旅游者不适合参加旅游活动的情形；", .relatedProvision, "参加条件。"⟩,
       ⟨ScenicEntry.family.source .v2018 62 "1.2" "（二）旅游活动中的安全注意事项；", .relatedProvision, "安全。"⟩,
       ⟨ScenicEntry.family.source .v2018 62 "1.3" "（三）旅行社依法可以减免责任的信息；", .relatedProvision, "法定减免。"⟩,
       ⟨ScenicEntry.family.source .v2018 62 "1.4" "（四）旅游者应当注意的旅游目的地相关法律、法规和风俗习惯、宗教禁忌，依照中国法律不宜参加的活动等；", .relatedProvision, "保留等所涵盖的事项。"⟩,
       ⟨ScenicEntry.family.source .v2018 62 "1.5" "（五）法律、法规规定的其他应当告知的事项。", .relatedProvision, "法定兜底。"⟩]
     methods := [.literal]
     conclusion := "五项按原顺序分别核验，各项内部的具体事项另核。"
     scopeNote := "不自行补列目的地禁忌或其他法定义务。" },
   [.unsuitable, .safety, .relief, .destination, .otherRequired]⟩

@[legal_model] def matterMap : LegalModel.EnumerationMapping matters where
  entries := [
    ("旅游者不适合参加旅游活动的情形", [.unsuitable]),
    ("旅游活动中的安全注意事项", [.safety]),
    ("旅行社依法可以减免责任的信息", [.relief]),
    ("旅游者应当注意的旅游目的地相关法律、法规和风俗习惯、宗教禁忌，依照中国法律不宜参加的活动等", [.destination]),
    ("法律、法规规定的其他应当告知的事项", [.otherRequired])]
  termsPresent := by decide +kernel
  distinctTerms := by decide +kernel

/-- 分别在订约时和履行中调用，两次可以对应同一具体事项。 -/
@[legal_model] def atSigning :
    LegalModel (FactStatus → FactStatus → (Matter → FactStatus) → Matter → Check) :=
  ⟨{ source := matters.reading.source
     supporting := matters.reading.supporting
     methods := [.literal]
     conclusion := "订立包价旅游合同时即须逐项告知，不以履行中遇到为前提。"
     scopeNote := "每项查应告知内容是否告知完毕，已核实无适用内容记为已满足，范围不清保留未定。"
     externalFacts := ["旅行社身份、订立包价旅游合同、订约时各项向旅游者告知情况。"] },
   fun agency signing told m =>
     assess agency (signing.and (FactStatus.ofBool (decide (m ∈ matters.expected)))) (told m)⟩

@[legal_model] def duringTrip :
    LegalModel (FactStatus → FactStatus → (Matter → FactStatus) → (Matter → FactStatus) → Matter → Check) :=
  ⟨{ source := ScenicEntry.family.source .v2018 62 "2"
       "在包价旅游合同履行中，遇有前款规定事项的，旅行社也应当告知旅游者。"
     supporting := [⟨matters.reading.source, .relatedProvision, "前款的告知范围。"⟩] ++ matters.reading.supporting
     methods := [.literal, .systematic]
     conclusion := "履行中遇有前款事项另触发告知，订约时已告知不能替代此次告知。"
     scopeNote := "每次就遇到的具体事项核对，不要求事项此前未知。"
     externalFacts := ["旅行社身份、包价旅游合同正在履行、各项是否遇到、此次是否向旅游者告知。"] },
   fun agency performing encountered told m =>
     assess agency (performing.and (encountered m)) (told m)⟩

theorem travel_notice_categories (m : Matter) (agency signing : FactStatus) (told : Matter → FactStatus) :
    m ∈ matters.expected ∧ atSigning.expected agency signing told m = assess agency signing (told m) := by
  cases m <;> cases signing <;> exact ⟨by decide, rfl⟩

theorem travel_notice_encounter (m : Matter) (p : FactStatus) (seen told : Matter → FactStatus) :
    let r := duringTrip.expected .established p seen told m
    (r.duty = .established ↔ p = .established ∧ seen m = .established) ∧
    (r.duty = .negated ↔ p = .negated ∨ seen m = .negated) ∧
    (r.gap = .established ↔ p = .established ∧ seen m = .established ∧ told m = .negated) ∧
    (r.gap = .negated ↔ p = .negated ∨ seen m = .negated ∨ told m = .established) :=
  travel_privacy_scope p (seen m) (told m)

theorem travel_notice_renewed (m : Matter) (before now seen : Matter → FactStatus)
    (first : before m = .established) (again : seen m = .established) (miss : now m = .negated) :
    (atSigning.expected .established .established before m).gap = .negated ∧
    (duringTrip.expected .established .established seen now m).gap = .established := by
  rw [(travel_notice_categories m _ _ _).2, first]
  exact ⟨rfl, (travel_notice_encounter m _ seen now).2.2.1.mpr ⟨rfl, again, miss⟩⟩

theorem travel_actor_unresolved (a x y z : FactStatus) (recorded : SaleParty → FactStatus) (h : a ≠ .established)
    (m : Matter) (f g : Matter → FactStatus) (delta : Option Int) :
    let u : Check := ⟨.undetermined, .undetermined⟩
    confidentiality.expected a x y z = u ∧ contracting.expected a x y = u ∧
    itinerary.expected a delta = .undetermined ∧ agencyDetails.expected a x y recorded = [u, u] ∧
    localDetails.expected a x y = u ∧ guideFee.expected a x y = u ∧ reminder.expected a x y = u ∧
    atSigning.expected a x f m = u ∧ duringTrip.expected a x f g m = u := by
  simp [confidentiality, contracting, itinerary, agencyDetails, saleParties, localDetails, guideFee, reminder,
    atSigning, duringTrip, assess, h]

example : agencyDetails.expected .established .established .established
    (fun p => if p = .principal then .established else .negated) =
    [⟨.established, .negated⟩, ⟨.established, .established⟩] := rfl

example : (duringTrip.expected .established .established (fun _ => .undetermined)
    (fun _ => .negated) .safety).gap = .undetermined := rfl

-- 按条款顺序锁定主引和全部辅引。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let refs := fun (r : Interpretation.Reading LawSource.SourceText) =>
      pos r.source :: r.supporting.map (fun s => pos s.source)
    let topics : List (ArticleId × String) :=
      [(62,"1"), (62,"1.1"), (62,"1.2"), (62,"1.3"), (62,"1.4"), (62,"1.5")]
    [confidentiality.reading, contracting.reading, itinerary.reading, saleParties.reading, agencyDetails.reading,
     localDetails.reading, guideFee.reading, reminder.reading, matters.reading,
     atSigning.reading, duringTrip.reading].map refs =
    [[(52,"1")], [(57,"1")], [(59,"1")], [(60,"1")], [(60,"1")], [(60,"2")], [(60,"3")],
     [(61,"1")], topics, topics, (62,"2") :: topics] := rfl

end CnLaw.Semantics.Tourism.TravelInformation
