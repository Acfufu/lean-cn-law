import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import Init.Data.List.Perm

/-!
# 刑法分则第九章：渎职罪体系、因果损失阶梯、受贿并罚二元性与专门监管渎职核验

本模块对《中华人民共和国刑法》（`cn_08_001`，`2024-03-01` 现行有效版）第九十三条、第九十九条、
第三百九十七条（第一款、第二款）、第三百九十八条（第一款、第二款）、第三百九十九条（第一款至第四款）、
第四百条（第一款、第二款）、第四百零二条、第四百零八条、第四百零八条之一，以及
《最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）》
（`.pending "fashi_2012_18" "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）"`，
`2013-01-09` 施行版，第一条至第十条全文）建立纯内核形式化语义模型与机器可核验证明：

1. **主体范围、受委托行使国家行政管理职权与“集体研究”责任分解**（《刑法》第93条、第397条、第398条第2款 ×
   《解释（一）》第5条、第7条）：
   区分国家机关工作人员、依法或受委托行使国家行政管理职权的公司企业事业单位人员、非国家机关共犯，
   以及第398条第2款泄露国家秘密的非国家机关单独主体例外；核验“集体研究”中负有责任人员与提出反对意见的
   具体执行人员的刑事责任边界。
2. **伤亡折算线性等价定理、经济损失五倍阶梯、立案时间截断与追诉时效起算**（《刑法》第99条 ×
   《解释（一）》第1条第1款、第1条第2款、第6条、第8条）：
   证明第1条第1款第（一）项五种伤亡组合在自然数三元组 `(deaths, serious, minor)` 上精确等价于
   `1 ≤ deaths ∨ 9 ≤ 3 * serious + minor`；对比第1条第2款第（一）项“规定人数3倍以上”逐项三倍与
   加权三倍的包含关系及离散化缺口 `(0, 8, 3)`；以精确“分”为单位核验 `30_000_000` 分（30万元）与
   `150_000_000` 分（150万元，恰为5倍）的边界、瞒报谎报致损扩大的跨档升级、第8条分项互斥净损口径与含挽损费用审计总额口径的等价条件（确保必要挽损支出仅计一次）、全称分档定理与“立案后挽回经济损失不予扣减仅作酌定从轻”不变性定理，以及第6条以最后一个危害结果发生日为准的追诉期限起算规则。
3. **第397条普通渎职与徇私舞弊渎职的非对称量刑跃迁及第2条双向特别法回落机制**（《刑法》第397条第1—2款、
   第402条 × 《解释（一）》第2条第1—2款）：
   核验普通档 `[0, 36]` / `[36, 84]` 个月与徇私舞弊档 `[0, 60]` / `[60, 120]` 个月的非对称跃迁（基本档上限
   `+24` 个月、特别严重档上限 `+36` 个月），证明触犯第398—419条专门罪名时优先适用专门规定，而因欠缺“徇私舞弊”
   不构成第402条专门罪名但已达第397条第1款“重大损失”时依法回落至滥用职权罪或玩忽职守罪，消除定罪空白。
4. **受贿 × 渎职的著名二元处断结构与共谋犯罪三阶分流**（《解释（一）》第3条、第4条 × 《刑法》第399条第1—4款）：
   证明同一 `(受贿罪, 渎职犯罪)` 组合在第397、398、400、402、408、408之一条下强制实行**数罪并罚**，
   而在第399条第1—3款司法渎职下依第399条第4款“除刑法另有规定外”强制实行**择一重罪处断**，并给出宣告刑合并上限的
   严格不等式与第4条共谋帮助犯罪的三阶分流定理。
5. **专门渎职罪名横向结构对比与食品药品从严治理规则**（《刑法》第398、400、402、408、408之一条 ×
   《解释（一）》第9条、第10条）：
   对比第398条故意/过失同档与非国家机关主体扩展、第400条私放在押人员（三档至十年以上）与失职致脱逃（二档跨
   `[36, 120]` 个月）、第408条环境监管失职（单档 `0–36` 个月）与《刑法修正案（八）》第408条之一食品药品监管渎职
   （无须徇私舞弊即升格为 `0–60` / `60–120` 个月、徇私舞弊从重处罚），并汇总“徇私舞弊”在第九章中的三元规范功能
   以及《解释（一）》第9条从严惩处、第10条司法解释冲突适用规则。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.MalfeasanceInOffice

open CnLaw CnLaw.LawSource CnLaw.LegalModel CnLaw.Organization

/-! ## 1. 主体范围、受委托行使行政管理职权与“集体研究”责任分解 -/

/-- 第九章渎职犯罪及关联总则条款中的法定主体身份类别。 -/
@[legal_model, legal_non_action] inductive MalfeasanceSubjectRole where
  | stateOrganStaff
  | statutoryPublicDutyStaff
  | judicialStaff
  | adminEnforcementStaff
  | nonStateOrganPerson
  deriving DecidableEq, Repr

@[legal_model] def malfeasanceSubjectRoles : LegalModel (List MalfeasanceSubjectRole) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩,
       "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 93, "2"⟩,
            "国有公司、企业、事业单位、人民团体中从事公务的人员和国家机关、国有公司、企业、事业单位委派到非国有公司、企业、事业单位、社会团体从事公务的人员，以及其他依照法律从事公务的人员，以国家工作人员论。"⟩,
          .relatedProvision, "第93条第2款准国家工作人员与依照法律从事公务的人员范围。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩,
            "非国家机关工作人员犯前款罪的，依照前款的规定酌情处罚。"⟩,
          .relatedProvision, "第398条第2款非国家机关工作人员泄露国家秘密主体规定。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩,
            "司法工作人员徇私枉法、徇情枉法，对明知是无罪的人而使他受追诉、对明知是有罪的人而故意包庇不使他受追诉，或者在刑事审判活动中故意违背事实和法律作枉法裁判的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩,
          .relatedProvision, "第399条第1款司法工作人员专门主体规定。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩,
            "行政执法人员徇私舞弊，对依法应当移交司法机关追究刑事责任的不移交，情节严重的，处三年以下有期徒刑或者拘役；造成严重后果的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第402条行政执法人员专门主体规定。"⟩ ]
     conclusion := "按刑法总则第93条与分则第九章各条识别国家机关工作人员、依照法律从事公务的人员、司法工作人员、行政执法人员与非国家机关工作人员五类主体。"
     scopeNote := "仅作主体身份分类，具体是否受委托行使国家行政管理职权或构成共犯由专门规则另行核定。" },
   [ .stateOrganStaff
   , .statutoryPublicDutyStaff
   , .judicialStaff
   , .adminEnforcementStaff
   , .nonStateOrganPerson ]⟩

@[legal_model] def malfeasanceSubjectRolesMapping :
    LegalModel.EnumerationMapping malfeasanceSubjectRoles where
  entries :=
    [ ("国家机关工作人员", [.stateOrganStaff])
    , ("依照法律从事公务的人员", [.statutoryPublicDutyStaff])
    , ("司法工作人员", [.judicialStaff])
    , ("行政执法人员", [.adminEnforcementStaff])
    , ("非国家机关工作人员", [.nonStateOrganPerson]) ]

private theorem malfeasanceSubjectRoles_anchor :
    malfeasanceSubjectRoles.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩ ∧
    malfeasanceSubjectRoles.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 93, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第5条、第7条中的受托行政管理职权及集体决策层级角色。 -/
@[legal_model, legal_non_action] inductive DelegatedOrCollectiveRole where
  | delegatedCorpOrInstStaff
  | organChiefOfficial
  | collectiveResponsibleOfficial
  | concreteExecutor
  deriving DecidableEq, Repr

@[legal_model] def delegatedCollectiveRoles : LegalModel (List DelegatedOrCollectiveRole) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 7, "1"⟩,
       "依法或者受委托行使国家行政管理职权的公司、企业、事业单位的工作人员，在行使行政管理职权时滥用职权或者玩忽职守，构成犯罪的，应当依照《全国人民代表大会常务委员会关于〈中华人民共和国刑法〉第九章渎职罪主体适用问题的解释》的规定，适用渎职罪的规定追究刑事责任。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 5, "1"⟩,
            "国家机关负责人员违法决定，或者指使、授意、强令其他国家机关工作人员违法履行职务或者不履行职务，构成刑法分则第九章规定的渎职犯罪的，应当依法追究刑事责任。"⟩,
          .relatedProvision, "第5条第1款国家机关负责人员违法决定或指使授意强令责任。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 5, "2"⟩,
            "以“集体研究”形式实施的渎职犯罪，应当依照刑法分则第九章的规定追究国家机关负有责任的人员的刑事责任。对于具体执行人员，应当在综合认定其行为性质、是否提出反对意见、危害结果大小等情节的基础上决定是否追究刑事责任和应当判处的刑罚。"⟩,
          .relatedProvision, "第5条第2款集体研究负有责任人员与具体执行人员区分。"⟩ ]
     conclusion := "识别依法或受委托行使国家行政管理职权的企事业单位人员，以及违法决定或集体研究中的负责人员、负有责任人员与具体执行人员。"
     scopeNote := "受托主体限于在行使国家行政管理职权时实施的滥用职权或玩忽职守行为。" },
   [ .delegatedCorpOrInstStaff
   , .organChiefOfficial
   , .collectiveResponsibleOfficial
   , .concreteExecutor ]⟩

@[legal_model] def delegatedCollectiveRolesMapping :
    LegalModel.EnumerationMapping delegatedCollectiveRoles where
  entries :=
    [ ("事业单位的工作人员", [.delegatedCorpOrInstStaff])
    , ("国家机关负责人员", [.organChiefOfficial])
    , ("国家机关负有责任的人员", [.collectiveResponsibleOfficial])
    , ("具体执行人员", [.concreteExecutor]) ]

private theorem delegatedCollectiveRoles_anchor :
    delegatedCollectiveRoles.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 7, "1"⟩ ∧
    delegatedCollectiveRoles.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 5, "1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 5, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 第九章各渎职罪名中的主观罪过与行为样态要素。 -/
@[legal_model, legal_non_action] inductive ConductFaultMode where
  | abuseOfPower
  | derelictionOfDuty
  | venalMalpractice
  | judicialPerversion
  | intentional
  | negligent
  | grossIrresponsibility
  deriving DecidableEq, Repr

@[legal_model] def conductFaultModes : LegalModel (List ConductFaultMode) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩,
       "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 397, "2"⟩,
            "国家机关工作人员徇私舞弊，犯前款罪的，处五年以下有期徒刑或者拘役；情节特别严重的，处五年以上十年以下有期徒刑。本法另有规定的，依照规定。"⟩,
          .relatedProvision, "第397条第2款徇私舞弊加重情形。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 398, "1"⟩,
            "国家机关工作人员违反保守国家秘密法的规定，故意或者过失泄露国家秘密，情节严重的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第398条第1款故意与过失并列规定。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩,
            "司法工作人员徇私枉法、徇情枉法，对明知是无罪的人而使他受追诉、对明知是有罪的人而故意包庇不使他受追诉，或者在刑事审判活动中故意违背事实和法律作枉法裁判的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩,
          .relatedProvision, "第399条第1款徇私枉法规定。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 400, "2"⟩,
            "司法工作人员由于严重不负责任，致使在押的犯罪嫌疑人、被告人或者罪犯脱逃，造成严重后果的，处三年以下有期徒刑或者拘役；造成特别严重后果的，处三年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第400条第2款严重不负责任过失样态。"⟩ ]
     conclusion := "区分滥用职权、玩忽职守、徇私舞弊、徇私枉法、故意、过失与严重不负责任七项法定行为或罪过要素。"
     scopeNote := "各专门条文对是否要求徇私舞弊或涵盖故意、过失有不同组合。" },
   [ .abuseOfPower
   , .derelictionOfDuty
   , .venalMalpractice
   , .judicialPerversion
   , .intentional
   , .negligent
   , .grossIrresponsibility ]⟩

@[legal_model] def conductFaultModesMapping :
    LegalModel.EnumerationMapping conductFaultModes where
  entries :=
    [ ("滥用职权", [.abuseOfPower])
    , ("玩忽职守", [.derelictionOfDuty])
    , ("徇私舞弊", [.venalMalpractice])
    , ("徇私枉法", [.judicialPerversion])
    , ("故意", [.intentional])
    , ("过失", [.negligent])
    , ("严重不负责任", [.grossIrresponsibility]) ]

private theorem conductFaultModes_anchor :
    conductFaultModes.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩ ∧
    conductFaultModes.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 397, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 398, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 400, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 本模块核验的刑法分则第九章一般与专门渎职罪名条款。 -/
@[legal_model, legal_non_action] inductive MalfeasanceOffence where
  | abuseOfPower397
  | derelictionOfDuty397
  | stateSecrets398Para1
  | stateSecretsNonOrgan398Para2
  | judicialPerversionCriminal399Para1
  | civilAdminPerversion399Para2
  | executionMalfeasance399Para3
  | releasingDetainee400Para1
  | detaineeEscapeNegligence400Para2
  | nonTransferCriminalCase402
  | envPollutionNegligence408
  | foodDrugMalfeasance408_1
  deriving DecidableEq, Repr

@[legal_model] def malfeasanceOffences : LegalModel (List MalfeasanceOffence) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩,
       "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 398, "1"⟩,
            "国家机关工作人员违反保守国家秘密法的规定，故意或者过失泄露国家秘密，情节严重的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第398条第1款故意或过失泄露国家秘密罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩,
            "非国家机关工作人员犯前款罪的，依照前款的规定酌情处罚。"⟩,
          .relatedProvision, "第398条第2款非国家机关工作人员泄露国家秘密。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩,
            "司法工作人员徇私枉法、徇情枉法，对明知是无罪的人而使他受追诉、对明知是有罪的人而故意包庇不使他受追诉，或者在刑事审判活动中故意违背事实和法律作枉法裁判的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩,
          .relatedProvision, "第399条第1款徇私枉法罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "2"⟩,
            "在民事、行政审判活动中故意违背事实和法律作枉法裁判，情节严重的，处五年以下有期徒刑或者拘役；情节特别严重的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第399条第2款民事、行政枉法裁判罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "3"⟩,
            "在执行判决、裁定活动中，严重不负责任或者滥用职权，不依法采取诉讼保全措施、不履行法定执行职责，或者违法采取诉讼保全措施、强制执行措施，致使当事人或者其他人的利益遭受重大损失的，处五年以下有期徒刑或者拘役；致使当事人或者其他人的利益遭受特别重大损失的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第399条第3款执行判决、裁定失职罪与执行判决、裁定滥用职权罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 400, "1"⟩,
            "司法工作人员私放在押的犯罪嫌疑人、被告人或者罪犯的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩,
          .relatedProvision, "第400条第1款私放在押人员罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 400, "2"⟩,
            "司法工作人员由于严重不负责任，致使在押的犯罪嫌疑人、被告人或者罪犯脱逃，造成严重后果的，处三年以下有期徒刑或者拘役；造成特别严重后果的，处三年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第400条第2款失职致使在押人员脱逃罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩,
            "行政执法人员徇私舞弊，对依法应当移交司法机关追究刑事责任的不移交，情节严重的，处三年以下有期徒刑或者拘役；造成严重后果的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第402条徇私舞弊不移交刑事案件罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 408, "1"⟩,
            "负有环境保护监督管理职责的国家机关工作人员严重不负责任，导致发生重大环境污染事故，致使公私财产遭受重大损失或者造成人身伤亡的严重后果的，处三年以下有期徒刑或者拘役。"⟩,
          .relatedProvision, "第408条环境监管失职罪。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩,
            "负有食品药品安全监督管理职责的国家机关工作人员，滥用职权或者玩忽职守，有下列情形之一，造成严重后果或者有其他严重情节的，处五年以下有期徒刑或者拘役；造成特别严重后果或者有其他特别严重情节的，处五年以上十年以下有期徒刑："⟩,
          .relatedProvision, "第408条之一食品、药品监管渎职罪。"⟩ ]
     conclusion := "汇集第九章一般法（第397条滥用职权罪、玩忽职守罪）与代表性专门法（第398、399、400、402、408、408之一条）共十二项定罪单元。"
     scopeNote := "一般法与专门法之间的竞合与回落依《解释（一）》第2条裁断。" },
   [ .abuseOfPower397
   , .derelictionOfDuty397
   , .stateSecrets398Para1
   , .stateSecretsNonOrgan398Para2
   , .judicialPerversionCriminal399Para1
   , .civilAdminPerversion399Para2
   , .executionMalfeasance399Para3
   , .releasingDetainee400Para1
   , .detaineeEscapeNegligence400Para2
   , .nonTransferCriminalCase402
   , .envPollutionNegligence408
   , .foodDrugMalfeasance408_1 ]⟩

@[legal_model] def malfeasanceOffencesMapping :
    LegalModel.EnumerationMapping malfeasanceOffences where
  entries :=
    [ ("滥用职权", [.abuseOfPower397])
    , ("玩忽职守", [.derelictionOfDuty397])
    , ("泄露国家秘密", [.stateSecrets398Para1])
    , ("非国家机关工作人员犯前款罪", [.stateSecretsNonOrgan398Para2])
    , ("徇私枉法、徇情枉法", [.judicialPerversionCriminal399Para1])
    , ("民事、行政审判活动", [.civilAdminPerversion399Para2])
    , ("执行判决、裁定活动", [.executionMalfeasance399Para3])
    , ("私放在押的犯罪嫌疑人", [.releasingDetainee400Para1])
    , ("致使在押的犯罪嫌疑人", [.detaineeEscapeNegligence400Para2])
    , ("追究刑事责任的不移交", [.nonTransferCriminalCase402])
    , ("重大环境污染事故", [.envPollutionNegligence408])
    , ("食品药品安全监督管理职责", [.foodDrugMalfeasance408_1]) ]

private theorem malfeasanceOffences_anchor :
    malfeasanceOffences.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩ ∧
    malfeasanceOffences.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 398, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 399, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 399, "3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 400, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 400, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 408, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩ ] := ⟨rfl, rfl⟩

/-- 第九章渎职犯罪主体适格性核验输入（含第93条国家机关公务、第7条受委托行使国家行政管理职权、共犯与第398条第2款例外）。 -/
@[legal_model] structure SubjectEligibilityFacts where
  role : MalfeasanceSubjectRole
  engagedInOfficialDuty : FactStatus
  authorizedOrEntrustedAdminPower : FactStatus
  actingInAdminManagement : FactStatus
  jointAccompliceWithEligiblePrincipal : FactStatus
  isArt398Para2StateSecretsCase : Bool
  deriving DecidableEq, Repr

/-- 第93条、第397条、第398条第2款结合《解释（一）》第7条的第九章主体适格性判定。 -/
@[legal_model] def subjectEligibilityModel :
    LegalModel (SubjectEligibilityFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 93, "1"⟩,
       "本法所称国家工作人员，是指国家机关中从事公务的人员。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 93, "2"⟩,
            "国有公司、企业、事业单位、人民团体中从事公务的人员和国家机关、国有公司、企业、事业单位委派到非国有公司、企业、事业单位、社会团体从事公务的人员，以及其他依照法律从事公务的人员，以国家工作人员论。"⟩,
          .relatedProvision, "第93条第2款准国家工作人员与依照法律从事公务的人员。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩,
            "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。"⟩,
          .relatedProvision, "第397条第1款国家机关工作人员主体基准。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩,
            "非国家机关工作人员犯前款罪的，依照前款的规定酌情处罚。"⟩,
          .relatedProvision, "第398条第2款非国家机关工作人员犯泄露国家秘密罪单独适格。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 7, "1"⟩,
            "依法或者受委托行使国家行政管理职权的公司、企业、事业单位的工作人员，在行使行政管理职权时滥用职权或者玩忽职守，构成犯罪的，应当依照《全国人民代表大会常务委员会关于〈中华人民共和国刑法〉第九章渎职罪主体适用问题的解释》的规定，适用渎职罪的规定追究刑事责任。"⟩,
          .authoritativeInterpretation, "《解释（一）》第7条依法或受委托行使国家行政管理职权的企事业单位人员主体扩展。"⟩ ]
     conclusion := "国家机关工作人员、司法工作人员、行政执法人员在从事公务时直接适格；企事业单位等依照法律或受委托人员须兼具国家行政管理职权依据且在行使该职权时实施行为（或与适格正犯构成共犯）；非国家机关人员仅在第398条第2款泄密案或与适格主体构成共同渎职时适格。"
     scopeNote := "仅判断第九章犯罪主体与共犯归属资格，不代替具体罪名中的专门职责审查。"
     externalFacts := ["主体编制或委派受托依据、行为是否属于从事公务或行使国家行政管理职权、是否与适格主体共同犯罪。"] },
   fun f =>
     match f.role with
     | .stateOrganStaff => f.engagedInOfficialDuty
     | .judicialStaff => f.engagedInOfficialDuty
     | .adminEnforcementStaff => f.engagedInOfficialDuty
     | .statutoryPublicDutyStaff =>
         let delegatedPath := f.authorizedOrEntrustedAdminPower.and f.actingInAdminManagement
         if f.isArt398Para2StateSecretsCase then .established
         else delegatedPath.or f.jointAccompliceWithEligiblePrincipal
     | .nonStateOrganPerson =>
         if f.isArt398Para2StateSecretsCase then .established
         else f.jointAccompliceWithEligiblePrincipal⟩

private theorem subjectEligibilityModel_anchor :
    subjectEligibilityModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 93, "1"⟩ ∧
    subjectEligibilityModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 93, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 7, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 1：第九章渎职罪主体适格性的充要条件分解（涵盖国家机关公务人员、第7条受托行使行政管理职权人员、共同犯罪与第398条第2款泄密例外）。 -/
theorem subject_eligibility_iff (f : SubjectEligibilityFacts) :
    subjectEligibilityModel.expected f = .established ↔
      ((f.role = .stateOrganStaff ∨ f.role = .judicialStaff ∨ f.role = .adminEnforcementStaff) ∧
        f.engagedInOfficialDuty = .established) ∨
      (f.role = .statutoryPublicDutyStaff ∧
        (f.isArt398Para2StateSecretsCase = true ∨
          (f.authorizedOrEntrustedAdminPower = .established ∧
            f.actingInAdminManagement = .established) ∨
          f.jointAccompliceWithEligiblePrincipal = .established)) ∨
      (f.role = .nonStateOrganPerson ∧
        (f.isArt398Para2StateSecretsCase = true ∨
          f.jointAccompliceWithEligiblePrincipal = .established)) := by
  rcases f with ⟨role, duty, auth, act, joint, s398⟩
  dsimp only [subjectEligibilityModel]
  cases role with
  | stateOrganStaff =>
      cases duty <;> simp
  | judicialStaff =>
      cases duty <;> simp
  | adminEnforcementStaff =>
      cases duty <;> simp
  | statutoryPublicDutyStaff =>
      cases s398 <;> cases auth <;> cases act <;> cases joint <;>
        simp [FactStatus.and, FactStatus.or]
  | nonStateOrganPerson =>
      cases s398 <;> cases joint <;> simp

/-- 定理 2：企事业单位工作人员未依法/受委托取得国家行政管理职权，或未在行使行政管理职权时行为，且无共犯与第398条第2款情形时，不具备第九章渎职罪主体资格。 -/
theorem delegated_staff_outside_admin_power_negated
    (auth act : FactStatus)
    (hmissing : auth = .negated ∨ act = .negated) :
    subjectEligibilityModel.expected
      { role := .statutoryPublicDutyStaff
        engagedInOfficialDuty := .established
        authorizedOrEntrustedAdminPower := auth
        actingInAdminManagement := act
        jointAccompliceWithEligiblePrincipal := .negated
        isArt398Para2StateSecretsCase := false } = .negated ∧
    subjectEligibilityModel.expected
      { role := .nonStateOrganPerson
        engagedInOfficialDuty := .established
        authorizedOrEntrustedAdminPower := .established
        actingInAdminManagement := .established
        jointAccompliceWithEligiblePrincipal := .negated
        isArt398Para2StateSecretsCase := false } = .negated := by
  rcases hmissing with rfl | rfl
  · cases act <;> decide
  · cases auth <;> decide

/-- 《解释（一）》第5条违法决定、指使授意强令及“集体研究”渎职的核验输入。 -/
@[legal_model] structure CollectiveDecisionFacts where
  actorRole : DelegatedOrCollectiveRole
  constitutesChapter9Malfeasance : FactStatus
  unlawfulDecisionOrDirective : FactStatus
  isCollectiveStudyForm : Bool
  unlawfulConductNatureConfirmed : FactStatus
  raisedExplicitObjection : FactStatus
  majorHarmOutcomeConfirmed : FactStatus
  deriving DecidableEq, Repr

/-- 《解释（一）》第5条责任核验输出：是否应当依法追究刑事责任，以及是否属于需结合反对意见等三要素综合裁量的具体执行人员。 -/
@[legal_model] structure CollectiveAccountabilityOutcome where
  pursueCriminalLiability : FactStatus
  requiresThreeFactorExecutorReview : Bool
  deriving DecidableEq, Repr

/-- 《解释（一）》第5条第1款与第2款：负责人员违法决定/指使及“集体研究”形式下的责任追究模型。 -/
@[legal_model] def collectiveDecisionModel :
    LegalModel (CollectiveDecisionFacts → CollectiveAccountabilityOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 5, "2"⟩,
       "以“集体研究”形式实施的渎职犯罪，应当依照刑法分则第九章的规定追究国家机关负有责任的人员的刑事责任。对于具体执行人员，应当在综合认定其行为性质、是否提出反对意见、危害结果大小等情节的基础上决定是否追究刑事责任和应当判处的刑罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 5, "1"⟩,
            "国家机关负责人员违法决定，或者指使、授意、强令其他国家机关工作人员违法履行职务或者不履行职务，构成刑法分则第九章规定的渎职犯罪的，应当依法追究刑事责任。"⟩,
          .relatedProvision, "第5条第1款国家机关负责人员违法决定或指使授意强令其他人员违法履职或不履职的责任。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 7, "1"⟩,
            "依法或者受委托行使国家行政管理职权的公司、企业、事业单位的工作人员，在行使行政管理职权时滥用职权或者玩忽职守，构成犯罪的，应当依照《全国人民代表大会常务委员会关于〈中华人民共和国刑法〉第九章渎职罪主体适用问题的解释》的规定，适用渎职罪的规定追究刑事责任。"⟩,
          .relatedProvision, "第7条受托行使国家行政管理职权人员的同等追责基准。"⟩ ]
     conclusion := "以“集体研究”形式实施渎职犯罪绝不免除负有责任人员的刑事责任；具体执行人员则须综合行为性质、是否提出反对意见与危害结果大小三项情节决定是否追责（已明确提出反对意见的不直接认定必予追责）。"
     scopeNote := "具体执行人员提出反对意见时的最终处理及刑罚裁量由司法机关综合三项情节认定。"
     externalFacts := ["决策形式、负责人员指使或表决事实、具体执行人员是否提出反对意见及危害结果大小。"] },
   fun f =>
     match f.actorRole with
     | .organChiefOfficial =>
         ⟨f.unlawfulDecisionOrDirective.and f.constitutesChapter9Malfeasance, false⟩
     | .collectiveResponsibleOfficial =>
         if f.isCollectiveStudyForm then
           ⟨f.constitutesChapter9Malfeasance, false⟩
         else
           ⟨f.unlawfulDecisionOrDirective.and f.constitutesChapter9Malfeasance, false⟩
     | .delegatedCorpOrInstStaff =>
         ⟨f.constitutesChapter9Malfeasance, false⟩
     | .concreteExecutor =>
         let noObjection := f.raisedExplicitObjection.not
         let allThree := f.constitutesChapter9Malfeasance.and
           (f.unlawfulConductNatureConfirmed.and (noObjection.and f.majorHarmOutcomeConfirmed))
         ⟨allThree, true⟩⟩

private theorem collectiveDecisionModel_anchor :
    collectiveDecisionModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 5, "2"⟩ ∧
    collectiveDecisionModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 5, "1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 7, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 3：“集体研究”不免除国家机关负有责任人员的刑事责任，而提出明确反对意见的具体执行人员与未提反对意见的执行人员在追责判定上严格区分。 -/
theorem collective_decision_accountability_split
    (nature harm : FactStatus) :
    collectiveDecisionModel.expected
      { actorRole := .collectiveResponsibleOfficial
        constitutesChapter9Malfeasance := .established
        unlawfulDecisionOrDirective := .negated
        isCollectiveStudyForm := true
        unlawfulConductNatureConfirmed := nature
        raisedExplicitObjection := .established
        majorHarmOutcomeConfirmed := harm } = ⟨.established, false⟩ ∧
    collectiveDecisionModel.expected
      { actorRole := .concreteExecutor
        constitutesChapter9Malfeasance := .established
        unlawfulDecisionOrDirective := .established
        isCollectiveStudyForm := true
        unlawfulConductNatureConfirmed := .established
        raisedExplicitObjection := .established
        majorHarmOutcomeConfirmed := .established } = ⟨.negated, true⟩ ∧
    collectiveDecisionModel.expected
      { actorRole := .concreteExecutor
        constitutesChapter9Malfeasance := .established
        unlawfulDecisionOrDirective := .established
        isCollectiveStudyForm := true
        unlawfulConductNatureConfirmed := .established
        raisedExplicitObjection := .negated
        majorHarmOutcomeConfirmed := .established } = ⟨.established, true⟩ := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 2. 伤亡组合精确线性等价、经济损失五倍阶梯、立案时间截断与追诉时效起算 -/

/-- 第397条及《解释（一）》第1条规定的两档危害严重程度阶梯。 -/
@[legal_model, legal_non_action] inductive LossSeverityTier where
  | majorLoss
  | especiallySerious
  deriving DecidableEq, Repr

@[legal_model] def lossSeverityTiers : LegalModel (List LossSeverityTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1"⟩,
       "国家机关工作人员滥用职权或者玩忽职守，具有下列情形之一的，应当认定为刑法第三百九十七条规定的“致使公共财产、国家和人民利益遭受重大损失”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2"⟩,
            "具有下列情形之一的，应当认定为刑法第三百九十七条规定的“情节特别严重”："⟩,
          .relatedProvision, "第1条第2款情节特别严重升档阶梯。"⟩ ]
     conclusion := "第397条以“遭受重大损失”为入罪基准档，以“情节特别严重”为加重升格档。"
     scopeNote := "未达重大损失门槛的情形以 Option 的 none 表示，不虚构法外档位。" },
   [.majorLoss, .especiallySerious]⟩

@[legal_model] def lossSeverityTiersMapping :
    LegalModel.EnumerationMapping lossSeverityTiers where
  entries :=
    [ ("遭受重大损失", [.majorLoss])
    , ("情节特别严重", [.especiallySerious]) ]

private theorem lossSeverityTiers_anchor :
    lossSeverityTiers.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1"⟩ ∧
    lossSeverityTiers.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第1条第1款第（一）至（四）项“重大损失”法定事由枚举。 -/
@[legal_model, legal_non_action] inductive MajorLossGround where
  | casualtyThreshold
  | economicLoss300k
  | adverseSocialImpact
  | otherMajorLoss
  deriving DecidableEq, Repr

@[legal_model] def majorLossGrounds : LegalModel (List MajorLossGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1"⟩,
       "国家机关工作人员滥用职权或者玩忽职守，具有下列情形之一的，应当认定为刑法第三百九十七条规定的“致使公共财产、国家和人民利益遭受重大损失”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.1"⟩,
            "（一）造成死亡1人以上，或者重伤3人以上，或者轻伤9人以上，或者重伤2人、轻伤3人以上，或者重伤1人、轻伤6人以上的；"⟩,
          .relatedProvision, "第1款第1项人身伤亡标准。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.2"⟩,
            "（二）造成经济损失30万元以上的；"⟩,
          .relatedProvision, "第1款第2项30万元经济损失标准。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.3"⟩,
            "（三）造成恶劣社会影响的；"⟩,
          .relatedProvision, "第1款第3项恶劣社会影响标准。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.4"⟩,
            "（四）其他致使公共财产、国家和人民利益遭受重大损失的情形。"⟩,
          .relatedProvision, "第1款第4项兜底重大损失情形。"⟩ ]
     conclusion := "逐项区分第1条第1款的四类“重大损失”认定路径。"
     scopeNote := "后两项开放性事实以三值输入保持待核状态，不强行坍缩为布尔假。" },
   [ .casualtyThreshold
   , .economicLoss300k
   , .adverseSocialImpact
   , .otherMajorLoss ]⟩

@[legal_model] def majorLossGroundsMapping :
    LegalModel.EnumerationMapping majorLossGrounds where
  entries :=
    [ ("造成死亡1人以上", [.casualtyThreshold])
    , ("造成经济损失30万元以上", [.economicLoss300k])
    , ("造成恶劣社会影响", [.adverseSocialImpact])
    , ("其他致使公共财产", [.otherMajorLoss]) ]

private theorem majorLossGrounds_anchor :
    majorLossGrounds.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1"⟩ ∧
    majorLossGrounds.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.3"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.4"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第1条第2款第（一）至（五）项“情节特别严重”法定事由枚举。 -/
@[legal_model, legal_non_action] inductive EspeciallySeriousGround where
  | casualtyThreefold
  | economicLoss1500k
  | concealmentAggravatedLoss
  | especiallyAdverseImpact
  | otherEspeciallySerious
  deriving DecidableEq, Repr

@[legal_model] def especiallySeriousGrounds : LegalModel (List EspeciallySeriousGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2"⟩,
       "具有下列情形之一的，应当认定为刑法第三百九十七条规定的“情节特别严重”："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.1"⟩,
            "（一）造成伤亡达到前款第（一）项规定人数3倍以上的；"⟩,
          .relatedProvision, "第2款第1项伤亡人数3倍以上标准。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.2"⟩,
            "（二）造成经济损失150万元以上的；"⟩,
          .relatedProvision, "第2款第2项150万元经济损失标准。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.3"⟩,
            "（三）造成前款规定的损失后果，不报、迟报、谎报或者授意、指使、强令他人不报、迟报、谎报事故情况，致使损失后果持续、扩大或者抢救工作延误的；"⟩,
          .relatedProvision, "第2款第3项已致重大损失且瞒报迟报谎报致损持续扩大或抢救延误。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.4"⟩,
            "（四）造成特别恶劣社会影响的；"⟩,
          .relatedProvision, "第2款第4项特别恶劣社会影响。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.5"⟩,
            "（五）其他特别严重的情节。"⟩,
          .relatedProvision, "第2款第5项其他特别严重情节。"⟩ ]
     conclusion := "逐项区分第1条第2款的五类“情节特别严重”升格事由。"
     scopeNote := "第（三）项以已经造成前款规定的损失后果为前提。" },
   [ .casualtyThreefold
   , .economicLoss1500k
   , .concealmentAggravatedLoss
   , .especiallyAdverseImpact
   , .otherEspeciallySerious ]⟩

@[legal_model] def especiallySeriousGroundsMapping :
    LegalModel.EnumerationMapping especiallySeriousGrounds where
  entries :=
    [ ("规定人数3倍以上", [.casualtyThreefold])
    , ("造成经济损失150万元以上", [.economicLoss1500k])
    , ("不报、迟报、谎报", [.concealmentAggravatedLoss])
    , ("造成特别恶劣社会影响", [.especiallyAdverseImpact])
    , ("其他特别严重的情节", [.otherEspeciallySerious]) ]

private theorem especiallySeriousGrounds_anchor :
    especiallySeriousGrounds.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2"⟩ ∧
    especiallySeriousGrounds.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.3"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.4"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.5"⟩ ] := ⟨rfl, rfl⟩

/-- 人身伤亡人数记录（精确自然数：死亡、重伤、轻伤人数）。 -/
@[legal_model] structure CasualtyCounts where
  deaths : Nat
  seriousInjuries : Nat
  minorInjuries : Nat
  deriving DecidableEq, Repr

/-- 《解释（一）》第1条第1款第（一）项原文五种伤亡情形的逐字判定模型。 -/
@[legal_model] def art1Para1CasualtyModel :
    LegalModel (CasualtyCounts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1.1"⟩,
       "（一）造成死亡1人以上，或者重伤3人以上，或者轻伤9人以上，或者重伤2人、轻伤3人以上，或者重伤1人、轻伤6人以上的；"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条“以上”包含本数。"⟩ ]
     conclusion := "按条文五支并列条件逐字核验死亡、重伤、轻伤及其混合组合是否达到重大损失伤亡门槛。"
     scopeNote := "伤情鉴定等级（重伤、轻伤）与因果关系由外部司法鉴定确认。"
     externalFacts := ["经核实的死亡人数、重伤人数、轻伤人数。"] },
   fun c =>
     decide (1 ≤ c.deaths ∨
       3 ≤ c.seriousInjuries ∨
       9 ≤ c.minorInjuries ∨
       (2 ≤ c.seriousInjuries ∧ 3 ≤ c.minorInjuries) ∨
       (1 ≤ c.seriousInjuries ∧ 6 ≤ c.minorInjuries))⟩

private theorem art1Para1CasualtyModel_anchor :
    art1Para1CasualtyModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1.1"⟩ ∧
    art1Para1CasualtyModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 4（伤亡折算精确算术等价定理）：《解释（一）》第1条第1款第（一）项的五支原文析取，在全体自然数三元组 `(deaths, serious, minor)` 上精确等价于 `1 ≤ deaths ∨ 9 ≤ 3 * serious + minor`。 -/
theorem art1_para1_casualty_linear_iff (c : CasualtyCounts) :
    art1Para1CasualtyModel.expected c = true ↔
      (1 ≤ c.deaths ∨ 9 ≤ 3 * c.seriousInjuries + c.minorInjuries) := by
  simp only [art1Para1CasualtyModel, decide_eq_true_eq]
  omega

/-- 定理 5（伤亡帕累托前沿与紧邻次阈值边界核验）：零死亡下的全部四个极小达标点 `(0,3,0), (0,2,3), (0,1,6), (0,0,9)` 及单人死亡 `(1,0,0)` 均成立，而各紧邻少 1 人的组合 `(0,2,2), (0,1,5), (0,0,8), (0,2,0)`（加权值 ≤ 8）均不成立。 -/
theorem art1_para1_casualty_frontier_and_subthreshold :
    art1Para1CasualtyModel.expected ⟨1, 0, 0⟩ = true ∧
    art1Para1CasualtyModel.expected ⟨0, 3, 0⟩ = true ∧
    art1Para1CasualtyModel.expected ⟨0, 2, 3⟩ = true ∧
    art1Para1CasualtyModel.expected ⟨0, 1, 6⟩ = true ∧
    art1Para1CasualtyModel.expected ⟨0, 0, 9⟩ = true ∧
    art1Para1CasualtyModel.expected ⟨0, 2, 2⟩ = false ∧
    art1Para1CasualtyModel.expected ⟨0, 1, 5⟩ = false ∧
    art1Para1CasualtyModel.expected ⟨0, 0, 8⟩ = false ∧
    art1Para1CasualtyModel.expected ⟨0, 2, 0⟩ = false := by
  decide

/-- 《解释（一）》第1条第2款第（一）项“达到前款第（一）项规定人数3倍以上”的逐支三倍模型。 -/
@[legal_model] def art1Para2CasualtyVerbatimModel :
    LegalModel (CasualtyCounts → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2.1"⟩,
       "（一）造成伤亡达到前款第（一）项规定人数3倍以上的；"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.1"⟩,
            "（一）造成死亡1人以上，或者重伤3人以上，或者轻伤9人以上，或者重伤2人、轻伤3人以上，或者重伤1人、轻伤6人以上的；"⟩,
          .relatedProvision, "前款第（一）项五支基准人数。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条“以上”包含本数。"⟩ ]
     conclusion := "将第1款第（一）项五支规定人数分别乘以 3（死亡3人、重伤9人、轻伤27人、重伤6人且轻伤9人、重伤3人且轻伤18人）。"
     scopeNote := "对于跨档混合重轻伤（如8重伤3轻伤，加权和已达27但未落入整倍数格点）与加权三倍模型的差异由对比定理揭示。"
     externalFacts := ["经核实的死亡人数、重伤人数、轻伤人数。"] },
   fun c =>
     decide (3 ≤ c.deaths ∨
       9 ≤ c.seriousInjuries ∨
       27 ≤ c.minorInjuries ∨
       (6 ≤ c.seriousInjuries ∧ 9 ≤ c.minorInjuries) ∨
       (3 ≤ c.seriousInjuries ∧ 18 ≤ c.minorInjuries))⟩

private theorem art1Para2CasualtyVerbatimModel_anchor :
    art1Para2CasualtyVerbatimModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2.1"⟩ ∧
    art1Para2CasualtyVerbatimModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第1条第2款第（一）项按 `1重伤 = 3轻伤` 折算的加权三倍对照模型。 -/
@[legal_model] def art1Para2CasualtyWeightedModel :
    LegalModel (CasualtyCounts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2"⟩,
       "具有下列情形之一的，应当认定为刑法第三百九十七条规定的“情节特别严重”："⟩
     methods := [.systematic, .purposive]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.1"⟩,
            "（一）造成伤亡达到前款第（一）项规定人数3倍以上的；"⟩,
          .relatedProvision, "第2款第1项3倍以上伤亡规定。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.1"⟩,
            "（一）造成死亡1人以上，或者重伤3人以上，或者轻伤9人以上，或者重伤2人、轻伤3人以上，或者重伤1人、轻伤6人以上的；"⟩,
          .relatedProvision, "第1款第1项蕴含的 1:3:9 折算比。"⟩ ]
     conclusion := "按第1款第（一）项等价线性折算基准 `9` 的 3 倍（即 `3 ≤ deaths ∨ 27 ≤ 3 * serious + minor`）作体系解释核验。"
     scopeNote := "用于核对逐支三倍与加权折算三倍在单一伤情上的一致性及混合伤情上的格点间隙。"
     externalFacts := ["经核实的死亡人数、重伤人数、轻伤人数。"] },
   fun c =>
     FactStatus.ofBool (decide (3 ≤ c.deaths ∨ 27 ≤ 3 * c.seriousInjuries + c.minorInjuries))⟩

private theorem art1Para2CasualtyWeightedModel_anchor :
    art1Para2CasualtyWeightedModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2"⟩ ∧
    art1Para2CasualtyWeightedModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 6（三倍伤亡升档的包含关系、单项一致性与混合格点间隙定理）：
1. 逐支三倍成立必蕴含加权三倍成立，且必蕴含第1款基本伤亡门槛成立；
2. 在无轻伤（`minor = 0`）或无重伤（`serious = 0`）的所有纯单类/死亡伤亡情形下，逐支三倍与加权三倍完全等价；
3. 在混合伤亡 `(0, 8, 3)`（8重伤3轻伤，加权值 `27`，重伤比已达标的 `(0, 6, 9)` 多2人）处，加权三倍成立而逐支三倍不成立，且 `(0, 5, 9)`、`(0, 2, 18)`、`(2, 0, 0)` 在两者下均不成立。 -/
theorem art1_para2_threefold_casualty_inclusion_and_gap :
    (∀ c : CasualtyCounts,
      art1Para2CasualtyVerbatimModel.expected c = true →
        art1Para2CasualtyWeightedModel.expected c = .established ∧
        art1Para1CasualtyModel.expected c = true) ∧
    (∀ d s : Nat,
      (art1Para2CasualtyVerbatimModel.expected ⟨d, s, 0⟩ = true ↔
        art1Para2CasualtyWeightedModel.expected ⟨d, s, 0⟩ = .established)) ∧
    (∀ d m : Nat,
      (art1Para2CasualtyVerbatimModel.expected ⟨d, 0, m⟩ = true ↔
        art1Para2CasualtyWeightedModel.expected ⟨d, 0, m⟩ = .established)) ∧
    art1Para2CasualtyVerbatimModel.expected ⟨0, 6, 9⟩ = true ∧
    art1Para2CasualtyVerbatimModel.expected ⟨0, 3, 18⟩ = true ∧
    art1Para2CasualtyVerbatimModel.expected ⟨0, 8, 3⟩ = false ∧
    art1Para2CasualtyWeightedModel.expected ⟨0, 8, 3⟩ = .established ∧
    art1Para2CasualtyVerbatimModel.expected ⟨2, 8, 2⟩ = false ∧
    art1Para2CasualtyWeightedModel.expected ⟨2, 8, 2⟩ = .negated := by
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro c h
    simp only [art1Para2CasualtyVerbatimModel, decide_eq_true_eq] at h
    have hw : 3 ≤ c.deaths ∨ 27 ≤ 3 * c.seriousInjuries + c.minorInjuries := by omega
    have h1 : 1 ≤ c.deaths ∨ 9 ≤ 3 * c.seriousInjuries + c.minorInjuries := by omega
    have hdec : decide (3 ≤ c.deaths ∨ 27 ≤ 3 * c.seriousInjuries + c.minorInjuries) = true :=
      decide_eq_true hw
    refine ⟨?_, (art1_para1_casualty_linear_iff c).mpr h1⟩
    change FactStatus.ofBool (decide (3 ≤ c.deaths ∨ 27 ≤ 3 * c.seriousInjuries + c.minorInjuries)) =
      .established
    rw [hdec]
    rfl
  · intro d s
    have hbool (b : Bool) : (FactStatus.ofBool b = .established) ↔ b = true := by
      cases b <;> decide
    simp only [art1Para2CasualtyVerbatimModel, art1Para2CasualtyWeightedModel, hbool,
      decide_eq_true_eq]
    omega
  · intro d m
    have hbool (b : Bool) : (FactStatus.ofBool b = .established) ↔ b = true := by
      cases b <;> decide
    simp only [art1Para2CasualtyVerbatimModel, art1Para2CasualtyWeightedModel, hbool,
      decide_eq_true_eq]
    omega

/-- 《解释（一）》第1条第1款“重大损失”完整核验输入（金额单位：分，30万元 = `30_000_000` 分）。 -/
@[legal_model] structure MajorLossFacts where
  casualties : CasualtyCounts
  economicLossFen : Nat
  adverseSocialImpact : FactStatus
  otherMajorLoss : FactStatus
  deriving DecidableEq, Repr

/-- 《解释（一）》第1条第1款“致使公共财产、国家和人民利益遭受重大损失”综合判定模型。 -/
@[legal_model] def art1Para1MajorLossModel :
    LegalModel (MajorLossFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1"⟩,
       "国家机关工作人员滥用职权或者玩忽职守，具有下列情形之一的，应当认定为刑法第三百九十七条规定的“致使公共财产、国家和人民利益遭受重大损失”："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.1"⟩,
            "（一）造成死亡1人以上，或者重伤3人以上，或者轻伤9人以上，或者重伤2人、轻伤3人以上，或者重伤1人、轻伤6人以上的；"⟩,
          .relatedProvision, "第1项伤亡门槛。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.2"⟩,
            "（二）造成经济损失30万元以上的；"⟩,
          .relatedProvision, "第2项经济损失30万元（30,000,000分）以上门槛。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.3"⟩,
            "（三）造成恶劣社会影响的；"⟩,
          .relatedProvision, "第3项恶劣社会影响。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.4"⟩,
            "（四）其他致使公共财产、国家和人民利益遭受重大损失的情形。"⟩,
          .relatedProvision, "第4项其他重大损失情形。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条30万元以上含30万元本数。"⟩ ]
     conclusion := "伤亡达标、经济损失满 30,000,000 分（30万元）、造成恶劣社会影响或其他重大损失四项之一成立即构成重大损失；定量指标已达标时不受开放项未定影响。"
     scopeNote := "经济损失口径依本解释第8条确定，以整分计。"
     assumptions := ["1 元 = 100 分，30 万元 = 30,000,000 分。"]
     externalFacts := ["伤亡人数、经第8条口径核定的经济损失分值、恶劣社会影响及其他重大损失认定。"] },
   fun f =>
     let quantitative :=
       FactStatus.ofBool (art1Para1CasualtyModel.expected f.casualties ||
         decide (30_000_000 ≤ f.economicLossFen))
     quantitative.or (f.adverseSocialImpact.or f.otherMajorLoss)⟩

private theorem art1Para1MajorLossModel_anchor :
    art1Para1MajorLossModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "1"⟩ ∧
    art1Para1MajorLossModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.3"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.4"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第1条第2款“情节特别严重”完整核验输入（150万元 = `150_000_000` 分）。 -/
@[legal_model] structure EspeciallySeriousFacts where
  baseFacts : MajorLossFacts
  concealedDelayedOrFalsifiedReport : FactStatus
  lossContinuedExpandedOrRescueDelayed : FactStatus
  especiallyAdverseSocialImpact : FactStatus
  otherEspeciallySerious : FactStatus
  deriving DecidableEq, Repr

/-- 《解释（一）》第1条第2款“情节特别严重”综合判定模型。 -/
@[legal_model] def art1Para2EspeciallySeriousModel :
    LegalModel (EspeciallySeriousFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2"⟩,
       "具有下列情形之一的，应当认定为刑法第三百九十七条规定的“情节特别严重”："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.1"⟩,
            "（一）造成伤亡达到前款第（一）项规定人数3倍以上的；"⟩,
          .relatedProvision, "第2款第1项3倍以上伤亡。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.2"⟩,
            "（二）造成经济损失150万元以上的；"⟩,
          .relatedProvision, "第2款第2项150万元（150,000,000分）以上经济损失。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.3"⟩,
            "（三）造成前款规定的损失后果，不报、迟报、谎报或者授意、指使、强令他人不报、迟报、谎报事故情况，致使损失后果持续、扩大或者抢救工作延误的；"⟩,
          .relatedProvision, "第2款第3项前款损失后果加瞒报迟报谎报致损扩大或抢救延误。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.4"⟩,
            "（四）造成特别恶劣社会影响的；"⟩,
          .relatedProvision, "第2款第4项特别恶劣社会影响。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.5"⟩,
            "（五）其他特别严重的情节。"⟩,
          .relatedProvision, "第2款第5项其他特别严重情节。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条150万元以上含150万元本数。"⟩ ]
     conclusion := "伤亡达前款第（一）项3倍以上、经济损失满 150,000,000 分（150万元，恰为重大损失门槛的5倍）、已造成前款损失后果且瞒报迟报谎报致损失持续扩大或抢救延误、造成特别恶劣社会影响或其他特别严重情节之一成立即升格为情节特别严重。"
     scopeNote := "第（三）项必须以已满足第1款“前款规定的损失后果”为前置要件。"
     assumptions := ["1 元 = 100 分，150 万元 = 150,000,000 分 = 5 × 30,000,000 分。"]
     externalFacts := ["第1款损失事实、事故报告行为、损失持续扩大或抢救延误因果关系及特别恶劣社会影响认定。"] },
   fun f =>
     let directQuant :=
       FactStatus.ofBool (art1Para2CasualtyVerbatimModel.expected f.baseFacts.casualties ||
         decide (150_000_000 ≤ f.baseFacts.economicLossFen))
     let item3 :=
       (art1Para1MajorLossModel.expected f.baseFacts).and
         (f.concealedDelayedOrFalsifiedReport.and f.lossContinuedExpandedOrRescueDelayed)
     directQuant.or (item3.or (f.especiallyAdverseSocialImpact.or f.otherEspeciallySerious))⟩

private theorem art1Para2EspeciallySeriousModel_anchor :
    art1Para2EspeciallySeriousModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 1, "2"⟩ ∧
    art1Para2EspeciallySeriousModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.3"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.4"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.5"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 7（经济损失 30万元 / 150万元 五倍阶梯与 1 分临界点定理）：
1. `150_000_000 = 5 * 30_000_000`；
2. 无其他伤亡及加重情节时，`29_999_999` 分不构成重大损失，`30_000_000` 分至 `149_999_999` 分构成重大损失但不构成情节特别严重，`150_000_000` 分及以上同时构成重大损失与情节特别严重；
3. 达到情节特别严重的单纯定量经济损失必蕴含达到重大损失。 -/
theorem art1_economic_loss_fivefold_ladder (lossFen : Nat) :
    150_000_000 = 5 * 30_000_000 ∧
    (let pureMajor (n : Nat) :=
       art1Para1MajorLossModel.expected ⟨⟨0, 0, 0⟩, n, .negated, .negated⟩
     let pureSevere (n : Nat) :=
       art1Para2EspeciallySeriousModel.expected
         ⟨⟨⟨0, 0, 0⟩, n, .negated, .negated⟩, .negated, .negated, .negated, .negated⟩
     pureMajor 29_999_999 = .negated ∧
     pureMajor 30_000_000 = .established ∧
     pureMajor 149_999_999 = .established ∧
     pureSevere 149_999_999 = .negated ∧
     pureSevere 150_000_000 = .established ∧
     (pureMajor lossFen = .established ↔ 30_000_000 ≤ lossFen) ∧
     (pureSevere lossFen = .established ↔ 150_000_000 ≤ lossFen)) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, ?_, ?_⟩
  · by_cases h : 30_000_000 ≤ lossFen <;>
      simp [art1Para1MajorLossModel, art1Para1CasualtyModel, FactStatus.ofBool, FactStatus.or, h]
  · by_cases h1 : 150_000_000 ≤ lossFen
    · have h0 : 30_000_000 ≤ lossFen := by omega
      simp [art1Para2EspeciallySeriousModel, art1Para2CasualtyVerbatimModel,
        art1Para1MajorLossModel, art1Para1CasualtyModel, FactStatus.ofBool,
        FactStatus.and, FactStatus.or, h1, h0]
    · by_cases h0 : 30_000_000 ≤ lossFen <;>
        simp [art1Para2EspeciallySeriousModel, art1Para2CasualtyVerbatimModel,
          art1Para1MajorLossModel, art1Para1CasualtyModel, FactStatus.ofBool,
          FactStatus.and, FactStatus.or, h1, h0]

/-- 定理 8（中段经济损失 `30万 ≤ loss < 150万` 叠加瞒报谎报致损扩大的跨档升格定理）：
当经济损失处于 `[30_000_000, 150_000_000)` 分区间且无伤亡时，单纯经济损失仅达“重大损失”而不构成“情节特别严重”；一旦同时具备第1条第2款第（三）项的不报/迟报/谎报且致使损失持续扩大或抢救延误，即升格为“情节特别严重”；而若基础损失不足 `30_000_000` 分（且无其他第1款损失），仅凭瞒报行为不能单独触发第（三）项。 -/
theorem art1_para2_concealment_escalates_midband_loss
    (lossFen : Nat) (hlo : 30_000_000 ≤ lossFen) (hhi : lossFen < 150_000_000)
    (subLossFen : Nat) (hsub : subLossFen < 30_000_000) :
    let midBase : MajorLossFacts := ⟨⟨0, 0, 0⟩, lossFen, .negated, .negated⟩
    let subBase : MajorLossFacts := ⟨⟨0, 0, 0⟩, subLossFen, .negated, .negated⟩
    art1Para1MajorLossModel.expected midBase = .established ∧
    art1Para2EspeciallySeriousModel.expected
      ⟨midBase, .negated, .established, .negated, .negated⟩ = .negated ∧
    art1Para2EspeciallySeriousModel.expected
      ⟨midBase, .established, .negated, .negated, .negated⟩ = .negated ∧
    art1Para2EspeciallySeriousModel.expected
      ⟨midBase, .established, .established, .negated, .negated⟩ = .established ∧
    art1Para2EspeciallySeriousModel.expected
      ⟨subBase, .established, .established, .negated, .negated⟩ = .negated := by
  have hnot150 : ¬ 150_000_000 ≤ lossFen := by omega
  have hnotsub30 : ¬ 30_000_000 ≤ subLossFen := by omega
  have hnotsub150 : ¬ 150_000_000 ≤ subLossFen := by omega
  simp [art1Para2EspeciallySeriousModel, art1Para2CasualtyVerbatimModel,
    art1Para1MajorLossModel, art1Para1CasualtyModel, FactStatus.ofBool,
    FactStatus.and, FactStatus.or, hlo, hnot150, hnotsub30, hnotsub150]

/-- 《解释（一）》第8条第2款债权无法实现而计入渎职经济损失的法定事由枚举。 -/
@[legal_model, legal_non_action] inductive UnrecoverableDebtGround where
  | declaredBankrupt
  | debtorAbscondedOrMissing
  | limitationExpiredByActorFault
  | otherConfirmedUnrecoverable
  deriving DecidableEq, Repr

@[legal_model] def unrecoverableDebtGrounds : LegalModel (List UnrecoverableDebtGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 8, "2"⟩,
       "债务人经法定程序被宣告破产，债务人潜逃、去向不明，或者因行为人的责任超过诉讼时效等，致使债权已经无法实现的，无法实现的债权部分应当认定为渎职犯罪的经济损失。"⟩
     methods := [.literal]
     conclusion := "识别债务人被宣告破产、潜逃或去向不明、因行为人责任超过诉讼时效及其他致使债权已经无法实现的四类情形。"
     scopeNote := "仅无法实现的债权部分计入经济损失，尚可实现部分不计入。" },
   [ .declaredBankrupt
   , .debtorAbscondedOrMissing
   , .limitationExpiredByActorFault
   , .otherConfirmedUnrecoverable ]⟩

@[legal_model] def unrecoverableDebtGroundsMapping :
    LegalModel.EnumerationMapping unrecoverableDebtGrounds where
  entries :=
    [ ("被宣告破产", [.declaredBankrupt])
    , ("债务人潜逃、去向不明", [.debtorAbscondedOrMissing])
    , ("因行为人的责任超过诉讼时效", [.limitationExpiredByActorFault])
    , ("致使债权已经无法实现", [.otherConfirmedUnrecoverable]) ]

private theorem unrecoverableDebtGrounds_anchor :
    unrecoverableDebtGrounds.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 8, "2"⟩ ∧
    unrecoverableDebtGrounds.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 《解释（一）》第8条第1—3款渎职经济损失分项互斥核算明细（单位：分）：
- `netPropertyLossAtFilingExclExpensesAndDebtFen`：立案时已实际造成的财产净损（严格剔除另列于 `remediationExpensesAtFilingFen` 的必要挽损开支费用及另列于 `unrecoverableReceivableFen` 的无法实现债权，且不含立案前已实际挽回部分）；
- `remediationExpensesAtFilingFen`：为挽回渎职犯罪所造成损失而支付的必要开支、费用（仅在此分项计入一次，不得重复计入首字段）；
- `continuingLossBeforeProsecutionFen`：立案后至提起公诉前持续发生的经济损失（与立案时各项互斥）；
- `unrecoverableDebtGround` 与 `unrecoverableReceivableFen`：第8条第2款法定事由下无法实现的债权部分（与首字段及持续损失互斥）；
- `postFilingRecovered*` / `postFilingReduced*`：立案后挽回或客观减少的金额（不予扣减，仅用于核验第8条第3款酌定从轻情节）。 -/
@[legal_model] structure EconomicLossAccounting where
  netPropertyLossAtFilingExclExpensesAndDebtFen : Nat
  remediationExpensesAtFilingFen : Nat
  continuingLossBeforeProsecutionFen : Nat
  unrecoverableDebtGround : Option UnrecoverableDebtGround
  unrecoverableReceivableFen : Nat
  postFilingRecoveredByOffenderOrRelativesFen : Nat
  postFilingRecoveredByOrgansOrUnitFen : Nat
  postFilingReducedByObjectiveCausesFen : Nat
  deriving DecidableEq, Repr

/-- 《解释（一）》第8条含挽损费用审计总额口径输入（单位：分）：
`inclusiveActualLossAtFilingFen` 为立案时已经实际造成的财产损失审计总额（已包含 `includedRemediationExpensesFen` 所示必要挽损开支费用，故模型直接按含费用总额取数而不再重复叠加挽损费用；仍不含另列的公诉前持续损失与无法实现债权）。 -/
@[legal_model] structure InclusiveFilingLossAccounting where
  inclusiveActualLossAtFilingFen : Nat
  includedRemediationExpensesFen : Nat
  continuingLossBeforeProsecutionFen : Nat
  unrecoverableDebtGround : Option UnrecoverableDebtGround
  unrecoverableReceivableFen : Nat
  postFilingRecoveredByOffenderOrRelativesFen : Nat
  postFilingRecoveredByOrgansOrUnitFen : Nat
  postFilingReducedByObjectiveCausesFen : Nat
  deriving DecidableEq, Repr

/-- 《解释（一）》第8条核算结论：法定经济损失分值、达到的损失严重档位及是否具备立案后挽损酌定从轻情节。 -/
@[legal_model] structure EconomicLossAssessment where
  statutoryEconomicLossFen : Nat
  postFilingTotalRecoveredFen : Nat
  lossTierByAmount : Option LossSeverityTier
  discretionaryLeniencyEligible : FactStatus
  deriving DecidableEq, Repr

/-- 《解释（一）》第8条第1—3款：立案时间截断、公诉前持续损失并入、无法实现债权认定及立案后挽回损失不予扣减模型。 -/
@[legal_model] def art8EconomicLossModel :
    LegalModel (EconomicLossAccounting → EconomicLossAssessment) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 8, "1"⟩,
       "本解释规定的“经济损失”，是指渎职犯罪或者与渎职犯罪相关联的犯罪立案时已经实际造成的财产损失，包括为挽回渎职犯罪所造成损失而支付的各种开支、费用等。立案后至提起公诉前持续发生的经济损失，应一并计入渎职犯罪造成的经济损失。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 8, "2"⟩,
            "债务人经法定程序被宣告破产，债务人潜逃、去向不明，或者因行为人的责任超过诉讼时效等，致使债权已经无法实现的，无法实现的债权部分应当认定为渎职犯罪的经济损失。"⟩,
          .relatedProvision, "第8条第2款无法实现的债权部分计入经济损失。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 8, "3"⟩,
            "渎职犯罪或者与渎职犯罪相关联的犯罪立案后，犯罪分子及其亲友自行挽回的经济损失，司法机关或者犯罪分子所在单位及其上级主管部门挽回的经济损失，或者因客观原因减少的经济损失，不予扣减，但可以作为酌定从轻处罚的情节。"⟩,
          .relatedProvision, "第8条第3款立案后挽回或客观减少的经济损失不予扣减，仅作酌定从轻处罚情节。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "1.2"⟩,
            "（二）造成经济损失30万元以上的；"⟩,
          .relatedProvision, "30万元（30,000,000分）重大损失门槛。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 1, "2.2"⟩,
            "（二）造成经济损失150万元以上的；"⟩,
          .relatedProvision, "150万元（150,000,000分）情节特别严重门槛。"⟩ ]
     conclusion := "在互斥分项核算口径下，法定经济损失等于立案时剔除另列挽损费用及无法实现债权后的财产净损、为挽回损失支付的必要开支费用、立案后至提起公诉前持续发生的损失以及已具法定事由的无法实现债权之和（确保挽损费用仅计一次）；立案后任何途径挽回或客观减少的损失一律不予扣减，仅在立案后挽损额大于 0 时构成酌定从轻处罚情节。"
     scopeNote := "首字段 `netPropertyLossAtFilingExclExpensesAndDebtFen` 专指剔除另列挽损费用及无法实现债权后的立案时财产净损（且不含立案前已实际挽回部分）；若审计报告已给出含挽损费用的立案时实际损失总额，应改用 `art8InclusiveTotalEconomicLossModel` 直接取数而不再相加。"
     assumptions :=
       [ "全部金额以整分（1元 = 100分）输入。"
       , "首字段 `netPropertyLossAtFilingExclExpensesAndDebtFen` 已从审计总额中剔除另列挽损开支费用及无法实现债权，与其余分项两两互斥，确保必要挽损费用仅计一次。" ]
     externalFacts := ["立案时点、提起公诉时点、剔除重复项后的立案时财产净损与必要挽损支出审计额、公诉前持续损失、债权无法实现事由及立案后挽回金额。"] },
   fun a =>
     let debtPart :=
       match a.unrecoverableDebtGround with
       | some g =>
           if unrecoverableDebtGrounds.expected.contains g then a.unrecoverableReceivableFen
           else 0
       | none => 0
     let totalLoss :=
       a.netPropertyLossAtFilingExclExpensesAndDebtFen +
       a.remediationExpensesAtFilingFen +
       a.continuingLossBeforeProsecutionFen +
       debtPart
     let postRecovered :=
       a.postFilingRecoveredByOffenderOrRelativesFen +
       a.postFilingRecoveredByOrgansOrUnitFen +
       a.postFilingReducedByObjectiveCausesFen
     let tier :=
       if 150_000_000 ≤ totalLoss then some .especiallySerious
       else if 30_000_000 ≤ totalLoss then some .majorLoss
       else none
     let leniency := FactStatus.ofBool (decide (1 ≤ postRecovered))
     { statutoryEconomicLossFen := totalLoss
       postFilingTotalRecoveredFen := postRecovered
       lossTierByAmount := tier
       discretionaryLeniencyEligible := leniency }⟩

/-- 《解释（一）》第8条第1—3款含挽损费用审计总额口径模型：
当审计结论已将必要挽损开支计入立案时实际损失总额（`inclusiveActualLossAtFilingFen`）时，直接以该总额衔接公诉前持续损失与无法实现债权，不再重复叠加 `includedRemediationExpensesFen`，防止挽损费用二次计入。 -/
@[legal_model] def art8InclusiveTotalEconomicLossModel :
    LegalModel (InclusiveFilingLossAccounting → EconomicLossAssessment) :=
  ⟨{ source := art8EconomicLossModel.reading.source
     methods := [.literal, .systematic]
     supporting := art8EconomicLossModel.reading.supporting
     conclusion := "当审计口径已给出包含必要挽损开支在内的立案时实际损失总额时，按含费用总额直接计入法定经济损失而不再另加 `includedRemediationExpensesFen`，确保挽损费用只计一次；该口径与互斥分项净损口径在 `inclusiveActualLossAtFilingFen = netPropertyLossAtFilingExclExpensesAndDebtFen + remediationExpensesAtFilingFen` 时完全等价。"
     scopeNote := "适用于司法审计已合并计列立案时直接损失与必要挽损开支的案件；`includedRemediationExpensesFen` 仅作总额内含明细备查，不作二次相加。"
     assumptions :=
       [ "全部金额以整分（1元 = 100分）输入。"
       , "`inclusiveActualLossAtFilingFen` 已包含 `includedRemediationExpensesFen`（正常审计口径满足 `includedRemediationExpensesFen ≤ inclusiveActualLossAtFilingFen`），且不包含另列的公诉前持续损失与无法实现债权。" ]
     externalFacts := ["立案时含挽损费用的实际损失审计总额及内含挽损费用明细、公诉前持续损失、债权无法实现事由及立案后挽回金额。"] },
   fun b =>
     art8EconomicLossModel.expected
       { netPropertyLossAtFilingExclExpensesAndDebtFen := b.inclusiveActualLossAtFilingFen
         remediationExpensesAtFilingFen := 0
         continuingLossBeforeProsecutionFen := b.continuingLossBeforeProsecutionFen
         unrecoverableDebtGround := b.unrecoverableDebtGround
         unrecoverableReceivableFen := b.unrecoverableReceivableFen
         postFilingRecoveredByOffenderOrRelativesFen := b.postFilingRecoveredByOffenderOrRelativesFen
         postFilingRecoveredByOrgansOrUnitFen := b.postFilingRecoveredByOrgansOrUnitFen
         postFilingReducedByObjectiveCausesFen := b.postFilingReducedByObjectiveCausesFen }⟩

private theorem art8InclusiveTotalEconomicLossModel_anchor :
    art8InclusiveTotalEconomicLossModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 8, "1"⟩ ∧
    art8InclusiveTotalEconomicLossModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 8, "2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 8, "3"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.2"⟩ ] := ⟨rfl, rfl⟩

private theorem art8EconomicLossModel_anchor :
    art8EconomicLossModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 8, "1"⟩ ∧
    art8EconomicLossModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 8, "2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 8, "3"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "1.2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 1, "2.2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 9（第8条第3款立案后挽损不扣减不变性定理）：无论立案后由行为人亲友、司法机关、单位或客观原因挽回多少经济损失（哪怕全额甚至超额挽回），法定经济损失认定额 `statutoryEconomicLossFen` 与定罪量刑数额档位 `lossTierByAmount` 恒保持不变，而酌定从轻情节恰在立案后挽损总额 `≥ 1` 分时成立。 -/
theorem art8_post_filing_recovery_invariance
    (a : EconomicLossAccounting) (r₁ r₂ r₃ : Nat) :
    let a' : EconomicLossAccounting :=
      { a with
        postFilingRecoveredByOffenderOrRelativesFen := r₁
        postFilingRecoveredByOrgansOrUnitFen := r₂
        postFilingReducedByObjectiveCausesFen := r₃ }
    (art8EconomicLossModel.expected a').statutoryEconomicLossFen =
      (art8EconomicLossModel.expected a).statutoryEconomicLossFen ∧
    (art8EconomicLossModel.expected a').lossTierByAmount =
      (art8EconomicLossModel.expected a).lossTierByAmount ∧
    ((art8EconomicLossModel.expected a').discretionaryLeniencyEligible = .established ↔
      1 ≤ r₁ + r₂ + r₃) := by
  refine ⟨rfl, rfl, ?_⟩
  by_cases h : 1 ≤ r₁ + r₂ + r₃ <;>
    simp [art8EconomicLossModel, FactStatus.ofBool, h]

/-- 定理 10（立案时点截断非对称性与无法实现债权并入定理）：
同一笔 `20_000_000` 分（20万元）款项在 `40_000_000` 分（40万元）初始损失案中，若于立案前挽回使立案时实际损失降至 `20_000_000` 分，则不达 `30_000_000` 分入罪线（`none`）；若于立案后挽回，则法定损失仍为 `40_000_000` 分（`some .majorLoss`）；且具备第8条第2款任一法定事由的无法实现债权与公诉前持续损失均全额计入。 -/
theorem art8_filing_cutoff_asymmetry (g : UnrecoverableDebtGround) :
    let preFilingRecovered : EconomicLossAccounting :=
      { netPropertyLossAtFilingExclExpensesAndDebtFen := 20_000_000
        remediationExpensesAtFilingFen := 0
        continuingLossBeforeProsecutionFen := 0
        unrecoverableDebtGround := none
        unrecoverableReceivableFen := 0
        postFilingRecoveredByOffenderOrRelativesFen := 0
        postFilingRecoveredByOrgansOrUnitFen := 0
        postFilingReducedByObjectiveCausesFen := 0 }
    let postFilingRecovered : EconomicLossAccounting :=
      { netPropertyLossAtFilingExclExpensesAndDebtFen := 40_000_000
        remediationExpensesAtFilingFen := 0
        continuingLossBeforeProsecutionFen := 0
        unrecoverableDebtGround := none
        unrecoverableReceivableFen := 0
        postFilingRecoveredByOffenderOrRelativesFen := 20_000_000
        postFilingRecoveredByOrgansOrUnitFen := 0
        postFilingReducedByObjectiveCausesFen := 0 }
    let withContinuingAndBadDebt : EconomicLossAccounting :=
      { netPropertyLossAtFilingExclExpensesAndDebtFen := 20_000_000
        remediationExpensesAtFilingFen := 5_000_000
        continuingLossBeforeProsecutionFen := 10_000_000
        unrecoverableDebtGround := some g
        unrecoverableReceivableFen := 115_000_000
        postFilingRecoveredByOffenderOrRelativesFen := 150_000_000
        postFilingRecoveredByOrgansOrUnitFen := 0
        postFilingReducedByObjectiveCausesFen := 0 }
    (art8EconomicLossModel.expected preFilingRecovered).lossTierByAmount = none ∧
    (art8EconomicLossModel.expected preFilingRecovered).discretionaryLeniencyEligible = .negated ∧
    (art8EconomicLossModel.expected postFilingRecovered).statutoryEconomicLossFen = 40_000_000 ∧
    (art8EconomicLossModel.expected postFilingRecovered).lossTierByAmount = some .majorLoss ∧
    (art8EconomicLossModel.expected postFilingRecovered).discretionaryLeniencyEligible = .established ∧
    (art8EconomicLossModel.expected withContinuingAndBadDebt).statutoryEconomicLossFen = 150_000_000 ∧
    (art8EconomicLossModel.expected withContinuingAndBadDebt).lossTierByAmount = some .especiallySerious := by
  cases g <;> decide

/-- 定理 10b（第8条分项净损与含费用审计总额等价条件、挽损费用防重复计入及全称分档定理）：
1. 对任意互斥分项核算记录 `a`，法定经济损失恒等于净损、挽损费用、公诉前持续损失与有效无法实现债权之和，且数额分档严格满足 `< 30_000_000` 为 `none`、`[30_000_000, 150_000_000)` 为 `some .majorLoss`、`≥ 150_000_000` 为 `some .especiallySerious`；
2. 独立含费用审计总额口径 `b` 与互斥分项净损口径 `a`（在相同的公诉前持续损失、债权与立案后挽回字段下）法定经济损失相等，当且仅当 `b.inclusiveActualLossAtFilingFen = a.netPropertyLossAtFilingExclExpensesAndDebtFen + a.remediationExpensesAtFilingFen`，且此时两口径完整输出完全一致；
3. 当 `b.includedRemediationExpensesFen ≤ b.inclusiveActualLossAtFilingFen` 时，按净损 `inclusive - expenses` 拆回分项口径严格保持结果不变（保证必要挽损支出仅计一次）；反之若将含费用总额误填入净损字段并再次填入非零挽损费用，法定损失必被高估该笔费用；
4. 边界回归：28万元净损加1万元必要挽损支出（及含该1万元在内的29万元审计总额）均得 `29_000_000` 分、未达30万元线（`none`）；29万元净损加1万元必要挽损支出（及含该1万元在内的30万元审计总额）均得 `30_000_000` 分、精确跨入 `some .majorLoss`。 -/
theorem art8_itemized_vs_inclusive_equivalence_and_universal_tiers :
    let debtOf (g : Option UnrecoverableDebtGround) (recv : Nat) : Nat :=
      match g with
      | some _ => recv
      | none => 0
    let itemizedTotal (a : EconomicLossAccounting) : Nat :=
      a.netPropertyLossAtFilingExclExpensesAndDebtFen +
      a.remediationExpensesAtFilingFen +
      a.continuingLossBeforeProsecutionFen +
      debtOf a.unrecoverableDebtGround a.unrecoverableReceivableFen
    -- 1. 全称分项加总与三档充要刻画
    (∀ a : EconomicLossAccounting,
      (art8EconomicLossModel.expected a).statutoryEconomicLossFen = itemizedTotal a ∧
      ((art8EconomicLossModel.expected a).lossTierByAmount = none ↔
        itemizedTotal a < 30_000_000) ∧
      ((art8EconomicLossModel.expected a).lossTierByAmount = some .majorLoss ↔
        30_000_000 ≤ itemizedTotal a ∧ itemizedTotal a < 150_000_000) ∧
      ((art8EconomicLossModel.expected a).lossTierByAmount = some .especiallySerious ↔
        150_000_000 ≤ itemizedTotal a)) ∧
    -- 2. 独立含费用总额与互斥分项净损口径的精确等价条件
    (∀ (net rem incl inclRem cont recv r₁ r₂ r₃ : Nat) (g : Option UnrecoverableDebtGround),
      let a : EconomicLossAccounting := ⟨net, rem, cont, g, recv, r₁, r₂, r₃⟩
      let b : InclusiveFilingLossAccounting := ⟨incl, inclRem, cont, g, recv, r₁, r₂, r₃⟩
      ((art8InclusiveTotalEconomicLossModel.expected b).statutoryEconomicLossFen =
          (art8EconomicLossModel.expected a).statutoryEconomicLossFen ↔
        incl = net + rem) ∧
      (incl = net + rem →
        art8InclusiveTotalEconomicLossModel.expected b = art8EconomicLossModel.expected a)) ∧
    -- 3. 含费用总额无重复拆回分项等价性与重复计入高估反证
    (∀ b : InclusiveFilingLossAccounting,
      (b.includedRemediationExpensesFen ≤ b.inclusiveActualLossAtFilingFen →
        art8EconomicLossModel.expected
          { netPropertyLossAtFilingExclExpensesAndDebtFen :=
              b.inclusiveActualLossAtFilingFen - b.includedRemediationExpensesFen
            remediationExpensesAtFilingFen := b.includedRemediationExpensesFen
            continuingLossBeforeProsecutionFen := b.continuingLossBeforeProsecutionFen
            unrecoverableDebtGround := b.unrecoverableDebtGround
            unrecoverableReceivableFen := b.unrecoverableReceivableFen
            postFilingRecoveredByOffenderOrRelativesFen := b.postFilingRecoveredByOffenderOrRelativesFen
            postFilingRecoveredByOrgansOrUnitFen := b.postFilingRecoveredByOrgansOrUnitFen
            postFilingReducedByObjectiveCausesFen := b.postFilingReducedByObjectiveCausesFen } =
        art8InclusiveTotalEconomicLossModel.expected b) ∧
      (0 < b.includedRemediationExpensesFen →
        (art8EconomicLossModel.expected
          { netPropertyLossAtFilingExclExpensesAndDebtFen := b.inclusiveActualLossAtFilingFen
            remediationExpensesAtFilingFen := b.includedRemediationExpensesFen
            continuingLossBeforeProsecutionFen := b.continuingLossBeforeProsecutionFen
            unrecoverableDebtGround := b.unrecoverableDebtGround
            unrecoverableReceivableFen := b.unrecoverableReceivableFen
            postFilingRecoveredByOffenderOrRelativesFen := b.postFilingRecoveredByOffenderOrRelativesFen
            postFilingRecoveredByOrgansOrUnitFen := b.postFilingRecoveredByOrgansOrUnitFen
            postFilingReducedByObjectiveCausesFen := b.postFilingReducedByObjectiveCausesFen }).statutoryEconomicLossFen =
          (art8InclusiveTotalEconomicLossModel.expected b).statutoryEconomicLossFen +
            b.includedRemediationExpensesFen)) ∧
    -- 4. 30万元数额线回归：28万净损+1万（与含1万的29万审计总额）均落在线下，29万净损+1万（与含1万的30万审计总额）均跨入重大损失
    (let net28Plus1 : EconomicLossAccounting := ⟨28_000_000, 1_000_000, 0, none, 0, 0, 0, 0⟩
     let incl29With1 : InclusiveFilingLossAccounting := ⟨29_000_000, 1_000_000, 0, none, 0, 0, 0, 0⟩
     let net29Plus1 : EconomicLossAccounting := ⟨29_000_000, 1_000_000, 0, none, 0, 0, 0, 0⟩
     let incl30With1 : InclusiveFilingLossAccounting := ⟨30_000_000, 1_000_000, 0, none, 0, 0, 0, 0⟩
     (art8EconomicLossModel.expected net28Plus1).statutoryEconomicLossFen = 29_000_000 ∧
     (art8EconomicLossModel.expected net28Plus1).lossTierByAmount = none ∧
     art8InclusiveTotalEconomicLossModel.expected incl29With1 =
       art8EconomicLossModel.expected net28Plus1 ∧
     (art8EconomicLossModel.expected net29Plus1).statutoryEconomicLossFen = 30_000_000 ∧
     (art8EconomicLossModel.expected net29Plus1).lossTierByAmount = some .majorLoss ∧
     art8InclusiveTotalEconomicLossModel.expected incl30With1 =
       art8EconomicLossModel.expected net29Plus1) := by
  have hDebt : ∀ (g : Option UnrecoverableDebtGround) (recv : Nat),
      (match g with
       | some g' => if unrecoverableDebtGrounds.expected.contains g' then recv else 0
       | none => 0) =
      (match g with | some _ => recv | none => 0) := by
    intro g recv
    cases g with
    | none => rfl
    | some g' => cases g' <;> rfl
  refine ⟨?_, ?_, ?_, by decide⟩
  · intro a
    rcases a with ⟨net, rem, cont, g, recv, r₁, r₂, r₃⟩
    simp only [art8EconomicLossModel, hDebt]
    generalize net + rem + cont + (match g with | some _ => recv | none => 0) = tot
    refine ⟨trivial, ?_, ?_, ?_⟩
    · by_cases h150 : 150_000_000 ≤ tot
      · simp [h150]; omega
      · by_cases h30 : 30_000_000 ≤ tot
        · simp [h150, h30]
        · simp [h150, h30]; omega
    · by_cases h150 : 150_000_000 ≤ tot
      · simp [h150]
      · by_cases h30 : 30_000_000 ≤ tot
        · simp [h150, h30]; omega
        · simp [h150, h30]
    · by_cases h150 : 150_000_000 ≤ tot
      · simp [h150]
      · by_cases h30 : 30_000_000 ≤ tot
        · simp [h150, h30]
        · simp [h150, h30]
  · intro net rem incl inclRem cont recv r₁ r₂ r₃ g
    constructor
    · simp only [art8InclusiveTotalEconomicLossModel, art8EconomicLossModel, hDebt]
      omega
    · intro hEq
      simp only [art8InclusiveTotalEconomicLossModel, art8EconomicLossModel,
        hDebt, hEq, Nat.add_zero]
  · intro b
    rcases b with ⟨incl, inclRem, cont, g, recv, r₁, r₂, r₃⟩
    constructor
    · intro hle
      have hSub : incl - inclRem + inclRem = incl := Nat.sub_add_cancel hle
      simp only [art8InclusiveTotalEconomicLossModel, art8EconomicLossModel,
        hDebt, hSub, Nat.add_zero]
    · intro _
      simp only [art8InclusiveTotalEconomicLossModel, art8EconomicLossModel, hDebt]
      omega

/-- 《解释（一）》第6条以危害结果为条件的渎职犯罪追诉期限起算日输入（以日序号计）。 -/
@[legal_model] structure LimitationCalcInput where
  conductDay : Nat
  harmResultDays : List Nat
  deriving DecidableEq, Repr

/-- 《解释（一）》第6条：结果犯渎职罪追诉期限从危害结果发生之日（数个危害结果从最后一个危害结果发生之日）起算。 -/
@[legal_model] def art6LimitationStartModel :
    LegalModel (LimitationCalcInput → Option Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 6, "1"⟩,
       "以危害结果为条件的渎职犯罪的追诉期限，从危害结果发生之日起计算；有数个危害结果的，从最后一个危害结果发生之日起计算。"⟩
     methods := [.literal]
     conclusion := "尚未发生危害结果或存在早于渎职行为日的非法结果日期时返回 none；否则返回全部危害结果发生日中的最晚日（最大值）。"
     scopeNote := "仅核定追诉期限起算日，具体5年、10年、15年追诉期限档位结合刑法第87条法定最高刑确定。"
     assumptions := ["各日期统一转换为单调递增的公历日序号。"]
     externalFacts := ["渎职行为实施日及各法定危害结果发生日。"] },
   fun inp =>
     if inp.harmResultDays.isEmpty ||
        !(inp.harmResultDays.all (fun d => decide (inp.conductDay ≤ d))) then
       none
     else
       some (inp.harmResultDays.foldr Nat.max 0)⟩

private theorem art6LimitationStartModel_anchor :
    art6LimitationStartModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 6, "1"⟩ ∧
    art6LimitationStartModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 11（第6条结果犯追诉时效最晚结果日起算、成员性唯一最大值锁定、顺序无关性与延后效应定理）：
1. 返回 `none` 当且仅当危害结果列表为空或存在早于行为日的日期；
2. 输入合法时，起算日等于危害结果发生日列表的最大值（同时证明 `startDay ∈ xs` 与 `∀ d ∈ xs, d ≤ startDay`，唯一锁定为实际最晚结果日、排斥 `max + 1` 等偏移实现），对结果录入顺序置换不变（`Perm`），且当存在迟于行为日发生的危害结果时严格晚于行为实施日；
3. 附重复日期、逆序、早于行为日及空列表边界回归见证。 -/
theorem art6_limitation_starts_at_last_harm_result
    (conductDay : Nat) (xs ys : List Nat) :
    (art6LimitationStartModel.expected ⟨conductDay, xs⟩ = none ↔
      xs = [] ∨ ∃ d ∈ xs, d < conductDay) ∧
    (xs.Perm ys →
      art6LimitationStartModel.expected ⟨conductDay, xs⟩ =
        art6LimitationStartModel.expected ⟨conductDay, ys⟩) ∧
    (∀ startDay : Nat,
      art6LimitationStartModel.expected ⟨conductDay, xs⟩ = some startDay →
        startDay ∈ xs ∧
        conductDay ≤ startDay ∧
        (∀ d ∈ xs, d ≤ startDay) ∧
        (∀ d ∈ xs, conductDay < d → conductDay < startDay)) ∧
    art6LimitationStartModel.expected ⟨10, [12, 15]⟩ = some 15 ∧
    art6LimitationStartModel.expected ⟨10, [15, 12]⟩ = some 15 ∧
    art6LimitationStartModel.expected ⟨10, [15, 12, 15]⟩ = some 15 ∧
    art6LimitationStartModel.expected ⟨10, [12, 15]⟩ ≠ some 16 ∧
    art6LimitationStartModel.expected ⟨10, [9, 15]⟩ = none ∧
    art6LimitationStartModel.expected ⟨10, []⟩ = none := by
  have hmax_ge : ∀ (l : List Nat) (d : Nat), d ∈ l → d ≤ l.foldr Nat.max 0 := by
    intro l
    induction l with
    | nil =>
        intro d hd
        cases hd
    | cons y rest ih =>
        intro d hd
        simp only [List.foldr_cons]
        rcases List.mem_cons.mp hd with hdy | hmem
        · rw [hdy]
          exact Nat.le_max_left y (rest.foldr Nat.max 0)
        · exact Nat.le_trans (ih d hmem) (Nat.le_max_right y (rest.foldr Nat.max 0))
  have hmax_mem : ∀ (l : List Nat), l ≠ [] → l.foldr Nat.max 0 ∈ l := by
    intro l
    induction l with
    | nil => intro h; exact absurd rfl h
    | cons y rest ih =>
        intro _
        cases rest with
        | nil => simp
        | cons z zs =>
            change (if y ≤ (z :: zs).foldr Nat.max 0 then (z :: zs).foldr Nat.max 0 else y) ∈ y :: z :: zs
            split
            · exact List.mem_cons_of_mem y (ih (List.cons_ne_nil z zs))
            · exact List.mem_cons_self
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · cases xs with
    | nil => simp [art6LimitationStartModel]
    | cons d rest =>
        change (if (d :: rest).isEmpty || !((d :: rest).all (fun z => decide (conductDay ≤ z))) then
            none else some ((d :: rest).foldr Nat.max 0)) = none ↔
          d :: rest = [] ∨ ∃ z ∈ d :: rest, z < conductDay
        cases hb : (d :: rest).all (fun z => decide (conductDay ≤ z)) with
        | false =>
            have hex : ∃ z ∈ (d :: rest), z < conductDay := by
              have hnotall : ¬ ∀ z ∈ (d :: rest), decide (conductDay ≤ z) = true := by
                intro hall
                have htrue : (d :: rest).all (fun z => decide (conductDay ≤ z)) = true :=
                  List.all_eq_true.mpr hall
                rw [hb] at htrue
                cases htrue
              rw [Classical.not_forall] at hnotall
              rcases hnotall with ⟨z, hz⟩
              rw [Classical.not_imp] at hz
              rcases hz with ⟨hmem, hndec⟩
              have hnle : ¬ conductDay ≤ z := fun hle => hndec (decide_eq_true hle)
              exact ⟨z, hmem, by omega⟩
            exact ⟨fun _ => Or.inr hex, fun _ => rfl⟩
        | true =>
            have hno : ¬ (d :: rest = [] ∨ ∃ z ∈ d :: rest, z < conductDay) := by
              rintro (hempty | ⟨z, hz, hlt⟩)
              · cases hempty
              · have hle := of_decide_eq_true (List.all_eq_true.mp hb z hz)
                omega
            exact ⟨fun h => (by cases h), fun h => False.elim (hno h)⟩
  · intro hperm
    have hempty : xs.isEmpty = ys.isEmpty := by
      cases xs with
      | nil =>
          have := hperm.nil_eq
          subst this
          rfl
      | cons a as =>
          cases ys with
          | nil => cases hperm.symm.nil_eq
          | cons b bs => rfl
    have hall :
        xs.all (fun d => decide (conductDay ≤ d)) =
          ys.all (fun d => decide (conductDay ≤ d)) :=
      hperm.all_eq (f := fun d => decide (conductDay ≤ d))
    have hfold : xs.foldr Nat.max 0 = ys.foldr Nat.max 0 := by
      apply hperm.foldr_eq'
      intro a _ b _ c
      exact Nat.max_left_comm b a c
    simp only [art6LimitationStartModel, hempty, hall, hfold]
  · intro startDay hsome
    cases xs with
    | nil => simp [art6LimitationStartModel] at hsome
    | cons y rest =>
        change (if (y :: rest).isEmpty || !((y :: rest).all (fun d => decide (conductDay ≤ d))) then
            none else some ((y :: rest).foldr Nat.max 0)) = some startDay at hsome
        cases hball : (y :: rest).all (fun d => decide (conductDay ≤ d)) with
        | false =>
            rw [hball] at hsome
            simp at hsome
        | true =>
            rw [hball] at hsome
            simp at hsome
            rw [← hsome]
            have hyle : conductDay ≤ y :=
              of_decide_eq_true (List.all_eq_true.mp hball y (List.mem_cons_self ..))
            have hymax : y ≤ (y :: rest).foldr Nat.max 0 :=
              hmax_ge (y :: rest) y (List.mem_cons_self ..)
            refine ⟨hmax_mem (y :: rest) (List.cons_ne_nil y rest),
              Nat.le_trans hyle hymax, fun d hd => hmax_ge (y :: rest) d hd, ?_⟩
            intro d hd hgt
            exact Nat.lt_of_lt_of_le hgt (hmax_ge (y :: rest) d hd)

/-! ## 3. 第397条非对称自由刑跃迁与《解释（一）》第2条双向特别法回落机制 -/

/-- 法定自由刑闭区间（有期徒刑上下限以整月计，1 年 = 12 个月，单罪有期徒刑上限按第45条计为 180 个月；并标明本档是否包含拘役）。 -/
@[legal_model] structure CustodialBand where
  lowerMonths : Nat
  upperMonths : Nat
  allowsCriminalDetention : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第397条第1款与第2款量刑核验输入。 -/
@[legal_model] structure Art397CaseFacts where
  subjectEligible : FactStatus
  isAbuseOrDereliction : Bool
  venalMalpractice : FactStatus
  severityTier : Option LossSeverityTier
  specialChapter9ProvisionApplies : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第397条第1款（普通滥用职权/玩忽职守：`0–36` / `36–84` 个月）与第2款（徇私舞弊：`0–60` / `60–120` 个月）及“本法另有规定的，依照规定”量刑模型。 -/
@[legal_model] def art397SentencingModel :
    LegalModel (Art397CaseFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩,
       "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 397, "2"⟩,
            "国家机关工作人员徇私舞弊，犯前款罪的，处五年以下有期徒刑或者拘役；情节特别严重的，处五年以上十年以下有期徒刑。本法另有规定的，依照规定。"⟩,
          .relatedProvision, "第397条第2款徇私舞弊升格为五年以下及五年以上十年以下两档。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条三年以下、三年以上七年以下、五年以下、五年以上十年以下均含本数。"⟩ ]
     conclusion := "触犯本法另有规定的专门条款时本条退让（返回 none）；主体或徇私舞弊事实未定、未实施滥用职权/玩忽职守或未达重大损失时亦不返回刑档；普通档为 [0, 36]（含拘役）与 [36, 84] 个月，徇私舞弊档升格为 [0, 60]（含拘役）与 [60, 120] 个月。"
     scopeNote := "有期徒刑下限（6个月）与拘役（1至6个月）的内部选科在允许拘役的基本档中合并表示为 0 至法定上限整月。"
     assumptions := ["1 年 = 12 个月：3 年 = 36 个月，5 年 = 60 个月，7 年 = 84 个月，10 年 = 120 个月。"]
     externalFacts := ["主体适格性、滥用职权或玩忽职守行为、是否徇私舞弊、损失严重程度档位及是否触犯专门法条。"] },
   fun f =>
     if f.specialChapter9ProvisionApplies || !f.isAbuseOrDereliction then
       none
     else
       match f.subjectEligible, f.venalMalpractice, f.severityTier with
       | .established, .negated, some .majorLoss =>
           some ⟨0, 36, true⟩
       | .established, .negated, some .especiallySerious =>
           some ⟨36, 84, false⟩
       | .established, .established, some .majorLoss =>
           some ⟨0, 60, true⟩
       | .established, .established, some .especiallySerious =>
           some ⟨60, 120, false⟩
       | _, _, _ => none⟩

private theorem art397SentencingModel_anchor :
    art397SentencingModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩ ∧
    art397SentencingModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 397, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 12（第397条第1款与第2款非对称自由刑跃迁及特别法退让定理）：
1. 普通渎职基本档 `[0, 36]` 个月（含拘役）与特别严重档 `[36, 84]` 个月，在“徇私舞弊”成立时分别升格为 `[0, 60]` 个月（上限 `+24` 个月）与 `[60, 120]` 个月（下限 `+24` 个月、上限 `+36` 个月），呈现非对称上限增幅；
2. 一旦触发“本法另有规定的，依照规定”（`specialChapter9ProvisionApplies = true`），第397条两款一律退让（返回 `none`）。 -/
theorem art397_venal_asymmetric_escalation
    (venal : FactStatus) (tier : Option LossSeverityTier) :
    let mkCase (v : FactStatus) (t : Option LossSeverityTier) (spec : Bool) : Art397CaseFacts :=
      { subjectEligible := .established
        isAbuseOrDereliction := true
        venalMalpractice := v
        severityTier := t
        specialChapter9ProvisionApplies := spec }
    art397SentencingModel.expected (mkCase .negated (some .majorLoss) false) =
      some ⟨0, 36, true⟩ ∧
    art397SentencingModel.expected (mkCase .negated (some .especiallySerious) false) =
      some ⟨36, 84, false⟩ ∧
    art397SentencingModel.expected (mkCase .established (some .majorLoss) false) =
      some ⟨0, 60, true⟩ ∧
    art397SentencingModel.expected (mkCase .established (some .especiallySerious) false) =
      some ⟨60, 120, false⟩ ∧
    (60 - 36 = 24 ∧ 120 - 84 = 36 ∧ 24 < 36) ∧
    art397SentencingModel.expected (mkCase venal tier true) = none ∧
    art397SentencingModel.expected (mkCase .undetermined tier false) = none := by
  refine ⟨rfl, rfl, rfl, rfl, by decide, rfl, ?_⟩
  cases tier with
  | none => rfl
  | some t => cases t <;> rfl

/-- 定理 13（第397条与第99条“以上、以下包括本数”无缝衔接及完备判据定理）：
1. 第397条第1款两档在 `36` 个月处无缝衔接，第2款两档在 `60` 个月处无缝衔接；
2. 返回 `some band` 当且仅当未触犯专门条款、已实施滥用职权或玩忽职守、主体已确证适格、徇私舞弊已查明（确证或否定）且已达重大损失或情节特别严重。 -/
theorem art397_contiguous_boundary_stitching (f : Art397CaseFacts) :
    ((art397SentencingModel.expected f).isSome = true ↔
      f.specialChapter9ProvisionApplies = false ∧
      f.isAbuseOrDereliction = true ∧
      f.subjectEligible = .established ∧
      (f.venalMalpractice = .established ∨ f.venalMalpractice = .negated) ∧
      (f.severityTier = some .majorLoss ∨ f.severityTier = some .especiallySerious)) ∧
    (∀ band : CustodialBand,
      art397SentencingModel.expected f = some band →
        band.lowerMonths < band.upperMonths ∧
        (band.allowsCriminalDetention = true ↔ band.lowerMonths = 0)) := by
  constructor
  · cases hs : f.specialChapter9ProvisionApplies <;>
      cases ha : f.isAbuseOrDereliction <;>
      cases he : f.subjectEligible <;>
      cases hv : f.venalMalpractice <;>
      cases ht : f.severityTier with
      | none => simp [art397SentencingModel, hs, ha, he, hv, ht]
      | some t => cases t <;> simp [art397SentencingModel, hs, ha, he, hv, ht]
  · intro band h
    cases hs : f.specialChapter9ProvisionApplies <;>
      cases ha : f.isAbuseOrDereliction <;>
      cases he : f.subjectEligible <;>
      cases hv : f.venalMalpractice <;>
      cases ht : f.severityTier with
      | none => simp [art397SentencingModel, hs, ha, he, hv, ht] at h
      | some t =>
          cases t <;>
            simp [art397SentencingModel, hs, ha, he, hv, ht] at h <;>
            (try subst h; decide)

/-- 《解释（一）》第2条第1款与第2款双向特别法优先与一般法回落路由输入。 -/
@[legal_model] structure Chapter9RoutingFacts where
  subjectEligible : FactStatus
  isAbuseOfPower : Bool
  specializedCandidate : Option MalfeasanceOffence
  specializedRequiresVenality : Bool
  venalMalpractice : FactStatus
  otherSpecializedElementsMet : FactStatus
  causesArt397MajorLoss : FactStatus
  deriving DecidableEq, Repr

/-- 《解释（一）》第2条双向路由结果：区分未定（`routingStatus = .undetermined`）、不构成犯罪（`.negated, none`）与确证适用的具体罪名（`.established, some offence`），并记录是否经由第2条第2款回落至第397条。 -/
@[legal_model] structure Chapter9RouteOutcome where
  routingStatus : FactStatus
  applicableOffence : Option MalfeasanceOffence
  usedArt2Para2Fallback : Bool
  deriving DecidableEq, Repr

/-- 《解释（一）》第2条第1款（触犯第398—419条专门规定的依照该规定）与第2款（因不具备徇私舞弊等情形不符合第398—419条规定但依法构成第397条犯罪的，回落至滥用职权罪或玩忽职守罪）路由模型。 -/
@[legal_model] def art2LexSpecialisRoutingModel :
    LegalModel (Chapter9RoutingFacts → Chapter9RouteOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 2, "1"⟩,
       "国家机关工作人员实施滥用职权或者玩忽职守犯罪行为，触犯刑法分则第九章第三百九十八条至第四百一十九条规定的，依照该规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 2, "2"⟩,
            "国家机关工作人员滥用职权或者玩忽职守，因不具备徇私舞弊等情形，不符合刑法分则第九章第三百九十八条至第四百一十九条的规定，但依法构成第三百九十七条规定的犯罪的，以滥用职权罪或者玩忽职守罪定罪处罚。"⟩,
          .relatedProvision, "第2条第2款欠缺徇私舞弊等专门构成要件时向第397条一般渎职罪的回落规则。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩,
            "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。"⟩,
          .relatedProvision, "第397条第1款滥用职权罪与玩忽职守罪基准及另有规定转引句。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩,
            "行政执法人员徇私舞弊，对依法应当移交司法机关追究刑事责任的不移交，情节严重的，处三年以下有期徒刑或者拘役；造成严重后果的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第402条以徇私舞弊为构成要件的专门渎职罪典型条款。"⟩ ]
     conclusion := "符合第398—419条专门渎职罪全部构成要件时优先适用专门罪名；若专门罪名要求徇私舞弊或其他特殊情形而该要件被排除（.negated），但行为已造成第397条规定的重大损失，则回落定滥用职权罪或玩忽职守罪，防止无罪空白。"
     scopeNote := "专门候选不得填第397条自身；若填第397条则直接按一般条款核验。"
     externalFacts := ["主体资格、行为属于滥用职权抑或玩忽职守、专门罪名各要件及徇私舞弊查证结果、是否达第397条重大损失。"] },
   fun f =>
     let generalOffence : MalfeasanceOffence :=
       if f.isAbuseOfPower then .abuseOfPower397 else .derelictionOfDuty397
     match f.subjectEligible with
     | .negated => ⟨.negated, none, false⟩
     | .undetermined => ⟨.undetermined, none, false⟩
     | .established =>
         let specialTarget : Option MalfeasanceOffence :=
           match f.specializedCandidate with
           | none => none
           | some .abuseOfPower397 => none
           | some .derelictionOfDuty397 => none
           | some s => some s
         match specialTarget with
         | none =>
             match f.causesArt397MajorLoss with
             | .established => ⟨.established, some generalOffence, false⟩
             | .negated => ⟨.negated, none, false⟩
             | .undetermined => ⟨.undetermined, none, false⟩
         | some spec =>
             let specFull :=
               if f.specializedRequiresVenality then
                 f.venalMalpractice.and f.otherSpecializedElementsMet
               else
                 f.otherSpecializedElementsMet
             match specFull with
             | .established => ⟨.established, some spec, false⟩
             | .undetermined => ⟨.undetermined, none, false⟩
             | .negated =>
                 match f.causesArt397MajorLoss with
                 | .established => ⟨.established, some generalOffence, true⟩
                 | .negated => ⟨.negated, none, false⟩
                 | .undetermined => ⟨.undetermined, none, false⟩⟩

private theorem art2LexSpecialisRoutingModel_anchor :
    art2LexSpecialisRoutingModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 2, "1"⟩ ∧
    art2LexSpecialisRoutingModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 2, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 14（特别法优于一般法定理）：对第398—419条中的任意专门渎职罪名 `spec`（如第402、408、408之一条），只要专门构成要件全部确证成立，不论行为同时是否满足第397条重大损失，均严格优先适用该专门罪名，绝不适用第397条。 -/
theorem lex_specialis_priority_over_art397
    (spec : MalfeasanceOffence)
    (hspec : spec ≠ .abuseOfPower397 ∧ spec ≠ .derelictionOfDuty397)
    (isAbuse reqVenal : Bool)
    (majorLoss : FactStatus) :
    art2LexSpecialisRoutingModel.expected
      { subjectEligible := .established
        isAbuseOfPower := isAbuse
        specializedCandidate := some spec
        specializedRequiresVenality := reqVenal
        venalMalpractice := .established
        otherSpecializedElementsMet := .established
        causesArt397MajorLoss := majorLoss } =
      ⟨.established, some spec, false⟩ := by
  rcases hspec with ⟨h1, h2⟩
  cases spec <;> try contradiction
  all_goals
    cases reqVenal <;> rfl

/-- 定理 15（《解释（一）》第2条第2款回落消除处罚漏洞定理）：
以第402条（要求“徇私舞弊”的不移交刑事案件罪）为专门候选时：
1. 徇私舞弊确证且符合不移交刑事案件严重情节时，定第402条（`usedArt2Para2Fallback = false`）；
2. 徇私舞弊被否定（`.negated`）导致不符合第402条规定，但行为造成第397条第1款“重大损失”时，依法回落定第397条滥用职权罪或玩忽职守罪（`usedArt2Para2Fallback = true`），彻底消除“无徇私舞弊即无罪”的处罚漏洞；
3. 若既无徇私舞弊、又未造成第397条重大损失，则不构成犯罪（`⟨.negated, none, false⟩`）；若徇私舞弊真值未定（`.undetermined`）且其他专门要件成立，则保持 `.undetermined` 不轻率降格。 -/
theorem art2_para2_fallback_prevents_impunity_gap (isAbuse : Bool) :
    let mkArt402 (venal major : FactStatus) : Chapter9RoutingFacts :=
      { subjectEligible := .established
        isAbuseOfPower := isAbuse
        specializedCandidate := some .nonTransferCriminalCase402
        specializedRequiresVenality := true
        venalMalpractice := venal
        otherSpecializedElementsMet := .established
        causesArt397MajorLoss := major }
    let mkDirect397 (cand : Option MalfeasanceOffence) (major : FactStatus) : Chapter9RoutingFacts :=
      { subjectEligible := .established
        isAbuseOfPower := isAbuse
        specializedCandidate := cand
        specializedRequiresVenality := false
        venalMalpractice := .negated
        otherSpecializedElementsMet := .negated
        causesArt397MajorLoss := major }
    let fallbackOffence : MalfeasanceOffence :=
      if isAbuse then .abuseOfPower397 else .derelictionOfDuty397
    art2LexSpecialisRoutingModel.expected (mkDirect397 none .established) =
      ⟨.established, some fallbackOffence, false⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkDirect397 (some .abuseOfPower397) .established) =
      ⟨.established, some fallbackOffence, false⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkDirect397 (some .derelictionOfDuty397) .established) =
      ⟨.established, some fallbackOffence, false⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkDirect397 none .negated) =
      ⟨.negated, none, false⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkDirect397 none .undetermined) =
      ⟨.undetermined, none, false⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkArt402 .established .established) =
      ⟨.established, some .nonTransferCriminalCase402, false⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkArt402 .negated .established) =
      ⟨.established, some fallbackOffence, true⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkArt402 .negated .negated) =
      ⟨.negated, none, false⟩ ∧
    art2LexSpecialisRoutingModel.expected (mkArt402 .undetermined .established) =
      ⟨.undetermined, none, false⟩ := by
  cases isAbuse <;> exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-! ## 4. 受贿 × 渎职的著名二元处断结构（数罪并罚 vs 第399条第4款择一重罪）与共谋三阶分流 -/

/-- 《刑法》第399条第1—3款司法渎职犯罪的法定情节与损失档位枚举。 -/
@[legal_model, legal_non_action] inductive JudicialPerversionTier where
  | basicPerversion
  | seriousCircumstance
  | especiallySeriousCircumstance
  | majorExecutionLoss
  | especiallyMajorExecutionLoss
  deriving DecidableEq, Repr

@[legal_model] def judicialPerversionTiers : LegalModel (List JudicialPerversionTier) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩,
       "司法工作人员徇私枉法、徇情枉法，对明知是无罪的人而使他受追诉、对明知是有罪的人而故意包庇不使他受追诉，或者在刑事审判活动中故意违背事实和法律作枉法裁判的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "2"⟩,
            "在民事、行政审判活动中故意违背事实和法律作枉法裁判，情节严重的，处五年以下有期徒刑或者拘役；情节特别严重的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第399条第2款民事、行政枉法裁判以情节严重为入罪起点。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "3"⟩,
            "在执行判决、裁定活动中，严重不负责任或者滥用职权，不依法采取诉讼保全措施、不履行法定执行职责，或者违法采取诉讼保全措施、强制执行措施，致使当事人或者其他人的利益遭受重大损失的，处五年以下有期徒刑或者拘役；致使当事人或者其他人的利益遭受特别重大损失的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第399条第3款执行活动渎职以利益遭受重大损失及特别重大损失分档。"⟩ ]
     conclusion := "区分第399条刑事追诉审判中的基本枉法、情节严重、情节特别严重，以及执行判决裁定中的重大损失与特别重大损失五类法定阶梯。"
     scopeNote := "民事、行政枉法裁判仅在达到情节严重或情节特别严重时入罪。" },
   [ .basicPerversion
   , .seriousCircumstance
   , .especiallySeriousCircumstance
   , .majorExecutionLoss
   , .especiallyMajorExecutionLoss ]⟩

@[legal_model] def judicialPerversionTiersMapping :
    LegalModel.EnumerationMapping judicialPerversionTiers where
  entries :=
    [ ("作枉法裁判", [.basicPerversion])
    , ("情节严重", [.seriousCircumstance])
    , ("情节特别严重", [.especiallySeriousCircumstance])
    , ("利益遭受重大损失", [.majorExecutionLoss])
    , ("利益遭受特别重大损失", [.especiallyMajorExecutionLoss]) ]

private theorem judicialPerversionTiers_anchor :
    judicialPerversionTiers.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩ ∧
    judicialPerversionTiers.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 399, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 399, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第3条、第4条与《刑法》第399条第4款中的罪数处断模式。 -/
@[legal_model, legal_non_action] inductive ConcurrenceDisposition where
  | singleMalfeasanceOnly
  | singleHeavierOffence
  | cumulativePunishment
  deriving DecidableEq, Repr

@[legal_model] def concurrenceDispositions : LegalModel (List ConcurrenceDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 3, "1"⟩,
       "国家机关工作人员实施渎职犯罪并收受贿赂，同时构成受贿罪的，除刑法另有规定外，以渎职犯罪和受贿罪数罪并罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 4, "1"⟩,
            "国家机关工作人员实施渎职行为，放纵他人犯罪或者帮助他人逃避刑事处罚，构成犯罪的，依照渎职罪的规定定罪处罚。"⟩,
          .relatedProvision, "第4条第1款单独依照渎职罪的规定定罪处罚。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 4, "2"⟩,
            "国家机关工作人员与他人共谋，利用其职务行为帮助他人实施其他犯罪行为，同时构成渎职犯罪和共谋实施的其他犯罪共犯的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第4条第2款（及刑法第399条第4款）依照处罚较重的规定定罪处罚。"⟩ ]
     conclusion := "识别单以渎职罪定罪处罚、依照处罚较重的规定定罪处罚（择一重罪）与数罪并罚三种法定罪数处断方式。"
     scopeNote := "仅在相关行为已依法构成犯罪的前提下适用。" },
   [ .singleMalfeasanceOnly
   , .singleHeavierOffence
   , .cumulativePunishment ]⟩

@[legal_model] def concurrenceDispositionsMapping :
    LegalModel.EnumerationMapping concurrenceDispositions where
  entries :=
    [ ("依照渎职罪的规定定罪处罚", [.singleMalfeasanceOnly])
    , ("依照处罚较重的规定定罪处罚", [.singleHeavierOffence])
    , ("数罪并罚", [.cumulativePunishment]) ]

private theorem concurrenceDispositions_anchor :
    concurrenceDispositions.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 3, "1"⟩ ∧
    concurrenceDispositions.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 4, "1"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 4, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 《刑法》第399条第1—3款量刑输入。 -/
@[legal_model] structure Art399CaseFacts where
  isJudicialStaff : Bool
  offenceBranch : MalfeasanceOffence
  hasIntentionalPerversion : Bool
  hasGrossIrresponsibilityOrAbuse : Bool
  tier : JudicialPerversionTier
  deriving DecidableEq, Repr

/-- 《刑法》第399条第1款（徇私枉法罪三档至10年以上）、第2款（民事、行政枉法裁判罪二档至5—10年）与第3款（执行判决、裁定失职/滥用职权罪二档至5—10年）量刑模型。 -/
@[legal_model] def art399SentencingModel :
    LegalModel (Art399CaseFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩,
       "司法工作人员徇私枉法、徇情枉法，对明知是无罪的人而使他受追诉、对明知是有罪的人而故意包庇不使他受追诉，或者在刑事审判活动中故意违背事实和法律作枉法裁判的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "2"⟩,
            "在民事、行政审判活动中故意违背事实和法律作枉法裁判，情节严重的，处五年以下有期徒刑或者拘役；情节特别严重的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第399条第2款民事、行政枉法裁判罪两档刑期。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "3"⟩,
            "在执行判决、裁定活动中，严重不负责任或者滥用职权，不依法采取诉讼保全措施、不履行法定执行职责，或者违法采取诉讼保全措施、强制执行措施，致使当事人或者其他人的利益遭受重大损失的，处五年以下有期徒刑或者拘役；致使当事人或者其他人的利益遭受特别重大损失的，处五年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第399条第3款执行活动失职或滥用职权两档刑期。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条以上、以下包括本数。"⟩ ]
     conclusion := "第1款刑事徇私枉法不以情节严重为入罪前提，设 [0, 60]、[60, 120]、[120, 180] 三档；第2款民事行政枉法裁判须达情节严重方入 [0, 60]，特别严重升至 [60, 120]；第3款执行渎职兼具严重不负责任与滥用职权两种罪过，按重大损失 [0, 60] 与特别重大损失 [60, 120] 处罚。"
     scopeNote := "第1款第三档“十年以上有期徒刑”按刑法第45条单罪有期徒刑上限表示为 [120, 180] 个月。"
     assumptions := ["1 年 = 12 个月，单罪有期徒刑最高 15 年 = 180 个月。"]
     externalFacts := ["司法工作人员身份、诉讼阶段（刑事追诉审判、民行审判、执行活动）、主观罪过及情节或损失档位。"] },
   fun f =>
     if !f.isJudicialStaff then
       none
     else
       match f.offenceBranch with
       | .judicialPerversionCriminal399Para1 =>
           if !f.hasIntentionalPerversion then none
           else
             match f.tier with
             | .basicPerversion => some ⟨0, 60, true⟩
             | .seriousCircumstance => some ⟨60, 120, false⟩
             | .especiallySeriousCircumstance => some ⟨120, 180, false⟩
             | .majorExecutionLoss => none
             | .especiallyMajorExecutionLoss => none
       | .civilAdminPerversion399Para2 =>
           if !f.hasIntentionalPerversion then none
           else
             match f.tier with
             | .seriousCircumstance => some ⟨0, 60, true⟩
             | .especiallySeriousCircumstance => some ⟨60, 120, false⟩
             | .basicPerversion => none
             | .majorExecutionLoss => none
             | .especiallyMajorExecutionLoss => none
       | .executionMalfeasance399Para3 =>
           if !f.hasGrossIrresponsibilityOrAbuse then none
           else
             match f.tier with
             | .majorExecutionLoss => some ⟨0, 60, true⟩
             | .especiallyMajorExecutionLoss => some ⟨60, 120, false⟩
             | .basicPerversion => none
             | .seriousCircumstance => none
             | .especiallySeriousCircumstance => none
       | _ => none⟩

private theorem art399SentencingModel_anchor :
    art399SentencingModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 399, "1"⟩ ∧
    art399SentencingModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 399, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 399, "3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 16（第399条内部三款入罪门槛与最高刑上限非对称定理）：
1. 在基本枉法档（尚未达“情节严重”）下，刑事徇私枉法（第1款）即处 `[0, 60]` 个月，而民事、行政枉法裁判（第2款）不构成犯罪（`none`）；
2. 在“情节特别严重”档下，刑事徇私枉法（第1款）升至 `[120, 180]` 个月（十年以上有期徒刑），比民事、行政枉法裁判（第2款）及执行活动特别重大损失（第3款）的 `[60, 120]` 个月法定最高刑高出整整 5 年（`60` 个月）；
3. 第3款执行渎职无需故意枉法即可因严重不负责任或滥用职权致重大损失而入 `[0, 60]` 个月。 -/
theorem art399_internal_three_paragraph_asymmetry :
    art399SentencingModel.expected
      ⟨true, .judicialPerversionCriminal399Para1, true, false, .basicPerversion⟩ =
        some ⟨0, 60, true⟩ ∧
    art399SentencingModel.expected
      ⟨true, .civilAdminPerversion399Para2, true, false, .basicPerversion⟩ = none ∧
    art399SentencingModel.expected
      ⟨true, .judicialPerversionCriminal399Para1, true, false, .seriousCircumstance⟩ =
        some ⟨60, 120, false⟩ ∧
    art399SentencingModel.expected
      ⟨true, .civilAdminPerversion399Para2, true, false, .seriousCircumstance⟩ =
        some ⟨0, 60, true⟩ ∧
    art399SentencingModel.expected
      ⟨true, .judicialPerversionCriminal399Para1, true, false, .especiallySeriousCircumstance⟩ =
        some ⟨120, 180, false⟩ ∧
    art399SentencingModel.expected
      ⟨true, .civilAdminPerversion399Para2, true, false, .especiallySeriousCircumstance⟩ =
        some ⟨60, 120, false⟩ ∧
    art399SentencingModel.expected
      ⟨true, .executionMalfeasance399Para3, false, true, .majorExecutionLoss⟩ =
        some ⟨0, 60, true⟩ ∧
    art399SentencingModel.expected
      ⟨true, .executionMalfeasance399Para3, false, true, .especiallyMajorExecutionLoss⟩ =
        some ⟨60, 120, false⟩ ∧
    art399SentencingModel.expected
      ⟨false, .judicialPerversionCriminal399Para1, true, true, .basicPerversion⟩ = none := by
  decide

/-- 受贿罪（刑法第385条）与第九章渎职犯罪同时构成时的处断与合并执行区间输入（两罪各自宣告的普通有期徒刑以整月计，`6 ≤ months ≤ 180`）。 -/
@[legal_model] structure BriberyMalfeasanceCase where
  malfeasanceOffence : MalfeasanceOffence
  malfeasanceConstituted : Bool
  briberyArt385Constituted : Bool
  malfeasanceTermMonths : Nat
  briberyTermMonths : Nat
  deriving DecidableEq, Repr

/-- 受贿 × 渎职处断输出：法定罪数处断方式，以及在普通有期徒刑（`6..180` 个月）下决定的执行刑期区间 `[lowerMonths, upperMonths]`。 -/
@[legal_model] structure BriberyMalfeasanceOutcome where
  disposition : ConcurrenceDisposition
  combinedLowerMonths : Nat
  combinedUpperMonths : Nat
  triggersArt399Para4Exception : Bool
  deriving DecidableEq, Repr

/-- 《解释（一）》第3条（原则数罪并罚）与《刑法》第399条第4款（前三款司法渎职收受贿赂构成第385条受贿罪的择一重罪处断）二元对偶模型。 -/
@[legal_model] def briberyMalfeasanceDualityModel :
    LegalModel (BriberyMalfeasanceCase → Option BriberyMalfeasanceOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 3, "1"⟩,
       "国家机关工作人员实施渎职犯罪并收受贿赂，同时构成受贿罪的，除刑法另有规定外，以渎职犯罪和受贿罪数罪并罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 399, "4"⟩,
            "司法工作人员收受贿赂，有前三款行为的，同时又构成本法第三百八十五条规定之罪的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第399条第4款“刑法另有规定”的唯一第399条例外：前三款行为同时构成第385条受贿罪的择一重罪处断。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩,
            "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。"⟩,
          .relatedProvision, "第397条无受贿择一重罪例外，适用数罪并罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩,
            "行政执法人员徇私舞弊，对依法应当移交司法机关追究刑事责任的不移交，情节严重的，处三年以下有期徒刑或者拘役；造成严重后果的，处三年以上七年以下有期徒刑。"⟩,
          .relatedProvision, "第402条无受贿择一重罪例外，适用数罪并罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 408, "1"⟩,
            "负有环境保护监督管理职责的国家机关工作人员严重不负责任，导致发生重大环境污染事故，致使公私财产遭受重大损失或者造成人身伤亡的严重后果的，处三年以下有期徒刑或者拘役。"⟩,
          .relatedProvision, "第408条无受贿择一重罪例外，适用数罪并罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩,
            "负有食品药品安全监督管理职责的国家机关工作人员，滥用职权或者玩忽职守，有下列情形之一，造成严重后果或者有其他严重情节的，处五年以下有期徒刑或者拘役；造成特别严重后果或者有其他特别严重情节的，处五年以上十年以下有期徒刑："⟩,
          .relatedProvision, "第408条之一无受贿择一重罪例外，适用数罪并罚。"⟩ ]
     conclusion := "当渎职犯罪与第385条受贿罪同时构成且各拟定普通有期徒刑（6至180个月）时：第399条第1—3款触发第399条第4款择一重罪，执行刑上下限均为两罪较重宣告刑 `max m b`；第397、398、400、402、408、408之一条无刑法例外，强制数罪并罚，有期徒刑执行区间为 `[max m b, min (m + b) 240]`（两项各不超过180个月故总和不超过360个月 < 420个月，第69条上限恒为20年即240个月）。"
     scopeNote := "仅比较两罪均构成普通有期徒刑（6..180个月）时的法定并罚/择一重罪结构；若仅构成渎职一罪（未构成受贿罪），则单以渎职罪处断 `[m, m]`。"
     assumptions := ["普通有期徒刑范围为 6 至 180 个月；两项普通有期徒刑之和 ≤ 360 个月 < 35 年（420 个月），按刑法第69条第1款数罪并罚最高不超过 20 年（240 个月）。"]
     externalFacts := ["渎职罪名归属、渎职罪与受贿罪是否各自构成、两罪各自评价的普通有期徒刑月数。"] },
   fun c =>
     if !c.malfeasanceConstituted then
       none
     else if !c.briberyArt385Constituted then
       if decide (6 ≤ c.malfeasanceTermMonths ∧ c.malfeasanceTermMonths ≤ 180) then
         some ⟨.singleMalfeasanceOnly, c.malfeasanceTermMonths, c.malfeasanceTermMonths, false⟩
       else none
     else if !(decide (6 ≤ c.malfeasanceTermMonths ∧ c.malfeasanceTermMonths ≤ 180) &&
               decide (6 ≤ c.briberyTermMonths ∧ c.briberyTermMonths ≤ 180)) then
       none
     else
       let heavier := Nat.max c.malfeasanceTermMonths c.briberyTermMonths
       let isArt399 :=
         match c.malfeasanceOffence with
         | .judicialPerversionCriminal399Para1 => true
         | .civilAdminPerversion399Para2 => true
         | .executionMalfeasance399Para3 => true
         | .abuseOfPower397 => false
         | .derelictionOfDuty397 => false
         | .stateSecrets398Para1 => false
         | .stateSecretsNonOrgan398Para2 => false
         | .releasingDetainee400Para1 => false
         | .detaineeEscapeNegligence400Para2 => false
         | .nonTransferCriminalCase402 => false
         | .envPollutionNegligence408 => false
         | .foodDrugMalfeasance408_1 => false
       if isArt399 then
         some ⟨.singleHeavierOffence, heavier, heavier, true⟩
       else
         some ⟨.cumulativePunishment, heavier, min (c.malfeasanceTermMonths + c.briberyTermMonths) 240, false⟩⟩

private theorem briberyMalfeasanceDualityModel_anchor :
    briberyMalfeasanceDualityModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 3, "1"⟩ ∧
    briberyMalfeasanceDualityModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 399, "4"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 397, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 408, "1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 17（受贿 × 渎职全罪名二元分割充要定理）：
在渎职罪与受贿罪（第385条）同时构成且刑期位于普通有期徒刑区间 `[6, 180]` 个月时：
1. 处断模式为 `.singleHeavierOffence`（择一重罪）**当且仅当**该渎职罪属于第399条第1—3款；
2. 处断模式为 `.cumulativePunishment`（数罪并罚）**当且仅当**该渎职罪属于第397、398、400、402、408或408之一条；
3. 越出 `[6, 180]` 个月边界（如 `5` 个月或 `181` 个月）或渎职罪不构成时严格返回 `none`。 -/
theorem bribery_malfeasance_duality_iff
    (off : MalfeasanceOffence) (m b : Nat)
    (hm : 6 ≤ m ∧ m ≤ 180) (hb : 6 ≤ b ∧ b ≤ 180) :
    let isArt399Prop : Prop :=
      off = .judicialPerversionCriminal399Para1 ∨
      off = .civilAdminPerversion399Para2 ∨
      off = .executionMalfeasance399Para3
    (∃ out, briberyMalfeasanceDualityModel.expected ⟨off, true, true, m, b⟩ = some out ∧
      (out.disposition = .singleHeavierOffence ↔ isArt399Prop) ∧
      (out.disposition = .cumulativePunishment ↔ ¬ isArt399Prop) ∧
      (out.triggersArt399Para4Exception = true ↔ isArt399Prop)) ∧
    briberyMalfeasanceDualityModel.expected ⟨off, false, true, m, b⟩ = none ∧
    briberyMalfeasanceDualityModel.expected ⟨off, true, true, 5, b⟩ = none ∧
    briberyMalfeasanceDualityModel.expected ⟨off, true, true, 181, b⟩ = none ∧
    briberyMalfeasanceDualityModel.expected ⟨off, true, true, m, 5⟩ = none ∧
    briberyMalfeasanceDualityModel.expected ⟨off, true, true, m, 181⟩ = none ∧
    briberyMalfeasanceDualityModel.expected ⟨off, true, false, m, 0⟩ =
      some ⟨.singleMalfeasanceOnly, m, m, false⟩ := by
  have hm1 : 6 ≤ m := hm.1
  have hm2 : m ≤ 180 := hm.2
  have hb1 : 6 ≤ b := hb.1
  have hb2 : b ≤ 180 := hb.2
  dsimp only
  refine ⟨?_, rfl, ?_, ?_, ?_, ?_, ?_⟩
  · cases off <;>
      simp [briberyMalfeasanceDualityModel, hm1, hm2, hb1, hb2]
  · simp [briberyMalfeasanceDualityModel]
  · simp [briberyMalfeasanceDualityModel]
  · simp [briberyMalfeasanceDualityModel]
  · simp [briberyMalfeasanceDualityModel]
  · simp [briberyMalfeasanceDualityModel, hm1, hm2]

/-- 定理 18（同一 `(受贿, 渎职)` 刑期对在第397/402/408/408之一条 vs 第399条下的执行上限严格非对称定理）：
对**完全相同**的任意一对普通有期徒刑宣告刑 `(m, b)`（`6 ≤ m ≤ 180` 且 `6 ≤ b ≤ 180`），
非第399条渎职罪（如第397、402、408、408之一条）与受贿罪数罪并罚的执行上限 `min (m + b) 240`
**恒严格大于**第399条第1—3款司法渎职罪与受贿罪择一重罪的执行上限 `Nat.max m b`（至少高出 `6` 个月，例如两罪各判5年即60个月时，第399条上限为60个月，而第397条第2款或第408条之一上限达120个月，整整翻倍）。 -/
theorem bribery_malfeasance_ceiling_strict_asymmetry
    (offNon399 off399 : MalfeasanceOffence)
    (hnon : offNon399 ≠ .judicialPerversionCriminal399Para1 ∧
            offNon399 ≠ .civilAdminPerversion399Para2 ∧
            offNon399 ≠ .executionMalfeasance399Para3)
    (h399 : off399 = .judicialPerversionCriminal399Para1 ∨
            off399 = .civilAdminPerversion399Para2 ∨
            off399 = .executionMalfeasance399Para3)
    (m b : Nat) (hm : 6 ≤ m ∧ m ≤ 180) (hb : 6 ≤ b ∧ b ≤ 180) :
    ∃ outCum outSingle,
      briberyMalfeasanceDualityModel.expected ⟨offNon399, true, true, m, b⟩ = some outCum ∧
      briberyMalfeasanceDualityModel.expected ⟨off399, true, true, m, b⟩ = some outSingle ∧
      outCum.disposition = .cumulativePunishment ∧
      outSingle.disposition = .singleHeavierOffence ∧
      outCum.combinedLowerMonths = outSingle.combinedLowerMonths ∧
      outSingle.combinedUpperMonths + 6 ≤ outCum.combinedUpperMonths ∧
      outSingle.combinedUpperMonths < outCum.combinedUpperMonths ∧
      (m = 60 ∧ b = 60 → outSingle.combinedUpperMonths = 60 ∧ outCum.combinedUpperMonths = 120) ∧
      (m = 120 ∧ b = 150 → outSingle.combinedUpperMonths = 150 ∧ outCum.combinedUpperMonths = 240) := by
  have hm1 : 6 ≤ m := hm.1
  have hm2 : m ≤ 180 := hm.2
  have hb1 : 6 ≤ b := hb.1
  have hb2 : b ≤ 180 := hb.2
  rcases hnon with ⟨hn1, hn2, hn3⟩
  have hcum :
      briberyMalfeasanceDualityModel.expected ⟨offNon399, true, true, m, b⟩ =
        some ⟨.cumulativePunishment, Nat.max m b, min (m + b) 240, false⟩ := by
    cases offNon399 <;> try contradiction
    all_goals simp [briberyMalfeasanceDualityModel, hm1, hm2, hb1, hb2]
  have hsin :
      briberyMalfeasanceDualityModel.expected ⟨off399, true, true, m, b⟩ =
        some ⟨.singleHeavierOffence, Nat.max m b, Nat.max m b, true⟩ := by
    rcases h399 with rfl | rfl | rfl <;>
      simp [briberyMalfeasanceDualityModel, hm1, hm2, hb1, hb2]
  refine ⟨⟨.cumulativePunishment, Nat.max m b, min (m + b) 240, false⟩,
          ⟨.singleHeavierOffence, Nat.max m b, Nat.max m b, true⟩,
          hcum, hsin, rfl, rfl, rfl, ?_, ?_, ?_, ?_⟩
  · dsimp only [Nat.max_def]; split <;> omega
  · dsimp only [Nat.max_def]; split <;> omega
  · rintro ⟨rfl, rfl⟩; decide
  · rintro ⟨rfl, rfl⟩; decide

/-- 《解释（一）》第4条第1—3款渎职放纵/共谋帮助他人犯罪的罪数核验输入。 -/
@[legal_model] structure AccompliceMalfeasanceFacts where
  malfeasanceConstituted : Bool
  indulgedOrHelpedEvadePunishment : Bool
  conspiredWithOtherOffender : Bool
  usedOfficialDutyToAssistOtherCrime : Bool
  alsoJointlyExecutedViaNonOfficialAct : Bool
  otherCrimeAccompliceConstituted : Bool
  deriving DecidableEq, Repr

/-- 《解释（一）》第4条第1—3款：单纯渎职放纵（单定渎职罪）、共谋仅利用职务帮助（择一重罪）与共谋兼具职务帮助及非职务共同实行（数罪并罚）三阶分流模型。 -/
@[legal_model] def art4AccompliceConcurrenceModel :
    LegalModel (AccompliceMalfeasanceFacts → Option ConcurrenceDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 4, "1"⟩,
       "国家机关工作人员实施渎职行为，放纵他人犯罪或者帮助他人逃避刑事处罚，构成犯罪的，依照渎职罪的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 4, "2"⟩,
            "国家机关工作人员与他人共谋，利用其职务行为帮助他人实施其他犯罪行为，同时构成渎职犯罪和共谋实施的其他犯罪共犯的，依照处罚较重的规定定罪处罚。"⟩,
          .relatedProvision, "第4条第2款事前/事中共谋仅利用职务行为帮助实施其他犯罪的择一重罪处断。"⟩
       , ⟨⟨⟨.pending "fashi_2012_18"
              "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
            "2013-01-09", 4, "3"⟩,
            "国家机关工作人员与他人共谋，既利用其职务行为帮助他人实施其他犯罪，又以非职务行为与他人共同实施该其他犯罪行为，同时构成渎职犯罪和其他犯罪的共犯的，依照数罪并罚的规定定罪处罚。"⟩,
          .relatedProvision, "第4条第3款共谋且兼具职务帮助与非职务共同实施行为的数罪并罚。"⟩ ]
     conclusion := "未构成渎职犯罪时本条不适用（none）；与他人共谋并同时构成其他犯罪共犯且利用职务帮助时，若兼具非职务共同实行行为则数罪并罚，若仅利用职务行为帮助则择一重罪；无上述共谋共犯竞合而实施渎职放纵或帮助逃避刑罚构成犯罪的，单依渎职罪定罪处罚。"
     scopeNote := "若未利用职务行为而仅以普通公民非职务行为参与其他犯罪，不属本条渎职竞合范畴。"
     externalFacts := ["渎职犯罪构成、是否存在通谋、职务帮助行为、非职务共同实行行为及其他犯罪共犯构成。"] },
   fun f =>
     if !f.malfeasanceConstituted then
       none
     else if f.conspiredWithOtherOffender &&
             f.usedOfficialDutyToAssistOtherCrime &&
             f.otherCrimeAccompliceConstituted then
       if f.alsoJointlyExecutedViaNonOfficialAct then
         some .cumulativePunishment
       else
         some .singleHeavierOffence
     else if !f.conspiredWithOtherOffender && f.indulgedOrHelpedEvadePunishment then
       some .singleMalfeasanceOnly
     else
       none⟩

private theorem art4AccompliceConcurrenceModel_anchor :
    art4AccompliceConcurrenceModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 4, "1"⟩ ∧
    art4AccompliceConcurrenceModel.supporting.map (·.provision) =
      [ ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 4, "2"⟩
      , ⟨.pending "fashi_2012_18"
           "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
         "2013-01-09", 4, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 19（《解释（一）》第4条渎职与帮助/共谋犯罪三阶分流充要定理）：
精确刻画单以渎职罪定罪处罚（无共谋而放纵/帮助逃避刑罚）、择一重罪处断（有共谋且仅以职务行为帮助）与数罪并罚（有共谋且兼具职务帮助与非职务共同实行）三者的互斥充要条件。 -/
theorem art4_accomplice_conspiracy_trichotomy (f : AccompliceMalfeasanceFacts) :
    (art4AccompliceConcurrenceModel.expected f = some .singleMalfeasanceOnly ↔
      f.malfeasanceConstituted = true ∧
      f.conspiredWithOtherOffender = false ∧
      f.indulgedOrHelpedEvadePunishment = true) ∧
    (art4AccompliceConcurrenceModel.expected f = some .singleHeavierOffence ↔
      f.malfeasanceConstituted = true ∧
      f.conspiredWithOtherOffender = true ∧
      f.usedOfficialDutyToAssistOtherCrime = true ∧
      f.otherCrimeAccompliceConstituted = true ∧
      f.alsoJointlyExecutedViaNonOfficialAct = false) ∧
    (art4AccompliceConcurrenceModel.expected f = some .cumulativePunishment ↔
      f.malfeasanceConstituted = true ∧
      f.conspiredWithOtherOffender = true ∧
      f.usedOfficialDutyToAssistOtherCrime = true ∧
      f.otherCrimeAccompliceConstituted = true ∧
      f.alsoJointlyExecutedViaNonOfficialAct = true) := by
  cases f with
  | mk m ind con duty nonDuty acc =>
      cases m <;> cases ind <;> cases con <;> cases duty <;> cases nonDuty <;> cases acc <;>
        decide

/-! ## 5. 专门渎职罪名横向结构对比（第398、400、402、408、408之一条）与食品药品从严治理规则 -/

/-- 《刑法》第408条之一第1款第（一）至（五）项食品、药品监管渎职行为类型枚举。 -/
@[legal_model, legal_non_action] inductive FoodDrugActKind where
  | concealOrFalsifyIncident
  | failToInvestigateViolation
  | unlawfulApprovalPermit
  | failToTransferCriminalCase
  | otherAbuseOrDereliction
  deriving DecidableEq, Repr

@[legal_model] def foodDrugActKinds : LegalModel (List FoodDrugActKind) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩,
       "负有食品药品安全监督管理职责的国家机关工作人员，滥用职权或者玩忽职守，有下列情形之一，造成严重后果或者有其他严重情节的，处五年以下有期徒刑或者拘役；造成特别严重后果或者有其他特别严重情节的，处五年以上十年以下有期徒刑："⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.1"⟩,
            "（一）瞒报、谎报食品安全事故、药品安全事件的；"⟩,
          .relatedProvision, "第1款第1项瞒报、谎报事故或事件。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.2"⟩,
            "（二）对发现的严重食品药品安全违法行为未按规定查处的；"⟩,
          .relatedProvision, "第1款第2项对严重违法行为未按规定查处。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.3"⟩,
            "（三）在药品和特殊食品审批审评过程中，对不符合条件的申请准予许可的；"⟩,
          .relatedProvision, "第1款第3项违法准予药品或特殊食品许可。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.4"⟩,
            "（四）依法应当移交司法机关追究刑事责任不移交的；"⟩,
          .relatedProvision, "第1款第4项依法应移交司法机关追究刑事责任不移交。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.5"⟩,
            "（五）有其他滥用职权或者玩忽职守行为的。"⟩,
          .relatedProvision, "第1款第5项其他滥用职权或玩忽职守行为。"⟩ ]
     conclusion := "逐项识别第408条之一第1款五类食品药品安全监管渎职行为。"
     scopeNote := "第（四）项与第402条存在食品药品监管领域的法条竞合，但本条不要求徇私舞弊。" },
   [ .concealOrFalsifyIncident
   , .failToInvestigateViolation
   , .unlawfulApprovalPermit
   , .failToTransferCriminalCase
   , .otherAbuseOrDereliction ]⟩

@[legal_model] def foodDrugActKindsMapping :
    LegalModel.EnumerationMapping foodDrugActKinds where
  entries :=
    [ ("瞒报、谎报食品安全事故", [.concealOrFalsifyIncident])
    , ("未按规定查处", [.failToInvestigateViolation])
    , ("对不符合条件的申请准予许可", [.unlawfulApprovalPermit])
    , ("追究刑事责任不移交", [.failToTransferCriminalCase])
    , ("其他滥用职权或者玩忽职守", [.otherAbuseOrDereliction]) ]

private theorem foodDrugActKinds_anchor :
    foodDrugActKinds.provision =
      ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩ ∧
    foodDrugActKinds.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.4"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.5"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第9条流入社会触发渎职从严惩处的四类危害食品药品对象枚举。 -/
@[legal_model, legal_non_action] inductive FoodDrugHarmObject where
  | substandardFood
  | toxicHarmfulFood
  | counterfeitDrug
  | inferiorDrug
  deriving DecidableEq, Repr

@[legal_model] def foodDrugHarmObjects : LegalModel (List FoodDrugHarmObject) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 9, "1"⟩,
       "负有监督管理职责的国家机关工作人员滥用职权或者玩忽职守，致使不符合安全标准的食品、有毒有害食品、假药、劣药等流入社会，对人民群众生命、健康造成严重危害后果的，依照渎职罪的规定从严惩处。"⟩
     methods := [.literal]
     conclusion := "识别不符合安全标准的食品、有毒有害食品、假药与劣药四类列明风险客体。"
     scopeNote := "列举后带“等”字；其他同类严重危及生命健康的监管客体须由外部规范依据另行确认。" },
   [ .substandardFood
   , .toxicHarmfulFood
   , .counterfeitDrug
   , .inferiorDrug ]⟩

@[legal_model] def foodDrugHarmObjectsMapping :
    LegalModel.EnumerationMapping foodDrugHarmObjects where
  entries :=
    [ ("不符合安全标准的食品", [.substandardFood])
    , ("有毒有害食品", [.toxicHarmfulFood])
    , ("假药", [.counterfeitDrug])
    , ("劣药", [.inferiorDrug]) ]

private theorem foodDrugHarmObjects_anchor :
    foodDrugHarmObjects.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 9, "1"⟩ ∧
    foodDrugHarmObjects.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 《刑法》第398条第1款、第2款故意/过失泄露国家秘密罪核验输入。 -/
@[legal_model] structure Art398SecretsFacts where
  isStateOrganStaff : Bool
  violatesStateSecretsLaw : Bool
  fault : ConductFaultMode
  isSeriousCircumstance : Bool
  isEspeciallySeriousCircumstance : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第398条量刑输出：法定自由刑幅度及是否适用第2款非国家机关工作人员“依照前款的规定酌情处罚”。 -/
@[legal_model] structure Art398SecretsOutcome where
  band : CustodialBand
  discretionaryNonOrganRule : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第398条第1款（国家机关工作人员故意或过失泄露国家秘密：`0–36` / `36–84` 个月）与第2款（非国家机关工作人员依照前款规定酌情处罚）模型。 -/
@[legal_model] def art398StateSecretsModel :
    LegalModel (Art398SecretsFacts → Option Art398SecretsOutcome) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 398, "1"⟩,
       "国家机关工作人员违反保守国家秘密法的规定，故意或者过失泄露国家秘密，情节严重的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩,
            "非国家机关工作人员犯前款罪的，依照前款的规定酌情处罚。"⟩,
          .relatedProvision, "第398条第2款将主体扩展至非国家机关工作人员并规定酌情处罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条以上、以下包括本数。"⟩ ]
     conclusion := "违反保守国家秘密法且出于故意或过失泄露国家秘密，达情节严重即处 [0, 36] 个月（含拘役），达情节特别严重处 [36, 84] 个月；非国家机关工作人员同样构成犯罪并标记第2款酌情处罚。"
     scopeNote := "不包括为境外的机构、组织、人员窃取、刺探、收买、非法提供国家秘密（属刑法第111条危害国家安全罪）。"
     externalFacts := ["主体是否属国家机关工作人员、密级及违反保密法事实、故意或过失罪过、严重或特别严重情节。"] },
   fun f =>
     let validFault :=
       match f.fault with
       | .intentional => true
       | .negligent => true
       | .abuseOfPower => false
       | .derelictionOfDuty => false
       | .venalMalpractice => false
       | .judicialPerversion => false
       | .grossIrresponsibility => false
     if !f.violatesStateSecretsLaw || !validFault then
       none
     else if f.isEspeciallySeriousCircumstance then
       some ⟨⟨36, 84, false⟩, !f.isStateOrganStaff⟩
     else if f.isSeriousCircumstance then
       some ⟨⟨0, 36, true⟩, !f.isStateOrganStaff⟩
     else
       none⟩

private theorem art398StateSecretsModel_anchor :
    art398StateSecretsModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 398, "1"⟩ ∧
    art398StateSecretsModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 398, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 20（第398条故意与过失法定刑同构及非国家机关单独主体扩展定理）：
1. 在第398条下，故意泄露与过失泄露共享完全一致的法定刑区间（情节严重 `[0, 36]` 个月、情节特别严重 `[36, 84]` 个月）；
2. 非国家机关工作人员无需受托行使国家行政管理职权或与国家机关人员共犯，即可单独依第398条第2款入罪并适用酌情处罚标记（`discretionaryNonOrganRule = true`），与第397条一般渎职罪排除非国家机关单独主体的规则形成鲜明对照。 -/
theorem art398_fault_symmetry_and_non_organ_extension
    (isOrgan isSerious isEsp : Bool) :
    (art398StateSecretsModel.expected
       ⟨isOrgan, true, .intentional, isSerious, isEsp⟩ =
     art398StateSecretsModel.expected
       ⟨isOrgan, true, .negligent, isSerious, isEsp⟩) ∧
    art398StateSecretsModel.expected ⟨true, true, .intentional, true, false⟩ =
      some ⟨⟨0, 36, true⟩, false⟩ ∧
    art398StateSecretsModel.expected ⟨false, true, .negligent, true, false⟩ =
      some ⟨⟨0, 36, true⟩, true⟩ ∧
    art398StateSecretsModel.expected ⟨false, true, .intentional, true, true⟩ =
      some ⟨⟨36, 84, false⟩, true⟩ ∧
    art398StateSecretsModel.expected ⟨true, false, .intentional, true, true⟩ = none ∧
    art398StateSecretsModel.expected ⟨true, true, .intentional, false, false⟩ = none ∧
    art398StateSecretsModel.expected ⟨true, true, .venalMalpractice, true, false⟩ = none := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl⟩
  cases isOrgan <;> cases isSerious <;> cases isEsp <;> rfl

/-- 《刑法》第400条第1款（私放在押人员罪）与第2款（失职致使在押人员脱逃罪）核验输入。 -/
@[legal_model] structure Art400CustodyFacts where
  isJudicialStaff : Bool
  isIntentionalPrivateRelease : Bool
  isGrossIrresponsibilityEscape : Bool
  hasSeriousCircumstanceOrConsequence : Bool
  hasEspeciallySeriousCircumstanceOrConsequence : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第400条第1款（三档：`0–60` / `60–120` / `120–180` 个月）与第2款（二档：`0–36` / `36–120` 个月）对比量刑模型。 -/
@[legal_model] def art400CustodyEscapeModel :
    LegalModel (Art400CustodyFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 400, "1"⟩,
       "司法工作人员私放在押的犯罪嫌疑人、被告人或者罪犯的，处五年以下有期徒刑或者拘役；情节严重的，处五年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 400, "2"⟩,
            "司法工作人员由于严重不负责任，致使在押的犯罪嫌疑人、被告人或者罪犯脱逃，造成严重后果的，处三年以下有期徒刑或者拘役；造成特别严重后果的，处三年以上十年以下有期徒刑。"⟩,
          .relatedProvision, "第400条第2款失职致使在押人员脱逃罪两档刑期（含跨度7年的三年以上十年以下档）。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条以上、以下包括本数。"⟩ ]
     conclusion := "第1款故意私放在押人员为行为犯，基本档即处 [0, 60] 个月，严重档 [60, 120] 个月，特别严重档达 [120, 180] 个月（十年以上有期徒刑）；第2款严重不负责任致脱逃为结果犯，未造成严重后果不入罪，严重后果处 [0, 36] 个月，特别严重后果处 [36, 120] 个月；故意私放与过失失职同时为真属矛盾输入返回 none。"
     scopeNote := "在押对象限于犯罪嫌疑人、被告人或者罪犯。"
     externalFacts := ["司法工作人员身份、被羁押人法律身份、故意私放抑或严重不负责任致脱逃、情节或后果严重等级。"] },
   fun f =>
     if !f.isJudicialStaff ||
        (f.isIntentionalPrivateRelease && f.isGrossIrresponsibilityEscape) then
       none
     else if f.isIntentionalPrivateRelease then
       if f.hasEspeciallySeriousCircumstanceOrConsequence then
         some ⟨120, 180, false⟩
       else if f.hasSeriousCircumstanceOrConsequence then
         some ⟨60, 120, false⟩
       else
         some ⟨0, 60, true⟩
     else if f.isGrossIrresponsibilityEscape then
       if f.hasEspeciallySeriousCircumstanceOrConsequence then
         some ⟨36, 120, false⟩
       else if f.hasSeriousCircumstanceOrConsequence then
         some ⟨0, 36, true⟩
       else
         none
     else
       none⟩

private theorem art400CustodyEscapeModel_anchor :
    art400CustodyEscapeModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 400, "1"⟩ ∧
    art400CustodyEscapeModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 400, "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 21（第400条故意私放在押人员与过失致在押人员脱逃的三维非对称定理）：
1. **入罪门槛差**：未达“严重情节/严重后果”时，故意私放（第1款）直接处 `[0, 60]` 个月，而过失致脱逃（第2款）不构成犯罪（`none`）；
2. **中档下限差**：在“严重情节/严重后果”档，故意私放处 `[60, 120]` 个月，过失致脱逃仅处 `[0, 36]` 个月；
3. **顶档跨度差**：在“特别严重”档，过失致脱逃跨越 `[36, 120]` 个月（罕见的7年跨度档），而故意私放起刑点即达 `120` 个月并延伸至 `180` 个月（`[120, 180]` 个月）。 -/
theorem art400_intentional_vs_negligent_escape_asymmetry :
    art400CustodyEscapeModel.expected ⟨true, true, false, false, false⟩ =
      some ⟨0, 60, true⟩ ∧
    art400CustodyEscapeModel.expected ⟨true, false, true, false, false⟩ = none ∧
    art400CustodyEscapeModel.expected ⟨true, true, false, true, false⟩ =
      some ⟨60, 120, false⟩ ∧
    art400CustodyEscapeModel.expected ⟨true, false, true, true, false⟩ =
      some ⟨0, 36, true⟩ ∧
    art400CustodyEscapeModel.expected ⟨true, true, false, true, true⟩ =
      some ⟨120, 180, false⟩ ∧
    art400CustodyEscapeModel.expected ⟨true, false, true, true, true⟩ =
      some ⟨36, 120, false⟩ ∧
    art400CustodyEscapeModel.expected ⟨true, true, true, true, false⟩ = none ∧
    art400CustodyEscapeModel.expected ⟨false, true, false, true, false⟩ = none ∧
    art400CustodyEscapeModel.expected ⟨true, false, false, true, true⟩ = none := by
  decide

/-- 《刑法》第402条徇私舞弊不移交刑事案件罪量刑输入。 -/
@[legal_model] structure Art402TransferFacts where
  isAdminEnforcementStaff : Bool
  venalMalpractice : Bool
  failedToTransferCriminalCase : Bool
  isSeriousCircumstance : Bool
  causedSeriousConsequence : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第402条：行政执法人员徇私舞弊对依法应移交司法机关追究刑事责任的不移交（情节严重 `0–36` 个月，造成严重后果 `36–84` 个月）。 -/
@[legal_model] def art402NonTransferModel :
    LegalModel (Art402TransferFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩,
       "行政执法人员徇私舞弊，对依法应当移交司法机关追究刑事责任的不移交，情节严重的，处三年以下有期徒刑或者拘役；造成严重后果的，处三年以上七年以下有期徒刑。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条以上、以下包括本数。"⟩ ]
     conclusion := "须同时具备行政执法人员身份、徇私舞弊主观要件与依法应移交刑事案件而不移交行为；达情节严重处 [0, 36] 个月（含拘役），造成严重后果升至 [36, 84] 个月。"
     scopeNote := "欠缺徇私舞弊时不构成本罪，是否回落至第397条由《解释（一）》第2条第2款裁断；食品药品监管领域竞合见第408条之一。"
     externalFacts := ["行政执法职责、徇私舞弊事实、涉案行为已达刑事追诉标准而不移交、情节严重或造成严重后果认定。"] },
   fun f =>
     if !f.isAdminEnforcementStaff || !f.venalMalpractice || !f.failedToTransferCriminalCase then
       none
     else if f.causedSeriousConsequence then
       some ⟨36, 84, false⟩
     else if f.isSeriousCircumstance then
       some ⟨0, 36, true⟩
     else
       none⟩

private theorem art402NonTransferModel_anchor :
    art402NonTransferModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 402, "1"⟩ ∧
    art402NonTransferModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《刑法》第408条环境监管失职罪核验输入。 -/
@[legal_model] structure Art408EnvFacts where
  hasEnvSupervisionDuty : Bool
  grossIrresponsibility : Bool
  causedMajorEnvPollutionAccident : Bool
  majorPropertyLossOrSeriousCasualty : Bool
  hasEspeciallySeriousConsequence : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第408条环境监管失职罪模型（单档法定刑 `[0, 36]` 个月，无升格刑档）。 -/
@[legal_model] def art408EnvironmentalModel :
    LegalModel (Art408EnvFacts → Option CustodialBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 408, "1"⟩,
       "负有环境保护监督管理职责的国家机关工作人员严重不负责任，导致发生重大环境污染事故，致使公私财产遭受重大损失或者造成人身伤亡的严重后果的，处三年以下有期徒刑或者拘役。"⟩
     methods := [.literal]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条三年以下包含三年（36个月）本数。"⟩ ]
     conclusion := "负有环保监管职责的国家机关工作人员严重不负责任致发生重大环境污染事故并造成公私财产重大损失或人身伤亡严重后果的，统一适用单一刑档 [0, 36] 个月（含拘役），即使后果特别严重亦无法定升档区间。"
     scopeNote := "仅针对本条严重不负责任的过失监管失职；若涉及受贿则依《解释（一）》第3条数罪并罚。"
     externalFacts := ["环保监管职责、严重不负责任行为、重大环境污染事故及公私财产重大损失或人身伤亡后果。"] },
   fun f =>
     if f.hasEnvSupervisionDuty &&
        f.grossIrresponsibility &&
        f.causedMajorEnvPollutionAccident &&
        f.majorPropertyLossOrSeriousCasualty then
       some ⟨0, 36, true⟩
     else
       none⟩

private theorem art408EnvironmentalModel_anchor :
    art408EnvironmentalModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", 408, "1"⟩ ∧
    art408EnvironmentalModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《刑法》第408条之一（《刑法修正案（八）》增设）食品、药品监管渎职罪核验输入。 -/
@[legal_model] structure Art408_1FoodDrugFacts where
  hasFoodDrugSupervisionDuty : Bool
  isAbuseOrDereliction : Bool
  enumeratedAct : Option FoodDrugActKind
  seriousConsequenceOrCircumstance : Bool
  especiallySeriousConsequenceOrCircumstance : Bool
  venalMalpractice : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第408条之一量刑输出：升格后的 `5/10` 年自由刑区间及第2款“徇私舞弊犯前款罪的，从重处罚”法定从重标记。 -/
@[legal_model] structure Art408_1FoodDrugOutcome where
  band : CustodialBand
  mandatoryHeavierWithinBandForVenality : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第408条之一第1款（`0–60` / `60–120` 个月升格刑阶与五类监管渎职情形）及第2款（徇私舞弊从重处罚）模型。 -/
@[legal_model] def art408_1FoodDrugModel :
    LegalModel (Art408_1FoodDrugFacts → Option Art408_1FoodDrugOutcome) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩,
       "负有食品药品安全监督管理职责的国家机关工作人员，滥用职权或者玩忽职守，有下列情形之一，造成严重后果或者有其他严重情节的，处五年以下有期徒刑或者拘役；造成特别严重后果或者有其他特别严重情节的，处五年以上十年以下有期徒刑："⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.1"⟩,
            "（一）瞒报、谎报食品安全事故、药品安全事件的；"⟩,
          .relatedProvision, "第1款第1项。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.2"⟩,
            "（二）对发现的严重食品药品安全违法行为未按规定查处的；"⟩,
          .relatedProvision, "第1款第2项。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.3"⟩,
            "（三）在药品和特殊食品审批审评过程中，对不符合条件的申请准予许可的；"⟩,
          .relatedProvision, "第1款第3项。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.4"⟩,
            "（四）依法应当移交司法机关追究刑事责任不移交的；"⟩,
          .relatedProvision, "第1款第4项。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.5"⟩,
            "（五）有其他滥用职权或者玩忽职守行为的。"⟩,
          .relatedProvision, "第1款第5项。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "2"⟩,
            "徇私舞弊犯前款罪的，从重处罚。"⟩,
          .relatedProvision, "第2款徇私舞弊在五年以下/五至十年法定刑幅度内从重处罚。"⟩
       , ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
            "本法所称以上、以下、以内，包括本数。"⟩,
          .relatedProvision, "第99条以上、以下包括本数。"⟩ ]
     conclusion := "负有食品药品安全监管职责的国家机关工作人员实施五项列明滥用职权或玩忽职守行为之一，无须具备徇私舞弊，造成严重后果或有其他严重情节即处 [0, 60] 个月，造成特别严重后果或有其他特别严重情节处 [60, 120] 个月；具有徇私舞弊情节的，不另设更高刑档而是在该档内法定从重处罚。"
     scopeNote := "同时收受贿赂构成受贿罪的，依《解释（一）》第3条数罪并罚。"
     externalFacts := ["食品药品安全监管职责、五项法定渎职情形归属、严重或特别严重后果/情节、是否徇私舞弊。"] },
   fun f =>
     match f.enumeratedAct with
     | none => none
     | some act =>
         if !f.hasFoodDrugSupervisionDuty ||
            !f.isAbuseOrDereliction ||
            !(foodDrugActKinds.expected.contains act) then
           none
         else if f.especiallySeriousConsequenceOrCircumstance then
           some ⟨⟨60, 120, false⟩, f.venalMalpractice⟩
         else if f.seriousConsequenceOrCircumstance then
           some ⟨⟨0, 60, true⟩, f.venalMalpractice⟩
         else
           none⟩

private theorem art408_1FoodDrugModel_anchor :
    art408_1FoodDrugModel.provision =
      ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩ ∧
    art408_1FoodDrugModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.1"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.3"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.4"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1.5"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "2"⟩
      , ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 22（第408条环境监管失职 vs 第408条之一食品药品监管渎职的量刑跃升定理）：
1. 第408条环境监管失职即使在特别严重后果下亦封顶于 `36` 个月（单档 `[0, 36]`）；
2. 第408条之一对全部五项食品药品监管渎职情形，即便**无徇私舞弊**，第一档上限已升至 `60` 个月（高出第408条 `24` 个月），第二档更升至 `[60, 120]` 个月（上限高出第408条 `84` 个月，且起刑点 `60` 个月即已超过第408条最高刑 `36` 个月）。 -/
theorem art408_vs_art408_1_regulatory_malfeasance_elevation
    (act : FoodDrugActKind) (espEnv : Bool) :
    art408EnvironmentalModel.expected ⟨true, true, true, true, espEnv⟩ =
      some ⟨0, 36, true⟩ ∧
    art408EnvironmentalModel.expected ⟨false, true, true, true, true⟩ = none ∧
    art408EnvironmentalModel.expected ⟨true, false, true, true, true⟩ = none ∧
    art408EnvironmentalModel.expected ⟨true, true, false, true, true⟩ = none ∧
    art408EnvironmentalModel.expected ⟨true, true, true, false, true⟩ = none ∧
    art408_1FoodDrugModel.expected ⟨true, true, some act, true, false, false⟩ =
      some ⟨⟨0, 60, true⟩, false⟩ ∧
    art408_1FoodDrugModel.expected ⟨true, true, some act, true, true, false⟩ =
      some ⟨⟨60, 120, false⟩, false⟩ ∧
    art408_1FoodDrugModel.expected ⟨true, true, none, true, true, true⟩ = none ∧
    art408_1FoodDrugModel.expected ⟨false, true, some act, true, false, false⟩ = none ∧
    art408_1FoodDrugModel.expected ⟨true, false, some act, true, false, false⟩ = none ∧
    art408_1FoodDrugModel.expected ⟨true, true, some act, false, false, true⟩ = none ∧
    (36 < 60 ∧ 120 - 36 = 84) := by
  cases act <;> cases espEnv <;> decide

/-- 定理 23（“依法应当移交司法机关追究刑事责任不移交”在普通行政执法第402条与食品药品监管第408条之一第1款第4项之间的竞合与门槛非对称定理）：
对于同属“应移交刑事案件而不移交”的行为：
1. 普通行政执法人员按第402条必须具备“徇私舞弊”（否则第402条返回 `none`，仅在达第397条重大损失时回落），且即使具备徇私舞弊，刑档仅为 `[0, 36]` / `[36, 84]` 个月；
2. 食品药品安全监管人员按第408条之一第1款第（四）项**无须徇私舞弊**即可直接定罪，且刑档直接适用更高的 `[0, 60]` / `[60, 120]` 个月（若有徇私舞弊则再叠加上档内法定从重处罚）。 -/
theorem art408_1_vs_art402_nontransfer_overlap_routing :
    art402NonTransferModel.expected ⟨true, false, true, true, false⟩ = none ∧
    art402NonTransferModel.expected ⟨true, true, true, true, false⟩ =
      some ⟨0, 36, true⟩ ∧
    art402NonTransferModel.expected ⟨true, true, true, true, true⟩ =
      some ⟨36, 84, false⟩ ∧
    art402NonTransferModel.expected ⟨false, true, true, true, true⟩ = none ∧
    art402NonTransferModel.expected ⟨true, true, false, true, true⟩ = none ∧
    art402NonTransferModel.expected ⟨true, true, true, false, false⟩ = none ∧
    art408_1FoodDrugModel.expected
      ⟨true, true, some .failToTransferCriminalCase, true, false, false⟩ =
        some ⟨⟨0, 60, true⟩, false⟩ ∧
    art408_1FoodDrugModel.expected
      ⟨true, true, some .failToTransferCriminalCase, true, true, true⟩ =
        some ⟨⟨60, 120, false⟩, true⟩ := by
  decide

/-- 定理 24（“徇私舞弊”在刑法第九章中的三元规范功能定理）：
同一主观要素“徇私舞弊”在第397条、第402条与第408条之一中分别承担三种截然不同的教义学结构功能：
1. **第397条（升档器 Bracket-Shifter）**：无徇私舞弊仍成立基本罪（`[0, 36]` / `[36, 84]`），有徇私舞弊则整体跨入更高法定刑幅度（`[0, 60]` / `[60, 120]`）；
2. **第402条（入罪门槛 Constitutive Gatekeeper）**：无徇私舞弊则第402条完全不成立（`none`），有徇私舞弊方进入 `[0, 36]` / `[36, 84]`；
3. **第408条之一（档内从重器 Within-Band Aggravator）**：无徇私舞弊已直接适用高阶 `[0, 60]` / `[60, 120]` 幅度，有徇私舞弊不改变法定刑上下限，但激活 `mandatoryHeavierWithinBandForVenality = true`（档内法定从重处罚）。 -/
theorem art397_vs_art402_vs_art408_1_venality_role_trichotomy :
    (art397SentencingModel.expected
       ⟨.established, true, .negated, some .especiallySerious, false⟩ =
         some ⟨36, 84, false⟩ ∧
     art397SentencingModel.expected
       ⟨.established, true, .established, some .especiallySerious, false⟩ =
         some ⟨60, 120, false⟩) ∧
    (art402NonTransferModel.expected ⟨true, false, true, false, true⟩ = none ∧
     art402NonTransferModel.expected ⟨true, true, true, false, true⟩ =
       some ⟨36, 84, false⟩) ∧
    (∃ outPlain outVenal,
       art408_1FoodDrugModel.expected
         ⟨true, true, some .unlawfulApprovalPermit, false, true, false⟩ = some outPlain ∧
       art408_1FoodDrugModel.expected
         ⟨true, true, some .unlawfulApprovalPermit, false, true, true⟩ = some outVenal ∧
       outPlain.band = ⟨60, 120, false⟩ ∧
       outVenal.band = outPlain.band ∧
       outPlain.mandatoryHeavierWithinBandForVenality = false ∧
       outVenal.mandatoryHeavierWithinBandForVenality = true) := by
  refine ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, ⟨⟨60, 120, false⟩, false⟩, ⟨⟨60, 120, false⟩, true⟩,
    rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 《解释（一）》第9条食品药品流入社会致人民群众生命健康严重危害后果从严惩处核验输入。 -/
@[legal_model] structure Art9StrictPunishmentFacts where
  hasSupervisoryDuty : FactStatus
  committedAbuseOrDereliction : FactStatus
  harmObject : Option FoodDrugHarmObject
  otherEquivalentHarmObjectConfirmed : FactStatus
  flowedIntoSociety : FactStatus
  seriousHarmToPublicLifeOrHealth : FactStatus
  deriving DecidableEq, Repr

/-- 《解释（一）》第9条：致使不符合安全标准的食品、有毒有害食品、假药、劣药等流入社会并对人民群众生命健康造成严重危害后果的，依照渎职罪规定从严惩处。 -/
@[legal_model] def fashi2012_18Art9StrictModel :
    LegalModel (Art9StrictPunishmentFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 9, "1"⟩,
       "负有监督管理职责的国家机关工作人员滥用职权或者玩忽职守，致使不符合安全标准的食品、有毒有害食品、假药、劣药等流入社会，对人民群众生命、健康造成严重危害后果的，依照渎职罪的规定从严惩处。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [ ⟨⟨⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩,
            "负有食品药品安全监督管理职责的国家机关工作人员，滥用职权或者玩忽职守，有下列情形之一，造成严重后果或者有其他严重情节的，处五年以下有期徒刑或者拘役；造成特别严重后果或者有其他特别严重情节的，处五年以上十年以下有期徒刑："⟩,
          .relatedProvision, "刑法第408条之一食品、药品监管渎职罪配套从严基准。"⟩ ]
     conclusion := "监管职责、滥用职权或玩忽职守行为、四类明列危害食品药品（或经外部确认的同类客体）流入社会以及对人民群众生命健康造成严重危害后果全部确证时，触发依法从严惩处。"
     scopeNote := "未见明列四类客体时，不凭“等”字自动推定，须由 `otherEquivalentHarmObjectConfirmed` 提供独立认定。"
     externalFacts := ["监管职责、渎职行为、涉案食品药品检验定性、流入社会事实及生命健康严重危害后果。"] },
   fun f =>
     let objectCovered :=
       match f.harmObject with
       | some obj => FactStatus.ofBool (foodDrugHarmObjects.expected.contains obj)
       | none => f.otherEquivalentHarmObjectConfirmed
     f.hasSupervisoryDuty.and
       (f.committedAbuseOrDereliction.and
         (objectCovered.and (f.flowedIntoSociety.and f.seriousHarmToPublicLifeOrHealth)))⟩

private theorem fashi2012_18Art9StrictModel_anchor :
    fashi2012_18Art9StrictModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 9, "1"⟩ ∧
    fashi2012_18Art9StrictModel.supporting.map (·.provision) =
      [ ⟨.registered "cn_08_001", "2024-03-01", (.inserted 408 1), "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《解释（一）》第10条新旧司法解释不一致时“以本解释为准”的核验输入（以 `YYYYMMDD` 整数表示发布或施行日，`20130109` 为《解释（一）》施行基准）。 -/
@[legal_model] structure PriorJudicialInterpConflictFacts where
  isSpcOrSppJudicialInterpretation : FactStatus
  otherIssuedOrEffectiveYmd : Nat
  inconsistentWithFashi2012_18 : FactStatus
  deriving DecidableEq, Repr

/-- 《解释（一）》第10条：最高人民法院、最高人民检察院此前发布的司法解释与本解释不一致的，以本解释为准。 -/
@[legal_model] def fashi2012_18Art10SupersessionModel :
    LegalModel (PriorJudicialInterpConflictFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 10, "1"⟩,
       "最高人民法院、最高人民检察院此前发布的司法解释与本解释不一致的，以本解释为准。"⟩
     methods := [.literal]
     conclusion := "最高法、最高检在此前（早于 20130109）发布的司法解释且与《解释（一）》存在不一致时，确证由《解释（一）》优先适用；非此前发布或不存在不一致的不触发本条替代。"
     scopeNote := "仅处理最高法、最高检此前发布的司法解释冲突，不评价全国人大常委会法律解释或嗣后新颁司法解释。"
     assumptions := ["《解释（一）》自 2013 年 1 月 9 日（20130109）起施行，“此前发布”按日期严格早于 20130109 核定。"]
     externalFacts := ["规范发文主体、发布/施行日期及具体条文内容与《解释（一）》是否不一致。"] },
   fun f =>
     let isPrior := FactStatus.ofBool (decide (f.otherIssuedOrEffectiveYmd < 20130109))
     f.isSpcOrSppJudicialInterpretation.and (isPrior.and f.inconsistentWithFashi2012_18)⟩

private theorem fashi2012_18Art10SupersessionModel_anchor :
    fashi2012_18Art10SupersessionModel.provision =
      ⟨.pending "fashi_2012_18"
         "最高人民法院、最高人民检察院关于办理渎职刑事案件适用法律若干问题的解释（一）",
       "2013-01-09", 10, "1"⟩ ∧
    fashi2012_18Art10SupersessionModel.supporting.map (·.provision) = [] := ⟨rfl, rfl⟩

/-- 定理 25（《解释（一）》第9条食品药品危害从严惩处与第10条既往司法解释冲突替代充要定理）：
1. 四类明列危害食品药品客体之一确证时，第9条从严惩处当且仅当监管职责、渎职行为、流入社会与严重危害人民群众生命健康四项全部确证（未列明客体须另经 `otherEquivalentHarmObjectConfirmed` 确证）；
2. 第10条“以本解释为准”替代规则成立当且仅当对象属两高司法解释、日期严格早于 `20130109`（如 `20130108` 成立而 `20130109` 不属“此前”）且内容与本解释不一致。 -/
theorem fashi2012_18_art9_and_art10_governance_iff
    (obj : FoodDrugHarmObject)
    (duty act otherObj flow harm : FactStatus)
    (cf : PriorJudicialInterpConflictFacts) :
    (fashi2012_18Art9StrictModel.expected ⟨duty, act, some obj, otherObj, flow, harm⟩ = .established ↔
      duty = .established ∧
      act = .established ∧
      flow = .established ∧
      harm = .established) ∧
    (fashi2012_18Art9StrictModel.expected ⟨duty, act, none, otherObj, flow, harm⟩ = .established ↔
      duty = .established ∧
      act = .established ∧
      otherObj = .established ∧
      flow = .established ∧
      harm = .established) ∧
    (fashi2012_18Art10SupersessionModel.expected cf = .established ↔
      cf.isSpcOrSppJudicialInterpretation = .established ∧
      cf.otherIssuedOrEffectiveYmd < 20130109 ∧
      cf.inconsistentWithFashi2012_18 = .established) ∧
    fashi2012_18Art10SupersessionModel.expected ⟨.established, 20130108, .established⟩ =
      .established ∧
    fashi2012_18Art10SupersessionModel.expected ⟨.established, 20130109, .established⟩ =
      .negated := by
  refine ⟨?_, ?_, ?_, by decide, by decide⟩
  · dsimp only [fashi2012_18Art9StrictModel]
    cases obj <;> cases duty <;> cases act <;> cases flow <;> cases harm <;> decide
  · dsimp only [fashi2012_18Art9StrictModel]
    cases duty <;> cases act <;> cases otherObj <;> cases flow <;> cases harm <;> decide
  · cases cf with
    | mk spc ymd inc =>
        by_cases hlt : ymd < 20130109 <;>
          cases spc <;> cases inc <;>
          simp [fashi2012_18Art10SupersessionModel, FactStatus.ofBool, FactStatus.and, hlt]

/-- 《法释〔2012〕18号》第3、8条与《刑法》第399条第4款实务判例校准验证：
立案时45万元损失在立案后退赔挽回40万元仍锁定30万元“重大损失”入罪档（仅开启酌定从轻），
且同为36个月渎职与48个月受贿组合在行政监管渎职（第397条）强制数罪并罚 `[48, 84]` 个月、在司法枉法（第399条）法定择一重罪 `48` 个月。 -/
private theorem typicalCase_malfeasance_postFilingRecovery_and_briberyDuality_calibration :
    let lossCase : EconomicLossAccounting :=
      { netPropertyLossAtFilingExclExpensesAndDebtFen := 45_000_000,
        remediationExpensesAtFilingFen := 0,
        continuingLossBeforeProsecutionFen := 0,
        unrecoverableDebtGround := none,
        unrecoverableReceivableFen := 0,
        postFilingRecoveredByOffenderOrRelativesFen := 40_000_000,
        postFilingRecoveredByOrgansOrUnitFen := 0,
        postFilingReducedByObjectiveCausesFen := 0 }
    let adminBribeCase : BriberyMalfeasanceCase :=
      { malfeasanceOffence := .abuseOfPower397,
        malfeasanceConstituted := true,
        briberyArt385Constituted := true,
        malfeasanceTermMonths := 36,
        briberyTermMonths := 48 }
    art8EconomicLossModel.expected lossCase =
      { statutoryEconomicLossFen := 45_000_000,
        postFilingTotalRecoveredFen := 40_000_000,
        lossTierByAmount := some .majorLoss,
        discretionaryLeniencyEligible := .established } ∧
    briberyMalfeasanceDualityModel.expected adminBribeCase =
      some ⟨.cumulativePunishment, 48, 84, false⟩ ∧
    briberyMalfeasanceDualityModel.expected
      { adminBribeCase with malfeasanceOffence := .judicialPerversionCriminal399Para1 } =
      some ⟨.singleHeavierOffence, 48, 48, true⟩ := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.MalfeasanceInOffice
