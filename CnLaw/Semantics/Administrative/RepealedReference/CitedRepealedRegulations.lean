import CnLaw.Kernel.LegalModel.Attributes

/-!
# 五处现行行政法规仍援引已废止的行政法规

《市场主体登记管理条例》（国务院令第 746 号，2022-03-01 施行）第 55 条同时废止
《公司登记管理条例》《企业法人登记管理条例》《合伙企业登记管理办法》
《农民专业合作社登记管理条例》《企业法人法定代表人登记管理规定》。
此后《法规规章备案条例》（2024-11-01 被《法规规章备案审查条例》第 26 条废止）、
《计划生育技术服务管理条例》（2021-09-09 被国务院令第 747 号决定废止）、
《非法金融机构和非法金融业务活动取缔办法》（2021-05-01 被《防范和处置非法集资条例》第 40 条废止）
亦已失效。

本模块核验五处**现行有效**行政法规条文，其正文仍把法律后果（登记、备案、处罚、取缔）
挂在这些已整体废止的行政法规上：

| 援引方（现行有效） | 所援引的已废止法规（初施行日→废止日） | 废止依据 |
| --- | --- | --- |
| 《城镇集体所有制企业条例》第 20 条 | 《企业法人登记管理条例》（1988-07-01 → 2022-03-01） | 《市场主体登记管理条例》第 55 条 |
| 《废弃电器电子产品回收处理管理条例》第 22 条 | 《公司登记管理条例》（1994-07-01 → 2022-03-01） | 《市场主体登记管理条例》第 55 条 |
| 《规章制定程序条例》第 34 条 | 《法规规章备案条例》（2002-01-01 → 2024-11-01） | 《法规规章备案审查条例》第 26 条 |
| 《金融机构撤销条例》第 34 条 | 《非法金融机构和非法金融业务活动取缔办法》（1998-07-13 → 2021-05-01） | 《防范和处置非法集资条例》第 40 条 |
| 《医疗事故处理条例》第 60 条第 2 款 | 《计划生育技术服务管理条例》（2001-10-01 → 2021-09-09） | 国务院令第 747 号（2021-09-09） |

本模块只判断「被援引法规在援引方当前版本生效日是否处于有效期内」以及「在核验基准日是否已整体废止」，
不判断个案应适用哪部承继规范，不认定瑕疵性质，也不推定应如何补正。
引文逐字取自固定语料 `lexifina/china-law@8cfb75cf` 及国务院令第 747 号官方文本。
-/

namespace CnLaw.Semantics.RepealedRegulationCitations
open CnLaw

/-! ## 一、结构化援引目标与废止依据法源 -/

/-- 五部独立被援引的已废止行政法规身份标识，用于去重检验不同目标而非比较废止日期。 -/
@[legal_auxiliary "五部独立被援引已废止行政法规的显式身份标识枚举，用于结构化记录与目标去重计数"]
inductive RepealedTargetId where
  | enterpriseLegalPersonRegistration
  | companyRegistration
  | regulationFiling
  | illegalFinancialInstitutionsBan
  | familyPlanningTechnicalServices
  deriving DecidableEq, Repr

/-- 结构化援引效力记录：绑定独立目标身份、援引用途、援引方现行版本生效日以及被援引法规的起止效力日期（YYYYMMDD）。 -/
@[legal_model] structure RepealedCitationRecord where
  targetId : RepealedTargetId
  purpose : String
  /-- 援引方现行版本生效日（YYYYMMDD）。 -/
  citingEditionDay : Nat
  /-- 被援引法规最初施行日（YYYYMMDD）。 -/
  targetEffectiveDay : Nat
  /-- 被援引法规整体废止生效日（YYYYMMDD）。 -/
  targetRepealedDay : Nat
  deriving DecidableEq, Repr

@[legal_source] def marketEntityArt55Source : LawSource.SourceText where
  provision := ⟨.pending "行政法规/市场主体登记管理条例" "市场主体登记管理条例",
    "2022-03-01", ArticleId.ordinary 55, "1"⟩
  quotation := "本条例自2022年3月1日起施行。《中华人民共和国公司登记管理条例》、《中华人民共和国企业法人登记管理条例》、《中华人民共和国合伙企业登记管理办法》、《农民专业合作社登记管理条例》、《企业法人法定代表人登记管理规定》同时废止。"

@[legal_source] def filingReviewArt26Source : LawSource.SourceText where
  provision := ⟨.pending "行政法规/法规规章备案审查条例" "法规规章备案审查条例",
    "2024-11-01", ArticleId.ordinary 26, "1"⟩
  quotation := "本条例自2024年11月1日起施行。2001年12月14日国务院发布的《法规规章备案条例》同时废止。"

@[legal_source] def illegalFundraisingArt40Source : LawSource.SourceText where
  provision := ⟨.pending "行政法规/防范和处置非法集资条例" "防范和处置非法集资条例",
    "2021-05-01", ArticleId.ordinary 40, "1"⟩
  quotation := "本条例自2021年5月1日起施行。1998年7月13日国务院发布的《非法金融机构和非法金融业务活动取缔办法》同时废止。"

@[legal_source] def stateCouncilOrder747Source : LawSource.SourceText where
  provision := ⟨.pending "行政法规/国务院关于废止部分行政法规的决定（国务院令第747号）"
    "国务院关于废止部分行政法规的决定", "2021-09-09", ArticleId.body, "1"⟩
  quotation := "为了适应我国人口与经济社会发展的新形势，优化生育政策，促进人口长期均衡发展，根据2021年8月20日第十三届全国人民代表大会常务委员会第三十次会议通过的关于修改人口与计划生育法的决定，国务院决定废止以下行政法规：\n一、计划生育技术服务管理条例（2001年6月13日中华人民共和国国务院令第309号公布　根据2004年12月10日《国务院关于修改〈计划生育技术服务管理条例〉的决定》修订）\n二、社会抚养费征收管理办法（2002年8月2日中华人民共和国国务院令第357号公布）\n三、流动人口计划生育工作条例（2009年5月11日中华人民共和国国务院令第555号公布）\n本决定自公布之日起施行。"

/-! ## 二、五处现行援引方条文与目标效力区间 -/

/-- 《城镇集体所有制企业条例》第 20 条：集体企业终止的注销登记与公告义务，援引《企业法人登记管理条例》（1988-07-01 施行，2022-03-01 废止）。 -/
@[legal_model] def collectiveEnterpriseArt20 : LegalModel RepealedCitationRecord :=
  ⟨{ source := ⟨⟨.pending "行政法规/城镇集体所有制企业条例" "城镇集体所有制企业条例",
                   "2016-02-06", ArticleId.ordinary 20, "1"⟩,
       "集体企业终止，必须依照《中华人民共和国企业法人登记管理条例》的规定办理注销登记并公告。"⟩
     supporting := [⟨marketEntityArt55Source, .relatedProvision,
       "《市场主体登记管理条例》第 55 条自 2022-03-01 起废止《企业法人登记管理条例》（该条例原第 38 条规定自 1988-07-01 起施行）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本条把终止注销登记与公告的程序指向《企业法人登记管理条例》；该条例自 1988-07-01 施行至 2022-03-01 废止。"
     scopeNote := "只核对援引目标身份及其效力区间，不判断个案注销程序是否合规。"
     externalFacts := ["集体企业是否终止、是否已办理注销登记。"] },
   { targetId := .enterpriseLegalPersonRegistration
     purpose := "注销登记"
     citingEditionDay := 20160206
     targetEffectiveDay := 19880701
     targetRepealedDay := 20220301 }⟩

/-- 《废弃电器电子产品回收处理管理条例》第 22 条：从事处理活动的前置登记要求，援引《公司登记管理条例》（1994-07-01 施行，2022-03-01 废止）。 -/
@[legal_model] def weeeArt22 : LegalModel RepealedCitationRecord :=
  ⟨{ source := ⟨⟨.pending "行政法规/废弃电器电子产品回收处理管理条例" "废弃电器电子产品回收处理管理条例",
                   "2019-03-02", ArticleId.ordinary 22, "1"⟩,
       "取得废弃电器电子产品处理资格，依照《中华人民共和国公司登记管理条例》等规定办理登记并在其经营范围中注明废弃电器电子产品处理的企业，方可从事废弃电器电子产品处理活动。"⟩
     supporting := [⟨marketEntityArt55Source, .relatedProvision,
       "《市场主体登记管理条例》第 55 条自 2022-03-01 起废止《公司登记管理条例》（该条例原第 83 条规定自 1994-07-01 起施行）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本条把从事处理活动的前置条件指向《公司登记管理条例》等登记规定；该条例自 1994-07-01 施行至 2022-03-01 废止。"
     scopeNote := "只核对援引目标身份及其效力区间，不判断具体企业是否具备资格。"
     externalFacts := ["是否取得处理资格、登记经营范围是否载明。"] },
   { targetId := .companyRegistration
     purpose := "登记前置"
     citingEditionDay := 20190302
     targetEffectiveDay := 19940701
     targetRepealedDay := 20220301 }⟩

/-- 《规章制定程序条例》第 34 条：规章公布后的备案义务，援引《法规规章备案条例》（2002-01-01 施行，2024-11-01 废止）。 -/
@[legal_model] def ruleMakingArt34 : LegalModel RepealedCitationRecord :=
  ⟨{ source := ⟨⟨.pending "行政法规/规章制定程序条例" "规章制定程序条例",
                   "2018-05-01", ArticleId.ordinary 34, "1"⟩,
       "规章应当自公布之日起30日内，由法制机构依照立法法和《法规规章备案条例》的规定向有关机关备案。"⟩
     supporting := [⟨filingReviewArt26Source, .relatedProvision,
       "《法规规章备案审查条例》第 26 条自 2024-11-01 起废止《法规规章备案条例》（该条例原第 22 条规定自 2002-01-01 起施行）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本条把规章备案的办理依据指向《法规规章备案条例》；该条例自 2002-01-01 施行至 2024-11-01 废止。"
     scopeNote := "只核对援引目标身份及其效力区间，不判断具体规章是否已按期备案。"
     externalFacts := ["规章公布日、报送备案日。"] },
   { targetId := .regulationFiling
     purpose := "备案义务"
     citingEditionDay := 20180501
     targetEffectiveDay := 20020101
     targetRepealedDay := 20241101 }⟩

/-- 《金融机构撤销条例》第 34 条：撤销后非法经营的取缔依据，援引《非法金融机构和非法金融业务活动取缔办法》（1998-07-13 发布施行，2021-05-01 废止）。 -/
@[legal_model] def financialRevocationArt34 : LegalModel RepealedCitationRecord :=
  ⟨{ source := ⟨⟨.pending "行政法规/金融机构撤销条例" "金融机构撤销条例",
                   "2001-12-15", ArticleId.ordinary 34, "1"⟩,
       "被撤销的金融机构在撤销决定生效后非法从事经营活动的，由中国人民银行依照《非法金融机构和非法金融业务活动取缔办法》予以取缔；依照刑法关于非法吸收公众存款罪或者其他罪的规定，依法追究刑事责任；尚不够刑事处罚的，依法给予行政处罚。"⟩
     supporting := [⟨illegalFundraisingArt40Source, .relatedProvision,
       "《防范和处置非法集资条例》第 40 条自 2021-05-01 起废止 1998-07-13 发布施行的《非法金融机构和非法金融业务活动取缔办法》（该办法原第 30 条规定自发布之日起施行）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本条把取缔的实体依据指向《非法金融机构和非法金融业务活动取缔办法》；该办法自 1998-07-13 施行至 2021-05-01 废止。"
     scopeNote := "只核对援引目标身份及其效力区间，不判断个案是否构成非法经营。"
     externalFacts := ["撤销决定是否生效、此后是否非法从事经营活动。"] },
   { targetId := .illegalFinancialInstitutionsBan
     purpose := "取缔依据"
     citingEditionDay := 20011215
     targetEffectiveDay := 19980713
     targetRepealedDay := 20210501 }⟩

/-- 《医疗事故处理条例》第 60 条第 2 款：计划生育技术服务事故的处理范围，援引《计划生育技术服务管理条例》（2001-10-01 施行，2021-09-09 废止）。 -/
@[legal_model] def medicalMalpracticeArt60 : LegalModel RepealedCitationRecord :=
  ⟨{ source := ⟨⟨.pending "行政法规/医疗事故处理条例" "医疗事故处理条例",
                   "2002-09-01", ArticleId.ordinary 60, "2"⟩,
       "县级以上城市从事计划生育技术服务的机构依照《计划生育技术服务管理条例》的规定开展与计划生育有关的临床医疗服务，发生的计划生育技术服务事故，依照本条例的有关规定处理；但是，其中不属于医疗机构的县级以上城市从事计划生育技术服务的机构发生的计划生育技术服务事故，由计划生育行政部门行使依照本条例有关规定由卫生行政部门承担的受理、交由负责医疗事故技术鉴定工作的医学会组织鉴定和赔偿调解的职能；对发生计划生育技术服务事故的该机构及其有关责任人员，依法进行处理。"⟩
     supporting := [⟨stateCouncilOrder747Source, .relatedProvision,
       "国务院令第 747 号自 2021-09-09 公布之日起废止《计划生育技术服务管理条例》（该条例原第 46 条规定自 2001-10-01 起施行）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本条把该类事故纳入处理的适用范围指向《计划生育技术服务管理条例》；该条例自 2001-10-01 施行至 2021-09-09 废止。"
     scopeNote := "只核对援引目标身份及其效力区间，不判断个案事故是否属于医疗事故。"
     externalFacts := ["机构是否从事计划生育技术服务、事故是否发生在该项服务中。"] },
   { targetId := .familyPlanningTechnicalServices
     purpose := "事故处理范围"
     citingEditionDay := 20020901
     targetEffectiveDay := 20011001
     targetRepealedDay := 20210909 }⟩

/-- 五处结构化援引记录总表，用于统一核对目标身份与起止效力边界。 -/
@[legal_auxiliary "集中汇总五处已绑定法源的结构化援引记录，供去重与批量效力判定复用"]
def citingRecords : List RepealedCitationRecord :=
  [collectiveEnterpriseArt20.expected, weeeArt22.expected, ruleMakingArt34.expected,
   financialRevocationArt34.expected, medicalMalpracticeArt60.expected]

/-- 核验基准日：固定镜像 `lexifina/china-law@8cfb75cf` 的现行快照日。 -/
@[legal_auxiliary "记录固定快照核验基准日，避免把判定绑定到运行时钟"]
def asOf : Nat := 20261212

/-! ## 三、通用效力区间判定函数与全称性质 -/

/-- 被援引法规在给定日期 `day` 是否处于有效期内（含施行日，不含废止生效日）。 -/
@[legal_auxiliary "依据结构化记录起止效力日期判断目标法规在指定日期是否在有效期内"]
def targetInForceOn (r : RepealedCitationRecord) (day : Nat) : Bool :=
  decide (r.targetEffectiveDay ≤ day ∧ day < r.targetRepealedDay)

/-- 被援引法规在给定日期 `day` 是否已经整体废止（废止生效日当日及之后）。 -/
@[legal_auxiliary "依据结构化记录废止生效日判断目标法规在指定日期是否已废止"]
def targetRepealedBy (r : RepealedCitationRecord) (day : Nat) : Bool :=
  decide (r.targetRepealedDay ≤ day)

theorem target_in_force_iff (r : RepealedCitationRecord) (day : Nat) :
    targetInForceOn r day = true ↔
      r.targetEffectiveDay ≤ day ∧ day < r.targetRepealedDay := by
  simp [targetInForceOn]

theorem target_repealed_iff (r : RepealedCitationRecord) (day : Nat) :
    targetRepealedBy r day = true ↔ r.targetRepealedDay ≤ day := by
  simp [targetRepealedBy]

/-- 同一日期不可能同时既在有效期内又已废止。 -/
theorem target_in_force_and_repealed_disjoint (r : RepealedCitationRecord) (day : Nat) :
    ¬ (targetInForceOn r day = true ∧ targetRepealedBy r day = true) := by
  simp only [target_in_force_iff, target_repealed_iff]
  omega

/-! ## 四、五处援引的实体与边界证明 -/

/-- 基准日 `asOf` 下，五处现行援引指向的目标法规均已整体废止（且不再处于有效期内）。 -/
theorem all_five_targets_repealed_by_asOf :
    citingRecords.all (fun r => targetRepealedBy r asOf && !targetInForceOn r asOf) = true := by
  decide

/-- 五处援引分别指向五部不同的已废止法规：直接对 `targetId` 去重计数等于 5（前两项同日废止但目标不同）。 -/
theorem five_distinct_repealed_targets :
    (citingRecords.map (·.targetId)).eraseDups.length = 5 := by
  decide

/-- 五处援引在其当前有效版本生效日均落入被援引法规的有效期内（同时核验起日下界与止日上界），
说明失效来自被援引法规此后的整体废止，而非援引方版本生效时即已失效。 -/
theorem all_five_targets_in_force_at_citing_edition :
    citingRecords.all (fun r => targetInForceOn r r.citingEditionDay) = true := by
  decide

/-- 边界对照：被援引法规最初施行日前一日尚未生效。 -/
theorem registration_regulation_not_in_force_before_effective :
    targetInForceOn collectiveEnterpriseArt20.expected 19880630 = false ∧
    targetInForceOn collectiveEnterpriseArt20.expected 19880701 = true := by
  decide

/-- 边界对照：废止日前一日仍在有效期内且未废止。 -/
theorem registration_regulation_in_force_before_repeal :
    targetInForceOn collectiveEnterpriseArt20.expected 20220228 = true ∧
    targetRepealedBy collectiveEnterpriseArt20.expected 20220228 = false := by
  decide

/-- 边界对照：废止生效日当日即退出有效期并进入已废止状态。 -/
theorem registration_regulation_repealed_on_stop_day :
    targetInForceOn collectiveEnterpriseArt20.expected 20220301 = false ∧
    targetRepealedBy collectiveEnterpriseArt20.expected 20220301 = true := by
  decide

/-- 同一目标在废止前一日与废止当日的效力判定相反，说明判定确实随日期翻转。 -/
theorem verdict_depends_on_date :
    targetInForceOn ruleMakingArt34.expected 20241031 = true ∧
    targetRepealedBy ruleMakingArt34.expected 20241031 = false ∧
    targetInForceOn ruleMakingArt34.expected 20241101 = false ∧
    targetRepealedBy ruleMakingArt34.expected 20241101 = true := by
  decide

end CnLaw.Semantics.RepealedRegulationCitations
