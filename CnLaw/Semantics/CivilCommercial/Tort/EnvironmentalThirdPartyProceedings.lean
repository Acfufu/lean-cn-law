import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 第三人过错导致生态环境侵权时的诉讼参加与责任

《最高人民法院关于审理生态环境侵权责任纠纷案件适用法律若干问题的解释》
第17至19条。原解释自2023年9月1日起施行，此处采用法释〔2026〕16号
修改后的文本，语料版本2026年7月27日，修改自8月15日起施行。
见 corpus/ecological_tort_interp.md。时间效力、第三人过错及致损因果均须独立核定。
-/

namespace CnLaw.Semantics.Tort.EnvironmentalThirdPartyProceedings

open CnLaw CnLaw.Organization

/-- 第17条第2款。只核验以第三人过错为由的免责、减责抗辩。 -/
@[legal_model] def rejectDefence : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "ecological_tort_interp", "2026-07-27", .ordinary 17, "2"⟩
                 quotation := "侵权人以损害是由第三人过错造成的为由，主张不承担责任或者减轻责任的，人民法院不予支持。" }
     methods := [.literal]
     conclusion := "侵权人仅以第三人过错致损为由主张免责或减责，法院不予支持。"
     scopeNote := "限定本解释所指的生态环境侵权。其他免责减责事由另核。"
     externalFacts := ["侵权人援引第三人过错致损的理由及所提免责、减责主张。"] },
   fun invokes exemption reduction => invokes.and (exemption.or reduction)⟩

theorem defence_iff (i e r : FactStatus) :
    (rejectDefence.expected i e r = .established ↔
      i = .established ∧ (e = .established ∨ r = .established)) ∧
    (rejectDefence.expected i e r = .negated ↔
      i = .negated ∨ (e = .negated ∧ r = .negated)) := by
  cases i <;> cases e <;> cases r <;> decide

/-- 第18条。同一次同时起诉中，侵权人两种过错状态下均对全部损害负责。
第三人全损责任与按过错承担责任分列，不能将两者金额相加。 -/
@[legal_model] structure Liability where
  tortfeasorAll : FactStatus
  thirdPartyAll : FactStatus
  thirdPartyByFault : FactStatus
  recourseAfterPerformance : FactStatus
  recourseForShare : FactStatus

@[legal_model] def bothSued : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → Liability) :=
  ⟨{ source := { provision := ⟨.registered "ecological_tort_interp", "2026-07-27", .ordinary 18, "1"⟩
                 quotation := "因第三人的过错污染环境、破坏生态造成他人损害，被侵权人同时起诉侵权人和第三人承担责任，侵权人对损害的发生没有过错的，人民法院应当判令侵权人、第三人就全部损害承担责任。侵权人承担责任后有权向第三人追偿。" }
     methods := [.literal]
     conclusion := "同时起诉时，侵权人对全部损害负责。其无过错时第三人也对全部损害负责，其有过错时第三人承担与过错相应的责任。侵权人承担责任后可追偿。"
     scopeNote := "两个追偿字段分别表示第1款追偿和第2款按应负份额追偿，不确定比例或实付额。"
     supporting := [
       { source := { provision := ⟨.registered "ecological_tort_interp", "2026-07-27", .ordinary 18, "2"⟩
                     quotation := "侵权人对损害的发生有过错的，人民法院应当判令侵权人就全部损害承担责任，第三人承担与其过错相适应的责任。侵权人承担责任后有权就第三人应当承担的责任份额向其追偿。" }
         role := .relatedProvision
         scopeNote := "侵权人也有过错时第三人的责任和份额追偿。" }]
     assumptions := ["侵权人过错尚未查明时，仅保留两款共同的全损责任结论，过错分支仍待核。"]
     externalFacts := ["第三人过错导致污染或生态破坏并造成损害、同时起诉请求担责、侵权人过错及是否已承担责任。"] },
   fun caused both fault performed =>
     let basis := caused.and both
     let noFault := basis.and fault.not
     let shared := basis.and fault
     ⟨basis, noFault, shared, noFault.and performed, shared.and performed⟩⟩

theorem damages_iff (c b f p : FactStatus) :
    let l := bothSued.expected c b f p
    (l.tortfeasorAll = .established ↔ c = .established ∧ b = .established) ∧
    (l.thirdPartyAll = .established ↔ l.tortfeasorAll = .established ∧ f = .negated) ∧
    (l.thirdPartyByFault = .established ↔ l.tortfeasorAll = .established ∧ f = .established) ∧
    (l.tortfeasorAll = .negated ↔ c = .negated ∨ b = .negated) ∧
    (l.thirdPartyAll = .negated ↔ l.tortfeasorAll = .negated ∨ f = .established) ∧
    (l.thirdPartyByFault = .negated ↔ l.tortfeasorAll = .negated ∨ f = .negated) := by
  simp only [bothSued, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

theorem recourse_iff (c b f p : FactStatus) :
    let l := bothSued.expected c b f p
    (l.recourseAfterPerformance = .established ↔ l.thirdPartyAll = .established ∧ p = .established) ∧
    (l.recourseForShare = .established ↔ l.thirdPartyByFault = .established ∧ p = .established) ∧
    (l.recourseAfterPerformance = .negated ↔ l.thirdPartyAll = .negated ∨ p = .negated) ∧
    (l.recourseForShare = .negated ↔ l.thirdPartyByFault = .negated ∨ p = .negated) := by
  simp only [bothSued, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem separate_recourse (c b f p : FactStatus) :
    let l := bothSued.expected c b f p
    ¬(l.recourseAfterPerformance = .established ∧ l.recourseForShare = .established) := by
  simp only [bothSued, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]
  intro h
  exact FactStatus.noConfusion (h.1.1.2.symm.trans h.2.1.2)

theorem pending_fault :
    bothSued.expected .established .established .undetermined .established =
      ⟨.established, .undetermined, .undetermined, .undetermined, .undetermined⟩ := by rfl

/-- 第19条第1款。被侵权人起诉第三人时先释明，确认不起诉侵权人才触发通知。 -/
@[legal_model] def participation : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "ecological_tort_interp", "2026-07-27", .ordinary 19, "1"⟩
                 quotation := "被侵权人起诉第三人承担责任的，人民法院应当向被侵权人释明是否同时起诉侵权人。被侵权人不起诉侵权人的，人民法院应当根据民事诉讼法第五十九条的规定通知侵权人参加诉讼。" }
     methods := [.literal]
     conclusion := "起诉第三人承担责任时应释明是否同时起诉侵权人。被侵权人不起诉侵权人，应通知侵权人参加诉讼。"
     scopeNote := "通知参加不等于被侵权人起诉侵权人。民事诉讼法第59条所涉程序另核。"
     externalFacts := ["被侵权人起诉第三人担责、是否起诉侵权人。"] },
   fun third tortfeasor => (third, third.and tortfeasor.not)⟩

/-- 第19条第2款以请求范围为准。 -/
@[legal_model] def onlyThird : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "ecological_tort_interp", "2026-07-27", .ordinary 19, "2"⟩
                 quotation := "被侵权人仅请求第三人承担责任，侵权人对损害的发生也有过错的，人民法院应当判令第三人承担与其过错相适应的责任。" }
     methods := [.literal]
     conclusion := "仅请求第三人承担责任，侵权人对损害发生也有过错时，第三人承担与其过错相应的责任。"
     scopeNote := "以第三人过错致损案件为限，未从本款推出侵权人无过错时的裁判。"
     externalFacts := ["仅请求第三人承担责任、侵权人也有过错。"] },
   fun only fault => only.and fault⟩

theorem participation_iff (t i : FactStatus) :
    (participation.expected t i).1 = t ∧
    ((participation.expected t i).2 = .established ↔ t = .established ∧ i = .negated) ∧
    ((participation.expected t i).2 = .negated ↔ t = .negated ∨ i = .established) := by
  cases t <;> cases i <;> decide

theorem only_third_iff (o f : FactStatus) :
    (onlyThird.expected o f = .established ↔ o = .established ∧ f = .established) ∧
    (onlyThird.expected o f = .negated ↔ o = .negated ∨ f = .negated) := by
  cases o <;> cases f <;> decide

theorem notice_without_joint_suit (p : FactStatus) :
    participation.expected .established .negated = (.established, .established) ∧
    onlyThird.expected .established .established = .established ∧
    (bothSued.expected .established .negated .established p).tortfeasorAll = .negated := by
  exact ⟨rfl, rfl, rfl⟩

theorem provision_locations :
    ([rejectDefence.reading.source, bothSued.reading.source] ++ bothSued.supporting ++
     [participation.reading.source, onlyThird.reading.source]).map
       (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 17, "2"), (.ordinary 18, "1"), (.ordinary 18, "2"),
       (.ordinary 19, "1"), (.ordinary 19, "2")] := by decide

end CnLaw.Semantics.Tort.EnvironmentalThirdPartyProceedings
