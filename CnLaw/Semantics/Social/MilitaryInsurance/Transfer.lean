import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国军人保险法》参保、补助与军地接续
2012-04-27 通过，2012-07-01 施行。https://www.nhsa.gov.cn/art/2012/4/27/art_53_1182.html
第13、15、22条区分退役补助与入伍前参保。第25至27条分开核实配偶缴费、
随军前参保、离开随军未就业状态时的接续及分险种年限。第29条第2款另查停补。
每次核对同一人同一事件。主体或记录一致性未获确认时不作个案判断。
-/

namespace CnLaw.Semantics.MilitaryInsurance.Transfer
open CnLaw CnLaw.Organization

/-- 只在主体、时序与材料一致性均核实的范围内评价本项条件。 -/
@[legal_model] def inScope (valid test : FactStatus) : FactStatus :=
  if valid = .established then test else .undetermined

@[legal_model] def pensionGrant : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 13 "1"
        "军人退出现役参加基本养老保险的，国家给予退役养老保险补助。"
     methods := [.literal]
     conclusion := "退出现役与参加基本养老保险共同触发国家补助，未限定为职工险。"
     scopeNote := "仅核第13条的一般条件，不推算金额或特殊安置办法。"
     externalFacts := ["军人身份与记录一致性、退出现役、相应基本养老保险参保事实。"] },
   fun valid released insured => inScope valid (released.and insured)⟩

theorem discharge_grant_iff (v r i) :
    pensionGrant.expected v r i = .established ↔
      v = .established ∧ r = .established ∧ i = .established := by
  cases v <;> cases r <;> cases i <;> decide

/-- 已触发与双方已办齐分别评价。未触发时不据此判定履行情况。 -/
@[legal_model] def jointHandling (valid prior civil military : FactStatus) :
    FactStatus × FactStatus :=
  let duty := inScope valid prior
  (duty, inScope duty (civil.and military))

@[legal_model] def priorPension :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 15 "1"
        "军人入伍前已经参加基本养老保险的，由地方社会保险经办机构和军队后勤（联勤）机关财务部门办理基本养老保险关系转移接续手续。"
     methods := [.literal]
     conclusion := "以入伍前已参加基本养老保险为触发条件，双方均办才算办齐。"
     scopeNote := "只查军人的接续手续，不推断资金流向。"
     externalFacts := ["军人身份及材料一致性、入伍前已参加基本养老保险、地方经办与军方财务各自办理事实。"] },
   jointHandling⟩

@[legal_model] def priorMedical :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 22 "1"
        "军人入伍前已经参加基本医疗保险的，由地方社会保险经办机构和军队后勤（联勤）机关财务部门办理基本医疗保险关系转移接续手续。"
     methods := [.literal]
     conclusion := "以入伍前已参加基本医疗保险为触发条件，双方均办才算办齐。"
     scopeNote := "只查军人的接续手续，不推断资金流向。"
     externalFacts := ["军人身份及材料一致性、入伍前已参加基本医疗保险、地方经办与军方财务各自办理事实。"] },
   jointHandling⟩

theorem enlistment_pension_complete (v p c m) :
    (priorPension.expected v p c m).2 = .established ↔
      v = .established ∧ p = .established ∧ c = .established ∧ m = .established := by
  cases v <;> cases p <;> simp [priorPension, jointHandling, inScope, FactStatus.and_eq_established_iff]

/-- 两种入伍前记录分别判断。任一方尚未办理不消灭已经触发的手续义务。 -/
theorem enlistment_medical_independent (p c m) :
    (priorPension.expected .established p c m).1 = p ∧
    priorMedical.expected .established .established c m = (.established, c.and m) ∧
    priorMedical.expected .established .negated c m = (.negated, .undetermined) := by
  exact ⟨rfl, rfl, rfl⟩

/-- 随军未就业配偶的两类保险，分别对应地方职工养老、医保。 -/
@[legal_model, legal_non_action] inductive Cover where
  | pension | medical
  deriving DecidableEq

@[legal_model] def premiumKinds : LegalModel (List Cover) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 25 "1" "养老保险费和医疗保险费"
     methods := [.literal]
     conclusion := "按原文顺序分别核对养老和医疗。"
     scopeNote := "仅列本句缴费范围。" },
   [.pension, .medical]⟩

@[legal_model] def premiumTerms : LegalModel.EnumerationMapping premiumKinds where
  entries := [("养老保险费", [.pension]), ("医疗保险费", [.medical])]

/-- 对每一险种，分别输出缴费义务触发与已经缴费。国家补助另与停补规则联查。 -/
@[legal_model] def spousePremium :
    LegalModel (FactStatus → FactStatus → (Cover → FactStatus) → Cover → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 25 "1"
        "随军未就业的军人配偶参加保险，应当缴纳养老保险费和医疗保险费，国家给予相应的补助。"
     methods := [.literal]
     conclusion := "参保即须缴纳两项，已缴事实分险种核实。相应补助以参保为正面条件。"
     scopeNote := "不把实缴设成法条明示的参保前提，不计算标准。"
     externalFacts := ["随军未就业配偶身份和材料一致性、参保、各险实缴情况。"] },
   fun valid insured paid k =>
     let due := inScope valid (insured.and (.ofBool (premiumKinds.expected.contains k)))
     (due, inScope due (paid k))⟩

theorem spouse_premium_both (paid : Cover → FactStatus) (k : Cover) :
    spousePremium.expected .established .established paid k = (.established, paid k) ∧
    spousePremium.expected .established .undetermined paid k = (.undetermined, .undetermined) := by
  cases k <;> exact ⟨rfl, rfl⟩

@[legal_model] def priorSpouse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 26 "1"
        "随军未就业的军人配偶随军前已经参加社会保险的，由地方社会保险经办机构和军队后勤（联勤）机关财务部门办理保险关系转移接续手续。"
     methods := [.literal]
     conclusion := "以随军前已参加社会保险为触发条件，双方均办才算办齐。"
     scopeNote := "只查随军未就业的军人配偶的接续手续，不推断资金流向。"
     externalFacts := ["随军未就业的军人配偶身份及材料一致性、随军前已参加社会保险、地方经办与军方财务各自办理事实。"] },
   jointHandling⟩

/-- 随军前参保事实未定，即使两方都已办理也不反推本条适用。 -/
theorem spouse_inbound_joint (c m) :
    priorSpouse.expected .established .established c m = (.established, c.and m) ∧
    priorSpouse.expected .established .undetermined c m = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl⟩

theorem military_inbound_unverified (v : FactStatus) (p c m) (h : v ≠ .established) :
    priorSpouse.expected v p c m = (.undetermined, .undetermined) ∧
    priorPension.expected v p c m = (.undetermined, .undetermined) ∧
    priorMedical.expected v p c m = (.undetermined, .undetermined) := by
  cases v <;> first | contradiction | exact ⟨rfl, rfl, rfl⟩

@[legal_model] def exitKinds : LegalModel (List Cover) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 27 "1" "养老保险、医疗保险关系"
     methods := [.literal]
     conclusion := "按原文顺序分别核对养老和医疗。"
     scopeNote := "仅列本句转入范围。" },
   [.pension, .medical]⟩

@[legal_model] def exitTerms : LegalModel.EnumerationMapping exitKinds where
  entries := [("养老保险", [.pension]), ("医疗保险", [.medical])]

/-- 每一险种分别取证。军方转入关系和相应资金，地方办理接续。 -/
@[legal_model] structure Handover where
  relation : FactStatus
  funds : FactStatus
  continuation : FactStatus

@[legal_model] def spouseExit :
    LegalModel (FactStatus → FactStatus → FactStatus → Handover → Cover → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 27 "1"
        "随军未就业的军人配偶实现就业或者军人退出现役时，由军队后勤（联勤）机关财务部门将其养老保险、医疗保险关系和相应资金转入地方社会保险经办机构，地方社会保险经办机构办理相应的转移接续手续。"
     methods := [.literal]
     conclusion := "就业和退役任一即触发。逐险核对关系、相应资金和地方接续，缺一不能认定办齐。"
     scopeNote := "就事件前随军未就业身份判断。第二个输出只在触发时评价该险履行。"
     externalFacts := ["事件前身份及材料一致性、配偶就业、军人退役、所查险种三项办理事实。"] },
   fun valid job released record k =>
     let due := inScope valid ((job.or released).and (.ofBool (exitKinds.expected.contains k)))
     (due, inScope due (record.relation.and (record.funds.and record.continuation)))⟩

theorem spouse_exit_either (v j r x k) :
    (spouseExit.expected v j r x k).1 = .established ↔
      v = .established ∧ (j = .established ∨ r = .established) := by
  simp only [spouseExit]
  cases k <;> cases v <;> cases j <;> cases r <;> decide

theorem spouse_exit_pending (x k) :
    spouseExit.expected .established .undetermined .negated x k =
      (.undetermined, .undetermined) ∧
    spouseExit.expected .established .negated .negated x k = (.negated, .undetermined) := by
  cases k <;> exact ⟨rfl, rfl⟩

theorem spouse_exit_negated_iff (j r x k) :
    (spouseExit.expected .established j r x k).1 = .negated ↔
      j = .negated ∧ r = .negated := by
  simp only [spouseExit]
  cases k <;> cases j <;> cases r <;> decide

/-- 一事已排除、另一事待核时，即使手续齐全也不能倒推事件。 -/
theorem spouse_exit_unknown_event (x k) :
    spouseExit.expected .established .negated .undetermined x k =
      (.undetermined, .undetermined) ∧
    spouseExit.expected .established .undetermined .negated x k =
      (.undetermined, .undetermined) := by
  cases k <;> exact ⟨rfl, rfl⟩

example : spouseExit.expected .established .negated .undetermined
    ⟨.established, .established, .established⟩ .pension = (.undetermined, .undetermined) := rfl

/-- 任一事件已确认，另一事件的取值不影响触发和逐险履行判断。 -/
theorem spouse_exit_one_known (other x k) :
    spouseExit.expected .established .established other x k =
      (.established, x.relation.and (x.funds.and x.continuation)) ∧
    spouseExit.expected .established other .established x k =
      (.established, x.relation.and (x.funds.and x.continuation)) := by
  cases k <;> cases other <;> exact ⟨rfl, rfl⟩

theorem spouse_exit_discharge_complete (j k) :
    spouseExit.expected .established j .established
      ⟨.established, .established, .established⟩ k = (.established, .established) :=
  (spouse_exit_one_known j ⟨.established, .established, .established⟩ k).2

theorem spouse_exit_complete (v j r x k) :
    (spouseExit.expected v j r x k).2 = .established ↔
      v = .established ∧ (j = .established ∨ r = .established) ∧
      x.relation = .established ∧ x.funds = .established ∧ x.continuation = .established := by
  change inScope (spouseExit.expected v j r x k).1
    (x.relation.and (x.funds.and x.continuation)) = _ ↔ _
  have scope (d f : FactStatus) : inScope d f = .established ↔
      d = .established ∧ f = .established := by cases d <;> cases f <;> decide
  simp only [scope, spouse_exit_either, FactStatus.and_eq_established_iff, and_assoc]

@[legal_model] def accompanyingKinds : LegalModel (List Cover) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 27 "2" "养老保险、医疗保险缴费年限"
     methods := [.literal]
     conclusion := "随军未就业期间的养老和医疗缴费各归本险。"
     scopeNote := "只列随军段。" },
   [.pension, .medical]⟩

@[legal_model] def accompanyingTerms : LegalModel.EnumerationMapping accompanyingKinds where
  entries := [("养老保险", [.pension]), ("医疗保险", [.medical])]

@[legal_model] def creditKinds : LegalModel (List Cover) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 27 "2" "职工基本养老保险、职工基本医疗保险"
     methods := [.literal]
     conclusion := "按原文顺序分别核对养老和医疗。"
     scopeNote := "仅列本句地方合并范围。" },
   [.pension, .medical]⟩

@[legal_model] def creditTerms : LegalModel.EnumerationMapping creditKinds where
  entries := [("职工基本养老保险", [.pension]), ("职工基本医疗保险", [.medical])]

/-- 每次查询一个险种。时长使用相同精确单位，缺证或重叠未清不作加法。 -/
@[legal_model] def spouseCredit :
    LegalModel (FactStatus → (Cover → Option Nat) → (Cover → Option Nat) → Cover → Option Nat) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 27 "2"
        "军人配偶在随军未就业期间的养老保险、医疗保险缴费年限与其在地方参加职工基本养老保险、职工基本医疗保险的缴费年限合并计算。"
     methods := [.literal]
     conclusion := "将随军未就业期间的缴费与地方对应职工险缴费相加，不以随军时长替代缴费。"
     scopeNote := "仅合并缴费年限，不推定待遇资格或手续完成。"
     assumptions := ["同险种两段用同一精确单位，已确认无缴费记零。"]
     externalFacts := ["主体与记录可合并性（含重复期间核清）、随军与地方各险缴费时长。"] },
   fun valid accompanying civilian k =>
     if valid = .established ∧ accompanyingKinds.expected.contains k ∧ creditKinds.expected.contains k then
       (accompanying k).bind fun a => (civilian k).map (a + ·)
     else none⟩

theorem spouse_credit_missing (v a b k) :
    spouseCredit.expected v a b k = none ↔
      v ≠ .established ∨ a k = none ∨ b k = none := by
  cases k <;> cases v <;> simp [spouseCredit, accompanyingKinds, creditKinds] <;>
    cases ha : a _ <;> cases hb : b _ <;> simp

theorem spouse_credit_sum (a b : Cover → Option Nat) (k u w) (ha : a k = some u) (hb : b k = some w) :
    spouseCredit.expected .established a b k = some (u + w) := by
  cases k <;> simp [spouseCredit, accompanyingKinds, creditKinds, ha, hb]

/-- 任意一段从零增加一个单位，另一段固定。 -/
theorem spouse_credit_edges (n : Nat) (k : Cover) :
    spouseCredit.expected .established (fun _ => some 0) (fun _ => some n) k = some n ∧
    spouseCredit.expected .established (fun _ => some 1) (fun _ => some n) k = some (n+1) ∧
    spouseCredit.expected .established (fun _ => some n) (fun _ => some 0) k = some n ∧
    spouseCredit.expected .established (fun _ => some n) (fun _ => some 1) k = some (n+1) := by
  cases k <;> simp [spouseCredit, accompanyingKinds, creditKinds, Nat.add_comm]

/-- 拒绝对象按提供者与内容区分。 -/
@[legal_model, legal_non_action] inductive Offer where
  | placement | suitableJob | training
  deriving DecidableEq

@[legal_model] def offers : LegalModel (List Offer) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 29 "2"
        "当地人民政府就业安置，或者无正当理由拒不接受当地人民政府指定部门、机构介绍的适当工作、提供的就业培训"
     methods := [.literal]
     conclusion := "安置由当地政府作出，适当工作和就业培训须由其指定部门、机构介绍或提供。"
     scopeNote := "只列拒绝对象，不从一般求职失败推定拒绝。" },
   [.placement, .suitableJob, .training]⟩

@[legal_model] def offerTerms : LegalModel.EnumerationMapping offers where
  entries := [("就业安置", [.placement]), ("适当工作", [.suitableJob]), ("就业培训", [.training])]

/-- 三种拒绝各自核实正当理由，不能将一次拒绝的理由移给另一次。 -/
@[legal_model] structure Refusal where
  refused : FactStatus
  justified : FactStatus

@[legal_model] def withoutCause (x : Refusal) : FactStatus :=
  x.refused.and x.justified.not

/-- 第一项输出停补事由，第二项为参保且未命中停补事由的补助条件。 -/
@[legal_model] def spouseSubsidy :
    LegalModel (FactStatus → FactStatus → (Offer → Refusal) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_021", "2012-07-01"⟩ 29 "2"
        "随军未就业的军人配偶无正当理由拒不接受当地人民政府就业安置，或者无正当理由拒不接受当地人民政府指定部门、机构介绍的适当工作、提供的就业培训的，停止给予保险缴费补助。"
     methods := [.literal, .systematic]
     supporting := [⟨spousePremium.reading.source, .relatedProvision, "第25条第1款给出补助正面条件。"⟩]
     conclusion := "任一法定拒绝无正当理由即触发停补事由。另查是否参保且各停补事由均已排除。"
     scopeNote := "只查本次是否满足两条合读的条件，不判断追缴或恢复日期。"
     externalFacts := ["随军未就业配偶身份和材料一致性、参保、拒绝当地政府安置、拒绝其指定部门或机构介绍的适当工作或提供的就业培训、各自正当理由。"] },
   fun valid insured facts =>
     let stop := offers.expected.foldr (fun k acc => (withoutCause (facts k)).or acc) .negated
     (inScope valid stop, inScope valid (insured.and stop.not))⟩

theorem spouse_stop_any (f : Offer → Refusal) (i) :
    (spouseSubsidy.expected .established i f).1 = .established ↔
      ((f .placement).refused = .established ∧ (f .placement).justified = .negated) ∨
      ((f .suitableJob).refused = .established ∧ (f .suitableJob).justified = .negated) ∨
      ((f .training).refused = .established ∧ (f .training).justified = .negated) := by
  have disj (x y : FactStatus) : x.or y = .established ↔
      x = .established ∨ y = .established := by cases x <;> cases y <;> decide
  have neg (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  simp [spouseSubsidy, offers, inScope, disj, withoutCause, FactStatus.and_eq_established_iff, neg]

theorem spouse_subsidy_clear (i f) :
    (spouseSubsidy.expected .established i f).2 = .established ↔
      i = .established ∧ withoutCause (f .placement) = .negated ∧
      withoutCause (f .suitableJob) = .negated ∧ withoutCause (f .training) = .negated := by
  have neg (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  simp [spouseSubsidy, offers, inScope, FactStatus.and_eq_established_iff, neg, FactStatus.or_eq_negated_iff]

/-- 第一位只表示停补事由，不据此推定已有补助可停。 -/
theorem spouse_stop_independent (v i i' f) :
    (spouseSubsidy.expected v i f).1 = (spouseSubsidy.expected v i' f).1 := rfl

theorem spouse_uninsured_no_subsidy (f) :
    (spouseSubsidy.expected .established .negated f).2 = .negated := by
  rfl

/-- 任何一类拒绝的理由待核且其余事由排除时，参保者两项均待核。 -/
theorem spouse_refusal_pending (k : Offer) (f : Offer → Refusal)
    (hr : (f k).refused = .established) (hj : (f k).justified = .undetermined)
    (rest : ∀ o, o ≠ k → withoutCause (f o) = .negated) :
    spouseSubsidy.expected .established .established f = (.undetermined, .undetermined) := by
  have pending : withoutCause (f k) = .undetermined := by
    rw [withoutCause, hr, hj]
    rfl
  simp only [spouseSubsidy, offers, List.foldr]
  cases k
  · rw [pending, rest .suitableJob (by decide), rest .training (by decide)]
    rfl
  · rw [rest .placement (by decide), pending, rest .training (by decide)]
    rfl
  · rw [rest .placement (by decide), rest .suitableJob (by decide), pending]
    rfl

example : spouseSubsidy.expected .established .negated
    (fun _ => ⟨.established, .negated⟩) = (.established, .negated) := rfl

example : spouseSubsidy.expected .established .established (fun
    | .placement => ⟨.established, .undetermined⟩
    | _ => ⟨.negated, .undetermined⟩) = (.undetermined, .undetermined) := rfl

example : spouseSubsidy.expected .established .established (fun
    | .training => ⟨.established, .undetermined⟩
    | _ => ⟨.negated, .undetermined⟩) = (.undetermined, .undetermined) := rfl

example : spouseSubsidy.expected .established .established (fun
    | .placement => ⟨.negated, .undetermined⟩
    | .suitableJob => ⟨.established, .undetermined⟩
    | .training => ⟨.established, .established⟩) = (.undetermined, .undetermined) := rfl

example : spouseExit.expected .established .negated .established
    ⟨.established, .negated, .established⟩ .medical = (.established, .negated) := rfl

example :
    [pensionGrant.reading,
     priorPension.reading,
     priorMedical.reading,
     premiumKinds.reading,
     spousePremium.reading,
     priorSpouse.reading,
     exitKinds.reading,
     spouseExit.reading,
     accompanyingKinds.reading,
     creditKinds.reading,
     spouseCredit.reading,
     offers.reading,
     spouseSubsidy.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [((13, "1"), []),
     ((15, "1"), []),
     ((22, "1"), []),
     ((25, "1"), []),
     ((25, "1"), []),
     ((26, "1"), []),
     ((27, "1"), []),
     ((27, "1"), []),
     ((27, "2"), []),
     ((27, "2"), []),
     ((27, "2"), []),
     ((29, "2"), []),
     ((29, "2"), [(25, "1")])] := rfl

end CnLaw.Semantics.MilitaryInsurance.Transfer
