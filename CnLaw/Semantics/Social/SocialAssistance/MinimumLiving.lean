import CnLaw.Kernel.LegalModel.Attributes

/-!
《社会救助暂行办法》（国务院令第649号，2019-03-02修订）第二章。
https://xzfg.moj.gov.cn/front/law/detail?LawID=413
仅重放本版程序。2026-07-01起另核《社会救助法》及当地权限配置。
布尔量均为已查明事实，缺证不能填假。各步骤按同一家庭、同一次办理核对。
-/
namespace CnLaw.Semantics.Social.SocialAssistance.MinimumLiving
open CnLaw

@[legal_model] def qualification :
    LegalModel (Int → Nat → Nat → Bool → Option Bool) :=
  ⟨{ source := ⟨⟨.pending "state_council_649" "社会救助暂行办法", "2019-03-02", 9, "1"⟩,
        "国家对共同生活的家庭成员人均收入低于当地最低生活保障标准，且符合当地最低生活保障家庭财产状况规定的家庭，给予最低生活保障。"⟩
     methods := [.literal]
     conclusion := "人均收入须严格低于标准，且财产合规。"
     scopeNote := "零人无法计算人均值。保留有符号核定收入，不自行推定扣减。"
     externalFacts := ["按第十条地方办法核定的同期总收入、共同生活人数、当地标准及财产合规性。"] },
   fun incomeFen members standardFen assets =>
     if members = 0 then none
     else some (decide (incomeFen < (members : Int) * standardFen) && assets)⟩


theorem empty_iff (i : Int) (n s : Nat) (a : Bool) :
    qualification.expected i n s a = none ↔ n = 0 := by
  simp [qualification]

theorem qualifies_iff (i : Int) (n s : Nat) (a : Bool) :
    qualification.expected i n s a = some true ↔
      n ≠ 0 ∧ i < (n : Int) * s ∧ a = true := by
  by_cases h : n = 0 <;> simp [qualification, h]

theorem excluded_iff (i : Int) (n s : Nat) (a : Bool) :
    qualification.expected i n s a = some false ↔
      n ≠ 0 ∧ ((n : Int) * s ≤ i ∨ a = false) := by
  by_cases h : n = 0 <;> cases a <;> simp [qualification, h]

theorem one_fen (n s : Nat) (h : n ≠ 0) :
    let t := (n : Int) * s
    qualification.expected (t - 1) n s true = some true ∧
    qualification.expected t n s true = some false ∧
    qualification.expected (t + 1) n s true = some false := by
  simp [qualifies_iff, excluded_iff, h]
  omega

@[legal_model] def filing :
    LegalModel (Bool → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨⟨.pending "state_council_649" "社会救助暂行办法", "2019-03-02", 11, "1.1"⟩,
        "（一）由共同生活的家庭成员向户籍所在地的乡镇人民政府、街道办事处提出书面申请；家庭成员申请有困难的，可以委托村民委员会、居民委员会代为提出申请。"⟩
     methods := [.literal]
     conclusion := "向户籍地乡镇政府或街道办事处书面申请，申请困难时可委托村委会或居委会代提。"
     scopeNote := "只核本项明列路径，代提沿用书面形式。"
     externalFacts := ["受件机关及地域、书面形式、共同生活成员本人提出、申请困难、两类委员会之一受托代提。"] },
   fun localOffice written member difficulty mandatedCommittee =>
     localOffice && written && (member || (difficulty && mandatedCommittee))⟩

@[legal_model] def referral :
    LegalModel (Bool → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨⟨.pending "state_council_649" "社会救助暂行办法", "2019-03-02", 11, "1.2"⟩,
        "（二）乡镇人民政府、街道办事处应当通过入户调查、邻里访问、信函索证、群众评议、信息核查等方式，对申请人的家庭收入状况、财产状况进行调查核实，提出初审意见，在申请人所在村、社区公示后报县级人民政府民政部门审批。"⟩
     methods := [.literal]
     conclusion := "初审公示在报批之前，收入与财产均须核实。"
     scopeNote := "调查手段开放，未要求逐一采用。"
     externalFacts := ["乡镇政府或街道办事处核实两项后出具意见、意见在申请人所在村或社区报批前公示、报县级政府民政部门。"] },
   fun incomeChecked assetsChecked opinion publicBeforeReferral sentToCounty =>
     incomeChecked && assetsChecked && opinion && publicBeforeReferral && sentToCounty⟩

@[legal_model] def decision :
    LegalModel (Bool → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨⟨.pending "state_council_649" "社会救助暂行办法", "2019-03-02", 11, "1.3"⟩,
        "（三）县级人民政府民政部门经审查，对符合条件的申请予以批准，并在申请人所在村、社区公布；对不符合条件的申请不予批准，并书面向申请人说明理由。"⟩
     methods := [.literal]
     conclusion := "批准后公布与不批准书面说明理由分别核查。"
     scopeNote := "只评价县级政府民政部门已作出的二择一决定。"
     externalFacts := ["条件是否满足、县民政审查、是否批准、在申请人所在村或社区公布批准结果、向申请人书面说明拒批理由。"] },
   fun eligible reviewed approved announced writtenReasons =>
     reviewed && (if eligible then approved && announced else !approved && writtenReasons)⟩


theorem filing_iff (l w m d c : Bool) :
    filing.expected l w m d c = true ↔
      l = true ∧ w = true ∧ (m = true ∨ d = true ∧ c = true) := by
  simp [filing, and_assoc]

theorem referral_iff (i a o p s : Bool) :
    referral.expected i a o p s = true ↔
      i = true ∧ a = true ∧ o = true ∧ p = true ∧ s = true := by
  simp [referral, and_assoc]

theorem decision_iff (e r a p w : Bool) :
    decision.expected e r a p w = true ↔
      r = true ∧ a = e ∧ (if e then p = true else w = true) := by
  cases e <;> simp [decision]

/-- 同一案卷中，初审公示始终要查，随后按资格分别核对结果。 -/
theorem dossier_iff (i : Int) (n s : Nat) (b x y o pre sent r a post w : Bool) :
    (referral.expected x y o pre sent = true ∧
      (qualification.expected i n s b).map (fun e => decision.expected e r a post w) = some true) ↔
    (x = true ∧ y = true ∧ o = true ∧ pre = true ∧ sent = true) ∧
      n ≠ 0 ∧ r = true ∧
      ((a = true ∧ i < (n : Int) * s ∧ b = true ∧ post = true) ∨
       (a = false ∧ ((n : Int) * s ≤ i ∨ b = false) ∧ w = true)) := by
  rw [referral_iff]
  cases h : qualification.expected i n s b with
  | none => simp [(empty_iff ..).mp h]
  | some e =>
    cases e
    · obtain ⟨hn, he⟩ := (excluded_iff ..).mp h
      cases a <;> simp [decision, hn, he, and_assoc] <;> grind
    · obtain ⟨hn, hi, hb⟩ := (qualifies_iff ..).mp h
      simp [decision, hn, hi, hb, Int.not_le.mpr hi, and_assoc]

@[legal_model] def report :
    LegalModel (Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨⟨.pending "state_council_649" "社会救助暂行办法", "2019-03-02", 13, "1"⟩,
        "最低生活保障家庭的人口状况、收入状况、财产状况发生变化的，应当及时告知乡镇人民政府、街道办事处。"⟩
     methods := [.literal]
     conclusion := "任一变化均触发及时告知。"
     scopeNote := "检查有无违反该条件义务，无变化时不推定已经报告。"
     externalFacts := ["在保家庭三项变化及是否及时告知乡镇政府或街道办。"] },
   fun population income property timelyNotice =>
     !(population || income || property) || timelyNotice⟩

@[legal_model] def periodic :
    LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨⟨.pending "state_council_649" "社会救助暂行办法", "2019-03-02", 13, "2"⟩,
        "县级人民政府民政部门以及乡镇人民政府、街道办事处应当对获得最低生活保障家庭的人口状况、收入状况、财产状况定期核查。"⟩
     methods := [.literal]
     conclusion := "两方面都须定期核查。"
     scopeNote := "独立于家庭有无报告，不规定频次。"
     externalFacts := ["县级政府民政部门、乡镇政府或街道办各自是否定期核查人口、收入和财产三项。"] },
   fun county localReview =>
     county && localReview⟩

@[legal_model] def adjustment :
    LegalModel (Bool → Bool → Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨⟨.pending "state_council_649" "社会救助暂行办法", "2019-03-02", 13, "3"⟩,
        "最低生活保障家庭的人口状况、收入状况、财产状况发生变化的，县级人民政府民政部门应当及时决定增发、减发或者停发最低生活保障金；决定停发最低生活保障金的，应当书面说明理由。"⟩
     methods := [.literal]
     conclusion := "变化要求及时决定增减或停发，作出停发决定须书面说明理由。"
     scopeNote := "分别查两项义务，不从变化推出具体决定，也不排除其他依据要求说明。"
     externalFacts := ["三项变化、县级政府民政部门是否及时作出所列决定之一、是否决定停发、是否书面说明停发理由。"] },
   fun population income property timelyDecision stopped writtenReasons =>
     (!(population || income || property) || timelyDecision) &&
       (!stopped || writtenReasons)⟩


theorem report_iff (p i a n : Bool) :
    report.expected p i a n = true ↔
      ((p = true ∨ i = true ∨ a = true) → n = true) := by
  simp [report]
  grind

theorem periodic_iff (c l : Bool) :
    periodic.expected c l = true ↔ c = true ∧ l = true := by
  simp [periodic]

theorem adjustment_iff (p i a d s w : Bool) :
    adjustment.expected p i a d s w = true ↔
      ((p = true ∨ i = true ∨ a = true) → d = true) ∧ (s = true → w = true) := by
  simp [adjustment]
  grind

theorem changed_file (p i a n c l d s w : Bool)
    (h : p = true ∨ i = true ∨ a = true) :
    (report.expected p i a n = true ∧ periodic.expected c l = true ∧
      adjustment.expected p i a d s w = true) ↔
    n = true ∧ c = true ∧ l = true ∧ d = true ∧ (s = true → w = true) := by
  simp [report_iff, periodic_iff, adjustment_iff, h, and_assoc]

example : filing.expected true true false true true = true ∧
    filing.expected false true false true true = false ∧
    filing.expected true true false false true = false := by decide

example : qualification.expected 199999 2 100000 true = some true ∧
    qualification.expected 200000 2 100000 true = some false ∧
    qualification.expected 199999 2 100000 false = some false ∧
    qualification.expected 0 0 0 true = none := by decide

example : referral.expected true true true false true = false ∧
    decision.expected true true true true false = true ∧
    decision.expected true true true false true = false ∧
    decision.expected false true false true false = false ∧
    decision.expected false true false false true = true := by decide

example : report.expected false true false true = true ∧
    adjustment.expected false true false false false false = false ∧
    adjustment.expected false true false true false false = true ∧
    adjustment.expected false true false true true false = false ∧
    adjustment.expected false true false true true true = true ∧
    periodic.expected true false = false := by decide

end CnLaw.Semantics.Social.SocialAssistance.MinimumLiving
