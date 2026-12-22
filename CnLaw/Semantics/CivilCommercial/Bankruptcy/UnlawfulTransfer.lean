import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 违法转让债务人占有的他人财产后，谁的债权进入哪一类清偿？

最高人民法院关于适用《中华人民共和国企业破产法》若干问题的规定（二）
第30、31条，2020年12月23日修正，修正文本自2021年1月1日起施行。
语料见 corpus/bankruptcy_interp2.md。个案时间效力另核。

以同一财产、同一转让为单位。两条分别核对原权利人的损失债权与第三人支付对价
所生债务。各输出的第一项为普通破产债权路径，第二项为共益债务路径。
否定某一路径不推出另一项成立。债权金额、清偿比例及不足额处理均另核。
-/

namespace CnLaw.Semantics.Bankruptcy.UnlawfulTransfer

open CnLaw CnLaw.Organization

/-- 同一转让共用所有权取得结论和时间顺序。acquired 只问民法典第311条下的取得，
未取得亦须有明确认定。beforeAcceptance 的肯定、否定分别表示受理前、受理后，
同日先后未明或不能归入前后者保留未定，不能用付款或追回日期替换。 -/
@[legal_model] structure Transfer where
  debtorPossessedAnotherProperty : FactStatus
  unlawfullyTransferred : FactStatus
  acquired : FactStatus
  beforeAcceptance : FactStatus

/-- 第30条。损失债权是否形成与受理后损害是否由执行职务导致分别查明。 -/
@[legal_model] def originalOwner : LegalModel
    (Transfer → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "bankruptcy_interp2", "2020-12-23", .ordinary 30, "1"⟩
                 quotation := "债务人占有的他人财产被违法转让给第三人，依据民法典第三百一十一条的规定第三人已善意取得财产所有权，原权利人无法取回该财产的，人民法院应当按照以下规定处理：" }
     methods := [.literal]
     conclusion := "第三人善意取得且原权利人无法取回，受理前的转让对应原权利人的普通损失债权。受理后还须查明管理人或相关人员执行职务致损，才能依本条认定共益债务。"
     scopeNote := "以原权利人因该财产损失形成的债权债务关系为对象，不把损失额直接当作成立的债务额。"
     supporting := [
       { source := { provision := ⟨.registered "bankruptcy_interp2", "2020-12-23", .ordinary 30, "1.1"⟩
                     quotation := "（一）转让行为发生在破产申请受理前的，原权利人因财产损失形成的债权，作为普通破产债权清偿；" }
         role := .relatedProvision
         scopeNote := "受理前的原权利人损失债权。" },
       { source := { provision := ⟨.registered "bankruptcy_interp2", "2020-12-23", .ordinary 30, "1.2"⟩
                     quotation := "（二）转让行为发生在破产申请受理后的，因管理人或者相关人员执行职务导致原权利人损害产生的债务，作为共益债务清偿。" }
         role := .relatedProvision
         scopeNote := "受理后执行职务致损所生债务。" }]
     externalFacts := ["占有、违法转让、善意取得、无法取回、损失债权、职务因果及转让时点。"] },
   fun t unavailable lossDebt officialCause =>
     let basis := t.debtorPossessedAnotherProperty.and (t.unlawfullyTransferred.and
       (t.acquired.and (unavailable.and lossDebt)))
     (basis.and t.beforeAcceptance, basis.and (t.beforeAcceptance.not.and officialCause))⟩

/-- 第31条。第三人向债务人付款与原权利人依法追回均须核实。 -/
@[legal_model] def purchaser : LegalModel
    (Transfer → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "bankruptcy_interp2", "2020-12-23", .ordinary 31, "1"⟩
                 quotation := "债务人占有的他人财产被违法转让给第三人，第三人已向债务人支付了转让价款，但依据民法典第三百一十一条的规定未取得财产所有权，原权利人依法追回转让财产的，对因第三人已支付对价而产生的债务，人民法院应当按照以下规定处理：" }
     methods := [.literal, .systematic]
     conclusion := "第三人向债务人支付价款却未取得所有权，原权利人依法追回后，支付对价所生债务按转让行为发生在受理前后分流。"
     scopeNote := "仅审查对价所生债务。第30条第2项的职务致损要件不移入本条第2项。"
     supporting := [
       { source := { provision := ⟨.registered "bankruptcy_interp2", "2020-12-23", .ordinary 31, "1.1"⟩
                     quotation := "（一）转让行为发生在破产申请受理前的，作为普通破产债权清偿；" }
         role := .relatedProvision
         scopeNote := "受理前普通破产债权。" },
       { source := { provision := ⟨.registered "bankruptcy_interp2", "2020-12-23", .ordinary 31, "1.2"⟩
                     quotation := "（二）转让行为发生在破产申请受理后的，作为共益债务清偿。" }
         role := .relatedProvision
         scopeNote := "受理后共益债务。" }]
     externalFacts := ["占有、违法转让、第三人向债务人支付价款、未取得所有权、依法追回、对价所生债务及转让时点。"] },
   fun t paid recovered priceDebt =>
     let basis := t.debtorPossessedAnotherProperty.and (t.unlawfullyTransferred.and
       (t.acquired.not.and (paid.and (recovered.and priceDebt))))
     (basis.and t.beforeAcceptance, basis.and t.beforeAcceptance.not)⟩

variable (t : Transfer) (u loss cause paid recovered price : FactStatus)

/-- 同时刻画两种清偿路径，分别保留查明、否定和证据不足。 -/
theorem owner_routes :
    let basis := t.debtorPossessedAnotherProperty = .established ∧
      t.unlawfullyTransferred = .established ∧ t.acquired = .established ∧
      u = .established ∧ loss = .established
    let excluded := t.debtorPossessedAnotherProperty = .negated ∨
      t.unlawfullyTransferred = .negated ∨ t.acquired = .negated ∨
      u = .negated ∨ loss = .negated
    let result := originalOwner.expected t u loss cause
    (result.1 = .established ↔ basis ∧ t.beforeAcceptance = .established) ∧
    (result.1 = .negated ↔ excluded ∨ t.beforeAcceptance = .negated) ∧
    (result.2 = .established ↔ basis ∧ t.beforeAcceptance = .negated ∧ cause = .established) ∧
    (result.2 = .negated ↔ excluded ∨ t.beforeAcceptance = .established ∨ cause = .negated) := by
  simp only [originalOwner, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

theorem purchaser_routes :
    let basis := t.debtorPossessedAnotherProperty = .established ∧
      t.unlawfullyTransferred = .established ∧ t.acquired = .negated ∧
      paid = .established ∧ recovered = .established ∧ price = .established
    let excluded := t.debtorPossessedAnotherProperty = .negated ∨
      t.unlawfullyTransferred = .negated ∨ t.acquired = .established ∨
      paid = .negated ∨ recovered = .negated ∨ price = .negated
    let result := purchaser.expected t paid recovered price
    (result.1 = .established ↔ basis ∧ t.beforeAcceptance = .established) ∧
    (result.1 = .negated ↔ excluded ∨ t.beforeAcceptance = .negated) ∧
    (result.2 = .established ↔ basis ∧ t.beforeAcceptance = .negated) ∧
    (result.2 = .negated ↔ excluded ∨ t.beforeAcceptance = .established) := by
  simp only [purchaser, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

/-- 同一转让不能同时走两条的肯定路径，即使不相关的其他证据记录互相矛盾。 -/
theorem no_double_route :
    let a := originalOwner.expected t u loss cause
    let b := purchaser.expected t paid recovered price
    (a.1 = .established ∨ a.2 = .established) →
      b = (.negated, .negated) := by
  have ha := owner_routes t u loss cause
  have hb := purchaser_routes t paid recovered price
  dsimp only at ha hb ⊢
  intro h
  have hk : t.acquired = .established := by
    rcases h with h | h
    · exact (ha.1.mp h).1.2.2.1
    · exact (ha.2.2.1.mp h).1.2.2.1
  exact Prod.ext (hb.2.1.mpr (Or.inl (Or.inr (Or.inr (Or.inl hk)))))
    (hb.2.2.2.mpr (Or.inl (Or.inr (Or.inr (Or.inl hk)))))

/-- 受理后转让，职务因果只控制第30条路径，不决定第31条的对价债务。 -/
theorem after_acceptance :
    originalOwner.expected ⟨.established, .established, .established, .negated⟩
      .established .established cause = (.negated, cause) ∧
    purchaser.expected ⟨.established, .established, .negated, .negated⟩
      .established .established .established = (.negated, .established) := by
  cases cause <;> decide

theorem order_unresolved :
    originalOwner.expected ⟨.established, .established, .established, .undetermined⟩
      .established .established .established = (.undetermined, .undetermined) ∧
    purchaser.expected ⟨.established, .established, .negated, .undetermined⟩
      .established .established .established = (.undetermined, .undetermined) := by decide

theorem provision_locations :
    ((originalOwner.reading.source :: originalOwner.supporting) ++
     (purchaser.reading.source :: purchaser.supporting)).map
       (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 30, "1"), (.ordinary 30, "1.1"), (.ordinary 30, "1.2"),
       (.ordinary 31, "1"), (.ordinary 31, "1.1"), (.ordinary 31, "1.2")] := by decide

end CnLaw.Semantics.Bankruptcy.UnlawfulTransfer
