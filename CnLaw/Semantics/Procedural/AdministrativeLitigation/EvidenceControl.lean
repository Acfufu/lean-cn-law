import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政诉讼法》损害举证、法院取证与定案限制
2017-07-01 施行版。先核第38条第2款的损害举证分配，再比较第39、40、42条
的不同权限，最后联核第33条第2款和第43条第3款。每次只问同一项证据。
人民法院是固定的行权主体。三态分别表示本项条件成立、不成立、尚未查明。
https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250306_1958903.html
-/

namespace CnLaw.Semantics.AdministrativeLitigation.EvidenceControl
open CnLaw CnLaw.Organization

/-- 限行政赔偿、补偿案件中的损害。依次返回原告提供证据、被告承担举证责任的分配。 -/
@[legal_model] def damageProof :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 38 "2"
       "在行政赔偿、补偿的案件中，原告应当对行政行为造成的损害提供证据。因被告的原因导致原告无法举证的，由被告承担举证责任。"
     methods := [.literal]
     conclusion := "原告无法举证且可归因于被告时转由被告举证，明确排除任一条件时适用一般规则，记录矛盾时待核。"
     scopeNote := "仅分配损害举证，不推定损害成立或数额。"
     externalFacts := ["原告是否无法举证。", "被告是否造成该举证不能。"] },
   fun unable attributable =>
     let shift := if unable = .negated ∧ attributable = .established then
         FactStatus.undetermined
       else unable.and attributable
     (shift.not, shift)⟩

theorem damage_shift_test (u a : FactStatus) :
    (damageProof.expected u a = (.negated, .established) ↔
      u = .established ∧ a = .established) ∧
    (damageProof.expected u a = (.established, .negated) ↔
      (u = .negated ∧ a ≠ .established) ∨ a = .negated) := by
  cases u <;> cases a <;> decide

theorem damage_shift_unresolved (u a : FactStatus) :
    damageProof.expected u a = (.undetermined, .undetermined) ↔
      (u = .negated ∧ a = .established) ∨
      (u = .undetermined ∧ a ≠ .negated) ∨ (a = .undetermined ∧ u ≠ .negated) := by
  cases u <;> cases a <;> decide

/-- 一项拟发要求。只判断是否落在本条授权范围，范围外不推断法院无其他权限。 -/
@[legal_model] def partyDemand :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 39 "1"
       "人民法院有权要求当事人提供或者补充证据。"
     methods := [.literal]
     conclusion := "对象为当事人，要求提供或补充证据均在授权范围内。"
     scopeNote := "仅核法院向当事人提出要求，不判断是否必须行使。"
     externalFacts := ["受要求人是否为当事人。", "要求内容是否包括提供、补充证据。"] },
   fun party provide supplement => party.and (provide.or supplement)⟩

theorem party_demand_scope (p x y : FactStatus) :
    (partyDemand.expected p x y = .established ↔
      p = .established ∧ (x = .established ∨ y = .established)) ∧
    (partyDemand.expected p x y = .negated ↔
      p = .negated ∨ (x = .negated ∧ y = .negated)) := by
  cases p <;> cases x <;> cases y <;> decide

/-- 分别返回调取禁令、在本条授权对象内且未触禁令。对象不明不妨碍独立判断禁令。 -/
@[legal_model] def judicialCollection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 40 "1"
       "人民法院有权向有关行政机关以及其他组织、公民调取证据。但是，不得为证明行政行为的合法性调取被告作出行政行为时未收集的证据。"
     methods := [.literal]
     conclusion := "以证明合法性为目的且被告作出行为时未收集的，禁止调取。一般授权受此限制。"
     scopeNote := "只核本条的调取权限，不判断法院应否调取或当事人能否申请。"
     externalFacts := ["对象是否为有关行政机关、其他组织或公民。", "是否为证明行政行为合法性。", "被告作出行为时是否已收集。"] },
   fun target legality collected =>
     let barred := legality.and collected.not
     (barred, target.and barred.not)⟩

theorem legality_collection_bar (t l c : FactStatus) :
    ((judicialCollection.expected t l c).1 = .established ↔
      l = .established ∧ c = .negated) ∧
    ((judicialCollection.expected t l c).1 = .negated ↔
      l = .negated ∨ c = .established) := by
  cases t <;> cases l <;> cases c <;> decide

theorem judicial_collection_scope (t l c : FactStatus) :
    ((judicialCollection.expected t l c).2 = .established ↔
      t = .established ∧ (l = .negated ∨ c = .established)) ∧
    ((judicialCollection.expected t l c).2 = .negated ↔
      t = .negated ∨ (l = .established ∧ c = .negated)) := by
  cases t <;> cases l <;> cases c <;> decide

/-- 不能用法院有权要求补证推导法院有权自行调取。 -/
theorem supplement_without_collection (x t : FactStatus) :
    partyDemand.expected .established x .established = .established ∧
    judicialCollection.expected t .established .negated = (.established, .negated) := by
  cases x <;> cases t <;> decide

/-- 依次核申请保全、法院主动保全的本条条件。 -/
@[legal_model] def preservation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 42 "1"
       "在证据可能灭失或者以后难以取得的情况下，诉讼参加人可以向人民法院申请保全证据，人民法院也可以主动采取保全措施。"
     methods := [.literal]
     conclusion := "两种风险任一成立，诉讼参加人可申请，法院也可主动保全。"
     scopeNote := "不判断实际是否提出申请、是否准许或是否已采取措施。"
     externalFacts := ["拟申请人是否为诉讼参加人。", "证据是否可能灭失、以后是否难以取得。"] },
   fun participant loss difficulty =>
     let risk := loss.or difficulty
     (participant.and risk, risk)⟩

theorem preservation_motion_scope (p l d : FactStatus) :
    ((preservation.expected p l d).1 = .established ↔
      p = .established ∧ (l = .established ∨ d = .established)) ∧
    ((preservation.expected p l d).1 = .negated ↔
      p = .negated ∨ (l = .negated ∧ d = .negated)) := by
  cases p <;> cases l <;> cases d <;> decide

theorem preservation_court_scope (p l d : FactStatus) :
    ((preservation.expected p l d).2 = .established ↔
      l = .established ∨ d = .established) ∧
    ((preservation.expected p l d).2 = .negated ↔
      l = .negated ∧ d = .negated) := by
  cases p <;> cases l <;> cases d <;> decide

theorem preservation_without_verified_applicant (d : FactStatus) :
    preservation.expected .undetermined .established d = (.undetermined, .established) := by
  cases d <;> decide

/-- 对第33条所列证据，只问两项必要条件是否同时满足。 -/
@[legal_model] def factualBasis :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 33 "2"
       "以上证据经法庭审查属实，才能作为认定案件事实的根据。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 43 "3"
         "以非法手段取得的证据，不得作为认定案件事实的根据。", .relatedProvision, "限制定案依据。"⟩]
     conclusion := "须经法庭审查属实，且不能以非法手段取得。"
     scopeNote := "通过两项检查不能推出应予采纳。"
     externalFacts := ["是否已经法庭审查属实。", "是否以非法手段取得。"] },
   fun verified illegal => verified.and illegal.not⟩

theorem factual_basis_checks (v i : FactStatus) :
    (factualBasis.expected v i = .established ↔ v = .established ∧ i = .negated) ∧
    (factualBasis.expected v i = .negated ↔ v = .negated ∨ i = .established) := by
  cases v <;> cases i <;> decide

theorem illegality_blocks_basis (v : FactStatus) :
    factualBasis.expected v .established = .negated := by
  cases v <;> decide

theorem factual_basis_pending (v i : FactStatus) :
    factualBasis.expected v i = .undetermined ↔
      (v = .undetermined ∧ i ≠ .established) ∨
      (i = .undetermined ∧ v ≠ .negated) := by
  cases v <;> cases i <;> decide

example : damageProof.expected .negated .established = (.undetermined, .undetermined) := by rfl
example : judicialCollection.expected .established .established .undetermined =
    (.undetermined, .undetermined) := by rfl
example : factualBasis.expected .established .established = .negated := by rfl

example :
    [factualBasis.reading, damageProof.reading, partyDemand.reading,
     judicialCollection.reading, preservation.reading].map (fun r =>
      let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
      (pos r.source, r.supporting.map fun s => pos s.source)) =
    [((33, "2"), [(43, "3")]), ((38, "2"), []), ((39, "1"), []),
     ((40, "1"), []), ((42, "1"), [])] := by rfl

end CnLaw.Semantics.AdministrativeLitigation.EvidenceControl
