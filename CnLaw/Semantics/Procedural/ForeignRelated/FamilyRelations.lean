import CnLaw.Kernel.Basic
import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《涉外民事关系法律适用法》第三章 婚姻家庭（第 21 至 30 条）

版本：2010-10-28 通过，2011-04-01 施行（`corpus/foreign_related_civil_law.md`，法律标识
`cn_03_022`）。本模块覆盖第 21 至 30 条；第 31 至 35 条继承规则已由
`CnLaw.Semantics.Procedural.ForeignRelated.Succession` 覆盖，本模块不重复。

## 建模口径

- 第 21、23、26 条：按条文给回的阶梯顺序取连结点（共同经常居所地 → 共同国籍国 →
  缔结地或办理离婚手续机构所在地）；第 26 条另许可当事人协议选择在前。
- 第 22 条：结婚手续的三种准据法任一符合即为有效，以 Bool 析取承接「均为有效」。
- 第 24 条：夫妻财产关系先依协议选择，未选择时依次适用共同经常居所地、共同国籍国法。
- 第 25、29、30 条：「有利于保护弱者/被扶养人/被监护人权益」的选择由外部核定，
  本模块只表达候选法域的集合或外部择一的结果，不自行比较实体法内容。
- 第 27 条：诉讼离婚适用法院地法。
- 第 28 条：区分收养条件和手续、收养效力、收养关系解除三类，分别取对应的连结点；
  解除时的两个候选并列。
- 第 21 条末句「在一方当事人经常居所地或者国籍国缔结婚姻」是缔结地法作为候选的
  前提，由外部核定，本模块保留该前提。

零 `sorry`、`admit`、`native_decide`、自定义 `axiom`；公理仅
`{propext, Classical.choice, Quot.sound}`。
-/

namespace CnLaw.Semantics.Procedural.ForeignRelated.FamilyRelations

open CnLaw
open CnLaw.LawSource
open CnLaw.LegalModel

variable {Law : Type}

/-! ## 法源 -/

@[legal_source] def statuteText : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 21, "0"⟩
  quotation := "结婚条件，适用当事人共同经常居所地法律；没有共同经常居所地的，适用共同国籍国法律；没有共同国籍，在一方当事人经常居所地或者国籍国缔结婚姻的，适用婚姻缔结地法律。"

@[legal_source] def art22 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 22, "0"⟩
  quotation := "结婚手续，符合婚姻缔结地法律、一方当事人经常居所地法律或者国籍国法律的，均为有效。"

@[legal_source] def art23 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 23, "0"⟩
  quotation := "夫妻人身关系，适用共同经常居所地法律；没有共同经常居所地的，适用共同国籍国法律。"

@[legal_source] def art24 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 24, "0"⟩
  quotation := "夫妻财产关系，当事人可以协议选择适用一方当事人经常居所地法律、国籍国法律或者主要财产所在地法律。当事人没有选择的，适用共同经常居所地法律；没有共同经常居所地的，适用共同国籍国法律。"

@[legal_source] def art25 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 25, "0"⟩
  quotation := "父母子女人身、财产关系，适用共同经常居所地法律；没有共同经常居所地的，适用一方当事人经常居所地法律或者国籍国法律中有利于保护弱者权益的法律。"

@[legal_source] def art26 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 26, "0"⟩
  quotation := "协议离婚，当事人可以协议选择适用一方当事人经常居所地法律或者国籍国法律。当事人没有选择的，适用共同经常居所地法律；没有共同经常居所地的，适用共同国籍国法律；没有共同国籍的，适用办理离婚手续机构所在地法律。"

@[legal_source] def art27 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 27, "0"⟩
  quotation := "诉讼离婚，适用法院地法律。"

@[legal_source] def art28 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 28, "0"⟩
  quotation := "收养的条件和手续，适用收养人和被收养人经常居所地法律。收养的效力，适用收养时收养人经常居所地法律。收养关系的解除，适用收养时被收养人经常居所地法律或者法院地法律。"

@[legal_source] def art29 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 29, "0"⟩
  quotation := "扶养，适用一方当事人经常居所地法律、国籍国法律或者主要财产所在地法律中有利于保护被扶养人权益的法律。"

@[legal_source] def art30 : SourceText where
  provision := ⟨.registered "cn_03_022", "2010-10-28", 30, "0"⟩
  quotation := "监护，适用一方当事人经常居所地法律或者国籍国法律中有利于保护被监护人权益的法律。"

/-! ## 通用工具 -/

/-- 依序取第一个已核定的候选法域。 -/
@[legal_auxiliary "候选法域优先级工具，本身不作法律判断"]
def firstSome (a b : Option Law) : Option Law :=
  match a with
  | some l => some l
  | none => b

/-! ## 第 21 条：结婚条件 -/

/-- 第 21 条：共同经常居所地法 → 共同国籍国法 →（在一方连结点国缔结婚姻时）婚姻缔结地法。 -/
@[legal_model] def marriageConditionsLaw (commonResidence commonNationality
    celebrationPlace : Option Law) (celebrationAtPartyLink : Bool) : Option Law :=
  firstSome commonResidence (firstSome commonNationality
    (if celebrationAtPartyLink then celebrationPlace else none))

theorem marriageConditionsLaw_commonResidence (l : Law) (n p : Option Law) (b : Bool) :
    marriageConditionsLaw (some l) n p b = some l := rfl

theorem marriageConditionsLaw_commonNationality (l : Law) (p : Option Law) (b : Bool) :
    marriageConditionsLaw none (some l) p b = some l := rfl

theorem marriageConditionsLaw_celebration (p : Law) :
    marriageConditionsLaw none none (some p) true = some p := rfl

theorem marriageConditionsLaw_noLink (p : Option Law) :
    marriageConditionsLaw none none p false = none := rfl

theorem marriageConditionsLaw_none_iff (r n p : Option Law) (b : Bool) :
    marriageConditionsLaw r n p b = none ↔
      r = none ∧ n = none ∧ (b = false ∨ p = none) := by
  cases r <;> cases n <;> cases b <;> cases p <;> simp [marriageConditionsLaw, firstSome]

/-! ## 第 22 条：结婚手续 -/

/-- 第 22 条：婚姻缔结地法、一方经常居所地法、一方国籍国法任一符合结婚手续即为有效。 -/
@[legal_model] def marriageFormValid (celebrationValid residenceValid nationalityValid : Bool) : Bool :=
  celebrationValid || residenceValid || nationalityValid

theorem marriageFormValid_iff (a b c : Bool) :
    marriageFormValid a b c = true ↔ a = true ∨ b = true ∨ c = true := by
  cases a <;> cases b <;> cases c <;> decide

theorem marriageFormValid_celebration (b c : Bool) :
    marriageFormValid true b c = true := by simp [marriageFormValid]

theorem marriageFormValid_residence (a c : Bool) :
    marriageFormValid a true c = true := by simp [marriageFormValid]

theorem marriageFormValid_nationality (a b : Bool) :
    marriageFormValid a b true = true := by simp [marriageFormValid]

theorem marriageFormValid_none :
    marriageFormValid false false false = false := rfl

/-! ## 第 23 条：夫妻人身关系 -/

/-- 第 23 条：共同经常居所地法 → 共同国籍国法。 -/
@[legal_model] def maritalStatusLaw (commonResidence commonNationality : Option Law) : Option Law :=
  firstSome commonResidence commonNationality

theorem maritalStatusLaw_commonResidence (l : Law) (n : Option Law) :
    maritalStatusLaw (some l) n = some l := rfl

theorem maritalStatusLaw_commonNationality (l : Law) :
    maritalStatusLaw none (some l) = some l := rfl

theorem maritalStatusLaw_none_iff (r n : Option Law) :
    maritalStatusLaw r n = none ↔ r = none ∧ n = none := by
  cases r <;> cases n <;> simp [maritalStatusLaw, firstSome]

theorem maritalStatusLaw_some_iff (r n : Option Law) (l : Law) :
    maritalStatusLaw r n = some l ↔ r = some l ∨ (r = none ∧ n = some l) := by
  cases r <;> cases n <;> simp [maritalStatusLaw, firstSome]

/-! ## 第 24 条：夫妻财产关系 -/

/-- 第 24 条：协议选择（限一方经常居所地、国籍国或主要财产所在地法）→ 共同经常居所地法 →
共同国籍国法。协议选择的法定范围由外部核定。 -/
@[legal_model] def maritalPropertyLaw (chosen commonResidence commonNationality : Option Law) :
    Option Law :=
  firstSome chosen (firstSome commonResidence commonNationality)

theorem maritalPropertyLaw_chosen (l : Law) (r n : Option Law) :
    maritalPropertyLaw (some l) r n = some l := rfl

theorem maritalPropertyLaw_noChoiceResidence (l : Law) (n : Option Law) :
    maritalPropertyLaw none (some l) n = some l := rfl

theorem maritalPropertyLaw_noChoiceNationality (l : Law) :
    maritalPropertyLaw none none (some l) = some l := rfl

theorem maritalPropertyLaw_none_iff (c r n : Option Law) :
    maritalPropertyLaw c r n = none ↔ c = none ∧ r = none ∧ n = none := by
  cases c <;> cases r <;> cases n <;> simp [maritalPropertyLaw, firstSome]

theorem maritalPropertyLaw_some_iff (c r n : Option Law) (l : Law) :
    maritalPropertyLaw c r n = some l ↔
      c = some l ∨ (c = none ∧ r = some l) ∨ (c = none ∧ r = none ∧ n = some l) := by
  cases c <;> cases r <;> cases n <;> simp [maritalPropertyLaw, firstSome]

/-! ## 第 25 条：父母子女关系 -/

/-- 第 25 条：共同经常居所地法优先；无共同经常居所地时，在个案外部核定的候选
（一方经常居所地法或国籍国法中有利于保护弱者权益者）中择一。 -/
@[legal_model] def parentChildCandidates (commonResidence : Option Law)
    (partyCandidates : List Law) : List Law :=
  match commonResidence with
  | some l => [l]
  | none => partyCandidates

theorem parentChildCandidates_commonResidence (l : Law) (cs : List Law) :
    parentChildCandidates (some l) cs = [l] := rfl

theorem parentChildCandidates_none (cs : List Law) :
    parentChildCandidates none cs = cs := rfl

theorem parentChildCandidates_mem_commonResidence (l x : Law) (cs : List Law) :
    x ∈ parentChildCandidates (some l) cs ↔ x = l := by simp [parentChildCandidates]

theorem parentChildCandidates_mem_none (x : Law) (cs : List Law) :
    x ∈ parentChildCandidates none cs ↔ x ∈ cs := by simp [parentChildCandidates]

/-! ## 第 26 条：协议离婚 -/

/-- 第 26 条：协议选择 → 共同经常居所地法 → 共同国籍国法 → 办理离婚手续机构所在地法。 -/
@[legal_model] def consensualDivorceLaw (chosen commonResidence commonNationality
    office : Option Law) : Option Law :=
  firstSome chosen (firstSome commonResidence (firstSome commonNationality office))

theorem consensualDivorceLaw_chosen (l : Law) (r n o : Option Law) :
    consensualDivorceLaw (some l) r n o = some l := rfl

theorem consensualDivorceLaw_noChoiceResidence (l : Law) (n o : Option Law) :
    consensualDivorceLaw none (some l) n o = some l := rfl

theorem consensualDivorceLaw_noChoiceNationality (l : Law) (o : Option Law) :
    consensualDivorceLaw none none (some l) o = some l := rfl

theorem consensualDivorceLaw_noChoiceOffice (l : Law) :
    consensualDivorceLaw none none none (some l) = some l := rfl

theorem consensualDivorceLaw_none_iff (c r n o : Option Law) :
    consensualDivorceLaw c r n o = none ↔ c = none ∧ r = none ∧ n = none ∧ o = none := by
  cases c <;> cases r <;> cases n <;> cases o <;> simp [consensualDivorceLaw, firstSome]

theorem consensualDivorceLaw_some_iff (c r n o : Option Law) (l : Law) :
    consensualDivorceLaw c r n o = some l ↔
      c = some l ∨ (c = none ∧ r = some l) ∨
        (c = none ∧ r = none ∧ n = some l) ∨
          (c = none ∧ r = none ∧ n = none ∧ o = some l) := by
  cases c <;> cases r <;> cases n <;> cases o <;> simp [consensualDivorceLaw, firstSome]

/-! ## 第 27 条：诉讼离婚 -/

/-- 第 27 条：诉讼离婚适用法院地法律。 -/
@[legal_model] def litigationDivorceLaw (forum : Option Law) : Option Law :=
  forum

theorem litigationDivorceLaw_eq (f : Option Law) : litigationDivorceLaw f = f := rfl

theorem litigationDivorceLaw_some_iff (f : Option Law) (l : Law) :
    litigationDivorceLaw f = some l ↔ f = some l := Iff.rfl

theorem litigationDivorceLaw_none_iff (f : Option Law) :
    litigationDivorceLaw f = none ↔ f = none := Iff.rfl

/-! ## 第 28 条：收养 -/

/-- 第 28 条：收养的条件和手续，适用收养人和被收养人经常居所地法律（两地并列）。 -/
@[legal_model] def adoptionConditionsLaw (adopterHabitual adopteeHabitual : Law) : List Law :=
  [adopterHabitual, adopteeHabitual]

/-- 第 28 条：收养的效力适用收养时收养人经常居所地法律。 -/
@[legal_model] def adoptionEffectLaw (adopterHabitualAtAdoption : Option Law) : Option Law :=
  adopterHabitualAtAdoption

/-- 第 28 条：收养关系的解除适用收养时被收养人经常居所地法律或者法院地法律。 -/
@[legal_model] def adoptionDissolutionCandidates (adopteeHabitualAtAdoption forum : Law) : List Law :=
  [adopteeHabitualAtAdoption, forum]

theorem adoptionConditionsLaw_mem_iff (a b x : Law) :
    x ∈ adoptionConditionsLaw a b ↔ x = a ∨ x = b := by simp [adoptionConditionsLaw]

theorem adoptionConditionsLaw_length (a b : Law) :
    (adoptionConditionsLaw a b).length = 2 := rfl

theorem adoptionEffectLaw_eq (h : Option Law) : adoptionEffectLaw h = h := rfl

theorem adoptionEffectLaw_some_iff (h : Option Law) (l : Law) :
    adoptionEffectLaw h = some l ↔ h = some l := Iff.rfl

theorem adoptionEffectLaw_none_iff (h : Option Law) :
    adoptionEffectLaw h = none ↔ h = none := Iff.rfl

theorem adoptionDissolutionCandidates_mem_iff (a b x : Law) :
    x ∈ adoptionDissolutionCandidates a b ↔ x = a ∨ x = b := by
  simp [adoptionDissolutionCandidates]

theorem adoptionDissolutionCandidates_length (a b : Law) :
    (adoptionDissolutionCandidates a b).length = 2 := rfl

/-! ## 第 29 条：扶养 -/

/-- 第 29 条：扶养准据法的候选为一方经常居所地法、国籍国法、主要财产所在地法。 -/
@[legal_model] def maintenanceCandidates (residence nationality propertySitus : Law) : List Law :=
  [residence, nationality, propertySitus]

/-- 第 29 条：在候选中选择有利于保护被扶养人权益的法律，选择结果由外部核定。 -/
@[legal_model] def maintenanceLaw (favorable : Option Law) : Option Law :=
  favorable

theorem maintenanceCandidates_mem_iff (a b c x : Law) :
    x ∈ maintenanceCandidates a b c ↔ x = a ∨ x = b ∨ x = c := by
  simp [maintenanceCandidates]

theorem maintenanceCandidates_length (a b c : Law) :
    (maintenanceCandidates a b c).length = 3 := rfl

theorem maintenanceLaw_eq (f : Option Law) : maintenanceLaw f = f := rfl

theorem maintenanceLaw_some_iff (f : Option Law) (l : Law) :
    maintenanceLaw f = some l ↔ f = some l := Iff.rfl

theorem maintenanceLaw_none_iff (f : Option Law) :
    maintenanceLaw f = none ↔ f = none := Iff.rfl

/-! ## 第 30 条：监护 -/

/-- 第 30 条：监护准据法的候选为一方经常居所地法、国籍国法。 -/
@[legal_model] def guardianshipCandidates (residence nationality : Law) : List Law :=
  [residence, nationality]

/-- 第 30 条：在候选中选择有利于保护被监护人权益的法律，选择结果由外部核定。 -/
@[legal_model] def guardianshipLaw (favorable : Option Law) : Option Law :=
  favorable

theorem guardianshipCandidates_mem_iff (a b x : Law) :
    x ∈ guardianshipCandidates a b ↔ x = a ∨ x = b := by
  simp [guardianshipCandidates]

theorem guardianshipCandidates_length (a b : Law) :
    (guardianshipCandidates a b).length = 2 := rfl

theorem guardianshipLaw_eq (f : Option Law) : guardianshipLaw f = f := rfl

theorem guardianshipLaw_some_iff (f : Option Law) (l : Law) :
    guardianshipLaw f = some l ↔ f = some l := Iff.rfl

theorem guardianshipLaw_none_iff (f : Option Law) :
    guardianshipLaw f = none ↔ f = none := Iff.rfl

/-! ## 模块判断统一登记与完整模型 -/

/-- 本模块全部实质判断的统一登记。 -/
@[legal_model] def moduleJudgments {Law : Type} :=
  (@marriageConditionsLaw Law, @marriageFormValid, @maritalStatusLaw Law, @maritalPropertyLaw Law,
   @parentChildCandidates Law, @consensualDivorceLaw Law, @litigationDivorceLaw Law,
   @adoptionConditionsLaw Law, @adoptionEffectLaw Law, @adoptionDissolutionCandidates Law,
   @maintenanceCandidates Law, @maintenanceLaw Law, @guardianshipCandidates Law,
   @guardianshipLaw Law)

/-- 完整法律模型：模型值即 `moduleJudgments` 登记的判断元组，法源、解释方法与外部事实分层登记。 -/
@[legal_model] def statuteModel :=
  LegalModel.mk
    { source := statuteText, methods := [.literal, .systematic]
      conclusion := "婚姻家庭：结婚条件与夫妻人身关系按共同经常居所地、共同国籍国的阶梯取法，结婚手续三地任一符合即有效；夫妻财产关系与协议离婚先依协议选择，再适用阶梯；父母子女、扶养、监护在候选法域中取有利于弱者的法律；诉讼离婚适用法院地法；收养按条件手续、效力、解除分别取连结点。"
      scopeNote := "只建模第三章婚姻家庭连结点的选择结构；弱者权益比较、协议选择的法定范围及是否在一方连结点国缔结婚姻由外部核定，不把并列候选排序。"
      supporting :=
        [⟨art22, .relatedProvision, "第 22 条规定结婚手续的三种准据法任一符合即有效。"⟩,
         ⟨art23, .relatedProvision, "第 23 条规定夫妻人身关系的两级阶梯。"⟩,
         ⟨art24, .relatedProvision, "第 24 条规定夫妻财产关系的协议选择与合意连结点阶梯。"⟩,
         ⟨art25, .relatedProvision, "第 25 条规定父母子女关系的连结点与弱者权益候选。"⟩,
         ⟨art26, .relatedProvision, "第 26 条规定协议离婚的协议选择与四级阶梯。"⟩,
         ⟨art27, .relatedProvision, "第 27 条规定诉讼离婚适用法院地法。"⟩,
         ⟨art28, .relatedProvision, "第 28 条区分收养条件手续、效力、解除三类连结点。"⟩,
         ⟨art29, .relatedProvision, "第 29 条规定扶养的三个候选法域与弱者权益标准。"⟩,
         ⟨art30, .relatedProvision, "第 30 条规定监护的两个候选法域与弱者权益标准。"⟩]
      assumptions :=
        ["共同经常居所地、共同国籍国、婚姻缔结地、主要财产所在地、办理离婚手续机构所在地、法院地等均为外部核定的法域。",
         "第 25、29、30 条的有益比较由外部择一，本模块只列候选。",
         "第 24、26 条协议选择须落在法条列举的连结点法域内，该范围由外部核定。",
         "第 21 条缔结地法候选以在一方经常居所地或国籍国缔结婚姻为前提，该前提由外部核定。"]
      externalFacts :=
        ["当事人共同经常居所地", "当事人共同国籍国", "婚姻缔结地", "是否在一方经常居所地或国籍国缔结婚姻",
         "结婚手续在缔结地、经常居所地、国籍国法下是否符合", "夫妻财产关系的协议选择", "共同经常居所地",
         "共同国籍国", "一方经常居所地", "一方国籍国", "主要财产所在地", "有利于保护弱者权益的法域",
         "协议离婚的协议选择", "办理离婚手续机构所在地", "法院地", "收养人与被收养人经常居所地",
         "收养时收养人经常居所地", "收养时被收养人经常居所地", "有利于保护被扶养人权益的法域",
         "有利于保护被监护人权益的法域"] }
    (@moduleJudgments String)

end CnLaw.Semantics.Procedural.ForeignRelated.FamilyRelations
