import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国疫苗管理法》从接收到接种后损害处理
2019-06-29 通过，2019-12-01 施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_dde03480953841a5912c864dc29003d0.html
第39、44、46、49条核接收、资质、记录与收费，第52、56、68条区分异常反应补偿与质量保险。
每次核同一批次、同一接种或同一损害。单项证据冲突记未定，分开输入的认定冲突另行检查。
-/
namespace CnLaw.Semantics.VaccineAdministration.Vaccination
open CnLaw CnLaw.Organization CnLaw.TimePeriod
open FactStatus

@[legal_auxiliary "化简三值析取的确证条件"]
private theorem either (x y : FactStatus) :
    x.or y = established ↔ x = established ∨ y = established := by
  cases x <;> cases y <;> decide

/-- 对疾控机构或接种单位的一次接收或购进，核对禁止与立即报告的共同触发条件。 -/
@[legal_model] def reception : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 39 "3"
       "疾病预防控制机构、接种单位接收或者购进疫苗时，应当索取本次运输、储存全过程温度监测记录，并保存至疫苗有效期满后不少于五年备查；对不能提供本次运输、储存全过程温度监测记录或者温度控制不符合要求的，不得接收或者购进，并应当立即向县级以上地方人民政府药品监督管理部门、卫生健康主管部门报告。"
     methods := [.literal]
     conclusion := "不能提供本次全过程温度记录或温控不合要求，任一项即同时触发禁收禁购和向两部门立即报告。"
     scopeNote := "仅核上述主体的共同触发条件，未触发不能推出准许接收。"
     externalFacts := ["能否提供本次运输和储存全过程温度监测记录、温度控制是否符合要求。"] },
   fun available compliant => available.not.or compliant.not⟩

theorem reception_trigger (r t : FactStatus) :
    reception.expected r t = established ↔ r = negated ∨ t = negated := by
  cases r <;> cases t <;> decide

example (t : FactStatus) :
    reception.expected undetermined t = undetermined ↔ t ≠ negated := by
  cases t <;> decide

/-- 第46条点名的接种信息，其他应记事项另核。 -/
@[legal_model, legal_non_action] inductive RecordField where
  | product | holder | packageId | expiry | time | vaccinator | recipient
  deriving DecidableEq

@[legal_model] def fields : LegalModel (List RecordField) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 46 "1"
       "医疗卫生人员应当按照国务院卫生健康主管部门的规定，真实、准确、完整记录疫苗的品种、上市许可持有人、最小包装单位的识别信息、有效期、接种时间、实施接种的医疗卫生人员、受种者等接种信息，确保接种信息可追溯、可查询。"
     methods := [.literal]
     conclusion := "七类信息逐项核对，等字保留其他应记信息。"
     scopeNote := "限医疗卫生人员的接种记录。" },
   [.product, .holder, .packageId, .expiry, .time, .vaccinator, .recipient]⟩

@[legal_model] def fieldsMapping : LegalModel.EnumerationMapping fields where
  entries := [("疫苗的品种", [.product]), ("上市许可持有人", [.holder]),
    ("最小包装单位的识别信息", [.packageId]), ("有效期", [.expiry]), ("接种时间", [.time]),
    ("实施接种的医疗卫生人员", [.vaccinator]), ("受种者", [.recipient])]

@[legal_model] def traceability : LegalModel
    ((RecordField → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := fields.reading.source
     methods := [.literal]
     conclusion := "各项依法真实准确完整记录，还须可追溯且可查询。"
     scopeNote := "保存时长独立核对。"
     externalFacts := ["各项记录质量、其余应记信息是否齐备合规、可追溯性和可查询性。"] },
   fun recorded other trace query =>
     (FactStatus.all (fields.expected.map recorded)).and (other.and (trace.and query))⟩

theorem trace_iff (r : RecordField → FactStatus) (o t q : FactStatus) :
    traceability.expected r o t q = established ↔
      (∀ field, r field = established) ∧ o = established ∧ t = established ∧ q = established := by
  have mem (field : RecordField) : field ∈ fields.expected := by cases field <;> decide
  simp only [traceability, and_eq_established_iff, all_eq_established_iff]
  constructor
  · exact fun h => ⟨fun x => h.1 _ (List.mem_map.mpr ⟨x, mem x, rfl⟩), h.2⟩
  · rintro ⟨h, rest⟩
    refine ⟨?_, rest⟩
    intro x hx
    obtain ⟨y, _, rfl⟩ := List.mem_map.mp hx
    exact h y

/-- 保存截止日指连续留存到该日结束。两种记录各以该疫苗有效期满日为锚。 -/
@[legal_model] def retention : LegalModel (Option Ymd → Option Ymd → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 46 "1"
       "接种记录应当保存至疫苗有效期满后不少于五年备查。"
     methods := [.literal, .systematic]
     supporting := [⟨reception.reading.source, .relatedProvision, "第39条第3款的温度记录同用此下限。"⟩]
     conclusion := "不少于包括届满当日，保存截止日不得早于有效期满后第五个周年日。"
     scopeNote := "仅核留存长度，不推定已索取或内容合格。"
     assumptions := ["按公历对应日，无对应日取月末，不作工作日顺延。"]
     externalFacts := ["疫苗有效期满日、记录连续保存截止日。"] },
   fun expiry kept =>
     match expiry.bind (fun d => d.addYearsClamped? 5), kept with
     | some last, some d =>
       if d.valid then ofBool (decide (last.toOrdinal ≤ d.toOrdinal)) else undetermined
     | _, _ => undetermined⟩

theorem retention_missing (d : Option Ymd) :
    retention.expected none d = undetermined ∧ retention.expected d none = undetermined := by
  refine ⟨rfl, ?_⟩
  simp only [retention]
  split <;> first | contradiction | rfl

theorem retention_invalid (d : Ymd) (bad : d.valid = false) (other : Option Ymd) :
    retention.expected (some d) other = undetermined ∧
    retention.expected other (some d) = undetermined := by
  constructor
  · simp [retention, Ymd.addYearsClamped?, bad]
  · simp only [retention]
    cases h : other.bind (fun x => x.addYearsClamped? 5) <;> simp [bad]

theorem retention_boundary (expiry last d : Ymd)
    (h : expiry.addYearsClamped? 5 = some last) (v : d.valid = true) :
    let check := retention.expected (some expiry)
    (d.toOrdinal + 1 = last.toOrdinal → check (some d) = negated) ∧
    check (some last) = established ∧
    (d.toOrdinal = last.toOrdinal + 1 → check (some d) = established) ∧
    (check (some d) = established ↔ last.toOrdinal ≤ d.toOrdinal) := by
  have vl := (addYearsClamped?_valid h).2
  simp [retention, h, v, vl]
  by_cases le : last.toOrdinal ≤ d.toOrdinal <;> simp [le, ofBool] <;> omega

example : retention.expected (some ⟨2024, 2, 29⟩) (some ⟨2029, 2, 28⟩) = established := by decide

@[legal_model, legal_non_action] inductive Requirement where
  | licence | staff | cold
  deriving DecidableEq

@[legal_model] def requirements : LegalModel (List Requirement) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 44 "1"
       "接种单位应当具备下列条件："
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 44 "1.1"
       "（一）取得医疗机构执业许可证；", .relatedProvision, "执业许可。"⟩,
       ⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 44 "1.2"
       "（二）具有经过县级人民政府卫生健康主管部门组织的预防接种专业培训并考核合格的医师、护士或者乡村医生；", .relatedProvision, "培训及考核须落在同一从业人员。"⟩,
       ⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 44 "1.3"
       "（三）具有符合疫苗储存、运输管理规范的冷藏设施、设备和冷藏保管制度。", .relatedProvision, "设施、设备、制度并列。"⟩]
     conclusion := "三项条件须同时满足。"
     scopeNote := "只核接种单位的法定条件。" },
   [.licence, .staff, .cold]⟩

@[legal_model] def requirementsMapping : LegalModel.EnumerationMapping requirements where
  entries := [("医疗机构执业许可证", [.licence]),
    ("预防接种专业培训并考核合格", [.staff]),
    ("冷藏设施、设备和冷藏保管制度", [.cold])]

/-- 每个职业栏表示至少一名该类人员受规定培训且本人考核合格。 -/
@[legal_model] structure UnitFacts where
  licensed : FactStatus
  physician : FactStatus
  nurse : FactStatus
  villageDoctor : FactStatus
  facilities : FactStatus
  equipment : FactStatus
  custodySystem : FactStatus

@[legal_model] def qualification : LegalModel (UnitFacts → FactStatus) :=
  ⟨{ source := requirements.reading.source
     methods := [.literal]
     supporting := requirements.reading.supporting
     conclusion := "人员按或者择一，三类冷藏要求均须符合规范。"
     scopeNote := "不推定已获指定或已备案。"
     externalFacts := ["执业许可证、各职业中有无经县级人民政府卫生健康主管部门组织的培训并考核合格者、各项冷藏条件合规性。"] },
   fun f =>
     let check : Requirement → FactStatus
       | .licence => f.licensed
       | .staff => f.physician.or (f.nurse.or f.villageDoctor)
       | .cold => f.facilities.and (f.equipment.and f.custodySystem)
     FactStatus.all (requirements.expected.map check)⟩

theorem qualification_iff (f : UnitFacts) :
    qualification.expected f = established ↔
      f.licensed = established ∧
      (f.physician = established ∨ f.nurse = established ∨ f.villageDoctor = established) ∧
      f.facilities = established ∧ f.equipment = established ∧ f.custodySystem = established := by
  simp [qualification, requirements, FactStatus.all, and_eq_established_iff, either]

/-- 第一项核免疫规划指定路径，第二项核非免疫规划承担资格，第三项核已承担时的备案缺口。 -/
@[legal_model] def assignment :
    LegalModel (UnitFacts → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 44 "2"
       "县级以上地方人民政府卫生健康主管部门指定符合条件的医疗机构承担责任区域内免疫规划疫苗接种工作。符合条件的医疗机构可以承担非免疫规划疫苗接种工作，并应当报颁发其医疗机构执业许可证的卫生健康主管部门备案。"
     methods := [.literal, .systematic]
     supporting := [⟨requirements.reading.source, .relatedProvision, "第一款的三项条件。"⟩]
     conclusion := "免疫规划另核指定。非免疫规划可以承担，承担后另查备案，备案不代替资格。"
     scopeNote := "限医疗机构。备案缺口仅核符合条件且承担非免疫规划工作的情形，不推断其他责任。"
     externalFacts := ["县级以上地方卫生健康主管部门对责任区域的指定、实际承担非免疫规划工作、向发证主管部门备案。"] },
   fun f designated undertaking filed =>
     let q := qualification.expected f
     (q.and designated, q, q.and (undertaking.and filed.not))⟩

theorem independent_filing (f : UnitFacts) (d u b : FactStatus) :
    let r := assignment.expected f d u b
    (r.1 = established ↔ qualification.expected f = established ∧ d = established) ∧
    (r.2.2 = established ↔ r.2.1 = established ∧ u = established ∧ b = negated) := by
  cases b <;> simp [assignment, and_eq_established_iff, FactStatus.not]

/-- 规划外资格在三种证据状态下都只取决于机构条件。 -/
theorem nonprogramme_qualification_eq (f : UnitFacts) (d u b : FactStatus) :
    (assignment.expected f d u b).2.1 = qualification.expected f := by
  rfl

/-- 直接从机构条件、实际承担和备案事实核对备案缺口，指定状态不参与判断。 -/
theorem nonprogramme_filing_eq (f : UnitFacts) (d u b : FactStatus) :
    (assignment.expected f d u b).2.2 =
      (qualification.expected f).and (u.and b.not) := by
  rfl

-- 仅护士合格，其余条件齐备。若两项都误加指定条件，后两项会同时变为否定。
example :
    let f : UnitFacts := ⟨established, negated, established, negated,
      established, established, established⟩
    assignment.expected f negated established negated = (negated, established, established) := by
  rfl

/-- 规划内为确证，规划外为否定。第一项是任意收费违反禁令，第二项是两类费用有收费依据。 -/
@[legal_model] def fees : LegalModel (FactStatus → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 49 "1"
       "接种单位接种免疫规划疫苗不得收取任何费用。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 49 "2"
       "接种单位接种非免疫规划疫苗，除收取疫苗费用外，还可以收取接种服务费。", .relatedProvision, "规划外的疫苗费与可选服务费。"⟩]
     conclusion := "规划内任何正额收费均违反禁令。规划外可收疫苗费和接种服务费。"
     scopeNote := "仅限接种单位，第二项不确认任何具体金额或其他收费合法。"
     externalFacts := ["按第97条核定类别，实际总收费以分计。"] },
   fun planned total =>
     (planned.and (match total with
       | some n => ofBool (decide (0 < n))
       | none => undetermined), planned.not)⟩

theorem fee_boundary (n : Nat) :
    fees.expected established (some 0) = (negated, negated) ∧
    fees.expected established (some (n+1)) = (established, negated) ∧
    fees.expected negated (some n) = (negated, established) ∧
    fees.expected undetermined (some (n+1)) = (undetermined, undetermined) := by
  cases n <;> exact ⟨rfl, rfl, rfl, rfl⟩

theorem missing_fee (p : FactStatus) :
    (fees.expected p none).1 = undetermined ↔ p ≠ negated := by cases p <;> decide

@[legal_model, legal_non_action] inductive Exclusion where
  | ordinary | quality | practice | coincidence | contraindication | psychogenic
  deriving DecidableEq

@[legal_model] def exceptions : LegalModel (List Exclusion) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2"
       "下列情形不属于预防接种异常反应："
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2.1"
       "（一）因疫苗本身特性引起的接种后一般反应；", .relatedProvision, "一般反应。"⟩,
       ⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2.2"
       "（二）因疫苗质量问题给受种者造成的损害；", .relatedProvision, "质量致害。"⟩,
       ⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2.3"
       "（三）因接种单位违反预防接种工作规范、免疫程序、疫苗使用指导原则、接种方案给受种者造成的损害；", .relatedProvision, "违规致害。"⟩,
       ⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2.4"
       "（四）受种者在接种时正处于某种疾病的潜伏期或者前驱期，接种后偶合发病；", .relatedProvision, "特定病程并偶合发病。"⟩,
       ⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2.5"
       "（五）受种者有疫苗说明书规定的接种禁忌，在接种前受种者或者其监护人未如实提供受种者的健康状况和接种禁忌等情况，接种后受种者原有疾病急性复发或者病情加重；", .relatedProvision, "禁忌、未如实提供情况及后果并存。"⟩,
       ⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2.6"
       "（六）因心理因素发生的个体或者群体的心因性反应。", .relatedProvision, "个体或群体。"⟩]
     conclusion := "任一完整情形成立即在排除之列。"
     scopeNote := "限同一受种者同一损害。" },
   [.ordinary, .quality, .practice, .coincidence, .contraindication, .psychogenic]⟩

@[legal_model] def exceptionsMapping : LegalModel.EnumerationMapping exceptions where
  entries := [("接种后一般反应", [.ordinary]),
    ("疫苗质量问题", [.quality]),
    ("接种单位违反预防接种工作规范", [.practice]),
    ("接种后偶合发病", [.coincidence]),
    ("疫苗说明书规定的接种禁忌", [.contraindication]),
    ("心因性反应", [.psychogenic])]

/-- 对同一损害分项核定。质量与违规栏均要求因果关系，一般反应和心因性反应含法定成因。 -/
@[legal_model] structure Findings where
  ordinary : FactStatus
  qualityHarm : FactStatus
  practiceHarm : FactStatus
  latentOrProdromal : FactStatus
  coincidentalOnset : FactStatus
  contraindicated : FactStatus
  nondisclosure : FactStatus
  relapseOrWorse : FactStatus
  psychogenic : FactStatus

@[legal_model] def excluded : LegalModel (Findings → FactStatus) :=
  ⟨{ source := exceptions.reading.source
     methods := [.literal]
     supporting := exceptions.reading.supporting
     conclusion := "第4项要求接种时病程及接种后偶合发病，第5项要求说明书禁忌、接种前未如实提供情况及接种后原病急性复发或加重。"
     scopeNote := "只核排除事由，六项均否也不直接认定异常反应。"
     externalFacts := ["分项核定因果关系、病程、说明书禁忌、受种者或监护人告知及接种后病情。"] },
   fun f =>
     let check : Exclusion → FactStatus
       | .ordinary => f.ordinary
       | .quality => f.qualityHarm
       | .practice => f.practiceHarm
       | .coincidence => f.latentOrProdromal.and f.coincidentalOnset
       | .contraindication => f.contraindicated.and (f.nondisclosure.and f.relapseOrWorse)
       | .psychogenic => f.psychogenic
     (exceptions.expected.map check).foldr FactStatus.or negated⟩

theorem exclusion_iff (f : Findings) :
    excluded.expected f = established ↔
      f.ordinary = established ∨ f.qualityHarm = established ∨ f.practiceHarm = established ∨
      (f.latentOrProdromal = established ∧ f.coincidentalOnset = established) ∨
      (f.contraindicated = established ∧ f.nondisclosure = established ∧
        f.relapseOrWorse = established) ∨ f.psychogenic = established := by
  simp [excluded, exceptions, either, and_eq_established_iff]

/-- 反例：即使有禁忌且原病加重，也须核实接种前的信息提供情况。 -/
theorem disclosure_matters (d : FactStatus) :
    excluded.expected ⟨negated, negated, negated, negated, negated, established,
      d, established, negated⟩ = d := by cases d <;> rfl

/-- 正面定义的联合事实与排除项相抵触时，不采信任一结论。 -/
@[legal_model] def reaction :
    LegalModel (Findings → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "1"
       "预防接种异常反应，是指合格的疫苗在实施规范接种过程中或者实施规范接种后造成受种者机体组织器官、功能损害，相关各方均无过错的药品不良反应。"
     methods := [.literal, .systematic]
     supporting := [⟨exceptions.reading.source, .relatedProvision, "第二款的独立排除事由。"⟩]
     conclusion := "合格疫苗规范接种中或接种后造成规定损害、属药品不良反应、各方均无过错，且排除项均否，才肯定归类。"
     scopeNote := "正反条件同时确证，或合格规范致害与质量、违规致害相抵触时未决。"
     externalFacts := ["合格疫苗规范接种的时点及组织器官或功能损害因果整体、药品不良反应性质、各方均无过错。"] },
   fun f injury adverse faultless =>
     let positive := injury.and (adverse.and faultless)
     let barred := excluded.expected f
     if (positive = established ∧ barred = established) ∨
        (injury = established ∧ (f.qualityHarm = established ∨ f.practiceHarm = established))
     then undetermined
     else positive.and barred.not⟩

theorem reaction_iff (f : Findings) (i a n : FactStatus) :
    reaction.expected f i a n = established ↔
      (i = established ∧ a = established ∧ n = established) ∧ excluded.expected f = negated := by
  have clear (h : excluded.expected f = negated) :
      f.qualityHarm ≠ established ∧ f.practiceHarm ≠ established := by
    have hn : excluded.expected f ≠ established := by rw [h]; decide
    simp only [ne_eq, exclusion_iff] at hn
    exact ⟨fun e => hn (.inr (.inl e)), fun e => hn (.inr (.inr (.inl e)))⟩
  simp only [reaction]
  cases e : excluded.expected f with
  | negated => simp [and_eq_established_iff, (clear e).1, (clear e).2, FactStatus.not]
  | established | undetermined => split <;> simp [and_eq_established_iff, FactStatus.not]

theorem conflicting_reaction (f : Findings) (h : excluded.expected f = established) :
    reaction.expected f established established established = undetermined := by
  simp only [reaction, h, established_and, and_self, true_or, ite_true]

/-- 同一损害的认定材料。不能排除须有独立判断，不能由缺证推得。 -/
@[legal_model] structure Claim where
  findings : Findings
  qualifyingInjury : FactStatus
  adverse : FactStatus
  faultless : FactStatus
  cannotExclude : FactStatus
  timelyDamage : FactStatus

@[legal_model] def compensation : LegalModel (Claim → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 56 "1"
       "国家实行预防接种异常反应补偿制度。实施接种过程中或者实施接种后出现受种者死亡、严重残疾、器官组织损伤等损害，属于预防接种异常反应或者不能排除的，应当给予补偿。补偿范围实行目录管理，并根据实际情况进行动态调整。"
     methods := [.literal, .systematic]
     supporting := [⟨reaction.reading.source, .relatedProvision, "第52条定义。"⟩,
       ⟨exceptions.reading.source, .relatedProvision, "第52条排除项。"⟩]
     conclusion := "接种中或接种后出现规定损害，属于异常反应或经核定不能排除均可触发。"
     scopeNote := "归类已有确定结论却又报不能排除，或正反证据抵触时交复核。不按目录命中与否推定因果。"
     externalFacts := ["接种过程中或接种后出现死亡、严重残疾、器官组织损伤等损害（结合动态目录和个案资料核定）、不能排除的专业判断。"] },
   fun c =>
     let r := reaction.expected c.findings c.qualifyingInjury c.adverse c.faultless
     if (excluded.expected c.findings = established ∧ r = undetermined) ∨
         (r ≠ undetermined ∧ c.cannotExclude = established) then undetermined
     else c.timelyDamage.and (r.or c.cannotExclude)⟩

theorem cannot_exclude_route (c : Claim)
    (h : excluded.expected c.findings = negated) (i : c.qualifyingInjury = undetermined)
    (a : c.adverse = established) (n : c.faultless = established) :
    compensation.expected c = established ↔
      c.timelyDamage = established ∧ c.cannotExclude = established := by
  simp [compensation, reaction, h, i, a, n, and_eq_established_iff, either, FactStatus.not,
    and_established]

/-- 两个分量分别是省级财政从预防接种经费安排、相关持有人承担。 -/
@[legal_model] def funding : LegalModel (Claim → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 56 "2"
       "接种免疫规划疫苗所需的补偿费用，由省、自治区、直辖市人民政府财政部门在预防接种经费中安排；接种非免疫规划疫苗所需的补偿费用，由相关疫苗上市许可持有人承担。"
     methods := [.literal, .systematic]
     supporting := [⟨compensation.reading.source, .relatedProvision, "先核补偿触发。"⟩]
     conclusion := "免疫规划由省级财政安排，非免疫规划由相关持有人承担。"
     scopeNote := "只分配本条补偿费用，不处理商业保险给付。"
     externalFacts := ["与收费相同的疫苗类别。"] },
   fun c planned =>
     let due := compensation.expected c
     (due.and planned, due.and planned.not)⟩

theorem funding_routes (c : Claim) (p : FactStatus) :
    ((funding.expected c p).1 = established ↔ compensation.expected c = established ∧ p = established) ∧
    ((funding.expected c p).2 = established ↔ compensation.expected c = established ∧ p = negated) := by
  cases p <;> simp [funding, and_eq_established_iff, FactStatus.not]

theorem unknown_category (c : Claim) (h : compensation.expected c = established) (n : Nat) :
    funding.expected c undetermined = (undetermined, undetermined) ∧
    (fees.expected undetermined (some (n+1))).1 = undetermined := by
  rw [funding]
  simp only [h, established_and]
  exact ⟨rfl, rfl⟩

/-- 对相关持有人的投保履行与保险公司赔付分开检查。第三项仅比较拟赔付额和承保限额（分）。 -/
@[legal_model] def insurance :
    LegalModel (Findings → FactStatus → Option (Nat × Nat) → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_069", "2019-12-01"⟩ 68 "2"
       "疫苗上市许可持有人应当按照规定投保疫苗责任强制保险。因疫苗质量问题造成受种者损害的，保险公司在承保的责任限额内予以赔付。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_069", "2019-12-01"⟩ 52 "2.2"
       "（二）因疫苗质量问题给受种者造成的损害；", .relatedProvision, "共用疫苗质量致害事实。"⟩]
     conclusion := "持有人投保义务不以已发生损害为条件。对有相应承保的质量致害，另核拟赔付是否在限额内。"
     scopeNote := "第一项查未按规定投保，第二项查已按规定投保且质量致害，第三项只核数值。不判断保单效力、实赔额或免责。"
     externalFacts := ["相关持有人是否按规定投保本次风险、质量致害、拟赔付额和承保责任限额。"] },
   fun f insured amounts =>
     (insured.not, insured.and f.qualityHarm,
       match amounts with
       | none => undetermined
       | some (payment, limit) => ofBool (decide (payment ≤ limit)))⟩

theorem coverage_limits (f : Findings) (i : FactStatus) (n : Nat) :
    let test := fun amounts => (insurance.expected f i amounts).2.2
    test none = undetermined ∧ test (some (0, 0)) = established ∧
    test (some (n, n+1)) = established ∧ test (some (n, n)) = established ∧
    test (some (n+1, n)) = negated := by
  simp [insurance, ofBool, Nat.not_succ_le_self]

/-- 对任意已知金额分别刻画限内与超限，缺数时的未定结论见 coverage_limits。 -/
theorem insurance_payment_limit_iff (f : Findings) (i : FactStatus) (payment limit : Nat) :
    let result := (insurance.expected f i (some (payment, limit))).2.2
    (result = established ↔ payment ≤ limit) ∧ (result = negated ↔ limit < payment) := by
  by_cases h : payment ≤ limit
  · simp [insurance, ofBool, h, Nat.not_lt_of_ge h]
  · simp [insurance, ofBool, h, Nat.lt_of_not_ge h]

-- 只识别恰好多一分会把这个超限两分的输入误判为限内。
example (f : Findings) (i : FactStatus) :
    (insurance.expected f i (some (102, 100))).2.2 = negated := by
  rfl

example (f : Findings) (m : Option (Nat × Nat)) :
    (insurance.expected f negated m).1 = established ∧
    (insurance.expected f negated m).2.1 = negated := by exact ⟨rfl, rfl⟩

/-- 同一质量致害触发排除项和已投保的质量风险，不能排除的反向认定须送复核。 -/
theorem quality_routes (c : Claim) (q : c.findings.qualityHarm = established)
    (m : Option (Nat × Nat)) :
    excluded.expected c.findings = established ∧
    (insurance.expected c.findings established m).2.1 = established ∧
    (c.cannotExclude = established → compensation.expected c = undetermined) := by
  have e := (exclusion_iff c.findings).mpr (.inr (.inl q))
  refine ⟨e, by simp [insurance, q, established_and], ?_⟩
  intro h
  simp only [compensation, reaction, e, h, q, true_or, and_true, and_eq_established_iff]
  cases c.qualifyingInjury <;> cases c.adverse <;> cases c.faultless <;> rfl

-- 同一损害仅调整专业判断，检验缺证、不能排除及相互抵触三种情形。
example :
    let f : Findings := ⟨negated, negated, negated, negated, negated, negated,
      negated, negated, negated⟩
    let c : Claim := ⟨f, undetermined, established, established, undetermined, established⟩
    let confirmed := { c with qualifyingInjury := established, cannotExclude := negated }
    compensation.expected c = undetermined ∧
    compensation.expected { confirmed with cannotExclude := established } = undetermined ∧
    funding.expected { c with cannotExclude := established } established = (established, negated) ∧
    funding.expected confirmed negated = (negated, established) ∧
    compensation.expected { confirmed with findings := { f with qualityHarm := established } } =
      undetermined ∧
    compensation.expected { c with qualifyingInjury := negated, cannotExclude := established } =
      undetermined := by decide

-- 核对条号，尤其防止同条多项和跨条辅引在编辑中错位。此处不代替原文核查。
example :
    let refs := [reception.reading, fields.reading, retention.reading, requirements.reading,
      assignment.reading, fees.reading, exceptions.reading, reaction.reading,
      compensation.reading, funding.reading, insurance.reading]
    refs.map (fun r => r.source.provision.article) =
      [39, 46, 46, 44, 44, 49, 52, 52, 56, 56, 68] ∧
    refs.map (fun r => r.supporting.map (fun s => s.source.provision.article)) =
      [[], [], [39], [44, 44, 44], [44], [49], [52, 52, 52, 52, 52, 52],
       [52], [52, 52], [56], [52]] := by exact ⟨rfl, rfl⟩

end CnLaw.Semantics.VaccineAdministration.Vaccination
