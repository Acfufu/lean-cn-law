import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国医疗保障法》监督管理专题（第37至44条）
2026-08-28 第十四届全国人民代表大会常务委员会第二十四次会议通过（中华人民共和国主席令第八十号），2027-01-01 施行。

主建第42条举报投诉处理与移送程序、第43条保密义务；第37、38、39、40、41、44条为辅助引文。
第42条奖励标准与资金安排按国家规定，保留为外部事实；第43条只判断主体、信息类别与知悉事实。
-/

namespace CnLaw.Semantics.Social.MedicalInsurance.Supervision
open CnLaw CnLaw.Organization

@[legal_auxiliary "强 Kleene 合取的真值等价"]
private theorem and_established (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

/-! ## 辅助引文（第37至41、44条） -/

@[legal_source] def art37 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 37, "0"⟩
  quotation := "县级以上人民政府应当向本级人民代表大会常务委员会报告医疗保障基金的收支、管理、监督检查等情况，依法接受监督。"

@[legal_source] def art38 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 38, "0"⟩
  quotation := "医疗保障行政部门应当加强对医疗保障经办机构、用人单位、定点医药机构等单位和参保人员等个人遵守医疗保障法律、法规情况的监督检查。\n财政部门、审计机关按照各自职责对医疗保障基金的收支、管理情况实施监督。\n医疗保障经办机构应当定期向社会公布基本医疗保险参保情况以及医疗保障基金收入、支出、结余等情况，接受社会监督。"

@[legal_source] def art39 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 39, "0"⟩
  quotation := "医疗保障行政部门应当加强与卫生健康、药品监督管理等有关部门的信息共享、分工协作，建立沟通协调、联合检查、联合通报、案件移送等机制。"

@[legal_source] def art40 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 40, "0"⟩
  quotation := "医疗保障行政部门依法履行职责，实施监督检查，有权采取下列措施：\n（一）实施现场检查；\n（二）查阅、记录、复制与监督检查有关的资料，对可能被转移、隐匿、灭失的资料予以查封、扣押；\n（三）询问与检查事项有关的单位和个人，要求其对与检查事项有关的问题作出说明、提供证明材料；\n（四）对隐匿、转移、侵占、挪用医疗保障基金的行为予以制止并责令改正；\n（五）法律、行政法规规定的其他措施。\n医疗保障行政部门实施监督检查时，被检查单位和个人应当配合，不得拒绝、阻碍检查或者谎报、瞒报。"

@[legal_source] def art41 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 41, "0"⟩
  quotation := "医疗保障行政部门建立智能监督管理制度，对医疗保障基金使用情况实施动态智能监控。"

@[legal_source] def art44 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 44, "0"⟩
  quotation := "医疗保障行政部门应当建立定点医药机构及其工作人员、用人单位、参保人员等的信用管理制度。"

/-! ## 第42条：举报投诉处理、移送与奖励 -/

@[legal_source] def art42 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 42, "0"⟩
  quotation := "国家鼓励公民、法人和其他组织对医疗保障工作进行监督。\n任何单位和个人对违反医疗保障法律、法规的行为有权进行举报、投诉。医疗保障行政部门、税务机关、医疗保障经办机构等应当畅通举报、投诉渠道，对属于职责范围内的举报、投诉，应当依法处理；对不属于职责范围内的举报、投诉，应当书面通知举报人、投诉人并移交有权处理的部门、机构处理。有权处理的部门、机构应当及时处理，不得推诿。\n医疗保障行政部门、税务机关、医疗保障经办机构等应当对举报人的信息予以保密，对查证属实的举报，按照国家规定给予举报人奖励。举报奖励所需资金按照国家规定安排。"

@[legal_model, legal_non_action] inductive MatterScope42 where
  | withinDuty
  | outsideDuty
  deriving DecidableEq, Repr

@[legal_model] def matterScopes42 : LegalModel (List MatterScope42) :=
  ⟨{ source := art42
     methods := [.literal]
     conclusion := "举报、投诉按是否属于受理机关职责范围分为两类，分别适用处理或书面通知并移送。"
     scopeNote := "职责范围以受理部门的法定职权为准。" },
   [.withinDuty, .outsideDuty]⟩

@[legal_model] def matterScopeMapping42 : LegalModel.EnumerationMapping matterScopes42 where
  entries := [("属于职责范围内的举报、投诉", [.withinDuty]),
    ("不属于职责范围内的举报、投诉", [.outsideDuty])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_non_action] inductive Handling42 where
  | handle
  | writtenNotice
  | transfer
  | timelyHandle
  deriving DecidableEq, Repr

@[legal_model] def handlings42 : LegalModel (List Handling42) :=
  ⟨{ source := art42
     methods := [.literal]
     conclusion := "职责范围内的举报、投诉依法处理；职责范围外的，书面通知举报人、投诉人并移交有权处理的部门、机构；有权处理的部门、机构应及时处理，不得推诿。"
     scopeNote := "依法处理的具体程序由相关法律规定；本模型只登记处理路径。" },
   [.handle, .writtenNotice, .transfer, .timelyHandle]⟩

@[legal_model] def handlingMapping42 : LegalModel.EnumerationMapping handlings42 where
  entries := [("依法处理", [.handle]), ("书面通知", [.writtenNotice]),
    ("移交有权处理的部门、机构处理", [.transfer]), ("及时处理", [.timelyHandle])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def handlingRoute42 : LegalModel (MatterScope42 → List Handling42) :=
  ⟨{ source := art42
     methods := [.literal]
     conclusion := "职责范围内的走依法处理；职责范围外的走书面通知、移交有权处理的部门、机构，并由有权部门及时处理，不得推诿。"
     scopeNote := "两类路径互斥；受理主体包括医疗保障行政部门、税务机关、医疗保障经办机构等。" },
   fun
     | .withinDuty => [.handle]
     | .outsideDuty => [.writtenNotice, .transfer, .timelyHandle]⟩

theorem handlingRoute42_iff (m : MatterScope42) (h : Handling42) :
    h ∈ handlingRoute42.expected m ↔
      (m = .withinDuty ∧ h = .handle) ∨
      (m = .outsideDuty ∧
        (h = .writtenNotice ∨ h = .transfer ∨ h = .timelyHandle)) := by
  cases m <;> cases h <;> decide

@[legal_model] def transferProcedure42 : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art42
     methods := [.literal]
     conclusion := "举报、投诉不属于职责范围内的，应当书面通知举报人、投诉人并移交有权处理的部门、机构处理。"
     scopeNote := "以不属于职责范围为触发；书面通知与移交均为应当履行的程序；有权部门应及时处理且不得推诿。"
     externalFacts := ["是否属于职责范围", "书面通知与移交的事实"] },
   fun outside writtenNotice => outside.and writtenNotice⟩

theorem transferProcedure42_iff (o w : FactStatus) :
    transferProcedure42.expected o w = .established ↔
      o = .established ∧ w = .established := by
  simp [transferProcedure42, and_established]

@[legal_model] def reward42 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art42
     methods := [.literal]
     conclusion := "受理机关应当对举报人信息予以保密；对查证属实的举报，按照国家规定给予举报人奖励，奖励资金按国家规定安排。"
     scopeNote := "奖励标准、奖励资金安排按国家规定，保留为外部规范；本模型只登记“查证属实”为奖励前提。"
     externalFacts := ["举报信息保密", "举报查证属实", "国家规定的奖励标准与资金安排"] },
   fun verified => verified⟩

theorem reward42_iff (v : FactStatus) :
    reward42.expected v = .established ↔ v = .established := by
  simp [reward42]

/-! ## 第43条：保密义务 -/

@[legal_source] def art43 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 43, "0"⟩
  quotation := "医疗保障行政部门、税务机关、医疗保障经办机构、定点医药机构等单位及其工作人员对从事医疗保障相关工作中知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息，依法负有保密义务。"

@[legal_model, legal_non_action] inductive ConfidentialUnit43 where
  | admin
  | tax
  | handlingAgency
  | designatedAgency
  deriving DecidableEq, Repr

@[legal_model] def confidentialUnits43 : LegalModel (List ConfidentialUnit43) :=
  ⟨{ source := art43
     methods := [.literal]
     conclusion := "负有保密义务的单位包括医疗保障行政部门、税务机关、医疗保障经办机构、定点医药机构等。"
     scopeNote := "“等”表明单位范围不限于所列举四类，本模型只明列四类。" },
   [.admin, .tax, .handlingAgency, .designatedAgency]⟩

@[legal_model] def confidentialUnitMapping43 : LegalModel.EnumerationMapping confidentialUnits43 where
  entries := [("医疗保障行政部门", [.admin]), ("税务机关", [.tax]),
    ("医疗保障经办机构", [.handlingAgency]), ("定点医药机构", [.designatedAgency])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_non_action] inductive SecretKind43 where
  | stateSecret
  | workSecret
  | commercialSecret
  | personalPrivacy
  | personalInfo
  deriving DecidableEq, Repr

@[legal_model] def secretKinds43 : LegalModel (List SecretKind43) :=
  ⟨{ source := art43
     methods := [.literal]
     conclusion := "保密义务的对象是国家秘密、工作秘密、商业秘密、个人隐私和个人信息。"
     scopeNote := "五类对象分列，任一在医疗保障相关工作中知悉的信息落入其一即受保护。" },
   [.stateSecret, .workSecret, .commercialSecret, .personalPrivacy, .personalInfo]⟩

@[legal_model] def secretKindMapping43 : LegalModel.EnumerationMapping secretKinds43 where
  entries := [("国家秘密", [.stateSecret]), ("工作秘密", [.workSecret]),
    ("商业秘密", [.commercialSecret]), ("个人隐私", [.personalPrivacy]),
    ("个人信息", [.personalInfo])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def secrecyDuty43 :
    LegalModel (ConfidentialUnit43 → SecretKind43 → FactStatus → FactStatus) :=
  ⟨{ source := art43
     methods := [.literal]
     conclusion := "医疗保障行政部门、税务机关、医疗保障经办机构、定点医药机构等单位及其工作人员，对从事医疗保障相关工作中知悉的五类信息依法负有保密义务。"
     scopeNote := "只判断保密义务的成立，不判断是否违反或责任；单位与信息类别均须落入法定范围，知悉须发生于医疗保障相关工作。"
     externalFacts := ["主体属于法定单位或其工作人员", "信息属于五类之一", "在医疗保障相关工作中知悉"] },
   fun _ _ known => known⟩

theorem secrecyDuty43_iff (u : ConfidentialUnit43) (k : SecretKind43) (known : FactStatus) :
    secrecyDuty43.expected u k known = .established ↔ known = .established := by
  simp [secrecyDuty43]

end CnLaw.Semantics.Social.MedicalInsurance.Supervision
