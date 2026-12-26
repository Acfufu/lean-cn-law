import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国进出境动植物检疫法》第23至25条　动物过境及各类过境报检

1992-04-01 施行，2009-08-27 修正。https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=47471
第23条按固定语料分两款。第24条包括出境口岸末句。第25条按同群、同一批饲料或废弃物分别判断。
-/

namespace CnLaw.Semantics.Economic.PlantAnimalQuarantine.Transit
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive Requirement where
  | priorConsent | designatedPort | designatedRoute
  | vehicle | container | feed | bedding
  | waybill | certificate | entryFiling | noRepeat
  | permission | groupBar | prescribedHandling | noDumping
  deriving DecidableEq

@[legal_model, legal_non_action] inductive FeedMeasure where
  | treat | refuse | destroy
  deriving DecidableEq

@[legal_source] def routeText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_011", "2009-08-27"⟩ 23 "1"
    "要求运输动物过境的，必须事先商得中国国家动植物检疫机关同意，并按照指定的口岸和路线过境。"

@[legal_model] def routeClause : LegalModel (List Requirement) :=
  LegalModel.literal routeText
    "事先同意、指定口岸与指定路线三项均须核对。"
    "限要求运输动物过境，不代替进境报检。"
    [.priorConsent, .designatedPort, .designatedRoute]

@[legal_model] def routeMap : LegalModel.EnumerationMapping routeClause :=
  routeClause.mapSingleExplicit
    "要求运输动物过境的，必须事先商得中国国家动植物检疫机关同意，并按照指定的口岸和路线过境"
    [.priorConsent, .designatedPort, .designatedRoute]

@[norm_projection] def routeProjection : LegalModel.EnumerationProjection routeClause :=
  routeMap.statement .duty "要求运输动物过境的人员"
    (decode := routeMap.decodeWrapped "要求运输动物过境的，必须")
    (prerequisites := ["要求运输动物过境"])

@[legal_source] def equipmentText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_011", "2009-08-27"⟩ 23 "2"
    "装载过境动物的运输工具、装载容器、饲料和铺垫材料，必须符合中国动植物检疫的规定。"

@[legal_model] def equipmentClause : LegalModel (List Requirement) :=
  LegalModel.literal equipmentText
    "运输工具、容器、饲料及铺垫材料各须符合规定。"
    "各类符合性由外部按中国动植物检疫规定核定。"
    [.vehicle, .container, .feed, .bedding]

@[legal_model] def equipmentMap : LegalModel.EnumerationMapping equipmentClause :=
  equipmentClause.mapSingleExplicit
    "装载过境动物的运输工具、装载容器、饲料和铺垫材料，必须符合中国动植物检疫的规定"
    [.vehicle, .container, .feed, .bedding]

@[norm_projection] def equipmentProjection : LegalModel.EnumerationProjection equipmentClause :=
  equipmentMap.statement .duty "装载过境动物的运输工具、装载容器、饲料和铺垫材料"
    (decode := equipmentMap.decodeWrapped "装载过境动物的运输工具、装载容器、饲料和铺垫材料，必须")

@[legal_source] def entryText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_011", "2009-08-27"⟩ 24 "1"
    "运输动植物、动植物产品和其他检疫物过境的，由承运人或者押运人持货运单和输出国家或者地区政府动植物检疫机关出具的检疫证书，在进境时向口岸动植物检疫机关报检，出境口岸不再检疫。"

@[legal_model] def entryClause : LegalModel (List Requirement) :=
  LegalModel.literal entryText
    "承运人或押运人进境时报检须持两份法定单证，出境口岸不再检疫。"
    "涵盖全部过境检疫物。抽取行为字段止于报检，末句另作口岸规则。"
    [.waybill, .certificate, .entryFiling, .noRepeat]

@[legal_model] def entryMap : LegalModel.EnumerationMapping entryClause :=
  entryClause.mapSingleExplicit
    "运输动植物、动植物产品和其他检疫物过境的，由承运人或者押运人持货运单和输出国家或者地区政府动植物检疫机关出具的检疫证书，在进境时向口岸动植物检疫机关报检，出境口岸不再检疫"
    [.waybill, .certificate, .entryFiling, .noRepeat]

@[norm_projection] def entryProjection : LegalModel.EnumerationProjection entryClause :=
  entryMap.statement .duty "承运人或者押运人"
    (decode := entryMap.decodeExact
      "持货运单和输出国家或者地区政府动植物检疫机关出具的检疫证书，在进境时向口岸动植物检疫机关报检"
      "运输动植物、动植物产品和其他检疫物过境的，由承运人或者押运人持货运单和输出国家或者地区政府动植物检疫机关出具的检疫证书，在进境时向口岸动植物检疫机关报检，出境口岸不再检疫")
    (prerequisites := ["运输动植物、动植物产品和其他检疫物过境"])
    (proceduralTiming := some "进境时")

@[legal_source] def decisionText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_011", "2009-08-27"⟩ 25 "1"
    "过境的动物经检疫合格的，准予过境；发现有本法第十八条规定的名录所列的动物传染病、寄生虫病的，全群动物不准过境。"

-- 保留分句原有法源入口，统一指向完整款。
@[legal_source] abbrev passText : LawSource.SourceText := decisionText

@[legal_model] def passClause : LegalModel (List Requirement) :=
  LegalModel.literal passText
    "过境动物经检疫合格有准予过境依据。"
    "独立保留全群禁行依据。"
    [.permission]

@[legal_model] def passMap : LegalModel.EnumerationMapping passClause :=
  passClause.mapSingleExplicit
    "过境的动物经检疫合格的，准予过境"
    [.permission]

@[norm_projection] def passProjection : LegalModel.EnumerationProjection passClause :=
  passMap.statement .permission "过境动物"
    (decode := passMap.decodeWrapped "过境的动物")
    (prerequisites := ["经检疫合格"])
    (paragraphRelations := [.permission, .prohibition])

@[legal_source] abbrev herdText : LawSource.SourceText := decisionText

@[legal_model] def herdClause : LegalModel (List Requirement) :=
  LegalModel.literal herdText
    "名录所列动物传染病或寄生虫病一经发现，全群不准过境。"
    "名录归属及同群范围由外部核实。"
    [.groupBar]

@[legal_model] def herdMap : LegalModel.EnumerationMapping herdClause :=
  herdClause.mapSingleExplicit
    "发现有本法第十八条规定的名录所列的动物传染病、寄生虫病的，全群动物不准过境"
    [.groupBar]

@[norm_projection] def herdProjection : LegalModel.EnumerationProjection herdClause :=
  herdMap.statement .prohibition "全群动物"
    (decode := herdMap.decodeWrapped "发现有本法第十八条规定的名录所列的动物传染病、寄生虫病的，全群动物")
    (prerequisites := ["发现有本法第十八条规定的名录所列的动物传染病、寄生虫病的"])
    (paragraphRelations := [.permission, .prohibition])

@[legal_source] def fodderText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_011", "2009-08-27"⟩ 25 "2"
    "过境动物的饲料受病虫害污染的，作除害、不准过境或者销毁处理。"

@[legal_model] def fodderClause : LegalModel (List FeedMeasure) :=
  LegalModel.literal fodderText
    "饲料污染触发除害、不准过境或者销毁三种备选处理。"
    "仅限饲料，不据此确定全群禁行。"
    [.treat, .refuse, .destroy]

@[legal_model] def fodderMap : LegalModel.EnumerationMapping fodderClause :=
  fodderClause.mapSingleExplicit
    "过境动物的饲料受病虫害污染的，作除害、不准过境或者销毁处理"
    [.treat, .refuse, .destroy]

@[norm_projection] def fodderProjection : LegalModel.EnumerationProjection fodderClause :=
  fodderMap.statement .procedure "动植物检疫机关"
    (decode := fodderMap.decodeExact
      "对受病虫害污染的过境动物饲料作除害、不准过境或者销毁处理"
      "过境动物的饲料受病虫害污染的，作除害、不准过境或者销毁处理")
    (prerequisites := ["过境动物的饲料受病虫害污染的"])

@[legal_source] def refuseText : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_011", "2009-08-27"⟩ 25 "3"
    "过境的动物的尸体、排泄物、铺垫材料及其他废弃物，必须按照动植物检疫机关的规定处理，不得擅自抛弃。"

-- 保留分句原有法源入口，统一指向完整款。
@[legal_source] abbrev wasteText : LawSource.SourceText := refuseText

@[legal_model] def wasteClause : LegalModel (List Requirement) :=
  LegalModel.literal wasteText
    "尸体、排泄物、铺垫材料及其他废弃物须按机关规定处理。"
    "抽取主体是归纳标签，原句未逐一指名义务人。"
    [.prescribedHandling]

@[legal_model] def wasteMap : LegalModel.EnumerationMapping wasteClause :=
  wasteClause.mapSingleExplicit
    "过境的动物的尸体、排泄物、铺垫材料及其他废弃物，必须按照动植物检疫机关的规定处理"
    [.prescribedHandling]

@[norm_projection] def wasteProjection : LegalModel.EnumerationProjection wasteClause :=
  wasteMap.statement .duty "过境动物的承运人/物主"
    (decode := wasteMap.decodeExact
      "必须按照动植物检疫机关的规定处理过境动物的尸体、排泄物、铺垫材料及其他废弃物"
      "过境的动物的尸体、排泄物、铺垫材料及其他废弃物，必须按照动植物检疫机关的规定处理")
    (paragraphRelations := [.duty, .prohibition]) (recordSeparators := ["，"])

@[legal_source] abbrev discardText : LawSource.SourceText := refuseText

@[legal_model] def discardClause : LegalModel (List Requirement) :=
  LegalModel.literal discardText
    "不得擅自抛弃同款前段所列对象。"
    "不推定所有抛弃均为擅自。"
    [.noDumping]

@[legal_model] def discardMap : LegalModel.EnumerationMapping discardClause :=
  discardClause.mapSingleExplicit
    "不得擅自抛弃"
    [.noDumping]

@[norm_projection] def discardProjection : LegalModel.EnumerationProjection discardClause :=
  discardMap.statement .prohibition "过境动物的承运人/物主"
    (decode := discardMap.decodeExact
      "不得擅自抛弃过境动物的尸体、排泄物、铺垫材料及其他废弃物"
      "不得擅自抛弃")
    (paragraphRelations := [.duty, .prohibition]) (recordSeparators := ["，"])

/-! ## 第23条　分别评估行程及装载条件 -/

@[legal_model] def itinerary : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal routeText "事先商得同意后仍须遵守两项指定。"
    "第一项输入专指中国国家动植物检疫机关的事先同意。"
    fun prior port route => FactStatus.all [prior, port, route]

theorem itinerary_status (a p r : FactStatus) :
    itinerary.expected a p r = a.and (p.and r) := by
  simp [itinerary, LegalModel.literal, FactStatus.all, FactStatus.and_established]

theorem wrong_route (a p : FactStatus) :
    itinerary.expected a p .negated = .negated := by
  rw [itinerary_status]
  cases a <;> cases p <;> decide

@[legal_model] def loading :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal equipmentText "四类事项均符合规定才确认装载方面合规。"
    "逐类核实符合性，未查明的类别不得径记为合规。"
    fun vehicle container feed bedding => FactStatus.all [vehicle, container, feed, bedding]

theorem loading_status (v c f b : FactStatus) :
    loading.expected v c f b = v.and (c.and (f.and b)) := by
  simp [loading, LegalModel.literal, FactStatus.all, FactStatus.and_established]

/-! ## 第24条　单次报检的身份、持证和时点不能跨人拼接 -/

@[legal_model] structure Filing where
  carrier : FactStatus
  escort : FactStatus
  waybill : FactStatus
  exportingAuthorityCertificate : FactStatus
  atEntry : FactStatus
  reportedToPortAuthority : FactStatus

@[legal_model] def filing : LegalModel (Filing → FactStatus) :=
  LegalModel.literal entryText "承运人或押运人须在进境时持双证向口岸动植物检疫机关报检。"
    "证书须由输出国家或者地区政府动植物检疫机关出具。每条记录限同一人的同一次报检。"
    fun f => FactStatus.all [f.carrier.or f.escort, f.waybill, f.exportingAuthorityCertificate,
      f.atEntry, f.reportedToPortAuthority]

theorem filing_status (f : Filing) :
    filing.expected f = (f.carrier.or f.escort).and (f.waybill.and
      (f.exportingAuthorityCertificate.and (f.atEntry.and f.reportedToPortAuthority))) := by
  simp [filing, LegalModel.literal, FactStatus.all, FactStatus.and_established]

/-- 未核实的其他报检可能性单列。穷尽记录才可将其记为否定。 -/
@[legal_model] def documentedEntry : LegalModel (List Filing → FactStatus → FactStatus) :=
  LegalModel.literal entryText "同一批次存在一次符合要求的报检即可确认有报检依据。"
    "仅评价报检证据，其他报检可能性为未定时，已有合规记录仍有效。"
    fun fs other => FactStatus.any (other :: fs.map filing.expected)

theorem entry_positive (fs : List Filing) (other : FactStatus) :
    documentedEntry.expected fs other = .established ↔
      other = .established ∨ ∃ f ∈ fs, filing.expected f = .established := by
  simp [documentedEntry, LegalModel.literal, FactStatus.any_eq_established_iff]
  rw [eq_comm (a := FactStatus.established)]

theorem entry_negative (fs : List Filing) (other : FactStatus) :
    documentedEntry.expected fs other = .negated ↔
      other = .negated ∧ ∀ f ∈ fs, filing.expected f = .negated := by
  simp [documentedEntry, LegalModel.literal, FactStatus.any_eq_negated_iff]

theorem split_documents (a b : Filing) (ha : a.waybill = .negated)
    (hb : b.exportingAuthorityCertificate = .negated) (other : FactStatus) :
    documentedEntry.expected [a, b] other = other := by
  simp [documentedEntry, LegalModel.literal, FactStatus.any, filing_status, ha, hb,
    FactStatus.negated_and, FactStatus.and_negated, FactStatus.or_negated]

/-- 本条适用范围内，按口岸区分规范指令，实际执行情况另核。 -/
@[legal_model, legal_non_action] inductive Port where
  | entry | exit
  deriving DecidableEq

@[legal_model] def ports : LegalModel (List Port) :=
  LegalModel.literal entryText "区分进境报检和出境不再检疫两个环节。"
    "进境时指报检时点，出境口岸指不再检疫的地点。" [.entry, .exit]

@[legal_model] def portMap : LegalModel.EnumerationMapping ports :=
  ports.mapAtoms [("进境时", .entry), ("出境口岸", .exit)]

@[legal_model] def portRule : LegalModel (Port → Requirement) :=
  LegalModel.literal entryText "进境时报检，出境口岸不再检疫。"
    "出境口岸规则不构成进境时免报检依据。"
    fun p => match p with
      | .entry => .entryFiling
      | .exit => .noRepeat

theorem port_distinction (p : Port) :
    (portRule.expected p = .noRepeat ↔ p = .exit) ∧
    (portRule.expected p = .entryFiling ↔ p = .entry) := by
  cases p <;> decide


/-! ## 第25条第一款　检疫合格与全群禁行分开核查 -/

/-- 两类发现均限同一群中的动物。名录归属与发现须针对同一病种。 -/
@[legal_model] structure Finding where
  detected : FactStatus
  listedUnderArt18 : FactStatus

@[legal_model] def groupBar : LegalModel (List Finding → FactStatus → FactStatus) :=
  LegalModel.literal herdText "同群任一名录内动物传染病或寄生虫病检出即全群禁行。"
    "记录逐病种核对。其他可能检出的名录病未查清时，其余名录病检出情况记为未定。"
    fun xs other => FactStatus.any (other :: xs.map (fun f => f.detected.and f.listedUnderArt18))

theorem group_positive (xs : List Finding) (other : FactStatus) :
    groupBar.expected xs other = .established ↔
      other = .established ∨ ∃ f ∈ xs,
        f.detected = .established ∧ f.listedUnderArt18 = .established := by
  simp [groupBar, LegalModel.literal, FactStatus.any_eq_established_iff,
    FactStatus.and_eq_established_iff]
  rw [eq_comm (a := FactStatus.established)]

theorem group_negative (xs : List Finding) (other : FactStatus) :
    groupBar.expected xs other = .negated ↔
      other = .negated ∧ ∀ f ∈ xs,
        f.detected = .negated ∨ f.listedUnderArt18 = .negated := by
  simp [groupBar, LegalModel.literal, FactStatus.any_eq_negated_iff,
    FactStatus.and_eq_negated_iff]

@[legal_model, legal_non_action] inductive Ground where
  | passBasis | herdProhibition
  deriving DecidableEq

@[legal_model] def transitGrounds : LegalModel (List Ground) :=
  LegalModel.literal decisionText "分别列出准予与全群禁止两项依据。"
    "仅标明审查事项，不预判事实。" [.passBasis, .herdProhibition]

@[legal_model] def groundMap : LegalModel.EnumerationMapping transitGrounds :=
  transitGrounds.mapAtoms [("准予过境", .passBasis), ("全群动物不准过境", .herdProhibition)]

@[legal_model] def grounds :
    LegalModel (FactStatus → List Finding → FactStatus → Ground → FactStatus) :=
  LegalModel.literal decisionText "逐只核对合格依据，全群共享禁行依据。"
    "两项同时成立时保留复核，不以合格覆盖全群禁行，也不推断实际放行。"
    fun passed xs other question => match question with
      | .passBasis => passed
      | .herdProhibition => groupBar.expected xs other

theorem grounds_status (p : FactStatus) (xs : List Finding) (o : FactStatus) :
    grounds.expected p xs o .passBasis = p ∧
    grounds.expected p xs o .herdProhibition = groupBar.expected xs o := by
  exact ⟨rfl, rfl⟩

theorem one_finding_blocks_group (p o : FactStatus) (xs : List Finding)
    (h : (⟨.established, .established⟩ : Finding) ∈ xs) :
    grounds.expected p xs o .herdProhibition = .established := by
  rw [(grounds_status p xs o).2, group_positive]
  exact .inr ⟨_, h, rfl, rfl⟩

/-! ## 第25条第二、三款　饲料处理选择与废弃物义务 -/

@[legal_model, legal_non_action] inductive FeedResponse where
  | pending
  | noTrigger
  | alternatives (options : List FeedMeasure)
  deriving DecidableEq

attribute [legal_auxiliary "污染事实待核的证据状态，不是处理措施"] FeedResponse.pending
attribute [legal_auxiliary "污染已否定时本款未触发，不表示准予过境"] FeedResponse.noTrigger

@[legal_model] def contaminatedFeed : LegalModel (List FeedResponse) :=
  LegalModel.literal fodderText "污染成立时返回一组备选措施。"
    "三项供选择，不要求并行实施。" [.alternatives fodderClause.expected]

@[legal_model] def responseMap : LegalModel.EnumerationMapping contaminatedFeed :=
  contaminatedFeed.mapSingleExplicit "作除害、不准过境或者销毁处理"
    [.alternatives [.treat, .refuse, .destroy]]

@[legal_model] def feedResponse : LegalModel (FactStatus → FeedResponse) :=
  LegalModel.literal fodderText "污染成立时列出全部备选处理，不选择具体措施。"
    "输入为过境动物饲料受病虫害污染的事实，不要求污染源列入第十八条名录。"
    fun contaminated => match contaminated with
      | .established => .alternatives fodderClause.expected
      | .negated => .noTrigger
      | .undetermined => .pending

theorem feed_options (c : FactStatus) :
    feedResponse.expected c =
      if c = .undetermined then .pending else
      if c = .established then .alternatives [.treat, .refuse, .destroy] else .noTrigger := by
  cases c <;> decide

@[legal_model] def disposalCompliance : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal refuseText "须依规处理且不得擅自抛弃。"
    "限同一项尸体、排泄物、铺垫材料或其他废弃物。第二项核实是否擅自抛弃。"
    fun prescribed unauthorizedDump => prescribed.and unauthorizedDump.not

theorem disposal_status (p d : FactStatus) :
    disposalCompliance.expected p d =
      if p = .negated ∨ d = .established then .negated else
      if p = .established ∧ d = .negated then .established else .undetermined := by
  cases p <;> cases d <;> decide


/-! ## 合成对照 -/

open FactStatus

example : itinerary.expected established established undetermined = undetermined ∧
    loading.expected established established negated undetermined = negated := by decide

example : documentedEntry.expected
    [⟨undetermined, established, established, established, established, established⟩]
    undetermined = established := by decide

example : documentedEntry.expected
    [⟨established, negated, established, negated, established, established⟩,
     ⟨negated, established, negated, established, established, established⟩]
    negated = negated := by decide

example : filing.expected ⟨established, negated, established, established, negated, established⟩
    = negated ∧ documentedEntry.expected [] undetermined = undetermined := by decide

example : grounds.expected established [⟨established, established⟩] undetermined .passBasis =
    established ∧ grounds.expected established [⟨established, established⟩] undetermined
    .herdProhibition = established ∧ feedResponse.expected negated = .noTrigger := by decide

example : groupBar.expected [⟨established, negated⟩, ⟨negated, established⟩] negated = negated ∧
    feedResponse.expected established = .alternatives [.treat, .refuse, .destroy] := by decide

example : groupBar.expected [⟨established, undetermined⟩] negated = undetermined ∧
    groupBar.expected [] undetermined = undetermined ∧ feedResponse.expected undetermined =
      .pending := by decide

example : disposalCompliance.expected undetermined established = negated ∧
    disposalCompliance.expected undetermined negated = undetermined ∧
    disposalCompliance.expected established negated = established := by decide

-- 同一批次已报检，个体合格待核，同群名录病已检出，饲料另受污染。
example : documentedEntry.expected
    [⟨established, negated, established, established, established, established⟩]
    undetermined = established ∧
    grounds.expected undetermined [⟨established, established⟩] undetermined
      .herdProhibition = established ∧
    feedResponse.expected established = .alternatives [.treat, .refuse, .destroy] := by decide

end CnLaw.Semantics.Economic.PlantAnimalQuarantine.Transit
