import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国档案法》机构变动、电子档案移交与安全监督
2020年6月20日修订，2021年1月1日起施行。第16、38、39、42、44至46条。
https://www.saac.gov.cn/daj/falv/202006/79ca4f151fde470c996bec0d50601505.shtml

《电子档案管理办法》第27条第1款（国家档案局令第22号，saac-order-22 为本地定位键）。
https://www.saac.gov.cn/daj/xzfgk/202412/41b270e9dfc44f48a09adcc5f4fe8296.shtml

每次核同一单位、档案和事项。先查变动移交与数字化原件，再查电子移交、
接收检测和备份，最后分开检查权限、隐患、事故和举报。未核事实用三值表示。
否定只针对所问条件。对主体或适用场景没有确证时，不判履行或免责。
-/

namespace CnLaw.Semantics.Archives.TransferSecurity
open CnLaw CnLaw.Organization

@[legal_auxiliary "将三值析取的确证条件转换为命题析取"]
private theorem confirmedAlternative (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 先查机构变动等触发事实，再查规定的移交去向。两列分别表示触发和履行。 -/
@[legal_model] def reorganization : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 16 "1"
       "机关、团体、企业事业单位和其他组织发生机构变动或者撤销、合并等情形时，应当按照规定向有关单位或者档案馆移交档案。"
     methods := [.literal]
     conclusion := "机构变动、撤销、合并等触发移交义务，按规定移交给有关单位或档案馆均可。"
     scopeNote := "仅查本次变动引起的移交。两种去向均须符合规定，不认定可任意选择。"
     externalFacts := ["所列组织资格、是否发生本条变动（含其他适用情形）、两条路径各自按规定移交的事实。"] },
   fun subject change unit archive =>
     if subject = .established then
       (change, if change = .established then unit.or archive else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem archives_change_delivery (s c u a : FactStatus) :
    (reorganization.expected s c u a).2 = .established ↔
      s = .established ∧ c = .established ∧ (u = .established ∨ a = .established) := by
  by_cases hs : s = .established <;> by_cases hc : c = .established <;>
    simp [reorganization, hs, hc, confirmedAlternative]

theorem archives_change_unverified (s c u a : FactStatus) (h : s ≠ .established) :
    reorganization.expected s c u a = (.undetermined, .undetermined) := by
  simp [reorganization, h]

/-- 只核数字化后未妥善保管原件的情形，数字化本身不代替原件保管。 -/
@[legal_model] def originals : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 38 "1"
       "国家鼓励和支持档案馆和机关、团体、企业事业单位以及其他组织推进传统载体档案数字化。已经实现数字化的，应当对档案原件妥善保管。"
     methods := [.literal]
     conclusion := "传统载体档案已实现数字化后，仍须妥善保管原件。"
     scopeNote := "仅查本句义务缺口。未数字化不能推出可以处置原件。"
     externalFacts := ["所列保管主体及传统载体档案范围、已实现数字化、原件妥善保管。"] },
   fun scope digitized kept =>
     if scope = .established then digitized.and kept.not else .undetermined⟩

theorem archives_original_gap (s d k : FactStatus) :
    originals.expected s d k = .established ↔
      s = .established ∧ d = .established ∧ k = .negated := by
  cases s <;> cases d <;> cases k <;> decide

/-- 每次核一条实际使用的通道。安全要求同样适用于存储介质。 -/
@[legal_model] def transport : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 39 "1"
       "电子档案应当通过符合安全管理要求的网络或者存储介质向档案馆移交。"
     methods := [.literal]
     conclusion := "向档案馆移交电子档案，所用通道须为网络或存储介质，并符合安全管理要求。"
     scopeNote := "只核该通道，不能用另一条合规通道抵销风险。"
     externalFacts := ["是否向档案馆移交电子档案、该通道是否为网络、是否为存储介质、是否符合安全管理要求。"] },
   fun scope network medium secure =>
     if scope = .established then (network.or medium).and secure else .undetermined⟩

theorem archives_secure_channel (s n m k : FactStatus) :
    transport.expected s n m k = .established ↔
      s = .established ∧ (n = .established ∨ m = .established) ∧ k = .established := by
  by_cases h : s = .established <;>
    simp [transport, h, FactStatus.and_eq_established_iff, confirmedAlternative]

theorem archives_medium_security (k : FactStatus) :
    transport.expected .established .negated .established k = k := by
  cases k <;> rfl

/-- 检测行为和四项保障结果分别取证。 -/
@[legal_model] structure Receipt where
  receivedByArchive : FactStatus
  tested : FactStatus
  authentic : FactStatus
  complete : FactStatus
  usable : FactStatus
  safe : FactStatus

@[legal_model] def reception : LegalModel (Receipt → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 39 "2"
       "档案馆应当对接收的电子档案进行检测，确保电子档案的真实性、完整性、可用性和安全性。"
     methods := [.literal]
     conclusion := "档案馆接收电子档案后，核实已检测并同时确保真实、完整、可用和安全。"
     scopeNote := "仅查接收方履行。不能据此判电子档案的证据效力。"
     externalFacts := ["档案馆接收电子档案的事实、检测行为、四项保障结果。"] },
   fun r =>
     if r.receivedByArchive = .established then
       r.tested.and (r.authentic.and (r.complete.and (r.usable.and r.safe)))
     else .undetermined⟩

theorem archives_reception_requirements (r : Receipt) :
    reception.expected r = .established ↔
      r.receivedByArchive = .established ∧ r.tested = .established ∧
      r.authentic = .established ∧ r.complete = .established ∧
      r.usable = .established ∧ r.safe = .established := by
  by_cases h : r.receivedByArchive = .established <;>
    simp [reception, h, FactStatus.and_eq_established_iff]

/-- 即使通道合规，接收后未检测仍不能满足第二款。 -/
theorem archives_transfer_without_test (a c u s : FactStatus) :
    transport.expected .established .established .negated .established = .established ∧
    reception.expected ⟨.established, .negated, a, c, u, s⟩ = .negated := by
  exact ⟨rfl, rfl⟩

/-- 先查法律的明示许可，再查配套规章适用时的义务。 -/
@[legal_model] def offsite : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 39 "3"
       "档案馆可以对重要电子档案进行异地备份保管。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "saac-order-22" "电子档案管理办法", "2024-11-01", 27, "1"⟩,
       "档案馆应当对重要电子档案进行异地备份"⟩, .companionNorm,
       "国家档案局令第22号，第38条规定自2024年11月1日起施行。仅取档案馆异地备份分句。"⟩]
     conclusion := "档案馆对重要电子档案有本款许可，办法适用时同时负有异地备份义务。"
     scopeNote := "许可不排除义务。办法不适用或适用性待核时不判义务，不涉及灾难备份系统。"
     externalFacts := ["主体为档案馆、对象为电子档案、重要性、办法在本案适用。"] },
   fun archive electronic important applicable =>
     if archive = .established then
       let covered := electronic.and important
       (covered, if applicable = .established then covered else .undetermined)
     else (.undetermined, .undetermined)⟩

theorem archives_offsite_scope (a e i b : FactStatus) :
    (offsite.expected a e i b).1 = .established ↔
      a = .established ∧ e = .established ∧ i = .established := by
  by_cases h : a = .established <;> simp [offsite, h, FactStatus.and_eq_established_iff]

theorem archives_backup_duty (a e i : FactStatus) :
    (offsite.expected a e i .established).2 = .established ↔
      a = .established ∧ e = .established ∧ i = .established := by
  by_cases h : a = .established <;> simp [offsite, h, FactStatus.and_eq_established_iff]

theorem archives_backup_unresolved (b : FactStatus) (h : b ≠ .established) :
    offsite.expected .established .established .established b = (.established, .undetermined) := by
  simp [offsite, h, FactStatus.established_and]

/-- 不依赖检查者身份的客观事项判断。 -/
@[legal_model] def digitalMatter (basis construction security : FactStatus) : FactStatus :=
  basis.and (construction.or security)

/-- 仅核第五项权限，不以发现违法线索为一般检查的必要条件。 -/
@[legal_model] def digitalInspection : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 42 "1.5"
       "（五）档案信息化建设和信息安全保障情况；"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_011", "2021-01-01"⟩ 42 "1"
       "档案主管部门依照法律、行政法规有关档案管理的规定，可以对档案馆和机关、团体、企业事业单位以及其他组织的下列情况进行检查：",
       .relatedProvision, "统领句给出检查主体、对象和依据。"⟩]
     conclusion := "主管部门依法可以检查所列单位的档案信息化建设或信息安全保障情况。"
     scopeNote := "每次核一个检查事项。两方面均在列，未列入本项不排除其他项。"
     externalFacts := ["档案主管部门身份、受检单位范围、法律或行政法规依据、事项涉及信息化建设或信息安全保障的各自事实。"] },
   fun authority target basis construction security =>
     if authority = .established ∧ target = .established then
       digitalMatter basis construction security
     else .undetermined⟩

theorem archives_inspection_power (a t b c s : FactStatus) :
    digitalInspection.expected a t b c s = .established ↔
      (a = .established ∧ t = .established) ∧
      b = .established ∧ (c = .established ∨ s = .established) := by
  by_cases h : a = .established ∧ t = .established <;>
    simp [digitalInspection, digitalMatter, h, FactStatus.and_eq_established_iff, confirmedAlternative]

/-- 报告事件的客观范围，未知的其他情形不作否定处理。 -/
@[legal_model] def reportableEvent (damage leak other : FactStatus) : FactStatus :=
  damage.or (leak.or other)

/-- 第一列为及时补救、消除隐患的义务，第二列为及时向档案主管部门报告的义务。 -/
@[legal_model] def localResponse : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 44 "1"
       "档案馆和机关、团体、企业事业单位以及其他组织发现本单位存在档案安全隐患的，应当及时采取补救措施，消除档案安全隐患。发生档案损毁、信息泄露等情形的，应当及时向档案主管部门报告。"
     methods := [.literal]
     conclusion := "本单位发现自身隐患触发补救，损毁、泄露等事件发生触发报告。两项可以并存。"
     scopeNote := "只查触发，不判断实际履行。未查明其他应报告情形时保留未知。"
     externalFacts := ["所列单位身份、自查或其他途径发现本单位隐患、档案损毁、信息泄露、其他属于本句的事件。"] },
   fun subject found damage leak other =>
     if subject = .established then (found, reportableEvent damage leak other)
     else (.undetermined, .undetermined)⟩

theorem archives_incident_report (s f d l o : FactStatus) :
    (localResponse.expected s f d l o).2 = .established ↔
      s = .established ∧ (d = .established ∨ l = .established ∨ o = .established) := by
  by_cases h : s = .established <;> simp [localResponse, reportableEvent, h, confirmedAlternative]

theorem archives_hazard_only (o : FactStatus) :
    localResponse.expected .established .established .negated .negated o =
      (.established, o) := by
  cases o <;> rfl

theorem archives_leak_without_prior_finding (d o : FactStatus) :
    localResponse.expected .established .negated d .established o =
      (.negated, .established) := by
  cases d <;> cases o <;> rfl

/-- 第一列查责令限期整改义务，第二列查触发后尚未发出此种命令。 -/
@[legal_model] def rectification : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 45 "1"
       "档案主管部门发现档案馆和机关、团体、企业事业单位以及其他组织存在档案安全隐患的，应当责令限期整改，消除档案安全隐患。"
     methods := [.literal]
     conclusion := "主管部门发现所列单位有安全隐患，即须责令限期整改以消除隐患。"
     scopeNote := "不要求先发生损害，不从命令已发推定隐患已消除。"
     externalFacts := ["档案主管部门身份、所列单位范围、该部门发现隐患、已责令限期整改。"] },
   fun authority target found ordered =>
     if authority = .established ∧ target = .established then (found, found.and ordered.not)
     else (.undetermined, .undetermined)⟩

theorem archives_order_pending (a t f issued : FactStatus) :
    (rectification.expected a t f issued).2 = .established ↔
      (a = .established ∧ t = .established) ∧ f = .established ∧ issued = .negated := by
  by_cases h : a = .established ∧ t = .established <;> cases issued <;>
    simp [rectification, h, FactStatus.and_eq_established_iff, FactStatus.not]

theorem archives_order_wrong_actor (a t f i : FactStatus)
    (h : a ≠ .established ∨ t ≠ .established) :
    rectification.expected a t f i = (.undetermined, .undetermined) := by
  have hn : ¬ (a = .established ∧ t = .established) := by
    intro p
    exact h.elim (· p.1) (· p.2)
  simp [rectification, hn]

/-- 尚无报告事件，主管部门已经发现隐患，单位是否发现独立取证。 -/
theorem archives_order_before_damage (localFinding issued : FactStatus) :
    localResponse.expected .established localFinding .negated .negated .negated =
      (localFinding, .negated) ∧
    (rectification.expected .established .established .established issued).1 =
      .established := by
  exact ⟨rfl, rfl⟩

/-- 只查接报机关的处理义务，不以事先查实违法为条件。 -/
@[legal_model] def complaint : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_011", "2021-01-01"⟩ 46 "2"
       "接到举报的档案主管部门或者有关机关应当及时依法处理。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_011", "2021-01-01"⟩ 46 "1"
       "任何单位和个人对档案违法行为，有权向档案主管部门和有关机关举报。",
       .relatedProvision, "限定举报事项和接收机关。"⟩]
     conclusion := "档案主管部门或有关机关接到档案违法行为举报后应及时依法处理。"
     scopeNote := "第一列查处理义务，第二列查义务触发后欠缺及时依法处理的情形。与单位事故报告分开。"
     externalFacts := ["同一接收者是否为档案主管部门、是否为有关机关、已接到相应举报、已及时依法处理。"] },
   fun authority related received handled =>
     if authority.or related = .established then (received, received.and handled.not)
     else (.undetermined, .undetermined)⟩

theorem archives_complaint_gap (a b r h : FactStatus) :
    (complaint.expected a b r h).2 = .established ↔
      (a = .established ∨ b = .established) ∧ r = .established ∧ h = .negated := by
  by_cases he : a.or b = .established <;> cases h <;>
    simp [complaint, he, FactStatus.and_eq_established_iff, FactStatus.not,
      ← confirmedAlternative]

theorem archives_complaint_receipt (r : FactStatus) :
    complaint.expected .negated .established r .negated = (r, r) := by
  cases r <;> rfl

/-- 第16条。合并后两处均未移交，义务仍已触发。若首列改取移交结果，就会误判为否。 -/
theorem archives_change_trigger (c u a : FactStatus) :
    (reorganization.expected .established c u a).1 = c := by
  rfl

/-- 第44条。已发现隐患且损毁、未泄露时，补救与报告并存。此时将补救固定为否会违反本式。 -/
theorem archives_remedy_trigger (f d l o : FactStatus) :
    (localResponse.expected .established f d l o).1 = f := by
  rfl

theorem archives_response_unverified (s f d l o : FactStatus) (hs : s ≠ .established) :
    localResponse.expected s f d l o = (.undetermined, .undetermined) := by
  simp [localResponse, hs]

/-- 第45条。主管部门尚未发现隐患时，首列应为否。固定为是也会把发现事实待核误作已确认。 -/
theorem archives_order_trigger (f issued : FactStatus) :
    (rectification.expected .established .established f issued).1 = f := by
  rfl

/-- 第46条。主管部门已收件并及时依法处理时，义务已触发，遗漏为否。用遗漏替代首列会误判为否。 -/
theorem archives_complaint_trigger (a b r h : FactStatus)
    (he : a = .established ∨ b = .established) :
    (complaint.expected a b r h).1 = r := by
  simp [complaint, (confirmedAlternative a b).mpr he]

theorem archives_complaint_unverified (a b r h : FactStatus)
    (ha : a ≠ .established) (hb : b ≠ .established) :
    complaint.expected a b r h = (.undetermined, .undetermined) := by
  simp [complaint, confirmedAlternative, ha, hb]

-- 按主引顺序逐一核对条款项，包括每个模型的全部辅引。
example :
    let readings := [reorganization.reading, originals.reading, transport.reading,
      reception.reading, offsite.reading, digitalInspection.reading, localResponse.reading,
      rectification.reading, complaint.reading]
    readings.map (fun r => (r.source :: r.supporting.map (·.source)).map
      (fun s => (s.provision.article, s.provision.paragraph))) =
      [[(16, "1")], [(38, "1")], [(39, "1")], [(39, "2")], [(39, "3"), (27, "1")],
       [(42, "1.5"), (42, "1")], [(44, "1")], [(45, "1")], [(46, "2"), (46, "1")]] := by
  rfl

end CnLaw.Semantics.Archives.TransferSecurity
