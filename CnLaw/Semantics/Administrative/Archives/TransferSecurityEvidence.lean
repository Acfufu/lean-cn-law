import CnLaw.Semantics.Administrative.Archives.TransferSecurity

/-!
# 档案移交、安全检查与举报处理的否定条件

[《中华人民共和国档案法》](https://www.saac.gov.cn/daj/falv/202006/79ca4f151fde470c996bec0d50601505.shtml)（2021-01-01 起施行的版本）。
移交义务尚未触发时，不能据此断定移交失败。以下证明分别给出移交、保管、接收、检查和监督各项结果的否定条件，并比较同一事项中许可与义务、接报与处理的不同状态。
-/

namespace CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence
open CnLaw.Organization
open CnLaw.Semantics.Archives.TransferSecurity

/-- 第16条，移交去向。主体与变动均确认后，两个合规去向均排除才否定移交。 -/
theorem delivery_negated_iff (s c u a : FactStatus) :
    (reorganization.expected s c u a).2 = .negated ↔
      s = .established ∧ c = .established ∧ u = .negated ∧ a = .negated := by
  by_cases hs : s = .established <;> by_cases hc : c = .established <;>
    simp [reorganization, hs, hc, FactStatus.or_eq_negated_iff]

/-- 第38条，原件保管缺口。在适用范围内，未数字化或已妥善保管均可排除该缺口。 -/
theorem originals_gap_negated_iff (s d k : FactStatus) :
    originals.expected s d k = .negated ↔
      s = .established ∧ (d = .negated ∨ k = .established) := by
  by_cases h : s = .established <;>
    simp [originals, h, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 第39条，电子移交通道。在适用范围内，两种通道均不成立或安全性不合要求，均可否定合规。 -/
theorem transport_negated_iff (s n m k : FactStatus) :
    transport.expected s n m k = .negated ↔
      s = .established ∧ ((n = .negated ∧ m = .negated) ∨ k = .negated) := by
  by_cases h : s = .established <;>
    simp [transport, h, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第39条，接收检测。档案馆接收已确认后，未检测或四项要求中任一项不合格即可否定整体合规。 -/
theorem reception_negated_iff (r : Receipt) :
    reception.expected r = .negated ↔
      r.receivedByArchive = .established ∧
      (r.tested = .negated ∨ r.authentic = .negated ∨ r.complete = .negated ∨
       r.usable = .negated ∨ r.safe = .negated) := by
  by_cases h : r.receivedByArchive = .established <;>
    simp [reception, h, FactStatus.and_eq_negated_iff]

/-- 第39条，异地备份的两项依据。馆方身份确认后，非电子或非重要可排除本款许可情形。排除办法项下义务还需先核明办法适用。 -/
theorem backup_negations (a e i b : FactStatus) :
    ((offsite.expected a e i b).1 = .negated ↔
      a = .established ∧ (e = .negated ∨ i = .negated)) ∧
    ((offsite.expected a e i b).2 = .negated ↔
      a = .established ∧ b = .established ∧ (e = .negated ∨ i = .negated)) := by
  by_cases ha : a = .established <;> by_cases hb : b = .established <;>
    simp [offsite, ha, hb, FactStatus.and_eq_negated_iff]

/-- 第39条，许可范围已排除时的义务。办法适用性尚未证实，即便已排除重要电子档案，义务分量仍未定。 -/
theorem backup_scope_without_rule (e i b : FactStatus)
    (h : e = .negated ∨ i = .negated) (hb : b ≠ .established) :
    offsite.expected .established e i b = (.negated, .undetermined) := by
  simp [offsite, hb, FactStatus.and_eq_negated_iff, h]

/-- 第42条，信息化检查范围。主体、对象已核实后，依据被排除或两类事项均不涉及，才否定本项权限。 -/
theorem inspection_negated_iff (a t b c s : FactStatus) :
    digitalInspection.expected a t b c s = .negated ↔
      (a = .established ∧ t = .established) ∧
        (b = .negated ∨ (c = .negated ∧ s = .negated)) := by
  by_cases h : a = .established ∧ t = .established <;>
    simp [digitalInspection, digitalMatter, h, FactStatus.and_eq_negated_iff,
      FactStatus.or_eq_negated_iff]

/-- 第44条，事故报告的兜底事项。单位适格且损毁、泄露和其他应报告情形均排除，才否定报告触发。 -/
theorem incident_negated_iff (s f d l o : FactStatus) :
    (localResponse.expected s f d l o).2 = .negated ↔
      s = .established ∧ d = .negated ∧ l = .negated ∧ o = .negated := by
  by_cases h : s = .established <;>
    simp [localResponse, reportableEvent, h, FactStatus.or_eq_negated_iff]

/-- 第45条，限期整改缺口。双方身份确定后，未发现隐患或已经责令整改都能排除该缺口。 -/
theorem order_gap_negated_iff (a t f i : FactStatus) :
    (rectification.expected a t f i).2 = .negated ↔
      (a = .established ∧ t = .established) ∧ (f = .negated ∨ i = .established) := by
  by_cases h : a = .established ∧ t = .established <;>
    simp [rectification, h, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 第46条，举报处理缺口。接收者符合任一机关身份后，未接报或已及时依法处理可以排除缺口。 -/
theorem handling_gap_negated_iff (a b r h : FactStatus) :
    (complaint.expected a b r h).2 = .negated ↔
      (a = .established ∨ b = .established) ∧ (r = .negated ∨ h = .established) := by
  by_cases g : a = .established ∨ b = .established <;>
    simp [complaint, FactStatus.or_eq_established_iff, g, FactStatus.and_eq_negated_iff,
      FactStatus.not_eq_negated_iff]

/-- 第46条，已经接报但办理待查。任一机关身份确认且接报后，处理事实未核只能确认处理义务。 -/
theorem receipt_before_handling (a b : FactStatus)
    (g : a = .established ∨ b = .established) :
    complaint.expected a b .established .undetermined = (.established, .undetermined) := by
  simp [complaint, FactStatus.or_eq_established_iff, g]
  rfl

end CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence
