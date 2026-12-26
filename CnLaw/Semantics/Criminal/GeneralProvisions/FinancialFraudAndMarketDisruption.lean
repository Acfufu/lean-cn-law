import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 金融诈骗、信用卡管理犯罪、合同诈骗与传销活动语义模型

本模块针对现行《中华人民共和国刑法》（`cn_08_001`，2024-03-01 施行文本）第三章第四节、第五节、第八节
以及总则配套条款（第 30、99、177、177 条之一、192、193、194、195、196、197、198、200、224、
224 条之一、231、264、287 条；跨 PR 条款分工说明：第 264 条与 #2753（`PropertyOffences/Theft.lean`）存在条款交叉——`Theft.lean` 负责盗窃罪一般入罪通道与省级数额阶梯，本模块仅核验第 196 条第 3 款盗窃信用卡并使用向第 264 条的转致边界），结合经最高人民法院官方网站核验文号与施行日期的两份联合司法解释：
- 《最高人民法院、最高人民检察院关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》
  （`法释〔2009〕19号`，2009-12-16 施行，适用未修改之第 2、3、5 条）；
- 《最高人民法院、最高人民检察院关于修改〈关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释〉的决定》
  （`法释〔2018〕19号`，2018-12-01 施行，适用修改及新增之第 6、7、8、9、10、11、13 条），

建立纯 Lean 4 形式化模型并给出全称（`∀`）特征定理与 ±1 临界边界见证。

## 计量口径与建模红线
- **金额单位**：统一采用整数“分”（`Nat`，1 元 = 100 分），杜绝浮点误差；
- **公历期间**：第 196 条恶意透支“经发卡银行两次有效催收后超过三个月仍不归还”严格调用
  `CnLaw.Kernel.TimePeriod` 公历 `Ymd` 与 `Ymd.addMonthsClamped? 3` 及严格大于（`expiry.lt assessmentDate`），
  绝不以固定 90 日近似；第 7 条第（三）项“两次催收至少间隔三十日”按条文原文字面日数以
  `Ymd.toOrdinal` 精确差值核验；
- **三层证据隔离**：2018 年修改决定第 6 条第 2、3 款明确“不得单纯依据持卡人未按规定还款的事实认定非法占有目的”
  并列明 6 项推定情形与反证除外。模型严格分离“推定基础是否具备”“反证阻断推定通道”与
  “综合全案认定的非法占有目的（`FactStatus`）”，定罪门控只消费全案综合认定，绝不将推定信号或单纯未还款直连定罪；
- **本金互斥单计核算**：2018 年修改决定第 9 条规定恶意透支数额仅计公安机关刑事立案时尚未归还的实际透支本金，
  不含利息、复利、滞纳金、手续费等费用，且归还/支付数额认定为归还实际透支本金；模型通过分项账目与发卡行总额账单的
  双向等价定理保证息费零混入、零重复计入；
- **三值认识状态**：开放事实（主观故意、有效催收证据、变相发放贷款、情节严重、主体角色等）统一采用
  `CnLaw.Organization.FactStatus` / `Option`，未查明事实保持 `.undetermined`，绝不静默塌陷为 `false`；
- **无掩盖原则（No-Hiding）**：对条文字面形成的结构非对称与边界张力（第 177 条之一第 3 款从重处罚仅限第 2 款；
  第 196 条恶意透支与非恶意透支 10 倍数额门槛落差；第 196 条第 3 款物理盗窃信用卡转第 264 条盗窃罪 vs 窃取信用卡信息远程使用归第 196 条第 1 款第 3 项；
  2018 年第 10 条宽缓限于“数额较大”；第 198 条第 1 款五项法定主体角色错位及第 198 条第 3 款单位犯罪无无期徒刑、无自然人罚金；
  第 200 条在 2024 文本中仅明列第 194、195 条而排除第 193、196、197 条；2018 年第 13 条受第 30 条罪刑法定约束；
  第 231 条“第二百二十一条至第二百三十条”字面起止与增设的第 224 条之一之范围张力）均以定理正面刻画。

## 建模边界（未建模事项）
- 本模块不重复建模仓内已有的《反电信网络诈骗法》模块（`CnLaw/Semantics/Criminal/AntiTelecomFraud/`）；
- 《最高人民检察院关于拾得他人信用卡并在自动柜员机（ATM机）上使用的行为如何定性问题的批复》（`高检发释字〔2008〕1号`）
  因未从官方域名直接核实其施行日期且其结论已由官方核验的 `法释〔2009〕19号` 第 5 条第 2 款第（一）项
  （“拾得他人信用卡并使用的”）完整吸收，本模块以 `法释〔2009〕19号` 第 5 条作为唯一正式法源；
- 第 193、198、224 条的货币立案追诉/数额分档标准因缺乏本模块已核验引用的最高法/最高检量刑司法解释固定数值，
  本模块严格以法条明文的法定数额档次（`FraudAmountGrade`）与情节标志建模，不编造未核验数额；
- 第 224 条之一仅建模条文明文的组织领导者身份与六项法定构成要件，不引入未核验的层级/人数数字门槛；
- 个案中的“其他严重情节”“其他特别严重情节”“情节轻微”“可以不起诉/可以免予刑事处罚”的自由裁量及数罪并罚具体合并刑期由外部裁判决定。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.FinancialFraudAndMarketDisruption

open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-! ## 〇、通用刑罚区间与法源声明 -/

/-- 法定自由刑区间（月为整数单位；`maxMonths? = none` 表示法定刑上限为有期徒刑法定最高刑或无期徒刑，
配合 `includesLife` 区分）。 -/
@[legal_model] structure CustodialRange where
  /-- 最低有期徒刑月数（含本数；`0` 表示“X 年以下有期徒刑或者拘役”无固定下限月数，适用总则第 45 条下限）。 -/
  minMonths : Nat
  /-- 最高有期徒刑月数（含本数；`none` 表示“十年以上有期徒刑”或“五年以上有期徒刑”未设固定上限，依总则第 45 条）。 -/
  maxMonths? : Option Nat
  /-- 是否可选判处拘役。 -/
  includesDetention : Bool
  /-- 是否包含无期徒刑。 -/
  includesLife : Bool
  deriving DecidableEq, Repr

/-- 法定财产刑区间（整数“分”，1 元 = 100 分）。 -/
@[legal_model] structure FineRangeFen where
  /-- 法定最低罚金（分）；`none` 表示条文仅规定“罚金”未定具体数额下限。 -/
  minFen? : Option Nat
  /-- 法定最高罚金（分）；`none` 表示条文未定具体数额上限。 -/
  maxFen? : Option Nat
  /-- 是否必须并处罚金或可单处罚金（`true` 表示“并处或者单处罚金”，`false` 表示“并处罚金”或“可以并处罚金”）。 -/
  optionalStandalone : Bool
  /-- 是否为任意性“可以并处罚金”（如第 200 条第一档）。 -/
  discretionaryFine : Bool
  /-- 是否可选择“或者没收财产”。 -/
  allowsConfiscation : Bool
  /-- 是否在条文中完全未规定对自然人科处罚金或没收财产（如第 198 条第 3 款）。 -/
  noIndividualPropertyPenalty : Bool
  deriving DecidableEq, Repr

/-- 适用于未由已核验司法解释固定数额的金融/合同诈骗罪的法定数额档次（第 193、198、200、224 条）。 -/
@[legal_model, legal_non_action] inductive FraudAmountGrade where
  /-- 未达到“数额较大”。 -/
  | belowRelativelyLarge
  /-- “数额较大”。 -/
  | relativelyLarge
  /-- “数额巨大”。 -/
  | huge
  /-- “数额特别巨大”。 -/
  | especiallyHuge
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于刻画未达到入罪数额门槛的阴性边界状态，不属于法定档次正项"]
  FraudAmountGrade.belowRelativelyLarge

/-- 刑法（`cn_08_001`，2024-03-01）第 30 条：单位犯罪法定原则。 -/
@[legal_source] def sourceArt30 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 30) "1"
    "公司、企业、事业单位、机关、团体实施的危害社会的行为，法律规定为单位犯罪的，应当负刑事责任。"

/-- 刑法（`cn_08_001`，2024-03-01）第 99 条：以上以下以内包括本数。 -/
@[legal_source] def sourceArt99 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 99) "1"
    "本法所称以上、以下、以内，包括本数。"

/-- 刑法（`cn_08_001`，2024-03-01）第 177 条第 1 款：伪造、变造金融票证罪（含伪造信用卡）。 -/
@[legal_source] def sourceArt177p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 177) "1"
    "有下列情形之一，伪造、变造金融票证的，处五年以下有期徒刑或者拘役，并处或者单处二万元以上二十万元以下罚金；情节严重的，处五年以上十年以下有期徒刑，并处五万元以上五十万元以下罚金；情节特别严重的，处十年以上有期徒刑或者无期徒刑，并处五万元以上五十万元以下罚金或者没收财产：\n（一）伪造、变造汇票、本票、支票的；\n（二）伪造、变造委托收款凭证、汇款凭证、银行存单等其他银行结算凭证的；\n（三）伪造、变造信用证或者附随的单据、文件的；\n（四）伪造信用卡的。"

/-- 刑法（`cn_08_001`，2024-03-01）第 177 条第 2 款：伪造、变造金融票证罪单位犯罪。 -/
@[legal_source] def sourceArt177p2 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 177) "2"
    "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照前款的规定处罚。"

/-- 刑法（`cn_08_001`，2024-03-01）第 177 条之一第 1 款：妨害信用卡管理罪。 -/
@[legal_source] def sourceArt177_1p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 177 1) "1"
    "有下列情形之一，妨害信用卡管理的，处三年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金；数量巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金：\n（一）明知是伪造的信用卡而持有、运输的，或者明知是伪造的空白信用卡而持有、运输，数量较大的；\n（二）非法持有他人信用卡，数量较大的；\n（三）使用虚假的身份证明骗领信用卡的；\n（四）出售、购买、为他人提供伪造的信用卡或者以虚假的身份证明骗领的信用卡的。"

/-- 刑法（`cn_08_001`，2024-03-01）第 177 条之一第 2 款：窃取、收买、非法提供信用卡信息罪。 -/
@[legal_source] def sourceArt177_1p2 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 177 1) "2"
    "窃取、收买或者非法提供他人信用卡信息资料的，依照前款规定处罚。"

/-- 刑法（`cn_08_001`，2024-03-01）第 177 条之一第 3 款：金融机构工作人员犯第 2 款罪从重处罚。 -/
@[legal_source] def sourceArt177_1p3 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 177 1) "3"
    "银行或者其他金融机构的工作人员利用职务上的便利，犯第二款罪的，从重处罚。"

/-- 刑法（`cn_08_001`，2024-03-01）第 192 条第 1 款：集资诈骗罪。 -/
@[legal_source] def sourceArt192p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 192) "1"
    "以非法占有为目的，使用诈骗方法非法集资，数额较大的，处三年以上七年以下有期徒刑，并处罚金；数额巨大或者有其他严重情节的，处七年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"

/-- 刑法（`cn_08_001`，2024-03-01）第 192 条第 2 款：集资诈骗罪单位犯罪。 -/
@[legal_source] def sourceArt192p2 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 192) "2"
    "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照前款的规定处罚。"

/-- 刑法（`cn_08_001`，2024-03-01）第 193 条：贷款诈骗罪。 -/
@[legal_source] def sourceArt193p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 193) "1"
    "有下列情形之一，以非法占有为目的，诈骗银行或者其他金融机构的贷款，数额较大的，处五年以下有期徒刑或者拘役，并处二万元以上二十万元以下罚金；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑，并处五万元以上五十万元以下罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处五万元以上五十万元以下罚金或者没收财产：\n（一）编造引进资金、项目等虚假理由的；\n（二）使用虚假的经济合同的；\n（三）使用虚假的证明文件的；\n（四）使用虚假的产权证明作担保或者超出抵押物价值重复担保的；\n（五）以其他方法诈骗贷款的。"

/-- 刑法（`cn_08_001`，2024-03-01）第 194 条第 1 款：金融票据诈骗罪。 -/
@[legal_source] def sourceArt194p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 194) "1"
    "有下列情形之一，进行金融票据诈骗活动，数额较大的，处五年以下有期徒刑或者拘役，并处二万元以上二十万元以下罚金；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑，并处五万元以上五十万元以下罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处五万元以上五十万元以下罚金或者没收财产："

/-- 刑法（`cn_08_001`，2024-03-01）第 195 条第 1 款：信用证诈骗罪。 -/
@[legal_source] def sourceArt195p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 195) "1"
    "有下列情形之一，进行信用证诈骗活动的，处五年以下有期徒刑或者拘役，并处二万元以上二十万元以下罚金；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑，并处五万元以上五十万元以下罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处五万元以上五十万元以下罚金或者没收财产："

/-- 刑法（`cn_08_001`，2024-03-01）第 196 条第 1 款：信用卡诈骗罪四项行为与三档法定刑。 -/
@[legal_source] def sourceArt196p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 196) "1"
    "有下列情形之一，进行信用卡诈骗活动，数额较大的，处五年以下有期徒刑或者拘役，并处二万元以上二十万元以下罚金；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑，并处五万元以上五十万元以下罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处五万元以上五十万元以下罚金或者没收财产：\n（一）使用伪造的信用卡，或者使用以虚假的身份证明骗领的信用卡的；\n（二）使用作废的信用卡的；\n（三）冒用他人信用卡的；\n（四）恶意透支的。"

/-- 刑法（`cn_08_001`，2024-03-01）第 196 条第 2 款：恶意透支的法定定义。 -/
@[legal_source] def sourceArt196p2 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 196) "2"
    "前款所称恶意透支，是指持卡人以非法占有为目的，超过规定限额或者规定期限透支，并且经发卡银行催收后仍不归还的行为。"

/-- 刑法（`cn_08_001`，2024-03-01）第 196 条第 3 款：盗窃信用卡并使用转致第 264 条。 -/
@[legal_source] def sourceArt196p3 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 196) "3"
    "盗窃信用卡并使用的，依照本法第二百六十四条的规定定罪处罚。"

/-- 刑法（`cn_08_001`，2024-03-01）第 197 条第 1 款：有价证券诈骗罪。 -/
@[legal_source] def sourceArt197p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 197) "1"
    "使用伪造、变造的国库券或者国家发行的其他有价证券，进行诈骗活动，数额较大的，处五年以下有期徒刑或者拘役，并处二万元以上二十万元以下罚金；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑，并处五万元以上五十万元以下罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处五万元以上五十万元以下罚金或者没收财产。"

/-- 刑法（`cn_08_001`，2024-03-01）第 198 条第 1 款：保险诈骗罪五项情形与自然人法定刑。 -/
@[legal_source] def sourceArt198p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 198) "1"
    "有下列情形之一，进行保险诈骗活动，数额较大的，处五年以下有期徒刑或者拘役，并处一万元以上十万元以下罚金；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑，并处二万元以上二十万元以下罚金或者没收财产：\n（一）投保人故意虚构保险标的，骗取保险金的；\n（二）投保人、被保险人或者受益人对发生的保险事故编造虚假的原因或者夸大损失的程度，骗取保险金的；\n（三）投保人、被保险人或者受益人编造未曾发生的保险事故，骗取保险金的；\n（四）投保人、被保险人故意造成财产损失的保险事故，骗取保险金的；\n（五）投保人、受益人故意造成被保险人死亡、伤残或者疾病，骗取保险金的。"

/-- 刑法（`cn_08_001`，2024-03-01）第 198 条第 2 款：第 4、5 项强制数罪并罚。 -/
@[legal_source] def sourceArt198p2 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 198) "2"
    "有前款第四项、第五项所列行为，同时构成其他犯罪的，依照数罪并罚的规定处罚。"

/-- 刑法（`cn_08_001`，2024-03-01）第 198 条第 3 款：保险诈骗罪单位犯罪。 -/
@[legal_source] def sourceArt198p3 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 198) "3"
    "单位犯第一款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处五年以下有期徒刑或者拘役；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑。"

/-- 刑法（`cn_08_001`，2024-03-01）第 198 条第 4 款：鉴定人、证明人、财产评估人共犯。 -/
@[legal_source] def sourceArt198p4 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 198) "4"
    "保险事故的鉴定人、证明人、财产评估人故意提供虚假的证明文件，为他人诈骗提供条件的，以保险诈骗的共犯论处。"

/-- 刑法（`cn_08_001`，2024-03-01）第 200 条：第五节单位金融诈骗罪（仅明列第 194、195 条）。 -/
@[legal_source] def sourceArt200p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 200) "1"
    "单位犯本节第一百九十四条、第一百九十五条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处五年以下有期徒刑或者拘役，可以并处罚金；数额巨大或者有其他严重情节的，处五年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金。"

/-- 刑法（`cn_08_001`，2024-03-01）第 224 条：合同诈骗罪。 -/
@[legal_source] def sourceArt224p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 224) "1"
    "有下列情形之一，以非法占有为目的，在签订、履行合同过程中，骗取对方当事人财物，数额较大的，处三年以下有期徒刑或者拘役，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产：\n（一）以虚构的单位或者冒用他人名义签订合同的；\n（二）以伪造、变造、作废的票据或者其他虚假的产权证明作担保的；\n（三）没有实际履行能力，以先履行小额合同或者部分履行合同的方法，诱骗对方当事人继续签订和履行合同的；\n（四）收受对方当事人给付的货物、货款、预付款或者担保财产后逃匿的；\n（五）以其他方法骗取对方当事人财物的。"

/-- 刑法（`cn_08_001`，2024-03-01）第 224 条之一：组织、领导传销活动罪。 -/
@[legal_source] def sourceArt224_1p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 224 1) "1"
    "组织、领导以推销商品、提供服务等经营活动为名，要求参加者以缴纳费用或者购买商品、服务等方式获得加入资格，并按照一定顺序组成层级，直接或者间接以发展人员的数量作为计酬或者返利依据，引诱、胁迫参加者继续发展他人参加，骗取财物，扰乱经济社会秩序的传销活动的，处五年以下有期徒刑或者拘役，并处罚金；情节严重的，处五年以上有期徒刑，并处罚金。"

/-- 刑法（`cn_08_001`，2024-03-01）第 231 条：第八节扰乱市场秩序罪单位犯罪。 -/
@[legal_source] def sourceArt231p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 231) "1"
    "单位犯本节第二百二十一条至第二百三十条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本节各该条的规定处罚。"

/-- 刑法（`cn_08_001`，2024-03-01）第 264 条：盗窃罪（供第 196 条第 3 款转致）。 -/
@[legal_source] def sourceArt264p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 264) "1"
    "盗窃公私财物，数额较大的，或者多次盗窃、入户盗窃、携带凶器盗窃、扒窃的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"

/-- 刑法（`cn_08_001`，2024-03-01）第 287 条：利用计算机实施金融诈骗等犯罪的指引条款。 -/
@[legal_source] def sourceArt287p1 : LawSource.SourceText :=
  .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.ordinary 287) "1"
    "利用计算机实施金融诈骗、盗窃、贪污、挪用公款、窃取国家秘密或者其他犯罪的，依照本法有关规定定罪处罚。"

/-- `法释〔2009〕19号`（2009-12-16 施行，未修改条文）第 2 条：妨害信用卡管理罪数量门槛。 -/
@[legal_source] def sourceJi2009Art2 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2009_19"
        "最高人民法院、最高人民检察院关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释",
      "2009-12-16", .ordinary 2, "0"⟩
  quotation := "明知是伪造的空白信用卡而持有、运输十张以上不满一百张的，应当认定为刑法第一百七十七条之一第一款第一项规定的“数量较大”；非法持有他人信用卡五张以上不满五十张的，应当认定为刑法第一百七十七条之一第一款第二项规定的“数量较大”。\n有下列情形之一的，应当认定为刑法第一百七十七条之一第一款规定的“数量巨大”：\n（一）明知是伪造的信用卡而持有、运输十张以上的；\n（二）明知是伪造的空白信用卡而持有、运输一百张以上的；\n（三）非法持有他人信用卡五十张以上的；\n（四）使用虚假的身份证明骗领信用卡十张以上的；\n（五）出售、购买、为他人提供伪造的信用卡或者以虚假的身份证明骗领的信用卡十张以上的。\n违背他人意愿，使用其居民身份证、军官证、士兵证、港澳居民往来内地通行证、台湾居民来往大陆通行证、护照等身份证明申领信用卡的，或者使用伪造、变造的身份证明申领信用卡的，应当认定为刑法第一百七十七条之一第一款第三项规定的“使用虚假的身份证明骗领信用卡”。"

/-- `法释〔2009〕19号`（2009-12-16 施行，未修改条文）第 3 条：窃取、收买、非法提供信用卡信息罪门槛。 -/
@[legal_source] def sourceJi2009Art3 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2009_19"
        "最高人民法院、最高人民检察院关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释",
      "2009-12-16", .ordinary 3, "0"⟩
  quotation := "窃取、收买、非法提供他人信用卡信息资料，足以伪造可进行交易的信用卡，或者足以使他人以信用卡持卡人名义进行交易，涉及信用卡一张以上不满五张的，依照刑法第一百七十七条之一第二款的规定，以窃取、收买、非法提供信用卡信息罪定罪处罚；涉及信用卡五张以上的，应当认定为刑法第一百七十七条之一第一款规定的“数量巨大”。"

/-- `法释〔2009〕19号`（2009-12-16 施行，未修改条文）第 5 条：非恶意透支型信用卡诈骗数额与冒用情形。 -/
@[legal_source] def sourceJi2009Art5 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2009_19"
        "最高人民法院、最高人民检察院关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释",
      "2009-12-16", .ordinary 5, "0"⟩
  quotation := "使用伪造的信用卡、以虚假的身份证明骗领的信用卡、作废的信用卡或者冒用他人信用卡，进行信用卡诈骗活动，数额在五千元以上不满五万元的，应当认定为刑法第一百九十六条规定的“数额较大”；数额在五万元以上不满五十万元的，应当认定为刑法第一百九十六条规定的“数额巨大”；数额在五十万元以上的，应当认定为刑法第一百九十六条规定的“数额特别巨大”。\n刑法第一百九十六条第一款第三项所称“冒用他人信用卡”，包括以下情形：\n（一）拾得他人信用卡并使用的；\n（二）骗取他人信用卡并使用的；\n（三）窃取、收买、骗取或者以其他非法方式获取他人信用卡信息资料，并通过互联网、通讯终端等使用的；\n（四）其他冒用他人信用卡的情形。"

/-- `法释〔2018〕19号`（2018-12-01 施行，修改条文）第 6 条：恶意透支时间门槛与非法占有目的综合判断及六项推定。 -/
@[legal_source] def sourceJi2018Art6 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2018_19"
        "最高人民法院、最高人民检察院关于修改《关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》的决定",
      "2018-12-01", .ordinary 6, "0"⟩
  quotation := "持卡人以非法占有为目的，超过规定限额或者规定期限透支，经发卡银行两次有效催收后超过三个月仍不归还的，应当认定为刑法第一百九十六条规定的“恶意透支”。\n对于是否以非法占有为目的，应当综合持卡人信用记录、还款能力和意愿、申领和透支信用卡的状况、透支资金的用途、透支后的表现、未按规定还款的原因等情节作出判断。不得单纯依据持卡人未按规定还款的事实认定非法占有目的。\n具有以下情形之一的，应当认定为刑法第一百九十六条第二款规定的“以非法占有为目的”，但有证据证明持卡人确实不具有非法占有目的的除外：\n（一）明知没有还款能力而大量透支，无法归还的；\n（二）使用虚假资信证明申领信用卡后透支，无法归还的；\n（三）透支后通过逃匿、改变联系方式等手段，逃避银行催收的；\n（四）抽逃、转移资金，隐匿财产，逃避还款的；\n（五）使用透支的资金进行犯罪活动的；\n（六）其他非法占有资金，拒不归还的情形。"

/-- `法释〔2018〕19号`（2018-12-01 施行，新增条文）第 7 条：有效催收四项法定条件（含至少间隔三十日）。 -/
@[legal_source] def sourceJi2018Art7 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2018_19"
        "最高人民法院、最高人民检察院关于修改《关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》的决定",
      "2018-12-01", .ordinary 7, "0"⟩
  quotation := "催收同时符合下列条件的，应当认定为本解释第六条规定的“有效催收”：\n（一）在透支超过规定限额或者规定期限后进行；\n（二）催收应当采用能够确认持卡人收悉的方式，但持卡人故意逃避催收的除外；\n（三）两次催收至少间隔三十日；\n（四）符合催收的有关规定或者约定。"

/-- `法释〔2018〕19号`（2018-12-01 施行，新增条文）第 8 条：恶意透支三档数额标准（5万/50万/500万）。 -/
@[legal_source] def sourceJi2018Art8 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2018_19"
        "最高人民法院、最高人民检察院关于修改《关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》的决定",
      "2018-12-01", .ordinary 8, "0"⟩
  quotation := "恶意透支，数额在五万元以上不满五十万元的，应当认定为刑法第一百九十六条规定的“数额较大”；数额在五十万元以上不满五百万元的，应当认定为刑法第一百九十六条规定的“数额巨大”；数额在五百万元以上的，应当认定为刑法第一百九十六条规定的“数额特别巨大”。"

/-- `法释〔2018〕19号`（2018-12-01 施行，新增条文）第 9 条：恶意透支仅计未归还实际本金，不含息费，还款先抵本金。 -/
@[legal_source] def sourceJi2018Art9 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2018_19"
        "最高人民法院、最高人民检察院关于修改《关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》的决定",
      "2018-12-01", .ordinary 9, "0"⟩
  quotation := "恶意透支的数额，是指公安机关刑事立案时尚未归还的实际透支的本金数额，不包括利息、复利、滞纳金、手续费等发卡银行收取的费用。归还或者支付的数额，应当认定为归还实际透支的本金。"

/-- `法释〔2018〕19号`（2018-12-01 施行，新增条文）第 10 条：数额较大起诉前/一审判决前全额归还宽缓与两次受罚除外。 -/
@[legal_source] def sourceJi2018Art10 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2018_19"
        "最高人民法院、最高人民检察院关于修改《关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》的决定",
      "2018-12-01", .ordinary 10, "0"⟩
  quotation := "恶意透支数额较大，在提起公诉前全部归还或者具有其他情节轻微情形的，可以不起诉；在一审判决前全部归还或者具有其他情节轻微情形的，可以免予刑事处罚。但是，曾因信用卡诈骗受过两次以上处罚的除外。"

/-- `法释〔2018〕19号`（2018-12-01 施行，新增条文）第 11 条：银行违规变相发放贷款排除恶意透支。 -/
@[legal_source] def sourceJi2018Art11 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2018_19"
        "最高人民法院、最高人民检察院关于修改《关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》的决定",
      "2018-12-01", .ordinary 11, "0"⟩
  quotation := "发卡银行违规以信用卡透支形式变相发放贷款，持卡人未按规定归还的，不适用刑法第一百九十六条“恶意透支”的规定。构成其他犯罪的，以其他犯罪论处。"

/-- `法释〔2018〕19号`（2018-12-01 施行，修改条文）第 13 条：单位实施本解释规定行为的定罪量刑标准。 -/
@[legal_source] def sourceJi2018Art13 : LawSource.SourceText where
  provision :=
    ⟨.pending "fashi_2018_19"
        "最高人民法院、最高人民检察院关于修改《关于办理妨害信用卡管理刑事案件具体应用法律若干问题的解释》的决定",
      "2018-12-01", .ordinary 13, "0"⟩
  quotation := "单位实施本解释规定的行为，适用本解释规定的相应自然人犯罪的定罪量刑标准。"

/-! ## 一、第 177 条之一：妨害信用卡管理罪与窃取、收买、非法提供信用卡信息罪 -/

/-- 第 177 条之一第 1 款与第 2 款明列的六类信用卡管理与信息犯罪行为。 -/
@[legal_model, legal_non_action] inductive Art177_1CardConduct where
  /-- 第 1 款第（一）项前段：明知是伪造的信用卡而持有、运输（1 张入罪，10 张数量巨大）。 -/
  | holdOrTransportForgedCard
  /-- 第 1 款第（一）项后段：明知是伪造的空白信用卡而持有、运输（10 张数量较大，100 张数量巨大）。 -/
  | holdOrTransportForgedBlankCard
  /-- 第 1 款第（二）项：非法持有他人信用卡（5 张数量较大，50 张数量巨大）。 -/
  | illegallyHoldOthersCard
  /-- 第 1 款第（三）项：使用虚假的身份证明骗领信用卡（1 张入罪，10 张数量巨大）。 -/
  | fraudulentCardApplication
  /-- 第 1 款第（四）项：出售、购买、为他人提供伪造的信用卡或者以虚假的身份证明骗领的信用卡（1 张入罪，10 张数量巨大）。 -/
  | tradeForgedOrFraudulentCard
  /-- 第 2 款：窃取、收买或者非法提供他人信用卡信息资料（1 张入罪，5 张数量巨大）。 -/
  | stealBuyOrProvideCardInfo
  deriving DecidableEq, Repr

/-- 第 177 条之一两档法定刑分类。 -/
@[legal_model, legal_non_action] inductive Art177_1PenaltyTier where
  /-- 未达入罪数量门槛。 -/
  | notEstablished
  /-- 基本档：三年以下有期徒刑或者拘役，并处或者单处一万元以上十万元以下罚金。 -/
  | basic
  /-- 加重档（数量巨大或者有其他严重情节）：三年以上十年以下有期徒刑，并处二万元以上二十万元以下罚金。 -/
  | aggravated
  deriving DecidableEq, Repr

attribute [legal_auxiliary "未达入罪张数门槛的阴性结果状态"]
  Art177_1PenaltyTier.notEstablished

/-- 第 177 条之一各类行为的基本入罪张数门槛（`cn_08_001` 第 177 条之一 + `法释〔2009〕19号` 第 2、3 条）。 -/
@[legal_model] def art177_1BaseThreshold : Art177_1CardConduct → Nat
  | .holdOrTransportForgedCard => 1
  | .holdOrTransportForgedBlankCard => 10
  | .illegallyHoldOthersCard => 5
  | .fraudulentCardApplication => 1
  | .tradeForgedOrFraudulentCard => 1
  | .stealBuyOrProvideCardInfo => 1

/-- 第 177 条之一各类行为的“数量巨大”张数门槛（`法释〔2009〕19号` 第 2、3 条）。 -/
@[legal_model] def art177_1HugeThreshold : Art177_1CardConduct → Nat
  | .holdOrTransportForgedCard => 10
  | .holdOrTransportForgedBlankCard => 100
  | .illegallyHoldOthersCard => 50
  | .fraudulentCardApplication => 10
  | .tradeForgedOrFraudulentCard => 10
  | .stealBuyOrProvideCardInfo => 5

/-- 第 177 条之一刑罚分档判定：须先满足基本入罪张数门槛，再以达到“数量巨大”或具备“其他严重情节”升档。 -/
@[legal_model] def art177_1Tier (c : Art177_1CardConduct) (cardCount : Nat)
    (otherSerious : Bool) : Art177_1PenaltyTier :=
  if cardCount < art177_1BaseThreshold c then
    .notEstablished
  else if art177_1HugeThreshold c ≤ cardCount || otherSerious then
    .aggravated
  else
    .basic

/-- 第 177 条之一对应的法定自由刑（月）与罚金（分）区间。 -/
@[legal_model] def art177_1PenaltyRange : Art177_1PenaltyTier → Option (CustodialRange × FineRangeFen)
  | .notEstablished => none
  | .basic =>
      some (⟨0, some 36, true, false⟩, ⟨some 1_000_000, some 10_000_000, true, false, false, false⟩)
  | .aggravated =>
      some (⟨36, some 120, false, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, false, false⟩)

/-- 第 177 条之一第 3 款：银行或者其他金融机构工作人员利用职务便利从重处罚的法定适用门控。
条文字面明确限定为“犯第二款罪的”，因此对第 1 款五项行为恒返回 `.negated`。 -/
@[legal_model] def art177_1Para3HeavierPunishment (c : Art177_1CardConduct)
    (financialStaffUsingOffice : FactStatus) : FactStatus :=
  match c with
  | .stealBuyOrProvideCardInfo => financialStaffUsingOffice
  | .holdOrTransportForgedCard
  | .holdOrTransportForgedBlankCard
  | .illegallyHoldOthersCard
  | .fraudulentCardApplication
  | .tradeForgedOrFraudulentCard => .negated

/-- 第 177 条之一六类行为与刑法原文的法源映射范围。 -/
@[legal_model] def art177_1ConductScope : LegalModel (List Art177_1CardConduct) :=
  ⟨{ source := sourceArt177_1p1
     methods := [.literal, .systematic]
     conclusion := "第 177 条之一第 1 款与第 2 款共明列五类妨害信用卡管理行为及一类窃取、收买、非法提供信用卡信息行为。"
     scopeNote := "第 2 款援引第 1 款法定刑，但第 3 款金融机构工作人员利用职务便利从重处罚仅适用于第 2 款。"
     supporting := [⟨sourceArt177_1p2, .relatedProvision, "第 177 条之一第 2 款规定窃取、收买、非法提供他人信用卡信息资料罪。"⟩] },
   [.holdOrTransportForgedCard, .holdOrTransportForgedBlankCard, .illegallyHoldOthersCard,
    .fraudulentCardApplication, .tradeForgedOrFraudulentCard, .stealBuyOrProvideCardInfo]⟩

/-- 第 177 条之一六类行为原文词项与构造子映射。 -/
@[legal_model] def art177_1ConductMapping : LegalModel.EnumerationMapping art177_1ConductScope :=
  { entries :=
      [("明知是伪造的信用卡而持有", [.holdOrTransportForgedCard]),
       ("明知是伪造的空白信用卡", [.holdOrTransportForgedBlankCard]),
       ("非法持有他人信用卡", [.illegallyHoldOthersCard]),
       ("使用虚假的身份证明骗领信用卡", [.fraudulentCardApplication]),
       ("出售、购买、为他人提供伪造的", [.tradeForgedOrFraudulentCard]),
       ("非法提供他人信用卡信息资料", [.stealBuyOrProvideCardInfo])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 177 条之一数量门槛与分档模型绑定（`法释〔2009〕19号` 第 2、3 条未修改文本）。 -/
@[legal_model] def art177_1ThresholdsBinding :
    LegalModel ((Art177_1CardConduct → Nat) × (Art177_1CardConduct → Nat) ×
      (Art177_1CardConduct → Nat → Bool → Art177_1PenaltyTier) ×
      (Art177_1PenaltyTier → Option (CustodialRange × FineRangeFen))) :=
  ⟨{ source := sourceJi2009Art2
     methods := [.literal, .systematic]
     conclusion := "结合 2009 年解释第 2、3 条与刑法第 177 条之一，空白伪卡 10/100 张、非法持有他人卡 5/50 张、伪卡/骗领/倒卖 1/10 张、信用卡信息 1/5 张构成两档法定刑边界。"
     scopeNote := "仅核验数量标准与‘其他严重情节’外部标志；信用卡信息是否‘足以伪造可进行交易的信用卡或足以使他人以持卡人名义进行交易’属外部事实前提。"
     supporting :=
       [⟨sourceJi2009Art3, .relatedProvision, "2009 年解释第 3 条规定信用卡信息资料 1–4 张入罪、5 张以上数量巨大。"⟩,
        ⟨sourceArt177_1p1, .relatedProvision, "刑法第 177 条之一第 1 款设定三年以下与三至十年两档刑罚。"⟩,
        ⟨sourceArt99, .relatedProvision, "刑法第 99 条确认‘以上’‘以下’包括本数。"⟩]
     externalFacts := ["涉案信用卡或信息对应张数、空白卡/伪卡鉴定结论及是否存在其他严重情节。"] },
   (art177_1BaseThreshold, art177_1HugeThreshold, art177_1Tier, art177_1PenaltyRange)⟩

/-- 第 177 条之一第 3 款从重处罚限定范围模型绑定。 -/
@[legal_model] def art177_1Para3Binding :
    LegalModel (Art177_1CardConduct → FactStatus → FactStatus) :=
  ⟨{ source := sourceArt177_1p3
     methods := [.literal]
     conclusion := "刑法第 177 条之一第 3 款仅对金融机构工作人员利用职务便利‘犯第二款罪的’规定法定从重处罚，第 1 款五类行为不在该款字面覆盖范围内。"
     scopeNote := "不排除第 1 款案件中法官将职务身份作为酌定量刑情节考量，本模型仅忠实刻画第 3 款法定从重条款的字面边界。"
     externalFacts := ["行为人是否为银行或其他金融机构工作人员且利用职务上的便利。"] },
   art177_1Para3HeavierPunishment⟩

/-- 定理 1（第 177 条之一全称分档充要定理）：
对任意行为类别 `c`、张数 `n` 及其他严重情节标志 `s`，均满足基本门槛严格小于数量巨大门槛，
且未达基本门槛时即便 `s = true` 亦恒不入罪，达标后按 `huge ≤ n ∨ s` 精确切分基本档与加重档。 -/
theorem art177_1_tier_complete_iff (c : Art177_1CardConduct) (n : Nat) (s : Bool) :
    art177_1BaseThreshold c < art177_1HugeThreshold c ∧
    (art177_1Tier c n s = .notEstablished ↔ n < art177_1BaseThreshold c) ∧
    (art177_1Tier c n s = .basic ↔
      art177_1BaseThreshold c ≤ n ∧ n < art177_1HugeThreshold c ∧ s = false) ∧
    (art177_1Tier c n s = .aggravated ↔
      art177_1BaseThreshold c ≤ n ∧ (art177_1HugeThreshold c ≤ n ∨ s = true)) := by
  have hlt : art177_1BaseThreshold c < art177_1HugeThreshold c := by
    cases c <;> decide
  refine ⟨hlt, ?_, ?_, ?_⟩
  · unfold art177_1Tier
    by_cases h1 : n < art177_1BaseThreshold c
    · simp [h1]
    · by_cases h2 : art177_1HugeThreshold c ≤ n || s
      · simp [h1, h2]
      · simp [h1, h2]
  · unfold art177_1Tier
    by_cases h1 : n < art177_1BaseThreshold c
    · simp [h1]; omega
    · by_cases h2 : art177_1HugeThreshold c ≤ n
      · simp [h1, h2]; omega
      · cases s <;> simp [h1, h2] <;> omega
  · unfold art177_1Tier
    by_cases h1 : n < art177_1BaseThreshold c
    · simp [h1]; omega
    · by_cases h2 : art177_1HugeThreshold c ≤ n
      · simp [h1, h2]; omega
      · cases s <;> simp [h1, h2] <;> omega

/-- 定理 2（第 177 条之一全部六类行为 ±1 临界张数与刑罚区间见证）：
逐一锁死空白伪卡（9/10/99/100）、他人卡（4/5/49/50）、伪卡与骗领倒卖（0/1/9/10）、
信用卡信息（0/1/4/5）的 ±1 跳变及两档法定刑区间。 -/
theorem art177_1_thresholds_and_cliffs_concrete :
    art177_1Tier .holdOrTransportForgedCard 0 true = .notEstablished ∧
    art177_1Tier .holdOrTransportForgedCard 1 false = .basic ∧
    art177_1Tier .holdOrTransportForgedCard 9 false = .basic ∧
    art177_1Tier .holdOrTransportForgedCard 10 false = .aggravated ∧
    art177_1Tier .holdOrTransportForgedBlankCard 9 true = .notEstablished ∧
    art177_1Tier .holdOrTransportForgedBlankCard 10 false = .basic ∧
    art177_1Tier .holdOrTransportForgedBlankCard 99 false = .basic ∧
    art177_1Tier .holdOrTransportForgedBlankCard 100 false = .aggravated ∧
    art177_1Tier .illegallyHoldOthersCard 4 true = .notEstablished ∧
    art177_1Tier .illegallyHoldOthersCard 5 false = .basic ∧
    art177_1Tier .illegallyHoldOthersCard 49 false = .basic ∧
    art177_1Tier .illegallyHoldOthersCard 50 false = .aggravated ∧
    art177_1Tier .fraudulentCardApplication 0 false = .notEstablished ∧
    art177_1Tier .fraudulentCardApplication 1 false = .basic ∧
    art177_1Tier .fraudulentCardApplication 10 false = .aggravated ∧
    art177_1Tier .tradeForgedOrFraudulentCard 0 false = .notEstablished ∧
    art177_1Tier .tradeForgedOrFraudulentCard 1 false = .basic ∧
    art177_1Tier .tradeForgedOrFraudulentCard 10 false = .aggravated ∧
    art177_1Tier .stealBuyOrProvideCardInfo 0 true = .notEstablished ∧
    art177_1Tier .stealBuyOrProvideCardInfo 1 false = .basic ∧
    art177_1Tier .stealBuyOrProvideCardInfo 4 false = .basic ∧
    art177_1Tier .stealBuyOrProvideCardInfo 5 false = .aggravated ∧
    art177_1ThresholdsBinding.expected.1 .holdOrTransportForgedCard = 1 ∧
    art177_1ThresholdsBinding.expected.2.1 .holdOrTransportForgedCard = 10 ∧
    art177_1PenaltyRange .notEstablished = none ∧
    art177_1PenaltyRange .basic =
      some (⟨0, some 36, true, false⟩, ⟨some 1_000_000, some 10_000_000, true, false, false, false⟩) ∧
    art177_1PenaltyRange .aggravated =
      some (⟨36, some 120, false, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, false, false⟩) := by
  decide

/-- 定理 3（第 177 条之一第 3 款无掩盖限定定理）：
金融机构工作人员利用职务便利从重处罚仅在犯第 2 款信用卡信息罪且职务便利已查明时成立；
对第 1 款全部五项行为恒为 `.negated`，缺证时对第 2 款保留 `.undetermined`。 -/
theorem art177_1_para3_staff_aggravation_iff (c : Art177_1CardConduct) (s : FactStatus) :
    (art177_1Para3HeavierPunishment c s = .established ↔
      c = .stealBuyOrProvideCardInfo ∧ s = .established) ∧
    (art177_1Para3HeavierPunishment c s = .undetermined ↔
      c = .stealBuyOrProvideCardInfo ∧ s = .undetermined) ∧
    (c ≠ .stealBuyOrProvideCardInfo → art177_1Para3HeavierPunishment c s = .negated) := by
  cases c <;> cases s <;> decide

/-- `法释〔2009〕19号` 第 2 条第 3 款明列的“使用虚假的身份证明骗领信用卡”两类情形。 -/
@[legal_model, legal_non_action] inductive FraudulentIdApplicationForm where
  /-- 违背他人意愿，使用其居民身份证等身份证明申领信用卡。 -/
  | withoutConsentUsingOthersId
  /-- 使用伪造、变造的身份证明申领信用卡。 -/
  | usingForgedOrAlteredId
  deriving DecidableEq, Repr

/-- `法释〔2009〕19号` 第 2 条第 3 款“使用虚假的身份证明骗领信用卡”判定门控：
使用伪造/变造身份证明直接成立；使用他人真实身份证明须以“违背他人意愿”为前提。 -/
@[legal_model] def art177_1FraudulentIdApplicationEstablished
    (form : FraudulentIdApplicationForm) (againstOthersWill : FactStatus) : FactStatus :=
  match form with
  | .usingForgedOrAlteredId => .established
  | .withoutConsentUsingOthersId => againstOthersWill

/-- 第 177 条之一两档法定刑分类范围。 -/
@[legal_model] def art177_1PenaltyTierScope : LegalModel (List Art177_1PenaltyTier) :=
  ⟨{ source := sourceArt177_1p1
     methods := [.literal]
     conclusion := "第 177 条之一第 1 款区分为基本档（妨害信用卡管理）与加重档（数量巨大或者有其他严重情节）。"
     scopeNote := "未达入罪张数门槛的阴性状态 `.notEstablished` 作为辅助边界构造子。" },
   [.basic, .aggravated]⟩

/-- 第 177 条之一两档法定刑分类原文映射。 -/
@[legal_model] def art177_1PenaltyTierMapping :
    LegalModel.EnumerationMapping art177_1PenaltyTierScope :=
  { entries :=
      [("妨害信用卡管理的", [.basic]),
       ("数量巨大", [.aggravated])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- `法释〔2009〕19号` 第 2 条第 3 款骗领信用卡两类情形法源范围。 -/
@[legal_model] def fraudulentIdApplicationScope : LegalModel (List FraudulentIdApplicationForm) :=
  ⟨{ source := sourceJi2009Art2
     methods := [.literal]
     conclusion := "2009 年解释第 2 条第 3 款将‘使用虚假的身份证明骗领信用卡’界定为违背他人意愿冒用他人真实身份证件与使用伪造变造身份证件两类情形。"
     scopeNote := "经他人同意代办申领不属于‘违背他人意愿’。" },
   [.withoutConsentUsingOthersId, .usingForgedOrAlteredId]⟩

/-- `法释〔2009〕19号` 第 2 条第 3 款骗领信用卡两类情形原文映射。 -/
@[legal_model] def fraudulentIdApplicationMapping :
    LegalModel.EnumerationMapping fraudulentIdApplicationScope :=
  { entries :=
      [("违背他人意愿", [.withoutConsentUsingOthersId]),
       ("使用伪造、变造的身份证明", [.usingForgedOrAlteredId])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- `法释〔2009〕19号` 第 2 条第 3 款骗领信用卡认定门控绑定。 -/
@[legal_model] def fraudulentIdApplicationBinding :
    LegalModel (FraudulentIdApplicationForm → FactStatus → FactStatus) :=
  ⟨{ source := sourceJi2009Art2
     methods := [.literal]
     conclusion := "使用伪造、变造身份证明申领信用卡恒成立第 177 条之一第 1 款第（三）项；使用他人真实身份证件申领须查明‘违背他人意愿’。"
     scopeNote := "违背他人意愿事实未查明时保留 `.undetermined`。"
     externalFacts := ["身份证件真伪鉴定及持证人是否同意申领。"] },
   art177_1FraudulentIdApplicationEstablished⟩

/-- 定理 3b（`法释〔2009〕19号` 第 2 条第 3 款骗领信用卡两类形态全称充要定理）：
使用伪造、变造身份证明申领时与是否违背他人意愿无关（恒 `.established`）；
使用他人真实身份证件申领时成立当且仅当违背他人意愿已查明，缺证保留 `.undetermined`。 -/
theorem art177_1_fraudulent_id_application_iff (form : FraudulentIdApplicationForm)
    (againstWill : FactStatus) :
    (art177_1FraudulentIdApplicationEstablished form againstWill = .established ↔
      form = .usingForgedOrAlteredId ∨
      (form = .withoutConsentUsingOthersId ∧ againstWill = .established)) ∧
    (art177_1FraudulentIdApplicationEstablished .usingForgedOrAlteredId againstWill = .established) ∧
    (art177_1FraudulentIdApplicationEstablished .withoutConsentUsingOthersId .negated = .negated) ∧
    (art177_1FraudulentIdApplicationEstablished .withoutConsentUsingOthersId .undetermined = .undetermined) := by
  cases form <;> cases againstWill <;> decide

/-! ## 二、第 196 条：信用卡诈骗罪四类行为、盗窃转致与 10 倍数额非对称 -/

/-- 第 196 条第 1 款明列的四类信用卡诈骗行为。 -/
@[legal_model, legal_non_action] inductive Art196Conduct where
  /-- 第（一）项：使用伪造的信用卡，或者使用以虚假的身份证明骗领的信用卡。 -/
  | useForgedOrFraudulentCard
  /-- 第（二）项：使用作废的信用卡。 -/
  | useVoidCard
  /-- 第（三）项：冒用他人信用卡。 -/
  | impersonateOthersCard
  /-- 第（四）项：恶意透支。 -/
  | maliciousOverdraft
  deriving DecidableEq, Repr

/-- `法释〔2009〕19号` 第 5 条第 2 款明列的“冒用他人信用卡”四项情形。 -/
@[legal_model, legal_non_action] inductive Art196ImpersonationForm where
  /-- 第（一）项：拾得他人信用卡并使用的（含在 ATM 机上使用）。 -/
  | foundCardAndUse
  /-- 第（二）项：骗取他人信用卡并使用的。 -/
  | deceivedCardAndUse
  /-- 第（三）项：窃取、收买、骗取或者以其他非法方式获取他人信用卡信息资料，并通过互联网、通讯终端等使用的。 -/
  | illegalCardInfoRemoteUse
  /-- 第（四）项：其他冒用他人信用卡的情形。 -/
  | otherImpersonation
  deriving DecidableEq, Repr

/-- 非法取得他人信用卡或信息并使用时的定罪路径分流输入（对照第 196 条第 3 款与 `法释〔2009〕19号` 第 5 条第 2 款）。 -/
@[legal_model, legal_non_action] inductive CardAcquisitionUseRoute where
  /-- 盗窃实体信用卡并使用的 → 刑法第 196 条第 3 款转致第 264 条盗窃罪。 -/
  | stolePhysicalCardAndUse
  /-- 拾得他人信用卡并使用的 → 刑法第 196 条第 1 款第（三）项信用卡诈骗罪。 -/
  | foundOthersCardAndUse
  /-- 骗取他人信用卡并使用的 → 刑法第 196 条第 1 款第（三）项信用卡诈骗罪。 -/
  | deceivedOthersCardAndUse
  /-- 窃取、收买、骗取或以其他非法方式获取信用卡信息资料并远程使用的 → 刑法第 196 条第 1 款第（三）项信用卡诈骗罪。 -/
  | illegalCardInfoRemoteUse
  deriving DecidableEq, Repr

attribute [legal_auxiliary "对应刑法第196条第3款盗窃实体信用卡并使用转致第264条路径，与2009年解释第5条冒用情形并列对照"]
  CardAcquisitionUseRoute.stolePhysicalCardAndUse

/-- 非法取得并使用信用卡/信息后的罪名路由结论。 -/
@[legal_model, legal_non_action] inductive Art196ChargeRoute where
  /-- 依照刑法第 264 条盗窃罪定罪处罚（第 196 条第 3 款）。 -/
  | theftArt264
  /-- 依照刑法第 196 条第 1 款第（三）项信用卡诈骗罪（冒用他人信用卡）定罪处罚。 -/
  | creditCardFraudArt196Impersonation
  deriving DecidableEq, Repr

/-- 第 196 条信用卡诈骗罪四档数额/情节结果。 -/
@[legal_model, legal_non_action] inductive Art196AmountTier where
  /-- 未达到“数额较大”入罪门槛。 -/
  | belowThreshold
  /-- 数额较大（五年以下有期徒刑或者拘役，并处二万至二十万元罚金）。 -/
  | relativelyLarge
  /-- 数额巨大或者有其他严重情节（五至十年有期徒刑，并处五万至五十万元罚金）。 -/
  | huge
  /-- 数额特别巨大或者有其他特别严重情节（十年以上有期徒刑或者无期徒刑，并处五万至五十万元罚金或者没收财产）。 -/
  | especiallyHuge
  deriving DecidableEq, Repr

attribute [legal_auxiliary "未达到入罪数额门槛的阴性结果状态"]
  Art196AmountTier.belowThreshold

/-- 实体盗窃信用卡 vs 拾得/骗取/非法获取信用卡信息远程使用的罪名分流函数。 -/
@[legal_model] def art196AcquisitionRoute : CardAcquisitionUseRoute → Art196ChargeRoute
  | .stolePhysicalCardAndUse => .theftArt264
  | .foundOthersCardAndUse => .creditCardFraudArt196Impersonation
  | .deceivedOthersCardAndUse => .creditCardFraudArt196Impersonation
  | .illegalCardInfoRemoteUse => .creditCardFraudArt196Impersonation

/-- 第 196 条各行为类型对应的三档数额门槛（单位：分，1 元 = 100 分）：
- 前三项非恶意透支型（`法释〔2009〕19号` 第 5 条）：5 千元 / 5 万元 / 50 万元；
- 第四项恶意透支型（`法释〔2018〕19号` 第 8 条）：5 万元 / 50 万元 / 500 万元（精确为前者的 10 倍）。 -/
@[legal_model] def art196ThresholdsFen : Art196Conduct → Nat × Nat × Nat
  | .useForgedOrFraudulentCard
  | .useVoidCard
  | .impersonateOthersCard => (500_000, 5_000_000, 50_000_000)
  | .maliciousOverdraft => (5_000_000, 50_000_000, 500_000_000)

/-- 第 196 条数额与情节分档判定：须先达到本类型“数额较大”入罪门槛，再依数额或“其他严重/特别严重情节”升档。 -/
@[legal_model] def art196AmountTier (c : Art196Conduct) (amountFen : Nat)
    (otherSerious otherEspeciallySerious : Bool) : Art196AmountTier :=
  let (tLarge, tHuge, tSpecHuge) := art196ThresholdsFen c
  if amountFen < tLarge then
    .belowThreshold
  else if tSpecHuge ≤ amountFen || otherEspeciallySerious then
    .especiallyHuge
  else if tHuge ≤ amountFen || otherSerious then
    .huge
  else
    .relativelyLarge

/-- 第 196 条第 1 款三档法定刑（自由刑月数 + 罚金分）。 -/
@[legal_model] def art196StatutoryPenalty : Art196AmountTier → Option (CustodialRange × FineRangeFen)
  | .belowThreshold => none
  | .relativelyLarge =>
      some (⟨0, some 60, true, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, false, false⟩)
  | .huge =>
      some (⟨60, some 120, false, false⟩, ⟨some 5_000_000, some 50_000_000, false, false, false, false⟩)
  | .especiallyHuge =>
      some (⟨120, none, false, true⟩, ⟨some 5_000_000, some 50_000_000, false, false, true, false⟩)

/-- 第 196 条第 1 款四类信用卡诈骗行为法源范围。 -/
@[legal_model] def art196ConductScope : LegalModel (List Art196Conduct) :=
  ⟨{ source := sourceArt196p1
     methods := [.literal]
     conclusion := "刑法第 196 条第 1 款穷尽列举四类信用卡诈骗行为。"
     scopeNote := "盗窃信用卡并使用依同条第 3 款转致第 264 条盗窃罪。" },
   [.useForgedOrFraudulentCard, .useVoidCard, .impersonateOthersCard, .maliciousOverdraft]⟩

/-- 第 196 条第 1 款四类行为原文映射。 -/
@[legal_model] def art196ConductMapping : LegalModel.EnumerationMapping art196ConductScope :=
  { entries :=
      [("使用伪造的信用卡", [.useForgedOrFraudulentCard]),
       ("使用作废的信用卡", [.useVoidCard]),
       ("冒用他人信用卡", [.impersonateOthersCard]),
       ("恶意透支", [.maliciousOverdraft])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- `法释〔2009〕19号` 第 5 条第 2 款“冒用他人信用卡”四项情形法源范围。 -/
@[legal_model] def art196ImpersonationScope : LegalModel (List Art196ImpersonationForm) :=
  ⟨{ source := sourceJi2009Art5
     methods := [.literal]
     conclusion := "2009 年解释第 5 条第 2 款将拾得使用、骗取使用、非法获取信息资料远程使用及其他冒用均界定为第 196 条第 1 款第（三）项‘冒用他人信用卡’。"
     scopeNote := "与刑法第 196 条第 3 款盗窃实体信用卡并使用转致第 264 条形成显著界分。" },
   [.foundCardAndUse, .deceivedCardAndUse, .illegalCardInfoRemoteUse, .otherImpersonation]⟩

/-- `法释〔2009〕19号` 第 5 条第 2 款“冒用他人信用卡”原文映射。 -/
@[legal_model] def art196ImpersonationMapping : LegalModel.EnumerationMapping art196ImpersonationScope :=
  { entries :=
      [("拾得他人信用卡并使用的", [.foundCardAndUse]),
       ("骗取他人信用卡并使用的", [.deceivedCardAndUse]),
       ("获取他人信用卡信息资料", [.illegalCardInfoRemoteUse]),
       ("其他冒用他人信用卡的情形", [.otherImpersonation])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 196 条信用卡诈骗三档数额结果法源范围。 -/
@[legal_model] def art196AmountTierScope : LegalModel (List Art196AmountTier) :=
  ⟨{ source := sourceArt196p1
     methods := [.literal]
     conclusion := "刑法第 196 条第 1 款将信用卡诈骗罪划分为数额较大、数额巨大、数额特别巨大三档。"
     scopeNote := "未达入罪门槛的阴性状态 `.belowThreshold` 作为辅助边界构造子。" },
   [.relativelyLarge, .huge, .especiallyHuge]⟩

/-- 第 196 条三档数额结果原文映射。 -/
@[legal_model] def art196AmountTierMapping :
    LegalModel.EnumerationMapping art196AmountTierScope :=
  { entries :=
      [("数额较大", [.relativelyLarge]),
       ("数额巨大", [.huge]),
       ("数额特别巨大", [.especiallyHuge])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 非法取得信用卡并使用后的两类罪名路由法源范围。 -/
@[legal_model] def art196ChargeRouteScope : LegalModel (List Art196ChargeRoute) :=
  ⟨{ source := sourceArt196p3
     methods := [.literal, .systematic]
     conclusion := "第 196 条第 3 款与第 1 款第（三）项区分依照第 264 条盗窃罪处罚与以冒用他人信用卡构成信用卡诈骗罪处罚。"
     scopeNote := "两类罪名路由互斥。"
     supporting := [⟨sourceArt196p1, .relatedProvision, "第 196 条第 1 款第（三）项规定冒用他人信用卡罪。"⟩] },
   [.theftArt264, .creditCardFraudArt196Impersonation]⟩

/-- 非法取得信用卡并使用后的两类罪名路由原文映射。 -/
@[legal_model] def art196ChargeRouteMapping :
    LegalModel.EnumerationMapping art196ChargeRouteScope :=
  { entries :=
      [("第二百六十四条", [.theftArt264]),
       ("冒用他人信用卡", [.creditCardFraudArt196Impersonation])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- `法释〔2009〕19号` 第 5 条第 2 款与分流输入的冒用三项映射范围。 -/
@[legal_model] def cardAcquisitionUseRouteScope : LegalModel (List CardAcquisitionUseRoute) :=
  ⟨{ source := sourceJi2009Art5
     methods := [.literal]
     conclusion := "2009 年解释第 5 条第 2 款将拾得、骗取信用卡及非法获取信息资料远程使用三类路径均归入冒用他人信用卡。"
     scopeNote := "实体盗窃信用卡路径 `.stolePhysicalCardAndUse` 已标记为对照辅助构造子并由 `art196RouteBinding` 绑定第 196 条第 3 款。" },
   [.foundOthersCardAndUse, .deceivedOthersCardAndUse, .illegalCardInfoRemoteUse]⟩

/-- `法释〔2009〕19号` 第 5 条第 2 款分流路径原文映射。 -/
@[legal_model] def cardAcquisitionUseRouteMapping :
    LegalModel.EnumerationMapping cardAcquisitionUseRouteScope :=
  { entries :=
      [("拾得他人信用卡并使用的", [.foundOthersCardAndUse]),
       ("骗取他人信用卡并使用的", [.deceivedOthersCardAndUse]),
       ("获取他人信用卡信息资料", [.illegalCardInfoRemoteUse])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 刑法第 196 条第 3 款盗窃转致与 2009 年解释第 5 条冒用分流模型绑定。 -/
@[legal_model] def art196RouteBinding :
    LegalModel (CardAcquisitionUseRoute → Art196ChargeRoute) :=
  ⟨{ source := sourceArt196p3
     methods := [.literal, .systematic]
     conclusion := "盗窃实体信用卡并使用的依第 196 条第 3 款定第 264 条盗窃罪；拾得、骗取信用卡或非法获取信用卡信息资料远程使用的均归第 196 条第 1 款第（三）项信用卡诈骗罪。"
     scopeNote := "实体卡盗窃与信息资料窃取远程使用在罪名归属上存在显著制度分流。"
     supporting :=
       [⟨sourceArt264p1, .relatedProvision, "第 196 条第 3 款转致适用的第 264 条盗窃罪。"⟩,
        ⟨sourceJi2009Art5, .relatedProvision, "2009 年解释第 5 条第 2 款明确拾得、骗取及窃取信息远程使用均属冒用他人信用卡。"⟩] },
   art196AcquisitionRoute⟩

/-- 第 196 条双轨 10 倍数额门槛与法定刑模型绑定。 -/
@[legal_model] def art196ThresholdAsymmetryBinding :
    LegalModel ((Art196Conduct → Nat × Nat × Nat) ×
      (Art196Conduct → Nat → Bool → Bool → Art196AmountTier) ×
      (Art196AmountTier → Option (CustodialRange × FineRangeFen))) :=
  ⟨{ source := sourceJi2018Art8
     methods := [.literal, .systematic]
     conclusion := "2018 年修改决定第 8 条将恶意透支三档数额门槛定为 5 万/50 万/500 万元，较 2009 年解释第 5 条未修改的非恶意透支型（5 千/5 万/50 万元）精确高出 10 倍。"
     scopeNote := "仅比较 2018-12-01 施行后的现行双轨标准；2018 年之前的旧恶意透支标准（原第 6 条 1 万/10 万/100 万元）已被 2018 修改决定取代。"
     supporting :=
       [⟨sourceJi2009Art5, .relatedProvision, "2009 年解释第 5 条未修改的非恶意透支型三档数额（5千/5万/50万）。"⟩,
        ⟨sourceArt196p1, .relatedProvision, "刑法第 196 条第 1 款三档法定刑结构。"⟩,
        ⟨sourceArt99, .relatedProvision, "刑法第 99 条确认‘以上’包括本数。"⟩] },
   (art196ThresholdsFen, art196AmountTier, art196StatutoryPenalty)⟩

/-- 定理 4（第 196 条第 3 款盗窃实体卡 vs 冒用/窃取信息远程使用罪名分流充要定理）：
对任意取得并使用路径 `r`，归入第 264 条盗窃罪当且仅当盗窃实体信用卡并使用；
拾得、骗取以及窃取信用卡信息资料通过网络/通讯终端使用的均归入第 196 条信用卡诈骗罪。 -/
theorem art196_theft_vs_impersonation_route_iff (r : CardAcquisitionUseRoute) :
    (art196AcquisitionRoute r = .theftArt264 ↔ r = .stolePhysicalCardAndUse) ∧
    (art196AcquisitionRoute r = .creditCardFraudArt196Impersonation ↔ r ≠ .stolePhysicalCardAndUse) := by
  cases r <;> decide

/-- 定理 5（第 196 条恶意透支 vs 非恶意透支 10 倍数额门槛非对称全称定理）：
对任意非恶意透支行为 `c ≠ .maliciousOverdraft`，恶意透支三档门槛均精确等于 `c` 对应门槛的 10 倍；
且对任意落在 `[500_000, 4_999_999]` 分（5 千元至 49,999.99 元）区间内的金额，
非恶意透支已构成数额较大入罪，而恶意透支仍低于入罪门槛。 -/
theorem art196_tenfold_threshold_asymmetry (c : Art196Conduct)
    (hc : c ≠ .maliciousOverdraft) :
    let (l1, h1, s1) := art196ThresholdsFen c
    let (l2, h2, s2) := art196ThresholdsFen .maliciousOverdraft
    l2 = 10 * l1 ∧ h2 = 10 * h1 ∧ s2 = 10 * s1 ∧
    ∀ amt : Nat, 500_000 ≤ amt → amt < 5_000_000 →
      art196AmountTier c amt false false = .relativelyLarge ∧
      art196AmountTier .maliciousOverdraft amt false false = .belowThreshold := by
  cases c with
  | maliciousOverdraft => exact absurd rfl hc
  | useForgedOrFraudulentCard | useVoidCard | impersonateOthersCard =>
    refine ⟨by decide, by decide, by decide, ?_⟩
    intro amt hlo hhi
    have h1 : ¬ (amt < 500_000) := by omega
    have h2 : ¬ (50_000_000 ≤ amt) := by omega
    have h3 : ¬ (5_000_000 ≤ amt) := by omega
    simp [art196AmountTier, art196ThresholdsFen, h1, h2, h3, hhi]

/-- 定理 6（第 196 条数额与情节四档全称充要定理）：
对任意行为 `c`、金额 `amt` 及严重/特别严重情节标志 `s`、`es`，完整刻画四档充要条件并保证未达入罪数额时情节标志不能跳级入罪。 -/
theorem art196_tier_complete_iff (c : Art196Conduct) (amt : Nat) (s es : Bool) :
    let (tL, tH, tS) := art196ThresholdsFen c
    (art196AmountTier c amt s es = .belowThreshold ↔ amt < tL) ∧
    (art196AmountTier c amt s es = .relativelyLarge ↔
      tL ≤ amt ∧ amt < tH ∧ s = false ∧ es = false) ∧
    (art196AmountTier c amt s es = .huge ↔
      tL ≤ amt ∧ amt < tS ∧ es = false ∧ (tH ≤ amt ∨ s = true)) ∧
    (art196AmountTier c amt s es = .especiallyHuge ↔
      tL ≤ amt ∧ (tS ≤ amt ∨ es = true)) := by
  cases c <;> dsimp only [art196ThresholdsFen] <;> unfold art196AmountTier <;>
    simp only [art196ThresholdsFen] <;>
    (cases s <;> cases es <;>
      (by_cases h1 : amt < 500_000 <;> by_cases h2 : amt < 5_000_000 <;>
       by_cases h3 : 5_000_000 ≤ amt <;> by_cases h4 : 50_000_000 ≤ amt <;>
       by_cases h5 : 500_000_000 ≤ amt <;>
       simp [h1, h2, h3, h4, h5] <;> try omega))

/-- 定理 7（第 196 条双轨 ±1 分边界与三档刑罚见证）：
精确锁死 5 千元、5 万元、50 万元、500 万元四个门槛的 ±1 分临界值及法定刑区间。 -/
theorem art196_thresholds_cliffs_concrete :
    art196AmountTier .impersonateOthersCard 499_999 true true = .belowThreshold ∧
    art196AmountTier .impersonateOthersCard 500_000 false false = .relativelyLarge ∧
    art196AmountTier .impersonateOthersCard 4_999_999 false false = .relativelyLarge ∧
    art196AmountTier .impersonateOthersCard 5_000_000 false false = .huge ∧
    art196AmountTier .impersonateOthersCard 49_999_999 false false = .huge ∧
    art196AmountTier .impersonateOthersCard 50_000_000 false false = .especiallyHuge ∧
    art196AmountTier .maliciousOverdraft 4_999_999 true true = .belowThreshold ∧
    art196AmountTier .maliciousOverdraft 5_000_000 false false = .relativelyLarge ∧
    art196AmountTier .maliciousOverdraft 49_999_999 false false = .relativelyLarge ∧
    art196AmountTier .maliciousOverdraft 50_000_000 false false = .huge ∧
    art196AmountTier .maliciousOverdraft 499_999_999 false false = .huge ∧
    art196AmountTier .maliciousOverdraft 500_000_000 false false = .especiallyHuge ∧
    art196StatutoryPenalty .belowThreshold = none ∧
    art196StatutoryPenalty .relativelyLarge =
      some (⟨0, some 60, true, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, false, false⟩) ∧
    art196StatutoryPenalty .huge =
      some (⟨60, some 120, false, false⟩, ⟨some 5_000_000, some 50_000_000, false, false, false, false⟩) ∧
    art196StatutoryPenalty .especiallyHuge =
      some (⟨120, none, false, true⟩, ⟨some 5_000_000, some 50_000_000, false, false, true, false⟩) := by
  decide

/-! ## 三、恶意透支（2018 修改决定第 6–11 条）：公历三月、三层主观隔离、本金单计核算与还款宽缓 -/

/-- 发卡银行两次有效催收与超三个月仍不归还的公历记录（`法释〔2018〕19号` 第 6、7 条）。 -/
@[legal_model] structure CollectionRecord where
  /-- 第 7 条第（一）项：催收在透支超过规定限额或者规定期限后进行。 -/
  afterOverdueOrOverlimit : FactStatus
  /-- 第 7 条第（二）项：采用能够确认持卡人收悉的方式，或者持卡人故意逃避催收。 -/
  receiptConfirmedOrEvading : FactStatus
  /-- 第 7 条第（四）项：符合催收的有关规定或者约定。 -/
  conformsToRulesOrContract : FactStatus
  /-- 第一次催收公历日期。 -/
  firstNoticeDate : Ymd
  /-- 第二次催收公历日期。 -/
  secondNoticeDate : Ymd
  /-- 仍不归还状态审查日（如公安机关刑事立案日或审查基准日）。 -/
  assessmentDate : Ymd
  deriving DecidableEq, Repr

/-- 第 7 条第（三）项：“两次催收至少间隔三十日”精确公历序数日差校验（非法日期返回 `none`）。 -/
@[legal_model] def collectionIntervalAtLeast30Days (firstNotice secondNotice : Ymd) : Option Bool :=
  if !firstNotice.valid || !secondNotice.valid then
    none
  else
    some (decide (firstNotice.toOrdinal + 30 ≤ secondNotice.toOrdinal)) -- time-period-approx-ok: 原文即为“至少间隔三十日”日数期间

/-- 第 6 条第 1 款：“经发卡银行两次有效催收后超过三个月仍不归还”精确公历三个月校验。
严格使用 `Ymd.addMonthsClamped? 3` 计算到期日，并以严格大于（`expiry.lt assessmentDate`）判定“超过三个月”，
非法日期闭环返回 `none`。 -/
@[legal_model] def exceededThreeCalendarMonths (secondNotice assessmentDate : Ymd) : Option Bool :=
  if !secondNotice.valid || !assessmentDate.valid then
    none
  else
    match secondNotice.addMonthsClamped? 3 with
    | none => none
    | some expiry => some (expiry.lt assessmentDate)

/-- 综合核验“两次有效催收 + 催收后超过三个月仍不归还”（非法日期或任一要件缺证保持 `.undetermined`）。 -/
@[legal_model] def validCollectionAndThreeMonthOverdue (rec : CollectionRecord) : FactStatus :=
  let intervalStatus : FactStatus :=
    match collectionIntervalAtLeast30Days rec.firstNoticeDate rec.secondNoticeDate with
    | none => .undetermined
    | some ok => FactStatus.ofBool ok
  let threeMonthStatus : FactStatus :=
    match exceededThreeCalendarMonths rec.secondNoticeDate rec.assessmentDate with
    | none => .undetermined
    | some ok => FactStatus.ofBool ok
  FactStatus.all
    [rec.afterOverdueOrOverlimit, rec.receiptConfirmedOrEvading, rec.conformsToRulesOrContract,
     intervalStatus, threeMonthStatus]

/-- `法释〔2018〕19号` 第 6 条第 3 款明列的六项“以非法占有为目的”推定情形。 -/
@[legal_model, legal_non_action] inductive OverdraftIntentPresumptionFactor where
  /-- 第（一）项：明知没有还款能力而大量透支，无法归还。 -/
  | largeOverdraftWithoutAbility
  /-- 第（二）项：使用虚假资信证明申领信用卡后透支，无法归还。 -/
  | falseCreditDocsApplication
  /-- 第（三）项：透支后通过逃匿、改变联系方式等手段，逃避银行催收。 -/
  | abscondOrChangeContactEvadeCollection
  /-- 第（四）项：抽逃、转移资金，隐匿财产，逃避还款。 -/
  | transferFundsOrHideAssets
  /-- 第（五）项：使用透支的资金进行犯罪活动。 -/
  | useOverdraftForCrime
  /-- 第（六）项：其他非法占有资金，拒不归还的情形。 -/
  | otherIllegalPossessionRefusal
  deriving DecidableEq, Repr

/-- 恶意透支“以非法占有为目的”的三层证据输入（严格落实第 6 条第 2、3 款证据分层）：
1. `nonRepaymentOnly`：单纯未按规定还款事实（法定禁止单独据以认定）；
2. `presumptionFactors` 与 `rebuttalProvingNoIntent`：第 6 条第 3 款六项推定信号及“有证据证明确实不具有非法占有目的”的反证；
3. `finalHolisticIntent`：结合信用记录、还款能力意愿、资金用途等全案证据作出的综合认定（唯一进入定罪门控）。 -/
@[legal_model] structure IllegalPossessionEvidence where
  /-- 是否存在单纯未按规定还款事实（不得单独据此认定非法占有目的）。 -/
  nonRepaymentOnly : Bool
  /-- 查明存在的第 6 条第 3 款六项推定情形列表。 -/
  presumptionFactors : List OverdraftIntentPresumptionFactor
  /-- 是否有证据证明持卡人确实不具有非法占有目的（第 6 条第 3 款但书反证）。 -/
  rebuttalProvingNoIntent : FactStatus
  /-- 综合全案信用记录、还款能力意愿、资金用途、透支后表现等情节作出的最终非法占有目的认定。 -/
  finalHolisticIntent : FactStatus
  deriving DecidableEq, Repr

/-- 三层分离的非法占有目的评估输出：
- `presumptionBasisAvailable` 仅反映是否存在六项推定基础事实；
- `rebuttalEffect` 反映但书反证状态；
- `presumptionChannelActive` 反映推定通道是否有效激活（反证成立时阻断推定通道）；
- `finalIntentFinding` 严格保留全案综合认定，不受推定通道自动替位，亦不被反证阻断推定通道所强制覆盖。 -/
@[legal_model] structure IllegalPossessionAssessment where
  presumptionBasisAvailable : Bool
  rebuttalEffect : FactStatus
  presumptionChannelActive : FactStatus
  finalIntentFinding : FactStatus
  deriving DecidableEq, Repr

/-- 评估恶意透支非法占有目的的三层分离函数。 -/
@[legal_model] def assessIllegalPossessionIntent
    (ev : IllegalPossessionEvidence) : IllegalPossessionAssessment :=
  let hasFactor := !ev.presumptionFactors.isEmpty
  let channel : FactStatus :=
    if !hasFactor then
      .negated
    else
      match ev.rebuttalProvingNoIntent with
      | .established => .negated
      | .negated => .established
      | .undetermined => .undetermined
  { presumptionBasisAvailable := hasFactor
    rebuttalEffect := ev.rebuttalProvingNoIntent
    presumptionChannelActive := channel
    finalIntentFinding := ev.finalHolisticIntent }

/-- 恶意透支分项透支账目（`法释〔2018〕19号` 第 9 条：本金与利息/复利/滞纳金/手续费互斥分列）。 -/
@[legal_model] structure OverdraftLedgerItemized where
  /-- 实际透支本金总额（分，不含任何息费）。 -/
  actualOverdraftPrincipalExclFeesFen : Nat
  /-- 公安机关刑事立案前已归还或支付的数额（分，依第 9 条全额认定为归还实际透支本金）。 -/
  repaidOrPaidBeforeFilingFen : Nat
  /-- 利息（分，不计入恶意透支数额）。 -/
  interestFen : Nat
  /-- 复利（分，不计入恶意透支数额）。 -/
  compoundInterestFen : Nat
  /-- 滞纳金（分，不计入恶意透支数额）。 -/
  lateFeeFen : Nat
  /-- 手续费等发卡银行收取的其他费用（分，不计入恶意透支数额）。 -/
  serviceFeeAndOtherChargesFen : Nat
  deriving DecidableEq, Repr

/-- 发卡银行总账单视图（总额含本金与全部息费，需扣除非本金息费与立案前已还款）。 -/
@[legal_model] structure OverdraftStatementTotal where
  /-- 发卡银行账单未扣减还款前的本息费总额（分）。 -/
  grossStatementTotalFen : Nat
  /-- 账单中全部非本金费用合计（利息 + 复利 + 滞纳金 + 手续费等，分）。 -/
  nonPrincipalBankChargesFen : Nat
  /-- 公安机关刑事立案前归还或支付的数额（分）。 -/
  repaidOrPaidBeforeFilingFen : Nat
  deriving DecidableEq, Repr

/-- 第 9 条分项本金核算：公安机关刑事立案时尚未归还的实际透支本金（不含息费，还款直接冲减本金）。 -/
@[legal_model] def maliciousOverdraftPrincipalExclFeesFen (led : OverdraftLedgerItemized) : Nat :=
  led.actualOverdraftPrincipalExclFeesFen - led.repaidOrPaidBeforeFilingFen

/-- 由分项透支账目汇总构造银行总账单视图（用于本金单计等价定理）。 -/
@[legal_model] def itemizedToStatementTotal (led : OverdraftLedgerItemized) : OverdraftStatementTotal :=
  let charges := led.interestFen + led.compoundInterestFen + led.lateFeeFen + led.serviceFeeAndOtherChargesFen
  { grossStatementTotalFen := led.actualOverdraftPrincipalExclFeesFen + charges
    nonPrincipalBankChargesFen := charges
    repaidOrPaidBeforeFilingFen := led.repaidOrPaidBeforeFilingFen }

/-- 从银行总账单视图剔除全部非本金息费并扣减已还款后得到的恶意透支本金数额（分）。 -/
@[legal_model] def maliciousOverdraftFromStatementFen (st : OverdraftStatementTotal) : Nat :=
  (st.grossStatementTotalFen - st.nonPrincipalBankChargesFen) - st.repaidOrPaidBeforeFilingFen

/-- 第 196 条恶意透支入罪综合门控（结合第 6、7、8、9、11 条）：
1. 全案综合认定的非法占有目的（不消费推定通道或单纯未还款）；
2. 两次有效催收且超过三个公历月仍不归还；
3. 排除第 11 条发卡银行违规变相发放贷款（`FactStatus.not bankDisguisedLoan`）；
4. 立案时尚未归还的实际透支本金 ≥ 50,000 元（`5_000_000` 分）。 -/
@[legal_model] def art196MaliciousOverdraftConvictionGate
    (ev : IllegalPossessionEvidence) (col : CollectionRecord)
    (bankDisguisedLoan : FactStatus) (led : OverdraftLedgerItemized) : FactStatus :=
  let intent := (assessIllegalPossessionIntent ev).finalIntentFinding
  let collectionOk := validCollectionAndThreeMonthOverdue col
  let notDisguisedLoan := FactStatus.not bankDisguisedLoan
  let principalOk := FactStatus.ofBool (decide (5_000_000 ≤ maliciousOverdraftPrincipalExclFeesFen led))
  FactStatus.all [intent, collectionOk, notDisguisedLoan, principalOk]

/-- `法释〔2018〕19号` 第 10 条全额归还或情节轻微对应的诉讼阶段。 -/
@[legal_model, legal_non_action] inductive Art10ProceduralStage where
  /-- 提起公诉前。 -/
  | beforePublicProsecution
  /-- 提起公诉后、一审判决前。 -/
  | beforeFirstInstanceJudgment
  /-- 一审判决后。 -/
  | afterFirstInstanceJudgment
  deriving DecidableEq, Repr

attribute [legal_auxiliary "一审判决之后不再适用第 10 条宽缓的阴性阶段边界"]
  Art10ProceduralStage.afterFirstInstanceJudgment

/-- `法释〔2018〕19号` 第 10 条程序宽缓结果。 -/
@[legal_model, legal_non_action] inductive Art10LeniencyOutcome where
  /-- 可以不起诉（数额较大 + 提起公诉前全部归还或情节轻微 + 曾因信用卡诈骗受处罚不满两次）。 -/
  | mayNonProsecute
  /-- 可以免予刑事处罚（数额较大 + 一审判决前全部归还或情节轻微 + 曾因信用卡诈骗受处罚不满两次）。 -/
  | mayExemptCriminalPenalty
  /-- 不适用第 10 条程序宽缓（非数额较大档、曾因信用卡诈骗受过两次以上处罚、或既未全额归还亦无其他情节轻微/已过一审判决）。 -/
  | notEligible
  deriving DecidableEq, Repr

attribute [legal_auxiliary "不符合第 10 条宽缓条件的阴性结果"]
  Art10LeniencyOutcome.notEligible

/-- `法释〔2018〕19号` 第 10 条宽缓判定函数。 -/
@[legal_model] def art10MaliciousOverdraftLeniency
    (tier : Art196AmountTier) (stage : Art10ProceduralStage)
    (fullyRepaid otherMinor : Bool) (priorCardFraudPunishmentCount : Nat) : Art10LeniencyOutcome :=
  if tier != .relativelyLarge || 2 ≤ priorCardFraudPunishmentCount || !(fullyRepaid || otherMinor) then
    .notEligible
  else
    match stage with
    | .beforePublicProsecution => .mayNonProsecute
    | .beforeFirstInstanceJudgment => .mayExemptCriminalPenalty
    | .afterFirstInstanceJudgment => .notEligible

/-- 2018 修改决定第 6 条第 3 款六项推定情形法源范围。 -/
@[legal_model] def overdraftPresumptionScope : LegalModel (List OverdraftIntentPresumptionFactor) :=
  ⟨{ source := sourceJi2018Art6
     methods := [.literal]
     conclusion := "2018 修改决定第 6 条第 3 款列明六项‘以非法占有为目的’推定情形，但均受反证除外与第 2 款综合判断约束。"
     scopeNote := "六项推定情形仅构成推定通道输入，绝不自动绕过全案综合判断直连定罪。" },
   [.largeOverdraftWithoutAbility, .falseCreditDocsApplication, .abscondOrChangeContactEvadeCollection,
    .transferFundsOrHideAssets, .useOverdraftForCrime, .otherIllegalPossessionRefusal]⟩

/-- 2018 修改决定第 6 条第 3 款六项推定情形原文映射。 -/
@[legal_model] def overdraftPresumptionMapping :
    LegalModel.EnumerationMapping overdraftPresumptionScope :=
  { entries :=
      [("明知没有还款能力而大量透支", [.largeOverdraftWithoutAbility]),
       ("使用虚假资信证明申领信用卡", [.falseCreditDocsApplication]),
       ("逃避银行催收的", [.abscondOrChangeContactEvadeCollection]),
       ("抽逃、转移资金，隐匿财产", [.transferFundsOrHideAssets]),
       ("使用透支的资金进行犯罪活动", [.useOverdraftForCrime]),
       ("其他非法占有资金，拒不归还", [.otherIllegalPossessionRefusal])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 2018 修改决定第 7 条有效催收与公历三个月超期模型绑定。 -/
@[legal_model] def maliciousOverdraftCollectionBinding :
    LegalModel ((Ymd → Ymd → Option Bool) × (Ymd → Ymd → Option Bool) × (CollectionRecord → FactStatus)) :=
  ⟨{ source := sourceJi2018Art7
     methods := [.literal, .systematic]
     conclusion := "有效催收须同时满足超限/超期后进行、可确认收悉（故意逃避除外）、两次至少间隔 30 日及符合规定/约定；超期判定按公历三个月严格大于到期日。"
     scopeNote := "严格使用公历日历运算（含闰年 2 月 29 日截断），禁止以固定 90 日替代三个公历月；催收证据须由银行人员签名并加盖公章属外部证据审查事项。"
     supporting :=
       [⟨sourceJi2018Art6, .relatedProvision, "2018 修改决定第 6 条第 1 款设定‘经发卡银行两次有效催收后超过三个月仍不归还’要件。"⟩,
        ⟨sourceArt196p2, .relatedProvision, "刑法第 196 条第 2 款规定恶意透支须经发卡银行催收后仍不归还。"⟩]
     externalFacts := ["两次催收原始送达记录、持卡人是否故意逃避、以及是否符合发卡行规定或合同约定。"] },
   (collectionIntervalAtLeast30Days, exceededThreeCalendarMonths, validCollectionAndThreeMonthOverdue)⟩

/-- 2018 修改决定第 6、11 条非法占有目的三层隔离与入罪门控模型绑定。 -/
@[legal_model] def maliciousOverdraftIntentAndGateBinding :
    LegalModel ((IllegalPossessionEvidence → IllegalPossessionAssessment) ×
      (IllegalPossessionEvidence → CollectionRecord → FactStatus → OverdraftLedgerItemized → FactStatus)) :=
  ⟨{ source := sourceJi2018Art11
     methods := [.literal, .systematic]
     conclusion := "恶意透支定罪门控仅消费全案综合认定的非法占有目的，结合两次有效催收超三个公历月、非银行违规变相发放贷款及立案未还本金 ≥ 5 万元共同判定。"
     scopeNote := "银行违规变相发放贷款的，不适用第 196 条恶意透支规定，是否构成其他犯罪由外部另行核定。"
     supporting :=
       [⟨sourceJi2018Art6, .relatedProvision, "2018 修改决定第 6 条禁止单纯依据未还款事实认定非法占有目的。"⟩,
        ⟨sourceJi2018Art8, .relatedProvision, "2018 修改决定第 8 条规定恶意透支数额较大起点为 5 万元。"⟩,
        ⟨sourceJi2018Art9, .relatedProvision, "2018 修改决定第 9 条规定恶意透支数额仅计未还实际本金。"⟩]
     externalFacts := ["全案非法占有目的综合认定、银行是否存在违规变相放贷情形及立案时账单明细。"] },
   (assessIllegalPossessionIntent, art196MaliciousOverdraftConvictionGate)⟩

/-- 2018 修改决定第 9 条本金互斥单计核算模型绑定。 -/
@[legal_model] def maliciousOverdraftPrincipalBinding :
    LegalModel ((OverdraftLedgerItemized → Nat) × (OverdraftLedgerItemized → OverdraftStatementTotal) ×
      (OverdraftStatementTotal → Nat)) :=
  ⟨{ source := sourceJi2018Art9
     methods := [.literal]
     conclusion := "恶意透支数额严格限定为公安机关刑事立案时尚未归还的实际透支本金，完全排除利息、复利、滞纳金、手续费等费用，且归还或支付数额先冲减实际本金。"
     scopeNote := "分项账目与总账单剔除息费路径严格等价，防止息费混入或重复计算。"
     externalFacts := ["发卡银行交易明细、透支/还款分类账单或司法会计/审计报告。"] },
   (maliciousOverdraftPrincipalExclFeesFen, itemizedToStatementTotal, maliciousOverdraftFromStatementFen)⟩

/-- 2018 修改决定第 10 条诉讼阶段法源范围。 -/
@[legal_model] def art10ProceduralStageScope : LegalModel (List Art10ProceduralStage) :=
  ⟨{ source := sourceJi2018Art10
     methods := [.literal]
     conclusion := "2018 修改决定第 10 条区分提起公诉前与一审判决前两处全额归还或情节轻微宽缓节点。"
     scopeNote := "一审判决后 `.afterFirstInstanceJudgment` 作为阴性阶段边界构造子。" },
   [.beforePublicProsecution, .beforeFirstInstanceJudgment]⟩

/-- 2018 修改决定第 10 条诉讼阶段原文映射。 -/
@[legal_model] def art10ProceduralStageMapping :
    LegalModel.EnumerationMapping art10ProceduralStageScope :=
  { entries :=
      [("提起公诉前", [.beforePublicProsecution]),
       ("一审判决前", [.beforeFirstInstanceJudgment])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 2018 修改决定第 10 条程序宽缓结果法源范围。 -/
@[legal_model] def art10LeniencyOutcomeScope : LegalModel (List Art10LeniencyOutcome) :=
  ⟨{ source := sourceJi2018Art10
     methods := [.literal]
     conclusion := "2018 修改决定第 10 条明列可以不起诉与可以免予刑事处罚两类宽缓后果。"
     scopeNote := "不适用第 10 条宽缓的 `.notEligible` 作为阴性结果构造子。" },
   [.mayNonProsecute, .mayExemptCriminalPenalty]⟩

/-- 2018 修改决定第 10 条程序宽缓结果原文映射。 -/
@[legal_model] def art10LeniencyOutcomeMapping :
    LegalModel.EnumerationMapping art10LeniencyOutcomeScope :=
  { entries :=
      [("可以不起诉", [.mayNonProsecute]),
       ("可以免予刑事处罚", [.mayExemptCriminalPenalty])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 2018 修改决定第 10 条还款宽缓模型绑定。 -/
@[legal_model] def art10LeniencyBinding :
    LegalModel (Art196AmountTier → Art10ProceduralStage → Bool → Bool → Nat → Art10LeniencyOutcome) :=
  ⟨{ source := sourceJi2018Art10
     methods := [.literal]
     conclusion := "恶意透支数额较大且曾因信用卡诈骗受处罚不满两次的，提起公诉前全额归还或情节轻微可以不起诉，一审判决前全额归还或情节轻微可以免予刑事处罚。"
     scopeNote := "第 10 条明文限于‘数额较大’档且不涵盖‘数额巨大’‘数额特别巨大’；是否实际决定不起诉或免予刑事处罚属检法自由裁量。"
     supporting := [⟨sourceArt99, .relatedProvision, "刑法第 99 条确认‘两次以上’包括两次。"⟩]
     externalFacts := ["归还时间节点、是否属于其他情节轻微情形及既往因信用卡诈骗受处罚次数。"] },
   art10MaliciousOverdraftLeniency⟩

/-- 定理 8（有效催收与公历三个月超期全称充要定理）：
对任意催收记录 `rec`，`validCollectionAndThreeMonthOverdue rec = .established` 当且仅当第 7 条全部三项事实前提成立、
三项日期均为合法公历日期、两次催收序数日差至少 30 日，且审查日严格晚于第二次催收日加 3 个公历月之截断到期日；
且任一日期非法时必不成立定罪前提。 -/
theorem maliciousOverdraft_calendar_and_collection_iff (rec : CollectionRecord) :
    validCollectionAndThreeMonthOverdue rec = .established ↔
      rec.afterOverdueOrOverlimit = .established ∧
      rec.receiptConfirmedOrEvading = .established ∧
      rec.conformsToRulesOrContract = .established ∧
      rec.firstNoticeDate.valid = true ∧
      rec.secondNoticeDate.valid = true ∧
      rec.assessmentDate.valid = true ∧
      rec.firstNoticeDate.toOrdinal + 30 ≤ rec.secondNoticeDate.toOrdinal ∧
      ∃ expiry, rec.secondNoticeDate.addMonthsClamped? 3 = some expiry ∧
        expiry.lt rec.assessmentDate = true := by
  unfold validCollectionAndThreeMonthOverdue collectionIntervalAtLeast30Days exceededThreeCalendarMonths
  simp only [FactStatus.all, FactStatus.and_eq_established_iff, and_true]
  by_cases h1 : rec.firstNoticeDate.valid = true
  · by_cases h2 : rec.secondNoticeDate.valid = true
    · by_cases h3 : rec.assessmentDate.valid = true
      · cases hm : rec.secondNoticeDate.addMonthsClamped? 3 with
        | none =>
          simp [h2, h3]
        | some expiry =>
          simp only [h1, h2, h3, Bool.not_true, Bool.false_or]
          constructor
          · rintro ⟨ha, hr, hc, hint, hlt⟩
            have hint' : rec.firstNoticeDate.toOrdinal + 30 ≤ rec.secondNoticeDate.toOrdinal := by
              by_cases hd : rec.firstNoticeDate.toOrdinal + 30 ≤ rec.secondNoticeDate.toOrdinal
              · exact hd
              · simp [FactStatus.ofBool, hd] at hint
            have hlt' : expiry.lt rec.assessmentDate = true := by
              cases hb : expiry.lt rec.assessmentDate
              · simp [FactStatus.ofBool, hb] at hlt
              · rfl
            exact ⟨ha, hr, hc, trivial, trivial, trivial, hint', ⟨expiry, rfl, hlt'⟩⟩
          · rintro ⟨ha, hr, hc, _, _, _, hint', expiry', hexp, hlt'⟩
            injection hexp with hexp'
            subst hexp'
            exact ⟨ha, hr, hc, by simp [FactStatus.ofBool, hint'], by simp [FactStatus.ofBool, hlt']⟩
      · simp [h1, h2, h3]
    · simp [h1, h2]
  · simp [h1]

/-- 定理 9（闰年公历三月截断、双向否定固定 90 日近似与 30 日催收间隔临界见证）：
1. 闰年 `2023-11-30 + 3 月 = 2024-02-29`（实际跨度 91 日）：在 `2024-02-29` 当日仍为 `false`（驳斥 `> 90 日` 近似过严），至 `2024-03-01`（92 日）方为 `true`；
2. 平年 `2022-11-30 + 3 月 = 2023-02-28`（90 日）：在 `2023-02-28` 为 `false`，`2023-03-01`（91 日）为 `true`；
3. 短二月 `2023-02-01 + 3 月 = 2023-05-01`（89 日）：在 `2023-05-02`（仅 90 日！）已为 `true`（反向驳斥 `> 90 日` 近似过松）；
4. 两次催收间隔：29 日（`2024-01-01` 至 `2024-01-30`）为 `false`，30 日（`2024-01-01` 至 `2024-01-31`）为 `true`；
5. 非法公历日期（`2023-02-29`）返回 `none` 且催收门控保持 `.undetermined`。 -/
theorem maliciousOverdraft_leap_year_and_ninety_day_divergence :
    Ymd.addMonthsClamped? ⟨2023, 11, 30⟩ 3 = some ⟨2024, 2, 29⟩ ∧
    (Ymd.toOrdinal ⟨2024, 2, 29⟩ - Ymd.toOrdinal ⟨2023, 11, 30⟩ = 91) ∧
    exceededThreeCalendarMonths ⟨2023, 11, 30⟩ ⟨2024, 2, 29⟩ = some false ∧
    exceededThreeCalendarMonths ⟨2023, 11, 30⟩ ⟨2024, 3, 1⟩ = some true ∧
    Ymd.addMonthsClamped? ⟨2022, 11, 30⟩ 3 = some ⟨2023, 2, 28⟩ ∧
    exceededThreeCalendarMonths ⟨2022, 11, 30⟩ ⟨2023, 2, 28⟩ = some false ∧
    exceededThreeCalendarMonths ⟨2022, 11, 30⟩ ⟨2023, 3, 1⟩ = some true ∧
    Ymd.addMonthsClamped? ⟨2023, 2, 1⟩ 3 = some ⟨2023, 5, 1⟩ ∧
    (Ymd.toOrdinal ⟨2023, 5, 2⟩ - Ymd.toOrdinal ⟨2023, 2, 1⟩ = 90) ∧
    exceededThreeCalendarMonths ⟨2023, 2, 1⟩ ⟨2023, 5, 1⟩ = some false ∧
    exceededThreeCalendarMonths ⟨2023, 2, 1⟩ ⟨2023, 5, 2⟩ = some true ∧
    collectionIntervalAtLeast30Days ⟨2024, 1, 1⟩ ⟨2024, 1, 30⟩ = some false ∧
    collectionIntervalAtLeast30Days ⟨2024, 1, 1⟩ ⟨2024, 1, 31⟩ = some true ∧
    exceededThreeCalendarMonths ⟨2023, 2, 29⟩ ⟨2023, 6, 1⟩ = none ∧
    validCollectionAndThreeMonthOverdue
      ⟨.established, .established, .established, ⟨2023, 1, 1⟩, ⟨2023, 2, 29⟩, ⟨2023, 6, 1⟩⟩ = .undetermined := by
  decide

/-- 定理 10（第 6 条第 2、3 款非法占有目的三层证据隔离全称定理）：
对任意证据记录 `ev`、催收记录 `col`、变相放贷状态 `dl` 及账目 `led`：
1. 单纯未按规定还款标志 `nonRepaymentOnly` 对评估结果与定罪门控均完全无关（翻转 `nonRepaymentOnly` 不改变任何输出）；
2. 即使存在推定情形且无反证（`presumptionChannelActive = .established`），只要全案综合认定仍为 `.undetermined`，
   定罪门控绝不返回 `.established`；
3. 反证成立时推定通道被阻断为 `.negated`，但不强行改写独立的 `finalHolisticIntent` 字段。 -/
theorem maliciousOverdraft_intent_layer_separation
    (ev : IllegalPossessionEvidence) (col : CollectionRecord)
    (dl : FactStatus) (led : OverdraftLedgerItemized) :
    (assessIllegalPossessionIntent { ev with nonRepaymentOnly := true } =
      assessIllegalPossessionIntent { ev with nonRepaymentOnly := false }) ∧
    (art196MaliciousOverdraftConvictionGate { ev with nonRepaymentOnly := true } col dl led =
      art196MaliciousOverdraftConvictionGate { ev with nonRepaymentOnly := false } col dl led) ∧
    (ev.finalHolisticIntent = .undetermined →
      art196MaliciousOverdraftConvictionGate ev col dl led ≠ .established) ∧
    (ev.rebuttalProvingNoIntent = .established →
      (assessIllegalPossessionIntent ev).presumptionChannelActive = .negated ∧
      (assessIllegalPossessionIntent ev).finalIntentFinding = ev.finalHolisticIntent) ∧
    (ev.presumptionFactors ≠ [] → ev.rebuttalProvingNoIntent = .negated →
      (assessIllegalPossessionIntent ev).presumptionChannelActive = .established) ∧
    (ev.presumptionFactors ≠ [] → ev.rebuttalProvingNoIntent = .undetermined →
      (assessIllegalPossessionIntent ev).presumptionChannelActive = .undetermined) := by
  refine ⟨rfl, rfl, ?_, ?_, ?_, ?_⟩
  · intro hund hEq
    unfold art196MaliciousOverdraftConvictionGate assessIllegalPossessionIntent at hEq
    simp only [FactStatus.all, FactStatus.and_eq_established_iff, hund] at hEq
    exact absurd hEq.1 (by decide)
  · intro hreb
    unfold assessIllegalPossessionIntent
    cases ev.presumptionFactors.isEmpty
    · simp [hreb]
    · simp
  · intro hne hno
    unfold assessIllegalPossessionIntent
    have his : ev.presumptionFactors.isEmpty = false := by
      cases hf : ev.presumptionFactors with
      | nil => exact absurd hf hne
      | cons _ _ => rfl
    simp [his, hno]
  · intro hne hund
    unfold assessIllegalPossessionIntent
    have his : ev.presumptionFactors.isEmpty = false := by
      cases hf : ev.presumptionFactors with
      | nil => exact absurd hf hne
      | cons _ _ => rfl
    simp [his, hund]

/-- 定理 11（第 196 条恶意透支入罪综合门控充要定理与第 11 条变相放贷排除定理）：
完整刻画入罪门控成立的充要条件，并证明一旦查明银行违规以信用卡透支变相发放贷款（第 11 条），
无论金额与催收如何，恶意透支定罪门控恒为 `.negated`；变相放贷未查明时绝不成立定罪。 -/
theorem maliciousOverdraft_conviction_gate_iff
    (ev : IllegalPossessionEvidence) (col : CollectionRecord)
    (dl : FactStatus) (led : OverdraftLedgerItemized) :
    (art196MaliciousOverdraftConvictionGate ev col dl led = .established ↔
      ev.finalHolisticIntent = .established ∧
      validCollectionAndThreeMonthOverdue col = .established ∧
      dl = .negated ∧
      5_000_000 ≤ maliciousOverdraftPrincipalExclFeesFen led) ∧
    (dl = .established → art196MaliciousOverdraftConvictionGate ev col dl led = .negated) ∧
    (dl = .undetermined → art196MaliciousOverdraftConvictionGate ev col dl led ≠ .established) := by
  refine ⟨?_, ?_, ?_⟩
  · unfold art196MaliciousOverdraftConvictionGate assessIllegalPossessionIntent
    simp only [FactStatus.all, FactStatus.and_eq_established_iff, and_true]
    have hnot : FactStatus.not dl = .established ↔ dl = .negated := by cases dl <;> decide
    have hamt : FactStatus.ofBool (decide (5_000_000 ≤ maliciousOverdraftPrincipalExclFeesFen led)) = .established ↔
        5_000_000 ≤ maliciousOverdraftPrincipalExclFeesFen led := by
      by_cases h : 5_000_000 ≤ maliciousOverdraftPrincipalExclFeesFen led <;> simp [FactStatus.ofBool, h]
    rw [hnot, hamt]
  · intro hdl
    unfold art196MaliciousOverdraftConvictionGate
    subst hdl
    cases (assessIllegalPossessionIntent ev).finalIntentFinding <;>
    cases validCollectionAndThreeMonthOverdue col <;>
    cases (FactStatus.ofBool (decide (5_000_000 ≤ maliciousOverdraftPrincipalExclFeesFen led))) <;>
    decide
  · intro hdl hEq
    unfold art196MaliciousOverdraftConvictionGate at hEq
    subst hdl
    simp only [FactStatus.all, FactStatus.and_eq_established_iff] at hEq
    exact absurd hEq.2.2.1 (by decide)

/-- 定理 12（第 9 条本金互斥单计核算全称等价定理与息费排除反例见证）：
1. 对任意分项透支账目 `led`，由银行总账单剔除非本金息费并扣减已还款之结果与分项本金净额恒严格相等；
2. 将利息、复利、滞纳金、手续费替换为任意自然数均不改变恶意透支数额；
3. 还款直接冲减实际本金；
4. 具体反例见证：48,000 元本金 + 12,000 元息费（银行账单总额 60,000 元）经第 9 条核定为 `4_800_000` 分（不构罪），
   证伪把银行总账单 `6_000_000` 分直接代入 5 万元门槛的错误实现。 -/
theorem maliciousOverdraft_principal_excl_fees_equivalence
    (led : OverdraftLedgerItemized) (i' ci' lf' sf' : Nat) :
    maliciousOverdraftFromStatementFen (itemizedToStatementTotal led) =
      maliciousOverdraftPrincipalExclFeesFen led ∧
    maliciousOverdraftPrincipalExclFeesFen
      { led with interestFen := i', compoundInterestFen := ci',
                 lateFeeFen := lf', serviceFeeAndOtherChargesFen := sf' } =
      maliciousOverdraftPrincipalExclFeesFen led ∧
    (let sample : OverdraftLedgerItemized :=
        ⟨5_200_000, 400_000, 600_000, 200_000, 300_000, 100_000⟩
     (itemizedToStatementTotal sample).grossStatementTotalFen - sample.repaidOrPaidBeforeFilingFen = 6_000_000 ∧
     maliciousOverdraftPrincipalExclFeesFen sample = 4_800_000 ∧
     art196AmountTier .maliciousOverdraft (maliciousOverdraftPrincipalExclFeesFen sample) false false =
       .belowThreshold ∧
     art196AmountTier .maliciousOverdraft 6_000_000 false false = .relativelyLarge) := by
  refine ⟨?_, rfl, by decide⟩
  unfold maliciousOverdraftFromStatementFen itemizedToStatementTotal maliciousOverdraftPrincipalExclFeesFen
  dsimp only
  omega

/-- 定理 13（第 10 条恶意透支还款宽缓全称充要定理与无掩盖边界见证）：
完整刻画可以不起诉、可以免予刑事处罚与不适用第 10 条宽缓的充要条件，并锁死：
1. 既往因信用卡诈骗受处罚 1 次（仍适用）vs 2 次（依第 99 条“两次以上”排除）的 ±1 边界；
2. 仅限“数额较大”档，“数额巨大”档即便提起公诉前全额归还亦不适用第 10 条宽缓。 -/
theorem art10_leniency_complete_iff
    (tier : Art196AmountTier) (stage : Art10ProceduralStage)
    (repaid minor : Bool) (prior : Nat) :
    (art10MaliciousOverdraftLeniency tier stage repaid minor prior = .mayNonProsecute ↔
      tier = .relativelyLarge ∧ stage = .beforePublicProsecution ∧
      (repaid = true ∨ minor = true) ∧ prior < 2) ∧
    (art10MaliciousOverdraftLeniency tier stage repaid minor prior = .mayExemptCriminalPenalty ↔
      tier = .relativelyLarge ∧ stage = .beforeFirstInstanceJudgment ∧
      (repaid = true ∨ minor = true) ∧ prior < 2) ∧
    (art10MaliciousOverdraftLeniency .relativelyLarge .beforePublicProsecution true false 1 = .mayNonProsecute ∧
     art10MaliciousOverdraftLeniency .relativelyLarge .beforePublicProsecution true false 2 = .notEligible ∧
     art10MaliciousOverdraftLeniency .relativelyLarge .beforeFirstInstanceJudgment true false 1 = .mayExemptCriminalPenalty ∧
     art10MaliciousOverdraftLeniency .relativelyLarge .afterFirstInstanceJudgment true true 0 = .notEligible ∧
     art10MaliciousOverdraftLeniency .huge .beforePublicProsecution true true 0 = .notEligible) := by
  refine ⟨?_, ?_, by decide⟩
  · unfold art10MaliciousOverdraftLeniency
    cases tier <;> cases stage <;> cases repaid <;> cases minor <;>
      (by_cases hp : 2 ≤ prior <;> simp [hp] <;> try omega)
  · unfold art10MaliciousOverdraftLeniency
    cases tier <;> cases stage <;> cases repaid <;> cases minor <;>
      (by_cases hp : 2 ≤ prior <;> simp [hp] <;> try omega)

/-- 定理 14（恶意透支端到端全链路充要见证）：
将分项账目本金核算、公历三个月超期、30 日催收间隔、三层非法占有目的、第 11 条变相放贷排除与第 10 条宽缓串接验证，
证明推定通道激活但综合认定未查明时绝不入罪，全部要件齐备时准确入罪且符合第 10 条起诉前全额归还不起诉条件。 -/
theorem maliciousOverdraft_end_to_end_pipeline_concrete :
    let col : CollectionRecord :=
      ⟨.established, .established, .established, ⟨2023, 10, 31⟩, ⟨2023, 11, 30⟩, ⟨2024, 3, 1⟩⟩
    let led : OverdraftLedgerItemized := ⟨5_500_000, 500_000, 900_000, 100_000, 200_000, 50_000⟩
    let evUndet : IllegalPossessionEvidence :=
      ⟨true, [.abscondOrChangeContactEvadeCollection], .negated, .undetermined⟩
    let evEst : IllegalPossessionEvidence :=
      ⟨true, [.abscondOrChangeContactEvadeCollection], .negated, .established⟩
    (assessIllegalPossessionIntent evUndet).presumptionChannelActive = .established ∧
    art196MaliciousOverdraftConvictionGate evUndet col .negated led = .undetermined ∧
    art196MaliciousOverdraftConvictionGate evEst col .negated led = .established ∧
    art196MaliciousOverdraftConvictionGate evEst col .established led = .negated ∧
    art196AmountTier .maliciousOverdraft (maliciousOverdraftPrincipalExclFeesFen led) false false =
      .relativelyLarge ∧
    art10MaliciousOverdraftLeniency .relativelyLarge .beforePublicProsecution true false 0 =
      .mayNonProsecute := by
  decide

/-! ## 四、第 193、198、224 条：贷款诈骗罪、保险诈骗罪与合同诈骗罪 -/

/-- 第 193 条贷款诈骗罪五项明列情形。 -/
@[legal_model, legal_non_action] inductive Art193LoanFraudMethod where
  /-- 第（一）项：编造引进资金、项目等虚假理由。 -/
  | fabricateFundingOrProjectReason
  /-- 第（二）项：使用虚假的经济合同。 -/
  | useFalseEconomicContract
  /-- 第（三）项：使用虚假的证明文件。 -/
  | useFalseCertificationDoc
  /-- 第（四）项：使用虚假的产权证明作担保或者超出抵押物价值重复担保。 -/
  | falseTitleOrOverMortgagedGuarantee
  /-- 第（五）项：以其他方法诈骗贷款。 -/
  | otherLoanFraudMethod
  deriving DecidableEq, Repr

/-- 第 198 条第 1 款保险诈骗罪五项明列行为。 -/
@[legal_model, legal_non_action] inductive Art198InsuranceFraudMethod where
  /-- 第（一）项：投保人故意虚构保险标的，骗取保险金。 -/
  | fabricateInsuredSubject
  /-- 第（二）项：投保人、被保险人或者受益人对发生的保险事故编造虚假的原因或者夸大损失的程度，骗取保险金。 -/
  | fabricateCauseOrExaggerateLoss
  /-- 第（三）项：投保人、被保险人或者受益人编造未曾发生的保险事故，骗取保险金。 -/
  | fabricateNonExistentAccident
  /-- 第（四）项：投保人、被保险人故意造成财产损失的保险事故，骗取保险金。 -/
  | intentionallyCausePropertyLoss
  /-- 第（五）项：投保人、受益人故意造成被保险人死亡、伤残或者疾病，骗取保险金。 -/
  | intentionallyCauseDeathInjuryOrIllness
  deriving DecidableEq, Repr

/-- 第 198 条第 1 款明列的三类保险参与人主体身份。 -/
@[legal_model, legal_non_action] inductive Art198InsuranceRole where
  /-- 投保人。 -/
  | policyholder
  /-- 被保险人。 -/
  | insured
  /-- 受益人。 -/
  | beneficiary
  deriving DecidableEq, Repr

/-- 第 198 条第 4 款明列的三类以保险诈骗共犯论处的中介/专业人员身份。 -/
@[legal_model, legal_non_action] inductive Art198SpecialistRole where
  /-- 保险事故的鉴定人。 -/
  | accidentAppraiser
  /-- 保险事故的证明人。 -/
  | certifier
  /-- 保险事故的财产评估人。 -/
  | propertyValuer
  deriving DecidableEq, Repr

/-- 第 224 条合同诈骗罪五项明列情形。 -/
@[legal_model, legal_non_action] inductive Art224ContractFraudMethod where
  /-- 第（一）项：以虚构的单位或者冒用他人名义签订合同。 -/
  | fictitiousEntityOrImpersonatedName
  /-- 第（二）项：以伪造、变造、作废的票据或者其他虚假的产权证明作担保。 -/
  | forgedBillOrFalseTitleGuarantee
  /-- 第（三）项：没有实际履行能力，以先履行小额合同或者部分履行合同的方法，诱骗对方当事人继续签订和履行合同。 -/
  | baitBySmallOrPartialPerformance
  /-- 第（四）项：收受对方当事人给付的货物、货款、预付款或者担保财产后逃匿。 -/
  | abscondAfterReceivingProperty
  /-- 第（五）项：以其他方法骗取对方当事人财物。 -/
  | otherContractFraudMethod
  deriving DecidableEq, Repr

/-- 依法定数额档次与情节标志合成有效量刑档次（未达数额较大时情节标志不跳级入罪）。 -/
@[legal_model] def effectiveFraudGrade (g : FraudAmountGrade)
    (otherSerious otherEspeciallySerious : Bool) : FraudAmountGrade :=
  match g with
  | .belowRelativelyLarge => .belowRelativelyLarge
  | .relativelyLarge =>
      if otherEspeciallySerious then .especiallyHuge
      else if otherSerious then .huge
      else .relativelyLarge
  | .huge =>
      if otherEspeciallySerious then .especiallyHuge else .huge
  | .especiallyHuge => .especiallyHuge

/-- 第 193 条贷款诈骗罪法定刑区间（严格依条文原文，不虚构未核验货币门槛）。 -/
@[legal_model] def art193Penalty (g : FraudAmountGrade)
    (otherSerious otherEspeciallySerious : Bool) : Option (CustodialRange × FineRangeFen) :=
  match effectiveFraudGrade g otherSerious otherEspeciallySerious with
  | .belowRelativelyLarge => none
  | .relativelyLarge =>
      some (⟨0, some 60, true, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, false, false⟩)
  | .huge =>
      some (⟨60, some 120, false, false⟩, ⟨some 5_000_000, some 50_000_000, false, false, false, false⟩)
  | .especiallyHuge =>
      some (⟨120, none, false, true⟩, ⟨some 5_000_000, some 50_000_000, false, false, true, false⟩)

/-- 第 198 条第 1 款五项行为的法定主体角色匹配（忠实刻画第(1)项仅限投保人、第(4)项无受益人、第(5)项无被保险人）。 -/
@[legal_model] def art198SubjectMatchesMethod :
    Art198InsuranceFraudMethod → Art198InsuranceRole → Bool
  | .fabricateInsuredSubject, .policyholder => true
  | .fabricateInsuredSubject, .insured => false
  | .fabricateInsuredSubject, .beneficiary => false
  | .fabricateCauseOrExaggerateLoss, _ => true
  | .fabricateNonExistentAccident, _ => true
  | .intentionallyCausePropertyLoss, .policyholder => true
  | .intentionallyCausePropertyLoss, .insured => true
  | .intentionallyCausePropertyLoss, .beneficiary => false
  | .intentionallyCauseDeathInjuryOrIllness, .policyholder => true
  | .intentionallyCauseDeathInjuryOrIllness, .insured => false
  | .intentionallyCauseDeathInjuryOrIllness, .beneficiary => true

/-- 第 198 条第 2 款强制数罪并罚判定：仅第（四）项（故意造成财产损失事故）与第（五）项（故意造成死亡伤残疾病），
在同时构成其他犯罪（如放火罪、故意杀人罪等）时，法定依照数罪并罚处罚。 -/
@[legal_model] def art198Para2CumulativePunishment (m : Art198InsuranceFraudMethod)
    (alsoConstitutesOtherCrime : FactStatus) : FactStatus :=
  match m with
  | .intentionallyCausePropertyLoss
  | .intentionallyCauseDeathInjuryOrIllness => alsoConstitutesOtherCrime
  | .fabricateInsuredSubject
  | .fabricateCauseOrExaggerateLoss
  | .fabricateNonExistentAccident => .negated

/-- 第 198 条第 4 款鉴定人、证明人、财产评估人共犯门控：
三类身份之一 + 故意提供虚假证明文件 + 为他人诈骗提供条件 → 以保险诈骗的共犯论处。 -/
@[legal_model] def art198Para4AccompliceLiability (role : Option Art198SpecialistRole)
    (intentionallyProvidedFalseCert facilitatedOthersFraud : FactStatus) : FactStatus :=
  let roleStatus : FactStatus :=
    match role with
    | none => .undetermined
    | some _ => .established
  FactStatus.all [roleStatus, intentionallyProvidedFalseCert, facilitatedOthersFraud]

/-- 第 198 条第 1 款自然人犯保险诈骗罪三档法定刑（注意第三档原文仅“处十年以上有期徒刑”，并无无期徒刑，
罚金为 1–10 万 / 2–20 万 / 2–20 万或没收财产！）。 -/
@[legal_model] def art198IndividualPenalty (g : FraudAmountGrade)
    (otherSerious otherEspeciallySerious : Bool) : Option (CustodialRange × FineRangeFen) :=
  match effectiveFraudGrade g otherSerious otherEspeciallySerious with
  | .belowRelativelyLarge => none
  | .relativelyLarge =>
      some (⟨0, some 60, true, false⟩, ⟨some 1_000_000, some 10_000_000, false, false, false, false⟩)
  | .huge =>
      some (⟨60, some 120, false, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, false, false⟩)
  | .especiallyHuge =>
      some (⟨120, none, false, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, true, false⟩)

/-- 第 198 条第 3 款单位犯保险诈骗罪时对直接负责的主管人员和其他直接责任人员的法定刑：
仅规定自由刑（5 年以下 / 5–10 年 / 10 年以上有期徒刑），未对自然人责任人员规定罚金或没收财产（仅对单位判处罚金），
且亦无无期徒刑。 -/
@[legal_model] def art198UnitResponsiblePenalty (g : FraudAmountGrade)
    (otherSerious otherEspeciallySerious : Bool) : Option (CustodialRange × FineRangeFen) :=
  match effectiveFraudGrade g otherSerious otherEspeciallySerious with
  | .belowRelativelyLarge => none
  | .relativelyLarge =>
      some (⟨0, some 60, true, false⟩, ⟨none, none, false, false, false, true⟩)
  | .huge =>
      some (⟨60, some 120, false, false⟩, ⟨none, none, false, false, false, true⟩)
  | .especiallyHuge =>
      some (⟨120, none, false, false⟩, ⟨none, none, false, false, false, true⟩)

/-- 第 224 条合同诈骗罪三档法定刑：第一档 3 年以下（可单处罚金），第二档 3–10 年，第三档 10 年以上或无期，
罚金未规定定额上下限。 -/
@[legal_model] def art224Penalty (g : FraudAmountGrade)
    (otherSerious otherEspeciallySerious : Bool) : Option (CustodialRange × FineRangeFen) :=
  match effectiveFraudGrade g otherSerious otherEspeciallySerious with
  | .belowRelativelyLarge => none
  | .relativelyLarge =>
      some (⟨0, some 36, true, false⟩, ⟨none, none, true, false, false, false⟩)
  | .huge =>
      some (⟨36, some 120, false, false⟩, ⟨none, none, false, false, false, false⟩)
  | .especiallyHuge =>
      some (⟨120, none, false, true⟩, ⟨none, none, false, false, true, false⟩)

/-- 第 193 条贷款诈骗五项情形法源范围。 -/
@[legal_model] def art193MethodScope : LegalModel (List Art193LoanFraudMethod) :=
  ⟨{ source := sourceArt193p1
     methods := [.literal]
     conclusion := "刑法第 193 条列明五项诈骗银行或者其他金融机构贷款的行为方式。"
     scopeNote := "构成犯罪须同时具备‘以非法占有为目的’与‘数额较大’要件。" },
   [.fabricateFundingOrProjectReason, .useFalseEconomicContract, .useFalseCertificationDoc,
    .falseTitleOrOverMortgagedGuarantee, .otherLoanFraudMethod]⟩

/-- 第 193 条贷款诈骗五项情形原文映射。 -/
@[legal_model] def art193MethodMapping : LegalModel.EnumerationMapping art193MethodScope :=
  { entries :=
      [("编造引进资金、项目等虚假理由", [.fabricateFundingOrProjectReason]),
       ("使用虚假的经济合同的", [.useFalseEconomicContract]),
       ("使用虚假的证明文件的", [.useFalseCertificationDoc]),
       ("超出抵押物价值重复担保的", [.falseTitleOrOverMortgagedGuarantee]),
       ("以其他方法诈骗贷款的", [.otherLoanFraudMethod])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 198 条第 1 款保险诈骗五项情形法源范围。 -/
@[legal_model] def art198MethodScope : LegalModel (List Art198InsuranceFraudMethod) :=
  ⟨{ source := sourceArt198p1
     methods := [.literal]
     conclusion := "刑法第 198 条第 1 款列明五项保险诈骗行为，各款项对投保人、被保险人、受益人的主体限定存在显式差异。"
     scopeNote := "第 198 条第 1 款第三档最高法定刑为十年以上有期徒刑，字面不含无期徒刑。" },
   [.fabricateInsuredSubject, .fabricateCauseOrExaggerateLoss, .fabricateNonExistentAccident,
    .intentionallyCausePropertyLoss, .intentionallyCauseDeathInjuryOrIllness]⟩

/-- 第 198 条第 1 款五项行为原文映射。 -/
@[legal_model] def art198MethodMapping : LegalModel.EnumerationMapping art198MethodScope :=
  { entries :=
      [("故意虚构保险标的", [.fabricateInsuredSubject]),
       ("夸大损失的程度", [.fabricateCauseOrExaggerateLoss]),
       ("编造未曾发生的保险事故", [.fabricateNonExistentAccident]),
       ("故意造成财产损失的保险事故", [.intentionallyCausePropertyLoss]),
       ("故意造成被保险人死亡", [.intentionallyCauseDeathInjuryOrIllness])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 198 条第 4 款三类专业共犯角色法源范围。 -/
@[legal_model] def art198SpecialistScope : LegalModel (List Art198SpecialistRole) :=
  ⟨{ source := sourceArt198p4
     methods := [.literal]
     conclusion := "刑法第 198 条第 4 款明列保险事故的鉴定人、证明人、财产评估人三类专业主体。"
     scopeNote := "须同时满足故意提供虚假证明文件及为他人诈骗提供条件。" },
   [.accidentAppraiser, .certifier, .propertyValuer]⟩

/-- 第 198 条第 4 款三类专业主体原文映射。 -/
@[legal_model] def art198SpecialistMapping : LegalModel.EnumerationMapping art198SpecialistScope :=
  { entries :=
      [("鉴定人", [.accidentAppraiser]),
       ("证明人", [.certifier]),
       ("财产评估人", [.propertyValuer])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 224 条合同诈骗五项情形法源范围。 -/
@[legal_model] def art224MethodScope : LegalModel (List Art224ContractFraudMethod) :=
  ⟨{ source := sourceArt224p1
     methods := [.literal]
     conclusion := "刑法第 224 条列明在签订、履行合同过程中骗取对方当事人财物的五项情形。"
     scopeNote := "仅建模法定刑结构与五项行为类型，不编造未核验的货币立案标准。" },
   [.fictitiousEntityOrImpersonatedName, .forgedBillOrFalseTitleGuarantee,
    .baitBySmallOrPartialPerformance, .abscondAfterReceivingProperty, .otherContractFraudMethod]⟩

/-- 第 224 条合同诈骗五项情形原文映射。 -/
@[legal_model] def art224MethodMapping : LegalModel.EnumerationMapping art224MethodScope :=
  { entries :=
      [("冒用他人名义签订合同", [.fictitiousEntityOrImpersonatedName]),
       ("作废的票据", [.forgedBillOrFalseTitleGuarantee]),
       ("先履行小额合同", [.baitBySmallOrPartialPerformance]),
       ("担保财产后逃匿的", [.abscondAfterReceivingProperty]),
       ("以其他方法骗取对方当事人财物", [.otherContractFraudMethod])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 法定三档数额结果法源范围（第 193、198、200、224 条通用）。 -/
@[legal_model] def fraudAmountGradeScope : LegalModel (List FraudAmountGrade) :=
  ⟨{ source := sourceArt193p1
     methods := [.literal]
     conclusion := "刑法第 193、198、200、224 条将涉案数额划分为数额较大、数额巨大、数额特别巨大三档。"
     scopeNote := "未达入罪门槛的阴性状态 `.belowRelativelyLarge` 作为辅助边界构造子。" },
   [.relativelyLarge, .huge, .especiallyHuge]⟩

/-- 法定三档数额结果原文映射。 -/
@[legal_model] def fraudAmountGradeMapping :
    LegalModel.EnumerationMapping fraudAmountGradeScope :=
  { entries :=
      [("数额较大", [.relativelyLarge]),
       ("数额巨大", [.huge]),
       ("数额特别巨大", [.especiallyHuge])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 198 条第 1 款三类保险参与人身份法源范围。 -/
@[legal_model] def art198InsuranceRoleScope : LegalModel (List Art198InsuranceRole) :=
  ⟨{ source := sourceArt198p1
     methods := [.literal]
     conclusion := "刑法第 198 条第 1 款列明投保人、被保险人与受益人三类保险参与人主体。"
     scopeNote := "五项具体行为各自限定的主体子集不同。" },
   [.policyholder, .insured, .beneficiary]⟩

/-- 第 198 条第 1 款三类保险参与人身份原文映射。 -/
@[legal_model] def art198InsuranceRoleMapping :
    LegalModel.EnumerationMapping art198InsuranceRoleScope :=
  { entries :=
      [("投保人", [.policyholder]),
       ("被保险人", [.insured]),
       ("受益人", [.beneficiary])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 198 条第 1、2、3、4 款核心规则模型绑定。 -/
@[legal_model] def art198RulesBinding :
    LegalModel ((Art198InsuranceFraudMethod → Art198InsuranceRole → Bool) ×
      (Art198InsuranceFraudMethod → FactStatus → FactStatus) ×
      (Option Art198SpecialistRole → FactStatus → FactStatus → FactStatus) ×
      (FraudAmountGrade → Bool → Bool → Option (CustodialRange × FineRangeFen)) ×
      (FraudAmountGrade → Bool → Bool → Option (CustodialRange × FineRangeFen))) :=
  ⟨{ source := sourceArt198p2
     methods := [.literal, .systematic]
     conclusion := "第 198 条同时确立了五项行为的主体角色非对称、第 4/5 项同时构成他罪强制数罪并罚、第 4 款三类专业主体共犯规则及第 1 款与第 3 款单位/自然人财产刑落差。"
     scopeNote := "第 198 条第 1 款与第 3 款第三档均无无期徒刑，与第 193、196、224 条形成对比。"
     supporting :=
       [⟨sourceArt198p1, .relatedProvision, "第 198 条第 1 款五项行为、主体限定及自然人三档法定刑。"⟩,
        ⟨sourceArt198p3, .relatedProvision, "第 198 条第 3 款单位犯保险诈骗罪的刑罚结构（无自然人罚金）。"⟩,
        ⟨sourceArt198p4, .relatedProvision, "第 198 条第 4 款鉴定人、证明人、财产评估人共犯规则。"⟩]
     externalFacts := ["数额档次、是否存在其他严重/特别严重情节、是否同时构成放火或杀人等他罪及中介人员故意。"] },
   (art198SubjectMatchesMethod, art198Para2CumulativePunishment, art198Para4AccompliceLiability,
    art198IndividualPenalty, art198UnitResponsiblePenalty)⟩

/-- 第 193 条与第 224 条三档法定刑模型绑定。 -/
@[legal_model] def art193And224PenaltiesBinding :
    LegalModel ((FraudAmountGrade → Bool → Bool → FraudAmountGrade) ×
      (FraudAmountGrade → Bool → Bool → Option (CustodialRange × FineRangeFen)) ×
      (FraudAmountGrade → Bool → Bool → Option (CustodialRange × FineRangeFen))) :=
  ⟨{ source := sourceArt193p1
     methods := [.literal, .systematic]
     conclusion := "第 193 条与第 224 条均采三档递进法定刑，但第 193 条第一档最高 5 年且并处 2–20 万元定额罚金，第 224 条第一档最高 3 年且可单处无定额上限罚金。"
     scopeNote := "未引入未核验的货币立案标准；数额档次作为类型化输入。"
     supporting := [⟨sourceArt224p1, .relatedProvision, "刑法第 224 条合同诈骗罪三档法定刑。"⟩]
     externalFacts := ["诈骗数额所处法定档次及是否存在其他严重/特别严重情节。"] },
   (effectiveFraudGrade, art193Penalty, art224Penalty)⟩

/-- 定理 15（第 198 条第 1 款五项法定主体角色非对称全称定理）：
投保人覆盖全部五项；被保险人不覆盖第（一）项与第（五）项；受益人不覆盖第（一）项与第（四）项。 -/
theorem art198_subject_role_asymmetry_iff (m : Art198InsuranceFraudMethod) (r : Art198InsuranceRole) :
    (art198SubjectMatchesMethod m .policyholder = true) ∧
    (art198SubjectMatchesMethod m .insured = true ↔
      m = .fabricateCauseOrExaggerateLoss ∨ m = .fabricateNonExistentAccident ∨
      m = .intentionallyCausePropertyLoss) ∧
    (art198SubjectMatchesMethod m .beneficiary = true ↔
      m = .fabricateCauseOrExaggerateLoss ∨ m = .fabricateNonExistentAccident ∨
      m = .intentionallyCauseDeathInjuryOrIllness) ∧
    (art198SubjectMatchesMethod .fabricateInsuredSubject r = true ↔ r = .policyholder) := by
  cases m <;> cases r <;> decide

/-- 定理 16（第 198 条第 2 款强制数罪并罚全称充要定理）：
法定强制数罪并罚仅适用于第（四）项（故意造成财产损失）与第（五）项（故意造成死亡伤残疾病）且同时构成他罪已查明；
对第（一）至（三）项恒返回 `.negated`，对他罪事实未查明时保留 `.undetermined`。 -/
theorem art198_para2_cumulative_punishment_iff (m : Art198InsuranceFraudMethod)
    (other : FactStatus) :
    (art198Para2CumulativePunishment m other = .established ↔
      (m = .intentionallyCausePropertyLoss ∨ m = .intentionallyCauseDeathInjuryOrIllness) ∧
      other = .established) ∧
    (art198Para2CumulativePunishment m other = .undetermined ↔
      (m = .intentionallyCausePropertyLoss ∨ m = .intentionallyCauseDeathInjuryOrIllness) ∧
      other = .undetermined) ∧
    ((m = .fabricateInsuredSubject ∨ m = .fabricateCauseOrExaggerateLoss ∨
      m = .fabricateNonExistentAccident) →
      art198Para2CumulativePunishment m other = .negated) := by
  cases m <;> cases other <;> decide

/-- 定理 17（第 198 条第 4 款专业主体共犯全称充要定理）：
以保险诈骗共犯论处当且仅当行为人属鉴定人/证明人/财产评估人之一、故意提供虚假证明文件且为他人诈骗提供条件均已查明；
身份未知（`none`）或任一主观/客观要件缺证时绝不静默定罪或否定（非另一方已否定时保持 `.undetermined`）。 -/
theorem art198_para4_specialist_accomplice_iff (role : Option Art198SpecialistRole)
    (falsity fac : FactStatus) :
    (art198Para4AccompliceLiability role falsity fac = .established ↔
      role.isSome = true ∧ falsity = .established ∧ fac = .established) ∧
    (art198Para4AccompliceLiability none .established .established = .undetermined) ∧
    (art198Para4AccompliceLiability (some .accidentAppraiser) .negated .established = .negated) ∧
    (art198Para4AccompliceLiability (some .certifier) .established .undetermined = .undetermined) ∧
    (art198Para4AccompliceLiability (some .propertyValuer) .established .established = .established) := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  cases role with
  | none => cases falsity <;> cases fac <;> decide
  | some r => cases r <;> cases falsity <;> cases fac <;> decide

/-- 定理 18（第 198 条第 1 款自然人 vs 第 3 款单位责任人员法定刑无掩盖非对称全称定理）：
1. 第 198 条第 1 款与第 3 款在全部档次下均不包含无期徒刑（`includesLife = false`），与第 193、196、224 条第三档含无期徒刑形成对照；
2. 对任何已入罪档次（`g ≠ .belowRelativelyLarge`），第 198 条第 1 款自然人必附带定额罚金或没收财产（`noIndividualPropertyPenalty = false`），
   而第 198 条第 3 款单位直接责任人员条文字面完全未规定自然人罚金或没收财产（`noIndividualPropertyPenalty = true`）。 -/
theorem art198_unit_vs_individual_penalty_asymmetry (g : FraudAmountGrade) (s es : Bool) :
    (∀ cr fr, art198IndividualPenalty g s es = some (cr, fr) →
      cr.includesLife = false ∧ fr.noIndividualPropertyPenalty = false) ∧
    (∀ cr fr, art198UnitResponsiblePenalty g s es = some (cr, fr) →
      cr.includesLife = false ∧ fr.noIndividualPropertyPenalty = true ∧
      fr.minFen? = none ∧ fr.maxFen? = none) ∧
    (g ≠ .belowRelativelyLarge →
      (art198IndividualPenalty g s es).isSome = true ∧
      (art198UnitResponsiblePenalty g s es).isSome = true) := by
  refine ⟨?_, ?_, ?_⟩
  · intro cr fr h
    cases g <;> cases s <;> cases es <;>
      simp [art198IndividualPenalty, effectiveFraudGrade] at h
    all_goals rcases h with ⟨rfl, rfl⟩; decide
  · intro cr fr h
    cases g <;> cases s <;> cases es <;>
      simp [art198UnitResponsiblePenalty, effectiveFraudGrade] at h
    all_goals rcases h with ⟨rfl, rfl⟩; decide
  · cases g <;> cases s <;> cases es <;> decide

/-- 定理 19（第 193 条贷款诈骗与第 224 条合同诈骗法定刑全称对比定理）：
1. 未达“数额较大”时，两罪无论情节标志为何均返回 `none`；
2. 在第一档（数额较大且无升档情节）下，第 193 条最高自由刑 60 个月且强制并处 2–20 万元定额罚金，
   第 224 条最高自由刑 36 个月（严格低于第 193 条）且允许单处罚金、无定额上下限；
3. 在第三档下，两罪均包含无期徒刑与可选择没收财产。 -/
theorem art193_art224_statutory_penalty_comparison (g : FraudAmountGrade) (s es : Bool) :
    (art193Penalty .belowRelativelyLarge s es = none ∧
     art224Penalty .belowRelativelyLarge s es = none) ∧
    (art193Penalty .relativelyLarge false false =
      some (⟨0, some 60, true, false⟩, ⟨some 2_000_000, some 20_000_000, false, false, false, false⟩) ∧
     art224Penalty .relativelyLarge false false =
      some (⟨0, some 36, true, false⟩, ⟨none, none, true, false, false, false⟩)) ∧
    (art193Penalty .huge false false =
      some (⟨60, some 120, false, false⟩, ⟨some 5_000_000, some 50_000_000, false, false, false, false⟩) ∧
     art224Penalty .huge false false =
      some (⟨36, some 120, false, false⟩, ⟨none, none, false, false, false, false⟩)) ∧
    (art193Penalty .especiallyHuge s es =
      some (⟨120, none, false, true⟩, ⟨some 5_000_000, some 50_000_000, false, false, true, false⟩) ∧
     art224Penalty .especiallyHuge s es =
      some (⟨120, none, false, true⟩, ⟨none, none, false, false, true, false⟩)) ∧
    (g ≠ .belowRelativelyLarge →
      (art193Penalty g s es).isSome = true ∧ (art224Penalty g s es).isSome = true) := by
  cases g <;> cases s <;> cases es <;> decide

/-- 定理 19b（第 224 条合同诈骗罪全称法定刑特征定理）：
对任意数额档次 `g` 及严重/特别严重情节标志 `s`、`es`，完整刻画第 224 条三档自由刑月数（36 月 / 36–120 月 / 120 月以上或无期）
与无定额上下限罚金结构（仅第一档允许单处罚金、仅第三档允许没收财产）。 -/
theorem art224_contract_fraud_penalty_iff (g : FraudAmountGrade) (s es : Bool) :
    (art224Penalty g s es = none ↔ g = .belowRelativelyLarge) ∧
    (∀ cr fr, art224Penalty g s es = some (cr, fr) →
      fr.minFen? = none ∧ fr.maxFen? = none ∧ fr.noIndividualPropertyPenalty = false ∧
      (fr.optionalStandalone = true ↔ effectiveFraudGrade g s es = .relativelyLarge) ∧
      (fr.allowsConfiscation = true ↔ effectiveFraudGrade g s es = .especiallyHuge) ∧
      (cr.includesLife = true ↔ effectiveFraudGrade g s es = .especiallyHuge)) := by
  refine ⟨?_, ?_⟩
  · cases g <;> cases s <;> cases es <;> decide
  · intro cr fr h
    cases g <;> cases s <;> cases es <;>
      simp [art224Penalty, effectiveFraudGrade] at h
    all_goals rcases h with ⟨rfl, rfl⟩; decide

/-! ## 五、第 224 条之一：组织、领导传销活动罪（仅限组织者、领导者，无未核验数字门槛） -/

/-- 第 224 条之一行为人在传销活动中的身份角色。 -/
@[legal_model, legal_non_action] inductive PyramidRole where
  /-- 组织、领导者（第 224 条之一法定处罚主体）。 -/
  | organizerOrLeader
  /-- 一般参加者（非组织、领导者，不构成第 224 条之一之罪）。 -/
  | ordinaryParticipant
  deriving DecidableEq, Repr

attribute [legal_auxiliary "一般参加者不在第 224 条之一‘组织、领导’法定主体范围内，用于主体越界否定边界"]
  PyramidRole.ordinaryParticipant

/-- 第 224 条之一六项法定构成要件与情节记录（不引入未核验层级/人数数值）。 -/
@[legal_model] structure Art224_1Record where
  /-- 行为人身份（`none` 表示尚未查明是否属组织、领导者）。 -/
  actorRole : Option PyramidRole
  /-- 以推销商品、提供服务等经营活动为名。 -/
  underGuiseOfSalesOrService : FactStatus
  /-- 要求参加者以缴纳费用或者购买商品、服务等方式获得加入资格（入门费要件）。 -/
  requiresEntryFeeOrPurchase : FactStatus
  /-- 按照一定顺序组成层级（层级要件）。 -/
  orderedHierarchy : FactStatus
  /-- 直接或者间接以发展人员的数量作为计酬或者返利依据（人头计酬要件）。 -/
  remunerationBasedOnRecruitCount : FactStatus
  /-- 引诱、胁迫参加者继续发展他人参加。 -/
  inducesOrCoercesRecruitment : FactStatus
  /-- 骗取财物，扰乱经济社会秩序。 -/
  defraudsPropertyAndDisruptsOrder : FactStatus
  /-- 是否属于“情节严重”。 -/
  seriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第 224 条之一量刑结果（严格保留三值认识诚实性：基本构成已成立但情节严重未查明时不塌陷为基本档）。 -/
@[legal_model, legal_non_action] inductive Art224_1Outcome where
  /-- 不构成组织、领导传销活动罪。 -/
  | notEstablished
  /-- 构成要件尚未全部查明（存在 `.undetermined`）。 -/
  | elementsUndetermined
  /-- 基本构成已成立，但“情节严重”尚未查明（拒绝将 `.undetermined` 静默塌陷为第一档）。 -/
  | establishedSeriousnessUndetermined
  /-- 第一档：五年以下有期徒刑或者拘役，并处罚金。 -/
  | basicUpTo5YearsWithFine
  /-- 第二档（情节严重）：五年以上有期徒刑，并处罚金。 -/
  | seriousOver5YearsWithFine
  deriving DecidableEq, Repr

attribute [legal_auxiliary "未构罪或待定状态均属阴性/认识保留输出"]
  Art224_1Outcome.notEstablished
attribute [legal_auxiliary "未构罪或待定状态均属阴性/认识保留输出"]
  Art224_1Outcome.elementsUndetermined
attribute [legal_auxiliary "情节严重未查明时的三值认识保留输出"]
  Art224_1Outcome.establishedSeriousnessUndetermined

/-- 第 224 条之一基本构成要件判定（组织/领导者身份 + 六项法定行为特征）。 -/
@[legal_model] def art224_1BaseElementsEstablished (r : Art224_1Record) : FactStatus :=
  let roleStatus : FactStatus :=
    match r.actorRole with
    | none => .undetermined
    | some .organizerOrLeader => .established
    | some .ordinaryParticipant => .negated
  FactStatus.all
    [roleStatus, r.underGuiseOfSalesOrService, r.requiresEntryFeeOrPurchase,
     r.orderedHierarchy, r.remunerationBasedOnRecruitCount,
     r.inducesOrCoercesRecruitment, r.defraudsPropertyAndDisruptsOrder]

/-- 第 224 条之一量刑分档函数。 -/
@[legal_model] def art224_1Evaluate (r : Art224_1Record) : Art224_1Outcome :=
  match art224_1BaseElementsEstablished r with
  | .negated => .notEstablished
  | .undetermined => .elementsUndetermined
  | .established =>
      match r.seriousCircumstances with
      | .established => .seriousOver5YearsWithFine
      | .negated => .basicUpTo5YearsWithFine
      | .undetermined => .establishedSeriousnessUndetermined

/-- 第 224 条之一两档对应法定刑区间（两档均强制并处罚金，第二档无无期徒刑）。 -/
@[legal_model] def art224_1PenaltyRange : Art224_1Outcome → Option (CustodialRange × FineRangeFen)
  | .basicUpTo5YearsWithFine =>
      some (⟨0, some 60, true, false⟩, ⟨none, none, false, false, false, false⟩)
  | .seriousOver5YearsWithFine =>
      some (⟨60, none, false, false⟩, ⟨none, none, false, false, false, false⟩)
  | .notEstablished | .elementsUndetermined | .establishedSeriousnessUndetermined => none

/-- 第 224 条之一法定主体角色法源范围。 -/
@[legal_model] def pyramidRoleScope : LegalModel (List PyramidRole) :=
  ⟨{ source := sourceArt224_1p1
     methods := [.literal]
     conclusion := "刑法第 224 条之一仅处罚传销活动的组织者、领导者，一般参加者不在本条处罚主体范围内。"
     scopeNote := "层级与人数门槛的规范性文件（非正式法释司法解释）未纳入本模型，所有构成要件以条文原文明列特征建模。" },
   [.organizerOrLeader]⟩

/-- 第 224 条之一组织、领导主体原文映射。 -/
@[legal_model] def pyramidRoleMapping : LegalModel.EnumerationMapping pyramidRoleScope :=
  { entries := [("组织、领导", [.organizerOrLeader])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 224 条之一两档有期徒刑法定刑输出法源范围。 -/
@[legal_model] def art224_1OutcomeScope : LegalModel (List Art224_1Outcome) :=
  ⟨{ source := sourceArt224_1p1
     methods := [.literal]
     conclusion := "刑法第 224 条之一设五年以下有期徒刑或者拘役并处罚金、以及情节严重五年以上有期徒刑并处罚金两档。"
     scopeNote := "未构罪与认识待定状态均标记为辅助构造子。" },
   [.basicUpTo5YearsWithFine, .seriousOver5YearsWithFine]⟩

/-- 第 224 条之一两档法定刑输出原文映射。 -/
@[legal_model] def art224_1OutcomeMapping :
    LegalModel.EnumerationMapping art224_1OutcomeScope :=
  { entries :=
      [("五年以下有期徒刑", [.basicUpTo5YearsWithFine]),
       ("五年以上有期徒刑", [.seriousOver5YearsWithFine])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 224 条之一核心模型绑定。 -/
@[legal_model] def art224_1Binding :
    LegalModel ((Art224_1Record → FactStatus) × (Art224_1Record → Art224_1Outcome) ×
      (Art224_1Outcome → Option (CustodialRange × FineRangeFen))) :=
  ⟨{ source := sourceArt224_1p1
     methods := [.literal]
     conclusion := "组织、领导传销活动罪要求同时具备组织/领导者身份、经营活动伪装、入门费、层级、以发展人员数量计酬返利、引诱胁迫发展下线及骗取财物扰乱秩序要件；情节严重升入五年以上有期徒刑并处罚金。"
     scopeNote := "未查明情节严重状态时返回 `.establishedSeriousnessUndetermined`，绝不静默降归第一档。"
     externalFacts := ["行为人是否起组织领导作用、传销模式是否符合六项特征及是否达到情节严重。"] },
   (art224_1BaseElementsEstablished, art224_1Evaluate, art224_1PenaltyRange)⟩

/-- 定理 20（第 224 条之一基本构成要件全称充要定理与一般参加者恒否定定理）：
基本构成成立当且仅当行为人为组织/领导者且六项法定构成要件均已查明；
行为人为一般参加者时，无论其余六项要件及情节如何，基本构成恒为 `.negated`、评估结果恒为 `.notEstablished`。 -/
theorem art224_1_base_elements_iff (r : Art224_1Record) :
    (art224_1BaseElementsEstablished r = .established ↔
      r.actorRole = some .organizerOrLeader ∧
      r.underGuiseOfSalesOrService = .established ∧
      r.requiresEntryFeeOrPurchase = .established ∧
      r.orderedHierarchy = .established ∧
      r.remunerationBasedOnRecruitCount = .established ∧
      r.inducesOrCoercesRecruitment = .established ∧
      r.defraudsPropertyAndDisruptsOrder = .established) ∧
    (r.actorRole = some .ordinaryParticipant →
      art224_1BaseElementsEstablished r = .negated ∧ art224_1Evaluate r = .notEstablished) := by
  refine ⟨?_, ?_⟩
  · unfold art224_1BaseElementsEstablished
    simp only [FactStatus.all, FactStatus.and_eq_established_iff, and_true]
    cases hrole : r.actorRole with
    | none => simp
    | some role => cases role <;> simp
  · intro hpart
    have hneg : art224_1BaseElementsEstablished r = .negated := by
      unfold art224_1BaseElementsEstablished
      rw [hpart]
      cases r.underGuiseOfSalesOrService <;> cases r.requiresEntryFeeOrPurchase <;>
      cases r.orderedHierarchy <;> cases r.remunerationBasedOnRecruitCount <;>
      cases r.inducesOrCoercesRecruitment <;> cases r.defraudsPropertyAndDisruptsOrder <;>
      decide
    exact ⟨hneg, by simp [art224_1Evaluate, hneg]⟩

/-- 定理 21（第 224 条之一量刑分档与三值认识诚实性全称定理）：
严格证明基本档、情节严重档与情节严重未查明保留态的充要条件，并锁死两档法定刑区间及缺失入门费/人头计酬/组织者身份的否定与待定见证。 -/
theorem art224_1_penalty_band_and_epistemic_honesty (r : Art224_1Record) :
    (art224_1Evaluate r = .basicUpTo5YearsWithFine ↔
      art224_1BaseElementsEstablished r = .established ∧ r.seriousCircumstances = .negated) ∧
    (art224_1Evaluate r = .seriousOver5YearsWithFine ↔
      art224_1BaseElementsEstablished r = .established ∧ r.seriousCircumstances = .established) ∧
    (art224_1Evaluate r = .establishedSeriousnessUndetermined ↔
      art224_1BaseElementsEstablished r = .established ∧ r.seriousCircumstances = .undetermined) ∧
    (art224_1PenaltyRange .basicUpTo5YearsWithFine =
      some (⟨0, some 60, true, false⟩, ⟨none, none, false, false, false, false⟩) ∧
     art224_1PenaltyRange .seriousOver5YearsWithFine =
      some (⟨60, none, false, false⟩, ⟨none, none, false, false, false, false⟩) ∧
     art224_1PenaltyRange .establishedSeriousnessUndetermined = none ∧
     art224_1Evaluate ⟨some .organizerOrLeader, .established, .established, .established,
       .established, .established, .established, .undetermined⟩ = .establishedSeriousnessUndetermined ∧
     art224_1Evaluate ⟨none, .established, .established, .established,
       .established, .established, .established, .established⟩ = .elementsUndetermined ∧
     art224_1Evaluate ⟨some .organizerOrLeader, .established, .negated, .established,
       .established, .established, .established, .established⟩ = .notEstablished) := by
  refine ⟨?_, ?_, ?_, by decide⟩
  · unfold art224_1Evaluate
    cases art224_1BaseElementsEstablished r <;> cases r.seriousCircumstances <;> decide
  · unfold art224_1Evaluate
    cases art224_1BaseElementsEstablished r <;> cases r.seriousCircumstances <;> decide
  · unfold art224_1Evaluate
    cases art224_1BaseElementsEstablished r <;> cases r.seriousCircumstances <;> decide

/-! ## 六、第 200 条、第 231 条与第 30 条：单位金融诈骗与市场秩序犯罪非对称（无掩盖定理） -/

/-- 本模块涉及的第四节信用卡相关、第五节全部金融诈骗罪（第 192–198 条）与第八节合同/传销罪名。 -/
@[legal_model, legal_non_action] inductive FinancialAndMarketOffenceArticle where
  /-- 第 177 条：伪造、变造金融票证罪（含伪造信用卡，第 177 条第 2 款设单位犯罪）。 -/
  | art177ForgeCards
  /-- 第 177 条之一：妨害信用卡管理罪 / 窃取、收买、非法提供信用卡信息罪（无单位犯罪条款）。 -/
  | art177_1CardManagement
  /-- 第 192 条：集资诈骗罪（2024 文本由第 192 条第 2 款自身设单位犯罪，不再列于第 200 条）。 -/
  | art192FundraisingFraud
  /-- 第 193 条：贷款诈骗罪（无单位犯罪条款）。 -/
  | art193LoanFraud
  /-- 第 194 条：票据诈骗罪、金融凭证诈骗罪（第 200 条明列）。 -/
  | art194BillFraud
  /-- 第 195 条：信用证诈骗罪（第 200 条明列）。 -/
  | art195CreditLetterFraud
  /-- 第 196 条：信用卡诈骗罪（无单位犯罪条款）。 -/
  | art196CreditCardFraud
  /-- 第 197 条：有价证券诈骗罪（无单位犯罪条款）。 -/
  | art197SecuritiesFraud
  /-- 第 198 条：保险诈骗罪（由第 198 条第 3 款自身设单位犯罪，不在第 200 条内）。 -/
  | art198InsuranceFraud
  /-- 第 224 条：合同诈骗罪（落入第 231 条“第二百二十一条至第二百三十条”区间）。 -/
  | art224ContractFraud
  /-- 第 224 条之一：组织、领导传销活动罪（增设于 224 与 225 之间，第 231 条未明列“第二百二十四条之一”且本条无单位犯罪款）。 -/
  | art224_1PyramidSelling
  deriving DecidableEq, Repr

/-- 单位刑事责任的现行刑法条文依据分类。 -/
@[legal_model, legal_non_action] inductive UnitCrimeStatutoryBasis where
  /-- 由本罪所在条文独立设款规定单位犯罪（第 177 条第 2 款、第 192 条第 2 款、第 198 条第 3 款）。 -/
  | ownArticleParagraph
  /-- 由第五节第 200 条统一规定单位犯罪（2024 文本中仅第 194、195 条）。 -/
  | section5Art200Clause
  /-- 由第八节第 231 条区间条款规定单位犯罪（第 224 条）。 -/
  | section8Art231RangeClause
  /-- 位于第 231 条数字起止（221–230）之间的增设条文，字面未明列“之一”且本条无单位款（第 224 条之一）。 -/
  | insertedBetweenArt231Endpoints
  /-- 刑法既无本条单位犯罪款，亦未被第 200 条或第 231 条涵盖，依第 30 条排除单位犯罪（第 177 条之一、193、196、197 条）。 -/
  | excludedNoStatutoryUnitClause
  deriving DecidableEq, Repr

attribute [legal_auxiliary "位于第231条221–230数字区间内的增设条文，字面未明列‘之一’的解释张力边界态"]
  UnitCrimeStatutoryBasis.insertedBetweenArt231Endpoints
attribute [legal_auxiliary "刑法无本条单位款亦无节内单位条款时的阴性排除态（依第30条）"]
  UnitCrimeStatutoryBasis.excludedNoStatutoryUnitClause

/-- 全部 11 项金融与市场罪名条文集合法源范围（同一刑法 2024-03-01 文本）。 -/
@[legal_model] def financialAndMarketOffenceScope :
    LegalModel (List FinancialAndMarketOffenceArticle) :=
  ⟨{ source := sourceArt200p1
     methods := [.literal, .systematic]
     conclusion := "汇总刑法 2024-03-01 文本第四节信用卡相关、第五节全部金融诈骗罪及第八节合同/传销共 11 项罪名，用于统一核验单位犯罪非对称。"
     scopeNote := "所有辅助法源均属 `cn_08_001` 2024-03-01 同一版别。"
     supporting :=
       [⟨sourceArt177p1, .relatedProvision, "第 177 条伪造金融票证罪（含伪造信用卡）。"⟩,
        ⟨sourceArt177_1p1, .relatedProvision, "第 177 条之一妨害信用卡管理罪。"⟩,
        ⟨sourceArt192p1, .relatedProvision, "第 192 条集资诈骗罪。"⟩,
        ⟨sourceArt193p1, .relatedProvision, "第 193 条贷款诈骗罪。"⟩,
        ⟨sourceArt194p1, .relatedProvision, "第 194 条金融票据诈骗罪。"⟩,
        ⟨sourceArt195p1, .relatedProvision, "第 195 条信用证诈骗罪。"⟩,
        ⟨sourceArt196p1, .relatedProvision, "第 196 条信用卡诈骗罪。"⟩,
        ⟨sourceArt197p1, .relatedProvision, "第 197 条有价证券诈骗罪。"⟩,
        ⟨sourceArt198p1, .relatedProvision, "第 198 条保险诈骗罪。"⟩,
        ⟨sourceArt224p1, .relatedProvision, "第 224 条合同诈骗罪。"⟩,
        ⟨sourceArt224_1p1, .relatedProvision, "第 224 条之一组织、领导传销活动罪。"⟩] },
   [.art177ForgeCards, .art177_1CardManagement, .art192FundraisingFraud, .art193LoanFraud,
    .art194BillFraud, .art195CreditLetterFraud, .art196CreditCardFraud, .art197SecuritiesFraud,
    .art198InsuranceFraud, .art224ContractFraud, .art224_1PyramidSelling]⟩

/-- 全部 11 项金融与市场罪名条文原文映射。 -/
@[legal_model] def financialAndMarketOffenceMapping :
    LegalModel.EnumerationMapping financialAndMarketOffenceScope :=
  { entries :=
      [("伪造信用卡的", [.art177ForgeCards]),
       ("妨害信用卡管理的", [.art177_1CardManagement]),
       ("使用诈骗方法非法集资", [.art192FundraisingFraud]),
       ("诈骗贷款的", [.art193LoanFraud]),
       ("金融票据诈骗活动", [.art194BillFraud]),
       ("信用证诈骗活动", [.art195CreditLetterFraud]),
       ("信用卡诈骗活动", [.art196CreditCardFraud]),
       ("其他有价证券", [.art197SecuritiesFraud]),
       ("保险诈骗活动", [.art198InsuranceFraud]),
       ("签订、履行合同过程中", [.art224ContractFraud]),
       ("传销活动的", [.art224_1PyramidSelling])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 单位犯罪三类正面法定依据法源范围（同一刑法 2024-03-01 文本）。 -/
@[legal_model] def unitCrimeStatutoryBasisScope : LegalModel (List UnitCrimeStatutoryBasis) :=
  ⟨{ source := sourceArt200p1
     methods := [.literal, .systematic]
     conclusion := "现行刑法正面设立本组罪名单位犯罪的三类依据为：本条独立设款、第五节第 200 条与第八节第 231 条区间条款。"
     scopeNote := "第 224 条之一增设边界态与依第 30 条阴性排除态均已标记为辅助构造子。"
     supporting :=
       [⟨sourceArt198p3, .relatedProvision, "本条独立设款范例（第 198 条第 3 款）。"⟩,
        ⟨sourceArt231p1, .relatedProvision, "第八节区间条款（第 231 条）。"⟩] },
   [.ownArticleParagraph, .section5Art200Clause, .section8Art231RangeClause]⟩

/-- 单位犯罪三类正面法定依据原文映射。 -/
@[legal_model] def unitCrimeStatutoryBasisMapping :
    LegalModel.EnumerationMapping unitCrimeStatutoryBasisScope :=
  { entries :=
      [("单位犯第一款罪的", [.ownArticleParagraph]),
       ("第一百九十四条", [.section5Art200Clause]),
       ("第二百三十条规定之罪", [.section8Art231RangeClause])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 查询各条文在 2024-03-01 刑法文本中的单位犯罪法定依据。 -/
@[legal_model] def unitCrimeBasis : FinancialAndMarketOffenceArticle → UnitCrimeStatutoryBasis
  | .art177ForgeCards => .ownArticleParagraph
  | .art177_1CardManagement => .excludedNoStatutoryUnitClause
  | .art192FundraisingFraud => .ownArticleParagraph
  | .art193LoanFraud => .excludedNoStatutoryUnitClause
  | .art194BillFraud => .section5Art200Clause
  | .art195CreditLetterFraud => .section5Art200Clause
  | .art196CreditCardFraud => .excludedNoStatutoryUnitClause
  | .art197SecuritiesFraud => .excludedNoStatutoryUnitClause
  | .art198InsuranceFraud => .ownArticleParagraph
  | .art224ContractFraud => .section8Art231RangeClause
  | .art224_1PyramidSelling => .insertedBetweenArt231Endpoints

/-- 第 200 条在 2024-03-01 文本中的字面明列覆盖判定（仅第 194、195 条）。 -/
@[legal_model] def section5Art200Covered (a : FinancialAndMarketOffenceArticle) : Bool :=
  decide (unitCrimeBasis a = .section5Art200Clause)

/-- 依现行刑法文本（第 30、177(2)、192(2)、198(3)、200、231 条）判断单位刑事责任是否被字面确立：
- 明文设款或归入第 200/231 条者为 `.established`；
- 无任何法定单位条款者依第 30 条为 `.negated`；
- 第 224 条之一因增设位置与第 231 条字面表述存在解释张力，保持 `.undetermined`。 -/
@[legal_model] def unitLiabilityPermittedByText (a : FinancialAndMarketOffenceArticle) : FactStatus :=
  match unitCrimeBasis a with
  | .ownArticleParagraph | .section5Art200Clause | .section8Art231RangeClause => .established
  | .insertedBetweenArt231Endpoints => .undetermined
  | .excludedNoStatutoryUnitClause => .negated

/-- `法释〔2018〕19号` 第 13 条（单位实施本解释规定的行为适用自然人标准）在刑法第 30 条罪刑法定约束下的适用边界：
仅对刑法本身已设单位犯罪的条款（如第 177 条伪造信用卡）可成立适用；对刑法未设单位犯罪的第 177 条之一、第 196 条不得创设单位犯罪。 -/
@[legal_model] def jiArt13UnitStandardApplicable (a : FinancialAndMarketOffenceArticle) : FactStatus :=
  match a with
  | .art177ForgeCards => .established
  | .art177_1CardManagement | .art196CreditCardFraud => .negated
  | _ => .negated

/-- 第 200 条（适用于第 194、195 条单位犯罪）对直接负责的主管人员和其他直接责任人员的法定刑：
第一档 5 年以下、可以并处罚金；第二档 5–10 年、并处罚金；第三档 10 年以上或无期徒刑、并处罚金。 -/
@[legal_model] def art200UnitResponsiblePenalty (g : FraudAmountGrade)
    (otherSerious otherEspeciallySerious : Bool) : Option (CustodialRange × FineRangeFen) :=
  match effectiveFraudGrade g otherSerious otherEspeciallySerious with
  | .belowRelativelyLarge => none
  | .relativelyLarge =>
      some (⟨0, some 60, true, false⟩, ⟨none, none, false, true, false, false⟩)
  | .huge =>
      some (⟨60, some 120, false, false⟩, ⟨none, none, false, false, false, false⟩)
  | .especiallyHuge =>
      some (⟨120, none, false, true⟩, ⟨none, none, false, false, false, false⟩)

/-- 利用计算机实施金融诈骗等犯罪的指引适用（第 287 条）：不创设独立罪名，保留对应金融诈骗罪的构成与刑罚路由。 -/
@[legal_model] def art287ComputerMeansPreservesRoute (a : FinancialAndMarketOffenceArticle) :
    FinancialAndMarketOffenceArticle := a

/-- 第 200 条与单位犯罪非对称模型绑定。 -/
@[legal_model] def unitCrimeAsymmetryBinding :
    LegalModel ((FinancialAndMarketOffenceArticle → UnitCrimeStatutoryBasis) ×
      (FinancialAndMarketOffenceArticle → Bool) ×
      (FinancialAndMarketOffenceArticle → FactStatus) ×
      (FinancialAndMarketOffenceArticle → FactStatus) ×
      (FraudAmountGrade → Bool → Bool → Option (CustodialRange × FineRangeFen))) :=
  ⟨{ source := sourceArt200p1
     methods := [.literal, .systematic]
     conclusion := "2024 现行刑法第 200 条仅明列第 194、195 条；第 192、198 条分别以本条独立设款规定单位犯罪；第 177 条之一、193、196、197 条依第 30 条无单位犯罪；第 200 条对直接责任人规定罚金与无期徒刑，显著重于第 198 条第 3 款。"
     scopeNote := "2018 信用卡解释第 13 条须服从刑法第 30 条，不得对刑法未设单位犯罪的第 177 条之一、第 196 条创设单位刑事责任。"
     supporting :=
       [⟨sourceArt30, .relatedProvision, "刑法第 30 条确立单位犯罪须由法律明文规定。"⟩,
        ⟨sourceArt177p2, .relatedProvision, "刑法第 177 条第 2 款设伪造金融票证罪单位犯罪。"⟩,
        ⟨sourceArt192p2, .relatedProvision, "刑法第 192 条第 2 款设集资诈骗罪单位犯罪。"⟩,
        ⟨sourceArt194p1, .relatedProvision, "第 200 条所指第 194 条金融票据诈骗罪。"⟩,
        ⟨sourceArt195p1, .relatedProvision, "第 200 条所指第 195 条信用证诈骗罪。"⟩,
        ⟨sourceArt197p1, .relatedProvision, "第 197 条有价证券诈骗罪无单位犯罪条款。"⟩,
        ⟨sourceArt198p3, .relatedProvision, "第 198 条第 3 款单位犯保险诈骗罪（无自然人罚金、无无期徒刑）。"⟩,
        ⟨sourceArt231p1, .relatedProvision, "第 231 条规定第 221 条至第 230 条的单位犯罪。"⟩,
        ⟨sourceJi2018Art13, .relatedProvision, "2018 修改决定第 13 条规定单位实施解释行为适用自然人标准。"⟩] },
   (unitCrimeBasis, section5Art200Covered, unitLiabilityPermittedByText,
    jiArt13UnitStandardApplicable, art200UnitResponsiblePenalty)⟩

/-- 第 287 条计算机手段指引条款绑定。 -/
@[legal_model] def art287Binding :
    LegalModel (FinancialAndMarketOffenceArticle → FinancialAndMarketOffenceArticle) :=
  ⟨{ source := sourceArt287p1
     methods := [.literal]
     conclusion := "刑法第 287 条明确利用计算机实施金融诈骗等犯罪的，仍依照刑法有关金融诈骗罪条款定罪处罚。"
     scopeNote := "仅表明计算机工具不替代金融诈骗各罪的实体构成与数额/单位犯罪规则。" },
   art287ComputerMeansPreservesRoute⟩

/-- 定理 22（第 200 条 2024 现行文本精确范围全称定理）：
在 2024-03-01 现行刑法文本中，第 200 条字面仅涵盖第 194 条与第 195 条；
第 192 条（集资诈骗）与第 198 条（保险诈骗）各有本条单位犯罪款而不属于第 200 条列举项，
第 193 条（贷款诈骗）、第 196 条（信用卡诈骗）与第 197 条（有价证券诈骗）则彻底排除单位犯罪。 -/
theorem art200_section5_exact_scope_iff (a : FinancialAndMarketOffenceArticle) :
    (section5Art200Covered a = true ↔
      a = .art194BillFraud ∨ a = .art195CreditLetterFraud) ∧
    (unitCrimeBasis .art192FundraisingFraud = .ownArticleParagraph ∧
     unitCrimeBasis .art198InsuranceFraud = .ownArticleParagraph ∧
     unitCrimeBasis .art193LoanFraud = .excludedNoStatutoryUnitClause ∧
     unitCrimeBasis .art196CreditCardFraud = .excludedNoStatutoryUnitClause ∧
     unitCrimeBasis .art197SecuritiesFraud = .excludedNoStatutoryUnitClause) := by
  cases a <;> decide

/-- 定理 23（全部 11 项金融与市场罪名单位犯罪非对称及 `法释〔2018〕19号` 第 13 条第 30 条约束全称定理）：
1. 完整划定确立单位犯罪（第 177、192、194、195、198、224 条）、依第 30 条排除（第 177 条之一、193、196、197 条）
   与第 231 条字面起止张力待定（第 224 条之一）三类结果；
2. 证明 `法释〔2018〕19号` 第 13 条在信用卡司法解释范围内仅对刑法已设单位犯罪的第 177 条成立适用，
   对刑法未设单位犯罪的第 177 条之一与第 196 条恒为 `.negated`。 -/
theorem unit_crime_asymmetry_across_financial_and_market_offences
    (a : FinancialAndMarketOffenceArticle) :
    (unitLiabilityPermittedByText a = .established ↔
      a = .art177ForgeCards ∨ a = .art192FundraisingFraud ∨ a = .art194BillFraud ∨
      a = .art195CreditLetterFraud ∨ a = .art198InsuranceFraud ∨ a = .art224ContractFraud) ∧
    (unitLiabilityPermittedByText a = .negated ↔
      a = .art177_1CardManagement ∨ a = .art193LoanFraud ∨
      a = .art196CreditCardFraud ∨ a = .art197SecuritiesFraud) ∧
    (unitLiabilityPermittedByText a = .undetermined ↔ a = .art224_1PyramidSelling) ∧
    (jiArt13UnitStandardApplicable a = .established ↔ a = .art177ForgeCards) ∧
    (jiArt13UnitStandardApplicable a = .established → unitLiabilityPermittedByText a = .established) := by
  cases a <;> decide

/-- 定理 24（第 200 条 vs 第 198 条第 3 款单位直接责任人员法定刑非对称及第 287 条保路由定理）：
1. 同样作为第五节金融诈骗罪的单位犯罪条款，第 200 条（第 194、195 条）在第一档设“可以并处罚金”、
   第二档设“并处罚金”、第三档设“并处罚金”及“无期徒刑”；
   而第 198 条第 3 款（保险诈骗）全部三档均无自然人罚金且第三档无无期徒刑；
2. 第 287 条利用计算机实施上述金融诈骗罪不改变对应罪名路由。 -/
theorem art200_vs_art198p3_unit_penalty_asymmetry_and_art287
    (g : FraudAmountGrade) (s es : Bool) (a : FinancialAndMarketOffenceArticle) :
    (art200UnitResponsiblePenalty .belowRelativelyLarge s es = none ∧
     art200UnitResponsiblePenalty .relativelyLarge false false =
       some (⟨0, some 60, true, false⟩, ⟨none, none, false, true, false, false⟩) ∧
     art200UnitResponsiblePenalty .huge false false =
       some (⟨60, some 120, false, false⟩, ⟨none, none, false, false, false, false⟩) ∧
     art200UnitResponsiblePenalty .especiallyHuge s es =
       some (⟨120, none, false, true⟩, ⟨none, none, false, false, false, false⟩)) ∧
    (∀ cr200 fr200 cr198 fr198,
      art200UnitResponsiblePenalty g s es = some (cr200, fr200) →
      art198UnitResponsiblePenalty g s es = some (cr198, fr198) →
      fr200.noIndividualPropertyPenalty = false ∧ fr198.noIndividualPropertyPenalty = true) ∧
    (art287ComputerMeansPreservesRoute a = a) := by
  refine ⟨?_, ?_, rfl⟩
  · cases s <;> cases es <;> decide
  · intro cr200 fr200 cr198 fr198 h200 h198
    cases g <;> cases s <;> cases es <;> simp [art200UnitResponsiblePenalty, art198UnitResponsiblePenalty, effectiveFraudGrade] at h200 h198
    all_goals rcases h200 with ⟨rfl, rfl⟩; rcases h198 with ⟨rfl, rfl⟩; decide

/-! ## 七、法源定位锚定（防条号/款号变异检验） -/

example :
    sourceArt30.provision.article = .ordinary 30 ∧
    sourceArt99.provision.article = .ordinary 99 ∧
    sourceArt177p1.provision.article = .ordinary 177 ∧
    sourceArt177p2.provision.article = .ordinary 177 ∧
    sourceArt177_1p1.provision.article = .inserted 177 1 ∧
    sourceArt177_1p2.provision.article = .inserted 177 1 ∧
    sourceArt177_1p3.provision.article = .inserted 177 1 ∧
    sourceArt192p1.provision.article = .ordinary 192 ∧
    sourceArt192p2.provision.article = .ordinary 192 ∧
    sourceArt193p1.provision.article = .ordinary 193 ∧
    sourceArt194p1.provision.article = .ordinary 194 ∧
    sourceArt195p1.provision.article = .ordinary 195 ∧
    sourceArt196p1.provision.article = .ordinary 196 ∧
    sourceArt196p2.provision.article = .ordinary 196 ∧
    sourceArt196p3.provision.article = .ordinary 196 ∧
    sourceArt197p1.provision.article = .ordinary 197 ∧
    sourceArt198p1.provision.article = .ordinary 198 ∧
    sourceArt198p2.provision.article = .ordinary 198 ∧
    sourceArt198p3.provision.article = .ordinary 198 ∧
    sourceArt198p4.provision.article = .ordinary 198 ∧
    sourceArt200p1.provision.article = .ordinary 200 ∧
    sourceArt224p1.provision.article = .ordinary 224 ∧
    sourceArt224_1p1.provision.article = .inserted 224 1 ∧
    sourceArt231p1.provision.article = .ordinary 231 ∧
    sourceArt264p1.provision.article = .ordinary 264 ∧
    sourceArt287p1.provision.article = .ordinary 287 ∧
    sourceJi2009Art2.provision.article = .ordinary 2 ∧
    sourceJi2009Art3.provision.article = .ordinary 3 ∧
    sourceJi2009Art5.provision.article = .ordinary 5 ∧
    sourceJi2018Art6.provision.article = .ordinary 6 ∧
    sourceJi2018Art7.provision.article = .ordinary 7 ∧
    sourceJi2018Art8.provision.article = .ordinary 8 ∧
    sourceJi2018Art9.provision.article = .ordinary 9 ∧
    sourceJi2018Art10.provision.article = .ordinary 10 ∧
    sourceJi2018Art11.provision.article = .ordinary 11 ∧
    sourceJi2018Art13.provision.article = .ordinary 13 := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.FinancialFraudAndMarketDisruption
