import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国医疗保障法》医疗保障服务专题（第29至36条）
2026-08-28 第十四届全国人民代表大会常务委员会第二十四次会议通过（中华人民共和国主席令第八十号），2027-01-01 施行。

主建第32、33、35条；第29、30、31、34、36条为辅助引文与外部谓词。
第31条协议内容的“合理确定”与第34条“合理、必要”的诊疗服务依赖协商与专业判断，登记为外部谓词。
-/

namespace CnLaw.Semantics.Social.MedicalInsurance.Service
open CnLaw CnLaw.Organization

@[legal_auxiliary "强 Kleene 否定的真值等价"]
private theorem not_established (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "强 Kleene 合取的真值等价"]
private theorem and_established (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

/-! ## 第29条、第30条、第36条：辅助引文 -/

@[legal_source] def art29 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 29, "0"⟩
  quotation := "国家建立健全医疗保障公共服务体系，规范统一医疗保障公共服务事项清单，提高服务标准化、规范化、便利化水平，实现医疗保障公共服务城乡全覆盖。"

@[legal_source] def art30 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 30, "0"⟩
  quotation := "医疗保障经办机构开展参保登记、关系转移、个人权益记录、待遇核定和支付、查询和咨询服务、医疗保障服务协议管理、核定国家规定情形的应缴费额等工作。\n医疗保障经办机构应当建立并执行业务、财务、安全和风险管理等内部控制制度。"

@[legal_source] def art36 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 36, "0"⟩
  quotation := "医疗保障行政部门通过医疗保障信息平台实现数据有效有序共享、运用。\n医疗保障行政部门应当加强医疗保障信息平台数据处理全过程管理，规范数据管理和应用权限，保障数据安全和网络安全。"

/-! ## 第31条：服务协议与协商谈判——外部谓词 -/

@[legal_source] def art31 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 31, "0"⟩
  quotation := "医疗保障经办机构应当建立健全集体协商谈判机制，与符合条件的医疗机构、药品经营单位签订医疗保障服务协议，规范医药服务行为，合理确定定点医药机构的医疗保障基金预算金额和拨付时限，明确双方违反服务协议的行为及其责任。医疗保障行政部门应当加强对服务协议订立、履行等情况的监督。"

@[legal_model] def agreementTerms31 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art31
     methods := [.literal]
     conclusion := "经办机构应建立健全集体协商谈判机制，与符合条件的医疗机构、药品经营单位签订医疗保障服务协议，合理确定基金预算金额和拨付时限，并明确双方违约行为及责任。"
     scopeNote := "协议是否“合理确定”预算金额与拨付时限、违约情形与责任的具体内容依赖协商与专业判断，本模型只登记外部谓词。"
     externalFacts := ["协议相对方是否符合条件", "集体协商谈判及协议内容", "预算金额与拨付时限是否合理", "违约行为及责任约定"] },
   fun accepted => accepted⟩

/-! ## 第32条：直接结算与异地就医 -/

@[legal_source] def art32 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 32, "0"⟩
  quotation := "医疗保障行政部门、医疗保障经办机构建立健全基本医疗保险、职工大额医疗费用补助、居民大病保险、医疗救助等相衔接的医药费用直接结算机制，推行联网结算，提升结算效率。\n参保人员在定点医药机构发生的医药费用中应当由医疗保障基金支付的部分，医疗保障经办机构审核后应当按照协议约定及时足额直接结算并拨付；因特殊情况不能直接结算并拨付的，参保人员可以向医疗保障经办机构申请报销。\n医疗保障行政部门、医疗保障经办机构应当完善异地就医医药费用直接结算制度，优化异地就医直接结算服务。异地就医的参保人员在定点医药机构发生的医药费用中应当由医疗保障基金支付的部分，医疗保障经办机构应当按照规定审核后及时足额直接结算并拨付。"

@[legal_source] def art32p3 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 32, "3"⟩
  quotation := "医疗保障行政部门、医疗保障经办机构应当完善异地就医医药费用直接结算制度，优化异地就医直接结算服务。异地就医的参保人员在定点医药机构发生的医药费用中应当由医疗保障基金支付的部分，医疗保障经办机构应当按照规定审核后及时足额直接结算并拨付。"

@[legal_model] def directSettlement32 : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art32
     methods := [.literal]
     conclusion := "参保人员在定点医药机构发生的应由基金支付的费用，经经办机构审核后，除因特殊情况不能直接结算并拨付外，应当按协议约定及时足额直接结算并拨付。"
     scopeNote := "只判定直接结算义务是否成立；“按照协议约定”“及时足额”的具体履行另核，特殊情况须经核定。"
     externalFacts := ["应由基金支付的医药费用", "经办机构审核", "因特殊情况不能直接结算并拨付"] },
   fun payable reviewed specialBlocked => payable.and (reviewed.and specialBlocked.not)⟩

@[legal_model] def reimbursement32 : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art32
     methods := [.literal]
     conclusion := "因特殊情况不能直接结算并拨付的，参保人员可以向医疗保障经办机构申请报销。"
     scopeNote := "报销申请权以应由基金支付的费用存在且存在不能直接结算的特殊情况为前提；报销审核与标准另核。"
     externalFacts := ["应由基金支付的医药费用", "因特殊情况不能直接结算并拨付"] },
   fun payable specialBlocked => payable.and specialBlocked⟩

@[legal_model] def outOfTownSettlement32 : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art32p3
     methods := [.literal]
     conclusion := "异地就医参保人员在定点医药机构发生的应由基金支付的费用，经办机构按照规定审核后应当及时足额直接结算并拨付。"
     scopeNote := "“按照规定审核”为标准与程序要求，具体规则另核；只判定异地直接结算义务成立。"
     externalFacts := ["异地就医身份", "应由基金支付的医药费用", "按规定审核"] },
   fun outOfTownPayable reviewed => outOfTownPayable.and reviewed⟩

theorem directSettlement32_iff (p r s : FactStatus) :
    directSettlement32.expected p r s = .established ↔
      p = .established ∧ r = .established ∧ s = .negated := by
  simp [directSettlement32, FactStatus.and_eq_established_iff, not_established]

theorem reimbursement32_iff (p s : FactStatus) :
    reimbursement32.expected p s = .established ↔
      p = .established ∧ s = .established := by
  simp [reimbursement32, FactStatus.and_eq_established_iff]

/-- 应付基金费用经审核成立时，不能直接结算与可申请报销两条路径随特殊情况互斥切换；未定事实保留未定。 -/
theorem settlement_routes32 (p r : FactStatus) (hp : p = .established) (hr : r = .established) :
    (directSettlement32.expected p r .negated = .established ∧
      reimbursement32.expected p .negated = .negated) ∧
    (directSettlement32.expected p r .established = .negated ∧
      reimbursement32.expected p .established = .established) ∧
    (directSettlement32.expected p r .undetermined = .undetermined ∧
      reimbursement32.expected p .undetermined = .undetermined) := by
  rw [hp, hr]
  decide

theorem outOfTownSettlement32_iff (p r : FactStatus) :
    outOfTownSettlement32.expected p r = .established ↔
      p = .established ∧ r = .established := by
  simp [outOfTownSettlement32, FactStatus.and_eq_established_iff]

/-! ## 第33条：协议违约处理与救济 -/

@[legal_source] def art33 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 33, "0"⟩
  quotation := "医疗保障经办机构应当加强对定点医药机构医疗保障基金使用相关制度、政策的培训和指导。\n定点医药机构违反医疗保障服务协议的，医疗保障经办机构按照服务协议约定给予相应处理，定点医药机构及其相关责任人员有权进行陈述、申辩。\n医疗保障经办机构违反医疗保障服务协议的，定点医药机构有权要求其纠正或者提请医疗保障行政部门协调处理、督促整改。"

@[legal_model, legal_non_action] inductive BreachActor33 where
  | designatedAgency
  | handlingAgency
  deriving DecidableEq, Repr

@[legal_model] def breachActors33 : LegalModel (List BreachActor33) :=
  ⟨{ source := art33
     methods := [.literal]
     conclusion := "第33条区分定点医药机构违约与医疗保障经办机构违约两种情形。"
     scopeNote := "两类主体分别对应不同的处理与救济路径。" },
   [.designatedAgency, .handlingAgency]⟩

@[legal_model] def breachActorMapping33 : LegalModel.EnumerationMapping breachActors33 where
  entries := [("定点医药机构", [.designatedAgency]), ("医疗保障经办机构", [.handlingAgency])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model, legal_non_action] inductive Remedy33 where
  | contractHandling
  | statement
  | defense
  | requestCorrection
  | coordinationRequest
  deriving DecidableEq, Repr

@[legal_model] def remedies33 : LegalModel (List Remedy33) :=
  ⟨{ source := art33
     methods := [.literal]
     conclusion := "定点医药机构违约的，按协议约定处理并享有陈述、申辩权；经办机构违约的，定点医药机构可要求纠正或提请行政部门协调处理、督促整改。"
     scopeNote := "“按照服务协议约定”的具体处理由协议确定；本条只登记程序救济路径。" },
   [.contractHandling, .statement, .defense, .requestCorrection, .coordinationRequest]⟩

@[legal_model] def remedyMapping33 : LegalModel.EnumerationMapping remedies33 where
  entries := [("按照服务协议约定给予相应处理", [.contractHandling]),
    ("陈述", [.statement]), ("申辩", [.defense]),
    ("要求其纠正", [.requestCorrection]),
    ("提请医疗保障行政部门协调处理", [.coordinationRequest])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def breachRemedies33 : LegalModel (BreachActor33 → List Remedy33) :=
  ⟨{ source := art33
     methods := [.literal]
     supporting := [⟨art31, .relatedProvision, "第31条要求服务协议明确双方违反服务协议的行为及其责任。"⟩]
     conclusion := "违约方为定点医药机构的，路径为按协议处理并保障其与相关责任人员的陈述、申辩；违约方为经办机构的，定点医药机构可要求纠正或提请行政部门协调处理、督促整改。"
     scopeNote := "两类路径不互相替代；本条不判断违约事实本身及协议约定的具体责任。" },
   fun
     | .designatedAgency => [.contractHandling, .statement, .defense]
     | .handlingAgency => [.requestCorrection, .coordinationRequest]⟩

theorem breachRemedies33_designated :
    breachRemedies33.expected .designatedAgency =
      [.contractHandling, .statement, .defense] := rfl

theorem breachRemedies33_handling :
    breachRemedies33.expected .handlingAgency =
      [.requestCorrection, .coordinationRequest] := rfl

theorem breachRemedies33_membership (a : BreachActor33) (r : Remedy33) :
    r ∈ breachRemedies33.expected a ↔
      (a = .designatedAgency ∧
        (r = .contractHandling ∨ r = .statement ∨ r = .defense)) ∨
      (a = .handlingAgency ∧ (r = .requestCorrection ∨ r = .coordinationRequest)) := by
  cases a <;> cases r <;> decide

/-! ## 第34条：定点医药机构服务义务——“合理、必要”外部谓词 -/

@[legal_source] def art34 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 34, "0"⟩
  quotation := "定点医药机构应当按照医疗保障基金使用管理等要求，严格执行实名就医、购药管理规定，按照诊疗规范提供合理、必要的医药服务，遵守药品、医疗器械信息化追溯制度。\n定点医药机构可以按照国家有关规定和医疗保障服务协议开展远程诊疗、在线复诊等互联网医疗服务。"

@[legal_model, legal_non_action] inductive ServiceObligation34 where
  | realName
  | reasonableNecessary
  | traceability
  deriving DecidableEq, Repr

@[legal_model] def obligations34 : LegalModel (List ServiceObligation34) :=
  ⟨{ source := art34
     methods := [.literal]
     conclusion := "定点医药机构应严格执行实名就医、购药管理规定，按诊疗规范提供合理、必要的医药服务，遵守药品、医疗器械信息化追溯制度。"
     scopeNote := "三项义务分列；是否“合理、必要”及是否符合诊疗规范依赖专业判断。" },
   [.realName, .reasonableNecessary, .traceability]⟩

@[legal_model] def obligationMapping34 : LegalModel.EnumerationMapping obligations34 where
  entries := [("实名就医、购药管理规定", [.realName]),
    ("合理、必要的医药服务", [.reasonableNecessary]),
    ("药品、医疗器械信息化追溯制度", [.traceability])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def reasonableNecessary34 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art34
     methods := [.literal]
     conclusion := "定点医药机构应当按照诊疗规范提供合理、必要的医药服务。"
     scopeNote := "是否符合诊疗规范、服务是否“合理、必要”依赖诊疗专业标准与事实认定，本模型登记为外部谓词，不自行判断。"
     externalFacts := ["诊疗规范", "服务合理、必要的专业评价", "药品、医疗器械信息化追溯情况"] },
   fun accepted => accepted⟩

/-! ## 第35条：参保人员就医购药凭证与代购 -/

@[legal_source] def art35 : LawSource.SourceText where
  provision := ⟨.registered "medical_insurance_law", "2026-08-28", 35, "0"⟩
  quotation := "参保人员应当持本人社会保障卡或者医保电子凭证就医、购药。参保人员有权要求定点医药机构依法如实出具费用单据和诊疗相关资料。\n参保人员应当妥善保管本人社会保障卡、医保电子凭证，防止他人冒名使用。因特殊原因需要委托他人代为购药的，应当提供委托人和受托人的身份证明。"

@[legal_model, legal_non_action] inductive Credential35 where
  | socialSecurityCard
  | electronicCredential
  deriving DecidableEq, Repr

@[legal_model] def credentials35 : LegalModel (List Credential35) :=
  ⟨{ source := art35
     methods := [.literal]
     conclusion := "参保人员就医、购药应持本人社会保障卡或者医保电子凭证，两类凭证任一即可。"
     scopeNote := "仅列两类法定凭证。" },
   [.socialSecurityCard, .electronicCredential]⟩

@[legal_model] def credentialMapping35 : LegalModel.EnumerationMapping credentials35 where
  entries := [("社会保障卡", [.socialSecurityCard]), ("医保电子凭证", [.electronicCredential])]
  termsPresent := by decide
  distinctTerms := by decide
  distinctValues := by decide
  complete := by decide

@[legal_model] def acceptedCredential35 : LegalModel (Credential35 → Bool) :=
  ⟨{ source := art35
     methods := [.literal]
     conclusion := "社会保障卡与医保电子凭证均为法定就医、购药凭证。"
     scopeNote := "凭证形式合法不等于持有人身份真实，实名使用另核。" },
   fun _ => true⟩

theorem acceptedCredential35_iff (c : Credential35) :
    acceptedCredential35.expected c = true ↔
      c = .socialSecurityCard ∨ c = .electronicCredential := by
  cases c <;> simp [acceptedCredential35]

/-- 第35条第1款前半句：义务触发只取决于参保人员本人在定点医药机构就医、购药，
不以是否已持证为要件。 -/
@[legal_model] def selfCredential35Duty : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art35
     methods := [.literal]
     conclusion := "参保人员在定点医药机构就医、购药，应当持本人社会保障卡或者医保电子凭证；就医、购药行为成立即触发该义务。"
     scopeNote := "只判断持本人法定凭证义务的触发；是否已持证属于履行环节，不影响义务成立；冒名使用与保管义务另列。"
     assumptions := ["参保人员本人在定点医药机构就医、购药的事实由外部认定。"]
     externalFacts := ["参保人员在定点医药机构就医、购药的行为"] },
   fun atDesignated => atDesignated⟩

/-- 第35条第1款前半句的履行：义务触发后，持本人法定凭证为已履行，
未持证为未履行，持证与否待核则履行结果待核。 -/
@[legal_model] def selfCredential35Performance : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art35
     methods := [.literal]
     conclusion := "义务触发后，持本人社会保障卡或者医保电子凭证即已履行；未持本人法定凭证即未履行；持证与否待核则履行结果待核。"
     scopeNote := "只判断履行结果（义务触发且持有人凭证成立）；义务未触发时整体为否定，不单独评价履行。冒名使用与保管义务另列。"
     externalFacts := ["义务是否触发", "是否持本人社会保障卡或医保电子凭证"] },
   fun triggered ownsCredential => triggered.and ownsCredential⟩

theorem selfCredential35Duty_iff (a : FactStatus) :
    selfCredential35Duty.expected a = .established ↔ a = .established := by
  cases a <;> simp [selfCredential35Duty]

theorem selfCredential35Performance_iff (d c : FactStatus) :
    selfCredential35Performance.expected d c = .established ↔
      d = .established ∧ c = .established := by
  simp [selfCredential35Performance, FactStatus.and_eq_established_iff]

/-- 义务触发与履行分列：就医、购药行为固定成立时，无证不改变义务成立但履行不成立；
持证与否待核时义务成立、履行待核；已持证时履行成立。 -/
theorem selfCredential35_trigger_vs_performance :
    selfCredential35Duty.expected .established = .established ∧
    selfCredential35Performance.expected .established .negated = .negated ∧
    selfCredential35Performance.expected .established .undetermined = .undetermined ∧
    selfCredential35Performance.expected .established .established = .established := by
  decide

@[legal_model] def proxyPurchase35 :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art35
     methods := [.literal]
     conclusion := "因特殊原因委托他人代为购药的，应当提供委托人和受托人的身份证明。"
     scopeNote := "以委托代购和特殊原因为前提，并要求同时提供双方身份证明；缺一不满足。"
     externalFacts := ["委托他人代为购药", "特殊原因", "委托人身份证明", "受托人身份证明"] },
   fun proxy special bothIdentities => proxy.and (special.and bothIdentities)⟩

theorem proxyPurchase35_iff (p s i : FactStatus) :
    proxyPurchase35.expected p s i = .established ↔
      p = .established ∧ s = .established ∧ i = .established := by
  simp [proxyPurchase35, FactStatus.and_eq_established_iff]

@[legal_model] def truthfulReceipt35 : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := art35
     methods := [.literal]
     conclusion := "参保人员有权要求定点医药机构依法如实出具费用单据和诊疗相关资料。"
     scopeNote := "是否依法如实出具由外部事实认定；本模型只登记该权利的外部谓词。"
     externalFacts := ["参保人员提出要求", "定点医药机构依法如实出具费用单据和诊疗相关资料"] },
   fun accepted => accepted⟩

end CnLaw.Semantics.Social.MedicalInsurance.Service
