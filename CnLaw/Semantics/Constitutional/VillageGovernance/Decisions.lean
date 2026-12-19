import CnLaw.Semantics.Constitutional.GrassrootsAutonomy.Organizations
import CnLaw.Kernel.VotingThreshold

/-!
# 《中华人民共和国村民委员会组织法》村务决定、公开和监督
2025年第二次修正，2026-01-01施行。第28至30条核议事程序，第35、37、38、40条核监督。
https://www.shanwei.gov.cn/swsjj/zwgk/0700/0702/content/post_1232763.html
人数按同次去重统计。仅判断各项条件，未核定的事实不作否定处理。
-/

namespace CnLaw.Semantics.VillageGovernance
open CnLaw CnLaw.Organization CnLaw.VotingThreshold
open CnLaw.Semantics.GrassrootsAutonomy CnLaw.Semantics.Constitution.LocalOrgans

@[legal_auxiliary "三值析取的成立条件"]
private theorem eitherYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "布尔测试转三值的成立条件"]
private theorem testYes (b : Bool) : FactStatus.ofBool b = .established ↔ b = true := by
  cases b <;> decide

@[legal_auxiliary "逐项合并三值证据，不丢弃未知项"]
private def anyHit {α : Type} (xs : List α) (p : α → FactStatus) :=
  xs.foldr (fun x acc => (p x).or acc) FactStatus.negated

@[legal_auxiliary "三值有限析取等价于存在已证实项"]
private theorem anyYes {α : Type} (xs : List α) (p : α → FactStatus) :
    anyHit xs p = .established ↔ ∃ x ∈ xs, p x = .established := by
  induction xs with
  | nil => simp [anyHit]
  | cons x xs ih =>
    change (p x).or (anyHit xs p) = .established ↔ _
    simp [eitherYes, ih]

@[legal_model, legal_non_action] inductive Matter where
  | construction -- 涉及村庄规划、建设等乡村建设重要事项
  | subsidy -- 本村享受误工补贴的人员及补贴标准
  | proceeds -- 从村集体经济所得资金和物资的使用
  | publicWorks -- 本村公益事业的兴办和筹资筹劳方案及建设承包方案
  | assistance -- 本村重点帮扶人员、帮扶方案
  | residual -- 法律、法规规定或者村民会议认为应当由村民会议讨论决定的涉及村民利益的其他事项
  deriving DecidableEq

@[legal_model] def matters : LegalModel (List Matter) :=
  ⟨{ source := villagersFamily.source .amended2025 28 "1" "涉及村民利益的下列事项，经村民会议讨论决定方可办理："
     methods := [.literal]
     supporting := [
       ⟨villagersFamily.source .amended2025 28 "1.1" "（一）涉及村庄规划、建设等乡村建设重要事项；", .relatedProvision, "第1项。"⟩,
       ⟨villagersFamily.source .amended2025 28 "1.2" "（二）本村享受误工补贴的人员及补贴标准；", .relatedProvision, "第2项。"⟩,
       ⟨villagersFamily.source .amended2025 28 "1.3" "（三）从村集体经济所得资金和物资的使用；", .relatedProvision, "第3项。"⟩,
       ⟨villagersFamily.source .amended2025 28 "1.4" "（四）本村公益事业的兴办和筹资筹劳方案及建设承包方案；", .relatedProvision, "第4项。"⟩,
       ⟨villagersFamily.source .amended2025 28 "1.5" "（五）本村重点帮扶人员、帮扶方案；", .relatedProvision, "第5项。"⟩,
       ⟨villagersFamily.source .amended2025 28 "1.6" "（六）法律、法规规定或者村民会议认为应当由村民会议讨论决定的涉及村民利益的其他事项。", .relatedProvision, "第6项。"⟩]
     conclusion := "逐项列出判断对象，末项保留法定条件。"
     scopeNote := "按事项类别核对，不从一项推定其余事项。"
     externalFacts := ["事项归类及兜底条件。"] },
   [.construction, .subsidy, .proceeds, .publicWorks, .assistance, .residual]⟩

@[legal_model] def mattersMap : LegalModel.EnumerationMapping matters :=
  { entries := [("涉及村庄规划、建设等乡村建设重要事项", [.construction]),
                ("本村享受误工补贴的人员及补贴标准", [.subsidy]),
                ("从村集体经济所得资金和物资的使用", [.proceeds]),
                ("本村公益事业的兴办和筹资筹劳方案及建设承包方案", [.publicWorks]),
                ("本村重点帮扶人员、帮扶方案", [.assistance]),
                ("法律、法规规定或者村民会议认为应当由村民会议讨论决定的涉及村民利益的其他事项", [.residual])] }

@[legal_model] def priorDecision : LegalModel ((Matter → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 28 "1" "涉及村民利益的下列事项，经村民会议讨论决定方可办理："
     methods := [.literal]
     supporting := [
       ⟨villagersFamily.source .amended2025 28 "2" "村民会议可以授权村民代表会议讨论决定前款规定的事项。", .relatedProvision, "代表会议的权限。"⟩,
       ⟨villagersFamily.source .amended2025 28 "3" "需由村民会议或者村民代表会议决定的重要事项，应当先经村党组织研究讨论。", .relatedProvision, "重要事项前置程序。"⟩,
       ⟨villagersFamily.source .amended2025 28 "4" "村民委员会依法代行农村集体经济组织职能的，讨论决定有关集体财产和成员权益的事项，参照适用《中华人民共和国农村集体经济组织法》的相关规定。", .relatedProvision, "代行职能时的参照规则。"⟩]
     conclusion := "核对办理前的会议决定。代表会议须有授权，重要事项还须事先经村党组织研究讨论。"
     scopeNote := "代行情形转介或未排除时不判普通程序。未确认属于清单时不判断。"
     externalFacts := ["各项完整条件含村民利益及第六项依据，转介情形、其他重要性依据、先议、村民会议决定、授权及代表会议决定。"] },
   fun hit referral important prior direct mandate delegated =>
     if referral = .negated ∧ anyHit matters.expected hit = .established then
       (direct.or (mandate.and delegated)).and (((hit .construction).or important).not.or prior)
     else .undetermined⟩

theorem village_prior_iff (f : Matter → FactStatus) (r i p d m v : FactStatus) :
    priorDecision.expected f r i p d m v = .established ↔
      r = .negated ∧ (∃ x ∈ matters.expected, f x = .established) ∧
      (d = .established ∨ m = .established ∧ v = .established) ∧
      (f .construction = .negated ∧ i = .negated ∨ p = .established) := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  simp only [priorDecision, anyYes]
  split <;> try simp only [FactStatus.and_eq_established_iff, eitherYes, hn,
    FactStatus.or_eq_negated_iff]
  all_goals grind

theorem village_referral_open (f : Matter → FactStatus) (r i p d m v : FactStatus)
    (h : r ≠ .negated) : priorDecision.expected f r i p d m v = .undetermined := by
  simp [priorDecision, h]

@[legal_model] def composition : LegalModel (Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 29 "1" "村民代表会议由村民委员会成员和村民代表组成，村民代表应当占村民代表会议组成人员的五分之四以上，妇女村民代表应当占村民代表会议组成人员的三分之一以上。"
     methods := [.literal]
     conclusion := "两项比例均以全部组成人员为分母，以上含本数。"
     scopeNote := "只核两项比例，零基数或人数倒置待定。"
     externalFacts := ["按两类成员组成的会议全体人数、代表数、其中妇女代表数。"] },
   fun total reps women =>
     if total = 0 ∨ total < reps ∨ reps < women then .undetermined
     else .ofBool (decide (4*total ≤ 5*reps) && atLeastThird.meets women total)⟩

theorem village_shares_iff (n r w : Nat) :
    composition.expected n r w = .established ↔
      0 < n ∧ w ≤ r ∧ r ≤ n ∧ 4*n ≤ 5*r ∧ n ≤ 3*w := by
  simp [composition, atLeastThird, RatioThreshold.meets]
  split
  · simp; omega
  · rw [testYes]
    simp
    omega

theorem village_share_edges (k : Nat) (h : 0 < k) :
    composition.expected (15*k) (12*k) (5*k) = .established ∧
    composition.expected (15*k) (12*k-1) (5*k) ≠ .established ∧
    composition.expected (15*k) (12*k) (5*k-1) ≠ .established ∧
    composition.expected (15*k) (12*k+1) (5*k+1) = .established := by
  simp [village_shares_iff]
  omega

@[legal_model] def petition : LegalModel (Nat → Nat → FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 30 "1" "村民代表会议由村民委员会召集。村民代表会议每季度召开一次。有五分之一以上的村民代表提议，应当召集村民代表会议。"
     methods := [.literal]
     conclusion := "五分之一含本数，提议与季度例会分别判断。"
     scopeNote := "仅核提议是否触发村委会召集义务。"
     externalFacts := ["村民代表总数和提议代表数。"] },
   fun reps count =>
     if reps = 0 ∨ reps < count then .undetermined else .ofBool (decide (reps ≤ 5*count))⟩

@[legal_model] def vote : LegalModel (Nat → Nat → Nat → FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 30 "2" "村民代表会议有三分之二以上的组成人员参加方可召开，所作决定应当经到会人员的过半数同意。"
     methods := [.literal]
     conclusion := "到会门槛含本数，同意须严格过到会人数的一半。"
     scopeNote := "只核代表会议两道人数门槛。"
     externalFacts := ["全部组成人员、到会人数、同意人数。"] },
   fun total present yes =>
     if total = 0 ∨ total < present ∨ present < yes then .undetermined
     else .ofBool (atLeastTwoThirds.meets present total && strictHalf.meets yes present)⟩

theorem village_petition_iff (r x : Nat) :
    petition.expected r x = .established ↔ 0 < r ∧ x ≤ r ∧ r ≤ 5*x := by
  simp only [petition]
  split
  · simp; omega
  · rw [testYes]
    simp
    omega

theorem village_vote_iff (n a y : Nat) :
    vote.expected n a y = .established ↔
      0 < n ∧ a ≤ n ∧ y ≤ a ∧ 2*n ≤ 3*a ∧ a < 2*y := by
  simp [vote, atLeastTwoThirds, strictHalf, RatioThreshold.meets]
  split
  · simp; omega
  · rw [testYes]
    by_cases h : 2*n ≤ 3*a <;> simp [h] <;> omega

theorem village_bad_counts (n a y : Nat) (h : n = 0 ∨ n < a ∨ a < y) :
    vote.expected n a y = .undetermined ∧ composition.expected n a y = .undetermined := by
  simp [vote, composition, h]

theorem village_vote_edges (k : Nat) (h : 0 < k) :
    vote.expected (3*k) (2*k) (k+1) = .established ∧
    vote.expected (3*k) (2*k-1) k ≠ .established ∧
    vote.expected (3*k) (2*k) k ≠ .established ∧
    vote.expected (3*k) (2*k) (k-1) ≠ .established ∧
    vote.expected (3*k) (2*k+1) (k+1) = .established := by
  simp [village_vote_iff]
  omega

@[legal_model, legal_non_action] inductive Disclosure where
  | resolutions -- 本法第二十七条、第二十八条规定的由村民会议、村民代表会议讨论决定的事项及其实施情况
  | relief -- 政府拨付和接受社会捐赠的救灾救助、补贴补助等资金、物资的管理使用情况
  | cooperation -- 村民委员会协助人民政府开展工作的情况
  | consultation -- 村民委员会组织协商确定的事项及其落实情况
  | commonConcern -- 涉及本村村民利益，村民普遍关心的其他事项
  deriving DecidableEq

@[legal_model] def disclosures : LegalModel (List Disclosure) :=
  ⟨{ source := villagersFamily.source .amended2025 35 "2" "村民委员会应当及时公布下列事项，接受村民的监督："
     methods := [.literal]
     supporting := [
       ⟨villagersFamily.source .amended2025 35 "2.1" "（一）本法第二十七条、第二十八条规定的由村民会议、村民代表会议讨论决定的事项及其实施情况；", .relatedProvision, "第1项。"⟩,
       ⟨villagersFamily.source .amended2025 35 "2.2" "（二）政府拨付和接受社会捐赠的救灾救助、补贴补助等资金、物资的管理使用情况；", .relatedProvision, "第2项。"⟩,
       ⟨villagersFamily.source .amended2025 35 "2.3" "（三）村民委员会协助人民政府开展工作的情况；", .relatedProvision, "第3项。"⟩,
       ⟨villagersFamily.source .amended2025 35 "2.4" "（四）村民委员会组织协商确定的事项及其落实情况；", .relatedProvision, "第4项。"⟩,
       ⟨villagersFamily.source .amended2025 35 "2.5" "（五）涉及本村村民利益，村民普遍关心的其他事项。", .relatedProvision, "第5项。"⟩]
     conclusion := "逐项列出判断对象，末项保留法定条件。"
     scopeNote := "按事项类别核对，不从一项推定其余事项。"
     externalFacts := ["事项归类及兜底条件。"] },
   [.resolutions, .relief, .cooperation, .consultation, .commonConcern]⟩

@[legal_model] def disclosuresMap : LegalModel.EnumerationMapping disclosures :=
  { entries := [("本法第二十七条、第二十八条规定的由村民会议、村民代表会议讨论决定的事项及其实施情况", [.resolutions]),
                ("政府拨付和接受社会捐赠的救灾救助、补贴补助等资金、物资的管理使用情况", [.relief]),
                ("村民委员会协助人民政府开展工作的情况", [.cooperation]),
                ("村民委员会组织协商确定的事项及其落实情况", [.consultation]),
                ("涉及本村村民利益，村民普遍关心的其他事项", [.commonConcern])]
    termsPresent := by decide +kernel
    distinctTerms := by decide +kernel }

/-- 第三、四项中的村民委员会复用宪法组织类别。 -/
@[legal_model, legal_organization_use] def disclosureRefs : OrganizationReferences disclosuresMap :=
  ⟨fun x => match x with
    | .cooperation | .consultation => some (.organizationType villageCommitteeType)
    | _ => none⟩

example : disclosureRefs.referent .cooperation = some (.organizationType villageCommitteeType) ∧
    disclosureRefs.referent .consultation = some (.organizationType villageCommitteeType) := ⟨rfl, rfl⟩


@[legal_model] def publication : LegalModel ((Disclosure → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 35 "3" "前款规定事项中，一般事项至少每季度公布一次；财务往来较多的，财务收支情况应当每月公布一次；涉及村民利益的重大事项应当随时公布。"
     methods := [.literal]
     supporting := [
       ⟨villagersFamily.source .amended2025 35 "2" "村民委员会应当及时公布下列事项，接受村民的监督：", .relatedProvision, "及时公开的对象。"⟩]
     conclusion := "依次返回及时公开、一般事项按季、频繁往来下收支按月、重大事项随时公开的义务。"
     scopeNote := "并行核对触发条件，不推定按季即可代替随时公开。"
     externalFacts := ["各项完整归类、一般事项、财务往来较多、财务收支、涉及村民利益的重大事项。"] },
   fun hit ordinary frequent finance major =>
     let due := anyHit disclosures.expected hit
     let conflict := ordinary = .established ∧ major = .established
     (due, if conflict then .undetermined else due.and ordinary, due.and (frequent.and finance),
      if conflict then .undetermined else due.and major)⟩

@[legal_model] def posting : LegalModel (Option Nat → Option Nat → FactStatus × FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 35 "4" "公布的期限不得少于十五日。"
     methods := [.literal]
     supporting := [
       ⟨villagersFamily.source .amended2025 35 "3" "一般事项至少每季度公布一次", .relatedProvision, "一般事项最低频次。"⟩]
     conclusion := "对一般事项分别核一季至少一次及单次公布至少十五日。"
     scopeNote := "两个独立样本，可分开取证，不判重大事项是否及时。"
     externalFacts := ["完整季度内公布次数和被查一次公布的依法计入日数。"] },
   fun quarterly days =>
     (match quarterly with
      | none => .undetermined
      | some q => .ofBool (decide (1 ≤ q)),
      match days with
      | none => .undetermined
      | some d => .ofBool (decide (15 ≤ d)))⟩

theorem village_monthly_iff (f : Disclosure → FactStatus) (o b c m : FactStatus) :
    (publication.expected f o b c m).2.2.1 = .established ↔
      (∃ x ∈ disclosures.expected, f x = .established) ∧ b = .established ∧ c = .established := by
  simp [publication, FactStatus.and_eq_established_iff, anyYes]

theorem village_publicity_routes (f : Disclosure → FactStatus) (o b c m : FactStatus)
    (h : ∃ x ∈ disclosures.expected, f x = .established) :
    o ≠ .established ∨ m ≠ .established →
    publication.expected f o b c m = (.established, o, b.and c, m) := by
  intro valid
  have hc : ¬ (o = .established ∧ m = .established) := by grind
  simp [publication, (anyYes _ _).mpr h, FactStatus.established_and, hc]

example (f : Disclosure → FactStatus) (b c : FactStatus) :
    let result := publication.expected f .established b c .established
    result.2.1 = .undetermined ∧ result.2.2.2 = .undetermined := by simp [publication]

theorem village_short_display (q d : Nat) (hq : 0 < q) (hd : d < 15) :
    posting.expected (some q) (some d) = (.established, .negated) := by
  simp [posting, show 1 ≤ q by omega, show ¬ 15 ≤ d by omega, FactStatus.ofBool]

theorem village_display_missing (q d : Option Nat) :
    ((posting.expected q d).1 = .undetermined ↔ q = none) ∧
    ((posting.expected q d).2 = .undetermined ↔ d = none) := by
  cases q <;> cases d <;> simp [posting, FactStatus.ofBool] <;> repeat
    split <;> simp

theorem village_display_edges (q d : Nat) :
    ((posting.expected (some q) (some d)).1 = .established ↔ 1 ≤ q) ∧
    ((posting.expected (some q) (some d)).2 = .established ↔ 15 ≤ d) := by
  simp [posting, testYes]

/-- 无论单次日数是否已核，季度次数只按一次的门槛判断。 -/
theorem village_posting_quarterly_iff (q : Nat) (days : Option Nat) :
    ((posting.expected (some q) days).1 = .established ↔ 1 ≤ q) ∧
    ((posting.expected (some q) days).1 = .negated ↔ q < 1) := by
  by_cases h : 1 ≤ q <;> simp [posting, FactStatus.ofBool, h] <;> omega

/-- 无论季度次数是否已核，单次公布期限只按十五日的门槛判断。 -/
theorem village_posting_duration_iff (quarterly : Option Nat) (d : Nat) :
    ((posting.expected quarterly (some d)).2 = .established ↔ 15 ≤ d) ∧
    ((posting.expected quarterly (some d)).2 = .negated ↔ d < 15) := by
  by_cases h : 15 ≤ d <;> simp [posting, FactStatus.ofBool, h] <;> omega

-- 若缺季度台账就把已核日数一律判为不足，十五日这一例即失败。
example : posting.expected none (some 15) = (.undetermined, .established) := by decide

-- 反向缺证也不能把已核的一次公布判为不足。
example : posting.expected (some 1) none = (.established, .undetermined) := by decide

example : posting.expected (some 0) (some 14) = (.negated, .negated) ∧
    posting.expected (some 1) (some 15) = (.established, .established) ∧
    posting.expected (some 2) (some 16) = (.established, .established) := by decide

@[legal_model] def supervision : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 37 "1" "村应当建立村务监督委员会或者其他形式的村务监督机构，负责村民民主理财，监督村务公开等制度的落实，其成员由村民会议或者村民代表会议在村民中推选产生，其中应有具备财会、管理知识的人员。村民委员会成员及其近亲属不得担任村务监督机构成员。村务监督机构的任期与村民委员会的任期相同。"
     methods := [.literal]
     conclusion := "须为村民并经任一会议推选，同时排除村委会成员及其近亲属。"
     scopeNote := "只核个人来源与禁任。知识要求针对机构整体。"
     externalFacts := ["本村村民、两种会议推选、村委会成员、成员近亲属。"] },
   fun localVillager assembly delegates member relative =>
     (localVillager.and (assembly.or delegates)).and (member.or relative).not⟩

theorem village_supervisor_iff (l a d m k : FactStatus) :
    supervision.expected l a d m k = .established ↔
      (l = .established ∧ (a = .established ∨ d = .established)) ∧
      m = .negated ∧ k = .negated := by
  have hn (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  simp only [supervision, FactStatus.and_eq_established_iff, eitherYes, hn, FactStatus.or_eq_negated_iff]

@[legal_model] def review : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 38 "1" "村民委员会成员以及由村民或者村集体承担误工补贴的聘用人员，应当接受村民会议或者村民代表会议对其履行职责情况的民主评议。民主评议每年至少进行一次，由村务监督机构主持。"
     methods := [.literal]
     supporting := [
       ⟨villagersFamily.source .amended2025 38 "2" "村民委员会成员连续两次被评议不称职的，其职务终止。", .relatedProvision, "终止的主体及连续性。"⟩]
     conclusion := "受评范围包括两类人员，连续两次不称职的职务终止只对成员判断。"
     scopeNote := "第二项检查同一成员相邻两次评议，非成员或身份未定时不判。"
     externalFacts := ["成员、聘用、村民或村集体承担误工补贴、相邻两次分别不称职。"] },
   fun member hired subsidized previous current =>
     (member.or (hired.and subsidized),
      if member = .established then previous.and current else .undetermined)⟩

theorem village_review_scope (m h s p c : FactStatus) :
    ((review.expected m h s p c).1 = .established ↔
      m = .established ∨ h = .established ∧ s = .established) ∧
    ((review.expected m h s p c).2 = .established ↔
      m = .established ∧ p = .established ∧ c = .established) := by
  cases m <;> simp [review, eitherYes, FactStatus.and_eq_established_iff]

example (p c : FactStatus) :
    review.expected .negated .established .established p c = (.established, .undetermined) := rfl

@[legal_model] def extraAudit : LegalModel (Nat → Nat → FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 40 "1.6" "（六）本村五分之一以上的村民要求审计的其他事项。"
     methods := [.literal]
     supporting := [
       ⟨villagersFamily.source .amended2025 40 "1" "村民委员会成员实行任期和离任经济责任审计，审计包括下列事项：", .relatedProvision, "任期和离任审计。"⟩]
     conclusion := "其他事项的要求人数按全村村民计，五分之一含本数。"
     scopeNote := "仅核其他事项，不限制前五项。"
     externalFacts := ["全村村民和要求审计该事项的村民数。"] },
   fun villagers requests =>
     if villagers = 0 ∨ villagers < requests then .undetermined
     else .ofBool (decide (villagers ≤ 5*requests))⟩

@[legal_model] def exitRelease : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := villagersFamily.source .amended2025 40 "2" "审计结果应当公布，其中离任经济责任审计结果应当在下一届村民委员会选举之前公布。"
     methods := [.literal]
     conclusion := "离任审计公布时点严格早于下一届选举。"
     scopeNote := "使用同一时间轴序号。同日先后不明时不输入相等序号。"
     externalFacts := ["公布和下一届选举的时点，缺证用空值。"] },
   fun release election =>
     match release, election with
     | some x, some y => .ofBool (decide (x < y))
     | _, _ => .undetermined⟩

theorem village_audit_iff (n x : Nat) :
    extraAudit.expected n x = .established ↔ 0 < n ∧ x ≤ n ∧ n ≤ 5*x := by
  simp only [extraAudit]
  split <;> simp [testYes] <;> omega

example (n x : Nat) (h : n = 0 ∨ n < x) :
    petition.expected n x = .undetermined ∧ extraAudit.expected n x = .undetermined := by
  simp [petition, extraAudit, h]

theorem village_fifth_edges (k : Nat) (h : 0 < k) :
    petition.expected (5*k) (k-1) ≠ .established ∧
    petition.expected (5*k) k = .established ∧
    petition.expected (5*k) (k+1) = .established ∧
    extraAudit.expected (5*k) (k-1) ≠ .established ∧
    extraAudit.expected (5*k) k = .established ∧
    extraAudit.expected (5*k) (k+1) = .established := by
  simp [village_petition_iff, village_audit_iff]
  omega

theorem village_exit_before (x y : Nat) :
    exitRelease.expected (some x) (some y) = .established ↔ x < y := by
  simp [exitRelease, testYes]

theorem village_exit_unknown (x y : Option Nat) :
    exitRelease.expected x y = .undetermined ↔ x = none ∨ y = none := by
  cases x <;> cases y <;> simp [exitRelease, FactStatus.ofBool] <;> split <;> simp

example (n : Nat) :
    exitRelease.expected (some n) (some (n+1)) = .established ∧
    exitRelease.expected (some n) (some n) = .negated ∧
    exitRelease.expected (some (n+1)) (some n) = .negated := by
  simp [exitRelease, FactStatus.ofBool, show ¬ n+1 < n by omega]

example :
    let r := matters.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((28, "1"), [(28, "1.1"), (28, "1.2"), (28, "1.3"), (28, "1.4"), (28, "1.5"), (28, "1.6")]) := rfl

example :
    let r := priorDecision.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((28, "1"), [(28, "2"), (28, "3"), (28, "4")]) := rfl

example :
    let r := composition.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((29, "1"), []) := rfl

example :
    let r := petition.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((30, "1"), []) := rfl

example :
    let r := vote.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((30, "2"), []) := rfl

example :
    let r := disclosures.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((35, "2"), [(35, "2.1"), (35, "2.2"), (35, "2.3"), (35, "2.4"), (35, "2.5")]) := rfl

example :
    let r := publication.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((35, "3"), [(35, "2")]) := rfl

example :
    let r := posting.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((35, "4"), [(35, "3")]) := rfl

example :
    let r := supervision.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((37, "1"), []) := rfl

example :
    let r := review.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((38, "1"), [(38, "2")]) := rfl

example :
    let r := extraAudit.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((40, "1.6"), [(40, "1")]) := rfl

example :
    let r := exitRelease.reading
    ((r.source.provision.article, r.source.provision.paragraph),
      r.supporting.map (fun e => (e.source.provision.article, e.source.provision.paragraph))) =
      ((40, "2"), []) := rfl

end CnLaw.Semantics.VillageGovernance
