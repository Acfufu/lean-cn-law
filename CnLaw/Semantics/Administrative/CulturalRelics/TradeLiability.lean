import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国文物保护法》禁限交易与无证经营
2024-11-08 第二次修订，2025-03-01 施行。第69—72、88、89条。
https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202503/t20250311_958788.html

逐款绑定后按收藏、经营资格、违法行为、处罚顺序核对。同一行为的不同依据
分别输出，不决定竞合。金额统一为分。无经营额记为零，未知用 none。
-/

namespace CnLaw.Semantics.CulturalRelics.TradeLiability
open CnLaw CnLaw.Organization

/-- 起算点、低档闭区间（分）及高档上下倍数。 -/
@[legal_model] structure Scale where
  threshold : Nat
  floorFen : Nat
  ceilingFen : Nat
  minMultiple : Nat
  maxMultiple : Nat
  deriving DecidableEq

/-- 逐款规范的身份。罚则携带分档参数，供后文计算。 -/
@[legal_model, legal_non_action] inductive Clause where
  | donationOrResearchLoan | donorWishes | overseasBar
  | salesLicence | sellerSeparation | auctionLicence | auctioneerSeparation
  | officialConflict | collectionConflict | foreignInvestment | outsiderBar
  | ordinaryFine (scale : Scale)
  | dealerFine (scale : Scale)
  | unlicensedFine (scale : Scale)
  deriving DecidableEq

@[legal_model] def art69p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 69) "1"
    "国家鼓励文物收藏单位以外的公民、组织将其收藏的文物捐赠给文物收藏单位或者出借给文物收藏单位展览和研究。").literalModel
    "区分捐赠与为展览和研究而出借，受领方须为文物收藏单位。"
    "仅核第69条第1款。不由本款单独推定处罚。"
    [.donationOrResearchLoan]

@[legal_model] def art69p1Map : LegalModel.EnumerationMapping art69p1 :=
  art69p1.mapSingleExplicit
    "国家鼓励文物收藏单位以外的公民、组织将其收藏的文物捐赠给文物收藏单位或者出借给文物收藏单位展览和研究" [.donationOrResearchLoan]

@[norm_projection] def art69p1Projection : LegalModel.EnumerationProjection art69p1 :=
  art69p1Map.statement .purpose "国家"
    (decode := art69p1Map.decodeExact
      "鼓励文物收藏单位以外的公民、组织将其收藏的文物捐赠给文物收藏单位或者出借给文物收藏单位展览和研究"
      "国家鼓励文物收藏单位以外的公民、组织将其收藏的文物捐赠给文物收藏单位或者出借给文物收藏单位展览和研究")

@[legal_model] def art69p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 69) "2"
    "文物收藏单位应当尊重并按照捐赠人的意愿，对受赠的文物妥善收藏、保管和展示。").literalModel
    "受赠后须尊重并遵从捐赠人意愿，妥善收藏、保管和展示。"
    "仅核第69条第2款。不由本款单独推定处罚。"
    [.donorWishes]

@[legal_model] def art69p2Map : LegalModel.EnumerationMapping art69p2 :=
  art69p2.mapSingleExplicit
    "文物收藏单位应当尊重并按照捐赠人的意愿，对受赠的文物妥善收藏、保管和展示" [.donorWishes]

@[norm_projection] def art69p2Projection : LegalModel.EnumerationProjection art69p2 :=
  art69p2Map.statement .duty "文物收藏单位"
    (decode := art69p2Map.decodeExact
      "应当尊重并按照捐赠人的意愿，对受赠的文物妥善收藏、保管和展示"
      "文物收藏单位应当尊重并按照捐赠人的意愿，对受赠的文物妥善收藏、保管和展示")
    (prerequisites := ["接受捐赠文物"])

@[legal_model] def art69p3 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 69) "3"
    "国家禁止出境的文物，不得转让、出租、抵押、质押给境外组织或者个人。").literalModel
    "转让、出租、抵押、质押任一方式均受境外相对方限制。"
    "仅核第69条第3款。不由本款单独推定处罚。"
    [.overseasBar]

@[legal_model] def art69p3Map : LegalModel.EnumerationMapping art69p3 :=
  art69p3.mapSingleExplicit
    "国家禁止出境的文物，不得转让、出租、抵押、质押给境外组织或者个人" [.overseasBar]

@[norm_projection] def art69p3Projection : LegalModel.EnumerationProjection art69p3 :=
  art69p3Map.statement .prohibition "任何单位或个人"
    (decode := art69p3Map.decodeExact
      "不得将国家禁止出境的文物转让、出租、抵押、质押给境外组织或者个人"
      "国家禁止出境的文物，不得转让、出租、抵押、质押给境外组织或者个人")
    (prerequisites := ["文物属于国家禁止出境"])

@[legal_model] def art70p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 70) "1"
    "文物销售单位应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物销售许可证。").literalModel
    "销售单位应取得省级文物行政部门颁发的文物销售许可证。"
    "仅核第70条第1款。不由本款单独推定处罚。"
    [.salesLicence]

@[legal_model] def art70p1Map : LegalModel.EnumerationMapping art70p1 :=
  art70p1.mapSingleExplicit
    "文物销售单位应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物销售许可证" [.salesLicence]

@[norm_projection] def art70p1Projection : LegalModel.EnumerationProjection art70p1 :=
  art70p1Map.statement .duty "文物销售单位"
    (decode := art70p1Map.decodeExact
      "应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物销售许可证"
      "文物销售单位应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物销售许可证")

@[legal_model] def art70p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 70) "2"
    "文物销售单位不得从事文物拍卖经营活动，不得设立文物拍卖企业。").literalModel
    "销售单位经营拍卖与设立拍卖企业分别受禁。"
    "仅核第70条第2款。不由本款单独推定处罚。"
    [.sellerSeparation]

@[legal_model] def art70p2Map : LegalModel.EnumerationMapping art70p2 :=
  art70p2.mapSingleExplicit
    "文物销售单位不得从事文物拍卖经营活动，不得设立文物拍卖企业" [.sellerSeparation]

@[norm_projection] def art70p2Projection : LegalModel.EnumerationProjection art70p2 :=
  art70p2Map.statement .prohibition "文物销售单位"
    (decode := art70p2Map.decodeExact
      "不得从事文物拍卖经营活动，不得设立文物拍卖企业"
      "文物销售单位不得从事文物拍卖经营活动，不得设立文物拍卖企业")

@[legal_model] def art71p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 71) "1"
    "依法设立的拍卖企业经营文物拍卖的，应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物拍卖许可证。").literalModel
    "依法设立的拍卖企业经营文物拍卖应取得省级文物行政部门颁发的文物拍卖许可证。"
    "仅核第71条第1款。不由本款单独推定处罚。"
    [.auctionLicence]

@[legal_model] def art71p1Map : LegalModel.EnumerationMapping art71p1 :=
  art71p1.mapSingleExplicit
    "依法设立的拍卖企业经营文物拍卖的，应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物拍卖许可证" [.auctionLicence]

@[norm_projection] def art71p1Projection : LegalModel.EnumerationProjection art71p1 :=
  art71p1Map.statement .duty "依法设立的拍卖企业"
    (decode := art71p1Map.decodeExact
      "应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物拍卖许可证"
      "依法设立的拍卖企业经营文物拍卖的，应当取得省、自治区、直辖市人民政府文物行政部门颁发的文物拍卖许可证")
    (prerequisites := ["经营文物拍卖"])

@[legal_model] def art71p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 71) "2"
    "文物拍卖企业不得从事文物销售经营活动，不得设立文物销售单位。").literalModel
    "文物拍卖企业经营销售与设立销售单位分别受禁。"
    "仅核第71条第2款。不由本款单独推定处罚。"
    [.auctioneerSeparation]

@[legal_model] def art71p2Map : LegalModel.EnumerationMapping art71p2 :=
  art71p2.mapSingleExplicit
    "文物拍卖企业不得从事文物销售经营活动，不得设立文物销售单位" [.auctioneerSeparation]

@[norm_projection] def art71p2Projection : LegalModel.EnumerationProjection art71p2 :=
  art71p2Map.statement .prohibition "文物拍卖企业"
    (decode := art71p2Map.decodeExact
      "不得从事文物销售经营活动，不得设立文物销售单位"
      "文物拍卖企业不得从事文物销售经营活动，不得设立文物销售单位")

@[legal_model] def art72p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 72) "1"
    "文物行政部门的工作人员不得举办或者参与举办文物销售单位或者文物拍卖企业。").literalModel
    "文物行政部门工作人员举办和参与举办均受禁。"
    "仅核第72条第1款。不由本款单独推定处罚。"
    [.officialConflict]

@[legal_model] def art72p1Map : LegalModel.EnumerationMapping art72p1 :=
  art72p1.mapSingleExplicit
    "文物行政部门的工作人员不得举办或者参与举办文物销售单位或者文物拍卖企业" [.officialConflict]

@[norm_projection] def art72p1Projection : LegalModel.EnumerationProjection art72p1 :=
  art72p1Map.statement .prohibition "文物行政部门的工作人员"
    (decode := art72p1Map.decodeExact
      "不得举办或者参与举办文物销售单位或者文物拍卖企业"
      "文物行政部门的工作人员不得举办或者参与举办文物销售单位或者文物拍卖企业")

@[legal_model] def art72p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 72) "2"
    "文物收藏单位及其工作人员不得举办或者参与举办文物销售单位或者文物拍卖企业。").literalModel
    "文物收藏单位本身及其工作人员均在禁限范围。"
    "仅核第72条第2款。不由本款单独推定处罚。"
    [.collectionConflict]

@[legal_model] def art72p2Map : LegalModel.EnumerationMapping art72p2 :=
  art72p2.mapSingleExplicit
    "文物收藏单位及其工作人员不得举办或者参与举办文物销售单位或者文物拍卖企业" [.collectionConflict]

@[norm_projection] def art72p2Projection : LegalModel.EnumerationProjection art72p2 :=
  art72p2Map.statement .prohibition "文物收藏单位及其工作人员"
    (decode := art72p2Map.decodeExact
      "不得举办或者参与举办文物销售单位或者文物拍卖企业"
      "文物收藏单位及其工作人员不得举办或者参与举办文物销售单位或者文物拍卖企业")

@[legal_model] def art72p3 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 72) "3"
    "禁止设立外商投资的文物销售单位或者文物拍卖企业。").literalModel
    "两类文物经营主体均不得设立为外商投资单位。"
    "仅核第72条第3款。不由本款单独推定处罚。"
    [.foreignInvestment]

@[legal_model] def art72p3Map : LegalModel.EnumerationMapping art72p3 :=
  art72p3.mapSingleExplicit
    "禁止设立外商投资的文物销售单位或者文物拍卖企业" [.foreignInvestment]

@[norm_projection] def art72p3Projection : LegalModel.EnumerationProjection art72p3 :=
  art72p3Map.statement .prohibition "任何单位或个人"
    (decode := art72p3Map.decodeExact
      "禁止设立外商投资的文物销售单位或者文物拍卖企业"
      "禁止设立外商投资的文物销售单位或者文物拍卖企业")

@[legal_model] def art72p4 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 72) "4"
    "除文物销售单位、文物拍卖企业外，其他单位或者个人不得从事文物商业经营活动。").literalModel
    "两类主体之外的其他单位和个人不得从事文物商业经营。"
    "仅核第72条第4款。不由本款单独推定处罚。"
    [.outsiderBar]

@[legal_model] def art72p4Map : LegalModel.EnumerationMapping art72p4 :=
  art72p4.mapSingleExplicit
    "除文物销售单位、文物拍卖企业外，其他单位或者个人不得从事文物商业经营活动" [.outsiderBar]

@[norm_projection] def art72p4Projection : LegalModel.EnumerationProjection art72p4 :=
  art72p4Map.statement .prohibition "除文物销售单位、文物拍卖企业外的其他单位或者个人"
    (decode := art72p4Map.decodeExact
      "不得从事文物商业经营活动"
      "除文物销售单位、文物拍卖企业外，其他单位或者个人不得从事文物商业经营活动")

@[legal_model] def art88p1Scale : LegalModel Scale :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 88) "1"
    "买卖国家禁止买卖的文物或者将国家禁止出境的文物转让、出租、抵押、质押给境外组织或者个人的，由县级以上人民政府文物行政部门责令改正，没收违法所得、非法经营的文物；违法经营额五千元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足五千元的，并处一万元以上五万元以下的罚款。").literalModel
    "低于门槛或无经营额用固定区间，达到门槛即按经营额二至十倍。"
    "经营额与违法所得分别核定，未核金额不得填零。"
    ⟨500000, 1000000, 5000000, 2, 10⟩

@[legal_model] def art88p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 88) "1"
    "买卖国家禁止买卖的文物或者将国家禁止出境的文物转让、出租、抵押、质押给境外组织或者个人的，由县级以上人民政府文物行政部门责令改正，没收违法所得、非法经营的文物；违法经营额五千元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足五千元的，并处一万元以上五万元以下的罚款。").literalModel
    "县级以上政府文物行政部门责令改正、没收违法所得和非法经营的文物，并按经营额处以罚款。"
    "仅核第88条第1款。不推断数项处罚能否合并。"
    [.ordinaryFine art88p1Scale.expected]

@[legal_model] def art88p1Map : LegalModel.EnumerationMapping art88p1 :=
  art88p1.mapSingleExplicit
    "买卖国家禁止买卖的文物或者将国家禁止出境的文物转让、出租、抵押、质押给境外组织或者个人的，由县级以上人民政府文物行政部门责令改正，没收违法所得、非法经营的文物；违法经营额五千元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足五千元的，并处一万元以上五万元以下的罚款" [.ordinaryFine art88p1Scale.expected]

@[norm_projection] def art88p1Projection : LegalModel.EnumerationProjection art88p1 :=
  art88p1Map.statement .penalty "县级以上人民政府文物行政部门"
    (decode := art88p1Map.decodeExact
      "对买卖国家禁止买卖的文物或将国家禁止出境的文物转让、出租、抵押、质押给境外组织或个人的行为责令改正、没收违法所得和非法经营的文物并处罚款"
      "买卖国家禁止买卖的文物或者将国家禁止出境的文物转让、出租、抵押、质押给境外组织或者个人的，由县级以上人民政府文物行政部门责令改正，没收违法所得、非法经营的文物；违法经营额五千元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足五千元的，并处一万元以上五万元以下的罚款")
    (prerequisites := ["买卖国家禁止买卖的文物或者将国家禁止出境的文物转让、出租、抵押、质押给境外组织或者个人"])
    (quantityConstraint := some "违法经营额五千元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足五千元的，并处一万元以上五万元以下的罚款")

@[legal_model] def art88p2Scale : LegalModel Scale :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 88) "2"
    "文物销售单位、文物拍卖企业有前款规定的违法行为的，由县级以上人民政府文物行政部门没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款；情节严重的，由原发证机关吊销许可证书。").literalModel
    "低于门槛或无经营额用固定区间，达到门槛即按经营额二至十倍。"
    "经营额与违法所得分别核定，未核金额不得填零。"
    ⟨3000000, 5000000, 25000000, 2, 10⟩

@[legal_model] def art88p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 88) "2"
    "文物销售单位、文物拍卖企业有前款规定的违法行为的，由县级以上人民政府文物行政部门没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款；情节严重的，由原发证机关吊销许可证书。").literalModel
    "两类经营主体适用专档，县级以上政府文物行政部门没收违法所得和非法经营的文物并处罚款，严重时由原发证机关吊证。"
    "仅核第88条第2款。不推断数项处罚能否合并。"
    [.dealerFine art88p2Scale.expected]

@[legal_model] def art88p2Map : LegalModel.EnumerationMapping art88p2 :=
  art88p2.mapSingleExplicit
    "文物销售单位、文物拍卖企业有前款规定的违法行为的，由县级以上人民政府文物行政部门没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款；情节严重的，由原发证机关吊销许可证书" [.dealerFine art88p2Scale.expected]

@[norm_projection] def art88p2Projection : LegalModel.EnumerationProjection art88p2 :=
  art88p2Map.statement .penalty "县级以上人民政府文物行政部门、原发证机关"
    (decode := art88p2Map.decodeExact
      "对文物销售单位、文物拍卖企业有前款违法行为的，没收违法所得和非法经营的文物并处罚款；情节严重的吊销许可证书"
      "文物销售单位、文物拍卖企业有前款规定的违法行为的，由县级以上人民政府文物行政部门没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款；情节严重的，由原发证机关吊销许可证书")
    (prerequisites := ["文物销售单位、文物拍卖企业有前款规定的违法行为"])
    (quantityConstraint := some "违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款")

@[legal_model] def art89p1Scale : LegalModel Scale :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 89) "1"
    "未经许可擅自从事文物商业经营活动的，由县级以上人民政府文物行政部门责令改正，给予警告或者通报批评，没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款。").literalModel
    "低于门槛或无经营额用固定区间，达到门槛即按经营额二至十倍。"
    "经营额与违法所得分别核定，未核金额不得填零。"
    ⟨3000000, 5000000, 25000000, 2, 10⟩

@[legal_model] def art89p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_004", "2024-11-08"⟩ (.ordinary 89) "1"
    "未经许可擅自从事文物商业经营活动的，由县级以上人民政府文物行政部门责令改正，给予警告或者通报批评，没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款。").literalModel
    "县级以上政府文物行政部门责令改正、警告或通报批评，没收违法所得和非法经营的文物并处罚款。"
    "仅核第89条第1款。不推断数项处罚能否合并。"
    [.unlicensedFine art89p1Scale.expected]

@[legal_model] def art89p1Map : LegalModel.EnumerationMapping art89p1 :=
  art89p1.mapSingleExplicit
    "未经许可擅自从事文物商业经营活动的，由县级以上人民政府文物行政部门责令改正，给予警告或者通报批评，没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款" [.unlicensedFine art89p1Scale.expected]

@[norm_projection] def art89p1Projection : LegalModel.EnumerationProjection art89p1 :=
  art89p1Map.statement .penalty "县级以上人民政府文物行政部门"
    (decode := art89p1Map.decodeExact
      "对未经许可擅自从事文物商业经营活动的行为责令改正、给予警告或通报批评、没收违法所得和非法经营的文物并处罚款"
      "未经许可擅自从事文物商业经营活动的，由县级以上人民政府文物行政部门责令改正，给予警告或者通报批评，没收违法所得、非法经营的文物；违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款")
    (prerequisites := ["未经许可擅自从事文物商业经营活动"])
    (quantityConstraint := some "违法经营额三万元以上的，并处违法经营额二倍以上十倍以下的罚款；没有违法经营额或者违法经营额不足三万元的，并处五万元以上二十五万元以下的罚款")

/-- 同一收藏行为。捐赠、出借均指向文物收藏单位，出借目的另查。 -/
@[legal_model] structure Collection where
  outsideCollector : FactStatus
  donated : FactStatus
  loan : FactStatus
  exhibitionAndResearch : FactStatus
  respectsAndFollowsWishes : FactStatus
  properCollection : FactStatus
  properCustody : FactStatus
  properDisplay : FactStatus

/-- 返回鼓励范围与受赠义务违反情况。受赠义务不以捐赠人符合鼓励范围为条件。 -/
@[legal_model] def collectionReview : LegalModel (Collection → FactStatus × FactStatus) :=
  art69p2.withRelatedSources [(art69p1.reading.source, "区分鼓励范围与受赠义务。")]
    (fun c =>
      (c.outsideCollector.and (c.donated.or (c.loan.and c.exhibitionAndResearch)),
       c.donated.and (FactStatus.all [c.respectsAndFollowsWishes, c.properCollection,
         c.properCustody, c.properDisplay]).not))
    "鼓励捐赠或特定目的的出借，另核受赠后的义务。"
    "收藏人、受领对象及各履行事实按同一文物核定。"

theorem donation_defect_iff (c : Collection) :
    (collectionReview.expected c).2 = .established ↔
      c.donated = .established ∧ (c.respectsAndFollowsWishes = .negated ∨
        c.properCollection = .negated ∨ c.properCustody = .negated ∨
        c.properDisplay = .negated) := by
  simp [collectionReview, LegalModel.withRelatedSources, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.and_established]

theorem collection_outcomes (c : Collection) :
    collectionReview.expected c =
      (FactStatus.all [c.outsideCollector, FactStatus.any [c.donated,
        FactStatus.all [c.loan, c.exhibitionAndResearch]]],
       FactStatus.all [c.donated, (FactStatus.all [c.respectsAndFollowsWishes,
         c.properCollection, c.properCustody, c.properDisplay]).not]) := by
  simp only [collectionReview, LegalModel.withRelatedSources, FactStatus.all, FactStatus.any,
    FactStatus.and_established, FactStatus.or_negated]

/-- 每个输入指同一标的及相对方。禁售与禁出境分别依外部法源认定。 -/
@[legal_model] structure Deal where
  exportBar : FactStatus
  overseas : FactStatus
  transfer : FactStatus
  rent : FactStatus
  mortgage : FactStatus
  pledge : FactStatus
  saleBar : FactStatus
  purchaseOrSale : FactStatus

@[legal_model] def restrictedDeal : LegalModel (Deal → FactStatus) :=
  art88p1.withRelatedSources [(art69p3.reading.source, "境外处分的四种方式。")]
    (fun d => (d.saleBar.and d.purchaseOrSale).or
      (d.exportBar.and (d.overseas.and
        (d.transfer.or (d.rent.or (d.mortgage.or d.pledge))))))
    "禁售买卖与禁出境文物向境外处分择一触发。"
    "仅核行为，不要求已实际出境。"

theorem restricted_iff (d : Deal) :
    restrictedDeal.expected d = .established ↔
    (d.saleBar = .established ∧ d.purchaseOrSale = .established) ∨
    (d.exportBar = .established ∧ d.overseas = .established ∧
      (d.transfer = .established ∨ d.rent = .established ∨
        d.mortgage = .established ∨ d.pledge = .established)) := by
  simp only [restrictedDeal, LegalModel.withRelatedSources,
    FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff]

theorem restricted_negated_iff (d : Deal) :
    restrictedDeal.expected d = .negated ↔
    (d.saleBar = .negated ∨ d.purchaseOrSale = .negated) ∧
    (d.exportBar = .negated ∨ d.overseas = .negated ∨
      (d.transfer = .negated ∧ d.rent = .negated ∧
        d.mortgage = .negated ∧ d.pledge = .negated)) := by
  simp only [restrictedDeal, LegalModel.withRelatedSources,
    FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

/-- 两种身份与许可分别查明。依法设立的拍卖企业范围可能大于文物拍卖企业。
其他商业经营涵盖本次核查中销售、拍卖之外的文物商业经营。 -/
@[legal_model] structure Business where
  seller : FactStatus
  auctioneer : FactStatus
  lawfulAuctionCompany : FactStatus
  selling : FactStatus
  auctioning : FactStatus
  otherCommerce : FactStatus
  provincialSalesLicence : FactStatus
  provincialAuctionLicence : FactStatus
  createsSeller : FactStatus
  createsAuctioneer : FactStatus

/-- 前两项是许可义务违反。经营、设立与其他主体经营禁令各自核查。 -/
@[legal_model] structure Breaches where
  missingSales : FactStatus
  missingAuction : FactStatus
  crossOperation : FactStatus
  crossFormation : FactStatus
  outsideOperation : FactStatus
  deriving DecidableEq

@[legal_model] def businessReview : LegalModel (Business → Breaches) :=
  art72p4.withRelatedSources
    [(art70p1.reading.source, "销售许可。"), (art70p2.reading.source, "禁止兼营拍卖与设立。"),
     (art71p1.reading.source, "拍卖许可。"), (art71p2.reading.source, "禁止兼营销售与设立。")]
    (fun b =>
      ⟨b.seller.and b.provincialSalesLicence.not,
       b.lawfulAuctionCompany.and (b.auctioning.and b.provincialAuctionLicence.not),
       (b.seller.and b.auctioning).or (b.auctioneer.and b.selling),
       (b.seller.and b.createsAuctioneer).or (b.auctioneer.and b.createsSeller),
       (b.seller.or b.auctioneer).not.and (b.selling.or (b.auctioning.or b.otherCommerce))⟩)
    "许可缺失、跨业经营、交叉设立及其他主体经营分别判断。"
    "许可均须为对应省级文物行政部门核发的相应许可。"

theorem business_outcomes (b : Business) :
    businessReview.expected b =
      ⟨FactStatus.all [b.seller, b.provincialSalesLicence.not],
       FactStatus.all [b.lawfulAuctionCompany, b.auctioning, b.provincialAuctionLicence.not],
       FactStatus.any [b.seller.and b.auctioning, b.auctioneer.and b.selling],
       FactStatus.any [b.seller.and b.createsAuctioneer, b.auctioneer.and b.createsSeller],
       FactStatus.all [(b.seller.or b.auctioneer).not,
         FactStatus.any [b.selling, b.auctioning, b.otherCommerce]]⟩ := by
  simp only [businessReview, LegalModel.withRelatedSources, FactStatus.all, FactStatus.any,
    FactStatus.and_established, FactStatus.or_negated]

theorem sales_licence_iff (b : Business) :
    (businessReview.expected b).missingSales = .established ↔
      b.seller = .established ∧ b.provincialSalesLicence = .negated := by
  simp only [businessReview, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff]

theorem auction_licence_iff (b : Business) :
    (businessReview.expected b).missingAuction = .established ↔
      b.lawfulAuctionCompany = .established ∧ b.auctioning = .established ∧
      b.provincialAuctionLicence = .negated := by
  simp only [businessReview, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff]

theorem separation_iff (b : Business) :
    ((businessReview.expected b).crossOperation = .established ↔
      (b.seller = .established ∧ b.auctioning = .established) ∨
      (b.auctioneer = .established ∧ b.selling = .established)) ∧
    ((businessReview.expected b).crossFormation = .established ↔
      (b.seller = .established ∧ b.createsAuctioneer = .established) ∨
      (b.auctioneer = .established ∧ b.createsSeller = .established)) := by
  simp [businessReview, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

/-- 就拟举办的两类单位之一核查。外资设立与举办人身份禁令相互独立。 -/
@[legal_model] structure Formation where
  relicsAuthorityStaff : FactStatus
  collectionUnit : FactStatus
  collectionStaff : FactStatus
  sponsors : FactStatus
  participates : FactStatus
  foreignInvested : FactStatus
  establishedFirm : FactStatus

@[legal_model] def formationBar : LegalModel (Formation → FactStatus) :=
  art72p3.withRelatedSources
    [(art72p1.reading.source, "文物行政部门工作人员。"),
     (art72p2.reading.source, "收藏单位及其工作人员。")]
    (fun f => (f.foreignInvested.and f.establishedFirm).or
      ((f.relicsAuthorityStaff.or (f.collectionUnit.or f.collectionStaff)).and
        (f.sponsors.or f.participates)))
    "举办或参与举办的主体限制与外商投资设立限制择一成立。"
    "仅限文物销售单位和文物拍卖企业。"

theorem formation_iff (f : Formation) :
    formationBar.expected f = .established ↔
    (f.foreignInvested = .established ∧ f.establishedFirm = .established) ∨
    ((f.relicsAuthorityStaff = .established ∨ f.collectionUnit = .established ∨
      f.collectionStaff = .established) ∧
      (f.sponsors = .established ∨ f.participates = .established)) := by
  simp only [formationBar, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

theorem formation_negated_iff (f : Formation) :
    formationBar.expected f = .negated ↔
    (f.foreignInvested = .negated ∨ f.establishedFirm = .negated) ∧
    ((f.relicsAuthorityStaff = .negated ∧ f.collectionUnit = .negated ∧
      f.collectionStaff = .negated) ∨
      (f.sponsors = .negated ∧ f.participates = .negated)) := by
  simp only [formationBar, LegalModel.withRelatedSources, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff]

/-- 各项为条文明示的措施。第88条第二款未重述责令改正，
其与第一款责改的关系不作推定。警告和通报批评仅择一。 -/
@[legal_model] structure Enforcement where
  ordinary : FactStatus
  dealer : FactStatus
  unlicensed : FactStatus
  confiscateProceedsAndRelics : FactStatus
  expressCorrection : FactStatus
  warningOrCriticism : FactStatus
  revokeByIssuer : FactStatus
  deriving DecidableEq

/-- 未经许可及擅自性按涉案活动外部认定，不能从主体身份或设立直接推知。 -/
@[legal_model] def enforcement :
    LegalModel (Deal → Business → FactStatus → FactStatus → Enforcement) :=
  art88p2.withRelatedSources
    [(art88p1.reading.source, "两种违法行为及一般档。"),
     (art89p1.reading.source, "独立核对未经许可经营。"),
     (art72p4.reading.source, "商业经营主体限制。")]
    (fun d b withoutPermissionAndUnauthorized serious =>
      let hit := restrictedDeal.expected d
      let professional := b.seller.or b.auctioneer
      let ordinary := hit.and professional.not
      let dealer := hit.and professional
      let unlicensed := (b.selling.or (b.auctioning.or b.otherCommerce)).and
        withoutPermissionAndUnauthorized
      ⟨ordinary, dealer, unlicensed, hit.or unlicensed, ordinary.or unlicensed,
        unlicensed, dealer.and serious⟩)
    "两类经营主体在第88条优先适用第二款。第89条独立判断。"
    "没收与明示责改由县级以上政府文物行政部门实施。严重性不以经营额代替。"

/-- 分开核对两款共有的没收、明示的责改和各自特有的措施。 -/
theorem enforcement_outcomes (d : Deal) (b : Business) (u s : FactStatus) :
    let hit := restrictedDeal.expected d
    let special := FactStatus.any [b.seller, b.auctioneer]
    let general := hit.and special.not
    let dealer := hit.and special
    let unauthorized := (FactStatus.any [b.selling, b.auctioning, b.otherCommerce]).and u
    enforcement.expected d b u s =
      ⟨general, dealer, unauthorized, hit.or unauthorized, general.or unauthorized,
        unauthorized, dealer.and s⟩ := by
  simp only [enforcement, LegalModel.withRelatedSources, FactStatus.any, FactStatus.or_negated]

theorem exclusive_tracks (d : Deal) (b : Business) (u s : FactStatus) :
    (enforcement.expected d b u s).dealer = .established →
    (enforcement.expected d b u s).ordinary = .negated := by
  simp only [enforcement, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]
  exact fun h => Or.inr h.2

theorem revocation_iff (d : Deal) (b : Business) (u s : FactStatus) :
    (enforcement.expected d b u s).revokeByIssuer = .established ↔
    (restrictedDeal.expected d = .established ∧
      (b.seller = .established ∨ b.auctioneer = .established)) ∧ s = .established := by
  simp only [enforcement, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

/-- 身份待定时保留两条路径。没收的共同依据仍可确定。 -/
theorem pending_identity (d : Deal) (b : Business) (u s : FactStatus)
    (hd : restrictedDeal.expected d = .established)
    (hb : b.seller.or b.auctioneer = .undetermined) :
    (enforcement.expected d b u s).ordinary = .undetermined ∧
    (enforcement.expected d b u s).dealer = .undetermined ∧
    (enforcement.expected d b u s).confiscateProceedsAndRelics = .established := by
  simp only [enforcement, LegalModel.withRelatedSources, hd, hb]
  exact ⟨rfl, rfl, rfl⟩

theorem unlicensed_iff (d : Deal) (b : Business) (u s : FactStatus) :
    (enforcement.expected d b u s).warningOrCriticism = .established ↔
      (b.selling = .established ∨ b.auctioning = .established ∨
        b.otherCommerce = .established) ∧ u = .established := by
  simp only [enforcement, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff]

theorem outside_iff (b : Business) :
    (businessReview.expected b).outsideOperation = .established ↔
    (b.seller = .negated ∧ b.auctioneer = .negated) ∧
    (b.selling = .established ∨ b.auctioning = .established ∨
      b.otherCommerce = .established) := by
  simp only [businessReview, LegalModel.withRelatedSources, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.or_eq_established_iff]

/-- 计罚依据与区间分列。恰好五千元时两种算法的端点相同。 -/
@[legal_model, legal_non_action] inductive Basis where
  | fixed
  | multiple
  deriving DecidableEq

/-- 以第88条第一款两段计罚原文区分依据。其余两款沿用这两种算法，各用本款参数。 -/
@[legal_model] def fineBases : LegalModel (List Basis) :=
  art88p1.withRelatedSources
    [(art88p2.reading.source, "销售单位与拍卖企业的门槛和固定区间。"),
     (art89p1.reading.source, "未经许可擅自经营的门槛和固定区间。")]
    [.multiple, .fixed]
    "达到门槛按倍数计罚，无违法经营额或未达门槛按固定金额区间计罚。"
    "仅区分算法，门槛和金额由各款分别提供。"

@[legal_model] def fineBasesMap : LegalModel.EnumerationMapping fineBases :=
  fineBases.mapAtoms
    [("违法经营额五千元以上的，并处违法经营额二倍以上十倍以下的罚款", .multiple),
     ("没有违法经营额或者违法经营额不足五千元的，并处一万元以上五万元以下的罚款", .fixed)]

/-- 适用状态与金额证据分列。待定时保留条件区间，排除时无区间。 -/
@[legal_model] structure Fine where
  applies : FactStatus
  limitsFen : Option (Basis × Nat × Nat)
  deriving DecidableEq

@[legal_model] def calculate : LegalModel (Scale → FactStatus → Option Nat → Fine) :=
  art88p1.withRelatedSources
    [(art88p2.reading.source, "经营者专档。"), (art89p1.reading.source, "未经许可经营档。")]
    (fun scale status amount =>
      ⟨status, if status = .negated then none else amount.map fun n =>
        if n < scale.threshold then (.fixed, scale.floorFen, scale.ceilingFen)
        else (.multiple, scale.minMultiple * n, scale.maxMultiple * n)⟩)
    "无经营额或不足门槛用固定闭区间，达到或超过门槛时按倍数。"
    "仅按三款的法定参数计算。待定区间不能直接执行。"

/-- 同一笔违法经营额下三条路径的比较。不同违法经营额须分别计算。 -/
@[legal_model] structure Alternatives where
  ordinary : Fine
  dealer : Fine
  unlicensed : Fine
  deriving DecidableEq

@[legal_model] def fines : LegalModel (Enforcement → Option Nat → Alternatives) :=
  art89p1.withRelatedSources
    [(art88p1.reading.source, "一般档。"), (art88p2.reading.source, "经营者专档。")]
    (fun e n =>
      ⟨calculate.expected art88p1Scale.expected e.ordinary n,
       calculate.expected art88p2Scale.expected e.dealer n,
       calculate.expected art89p1Scale.expected e.unlicensed n⟩)
    "分别列明各依据下的并处罚款范围，不相加。"
    "以同一笔已查经营额为比较基准。"

theorem unknown_turnover (e : Enforcement) :
    fines.expected e none =
      ⟨⟨e.ordinary, none⟩, ⟨e.dealer, none⟩, ⟨e.unlicensed, none⟩⟩ := by
  simp [fines, calculate, LegalModel.withRelatedSources]

/-- 已查明经营额时，仅排除的路径不提供区间。待核的路径保留计罚依据。 -/
theorem fine_outcomes (e : Enforcement) (n : Nat) :
    let general : Basis × Nat × Nat :=
      if 500000 ≤ n then (.multiple, 2*n, 10*n) else (.fixed, 1000000, 5000000)
    let higher : Basis × Nat × Nat :=
      if 3000000 ≤ n then (.multiple, 2*n, 10*n) else (.fixed, 5000000, 25000000)
    fines.expected e (some n) =
      ⟨⟨e.ordinary, if e.ordinary = .negated then none else some general⟩,
       ⟨e.dealer, if e.dealer = .negated then none else some higher⟩,
       ⟨e.unlicensed, if e.unlicensed = .negated then none else some higher⟩⟩ := by
  simp only [fines, calculate, LegalModel.withRelatedSources, art88p1Scale, art88p2Scale,
    art89p1Scale, LawSource.SourceText.literalModel, LegalModel.literal, Option.map_some, ← Nat.not_le,
    ite_not]

theorem ordinary_band (e : Enforcement) (n : Nat) (h : e.ordinary = .established) :
    (fines.expected e (some n)).ordinary =
    ⟨.established, some (if 500000 ≤ n then (.multiple, 2*n, 10*n) else (.fixed, 1000000, 5000000))⟩ := by
  simp only [fine_outcomes, h, reduceCtorEq, ↓reduceIte]

theorem dealer_band (e : Enforcement) (n : Nat) (h : e.dealer = .established) :
    (fines.expected e (some n)).dealer =
    ⟨.established, some (if 3000000 ≤ n then (.multiple, 2*n, 10*n) else (.fixed, 5000000, 25000000))⟩ := by
  simp only [fine_outcomes, h, reduceCtorEq, ↓reduceIte]

theorem unlicensed_band (e : Enforcement) (n : Nat) (h : e.unlicensed = .established) :
    (fines.expected e (some n)).unlicensed =
    ⟨.established, some (if 3000000 ≤ n then (.multiple, 2*n, 10*n) else (.fixed, 5000000, 25000000))⟩ := by
  simp only [fine_outcomes, h, reduceCtorEq, ↓reduceIte]

/-- 试算金额是否在可适用的闭区间。待核依据不能给出肯定，超界仍可排除。 -/
@[legal_model] def withinBand : LegalModel (Fine → Nat → FactStatus) :=
  art88p1.withRelatedSources
    [(art88p2.reading.source, "专档上下限。"), (art89p1.reading.source, "无证经营上下限。")]
    (fun fine proposed =>
      fine.applies.and (match fine.limitsFen with
        | none => .undetermined
        | some (_, lo, hi) => if lo ≤ proposed ∧ proposed ≤ hi then .established else .negated))
    "以上、以下均含端点。"
    "仅检验本款罚款区间，不判断量罚是否适当。"

theorem admissible_iff (f : Fine) (amount lo hi : Nat) (basis : Basis)
    (h : f.limitsFen = some (basis, lo, hi)) :
    withinBand.expected f amount = .established ↔
    f.applies = .established ∧ lo ≤ amount ∧ amount ≤ hi := by
  simp [withinBand, LegalModel.withRelatedSources, h, FactStatus.and_eq_established_iff]

theorem band_outcome (f : Fine) (amount : Nat) :
    withinBand.expected f amount =
      match f.limitsFen with
      | none => f.applies.and .undetermined
      | some (_, lo, hi) => if lo ≤ amount ∧ amount ≤ hi then f.applies else .negated := by
  cases h : f.limitsFen with
  | none => simp [withinBand, LegalModel.withRelatedSources, h]
  | some v =>
    rcases v with ⟨basis, lo, hi⟩
    by_cases inside : lo ≤ amount ∧ amount ≤ hi <;>
      cases ha : f.applies <;> simp [withinBand, LegalModel.withRelatedSources, h, ha, inside, FactStatus.and]

/-- 对三万元起的全部经营额，两个端点都可取，超出一分均被排除。 -/
theorem dealer_limits (e : Enforcement) (n : Nat) (hn : 3000000 ≤ n)
    (h : e.dealer = .established) :
    let f := (fines.expected e (some n)).dealer
    withinBand.expected f (2*n) = .established ∧
    withinBand.expected f (10*n) = .established ∧
    withinBand.expected f (2*n - 1) = .negated ∧
    withinBand.expected f (10*n + 1) = .negated := by
  dsimp only
  rw [dealer_band e n h, ite_eq_left hn]
  simp [withinBand, LegalModel.withRelatedSources, show 2*n ≤ 10*n by omega,
    show ¬ 2*n ≤ 2*n - 1 by omega, show ¬ 10*n + 1 ≤ 10*n by omega, FactStatus.and]

/-- 只设立拍卖企业的销售单位。即使许可情况不利，只要没有经营，
就不能从设立推出第89条的警告或通报批评。 -/
theorem formation_without_operation (d : Deal) (u s licence : FactStatus) :
    let b : Business := ⟨.established, .negated, .negated,
      .negated, .negated, .negated, licence, .negated, .negated, .established⟩
    (businessReview.expected b).crossFormation = .established ∧
    (businessReview.expected b).crossOperation = .negated ∧
    (enforcement.expected d b u s).unlicensed = .negated := by
  exact ⟨rfl, rfl, rfl⟩

/-- 未查明擅自无证即便已经经营也不直接处罚。 -/
theorem permission_pending (d : Deal) (b : Business) (s : FactStatus)
    (h : b.selling = .established) :
    (enforcement.expected d b .undetermined s).unlicensed = .undetermined := by
  simp only [enforcement, LegalModel.withRelatedSources, h]
  rfl

/-- 假设质押的是国家禁止出境的文物，未发生禁止买卖。 -/
@[legal_auxiliary "第69、88条反例的同一笔质押事实，仅改变相对方"]
private def pledgeCase (foreignParty : FactStatus) : Deal :=
  ⟨.established, foreignParty, .negated, .negated, .negated, .established,
    .undetermined, .negated⟩

@[legal_auxiliary "对照算例的主体与经营事实，销售单位已取得销售许可"]
private def sellerCase : Business :=
  ⟨.established, .negated, .negated, .negated, .negated, .negated,
    .established, .negated, .negated, .negated⟩

example : restrictedDeal.expected (pledgeCase .negated) = .negated ∧
    restrictedDeal.expected (pledgeCase .undetermined) = .undetermined ∧
    restrictedDeal.expected (pledgeCase .established) = .established := by decide

/-- 严重情节另核。没有实际商业经营不触发第89条。 -/
example :
    let e := enforcement.expected (pledgeCase .established) sellerCase .undetermined .established
    e = ⟨.negated, .established, .negated, .established, .negated, .negated, .established⟩ ∧
    (fines.expected e (some 2999999)).dealer.limitsFen = some (.fixed, 5000000, 25000000) ∧
    (fines.expected e (some 3000000)).dealer.limitsFen = some (.multiple, 6000000, 30000000) ∧
    (fines.expected e (some 3000001)).dealer.limitsFen = some (.multiple, 6000002, 30000010) := by
  decide

example :
    let other := { sellerCase with seller := FactStatus.negated, provincialSalesLicence := .negated }
    let e := enforcement.expected (pledgeCase .established) other .negated .established
    e = ⟨.established, .negated, .negated, .established, .established, .negated, .negated⟩ ∧
    (fines.expected e (some 0)).ordinary.limitsFen = some (.fixed, 1000000, 5000000) ∧
    (fines.expected e (some 499999)).ordinary.limitsFen = some (.fixed, 1000000, 5000000) ∧
    (fines.expected e (some 500000)).ordinary.limitsFen = some (.multiple, 1000000, 5000000) ∧
    (fines.expected e (some 500001)).ordinary.limitsFen = some (.multiple, 1000002, 5000010) := by
  decide

/-- 境内质押本身不触发，另有未经许可擅自经营的证据才进入第89条。 -/
example :
    let b := { sellerCase with seller := FactStatus.negated, selling := .established, provincialSalesLicence := .negated }
    let e := enforcement.expected (pledgeCase .negated) b .established .established
    (businessReview.expected b).outsideOperation = .established ∧
    e = ⟨.negated, .negated, .established, .established, .established, .established, .negated⟩ ∧
    (fines.expected e (some 3000000)).unlicensed.limitsFen = some (.multiple, 6000000, 30000000) := by
  decide

/-- 借展不同于受赠。未尊重并遵从捐赠意愿的受赠义务违反不因捐赠主体待定而消失。 -/
example :
    let c : Collection := ⟨.established, .negated, .established, .established,
      .negated, .established, .established, .established⟩
    collectionReview.expected c = (.established, .negated) ∧
    collectionReview.expected { c with donated := .established, outsideCollector := .undetermined, loan := .negated } = (.undetermined, .established) := by
  decide

/-- 境内相对方排除境外处分路径，仍须独立排查禁止买卖。 -/
example :
    let d := { pledgeCase .negated with saleBar := .established, purchaseOrSale := .established }
    let b := { sellerCase with selling := .established, provincialSalesLicence := .negated }
    let e := enforcement.expected d b .established .undetermined
    e.dealer = .established ∧ e.unlicensed = .established ∧
      e.revokeByIssuer = .undetermined ∧ e.warningOrCriticism = .established := by
  decide

/-- 身份待核时两个候选区间均保留，不能把候选金额当成确定处罚。 -/
example :
    let b := { sellerCase with seller := .undetermined, provincialSalesLicence := .undetermined }
    let e := enforcement.expected (pledgeCase .established) b .negated .established
    let f := fines.expected e (some 1000000)
    f.ordinary = ⟨.undetermined, some (.multiple, 2000000, 10000000)⟩ ∧
    f.dealer = ⟨.undetermined, some (.fixed, 5000000, 25000000)⟩ ∧
    withinBand.expected f.dealer 5000000 = .undetermined ∧
    withinBand.expected f.dealer 4999999 = .negated := by
  decide

/-- 已有商业经营，擅自无证待核时不能给出确定处罚。确认无证后再比较两档。 -/
example :
    let b := { sellerCase with seller := .negated, provincialSalesLicence := .negated, selling := .established }
    let assess := enforcement.expected (pledgeCase .established) b
    let pending := assess .undetermined .negated
    let confirmed := assess .established .negated
    pending.ordinary = .established ∧ pending.unlicensed = .undetermined ∧
    pending.warningOrCriticism = .undetermined ∧
    (fines.expected confirmed (some 1000000)).ordinary =
      ⟨.established, some (.multiple, 2000000, 10000000)⟩ ∧
    (fines.expected confirmed (some 1000000)).unlicensed =
      ⟨.established, some (.fixed, 5000000, 25000000)⟩ ∧
    withinBand.expected (fines.expected confirmed none).unlicensed 5000000 = .undetermined := by
  decide

end CnLaw.Semantics.CulturalRelics.TradeLiability
