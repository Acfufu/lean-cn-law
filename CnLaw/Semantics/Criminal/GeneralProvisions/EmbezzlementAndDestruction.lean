import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》侵占、职务侵占、挪用与毁损破坏财物犯罪（第270、271、272、273、275、276条）

版本：2023-12-29 第十四届全国人大常委会第七次会议《中华人民共和国刑法修正案（十二）》修正、
2024-03-01 施行现行有效文本（`cn_08_001`，版别 `"2024-03-01"`，与仓库固定语料镜像逐字一致）；
并就第271条第1款、第272条第1款与第3款显式区分《刑法修正案（十一）》（2021-03-01 施行）修正前的
1997 年修订版母法法定刑文本（`cn_08_001`，版别 `"1997-10-01"`，与官方公布修正前文本逐字一致）。

配套规范与司法解释（逐字核对官方公布与仓库司法解释镜像文本）：
1. 《中华人民共和国刑法修正案（十一）》（2020-12-26 通过，2021-03-01 施行，待登记标识 `criminal_amendment_11`）
   第二十九项、第三十项、第四十八项；
2. 《最高人民法院关于审理贪污、职务侵占案件如何认定共同犯罪几个问题的解释》
   （2000-07-08，待登记标识 `fashi_2000_15`）第1至3条；
3. 《最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释》
   （2016-04-18 施行，待登记标识 `fashi_2016_9`）第1至3条、第5至6条、第11条、第20条；
4. 《最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释（二）》
   （2026-05-01 施行，待登记标识 `fashi_2026_graft_ii`）第8条、第24条；
5. 《最高人民检察院关于挪用失业保险基金和下岗职工基本生活保障资金的行为适用法律问题的批复》
   （高检发释字〔2003〕1号，2003-01-28，待登记标识 `gaojianfashizi_2003_1`）。

阅读与核验导航：
1. **第270条侵占罪**：严格区分第1款“代为保管的他人财物＋拒不退还”与第2款“遗忘物／埋藏物＋拒不交出”的配对要件（阻断跨款错配），建模两档法定刑（0至24个月或单处罚金 vs. 24至60个月并处罚金），并以第3款“本条罪，告诉的才处理”作为追诉与量刑前置门禁；
2. **第271条职务侵占罪、共同犯罪定性、修正案（十一）法定刑版本分离与 2016-04-18 → 2026-05-01 数额标准变迁**：将司法解释的数额类别判定（`art271AmountCategoryAtDate`）与母法法定刑版本（`art271PenaltyForEdition`）严格分层——2016-04-18 至 2021-02-28 适用修正前1997版两档法定刑（数额较大处五年以下有期徒刑或者拘役，数额巨大处五年以上有期徒刑、可以并处没收财产，旧版两档均无强制并处罚金），2021-03-01 起适用《刑法修正案（十一）》三档法定刑（36个月以下、36至120个月、120个月以上或无期徒刑，三档均强制并处罚金）；同步建模第2款公务人员转致贪污罪规则、《法释〔2000〕15号》第1至3条内外勾结共同犯罪三分流，以及 2026-04-30 至 2026-05-01 由“2倍／5倍（6万元／100万元，无第三档量化标准）”切换为“1:1 参照贪污罪（3万元／20万元／300万元，补齐‘数额特别巨大’十年以上或无期徒刑档）”的精确分界；
3. **第272条挪用资金罪、修正案（十一）法定刑版本分离、三类行为通道与提起公诉前退还从宽门禁**：同样将三通道数额类别（`art272PathwayAmountCategoryAtDate`）与母法法定刑版本（`art272PenaltyForEdition`）分层——2016-04-18 至 2021-02-28 适用修正前1997版两档自由刑（数额较大处三年以下或拘役；数额巨大处三年以上十年以下有期徒刑，上限120个月，且尚未增设第3款提起公诉前退还从宽条款），2021-03-01 起适用《刑法修正案（十一）》三档自由刑（36个月以下、36至84个月、84至180个月）及新增第3款提起公诉前退还从宽门禁；数额标准于 2026-05-01 由非法活动6万元／200万元、营利或超三月未还10万元／400万元切换为非法活动3万元／100万元／300万元、营利或超三月未还5万元／200万元／500万元，并建模第2款公务人员转致第384条；
4. **第273条挪用特定款物罪与《高检发释字〔2003〕1号》分流**：覆盖救灾、抢险、防汛、优抚、扶贫、移民、救济七类法定款物及失业保险基金、下岗职工基本生活保障资金归入“救济款物”的解释规则，严格区分特定公用挪用追责直接责任人员（0至36个月／36至84个月，无罚金）与国家工作人员挪归个人使用转依第384条挪用公款罪论处；
5. **第275条故意毁坏财物罪与第276条破坏生产经营罪对比分流**：在相同两档有期徒刑月数上限（0至36个月、36至84个月，均无并处罚金）下，以“由于泄愤报复或者其他个人目的”且针对生产经营实施毁坏机器设备、残害耕畜或其他破坏生产经营方法作为精确分流轴，并证成基础档非监禁刑差异（第275条允许单处罚金 vs. 第276条配置管制且两档均无罚金）与“严重情节”在两条间的档位错位（第275条属第一档 vs. 第276条直升第二档）。

模型边界：金额统一以整数“分”（`Nat`，`1 元 = 100 分`）表示，日期统一以 `YYYYMMDD` 整数（`Nat`）表示，零浮点运算与零截断除法。未查明事实在强克林三值逻辑下保持 `.undetermined`（无法短路排除时量刑返回 `none`）。第98条告诉才处理的强制代告诉例外、共同犯罪主从犯具体证据认定及总则自首立功等裁量情节由外部规范与个案证据另核。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.EmbezzlementAndDestruction

open CnLaw CnLaw.Organization

@[legal_auxiliary "三值逻辑析取成立的充要等价式，供各条要件证明化简"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 公历整月数落入给定上下限区间（依《刑法》第99条“以上、以下、以内，包括本数”）的通用闭区间核对模型。 -/
@[legal_model] def withinMonthBounds : LegalModel ((Nat × Nat) → Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     methods := [.literal]
     conclusion := "法定刑幅度上下限按第99条包含本数，给定整月数须同时不低于下限且不超过上限。"
     scopeNote := "供第270、271、272、273、275、276条各档自由刑整月数上下限统一核对。"
     assumptions := ["自由刑按公历整月比较上下限。"] },
   fun bounds months => decide (bounds.1 ≤ months ∧ months ≤ bounds.2)⟩

/-- 递进程度事实（基础档门槛与更高档门槛）的一致性校验：
若低档门槛已被否定而高档门槛却被认定成立，视为事实记录内部矛盾，返回 `.undetermined`（失败关闭）。 -/
@[legal_model] def progressiveScaleCheck (reachesBase reachesHigher : FactStatus) : FactStatus :=
  if reachesBase = .negated ∧ reachesHigher = .established then .undetermined
  else reachesBase

/-! ## 一、第270条：侵占罪双通道配对要件、两档刑幅与“告诉的才处理”前置门禁 -/

/-- 第270条第1款与第2款明列的三类侵占对象情形。 -/
@[legal_model, legal_non_action] inductive Art270ObjectMode where
  | entrustedCustodyProperty
  | forgottenObject
  | buriedObject
  deriving DecidableEq, Repr

@[legal_model] def art270ObjectModes : LegalModel (List Art270ObjectMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 270 "1"
        "将代为保管的他人财物非法占为己有，数额较大，拒不退还的，处二年以下有期徒刑、拘役或者罚金；数额巨大或者有其他严重情节的，处二年以上五年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 270 "2"
        "将他人的遗忘物或者埋藏物非法占为己有，数额较大，拒不交出的，依照前款的规定处罚。",
        .relatedProvision, "第270条第2款遗忘物与埋藏物侵占情形。"⟩]
     methods := [.literal, .systematic]
     conclusion := "侵占罪行为对象限于代为保管的他人财物（配拒不退还）以及他人的遗忘物或者埋藏物（配拒不交出）。"
     scopeNote := "脱离他人占有但非基于委托保管、亦非遗忘物或埋藏物的财物取得行为，由盗窃、诈骗等他罪另核。" },
   [.entrustedCustodyProperty, .forgottenObject, .buriedObject]⟩

@[legal_model] def art270ObjectModeTerms : LegalModel.EnumerationMapping art270ObjectModes :=
  { entries := [
      ("代为保管的他人财物", [.entrustedCustodyProperty]),
      ("遗忘物", [.forgottenObject]),
      ("埋藏物", [.buriedObject])] }

/-- 第270条第1款规定的两档法定刑（第2款“依照前款的规定处罚”共用）。 -/
@[legal_model, legal_non_action] inductive Art270Tier where
  | upToTwoYearsDetentionOrFine
  | twoToFiveYearsAndFine
  deriving DecidableEq, Repr

@[legal_model] def art270Tiers : LegalModel (List Art270Tier) :=
  ⟨{ source := art270ObjectModes.reading.source
     methods := [.literal]
     conclusion := "基础档为二年以下有期徒刑、拘役或者罚金（可单处罚金），加重档为二年以上五年以下有期徒刑并处罚金。"
     scopeNote := "第270条第2款遗忘物、埋藏物侵占依照第1款同幅度两档法定刑处罚。" },
   [.upToTwoYearsDetentionOrFine, .twoToFiveYearsAndFine]⟩

@[legal_model] def art270TierTerms : LegalModel.EnumerationMapping art270Tiers :=
  { entries := [
      ("处二年以下有期徒刑、拘役或者罚金", [.upToTwoYearsDetentionOrFine]),
      ("处二年以上五年以下有期徒刑，并处罚金", [.twoToFiveYearsAndFine])] }

/-- 第270条两档自由刑整月数上下限：基础档 0 至 24 个月（兼容单处罚金或拘役），加重档 24 至 60 个月。 -/
@[legal_model] def art270MonthBounds : LegalModel (Art270Tier → Nat × Nat) :=
  ⟨{ source := art270ObjectModes.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "二年、五年边界含本数。"⟩]
     methods := [.literal, .systematic]
     conclusion := "二年对应24个整月，五年对应60个整月；基础档上限24个月，加重档为24至60个月（含本数）。"
     scopeNote := "仅表征自由刑月数区间；基础档单处罚金时自由刑月数为0，加重档须并处罚金。"
     assumptions := ["按公历整月核对自由刑上下限，1年=12个月。"] },
   fun
   | .upToTwoYearsDetentionOrFine => (0, 24)
   | .twoToFiveYearsAndFine => (24, 60)⟩

/-- 第270条案件事实记录。 -/
@[legal_model] structure Art270Facts where
  unlawfulAppropriationIntent : FactStatus
  entrustedCustody : FactStatus
  refusedToReturn : FactStatus
  forgottenObject : FactStatus
  buriedObject : FactStatus
  refusedToHandOver : FactStatus
  amountRelativelyLarge : FactStatus
  amountHuge : FactStatus
  otherSeriousCircumstances : FactStatus
  victimComplaint : FactStatus

/-- 第270条第1款与第2款配对行为核验：
第1款要求“代为保管＋拒不退还”，第2款要求“（遗忘物∨埋藏物）＋拒不交出”，两通道不得交叉错配。 -/
@[legal_model] def art270PairedConduct (f : Art270Facts) : FactStatus :=
  (f.entrustedCustody.and f.refusedToReturn).or
    ((f.forgottenObject.or f.buriedObject).and f.refusedToHandOver)

/-- 第270条第1、2款实体构成要件判定（不含第3款告诉追诉程序条件）。 -/
@[legal_model] def art270SubstantiveConviction : LegalModel (Art270Facts → FactStatus) :=
  ⟨{ source := art270ObjectModes.reading.source
     supporting := art270ObjectModes.reading.supporting
     methods := [.literal, .systematic]
     conclusion := "须具有非法占为己有事实、满足第1款保管拒不退还或第2款遗忘物／埋藏物拒不交出的配对行为，且达到数额较大门槛。"
     scopeNote := "仅核验实体犯罪构成；能否立案追诉须另经第270条第3款告诉条件核验。"
     externalFacts := ["保管关系或遗忘物／埋藏物性质、拒不退还或拒不交出事实及数额等级。"] },
   fun f =>
     FactStatus.all [
       f.unlawfulAppropriationIntent,
       art270PairedConduct f,
       progressiveScaleCheck f.amountRelativelyLarge f.amountHuge]⟩

/-- 第270条第3款“告诉的才处理”追诉门禁与两档量刑核定：
被害人未告诉（`victimComplaint = .negated`）时一律阻断追诉并返回 `(.negated, none)`；
追诉成立后，按“数额巨大或者有其他严重情节”在两档间唯一选档（加重情节未决时档位返回 `none`）。 -/
@[legal_model] def art270ProsecutableSentencing :
    LegalModel (Art270Facts → FactStatus × Option Art270Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 270 "3"
        "本条罪，告诉的才处理。"
     supporting := [
       ⟨art270ObjectModes.reading.source, .relatedProvision, "第1款保管物侵占与两档法定刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 270 "2"
        "将他人的遗忘物或者埋藏物非法占为己有，数额较大，拒不交出的，依照前款的规定处罚。",
        .relatedProvision, "第2款遗忘物、埋藏物侵占同受第3款‘本条罪，告诉的才处理’约束。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第1款与第2款统属‘本条罪’，均以告诉作为追诉必要前提；追诉成立且满足数额巨大或其他严重情节之一即升入二至五年并处罚金档。"
     scopeNote := "刑法总则第98条因受强制、威吓无法告诉时由人民检察院或近亲属代为告诉的情形，在外部核定有效告诉后输入 victimComplaint。"
     externalFacts := ["被害人（或刑法第98条法定适格主体）是否已依法提出告诉，以及数额巨大或其他严重情节核定结果。"] },
   fun f =>
     let prosecutable := (art270SubstantiveConviction.expected f).and f.victimComplaint
     if prosecutable = .established then
       match f.amountHuge.or f.otherSeriousCircumstances with
       | .established => (.established, some .twoToFiveYearsAndFine)
       | .negated => (.established, some .upToTwoYearsDetentionOrFine)
       | .undetermined => (.established, none)
     else
       (prosecutable, none)⟩

/-- 第270条两档自由刑整月数上下限及 ±1 月边界核验。 -/
theorem art270MonthBounds_edges :
    art270MonthBounds.expected .upToTwoYearsDetentionOrFine = (0, 24) ∧
    art270MonthBounds.expected .twoToFiveYearsAndFine = (24, 60) ∧
    withinMonthBounds.expected (art270MonthBounds.expected .upToTwoYearsDetentionOrFine) 0 = true ∧
    withinMonthBounds.expected (art270MonthBounds.expected .upToTwoYearsDetentionOrFine) 24 = true ∧
    withinMonthBounds.expected (art270MonthBounds.expected .upToTwoYearsDetentionOrFine) 25 = false ∧
    withinMonthBounds.expected (art270MonthBounds.expected .twoToFiveYearsAndFine) 23 = false ∧
    withinMonthBounds.expected (art270MonthBounds.expected .twoToFiveYearsAndFine) 24 = true ∧
    withinMonthBounds.expected (art270MonthBounds.expected .twoToFiveYearsAndFine) 60 = true ∧
    withinMonthBounds.expected (art270MonthBounds.expected .twoToFiveYearsAndFine) 61 = false := by
  decide

/-- 第270条第1、2款实体构成充要刻画定理。 -/
theorem art270SubstantiveConviction_iff (f : Art270Facts) :
    art270SubstantiveConviction.expected f = .established ↔
      f.unlawfulAppropriationIntent = .established ∧
      ((f.entrustedCustody = .established ∧ f.refusedToReturn = .established) ∨
       ((f.forgottenObject = .established ∨ f.buriedObject = .established) ∧
        f.refusedToHandOver = .established)) ∧
      f.amountRelativelyLarge = .established := by
  rcases f with ⟨intent, cust, ret, forg, bur, hand, large, huge, ser, comp⟩
  cases large <;> cases huge <;>
    simp [art270SubstantiveConviction, art270PairedConduct, progressiveScaleCheck,
      FactStatus.all, FactStatus.and_eq_established_iff, either]

/-- 第270条跨款行为错配阻断与第3款“告诉的才处理”强制追诉门禁定理：
1. 代为保管财物但未拒不退还（即便填写了拒不交出），或拾得遗忘物／埋藏物但未拒不交出（即便填写了拒不退还），实体定罪均为 `.negated`；
2. 即便全部实体要件与加重情节均已确证（`.established`），只要 `victimComplaint = .negated`，第270条第3款追诉结论恒为 `(.negated, none)`。 -/
theorem art270_pairing_and_complaint_gate (f : Art270Facts) :
    art270SubstantiveConviction.expected
      { f with
        entrustedCustody := .established
        refusedToReturn := .negated
        forgottenObject := .negated
        buriedObject := .negated
        refusedToHandOver := .established } = .negated ∧
    art270SubstantiveConviction.expected
      { f with
        entrustedCustody := .negated
        refusedToReturn := .established
        forgottenObject := .established
        buriedObject := .established
        refusedToHandOver := .negated } = .negated ∧
    art270ProsecutableSentencing.expected { f with victimComplaint := .negated } =
      (.negated, none) := by
  refine ⟨?_, ?_, ?_⟩
  · cases f.unlawfulAppropriationIntent <;>
      simp [art270SubstantiveConviction, art270PairedConduct, FactStatus.all,
        FactStatus.and, FactStatus.or]
  · cases f.unlawfulAppropriationIntent <;>
      simp [art270SubstantiveConviction, art270PairedConduct, FactStatus.all,
        FactStatus.and, FactStatus.or]
  · cases hSub : art270SubstantiveConviction.expected { f with victimComplaint := .negated } <;>
      simp [art270ProsecutableSentencing, hSub, FactStatus.and]

/-- 第270条可追诉量刑两档充要条件与未决／矛盾失败关闭核验定理。 -/
theorem art270ProsecutableSentencing_iff (f : Art270Facts) :
    (art270ProsecutableSentencing.expected f =
        (.established, some .upToTwoYearsDetentionOrFine) ↔
      art270SubstantiveConviction.expected f = .established ∧
      f.victimComplaint = .established ∧
      f.amountHuge = .negated ∧
      f.otherSeriousCircumstances = .negated) ∧
    (art270ProsecutableSentencing.expected f =
        (.established, some .twoToFiveYearsAndFine) ↔
      art270SubstantiveConviction.expected f = .established ∧
      f.victimComplaint = .established ∧
      (f.amountHuge = .established ∨ f.otherSeriousCircumstances = .established)) ∧
    art270ProsecutableSentencing.expected
      { f with
        amountRelativelyLarge := .negated
        amountHuge := .established
        unlawfulAppropriationIntent := .established
        entrustedCustody := .established
        refusedToReturn := .established
        victimComplaint := .established } = (.undetermined, none) := by
  refine ⟨?_, ?_, ?_⟩
  · cases hSub : art270SubstantiveConviction.expected f <;>
      cases hComp : f.victimComplaint <;>
      cases hHuge : f.amountHuge <;>
      cases hSer : f.otherSeriousCircumstances <;>
      simp [art270ProsecutableSentencing, hSub, hComp, hHuge, hSer, FactStatus.and, FactStatus.or]
  · cases hSub : art270SubstantiveConviction.expected f <;>
      cases hComp : f.victimComplaint <;>
      cases hHuge : f.amountHuge <;>
      cases hSer : f.otherSeriousCircumstances <;>
      simp [art270ProsecutableSentencing, hSub, hComp, hHuge, hSer, FactStatus.and, FactStatus.or]
  · simp [art270ProsecutableSentencing, art270SubstantiveConviction, art270PairedConduct,
      progressiveScaleCheck, FactStatus.all, FactStatus.and, FactStatus.or]

/-! ## 二、第271条：职务侵占罪双版本法定刑、《法释〔2000〕15号》共同犯罪三分流与 2016→2021→2026 分层切换 -/

/-- 第271条第1款司法解释认定的三档数额类别（独立于母法法定刑版本）。 -/
@[legal_model, legal_non_action] inductive Art271AmountCategory where
  | relativelyLarge
  | huge
  | especiallyHuge
  deriving DecidableEq, Repr

@[legal_model] def art271AmountCategories : LegalModel (List Art271AmountCategory) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 271 "1"
        "公司、企业或者其他单位的工作人员，利用职务上的便利，将本单位财物非法占为己有，数额较大的，处三年以下有期徒刑或者拘役，并处罚金；数额巨大的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大的，处十年以上有期徒刑或者无期徒刑，并处罚金。"
     methods := [.literal]
     conclusion := "第271条第1款数额阶梯分为数额较大、数额巨大、数额特别巨大三类，其中数额特别巨大由《刑法修正案（十一）》自2021-03-01起增设。"
     scopeNote := "仅表征司法解释所认定的数额类别，本身不预置修正前或修正后的具体法定刑幅度。" },
   [.relativelyLarge, .huge, .especiallyHuge]⟩

@[legal_model] def art271AmountCategoryTerms :
    LegalModel.EnumerationMapping art271AmountCategories :=
  { entries := [
      ("数额较大", [.relativelyLarge]),
      ("数额巨大", [.huge]),
      ("数额特别巨大", [.especiallyHuge])] }

/-- 第271条第1款《刑法修正案（十一）》修正前（1997版，2021-03-01前适用）与修正后（2021-03-01起适用）的全部法定刑档位。 -/
@[legal_model, legal_non_action] inductive Art271Tier where
  | preAmendmentXIUpToFiveYearsOrDetention
  | preAmendmentXIFiveYearsOrMoreOptionalConfiscation
  | upToThreeYearsOrDetentionAndFine
  | threeToTenYearsAndFine
  | tenYearsUpOrLifeAndFine
  deriving DecidableEq, Repr

/-- 《刑法修正案（十一）》修正前第271条第1款（1997年修订版，适用至2021-02-28）两档法定刑（无强制并处罚金）。 -/
@[legal_model] def art271PreAmendmentXITiers : LegalModel (List Art271Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "1997-10-01"⟩ 271 "1"
        "公司、企业或者其他单位的人员，利用职务上的便利，将本单位财物非法占为己有，数额较大的，处五年以下有期徒刑或者拘役；数额巨大的，处五年以上有期徒刑，可以并处没收财产。"
     methods := [.literal, .historical]
     conclusion := "2021-03-01修正前，职务侵占罪仅设数额较大（五年以下有期徒刑或者拘役）与数额巨大（五年以上有期徒刑，可以并处没收财产）两档，两档均无强制并处罚金。"
     scopeNote := "适用于《刑法修正案（十一）》2021-03-01施行前依法适用旧法的普通职务侵占案件。" },
   [.preAmendmentXIUpToFiveYearsOrDetention, .preAmendmentXIFiveYearsOrMoreOptionalConfiscation]⟩

@[legal_model] def art271PreAmendmentXITierTerms :
    LegalModel.EnumerationMapping art271PreAmendmentXITiers :=
  { entries := [
      ("处五年以下有期徒刑或者拘役", [.preAmendmentXIUpToFiveYearsOrDetention]),
      ("处五年以上有期徒刑", [.preAmendmentXIFiveYearsOrMoreOptionalConfiscation])] }

/-- 《刑法修正案（十一）》修正后第271条第1款（自2021-03-01起施行）三档法定刑（三档均并处罚金）。 -/
@[legal_model] def art271Tiers : LegalModel (List Art271Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 271 "1"
        "公司、企业或者其他单位的工作人员，利用职务上的便利，将本单位财物非法占为己有，数额较大的，处三年以下有期徒刑或者拘役，并处罚金；数额巨大的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大的，处十年以上有期徒刑或者无期徒刑，并处罚金。"
     supporting := [
       ⟨⟨⟨.pending "criminal_amendment_11" "中华人民共和国刑法修正案（十一）",
          "2021-03-01", 29, "1"⟩,
        "二十九、将刑法第二百七十一条第一款修改为：“公司、企业或者其他单位的工作人员，利用职务上的便利，将本单位财物非法占为己有，数额较大的，处三年以下有期徒刑或者拘役，并处罚金；数额巨大的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大的，处十年以上有期徒刑或者无期徒刑，并处罚金。”"⟩,
        .relatedProvision, "刑法修正案（十一）第29项确立三档并处罚金法定刑。"⟩,
       ⟨⟨⟨.pending "criminal_amendment_11" "中华人民共和国刑法修正案（十一）",
          "2021-03-01", 48, "1"⟩,
        "四十八、本修正案自2021年3月1日起施行。"⟩,
        .relatedProvision, "刑法修正案（十一）施行日期2021-03-01。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "自2021-03-01起，职务侵占罪分设数额较大（三年以下或者拘役）、数额巨大（三至十年）、数额特别巨大（十年以上或者无期徒刑）三档，且各档均须并处罚金。"
     scopeNote := "仅适用于2021-03-01以后适用修正法且不具有第271条第2款国家公务身份的单位工作人员。" },
   [.upToThreeYearsOrDetentionAndFine, .threeToTenYearsAndFine, .tenYearsUpOrLifeAndFine]⟩

@[legal_model] def art271TierTerms : LegalModel.EnumerationMapping art271Tiers :=
  { entries := [
      ("处三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetentionAndFine]),
      ("处三年以上十年以下有期徒刑", [.threeToTenYearsAndFine]),
      ("十年以上有期徒刑或者无期徒刑", [.tenYearsUpOrLifeAndFine])] }

/-- 第271条第1款修正前后各档有期徒刑整月数上下限及是否可选无期徒刑
（`((下限月数, 单罪有期徒刑上限月数), 可选无期徒刑)`）：
修正前数额较大为 0 至 60 个月（五年以下）、数额巨大为 60 至 180 个月（五年以上，无无期徒刑）；
修正后三档为 0 至 36 个月、36 至 120 个月、120 至 180 个月（第三档可选无期徒刑）。单罪有期徒刑上限依《刑法》第45条按15年（180个月）计。 -/
@[legal_model] def art271FixedTermBoundsAndLife :
    LegalModel (Art271Tier → (Nat × Nat) × Bool) :=
  ⟨{ source := art271Tiers.reading.source
     supporting := [
       ⟨art271PreAmendmentXITiers.reading.source, .historicalText, "1997版修正前五年以下、五年以上两档法定刑上限。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "三年、五年、十年分界含本数。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "修正前两档为0至60个月与60至180个月（均无无期）；修正后三档为0至36个月（无无期）、36至120个月（无无期）、120至180个月（可处无期徒刑）。"
     scopeNote := "单罪有期徒刑180个月上限源于刑法总则第45条，数罪并罚上限另依第69条核定。"
     assumptions := ["1年=12个月；五年以上与十年以上单罪有期徒刑上限均按15年（180个月）计。"] },
   fun
   | .preAmendmentXIUpToFiveYearsOrDetention => ((0, 60), false)
   | .preAmendmentXIFiveYearsOrMoreOptionalConfiscation => ((60, 180), false)
   | .upToThreeYearsOrDetentionAndFine => ((0, 36), false)
   | .threeToTenYearsAndFine => ((36, 120), false)
   | .tenYearsUpOrLifeAndFine => ((120, 180), true)⟩

/-- 第271条第1款各法定刑档位是否强制“并处罚金”：
修正前两档均无强制并处罚金（`false`，第二档仅规定“可以并处没收财产”）；修正后三档均强制并处罚金（`true`）。 -/
@[legal_model] def art271RequiresConcurrentFine : LegalModel (Art271Tier → Bool) :=
  ⟨{ source := art271Tiers.reading.source
     supporting := [
       ⟨art271PreAmendmentXITiers.reading.source, .historicalText,
        "1997版修正前第271条第1款第一档无财产刑，第二档仅规定可以并处没收财产，均无强制并处罚金。"⟩]
     methods := [.literal, .historical]
     conclusion := "修正前旧版两档均不强制并处罚金；《刑法修正案（十一）》2021-03-01施行后三档一律强制并处罚金。"
     scopeNote := "仅刻画是否须强制并处罚金；修正前第二档‘可以并处没收财产’属裁量性财产刑而非强制罚金。" },
   fun
   | .preAmendmentXIUpToFiveYearsOrDetention => false
   | .preAmendmentXIFiveYearsOrMoreOptionalConfiscation => false
   | .upToThreeYearsOrDetentionAndFine => true
   | .threeToTenYearsAndFine => true
   | .tenYearsUpOrLifeAndFine => true⟩

/-- 《法释〔2000〕15号》第1至3条区分的三类共同犯罪职务便利利用方式。 -/
@[legal_model, legal_non_action] inductive JointOfficeUsageMode where
  | soleStateFunctionaryOffice
  | soleNonStateUnitStaffOffice
  | bothStateAndNonStateOffices
  deriving DecidableEq, Repr

@[legal_model] def jointOfficeUsageModes : LegalModel (List JointOfficeUsageMode) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_15" "最高人民法院关于审理贪污、职务侵占案件如何认定共同犯罪几个问题的解释",
        "2000-07-08", 3, "1"⟩,
        "公司、企业或者其他单位中，不具有国家工作人员身份的人与国家工作人员勾结，分别利用各自的职务便利，共同将本单位财物非法占为己有的，按照主犯的犯罪性质定罪。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_15" "最高人民法院关于审理贪污、职务侵占案件如何认定共同犯罪几个问题的解释",
          "2000-07-08", 1, "1"⟩,
        "行为人与国家工作人员勾结，利用国家工作人员的职务便利，共同侵吞、窃取、骗取或者以其他手段非法占有公共财物的，以贪污罪共犯论处。"⟩,
        .relatedProvision, "第1条仅利用国家工作人员职务便利的共同犯罪。"⟩,
       ⟨⟨⟨.pending "fashi_2000_15" "最高人民法院关于审理贪污、职务侵占案件如何认定共同犯罪几个问题的解释",
          "2000-07-08", 2, "1"⟩,
        "行为人与公司、企业或者其他单位的人员勾结，利用公司、企业或者其他单位人员的职务便利，共同将该单位财物非法占为己有，数额较大的，以职务侵占罪共犯论处。"⟩,
        .relatedProvision, "第2条仅利用公司、企业或其他单位非国家工作人员职务便利的共同犯罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "贪污与职务侵占共同犯罪按所利用的职务便利分为单一利用国家工作人员职务便利、单一利用非国家工作人员职务便利、双方分别利用各自职务便利三类。"
     scopeNote := "未利用任何一方职务便利的共同非法取财行为（如共同盗窃、诈骗），不适用本枚举。" },
   [.soleStateFunctionaryOffice, .soleNonStateUnitStaffOffice, .bothStateAndNonStateOffices]⟩

@[legal_model] def jointOfficeUsageModeTerms : LegalModel.EnumerationMapping jointOfficeUsageModes :=
  { entries := [
      ("利用国家工作人员的职务便利", [.soleStateFunctionaryOffice]),
      ("利用公司、企业或者其他单位人员的职务便利", [.soleNonStateUnitStaffOffice]),
      ("分别利用各自的职务便利", [.bothStateAndNonStateOffices])] }

/-- 职务侵占与贪污之间的定罪路由结果。 -/
@[legal_model, legal_non_action] inductive EmbezzlementChargeRoute where
  | art271CorporateEmbezzlement
  | art382Graft
  deriving DecidableEq, Repr

@[legal_model] def embezzlementChargeRoutes : LegalModel (List EmbezzlementChargeRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_15" "最高人民法院关于审理贪污、职务侵占案件如何认定共同犯罪几个问题的解释",
        "2000-07-08", 1, "1"⟩,
        "行为人与国家工作人员勾结，利用国家工作人员的职务便利，共同侵吞、窃取、骗取或者以其他手段非法占有公共财物的，以贪污罪共犯论处。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_15" "最高人民法院关于审理贪污、职务侵占案件如何认定共同犯罪几个问题的解释",
          "2000-07-08", 2, "1"⟩,
        "行为人与公司、企业或者其他单位的人员勾结，利用公司、企业或者其他单位人员的职务便利，共同将该单位财物非法占为己有，数额较大的，以职务侵占罪共犯论处。"⟩,
        .relatedProvision, "按职务侵占罪定罪路由。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 271 "2"
        "国有公司、企业或者其他国有单位中从事公务的人员和国有公司、企业或者其他国有单位委派到非国有公司、企业以及其他单位从事公务的人员有前款行为的，依照本法第三百八十二条、第三百八十三条的规定定罪处罚。",
        .relatedProvision, "刑法第271条第2款国有公务及委派从事公务人员转致第382、383条贪污罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "职务便利侵占单位或公共财物案件在职务侵占罪（第271条第1款）与贪污罪（第271条第2款转第382、383条）之间二元分流。"
     scopeNote := "路由确定罪名归属后，具体追诉数额与刑档分别按对应罪名的生效标准核定。" },
   [.art271CorporateEmbezzlement, .art382Graft]⟩

@[legal_model] def embezzlementChargeRouteTerms :
    LegalModel.EnumerationMapping embezzlementChargeRoutes :=
  { entries := [
      ("以职务侵占罪共犯论处", [.art271CorporateEmbezzlement]),
      ("以贪污罪共犯论处", [.art382Graft])] }

/-- 《法释〔2000〕15号》第1至3条共同犯罪归责事实。 -/
@[legal_model] structure JointEmbezzlementFacts where
  collusionAndUnlawfulAppropriation : FactStatus
  officeUsage : Option JointOfficeUsageMode
  principalOffenderIsStateFunctionary : FactStatus

/-- 《法释〔2000〕15号》第1至3条共同犯罪罪名归属模型：
- 仅利用非国家工作人员职务便利 → 职务侵占罪（第2条）；
- 仅利用国家工作人员职务便利 → 贪污罪（第1条）；
- 分别利用各自职务便利 → 按照主犯的犯罪性质定罪（第3条；主犯身份未查明或难分主从时返回 `none` 待核）。 -/
@[legal_model] def art271JointChargeAttribution :
    LegalModel (JointEmbezzlementFacts → Option EmbezzlementChargeRoute) :=
  ⟨{ source := jointOfficeUsageModes.reading.source
     supporting := jointOfficeUsageModes.reading.supporting ++ [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 382 "1"
        "国家工作人员利用职务上的便利，侵吞、窃取、骗取或者以其他手段非法占有公共财物的，是贪污罪。",
        .relatedProvision, "贪污罪主法定义。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 382 "3"
        "与前两款所列人员勾结，伙同贪污的，以共犯论处。",
        .relatedProvision, "刑法第382条第3款伙同贪污共犯规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "单一职务便利情形直接依被利用职务的身份定性，不受主从犯身份左右；双方分别利用各自职务便利时，严格依主犯是否系国家工作人员决定全案定贪污罪抑或职务侵占罪。"
     scopeNote := "混合利用各自职务便利但主从犯地位尚未查清（principalOffenderIsStateFunctionary = .undetermined）时保持返回 none。"
     externalFacts := ["共同犯罪勾结及非法占有事实、实际利用的职务便利范围、混合职务便利下的主犯身份认定。"] },
   fun f =>
     if f.collusionAndUnlawfulAppropriation = .established then
       match f.officeUsage with
       | none => none
       | some .soleNonStateUnitStaffOffice => some .art271CorporateEmbezzlement
       | some .soleStateFunctionaryOffice => some .art382Graft
       | some .bothStateAndNonStateOffices =>
         match f.principalOffenderIsStateFunctionary with
         | .established => some .art382Graft
         | .negated => some .art271CorporateEmbezzlement
         | .undetermined => none
     else none⟩

/-- 第271条第1款司法解释纯数额类别随生效日期（`YYYYMMDD`）与涉案金额（分，`1 元 = 100 分`）的映射（独立于母法法定刑版本）：
- `dateYmd < 20160418`：不在本模型窗口内，返回 `none`；
- `20160418 ≤ dateYmd < 20260501`（《法释〔2016〕9号》第11条第1款结合第1、2、20条）：
  - 数额较大起点 = 贪污罪3万元 × 2 = `6_000_000` 分（6万元）；
  - 数额巨大起点 = 贪污罪20万元 × 5 = `100_000_000` 分（100万元）；
  - 2016年解释未为“数额特别巨大”规定倍数标准，纯数额类别在该区间最高停于 `.huge`；
- `20260501 ≤ dateYmd`（《贪污贿赂解释（二）》第8条、第24条，自 2026-05-01 起 1:1 参照贪污罪定罪量刑标准执行）：
  - 数额较大：`3_000_000 ≤ amountFen < 20_000_000`（3万元以上不满20万元）；
  - 数额巨大：`20_000_000 ≤ amountFen < 300_000_000`（20万元以上不满300万元）；
  - 数额特别巨大：`300_000_000 ≤ amountFen`（300万元以上）。 -/
@[legal_model] def art271AmountCategoryAtDate :
    LegalModel (Nat → Nat → Option Art271AmountCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2026_graft_ii" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释（二）",
        "2026-05-01", 8, "1"⟩,
        "刑法第一百六十三条规定的非国家工作人员受贿罪、第一百六十四条规定的对非国家工作人员行贿罪、第二百七十一条规定的职务侵占罪、第二百七十二条规定的挪用资金罪定罪量刑标准分别参照受贿罪、行贿罪（单位行贿罪）、贪污罪、挪用公款罪定罪量刑标准执行。在决定是否追究刑事责任和量刑时，应综合考虑犯罪的性质和情节，准确评估社会危害性，确保罪责刑相适应。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2026_graft_ii" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释（二）",
          "2026-05-01", 24, "1"⟩,
        "本解释自2026年5月1日起施行。最高人民法院、最高人民检察院此前发布的司法解释与本解释不一致的，以本解释为准。"⟩,
        .authoritativeInterpretation, "2026年5月1日新旧解释切换施行日及冲突替代规则。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 11, "1"⟩,
        "刑法第一百六十三条规定的非国家工作人员受贿罪、第二百七十一条规定的职务侵占罪中的“数额较大”“数额巨大”的数额起点，按照本解释关于受贿罪、贪污罪相对应的数额标准规定的二倍、五倍执行。"⟩,
        .authoritativeInterpretation, "2016-04-18至2026-04-30期间执行的2倍（6万元）、5倍（100万元）数额标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 1, "1"⟩,
        "贪污或者受贿数额在三万元以上不满二十万元的，应当认定为刑法第三百八十三条第一款规定的“数额较大”，依法判处三年以下有期徒刑或者拘役，并处罚金。"⟩,
        .authoritativeInterpretation, "贪污罪数额较大基准3万元（3,000,000分）。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 2, "1"⟩,
        "贪污或者受贿数额在二十万元以上不满三百万元的，应当认定为刑法第三百八十三条第一款规定的“数额巨大”，依法判处三年以上十年以下有期徒刑，并处罚金或者没收财产。"⟩,
        .authoritativeInterpretation, "贪污罪数额巨大基准20万元（20,000,000分）。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 3, "1"⟩,
        "贪污或者受贿数额在三百万元以上的，应当认定为刑法第三百八十三条第一款规定的“数额特别巨大”，依法判处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。"⟩,
        .authoritativeInterpretation, "贪污罪数额特别巨大基准300万元（300,000,000分），2026-05-01起由职务侵占罪1:1参照执行。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 20, "1"⟩,
        "本解释自2016年4月18日起施行。最高人民法院、最高人民检察院此前发布的司法解释与本解释不一致的，以本解释为准。"⟩,
        .authoritativeInterpretation, "2016年解释起始施行日（2016-04-18）。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "2016-04-18至2026-04-30按6万元、100万元认定数额较大、数额巨大两档类别；2026-05-01起按3万元、20万元、300万元1:1对齐贪污罪三档数额类别。"
     scopeNote := "本函数仅输出司法解释数额类别，不绑定具体母法法定刑版本；早于20160418的历史标准不在本模型窗口内，返回none；跨新旧规范施行日的溯及力从旧兼从轻适用基准日由刑法第12条另定后输入 dateYmd。"
     assumptions := ["金额以人民币分（1元=100分）计，日期以YYYYMMDD八位整数计。"]
     externalFacts := ["适用司法解释的基准日期（YYYYMMDD）与依法核定的职务侵占数额（分）。"] },
   fun dateYmd amountFen =>
     if dateYmd < 20160418 then none
     else if dateYmd < 20260501 then
       if amountFen < 6_000_000 then none
       else if amountFen < 100_000_000 then some .relativelyLarge
       else some .huge
     else
       if amountFen < 3_000_000 then none
       else if amountFen < 20_000_000 then some .relativelyLarge
       else if amountFen < 300_000_000 then some .huge
       else some .especiallyHuge⟩

/-- 第271条第1款按适用基准日分派母法法定刑版本：
- `dateYmd < 20210301`（《刑法修正案（十一）》施行前，适用1997版旧法）：数额较大→五年以下有期徒刑或者拘役（无强制罚金），数额巨大→五年以上有期徒刑、可以并处没收财产（无强制罚金），旧法无“数额特别巨大”档返回 `none`；
- `20210301 ≤ dateYmd`（《刑法修正案（十一）》第29项、第48项自2021-03-01起施行）：三档分别对应三年以下或拘役并处罚金、三至十年并处罚金、十年以上或无期徒刑并处罚金。 -/
@[legal_model] def art271PenaltyForEdition :
    LegalModel (Nat → Art271AmountCategory → Option Art271Tier) :=
  ⟨{ source := art271Tiers.reading.source
     supporting := art271Tiers.reading.supporting ++ [
       ⟨art271PreAmendmentXITiers.reading.source, .historicalText,
        "2021-03-01修正前1997版第271条第1款两档法定刑（五年以下或拘役；五年以上可并处没收财产，无强制并处罚金）。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "以2021-03-01为《刑法修正案（十一）》施行分界点，将同一数额类别严格映射至对应生效母法版本的法定刑幅度，杜绝在2021-03-01前输出修正后三年以下并处罚金等新法刑档。"
     scopeNote := "跨2021-03-01案件的从旧兼从轻择法结果由刑法第12条在外部确定适用基准日后输入 dateYmd。"
     assumptions := ["日期以YYYYMMDD八位整数计，20210301对应《刑法修正案（十一）》施行首日2021年3月1日。"] },
   fun dateYmd category =>
     if dateYmd < 20210301 then
       match category with
       | .relativelyLarge => some .preAmendmentXIUpToFiveYearsOrDetention
       | .huge => some .preAmendmentXIFiveYearsOrMoreOptionalConfiscation
       | .especiallyHuge => none
     else
       match category with
       | .relativelyLarge => some .upToThreeYearsOrDetentionAndFine
       | .huge => some .threeToTenYearsAndFine
       | .especiallyHuge => some .tenYearsUpOrLifeAndFine⟩

/-- 第271条第1款将司法解释数额类别与生效母法法定刑版本分层组合后的档位映射：
- `20160418 ≤ dateYmd < 20210301`：2016年解释数额类别（6万元／100万元）× 1997版旧法法定刑（五年以下或拘役／五年以上可并处没收财产，均无强制并处罚金）；
- `20210301 ≤ dateYmd < 20260501`：2016年解释数额类别（6万元／100万元）× 修正案（十一）法定刑（三年以下或拘役并处罚金／三至十年并处罚金）；
- `20260501 ≤ dateYmd`：2026年解释（二）数额类别（3万元／20万元／300万元）× 修正案（十一）三档并处罚金法定刑。 -/
@[legal_model] def art271AmountTierAtDate : LegalModel (Nat → Nat → Option Art271Tier) :=
  ⟨{ source := art271AmountCategoryAtDate.reading.source
     supporting := [
       ⟨art271PreAmendmentXITiers.reading.source, .historicalText, "2021-03-01前适用之1997版第271条第1款法定刑。"⟩,
       ⟨art271Tiers.reading.source, .relatedProvision, "2021-03-01起适用之修正后第271条第1款三档并处罚金法定刑。"⟩] ++
       art271Tiers.reading.supporting
     methods := [.literal, .systematic, .historical]
     conclusion := "先由 art271AmountCategoryAtDate 确定司法解释数额类别，再由 art271PenaltyForEdition 按2021-03-01前后母法版本映射对应法定刑档位。"
     scopeNote := "2016-04-18前历史标准返回none；2016-04-18至2021-02-28不输出修正案（十一）法定刑或强制并处罚金；跨期从旧兼从轻基准日由外部按刑法第12条确定。"
     assumptions := ["金额以人民币分（1元=100分）计，日期以YYYYMMDD八位整数计。"]
     externalFacts := ["适用基准日期（YYYYMMDD）与依法核定的职务侵占数额（分）。"] },
   fun dateYmd amountFen =>
     (art271AmountCategoryAtDate.expected dateYmd amountFen).bind
       (art271PenaltyForEdition.expected dateYmd)⟩

/-- 第271条单人／本条主体案件事实。 -/
@[legal_model] structure Art271Facts where
  isUnitStaff : FactStatus
  isStatePublicServiceOrSeconded : FactStatus
  usedOfficeConvenience : FactStatus
  unlawfullyAppropriatedUnitProperty : FactStatus
  dateYmd : Nat
  amountFen : Nat

/-- 第271条第1款与第2款综合定罪分流及刑档判定：
- 具有国有单位从事公务或国有委派从事公务身份（第2款）且实施职务侵吞行为的，分流至 `art382Graft`（具体刑档转依第383条核定，第271条刑档返回 `none`）；
- 非公务单位工作人员（第1款）按 `art271AmountTierAtDate` 核定是否达数额较大及具体三档法定刑（早于 `20160418` 窗口返回 `.undetermined`）。 -/
@[legal_model] def art271Evaluation :
    LegalModel (Art271Facts → FactStatus × Option EmbezzlementChargeRoute × Option Art271Tier) :=
  ⟨{ source := art271Tiers.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 271 "2"
        "国有公司、企业或者其他国有单位中从事公务的人员和国有公司、企业或者其他国有单位委派到非国有公司、企业以及其他单位从事公务的人员有前款行为的，依照本法第三百八十二条、第三百八十三条的规定定罪处罚。",
        .relatedProvision, "第271条第2款国有从事公务及委派从事公务人员转致贪污罪。"⟩,
       ⟨art271AmountTierAtDate.reading.source, .authoritativeInterpretation, "职务侵占罪数额标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "先依是否属国有从事公务或国有委派从事公务人员分流第2款贪污罪与第1款职务侵占罪；属第1款主体时按适用日期的司法解释数额标准定罪选档。"
     scopeNote := "第2款转致第382、383条时，贪污罪含‘1万元至3万元＋其他较重情节’等非纯数额入罪通道及死刑／终身监禁规则，故在本条模型仅输出贪污路由而不套用第271条刑档。"
     externalFacts := ["单位工作人员及是否从事公务身份、利用职务便利非法占有本单位财物事实、适用基准日期与涉案金额。"] },
   fun f =>
     let core := FactStatus.all [
       f.isUnitStaff,
       f.usedOfficeConvenience,
       f.unlawfullyAppropriatedUnitProperty]
     match core with
     | .negated => (.negated, none, none)
     | .undetermined => (.undetermined, none, none)
     | .established =>
       match f.isStatePublicServiceOrSeconded with
       | .undetermined => (.undetermined, none, none)
       | .established =>
         if f.dateYmd < 20160418 then (.undetermined, none, none)
         else if 3_000_000 ≤ f.amountFen then (.established, some .art382Graft, none)
         else (.undetermined, none, none)
       | .negated =>
         if f.dateYmd < 20160418 then (.undetermined, none, none)
         else
           match art271AmountTierAtDate.expected f.dateYmd f.amountFen with
           | some tier => (.established, some .art271CorporateEmbezzlement, some tier)
           | none => (.negated, none, none)⟩

/-- 第271条修正前后全部五档法定刑整月数上下限、无期徒刑可用性、强制并处罚金属性及 ±1 月边界核验。 -/
theorem art271FixedTermBounds_edges :
    art271FixedTermBoundsAndLife.expected .preAmendmentXIUpToFiveYearsOrDetention = ((0, 60), false) ∧
    art271FixedTermBoundsAndLife.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation = ((60, 180), false) ∧
    art271FixedTermBoundsAndLife.expected .upToThreeYearsOrDetentionAndFine = ((0, 36), false) ∧
    art271FixedTermBoundsAndLife.expected .threeToTenYearsAndFine = ((36, 120), false) ∧
    art271FixedTermBoundsAndLife.expected .tenYearsUpOrLifeAndFine = ((120, 180), true) ∧
    art271RequiresConcurrentFine.expected .preAmendmentXIUpToFiveYearsOrDetention = false ∧
    art271RequiresConcurrentFine.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation = false ∧
    art271RequiresConcurrentFine.expected .upToThreeYearsOrDetentionAndFine = true ∧
    art271RequiresConcurrentFine.expected .threeToTenYearsAndFine = true ∧
    art271RequiresConcurrentFine.expected .tenYearsUpOrLifeAndFine = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .preAmendmentXIUpToFiveYearsOrDetention).1 0 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .preAmendmentXIUpToFiveYearsOrDetention).1 60 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .preAmendmentXIUpToFiveYearsOrDetention).1 61 = false ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation).1 59 = false ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation).1 60 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation).1 180 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation).1 181 = false ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .upToThreeYearsOrDetentionAndFine).1 0 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .upToThreeYearsOrDetentionAndFine).1 36 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .upToThreeYearsOrDetentionAndFine).1 37 = false ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .threeToTenYearsAndFine).1 35 = false ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .threeToTenYearsAndFine).1 36 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .threeToTenYearsAndFine).1 120 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .threeToTenYearsAndFine).1 121 = false ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .tenYearsUpOrLifeAndFine).1 119 = false ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .tenYearsUpOrLifeAndFine).1 120 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .tenYearsUpOrLifeAndFine).1 180 = true ∧
    withinMonthBounds.expected (art271FixedTermBoundsAndLife.expected .tenYearsUpOrLifeAndFine).1 181 = false := by
  decide

/-- 《法释〔2000〕15号》第1至3条贪污与职务侵占共同犯罪罪名归属完整充要刻画定理。 -/
theorem art271JointChargeAttribution_iff (f : JointEmbezzlementFacts) :
    (art271JointChargeAttribution.expected f = some .art271CorporateEmbezzlement ↔
      f.collusionAndUnlawfulAppropriation = .established ∧
      (f.officeUsage = some .soleNonStateUnitStaffOffice ∨
       (f.officeUsage = some .bothStateAndNonStateOffices ∧
        f.principalOffenderIsStateFunctionary = .negated))) ∧
    (art271JointChargeAttribution.expected f = some .art382Graft ↔
      f.collusionAndUnlawfulAppropriation = .established ∧
      (f.officeUsage = some .soleStateFunctionaryOffice ∨
       (f.officeUsage = some .bothStateAndNonStateOffices ∧
        f.principalOffenderIsStateFunctionary = .established))) := by
  constructor <;>
  · cases hCol : f.collusionAndUnlawfulAppropriation <;>
      cases hOff : f.officeUsage with
      | none => simp [art271JointChargeAttribution, hCol, hOff]
      | some mode =>
        cases mode <;>
          cases hPrin : f.principalOffenderIsStateFunctionary <;>
          simp [art271JointChargeAttribution, hCol, hOff, hPrin]

/-- 《法释〔2000〕15号》单一便利主犯无关性与混合便利主犯决定性对比定理：
1. 单一利用国家工作人员职务便利（第1条）或单一利用非国家工作人员职务便利（第2条）时，无论主犯是否具有国家工作人员身份，定性恒固定；
2. 双方分别利用各自职务便利（第3条）时，主犯身份切换直接翻转全案罪名（`art382Graft` ↔ `art271CorporateEmbezzlement`），主犯身份未决或未勾结占有时失败关闭返回 `none`。 -/
theorem art271_joint_principal_pivot_and_fail_closed (s : FactStatus) :
    art271JointChargeAttribution.expected
      ⟨.established, some .soleStateFunctionaryOffice, s⟩ = some .art382Graft ∧
    art271JointChargeAttribution.expected
      ⟨.established, some .soleNonStateUnitStaffOffice, s⟩ = some .art271CorporateEmbezzlement ∧
    art271JointChargeAttribution.expected
      ⟨.established, some .bothStateAndNonStateOffices, .established⟩ = some .art382Graft ∧
    art271JointChargeAttribution.expected
      ⟨.established, some .bothStateAndNonStateOffices, .negated⟩ = some .art271CorporateEmbezzlement ∧
    art271JointChargeAttribution.expected
      ⟨.established, some .bothStateAndNonStateOffices, .undetermined⟩ = none ∧
    art271JointChargeAttribution.expected
      ⟨.established, none, .established⟩ = none ∧
    art271JointChargeAttribution.expected
      ⟨.negated, some .soleStateFunctionaryOffice, .established⟩ = none := by
  cases s <;> decide

/-- 第271条司法解释数额类别（`art271AmountCategoryAtDate`）与三阶段母法法定刑映射（`art271AmountTierAtDate`）在
`2016-04-18`、`2021-03-01`（《刑法修正案（十一）》）与 `2026-05-01`（《贪污贿赂解释（二）》）下的完整充要条件。 -/
theorem art271_temporal_regime_iff (dateYmd amountFen : Nat) :
    (art271AmountCategoryAtDate.expected dateYmd amountFen = some .relativelyLarge ↔
      (20160418 ≤ dateYmd ∧ dateYmd < 20260501 ∧
        6_000_000 ≤ amountFen ∧ amountFen < 100_000_000) ∨
      (20260501 ≤ dateYmd ∧
        3_000_000 ≤ amountFen ∧ amountFen < 20_000_000)) ∧
    (art271AmountCategoryAtDate.expected dateYmd amountFen = some .huge ↔
      (20160418 ≤ dateYmd ∧ dateYmd < 20260501 ∧ 100_000_000 ≤ amountFen) ∨
      (20260501 ≤ dateYmd ∧ 20_000_000 ≤ amountFen ∧ amountFen < 300_000_000)) ∧
    (art271AmountCategoryAtDate.expected dateYmd amountFen = some .especiallyHuge ↔
      20260501 ≤ dateYmd ∧ 300_000_000 ≤ amountFen) ∧
    (art271AmountTierAtDate.expected dateYmd amountFen =
        some .preAmendmentXIUpToFiveYearsOrDetention ↔
      20160418 ≤ dateYmd ∧ dateYmd < 20210301 ∧
      6_000_000 ≤ amountFen ∧ amountFen < 100_000_000) ∧
    (art271AmountTierAtDate.expected dateYmd amountFen =
        some .preAmendmentXIFiveYearsOrMoreOptionalConfiscation ↔
      20160418 ≤ dateYmd ∧ dateYmd < 20210301 ∧
      100_000_000 ≤ amountFen) ∧
    (art271AmountTierAtDate.expected dateYmd amountFen =
        some .upToThreeYearsOrDetentionAndFine ↔
      (20210301 ≤ dateYmd ∧ dateYmd < 20260501 ∧
        6_000_000 ≤ amountFen ∧ amountFen < 100_000_000) ∨
      (20260501 ≤ dateYmd ∧
        3_000_000 ≤ amountFen ∧ amountFen < 20_000_000)) ∧
    (art271AmountTierAtDate.expected dateYmd amountFen =
        some .threeToTenYearsAndFine ↔
      (20210301 ≤ dateYmd ∧ dateYmd < 20260501 ∧ 100_000_000 ≤ amountFen) ∨
      (20260501 ≤ dateYmd ∧ 20_000_000 ≤ amountFen ∧ amountFen < 300_000_000)) ∧
    (art271AmountTierAtDate.expected dateYmd amountFen =
        some .tenYearsUpOrLifeAndFine ↔
      20260501 ≤ dateYmd ∧ 300_000_000 ≤ amountFen) := by
  unfold art271AmountTierAtDate art271AmountCategoryAtDate art271PenaltyForEdition
  dsimp only
  split
  · simp; omega
  · split
    · split
      · simp; omega
      · split
        · split <;> (simp; omega)
        · split <;> (simp; omega)
    · split
      · simp; omega
      · split
        · split <;> (simp; omega)
        · split
          · split <;> (simp; omega)
          · split <;> (simp; omega)

/-- 第271条《刑法修正案（十一）》（`2021-03-01` 施行）版本分界全称定理与 `20210228` vs. `20210301` 回归核验：
1. 对任意 `dateYmd < 20210301` 与任意金额，旧法输出的法定刑档位绝不强制并处罚金（`art271RequiresConcurrentFine = false`），且旧法无“数额特别巨大”档（`art271PenaltyForEdition dateYmd .especiallyHuge = none`）；
2. 对任意 `20210301 ≤ dateYmd` 与任意金额，修正法输出的法定刑档位一律强制并处罚金（`art271RequiresConcurrentFine = true`）；
3. 相同 6 万元（`6_000_000` 分）在 `20200601`／`20210228` 与 `20210301` 均属“数额较大”，但旧版返回五年以下有期徒刑或者拘役（上限 60 个月、无强制并处罚金），新版返回三年以下有期徒刑或者拘役并处罚金（上限 36 个月、强制并处罚金）；
4. 相同 100 万元（`100_000_000` 分）在 `20210228` 与 `20210301` 均属“数额巨大”，旧版返回五年以上有期徒刑、可以并处没收财产（60 至 180 个月、无强制并处罚金），新版返回三年以上十年以下有期徒刑并处罚金（36 至 120 个月、强制并处罚金）。 -/
theorem art271_amendmentXI_20210301_transition_and_no_old_mandatory_fine :
    (∀ dateYmd amountFen tier,
      dateYmd < 20210301 →
      art271AmountTierAtDate.expected dateYmd amountFen = some tier →
      art271RequiresConcurrentFine.expected tier = false) ∧
    (∀ dateYmd amountFen tier,
      20210301 ≤ dateYmd →
      art271AmountTierAtDate.expected dateYmd amountFen = some tier →
      art271RequiresConcurrentFine.expected tier = true) ∧
    (∀ dateYmd,
      dateYmd < 20210301 →
      art271PenaltyForEdition.expected dateYmd .especiallyHuge = none) ∧
    -- 6万元（数额较大）在 20200601 / 20210228 vs 20210301 回归对比
    art271AmountCategoryAtDate.expected 20210228 6_000_000 = some .relativelyLarge ∧
    art271AmountCategoryAtDate.expected 20210301 6_000_000 = some .relativelyLarge ∧
    art271AmountTierAtDate.expected 20200601 6_000_000 = some .preAmendmentXIUpToFiveYearsOrDetention ∧
    art271AmountTierAtDate.expected 20210228 6_000_000 = some .preAmendmentXIUpToFiveYearsOrDetention ∧
    art271AmountTierAtDate.expected 20210301 6_000_000 = some .upToThreeYearsOrDetentionAndFine ∧
    art271FixedTermBoundsAndLife.expected .preAmendmentXIUpToFiveYearsOrDetention = ((0, 60), false) ∧
    art271FixedTermBoundsAndLife.expected .upToThreeYearsOrDetentionAndFine = ((0, 36), false) ∧
    art271RequiresConcurrentFine.expected .preAmendmentXIUpToFiveYearsOrDetention = false ∧
    art271RequiresConcurrentFine.expected .upToThreeYearsOrDetentionAndFine = true ∧
    -- 100万元（数额巨大）在 20210228 vs 20210301 回归对比
    art271AmountCategoryAtDate.expected 20210228 100_000_000 = some .huge ∧
    art271AmountCategoryAtDate.expected 20210301 100_000_000 = some .huge ∧
    art271AmountTierAtDate.expected 20210228 100_000_000 = some .preAmendmentXIFiveYearsOrMoreOptionalConfiscation ∧
    art271AmountTierAtDate.expected 20210301 100_000_000 = some .threeToTenYearsAndFine ∧
    art271FixedTermBoundsAndLife.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation = ((60, 180), false) ∧
    art271FixedTermBoundsAndLife.expected .threeToTenYearsAndFine = ((36, 120), false) ∧
    art271RequiresConcurrentFine.expected .preAmendmentXIFiveYearsOrMoreOptionalConfiscation = false ∧
    art271RequiresConcurrentFine.expected .threeToTenYearsAndFine = true ∧
    -- 通过综合评价入口 art271Evaluation 验证同一非公务主体6万元在 20210228 与 20210301 的分流
    art271Evaluation.expected
      ⟨.established, .negated, .established, .established, 20210228, 6_000_000⟩ =
      (.established, some .art271CorporateEmbezzlement, some .preAmendmentXIUpToFiveYearsOrDetention) ∧
    art271Evaluation.expected
      ⟨.established, .negated, .established, .established, 20210301, 6_000_000⟩ =
      (.established, some .art271CorporateEmbezzlement, some .upToThreeYearsOrDetentionAndFine) := by
  refine ⟨?_, ?_, ?_, by decide⟩
  · intro dateYmd amountFen tier hLt hEq
    unfold art271AmountTierAtDate art271PenaltyForEdition at hEq
    dsimp only at hEq
    cases hCat : art271AmountCategoryAtDate.expected dateYmd amountFen with
    | none => simp [hCat] at hEq
    | some cat =>
      cases cat <;> simp [hCat, hLt] at hEq <;> subst hEq <;> rfl
  · intro dateYmd amountFen tier hGe hEq
    have hNotLt : ¬ dateYmd < 20210301 := by omega
    unfold art271AmountTierAtDate art271PenaltyForEdition at hEq
    dsimp only at hEq
    cases hCat : art271AmountCategoryAtDate.expected dateYmd amountFen with
    | none => simp [hCat] at hEq
    | some cat =>
      cases cat <;> simp [hCat, hNotLt] at hEq <;> subst hEq <;> rfl
  · intro dateYmd hLt
    simp [art271PenaltyForEdition, hLt]

/-- 第271条 `2016-04-18`、`2021-03-01` 与 `2026-04-30`／`2026-05-01` 跨日切换定理及全部数额／日期 ±1 边界核验：
1. `20160418` 施行首日 6 万元归入数额较大并适用修正前旧法（五年以下有期徒刑或者拘役，无强制并处罚金）；
2. `3_000_000` 分（3万元）在 `20260430` 未达6万元入罪门槛（`none`），在 `20260501` 满足“数额较大”（3年以下并处罚金档）；
3. `20_000_000` 分（20万元）在 `20260430` 处于修正后基础档（不满100万元，3年以下并处罚金），在 `20260501` 升入“数额巨大”（3至10年并处罚金档）；
4. `300_000_000` 分（300万元）在 `20260430` 仍停于《法释〔2016〕9号》第11条第1款第二档，在 `20260501` 正式触发《刑法修正案（十一）》新增的“数额特别巨大”（10年以上或无期徒刑并处罚金档）。 -/
theorem art271_temporal_transition_20260430_vs_20260501 :
    -- 2016-04-18 施行日 ±1 天边界（修正前1997版旧法）
    art271AmountTierAtDate.expected 20160417 6_000_000 = none ∧
    art271AmountTierAtDate.expected 20160418 5_999_999 = none ∧
    art271AmountTierAtDate.expected 20160418 6_000_000 = some .preAmendmentXIUpToFiveYearsOrDetention ∧
    art271AmountTierAtDate.expected 20160418 99_999_999 = some .preAmendmentXIUpToFiveYearsOrDetention ∧
    art271AmountTierAtDate.expected 20160418 100_000_000 = some .preAmendmentXIFiveYearsOrMoreOptionalConfiscation ∧
    -- 20260430（法释〔2016〕9号最后一日，适用修正案（十一）母法）各分界点 ±1 分
    art271AmountTierAtDate.expected 20260430 3_000_000 = none ∧
    art271AmountTierAtDate.expected 20260430 5_999_999 = none ∧
    art271AmountTierAtDate.expected 20260430 6_000_000 = some .upToThreeYearsOrDetentionAndFine ∧
    art271AmountTierAtDate.expected 20260430 20_000_000 = some .upToThreeYearsOrDetentionAndFine ∧
    art271AmountTierAtDate.expected 20260430 99_999_999 = some .upToThreeYearsOrDetentionAndFine ∧
    art271AmountTierAtDate.expected 20260430 100_000_000 = some .threeToTenYearsAndFine ∧
    art271AmountTierAtDate.expected 20260430 300_000_000 = some .threeToTenYearsAndFine ∧
    -- 20260501（贪污贿赂解释（二）施行首日）1:1 对齐各分界点 ±1 分
    art271AmountTierAtDate.expected 20260501 2_999_999 = none ∧
    art271AmountTierAtDate.expected 20260501 3_000_000 = some .upToThreeYearsOrDetentionAndFine ∧
    art271AmountTierAtDate.expected 20260501 19_999_999 = some .upToThreeYearsOrDetentionAndFine ∧
    art271AmountTierAtDate.expected 20260501 20_000_000 = some .threeToTenYearsAndFine ∧
    art271AmountTierAtDate.expected 20260501 299_999_999 = some .threeToTenYearsAndFine ∧
    art271AmountTierAtDate.expected 20260501 300_000_000 = some .tenYearsUpOrLifeAndFine := by
  decide

/-- 第271条第1款非公务人员定罪选档与第2款国有公务／委派从事公务人员转致贪污罪充要刻画定理。 -/
theorem art271Evaluation_state_redirect_and_conviction_iff
    (f : Art271Facts) (tier : Art271Tier) :
    (art271Evaluation.expected f =
        (.established, some .art271CorporateEmbezzlement, some tier) ↔
      f.isUnitStaff = .established ∧
      f.usedOfficeConvenience = .established ∧
      f.unlawfullyAppropriatedUnitProperty = .established ∧
      f.isStatePublicServiceOrSeconded = .negated ∧
      20160418 ≤ f.dateYmd ∧
      art271AmountTierAtDate.expected f.dateYmd f.amountFen = some tier) ∧
    (art271Evaluation.expected f = (.established, some .art382Graft, none) ↔
      f.isUnitStaff = .established ∧
      f.usedOfficeConvenience = .established ∧
      f.unlawfullyAppropriatedUnitProperty = .established ∧
      f.isStatePublicServiceOrSeconded = .established ∧
      20160418 ≤ f.dateYmd ∧
      3_000_000 ≤ f.amountFen) := by
  rcases f with ⟨staff, state, off, app, dateYmd, amountFen⟩
  unfold art271Evaluation
  dsimp only
  cases staff <;> cases off <;> cases app
  all_goals try (simp [FactStatus.all, FactStatus.and]; done)
  cases state
  · by_cases hDate : dateYmd < 20160418
    · simp [FactStatus.all, FactStatus.and, hDate]; omega
    · have hGe : 20160418 ≤ dateYmd := by omega
      by_cases hAmt : 3_000_000 ≤ amountFen <;>
        simp [FactStatus.all, FactStatus.and, hDate, hGe, hAmt]
  · by_cases hDate : dateYmd < 20160418
    · simp [FactStatus.all, FactStatus.and, hDate]; omega
    · have hGe : 20160418 ≤ dateYmd := by omega
      cases art271AmountTierAtDate.expected dateYmd amountFen <;>
        simp [FactStatus.all, FactStatus.and, hDate, hGe]
  · simp [FactStatus.all, FactStatus.and]

/-! ## 三、第272条：挪用资金罪双版本法定刑、三类行为通道、2016→2021→2026 分层切换与提起公诉前退还从宽门禁 -/

/-- 第272条第1款司法解释认定的三档数额类别（独立于母法法定刑版本）。 -/
@[legal_model, legal_non_action] inductive Art272AmountCategory where
  | relativelyLarge
  | huge
  | especiallyHuge
  deriving DecidableEq, Repr

@[legal_model] def art272AmountCategories : LegalModel (List Art272AmountCategory) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 272 "1"
        "公司、企业或者其他单位的工作人员，利用职务上的便利，挪用本单位资金归个人使用或者借贷给他人，数额较大、超过三个月未还的，或者虽未超过三个月，但数额较大、进行营利活动的，或者进行非法活动的，处三年以下有期徒刑或者拘役；挪用本单位资金数额巨大的，处三年以上七年以下有期徒刑；数额特别巨大的，处七年以上有期徒刑。"
     methods := [.literal]
     conclusion := "第272条第1款数额阶梯分为数额较大、数额巨大、数额特别巨大三类，其中数额特别巨大由《刑法修正案（十一）》自2021-03-01起增设。"
     scopeNote := "仅表征司法解释所认定的数额类别，本身不预置修正前或修正后的具体法定刑幅度。" },
   [.relativelyLarge, .huge, .especiallyHuge]⟩

@[legal_model] def art272AmountCategoryTerms :
    LegalModel.EnumerationMapping art272AmountCategories :=
  { entries := [
      ("数额较大", [.relativelyLarge]),
      ("数额巨大", [.huge]),
      ("数额特别巨大", [.especiallyHuge])] }

/-- 第272条第1款明列的三类挪用资金入罪行为通道。 -/
@[legal_model, legal_non_action] inductive Art272UsagePathway where
  | overdueThreeMonths
  | forProfitActivity
  | illegalActivity
  deriving DecidableEq, Repr

@[legal_model] def art272UsagePathways : LegalModel (List Art272UsagePathway) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 272 "1"
        "公司、企业或者其他单位的工作人员，利用职务上的便利，挪用本单位资金归个人使用或者借贷给他人，数额较大、超过三个月未还的，或者虽未超过三个月，但数额较大、进行营利活动的，或者进行非法活动的，处三年以下有期徒刑或者拘役；挪用本单位资金数额巨大的，处三年以上七年以下有期徒刑；数额特别巨大的，处七年以上有期徒刑。"
     methods := [.literal, .systematic]
     conclusion := "挪用本单位资金分设超过三个月未还（须数额较大）、进行营利活动（须数额较大，不限三个月）与进行非法活动（不限三个月，适用较低数额起点）三类入罪通道。"
     scopeNote := "挪用资金归本人或其他自然人使用，或以个人名义借给其他自然人和单位，均属归个人使用或者借贷给他人。" },
   [.overdueThreeMonths, .forProfitActivity, .illegalActivity]⟩

@[legal_model] def art272UsagePathwayTerms : LegalModel.EnumerationMapping art272UsagePathways :=
  { entries := [
      ("超过三个月未还", [.overdueThreeMonths]),
      ("进行营利活动", [.forProfitActivity]),
      ("进行非法活动", [.illegalActivity])] }

/-- 第272条第1款《刑法修正案（十一）》修正前（1997版，2021-03-01前适用）与修正后（2021-03-01起适用）的全部自由刑档位（均无罚金）。 -/
@[legal_model, legal_non_action] inductive Art272Tier where
  | upToThreeYearsOrDetention
  | preAmendmentXIThreeToTenYears
  | threeToSevenYears
  | sevenYearsOrMore
  deriving DecidableEq, Repr

/-- 《刑法修正案（十一）》修正前第272条第1款（1997年修订版，适用至2021-02-28）两档自由刑（无罚金）。 -/
@[legal_model] def art272PreAmendmentXITiers : LegalModel (List Art272Tier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "1997-10-01"⟩ 272 "1"
        "公司、企业或者其他单位的工作人员，利用职务上的便利，挪用本单位资金归个人使用或者借贷给他人，数额较大、超过三个月未还的，或者虽未超过三个月，但数额较大、进行营利活动的，或者进行非法活动的，处三年以下有期徒刑或者拘役；挪用本单位资金数额巨大的，或者数额较大不退还的，处三年以上十年以下有期徒刑。"
     methods := [.literal, .historical]
     conclusion := "2021-03-01修正前，挪用资金罪仅设三年以下有期徒刑或者拘役（数额较大）、三年以上十年以下有期徒刑（数额巨大或数额较大不退还）两档自由刑，无罚金刑。"
     scopeNote := "纯数额模型聚焦于数额较大与数额巨大分档；修正前旧法中‘数额较大不退还’亦处三年以上十年以下有期徒刑，须结合退还事实另核。" },
   [.upToThreeYearsOrDetention, .preAmendmentXIThreeToTenYears]⟩

@[legal_model] def art272PreAmendmentXITierTerms :
    LegalModel.EnumerationMapping art272PreAmendmentXITiers :=
  { entries := [
      ("处三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetention]),
      ("处三年以上十年以下有期徒刑", [.preAmendmentXIThreeToTenYears])] }

/-- 《刑法修正案（十一）》修正后第272条第1款（自2021-03-01起施行）三档自由刑（无并处或单处罚金规定）。 -/
@[legal_model] def art272Tiers : LegalModel (List Art272Tier) :=
  ⟨{ source := art272UsagePathways.reading.source
     supporting := [
       ⟨⟨⟨.pending "criminal_amendment_11" "中华人民共和国刑法修正案（十一）",
          "2021-03-01", 30, "1"⟩,
        "三十、将刑法第二百七十二条修改为：“公司、企业或者其他单位的工作人员，利用职务上的便利，挪用本单位资金归个人使用或者借贷给他人，数额较大、超过三个月未还的，或者虽未超过三个月，但数额较大、进行营利活动的，或者进行非法活动的，处三年以下有期徒刑或者拘役；挪用本单位资金数额巨大的，处三年以上七年以下有期徒刑；数额特别巨大的，处七年以上有期徒刑。国有公司、企业或者其他国有单位中从事公务的人员和国有公司、企业或者其他国有单位委派到非国有公司、企业以及其他单位从事公务的人员有前款行为的，依照本法第三百八十四条的规定定罪处罚。有第一款行为，在提起公诉前将挪用的资金退还的，可以从轻或者减轻处罚。其中，犯罪较轻的，可以减轻或者免除处罚。”"⟩,
        .relatedProvision, "刑法修正案（十一）第30项确立挪用资金罪三档自由刑及第3款提起公诉前退还从宽条款。"⟩,
       ⟨⟨⟨.pending "criminal_amendment_11" "中华人民共和国刑法修正案（十一）",
          "2021-03-01", 48, "1"⟩,
        "四十八、本修正案自2021年3月1日起施行。"⟩,
        .relatedProvision, "刑法修正案（十一）施行日期2021-03-01。"⟩]
     methods := [.literal, .historical]
     conclusion := "自2021-03-01起，挪用资金罪分设三年以下有期徒刑或者拘役、三年以上七年以下有期徒刑、七年以上有期徒刑三档自由刑，条文未配置罚金刑。"
     scopeNote := "第三档‘处七年以上有期徒刑’不含无期徒刑，区别于第271条第1款第三档。" },
   [.upToThreeYearsOrDetention, .threeToSevenYears, .sevenYearsOrMore]⟩

@[legal_model] def art272TierTerms : LegalModel.EnumerationMapping art272Tiers :=
  { entries := [
      ("处三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetention]),
      ("处三年以上七年以下有期徒刑", [.threeToSevenYears]),
      ("处七年以上有期徒刑", [.sevenYearsOrMore])] }

/-- 第272条第1款修正前后各档自由刑整月数上下限：
0至36个月（三年以下）、修正前数额巨大36至120个月（三至十年）、修正后数额巨大36至84个月（三至七年）、修正后数额特别巨大84至180个月（七年以上，单罪有期徒刑上限15年=180个月）。 -/
@[legal_model] def art272MonthBounds : LegalModel (Art272Tier → Nat × Nat) :=
  ⟨{ source := art272UsagePathways.reading.source
     supporting := [
       ⟨art272PreAmendmentXITiers.reading.source, .historicalText, "1997版修正前数额巨大处三年以上十年以下有期徒刑（36至120个月）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "三年、七年、十年分界含本数。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "第一档为0至36个月，修正前数额巨大档为36至120个月，修正后数额巨大档为36至84个月，第三档单罪有期徒刑为84至180个月（含本数）。"
     scopeNote := "第三档上限180个月依刑法总则第45条单罪有期徒刑上限核定。"
     assumptions := ["1年=12个月；单罪有期徒刑最高15年（180个月）。"] },
   fun
   | .upToThreeYearsOrDetention => (0, 36)
   | .preAmendmentXIThreeToTenYears => (36, 120)
   | .threeToSevenYears => (36, 84)
   | .sevenYearsOrMore => (84, 180)⟩

/-- 第272条第1款与第2款的罪名分流枚举。 -/
@[legal_model, legal_non_action] inductive Art272SubjectRoute where
  | art272CorporateMisappropriation
  | art384PublicFundsRedirect
  deriving DecidableEq, Repr

@[legal_model] def art272SubjectRoutes : LegalModel (List Art272SubjectRoute) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 272 "2"
        "国有公司、企业或者其他国有单位中从事公务的人员和国有公司、企业或者其他国有单位委派到非国有公司、企业以及其他单位从事公务的人员有前款行为的，依照本法第三百八十四条的规定定罪处罚。"
     supporting := [⟨art272UsagePathways.reading.source, .relatedProvision, "第1款非公务单位工作人员挪用本单位资金规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "普通单位工作人员适用第272条第1款挪用资金罪；国有单位从事公务及国有委派从事公务人员转依第384条挪用公款罪定罪处罚。"
     scopeNote := "转入第384条后不再适用第272条第1款刑档及第3款专门针对‘有第一款行为’的退还从宽条款。" },
   [.art272CorporateMisappropriation, .art384PublicFundsRedirect]⟩

@[legal_model] def art272SubjectRouteTerms : LegalModel.EnumerationMapping art272SubjectRoutes :=
  { entries := [
      ("挪用本单位资金", [.art272CorporateMisappropriation]),
      ("依照本法第三百八十四条的规定定罪处罚", [.art384PublicFundsRedirect])] }

/-- 第272条各行为通道在 `2016-04-18` 与 `2026-05-01` 两套解释标准下的纯数额类别映射（独立于母法法定刑版本）：
- `20160418 ≤ dateYmd < 20260501`（《法释〔2016〕9号》第11条第2款结合第5、6条，按挪用公款罪“数额较大”“情节严重”“进行非法活动”标准的2倍执行）：
  - `illegalActivity`：6万元（`6_000_000` 分）入 `.relativelyLarge`，200万元（`200_000_000` 分）入 `.huge`；
  - `overdueThreeMonths` / `forProfitActivity`：10万元（`10_000_000` 分）入 `.relativelyLarge`，400万元（`400_000_000` 分）入 `.huge`；
- `20260501 ≤ dateYmd`（《贪污贿赂解释（二）》第8条、第24条，1:1 参照挪用公款罪第5、6条三档数额阶梯执行）：
  - `illegalActivity`：3万元入 `.relativelyLarge`，100万元入 `.huge`，300万元入 `.especiallyHuge`；
  - `overdueThreeMonths` / `forProfitActivity`：5万元入 `.relativelyLarge`，200万元入 `.huge`，500万元入 `.especiallyHuge`。 -/
@[legal_model] def art272PathwayAmountCategoryAtDate :
    LegalModel (Nat → Art272UsagePathway → Nat → Option Art272AmountCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
        "2016-04-18", 11, "2"⟩,
        "刑法第二百七十二条规定的挪用资金罪中的“数额较大”“数额巨大”以及“进行非法活动”情形的数额起点，按照本解释关于挪用公款罪“数额较大”“情节严重”以及“进行非法活动”的数额标准规定的二倍执行。"⟩
     supporting := [
       ⟨art271AmountCategoryAtDate.reading.source, .authoritativeInterpretation,
        "2026-05-01起挪用资金罪定罪量刑标准1:1参照挪用公款罪执行。"⟩,
       ⟨⟨⟨.pending "fashi_2026_graft_ii" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释（二）",
          "2026-05-01", 24, "1"⟩,
        "本解释自2026年5月1日起施行。最高人民法院、最高人民检察院此前发布的司法解释与本解释不一致的，以本解释为准。"⟩,
        .authoritativeInterpretation, "2026年5月1日施行切换条款。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 5, "1"⟩,
        "挪用公款归个人使用，进行非法活动，数额在三万元以上的，应当依照刑法第三百八十四条的规定以挪用公款罪追究刑事责任；数额在三百万元以上的，应当认定为刑法第三百八十四条第一款规定的“数额巨大”。具有下列情形之一的，应当认定为刑法第三百八十四条第一款规定的“情节严重”："⟩,
        .authoritativeInterpretation, "挪用公款进行非法活动3万元起点与300万元高档基准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 5, "1.1"⟩,
        "（一）挪用公款数额在一百万元以上的；"⟩,
        .authoritativeInterpretation, "挪用公款进行非法活动100万元中间档基准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 6, "1"⟩,
        "挪用公款归个人使用，进行营利活动或者超过三个月未还，数额在五万元以上的，应当认定为刑法第三百八十四条第一款规定的“数额较大”；数额在五百万元以上的，应当认定为刑法第三百八十四条第一款规定的“数额巨大”。具有下列情形之一的，应当认定为刑法第三百八十四条第一款规定的“情节严重”："⟩,
        .authoritativeInterpretation, "挪用公款进行营利活动或超三个月未还5万元起点与500万元高档基准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_9" "最高人民法院、最高人民检察院关于办理贪污贿赂刑事案件适用法律若干问题的解释",
          "2016-04-18", 6, "1.1"⟩,
        "（一）挪用公款数额在二百万元以上的；"⟩,
        .authoritativeInterpretation, "挪用公款进行营利活动或超三个月未还200万元中间档基准。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "2016-04-18至2026-04-30按非法活动6万／200万、营利或超三月未还10万／400万分两档数额类别；2026-05-01起1:1参照挪用公款罪三档纯数额阶梯（非法活动3万／100万／300万，营利或超三月未还5万／200万／500万）。"
     scopeNote := "本函数仅输出司法解释数额类别，不绑定修正前或修正后母法法定刑版本；早于20160418返回none。"
     assumptions := ["金额以分（Nat）表示，日期以YYYYMMDD整数表示。"]
     externalFacts := ["适用基准日期、挪用资金用途／未还期限通道及涉案金额。"] },
   fun dateYmd pathway amountFen =>
     if dateYmd < 20160418 then none
     else if dateYmd < 20260501 then
       match pathway with
       | .illegalActivity =>
         if amountFen < 6_000_000 then none
         else if amountFen < 200_000_000 then some .relativelyLarge
         else some .huge
       | .overdueThreeMonths | .forProfitActivity =>
         if amountFen < 10_000_000 then none
         else if amountFen < 400_000_000 then some .relativelyLarge
         else some .huge
     else
       match pathway with
       | .illegalActivity =>
         if amountFen < 3_000_000 then none
         else if amountFen < 100_000_000 then some .relativelyLarge
         else if amountFen < 300_000_000 then some .huge
         else some .especiallyHuge
       | .overdueThreeMonths | .forProfitActivity =>
         if amountFen < 5_000_000 then none
         else if amountFen < 200_000_000 then some .relativelyLarge
         else if amountFen < 500_000_000 then some .huge
         else some .especiallyHuge⟩

/-- 第272条第1款按适用基准日分派母法法定刑版本：
- `dateYmd < 20210301`（《刑法修正案（十一）》施行前，1997版旧法）：数额较大→三年以下有期徒刑或者拘役（0至36个月），数额巨大→三年以上十年以下有期徒刑（36至120个月），旧法无“数额特别巨大”档返回 `none`；
- `20210301 ≤ dateYmd`（《刑法修正案（十一）》第30项、第48项自2021-03-01起施行）：三档分别对应0至36个月、36至84个月、84至180个月。 -/
@[legal_model] def art272PenaltyForEdition :
    LegalModel (Nat → Art272AmountCategory → Option Art272Tier) :=
  ⟨{ source := art272Tiers.reading.source
     supporting := art272Tiers.reading.supporting ++ [
       ⟨art272PreAmendmentXITiers.reading.source, .historicalText,
        "2021-03-01修正前1997版第272条第1款两档自由刑（三年以下或拘役；数额巨大或数额较大不退还处三年以上十年以下有期徒刑）。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "以2021-03-01为《刑法修正案（十一）》施行分界点，避免在2021-03-01前将‘数额巨大’套用修正后三年以上七年以下法定刑。"
     scopeNote := "纯数额路径未覆盖修正前旧法‘数额较大不退还’升档情形；跨2021-03-01从旧兼从轻基准日由刑法第12条在外部另定。"
     assumptions := ["日期以YYYYMMDD八位整数计，20210301为《刑法修正案（十一）》施行首日。"] },
   fun dateYmd category =>
     if dateYmd < 20210301 then
       match category with
       | .relativelyLarge => some .upToThreeYearsOrDetention
       | .huge => some .preAmendmentXIThreeToTenYears
       | .especiallyHuge => none
     else
       match category with
       | .relativelyLarge => some .upToThreeYearsOrDetention
       | .huge => some .threeToSevenYears
       | .especiallyHuge => some .sevenYearsOrMore⟩

/-- 第272条各行为通道将司法解释数额类别与生效母法法定刑版本分层组合后的档位映射。 -/
@[legal_model] def art272PathwayTierAtDate :
    LegalModel (Nat → Art272UsagePathway → Nat → Option Art272Tier) :=
  ⟨{ source := art272PathwayAmountCategoryAtDate.reading.source
     supporting := [
       ⟨art272PreAmendmentXITiers.reading.source, .historicalText, "2021-03-01前适用之1997版第272条第1款法定刑。"⟩,
       ⟨art272UsagePathways.reading.source, .relatedProvision, "2021-03-01起适用之修正后第272条第1款三通道与三档法定刑。"⟩] ++
       art272Tiers.reading.supporting
     methods := [.literal, .systematic, .historical]
     conclusion := "先由 art272PathwayAmountCategoryAtDate 确定司法解释数额类别，再由 art272PenaltyForEdition 按2021-03-01前后母法版本映射对应法定刑。"
     scopeNote := "第272条第1款第三档法定条件为‘数额特别巨大’（2021-03-01起增设，2026-05-01起1:1量化）；早于20160418返回none。"
     assumptions := ["金额以分（Nat）表示，日期以YYYYMMDD整数表示。"]
     externalFacts := ["适用基准日期、挪用资金用途／未还期限通道及涉案金额。"] },
   fun dateYmd pathway amountFen =>
     (art272PathwayAmountCategoryAtDate.expected dateYmd pathway amountFen).bind
       (art272PenaltyForEdition.expected dateYmd)⟩

/-- 多通道并存时取较高法定刑档位的纯模式归并函数。 -/
@[legal_model] def maxArt272Tier (t₁ t₂ : Option Art272Tier) : Option Art272Tier :=
  match t₁, t₂ with
  | some .sevenYearsOrMore, _ | _, some .sevenYearsOrMore => some .sevenYearsOrMore
  | some .preAmendmentXIThreeToTenYears, _ | _, some .preAmendmentXIThreeToTenYears =>
    some .preAmendmentXIThreeToTenYears
  | some .threeToSevenYears, _ | _, some .threeToSevenYears => some .threeToSevenYears
  | some .upToThreeYearsOrDetention, _ | _, some .upToThreeYearsOrDetention =>
    some .upToThreeYearsOrDetention
  | none, none => none

/-- 第272条案件事实。 -/
@[legal_model] structure Art272Facts where
  isUnitStaff : FactStatus
  isStatePublicServiceOrSeconded : FactStatus
  usedOfficeConvenience : FactStatus
  personalUseOrLoanedToOthers : FactStatus
  exceededThreeMonthsUnreturned : FactStatus
  forProfitActivity : FactStatus
  forIllegalActivity : FactStatus
  returnedFullBeforeProsecution : FactStatus
  crimeRelativelyMinor : FactStatus
  dateYmd : Nat
  amountFen : Nat

/-- 单一通道在给定日期与金额下的入罪三值贡献：
若金额本身未达该通道起点，则无论该通道事实是否成立均不构成该通道入罪（`.negated`）。 -/
@[legal_model] def art272SinglePathwayConviction
    (dateYmd amountFen : Nat) (pathway : Art272UsagePathway) (status : FactStatus) : FactStatus :=
  match art272PathwayTierAtDate.expected dateYmd pathway amountFen with
  | none => .negated
  | some _ => status

/-- 第272条第1款与第2款综合定罪分流及刑档判定：
支持同一笔挪用资金跨越多个行为通道时取已确证的最高刑档；若存在未决通道且其潜在刑档高于当前已确证档位，则量刑档位失败关闭返回 `none`。 -/
@[legal_model] def art272Evaluation :
    LegalModel (Art272Facts → FactStatus × Option Art272SubjectRoute × Option Art272Tier) :=
  ⟨{ source := art272UsagePathways.reading.source
     supporting := [
       ⟨art272SubjectRoutes.reading.source, .relatedProvision, "第272条第2款国有公务及委派从事公务人员转致第384条。"⟩,
       ⟨art272PathwayTierAtDate.reading.source, .authoritativeInterpretation, "挪用资金罪三通道数额标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "国有从事公务及委派从事公务人员转依第384条处理；普通单位工作人员在三通道任一达标时构成挪用资金罪，并按全部已查明达标通道中的最高档处断。"
     scopeNote := "转入第384条挪用公款罪时按第384条五年以上／十年以上或无期徒刑体系另核刑档，故第272条刑档字段返回none。"
     externalFacts := ["主体身份及是否从事公务、职务便利挪用归个人使用或借贷他人事实、三类用途／期限事实、基准日期与涉案金额。"] },
   fun f =>
     let baseCore := FactStatus.all [
       f.isUnitStaff,
       f.usedOfficeConvenience,
       f.personalUseOrLoanedToOthers]
     match baseCore with
     | .negated => (.negated, none, none)
     | .undetermined => (.undetermined, none, none)
     | .established =>
       if f.dateYmd < 20160418 then (.undetermined, none, none)
       else
         match f.isStatePublicServiceOrSeconded with
         | .undetermined => (.undetermined, none, none)
         | .established =>
           -- 第384条公款挪用按2016解释第5、6条起点（非法活动3万元，营利或超三月未还5万元）核对是否构成犯罪
           let pubIllegal := if 3_000_000 ≤ f.amountFen then f.forIllegalActivity else .negated
           let pubOther :=
             if 5_000_000 ≤ f.amountFen then
               f.exceededThreeMonthsUnreturned.or f.forProfitActivity
             else .negated
           let pubConv := pubIllegal.or pubOther
           if pubConv = .established then (.established, some .art384PublicFundsRedirect, none)
           else (pubConv, none, none)
         | .negated =>
           let cOverdue :=
             art272SinglePathwayConviction f.dateYmd f.amountFen .overdueThreeMonths
               f.exceededThreeMonthsUnreturned
           let cProfit :=
             art272SinglePathwayConviction f.dateYmd f.amountFen .forProfitActivity
               f.forProfitActivity
           let cIllegal :=
             art272SinglePathwayConviction f.dateYmd f.amountFen .illegalActivity
               f.forIllegalActivity
           let conv := (cOverdue.or cProfit).or cIllegal
           if conv = .established then
             let tOverdue :=
               if f.exceededThreeMonthsUnreturned = .established then
                 art272PathwayTierAtDate.expected f.dateYmd .overdueThreeMonths f.amountFen
               else none
             let tProfit :=
               if f.forProfitActivity = .established then
                 art272PathwayTierAtDate.expected f.dateYmd .forProfitActivity f.amountFen
               else none
             let tIllegal :=
               if f.forIllegalActivity = .established then
                 art272PathwayTierAtDate.expected f.dateYmd .illegalActivity f.amountFen
               else none
             let estTier := maxArt272Tier (maxArt272Tier tOverdue tProfit) tIllegal
             let potOverdue :=
               if f.exceededThreeMonthsUnreturned = .negated then none
               else art272PathwayTierAtDate.expected f.dateYmd .overdueThreeMonths f.amountFen
             let potProfit :=
               if f.forProfitActivity = .negated then none
               else art272PathwayTierAtDate.expected f.dateYmd .forProfitActivity f.amountFen
             let potIllegal :=
               if f.forIllegalActivity = .negated then none
               else art272PathwayTierAtDate.expected f.dateYmd .illegalActivity f.amountFen
             let maxPotTier := maxArt272Tier (maxArt272Tier potOverdue potProfit) potIllegal
             if estTier = maxPotTier then
               (.established, some .art272CorporateMisappropriation, estTier)
             else
               (.established, some .art272CorporateMisappropriation, none)
           else
             (conv, none, none)⟩

/-- 第272条第3款提起公诉前退还资金的两档法定从宽效果。 -/
@[legal_model, legal_non_action] inductive Art272ReturnLeniency where
  | mayBeLighterOrMitigated
  | mayBeMitigatedOrExempted
  deriving DecidableEq, Repr

@[legal_model] def art272ReturnLeniencies : LegalModel (List Art272ReturnLeniency) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 272 "3"
        "有第一款行为，在提起公诉前将挪用的资金退还的，可以从轻或者减轻处罚。其中，犯罪较轻的，可以减轻或者免除处罚。"
     methods := [.literal]
     conclusion := "第272条第3款按犯罪是否较轻，将提起公诉前退还挪用资金的裁量从宽分为‘可以从轻或者减轻处罚’与‘可以减轻或者免除处罚’两阶。"
     scopeNote := "明文限定于‘有第一款行为’，且退还时点须在人民检察院提起公诉前。" },
   [.mayBeLighterOrMitigated, .mayBeMitigatedOrExempted]⟩

@[legal_model] def art272ReturnLeniencyTerms :
    LegalModel.EnumerationMapping art272ReturnLeniencies :=
  { entries := [
      ("可以从轻或者减轻处罚", [.mayBeLighterOrMitigated]),
      ("可以减轻或者免除处罚", [.mayBeMitigatedOrExempted])] }

/-- 第272条第3款提起公诉前全额退还从宽门禁模型（《刑法修正案（十一）》第30项新增，自 `2021-03-01` 起施行）：
仅在适用基准日不早于 `20210301`、构成第272条第1款挪用资金罪（排除第2款转致第384条情形）且于提起公诉前退还挪用资金时激活；
`crimeRelativelyMinor` 未决时返回 `none` 待核。 -/
@[legal_model] def art272PreProsecutionReturnGate :
    LegalModel (Art272Facts → Option Art272ReturnLeniency) :=
  ⟨{ source := art272ReturnLeniencies.reading.source
     supporting := [
       ⟨art272UsagePathways.reading.source, .relatedProvision, "第1款挪用资金罪构成前提。"⟩,
       ⟨art272SubjectRoutes.reading.source, .relatedProvision, "第2款国有公务人员转致第384条，不属于第3款‘有第一款行为’。"⟩] ++
       art272Tiers.reading.supporting
     methods := [.literal, .systematic, .historical]
     conclusion := "第272条第3款系《刑法修正案（十一）》自2021-03-01起增设；唯有适用2021-03-01起修正法、构成第272条第1款挪用资金罪并在提起公诉前退还资金者方可适用本款，其中犯罪较轻的升格为可减轻或免除处罚。"
     scopeNote := "2021-03-01前旧法无第272条第3款法定门禁；提起公诉后一审宣判前退还不满足本款法定时间门禁，仅可作酌定量刑情节另核；跨2021-03-01从旧兼从轻基准日由刑法第12条在外部另定。"
     externalFacts := ["适用基准日期（YYYYMMDD）、提起公诉前是否已将挪用的资金全部退还，以及综合挪用数额、时间、用途与后果是否属犯罪较轻。"] },
   fun f =>
     let eval := art272Evaluation.expected f
     if 20210301 ≤ f.dateYmd ∧ eval.1 = .established ∧
        eval.2.1 = some .art272CorporateMisappropriation ∧
        f.returnedFullBeforeProsecution = .established then
       match f.crimeRelativelyMinor with
       | .established => some .mayBeMitigatedOrExempted
       | .negated => some .mayBeLighterOrMitigated
       | .undetermined => none
     else none⟩

/-- 第272条修正前后全部四档自由刑整月数上下限及 ±1 月边界核验。 -/
theorem art272MonthBounds_edges :
    art272MonthBounds.expected .upToThreeYearsOrDetention = (0, 36) ∧
    art272MonthBounds.expected .preAmendmentXIThreeToTenYears = (36, 120) ∧
    art272MonthBounds.expected .threeToSevenYears = (36, 84) ∧
    art272MonthBounds.expected .sevenYearsOrMore = (84, 180) ∧
    withinMonthBounds.expected (art272MonthBounds.expected .upToThreeYearsOrDetention) 0 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .upToThreeYearsOrDetention) 36 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .upToThreeYearsOrDetention) 37 = false ∧
    withinMonthBounds.expected (art272MonthBounds.expected .preAmendmentXIThreeToTenYears) 35 = false ∧
    withinMonthBounds.expected (art272MonthBounds.expected .preAmendmentXIThreeToTenYears) 36 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .preAmendmentXIThreeToTenYears) 120 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .preAmendmentXIThreeToTenYears) 121 = false ∧
    withinMonthBounds.expected (art272MonthBounds.expected .threeToSevenYears) 35 = false ∧
    withinMonthBounds.expected (art272MonthBounds.expected .threeToSevenYears) 36 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .threeToSevenYears) 84 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .threeToSevenYears) 85 = false ∧
    withinMonthBounds.expected (art272MonthBounds.expected .sevenYearsOrMore) 83 = false ∧
    withinMonthBounds.expected (art272MonthBounds.expected .sevenYearsOrMore) 84 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .sevenYearsOrMore) 180 = true ∧
    withinMonthBounds.expected (art272MonthBounds.expected .sevenYearsOrMore) 181 = false := by
  decide

/-- 第272条三通道司法解释数额类别与三阶段母法法定刑映射在 `2016-04-18`、`2021-03-01` 与 `2026-05-01` 下的完整充要刻画定理。 -/
theorem art272_pathway_temporal_iff
    (dateYmd amountFen : Nat) (p : Art272UsagePathway) :
    (art272PathwayAmountCategoryAtDate.expected dateYmd p amountFen = some .relativelyLarge ↔
      (20160418 ≤ dateYmd ∧ dateYmd < 20260501 ∧
        ((p = .illegalActivity ∧ 6_000_000 ≤ amountFen ∧ amountFen < 200_000_000) ∨
         (p ≠ .illegalActivity ∧ 10_000_000 ≤ amountFen ∧ amountFen < 400_000_000))) ∨
      (20260501 ≤ dateYmd ∧
        ((p = .illegalActivity ∧ 3_000_000 ≤ amountFen ∧ amountFen < 100_000_000) ∨
         (p ≠ .illegalActivity ∧ 5_000_000 ≤ amountFen ∧ amountFen < 200_000_000)))) ∧
    (art272PathwayAmountCategoryAtDate.expected dateYmd p amountFen = some .huge ↔
      (20160418 ≤ dateYmd ∧ dateYmd < 20260501 ∧
        ((p = .illegalActivity ∧ 200_000_000 ≤ amountFen) ∨
         (p ≠ .illegalActivity ∧ 400_000_000 ≤ amountFen))) ∨
      (20260501 ≤ dateYmd ∧
        ((p = .illegalActivity ∧ 100_000_000 ≤ amountFen ∧ amountFen < 300_000_000) ∨
         (p ≠ .illegalActivity ∧ 200_000_000 ≤ amountFen ∧ amountFen < 500_000_000)))) ∧
    (art272PathwayAmountCategoryAtDate.expected dateYmd p amountFen = some .especiallyHuge ↔
      20260501 ≤ dateYmd ∧
        ((p = .illegalActivity ∧ 300_000_000 ≤ amountFen) ∨
         (p ≠ .illegalActivity ∧ 500_000_000 ≤ amountFen))) ∧
    (art272PathwayTierAtDate.expected dateYmd p amountFen =
        some .upToThreeYearsOrDetention ↔
      (20160418 ≤ dateYmd ∧ dateYmd < 20260501 ∧
        ((p = .illegalActivity ∧ 6_000_000 ≤ amountFen ∧ amountFen < 200_000_000) ∨
         (p ≠ .illegalActivity ∧ 10_000_000 ≤ amountFen ∧ amountFen < 400_000_000))) ∨
      (20260501 ≤ dateYmd ∧
        ((p = .illegalActivity ∧ 3_000_000 ≤ amountFen ∧ amountFen < 100_000_000) ∨
         (p ≠ .illegalActivity ∧ 5_000_000 ≤ amountFen ∧ amountFen < 200_000_000)))) ∧
    (art272PathwayTierAtDate.expected dateYmd p amountFen =
        some .preAmendmentXIThreeToTenYears ↔
      20160418 ≤ dateYmd ∧ dateYmd < 20210301 ∧
        ((p = .illegalActivity ∧ 200_000_000 ≤ amountFen) ∨
         (p ≠ .illegalActivity ∧ 400_000_000 ≤ amountFen))) ∧
    (art272PathwayTierAtDate.expected dateYmd p amountFen =
        some .threeToSevenYears ↔
      (20210301 ≤ dateYmd ∧ dateYmd < 20260501 ∧
        ((p = .illegalActivity ∧ 200_000_000 ≤ amountFen) ∨
         (p ≠ .illegalActivity ∧ 400_000_000 ≤ amountFen))) ∨
      (20260501 ≤ dateYmd ∧
        ((p = .illegalActivity ∧ 100_000_000 ≤ amountFen ∧ amountFen < 300_000_000) ∨
         (p ≠ .illegalActivity ∧ 200_000_000 ≤ amountFen ∧ amountFen < 500_000_000)))) ∧
    (art272PathwayTierAtDate.expected dateYmd p amountFen =
        some .sevenYearsOrMore ↔
      20260501 ≤ dateYmd ∧
        ((p = .illegalActivity ∧ 300_000_000 ≤ amountFen) ∨
         (p ≠ .illegalActivity ∧ 500_000_000 ≤ amountFen))) := by
  cases p <;>
  · unfold art272PathwayTierAtDate art272PathwayAmountCategoryAtDate art272PenaltyForEdition
    dsimp only
    split
    · simp; omega
    · split
      · split
        · simp; omega
        · split
          · split <;> (simp; omega)
          · split <;> (simp; omega)
      · split
        · simp; omega
        · split
          · split <;> (simp; omega)
          · split
            · split <;> (simp; omega)
            · split <;> (simp; omega)

/-- 第272条《刑法修正案（十一）》（`2021-03-01` 施行）版本分界全称定理与 `20210228` vs. `20210301` 回归核验：
1. 对任意 `dateYmd < 20210301`，旧法无“数额特别巨大”档（`art272PenaltyForEdition dateYmd .especiallyHuge = none`），且不会输出修正后 `threeToSevenYears` 或 `sevenYearsOrMore`；
2. 相同非法活动 200 万元（及营利／超三月未还 400 万元）在 `20210228` 与 `20210301` 均属“数额巨大”，旧法处三年以上十年以下有期徒刑（36至120个月），新法处三年以上七年以下有期徒刑（36至84个月）；
3. 第272条第3款提起公诉前退还从宽门禁在 `20210228` 尚未生效（返回 `none`），在 `20210301` 正式生效。 -/
theorem art272_amendmentXI_20210301_transition :
    (∀ dateYmd, dateYmd < 20210301 →
      art272PenaltyForEdition.expected dateYmd .especiallyHuge = none) ∧
    (∀ dateYmd p amountFen, dateYmd < 20210301 →
      art272PathwayTierAtDate.expected dateYmd p amountFen ≠ some .threeToSevenYears ∧
      art272PathwayTierAtDate.expected dateYmd p amountFen ≠ some .sevenYearsOrMore) ∧
    art272PathwayAmountCategoryAtDate.expected 20210228 .illegalActivity 200_000_000 = some .huge ∧
    art272PathwayAmountCategoryAtDate.expected 20210301 .illegalActivity 200_000_000 = some .huge ∧
    art272PathwayTierAtDate.expected 20210228 .illegalActivity 200_000_000 =
      some .preAmendmentXIThreeToTenYears ∧
    art272PathwayTierAtDate.expected 20210301 .illegalActivity 200_000_000 =
      some .threeToSevenYears ∧
    art272PathwayTierAtDate.expected 20210228 .forProfitActivity 400_000_000 =
      some .preAmendmentXIThreeToTenYears ∧
    art272PathwayTierAtDate.expected 20210301 .forProfitActivity 400_000_000 =
      some .threeToSevenYears ∧
    art272MonthBounds.expected .preAmendmentXIThreeToTenYears = (36, 120) ∧
    art272MonthBounds.expected .threeToSevenYears = (36, 84) ∧
    art272PreProsecutionReturnGate.expected
      ⟨.established, .negated, .established, .established,
       .negated, .negated, .established, .established, .negated, 20210228, 6_000_000⟩ = none ∧
    art272PreProsecutionReturnGate.expected
      ⟨.established, .negated, .established, .established,
       .negated, .negated, .established, .established, .negated, 20210301, 6_000_000⟩ =
      some .mayBeLighterOrMitigated := by
  refine ⟨?_, ?_, by decide⟩
  · intro dateYmd hLt
    simp [art272PenaltyForEdition, hLt]
  · intro dateYmd p amountFen hLt
    unfold art272PathwayTierAtDate art272PenaltyForEdition
    dsimp only
    cases hCat : art272PathwayAmountCategoryAtDate.expected dateYmd p amountFen with
    | none => simp
    | some cat => cases cat <;> simp [hLt]

/-- 第272条 `20160418`、`20210301`、`20260430` 与 `20260501` 全部时间节点及数额分界点 ±1 分精确边界定理。 -/
theorem art272_temporal_and_fen_boundaries :
    -- 20160417 vs 20160418 施行起点边界（修正前1997版旧法）
    art272PathwayTierAtDate.expected 20160417 .illegalActivity 6_000_000 = none ∧
    art272PathwayTierAtDate.expected 20160417 .forProfitActivity 10_000_000 = none ∧
    art272PathwayTierAtDate.expected 20160418 .illegalActivity 5_999_999 = none ∧
    art272PathwayTierAtDate.expected 20160418 .illegalActivity 6_000_000 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20160418 .illegalActivity 200_000_000 = some .preAmendmentXIThreeToTenYears ∧
    art272PathwayTierAtDate.expected 20160418 .forProfitActivity 9_999_999 = none ∧
    art272PathwayTierAtDate.expected 20160418 .forProfitActivity 10_000_000 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20160418 .forProfitActivity 400_000_000 = some .preAmendmentXIThreeToTenYears ∧
    -- 20260430（2倍标准末日，适用修正案（十一）母法）各阈值 ±1 分
    art272PathwayTierAtDate.expected 20260430 .illegalActivity 3_000_000 = none ∧
    art272PathwayTierAtDate.expected 20260430 .illegalActivity 5_999_999 = none ∧
    art272PathwayTierAtDate.expected 20260430 .illegalActivity 6_000_000 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260430 .illegalActivity 199_999_999 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260430 .illegalActivity 200_000_000 = some .threeToSevenYears ∧
    art272PathwayTierAtDate.expected 20260430 .overdueThreeMonths 5_000_000 = none ∧
    art272PathwayTierAtDate.expected 20260430 .overdueThreeMonths 9_999_999 = none ∧
    art272PathwayTierAtDate.expected 20260430 .overdueThreeMonths 10_000_000 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260430 .overdueThreeMonths 399_999_999 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260430 .overdueThreeMonths 400_000_000 = some .threeToSevenYears ∧
    -- 20260501（1:1 参照挪用公款罪首日）各阈值 ±1 分
    art272PathwayTierAtDate.expected 20260501 .illegalActivity 2_999_999 = none ∧
    art272PathwayTierAtDate.expected 20260501 .illegalActivity 3_000_000 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260501 .illegalActivity 99_999_999 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260501 .illegalActivity 100_000_000 = some .threeToSevenYears ∧
    art272PathwayTierAtDate.expected 20260501 .illegalActivity 299_999_999 = some .threeToSevenYears ∧
    art272PathwayTierAtDate.expected 20260501 .illegalActivity 300_000_000 = some .sevenYearsOrMore ∧
    art272PathwayTierAtDate.expected 20260501 .forProfitActivity 4_999_999 = none ∧
    art272PathwayTierAtDate.expected 20260501 .forProfitActivity 5_000_000 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260501 .forProfitActivity 199_999_999 = some .upToThreeYearsOrDetention ∧
    art272PathwayTierAtDate.expected 20260501 .forProfitActivity 200_000_000 = some .threeToSevenYears ∧
    art272PathwayTierAtDate.expected 20260501 .forProfitActivity 499_999_999 = some .threeToSevenYears ∧
    art272PathwayTierAtDate.expected 20260501 .forProfitActivity 500_000_000 = some .sevenYearsOrMore := by
  decide

/-- 第272条三通道门槛不对称、组合出口全称刑档锁定、2021-02-28/03-01 201万元回归与潜在升档失败关闭定理：
1. 对任意日期（`20160418 ≤ dateYmd`）与任意达标金额，当普通单位职工身份、职务便利、挪用归个人/借贷均确证、排除国家公务转致且仅单一通道确证、另两通道明确否定时，`art272Evaluation` 返回的第三分量精确等于 `art272PathwayTierAtDate` 在该日该通道的法定刑档；
2. 复验 201 万元（`201_000_000` 分）非法活动单支：`20210228` 组合出口返回修正前 `some .preAmendmentXIThreeToTenYears`，`20210301` 返回修正后 `some .threeToSevenYears`（直接排斥错接旧三至十年档）；
3. 保留更高档通道仍为 `.undetermined` 时定罪成立而刑档保持 `none`（失败关闭）的分支。 -/
theorem art272_three_pathway_asymmetry (f : Art272Facts) :
    let base : Art272Facts := {
      f with
      isUnitStaff := .established
      isStatePublicServiceOrSeconded := .negated
      usedOfficeConvenience := .established
      personalUseOrLoanedToOthers := .established
      exceededThreeMonthsUnreturned := .negated
      forProfitActivity := .negated
      forIllegalActivity := .negated
      dateYmd := 20260501
      amountFen := 3_000_000
    }
    (∀ (dateYmd amountFen : Nat) (t : Art272Tier), 20160418 ≤ dateYmd →
      art272PathwayTierAtDate.expected dateYmd .illegalActivity amountFen = some t →
      art272Evaluation.expected
        { base with dateYmd := dateYmd, amountFen := amountFen, forIllegalActivity := .established } =
      (.established, some .art272CorporateMisappropriation, some t)) ∧
    (∀ (dateYmd amountFen : Nat) (t : Art272Tier), 20160418 ≤ dateYmd →
      art272PathwayTierAtDate.expected dateYmd .forProfitActivity amountFen = some t →
      art272Evaluation.expected
        { base with dateYmd := dateYmd, amountFen := amountFen, forProfitActivity := .established } =
      (.established, some .art272CorporateMisappropriation, some t)) ∧
    (∀ (dateYmd amountFen : Nat) (t : Art272Tier), 20160418 ≤ dateYmd →
      art272PathwayTierAtDate.expected dateYmd .overdueThreeMonths amountFen = some t →
      art272Evaluation.expected
        { base with dateYmd := dateYmd, amountFen := amountFen, exceededThreeMonthsUnreturned := .established } =
      (.established, some .art272CorporateMisappropriation, some t)) ∧
    art272Evaluation.expected
      { base with dateYmd := 20210228, amountFen := 201_000_000, forIllegalActivity := .established } =
      (.established, some .art272CorporateMisappropriation, some .preAmendmentXIThreeToTenYears) ∧
    art272Evaluation.expected
      { base with dateYmd := 20210301, amountFen := 201_000_000, forIllegalActivity := .established } =
      (.established, some .art272CorporateMisappropriation, some .threeToSevenYears) ∧
    art272Evaluation.expected
      { base with dateYmd := 20210301, amountFen := 201_000_000, forIllegalActivity := .established } ≠
      (.established, some .art272CorporateMisappropriation, some .preAmendmentXIThreeToTenYears) ∧
    art272Evaluation.expected
      { base with
        forIllegalActivity := .established
        exceededThreeMonthsUnreturned := .undetermined
        forProfitActivity := .undetermined } =
      (.established, some .art272CorporateMisappropriation, some .upToThreeYearsOrDetention) ∧
    art272Evaluation.expected
      { base with amountFen := 5_000_000, forProfitActivity := .established } =
      (.established, some .art272CorporateMisappropriation, some .upToThreeYearsOrDetention) ∧
    art272Evaluation.expected
      { base with amountFen := 5_000_000 } = (.negated, none, none) ∧
    art272Evaluation.expected
      { base with
        amountFen := 150_000_000
        forProfitActivity := .established
        forIllegalActivity := .established } =
      (.established, some .art272CorporateMisappropriation, some .threeToSevenYears) ∧
    art272Evaluation.expected
      { base with
        amountFen := 150_000_000
        forProfitActivity := .established
        forIllegalActivity := .undetermined } =
      (.established, some .art272CorporateMisappropriation, none) := by
  refine ⟨?_, ?_, ?_, rfl, rfl, ?_, rfl, rfl, rfl, rfl, rfl⟩
  · intro dateYmd amountFen t hDate hEq
    have hNotLt : ¬ dateYmd < 20160418 := by omega
    cases t <;>
      cases h1 : art272PathwayTierAtDate.expected dateYmd .overdueThreeMonths amountFen <;>
      cases h2 : art272PathwayTierAtDate.expected dateYmd .forProfitActivity amountFen <;>
      simp [art272Evaluation, art272SinglePathwayConviction, hNotLt, hEq, h1, h2, maxArt272Tier,
        FactStatus.all, FactStatus.and, FactStatus.or]
  · intro dateYmd amountFen t hDate hEq
    have hNotLt : ¬ dateYmd < 20160418 := by omega
    cases t <;>
      cases h1 : art272PathwayTierAtDate.expected dateYmd .overdueThreeMonths amountFen <;>
      cases h3 : art272PathwayTierAtDate.expected dateYmd .illegalActivity amountFen <;>
      simp [art272Evaluation, art272SinglePathwayConviction, hNotLt, hEq, h1, h3, maxArt272Tier,
        FactStatus.all, FactStatus.and, FactStatus.or]
  · intro dateYmd amountFen t hDate hEq
    have hNotLt : ¬ dateYmd < 20160418 := by omega
    cases t <;>
      cases h2 : art272PathwayTierAtDate.expected dateYmd .forProfitActivity amountFen <;>
      cases h3 : art272PathwayTierAtDate.expected dateYmd .illegalActivity amountFen <;>
      simp [art272Evaluation, art272SinglePathwayConviction, hNotLt, hEq, h2, h3, maxArt272Tier,
        FactStatus.all, FactStatus.and, FactStatus.or]
  · intro h
    cases h

/-- 第272条第2款国有公务／委派从事公务人员转致第384条挪用公款罪充要刻画定理。 -/
theorem art272Evaluation_state_redirect_iff (f : Art272Facts) :
    art272Evaluation.expected f = (.established, some .art384PublicFundsRedirect, none) ↔
      f.isUnitStaff = .established ∧
      f.usedOfficeConvenience = .established ∧
      f.personalUseOrLoanedToOthers = .established ∧
      20160418 ≤ f.dateYmd ∧
      f.isStatePublicServiceOrSeconded = .established ∧
      ((3_000_000 ≤ f.amountFen ∧ f.forIllegalActivity = .established) ∨
       (5_000_000 ≤ f.amountFen ∧
        (f.exceededThreeMonthsUnreturned = .established ∨
         f.forProfitActivity = .established))) := by
  rcases f with ⟨staff, state, off, use, over, prof, ill, _, _, dateYmd, amountFen⟩
  unfold art272Evaluation
  dsimp only
  cases staff <;> cases off <;> cases use
  all_goals try (simp [FactStatus.all, FactStatus.and]; done)
  by_cases hDate : dateYmd < 20160418
  · simp [FactStatus.all, FactStatus.and, hDate]; omega
  · have hGe : 20160418 ≤ dateYmd := by omega
    cases state
    · by_cases h3m : 3_000_000 ≤ amountFen <;>
        by_cases h5m : 5_000_000 ≤ amountFen <;>
        cases over <;> cases prof <;> cases ill <;>
        simp [FactStatus.all, FactStatus.and, FactStatus.or, hDate, hGe, h3m, h5m]
    · simp only [FactStatus.all, FactStatus.and, hDate, ↓reduceIte]
      constructor
      · intro h
        by_cases hc :
            ((art272SinglePathwayConviction dateYmd amountFen .overdueThreeMonths over).or
              (art272SinglePathwayConviction dateYmd amountFen .forProfitActivity prof)).or
              (art272SinglePathwayConviction dateYmd amountFen .illegalActivity ill) = .established
        · by_cases heq :
              maxArt272Tier
                (maxArt272Tier
                  (if over = .established then
                    art272PathwayTierAtDate.expected dateYmd .overdueThreeMonths amountFen
                  else none)
                  (if prof = .established then
                    art272PathwayTierAtDate.expected dateYmd .forProfitActivity amountFen
                  else none))
                (if ill = .established then
                  art272PathwayTierAtDate.expected dateYmd .illegalActivity amountFen
                else none) =
              maxArt272Tier
                (maxArt272Tier
                  (if over = .negated then none
                  else art272PathwayTierAtDate.expected dateYmd .overdueThreeMonths amountFen)
                  (if prof = .negated then none
                  else art272PathwayTierAtDate.expected dateYmd .forProfitActivity amountFen))
                (if ill = .negated then none
                else art272PathwayTierAtDate.expected dateYmd .illegalActivity amountFen)
          · simp [hc, heq] at h
          · simp [hc, heq] at h
        · simp [hc] at h
      · intro h
        exact False.elim (by simp at h)
    · simp [FactStatus.all, FactStatus.and, hDate]

/-- 第272条第3款提起公诉前全额退还从宽门禁充要条件、2021-03-01生效分界及第2款公务转致排除定理。 -/
theorem art272PreProsecutionReturnGate_iff (f : Art272Facts) :
    (art272PreProsecutionReturnGate.expected f = some .mayBeLighterOrMitigated ↔
      20210301 ≤ f.dateYmd ∧
      (art272Evaluation.expected f).1 = .established ∧
      (art272Evaluation.expected f).2.1 = some .art272CorporateMisappropriation ∧
      f.returnedFullBeforeProsecution = .established ∧
      f.crimeRelativelyMinor = .negated) ∧
    (art272PreProsecutionReturnGate.expected f = some .mayBeMitigatedOrExempted ↔
      20210301 ≤ f.dateYmd ∧
      (art272Evaluation.expected f).1 = .established ∧
      (art272Evaluation.expected f).2.1 = some .art272CorporateMisappropriation ∧
      f.returnedFullBeforeProsecution = .established ∧
      f.crimeRelativelyMinor = .established) ∧
    (f.dateYmd < 20210301 → art272PreProsecutionReturnGate.expected f = none) ∧
    art272PreProsecutionReturnGate.expected { f with returnedFullBeforeProsecution := .negated } =
      none ∧
    art272PreProsecutionReturnGate.expected { f with isStatePublicServiceOrSeconded := .established } =
      none := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · by_cases hd : 20210301 ≤ f.dateYmd <;>
      by_cases h1 : (art272Evaluation.expected f).1 = .established <;>
      by_cases h2 : (art272Evaluation.expected f).2.1 = some .art272CorporateMisappropriation <;>
      cases hRet : f.returnedFullBeforeProsecution <;>
      cases hMin : f.crimeRelativelyMinor <;>
      simp [art272PreProsecutionReturnGate, hd, h1, h2, hRet, hMin]
  · by_cases hd : 20210301 ≤ f.dateYmd <;>
      by_cases h1 : (art272Evaluation.expected f).1 = .established <;>
      by_cases h2 : (art272Evaluation.expected f).2.1 = some .art272CorporateMisappropriation <;>
      cases hRet : f.returnedFullBeforeProsecution <;>
      cases hMin : f.crimeRelativelyMinor <;>
      simp [art272PreProsecutionReturnGate, hd, h1, h2, hRet, hMin]
  · intro hLt
    have hNotGe : ¬ 20210301 ≤ f.dateYmd := by omega
    simp [art272PreProsecutionReturnGate, hNotGe]
  · simp [art272PreProsecutionReturnGate]
  · unfold art272PreProsecutionReturnGate art272Evaluation
    dsimp only
    cases FactStatus.all [f.isUnitStaff, f.usedOfficeConvenience, f.personalUseOrLoanedToOthers]
    · by_cases hd : f.dateYmd < 20160418
      · simp [hd]
      · by_cases hp :
            ((if 3_000_000 ≤ f.amountFen then f.forIllegalActivity else .negated).or
              (if 5_000_000 ≤ f.amountFen then
                f.exceededThreeMonthsUnreturned.or f.forProfitActivity
              else .negated)) = .established <;>
          simp [hd, hp]
    · simp
    · simp

/-! ## 四、第273条与《高检发释字〔2003〕1号》：挪用特定款物罪七类款物、社保保障金归类及公用／个人使用分流 -/

/-- 第273条明列的七类特定款物用途类别。 -/
@[legal_model, legal_non_action] inductive SpecificReliefCategory where
  | disasterRelief
  | emergencyRescue
  | floodControl
  | specialCare
  | povertyAlleviation
  | resettlement
  | generalRelief
  deriving DecidableEq, Repr

@[legal_model] def specificReliefCategories : LegalModel (List SpecificReliefCategory) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 273 "1"
        "挪用用于救灾、抢险、防汛、优抚、扶贫、移民、救济款物，情节严重，致使国家和人民群众利益遭受重大损害的，对直接责任人员，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。"
     methods := [.literal]
     conclusion := "第273条特定款物涵盖救灾、抢险、防汛、优抚、扶贫、移民、救济七类法定专款专物。"
     scopeNote := "不属于上述七类法定特定用途的一般财政资金或非特定公物，不构成本条犯罪对象。" },
   [.disasterRelief, .emergencyRescue, .floodControl, .specialCare,
    .povertyAlleviation, .resettlement, .generalRelief]⟩

@[legal_model] def specificReliefCategoryTerms :
    LegalModel.EnumerationMapping specificReliefCategories :=
  { entries := [
      ("救灾", [.disasterRelief]),
      ("抢险", [.emergencyRescue]),
      ("防汛", [.floodControl]),
      ("优抚", [.specialCare]),
      ("扶贫", [.povertyAlleviation]),
      ("移民", [.resettlement]),
      ("救济", [.generalRelief])] }

/-- 第273、275、276条共用的两档有期徒刑／拘役幅度骨架（三年以下档 vs. 三年以上七年以下档）。 -/
@[legal_model, legal_non_action] inductive ThreeSevenCustodialBand where
  | upToThreeYearsBand
  | threeToSevenYearsBand
  deriving DecidableEq, Repr

@[legal_model] def threeSevenCustodialBands : LegalModel (List ThreeSevenCustodialBand) :=
  ⟨{ source := specificReliefCategories.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 275 "1"
        "故意毁坏公私财物，数额较大或者有其他严重情节的，处三年以下有期徒刑、拘役或者罚金；数额巨大或者有其他特别严重情节的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第275条共用0至36个月与36至84个月两档有期徒刑幅度。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 276 "1"
        "由于泄愤报复或者其他个人目的，毁坏机器设备、残害耕畜或者以其他方法破坏生产经营的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第276条共用0至36个月与36至84个月两档有期徒刑幅度。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第273、275、276条在自由刑上限结构上统一分设三年以下档与三年以上七年以下档，且三条均无并处罚金规定。"
     scopeNote := "第一档是否兼容单处罚金或管制，在各条具体处断模型中分别标识。" },
   [.upToThreeYearsBand, .threeToSevenYearsBand]⟩

@[legal_model] def threeSevenCustodialBandTerms :
    LegalModel.EnumerationMapping threeSevenCustodialBands :=
  { entries := [
      ("处三年以下有期徒刑", [.upToThreeYearsBand]),
      ("处三年以上七年以下有期徒刑", [.threeToSevenYearsBand])] }

/-- 三年以下／三至七年两档自由刑整月数上下限：`(0, 36)` 与 `(36, 84)`。 -/
@[legal_model] def threeSevenMonthBounds :
    LegalModel (ThreeSevenCustodialBand → Nat × Nat) :=
  ⟨{ source := specificReliefCategories.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "三年、七年含本数。"⟩]
     methods := [.literal]
     conclusion := "第一档自由刑为0至36个整月，第二档为36至84个整月（含本数）。"
     scopeNote := "拘役与有期徒刑总则下限另依刑法总则第42、45条执行。"
     assumptions := ["1年=12个月。"] },
   fun
   | .upToThreeYearsBand => (0, 36)
   | .threeToSevenYearsBand => (36, 84)⟩

/-- 《高检发释字〔2003〕1号》明文纳入“救济款物”的两类社会保障与生活保障资金。 -/
@[legal_model, legal_non_action] inductive Spp2003ReliefFundKind where
  | unemploymentInsuranceFund
  | laidOffBasicLivingFund
  deriving DecidableEq, Repr

@[legal_model] def spp2003ReliefFundKinds : LegalModel (List Spp2003ReliefFundKind) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2003_1"
        "最高人民检察院关于挪用失业保险基金和下岗职工基本生活保障资金的行为适用法律问题的批复",
        "2003-01-28", .body, "1"⟩,
        "挪用失业保险基金和下岗职工基本生活保障资金属于挪用救济款物。挪用失业保险基金和下岗职工基本生活保障资金，情节严重，致使国家和人民群众利益遭受重大损害的，对直接责任人员，应当依照刑法第二百七十三条的规定，以挪用特定款物罪追究刑事责任；国家工作人员利用职务上的便利，挪用失业保险基金和下岗职工基本生活保障资金归个人使用，构成犯罪的，应当依照刑法第三百八十四条的规定，以挪用公款罪追究刑事责任。"⟩
     methods := [.literal]
     conclusion := "失业保险基金与下岗职工基本生活保障资金均属最高检批复明确认定的专项民生保障资金。"
     scopeNote := "贪污罪与挪用类犯罪中关于其他社会保险基金的特定款物认定范围差异另依高检发释字〔2017〕1号区分。" },
   [.unemploymentInsuranceFund, .laidOffBasicLivingFund]⟩

@[legal_model] def spp2003ReliefFundKindTerms :
    LegalModel.EnumerationMapping spp2003ReliefFundKinds :=
  { entries := [
      ("失业保险基金", [.unemploymentInsuranceFund]),
      ("下岗职工基本生活保障资金", [.laidOffBasicLivingFund])] }

/-- 依《高检发释字〔2003〕1号》将失业保险基金和下岗职工基本生活保障资金归入第273条“救济”款物类别。 -/
@[legal_model] def classifySpp2003FundAsRelief :
    LegalModel (Spp2003ReliefFundKind → SpecificReliefCategory) :=
  ⟨{ source := spp2003ReliefFundKinds.reading.source
     supporting := [⟨specificReliefCategories.reading.source, .relatedProvision, "刑法第273条‘救济款物’法定类目。"⟩]
     methods := [.literal, .systematic]
     conclusion := "挪用失业保险基金和下岗职工基本生活保障资金属于挪用第273条所称救济款物。"
     scopeNote := "仅确立客体归入救济款物；具体定罪仍须区分单位公用挪用（第273条）与国家工作人员挪归个人使用（第384条）。" },
   fun
   | .unemploymentInsuranceFund => .generalRelief
   | .laidOffBasicLivingFund => .generalRelief⟩

/-- 第273条挪用特定款物罪与第384条挪用公款罪的分流路由。 -/
@[legal_model, legal_non_action] inductive Art273Or384Route where
  | art273SpecificReliefMisappropriation
  | art384PublicFundsMisappropriation
  deriving DecidableEq, Repr

@[legal_model] def art273Or384Routes : LegalModel (List Art273Or384Route) :=
  ⟨{ source := spp2003ReliefFundKinds.reading.source
     supporting := [
       ⟨specificReliefCategories.reading.source, .relatedProvision, "第273条挪用特定款物罪追责直接责任人员。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 384 "2"
        "挪用用于救灾、抢险、防汛、优抚、扶贫、移民、救济款物归个人使用的，从重处罚。",
        .relatedProvision, "国家工作人员挪用特定款物归个人使用依第384条挪用公款罪从重处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "挪用特定款物作其他单位公务用途（非归个人使用）致重大损害的，按第273条对直接责任人员定罪；国家工作人员利用职务便利挪归个人使用的，按第384条挪用公款罪（并依第384条第2款从重）论处。"
     scopeNote := "非国家工作人员利用职务便利挪用本单位特定款物归个人使用构成犯罪的，另由第272条挪用资金罪规制。" },
   [.art273SpecificReliefMisappropriation, .art384PublicFundsMisappropriation]⟩

@[legal_model] def art273Or384RouteTerms : LegalModel.EnumerationMapping art273Or384Routes :=
  { entries := [
      ("以挪用特定款物罪追究刑事责任", [.art273SpecificReliefMisappropriation]),
      ("以挪用公款罪追究刑事责任", [.art384PublicFundsMisappropriation])] }

/-- 第273条及《高检发释字〔2003〕1号》案件事实。 -/
@[legal_model] structure Art273Facts where
  statutoryCategory : SpecificReliefCategory → FactStatus
  spp2003Fund : Spp2003ReliefFundKind → FactStatus
  isDirectlyResponsiblePerson : FactStatus
  isStateFunctionaryPersonalUse : FactStatus
  circumstancesSerious : FactStatus
  majorHarmToStateAndPeople : FactStatus
  circumstancesEspeciallySerious : FactStatus
  art384CrimeConstituted : FactStatus

/-- 核验涉案财物是否属于第273条七类特定款物或《高检发释字〔2003〕1号》认定的救济款物。 -/
@[legal_model] def art273QualifyingObject (f : Art273Facts) : FactStatus :=
  let directSeven :=
    (f.statutoryCategory .disasterRelief).or
      ((f.statutoryCategory .emergencyRescue).or
        ((f.statutoryCategory .floodControl).or
          ((f.statutoryCategory .specialCare).or
            ((f.statutoryCategory .povertyAlleviation).or
              ((f.statutoryCategory .resettlement).or
                (f.statutoryCategory .generalRelief))))))
  let sppRelief :=
    (match classifySpp2003FundAsRelief.expected .unemploymentInsuranceFund with
     | .generalRelief => f.spp2003Fund .unemploymentInsuranceFund
     | _ => .negated).or
    (match classifySpp2003FundAsRelief.expected .laidOffBasicLivingFund with
     | .generalRelief => f.spp2003Fund .laidOffBasicLivingFund
     | _ => .negated)
  directSeven.or sppRelief

/-- 第273条定罪分流与两档自由刑核定：
- 国家工作人员利用职务便利挪用特定款物归个人使用（`isStateFunctionaryPersonalUse = .established`）：转依第384条挪用公款罪定罪（第273条刑档返回 `none`）；
- 非归个人使用的特定款物公用挪用（`isStateFunctionaryPersonalUse = .negated`）：对直接责任人员核验“情节严重”与“致使国家和人民群众利益遭受重大损害”，成立时按是否“情节特别严重”在 `upToThreeYearsBand` 与 `threeToSevenYearsBand` 间唯一选档。 -/
@[legal_model] def art273RoutingAndSentencing :
    LegalModel (Art273Facts → FactStatus × Option Art273Or384Route × Option ThreeSevenCustodialBand) :=
  ⟨{ source := specificReliefCategories.reading.source
     supporting := [
       ⟨spp2003ReliefFundKinds.reading.source, .authoritativeInterpretation,
        "失业保险基金和下岗职工基本生活保障资金归入救济款物及公用／个人使用分流规则。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 384 "2"
        "挪用用于救灾、抢险、防汛、优抚、扶贫、移民、救济款物归个人使用的，从重处罚。",
        .relatedProvision, "挪归个人使用转入第384条从重处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "客体不属七类特定款物（含两类社保保障金）时一律否定；客体适格时，按是否系国家工作人员挪归个人使用严格分流第384条与第273条。"
     scopeNote := "第273条仅处罚直接责任人员且不设单位罚金或个人罚金；第384条具体刑档（五年以下／五年以上／十年以上或无期）由第八章贪污贿赂模块另核。"
     externalFacts := ["款物特定用途类别、直接责任人员身份或国家工作人员挪归个人使用事实、情节严重／特别严重及重大损害结果。"] },
   fun f =>
     let obj := art273QualifyingObject f
     if obj = .negated then (.negated, none, none)
     else
       match f.isStateFunctionaryPersonalUse with
       | .undetermined => (.undetermined, none, none)
       | .established =>
         let conv384 := obj.and f.art384CrimeConstituted
         if conv384 = .established then
           (.established, some .art384PublicFundsMisappropriation, none)
         else
           (conv384, none, none)
       | .negated =>
         let conv273 := FactStatus.all [
           obj,
           f.isDirectlyResponsiblePerson,
           progressiveScaleCheck f.circumstancesSerious f.circumstancesEspeciallySerious,
           f.majorHarmToStateAndPeople]
         if conv273 = .established then
           match f.circumstancesEspeciallySerious with
           | .negated =>
             (.established, some .art273SpecificReliefMisappropriation, some .upToThreeYearsBand)
           | .established =>
             (.established, some .art273SpecificReliefMisappropriation, some .threeToSevenYearsBand)
           | .undetermined =>
             (.established, some .art273SpecificReliefMisappropriation, none)
         else
           (conv273, none, none)⟩

/-- 第273、275、276条共用两档自由刑整月数上下限及 ±1 月边界核验。 -/
theorem threeSevenMonthBounds_edges :
    threeSevenMonthBounds.expected .upToThreeYearsBand = (0, 36) ∧
    threeSevenMonthBounds.expected .threeToSevenYearsBand = (36, 84) ∧
    withinMonthBounds.expected (threeSevenMonthBounds.expected .upToThreeYearsBand) 0 = true ∧
    withinMonthBounds.expected (threeSevenMonthBounds.expected .upToThreeYearsBand) 36 = true ∧
    withinMonthBounds.expected (threeSevenMonthBounds.expected .upToThreeYearsBand) 37 = false ∧
    withinMonthBounds.expected (threeSevenMonthBounds.expected .threeToSevenYearsBand) 35 = false ∧
    withinMonthBounds.expected (threeSevenMonthBounds.expected .threeToSevenYearsBand) 36 = true ∧
    withinMonthBounds.expected (threeSevenMonthBounds.expected .threeToSevenYearsBand) 84 = true ∧
    withinMonthBounds.expected (threeSevenMonthBounds.expected .threeToSevenYearsBand) 85 = false := by
  decide

/-- 《高检发释字〔2003〕1号》社保与生活保障资金归入“救济款物”核验定理：
即便第273条字面七类标签均未直接勾选（`.negated`），只要涉案系失业保险基金或下岗职工基本生活保障资金，即作为“救济款物”满足第273条客体要件。 -/
theorem art273_spp2003_social_security_relief_inclusion (f : Art273Facts)
    (hResp : f.isDirectlyResponsiblePerson = .established)
    (hNotPers : f.isStateFunctionaryPersonalUse = .negated)
    (hSer : f.circumstancesSerious = .established)
    (hHarm : f.majorHarmToStateAndPeople = .established)
    (hNotEsp : f.circumstancesEspeciallySerious = .negated) :
    classifySpp2003FundAsRelief.expected .unemploymentInsuranceFund = .generalRelief ∧
    classifySpp2003FundAsRelief.expected .laidOffBasicLivingFund = .generalRelief ∧
    art273RoutingAndSentencing.expected
      { f with
        statutoryCategory := fun _ => .negated
        spp2003Fund := fun
          | .unemploymentInsuranceFund => .established
          | .laidOffBasicLivingFund => .negated } =
      (.established, some .art273SpecificReliefMisappropriation, some .upToThreeYearsBand) ∧
    art273RoutingAndSentencing.expected
      { f with
        statutoryCategory := fun _ => .negated
        spp2003Fund := fun
          | .unemploymentInsuranceFund => .negated
          | .laidOffBasicLivingFund => .established } =
      (.established, some .art273SpecificReliefMisappropriation, some .upToThreeYearsBand) := by
  refine ⟨rfl, rfl, ?_, ?_⟩
  · simp [art273RoutingAndSentencing, art273QualifyingObject, classifySpp2003FundAsRelief,
      progressiveScaleCheck, FactStatus.all, FactStatus.and, FactStatus.or,
      hResp, hNotPers, hSer, hHarm, hNotEsp]
  · simp [art273RoutingAndSentencing, art273QualifyingObject, classifySpp2003FundAsRelief,
      progressiveScaleCheck, FactStatus.all, FactStatus.and, FactStatus.or,
      hResp, hNotPers, hSer, hHarm, hNotEsp]

/-- 第273条公用挪用特定款物罪两档处断充要刻画定理。 -/
theorem art273_official_diversion_iff (f : Art273Facts) (band : ThreeSevenCustodialBand) :
    art273RoutingAndSentencing.expected f =
        (.established, some .art273SpecificReliefMisappropriation, some band) ↔
      art273QualifyingObject f = .established ∧
      f.isStateFunctionaryPersonalUse = .negated ∧
      f.isDirectlyResponsiblePerson = .established ∧
      f.circumstancesSerious = .established ∧
      f.majorHarmToStateAndPeople = .established ∧
      ((band = .upToThreeYearsBand ∧ f.circumstancesEspeciallySerious = .negated) ∨
       (band = .threeToSevenYearsBand ∧ f.circumstancesEspeciallySerious = .established)) := by
  unfold art273RoutingAndSentencing
  dsimp only
  cases art273QualifyingObject f
  · cases f.isStateFunctionaryPersonalUse
    · cases f.art384CrimeConstituted <;> simp [FactStatus.and]
    · cases f.isDirectlyResponsiblePerson <;>
        cases f.circumstancesSerious <;>
        cases f.circumstancesEspeciallySerious <;>
        cases f.majorHarmToStateAndPeople <;>
        cases band <;>
        simp [progressiveScaleCheck, FactStatus.all, FactStatus.and]
    · simp
  · simp
  · cases f.isStateFunctionaryPersonalUse
    · cases f.art384CrimeConstituted <;> simp [FactStatus.and]
    · cases f.isDirectlyResponsiblePerson <;>
        cases f.circumstancesSerious <;>
        cases f.circumstancesEspeciallySerious <;>
        cases f.majorHarmToStateAndPeople <;>
        simp [progressiveScaleCheck, FactStatus.all, FactStatus.and]
    · simp

/-- 第273条与第384条（国家工作人员挪归个人使用）分流充要条件及矛盾／未决失败关闭定理。 -/
theorem art273_vs_art384_personal_use_redirect_iff (f : Art273Facts) :
    (art273RoutingAndSentencing.expected f =
        (.established, some .art384PublicFundsMisappropriation, none) ↔
      art273QualifyingObject f = .established ∧
      f.isStateFunctionaryPersonalUse = .established ∧
      f.art384CrimeConstituted = .established) ∧
    art273RoutingAndSentencing.expected
      { f with
        statutoryCategory := fun _ => .negated
        spp2003Fund := fun _ => .negated } = (.negated, none, none) ∧
    art273RoutingAndSentencing.expected
      { f with
        statutoryCategory := fun _ => .established
        isStateFunctionaryPersonalUse := .undetermined } = (.undetermined, none, none) ∧
    art273RoutingAndSentencing.expected
      { f with
        statutoryCategory := fun _ => .established
        isStateFunctionaryPersonalUse := .negated
        isDirectlyResponsiblePerson := .established
        circumstancesSerious := .negated
        circumstancesEspeciallySerious := .established
        majorHarmToStateAndPeople := .established } = (.undetermined, none, none) := by
  refine ⟨?_, rfl, ?_, ?_⟩
  · unfold art273RoutingAndSentencing
    dsimp only
    cases art273QualifyingObject f
    · cases f.isStateFunctionaryPersonalUse
      · cases f.art384CrimeConstituted <;> simp [FactStatus.and]
      · simp only [reduceCtorEq, ↓reduceIte]
        split
        · cases f.circumstancesEspeciallySerious <;> simp
        · simp
      · simp
    · simp
    · cases f.isStateFunctionaryPersonalUse
      · cases f.art384CrimeConstituted <;> simp [FactStatus.and]
      · simp only [reduceCtorEq, ↓reduceIte]
        split
        · cases f.circumstancesEspeciallySerious <;> simp
        · simp
      · simp
  · simp [art273RoutingAndSentencing, art273QualifyingObject, FactStatus.or]
  · simp [art273RoutingAndSentencing, art273QualifyingObject, progressiveScaleCheck,
      FactStatus.all, FactStatus.and, FactStatus.or]

/-! ## 五、第275条与第276条：故意毁坏财物罪 vs. 破坏生产经营罪的目的—客体分流、非监禁刑差异与“严重情节”档位错位 -/

/-- 第276条明列的两类个人主观目的。 -/
@[legal_model, legal_non_action] inductive Art276PersonalPurpose where
  | ventingAngerOrRetaliation
  | otherPersonalPurpose
  deriving DecidableEq, Repr

@[legal_model] def art276PersonalPurposes : LegalModel (List Art276PersonalPurpose) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 276 "1"
        "由于泄愤报复或者其他个人目的，毁坏机器设备、残害耕畜或者以其他方法破坏生产经营的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上七年以下有期徒刑。"
     methods := [.literal]
     conclusion := "破坏生产经营罪以‘由于泄愤报复或者其他个人目的’作为法定主观目的要件。"
     scopeNote := "不具有泄愤报复或其他个人目的而单纯故意毁损非生产经营财物的，不构成第276条犯罪。" },
   [.ventingAngerOrRetaliation, .otherPersonalPurpose]⟩

@[legal_model] def art276PersonalPurposeTerms :
    LegalModel.EnumerationMapping art276PersonalPurposes :=
  { entries := [
      ("泄愤报复", [.ventingAngerOrRetaliation]),
      ("其他个人目的", [.otherPersonalPurpose])] }

/-- 第276条明列的三类破坏生产经营行为方式。 -/
@[legal_model, legal_non_action] inductive Art276SabotageMethod where
  | destroyMachineryEquipment
  | maimDraftAnimals
  | otherMethodSabotagingProduction
  deriving DecidableEq, Repr

@[legal_model] def art276SabotageMethods : LegalModel (List Art276SabotageMethod) :=
  ⟨{ source := art276PersonalPurposes.reading.source
     methods := [.literal]
     conclusion := "破坏生产经营行为包括毁坏机器设备、残害耕畜以及以其他方法破坏正在进行或待进行的生产经营活动。"
     scopeNote := "虽系机器设备或牲畜，但已脱离生产经营流通或系报废闲置财物、不涉及破坏生产经营的，归入第275条一般财物毁损评价。" },
   [.destroyMachineryEquipment, .maimDraftAnimals, .otherMethodSabotagingProduction]⟩

@[legal_model] def art276SabotageMethodTerms :
    LegalModel.EnumerationMapping art276SabotageMethods :=
  { entries := [
      ("毁坏机器设备", [.destroyMachineryEquipment]),
      ("残害耕畜", [.maimDraftAnimals]),
      ("以其他方法破坏生产经营", [.otherMethodSabotagingProduction])] }

/-- 第275条故意毁坏财物罪与第276条破坏生产经营罪的定罪分流枚举。 -/
@[legal_model, legal_non_action] inductive DestructionOrSabotageCharge where
  | art275PropertyDestruction
  | art276SabotagingProduction
  deriving DecidableEq, Repr

@[legal_model] def destructionOrSabotageCharges :
    LegalModel (List DestructionOrSabotageCharge) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 275 "1"
        "故意毁坏公私财物，数额较大或者有其他严重情节的，处三年以下有期徒刑、拘役或者罚金；数额巨大或者有其他特别严重情节的，处三年以上七年以下有期徒刑。"
     supporting := [⟨art276PersonalPurposes.reading.source, .relatedProvision, "第276条破坏生产经营罪特别规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "故意毁损行为在第275条一般毁坏公私财物与第276条出于泄愤报复或个人目的破坏生产经营之间按特别法与一般法关系分流。"
     scopeNote := "若毁损行为危及公共安全构成放火、决水、爆炸、破坏交通工具或易燃易爆设备等危害公共安全犯罪的，由刑法分则第二章优先规制。" },
   [.art275PropertyDestruction, .art276SabotagingProduction]⟩

@[legal_model] def destructionOrSabotageChargeTerms :
    LegalModel.EnumerationMapping destructionOrSabotageCharges :=
  { entries := [
      ("故意毁坏公私财物", [.art275PropertyDestruction]),
      ("破坏生产经营", [.art276SabotagingProduction])] }

/-- 第275条与第276条第一档（三年以下档）的法定非徒刑选项差异：
第275条第一档配置“或者罚金”（单处罚金），第276条第一档配置“或者管制”（两档均无罚金）。 -/
@[legal_model, legal_non_action] inductive DestructionBasicModality where
  | imprisonmentDetentionOrStandaloneFine
  | imprisonmentDetentionOrPublicSurveillance
  deriving DecidableEq, Repr

@[legal_model] def destructionBasicModalities :
    LegalModel (List DestructionBasicModality) :=
  ⟨{ source := destructionOrSabotageCharges.reading.source
     supporting := [⟨art276PersonalPurposes.reading.source, .relatedProvision, "第276条基础档配置管制而非罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第275条基础档可单处罚金，第276条基础档可处管制而无罚金；两条加重档（三至七年）均仅规定有期徒刑而无附加罚金。"
     scopeNote := "用于精确刻画两条在相同有期徒刑月数上限下的附加／替代刑种差异。" },
   [.imprisonmentDetentionOrStandaloneFine, .imprisonmentDetentionOrPublicSurveillance]⟩

@[legal_model] def destructionBasicModalityTerms :
    LegalModel.EnumerationMapping destructionBasicModalities :=
  { entries := [
      ("处三年以下有期徒刑、拘役或者罚金", [.imprisonmentDetentionOrStandaloneFine]),
      ("处三年以下有期徒刑、拘役或者管制", [.imprisonmentDetentionOrPublicSurveillance])] }

/-- 第275条与第276条对比分流核验事实。 -/
@[legal_model] structure DestructionOrSabotageFacts where
  intentionalPropertyDestruction : FactStatus
  targetsProductionOrOperations : FactStatus
  personalPurpose : Art276PersonalPurpose → FactStatus
  sabotageMethod : Art276SabotageMethod → FactStatus
  amountRelativelyLarge : FactStatus
  amountHuge : FactStatus
  seriousCircumstances : FactStatus
  especiallySeriousCircumstances : FactStatus

/-- 核验是否满足第276条“由于泄愤报复或者其他个人目的”且针对生产经营实施破坏的特别分流轴
（`retaliatoryOrPersonalPurposeOnProduction`）。 -/
@[legal_model] def retaliatoryOrPersonalPurposeOnProduction
    (f : DestructionOrSabotageFacts) : FactStatus :=
  FactStatus.all [
    f.targetsProductionOrOperations,
    (f.personalPurpose .ventingAngerOrRetaliation).or (f.personalPurpose .otherPersonalPurpose),
    (f.sabotageMethod .destroyMachineryEquipment).or
      ((f.sabotageMethod .maimDraftAnimals).or
        (f.sabotageMethod .otherMethodSabotagingProduction))]

/-- 第275条故意毁坏财物罪独立评价与量刑模型（当不构成第276条破坏生产经营特别要件时适用）：
- 入罪门槛：数额较大 `∨` 其他严重情节（对数额与情节两条递进轴分别执行一致性核验）；
- 升档门槛：数额巨大 `∨` 其他特别严重情节 → `(threeToSevenYearsBand, none)`；否则 → `(upToThreeYearsBand, some .imprisonmentDetentionOrStandaloneFine)`。 -/
@[legal_model] def art275Sentencing :
    LegalModel (DestructionOrSabotageFacts →
      FactStatus × Option (ThreeSevenCustodialBand × Option DestructionBasicModality)) :=
  ⟨{ source := destructionOrSabotageCharges.reading.source
     supporting := [⟨art276PersonalPurposes.reading.source, .relatedProvision, "排除出于泄愤报复等个人目的破坏生产经营的特别情形。"⟩]
     methods := [.literal, .systematic]
     conclusion := "非属泄愤报复等个人目的破坏生产经营的故意毁坏公私财物行为，满足数额较大或其他严重情节即入第一档（可单处罚金），满足数额巨大或其他特别严重情节升入三至七年有期徒刑档（无罚金）。"
     scopeNote := "若数额较大被否定而数额巨大成立，或严重情节被否定而特别严重情节成立，均按记录矛盾返回未决与空档位。"
     externalFacts := ["故意毁坏财物事实、是否涉个人目的破坏生产经营、毁损财物数额等级及情节严重／特别严重认定。"] },
   fun f =>
     match retaliatoryOrPersonalPurposeOnProduction f with
     | .established => (.negated, none)
     | .undetermined =>
       if f.intentionalPropertyDestruction = .negated then (.negated, none)
       else (.undetermined, none)
     | .negated =>
       let amtScale := progressiveScaleCheck f.amountRelativelyLarge f.amountHuge
       let cirScale := progressiveScaleCheck f.seriousCircumstances f.especiallySeriousCircumstances
       let amtContradiction := decide (f.amountRelativelyLarge = .negated ∧ f.amountHuge = .established)
       let cirContradiction := decide (f.seriousCircumstances = .negated ∧ f.especiallySeriousCircumstances = .established)
       if amtContradiction || cirContradiction then
         (.undetermined, none)
       else
         let conv := f.intentionalPropertyDestruction.and (amtScale.or cirScale)
         if conv = .established then
           match f.amountHuge.or f.especiallySeriousCircumstances with
           | .established => (.established, some (.threeToSevenYearsBand, none))
           | .negated =>
             (.established,
              some (.upToThreeYearsBand, some .imprisonmentDetentionOrStandaloneFine))
           | .undetermined => (.established, none)
         else
           (conv, none)⟩

/-- 第276条破坏生产经营罪独立评价与量刑模型：
满足“由于泄愤报复或者其他个人目的＋毁坏机器设备、残害耕畜或者以其他方法破坏生产经营”即构成第一档（0至36个月或管制，无罚金）；
“情节严重”成立时直接升入第二档（36至84个月有期徒刑，无罚金）。 -/
@[legal_model] def art276Sentencing :
    LegalModel (DestructionOrSabotageFacts →
      FactStatus × Option (ThreeSevenCustodialBand × Option DestructionBasicModality)) :=
  ⟨{ source := art276PersonalPurposes.reading.source
     supporting := [⟨destructionOrSabotageCharges.reading.source, .relatedProvision, "与第275条一般故意毁坏财物罪的界面对照。"⟩]
     methods := [.literal, .systematic]
     conclusion := "出于泄愤报复或其他个人目的针对生产经营实施三类破坏方法之一即满足第276条构成要件；‘情节严重’在本条直接作为三至七年加重档触发条件。"
     scopeNote := "情节显著轻微危害不大的依刑法总则第13条但书出罪（外部证据核定后反映于破坏生产经营要件）；本条两档均无法定罚金。"
     externalFacts := ["泄愤报复或其他个人目的、针对生产经营实施破坏事实及情节是否严重。"] },
   fun f =>
     let conv := retaliatoryOrPersonalPurposeOnProduction f
     if conv = .established then
       match f.seriousCircumstances with
       | .negated =>
         (.established,
          some (.upToThreeYearsBand, some .imprisonmentDetentionOrPublicSurveillance))
       | .established =>
         (.established, some (.threeToSevenYearsBand, none))
       | .undetermined => (.established, none)
     else
       (conv, none)⟩

/-- 第275条与第276条统一分流及罚金可用性核定模型：
输出 `(定罪状态, 罪名路由, 两档自由刑区间, 是否允许判处罚金)`（其中仅第275条基础档允许单处罚金 `true`，第275条加重档与第276条全两档均为 `false`，且两罪均无并处罚金）。 -/
@[legal_model] def destructionVsSabotageBifurcation :
    LegalModel (DestructionOrSabotageFacts →
      FactStatus × Option DestructionOrSabotageCharge × Option ThreeSevenCustodialBand × Bool) :=
  ⟨{ source := art276PersonalPurposes.reading.source
     supporting := [⟨destructionOrSabotageCharges.reading.source, .relatedProvision, "第275条故意毁坏财物罪分流分支。"⟩]
     methods := [.literal, .systematic]
     conclusion := "以retaliatoryOrPersonalPurposeOnProduction作为精确分流轴：成立时归入第276条（两档均无罚金），否定时归入第275条（仅基础档允许单处罚金，加重档无罚金）。"
     scopeNote := "分流轴未决且无法排除两罪时保持未决（fail-closed）。" },
   fun f =>
     match retaliatoryOrPersonalPurposeOnProduction f with
     | .established =>
       let r276 := art276Sentencing.expected f
       match r276.2 with
       | some (band, _) => (.established, some .art276SabotagingProduction, some band, false)
       | none => (r276.1, some .art276SabotagingProduction, none, false)
     | .negated =>
       let r275 := art275Sentencing.expected f
       if r275.1 = .established then
         match r275.2 with
         | some (band, some .imprisonmentDetentionOrStandaloneFine) =>
           (.established, some .art275PropertyDestruction, some band, true)
         | some (band, _) =>
           (.established, some .art275PropertyDestruction, some band, false)
         | none =>
           (.established, some .art275PropertyDestruction, none, false)
       else
         (r275.1, none, none, false)
     | .undetermined =>
       if f.intentionalPropertyDestruction = .negated then (.negated, none, none, false)
       else (.undetermined, none, none, false)⟩

/-- 第275条故意毁坏财物罪两档量刑充要刻画定理。 -/
theorem art275Sentencing_iff (f : DestructionOrSabotageFacts) :
    (art275Sentencing.expected f =
        (.established, some (.upToThreeYearsBand, some .imprisonmentDetentionOrStandaloneFine)) ↔
      retaliatoryOrPersonalPurposeOnProduction f = .negated ∧
      f.intentionalPropertyDestruction = .established ∧
      (f.amountRelativelyLarge = .established ∨ f.seriousCircumstances = .established) ∧
      f.amountHuge = .negated ∧
      f.especiallySeriousCircumstances = .negated) ∧
    (art275Sentencing.expected f =
        (.established, some (.threeToSevenYearsBand, none)) ↔
      retaliatoryOrPersonalPurposeOnProduction f = .negated ∧
      f.intentionalPropertyDestruction = .established ∧
      ¬(f.amountRelativelyLarge = .negated ∧ f.amountHuge = .established) ∧
      ¬(f.seriousCircumstances = .negated ∧ f.especiallySeriousCircumstances = .established) ∧
      (f.amountRelativelyLarge = .established ∨ f.seriousCircumstances = .established) ∧
      (f.amountHuge = .established ∨ f.especiallySeriousCircumstances = .established)) := by
  unfold art275Sentencing
  dsimp only
  cases retaliatoryOrPersonalPurposeOnProduction f
  · simp
  · cases f.intentionalPropertyDestruction <;>
      cases f.amountRelativelyLarge <;>
      cases f.amountHuge <;>
      cases f.seriousCircumstances <;>
      cases f.especiallySeriousCircumstances <;>
      simp [progressiveScaleCheck, FactStatus.and, FactStatus.or]
  · cases f.intentionalPropertyDestruction <;> simp

/-- 第275条单处罚金仅限基础档且矛盾记录失败关闭定理：
任何达到“数额巨大”或“其他特别严重情节”升入三至七年档的第275条案件，罚金可用性恒降为 `false`；数额或情节等级倒挂矛盾时返回 `.undetermined`。 -/
theorem art275_standalone_fine_only_in_basic_tier (f : DestructionOrSabotageFacts) :
    ((destructionVsSabotageBifurcation.expected f).2.2.2 = true ↔
      art275Sentencing.expected f =
        (.established, some (.upToThreeYearsBand, some .imprisonmentDetentionOrStandaloneFine))) ∧
    art275Sentencing.expected
      { f with
        targetsProductionOrOperations := .negated
        intentionalPropertyDestruction := .established
        amountRelativelyLarge := .negated
        amountHuge := .established
        seriousCircumstances := .established
        especiallySeriousCircumstances := .negated } = (.undetermined, none) ∧
    art275Sentencing.expected
      { f with
        targetsProductionOrOperations := .negated
        intentionalPropertyDestruction := .established
        amountRelativelyLarge := .established
        amountHuge := .negated
        seriousCircumstances := .negated
        especiallySeriousCircumstances := .established } = (.undetermined, none) := by
  refine ⟨?_, rfl, rfl⟩
  unfold destructionVsSabotageBifurcation art275Sentencing art276Sentencing
  dsimp only
  cases retaliatoryOrPersonalPurposeOnProduction f
  · cases f.seriousCircumstances <;> simp
  · cases f.intentionalPropertyDestruction <;>
      cases f.amountRelativelyLarge <;>
      cases f.amountHuge <;>
      cases f.seriousCircumstances <;>
      cases f.especiallySeriousCircumstances <;>
      simp [progressiveScaleCheck, FactStatus.and, FactStatus.or]
  · cases f.intentionalPropertyDestruction <;> simp

/-- 第276条破坏生产经营罪两档处断充要刻画定理。 -/
theorem art276Sentencing_iff (f : DestructionOrSabotageFacts) :
    (art276Sentencing.expected f =
        (.established, some (.upToThreeYearsBand, some .imprisonmentDetentionOrPublicSurveillance)) ↔
      f.targetsProductionOrOperations = .established ∧
      (f.personalPurpose .ventingAngerOrRetaliation = .established ∨
       f.personalPurpose .otherPersonalPurpose = .established) ∧
      (f.sabotageMethod .destroyMachineryEquipment = .established ∨
       f.sabotageMethod .maimDraftAnimals = .established ∨
       f.sabotageMethod .otherMethodSabotagingProduction = .established) ∧
      f.seriousCircumstances = .negated) ∧
    (art276Sentencing.expected f =
        (.established, some (.threeToSevenYearsBand, none)) ↔
      f.targetsProductionOrOperations = .established ∧
      (f.personalPurpose .ventingAngerOrRetaliation = .established ∨
       f.personalPurpose .otherPersonalPurpose = .established) ∧
      (f.sabotageMethod .destroyMachineryEquipment = .established ∨
       f.sabotageMethod .maimDraftAnimals = .established ∨
       f.sabotageMethod .otherMethodSabotagingProduction = .established) ∧
      f.seriousCircumstances = .established) := by
  have hSabIff :
      retaliatoryOrPersonalPurposeOnProduction f = .established ↔
        f.targetsProductionOrOperations = .established ∧
        (f.personalPurpose .ventingAngerOrRetaliation = .established ∨
         f.personalPurpose .otherPersonalPurpose = .established) ∧
        (f.sabotageMethod .destroyMachineryEquipment = .established ∨
         f.sabotageMethod .maimDraftAnimals = .established ∨
         f.sabotageMethod .otherMethodSabotagingProduction = .established) := by
    simp [retaliatoryOrPersonalPurposeOnProduction, FactStatus.all,
      FactStatus.and_eq_established_iff, either]
  have hRhs (X : Prop) :
      (f.targetsProductionOrOperations = .established ∧
       (f.personalPurpose .ventingAngerOrRetaliation = .established ∨
        f.personalPurpose .otherPersonalPurpose = .established) ∧
       (f.sabotageMethod .destroyMachineryEquipment = .established ∨
        f.sabotageMethod .maimDraftAnimals = .established ∨
        f.sabotageMethod .otherMethodSabotagingProduction = .established) ∧
       X) ↔
      (retaliatoryOrPersonalPurposeOnProduction f = .established ∧ X) := by
    simp only [hSabIff, and_assoc]
  unfold art276Sentencing
  dsimp only
  constructor <;>
  · rw [hRhs]
    cases retaliatoryOrPersonalPurposeOnProduction f <;>
      cases f.seriousCircumstances <;>
      simp

/-- 第275条与第276条严格目的—生产经营分流互斥与无罚金边界定理：
1. 当 `retaliatoryOrPersonalPurposeOnProduction` 成立时，第275条恒为 `.negated`，统一分流至第276条且两档均不允许判处罚金（`allowsFine = false`）；
2. 当 `retaliatoryOrPersonalPurposeOnProduction` 被否定时，第276条恒为 `.negated`，故意毁坏财物达数额较大或严重情节时归入第275条。 -/
theorem art275_vs_art276_purpose_production_bifurcation (f : DestructionOrSabotageFacts) :
    (retaliatoryOrPersonalPurposeOnProduction f = .established →
      art275Sentencing.expected f = (.negated, none) ∧
      (destructionVsSabotageBifurcation.expected f).2.1 = some .art276SabotagingProduction ∧
      (destructionVsSabotageBifurcation.expected f).2.2.2 = false) ∧
    (retaliatoryOrPersonalPurposeOnProduction f = .negated →
      art276Sentencing.expected f = (.negated, none) ∧
      ((destructionVsSabotageBifurcation.expected f).1 = .established →
        (destructionVsSabotageBifurcation.expected f).2.1 = some .art275PropertyDestruction)) := by
  constructor
  · intro hEst
    unfold destructionVsSabotageBifurcation
    unfold art275Sentencing art276Sentencing
    dsimp only
    rw [hEst]
    cases f.seriousCircumstances <;> simp
  · intro hNeg
    unfold destructionVsSabotageBifurcation
    unfold art275Sentencing art276Sentencing
    dsimp only
    rw [hNeg]
    refine ⟨rfl, ?_⟩
    cases f.intentionalPropertyDestruction <;>
      cases f.amountRelativelyLarge <;>
      cases f.amountHuge <;>
      cases f.seriousCircumstances <;>
      cases f.especiallySeriousCircumstances <;>
      simp [progressiveScaleCheck, FactStatus.and, FactStatus.or]

/-- 第275条与第276条关于“严重情节”的档位错位对比定理：
在均满足“严重情节”（`seriousCircumstances = .established`）且均未达“数额巨大／特别严重情节”（`amountHuge = .negated, especiallySeriousCircumstances = .negated`）的同等级情节事实下：
1. 若不具有泄愤报复等个人目的或非针对生产经营（归入第275条），行为人处于**第一档（0至36个月，可单处罚金）**；
2. 若出于泄愤报复等个人目的毁坏机器设备／残害耕畜破坏生产经营（归入第276条），行为人直接升入**第二档（36至84个月有期徒刑，无罚金）**。 -/
theorem art275_vs_art276_serious_circumstances_tier_shift (f : DestructionOrSabotageFacts) :
    let base : DestructionOrSabotageFacts := {
      f with
      intentionalPropertyDestruction := .established
      personalPurpose := fun _ => .established
      sabotageMethod := fun _ => .established
      amountRelativelyLarge := .negated
      amountHuge := .negated
      seriousCircumstances := .established
      especiallySeriousCircumstances := .negated
    }
    destructionVsSabotageBifurcation.expected
      { base with targetsProductionOrOperations := .negated } =
      (.established, some .art275PropertyDestruction, some .upToThreeYearsBand, true) ∧
    destructionVsSabotageBifurcation.expected
      { base with targetsProductionOrOperations := .established } =
      (.established, some .art276SabotagingProduction, some .threeToSevenYearsBand, false) := by
  refine ⟨rfl, rfl⟩

/-! ## 六、辅助函数穷举与法源条号防漂移编译期回归 -/

example :
    progressiveScaleCheck .established .negated = .established ∧
    progressiveScaleCheck .established .established = .established ∧
    progressiveScaleCheck .established .undetermined = .established ∧
    progressiveScaleCheck .negated .negated = .negated ∧
    progressiveScaleCheck .negated .undetermined = .negated ∧
    progressiveScaleCheck .negated .established = .undetermined ∧
    progressiveScaleCheck .undetermined .negated = .undetermined ∧
    progressiveScaleCheck .undetermined .established = .undetermined ∧
    progressiveScaleCheck .undetermined .undetermined = .undetermined := by
  decide

example :
    maxArt272Tier none none = none ∧
    maxArt272Tier (some .upToThreeYearsOrDetention) none = some .upToThreeYearsOrDetention ∧
    maxArt272Tier none (some .upToThreeYearsOrDetention) = some .upToThreeYearsOrDetention ∧
    maxArt272Tier (some .upToThreeYearsOrDetention) (some .preAmendmentXIThreeToTenYears) =
      some .preAmendmentXIThreeToTenYears ∧
    maxArt272Tier (some .preAmendmentXIThreeToTenYears) (some .upToThreeYearsOrDetention) =
      some .preAmendmentXIThreeToTenYears ∧
    maxArt272Tier (some .preAmendmentXIThreeToTenYears) none = some .preAmendmentXIThreeToTenYears ∧
    maxArt272Tier none (some .preAmendmentXIThreeToTenYears) = some .preAmendmentXIThreeToTenYears ∧
    maxArt272Tier (some .upToThreeYearsOrDetention) (some .threeToSevenYears) = some .threeToSevenYears ∧
    maxArt272Tier (some .threeToSevenYears) (some .upToThreeYearsOrDetention) = some .threeToSevenYears ∧
    maxArt272Tier (some .threeToSevenYears) (some .sevenYearsOrMore) = some .sevenYearsOrMore ∧
    maxArt272Tier (some .sevenYearsOrMore) (some .threeToSevenYears) = some .sevenYearsOrMore ∧
    maxArt272Tier (some .sevenYearsOrMore) (some .preAmendmentXIThreeToTenYears) = some .sevenYearsOrMore ∧
    maxArt272Tier (some .preAmendmentXIThreeToTenYears) (some .sevenYearsOrMore) = some .sevenYearsOrMore ∧
    maxArt272Tier (some .sevenYearsOrMore) (some .upToThreeYearsOrDetention) = some .sevenYearsOrMore := by
  decide

-- 锁定全部 LegalModel 主法源与支持法源的条号及款项定位，防止任何条号字面量漂移。
example :
    ([withinMonthBounds.reading.source] ++ withinMonthBounds.supporting ++
     [art270ObjectModes.reading.source] ++ art270ObjectModes.supporting ++
     [art270Tiers.reading.source] ++ art270Tiers.supporting ++
     [art270MonthBounds.reading.source] ++ art270MonthBounds.supporting ++
     [art270SubstantiveConviction.reading.source] ++ art270SubstantiveConviction.supporting ++
     [art270ProsecutableSentencing.reading.source] ++ art270ProsecutableSentencing.supporting ++
     [art271AmountCategories.reading.source] ++ art271AmountCategories.supporting ++
     [art271PreAmendmentXITiers.reading.source] ++ art271PreAmendmentXITiers.supporting ++
     [art271Tiers.reading.source] ++ art271Tiers.supporting ++
     [art271FixedTermBoundsAndLife.reading.source] ++ art271FixedTermBoundsAndLife.supporting ++
     [art271RequiresConcurrentFine.reading.source] ++ art271RequiresConcurrentFine.supporting ++
     [jointOfficeUsageModes.reading.source] ++ jointOfficeUsageModes.supporting ++
     [embezzlementChargeRoutes.reading.source] ++ embezzlementChargeRoutes.supporting ++
     [art271JointChargeAttribution.reading.source] ++ art271JointChargeAttribution.supporting ++
     [art271AmountCategoryAtDate.reading.source] ++ art271AmountCategoryAtDate.supporting ++
     [art271PenaltyForEdition.reading.source] ++ art271PenaltyForEdition.supporting ++
     [art271AmountTierAtDate.reading.source] ++ art271AmountTierAtDate.supporting ++
     [art271Evaluation.reading.source] ++ art271Evaluation.supporting ++
     [art272AmountCategories.reading.source] ++ art272AmountCategories.supporting ++
     [art272UsagePathways.reading.source] ++ art272UsagePathways.supporting ++
     [art272PreAmendmentXITiers.reading.source] ++ art272PreAmendmentXITiers.supporting ++
     [art272Tiers.reading.source] ++ art272Tiers.supporting ++
     [art272MonthBounds.reading.source] ++ art272MonthBounds.supporting ++
     [art272SubjectRoutes.reading.source] ++ art272SubjectRoutes.supporting ++
     [art272PathwayAmountCategoryAtDate.reading.source] ++ art272PathwayAmountCategoryAtDate.supporting ++
     [art272PenaltyForEdition.reading.source] ++ art272PenaltyForEdition.supporting ++
     [art272PathwayTierAtDate.reading.source] ++ art272PathwayTierAtDate.supporting ++
     [art272Evaluation.reading.source] ++ art272Evaluation.supporting ++
     [art272ReturnLeniencies.reading.source] ++ art272ReturnLeniencies.supporting ++
     [art272PreProsecutionReturnGate.reading.source] ++ art272PreProsecutionReturnGate.supporting ++
     [specificReliefCategories.reading.source] ++ specificReliefCategories.supporting ++
     [threeSevenCustodialBands.reading.source] ++ threeSevenCustodialBands.supporting ++
     [threeSevenMonthBounds.reading.source] ++ threeSevenMonthBounds.supporting ++
     [spp2003ReliefFundKinds.reading.source] ++ spp2003ReliefFundKinds.supporting ++
     [classifySpp2003FundAsRelief.reading.source] ++ classifySpp2003FundAsRelief.supporting ++
     [art273Or384Routes.reading.source] ++ art273Or384Routes.supporting ++
     [art273RoutingAndSentencing.reading.source] ++ art273RoutingAndSentencing.supporting ++
     [art276PersonalPurposes.reading.source] ++ art276PersonalPurposes.supporting ++
     [art276SabotageMethods.reading.source] ++ art276SabotageMethods.supporting ++
     [destructionOrSabotageCharges.reading.source] ++ destructionOrSabotageCharges.supporting ++
     [destructionBasicModalities.reading.source] ++ destructionBasicModalities.supporting ++
     [art275Sentencing.reading.source] ++ art275Sentencing.supporting ++
     [art276Sentencing.reading.source] ++ art276Sentencing.supporting ++
     [destructionVsSabotageBifurcation.reading.source] ++ destructionVsSabotageBifurcation.supporting).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
    [(99, "1"),
     (270, "1"), (270, "2"),
     (270, "1"),
     (270, "1"), (99, "1"),
     (270, "1"), (270, "2"),
     (270, "3"), (270, "1"), (270, "2"),
     (271, "1"),
     (271, "1"),
     (271, "1"), (29, "1"), (48, "1"),
     (271, "1"), (271, "1"), (99, "1"),
     (271, "1"), (271, "1"),
     (3, "1"), (1, "1"), (2, "1"),
     (1, "1"), (2, "1"), (271, "2"),
     (3, "1"), (1, "1"), (2, "1"), (382, "1"), (382, "3"),
     (8, "1"), (24, "1"), (11, "1"), (1, "1"), (2, "1"), (3, "1"), (20, "1"),
     (271, "1"), (29, "1"), (48, "1"), (271, "1"),
     (8, "1"), (271, "1"), (271, "1"), (29, "1"), (48, "1"),
     (271, "1"), (271, "2"), (8, "1"),
     (272, "1"),
     (272, "1"),
     (272, "1"),
     (272, "1"), (30, "1"), (48, "1"),
     (272, "1"), (272, "1"), (99, "1"),
     (272, "2"), (272, "1"),
     (11, "2"), (8, "1"), (24, "1"), (5, "1"), (5, "1.1"), (6, "1"), (6, "1.1"),
     (272, "1"), (30, "1"), (48, "1"), (272, "1"),
     (11, "2"), (272, "1"), (272, "1"), (30, "1"), (48, "1"),
     (272, "1"), (272, "2"), (11, "2"),
     (272, "3"),
     (272, "3"), (272, "1"), (272, "2"), (30, "1"), (48, "1"),
     (273, "1"),
     (273, "1"), (275, "1"), (276, "1"),
     (273, "1"), (99, "1"),
     (.body, "1"),
     (.body, "1"), (273, "1"),
     (.body, "1"), (273, "1"), (384, "2"),
     (273, "1"), (.body, "1"), (384, "2"),
     (276, "1"),
     (276, "1"),
     (275, "1"), (276, "1"),
     (275, "1"), (276, "1"),
     (275, "1"), (276, "1"),
     (276, "1"), (275, "1"),
     (276, "1"), (275, "1")] := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.EmbezzlementAndDestruction
