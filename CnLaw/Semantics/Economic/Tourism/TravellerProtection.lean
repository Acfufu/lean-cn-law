import CnLaw.Semantics.Economic.Tourism.ScenicEntry

/-!
# 《中华人民共和国旅游法》旅游者的交易、遇险与出行行为
2018-10-26 第二次修正并施行。第9、11、12、13、15、16条选段。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html

每次核对同一旅游者、同一事项。先核交易和优待，再区分救助、赔偿与行为义务。
主体参数含本法适用性和相应身份，非确证时不对该主体作结论。
相互冲突的证据在对应事实上记为未定。否定只针对所问要件。
-/
namespace CnLaw.Semantics.Tourism.TravellerProtection
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值合取的否定判据，供各输入组合的等价证明使用"]
private theorem noAnd (x y : FactStatus) :
    x.and y = .negated ↔ x = .negated ∨ y = .negated := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "三值析取的肯定判据，供各输入组合的等价证明使用"]
private theorem yesOr (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-! ## 交易与特定待遇 -/

@[legal_model] def refusal : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 9 "1"
        "旅游者有权自主选择旅游产品和服务，有权拒绝旅游经营者的强制交易行为。"
     methods := [.literal]
     conclusion := "对旅游经营者的强制交易可拒绝，无须先成交。"
     scopeNote := "仅核拒绝权，不判断合同效力。"
     externalFacts := ["旅游者和经营者身份、交易是否具有强制性。"] },
   fun parties forced => if parties = .established then forced else .undetermined⟩

@[legal_model] def transaction : LegalModel (FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 9 "2"
        "旅游者有权知悉其购买的旅游产品和服务的真实情况。"
     supporting := [⟨refusal.reading.source, .relatedProvision, "同一事件的拒绝强制交易权。"⟩]
     methods := [.literal, .systematic]
     conclusion := "拒绝权看强制行为，知情权的对象看本人购买。"
     scopeNote := "依次核拒绝权与本款知情权，不排除其他知情依据。"
     externalFacts := ["旅游者身份、旅游经营者身份、强制性、是否本人购买该产品或服务。"] },
   fun tourist operator forced bought =>
     (refusal.expected (tourist.and operator) forced,
      if tourist = .established then bought else .undetermined)⟩

theorem traveller_trade_routes (op f b : FactStatus) :
    transaction.expected .established op f b =
      (if op = .established then f else .undetermined, b) := by
  cases op <;> rfl

example : transaction.expected .established .established .established .negated =
    (.established, .negated) := rfl

/-- 仅列明示的三类人。可兼具多种身份，其他依据另核。 -/
@[legal_model, legal_non_action] inductive Group where
  | disabled | older | minor
  deriving DecidableEq

@[legal_model] def namedGroups : LegalModel (List Group) :=
  ⟨{ source := ScenicEntry.family.source .v2018 11 "1"
        "残疾人、老年人、未成年人等旅游者"
     methods := [.literal]
     conclusion := "列明三类，等字后的范围仍须有规范依据。"
     scopeNote := "只列明示身份，不由身份直接给付。"
     externalFacts := ["身份由适用规定核实。"] },
   [.disabled, .older, .minor]⟩

@[legal_model] def groupMap : LegalModel.EnumerationMapping namedGroups where
  entries := [("残疾人", [.disabled]), ("老年人", [.older]), ("未成年人", [.minor])]

/-- 每次只问一项便利或优惠。身份与具体待遇的依据须在同一类别下匹配。 -/
@[legal_model] def benefit : LegalModel (FactStatus → FactStatus →
    (Group → FactStatus) → (Group → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 11 "1"
        "残疾人、老年人、未成年人等旅游者在旅游活动中依照法律、法规和有关规定享受便利和优惠。"
     methods := [.literal]
     conclusion := "在旅游活动中，任一身份与该项待遇依据相符或另有适用依据即可。"
     scopeNote := "其他途径须核实对该人适用，未查到规定不能填否。"
     externalFacts := ["旅游者身份、活动期间、各身份及对应待遇依据、其他适用依据。"] },
   fun tourist touring belongs basis other =>
     if tourist = .established then
       touring.and (namedGroups.expected.foldr (fun g acc => ((belongs g).and (basis g)).or acc) other)
     else .undetermined⟩

theorem traveller_benefit_routes (t o : FactStatus) (b r : Group → FactStatus) :
    (benefit.expected .established t b r o = .established ↔ t = .established ∧
      ((b .disabled = .established ∧ r .disabled = .established) ∨
       (b .older = .established ∧ r .older = .established) ∨
       (b .minor = .established ∧ r .minor = .established) ∨ o = .established)) ∧
    (benefit.expected .established t b r o = .negated ↔ t = .negated ∨
      ((b .disabled = .negated ∨ r .disabled = .negated) ∧
       (b .older = .negated ∨ r .older = .negated) ∧
       (b .minor = .negated ∨ r .minor = .negated) ∧ o = .negated)) := by
  simp [benefit, namedGroups, FactStatus.and_eq_established_iff, yesOr, noAnd,
    FactStatus.or_eq_negated_iff]

example : benefit.expected .established .established (fun _ => .negated)
    (fun _ => .established) .undetermined = .undetermined := rfl

/-! ## 危险与侵害各自判断 -/

@[legal_model] def rescue : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 12 "1"
        "旅游者在人身、财产安全遇有危险时，有请求救助和保护的权利。"
     methods := [.literal]
     conclusion := "人身或财产安全任一遇险即可请求救助和保护。"
     scopeNote := "不要求已经受侵害。"
     externalFacts := ["旅游者身份、人身危险、财产危险。"] },
   fun tourist person property => if tourist = .established then person.or property else .undetermined⟩

@[legal_model] def redress : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 12 "2"
        "旅游者人身、财产受到侵害的，有依法获得赔偿的权利。"
     methods := [.literal]
     conclusion := "人身或财产受到侵害即有依法获得赔偿的权利。"
     scopeNote := "不确定赔偿义务人、归责或数额。"
     externalFacts := ["旅游者身份、人身侵害、财产侵害。"] },
   fun tourist person property => if tourist = .established then person.or property else .undetermined⟩

theorem traveller_danger_and_injury (d p i q : FactStatus) :
    (rescue.expected .established d p = .established ↔ d = .established ∨ p = .established) ∧
    (rescue.expected .established d p = .negated ↔ d = .negated ∧ p = .negated) ∧
    (redress.expected .established i q = .established ↔ i = .established ∨ q = .established) ∧
    (redress.expected .established i q = .negated ↔ i = .negated ∧ q = .negated) :=
  ⟨yesOr d p, FactStatus.or_eq_negated_iff d p, yesOr i q, FactStatus.or_eq_negated_iff i q⟩

theorem traveller_danger_alone (p : FactStatus) :
    rescue.expected .established .established p = .established ∧
    redress.expected .established .negated .negated = .negated := by
  cases p <;> decide

@[legal_model] def stewardship : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 13 "1"
        "旅游者在旅游活动中应当遵守社会公共秩序和社会公德，尊重当地的风俗习惯、文化传统和宗教信仰，爱护旅游资源，保护生态环境，遵守旅游文明行为规范。"
     methods := [.literal]
     conclusion := "旅游活动中爱护旅游资源和保护生态环境分别履行。"
     scopeNote := "依次核两项义务的违反，不推定处罚。"
     externalFacts := ["旅游者身份、是否在活动中、未爱护资源、未保护生态环境。"] },
   fun tourist touring resources ecology =>
     if tourist = .established then (touring.and resources, touring.and ecology)
     else (.undetermined, .undetermined)⟩

theorem traveller_stewardship_checks (t r e : FactStatus) :
    (stewardship.expected .established t r e =
      (if t = .negated ∨ r = .negated then .negated else
        if t = .established ∧ r = .established then .established else .undetermined,
       if t = .negated ∨ e = .negated then .negated else
        if t = .established ∧ e = .established then .established else .undetermined)) := by
  cases t <;> cases r <;> cases e <;> decide

/-! ## 安全措施与责任事由 -/

@[legal_model] def cooperation : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 15 "2"
        "旅游者对国家应对重大突发事件暂时限制旅游活动的措施以及有关部门、机构或者旅游经营者采取的安全防范和应急处置措施，应当予以配合。"
     methods := [.literal]
     conclusion := "对同一措施，国家临时限制路径或法定实施者的安全防范、应急处置路径任一符合即应配合。"
     scopeNote := "实施者限定仅用于后一条路径。"
     externalFacts := ["旅游者身份、国家应对重大突发事件暂时限制旅游活动的措施、有关部门或机构或旅游经营者采取、属于安全防范或应急处置。"] },
   fun tourist restriction issuer safety =>
     if tourist = .established then restriction.or (issuer.and safety) else .undetermined⟩

theorem traveller_cooperation_routes (r i s : FactStatus) :
    (cooperation.expected .established r i s = .established ↔
      r = .established ∨ i = .established ∧ s = .established) ∧
    (cooperation.expected .established r i s = .negated ↔
      r = .negated ∧ (i = .negated ∨ s = .negated)) := by
  simp [cooperation, yesOr, noAnd, FactStatus.and_eq_established_iff, FactStatus.or_eq_negated_iff]

@[legal_model] def responsibility : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 15 "3"
        "旅游者违反安全警示规定，或者对国家应对重大突发事件暂时限制旅游活动的措施、安全防范和应急处置措施不予配合的，依法承担相应责任。"
     supporting := [⟨cooperation.reading.source, .relatedProvision, "同一事件的配合义务范围。"⟩]
     methods := [.literal, .systematic]
     conclusion := "违反警示独立成因，不予配合须对应第二款范围内的措施。"
     scopeNote := "仅核本款依法承担相应责任的事由，不定责任形式或份额。"
     externalFacts := ["同一旅游者、第二款各事实、对该措施不予配合、违反适用安全警示规定。"] },
   fun tourist restriction issuer safety refusalOfMeasure warningBreach =>
     if tourist = .established then
       warningBreach.or ((cooperation.expected tourist restriction issuer safety).and refusalOfMeasure)
     else .undetermined⟩

theorem traveller_responsibility_routes (r i s n w : FactStatus) :
    (responsibility.expected .established r i s n w = .established ↔ w = .established ∨
      (r = .established ∨ i = .established ∧ s = .established) ∧ n = .established) ∧
    (responsibility.expected .established r i s n w = .negated ↔ w = .negated ∧
      ((r = .negated ∧ (i = .negated ∨ s = .negated)) ∨ n = .negated)) := by
  simp [responsibility, yesOr, noAnd, FactStatus.and_eq_established_iff, FactStatus.or_eq_negated_iff,
    (traveller_cooperation_routes r i s).1, (traveller_cooperation_routes r i s).2]

theorem traveller_warning_independent (r i s n : FactStatus) :
    responsibility.expected .established r i s n .established = .established := by
  exact (traveller_responsibility_routes r i s n _).1.mpr (.inl rfl)

/-- 同一旅游者违反警示规定并遇险时，责任事由和救助请求权可同时成立。 -/
theorem traveller_rescue_despite_breach (d p r i s n : FactStatus)
    (danger : d = .established ∨ p = .established) :
    rescue.expected .established d p = .established ∧
    responsibility.expected .established r i s n .established = .established :=
  ⟨(yesOr d p).mpr danger, traveller_warning_independent r i s n⟩

example : responsibility.expected .established .negated .undetermined .established
    .established .negated = .undetermined := rfl

/-! ## 分别核对入境、出境的同一段行程 -/

/-- 分别输出非法滞留与擅自分团或脱团。后两项输入描述未经许可的行为，
不预设行为人随团出入境（例如抵达后才参团）。 -/
@[legal_model] def crossing (subject stay withGroup splitOff leave : FactStatus) :
    FactStatus × FactStatus :=
  if subject = .established then (stay, withGroup.and (splitOff.or leave))
  else (.undetermined, .undetermined)

@[legal_model] def outbound : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 16 "1"
        "出境旅游者不得在境外非法滞留，随团出境的旅游者不得擅自分团、脱团。"
     methods := [.literal]
     conclusion := "出境旅游者在境外非法滞留不以随团为限，擅自分团或脱团另查随团身份。"
     scopeNote := "仅核本款两类禁令，不判断签证期限或处罚。"
     externalFacts := ["出境旅游者、境外非法滞留、随团出境、擅自分团、擅自脱团。"] },
   crossing⟩

@[legal_model] def inbound : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 16 "2"
        "入境旅游者不得在境内非法滞留，随团入境的旅游者不得擅自分团、脱团。"
     methods := [.literal]
     conclusion := "入境旅游者在境内非法滞留不以随团为限，擅自分团或脱团另查随团身份。"
     scopeNote := "仅核本款两类禁令，不判断签证期限或处罚。"
     externalFacts := ["入境旅游者、境内非法滞留、随团入境、擅自分团、擅自脱团。"] },
   crossing⟩

theorem traveller_crossing_checks (s g d l : FactStatus) :
    let result := (s, if g = .negated ∨ (d = .negated ∧ l = .negated) then .negated
      else if g = .established ∧ (d = .established ∨ l = .established)
        then .established else .undetermined)
    outbound.expected .established s g d l = result ∧
    inbound.expected .established s g d l = result := by
  cases g <;> cases d <;> cases l <;> exact ⟨rfl, rfl⟩

theorem traveller_stay_without_group (d l : FactStatus) :
    outbound.expected .established .established .negated d l = (.established, .negated) ∧
    inbound.expected .established .established .negated d l = (.established, .negated) := by
  exact ⟨rfl, rfl⟩

/-- 分别把各判断的主体资格置为否定或未明，均不作个案结论。 -/
theorem traveller_scope_unresolved (u t a b c d : FactStatus) (h : u ≠ .established)
    (f k : Group → FactStatus) :
    transaction.expected u t a b = (.undetermined, .undetermined) ∧
    benefit.expected u t f k a = .undetermined ∧
    rescue.expected u a b = .undetermined ∧ redress.expected u a b = .undetermined ∧
    stewardship.expected u t a b = (.undetermined, .undetermined) ∧
    cooperation.expected u a b c = .undetermined ∧
    responsibility.expected u t a b c d = .undetermined ∧
    outbound.expected u a b c d = (.undetermined, .undetermined) ∧
    inbound.expected u a b c d = (.undetermined, .undetermined) := by
  cases u <;> cases t <;> first | contradiction | exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

-- 按正文顺序锁定全部主引、辅引位置。
example :
    [
    (refusal.reading.source.provision, refusal.supporting),
    (transaction.reading.source.provision, transaction.supporting),
    (namedGroups.reading.source.provision, namedGroups.supporting),
    (benefit.reading.source.provision, benefit.supporting),
    (rescue.reading.source.provision, rescue.supporting),
    (redress.reading.source.provision, redress.supporting),
    (stewardship.reading.source.provision, stewardship.supporting),
    (cooperation.reading.source.provision, cooperation.supporting),
    (responsibility.reading.source.provision, responsibility.supporting),
    (outbound.reading.source.provision, outbound.supporting),
    (inbound.reading.source.provision, inbound.supporting)].map (fun (p, ss) =>
      ((p.article, p.paragraph), ss.map fun s => (s.provision.article, s.provision.paragraph))) =
    [
    ((9, "1"), []),
    ((9, "2"), [(9, "1")]),
    ((11, "1"), []),
    ((11, "1"), []),
    ((12, "1"), []),
    ((12, "2"), []),
    ((13, "1"), []),
    ((15, "2"), []),
    ((15, "3"), [(15, "2")]),
    ((16, "1"), []),
    ((16, "2"), [])] := rfl

end CnLaw.Semantics.Tourism.TravellerProtection
