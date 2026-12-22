import CnLaw.Kernel.LegalModel.Attributes

/-!
# 家庭承包中转让土地承包经营权与首次流转土地经营权
《中华人民共和国农村土地承包法》2018 年第二次修正，2019-01-01 施行。
https://zcggs.moa.gov.cn/nccbdggygl/201909/t20190902_6327128.htm
第34、36、38、40、41、44条。逐地块核对，布尔值仅用于已查明事实。
-/
namespace CnLaw.Semantics.RuralLand.FirstTransfer
open CnLaw

/-- 比较两种交易方案。受让人身份只用于转让路径。 -/
@[legal_model] structure Evidence where
  consentByGrantor : Bool
  otherHouseholdOfCollective : Bool
  filedWithGrantor : Bool

@[legal_model] structure Checks where
  assignmentConditions : Bool
  operationFiling : Bool

@[legal_model] def formalities : LegalModel (Evidence → Checks) :=
  ⟨{ source := ⟨⟨.registered "cn_03_017", "2019-01-01", 34, "1"⟩,
        "经发包方同意，承包方可以将全部或者部分的土地承包经营权转让给本集体经济组织的其他农户，由该农户同发包方确立新的承包关系，原承包方与发包方在该土地上的承包关系即行终止。"⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.registered "cn_03_017", "2019-01-01", 36, "1"⟩,
         "承包方可以自主决定依法采取出租（转包）、入股或者其他方式向他人流转土地经营权，并向发包方备案。"⟩,
        .relatedProvision, "首次流转核对向发包方备案。"⟩]
     conclusion := "转让核对同意和受让农户身份，流转另核备案。"
     scopeNote := "比较明示要件，不由欠缺手续推出合同无效。"
     externalFacts := ["发包方同意、受让人身份与备案事实"] },
   fun e => ⟨e.consentByGrantor && e.otherHouseholdOfCollective, e.filedWithGrantor⟩⟩

theorem assignment_iff (e : Evidence) :
    (formalities.expected e).assignmentConditions = true ↔
      e.consentByGrantor = true ∧ e.otherHouseholdOfCollective = true := by
  simp [formalities]

theorem filing_iff (e : Evidence) :
    (formalities.expected e).operationFiling = true ↔ e.filedWithGrantor = true := Iff.rfl

/-- 输入已完成的交易。转让已确立新关系，流转已发生。 -/
@[legal_model] structure Completed where
  isAssignment : Bool
  parcelIncluded : Bool

@[legal_model] def originalRelationEnds : LegalModel (Completed → Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_03_017", "2019-01-01", 44, "1"⟩,
        "承包方流转土地经营权的，其与发包方的承包关系不变。"⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.registered "cn_03_017", "2019-01-01", 34, "1"⟩,
         "由该农户同发包方确立新的承包关系，原承包方与发包方在该土地上的承包关系即行终止。"⟩,
        .relatedProvision, "终止限于转让的地块。"⟩]
     conclusion := "只有转让范围内的地块因本次交易终止原承包关系。"
     scopeNote := "限上述两种已完成交易，不从同意或备案推定交易完成。"
     externalFacts := ["交易性质和地块范围"] },
   fun x => x.isAssignment && x.parcelIncluded⟩

theorem ends_iff (x : Completed) :
    originalRelationEnds.expected x = true ↔
      x.isAssignment = true ∧ x.parcelIncluded = true := by simp [originalRelationEnds]

/-- 同一时间轴上的日序号。起点和终点按界点计，终点等于满年界点即恰满该年。
承包届满可以早于流转起点，保留供超期检查。 -/
@[legal_model] structure Term where
  start : Nat
  finish : Nat
  contractEnd : Nat
  yearOne : Nat
  yearFive : Nat
  substituteCultivation : Bool

@[legal_model] structure Result where
  withinRemaining : Bool
  writingRequired : Bool
  registrationThreshold : Bool
  deriving DecidableEq

@[legal_model] def evaluate : LegalModel (Term → Option Result) :=
  ⟨{ source := ⟨⟨.registered "cn_03_017", "2019-01-01", 38, "1.3"⟩,
        "（三）流转期限不得超过承包期的剩余期限；"⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.registered "cn_03_017", "2019-01-01", 40, "1"⟩,
         "土地经营权流转，当事人双方应当签订书面流转合同。"⟩,
        .relatedProvision, "一般书面要求。"⟩,
       ⟨⟨⟨.registered "cn_03_017", "2019-01-01", 40, "3"⟩,
         "承包方将土地交由他人代耕不超过一年的，可以不签订书面合同。"⟩,
        .relatedProvision, "代耕例外包含一年整。"⟩,
       ⟨⟨⟨.registered "cn_03_017", "2019-01-01", 41, "1"⟩,
         "土地经营权流转期限为五年以上的，当事人可以向登记机构申请土地经营权登记。"⟩,
        .relatedProvision, "只核申请登记的期限条件。"⟩]
     conclusion := "分别核对剩余期限、书面要求和五年门槛，超期仍展示其余两项。"
     scopeNote := "代耕只在适用流转规则时比较。零长、倒置或周年界点失序返回空值，不判断效力或对抗。"
     externalFacts := ["同一起点依法核定的满一年和五年界点、两项届满界点及代耕事实"] },
   fun t =>
     if t.start < t.finish ∧ t.start < t.yearOne ∧ t.yearOne < t.yearFive then
       some ⟨decide (t.finish ≤ t.contractEnd),
             !(t.substituteCultivation && decide (t.finish ≤ t.yearOne)),
             decide (t.yearFive ≤ t.finish)⟩
     else none⟩

theorem invalid_iff (t : Term) :
    evaluate.expected t = none ↔
      t.finish ≤ t.start ∨ t.yearOne ≤ t.start ∨ t.yearFive ≤ t.yearOne := by
  simp [evaluate]
  omega

theorem result_iff (t : Term) (r : Result) :
    evaluate.expected t = some r ↔
      t.start < t.finish ∧ t.start < t.yearOne ∧ t.yearOne < t.yearFive ∧
      (r.withinRemaining = true ↔ t.finish ≤ t.contractEnd) ∧
      (r.writingRequired = false ↔ t.substituteCultivation = true ∧ t.finish ≤ t.yearOne) ∧
      (r.registrationThreshold = true ↔ t.yearFive ≤ t.finish) := by
  cases r with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> simp [evaluate] <;> grind

theorem five_requires_writing (t r) (h : evaluate.expected t = some r)
    (hf : r.registrationThreshold = true) : r.writingRequired = true := by
  rw [result_iff] at h
  grind

/-- 变动流转终点，能同时符合两项期限要求恰取决于承包期是否覆盖满五年界点。 -/
theorem feasible_iff (t : Term) :
    (∃ d r, evaluate.expected {t with finish := d} = some r ∧
      r.withinRemaining = true ∧ r.registrationThreshold = true) ↔
      t.start < t.yearOne ∧ t.yearOne < t.yearFive ∧ t.yearFive ≤ t.contractEnd := by
  constructor
  · rintro ⟨d, r, h, ha, hb⟩
    rw [result_iff] at h
    simp only at h
    grind
  · intro h
    refine ⟨t.yearFive, ⟨true, true, true⟩, ?_, rfl, rfl⟩
    rw [result_iff]
    simp
    grind

example : formalities.expected ⟨false, true, true⟩ = ⟨false, true⟩ := rfl
example : formalities.expected ⟨true, true, false⟩ = ⟨true, false⟩ := rfl
example : formalities.expected ⟨true, false, true⟩ = ⟨false, true⟩ := rfl
example : originalRelationEnds.expected ⟨true, false⟩ = false := rfl
example : originalRelationEnds.expected ⟨false, true⟩ = false := rfl
example : originalRelationEnds.expected ⟨true, true⟩ = true := rfl

-- 以 2021-01-01 为第 0 日，至 2026-01-01 跨一个闰日。
example : evaluate.expected ⟨0, 365, 365, 365, 1826, true⟩ = some ⟨true, false, false⟩ := rfl
example : evaluate.expected ⟨0, 365, 365, 365, 1826, false⟩ = some ⟨true, true, false⟩ := rfl
example : evaluate.expected ⟨0, 366, 365, 365, 1826, true⟩ = some ⟨false, true, false⟩ := rfl
example : evaluate.expected ⟨0, 1825, 1825, 365, 1826, false⟩ = some ⟨true, true, false⟩ := rfl
example : evaluate.expected ⟨0, 1826, 1825, 365, 1826, false⟩ = some ⟨false, true, true⟩ := rfl
example : evaluate.expected ⟨0, 1826, 1826, 365, 1826, false⟩ = some ⟨true, true, true⟩ := rfl
example : evaluate.expected ⟨0, 0, 0, 365, 1826, false⟩ = none := rfl

end CnLaw.Semantics.RuralLand.FirstTransfer
