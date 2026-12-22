import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国妇女权益保障法》家庭财产权与子女权益
2022-10-30 修订，2023-01-01 施行。第55、58、59、66、70、71条。
https://gzca.miit.gov.cn/zwgk/zcwj/zcfg/art/2022/art_47b4c78a8f52484587e1b198c52fa909.html

先查农村登记、补偿及继承，再查夫妻共同财产、监护与抚养。
每次针对同一对象和事件。各函数限注明主体，未核或证据冲突的事实记为未定。
否定只针对所问条件，不裁判权属、责任或子女归属。
-/

namespace CnLaw.Semantics.Social.WomenFamilyRights.PropertyAndChildren
open CnLaw CnLaw.Organization

/-- 第55条第2款要求同时核查的两处记录。 -/
@[legal_model, legal_non_action] inductive RecordPlace where
  | register | certificate
  deriving DecidableEq

@[legal_model] def places : LegalModel (List RecordPlace) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 55 "2"
        "在不动产登记簿和权属证书上"
     methods := [.literal]
     conclusion := "和连接的两种载体均须核查。"
     scopeNote := "限本款不动产登记。" },
   [.register, .certificate]⟩

@[legal_model] def placeTerms : LegalModel.EnumerationMapping places where
  entries := [("不动产登记簿", [.register]), ("权属证书", [.certificate])]

/-- 两项输出分别是列明义务触发、已触发且至少一处未列全。 -/
@[legal_model] def familyListing :
    LegalModel (FactStatus → (RecordPlace → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 55 "2"
        "申请农村土地承包经营权、宅基地使用权等不动产登记，应当在不动产登记簿和权属证书上将享有权利的妇女等家庭成员全部列明。"
     methods := [.literal]
     conclusion := "申请触发列明义务。任一载体漏列权利人即有缺漏。"
     scopeNote := "不封闭登记范围，不由记载反推权属。"
     externalFacts := ["是否申请本款登记、两处是否各自列全享有权利的家庭成员。"] },
   fun filed full =>
     (filed, filed.and ((full .register).and (full .certificate)).not)⟩

theorem rural_listing_gap (a : FactStatus) (f : RecordPlace → FactStatus) :
    let out := familyListing.expected a f
    out.1 = a ∧
    (out.2 = .established ↔ a = .established ∧
      (f .register = .negated ∨ f .certificate = .negated)) ∧
    (out.2 = .negated ↔ a = .negated ∨
      (f .register = .established ∧ f .certificate = .established)) := by
  simp only [familyListing]
  cases a <;> cases f .register <;> cases f .certificate <;> decide

/-- 对本款补偿协议中的一名妇女，分别查漏列本人、漏记其权益内容。 -/
@[legal_model] def agreementGaps :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 55 "2"
        "征收补偿安置或者征用补偿协议应当将享有相关权益的妇女列入，并记载权益内容。"
     methods := [.literal]
     conclusion := "列入本人和记载权益内容须分别查明。"
     scopeNote := "仅查协议文本，不以申请不动产登记为条件。"
     externalFacts := ["享有相关权益、列入本人、记载权益内容。"] },
   fun entitled named recorded => (entitled.and named.not, entitled.and recorded.not)⟩

theorem rural_compensation_gaps (e n r : FactStatus) :
    agreementGaps.expected e n r =
      (if e = .negated ∨ n = .established then .negated
       else if e = .established ∧ n = .negated then .established else .undetermined,
       if e = .negated ∨ r = .established then .negated
       else if e = .established ∧ r = .negated then .established else .undetermined) := by
  cases e <;> cases n <;> cases r <;> decide

/-- 第58条第2款。对丧偶妇女拟作的具体处分，区分受保护的处分与干涉。 -/
@[legal_model] def widowDisposition :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 58 "2"
        "丧偶妇女有权依法处分继承的财产，任何组织和个人不得干涉。"
     methods := [.literal]
     conclusion := "对本人继承财产的依法处分受保护。干涉事实单独核实。"
     scopeNote := "限丧偶妇女，不推定某项遗产已经取得。"
     externalFacts := ["本人继承该财产、具体处分依法进行、组织或个人干涉。"] },
   fun inherited lawful interference =>
     let protectedAct := inherited.and lawful
     (protectedAct, protectedAct.and interference)⟩

theorem widow_protected_act (i l h : FactStatus) :
    let out := widowDisposition.expected i l h
    (out.1 = .established ↔ i = .established ∧ l = .established) ∧
    (out.1 = .negated ↔ i = .negated ∨ l = .negated) ∧
    (out.2 = .established ↔ i = .established ∧ l = .established ∧ h = .established) ∧
    (out.2 = .negated ↔ i = .negated ∨ l = .negated ∨ h = .negated) := by
  cases i <;> cases l <;> cases h <;> decide

/-- 先判第一顺序资格，再查与子女代位继承并存的事实组合。 -/
@[legal_model] def daughterInLaw :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 59 "1"
        "丧偶儿媳对公婆尽了主要赡养义务的，作为第一顺序继承人，其继承权不受子女代位继承的影响。"
     methods := [.literal]
     conclusion := "主要赡养义务决定本条所给顺位，代位继承仅参与并存判断。"
     scopeNote := "身份不符或未核时两项未决。不计算份额，不认定代位资格。"
     externalFacts := ["丧偶儿媳身份、对公婆尽主要赡养义务、子女代位继承。"] },
   fun widow support representation =>
     if widow = .established then (support, support.and representation)
     else (.undetermined, .undetermined)⟩

theorem widow_rank_independent (s r : FactStatus) :
    daughterInLaw.expected .established s r =
      (s, if s = .negated ∨ r = .negated then .negated
          else if s = .established ∧ r = .established then .established else .undetermined) := by
  cases s <;> cases r <;> decide

theorem widow_relation_unconfirmed (w s r : FactStatus) (h : w ≠ .established) :
    daughterInLaw.expected w s r = (.undetermined, .undetermined) := by
  exact ite_eq_right h

/-- 即使两个继承事实并存，所涉财产是否已经继承仍须另查。 -/
theorem widow_rank_before_disposition (l h : FactStatus) :
    daughterInLaw.expected .established .established .established =
      (.established, .established) ∧
    (widowDisposition.expected .undetermined l h).1 ≠ .established := by
  cases l <;> cases h <;> decide

/-- 第66条第2款。在动产和不动产之间分类，否定不动产即已核为动产。
第三项是若为动产能否联名登记。不动产不查该项。 -/
@[legal_model] def certificateName :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 66 "2"
        "对夫妻共同所有的不动产以及可以联名登记的动产，女方有权要求在权属证书上记载其姓名"
     methods := [.literal]
     conclusion := "共同所有限定两类财产，可以联名登记只限定动产。"
     scopeNote := "限女方要求署名，不推定已登记，也不判断更正或异议登记。"
     externalFacts := ["夫妻共同所有、不动产属性、动产分支的联名登记可能性。"] },
   fun common realEstate registrable => common.and (realEstate.or registrable)⟩

theorem spousal_name_scope (c i r : FactStatus) :
    (certificateName.expected c i r = .established ↔
      c = .established ∧ (i = .established ∨ r = .established)) ∧
    (certificateName.expected c i r = .negated ↔
      c = .negated ∨ (i = .negated ∧ r = .negated)) := by
  cases c <;> cases i <;> cases r <;> decide

theorem spousal_name_asset_split (r : FactStatus) :
    certificateName.expected .established .established r = .established ∧
    certificateName.expected .established .negated r = r := by
  cases r <;> decide

/-- 第70条第2款所列父亲不能担任监护人的事由。末类须核实不能担任。 -/
@[legal_model, legal_non_action] inductive FatherGround where
  | death | incapacity | otherInability
  deriving DecidableEq

@[legal_model] def fatherGrounds : LegalModel (List FatherGround) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 70 "2"
        "父亲死亡、无监护能力或者有其他情形不能担任未成年子女的监护人的"
     methods := [.literal]
     conclusion := "死亡和无监护能力分别列明，其他情形须达到不能担任的程度。"
     scopeNote := "不穷举其他情形。" },
   [.death, .incapacity, .otherInability]⟩

@[legal_model] def fatherTerms : LegalModel.EnumerationMapping fatherGrounds where
  entries := [("死亡", [.death]), ("无监护能力", [.incapacity]),
    ("有其他情形不能担任未成年子女的监护人", [.otherInability])]

@[legal_model] def maternalProtection :
    LegalModel (FactStatus → (FatherGround → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 70 "2"
        "父亲死亡、无监护能力或者有其他情形不能担任未成年子女的监护人的，母亲的监护权任何组织和个人不得干涉。"
     methods := [.literal]
     conclusion := "对未成年子女，任一事由成立即触发本款不得干涉母亲监护权的规定。"
     scopeNote := "仅查本款特别保护，不能反推其他情形允许干涉。"
     externalFacts := ["子女未成年、父亲各项事由。"] },
   fun minor f => minor.and ((f .death).or ((f .incapacity).or (f .otherInability)))⟩

theorem maternal_guardian_bar (m : FactStatus) (f : FatherGround → FactStatus) :
    (maternalProtection.expected m f = .established ↔ m = .established ∧
      (f .death = .established ∨ f .incapacity = .established ∨
       f .otherInability = .established)) ∧
    (maternalProtection.expected m f = .negated ↔ m = .negated ∨
      (f .death = .negated ∧ f .incapacity = .negated ∧ f .otherInability = .negated)) := by
  simp only [maternalProtection]
  cases m <;> cases f .death <;> cases f .incapacity <;> cases f .otherInability <;> decide

/-- 第71条。限离婚时处理未成年子女抚养问题，核查女方请求的考虑顺序。 -/
@[legal_model] def custodyPriority :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 71 "1"
        "女方丧失生育能力的，在离婚处理子女抚养问题时，应当在最有利于未成年子女的条件下，优先考虑女方的抚养要求。"
     methods := [.literal]
     conclusion := "女方丧失生育能力并提出抚养要求，须在最有利于未成年子女的条件下优先考虑。"
     scopeNote := "仅限离婚处理未成年子女抚养问题，不判归属。"
     externalFacts := ["离婚处理未成年子女抚养问题、女方丧失生育能力、提出抚养要求、符合最有利于未成年子女的条件。"] },
   fun divorce loss request best => (divorce.and loss).and (request.and best)⟩

theorem maternal_priority_limits (d l r b : FactStatus) :
    (custodyPriority.expected d l r b = .established ↔
      d = .established ∧ l = .established ∧ r = .established ∧ b = .established) ∧
    (custodyPriority.expected d l r b = .negated ↔
      d = .negated ∨ l = .negated ∨ r = .negated ∨ b = .negated) := by
  cases d <;> cases l <;> cases r <;> cases b <;> decide

/-- 父亲无监护能力时，监护保护不能代替抚养判断中的子女利益审查。 -/
theorem maternal_guardianship_vs_priority (f : FatherGround → FactStatus)
    (h : f .incapacity = .established) (b : FactStatus) :
    maternalProtection.expected .established f = .established ∧
    custodyPriority.expected .established .established .established b = b := by
  exact ⟨(maternal_guardian_bar _ _).1.mpr ⟨rfl, Or.inr (Or.inl h)⟩, by cases b <;> rfl⟩

example : familyListing.expected .established
    (fun p => if p = .register then .established else .negated) =
    (.established, .established) := rfl

example : agreementGaps.expected .established .established .undetermined =
    (.negated, .undetermined) := rfl

-- 按法条顺序锁定所有主引及辅助依据的位置。
example :
    [places.reading, familyListing.reading, agreementGaps.reading, widowDisposition.reading,
     daughterInLaw.reading, certificateName.reading, fatherGrounds.reading,
     maternalProtection.reading, custodyPriority.reading].map (fun r =>
       (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [(55, "2", []), (55, "2", []), (55, "2", []), (58, "2", []), (59, "1", []),
     (66, "2", []), (70, "2", []), (70, "2", []), (71, "1", [])] := rfl

end CnLaw.Semantics.Social.WomenFamilyRights.PropertyAndChildren
