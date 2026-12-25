import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国医疗保障法》附则专题（第54至56条）
2026-08-28 第十四届全国人民代表大会常务委员会第二十四次会议通过（中华人民共和国主席令第八十号），2027-01-01 施行。

主建第55条长期护理保险授权结构；第54条为商业健康保险等转致条款，第56条为施行日期元信息，均为辅助引文。
第55条具体办法的实体内容为授权文件确定的外部参数；只证明授权事项范围与“参照基本医疗保险规定”的结构。
-/

namespace CnLaw.Semantics.Social.MedicalInsurance.Supplementary
open CnLaw CnLaw.Organization

@[legal_source] def art54 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 54, "0"⟩
  quotation := "商业健康保险、与医疗保障有关的慈善捐赠、医疗互助等依照有关法律、法规规定执行。"

@[legal_source] def art55 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 55, "0"⟩
  quotation := "国家建立健全长期护理保险制度。长期护理保险的筹资运行、待遇保障、基金使用、监督管理等的具体办法，由国务院医疗保障行政部门会同国务院有关部门参照本法有关基本医疗保险的规定制定。"

@[legal_source] def art56 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 56, "0"⟩
  quotation := "本法自2027年1月1日起施行。"

@[legal_model, legal_non_action] inductive LtcDomain55 where
  | financingOperation
  | treatment
  | fundUse
  | supervision
  deriving DecidableEq, Repr

@[legal_model] def ltcDomains55 : LegalModel (List LtcDomain55) :=
  ⟨{ source := art55
     methods := [.literal]
     conclusion := "长期护理保险的具体办法覆盖筹资运行、待遇保障、基金使用、监督管理等领域。"
     scopeNote := "“等”表明事项范围不限于明列四项，本模型只明列四项。" },
   [.financingOperation, .treatment, .fundUse, .supervision]⟩

@[legal_model] def ltcDomainMapping55 : LegalModel.EnumerationMapping ltcDomains55 where
  entries := [("筹资运行", [.financingOperation]), ("待遇保障", [.treatment]),
    ("基金使用", [.fundUse]), ("监督管理", [.supervision])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

/-- 授权结构：国务院医疗保障行政部门会同国务院有关部门、参照基本医疗保险规定制定具体办法。
具体办法的内容保留为外部参数，本模型只登记授权事项范围与授权制定路径。 -/
@[legal_model] def ltcMeasures55 :
    LegalModel (LtcDomain55 → FactStatus → FactStatus) :=
  ⟨{ source := art55
     methods := [.literal]
     conclusion := "国家建立健全长期护理保险制度；长期护理保险筹资运行、待遇保障、基金使用、监督管理等的具体办法，由国务院医疗保障行政部门会同国务院有关部门参照本法有关基本医疗保险的规定制定。"
     scopeNote := "具体办法的实体内容为授权文件确定的外部参数；“参照”基本医疗保险规定，不等同于照搬基本医疗保险的全部规则。"
     assumptions := ["具体办法由有权机关按法定程序制定，制定状态作为外部事实输入。"]
     externalFacts := ["国务院医疗保障行政部门会同国务院有关部门制定具体办法", "参照本法有关基本医疗保险的规定", "具体办法的内容"] },
   fun _ formulated => formulated⟩

theorem ltcMeasures55_iff (d : LtcDomain55) (f : FactStatus) :
    ltcMeasures55.expected d f = .established ↔ f = .established := by
  simp [ltcMeasures55]

end CnLaw.Semantics.Social.MedicalInsurance.Supplementary
