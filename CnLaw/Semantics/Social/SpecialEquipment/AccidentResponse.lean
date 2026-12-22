import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国特种设备安全法》事故报告、应急处置与责任分流
2013-06-29 通过，2014-01-01 施行。第70条第3款、第71条、第73条第2款、
第89条、第94条第11、12项及第98条。限同一事故，各主体分别取证。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_ad5e293574484b48b45047ee0ede6099.html

先核行为，再核主体和后果。主体不符、未核或证据相互冲突时不作个案判断。
否定只针对所查条件。共用的三项报告事实不含单独的漏报。
-/

namespace CnLaw.Semantics.Social.SpecialEquipment.AccidentResponse
open CnLaw CnLaw.Organization

@[legal_auxiliary "将三值析取的肯定结果转为命题析取"]
private theorem anyYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "将三值合取的否定结果转为命题析取"]
private theorem anyNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-- 同一主体的报告事实。三项分别核定，不从一种报告问题推断另一种。 -/
@[legal_model] structure Report where
  late : FactStatus
  falseReport : FactStatus
  concealed : FactStatus

@[legal_model] def Report.listed (r : Report) : FactStatus :=
  r.late.or (r.falseReport.or r.concealed)

/-- 先核报告行为。再核与事故相关的单位或人员是否触犯报告禁令、证据或现场禁令。 -/
@[legal_model] def prohibitions :
    LegalModel (Report → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 70 "3"
       "与事故相关的单位和人员不得迟报、谎报或者瞒报事故情况，不得隐匿、毁灭有关证据或者故意破坏事故现场。"
     methods := [.literal]
     conclusion := "两组禁止行为独立。破坏现场须核故意，报告问题不以毁证为条件。"
     scopeNote := "第一项仅判断报告行为。后两项限已确认相关的单位和人员。"
     externalFacts := ["迟报、谎报、瞒报，与事故的关联，隐匿证据、毁灭证据、故意破坏现场。"] },
   fun r related hide destroy deliberate =>
     (r.listed, if related = .established then
       (r.listed, hide.or (destroy.or deliberate)) else (.undetermined, .undetermined))⟩

theorem equipment_report_facts (r : Report) (s h d i : FactStatus) :
    ((prohibitions.expected r s h d i).1 = .established ↔
      r.late = .established ∨ r.falseReport = .established ∨ r.concealed = .established) ∧
    ((prohibitions.expected r s h d i).1 = .negated ↔
      r.late = .negated ∧ r.falseReport = .negated ∧ r.concealed = .negated) := by
  simp only [prohibitions, Report.listed, anyYes, FactStatus.or_eq_negated_iff, and_self]

theorem equipment_evidence_split (r : Report) (s h d i : FactStatus) :
    (prohibitions.expected r s h d i).2 =
      if s = .established then (r.listed, (i.or d).or h) else (.undetermined, .undetermined) := by
  cases s <;> cases h <;> cases d <;> cases i <;> rfl

/-- 事故发生地政府的接报义务与尚有应急步骤未完成分别输出。 -/
@[legal_model] def response :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 71 "1"
       "事故发生地人民政府接到事故报告，应当依法启动应急预案，采取应急处置措施，组织应急救援。"
     methods := [.literal]
     conclusion := "接报触发三项并列义务。任一项明确欠缺即有待完成事项。"
     scopeNote := "不推定各项先后或迟延责任。"
     externalFacts := ["是否为事故发生地人民政府，是否接报，是否依法启动预案、采取应急处置措施、组织应急救援。"] },
   fun localGov received plan measures rescue =>
     if localGov = .established then
       (received, received.and (plan.and (measures.and rescue)).not)
     else (.undetermined, .undetermined)⟩

theorem equipment_rescue_pending (g r p m a : FactStatus) :
    ((response.expected g r p m a).1 = .established ↔ g = .established ∧ r = .established) ∧
    ((response.expected g r p m a).2 = .established ↔ g = .established ∧ r = .established ∧
      (p = .negated ∨ m = .negated ∨ a = .negated)) ∧
    ((response.expected g r p m a).2 = .negated ↔ g = .established ∧
      (r = .negated ∨ (p = .established ∧ m = .established ∧ a = .established))) := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  have hy (x : FactStatus) : x.not = .negated ↔ x = .established := by cases x <;> decide
  cases g <;> simp [response, FactStatus.and_eq_established_iff, anyNo, hn, hy]

theorem equipment_rescue_receipt (g r p m a : FactStatus) :
    (response.expected g r p m a).1 = if g = .established then r else .undetermined := by
  cases g <;> rfl

/-- 依次核整改义务、整改尚未落实、赔偿义务。损害须由本次事故造成。 -/
@[legal_model] def aftermath :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 73 "2"
       "事故责任单位应当依法落实整改措施，预防同类事故发生。事故造成损害的，事故责任单位应当依法承担赔偿责任。"
     methods := [.literal]
     conclusion := "预防同类事故的整改不以发生损害为条件，落实整改也不消灭赔偿依据。"
     scopeNote := "仅核本款义务，不计算赔偿数额或判断是否已赔付。"
     externalFacts := ["事故责任单位身份、依法落实预防同类事故的整改措施、事故造成损害。"] },
   fun responsible corrected damage =>
     if responsible = .established then (.established, corrected.not, damage)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem equipment_rectification_independent (c d : FactStatus) :
    aftermath.expected .established c d =
      (.established, (if c = .negated then .established else
        if c = .established then .negated else .undetermined), d) := by
  cases c <;> rfl

theorem equipment_responsibility_unverified (s c d : FactStatus) (hs : s ≠ .established) :
    aftermath.expected s c d = (.undetermined, .undetermined, .undetermined) := by
  simp [aftermath, hs]

/-- 事故时未立即组织抢救，调查处理期间擅离职守、逃匿。各字段已包含相应时段。 -/
@[legal_model] structure RescueFailures where
  noImmediateRescue : FactStatus
  unauthorizedAbsenceDuringInquiry : FactStatus
  flightDuringInquiry : FactStatus

/-- 依次给出行为条件和主要负责人附加处分条件。主体核验包含事故与行为归属。 -/
@[legal_model] def principalDiscipline :
    LegalModel (RescueFailures → Report → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 89 "1"
       "发生特种设备事故，有下列情形之一的，对单位处五万元以上二十万元以下罚款；对主要负责人处一万元以上五万元以下罚款；主要负责人属于国家工作人员的，并依法给予处分"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_06_022", "2014-01-01"⟩ 89 "1.1"
         "（一）发生特种设备事故时，不立即组织抢救或者在事故调查处理期间擅离职守或者逃匿的；",
         .relatedProvision, "抢救与调查处理期间的行为。"⟩,
       ⟨.inEdition ⟨"cn_06_022", "2014-01-01"⟩ 89 "1.2"
         "（二）对特种设备事故迟报、谎报或者瞒报的。",
         .relatedProvision, "报告行为独立成项。"⟩]
     conclusion := "两项择一。附加处分还需确认该事故所涉单位主要负责人具有国家工作人员身份。"
     scopeNote := "只核行为及附加处分，不计算罚款，不把任何相关人员的行为自动归给主要负责人。"
     externalFacts := ["各时段行为、三类报告行为、特种设备事故及主要负责人身份与归属、国家工作人员身份。"] },
   fun f r scope stateWorker =>
     let ground := f.noImmediateRescue.or (f.unauthorizedAbsenceDuringInquiry.or
       (f.flightDuringInquiry.or r.listed))
     (ground, if scope = .established then ground.and stateWorker else .undetermined)⟩

theorem equipment_principal_grounds (f : RescueFailures) (r : Report) (s w : FactStatus) :
    ((principalDiscipline.expected f r s w).1 = .established ↔
      f.noImmediateRescue = .established ∨ f.unauthorizedAbsenceDuringInquiry = .established ∨
      f.flightDuringInquiry = .established ∨ r.late = .established ∨
      r.falseReport = .established ∨ r.concealed = .established) ∧
    ((principalDiscipline.expected f r s w).1 = .negated ↔
      f.noImmediateRescue = .negated ∧ f.unauthorizedAbsenceDuringInquiry = .negated ∧
      f.flightDuringInquiry = .negated ∧ r.late = .negated ∧
      r.falseReport = .negated ∧ r.concealed = .negated) := by
  simp only [principalDiscipline, Report.listed, anyYes, FactStatus.or_eq_negated_iff, and_self]

theorem equipment_principal_discipline (f : RescueFailures) (r : Report) (s w : FactStatus) :
    let x := principalDiscipline.expected f r s w
    (x.2 = .established ↔ s = .established ∧ x.1 = .established ∧ w = .established) ∧
    (x.2 = .negated ↔ s = .established ∧ (x.1 = .negated ∨ w = .negated)) := by
  cases s <;> simp [principalDiscipline, FactStatus.and_eq_established_iff, anyNo]

/-- 监管部门及其工作人员的事故报告与妨碍行为。个人责任与部门行为分别核定。 -/
@[legal_model] structure Supervision where
  report : Report
  omitted : FactStatus
  obstructRescue : FactStatus
  obstructInquiry : FactStatus
  directSupervisor : FactStatus
  otherDirectPerson : FactStatus

/-- 依次核第十一、十二项合并行为条件、上级机关责令改正、直接责任人员处分。 -/
@[legal_model] def regulator :
    LegalModel (Supervision → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 94 "1"
       "违反本法规定，负责特种设备安全监督管理的部门及其工作人员有下列行为之一的，由上级机关责令改正；对直接负责的主管人员和其他直接责任人员，依法给予处分"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_06_022", "2014-01-01"⟩ 94 "1.11"
         "（十一）迟报、漏报、谎报或者瞒报事故的；", .relatedProvision, "含漏报。"⟩,
       ⟨.inEdition ⟨"cn_06_022", "2014-01-01"⟩ 94 "1.12"
         "（十二）妨碍事故救援或者事故调查处理的；", .relatedProvision, "两种妨碍行为择一。"⟩]
     conclusion := "漏报或妨碍也可单独触发改正。个人处分还须查明属于任一类直接责任人员。"
     scopeNote := "只查两项，不据此排除其他项。个人责任指同一行为的责任。"
     externalFacts := ["监管主体及违反本法的归属，报告与妨碍行为，两类直接责任身份。"] },
   fun f scope =>
     let ground := f.report.listed.or (f.omitted.or (f.obstructRescue.or f.obstructInquiry))
     (ground, if scope = .established then
       (ground, ground.and (f.directSupervisor.or f.otherDirectPerson))
       else (.undetermined, .undetermined))⟩

theorem equipment_regulator_grounds (f : Supervision) (s : FactStatus) :
    ((regulator.expected f s).1 = .established ↔
      (f.report.late = .established ∨ f.report.falseReport = .established ∨
        f.report.concealed = .established) ∨ f.omitted = .established ∨
        f.obstructRescue = .established ∨ f.obstructInquiry = .established) ∧
    ((regulator.expected f s).1 = .negated ↔
      (f.report.late = .negated ∧ f.report.falseReport = .negated ∧
        f.report.concealed = .negated) ∧ f.omitted = .negated ∧
        f.obstructRescue = .negated ∧ f.obstructInquiry = .negated) := by
  simp only [regulator, Report.listed, anyYes, FactStatus.or_eq_negated_iff, and_self]

theorem equipment_regulator_orders (f : Supervision) (s : FactStatus) :
    let x := regulator.expected f s
    x.2.1 = (if s = .established then x.1 else .undetermined) ∧
    (x.2.2 = .established ↔ s = .established ∧ x.1 = .established ∧
      (f.directSupervisor = .established ∨ f.otherDirectPerson = .established)) ∧
    (x.2.2 = .negated ↔ s = .established ∧ (x.1 = .negated ∨
      (f.directSupervisor = .negated ∧ f.otherDirectPerson = .negated))) := by
  cases s <;> simp [regulator, FactStatus.and_eq_established_iff, anyYes, anyNo,
    FactStatus.or_eq_negated_iff]

/-- 仅漏报时比较列举范围。两边分别代入各自适格主体，不作同一人处罚竞合判断。 -/
theorem equipment_omission_distinction (a b : FactStatus) :
    let r : Report := ⟨.negated, .negated, .negated⟩
    (principalDiscipline.expected ⟨.negated, .negated, .negated⟩ r .established a).2 = .negated ∧
    (regulator.expected ⟨r, .established, .negated, .negated, b, .negated⟩ .established).2 =
      (.established, b) := by
  cases a <;> cases b <;> exact ⟨rfl, rfl⟩

/-- 首两项为独立转致条件，末项为同一行为两种定性同时肯定时暂缓判断的结果。 -/
@[legal_model] structure ReferralCheck where
  publicOrderGround : FactStatus
  criminalGround : FactStatus
  screened : FactStatus × FactStatus

/-- 分查治安处罚和刑事追责的转致条件。同一行为两种定性均肯定时不决定最终处置。 -/
@[legal_model] def referral :
    LegalModel (FactStatus → FactStatus → FactStatus → ReferralCheck) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 98 "1"
       "违反本法规定，构成违反治安管理行为的，依法给予治安管理处罚；构成犯罪的，依法追究刑事责任。"
     methods := [.literal]
     conclusion := "违反本法是共同前提，治安违法和犯罪须分别核定。"
     scopeNote := "仅筛查转致条件，不确定处罚种类、并罚或程序优先。"
     assumptions := ["对同一行为两项定性均肯定的输入，暂缓两项处置判断并交复核。"]
     externalFacts := ["违反本法、构成违反治安管理行为、构成犯罪。"] },
   fun violation publicOrder crime =>
     let p := violation.and publicOrder
     let c := violation.and crime
     ⟨p, c, if publicOrder = .established ∧ crime = .established then (.undetermined, .undetermined)
       else (p, c)⟩⟩

theorem equipment_referral_routes (v p c : FactStatus) :
    (referral.expected v p c).screened =
      if p = .established ∧ c = .established then (.undetermined, .undetermined)
      else (p.and v, c.and v) := by
  cases v <;> cases p <;> cases c <;> rfl

example : (referral.expected .established .undetermined .established).screened =
    (.undetermined, .established) := rfl
example : response.expected .established .established .established .negated .undetermined =
    (.established, .established) := rfl

theorem equipment_referral_conditions (v p c : FactStatus) :
    let x := referral.expected v p c
    (x.publicOrderGround = .established ↔ v = .established ∧ p = .established) ∧
    (x.criminalGround = .established ↔ v = .established ∧ c = .established) ∧
    (x.publicOrderGround = .negated ↔ v = .negated ∨ p = .negated) ∧
    (x.criminalGround = .negated ↔ v = .negated ∨ c = .negated) := by
  simp only [referral, FactStatus.and_eq_established_iff, anyNo, and_self]

example : referral.expected .established .established .established =
    ⟨.established, .established, .undetermined, .undetermined⟩ := rfl

-- 按法条顺序锁定各主引及其全部辅引的位置。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let refs := fun (r : Interpretation.Reading LawSource.SourceText) =>
      pos r.source :: r.supporting.map (fun x => pos x.source)
    [refs prohibitions.reading,
     refs response.reading,
     refs aftermath.reading,
     refs principalDiscipline.reading,
     refs regulator.reading,
     refs referral.reading] =
    [[(70, "3")],
     [(71, "1")],
     [(73, "2")],
     [(89, "1"), (89, "1.1"), (89, "1.2")],
     [(94, "1"), (94, "1.11"), (94, "1.12")],
     [(98, "1")]] := rfl

end CnLaw.Semantics.Social.SpecialEquipment.AccidentResponse
