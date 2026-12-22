import CnLaw.Kernel.Organization
import CnLaw.Semantics.Social.LaborContract.Editions

/-!
# 《中华人民共和国劳动合同法》招用、签约与约定不明时的标准
2012 年修正，2013-07-01 起施行。第 7、8、9 条查用工和招用行为，
第 11、18 条区分初次定薪与争议处理，第 16 条分查签章和持有文本。
每次核同一单位和劳动者。主体或场景不符、证据冲突均不得据此作肯定或否定判断。
三态否定只指所问条件不成立，不裁判合同效力、责任或实际工资。
-/

namespace CnLaw.Semantics.Social.LaborHiring.EntryAndStandards
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Social.LaborContract.Editions

@[legal_auxiliary "三值判断的适用域保护，未确认输入适用时不输出实体判断"]
private def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_auxiliary "三值合取的否定判据"]
private theorem andNo (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的肯定判据"]
private theorem orYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 截至观察时点是否已触发劳动关系建立，以及已触发而尚未建册备查。 -/
@[legal_model] def commencement : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 7 "1"
        "用人单位自用工之日起即与劳动者建立劳动关系。用人单位应当建立职工名册备查。"
     methods := [.literal]
     conclusion := "用工当日即建立关系。就该劳动者查用工后仍未建册的状态，建册不控制关系建立。"
     scopeNote := "只问是否曾建立，不判断关系是否延续或另设建册宽限期。"
     externalFacts := ["主体适格且事实相容、已开始用工、已建立职工名册备查。"] },
   fun scope started roster =>
     (withinScope scope started, withinScope scope (started.and roster.not))⟩

theorem hiring_roster_gap (s u r : FactStatus) :
    (commencement.expected s u r).1 = (if s = .established then u else .undetermined) ∧
    ((commencement.expected s u r).2 = .established ↔
      s = .established ∧ u = .established ∧ r = .negated) ∧
    ((commencement.expected s u r).2 = .negated ↔
      s = .established ∧ (u = .negated ∨ r = .established)) := by
  cases s <;> cases u <;> cases r <;> decide

/-- 一项具体询问是否在了解权范围内，以及已询问而未如实说明的情形。 -/
@[legal_model] def inquiry : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 8 "1"
        "用人单位有权了解劳动者与劳动合同直接相关的基本情况，劳动者应当如实说明。"
     methods := [.literal]
     conclusion := "基本情况与直接相关须同时具备。对已询问事项，另查劳动者是否未如实说明。"
     scopeNote := "只查招用时已提出的询问，不推定劳动者主动披露范围。"
     externalFacts := ["招用询问场景、是否基本情况、与劳动合同直接相关、已如实说明。"] },
   fun scope basic direct truthful =>
     let covered := basic.and direct
     (withinScope scope covered, withinScope scope (covered.and truthful.not))⟩

theorem hiring_inquiry_limits (b d t : FactStatus) :
    let out := inquiry.expected .established b d t
    (out.1 = .established ↔ b = .established ∧ d = .established) ∧
    (out.1 = .negated ↔ b = .negated ∨ d = .negated) ∧
    (out.2 = .established ↔ b = .established ∧ d = .established ∧ t = .negated) ∧
    (out.2 = .negated ↔ b = .negated ∨ d = .negated ∨ t = .established) := by
  cases b <;> cases d <;> cases t <;> decide

@[legal_model, legal_non_action] inductive Credential where
  | residentId -- 居民身份证
  | other -- 其他证件，具体归属外核
  deriving DecidableEq

@[legal_model] def credentials : LegalModel (List Credential) :=
  ⟨{ source := laborContractFamily.source .amended2012 9 "1"
        "用人单位招用劳动者，不得扣押劳动者的居民身份证和其他证件"
     methods := [.literal]
     conclusion := "两类证件分别受保护，任一类被扣押即可命中。"
     scopeNote := "只取招用时的扣押，查验不自动等于扣押。" },
   [.residentId, .other]⟩

@[legal_model] def credentialWords : LegalModel.EnumerationMapping credentials :=
  { entries := [("居民身份证", [.residentId]), ("其他证件", [.other])] }

/-- 分查扣证及担保或收财物，任一路均足以命中招用禁令。 -/
@[legal_model] def recruitmentBan : LegalModel (FactStatus → (Credential → FactStatus) →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 9 "1"
        "用人单位招用劳动者，不得扣押劳动者的居民身份证和其他证件，不得要求劳动者提供担保或者以其他名义向劳动者收取财物。"
     methods := [.literal]
     conclusion := "区分要求提供担保与以其他名义收取财物，前者不以实际取得担保为条件。"
     scopeNote := "只筛查禁令，不计算处罚。"
     externalFacts := ["招用场景、每类证件是否有扣押、是否要求担保、是否以其他名义收取财物。"] },
   fun scope held demand received =>
     withinScope scope ((credentials.expected.map held).foldr FactStatus.or (demand.or received))⟩

theorem hiring_ban_alternatives (h : Credential → FactStatus) (d r : FactStatus) :
    let hit := recruitmentBan.expected .established h d r
    (hit = .established ↔ h .residentId = .established ∨ h .other = .established ∨
      d = .established ∨ r = .established) ∧
    (hit = .negated ↔ h .residentId = .negated ∧ h .other = .negated ∧
      d = .negated ∧ r = .negated) := by
  dsimp only [recruitmentBan, withinScope, credentials, List.map, List.foldr]
  simp only [ite_true, and_self, orYes, FactStatus.or_eq_negated_iff]

theorem hiring_unverified_scope (s b d t : FactStatus) (h : Credential → FactStatus)
    (hs : s ≠ .established) :
    inquiry.expected s b d t = (.undetermined, .undetermined) ∧
    recruitmentBan.expected s h d t = .undetermined := by
  cases s <;> first | contradiction | exact ⟨rfl, rfl⟩

/-- 同一事项的集体合同标准与后备标准各自是否适用。 -/
@[legal_model] structure Standards where
  collective : FactStatus
  fallback : FactStatus
  deriving DecidableEq

/-- relevant 是存在适用且规定本事项的集体合同。无合同与合同遗漏该事项均为否。 -/
@[legal_model] def newHirePay : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → Standards) :=
  ⟨{ source := laborContractFamily.source .amended2012 11 "1"
        "用人单位未在用工的同时订立书面劳动合同，与劳动者约定的劳动报酬不明确的，新招用的劳动者的劳动报酬按照集体合同规定的标准执行；没有集体合同或者集体合同未规定的，实行同工同酬。"
     methods := [.literal]
     conclusion := "新招用时两项要件并存即按集体合同定薪，缺少该标准才实行同工同酬。"
     scopeNote := "不要求已发生争议或协商不成。只问本条路径，不计算工资。"
     externalFacts := ["已用工的新招用场景、未同时书面订立、报酬约定不明、集体合同有适用报酬标准。"] },
   fun scope delayed unclear relevant =>
     let trigger := delayed.and unclear
     ⟨withinScope scope (trigger.and relevant), withinScope scope (trigger.and relevant.not)⟩⟩

theorem hiring_initial_wage (d u c : FactStatus) :
    let x := newHirePay.expected .established d u c
    (x.collective = .established ↔ d = .established ∧ u = .established ∧ c = .established) ∧
    (x.collective = .negated ↔ d = .negated ∨ u = .negated ∨ c = .negated) ∧
    (x.fallback = .established ↔ d = .established ∧ u = .established ∧ c = .negated) ∧
    (x.fallback = .negated ↔ d = .negated ∨ u = .negated ∨ c = .established) := by
  cases d <;> cases u <;> cases c <;> decide

/-- 同一份文本上分别核对各方签字、盖章。 -/
@[legal_model] structure Mark where
  signed : FactStatus
  sealed : FactStatus

@[legal_model] def execution : LegalModel (FactStatus → FactStatus → Mark → Mark → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 16 "1"
        "劳动合同由用人单位与劳动者协商一致，并经用人单位与劳动者在劳动合同文本上签字或者盖章生效。"
     methods := [.literal]
     conclusion := "协商一致且双方各有签字或盖章，符合本款明示的生效要件。双方方式可不同。"
     scopeNote := "只问明示要件。不由欠缺签章推出无劳动关系或合同无效。"
     externalFacts := ["双方与文本适格、协商一致、各自签字与盖章真实性及归属。"] },
   fun scope agreed employer worker =>
     withinScope scope (agreed.and ((employer.signed.or employer.sealed).and
       (worker.signed.or worker.sealed)))⟩

theorem hiring_execution_test (a : FactStatus) (e w : Mark) :
    let x := execution.expected .established a e w
    (x = .established ↔ a = .established ∧
      (e.signed = .established ∨ e.sealed = .established) ∧
      (w.signed = .established ∨ w.sealed = .established)) ∧
    (x = .negated ↔ a = .negated ∨
      (e.signed = .negated ∧ e.sealed = .negated) ∨
      (w.signed = .negated ∧ w.sealed = .negated)) := by
  simp only [execution, withinScope, ↓reduceIte, and_self, FactStatus.and_eq_established_iff,
    orYes, andNo, FactStatus.or_eq_negated_iff]

@[legal_model] def copies : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 16 "2"
        "劳动合同文本由用人单位和劳动者各执一份。"
     methods := [.literal]
     conclusion := "双方均持有自己的文本才满足各执一份的要求。"
     scopeNote := "只查文本分持，不以交付控制前款要件。"
     externalFacts := ["适用本款的双方及文本、单位持有一份、劳动者持有一份。"] },
   fun scope employer worker => withinScope scope (employer.and worker)⟩

theorem hiring_copy_distribution (e w : FactStatus) :
    (copies.expected .established e w = .established ↔ e = .established ∧ w = .established) ∧
    (copies.expected .established e w = .negated ↔ e = .negated ∨ w = .negated) := by
  cases e <;> cases w <;> decide

/-- 已用工但劳动者未签章，以及双方签章齐备但未用工、劳动者未拿到文本。 -/
theorem hiring_start_vs_execution (r a : FactStatus) (e : Mark) :
    (commencement.expected .established .established r).1 = .established ∧
    execution.expected .established a e ⟨.negated, .negated⟩ = .negated ∧
    (commencement.expected .established .negated r).1 = .negated ∧
    execution.expected .established .established ⟨.negated, .established⟩
      ⟨.established, .negated⟩ = .established ∧
    copies.expected .established .established .negated = .negated := by
  have h := (hiring_execution_test a e ⟨.negated, .negated⟩).2.mpr (Or.inr (Or.inr ⟨rfl, rfl⟩))
  exact ⟨rfl, h, rfl, rfl, rfl⟩

@[legal_model, legal_non_action] inductive Matter where
  | pay -- 劳动报酬
  | conditions -- 劳动条件等标准，保留开放范围
  deriving DecidableEq

@[legal_model] def matters : LegalModel (List Matter) :=
  ⟨{ source := laborContractFamily.source .amended2012 18 "1"
        "劳动合同对劳动报酬和劳动条件等标准约定不明确"
     methods := [.literal]
     conclusion := "按后文分别规定的后备依据区分报酬与劳动条件等标准。"
     scopeNote := "同案可逐项核算，其他标准是否属于后类由外部核定。" },
   [.pay, .conditions]⟩

@[legal_model] def matterWords : LegalModel.EnumerationMapping matters :=
  { entries := [("劳动报酬", [.pay]), ("劳动条件等标准", [.conditions])] }

/-- 分别问可否重新协商、集体合同是否适用、是否同工同酬、是否适用国家有关规定。 -/
@[legal_model] structure DisputeResult where
  mayNegotiate : FactStatus
  collective : FactStatus
  equalPay : FactStatus
  national : FactStatus
  deriving DecidableEq

@[legal_model] def dispute : LegalModel (FactStatus → Matter → FactStatus → FactStatus →
    FactStatus → FactStatus → DisputeResult) :=
  ⟨{ source := laborContractFamily.source .amended2012 18 "1"
        "劳动合同对劳动报酬和劳动条件等标准约定不明确，引发争议的，用人单位与劳动者可以重新协商；协商不成的，适用集体合同规定；没有集体合同或者集体合同未规定劳动报酬的，实行同工同酬；没有集体合同或者集体合同未规定劳动条件等标准的，适用国家有关规定。"
     methods := [.literal]
     conclusion := "约定不明引发争议即可重新协商。协商不成后，先看该事项有无集体标准，再按事项分流。"
     scopeNote := "仅查本条各路径。未尝试协商不自动算作协商不成。"
     assumptions := ["无法认定是否协商不成时输入未定。无集体合同或有合同而未规定本项均输入无适用标准。"]
     externalFacts := ["双方、合同和事项适格且事实相容、事项类别、约定不明、由此引发争议、协商不成、集体合同有本项标准。"] },
   fun scope matter unclear contested failed relevant =>
     let may := unclear.and contested
     let next := may.and failed
     let backup := next.and relevant.not
     ⟨withinScope scope may, withinScope scope (next.and relevant),
      withinScope scope (if matter = .pay then backup else .negated),
      withinScope scope (if matter = .conditions then backup else .negated)⟩⟩

theorem hiring_dispute_sequence (m : Matter) (u d f c : FactStatus) :
    let x := dispute.expected .established m u d f c
    (x.mayNegotiate = .established ↔ u = .established ∧ d = .established) ∧
    (x.mayNegotiate = .negated ↔ u = .negated ∨ d = .negated) ∧
    (x.collective = .established ↔ ((u = .established ∧ d = .established) ∧
      f = .established) ∧ c = .established) ∧
    (x.collective = .negated ↔ ((u = .negated ∨ d = .negated) ∨ f = .negated) ∨ c = .negated) := by
  simp only [dispute, withinScope, ↓reduceIte, and_self, FactStatus.and_eq_established_iff, andNo]

theorem hiring_dispute_fallback (m : Matter) (u d f c : FactStatus) :
    let x := dispute.expected .established m u d f c
    let yes := ((u = .established ∧ d = .established) ∧ f = .established) ∧ c = .negated
    let no := ((u = .negated ∨ d = .negated) ∨ f = .negated) ∨ c = .established
    (x.equalPay = .established ↔ m = .pay ∧ yes) ∧
    (x.equalPay = .negated ↔ m = .conditions ∨ no) ∧
    (x.national = .established ↔ m = .conditions ∧ yes) ∧
    (x.national = .negated ↔ m = .pay ∨ no) := by
  cases m <;> cases c <;>
    simp [dispute, withinScope, FactStatus.and_eq_established_iff, andNo, FactStatus.not]

/-- 报酬争议协商不成后，两条在共同条件下对每种集体标准证据给出相同顺序。 -/
theorem hiring_pay_alignment (c : FactStatus) :
    let initial := newHirePay.expected .established .established .established c
    let later := dispute.expected .established .pay .established .established .established c
    initial.collective = later.collective ∧ initial.fallback = later.equalPay ∧
    later.national = .negated := by
  cases c <;> decide

/-- 未确定协商不成时，不得把第 18 条的程序条件加到第 11 条。 -/
theorem hiring_pay_before_failure (f : FactStatus) (hf : f ≠ .established) :
    (newHirePay.expected .established .established .established .negated).fallback = .established ∧
    dispute.expected .established .pay .established .established f .negated =
      ⟨.established, .negated, f, .negated⟩ := by
  cases f <;> first | contradiction | decide

theorem hiring_contract_scope (s a b c d : FactStatus) (e w : Mark) (m : Matter)
    (hs : s ≠ .established) :
    newHirePay.expected s a b c = ⟨.undetermined, .undetermined⟩ ∧
    execution.expected s a e w = .undetermined ∧ copies.expected s a b = .undetermined ∧
    dispute.expected s m a b c d = ⟨.undetermined, .undetermined, .undetermined, .undetermined⟩ := by
  cases s <;> first | contradiction | exact ⟨rfl, rfl, rfl, rfl⟩

example : dispute.expected .established .conditions .established .established .established
    .negated = ⟨.established, .negated, .negated, .established⟩ := by decide

example : recruitmentBan.expected .established (fun _ => .undetermined) .established
    .negated = .established := by decide

-- 按原文次序锁定主引与全部辅引的位置。映射沿用对应清单的法源。
example :
    [commencement.reading, inquiry.reading, credentials.reading, recruitmentBan.reading,
     newHirePay.reading, execution.reading, copies.reading, matters.reading, dispute.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [(7, "1", []), (8, "1", []), (9, "1", []), (9, "1", []), (11, "1", []),
     (16, "1", []), (16, "2", []), (18, "1", []), (18, "1", [])] := rfl

end CnLaw.Semantics.Social.LaborHiring.EntryAndStandards
