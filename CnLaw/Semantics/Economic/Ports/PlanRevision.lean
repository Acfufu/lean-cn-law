import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国港口法》第9、10、12条　修改规划的程序与省级布局规划的收件期限
2004年1月1日起施行，采用2018年12月29日第三次修正、当日施行文本。
https://jtyst.fujian.gov.cn/mzwgk/zcfg/fl/201910/t20191018_5070002.htm

核同一版送审材料。日数从国务院交通主管部门收到材料起依法核定；
无意见以已届满的日数计，有意见以首次提出所在的法定日序计。
仅核各条列出的程序节点，不裁定逾期意见的最终效力。
-/
namespace CnLaw.Semantics.Ports.PlanRevision
open CnLaw CnLaw.Organization

/-- 规划程序的核查对象。 -/
@[legal_model, legal_non_action] inductive Checkpoint where
  | nationalRelease | provincialRelease | opinionDeadline | councilReferral | masterDraft
  deriving DecidableEq

@[legal_source] def nationalText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_034", "2018-12-29", 9, "1"⟩
  quotation := "全国港口布局规划，由国务院交通主管部门征求国务院有关部门和有关军事机关的意见编制，报国务院批准后公布实施。"

@[legal_model] def nationalChecks : LegalModel (List Checkpoint) :=
  LegalModel.literal nationalText
    "全国布局规划公布前须征求两方意见并报国务院批准。"
    "只核国务院交通主管部门编制的全国布局规划。"
    [.nationalRelease]

@[legal_model] def nationalMapping : LegalModel.EnumerationMapping nationalChecks :=
  nationalChecks.mapSingleExplicit
    "全国港口布局规划，由国务院交通主管部门征求国务院有关部门和有关军事机关的意见编制，报国务院批准后公布实施"
    [.nationalRelease]

@[norm_projection] def nationalProjection : LegalModel.EnumerationProjection nationalChecks :=
  nationalMapping.statement .procedure "国务院交通主管部门"
    (decode := nationalMapping.decodeExact
      "编制全国港口布局规划，征求国务院有关部门和有关军事机关的意见，报国务院批准后公布实施"
      "全国港口布局规划，由国务院交通主管部门征求国务院有关部门和有关军事机关的意见编制，报国务院批准后公布实施")
    (territorialScope := some "全国港口布局规划")

@[legal_source] def localText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_034", "2018-12-29", 9, "2"⟩
  quotation := "省、自治区、直辖市港口布局规划，由省、自治区、直辖市人民政府根据全国港口布局规划组织编制，并送国务院交通主管部门征求意见。国务院交通主管部门自收到征求意见的材料之日起满三十日未提出修改意见的，该港口布局规划由有关省、自治区、直辖市人民政府公布实施；国务院交通主管部门认为不符合全国港口布局规划的，应当自收到征求意见的材料之日起三十日内提出修改意见；有关省、自治区、直辖市人民政府对修改意见有异议的，报国务院决定。"

@[legal_model] def localChecks : LegalModel (List Checkpoint) :=
  LegalModel.literal localText
    "省级布局规划分开核对无意见公布、修改意见期限和异议报决。"
    "省级政府组织编制并送征意见。期限以收件为起点。"
    [.provincialRelease, .opinionDeadline, .councilReferral]

@[legal_model] def localMapping : LegalModel.EnumerationMapping localChecks :=
  localChecks.mapSingleExplicit
    "省、自治区、直辖市港口布局规划，由省、自治区、直辖市人民政府根据全国港口布局规划组织编制，并送国务院交通主管部门征求意见。国务院交通主管部门自收到征求意见的材料之日起满三十日未提出修改意见的，该港口布局规划由有关省、自治区、直辖市人民政府公布实施；国务院交通主管部门认为不符合全国港口布局规划的，应当自收到征求意见的材料之日起三十日内提出修改意见；有关省、自治区、直辖市人民政府对修改意见有异议的，报国务院决定"
    [.provincialRelease, .opinionDeadline, .councilReferral]

@[norm_projection] def localProjection : LegalModel.EnumerationProjection localChecks :=
  localMapping.statement .procedure "省、自治区、直辖市人民政府；国务院交通主管部门"
    (decode := localMapping.decodeExact
      "省、自治区、直辖市港口布局规划由省、自治区、直辖市人民政府根据全国港口布局规划组织编制，送国务院交通主管部门征求意见；国务院交通主管部门自收到征求意见的材料之日起满三十日未提出修改意见的，由有关省、自治区、直辖市人民政府公布实施；认为不符合全国港口布局规划的，应当自收到征求意见的材料之日起三十日内提出修改意见；有关省、自治区、直辖市人民政府对修改意见有异议的，报国务院决定"
      "省、自治区、直辖市港口布局规划，由省、自治区、直辖市人民政府根据全国港口布局规划组织编制，并送国务院交通主管部门征求意见。国务院交通主管部门自收到征求意见的材料之日起满三十日未提出修改意见的，该港口布局规划由有关省、自治区、直辖市人民政府公布实施；国务院交通主管部门认为不符合全国港口布局规划的，应当自收到征求意见的材料之日起三十日内提出修改意见；有关省、自治区、直辖市人民政府对修改意见有异议的，报国务院决定")
    (territorialScope := some "省、自治区、直辖市港口布局规划")
    (proceduralTiming := some "自收到征求意见的材料之日起三十日内")
    (quantityConstraint := some "三十日")
    (wrongActors := ["港口行政管理部门"])
    -- 错接报决条件的句子无对应解码，须返回 none。主体错配和逐项遗漏则能明确判错。
    (variants := [(fun _ => "满三十日未提出修改意见的，报国务院决定", none),
      (fun t => t.replace "三十日内" "三十一日内", none)])

@[legal_source] def masterText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_034", "2018-12-29", 10, "1"⟩
  quotation := "港口总体规划由港口行政管理部门征求有关部门和有关军事机关的意见编制。"

@[legal_model] def masterChecks : LegalModel (List Checkpoint) :=
  LegalModel.literal masterText
    "港口行政管理部门编制总体规划须征求两方意见。"
    "本款不判断第11条审批。"
    [.masterDraft]

@[legal_model] def masterMapping : LegalModel.EnumerationMapping masterChecks :=
  masterChecks.mapSingleExplicit
    "港口总体规划由港口行政管理部门征求有关部门和有关军事机关的意见编制"
    [.masterDraft]

@[norm_projection] def masterProjection : LegalModel.EnumerationProjection masterChecks :=
  masterMapping.statement .procedure "港口行政管理部门"
    (decode := masterMapping.decodeExact
      "编制港口总体规划，征求有关部门和有关军事机关的意见"
      "港口总体规划由港口行政管理部门征求有关部门和有关军事机关的意见编制")

@[legal_source] def revisionText : LawSource.SourceText where
  provision := ⟨.registered "cn_05_034", "2018-12-29", 12, "1"⟩
  quotation := "港口规划的修改，按照港口规划制定程序办理。"

@[legal_model] def revisionChecks : LegalModel (List Checkpoint) :=
  LegalModel.literal revisionText
    "修改规划沿用各自的制定程序。"
    "依第8条区分规划。仅列第9、10条所核各节点，其他制定手续仍须另查。"
    [.nationalRelease, .provincialRelease, .opinionDeadline, .councilReferral, .masterDraft]

@[legal_model] def revisionMapping : LegalModel.EnumerationMapping revisionChecks :=
  revisionChecks.mapSingleExplicit
    "港口规划的修改，按照港口规划制定程序办理"
    [.nationalRelease, .provincialRelease, .opinionDeadline, .councilReferral, .masterDraft]

@[norm_projection] def revisionProjection : LegalModel.EnumerationProjection revisionChecks :=
  revisionMapping.statement .procedure "港口规划修改机关"

/-- 已收件后的证据。无意见观察期和首次意见日不可互换，提出日不明仍可核异议。 -/
@[legal_model, legal_non_action] inductive Record where
  | silent (completed : Option Nat)
  | opinion (firstDay : Option Nat) (disputed : FactStatus)
  | unknown
  deriving DecidableEq

attribute [legal_auxiliary "收件后是否提出修改意见尚未核实，仅表示证据不足"] Record.unknown

/-- 截至观察点是否已经出现“满三十日未提出修改意见”的事实。
第30日提出仍属期内。迟提只说明届满时无意见。 -/
@[legal_model] def silence : Record → FactStatus
  | .silent (some d) => FactStatus.ofBool (decide (30 ≤ d))
  | .opinion (some d) _ => FactStatus.ofBool (decide (30 < d))
  | _ => .undetermined

@[legal_model] def expiredWithoutOpinion : LegalModel (Record → FactStatus) :=
  LegalModel.literal localText "满三十日仍无修改意见才达到沉默条件，第30日提出仍属期内。"
    "判断届满时的历史事实。未核实收件或回复记录时保留待定。" silence

/-- 修改意见存在且省级政府对其有异议。 -/
@[legal_model] def referral : Record → FactStatus
  | .silent _ => .negated
  | .opinion _ objection => objection
  | .unknown => .undetermined

/-- 按同一份规划及其法定主体采集事实。批准指报国务院且在公布实施前获批。 -/
@[legal_model, legal_non_action] inductive File where
  | national (stateDepartments military approved : FactStatus)
  | provincial (basedOnNational sent nonconforming : FactStatus) (record : Record)
  | master (departments military : FactStatus)
  deriving DecidableEq

/-- 以下卷宗只取各款可复验的程序实例，未决事实不补作肯定或否定。 -/
@[legal_model] def nationalFiles : LegalModel (List File) :=
  LegalModel.literal nationalText "全国布局规划已征求两方意见并获国务院批准。"
    "核公布前手续。" [.national .established .established .established]

@[legal_model] def nationalFilesMapping : LegalModel.EnumerationMapping nationalFiles :=
  nationalFiles.mapSingleExplicit
    "全国港口布局规划，由国务院交通主管部门征求国务院有关部门和有关军事机关的意见编制，报国务院批准后公布实施"
    [.national .established .established .established]

@[legal_model] def localFiles : LegalModel (List File) :=
  LegalModel.literal localText "核届满无意见与省级政府提出异议两种情况。"
    "前者不预判部门的符合性判断，后者不预判提出日期或公布条件。"
    [.provincial .established .established .undetermined (.silent (some 30)),
     .provincial .undetermined .undetermined .undetermined (.opinion none .established)]

@[legal_model] def localFilesMapping : LegalModel.EnumerationMapping localFiles :=
  localFiles.mapAtoms
    [("自收到征求意见的材料之日起满三十日未提出修改意见的",
      .provincial .established .established .undetermined (.silent (some 30))),
     ("有关省、自治区、直辖市人民政府对修改意见有异议的",
      .provincial .undetermined .undetermined .undetermined (.opinion none .established))]

@[legal_model] def masterFiles : LegalModel (List File) :=
  LegalModel.literal masterText "总体规划已征求两方意见。" "不含审批结论。"
    [.master .established .established]

@[legal_model] def masterFilesMapping : LegalModel.EnumerationMapping masterFiles :=
  masterFiles.mapSingleExplicit "港口总体规划由港口行政管理部门征求有关部门和有关军事机关的意见编制"
    [.master .established .established]

@[legal_model] def nationalReady : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal nationalText "两方意见均已征求并经国务院批准，才满足公布前程序。"
    "国务院交通主管部门编制，征求意见不要求同意。"
    (fun d m a => d.and (m.and a))

@[legal_model] def masterReady : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal masterText "编制总体规划同时核两方征求意见手续。"
    "港口行政管理部门编制，未把征求意见视为报批。" FactStatus.and

/-- 省级政府根据全国布局规划组织编制、送征并已出现届满无意见事实。
送征手续和收件后的意见记录分别核对。 -/
@[legal_model] def provincialReady : LegalModel (FactStatus → FactStatus → Record → FactStatus) :=
  LegalModel.literal localText "核省级政府按届满无意见路径公布实施的程序条件。"
    "不推定逾期意见无效，也不推定规划当然合法。"
    (fun basis sent r => basis.and (sent.and (expiredWithoutOpinion.expected r)))

@[legal_model] def missedDeadline : LegalModel (FactStatus → Record → FactStatus) :=
  LegalModel.literal localText "认为不符合全国布局规划且期内未提出修改意见，期限义务已逾期。"
    "判断主体是国务院交通主管部门，是否认为不符合由外部核实。"
    (fun finding r => finding.and (expiredWithoutOpinion.expected r))

@[legal_model] def referToCouncil : LegalModel (Record → FactStatus) :=
  LegalModel.literal localText "省级政府对修改意见有异议即报国务院决定。"
    "只核异议报决的明文条件，不替国务院作决定。" referral

/-- 只回答所属规划的节点。无此节点与有节点但证据不明分别返回 none 和 some .undetermined。 -/
@[legal_model] def original : File → Checkpoint → Option FactStatus
  | .national d m a, .nationalRelease => some (nationalReady.expected d m a)
  | .master d m, .masterDraft => some (masterReady.expected d m)
  | .provincial b s _ r, .provincialRelease => some (provincialReady.expected b s r)
  | .provincial _ _ f r, .opinionDeadline => some (missedDeadline.expected f r)
  | .provincial _ _ _ r, .councilReferral => some (referToCouncil.expected r)
  | _, _ => none

@[legal_model] def revisionTest : LegalModel (File → Checkpoint → Option FactStatus) :=
  LegalModel.literal revisionText "修改时按规划类别重查制定程序中对应的节点。"
    "传入本次修改的事实，原版已获批不替代本次手续。"
    (fun file point => if point ∈ revisionChecks.expected then original file point else none)

/-- 直接回放各款映射的卷宗。异议已明时，日期缺失只影响依赖日期的判断。 -/
example :
    nationalFiles.expected.map (fun f => revisionTest.expected f .nationalRelease) =
      [some .established] ∧
    masterFiles.expected.map (fun f => revisionTest.expected f .masterDraft) =
      [some .established] ∧
    localFiles.expected.map (fun f => (revisionTest.expected f .provincialRelease,
      revisionTest.expected f .opinionDeadline, revisionTest.expected f .councilReferral)) =
      [(some .established, some .undetermined, some .negated),
       (some .undetermined, some .undetermined, some .established)] := by decide

theorem national_release (d m a : FactStatus) :
    (nationalReady.expected d m a = .established ↔
      d = .established ∧ m = .established ∧ a = .established) ∧
    (nationalReady.expected d m a = .negated ↔
      d = .negated ∨ m = .negated ∨ a = .negated) := by
  change (d.and (m.and a) = _ ↔ _) ∧ (d.and (m.and a) = _ ↔ _)
  simp only [FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, and_self]

theorem master_consultation (d m : FactStatus) :
    (masterReady.expected d m = .established ↔ d = .established ∧ m = .established) ∧
    (masterReady.expected d m = .negated ↔ d = .negated ∨ m = .negated) :=
  ⟨FactStatus.and_eq_established_iff d m, FactStatus.and_eq_negated_iff d m⟩

theorem provincial_release (b s : FactStatus) (r : Record) :
    (provincialReady.expected b s r = .established ↔
      b = .established ∧ s = .established ∧ silence r = .established) ∧
    (provincialReady.expected b s r = .negated ↔
      b = .negated ∨ s = .negated ∨ silence r = .negated) := by
  change (b.and (s.and (silence r)) = _ ↔ _) ∧ (b.and (s.and (silence r)) = _ ↔ _)
  simp only [FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, and_self]

theorem silence_window (d : Nat) :
    expiredWithoutOpinion.expected (.silent (some d)) = (if d < 30 then .negated else .established) := by
  unfold expiredWithoutOpinion LegalModel.literal
  by_cases h : d < 30
  · simp [silence, h, Nat.not_le.mpr h, FactStatus.ofBool]
  · simp [silence, h, Nat.le_of_not_gt h, FactStatus.ofBool]

theorem opinion_window (d : Nat) (o : FactStatus) :
    expiredWithoutOpinion.expected (.opinion (some d) o) = (if d ≤ 30 then .negated else .established) := by
  unfold expiredWithoutOpinion LegalModel.literal
  by_cases h : d ≤ 30
  · simp [silence, h, Nat.not_lt.mpr h, FactStatus.ofBool]
  · simp [silence, h, Nat.lt_of_not_ge h, FactStatus.ofBool]

theorem deadline_breach (f : FactStatus) (r : Record) :
    (missedDeadline.expected f r = .established ↔
      f = .established ∧ silence r = .established) ∧
    (missedDeadline.expected f r = .negated ↔
      f = .negated ∨ silence r = .negated) :=
  ⟨FactStatus.and_eq_established_iff f _, FactStatus.and_eq_negated_iff f _⟩

theorem dispute_route (d : Option Nat) (o : FactStatus) :
    referToCouncil.expected (.opinion d o) = o ∧
    referToCouncil.expected (.silent d) = .negated ∧
    referToCouncil.expected .unknown = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

theorem revision_scope (file : File) (p : Checkpoint) :
    revisionTest.expected file p = original file p ∧
    ((revisionTest.expected file p).isSome = true ↔ p ∈
      (match file with
       | .national .. => nationalChecks.expected
       | .provincial .. => localChecks.expected
       | .master .. => masterChecks.expected)) := by
  have h : revisionTest.expected file p = original file p := by cases p <;> rfl
  refine ⟨h, ?_⟩
  rw [h]
  cases file <;> cases p <;> simp [original, nationalChecks, masterChecks, localChecks, LegalModel.literal]

/-- 第12条修改沿用第9条的三条分支。即使省级送征手续有缺陷，
也不据此抹掉国务院交通主管部门已收件后独立承担的期限义务。 -/
theorem provincial_revision (b s f : FactStatus) (r : Record) :
    let check := revisionTest.expected (.provincial b s f r)
    check .provincialRelease = some (b.and (s.and (silence r))) ∧
    check .opinionDeadline = some (f.and (silence r)) ∧
    check .councilReferral = some (referral r) :=
  ⟨rfl, rfl, rfl⟩

theorem other_revisions (d m a : FactStatus) :
    revisionTest.expected (.national d m a) .nationalRelease = some (d.and (m.and a)) ∧
    revisionTest.expected (.master d m) .masterDraft = some (d.and m) :=
  ⟨rfl, rfl⟩

theorem missing_dates (o : FactStatus) :
    silence (.silent none) = .undetermined ∧
    silence (.opinion none o) = .undetermined ∧
    silence .unknown = .undetermined ∧
    revisionTest.expected (.provincial .established .established .established
      (.opinion none o)) .councilReferral = some o :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- 未提意见满三十日，且已认定不符合，两种后果可同时成立。 -/
theorem concurrent_results (d : Nat) (hd : 30 ≤ d) :
    provincialReady.expected .established .established (.silent (some d)) = .established ∧
    missedDeadline.expected .established (.silent (some d)) = .established := by
  have h := silence_window d
  rw [ite_eq_right (Nat.not_lt.mpr hd)] at h
  exact ⟨(provincial_release ..).1.mpr ⟨rfl, rfl, h⟩, (deadline_breach ..).1.mpr ⟨rfl, h⟩⟩

example :
    provincialReady.expected .established .established (.silent (some 29)) = .negated ∧
    provincialReady.expected .established .established (.silent (some 30)) = .established ∧
    provincialReady.expected .established .established
      (.opinion (some 30) .established) = .negated ∧
    missedDeadline.expected .established (.opinion (some 30) .established) = .negated ∧
    referToCouncil.expected (.opinion (some 30) .established) = .established := by decide

example :
    missedDeadline.expected .established (.opinion (some 31) .negated) = .established ∧
    referToCouncil.expected (.opinion (some 31) .negated) = .negated ∧
    referToCouncil.expected (.opinion (some 31) .established) = .established ∧
    missedDeadline.expected .undetermined (.silent (some 30)) = .undetermined ∧
    missedDeadline.expected .negated (.silent (some 30)) = .negated := by decide

example :
    revisionTest.expected (.master .established .established) .nationalRelease = none ∧
    revisionTest.expected (.master .established .undetermined) .masterDraft = some .undetermined ∧
    revisionTest.expected (.national .established .established .negated)
      .nationalRelease = some .negated ∧
    revisionTest.expected (.provincial .negated .established .established .unknown)
      .provincialRelease = some .negated ∧
    revisionTest.expected (.provincial .established .established .established .unknown)
      .provincialRelease = some .undetermined := by decide

example :
    revisionTest.expected (.provincial .established .established .undetermined
      (.opinion (some 30) .undetermined)) .opinionDeadline = some .negated ∧
    revisionTest.expected (.provincial .established .established .undetermined
      (.opinion (some 30) .undetermined)) .councilReferral = some .undetermined ∧
    missedDeadline.expected .negated .unknown = .negated ∧
    missedDeadline.expected .established .unknown = .undetermined := by decide

end CnLaw.Semantics.Ports.PlanRevision
