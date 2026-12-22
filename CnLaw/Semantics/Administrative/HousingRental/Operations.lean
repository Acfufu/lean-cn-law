import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.CivilCommercial.Contracts.LeaseExpiry

/-!
《住房租赁条例》（国务院令第812号，2025-07-16公布，2025-09-15施行）
https://xzfg.moj.gov.cn/front/law/detail?LawID=1774
限第二条范围内、第四十九条无特别规定排除的同一业务。布尔输入均须已查明。
届满时另用民法典第733、734条既有模型，异议不明保留待核。
-/
namespace CnLaw.Semantics.HousingRental

open CnLaw CnLaw.Semantics.LeaseExpiry

@[legal_source] def depositText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 10, "1"⟩
  quotation := "出租人收取押金的，应当在住房租赁合同中约定押金的数额、返还时间以及扣减押金的情形等事项。除住房租赁合同约定的情形以外，出租人无正当理由不得扣减押金。"

@[legal_source] def noticeText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 12, "1"⟩
  quotation := "出租人依法解除住房租赁合同的，应当通知承租人，并为承租人腾退租赁住房留出合理时间。"

@[legal_source] def forceText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 12, "2"⟩
  quotation := "出租人不得采取暴力、威胁或者其他非法方式迫使承租人解除住房租赁合同或者腾退租赁住房。"

@[legal_source] def enterpriseText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 14, "2"⟩
  quotation := "住房租赁企业，是指以自有住房或者依法取得经营管理权的他人住房开展住房租赁经营业务的企业。住房租赁企业应当具备与其经营规模相适应的自有资金、从业人员和管理能力。"

@[legal_source] def lessorText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 14, "3"⟩
  quotation := "住房租赁企业出租住房，适用本条例有关出租人的规定。"

@[legal_source] def accountText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 19, "1"⟩
  quotation := "从事转租经营的住房租赁企业应当按照规定设立住房租赁资金监管账户并向社会公示，并通过该账户办理住房租赁资金收付业务，具体办法由国务院住房城乡建设主管部门会同国务院有关部门制定。"

@[legal_source] def individualText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 20, "1"⟩
  quotation := "自然人转租他人住房开展住房租赁经营业务，经营规模达到国务院住房城乡建设主管部门会同国务院市场监督管理部门等有关部门规定标准的，适用本条例有关住房租赁企业的规定。"

@[legal_source] def penaltyText : LawSource.SourceText where
  provision := ⟨.pending "moj-1774" "住房租赁条例", "2025-09-15", .ordinary 43, "1"⟩
  quotation := "从事转租经营的住房租赁企业未按照规定设立住房租赁资金监管账户并向社会公示，或者未按照规定通过该账户办理住房租赁资金收付业务的，由县级以上地方人民政府房产管理部门责令改正，给予警告，处2万元以上10万元以下的罚款；拒不改正的，处10万元以上50万元以下的罚款。"

/-- 企业路径记录所用房源。自然人路径只查转租他人住房经营与规模。 -/
@[legal_model, legal_non_action] inductive Operator where
  | company (rentalBusiness ownHousing lawfulManagement : Bool)
  | person (sublettingBusiness meetsStandard : Bool)
  deriving DecidableEq

@[legal_model] def covered : LegalModel (Operator → Bool) :=
  ⟨{ source := individualText
     supporting := [⟨enterpriseText, .relatedProvision, "企业定义与自然人适用企业规定的路径分开。"⟩]
     methods := [.literal, .systematic]
     conclusion := "企业经营须有自有房源或依法取得管理权的他人房源。自然人转租经营达标即适用企业规定。"
     scopeNote := "仅核对这两条路径。人员、资金及管理能力要求不作为定义门槛。"
     externalFacts := ["经营性质、经营管理权和是否达到主管部门规定的规模。"] },
   fun
    | .company b own managed => b && (own || managed)
    | .person b scale => b && scale⟩

theorem company_iff (b o m : Bool) :
    covered.expected (.company b o m) ↔ b ∧ (o ∨ m) := by simp [covered]

theorem person_iff (b s : Bool) :
    covered.expected (.person b s) ↔ b ∧ s := by simp [covered]

/-- 同时经营两种房源的企业也在内。自然人须达到规定的转租经营规模。 -/
@[legal_model] def coveredCases : LegalModel (List Operator) :=
  ⟨{ source := individualText
     supporting := [⟨enterpriseText, .relatedProvision, "企业可经营自有房源或依法取得经营管理权的他人房源。"⟩]
     methods := [.literal, .systematic]
     conclusion := "按企业和自然人两条路径，列出适用住房租赁企业规定的全部事实组合。"
     scopeNote := "只在本模型的经营主体、房源和规模输入内列举，不判断规模标准的具体数值。" },
   [.company true true false, .company true false true, .company true true true,
    .person true true]⟩

@[legal_model] def operatorTerms : LegalModel.EnumerationMapping coveredCases where
  entries := [("住房租赁企业", [.company true true false, .company true false true,
                              .company true true true]),
              ("自然人", [.person true true])]

theorem covered_cases_iff (op : Operator) :
    op ∈ coveredCases.expected ↔ covered.expected op = true := by
  cases op with
  | company b o m => cases b <;> cases o <;> cases m <;> decide
  | person b s => cases b <;> cases s <;> decide

/-- 三项分别核对按规定设户、公示以及通过该户收付。 -/
@[legal_model] structure Account where
  opened : Bool
  disclosed : Bool
  routed : Bool

@[legal_model] def breach : LegalModel (Operator → Bool → Account → Bool) :=
  ⟨{ source := accountText
     supporting := [⟨individualText, .relatedProvision, "自然人转租经营达标时同样核对。"⟩]
     methods := [.systematic]
     conclusion := "转租经营者适用企业规定时，任一账户义务缺失即违反第十九条。"
     scopeNote := "企业是否从事转租单独核实。自然人路径已包含转租事实。"
     externalFacts := ["企业转租经营状态及各项账户手续、实际收付合规性。"] },
   fun op companySublets a =>
     covered.expected op && (match op with
       | .company .. => companySublets
       | .person .. => true) && !(a.opened && a.disclosed && a.routed)⟩

theorem breach_iff (op : Operator) (sub : Bool) (a : Account) :
    breach.expected op sub a ↔
      (match op with
       | .company b o m => b ∧ (o ∨ m) ∧ sub
       | .person b s => b ∧ s) ∧
      (¬a.opened ∨ ¬a.disclosed ∨ ¬a.routed) := by
  cases op <;> simp [breach, covered, and_assoc]
  all_goals grind

/-- 输出本阶段罚款区间（整数分，含两端），不累加两阶段处罚。 -/
@[legal_model] def fineFen : LegalModel (Operator → Bool → Account → Bool → Option (Nat × Nat)) :=
  ⟨{ source := penaltyText
     supporting := [⟨accountText, .relatedProvision, "账户三项义务对应处罚事由。"⟩]
     methods := [.literal, .systematic]
     conclusion := "发生账户违法时，按是否拒不改正区分罚款幅度。"
     scopeNote := "以整数分输出第四十三条的罚款区间，不决定个案金额、警告与责令改正。"
     externalFacts := ["是否已就该违法拒不改正，不以违法持续自动推定。"] },
   fun op sub a refusal => if breach.expected op sub a then
     some (if refusal then (10000000, 50000000) else (2000000, 10000000)) else none⟩

theorem fine_cases (op : Operator) (sub : Bool) (a : Account) (r : Bool) :
    (fineFen.expected op sub a r = none ↔ ¬breach.expected op sub a) ∧
    (fineFen.expected op sub a r = some (2000000, 10000000) ↔ breach.expected op sub a ∧ ¬r) ∧
    (fineFen.expected op sub a r = some (10000000, 50000000) ↔ breach.expected op sub a ∧ r) := by
  cases h : breach.expected op sub a <;> cases r <;> simp [fineFen, h]

/-- 任意候选罚款额是否落在当前阶段的区间内。 -/
theorem fine_membership (xFen : Nat) (a : Account) (op : Operator) (s r : Bool) :
    (∃ loFen hiFen, fineFen.expected op s a r = some (loFen, hiFen) ∧
      loFen ≤ xFen ∧ xFen ≤ hiFen) ↔
    breach.expected op s a ∧
      ((¬r ∧ 2000000 ≤ xFen ∧ xFen ≤ 10000000) ∨
       (r ∧ 10000000 ≤ xFen ∧ xFen ≤ 50000000)) := by
  cases h : breach.expected op s a <;> cases r <;> simp [fineFen, h, and_assoc]

theorem common_amount (xFen : Nat) (a : Account) (op : Operator) (s : Bool)
    (h : breach.expected op s a) :
    (∀ r, ∃ loFen hiFen, fineFen.expected op s a r = some (loFen, hiFen) ∧
      loFen ≤ xFen ∧ xFen ≤ hiFen) ↔ xFen = 10000000 := by
  simp [Bool.forall_bool, fine_membership, h]
  omega

-- 同一企业已设户且已公示，但未通过该户收付。交点两侧各一分只落入一档。
example (r : Bool) :
    (∃ loFen hiFen, fineFen.expected (.company true false true) true ⟨true,true,false⟩ r =
        some (loFen, hiFen) ∧ loFen ≤ 9999999 ∧ 9999999 ≤ hiFen) ↔ ¬r := by
  simp [fine_membership, breach, covered]

example (r : Bool) :
    (∃ loFen hiFen, fineFen.expected (.company true false true) true ⟨true,true,false⟩ r =
        some (loFen, hiFen) ∧ loFen ≤ 10000001 ∧ 10000001 ≤ hiFen) ↔ r := by
  simp [fine_membership, breach, covered]

/-- 一次检查一个出租人。三个约定事项只列法条明示部分。调用时宜按字段名赋值。 -/
@[legal_model] structure Deposit where
  collected : Bool
  amountSpecified : Bool
  returnTimeSpecified : Bool
  groundsSpecified : Bool
  deducted : Bool
  agreedCase : Bool
  justified : Bool

@[legal_model] def depositIssues : LegalModel (Deposit → Bool × Bool) :=
  ⟨{ source := depositText
     supporting := [⟨lessorText, .relatedProvision, "企业出租住房也须遵守出租人规定。"⟩]
     methods := [.literal]
     conclusion := "分别判断明示约定事项缺漏与约定情形外无正当理由扣减。"
     scopeNote := "未命中禁止不授予扣款权。约定情形须能适用于本次扣减，不从条款存在推定。同笔押金若记录为未收却已扣，应复核事实并保留扣减提示。"
     externalFacts := ["是否收取押金、约定内容、实际扣减及其依据。"] },
   fun d => (d.collected && !(d.amountSpecified && d.returnTimeSpecified && d.groundsSpecified),
     d.deducted && !d.agreedCase && !d.justified)⟩

theorem deposit_iff (d : Deposit) :
    ((depositIssues.expected d).1 ↔ d.collected ∧
      (¬d.amountSpecified ∨ ¬d.returnTimeSpecified ∨ ¬d.groundsSpecified)) ∧
    ((depositIssues.expected d).2 ↔ d.deducted ∧ ¬d.agreedCase ∧ ¬d.justified) := by
  simp [depositIssues, and_assoc]
  all_goals grind

/-- 按构造参数顺序独立核对两项输出。收取事实只影响约定缺漏判断。 -/
theorem deposit_by_position (collected amount time grounds deducted agreed justified : Bool) :
    depositIssues.expected ⟨collected, amount, time, grounds, deducted, agreed, justified⟩ =
      (collected && (!amount || !time || !grounds), deducted && !agreed && !justified) := by
  simp [depositIssues, Bool.not_and, Bool.or_assoc]

@[legal_model] def exitIssues : LegalModel (Bool → Bool → Bool → Bool → Bool × Bool) :=
  ⟨{ source := noticeText
     supporting := [⟨forceText, .relatedProvision, "禁止非法迫使解除或腾退不以依法解除为限。"⟩]
     methods := [.literal]
     conclusion := "出租人依法解除时须通知并留合理腾退时间。非法强迫另行判断。"
     scopeNote := "单纯租期届满不输入依法解除。合理时间不设固定日数。"
     externalFacts := ["出租人依法解除、通知、合理腾退时间及以暴力、威胁或其他非法方式迫使解除或腾退的事实。"] },
   fun terminated notified time coercion => (terminated && !(notified && time), coercion)⟩

theorem exit_iff (t n w c : Bool) :
    ((exitIssues.expected t n w c).1 ↔ t ∧ (¬n ∨ ¬w)) ∧
    (exitIssues.expected t n w c).2 = c := by
  cases n <;> cases w <;> simp [exitIssues]

/-- 同一原租期届满且继续使用。异议改变返还判断，不能代替扣款依据或排除强迫禁令。 -/
theorem expiry_limits (o : Fact) (n w : Bool) (d : Deposit)
    (hd : d.deducted) (ha : ¬d.agreedCase) (hj : ¬d.justified) :
    returnDuty .yes .yes o =
      (match o with | .yes => .due | .no => .continuing | .unknown => .pending) ∧
    (depositIssues.expected d).2 = true ∧
    exitIssues.expected false n w true = (false, true) := by
  exact ⟨by cases o <;> rfl, (deposit_iff d).2.mpr ⟨hd, ha, hj⟩, rfl⟩

example : fineFen.expected (.person true false) false ⟨true,false,true⟩ true = none ∧
    fineFen.expected (.person true true) false ⟨true,false,true⟩ true = some (10000000,50000000) ∧
    fineFen.expected (.company true true false) false ⟨false,false,false⟩ false = none := by decide

example : depositIssues.expected ⟨true,true,false,true,true,true,false⟩ = (true,false) ∧
    depositIssues.expected ⟨true,true,true,true,true,false,false⟩ = (false,true) ∧
    depositIssues.expected ⟨true,true,true,true,true,false,true⟩ = (false,false) := by decide

/-- 同一已到期返还义务下，两次扣款的正当理由不同，第十条的禁止结论相反。 -/
theorem due_does_not_decide_deduction (e u o : Fact) (h : returnDuty e u o = .due) :
    e = .yes ∧ (u = .no ∨ o = .yes) ∧
    (depositIssues.expected ⟨true,true,true,true,true,false,false⟩).2 = true ∧
    (depositIssues.expected ⟨true,true,true,true,true,false,true⟩).2 = false := by
  obtain ⟨he, hu⟩ := (return_due_iff e u o).mp h
  exact ⟨he, hu, rfl, rfl⟩

example : returnDuty .yes .yes .yes = .due ∧
    returnDuty .yes .yes .no = .continuing ∧
    returnDuty .yes .yes .unknown = .pending ∧
    exitIssues.expected true true false false = (true,false) ∧
    exitIssues.expected true true true false = (false,false) := by decide

example : fineFen.expected (.company true false true) true ⟨true,true,false⟩ false =
      some (2000000,10000000) ∧
    fineFen.expected (.company true false true) true ⟨true,true,true⟩ false = none := by decide

end CnLaw.Semantics.HousingRental
