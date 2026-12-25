import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Ecology.WaterLaw.DisputesAndSupervision

/-!
# 《中华人民共和国水法》第56至58条  水事纠纷处理

采用 cn_07_007 的 2016-07-02 修正文本。法源为生态环境部公布的
https://www.mee.gov.cn/ywgz/fgbz/fl/201610/t20161008_365107.shtml 。
主席令第八十八号 https://www.court.gov.cn/zixun/xiangqing/516381.html
公布的修订文本自 2027-03-22 施行。跨期适用、境内适用范围及第78、80、81条的
条约保留、海水和防洪转致另核。仅处理已确定适用本版的水事纠纷。

各项分别询问本条的义务、权限、救济依据或禁令违反。否定只排除该项依据。
裁决与临时措施均按相应机关就本纠纷作出者输入。执行和服从只评价有关各方
或当事人，不推定已实际履行，不评价强制执行程序或第75条处分。
-/

namespace CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Ecology.WaterLaw.DisputesAndSupervision

/-- 分量标识区分主体与规范效果。联合句的抽取关系只标出权限，不能替代义务人审查。 -/
@[legal_model, legal_non_action] inductive Position where
  | regionalDuty | superiorJurisdiction | partiesBound | regionalBreach
  | privateDuty | mediationAvailable | directSuit | subsequentSuit | privateBreach
  | interimPower | partiesMustObey
  deriving DecidableEq, Repr

@[legal_model] def regionalTalk : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 56) "1"
    "不同行政区域之间发生水事纠纷的，应当协商处理；").literalModel
    "跨行政区域各方负协商处理义务。"
    "仅限不同行政区域之间的水事纠纷。" [.regionalDuty]

@[legal_model] def regionalTalkTerms : LegalModel.EnumerationMapping regionalTalk :=
  regionalTalk.mapSingleExplicit "不同行政区域之间发生水事纠纷的，应当协商处理；"
    [.regionalDuty]

@[norm_projection] def regionalTalkProjection : LegalModel.EnumerationProjection regionalTalk :=
  regionalTalkTerms.statement .duty "不同行政区域之间发生水事纠纷的各方"
    (decode := regionalTalkTerms.decodeExact "协商处理"
      "不同行政区域之间发生水事纠纷的，应当协商处理；")
    (prerequisites := ["不同行政区域之间发生水事纠纷"])

@[legal_model] def ruling : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 56) "1"
    "协商不成的，由上一级人民政府裁决，有关各方必须遵照执行。").literalModel
    "协商不成由上一级人民政府裁决，有关各方须遵照执行。"
    "前句限定纠纷类型。作出裁决前尚无该裁决的执行义务。" [.superiorJurisdiction, .partiesBound]

@[legal_model] def rulingTerms : LegalModel.EnumerationMapping ruling :=
  ruling.mapSingleExplicit "协商不成的，由上一级人民政府裁决，有关各方必须遵照执行。"
    [.superiorJurisdiction, .partiesBound]

@[norm_projection] def rulingProjection : LegalModel.EnumerationProjection ruling :=
  rulingTerms.statement .authority "上一级人民政府"
    (decode := rulingTerms.decodeExact "裁决水事纠纷"
      "协商不成的，由上一级人民政府裁决，有关各方必须遵照执行。")
    (prerequisites := ["协商不成"])

@[legal_model] def regionalFreeze : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 56) "1"
    "在水事纠纷解决前，未经各方达成协议或者共同的上一级人民政府批准，在行政区域交界线两侧一定范围内，任何一方不得修建排水、阻水、取水和截（蓄）水工程，不得单方面改变水的现状。").literalModel
    "未决且无各方协议和共同上一级政府批准时，核对列举工程及单方改水两种禁止行为。"
    "交界线两侧一定范围的认定及其对改水的适用另核。" [.regionalBreach]

@[legal_model] def regionalFreezeTerms : LegalModel.EnumerationMapping regionalFreeze :=
  regionalFreeze.mapSingleExplicit "在水事纠纷解决前，未经各方达成协议或者共同的上一级人民政府批准，在行政区域交界线两侧一定范围内，任何一方不得修建排水、阻水、取水和截（蓄）水工程，不得单方面改变水的现状。"
    [.regionalBreach]

@[norm_projection] def regionalFreezeProjection : LegalModel.EnumerationProjection regionalFreeze :=
  regionalFreezeTerms.statement .prohibition "任何一方"
    (decode := regionalFreezeTerms.decodeExact "修建排水、阻水、取水和截（蓄）水工程，单方面改变水的现状"
      "在水事纠纷解决前，未经各方达成协议或者共同的上一级人民政府批准，在行政区域交界线两侧一定范围内，任何一方不得修建排水、阻水、取水和截（蓄）水工程，不得单方面改变水的现状。")
    (prerequisites := ["水事纠纷解决前", "未经各方达成协议或者共同的上一级人民政府批准"])
    (territorialScope := some "在行政区域交界线两侧一定范围内")
    (proceduralTiming := some "水事纠纷解决前")

@[legal_model] def privateTalk : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 57) "1"
    "单位之间、个人之间、单位与个人之间发生的水事纠纷，应当协商解决；").literalModel
    "单位之间、个人之间、单位与个人之间应协商解决。"
    "适用于所列三类主体组合。" [.privateDuty]

@[legal_model] def privateTalkTerms : LegalModel.EnumerationMapping privateTalk :=
  privateTalk.mapSingleExplicit "单位之间、个人之间、单位与个人之间发生的水事纠纷，应当协商解决；"
    [.privateDuty]

@[norm_projection] def privateTalkProjection : LegalModel.EnumerationProjection privateTalk :=
  privateTalkTerms.statement .duty "发生水事纠纷的单位之间、个人之间、单位与个人之间"
    (decode := privateTalkTerms.decodeExact "协商解决"
      "单位之间、个人之间、单位与个人之间发生的水事纠纷，应当协商解决；")
    (prerequisites := ["发生水事纠纷"])

@[legal_model] def alternatives : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 57) "1"
    "当事人不愿协商或者协商不成的，可以申请县级以上地方人民政府或者其授权的部门调解，也可以直接向人民法院提起民事诉讼。").literalModel
    "不愿协商或协商不成即可申请指定机关调解，也可以直接提起民事诉讼。"
    "调解机关限县级以上地方人民政府或其授权部门。" [.mediationAvailable, .directSuit]

@[legal_model] def alternativesTerms : LegalModel.EnumerationMapping alternatives :=
  alternatives.mapSingleExplicit "当事人不愿协商或者协商不成的，可以申请县级以上地方人民政府或者其授权的部门调解，也可以直接向人民法院提起民事诉讼。"
    [.mediationAvailable, .directSuit]

@[norm_projection] def alternativesProjection : LegalModel.EnumerationProjection alternatives :=
  alternativesTerms.statement .permission "水事纠纷当事人"
    (decode := alternativesTerms.decodeExact "申请县级以上地方人民政府或者其授权的部门调解，或者直接向人民法院提起民事诉讼"
      "当事人不愿协商或者协商不成的，可以申请县级以上地方人民政府或者其授权的部门调解，也可以直接向人民法院提起民事诉讼。")
    (prerequisites := ["当事人不愿协商或者协商不成"])
    (variants := [(fun _ => "申请县级以上地方人民政府或者其授权的部门调解", none)])

@[legal_model] def failedMediation : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 57) "1"
    "县级以上地方人民政府或者其授权的部门调解不成的，当事人可以向人民法院提起民事诉讼。").literalModel
    "法定机关调解不成另有民事起诉依据。"
    "抽取条件只写调解不成，须核定县级以上地方人民政府或其授权部门身份。" [.subsequentSuit]

@[legal_model] def failedMediationTerms : LegalModel.EnumerationMapping failedMediation :=
  failedMediation.mapSingleExplicit "县级以上地方人民政府或者其授权的部门调解不成的，当事人可以向人民法院提起民事诉讼。"
    [.subsequentSuit]

@[norm_projection] def failedMediationProjection : LegalModel.EnumerationProjection failedMediation :=
  failedMediationTerms.statement .permission "水事纠纷当事人"
    (decode := failedMediationTerms.decodeExact "向人民法院提起民事诉讼"
      "县级以上地方人民政府或者其授权的部门调解不成的，当事人可以向人民法院提起民事诉讼。")
    (prerequisites := ["调解不成"])

@[legal_model] def privateFreeze : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 57) "2"
    "在水事纠纷解决前，当事人不得单方面改变现状。").literalModel
    "纠纷解决前当事人不得单方面改变现状。"
    "承接第1款主体，不引入第56条许可条件。" [.privateBreach]

@[legal_model] def privateFreezeTerms : LegalModel.EnumerationMapping privateFreeze :=
  privateFreeze.mapSingleExplicit "在水事纠纷解决前，当事人不得单方面改变现状。"
    [.privateBreach]

@[norm_projection] def privateFreezeProjection : LegalModel.EnumerationProjection privateFreeze :=
  privateFreezeTerms.statement .prohibition "水事纠纷当事人"
    (decode := privateFreezeTerms.decodeExact "单方面改变现状"
      "在水事纠纷解决前，当事人不得单方面改变现状。")
    (prerequisites := ["在水事纠纷解决前"])
    (proceduralTiming := some "水事纠纷解决前")

@[legal_model] def interim : LegalModel (List Position) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_007", "2016-07-02"⟩ (.ordinary 58) "1"
    "县级以上人民政府或者其授权的部门在处理水事纠纷时，有权采取临时处置措施，有关各方或者当事人必须服从。").literalModel
    "县级以上人民政府或者其授权部门处理纠纷时有临时处置权，有关各方或者当事人必须服从。"
    "服从义务以措施已采取为前提。" [.interimPower, .partiesMustObey]

@[legal_model] def interimTerms : LegalModel.EnumerationMapping interim :=
  interim.mapSingleExplicit "县级以上人民政府或者其授权的部门在处理水事纠纷时，有权采取临时处置措施，有关各方或者当事人必须服从。"
    [.interimPower, .partiesMustObey]

@[norm_projection] def interimProjection : LegalModel.EnumerationProjection interim :=
  interimTerms.statement .authority "县级以上人民政府或者其授权的部门"
    (decode := interimTerms.decodeExact "采取临时处置措施"
      "县级以上人民政府或者其授权的部门在处理水事纠纷时，有权采取临时处置措施，有关各方或者当事人必须服从。")
    (prerequisites := ["处理水事纠纷时"])

/-- 同一纠纷的证据。两类主体分别核定。changedWaterInScope 指落入第56条
后段适用范围的单方改水，交界地带以外的行为如范围未明，应填未定。
listedBoundaryWorks 仅指交界线两侧一定范围内修建排水、阻水、取水和截（蓄）水工程。
mediatorQualified 限县级以上地方政府或其授权部门，interimOrganQualified
按第58条县级以上政府或其授权部门另核。措施和裁决的相对人资格分别核定。 -/
@[legal_model] structure Evidence where
  regional : FactStatus
  privateParties : FactStatus
  negotiationFailed : FactStatus
  unwilling : FactStatus
  rulingIssued : FactStatus
  concernedByRuling : FactStatus
  unresolved : FactStatus
  agreement : FactStatus
  commonSuperiorApproval : FactStatus
  listedBoundaryWorks : FactStatus
  changedWaterInScope : FactStatus
  changedStatusUnilaterally : FactStatus
  mediatorQualified : FactStatus
  mediationFailed : FactStatus
  interimOrganQualified : FactStatus
  handling : FactStatus
  measureTaken : FactStatus
  concernedByMeasure : FactStatus

/-- 逐项判断。第57条两种起诉依据分开计算，避免合并结果掩盖调解资格未明。 -/
@[legal_model] def resolution : LegalModel (Evidence → Position → FactStatus) :=
  art56InterRegionalDispute.reading.source.literalModel
    "区分协商、裁决、执行、调解与民诉、两类现状保护以及临时处置与服从。"
    "上一级政府负责裁决，共同的上一级政府批准则属第56条后段。仅判断各项独立依据。"
    (fun e =>
      let region := art56InterRegionalDispute.expected
        ⟨e.regional, e.negotiationFailed, e.rulingIssued, e.unresolved,
         e.agreement.or e.commonSuperiorApproval, e.listedBoundaryWorks, e.changedWaterInScope⟩
      let failed := e.mediatorQualified.and e.mediationFailed
      let parties := art57PrivateDispute.expected
        ⟨e.privateParties, e.unwilling.or e.negotiationFailed, failed,
         e.unresolved, e.changedStatusUnilaterally⟩
      fun
        | .regionalDuty => e.regional
        | .superiorJurisdiction => e.regional.and e.negotiationFailed
        | .partiesBound => region.1.and e.concernedByRuling
        | .regionalBreach => region.2
        | .privateDuty => e.privateParties
        | .mediationAvailable => parties.1
        | .directSuit => e.privateParties.and (e.unwilling.or e.negotiationFailed)
        | .subsequentSuit => e.privateParties.and failed
        | .privateBreach => parties.2.2
        | .interimPower => e.interimOrganQualified.and e.handling
        | .partiesMustObey =>
          (art58TemporaryMeasures.expected e.interimOrganQualified e.handling e.measureTaken).and
            e.concernedByMeasure)
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨art57PrivateDispute.reading.source, .relatedProvision, "第57条第1款协商、调解和民诉。"⟩,
      ⟨privateFreeze.reading.source, .relatedProvision, "第57条第2款保护现状。"⟩,
      ⟨art58TemporaryMeasures.reading.source, .relatedProvision, "第58条临时处置与服从。"⟩])
    (externalFacts := ["主体及相对人、协商与调解经过、机关授权、裁决和措施作出情况",
      "未决状态、协议、批准、工程与单方改变现状行为及其适用范围"])

/-- 第56条。裁决路径与有关各方遵照执行义务分离，协议或批准均可排除本款禁令违反。 -/
theorem art56_resolution_eq (e : Evidence) :
    (regionalTalkProjection.decode "协商处理").map
      (List.map (resolution.expected e)) =
      some [e.regional] ∧
    (rulingProjection.decode "裁决水事纠纷").map
      (List.map (resolution.expected e)) =
      some [e.regional.and e.negotiationFailed,
        ((e.regional.and e.negotiationFailed).and e.rulingIssued).and e.concernedByRuling] ∧
    (regionalFreezeProjection.decode "修建排水、阻水、取水和截（蓄）水工程，单方面改变水的现状").map
      (List.map (resolution.expected e)) =
      some [((e.regional.and e.unresolved).and
        (e.agreement.or e.commonSuperiorApproval).not).and
        (e.listedBoundaryWorks.or e.changedWaterInScope)] := by
  rw [show regionalTalkProjection.decode "协商处理" =
        some [.regionalDuty] by decide +kernel,
      show rulingProjection.decode "裁决水事纠纷" =
        some [.superiorJurisdiction, .partiesBound] by decide +kernel,
      show regionalFreezeProjection.decode "修建排水、阻水、取水和截（蓄）水工程，单方面改变水的现状" =
        some [.regionalBreach] by decide +kernel]
  exact ⟨rfl, rfl, rfl⟩

/-- 第57条。申请调解与直接起诉并列，调解后起诉另核机关，现状禁令不以协商失败为前提。 -/
theorem art57_resolution_eq (e : Evidence) :
    (privateTalkProjection.decode "协商解决").map
      (List.map (resolution.expected e)) =
      some [e.privateParties] ∧
    (alternativesProjection.decode "申请县级以上地方人民政府或者其授权的部门调解，或者直接向人民法院提起民事诉讼").map
      (List.map (resolution.expected e)) =
      some [e.privateParties.and (e.unwilling.or e.negotiationFailed),
        e.privateParties.and (e.unwilling.or e.negotiationFailed)] ∧
    (failedMediationProjection.decode "向人民法院提起民事诉讼").map
      (List.map (resolution.expected e)) =
      some [e.privateParties.and (e.mediatorQualified.and e.mediationFailed)] ∧
    (privateFreezeProjection.decode "单方面改变现状").map
      (List.map (resolution.expected e)) =
      some [(e.privateParties.and e.unresolved).and e.changedStatusUnilaterally] := by
  rw [show privateTalkProjection.decode "协商解决" =
        some [.privateDuty] by decide +kernel,
      show alternativesProjection.decode "申请县级以上地方人民政府或者其授权的部门调解，或者直接向人民法院提起民事诉讼" =
        some [.mediationAvailable, .directSuit] by decide +kernel,
      show failedMediationProjection.decode "向人民法院提起民事诉讼" =
        some [.subsequentSuit] by decide +kernel,
      show privateFreezeProjection.decode "单方面改变现状" =
        some [.privateBreach] by decide +kernel]
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 第58条。处理权限不依赖措施已经采取，特定相对人的服从义务另须措施与身份。 -/
theorem art58_resolution_eq (e : Evidence) :
    (interimProjection.decode "采取临时处置措施").map
      (List.map (resolution.expected e)) =
      some [e.interimOrganQualified.and e.handling,
        ((e.interimOrganQualified.and e.handling).and e.measureTaken).and e.concernedByMeasure] := by
  rw [show interimProjection.decode "采取临时处置措施" =
        some [.interimPower, .partiesMustObey] by decide +kernel]
  have assoc (a b c : FactStatus) : FactStatus.all [a, b, c] = (a.and b).and c := by
    cases a <;> cases b <;> cases c <;> rfl
  exact congrArg (fun x : FactStatus =>
    some [e.interimOrganQualified.and e.handling, x.and e.concernedByMeasure])
    (assoc e.interimOrganQualified e.handling e.measureTaken)

/-- 两条起诉依据合并后与原模型一致。调解不成须连同法定调解机关身份输入。 -/
theorem art57_suit_routes_eq (e : Evidence) :
    (resolution.expected e .directSuit).or (resolution.expected e .subsequentSuit) =
      (art57PrivateDispute.expected
        ⟨e.privateParties, e.unwilling.or e.negotiationFailed,
         e.mediatorQualified.and e.mediationFailed, e.unresolved,
         e.changedStatusUnilaterally⟩).2.1 := by
  have distribute (a b c : FactStatus) : (a.and b).or (a.and c) = a.and (b.or c) := by
    cases a <;> cases b <;> cases c <;> rfl
  exact distribute e.privateParties (e.unwilling.or e.negotiationFailed)
    (e.mediatorQualified.and e.mediationFailed)

/-- 即使调解失败属实，授权未核时也只能独立确认已经具备的直接起诉依据。 -/
theorem art57_pending_authority (e : Evidence)
    (hp : e.privateParties = .established) (hu : e.unwilling = .established)
    (hm : e.mediationFailed = .established) (ha : e.mediatorQualified = .undetermined) :
    resolution.expected e .directSuit = .established ∧
    resolution.expected e .subsequentSuit = .undetermined := by
  change e.privateParties.and (e.unwilling.or e.negotiationFailed) = .established ∧
    e.privateParties.and (e.mediatorQualified.and e.mediationFailed) = .undetermined
  rw [hp, hu, hm, ha]
  cases e.negotiationFailed <;> exact ⟨rfl, rfl⟩

/-- 对有关各方，协商不成后已有裁决路径，执行义务随裁决作出事实的三态而变。 -/
theorem art56_pending_ruling (e : Evidence)
    (hr : e.regional = .established) (hn : e.negotiationFailed = .established)
    (hc : e.concernedByRuling = .established) :
    resolution.expected e .superiorJurisdiction = .established ∧
    resolution.expected e .partiesBound = e.rulingIssued := by
  change e.regional.and e.negotiationFailed = .established ∧
    ((e.regional.and e.negotiationFailed).and e.rulingIssued).and e.concernedByRuling = e.rulingIssued
  rw [hr, hn, hc]
  cases e.rulingIssued <;> exact ⟨rfl, rfl⟩

/-- 合格机关处理纠纷时，措施是否采取未明不影响权限，对相对人的义务仍须分别补证。 -/
theorem art58_pending_measure (e : Evidence)
    (ho : e.interimOrganQualified = .established) (hh : e.handling = .established)
    (hc : e.concernedByMeasure = .established) :
    resolution.expected e .interimPower = .established ∧
    resolution.expected e .partiesMustObey = e.measureTaken := by
  change e.interimOrganQualified.and e.handling = .established ∧
    (FactStatus.all [e.interimOrganQualified, e.handling, e.measureTaken]).and
      e.concernedByMeasure = e.measureTaken
  rw [ho, hh, hc]
  cases e.measureTaken <;> exact ⟨rfl, rfl⟩

end CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution
