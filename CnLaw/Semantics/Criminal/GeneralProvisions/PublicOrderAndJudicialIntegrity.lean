import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 刑法分则第六章第一、二节：妨害公务与袭警、考试作弊、高空抛物、聚众斗殴、寻衅滋事、赌博、虚假诉讼与窝藏包庇核验

本模块对《中华人民共和国刑法》（`cn_08_001`，`2024-03-01` 现行有效版）第二百七十七条（第一款至第五款）、
第二百八十四条之一（第一款至第四款）、第二百九十一条之二、第二百九十二条、第二百九十三条、第三百零三条、
第三百零七条之一与第三百一十条，联读以下六部现行有效司法解释，建立纯内核形式化语义模型与机器可核验证明：

* 《最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释》（`2025-01-18` 施行，第1—13条）；
* 《最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释》（`2019-09-04` 施行，第1—14条）；
* 《最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释》（`2013-07-22` 施行，第1—8条）；
* 《最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释》（`2005-05-13` 施行，第1—9条）；
* 《最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释》（`2018-10-01` 施行，第1—12条）；
* 《最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释》（`2021-08-11` 施行，第1—9条）。

建模约定：自由刑以整月计（`1 年 = 12 个月`），金额以整数“分”计（`1 元 = 100 分`）；
`PenaltyBand` 中 `capMonths = 0` 表示本档不设有期徒刑，仅可适用拘役或管制。

1. **妨害公务与袭警的罚金不对称及2025年袭警解释**：第277条第1款“三年以下有期徒刑、拘役、管制或者罚金”与
   第5款袭警罪“三年以下有期徒刑、拘役或者管制”（无单处罚金）及 `[36, 84]` 个月加重档；“暴力袭击”的积极认定与
   轻微肢体冲突、一般性抗拒、言语攻击的排除；警务辅助人员、非工作时间紧急履职与报复性袭击的分流；执法过错从宽阶梯；
   轻伤从重与重伤、死亡转处较重罪名。
2. **考试作弊三罪**：“法律规定的国家考试”严格门槛；第1—3款 `[0, 36]` / `[36, 84]` 个月与第4款代替考试罪
   “处拘役或者管制，并处或者单处罚金”（零有期徒刑）的结构不对称；第2条与第5条“情节严重”事由及门槛差异。
3. **高空抛物、聚众斗殴、寻衅滋事与赌博**：第291条之二 `[0, 12]` 个月及较重罪名竞合；第292条仅处罚首要分子和
   其他积极参加者与致人重伤、死亡的转化；第293条寻衅滋事动机三分、强拿硬要一千元与损毁占用二千元的非对称门槛、
   纠集三次以上升格；第303条聚众赌博“3人／5000元／5万元／20人／境外10人”门槛、娱乐活动与棋牌室正常收费排除、
   开设赌场与组织参与境外赌博两档。
4. **虚假诉讼与窝藏包庇**：“以捏造的事实提起民事诉讼”与篡改部分事实的区分、一百万元与十万元“情节严重”门槛、
   司法工作人员共同实施从重并排除初犯从宽；窝藏包庇“情节严重”的无期徒刑、十年、五年阶梯与“不考虑从宽情节”规则、
   事前通谋以共同犯罪论处、共同犯罪人互相窝藏包庇不另定罪与被窝藏人宣告无罪的连带无罪。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.PublicOrderAndJudicialIntegrity

open CnLaw CnLaw.LawSource CnLaw.LegalModel CnLaw.Organization

/-! ## 0. 法定刑配置：自由刑幅度与罚金方式 -/

/-- 本模块各罪名法定刑中的罚金配置方式。 -/
@[legal_model, legal_non_action] inductive FineMode where
  | alternativeFine
  | mandatoryFine
  | optionalOrStandaloneFine
  | discretionaryFine
  | noFine
  deriving DecidableEq, Repr

@[legal_model] def fineModes : LegalModel (List FineMode) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "1"⟩,
       "在法律规定的国家考试中，组织作弊的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "1"⟩,
            "以暴力、威胁方法阻碍国家机关工作人员依法执行职务的，处三年以下有期徒刑、拘役、管制或者罚金。"⟩,
          .relatedProvision, "第277条第1款将罚金作为与自由刑并列的选择性主刑。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩,
            "暴力袭击正在依法执行职务的人民警察的，处三年以下有期徒刑、拘役或者管制；使用枪支、管制刀具，或者以驾驶机动车撞击等手段，严重危及其人身安全的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第277条第5款袭警罪两档均未配置罚金。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 293, "2"⟩,
            "纠集他人多次实施前款行为，严重破坏社会秩序的，处五年以上十年以下有期徒刑，可以并处罚金。"⟩,
          .relatedProvision, "第293条第2款可以并处罚金的裁量配置。"⟩ ]
     conclusion := "区分选择性单处罚金、必并处罚金、并处或者单处罚金、可以并处罚金与不配置罚金五种法定罚金方式。"
     scopeNote := "仅分类罚金配置方式，罚金数额由各罪及总则规定另行确定。" },
   [ .alternativeFine
   , .mandatoryFine
   , .optionalOrStandaloneFine
   , .discretionaryFine
   , .noFine ]⟩

@[legal_model] def fineModesMapping :
    LegalModel.EnumerationMapping fineModes where
  entries :=
    [ ("拘役、管制或者罚金", [.alternativeFine])
    , ("并处罚金", [.mandatoryFine])
    , ("并处或者单处罚金", [.optionalOrStandaloneFine])
    , ("可以并处罚金", [.discretionaryFine])
    , ("有期徒刑、拘役或者管制", [.noFine]) ]

private theorem fineModes_anchor :
    fineModes.provision =
      ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "1"⟩ ∧
    fineModes.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 277, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 293, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 单一量刑档的法定刑配置：有期徒刑下限与上限（整月；`capMonths = 0` 表示本档不设有期徒刑）、
是否可处拘役、是否可处管制以及罚金方式。 -/
@[legal_model] structure PenaltyBand where
  floorMonths : Nat
  capMonths : Nat
  allowsDetention : Bool
  allowsSurveillance : Bool
  fine : FineMode
  deriving DecidableEq, Repr

/-! ## 1. 第277条妨害公务与袭警罪 × 2025年袭警解释 -/

/-- 第277条第1款至第5款规定的五类妨害执行职务行为。 -/
@[legal_model, legal_non_action] inductive ObstructionKind where
  | obstructStateOrganStaff
  | obstructPeoplesDeputy
  | obstructRedCrossStaff
  | obstructSecurityTaskNonviolently
  | assaultPolice
  deriving DecidableEq, Repr

@[legal_model] def obstructionKinds : LegalModel (List ObstructionKind) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 277, "1"⟩,
       "以暴力、威胁方法阻碍国家机关工作人员依法执行职务的，处三年以下有期徒刑、拘役、管制或者罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "2"⟩,
            "以暴力、威胁方法阻碍全国人民代表大会和地方各级人民代表大会代表依法执行代表职务的，依照前款的规定处罚。"⟩,
          .relatedProvision, "第277条第2款阻碍人大代表执行代表职务。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "3"⟩,
            "在自然灾害和突发事件中，以暴力、威胁方法阻碍红十字会工作人员依法履行职责的，依照第一款的规定处罚。"⟩,
          .relatedProvision, "第277条第3款阻碍红十字会工作人员履行职责。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "4"⟩,
            "故意阻碍国家安全机关、公安机关依法执行国家安全工作任务，未使用暴力、威胁方法，造成严重后果的，依照第一款的规定处罚。"⟩,
          .relatedProvision, "第277条第4款非暴力阻碍国家安全工作任务。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩,
            "暴力袭击正在依法执行职务的人民警察的，处三年以下有期徒刑、拘役或者管制；使用枪支、管制刀具，或者以驾驶机动车撞击等手段，严重危及其人身安全的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第277条第5款袭警罪。"⟩ ]
     conclusion := "区分阻碍国家机关工作人员、人大代表、红十字会工作人员、非暴力阻碍国家安全工作任务与暴力袭击人民警察五类行为。"
     scopeNote := "仅作行为类型分类，构成要件与法定刑由第277条量刑模型核定。" },
   [ .obstructStateOrganStaff
   , .obstructPeoplesDeputy
   , .obstructRedCrossStaff
   , .obstructSecurityTaskNonviolently
   , .assaultPolice ]⟩

@[legal_model] def obstructionKindsMapping :
    LegalModel.EnumerationMapping obstructionKinds where
  entries :=
    [ ("国家机关工作人员", [.obstructStateOrganStaff])
    , ("执行代表职务", [.obstructPeoplesDeputy])
    , ("红十字会工作人员", [.obstructRedCrossStaff])
    , ("国家安全工作任务", [.obstructSecurityTaskNonviolently])
    , ("暴力袭击", [.assaultPolice]) ]

private theorem obstructionKinds_anchor :
    obstructionKinds.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 277, "1"⟩ ∧
    obstructionKinds.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 277, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "4"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩ ] := ⟨rfl, rfl⟩

/-- 第277条量刑核验输入：行为类型、是否以暴力或威胁方法（第5款为“暴力袭击”）、第4款严重后果、
第5款是否使用枪支、管制刀具或驾驶机动车撞击等手段严重危及人身安全。 -/
@[legal_model] structure ObstructionCase where
  kind : ObstructionKind
  violenceOrThreat : FactStatus
  seriousConsequence : FactStatus
  seriouslyEndangeringMeans : FactStatus
  deriving DecidableEq, Repr

/-- 第277条第1款至第5款法定刑模型：第1—4款统一适用 `[0, 36]` 个月且可选择单处罚金；第5款袭警罪基本档
`[0, 36]` 个月不配置罚金，加重档 `[36, 84]` 个月。 -/
@[legal_model] def art277PenaltyModel :
    LegalModel (ObstructionCase → Option PenaltyBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩,
       "暴力袭击正在依法执行职务的人民警察的，处三年以下有期徒刑、拘役或者管制；使用枪支、管制刀具，或者以驾驶机动车撞击等手段，严重危及其人身安全的，处三年以上七年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "1"⟩,
            "以暴力、威胁方法阻碍国家机关工作人员依法执行职务的，处三年以下有期徒刑、拘役、管制或者罚金。"⟩,
          .relatedProvision, "第277条第1款妨害公务罪基准法定刑。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "2"⟩,
            "以暴力、威胁方法阻碍全国人民代表大会和地方各级人民代表大会代表依法执行代表职务的，依照前款的规定处罚。"⟩,
          .relatedProvision, "第277条第2款依照第1款处罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "3"⟩,
            "在自然灾害和突发事件中，以暴力、威胁方法阻碍红十字会工作人员依法履行职责的，依照第一款的规定处罚。"⟩,
          .relatedProvision, "第277条第3款依照第1款处罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "4"⟩,
            "故意阻碍国家安全机关、公安机关依法执行国家安全工作任务，未使用暴力、威胁方法，造成严重后果的，依照第一款的规定处罚。"⟩,
          .relatedProvision, "第277条第4款以严重后果替代暴力、威胁手段。"⟩ ]
     conclusion := "第1—3款以暴力、威胁方法确证为前提、第4款以严重后果确证为前提，均处 [0, 36] 个月有期徒刑、拘役、管制或者单处罚金；第5款暴力袭击确证且严重危及人身安全手段已否定时处 [0, 36] 个月有期徒刑、拘役或者管制，手段确证时处 [36, 84] 个月有期徒刑，两档均不配置罚金。"
     scopeNote := "“暴力袭击”的认定另由袭警解释第1条模型核验；事实未定时不返回刑档。"
     assumptions := ["1 年 = 12 个月：3 年 = 36 个月，7 年 = 84 个月。"]
     externalFacts := ["阻碍对象身份、是否依法执行职务、暴力或威胁手段、严重后果及严重危及人身安全的手段。"] },
   fun c =>
     match c.kind with
     | .obstructStateOrganStaff =>
         if c.violenceOrThreat = .established then some ⟨0, 36, true, true, .alternativeFine⟩ else none
     | .obstructPeoplesDeputy =>
         if c.violenceOrThreat = .established then some ⟨0, 36, true, true, .alternativeFine⟩ else none
     | .obstructRedCrossStaff =>
         if c.violenceOrThreat = .established then some ⟨0, 36, true, true, .alternativeFine⟩ else none
     | .obstructSecurityTaskNonviolently =>
         if c.seriousConsequence = .established then some ⟨0, 36, true, true, .alternativeFine⟩ else none
     | .assaultPolice =>
         match c.violenceOrThreat, c.seriouslyEndangeringMeans with
         | .established, .established => some ⟨36, 84, false, false, .noFine⟩
         | .established, .negated => some ⟨0, 36, true, true, .noFine⟩
         | _, _ => none⟩

private theorem art277PenaltyModel_anchor :
    art277PenaltyModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩ ∧
    art277PenaltyModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 277, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "4"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 1（妨害公务与袭警罪的罚金不对称及加重档定理）：
1. 第1—3款以暴力、威胁方法阻碍的，与第4款非暴力但造成严重后果的，均处 `[0, 36]` 个月且可单处罚金；
2. 第5款袭警罪基本档同为 `[0, 36]` 个月却不配置任何罚金，加重档为 `[36, 84]` 个月且不可处拘役、管制；
3. 第5款下任何已确定的刑档一律不含罚金，第1—3款未确证暴力或威胁的不返回刑档。 -/
theorem art277_obstruction_vs_police_assault_fine_asymmetry
    (k : ObstructionKind) (sc em : FactStatus) :
    (k ≠ .obstructSecurityTaskNonviolently → k ≠ .assaultPolice →
      art277PenaltyModel.expected ⟨k, .established, sc, em⟩ =
        some ⟨0, 36, true, true, .alternativeFine⟩ ∧
      art277PenaltyModel.expected ⟨k, .negated, sc, em⟩ = none) ∧
    art277PenaltyModel.expected ⟨.obstructSecurityTaskNonviolently, .negated, .established, em⟩ =
      some ⟨0, 36, true, true, .alternativeFine⟩ ∧
    art277PenaltyModel.expected ⟨.obstructSecurityTaskNonviolently, .negated, .negated, em⟩ = none ∧
    art277PenaltyModel.expected ⟨.assaultPolice, .established, sc, .negated⟩ =
      some ⟨0, 36, true, true, .noFine⟩ ∧
    art277PenaltyModel.expected ⟨.assaultPolice, .established, sc, .established⟩ =
      some ⟨36, 84, false, false, .noFine⟩ ∧
    art277PenaltyModel.expected ⟨.assaultPolice, .negated, sc, em⟩ = none ∧
    art277PenaltyModel.expected ⟨.assaultPolice, .established, sc, .undetermined⟩ = none ∧
    (∀ (v : FactStatus) (b : PenaltyBand),
      art277PenaltyModel.expected ⟨.assaultPolice, v, sc, em⟩ = some b → b.fine = .noFine) := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl, ?_⟩
  · intro h1 h2
    cases k <;> simp_all [art277PenaltyModel]
  · intro v b h
    cases v <;> cases em <;> simp [art277PenaltyModel] at h <;> subst h <;> rfl

/-- 袭警解释第1条区分的五类与人民警察发生的身体或言语对抗行为。 -/
@[legal_model, legal_non_action] inductive PoliceEncounterConduct where
  | bitingSlappingKickingThrowing
  | smashingPoliceVehicleOrGear
  | minorPhysicalConflict
  | generalEscapeResistance
  | verbalAttackOnly
  deriving DecidableEq, Repr

@[legal_model] def policeEncounterConducts : LegalModel (List PoliceEncounterConduct) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 1, "1"⟩,
       "袭击正在依法执行职务的人民警察，具有下列情形之一的，应当认定为刑法第二百七十七条第五款规定的“暴力袭击”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 1, "1.1"⟩,
            "（一）实施撕咬、掌掴、踢打、抱摔、投掷物品等行为，造成轻微伤以上后果的；"⟩,
          .relatedProvision, "第1条第1款第1项直接对人体实施的暴力袭击。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 1, "1.2"⟩,
            "（二）实施打砸、毁坏、抢夺人民警察乘坐的车辆、使用的警械等行为，足以危及人身安全的。"⟩,
          .relatedProvision, "第1条第1款第2项对警用车辆、警械实施的暴力袭击。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 1, "2"⟩,
            "与人民警察发生轻微肢体冲突，或者为摆脱抓捕、约束实施甩手、挣脱、蹬腿等一般性抗拒行为，危害不大的，或者仅实施辱骂、讽刺等言语攻击行为的，不属于刑法第二百七十七条第五款规定的“暴力袭击”。"⟩,
          .relatedProvision, "第1条第2款轻微肢体冲突、一般性抗拒与言语攻击的排除。"⟩ ]
     conclusion := "区分撕咬掌掴踢打抱摔投掷、打砸毁坏抢夺警车警械、轻微肢体冲突、甩手挣脱蹬腿等一般性抗拒与辱骂讽刺等言语攻击五类行为。"
     scopeNote := "前两类须分别达到轻微伤以上后果或足以危及人身安全，后三类依第2款排除。" },
   [ .bitingSlappingKickingThrowing
   , .smashingPoliceVehicleOrGear
   , .minorPhysicalConflict
   , .generalEscapeResistance
   , .verbalAttackOnly ]⟩

@[legal_model] def policeEncounterConductsMapping :
    LegalModel.EnumerationMapping policeEncounterConducts where
  entries :=
    [ ("撕咬、掌掴、踢打、抱摔", [.bitingSlappingKickingThrowing])
    , ("打砸、毁坏、抢夺", [.smashingPoliceVehicleOrGear])
    , ("轻微肢体冲突", [.minorPhysicalConflict])
    , ("甩手、挣脱、蹬腿", [.generalEscapeResistance])
    , ("辱骂、讽刺", [.verbalAttackOnly]) ]

private theorem policeEncounterConducts_anchor :
    policeEncounterConducts.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 1, "1"⟩ ∧
    policeEncounterConducts.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 1, "1.1"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 1, "1.2"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 1, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 袭警解释第1条“暴力袭击”认定输入：行为类型、是否造成轻微伤以上后果、是否足以危及人身安全、是否危害不大。 -/
@[legal_model] structure PoliceEncounterFacts where
  conduct : PoliceEncounterConduct
  minorWoundOrWorse : FactStatus
  sufficientToEndangerSafety : FactStatus
  harmNotGreat : FactStatus
  deriving DecidableEq, Repr

/-- 袭警解释第1条：“暴力袭击”的积极认定（第1款）与消极排除（第2款）三值判定模型。 -/
@[legal_model] def violentAssaultModel :
    LegalModel (PoliceEncounterFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 1, "2"⟩,
       "与人民警察发生轻微肢体冲突，或者为摆脱抓捕、约束实施甩手、挣脱、蹬腿等一般性抗拒行为，危害不大的，或者仅实施辱骂、讽刺等言语攻击行为的，不属于刑法第二百七十七条第五款规定的“暴力袭击”。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 1, "1.1"⟩,
            "（一）实施撕咬、掌掴、踢打、抱摔、投掷物品等行为，造成轻微伤以上后果的；"⟩,
          .relatedProvision, "第1条第1款第1项以轻微伤以上后果为门槛。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 1, "1.2"⟩,
            "（二）实施打砸、毁坏、抢夺人民警察乘坐的车辆、使用的警械等行为，足以危及人身安全的。"⟩,
          .relatedProvision, "第1条第1款第2项以足以危及人身安全为门槛。"⟩ ]
     conclusion := "撕咬等直接暴力以轻微伤以上后果、打砸警车警械以足以危及人身安全决定“暴力袭击”；轻微肢体冲突与一般性抗拒危害不大的、言语攻击一律不属于“暴力袭击”；轻微冲突或一般性抗拒的危害程度未确证为不大时保持待定。"
     scopeNote := "仅认定第277条第5款“暴力袭击”，不排除行为另构成第277条第1款妨害公务罪。"
     externalFacts := ["伤情鉴定、行为方式、对人身安全的危险程度及危害大小。"] },
   fun f =>
     match f.conduct with
     | .bitingSlappingKickingThrowing => f.minorWoundOrWorse
     | .smashingPoliceVehicleOrGear => f.sufficientToEndangerSafety
     | .minorPhysicalConflict =>
         if f.harmNotGreat = .established then .negated else .undetermined
     | .generalEscapeResistance =>
         if f.harmNotGreat = .established then .negated else .undetermined
     | .verbalAttackOnly => .negated⟩

private theorem violentAssaultModel_anchor :
    violentAssaultModel.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 1, "2"⟩ ∧
    violentAssaultModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 1, "1.1"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 1, "1.2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 2（“暴力袭击”积极认定与消极排除的充要定理）：
1. “暴力袭击”确证当且仅当撕咬掌掴等直接暴力造成轻微伤以上后果，或打砸毁坏抢夺警车警械足以危及人身安全；
2. 仅实施辱骂、讽刺等言语攻击的，无论其他事实如何一律否定；
3. 轻微肢体冲突与甩手、挣脱、蹬腿等一般性抗拒，危害不大确证时否定、否则保持待定（永不确证）。 -/
theorem violent_assault_positive_and_negative_classification (f : PoliceEncounterFacts) :
    (violentAssaultModel.expected f = .established ↔
      (f.conduct = .bitingSlappingKickingThrowing ∧ f.minorWoundOrWorse = .established) ∨
      (f.conduct = .smashingPoliceVehicleOrGear ∧ f.sufficientToEndangerSafety = .established)) ∧
    (f.conduct = .verbalAttackOnly → violentAssaultModel.expected f = .negated) ∧
    ((f.conduct = .minorPhysicalConflict ∨ f.conduct = .generalEscapeResistance) →
      (violentAssaultModel.expected f = .negated ↔ f.harmNotGreat = .established) ∧
      (violentAssaultModel.expected f = .undetermined ↔ f.harmNotGreat ≠ .established)) := by
  rcases f with ⟨conduct, wound, endanger, harm⟩
  refine ⟨?_, ?_, ?_⟩
  · cases conduct <;> cases wound <;> cases endanger <;> cases harm <;> decide
  · intro h
    cases conduct <;> simp_all [violentAssaultModel]
  · intro h
    rcases h with h | h <;> simp only at h <;> subst h <;>
      cases wound <;> cases endanger <;> cases harm <;> decide

/-- 袭警解释第7条、第8条区分的被袭击对象与履职状态。 -/
@[legal_model, legal_non_action] inductive AssaultTarget where
  | onDutyPolice
  | offHoursEmergencyPolice
  | offDutyPoliceRetaliation
  | auxiliaryPoliceOnly
  | policeAndAuxiliary
  deriving DecidableEq, Repr

@[legal_model] def assaultTargets : LegalModel (List AssaultTarget) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 8, "1"⟩,
       "暴力袭击正在依法配合人民警察执行职务的警务辅助人员的，不构成袭警罪；符合刑法第二百七十七条第一款规定的，以妨害公务罪定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 8, "2"⟩,
            "同时暴力袭击正在依法执行职务的人民警察和配合人民警察执行职务的警务辅助人员，符合刑法第二百七十七条第五款规定的，以袭警罪从重处罚。"⟩,
          .relatedProvision, "第8条第2款同时袭击人民警察与警务辅助人员。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 7, "2"⟩,
            "对在非工作时间遇有紧急情况依法履行职责的人民警察实施暴力袭击，符合刑法第二百七十七条第五款规定的，以袭警罪定罪处罚。"⟩,
          .relatedProvision, "第7条第2款非工作时间紧急履职的人民警察。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 7, "3"⟩,
            "对非执行职务的人民警察实施报复性暴力袭击的，不构成袭警罪；符合刑法第二百三十四条、第二百三十二条等规定的，依照相应犯罪从重处罚。"⟩,
          .relatedProvision, "第7条第3款对非执行职务人民警察的报复性袭击。"⟩ ]
     conclusion := "区分正在依法执行职务的人民警察、非工作时间遇紧急情况履职的人民警察、遭报复性袭击的非执行职务人民警察、单独的警务辅助人员以及人民警察与警务辅助人员同时被袭击五类对象。"
     scopeNote := "“人民警察”范围依袭警解释第12条参照人民警察法认定。" },
   [ .onDutyPolice
   , .offHoursEmergencyPolice
   , .offDutyPoliceRetaliation
   , .auxiliaryPoliceOnly
   , .policeAndAuxiliary ]⟩

@[legal_model] def assaultTargetsMapping :
    LegalModel.EnumerationMapping assaultTargets where
  entries :=
    [ ("正在依法执行职务的人民警察", [.onDutyPolice])
    , ("非工作时间遇有紧急情况", [.offHoursEmergencyPolice])
    , ("报复性暴力袭击", [.offDutyPoliceRetaliation])
    , ("警务辅助人员", [.auxiliaryPoliceOnly])
    , ("同时暴力袭击", [.policeAndAuxiliary]) ]

private theorem assaultTargets_anchor :
    assaultTargets.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 8, "1"⟩ ∧
    assaultTargets.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 8, "2"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 7, "2"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 7, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 袭警解释第7条至第9条规定的定罪处罚路径。 -/
@[legal_model, legal_non_action] inductive PoliceAssaultRoute where
  | assaultingPolice
  | assaultingPoliceAggravated
  | obstructionOfDuty
  | personalOffenceAggravated
  | heavierOffence
  deriving DecidableEq, Repr

@[legal_model] def policeAssaultRoutes : LegalModel (List PoliceAssaultRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 7, "1"⟩,
       "行为人阻碍人民警察依法执行职务，但未实施暴力袭击行为的，不构成袭警罪；符合刑法第二百七十七条第一款规定的，以妨害公务罪定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 7, "2"⟩,
            "对在非工作时间遇有紧急情况依法履行职责的人民警察实施暴力袭击，符合刑法第二百七十七条第五款规定的，以袭警罪定罪处罚。"⟩,
          .relatedProvision, "第7条第2款以袭警罪定罪处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 8, "2"⟩,
            "同时暴力袭击正在依法执行职务的人民警察和配合人民警察执行职务的警务辅助人员，符合刑法第二百七十七条第五款规定的，以袭警罪从重处罚。"⟩,
          .relatedProvision, "第8条第2款以袭警罪从重处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 7, "3"⟩,
            "对非执行职务的人民警察实施报复性暴力袭击的，不构成袭警罪；符合刑法第二百三十四条、第二百三十二条等规定的，依照相应犯罪从重处罚。"⟩,
          .relatedProvision, "第7条第3款依照相应犯罪从重处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 9, "1"⟩,
            "实施本解释规定的行为，同时构成袭警罪、妨害公务罪和故意杀人罪、故意伤害罪等犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第9条择一重罪处罚。"⟩ ]
     conclusion := "区分以袭警罪定罪处罚、以袭警罪从重处罚、以妨害公务罪定罪处罚、依照相应人身犯罪从重处罚与依照处罚较重的规定定罪处罚五条路径。"
     scopeNote := "不进入任何路径的情形以 `none` 表示，不等同于免除其他法律责任。" },
   [ .assaultingPolice
   , .assaultingPoliceAggravated
   , .obstructionOfDuty
   , .personalOffenceAggravated
   , .heavierOffence ]⟩

@[legal_model] def policeAssaultRoutesMapping :
    LegalModel.EnumerationMapping policeAssaultRoutes where
  entries :=
    [ ("以袭警罪定罪处罚", [.assaultingPolice])
    , ("以袭警罪从重处罚", [.assaultingPoliceAggravated])
    , ("以妨害公务罪定罪处罚", [.obstructionOfDuty])
    , ("依照相应犯罪从重处罚", [.personalOffenceAggravated])
    , ("依照处罚较重的规定定罪处罚", [.heavierOffence]) ]

private theorem policeAssaultRoutes_anchor :
    policeAssaultRoutes.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 7, "1"⟩ ∧
    policeAssaultRoutes.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 7, "2"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 8, "2"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 7, "3"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 9, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 袭警解释第7—9条定罪路径核验输入：被袭击对象、是否构成“暴力袭击”、是否符合第277条第1款、
是否同时符合故意杀人罪或故意伤害罪等人身犯罪构成要件。 -/
@[legal_model] structure PoliceAssaultRoutingFacts where
  target : AssaultTarget
  violentAssault : Bool
  meetsArt277Para1 : Bool
  meetsHomicideOrInjury : Bool
  deriving DecidableEq, Repr

/-- 袭警解释第7条、第8条、第9条：按被袭击对象与暴力程度分流至袭警罪、妨害公务罪或人身犯罪的路径模型。 -/
@[legal_model] def policeAssaultRoutingModel :
    LegalModel (PoliceAssaultRoutingFacts → Option PoliceAssaultRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 9, "1"⟩,
       "实施本解释规定的行为，同时构成袭警罪、妨害公务罪和故意杀人罪、故意伤害罪等犯罪的，依照处罚较重的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 7, "1"⟩,
            "行为人阻碍人民警察依法执行职务，但未实施暴力袭击行为的，不构成袭警罪；符合刑法第二百七十七条第一款规定的，以妨害公务罪定罪处罚。"⟩,
          .relatedProvision, "第7条第1款未实施暴力袭击的回落至妨害公务罪。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 7, "2"⟩,
            "对在非工作时间遇有紧急情况依法履行职责的人民警察实施暴力袭击，符合刑法第二百七十七条第五款规定的，以袭警罪定罪处罚。"⟩,
          .relatedProvision, "第7条第2款非工作时间紧急履职视同执行职务。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 7, "3"⟩,
            "对非执行职务的人民警察实施报复性暴力袭击的，不构成袭警罪；符合刑法第二百三十四条、第二百三十二条等规定的，依照相应犯罪从重处罚。"⟩,
          .relatedProvision, "第7条第3款报复性袭击不构成袭警罪。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 8, "1"⟩,
            "暴力袭击正在依法配合人民警察执行职务的警务辅助人员的，不构成袭警罪；符合刑法第二百七十七条第一款规定的，以妨害公务罪定罪处罚。"⟩,
          .relatedProvision, "第8条第1款单独袭击警务辅助人员不构成袭警罪。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 8, "2"⟩,
            "同时暴力袭击正在依法执行职务的人民警察和配合人民警察执行职务的警务辅助人员，符合刑法第二百七十七条第五款规定的，以袭警罪从重处罚。"⟩,
          .relatedProvision, "第8条第2款同时袭击时以袭警罪从重处罚。"⟩ ]
     conclusion := "报复性袭击非执行职务人民警察的，仅在暴力袭击且符合人身犯罪时依照相应犯罪从重处罚；单独袭击警务辅助人员的，符合人身犯罪时择一重罪、否则仅在符合第277条第1款时以妨害公务罪处罚；对执行职务（含非工作时间紧急履职）的人民警察未实施暴力袭击的回落至妨害公务罪，实施暴力袭击的以袭警罪处罚（同时袭击警务辅助人员的从重），同时构成人身犯罪的择一重罪。"
     scopeNote := "“暴力袭击”与第277条第1款要件由前置模型或外部认定提供。"
     externalFacts := ["被袭击对象身份与履职状态、暴力袭击认定、妨害公务及人身犯罪构成要件。"] },
   fun f =>
     match f.target with
     | .offDutyPoliceRetaliation =>
         if f.violentAssault && f.meetsHomicideOrInjury then some .personalOffenceAggravated else none
     | .auxiliaryPoliceOnly =>
         if f.meetsHomicideOrInjury then some .heavierOffence
         else if f.meetsArt277Para1 then some .obstructionOfDuty else none
     | .policeAndAuxiliary =>
         if f.violentAssault then
           (if f.meetsHomicideOrInjury then some .heavierOffence else some .assaultingPoliceAggravated)
         else if f.meetsArt277Para1 then some .obstructionOfDuty else none
     | .onDutyPolice =>
         if f.violentAssault then
           (if f.meetsHomicideOrInjury then some .heavierOffence else some .assaultingPolice)
         else if f.meetsArt277Para1 then some .obstructionOfDuty else none
     | .offHoursEmergencyPolice =>
         if f.violentAssault then
           (if f.meetsHomicideOrInjury then some .heavierOffence else some .assaultingPolice)
         else if f.meetsArt277Para1 then some .obstructionOfDuty else none⟩

private theorem policeAssaultRoutingModel_anchor :
    policeAssaultRoutingModel.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 9, "1"⟩ ∧
    policeAssaultRoutingModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 7, "1"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 7, "2"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 7, "3"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 8, "1"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 8, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 3（袭警罪对象边界与警务辅助人员分流定理）：
1. 单独暴力袭击警务辅助人员的，任何事实组合下均不进入袭警罪（含从重）路径，未同时构成人身犯罪时以妨害公务罪处罚当且仅当符合第277条第1款；
2. 同时暴力袭击人民警察与警务辅助人员的，以袭警罪从重处罚；
3. 非工作时间遇紧急情况依法履职的人民警察受暴力袭击的，与执行职务的人民警察同样以袭警罪定罪处罚；
4. 报复性袭击非执行职务人民警察的，永不构成袭警罪，仅在暴力袭击且符合人身犯罪时依照相应犯罪从重处罚；
5. 对执行职务的人民警察未实施暴力袭击但符合第277条第1款的，以妨害公务罪定罪处罚；暴力袭击同时构成人身犯罪的，择一重罪。 -/
theorem police_assault_target_routing (v o h : Bool) :
    policeAssaultRoutingModel.expected ⟨.auxiliaryPoliceOnly, v, o, h⟩ ≠ some .assaultingPolice ∧
    policeAssaultRoutingModel.expected ⟨.auxiliaryPoliceOnly, v, o, h⟩ ≠
      some .assaultingPoliceAggravated ∧
    (policeAssaultRoutingModel.expected ⟨.auxiliaryPoliceOnly, v, o, false⟩ =
        some .obstructionOfDuty ↔ o = true) ∧
    policeAssaultRoutingModel.expected ⟨.policeAndAuxiliary, true, o, false⟩ =
      some .assaultingPoliceAggravated ∧
    policeAssaultRoutingModel.expected ⟨.offHoursEmergencyPolice, true, o, false⟩ =
      some .assaultingPolice ∧
    policeAssaultRoutingModel.expected ⟨.onDutyPolice, true, o, false⟩ =
      some .assaultingPolice ∧
    (policeAssaultRoutingModel.expected ⟨.offDutyPoliceRetaliation, v, o, h⟩ =
        some .personalOffenceAggravated ↔ v = true ∧ h = true) ∧
    (policeAssaultRoutingModel.expected ⟨.offDutyPoliceRetaliation, v, o, h⟩ = none ∨
      policeAssaultRoutingModel.expected ⟨.offDutyPoliceRetaliation, v, o, h⟩ =
        some .personalOffenceAggravated) ∧
    policeAssaultRoutingModel.expected ⟨.onDutyPolice, false, true, h⟩ = some .obstructionOfDuty ∧
    policeAssaultRoutingModel.expected ⟨.onDutyPolice, false, false, h⟩ = none ∧
    policeAssaultRoutingModel.expected ⟨.policeAndAuxiliary, false, true, h⟩ =
      some .obstructionOfDuty ∧
    policeAssaultRoutingModel.expected ⟨.policeAndAuxiliary, true, o, true⟩ = some .heavierOffence ∧
    policeAssaultRoutingModel.expected ⟨.offHoursEmergencyPolice, true, o, true⟩ =
      some .heavierOffence ∧
    policeAssaultRoutingModel.expected ⟨.offHoursEmergencyPolice, false, true, h⟩ =
      some .obstructionOfDuty ∧
    policeAssaultRoutingModel.expected ⟨.onDutyPolice, true, o, true⟩ = some .heavierOffence ∧
    policeAssaultRoutingModel.expected ⟨.auxiliaryPoliceOnly, v, o, true⟩ = some .heavierOffence := by
  cases v <;> cases o <;> cases h <;> decide

/-- 袭警解释第4条区分的人民警察执法过错程度。 -/
@[legal_model, legal_non_action] inductive EnforcementFault where
  | ordinaryFault
  | largeFault
  | seriousFault
  deriving DecidableEq, Repr

@[legal_model] def enforcementFaults : LegalModel (List EnforcementFault) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 4, "2"⟩,
       "人民警察执法活动存在严重过错的，对行为人一般不作为犯罪处理。执法过错较大，袭击行为暴力程度较轻、危害不大的，可以不作为犯罪处理。袭击行为造成严重后果，确需追究刑事责任的，应当依法从宽处理。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 4, "1"⟩,
            "对于人民警察执法活动存在过错，在认定行为人暴力袭击行为是否构成袭警罪时，应当综合考虑行为人的暴力程度、危害后果及执法过错程度等因素，依法妥当处理。"⟩,
          .relatedProvision, "第4条第1款一般执法过错的综合考量。"⟩ ]
     conclusion := "区分一般执法过错、执法过错较大与严重过错三级执法过错。"
     scopeNote := "无执法过错时以 `none` 表示，不触发第4条。" },
   [ .ordinaryFault
   , .largeFault
   , .seriousFault ]⟩

@[legal_model] def enforcementFaultsMapping :
    LegalModel.EnumerationMapping enforcementFaults where
  entries :=
    [ ("执法活动存在过错", [.ordinaryFault])
    , ("执法过错较大", [.largeFault])
    , ("存在严重过错", [.seriousFault]) ]

private theorem enforcementFaults_anchor :
    enforcementFaults.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 4, "2"⟩ ∧
    enforcementFaults.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 4, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 袭警解释第4条规定的执法过错处理结论。 -/
@[legal_model, legal_non_action] inductive FaultDisposition where
  | comprehensiveAssessment
  | generallyNotCrime
  | mayNotTreatAsCrime
  | mandatoryLeniency
  deriving DecidableEq, Repr

@[legal_model] def faultDispositions : LegalModel (List FaultDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 4, "1"⟩,
       "对于人民警察执法活动存在过错，在认定行为人暴力袭击行为是否构成袭警罪时，应当综合考虑行为人的暴力程度、危害后果及执法过错程度等因素，依法妥当处理。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 4, "2"⟩,
            "人民警察执法活动存在严重过错的，对行为人一般不作为犯罪处理。执法过错较大，袭击行为暴力程度较轻、危害不大的，可以不作为犯罪处理。袭击行为造成严重后果，确需追究刑事责任的，应当依法从宽处理。"⟩,
          .relatedProvision, "第4条第2款三类处理结论。"⟩ ]
     conclusion := "区分综合考量依法妥当处理、一般不作为犯罪处理、可以不作为犯罪处理与应当依法从宽处理四类结论。"
     scopeNote := "处理结论仅调整刑事责任追究，不评价执法行为本身的合法性。" },
   [ .comprehensiveAssessment
   , .generallyNotCrime
   , .mayNotTreatAsCrime
   , .mandatoryLeniency ]⟩

@[legal_model] def faultDispositionsMapping :
    LegalModel.EnumerationMapping faultDispositions where
  entries :=
    [ ("依法妥当处理", [.comprehensiveAssessment])
    , ("一般不作为犯罪处理", [.generallyNotCrime])
    , ("可以不作为犯罪处理", [.mayNotTreatAsCrime])
    , ("应当依法从宽处理", [.mandatoryLeniency]) ]

private theorem faultDispositions_anchor :
    faultDispositions.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 4, "1"⟩ ∧
    faultDispositions.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 4, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 袭警解释第4条执法过错处理核验输入。 -/
@[legal_model] structure PoliceFaultFacts where
  fault : Option EnforcementFault
  lightViolenceAndLowHarm : Bool
  seriousConsequenceRequiringLiability : Bool
  deriving DecidableEq, Repr

/-- 袭警解释第4条：执法过错程度、袭击暴力程度与危害后果的处理阶梯。 -/
@[legal_model] def policeFaultLeniencyModel :
    LegalModel (PoliceFaultFacts → Option FaultDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 4, "2"⟩,
       "人民警察执法活动存在严重过错的，对行为人一般不作为犯罪处理。执法过错较大，袭击行为暴力程度较轻、危害不大的，可以不作为犯罪处理。袭击行为造成严重后果，确需追究刑事责任的，应当依法从宽处理。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 4, "1"⟩,
            "对于人民警察执法活动存在过错，在认定行为人暴力袭击行为是否构成袭警罪时，应当综合考虑行为人的暴力程度、危害后果及执法过错程度等因素，依法妥当处理。"⟩,
          .authoritativeInterpretation, "第4条第1款综合考量规则。"⟩ ]
     conclusion := "无执法过错不触发第4条；存在执法过错且袭击造成严重后果确需追究的，一律应当依法从宽处理；否则严重过错一般不作为犯罪处理，过错较大且暴力较轻、危害不大的可以不作为犯罪处理，其余执法过错情形综合考量依法妥当处理。"
     scopeNote := "暴力程度、危害后果与过错等级由外部认定。"
     externalFacts := ["执法过错程度、袭击暴力程度、危害大小及是否确需追究刑事责任。"] },
   fun f =>
     match f.fault with
     | none => none
     | some .seriousFault =>
         if f.seriousConsequenceRequiringLiability then some .mandatoryLeniency
         else some .generallyNotCrime
     | some .largeFault =>
         if f.seriousConsequenceRequiringLiability then some .mandatoryLeniency
         else if f.lightViolenceAndLowHarm then some .mayNotTreatAsCrime
         else some .comprehensiveAssessment
     | some .ordinaryFault =>
         if f.seriousConsequenceRequiringLiability then some .mandatoryLeniency
         else some .comprehensiveAssessment⟩

private theorem policeFaultLeniencyModel_anchor :
    policeFaultLeniencyModel.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 4, "2"⟩ ∧
    policeFaultLeniencyModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 4, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 4（执法过错从宽处理阶梯定理）：
1. 无执法过错时不触发第4条；
2. 任何执法过错下袭击造成严重后果确需追究刑事责任的，一律应当依法从宽处理；
3. 未造成严重后果时，严重过错一般不作为犯罪处理（与暴力程度无关），过错较大仅在暴力较轻、危害不大时可以不作为犯罪处理，一般过错仅综合考量。 -/
theorem police_enforcement_fault_leniency_ladder (light serious : Bool)
    (e : EnforcementFault) :
    policeFaultLeniencyModel.expected ⟨none, light, serious⟩ = none ∧
    policeFaultLeniencyModel.expected ⟨some e, light, true⟩ = some .mandatoryLeniency ∧
    policeFaultLeniencyModel.expected ⟨some .seriousFault, light, false⟩ =
      some .generallyNotCrime ∧
    policeFaultLeniencyModel.expected ⟨some .largeFault, true, false⟩ =
      some .mayNotTreatAsCrime ∧
    policeFaultLeniencyModel.expected ⟨some .largeFault, false, false⟩ =
      some .comprehensiveAssessment ∧
    policeFaultLeniencyModel.expected ⟨some .ordinaryFault, light, false⟩ =
      some .comprehensiveAssessment := by
  cases light <;> cases serious <;> cases e <;> decide

/-- 袭警解释第1条至第3条中被袭人民警察的伤情等级。 -/
@[legal_model, legal_non_action] inductive PoliceInjuryGrade where
  | minorWound
  | lightInjury
  | seriousInjury
  | death
  deriving DecidableEq, Repr

@[legal_model] def policeInjuryGrades : LegalModel (List PoliceInjuryGrade) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 2, "1"⟩,
       "暴力袭击正在依法执行职务的人民警察，具有下列情形之一，足以致人重伤或者死亡的，应当认定为刑法第二百七十七条第五款规定的“严重危及其人身安全”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 1, "1.1"⟩,
            "（一）实施撕咬、掌掴、踢打、抱摔、投掷物品等行为，造成轻微伤以上后果的；"⟩,
          .relatedProvision, "第1条第1款第1项轻微伤以上后果。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 3, "1.1"⟩,
            "（一）造成人民警察轻伤的；"⟩,
          .relatedProvision, "第3条第1项造成人民警察轻伤从重处罚。"⟩ ]
     conclusion := "区分轻微伤、轻伤、重伤与死亡四级伤情。"
     scopeNote := "伤情等级依法医鉴定外部认定；未致伤以 `none` 表示。" },
   [ .minorWound
   , .lightInjury
   , .seriousInjury
   , .death ]⟩

@[legal_model] def policeInjuryGradesMapping :
    LegalModel.EnumerationMapping policeInjuryGrades where
  entries :=
    [ ("轻微伤", [.minorWound])
    , ("轻伤", [.lightInjury])
    , ("重伤", [.seriousInjury])
    , ("死亡", [.death]) ]

private theorem policeInjuryGrades_anchor :
    policeInjuryGrades.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 2, "1"⟩ ∧
    policeInjuryGrades.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 1, "1.1"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 3, "1.1"⟩ ] := ⟨rfl, rfl⟩

/-- 袭警罪量刑、从重与转处核验输入。 -/
@[legal_model] structure PoliceAssaultSentencingFacts where
  violentAssault : Bool
  seriouslyEndangeringMeans : Bool
  injury : Option PoliceInjuryGrade
  officersAttacked : Nat
  gatheredOrIncitedMany : Bool
  dutyDisruptedSeriousConsequence : Bool
  deriving DecidableEq, Repr

/-- 袭警罪量刑输出：法定刑档、是否应当从重处罚、是否转依故意伤害罪或故意杀人罪等处罚较重的规定处理。 -/
@[legal_model] structure PoliceAssaultOutcome where
  band : Option PenaltyBand
  mandatoryHeavierPunishment : Bool
  heavierPersonalOffence : Bool
  deriving DecidableEq, Repr

/-- 刑法第277条第5款 × 袭警解释第2条、第3条、第9条：刑档、从重事由与重伤死亡转处模型。 -/
@[legal_model] def policeAssaultSentencingModel :
    LegalModel (PoliceAssaultSentencingFacts → PoliceAssaultOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 3, "1"⟩,
       "实施袭警犯罪，具有下列情形之一的，从重处罚："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 3, "1.1"⟩,
            "（一）造成人民警察轻伤的；"⟩,
          .relatedProvision, "第3条第1项轻伤从重。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 3, "1.2"⟩,
            "（二）致使人民警察不能正常执行职务，造成他人伤亡、犯罪嫌疑人脱逃、关键证据灭失或者公私财产重大损失等严重后果的；"⟩,
          .relatedProvision, "第3条第2项妨害执行职务造成严重后果从重。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 3, "1.3"⟩,
            "（三）纠集或者煽动多人袭警的；"⟩,
          .relatedProvision, "第3条第3项纠集或者煽动多人从重。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 3, "1.4"⟩,
            "（四）袭击人民警察二人以上的；"⟩,
          .relatedProvision, "第3条第4项袭击人民警察二人以上从重。"⟩
       , ⟨⟨⟨.pending "fashi_2025_1"
              "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
            "2025-01-18", 9, "1"⟩,
            "实施本解释规定的行为，同时构成袭警罪、妨害公务罪和故意杀人罪、故意伤害罪等犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第9条重伤、死亡结果转依处罚较重的规定。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩,
            "暴力袭击正在依法执行职务的人民警察的，处三年以下有期徒刑、拘役或者管制；使用枪支、管制刀具，或者以驾驶机动车撞击等手段，严重危及其人身安全的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "刑法第277条第5款两档法定刑。"⟩ ]
     conclusion := "未构成暴力袭击的不进入袭警罪量刑；造成重伤或死亡的转依处罚较重的故意伤害罪、故意杀人罪等规定处理；其余情形按是否严重危及人身安全处 [36, 84] 或 [0, 36] 个月，造成轻伤、袭击人民警察二人以上、纠集或煽动多人、致使不能正常执行职务造成严重后果之一的从重处罚。"
     scopeNote := "重伤、死亡转处以故意伤害罪致人重伤（三年以上十年以下）已高于袭警罪最高刑为前提；第3条第5项兜底情节不纳入自动判定。"
     assumptions := ["“二人以上”含本数，按被袭击人民警察人数整数计。"]
     externalFacts := ["暴力袭击认定、手段危险性、伤情鉴定、被袭击人数、纠集煽动及执行职务受阻后果。"] },
   fun f =>
     if f.violentAssault then
       match f.injury with
       | some .seriousInjury => ⟨none, false, true⟩
       | some .death => ⟨none, false, true⟩
       | _ =>
           ⟨if f.seriouslyEndangeringMeans then some ⟨36, 84, false, false, .noFine⟩
            else some ⟨0, 36, true, true, .noFine⟩,
            decide (f.injury = some .lightInjury) || decide (2 ≤ f.officersAttacked) ||
              f.gatheredOrIncitedMany || f.dutyDisruptedSeriousConsequence,
            false⟩
     else ⟨none, false, false⟩⟩

private theorem policeAssaultSentencingModel_anchor :
    policeAssaultSentencingModel.provision =
      ⟨.pending "fashi_2025_1"
         "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
       "2025-01-18", 3, "1"⟩ ∧
    policeAssaultSentencingModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 3, "1.1"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 3, "1.2"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 3, "1.3"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 3, "1.4"⟩
      , ⟨.pending "fashi_2025_1"
           "最高人民法院、最高人民检察院关于办理袭警刑事案件适用法律若干问题的解释",
         "2025-01-18", 9, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 277, "5"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 5（袭警罪伤情阶梯、从重事由与转处定理）：
1. 造成轻微伤的普通暴力袭击单人且无其他事由时处 `[0, 36]` 个月且不从重；
2. 造成轻伤的从重处罚；袭击人民警察 `1` 人不从重而 `2` 人即从重；纠集煽动多人或致使不能正常执行职务造成严重后果的从重；
3. 使用枪支、管制刀具或驾驶机动车撞击等严重危及人身安全的处 `[36, 84]` 个月；
4. 造成重伤或死亡的转依处罚较重的人身犯罪规定，不再返回袭警罪刑档；
5. 未构成暴力袭击的不进入袭警罪量刑。 -/
theorem police_assault_injury_and_aggravator_ladder (endanger g d : Bool)
    (inj : Option PoliceInjuryGrade) (n : Nat) :
    policeAssaultSentencingModel.expected ⟨true, false, some .minorWound, 1, false, false⟩ =
      ⟨some ⟨0, 36, true, true, .noFine⟩, false, false⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, false, none, 1, false, false⟩ =
      ⟨some ⟨0, 36, true, true, .noFine⟩, false, false⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, false, some .lightInjury, 1, false, false⟩ =
      ⟨some ⟨0, 36, true, true, .noFine⟩, true, false⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, false, some .minorWound, 2, false, false⟩ =
      ⟨some ⟨0, 36, true, true, .noFine⟩, true, false⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, false, some .minorWound, 1, true, false⟩ =
      ⟨some ⟨0, 36, true, true, .noFine⟩, true, false⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, false, some .minorWound, 1, false, true⟩ =
      ⟨some ⟨0, 36, true, true, .noFine⟩, true, false⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, true, some .minorWound, 1, false, false⟩ =
      ⟨some ⟨36, 84, false, false, .noFine⟩, false, false⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, endanger, some .seriousInjury, n, g, d⟩ =
      ⟨none, false, true⟩ ∧
    policeAssaultSentencingModel.expected ⟨true, endanger, some .death, n, g, d⟩ =
      ⟨none, false, true⟩ ∧
    policeAssaultSentencingModel.expected ⟨false, endanger, inj, n, g, d⟩ =
      ⟨none, false, false⟩ := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    rfl, rfl, rfl⟩

/-! ## 2. 第284条之一考试作弊三罪 × 法释〔2019〕13号 -/

/-- 法释〔2019〕13号第1条与第10条区分的考试类型。 -/
@[legal_model, legal_non_action] inductive ExamType where
  | collegeEntrance
  | postgraduateEntrance
  | selfStudyHigherEducation
  | civilServiceRecruitment
  | professionalQualification
  | otherStatutoryNationalExam
  | nonStatutoryExam
  deriving DecidableEq, Repr

@[legal_model] def examTypes : LegalModel (List ExamType) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 1, "1"⟩,
       "刑法第二百八十四条之一规定的“法律规定的国家考试”，仅限于全国人民代表大会及其常务委员会制定的法律所规定的考试。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 1, "2.1"⟩,
            "（一）普通高等学校招生考试、研究生招生考试、高等教育自学考试、成人高等学校招生考试等国家教育考试；"⟩,
          .relatedProvision, "第1条第2款第1项国家教育考试。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 1, "2.2"⟩,
            "（二）中央和地方公务员录用考试；"⟩,
          .relatedProvision, "第1条第2款第2项公务员录用考试。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 1, "2.3"⟩,
            "（三）国家统一法律职业资格考试、国家教师资格考试、注册会计师全国统一考试、会计专业技术资格考试、资产评估师资格考试、医师资格考试、执业药师职业资格考试、注册建筑师考试、建造师执业资格考试等专业技术资格考试；"⟩,
          .relatedProvision, "第1条第2款第3项专业技术资格考试。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 1, "2.4"⟩,
            "（四）其他依照法律由中央或者地方主管部门以及行业组织的国家考试。"⟩,
          .relatedProvision, "第1条第2款第4项其他依照法律组织的国家考试。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 10, "1"⟩,
            "在法律规定的国家考试以外的其他考试中，组织作弊，为他人组织作弊提供作弊器材或者其他帮助，或者非法出售、提供试题、答案，符合非法获取国家秘密罪、非法生产、销售窃听、窃照专用器材罪、非法使用窃听、窃照专用器材罪、非法利用信息网络罪、扰乱无线电通讯管理秩序罪等犯罪构成要件的，依法追究刑事责任。"⟩,
          .relatedProvision, "第10条法律规定的国家考试以外的其他考试。"⟩ ]
     conclusion := "区分普通高等学校招生考试、研究生招生考试、高等教育自学考试等其他国家教育考试、公务员录用考试、专业技术资格考试、其他依照法律组织的国家考试与法律规定的国家考试以外的其他考试七类。"
     scopeNote := "成人高等学校招生考试等其他国家教育考试并入 `selfStudyHigherEducation` 一类。" },
   [ .collegeEntrance
   , .postgraduateEntrance
   , .selfStudyHigherEducation
   , .civilServiceRecruitment
   , .professionalQualification
   , .otherStatutoryNationalExam
   , .nonStatutoryExam ]⟩

@[legal_model] def examTypesMapping :
    LegalModel.EnumerationMapping examTypes where
  entries :=
    [ ("普通高等学校招生考试", [.collegeEntrance])
    , ("研究生招生考试", [.postgraduateEntrance])
    , ("高等教育自学考试", [.selfStudyHigherEducation])
    , ("公务员录用考试", [.civilServiceRecruitment])
    , ("专业技术资格考试", [.professionalQualification])
    , ("行业组织的国家考试", [.otherStatutoryNationalExam])
    , ("以外的其他考试", [.nonStatutoryExam]) ]

private theorem examTypes_anchor :
    examTypes.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 1, "1"⟩ ∧
    examTypes.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 1, "2.1"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 1, "2.2"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 1, "2.3"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 1, "2.4"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 10, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 法释〔2019〕13号第1条：“法律规定的国家考试”严格门槛（含第3款特殊类型招生、特殊技能测试与面试）。 -/
@[legal_model] def statutoryExamGateModel : LegalModel (ExamType → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 1, "1"⟩,
       "刑法第二百八十四条之一规定的“法律规定的国家考试”，仅限于全国人民代表大会及其常务委员会制定的法律所规定的考试。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 1, "3"⟩,
            "前款规定的考试涉及的特殊类型招生、特殊技能测试、面试等考试，属于“法律规定的国家考试”。"⟩,
          .relatedProvision, "第1条第3款特殊类型招生、特殊技能测试与面试同属国家考试。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 10, "1"⟩,
            "在法律规定的国家考试以外的其他考试中，组织作弊，为他人组织作弊提供作弊器材或者其他帮助，或者非法出售、提供试题、答案，符合非法获取国家秘密罪、非法生产、销售窃听、窃照专用器材罪、非法使用窃听、窃照专用器材罪、非法利用信息网络罪、扰乱无线电通讯管理秩序罪等犯罪构成要件的，依法追究刑事责任。"⟩,
          .relatedProvision, "第10条其他考试不适用刑法第284条之一。"⟩ ]
     conclusion := "仅全国人民代表大会及其常务委员会制定的法律所规定的考试（含其特殊类型招生、特殊技能测试与面试）属于“法律规定的国家考试”。"
     scopeNote := "考试是否由法律规定由外部认定后归入相应类别。" },
   fun e =>
     match e with
     | .nonStatutoryExam => false
     | _ => true⟩

private theorem statutoryExamGateModel_anchor :
    statutoryExamGateModel.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 1, "1"⟩ ∧
    statutoryExamGateModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 1, "3"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 10, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 法释〔2019〕13号第2条第1项与第5条第1项共同列举的高考、研考与公务员录用考试三类高利害考试。 -/
@[legal_model] def highStakesExamModel : LegalModel (ExamType → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 2, "1.1"⟩,
       "（一）在普通高等学校招生考试、研究生招生考试、公务员录用考试中组织考试作弊的；"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 5, "1.1"⟩,
            "（一）非法出售或者提供普通高等学校招生考试、研究生招生考试、公务员录用考试的试题、答案的；"⟩,
          .relatedProvision, "第5条第1项同一三类考试清单。"⟩ ]
     conclusion := "普通高等学校招生考试、研究生招生考试与公务员录用考试三类考试中组织作弊或出售、提供试题答案的，本身即属“情节严重”。"
     scopeNote := "高等教育自学考试、专业技术资格考试等不在本项清单内。" },
   fun e =>
     match e with
     | .collegeEntrance => true
     | .postgraduateEntrance => true
     | .civilServiceRecruitment => true
     | _ => false⟩

private theorem highStakesExamModel_anchor :
    highStakesExamModel.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 2, "1.1"⟩ ∧
    highStakesExamModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 5, "1.1"⟩ ] := ⟨rfl, rfl⟩

/-- 刑法第284条之一第1款至第4款规定的五类考试作弊行为。 -/
@[legal_model, legal_non_action] inductive ExamCheatingConduct where
  | organizingCheating
  | providingCheatingEquipment
  | sellingQuestionsAnswers
  | substituteTaker
  | arrangingSubstitute
  deriving DecidableEq, Repr

@[legal_model] def examCheatingConducts : LegalModel (List ExamCheatingConduct) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "1"⟩,
       "在法律规定的国家考试中，组织作弊的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "2"⟩,
            "为他人实施前款犯罪提供作弊器材或者其他帮助的，依照前款的规定处罚。"⟩,
          .relatedProvision, "第284条之一第2款提供作弊器材或者其他帮助。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "3"⟩,
            "为实施考试作弊行为，向他人非法出售或者提供第一款规定的考试的试题、答案的，依照第一款的规定处罚。"⟩,
          .relatedProvision, "第284条之一第3款非法出售、提供试题、答案。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "4"⟩,
            "代替他人或者让他人代替自己参加第一款规定的考试的，处拘役或者管制，并处或者单处罚金。"⟩,
          .relatedProvision, "第284条之一第4款代替考试的双向主体。"⟩ ]
     conclusion := "区分组织作弊、提供作弊器材或者其他帮助、非法出售或者提供试题答案、代替他人参加考试与让他人代替自己参加考试五类行为。"
     scopeNote := "代替考试罪同时涵盖替考人与被替考人。" },
   [ .organizingCheating
   , .providingCheatingEquipment
   , .sellingQuestionsAnswers
   , .substituteTaker
   , .arrangingSubstitute ]⟩

@[legal_model] def examCheatingConductsMapping :
    LegalModel.EnumerationMapping examCheatingConducts where
  entries :=
    [ ("组织作弊", [.organizingCheating])
    , ("提供作弊器材", [.providingCheatingEquipment])
    , ("试题、答案", [.sellingQuestionsAnswers])
    , ("代替他人", [.substituteTaker])
    , ("让他人代替自己", [.arrangingSubstitute]) ]

private theorem examCheatingConducts_anchor :
    examCheatingConducts.provision =
      ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "1"⟩ ∧
    examCheatingConducts.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "4"⟩ ] := ⟨rfl, rfl⟩

/-- 刑法第284条之一量刑核验输入：考试类型、行为类型与“情节严重”（由第2条、第5条模型或外部认定）。 -/
@[legal_model] structure ExamCheatingCase where
  exam : ExamType
  conduct : ExamCheatingConduct
  seriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 刑法第284条之一第1款至第4款法定刑模型：非法律规定的国家考试一律不适用；第1—3款 `[0, 36]` 个月有期徒刑或者拘役
（不含管制）并处或者单处罚金、情节严重 `[36, 84]` 个月并处罚金；第4款代替考试罪仅处拘役或者管制并处或者单处罚金。 -/
@[legal_model] def art284_1PenaltyModel :
    LegalModel (ExamCheatingCase → Option PenaltyBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "4"⟩,
       "代替他人或者让他人代替自己参加第一款规定的考试的，处拘役或者管制，并处或者单处罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "1"⟩,
            "在法律规定的国家考试中，组织作弊的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩,
          .relatedProvision, "第284条之一第1款两档法定刑。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "2"⟩,
            "为他人实施前款犯罪提供作弊器材或者其他帮助的，依照前款的规定处罚。"⟩,
          .relatedProvision, "第284条之一第2款依照第1款处罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "3"⟩,
            "为实施考试作弊行为，向他人非法出售或者提供第一款规定的考试的试题、答案的，依照第一款的规定处罚。"⟩,
          .relatedProvision, "第284条之一第3款依照第1款处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 7, "1"⟩,
            "代替他人或者让他人代替自己参加法律规定的国家考试的，应当依照刑法第二百八十四条之一第四款的规定，以代替考试罪定罪处罚。"⟩,
          .authoritativeInterpretation, "法释〔2019〕13号第7条第1款替考双方均以代替考试罪定罪。"⟩ ]
     conclusion := "考试须属法律规定的国家考试；代替他人或让他人代替自己参加考试的，处拘役或者管制并处或者单处罚金，不设有期徒刑；组织作弊、提供作弊器材或帮助、出售或提供试题答案的，情节严重已否定时处 [0, 36] 个月有期徒刑或者拘役并处或者单处罚金，情节严重确证时处 [36, 84] 个月有期徒刑并处罚金，情节严重未定时不返回刑档。"
     scopeNote := "拘役、管制的具体期限依刑法总则规定，不在本模型内展开。"
     assumptions := ["1 年 = 12 个月：3 年 = 36 个月，7 年 = 84 个月。"]
     externalFacts := ["考试的法律依据、行为类型及“情节严重”认定。"] },
   fun c =>
     if statutoryExamGateModel.expected c.exam then
       match c.conduct with
       | .substituteTaker => some ⟨0, 0, true, true, .optionalOrStandaloneFine⟩
       | .arrangingSubstitute => some ⟨0, 0, true, true, .optionalOrStandaloneFine⟩
       | _ =>
           match c.seriousCircumstances with
           | .established => some ⟨36, 84, false, false, .mandatoryFine⟩
           | .negated => some ⟨0, 36, true, false, .optionalOrStandaloneFine⟩
           | .undetermined => none
     else none⟩

private theorem art284_1PenaltyModel_anchor :
    art284_1PenaltyModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "4"⟩ ∧
    art284_1PenaltyModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 284 1), "3"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 7, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 6（“法律规定的国家考试”严格门槛定理）：
1. 法律规定的国家考试以外的其他考试中，任何作弊行为、任何情节均不适用刑法第284条之一；
2. 其余六类考试均属法律规定的国家考试，其中仅高考、研考与公务员录用考试属第2条第1项、第5条第1项的高利害考试。 -/
theorem non_statutory_exam_never_art284_1
    (conduct : ExamCheatingConduct) (s : FactStatus) (e : ExamType) :
    art284_1PenaltyModel.expected ⟨.nonStatutoryExam, conduct, s⟩ = none ∧
    (statutoryExamGateModel.expected e = true ↔ e ≠ .nonStatutoryExam) ∧
    (highStakesExamModel.expected e = true ↔
      e = .collegeEntrance ∨ e = .postgraduateEntrance ∨ e = .civilServiceRecruitment) ∧
    (highStakesExamModel.expected e = true → statutoryExamGateModel.expected e = true) := by
  refine ⟨rfl, ?_, ?_, ?_⟩ <;> cases e <;> decide

/-- 定理 7（代替考试罪零有期徒刑结构不对称定理）：在任一法律规定的国家考试中，
1. 替考人与被替考人适用同一刑档：不设有期徒刑（`capMonths = 0`），仅拘役或者管制并处或者单处罚金，且与情节严重与否无关；
2. 组织作弊、提供作弊器材或帮助、出售或提供试题答案的基本档为 `[0, 36]` 个月有期徒刑或者拘役（不含管制）并处或者单处罚金，情节严重档为 `[36, 84]` 个月并处罚金；
3. 前三款行为情节严重未定时不返回刑档。 -/
theorem substitute_exam_zero_imprisonment_asymmetry (e : ExamType) (s : FactStatus)
    (h : e ≠ .nonStatutoryExam) :
    art284_1PenaltyModel.expected ⟨e, .substituteTaker, s⟩ =
      some ⟨0, 0, true, true, .optionalOrStandaloneFine⟩ ∧
    art284_1PenaltyModel.expected ⟨e, .arrangingSubstitute, s⟩ =
      some ⟨0, 0, true, true, .optionalOrStandaloneFine⟩ ∧
    art284_1PenaltyModel.expected ⟨e, .organizingCheating, .negated⟩ =
      some ⟨0, 36, true, false, .optionalOrStandaloneFine⟩ ∧
    art284_1PenaltyModel.expected ⟨e, .organizingCheating, .established⟩ =
      some ⟨36, 84, false, false, .mandatoryFine⟩ ∧
    art284_1PenaltyModel.expected ⟨e, .providingCheatingEquipment, .established⟩ =
      some ⟨36, 84, false, false, .mandatoryFine⟩ ∧
    art284_1PenaltyModel.expected ⟨e, .sellingQuestionsAnswers, .negated⟩ =
      some ⟨0, 36, true, false, .optionalOrStandaloneFine⟩ ∧
    art284_1PenaltyModel.expected ⟨e, .sellingQuestionsAnswers, .undetermined⟩ = none := by
  revert h
  cases e <;> cases s <;> decide

/-- 法释〔2019〕13号第2条组织考试作弊“情节严重”核验输入（人次、件数按整数计，违法所得以分计）。 -/
@[legal_model] structure OrganizingSeriousFacts where
  exam : ExamType
  examPostponedOrCancelled : Bool
  byExamStaff : Bool
  crossProvincial : Bool
  repeatedOrganizing : Bool
  cheatingHeadcount : Nat
  equipmentPieces : Nat
  illegalGainFen : Nat
  otherSerious : Bool
  deriving DecidableEq, Repr

/-- 法释〔2019〕13号第2条：组织考试作弊“情节严重”九项事由（三十人次、五十件、三十万元）。 -/
@[legal_model] def art2OrganizingSeriousModel :
    LegalModel (OrganizingSeriousFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 2, "1"⟩,
       "在法律规定的国家考试中，组织作弊，具有下列情形之一的，应当认定为刑法第二百八十四条之一第一款规定的“情节严重”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 2, "1.2"⟩,
            "（二）导致考试推迟、取消或者启用备用试题的；"⟩,
          .relatedProvision, "第2条第2项考试推迟、取消或启用备用试题。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 2, "1.3"⟩,
            "（三）考试工作人员组织考试作弊的；"⟩,
          .relatedProvision, "第2条第3项考试工作人员组织作弊。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 2, "1.4"⟩,
            "（四）组织考生跨省、自治区、直辖市作弊的；"⟩,
          .relatedProvision, "第2条第4项跨省组织作弊。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 2, "1.5"⟩,
            "（五）多次组织考试作弊的；"⟩,
          .relatedProvision, "第2条第5项多次组织作弊。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 2, "1.6"⟩,
            "（六）组织三十人次以上作弊的；"⟩,
          .relatedProvision, "第2条第6项三十人次。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 2, "1.7"⟩,
            "（七）提供作弊器材五十件以上的；"⟩,
          .relatedProvision, "第2条第7项作弊器材五十件。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 2, "1.8"⟩,
            "（八）违法所得三十万元以上的；"⟩,
          .relatedProvision, "第2条第8项违法所得三十万元。"⟩ ]
     conclusion := "高考、研考或公务员录用考试中组织作弊，导致考试推迟取消或启用备用试题，考试工作人员组织，跨省组织，多次组织，组织三十人次以上，提供作弊器材五十件以上，违法所得三十万元（30_000_000 分）以上或其他情节严重之一的，属“情节严重”。"
     scopeNote := "第1项高利害考试清单由 `highStakesExamModel` 提供。"
     assumptions := ["三十万元 = 30_000_000 分；“以上”含本数。"]
     externalFacts := ["考试类别、作弊人次、器材件数、违法所得及其他情节。"] },
   fun f =>
     highStakesExamModel.expected f.exam || f.examPostponedOrCancelled || f.byExamStaff ||
       f.crossProvincial || f.repeatedOrganizing || decide (30 ≤ f.cheatingHeadcount) ||
       decide (50 ≤ f.equipmentPieces) || decide (30_000_000 ≤ f.illegalGainFen) ||
       f.otherSerious⟩

private theorem art2OrganizingSeriousModel_anchor :
    art2OrganizingSeriousModel.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 2, "1"⟩ ∧
    art2OrganizingSeriousModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 2, "1.2"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 2, "1.3"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 2, "1.4"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 2, "1.5"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 2, "1.6"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 2, "1.7"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 2, "1.8"⟩ ] := ⟨rfl, rfl⟩

/-- 法释〔2019〕13号第5条、第6条非法出售、提供试题、答案“情节严重”核验输入（含第6条试题不完整或答案不一致标记）。 -/
@[legal_model] structure QuestionSellingFacts where
  exam : ExamType
  examPostponedOrCancelled : Bool
  byExamStaff : Bool
  repeatedSelling : Bool
  recipientHeadcount : Nat
  illegalGainFen : Nat
  otherSerious : Bool
  questionsIncompleteOrAnswersInexact : Bool
  deriving DecidableEq, Repr

/-- 法释〔2019〕13号第5条：非法出售、提供试题、答案“情节严重”七项事由（三十人次、三十万元），第6条试题不完整不影响认定。 -/
@[legal_model] def art5SellingSeriousModel :
    LegalModel (QuestionSellingFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 5, "1"⟩,
       "为实施考试作弊行为，非法出售或者提供法律规定的国家考试的试题、答案，具有下列情形之一的，应当认定为刑法 第二百八十四条之一第三款规定的“情节严重”："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 5, "1.5"⟩,
            "（五）向三十人次以上非法出售或者提供试题、答案的；"⟩,
          .relatedProvision, "第5条第5项三十人次。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 5, "1.6"⟩,
            "（六）违法所得三十万元以上的；"⟩,
          .relatedProvision, "第5条第6项违法所得三十万元。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 6, "1"⟩,
            "为实施考试作弊行为，向他人非法出售或者提供法律规定的国家考试的试题、答案，试题不完整或者答案与标准答案不完全一致的，不影响非法出售、提供试题、答案罪的认定。"⟩,
          .relatedProvision, "第6条试题不完整或答案不一致不影响认定。"⟩ ]
     conclusion := "高考、研考或公务员录用考试试题答案，导致考试推迟取消或启用备用试题，考试工作人员出售提供，多次出售提供，向三十人次以上出售提供，违法所得三十万元以上或其他情节严重之一的，属“情节严重”；试题是否完整、答案是否与标准答案一致不影响认定。"
     scopeNote := "第5条不含第2条的跨省组织与作弊器材件数事由。"
     assumptions := ["三十万元 = 30_000_000 分；“以上”含本数。"]
     externalFacts := ["考试类别、出售提供人次、违法所得及其他情节。"] },
   fun g =>
     highStakesExamModel.expected g.exam || g.examPostponedOrCancelled || g.byExamStaff ||
       g.repeatedSelling || decide (30 ≤ g.recipientHeadcount) ||
       decide (30_000_000 ≤ g.illegalGainFen) || g.otherSerious⟩

private theorem art5SellingSeriousModel_anchor :
    art5SellingSeriousModel.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 5, "1"⟩ ∧
    art5SellingSeriousModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 5, "1.5"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 5, "1.6"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 6, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 8（组织作弊与出售试题答案“情节严重”事由的充要刻画与门槛差异定理）：
1. 第2条“情节严重”当且仅当九项事由之一成立（`30` 人次、`50` 件、`30_000_000` 分均含本数）；
2. 第5条“情节严重”当且仅当七项事由之一成立，试题不完整或答案不一致不影响认定；
3. 边界：`29` 人次、`49` 件、`29_999_999` 分均不足，`30` 人次、`50` 件、`30_000_000` 分各自单独即足；
4. 跨省组织与作弊器材五十件仅为第2条事由，第5条无对应事由；高利害考试对两条均单独成立。 -/
theorem art2_vs_art5_serious_circumstance_thresholds
    (f : OrganizingSeriousFacts) (g : QuestionSellingFacts) (b : Bool) :
    (art2OrganizingSeriousModel.expected f = true ↔
      highStakesExamModel.expected f.exam = true ∨ f.examPostponedOrCancelled = true ∨
      f.byExamStaff = true ∨ f.crossProvincial = true ∨ f.repeatedOrganizing = true ∨
      30 ≤ f.cheatingHeadcount ∨ 50 ≤ f.equipmentPieces ∨ 30_000_000 ≤ f.illegalGainFen ∨
      f.otherSerious = true) ∧
    (art5SellingSeriousModel.expected g = true ↔
      highStakesExamModel.expected g.exam = true ∨ g.examPostponedOrCancelled = true ∨
      g.byExamStaff = true ∨ g.repeatedSelling = true ∨ 30 ≤ g.recipientHeadcount ∨
      30_000_000 ≤ g.illegalGainFen ∨ g.otherSerious = true) ∧
    art5SellingSeriousModel.expected { g with questionsIncompleteOrAnswersInexact := b } =
      art5SellingSeriousModel.expected g ∧
    art2OrganizingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, false, 29, 49, 29_999_999, false⟩ = false ∧
    art2OrganizingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, false, 30, 0, 0, false⟩ = true ∧
    art2OrganizingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, false, 0, 50, 0, false⟩ = true ∧
    art2OrganizingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, false, 0, 0, 30_000_000, false⟩ = true ∧
    art2OrganizingSeriousModel.expected
      ⟨.professionalQualification, false, false, true, false, 0, 0, 0, false⟩ = true ∧
    art2OrganizingSeriousModel.expected
      ⟨.collegeEntrance, false, false, false, false, 0, 0, 0, false⟩ = true ∧
    art5SellingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, 29, 29_999_999, false, b⟩ = false ∧
    art5SellingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, 30, 0, false, b⟩ = true ∧
    art5SellingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, 0, 30_000_000, false, b⟩ = true ∧
    art5SellingSeriousModel.expected
      ⟨.civilServiceRecruitment, false, false, false, 0, 0, false, b⟩ = true := by
  refine ⟨?_, ?_, rfl, by decide, by decide, by decide, by decide, by decide, by decide,
    ?_, ?_, ?_, ?_⟩
  · simp [art2OrganizingSeriousModel, Bool.or_eq_true, decide_eq_true_eq, or_assoc]
  · simp [art5SellingSeriousModel, Bool.or_eq_true, decide_eq_true_eq, or_assoc]
  all_goals cases b <;> decide

/-- 法释〔2019〕13号第4条组织考试作弊既遂核验输入。 -/
@[legal_model] structure CheatingCompletionFacts where
  seizedBeforeExamStart : Bool
  questionsOrAnswersObtained : FactStatus
  otherSeriousDisruption : FactStatus
  cheatingImplementedDuringExam : FactStatus
  deriving DecidableEq, Repr

/-- 法释〔2019〕13号第4条：考试开始前被查获但已非法获取试题答案或具有其他严重扰乱考试秩序情形的，认定组织考试作弊罪既遂。 -/
@[legal_model] def art4CompletionModel :
    LegalModel (CheatingCompletionFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 4, "1"⟩,
       "组织考试作弊，在考试开始之前被查获,但已经非法获取考试试题、答案或者具有其他严重扰乱考试秩序情形的，应当认定为组织考试作弊罪既遂。"⟩
     methods := [.literal]
     conclusion := "考试开始前被查获的，以已非法获取试题答案或具有其他严重扰乱考试秩序情形之一认定既遂；未在考试开始前被查获的，依考试中作弊是否已实施认定。"
     scopeNote := "考试开始后既遂与否的一般标准由外部认定提供。"
     externalFacts := ["查获时点、试题答案获取情况及其他扰乱考试秩序情形。"] },
   fun f =>
     if f.seizedBeforeExamStart then
       f.questionsOrAnswersObtained.or f.otherSeriousDisruption
     else f.cheatingImplementedDuringExam⟩

private theorem art4CompletionModel_anchor :
    art4CompletionModel.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 4, "1"⟩ ∧
    art4CompletionModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 法释〔2019〕13号第9条至第11条规定的罪数处理路径。 -/
@[legal_model, legal_non_action] inductive ExamConcurrenceRoute where
  | cumulativePunishment
  | heavierOffence
  | otherOffenceLiability
  deriving DecidableEq, Repr

@[legal_model] def examConcurrenceRoutes : LegalModel (List ExamConcurrenceRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 9, "1"⟩,
       "以窃取、刺探、收买方法非法获取法律规定的国家考试的试题、答案，又组织考试作弊或者非法出售、提供试题、答案，分别符合刑法第二百八十二条和刑法第二百八十四条之一规定的，以非法获取国家秘密罪和组织考试作弊罪或者非法出售、提供试题、答案罪数罪并罚。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 11, "1"⟩,
            "设立用于实施考试作弊的网站、通讯群组或者发布有关考试作弊的信息，情节严重的，应当依照刑法第二百八十七条之一的规定，以非法利用信息网络罪定罪处罚；同时构成组织考试作弊罪、非法出售、提供试题、答案罪、非法获取国家秘密罪等其他犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第11条非法利用信息网络罪与考试作弊犯罪择一重罪。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 10, "1"⟩,
            "在法律规定的国家考试以外的其他考试中，组织作弊，为他人组织作弊提供作弊器材或者其他帮助，或者非法出售、提供试题、答案，符合非法获取国家秘密罪、非法生产、销售窃听、窃照专用器材罪、非法使用窃听、窃照专用器材罪、非法利用信息网络罪、扰乱无线电通讯管理秩序罪等犯罪构成要件的，依法追究刑事责任。"⟩,
          .relatedProvision, "第10条其他考试依其他罪名追究。"⟩ ]
     conclusion := "区分数罪并罚、依照处罚较重的规定定罪处罚与依其他罪名依法追究刑事责任三条路径。"
     scopeNote := "不进入任何路径的以 `none` 表示。" },
   [ .cumulativePunishment
   , .heavierOffence
   , .otherOffenceLiability ]⟩

@[legal_model] def examConcurrenceRoutesMapping :
    LegalModel.EnumerationMapping examConcurrenceRoutes where
  entries :=
    [ ("数罪并罚", [.cumulativePunishment])
    , ("依照处罚较重的规定定罪处罚", [.heavierOffence])
    , ("依法追究刑事责任", [.otherOffenceLiability]) ]

private theorem examConcurrenceRoutes_anchor :
    examConcurrenceRoutes.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 9, "1"⟩ ∧
    examConcurrenceRoutes.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 11, "1"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 10, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 法释〔2019〕13号第9条至第11条罪数核验输入。 -/
@[legal_model] structure ExamConcurrenceFacts where
  exam : ExamType
  secretsObtainedByTheftSpyingOrBribery : Bool
  thenOrganizedOrSold : Bool
  cheatingNetworkSetUp : Bool
  meetsOtherOffenceElements : Bool
  deriving DecidableEq, Repr

/-- 法释〔2019〕13号第9条（数罪并罚）、第11条（择一重罪）与第10条（其他考试依其他罪名）罪数路径模型。 -/
@[legal_model] def examConcurrenceModel :
    LegalModel (ExamConcurrenceFacts → Option ExamConcurrenceRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 11, "1"⟩,
       "设立用于实施考试作弊的网站、通讯群组或者发布有关考试作弊的信息，情节严重的，应当依照刑法第二百八十七条之一的规定，以非法利用信息网络罪定罪处罚；同时构成组织考试作弊罪、非法出售、提供试题、答案罪、非法获取国家秘密罪等其他犯罪的，依照处罚较重的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 9, "1"⟩,
            "以窃取、刺探、收买方法非法获取法律规定的国家考试的试题、答案，又组织考试作弊或者非法出售、提供试题、答案，分别符合刑法第二百八十二条和刑法第二百八十四条之一规定的，以非法获取国家秘密罪和组织考试作弊罪或者非法出售、提供试题、答案罪数罪并罚。"⟩,
          .relatedProvision, "第9条非法获取国家秘密罪与考试作弊犯罪数罪并罚。"⟩
       , ⟨⟨⟨.pending "fashi_2019_13"
              "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
            "2019-09-04", 10, "1"⟩,
            "在法律规定的国家考试以外的其他考试中，组织作弊，为他人组织作弊提供作弊器材或者其他帮助，或者非法出售、提供试题、答案，符合非法获取国家秘密罪、非法生产、销售窃听、窃照专用器材罪、非法使用窃听、窃照专用器材罪、非法利用信息网络罪、扰乱无线电通讯管理秩序罪等犯罪构成要件的，依法追究刑事责任。"⟩,
          .relatedProvision, "第10条其他考试依其他罪名追究。"⟩ ]
     conclusion := "法律规定的国家考试中，以窃取、刺探、收买方法获取试题答案后又组织作弊或出售提供的数罪并罚；设立作弊网站、通讯群组后又组织作弊或出售提供的择一重罪；其他考试中仅在符合其他罪名构成要件时依法追究刑事责任。"
     scopeNote := "各罪构成要件由外部认定；本模型只裁断罪数路径。"
     externalFacts := ["获取试题答案的方法、后续组织或出售行为、作弊网站群组设立及其他罪名构成要件。"] },
   fun f =>
     if statutoryExamGateModel.expected f.exam then
       if f.secretsObtainedByTheftSpyingOrBribery && f.thenOrganizedOrSold then
         some .cumulativePunishment
       else if f.cheatingNetworkSetUp && f.thenOrganizedOrSold then some .heavierOffence
       else none
     else if f.meetsOtherOffenceElements then some .otherOffenceLiability
     else none⟩

private theorem examConcurrenceModel_anchor :
    examConcurrenceModel.provision =
      ⟨.pending "fashi_2019_13"
         "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
       "2019-09-04", 11, "1"⟩ ∧
    examConcurrenceModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 9, "1"⟩
      , ⟨.pending "fashi_2019_13"
           "最高人民法院、最高人民检察院关于办理组织考试作弊等刑事案件适用法律若干问题的解释",
         "2019-09-04", 10, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 9（考试作弊既遂提前与罪数三分定理）：
1. 考试开始前被查获的，已获取试题答案或有其他严重扰乱考试秩序情形之一确证即既遂，两者均否定时不既遂；
2. 法律规定的国家考试中，窃取、刺探、收买获取试题答案又组织作弊或出售的数罪并罚，设立作弊网站群组又组织或出售的择一重罪，且前者优先；
3. 其他考试中永不数罪并罚或择一重罪适用第284条之一，仅在符合其他罪名构成要件时依法追究刑事责任。 -/
theorem exam_cheating_completion_and_concurrence_routing
    (q o i : FactStatus) (net other : Bool) (e : ExamType) (h : e ≠ .nonStatutoryExam) :
    art4CompletionModel.expected ⟨true, .established, o, i⟩ = .established ∧
    art4CompletionModel.expected ⟨true, q, .established, i⟩ = .established ∧
    art4CompletionModel.expected ⟨true, .negated, .negated, i⟩ = .negated ∧
    art4CompletionModel.expected ⟨false, q, o, i⟩ = i ∧
    examConcurrenceModel.expected ⟨e, true, true, net, other⟩ = some .cumulativePunishment ∧
    examConcurrenceModel.expected ⟨e, false, true, true, other⟩ = some .heavierOffence ∧
    examConcurrenceModel.expected ⟨e, true, false, net, other⟩ = none ∧
    examConcurrenceModel.expected ⟨.nonStatutoryExam, true, true, net, true⟩ =
      some .otherOffenceLiability ∧
    examConcurrenceModel.expected ⟨.nonStatutoryExam, true, true, net, false⟩ = none := by
  refine ⟨?_, ?_, rfl, rfl, ?_, ?_, ?_, ?_, ?_⟩
  · cases o <;> rfl
  · cases q <;> rfl
  all_goals (revert h; cases e <;> cases net <;> cases other <;> decide)

/-! ## 3. 高空抛物、聚众斗殴、寻衅滋事与赌博 -/

/-- 刑法第291条之二高空抛物罪核验输入：是否从建筑物或者其他高空抛掷物品、情节严重、同时构成的其他犯罪的法定最高有期徒刑（整月，无则 `none`）。 -/
@[legal_model] structure HighAltitudeThrowingFacts where
  thrownFromBuildingOrHeight : Bool
  seriousCircumstances : FactStatus
  otherOffenceCapMonths : Option Nat
  deriving DecidableEq, Repr

/-- 刑法第291条之二：情节严重的高空抛物处 `[0, 12]` 个月有期徒刑、拘役或者管制并处或者单处罚金；同时构成法定最高刑更重的其他犯罪的，依照处罚较重的规定（本罪退让，返回 `none`）。 -/
@[legal_model] def art291_2HighAltitudeModel :
    LegalModel (HighAltitudeThrowingFacts → Option PenaltyBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 291 2), "1"⟩,
       "从建筑物或者其他高空抛掷物品，情节严重的，处一年以下有期徒刑、拘役或者管制，并处或者单处罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 291 2), "2"⟩,
            "有前款行为，同时构成其他犯罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第291条之二第2款与其他犯罪择一重罪。"⟩ ]
     conclusion := "从建筑物或其他高空抛掷物品且情节严重确证的，未同时构成其他犯罪或其他犯罪最高刑不超过 12 个月时处 [0, 12] 个月有期徒刑、拘役或者管制并处或者单处罚金；同时构成最高刑超过 12 个月的其他犯罪（如以危险方法危害公共安全罪、故意伤害罪、故意杀人罪）时依照处罚较重的规定处理。"
     scopeNote := "以法定最高有期徒刑整月比较“处罚较重”，最高刑为无期徒刑或死刑的罪名以足够大的月数输入。"
     assumptions := ["1 年 = 12 个月。"]
     externalFacts := ["抛掷行为、情节严重及同时构成的其他犯罪及其法定最高刑。"] },
   fun f =>
     if f.thrownFromBuildingOrHeight = true ∧ f.seriousCircumstances = .established then
       match f.otherOffenceCapMonths with
       | some cap => if 12 < cap then none else some ⟨0, 12, true, true, .optionalOrStandaloneFine⟩
       | none => some ⟨0, 12, true, true, .optionalOrStandaloneFine⟩
     else none⟩

private theorem art291_2HighAltitudeModel_anchor :
    art291_2HighAltitudeModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", (.inserted 291 2), "1"⟩ ∧
    art291_2HighAltitudeModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", (.inserted 291 2), "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 10（高空抛物罪 `[0, 12]` 个月刑档与较重罪名竞合边界定理）：
1. 情节严重的高空抛物且未同时构成其他犯罪时，处 `[0, 12]` 个月有期徒刑、拘役或者管制，并处或者单处罚金；
2. 同时构成的其他犯罪最高刑恰为 `12` 个月时本罪仍适用，最高刑 `13` 个月以上（如故意伤害罪 `36` 个月、以危险方法危害公共安全罪 `120` 个月）时本罪退让；
3. 情节严重未确证或未实施高空抛掷的，不返回刑档。 -/
theorem high_altitude_throwing_heavier_offence_competition (s : FactStatus) (o : Option Nat) :
    art291_2HighAltitudeModel.expected ⟨true, .established, none⟩ =
      some ⟨0, 12, true, true, .optionalOrStandaloneFine⟩ ∧
    art291_2HighAltitudeModel.expected ⟨true, .established, some 12⟩ =
      some ⟨0, 12, true, true, .optionalOrStandaloneFine⟩ ∧
    art291_2HighAltitudeModel.expected ⟨true, .established, some 13⟩ = none ∧
    art291_2HighAltitudeModel.expected ⟨true, .established, some 36⟩ = none ∧
    art291_2HighAltitudeModel.expected ⟨true, .established, some 120⟩ = none ∧
    art291_2HighAltitudeModel.expected ⟨true, .negated, o⟩ = none ∧
    art291_2HighAltitudeModel.expected ⟨true, .undetermined, o⟩ = none ∧
    art291_2HighAltitudeModel.expected ⟨false, s, o⟩ = none := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, ?_, ?_, ?_⟩
  · simp [art291_2HighAltitudeModel]
  · simp [art291_2HighAltitudeModel]
  · simp [art291_2HighAltitudeModel]

/-- 刑法第292条第1款规定的聚众斗殴可罚主体。 -/
@[legal_model, legal_non_action] inductive AffrayRole where
  | ringleader
  | activeParticipant
  deriving DecidableEq, Repr

@[legal_model] def affrayRoles : LegalModel (List AffrayRole) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 292, "1"⟩,
       "聚众斗殴的，对首要分子和其他积极参加的，处三年以下有期徒刑、拘役或者管制；有下列情形之一的，对首要分子和其他积极参加的，处三年以上十年以下有期徒刑："⟩
     methods := [.literal]
     conclusion := "聚众斗殴罪仅处罚首要分子和其他积极参加的人员。"
     scopeNote := "一般参加者以 `none` 表示，不属本罪处罚对象。" },
   [ .ringleader
   , .activeParticipant ]⟩

@[legal_model] def affrayRolesMapping :
    LegalModel.EnumerationMapping affrayRoles where
  entries :=
    [ ("首要分子", [.ringleader])
    , ("其他积极参加的", [.activeParticipant]) ]

private theorem affrayRoles_anchor :
    affrayRoles.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 292, "1"⟩ ∧
    affrayRoles.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 刑法第292条聚众斗殴核验输入：参与角色（一般参加者为 `none`）、第1款四项加重情形与是否致人重伤、死亡。 -/
@[legal_model] structure AffrayFacts where
  role : Option AffrayRole
  repeatedAffray : Bool
  largeScaleBadImpact : Bool
  publicPlaceSeriousDisorder : Bool
  armedAffray : Bool
  causedSeriousInjuryOrDeath : Bool
  deriving DecidableEq, Repr

/-- 刑法第292条处理结果：是否依照第234条、第232条定罪处罚，以及本罪刑档。 -/
@[legal_model] structure AffrayOutcome where
  convertedToArt234Or232 : Bool
  band : Option PenaltyBand
  deriving DecidableEq, Repr

/-- 刑法第292条：首要分子和其他积极参加者基本档 `[0, 36]` 个月、四项加重情形 `[36, 120]` 个月；致人重伤、死亡的依照第234条、第232条定罪处罚。 -/
@[legal_model] def art292AffrayModel : LegalModel (AffrayFacts → AffrayOutcome) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 292, "2"⟩,
       "聚众斗殴，致人重伤、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 292, "1"⟩,
            "聚众斗殴的，对首要分子和其他积极参加的，处三年以下有期徒刑、拘役或者管制；有下列情形之一的，对首要分子和其他积极参加的，处三年以上十年以下有期徒刑："⟩,
          .relatedProvision, "第292条第1款两档法定刑与可罚主体。"⟩ ]
     conclusion := "致人重伤、死亡的转依故意伤害罪、故意杀人罪定罪处罚；否则一般参加者不以本罪处罚，首要分子和其他积极参加者在多次聚众斗殴、人数多规模大社会影响恶劣、公共场所或交通要道造成社会秩序严重混乱、持械聚众斗殴之一时处 [36, 120] 个月有期徒刑，其余处 [0, 36] 个月有期徒刑、拘役或者管制，两档均不配置罚金。"
     scopeNote := "转化定罪的具体对象（直接致害者及首要分子）由外部认定。"
     assumptions := ["1 年 = 12 个月：3 年 = 36 个月，10 年 = 120 个月。"]
     externalFacts := ["参与角色、四项加重情形及重伤、死亡结果。"] },
   fun f =>
     if f.causedSeriousInjuryOrDeath then ⟨true, none⟩
     else
       match f.role with
       | none => ⟨false, none⟩
       | some _ =>
           if f.repeatedAffray || f.largeScaleBadImpact || f.publicPlaceSeriousDisorder ||
               f.armedAffray then
             ⟨false, some ⟨36, 120, false, false, .noFine⟩⟩
           else ⟨false, some ⟨0, 36, true, true, .noFine⟩⟩⟩

private theorem art292AffrayModel_anchor :
    art292AffrayModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 292, "2"⟩ ∧
    art292AffrayModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 292, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 11（聚众斗殴仅罚首要分子与积极参加者及加重、转化定理）：
1. 未致人重伤、死亡时，返回本罪刑档当且仅当行为人系首要分子或其他积极参加者；
2. 可罚主体在四项加重情形之一成立时处 `[36, 120]` 个月，四项均不成立时处 `[0, 36]` 个月有期徒刑、拘役或者管制；
3. 致人重伤、死亡的，对任何角色均转依第234条、第232条定罪处罚，不再返回本罪刑档。 -/
theorem affray_ringleader_active_only_and_aggravator_ladder (f : AffrayFacts) :
    ((art292AffrayModel.expected f).band.isSome = true ↔
      f.causedSeriousInjuryOrDeath = false ∧ f.role ≠ none) ∧
    ((art292AffrayModel.expected f).convertedToArt234Or232 = true ↔
      f.causedSeriousInjuryOrDeath = true) ∧
    (f.causedSeriousInjuryOrDeath = false → f.role ≠ none →
      ((art292AffrayModel.expected f).band = some ⟨36, 120, false, false, .noFine⟩ ↔
        f.repeatedAffray = true ∨ f.largeScaleBadImpact = true ∨
          f.publicPlaceSeriousDisorder = true ∨ f.armedAffray = true) ∧
      ((art292AffrayModel.expected f).band = some ⟨0, 36, true, true, .noFine⟩ ↔
        f.repeatedAffray = false ∧ f.largeScaleBadImpact = false ∧
          f.publicPlaceSeriousDisorder = false ∧ f.armedAffray = false)) := by
  rcases f with ⟨role, r, l, p, a, h⟩
  refine ⟨?_, ?_, ?_⟩
  · cases h <;> cases role <;> simp [art292AffrayModel] <;> split <;> simp
  · cases h <;> cases role <;> simp [art292AffrayModel] <;> split <;> simp
  · intro hh hr
    simp only at hh hr
    subst hh
    cases role with
    | none => exact absurd rfl hr
    | some x => cases x <;> cases r <;> cases l <;> cases p <;> cases a <;> decide

/-- 寻衅滋事解释第1条区分的三类行为动因。 -/
@[legal_model, legal_non_action] inductive QuarrelMotive where
  | thrillSeeking
  | occasionalDispute
  | relationshipDispute
  deriving DecidableEq, Repr

@[legal_model] def quarrelMotives : LegalModel (List QuarrelMotive) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 1, "1"⟩,
       "行为人为寻求刺激、发泄情绪、逞强耍横等，无事生非，实施刑法第二百九十三条规定的行为的，应当认定为“寻衅滋事”。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 1, "2"⟩,
            "行为人因日常生活中的偶发矛盾纠纷，借故生非，实施刑法第二百九十三条规定的行为的，应当认定为“寻衅滋事”，但矛盾系由被害人故意引发或者被害人对矛盾激化负有主要责任的除外。"⟩,
          .relatedProvision, "第1条第2款偶发矛盾纠纷。"⟩
       , ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 1, "3"⟩,
            "行为人因婚恋、家庭、邻里、债务等纠纷，实施殴打、辱骂、恐吓他人或者损毁、占用他人财物等行为的，一般不认定为“寻衅滋事”，但经有关部门批评制止或者处理处罚后，继续实施前列行为，破坏社会秩序的除外。"⟩,
          .relatedProvision, "第1条第3款婚恋、家庭、邻里、债务等纠纷。"⟩ ]
     conclusion := "区分寻求刺激、发泄情绪、逞强耍横等无事生非，日常生活偶发矛盾纠纷借故生非，以及婚恋、家庭、邻里、债务等纠纷三类动因。"
     scopeNote := "动因归类由外部认定。" },
   [ .thrillSeeking
   , .occasionalDispute
   , .relationshipDispute ]⟩

@[legal_model] def quarrelMotivesMapping :
    LegalModel.EnumerationMapping quarrelMotives where
  entries :=
    [ ("寻求刺激、发泄情绪、逞强耍横", [.thrillSeeking])
    , ("偶发矛盾纠纷", [.occasionalDispute])
    , ("婚恋、家庭、邻里、债务等纠纷", [.relationshipDispute]) ]

private theorem quarrelMotives_anchor :
    quarrelMotives.provision =
      ⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 1, "1"⟩ ∧
    quarrelMotives.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 1, "2"⟩
      , ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 1, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 寻衅滋事解释第1条“寻衅滋事”定性核验输入。 -/
@[legal_model] structure QuarrelMotiveFacts where
  motive : QuarrelMotive
  victimProvokedOrMainlyResponsible : Bool
  continuedAfterAuthorityIntervention : Bool
  deriving DecidableEq, Repr

/-- 寻衅滋事解释第1条：三类动因下“寻衅滋事”的定性规则（含被害人过错除外与有关部门处理后继续实施的例外）。 -/
@[legal_model] def art1QuarrelCharacterizationModel :
    LegalModel (QuarrelMotiveFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 1, "2"⟩,
       "行为人因日常生活中的偶发矛盾纠纷，借故生非，实施刑法第二百九十三条规定的行为的，应当认定为“寻衅滋事”，但矛盾系由被害人故意引发或者被害人对矛盾激化负有主要责任的除外。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 1, "1"⟩,
            "行为人为寻求刺激、发泄情绪、逞强耍横等，无事生非，实施刑法第二百九十三条规定的行为的，应当认定为“寻衅滋事”。"⟩,
          .relatedProvision, "第1条第1款无事生非一律认定。"⟩
       , ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 1, "3"⟩,
            "行为人因婚恋、家庭、邻里、债务等纠纷，实施殴打、辱骂、恐吓他人或者损毁、占用他人财物等行为的，一般不认定为“寻衅滋事”，但经有关部门批评制止或者处理处罚后，继续实施前列行为，破坏社会秩序的除外。"⟩,
          .relatedProvision, "第1条第3款特定纠纷一般不认定及其例外。"⟩ ]
     conclusion := "无事生非的一律认定为寻衅滋事；偶发矛盾纠纷借故生非的，除矛盾系被害人故意引发或被害人对激化负主要责任外认定；婚恋、家庭、邻里、债务等纠纷一般不认定，仅在经有关部门批评制止或处理处罚后继续实施时认定。"
     scopeNote := "仅定性“寻衅滋事”，情节恶劣或严重另由第2—5条核定。"
     externalFacts := ["行为动因、被害人过错与有关部门处理后是否继续实施。"] },
   fun f =>
     match f.motive with
     | .thrillSeeking => true
     | .occasionalDispute => !f.victimProvokedOrMainlyResponsible
     | .relationshipDispute => f.continuedAfterAuthorityIntervention⟩

private theorem art1QuarrelCharacterizationModel_anchor :
    art1QuarrelCharacterizationModel.provision =
      ⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 1, "2"⟩ ∧
    art1QuarrelCharacterizationModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 1, "1"⟩
      , ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 1, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 12（寻衅滋事动因三分定理）：认定为“寻衅滋事”当且仅当无事生非，或偶发矛盾纠纷且被害人无故意引发或主要责任，或特定纠纷经有关部门处理后继续实施。 -/
theorem quarrel_motive_trichotomy (f : QuarrelMotiveFacts) :
    (art1QuarrelCharacterizationModel.expected f = true ↔
      f.motive = .thrillSeeking ∨
      (f.motive = .occasionalDispute ∧ f.victimProvokedOrMainlyResponsible = false) ∨
      (f.motive = .relationshipDispute ∧ f.continuedAfterAuthorityIntervention = true)) ∧
    art1QuarrelCharacterizationModel.expected ⟨.occasionalDispute, true, true⟩ = false ∧
    art1QuarrelCharacterizationModel.expected ⟨.relationshipDispute, false, false⟩ = false ∧
    art1QuarrelCharacterizationModel.expected ⟨.thrillSeeking, true, false⟩ = true := by
  refine ⟨?_, rfl, rfl, rfl⟩
  rcases f with ⟨m, v, c⟩
  cases m <;> cases v <;> cases c <;> decide

/-- 寻衅滋事解释第2—5条对应的刑法第293条第1款四项五类行为。 -/
@[legal_model, legal_non_action] inductive QuarrelConduct where
  | randomBeating
  | chasingInterceptingInsulting
  | forcibleTaking
  | willfulDamageOrOccupation
  | publicPlaceDisturbance
  deriving DecidableEq, Repr

@[legal_model] def quarrelConducts : LegalModel (List QuarrelConduct) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 2, "1"⟩,
       "随意殴打他人，破坏社会秩序，具有下列情形之一的，应当认定为刑法第二百九十三条第一款第一项规定的“情节恶劣”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 3, "1"⟩,
            "追逐、拦截、辱骂、恐吓他人，破坏社会秩序，具有下列情形之一的，应当认定为刑法第二百九十三条第一款第二项规定的“情节恶劣”："⟩,
          .relatedProvision, "第3条追逐、拦截、辱骂、恐吓他人。"⟩
       , ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 4, "1"⟩,
            "强拿硬要或者任意损毁、占用公私财物，破坏社会秩序，具有下列情形之一的，应当认定为刑法第二百九十三条第一款第三项规定的“情节严重”："⟩,
          .relatedProvision, "第4条强拿硬要与任意损毁、占用公私财物。"⟩
       , ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 5, "1"⟩,
            "在车站、码头、机场、医院、商场、公园、影剧院、展览会、运动场或者其他公共场所起哄闹事，应当根据公共场所的性质、公共活动的重要程度、公共场所的人数、起哄闹事的时间、公共场所受影响的范围与程度等因素，综合判断是否“造成公共场所秩序严重混乱”。"⟩,
          .relatedProvision, "第5条公共场所起哄闹事。"⟩ ]
     conclusion := "区分随意殴打他人、追逐拦截辱骂恐吓他人、强拿硬要、任意损毁占用公私财物与公共场所起哄闹事五类行为。"
     scopeNote := "强拿硬要与任意损毁、占用分列，以体现第4条第1项的非对称数额门槛。" },
   [ .randomBeating
   , .chasingInterceptingInsulting
   , .forcibleTaking
   , .willfulDamageOrOccupation
   , .publicPlaceDisturbance ]⟩

@[legal_model] def quarrelConductsMapping :
    LegalModel.EnumerationMapping quarrelConducts where
  entries :=
    [ ("随意殴打他人", [.randomBeating])
    , ("追逐、拦截、辱骂、恐吓他人", [.chasingInterceptingInsulting])
    , ("强拿硬要", [.forcibleTaking])
    , ("任意损毁、占用公私财物", [.willfulDamageOrOccupation])
    , ("起哄闹事", [.publicPlaceDisturbance]) ]

private theorem quarrelConducts_anchor :
    quarrelConducts.provision =
      ⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 2, "1"⟩ ∧
    quarrelConducts.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 3, "1"⟩
      , ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 4, "1"⟩
      , ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 5, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 寻衅滋事解释第2条随意殴打他人“情节恶劣”核验输入（轻伤、轻微伤人数按整数计）。 -/
@[legal_model] structure RandomBeatingFacts where
  lightInjuredPersons : Nat
  minorWoundedPersons : Nat
  mentalDisorderOrSuicide : Bool
  repeatedBeating : Bool
  withWeapon : Bool
  vulnerableVictimBadImpact : Bool
  publicPlaceSeriousDisorder : Bool
  otherVile : Bool
  deriving DecidableEq, Repr

/-- 寻衅滋事解释第2条：随意殴打他人“情节恶劣”七项事由（一人以上轻伤或者二人以上轻微伤）。 -/
@[legal_model] def art2RandomBeatingModel : LegalModel (RandomBeatingFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 2, "1.1"⟩,
       "（一）致一人以上轻伤或者二人以上轻微伤的；"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 2, "1.4"⟩,
            "（四）持凶器随意殴打他人的；"⟩,
          .relatedProvision, "第2条第4项持凶器随意殴打。"⟩
       , ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 2, "1.6"⟩,
            "（六）在公共场所随意殴打他人，造成公共场所秩序严重混乱的；"⟩,
          .relatedProvision, "第2条第6项公共场所随意殴打造成严重混乱。"⟩ ]
     conclusion := "致一人以上轻伤或者二人以上轻微伤，引起精神失常、自杀等严重后果，多次随意殴打，持凶器殴打，殴打精神病人等特殊群体造成恶劣社会影响，公共场所殴打造成秩序严重混乱或其他情节恶劣之一的，属“情节恶劣”。"
     scopeNote := "轻伤与轻微伤人数不相互折算。"
     externalFacts := ["伤情鉴定人数及其他情节。"] },
   fun f =>
     decide (1 ≤ f.lightInjuredPersons) || decide (2 ≤ f.minorWoundedPersons) ||
       f.mentalDisorderOrSuicide || f.repeatedBeating || f.withWeapon ||
       f.vulnerableVictimBadImpact || f.publicPlaceSeriousDisorder || f.otherVile⟩

private theorem art2RandomBeatingModel_anchor :
    art2RandomBeatingModel.provision =
      ⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 2, "1.1"⟩ ∧
    art2RandomBeatingModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 2, "1.4"⟩
      , ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 2, "1.6"⟩ ] := ⟨rfl, rfl⟩

/-- 寻衅滋事解释第4条强拿硬要、任意损毁占用公私财物“情节严重”核验输入（金额以分计，两类金额分别计算）。 -/
@[legal_model] structure QuarrelPropertyFacts where
  forcibleTakingFen : Nat
  damageOrOccupationFen : Nat
  repeatedBadImpact : Bool
  vulnerableVictimBadImpact : Bool
  mentalDisorderOrSuicide : Bool
  seriousImpactOnWorkLife : Bool
  otherSerious : Bool
  deriving DecidableEq, Repr

/-- 寻衅滋事解释第4条：强拿硬要一千元（100_000 分）以上或者任意损毁、占用二千元（200_000 分）以上等六项“情节严重”事由。 -/
@[legal_model] def art4QuarrelPropertyModel : LegalModel (QuarrelPropertyFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 4, "1.1"⟩,
       "（一）强拿硬要公私财物价值一千元以上，或者任意损毁、占用公私财物价值二千元以上的；"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 4, "1.2"⟩,
            "（二）多次强拿硬要或者任意损毁、占用公私财物，造成恶劣社会影响的；"⟩,
          .relatedProvision, "第4条第2项多次实施造成恶劣社会影响。"⟩
       , ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 4, "1.5"⟩,
            "（五）严重影响他人的工作、生活、生产、经营的；"⟩,
          .relatedProvision, "第4条第5项严重影响工作生活生产经营。"⟩ ]
     conclusion := "强拿硬要公私财物价值一千元以上，或者任意损毁、占用公私财物价值二千元以上，或多次实施造成恶劣社会影响、针对特殊群体造成恶劣社会影响、引起精神失常自杀等严重后果、严重影响他人工作生活生产经营、其他情节严重之一的，属“情节严重”。"
     scopeNote := "两类金额门槛分别适用、不合并累计。"
     assumptions := ["一千元 = 100_000 分，二千元 = 200_000 分；“以上”含本数。"]
     externalFacts := ["财物价值鉴定及其他情节。"] },
   fun f =>
     decide (100_000 ≤ f.forcibleTakingFen) || decide (200_000 ≤ f.damageOrOccupationFen) ||
       f.repeatedBadImpact || f.vulnerableVictimBadImpact || f.mentalDisorderOrSuicide ||
       f.seriousImpactOnWorkLife || f.otherSerious⟩

private theorem art4QuarrelPropertyModel_anchor :
    art4QuarrelPropertyModel.provision =
      ⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 4, "1.1"⟩ ∧
    art4QuarrelPropertyModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 4, "1.2"⟩
      , ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 4, "1.5"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 13（随意殴打与强拿硬要、损毁占用的非对称门槛定理）：
1. 随意殴打“情节恶劣”当且仅当七项事由之一成立，其中 `1` 人轻伤即足、轻微伤须 `2` 人；
2. 强拿硬要、损毁占用“情节严重”当且仅当六项事由之一成立，强拿硬要门槛 `100_000` 分仅为损毁占用门槛 `200_000` 分的一半；
3. 同为 `150_000` 分，强拿硬要即达“情节严重”而损毁占用不达；两类金额不合并累计（`99_999` 与 `199_999` 分并存仍不足）。 -/
theorem quarrel_beating_and_property_threshold_asymmetry
    (f : RandomBeatingFacts) (g : QuarrelPropertyFacts) :
    (art2RandomBeatingModel.expected f = true ↔
      1 ≤ f.lightInjuredPersons ∨ 2 ≤ f.minorWoundedPersons ∨ f.mentalDisorderOrSuicide = true ∨
      f.repeatedBeating = true ∨ f.withWeapon = true ∨ f.vulnerableVictimBadImpact = true ∨
      f.publicPlaceSeriousDisorder = true ∨ f.otherVile = true) ∧
    (art4QuarrelPropertyModel.expected g = true ↔
      100_000 ≤ g.forcibleTakingFen ∨ 200_000 ≤ g.damageOrOccupationFen ∨
      g.repeatedBadImpact = true ∨ g.vulnerableVictimBadImpact = true ∨
      g.mentalDisorderOrSuicide = true ∨ g.seriousImpactOnWorkLife = true ∨
      g.otherSerious = true) ∧
    art2RandomBeatingModel.expected ⟨0, 1, false, false, false, false, false, false⟩ = false ∧
    art2RandomBeatingModel.expected ⟨0, 2, false, false, false, false, false, false⟩ = true ∧
    art2RandomBeatingModel.expected ⟨1, 0, false, false, false, false, false, false⟩ = true ∧
    art4QuarrelPropertyModel.expected ⟨99_999, 0, false, false, false, false, false⟩ = false ∧
    art4QuarrelPropertyModel.expected ⟨100_000, 0, false, false, false, false, false⟩ = true ∧
    art4QuarrelPropertyModel.expected ⟨0, 199_999, false, false, false, false, false⟩ = false ∧
    art4QuarrelPropertyModel.expected ⟨0, 200_000, false, false, false, false, false⟩ = true ∧
    art4QuarrelPropertyModel.expected ⟨150_000, 0, false, false, false, false, false⟩ = true ∧
    art4QuarrelPropertyModel.expected ⟨0, 150_000, false, false, false, false, false⟩ = false ∧
    art4QuarrelPropertyModel.expected ⟨99_999, 199_999, false, false, false, false, false⟩ =
      false := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide⟩
  · simp [art2RandomBeatingModel, Bool.or_eq_true, decide_eq_true_eq, or_assoc]
  · simp [art4QuarrelPropertyModel, Bool.or_eq_true, decide_eq_true_eq, or_assoc]

/-- 刑法第293条量刑核验输入：是否构成第1款寻衅滋事罪、是否纠集他人、未经处理的寻衅滋事犯罪次数。 -/
@[legal_model] structure QuarrelSentencingFacts where
  constitutesPara1Offence : Bool
  gatheredOthers : Bool
  unprocessedOffenceCount : Nat
  deriving DecidableEq, Repr

/-- 刑法第293条 × 寻衅滋事解释第6条：第1款 `[0, 60]` 个月有期徒刑、拘役或者管制；纠集他人三次以上实施寻衅滋事犯罪未经处理的升格至 `[60, 120]` 个月有期徒刑并可以并处罚金。 -/
@[legal_model] def art293SentencingModel :
    LegalModel (QuarrelSentencingFacts → Option PenaltyBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 293, "2"⟩,
       "纠集他人多次实施前款行为，严重破坏社会秩序的，处五年以上十年以下有期徒刑，可以并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 293, "1"⟩,
            "有下列寻衅滋事行为之一，破坏社会秩序的，处五年以下有期徒刑、拘役或者管制："⟩,
          .relatedProvision, "第293条第1款基本档。"⟩
       , ⟨⟨⟨.pending "fashi_2013_18"
              "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
            "2013-07-22", 6, "1"⟩,
            "纠集他人三次以上实施寻衅滋事犯罪，未经处理的，应当依照刑法第二百九十三条第二款的规定处罚。"⟩,
          .authoritativeInterpretation, "寻衅滋事解释第6条“多次”为三次以上且未经处理。"⟩ ]
     conclusion := "构成第1款寻衅滋事罪的，纠集他人且未经处理的寻衅滋事犯罪达三次以上时处 [60, 120] 个月有期徒刑并可以并处罚金，否则处 [0, 60] 个月有期徒刑、拘役或者管制且不配置罚金。"
     scopeNote := "已经处理的寻衅滋事犯罪不计入次数。"
     assumptions := ["1 年 = 12 个月：5 年 = 60 个月，10 年 = 120 个月；“三次以上”含本数。"]
     externalFacts := ["第1款构成要件、纠集他人事实与未经处理的犯罪次数。"] },
   fun f =>
     if f.constitutesPara1Offence then
       if f.gatheredOthers = true ∧ 3 ≤ f.unprocessedOffenceCount then
         some ⟨60, 120, false, false, .discretionaryFine⟩
       else some ⟨0, 60, true, true, .noFine⟩
     else none⟩

private theorem art293SentencingModel_anchor :
    art293SentencingModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 293, "2"⟩ ∧
    art293SentencingModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 293, "1"⟩
      , ⟨.pending "fashi_2013_18"
           "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
         "2013-07-22", 6, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 寻衅滋事解释第8条规定的从宽处理结论。 -/
@[legal_model, legal_non_action] inductive QuarrelLeniency where
  | mayMitigate
  | mayNotProsecuteOrExempt
  deriving DecidableEq, Repr

@[legal_model] def quarrelLeniencies : LegalModel (List QuarrelLeniency) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 8, "1"⟩,
       "行为人认罪、悔罪，积极赔偿被害人损失或者取得被害人谅解的，可以从轻处罚；犯罪情节轻微的，可以不起诉或者免予刑事处罚。"⟩
     methods := [.literal]
     conclusion := "区分可以从轻处罚与可以不起诉或者免予刑事处罚两类从宽结论。"
     scopeNote := "均为“可以”型裁量从宽。" },
   [ .mayMitigate
   , .mayNotProsecuteOrExempt ]⟩

@[legal_model] def quarrelLenienciesMapping :
    LegalModel.EnumerationMapping quarrelLeniencies where
  entries :=
    [ ("可以从轻处罚", [.mayMitigate])
    , ("可以不起诉或者免予刑事处罚", [.mayNotProsecuteOrExempt]) ]

private theorem quarrelLeniencies_anchor :
    quarrelLeniencies.provision =
      ⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 8, "1"⟩ ∧
    quarrelLeniencies.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 寻衅滋事解释第8条从宽核验输入。 -/
@[legal_model] structure QuarrelLeniencyFacts where
  confessedAndRepented : Bool
  compensatedOrForgiven : Bool
  minorCircumstances : Bool
  deriving DecidableEq, Repr

/-- 寻衅滋事解释第8条：认罪悔罪且积极赔偿或取得谅解的可以从轻处罚，其中犯罪情节轻微的可以不起诉或者免予刑事处罚。 -/
@[legal_model] def art8QuarrelLeniencyModel :
    LegalModel (QuarrelLeniencyFacts → Option QuarrelLeniency) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 8, "1"⟩,
       "行为人认罪、悔罪，积极赔偿被害人损失或者取得被害人谅解的，可以从轻处罚；犯罪情节轻微的，可以不起诉或者免予刑事处罚。"⟩
     methods := [.literal, .systematic]
     conclusion := "认罪悔罪与积极赔偿或取得被害人谅解同时成立时，犯罪情节轻微的可以不起诉或者免予刑事处罚，否则可以从轻处罚；任一前提欠缺的不触发本条。"
     scopeNote := "按“认罪悔罪 + 赔偿谅解”作为后一分句的前置门槛解读，属保守建模。"
     externalFacts := ["认罪悔罪表现、赔偿或谅解事实及犯罪情节轻重。"] },
   fun f =>
     if f.confessedAndRepented && f.compensatedOrForgiven then
       (if f.minorCircumstances then some .mayNotProsecuteOrExempt else some .mayMitigate)
     else none⟩

private theorem art8QuarrelLeniencyModel_anchor :
    art8QuarrelLeniencyModel.provision =
      ⟨.pending "fashi_2013_18"
         "最高人民法院、最高人民检察院关于办理寻衅滋事刑事案件适用法律若干问题的解释",
       "2013-07-22", 8, "1"⟩ ∧
    art8QuarrelLeniencyModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 14（寻衅滋事“纠集三次以上”升格与第8条谅解从宽门槛定理）：
1. 构成第1款犯罪的，纠集他人且未经处理次数 `3` 次时升格为 `[60, 120]` 个月并可以并处罚金，`2` 次或未纠集他人时维持 `[0, 60]` 个月且不配置罚金；
2. 不构成第1款犯罪的不返回刑档；
3. 认罪悔罪且赔偿或谅解时，情节轻微的可以不起诉或者免予刑事处罚、否则可以从轻处罚；缺少认罪悔罪或赔偿谅解任一项的不触发第8条。 -/
theorem quarrel_gathering_escalation_and_forgiveness_gate (g : Bool) (n : Nat) (m : Bool) :
    art293SentencingModel.expected ⟨true, true, 3⟩ =
      some ⟨60, 120, false, false, .discretionaryFine⟩ ∧
    art293SentencingModel.expected ⟨true, true, 2⟩ = some ⟨0, 60, true, true, .noFine⟩ ∧
    art293SentencingModel.expected ⟨true, false, 3⟩ = some ⟨0, 60, true, true, .noFine⟩ ∧
    art293SentencingModel.expected ⟨false, g, n⟩ = none ∧
    art8QuarrelLeniencyModel.expected ⟨true, true, true⟩ = some .mayNotProsecuteOrExempt ∧
    art8QuarrelLeniencyModel.expected ⟨true, true, false⟩ = some .mayMitigate ∧
    art8QuarrelLeniencyModel.expected ⟨false, true, m⟩ = none ∧
    art8QuarrelLeniencyModel.expected ⟨true, false, m⟩ = none := by
  refine ⟨by decide, by decide, by decide, rfl, rfl, rfl, ?_, ?_⟩ <;> cases m <;> rfl

/-- 赌博解释第1条“聚众赌博”核验输入（金额以分计，人数按整数累计）。 -/
@[legal_model] structure GatheringGamblingFacts where
  profitPurpose : Bool
  organizedGamblers : Nat
  commissionFen : Nat
  stakesFen : Nat
  cumulativeParticipants : Nat
  citizensTakenAbroad : Nat
  kickbackOrIntroductionFee : Bool
  smallStakesEntertainment : Bool
  venueNormalFeesOnly : Bool
  deriving DecidableEq, Repr

/-- 赌博解释第1条与第9条：以营利为目的组织3人以上赌博且抽头渔利5000元、赌资5万元或参赌人数20人之一，或组织中国公民10人以上赴境外赌博收取回扣、介绍费的，属“聚众赌博”；娱乐活动与棋牌室正常收费不以赌博论处。 -/
@[legal_model] def art1GatheringGamblingModel : LegalModel (GatheringGamblingFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2005_3"
         "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
       "2005-05-13", 1, "1"⟩,
       "以营利为目的，有下列情形之一的，属于刑法第三百零三条规定的“聚众赌博”："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2005_3"
              "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
            "2005-05-13", 1, "1.1"⟩,
            "（一）组织3人以上赌博，抽头渔利数额累计达到5000元以上的；"⟩,
          .relatedProvision, "第1条第1项抽头渔利5000元。"⟩
       , ⟨⟨⟨.pending "fashi_2005_3"
              "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
            "2005-05-13", 1, "1.2"⟩,
            "（二）组织3人以上赌博，赌资数额累计达到5万元以上的；"⟩,
          .relatedProvision, "第1条第2项赌资5万元。"⟩
       , ⟨⟨⟨.pending "fashi_2005_3"
              "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
            "2005-05-13", 1, "1.3"⟩,
            "（三）组织3人以上赌博，参赌人数累计达到20人以上的；"⟩,
          .relatedProvision, "第1条第3项参赌人数20人。"⟩
       , ⟨⟨⟨.pending "fashi_2005_3"
              "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
            "2005-05-13", 1, "1.4"⟩,
            "（四）组织中华人民共和国公民10人以上赴境外赌博，从中收取回扣、介绍费的。"⟩,
          .relatedProvision, "第1条第4项组织10人以上赴境外赌博。"⟩
       , ⟨⟨⟨.pending "fashi_2005_3"
              "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
            "2005-05-13", 9, "1"⟩,
            "不以营利为目的，进行带有少量财物输赢的娱乐活动，以及提供棋牌室等娱乐场所只收取正常的场所和服务费用的经营行为等，不以赌博论处。"⟩,
          .relatedProvision, "第9条娱乐活动与棋牌室正常收费排除。"⟩ ]
     conclusion := "以营利为目的且不属少量财物输赢的娱乐活动或棋牌室只收正常场所服务费用的经营行为，并且组织 3 人以上赌博而抽头渔利累计 500_000 分、赌资累计 5_000_000 分或参赌人数累计 20 人之一达标，或组织中国公民 10 人以上赴境外赌博并收取回扣、介绍费的，属“聚众赌博”。"
     scopeNote := "赌资范围依第8条认定后输入。"
     assumptions := ["5000 元 = 500_000 分，5 万元 = 5_000_000 分；“以上”含本数。"]
     externalFacts := ["营利目的、组织人数、抽头渔利与赌资数额、参赌人数、赴境外人数及回扣介绍费。"] },
   fun f =>
     f.profitPurpose && !f.smallStakesEntertainment && !f.venueNormalFeesOnly &&
       ((decide (3 ≤ f.organizedGamblers) &&
           (decide (500_000 ≤ f.commissionFen) || decide (5_000_000 ≤ f.stakesFen) ||
             decide (20 ≤ f.cumulativeParticipants))) ||
         (decide (10 ≤ f.citizensTakenAbroad) && f.kickbackOrIntroductionFee))⟩

private theorem art1GatheringGamblingModel_anchor :
    art1GatheringGamblingModel.provision =
      ⟨.pending "fashi_2005_3"
         "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
       "2005-05-13", 1, "1"⟩ ∧
    art1GatheringGamblingModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2005_3"
           "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
         "2005-05-13", 1, "1.1"⟩
      , ⟨.pending "fashi_2005_3"
           "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
         "2005-05-13", 1, "1.2"⟩
      , ⟨.pending "fashi_2005_3"
           "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
         "2005-05-13", 1, "1.3"⟩
      , ⟨.pending "fashi_2005_3"
           "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
         "2005-05-13", 1, "1.4"⟩
      , ⟨.pending "fashi_2005_3"
           "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
         "2005-05-13", 9, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 15（“聚众赌博”四项门槛与娱乐排除定理）：
1. “聚众赌博”当且仅当营利目的、非娱乐活动、非棋牌室正常收费三项同时具备，且组织 `3` 人以上并满足抽头 `500_000` 分、赌资 `5_000_000` 分或参赌 `20` 人之一，或组织 `10` 人以上赴境外并收取回扣介绍费；
2. 边界：组织 `2` 人时即使抽头巨大亦不成立；抽头 `499_999` 分、赌资 `4_999_999` 分、参赌 `19` 人均不足；赴境外 `9` 人不足而 `10` 人且收取回扣即足；
3. 第9条排除优先于全部数额门槛。 -/
theorem gathering_gambling_thresholds_and_entertainment_exclusion
    (f : GatheringGamblingFacts) :
    (art1GatheringGamblingModel.expected f = true ↔
      f.profitPurpose = true ∧ f.smallStakesEntertainment = false ∧
      f.venueNormalFeesOnly = false ∧
      ((3 ≤ f.organizedGamblers ∧
          (500_000 ≤ f.commissionFen ∨ 5_000_000 ≤ f.stakesFen ∨
            20 ≤ f.cumulativeParticipants)) ∨
        (10 ≤ f.citizensTakenAbroad ∧ f.kickbackOrIntroductionFee = true))) ∧
    art1GatheringGamblingModel.expected
      ⟨true, 3, 500_000, 0, 0, 0, false, false, false⟩ = true ∧
    art1GatheringGamblingModel.expected
      ⟨true, 2, 500_000, 5_000_000, 20, 0, false, false, false⟩ = false ∧
    art1GatheringGamblingModel.expected
      ⟨true, 3, 499_999, 4_999_999, 19, 0, false, false, false⟩ = false ∧
    art1GatheringGamblingModel.expected
      ⟨true, 3, 0, 5_000_000, 0, 0, false, false, false⟩ = true ∧
    art1GatheringGamblingModel.expected
      ⟨true, 3, 0, 0, 20, 0, false, false, false⟩ = true ∧
    art1GatheringGamblingModel.expected
      ⟨true, 0, 0, 0, 0, 10, true, false, false⟩ = true ∧
    art1GatheringGamblingModel.expected
      ⟨true, 0, 0, 0, 0, 9, true, false, false⟩ = false ∧
    art1GatheringGamblingModel.expected
      ⟨true, 0, 0, 0, 0, 10, false, false, false⟩ = false ∧
    art1GatheringGamblingModel.expected
      ⟨false, 3, 500_000, 0, 0, 0, false, false, false⟩ = false ∧
    art1GatheringGamblingModel.expected
      ⟨true, 3, 500_000, 0, 0, 0, false, true, false⟩ = false ∧
    art1GatheringGamblingModel.expected
      ⟨true, 3, 500_000, 0, 0, 0, false, false, true⟩ = false := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, by decide⟩
  rcases f with ⟨p, o, c, s, n, a, k, e, v⟩
  cases p <;> cases e <;> cases v <;> cases k <;>
    simp [art1GatheringGamblingModel, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      or_assoc]

/-- 刑法第303条第1款至第3款规定的赌博犯罪类型。 -/
@[legal_model, legal_non_action] inductive GamblingOffence where
  | gatheringGambling
  | habitualGambling
  | operatingCasino
  | crossBorderOrganizing
  deriving DecidableEq, Repr

@[legal_model] def gamblingOffences : LegalModel (List GamblingOffence) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 303, "1"⟩,
       "以营利为目的，聚众赌博或者以赌博为业的，处三年以下有期徒刑、拘役或者管制，并处罚金。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 303, "2"⟩,
            "开设赌场的，处五年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金。"⟩,
          .relatedProvision, "第303条第2款开设赌场罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 303, "3"⟩,
            "组织中华人民共和国公民参与国（境）外赌博，数额巨大或者有其他严重情节的，依照前款的规定处罚。"⟩,
          .relatedProvision, "第303条第3款组织参与国（境）外赌博罪。"⟩ ]
     conclusion := "区分聚众赌博、以赌博为业、开设赌场与组织中国公民参与国（境）外赌博四类行为。"
     scopeNote := "建立赌博网站或担任代理接受投注的，依赌博解释第2条归入开设赌场。" },
   [ .gatheringGambling
   , .habitualGambling
   , .operatingCasino
   , .crossBorderOrganizing ]⟩

@[legal_model] def gamblingOffencesMapping :
    LegalModel.EnumerationMapping gamblingOffences where
  entries :=
    [ ("聚众赌博", [.gatheringGambling])
    , ("以赌博为业", [.habitualGambling])
    , ("开设赌场", [.operatingCasino])
    , ("参与国（境）外赌博", [.crossBorderOrganizing]) ]

private theorem gamblingOffences_anchor :
    gamblingOffences.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 303, "1"⟩ ∧
    gamblingOffences.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 303, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 303, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 刑法第303条量刑核验输入：犯罪类型、开设赌场“情节严重”、第3款“数额巨大或者有其他严重情节”。 -/
@[legal_model] structure GamblingCase where
  offence : GamblingOffence
  seriousCircumstances : FactStatus
  hugeAmountOrSeriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 刑法第303条：赌博罪 `[0, 36]` 个月并处罚金；开设赌场罪 `[0, 60]` / `[60, 120]` 个月并处罚金；组织参与国（境）外赌博罪以数额巨大或其他严重情节为入罪门槛并依照第2款两档处罚。 -/
@[legal_model] def art303PenaltyModel : LegalModel (GamblingCase → Option PenaltyBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 303, "2"⟩,
       "开设赌场的，处五年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 303, "1"⟩,
            "以营利为目的，聚众赌博或者以赌博为业的，处三年以下有期徒刑、拘役或者管制，并处罚金。"⟩,
          .relatedProvision, "第303条第1款赌博罪单档。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 303, "3"⟩,
            "组织中华人民共和国公民参与国（境）外赌博，数额巨大或者有其他严重情节的，依照前款的规定处罚。"⟩,
          .relatedProvision, "第303条第3款依照第2款处罚。"⟩ ]
     conclusion := "聚众赌博或以赌博为业的处 [0, 36] 个月有期徒刑、拘役或者管制并处罚金；开设赌场的情节严重否定时处 [0, 60] 个月、确证时处 [60, 120] 个月有期徒刑，均并处罚金；组织参与国（境）外赌博须数额巨大或其他严重情节确证，方依照开设赌场两档处罚。"
     scopeNote := "“聚众赌博”门槛由赌博解释第1条模型核验；情节严重未定时不返回刑档。"
     assumptions := ["1 年 = 12 个月：3 年 = 36 个月，5 年 = 60 个月，10 年 = 120 个月。"]
     externalFacts := ["犯罪类型、开设赌场情节严重及组织出境赌博数额与情节。"] },
   fun c =>
     match c.offence with
     | .gatheringGambling => some ⟨0, 36, true, true, .mandatoryFine⟩
     | .habitualGambling => some ⟨0, 36, true, true, .mandatoryFine⟩
     | .operatingCasino =>
         match c.seriousCircumstances with
         | .established => some ⟨60, 120, false, false, .mandatoryFine⟩
         | .negated => some ⟨0, 60, true, true, .mandatoryFine⟩
         | .undetermined => none
     | .crossBorderOrganizing =>
         if c.hugeAmountOrSeriousCircumstances = .established then
           match c.seriousCircumstances with
           | .established => some ⟨60, 120, false, false, .mandatoryFine⟩
           | .negated => some ⟨0, 60, true, true, .mandatoryFine⟩
           | .undetermined => none
         else none⟩

private theorem art303PenaltyModel_anchor :
    art303PenaltyModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 303, "2"⟩ ∧
    art303PenaltyModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 303, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 303, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 16（赌博罪、开设赌场罪与组织参与境外赌博罪三款刑档结构定理）：
1. 聚众赌博与以赌博为业同处 `[0, 36]` 个月并处罚金，与情节无关；
2. 开设赌场基本档 `[0, 60]` 个月、情节严重档 `[60, 120]` 个月，均并处罚金，基本档上限较赌博罪高 `24` 个月；
3. 组织参与国（境）外赌博未达数额巨大或其他严重情节的不入罪，达标后与开设赌场适用同一两档。 -/
theorem gambling_three_paragraph_band_structure (s h : FactStatus) :
    art303PenaltyModel.expected ⟨.gatheringGambling, s, h⟩ =
      some ⟨0, 36, true, true, .mandatoryFine⟩ ∧
    art303PenaltyModel.expected ⟨.habitualGambling, s, h⟩ =
      some ⟨0, 36, true, true, .mandatoryFine⟩ ∧
    art303PenaltyModel.expected ⟨.operatingCasino, .negated, h⟩ =
      some ⟨0, 60, true, true, .mandatoryFine⟩ ∧
    art303PenaltyModel.expected ⟨.operatingCasino, .established, h⟩ =
      some ⟨60, 120, false, false, .mandatoryFine⟩ ∧
    art303PenaltyModel.expected ⟨.operatingCasino, .undetermined, h⟩ = none ∧
    art303PenaltyModel.expected ⟨.crossBorderOrganizing, s, .established⟩ =
      art303PenaltyModel.expected ⟨.operatingCasino, s, .established⟩ ∧
    art303PenaltyModel.expected ⟨.crossBorderOrganizing, s, .negated⟩ = none ∧
    art303PenaltyModel.expected ⟨.crossBorderOrganizing, s, .undetermined⟩ = none ∧
    60 - 36 = 24 := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, ?_, ?_, ?_, rfl⟩ <;> cases s <;> rfl

/-- 赌博解释第4条共犯与第5条从重处罚核验输入。 -/
@[legal_model] structure GamblingParticipationFacts where
  knowsOthersGamblingCrime : FactStatus
  providesDirectAssistance : FactStatus
  isStateFunctionary : Bool
  organizesFunctionariesAbroad : Bool
  involvesMinors : Bool
  deriving DecidableEq, Repr

/-- 赌博解释第4条、第5条输出：是否以赌博罪共犯论处、是否依照第303条从重处罚。 -/
@[legal_model] structure GamblingParticipationOutcome where
  accomplice : FactStatus
  mandatoryHeavierPunishment : Bool
  deriving DecidableEq, Repr

/-- 赌博解释第4条（明知而提供资金、网络、通讯、结算等直接帮助以共犯论处）与第5条（国家工作人员身份、组织国家工作人员出境、组织或吸引未成年人参赌从重处罚）。 -/
@[legal_model] def gamblingAccompliceAggravationModel :
    LegalModel (GamblingParticipationFacts → GamblingParticipationOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2005_3"
         "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
       "2005-05-13", 5, "1"⟩,
       "实施赌博犯罪，有下列情形之一的，依照刑法第三百零三条的规定从重处罚："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2005_3"
              "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
            "2005-05-13", 4, "1"⟩,
            "明知他人实施赌博犯罪活动，而为其提供资金、计算机网络、通讯、费用结算等直接帮助的，以赌博罪的共犯论处。"⟩,
          .relatedProvision, "第4条明知并提供直接帮助以共犯论处。"⟩
       , ⟨⟨⟨.pending "fashi_2005_3"
              "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
            "2005-05-13", 5, "1.3"⟩,
            "（三）组织未成年人参与赌博，或者开设赌场吸引未成年人参与赌博的。"⟩,
          .relatedProvision, "第5条第3项涉未成年人从重。"⟩ ]
     conclusion := "明知他人实施赌博犯罪且提供直接帮助两项均确证时以共犯论处；具有国家工作人员身份、组织国家工作人员赴境外赌博或组织吸引未成年人参赌之一的，从重处罚。"
     scopeNote := "共犯成立仍以被帮助者构成赌博犯罪为前提。"
     externalFacts := ["明知、直接帮助方式、行为人身份及参赌人员年龄。"] },
   fun f =>
     ⟨f.knowsOthersGamblingCrime.and f.providesDirectAssistance,
      f.isStateFunctionary || f.organizesFunctionariesAbroad || f.involvesMinors⟩⟩

private theorem gamblingAccompliceAggravationModel_anchor :
    gamblingAccompliceAggravationModel.provision =
      ⟨.pending "fashi_2005_3"
         "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
       "2005-05-13", 5, "1"⟩ ∧
    gamblingAccompliceAggravationModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2005_3"
           "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
         "2005-05-13", 4, "1"⟩
      , ⟨.pending "fashi_2005_3"
           "最高人民法院、最高人民检察院关于办理赌博刑事案件具体应用法律若干问题的解释",
         "2005-05-13", 5, "1.3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 17（赌博共犯与从重事由充要定理）：以赌博罪共犯论处当且仅当明知与直接帮助均确证；从重处罚当且仅当三项身份或对象事由之一成立。 -/
theorem gambling_accomplice_and_aggravation_iff (f : GamblingParticipationFacts) :
    ((gamblingAccompliceAggravationModel.expected f).accomplice = .established ↔
      f.knowsOthersGamblingCrime = .established ∧ f.providesDirectAssistance = .established) ∧
    ((gamblingAccompliceAggravationModel.expected f).mandatoryHeavierPunishment = true ↔
      f.isStateFunctionary = true ∨ f.organizesFunctionariesAbroad = true ∨
        f.involvesMinors = true) := by
  rcases f with ⟨k, d, s, o, m⟩
  refine ⟨?_, ?_⟩ <;> cases k <;> cases d <;> cases s <;> cases o <;> cases m <;> decide

/-! ## 4. 第307条之一虚假诉讼罪 × 法释〔2018〕17号；第310条窝藏、包庇罪 × 法释〔2021〕16号 -/

/-- 虚假诉讼解释第1条与第7条区分的捏造事实或篡改事实方式。 -/
@[legal_model, legal_non_action] inductive FabricationMode where
  | fabricatedSpousalDebt
  | fabricatedDebtRelation
  | fabricatedCorporateDebt
  | fabricatedIpInfringement
  | fabricatedBankruptcyClaim
  | collusionWithJudgmentDebtor
  | concealedFullRepayment
  | enforcingFabricatedAward
  | partialTamperingOfFacts
  deriving DecidableEq, Repr

@[legal_model] def fabricationModes : LegalModel (List FabricationMode) :=
  ⟨{ source := ⟨⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 1, "1"⟩,
       "采取伪造证据、虚假陈述等手段，实施下列行为之一，捏造民事法律关系，虚构民事纠纷，向人民法院提起民事诉讼的，应当认定为刑法第三百零七条之一第一款规定的“以捏造的事实提起民事诉讼”："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "1.1"⟩,
            "（一）与夫妻一方恶意串通，捏造夫妻共同债务的；"⟩,
          .relatedProvision, "第1条第1款第1项捏造夫妻共同债务。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "1.2"⟩,
            "（二）与他人恶意串通，捏造债权债务关系和以物抵债协议的；"⟩,
          .relatedProvision, "第1条第1款第2项捏造债权债务关系。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "1.3"⟩,
            "（三）与公司、企业的法定代表人、董事、监事、经理或者其他管理人员恶意串通，捏造公司、企业债务或者担保义务的；"⟩,
          .relatedProvision, "第1条第1款第3项捏造公司、企业债务。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "1.4"⟩,
            "（四）捏造知识产权侵权关系或者不正当竞争关系的；"⟩,
          .relatedProvision, "第1条第1款第4项捏造知识产权侵权关系。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "1.5"⟩,
            "（五）在破产案件审理过程中申报捏造的债权的；"⟩,
          .relatedProvision, "第1条第1款第5项破产程序申报捏造债权。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "1.6"⟩,
            "（六）与被执行人恶意串通，捏造债权或者对查封、扣押、冻结财产的优先权、担保物权的；"⟩,
          .relatedProvision, "第1条第1款第6项与被执行人恶意串通。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "2"⟩,
            "隐瞒债务已经全部清偿的事实，向人民法院提起民事诉讼，要求他人履行债务的，以“以捏造的事实提起民事诉讼”论。"⟩,
          .relatedProvision, "第1条第2款隐瞒债务已全部清偿。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "3"⟩,
            "向人民法院申请执行基于捏造的事实作出的仲裁裁决、公证债权文书，或者在民事执行过程中以捏造的事实对执行标的提出异议、申请参与执行财产分配的，属于刑法第三百零七条之一第一款规定的“以捏造的事实提起民事诉讼”。"⟩,
          .relatedProvision, "第1条第3款执行程序中的捏造事实。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 7, "1"⟩,
            "采取伪造证据等手段篡改案件事实，骗取人民法院裁判文书，构成犯罪的，依照刑法第二百八十条、第三百零七条等规定追究刑事责任。"⟩,
          .relatedProvision, "第7条篡改部分案件事实另依第280条、第307条追究。"⟩ ]
     conclusion := "区分第1条第1款六项、第2款隐瞒全部清偿、第3款执行程序中的捏造事实，以及第7条篡改真实纠纷部分事实九类方式。"
     scopeNote := "第1条第1款第7项兜底情形按最接近的类别归入。" },
   [ .fabricatedSpousalDebt
   , .fabricatedDebtRelation
   , .fabricatedCorporateDebt
   , .fabricatedIpInfringement
   , .fabricatedBankruptcyClaim
   , .collusionWithJudgmentDebtor
   , .concealedFullRepayment
   , .enforcingFabricatedAward
   , .partialTamperingOfFacts ]⟩

@[legal_model] def fabricationModesMapping :
    LegalModel.EnumerationMapping fabricationModes where
  entries :=
    [ ("捏造夫妻共同债务", [.fabricatedSpousalDebt])
    , ("捏造债权债务关系", [.fabricatedDebtRelation])
    , ("捏造公司、企业债务", [.fabricatedCorporateDebt])
    , ("捏造知识产权侵权关系", [.fabricatedIpInfringement])
    , ("申报捏造的债权", [.fabricatedBankruptcyClaim])
    , ("与被执行人恶意串通", [.collusionWithJudgmentDebtor])
    , ("隐瞒债务已经全部清偿的事实", [.concealedFullRepayment])
    , ("捏造的事实作出的仲裁裁决", [.enforcingFabricatedAward])
    , ("篡改案件事实", [.partialTamperingOfFacts]) ]

private theorem fabricationModes_anchor :
    fabricationModes.provision =
      ⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 1, "1"⟩ ∧
    fabricationModes.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "1.1"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "1.2"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "1.3"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "1.4"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "1.5"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "1.6"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "2"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "3"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 7, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 虚假诉讼解释第7条：篡改真实纠纷部分案件事实不属于“以捏造的事实提起民事诉讼”，其余八类方式均属之。 -/
@[legal_model] def fabricatedFactGateModel : LegalModel (FabricationMode → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 7, "1"⟩,
       "采取伪造证据等手段篡改案件事实，骗取人民法院裁判文书，构成犯罪的，依照刑法第二百八十条、第三百零七条等规定追究刑事责任。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 1, "2"⟩,
            "隐瞒债务已经全部清偿的事实，向人民法院提起民事诉讼，要求他人履行债务的，以“以捏造的事实提起民事诉讼”论。"⟩,
          .relatedProvision, "第1条第2款拟制为捏造事实。"⟩ ]
     conclusion := "篡改真实民事纠纷部分案件事实的，不属于刑法第307条之一的“以捏造的事实提起民事诉讼”，依第280条、第307条等另行追究；其余八类捏造方式均属之。"
     scopeNote := "“无中生有”捏造民事法律关系与“部分篡改”真实纠纷的区分由外部认定。" },
   fun m =>
     match m with
     | .partialTamperingOfFacts => false
     | _ => true⟩

private theorem fabricatedFactGateModel_anchor :
    fabricatedFactGateModel.provision =
      ⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 7, "1"⟩ ∧
    fabricatedFactGateModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 1, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 虚假诉讼解释第2条“妨害司法秩序或者严重侵害他人合法权益”六项情形。 -/
@[legal_model, legal_non_action] inductive JudicialOrderHarm where
  | preservationMeasure
  | courtHearing
  | adjudicationOrDistribution
  | repeatedFabricatedSuits
  | priorSanctioned
  | otherHarm
  deriving DecidableEq, Repr

@[legal_model] def judicialOrderHarms : LegalModel (List JudicialOrderHarm) :=
  ⟨{ source := ⟨⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 2, "1"⟩,
       "以捏造的事实提起民事诉讼，有下列情形之一的，应当认定为刑法第三百零七条之一第一款规定的“妨害司法秩序或者严重侵害他人合法权益”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 2, "1.1"⟩,
            "（一）致使人民法院基于捏造的事实采取财产保全或者行为保全措施的；"⟩,
          .relatedProvision, "第2条第1项保全措施。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 2, "1.2"⟩,
            "（二）致使人民法院开庭审理，干扰正常司法活动的；"⟩,
          .relatedProvision, "第2条第2项开庭审理。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 2, "1.3"⟩,
            "（三）致使人民法院基于捏造的事实作出裁判文书、制作财产分配方案，或者立案执行基于捏造的事实作出的仲裁裁决、公证债权文书的；"⟩,
          .relatedProvision, "第2条第3项裁判文书与财产分配方案。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 2, "1.4"⟩,
            "（四）多次以捏造的事实提起民事诉讼的；"⟩,
          .relatedProvision, "第2条第4项多次提起。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 2, "1.5"⟩,
            "（五）曾因以捏造的事实提起民事诉讼被采取民事诉讼强制措施或者受过刑事追究的；"⟩,
          .relatedProvision, "第2条第5项曾受强制措施或刑事追究。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 2, "1.6"⟩,
            "（六）其他妨害司法秩序或者严重侵害他人合法权益的情形。"⟩,
          .relatedProvision, "第2条第6项兜底情形。"⟩ ]
     conclusion := "区分保全措施、开庭审理、裁判文书或财产分配方案、多次提起、曾受强制措施或刑事追究及其他情形六类入罪结果。"
     scopeNote := "未发生任一情形以 `none` 表示，不构成虚假诉讼罪。" },
   [ .preservationMeasure
   , .courtHearing
   , .adjudicationOrDistribution
   , .repeatedFabricatedSuits
   , .priorSanctioned
   , .otherHarm ]⟩

@[legal_model] def judicialOrderHarmsMapping :
    LegalModel.EnumerationMapping judicialOrderHarms where
  entries :=
    [ ("财产保全或者行为保全措施", [.preservationMeasure])
    , ("开庭审理", [.courtHearing])
    , ("作出裁判文书", [.adjudicationOrDistribution])
    , ("多次以捏造的事实提起民事诉讼", [.repeatedFabricatedSuits])
    , ("民事诉讼强制措施", [.priorSanctioned])
    , ("其他妨害司法秩序", [.otherHarm]) ]

private theorem judicialOrderHarms_anchor :
    judicialOrderHarms.provision =
      ⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 2, "1"⟩ ∧
    judicialOrderHarms.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 2, "1.1"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 2, "1.2"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 2, "1.3"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 2, "1.4"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 2, "1.5"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 2, "1.6"⟩ ] := ⟨rfl, rfl⟩

/-- 虚假诉讼解释第3条“情节严重”核验输入（金额以分计）。 -/
@[legal_model] structure FalseLitigationSeverityFacts where
  preservationTaken : Bool
  preservationLossFen : Nat
  hearingJudgmentOrRepeatedFiling : Bool
  seriousInterferenceOrCredibilityDamage : Bool
  performedOrEnforcedFen : Nat
  creditUnrealizableFen : Nat
  illegallyOccupiedFen : Nat
  othersDetainedOrProsecuted : Bool
  otherSerious : Bool
  deriving DecidableEq, Repr

/-- 虚假诉讼解释第3条：保全致损、自动履行或强制执行、债权无法实现均以一百万元（100_000_000 分）为线，非法占有他人财产以十万元（10_000_000 分）为线的七项“情节严重”事由。 -/
@[legal_model] def art3FalseLitigationSeriousModel :
    LegalModel (FalseLitigationSeverityFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 3, "1"⟩,
       "以捏造的事实提起民事诉讼，有下列情形之一的，应当认定为刑法第三百零七条之一第一款规定的“情节严重”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 3, "1.1"⟩,
            "（一）有本解释第二条第一项情形，造成他人经济损失一百万元以上的；"⟩,
          .relatedProvision, "第3条第1项保全致损一百万元。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 3, "1.2"⟩,
            "（二）有本解释第二条第二项至第四项情形之一，严重干扰正常司法活动或者严重损害司法公信力的；"⟩,
          .relatedProvision, "第3条第2项严重干扰司法活动或损害司法公信力。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 3, "1.3"⟩,
            "（三）致使义务人自动履行生效裁判文书确定的财产给付义务或者人民法院强制执行财产权益，数额达到一百万元以上的；"⟩,
          .relatedProvision, "第3条第3项履行或执行一百万元。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 3, "1.4"⟩,
            "（四）致使他人债权无法实现，数额达到一百万元以上的；"⟩,
          .relatedProvision, "第3条第4项债权无法实现一百万元。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 3, "1.5"⟩,
            "（五）非法占有他人财产，数额达到十万元以上的；"⟩,
          .relatedProvision, "第3条第5项非法占有十万元。"⟩
       , ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 3, "1.6"⟩,
            "（六）致使他人因为不执行人民法院基于捏造的事实作出的判决、裁定，被采取刑事拘留、逮捕措施或者受到刑事追究的；"⟩,
          .relatedProvision, "第3条第6项致使他人被拘留逮捕或受刑事追究。"⟩ ]
     conclusion := "保全措施致他人经济损失一百万元以上，开庭、裁判或多次提起且严重干扰司法活动或损害司法公信力，致使自动履行或强制执行一百万元以上，致使债权无法实现一百万元以上，非法占有他人财产十万元以上，致使他人被刑事拘留、逮捕或受刑事追究，或其他情节严重之一的，属“情节严重”。"
     scopeNote := "各金额门槛分别适用。"
     assumptions := ["一百万元 = 100_000_000 分，十万元 = 10_000_000 分；“以上”含本数。"]
     externalFacts := ["保全措施及损失数额、履行执行与债权不能实现数额、非法占有数额及他人被追究事实。"] },
   fun f =>
     (f.preservationTaken && decide (100_000_000 ≤ f.preservationLossFen)) ||
       (f.hearingJudgmentOrRepeatedFiling && f.seriousInterferenceOrCredibilityDamage) ||
       decide (100_000_000 ≤ f.performedOrEnforcedFen) ||
       decide (100_000_000 ≤ f.creditUnrealizableFen) ||
       decide (10_000_000 ≤ f.illegallyOccupiedFen) ||
       f.othersDetainedOrProsecuted || f.otherSerious⟩

private theorem art3FalseLitigationSeriousModel_anchor :
    art3FalseLitigationSeriousModel.provision =
      ⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 3, "1"⟩ ∧
    art3FalseLitigationSeriousModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 3, "1.1"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 3, "1.2"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 3, "1.3"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 3, "1.4"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 3, "1.5"⟩
      , ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 3, "1.6"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 18（虚假诉讼“情节严重”一百万元与十万元门槛定理）：
1. “情节严重”当且仅当七项事由之一成立；保全致损须以已采取保全措施为前提，开庭、裁判或多次提起须叠加严重干扰司法活动或损害司法公信力；
2. 保全致损、履行或执行、债权无法实现均以 `100_000_000` 分为线（`99_999_999` 分不足），非法占有以 `10_000_000` 分为线，恰为前者的十分之一；
3. 未采取保全措施的，即使他人损失 `100_000_000` 分亦不经第1项达“情节严重”。 -/
theorem false_litigation_serious_thresholds (f : FalseLitigationSeverityFacts) :
    (art3FalseLitigationSeriousModel.expected f = true ↔
      (f.preservationTaken = true ∧ 100_000_000 ≤ f.preservationLossFen) ∨
      (f.hearingJudgmentOrRepeatedFiling = true ∧
        f.seriousInterferenceOrCredibilityDamage = true) ∨
      100_000_000 ≤ f.performedOrEnforcedFen ∨ 100_000_000 ≤ f.creditUnrealizableFen ∨
      10_000_000 ≤ f.illegallyOccupiedFen ∨ f.othersDetainedOrProsecuted = true ∨
      f.otherSerious = true) ∧
    art3FalseLitigationSeriousModel.expected
      ⟨true, 100_000_000, false, false, 0, 0, 0, false, false⟩ = true ∧
    art3FalseLitigationSeriousModel.expected
      ⟨true, 99_999_999, false, false, 0, 0, 0, false, false⟩ = false ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 100_000_000, false, false, 0, 0, 0, false, false⟩ = false ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 0, true, true, 0, 0, 0, false, false⟩ = true ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 0, true, false, 0, 0, 0, false, false⟩ = false ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 0, false, false, 100_000_000, 0, 0, false, false⟩ = true ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 0, false, false, 99_999_999, 99_999_999, 9_999_999, false, false⟩ = false ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 0, false, false, 0, 100_000_000, 0, false, false⟩ = true ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 0, false, false, 0, 0, 10_000_000, false, false⟩ = true ∧
    art3FalseLitigationSeriousModel.expected
      ⟨false, 0, false, false, 0, 0, 0, true, false⟩ = true ∧
    10 * 10_000_000 = 100_000_000 := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, rfl⟩
  rcases f with ⟨p, pl, h, s, e, c, o, d, x⟩
  cases p <;> cases h <;> cases s <;>
    simp [art3FalseLitigationSeriousModel, Bool.or_eq_true, decide_eq_true_eq, or_assoc]

/-- 刑法第307条之一核验输入：捏造方式、第2条入罪结果、情节严重、司法工作人员利用职权共同实施及其是否同时构成其他犯罪、非法占有他人财产或逃避合法债务又构成其他犯罪。 -/
@[legal_model] structure FalseLitigationCase where
  mode : FabricationMode
  harm : Option JudicialOrderHarm
  seriousCircumstances : FactStatus
  judicialOfficerCollusion : Bool
  officerAlsoOtherOffence : Bool
  propertyGrabOrDebtEvasionOtherOffence : Bool
  deriving DecidableEq, Repr

/-- 刑法第307条之一输出：刑档、是否从重处罚、是否须依照处罚较重的规定定罪。 -/
@[legal_model] structure FalseLitigationOutcome where
  band : Option PenaltyBand
  mandatoryHeavierPunishment : Bool
  heavierOffenceComparison : Bool
  deriving DecidableEq, Repr

/-- 刑法第307条之一第1款、第3款、第4款：`[0, 36]` 个月并处或者单处罚金与 `[36, 84]` 个月并处罚金两档，司法工作人员共同实施从重，非法占有财产或逃避债务又构成他罪的择一重罪并从重。 -/
@[legal_model] def art307_1PenaltyModel :
    LegalModel (FalseLitigationCase → FalseLitigationOutcome) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "1"⟩,
       "以捏造的事实提起民事诉讼，妨害司法秩序或者严重侵害他人合法权益的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "3"⟩,
            "有第一款行为，非法占有他人财产或者逃避合法债务，又构成其他犯罪的，依照处罚较重的规定定罪从重处罚。"⟩,
          .relatedProvision, "第307条之一第3款择一重罪并从重。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "4"⟩,
            "司法工作人员利用职权，与他人共同实施前三款行为的，从重处罚；同时构成其他犯罪的，依照处罚较重的规定定罪从重处罚。"⟩,
          .relatedProvision, "第307条之一第4款司法工作人员从重。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "2"⟩,
            "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照前款的规定处罚。"⟩,
          .relatedProvision, "第307条之一第2款单位犯罪双罚。"⟩ ]
     conclusion := "以捏造的事实提起民事诉讼且发生第2条情形之一的，情节严重否定时处 [0, 36] 个月有期徒刑、拘役或者管制并处或者单处罚金，确证时处 [36, 84] 个月有期徒刑并处罚金；司法工作人员利用职权共同实施或非法占有财产、逃避债务又构成他罪的从重处罚；后者或司法工作人员同时构成他罪的依照处罚较重的规定定罪。篡改部分事实或未发生第2条情形的不构成本罪。"
     scopeNote := "单位犯罪对直接责任人员同样适用本模型刑档。"
     assumptions := ["1 年 = 12 个月：3 年 = 36 个月，7 年 = 84 个月。"]
     externalFacts := ["捏造方式、司法秩序受妨害情形、情节严重、司法工作人员身份与利用职权、他罪构成。"] },
   fun c =>
     if fabricatedFactGateModel.expected c.mode && c.harm.isSome then
       ⟨match c.seriousCircumstances with
        | .established => some ⟨36, 84, false, false, .mandatoryFine⟩
        | .negated => some ⟨0, 36, true, true, .optionalOrStandaloneFine⟩
        | .undetermined => none,
        c.judicialOfficerCollusion || c.propertyGrabOrDebtEvasionOtherOffence,
        c.propertyGrabOrDebtEvasionOtherOffence ||
          (c.judicialOfficerCollusion && c.officerAlsoOtherOffence)⟩
     else ⟨none, false, false⟩⟩

private theorem art307_1PenaltyModel_anchor :
    art307_1PenaltyModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "1"⟩ ∧
    art307_1PenaltyModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "4"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 307 1), "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 19（虚假诉讼“捏造事实 + 司法秩序受妨害”双重入罪门槛定理）：
1. 篡改真实纠纷部分案件事实的，无论造成何种司法结果均不构成虚假诉讼罪；
2. 以八类方式捏造事实但未发生第2条任一情形的，不构成本罪；
3. 捏造事实且发生第2条情形的，情节严重否定时处 `[0, 36]` 个月并处或者单处罚金，确证时处 `[36, 84]` 个月并处罚金。 -/
theorem false_litigation_fabrication_and_harm_gate
    (m : FabricationMode) (h : JudicialOrderHarm) (s : FactStatus) (j o p : Bool)
    (hm : m ≠ .partialTamperingOfFacts) :
    art307_1PenaltyModel.expected ⟨.partialTamperingOfFacts, some h, s, j, o, p⟩ =
      ⟨none, false, false⟩ ∧
    art307_1PenaltyModel.expected ⟨m, none, s, j, o, p⟩ = ⟨none, false, false⟩ ∧
    (art307_1PenaltyModel.expected ⟨m, some h, .negated, j, o, p⟩).band =
      some ⟨0, 36, true, true, .optionalOrStandaloneFine⟩ ∧
    (art307_1PenaltyModel.expected ⟨m, some h, .established, j, o, p⟩).band =
      some ⟨36, 84, false, false, .mandatoryFine⟩ ∧
    (art307_1PenaltyModel.expected ⟨m, some h, .undetermined, j, o, p⟩).band = none ∧
    (fabricatedFactGateModel.expected m = true) := by
  revert hm
  cases m <;> cases s <;> simp [art307_1PenaltyModel, fabricatedFactGateModel]

/-- 虚假诉讼解释第9条初犯具结悔过从宽核验输入。 -/
@[legal_model] structure FalseLitigationLeniencyFacts where
  reachesSeriousCircumstances : Bool
  firstOffender : Bool
  repentedInCivilProceeding : Bool
  acceptedCourtDecision : Bool
  refundedOrCompensated : Bool
  isColludingJudicialOfficer : Bool
  deriving DecidableEq, Repr

/-- 虚假诉讼解释第9条：未达情节严重的初犯在民事诉讼中自愿具结悔过、接受处理决定并积极退赃退赔的，可以认定犯罪情节轻微；利用职权共同实施的司法工作人员不适用。 -/
@[legal_model] def art9FalseLitigationLeniencyModel :
    LegalModel (FalseLitigationLeniencyFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 9, "1"⟩,
       "实施刑法第三百零七条之一第一款行为，未达到情节严重的标准，行为人系初犯，在民事诉讼过程中自愿具结悔过，接受人民法院处理决定，积极退赃、退赔的，可以认定为犯罪情节轻微，不起诉或者免予刑事处罚；确有必要判处刑罚的，可以从宽处罚。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2018_17"
              "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
            "2018-10-01", 9, "2"⟩,
            "司法工作人员利用职权，与他人共同实施刑法第三百零七条之一第一款行为的，对司法工作人员不适用本条第一款规定。"⟩,
          .relatedProvision, "第9条第2款司法工作人员排除。"⟩ ]
     conclusion := "未达情节严重、系初犯、自愿具结悔过、接受人民法院处理决定、积极退赃退赔五项同时具备且非利用职权共同实施的司法工作人员时，可以认定犯罪情节轻微，不起诉或者免予刑事处罚。"
     scopeNote := "“可以”型裁量从宽，不排除确有必要时判处刑罚。"
     externalFacts := ["前科、具结悔过、接受处理决定、退赃退赔及司法工作人员身份。"] },
   fun f =>
     !f.reachesSeriousCircumstances && f.firstOffender && f.repentedInCivilProceeding &&
       f.acceptedCourtDecision && f.refundedOrCompensated && !f.isColludingJudicialOfficer⟩

private theorem art9FalseLitigationLeniencyModel_anchor :
    art9FalseLitigationLeniencyModel.provision =
      ⟨.pending "fashi_2018_17"
         "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
       "2018-10-01", 9, "1"⟩ ∧
    art9FalseLitigationLeniencyModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2018_17"
           "最高人民法院、最高人民检察院关于办理虚假诉讼刑事案件适用法律若干问题的解释",
         "2018-10-01", 9, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 20（司法工作人员共同实施从重与初犯从宽排除定理）：
1. 司法工作人员利用职权共同实施的，一律从重处罚，同时构成他罪的须择一重罪；非法占有财产或逃避债务又构成他罪的，同样择一重罪并从重；
2. 两项均不具备时不从重、不择一重罪；
3. 初犯从宽当且仅当五项积极条件全部具备且非利用职权共同实施的司法工作人员；利用职权共同实施的司法工作人员在任何情形下均不适用。 -/
theorem false_litigation_judicial_collusion_and_leniency_bar
    (m : FabricationMode) (h : JudicialOrderHarm) (s : FactStatus) (o : Bool)
    (hm : m ≠ .partialTamperingOfFacts) (f : FalseLitigationLeniencyFacts) :
    (art307_1PenaltyModel.expected ⟨m, some h, s, true, o, false⟩).mandatoryHeavierPunishment =
      true ∧
    (art307_1PenaltyModel.expected ⟨m, some h, s, true, true, false⟩).heavierOffenceComparison =
      true ∧
    (art307_1PenaltyModel.expected ⟨m, some h, s, true, false, false⟩).heavierOffenceComparison =
      false ∧
    (art307_1PenaltyModel.expected ⟨m, some h, s, false, o, true⟩).mandatoryHeavierPunishment =
      true ∧
    (art307_1PenaltyModel.expected ⟨m, some h, s, false, o, true⟩).heavierOffenceComparison =
      true ∧
    (art307_1PenaltyModel.expected ⟨m, some h, s, false, o, false⟩).mandatoryHeavierPunishment =
      false ∧
    (art307_1PenaltyModel.expected ⟨m, some h, s, false, o, false⟩).heavierOffenceComparison =
      false ∧
    (art9FalseLitigationLeniencyModel.expected f = true ↔
      f.reachesSeriousCircumstances = false ∧ f.firstOffender = true ∧
      f.repentedInCivilProceeding = true ∧ f.acceptedCourtDecision = true ∧
      f.refundedOrCompensated = true ∧ f.isColludingJudicialOfficer = false) ∧
    art9FalseLitigationLeniencyModel.expected { f with isColludingJudicialOfficer := true } =
      false := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  iterate 7 (revert hm; cases m <;> simp [art307_1PenaltyModel, fabricatedFactGateModel])
  all_goals
    rcases f with ⟨a, b, c, d, e, g⟩
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> decide

/-- 窝藏、包庇解释第1条、第2条规定的窝藏、包庇行为方式。 -/
@[legal_model, legal_non_action] inductive HarborConduct where
  | providingHidingPlace
  | providingTransportOrPhone
  | providingMoney
  | guarantorAssistingEscape
  | impersonatingOffender
  | falseStatementOfInnocence
  | falseMitigationProof
  deriving DecidableEq, Repr

@[legal_model] def harborConducts : LegalModel (List HarborConduct) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 1, "1"⟩,
       "明知是犯罪的人，为帮助其逃匿，实施下列行为之一的，应当依照刑法第三百一十条第一款的规定，以窝藏罪定罪处罚："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 1, "1.1"⟩,
            "（一）为犯罪的人提供房屋或者其他可以用于隐藏的处所的；"⟩,
          .relatedProvision, "第1条第1款第1项提供隐藏处所。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 1, "1.2"⟩,
            "（二）为犯罪的人提供车辆、船只、航空器等交通工具，或者提供手机等通讯工具的；"⟩,
          .relatedProvision, "第1条第1款第2项提供交通或通讯工具。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 1, "1.3"⟩,
            "（三）为犯罪的人提供金钱的；"⟩,
          .relatedProvision, "第1条第1款第3项提供金钱。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 1, "2"⟩,
            "保证人在犯罪的人取保候审期间，协助其逃匿，或者明知犯罪的人的藏匿地点、联系方式，但拒绝向司法机关提供的，应当依照刑法第三百一十条第一款的规定，对保证人以窝藏罪定罪处罚。"⟩,
          .relatedProvision, "第1条第2款保证人窝藏。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 2, "1.1"⟩,
            "（一）故意顶替犯罪的人欺骗司法机关的；"⟩,
          .relatedProvision, "第2条第1项顶替。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 2, "1.2"⟩,
            "（二）故意向司法机关作虚假陈述或者提供虚假证明，以证明犯罪的人没有实施犯罪行为，或者犯罪的人所实施行为不构成犯罪的；"⟩,
          .relatedProvision, "第2条第2项证明无罪的虚假陈述。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 2, "1.3"⟩,
            "（三）故意向司法机关提供虚假证明，以证明犯罪的人具有法定从轻、减轻、免除处罚情节的；"⟩,
          .relatedProvision, "第2条第3项虚构法定从宽情节。"⟩ ]
     conclusion := "区分提供隐藏处所、提供交通或通讯工具、提供金钱、保证人协助逃匿或拒绝提供藏匿信息、顶替、证明无罪的虚假陈述与虚构法定从宽情节七类行为。"
     scopeNote := "前四类为窝藏，后三类为包庇。" },
   [ .providingHidingPlace
   , .providingTransportOrPhone
   , .providingMoney
   , .guarantorAssistingEscape
   , .impersonatingOffender
   , .falseStatementOfInnocence
   , .falseMitigationProof ]⟩

@[legal_model] def harborConductsMapping :
    LegalModel.EnumerationMapping harborConducts where
  entries :=
    [ ("提供房屋", [.providingHidingPlace])
    , ("提供车辆、船只、航空器", [.providingTransportOrPhone])
    , ("提供金钱", [.providingMoney])
    , ("保证人", [.guarantorAssistingEscape])
    , ("顶替犯罪的人", [.impersonatingOffender])
    , ("作虚假陈述", [.falseStatementOfInnocence])
    , ("法定从轻、减轻、免除处罚情节", [.falseMitigationProof]) ]

private theorem harborConducts_anchor :
    harborConducts.provision =
      ⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 1, "1"⟩ ∧
    harborConducts.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 1, "1.1"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 1, "1.2"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 1, "1.3"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 1, "2"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 2, "1.1"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 2, "1.2"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 2, "1.3"⟩ ] := ⟨rfl, rfl⟩

/-- 窝藏、包庇解释第1条、第2条、第6条、第8条规定的定罪路径。 -/
@[legal_model, legal_non_action] inductive HarborRoute where
  | harboring
  | covering
  | jointCrime
  | mutualCoOffenderExempt
  | acquittalFollowsPredicate
  deriving DecidableEq, Repr

@[legal_model] def harborRoutes : LegalModel (List HarborRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 8, "1"⟩,
       "共同犯罪人之间互相实施的窝藏、包庇行为，不以窝藏、包庇罪定罪处罚，但对共同犯罪以外的犯罪人实施窝藏、包庇行为的，以所犯共同犯罪和窝藏、包庇罪并罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 1, "1"⟩,
            "明知是犯罪的人，为帮助其逃匿，实施下列行为之一的，应当依照刑法第三百一十条第一款的规定，以窝藏罪定罪处罚："⟩,
          .relatedProvision, "第1条以窝藏罪定罪处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 2, "1"⟩,
            "明知是犯罪的人，为帮助其逃避刑事追究，或者帮助其获得从宽处罚，实施下列行为之一的，应当依照刑法第三百一十条第一款的规定，以包庇罪定罪处罚："⟩,
          .relatedProvision, "第2条以包庇罪定罪处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 6, "2"⟩,
            "被窝藏、包庇的人实施的犯罪事实清楚，证据确实、充分，但尚未到案、尚未依法裁判或者因不具有刑事责任能力依法未予追究刑事责任的，不影响窝藏、包庇罪的认定。但是，被窝藏、包庇的人归案后被宣告无罪的，应当依照法定程序宣告窝藏、包庇行为人无罪。"⟩,
          .relatedProvision, "第6条第2款被窝藏人宣告无罪的连带无罪。"⟩ ]
     conclusion := "区分以窝藏罪定罪处罚、以包庇罪定罪处罚、以共同犯罪论处、共同犯罪人之间互相窝藏包庇不另定罪与随被窝藏人宣告无罪五条路径。"
     scopeNote := "事前通谋以共同犯罪论处的依据为刑法第310条第2款。" },
   [ .harboring
   , .covering
   , .jointCrime
   , .mutualCoOffenderExempt
   , .acquittalFollowsPredicate ]⟩

@[legal_model] def harborRoutesMapping :
    LegalModel.EnumerationMapping harborRoutes where
  entries :=
    [ ("以窝藏罪定罪处罚", [.harboring])
    , ("以包庇罪定罪处罚", [.covering])
    , ("共同犯罪", [.jointCrime])
    , ("共同犯罪人之间互相实施", [.mutualCoOffenderExempt])
    , ("宣告窝藏、包庇行为人无罪", [.acquittalFollowsPredicate]) ]

private theorem harborRoutes_anchor :
    harborRoutes.provision =
      ⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 8, "1"⟩ ∧
    harborRoutes.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 1, "1"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 2, "1"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 6, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 窝藏、包庇解释第1条、第2条：行为方式到窝藏罪或包庇罪的归类。 -/
@[legal_model] def harborKindModel : LegalModel (HarborConduct → HarborRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 2, "1"⟩,
       "明知是犯罪的人，为帮助其逃避刑事追究，或者帮助其获得从宽处罚，实施下列行为之一的，应当依照刑法第三百一十条第一款的规定，以包庇罪定罪处罚："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 1, "2"⟩,
            "保证人在犯罪的人取保候审期间，协助其逃匿，或者明知犯罪的人的藏匿地点、联系方式，但拒绝向司法机关提供的，应当依照刑法第三百一十条第一款的规定，对保证人以窝藏罪定罪处罚。"⟩,
          .relatedProvision, "第1条第2款保证人以窝藏罪定罪处罚。"⟩ ]
     conclusion := "顶替、证明无罪的虚假陈述与虚构法定从宽情节归入包庇罪，提供隐藏处所、交通通讯工具、金钱及保证人协助逃匿归入窝藏罪。"
     scopeNote := "第1条第1款第4项、第2条第4项兜底情形按最接近的类别归入。" },
   fun k =>
     match k with
     | .impersonatingOffender => .covering
     | .falseStatementOfInnocence => .covering
     | .falseMitigationProof => .covering
     | _ => .harboring⟩

private theorem harborKindModel_anchor :
    harborKindModel.provision =
      ⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 2, "1"⟩ ∧
    harborKindModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 1, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 窝藏、包庇解释第4条“情节严重”核验输入（“可能被判处”刑期以整月计，并附不予考虑的从宽后刑期）。 -/
@[legal_model] structure HarborSeverityFacts where
  possibleLifeOrDeath : Bool
  nationalSecurityTerrorOrMafiaLeader : Bool
  criminalGroupRingleader : Bool
  possibleTermMonths : Nat
  reoffendedIntentionallyDuringHarbor : Bool
  newCrimePossibleMonths : Nat
  multipleTimesOrPersons : Bool
  otherSerious : Bool
  monthsAfterLeniencyCredits : Nat
  deriving DecidableEq, Repr

/-- 窝藏、包庇解释第4条：无期徒刑以上、危害国家安全恐怖主义极端主义或黑社会性质组织者领导者及犯罪集团首要分子可能判处十年（120 个月）以上、窝藏期间再犯故意犯罪新罪可能判处五年（60 个月）以上、多次或多名等“情节严重”事由；“可能被判处”不考虑自首、立功、认罪认罚等从宽情节。 -/
@[legal_model] def art4HarborSeriousModel : LegalModel (HarborSeverityFacts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 4, "1"⟩,
       "窝藏、包庇犯罪的人，具有下列情形之一的，应当认定为刑法第三百一十条第一款规定的“情节严重”："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 4, "1.1"⟩,
            "（一）被窝藏、包庇的人可能被判处无期徒刑以上刑罚的；"⟩,
          .relatedProvision, "第4条第1款第1项无期徒刑以上。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 4, "1.2"⟩,
            "（二）被窝藏、包庇的人犯危害国家安全犯罪、恐怖主义或者极端主义犯罪，或者系黑社会性质组织犯罪的组织者、领导者，且可能被判处十年有期徒刑以上刑罚的；"⟩,
          .relatedProvision, "第4条第1款第2项特定犯罪且十年以上。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 4, "1.3"⟩,
            "（三）被窝藏、包庇的人系犯罪集团的首要分子，且可能被判处十年有期徒刑以上刑罚的；"⟩,
          .relatedProvision, "第4条第1款第3项犯罪集团首要分子且十年以上。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 4, "1.4"⟩,
            "（四）被窝藏、包庇的人在被窝藏、包庇期间再次实施故意犯罪，且新罪可能被判处五年有期徒刑以上刑罚的；"⟩,
          .relatedProvision, "第4条第1款第4项窝藏期间再犯且新罪五年以上。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 4, "1.5"⟩,
            "（五）多次窝藏、包庇犯罪的人，或者窝藏、包庇多名犯罪的人的；"⟩,
          .relatedProvision, "第4条第1款第5项多次或多名。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 4, "2"⟩,
            "前款所称“可能被判处”刑罚，是指根据被窝藏、包庇的人所犯罪行，在不考虑自首、立功、认罪认罚等从宽处罚情节时应当依法判处的刑罚。"⟩,
          .authoritativeInterpretation, "第4条第2款“可能被判处”不考虑从宽情节。"⟩ ]
     conclusion := "被窝藏、包庇的人可能被判处无期徒刑以上，或系危害国家安全、恐怖主义、极端主义犯罪人、黑社会性质组织组织者领导者、犯罪集团首要分子且可能被判处 120 个月以上，或在被窝藏期间再犯故意犯罪且新罪可能被判处 60 个月以上，或多次、多名，或其他情节严重之一的，属“情节严重”；一律以不考虑自首、立功、认罪认罚等从宽情节的刑期为准。"
     scopeNote := "普通被窝藏人可能被判处的刑期本身不构成独立的“情节严重”事由。"
     assumptions := ["十年 = 120 个月，五年 = 60 个月；“以上”含本数。"]
     externalFacts := ["被窝藏人所犯罪行、可能判处的刑罚、身份、再犯事实及次数人数。"] },
   fun f =>
     f.possibleLifeOrDeath ||
       ((f.nationalSecurityTerrorOrMafiaLeader || f.criminalGroupRingleader) &&
         decide (120 ≤ f.possibleTermMonths)) ||
       (f.reoffendedIntentionallyDuringHarbor && decide (60 ≤ f.newCrimePossibleMonths)) ||
       f.multipleTimesOrPersons || f.otherSerious⟩

private theorem art4HarborSeriousModel_anchor :
    art4HarborSeriousModel.provision =
      ⟨.pending "fashi_2021_16"
         "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
       "2021-08-11", 4, "1"⟩ ∧
    art4HarborSeriousModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 4, "1.1"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 4, "1.2"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 4, "1.3"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 4, "1.4"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 4, "1.5"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 4, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 21（窝藏、包庇“情节严重”无期—十年—五年阶梯与不计从宽定理）：
1. “情节严重”当且仅当五项事由之一成立；十年门槛仅适用于特定犯罪人与犯罪集团首要分子，五年门槛仅适用于窝藏期间再犯的新罪；
2. 边界：特定犯罪人 `119` 个月不足而 `120` 个月即足；新罪 `59` 个月不足而 `60` 个月即足；普通被窝藏人即使可能被判处 `180` 个月亦不独立构成“情节严重”；
3. 自首、立功、认罪认罚后的刑期对认定无任何影响。 -/
theorem harboring_serious_life_ten_five_year_ladder (f : HarborSeverityFacts) (n : Nat) :
    (art4HarborSeriousModel.expected f = true ↔
      f.possibleLifeOrDeath = true ∨
      ((f.nationalSecurityTerrorOrMafiaLeader = true ∨ f.criminalGroupRingleader = true) ∧
        120 ≤ f.possibleTermMonths) ∨
      (f.reoffendedIntentionallyDuringHarbor = true ∧ 60 ≤ f.newCrimePossibleMonths) ∨
      f.multipleTimesOrPersons = true ∨ f.otherSerious = true) ∧
    art4HarborSeriousModel.expected { f with monthsAfterLeniencyCredits := n } =
      art4HarborSeriousModel.expected f ∧
    art4HarborSeriousModel.expected
      ⟨false, true, false, 119, false, 0, false, false, 0⟩ = false ∧
    art4HarborSeriousModel.expected
      ⟨false, true, false, 120, false, 0, false, false, 0⟩ = true ∧
    art4HarborSeriousModel.expected
      ⟨false, false, true, 120, false, 0, false, false, 0⟩ = true ∧
    art4HarborSeriousModel.expected
      ⟨false, false, false, 180, false, 0, false, false, 0⟩ = false ∧
    art4HarborSeriousModel.expected
      ⟨false, false, false, 0, true, 59, false, false, 0⟩ = false ∧
    art4HarborSeriousModel.expected
      ⟨false, false, false, 0, true, 60, false, false, 0⟩ = true ∧
    art4HarborSeriousModel.expected
      ⟨false, false, false, 0, false, 60, false, false, 0⟩ = false ∧
    art4HarborSeriousModel.expected
      ⟨true, false, false, 0, false, 0, false, false, 0⟩ = true ∧
    art4HarborSeriousModel.expected
      ⟨false, false, false, 0, false, 0, true, false, 0⟩ = true := by
  refine ⟨?_, rfl, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide⟩
  rcases f with ⟨l, s, g, m, r, nm, mu, o, a⟩
  cases l <;> cases s <;> cases g <;> cases r <;>
    simp [art4HarborSeriousModel, Bool.or_eq_true, decide_eq_true_eq, or_assoc]

/-- 刑法第310条核验输入：行为方式、明知、帮助逃匿或逃避追究的目的、事前通谋、共同犯罪人之间互相窝藏包庇、被窝藏人归案后被宣告无罪、情节严重。 -/
@[legal_model] structure HarborCase where
  conduct : HarborConduct
  knowing : FactStatus
  purposeToHelpEscapeOrEvade : FactStatus
  priorConspiracy : Bool
  mutualCoOffenders : Bool
  harboredPersonAcquitted : Bool
  seriousCircumstances : Bool
  deriving DecidableEq, Repr

/-- 刑法第310条处理结果：定罪路径与本罪刑档。 -/
@[legal_model] structure HarborOutcome where
  route : Option HarborRoute
  band : Option PenaltyBand
  deriving DecidableEq, Repr

/-- 刑法第310条 × 窝藏、包庇解释第1条第3款、第5条、第6条、第8条：事前通谋以共同犯罪论处，共同犯罪人之间互相窝藏包庇不另定罪，被窝藏人宣告无罪的连带无罪，明知与目的均确证时 `[0, 36]` / `[36, 120]` 个月两档。 -/
@[legal_model] def art310HarborModel : LegalModel (HarborCase → HarborOutcome) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 310, "1"⟩,
       "明知是犯罪的人而为其提供隐藏处所、财物，帮助其逃匿或者作假证明包庇的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 310, "2"⟩,
            "犯前款罪，事前通谋的，以共同犯罪论处。"⟩,
          .relatedProvision, "第310条第2款事前通谋以共同犯罪论处。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 1, "3"⟩,
            "虽然为犯罪的人提供隐藏处所、财物，但不是出于帮助犯罪的人逃匿的目的，不以窝藏罪定罪处罚；对未履行法定报告义务的行为人，依法移送有关主管机关给予行政处罚。"⟩,
          .authoritativeInterpretation, "第1条第3款欠缺帮助逃匿目的不定罪。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 5, "3"⟩,
            "行为人虽然实施了提供隐藏处所、财物等行为，但现有证据不能证明行为人知道犯罪的人实施了犯罪行为的，不能认定为刑法第三百一十条第一款规定的“明知”。"⟩,
          .authoritativeInterpretation, "第5条第3款“明知”不能证明时不定罪。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 6, "2"⟩,
            "被窝藏、包庇的人实施的犯罪事实清楚，证据确实、充分，但尚未到案、尚未依法裁判或者因不具有刑事责任能力依法未予追究刑事责任的，不影响窝藏、包庇罪的认定。但是，被窝藏、包庇的人归案后被宣告无罪的，应当依照法定程序宣告窝藏、包庇行为人无罪。"⟩,
          .authoritativeInterpretation, "第6条第2款连带无罪。"⟩
       , ⟨⟨⟨.pending "fashi_2021_16"
              "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
            "2021-08-11", 8, "1"⟩,
            "共同犯罪人之间互相实施的窝藏、包庇行为，不以窝藏、包庇罪定罪处罚，但对共同犯罪以外的犯罪人实施窝藏、包庇行为的，以所犯共同犯罪和窝藏、包庇罪并罚。"⟩,
          .authoritativeInterpretation, "第8条共同犯罪人之间互相窝藏包庇不另定罪。"⟩ ]
     conclusion := "事前通谋的一律以共同犯罪论处；共同犯罪人之间互相窝藏、包庇的不另定窝藏、包庇罪；被窝藏、包庇的人归案后被宣告无罪的，宣告行为人无罪；否则明知与帮助逃匿或逃避追究的目的均确证时，按行为方式以窝藏罪或包庇罪处 [0, 36] 个月有期徒刑、拘役或者管制，情节严重的处 [36, 120] 个月有期徒刑，两档均不配置罚金。"
     scopeNote := "被窝藏人尚未到案、尚未裁判或无刑事责任能力未被追究的，不影响本罪认定。"
     assumptions := ["1 年 = 12 个月：3 年 = 36 个月，10 年 = 120 个月。"]
     externalFacts := ["行为方式、明知、目的、事前通谋、共同犯罪关系、被窝藏人裁判结果与情节严重。"] },
   fun c =>
     if c.priorConspiracy then ⟨some .jointCrime, none⟩
     else if c.mutualCoOffenders then ⟨some .mutualCoOffenderExempt, none⟩
     else if c.harboredPersonAcquitted then ⟨some .acquittalFollowsPredicate, none⟩
     else if c.knowing = .established ∧ c.purposeToHelpEscapeOrEvade = .established then
       ⟨some (harborKindModel.expected c.conduct),
        if c.seriousCircumstances then some ⟨36, 120, false, false, .noFine⟩
        else some ⟨0, 36, true, true, .noFine⟩⟩
     else ⟨none, none⟩⟩

private theorem art310HarborModel_anchor :
    art310HarborModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 310, "1"⟩ ∧
    art310HarborModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 310, "2"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 1, "3"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 5, "3"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 6, "2"⟩
      , ⟨.pending "fashi_2021_16"
           "最高人民法院、最高人民检察院关于办理窝藏、包庇刑事案件适用法律若干问题的解释",
         "2021-08-11", 8, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 22（事前通谋转共同犯罪与窝藏包庇路径优先级定理）：
1. 事前通谋的，无论明知、目的、共同犯罪关系或被窝藏人裁判结果如何，一律以共同犯罪论处且不返回本罪刑档；
2. 无事前通谋时，共同犯罪人之间互相窝藏包庇的不另定罪，被窝藏人宣告无罪的连带宣告无罪；
3. 其余情形下，明知或帮助逃匿、逃避追究的目的任一未确证的不定罪；两者确证时，提供房屋、交通工具、金钱及保证人协助逃匿以窝藏罪、顶替与虚假证明以包庇罪处罚，基本档 `[0, 36]` 个月、情节严重档 `[36, 120]` 个月。 -/
theorem harboring_prior_conspiracy_and_route_priority
    (k : HarborConduct) (kn pu : FactStatus) (mu ac s : Bool) :
    art310HarborModel.expected ⟨k, kn, pu, true, mu, ac, s⟩ = ⟨some .jointCrime, none⟩ ∧
    art310HarborModel.expected ⟨k, kn, pu, false, true, ac, s⟩ =
      ⟨some .mutualCoOffenderExempt, none⟩ ∧
    art310HarborModel.expected ⟨k, kn, pu, false, false, true, s⟩ =
      ⟨some .acquittalFollowsPredicate, none⟩ ∧
    art310HarborModel.expected ⟨k, .negated, pu, false, false, false, s⟩ = ⟨none, none⟩ ∧
    art310HarborModel.expected ⟨k, .undetermined, pu, false, false, false, s⟩ = ⟨none, none⟩ ∧
    art310HarborModel.expected ⟨k, kn, .negated, false, false, false, s⟩ = ⟨none, none⟩ ∧
    art310HarborModel.expected ⟨.providingHidingPlace, .established, .established, false, false,
      false, false⟩ = ⟨some .harboring, some ⟨0, 36, true, true, .noFine⟩⟩ ∧
    art310HarborModel.expected ⟨.guarantorAssistingEscape, .established, .established, false,
      false, false, true⟩ = ⟨some .harboring, some ⟨36, 120, false, false, .noFine⟩⟩ ∧
    art310HarborModel.expected ⟨.impersonatingOffender, .established, .established, false,
      false, false, false⟩ = ⟨some .covering, some ⟨0, 36, true, true, .noFine⟩⟩ ∧
    art310HarborModel.expected ⟨.falseMitigationProof, .established, .established, false,
      false, false, true⟩ = ⟨some .covering, some ⟨36, 120, false, false, .noFine⟩⟩ ∧
    (harborKindModel.expected k = .covering ↔
      k = .impersonatingOffender ∨ k = .falseStatementOfInnocence ∨
        k = .falseMitigationProof) := by
  refine ⟨rfl, rfl, rfl, ?_, ?_, ?_, rfl, rfl, rfl, rfl, ?_⟩
  · cases pu <;> rfl
  · cases pu <;> rfl
  · cases kn <;> rfl
  · cases k <;> decide

/-! ## 5. 跨罪名法定刑配置对照 -/

/-- 定理 23（妨害社会管理秩序八罪罚金配置与有期徒刑上限对照矩阵）：
1. 罚金方式五分：第277条第1款选择性单处罚金、第277条第5款与第292条、第293条第1款、第310条不配置罚金、第284条之一第4款与第291条之二并处或者单处罚金、第293条第2款可以并处罚金、第303条必并处罚金；
2. 基本档有期徒刑上限依次为：代替考试罪 `0`、高空抛物罪 `12`、妨害公务罪与袭警罪及聚众斗殴罪与窝藏包庇罪及组织考试作弊罪与虚假诉讼罪与赌博罪 `36`、寻衅滋事罪与开设赌场罪 `60` 个月；
3. 加重档上限中，聚众斗殴罪与窝藏、包庇罪（`120`）高于袭警罪、考试作弊罪与虚假诉讼罪（`84`）。 -/
theorem public_order_penalty_regime_matrix :
    art277PenaltyModel.expected ⟨.obstructStateOrganStaff, .established, .negated, .negated⟩ =
      some ⟨0, 36, true, true, .alternativeFine⟩ ∧
    art277PenaltyModel.expected ⟨.assaultPolice, .established, .negated, .negated⟩ =
      some ⟨0, 36, true, true, .noFine⟩ ∧
    art284_1PenaltyModel.expected ⟨.collegeEntrance, .substituteTaker, .negated⟩ =
      some ⟨0, 0, true, true, .optionalOrStandaloneFine⟩ ∧
    art291_2HighAltitudeModel.expected ⟨true, .established, none⟩ =
      some ⟨0, 12, true, true, .optionalOrStandaloneFine⟩ ∧
    (art292AffrayModel.expected ⟨some .ringleader, false, false, false, false, false⟩).band =
      some ⟨0, 36, true, true, .noFine⟩ ∧
    (art292AffrayModel.expected ⟨some .activeParticipant, false, false, false, true, false⟩).band =
      some ⟨36, 120, false, false, .noFine⟩ ∧
    art293SentencingModel.expected ⟨true, false, 0⟩ = some ⟨0, 60, true, true, .noFine⟩ ∧
    art293SentencingModel.expected ⟨true, true, 3⟩ =
      some ⟨60, 120, false, false, .discretionaryFine⟩ ∧
    art303PenaltyModel.expected ⟨.gatheringGambling, .negated, .negated⟩ =
      some ⟨0, 36, true, true, .mandatoryFine⟩ ∧
    art303PenaltyModel.expected ⟨.operatingCasino, .negated, .negated⟩ =
      some ⟨0, 60, true, true, .mandatoryFine⟩ ∧
    (art307_1PenaltyModel.expected
      ⟨.fabricatedDebtRelation, some .courtHearing, .negated, false, false, false⟩).band =
      some ⟨0, 36, true, true, .optionalOrStandaloneFine⟩ ∧
    (art307_1PenaltyModel.expected
      ⟨.fabricatedDebtRelation, some .courtHearing, .established, false, false, false⟩).band =
      some ⟨36, 84, false, false, .mandatoryFine⟩ ∧
    (art310HarborModel.expected
      ⟨.providingMoney, .established, .established, false, false, false, true⟩).band =
      some ⟨36, 120, false, false, .noFine⟩ ∧
    (0 < 12 ∧ 12 < 36 ∧ 36 < 60 ∧ 84 < 120) := by
  decide

/-- 实务校准：在法律规定的国家考试中替人参加高考的被告人仅可处拘役或者管制（零有期徒刑），
而组织 30 人次作弊的被告人因“情节严重”进入 `[36, 84]` 个月；同一行为人强拿硬要 1000 元即达寻衅滋事“情节严重”，
组织 3 人赌博抽头 5000 元即属“聚众赌博”，窝藏可能被判处 10 年有期徒刑的犯罪集团首要分子即属“情节严重”。 -/
private theorem typicalCase_publicOrder_calibration :
    art284_1PenaltyModel.expected ⟨.collegeEntrance, .substituteTaker, .negated⟩ =
      some ⟨0, 0, true, true, .optionalOrStandaloneFine⟩ ∧
    art2OrganizingSeriousModel.expected
      ⟨.professionalQualification, false, false, false, false, 30, 0, 0, false⟩ = true ∧
    art284_1PenaltyModel.expected ⟨.professionalQualification, .organizingCheating, .established⟩ =
      some ⟨36, 84, false, false, .mandatoryFine⟩ ∧
    art4QuarrelPropertyModel.expected ⟨100_000, 0, false, false, false, false, false⟩ = true ∧
    art1GatheringGamblingModel.expected
      ⟨true, 3, 500_000, 0, 0, 0, false, false, false⟩ = true ∧
    art4HarborSeriousModel.expected
      ⟨false, false, true, 120, false, 0, false, false, 36⟩ = true := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.PublicOrderAndJudicialIntegrity
