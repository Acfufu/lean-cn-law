import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 撤诉、保证期间内行权与责任消灭后的签收

民法典有关担保制度的解释第31、33、34条，法释〔2020〕28号，
2020年12月25日通过，2021年1月1日起施行。原文见 corpus/civil_code_security_interp.md。
同一保证人、同一债务，诉讼或仲裁的撤回、送达须对应同一次程序。
不另算期限，起止日与个案时效另核。各条输出均指本条给出的特定事由。
-/

namespace CnLaw.Semantics.Contracts.GuaranteeWithdrawal

open CnLaw CnLaw.Organization

/-- 一般保证。保证期间届满后，才能确认债权人在届满前未再行起诉或申请仲裁。 -/
@[legal_model] def general : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_security_interp", "2020-12-25", .ordinary 31, "1"⟩
                 quotation := "一般保证的债权人在保证期间内对债务人提起诉讼或者申请仲裁后，又撤回起诉或者仲裁申请，债权人在保证期间届满前未再行提起诉讼或者申请仲裁，保证人主张不再承担保证责任的，人民法院应予支持。" }
     methods := [.literal]
     conclusion := "一般保证债权人期间内对债务人起诉或申请仲裁后撤回，届满前未再行起诉或仲裁，保证人主张不再担责的，法院应予支持。"
     scopeNote := "限一般保证。保证期间尚未届满且未发现再行程序时，债权人是否会在届满前再行起诉或申请仲裁仍待核。此时本项支持事由为否定，不能据此支持保证人免责，也不判断保证责任最终是否存续。"
     externalFacts := ["期间内对债务人起诉或仲裁、该程序撤回、保证期间届满、届满前再行起诉或仲裁、保证人主张。"] },
   fun filed withdrawn expired refiled claim => (filed.and (withdrawn.and (expired.and (refiled.not.and claim))))⟩

theorem general_iff (filed withdrawn expired refiled claim : FactStatus) :
    (general.expected filed withdrawn expired refiled claim = .established ↔
      (filed = .established ∧ (withdrawn = .established ∧ expired = .established ∧
        (refiled = .negated ∧ claim = .established)))) ∧
    (general.expected filed withdrawn expired refiled claim = .negated ↔
      (filed = .negated ∨ (withdrawn = .negated ∨ expired = .negated ∨
        (refiled = .established ∨ claim = .negated)))) := by
  simp only [general, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    iff_self, and_self]

/-- 连带责任保证。须向保证人送达该次起诉状或仲裁申请书副本。 -/
@[legal_model] def joint : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_security_interp", "2020-12-25", .ordinary 31, "2"⟩
                 quotation := "连带责任保证的债权人在保证期间内对保证人提起诉讼或者申请仲裁后，又撤回起诉或者仲裁申请，起诉状副本或者仲裁申请书副本已经送达保证人的，人民法院应当认定债权人已经在保证期间内向保证人行使了权利。" }
     methods := [.literal]
     conclusion := "连带责任保证期间内对保证人起诉或申请仲裁后撤回，副本已送达保证人，法院应认定已在期间内向其行权。"
     scopeNote := "仅为认定行权的一条路径。不要求债权人再行起诉，未送达也不排除其他行权方式。"
     externalFacts := ["期间内对保证人起诉或仲裁、该程序撤回、相应副本送达保证人。"] },
   fun filed withdrawn served => (filed.and (withdrawn.and served))⟩

theorem joint_iff (filed withdrawn served : FactStatus) :
    (joint.expected filed withdrawn served = .established ↔
      (filed = .established ∧ (withdrawn = .established ∧ served = .established))) ∧
    (joint.expected filed withdrawn served = .negated ↔
      (filed = .negated ∨ (withdrawn = .negated ∨ served = .negated))) := by
  cases filed <;> cases withdrawn <;> cases served <;> decide

theorem withdrawal_boundaries (refiled served : FactStatus) :
    general.expected .established .established .established refiled .established = refiled.not ∧
    joint.expected .established .established served = served := by
  cases refiled <;> cases served <;> decide

theorem still_open (refiled : FactStatus) :
    general.expected .established .established .negated refiled .established = .negated := by
  cases refiled <;> decide

/-- 保证合同无效时另核赔偿责任。 -/
@[legal_model] def invalidContract : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_security_interp", "2020-12-25", .ordinary 33, "1"⟩
                 quotation := "保证合同无效，债权人未在约定或者法定的保证期间内依法行使权利，保证人主张不承担赔偿责任的，人民法院应予支持。" }
     methods := [.literal]
     conclusion := "保证合同无效，债权人未在约定或法定保证期间内依法行权，保证人主张不承担赔偿责任的，应支持。"
     scopeNote := "只核对无效保证的赔偿责任抗辩。未提出抗辩不等于负有赔偿责任。"
     externalFacts := ["合同无效、期间内依法行权的完整评价、保证人提出不赔偿主张。"] },
   fun invalid exercised defence => (invalid.and (exercised.not.and defence))⟩

theorem invalid_iff (invalid exercised defence : FactStatus) :
    (invalidContract.expected invalid exercised defence = .established ↔
      (invalid = .established ∧ (exercised = .negated ∧ defence = .established))) ∧
    (invalidContract.expected invalid exercised defence = .negated ↔
      (invalid = .negated ∨ (exercised = .established ∨ defence = .negated))) := by
  cases invalid <;> cases exercised <;> cases defence <;> decide

/-- 届满与行权分别查明，不能用一次未送达或一次撤回代替完整的行权评价。 -/
@[legal_model] def extinction : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_security_interp", "2020-12-25", .ordinary 34, "2"⟩
                 quotation := "债权人在保证期间内未依法行使权利的，保证责任消灭。保证责任消灭后，债权人书面通知保证人要求承担保证责任，保证人在通知书上签字、盖章或者按指印，债权人请求保证人继续承担保证责任的，人民法院不予支持，但是债权人有证据证明成立了新的保证合同的除外。" }
     methods := [.literal]
     conclusion := "保证期间届满且债权人未在期间内依法行权，保证责任消灭。"
     scopeNote := "限原有保证责任。尚未届满时不据本条认定消灭，其他消灭事由另核。"
     supporting := [
       { source := { provision := ⟨.registered "civil_code_security_interp", "2020-12-25", .ordinary 34, "1"⟩
                     quotation := "人民法院在审理保证合同纠纷案件时，应当将保证期间是否届满、债权人是否在保证期间内依法行使权利等事实作为案件基本事实予以查明。" }
         role := .relatedProvision
         scopeNote := "保证期间是否届满、期间内是否依法行权均属应查明的基本事实。" }]
     externalFacts := ["保证期间届满、期间内向本保证人依法行权的完整评价。"] },
   fun expired exercised => expired.and exercised.not⟩

theorem extinction_iff (e x : FactStatus) :
    (extinction.expected e x = .established ↔ e = .established ∧ x = .negated) ∧
    (extinction.expected e x = .negated ↔ e = .negated ∨ x = .established) := by
  cases e <;> cases x <;> decide

/-- 只接受同一份书面通知上的签字、盖章或指印。新保证合同的成立与证明另核。 -/
@[legal_model] structure Notice where
  demandAfterExtinction : FactStatus
  signature : FactStatus
  stamped : FactStatus
  fingerprint : FactStatus
  claimContinuation : FactStatus
  newGuaranteeProved : FactStatus

@[legal_model] def rejectContinuation : LegalModel (FactStatus → Notice → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "civil_code_security_interp", "2020-12-25", .ordinary 34, "2"⟩
                 quotation := "债权人在保证期间内未依法行使权利的，保证责任消灭。保证责任消灭后，债权人书面通知保证人要求承担保证责任，保证人在通知书上签字、盖章或者按指印，债权人请求保证人继续承担保证责任的，人民法院不予支持，但是债权人有证据证明成立了新的保证合同的除外。" }
     methods := [.literal]
     conclusion := "原保证责任消灭后，债权人书面通知要求担责，保证人签字、盖章或按指印，债权人请求继续担责，不予支持，但有证据证明成立新保证合同的除外。"
     scopeNote := "新合同例外只排除本项不予支持事由，不认定原保证恢复或新合同责任必然成立。"
     externalFacts := ["原责任消灭、随后的书面要求、同一通知上的签章或指印、继续担责请求、债权人证明新保证合同成立。"] },
   fun ended r => ended.and (r.demandAfterExtinction.and
     ((r.signature.or (r.stamped.or r.fingerprint)).and
       (r.claimContinuation.and r.newGuaranteeProved.not)))⟩

theorem notice_iff (ended : FactStatus) (r : Notice) :
    (rejectContinuation.expected ended r = .established ↔
      ended = .established ∧ r.demandAfterExtinction = .established ∧
      (r.signature = .established ∨ r.stamped = .established ∨ r.fingerprint = .established) ∧
      r.claimContinuation = .established ∧ r.newGuaranteeProved = .negated) ∧
    (rejectContinuation.expected ended r = .negated ↔
      ended = .negated ∨ r.demandAfterExtinction = .negated ∨
      (r.signature = .negated ∧ r.stamped = .negated ∧ r.fingerprint = .negated) ∨
      r.claimContinuation = .negated ∨ r.newGuaranteeProved = .established) := by
  simp only [rejectContinuation, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

theorem service_blocks_extinction (r : Notice) :
    let exercised := joint.expected .established .established .established
    let ended := extinction.expected .established exercised
    ended = .negated ∧ rejectContinuation.expected ended r = .negated := by
  exact ⟨rfl, rfl⟩

theorem signature_alone (proof : FactStatus) :
    rejectContinuation.expected (extinction.expected .established .negated)
      ⟨.established, .established, .negated, .negated, .established, proof⟩ = proof.not := by
  cases proof <;> decide

theorem provision_locations :
    ([general.reading.source, joint.reading.source, invalidContract.reading.source,
      extinction.reading.source, rejectContinuation.reading.source] ++ extinction.supporting).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 31, "1"), (.ordinary 31, "2"), (.ordinary 33, "1"),
       (.ordinary 34, "2"), (.ordinary 34, "2"), (.ordinary 34, "1")] := by decide

end CnLaw.Semantics.Contracts.GuaranteeWithdrawal
