import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》调查程序与案件分流
2019-12-28 修订公布，2020-03-01 施行。第171至175、177、178条选段。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html

每次核同一事项。监管机构指国务院证券监督管理机构。先查主体及证据是否
相容，再核条件。单项事实缺证用未定。只查法定路径，不推定履行或处罚。
-/
namespace CnLaw.Semantics.SecuritiesInvestigation.InspectionAndReferral
open CnLaw CnLaw.Organization

/-- 主体符合且输入相容才就该事项给出判断。主体不符或证据冲突退回复核。 -/
@[legal_model] def scopedResult (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 第171条第2款。两项均指实际决定，可在不同时间先后作出。 -/
@[legal_model] def decisionDisclosure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 171 "2"
       "国务院证券监督管理机构决定中止或者终止调查的，应当按照规定公开相关信息。"
     methods := [.literal]
     conclusion := "任一决定触发按规定公开相关信息的义务。"
     scopeNote := "不从申请或履行承诺推定作出决定。"
     externalFacts := ["监管机构及事实相容性、中止决定、终止决定。"] },
   fun s suspend terminate => scopedResult s (suspend.or terminate)⟩

theorem securities_decision_publicity (s a b : FactStatus) :
    (decisionDisclosure.expected s a b = .established ↔
      s = .established ∧ (a = .established ∨ b = .established)) ∧
    (decisionDisclosure.expected s a b = .negated ↔
      s = .established ∧ a = .negated ∧ b = .negated) := by
  cases s <;> cases a <;> cases b <;> decide

/-- 第172条。人数为本次执法人数，未知用 none。证件、相应通知书、
其他执法文书均查实际出示。布尔参数选择其他文书是否可单独满足出示条件。 -/
@[legal_model] def formalities :
    LegalModel (Bool → Option Nat → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 172 "1"
       "国务院证券监督管理机构依法履行职责，进行监督检查或者调查，其监督检查、调查的人员不得少于二人，并应当出示合法证件和监督检查、调查通知书或者其他执法文书。监督检查、调查的人员少于二人或者未出示合法证件和监督检查、调查通知书或者其他执法文书的，被检查、调查的单位和个人有权拒绝。"
     methods := [.literal]
     conclusion := "人数与出示须同时满足。分别检验其他执法文书替代通知书或替代整组材料时的结果。"
     scopeNote := "只算客观手续条件。后者为句法对照，未确认可据此免示证件。"
     externalFacts := ["人数及各类材料是否依法出示。"] },
   fun standalone n idCard notice other =>
     let staff := match n with
       | none => FactStatus.undetermined
       | some k => FactStatus.ofBool (decide (2 ≤ k))
     staff.and (if standalone then (idCard.and notice).or other
                else idCard.and (notice.or other))⟩

/-- 任意人数下，证件独立必需的读法如何区分通过、欠缺与待核。 -/
theorem securities_formalities_status (n : Option Nat) (i d o : FactStatus) :
    (formalities.expected false n i d o = .established ↔
      (∃ k, some k = n ∧ 2 ≤ k) ∧ i = .established ∧ (d = .established ∨ o = .established)) ∧
    (formalities.expected false n i d o = .negated ↔
      (∃ k, some k = n ∧ k < 2) ∨ i = .negated ∨ (d = .negated ∧ o = .negated)) := by
  cases n with
  | none => cases i <;> cases d <;> cases o <;> simp [formalities] <;> decide
  | some k =>
    by_cases h : 2 ≤ k
    · simp only [formalities, h, decide_true, Option.some.injEq, exists_eq_left, Nat.not_lt.mpr h]
      cases i <;> cases d <;> cases o <;> decide
    · simp only [formalities, h, decide_false, Option.some.injEq, exists_eq_left, Nat.lt_of_not_ge h]
      cases i <;> cases d <;> cases o <;> decide

/-- 句法对照的全域条件。其他文书单独足够的假设只改变材料组合。 -/
theorem securities_standalone_status (n : Option Nat) (i d o : FactStatus) :
    (formalities.expected true n i d o = .established ↔
      (∃ k, some k = n ∧ 2 ≤ k) ∧ ((i = .established ∧ d = .established) ∨ o = .established)) ∧
    (formalities.expected true n i d o = .negated ↔
      (∃ k, some k = n ∧ k < 2) ∨ ((i = .negated ∨ d = .negated) ∧ o = .negated)) := by
  cases n with
  | none => cases i <;> cases d <;> cases o <;> simp [formalities] <;> decide
  | some k =>
    by_cases h : 2 ≤ k
    · simp only [formalities, h, decide_true, Option.some.injEq, exists_eq_left, Nat.not_lt.mpr h]
      cases i <;> cases d <;> cases o <;> decide
    · simp only [formalities, h, decide_false, Option.some.injEq, exists_eq_left, Nat.lt_of_not_ge h]
      cases i <;> cases d <;> cases o <;> decide

/-- 在任一读法下，人数不足独立决定结果，人数未明仍可查出材料欠缺。 -/
theorem securities_staff_levels (b : Bool) (i d o : FactStatus) (k : Nat) :
    formalities.expected b (some 0) i d o = .negated ∧
    formalities.expected b (some 1) i d o = .negated ∧
    formalities.expected b (some (2 + k)) i d o = formalities.expected b (some 2) i d o ∧
    formalities.expected b (some 3) i d o = formalities.expected b (some 2) i d o ∧
    formalities.expected b none i d o =
      (if formalities.expected b (some 2) i d o = .negated then .negated else .undetermined) := by
  have h : 2 ≤ 2 + k := by omega
  simp only [formalities, h, decide_true]
  cases b <;> cases i <;> cases d <;> cases o <;> decide

/-- scope 核定监管检查或调查及相对人身份，不能预先要求手续合格。 -/
@[legal_model] def refusal :
    LegalModel (FactStatus → Bool → Option Nat → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := formalities.reading.source
     methods := [.literal]
     conclusion := "人数或出示任一欠缺即有本条拒绝权。"
     scopeNote := "仅核本次检查或调查中被检查、调查的单位或个人。"
     externalFacts := ["执法场景、双方身份与证据相容性。"] },
   fun s b n i d o => scopedResult s (formalities.expected b n i d o).not⟩

theorem securities_refusal_ground (s : FactStatus) (b : Bool) (n : Option Nat) (i d o : FactStatus) :
    (refusal.expected s b n i d o = .established ↔
      s = .established ∧ formalities.expected b n i d o = .negated) ∧
    (refusal.expected s b n i d o = .negated ↔
      s = .established ∧ formalities.expected b n i d o = .established) := by
  change (scopedResult s (formalities.expected b n i d o).not = _ ↔ _) ∧
    (scopedResult s (formalities.expected b n i d o).not = _ ↔ _)
  cases s <;> cases formalities.expected b n i d o <;> decide

/-- 第173条。lawfulRest 核除第172条两项手续外的依法履职条件。
仅判断能否据本条要求相对人不得拒绝，不推论其他行为。 -/
@[legal_model] def noRefusal :
    LegalModel (FactStatus → FactStatus → Bool → Option Nat → FactStatus → FactStatus →
      FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 173 "1"
       "国务院证券监督管理机构依法履行职责，被检查、调查的单位和个人应当配合，如实提供有关文件和资料，不得拒绝、阻碍和隐瞒。"
     methods := [.literal, .systematic]
     supporting := [⟨refusal.reading.source, .relatedProvision, "同一事项的明文拒绝权。"⟩]
     conclusion := "就拒绝本次检查或调查而言，依法履职须联查前条程序，保留法定拒绝权。"
     scopeNote := "不判断阻碍、隐瞒或实际配合。"
     externalFacts := ["同一事项双方身份和事实相容性、其余依法履职条件。"] },
   fun s lawfulRest b n i d o =>
     scopedResult s (lawfulRest.and (refusal.expected s b n i d o).not)⟩

theorem securities_no_refusal_status (s l : FactStatus) (b : Bool) (n : Option Nat)
    (i d o : FactStatus) :
    (noRefusal.expected s l b n i d o = .established ↔
      s = .established ∧ l = .established ∧ formalities.expected b n i d o = .established) ∧
    (noRefusal.expected s l b n i d o = .negated ↔
      s = .established ∧ (l = .negated ∨ formalities.expected b n i d o = .negated)) := by
  simp only [noRefusal, refusal]
  cases s <;> cases l <;> cases formalities.expected b n i d o <;> decide

/-- 足员、缺证件、已示其他执法文书时，改变连接词作用域会反转两项判断。 -/
theorem securities_document_readings (k : Nat) (h : 2 ≤ k) (d : FactStatus) :
    refusal.expected .established false (some k) .negated d .established = .established ∧
    refusal.expected .established true (some k) .negated d .established = .negated ∧
    noRefusal.expected .established .established false (some k) .negated d .established = .negated ∧
    noRefusal.expected .established .established true (some k) .negated d .established = .established := by
  simp only [noRefusal, refusal, formalities, h, decide_true]
  cases d <;> decide

/-- 第174条第2款。只核已作出的决定，分别查调查依据与处罚对象。 -/
@[legal_model] def penaltyDisclosure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 174 "2"
       "国务院证券监督管理机构依据调查结果，对证券违法行为作出的处罚决定，应当公开。"
     methods := [.literal]
     conclusion := "监管机构依调查结果对证券违法行为作出的处罚决定须公开。"
     scopeNote := "仅限处罚决定，不由公开义务推定已公开。"
     externalFacts := ["作出决定的主体及证据相容性、是否依据调查结果、是否处罚证券违法行为。"] },
   fun s investigation securitiesPenalty => scopedResult s (investigation.and securitiesPenalty)⟩

theorem securities_penalty_publicity (s a b : FactStatus) :
    (penaltyDisclosure.expected s a b = .established ↔
      s = .established ∧ a = .established ∧ b = .established) ∧
    (penaltyDisclosure.expected s a b = .negated ↔
      s = .established ∧ (a = .negated ∨ b = .negated)) := by
  cases s <;> cases a <;> cases b <;> decide

/-- 第175条第2款。有关部门以协助机关身份参与，独立核定依法履职。 -/
@[legal_model] def departmentAssistance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 175 "2"
       "国务院证券监督管理机构依法履行职责，进行监督检查或者调查时，有关部门应当予以配合。"
     methods := [.literal]
     conclusion := "依法履职时，检查、调查任一进行即要求有关部门配合。"
     scopeNote := "不从有关部门身份推定也是被调查人。"
     externalFacts := ["监管机构和有关部门身份、事实相容性、履职合法性、检查及调查是否进行中。"] },
   fun s lawful inspection inquiry => scopedResult s (lawful.and (inspection.or inquiry))⟩

theorem securities_department_duty (s l c i : FactStatus) :
    (departmentAssistance.expected s l c i = .established ↔
      s = .established ∧ l = .established ∧ (c = .established ∨ i = .established)) ∧
    (departmentAssistance.expected s l c i = .negated ↔
      s = .established ∧ (l = .negated ∨ (c = .negated ∧ i = .negated))) := by
  cases s <;> cases l <;> cases c <;> cases i <;> decide

/-- 第177条第2款后句。对同一次拟向境外提供文件资料核验两方同意。 -/
@[legal_model] def overseasRestriction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 177 "2"
       "未经国务院证券监督管理机构和国务院有关主管部门同意，任何单位和个人不得擅自向境外提供与证券业务活动有关的文件和资料。"
     methods := [.literal]
     conclusion := "限证券业务相关材料，缺任一方同意即不得擅自提供。"
     scopeNote := "不判断境外机构在境内直接取证或其他出境要求。"
     externalFacts := ["提供方与境外去向及事实相容性、证券业务关联、监管机构及国务院有关主管部门各自同意。"] },
   fun s related regulator competent => scopedResult s (related.and (regulator.and competent).not)⟩

theorem securities_overseas_consent (s r a b : FactStatus) :
    (overseasRestriction.expected s r a b = .established ↔
      s = .established ∧ r = .established ∧ (a = .negated ∨ b = .negated)) ∧
    (overseasRestriction.expected s r a b = .negated ↔
      s = .established ∧ (r = .negated ∨ (a = .established ∧ b = .established))) := by
  cases s <;> cases r <;> cases a <;> cases b <;> decide

/-- 即使监管机构已同意，另一方的同意未明时仍须核实。 -/
theorem securities_overseas_pending (a : FactStatus) :
    overseasRestriction.expected .established .established a .undetermined =
      (if a = .negated then .established else .undetermined) := by
  cases a <;> decide

/-- 第178条。分别判断移送司法机关、监察机关。后两项为发现的职务违法、
职务犯罪嫌疑，另核涉事人是否公职人员。 -/
@[legal_model] def referrals :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 178 "1"
       "国务院证券监督管理机构依法履行职责，发现证券违法行为涉嫌犯罪的，应当依法将案件移送司法机关处理；发现公职人员涉嫌职务违法或者职务犯罪的，应当依法移送监察机关处理。"
     methods := [.literal]
     conclusion := "司法移送看证券违法涉嫌犯罪，监察移送看公职身份与职务违法或犯罪嫌疑。分别记录两项触发条件。"
     scopeNote := "不推断罪责、实际移送次数或管辖先后。"
     externalFacts := ["监管机构身份与相容性、依法履职、发现的证券违法犯罪嫌疑、公职身份及两类职务嫌疑。"] },
   fun s lawful crime official misconduct offence =>
     (scopedResult s (lawful.and crime),
      scopedResult s (lawful.and (official.and (misconduct.or offence))))⟩

theorem securities_judicial_referral (s l c p m f : FactStatus) :
    ((referrals.expected s l c p m f).1 = .established ↔
      s = .established ∧ l = .established ∧ c = .established) ∧
    ((referrals.expected s l c p m f).1 = .negated ↔
      s = .established ∧ (l = .negated ∨ c = .negated)) := by
  simp only [referrals]
  cases s <;> cases l <;> cases c <;> decide

theorem securities_supervisory_referral (s l c p m f : FactStatus) :
    ((referrals.expected s l c p m f).2 = .established ↔
      s = .established ∧ l = .established ∧ p = .established ∧
        (m = .established ∨ f = .established)) ∧
    ((referrals.expected s l c p m f).2 = .negated ↔
      s = .established ∧ (l = .negated ∨ p = .negated ∨ (m = .negated ∧ f = .negated))) := by
  simp only [referrals]
  cases s <;> cases l <;> cases p <;> cases m <;> cases f <;> decide

/-- 证券犯罪嫌疑已发现时，另一项仍可因公职身份未明而待核。 -/
theorem securities_concurrent_grounds (f : FactStatus) :
    referrals.expected .established .established .established .undetermined .established f =
      (.established, .undetermined) ∧
    referrals.expected .established .established .established .established .established f =
      (.established, .established) := by
  cases f <;> decide

example : [decisionDisclosure.reading.source.provision, formalities.reading.source.provision,
    refusal.reading.source.provision, noRefusal.reading.source.provision,
    penaltyDisclosure.reading.source.provision, departmentAssistance.reading.source.provision,
    overseasRestriction.reading.source.provision, referrals.reading.source.provision].map
      (fun p => (p.article, p.paragraph)) =
    [(171, "2"), (172, "1"), (172, "1"), (173, "1"), (174, "2"), (175, "2"),
     (177, "2"), (178, "1")] := rfl

example : noRefusal.reading.supporting.map
    (fun x => (x.source.provision.article, x.source.provision.paragraph)) = [(172, "1")] := rfl

end CnLaw.Semantics.SecuritiesInvestigation.InspectionAndReferral
