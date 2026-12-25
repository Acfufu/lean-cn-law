import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《中华人民共和国招标投标法》法律责任中的罚款区间与资格限制

2017 年修正，2017-12-28 施行（cn_03_015）。覆盖第 49、50、51、53、54、56、57、59、60 条
可直接按金额、比例和年限核验的部分；第 52 条已由现有罚款模块覆盖，第 48、58 条已有
审计缺陷定理，均不在此重复。金额一律以整数“分”计；“千分之五以上千分之十以下”
以 `1000 * 罚款` 与 `5|10 * 基数` 的交叉相乘表达，避免截断误差。
“情节严重”等不确定法律概念作为外部认定事实输入，不由本模块判断。
-/

namespace CnLaw.Semantics.BiddingSanctions
open CnLaw

@[legal_source] def art49 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 49, "1"⟩
  quotation := "违反本法规定，必须进行招标的项目而不招标的，将必须进行招标的项目化整为零或者以其他任何方式规避招标的，责令限期改正，可以处项目合同金额千分之五以上千分之十以下的罚款；对全部或者部分使用国有资金的项目，可以暂停项目执行或者暂停资金拨付；对单位直接负责的主管人员和其他直接责任人员依法给予处分。"

@[legal_source] def art50p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 50, "1"⟩
  quotation := "招标代理机构违反本法规定，泄露应当保密的与招标投标活动有关的情况和资料的，或者与招标人、投标人串通损害国家利益、社会公共利益或者他人合法权益的，处五万元以上二十五万元以下的罚款；对单位直接负责的主管人员和其他直接责任人员处单位罚款数额百分之五以上百分之十以下的罚款；有违法所得的，并处没收违法所得；情节严重的，禁止其一年至二年内代理依法必须进行招标的项目并予以公告，直至由工商行政管理机关吊销营业执照；构成犯罪的，依法追究刑事责任。给他人造成损失的，依法承担赔偿责任。"

@[legal_source] def art51 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 51, "1"⟩
  quotation := "招标人以不合理的条件限制或者排斥潜在投标人的，对潜在投标人实行歧视待遇的，强制要求投标人组成联合体共同投标的，或者限制投标人之间竞争的，责令改正，可以处一万元以上五万元以下的罚款。"

@[legal_source] def art53 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 53, "1"⟩
  quotation := "投标人相互串通投标或者与招标人串通投标的，投标人以向招标人或者评标委员会成员行贿的手段谋取中标的，中标无效，处中标项目金额千分之五以上千分之十以下的罚款，对单位直接负责的主管人员和其他直接责任人员处单位罚款数额百分之五以上百分之十以下的罚款；有违法所得的，并处没收违法所得；情节严重的，取消其一年至二年内参加依法必须进行招标的项目的投标资格并予以公告，直至由工商行政管理机关吊销营业执照；构成犯罪的，依法追究刑事责任。给他人造成损失的，依法承担赔偿责任。"

@[legal_source] def art54p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 54, "2"⟩
  quotation := "依法必须进行招标的项目的投标人有前款所列行为尚未构成犯罪的，处中标项目金额千分之五以上千分之十以下的罚款，对单位直接负责的主管人员和其他直接责任人员处单位罚款数额百分之五以上百分之十以下的罚款；有违法所得的，并处没收违法所得；情节严重的，取消其一年至三年内参加依法必须进行招标的项目的投标资格并予以公告，直至由工商行政管理机关吊销营业执照。"

@[legal_source] def art56 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 56, "1"⟩
  quotation := "评标委员会成员收受投标人的财物或者其他好处的，评标委员会成员或者参加评标的有关工作人员向他人透露对投标文件的评审和比较、中标候选人的推荐以及与评标有关的其他情况的，给予警告，没收收受的财物，可以并处三千元以上五万元以下的罚款，对有所列违法行为的评标委员会成员取消担任评标委员会成员的资格，不得再参加任何依法必须进行招标的项目的评标；构成犯罪的，依法追究刑事责任。"

@[legal_source] def art57 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 57, "1"⟩
  quotation := "招标人在评标委员会依法推荐的中标候选人以外确定中标人的，依法必须进行招标的项目在所有投标被评标委员会否决后自行确定中标人的，中标无效，责令改正，可以处中标项目金额千分之五以上千分之十以下的罚款；对单位直接负责的主管人员和其他直接责任人员依法给予处分。"

@[legal_source] def art59 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 59, "1"⟩
  quotation := "招标人与中标人不按照招标文件和中标人的投标文件订立合同的，或者招标人、中标人订立背离合同实质性内容的协议的，责令改正；可以处中标项目金额千分之五以上千分之十以下的罚款。"

@[legal_source] def art60p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 60, "2"⟩
  quotation := "中标人不按照与招标人订立的合同履行义务，情节严重的，取消其二年至五年内参加依法必须进行招标的项目的投标资格并予以公告，直至由工商行政管理机关吊销营业执照。"

/-- 比例罚款的通用判断：基数与罚款均为分，按千分之五至千分之十交叉相乘。 -/
@[legal_model] def moduleJudgments (basis fine : Nat) : Bool :=
  decide (5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis)

/-- 第 53 条作为本模块的头条规则：串通投标或行贿谋取中标，处中标项目金额千分之五至千分之十。 -/
@[legal_model] def statuteModel : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art53
     methods := [.literal]
     conclusion := "串通投标、与招标人串通或行贿谋取中标的，处中标项目金额千分之五以上千分之十以下罚款，两端均含。"
     scopeNote := "只给出比例罚款的判断函数；中标无效、没收违法所得、禁投标与吊照另核。"
     externalFacts := ["中标项目金额（分）、拟处罚款（分）以及串通投标或行贿谋取中标的认定。"] },
   moduleJudgments⟩

theorem statuteModel_iff (basis fine : Nat) :
    statuteModel.expected basis fine = true ↔
      5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis := by
  simp [statuteModel, moduleJudgments]

theorem statuteModel_expected_eq : statuteModel.expected = moduleJudgments := rfl

/-- 第 49 条：项目合同金额的千分之五至千分之十（金额、罚款均为分）。 -/
@[legal_model] def art49Rule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art49
     methods := [.literal]
     conclusion := "以项目合同金额为基数，罚款为千分之五以上千分之十以下，两端均含。"
     scopeNote := "只核验已认定为必须招标项目而不招标或规避招标时的罚款区间；责令改正、暂停执行与处分不在此模型。"
     externalFacts := ["项目合同金额（分）、拟处罚款（分），以及必须招标项目而不招标或规避招标的认定。"] },
   fun basis fine => decide (5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis)⟩

theorem art49_iff (basis fine : Nat) :
    art49Rule.expected basis fine = true ↔
      5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis := by
  simp [art49Rule]

/-- 基数为零时，按比例计算只允许零罚款。 -/
theorem art49_zero_basis (fine : Nat) :
    art49Rule.expected 0 fine = true ↔ fine = 0 := by
  rw [art49_iff]
  omega

/-- 基数 2000 分时，千分之五为 10 分、千分之十为 20 分，两端均含。 -/
theorem art49_edges :
    art49Rule.expected 2000 9 = false ∧
    art49Rule.expected 2000 10 = true ∧
    art49Rule.expected 2000 20 = true ∧
    art49Rule.expected 2000 21 = false := by decide

/-- 第 50 条：招标代理机构泄密或串通，处 5 万至 25 万元（分）。 -/
@[legal_model] def art50FixedRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art50p1
     methods := [.literal]
     conclusion := "招标代理机构有泄露或串通行为，罚款区间为 5 万元以上 25 万元以下，两端均含。"
     scopeNote := "只检验固定罚款区间；没收违法所得、禁代理、吊照与刑事责任另核。"
     externalFacts := ["招标代理机构的泄露或串通行为成立，以及拟处罚款（分）。"] },
   fun fine => decide (5000000 ≤ fine ∧ fine ≤ 25000000)⟩

theorem art50Fixed_iff (fine : Nat) :
    art50FixedRule.expected fine = true ↔ 5000000 ≤ fine ∧ fine ≤ 25000000 := by
  simp [art50FixedRule]

theorem art50Fixed_edges :
    art50FixedRule.expected 4999999 = false ∧
    art50FixedRule.expected 5000000 = true ∧
    art50FixedRule.expected 25000000 = true ∧
    art50FixedRule.expected 25000001 = false := by decide

/-- 第 50 条：单位直接责任人员按“单位罚款数额”的 5% 至 10% 处罚。 -/
@[legal_model] def art50PersonalRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art50p1
     methods := [.literal]
     conclusion := "直接负责的主管人员和其他直接责任人员按单位罚款数额的 5% 以上 10% 以下处罚，基数是单位罚款而非项目金额。"
     scopeNote := "只核验个人罚款相对于单位罚款的比例区间；不判断责任人员身份。"
     externalFacts := ["对单位的罚款数额（分）、对直接责任人员的罚款数额（分）。"] },
   fun unit fine => decide (5 * unit ≤ 100 * fine ∧ 100 * fine ≤ 10 * unit)⟩

theorem art50Personal_iff (unit fine : Nat) :
    art50PersonalRule.expected unit fine = true ↔
      5 * unit ≤ 100 * fine ∧ 100 * fine ≤ 10 * unit := by
  simp [art50PersonalRule]

/-- 单位罚款落在 5 万至 25 万元时，个人罚款必落在 2500 元至 2.5 万元。 -/
theorem art50_personal_bounded (unit fine : Nat)
    (hu : art50FixedRule.expected unit = true)
    (hf : art50PersonalRule.expected unit fine = true) :
    250000 ≤ fine ∧ fine ≤ 2500000 := by
  rw [art50Fixed_iff] at hu
  rw [art50Personal_iff] at hf
  constructor <;> omega

/-- 第 50 条：情节严重时，1 至 2 年内禁止代理依法必须招标项目。 -/
@[legal_model] def art50BanRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art50p1
     methods := [.literal]
     conclusion := "招标代理机构违法行为情节严重的，禁止其一年至二年内代理依法必须进行招标的项目。"
     scopeNote := "仅检验禁止代理的年限区间；“情节严重”由有权机关认定。"
     externalFacts := ["招标代理机构违法行为情节严重的认定，以及拟确定的禁止代理年限。"] },
   fun years => decide (1 ≤ years ∧ years ≤ 2)⟩

theorem art50Ban_iff (years : Nat) :
    art50BanRule.expected years = true ↔ 1 ≤ years ∧ years ≤ 2 := by
  simp [art50BanRule]

theorem art50Ban_edges :
    art50BanRule.expected 0 = false ∧
    art50BanRule.expected 1 = true ∧
    art50BanRule.expected 2 = true ∧
    art50BanRule.expected 3 = false := by decide

/-- 第 51 条：限制排斥潜在投标人等，1 万至 5 万元（分）。 -/
@[legal_model] def art51FixedRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art51
     methods := [.literal]
     conclusion := "有本条列举的限制排斥、歧视待遇、强制联合体或限制竞争行为，罚款区间为 1 万元以上 5 万元以下。"
     scopeNote := "仅检验已认定为本条行为时的罚款区间；责令改正独立适用。"
     externalFacts := ["本条列举行为的认定与拟处罚款（分）。"] },
   fun fine => decide (1000000 ≤ fine ∧ fine ≤ 5000000)⟩

theorem art51Fixed_iff (fine : Nat) :
    art51FixedRule.expected fine = true ↔ 1000000 ≤ fine ∧ fine ≤ 5000000 := by
  simp [art51FixedRule]

theorem art51Fixed_edges :
    art51FixedRule.expected 999999 = false ∧
    art51FixedRule.expected 1000000 = true ∧
    art51FixedRule.expected 5000000 = true ∧
    art51FixedRule.expected 5000001 = false := by decide

/-- 第 53 条：串通投标或行贿谋取中标，按中标项目金额千分之五至千分之十。 -/
@[legal_model] def art53Rule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art53
     methods := [.literal]
     conclusion := "串通投标或行贿谋取中标的，处中标项目金额千分之五以上千分之十以下罚款，两端均含。"
     scopeNote := "只核验罚款比例区间；中标无效、没收违法所得、禁投标与吊照另核。"
     externalFacts := ["中标项目金额（分）、拟处罚款（分）以及串通投标或行贿谋取中标的认定。"] },
   fun basis fine => decide (5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis)⟩

theorem art53_iff (basis fine : Nat) :
    art53Rule.expected basis fine = true ↔
      5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis := by
  simp [art53Rule]

/-- 第 53 条：直接责任人员按单位罚款的 5% 至 10%。 -/
@[legal_model] def art53PersonalRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art53
     methods := [.literal]
     conclusion := "直接负责的主管人员和其他直接责任人员按单位罚款数额的 5% 以上 10% 以下处罚。"
     scopeNote := "只核验比例区间，不判断责任人员身份。"
     externalFacts := ["对单位的罚款数额（分）、对直接责任人员的罚款数额（分）。"] },
   fun unit fine => decide (5 * unit ≤ 100 * fine ∧ 100 * fine ≤ 10 * unit)⟩

theorem art53Personal_iff (unit fine : Nat) :
    art53PersonalRule.expected unit fine = true ↔
      5 * unit ≤ 100 * fine ∧ 100 * fine ≤ 10 * unit := by
  simp [art53PersonalRule]

/-- 第 53 条：情节严重，1 至 2 年内取消投标资格。 -/
@[legal_model] def art53BanRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art53
     methods := [.literal]
     conclusion := "情节严重的，取消其一年至二年内参加依法必须进行招标项目的投标资格。"
     scopeNote := "仅检验取消投标资格的年限区间；“情节严重”由有权机关认定。"
     externalFacts := ["情节严重的认定与拟确定的取消投标资格年限。"] },
   fun years => decide (1 ≤ years ∧ years ≤ 2)⟩

theorem art53Ban_iff (years : Nat) :
    art53BanRule.expected years = true ↔ 1 ≤ years ∧ years ≤ 2 := by
  simp [art53BanRule]

theorem art53Ban_edges :
    art53BanRule.expected 0 = false ∧
    art53BanRule.expected 1 = true ∧
    art53BanRule.expected 2 = true ∧
    art53BanRule.expected 3 = false := by decide

/-- 第 54 条第 2 款：弄虚作假骗取中标，处中标项目金额千分之五至千分之十。 -/
@[legal_model] def art54Rule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art54p2
     methods := [.literal]
     conclusion := "依法必须招标项目的投标人有弄虚作假行为且尚未构成犯罪的，处中标项目金额千分之五以上千分之十以下罚款。"
     scopeNote := "仅检验罚款比例区间；中标无效、赔偿、没收违法所得与禁投标另核。"
     externalFacts := ["中标项目金额（分）、拟处罚款（分）、弄虚作假行为及尚未构成犯罪的认定。"] },
   fun basis fine => decide (5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis)⟩

theorem art54_iff (basis fine : Nat) :
    art54Rule.expected basis fine = true ↔
      5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis := by
  simp [art54Rule]

/-- 第 54 条第 2 款：直接责任人员按单位罚款的 5% 至 10%。 -/
@[legal_model] def art54PersonalRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art54p2
     methods := [.literal]
     conclusion := "直接负责的主管人员和其他直接责任人员按单位罚款数额的 5% 以上 10% 以下处罚。"
     scopeNote := "只核验比例区间，不判断责任人员身份。"
     externalFacts := ["对单位的罚款数额（分）、对直接责任人员的罚款数额（分）。"] },
   fun unit fine => decide (5 * unit ≤ 100 * fine ∧ 100 * fine ≤ 10 * unit)⟩

theorem art54Personal_iff (unit fine : Nat) :
    art54PersonalRule.expected unit fine = true ↔
      5 * unit ≤ 100 * fine ∧ 100 * fine ≤ 10 * unit := by
  simp [art54PersonalRule]

/-- 第 54 条：情节严重，1 至 3 年内取消投标资格。 -/
@[legal_model] def art54BanRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art54p2
     methods := [.literal]
     conclusion := "情节严重的，取消其一年至三年内参加依法必须进行招标项目的投标资格。"
     scopeNote := "仅检验取消投标资格的年限区间，比第 53 条多一年；情节严重由有权机关认定。"
     externalFacts := ["情节严重的认定与拟确定的取消投标资格年限。"] },
   fun years => decide (1 ≤ years ∧ years ≤ 3)⟩

theorem art54Ban_iff (years : Nat) :
    art54BanRule.expected years = true ↔ 1 ≤ years ∧ years ≤ 3 := by
  simp [art54BanRule]

theorem art54Ban_edges :
    art54BanRule.expected 0 = false ∧
    art54BanRule.expected 1 = true ∧
    art54BanRule.expected 3 = true ∧
    art54BanRule.expected 4 = false := by decide

/-- 第 56 条：评标委员会成员或工作人员收受财物、泄露评标情况，可并处 3000 元至 5 万元（分）。 -/
@[legal_model] def art56FixedRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art56
     methods := [.literal]
     conclusion := "有本条所列收受财物或泄露评标情况行为的，可以并处 3000 元以上 5 万元以下罚款，两端均含。"
     scopeNote := "仅检验罚款区间；警告、没收财物、取消评标资格与刑事责任另核。"
     externalFacts := ["本条列举行为的认定与拟处罚款（分）。"] },
   fun fine => decide (300000 ≤ fine ∧ fine ≤ 5000000)⟩

theorem art56Fixed_iff (fine : Nat) :
    art56FixedRule.expected fine = true ↔ 300000 ≤ fine ∧ fine ≤ 5000000 := by
  simp [art56FixedRule]

theorem art56Fixed_edges :
    art56FixedRule.expected 299999 = false ∧
    art56FixedRule.expected 300000 = true ∧
    art56FixedRule.expected 5000000 = true ∧
    art56FixedRule.expected 5000001 = false := by decide

/-- 第 57 条：在推荐候选人之外定标，或否决全部投标后自行定标，处中标项目金额千分之五至千分之十。 -/
@[legal_model] def art57Rule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art57
     methods := [.literal]
     conclusion := "有本条两种违法定标行为之一的，中标无效，并可处中标项目金额千分之五以上千分之十以下罚款。"
     scopeNote := "只核验罚款比例区间；中标无效、责令改正与处分另核。"
     externalFacts := ["中标项目金额（分）、拟处罚款（分）以及违法定标行为的认定。"] },
   fun basis fine => decide (5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis)⟩

theorem art57_iff (basis fine : Nat) :
    art57Rule.expected basis fine = true ↔
      5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis := by
  simp [art57Rule]

/-- 第 59 条：不按招标文件和中标人的投标文件订立合同，或订立背离实质内容的其他协议。 -/
@[legal_model] def art59Rule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art59
     methods := [.literal]
     conclusion := "有本条两种订约违法行为之一的，责令改正，并可处中标项目金额千分之五以上千分之十以下罚款。"
     scopeNote := "只核验罚款比例区间；合同是否背离实质内容与责令改正另核。"
     externalFacts := ["中标项目金额（分）、拟处罚款（分）以及违法订约行为的认定。"] },
   fun basis fine => decide (5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis)⟩

theorem art59_iff (basis fine : Nat) :
    art59Rule.expected basis fine = true ↔
      5 * basis ≤ 1000 * fine ∧ 1000 * fine ≤ 10 * basis := by
  simp [art59Rule]

/-- 第 60 条第 2 款：不按合同履行且情节严重的，2 至 5 年内取消投标资格。 -/
@[legal_model] def art60BanRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art60p2
     methods := [.literal]
     conclusion := "中标人不按合同履行义务且情节严重的，取消其二年至五年内参加依法必须招标项目的投标资格。"
     scopeNote := "仅检验取消投标资格的年限区间；情节严重由有权机关认定，第 3 款不可抗力除外不适用。"
     externalFacts := ["不按合同履行义务且情节严重的认定，以及拟确定的取消投标资格年限。"] },
   fun years => decide (2 ≤ years ∧ years ≤ 5)⟩

theorem art60Ban_iff (years : Nat) :
    art60BanRule.expected years = true ↔ 2 ≤ years ∧ years ≤ 5 := by
  simp [art60BanRule]

theorem art60Ban_edges :
    art60BanRule.expected 1 = false ∧
    art60BanRule.expected 2 = true ∧
    art60BanRule.expected 5 = true ∧
    art60BanRule.expected 6 = false := by decide

/-- 第 50、53、54 条的个人罚款比例公式相同。 -/
theorem personal_bands_agree (unit fine : Nat) :
    art50PersonalRule.expected unit fine = art53PersonalRule.expected unit fine ∧
    art53PersonalRule.expected unit fine = art54PersonalRule.expected unit fine := by
  simp [art50PersonalRule, art53PersonalRule, art54PersonalRule]

/-- 第 50、53 条的禁代理/禁投标 1 至 2 年；第 54 条为 1 至 3 年。 -/
theorem ban_ranges_differ_at_three :
    art50BanRule.expected 3 = false ∧ art53BanRule.expected 3 = false ∧
    art54BanRule.expected 3 = true := by decide

theorem art49_art53_band_same (basis fine : Nat) :
    art49Rule.expected basis fine = art53Rule.expected basis fine := by
  simp [art49Rule, art53Rule]

end CnLaw.Semantics.BiddingSanctions
