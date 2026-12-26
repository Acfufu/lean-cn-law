import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 刑法分则第一章、第七章、第十章：危害国家安全、危害国防利益与军人违反职责罪

本模块对《中华人民共和国刑法》（`cn_08_001`，`2024-03-01` 现行有效版）总则第45、56、72、76、99条，
分则第一章危害国家安全罪第102至113条，分则第七章危害国防利益罪第368、369、370、372、375、377、381条，
分则第十章军人违反职责罪第420至425、431、432、435、449、450、451条，以及两件现行有效司法解释——
《最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释》（`.pending "fashi_2007_13"`，
`2007-06-29` 施行，第1至7条全文）与《最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释》（`.pending "fashi_2011_16"`，`2011-08-01` 施行，第1至7条全文）——
建立纯内核形式化语义模型与机器可核验证明：

1. **第一章死刑适用清单、没收财产与第56条政治权利附加耦合**（第56条第1—2款、第102至113条）：
   全称刻画第113条第1款“除第一百零三条第二款、第一百零五条、第一百零七条、第一百零九条外”的7类死刑适格罪名与5类死刑排除罪名，
   揭示第103条第1款分裂国家罪与第105条第1款颠覆国家政权罪在三档基础自由刑上逐字同构但在死刑资格上截然相反的非对称结构；
   全称刻画第56条第1款危害国家安全犯罪分子“应当附加剥夺政治权利”（独立适用除外）与故意杀人、强奸、放火、爆炸、投毒、抢劫等罪“可以附加”的强制/裁量二分；
   核验第106条境外勾结从重与第107条资助罪的精确指向范围、第109条第1款与第2款主体切换及从重结构、第110—112条间谍/境外情报/战时资敌结构。
2. **第七章危害军事通信与两高解释交叉核验**（第369条 × `法释〔2007〕13号` 第1至7条）：
   全称刻画第369条第1款故意与第2款过失各档门槛、重要军事通信范围、`死亡3人/重伤10人/财产损失100万元`（`100,000,000` 分）及故意“破坏重要军事通信三次以上”阈值，
   明示第2条第（三）项“三次以上”仅见于故意犯罪而未见于第4条过失条款的文本不对称、第369条第3款战时从重双向适用、第5条施工管理人故意/过失分流及第6条四类竞合处断规则。
3. **第七章武装部队公文、制式服装、车辆号牌与“明知”三层分层**（第375条 × `法释〔2011〕16号` 第1至7条）：
   全称刻画第375条第1—3款公文证件印章五倍阶梯（`1/2/1` 与 `5/10/5`）、制式服装五项单档门槛（`30` 套/`100` 件/`100` 件副/`2,000,000` 分/`500,000` 分）、
   车辆号牌与军用标志五倍阶梯（`1/3/100` 与 `5/15/500`）及基于 `CnLaw.Kernel.TimePeriod` 精确格里高利历的累计六个月/一年期间计算；
   明示第375条第4款单位犯罪仅及第2、3款而不及第1款的文本缺口，并对第375条解释第5条帮助共犯与第370条第1款“明知”建立“推定基础—反证阻断—整体心证”三层分离核验。
4. **第七章其余战时与专门条款**（第368、370、372、377、381条）：
   全称刻画第368条两款、第370条故意/过失与单位犯罪仅限第1款且无战时从重条文、第372条冒充军人招摇撞骗，以及第377、381条严格战时专用门槛。
5. **第十章军人违反职责罪、无隐藏战时分类与第449条战时缓刑对照**（第420至425、431、432、435、449、450、451条 × 第72、76条）：
   全称刻画第450条十一类主体（含刑法修正案十一增补的“文职人员”）与第451条直接战时/以战时论（恪守“本章所称战时”术语相对性），
   对建模的八项第十章实体罪名作无隐藏三分（战时专用—区隔明文“战时”与作战/战场条款、平时加战时加重、无独立战时档），
   全称证明第449条战时缓刑的战时/军人/三年以下有期徒刑（`≤ 36` 个月，明示条文未写“拘役”）/无现实危险门槛及“确有立功表现时，可以撤销原判刑罚，不以犯罪论处”的消灭犯罪论处效果，
   并与第72、76条普通缓刑（涵盖拘役与三年以下有期徒刑、四项条件、考验期满仅原判刑罚不再执行而永不撤销原判或消灭前科、附加刑仍须执行）作全称结构对照。

说明：本模块聚焦《刑法》分则第一章、第七章、第十章及所列两件司法解释；《反间谍法》行政调查处置措施另见既有 `CnLaw.Semantics.Counterespionage.Measures`，
刑法总则第54—58条剥夺政治权利期限与执行机制不与本模块重复，第56条仅限第一章附加适用耦合范围。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.NationalSecurityDefenseAndMilitaryDuty

open CnLaw CnLaw.LawSource CnLaw.LegalModel CnLaw.Organization CnLaw.TimePeriod

/-! ## 0. 通用量刑幅度与“明知”三层证据分层结构 -/

/-- 法定罚金配置形态（不设罚金以 `Option FineMode` 的 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive FineMode where
  | optionalOrSoloFine
  | mandatoryConcurrentFine
  deriving DecidableEq, Repr

@[legal_model] def statutoryFineModes : LegalModel (List FineMode) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 375, "3"⟩,
       "伪造、盗窃、买卖或者非法提供、使用武装部队车辆号牌等专用标志，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal]
     conclusion := "识别“并处或者单处罚金”与强制“并处罚金”两类法定罚金配置形态。"
     scopeNote := "未配置罚金的条款以 Option FineMode 的 none 表示。" },
   [ .optionalOrSoloFine, .mandatoryConcurrentFine ]⟩

@[legal_model] def statutoryFineModesMapping :
    LegalModel.EnumerationMapping statutoryFineModes where
  entries :=
    [ ("并处或者单处罚金", [.optionalOrSoloFine])
    , ("并处罚金", [.mandatoryConcurrentFine]) ]

private theorem statutoryFineModes_anchor :
    statutoryFineModes.provision = ⟨.registered "cn_08_001", "2024-03-01", 375, "3"⟩ ∧
    statutoryFineModes.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 单档法定主刑与罚金结构（月数以整数月计，`1 年 = 12 个月`；上界依第99条闭区间计入本数）。 -/
@[legal_model] structure CustodialBand where
  minMonths : Nat
  maxMonths : Nat
  allowsDetention : Bool
  allowsSurveillance : Bool
  allowsSoloPoliticalRights : Bool
  allowsLife : Bool
  allowsDeath : Bool
  fineMode : Option FineMode
  deriving DecidableEq, Repr

/-- 三层“明知”核验输入：
1. `presumptionSignalsPresent`：异常行为或客观推定基础是否查证成立；
2. `rebuttalEvidenceEstablished`：反证（如“有证据证明确属不知道”）是否查证成立；
3. `holisticKnowingFinding`：司法机关综合全案证据对行为人“明知”作出的最终独立认定。
反证仅阻断推定路径，不直接强制整体心证为 `.negated`；定罪或共犯成立只消费 `holisticKnowingFinding`。 -/
@[legal_model] structure KnowingPresumptionFacts where
  presumptionSignalsPresent : FactStatus
  rebuttalEvidenceEstablished : FactStatus
  holisticKnowingFinding : FactStatus
  deriving DecidableEq, Repr

/-- 三层“明知”分层输出报告。 -/
@[legal_model] structure KnowingPresumptionReport where
  /-- 推定路径基础是否可用（异常基础成立且反证不成立）。 -/
  presumptionChannelAvailable : FactStatus
  /-- 反证是否已阻断推定路径。 -/
  rebuttalBlockedPresumption : Bool
  /-- 最终供定罪/共犯规则消费的独立整体“明知”认定。 -/
  finalHolisticKnowing : FactStatus
  deriving DecidableEq, Repr

/-- 通用“明知”三层分离核验函数（用于第370条第1款与《法释〔2011〕16号》第5条）。 -/
@[legal_auxiliary "分离明知推定基础、反证阻断与最终整体心证，确保反证仅阻断推定而不覆盖直接证据认定，且整体未定时不入罪"]
def evaluateKnowingLayers (f : KnowingPresumptionFacts) : KnowingPresumptionReport :=
  let blocked := f.rebuttalEvidenceEstablished == .established
  let channel := f.presumptionSignalsPresent.and f.rebuttalEvidenceEstablished.not
  { presumptionChannelAvailable := channel
    rebuttalBlockedPresumption := blocked
    finalHolisticKnowing := f.holisticKnowingFinding }

/-- 第99条闭区间语义锚点模型。 -/
@[legal_model] def art99InclusiveBoundModel : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
       "本法所称以上、以下、以内，包括本数。"⟩
     methods := [.literal]
     conclusion := "刑法及配套司法解释中的“以上、以下、以内”均包含本数边界。"
     scopeNote := "适用于本模块全部月数、人数、件数与金额分值闭区间阈值。" },
   fun actual threshold => decide (threshold ≤ actual)⟩

private theorem art99InclusiveBoundModel_anchor :
    art99InclusiveBoundModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ∧
    art99InclusiveBoundModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-! ## 1. 刑法分则第一章：危害国家安全罪（第102至113条）与第56条政治权利附加耦合 -/

/-- 刑法分则第一章十二项实体犯罪单元（依第113条排除结构区分第103条第一、二款与第105条第一、二款）。 -/
@[legal_model, legal_non_action] inductive ChapterIOffence where
  | treason102
  | secession103p1
  | incitingSecession103p2
  | armedRebellion104
  | subversion105p1
  | incitingSubversion105p2
  | funding107
  | defectingToEnemy108
  | defectionAbroad109
  | espionage110
  | foreignStateSecrets111
  | aidingEnemyWartime112
  deriving DecidableEq, Repr

@[legal_model] def chapterIOffences : LegalModel (List ChapterIOffence) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 102, "1"⟩,
       "勾结外国，危害中华人民共和国的主权、领土完整和安全的，处无期徒刑或者十年以上有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 103, "1"⟩,
            "组织、策划、实施分裂国家、破坏国家统一的，对首要分子或者罪行重大的，处无期徒刑或者十年以上有期徒刑；对积极参加的，处三年以上十年以下有期徒刑；对其他参加的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩,
          .relatedProvision, "第103条第1款分裂国家罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 103, "2"⟩,
            "煽动分裂国家、破坏国家统一的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利；首要分子或者罪行重大的，处五年以上有期徒刑。"⟩,
          .relatedProvision, "第103条第2款煽动分裂国家罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 104, "1"⟩,
            "组织、策划、实施武装叛乱或者武装暴乱的，对首要分子或者罪行重大的，处无期徒刑或者十年以上有期徒刑；对积极参加的，处三年以上十年以下有期徒刑；对其他参加的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩,
          .relatedProvision, "第104条第1款武装叛乱、暴乱罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 105, "1"⟩,
            "组织、策划、实施颠覆国家政权、推翻社会主义制度的，对首要分子或者罪行重大的，处无期徒刑或者十年以上有期徒刑；对积极参加的，处三年以上十年以下有期徒刑；对其他参加的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩,
          .relatedProvision, "第105条第1款颠覆国家政权罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 105, "2"⟩,
            "以造谣、诽谤或者其他方式煽动颠覆国家政权、推翻社会主义制度的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利；首要分子或者罪行重大的，处五年以上有期徒刑。"⟩,
          .relatedProvision, "第105条第2款煽动颠覆国家政权罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 107, "1"⟩,
            "境内外机构、组织或者个人资助实施本章第一百零二条、第一百零三条、第一百零四条、第一百零五条规定之罪的，对直接责任人员，处五年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处五年以上有期徒刑。"⟩,
          .relatedProvision, "第107条资助危害国家安全犯罪活动罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 108, "1"⟩,
            "投敌叛变的，处三年以上十年以下有期徒刑；情节严重或者带领武装部队人员、人民警察、民兵投敌叛变的，处十年以上有期徒刑或者无期徒刑。"⟩,
          .relatedProvision, "第108条投敌叛变罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 109, "1"⟩,
            "国家机关工作人员在履行公务期间，擅离岗位，叛逃境外或者在境外叛逃的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第109条第1款叛逃罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 110, "1"⟩,
            "有下列间谍行为之一，危害国家安全的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处三年以上十年以下有期徒刑：（一）参加间谍组织或者接受间谍组织及其代理人的任务的；（二）为敌人指示轰击目标的。"⟩,
          .relatedProvision, "第110条间谍罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 111, "1"⟩,
            "为境外的机构、组织、人员窃取、刺探、收买、非法提供国家秘密或者情报的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩,
          .relatedProvision, "第111条为境外窃取、刺探、收买、非法提供国家秘密、情报罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 112, "1"⟩,
            "战时供给敌人武器装备、军用物资资敌的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处三年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第112条资敌罪。"⟩ ]
     conclusion := "汇集刑法分则第一章全部十二项实体定罪单元（第106条为第103至105条的境外勾结法定从重情节，不单设罪名）。"
     scopeNote := "第103条与第105条分别拆分为第一款与第二款，以精确对应第113条第1款的死刑排除清单。" },
   [ .treason102
   , .secession103p1
   , .incitingSecession103p2
   , .armedRebellion104
   , .subversion105p1
   , .incitingSubversion105p2
   , .funding107
   , .defectingToEnemy108
   , .defectionAbroad109
   , .espionage110
   , .foreignStateSecrets111
   , .aidingEnemyWartime112 ]⟩

@[legal_model] def chapterIOffencesMapping :
    LegalModel.EnumerationMapping chapterIOffences where
  entries :=
    [ ("勾结外国", [.treason102])
    , ("组织、策划、实施分裂国家", [.secession103p1])
    , ("煽动分裂国家", [.incitingSecession103p2])
    , ("武装叛乱或者武装暴乱", [.armedRebellion104])
    , ("组织、策划、实施颠覆国家政权", [.subversion105p1])
    , ("煽动颠覆国家政权", [.incitingSubversion105p2])
    , ("资助实施", [.funding107])
    , ("投敌叛变", [.defectingToEnemy108])
    , ("叛逃境外或者在境外叛逃", [.defectionAbroad109])
    , ("间谍行为", [.espionage110])
    , ("非法提供国家秘密或者情报", [.foreignStateSecrets111])
    , ("战时供给敌人武器装备", [.aidingEnemyWartime112]) ]

private theorem chapterIOffences_anchor :
    chapterIOffences.provision = ⟨.registered "cn_08_001", "2024-03-01", 102, "1"⟩ ∧
    chapterIOffences.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 103, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 103, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 104, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 105, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 105, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 107, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 108, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 109, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 110, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 111, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 112, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第113条死刑适用与并处没收财产核验输入。 -/
@[legal_model] structure Art113AssessmentFacts where
  offence : ChapterIOffence
  /-- 对国家和人民危害特别严重。 -/
  especiallySeriousHarmToStateAndPeople : FactStatus
  /-- 情节特别恶劣。 -/
  especiallyVileCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第113条死刑与没收财产核验结果。 -/
@[legal_model] structure Art113Assessment where
  /-- 是否属于第113条第1款未排除的死刑适格罪名。 -/
  statutorilyDeathEligible : Bool
  /-- 是否满足第113条第1款“可以判处死刑”的法定许可。 -/
  deathPenaltyPermitted : FactStatus
  /-- 第113条第2款“可以并处没收财产”许可（对第一章全部罪名均成立）。 -/
  propertyConfiscationPermitted : FactStatus
  deriving DecidableEq, Repr

/-- 第113条第1款、第2款：第一章死刑适用清单与并处没收财产模型。 -/
@[legal_model] def art113DeathAndConfiscationModel :
    LegalModel (Art113AssessmentFacts → Art113Assessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 113, "1"⟩,
       "本章上述危害国家安全罪行中，除第一百零三条第二款、第一百零五条、第一百零七条、第一百零九条外，对国家和人民危害特别严重、情节特别恶劣的，可以判处死刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 113, "2"⟩,
            "犯本章之罪的，可以并处没收财产。"⟩,
          .relatedProvision, "第113条第2款：犯第一章任何罪名均可并处没收财产。"⟩ ]
     conclusion := "第102、103(1)、104、108、110、111、112条七项罪名在“对国家和人民危害特别严重”且“情节特别恶劣”同时成立时可以判处死刑；第103(2)、105(1)、105(2)、107、109条五项罪名法定排除死刑；全部十二项罪名均可并处没收财产。"
     scopeNote := "仅核定第113条死刑法定许可与没收财产许可，不替代第48、49条死刑总则限制（如未成年人、怀孕妇女、七十五周岁以上限制）及死刑核准程序。"
     externalFacts := ["是否对国家和人民危害特别严重、情节是否特别恶劣由裁判机关依法查证。"] },
   fun f =>
     let eligible : Bool :=
       match f.offence with
       | .incitingSecession103p2
       | .subversion105p1
       | .incitingSubversion105p2
       | .funding107
       | .defectionAbroad109 => false
       | .treason102
       | .secession103p1
       | .armedRebellion104
       | .defectingToEnemy108
       | .espionage110
       | .foreignStateSecrets111
       | .aidingEnemyWartime112 => true
     let deathPerm :=
       if eligible then
         f.especiallySeriousHarmToStateAndPeople.and f.especiallyVileCircumstances
       else
         .negated
     { statutorilyDeathEligible := eligible
       deathPenaltyPermitted := deathPerm
       propertyConfiscationPermitted := .established }⟩

private theorem art113DeathAndConfiscationModel_anchor :
    art113DeathAndConfiscationModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 113, "1"⟩ ∧
    art113DeathAndConfiscationModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 113, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 1（第113条第一章死刑适格/排除精确二分与没收财产全覆盖充要定理）：
1. 任意第一章罪名属于死刑法定适格清单，当且仅当其为第102、103(1)、104、108、110、111、112条之一；
   其余五项（第103(2)、105(1)、105(2)、107、109条）恒被法定排除且 `deathPenaltyPermitted = .negated`；
2. 死刑许可成立当且仅当罪名适格且“对国家和人民危害特别严重”与“情节特别恶劣”同时成立；
3. 没收财产许可对全部十二项第一章罪名恒成立（含五项死刑排除罪名）；
4. 附单项缺证反例见证：即便罪名适格且危害特别严重，若情节特别恶劣为 `.undetermined`，死刑许可保持 `.undetermined` 而非 `.established`。 -/
theorem art113_death_penalty_exact_partition_and_confiscation_iff
    (o : ChapterIOffence) (harm vile : FactStatus) :
    ((art113DeathAndConfiscationModel.expected ⟨o, harm, vile⟩).statutorilyDeathEligible = true ↔
      o = .treason102 ∨ o = .secession103p1 ∨ o = .armedRebellion104 ∨
      o = .defectingToEnemy108 ∨ o = .espionage110 ∨
      o = .foreignStateSecrets111 ∨ o = .aidingEnemyWartime112) ∧
    ((art113DeathAndConfiscationModel.expected ⟨o, harm, vile⟩).statutorilyDeathEligible = false ↔
      o = .incitingSecession103p2 ∨ o = .subversion105p1 ∨
      o = .incitingSubversion105p2 ∨ o = .funding107 ∨ o = .defectionAbroad109) ∧
    ((art113DeathAndConfiscationModel.expected ⟨o, harm, vile⟩).deathPenaltyPermitted = .established ↔
      (o = .treason102 ∨ o = .secession103p1 ∨ o = .armedRebellion104 ∨
       o = .defectingToEnemy108 ∨ o = .espionage110 ∨
       o = .foreignStateSecrets111 ∨ o = .aidingEnemyWartime112) ∧
      harm = .established ∧ vile = .established) ∧
    (art113DeathAndConfiscationModel.expected ⟨o, harm, vile⟩).propertyConfiscationPermitted =
      .established ∧
    (art113DeathAndConfiscationModel.expected ⟨.treason102, .established, .undetermined⟩).deathPenaltyPermitted =
      .undetermined ∧
    (art113DeathAndConfiscationModel.expected ⟨.subversion105p1, .established, .established⟩).deathPenaltyPermitted =
      .negated := by
  refine ⟨?_, ?_, ?_, ?_, by decide, by decide⟩
  · cases o <;> simp [art113DeathAndConfiscationModel]
  · cases o <;> simp [art113DeathAndConfiscationModel]
  · cases o <;> cases harm <;> cases vile <;> decide
  · cases o <;> rfl

/-- 第103条第1款、第104条第1款、第105条第1款共同的参与层级分类。 -/
@[legal_model, legal_non_action] inductive OrganizedActParticipantRole where
  | ringleaderOrMajorCrime
  | activeParticipant
  | otherParticipant
  deriving DecidableEq, Repr

@[legal_model] def organizedParticipantRoles : LegalModel (List OrganizedActParticipantRole) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 103, "1"⟩,
       "组织、策划、实施分裂国家、破坏国家统一的，对首要分子或者罪行重大的，处无期徒刑或者十年以上有期徒刑；对积极参加的，处三年以上十年以下有期徒刑；对其他参加的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩
     methods := [.literal]
     conclusion := "第103条第1款、第104条第1款、第105条第1款均按首要分子或罪行重大、积极参加、其他参加三级配置基础法定刑。"
     scopeNote := "角色归属由个案事实查证确定。" },
   [ .ringleaderOrMajorCrime, .activeParticipant, .otherParticipant ]⟩

@[legal_model] def organizedParticipantRolesMapping :
    LegalModel.EnumerationMapping organizedParticipantRoles where
  entries :=
    [ ("首要分子或者罪行重大", [.ringleaderOrMajorCrime])
    , ("积极参加", [.activeParticipant])
    , ("其他参加", [.otherParticipant]) ]

private theorem organizedParticipantRoles_anchor :
    organizedParticipantRoles.provision = ⟨.registered "cn_08_001", "2024-03-01", 103, "1"⟩ ∧
    organizedParticipantRoles.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第103条第1款分裂国家罪基础法定刑模型（不含第113条死刑）。 -/
@[legal_model] def art103p1SecessionBandModel :
    LegalModel (OrganizedActParticipantRole → CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 103, "1"⟩,
       "组织、策划、实施分裂国家、破坏国家统一的，对首要分子或者罪行重大的，处无期徒刑或者十年以上有期徒刑；对积极参加的，处三年以上十年以下有期徒刑；对其他参加的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩
     methods := [.literal]
     conclusion := "首要分子或罪行重大处十年以上（120至180个月）或无期徒刑；积极参加处36至120个月；其他参加处0至36个月（含拘役、管制或单处剥夺政治权利）。"
     scopeNote := "死刑由第113条第1款另行审查，本款基础法定刑本身未写死刑。" },
   fun r =>
     match r with
     | .ringleaderOrMajorCrime => ⟨120, 180, false, false, false, true, false, .none⟩
     | .activeParticipant => ⟨36, 120, false, false, false, false, false, .none⟩
     | .otherParticipant => ⟨0, 36, true, true, true, false, false, .none⟩⟩

private theorem art103p1SecessionBandModel_anchor :
    art103p1SecessionBandModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 103, "1"⟩ ∧
    art103p1SecessionBandModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第105条第1款颠覆国家政权罪基础法定刑模型。 -/
@[legal_model] def art105p1SubversionBandModel :
    LegalModel (OrganizedActParticipantRole → CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 105, "1"⟩,
       "组织、策划、实施颠覆国家政权、推翻社会主义制度的，对首要分子或者罪行重大的，处无期徒刑或者十年以上有期徒刑；对积极参加的，处三年以上十年以下有期徒刑；对其他参加的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩
     methods := [.literal]
     conclusion := "第105条第1款三级基础法定刑与第103条第1款完全一致，但第113条第1款将第105条全条排除于死刑之外。"
     scopeNote := "与第103条第1款对照呈现第一章死刑适用清单的法定非对称结构。" },
   fun r =>
     match r with
     | .ringleaderOrMajorCrime => ⟨120, 180, false, false, false, true, false, .none⟩
     | .activeParticipant => ⟨36, 120, false, false, false, false, false, .none⟩
     | .otherParticipant => ⟨0, 36, true, true, true, false, false, .none⟩⟩

private theorem art105p1SubversionBandModel_anchor :
    art105p1SubversionBandModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 105, "1"⟩ ∧
    art105p1SubversionBandModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 2（无隐藏结构对照：第103条第1款分裂国家罪与第105条第1款颠覆国家政权罪“同刑不同死”定理）：
对全部三类参与角色，第103条第1款与第105条第1款的基础法定刑档完全相等；
但在第113条第1款下，前者法定适格（危害特别严重且情节特别恶劣时可判死刑），后者因第113条排除整条“第一百零五条”而恒不可判死刑。 -/
theorem art103p1_vs_art105p1_sentence_parity_death_asymmetry
    (r : OrganizedActParticipantRole) (harm vile : FactStatus) :
    art103p1SecessionBandModel.expected r = art105p1SubversionBandModel.expected r ∧
    (art113DeathAndConfiscationModel.expected ⟨.secession103p1, harm, vile⟩).statutorilyDeathEligible = true ∧
    (art113DeathAndConfiscationModel.expected ⟨.subversion105p1, harm, vile⟩).statutorilyDeathEligible = false ∧
    (art113DeathAndConfiscationModel.expected ⟨.secession103p1, .established, .established⟩).deathPenaltyPermitted =
      .established ∧
    (art113DeathAndConfiscationModel.expected ⟨.subversion105p1, .established, .established⟩).deathPenaltyPermitted =
      .negated := by
  refine ⟨?_, rfl, rfl, rfl, rfl⟩
  cases r <;> rfl

/-- 第56条第1款列举的六类典型严重破坏社会秩序暴力犯罪。 -/
@[legal_model, legal_non_action] inductive Art56ListedViolentOffence where
  | intentionalHomicide
  | rape
  | arson
  | explosion
  | poisoning
  | robbery
  deriving DecidableEq, Repr

@[legal_model] def art56ListedViolentOffences : LegalModel (List Art56ListedViolentOffence) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 56, "1"⟩,
       "对于危害国家安全的犯罪分子应当附加剥夺政治权利；对于故意杀人、强奸、放火、爆炸、投毒、抢劫等严重破坏社会秩序的犯罪分子，可以附加剥夺政治权利。"⟩
     methods := [.literal]
     conclusion := "第56条第1款明示列举故意杀人、强奸、放火、爆炸、投毒、抢劫六类可附加剥夺政治权利的暴力犯罪。"
     scopeNote := "仅作第56条第1款强制附加与裁量附加的耦合对照；期限与执行细节（第54—58条）不与他模块重复。" },
   [ .intentionalHomicide, .rape, .arson, .explosion, .poisoning, .robbery ]⟩

@[legal_model] def art56ListedViolentOffencesMapping :
    LegalModel.EnumerationMapping art56ListedViolentOffences where
  entries :=
    [ ("故意杀人", [.intentionalHomicide])
    , ("强奸", [.rape])
    , ("放火", [.arson])
    , ("爆炸", [.explosion])
    , ("投毒", [.poisoning])
    , ("抢劫", [.robbery]) ]

private theorem art56ListedViolentOffences_anchor :
    art56ListedViolentOffences.provision = ⟨.registered "cn_08_001", "2024-03-01", 56, "1"⟩ ∧
    art56ListedViolentOffences.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第56条第1—2款剥夺政治权利适用模式（不触发第56条以 `Option` 的 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive PoliticalRightsAttachmentMode where
  /-- 第56条第1款前段：危害国家安全犯罪分子应当附加剥夺政治权利。 -/
  | mandatoryAttachment
  /-- 第56条第2款：分则允许且实际独立适用剥夺政治权利，不重复附加。 -/
  | independentPrincipal
  /-- 第56条第1款后段：列明六类及其他严重破坏社会秩序犯罪分子可以附加剥夺政治权利。 -/
  | discretionaryAttachment
  deriving DecidableEq, Repr

@[legal_model] def politicalRightsAttachmentModes : LegalModel (List PoliticalRightsAttachmentMode) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 56, "1"⟩,
       "对于危害国家安全的犯罪分子应当附加剥夺政治权利；对于故意杀人、强奸、放火、爆炸、投毒、抢劫等严重破坏社会秩序的犯罪分子，可以附加剥夺政治权利。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 56, "2"⟩,
            "独立适用剥夺政治权利的，依照本法分则的规定。"⟩,
          .relatedProvision, "第56条第2款独立适用剥夺政治权利。"⟩ ]
     conclusion := "识别第56条第1款强制附加、裁量附加与第2款独立适用三种法定剥夺政治权利适用形态。"
     scopeNote := "不属第56条触发范围的以 Option 的 none 表示。" },
   [ .mandatoryAttachment, .independentPrincipal, .discretionaryAttachment ]⟩

@[legal_model] def politicalRightsAttachmentModesMapping :
    LegalModel.EnumerationMapping politicalRightsAttachmentModes where
  entries :=
    [ ("应当附加剥夺政治权利", [.mandatoryAttachment])
    , ("独立适用剥夺政治权利", [.independentPrincipal])
    , ("可以附加剥夺政治权利", [.discretionaryAttachment]) ]

private theorem politicalRightsAttachmentModes_anchor :
    politicalRightsAttachmentModes.provision = ⟨.registered "cn_08_001", "2024-03-01", 56, "1"⟩ ∧
    politicalRightsAttachmentModes.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 56, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第56条第1—2款输入：区分第一章罪名、列举六类暴力犯罪、其他严重破坏社会秩序犯罪与是否独立适用。 -/
@[legal_model] structure Art56AttachmentFacts where
  chapterIOffence : Option ChapterIOffence
  listedViolentOffence : Option Art56ListedViolentOffence
  otherSeriousPublicOrderConfirmed : Bool
  /-- 本案是否已依刑法分则条文独立适用剥夺政治权利作为主刑（第56条第2款）。 -/
  imposedIndependently : Bool
  deriving DecidableEq, Repr

/-- 第56条第1—2款：第一章强制附加剥夺政治权利与暴力犯罪裁量附加对照模型。 -/
@[legal_model] def art56ChapterIAttachmentModel :
    LegalModel (Art56AttachmentFacts → Option PoliticalRightsAttachmentMode) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 56, "1"⟩,
       "对于危害国家安全的犯罪分子应当附加剥夺政治权利；对于故意杀人、强奸、放火、爆炸、投毒、抢劫等严重破坏社会秩序的犯罪分子，可以附加剥夺政治权利。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 56, "2"⟩,
            "独立适用剥夺政治权利的，依照本法分则的规定。"⟩,
          .relatedProvision, "第56条第2款独立适用剥夺政治权利接口。"⟩ ]
     conclusion := "凡属第一章危害国家安全犯罪且未独立适用剥夺政治权利的，一律触发强制附加（应当附加）；列举六类暴力犯罪及经确认的其他严重破坏社会秩序犯罪仅触发裁量附加（可以附加）；一般非列明犯罪不因第56条第1款触发附加（返回 none）。"
     scopeNote := "本模型严格限定于第56条第1款对第一章罪名的强制附加耦合，不展开第54、55、57、58条权利内容、期限与起算规则。"
     externalFacts := ["其他未列明犯罪是否属于“严重破坏社会秩序”、以及主刑是否采用分则独立剥夺政治权利。"] },
   fun f =>
     if f.imposedIndependently then
       some .independentPrincipal
     else if f.chapterIOffence.isSome then
       some .mandatoryAttachment
     else if f.listedViolentOffence.isSome || f.otherSeriousPublicOrderConfirmed then
       some .discretionaryAttachment
     else
       none⟩

private theorem art56ChapterIAttachmentModel_anchor :
    art56ChapterIAttachmentModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 56, "1"⟩ ∧
    art56ChapterIAttachmentModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 56, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 3（第56条第一章强制附加与暴力犯罪裁量附加充要定理）：
1. 对任意第一章罪名 `o`，只要未独立适用剥夺政治权利，第56条第1款恒输出 `some .mandatoryAttachment`（绝不降格为裁量附加）；
2. 对任意输入 `f`，输出 `some .mandatoryAttachment` 当且仅当未独立适用且属第一章罪名；
3. 输出 `some .discretionaryAttachment` 当且仅当未独立适用、非属第一章且属六类列明暴力犯罪或经确认的其他严重破坏社会秩序犯罪；
4. 一般非列明犯罪（三项皆无、未独立适用）返回 `none`；已依第56条第2款独立适用剥夺政治权利时一律返回 `some .independentPrincipal`。 -/
theorem art56_chapterI_mandatory_vs_violent_discretionary_iff
    (o : ChapterIOffence) (v : Art56ListedViolentOffence) (f : Art56AttachmentFacts) :
    art56ChapterIAttachmentModel.expected ⟨some o, none, false, false⟩ =
      some .mandatoryAttachment ∧
    art56ChapterIAttachmentModel.expected ⟨none, some v, false, false⟩ =
      some .discretionaryAttachment ∧
    (art56ChapterIAttachmentModel.expected f = some .mandatoryAttachment ↔
      f.imposedIndependently = false ∧ f.chapterIOffence.isSome = true) ∧
    (art56ChapterIAttachmentModel.expected f = some .discretionaryAttachment ↔
      f.imposedIndependently = false ∧ f.chapterIOffence.isSome = false ∧
      (f.listedViolentOffence.isSome = true ∨ f.otherSeriousPublicOrderConfirmed = true)) ∧
    art56ChapterIAttachmentModel.expected ⟨none, none, false, false⟩ = none ∧
    art56ChapterIAttachmentModel.expected { f with imposedIndependently := true } =
      some .independentPrincipal := by
  refine ⟨rfl, rfl, ?_, ?_, rfl, ?_⟩
  · cases f with
    | mk ch vi oth solo =>
        cases solo <;> cases ch <;> cases vi <;> cases oth <;> simp [art56ChapterIAttachmentModel]
  · cases f with
    | mk ch vi oth solo =>
        cases solo <;> cases ch <;> cases vi <;> cases oth <;> simp [art56ChapterIAttachmentModel]
  · cases f; rfl

/-- 第106条与境外机构、组织、个人相勾结从重处罚核验模型。 -/
@[legal_model] def art106ForeignCollusionModel :
    LegalModel (ChapterIOffence → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 106, "1"⟩,
       "与境外机构、组织、个人相勾结，实施本章第一百零三条、第一百零四条、第一百零五条规定之罪的，依照各该条的规定从重处罚。"⟩
     methods := [.literal]
     conclusion := "第106条境外勾结从重仅指向第103条（第一、二款）、第104条、第105条（第一、二款）；第102、107至112条不适用第106条从重，且第106条不改变第113条对第103条第2款和第105条的死刑排除。"
     scopeNote := "第102条第2款已自带境外勾结要件，第107、110、111条亦内嵌境内外/境外因素。" },
   fun o colluded =>
     match o with
     | .secession103p1
     | .incitingSecession103p2
     | .armedRebellion104
     | .subversion105p1
     | .incitingSubversion105p2 => colluded
     | _ => .negated⟩

private theorem art106ForeignCollusionModel_anchor :
    art106ForeignCollusionModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 106, "1"⟩ ∧
    art106ForeignCollusionModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第107条资助危害国家安全犯罪活动罪核验输入。 -/
@[legal_model] structure Art107FundingFacts where
  targetOffence : ChapterIOffence
  isDirectResponsiblePerson : FactStatus
  seriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第107条资助危害国家安全犯罪活动罪法定刑模型。 -/
@[legal_model] def art107FundingModel :
    LegalModel (Art107FundingFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 107, "1"⟩,
       "境内外机构、组织或者个人资助实施本章第一百零二条、第一百零三条、第一百零四条、第一百零五条规定之罪的，对直接责任人员，处五年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处五年以上有期徒刑。"⟩
     methods := [.literal]
     conclusion := "第107条仅覆盖资助实施第102、103、104、105条规定之罪（不覆盖第108至112条），处罚直接责任人员：基本档为0至60个月（含拘役、管制或单处剥夺政治权利），情节严重升为60至180个月；条文未单设单位罚金（可依第113条第2款并处没收财产）。"
     scopeNote := "第107条经第113条第1款明确排除死刑适用。" },
   fun f =>
     let targetCovered : Bool :=
       match f.targetOffence with
       | .treason102
       | .secession103p1
       | .incitingSecession103p2
       | .armedRebellion104
       | .subversion105p1
       | .incitingSubversion105p2 => true
       | _ => false
     if targetCovered && f.isDirectResponsiblePerson == .established then
       if f.seriousCircumstances == .established then
         some ⟨60, 180, false, false, false, false, false, .none⟩
       else
         some ⟨0, 60, true, true, true, false, false, .none⟩
     else
       none⟩

private theorem art107FundingModel_anchor :
    art107FundingModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 107, "1"⟩ ∧
    art107FundingModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 4（第106条境外勾结从重范围与第107条资助对象范围充要定理）：
1. 第106条境外勾结从重成立当且仅当罪名为第103(1)、103(2)、104、105(1)、105(2)条之一且与境外勾结成立；
2. 第107条资助罪覆盖目标当且仅当被资助罪名为第102、103(1)、103(2)、104、105(1)、105(2)条之一（排斥第108至112条），
   且在直接责任人员成立时按情节严重分别落入 `[0, 60]` 与 `[60, 180]` 个月；
3. 即便对第105条第1款适用第106条从重处罚，第113条第1款仍排斥其死刑资格。 -/
theorem art106_foreign_collusion_and_art107_funding_scope_iff
    (o : ChapterIOffence) (colluded direct serious : FactStatus) :
    (art106ForeignCollusionModel.expected o colluded = .established ↔
      (o = .secession103p1 ∨ o = .incitingSecession103p2 ∨ o = .armedRebellion104 ∨
       o = .subversion105p1 ∨ o = .incitingSubversion105p2) ∧
      colluded = .established) ∧
    ((art107FundingModel.expected ⟨o, direct, serious⟩).isSome = true ↔
      (o = .treason102 ∨ o = .secession103p1 ∨ o = .incitingSecession103p2 ∨
       o = .armedRebellion104 ∨ o = .subversion105p1 ∨ o = .incitingSubversion105p2) ∧
      direct = .established) ∧
    art107FundingModel.expected ⟨.treason102, .established, .negated⟩ =
      some ⟨0, 60, true, true, true, false, false, .none⟩ ∧
    art107FundingModel.expected ⟨.treason102, .established, .established⟩ =
      some ⟨60, 180, false, false, false, false, false, .none⟩ ∧
    art107FundingModel.expected ⟨.espionage110, .established, .established⟩ = none ∧
    (art106ForeignCollusionModel.expected .subversion105p1 .established = .established ∧
     (art113DeathAndConfiscationModel.expected ⟨.subversion105p1, .established, .established⟩).deathPenaltyPermitted =
       .negated) := by
  refine ⟨?_, ?_, rfl, rfl, rfl, ⟨rfl, rfl⟩⟩
  · cases o <;> cases colluded <;> decide
  · cases o <;> cases direct <;> cases serious <;> decide

/-- 第109条叛逃罪主体类别：区分第1款“国家机关工作人员”与第2款“掌握国家秘密的国家工作人员”（普通公民以 `Option` 的 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive Art109SubjectKind where
  | stateOrganStaff
  | stateFunctionaryHoldingStateSecrets
  deriving DecidableEq, Repr

@[legal_model] def art109SubjectKinds : LegalModel (List Art109SubjectKind) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 109, "1"⟩,
       "国家机关工作人员在履行公务期间，擅离岗位，叛逃境外或者在境外叛逃的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处五年以上十年以下有期徒刑。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 109, "2"⟩,
            "掌握国家秘密的国家工作人员叛逃境外或者在境外叛逃的，依照前款的规定从重处罚。"⟩,
          .relatedProvision, "第109条第2款掌握国家秘密的国家工作人员叛逃从重规定。"⟩ ]
     conclusion := "第109条第1款限定“国家机关工作人员”，第2款扩展至“掌握国家秘密的国家工作人员”。"
     scopeNote := "普通公民非本条独立正犯。" },
   [ .stateOrganStaff, .stateFunctionaryHoldingStateSecrets ]⟩

@[legal_model] def art109SubjectKindsMapping :
    LegalModel.EnumerationMapping art109SubjectKinds where
  entries :=
    [ ("国家机关工作人员", [.stateOrganStaff])
    , ("掌握国家秘密的国家工作人员", [.stateFunctionaryHoldingStateSecrets]) ]

private theorem art109SubjectKinds_anchor :
    art109SubjectKinds.provision = ⟨.registered "cn_08_001", "2024-03-01", 109, "1"⟩ ∧
    art109SubjectKinds.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 109, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第109条叛逃罪核验输入（`subject = none` 表示非本条适格主体的普通公民）。 -/
@[legal_model] structure Art109DefectionFacts where
  subject : Option Art109SubjectKind
  /-- 是否在履行公务期间擅离岗位（第109条第1款要件；第2款原文未重复此限定）。 -/
  abandonedPostDuringDuty : FactStatus
  /-- 是否叛逃境外或在境外叛逃。 -/
  defectedAbroad : FactStatus
  /-- 是否属情节严重。 -/
  seriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第109条叛逃罪核验结果。 -/
@[legal_model] structure Art109Assessment where
  band : CustodialBand
  /-- 是否触发第109条第2款从重处罚。 -/
  heavierWithinTier : Bool
  deriving DecidableEq, Repr

/-- 第109条第1款、第2款叛逃罪模型。 -/
@[legal_model] def art109DefectionModel :
    LegalModel (Art109DefectionFacts → Option Art109Assessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 109, "1"⟩,
       "国家机关工作人员在履行公务期间，擅离岗位，叛逃境外或者在境外叛逃的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处五年以上十年以下有期徒刑。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 109, "2"⟩,
            "掌握国家秘密的国家工作人员叛逃境外或者在境外叛逃的，依照前款的规定从重处罚。"⟩,
          .relatedProvision, "第109条第2款掌握国家秘密的国家工作人员叛逃从重。"⟩ ]
     conclusion := "第109条第1款要求国家机关工作人员在履行公务期间擅离岗位并叛逃境外或在境外叛逃；第2款对掌握国家秘密的国家工作人员不以“履行公务期间擅离岗位”为明文前提，直接依第1款幅度（0至60个月 / 60至120个月）从重处罚。"
     scopeNote := "第109条经第113条第1款明确排除死刑适用。" },
   fun f =>
     let baseBand : CustodialBand :=
       if f.seriousCircumstances == .established then
         ⟨60, 120, false, false, false, false, false, .none⟩
       else
         ⟨0, 60, true, true, true, false, false, .none⟩
     if f.defectedAbroad != .established then
       none
     else
       match f.subject with
       | some .stateOrganStaff =>
           if f.abandonedPostDuringDuty == .established then
             some ⟨baseBand, false⟩
           else
             none
       | some .stateFunctionaryHoldingStateSecrets =>
           some ⟨baseBand, true⟩
       | none => none⟩

private theorem art109DefectionModel_anchor :
    art109DefectionModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 109, "1"⟩ ∧
    art109DefectionModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 109, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 5（第109条两款主体切换、擅离岗位要件差异与从重处罚充要定理）：
1. 国家机关工作人员依第1款成罪，当且仅当同时满足在履行公务期间擅离岗位且叛逃境外或在境外叛逃，不触发第2款从重；
2. 掌握国家秘密的国家工作人员依第2款成罪，当且仅当叛逃境外或在境外叛逃（对 `abandonedPostDuringDuty` 取值不变），且恒触发 `heavierWithinTier = true`；
3. 普通公民（`none`）恒不构成本条独立正犯；
4. 无论第1款或第2款，基本档均为 `[0, 60]` 个月，情节严重为 `[60, 120]` 个月，且均被第113条排除死刑。 -/
theorem art109_defection_subject_shift_and_aggravation_iff
    (duty defected serious : FactStatus) :
    ((art109DefectionModel.expected ⟨some .stateOrganStaff, duty, defected, serious⟩).isSome = true ↔
      duty = .established ∧ defected = .established) ∧
    ((art109DefectionModel.expected ⟨some .stateFunctionaryHoldingStateSecrets, duty, defected, serious⟩).isSome = true ↔
      defected = .established) ∧
    art109DefectionModel.expected ⟨some .stateFunctionaryHoldingStateSecrets, .negated, .established, .negated⟩ =
      some ⟨⟨0, 60, true, true, true, false, false, .none⟩, true⟩ ∧
    art109DefectionModel.expected ⟨some .stateFunctionaryHoldingStateSecrets, .negated, .established, .established⟩ =
      some ⟨⟨60, 120, false, false, false, false, false, .none⟩, true⟩ ∧
    art109DefectionModel.expected ⟨some .stateOrganStaff, .negated, .established, .established⟩ = none ∧
    art109DefectionModel.expected ⟨none, duty, defected, serious⟩ = none := by
  refine ⟨?_, ?_, rfl, rfl, rfl, ?_⟩
  · cases duty <;> cases defected <;> cases serious <;> decide
  · cases duty <;> cases defected <;> cases serious <;> decide
  · cases defected <;> rfl

/-- 第110条间谍罪法定两项行为方式。 -/
@[legal_model, legal_non_action] inductive Art110EspionageAct where
  | joinSpyOrgOrAcceptTask
  | directBombingTargetsForEnemy
  deriving DecidableEq, Repr

@[legal_model] def art110EspionageActs : LegalModel (List Art110EspionageAct) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 110, "1"⟩,
       "有下列间谍行为之一，危害国家安全的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处三年以上十年以下有期徒刑：（一）参加间谍组织或者接受间谍组织及其代理人的任务的；（二）为敌人指示轰击目标的。"⟩
     methods := [.literal]
     conclusion := "第110条明文列举两类间谍行为，并须伴随危害国家安全要件。"
     scopeNote := "仅建模刑法第110条刑事构成；《反间谍法》行政措施另见既有 Counterespionage.Measures 模块。" },
   [ .joinSpyOrgOrAcceptTask, .directBombingTargetsForEnemy ]⟩

@[legal_model] def art110EspionageActsMapping :
    LegalModel.EnumerationMapping art110EspionageActs where
  entries :=
    [ ("参加间谍组织", [.joinSpyOrgOrAcceptTask])
    , ("为敌人指示轰击目标", [.directBombingTargetsForEnemy]) ]

private theorem art110EspionageActs_anchor :
    art110EspionageActs.provision = ⟨.registered "cn_08_001", "2024-03-01", 110, "1"⟩ ∧
    art110EspionageActs.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第110条间谍罪核验输入。 -/
@[legal_model] structure Art110EspionageFacts where
  espionageAct : Option Art110EspionageAct
  endangersNationalSecurity : FactStatus
  minorCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第110条间谍罪法定刑模型。 -/
@[legal_model] def art110EspionageModel :
    LegalModel (Art110EspionageFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 110, "1"⟩,
       "有下列间谍行为之一，危害国家安全的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处三年以上十年以下有期徒刑：（一）参加间谍组织或者接受间谍组织及其代理人的任务的；（二）为敌人指示轰击目标的。"⟩
     methods := [.literal]
     conclusion := "具备两项法定间谍行为之一且危害国家安全的，基本档为120至180个月或无期徒刑，情节较轻的为36至120个月；死刑适格性另由第113条核定。"
     scopeNote := "不重复《反间谍法》行政调查程序规范。" },
   fun f =>
     match f.espionageAct with
     | some _ =>
         if f.endangersNationalSecurity == .established then
           if f.minorCircumstances == .established then
             some ⟨36, 120, false, false, false, false, false, .none⟩
           else
             some ⟨120, 180, false, false, false, true, false, .none⟩
         else
           none
     | none => none⟩

private theorem art110EspionageModel_anchor :
    art110EspionageModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 110, "1"⟩ ∧
    art110EspionageModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第111条为境外窃取、刺探、收买、非法提供国家秘密、情报罪情节分档。 -/
@[legal_model, legal_non_action] inductive Art111Severity where
  | minor
  | ordinary
  | especiallySerious
  deriving DecidableEq, Repr

@[legal_model] def art111Severities : LegalModel (List Art111Severity) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 111, "1"⟩,
       "为境外的机构、组织、人员窃取、刺探、收买、非法提供国家秘密或者情报的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩
     methods := [.literal]
     conclusion := "第111条分为情节较轻、普通基准档（五年以上十年以下有期徒刑）与情节特别严重三档。"
     scopeNote := "对应本条三档量刑阶梯。" },
   [ .minor, .ordinary, .especiallySerious ]⟩

@[legal_model] def art111SeveritiesMapping :
    LegalModel.EnumerationMapping art111Severities where
  entries :=
    [ ("情节较轻", [.minor])
    , ("五年以上十年以下有期徒刑", [.ordinary])
    , ("情节特别严重", [.especiallySerious]) ]

private theorem art111Severities_anchor :
    art111Severities.provision = ⟨.registered "cn_08_001", "2024-03-01", 111, "1"⟩ ∧
    art111Severities.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第111条法定刑模型。 -/
@[legal_model] def art111ForeignSecretsModel :
    LegalModel (FactStatus → Art111Severity → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 111, "1"⟩,
       "为境外的机构、组织、人员窃取、刺探、收买、非法提供国家秘密或者情报的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处五年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩
     methods := [.literal]
     conclusion := "第111条按情节较轻（0至60个月含拘役/管制/单剥）、普通（60至120个月）、情节特别严重（120至180个月或无期徒刑）三档递增。"
     scopeNote := "国家秘密与情报属性鉴定由外部专门机关出具。" },
   fun actEstablished sev =>
     if actEstablished != .established then
       none
     else
       match sev with
       | .minor => some ⟨0, 60, true, true, true, false, false, .none⟩
       | .ordinary => some ⟨60, 120, false, false, false, false, false, .none⟩
       | .especiallySerious => some ⟨120, 180, false, false, false, true, false, .none⟩⟩

private theorem art111ForeignSecretsModel_anchor :
    art111ForeignSecretsModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 111, "1"⟩ ∧
    art111ForeignSecretsModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第112条战时资敌罪核验输入。 -/
@[legal_model] structure Art112AidingEnemyFacts where
  /-- 是否处于战时（第112条为第一章唯一明文战时限定罪名）。 -/
  isWartime : FactStatus
  /-- 是否供给敌人武器装备、军用物资资敌。 -/
  suppliedWeaponsOrMilitaryMateriel : FactStatus
  minorCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第112条战时资敌罪法定刑模型。 -/
@[legal_model] def art112AidingEnemyModel :
    LegalModel (Art112AidingEnemyFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 112, "1"⟩,
       "战时供给敌人武器装备、军用物资资敌的，处十年以上有期徒刑或者无期徒刑；情节较轻的，处三年以上十年以下有期徒刑。"⟩
     methods := [.literal]
     conclusion := "第112条为第一章唯一要求“战时”前提的罪名：平时供给不构成本罪；战时供给基本档为120至180个月或无期徒刑，情节较轻为36至120个月。"
     scopeNote := "第451条战时定义明文限定“本章所称战时”（第十章），第112条战时状态由外部结合国家安全法与军事事实认定。" },
   fun f =>
     if f.isWartime == .established && f.suppliedWeaponsOrMilitaryMateriel == .established then
       if f.minorCircumstances == .established then
         some ⟨36, 120, false, false, false, false, false, .none⟩
       else
         some ⟨120, 180, false, false, false, true, false, .none⟩
     else
       none⟩

private theorem art112AidingEnemyModel_anchor :
    art112AidingEnemyModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 112, "1"⟩ ∧
    art112AidingEnemyModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 6（第110条间谍罪、第111条境外秘密情报三档单调性与第112条战时门槛充要定理）：
1. 第110条成罪当且仅当存在法定两项间谍行为之一且危害国家安全成立；
2. 第111条在构成行为成立时形成 `[0, 60]` → `[60, 120]` → `[120, 180]+无期` 严格递增三档且闭区间无缝衔接；
3. 第112条成罪当且仅当 `isWartime = .established` 且供给武器装备或军用物资资敌成立，平时（`.negated`）或战时未定（`.undetermined`）均返回 `none`。 -/
theorem art110_art111_art112_structure_and_wartime_gate_iff
    (f110 : Art110EspionageFacts) (act111 : FactStatus) (f112 : Art112AidingEnemyFacts) :
    ((art110EspionageModel.expected f110).isSome = true ↔
      f110.espionageAct.isSome = true ∧ f110.endangersNationalSecurity = .established) ∧
    (art111ForeignSecretsModel.expected .established .minor =
      some ⟨0, 60, true, true, true, false, false, .none⟩ ∧
     art111ForeignSecretsModel.expected .established .ordinary =
      some ⟨60, 120, false, false, false, false, false, .none⟩ ∧
     art111ForeignSecretsModel.expected .established .especiallySerious =
      some ⟨120, 180, false, false, false, true, false, .none⟩) ∧
    (act111 ≠ .established →
      art111ForeignSecretsModel.expected act111 .especiallySerious = none) ∧
    ((art112AidingEnemyModel.expected f112).isSome = true ↔
      f112.isWartime = .established ∧
      f112.suppliedWeaponsOrMilitaryMateriel = .established) ∧
    art112AidingEnemyModel.expected ⟨.negated, .established, .negated⟩ = none ∧
    art112AidingEnemyModel.expected ⟨.undetermined, .established, .negated⟩ = none := by
  refine ⟨?_, ⟨rfl, rfl, rfl⟩, ?_, ?_, rfl, rfl⟩
  · cases f110 with
    | mk act harm minor =>
        cases act with
        | none => cases harm <;> cases minor <;> decide
        | some a => cases a <;> cases harm <;> cases minor <;> decide
  · intro h
    cases act111
    · contradiction
    · rfl
    · rfl
  · cases f112 with
    | mk war sup minor =>
        cases war <;> cases sup <;> cases minor <;> decide

/-! ## 2. 刑法分则第七章：危害军事通信罪（第369条 × `法释〔2007〕13号` 第1至7条） -/

/-- 《法释〔2007〕13号》第7条第1款明列“重要军事通信”的五类范围。 -/
@[legal_model, legal_non_action] inductive ImportantMilCommCategory where
  | headquartersAndCommandCenter
  | troopsInCombat
  | readinessAlertGrade
  | flightRescueExerciseEmergency
  | testFlightResearchOceanVoyage
  deriving DecidableEq, Repr

@[legal_model] def importantMilCommCategories : LegalModel (List ImportantMilCommCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 7, "1"⟩,
       "本解释所称“重要军事通信”，是指军事首脑机关及重要指挥中心的通信，部队作战中的通信，等级战备通信，飞行航行训练、抢险救灾、军事演习或者处置突发性事件中的通信，以及执行试飞试航、武器装备科研试验或者远洋航行等重要军事任务中的通信。"⟩
     methods := [.literal]
     conclusion := "按《法释〔2007〕13号》第7条第1款识别五类明列重要军事通信；“等重要军事任务”须另由外部事实确认，不自动扩张。"
     scopeNote := "军事通信具体范围及通信中断、严重障碍标准依第7条第2款参照解放军通信主管部门有关规定确定。" },
   [ .headquartersAndCommandCenter
   , .troopsInCombat
   , .readinessAlertGrade
   , .flightRescueExerciseEmergency
   , .testFlightResearchOceanVoyage ]⟩

@[legal_model] def importantMilCommCategoriesMapping :
    LegalModel.EnumerationMapping importantMilCommCategories where
  entries :=
    [ ("军事首脑机关及重要指挥中心", [.headquartersAndCommandCenter])
    , ("部队作战中的通信", [.troopsInCombat])
    , ("等级战备通信", [.readinessAlertGrade])
    , ("飞行航行训练、抢险救灾", [.flightRescueExerciseEmergency])
    , ("试飞试航、武器装备科研试验", [.testFlightResearchOceanVoyage]) ]

private theorem importantMilCommCategories_anchor :
    importantMilCommCategories.provision =
      ⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 7, "1"⟩ ∧
    importantMilCommCategories.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第369条及《法释〔2007〕13号》危害军事通信核验输入（金额以整数“分”计，100万元 = `100_000_000` 分）。 -/
@[legal_model] structure MilCommOffenceFacts where
  /-- 是否具备故意毁坏/破坏/干扰侵占军事通信行为（第1条）。 -/
  intentionalActEstablished : FactStatus
  /-- 过失损坏军事通信行为是否成立（第3条）。 -/
  negligentActEstablished : FactStatus
  /-- 涉案通信是否落入第7条第1款明列重要军事通信类别。 -/
  importantCategory : Option ImportantMilCommCategory
  /-- 涉案通信是否属于第7条第1款“等重要军事任务中的通信”外部认定。 -/
  otherImportantTaskComm : FactStatus
  /-- 是否造成重要军事通信中断或者严重障碍。 -/
  importantCommInterruptedOrObstructed : FactStatus
  /-- 第2条第（一）项 / 第4条第（一）项：严重影响部队完成作战任务或者致使部队在作战中遭受损失。 -/
  seriousCombatImpactOrLoss : FactStatus
  /-- 第2条第（二）项 / 第4条第（二）项：造成抢险救灾、军事演习或处置突发性事件通信中断或严重障碍并因此贻误部队行动。 -/
  delayedRescueExerciseOrEmergencyAction : FactStatus
  /-- 贻误行动致使死亡人数（阈值 `≥ 3`）。 -/
  deaths : Nat
  /-- 贻误行动致使重伤人数（阈值 `≥ 10`）。 -/
  seriousInjuries : Nat
  /-- 贻误行动致使财产损失（整数“分”，100万元 = `100_000_000` 分）。 -/
  propertyLossFen : Nat
  /-- 第2条第（三）项：破坏重要军事通信次数（仅限故意第2条，阈值 `≥ 3`；第4条过失未设此项）。 -/
  importantDestructionCount : Nat
  /-- 第2条第（四）项 / 第4条第（三）项：其他情节特别严重 / 其他后果特别严重的情形。 -/
  otherEspeciallySerious : FactStatus
  /-- 第369条第3款：是否处于战时。 -/
  isWartime : FactStatus
  deriving DecidableEq, Repr

/-- 第369条危害军事通信量刑档输出。 -/
@[legal_model] structure MilCommAssessment where
  band : CustodialBand
  /-- 第369条第3款战时从重处罚标记。 -/
  wartimeAggravated : Bool
  deriving DecidableEq, Repr

/-- 第369条第1款、第3款 × 《法释〔2007〕13号》第1、2、7条：故意破坏军事通信罪模型。 -/
@[legal_model] def art369p1IntentionalMilCommModel :
    LegalModel (MilCommOffenceFacts → Option MilCommAssessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 369, "1"⟩,
       "破坏武器装备、军事设施、军事通信的，处三年以下有期徒刑、拘役或者管制；破坏重要武器装备、军事设施、军事通信的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 369, "3"⟩,
            "战时犯前两款罪的，从重处罚。"⟩,
          .relatedProvision, "第369条第3款战时从重处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 1, "1"⟩,
            "故意实施损毁军事通信线路、设备，破坏军事通信计算机信息系统，干扰、侵占军事通信电磁频谱等行为的，依照刑法第三百六十九条第一款的规定，以破坏军事通信罪定罪，处三年以下有期徒刑、拘役或者管制；破坏重要军事通信的，处三年以上十年以下有期徒刑。"⟩,
          .authoritativeInterpretation, "《法释〔2007〕13号》第1条故意破坏军事通信基础档与重要档。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 2, "1"⟩,
            "实施破坏军事通信行为，具有下列情形之一的，属于刑法第三百六十九条第一款规定的“情节特别严重”，以破坏军事通信罪定罪，处十年以上有期徒刑、无期徒刑或者死刑：（一）造成重要军事通信中断或者严重障碍，严重影响部队完成作战任务或者致使部队在作战中遭受损失的；（二）造成部队执行抢险救灾、军事演习或者处置突发性事件等任务的通信中断或者严重障碍，并因此贻误部队行动，致使死亡3人以上、重伤10人以上或者财产损失100万元以上的；（三）破坏重要军事通信三次以上的；（四）其他情节特别严重的情形。"⟩,
          .authoritativeInterpretation, "《法释〔2007〕13号》第2条情节特别严重四项标准。"⟩ ]
     conclusion := "故意破坏军事通信基本档为0至36个月（含拘役、管制）；破坏重要军事通信升为36至120个月；满足第2条四项之一（含作战严重影响/损失、贻误行动致3死/10重伤/100万元损失、破坏重要军事通信3次以上、其他特别严重）升为120至180个月、无期或死刑；战时从重处罚。"
     scopeNote := "财产损失统一以整数分计（100万元 = 100,000,000 分）；本模型聚焦军事通信，不重复武器装备与军事设施的具体毁损鉴定标准。"
     externalFacts := ["军事通信属性、中断或严重障碍标准、因果关系与战时状态。"] },
   fun f =>
     if f.intentionalActEstablished != .established then
       none
     else
       let isImportant : Bool :=
         f.importantCategory.isSome || f.otherImportantTaskComm == .established
       let item1 : Bool :=
         f.importantCommInterruptedOrObstructed == .established &&
         f.seriousCombatImpactOrLoss == .established
       let item2 : Bool :=
         f.delayedRescueExerciseOrEmergencyAction == .established &&
         (3 ≤ f.deaths || 10 ≤ f.seriousInjuries || 100_000_000 ≤ f.propertyLossFen)
       let item3 : Bool := 3 ≤ f.importantDestructionCount
       let item4 : Bool := f.otherEspeciallySerious == .established
       let band : CustodialBand :=
         if item1 || item2 || item3 || item4 then
           ⟨120, 180, false, false, false, true, true, .none⟩
         else if isImportant then
           ⟨36, 120, false, false, false, false, false, .none⟩
         else
           ⟨0, 36, true, true, false, false, false, .none⟩
       some ⟨band, f.isWartime == .established⟩⟩

private theorem art369p1IntentionalMilCommModel_anchor :
    art369p1IntentionalMilCommModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 369, "1"⟩ ∧
    art369p1IntentionalMilCommModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 369, "3"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 1, "1"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 2, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第369条第2款、第3款 × 《法释〔2007〕13号》第3、4条：过失损坏军事通信罪模型（明示无第2条第（三）项“三次以上”升档条款）。 -/
@[legal_model] def art369p2NegligentMilCommModel :
    LegalModel (MilCommOffenceFacts → Option MilCommAssessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 369, "2"⟩,
       "过失犯前款罪，造成严重后果的，处三年以下有期徒刑或者拘役；造成特别严重后果的，处三年以上七年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 369, "3"⟩,
            "战时犯前两款罪的，从重处罚。"⟩,
          .relatedProvision, "第369条第3款战时从重处罚同样适用于第2款过失罪。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 3, "1"⟩,
            "过失损坏军事通信，造成重要军事通信中断或者严重障碍的，属于刑法第三百六十九条第二款规定的“造成严重后果”，以过失损坏军事通信罪定罪，处三年以下有期徒刑或者拘役。"⟩,
          .authoritativeInterpretation, "《法释〔2007〕13号》第3条过失入罪“造成严重后果”标准。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 4, "1"⟩,
            "过失损坏军事通信，具有下列情形之一的，属于刑法第三百六十九条第二款规定的“造成特别严重后果”，以过失损坏军事通信罪定罪，处三年以上七年以下有期徒刑：（一）造成重要军事通信中断或者严重障碍，严重影响部队完成作战任务或者致使部队在作战中遭受损失的；（二）造成部队执行抢险救灾、军事演习或者处置突发性事件等任务的通信中断或者严重障碍，并因此贻误部队行动，致使死亡3人以上、重伤10人以上或者财产损失100万元以上的；（三）其他后果特别严重的情形。"⟩,
          .authoritativeInterpretation, "《法释〔2007〕13号》第4条过失“造成特别严重后果”三项标准（不含次数项）。"⟩ ]
     conclusion := "过失损坏军事通信须达“造成严重后果”（重要军事通信中断或严重障碍）方入0至36个月（含拘役），达第4条三项之一升为36至84个月；与故意第2条不同，第4条未设“三次以上”次数升档条款；第369条第3款战时从重双向覆盖。"
     scopeNote := "普通（非重要）军事通信受损且未达第4条各情形的，不凭第3条构成过失犯罪。" },
   fun f =>
     if f.negligentActEstablished != .established then
       none
     else
       let item1 : Bool :=
         f.importantCommInterruptedOrObstructed == .established &&
         f.seriousCombatImpactOrLoss == .established
       let item2 : Bool :=
         f.delayedRescueExerciseOrEmergencyAction == .established &&
         (3 ≤ f.deaths || 10 ≤ f.seriousInjuries || 100_000_000 ≤ f.propertyLossFen)
       let item3 : Bool := f.otherEspeciallySerious == .established
       if item1 || item2 || item3 then
         some ⟨⟨36, 84, false, false, false, false, false, .none⟩, f.isWartime == .established⟩
       else if f.importantCommInterruptedOrObstructed == .established then
         some ⟨⟨0, 36, true, false, false, false, false, .none⟩, f.isWartime == .established⟩
       else
         none⟩

private theorem art369p2NegligentMilCommModel_anchor :
    art369p2NegligentMilCommModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 369, "2"⟩ ∧
    art369p2NegligentMilCommModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 369, "3"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 3, "1"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 4, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 7（第369条第1款 × 《法释〔2007〕13号》第1—2条故意破坏军事通信全称分档与 ±1 阈值边界定理）：
1. 故意行为成立时，输出“情节特别严重”档（`[120, 180]` 个月/无期/死刑）当且仅当满足第2条四项条件之一；
2. 精确 ±1 见证覆盖全部四项数量阈值：死亡 `2` vs `3` 人、重伤 `9` vs `10` 人、财产损失 `99,999,999` vs `100,000,000` 分（100万元）、破坏重要军事通信 `2` vs `3` 次。 -/
theorem art369_intentional_fashi2007_13_tiers_and_boundaries_iff
    (f : MilCommOffenceFacts) :
    (art369p1IntentionalMilCommModel.expected f =
        some ⟨⟨120, 180, false, false, false, true, true, .none⟩, f.isWartime == .established⟩ ↔
      f.intentionalActEstablished = .established ∧
      ((f.importantCommInterruptedOrObstructed = .established ∧ f.seriousCombatImpactOrLoss = .established) ∨
       (f.delayedRescueExerciseOrEmergencyAction = .established ∧
         (3 ≤ f.deaths ∨ 10 ≤ f.seriousInjuries ∨ 100_000_000 ≤ f.propertyLossFen)) ∨
       3 ≤ f.importantDestructionCount ∨
       f.otherEspeciallySerious = .established)) ∧
    let base : MilCommOffenceFacts :=
      { intentionalActEstablished := .established
        negligentActEstablished := .negated
        importantCategory := some .troopsInCombat
        otherImportantTaskComm := .negated
        importantCommInterruptedOrObstructed := .established
        seriousCombatImpactOrLoss := .negated
        delayedRescueExerciseOrEmergencyAction := .established
        deaths := 0
        seriousInjuries := 0
        propertyLossFen := 0
        importantDestructionCount := 0
        otherEspeciallySerious := .negated
        isWartime := .negated }
    let impBand : CustodialBand := ⟨36, 120, false, false, false, false, false, .none⟩
    let topBand : CustodialBand := ⟨120, 180, false, false, false, true, true, .none⟩
    art369p1IntentionalMilCommModel.expected { base with deaths := 2 } = some ⟨impBand, false⟩ ∧
    art369p1IntentionalMilCommModel.expected { base with deaths := 3 } = some ⟨topBand, false⟩ ∧
    art369p1IntentionalMilCommModel.expected { base with seriousInjuries := 9 } = some ⟨impBand, false⟩ ∧
    art369p1IntentionalMilCommModel.expected { base with seriousInjuries := 10 } = some ⟨topBand, false⟩ ∧
    art369p1IntentionalMilCommModel.expected { base with propertyLossFen := 99_999_999 } = some ⟨impBand, false⟩ ∧
    art369p1IntentionalMilCommModel.expected { base with propertyLossFen := 100_000_000 } = some ⟨topBand, false⟩ ∧
    art369p1IntentionalMilCommModel.expected { base with importantDestructionCount := 2 } = some ⟨impBand, false⟩ ∧
    art369p1IntentionalMilCommModel.expected { base with importantDestructionCount := 3 } = some ⟨topBand, false⟩ := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  cases f with
  | mk act neg cat otherImp interr combat delayed d s loss cnt otherEs war =>
      simp only [art369p1IntentionalMilCommModel]
      cases act <;> try (simp; done)
      by_cases h1 : interr = .established ∧ combat = .established
      · simp [h1]
      · by_cases h2 : delayed = .established ∧ (3 ≤ d ∨ 10 ≤ s ∨ 100_000_000 ≤ loss)
        · simp [h2]
          omega
        · by_cases h3 : 3 ≤ cnt
          · simp [h3]
          · by_cases h4 : otherEs = .established
            · simp [h4]
            · have hb1 : (interr == .established && combat == .established) = false := by
                cases interr <;> cases combat <;> simp_all
              have hb2 : (delayed == .established &&
                  (decide (3 ≤ d) || decide (10 ≤ s) || decide (100_000_000 ≤ loss))) = false := by
                cases delayed <;> simp_all
              have hb4 : (otherEs == .established) = false := by
                cases otherEs <;> simp_all
              by_cases himp : (cat.isSome || otherImp == .established) = true
              · simp [hb1, hb2, hb4, himp, h1, h2, h3, h4]
              · simp [hb1, hb2, hb4, himp, h1, h2, h3, h4]

/-- 定理 8（第369条第2款过失全称刻画、第3款战时双向从重及无隐藏“三次以上”不对称定理）：
1. 过失损坏军事通信升入 `[36, 84]` 个月“造成特别严重后果”档当且仅当过失行为成立且满足第4条三项情形之一；
2. 次数变量 `importantDestructionCount` 对第369条第2款输出恒完全无关（`∀ c1 c2` 保持不变），
   即使 `importantDestructionCount = 5` 仍将故意行为推至死刑档而无法使过失行为升档；
3. 第369条第3款战时从重标记对第1款故意与第2款过失均同步生效。 -/
theorem art369_negligent_vs_intentional_repeat_asymmetry_and_wartime_iff
    (f : MilCommOffenceFacts) (c1 c2 : Nat) :
    (art369p2NegligentMilCommModel.expected f =
        some ⟨⟨36, 84, false, false, false, false, false, .none⟩, f.isWartime == .established⟩ ↔
      f.negligentActEstablished = .established ∧
      ((f.importantCommInterruptedOrObstructed = .established ∧ f.seriousCombatImpactOrLoss = .established) ∨
       (f.delayedRescueExerciseOrEmergencyAction = .established ∧
         (3 ≤ f.deaths ∨ 10 ≤ f.seriousInjuries ∨ 100_000_000 ≤ f.propertyLossFen)) ∨
       f.otherEspeciallySerious = .established)) ∧
    art369p2NegligentMilCommModel.expected { f with importantDestructionCount := c1 } =
      art369p2NegligentMilCommModel.expected { f with importantDestructionCount := c2 } ∧
    let repeatOnly : MilCommOffenceFacts :=
      { intentionalActEstablished := .established
        negligentActEstablished := .established
        importantCategory := some .readinessAlertGrade
        otherImportantTaskComm := .negated
        importantCommInterruptedOrObstructed := .established
        seriousCombatImpactOrLoss := .negated
        delayedRescueExerciseOrEmergencyAction := .negated
        deaths := 0
        seriousInjuries := 0
        propertyLossFen := 0
        importantDestructionCount := 5
        otherEspeciallySerious := .negated
        isWartime := .established }
    art369p1IntentionalMilCommModel.expected repeatOnly =
      some ⟨⟨120, 180, false, false, false, true, true, .none⟩, true⟩ ∧
    art369p2NegligentMilCommModel.expected repeatOnly =
      some ⟨⟨0, 36, true, false, false, false, false, .none⟩, true⟩ := by
  refine ⟨?_, ?_, rfl, rfl⟩
  · cases f with
    | mk act neg cat otherImp interr combat delayed d s loss cnt otherEs war =>
        simp only [art369p2NegligentMilCommModel]
        cases neg <;> try (simp; done)
        by_cases h1 : interr = .established ∧ combat = .established
        · simp [h1]
        · by_cases h2 : delayed = .established ∧ (3 ≤ d ∨ 10 ≤ s ∨ 100_000_000 ≤ loss)
          · simp [h2]
            omega
          · by_cases h3 : otherEs = .established
            · simp [h3]
            · have hb1 : (interr == .established && combat == .established) = false := by
                cases interr <;> cases combat <;> simp_all
              have hb2 : (delayed == .established &&
                  (decide (3 ≤ d) || decide (10 ≤ s) || decide (100_000_000 ≤ loss))) = false := by
                cases delayed <;> simp_all
              have hb3 : (otherEs == .established) = false := by
                cases otherEs <;> simp_all
              cases interr <;> simp [hb1, hb2, hb3, h2, h3]
  · cases f; rfl

/-- 《法释〔2007〕13号》第5条建设、施工单位主管/施工管理人员责任分流结果（未触发以 `Option` 的 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive ConstructionSupervisorLiability where
  | intentionalArt369p1
  | negligentArt369p2
  deriving DecidableEq, Repr

@[legal_model] def constructionSupervisorLiabilities :
    LegalModel (List ConstructionSupervisorLiability) :=
  ⟨{ source := ⟨⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 5, "1"⟩,
       "建设、施工单位直接负责的主管人员、施工管理人员，明知是军事通信线路、设备而指使、强令、纵容他人予以损毁的，或者不听管护人员劝阻，指使、强令、纵容他人违章作业，造成军事通信线路、设备损毁的，以破坏军事通信罪定罪处罚。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 5, "2"⟩,
            "建设、施工单位直接负责的主管人员、施工管理人员，忽视军事通信线路、设备保护标志，指使、纵容他人违章作业，致使军事通信线路、设备损毁，构成犯罪的，以过失损坏军事通信罪定罪处罚。"⟩,
          .relatedProvision, "第5条第2款过失损坏军事通信罪定罪处罚。"⟩ ]
     conclusion := "第5条区分以破坏军事通信罪定罪处罚（故意）与以过失损坏军事通信罪定罪处罚（过失）两类责任结果。"
     scopeNote := "未触发两类情形的以 Option 的 none 表示。" },
   [ .intentionalArt369p1, .negligentArt369p2 ]⟩

@[legal_model] def constructionSupervisorLiabilitiesMapping :
    LegalModel.EnumerationMapping constructionSupervisorLiabilities where
  entries :=
    [ ("以破坏军事通信罪定罪处罚", [.intentionalArt369p1])
    , ("以过失损坏军事通信罪定罪处罚", [.negligentArt369p2]) ]

private theorem constructionSupervisorLiabilities_anchor :
    constructionSupervisorLiabilities.provision =
      ⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 5, "1"⟩ ∧
    constructionSupervisorLiabilities.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 5, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 《法释〔2007〕13号》第5条核验输入。 -/
@[legal_model] structure ConstructionSupervisorFacts where
  /-- 是否系建设、施工单位直接负责的主管人员或施工管理人员。 -/
  isConstructionSupervisor : FactStatus
  /-- 途径一：明知是军事通信线路、设备而指使、强令、纵容他人予以损毁。 -/
  knewAndDirectedDestruction : FactStatus
  /-- 途径二：不听管护人员劝阻，指使、强令、纵容他人违章作业造成损毁。 -/
  ignoredGuardWarningAndDirectedViolation : FactStatus
  /-- 第2款：忽视保护标志，指使、纵容他人违章作业致使损毁且构成犯罪（达到过失入罪后果）。 -/
  ignoredProtectionSignCausedCriminalDamage : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2007〕13号》第5条施工管理人故意/过失定性分流模型。 -/
@[legal_model] def fashi2007_13Art5SupervisorModel :
    LegalModel (ConstructionSupervisorFacts → Option ConstructionSupervisorLiability) :=
  ⟨{ source := ⟨⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 5, "1"⟩,
       "建设、施工单位直接负责的主管人员、施工管理人员，明知是军事通信线路、设备而指使、强令、纵容他人予以损毁的，或者不听管护人员劝阻，指使、强令、纵容他人违章作业，造成军事通信线路、设备损毁的，以破坏军事通信罪定罪处罚。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 5, "2"⟩,
            "建设、施工单位直接负责的主管人员、施工管理人员，忽视军事通信线路、设备保护标志，指使、纵容他人违章作业，致使军事通信线路、设备损毁，构成犯罪的，以过失损坏军事通信罪定罪处罚。"⟩,
          .relatedProvision, "第5条第2款忽视保护标志的过失定罪路径。"⟩ ]
     conclusion := "明知而指使强令纵容损毁，或者不听管护人员劝阻仍指使强令纵容违章作业致损毁的，定故意破坏军事通信罪；仅忽视保护标志致损毁且构成犯罪的，定过失损坏军事通信罪。"
     scopeNote := "第2款“构成犯罪的”须另满足第3条重要军事通信中断或严重障碍的过失入罪后果。" },
   fun f =>
     if f.isConstructionSupervisor != .established then
       none
     else if f.knewAndDirectedDestruction == .established ||
             f.ignoredGuardWarningAndDirectedViolation == .established then
       some .intentionalArt369p1
     else if f.ignoredProtectionSignCausedCriminalDamage == .established then
       some .negligentArt369p2
     else
       none⟩

private theorem fashi2007_13Art5SupervisorModel_anchor :
    fashi2007_13Art5SupervisorModel.provision =
      ⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 5, "1"⟩ ∧
    fashi2007_13Art5SupervisorModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 5, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 9（《法释〔2007〕13号》第5条施工管理人故意/过失分流充要定理）：
主管或施工管理人员身份成立时：
1. 定故意破坏军事通信罪当且仅当“明知并指使强令纵容损毁”或“不听管护人员劝阻指使强令纵容违章作业致损毁”任一成立（即便未单独证立事前明知，不听劝阻亦归故意）；
2. 定过失损坏军事通信罪当且仅当上述两项故意路径均不成立且“忽视保护标志致损毁构成犯罪”成立。 -/
theorem fashi2007_13_art5_construction_supervisor_split_iff
    (f : ConstructionSupervisorFacts) :
    (fashi2007_13Art5SupervisorModel.expected f = some .intentionalArt369p1 ↔
      f.isConstructionSupervisor = .established ∧
      (f.knewAndDirectedDestruction = .established ∨
       f.ignoredGuardWarningAndDirectedViolation = .established)) ∧
    (fashi2007_13Art5SupervisorModel.expected f = some .negligentArt369p2 ↔
      f.isConstructionSupervisor = .established ∧
      f.knewAndDirectedDestruction ≠ .established ∧
      f.ignoredGuardWarningAndDirectedViolation ≠ .established ∧
      f.ignoredProtectionSignCausedCriminalDamage = .established) ∧
    fashi2007_13Art5SupervisorModel.expected ⟨.established, .negated, .established, .established⟩ =
      some .intentionalArt369p1 ∧
    fashi2007_13Art5SupervisorModel.expected ⟨.established, .negated, .negated, .established⟩ =
      some .negligentArt369p2 := by
  refine ⟨?_, ?_, rfl, rfl⟩
  · cases f with
    | mk sup knew guard sign =>
        cases sup <;> cases knew <;> cases guard <;> cases sign <;> decide
  · cases f with
    | mk sup knew guard sign =>
        cases sup <;> cases knew <;> cases guard <;> cases sign <;> decide

/-- 《法释〔2007〕13号》第6条四类竞合场景。 -/
@[legal_model, legal_non_action] inductive MilCommConcurrenceScenario where
  | publicTelecomDamage124
  | theftOfMilCommLines264
  | militaryComputerIntrusion285_286
  | illegalRadioInterference288
  deriving DecidableEq, Repr

@[legal_model] def milCommConcurrenceScenarios : LegalModel (List MilCommConcurrenceScenario) :=
  ⟨{ source := ⟨⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 6, "1"⟩,
       "破坏、过失损坏军事通信，并造成公用电信设施损毁，危害公共安全，同时构成刑法第一百二十四条和第三百六十九条规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "2"⟩,
            "盗窃军事通信线路、设备，不构成盗窃罪，但破坏军事通信的，依照刑法第三百六十九条第一款的规定定罪处罚；同时构成刑法第一百二十四条、第二百六十四条和第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第2款盗窃军事通信线路设备场景。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "3"⟩,
            "违反国家规定，侵入国防建设、尖端科学技术领域的军事通信计算机信息系统，尚未对军事通信造成破坏的，依照刑法第二百八十五条的规定定罪处罚；对军事通信造成破坏，同时构成刑法第二百八十五条、第二百八十六条、第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第3款侵入军事通信计算机信息系统场景。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "4"⟩,
            "违反国家规定，擅自设置、使用无线电台、站，或者擅自占用频率，经责令停止使用后拒不停止使用，干扰无线电通讯正常进行，构成犯罪的，依照刑法第二百八十八条的规定定罪处罚；造成军事通信中断或者严重障碍，同时构成刑法第二百八十八条、第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第4款擅自设台用频扰乱无线电通讯场景。"⟩ ]
     conclusion := "识别《法释〔2007〕13号》第6条四款对应的公用电信设施损毁、盗窃线路设备、侵入计算机信息系统与擅自设台用频四类竞合场景。"
     scopeNote := "每类场景的具体单罪或择一重罪规则由竞合处断模型给出。" },
   [ .publicTelecomDamage124
   , .theftOfMilCommLines264
   , .militaryComputerIntrusion285_286
   , .illegalRadioInterference288 ]⟩

@[legal_model] def milCommConcurrenceScenariosMapping :
    LegalModel.EnumerationMapping milCommConcurrenceScenarios where
  entries :=
    [ ("造成公用电信设施损毁", [.publicTelecomDamage124])
    , ("盗窃军事通信线路、设备", [.theftOfMilCommLines264])
    , ("军事通信计算机信息系统", [.militaryComputerIntrusion285_286])
    , ("擅自设置、使用无线电台、站", [.illegalRadioInterference288]) ]

private theorem milCommConcurrenceScenarios_anchor :
    milCommConcurrenceScenarios.provision =
      ⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 6, "1"⟩ ∧
    milCommConcurrenceScenarios.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "2"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "3"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "4"⟩ ] := ⟨rfl, rfl⟩

/-- 《法释〔2007〕13号》第6条竞合定罪分流结果（不落入第6条情形以 `Option` 的 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive MilCommConcurrenceDisposition where
  | heavierProvisionConcurrence
  | art369p1Alone
  | art285Alone
  | art288Alone
  deriving DecidableEq, Repr

@[legal_model] def milCommConcurrenceDispositions :
    LegalModel (List MilCommConcurrenceDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 6, "1"⟩,
       "破坏、过失损坏军事通信，并造成公用电信设施损毁，危害公共安全，同时构成刑法第一百二十四条和第三百六十九条规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "2"⟩,
            "盗窃军事通信线路、设备，不构成盗窃罪，但破坏军事通信的，依照刑法第三百六十九条第一款的规定定罪处罚；同时构成刑法第一百二十四条、第二百六十四条和第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第2款单定第369条第1款。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "3"⟩,
            "违反国家规定，侵入国防建设、尖端科学技术领域的军事通信计算机信息系统，尚未对军事通信造成破坏的，依照刑法第二百八十五条的规定定罪处罚；对军事通信造成破坏，同时构成刑法第二百八十五条、第二百八十六条、第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第3款单定第285条。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "4"⟩,
            "违反国家规定，擅自设置、使用无线电台、站，或者擅自占用频率，经责令停止使用后拒不停止使用，干扰无线电通讯正常进行，构成犯罪的，依照刑法第二百八十八条的规定定罪处罚；造成军事通信中断或者严重障碍，同时构成刑法第二百八十八条、第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第4款单定第288条。"⟩ ]
     conclusion := "识别择一重罪处断及单定第369条第1款、第285条、第288条四种法定处断结果。"
     scopeNote := "未触发第6条任一情形的以 Option 的 none 表示。" },
   [ .heavierProvisionConcurrence, .art369p1Alone, .art285Alone, .art288Alone ]⟩

@[legal_model] def milCommConcurrenceDispositionsMapping :
    LegalModel.EnumerationMapping milCommConcurrenceDispositions where
  entries :=
    [ ("依照处罚较重的规定定罪处罚", [.heavierProvisionConcurrence])
    , ("刑法第三百六十九条第一款", [.art369p1Alone])
    , ("刑法第二百八十五条", [.art285Alone])
    , ("刑法第二百八十八条", [.art288Alone]) ]

private theorem milCommConcurrenceDispositions_anchor :
    milCommConcurrenceDispositions.provision =
      ⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 6, "1"⟩ ∧
    milCommConcurrenceDispositions.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "2"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "3"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "4"⟩ ] := ⟨rfl, rfl⟩

/-- 《法释〔2007〕13号》第6条竞合输入。 -/
@[legal_model] structure MilCommConcurrenceFacts where
  scenario : MilCommConcurrenceScenario
  /-- 关联普通罪名（第124、264、285、288条）是否单独成罪。 -/
  otherOffenceConstituted : Bool
  /-- 是否同时对军事通信造成破坏（或中断/严重障碍）并构成第369条之罪。 -/
  art369Constituted : Bool
  deriving DecidableEq, Repr

/-- 《法释〔2007〕13号》第6条第1至4款：危害军事通信竞合处断模型。 -/
@[legal_model] def fashi2007_13Art6ConcurrenceModel :
    LegalModel (MilCommConcurrenceFacts → Option MilCommConcurrenceDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 6, "1"⟩,
       "破坏、过失损坏军事通信，并造成公用电信设施损毁，危害公共安全，同时构成刑法第一百二十四条和第三百六十九条规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "2"⟩,
            "盗窃军事通信线路、设备，不构成盗窃罪，但破坏军事通信的，依照刑法第三百六十九条第一款的规定定罪处罚；同时构成刑法第一百二十四条、第二百六十四条和第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第2款盗窃军事通信线路设备的单罪/择一重罪分流。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "3"⟩,
            "违反国家规定，侵入国防建设、尖端科学技术领域的军事通信计算机信息系统，尚未对军事通信造成破坏的，依照刑法第二百八十五条的规定定罪处罚；对军事通信造成破坏，同时构成刑法第二百八十五条、第二百八十六条、第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第3款侵入军事通信计算机信息系统的单罪/择一重罪分流。"⟩
       , ⟨⟨⟨.pending "fashi_2007_13"
              "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
            "2007-06-29", 6, "4"⟩,
            "违反国家规定，擅自设置、使用无线电台、站，或者擅自占用频率，经责令停止使用后拒不停止使用，干扰无线电通讯正常进行，构成犯罪的，依照刑法第二百八十八条的规定定罪处罚；造成军事通信中断或者严重障碍，同时构成刑法第二百八十八条、第三百六十九条第一款规定的犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第6条第4款扰乱无线电通讯管理秩序的单罪/择一重罪分流。"⟩ ]
     conclusion := "四类场景在同时构成第369条与关联罪名时一律择一重罪处断；盗窃未达盗窃罪但破坏军事通信的仅定第369条第1款；侵入系统未破坏军事通信的仅定第285条；非法设台未致军事通信中断或严重障碍的仅定第288条。"
     scopeNote := "仅核定罪名择一与单罪归属，各条具体较重法定刑比较结合具体档位另算。" },
   fun f =>
     match f.scenario with
     | .publicTelecomDamage124 =>
         if f.otherOffenceConstituted && f.art369Constituted then
           some .heavierProvisionConcurrence
         else
           none
     | .theftOfMilCommLines264 =>
         if f.otherOffenceConstituted && f.art369Constituted then
           some .heavierProvisionConcurrence
         else if !f.otherOffenceConstituted && f.art369Constituted then
           some .art369p1Alone
         else
           none
     | .militaryComputerIntrusion285_286 =>
         if f.otherOffenceConstituted && f.art369Constituted then
           some .heavierProvisionConcurrence
         else if f.otherOffenceConstituted && !f.art369Constituted then
           some .art285Alone
         else
           none
     | .illegalRadioInterference288 =>
         if f.otherOffenceConstituted && f.art369Constituted then
           some .heavierProvisionConcurrence
         else if f.otherOffenceConstituted && !f.art369Constituted then
           some .art288Alone
         else
           none⟩

private theorem fashi2007_13Art6ConcurrenceModel_anchor :
    fashi2007_13Art6ConcurrenceModel.provision =
      ⟨.pending "fashi_2007_13"
         "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
       "2007-06-29", 6, "1"⟩ ∧
    fashi2007_13Art6ConcurrenceModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "2"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "3"⟩
      , ⟨.pending "fashi_2007_13"
           "最高人民法院关于审理危害军事通信刑事案件具体应用法律若干问题的解释",
         "2007-06-29", 6, "4"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 10（《法释〔2007〕13号》第6条四类竞合分流充要定理）：
1. 任意场景触发择一重罪处断当且仅当关联罪名与第369条同时构成；
2. 盗窃不构成盗窃罪但构成第369条的独定第369条第1款；
3. 侵入军事通信计算机系统未破坏军事通信的独定第285条；
4. 非法设台用频未致军事通信中断或严重障碍的独定第288条。 -/
theorem fashi2007_13_art6_concurrence_routing_iff (f : MilCommConcurrenceFacts) :
    (fashi2007_13Art6ConcurrenceModel.expected f = some .heavierProvisionConcurrence ↔
      f.otherOffenceConstituted = true ∧ f.art369Constituted = true) ∧
    (fashi2007_13Art6ConcurrenceModel.expected f = some .art369p1Alone ↔
      f.scenario = .theftOfMilCommLines264 ∧
      f.otherOffenceConstituted = false ∧ f.art369Constituted = true) ∧
    (fashi2007_13Art6ConcurrenceModel.expected f = some .art285Alone ↔
      f.scenario = .militaryComputerIntrusion285_286 ∧
      f.otherOffenceConstituted = true ∧ f.art369Constituted = false) ∧
    (fashi2007_13Art6ConcurrenceModel.expected f = some .art288Alone ↔
      f.scenario = .illegalRadioInterference288 ∧
      f.otherOffenceConstituted = true ∧ f.art369Constituted = false) := by
  cases f with
  | mk sc oth a369 =>
      cases sc <;> cases oth <;> cases a369 <;> decide

/-! ## 3. 刑法分则第七章：武装部队公文、制式服装、车辆号牌与“明知”三层分离（第375条 × `法释〔2011〕16号` 第1至7条） -/

/-- 第375条三款核心客体分支。 -/
@[legal_model, legal_non_action] inductive Art375Branch where
  | officialDocsCertsSeals375p1
  | uniforms375p2
  | vehiclePlatesAndEmblems375p3
  deriving DecidableEq, Repr

@[legal_model] def art375Branches : LegalModel (List Art375Branch) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 375, "1"⟩,
       "伪造、变造、买卖或者盗窃、抢夺武装部队公文、证件、印章的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处三年以上十年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 375, "2"⟩,
            "非法生产、买卖武装部队制式服装，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金。"⟩,
          .relatedProvision, "第375条第2款非法生产、买卖武装部队制式服装罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 375, "3"⟩,
            "伪造、盗窃、买卖或者非法提供、使用武装部队车辆号牌等专用标志，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩,
          .relatedProvision, "第375条第3款武装部队车辆号牌等专用标志犯罪。"⟩ ]
     conclusion := "第375条分设公文证件印章（第1款）、制式服装（第2款）与车辆号牌等专用标志（第3款）三支罪名结构。"
     scopeNote := "第4款单位犯罪仅涵盖第2款与第3款，不涵盖第1款。" },
   [ .officialDocsCertsSeals375p1, .uniforms375p2, .vehiclePlatesAndEmblems375p3 ]⟩

@[legal_model] def art375BranchesMapping :
    LegalModel.EnumerationMapping art375Branches where
  entries :=
    [ ("武装部队公文、证件、印章", [.officialDocsCertsSeals375p1])
    , ("武装部队制式服装", [.uniforms375p2])
    , ("武装部队车辆号牌等专用标志", [.vehiclePlatesAndEmblems375p3]) ]

private theorem art375Branches_anchor :
    art375Branches.provision = ⟨.registered "cn_08_001", "2024-03-01", 375, "1"⟩ ∧
    art375Branches.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 375, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 375, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 第375条第1款 × 《法释〔2011〕16号》第1条武装部队公文、证件、印章数量输入。 -/
@[legal_model] structure Art375p1DocsFacts where
  /-- 涉案武装部队公文件数（入罪 `≥ 1`，五倍情节严重 `≥ 5`）。 -/
  officialDocsCount : Nat
  /-- 涉案军官证、士兵证、车辆行驶证、驾驶证或其他证件本数（入罪 `≥ 2`，五倍情节严重 `≥ 10`）。 -/
  certificatesCount : Nat
  /-- 涉案机关印章、车辆牌证印章或其他印章枚数（入罪 `≥ 1`，五倍情节严重 `≥ 5`）。 -/
  sealsCount : Nat
  /-- 第1条第2款：是否造成严重后果。 -/
  seriousConsequences : FactStatus
  deriving DecidableEq, Repr

/-- 第375条第1款 × 《法释〔2011〕16号》第1条模型。 -/
@[legal_model] def fashi2011_16Art1DocsModel :
    LegalModel (Art375p1DocsFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 1, "1"⟩,
       "伪造、变造、买卖或者盗窃、抢夺武装部队公文、证件、印章，具有下列情形之一的，应当依照刑法第三百七十五条第一款的规定，以伪造、变造、买卖武装部队公文、证件、印章罪或者盗窃、抢夺武装部队公文、证件、印章罪定罪处罚：（一）伪造、变造、买卖或者盗窃、抢夺武装部队公文一件以上的；（二）伪造、变造、买卖或者盗窃、抢夺武装部队军官证、士兵证、车辆行驶证、车辆驾驶证或者其他证件二本以上的；（三）伪造、变造、买卖或者盗窃、抢夺武装部队机关印章、车辆牌证印章或者其他印章一枚以上的。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2011_16"
              "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
            "2011-08-01", 1, "2"⟩,
            "实施前款规定的行为，数量达到第（一）至（三）项规定标准五倍以上或者造成严重后果的，应当认定为刑法第三百七十五条第一款规定的“情节严重”。"⟩,
          .authoritativeInterpretation, "《法释〔2011〕16号》第1条第2款五倍以上或严重后果升档标准。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 375, "1"⟩,
            "伪造、变造、买卖或者盗窃、抢夺武装部队公文、证件、印章的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处三年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "刑法第375条第1款两档法定刑。"⟩ ]
     conclusion := "公文1件、证件2本、印章1枚以上入基本档（0至36个月含拘役/管制/单剥）；数量达五倍（公文5件、证件10本、印章5枚以上）或造成严重后果升入情节严重档（36至120个月）。"
     scopeNote := "跨类别折算规则未在条文规定，本模型按三项独立闭区间阈值核验。" },
   fun f =>
     let entry : Bool :=
       1 ≤ f.officialDocsCount || 2 ≤ f.certificatesCount || 1 ≤ f.sealsCount
     let serious : Bool :=
       5 ≤ f.officialDocsCount || 10 ≤ f.certificatesCount || 5 ≤ f.sealsCount ||
       f.seriousConsequences == .established
     if serious then
       some ⟨36, 120, false, false, false, false, false, .none⟩
     else if entry then
       some ⟨0, 36, true, true, true, false, false, .none⟩
     else
       none⟩

private theorem fashi2011_16Art1DocsModel_anchor :
    fashi2011_16Art1DocsModel.provision =
      ⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 1, "1"⟩ ∧
    fashi2011_16Art1DocsModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2011_16"
           "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
         "2011-08-01", 1, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 375, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 11（第375条第1款 × 《法释〔2011〕16号》第1条公文证件印章五倍阶梯充要与 ±1 边界定理）：
1. 升入 `[36, 120]` 个月情节严重档当且仅当公文 `≥ 5`、证件 `≥ 10`、印章 `≥ 5` 或严重后果成立；
2. 落入 `[0, 36]` 个月基本档当且仅当不满足情节严重条件且满足公文 `≥ 1`、证件 `≥ 2` 或印章 `≥ 1`；
3. 附 `0/1/0` vs `1/2/1` 与 `4/9/4` vs `5/10/5` 全部 ±1 边界见证。 -/
theorem fashi2011_16_art1_docs_fivefold_ladder_iff (f : Art375p1DocsFacts) :
    (fashi2011_16Art1DocsModel.expected f =
        some ⟨36, 120, false, false, false, false, false, .none⟩ ↔
      5 ≤ f.officialDocsCount ∨ 10 ≤ f.certificatesCount ∨ 5 ≤ f.sealsCount ∨
      f.seriousConsequences = .established) ∧
    (fashi2011_16Art1DocsModel.expected f =
        some ⟨0, 36, true, true, true, false, false, .none⟩ ↔
      ¬(5 ≤ f.officialDocsCount ∨ 10 ≤ f.certificatesCount ∨ 5 ≤ f.sealsCount ∨
        f.seriousConsequences = .established) ∧
      (1 ≤ f.officialDocsCount ∨ 2 ≤ f.certificatesCount ∨ 1 ≤ f.sealsCount)) ∧
    fashi2011_16Art1DocsModel.expected ⟨0, 1, 0, .negated⟩ = none ∧
    fashi2011_16Art1DocsModel.expected ⟨1, 0, 0, .negated⟩ =
      some ⟨0, 36, true, true, true, false, false, .none⟩ ∧
    fashi2011_16Art1DocsModel.expected ⟨0, 2, 0, .negated⟩ =
      some ⟨0, 36, true, true, true, false, false, .none⟩ ∧
    fashi2011_16Art1DocsModel.expected ⟨0, 0, 1, .negated⟩ =
      some ⟨0, 36, true, true, true, false, false, .none⟩ ∧
    fashi2011_16Art1DocsModel.expected ⟨4, 9, 4, .negated⟩ =
      some ⟨0, 36, true, true, true, false, false, .none⟩ ∧
    fashi2011_16Art1DocsModel.expected ⟨5, 0, 0, .negated⟩ =
      some ⟨36, 120, false, false, false, false, false, .none⟩ ∧
    fashi2011_16Art1DocsModel.expected ⟨0, 10, 0, .negated⟩ =
      some ⟨36, 120, false, false, false, false, false, .none⟩ ∧
    fashi2011_16Art1DocsModel.expected ⟨0, 0, 5, .negated⟩ =
      some ⟨36, 120, false, false, false, false, false, .none⟩ := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · cases f with
    | mk d c s sc =>
        simp only [fashi2011_16Art1DocsModel]
        by_cases hs : 5 ≤ d ∨ 10 ≤ c ∨ 5 ≤ s ∨ sc = .established
        · have hbs : (decide (5 ≤ d) || decide (10 ≤ c) || decide (5 ≤ s) || sc == .established) = true := by
            rcases hs with h | h | h | h <;> simp [h]
          simp [hbs, hs]
        · have hbs : (decide (5 ≤ d) || decide (10 ≤ c) || decide (5 ≤ s) || sc == .established) = false := by
            cases sc <;> simp_all
          by_cases he : (decide (1 ≤ d) || decide (2 ≤ c) || decide (1 ≤ s)) = true
          · simp [hbs, he, hs]
          · simp [hbs, he, hs]
  · cases f with
    | mk d c s sc =>
        simp only [fashi2011_16Art1DocsModel]
        by_cases hs : 5 ≤ d ∨ 10 ≤ c ∨ 5 ≤ s ∨ sc = .established
        · have hbs : (decide (5 ≤ d) || decide (10 ≤ c) || decide (5 ≤ s) || sc == .established) = true := by
            rcases hs with h | h | h | h <;> simp [h]
          simp [hbs, hs]
        · have hbs : (decide (5 ≤ d) || decide (10 ≤ c) || decide (5 ≤ s) || sc == .established) = false := by
            cases sc <;> simp_all
          by_cases he : 1 ≤ d ∨ 2 ≤ c ∨ 1 ≤ s
          · have hbe : (decide (1 ≤ d) || decide (2 ≤ c) || decide (1 ≤ s)) = true := by
              rcases he with h | h | h <;> simp [h]
            simp [hbs, hbe, hs, he]
          · have hbe : (decide (1 ≤ d) || decide (2 ≤ c) || decide (1 ≤ s)) = false := by
              simp_all
            simp [hbs, hbe, hs, he]

/-- 第375条第2款 × 《法释〔2011〕16号》第2条武装部队现行装备制式服装核验输入。
说明：`illegalTurnoverFen`（非法经营数额）与 `illegalGainFen`（违法所得数额）系两条独立核算口径，
各自对比 2 万元（`2_000_000` 分）与 5 千元（`500_000` 分）阈值，绝不相互相加重复计入。 -/
@[legal_model] structure Art375p2UniformsFacts where
  /-- 是否属现行装备的武装部队制式服装（含第4条买卖仿制现行装备制式服装）。 -/
  currentIssueUniform : FactStatus
  /-- 成套制式服装数量（阈值 `≥ 30` 套）。 -/
  fullUniformSets : Nat
  /-- 非成套制式服装件数（阈值 `≥ 100` 件）。 -/
  nonSetUniformPieces : Nat
  /-- 帽徽、领花、臂章等标志服饰合计件（副）数（阈值 `≥ 100`）。 -/
  insigniaTotal : Nat
  /-- 非法经营数额（整数“分”，2万元 = `2_000_000` 分；与违法所得分开独立比较）。 -/
  illegalTurnoverFen : Nat
  /-- 违法所得数额（整数“分”，5千元 = `500_000` 分；与非法经营数额分开独立比较）。 -/
  illegalGainFen : Nat
  /-- 第（五）项：其他严重情节。 -/
  otherSeriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第375条第2款 × 《法释〔2011〕16号》第2条：非法生产、买卖武装部队制式服装罪模型（单档 `[0, 36]` 个月）。 -/
@[legal_model] def fashi2011_16Art2UniformsModel :
    LegalModel (Art375p2UniformsFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 2, "1"⟩,
       "非法生产、买卖武装部队现行装备的制式服装，具有下列情形之一的，应当认定为刑法第三百七十五条第二款规定的“情节严重”，以非法生产、买卖武装部队制式服装罪定罪处罚：（一）非法生产、买卖成套制式服装三十套以上，或者非成套制式服装一百件以上的；（二）非法生产、买卖帽徽、领花、臂章等标志服饰合计一百件（副）以上的；（三）非法经营数额二万元以上的；（四）违法所得数额五千元以上的；（五）具有其他严重情节的。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 375, "2"⟩,
            "非法生产、买卖武装部队制式服装，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金。"⟩,
          .relatedProvision, "刑法第375条第2款唯一法定刑档（无情节特别严重档）。"⟩ ]
     conclusion := "第375条第2款仅设单一法定刑档（0至36个月含拘役、管制，并处或者单处罚金），须为现行装备制式服装且满足第2条五项门槛之一方达“情节严重”入罪。"
     scopeNote := "非法经营数额与违法所得数额为两项互斥并列衡量口径，分别与2,000,000分、500,000分比较，不相加重复计算。" },
   fun f =>
     if f.currentIssueUniform != .established then
       none
     else if 30 ≤ f.fullUniformSets ||
             100 ≤ f.nonSetUniformPieces ||
             100 ≤ f.insigniaTotal ||
             2_000_000 ≤ f.illegalTurnoverFen ||
             500_000 ≤ f.illegalGainFen ||
             f.otherSeriousCircumstances == .established then
       some ⟨0, 36, true, true, false, false, false, (some .optionalOrSoloFine)⟩
     else
       none⟩

private theorem fashi2011_16Art2UniformsModel_anchor :
    fashi2011_16Art2UniformsModel.provision =
      ⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 2, "1"⟩ ∧
    fashi2011_16Art2UniformsModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 375, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 12（第375条第2款 × 《法释〔2011〕16号》第2条制式服装五项阈值全称刻画与 ±1 边界定理）：
1. 入罪输出唯一单档 `[0, 36]` 个月（并处或者单处罚金），当且仅当属现行装备制式服装且满足 `30` 套 / `100` 件 / `100` 标志服饰 / `2,000,000` 分经营额 / `500,000` 分违法所得 / 其他严重情节之一；
2. 附五组精确 ±1 边界见证（`29/30`、`99/100`、`99/100`、`1,999,999/2,000,000`、`499,999/500,000`）与非现行装备不入罪反例。 -/
theorem fashi2011_16_art2_uniforms_thresholds_and_boundaries_iff
    (f : Art375p2UniformsFacts) :
    (fashi2011_16Art2UniformsModel.expected f =
        some ⟨0, 36, true, true, false, false, false, (some .optionalOrSoloFine)⟩ ↔
      f.currentIssueUniform = .established ∧
      (30 ≤ f.fullUniformSets ∨ 100 ≤ f.nonSetUniformPieces ∨
       100 ≤ f.insigniaTotal ∨ 2_000_000 ≤ f.illegalTurnoverFen ∨
       500_000 ≤ f.illegalGainFen ∨ f.otherSeriousCircumstances = .established)) ∧
    let b : CustodialBand := ⟨0, 36, true, true, false, false, false, (some .optionalOrSoloFine)⟩
    fashi2011_16Art2UniformsModel.expected ⟨.established, 29, 99, 99, 1_999_999, 499_999, .negated⟩ = none ∧
    fashi2011_16Art2UniformsModel.expected ⟨.established, 30, 0, 0, 0, 0, .negated⟩ = some b ∧
    fashi2011_16Art2UniformsModel.expected ⟨.established, 0, 100, 0, 0, 0, .negated⟩ = some b ∧
    fashi2011_16Art2UniformsModel.expected ⟨.established, 0, 0, 100, 0, 0, .negated⟩ = some b ∧
    fashi2011_16Art2UniformsModel.expected ⟨.established, 0, 0, 0, 2_000_000, 0, .negated⟩ = some b ∧
    fashi2011_16Art2UniformsModel.expected ⟨.established, 0, 0, 0, 0, 500_000, .negated⟩ = some b ∧
    fashi2011_16Art2UniformsModel.expected ⟨.negated, 50, 200, 200, 5_000_000, 1_000_000, .established⟩ = none := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  cases f with
  | mk cur sets pcs ins turn gain oth =>
      simp only [fashi2011_16Art2UniformsModel]
      cases cur <;> try (simp; done)
      by_cases h : 30 ≤ sets ∨ 100 ≤ pcs ∨ 100 ≤ ins ∨ 2_000_000 ≤ turn ∨ 500_000 ≤ gain ∨ oth = .established
      · have hb : (decide (30 ≤ sets) || decide (100 ≤ pcs) || decide (100 ≤ ins) ||
            decide (2_000_000 ≤ turn) || decide (500_000 ≤ gain) || oth == .established) = true := by
          rcases h with h1 | h1 | h1 | h1 | h1 | h1 <;> simp [h1]
        simp [hb, h]
      · have hb : (decide (30 ≤ sets) || decide (100 ≤ pcs) || decide (100 ≤ ins) ||
            decide (2_000_000 ≤ turn) || decide (500_000 ≤ gain) || oth == .established) = false := by
          cases oth <;> simp_all
        simp [hb, h]

/-- 基于 `CnLaw.Kernel.TimePeriod` 的精确日历期间核验：
检验连续提供、使用期间 `[startDate, endDate]` 是否达到法定“六个月以上”（`addMonthsClamped? 6`）
及“一年以上”（`addYearsClamped? 1`）；无效日期或倒置区间均按 `.undetermined` 闭环失败，
绝不使用 `180/365` 天近似替代格里高利历月/年。 -/
@[legal_model] structure PlateUsageCalendarSpan where
  startDate : Ymd
  endDate : Ymd
  deriving DecidableEq, Repr

/-- 精确日历期间核验输出。 -/
@[legal_model] structure PlateUsageDurationResult where
  reachedSixCalendarMonths : FactStatus
  reachedOneCalendarYear : FactStatus
  deriving DecidableEq, Repr

@[legal_auxiliary "使用 CnLaw.Kernel.TimePeriod 精确格里高利历 addMonthsClamped?/addYearsClamped? 核验六个月与一年期间"]
def evaluatePlateCalendarSpan (span : PlateUsageCalendarSpan) : PlateUsageDurationResult :=
  if !span.startDate.valid || !span.endDate.valid || !span.startDate.le span.endDate then
    { reachedSixCalendarMonths := .undetermined
      reachedOneCalendarYear := .undetermined }
  else
    let sixM : FactStatus :=
      match span.startDate.addMonthsClamped? 6 with
      | some target => FactStatus.ofBool (target.le span.endDate)
      | none => .undetermined
    let oneY : FactStatus :=
      match span.startDate.addYearsClamped? 1 with
      | some target => FactStatus.ofBool (target.le span.endDate)
      | none => .undetermined
    { reachedSixCalendarMonths := sixM
      reachedOneCalendarYear := oneY }

/-- 第375条第3款 × 《法释〔2011〕16号》第3条武装部队车辆号牌等专用标志核验输入。 -/
@[legal_model] structure Art375p3PlatesFacts where
  /-- 军以上领导机关车辆号牌副数（情节严重 `≥ 1`，五倍特别严重 `≥ 5`）。 -/
  corpsOrAbovePlates : Nat
  /-- 其他武装部队车辆号牌副数（情节严重 `≥ 3`，五倍特别严重 `≥ 15`）。 -/
  otherPlates : Nat
  /-- 军徽、军旗、军种符号或者其他军用标志合计件（副）数（情节严重 `≥ 100`，五倍特别严重 `≥ 500`）。 -/
  militaryEmblemsTotal : Nat
  /-- 连续非法提供、使用军以上领导机关车辆号牌的精确日历起止区间（满6个月直达情节特别严重）。 -/
  corpsPlateContinuousSpan : Option PlateUsageCalendarSpan
  /-- 连续非法提供、使用其他车辆号牌的精确日历起止区间（满6个月入情节严重，满1年入情节特别严重）。 -/
  otherPlateContinuousSpan : Option PlateUsageCalendarSpan
  /-- 多段累计非连续使用军以上号牌是否经外部核实满六个月（用于分段累加情形）。 -/
  corpsPlateSegmentedSixMonths : FactStatus
  /-- 多段累计非连续使用其他号牌是否经外部核实满六个月。 -/
  otherPlateSegmentedSixMonths : FactStatus
  /-- 多段累计非连续使用其他号牌是否经外部核实满一年。 -/
  otherPlateSegmentedOneYear : FactStatus
  /-- 第3条第1款第（四）项：造成严重后果或者恶劣影响。 -/
  seriousConsequenceOrImpact : FactStatus
  /-- 第3条第2款第（三）项：造成特别严重后果或者特别恶劣影响。 -/
  especiallySeriousConsequenceOrImpact : FactStatus
  deriving DecidableEq, Repr

/-- 第375条第3款 × 《法释〔2011〕16号》第3条：武装部队车辆号牌等专用标志犯罪模型。 -/
@[legal_model] def fashi2011_16Art3PlatesModel :
    LegalModel (Art375p3PlatesFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 3, "1"⟩,
       "伪造、盗窃、买卖或者非法提供、使用武装部队车辆号牌等专用标志，具有下列情形之一的，应当认定为刑法第三百七十五条第三款规定的“情节严重”，以伪造、盗窃、买卖、非法提供、非法使用武装部队专用标志罪定罪处罚：（一）伪造、盗窃、买卖或者非法提供、使用武装部队军以上领导机关车辆号牌一副以上或者其他车辆号牌三副以上的；（二）非法提供、使用军以上领导机关车辆号牌之外的其他车辆号牌累计六个月以上的；（三）伪造、盗窃、买卖或者非法提供、使用军徽、军旗、军种符号或者其他军用标志合计一百件（副）以上的；（四）造成严重后果或者恶劣影响的。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2011_16"
              "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
            "2011-08-01", 3, "2"⟩,
            "实施前款规定的行为，具有下列情形之一的，应当认定为刑法第三百七十五条第三款规定的“情节特别严重”：（一）数量达到前款第（一）、（三）项规定标准五倍以上的；（二）非法提供、使用军以上领导机关车辆号牌累计六个月以上或者其他车辆号牌累计一年以上的；（三）造成特别严重后果或者特别恶劣影响的。"⟩,
          .authoritativeInterpretation, "《法释〔2011〕16号》第3条第2款五倍数量及6个月/1年期间升档标准。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 375, "3"⟩,
            "伪造、盗窃、买卖或者非法提供、使用武装部队车辆号牌等专用标志，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩,
          .relatedProvision, "刑法第375条第3款两档自由刑及罚金形态转换（并处或单处罚金 → 强制并处罚金）。"⟩ ]
     conclusion := "情节严重档（0至36个月，并处或单处罚金）由军以上号牌1副、其他号牌3副、其他号牌使用6个月、军用标志100件（副）或严重后果/恶劣影响触发；情节特别严重档（36至84个月，强制并处罚金）由数量五倍（5副/15副/500件副）、军以上号牌使用6个月、其他号牌使用1年或特别严重后果/特别恶劣影响触发。"
     scopeNote := "连续期间通过 TimePeriod 精确日历 addMonthsClamped?/addYearsClamped? 运算，分段累计期间由外部事实输入；非法提供、使用军以上领导机关车辆号牌满6个月直接升入情节特别严重档。" },
   fun f =>
     let corpsSixM : FactStatus :=
       match f.corpsPlateContinuousSpan with
       | some sp => (evaluatePlateCalendarSpan sp).reachedSixCalendarMonths.or f.corpsPlateSegmentedSixMonths
       | none => f.corpsPlateSegmentedSixMonths
     let otherSixM : FactStatus :=
       match f.otherPlateContinuousSpan with
       | some sp => (evaluatePlateCalendarSpan sp).reachedSixCalendarMonths.or f.otherPlateSegmentedSixMonths
       | none => f.otherPlateSegmentedSixMonths
     let otherOneY : FactStatus :=
       match f.otherPlateContinuousSpan with
       | some sp => (evaluatePlateCalendarSpan sp).reachedOneCalendarYear.or f.otherPlateSegmentedOneYear
       | none => f.otherPlateSegmentedOneYear
     let espSerious : Bool :=
       5 ≤ f.corpsOrAbovePlates ||
       15 ≤ f.otherPlates ||
       500 ≤ f.militaryEmblemsTotal ||
       corpsSixM == .established ||
       otherOneY == .established ||
       f.especiallySeriousConsequenceOrImpact == .established
     let serious : Bool :=
       1 ≤ f.corpsOrAbovePlates ||
       3 ≤ f.otherPlates ||
       100 ≤ f.militaryEmblemsTotal ||
       otherSixM == .established ||
       f.seriousConsequenceOrImpact == .established
     if espSerious then
       some ⟨36, 84, false, false, false, false, false, (some .mandatoryConcurrentFine)⟩
     else if serious then
       some ⟨0, 36, true, true, false, false, false, (some .optionalOrSoloFine)⟩
     else
       none⟩

private theorem fashi2011_16Art3PlatesModel_anchor :
    fashi2011_16Art3PlatesModel.provision =
      ⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 3, "1"⟩ ∧
    fashi2011_16Art3PlatesModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2011_16"
           "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
         "2011-08-01", 3, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 375, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 13（第375条第3款 × 《法释〔2011〕16号》第3条车辆号牌五倍阶梯、精确格里高利历期间及罚金转强定理）：
1. 在无连续日历区间输入时，全称刻画情节特别严重（`[36, 84]` 个月 + 强制并处罚金）的充要条件（`5/15/500`、军以上号牌满6个月、其他号牌满1年或特别严重后果/影响）；
2. 精确日历期间见证：闰年月末夹紧 `2023-08-31 → 2024-02-28`（差1天未满6月）vs `2024-02-29`（恰满6月，军以上号牌直达情节特别严重、其他号牌入情节严重），
   `2024-02-29 → 2025-02-27`（未满1年仍处情节严重）vs `2025-02-28`（满1年升情节特别严重），以及倒置/非法日期闭环返回 `.undetermined` 而不误入罪；
3. 附 `0/2/99` vs `1/3/100` 与 `4/14/499` vs `5/15/500` 全部数量 ±1 边界见证。 -/
theorem fashi2011_16_art3_plates_fivefold_and_calendar_duration_iff
    (corps other emb : Nat) (c6 o6 o1 s es : FactStatus) :
    (fashi2011_16Art3PlatesModel.expected ⟨corps, other, emb, none, none, c6, o6, o1, s, es⟩ =
        some ⟨36, 84, false, false, false, false, false, (some .mandatoryConcurrentFine)⟩ ↔
      5 ≤ corps ∨ 15 ≤ other ∨ 500 ≤ emb ∨ c6 = .established ∨ o1 = .established ∨ es = .established) ∧
    let lowBand : CustodialBand := ⟨0, 36, true, true, false, false, false, (some .optionalOrSoloFine)⟩
    let highBand : CustodialBand := ⟨36, 84, false, false, false, false, false, (some .mandatoryConcurrentFine)⟩
    fashi2011_16Art3PlatesModel.expected ⟨0, 2, 99, none, none, .negated, .negated, .negated, .negated, .negated⟩ = none ∧
    fashi2011_16Art3PlatesModel.expected ⟨1, 0, 0, none, none, .negated, .negated, .negated, .negated, .negated⟩ = some lowBand ∧
    fashi2011_16Art3PlatesModel.expected ⟨0, 3, 0, none, none, .negated, .negated, .negated, .negated, .negated⟩ = some lowBand ∧
    fashi2011_16Art3PlatesModel.expected ⟨0, 0, 100, none, none, .negated, .negated, .negated, .negated, .negated⟩ = some lowBand ∧
    fashi2011_16Art3PlatesModel.expected ⟨4, 14, 499, none, none, .negated, .negated, .negated, .negated, .negated⟩ = some lowBand ∧
    fashi2011_16Art3PlatesModel.expected ⟨5, 0, 0, none, none, .negated, .negated, .negated, .negated, .negated⟩ = some highBand ∧
    fashi2011_16Art3PlatesModel.expected ⟨0, 15, 0, none, none, .negated, .negated, .negated, .negated, .negated⟩ = some highBand ∧
    fashi2011_16Art3PlatesModel.expected ⟨0, 0, 500, none, none, .negated, .negated, .negated, .negated, .negated⟩ = some highBand ∧
    fashi2011_16Art3PlatesModel.expected
      ⟨0, 0, 0, some ⟨⟨2023, 8, 31⟩, ⟨2024, 2, 28⟩⟩, none, .negated, .negated, .negated, .negated, .negated⟩ = none ∧
    fashi2011_16Art3PlatesModel.expected
      ⟨0, 0, 0, some ⟨⟨2023, 8, 31⟩, ⟨2024, 2, 29⟩⟩, none, .negated, .negated, .negated, .negated, .negated⟩ = some highBand ∧
    fashi2011_16Art3PlatesModel.expected
      ⟨0, 0, 0, none, some ⟨⟨2024, 2, 29⟩, ⟨2025, 2, 27⟩⟩, .negated, .negated, .negated, .negated, .negated⟩ = some lowBand ∧
    fashi2011_16Art3PlatesModel.expected
      ⟨0, 0, 0, none, some ⟨⟨2024, 2, 29⟩, ⟨2025, 2, 28⟩⟩, .negated, .negated, .negated, .negated, .negated⟩ = some highBand ∧
    evaluatePlateCalendarSpan ⟨⟨2024, 5, 10⟩, ⟨2024, 5, 9⟩⟩ = ⟨.undetermined, .undetermined⟩ ∧
    evaluatePlateCalendarSpan ⟨⟨2023, 2, 29⟩, ⟨2024, 2, 29⟩⟩ = ⟨.undetermined, .undetermined⟩ := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  simp only [fashi2011_16Art3PlatesModel]
  by_cases h : 5 ≤ corps ∨ 15 ≤ other ∨ 500 ≤ emb ∨ c6 = .established ∨ o1 = .established ∨ es = .established
  · have hb : (decide (5 ≤ corps) || decide (15 ≤ other) || decide (500 ≤ emb) ||
        c6 == .established || o1 == .established || es == .established) = true := by
      rcases h with h1 | h1 | h1 | h1 | h1 | h1 <;> simp [h1]
    simp [hb, h]
  · have hb : (decide (5 ≤ corps) || decide (15 ≤ other) || decide (500 ≤ emb) ||
        c6 == .established || o1 == .established || es == .established) = false := by
      cases c6 <;> cases o1 <;> cases es <;> simp_all
    by_cases hs : (decide (1 ≤ corps) || decide (3 ≤ other) || decide (100 ≤ emb) ||
        o6 == .established || s == .established) = true
    · simp [hb, hs, h]
    · simp [hb, hs, h]

/-- 第375条第4款 × 《法释〔2011〕16号》第4、6、7条：单位犯罪覆盖面（不含第1款）、仿制品同标及竞合择一重罪模型。 -/
@[legal_model] structure Art375GovernanceFacts where
  branch : Art375Branch
  /-- 涉案对象为伪造/变造/仿制品（第4条）。 -/
  isCounterfeitOrImitation : Bool
  /-- 是否同时构成逃税、诈骗或第372条冒充军人招摇撞骗等罪（第6条）。 -/
  concurrentWithTaxFraudOrImpersonation : Bool
  deriving DecidableEq, Repr

/-- 第375条治理结构输出。 -/
@[legal_model] structure Art375GovernanceAssessment where
  /-- 第375条第4款及第7条：本分支是否规定单位犯罪（仅第2、3款为真，第1款为假）。 -/
  unitCrimeStatutorilyAuthorized : Bool
  /-- 第4条：伪造/变造/仿制对象仍适用第1至3条定罪量刑标准。 -/
  usesSameArt1To3Thresholds : Bool
  /-- 第6条：竞合时适用择一重罪处断。 -/
  applyHeavierProvision : Bool
  deriving DecidableEq, Repr

@[legal_model] def art375UnitAndConcurrenceModel :
    LegalModel (Art375GovernanceFacts → Art375GovernanceAssessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 375, "4"⟩,
       "单位犯第二款、第三款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照各该款的规定处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2011_16"
              "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
            "2011-08-01", 4, "1"⟩,
            "买卖、盗窃、抢夺伪造、变造的武装部队公文、证件、印章的，买卖仿制的现行装备的武装部队制式服装情节严重的，盗窃、买卖、提供、使用伪造、变造的武装部队车辆号牌等专用标志情节严重的，应当追究刑事责任。定罪量刑标准适用本解释第一至第三条的规定。"⟩,
          .authoritativeInterpretation, "《法释〔2011〕16号》第4条伪造/变造/仿制对象同标追责。"⟩
       , ⟨⟨⟨.pending "fashi_2011_16"
              "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
            "2011-08-01", 6, "1"⟩,
            "实施刑法第三百七十五条规定的犯罪行为，同时又构成逃税、诈骗、冒充军人招摇撞骗等犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .authoritativeInterpretation, "《法释〔2011〕16号》第6条与逃税、诈骗、冒充军人招摇撞骗竞合择一重罪。"⟩
       , ⟨⟨⟨.pending "fashi_2011_16"
              "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
            "2011-08-01", 7, "1"⟩,
            "单位实施刑法第三百七十五条第二款、第三款规定的犯罪行为，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，分别依照本解释的有关规定处罚。"⟩,
          .authoritativeInterpretation, "《法释〔2011〕16号》第7条重申单位犯罪仅限第2款、第3款。"⟩ ]
     conclusion := "第375条第4款与解释第7条明确将单位犯罪限定于第2款制式服装与第3款车辆号牌等专用标志，遗漏/排除第1款公文证件印章；第4条使伪造/变造/仿制品沿用第1至3条相同数额数量标准；第6条确立与逃税、诈骗、冒充军人招摇撞骗竞合时的择一重罪规则。"
     scopeNote := "第1款公文证件印章由单位组织实施时，刑法未设单位罚金条款，须依自然人犯罪及总则共同犯罪另行处理。" },
   fun f =>
     let unitOk : Bool :=
       match f.branch with
       | .officialDocsCertsSeals375p1 => false
       | .uniforms375p2 | .vehiclePlatesAndEmblems375p3 => true
     { unitCrimeStatutorilyAuthorized := unitOk
       usesSameArt1To3Thresholds := true
       applyHeavierProvision := f.concurrentWithTaxFraudOrImpersonation }⟩

private theorem art375UnitAndConcurrenceModel_anchor :
    art375UnitAndConcurrenceModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 375, "4"⟩ ∧
    art375UnitAndConcurrenceModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2011_16"
           "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
         "2011-08-01", 4, "1"⟩
      , ⟨.pending "fashi_2011_16"
           "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
         "2011-08-01", 6, "1"⟩
      , ⟨.pending "fashi_2011_16"
           "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
         "2011-08-01", 7, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 14（无隐藏发现：第375条第4款单位犯罪缺口、第4条仿制同标与第6条竞合充要定理）：
1. 第375条单位犯罪法定授权成立当且仅当分支为第2款制式服装或第3款车辆号牌等专用标志，第1款公文证件印章恒为 `false`；
2. 伪造/变造/仿制对象恒沿用第1至3条同一标准；
3. 竞合择一重罪当且仅当同时构成逃税、诈骗或冒充军人招摇撞骗等罪。 -/
theorem art375_unit_crime_asymmetry_and_concurrence_iff (f : Art375GovernanceFacts) :
    ((art375UnitAndConcurrenceModel.expected f).unitCrimeStatutorilyAuthorized = true ↔
      f.branch = .uniforms375p2 ∨ f.branch = .vehiclePlatesAndEmblems375p3) ∧
    (art375UnitAndConcurrenceModel.expected
      { f with branch := .officialDocsCertsSeals375p1 }).unitCrimeStatutorilyAuthorized = false ∧
    (art375UnitAndConcurrenceModel.expected f).usesSameArt1To3Thresholds = true ∧
    ((art375UnitAndConcurrenceModel.expected f).applyHeavierProvision = true ↔
      f.concurrentWithTaxFraudOrImpersonation = true) := by
  cases f with
  | mk br cf cc =>
      cases br <;> cases cf <;> cases cc <;> decide

/-- 《法释〔2011〕16号》第5条列举的帮助行为类型。 -/
@[legal_model, legal_non_action] inductive Art375HelpConduct where
  | produceOrProvideSpecialMaterials
  | provideFunds
  | provideAccounts
  | provideTechnology
  | providePremises
  deriving DecidableEq, Repr

@[legal_model] def art375HelpConducts : LegalModel (List Art375HelpConduct) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 5, "1"⟩,
       "明知他人实施刑法第三百七十五条规定的犯罪行为，而为其生产、提供专用材料或者提供资金、账号、技术、生产经营场所等帮助的，以共犯论处。"⟩
     methods := [.literal]
     conclusion := "第5条列明专用材料、资金、账号、技术、生产经营场所五项典型帮助行为，并以“明知”为共犯成立前提。"
     scopeNote := "“等帮助”须由外部事实独立确认。" },
   [ .produceOrProvideSpecialMaterials
   , .provideFunds
   , .provideAccounts
   , .provideTechnology
   , .providePremises ]⟩

@[legal_model] def art375HelpConductsMapping :
    LegalModel.EnumerationMapping art375HelpConducts where
  entries :=
    [ ("生产、提供专用材料", [.produceOrProvideSpecialMaterials])
    , ("资金", [.provideFunds])
    , ("账号", [.provideAccounts])
    , ("技术", [.provideTechnology])
    , ("生产经营场所", [.providePremises]) ]

private theorem art375HelpConducts_anchor :
    art375HelpConducts.provision =
      ⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 5, "1"⟩ ∧
    art375HelpConducts.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 《法释〔2011〕16号》第5条帮助共犯“明知”三层核验输入。 -/
@[legal_model] structure Fashi2011_16Art5AccompliceFacts where
  knowing : KnowingPresumptionFacts
  helpConduct : Option Art375HelpConduct
  otherEquivalentHelpConfirmed : FactStatus
  principalArt375CrimeConfirmed : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2011〕16号》第5条帮助共犯核验输出（明示三层明知报告与共犯成立状态）。 -/
@[legal_model] structure Fashi2011_16Art5AccompliceReport where
  knowingReport : KnowingPresumptionReport
  accompliceLiability : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2011〕16号》第5条：帮助行为以共犯论处（强制执行明知三层分离）。 -/
@[legal_model] def fashi2011_16Art5AccompliceModel :
    LegalModel (Fashi2011_16Art5AccompliceFacts → Fashi2011_16Art5AccompliceReport) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 5, "1"⟩,
       "明知他人实施刑法第三百七十五条规定的犯罪行为，而为其生产、提供专用材料或者提供资金、账号、技术、生产经营场所等帮助的，以共犯论处。"⟩
     methods := [.literal]
     conclusion := "帮助行为以共犯论处须同时确证：独立整体心证 `finalHolisticKnowing = .established`、法定帮助行为（或经确认的同类帮助）及他人实施第375条犯罪；仅存在客观异常推定信号但整体明知未定时绝不入罪，反证成立亦仅阻断推定路径而不否决直接证据形成的整体明知。"
     scopeNote := "显式分离推定路径、反证阻断与最终整体心证，杜绝将 `(推定基础 && !反证)` 直接等同于定罪明知。"
     externalFacts := ["行为人主观明知综合心证、帮助行为实施及正犯犯罪事实。"] },
   fun f =>
     let kr := evaluateKnowingLayers f.knowing
     let helpOk : FactStatus :=
       match f.helpConduct with
       | some _ => .established
       | none => f.otherEquivalentHelpConfirmed
     { knowingReport := kr
       accompliceLiability :=
         FactStatus.all [kr.finalHolisticKnowing, helpOk, f.principalArt375CrimeConfirmed] }⟩

private theorem fashi2011_16Art5AccompliceModel_anchor :
    fashi2011_16Art5AccompliceModel.provision =
      ⟨.pending "fashi_2011_16"
         "最高人民法院、最高人民检察院关于办理妨害武装部队制式服装、车辆号牌管理秩序等刑事案件具体应用法律若干问题的解释",
       "2011-08-01", 5, "1"⟩ ∧
    fashi2011_16Art5AccompliceModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-! ## 4. 刑法分则第七章：其余战时与专门条款（第368、370、372、377、381条） -/

/-- 第370条提供不合格武器装备、军事设施罪情节等级。 -/
@[legal_model, legal_non_action] inductive Art370Severity where
  | basic
  | serious
  | especiallySerious
  deriving DecidableEq, Repr

@[legal_model] def art370Severities : LegalModel (List Art370Severity) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 370, "1"⟩,
       "明知是不合格的武器装备、军事设施而提供给武装部队的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.literal]
     conclusion := "第370条第1款分为基本档（五年以下有期徒刑或者拘役）、情节严重与情节特别严重三档。"
     scopeNote := "对应本款三档量刑阶梯。" },
   [ .basic, .serious, .especiallySerious ]⟩

@[legal_model] def art370SeveritiesMapping :
    LegalModel.EnumerationMapping art370Severities where
  entries :=
    [ ("五年以下有期徒刑或者拘役", [.basic])
    , ("情节严重", [.serious])
    , ("情节特别严重", [.especiallySerious]) ]

private theorem art370Severities_anchor :
    art370Severities.provision = ⟨.registered "cn_08_001", "2024-03-01", 370, "1"⟩ ∧
    art370Severities.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第370条第1款故意提供不合格武器装备、军事设施罪核验输入（采用三层“明知”结构）。 -/
@[legal_model] structure Art370p1IntentionalFacts where
  knowingUnqualified : KnowingPresumptionFacts
  suppliedToArmedForces : FactStatus
  severity : Art370Severity
  deriving DecidableEq, Repr

/-- 第370条第1款核验输出。 -/
@[legal_model] structure Art370p1Assessment where
  knowingReport : KnowingPresumptionReport
  offenceStatus : FactStatus
  bandIfEstablished : Option CustodialBand
  deriving DecidableEq, Repr

/-- 第370条第1款：明知是不合格的武器装备、军事设施而提供给武装部队（三层明知核验）。 -/
@[legal_model] def art370p1IntentionalModel :
    LegalModel (Art370p1IntentionalFacts → Art370p1Assessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 370, "1"⟩,
       "明知是不合格的武器装备、军事设施而提供给武装部队的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.literal]
     conclusion := "明知不合格并提供给武装部队的，按基本（0至60个月含拘役）、情节严重（60至120个月）、情节特别严重（120至180个月/无期/死刑）三档处刑；明知采用三层分离核验，整体明知未定时不输出定罪刑档。"
     scopeNote := "武器装备、军事设施是否不合格须由军工质量检验鉴定确认。" },
   fun f =>
     let kr := evaluateKnowingLayers f.knowingUnqualified
     let status := kr.finalHolisticKnowing.and f.suppliedToArmedForces
     let band : Option CustodialBand :=
       if status == .established then
         match f.severity with
         | .basic => some ⟨0, 60, true, false, false, false, false, .none⟩
         | .serious => some ⟨60, 120, false, false, false, false, false, .none⟩
         | .especiallySerious => some ⟨120, 180, false, false, false, true, true, .none⟩
       else
         none
     { knowingReport := kr
       offenceStatus := status
       bandIfEstablished := band }⟩

private theorem art370p1IntentionalModel_anchor :
    art370p1IntentionalModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 370, "1"⟩ ∧
    art370p1IntentionalModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 15（“明知”三层证据分层核心定理：同时覆盖《法释〔2011〕16号》第5条与刑法第370条第1款）：
1. 推定路径可用当且仅当异常推定基础成立且反证否定；反证成立时 `rebuttalBlockedPresumption = true` 但绝不强制覆盖 `finalHolisticKnowing`；
2. 第375条解释第5条帮助共犯与第370条第1款故意提供不合格武器装备罪均仅消费 `finalHolisticKnowing`；
3. 反例见证 A：存在异常信号且无反证、但 `holisticKnowingFinding = .undetermined` 时，两模型均返回 `.undetermined`（且不产出刑档），绝不以推定替代心证入罪；
4. 反例见证 B：反证阻断推定路径后，若仍有直接证据证立 `holisticKnowingFinding = .established`，两模型仍依法成罪。 -/
theorem knowing_three_layer_separation_art375_ji5_and_art370_iff
    (kf : KnowingPresumptionFacts)
    (hc : Art375HelpConduct) (prin : FactStatus)
    (sup : FactStatus) (sev : Art370Severity) :
    ((evaluateKnowingLayers kf).presumptionChannelAvailable = .established ↔
      kf.presumptionSignalsPresent = .established ∧ kf.rebuttalEvidenceEstablished = .negated) ∧
    ((evaluateKnowingLayers kf).rebuttalBlockedPresumption = true ↔
      kf.rebuttalEvidenceEstablished = .established) ∧
    (evaluateKnowingLayers kf).finalHolisticKnowing = kf.holisticKnowingFinding ∧
    ((fashi2011_16Art5AccompliceModel.expected ⟨kf, some hc, .negated, prin⟩).accompliceLiability = .established ↔
      kf.holisticKnowingFinding = .established ∧ prin = .established) ∧
    ((art370p1IntentionalModel.expected ⟨kf, sup, sev⟩).offenceStatus = .established ↔
      kf.holisticKnowingFinding = .established ∧ sup = .established) ∧
    (fashi2011_16Art5AccompliceModel.expected
      ⟨⟨.established, .negated, .undetermined⟩, some .provideFunds, .negated, .established⟩).accompliceLiability =
      .undetermined ∧
    (art370p1IntentionalModel.expected
      ⟨⟨.established, .negated, .undetermined⟩, .established, .basic⟩).offenceStatus = .undetermined ∧
    (art370p1IntentionalModel.expected
      ⟨⟨.established, .negated, .undetermined⟩, .established, .basic⟩).bandIfEstablished = none ∧
    (fashi2011_16Art5AccompliceModel.expected
      ⟨⟨.established, .established, .established⟩, some .provideFunds, .negated, .established⟩).accompliceLiability =
      .established ∧
    (art370p1IntentionalModel.expected
      ⟨⟨.established, .established, .established⟩, .established, .basic⟩).offenceStatus = .established ∧
    (evaluateKnowingLayers ⟨.established, .undetermined, .undetermined⟩).presumptionChannelAvailable =
      .undetermined ∧
    (evaluateKnowingLayers ⟨.undetermined, .negated, .undetermined⟩).presumptionChannelAvailable =
      .undetermined := by
  refine ⟨?_, ?_, rfl, ?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · cases kf with
    | mk sig reb hol => cases sig <;> cases reb <;> simp [evaluateKnowingLayers, FactStatus.and, FactStatus.not]
  · cases kf with
    | mk sig reb hol => cases reb <;> simp [evaluateKnowingLayers]
  · cases kf with
    | mk sig reb hol =>
        cases hol <;> cases prin <;>
          simp [fashi2011_16Art5AccompliceModel, evaluateKnowingLayers, FactStatus.all, FactStatus.and]
  · cases kf with
    | mk sig reb hol =>
        cases hol <;> cases sup <;>
          simp [art370p1IntentionalModel, evaluateKnowingLayers, FactStatus.and]

/-- 第368条阻碍军人执行职务罪（第1款）与阻碍军事行动罪（第2款）输入。 -/
@[legal_model] structure Art368Facts where
  /-- 第1款：以暴力、威胁方法阻碍军人依法执行职务。 -/
  violentOrThreateningObstructionOfServicemember : FactStatus
  /-- 第2款：故意阻碍武装部队军事行动并造成严重后果。 -/
  intentionalObstructionOfMilitaryActionSerious : FactStatus
  deriving DecidableEq, Repr

/-- 第368条输出：分别给出第1款与第2款法定刑档。 -/
@[legal_model] structure Art368Assessment where
  para1Band : Option CustodialBand
  para2Band : Option CustodialBand
  deriving DecidableEq, Repr

@[legal_model] def art368ObstructionModel : LegalModel (Art368Facts → Art368Assessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 368, "1"⟩,
       "以暴力、威胁方法阻碍军人依法执行职务的，处三年以下有期徒刑、拘役、管制或者罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 368, "2"⟩,
            "故意阻碍武装部队军事行动，造成严重后果的，处五年以下有期徒刑或者拘役。"⟩,
          .relatedProvision, "第368条第2款阻碍军事行动罪。"⟩ ]
     conclusion := "第368条第1款（暴力威胁阻碍军人执勤）为0至36个月（含拘役、管制或单处罚金）；第2款（故意阻碍军事行动造成严重后果）为0至60个月（仅限有期徒刑或拘役，不适用管制或罚金）。"
     scopeNote := "两款构成要件独立，若行为同时触犯由外部按罪数规则裁断。" },
   fun f =>
     { para1Band :=
         if f.violentOrThreateningObstructionOfServicemember == .established then
           some ⟨0, 36, true, true, false, false, false, (some .optionalOrSoloFine)⟩
         else
           none
       para2Band :=
         if f.intentionalObstructionOfMilitaryActionSerious == .established then
           some ⟨0, 60, true, false, false, false, false, .none⟩
         else
           none }⟩

private theorem art368ObstructionModel_anchor :
    art368ObstructionModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 368, "1"⟩ ∧
    art368ObstructionModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 368, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第372条冒充军人招摇撞骗罪模型。 -/
@[legal_model] def art372ImpersonationModel :
    LegalModel (FactStatus → FactStatus → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 372, "1"⟩,
       "冒充军人招摇撞骗的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处三年以上十年以下有期徒刑。"⟩
     methods := [.literal]
     conclusion := "冒充军人招摇撞骗基本档为0至36个月（含拘役、管制或单处剥夺政治权利），情节严重升为36至120个月。"
     scopeNote := "同时触犯第375条武装部队证件/服装/号牌犯罪时依《法释〔2011〕16号》第6条择一重罪处断。" },
   fun impersonationEstablished serious =>
     if impersonationEstablished != .established then
       none
     else if serious == .established then
       some ⟨36, 120, false, false, false, false, false, .none⟩
     else
       some ⟨0, 36, true, true, true, false, false, .none⟩⟩

private theorem art372ImpersonationModel_anchor :
    art372ImpersonationModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 372, "1"⟩ ∧
    art372ImpersonationModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 16（第368条两款结构对照与第372条冒充军人招摇撞骗两档充要定理）：
1. 第368条第1款与第2款分别对应 `[0, 36]`（含拘役/管制/单处罚金）与 `[0, 60]`（仅限有期徒刑/拘役），第2款上限高出24个月且不设管制与罚金；
2. 第372条成罪后按情节严重与否精确落入 `[0, 36]`（含单剥）与 `[36, 120]` 个月。 -/
theorem art368_and_art372_tiers_iff
    (f368 : Art368Facts) (imp ser : FactStatus) :
    ((art368ObstructionModel.expected f368).para1Band =
        some ⟨0, 36, true, true, false, false, false, (some .optionalOrSoloFine)⟩ ↔
      f368.violentOrThreateningObstructionOfServicemember = .established) ∧
    ((art368ObstructionModel.expected f368).para2Band =
        some ⟨0, 60, true, false, false, false, false, .none⟩ ↔
      f368.intentionalObstructionOfMilitaryActionSerious = .established) ∧
    (art372ImpersonationModel.expected imp ser =
        some ⟨36, 120, false, false, false, false, false, .none⟩ ↔
      imp = .established ∧ ser = .established) ∧
    (art372ImpersonationModel.expected imp ser =
        some ⟨0, 36, true, true, true, false, false, .none⟩ ↔
      imp = .established ∧ ser ≠ .established) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases f368 with | mk p1 p2 => cases p1 <;> simp [art368ObstructionModel]
  · cases f368 with | mk p1 p2 => cases p2 <;> simp [art368ObstructionModel]
  · cases imp <;> cases ser <;> decide
  · cases imp <;> cases ser <;> decide

/-- 第370条第2款（过失）与第3款（单位犯罪仅限第1款）对照输入。 -/
@[legal_model] structure Art370p2NegligentFacts where
  negligentSupplyEstablished : FactStatus
  seriousConsequences : FactStatus
  especiallySeriousConsequences : FactStatus
  deriving DecidableEq, Repr

/-- 第370条第2款、第3款：过失档、单位犯罪限制与无战时加重条文对比模型。 -/
@[legal_model] structure Art370StructuralReport where
  negligentBand : Option CustodialBand
  unitCrimeCoversIntentionalPara1 : Bool
  unitCrimeCoversNegligentPara2 : Bool
  hasStatutoryWartimeAggravation : Bool
  deriving DecidableEq, Repr

@[legal_model] def art370p2AndUnitStructureModel :
    LegalModel (Art370p2NegligentFacts → Art370StructuralReport) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 370, "2"⟩,
       "过失犯前款罪，造成严重后果的，处三年以下有期徒刑或者拘役；造成特别严重后果的，处三年以上七年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 370, "3"⟩,
            "单位犯第一款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照第一款的规定处罚。"⟩,
          .relatedProvision, "第370条第3款单位犯罪仅指向第1款故意罪，未涵摄第2款过失罪。"⟩ ]
     conclusion := "第370条第2款过失提供不合格武器装备、军事设施须造成严重后果（0至36个月含拘役）或特别严重后果（36至84个月）；第3款单位犯罪仅适用于第1款故意犯罪而排除第2款过失犯罪；全条未设类似第369条第3款的战时从重处罚款项。"
     scopeNote := "第370条与第369条在战时从重条款上存在明文结构差异，本模型如实呈现不作补写。" },
   fun f =>
     let nb : Option CustodialBand :=
       if f.negligentSupplyEstablished != .established then
         none
       else if f.especiallySeriousConsequences == .established then
         some ⟨36, 84, false, false, false, false, false, .none⟩
       else if f.seriousConsequences == .established then
         some ⟨0, 36, true, false, false, false, false, .none⟩
       else
         none
     { negligentBand := nb
       unitCrimeCoversIntentionalPara1 := true
       unitCrimeCoversNegligentPara2 := false
       hasStatutoryWartimeAggravation := false }⟩

private theorem art370p2AndUnitStructureModel_anchor :
    art370p2AndUnitStructureModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 370, "2"⟩ ∧
    art370p2AndUnitStructureModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 370, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 17（第370条故意/过失量刑全面支配、单位犯罪仅限第1款及无战时从重条款的无隐藏定理）：
1. 第370条第2款过失成罪须造成严重后果（`[0, 36]` 个月）或特别严重后果（`[36, 84]` 个月），其基本档上限（`36 < 60`）与最高档上限（`84 < 180` 且无无期/死刑）全面低于第1款故意罪；
2. 第370条第3款单位犯罪恒仅覆盖第1款（`true`）而不覆盖第2款（`false`）；
3. 第370条明文不含战时从重处罚条款（`hasStatutoryWartimeAggravation = false`），与第369条第3款形成显式对比。 -/
theorem art370_intentional_negligent_and_unit_asymmetry_iff
    (f : Art370p2NegligentFacts) :
    ((art370p2AndUnitStructureModel.expected f).negligentBand =
        some ⟨36, 84, false, false, false, false, false, .none⟩ ↔
      f.negligentSupplyEstablished = .established ∧ f.especiallySeriousConsequences = .established) ∧
    ((art370p2AndUnitStructureModel.expected f).negligentBand =
        some ⟨0, 36, true, false, false, false, false, .none⟩ ↔
      f.negligentSupplyEstablished = .established ∧
      f.especiallySeriousConsequences ≠ .established ∧
      f.seriousConsequences = .established) ∧
    (art370p2AndUnitStructureModel.expected f).unitCrimeCoversIntentionalPara1 = true ∧
    (art370p2AndUnitStructureModel.expected f).unitCrimeCoversNegligentPara2 = false ∧
    (art370p2AndUnitStructureModel.expected f).hasStatutoryWartimeAggravation = false ∧
    (art370p1IntentionalModel.expected
      ⟨⟨.established, .negated, .established⟩, .established, .basic⟩).bandIfEstablished =
      some ⟨0, 60, true, false, false, false, false, .none⟩ ∧
    (art370p1IntentionalModel.expected
      ⟨⟨.established, .negated, .established⟩, .established, .especiallySerious⟩).bandIfEstablished =
      some ⟨120, 180, false, false, false, true, true, .none⟩ := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl⟩
  · cases f with | mk n s es => cases n <;> cases s <;> cases es <;> decide
  · cases f with | mk n s es => cases n <;> cases s <;> cases es <;> decide

/-- 第377条战时故意提供虚假敌情罪输入。 -/
@[legal_model] structure Art377FalseEnemyIntelFacts where
  isWartime : FactStatus
  intentionallyProvidedFalseIntel : FactStatus
  seriousConsequences : FactStatus
  especiallySeriousConsequences : FactStatus
  deriving DecidableEq, Repr

/-- 第377条模型。 -/
@[legal_model] def art377FalseEnemyIntelModel :
    LegalModel (Art377FalseEnemyIntelFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 377, "1"⟩,
       "战时故意向武装部队提供虚假敌情，造成严重后果的，处三年以上十年以下有期徒刑；造成特别严重后果的，处十年以上有期徒刑或者无期徒刑。"⟩
     methods := [.literal]
     conclusion := "第377条为严格战时专用罪名：平时绝不成罪；战时故意提供虚假敌情造成严重后果处36至120个月，造成特别严重后果处120至180个月或无期徒刑（不含死刑）。"
     scopeNote := "第451条战时定义明文限定于第十章，本条（第七章）战时认定由外部按军事与国家安全事实核定。" },
   fun f =>
     if f.isWartime != .established || f.intentionallyProvidedFalseIntel != .established then
       none
     else if f.especiallySeriousConsequences == .established then
       some ⟨120, 180, false, false, false, true, false, .none⟩
     else if f.seriousConsequences == .established then
       some ⟨36, 120, false, false, false, false, false, .none⟩
     else
       none⟩

private theorem art377FalseEnemyIntelModel_anchor :
    art377FalseEnemyIntelModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 377, "1"⟩ ∧
    art377FalseEnemyIntelModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第381条战时拒绝军事征收、征用罪输入。 -/
@[legal_model] structure Art381RefuseRequisitionFacts where
  isWartime : FactStatus
  refusedMilitaryRequisition : FactStatus
  seriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第381条模型。 -/
@[legal_model] def art381RefuseRequisitionModel :
    LegalModel (Art381RefuseRequisitionFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 381, "1"⟩,
       "战时拒绝军事征收、征用，情节严重的，处三年以下有期徒刑或者拘役。"⟩
     methods := [.literal]
     conclusion := "第381条为严格战时专用单档罪名：平时绝不成罪；战时拒绝军事征收、征用且情节严重的，处0至36个月（有期徒刑或者拘役）。"
     scopeNote := "须以合法军事征收、征用决定为外部前提。" },
   fun f =>
     if f.isWartime == .established &&
        f.refusedMilitaryRequisition == .established &&
        f.seriousCircumstances == .established then
       some ⟨0, 36, true, false, false, false, false, .none⟩
     else
       none⟩

private theorem art381RefuseRequisitionModel_anchor :
    art381RefuseRequisitionModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 381, "1"⟩ ∧
    art381RefuseRequisitionModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 18（第377条与第381条严格战时专用门槛充要定理）：
1. 第377条与第381条在 `isWartime ≠ .established`（平时 `.negated` 或未定 `.undetermined`）时无论后果多严重均恒输出 `none`；
2. 战时条件下，第377条按严重/特别严重后果精确落入 `[36, 120]` 与 `[120, 180]+无期`（不含死刑），第381条在情节严重时落入 `[0, 36]`（有期徒刑或拘役）。 -/
theorem art377_and_art381_wartime_only_gates_iff
    (f377 : Art377FalseEnemyIntelFacts) (f381 : Art381RefuseRequisitionFacts) :
    (f377.isWartime ≠ .established → art377FalseEnemyIntelModel.expected f377 = none) ∧
    (art377FalseEnemyIntelModel.expected f377 =
        some ⟨120, 180, false, false, false, true, false, .none⟩ ↔
      f377.isWartime = .established ∧
      f377.intentionallyProvidedFalseIntel = .established ∧
      f377.especiallySeriousConsequences = .established) ∧
    (art377FalseEnemyIntelModel.expected f377 =
        some ⟨36, 120, false, false, false, false, false, .none⟩ ↔
      f377.isWartime = .established ∧
      f377.intentionallyProvidedFalseIntel = .established ∧
      f377.especiallySeriousConsequences ≠ .established ∧
      f377.seriousConsequences = .established) ∧
    (f381.isWartime ≠ .established → art381RefuseRequisitionModel.expected f381 = none) ∧
    (art381RefuseRequisitionModel.expected f381 =
        some ⟨0, 36, true, false, false, false, false, .none⟩ ↔
      f381.isWartime = .established ∧
      f381.refusedMilitaryRequisition = .established ∧
      f381.seriousCircumstances = .established) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro h
    cases f377 with
    | mk w act s es =>
        cases w
        · contradiction
        · rfl
        · rfl
  · cases f377 with | mk w act s es => cases w <;> cases act <;> cases s <;> cases es <;> decide
  · cases f377 with | mk w act s es => cases w <;> cases act <;> cases s <;> cases es <;> decide
  · intro h
    cases f381 with
    | mk w ref ser =>
        cases w
        · contradiction
        · rfl
        · rfl
  · cases f381 with | mk w ref ser => cases w <;> cases ref <;> cases ser <;> decide

/-! ## 5. 刑法分则第十章：军人违反职责罪、无隐藏战时分类与第449条战时缓刑对照（第420至425、431、432、435、449、450、451条 × 第72、76条） -/

/-- 第450条第十章军人违反职责罪主体类别（逐字对应现行2024-03-01版，含刑法修正案十一增补的“文职人员”；非第450条适格主体以 `Option` 的 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive ChapterXSubjectCategory where
  | plaActiveOfficer
  | plaCivilianCadre
  | plaEnlisted
  | plaMilitaryCadet
  | papActiveOfficer
  | papCivilianCadre
  | papEnlisted
  | papMilitaryCadet
  | civilianPersonnelWenzhi
  | reserveOnMilitaryTask
  | otherOnMilitaryTask
  deriving DecidableEq, Repr

@[legal_model] def chapterXEligibleSubjects : LegalModel (List ChapterXSubjectCategory) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 450, "1"⟩,
       "本章适用于中国人民解放军的现役军官、文职干部、士兵及具有军籍的学员和中国人民武装警察部队的现役警官、文职干部、士兵及具有军籍的学员以及文职人员、执行军事任务的预备役人员和其他人员。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 420, "1"⟩,
            "军人违反职责，危害国家军事利益，依照法律应当受刑罚处罚的行为，是军人违反职责罪。"⟩,
          .relatedProvision, "第420条军人违反职责罪定义。"⟩ ]
     conclusion := "第450条将第十章适格主体界定为解放军四类现役人员、武警部队四类现役人员、文职人员以及执行军事任务的预备役人员和其他人员共十一类；未执行军事任务的预备役人员与普通公民不属独立正犯。"
     scopeNote := "刑法修正案（十一）已将“文职人员”明文纳入第450条。" },
   [ .plaActiveOfficer
   , .plaCivilianCadre
   , .plaEnlisted
   , .plaMilitaryCadet
   , .papActiveOfficer
   , .papCivilianCadre
   , .papEnlisted
   , .papMilitaryCadet
   , .civilianPersonnelWenzhi
   , .reserveOnMilitaryTask
   , .otherOnMilitaryTask ]⟩

@[legal_model] def chapterXEligibleSubjectsMapping :
    LegalModel.EnumerationMapping chapterXEligibleSubjects where
  entries :=
    [ ("现役军官", [.plaActiveOfficer])
    , ("文职干部", [.plaCivilianCadre, .papCivilianCadre])
    , ("士兵", [.plaEnlisted, .papEnlisted])
    , ("具有军籍的学员", [.plaMilitaryCadet, .papMilitaryCadet])
    , ("现役警官", [.papActiveOfficer])
    , ("文职人员", [.civilianPersonnelWenzhi])
    , ("执行军事任务的预备役人员", [.reserveOnMilitaryTask])
    , ("其他人员", [.otherOnMilitaryTask]) ]

private theorem chapterXEligibleSubjects_anchor :
    chapterXEligibleSubjects.provision = ⟨.registered "cn_08_001", "2024-03-01", 450, "1"⟩ ∧
    chapterXEligibleSubjects.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 420, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第451条“本章所称战时”五类法定情形（第1款直接战时三类 + 第2款以战时论两类）。 -/
@[legal_model, legal_non_action] inductive Art451WartimeTrigger where
  | stateDeclaredWar
  | unitReceivedCombatMission
  | enemySurpriseAttack
  | unitExecutingMartialLaw
  | handlingSuddenViolentIncident
  deriving DecidableEq, Repr

@[legal_model] def art451WartimeTriggers : LegalModel (List Art451WartimeTrigger) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 451, "1"⟩,
       "本章所称战时，是指国家宣布进入战争状态、部队受领作战任务或者遭敌突然袭击时。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 451, "2"⟩,
            "部队执行戒严任务或者处置突发性暴力事件时，以战时论。"⟩,
          .relatedProvision, "第451条第2款执行戒严任务或处置突发性暴力事件以战时论。"⟩ ]
     conclusion := "第451条区分第1款直接战时（宣布战争状态、受领作战任务、遭敌突然袭击）与第2款拟制“以战时论”（执行戒严任务、处置突发性暴力事件），并严格限定于“本章所称战时”（第十章术语相对性）。"
     scopeNote := "依法律术语相对性，本定义直接适用于第十章，不自动外推替换第一章第112条或第七章第369/377/381条之战时认定。" },
   [ .stateDeclaredWar
   , .unitReceivedCombatMission
   , .enemySurpriseAttack
   , .unitExecutingMartialLaw
   , .handlingSuddenViolentIncident ]⟩

@[legal_model] def art451WartimeTriggersMapping :
    LegalModel.EnumerationMapping art451WartimeTriggers where
  entries :=
    [ ("国家宣布进入战争状态", [.stateDeclaredWar])
    , ("部队受领作战任务", [.unitReceivedCombatMission])
    , ("遭敌突然袭击时", [.enemySurpriseAttack])
    , ("部队执行戒严任务", [.unitExecutingMartialLaw])
    , ("处置突发性暴力事件时", [.handlingSuddenViolentIncident]) ]

private theorem art451WartimeTriggers_anchor :
    art451WartimeTriggers.provision = ⟨.registered "cn_08_001", "2024-03-01", 451, "1"⟩ ∧
    art451WartimeTriggers.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 451, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第451条战时分类输出（恪守第十章术语相对性）。 -/
@[legal_model] structure Art451WartimeAssessment where
  isChapterXWartime : Bool
  isDeemedWartimePara2 : Bool
  scopedToChapterXOnly : Bool
  deriving DecidableEq, Repr

/-- 第450条主体适格性模型（`none` 表示未执行军事任务的预备役或普通公民）。 -/
@[legal_model] def art450SubjectScopeModel :
    LegalModel (Option ChapterXSubjectCategory → FactStatus → Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 450, "1"⟩,
       "本章适用于中国人民解放军的现役军官、文职干部、士兵及具有军籍的学员和中国人民武装警察部队的现役警官、文职干部、士兵及具有军籍的学员以及文职人员、执行军事任务的预备役人员和其他人员。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 420, "1"⟩,
            "军人违反职责，危害国家军事利益，依照法律应当受刑罚处罚的行为，是军人违反职责罪。"⟩,
          .relatedProvision, "第420条危害国家军事利益的军人违反职责罪总定义。"⟩ ]
     conclusion := "十一类法定军职人员（含文职人员及执行军事任务的预备役/其他人员）在违反职责并危害国家军事利益时具备第十章主体资格；非第450条人员（none）恒不具备独立正犯资格。"
     scopeNote := "预备役人员与其他人员须在“执行军事任务”期间方落入第450条。" },
   fun cat dutyBreachAndHarm =>
     match cat with
     | none => false
     | some _ => dutyBreachAndHarm == .established⟩

private theorem art450SubjectScopeModel_anchor :
    art450SubjectScopeModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 450, "1"⟩ ∧
    art450SubjectScopeModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 420, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第451条战时界定模型。 -/
@[legal_model] def art451WartimeModel :
    LegalModel (Option Art451WartimeTrigger → Art451WartimeAssessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 451, "1"⟩,
       "本章所称战时，是指国家宣布进入战争状态、部队受领作战任务或者遭敌突然袭击时。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 451, "2"⟩,
            "部队执行戒严任务或者处置突发性暴力事件时，以战时论。"⟩,
          .relatedProvision, "第451条第2款以战时论。"⟩ ]
     conclusion := "具备第1款三类或第2款两类情形之一即满足第十章“战时”，其中第2款显式标记为“以战时论”，且全条恒标注仅直接规范第十章（`scopedToChapterXOnly = true`）。"
     scopeNote := "遵守法律术语相对性，不将第451条“本章所称战时”隐式扩张至第一章与第七章。" },
   fun trig =>
     match trig with
     | none => ⟨false, false, true⟩
     | some .stateDeclaredWar
     | some .unitReceivedCombatMission
     | some .enemySurpriseAttack => ⟨true, false, true⟩
     | some .unitExecutingMartialLaw
     | some .handlingSuddenViolentIncident => ⟨true, true, true⟩⟩

private theorem art451WartimeModel_anchor :
    art451WartimeModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 451, "1"⟩ ∧
    art451WartimeModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 451, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 19（第450条十一类主体适格性与第451条直接战时/以战时论及术语相对性充要定理）：
1. 第450条主体适格当且仅当身份属于第450条十一类之一（`cat.isSome = true`）且违反职责危害军事利益成立（含修正案十一“文职人员”）；
2. 第451条下，五类情形均使 `isChapterXWartime = true`，且 `isDeemedWartimePara2 = true` 当且仅当为执行戒严任务或处置突发性暴力事件；
3. 对任意情形，`scopedToChapterXOnly = true` 恒成立，恪守“本章所称战时”术语相对性。 -/
theorem art450_subject_scope_and_art451_wartime_iff
    (cat : Option ChapterXSubjectCategory) (harm : FactStatus) (trig : Option Art451WartimeTrigger) :
    (art450SubjectScopeModel.expected cat harm = true ↔
      cat.isSome = true ∧ harm = .established) ∧
    art450SubjectScopeModel.expected (some .civilianPersonnelWenzhi) .established = true ∧
    art450SubjectScopeModel.expected none .established = false ∧
    ((art451WartimeModel.expected trig).isChapterXWartime = true ↔ trig.isSome = true) ∧
    ((art451WartimeModel.expected trig).isDeemedWartimePara2 = true ↔
      trig = some .unitExecutingMartialLaw ∨ trig = some .handlingSuddenViolentIncident) ∧
    (art451WartimeModel.expected trig).scopedToChapterXOnly = true := by
  refine ⟨?_, rfl, rfl, ?_, ?_, ?_⟩
  · cases cat with
    | none => cases harm <;> decide
    | some c => cases c <;> cases harm <;> decide
  · cases trig with
    | none => decide
    | some t => cases t <;> decide
  · cases trig with
    | none => decide
    | some t => cases t <;> decide
  · cases trig with
    | none => rfl
    | some t => cases t <;> rfl

/-- 第十章四项战时专用罪名（第421、422、423、424条）的统一核验输入。 -/
@[legal_model] structure ChapterXWartimeOnlyFacts where
  /-- 第450条主体适格。 -/
  eligibleServicemember : Bool
  /-- 第451条战时或作战/战场前提是否成立。 -/
  inWartimeOrCombat : Bool
  /-- 构成要件基础行为（违抗命令/隐瞒谎报军情或拒传假传军令/战场上自动放下武器投降/临阵脱逃）及对作战造成危害（适用于421/422）是否成立。 -/
  baseConductAndHarm : FactStatus
  /-- 中档加重情节（第423条第1款“情节严重”、第424条“情节严重”）。 -/
  seriousCircumstances : FactStatus
  /-- 最高档情节（第421/422/424条“致使战斗、战役遭受重大损失”；第423条第2款“投降后为敌人效劳”）。 -/
  majorBattleLossOrServedEnemy : FactStatus
  deriving DecidableEq, Repr

/-- 第421条战时违抗命令罪模型。 -/
@[legal_model] def art421DisobeyOrderModel :
    LegalModel (ChapterXWartimeOnlyFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩,
       "战时违抗命令，对作战造成危害的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.literal]
     conclusion := "战时专用：平时绝不成罪；战时违抗命令对作战造成危害处36至120个月，致使战斗、战役遭受重大损失处120至180个月、无期或死刑。"
     scopeNote := "明文使用“战时”限定词。" },
   fun f =>
     if !f.eligibleServicemember || !f.inWartimeOrCombat || f.baseConductAndHarm != .established then
       none
     else if f.majorBattleLossOrServedEnemy == .established then
       some ⟨120, 180, false, false, false, true, true, .none⟩
     else
       some ⟨36, 120, false, false, false, false, false, .none⟩⟩

private theorem art421DisobeyOrderModel_anchor :
    art421DisobeyOrderModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩ ∧
    art421DisobeyOrderModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第422条隐瞒、谎报军情、拒传、假传军令罪模型（条文以“对作战造成危害/战斗、战役”隐含战时前提，未出现字面“战时”二字）。 -/
@[legal_model] def art422FalseMilitaryReportModel :
    LegalModel (ChapterXWartimeOnlyFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 422, "1"⟩,
       "故意隐瞒、谎报军情或者拒传、假传军令，对作战造成危害的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.literal, .systematic]
     conclusion := "实质战时/作战专用（原文未写“战时”二字但以“对作战造成危害”和“战斗、战役”锚定第451条部队受领作战任务状态）：基本档36至120个月，致使战斗、战役遭受重大损失120至180个月、无期或死刑。"
     scopeNote := "无隐藏注明：条文无字面“战时”一词，但在结构上属作战限定罪名。" },
   fun f =>
     if !f.eligibleServicemember || !f.inWartimeOrCombat || f.baseConductAndHarm != .established then
       none
     else if f.majorBattleLossOrServedEnemy == .established then
       some ⟨120, 180, false, false, false, true, true, .none⟩
     else
       some ⟨36, 120, false, false, false, false, false, .none⟩⟩

private theorem art422FalseMilitaryReportModel_anchor :
    art422FalseMilitaryReportModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 422, "1"⟩ ∧
    art422FalseMilitaryReportModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 第423条投降罪（第1款战场上投降与第2款投降后为敌人效劳；以“在战场上”锚定战时）。 -/
@[legal_model] def art423SurrenderModel :
    LegalModel (ChapterXWartimeOnlyFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 423, "1"⟩,
       "在战场上贪生怕死，自动放下武器投降敌人的，处三年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑或者无期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 423, "2"⟩,
            "投降后为敌人效劳的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
          .relatedProvision, "第423条第2款投降后为敌人效劳开启死刑档。"⟩ ]
     conclusion := "战场专用（原文以“在战场上”而非字面“战时”界定）：第1款基本档36至120个月、情节严重120至180个月或无期（不含死刑）；第2款投降后为敌人效劳升至120至180个月、无期或死刑。"
     scopeNote := "第1款即使情节严重也不配置死刑，唯第2款投降后为敌人效劳方开启死刑。" },
   fun f =>
     if !f.eligibleServicemember || !f.inWartimeOrCombat || f.baseConductAndHarm != .established then
       none
     else if f.majorBattleLossOrServedEnemy == .established then
       some ⟨120, 180, false, false, false, true, true, .none⟩
     else if f.seriousCircumstances == .established then
       some ⟨120, 180, false, false, false, true, false, .none⟩
     else
       some ⟨36, 120, false, false, false, false, false, .none⟩⟩

private theorem art423SurrenderModel_anchor :
    art423SurrenderModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 423, "1"⟩ ∧
    art423SurrenderModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 423, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第424条战时临阵脱逃罪模型（明文“战时”，三档：0至36 / 36至120 / 120至180+无期+死刑）。 -/
@[legal_model] def art424BattlefieldDesertionModel :
    LegalModel (ChapterXWartimeOnlyFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 424, "1"⟩,
       "战时临阵脱逃的，处三年以下有期徒刑；情节严重的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.literal]
     conclusion := "战时专用：基本档仅处0至36个月有期徒刑（原文未写拘役），情节严重36至120个月，致使战斗、战役遭受重大损失120至180个月、无期或死刑。"
     scopeNote := "明文使用“战时”限定词；注意基本档仅列“三年以下有期徒刑”，未含拘役。" },
   fun f =>
     if !f.eligibleServicemember || !f.inWartimeOrCombat || f.baseConductAndHarm != .established then
       none
     else if f.majorBattleLossOrServedEnemy == .established then
       some ⟨120, 180, false, false, false, true, true, .none⟩
     else if f.seriousCircumstances == .established then
       some ⟨36, 120, false, false, false, false, false, .none⟩
     else
       some ⟨0, 36, false, false, false, false, false, .none⟩⟩

private theorem art424BattlefieldDesertionModel_anchor :
    art424BattlefieldDesertionModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 424, "1"⟩ ∧
    art424BattlefieldDesertionModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 20（第十章战时专用四条：第421、422、423、424条平时排斥与死刑门槛充要定理）：
1. 当 `inWartimeOrCombat = false`（平时）或主体不适格时，第421、422、423、424条全部恒返回 `none`；
2. 战时成罪时，第421条与第422条法定刑档完全一致；第423条仅在第2款“投降后为敌人效劳”时开启死刑（第1款情节严重仅至无期徒刑）；
   第424条基本档为 `[0, 36]` 个月有期徒刑（`allowsDetention = false`），随情节严重与重大损失逐级跃升。 -/
theorem chapterX_wartime_only_articles_421_422_423_424_iff
    (f : ChapterXWartimeOnlyFacts) :
    (f.inWartimeOrCombat = false →
      art421DisobeyOrderModel.expected f = none ∧
      art422FalseMilitaryReportModel.expected f = none ∧
      art423SurrenderModel.expected f = none ∧
      art424BattlefieldDesertionModel.expected f = none) ∧
    art421DisobeyOrderModel.expected f = art422FalseMilitaryReportModel.expected f ∧
    (art423SurrenderModel.expected ⟨true, true, .established, .established, .negated⟩ =
      some ⟨120, 180, false, false, false, true, false, .none⟩ ∧
     art423SurrenderModel.expected ⟨true, true, .established, .negated, .established⟩ =
      some ⟨120, 180, false, false, false, true, true, .none⟩) ∧
    (art424BattlefieldDesertionModel.expected ⟨true, true, .established, .negated, .negated⟩ =
      some ⟨0, 36, false, false, false, false, false, .none⟩ ∧
     art424BattlefieldDesertionModel.expected ⟨true, true, .established, .established, .negated⟩ =
      some ⟨36, 120, false, false, false, false, false, .none⟩ ∧
     art424BattlefieldDesertionModel.expected ⟨true, true, .established, .negated, .established⟩ =
      some ⟨120, 180, false, false, false, true, true, .none⟩) := by
  refine ⟨?_, ?_, ⟨rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩
  · intro hw
    cases f with
    | mk el w b s m =>
        subst hw
        simp [art421DisobeyOrderModel, art422FalseMilitaryReportModel,
              art423SurrenderModel, art424BattlefieldDesertionModel]
  · cases f with
    | mk el w b s m =>
        cases el <;> cases w <;> cases b <;> cases m <;> rfl

/-- 第425、432、435条（平时成罪 + 战时单设加重法定刑档）统一核验输入。 -/
@[legal_model] structure ChapterXWartimeAggravatedFacts where
  eligibleServicemember : Bool
  isWartime : Bool
  /-- 基础入罪要件（第425条：指挥/值班值勤人员擅离或玩忽职守造成严重后果；第432条：故意或过失泄露军事秘密情节严重；第435条：违反兵役法规逃离部队情节严重）。 -/
  baseOffenceEstablished : FactStatus
  /-- 特别严重后果/情节特别严重（适用于第425条第1款与第432条第1—2款；第435条无此分档）。 -/
  especiallySerious : FactStatus
  /-- 故意或过失标记（仅用于证明第432条故意与过失法定刑完全对称）。 -/
  isIntentional : Bool
  deriving DecidableEq, Repr

/-- 第425条擅离、玩忽军事职守罪模型（平时两档 `[0,36]` / `[36,84]`，战时合为一档 `[60,180]`）。 -/
@[legal_model] def art425DerelictionMilitaryDutyModel :
    LegalModel (ChapterXWartimeAggravatedFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 425, "1"⟩,
       "指挥人员和值班、值勤人员擅离职守或者玩忽职守，造成严重后果的，处三年以下有期徒刑或者拘役；造成特别严重后果的，处三年以上七年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 425, "2"⟩,
            "战时犯前款罪的，处五年以上有期徒刑。"⟩,
          .relatedProvision, "第425条第2款战时直接跃升五年以上有期徒刑。"⟩ ]
     conclusion := "平时造成严重后果处0至36个月（含拘役），特别严重后果处36至84个月；战时犯前款罪不再区分两档，统一处60至180个月有期徒刑。"
     scopeNote := "主体须同时系指挥人员或值班、值勤人员。" },
   fun f =>
     if !f.eligibleServicemember || f.baseOffenceEstablished != .established then
       none
     else if f.isWartime then
       some ⟨60, 180, false, false, false, false, false, .none⟩
     else if f.especiallySerious == .established then
       some ⟨36, 84, false, false, false, false, false, .none⟩
     else
       some ⟨0, 36, true, false, false, false, false, .none⟩⟩

private theorem art425DerelictionMilitaryDutyModel_anchor :
    art425DerelictionMilitaryDutyModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 425, "1"⟩ ∧
    art425DerelictionMilitaryDutyModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 425, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第432条故意、过失泄露军事秘密罪模型（故意与过失同刑；平时 `[0,60]`/`[60,120]`，战时 `[60,120]`/`[120,180]+无期`）。 -/
@[legal_model] def art432LeakMilitarySecretsModel :
    LegalModel (ChapterXWartimeAggravatedFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 432, "1"⟩,
       "违反保守国家秘密法规，故意或者过失泄露军事秘密，情节严重的，处五年以下有期徒刑或者拘役；情节特别严重的，处五年以上十年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 432, "2"⟩,
            "战时犯前款罪的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑或者无期徒刑。"⟩,
          .relatedProvision, "第432条第2款战时两档整体上移。"⟩ ]
     conclusion := "故意与过失泄露军事秘密共享完全相同的法定刑阶梯：平时0至60个月（含拘役）/ 60至120个月，战时升为60至120个月 / 120至180个月或无期徒刑。"
     scopeNote := "不区分故意与过失法定刑档位（与第九章第398条结构同构但起刑上限高出24个月）。" },
   fun f =>
     if !f.eligibleServicemember || f.baseOffenceEstablished != .established then
       none
     else if f.isWartime then
       if f.especiallySerious == .established then
         some ⟨120, 180, false, false, false, true, false, .none⟩
       else
         some ⟨60, 120, false, false, false, false, false, .none⟩
     else
       if f.especiallySerious == .established then
         some ⟨60, 120, false, false, false, false, false, .none⟩
       else
         some ⟨0, 60, true, false, false, false, false, .none⟩⟩

private theorem art432LeakMilitarySecretsModel_anchor :
    art432LeakMilitarySecretsModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 432, "1"⟩ ∧
    art432LeakMilitarySecretsModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 432, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第435条逃离部队罪模型（平时 `[0,36]` 含拘役；战时 `[36,84]`）。 -/
@[legal_model] def art435DesertionFromUnitModel :
    LegalModel (ChapterXWartimeAggravatedFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 435, "1"⟩,
       "违反兵役法规，逃离部队，情节严重的，处三年以下有期徒刑或者拘役。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 435, "2"⟩,
            "战时犯前款罪的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第435条第2款战时逃离部队升格为三年以上七年以下有期徒刑。"⟩ ]
     conclusion := "平时违反兵役法规逃离部队情节严重的处0至36个月（含拘役）；战时犯前款罪升格为36至84个月有期徒刑。"
     scopeNote := "第2款“犯前款罪的”仍以第1款“情节严重”为入罪前提。" },
   fun f =>
     if !f.eligibleServicemember || f.baseOffenceEstablished != .established then
       none
     else if f.isWartime then
       some ⟨36, 84, false, false, false, false, false, .none⟩
     else
       some ⟨0, 36, true, false, false, false, false, .none⟩⟩

private theorem art435DesertionFromUnitModel_anchor :
    art435DesertionFromUnitModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 435, "1"⟩ ∧
    art435DesertionFromUnitModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 435, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 21（第十章平时+战时加重三条：第425、432、435条战时严格升格与第432条故意过失同刑定理）：
1. 对任意适格军人及已成立的基础行为，第425、432、435条在战时的法定刑下限与上限均严格高于对应平时档位
   （第425条：`0/36 → 60` 且 `36/84 → 180`；第432条：`0/60 → 60/120` 且 `60/120 → 120/180+无期`；第435条：`0/36 → 36/84`）；
2. 第432条对故意与过失标记 `isIntentional` 恒完全不变（故意/过失同档）。 -/
theorem chapterX_wartime_aggravated_articles_425_432_435_iff
    (es : FactStatus) (intent : Bool) (f : ChapterXWartimeAggravatedFacts) :
    (∀ bP bW,
      art425DerelictionMilitaryDutyModel.expected ⟨true, false, .established, es, intent⟩ = some bP →
      art425DerelictionMilitaryDutyModel.expected ⟨true, true, .established, es, intent⟩ = some bW →
      bP.minMonths < bW.minMonths ∧ bP.maxMonths < bW.maxMonths) ∧
    (∀ bP bW,
      art432LeakMilitarySecretsModel.expected ⟨true, false, .established, es, intent⟩ = some bP →
      art432LeakMilitarySecretsModel.expected ⟨true, true, .established, es, intent⟩ = some bW →
      bP.minMonths < bW.minMonths ∧ bP.maxMonths < bW.maxMonths) ∧
    (∀ bP bW,
      art435DesertionFromUnitModel.expected ⟨true, false, .established, es, intent⟩ = some bP →
      art435DesertionFromUnitModel.expected ⟨true, true, .established, es, intent⟩ = some bW →
      bP.minMonths < bW.minMonths ∧ bP.maxMonths < bW.maxMonths) ∧
    art432LeakMilitarySecretsModel.expected { f with isIntentional := true } =
      art432LeakMilitarySecretsModel.expected { f with isIntentional := false } := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro bP bW hP hW
    cases es <;> simp [art425DerelictionMilitaryDutyModel] at hP hW <;> subst hP <;> subst hW <;> decide
  · intro bP bW hP hW
    cases es <;> simp [art432LeakMilitarySecretsModel] at hP hW <;> subst hP <;> subst hW <;> decide
  · intro bP bW hP hW
    simp [art435DesertionFromUnitModel] at hP hW
    subst hP; subst hW; decide
  · cases f; rfl

/-- 第431条非法获取军事秘密罪（第1款）与为境外窃取、刺探、收买、非法提供军事秘密罪（第2款）输入。 -/
@[legal_model] structure Art431MilitarySecretsFacts where
  eligibleServicemember : Bool
  /-- 第2款是否为境外的机构、组织、人员实施（false 为第1款境内非法获取）。 -/
  forForeignRecipient : Bool
  actEstablished : FactStatus
  seriousCircumstances : FactStatus
  especiallySeriousCircumstances : FactStatus
  /-- 战时状态标记（用于证明第431条两款均无独立战时加重档位）。 -/
  isWartime : Bool
  deriving DecidableEq, Repr

/-- 第431条第1款、第2款模型（无独立战时档）。 -/
@[legal_model] def art431MilitarySecretsModel :
    LegalModel (Art431MilitarySecretsFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩,
       "以窃取、刺探、收买方法，非法获取军事秘密的，处五年以下有期徒刑；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 431, "2"⟩,
            "为境外的机构、组织、人员窃取、刺探、收买、非法提供军事秘密的，处五年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
          .relatedProvision, "第431条第2款涉境外军事秘密直接起刑五年、情节严重即开启无期与死刑。"⟩ ]
     conclusion := "第431条两款均未单设战时加重档位：第1款境内获取为0至60 / 60至120 / 120至180个月（无无期与死刑）；第2款涉境外为60至120 / 120至180个月、无期或死刑（情节严重即达死刑档，重于第111条须经第113条双要件方可判死刑之结构）。"
     scopeNote := "无隐藏注明：与第425、432、435条不同，第431条未设“战时犯前款罪”加重量刑款。" },
   fun f =>
     if !f.eligibleServicemember || f.actEstablished != .established then
       none
     else if f.forForeignRecipient then
       if f.seriousCircumstances == .established || f.especiallySeriousCircumstances == .established then
         some ⟨120, 180, false, false, false, true, true, .none⟩
       else
         some ⟨60, 120, false, false, false, false, false, .none⟩
     else
       if f.especiallySeriousCircumstances == .established then
         some ⟨120, 180, false, false, false, false, false, .none⟩
       else if f.seriousCircumstances == .established then
         some ⟨60, 120, false, false, false, false, false, .none⟩
       else
         some ⟨0, 60, false, false, false, false, false, .none⟩⟩

private theorem art431MilitarySecretsModel_anchor :
    art431MilitarySecretsModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩ ∧
    art431MilitarySecretsModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 431, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 22（第431条军事秘密境内外支配结构与无独立战时档的不变性定理）：
1. 对任意输入 `f`，`isWartime = true` 与 `isWartime = false` 产生完全相同的输出（第431条不含独立战时加重档）；
2. 涉境外第2款（起刑60个月，情节严重即开启无期与死刑）在起刑下限与最高刑种上全面重于第1款（起刑0个月、封顶180个月且无无期/死刑）。 -/
theorem art431_military_secrets_domestic_vs_foreign_and_no_wartime_tier_iff
    (f : Art431MilitarySecretsFacts) :
    art431MilitarySecretsModel.expected { f with isWartime := true } =
      art431MilitarySecretsModel.expected { f with isWartime := false } ∧
    art431MilitarySecretsModel.expected ⟨true, false, .established, .negated, .negated, false⟩ =
      some ⟨0, 60, false, false, false, false, false, .none⟩ ∧
    art431MilitarySecretsModel.expected ⟨true, false, .established, .established, .negated, false⟩ =
      some ⟨60, 120, false, false, false, false, false, .none⟩ ∧
    art431MilitarySecretsModel.expected ⟨true, false, .established, .negated, .established, false⟩ =
      some ⟨120, 180, false, false, false, false, false, .none⟩ ∧
    art431MilitarySecretsModel.expected ⟨true, true, .established, .negated, .negated, false⟩ =
      some ⟨60, 120, false, false, false, false, false, .none⟩ ∧
    art431MilitarySecretsModel.expected ⟨true, true, .established, .established, .negated, false⟩ =
      some ⟨120, 180, false, false, false, true, true, .none⟩ := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  cases f; rfl

/-- 本模块建模的第十章八项实体罪名枚举。 -/
@[legal_model, legal_non_action] inductive ChapterXSubstantiveArticle where
  | art421DisobeyOrder
  | art422FalseMilitaryReport
  | art423Surrender
  | art424BattlefieldDesertion
  | art425DerelictionMilitaryDuty
  | art431MilitarySecrets
  | art432LeakMilitarySecrets
  | art435DesertionFromUnit
  deriving DecidableEq, Repr

@[legal_model] def chapterXSubstantiveArticles : LegalModel (List ChapterXSubstantiveArticle) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩,
       "战时违抗命令，对作战造成危害的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 422, "1"⟩,
            "故意隐瞒、谎报军情或者拒传、假传军令，对作战造成危害的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
          .relatedProvision, "第422条隐瞒、谎报军情、拒传、假传军令罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 423, "1"⟩,
            "在战场上贪生怕死，自动放下武器投降敌人的，处三年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑或者无期徒刑。"⟩,
          .relatedProvision, "第423条投降罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 424, "1"⟩,
            "战时临阵脱逃的，处三年以下有期徒刑；情节严重的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
          .relatedProvision, "第424条战时临阵脱逃罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 425, "1"⟩,
            "指挥人员和值班、值勤人员擅离职守或者玩忽职守，造成严重后果的，处三年以下有期徒刑或者拘役；造成特别严重后果的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第425条擅离、玩忽军事职守罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩,
            "以窃取、刺探、收买方法，非法获取军事秘密的，处五年以下有期徒刑；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩,
          .relatedProvision, "第431条非法获取军事秘密罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 432, "1"⟩,
            "违反保守国家秘密法规，故意或者过失泄露军事秘密，情节严重的，处五年以下有期徒刑或者拘役；情节特别严重的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第432条故意、过失泄露军事秘密罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 435, "1"⟩,
            "违反兵役法规，逃离部队，情节严重的，处三年以下有期徒刑或者拘役。"⟩,
          .relatedProvision, "第435条逃离部队罪。"⟩ ]
     conclusion := "汇集本模块建模的第十章八项实体罪名，用于全称无隐藏战时/平时分类。"
     scopeNote := "对应第421至425、431、432、435条。" },
   [ .art421DisobeyOrder
   , .art422FalseMilitaryReport
   , .art423Surrender
   , .art424BattlefieldDesertion
   , .art425DerelictionMilitaryDuty
   , .art431MilitarySecrets
   , .art432LeakMilitarySecrets
   , .art435DesertionFromUnit ]⟩

@[legal_model] def chapterXSubstantiveArticlesMapping :
    LegalModel.EnumerationMapping chapterXSubstantiveArticles where
  entries :=
    [ ("战时违抗命令", [.art421DisobeyOrder])
    , ("故意隐瞒、谎报军情", [.art422FalseMilitaryReport])
    , ("自动放下武器投降敌人", [.art423Surrender])
    , ("战时临阵脱逃", [.art424BattlefieldDesertion])
    , ("擅离职守或者玩忽职守", [.art425DerelictionMilitaryDuty])
    , ("非法获取军事秘密", [.art431MilitarySecrets])
    , ("故意或者过失泄露军事秘密", [.art432LeakMilitarySecrets])
    , ("逃离部队", [.art435DesertionFromUnit]) ]

private theorem chapterXSubstantiveArticles_anchor :
    chapterXSubstantiveArticles.provision = ⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩ ∧
    chapterXSubstantiveArticles.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 422, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 423, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 424, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 425, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 432, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 435, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第十章实体罪名战时/平时结构三分类型。 -/
@[legal_model, legal_non_action] inductive ChapterXWartimeRegime where
  /-- 战时专用（含明文“战时”及作战/战场限定罪名）。 -/
  | wartimeOnly
  /-- 平时可成罪，且条文另设“战时犯前款罪”独立加重刑档（425、432、435）。 -/
  | peacetimeWithWartimeAggravation
  /-- 平时与战时通用，条文未另设独立战时加重刑档（431）。 -/
  | generalNoSeparateWartimeTier
  deriving DecidableEq, Repr

@[legal_model] def chapterXWartimeRegimes : LegalModel (List ChapterXWartimeRegime) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩,
       "战时违抗命令，对作战造成危害的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩
     methods := [.systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 425, "2"⟩,
            "战时犯前款罪的，处五年以上有期徒刑。"⟩,
          .relatedProvision, "第425条第2款平时+战时加重典范。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩,
            "以窃取、刺探、收买方法，非法获取军事秘密的，处五年以下有期徒刑；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩,
          .relatedProvision, "第431条无独立战时档典范。"⟩ ]
     conclusion := "识别战时专用、平时加战时独立加重、无独立战时档三类法定战时结构。"
     scopeNote := "战时专用中字面“战时”与作战/战场表述由辅助布尔字段显式标示。" },
   [ .wartimeOnly, .peacetimeWithWartimeAggravation, .generalNoSeparateWartimeTier ]⟩

@[legal_model] def chapterXWartimeRegimesMapping :
    LegalModel.EnumerationMapping chapterXWartimeRegimes where
  entries :=
    [ ("战时违抗命令", [.wartimeOnly])
    , ("战时犯前款罪", [.peacetimeWithWartimeAggravation])
    , ("非法获取军事秘密", [.generalNoSeparateWartimeTier]) ]

private theorem chapterXWartimeRegimes_anchor :
    chapterXWartimeRegimes.provision = ⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩ ∧
    chapterXWartimeRegimes.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 425, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第十章实体罪名战时/平时分类记录（同步无隐藏标示原文明文“战时”字样与否）。 -/
@[legal_model] structure ChapterXWartimeClassification where
  regime : ChapterXWartimeRegime
  /-- 原文是否直接出现“战时”二字（true：421、424、425(2)、432(2)、435(2)；false：422以作战锚定、423以战场锚定、431无战时档）。 -/
  explicitWartimeToken : Bool
  deriving DecidableEq, Repr

/-- 第十章实体罪名战时/平时三分模型。 -/
@[legal_model] def chapterXWartimePartitionModel :
    LegalModel (ChapterXSubstantiveArticle → ChapterXWartimeClassification) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 451, "1"⟩,
       "本章所称战时，是指国家宣布进入战争状态、部队受领作战任务或者遭敌突然袭击时。"⟩
     methods := [.systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩,
            "战时违抗命令，对作战造成危害的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
          .relatedProvision, "第421条明文战时专用。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 422, "1"⟩,
            "故意隐瞒、谎报军情或者拒传、假传军令，对作战造成危害的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
          .relatedProvision, "第422条作战限定战时专用（无字面战时一词）。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 423, "1"⟩,
            "在战场上贪生怕死，自动放下武器投降敌人的，处三年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑或者无期徒刑。"⟩,
          .relatedProvision, "第423条战场限定战时专用（无字面战时一词）。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 424, "1"⟩,
            "战时临阵脱逃的，处三年以下有期徒刑；情节严重的，处三年以上十年以下有期徒刑；致使战斗、战役遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
          .relatedProvision, "第424条明文战时专用。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 425, "2"⟩,
            "战时犯前款罪的，处五年以上有期徒刑。"⟩,
          .relatedProvision, "第425条第2款平时+战时加重。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩,
            "以窃取、刺探、收买方法，非法获取军事秘密的，处五年以下有期徒刑；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩,
          .relatedProvision, "第431条无独立战时档。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 432, "2"⟩,
            "战时犯前款罪的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑或者无期徒刑。"⟩,
          .relatedProvision, "第432条第2款平时+战时加重。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 435, "2"⟩,
            "战时犯前款罪的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第435条第2款平时+战时加重。"⟩ ]
     conclusion := "将建模的全部八项第十章实体罪名无遗漏、无交叉地划分为三类：战时专用四条（明文战时：421、424；作战/战场隐含战时：422、423）、平时加战时加重三条（425、432、435）、无独立战时加重档一条（431）。"
     scopeNote := "第449条战时缓刑属战时专用刑罚执行制度，不归入实体罪名表而另行全称证明。" },
   fun a =>
     match a with
     | .art421DisobeyOrder => ⟨.wartimeOnly, true⟩
     | .art422FalseMilitaryReport => ⟨.wartimeOnly, false⟩
     | .art423Surrender => ⟨.wartimeOnly, false⟩
     | .art424BattlefieldDesertion => ⟨.wartimeOnly, true⟩
     | .art425DerelictionMilitaryDuty => ⟨.peacetimeWithWartimeAggravation, true⟩
     | .art431MilitarySecrets => ⟨.generalNoSeparateWartimeTier, false⟩
     | .art432LeakMilitarySecrets => ⟨.peacetimeWithWartimeAggravation, true⟩
     | .art435DesertionFromUnit => ⟨.peacetimeWithWartimeAggravation, true⟩⟩

private theorem chapterXWartimePartitionModel_anchor :
    chapterXWartimePartitionModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 451, "1"⟩ ∧
    chapterXWartimePartitionModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 421, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 422, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 423, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 424, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 425, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 431, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 432, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 435, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 23（第十章实体罪名无隐藏战时/平时全称三分定理）：
对全部八项建模的第十章实体罪名 `a`：
1. 属 `⟨.wartimeOnly, true⟩`（明文“战时”）当且仅当 `a ∈ {421, 424}`；
2. 属 `⟨.wartimeOnly, false⟩`（作战/战场限定而无字面“战时”）当且仅当 `a ∈ {422, 423}`；
3. 属 `⟨.peacetimeWithWartimeAggravation, true⟩`（平时+战时独立加重档）当且仅当 `a ∈ {425, 432, 435}`；
4. 属 `⟨.generalNoSeparateWartimeTier, false⟩`（无独立战时加重档）当且仅当 `a = 431`；
5. 四支构成严格互斥且穷尽的全域划分。 -/
theorem chapterX_no_hiding_wartime_partition (a : ChapterXSubstantiveArticle) :
    (chapterXWartimePartitionModel.expected a = ⟨.wartimeOnly, true⟩ ↔
      a = .art421DisobeyOrder ∨ a = .art424BattlefieldDesertion) ∧
    (chapterXWartimePartitionModel.expected a = ⟨.wartimeOnly, false⟩ ↔
      a = .art422FalseMilitaryReport ∨ a = .art423Surrender) ∧
    (chapterXWartimePartitionModel.expected a = ⟨.peacetimeWithWartimeAggravation, true⟩ ↔
      a = .art425DerelictionMilitaryDuty ∨ a = .art432LeakMilitarySecrets ∨
      a = .art435DesertionFromUnit) ∧
    (chapterXWartimePartitionModel.expected a = ⟨.generalNoSeparateWartimeTier, false⟩ ↔
      a = .art431MilitarySecrets) := by
  cases a <;> decide

/-! ### 第449条战时缓刑与第72、76条普通缓刑的全称对照 -/

/-- 原判主刑类别（用于精确区分第449条“三年以下有期徒刑”与第72条“拘役、三年以下有期徒刑”）。 -/
@[legal_model, legal_non_action] inductive PronouncedSentenceKind where
  | criminalDetention
  | fixedTermImprisonment
  | lifeOrDeath
  deriving DecidableEq, Repr

@[legal_model] def pronouncedSentenceKinds : LegalModel (List PronouncedSentenceKind) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 72, "1"⟩,
       "对于被判处拘役、三年以下有期徒刑的犯罪分子，同时符合下列条件的，可以宣告缓刑，对其中不满十八周岁的人、怀孕的妇女和已满七十五周岁的人，应当宣告缓刑：（一）犯罪情节较轻；（二）有悔罪表现；（三）没有再犯罪的危险；（四）宣告缓刑对所居住社区没有重大不良影响。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 57, "1"⟩,
            "对于被判处死刑、无期徒刑的犯罪分子，应当剥夺政治权利终身。"⟩,
          .relatedProvision, "第57条第1款无期徒刑与死刑对照锚点。"⟩ ]
     conclusion := "区分拘役、有期徒刑与死刑/无期徒刑三类原判主刑，以精确对比第449条与第72条适用对象。"
     scopeNote := "有期徒刑整月刑期由 PronouncedSentenceSpec 的 months 字段承载。" },
   [ .criminalDetention, .fixedTermImprisonment, .lifeOrDeath ]⟩

@[legal_model] def pronouncedSentenceKindsMapping :
    LegalModel.EnumerationMapping pronouncedSentenceKinds where
  entries :=
    [ ("拘役", [.criminalDetention])
    , ("三年以下有期徒刑", [.fixedTermImprisonment])
    , ("死刑、无期徒刑", [.lifeOrDeath]) ]

private theorem pronouncedSentenceKinds_anchor :
    pronouncedSentenceKinds.provision = ⟨.registered "cn_08_001", "2024-03-01", 72, "1"⟩ ∧
    pronouncedSentenceKinds.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 57, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 原判主刑规格（主刑类别 + 有期徒刑整月数）。 -/
@[legal_model] structure PronouncedSentenceSpec where
  kind : PronouncedSentenceKind
  months : Nat
  deriving DecidableEq, Repr

/-- 缓刑考验/立功后法定减免效果枚举（未达结案减免效果以 `Option` 的 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive ProbationCompletionEffect where
  /-- 第449条独有：确有立功表现时，可以撤销原判刑罚，不以犯罪论处（消灭有罪宣告）。 -/
  | revokeAndExpungeConvictionDiscretionary
  /-- 第76条普通缓刑：考验期满且无第77条情形，原判刑罚不再执行，但有罪宣告及前科永不消灭，附加刑仍须执行（第72条第3款）。 -/
  | nonExecutionConvictionRetained
  deriving DecidableEq, Repr

@[legal_model] def probationCompletionEffects : LegalModel (List ProbationCompletionEffect) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 449, "1"⟩,
       "在战时，对被判处三年以下有期徒刑没有现实危险宣告缓刑的犯罪军人，允许其戴罪立功，确有立功表现时，可以撤销原判刑罚，不以犯罪论处。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 76, "1"⟩,
            "对宣告缓刑的犯罪分子，在缓刑考验期限内，依法实行社区矫正，如果没有本法第七十七条规定的情形，缓刑考验期满，原判的刑罚就不再执行，并公开予以宣告。"⟩,
          .relatedProvision, "第76条普通缓刑考验期满“原判的刑罚就不再执行”。"⟩ ]
     conclusion := "识别第449条独有的“撤销原判刑罚，不以犯罪论处”与第76条普通缓刑“原判的刑罚就不再执行”两种截然不同的法定法律效果。"
     scopeNote := "未触发结案效果的以 Option 的 none 表示。" },
   [ .revokeAndExpungeConvictionDiscretionary, .nonExecutionConvictionRetained ]⟩

@[legal_model] def probationCompletionEffectsMapping :
    LegalModel.EnumerationMapping probationCompletionEffects where
  entries :=
    [ ("撤销原判刑罚，不以犯罪论处", [.revokeAndExpungeConvictionDiscretionary])
    , ("原判的刑罚就不再执行", [.nonExecutionConvictionRetained]) ]

private theorem probationCompletionEffects_anchor :
    probationCompletionEffects.provision = ⟨.registered "cn_08_001", "2024-03-01", 449, "1"⟩ ∧
    probationCompletionEffects.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 76, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第449条战时缓刑核验输入。 -/
@[legal_model] structure Art449WartimeProbationFacts where
  /-- 是否处于战时（第451条）。 -/
  isWartime : FactStatus
  /-- 犯罪人是否属第450条适格军人。 -/
  isServicemember : Bool
  /-- 原判刑罚（第449条原文限“被判处三年以下有期徒刑”，未明文写入“拘役”）。 -/
  sentence : PronouncedSentenceSpec
  /-- 是否“没有现实危险”。 -/
  noPresentDanger : FactStatus
  /-- 戴罪立功期间是否“确有立功表现”（须为战时缓刑戴罪立功期间的立功表现，调用方不得将一般侦查/审前立功直接填入；本结构亦不独立核验战时缓刑宣告程序经过）。 -/
  meritoriousServiceConfirmed : FactStatus
  deriving DecidableEq, Repr

/-- 第449条战时缓刑核验结果。 -/
@[legal_model] structure Art449WartimeProbationReport where
  /-- 战时缓刑宣告条件是否成立。 -/
  wartimeProbationEligible : FactStatus
  /-- “撤销原判刑罚，不以犯罪论处”裁量许可是否成立。 -/
  expungementPermitted : FactStatus
  /-- 法律效果类别（未达撤销立功条件为 `none`）。 -/
  completionEffect : Option ProbationCompletionEffect
  deriving DecidableEq, Repr

/-- 第449条战时缓刑模型。 -/
@[legal_model] def art449WartimeProbationModel :
    LegalModel (Art449WartimeProbationFacts → Art449WartimeProbationReport) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 449, "1"⟩,
       "在战时，对被判处三年以下有期徒刑没有现实危险宣告缓刑的犯罪军人，允许其戴罪立功，确有立功表现时，可以撤销原判刑罚，不以犯罪论处。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条确定“三年以下”包含36个月本数。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 45, "1"⟩,
            "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。"⟩,
          .relatedProvision, "第45条有期徒刑整月期限下限锚点。"⟩ ]
     conclusion := "战时缓刑须同时满足：战时、犯罪军人、被判处三年以下有期徒刑（1 ≤ months ≤ 36，按第99条含36个月本数，且原文未列拘役）及没有现实危险；确有立功表现时可以撤销原判刑罚、不以犯罪论处（消灭犯罪论处）。"
     scopeNote := "无隐藏注明：第449条原文仅写“三年以下有期徒刑”而未写“拘役”（与第72条第1款“拘役、三年以下有期徒刑”形成明文字面差异）；若按第45条单罪有期徒刑通常起刑为6个月以上，本模型对1至36个月开放核验并拒绝0个月与37个月以上。"
     externalFacts := ["是否没有现实危险、是否确有立功表现及是否决定撤销原判由军队司法机关依法查证裁断。"] },
   fun f =>
     let sentenceOk : FactStatus :=
       match f.sentence.kind with
       | .fixedTermImprisonment => FactStatus.ofBool (decide (1 ≤ f.sentence.months ∧ f.sentence.months ≤ 36))
       | .criminalDetention => .negated
       | .lifeOrDeath => .negated
     let eligible : FactStatus :=
       FactStatus.all
         [ f.isWartime
         , FactStatus.ofBool f.isServicemember
         , sentenceOk
         , f.noPresentDanger ]
     let expunge : FactStatus := eligible.and f.meritoriousServiceConfirmed
     let eff : Option ProbationCompletionEffect :=
       if expunge == .established then
         some .revokeAndExpungeConvictionDiscretionary
       else
         none
     { wartimeProbationEligible := eligible
       expungementPermitted := expunge
       completionEffect := eff }⟩

private theorem art449WartimeProbationModel_anchor :
    art449WartimeProbationModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 449, "1"⟩ ∧
    art449WartimeProbationModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 45, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 24（第449条战时缓刑门槛全称刻画、36/37 个月 ±1 边界及“拘役”字面缺口定理）：
1. 战时缓刑宣告适格当且仅当战时成立、系适格军人、原判为 `1 ≤ m ≤ 36` 个月有期徒刑且没有现实危险成立；
2. 撤销原判刑罚不以犯罪论处许可成立当且仅当上述四项全部成立且确有立功表现成立；
3. 精确边界与无隐藏反例见证：`36` 个月适格、`37` 个月否定、`0` 个月否定、平时否定、存在现实危险否定、原判拘役按原文否定、立功未定时保留 `.undetermined`。 -/
theorem art449_wartime_probation_gates_and_boundaries_iff
    (f : Art449WartimeProbationFacts) :
    ((art449WartimeProbationModel.expected f).wartimeProbationEligible = .established ↔
      f.isWartime = .established ∧
      f.isServicemember = true ∧
      f.sentence.kind = .fixedTermImprisonment ∧
      1 ≤ f.sentence.months ∧ f.sentence.months ≤ 36 ∧
      f.noPresentDanger = .established) ∧
    ((art449WartimeProbationModel.expected f).expungementPermitted = .established ↔
      (art449WartimeProbationModel.expected f).wartimeProbationEligible = .established ∧
      f.meritoriousServiceConfirmed = .established) ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.fixedTermImprisonment, 36⟩, .established, .established⟩).completionEffect =
      some .revokeAndExpungeConvictionDiscretionary ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.fixedTermImprisonment, 37⟩, .established, .established⟩).wartimeProbationEligible =
      .negated ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.fixedTermImprisonment, 0⟩, .established, .established⟩).wartimeProbationEligible =
      .negated ∧
    (art449WartimeProbationModel.expected
      ⟨.negated, true, ⟨.fixedTermImprisonment, 24⟩, .established, .established⟩).wartimeProbationEligible =
      .negated ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.fixedTermImprisonment, 24⟩, .negated, .established⟩).wartimeProbationEligible =
      .negated ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.criminalDetention, 6⟩, .established, .established⟩).wartimeProbationEligible =
      .negated ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.fixedTermImprisonment, 24⟩, .established, .undetermined⟩).expungementPermitted =
      .undetermined ∧
    art99InclusiveBoundModel.expected 36 36 = true ∧
    art99InclusiveBoundModel.expected 35 36 = false := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · cases f with
    | mk war sm sent npd mer =>
        cases sent with
        | mk kind m =>
            cases kind with
            | criminalDetention =>
                cases war <;> cases sm <;> cases npd <;> simp [art449WartimeProbationModel, FactStatus.all, FactStatus.ofBool, FactStatus.and]
            | lifeOrDeath =>
                cases war <;> cases sm <;> cases npd <;> simp [art449WartimeProbationModel, FactStatus.all, FactStatus.ofBool, FactStatus.and]
            | fixedTermImprisonment =>
                by_cases hm : 1 ≤ m ∧ m ≤ 36
                · cases war <;> cases sm <;> cases npd <;>
                    simp [art449WartimeProbationModel, FactStatus.all, FactStatus.ofBool, FactStatus.and, hm]
                · have hdec : (decide (1 ≤ m) && decide (m ≤ 36)) = false := by
                    by_cases h1 : 1 ≤ m <;> by_cases h2 : m ≤ 36 <;> simp_all
                  cases war <;> cases sm <;> cases npd <;>
                    simp [art449WartimeProbationModel, FactStatus.all, FactStatus.ofBool, FactStatus.and, hdec, hm]
  · cases f with
    | mk war sm sent npd mer =>
        simp only [art449WartimeProbationModel]
        cases mer <;> simp [FactStatus.and_eq_established_iff]

/-- 第72条、第76条普通缓刑核验输入（用于与第449条战时缓刑作全称结构对照）。 -/
@[legal_model] structure Art72OrdinaryProbationFacts where
  sentence : PronouncedSentenceSpec
  /-- （一）犯罪情节较轻。 -/
  minorCircumstances : FactStatus
  /-- （二）有悔罪表现。 -/
  remorseShown : FactStatus
  /-- （三）没有再犯罪的危险。 -/
  noReoffendingDanger : FactStatus
  /-- （四）宣告缓刑对所居住社区没有重大不良影响。 -/
  noMajorAdverseCommunityImpact : FactStatus
  /-- 是否属不满18周岁、怀孕妇女或已满75周岁人员（符合四条件时“应当宣告缓刑”）。 -/
  mandatoryCategoryPerson : Bool
  /-- 考验期满且无第77条撤销缓刑情形（第76条）。 -/
  probationPeriodCompletedWithoutArt77 : FactStatus
  /-- 原判是否并处附加刑（第72条第3款：附加刑仍须执行）。 -/
  hasSupplementaryPenalty : Bool
  deriving DecidableEq, Repr

/-- 第72条、第76条普通缓刑核验输出。 -/
@[legal_model] structure Art72OrdinaryProbationReport where
  probationEligible : FactStatus
  mandatoryGrant : Bool
  supplementaryPenaltyStillExecuted : Bool
  completionEffect : Option ProbationCompletionEffect
  deriving DecidableEq, Repr

/-- 第72条第1款、第3款与第76条普通缓刑模型。 -/
@[legal_model] def art72And76OrdinaryProbationModel :
    LegalModel (Art72OrdinaryProbationFacts → Art72OrdinaryProbationReport) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 72, "1"⟩,
       "对于被判处拘役、三年以下有期徒刑的犯罪分子，同时符合下列条件的，可以宣告缓刑，对其中不满十八周岁的人、怀孕的妇女和已满七十五周岁的人，应当宣告缓刑：（一）犯罪情节较轻；（二）有悔罪表现；（三）没有再犯罪的危险；（四）宣告缓刑对所居住社区没有重大不良影响。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 72, "3"⟩,
            "被宣告缓刑的犯罪分子，如果被判处附加刑，附加刑仍须执行。"⟩,
          .relatedProvision, "第72条第3款普通缓刑不免除附加刑执行。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 76, "1"⟩,
            "对宣告缓刑的犯罪分子，在缓刑考验期限内，依法实行社区矫正，如果没有本法第七十七条规定的情形，缓刑考验期满，原判的刑罚就不再执行，并公开予以宣告。"⟩,
          .relatedProvision, "第76条考验期满仅原判刑罚不再执行，不撤销原判亦不消灭犯罪记录。"⟩ ]
     conclusion := "普通缓刑同时覆盖拘役与三年以下有期徒刑，须齐备四项法定条件，对特定三类人应当宣告缓刑；考验期满且无第77条情形的，仅产生“原判的刑罚就不再执行”之效果，绝不撤销原判或消灭犯罪论处，且附加刑仍须执行。"
     scopeNote := "第77条新罪/漏罪/严重违反禁止令撤缓规则另见既有 CnLaw.Semantics.CriminalProbation 模块，本模型聚焦第72/76条与第449条战时缓刑之法定结构对照。" },
   fun f =>
     let sentenceOk : FactStatus :=
       match f.sentence.kind with
       | .criminalDetention => .established
       | .fixedTermImprisonment => FactStatus.ofBool (decide (1 ≤ f.sentence.months ∧ f.sentence.months ≤ 36))
       | .lifeOrDeath => .negated
     let eligible : FactStatus :=
       FactStatus.all
         [ sentenceOk
         , f.minorCircumstances
         , f.remorseShown
         , f.noReoffendingDanger
         , f.noMajorAdverseCommunityImpact ]
     let eff : Option ProbationCompletionEffect :=
       if eligible == .established && f.probationPeriodCompletedWithoutArt77 == .established then
         some .nonExecutionConvictionRetained
       else
         none
     { probationEligible := eligible
       mandatoryGrant := eligible == .established && f.mandatoryCategoryPerson
       supplementaryPenaltyStillExecuted := f.hasSupplementaryPenalty
       completionEffect := eff }⟩

private theorem art72And76OrdinaryProbationModel_anchor :
    art72And76OrdinaryProbationModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 72, "1"⟩ ∧
    art72And76OrdinaryProbationModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 72, "3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 76, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 25（第449条战时缓刑 vs 第72、76条普通缓刑全称结构对照定理）：
1. 对任意普通缓刑输入 `o`，第72、76条下的完成效果恒不可能为 `some .revokeAndExpungeConvictionDiscretionary`（普通缓刑永不消灭犯罪论处，考验期满仅输出 `some .nonExecutionConvictionRetained`，且附加刑仍须执行）；
2. 普通缓刑同时接纳拘役与 `1 ≤ m ≤ 36` 个月有期徒刑，且对不满18周岁、怀孕妇女、已满75周岁者在齐备四项条件时触发强制宣告（`mandatoryGrant = true`）；
3. 对比之下，第449条战时缓刑不接纳字面拘役、不设社区影响四项要件与年龄强制类别，却独有在战时戴罪立功确有立功表现时撤销原判刑罚、不以犯罪论处的消灭犯罪效果。 -/
theorem art449_vs_art72_76_probation_expungement_contrast
    (o : Art72OrdinaryProbationFacts) :
    (art72And76OrdinaryProbationModel.expected o).completionEffect ≠
      some .revokeAndExpungeConvictionDiscretionary ∧
    ((art72And76OrdinaryProbationModel.expected o).completionEffect = some .nonExecutionConvictionRetained ↔
      (art72And76OrdinaryProbationModel.expected o).probationEligible = .established ∧
      o.probationPeriodCompletedWithoutArt77 = .established) ∧
    (art72And76OrdinaryProbationModel.expected o).supplementaryPenaltyStillExecuted =
      o.hasSupplementaryPenalty ∧
    (art72And76OrdinaryProbationModel.expected
      ⟨⟨.criminalDetention, 6⟩, .established, .established, .established, .established, true, .established, true⟩ =
      ⟨.established, true, true, some .nonExecutionConvictionRetained⟩) ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.criminalDetention, 6⟩, .established, .established⟩).wartimeProbationEligible =
      .negated ∧
    (art449WartimeProbationModel.expected
      ⟨.established, true, ⟨.fixedTermImprisonment, 36⟩, .established, .established⟩).completionEffect =
      some .revokeAndExpungeConvictionDiscretionary := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl⟩
  · cases o with
    | mk sent min rem nr comm mand comp sup =>
        dsimp only [art72And76OrdinaryProbationModel]
        generalize FactStatus.all
          [match sent.kind with
           | .criminalDetention => .established
           | .fixedTermImprisonment => FactStatus.ofBool (decide (1 ≤ sent.months ∧ sent.months ≤ 36))
           | .lifeOrDeath => .negated, min, rem, nr, comm] = elig
        cases elig <;> cases comp <;> simp
  · cases o with
    | mk sent min rem nr comm mand comp sup =>
        dsimp only [art72And76OrdinaryProbationModel]
        generalize FactStatus.all
          [match sent.kind with
           | .criminalDetention => .established
           | .fixedTermImprisonment => FactStatus.ofBool (decide (1 ≤ sent.months ∧ sent.months ≤ 36))
           | .lifeOrDeath => .negated, min, rem, nr, comm] = elig
        cases elig <;> cases comp <;> simp

end CnLaw.Semantics.Criminal.GeneralProvisions.NationalSecurityDefenseAndMilitaryDuty
