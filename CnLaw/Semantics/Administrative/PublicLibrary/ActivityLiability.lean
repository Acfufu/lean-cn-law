import CnLaw.Semantics.Administrative.PublicLibrary.ReaderRights

/-!
# 《中华人民共和国公共图书馆法》第37、49条与第50条第一款第三项

https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202012/t20201204_905426.html
2018-10-26 修正版。逐事件、逐人核对。每条路径的否定仅排除该项依据。
-/

namespace CnLaw.Semantics.PublicLibrary.ActivityLiability
open CnLaw CnLaw.Organization

@[legal_source] def supply : LawSource.SourceText :=
  .inEdition ⟨"cn_04_067", "2018-10-26"⟩ (.ordinary 37) "1"
    "公共图书馆向社会公众提供文献信息，应当遵守有关法律、行政法规的规定，不得向未成年人提供内容不适宜的文献信息。"

@[legal_source] def activities : LawSource.SourceText :=
  .inEdition ⟨"cn_04_067", "2018-10-26"⟩ (.ordinary 37) "2"
    "公共图书馆不得从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益和其他违反法律法规的活动。"

@[legal_source] def sanctions : LawSource.SourceText :=
  .inEdition ⟨"cn_04_067", "2018-10-26"⟩ (.ordinary 49) "1"
    "公共图书馆从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益活动的，由文化主管部门责令改正，没收违法所得；情节严重的，可以责令停业整顿、关闭；对直接负责的主管人员和其他直接责任人员依法追究法律责任。"

/-- 同一文献信息和接受对象。未提供时，不能单凭内容类别归责。 -/
@[legal_model] structure Delivery where
  provided : FactStatus
  toPublic : FactStatus
  contraryToLawOrAdminRegulation : FactStatus
  minor : FactStatus
  unsuitable : FactStatus

/-- 审查停业整顿、关闭的裁量空间，不预测实际决定。 -/
@[legal_model, legal_non_action] inductive Discretion where
  | unavailable
  | unresolved
  | maySuspendOrClose
  deriving DecidableEq, Repr

attribute [legal_auxiliary "基础行为或情节严重已排除时的否定结果，条文未列为措施"] Discretion.unavailable
attribute [legal_auxiliary "加重条件待核的证据状态，条文未列为措施"] Discretion.unresolved

@[legal_model] def seriousPower : LegalModel (List Discretion) :=
  sanctions.literalModel "情节严重时可以责令停业整顿、关闭。"
    "第49条的加重规定只授予裁量权，不推定实际采取措施。" [.maySuspendOrClose]

@[legal_model] def seriousPowerMap : LegalModel.EnumerationMapping seriousPower :=
  seriousPower.mapSingleExplicit "情节严重的，可以责令停业整顿、关闭" [.maySuspendOrClose]

/-- 文化主管部门的改正和没收入口共用法定触发条件。没收对象限违法所得。 -/
@[legal_model] structure Review where
  breach : FactStatus
  correctionAndConfiscation : FactStatus
  escalation : Discretion
  directLiability : FactStatus

@[legal_model] def content : LegalModel (Delivery → FactStatus → Review) :=
  ⟨{ source := supply
     methods := [.literal, .systematic]
     supporting := [
       ⟨ReaderRights.art50Para1ItemsModel.reading.source, .relatedProvision, "第五十条第一款第三项分别列出两种提供行为。"⟩,
       ⟨ReaderRights.art50Para3Model.reading.source, .relatedProvision, "第三款另核直接责任。"⟩]
     conclusion := "两种提供行为任一成立即进入责令改正、没收违法所得路径。"
     scopeNote := "只查馆方提供。第五十条第一款第三项本身不授予停业整顿、关闭权限。"
     externalFacts := ["是否提供、面向公众、违反有关法律或行政法规、未成年、内容不适宜、直接责任身份。"] },
   fun d direct =>
     let violation := d.provided.and
       ((d.toPublic.and d.contraryToLawOrAdminRegulation).or (d.minor.and d.unsuitable))
     ⟨violation, violation, .unavailable, violation.and direct⟩⟩

/-- “在馆内”是否同时限制本馆自行从事。 -/
@[legal_model, legal_non_action] inductive LocationReading where
  | thirdPartyOnly
  | both
  deriving DecidableEq

attribute [legal_auxiliary "只让地点修饰他人活动的句法读法，用于比较馆外自办情形，条文未列举读法"]
  LocationReading.thirdPartyOnly
attribute [legal_auxiliary "让地点同时修饰自办活动的句法读法，用于同案对照，条文未列举读法"]
  LocationReading.both

/-- 自行从事和允许他人可以并存。单有他人活动不推定馆方允许。 -/
@[legal_model] structure Event where
  own : FactStatus
  allowedOthers : FactStatus
  inside : FactStatus
  nationalSecurity : FactStatus
  publicInterest : FactStatus
  otherIllegality : FactStatus

@[legal_model] def venue :
    LegalModel (LocationReading → Event → FactStatus → FactStatus → Review) :=
  ⟨{ source := sanctions
     methods := [.literal, .systematic]
     supporting := [⟨activities, .relatedProvision, "第三十七条第二款还包括其他违反法律法规的活动。"⟩]
     conclusion := "只有两类明列危害进入第四十九条。严重性控制加重裁量，直接责任另查。"
     scopeNote := "两条均比较在馆内只限他人活动和同时限制自办活动的读法。其他违法是否另受处理不在本路径判定。"
     externalFacts := ["馆方行为、地点、危害类型、其他违法、情节严重、直接负责的主管人员或其他直接责任人员身份。"] },
   fun reading e serious direct =>
     let own := match reading with
       | .thirdPartyOnly => e.own
       | .both => e.own.and e.inside
     let attributed := own.or (e.allowedOthers.and e.inside)
     let named := e.nationalSecurity.or e.publicInterest
     let base := attributed.and named
     let power := match base.and serious with
       | .negated => Discretion.unavailable
       | .undetermined => .unresolved
       | .established => .maySuspendOrClose
     ⟨attributed.and (named.or e.otherIllegality), base, power, base.and direct⟩⟩

theorem content_iff (d : Delivery) (p : FactStatus) :
    (content.expected d p).correctionAndConfiscation = .established ↔
      d.provided = .established ∧
      ((d.toPublic = .established ∧ d.contraryToLawOrAdminRegulation = .established) ∨
       (d.minor = .established ∧ d.unsuitable = .established)) := by
  simp only [content, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 第37条第一款两条路径均排除或未提供，才明确排除本项处理。 -/
theorem content_review (d : Delivery) (p : FactStatus) :
    let x := content.expected d p
    (x.correctionAndConfiscation = .negated ↔ d.provided = .negated ∨
      ((d.toPublic = .negated ∨ d.contraryToLawOrAdminRegulation = .negated) ∧
       (d.minor = .negated ∨ d.unsuitable = .negated))) ∧
    x.breach = x.correctionAndConfiscation ∧
    x.directLiability = x.correctionAndConfiscation.and p ∧
    x.escalation = .unavailable := by
  simp [content, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem minor_route (pub law p : FactStatus) :
    let r := content.expected ⟨.established, pub, law, .established, .established⟩ p
    r.correctionAndConfiscation = .established ∧ r.directLiability = p ∧
      r.escalation = .unavailable := by
  simp [content, FactStatus.or_established, FactStatus.established_and]

theorem no_delivery (d : Delivery) (p : FactStatus) :
    (content.expected {d with provided := .negated} p).directLiability = .negated ∧
    (content.expected {d with provided := .negated} p).breach = .negated := by
  simp [content, FactStatus.negated_and]

/-- 公众提供的违法性已否定时，受领人身份待定仍会改变第三项结论。 -/
theorem minor_pending (pub : FactStatus) :
    let x := content.expected ⟨.established, pub, .negated, .undetermined, .established⟩
      .established
    x.breach = .undetermined ∧ x.directLiability = .undetermined := by
  cases pub <;> decide

theorem public_route (age fit : FactStatus) :
    let x := content.expected ⟨.established, .established, .established, age, fit⟩ .negated
    x.breach = .established ∧ x.directLiability = .negated ∧
      x.escalation = .unavailable := by
  cases age <;> cases fit <;> decide

/-- 仅提供事实待查，不能因存在不适宜内容而推定已向未成年人提供。 -/
example (p : FactStatus) :
    let x := content.expected ⟨.undetermined, .negated, .negated, .established, .established⟩ p
    x.breach = .undetermined ∧ x.correctionAndConfiscation = .undetermined ∧
      x.escalation = .unavailable ∧ x.directLiability = FactStatus.undetermined.and p := by
  cases p <;> decide

theorem base_iff (r : LocationReading) (e : Event) (s p : FactStatus) :
    (venue.expected r e s p).correctionAndConfiscation = .established ↔
      ((e.own = .established ∧ (r = .thirdPartyOnly ∨ e.inside = .established)) ∨
       (e.allowedOthers = .established ∧ e.inside = .established)) ∧
      (e.nationalSecurity = .established ∨ e.publicInterest = .established) := by
  cases r <;> simp [venue, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 两条行为路径均排除，或两类明列危害均排除。其余待核事实不作否定。 -/
theorem base_negated_iff (r : LocationReading) (e : Event) (s p : FactStatus) :
    (venue.expected r e s p).correctionAndConfiscation = .negated ↔
      ((e.own = .negated ∨ (r = .both ∧ e.inside = .negated)) ∧
       (e.allowedOthers = .negated ∨ e.inside = .negated)) ∨
      (e.nationalSecurity = .negated ∧ e.publicInterest = .negated) := by
  cases r <;> simp [venue, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第37条第二款比第49条多列其他违法活动，单独核对禁令的成立与排除。 -/
theorem ban_conditions (r : LocationReading) (e : Event) (s p : FactStatus) :
    let x := venue.expected r e s p
    (x.breach = .established ↔
      ((e.own = .established ∧ (r = .thirdPartyOnly ∨ e.inside = .established)) ∨
       (e.allowedOthers = .established ∧ e.inside = .established)) ∧
      ((e.nationalSecurity = .established ∨ e.publicInterest = .established) ∨
       e.otherIllegality = .established)) ∧
    (x.breach = .negated ↔
      ((e.own = .negated ∨ (r = .both ∧ e.inside = .negated)) ∧
       (e.allowedOthers = .negated ∨ e.inside = .negated)) ∨
      ((e.nationalSecurity = .negated ∧ e.publicInterest = .negated) ∧
       e.otherIllegality = .negated)) := by
  cases r <;> simp [venue, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem discretion_iff (r : LocationReading) (e : Event) (s p : FactStatus) :
    let x := venue.expected r e s p
    x.escalation = .maySuspendOrClose ↔
      x.correctionAndConfiscation = .established ∧ s = .established := by
  simp only [venue, ← FactStatus.and_eq_established_iff]
  split <;> simp_all

theorem unavailable_iff (r : LocationReading) (e : Event) (s p : FactStatus) :
    let x := venue.expected r e s p
    x.escalation = .unavailable ↔
      x.correctionAndConfiscation = .negated ∨ s = .negated := by
  simp only [venue, ← FactStatus.and_eq_negated_iff]
  split <;> simp_all

theorem direct_iff (r : LocationReading) (e : Event) (s p : FactStatus) :
    (venue.expected r e s p).directLiability = .established ↔
      (venue.expected r e s p).correctionAndConfiscation = .established ∧ p = .established :=
  FactStatus.and_eq_established_iff _ _

theorem direct_negated_iff (r : LocationReading) (e : Event) (s p : FactStatus) :
    let x := venue.expected r e s p
    x.directLiability = .negated ↔ x.correctionAndConfiscation = .negated ∨ p = .negated :=
  FactStatus.and_eq_negated_iff _ _

/-- 同场活动已确认其他违法且情节严重，只变动危害国家安全这一项。 -/
theorem security_cases (r : LocationReading) (security : FactStatus) :
    let x := venue.expected r ⟨.negated, .established, .established,
      security, .negated, .established⟩ .established .established
    x.breach = .established ∧ x.correctionAndConfiscation = security ∧
      x.directLiability = security ∧
      x.escalation = (match security with
        | .established => Discretion.maySuspendOrClose
        | .undetermined => .unresolved
        | .negated => .unavailable) := by
  cases r <;> cases security <;> decide

theorem other_only (r : LocationReading) (s p : FactStatus) :
    let x := venue.expected r ⟨.negated, .established, .established,
      .negated, .negated, .established⟩ s p
    x.breach = .established ∧ x.correctionAndConfiscation = .negated ∧
      x.escalation = .unavailable ∧ x.directLiability = .negated := by
  cases r <;> cases s <;> cases p <;> decide

theorem outside_readings (a o : FactStatus) :
    let e : Event := ⟨.established, a, .negated, .established, .negated, o⟩
    (venue.expected .thirdPartyOnly e .established .negated).escalation = .maySuspendOrClose ∧
    (venue.expected .both e .established .negated).breach = .negated := by
  cases a <;> cases o <;> decide

theorem permission_pending (r : LocationReading) (o : FactStatus) :
    let x := venue.expected r ⟨.negated, .undetermined, .established,
      .negated, .established, o⟩ .established .negated
    x.correctionAndConfiscation = .undetermined ∧ x.escalation = .unresolved ∧
      x.directLiability = .negated := by
  cases r <;> cases o <;> decide

theorem seriousness_pending (r : LocationReading) (p : FactStatus) :
    let x := venue.expected r ⟨.negated, .established, .established,
      .negated, .established, .undetermined⟩ .undetermined p
    x.correctionAndConfiscation = .established ∧ x.escalation = .unresolved ∧
      x.directLiability = p := by
  cases r <;> cases p <;> decide

theorem base_implies_breach (r : LocationReading) (e : Event) (s p : FactStatus)
    (h : (venue.expected r e s p).correctionAndConfiscation = .established) :
    (venue.expected r e s p).breach = .established := by
  simp only [venue, FactStatus.and_eq_established_iff] at h ⊢
  exact ⟨h.1, (FactStatus.or_eq_established_iff _ _).2 (.inl h.2)⟩

theorem outside_others (r : LocationReading) (e : Event) (s p : FactStatus) :
    let x := venue.expected r {e with own := .negated, inside := .negated} s p
    x.breach = .negated ∧ x.escalation = .unavailable := by
  cases r <;> simp only [venue, FactStatus.and_negated, FactStatus.negated_and,
    FactStatus.negated_or] <;> decide

theorem serious_inside (r : LocationReading) (other p : FactStatus) :
    let x := venue.expected r ⟨.negated, .established, .established,
      .established, .undetermined, other⟩ .established p
    x.escalation = .maySuspendOrClose ∧ x.directLiability = p := by
  cases r <;> cases other <;> cases p <;> decide

/-- 其他违法已确定时，明列危害待查仍会影响第49条，不影响第37条禁令。 -/
example (r : LocationReading) :
    let x := venue.expected r ⟨.negated, .established, .established,
      .negated, .undetermined, .established⟩ .established .established
    x.breach = .established ∧ x.correctionAndConfiscation = .undetermined ∧
      x.escalation = .unresolved ∧ x.directLiability = .undetermined := by
  cases r <;> decide

/-! 第37条第1款的两条记录各自绑定原文。第49条的严重情节只在后果内出现。 -/

@[legal_model, legal_non_action] inductive Clause where
  | publicDuty
  | minorProtection
  | activityBan
  | basicSanction
  | seriousDiscretion
  | directResponsibility
  deriving DecidableEq, Repr

@[legal_model] def publicModel : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_067", "2018-10-26"⟩ (.ordinary 37) "1"
    "公共图书馆向社会公众提供文献信息，应当遵守有关法律、行政法规的规定").literalModel
    "向社会公众提供文献信息的守法义务。" "第37条第一款前段。" [.publicDuty]
@[legal_model] def publicMap : LegalModel.EnumerationMapping publicModel :=
  publicModel.mapSingleExplicit
    "公共图书馆向社会公众提供文献信息，应当遵守有关法律、行政法规的规定" [.publicDuty]
@[norm_projection] def publicProjection : LegalModel.EnumerationProjection publicModel :=
  publicMap.statement .duty "公共图书馆"
    (decode := publicMap.decodeExact
      "向社会公众提供文献信息应当遵守有关法律、行政法规的规定"
      "公共图书馆向社会公众提供文献信息，应当遵守有关法律、行政法规的规定")
    (prerequisites := ["向社会公众提供文献信息"])
    (variants := [(fun t => t.replace "应当" "可以", none)])
    (wrongActors := ["其他组织、个人"])

@[legal_model] def minorModel : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_067", "2018-10-26"⟩ (.ordinary 37) "1"
    "不得向未成年人提供内容不适宜的文献信息。").literalModel
    "向未成年人提供不适宜内容的禁令。" "第37条第一款后段。" [.minorProtection]
@[legal_model] def minorMap : LegalModel.EnumerationMapping minorModel :=
  minorModel.mapSingleExplicit "不得向未成年人提供内容不适宜的文献信息" [.minorProtection]
@[norm_projection] def minorProjection : LegalModel.EnumerationProjection minorModel :=
  minorMap.statement .prohibition "公共图书馆"
    (variants := [(fun t => t.replace "未成年人" "成年人", none)])
    (wrongActors := ["其他组织、个人"])

@[legal_model] def banModel : LegalModel (List Clause) :=
  activities.literalModel "馆方自行从事或允许他人在馆内从事的活动禁令。"
    "第37条第二款三类活动。" [.activityBan]
@[legal_model] def banMap : LegalModel.EnumerationMapping banModel :=
  banModel.mapSingleExplicit
    "公共图书馆不得从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益和其他违反法律法规的活动"
    [.activityBan]
@[norm_projection] def banProjection : LegalModel.EnumerationProjection banModel :=
  banMap.statement .prohibition "公共图书馆"
    (decode := banMap.decodeExact
      "不得从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益和其他违反法律法规的活动"
      "公共图书馆不得从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益和其他违反法律法规的活动")
    (variants := [(fun t => t.replace "和其他违反法律法规" "", none)])
    (wrongActors := ["其他组织、个人"])

@[legal_model] def penaltyModel : LegalModel (List Clause) :=
  venue.reading.source.literalModel "两类危害活动的处理、严重时的裁量和直接责任。"
    "第49条全款。" [.basicSanction, .seriousDiscretion, .directResponsibility]
@[legal_model] def penaltyMap : LegalModel.EnumerationMapping penaltyModel :=
  penaltyModel.mapSingleExplicit
    "公共图书馆从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益活动的，由文化主管部门责令改正，没收违法所得；情节严重的，可以责令停业整顿、关闭；对直接负责的主管人员和其他直接责任人员依法追究法律责任"
    [.basicSanction, .seriousDiscretion, .directResponsibility]
@[norm_projection] def penaltyProjection : LegalModel.EnumerationProjection penaltyModel :=
  penaltyMap.statement .penalty "公共图书馆"
    (decode := penaltyMap.decodeExact
      "由文化主管部门责令改正，没收违法所得；情节严重的，可以责令停业整顿、关闭；对直接负责的主管人员和其他直接责任人员依法追究法律责任"
      "公共图书馆从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益活动的，由文化主管部门责令改正，没收违法所得；情节严重的，可以责令停业整顿、关闭；对直接负责的主管人员和其他直接责任人员依法追究法律责任")
    (prerequisites := ["公共图书馆从事或者允许其他组织、个人在馆内从事危害国家安全、损害社会公共利益活动"])
    (variants := [(fun t => t.replace "可以" "应当", none)])
    (wrongActors := ["其他组织、个人"])

end CnLaw.Semantics.PublicLibrary.ActivityLiability
