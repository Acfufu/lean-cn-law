import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》证券经纪委托与客户记录
2019-12-28 修订公布，2020-03-01 施行。第132至137条选取下列分句。
https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345

先查其他委托方式的记录遗漏，再区分保存与成交报告，最后检查三类行为和保存年限。
每次检查同一事件。主体事实含各条指定的业务场景，不能确认适用时返回未定。
行为事实须逐项核实，同一事实证据冲突按未定输入。否定只排除当前检查项。
-/

namespace CnLaw.Semantics.SecuritiesBrokerage.CustomerOrders
open CnLaw CnLaw.Organization

@[legal_model] def missingRecord : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 132 "1"
       "采取其他委托方式的，必须作出委托记录。"
     methods := [.literal]
     conclusion := "采取其他方式即须记录。只有该方式成立且确未记录才认定此项遗漏。"
     scopeNote := "证券公司办理经纪业务，仅查第二句。"
     externalFacts := ["经纪主体和业务、是否采用其他方式、是否已作记录。"] },
   fun applicable other recorded =>
     if applicable = .established then other.and recorded.not
     else .undetermined⟩

/-- 在适用场景内分别刻画命中与排除，余下组合未定。 -/
theorem broker_record_omission_iff (other recorded : FactStatus) :
    (missingRecord.expected .established other recorded = .established ↔
      other = .established ∧ recorded = .negated) ∧
    (missingRecord.expected .established other recorded = .negated ↔
      other = .negated ∨ recorded = .established) := by
  cases other <;> cases recorded <;> decide

@[legal_model] def custody : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 132 "2"
       "客户的证券买卖委托，不论是否成交，其委托记录应当按照规定的期限，保存于证券公司。"
     methods := [.literal]
     conclusion := "首项为保存义务，次项为记录是否实际存于公司。成交与否均不改变义务。"
     scopeNote := "证券公司客户的买卖委托。存放事实不证明期限合格。"
     externalFacts := ["客户委托场景、记录实际保存于该公司的事实。"] },
   fun customerOrder keptAtFirm =>
     if customerOrder = .established then (.established, keptAtFirm)
     else (.undetermined, .undetermined)⟩

@[legal_model] def orderDuties : LegalModel (FactStatus → FactStatus → FactStatus → (FactStatus × FactStatus) × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 133 "1"
       "买卖成交后，应当按照规定制作买卖成交报告单交付客户。"
     supporting := [⟨custody.reading.source, .relatedProvision, "同一客户委托的记录保存要求。"⟩]
     methods := [.literal, .systematic]
     conclusion := "公司已接受客户委托时，前两项沿用保存检查，末项在成交后触发制单交付义务。"
     scopeNote := "接受事实含证券公司及客户委托身份。仅查报告义务发生，不判断履行。"
     externalFacts := ["接受委托的场景、保存事实及该笔是否成交。"] },
   fun accepted kept filled =>
     if accepted = .established then (custody.expected accepted kept, filled)
     else ((.undetermined, .undetermined), .undetermined)⟩

/-- 即使未成交或成交事实不明，也不能以此免除记录保存义务。 -/
theorem broker_unfilled_custody (k f : FactStatus) :
    orderDuties.expected .established k f = ((.established, k), f) := by
  rfl

theorem broker_order_scope (a k f : FactStatus) (h : a ≠ .established) :
    custody.expected a k = (.undetermined, .undetermined) ∧
    orderDuties.expected a k f = ((.undetermined, .undetermined), .undetermined) := by
  simp [custody, orderDuties, h]

@[legal_model] def statement : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 133 "2"
       "证券交易中确认交易行为及其交易结果的对账单必须真实，保证账面证券余额与实际持有的证券相一致。"
     methods := [.literal]
     conclusion := "余额相符不能单独证明对账单真实，合并核验须两项均成立。"
     scopeNote := "只核确认交易行为及其结果的对账单。"
     externalFacts := ["对账单用途、交易记载真实性及账实是否相符。"] },
   fun applicable accurate balanced =>
     if applicable = .established then accurate.and balanced else .undetermined⟩

theorem broker_statement_checks (x y : FactStatus) :
    (statement.expected .established x y = .established ↔
      x = .established ∧ y = .established) ∧
    (statement.expected .established x y = .negated ↔
      x = .negated ∨ y = .negated) := by
  cases x <;> cases y <;> decide

@[legal_model] def directAccess : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 134 "2"
       "证券公司不得允许他人以证券公司的名义直接参与证券的集中交易。"
     methods := [.literal]
     conclusion := "允许他人参与的安排须同时涉及公司名义与直接参与集中交易。"
     scopeNote := "查许可内容，无须等到实际成交。"
     externalFacts := ["证券公司身份、是否允许他人参与、所允安排是否用公司名义、是否直接参与证券集中交易。"] },
   fun applicable allowed firmName direct =>
     if applicable = .established then (allowed.and firmName).and direct
     else .undetermined⟩

/-- 在适用场景内分别刻画命中与排除，余下组合未定。 -/
theorem broker_direct_access_iff (allowed firmName direct : FactStatus) :
    (directAccess.expected .established allowed firmName direct = .established ↔
      (allowed = .established ∧ firmName = .established) ∧ direct = .established) ∧
    (directAccess.expected .established allowed firmName direct = .negated ↔
      allowed = .negated ∨ firmName = .negated ∨ direct = .negated) := by
  cases allowed <;> cases firmName <;> cases direct <;> decide

@[legal_model] def promise : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 135 "1"
       "证券公司不得对客户证券买卖的收益或者赔偿证券买卖的损失作出承诺。"
     methods := [.literal]
     conclusion := "收益承诺与赔损承诺各自足以命中。"
     scopeNote := "只查公司对客户证券买卖的承诺，不以兑现为条件。"
     externalFacts := ["公司与客户交易场景、收益承诺、赔损承诺。"] },
   fun applicable gain indemnity =>
     if applicable = .established then gain.or indemnity
     else .undetermined⟩

/-- 在适用场景内分别刻画命中与排除，余下组合未定。 -/
theorem broker_customer_promise_iff (gain indemnity : FactStatus) :
    (promise.expected .established gain indemnity = .established ↔
      gain = .established ∨ indemnity = .established) ∧
    (promise.expected .established gain indemnity = .negated ↔
      gain = .negated ∧ indemnity = .negated) := by
  cases gain <;> cases indemnity <;> decide

@[legal_model] def privateOrder : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 136 "2"
       "证券公司的从业人员不得私下接受客户委托买卖证券。"
     methods := [.literal]
     conclusion := "私下性质与接受客户买卖委托须兼具，无须实际成交。"
     scopeNote := "仅核从业人员禁令，不判断公司责任。"
     externalFacts := ["证券公司从业人员身份、私下性质及接受客户证券买卖委托的事实。"] },
   fun applicable privately accepted =>
     if applicable = .established then privately.and accepted
     else .undetermined⟩

/-- 在适用场景内分别刻画命中与排除，余下组合未定。 -/
theorem broker_private_order_iff (privately accepted : FactStatus) :
    (privateOrder.expected .established privately accepted = .established ↔
      privately = .established ∧ accepted = .established) ∧
    (privateOrder.expected .established privately accepted = .negated ↔
      privately = .negated ∨ accepted = .negated) := by
  cases privately <;> cases accepted <;> decide

/-- 主体或场景未成立时，不能据行为证据直接断定命中或排除。 -/
theorem broker_unverified_capacity (a x y z : FactStatus) (h : a ≠ .established) :
    missingRecord.expected a x y = .undetermined ∧
    statement.expected a x y = .undetermined ∧
    directAccess.expected a x y z = .undetermined ∧
    promise.expected a x y = .undetermined ∧
    privateOrder.expected a x y = .undetermined := by
  simp [missingRecord, statement, directAccess, promise, privateOrder, h]

@[legal_model] def retentionFloor : LegalModel (FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 137 "2"
       "证券公司应当妥善保存客户开户资料、委托记录、交易记录和与内部管理、业务经营有关的各项信息，任何人不得隐匿、伪造、篡改或者毁损。上述信息的保存期限不得少于二十年。"
     supporting := [⟨custody.reading.source, .relatedProvision, "同一客户委托的记录保存要求。"⟩]
     methods := [.literal, .systematic]
     conclusion := "委托记录属于上述信息。不得少于包括正好二十年。"
     scopeNote := "仅比较拟定保存期的完整公历年数，不计算起止日或决定销毁权限。"
     externalFacts := ["证券公司客户委托场景及记录拟定期限所含完整年数，缺证传入空值。"] },
   fun customerOrder years =>
     if (custody.expected customerOrder .undetermined).1 = .established then
       match years with
       | none => .undetermined
       | some n => if 20 ≤ n then .established else .negated
     else .undetermined⟩

theorem broker_retention_years (n : Nat) :
    (retentionFloor.expected .established (some n) = .established ↔ 19 < n) ∧
    (retentionFloor.expected .established (some n) = .negated ↔ n < 20) := by
  simp [retentionFloor, custody]
  omega

/-- 有委托但年限缺证，或不能确认客户委托场景，均不作期限结论。 -/
theorem broker_term_unknown (a : FactStatus) (years : Option Nat) :
    retentionFloor.expected a years = .undetermined ↔
      a ≠ .established ∨ years = none := by
  cases a <;> cases years <;> simp [retentionFloor, custody]
  split <;> decide

example : [19, 20, 21].map (fun n => retentionFloor.expected .established (some n)) =
    [.negated, .established, .established] := by rfl

-- 固定每个判断的主引位置与辅引位置。
example :
    [missingRecord.reading,
     custody.reading,
     orderDuties.reading,
     statement.reading,
     directAccess.reading,
     promise.reading,
     privateOrder.reading,
     retentionFloor.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun x => (x.source.provision.article, x.source.provision.paragraph)))) =
    [((132, "1"), []),
     ((132, "2"), []),
     ((133, "1"), [(132, "2")]),
     ((133, "2"), []),
     ((134, "2"), []),
     ((135, "1"), []),
     ((136, "2"), []),
     ((137, "2"), [(132, "2")])] := by rfl

end CnLaw.Semantics.SecuritiesBrokerage.CustomerOrders
