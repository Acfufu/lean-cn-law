import CnLaw.Semantics.Social.ElderCare.GuardianshipAndServices

/-!
# 《中华人民共和国老年人权益保障法》第58、59、81条
2018-12-29 第三次修正。每次核对同一老年人出行中的具体服务。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html
-/

namespace CnLaw.Semantics.Social.ElderFamily.TravelBenefits

open CnLaw CnLaw.Organization
open CnLaw.Semantics.Social.ElderCare.GuardianshipAndServices (elder elder_iff)

@[legal_model, legal_non_action] inductive Service where
  | daily
  | transit | road | rail | water | air
  | museum | gallery | science | memorial | library | culture | theatre | sports | park
  | attraction | comparable
  deriving DecidableEq, Repr

@[legal_model] def dailyServices : LegalModel (List Service) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_06_012", "2018-12-29"⟩ (.ordinary 58) "1"
      "提倡与老年人日常生活密切相关的服务行业为老年人提供优先、优惠服务。")
    "提倡同时提供优先、优惠服务。" "本款单独不产生责令改正事由。" [.daily]

@[legal_model] def dailyMap : LegalModel.EnumerationMapping dailyServices :=
  dailyServices.mapSingleExplicit "提倡与老年人日常生活密切相关的服务行业为老年人提供优先、优惠服务" [.daily]

@[norm_projection] def dailyProjection : LegalModel.EnumerationProjection dailyServices :=
  dailyMap.statement .purpose "国家"
    (variants := [(fun s => s.replace "提倡" "应当", none)])

@[legal_model] def carriers : LegalModel (List Service) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_06_012", "2018-12-29"⟩ (.ordinary 58) "2"
      "城市公共交通、公路、铁路、水路和航空客运，应当为老年人提供优待和照顾。")
    "五类客运均须提供优待和照顾。" "不设具体免票或折扣标准。"
    [.transit, .road, .rail, .water, .air]

@[legal_model] def carrierMap : LegalModel.EnumerationMapping carriers :=
  carriers.mapSingleExplicit "城市公共交通、公路、铁路、水路和航空客运，应当为老年人提供优待和照顾"
    [.transit, .road, .rail, .water, .air]

@[norm_projection] def carrierProjection : LegalModel.EnumerationProjection carriers :=
  carrierMap.subject .duty "为老年人提供优待和照顾"
    (decode := carrierMap.decodeWrapped "" "，应当为老年人提供优待和照顾")
    (wrongStatements := ["为老年人提供优待或者照顾"])
    (variants := [(fun s => s.replace "水路和" "", none)])

@[legal_model] def venues : LegalModel (List Service) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_06_012", "2018-12-29"⟩ (.ordinary 59) "1"
      "博物馆、美术馆、科技馆、纪念馆、公共图书馆、文化馆、影剧院、体育场馆、公园、旅游景点等场所，应当对老年人免费或者优惠开放。")
    "免费开放或优惠开放至少落实一种。" "等场所保留开放范围，未列名场所是否纳入须另核。"
    [.museum, .gallery, .science, .memorial, .library, .culture, .theatre, .sports,
     .park, .attraction, .comparable]

@[legal_model] def venueMap : LegalModel.EnumerationMapping venues :=
  venues.mapSingleExplicit
    "博物馆、美术馆、科技馆、纪念馆、公共图书馆、文化馆、影剧院、体育场馆、公园、旅游景点等场所，应当对老年人免费或者优惠开放"
    [.museum, .gallery, .science, .memorial, .library, .culture, .theatre, .sports,
     .park, .attraction, .comparable]

@[norm_projection] def venueProjection : LegalModel.EnumerationProjection venues :=
  venueMap.subject .duty "对老年人免费或者优惠开放"
    (decode := venueMap.decodeWrapped "" "，应当对老年人免费或者优惠开放")
    (wrongStatements := ["对老年人免费开放"])
    (variants := [(fun s => s.replace "等场所" "场所", none)])

/-- 每项按具体身份核实。兼营时分别列项，未列名场所用 comparable 并核实适用性。 -/
@[legal_model] structure Visit where
  service : Service
  applicable : FactStatus
  /-- 日常服务优先、客运优待或场所免费开放。 -/
  first : FactStatus
  /-- 日常服务优惠、客运照顾或场所优惠开放。 -/
  second : FactStatus

@[legal_model] def encouragementGap : LegalModel (Visit → FactStatus) :=
  ⟨dailyServices.reading, fun v =>
    if v.service ∈ dailyServices.expected then
      v.applicable.and (v.first.and v.second).not
    else .negated⟩

@[legal_model] def transportGap : LegalModel (Visit → FactStatus) :=
  ⟨carriers.reading, fun v =>
    if v.service ∈ carriers.expected then
      v.applicable.and (v.first.and v.second).not
    else .negated⟩

@[legal_model] def admissionGap : LegalModel (Visit → FactStatus) :=
  ⟨venues.reading, fun v =>
    if v.service ∈ venues.expected then
      v.applicable.and (v.first.or v.second).not
    else .negated⟩

/-- 只判断列入核对的服务中是否存在应由有关主管部门责令改正的事由。 -/
@[legal_model] def correction : LegalModel (Option Nat → FactStatus → List Visit → FactStatus) :=
  LegalModel.literal
    (LawSource.SourceText.inEdition ⟨"cn_06_012", "2018-12-29"⟩ (.ordinary 81) "1"
      "不按规定履行优待老年人义务的，由有关主管部门责令改正。")
    "任一客运或场所优待义务未按规定履行即有改正事由。"
    "仅查所列服务，不排除其他义务。提倡性规定不独立触发。"
    (fun age citizen visits => (elder.expected age citizen).and
      (FactStatus.any (visits.map fun v => (transportGap.expected v).or (admissionGap.expected v))))
    (methods := [.literal, .systematic])
    (supporting := [elder.asRelatedSupport "老年人定义。", dailyServices.asRelatedSupport "区分倡导。",
      carriers.asRelatedSupport "客运的并列义务。", venues.asRelatedSupport "开放方式可选择。"])
    (externalFacts := ["周岁、公民身份、服务归类与适用性、各项履行的认定。"])

@[legal_model, legal_non_action] inductive Remedy where
  | orderCorrection
  deriving DecidableEq

@[legal_model] def orders : LegalModel (List Remedy) :=
  ⟨correction.reading, [.orderCorrection]⟩

@[legal_model] def orderMap : LegalModel.EnumerationMapping orders :=
  orders.mapSingleExplicit "不按规定履行优待老年人义务的，由有关主管部门责令改正" [.orderCorrection]

@[norm_projection] def orderProjection : LegalModel.EnumerationProjection orders :=
  orderMap.statement .duty "有关主管部门"
    (decode := orderMap.decodeWrapped "不按规定履行优待老年人义务的，由有关主管部门")
    (prerequisites := ["不按规定履行优待老年人义务"])
    (wrongActors := ["人民法院"])

theorem daily_gap (s : Service) (a p d : FactStatus) :
    encouragementGap.expected ⟨s,a,p,d⟩ =
      if s = .daily then a.and (p.not.or d.not) else .negated := by
  cases s <;> try rfl
  cases p <;> cases d <;> rfl

theorem transport_gap (s : Service) (a p c : FactStatus) :
    transportGap.expected ⟨s,a,p,c⟩ =
      if s ∈ [Service.transit, .road, .rail, .water, .air]
      then a.and (p.not.or c.not) else .negated := by
  cases s <;> try rfl
  all_goals cases p <;> cases c <;> rfl

theorem admission_gap (s : Service) (a f d : FactStatus) :
    admissionGap.expected ⟨s,a,f,d⟩ =
      if s ∈ [Service.museum, .gallery, .science, .memorial, .library, .culture,
        .theatre, .sports, .park, .attraction, .comparable]
      then a.and (f.not.and d.not) else .negated := by
  cases s <;> try rfl
  all_goals cases f <;> cases d <;> rfl

theorem correction_iff (age : Option Nat) (c : FactStatus) (xs : List Visit) :
    correction.expected age c xs = .established ↔
      (c = .established ∧ ∃ n, age = some n ∧ 60 ≤ n) ∧
      ∃ v ∈ xs, v.applicable = .established ∧
        ((v.service ∈ carriers.expected ∧ (v.first = .negated ∨ v.second = .negated)) ∨
         (v.service ∈ venues.expected ∧ v.first = .negated ∧ v.second = .negated)) := by
  simp only [correction, LegalModel.literal, FactStatus.and_eq_established_iff, elder_iff,
    FactStatus.any_eq_established_iff, List.mem_map, transportGap, admissionGap]
  constructor
  · rintro ⟨e, y, ⟨v,h,rfl⟩, hy⟩
    refine ⟨e,v,h,?_⟩
    split at hy <;> split at hy <;>
      simp_all only [FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
        FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff,
        FactStatus.or_eq_negated_iff, reduceCtorEq, false_or, or_false, true_and] <;> grind
  · rintro ⟨e,v,h,hv⟩
    refine ⟨e,_,⟨v,h,rfl⟩,?_⟩
    split <;> split <;>
      simp only [FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
        FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff,
        FactStatus.or_eq_negated_iff] <;> grind

theorem correction_excluded (age : Option Nat) (c : FactStatus) (xs : List Visit) :
    correction.expected age c xs = .negated ↔
      elder.expected age c = .negated ∨
      ∀ v ∈ xs, transportGap.expected v = .negated ∧ admissionGap.expected v = .negated := by
  simp [correction, LegalModel.literal, FactStatus.and_eq_negated_iff, FactStatus.any_eq_negated_iff,
    FactStatus.or_eq_negated_iff]

theorem correction_pending (age : Option Nat) (c : FactStatus) (xs : List Visit) :
    correction.expected age c xs = .undetermined ↔
      ¬ (elder.expected age c = .established ∧
        ∃ v ∈ xs, transportGap.expected v = .established ∨ admissionGap.expected v = .established) ∧
      ¬ (elder.expected age c = .negated ∨
        ∀ v ∈ xs, transportGap.expected v = .negated ∧ admissionGap.expected v = .negated) := by
  rw [FactStatus.eq_undetermined_iff_not_established_and_not_negated]
  simp [correction, LegalModel.literal, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.any_eq_established_iff, FactStatus.any_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem advocacy_alone (age : Option Nat) (c a p d : FactStatus) (xs : List Visit) :
    correction.expected age c (⟨.daily,a,p,d⟩ :: xs) = correction.expected age c xs := by
  simp [correction, FactStatus.any, transportGap, admissionGap, carriers, venues,
    LegalModel.literal, FactStatus.negated_or]

example : correction.expected (some 60) .established
    [⟨.rail,.established,.undetermined,.negated⟩,
     ⟨.comparable,.undetermined,.negated,.negated⟩] = .established := by decide

example : correction.expected (some 59) .established
    [⟨.rail,.established,.undetermined,.negated⟩] = .negated := by decide

example : correction.expected none .established
    [⟨.park,.established,.undetermined,.established⟩] = .negated := by decide

example : correction.expected (some 60) .established
    [⟨.comparable,.undetermined,.negated,.negated⟩] = .undetermined := by decide

example : correction.expected (some 60) .established
    [⟨.park,.established,.negated,.undetermined⟩] = .undetermined := by decide

theorem rail_refusal_threshold (n : Nat) (p : FactStatus) (xs : List Visit) :
    correction.expected (some n) .established (⟨.rail,.established,p,.negated⟩ :: xs) =
      if 60 ≤ n then .established else .negated := by
  have h : transportGap.expected ⟨.rail,.established,p,.negated⟩ = .established := by
    cases p <;> rfl
  by_cases hn : 60 ≤ n <;>
    simp [correction, LegalModel.literal, FactStatus.any, h, FactStatus.established_or,
      elder, FactStatus.ofBool, hn, FactStatus.established_and, FactStatus.and_established]

theorem discount_suffices (age : Option Nat) (c a f : FactStatus) (xs : List Visit) :
    correction.expected age c (⟨.park,a,f,.established⟩ :: xs) = correction.expected age c xs := by
  have h : admissionGap.expected ⟨.park,a,f,.established⟩ = .negated := by
    cases a <;> cases f <;> rfl
  have t : transportGap.expected ⟨.park,a,f,.established⟩ = .negated := by rfl
  simp [correction, LegalModel.literal, FactStatus.any, h, t, FactStatus.negated_or]

end CnLaw.Semantics.Social.ElderFamily.TravelBenefits
