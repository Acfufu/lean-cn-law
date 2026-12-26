import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国青藏高原生态保护法》第48、49、59条
2023-04-26 通过，依第63条自 2023-09-01 施行。
https://www.mee.gov.cn/home/ztbd/2022/sthjpf/fgbzjd/202308/t20230818_1038871.shtml

在本法地域范围内，对同一事项逐项查询义务或权利的明文条件。
否定仅排除这一条款的路径。证据欠缺或冲突时，相应输入为未定。
-/

namespace CnLaw.Semantics.QinghaiTibetPlateau.Enforcement
open CnLaw CnLaw.Organization

/-- 每次只问一个行为，三项生态请求的相对人均为侵权人。 -/
@[legal_model, legal_action] inductive Measure where
  | inspect | investigate | disclose | participation
  | report | accuse
  | capacity | technology | information | coordination | joint
  | tort | restoration | losses | costs
  deriving DecidableEq, Repr

@[legal_model] def oversight : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_023", "2023-04-26"⟩ 48 "1"
    "国务院有关部门和青藏高原县级以上地方人民政府有关部门按照职责分工，对青藏高原生态保护各类活动进行监督检查，查处违法行为，依法公开青藏高原生态保护工作相关信息，完善公众参与程序。").literalModel
    "部门按分工履行监督检查、查处、信息公开与完善参与程序四项职责。"
    "仅查是否属于该项分工，不判断履职质量。"
    [.inspect, .investigate, .disclose, .participation]

@[legal_model] def oversightMap : LegalModel.EnumerationMapping oversight :=
  oversight.mapSingleExplicit "国务院有关部门和青藏高原县级以上地方人民政府有关部门按照职责分工，对青藏高原生态保护各类活动进行监督检查，查处违法行为，依法公开青藏高原生态保护工作相关信息，完善公众参与程序。" [.inspect, .investigate, .disclose, .participation]

-- 五款均按事项精确解码。改写事项超出词表，variants 检查未识别；
-- 替换主体仍能解码事项，wrongActors 检查明确不符。
@[norm_projection] def oversightProjection : LegalModel.EnumerationProjection oversight :=
  oversightMap.statement .duty "国务院有关部门和青藏高原县级以上地方人民政府有关部门"
    (decode := oversightMap.decodeExact
      "按照职责分工，对青藏高原生态保护各类活动进行监督检查，查处违法行为，依法公开青藏高原生态保护工作相关信息，完善公众参与程序"
      "国务院有关部门和青藏高原县级以上地方人民政府有关部门按照职责分工，对青藏高原生态保护各类活动进行监督检查，查处违法行为，依法公开青藏高原生态保护工作相关信息，完善公众参与程序。")
    (wrongActors := ["国务院有关部门和青藏高原县级以上地方人民政府及其有关部门"])
    (variants := [(fun _ => "对青藏高原生态保护各类活动进行监督检查，查处违法行为，依法公开青藏高原生态保护工作相关信息，完善公众参与程序", none)])

@[legal_model] def complaints : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_023", "2023-04-26"⟩ 48 "2"
    "单位和个人有权依法举报和控告污染青藏高原环境、破坏青藏高原生态的违法行为。").literalModel
    "单位、个人均有举报和控告两种途径。"
    "核对行为是否落入明列对象，不设先行认定或举证门槛。"
    [.report, .accuse]

@[legal_model] def complaintsMap : LegalModel.EnumerationMapping complaints :=
  complaints.mapSingleExplicit "单位和个人有权依法举报和控告污染青藏高原环境、破坏青藏高原生态的违法行为。" [.report, .accuse]

@[norm_projection] def complaintsProjection : LegalModel.EnumerationProjection complaints :=
  complaintsMap.statement .right "单位和个人"
    (decode := complaintsMap.decodeExact
      "有权依法举报和控告污染青藏高原环境、破坏青藏高原生态的违法行为"
      "单位和个人有权依法举报和控告污染青藏高原环境、破坏青藏高原生态的违法行为。")
    (wrongActors := ["受损害的单位和个人"])
    (variants := [(fun _ => "有权依法举报污染青藏高原环境、破坏青藏高原生态的违法行为", none)])

@[legal_model] def enforcement : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_023", "2023-04-26"⟩ 49 "1"
    "国务院有关部门和青藏高原县级以上地方人民政府及其有关部门应当加强青藏高原生态保护监督管理能力建设，提高科技化、信息化水平，建立执法协调机制，对重大违法案件和跨行政区域、生态敏感区域的违法案件，依法开展联合执法。").literalModel
    "能力建设、科技化、信息化、协调机制为一般职责，联合执法另看案件。"
    "不指定牵头机关或执法措施。"
    [.capacity, .technology, .information, .coordination, .joint]

@[legal_model] def enforcementMap : LegalModel.EnumerationMapping enforcement :=
  enforcement.mapSingleExplicit "国务院有关部门和青藏高原县级以上地方人民政府及其有关部门应当加强青藏高原生态保护监督管理能力建设，提高科技化、信息化水平，建立执法协调机制，对重大违法案件和跨行政区域、生态敏感区域的违法案件，依法开展联合执法。" [.capacity, .technology, .information, .coordination, .joint]

@[norm_projection] def enforcementProjection : LegalModel.EnumerationProjection enforcement :=
  enforcementMap.statement .duty "国务院有关部门和青藏高原县级以上地方人民政府及其有关部门"
    (decode := enforcementMap.decodeExact
      "加强青藏高原生态保护监督管理能力建设，提高科技化、信息化水平，建立执法协调机制，对重大违法案件和跨行政区域、生态敏感区域的违法案件，依法开展联合执法"
      "国务院有关部门和青藏高原县级以上地方人民政府及其有关部门应当加强青藏高原生态保护监督管理能力建设，提高科技化、信息化水平，建立执法协调机制，对重大违法案件和跨行政区域、生态敏感区域的违法案件，依法开展联合执法。")
    (wrongActors := ["国务院有关部门和青藏高原县级以上地方人民政府有关部门"])
    (variants := [(fun _ => "加强青藏高原生态保护监督管理能力建设，提高科技化、信息化水平，建立执法协调机制，对重大违法案件，依法开展联合执法", none)])

@[legal_model] def privateHarm : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_023", "2023-04-26"⟩ 59 "1"
    "污染青藏高原环境、破坏青藏高原生态造成他人损害的，侵权人应当承担侵权责任。").literalModel
    "致他人损害对应侵权人的侵权责任。" "不计算赔偿额。" [.tort]

@[legal_model] def privateHarmMap : LegalModel.EnumerationMapping privateHarm :=
  privateHarm.mapSingleExplicit "污染青藏高原环境、破坏青藏高原生态造成他人损害的，侵权人应当承担侵权责任。" [.tort]

@[norm_projection] def privateHarmProjection : LegalModel.EnumerationProjection privateHarm :=
  privateHarmMap.statement .duty "侵权人"
    (decode := privateHarmMap.decodeExact
      "承担侵权责任"
      "污染青藏高原环境、破坏青藏高原生态造成他人损害的，侵权人应当承担侵权责任。")
    (prerequisites := ["污染青藏高原环境、破坏青藏高原生态造成他人损害"])
    (wrongActors := ["举报人"])
    (variants := [(fun _ => "承担刑事责任", none)])

@[legal_model] def ecoClaims : LegalModel (List Measure) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_023", "2023-04-26"⟩ 59 "2"
    "违反国家规定造成青藏高原生态环境损害的，国家规定的机关或者法律规定的组织有权请求侵权人承担修复责任、赔偿损失和相关费用。").literalModel
    "特定机关或组织可向侵权人请求修复、赔偿损失和相关费用。"
    "只问可请求的项目，不推定获支持或重复受偿。" [.restoration, .losses, .costs]

@[legal_model] def ecoClaimsMap : LegalModel.EnumerationMapping ecoClaims :=
  ecoClaims.mapSingleExplicit "违反国家规定造成青藏高原生态环境损害的，国家规定的机关或者法律规定的组织有权请求侵权人承担修复责任、赔偿损失和相关费用。" [.restoration, .losses, .costs]

@[norm_projection] def ecoClaimsProjection : LegalModel.EnumerationProjection ecoClaims :=
  ecoClaimsMap.statement .right "国家规定的机关或者法律规定的组织"
    (decode := ecoClaimsMap.decodeExact
      "请求侵权人承担修复责任、赔偿损失和相关费用"
      "违反国家规定造成青藏高原生态环境损害的，国家规定的机关或者法律规定的组织有权请求侵权人承担修复责任、赔偿损失和相关费用。")
    (prerequisites := ["违反国家规定造成青藏高原生态环境损害"])
    (wrongActors := ["单位和个人"])
    (variants := [(fun _ => "请求侵权人承担修复责任、赔偿损失", none)])

@[legal_model] def measureVocabulary : LegalModel (Measure → List Shared.ActionVocabulary.Action) :=
  oversight.reading.source.literalModel
    "逐项标记履职、举报、担责和提出请求的动作。" "抽象词不授予职权。"
    (fun
      | .inspect => [.supervise]
      | .investigate => [.examine, .takeMeasure]
      | .disclose => [.publish]
      | .participation => [.takeMeasure]
      | .report | .accuse => [.report]
      | .capacity | .technology | .information => [.takeMeasure]
      | .coordination => [.establish]
      | .joint => [.cooperate, .execute]
      | .tort => [.beResponsible]
      | .restoration | .losses | .costs => [.request])
    (supporting := [⟨complaints.reading.source, .relatedProvision, "公众行为。"⟩,
      ⟨enforcement.reading.source, .relatedProvision, "执法行为。"⟩,
      ⟨privateHarm.reading.source, .relatedProvision, "侵权责任。"⟩,
      ⟨ecoClaims.reading.source, .relatedProvision, "生态请求。"⟩])


/-- 同一事项。两种损害均输入已核的因果联系，不能只录损害发生。 -/
@[legal_model] structure Incident where
  pollution : FactStatus
  destruction : FactStatus
  unlawful : FactStatus
  major : FactStatus
  across : FactStatus
  sensitive : FactStatus
  causedHarmToOthers : FactStatus
  nationalBreach : FactStatus
  breachCausedEcoDamage : FactStatus

/-- 核查某一机关。地方层级与县比较，未核记 none。分工针对所问具体事项。 -/
@[legal_model] structure Office where
  centralDepartment : FactStatus
  localDepartment : FactStatus
  localGovernment : FactStatus
  comparedToCounty : Option Ordering
  assigned : Measure → FactStatus

/-- 请求人两种资格分别举证。 -/
@[legal_model] structure Standing where
  stateDesignatedAgency : FactStatus
  statutoryOrganization : FactStatus

@[legal_model] def localLevel : LegalModel (Option Ordering → FactStatus) :=
  oversight.reading.source.literalModel
    "县级以上含本级，低于县级排除这一路径。" "只用于高原地方机关。"
    (fun
      | some .lt => .negated
      | some .eq | some .gt => .established
      | none => .undetermined)
    (externalFacts := ["地方政府或部门所属政府与县级的比较。"])

@[legal_model] def supervision : LegalModel (Office → Measure → FactStatus) :=
  oversight.reading.source.literalModel
    "监督职责逐项查部门身份和具体分工。" "查处指查处违法行为这一类职责，不认定违法。"
    (fun o m =>
      if m ∈ oversight.expected then
        (o.centralDepartment.or (o.localDepartment.and (localLevel.expected o.comparedToCounty))).and
          (o.assigned m)
      else .negated)
    (externalFacts := ["是否为国务院有关部门或高原地方政府有关部门及其层级、逐项分工。"])

@[legal_model] def participationRight : LegalModel (Incident → Measure → FactStatus) :=
  complaints.reading.source.literalModel
    "单位和个人均可依法举报、控告两类违法行为中任一类。"
    "对任意单位或个人查对象范围，未定不表示不得提交线索。"
    (fun i m =>
      if m ∈ complaints.expected then i.unlawful.and (i.pollution.or i.destruction)
      else .negated)
    (externalFacts := ["污染环境、破坏生态与所涉行为的违法性。"])

@[legal_model] def enforcementDuty : LegalModel (Office → Incident → Measure → FactStatus) :=
  enforcement.reading.source.literalModel
    "第49条包括地方政府本身。重大、跨行政区域、生态敏感区域三类违法案件任一触发联合执法。"
    "三类并列理解，只筛本条明列情形。一般能力建设不等候案件。"
    (fun o i m =>
      let eligible := o.centralDepartment.or
        ((o.localDepartment.or o.localGovernment).and (localLevel.expected o.comparedToCounty))
      if m ∈ enforcement.expected then
        if m = .joint then
          eligible.and (i.unlawful.and (i.major.or (i.across.or i.sensitive)))
        else eligible
      else .negated)
    (externalFacts := ["有关部门或地方政府身份、层级、违法案件成立与重大、跨区、敏感区域认定。"])

@[legal_model] def tortDuty : LegalModel (Incident → Measure → FactStatus) :=
  privateHarm.reading.source.literalModel
    "污染或破坏造成他人损害，触发侵权人责任。" "不在本款内细分他人损害的种类。"
    (fun i m =>
      if m ∈ privateHarm.expected then
        (i.pollution.or i.destruction).and i.causedHarmToOthers
      else .negated)
    (externalFacts := ["所查侵权行为种类和该行为与他人损害的因果联系。"])

@[legal_model] def claimRight : LegalModel (Standing → Incident → Measure → FactStatus) :=
  ecoClaims.reading.source.literalModel
    "两种主体资格择一，国家规定被违反并由此造成高原生态环境损害，方落入本款。"
    "不以他人损害、已举报或开展联合执法为条件。"
    (fun s i m =>
      if m ∈ ecoClaims.expected then
        (s.stateDesignatedAgency.or s.statutoryOrganization).and
          (i.nationalBreach.and i.breachCausedEcoDamage)
      else .negated)
    (externalFacts := ["请求人法定身份、违反国家规定事实及其与高原生态环境损害的因果联系。"])

/-- 分工不能互相替代。逐项锁定主体、县级界线和分工。 -/
theorem supervision_by_measure (o : Office) (m : Measure) :
    supervision.expected o m =
      (match m with
       | .inspect | .investigate | .disclose | .participation =>
         (o.centralDepartment.or (o.localDepartment.and
           (match o.comparedToCounty with
            | none => .undetermined
            | some .lt => .negated
            | some _ => .established))).and (o.assigned m)
       | _ => .negated) := by
  rcases o with ⟨_, _, _, _ | lvl, _⟩
  · cases m <;> rfl
  · cases lvl <;> cases m <;> rfl

/-- 举报和控告同域，任一行为足够，单有违法不足。 -/
theorem complaint_scope (i : Incident) (m : Measure) :
    participationRight.expected i m =
      (match m with
       | .report | .accuse => i.unlawful.and (i.pollution.or i.destruction)
       | _ => .negated) := by
  cases m <;> rfl

/-- 四项一般职责独立于具体案件。 -/
theorem institutional_duties (o : Office) (i : Incident) (m : Measure) :
    enforcementDuty.expected o i m =
      (let actor := o.centralDepartment.or
         ((o.localDepartment.or o.localGovernment).and (localLevel.expected o.comparedToCounty))
       match m with
       | .capacity | .technology | .information | .coordination => actor
       | .joint => actor.and (i.unlawful.and (i.major.or (i.across.or i.sensitive)))
       | _ => .negated) := by
  cases m <;> rfl

/-- 任一案件特征足够，但不能替代违法性及主体。 -/
theorem joint_trigger (o : Office) (i : Incident) :
    enforcementDuty.expected o i .joint = .established ↔
      (o.centralDepartment = .established ∨
        ((o.localDepartment = .established ∨ o.localGovernment = .established) ∧
          localLevel.expected o.comparedToCounty = .established)) ∧
      i.unlawful = .established ∧
      (i.major = .established ∨ i.across = .established ∨ i.sensitive = .established) := by
  rw [institutional_duties]
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 三类特征均排除才能仅凭案型排除联合执法。 -/
theorem joint_excluded (o : Office) (i : Incident) :
    enforcementDuty.expected o i .joint = .negated ↔
      (o.centralDepartment = .negated ∧
        ((o.localDepartment = .negated ∧ o.localGovernment = .negated) ∨
          localLevel.expected o.comparedToCounty = .negated)) ∨
      i.unlawful = .negated ∨
      (i.major = .negated ∧ i.across = .negated ∧ i.sensitive = .negated) := by
  rw [institutional_duties]
  simp only [FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第59条两款可分别成立，三项请求均核相同资格及因果。 -/
theorem remedies_by_measure (s : Standing) (i : Incident) (m : Measure) :
    tortDuty.expected i m =
      (if m = .tort then (i.pollution.or i.destruction).and i.causedHarmToOthers else .negated) ∧
    claimRight.expected s i m =
      (match m with
       | .restoration | .losses | .costs =>
         (s.stateDesignatedAgency.or s.statutoryOrganization).and
           (i.nationalBreach.and i.breachCausedEcoDamage)
       | _ => .negated) := by
  cases m <;> exact ⟨rfl, rfl⟩


/-- 县级政府本身在第49条范围内，但不能仅凭政府身份代入第48条部门。 -/
theorem county_government (i : Incident) (a : Measure → FactStatus) :
    let county : Office := ⟨.negated, .negated, .established, some .eq, a⟩
    supervision.expected county .inspect = .negated ∧
    enforcementDuty.expected county i .coordination = .established ∧
    enforcementDuty.expected county i .joint =
      i.unlawful.and (i.major.or (i.across.or i.sensitive)) := by
  dsimp only
  refine ⟨rfl, rfl, ?_⟩
  rw [institutional_duties]
  change FactStatus.and .established _ = _
  cases i.unlawful.and (i.major.or (i.across.or i.sensitive)) <;> rfl

/-- 同一地方部门，低于县级、层级待查、县级、县以上依次区分。 -/
theorem department_rank (i : Incident) (a : Measure → FactStatus) (rank : Option Ordering) :
    enforcementDuty.expected ⟨.negated, .established, .negated, rank, a⟩ i .capacity =
      (match rank with
       | some .lt => .negated
       | none => .undetermined
       | some _ => .established) := by
  rcases rank with _ | r
  · rfl
  · cases r <;> rfl

/-- 举报对象已经确定时，侵权责任这一项恰由对他人的致害事实决定。 -/
theorem report_to_tort (i : Incident)
    (h : participationRight.expected i .report = .established) :
    tortDuty.expected i .tort = i.causedHarmToOthers := by
  change i.unlawful.and (i.pollution.or i.destruction) = .established at h
  change (i.pollution.or i.destruction).and i.causedHarmToOthers = _
  rw [(FactStatus.and_eq_established_iff _ _).mp h |>.2]
  cases i.causedHarmToOthers <;> rfl

/-- 同一单位或个人有举报权，但第59条第2款修复请求条件被明确排除的全部组合。 -/
theorem report_without_restoration (s : Standing) (i : Incident) :
    (participationRight.expected i .report = .established ∧
      claimRight.expected s i .restoration = .negated) ↔
    (i.unlawful = .established ∧ (i.pollution = .established ∨ i.destruction = .established)) ∧
      ((s.stateDesignatedAgency = .negated ∧ s.statutoryOrganization = .negated) ∨
        i.nationalBreach = .negated ∨ i.breachCausedEcoDamage = .negated) := by
  rw [complaint_scope, (remedies_by_measure s i .restoration).2]
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 跨区污染不重大。即使没有他人损害，适格组织仍可提出生态请求。 -/
theorem cross_border_pollution :
    let i : Incident := ⟨.established, .negated, .established, .negated, .established,
      .negated, .negated, .established, .established⟩
    let o : Office := ⟨.negated, .negated, .established, some .eq, fun _ => .negated⟩
    participationRight.expected i .accuse = .established ∧
    enforcementDuty.expected o i .joint = .established ∧
    tortDuty.expected i .tort = .negated ∧
    claimRight.expected ⟨.negated, .negated⟩ i .restoration = .negated ∧
    claimRight.expected ⟨.negated, .established⟩ i .restoration = .established ∧
    claimRight.expected ⟨.established, .undetermined⟩ i .costs = .established ∧
    claimRight.expected ⟨.negated, .undetermined⟩ i .losses = .undetermined := by
  decide

/-- 破坏生态致他人受损。仅跨区待核时联合执法未定，敏感区成立便足够。 -/
theorem sensitive_area_controls :
    let i : Incident := ⟨.undetermined, .established, .established, .negated, .undetermined,
      .negated, .established, .established, .undetermined⟩
    let o : Office := ⟨.established, .negated, .negated, none,
      fun m => if m = .inspect then .established else .negated⟩
    supervision.expected o .inspect = .established ∧
    supervision.expected o .disclose = .negated ∧
    participationRight.expected i .report = .established ∧
    tortDuty.expected i .tort = .established ∧
    claimRight.expected ⟨.established, .negated⟩ i .restoration = .undetermined ∧
    enforcementDuty.expected o i .joint = .undetermined ∧
    enforcementDuty.expected o { i with sensitive := .established } .joint = .established ∧
    enforcementDuty.expected o { i with across := .negated } .joint = .negated := by
  decide

/-- 重大案件不必跨区。违法性待核时，既不推定举报对象成立，也不排除致害责任。 -/
example :
    let i : Incident := ⟨.established, .negated, .undetermined, .established, .negated,
      .negated, .established, .undetermined, .negated⟩
    let o : Office := ⟨.negated, .established, .negated, some .eq, fun _ => .undetermined⟩
    enforcementDuty.expected o i .joint = .undetermined ∧
    enforcementDuty.expected o { i with unlawful := .established } .joint = .established ∧
    participationRight.expected i .report = .undetermined ∧
    tortDuty.expected i .tort = .established ∧
    claimRight.expected ⟨.established, .negated⟩ i .restoration = .negated := by
  decide

end CnLaw.Semantics.QinghaiTibetPlateau.Enforcement
