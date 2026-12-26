## 土地使用权出让与划拨：进入条件、各方救济与续期边界

模块 CnLaw.Semantics.Administrative.UrbanRealEstate.LandUseGrantAndAllocation，命名空间 CnLaw.Semantics.Administrative.UrbanRealEstate.LandUseGrantAndAllocation。

《中华人民共和国城市房地产管理法》（`cn_04_021`）1994-07-05 通过，经 2007、2009、2019 三次修正，现行 2019-08-26 第三次修正文本自 2020-01-01 施行，全法 73 条。本专题覆盖第二章「房地产开发用地」第 8—24 条（第一节出让第 8—22 条、第二节划拨第 23—24 条），逐字核对中国人大网现行全文与仓库固定镜像 `CnLawNational.N.Administrative.S021`（`i_11`—`i_33`）双向一致。

输出采用 `CnLaw.Organization.FactStatus` 强克莱尼三值语义：negated 主导 and、established 主导 or；「应当」羁束义务与「可以」裁量授权分列；许可审批作必要条件 fail-closed；范围外与开放列举项外返回未定而不编码禁止；金额以整数分比较；第 22 条「届满前一年」复用 `CnLaw.Kernel.TimePeriod.Ymd.subMonthsClamped?` 按公历月回溯十二个月。第 14、19 条国务院授权转致与第 12 条第 2 款直辖市权限转致恒为未定，不臆造内容。

| 条款 | 改变判断的事实 | 定理 |
| --- | --- | --- |
| 第8条 | 出让以国有土地、一定年限、土地使用者支付出让金为定义要素；任一否决即不成立。 | `grantDefinition_iff`, `grantDefinition_negated`, `grantDefinition_provision_article` |
| 第9条 | 城市规划区内集体土地在法律无另有规定时，须经依法征收转为国有土地方可有偿出让；法律另有规定或是否另有规定尚未查明时保持未定，不编码禁止。 | `collectiveGrantPermission_iff`, `collectiveGrantPermission_except`, `collectiveGrantPermission_unknown_expropriation`, `collectiveGrantPermission_unknown_other_law`, `collectiveGrantPermission_negated`, `collectiveGrantPermission_provision_article` |
| 第10条 | 土地利用总体规划、城市规划和年度建设用地计划三项合取，任一否决即否决，缺证保持未定。 | `planningCompliance_iff`, `planningCompliance_negated`, `planningCompliance_provision_article`, `planningCompliance_undetermined_witness` |
| 第11条 | 用于房地产开发时，须按控制指标拟订年度总面积方案并报国务院或省级人民政府批准；非该用途保持未定。 | `annualPlanApproval_iff`, `annualPlanApproval_outside_scope`, `annualPlanApproval_provision_article` |
| 第12条 | 会同拟定、有权政府批准与土地管理部门实施合取；直辖县权限配置转致直辖市人民政府规定，恒未定。 | `grantSchemeImplementation_iff`, `municipalAuthorityRule_undetermined`, `grantSchemeImplementation_provision_article`, `municipalAuthorityRule_provision_article`, `grantSchemeImplementation_undetermined_witness` |
| 第13条 | 一般方式三择一为裁量许可；四类用地有条件时强制拍卖或招标，无条件且不能拍卖招标方可协议；协议出让金低于国家最低价即触发禁止，金额以整数分比较。 | `grantMethodPermission_iff`, `grantMethodPermission_negated`, `restrictedUseMandatoryMethod_iff`, `restrictedUseAgreementPermission_iff`, `agreementMinimumPriceBar_iff`, `agreementMinimumPriceBar_negated`, `agreementMinimumPriceBar_unknown`, `grantMethodPermission_provision_article`, `restrictedUseMandatoryMethod_provision_article`, `restrictedUseAgreementPermission_provision_article`, `agreementMinimumPriceBar_provision_article`, `restrictedUseMandatoryMethod_undetermined_witness`, `restrictedUseAgreementPermission_undetermined_witness` |
| 第14条 | 出让最高年限由国务院规定，本条不提供数值，恒未定。 | `maximumGrantTerm_undetermined`, `maximumGrantTerm_provision_article` |
| 第15条 | 出让须签订书面合同且签约主体为市、县人民政府土地管理部门与土地使用者。 | `writtenGrantContract_iff`, `writtenGrantContract_provision_article`, `writtenGrantContract_undetermined_witness` |
| 第16条 | 按约支付出让金为羁束义务；未按约支付时土地管理部门解除权成立，违约赔偿请求权另以违约事实成立为条件。 | `premiumPaymentDuty_iff`, `premiumPaymentDuty_outside_scope`, `grantorRemedies_components`, `grantorRemedies_damages_iff`, `premiumPaymentDuty_provision_article`, `grantorRemedies_provision_article` |
| 第17条 | 按约支付后依约交付土地；已付而未交付时解除与返还成立，违约赔偿另须核定违约事实。 | `landDeliveryCompliance_iff`, `userRemedies_components`, `userRemedies_rescission_iff`, `landDeliveryCompliance_provision_article`, `userRemedies_provision_article` |
| 第18条 | 改变用途须双同意、变更协议或重签合同择一并相应调整出让金。 | `useChangeCondition_iff`, `useChangeCondition_missing_consent`, `useChangeCondition_provision_article` |
| 第19条 | 出让金须全额上缴财政、列入预算，且投向限于城市基础设施建设或土地开发两类法定专项用途（可单投其一或兼投两者，不得挪作范围外用途）；具体办法转致国务院规定。 | `premiumFiscalCompliance_iff`, `premiumFiscalCompliance_single_authorized_use`, `premiumFiscalCompliance_diverted_negated`, `premiumFiscalCompliance_undetermined_witness`, `premiumUseRegulation_undetermined`, `premiumFiscalCompliance_provision_article`, `premiumUseRegulation_provision_article` |
| 第20条 | 届满前不收回原则与特殊情况公共利益需要的提前收回权限并列；提前收回须依照法律程序并给予相应补偿，补偿基数外部核定。 | `noEarlyRecoveryScope_iff`, `earlyRecoveryAuthority_iff`, `earlyRecoveryCompensation_iff`, `noEarlyRecoveryScope_provision_article`, `earlyRecoveryAuthority_provision_article`, `earlyRecoveryCompensation_provision_article` |
| 第21条 | 土地使用权存续时，土地灭失触发终止、土地未灭失不因本条终止；土地使用权未存续或存续未明时保持未定，其他终止原因不在本条范围。 | `terminationOnLandLoss_iff`, `terminationOnLandLoss_outside_scope`, `terminationOnLandLoss_not_lost`, `terminationOnLandLoss_provision_article` |
| 第22条第1款 | 续期须至迟于届满前一年（按公历月回溯十二个月）申请；及时申请且无公共利益收回情形时应当批准；准予后续签并依规付费。住宅建设用地自动续期另依后法《民法典》第359条第1款。 | `renewalApplicationDeadline_iff`, `renewalApplicationDeadline_boundary`, `renewalApplicationDeadline_missing_date`, `renewalApprovalDuty_iff`, `renewalApprovalDuty_public_interest_except`, `renewalContractDuty_iff`, `renewalApplicationDeadline_provision_article`, `renewalApprovalDuty_provision_article`, `renewalContractDuty_provision_article` |
| 第22条第2款 | 仅在出让合同约定年限已届满且属于非住宅建设用地时，未申请续期或申请未获批准触发国家无偿收回；住宅建设用地届满依后法《民法典》第359条第1款自动续期，未届满或用途未明均保持未定。 | `stateFreeRecovery_iff`, `stateFreeRecovery_negated`, `stateFreeRecovery_residential_undetermined`, `stateFreeRecovery_nonresidential_unapplied`, `stateFreeRecovery_unknown_use`, `stateFreeRecovery_not_expired`, `stateFreeRecovery_undetermined_witness`, `stateFreeRecovery_provision_article` |
| 第23条 | 划拨以县级以上政府依法批准为前提，缴纳补偿安置费后交付或无偿交付择一；无期限限制以法律、行政法规无另行规定为条件。 | `allocationDefinition_iff`, `allocationNoTermLimit_iff`, `allocationNoTermLimit_other_law_except`, `allocationDefinition_provision_article`, `allocationNoTermLimit_provision_article` |
| 第24条 | 法定用地范围、确属必需与县级以上政府批准三项合取；四项列举及法律、行政法规规定的其他用地为开放列举，情形未定时保持未定。 | `allocationPermission_iff`, `allocationPermission_unknown_category`, `allocationPermission_negated_necessity`, `allocationPermission_provision_article` |

### 如何读结果

- 三值未定只表示证据不足或本条不适用，不表示免责或许可；范围外与例外未明情形（如第 9 条法律另有规定或是否另有规定未明、第 11 条非开发用途、第 21 条使用权未存续、第 22 条公共利益收回例外及住宅建设用地届满、第 23 条法律行政法规另有规定）均保持未定。
- 第 13 条协议出让金下限以整数分比较：等于最低价不触发禁止，低于最低价触发禁止；金额或最低价缺证保持未定。第 16、17 条解除与返还、违约赔偿请求权分别锁定，不互相推导。
- 第 22 条续期申请按公历月回溯一年：以 2040-06-30 届满为例，2039-06-30 为最迟申请日，2039-07-01 即逾期；节假日顺延与受理时点由外部规范核定。第 22 条第 2 款无偿收回显式限定为已届满的非住宅建设用地，住宅建设用地使用权期限届满依后法《民法典》第 359 条第 1 款自动续期，本模块在住宅或用途未明情形下返回未定而不直接导出无偿收回。
- 第 24 条四项列举与第（四）项「法律、行政法规规定的其他用地」属开放列举，不建封闭枚举；确属必需与政府批准均为必要条件。国资划拨、征收补偿、闲置土地处置等配套规范留待外部核定。
- 本专题纯粹建模上述条款，不裁断合同效力、登记完成、具体补偿数额、出让金底价或违法批准责任。法大大睿契 MCP 本轮未检出可用法律检索工具，已改用中国人大网现行全文与固定镜像逐字双向核对。
