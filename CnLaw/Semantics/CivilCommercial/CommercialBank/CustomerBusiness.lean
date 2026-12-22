import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国商业银行法》客户业务与工作人员行为
2015-08-29 第二次修正，2015-10-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html

第47至49条核存贷款手段、账户与营业时间，第51条核资料保存，
第52条第3项和第53条核工作人员徇私和泄密。按同一行为、同一对象取证。
每项首参核主体身份及证据是否相容，否定或待核均不作个案结论。
下文的否定只排除所查条件，不推导免责、交易效力或处罚。
-/

namespace CnLaw.Semantics.CommercialBank.CustomerBusiness
open CnLaw CnLaw.Organization
open FactStatus

/-- 只有主体适格且材料相容时，才把条文条件用于个案。 -/
@[legal_model] def assess (scope condition : FactStatus) : FactStatus :=
  match scope with
  | .established => condition
  | _ => .undetermined

@[legal_auxiliary "三值析取的肯定真值表，供各条件证明复用"]
private theorem either_yes (a b : FactStatus) :
    a.or b = established ↔ a = established ∨ b = established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取的否定真值表，供各条件证明复用"]
private theorem both_no (a b : FactStatus) :
    a.and b = negated ↔ a = negated ∨ b = negated := by
  cases a <;> cases b <;> decide

/-- 单独计算业务和手段是否齐备，不在这里处理主体或证据冲突。 -/
@[legal_model] def methodCondition (deposit loan up down improper other : FactStatus) :=
  (deposit.or loan).and (((up.or down).and improper).or other)

/-- 各手段须用于所查吸存或放贷，利率变动另查是否违反规定。 -/
@[legal_model] def solicitation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 47 "1"
       "商业银行不得违反规定提高或者降低利率以及采用其他不正当手段，吸收存款，发放贷款。"
     methods := [.literal]
     conclusion := "吸存、放贷任一业务中，违规调高或调低利率、其他不正当手段任一路径即可触及禁止。"
     scopeNote := "仅商业银行。同一调息同时上调和下调的矛盾证据不作判断。"
     externalFacts := ["主体与证据一致性、吸存、放贷、提高、降低、调息违反规定、其他手段的不正当性及业务关联。"] },
   fun bank deposit loan up down improper other =>
     let consistent := if up = established ∧ down = established then undetermined else bank
     assess consistent (methodCondition deposit loan up down improper other)⟩

theorem bank_solicitation_paths (d l u v i o : FactStatus) :
    (solicitation.expected established d l u v i o = established ↔
      ¬ (u = established ∧ v = established) ∧ (d = established ∨ l = established) ∧
      (((u = established ∨ v = established) ∧ i = established) ∨ o = established)) ∧
    (solicitation.expected established d l u v i o = negated ↔
      ¬ (u = established ∧ v = established) ∧ ((d = negated ∧ l = negated) ∨
      (((u = negated ∧ v = negated) ∨ i = negated) ∧ o = negated))) := by
  by_cases h : u = established ∧ v = established <;>
    simp [solicitation, methodCondition, h, assess, and_eq_established_iff, either_yes, both_no, or_eq_negated_iff]

/-- 数量指同一企业事业单位同时持有的基本账户总数。 -/
@[legal_model] def multipleBasic : LegalModel (FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 48 "1"
       "企业事业单位可以自主选择一家商业银行的营业场所开立一个办理日常转账结算和现金收付的基本账户，不得开立两个以上基本账户。"
     methods := [.literal]
     conclusion := "一个与两个以上相对，第二个即达禁止门槛，跨行合计。"
     scopeNote := "只核数量禁止，不判选址、开户资格或是否必须开户。"
     externalFacts := ["企业事业单位身份、证据相容性和同一时点基本账户总数。"] },
   fun entity count => assess entity (match count with
     | none => undetermined
     | some n => ofBool (decide (2 ≤ n)))⟩

theorem bank_basic_count (s : FactStatus) (n : Nat) :
    multipleBasic.expected s (some n) =
      if s = established then (if n ≤ 1 then negated else established) else undetermined := by
  cases s <;> simp [multipleBasic, assess, ofBool] <;> split <;> simp_all <;> omega

theorem bank_basic_edges (s : FactStatus) :
    multipleBasic.expected s none = undetermined ∧
    multipleBasic.expected s (some 1) = assess s negated ∧
    multipleBasic.expected s (some 2) = assess s established ∧
    multipleBasic.expected s (some 3) = assess s established := by
  cases s <;> decide

@[legal_model] def personalAccount : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 48 "2"
       "任何单位和个人不得将单位的资金以个人名义开立账户存储。"
     methods := [.literal]
     conclusion := "单位资金、个人名义、开户存储须齐备，无基本账户数量条件。"
     scopeNote := "行为人包括任何单位和个人，不沿用第一款主体限制。"
     externalFacts := ["行为人和材料相容性、资金归属、开户名义、开户存储行为。"] },
   fun actor funds name opened => assess actor (funds.and (name.and opened))⟩

theorem bank_personal_deposit (f n a : FactStatus) :
    (personalAccount.expected established f n a = established ↔
      f = established ∧ n = established ∧ a = established) ∧
    (personalAccount.expected established f n a = negated ↔
      f = negated ∨ n = negated ∨ a = negated) := by
  cases f <;> cases n <;> cases a <;> decide

/-- 即使只有一个基本账户，另以个人名义存储单位资金仍可触及第二款。 -/
theorem bank_account_independence (k : Nat) (h : k < 2) :
    multipleBasic.expected established (some k) = negated ∧
    personalAccount.expected established established established established = established := by
  rw [bank_basic_count, ite_eq_left rfl, ite_eq_left (show k ≤ 1 by omega)]
  exact ⟨rfl, rfl⟩

/-- 分别输出方便客户、已公告、公告时段内营业、触及擅自变更禁令。
未公告时不能对照公告时段，仍可单独查明擅停或擅缩。 -/
@[legal_model] def hours : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 49 "1"
       "商业银行的营业时间应当方便客户，并予以公告。商业银行应当在公告的营业时间内营业，不得擅自停止营业或者缩短营业时间。"
     methods := [.literal]
     conclusion := "公告不证明按时营业。擅自停业和擅自缩时分别足以触及禁止。"
     scopeNote := "仅商业银行。公告时段的履行与是否擅自改变营业安排分别取证。"
     externalFacts := ["主体及材料相容性、方便性、公告、公告时段营业、擅自停止、擅自缩短。"] },
   fun bank convenient posted kept stop cut =>
     (assess bank convenient, assess bank posted, assess bank (assess posted kept),
      assess bank (stop.or cut))⟩

theorem bank_hours_components (c p k s t : FactStatus) :
    hours.expected established c p k s t =
      (c, p, if p = established then k else undetermined,
       if s = established ∨ t = established then established
       else if s = negated ∧ t = negated then negated else undetermined) := by
  cases p <;> cases s <;> cases t <;> rfl

/-- 保存对象。其他资料按国家有关规定核定，不限于前两类。 -/
@[legal_model, legal_non_action] inductive RecordKind where
  | statement | contract | other
  deriving DecidableEq, Repr

@[legal_model] def records : LegalModel (List RecordKind) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 51 "1"
       "财务会计报表、业务合同以及其他资料"
     methods := [.literal]
     conclusion := "两类具名资料之外保留其他资料。"
     scopeNote := "仅列保存对象，不自行设定保存期限。" },
   [.statement, .contract, .other]⟩

@[legal_model] def recordTerms : LegalModel.EnumerationMapping records :=
  { entries := [("财务会计报表", [.statement]), ("业务合同", [.contract]), ("其他资料", [.other])] }

/-- 按类核对当期所有应存资料是否依规保存。 -/
@[legal_model] def preserved : LegalModel (FactStatus → (RecordKind → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 51 "1"
       "商业银行应当按照国家有关规定保存财务会计报表、业务合同以及其他资料。"
     methods := [.literal]
     conclusion := "各类应存资料须全部按规定保存，已知一类缺失即不满足。"
     scopeNote := "只查商业银行在所查期间的资料。已核无应存项目的类别按没有遗漏处理。"
     externalFacts := ["主体和证据相容性，各类资料范围、期限、方式及实际保存情况。"] },
   fun bank kept => assess bank (FactStatus.all (records.expected.map kept))⟩

theorem bank_records_complete (k : RecordKind → FactStatus) :
    (preserved.expected established k = established ↔ ∀ r, k r = established) ∧
    (preserved.expected established k = negated ↔ ∃ r, k r = negated) := by
  simp only [preserved, assess, records, List.map, FactStatus.all, both_no, and_eq_established_iff]
  constructor
  · exact ⟨fun h r => by cases r <;> simp [h.1, h.2.1, h.2.2.1],
           fun h => ⟨h _, h _, h _, True.intro⟩⟩
  · constructor
    · rintro (h | h | h | h)
      · exact ⟨_, h⟩
      · exact ⟨_, h⟩
      · exact ⟨_, h⟩
      · contradiction
    · rintro ⟨r, h⟩
      cases r <;> simp [h]

/-- 第（三）项中所查对象与工作人员的关系，可同时具备。 -/
@[legal_model, legal_non_action] inductive Connection where
  | relative | friend
  deriving DecidableEq, Repr

@[legal_model] def connections : LegalModel (List Connection) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 52 "1.3"
       "亲属、朋友"
     methods := [.literal]
     conclusion := "亲属与朋友是并列对象，任一关系成立即可。"
     scopeNote := "仅第（三）项，不推定亲属范围。" },
   [.relative, .friend]⟩

@[legal_model] def connectionTerms : LegalModel.EnumerationMapping connections :=
  { entries := [("亲属", [.relative]), ("朋友", [.friend])] }

/-- 亲属或朋友关系指向所查贷款或担保的同一受益对象。 -/
@[legal_model] def favoritism : LegalModel
    (FactStatus → FactStatus → FactStatus → (Connection → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 52 "1.3"
       "（三）违反规定徇私向亲属、朋友发放贷款或者提供担保；"
     supporting := [
       ⟨.inEdition ⟨"cn_03_008", "2015-10-01"⟩ 52 "1"
         "商业银行的工作人员应当遵守法律、行政法规和其他各项业务管理的规定，不得有下列行为",
         .relatedProvision, "本条统领句限定工作人员并规定禁止。"⟩]
     methods := [.literal]
     conclusion := "违规与徇私均须成立，亲属或朋友、贷款或担保分别择一即可。"
     scopeNote := "只查商业银行工作人员第（三）项行为，不因亲友关系推定徇私。"
     externalFacts := ["身份及证据相容性、违反规定、徇私、亲属、朋友、发放贷款、提供担保。"] },
   fun staff breach favor relation loan guarantee =>
     let linked := connections.expected.foldr (fun x acc => (relation x).or acc) negated
     assess staff ((breach.and favor).and (linked.and (loan.or guarantee)))⟩

theorem bank_staff_favoritism (b f l g : FactStatus) (k : Connection → FactStatus) :
    (favoritism.expected established b f k l g = established ↔
      (b = established ∧ f = established) ∧ (k .relative = established ∨ k .friend = established) ∧
      (l = established ∨ g = established)) ∧
    (favoritism.expected established b f k l g = negated ↔
      (b = negated ∨ f = negated) ∨ (k .relative = negated ∧ k .friend = negated) ∨
      (l = negated ∧ g = negated)) := by
  simp [favoritism, connections, assess, and_eq_established_iff, either_yes, both_no, or_eq_negated_iff]

/-- 本条明确列举的秘密类型。 -/
@[legal_model, legal_non_action] inductive SecretKind where
  | state | trade
  deriving DecidableEq, Repr

@[legal_model] def secrets : LegalModel (List SecretKind) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 53 "1"
       "国家秘密、商业秘密"
     methods := [.literal]
     conclusion := "两类秘密任一即可，不要求兼具。"
     scopeNote := "不据此穷尽其他保密义务。" },
   [.state, .trade]⟩

@[legal_model] def secretTerms : LegalModel.EnumerationMapping secrets :=
  { entries := [("国家秘密", [.state]), ("商业秘密", [.trade])] }

@[legal_model] def disclosure : LegalModel
    (FactStatus → FactStatus → FactStatus → (SecretKind → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_008", "2015-10-01"⟩ 53 "1"
       "商业银行的工作人员不得泄露其在任职期间知悉的国家秘密、商业秘密。"
     methods := [.literal]
     conclusion := "任职期间限定知悉时间。所泄露信息须属至少一类秘密。"
     scopeNote := "不把任职期间另加为泄露时间条件，离职人员是否仍受约束另核。"
     externalFacts := ["工作人员适用性和材料相容性、任职期间知悉、泄露事实、同一信息的秘密属性。"] },
   fun staff learned leaked kind =>
     assess staff ((learned.and leaked).and (secrets.expected.foldr (fun r acc => (kind r).or acc) negated))⟩

theorem bank_secret_disclosure (a b : FactStatus) (k : SecretKind → FactStatus) :
    (disclosure.expected established a b k = established ↔
      (a = established ∧ b = established) ∧ (k .state = established ∨ k .trade = established)) ∧
    (disclosure.expected established a b k = negated ↔
      (a = negated ∨ b = negated) ∨ (k .state = negated ∧ k .trade = negated)) := by
  simp [disclosure, assess, secrets, both_no, either_yes, and_eq_established_iff, or_eq_negated_iff]

/-- 即使资料保管合规，也要独立判断工作人员是否泄密。 -/
theorem bank_retention_and_leak (r : RecordKind → FactStatus) (h : ∀ x, r x = established)
    (k : SecretKind → FactStatus) (t : k .trade = established) :
    preserved.expected established r = established ∧
    disclosure.expected established established established k = established :=
  ⟨(bank_records_complete r).1.mpr h,
    (bank_secret_disclosure _ _ k).1.mpr ⟨⟨rfl, rfl⟩, Or.inr t⟩⟩

/-- 任一主体不符、证据矛盾或主体未核时，各入口均不作肯否结论。 -/
theorem bank_unresolved_scope (s : FactStatus) (h : s ≠ established)
    (a b c d e f : FactStatus) (n : Option Nat) (j : Connection → FactStatus)
    (r : RecordKind → FactStatus)
    (k : SecretKind → FactStatus) :
    solicitation.expected s a b c d e f = undetermined ∧
    multipleBasic.expected s n = undetermined ∧
    personalAccount.expected s a b c = undetermined ∧
    hours.expected s a b c d e = (undetermined, undetermined, undetermined, undetermined) ∧
    preserved.expected s r = undetermined ∧
    favoritism.expected s a b j e f = undetermined ∧
    disclosure.expected s a b k = undetermined := by
  by_cases clash : c = established ∧ d = established <;> cases s <;> simp_all [solicitation, multipleBasic, personalAccount, hours, preserved,
    favoritism, disclosure, assess] <;> grind

example : favoritism.expected established established undetermined
    (fun x => if x = .friend then established else negated) negated established =
    undetermined := rfl
example : solicitation.expected established established negated established established established negated =
    undetermined := rfl

-- 依正文顺序核对所有主引与辅引的位置。
example :
    [solicitation.reading, multipleBasic.reading, personalAccount.reading, hours.reading,
     records.reading, preserved.reading, connections.reading, favoritism.reading, secrets.reading, disclosure.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [((47,"1"), []), ((48,"1"), []), ((48,"2"), []), ((49,"1"), []),
     ((51,"1"), []), ((51,"1"), []), ((52,"1.3"), []),
     ((52,"1.3"), [(52,"1")]), ((53,"1"), []), ((53,"1"), [])] := rfl

end CnLaw.Semantics.CommercialBank.CustomerBusiness
