#!/usr/bin/env python3
"""Generate Lean 4 skeleton modules, kernel proof checks, audit reports, and results/ tables.

Supports --check mode for CI synchronization verification.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import re
import pathlib
import sys
from typing import Any, Dict, List

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from citation_index import INDEX_PATH, render_citation_index  # noqa: E402
from civil_sources import civil_article_counts, civil_modules  # noqa: E402
from civil_structure import structural_references  # noqa: E402
from corpus_checksums import inspect_corpus_paths, read_verified_corpus  # noqa: E402
from corpus_manifest import build_module_name_map, load_corpus_manifest, resolve_module_name  # noqa: E402
from dated_references import repeal_path  # noqa: E402
from law_departments import DEPARTMENT_NAMES  # noqa: E402
import pension_payment_schedule  # noqa: E402
from topic_base import TopicBaseError, topic_merge_base, read_base_file  # noqa: E402
from parsers import (  # noqa: E402
    Article,
    ArticleNumber,
    PINNED_SPANS,
    pinned_article_map,
    ExtractedRef,
    article_label,
    article_parts,
    lean_section_components,
    check_parentheses_balance,
    child_paths,
    extract_refs_for_corpus,
    parse_china_law_dir,
    parse_single_markdown,
    UNNUMBERED_PARSERS,
)


MODULE_NAMES: Dict[str, str] = {
    "litigation_fee_measures": "LitigationFeeMeasures",
    "work_injury_regulation_article_25": "WorkInjuryRegulationArticle25",
    "social_insurance_administration_article_46": "SocialInsuranceAdministrationArticle46",
    "personal_pension_tax_notice": "PersonalPensionTaxNotice",
    "labor_inspection_regulation_article_20": "LaborInspectionRegulationArticle20",
    "beijing_social_insurance_bases_2026": "BeijingSocialInsuranceBases2026",
    "child_labor_prohibition": "ChildLaborProhibition",
    "beijing_pension_adjustment_2025": "BeijingPensionAdjustment2025",
    "heat_prevention_measures": "HeatPreventionMeasures",
    "older_unemployed_pension_notice": "OlderUnemployedPensionNotice",
    "social_insurance_administration_article_18": "SocialInsuranceAdministrationArticle18",
    "foreign_worker_insurance": "ForeignWorkerInsurance",
    "work_injury_regulation_article_37": "WorkInjuryRegulationArticle37",
    "work_injury_regulation_article_64": "WorkInjuryRegulationArticle64",
    "wage_payment": "WagePayment",
    "collective_contract_rules": "CollectiveContractRules",
    "social_insurance_handling_article_26": "SocialInsuranceHandlingArticle26",
    "iit_transition_notice": "IitTransitionNotice",
    "social_insurance_handling_article_20": "SocialInsuranceHandlingArticle20",
    "social_insurance_handling_article_55": "SocialInsuranceHandlingArticle55",
    "social_insurance_administration_article_24": "SocialInsuranceAdministrationArticle24",
    "medical_security_fund_regulation": "MedicalSecurityFundRegulation",
    "shanghai_resident_pension_measures": "ShanghaiResidentPensionMeasures",
    "public_institution_personnel": "PublicInstitutionPersonnel",
    "public_institution_personnel_article_14": "PublicInstitutionPersonnelArticle14",
    "construction_wage_guarantee": "ConstructionWageGuarantee",
    "public_institution_absence": "PublicInstitutionAbsence",
    "public_institution_article_16": "PublicInstitutionArticle16",
    "labor_inspection_regulation_article_17": "LaborInspectionRegulationArticle17",
    "illegal_employment_compensation": "IllegalEmploymentCompensation",
    "social_insurance_administration_article_31": "SocialInsuranceAdministrationArticle31",
    "pension_fund_investment": "PensionFundInvestment",
    "administrative_penalty_law": "AdministrativePenaltyLaw",
    "legal_aid_law": "LegalAidLaw",
    "shanghai_enterprise_pension_notice": "ShanghaiEnterprisePensionNotice",
    pension_payment_schedule.CORPUS_ID: "EmployeePensionDecision",
    "pension_system_transition": "PensionSystemTransition",
    "shanghai_resident_pension_implementation": "ShanghaiResidentPensionImplementation",
    "shenzhen_wage_payment": "ShenzhenWagePayment",
    "shanghai_resident_pension_subsidy": "ShanghaiResidentPensionSubsidy",
    "social_insurance_law": "SocialInsuranceLaw",
    "enterprise_pension_survivor_measures": "EnterprisePensionSurvivorMeasures",
    "occupational_annuity_measures": "OccupationalAnnuityMeasures",
    "social_insurance_law_implementation": "SocialInsuranceLawImplementation",
    "social_insurance_fund_advance_measures": "SocialInsuranceFundAdvanceMeasures",
    "unemployment_insurance_regulation": "UnemploymentInsuranceRegulation",
    "work_injury_regulation_article_34": "WorkInjuryRegulationArticle34",
    "work_injury_regulation_article_35": "WorkInjuryRegulationArticle35",
    "work_injury_regulation_articles_39_41": "WorkInjuryRegulationArticles39To41",
    "work_injury_regulation_article_44": "WorkInjuryRegulationArticle44",
    "work_injury_regulation_article_43": "WorkInjuryRegulationArticle43",
    "unemployment_benefit_measures": "UnemploymentBenefitMeasures",
    "disability_allowance_measures": "DisabilityAllowanceMeasures",
    "personal_pension_measures": "PersonalPensionMeasures",
    "personal_pension_withdrawal_notice": "PersonalPensionWithdrawalNotice",
    "insurance_law_2015_article_56": "InsuranceLawArticle56",

    "consumer_protection_law": "ConsumerProtectionLaw",
    "consumer_protection_impl": "ConsumerProtectionImpl",
    "legislation_law": "LegislationLaw",
    "legislation_law_2015": "LegislationLaw2015",
    "labor_law": "LaborLaw",
    "work_time_wage_conversion_2025": "WorkTimeWageConversion2025",
    "labor_contract_law": "LaborContractLaw",
    "labor_contract_law_2007": "LaborContractLaw2007",
    "labor_contract_law_impl": "LaborContractLawImpl",
    "labor_dispatch_interim_rules": "LaborDispatchInterimRules",
    "labor_arbitration_law": "LaborArbitrationLaw",
    "labor_arbitration_case_rules": "LaborArbitrationCaseRules",
    "migrant_worker_wage_payment_regulation": "MigrantWorkerWagePaymentRegulation",
    "sme_payment_regulation": "SmePaymentRegulation",
    "private_fund_regulation": "PrivateFundRegulation",
    "network_data_security_regulation": "NetworkDataSecurityRegulation",
    "enterprise_annuity_fund": "EnterpriseAnnuityFund",
    "enterprise_annuity_measures": "EnterpriseAnnuityMeasures",
    "annual_leave_regulation": "AnnualLeaveRegulation",
    "women_workers_protection": "WomenWorkersProtection",
    "annual_leave_measures": "AnnualLeaveMeasures",
    "medical_leave_regulation": "MedicalLeaveRegulation",
    "gradual_retirement_decision": "GradualRetirementDecision",
    "flexible_retirement_interim_measures": "FlexibleRetirementInterimMeasures",
    "pension_transfer_measures": "PensionTransferMeasures",
    "pension_transfer_opinions": "PensionTransferOpinions",
    "income_tax_law": "IncomeTaxLaw",
    "income_tax_impl": "IncomeTaxImpl",
    "road_traffic_safety_law": "RoadTrafficSafetyLaw",
    "road_traffic_safety_law_impl": "RoadTrafficSafetyLawImpl",
    "civil_code_general": "CivilCodeGeneral",
    "civil_code_personality": "CivilCodePersonality",
    "civil_code_family": "CivilCodeFamily",
    "civil_code_tort": "CivilCodeTort",
    "civil_code_supplementary": "CivilCodeSupplementary",
    "civil_code_property": "CivilCodeProperty",
    "civil_code_contracts": "CivilCodeContracts",
    "civil_code_succession": "CivilCodeSuccession",
    "civil_code_succession_interp1": "CivilCodeSuccessionInterp1",
    "enterprise_bankruptcy_law": "EnterpriseBankruptcyLaw",
    "bankruptcy_interp2": "BankruptcyInterp2",
    "online_judicial_auction": "OnlineJudicialAuction",
    "bankruptcy_pending_cases": "BankruptcyPendingCases",
    "company_law": "CompanyLaw",
    "criminal_law_general": "CriminalLawGeneral",
    "labor_dispute_interp1": "LaborDisputeInterp1",
    "labor_dispute_interp2": "LaborDisputeInterp2",
    "public_institution_service_reply": "PublicInstitutionServiceReply",
    "trade_union_law_interp": "TradeUnionLawInterp",
    "work_injury_admin_interp": "WorkInjuryAdminInterp",
    "work_injury_regulation_articles_26_28": "WorkInjuryRegulationArticles26To28",
    "work_injury_regulation_article_17": "WorkInjuryRegulationArticle17",
    "public_institution_personnel_interp": "PublicInstitutionPersonnelInterp",
    "beneficial_ownership_measures": "BeneficialOwnershipMeasures",
    "public_fund_operation_measures": "PublicFundOperationMeasures",
    "cac_cross_border_flows_2024": "CacCrossBorderFlows2024",
}

MODULE_NAMES.update(civil_modules())

# Curated semantic & legislative faults proved in CnLaw/Semantics/*.lean.
# Every lean_decl and lean_file here MUST correspond to a compiled Lean declaration.
SEMANTIC_FAULTS: List[Dict[str, Any]] = [
    {
        "seed": "labor-47-non-monotone-cliff",
        "family": "logic",
        "kind": "non-monotone-cliff",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "legislativeDefect",
        "citation_zh": "《劳动合同法》第四十七条第二款",
        "provision_id": "/cn/law/labor_contract_law/art47/p2",
        "words": "劳动者月工资高于用人单位所在直辖市、设区的市级人民政府公布的本地区上年度职工月平均工资三倍的，向其支付经济补偿的标准按职工月平均工资三倍的数额支付，向其支付经济补偿的年限最高不超过十二年。",
        "target_citation": "《劳动合同法》第四十七条第一款",
        "explanation_zh": "“三倍社平工资”与“十二年上限”双封顶在同一阈值处同时触发且缺乏过渡，导致工龄超过12年的劳动者在月薪跨过3倍社平（多1元）时，经济补偿金与违法解除赔偿金（2N）发生断崖式暴跌（20年工龄少拿24万元，2N少拿48万元）。",
        "explanation_en": "Simultaneous triggering of the 3x local average wage cap and the 12-year tenure cap causes a severe non-monotonicity cliff: earning 1 RMB above 3x average wage cuts severance for >12y tenure.",
        "lean_decl": "CnLaw.Semantics.LaborContract.severance_non_monotone_cliff",
        "lean_file": "CnLaw/Semantics/Social/LaborContract/Basic.lean",
        "featured": True,
    },
    {
        "seed": "labor-19-probation-cliff",
        "family": "logic",
        "kind": "step-jump",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "constructiveLeave",
        "citation_zh": "《劳动合同法》第十九条第一款",
        "provision_id": "/cn/law/labor_contract_law/art19/p1",
        "words": "劳动合同期限三个月以上不满一年的，试用期不得超过一个月；劳动合同期限一年以上不满三年的，试用期不得超过二个月；三年以上固定期限和无固定期限的劳动合同，试用期不得超过六个月。",
        "target_citation": "",
        "explanation_zh": "三年临界点处存在阶梯跳变：35个月合同试用期上限为2个月，36个月合同试用期上限骤增至6个月，实践中常诱发企业刻意签36个月合同以换取超长试用期。",
        "explanation_en": "Step jump at the 36-month boundary: maximum probation leaps from 2 months (35-month contract) to 6 months (36-month contract).",
        "lean_decl": "CnLaw.Semantics.LaborContract.probation_cliff_at_36_months",
        "lean_file": "CnLaw/Semantics/Social/LaborContract/Basic.lean",
        "featured": False,
    },
    {
        "seed": "labor-20-vs-impl-15-probation-wage",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《劳动合同法》第二十条与《劳动合同法实施条例》第十五条",
        "provision_id": "/cn/law/labor_contract_law/art20",
        "words": "劳动者在试用期的工资不得低于本单位相同岗位最低档工资或者劳动合同约定工资的百分之八十，并不得低于用人单位所在地的最低工资标准。 / 劳动者在试用期的工资不得低于本单位相同岗位最低档工资的80%或者不得低于劳动合同约定工资的80%，并不得低于用人单位所在地的最低工资标准。",
        "target_citation": "《劳动合同法实施条例》第十五条",
        "explanation_zh": "上位法第二十条“百分之八十”是否修饰“相同岗位最低档工资”存在宽域/窄域句法歧义，下位《实施条例》第十五条采宽域双80%后相对第二十条窄域字面解读在同岗主导区间严格降低底线；同时两处条文中的“不得低于A或者B”均未明示取就低(min)还是就高(max)，同案算例底线在8,000/10,000/12,000元间分裂。",
        "explanation_en": "Syntactic scope ambiguity in Art. 20 over whether '80%' modifies the lowest same-position wage—resolved by Impl. Reg. Art. 15 toward the lower dual-80% reading—combined with unresolved 'or' (min vs. max) ambiguity creates a 50% floor split in the worked example (8,000 vs. 10,000 vs. 12,000 RMB).",
        "lean_decl": "CnLaw.Semantics.LaborContract.probation_wage_hierarchy_downgrade",
        "lean_file": "CnLaw/Semantics/Social/LaborContract/Basic.lean",
        "featured": False,
    },
    {
        "seed": "labor-14-second-term-split",
        "family": "logic",
        "kind": "judicial-split",
        "basis": "proved",
        "reviewStatus": "underReview",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《劳动合同法》第十四条第二款第（三）项",
        "provision_id": "/cn/law/labor_contract_law/art14/p2",
        "words": "连续订立二次固定期限劳动合同，且劳动者没有本法第三十九条和第四十条第一项、第二项规定的情形，续订劳动合同的。",
        "target_citation": "《劳动合同法》第四十四条第（一）项",
        "explanation_zh": "保留两种旧解读的条件证明，作为历史对照。最高法2024年典型案例及法释〔2025〕12号第10、11条已回应主要续订场景；现行模型依施行日期和个案适用条件验证劳动者的请求。具体时际边界和救济仍须核实。见 #239。",
        "explanation_en": "The two readings remain as a historical comparison. The SPC's 2024 typical case and Arts. 10–11 of its 2025 Interpretation II address the main renewal scenario. The current model checks the date and applicability before assessing the employee's request. Temporal boundaries and remedies need case evidence. See #239.",
        "lean_decl": "CnLaw.Semantics.LaborContract.art14_interpretation_divergence",
        "lean_file": "CnLaw/Semantics/Social/LaborContract/Basic.lean",
        "featured": False,
    },
    {
        "seed": "labor-40-vs-impl-20-notice-base",
        "family": "logic",
        "kind": "cross-statute-mismatch",
        "basis": "proved",
        "reviewStatus": "underReview",
        "taxonomy": "legislativeDefect",
        "citation_zh": "《劳动合同法实施条例》第二十条",
        "provision_id": "/cn/reg/labor_contract_law_impl/art20",
        "words": "用人单位依照劳动合同法第四十条的规定，选择额外支付劳动者一个月工资解除劳动合同的，其额外支付的工资应当按照该劳动者上一个月的工资标准确定。",
        "target_citation": "《劳动合同法》第四十七条第三款",
        "explanation_zh": "定理比较第40条解除时的代通知金（实施条例第20条）与第47条第3款的经济补偿月工资。上月8,000元、此前11个月每月16,000元时，两种基数不同。两条分别规范不同给付；是否有实务错配及其成因仍待案例复核。",
        "explanation_en": "Notice pay on termination under Art. 40 uses the last month's wage under Implementing Regulation Art. 20. Severance under Art. 47(3) uses an average. With RMB 8,000 in the last month and RMB 16,000 in each of the preceding eleven, the bases differ. The payments have different purposes. Any adverse practice and its cause require case evidence.",
        "lean_decl": "CnLaw.Semantics.LaborContract.notice_pay_base_divergence",
        "lean_file": "CnLaw/Semantics/Social/LaborContract/Basic.lean",
        "featured": False,
    },
    {
        "seed": "tax-bonus-six-cliffs",
        "family": "logic",
        "kind": "non-monotone-cliff",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "legislativeDefect",
        "citation_zh": "财政部 税务总局公告2023年第30号 / 财税〔2018〕164号（衔接《个人所得税法》第三条）",
        "provision_id": "/cn/norm/mof_sta_2023_30/art1",
        "words": "一、居民个人取得全年一次性奖金，符合《国家税务总局关于调整个人取得全年一次性奖金等计算征收个人所得税方法问题的通知》（国税发〔2005〕9号）规定的，不并入当年综合所得，以全年一次性奖金收入除以12个月得到的数额，按照本公告所附按月换算后的综合所得税率表，确定适用税率和速算扣除数，单独计算纳税。计算公式为：应纳税额＝全年一次性奖金收入×适用税率－速算扣除数……三、本公告执行至2027年12月31日。",
        "target_citation": "《个人所得税法》第三条第（一）项及个人所得税税率表一",
        "explanation_zh": "财政部、税务总局公告2023年第30号是税收规范性文件，执行至2027年12月31日。居民个人选择全年一次性奖金单独计税时，模型在3.6万、14.4万、30万、42万、66万、96万元六个边界各证明一组反例：奖金增加1元，税后奖金减少。",
        "explanation_en": "MOF/STA Announcement No. 30 of 2023 is a tax policy instrument effective through 31 December 2027. When a resident elects separate taxation of the annual bonus, a one-yuan increase at each of six thresholds (RMB 36,000, 144,000, 300,000, 420,000, 660,000 and 960,000) reduces the after-tax bonus in the model.",
        "lean_decl": "CnLaw.Semantics.IncomeTax.bonus_all_six_cliffs",
        "lean_file": "CnLaw/Semantics/Economic/Taxation/IncomeTax.lean",
        "featured": True,
    },
    {
        "seed": "tax-bonus-negative-base-trap",
        "family": "logic",
        "kind": "option-trap",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《个人所得税法》第六条第一款第（一）项与财政部 税务总局公告2023年第30号第二条",
        "provision_id": "/cn/law/income_tax_law/art6/p1",
        "words": "居民个人的综合所得，以每一纳税年度的收入额减除费用六万元以及专项扣除、专项附加扣除和依法确定的其他扣除后的余额，为应纳税所得额。",
        "target_citation": "《个人所得税法》第三条第（一）项",
        "explanation_zh": "仅凭工资低于全年扣除总额，无法判断全年一次性奖金单独计税是否更贵。假设居民个人符合两种计税方式的适用条件，全年仅有工资5万元和奖金3万元，扣除合计8.4万元。模型算得全年应纳税额为单独计税900元、并入综合所得计税0元。若另有劳务报酬，两种方式的税额可能相同，单独计税也可能更低。建议汇算申报时自动比较两种税额，默认选择税额较低的方式。",
        "explanation_en": "Salary below annual deductions alone does not tell us whether taxing a year-end bonus separately costs more. Suppose a resident individual qualifies for both methods and has only 50,000 yuan in salary and a 30,000 yuan annual lump-sum bonus, with annual deductions of 84,000 yuan. The model gives total annual tax of 900 yuan if the bonus is taxed separately and zero if included in comprehensive income. With additional income from personal services, the two totals may be equal or separate taxation may cost less. We recommend that the annual filing system compare both amounts automatically and default to the lower tax.",
        "lean_decl": "CnLaw.Semantics.IncomeTax.separate_tax_negative_base_trap",
        "lean_file": "CnLaw/Semantics/Economic/Taxation/IncomeTax.lean",
        "featured": False,
    },
    {
        "seed": "civil-1121-simultaneous-death-gap",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "underReview",
        "taxonomy": "legislativeDefect",
        "citation_zh": "《民法典》第一千一百二十一条第二款",
        "provision_id": "/cn/law/civil_code_succession/art1121/p2",
        "words": "相互有继承关系的数人在同一事件中死亡，难以确定死亡时间的，推定没有其他继承人的人先死亡。都有其他继承人，辈份不同的，推定长辈先死亡；辈份相同的，推定同时死亡，相互不发生继承。",
        "target_citation": "《民法典》第一千一百六十条",
        "explanation_zh": "按一方无其他继承人、另一方有的对读，成对模型在双方均无其他继承人时返回未确定。先前的“互推先死”来自忽略对方状态的旧编码。",
        "explanation_en": "Under the paired reading, the model leaves the order undetermined when neither person has another heir. The former mutual-predecease result came from an encoding that ignored the other person's status.",
        "lean_decl": "CnLaw.Semantics.Succession.art1121_literal_none_iff",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Succession/Basic.lean",
        "featured": True,
    },
    {
        "seed": "civil-1121-non-transitive-kinship",
        "family": "logic",
        "kind": "partial-order-deadlock",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《民法典》第一千一百二十一条第二款",
        "provision_id": "/cn/law/civil_code_succession/art1121/p2",
        "words": "相互有继承关系的数人在同一事件中死亡，难以确定死亡时间的，推定没有其他继承人的人先死亡。",
        "target_citation": "《民法典》第一千一百二十七条",
        "explanation_zh": "夫妻与妻母同一事故死亡且先后难明时，按两种假设计算夫妻各自是否有“其他继承人”，可以得出不同的成对推定。具体亲属关系和继承资格是模型输入。",
        "explanation_en": "For spouses and the wife's mother dying in one incident with indeterminate times of death, two scopes for counting other heirs can yield different pairwise presumptions for the spouses under the stated family facts.",
        "lean_decl": "CnLaw.Semantics.Succession.art1121_three_person_heir_scope_divergence",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Succession/Basic.lean",
        "featured": False,
    },
    {
        "seed": "civil-1142-same-day-will-tie",
        "family": "logic",
        "kind": "partial-order-deadlock",
        "basis": "proved",
        "reviewStatus": "underReview",
        "taxonomy": "legislativeDefect",
        "citation_zh": "《民法典》第一千一百四十二条第三款",
        "provision_id": "/cn/law/civil_code_succession/art1142/p3",
        "words": "立有数份遗嘱，内容相抵触的，以最后的遗嘱为准。",
        "target_citation": "《民法典》第一千一百三十四条至第一千一百三十七条",
        "explanation_zh": "第1142条第3款依设立先后处理抵触遗嘱。模型中的两份遗嘱日期相同、受益人不同，只按年、月、日比较，两种排序方向均为假。真实先后可由其他证据查明；证据穷尽后仍无法排序时如何处理，有待判例与解释复核。",
        "explanation_en": "Article 1142(3) gives priority to the last conflicting will. In the two modeled wills the dates coincide and beneficiaries differ, so neither compares as later by calendar date alone. Other evidence may establish execution order. Treatment when the evidence still cannot resolve that order is under review.",
        "lean_decl": "CnLaw.Semantics.Succession.art1142_same_day_wills_no_unique_latest",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Succession/Basic.lean",
        "featured": False,
    },
    {
        "seed": "civil-1124-silence-asymmetry",
        "family": "logic",
        "kind": "asymmetric-default",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "constructiveLeave",
        "citation_zh": "《民法典》第一千一百二十四条第一款、第二款",
        "provision_id": "/cn/law/civil_code_succession/art1124",
        "words": "继承开始后，继承人放弃继承的，应当在遗产处理前，以书面形式作出放弃继承的表示；没有表示的，视为接受继承。受遗赠人应当在知道受遗赠后六十日内，作出接受或者放弃受遗赠的表示；到期没有表示的，视为放弃受遗赠。",
        "target_citation": "《民法典》第一千一百二十三条",
        "explanation_zh": "同为“沉默（继承人遗产处理前未作书面放弃表示 vs 受遗赠人知道受遗赠后60日内未作表示）”，前者推定为“接受继承”，而后者推定为“放弃受遗赠”，属于立法者刻意设计的不对称缺省规则；在实务中极易导致受遗赠人因不了解60日除斥期间而丧失权益。",
        "explanation_en": "Identical silence triggers opposite statutory defaults: acceptance for heirs (Art. 1124(1)) versus renunciation after 60 days for legatees (Art. 1124(2)).",
        "lean_decl": "CnLaw.Semantics.Succession.art1124_silence_asymmetry",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Succession/Basic.lean",
        "featured": False,
    },
    {
        "seed": "civil-1128-subrogation-depth-asymmetry",
        "family": "logic",
        "kind": "asymmetric-default",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "constructiveLeave",
        "citation_zh": "《民法典》第一千一百二十八条第一款、第二款",
        "provision_id": "/cn/law/civil_code_succession/art1128",
        "words": "被继承人的子女先于被继承人死亡的，由被继承人的子女的直系晚辈血亲代位继承。被继承人的兄弟姐妹先于被继承人死亡的，由被继承人的兄弟姐妹的子女代位继承。",
        "target_citation": "《民法典》第一千一百二十七条",
        "explanation_zh": "直系卑亲属代位继承不限代际深度（孙辈、曾孙辈均可），而兄弟姐妹（第二顺序）代位继承严格截断于第一代（仅限外甥/外甥女、侄子/侄女，不含再下一代），形成代位递归深度的结构性不对称。",
        "explanation_en": "Direct-line subrogation recurses indefinitely down lineal descendants (Art. 1128(1)), whereas collateral subrogation terminates strictly at depth 1 (nieces/nephews only, Art. 1128(2)).",
        "lean_decl": "CnLaw.Semantics.Succession.art1128_subrogation_depth_asymmetry",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Succession/Basic.lean",
        "featured": False,
    },
    {
        "seed": "bankruptcy-64-secured-voter-amount",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《企业破产法》第六十四条第一款（结合第五十九条第三款）",
        "provision_id": "/cn/law/enterprise_bankruptcy_law/art64/p1",
        "words": "债权人会议的决议，由出席会议的有表决权的债权人过半数通过，并且其所代表的债权额占无财产担保债权总额的二分之一以上。但是，本法另有规定的除外。",
        "target_citation": "《企业破产法》第五十九条第三款",
        "explanation_zh": "依第59条第3款，担保债权人仅对和解协议、破产财产分配方案两项不享有表决权，对其余事项照常表决；但第64条第1款债权额门槛的分母只有“无财产担保债权总额”。“其所代表的债权额”若按字面计入担保债权人的债权额，则无担保债权人全体反对的决议仍可通过，且“所占比例”可超过100%；若仅计无担保债权额，则担保债权人的表决权只剩人头意义。两种解读对同一表决结果结论相反。",
        "explanation_en": "Secured creditors may vote on most matters (Art. 59(3)), yet the Art. 64(1) amount threshold is measured only against total unsecured claims. Counting secured yes-votes in the numerator lets a resolution pass with zero unsecured support at a ratio above 100%; excluding them reverses the outcome.",
        "lean_decl": "CnLaw.Semantics.Bankruptcy.art64_secured_voter_amount_divergence",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean",
        "featured": True,
    },
    {
        "seed": "bankruptcy-43-pay-as-you-go-path-dependence",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《企业破产法》第四十三条第一款、第二款",
        "provision_id": "/cn/law/enterprise_bankruptcy_law/art43",
        "words": "破产费用和共益债务由债务人财产随时清偿。债务人财产不足以清偿所有破产费用和共益债务的，先行清偿破产费用。",
        "target_citation": "《企业破产法》第四十一条、第四十二条",
        "explanation_zh": "第1款要求破产费用和共益债务“随时清偿”，第2款又要求财产不足时“先行清偿破产费用”。若共益债务先到期并已随时清偿，其后才发现财产不足以支付破产费用，则破产费用的受偿额低于第2款的静态顺位结果（算例：少受偿40万元）；条文未规定已随时清偿的共益债务应否追回，清偿结果取决于债务到期的先后。",
        "explanation_en": "Art. 43(1) requires bankruptcy expenses and common-benefit debts to be paid as they fall due, while Art. 43(2) ranks expenses first on shortfall. If a common-benefit debt is paid before the shortfall emerges, expenses recover less than the static priority result; the text is silent on clawback.",
        "lean_decl": "CnLaw.Semantics.Bankruptcy.art43_pay_as_you_go_path_dependence",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean",
        "featured": False,
    },
    {
        "seed": "bankruptcy-113-exec-wage-literal-replacement",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "underReview",
        "taxonomy": "legislativeDefect",
        "citation_zh": "《企业破产法》第一百一十三条第三款",
        "provision_id": "/cn/law/enterprise_bankruptcy_law/art113/p3",
        "words": "破产企业的董事、监事和高级管理人员的工资按照该企业职工的平均工资计算。",
        "target_citation": "《企业破产法》第一百一十三条第一款第（一）项",
        "explanation_zh": "对普通欠薪，按企业职工平均工资替换低于平均的月工资会得到高于实际欠薪的数值；按该数额核定债权的实务依据待复核（#239）。《破产法规定（二）》第24条第3款已明确处理返还指定工资性收入后形成的债权，超出职工平均工资的部分可以作为普通破产债权清偿。",
        "explanation_en": "For ordinary arrears, substituting the enterprise average for a below-average wage yields a modeled value above the actual arrears. Its use in practice is under review (#239). Article 24(3) of Bankruptcy Interpretation II governs claims arising from the specified returned wage income and permits the excess over average employee wages to rank as ordinary debt.",
        "lean_decl": "CnLaw.Semantics.Bankruptcy.art113_exec_wage_literal_exceeds_actual_debt",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean",
        "featured": False,
    },
    {
        "seed": "bankruptcy-31-32-window-acceptance-anchor",
        "family": "logic",
        "kind": "step-jump",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "constructiveLeave",
        "citation_zh": "《企业破产法》第三十一条、第三十二条",
        "provision_id": "/cn/law/enterprise_bankruptcy_law/art31",
        "words": "人民法院受理破产申请前一年内，涉及债务人财产的下列行为，管理人有权请求人民法院予以撤销：……人民法院受理破产申请前六个月内，债务人有本法第二条第一款规定的情形，仍对个别债权人进行清偿的，管理人有权请求人民法院予以撤销。但是，个别清偿使债务人财产受益的除外。",
        "target_citation": "《企业破产法》第十条",
        "explanation_zh": "撤销权临界期自“受理破产申请”之日而非“提出破产申请”之日向前回溯，属立法选定的固定期间阶梯；但其副作用是：同一行为、同一申请日，仅因受理裁定作出的迟早不同，可撤销性即发生翻转（算例：行为后第350日申请，第360日受理可撤销，第370日受理则不可撤销），申请审查阶段的拖延会使临近期满的行为脱离撤销范围。",
        "explanation_en": "The avoidance look-back periods run backward from the court's acceptance of the petition, not from its filing. With the act and filing date fixed, a later acceptance ruling alone flips an act from avoidable to unavoidable, so delay during petition review lets near-expiry transfers escape.",
        "lean_decl": "CnLaw.Semantics.Bankruptcy.avoidance_lost_by_acceptance_delay",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean",
        "featured": False,
    },
    {
        "seed": "company-265-controlling-shareholder-half-gap",
        "family": "logic",
        "kind": "boundary-gap",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "legislativeDefect",
        "citation_zh": "《公司法》第二百六十五条第（二）项",
        "provision_id": "/cn/law/company_law/art265",
        "words": "（二）控股股东，是指其出资额占有限责任公司资本总额超过百分之五十或者其持有的股份占股份有限公司股本总额超过百分之五十的股东；出资额或者持有股份的比例虽然低于百分之五十，但依其出资额或者持有的股份所享有的表决权已足以对股东会的决议产生重大影响的股东。",
        "target_citation": "",
        "explanation_zh": "2023年修法将控股股东绝对持股门槛由2018年第216条第（二）项“50%以上”收紧为“超过50%”，后段则将“不足50%”改写为“低于50%”（仍为严格小于50%）。按严格字面文义，持股恰好50%且对股东会决议具重大影响的股东在两段之间落空（算例：49%构成、50%不构成、51%恢复）。",
        "explanation_en": "The 2023 revision tightened Art. 265(2)'s first prong from '>=50%' (2018 Art. 216(2)) to '>50%' while rewriting 'less than 50%' as 'below 50%' (still strictly '<50%'). Literally read, an exact 50% stake with material voting influence fits neither prong (49% qualifies, 50% drops out, 51% qualifies again).",
        "lean_decl": "CnLaw.Semantics.CompanyLaw.art265_non_monotone_at_half",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Company/Basic.lean",
        "featured": True,
    },
    {
        "seed": "company-252-capital-default-penalty-inversion",
        "family": "logic",
        "kind": "penalty-inversion",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "legislativeDefect",
        "citation_zh": "《公司法》第二百五十二条",
        "provision_id": "/cn/law/company_law/art252",
        "words": "公司的发起人、股东虚假出资，未交付或者未按期交付作为出资的货币或者非货币财产的，由公司登记机关责令改正，可以处以五万元以上二十万元以下的罚款；情节严重的，处以虚假出资或者未出资金额百分之五以上百分之十五以下的罚款；对直接负责的主管人员和其他直接责任人员处以一万元以上十万元以下的罚款。",
        "target_citation": "",
        "explanation_zh": "一般情形罚款为5万至20万元（用“可以”），情节严重改按未出资额5%至15%处罚而未设保底额，形成法定区间顺位倒挂：未出资低于333,333.34元时，情节严重上限低于一般下限（算例：10万元对应5,000–1.5万元 < 5万元）；低于1,333,333.34元时，上限仍低于一般上限。",
        "explanation_en": "Art. 252 sets a 50,000–200,000 RMB range (with 'may') for ordinary defaults but switches to an unfloored 5%–15% range for 'serious' cases, creating a statutory range inversion below 1,333,333.34 RMB (and below 333,333.34 RMB the serious ceiling lies strictly below the ordinary 50k floor).",
        "lean_decl": "CnLaw.Semantics.CompanyLaw.art252_disjoint_penalty_inversion",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Company/Basic.lean",
        "featured": True,
    },
    {
        "seed": "company-52-66-forfeiture-denominator-and-backfill-gap",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "underReview",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《公司法》第五十二条第二款（结合第六十六条第三款）",
        "provision_id": "/cn/law/company_law/art52/p2",
        "words": "依照前款规定丧失的股权应当依法转让，或者相应减少注册资本并注销该股权；六个月内未转让或者注销的，由公司其他股东按照其出资比例足额缴纳相应出资。",
        "target_citation": "《公司法》第六十六条第三款",
        "explanation_zh": "原条件定理证明：若失权股权仍留在第66条第3款分母内，失权超1/3时其余股东全票也达不到2/3。经社区法学复核（#160、#169），国家市场监管总局国市监注发〔2026〕5号附件2《经营主体登记提交材料规范（2026年版）》第9页第3项（7）③已明确自2026年5月1日起，失权减资决议扣除失权股权、以剩余有效表决权计三分之二（章程另有规定的从其规定），多解释模型已证明该死锁在现行登记口径下不稳健（art52_art66_deadlock_not_robust），故本项移入待复核；第52条第2款按比例补缴的分母重归一化与按分最大余数法尾差规则仍留待后续司法解释与案例复核。",
        "explanation_en": "The original conditional theorem proved that if forfeited equity remained in the Art. 66(3) denominator, >1/3 forfeiture would block unanimous consent. Following doctrinal review (#160, #169), SAMR Notice GuoshijianzhuFa [2026] No. 5 Annex 2 (p. 9, item 3(7)③, effective 1 May 2026) specifies excluding forfeited equity and computing the 2/3 threshold over remaining voting rights unless the articles provide otherwise; the multi-interpretation model proves the deadlock is not robust under current registration practice (art52_art66_deadlock_not_robust), so this entry is moved to underReview while the Art. 52(2) pro-rata backfill denominator and fen-remainder rules remain open for judicial review.",
        "lean_decl": "CnLaw.Semantics.CompanyLaw.art52_art66_reduction_deadlock_if_unadjusted",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Company/Basic.lean",
        "featured": False,
    },
    {
        "seed": "company-15-all-recused-empty-set-gap",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《公司法》第十五条第三款（联动《民法典担保制度解释》第十条）",
        "provision_id": "/cn/law/company_law/art15/p3",
        "words": "前款规定的股东或者受前款规定的实际控制人支配的股东，不得参加前款规定事项的表决。该项表决由出席会议的其他股东所持表决权的过半数通过。",
        "target_citation": "《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》第十条",
        "explanation_zh": "公司为唯一股东（含第92条一人股份公司）担保，或为实际控制人担保且全部股东均受该实际控制人支配时，全体股东均须回避，“其他股东”为空集，内部表决规则恒无法通过（对外合同效力另受善意规则约束）；2020年《担保制度解释》第10条仅覆盖一人有限责任公司，尚未涵盖一人股份公司与上述全员回避的实际控制人担保情形。",
        "explanation_en": "When a company guarantees its sole shareholder (including a one-person JSC under Art. 92) or guarantees its actual controller while all shareholders are controlled by that controller, all holders must recuse and 'other shareholders' is empty, so internal voting never passes (external validity remains governed by good-faith rules); Art. 10 of the 2020 Security Interpretation covers only one-person LLCs.",
        "lean_decl": "CnLaw.Semantics.CompanyLaw.art15_empty_eligible_impossible",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Company/Basic.lean",
        "featured": False,
    },
    {
        "seed": "company-152-authorized-capital-baseline-gap",
        "family": "logic",
        "kind": "ambiguity-or-gap",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "interpretiveGap",
        "citation_zh": "《公司法》第一百五十二条第一款",
        "provision_id": "/cn/law/company_law/art152/p1",
        "words": "公司章程或者股东会可以授权董事会在三年内决定发行不超过已发行股份百分之五十的股份。但以非货币财产作价出资的应当经股东会决议。",
        "target_citation": "",
        "explanation_zh": "授权发行“不超过已发行股份百分之五十”未明定是以授权时股本为静态累计上限，还是每次发行前滚动计算。在普通股总股本数量比例模型下（不含类别股），静态累计口径保底不低于2/3；若按逐轮滚动计算，两轮发行（100→150→225股）即可使原股份占比跌破50%。",
        "explanation_en": "Art. 152(1) does not specify whether the 50% ceiling is static at authorization or rolling before each tranche. In an ordinary share-count model (excluding class shares), a static cap preserves at least 2/3, whereas two rolling tranches (100 -> 150 -> 225) reduce the original share-count ratio below 50%.",
        "lean_decl": "CnLaw.Semantics.CompanyLaw.art152_dynamic_two_tranches_dilutes_below_half",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Company/Basic.lean",
        "featured": False,
    },
    {
        "seed": "company-116-jsc-zero-quorum-design",
        "family": "logic",
        "kind": "asymmetric-default",
        "basis": "proved",
        "reviewStatus": "confirmed",
        "taxonomy": "constructiveLeave",
        "citation_zh": "《公司法》第一百一十六条第二款、第三款（对照第一百零三条、第六十六条）",
        "provision_id": "/cn/law/company_law/art116",
        "words": "股东会作出决议，应当经出席会议的股东所持表决权过半数通过。\n股东会作出修改公司章程、增加或者减少注册资本的决议，以及公司合并、分立、解散或者变更公司形式的决议，应当经出席会议的股东所持表决权的三分之二以上通过。",
        "target_citation": "《公司法》第一百零三条第一款、第六十六条",
        "explanation_zh": "在依法通知、章程未设门槛且无特别表决规则时，股份公司股东会仅依出席表决权计票、未设最低出席门槛（对比第103条成立大会过半出席、第66条有限公司总表决权分母），极端情形下1亿股中1股出席即可通过2/3特别决议；属非对称制度设计，可由章程自治增设出席门槛。",
        "explanation_en": "Given lawful notice, no charter quorum floor, and no special voting rules, JSC general meetings count attending voting rights without a statutory attendance quorum (unlike Art. 66 LLCs or >50% founding-meeting quorums under Art. 103), allowing even 1 attending share out of 100M to meet the 2/3 threshold—an institutional asymmetry customizable by charter.",
        "lean_decl": "CnLaw.Semantics.CompanyLaw.art116_zero_quorum_single_share_passes",
        "lean_file": "CnLaw/Semantics/CivilCommercial/Company/Basic.lean",
        "featured": False,
    },
]


def lean_str(s: str) -> str:
    escaped = (
        s.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\n", "\\n")
        .replace("\r", "")
    )
    return f'"{escaped}"'


def make_fault_id(seed: str) -> str:
    return hashlib.sha1(seed.encode("utf-8")).hexdigest()[:12]


def write_if_changed(path: pathlib.Path, content: str, check: bool) -> bool:
    normalized = content.replace("\r\n", "\n")
    if not normalized.endswith("\n"):
        normalized += "\n"
    data = normalized.encode("utf-8")
    if check:
        if not path.exists() or path.read_bytes() != data:
            return False
        return True
    if path.exists() and path.read_bytes() == data:
        return True
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return True


SHARDED_STATUTES = ("civil_code_contracts", "company_law")
SHARD_SIZE = 120

# Pure auto-generated global skeleton outputs refreshed post-merge by sync-status.yml.
# Per-statute generated Lean files (`CnLaw/Generated/<Dept>/<Module>*.lean`) stay
# isolated in each statute PR and are verified via `--exclude-global` / `--check-topic`.
GLOBAL_SKELETON_OUTPUTS: frozenset[str] = frozenset(
    {
        "CnLaw/Generated/CorpusDigests.lean",
        "CnLaw/Generated/SkeletonProofs.lean",
        "CnLaw/Generated/DatedReferenceData.lean",
        "CnLaw/Generated/ValidityEvents.lean",
        "CnLaw/Generated/EditionHistory.lean",
        "reports/citation_index.json",
        "reports/skeleton_audit.json",
        "reports/civil_structure_refs.json",
        "results/SCHEMA.md",
        "results/faults.csv",
        "results/faults.json",
        "results/faults.jsonl",
        "results/summary.csv",
        "results/summary.json",
        "results/by-family/reference.csv",
        "results/by-family/numbering.csv",
        "results/by-family/wording.csv",
        "results/by-family/logic.csv",
        "results/by-family/outdated.csv",
    }
)

StatuteLocation = tuple[ArticleNumber, int | None]


def statute_repealed_locations(meta: Dict[str, Any], articles: List[Article]) -> set[StatuteLocation]:
    """Project recorded paths into the article and paragraph locations used by Lean."""
    paths = {(row["article"], repeal_path(row)) for row in meta.get("repealed_paragraphs", [])}
    locations: set[StatuteLocation] = set()
    for art in articles:
        number = art.article_no
        article_repealed = (number, ()) in paths
        paragraphs = [
            p.para_no for p in art.paragraphs
            if article_repealed or (number, (p.para_no,)) in paths
        ]
        locations.update((number, para_no) for para_no in paragraphs)
        if article_repealed or (paragraphs and len(paragraphs) == len(art.paragraphs)):
            locations.add((number, None))
    return locations


def render_statute_files(meta: Dict[str, Any], articles: List[Article],
                         *, split_shards: bool = True,
                         repealed: set[StatuteLocation] | None = None,
                         supplementary_decls: List[str] | None = None,
                         module_names: Dict[str, str] | None = None) -> dict[str, str]:
    mod = resolve_module_name(meta, module_names if module_names is not None else MODULE_NAMES)
    sharded = split_shards and (meta["id"] in SHARDED_STATUTES or bool(meta.get("sharded"))) and bool(articles)
    files: dict[str, str] = {}
    parts = [f"Part{index // SHARD_SIZE + 1:03d}" for index in
             range(0, len(articles), SHARD_SIZE)] if sharded else []
    numbered = sum(a.article_no != 0 for a in articles)
    scope = f"{numbered} 条" if numbered else f"{len(articles)} 个无条号正文节点"
    if meta.get("format") == "enumerated_md":
        scope = f"{numbered} 个按原文序号索引的正文段"
    alignment = (
        f"（对照 `lexifina/china-law`: `{meta['china_law_path']}`）"
        if meta["china_law_path"] else ""
    )
    lines: List[str] = [
        *(["import CnLaw.Kernel.Basic"] if not sharded else
          [f"import CnLaw.Generated.{mod}.{part}" for part in parts]),
        "",
        "/-!",
        f"# CnLaw.Generated.{mod} — {meta['title_zh']}（自动生成结构骨架）",
        "",
        f"来源：`{meta['local_file']}`{alignment}",
        f"共 {scope}，{sum(len(a.paragraphs) for a in articles)} 款，{sum(sum(len(p.items) for p in a.paragraphs) for a in articles)} 项。",
        "请勿手工修改本文件；更新请运行 `python scripts/build_skeleton.py`。",
        "-/",
        "",
        f"namespace CnLaw.Generated.{mod}",
        "open CnLaw",
        "",
    ]

    if repealed is None:
        repealed = statute_repealed_locations(meta, articles)
    sec_names: List[str] = []
    seen_art_nos: Dict[ArticleNumber, int] = {}
    declarations = lines
    for index, art in enumerate(articles):
        if sharded and index % SHARD_SIZE == 0:
            declarations = ["-- Generated by scripts/build_skeleton.py; edit the source corpus.",
                            "import CnLaw.Kernel.Basic", "", f"namespace CnLaw.Generated.{mod}",
                            "open CnLaw", ""]
        base, suffix, component = lean_section_components(art.article_no)
        occ = seen_art_nos.get(art.article_no, 0)
        seen_art_nos[art.article_no] = occ + 1
        sname = f"sec_{component}" if occ == 0 else f"sec_{component}_dup{occ}"
        sec_names.append(sname)
        subs_str = ", ".join(
            f'("{p.para_no}", Status.{"repealed" if (art.article_no, p.para_no) in repealed else "inForce"})'
            for p in art.paragraphs
        )
        paths = child_paths(art)
        ot_str = ", ".join(f"OpenTextureTag.{t}" for t in art.open_texture)
        all_subs_repealed = bool(art.paragraphs) and all(
            (art.article_no, p.para_no) in repealed for p in art.paragraphs
        )
        sec_status = "repealed" if all_subs_repealed else "inForce"
        declarations.extend(
            [
                f"def {sname} : Sec :=",
                f'  {{ id := {lean_str(meta["id"] + ("#body" if art.article_no == 0 else f"#art{art.article_no}"))}',
                f'    lawId := {lean_str(meta["id"])}',
                f"    articleNo := {base}",
                *([f"    articleSuffix := {suffix}"] if suffix != "0" else []),
                f"    status := Status.{sec_status}",
                f"    subs := [{subs_str}]",
                *([f"    childPaths := {paths}"] if paths else []),
                f"    openTexture := [{ot_str}]",
                f'    sourceFile := {lean_str(art.source_file)}',
                f"    lineNo := {art.line_no} }}",
                "",
            ]
        )

        if sharded and ((index + 1) % SHARD_SIZE == 0 or index + 1 == len(articles)):
            declarations.append(f"end CnLaw.Generated.{mod}")
            files[f"{mod}/{parts[index // SHARD_SIZE]}.lean"] = "\n".join(declarations)

    if len(sec_names) <= 150:
        lines.extend(
            [
                "def sections : List Sec :=",
                f"  [{', '.join(sec_names)}]",
                "",
            ]
        )
    else:
        chunk_size = 64
        sec_chunks = [sec_names[i : i + chunk_size] for i in range(0, len(sec_names), chunk_size)]
        for cidx, chunk in enumerate(sec_chunks):
            lines.extend(
                [
                    f"def sections_chunk_{cidx} : List Sec :=",
                    f"  [{', '.join(chunk)}]",
                    "",
                ]
            )
        expr = f"sections_chunk_{len(sec_chunks) - 1}"
        for cidx in range(len(sec_chunks) - 2, -1, -1):
            expr = f"(sections_chunk_{cidx} ++ {expr})"
        if expr.startswith("(") and expr.endswith(")"):
            expr = expr[1:-1]
        lines.extend(
            [
                f"def sections : List Sec := {expr}",
                "",
            ]
        )

    lines.extend(
        [
            "def statute : Statute :=",
            f'  {{ id := {lean_str(meta["id"])}',
            f'    titleZh := {lean_str(meta["title_zh"])}',
            f'    titleEn := {lean_str(meta["title_en"])}',
            f'    level := NormLevel.{meta["norm_level"]}',
            f'    enactedDate := {lean_str(meta["enacted_date"])}',
            f'    effectiveDate := {lean_str(meta["effective_date"])}',
            f'    chinaLawPath := {lean_str(meta["china_law_path"])}',
            f'    expectedStartArticle := {meta["expected_start_article"]}',
            "    sections := sections }",
            "",
            *(supplementary_decls or []),
            f"end CnLaw.Generated.{mod}",
        ]
    )
    files[f"{mod}.lean"] = "\n".join(lines)
    return files


def render_statute_module(meta: Dict[str, Any], articles: List[Article],
                          *, module_names: Dict[str, str] | None = None) -> str:
    """Render the original self-contained module for callers requesting one string."""
    mod = resolve_module_name(meta, module_names if module_names is not None else MODULE_NAMES)
    return render_statute_files(meta, articles, split_shards=False, module_names=module_names)[f"{mod}.lean"]


def relocate_statute_outputs(
    generated: pathlib.Path,
    outputs: dict[pathlib.Path, str],
    editions: List[Dict[str, Any]],
    *,
    module_names: Dict[str, str] | None = None,
) -> tuple[dict[pathlib.Path, str], dict[pathlib.Path, str]]:
    """Organize generated imports, without changing Lean declaration namespaces."""
    mod_map = module_names if module_names is not None else build_module_name_map(editions, MODULE_NAMES)
    departments = {}
    for row in editions:
        if "department" not in row or row["department"] is None:
            continue
        department = row["department"]
        if not isinstance(department, str) or department not in DEPARTMENT_NAMES:
            raise ValueError(f"{row['id']}: unknown legal department {department!r}")
        departments[mod_map[row["id"]]] = department

    relocated = {}
    obsolete = {}
    for path, source in outputs.items():
        if path.is_relative_to(generated):
            rel = path.relative_to(generated)
            mod = pathlib.Path(rel.parts[0]).stem
            if mod in departments:
                obsolete[path] = source
                path = generated / departments[mod] / rel
                if path.resolve() != path.absolute():
                    raise ValueError(f"Refusing to update linked statute output: {path}")
            # Only import paths change; declarations and qualified term references do not.
            source = re.sub(
                r"^(import CnLaw\.Generated\.)([A-Za-z0-9_]+)(?=\.|\s|$)",
                lambda m: m[1] + (departments[m[2]] + "." if m[2] in departments else "") + m[2],
                source,
                flags=re.MULTILINE,
            )
        if path in relocated:
            raise ValueError(f"Generated output paths collide: {path}")
        relocated[path] = source
    return relocated, obsolete


def sync_generated_outputs(generated: pathlib.Path, outputs: dict[pathlib.Path, str],
                           check: bool, *,
                           obsolete: dict[pathlib.Path, str] | None = None,
                           sharded_modules: set[str] | None = None) -> list[pathlib.Path]:
    """Check ownership before updating files; only remove obsolete generated parts."""
    stale = []
    # A flat path can be removed only if its bytes match the old generator layout.
    for path, expected in (obsolete or {}).items():
        if path.resolve() != path.absolute():
            raise ValueError(f"Refusing to update linked statute output: {path}")
        if path.exists():
            if not path.is_file() or path.read_bytes() not in (
                expected.encode("utf-8"), (expected.rstrip("\n") + "\n").encode("utf-8"),
            ):
                raise ValueError(f"Obsolete path does not match the old generated output: {path}")
            stale.append(path)
    shard_names = ({MODULE_NAMES[law_id] for law_id in SHARDED_STATUTES}
                   if sharded_modules is None else sharded_modules)
    for name in sorted(shard_names):
        directories = {generated / name}
        for path in outputs:
            if path.is_relative_to(generated) and path.name == f"{name}.lean":
                directories.add(path.with_suffix(""))
            if path.is_relative_to(generated) and path.parent.name == name and path.name.startswith("Part"):
                directories.add(path.parent)
        for directory in sorted(directories):
            # ROOT is already resolved. A difference here also catches linked ancestors
            # and Windows junctions before stale parts are inspected or removed.
            real_directory = directory.resolve()
            if real_directory != directory.absolute():
                raise ValueError(f"Refusing to update linked shard directory: {directory}")
            for path in sorted(directory.glob("Part*.lean")):
                if not re.fullmatch(r"Part[0-9]{3,}\.lean", path.name):
                    continue
                owned = (not path.is_symlink() and path.resolve().parent == real_directory and path.is_file()
                         and path.read_bytes().startswith(b"-- Generated by scripts/build_skeleton.py;"))
                if path in outputs and not owned:
                    raise ValueError(f"Existing shard path is not generator-owned: {path}")
                if owned and path not in outputs:
                    stale.append(path)
    mismatches = sorted(set(stale))
    if not check:
        for path in mismatches:
            path.unlink()
    for path, content in outputs.items():
        if not write_if_changed(path, content, check=check):
            mismatches.append(path)
    return mismatches


def loc_expr(art_map: Dict[str, Dict[ArticleNumber, Article]], law_id: str, art_no: ArticleNumber, para_no: int | None,
             *, module_names: Dict[str, str] | None = None) -> str:
    mod = resolve_module_name(law_id, module_names if module_names is not None else MODULE_NAMES)
    sec_ref = f"CnLaw.Generated.{mod}.sec_{lean_section_components(art_no)[2]}"
    if para_no is None:
        return f'{{ sec := {sec_ref}, path := "", idx := none }}'
    art = art_map[law_id][art_no]
    idx = next(i for i, p in enumerate(art.paragraphs) if p.para_no == para_no)
    return f'{{ sec := {sec_ref}, path := "{para_no}", idx := some {idx} }}'


def partition_resolved_refs(
    refs: List[ExtractedRef],
    repealed_locations: set[tuple[str, ArticleNumber, int | None]],
) -> tuple[List[ExtractedRef], List[ExtractedRef]]:
    current: List[ExtractedRef] = []
    historical: List[ExtractedRef] = []
    for ref in refs:
        source = (ref.source_law_id, ref.source_article, ref.source_para)
        target = (ref.target_law_id, ref.target_article, ref.target_para)
        if source in repealed_locations or target in repealed_locations:
            historical.append(ref)
        else:
            current.append(ref)
    return current, historical


def render_skeleton_proofs(
    corpora: List[Dict[str, Any]],
    statutes: Dict[str, Dict[ArticleNumber, Article]],
    parsed_articles: Dict[str, List[Article]],
    resolved_refs: List[ExtractedRef],
    historical_refs: List[ExtractedRef],
    *,
    module_names: Dict[str, str] | None = None,
) -> str:
    mod_map = module_names if module_names is not None else build_module_name_map(corpora, MODULE_NAMES)
    imports = "\n".join(f"import CnLaw.Generated.{mod_map[c['id']]}" for c in corpora)
    chunk_size = 64
    chunks = [
        resolved_refs[i : i + chunk_size]
        for i in range(0, len(resolved_refs), chunk_size)
    ]
    lines: List[str] = [
        "import CnLaw.Kernel.Index",
        "import CnLaw.Kernel.Fault",
        imports,
        "",
        "/-!",
        "# CnLaw.Generated.SkeletonProofs — 全量语料内核级结构与引用证明",
        "",
        "由 `scripts/build_skeleton.py` 自动生成，所有定理均由 Lean 4 内核通过 `by decide` 严格验证。",
        "-/",
        "",
        "namespace CnLaw.Generated",
        "open CnLaw",
        "",
    ]

    for cidx, chunk in enumerate(chunks):
        lines.append(f"def resolvedRefs_chunk_{cidx} : List Ref := [")
        for r in chunk:
            site_s = loc_expr(statutes, r.source_law_id, r.source_article, r.source_para, module_names=mod_map)
            tgt_s = loc_expr(statutes, r.target_law_id, r.target_article, r.target_para, module_names=mod_map)
            lines.append(f"  {{ site := {site_s}, target := {tgt_s}, words := {lean_str(r.words)} }},")
        lines.extend(["]", ""])

    if not chunks:
        chunk_expr = "[]"
    else:
        chunk_expr = f"resolvedRefs_chunk_{len(chunks) - 1}"
        for cidx in range(len(chunks) - 2, -1, -1):
            chunk_expr = f"(resolvedRefs_chunk_{cidx} ++ {chunk_expr})"
        if chunk_expr.startswith("(") and chunk_expr.endswith(")"):
            chunk_expr = chunk_expr[1:-1]

    lines.extend(
        [
            f"def resolvedRefs : List Ref := {chunk_expr}",
            "",
            "def historicalRefs : List Ref := [",
        ]
    )
    for r in historical_refs:
        site_s = loc_expr(statutes, r.source_law_id, r.source_article, r.source_para, module_names=mod_map)
        tgt_s = loc_expr(statutes, r.target_law_id, r.target_article, r.target_para, module_names=mod_map)
        lines.append(f"  {{ site := {site_s}, target := {tgt_s}, words := {lean_str(r.words)} }},")
    lines.extend(
        [
            "]",
            "",
            "def allStatutes : List Statute := [",
            "  " + ", ".join(f"CnLaw.Generated.{mod_map[c['id']]}.statute" for c in corpora),
            "]",
            "",
        ]
    )

    for c in corpora:
        mod = mod_map[c["id"]]
        arts_list = parsed_articles[c["id"]]
        n_secs = len(arts_list)
        if n_secs <= 150:
            lines.extend(
                [
                    f"theorem {c['id']}_numbering_ok :",
                    f"    statuteNumberingOk CnLaw.Generated.{mod}.statute = true := by decide",
                    "",
                    f"theorem {c['id']}_increasing_ok :",
                    f"    articlesStrictlyIncreasing CnLaw.Generated.{mod}.sections = true := by decide",
                    "",
                ]
            )
        else:
            chunk_size = 64
            art_chunks = [arts_list[i : i + chunk_size] for i in range(0, n_secs, chunk_size)]
            n_chunks = len(art_chunks)
            lines.append(f"theorem {c['id']}_numbering_ok :")
            lines.append(f"    statuteNumberingOk CnLaw.Generated.{mod}.statute = true := by")
            lines.append(
                f"  unfold statuteNumberingOk CnLaw.Generated.{mod}.statute CnLaw.Generated.{mod}.sections"
            )
            lines.append("  dsimp only")
            lines.append(f"  have hne : !CnLaw.Generated.{mod}.sections_chunk_0.isEmpty = true := by decide")
            lines.append(
                f"  have h0 : articlesContiguousFrom {c['expected_start_article']} CnLaw.Generated.{mod}.sections_chunk_0 = true := by decide"
            )
            prev_last = article_parts(art_chunks[0][-1].article_no)
            lines.append(
                f"  have hlast0 : CnLaw.Generated.{mod}.sections_chunk_0.getLast?.map Sec.articleId = some ⟨{prev_last[0]}, {prev_last[1]}⟩ := by decide"
            )
            for cidx in range(1, n_chunks):
                lines.append(
                    f"  have h{cidx} : articlesContiguousFrom.go ⟨{prev_last[0]}, {prev_last[1]}⟩ CnLaw.Generated.{mod}.sections_chunk_{cidx} = true := by decide"
                )
                if cidx < n_chunks - 1:
                    cur_last = article_parts(art_chunks[cidx][-1].article_no)
                    lines.append(
                        f"  have hlast{cidx} : CnLaw.Generated.{mod}.sections_chunk_{cidx}.getLast?.map Sec.articleId = some ⟨{cur_last[0]}, {cur_last[1]}⟩ := by decide"
                    )
                    prev_last = cur_last
            expr = f"h{n_chunks - 1}"
            for cidx in range(n_chunks - 2, 0, -1):
                expr = f"articlesContiguousFrom_go_append hlast{cidx} h{cidx} ({expr})"
            expr = f"articlesContiguousFrom_append hlast0 h0 ({expr})"
            lines.append(f"  have hcont : articlesContiguousFrom {c['expected_start_article']} CnLaw.Generated.{mod}.sections = true := by")
            lines.append(f"    unfold CnLaw.Generated.{mod}.sections")
            lines.append(f"    exact {expr}")
            lines.append(f"  unfold CnLaw.Generated.{mod}.sections at hcont")
            lines.append(f"  have hne_full : !CnLaw.Generated.{mod}.sections.isEmpty = true := by")
            lines.append(f"    unfold CnLaw.Generated.{mod}.sections")
            lines.append(f"    cases hc0 : CnLaw.Generated.{mod}.sections_chunk_0 with")
            lines.append("    | nil => simp [hc0] at hne")
            lines.append("    | cons _ _ => rfl")
            lines.append("  simp only [Bool.and_eq_true]")
            lines.append("  exact ⟨hne_full, hcont⟩")
            lines.append("")
            lines.append(f"theorem {c['id']}_increasing_ok :")
            lines.append(f"    articlesStrictlyIncreasing CnLaw.Generated.{mod}.sections = true :=")
            lines.append(
                f"  articlesStrictlyIncreasing_of_numbering_ok CnLaw.Generated.{mod}.statute CnLaw.Generated.{mod}.sections rfl {c['id']}_numbering_ok"
            )
            lines.append("")

    lines.extend(
        [
            "theorem all_historical_refs_locate :",
            "    historicalRefs.all (fun r => r.site.valid && r.target.valid && !r.ok) = true := by decide",
            "",
            "theorem all_historical_refs_sound :",
            "    ∀ r ∈ historicalRefs, r.site.sec.has r.site.path = true ∧ r.target.sec.has r.target.path = true ∧ r.ok = false := by",
            "  intro r hr",
            "  have hall := List.all_eq_true.mp all_historical_refs_locate r hr",
            "  simp only [Bool.and_eq_true, Bool.not_eq_true'] at hall",
            "  exact ⟨Loc.valid_has hall.1.1, Loc.valid_has hall.1.2, hall.2⟩",
            "",
        ]
    )

    if len(chunks) <= 1:
        lines.append("theorem all_resolved_refs_ok : allRefsOk resolvedRefs = true := by decide")
    else:
        lines.append("theorem all_resolved_refs_ok : allRefsOk resolvedRefs = true := by")
        lines.append("  unfold resolvedRefs")
        for cidx in range(len(chunks)):
            lines.append(f"  have h{cidx} : allRefsOk resolvedRefs_chunk_{cidx} = true := by decide")
        expr = f"h{len(chunks) - 1}"
        for cidx in range(len(chunks) - 2, -1, -1):
            expr = f"allRefsOk_append h{cidx} ({expr})"
        lines.append(f"  exact {expr}")

    lines.extend(
        [
            "",
            "theorem all_resolved_refs_sound :",
            "    ∀ r ∈ resolvedRefs, r.site.sec.live r.site.path = true ∧ r.target.sec.live r.target.path = true :=",
            "  allRefsOk_sound all_resolved_refs_ok",
            "",
            "theorem labor_hierarchy_ok :",
            "    hierarchyConsistent CnLaw.Generated.LaborContractLaw.statute CnLaw.Generated.LaborContractLawImpl.statute = true := by decide",
            "",
            "theorem labor_interp1_hierarchy_ok :",
            "    hierarchyConsistent CnLaw.Generated.LaborContractLaw.statute CnLaw.Generated.LaborDisputeInterp1.statute = true := by decide",
            "",
            "theorem labor_interp2_hierarchy_ok :",
            "    hierarchyConsistent CnLaw.Generated.LaborContractLaw.statute CnLaw.Generated.LaborDisputeInterp2.statute = true := by decide",
            "",
            "theorem tax_hierarchy_ok :",
            "    hierarchyConsistent CnLaw.Generated.IncomeTaxLaw.statute CnLaw.Generated.IncomeTaxImpl.statute = true := by decide",
            "",
            "theorem succession_hierarchy_ok :",
            "    hierarchyConsistent CnLaw.Generated.CivilCodeSuccession.statute CnLaw.Generated.CivilCodeSuccessionInterp1.statute = true := by decide",
            "",
            "end CnLaw.Generated",
        ]
    )
    return "\n".join(lines)


def build_reference_fault(ref: ExtractedRef, source_prefix: str) -> Dict[str, Any]:
    """Keep distinct unresolved diagnoses addressable in the generated findings."""
    seed = json.dumps(
        ["ref", ref.source_law_id, str(ref.source_article), ref.source_para,
         ref.target_law_id, str(ref.target_article), ref.target_para, ref.resolution_note],
        ensure_ascii=False,
        separators=(",", ":"),
    )
    return {
        "seed": seed,
        "family": "reference",
        "kind": "dangling-ref",
        "basis": "mechanical",
        "taxonomy": "legislativeDefect",
        "citation_zh": f"{ref.source_law_id}{article_label(ref.source_article)}第{ref.source_para}款",
        "provision_id": f"/cn/{source_prefix}/{ref.source_law_id}/art{ref.source_article}/p{ref.source_para}",
        "words": ref.words,
        "target_citation": f"{ref.target_law_id}{article_label(ref.target_article)}",
        "explanation_zh": ref.resolution_note,
        "explanation_en": ref.resolution_note,
        "lean_decl": "CnLaw.Generated.all_resolved_refs_sound",
        "lean_file": "CnLaw/Generated/SkeletonProofs.lean",
        "featured": False,
    }


def build_fault_rows(mechanical_faults: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    rows: List[Dict[str, Any]] = []
    for item in mechanical_faults + SEMANTIC_FAULTS:
        status = item.get("reviewStatus", "underReview")
        if status not in {"confirmed", "underReview"}:
            raise ValueError(f"Unknown reviewStatus {status!r} for {item['seed']}")
        rows.append(
            {
                "id": make_fault_id(item["seed"]),
                "family": item["family"],
                "kind": item["kind"],
                "basis": item["basis"],
                "taxonomy": item["taxonomy"],
                "citation_zh": item["citation_zh"],
                "provision_id": item["provision_id"],
                "words": item["words"],
                "target_citation": item.get("target_citation", ""),
                "explanation_zh": item["explanation_zh"],
                "explanation_en": item["explanation_en"],
                "lean_decl": item["lean_decl"],
                "lean_file": item["lean_file"],
                "featured": status == "confirmed" and bool(item.get("featured", False)),
                "reviewStatus": status,
            }
        )
    return rows


def render_csv(rows: List[Dict[str, Any]], fieldnames: List[str]) -> str:
    buf = io.StringIO()
    writer = csv.DictWriter(buf, fieldnames=fieldnames, lineterminator="\n")
    writer.writeheader()
    for row in rows:
        formatted = {
            k: ("true" if v else "false") if isinstance(v, bool) else v
            for k, v in row.items()
        }
        writer.writerow(formatted)
    return buf.getvalue()


def render_results_schema() -> str:
    return """# `results/` 数据表字段说明（对齐 `lexifina/lean-us-law` `results/SCHEMA.md`）

本目录的 CSV / JSONL / JSON 表格由 `scripts/build_skeleton.py` 自动生成并经 `--check` 校验同步。

[跨库定位与发现表交换 / Cross-repository lookup and exchange](../docs/external-identifiers.md)

## 1. `faults.csv` / `faults.json` / `faults.jsonl` 与 `by-family/*.csv`

| 列名 | 类型（JSON） | 含义 |
|---|---|---|
| `id` | `string` | 缺陷稳定 ID（由 seed 生成的 12 位 SHA-1 十六进制前缀） |
| `family` | `string` | 五大缺陷家族：`reference` / `numbering` / `wording` / `logic` / `outdated` |
| `kind` | `string` | 缺陷细分类型：`non-monotone-cliff`、`step-jump`、`option-trap`、`ambiguity-or-gap`、`boundary-gap`、`penalty-inversion`、`asymmetric-default`、`partial-order-deadlock`、`cross-statute-mismatch`、`judicial-split`、`dangling-ref` 等 |
| `basis` | `string` | 模型或结构命题的证据基础：`proved`（Lean 4 内核定理证明）、`mechanical`（结构扫描）、`reading`（法条精读复核） |
| `taxonomy` | `string` | 原登记法学定性：`legislativeDefect`（立法技术瑕疵）、`interpretiveGap`（司法解释、行政解释或征管细则待填补空白）、`constructiveLeave`（有意留白 / 制度性阶梯与不对称设计） |
| `reviewStatus` | `string` | 法学复核状态。confirmed 表示沿用已确认的定性，underReview 表示该定性待复核。 |
| `citation_zh` | `string` | 中文法定条文/政策引用（如《劳动合同法》第四十七条第二款） |
| `provision_id` | `string` | 规范化条文路径（如 `/cn/law/labor_contract_law/art47/p2` 或 `/cn/norm/...`） |
| `words` | `string` | 所依据的官方条文原文摘录 |
| `target_citation` | `string` | 关联条文引用（若无则为空） |
| `explanation_zh` | `string` | 面向中国法律界与公众的一句话问题说明 |
| `explanation_en` | `string` | 英文简要说明 |
| `lean_decl` | `string` | 对应的 Lean 4 定理声明全名 |
| `lean_file` | `string` | 对应的 Lean 4 源码路径 |
| `featured` | `boolean`（CSV 中为 `"true"`/`"false"`） | 是否为重点展示案例 |

旧版本缺少 `reviewStatus` 时按当时的已登记定性（`confirmed`）读取。当前展示与按类别筛选应先选择 `confirmed`，再按 `taxonomy` 分类；`underReview` 单列待复核。完整登记表保留两类记录和稳定 ID，按家族导出及汇总只含已确认定性。

For older exports, treat a missing `reviewStatus` as `confirmed` for that historical snapshot. Filter on `confirmed` before grouping by `taxonomy`. `underReview` preserves the original classification and proof while the legal assessment is reconsidered.

## 2. `summary.csv` 与 `summary.json`

- `summary.csv`：按 `(family, kind, basis)` 分组统计的缺陷计数表，含 `family`、`kind`、`basis`、`count` 四列。
- `summary.json`：全量登记数见 `total_registered`，待复核数见 `under_review`。其余字段统计已确认定性的记录，包括 `total_faults`、`proved`、`mechanical`、`reading`，`by_taxonomy`（含 `legislativeDefect`、`interpretiveGap`、`constructiveLeave` 整数计数），以及 `breakdown`（与 `summary.csv` 对应的分组对象数组，`count` 为整数）。
"""


def label_for_report_key(key: str) -> str:
    """将 17_1 等审计标识转换为法条引用，如“第17条之1”。"""
    base, _, suffix = key.partition("_")
    return f"第{base}条之{suffix}" if suffix else f"第{base}条"


def check_criminal_general_inventory(articles: List[Article]) -> None:
    # 逐对检查条号会漏掉缺失的增设条或末条，因此还须对照官方条号清单。
    official_ids = []
    for base in range(1, 102):
        official_ids.append((base, 0))
        if base in (17, 37):
            official_ids.append((base, 1))
    if [article_parts(a.article_no) for a in articles] != official_ids:
        raise ValueError("刑法总则条号与官方文本的 103 个条号不一致")


def check_article_numbering(
    law_id: str,
    arts: List[Article],
    expected_start_article: int,
) -> List[Dict[str, str]]:
    """逐条校验条号连续性（与 Lean `articlesContiguousFrom` 语义一致：首条不得为前一条增设条号）。"""
    issues: List[Dict[str, str]] = []
    previous_id: Optional[Tuple[int, int]] = None
    for art in arts:
        base, suffix = article_parts(art.article_no)
        if previous_id is None:
            expected_id = (expected_start_article, 0)
        elif suffix and base == previous_id[0]:
            expected_id = (previous_id[0], previous_id[1] + 1)
        else:
            expected_id = (previous_id[0] + 1, 0)
        if (base, suffix) != expected_id:
            expected_base, expected_suffix = expected_id
            expected_key = f"{expected_base}_{expected_suffix}" if expected_suffix else str(expected_base)
            issues.append(
                {"law_id": law_id, "expected": expected_key, "actual": str(art.article_no)}
            )
        previous_id = (base, suffix)
    return issues


def historical_ref_details(historical_refs, repeal_rows, statutes, authority_digests):
    from dated_references import repeal_authority_evidence

    paragraph_repeals = {
        (row["law_id"], row["article"], row["paragraph"]): row
        for row in repeal_rows
        if tuple(row.get("path", (row["paragraph"],))) == (row["paragraph"],)
    }
    historical_details = []
    for r in historical_refs:
        detail = {
            "source": f"{r.source_law_id}#art{r.source_article}p{r.source_para}",
            "target": f"{r.target_law_id}#art{r.target_article}"
                      + (f"p{r.target_para}" if r.target_para is not None else ""),
            "words": r.words,
        }
        repeal = paragraph_repeals.get((r.target_law_id, r.target_article, r.target_para))
        evidence = repeal_authority_evidence(r, repeal, statutes, authority_digests)
        if evidence is not None:
            detail["repeal_authority"] = evidence
        historical_details.append(detail)
    return historical_details


def _normalize_output_text(content: str) -> str:
    normalized = content.replace("\r\n", "\n")
    if not normalized.endswith("\n"):
        normalized += "\n"
    return normalized


def build_all_outputs(root: pathlib.Path = ROOT) -> dict[str, Any]:
    """Parse all registered corpora (manifest.json + manifest.d/*.json) and render all outputs in memory."""
    manifest = load_corpus_manifest(root)
    corpora: List[Dict[str, Any]] = manifest["corpora"]
    archived = manifest.get("historical_editions", [])
    editions = corpora + archived
    module_names = build_module_name_map(editions, MODULE_NAMES)
    registered_authorities = {
        row["authority_id"]
        for edition in editions
        for row in edition.get("repealed_paragraphs", [])
        if row.get("authority_evidence")
    }
    authority_digests = {}
    events = json.loads((root / "corpus" / "edition_events.json").read_text(encoding="utf-8"))
    change_endpoints = {pos[0] for event in events for change in event["changes"]
                        for side in ("from", "to") for pos in change[side]}

    statutes: Dict[str, Dict[ArticleNumber, Article]] = {}
    parsed_articles: Dict[str, List[Article]] = {}
    corpus_stats: List[Dict[str, Any]] = []
    paren_issues_all: List[Dict[str, str]] = []
    numbering_issues_all: List[Dict[str, str]] = []

    norm_level_by_id = {c["id"]: c["norm_level"] for c in corpora}
    level_path_prefix = {
        "nationalLaw": "law",
        "adminRegulation": "reg",
        "judicialInterpretation": "interp",
        "departmentalRule": "rule",
        "localRegulation": "local",
        "normativeDocument": "norm",
    }

    civil_counts = civil_article_counts()
    for c in corpora:
        path, _ = inspect_corpus_paths(root, c)
        corpus_format = c.get("format", "single_md")
        unnumbered = corpus_format in UNNUMBERED_PARSERS
        if corpus_format == "per_article_dir":
            arts = parse_china_law_dir(c["id"], path, rel_root=root)
        elif unnumbered:
            arts = UNNUMBERED_PARSERS[corpus_format](c["id"], path, c["local_file"])
        elif corpus_format in ("single_md", "enumerated_md"):
            source_bytes = None
            if c["id"] in PINNED_SPANS or c["id"] in change_endpoints:
                source_bytes = read_verified_corpus(root, c)[c["local_file"]]
            elif c["id"] in registered_authorities:
                source_bytes = path.read_bytes()
            if c["id"] in registered_authorities:
                authority_digests[c["id"]] = (c["sha256"] if c["id"] in PINNED_SPANS
                                               else hashlib.sha256(source_bytes).hexdigest())
            arts = parse_single_markdown(
                c["id"], path, c["local_file"],
                source_bytes=source_bytes,
                enumerated=corpus_format == "enumerated_md",
            )
        else:
            raise ValueError(f"Unsupported corpus format for {c['id']}: {corpus_format}")
        if c["id"] in civil_counts and len(arts) != civil_counts[c["id"]]:
            raise ValueError(f"{c['id']}: expected {civil_counts[c['id']]} official numbered articles, got {len(arts)}")
        if c["id"] == "criminal_law_general":
            check_criminal_general_inventory(arts)
        parsed_articles[c["id"]] = arts
        statutes[c["id"]] = pinned_article_map(c["id"], arts)

        p_issues = check_parentheses_balance(arts)
        paren_issues_all.extend(p_issues)

        numbering_issues_all.extend(
            check_article_numbering(c["id"], arts, c["expected_start_article"])
        )

        ot_counts: Dict[str, int] = {}
        for art in arts:
            for tag in art.open_texture:
                ot_counts[tag] = ot_counts.get(tag, 0) + 1

        corpus_stats.append(
            {
                "id": c["id"],
                "title_zh": c["title_zh"],
                "norm_level": c["norm_level"],
                "china_law_path": c["china_law_path"],
                "articles": sum(a.article_no != 0 for a in arts),
                **({"unnumbered_sections": len(arts)} if unnumbered else {}),
                "paragraphs": sum(len(a.paragraphs) for a in arts),
                "items": sum(sum(len(p.items) for p in a.paragraphs) for a in arts),
                "open_texture_articles": sum(a.article_no != 0 and bool(a.open_texture) for a in arts),
                **({"open_texture_unnumbered_sections": sum(bool(a.open_texture) for a in arts)}
                   if unnumbered else {}),
                "open_texture_breakdown": ot_counts,
                "parenthesis_issues": len(p_issues),
            }
        )

    # Snapshot liveness is not the same thing as locating a historical reference.
    for c in archived:
        path, _ = inspect_corpus_paths(root, c)
        verified = (read_verified_corpus(root, c)[c["local_file"]]
                    if c["id"] in change_endpoints else None)
        arts = parse_single_markdown(c["id"], path, c["local_file"], source_bytes=verified)
        parsed_articles[c["id"]] = arts
    from dated_references import collect_repeal_rows, render_dated_references

    all_statutes = {
        id_: {article.article_no: article for article in articles}
        for id_, articles in parsed_articles.items()
    }
    repeal_rows, _ = collect_repeal_rows(editions, all_statutes, set(statutes))
    repealed_by_statute = {
        c["id"]: statute_repealed_locations(c, parsed_articles[c["id"]])
        for c in editions
    }
    repealed_locations = {
        (law, article, paragraph)
        for law in statutes
        for article, paragraph in repealed_by_statute[law]
    }

    all_refs = extract_refs_for_corpus(statutes)
    existing_refs = [r for r in all_refs if not r.is_external and r.resolved]
    in_scope_resolved, historical_refs = partition_resolved_refs(existing_refs, repealed_locations)
    external_refs = [r for r in all_refs if r.is_external]
    unresolved_refs = [r for r in all_refs if not r.is_external and not r.resolved]

    mechanical_faults: List[Dict[str, Any]] = []
    for ur in unresolved_refs:
        src_prefix = level_path_prefix.get(norm_level_by_id.get(ur.source_law_id, ""), "law")
        mechanical_faults.append(build_reference_fault(ur, src_prefix))
    for ni in numbering_issues_all:
        lid = ni["law_id"]
        expected_label = label_for_report_key(ni["expected"])
        actual_label = label_for_report_key(ni["actual"])
        src_prefix = level_path_prefix.get(norm_level_by_id.get(lid, ""), "law")
        mechanical_faults.append(
            {
                "seed": f"num-{lid}-{ni['expected']}-{ni['actual']}",
                "family": "numbering",
                "kind": "skipped-designation",
                "basis": "mechanical",
                "taxonomy": "legislativeDefect",
                "citation_zh": f"{lid}{actual_label}",
                "provision_id": f"/cn/{src_prefix}/{lid}/art{ni['actual']}",
                "words": f"预期{expected_label}，实为{actual_label}",
                "target_citation": "",
                "explanation_zh": f"{lid}条文编号不连续（预期{expected_label}，实际{actual_label}）。",
                "explanation_en": f"Article numbering discontinuity in {lid}: expected {ni['expected']}, found {ni['actual']}.",
                "lean_decl": f"CnLaw.Generated.{lid}_numbering_ok",
                "lean_file": "CnLaw/Generated/SkeletonProofs.lean",
                "featured": False,
            }
        )
    for pi in paren_issues_all:
        lid = pi["law_id"]
        label = label_for_report_key(pi["article"])
        src_prefix = level_path_prefix.get(norm_level_by_id.get(lid, ""), "law")
        mechanical_faults.append(
            {
                "seed": f"paren-{lid}-{pi['article']}-{pi['pair']}",
                "family": "wording",
                "kind": "unbalanced-parens",
                "basis": "mechanical",
                "taxonomy": "legislativeDefect",
                "citation_zh": f"{lid}{label}",
                "provision_id": f"/cn/{src_prefix}/{lid}/art{pi['article']}",
                "words": f"{pi['pair']} ({pi['counts']})",
                "target_citation": "",
                "explanation_zh": f"{lid}{label}存在未闭合括号/书名号 {pi['pair']}（数量比 {pi['counts']}）。",
                "explanation_en": f"Unbalanced delimiter {pi['pair']} in {lid} article {pi['article']} ({pi['counts']}).",
                "lean_decl": "CnLaw.Generated.all_resolved_refs_sound",
                "lean_file": "CnLaw/Generated/SkeletonProofs.lean",
                "featured": False,
            }
        )

    outputs: Dict[pathlib.Path, str] = {}
    outputs[root / INDEX_PATH] = render_citation_index(editions, all_statutes, all_refs, repealed_locations)
    from generation.temporal_validity import render_validity_events
    outputs[root / "CnLaw" / "Generated" / "ValidityEvents.lean"] = render_validity_events(root, editions, parsed_articles, historical_refs, authority_digests)
    from edition_history import render_history

    outputs[root / "CnLaw" / "Generated" / "EditionHistory.lean"] = render_history(
        editions, archived, parsed_articles, events, module_names
    )
    digest_lines = [
        "-- Auto-generated from corpus/manifest.json by scripts/build_skeleton.py.",
        "import CnLaw.Generated.ValidityEvents",
        "namespace CnLaw.Generated",
        "",
        "def corpusDigest? : String → Option String",
        *(f"  | {lean_str(c['id'])} => some {lean_str(c['sha256'])}" for c in editions),
        "  | id => (ValidityEvents.nationalVersions.find? (fun v => v.corpusId == id)).map (·.sha256)",
        "",
        "end CnLaw.Generated",
        "",
    ]
    outputs[root / "CnLaw" / "Generated" / "CorpusDigests.lean"] = "\n".join(digest_lines)
    generated_dir = root / "CnLaw" / "Generated"
    statute_paths_by_id: dict[str, set[pathlib.Path]] = {}
    for c in editions:
        law = c["id"]
        supplementary_decls = None
        if law == pension_payment_schedule.CORPUS_ID:
            body = (root / c["local_file"]).read_text(encoding="utf-8")
            supplementary_decls = pension_payment_schedule.lean_schedule(body)
        rendered = render_statute_files(
            c,
            parsed_articles[law],
            repealed=repealed_by_statute[law],
            supplementary_decls=supplementary_decls,
            module_names=module_names,
        )
        statute_paths_by_id[law] = set()
        for relative, source in rendered.items():
            out_path = generated_dir / relative
            # Check both the temporary flat slot and the final department path
            # before any assignment. --only must not clobber another producer.
            dest = generated_dir / (c.get("department") or "") / relative
            if out_path in outputs or dest.relative_to(root).as_posix() in GLOBAL_SKELETON_OUTPUTS:
                raise ValueError(f"Generated output paths collide: {dest}")
            if dest.resolve() != dest.absolute():
                raise ValueError(f"Refusing to update linked statute output: {dest}")
            if dest.exists():
                previous = dest.read_text(encoding="utf-8")
                if (not previous.startswith("-- Generated by scripts/build_skeleton.py;")
                        and "请勿手工修改本文件；更新请运行 `python scripts/build_skeleton.py`。" not in previous):
                    raise ValueError(f"Existing statute path is not generator-owned: {dest}")
            outputs[out_path] = source
            statute_paths_by_id[law].add(out_path)

    outputs[root / "CnLaw" / "Generated" / "SkeletonProofs.lean"] = render_skeleton_proofs(
        corpora, statutes, parsed_articles, in_scope_resolved, historical_refs, module_names=module_names
    )

    outputs[root / "CnLaw" / "Generated" / "DatedReferenceData.lean"] = render_dated_references(
        corpora,
        all_statutes,
        repeal_rows,
        historical_refs,
        historical_editions=archived,
        edition_events=events,
    )

    audit_report = {
        "schema_version": "0.1.0",
        "corpora": corpus_stats,
        "totals": {
            "corpora_count": len(corpus_stats),
            "articles": sum(x["articles"] for x in corpus_stats),
            "unnumbered_sections": sum(x.get("unnumbered_sections", 0) for x in corpus_stats),
            "paragraphs": sum(x["paragraphs"] for x in corpus_stats),
            "items": sum(x["items"] for x in corpus_stats),
            "open_texture_articles": sum(x["open_texture_articles"] for x in corpus_stats),
            "open_texture_unnumbered_sections": sum(x.get("open_texture_unnumbered_sections", 0) for x in corpus_stats),
            "resolved_refs": len(in_scope_resolved),
            "in_scope_resolved_refs": len(in_scope_resolved),
            "located_historical_refs": len(historical_refs),
            "external_refs": len(external_refs),
            "unresolved_refs": len(unresolved_refs),
            "parenthesis_issues": len(paren_issues_all),
            "numbering_issues": len(numbering_issues_all),
        },
        "repealed_paragraphs": repeal_rows,
        "historical_ref_details": historical_ref_details(
            historical_refs, repeal_rows, statutes, authority_digests,
        ),
        "external_ref_details": [
            {
                "source": f"{r.source_law_id}#art{r.source_article}p{r.source_para}",
                "target": f"{r.target_law_id}#art{r.target_article}",
                "words": r.words,
            }
            for r in external_refs
        ],
        "parenthesis_issue_details": paren_issues_all,
        "numbering_issue_details": numbering_issues_all,
    }
    outputs[root / "reports" / "skeleton_audit.json"] = json.dumps(
        audit_report, ensure_ascii=False, indent=2
    )

    outputs[root / "reports" / "civil_structure_refs.json"] = json.dumps(
        structural_references(root, parsed_articles), ensure_ascii=False, indent=2
    )

    fault_rows = build_fault_rows(mechanical_faults)
    fault_fields = [
        "id",
        "family",
        "kind",
        "basis",
        "taxonomy",
        "citation_zh",
        "provision_id",
        "words",
        "target_citation",
        "explanation_zh",
        "explanation_en",
        "lean_decl",
        "lean_file",
        "featured",
        "reviewStatus",
    ]
    outputs[root / "results" / "SCHEMA.md"] = render_results_schema()
    outputs[root / "results" / "faults.csv"] = render_csv(fault_rows, fault_fields)
    outputs[root / "results" / "faults.json"] = json.dumps(fault_rows, ensure_ascii=False, indent=2)
    outputs[root / "results" / "faults.jsonl"] = "\n".join(
        json.dumps(r, ensure_ascii=False) for r in fault_rows
    )

    confirmed = [row for row in fault_rows if row["reviewStatus"] == "confirmed"]
    for fam in ("reference", "numbering", "wording", "logic", "outdated"):
        fam_rows = [r for r in confirmed if r["family"] == fam]
        outputs[root / "results" / "by-family" / f"{fam}.csv"] = render_csv(fam_rows, fault_fields)

    summary_counts: Dict[tuple[str, str, str], int] = {}
    for r in confirmed:
        key = (r["family"], r["kind"], r["basis"])
        summary_counts[key] = summary_counts.get(key, 0) + 1

    summary_rows = [
        {"family": k[0], "kind": k[1], "basis": k[2], "count": v}
        for k, v in sorted(summary_counts.items())
    ]
    outputs[root / "results" / "summary.csv"] = render_csv(
        summary_rows, ["family", "kind", "basis", "count"]
    )
    outputs[root / "results" / "summary.json"] = json.dumps(
        {
            "total_faults": len(confirmed),
            "total_registered": len(fault_rows),
            "under_review": len(fault_rows) - len(confirmed),
            "proved": sum(1 for r in confirmed if r["basis"] == "proved"),
            "mechanical": sum(1 for r in confirmed if r["basis"] == "mechanical"),
            "reading": sum(1 for r in confirmed if r["basis"] == "reading"),
            "by_taxonomy": {
                "legislativeDefect": sum(1 for r in confirmed if r["taxonomy"] == "legislativeDefect"),
                "interpretiveGap": sum(1 for r in confirmed if r["taxonomy"] == "interpretiveGap"),
                "constructiveLeave": sum(1 for r in confirmed if r["taxonomy"] == "constructiveLeave"),
            },
            "breakdown": summary_rows,
        },
        ensure_ascii=False,
        indent=2,
    )

    relocated, obsolete = relocate_statute_outputs(
        generated_dir, outputs, editions, module_names=module_names
    )
    relocated_statute_paths: dict[str, set[pathlib.Path]] = {}
    for c in editions:
        law = c["id"]
        dept = c.get("department")
        paths: set[pathlib.Path] = set()
        for raw_p in statute_paths_by_id[law]:
            rel = raw_p.relative_to(generated_dir)
            paths.add(generated_dir / dept / rel if dept else raw_p)
        relocated_statute_paths[law] = paths

    # Previously sharded laws may now render a single file. Still check their
    # own part directories, never those of an unselected statute under --only.
    sharded_modules = set(module_names.values())
    return {
        "outputs": relocated,
        "obsolete": obsolete,
        "audit_report": audit_report,
        "fault_rows": fault_rows,
        "editions": editions,
        "module_names": module_names,
        "statute_paths_by_id": relocated_statute_paths,
        "sharded_modules": sharded_modules,
    }


def _split_global_and_statute_outputs(
    root: pathlib.Path, outputs: dict[pathlib.Path, str]
) -> tuple[dict[pathlib.Path, str], dict[pathlib.Path, str]]:
    global_out: dict[pathlib.Path, str] = {}
    statute_out: dict[pathlib.Path, str] = {}
    for path, content in outputs.items():
        rel = path.relative_to(root).as_posix()
        if rel in GLOBAL_SKELETON_OUTPUTS:
            global_out[path] = content
        else:
            statute_out[path] = content
    return global_out, statute_out


def main(argv: List[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Build or check Lean 4 statutory skeleton and results.")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Verify all generated files (per-statute + global) match corpus without modifying disk.")
    mode.add_argument("--check-topic", action="store_true", help="Verify per-statute generated Lean files on disk and check global skeleton outputs in isolation for topic PRs.")
    mode.add_argument("--exclude-global", action="store_true", help="Regenerate only per-statute generated Lean files, leaving global skeleton outputs untouched.")
    mode.add_argument("--only", action="append", metavar="CORPUS_ID", help="Regenerate only the per-statute generated Lean file(s) for the specified corpus ID(s).")
    parser.add_argument("--base", help="Base commit SHA for --check-topic global output isolation checks.")
    args = parser.parse_args(argv)
    if args.base is not None and not args.check_topic:
        parser.error("--base requires --check-topic")
    if args.base:
        try:
            args.base = topic_merge_base(ROOT, args.base)
        except TopicBaseError as exc:
            print(exc, file=sys.stderr)
            return 1

    built = build_all_outputs(ROOT)

    outputs: dict[pathlib.Path, str] = built["outputs"]
    obsolete: dict[pathlib.Path, str] = built["obsolete"]
    audit_report = built["audit_report"]
    fault_rows = built["fault_rows"]
    statute_paths_by_id: dict[str, set[pathlib.Path]] = built["statute_paths_by_id"]
    sharded_modules: set[str] = built["sharded_modules"]
    generated_dir = ROOT / "CnLaw" / "Generated"

    if args.only:
        unknown = [cid for cid in args.only if cid not in statute_paths_by_id]
        if unknown:
            print(f"Unknown corpus ID(s) for --only: {', '.join(unknown)}", file=sys.stderr)
            return 1
        target_paths = {p for cid in args.only for p in statute_paths_by_id[cid]}
        selected = {p: outputs[p] for p in target_paths if p in outputs}
        selected_obsolete = {
            p: src
            for p, src in obsolete.items()
            if p.stem in {built["module_names"][cid] for cid in args.only}
            or p.parent.name in {built["module_names"][cid] for cid in args.only}
        }
        selected_sharded = {built["module_names"][cid] for cid in args.only}
        try:
            sync_generated_outputs(
                generated_dir,
                selected,
                check=False,
                obsolete=selected_obsolete,
                sharded_modules=selected_sharded,
            )
        except ValueError as exc:
            print(exc, file=sys.stderr)
            return 1
        print(f"Generated {len(selected)} per-statute skeleton file(s) for: {', '.join(args.only)}")
        return 0

    if args.exclude_global:
        _, statute_outputs = _split_global_and_statute_outputs(ROOT, outputs)
        try:
            sync_generated_outputs(
                generated_dir,
                statute_outputs,
                check=False,
                obsolete=obsolete,
                sharded_modules=sharded_modules,
            )
        except ValueError as exc:
            print(exc, file=sys.stderr)
            return 1
        print(f"Synchronized {len(statute_outputs)} per-statute skeleton file(s) (global aggregates excluded).")
        return 0

    if args.check_topic:
        global_outputs, statute_outputs = _split_global_and_statute_outputs(ROOT, outputs)
        try:
            mismatches = sync_generated_outputs(
                generated_dir,
                statute_outputs,
                check=True,
                obsolete=obsolete,
                sharded_modules=sharded_modules,
            )
        except ValueError as exc:
            print(exc, file=sys.stderr)
            return 1
        if mismatches:
            print("TOPIC SKELETON CHECK FAILED. Out-of-date per-statute skeleton file(s):", file=sys.stderr)
            path_to_id = {p: cid for cid, paths in statute_paths_by_id.items() for p in paths}
            hint_ids = sorted({path_to_id[m] for m in mismatches if m in path_to_id})
            for m in mismatches:
                print(f"  - {m.relative_to(ROOT)}", file=sys.stderr)
            if hint_ids:
                only_flags = " ".join(f"--only {cid}" for cid in hint_ids)
                print(f"Regenerate with: python scripts/build_skeleton.py {only_flags}", file=sys.stderr)
            return 1

        if args.base:
            partial_errors: list[str] = []
            for path, content in sorted(global_outputs.items()):
                rel = path.relative_to(ROOT).as_posix()
                if not path.exists():
                    partial_errors.append(f"Missing global skeleton output: {rel}")
                    continue
                current = path.read_text(encoding="utf-8").replace("\r\n", "\n")
                expected = _normalize_output_text(content)
                if current == expected:
                    continue
                try:
                    prev = read_base_file(ROOT, args.base, rel)
                except TopicBaseError as exc:
                    print(exc, file=sys.stderr)
                    return 1
                if prev is None or current != prev.replace("\r\n", "\n"):
                    partial_errors.append(
                        f"{rel}: modified without matching full regeneration; restore with `git checkout {args.base} -- {rel}`"
                    )
            if partial_errors:
                for err in partial_errors:
                    print(f"ERROR: {err}", file=sys.stderr)
                return 1
        print(
            f"Topic skeleton check passed ({len(statute_outputs)} per-statute files verified, "
            f"{len(global_outputs)} global outputs checked in isolation)."
        )
        return 0

    try:
        mismatches = sync_generated_outputs(
            generated_dir, outputs, check=args.check, obsolete=obsolete, sharded_modules=sharded_modules
        )
    except ValueError as exc:
        print(exc, file=sys.stderr)
        return 1

    if args.check:
        if mismatches:
            print("SYNC CHECK FAILED. Out-of-date files:")
            for m in mismatches:
                print(f"  - {m.relative_to(ROOT)}")
            return 1
        print(f"Sync check passed ({len(outputs)} generated files up to date).")
        return 0

    print(
        f"Generated {len(outputs)} files: "
        f"{audit_report['totals']['articles']} articles, "
        f"{audit_report['totals']['in_scope_resolved_refs']} resolved refs, "
        f"{len(fault_rows)} cataloged faults."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
