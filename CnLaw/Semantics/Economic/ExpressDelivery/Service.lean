import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod

/-!
# 快件投递、无着快件与损失请求
《快递暂行条例》2026-08-08 第三次修订，2026-08-15 施行。
https://xzfg.moj.gov.cn/front/law/detail?LawID=1834
《快递市场管理办法》交通运输部令2023年第22号，2024-03-01 施行。
https://xxgk.mot.gov.cn/2020/jigou/fgs/202401/t20240104_3980683.html
每次核对同一快件。布尔量仅输入已查明事实。各环节独立审查，不能从投递瑕疵推定损失。
-/

namespace CnLaw.Semantics.Economic.ExpressDelivery.Service
open CnLaw CnLaw.TimePeriod

@[legal_model] structure Delivery where
  agreedAddress : Bool
  recipient : Bool
  designatedAgent : Bool
  inspectionNotice : Bool
  facility : Bool
  proxyConfirmation : Bool
  facilityConsent : Bool
  confirmationConsent : Bool

@[legal_model] def delivery : LegalModel (Delivery → Bool) :=
  ⟨{ source := ⟨⟨.pending "moj-1834" "快递暂行条例", "2026-08-15", 26, "1"⟩,
        "经营快递业务的企业应当将快件投递到约定的收件地址、收件人或者收件人指定的代收人，并告知收件人或者代收人当面验收。收件人或者代收人有权当面验收。"⟩
     methods := [.literal]
     conclusion := "投递对象或地址符合列举且告知当面验收，两项才齐备。"
     scopeNote := "只检验本条第一句，不以实际行使验收权为条件。"
     externalFacts := ["投递地点、对象、指定关系及向收件人或代收人的当面验收告知。"] },
   fun d => (d.agreedAddress || d.recipient || d.designatedAgent) && d.inspectionNotice⟩

@[legal_model] def unauthorized : LegalModel (Delivery → Bool) :=
  ⟨{ source := ⟨⟨.pending "mot-2023-22" "快递市场管理办法", "2024-03-01", 28, "3"⟩,
        "经营快递业务的企业未经用户同意，不得代为确认收到快件，不得擅自将快件投递到智能快件箱、快递服务站等快递末端服务设施。"⟩
     methods := [.literal]
     conclusion := "代确认与擅投末端设施逐项核对用户同意。"
     scopeNote := "只判本款列明的禁止行为。"
     externalFacts := ["实际代确认、投至末端设施及用户分别同意的范围。"] },
   fun d => (d.proxyConfirmation && !d.confirmationConsent) || (d.facility && !d.facilityConsent)⟩

theorem delivery_iff (d : Delivery) :
    delivery.expected d = true ↔ (d.agreedAddress = true ∨ d.recipient = true ∨
      d.designatedAgent = true) ∧ d.inspectionNotice = true := by
  simp [delivery, or_assoc]

theorem unauthorized_iff (d : Delivery) :
    unauthorized.expected d = true ↔
      (d.proxyConfirmation = true ∧ d.confirmationConsent = false) ∨
      (d.facility = true ∧ d.facilityConsent = false) := by
  simp [unauthorized]

theorem separate_consent (d : Delivery) (h : d.recipient = true)
    (n : d.inspectionNotice = true) (p : d.proxyConfirmation = true)
    (c : d.confirmationConsent = false) :
    delivery.expected d = true ∧ unauthorized.expected d = true :=
  ⟨(delivery_iff d).2 ⟨.inr (.inl h), n⟩, (unauthorized_iff d).2 (.inl ⟨p, c⟩)⟩

@[legal_model] def inspection : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := delivery.reading.source
     methods := [.literal]
     conclusion := "收件人或代收人有权当面验收。"
     scopeNote := "核对主张人身份，不要求企业已履行告知。"
     externalFacts := ["主张人是否为收件人或收件人指定的代收人。"] },
   fun recipient agent => recipient || agent⟩

theorem inspection_iff (r a : Bool) :
    inspection.expected r a = true ↔ r = true ∨ a = true := by simp [inspection]

theorem notice_omitted (d : Delivery) (n : d.inspectionNotice = false) :
    delivery.expected d = false ∧ inspection.expected false true = true := by
  simp [delivery, n, inspection]

theorem locker_without_consent :
    let d : Delivery := ⟨true, false, false, true, true, false, false, true⟩
    delivery.expected d = true ∧ unauthorized.expected d = true ∧
    unauthorized.expected { d with facilityConsent := true } = false := by decide

@[legal_model, legal_non_action] inductive Route where
  | domestic | inbound | outbound
  deriving DecidableEq

@[legal_model] structure Parcel where
  failed : Bool
  returnImpossible : Bool
  letter : Bool
  route : Route

@[legal_model] def response : LegalModel (Parcel → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨⟨.pending "moj-1834" "快递暂行条例", "2026-08-15", 27, "1"⟩,
        "快件无法投递的，经营快递业务的企业应当退回寄件人或者根据寄件人的要求进行处理；属于进出境快件的，经营快递业务的企业应当依法办理海关和检验检疫手续。"⟩
     methods := [.literal]
     conclusion := "退回与依寄件人要求处理择一，进出境另查两项手续。"
     scopeNote := "仅判断第一款所列行为是否完成。双重无法时另查第二款，不据此判违约。"
     externalFacts := ["无法投递、实际退回、按寄件人要求处理、进出境属性与依法办理手续的事实。"] },
   fun x returned instructed customs quarantine =>
     x.failed && (returned || instructed) &&
       (decide (x.route = .domestic) || (customs && quarantine))⟩

theorem response_iff (x : Parcel) (r i c q : Bool) :
    response.expected x r i c q = true ↔ x.failed = true ∧
      (r = true ∨ i = true) ∧ (x.route = .domestic ∨ c = true ∧ q = true) := by
  simp [response, and_assoc]

theorem instructions_suffice (l : Bool) :
    response.expected ⟨true, false, l, .domestic⟩ false true false false = true ∧
    response.expected ⟨true, false, l, .outbound⟩ false true true false = false := by
  constructor <;> rfl

@[legal_model] def routing : LegalModel (Parcel → Bool × Bool × Bool) :=
  ⟨{ source := ⟨⟨.pending "moj-1834" "快递暂行条例", "2026-08-15", 27, "2"⟩,
        "快件无法投递又无法退回的，依照下列规定处理：（一）属于信件，自确认无法退回之日起超过6个月无人认领的，由经营快递业务的企业在所在地邮政管理部门的监督下销毁；（二）属于信件以外其他快件的，经营快递业务的企业应当登记，并按照国务院邮政管理部门的规定处理；（三）属于进境快件的，交由海关依法处理。"⟩
     methods := [.literal]
     conclusion := "分别标出信件待查期限、非信件登记并按规定处理、进境移交海关。"
     scopeNote := "并列筛查，不对进境件作企业自行处置授权。"
     externalFacts := ["实际无法投递又无法退回、信件性质和进境方向。"] },
   fun x =>
     let both := x.failed && x.returnImpossible
     (both && x.letter, both && !x.letter, both && decide (x.route = .inbound))⟩

theorem routing_iff (x : Parcel) :
    ((routing.expected x).1 = true ↔ x.failed = true ∧ x.returnImpossible = true ∧ x.letter = true) ∧
    ((routing.expected x).2.1 = true ↔ x.failed = true ∧ x.returnImpossible = true ∧ x.letter = false) ∧
    ((routing.expected x).2.2 = true ↔ x.failed = true ∧ x.returnImpossible = true ∧ x.route = .inbound) := by
  simp [routing, and_assoc]

theorem inbound_overlap :
    routing.expected ⟨true, true, true, .inbound⟩ = (true, false, true) ∧
    routing.expected ⟨true, true, false, .inbound⟩ = (false, true, true) := by decide

@[legal_model] def letterCheck : LegalModel (Parcel → Ymd → Ymd → Bool → Bool → Option Bool) :=
  ⟨{ source := routing.reading.source
     methods := [.literal]
     conclusion := "核对信件类别、严格超过六个月无人认领及所在地邮政管理部门监督。"
     scopeNote := "以确认无法退回日的公历六个月对应日为界，无对应日取月末，不作假日调整。仅核第一项，不决定进境件最终处置权限。"
     externalFacts := ["确认无法退回日期、核查日、持续无人认领及监督事实。"] },
   fun x confirmed today unclaimed supervised =>
     if !today.valid || today.lt confirmed then none
     else (confirmed.addMonthsClamped? 6).map fun last =>
       (routing.expected x).1 && last.lt today && unclaimed && supervised⟩

theorem letter_iff (x : Parcel) (d t : Ymd) (u s : Bool) :
    letterCheck.expected x d t u s = some true ↔
      t.valid = true ∧ t.lt d = false ∧ ∃ last, d.addMonthsClamped? 6 = some last ∧
        x.failed = true ∧ x.returnImpossible = true ∧ x.letter = true ∧
        last.lt t = true ∧ u = true ∧ s = true := by
  cases h : d.addMonthsClamped? 6 <;> simp [letterCheck, h, routing, and_assoc]

theorem invalid_iff (x : Parcel) (d t : Ymd) (u s : Bool) :
    letterCheck.expected x d t u s = none ↔
      t.valid = false ∨ t.lt d = true ∨ d.addMonthsClamped? 6 = none := by
  cases h : d.addMonthsClamped? 6 <;> simp [letterCheck, h] <;> cases v : t.valid <;> simp

theorem letter_negative_iff (x : Parcel) (d t : Ymd) (u s : Bool) :
    letterCheck.expected x d t u s = some false ↔
      t.valid = true ∧ t.lt d = false ∧ ∃ last, d.addMonthsClamped? 6 = some last ∧
        (x.failed = false ∨ x.returnImpossible = false ∨ x.letter = false ∨
        last.lt t = false ∨ u = false ∨ s = false) := by
  cases h : d.addMonthsClamped? 6 <;> simp [letterCheck, h, routing] <;> grind

theorem leap_edges :
    let check := letterCheck.expected ⟨true, true, true, .domestic⟩ ⟨2027,8,31⟩
    check ⟨2028,2,28⟩ true true = some false ∧
    check ⟨2028,2,29⟩ true true = some false ∧
    check ⟨2028,3,1⟩ true true = some true ∧
    check ⟨2028,3,1⟩ true false = some false ∧
    check ⟨2028,3,1⟩ false true = some false ∧
    check ⟨2028,2,30⟩ true true = none := by decide

@[legal_model] def custody : LegalModel (Parcel → Bool → Bool → Bool → Bool → Bool × Bool) :=
  ⟨{ source := ⟨⟨.pending "mot-2023-22" "快递市场管理办法", "2024-03-01", 29, "2"⟩,
        "经营快递业务的企业处理无着快件，不得有下列行为：（一）在保管期限内停止查询服务；（二）保管期限未届满擅自处置；（三）牟取不正当利益；（四）非法扣留应当予以没收或者销毁的物品；（五）法律、行政法规禁止的其他行为。"⟩
     supporting := [⟨⟨⟨.pending "mot-2023-22" "快递市场管理办法", "2024-03-01", 29, "1"⟩,
         "经营快递业务的企业应当按照法律、行政法规处理无法投递又无法退回的快件（以下称无着快件），并建立无着快件的核实、保管和处理制度，将处理情况纳入快递业务经营许可年度报告。"⟩, .relatedProvision, "无着快件的定义。"⟩]
     methods := [.literal]
     conclusion := "无着快件在保管期内停查、期满前擅处分别触发禁令。"
     scopeNote := "仅核前两项，期满不能推出有权处置。"
     externalFacts := ["核查时在保管期限内、停止查询、处置时期限未届满、擅自处置分别认定。"] },
   fun x within stopped beforeExpiry disposed =>
     let both := x.failed && x.returnImpossible
     (both && within && stopped, both && beforeExpiry && disposed)⟩

theorem custody_iff (x : Parcel) (w s b d : Bool) :
    ((custody.expected x w s b d).1 = true ↔
      x.failed = true ∧ x.returnImpossible = true ∧ w = true ∧ s = true) ∧
    ((custody.expected x w s b d).2 = true ↔
      x.failed = true ∧ x.returnImpossible = true ∧ b = true ∧ d = true) := by
  simp [custody, and_assoc]

theorem return_possible (l : Bool) (r : Route) (w s b d : Bool) :
    let x : Parcel := ⟨true, false, l, r⟩
    routing.expected x = (false, false, false) ∧
    custody.expected x w s b d = (false, false) := by
  constructor <;> rfl

theorem custody_independent :
    let x : Parcel := ⟨true, true, false, .domestic⟩
    custody.expected x true true false true = (true, false) ∧
    custody.expected x true false true true = (false, true) := by decide

@[legal_model] structure Incident where
  delay : Bool
  loss : Bool
  damage : Bool
  shortage : Bool

@[legal_model, legal_non_action] inductive Basis where
  | declaredValueAgreement
  | civilLaw
  deriving DecidableEq

@[legal_model] def basis : LegalModel (Incident → Bool → Option Basis) :=
  ⟨{ source := ⟨⟨.pending "moj-1834" "快递暂行条例", "2026-08-15", 28, "1"⟩,
        "快件延误、丢失、损毁或者内件短少的，对保价的快件，应当按照经营快递业务的企业与寄件人约定的保价规则确定赔偿责任；对未保价的快件，依照民事法律的有关规定确定赔偿责任。"⟩
     methods := [.literal]
     conclusion := "有列举事由，按保价状态分流至与寄件人约定的保价规则或民事法律。"
     scopeNote := "不计算金额，不推断约定有效或责任成立。"
     externalFacts := ["四种事由可并存，保价状态须独立核定。"] },
   fun e valued =>
     if e.delay || e.loss || e.damage || e.shortage then
       some (if valued then .declaredValueAgreement else .civilLaw)
     else none⟩

@[legal_model] def targets : LegalModel (Incident → Bool → Bool → Bool → Bool → Bool × Bool) :=
  ⟨{ source := ⟨⟨.pending "moj-1834" "快递暂行条例", "2026-08-15", 20, "3"⟩,
        "用户的合法权益因快件延误、丢失、损毁或者内件短少而受到损害的，用户可以要求该商标、字号或者快递运单所属企业赔偿，也可以要求实际提供快递服务的企业赔偿。"⟩
     supporting := [⟨⟨⟨.pending "moj-1834" "快递暂行条例", "2026-08-15", 20, "1"⟩,
         "两个以上经营快递业务的企业可以使用统一的商标、字号或者快递运单经营快递业务。"⟩, .relatedProvision, "限定统一经营场景。"⟩]
     methods := [.literal]
     conclusion := "在统一标识经营情形，受损用户可向标识所属企业或实际服务企业提出赔偿请求。"
     scopeNote := "逐一核对候选企业的两种身份，不推出连带责任、重复获赔或其他请求权消灭。"
     externalFacts := ["两家以上企业使用统一商标、字号或快递运单，用户合法权益因所列事件受损，候选企业的归属或履约身份。"] },
   fun e shared causalHarm owner provider =>
     let eligible := shared && causalHarm && (e.delay || e.loss || e.damage || e.shortage)
     (eligible && owner, eligible && provider)⟩

theorem basis_cases (e : Incident) (v : Bool) :
    (basis.expected e v = none ↔ e.delay = false ∧ e.loss = false ∧
      e.damage = false ∧ e.shortage = false) ∧
    (basis.expected e v = some .declaredValueAgreement ↔
      (e.delay = true ∨ e.loss = true ∨ e.damage = true ∨ e.shortage = true) ∧ v = true) ∧
    (basis.expected e v = some .civilLaw ↔
      (e.delay = true ∨ e.loss = true ∨ e.damage = true ∨ e.shortage = true) ∧ v = false) := by
  cases v <;> simp [basis, or_assoc] <;> grind

theorem targets_iff (e : Incident) (s h o p : Bool) :
    let harm := s = true ∧ h = true ∧
      (e.delay = true ∨ e.loss = true ∨ e.damage = true ∨ e.shortage = true)
    ((targets.expected e s h o p).1 = true ↔ harm ∧ o = true) ∧
    ((targets.expected e s h o p).2 = true ↔ harm ∧ p = true) := by
  simp [targets, or_assoc, and_assoc]

theorem requests_need_event (e : Incident) (s h o p v : Bool)
    (request : (targets.expected e s h o p).1 = true ∨ (targets.expected e s h o p).2 = true) :
    basis.expected e v ≠ none := by
  rw [(targets_iff e s h o p).1, (targets_iff e s h o p).2] at request
  intro absent
  have := (basis_cases e v).1.mp absent
  grind

theorem shortage_cases :
    let e : Incident := ⟨false, false, false, true⟩
    basis.expected e true = some .declaredValueAgreement ∧
    basis.expected e false = some .civilLaw ∧
    targets.expected e true true true false = (true, false) ∧
    targets.expected e true true false true = (false, true) ∧
    targets.expected e true false true true = (false, false) := by decide

/-- 第二十七条以快件为对象。方向是同一对象的外部属性，进出境与进境两项分别核对。 -/
@[legal_model] def directions : LegalModel (List Route) :=
  ⟨{ source := response.reading.source
     supporting := [⟨routing.reading.source, .relatedProvision, "第二款第三项单列进境快件。"⟩]
     methods := [.systematic]
     conclusion := "同一快件按境内、进境、出境三种事实核对手续与移交条件。"
     scopeNote := "境内指已排除进出境。方向由外部核实，不能由资料空缺推定境内。" },
   [.domestic, .inbound, .outbound]⟩

@[legal_model] def directionTerms : LegalModel.EnumerationMapping directions where
  entries := [("快件", [.domestic, .inbound, .outbound])]

/-- 无法投递也不能退回，已依指示处理但两项手续都没有办。
第一款的手续分界与第二款进境件交海关的分界不同。 -/
theorem direction_checks (r : Route) (letter : Bool) :
    let x : Parcel := ⟨true, true, letter, r⟩
    r ∈ directions.expected ∧
    (response.expected x false true false false = false ↔ r = .inbound ∨ r = .outbound) ∧
    ((routing.expected x).2.2 = true ↔ r = .inbound) := by
  cases r <;> cases letter <;> decide

@[legal_model] def compensationBases : LegalModel (List Basis) :=
  ⟨{ source := basis.reading.source
     methods := [.literal]
     conclusion := "保价与未保价分别指向约定的保价规则与民事法律的有关规定。"
     scopeNote := "仅列赔偿依据，不据此认定损失额或赔偿额。" },
   [.declaredValueAgreement, .civilLaw]⟩

@[legal_model] def compensationTerms : LegalModel.EnumerationMapping compensationBases where
  entries := [("约定的保价规则", [.declaredValueAgreement]), ("民事法律的有关规定", [.civilLaw])]

theorem basis_coverage (b : Basis) :
    b ∈ compensationBases.expected ∧
    ∃ v, basis.expected ⟨true, false, false, false⟩ v = some b := by
  cases b with
  | declaredValueAgreement => exact ⟨by decide, true, rfl⟩
  | civilLaw => exact ⟨by decide, false, rfl⟩

end CnLaw.Semantics.Economic.ExpressDelivery.Service
