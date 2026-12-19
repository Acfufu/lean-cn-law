import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国残疾人保障法》康复、社会保障与无障碍环境
2018-10-26 修正版。第17条核机构训练，第47至49条分查个人与家庭保障，
第53、55、58条区分设施、服务及携犬人义务。只核所引分句。
同一事实的证据不全或互相抵触填未定。否定只针对所问要件，不裁断整体待遇。
-/

namespace CnLaw.Semantics.Social.DisabilityRehabSecurity.SupportAndAccess
open CnLaw CnLaw.Organization CnLaw.Semantics.Constitution.LocalOrgans

/-- 只有适用对象明确时才进一步评价。 -/
@[legal_model] def assess (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_model, legal_non_action] inductive Provider where
  | education -- 残疾人教育机构
  | welfare -- 福利性单位
  | other -- 其他为残疾人服务的机构
  deriving DecidableEq

@[legal_model] def providers :
    LegalModel (List Provider) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 17 "3"
        "残疾人教育机构、福利性单位和其他为残疾人服务的机构"
     methods := [.literal]
     conclusion := "其他机构也须为残疾人服务。"
     scopeNote := "只列第三款的机构。" },
   [.education, .welfare, .other]⟩

@[legal_model] def providersTerms : LegalModel.EnumerationMapping providers :=
  { entries := [("残疾人教育机构", [.education]),
                ("福利性单位", [.welfare]),
                ("其他为残疾人服务的机构", [.other])] }

@[legal_model] def training :
    LegalModel (Option Provider → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 17 "3"
        "残疾人教育机构、福利性单位和其他为残疾人服务的机构，应当创造条件，开展康复训练活动。"
     methods := [.literal]
     conclusion := "创造条件和实际开展训练都要核实。"
     scopeNote := "不能归类时不评价履行。"
     externalFacts := ["机构类别、是否创造条件及是否开展康复训练。"] },
   fun provider prepared held =>
     provider.elim .undetermined fun p =>
       assess (.ofBool (providers.expected.contains p)) (prepared.and held)⟩

/-- 适格机构须兼有条件和活动，主体待核时不作履行判断。 -/
theorem training_iff (p : Provider) (a b : FactStatus) :
    (training.expected (some p) a b = .established ↔ a = .established ∧ b = .established) ∧
    training.expected none a b = .undetermined := by
  cases p <;> exact ⟨FactStatus.and_eq_established_iff a b, rfl⟩

/-- 第一项为法条对象，第二项再核国家有关规定。 -/
@[legal_model] def insurance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 47 "3"
        "对生活确有困难的残疾人，按照国家有关规定给予社会保险补贴。"
     methods := [.literal]
     conclusion := "生活确有困难限定补贴对象，具体给付另须按国家有关规定核对。"
     scopeNote := "不以所在单位是否提供帮助作为额外条件。"
     externalFacts := ["残疾、生活确有困难、按国家有关规定核定的补贴条件。"] },
   fun disabled hardship rules =>
     let eligible := disabled.and hardship
     (eligible, assess eligible rules)⟩

@[legal_model, legal_non_action] inductive Relief where
  | living -- 生活
  | education -- 教育
  | housing -- 住房
  | other -- 其他社会救助
  deriving DecidableEq

@[legal_model] def reliefKinds :
    LegalModel (List Relief) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 48 "1"
        "生活、教育、住房和其他社会救助"
     methods := [.literal]
     conclusion := "保留其他社会救助类别。"
     scopeNote := "其他项目须另核是否属于社会救助。" },
   [.living, .education, .housing, .other]⟩

@[legal_model] def reliefKindsTerms : LegalModel.EnumerationMapping reliefKinds :=
  { entries := [("生活", [.living]),
                ("教育", [.education]),
                ("住房", [.housing]),
                ("其他社会救助", [.other])] }

@[legal_model] def relief :
    LegalModel (FactStatus → FactStatus → Option Relief → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 48 "1"
        "各级人民政府对生活确有困难的残疾人，通过多种渠道给予生活、教育、住房和其他社会救助。"
     methods := [.literal]
     conclusion := "生活确有困难者可核各类救助，本款未列先享受低保的条件。"
     scopeNote := "仅核对象和项目范围，不评价渠道数量或个案金额。"
     externalFacts := ["残疾、生活确有困难、已确认所属的救助类别。"] },
   fun disabled hardship kind =>
     (disabled.and hardship).and (kind.elim .undetermined fun k =>
       .ofBool (reliefKinds.expected.contains k))⟩

theorem hardship_routes (d h r : FactStatus) (k : Relief) :
    ((insurance.expected d h r).2 = .established ↔
      d = .established ∧ h = .established ∧ r = .established) ∧
    (relief.expected d h (some k) = .established ↔
      d = .established ∧ h = .established) := by
  cases k <;> cases d <;> cases h <;> cases r <;> decide

/-- 国家规定的核定结果只影响给付。无生活困难时，首项不能恒为肯定。 -/
theorem insurance_target_exact (d h r : FactStatus) :
    insurance.expected d h r =
      (d.and h, if d.and h = .established then r else .undetermined) := by
  rfl

example : insurance.expected .established .negated .established =
    (.negated, .undetermined) := by rfl

theorem pending_rules (k : Relief) :
    insurance.expected .established .established .undetermined = (.established, .undetermined) ∧
    relief.expected .established .established (some k) = .established := by
  cases k <;> decide

theorem unknown_relief (d h : FactStatus) :
    relief.expected d h none = .undetermined ↔ d ≠ .negated ∧ h ≠ .negated := by
  cases d <;> cases h <;> decide

/-- 第一项核家庭条件，第二项核该地方政府是否负另采措施的义务。 -/
@[legal_model] def household :
    LegalModel (FactStatus → FactStatus → FactStatus → OrgRef → Option Level → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 48 "2"
        "县级以上地方人民政府对享受最低生活保障待遇后生活仍有特别困难的残疾人家庭，应当采取其他措施保障其基本生活。"
     methods := [.literal]
     conclusion := "已享受低保和此后仍有特别困难须同时成立。县级以上含县级。"
     scopeNote := "低保后的特别困难以享受待遇为时间前提。记录矛盾时未定。"
     externalFacts := ["残疾人家庭、已享受低保、此后仍特别困难、机关类别与地方层级。"] },
   fun family received still g level =>
     let target := if received = .negated ∧ still = .established then .undetermined
                   else family.and (received.and still)
     let duty := if g = .organizationType localGovernmentType then
                   match level with
                   | some .county | some .aboveCounty => target
                   | _ => .undetermined
                 else .undetermined
     (target, duty)⟩

/-- 先排除低保记录矛盾。机关层级不足时，仍能确认符合条件的家庭。 -/
theorem household_target_exact (f r h : FactStatus) (g : OrgRef) (l : Option Level) :
    let target : FactStatus := if r = .negated ∧ h = .established then .undetermined
                               else f.and (r.and h)
    household.expected f r h g l =
      (target, if g = .organizationType localGovernmentType ∧
        (l = some .county ∨ l = some .aboveCounty) then target else .undetermined) := by
  by_cases hg : g = .organizationType localGovernmentType
  · subst g
    cases l with
    | none => rfl
    | some v => cases v <;> rfl
  · simp [household, hg]

example : household.expected .established .established .established
    (.organizationType localGovernmentType) (some .belowCounty) =
    (.established, .undetermined) := by rfl

theorem household_iff (f r h : FactStatus) (g : OrgRef) (l : Option Level) :
    (household.expected f r h g l).2 = .established ↔
      f = .established ∧ r = .established ∧ h = .established ∧
      g = .organizationType localGovernmentType ∧ (l = some .county ∨ l = some .aboveCounty) := by
  by_cases hg : g = .organizationType localGovernmentType
  · subst g
    cases l with
    | none => simp [household]
    | some v => cases v <;> cases f <;> cases r <;> cases h <;> decide
  · simp [household, hg]

/-- 先后记录矛盾、层级不明和低于县级均不能认定该机关的另采措施义务。 -/
theorem household_limits (f r h : FactStatus) (g : OrgRef) (l : Option Level) :
    household.expected f .negated .established g l = (.undetermined, .undetermined) ∧
    (household.expected f r h g none).2 = .undetermined ∧
    (household.expected f r h g (some .belowCounty)).2 = .undetermined := by
  by_cases hg : g = .organizationType localGovernmentType <;>
    cases l <;> simp [household, hg] <;> rename_i v <;> cases v <;> rfl

@[legal_model, legal_non_action] inductive MedicalNeed where
  | basic -- 基本医疗
  | rehab -- 康复服务
  | fitting -- 配置
  | replacement -- 更换
  deriving DecidableEq

@[legal_model] def medicalKinds :
    LegalModel (List MedicalNeed) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 48 "3"
        "基本医疗、康复服务、必要的辅助器具的配置和更换"
     methods := [.literal]
     conclusion := "配置和更换共享器具必要性限定。"
     scopeNote := "基本医疗和康复服务独立列出。" },
   [.basic, .rehab, .fitting, .replacement]⟩

@[legal_model] def medicalKindsTerms : LegalModel.EnumerationMapping medicalKinds :=
  { entries := [("基本医疗", [.basic]),
                ("康复服务", [.rehab]),
                ("配置", [.fitting]),
                ("更换", [.replacement])] }

@[legal_model] def medical :
    LegalModel (FactStatus → FactStatus → MedicalNeed → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 48 "3"
        "各级人民政府对贫困残疾人的基本医疗、康复服务、必要的辅助器具的配置和更换，应当按照规定给予救助。"
     methods := [.literal]
     conclusion := "贫困是共同条件，必要性只修饰辅助器具。"
     scopeNote := "核救助对象与事项，按规定实际给付另核。"
     externalFacts := ["残疾、贫困、申请事项及辅助器具是否必要。"] },
   fun disabled poor need necessary =>
     let item := match need with
       | .basic | .rehab => FactStatus.established
       | .fitting | .replacement => necessary
     (disabled.and poor).and ((FactStatus.ofBool (medicalKinds.expected.contains need)).and item)⟩

theorem medical_iff (d p n : FactStatus) (k : MedicalNeed) :
    medical.expected d p k n = .established ↔
      d = .established ∧ p = .established ∧ (k = .basic ∨ k = .rehab ∨ n = .established) := by
  cases k <;> cases d <;> cases p <;> cases n <;> decide

@[legal_model] def nursing :
    LegalModel (FactStatus → FactStatus → OrgRef → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 48 "4"
        "对生活不能自理的残疾人，地方各级人民政府应当根据情况给予护理补贴。"
     methods := [.literal]
     conclusion := "对象取决于生活不能自理，各地方层级均可核，另查具体情况。"
     scopeNote := "不移用贫困或低保门槛，不推定补贴数额。"
     externalFacts := ["残疾、生活不能自理、政府类别和根据情况核实的给付条件。"] },
   fun disabled dependent g circumstances =>
     let target := disabled.and dependent
     (target, if g = .organizationType localGovernmentType then assess target circumstances
              else .undetermined)⟩

/-- 具体情况待核不影响认定生活不能自理的残疾人属于护理补贴对象。 -/
theorem nursing_target_exact (d a c : FactStatus) (g : OrgRef) :
    nursing.expected d a g c =
      (d.and a, if g = .organizationType localGovernmentType ∧ d.and a = .established
        then c else .undetermined) := by
  by_cases hg : g = .organizationType localGovernmentType <;> simp [nursing, assess, hg]

example : nursing.expected .established .established
    (.organizationType localGovernmentType) .undetermined =
    (.established, .undetermined) := by rfl

theorem nursing_iff (d a c : FactStatus) (g : OrgRef) :
    (nursing.expected d a g c).2 = .established ↔
      g = .organizationType localGovernmentType ∧ d = .established ∧ a = .established ∧
      c = .established := by
  by_cases h : g = .organizationType localGovernmentType <;>
    simp [nursing, h] <;> cases d <;> cases a <;> cases c <;> decide

@[legal_model] def maintenance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 49 "1"
        "地方各级人民政府对无劳动能力、无扶养人或者扶养人不具有扶养能力、无生活来源的残疾人，按照规定予以供养。"
     methods := [.literal]
     conclusion := "无劳动能力、扶养条件和无生活来源须并存。无扶养人与已有扶养人不具扶养能力择一。"
     scopeNote := "只核地方各级人民政府供养的对象。无扶养人与已有扶养人无能力同时确证时资料冲突。"
     externalFacts := ["残疾、无劳动能力、无扶养人、有扶养人但不具有扶养能力、无生活来源。"] },
   fun disabled unable absent incapable noIncome =>
     if absent = .established ∧ incapable = .established then .undetermined
     else (disabled.and unable).and ((absent.or incapable).and noIncome)⟩

/-- 两种扶养情形任一有证据且不冲突即可，另两项匮乏条件仍须并存。 -/
theorem maintenance_iff (d u a i n : FactStatus) :
    maintenance.expected d u a i n = .established ↔
      d = .established ∧ u = .established ∧ n = .established ∧
        ((a = .established ∧ i ≠ .established) ∨ (i = .established ∧ a ≠ .established)) := by
  cases a <;> cases i <;> cases d <;> cases u <;> cases n <;> decide

theorem contradictory_support (d u n : FactStatus) :
    maintenance.expected d u .established .established n = .undetermined := by rfl

@[legal_model, legal_non_action] inductive CareActor where
  | support -- 供养
  | entrusted -- 托养机构
  | staff -- 其工作人员
  deriving DecidableEq

@[legal_model] def careActors :
    LegalModel (List CareActor) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 49 "3"
        "残疾人供养、托养机构及其工作人员"
     methods := [.literal]
     conclusion := "工作人员须属于相应供养或托养机构。"
     scopeNote := "限本款禁止规范的主体。" },
   [.support, .entrusted, .staff]⟩

@[legal_model] def careActorsTerms : LegalModel.EnumerationMapping careActors :=
  { entries := [("供养", [.support]),
                ("托养机构", [.entrusted]),
                ("其工作人员", [.staff])] }

@[legal_model] def abuse :
    LegalModel (Option CareActor → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 49 "3"
        "残疾人供养、托养机构及其工作人员不得侮辱、虐待、遗弃残疾人。"
     methods := [.literal]
     conclusion := "侮辱、虐待、遗弃中任一成立即可触犯本款禁令。"
     scopeNote := "不得由供养资格反推是否受保护。不判断处分或处罚。"
     externalFacts := ["机构或其工作人员身份、对象是否为残疾人、三种行为事实。"] },
   fun actor disabled insult mistreat abandon =>
     actor.elim .undetermined fun a =>
       assess ((FactStatus.ofBool (careActors.expected.contains a)).and disabled)
         (insult.or (mistreat.or abandon))⟩

theorem abuse_iff (a : CareActor) (i m b : FactStatus) :
    abuse.expected (some a) .established i m b = .established ↔
      i = .established ∨ m = .established ∨ b = .established := by
  cases a <;> cases i <;> cases m <;> cases b <;> decide

theorem abuse_scope (a : Option CareActor) (d i m b : FactStatus)
    (h : a = none ∨ d ≠ .established) :
    abuse.expected a d i m b = .undetermined := by
  cases a with
  | none => rfl
  | some v => cases v <;> cases d <;> first | rfl | simp at h

@[legal_model, legal_non_action] inductive Work where
  | newBuild -- 新建
  | alteration -- 改建
  | extension -- 扩建
  deriving DecidableEq

@[legal_model] def works :
    LegalModel (List Work) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 53 "2"
        "新建、改建和扩建"
     methods := [.literal]
     conclusion := "三类工程均须核查。"
     scopeNote := "工程类型不决定设施类别。" },
   [.newBuild, .alteration, .extension]⟩

@[legal_model] def worksTerms : LegalModel.EnumerationMapping works :=
  { entries := [("新建", [.newBuild]),
                ("改建", [.alteration]),
                ("扩建", [.extension])] }

@[legal_model, legal_non_action] inductive Facility where
  | building -- 建筑物
  | road -- 道路
  | transport -- 交通设施
  deriving DecidableEq

@[legal_model] def facilities :
    LegalModel (List Facility) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 53 "2"
        "建筑物、道路、交通设施等"
     methods := [.literal]
     conclusion := "列出明确对象，其他设施是否涵盖另核。"
     scopeNote := "等字不直接授予其他对象明列地位。" },
   [.building, .road, .transport]⟩

@[legal_model] def facilitiesTerms : LegalModel.EnumerationMapping facilities :=
  { entries := [("建筑物", [.building]),
                ("道路", [.road]),
                ("交通设施", [.transport])] }

@[legal_model] def standard :
    LegalModel (Option Work → Option Facility → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 53 "2"
        "新建、改建和扩建建筑物、道路、交通设施等，应当符合国家有关无障碍设施工程建设标准。"
     methods := [.literal]
     conclusion := "工程类型与设施范围须同时确认，才评价标准符合性。"
     scopeNote := "没有确定的明列设施时另核等字范围。"
     externalFacts := ["工程类型、设施类别、非明列或未分类时的范围核定、是否符合国家有关工程建设标准。"] },
   fun work facility further conforms =>
     let covered := facility.elim further fun f => .ofBool (facilities.expected.contains f)
     work.elim .undetermined fun w =>
       assess ((FactStatus.ofBool (works.expected.contains w)).and covered) conforms⟩

theorem listed_standard (w : Work) (f : Facility) (other result : FactStatus) :
    standard.expected (some w) (some f) other result = result := by
  cases w <;> cases f <;> rfl

theorem unlisted_standard (w : Work) (f : Option Facility) (other result : FactStatus) :
    standard.expected none f other result = .undetermined ∧
    standard.expected (some w) none other result =
      (if other = .established then result else .undetermined) := by
  cases w <;> cases other <;> exact ⟨rfl, rfl⟩

@[legal_model] def retrofit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 53 "3"
        "各级人民政府和有关部门应当按照国家无障碍设施工程建设规定，逐步推进已建成设施的改造，优先推进与残疾人日常工作、生活密切相关的公共服务设施的改造。"
     methods := [.literal]
     conclusion := "逐步推进针对已建成设施，优先还需公共服务属性及日常工作、生活密切关联。"
     scopeNote := "不推算完工期限。"
     externalFacts := ["是否属于各级人民政府或有关部门，已建成、公共服务属性及密切关联。"] },
   fun competent built publicService close =>
     (assess competent built, assess competent (built.and (publicService.and close)))⟩

/-- 主管明确时，非公共服务设施也按已建状态判断一般改造范围。 -/
theorem retrofit_scope_exact (g b p c : FactStatus) :
    retrofit.expected g b p c =
      if g = .established then (b, b.and (p.and c)) else (.undetermined, .undetermined) := by
  cases g <;> rfl

example : retrofit.expected .established .established .negated .established =
    (.established, .negated) := by rfl

/-- 从一般改造范围到优先范围还须两项事实。 -/
theorem priority_iff (g b p c : FactStatus) :
    (retrofit.expected g b p c).2 = .established ↔
      (retrofit.expected g b p c).1 = .established ∧ p = .established ∧ c = .established := by
  cases g <;> simp [retrofit, assess, FactStatus.and_eq_established_iff]

example : retrofit.expected .established .established .established .undetermined =
    (.established, .undetermined) := by rfl

@[legal_model, legal_non_action] inductive Venue where
  | institution -- 公共服务机构
  | place -- 公共场所
  deriving DecidableEq

@[legal_model] def venues :
    LegalModel (List Venue) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 55 "1"
        "公共服务机构和公共场所"
     methods := [.literal]
     conclusion := "机构与场所均在服务范围内。"
     scopeNote := "只核本款服务主体。" },
   [.institution, .place]⟩

@[legal_model] def venuesTerms : LegalModel.EnumerationMapping venues :=
  { entries := [("公共服务机构", [.institution]),
                ("公共场所", [.place])] }

@[legal_model, legal_non_action] inductive Format where
  | voice -- 语音
  | text -- 文字提示
  | sign -- 手语
  | braille -- 盲文
  deriving DecidableEq

@[legal_model] def formats :
    LegalModel (List Format) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 55 "1"
        "语音和文字提示、手语、盲文等信息交流服务"
     methods := [.literal]
     conclusion := "语音和文字提示分别记录，保留其他方式待核。"
     scopeNote := "仅核方式归类，不能从一种方式反推全面履行。" },
   [.voice, .text, .sign, .braille]⟩

@[legal_model] def formatsTerms : LegalModel.EnumerationMapping formats :=
  { entries := [("语音", [.voice]),
                ("文字提示", [.text]),
                ("手语", [.sign]),
                ("盲文", [.braille])] }

/-- 依次核信息交流方式是否在范围内，以及优先和辅助性服务是否均已提供。 -/
@[legal_model] def services :
    LegalModel (Option Venue → FactStatus → Option Format → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 55 "1"
        "公共服务机构和公共场所应当创造条件，为残疾人提供语音和文字提示、手语、盲文等信息交流服务，并提供优先服务和辅助性服务。"
     methods := [.literal]
     conclusion := "信息交流方式另核，优先和辅助性服务不能相互替代。"
     scopeNote := "不决定具体场景应配置哪些方式，也不评价创造条件的充分性。"
     externalFacts := ["主体类别、残疾人身份、交流方式及未确认明列方式时的归类、两项服务的提供情况。"] },
   fun venue disabled format further priority assistance =>
     let scope := disabled.and (venue.elim .undetermined fun v =>
       .ofBool (venues.expected.contains v))
     let channel := format.elim further fun f => .ofBool (formats.expected.contains f)
     (assess scope channel, assess scope (priority.and assistance))⟩

/-- 明列方式的归类独立于两项服务。缺辅助服务不改变盲文的归类。 -/
theorem listed_service_exact (v : Venue) (f : Format) (o p a : FactStatus) :
    services.expected (some v) .established (some f) o p a =
      (.established, p.and a) := by
  cases v <;> cases f <;> rfl

example : services.expected (some .place) .established (some .braille)
    .undetermined .established .negated = (.established, .negated) := by rfl

theorem service_pair (v : Venue) (f : Format) (o p a : FactStatus) :
    services.expected (some v) .established (some f) o p a = (.established, .established) ↔
      p = .established ∧ a = .established := by
  cases v <;> cases f <;> change (FactStatus.established, p.and a) = _ ↔ _
  all_goals simp [FactStatus.and_eq_established_iff]

theorem service_unknown (v : Venue) (f : Option Format) (d o p a : FactStatus) :
    services.expected none d f o p a = (.undetermined, .undetermined) ∧
    services.expected (some v) .established none o p a = (o, p.and a) := by
  cases v <;> cases d <;> exact ⟨rfl, rfl⟩

@[legal_model] def transport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 55 "2"
        "公共交通工具应当逐步达到无障碍设施的要求。有条件的公共停车场应当为残疾人设置专用停车位。"
     methods := [.literal]
     conclusion := "逐步达标针对公共交通工具。有条件限定公共停车场专用停车位。"
     scopeNote := "两项分别核对。第一项评价逐步达标的履行，第二项核设置义务的条件。"
     externalFacts := ["公共交通工具及逐步达标情况，公共停车场及是否具备条件。"] },
   fun vehicle progress carPark feasible =>
     (assess vehicle progress, assess carPark feasible)⟩

theorem transport_separate (v r p c : FactStatus) :
    ((transport.expected v r p c).1 = .established ↔
      v = .established ∧ r = .established) ∧
    ((transport.expected v r p c).2 = .established ↔
      p = .established ∧ c = .established) := by
  cases v <;> cases r <;> cases p <;> cases c <;> decide

@[legal_model] def guideDog :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_004", "2018-10-26"⟩ 58 "1"
        "盲人携带导盲犬出入公共场所，应当遵守国家有关规定。"
     methods := [.literal]
     conclusion := "盲人携带导盲犬出入公共场所触发守规义务。是否遵守另核。"
     scopeNote := "不据本条裁断准入或拒绝入场是否合法。"
     externalFacts := ["盲人身份、携带导盲犬、出入公共场所及遵守国家有关规定的情况。"] },
   fun blind dog access complies =>
     let scope := blind.and (dog.and access)
     (scope, assess scope complies)⟩

/-- 适用场景成立时照录守规状态，已确认守规不能降为待核。 -/
theorem guide_dog_result_exact (b d a r : FactStatus) :
    guideDog.expected b d a r =
      (b.and (d.and a), if b = .established ∧ d = .established ∧ a = .established
        then r else .undetermined) := by
  simp only [guideDog, assess, FactStatus.and_eq_established_iff]

example : guideDog.expected .established .established .established .established =
    (.established, .established) := by rfl

/-- 只有场景成立且已查明未守规，才能作出否定评价。 -/
theorem guide_noncompliance (b d a r : FactStatus) :
    (guideDog.expected b d a r).2 = .negated ↔
      b = .established ∧ d = .established ∧ a = .established ∧ r = .negated := by
  cases b <;> cases d <;> cases a <;> cases r <;> decide

theorem guide_pending (b d a : FactStatus) :
    guideDog.expected b d a .undetermined = (.established, .undetermined) ↔
      b = .established ∧ d = .established ∧ a = .established := by
  cases b <;> cases d <;> cases a <;> decide

-- 同一条内的范围与规则可能分属不同款。回归同时核条号、款号，防止绑定移位。
example :
    [providers.reading.source.provision,
     training.reading.source.provision].map (fun p => (p.article, p.paragraph)) =
      [(17, "3"), (17, "3")] := by rfl

example :
    [insurance.reading.source.provision].map (fun p => (p.article, p.paragraph)) =
      [(47, "3")] := by rfl

example :
    [reliefKinds.reading.source.provision,
     relief.reading.source.provision,
     household.reading.source.provision,
     medicalKinds.reading.source.provision,
     medical.reading.source.provision,
     nursing.reading.source.provision].map (fun p => (p.article, p.paragraph)) =
      [(48, "1"), (48, "1"), (48, "2"), (48, "3"), (48, "3"), (48, "4")] := by rfl

example :
    [maintenance.reading.source.provision,
     careActors.reading.source.provision,
     abuse.reading.source.provision].map (fun p => (p.article, p.paragraph)) =
      [(49, "1"), (49, "3"), (49, "3")] := by rfl

example :
    [works.reading.source.provision,
     facilities.reading.source.provision,
     standard.reading.source.provision,
     retrofit.reading.source.provision].map (fun p => (p.article, p.paragraph)) =
      [(53, "2"), (53, "2"), (53, "2"), (53, "3")] := by rfl

example :
    [venues.reading.source.provision,
     formats.reading.source.provision,
     services.reading.source.provision,
     transport.reading.source.provision].map (fun p => (p.article, p.paragraph)) =
      [(55, "1"), (55, "1"), (55, "1"), (55, "2")] := by rfl

example :
    [guideDog.reading.source.provision].map (fun p => (p.article, p.paragraph)) =
      [(58, "1")] := by rfl

end CnLaw.Semantics.Social.DisabilityRehabSecurity.SupportAndAccess
