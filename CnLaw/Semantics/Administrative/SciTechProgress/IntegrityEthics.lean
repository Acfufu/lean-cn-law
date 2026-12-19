import CnLaw.Semantics.Administrative.SciTechProgress.ProjectIP

/-!
# 《中华人民共和国科学技术进步法》科研诚信与科技伦理
2021-12-24 修订，2022-01-01 施行。沿用项目知识产权专题的版别。
https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202201/t20220118_179043.html

第69、103至105条分查审批、单位审查、虚假成果和报告。第107、112、113条
区分活动禁令、成果传播与管理规范责任。按同一行为人、同一事件取证，证据
冲突而未核清的事实记为未定。否定只针对所查路径，不判定最终处罚。
-/

namespace CnLaw.Semantics.SciTechProgress.IntegrityEthics
open CnLaw CnLaw.Organization FactStatus

@[legal_auxiliary "三值析取确证的通用等价式"]
private theorem eitherFact (a b : FactStatus) :
    a.or b = established ↔ a = established ∨ b = established := by
  cases a <;> cases b <;> decide

/-! ## 审批与审查 -/

/-- 对一项审批，核对是否落实记录的重要依据地位。 -/
@[legal_model] def recordUse : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .v2021 69 "1"
       "科研诚信记录作为对科学技术人员聘任专业技术职务或者职称、审批科学技术人员申请科学技术研究开发项目、授予科学技术奖励等的重要依据。"
     methods := [.literal]
     conclusion := "限项目审批分句，核对审批中是否以该记录为重要依据。"
     scopeNote := "不从记录内容推定批准或驳回。"
     externalFacts := ["申请人是否科技人员、是否审批其研发项目申请、记录实际作用。"] },
   fun staff approval relied =>
     if staff.and approval = established then relied else undetermined⟩

theorem integrity_record_approval (s a r : FactStatus) :
    recordUse.expected s a r = negated ↔
      (s = established ∧ a = established) ∧ r = negated := by
  cases s <;> cases a <;> cases r <;> decide

/-- 单位可以同时属于多个类别。 -/
@[legal_model, legal_non_action] inductive ReviewUnit where
  | institute | university | enterpriseOrInstitution
  deriving DecidableEq

@[legal_model] def units : LegalModel (List ReviewUnit) :=
  ⟨{ source := family.source .v2021 103 "2" "科学技术研究开发机构、高等学校、企业事业单位等"
     methods := [.literal]
     conclusion := "前三组为明列单位，等字所及的其他单位另核。"
     scopeNote := "不套用兼职条款的财政资金条件。" },
   [.institute, .university, .enterpriseOrInstitution]⟩

@[legal_model] def unitTerms : LegalModel.EnumerationMapping units :=
  { entries := [("科学技术研究开发机构", [.institute]), ("高等学校", [.university]),
                ("企业事业单位", [.enterpriseOrInstitution])] }

/-- 两项输出分别核验机制建设、应审活动实际审查。 -/
@[legal_model] def ethicsReview : LegalModel ((ReviewUnit → FactStatus) → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2021 103 "2"
       "科学技术研究开发机构、高等学校、企业事业单位等应当履行科技伦理管理主体责任，按照国家有关规定建立健全科技伦理审查机制，对科学技术活动开展科技伦理审查。"
     methods := [.literal]
     conclusion := "单位责任中，机制与个案审查分开查。个案须先查属该单位应审的科技活动。"
     scopeNote := "未确认适用的环节不评价履行情况。不判断审查结论。"
     externalFacts := ["单位类别、其他纳入依据、按规定建立健全机制、活动应审性和实际审查。"] },
   fun kind other mechanism required reviewed =>
     if (units.expected.map kind).foldr FactStatus.or other = established then
       (mechanism, if required = established then reviewed else undetermined)
     else (undetermined, undetermined)⟩

theorem ethics_review_omission (k : ReviewUnit → FactStatus) (o m q r : FactStatus) :
    (ethicsReview.expected k o m q r).2 = negated ↔
      (k .institute = established ∨ k .university = established ∨
       k .enterpriseOrInstitution = established ∨ o = established) ∧
      q = established ∧ r = negated := by
  simp only [ethicsReview, units, List.map, List.foldr, eitherFact]
  split <;> simp_all <;> split <;> simp_all

theorem ethics_mechanism_alone (k : ReviewUnit → FactStatus) (o : FactStatus)
    (h : k .university = established) :
    ethicsReview.expected k o established established negated = (established, negated) ∧
    ethicsReview.expected k o established undetermined negated = (established, undetermined) := by
  simp only [ethicsReview, units, List.map, List.foldr, eitherFact, h]
  simp

theorem ethics_mechanism_status (k : ReviewUnit → FactStatus) (o m q r : FactStatus) :
    (ethicsReview.expected k o m q r).1 =
      if k .institute = established ∨ k .university = established ∨
          k .enterpriseOrInstitution = established ∨ o = established then m else undetermined := by
  simp only [ethicsReview, units, List.map, List.foldr, eitherFact]
  split <;> rfl

theorem ethics_case_review_status (k : ReviewUnit → FactStatus) (o m q r : FactStatus) :
    (ethicsReview.expected k o m q r).2 =
      if (k .institute = established ∨ k .university = established ∨
          k .enterpriseOrInstitution = established ∨ o = established) ∧ q = established
      then r else undetermined := by
  simp only [ethicsReview, units, List.map, List.foldr, eitherFact]
  split <;> simp_all

-- 高校已审应审个案，不能据此肯定已有机制。
example : ethicsReview.expected (fun u => if u = .university then established else negated)
    negated negated established established = (negated, established) := rfl

/-! ## 成果传播与项目报告 -/

/-- 分查行为和客体，发布者无需同时是造假者。 -/
@[legal_model] def falseResults : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .v2021 104 "3" "不得发布、传播虚假科研成果"
     methods := [.literal]
     conclusion := "同一虚假科研成果的发布或传播任一成立即可。"
     scopeNote := "任何组织和个人。仅核此分句，不涵盖虚构、伪造或论文服务等其他行为。"
     externalFacts := ["是否虚假科研成果、是否发布、是否传播。"] },
   fun falsehood published circulated => falsehood.and (published.or circulated)⟩

theorem false_result_paths (f p c : FactStatus) :
    falseResults.expected f p c = established ↔
      f = established ∧ (p = established ∨ c = established) := by
  simp only [falseResults, and_eq_established_iff, eitherFact]

theorem circulation_truth_pending (p : FactStatus) :
    falseResults.expected undetermined p established = undetermined := by
  cases p <;> rfl

@[legal_model] def projectReport : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus) :=
  ⟨{ source := family.source .v2021 105 "2"
       "财政性资金资助的科学技术计划项目的承担者应当按照规定及时提交报告。"
     methods := [.literal]
     conclusion := "按资助与承担关系确认义务。否认提交却称已按规定及时提交，待核。履行须提交且符合及时提交规定。"
     scopeNote := "只核报告履行，不以此判定项目通过验收。"
     externalFacts := ["是否承担该科学技术计划项目、财政性资金资助、实际提交、该提交是否符合及时提交的规定。"] },
   fun bearer funded submitted timely =>
     if bearer.and funded = established then
       if submitted = negated ∧ timely = established then undetermined else submitted.and timely
     else undetermined⟩

theorem funded_report_compliance (b f s t : FactStatus) :
    projectReport.expected b f s t = established ↔
      (b = established ∧ f = established) ∧ s = established ∧ t = established := by
  simp only [projectReport, and_eq_established_iff]
  split <;> simp_all
  split <;> simp_all [and_eq_established_iff]

theorem funded_report_scope (b f s t : FactStatus) (h : b ≠ established ∨ f ≠ established) :
    projectReport.expected b f s t = undetermined := by
  simp only [projectReport, and_eq_established_iff]
  split <;> grind

/-! ## 活动禁令与管理规范 -/

/-- 同一活动的范围及五项事实。最后两项单独取证，避免把连接词的解释写入输入。 -/
@[legal_model] structure Activity where
  researchDevelopmentOrApplication : FactStatus
  endangersNationalSecurity : FactStatus
  publicInterestHarm : FactStatus
  endangersHealth : FactStatus
  integrityBreach : FactStatus
  ethicsBreach : FactStatus

/-- 依次试算末两项须兼具、任一即可两种读法。 -/
@[legal_model] def prohibition : LegalModel (Activity → FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2021 107 "1"
       "禁止危害国家安全、损害社会公共利益、危害人体健康、违背科研诚信和科技伦理的科学技术研究开发和应用活动。"
     methods := [.literal]
     conclusion := "前三种危害各自独立。对违背一词后的两个宾语，比较同时违反与并列列举。"
     scopeNote := "限科学技术研究开发和应用活动。两种试算均不决定个案适用。"
     externalFacts := ["活动范围、危害国家安全、损害社会公共利益、危害人体健康及分别违反诚信、伦理的认定。"] },
   fun x =>
     if x.researchDevelopmentOrApplication = established then
       let harm := x.endangersNationalSecurity.or (x.publicInterestHarm.or x.endangersHealth)
       (harm.or (x.integrityBreach.and x.ethicsBreach),
        harm.or (x.integrityBreach.or x.ethicsBreach))
     else (undetermined, undetermined)⟩

@[legal_model] def alternatives : LegalModel (Interpretation.Candidate Activity ×
    Interpretation.Candidate Activity) :=
  ⟨{ source := prohibition.reading.source
     methods := [.literal]
     conclusion := "记录两种语法假设各自的肯定条件。"
     scopeNote := "仅供复核，未确认有权解释采纳任一假设。" },
   ({ id := "integrity-and-ethics"
      provisionId := "cn_04_019:2021-12-24:107.1"
      methods := [.literal]
      basis := { kind := .statutoryText, sourceTitle := "科学技术进步法第107条第1款"
                 scopeNote := "共用动词，试按累积条件理解。" }
      status := .unverified
      applies := fun x => x.researchDevelopmentOrApplication = established
      holds := fun x => (prohibition.expected x).1 = established },
    { id := "integrity-or-ethics"
      provisionId := "cn_04_019:2021-12-24:107.1"
      methods := [.literal]
      basis := { kind := .statutoryText, sourceTitle := "科学技术进步法第107条第1款"
                 scopeNote := "和字收束列举，试按两项独立要求理解。" }
      status := .unverified
      applies := fun x => x.researchDevelopmentOrApplication = established
      holds := fun x => (prohibition.expected x).2 = established })⟩

theorem ethics_common_harms (s p h i e : FactStatus)
    (hit : s = established ∨ p = established ∨ h = established) :
    prohibition.expected ⟨established,s,p,h,i,e⟩ = (established, established) := by
  simp only [prohibition, ↓reduceIte, Prod.mk.injEq, eitherFact, hit, true_or, and_self]

theorem integrity_ethics_split (i e : FactStatus) :
    prohibition.expected ⟨established,negated,negated,negated,i,e⟩ = (negated, established) ↔
      (i = established ∧ e = negated) ∨ (i = negated ∧ e = established) := by
  cases i <;> cases e <;> decide

theorem integrity_only_disagreement :
    Interpretation.DisagreeOn
      (fun x => alternatives.expected.1.applies x ∧ alternatives.expected.2.applies x)
      alternatives.expected.1.holds alternatives.expected.2.holds ∧
    alternatives.expected.1.isCurrent = false ∧ alternatives.expected.2.isCurrent = false := by
  exact ⟨⟨⟨established,negated,negated,negated,established,negated⟩,
    ⟨rfl,rfl⟩, Or.inr ⟨rfl, by intro h; cases h⟩⟩, rfl, rfl⟩

/-- 管理规范违反与严重程度分开取证。严重程度只评价已发生的违反。 -/
@[legal_model] def database : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .v2021 107 "2"
       "从事科学技术活动，应当遵守科学技术活动管理规范。对严重违反科学技术活动管理规范的组织和个人，由科学技术行政等有关部门记入科研诚信严重失信行为数据库。"
     methods := [.literal]
     conclusion := "对从事科技活动的组织和个人，须严重违反管理规范才触发本款入库。"
     scopeNote := "否认违反却肯定严重违反时留待查证。不判断实际入库手续。"
     externalFacts := ["是否从事科技活动、管理规范违反及其严重性。"] },
   fun active breach grave =>
     if active ≠ established ∨ (breach = negated ∧ grave = established) then undetermined
     else breach.and grave⟩

theorem serious_database_iff (a b g : FactStatus) :
    database.expected a b g = established ↔
      a = established ∧ b = established ∧ g = established := by
  cases a <;> cases b <;> cases g <;> decide

/-! ## 责任分流 -/

/-- 每种读法分别给出责令改正、主管部门终止或撤销活动的触发条件。 -/
@[legal_model] def activityOrders : LegalModel (Activity → FactStatus → FactStatus →
    (FactStatus × FactStatus) × (FactStatus × FactStatus)) :=
  ⟨{ source := family.source .v2021 112 "1"
       "违反本法规定，进行危害国家安全、损害社会公共利益、危害人体健康、违背科研诚信和科技伦理的科学技术研究开发和应用活动的，由科学技术人员所在单位或者有关主管部门责令改正；获得用于科学技术进步的财政性资金或者有违法所得的，由有关主管部门终止或者撤销相关科学技术活动，追回财政性资金，没收违法所得；"
     supporting := [⟨prohibition.reading.source, .relatedProvision, "沿用同一行为的禁令及两种读法。"⟩]
     methods := [.literal, .systematic]
     conclusion := "违反禁令触发所在单位或有关主管部门责令改正。主管部门终止或撤销还须两种财产条件之一。"
     scopeNote := "不选择具体机关或措施，不计算追回、没收或严重情节后果。"
     externalFacts := ["实际活动事实、是否获得用于科技进步的财政性资金、是否有违法所得。"] },
   fun x funds gains =>
     let result := prohibition.expected x
     let orders := fun (v : FactStatus) => (v, v.and (funds.or gains))
     if x.researchDevelopmentOrApplication = established then (orders result.1, orders result.2)
     else ((undetermined,undetermined),(undetermined,undetermined))⟩

theorem ethics_order_funds (x : Activity) (f g : FactStatus) :
    ((activityOrders.expected x f g).1.2 = established ↔
      (prohibition.expected x).1 = established ∧ (f = established ∨ g = established)) ∧
    ((activityOrders.expected x f g).2.2 = established ↔
      (prohibition.expected x).2 = established ∧ (f = established ∨ g = established)) := by
  simp only [activityOrders]
  split
  · simp only [and_eq_established_iff, eitherFact, and_self]
  · rename_i h
    simp [prohibition, h]

theorem ethics_orders_scope (x : Activity) (f g : FactStatus)
    (h : x.researchDevelopmentOrApplication ≠ established) :
    activityOrders.expected x f g = ((undetermined,undetermined),(undetermined,undetermined)) := by
  simp [activityOrders, h]

theorem ethics_order_divergence (f g : FactStatus) :
    activityOrders.expected ⟨established,negated,negated,negated,established,negated⟩ f g =
      ((negated,negated),(established,f.or g)) := by
  cases f <;> cases g <;> rfl

theorem ethics_joint_correction (x : Activity) (f g : FactStatus) :
    (activityOrders.expected x f g).1.1 = (prohibition.expected x).1 := by
  by_cases h : x.researchDevelopmentOrApplication = established <;>
    simp [activityOrders, prohibition, h]

theorem ethics_either_correction (x : Activity) (f g : FactStatus) :
    (activityOrders.expected x f g).2.1 = (prohibition.expected x).2 := by
  by_cases h : x.researchDevelopmentOrApplication = established <;>
    simp [activityOrders, prohibition, h]

-- 无资金、无所得。仅违伦理时两读法责改有别，危害健康时两者均触发。
example : activityOrders.expected ⟨established,negated,negated,negated,negated,established⟩
    negated negated = ((negated,negated),(established,negated)) := rfl
example : activityOrders.expected ⟨established,negated,negated,established,negated,negated⟩
    negated negated = ((established,negated),(established,negated)) := rfl

/-- 只取第二款发布、传播路径，分别查罚款、没收与吊销的法定条件。 -/
@[legal_model] def resultMeasures : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := family.source .v2021 112 "2"
       "违反本法规定，虚构、伪造科研成果，发布、传播虚假科研成果，或者从事学术论文及其实验研究数据、科学技术计划项目申报验收材料等的买卖、代写、代投服务的，由有关主管部门给予警告或者通报批评，处以罚款；有违法所得的，没收违法所得；情节严重的，吊销许可证件。"
     supporting := [⟨falseResults.reading.source, .relatedProvision, "只沿用发布或传播虚假科研成果这一种违法路径。"⟩]
     methods := [.literal, .systematic]
     conclusion := "主管部门的罚款条件不以有违法所得为限。没收看所得，吊销看情节严重。"
     scopeNote := "只判触发条件，不推定持证、罚款数额、处罚竞合或实际执行。"
     externalFacts := ["成果虚假性、发布、传播、违法所得及本款情节严重性。"] },
   fun f p c gains serious =>
     let v := falseResults.expected f p c
     (v, v.and gains, v.and serious)⟩

theorem circulation_measures (g s : FactStatus) :
    resultMeasures.expected established negated established g s = (established,g,s) := by
  cases g <;> cases s <;> rfl

theorem circulation_no_act (f g s : FactStatus) :
    resultMeasures.expected f negated negated g s = (negated,negated,negated) := by
  cases f <;> rfl

theorem false_result_fine_status (f p c g s : FactStatus) :
    (resultMeasures.expected f p c g s).1 = f.and (p.or c) := rfl

theorem false_result_confiscation_status (f p c g s : FactStatus) :
    (resultMeasures.expected f p c g s).2.1 = (f.and (p.or c)).and g := rfl

theorem false_result_revocation_status (f p c g s : FactStatus) :
    (resultMeasures.expected f p c g s).2.2 = (f.and (p.or c)).and s := rfl

-- 仅发布虚假成果。若只认传播，以下两例都会误判为三项均否。
example : resultMeasures.expected established established negated established negated =
    (established, established, negated) := rfl
example : resultMeasures.expected established established negated negated established =
    (established, negated, established) := rfl

@[legal_model] def managementOrder : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := family.source .v2021 113 "1"
       "违反本法规定，从事科学技术活动违反科学技术活动管理规范的，由有关主管部门责令限期改正"
     supporting := [⟨database.reading.source, .relatedProvision, "核对管理规范义务，区分入库门槛。"⟩]
     methods := [.literal, .systematic]
     conclusion := "从事科技活动违反管理规范即触发主管部门责令限期改正，无须先达到严重程度。"
     scopeNote := "只取限期改正这一项。"
     externalFacts := ["是否从事科技活动、是否违反适用的活动管理规范。"] },
   fun active breach => if active = established then breach else undetermined⟩

theorem correction_before_seriousness (g : FactStatus) :
    managementOrder.expected established established = established ∧
    database.expected established established g = g := by
  cases g <;> exact ⟨rfl,rfl⟩

theorem management_scope_pending (a b g : FactStatus) (h : a ≠ established) :
    managementOrder.expected a b = undetermined ∧ database.expected a b g = undetermined := by
  simp [managementOrder, database, h]

theorem management_correction_status (b : FactStatus) :
    managementOrder.expected established b = b := rfl

-- 从事科技活动本身不足以触发限改，排除违反和证据不足须分别处理。
example : managementOrder.expected established negated = negated := rfl
example : managementOrder.expected established undetermined = undetermined := rfl

example : database.expected established negated established = undetermined := rfl
example : activityOrders.expected ⟨established,negated,negated,negated,established,undetermined⟩
    negated negated = ((undetermined,negated),(established,negated)) := rfl
example : projectReport.expected established established negated established = undetermined := rfl
example : projectReport.expected established established established negated = negated := rfl

-- 按原文顺序锁定主引及辅引。
example :
    [recordUse.reading, units.reading, ethicsReview.reading, falseResults.reading,
     projectReport.reading, prohibition.reading, alternatives.reading, database.reading,
     activityOrders.reading, resultMeasures.reading, managementOrder.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((69,"1"),[]), ((103,"2"),[]), ((103,"2"),[]), ((104,"3"),[]), ((105,"2"),[]),
     ((107,"1"),[]), ((107,"1"),[]), ((107,"2"),[]), ((112,"1"),[(107,"1")]),
     ((112,"2"),[(104,"3")]), ((113,"1"),[(107,"2")])] := rfl

end CnLaw.Semantics.SciTechProgress.IntegrityEthics
