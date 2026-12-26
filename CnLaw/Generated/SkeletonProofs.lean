import CnLaw.Kernel.Index
import CnLaw.Kernel.Fault
import CnLaw.Generated.Social.PensionSystemTransition
import CnLaw.Generated.Social.SocialInsuranceLaw
import CnLaw.Generated.Social.UnemploymentInsuranceRegulation
import CnLaw.Generated.Social.UnemploymentBenefitMeasures
import CnLaw.Generated.Social.LaborContractLaw
import CnLaw.Generated.Social.LaborContractLawImpl
import CnLaw.Generated.Social.LaborDispatchInterimRules
import CnLaw.Generated.Procedural.LaborArbitrationLaw
import CnLaw.Generated.Social.AnnualLeaveRegulation
import CnLaw.Generated.Social.AnnualLeaveMeasures
import CnLaw.Generated.Social.EnterpriseAnnuityMeasures
import CnLaw.Generated.Social.PensionTransferMeasures
import CnLaw.Generated.Social.PensionTransferOpinions
import CnLaw.Generated.Economic.IncomeTaxLaw
import CnLaw.Generated.Social.WorkInjuryRegulationArticle43
import CnLaw.Generated.Economic.IncomeTaxImpl
import CnLaw.Generated.CivilCommercial.CivilCodeProperty
import CnLaw.Generated.CivilCommercial.CivilCodeContracts
import CnLaw.Generated.CivilCommercial.CivilCodeSuccession
import CnLaw.Generated.CivilCommercial.CivilCodeSuccessionInterp1
import CnLaw.Generated.CivilCommercial.EnterpriseBankruptcyLaw
import CnLaw.Generated.CivilCommercial.CompanyLaw
import CnLaw.Generated.Social.LaborDisputeInterp1
import CnLaw.Generated.Social.LaborDisputeInterp2
import CnLaw.Generated.Social.PublicInstitutionServiceReply
import CnLaw.Generated.Social.TradeUnionLawInterp
import CnLaw.Generated.Social.WorkInjuryAdminInterp
import CnLaw.Generated.Social.EnterpriseAnnuityFund
import CnLaw.Generated.Social.PublicInstitutionPersonnelInterp
import CnLaw.Generated.Constitutional.LegislationLaw
import CnLaw.Generated.CivilCommercial.CivilCodeTimeEffect
import CnLaw.Generated.CivilCommercial.CivilCodeGeneralInterp
import CnLaw.Generated.CivilCommercial.CivilCodePropertyInterp1
import CnLaw.Generated.CivilCommercial.CivilCodeSecurityInterp
import CnLaw.Generated.CivilCommercial.CivilCodeContractGeneralInterp
import CnLaw.Generated.CivilCommercial.CivilCodeFamilyInterp2
import CnLaw.Generated.CivilCommercial.CivilCodeFamilyInterp1
import CnLaw.Generated.CivilCommercial.CivilCodeTortInterp1
import CnLaw.Generated.Procedural.CivilCriminalOverlap
import CnLaw.Generated.Ecology.EcologicalTortInterp
import CnLaw.Generated.Ecology.EcologicalPunitiveInterp
import CnLaw.Generated.CivilCommercial.ConstructionContractInterp2
import CnLaw.Generated.CivilCommercial.TrafficAccidentInterp2
import CnLaw.Generated.CivilCommercial.IpPunitiveInterp
import CnLaw.Generated.CivilCommercial.MineralResourcesInterp
import CnLaw.Generated.CivilCommercial.BridePriceRules
import CnLaw.Generated.CivilCommercial.PersonalInjuryInterp
import CnLaw.Generated.CivilCommercial.OnlineConsumerInterp1
import CnLaw.Generated.CivilCommercial.FacialRecognitionRules
import CnLaw.Generated.CivilCommercial.ConstructionContractInterp1
import CnLaw.Generated.CivilCommercial.CivilLimitationInterp
import CnLaw.Generated.CivilCommercial.SaleContractInterp
import CnLaw.Generated.CivilCommercial.PrivateLendingInterp
import CnLaw.Generated.CivilCommercial.CondominiumOwnershipInterp
import CnLaw.Generated.CivilCommercial.PropertyServiceInterp
import CnLaw.Generated.CivilCommercial.TrafficAccidentInterp1
import CnLaw.Generated.Criminal.CriminalLawGeneral
import CnLaw.Generated.Economic.BeneficialOwnershipMeasures
import CnLaw.Generated.CivilCommercial.BankruptcyInterp2
import CnLaw.Generated.CivilCommercial.BankruptcyPendingCases
import CnLaw.Generated.CivilCommercial.CivilCodeGeneral
import CnLaw.Generated.CivilCommercial.CivilCodePersonality
import CnLaw.Generated.CivilCommercial.CivilCodeFamily
import CnLaw.Generated.CivilCommercial.CivilCodeTort
import CnLaw.Generated.CivilCommercial.CivilCodeSupplementary
import CnLaw.Generated.CivilCommercial.InsuranceLawArticle56
import CnLaw.Generated.CivilCommercial.ConsumerProtectionLaw
import CnLaw.Generated.CivilCommercial.ConsumerProtectionImpl
import CnLaw.Generated.Administrative.RoadTrafficSafetyLaw
import CnLaw.Generated.Administrative.RoadTrafficSafetyLawImpl
import CnLaw.Generated.Social.GradualRetirementDecision
import CnLaw.Generated.Social.FlexibleRetirementInterimMeasures
import CnLaw.Generated.Administrative.AdministrativePenaltyLaw
import CnLaw.Generated.Social.LegalAidLaw
import CnLaw.Generated.Social.DisabilityAllowanceMeasures
import CnLaw.Generated.Social.WorkInjuryRegulationArticle17
import CnLaw.Generated.Social.EnterprisePensionSurvivorMeasures
import CnLaw.Generated.Social.OccupationalAnnuityMeasures
import CnLaw.Generated.Social.ShanghaiResidentPensionImplementation
import CnLaw.Generated.Social.ShanghaiResidentPensionSubsidy
import CnLaw.Generated.Social.PersonalPensionWithdrawalNotice
import CnLaw.Generated.Social.LaborLaw
import CnLaw.Generated.Social.WorkTimeWageConversion2025
import CnLaw.Generated.Procedural.LaborArbitrationCaseRules
import CnLaw.Generated.Social.MigrantWorkerWagePaymentRegulation
import CnLaw.Generated.Social.WorkInjuryRegulationArticle34
import CnLaw.Generated.Social.WorkInjuryRegulationArticle35
import CnLaw.Generated.Social.MedicalLeaveRegulation
import CnLaw.Generated.Social.SocialInsuranceLawImplementation
import CnLaw.Generated.Social.ShanghaiEnterprisePensionNotice
import CnLaw.Generated.Social.EmployeePensionDecision
import CnLaw.Generated.Social.SocialInsuranceFundAdvanceMeasures
import CnLaw.Generated.Social.WomenWorkersProtection
import CnLaw.Generated.Social.PersonalPensionMeasures
import CnLaw.Generated.Social.WorkInjuryRegulationArticles39To41
import CnLaw.Generated.Social.WorkInjuryRegulationArticles26To28
import CnLaw.Generated.Social.WorkInjuryRegulationArticle44
import CnLaw.Generated.Social.ShenzhenWagePayment
import CnLaw.Generated.Social.SocialInsuranceAdministrationArticle46
import CnLaw.Generated.Economic.PersonalPensionTaxNotice
import CnLaw.Generated.Social.LaborInspectionRegulationArticle20
import CnLaw.Generated.Social.BeijingSocialInsuranceBases2026
import CnLaw.Generated.Social.ChildLaborProhibition
import CnLaw.Generated.Social.BeijingPensionAdjustment2025
import CnLaw.Generated.Social.HeatPreventionMeasures
import CnLaw.Generated.Social.OlderUnemployedPensionNotice
import CnLaw.Generated.Social.SocialInsuranceAdministrationArticle18
import CnLaw.Generated.Social.ForeignWorkerInsurance
import CnLaw.Generated.Social.WorkInjuryRegulationArticle37
import CnLaw.Generated.Social.WorkInjuryRegulationArticle64
import CnLaw.Generated.Social.WagePayment
import CnLaw.Generated.Social.CollectiveContractRules
import CnLaw.Generated.Social.SocialInsuranceHandlingArticle26
import CnLaw.Generated.Economic.IitTransitionNotice
import CnLaw.Generated.Social.SocialInsuranceHandlingArticle20
import CnLaw.Generated.Social.SocialInsuranceHandlingArticle55
import CnLaw.Generated.Social.SocialInsuranceAdministrationArticle24
import CnLaw.Generated.Social.MedicalSecurityFundRegulation
import CnLaw.Generated.Social.ShanghaiResidentPensionMeasures
import CnLaw.Generated.Administrative.PublicInstitutionPersonnel
import CnLaw.Generated.Administrative.PublicInstitutionPersonnelArticle14
import CnLaw.Generated.Social.ConstructionWageGuarantee
import CnLaw.Generated.Administrative.PublicInstitutionAbsence
import CnLaw.Generated.Administrative.PublicInstitutionArticle16
import CnLaw.Generated.Social.LaborInspectionRegulationArticle17
import CnLaw.Generated.Social.IllegalEmploymentCompensation
import CnLaw.Generated.Social.SocialInsuranceAdministrationArticle31
import CnLaw.Generated.Social.PensionFundInvestment
import CnLaw.Generated.Social.WorkInjuryRegulationArticle25
import CnLaw.Generated.Procedural.OnlineJudicialAuction
import CnLaw.Generated.Procedural.LitigationFeeMeasures
import CnLaw.Generated.Economic.SmePaymentRegulation
import CnLaw.Generated.Economic.NetworkDataSecurityRegulation
import CnLaw.Generated.CivilCommercial.PrivateFundRegulation
import CnLaw.Generated.CivilCommercial.PublicFundOperationMeasures
import CnLaw.Generated.Economic.CacCrossBorderFlows2024
import CnLaw.Generated.Economic.AuctionLaw
import CnLaw.Generated.CivilCommercial.ForeignRelatedCivilLaw
import CnLaw.Generated.CivilCommercial.InvestorSuitabilityMeasures
import CnLaw.Generated.Social.MedicalInsuranceLaw
import CnLaw.Generated.CivilCommercial.PatentLaw
import CnLaw.Generated.CivilCommercial.PrivateFundInterimMeasures
import CnLaw.Generated.CivilCommercial.SecuritiesFuturesInvestmentConsulting
import CnLaw.Generated.Social.SocialAssistanceLaw
import CnLaw.Generated.CivilCommercial.TenderBiddingLaw

/-!
# CnLaw.Generated.SkeletonProofs — 全量语料内核级结构与引用证明

由 `scripts/build_skeleton.py` 自动生成，所有定理均由 Lean 4 内核通过 `by decide` 严格验证。
-/

namespace CnLaw.Generated
open CnLaw

def resolvedRefs_chunk_0 : List Ref := [
  { site := { sec := CnLaw.Generated.SocialInsuranceLaw.sec_41, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.SocialInsuranceLaw.sec_63, path := "", idx := none }, words := "本法第六十三条" },
  { site := { sec := CnLaw.Generated.UnemploymentBenefitMeasures.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_32, path := "", idx := none }, words := "《中华人民共和国劳动法》第三十二条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_39, path := "", idx := none }, words := "本法第三十九条和第四十条第一项、第二项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "本法第三十九条和第四十条第一项、第二项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_17, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_17, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_39, path := "", idx := none }, words := "本法第三十九条和第四十条第一项、第二项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "本法第三十九条和第四十条第一项、第二项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_24, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_24, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_22, path := "", idx := none }, words := "本法第二十二条和第二十三条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_23, path := "", idx := none }, words := "本法第二十二条和第二十三条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_26, path := "1", idx := some 0 }, words := "本法第二十六条第一款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_26, path := "1", idx := some 0 }, words := "本法第二十六条第一款第一项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_41, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_41, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_42, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "本法第四十条、第四十一条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_42, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_41, path := "", idx := none }, words := "本法第四十条、第四十一条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_45, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_42, path := "", idx := none }, words := "本法第四十二条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "", idx := none }, words := "本法第三十八条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_36, path := "", idx := none }, words := "本法第三十六条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "本法第四十条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_41, path := "1", idx := some 0 }, words := "本法第四十一条第一款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_44, path := "", idx := none }, words := "本法第四十四条第一项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_48, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_87, path := "", idx := none }, words := "本法第八十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_58, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_17, path := "", idx := none }, words := "本法第十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_63, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_63, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_65, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_36, path := "", idx := none }, words := "本法第三十六条、第三十八条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_65, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "", idx := none }, words := "本法第三十六条、第三十八条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_65, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_39, path := "", idx := none }, words := "本法第三十九条和第四十条第一项、第二项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_65, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "本法第三十九条和第四十条第一项、第二项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_66, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_66, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_84, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_84, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_86, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_26, path := "", idx := none }, words := "本法第二十六条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_87, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "本法第四十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_97, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "2", idx := some 1 }, words := "本法第十四条第二款第三项" },
  { site := { sec := CnLaw.Generated.LaborContractLaw.sec_97, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "", idx := none }, words := "本法第四十六条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_82, path := "", idx := none }, words := "劳动合同法第八十二条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "劳动合同法第四十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_6, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLawImpl.sec_6, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_82, path := "", idx := none }, words := "劳动合同法第八十二条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_7, path := "", idx := none }, words := "劳动合同法第七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "2", idx := some 1 }, words := "劳动合同法第十四条第二款" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "2", idx := some 1 }, words := "劳动合同法第十四条第二款" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_18, path := "", idx := none }, words := "劳动合同法第十八条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_44, path := "", idx := none }, words := "劳动合同法第四十四条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_22, path := "2", idx := some 1 }, words := "劳动合同法第二十二条第二款" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_22, path := "", idx := none }, words := "劳动合同法第二十二条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "劳动合同法第四十条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "劳动合同法第四十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "劳动合同法第四十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_87, path := "", idx := none }, words := "劳动合同法第八十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_26, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "", idx := none }, words := "劳动合同法第三十八条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_27, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "劳动合同法第四十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_28, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_67, path := "", idx := none }, words := "劳动合同法第六十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_62, path := "", idx := none }, words := "劳动合同法第六十二条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_31, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "", idx := none }, words := "劳动合同法第四十六条、第四十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_31, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "劳动合同法第四十六条、第四十七条" },
  { site := { sec := CnLaw.Generated.LaborContractLawImpl.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_48, path := "", idx := none }, words := "劳动合同法第四十八条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_3, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_4, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_4, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_8, path := "", idx := none }, words := "劳动合同法第八条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_62, path := "", idx := none }, words := "劳动合同法第六十二条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "劳动合同法第四十条第三项、第四十一条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_41, path := "", idx := none }, words := "劳动合同法第四十条第三项、第四十一条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_42, path := "", idx := none }, words := "劳动合同法第四十二条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_12, path := "1", idx := some 0 }, words := "本规定第十二条第一款第一项" },
]

def resolvedRefs_chunk_1 : List Ref := [
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_12, path := "", idx := none }, words := "本规定第十二条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_15, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_12, path := "", idx := none }, words := "本规定第十二条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "", idx := none }, words := "劳动合同法第四十六条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_15, path := "", idx := none }, words := "本规定第十五条、第十六条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_16, path := "", idx := none }, words := "本规定第十五条、第十六条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_92, path := "", idx := none }, words := "劳动合同法第九十二条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_48, path := "", idx := none }, words := "劳动合同法第四十八条、第八十七条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_87, path := "", idx := none }, words := "劳动合同法第四十八条、第八十七条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_3, path := "3", idx := some 2 }, words := "本规定第三条第三款" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_6, path := "", idx := none }, words := "本规定第六条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_83, path := "", idx := none }, words := "劳动合同法第八十三条" },
  { site := { sec := CnLaw.Generated.LaborDispatchInterimRules.sec_24, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_92, path := "2", idx := some 1 }, words := "劳动合同法第九十二条第二款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_27, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_27, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_27, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_27, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_27, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_27, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_33, path := "", idx := none }, words := "本法第三十三条第四项" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_48, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_47, path := "", idx := none }, words := "本法第四十七条" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_49, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_47, path := "", idx := none }, words := "本法第四十七条" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_49, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_49, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_47, path := "", idx := none }, words := "本法第四十七条" },
  { site := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_3, path := "", idx := none }, words := "本办法第三条" },
  { site := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_5, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_5, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_11, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_11, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_11, path := "1", idx := some 0 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_11, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_11, path := "2", idx := some 1 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_12, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AnnualLeaveMeasures.sec_3, path := "", idx := none }, words := "本办法第三条" },
  { site := { sec := CnLaw.Generated.EnterpriseAnnuityMeasures.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseAnnuityMeasures.sec_12, path := "", idx := none }, words := "本办法第十二条" },
  { site := { sec := CnLaw.Generated.IncomeTaxLaw.sec_2, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_2, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.IncomeTaxLaw.sec_4, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_4, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.IncomeTaxLaw.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_8, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_4, path := "1", idx := some 0 }, words := "个人所得税法第四条第一款第二项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_4, path := "1", idx := some 0 }, words := "个人所得税法第四条第一款第三项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_4, path := "1", idx := some 0 }, words := "个人所得税法第四条第一款第四项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_4, path := "1", idx := some 0 }, words := "个人所得税法第四条第一款第八项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "1", idx := some 0 }, words := "个人所得税法第六条第一款第一项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "1", idx := some 0 }, words := "个人所得税法第六条第一款第二项、第四项、第六项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "1", idx := some 0 }, words := "个人所得税法第六条第一款第三项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "1", idx := some 0 }, words := "个人所得税法第六条第一款第五项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_16, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.IncomeTaxImpl.sec_16, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_16, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.IncomeTaxImpl.sec_16, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_16, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "1", idx := some 0 }, words := "个人所得税法第六条第一款第五项" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_6, path := "3", idx := some 2 }, words := "个人所得税法第六条第三款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_7, path := "", idx := none }, words := "个人所得税法第七条" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_21, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_7, path := "", idx := none }, words := "个人所得税法第七条" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_21, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.IncomeTaxImpl.sec_21, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_8, path := "2", idx := some 1 }, words := "个人所得税法第八条第二款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_24, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.IncomeTaxImpl.sec_24, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_26, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_10, path := "2", idx := some 1 }, words := "个人所得税法第十条第二款" },
  { site := { sec := CnLaw.Generated.IncomeTaxImpl.sec_33, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.IncomeTaxLaw.sec_17, path := "", idx := none }, words := "个人所得税法第十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_278, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_278, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_327, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_243, path := "", idx := none }, words := "本法第二百四十三条、第二百四十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_327, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_245, path := "", idx := none }, words := "本法第二百四十三条、第二百四十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_332, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_332, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_338, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_243, path := "", idx := none }, words := "本法第二百四十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_358, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_243, path := "", idx := none }, words := "本法第二百四十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_372, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_372, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_394, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_394, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_395, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_395, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_397, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_397, path := "1", idx := some 0 }, words := "前款" },
]

def resolvedRefs_chunk_2 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_402, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_395, path := "1", idx := some 0 }, words := "本法第三百九十五条第一款第一项至第三项" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_411, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_396, path := "", idx := none }, words := "本法第三百九十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_412, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_412, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_414, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_414, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_425, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_425, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_430, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_430, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_447, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_447, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeProperty.sec_452, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_452, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_466, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_142, path := "1", idx := some 0 }, words := "本法第一百四十二条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_474, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_137, path := "", idx := none }, words := "本法第一百三十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_475, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_141, path := "", idx := none }, words := "本法第一百四十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_484, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_137, path := "", idx := none }, words := "本法第一百三十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_485, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_141, path := "", idx := none }, words := "本法第一百四十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_497, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_506, path := "", idx := none }, words := "本法第五百零六条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_502, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_502, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_511, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_520, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_519, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_528, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_527, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_580, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_580, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_582, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_602, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条、第五百一十一条第四项" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_602, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_511, path := "", idx := none }, words := "本法第五百一十条、第五百一十一条第四项" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_603, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_607, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_603, path := "2", idx := some 1 }, words := "本法第六百零三条第二款第一项" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_608, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_603, path := "2", idx := some 1 }, words := "本法第六百零三条第二款第二项" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_613, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_612, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_616, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_616, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_511, path := "", idx := none }, words := "本法第五百一十一条第一项" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_617, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_582, path := "", idx := none }, words := "本法第五百八十二条至第五百八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_617, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_583, path := "", idx := none }, words := "本法第五百八十二条至第五百八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_617, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_584, path := "", idx := none }, words := "本法第五百八十二条至第五百八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_619, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_621, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_621, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_621, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_621, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_626, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条、第五百一十一条第二项和第五项" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_626, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_511, path := "", idx := none }, words := "本法第五百一十条、第五百一十一条第二项和第五项" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_627, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_628, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_637, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_643, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_642, path := "1", idx := some 0 }, words := "前条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_654, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_654, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_658, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_658, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_660, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_660, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_674, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_675, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_709, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_713, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_713, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_721, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_730, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_757, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_782, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_806, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_793, path := "", idx := none }, words := "本法第七百九十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_818, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_818, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_823, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_823, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_827, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_619, path := "", idx := none }, words := "本法第六百一十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_827, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_827, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_828, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_828, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_831, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_833, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_858, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_858, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_858, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_861, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_868, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_868, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_872, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_872, path := "1", idx := some 0 }, words := "前款" },
]

def resolvedRefs_chunk_3 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_873, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_873, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_875, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_889, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_894, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_894, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_902, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_906, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_906, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_946, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_946, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_949, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_949, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_955, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_956, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_956, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_963, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_976, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "本法第五百一十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_978, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_972, path := "", idx := none }, words := "本法第九百七十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_979, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_979, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_980, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_979, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CivilCodeContracts.sec_980, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_979, path := "1", idx := some 0 }, words := "前条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_1, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_48, path := "", idx := none }, words := "民法典第四十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1130, path := "", idx := none }, words := "民法典第一千一百三十条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "", idx := none }, words := "民法典第一千一百二十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "1", idx := some 0 }, words := "民法典第一千一百二十五条第一款第三项" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "1", idx := some 0 }, words := "民法典第一千一百二十五条第一款第一项或者第二项" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "1", idx := some 0 }, words := "民法典第一千一百二十五条第一款第四项" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1127, path := "", idx := none }, words := "民法典第一千一百二十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1131, path := "", idx := none }, words := "民法典第一千一百三十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1129, path := "", idx := none }, words := "民法典第一千一百二十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1131, path := "", idx := none }, words := "民法典第一千一百三十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1131, path := "", idx := none }, words := "民法典第一千一百三十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeSuccessionInterp1.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1131, path := "", idx := none }, words := "民法典第一千一百三十一条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "", idx := none }, words := "本法第二条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_10, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_10, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_10, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_10, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_10, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_10, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "", idx := none }, words := "本法第二条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_15, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_15, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_17, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_17, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_26, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_69, path := "", idx := none }, words := "本法第六十九条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "1", idx := some 0 }, words := "本法第二条第一款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_31, path := "", idx := none }, words := "本法第三十一条、第三十二条或者第三十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "本法第三十一条、第三十二条或者第三十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_33, path := "", idx := none }, words := "本法第三十一条、第三十二条或者第三十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_37, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_37, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_58, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_57, path := "", idx := none }, words := "本法第五十七条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_59, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_61, path := "1", idx := some 0 }, words := "本法第六十一条第一款第七项、第十项" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_61, path := "1", idx := some 0 }, words := "本法第六十一条第一款第八项、第九项" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_61, path := "1", idx := some 0 }, words := "本法第六十一条第一款第十项" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_66, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "1", idx := some 0 }, words := "本法第六十五条第一款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_66, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "2", idx := some 1 }, words := "本法第六十五条第二款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_69, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_69, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_73, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_73, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_79, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_79, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_83, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_82, path := "1", idx := some 0 }, words := "本法第八十二条第一款第二项" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_87, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_82, path := "1", idx := some 0 }, words := "本法第八十二条第一款第一项" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_87, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_113, path := "", idx := none }, words := "本法第一百一十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_87, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_87, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_88, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_87, path := "", idx := none }, words := "本法第八十七条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_93, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_93, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_93, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_93, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_103, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_103, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_104, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_104, path := "2", idx := some 1 }, words := "前款" },
]

def resolvedRefs_chunk_4 : List Ref := [
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_104, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_104, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_110, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_109, path := "", idx := none }, words := "本法第一百零九条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_111, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_65, path := "1", idx := some 0 }, words := "本法第六十五条第一款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_116, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_117, path := "2", idx := some 1 }, words := "本法第一百一十七条第二款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_117, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_117, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_43, path := "4", idx := some 3 }, words := "本法第四十三条第四款或者第一百二十条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_120, path := "", idx := none }, words := "本法第四十三条第四款或者第一百二十条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_31, path := "", idx := none }, words := "本法第三十一条、第三十二条、第三十三条、第三十六条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "本法第三十一条、第三十二条、第三十三条、第三十六条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_33, path := "", idx := none }, words := "本法第三十一条、第三十二条、第三十三条、第三十六条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_36, path := "", idx := none }, words := "本法第三十一条、第三十二条、第三十三条、第三十六条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_123, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_125, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_125, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_128, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_31, path := "", idx := none }, words := "本法第三十一条、第三十二条、第三十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_128, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "本法第三十一条、第三十二条、第三十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_128, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_33, path := "", idx := none }, words := "本法第三十一条、第三十二条、第三十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_132, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_113, path := "", idx := none }, words := "本法第一百一十三条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_132, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_109, path := "", idx := none }, words := "本法第一百零九条" },
  { site := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_134, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "", idx := none }, words := "本法第二条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_15, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_15, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_22, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_22, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_23, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_23, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_32, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_32, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_40, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_40, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_51, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_51, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_52, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_51, path := "1", idx := some 0 }, words := "前条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_52, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_52, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_53, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_53, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "1", idx := some 0 }, words := "前四款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "2", idx := some 1 }, words := "前四款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "3", idx := some 2 }, words := "前四款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "4", idx := some 3 }, words := "前四款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_59, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_59, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_60, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_59, path := "1", idx := some 0 }, words := "前条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_67, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_75, path := "", idx := none }, words := "本法第七十五条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_70, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_70, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_76, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_69, path := "", idx := none }, words := "本法第六十九条、第八十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_76, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_83, path := "", idx := none }, words := "本法第六十九条、第八十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_78, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "", idx := none }, words := "本法第一百八十九条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_89, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_89, path := "1", idx := some 0 }, words := "本条第一款、第三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_89, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_89, path := "3", idx := some 2 }, words := "本条第一款、第三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_98, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_48, path := "", idx := none }, words := "本法第四十八条、第四十九条第二款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_98, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_49, path := "2", idx := some 1 }, words := "本法第四十八条、第四十九条第二款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_100, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_154, path := "2", idx := some 1 }, words := "本法第一百五十四条第二款、第三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_100, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_154, path := "3", idx := some 2 }, words := "本法第一百五十四条第二款、第三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_104, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_104, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_44, path := "", idx := none }, words := "本法第四十四条、第四十九条第三款、第五十一条、第五十二条、第五十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_49, path := "3", idx := some 2 }, words := "本法第四十四条、第四十九条第三款、第五十一条、第五十二条、第五十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_51, path := "", idx := none }, words := "本法第四十四条、第四十九条第三款、第五十一条、第五十二条、第五十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_52, path := "", idx := none }, words := "本法第四十四条、第四十九条第三款、第五十一条、第五十二条、第五十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_53, path := "", idx := none }, words := "本法第四十四条、第四十九条第三款、第五十一条、第五十二条、第五十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_110, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "2", idx := some 1 }, words := "本法第五十七条第二款、第三款、第四款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_110, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "3", idx := some 2 }, words := "本法第五十七条第二款、第三款、第四款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_110, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_57, path := "4", idx := some 3 }, words := "本法第五十七条第二款、第三款、第四款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_110, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_110, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_110, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_110, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_112, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_59, path := "1", idx := some 0 }, words := "本法第五十九条第一款、第二款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_112, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_59, path := "2", idx := some 1 }, words := "本法第五十九条第一款、第二款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_112, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_60, path := "", idx := none }, words := "本法第六十条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_115, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_115, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_115, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_115, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_120, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_128, path := "", idx := none }, words := "本法第一百二十八条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_120, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_67, path := "", idx := none }, words := "本法第六十七条、第六十八条第一款、第七十条、第七十一条" },
]

def resolvedRefs_chunk_5 : List Ref := [
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_120, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_68, path := "1", idx := some 0 }, words := "本法第六十七条、第六十八条第一款、第七十条、第七十一条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_120, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_70, path := "", idx := none }, words := "本法第六十七条、第六十八条第一款、第七十条、第七十一条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_120, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_71, path := "", idx := none }, words := "本法第六十七条、第六十八条第一款、第七十条、第七十一条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_130, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_121, path := "1", idx := some 0 }, words := "本法第一百二十一条第一款、第一百三十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_130, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_133, path := "", idx := none }, words := "本法第一百二十一条第一款、第一百三十三条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_130, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_77, path := "", idx := none }, words := "本法第七十七条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_131, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_78, path := "", idx := none }, words := "本法第七十八条至第八十条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_131, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_79, path := "", idx := none }, words := "本法第七十八条至第八十条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_131, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_80, path := "", idx := none }, words := "本法第七十八条至第八十条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_136, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_95, path := "", idx := none }, words := "本法第九十五条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_144, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_144, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_144, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_144, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_146, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_116, path := "3", idx := some 2 }, words := "本法第一百一十六条第三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_152, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_152, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_161, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_161, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_162, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_162, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_162, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_162, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_162, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_162, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_163, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_163, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_163, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_163, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_178, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_178, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_178, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_178, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_180, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_180, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_180, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_180, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_182, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_182, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_185, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_182, path := "", idx := none }, words := "本法第一百八十二条至第一百八十四条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_185, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_183, path := "", idx := none }, words := "本法第一百八十二条至第一百八十四条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_185, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_184, path := "", idx := none }, words := "本法第一百八十二条至第一百八十四条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_186, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_181, path := "", idx := none }, words := "本法第一百八十一条至第一百八十四条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_186, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_182, path := "", idx := none }, words := "本法第一百八十一条至第一百八十四条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_186, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_183, path := "", idx := none }, words := "本法第一百八十一条至第一百八十四条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_186, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_184, path := "", idx := none }, words := "本法第一百八十一条至第一百八十四条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_188, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "1", idx := some 0 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "2", idx := some 1 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "3", idx := some 2 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_189, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_188, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_210, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_210, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_219, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_219, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_219, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_219, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_214, path := "2", idx := some 1 }, words := "本法第二百一十四条第二款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_224, path := "2", idx := some 1 }, words := "前条第二款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_225, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_229, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_231, path := "", idx := none }, words := "本法第二百三十一条" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_229, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_229, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_230, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_229, path := "1", idx := some 0 }, words := "前条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_230, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_230, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_232, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_229, path := "1", idx := some 0 }, words := "本法第二百二十九条第一款第一项、第二项、第四项、第五项" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_233, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_232, path := "1", idx := some 0 }, words := "前条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_233, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_229, path := "1", idx := some 0 }, words := "本法第二百二十九条第一款第四项" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_236, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_236, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_240, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_240, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_241, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_241, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CompanyLaw.sec_251, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_40, path := "", idx := none }, words := "本法第四十条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_85, path := "", idx := none }, words := "劳动合同法第八十五条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_30, path := "2", idx := some 1 }, words := "劳动合同法第三十条第二款" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_16, path := "", idx := none }, words := "调解仲裁法第十六条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_13, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_30, path := "2", idx := some 1 }, words := "劳动合同法第三十条第二款" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_13, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_16, path := "", idx := none }, words := "调解仲裁法第十六条" },
]

def resolvedRefs_chunk_6 : List Ref := [
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_47, path := "", idx := none }, words := "调解仲裁法第四十七条第一项" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_48, path := "", idx := none }, words := "调解仲裁法第四十八条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_49, path := "", idx := none }, words := "调解仲裁法第四十九条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_49, path := "", idx := none }, words := "调解仲裁法第四十九条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_34, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "", idx := none }, words := "劳动合同法第十四条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_35, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_35, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_36, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_36, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_28, path := "", idx := none }, words := "劳动合同法第二十八条、第四十六条、第四十七条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "", idx := none }, words := "劳动合同法第二十八条、第四十六条、第四十七条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "劳动合同法第二十八条、第四十六条、第四十七条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "", idx := none }, words := "劳动合同法第三十八条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_47, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_39, path := "", idx := none }, words := "劳动合同法第三十九条、第四十条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_47, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "劳动合同法第三十九条、第四十条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_47, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_43, path := "", idx := none }, words := "劳动合同法第四十三条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_4, path := "", idx := none }, words := "劳动合同法第四条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_51, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_10, path := "", idx := none }, words := "调解仲裁法第十条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_51, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_10, path := "", idx := none }, words := "调解仲裁法第十条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_3, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_42, path := "", idx := none }, words := "劳动合同法第四十二条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLawImpl.sec_17, path := "", idx := none }, words := "劳动合同法实施条例第十七条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "3", idx := some 2 }, words := "劳动合同法第十四条第三款" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_14, path := "2", idx := some 1 }, words := "劳动合同法第十四条第二款第三项" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "", idx := none }, words := "劳动合同法第三十八条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_48, path := "", idx := none }, words := "劳动合同法第四十八条" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "1", idx := some 0 }, words := "劳动合同法第三十八条第一款第三项" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_19, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_20, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_20, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PublicInstitutionServiceReply.sec_0, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_22, path := "", idx := none }, words := "劳动合同法第二十二条、第二十五条" },
  { site := { sec := CnLaw.Generated.PublicInstitutionServiceReply.sec_0, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_25, path := "", idx := none }, words := "劳动合同法第二十二条、第二十五条" },
  { site := { sec := CnLaw.Generated.PublicInstitutionServiceReply.sec_0, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_22, path := "", idx := none }, words := "劳动合同法第二十二条" },
  { site := { sec := CnLaw.Generated.PublicInstitutionServiceReply.sec_0, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_22, path := "2", idx := some 1 }, words := "劳动合同法第二十二条第二款" },
  { site := { sec := CnLaw.Generated.TradeUnionLawInterp.sec_2, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborLaw.sec_25, path := "", idx := none }, words := "《中华人民共和国劳动法》第二十五条第（二）项、第（三）项或者第（四）项" },
  { site := { sec := CnLaw.Generated.TradeUnionLawInterp.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_46, path := "", idx := none }, words := "劳动合同法第四十六条、第四十七条" },
  { site := { sec := CnLaw.Generated.TradeUnionLawInterp.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_47, path := "", idx := none }, words := "劳动合同法第四十六条、第四十七条" },
  { site := { sec := CnLaw.Generated.TradeUnionLawInterp.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_188, path := "", idx := none }, words := "民法典第一百八十八条" },
  { site := { sec := CnLaw.Generated.WorkInjuryAdminInterp.sec_1, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.WorkInjuryAdminInterp.sec_1, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.WorkInjuryAdminInterp.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.WorkInjuryAdminInterp.sec_3, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_25, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_25, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_52, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_48, path := "", idx := none }, words := "本办法第四十八条、第五十条" },
  { site := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_52, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_50, path := "", idx := none }, words := "本办法第四十八条、第五十条" },
  { site := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_67, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseAnnuityFund.sec_67, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_11, path := "", idx := none }, words := "本法第十一条" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_19, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_81, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_81, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_81, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_81, path := "3", idx := some 2 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_81, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_81, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_82, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_11, path := "", idx := none }, words := "本法第十一条" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_82, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_81, path := "1", idx := some 0 }, words := "本法第八十一条第一款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_82, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_82, path := "1", idx := some 0 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_82, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_82, path := "2", idx := some 1 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_93, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_93, path := "1", idx := some 0 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_93, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_93, path := "2", idx := some 1 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_108, path := "", idx := none }, words := "本法第一百零八条" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_108, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_85, path := "2", idx := some 1 }, words := "本法第八十五条第二款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_110, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_110, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_112, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_112, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LegislationLaw.sec_119, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LegislationLaw.sec_48, path := "2", idx := some 1 }, words := "本法第四十八条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_185, path := "", idx := none }, words := "民法典第一百八十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_401, path := "", idx := none }, words := "民法典第四百零一条和第四百二十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_428, path := "", idx := none }, words := "民法典第四百零一条和第四百二十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_496, path := "", idx := none }, words := "民法典第四百九十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_565, path := "2", idx := some 1 }, words := "民法典第五百六十五条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_580, path := "1", idx := some 0 }, words := "民法典第五百八十条第一款第一项、第二项、第三项" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_580, path := "2", idx := some 1 }, words := "民法典第五百八十条第二款" },
]

def resolvedRefs_chunk_7 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "1", idx := some 0 }, words := "民法典第一千一百二十五条第一款第四项和第五项" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "2", idx := some 1 }, words := "民法典第一千一百二十五条第一款和第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_13, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "1", idx := some 0 }, words := "民法典第一千一百二十五条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_13, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1125, path := "3", idx := some 2 }, words := "民法典第一千一百二十五条第一款和第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1128, path := "2", idx := some 1 }, words := "民法典第一千一百二十八条第二款和第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1128, path := "3", idx := some 2 }, words := "民法典第一千一百二十八条第二款和第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1136, path := "", idx := none }, words := "民法典第一千一百三十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1176, path := "", idx := none }, words := "民法典第一千一百七十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1177, path := "", idx := none }, words := "民法典第一千一百七十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1217, path := "", idx := none }, words := "民法典第一千二百一十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1254, path := "", idx := none }, words := "民法典第一千二百五十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_734, path := "2", idx := some 1 }, words := "民法典第七百三十四条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1079, path := "5", idx := some 4 }, words := "民法典第一千零七十九条第五款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1142, path := "3", idx := some 2 }, words := "民法典第一千一百四十二条第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_564, path := "2", idx := some 1 }, words := "民法典第五百六十四条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTimeEffect.sec_26, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1052, path := "2", idx := some 1 }, words := "民法典第一千零五十二条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_10, path := "", idx := none }, words := "民法典第十条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_132, path := "", idx := none }, words := "民法典第一百三十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_27, path := "", idx := none }, words := "民法典第二十七条、第二十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_28, path := "", idx := none }, words := "民法典第二十七条、第二十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_27, path := "1", idx := some 0 }, words := "民法典第二十七条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_30, path := "", idx := none }, words := "民法典第三十条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_27, path := "2", idx := some 1 }, words := "民法典第二十七条第二款、第二十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_28, path := "", idx := none }, words := "民法典第二十七条第二款、第二十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_31, path := "2", idx := some 1 }, words := "民法典第三十一条第二款、第三十六条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_36, path := "1", idx := some 0 }, words := "民法典第三十一条第二款、第三十六条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_33, path := "", idx := none }, words := "民法典第三十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_36, path := "1", idx := some 0 }, words := "民法典第三十六条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_39, path := "1", idx := some 0 }, words := "民法典第三十九条第一款第二项、第四项" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_40, path := "", idx := none }, words := "民法典第四十条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1128, path := "", idx := none }, words := "民法典第一千一百二十八条、第一千一百二十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1129, path := "", idx := none }, words := "民法典第一千一百二十八条、第一千一百二十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1129, path := "", idx := none }, words := "民法典第一千一百二十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_46, path := "", idx := none }, words := "民法典第四十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_16, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSuccession.sec_1128, path := "", idx := none }, words := "民法典第一千一百二十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_16, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_46, path := "", idx := none }, words := "民法典第四十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_16, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_46, path := "", idx := none }, words := "民法典第四十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_46, path := "1", idx := some 0 }, words := "民法典第四十六条第一款第一项" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_135, path := "", idx := none }, words := "民法典第一百三十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_147, path := "", idx := none }, words := "民法典第一百四十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_19, path := "", idx := none }, words := "本解释第十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_148, path := "", idx := none }, words := "民法典第一百四十八条、第一百四十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_149, path := "", idx := none }, words := "民法典第一百四十八条、第一百四十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_150, path := "", idx := none }, words := "民法典第一百五十条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_157, path := "", idx := none }, words := "民法典第一百五十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_171, path := "", idx := none }, words := "民法典第一百七十一条、第一百七十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_172, path := "", idx := none }, words := "民法典第一百七十一条、第一百七十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_26, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_169, path := "", idx := none }, words := "民法典第一百六十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_28, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_172, path := "", idx := none }, words := "民法典第一百七十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_28, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_28, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_145, path := "", idx := none }, words := "民法典第一百四十五条、第一百七十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_171, path := "", idx := none }, words := "民法典第一百四十五条、第一百七十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_137, path := "", idx := none }, words := "民法典第一百三十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_30, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_181, path := "", idx := none }, words := "民法典第一百八十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_182, path := "", idx := none }, words := "民法典第一百八十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_183, path := "", idx := none }, words := "民法典第一百八十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_188, path := "1", idx := some 0 }, words := "民法典第一百八十八条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_37, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_188, path := "2", idx := some 1 }, words := "民法典第一百八十八条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_37, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_36, path := "", idx := none }, words := "本解释第三十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_195, path := "", idx := none }, words := "民法典第一百九十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneralInterp.sec_38, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_195, path := "", idx := none }, words := "民法典第一百九十五条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_220, path := "2", idx := some 1 }, words := "民法典第二百二十条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_221, path := "1", idx := some 0 }, words := "民法典第二百二十一条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_221, path := "2", idx := some 1 }, words := "民法典第二百二十一条第二款" },
]

def resolvedRefs_chunk_8 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_225, path := "", idx := none }, words := "民法典第二百二十五条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_229, path := "", idx := none }, words := "民法典第二百二十九条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_229, path := "", idx := none }, words := "民法典第二百二十九条至第二百三十一条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_230, path := "", idx := none }, words := "民法典第二百二十九条至第二百三十一条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_231, path := "", idx := none }, words := "民法典第二百二十九条至第二百三十一条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_235, path := "", idx := none }, words := "民法典第二百三十五条至第二百三十八条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_236, path := "", idx := none }, words := "民法典第二百三十五条至第二百三十八条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_237, path := "", idx := none }, words := "民法典第二百三十五条至第二百三十八条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_238, path := "", idx := none }, words := "民法典第二百三十五条至第二百三十八条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_305, path := "", idx := none }, words := "民法典第三百零五条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_11, path := "", idx := none }, words := "本解释第十一条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_305, path := "", idx := none }, words := "民法典第三百零五条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "1", idx := some 0 }, words := "民法典第三百一十一条第一款第一项" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_17, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_226, path := "", idx := none }, words := "民法典第二百二十六条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_17, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_227, path := "", idx := none }, words := "民法典第二百二十七条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "1", idx := some 0 }, words := "民法典第三百一十一条第一款第二项" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_225, path := "", idx := none }, words := "民法典第二百二十五条" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "1", idx := some 0 }, words := "民法典第三百一十一条第一款第三项" },
  { site := { sec := CnLaw.Generated.CivilCodePropertyInterp1.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "", idx := none }, words := "民法典第三百一十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_61, path := "", idx := none }, words := "民法典第六十一条和第五百零四条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_504, path := "", idx := none }, words := "民法典第六十一条和第五百零四条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_17, path := "", idx := none }, words := "本解释第十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_8, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_9, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_9, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_9, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_9, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_11, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_17, path := "", idx := none }, words := "本解释第十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_552, path := "", idx := none }, words := "民法典第五百五十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_13, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_13, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_13, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_13, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_13, path := "", idx := none }, words := "本解释第十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_17, path := "", idx := none }, words := "本解释第十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_695, path := "1", idx := some 0 }, words := "民法典第六百九十五条第一款、第六百九十六条第一款、第六百九十七条第二款、第六百九十九条、第七百条、第七百零一条、第七百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_696, path := "1", idx := some 0 }, words := "民法典第六百九十五条第一款、第六百九十六条第一款、第六百九十七条第二款、第六百九十九条、第七百条、第七百零一条、第七百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_697, path := "2", idx := some 1 }, words := "民法典第六百九十五条第一款、第六百九十六条第一款、第六百九十七条第二款、第六百九十九条、第七百条、第七百零一条、第七百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_699, path := "", idx := none }, words := "民法典第六百九十五条第一款、第六百九十六条第一款、第六百九十七条第二款、第六百九十九条、第七百条、第七百零一条、第七百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_700, path := "", idx := none }, words := "民法典第六百九十五条第一款、第六百九十六条第一款、第六百九十七条第二款、第六百九十九条、第七百条、第七百零一条、第七百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_701, path := "", idx := none }, words := "民法典第六百九十五条第一款、第六百九十六条第一款、第六百九十七条第二款、第六百九十九条、第七百条、第七百零一条、第七百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_702, path := "", idx := none }, words := "民法典第六百九十五条第一款、第六百九十六条第一款、第六百九十七条第二款、第六百九十九条、第七百条、第七百零一条、第七百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_26, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_687, path := "2", idx := some 1 }, words := "民法典第六百八十七条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_28, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_687, path := "2", idx := some 1 }, words := "民法典第六百八十七条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_30, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_423, path := "", idx := none }, words := "民法典第四百二十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_30, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_30, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_552, path := "", idx := none }, words := "民法典第五百五十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "1", idx := some 0 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "2", idx := some 1 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_36, path := "3", idx := some 2 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_37, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "", idx := none }, words := "民法典第三百一十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_37, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_37, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_450, path := "", idx := none }, words := "民法典第四百五十条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_49, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_17, path := "", idx := none }, words := "本解释第十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_50, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_50, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_55, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_55, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_56, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_56, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_57, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_57, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_60, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_60, path := "1", idx := some 0 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_60, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_60, path := "2", idx := some 1 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_60, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_60, path := "3", idx := some 2 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_64, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_642, path := "", idx := none }, words := "民法典第六百四十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_66, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_768, path := "", idx := none }, words := "民法典第七百六十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_67, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_54, path := "", idx := none }, words := "本解释第五十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_68, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_146, path := "2", idx := some 1 }, words := "民法典第一百四十六条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_70, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_70, path := "1", idx := some 0 }, words := "前款" },
]

def resolvedRefs_chunk_9 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_70, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_70, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_70, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_70, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_142, path := "1", idx := some 0 }, words := "民法典第一百四十二条第一款、第四百六十六条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_466, path := "1", idx := some 0 }, words := "民法典第一百四十二条第一款、第四百六十六条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "民法典第五百一十条、第五百一十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_511, path := "", idx := none }, words := "民法典第五百一十条、第五百一十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_3, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_6, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_3, path := "1", idx := some 0 }, words := "本解释第三条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_8, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_496, path := "1", idx := some 0 }, words := "民法典第四百九十六条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_496, path := "2", idx := some 1 }, words := "民法典第四百九十六条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_10, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_496, path := "2", idx := some 1 }, words := "民法典第四百九十六条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_10, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_10, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_10, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_10, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_151, path := "", idx := none }, words := "民法典第一百五十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_12, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_157, path := "", idx := none }, words := "民法典第一百五十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "1", idx := some 0 }, words := "民法典第一百五十三条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_502, path := "2", idx := some 1 }, words := "民法典第五百零二条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_157, path := "", idx := none }, words := "民法典第一百五十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_14, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "1", idx := some 0 }, words := "民法典第一百五十三条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_16, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_16, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_16, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_16, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "2", idx := some 1 }, words := "民法典第一百五十三条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "", idx := none }, words := "民法典第三百一十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_19, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_157, path := "", idx := none }, words := "民法典第一百五十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_504, path := "", idx := none }, words := "民法典第五百零四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_157, path := "", idx := none }, words := "民法典第一百五十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_172, path := "", idx := none }, words := "民法典第一百七十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_21, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_21, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_504, path := "", idx := none }, words := "民法典第五百零四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_172, path := "", idx := none }, words := "民法典第一百七十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "1", idx := some 0 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "2", idx := some 1 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_22, path := "3", idx := some 2 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_24, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_24, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_27, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_27, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_27, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_19, path := "", idx := none }, words := "本解释第十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_28, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_68, path := "", idx := none }, words := "《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》第六十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_28, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_28, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_522, path := "2", idx := some 1 }, words := "民法典第五百二十二条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_30, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_524, path := "1", idx := some 0 }, words := "民法典第五百二十四条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_30, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_13, path := "", idx := none }, words := "《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》第十三条、第十四条、第十八条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_30, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_14, path := "", idx := none }, words := "《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》第十三条、第十四条、第十八条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_30, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeSecurityInterp.sec_18, path := "2", idx := some 1 }, words := "《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》第十三条、第十四条、第十八条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_31, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_525, path := "", idx := none }, words := "民法典第五百二十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_31, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_526, path := "", idx := none }, words := "民法典第五百二十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_533, path := "1", idx := some 0 }, words := "民法典第五百三十三条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_32, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_533, path := "1", idx := some 0 }, words := "民法典第五百三十三条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_32, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_533, path := "", idx := none }, words := "民法典第五百三十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_32, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_533, path := "", idx := none }, words := "民法典第五百三十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_33, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_535, path := "", idx := none }, words := "民法典第五百三十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_535, path := "1", idx := some 0 }, words := "民法典第五百三十五条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_535, path := "", idx := none }, words := "民法典第五百三十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_42, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_539, path := "", idx := none }, words := "民法典第五百三十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_42, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_42, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_43, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_539, path := "", idx := none }, words := "民法典第五百三十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_44, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_538, path := "", idx := none }, words := "民法典第五百三十八条、第五百三十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_44, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_539, path := "", idx := none }, words := "民法典第五百三十八条、第五百三十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_45, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_540, path := "", idx := none }, words := "民法典第五百四十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_50, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_50, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_52, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_566, path := "", idx := none }, words := "民法典第五百六十六条、第五百六十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_52, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_567, path := "", idx := none }, words := "民法典第五百六十六条、第五百六十七条" },
]

def resolvedRefs_chunk_10 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_52, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_52, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_52, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_52, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_568, path := "", idx := none }, words := "民法典第五百六十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_560, path := "", idx := none }, words := "民法典第五百六十条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_56, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_561, path := "", idx := none }, words := "民法典第五百六十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_59, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_580, path := "2", idx := some 1 }, words := "民法典第五百八十条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_60, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_584, path := "", idx := none }, words := "民法典第五百八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_62, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_60, path := "", idx := none }, words := "本解释第六十条、第六十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_62, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_61, path := "", idx := none }, words := "本解释第六十条、第六十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_63, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_584, path := "", idx := none }, words := "民法典第五百八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_65, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_584, path := "", idx := none }, words := "民法典第五百八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_67, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_587, path := "", idx := none }, words := "民法典第五百八十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeContractGeneralInterp.sec_67, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_587, path := "", idx := none }, words := "民法典第五百八十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1051, path := "", idx := none }, words := "民法典第一千零五十一条第一项" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_538, path := "", idx := none }, words := "民法典第五百三十八条或者第五百三十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_539, path := "", idx := none }, words := "民法典第五百三十八条或者第五百三十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_5, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_5, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_5, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_5, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1066, path := "", idx := none }, words := "民法典第一千零六十六条和第一千零九十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1092, path := "", idx := none }, words := "民法典第一千零六十六条和第一千零九十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_157, path := "", idx := none }, words := "民法典第一百五十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1066, path := "", idx := none }, words := "民法典第一千零六十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1092, path := "", idx := none }, words := "民法典第一千零九十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_7, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1087, path := "", idx := none }, words := "民法典第一千零八十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_997, path := "", idx := none }, words := "民法典第九百九十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_12, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1084, path := "", idx := none }, words := "民法典第一千零八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_35, path := "", idx := none }, words := "民法典第三十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_16, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1084, path := "", idx := none }, words := "民法典第一千零八十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_16, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_16, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_17, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_17, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1072, path := "", idx := none }, words := "民法典第一千零七十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_20, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_20, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_20, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_522, path := "2", idx := some 1 }, words := "民法典第五百二十二条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_20, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_20, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_20, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1087, path := "", idx := none }, words := "民法典第一千零八十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1088, path := "", idx := none }, words := "民法典第一千零八十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp2.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1090, path := "", idx := none }, words := "民法典第一千零九十条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1042, path := "", idx := none }, words := "民法典第一千零四十二条、第一千零七十九条、第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1079, path := "", idx := none }, words := "民法典第一千零四十二条、第一千零七十九条、第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零四十二条、第一千零七十九条、第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1042, path := "", idx := none }, words := "民法典第一千零四十二条、第一千零七十九条、第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1079, path := "", idx := none }, words := "民法典第一千零四十二条、第一千零七十九条、第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零四十二条、第一千零七十九条、第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1043, path := "", idx := none }, words := "民法典第一千零四十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_5, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_5, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1049, path := "", idx := none }, words := "民法典第一千零四十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1049, path := "", idx := none }, words := "民法典第一千零四十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_3, path := "", idx := none }, words := "本解释第三条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1049, path := "", idx := none }, words := "民法典第一千零四十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_7, path := "", idx := none }, words := "本解释第七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1051, path := "", idx := none }, words := "民法典第一千零五十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1051, path := "", idx := none }, words := "民法典第一千零五十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1051, path := "", idx := none }, words := "民法典第一千零五十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1051, path := "", idx := none }, words := "民法典第一千零五十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1051, path := "", idx := none }, words := "民法典第一千零五十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1052, path := "", idx := none }, words := "民法典第一千零五十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1052, path := "", idx := none }, words := "民法典第一千零五十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_152, path := "2", idx := some 1 }, words := "民法典第一百五十二条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1054, path := "", idx := none }, words := "民法典第一千零五十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1079, path := "3", idx := some 2 }, words := "民法典第一千零七十九条第三款第五项" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_24, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1062, path := "1", idx := some 0 }, words := "民法典第一千零六十二条第一款第三项" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1062, path := "", idx := none }, words := "民法典第一千零六十二条" },
]

def resolvedRefs_chunk_11 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_29, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1062, path := "1", idx := some 0 }, words := "民法典第一千零六十二条第一款第四项" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_31, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1063, path := "", idx := none }, words := "民法典第一千零六十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_658, path := "", idx := none }, words := "民法典第六百五十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_37, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1065, path := "3", idx := some 2 }, words := "民法典第一千零六十五条第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1066, path := "", idx := none }, words := "民法典第一千零六十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1067, path := "", idx := none }, words := "民法典第一千零六十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_42, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1067, path := "", idx := none }, words := "民法典第一千零六十七条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_44, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1084, path := "3", idx := some 2 }, words := "民法典第一千零八十四条第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_62, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_36, path := "1", idx := some 0 }, words := "民法典第三十六条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_63, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1079, path := "3", idx := some 2 }, words := "民法典第一千零七十九条第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_64, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1081, path := "", idx := none }, words := "民法典第一千零八十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_64, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1079, path := "3", idx := some 2 }, words := "民法典第一千零七十九条第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_69, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1087, path := "", idx := none }, words := "民法典第一千零八十七条和第一千零八十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_69, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1089, path := "", idx := none }, words := "民法典第一千零八十七条和第一千零八十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_69, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1076, path := "", idx := none }, words := "民法典第一千零七十六条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_71, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_71, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_73, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_73, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_77, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_77, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_78, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1087, path := "1", idx := some 0 }, words := "民法典第一千零八十七条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_78, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_78, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_84, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1092, path := "", idx := none }, words := "民法典第一千零九十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_86, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_87, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_87, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_87, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_88, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_89, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamilyInterp1.sec_90, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1091, path := "", idx := none }, words := "民法典第一千零九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1183, path := "1", idx := some 0 }, words := "民法典第一千一百八十三条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_6, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_6, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_27, path := "1", idx := some 0 }, words := "民法典第二十七条第一款、第一千零六十八条以及第一千一百八十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1068, path := "", idx := none }, words := "民法典第二十七条第一款、第一千零六十八条以及第一千一百八十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1188, path := "", idx := none }, words := "民法典第二十七条第一款、第一千零六十八条以及第一千一百八十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1068, path := "", idx := none }, words := "民法典第一千零六十八条、第一千零八十四条以及第一千一百八十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1084, path := "", idx := none }, words := "民法典第一千零六十八条、第一千零八十四条以及第一千一百八十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1188, path := "", idx := none }, words := "民法典第一千零六十八条、第一千零八十四条以及第一千一百八十八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1072, path := "2", idx := some 1 }, words := "民法典第一千零七十二条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_8, path := "", idx := none }, words := "本解释第八条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1189, path := "", idx := none }, words := "民法典第一千一百八十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_10, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_929, path := "", idx := none }, words := "民法典第九百二十九条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1169, path := "2", idx := some 1 }, words := "民法典第一千一百六十九条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_10, path := "", idx := none }, words := "本解释第十条、第十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_12, path := "", idx := none }, words := "本解释第十条、第十二条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_14, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1201, path := "", idx := none }, words := "民法典第一千二百零一条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1191, path := "1", idx := some 0 }, words := "民法典第一千一百九十一条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_15, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1191, path := "1", idx := some 0 }, words := "民法典第一千一百九十一条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1191, path := "2", idx := some 1 }, words := "民法典第一千一百九十一条第二款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1191, path := "", idx := none }, words := "民法典第一千一百九十一条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1165, path := "", idx := none }, words := "民法典第一千一百六十五条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_18, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1165, path := "", idx := none }, words := "民法典第一千一百六十五条、第一千一百九十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_18, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1193, path := "", idx := none }, words := "民法典第一千一百六十五条、第一千一百九十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1202, path := "", idx := none }, words := "民法典第一千二百零二条、第一千二百零三条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1203, path := "", idx := none }, words := "民法典第一千二百零二条、第一千二百零三条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_24, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1198, path := "2", idx := some 1 }, words := "民法典第一千一百九十八条第二款、第一千二百五十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_24, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1254, path := "", idx := none }, words := "民法典第一千一百九十八条第二款、第一千二百五十四条" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_25, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1198, path := "2", idx := some 1 }, words := "民法典第一千一百九十八条第二款、第一千二百五十四条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeTortInterp1.sec_25, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1254, path := "1", idx := some 0 }, words := "民法典第一千一百九十八条第二款、第一千二百五十四条第一款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_3, path := "", idx := none }, words := "本规定第三条" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_5, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_4, path := "1", idx := some 0 }, words := "本规定第四条第一款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_6, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_6, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_3, path := "", idx := none }, words := "本规定第三条" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_11, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_11, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_11, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_11, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_15, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_15, path := "1", idx := some 0 }, words := "前款" },
]

def resolvedRefs_chunk_12 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_15, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_15, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_15, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_15, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_154, path := "", idx := none }, words := "民法典第一百五十四条" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_18, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_18, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_157, path := "", idx := none }, words := "民法典第一百五十七条" },
  { site := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCriminalOverlap.sec_19, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_2, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EcologicalTortInterp.sec_2, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1171, path := "", idx := none }, words := "民法典第一千一百七十一条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1172, path := "", idx := none }, words := "民法典第一千一百七十二条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EcologicalTortInterp.sec_7, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1169, path := "", idx := none }, words := "民法典第一千一百六十九条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EcologicalTortInterp.sec_10, path := "", idx := none }, words := "本解释第十条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EcologicalTortInterp.sec_11, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EcologicalTortInterp.sec_12, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1168, path := "", idx := none }, words := "民法典第一千一百六十八条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CompanyLaw.sec_21, path := "", idx := none }, words := "公司法第二十一条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_21, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1235, path := "", idx := none }, words := "民法典第一千二百三十五条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_178, path := "", idx := none }, words := "民法典第一百七十八条" },
  { site := { sec := CnLaw.Generated.EcologicalTortInterp.sec_24, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EcologicalTortInterp.sec_24, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.EcologicalPunitiveInterp.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1232, path := "", idx := none }, words := "民法典第一千二百三十二条" },
  { site := { sec := CnLaw.Generated.EcologicalPunitiveInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1179, path := "", idx := none }, words := "民法典第一千一百七十九条、第一千一百八十四条" },
  { site := { sec := CnLaw.Generated.EcologicalPunitiveInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1184, path := "", idx := none }, words := "民法典第一千一百七十九条、第一千一百八十四条" },
  { site := { sec := CnLaw.Generated.EcologicalPunitiveInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EcologicalPunitiveInterp.sec_8, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_172, path := "", idx := none }, words := "民法典第一百七十二条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_791, path := "", idx := none }, words := "民法典第七百九十一条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_535, path := "", idx := none }, words := "民法典第五百三十五条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_29, path := "", idx := none }, words := "《保障农民工工资支付条例》第二十九条、第三十条、第三十六条、第三十七条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_30, path := "", idx := none }, words := "《保障农民工工资支付条例》第二十九条、第三十条、第三十六条、第三十七条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_36, path := "", idx := none }, words := "《保障农民工工资支付条例》第二十九条、第三十条、第三十六条、第三十七条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_37, path := "", idx := none }, words := "《保障农民工工资支付条例》第二十九条、第三十条、第三十六条、第三十七条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_533, path := "", idx := none }, words := "民法典第五百三十三条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_793, path := "1", idx := some 0 }, words := "民法典第七百九十三条第一款" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_12, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_13, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_13, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp2.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_807, path := "", idx := none }, words := "民法典第八百零七条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp2.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1213, path := "", idx := none }, words := "民法典第一千二百一十三条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp2.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TrafficAccidentInterp2.sec_3, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp2.sec_5, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TrafficAccidentInterp2.sec_5, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp2.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PersonalInjuryInterp.sec_12, path := "", idx := none }, words := "《最高人民法院关于审理人身损害赔偿案件适用法律若干问题的解释》第十二条" },
  { site := { sec := CnLaw.Generated.MineralResourcesInterp.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.MineralResourcesInterp.sec_14, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PersonalInjuryInterp.sec_18, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PersonalInjuryInterp.sec_18, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.OnlineConsumerInterp1.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_25, path := "1", idx := some 0 }, words := "消费者权益保护法第二十五条第一款" },
  { site := { sec := CnLaw.Generated.OnlineConsumerInterp1.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_25, path := "", idx := none }, words := "消费者权益保护法第二十五条" },
  { site := { sec := CnLaw.Generated.OnlineConsumerInterp1.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.OnlineConsumerInterp1.sec_12, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.OnlineConsumerInterp1.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_44, path := "", idx := none }, words := "消费者权益保护法第四十四条" },
  { site := { sec := CnLaw.Generated.OnlineConsumerInterp1.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1168, path := "", idx := none }, words := "民法典第一千一百六十八条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_1, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_1034, path := "", idx := none }, words := "民法典第一千零三十四条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_998, path := "", idx := none }, words := "民法典第九百九十八条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_6, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_1035, path := "1", idx := some 0 }, words := "民法典第一千零三十五条第一款" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_6, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.FacialRecognitionRules.sec_5, path := "", idx := none }, words := "本规定第五条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1168, path := "", idx := none }, words := "民法典第一千一百六十八条、第一千一百六十九条第一款、第一千一百七十条、第一千一百七十一条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1169, path := "1", idx := some 0 }, words := "民法典第一千一百六十八条、第一千一百六十九条第一款、第一千一百七十条、第一千一百七十一条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1170, path := "", idx := none }, words := "民法典第一千一百六十八条、第一千一百六十九条第一款、第一千一百七十条、第一千一百七十一条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1171, path := "", idx := none }, words := "民法典第一千一百六十八条、第一千一百六十九条第一款、第一千一百七十条、第一千一百七十一条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1195, path := "", idx := none }, words := "民法典第一千一百九十五条、第一千一百九十六条、第一千一百九十七条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1196, path := "", idx := none }, words := "民法典第一千一百九十五条、第一千一百九十六条、第一千一百九十七条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1197, path := "", idx := none }, words := "民法典第一千一百九十五条、第一千一百九十六条、第一千一百九十七条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1182, path := "", idx := none }, words := "民法典第一千一百八十二条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1182, path := "", idx := none }, words := "民法典第一千一百八十二条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_10, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.FacialRecognitionRules.sec_2, path := "", idx := none }, words := "本规定第二条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_497, path := "", idx := none }, words := "民法典第四百九十七条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_47, path := "", idx := none }, words := "消费者权益保护法第四十七条" },
  { site := { sec := CnLaw.Generated.FacialRecognitionRules.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_994, path := "", idx := none }, words := "民法典第九百九十四条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "1", idx := some 0 }, words := "民法典第一百五十三条第一款" },
]

def resolvedRefs_chunk_13 : List Ref := [
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_1, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "1", idx := some 0 }, words := "民法典第一百五十三条第一款及第七百九十一条第二款、第三款" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_1, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_791, path := "2", idx := some 1 }, words := "民法典第一百五十三条第一款及第七百九十一条第二款、第三款" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_1, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_791, path := "3", idx := some 2 }, words := "民法典第一百五十三条第一款及第七百九十一条第二款、第三款" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_19, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_577, path := "", idx := none }, words := "民法典第五百七十七条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_807, path := "", idx := none }, words := "民法典第八百零七条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_807, path := "", idx := none }, words := "民法典第八百零七条" },
  { site := { sec := CnLaw.Generated.ConstructionContractInterp1.sec_44, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_535, path := "", idx := none }, words := "民法典第五百三十五条" },
  { site := { sec := CnLaw.Generated.CivilLimitationInterp.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilLimitationInterp.sec_3, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilLimitationInterp.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "民法典第五百一十条、第五百一十一条" },
  { site := { sec := CnLaw.Generated.CivilLimitationInterp.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_511, path := "", idx := none }, words := "民法典第五百一十条、第五百一十一条" },
  { site := { sec := CnLaw.Generated.CivilLimitationInterp.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_195, path := "", idx := none }, words := "民法典第一百九十五条" },
  { site := { sec := CnLaw.Generated.CivilLimitationInterp.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilLimitationInterp.sec_8, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilLimitationInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_195, path := "", idx := none }, words := "民法典第一百九十五条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_2, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_510, path := "", idx := none }, words := "民法典第五百一十条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_629, path := "", idx := none }, words := "民法典第六百二十九条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_599, path := "", idx := none }, words := "民法典第五百九十九条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_603, path := "2", idx := some 1 }, words := "民法典第六百零三条第二款第一项" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_607, path := "2", idx := some 1 }, words := "民法典第六百零七条第二款" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_621, path := "2", idx := some 1 }, words := "民法典第六百二十一条第二款" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_621, path := "2", idx := some 1 }, words := "民法典第六百二十一条第二款" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_621, path := "", idx := none }, words := "民法典第六百二十一条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_582, path := "", idx := none }, words := "民法典第五百八十二条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_563, path := "1", idx := some 0 }, words := "民法典第五百六十三条第一款第四项" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_585, path := "2", idx := some 1 }, words := "民法典第五百八十五条第二款" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_584, path := "", idx := none }, words := "民法典第五百八十四条、第五百九十一条、第五百九十二条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_591, path := "", idx := none }, words := "民法典第五百八十四条、第五百九十一条、第五百九十二条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_592, path := "", idx := none }, words := "民法典第五百八十四条、第五百九十一条、第五百九十二条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SaleContractInterp.sec_23, path := "", idx := none }, words := "本解释第二十三条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_641, path := "", idx := none }, words := "民法典第六百四十一条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_26, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_642, path := "1", idx := some 0 }, words := "民法典第六百四十二条第一款第三项" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_26, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "", idx := none }, words := "民法典第三百一十一条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_27, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_634, path := "1", idx := some 0 }, words := "民法典第六百三十四条第一款" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_27, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_634, path := "1", idx := some 0 }, words := "民法典第六百三十四条第一款" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_467, path := "", idx := none }, words := "民法典第四百六十七条和第六百四十六条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_646, path := "", idx := none }, words := "民法典第四百六十七条和第六百四十六条" },
  { site := { sec := CnLaw.Generated.SaleContractInterp.sec_32, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_646, path := "", idx := none }, words := "民法典第六百四十六条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_146, path := "", idx := none }, words := "民法典第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "", idx := none }, words := "民法典第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_154, path := "", idx := none }, words := "民法典第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateLendingInterp.sec_13, path := "", idx := none }, words := "本规定第十三条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_144, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_146, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_154, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateLendingInterp.sec_13, path := "", idx := none }, words := "本规定第十三条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_144, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_146, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_153, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_154, path := "", idx := none }, words := "民法典第一百四十四条、第一百四十六条、第一百五十三条、第一百五十四条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateLendingInterp.sec_13, path := "", idx := none }, words := "本规定第十三条" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateLendingInterp.sec_14, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_25, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateLendingInterp.sec_25, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateLendingInterp.sec_27, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateLendingInterp.sec_27, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_229, path := "", idx := none }, words := "民法典第二百二十九条至第二百三十一条" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_230, path := "", idx := none }, words := "民法典第二百二十九条至第二百三十一条" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_231, path := "", idx := none }, words := "民法典第二百二十九条至第二百三十一条" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_2, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_2, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_2, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_2, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_276, path := "", idx := none }, words := "民法典第二百七十六条" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_5, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_5, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_275, path := "2", idx := some 1 }, words := "民法典第二百七十五条第二款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_278, path := "1", idx := some 0 }, words := "民法典第二百七十八条第一款第（九）项" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_278, path := "2", idx := some 1 }, words := "民法典第二百七十八条第二款和第二百八十三条" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_283, path := "", idx := none }, words := "民法典第二百七十八条第二款和第二百八十三条" },
]

def resolvedRefs_chunk_14 : List Ref := [
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_278, path := "2", idx := some 1 }, words := "民法典第二百七十八条第二款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_279, path := "", idx := none }, words := "民法典第二百七十九条" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_279, path := "", idx := none }, words := "民法典第二百七十九条" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_280, path := "2", idx := some 1 }, words := "民法典第二百八十条第二款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_14, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CondominiumOwnershipInterp.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_286, path := "2", idx := some 1 }, words := "民法典第二百八十六条第二款" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1209, path := "", idx := none }, words := "民法典第一千二百零九条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1243, path := "", idx := none }, words := "民法典第一千二百四十三条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1170, path := "", idx := none }, words := "民法典第一千一百七十条、第一千一百七十一条、第一千一百七十二条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1171, path := "", idx := none }, words := "民法典第一千一百七十条、第一千一百七十一条、第一千一百七十二条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1172, path := "", idx := none }, words := "民法典第一千一百七十条、第一千一百七十一条、第一千一百七十二条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_76, path := "", idx := none }, words := "道路交通安全法第七十六条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1179, path := "", idx := none }, words := "民法典第一千一百七十九条和第一千一百八十三条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1183, path := "", idx := none }, words := "民法典第一千一百七十九条和第一千一百八十三条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_76, path := "", idx := none }, words := "道路交通安全法第七十六条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1213, path := "", idx := none }, words := "民法典第一千二百一十三条" },
  { site := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_20, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.TrafficAccidentInterp1.sec_20, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_17, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_17, path := "1", idx := some 0 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_17, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_17, path := "2", idx := some 1 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_17, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_17, path := "3", idx := some 2 }, words := "前三款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_37_1, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_37_1, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_45, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_50, path := "", idx := none }, words := "本法第五十条、第六十九条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_45, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_69, path := "", idx := none }, words := "本法第五十条、第六十九条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_57, path := "", idx := none }, words := "本法第五十七条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_58, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_54, path := "", idx := none }, words := "本法第五十四条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_65, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_65, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_67, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_67, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_67, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_67, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_70, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_69, path := "", idx := none }, words := "本法第六十九条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_71, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_69, path := "", idx := none }, words := "本法第六十九条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_76, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_77, path := "", idx := none }, words := "本法第七十七条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_77, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_69, path := "", idx := none }, words := "本法第六十九条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_78, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_50, path := "2", idx := some 1 }, words := "本法第五十条第二款" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_82, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_79, path := "", idx := none }, words := "本法第七十九条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_85, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_86, path := "", idx := none }, words := "本法第八十六条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_86, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_71, path := "", idx := none }, words := "本法第七十一条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_86, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_70, path := "", idx := none }, words := "本法第七十条" },
  { site := { sec := CnLaw.Generated.CriminalLawGeneral.sec_100, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CriminalLawGeneral.sec_100, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_6, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_6, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_6, path := "", idx := none }, words := "本办法第六条" },
  { site := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_3, path := "", idx := none }, words := "本办法第三条" },
  { site := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.BeneficialOwnershipMeasures.sec_6, path := "1", idx := some 0 }, words := "本办法第六条第一款第一项" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_4, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_303, path := "", idx := none }, words := "民法典第三百零三条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_19, path := "", idx := none }, words := "企业破产法第十九条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_19, path := "", idx := none }, words := "企业破产法第十九条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_108, path := "", idx := none }, words := "企业破产法第一百零八条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_31, path := "", idx := none }, words := "企业破产法第三十一条和第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "企业破产法第三十一条和第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_31, path := "", idx := none }, words := "企业破产法第三十一条和第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "企业破产法第三十一条和第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_10, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_31, path := "", idx := none }, words := "企业破产法第三十一条和第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_10, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "企业破产法第三十一条和第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "1", idx := some 0 }, words := "企业破产法第二条第一款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_31, path := "", idx := none }, words := "企业破产法第三十一条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_538, path := "", idx := none }, words := "民法典第五百三十八条、第五百三十九条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_539, path := "", idx := none }, words := "民法典第五百三十八条、第五百三十九条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "企业破产法第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "企业破产法第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_16, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_32, path := "", idx := none }, words := "企业破产法第三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_33, path := "", idx := none }, words := "企业破产法第三十三条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_18, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_128, path := "", idx := none }, words := "企业破产法第一百二十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_21, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_44, path := "", idx := none }, words := "企业破产法第四十四条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_21, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_12, path := "", idx := none }, words := "企业破产法第十二条或者第一百零八条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_21, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_108, path := "", idx := none }, words := "企业破产法第十二条或者第一百零八条" },
]

def resolvedRefs_chunk_15 : List Ref := [
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.BankruptcyInterp2.sec_21, path := "1", idx := some 0 }, words := "本规定第二十一条第一款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_22, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_19, path := "", idx := none }, words := "企业破产法第十九条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.BankruptcyInterp2.sec_21, path := "1", idx := some 0 }, words := "本规定第二十一条第一款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_23, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_22, path := "", idx := none }, words := "企业破产法第二十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_24, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "1", idx := some 0 }, words := "企业破产法第二条第一款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_24, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_36, path := "", idx := none }, words := "企业破产法第三十六条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_24, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_113, path := "3", idx := some 2 }, words := "企业破产法第一百一十三条第三款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_26, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_38, path := "", idx := none }, words := "企业破产法第三十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_27, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_38, path := "", idx := none }, words := "企业破产法第三十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_30, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "", idx := none }, words := "民法典第三百一十一条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_31, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeProperty.sec_311, path := "", idx := none }, words := "民法典第三百一十一条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_32, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.BankruptcyInterp2.sec_32, path := "2", idx := some 1 }, words := "本条第二款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_18, path := "", idx := none }, words := "企业破产法第十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_35, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.BankruptcyInterp2.sec_35, path := "2", idx := some 1 }, words := "本条第二款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_17, path := "", idx := none }, words := "企业破产法第十七条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_36, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.BankruptcyInterp2.sec_36, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_37, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeContracts.sec_641, path := "", idx := none }, words := "民法典第六百四十一条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_37, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.BankruptcyInterp2.sec_37, path := "2", idx := some 1 }, words := "本条第二款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_38, path := "", idx := none }, words := "企业破产法第三十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_39, path := "", idx := none }, words := "企业破产法第三十九条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_40, path := "", idx := none }, words := "企业破产法第四十条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_44, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_2, path := "1", idx := some 0 }, words := "企业破产法第二条第一款" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_44, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_40, path := "", idx := none }, words := "企业破产法第四十条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_45, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_40, path := "", idx := none }, words := "企业破产法第四十条" },
  { site := { sec := CnLaw.Generated.BankruptcyInterp2.sec_47, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_21, path := "", idx := none }, words := "企业破产法第二十一条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_70, path := "2", idx := some 1 }, words := "企业破产法第七十条第二款" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_1, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_95, path := "", idx := none }, words := "企业破产法第九十五条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_40, path := "", idx := none }, words := "企业破产法第四十条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_41, path := "", idx := none }, words := "企业破产法第四十一条和第四十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_42, path := "", idx := none }, words := "企业破产法第四十一条和第四十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_5, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_43, path := "", idx := none }, words := "企业破产法第四十三条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_6, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_46, path := "", idx := none }, words := "企业破产法第四十六条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_56, path := "", idx := none }, words := "企业破产法第五十六条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_21, path := "", idx := none }, words := "企业破产法第二十一条和第五十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_58, path := "", idx := none }, words := "企业破产法第二十一条和第五十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_21, path := "", idx := none }, words := "企业破产法第二十一条和第四十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_10, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_48, path := "", idx := none }, words := "企业破产法第二十一条和第四十八条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_11, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_61, path := "1", idx := some 0 }, words := "企业破产法第六十一条第一款第七项、第十项" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_64, path := "", idx := none }, words := "企业破产法第六十四条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_66, path := "", idx := none }, words := "企业破产法第六十六条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_13, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_66, path := "", idx := none }, words := "企业破产法第六十六条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_14, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_132, path := "", idx := none }, words := "企业破产法第一百三十二条" },
  { site := { sec := CnLaw.Generated.BankruptcyPendingCases.sec_15, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.EnterpriseBankruptcyLaw.sec_113, path := "3", idx := some 2 }, words := "企业破产法第一百一十三条第三款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneral.sec_21, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_21, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneral.sec_31, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_31, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneral.sec_36, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_36, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneral.sec_42, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_42, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeGeneral.sec_174, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeGeneral.sec_174, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodePersonality.sec_990, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_990, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodePersonality.sec_1000, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_1000, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodePersonality.sec_1006, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_1006, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodePersonality.sec_1007, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_1007, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodePersonality.sec_1026, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodePersonality.sec_1025, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1062, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1063, path := "", idx := none }, words := "本法第一千零六十三条第三项" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1065, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1062, path := "", idx := none }, words := "本法第一千零六十二条、第一千零六十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1065, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1063, path := "", idx := none }, words := "本法第一千零六十二条、第一千零六十三条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1077, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1077, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1085, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1085, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1099, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1093, path := "", idx := none }, words := "本法第一千零九十三条第三项、第一千零九十四条第三项和第一千一百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1099, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1094, path := "", idx := none }, words := "本法第一千零九十三条第三项、第一千零九十四条第三项和第一千一百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1099, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1102, path := "", idx := none }, words := "本法第一千零九十三条第三项、第一千零九十四条第三项和第一千一百零二条" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1099, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1098, path := "", idx := none }, words := "本法第一千零九十八条第一项" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1100, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1098, path := "", idx := none }, words := "本法第一千零九十八条第一项" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1100, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1100, path := "1", idx := some 0 }, words := "前款" },
]

def resolvedRefs_chunk_16 : List Ref := [
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1103, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1093, path := "", idx := none }, words := "本法第一千零九十三条第三项、第一千零九十四条第三项、第一千零九十八条和第一千一百条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1103, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1094, path := "", idx := none }, words := "本法第一千零九十三条第三项、第一千零九十四条第三项、第一千零九十八条和第一千一百条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1103, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1098, path := "", idx := none }, words := "本法第一千零九十三条第三项、第一千零九十四条第三项、第一千零九十八条和第一千一百条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1103, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1100, path := "1", idx := some 0 }, words := "本法第一千零九十三条第三项、第一千零九十四条第三项、第一千零九十八条和第一千一百条第一款" },
  { site := { sec := CnLaw.Generated.CivilCodeFamily.sec_1109, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeFamily.sec_1109, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1176, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1198, path := "", idx := none }, words := "本法第一千一百九十八条至第一千二百零一条" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1176, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1199, path := "", idx := none }, words := "本法第一千一百九十八条至第一千二百零一条" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1176, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1200, path := "", idx := none }, words := "本法第一千一百九十八条至第一千二百零一条" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1176, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1201, path := "", idx := none }, words := "本法第一千一百九十八条至第一千二百零一条" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1206, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1206, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1207, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1206, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1219, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1219, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1224, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1224, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1225, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1225, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1254, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1254, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CivilCodeTort.sec_1254, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.CivilCodeTort.sec_1254, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_24, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_24, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_25, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_25, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_26, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_26, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_55, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_49, path := "", idx := none }, words := "本法第四十九条、第五十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_55, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_51, path := "", idx := none }, words := "本法第四十九条、第五十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_56, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_56, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_19, path := "", idx := none }, words := "消费者权益保护法第十九条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_17, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_26, path := "", idx := none }, words := "消费者权益保护法第二十六条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_25, path := "", idx := none }, words := "消费者权益保护法第二十五条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_22, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_21, path := "", idx := none }, words := "本条例第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_49, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_55, path := "1", idx := some 0 }, words := "消费者权益保护法第五十五条第一款" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_49, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_55, path := "1", idx := some 0 }, words := "消费者权益保护法第五十五条第一款" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_10, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_11, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_12, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_13, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_14, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_16, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_17, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_19, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_20, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_21, path := "", idx := none }, words := "本条例第十条至第十四条、第十六条、第十七条、第十九条至第二十一条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_22, path := "", idx := none }, words := "本条例第二十二条" },
  { site := { sec := CnLaw.Generated.ConsumerProtectionImpl.sec_50, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.ConsumerProtectionLaw.sec_56, path := "", idx := none }, words := "消费者权益保护法第五十六条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_9, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_9, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_30, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_30, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_53, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_53, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_33, path := "", idx := none }, words := "本法第三十三条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_68, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_52, path := "", idx := none }, words := "本法第五十二条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "1", idx := some 0 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "2", idx := some 1 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_95, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_90, path := "", idx := none }, words := "本法第九十条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_95, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_90, path := "", idx := none }, words := "本法第九十条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_98, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_98, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_99, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_99, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_100, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_100, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_100, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_100, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "3", idx := some 2 }, words := "本条第三款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "2", idx := some 1 }, words := "本条第二款、第三款、第四款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "3", idx := some 2 }, words := "本条第二款、第三款、第四款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "5", idx := some 4 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_103, path := "4", idx := some 3 }, words := "本条第二款、第三款、第四款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_104, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_104, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_115, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_115, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_116, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_115, path := "", idx := none }, words := "本法第一百一十五条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_116, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_115, path := "", idx := none }, words := "本法第一百一十五条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_118, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_115, path := "", idx := none }, words := "本法第一百一十五条" },
]

def resolvedRefs_chunk_17 : List Ref := [
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_121, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_8, path := "", idx := none }, words := "本法第八条、第九条、第十三条、第十九条、第二十三条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_121, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_9, path := "", idx := none }, words := "本法第八条、第九条、第十三条、第十九条、第二十三条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_121, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_13, path := "", idx := none }, words := "本法第八条、第九条、第十三条、第十九条、第二十三条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_121, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_19, path := "", idx := none }, words := "本法第八条、第九条、第十三条、第十九条、第二十三条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_121, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_23, path := "", idx := none }, words := "本法第八条、第九条、第十三条、第十九条、第二十三条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_121, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_121, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_6, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_6, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_24, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_23, path := "", idx := none }, words := "按照第二十三条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_52, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_51, path := "", idx := none }, words := "遵守第五十一条第(二)项、第(三)项" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_69, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_68, path := "", idx := none }, words := "遵守第六十八条第(一)项、第(二)项和第(三)项" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_81, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_81, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_89, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_89, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_92, path := "", idx := none }, words := "道路交通安全法第九十二条、第九十五条、第九十六条、第九十八条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_95, path := "", idx := none }, words := "道路交通安全法第九十二条、第九十五条、第九十六条、第九十八条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_96, path := "", idx := none }, words := "道路交通安全法第九十二条、第九十五条、第九十六条、第九十八条" },
  { site := { sec := CnLaw.Generated.RoadTrafficSafetyLawImpl.sec_107, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.RoadTrafficSafetyLaw.sec_98, path := "", idx := none }, words := "道路交通安全法第九十二条、第九十五条、第九十六条、第九十八条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_20, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_21, path := "", idx := none }, words := "本法第二十一条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_36, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_36, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_52, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_52, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_53, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_67, path := "", idx := none }, words := "本法第六十七条至第六十九条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_53, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_68, path := "", idx := none }, words := "本法第六十七条至第六十九条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_53, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_69, path := "", idx := none }, words := "本法第六十七条至第六十九条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_54, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_51, path := "", idx := none }, words := "本法第五十一条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_59, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_57, path := "", idx := none }, words := "本法第五十七条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_62, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_44, path := "", idx := none }, words := "本法第四十四条、第四十五条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_62, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_45, path := "", idx := none }, words := "本法第四十四条、第四十五条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_65, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_57, path := "", idx := none }, words := "本法第五十七条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_67, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_68, path := "", idx := none }, words := "本法第六十八条、第六十九条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_67, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_69, path := "", idx := none }, words := "本法第六十八条、第六十九条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_68, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_51, path := "", idx := none }, words := "本法第五十一条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_69, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_51, path := "", idx := none }, words := "本法第五十一条、第五十七条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_69, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_57, path := "", idx := none }, words := "本法第五十一条、第五十七条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_76, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_20, path := "", idx := none }, words := "本法第二十条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_76, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_76, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_78, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_67, path := "", idx := none }, words := "本法第六十七条" },
  { site := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_78, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AdministrativePenaltyLaw.sec_74, path := "", idx := none }, words := "本法第七十四条" },
  { site := { sec := CnLaw.Generated.LegalAidLaw.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LegalAidLaw.sec_25, path := "1", idx := some 0 }, words := "本法第二十五条第一款、第二十八条" },
  { site := { sec := CnLaw.Generated.LegalAidLaw.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LegalAidLaw.sec_28, path := "", idx := none }, words := "本法第二十五条第一款、第二十八条" },
  { site := { sec := CnLaw.Generated.LegalAidLaw.sec_48, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LegalAidLaw.sec_48, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.WorkInjuryRegulationArticle17.sec_17, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.WorkInjuryRegulationArticle17.sec_17, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.WorkInjuryRegulationArticle17.sec_17, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.WorkInjuryRegulationArticle17.sec_17, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.WorkInjuryRegulationArticle17.sec_17, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.WorkInjuryRegulationArticle17.sec_17, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborLaw.sec_19, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_28, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_24, path := "", idx := none }, words := "本法第二十四条、第二十六条、第二十七条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_28, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_26, path := "", idx := none }, words := "本法第二十四条、第二十六条、第二十七条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_28, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_27, path := "", idx := none }, words := "本法第二十四条、第二十六条、第二十七条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_26, path := "", idx := none }, words := "本法第二十六条、第二十七条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_27, path := "", idx := none }, words := "本法第二十六条、第二十七条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_37, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_36, path := "", idx := none }, words := "本法第三十六条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_36, path := "", idx := none }, words := "本法第三十六条、第三十八条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_38, path := "", idx := none }, words := "本法第三十六条、第三十八条" },
  { site := { sec := CnLaw.Generated.LaborLaw.sec_42, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborLaw.sec_41, path := "", idx := none }, words := "本法第四十一条" },
  { site := { sec := CnLaw.Generated.WorkTimeWageConversion2025.sec_0, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborLaw.sec_51, path := "", idx := none }, words := "劳动法第五十一条" },
  { site := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_20, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_20, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_26, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_26, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_43, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_43, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_47, path := "", idx := none }, words := "调解仲裁法第四十七条第（一）项" },
  { site := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_50, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_50, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborArbitrationCaseRules.sec_50, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LaborArbitrationLaw.sec_47, path := "", idx := none }, words := "调解仲裁法第四十七条第（二）项" },
  { site := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_22, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_22, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_24, path := "", idx := none }, words := "本条例第二十四条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_4, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_2, path := "", idx := none }, words := "本规定第二条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_44, path := "", idx := none }, words := "劳动合同法第四十四条第一项、第四项、第五项" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_39, path := "", idx := none }, words := "劳动合同法第三十九条、第四十条、第四十一条" },
]

def resolvedRefs_chunk_18 : List Ref := [
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_40, path := "", idx := none }, words := "劳动合同法第三十九条、第四十条、第四十一条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_41, path := "", idx := none }, words := "劳动合同法第三十九条、第四十条、第四十一条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_36, path := "", idx := none }, words := "劳动合同法第三十六条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborContractLaw.sec_38, path := "", idx := none }, words := "劳动合同法第三十八条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_21, path := "", idx := none }, words := "本规定第二十一条、第二十二条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceLawImplementation.sec_22, path := "", idx := none }, words := "本规定第二十一条、第二十二条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_2, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_2, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_12, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_3, path := "", idx := none }, words := "本办法第三条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_5, path := "", idx := none }, words := "本办法第五条第三项、第四项和第六条、第七条、第八条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_6, path := "", idx := none }, words := "本办法第五条第三项、第四项和第六条、第七条、第八条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_7, path := "", idx := none }, words := "本办法第五条第三项、第四项和第六条、第七条、第八条" },
  { site := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sec_8, path := "", idx := none }, words := "本办法第五条第三项、第四项和第六条、第七条、第八条" },
  { site := { sec := CnLaw.Generated.WomenWorkersProtection.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.WomenWorkersProtection.sec_6, path := "2", idx := some 1 }, words := "本规定第六条第二款、第七条、第九条第一款" },
  { site := { sec := CnLaw.Generated.WomenWorkersProtection.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.WomenWorkersProtection.sec_7, path := "", idx := none }, words := "本规定第六条第二款、第七条、第九条第一款" },
  { site := { sec := CnLaw.Generated.WomenWorkersProtection.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.WomenWorkersProtection.sec_9, path := "1", idx := some 0 }, words := "本规定第六条第二款、第七条、第九条第一款" },
  { site := { sec := CnLaw.Generated.WorkInjuryRegulationArticles39To41.sec_39, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.WorkInjuryRegulationArticles39To41.sec_39, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.WorkInjuryRegulationArticles39To41.sec_39, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.WorkInjuryRegulationArticles39To41.sec_39, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.WorkInjuryRegulationArticles39To41.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.WorkInjuryRegulationArticles39To41.sec_39, path := "", idx := none }, words := "本条例第三十九条" },
  { site := { sec := CnLaw.Generated.ShenzhenWagePayment.sec_34, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ShenzhenWagePayment.sec_34, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ShenzhenWagePayment.sec_53, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ShenzhenWagePayment.sec_53, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LaborInspectionRegulationArticle20.sec_20, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LaborInspectionRegulationArticle20.sec_20, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ChildLaborProhibition.sec_6, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ChildLaborProhibition.sec_6, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ChildLaborProhibition.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ChildLaborProhibition.sec_4, path := "", idx := none }, words := "本规定第四条" },
  { site := { sec := CnLaw.Generated.ChildLaborProhibition.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ChildLaborProhibition.sec_6, path := "", idx := none }, words := "本规定第六条、第七条、第八条" },
  { site := { sec := CnLaw.Generated.ChildLaborProhibition.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ChildLaborProhibition.sec_7, path := "", idx := none }, words := "本规定第六条、第七条、第八条" },
  { site := { sec := CnLaw.Generated.ChildLaborProhibition.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.ChildLaborProhibition.sec_8, path := "", idx := none }, words := "本规定第六条、第七条、第八条" },
  { site := { sec := CnLaw.Generated.ForeignWorkerInsurance.sec_4, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ForeignWorkerInsurance.sec_4, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CollectiveContractRules.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CollectiveContractRules.sec_27, path := "", idx := none }, words := "本规定第二十七条、第二十八条" },
  { site := { sec := CnLaw.Generated.CollectiveContractRules.sec_29, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CollectiveContractRules.sec_28, path := "", idx := none }, words := "本规定第二十七条、第二十八条" },
  { site := { sec := CnLaw.Generated.CollectiveContractRules.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.CollectiveContractRules.sec_42, path := "", idx := none }, words := "本规定第四十二条" },
  { site := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_30, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_40, path := "", idx := none }, words := "本条例第四十条" },
  { site := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_30, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_41, path := "", idx := none }, words := "本条例第四十一条" },
  { site := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_40, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_38, path := "", idx := none }, words := "本条例第三十八条" },
  { site := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_41, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.MedicalSecurityFundRegulation.sec_41, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_11, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_11, path := "3", idx := some 2 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_19, path := "", idx := none }, words := "本规定第十九条" },
  { site := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_19, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_20, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_20, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_22, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_22, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.ConstructionWageGuarantee.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sec_55, path := "", idx := none }, words := "《保障农民工工资支付条例》第五十五条" },
  { site := { sec := CnLaw.Generated.IllegalEmploymentCompensation.sec_2, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.IllegalEmploymentCompensation.sec_2, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.IllegalEmploymentCompensation.sec_5, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.IllegalEmploymentCompensation.sec_5, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PensionFundInvestment.sec_58, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PensionFundInvestment.sec_19, path := "", idx := none }, words := "本办法第十九条" },
  { site := { sec := CnLaw.Generated.PensionFundInvestment.sec_59, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PensionFundInvestment.sec_25, path := "", idx := none }, words := "本办法第二十五条和第三十三条" },
  { site := { sec := CnLaw.Generated.PensionFundInvestment.sec_59, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PensionFundInvestment.sec_33, path := "", idx := none }, words := "本办法第二十五条和第三十三条" },
  { site := { sec := CnLaw.Generated.PensionFundInvestment.sec_60, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PensionFundInvestment.sec_37, path := "", idx := none }, words := "本办法第三十七条和第三十八条" },
  { site := { sec := CnLaw.Generated.PensionFundInvestment.sec_60, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PensionFundInvestment.sec_38, path := "", idx := none }, words := "本办法第三十七条和第三十八条" },
  { site := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_15, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_13, path := "", idx := none }, words := "本规定第十三条、第十四条" },
  { site := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_15, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_14, path := "", idx := none }, words := "本规定第十三条、第十四条" },
  { site := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_8, path := "2", idx := some 1 }, words := "本规定第八条第二款" },
  { site := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_34, path := "", idx := none }, words := "本规定第三十四条" },
  { site := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_35, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.OnlineJudicialAuction.sec_35, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_19, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_9, path := "", idx := none }, words := "本办法第九条" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_20, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_10, path := "", idx := none }, words := "本办法第十条第(一)项、第(六)项" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_20, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_11, path := "", idx := none }, words := "本办法第十一条" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_9, path := "", idx := none }, words := "本办法第九条" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_9, path := "", idx := none }, words := "本办法第九条第(一)项、第(二)项" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_29, path := "", idx := none }, words := "本办法第二十九条" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_10, path := "", idx := none }, words := "本办法第十条第(一)项、第(八)项" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_38, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_10, path := "", idx := none }, words := "本办法第十条第(二)项" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_38, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_10, path := "", idx := none }, words := "本办法第十条第(五)项" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_38, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_29, path := "", idx := none }, words := "本办法第二十九条" },
  { site := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_49, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LitigationFeeMeasures.sec_47, path := "", idx := none }, words := "本办法第四十七条" },
  { site := { sec := CnLaw.Generated.SmePaymentRegulation.sec_9, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.SmePaymentRegulation.sec_9, path := "1", idx := some 0 }, words := "本条第一款、第二款" },
]

def resolvedRefs_chunk_19 : List Ref := [
  { site := { sec := CnLaw.Generated.SmePaymentRegulation.sec_9, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.SmePaymentRegulation.sec_9, path := "2", idx := some 1 }, words := "本条第一款、第二款" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_8, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_16, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_16, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_21, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_21, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_28, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_30, path := "", idx := none }, words := "本条例第三十条、第三十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_28, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_32, path := "", idx := none }, words := "本条例第三十条、第三十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_33, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_33, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_40, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_40, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_12, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_16, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_17, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_18, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_19, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_20, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_22, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_40, path := "1", idx := some 0 }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_40, path := "2", idx := some 1 }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_41, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_42, path := "", idx := none }, words := "本条例第十二条、第十六条至第二十条、第二十二条、第四十条第一款和第二款、第四十一条、第四十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_13, path := "", idx := none }, words := "本条例第十三条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_29, path := "2", idx := some 1 }, words := "本条例第二十九条第二款、第三十条第二款和第三款、第三十一条、第三十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_30, path := "2", idx := some 1 }, words := "本条例第二十九条第二款、第三十条第二款和第三款、第三十一条、第三十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_30, path := "3", idx := some 2 }, words := "本条例第二十九条第二款、第三十条第二款和第三款、第三十一条、第三十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_31, path := "", idx := none }, words := "本条例第二十九条第二款、第三十条第二款和第三款、第三十一条、第三十二条" },
  { site := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.NetworkDataSecurityRegulation.sec_32, path := "", idx := none }, words := "本条例第二十九条第二款、第三十条第二款和第三款、第三十一条、第三十二条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_9, path := "", idx := none }, words := "本条例第九条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_8, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_14, path := "1", idx := some 0 }, words := "本条例第十四条第一款第三项" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_9, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_14, path := "1", idx := some 0 }, words := "本条例第十四条第一款第三项" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_18, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_18, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_25, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_5, path := "2", idx := some 1 }, words := "本条例第五条第二款" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_33, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_33, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_42, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_42, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_44, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_10, path := "", idx := none }, words := "本条例第十条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_45, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_12, path := "", idx := none }, words := "本条例第十二条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_46, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_13, path := "", idx := none }, words := "本条例第十三条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_47, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_16, path := "2", idx := some 1 }, words := "本条例第十六条第二款" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_48, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_17, path := "", idx := none }, words := "本条例第十七条、第十八条、第二十条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_48, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_18, path := "", idx := none }, words := "本条例第十七条、第十八条、第二十条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_48, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_20, path := "", idx := none }, words := "本条例第十七条、第十八条、第二十条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_49, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_19, path := "", idx := none }, words := "本条例第十九条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_50, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_22, path := "1", idx := some 0 }, words := "本条例第二十二条第一款" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_51, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_24, path := "2", idx := some 1 }, words := "本条例第二十四条第二款" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_52, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_26, path := "", idx := none }, words := "本条例第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_53, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_27, path := "", idx := none }, words := "本条例第二十七条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_54, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_28, path := "", idx := none }, words := "本条例第二十八条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_30, path := "", idx := none }, words := "本条例第三十条" },
  { site := { sec := CnLaw.Generated.PrivateFundRegulation.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundRegulation.sec_32, path := "", idx := none }, words := "本条例第三十二条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_27, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_26, path := "", idx := none }, words := "本办法第二十六条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_32, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_32, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_32, path := "", idx := none }, words := "本办法第三十二条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_12, path := "1", idx := some 0 }, words := "本办法第十二条第一款" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_41, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_12, path := "2", idx := some 1 }, words := "本办法第十二条第二款" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_41, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_41, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_53, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_40, path := "", idx := none }, words := "本办法第四十条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_54, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_32, path := "", idx := none }, words := "本办法第三十二条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_54, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_33, path := "", idx := none }, words := "本办法第三十三条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_42, path := "", idx := none }, words := "本办法第四十二条、第四十三条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_55, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_43, path := "", idx := none }, words := "本办法第四十二条、第四十三条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_11, path := "", idx := none }, words := "本办法第十一条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_12, path := "", idx := none }, words := "本办法第十二条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_15, path := "", idx := none }, words := "本办法第十五条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_17, path := "", idx := none }, words := "本办法第十七条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_18, path := "", idx := none }, words := "本办法第十八条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_20, path := "", idx := none }, words := "本办法第二十条" },
]

def resolvedRefs_chunk_20 : List Ref := [
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_23, path := "2", idx := some 1 }, words := "本办法第二十三条第二款、第二十四条第一款" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_24, path := "1", idx := some 0 }, words := "本办法第二十三条第二款、第二十四条第一款" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_28, path := "", idx := none }, words := "本办法第二十八条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_34, path := "", idx := none }, words := "本办法第三十四条、第三十五条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_35, path := "", idx := none }, words := "本办法第三十四条、第三十五条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_37, path := "", idx := none }, words := "本办法第三十七条、第三十八条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_38, path := "", idx := none }, words := "本办法第三十七条、第三十八条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_39, path := "", idx := none }, words := "本办法第三十九条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_56, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_41, path := "", idx := none }, words := "本办法第四十一条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_14, path := "", idx := none }, words := "本办法第十四条、第三十六条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_36, path := "", idx := none }, words := "本办法第十四条、第三十六条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_47, path := "", idx := none }, words := "本办法第四十七条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_48, path := "", idx := none }, words := "本办法第四十八条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_49, path := "", idx := none }, words := "本办法第四十九条" },
  { site := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PublicFundOperationMeasures.sec_50, path := "", idx := none }, words := "本办法第五十条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_5, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_5, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_3, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_4, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_5, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_6, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_3, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_4, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_5, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.CacCrossBorderFlows2024.sec_6, path := "", idx := none }, words := "本规定第三条、第四条、第五条、第六条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_9, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_9, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_54, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_54, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_9, path := "", idx := none }, words := "本法第九条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_57, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_56, path := "3", idx := some 2 }, words := "本法第五十六条第三款" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_58, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_6, path := "", idx := none }, words := "本法第六条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_59, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_9, path := "", idx := none }, words := "本法第九条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_60, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_11, path := "", idx := none }, words := "本法第十一条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_61, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_18, path := "2", idx := some 1 }, words := "本法第十八条第二款、第二十七条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_61, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_27, path := "", idx := none }, words := "本法第十八条第二款、第二十七条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_62, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_22, path := "", idx := none }, words := "本法第二十二条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_63, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_23, path := "", idx := none }, words := "本法第二十三条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_64, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_30, path := "", idx := none }, words := "本法第三十条" },
  { site := { sec := CnLaw.Generated.AuctionLaw.sec_65, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.AuctionLaw.sec_37, path := "", idx := none }, words := "本法第三十七条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_8, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_8, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_8, path := "", idx := none }, words := "本办法第八条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_11, path := "", idx := none }, words := "前条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_13, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_6, path := "", idx := none }, words := "本办法第六条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_14, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_23, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_29, path := "", idx := none }, words := "本办法第二十九条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_12, path := "", idx := none }, words := "本办法第十二条、第二十条、第二十一条和第二十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_20, path := "", idx := none }, words := "本办法第十二条、第二十条、第二十一条和第二十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_21, path := "", idx := none }, words := "本办法第十二条、第二十条、第二十一条和第二十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_25, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_23, path := "", idx := none }, words := "本办法第十二条、第二十条、第二十一条和第二十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_27, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_16, path := "", idx := none }, words := "本办法第十六条、第十七条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_27, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_17, path := "", idx := none }, words := "本办法第十六条、第十七条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_33, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_6, path := "", idx := none }, words := "本办法第六条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_36, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_19, path := "", idx := none }, words := "本办法第十九条、第二十二条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_36, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_22, path := "", idx := none }, words := "本办法第十九条、第二十二条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_6, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_18, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_19, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_20, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_21, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_22, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_23, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_24, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_39, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_33, path := "", idx := none }, words := "本办法第六条、第十八条、第十九条、第二十条、第二十一条、第二十二条第（三）项至第（六）项、第二十三条、第二十四条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_40, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_22, path := "", idx := none }, words := "本办法第二十二条第（一）项至第（二）项、第二十六条、第二十七条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_40, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_26, path := "", idx := none }, words := "本办法第二十二条第（一）项至第（二）项、第二十六条、第二十七条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_40, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_27, path := "", idx := none }, words := "本办法第二十二条第（一）项至第（二）项、第二十六条、第二十七条" },
]

def resolvedRefs_chunk_21 : List Ref := [
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_10, path := "", idx := none }, words := "本办法第十条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_11, path := "", idx := none }, words := "本办法第十一条、第十二条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_12, path := "", idx := none }, words := "本办法第十一条、第十二条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_13, path := "", idx := none }, words := "本办法第十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_15, path := "", idx := none }, words := "本办法第十五条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_16, path := "", idx := none }, words := "本办法第十六条、第十七条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_17, path := "", idx := none }, words := "本办法第十六条、第十七条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_25, path := "", idx := none }, words := "本办法第二十五条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_29, path := "", idx := none }, words := "本办法第二十九条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_30, path := "", idx := none }, words := "本办法第三十条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_32, path := "", idx := none }, words := "本办法第三十二条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_6, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_18, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_19, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_20, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_21, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_22, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_23, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_24, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_26, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_27, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_41, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.InvestorSuitabilityMeasures.sec_33, path := "", idx := none }, words := "本办法第六条、第十八条至第二十四条、第二十六条、第二十七条、第三十三条" },
  { site := { sec := CnLaw.Generated.MedicalInsuranceLaw.sec_49, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.MedicalInsuranceLaw.sec_49, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_14, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PatentLaw.sec_14, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_19, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PatentLaw.sec_19, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_19, path := "4", idx := some 3 }, target := { sec := CnLaw.Generated.PatentLaw.sec_19, path := "1", idx := some 0 }, words := "本条第一款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_25, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PatentLaw.sec_25, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_47, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.PatentLaw.sec_47, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_56, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PatentLaw.sec_56, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_57, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PatentLaw.sec_53, path := "", idx := none }, words := "本法第五十三条第（二）项" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_58, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PatentLaw.sec_53, path := "", idx := none }, words := "本法第五十三条第（二）项、第五十五条" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_58, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PatentLaw.sec_55, path := "", idx := none }, words := "本法第五十三条第（二）项、第五十五条" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_59, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PatentLaw.sec_53, path := "", idx := none }, words := "本法第五十三条第（一）项、第五十六条" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_59, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PatentLaw.sec_56, path := "", idx := none }, words := "本法第五十三条第（一）项、第五十六条" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_69, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PatentLaw.sec_69, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_69, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.PatentLaw.sec_69, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_69, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.PatentLaw.sec_69, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_78, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PatentLaw.sec_19, path := "", idx := none }, words := "本法第十九条" },
  { site := { sec := CnLaw.Generated.PatentLaw.sec_79, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PatentLaw.sec_79, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_11, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_12, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_12, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_16, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_16, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_7, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_8, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_11, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_14, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_15, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_16, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_17, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_24, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_25, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_26, path := "", idx := none }, words := "本办法第七条、第八条、第十一条、第十四条至第十七条、第二十四条至第二十六条" },
  { site := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_38, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.PrivateFundInterimMeasures.sec_23, path := "", idx := none }, words := "本办法第二十三条第一项至第七项和第九项" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_3, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_2, path := "", idx := none }, words := "本办法第二条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_7, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_6, path := "", idx := none }, words := "本办法第六条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_7, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_6, path := "", idx := none }, words := "本办法第六条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_11, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_11, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_32, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_2, path := "", idx := none }, words := "本办法第二条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_18, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_19, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_20, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_21, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_22, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_23, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
]

def resolvedRefs_chunk_22 : List Ref := [
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_24, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_25, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_34, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_28, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十三条、第二十四条、第二十五条、第二十八条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_35, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_26, path := "", idx := none }, words := "本办法第二十六条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_18, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十四条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_19, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十四条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_20, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十四条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_21, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十四条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_22, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十四条" },
  { site := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_36, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sec_24, path := "", idx := none }, words := "本办法第十八条、第十九条、第二十条、第二十一条、第二十二条、第二十四条" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_3, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_3, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_17, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_16, path := "2", idx := some 1 }, words := "本法第十六条第二款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_37, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_37, path := "2", idx := some 1 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_50, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_50, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_52, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_52, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_54, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_54, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_55, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_55, path := "1", idx := some 0 }, words := "前款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_60, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_60, path := "1", idx := some 0 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_60, path := "3", idx := some 2 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_60, path := "2", idx := some 1 }, words := "前两款" },
  { site := { sec := CnLaw.Generated.TenderBiddingLaw.sec_62, path := "2", idx := some 1 }, target := { sec := CnLaw.Generated.TenderBiddingLaw.sec_62, path := "1", idx := some 0 }, words := "前款" },
]

def resolvedRefs : List Ref := resolvedRefs_chunk_0 ++ (resolvedRefs_chunk_1 ++ (resolvedRefs_chunk_2 ++ (resolvedRefs_chunk_3 ++ (resolvedRefs_chunk_4 ++ (resolvedRefs_chunk_5 ++ (resolvedRefs_chunk_6 ++ (resolvedRefs_chunk_7 ++ (resolvedRefs_chunk_8 ++ (resolvedRefs_chunk_9 ++ (resolvedRefs_chunk_10 ++ (resolvedRefs_chunk_11 ++ (resolvedRefs_chunk_12 ++ (resolvedRefs_chunk_13 ++ (resolvedRefs_chunk_14 ++ (resolvedRefs_chunk_15 ++ (resolvedRefs_chunk_16 ++ (resolvedRefs_chunk_17 ++ (resolvedRefs_chunk_18 ++ (resolvedRefs_chunk_19 ++ (resolvedRefs_chunk_20 ++ (resolvedRefs_chunk_21 ++ resolvedRefs_chunk_22)))))))))))))))))))))

def historicalRefs : List Ref := [
  { site := { sec := CnLaw.Generated.LaborDisputeInterp2.sec_21, path := "1", idx := some 0 }, target := { sec := CnLaw.Generated.LaborDisputeInterp1.sec_32, path := "1", idx := some 0 }, words := "《最高人民法院关于审理劳动争议案件适用法律问题的解释（一）》（法释〔2020〕26号）第三十二条第一款" },
]

def allStatutes : List Statute := [
  CnLaw.Generated.PensionSystemTransition.statute, CnLaw.Generated.SocialInsuranceLaw.statute, CnLaw.Generated.UnemploymentInsuranceRegulation.statute, CnLaw.Generated.UnemploymentBenefitMeasures.statute, CnLaw.Generated.LaborContractLaw.statute, CnLaw.Generated.LaborContractLawImpl.statute, CnLaw.Generated.LaborDispatchInterimRules.statute, CnLaw.Generated.LaborArbitrationLaw.statute, CnLaw.Generated.AnnualLeaveRegulation.statute, CnLaw.Generated.AnnualLeaveMeasures.statute, CnLaw.Generated.EnterpriseAnnuityMeasures.statute, CnLaw.Generated.PensionTransferMeasures.statute, CnLaw.Generated.PensionTransferOpinions.statute, CnLaw.Generated.IncomeTaxLaw.statute, CnLaw.Generated.WorkInjuryRegulationArticle43.statute, CnLaw.Generated.IncomeTaxImpl.statute, CnLaw.Generated.CivilCodeProperty.statute, CnLaw.Generated.CivilCodeContracts.statute, CnLaw.Generated.CivilCodeSuccession.statute, CnLaw.Generated.CivilCodeSuccessionInterp1.statute, CnLaw.Generated.EnterpriseBankruptcyLaw.statute, CnLaw.Generated.CompanyLaw.statute, CnLaw.Generated.LaborDisputeInterp1.statute, CnLaw.Generated.LaborDisputeInterp2.statute, CnLaw.Generated.PublicInstitutionServiceReply.statute, CnLaw.Generated.TradeUnionLawInterp.statute, CnLaw.Generated.WorkInjuryAdminInterp.statute, CnLaw.Generated.EnterpriseAnnuityFund.statute, CnLaw.Generated.PublicInstitutionPersonnelInterp.statute, CnLaw.Generated.LegislationLaw.statute, CnLaw.Generated.CivilCodeTimeEffect.statute, CnLaw.Generated.CivilCodeGeneralInterp.statute, CnLaw.Generated.CivilCodePropertyInterp1.statute, CnLaw.Generated.CivilCodeSecurityInterp.statute, CnLaw.Generated.CivilCodeContractGeneralInterp.statute, CnLaw.Generated.CivilCodeFamilyInterp2.statute, CnLaw.Generated.CivilCodeFamilyInterp1.statute, CnLaw.Generated.CivilCodeTortInterp1.statute, CnLaw.Generated.CivilCriminalOverlap.statute, CnLaw.Generated.EcologicalTortInterp.statute, CnLaw.Generated.EcologicalPunitiveInterp.statute, CnLaw.Generated.ConstructionContractInterp2.statute, CnLaw.Generated.TrafficAccidentInterp2.statute, CnLaw.Generated.IpPunitiveInterp.statute, CnLaw.Generated.MineralResourcesInterp.statute, CnLaw.Generated.BridePriceRules.statute, CnLaw.Generated.PersonalInjuryInterp.statute, CnLaw.Generated.OnlineConsumerInterp1.statute, CnLaw.Generated.FacialRecognitionRules.statute, CnLaw.Generated.ConstructionContractInterp1.statute, CnLaw.Generated.CivilLimitationInterp.statute, CnLaw.Generated.SaleContractInterp.statute, CnLaw.Generated.PrivateLendingInterp.statute, CnLaw.Generated.CondominiumOwnershipInterp.statute, CnLaw.Generated.PropertyServiceInterp.statute, CnLaw.Generated.TrafficAccidentInterp1.statute, CnLaw.Generated.CriminalLawGeneral.statute, CnLaw.Generated.BeneficialOwnershipMeasures.statute, CnLaw.Generated.BankruptcyInterp2.statute, CnLaw.Generated.BankruptcyPendingCases.statute, CnLaw.Generated.CivilCodeGeneral.statute, CnLaw.Generated.CivilCodePersonality.statute, CnLaw.Generated.CivilCodeFamily.statute, CnLaw.Generated.CivilCodeTort.statute, CnLaw.Generated.CivilCodeSupplementary.statute, CnLaw.Generated.InsuranceLawArticle56.statute, CnLaw.Generated.ConsumerProtectionLaw.statute, CnLaw.Generated.ConsumerProtectionImpl.statute, CnLaw.Generated.RoadTrafficSafetyLaw.statute, CnLaw.Generated.RoadTrafficSafetyLawImpl.statute, CnLaw.Generated.GradualRetirementDecision.statute, CnLaw.Generated.FlexibleRetirementInterimMeasures.statute, CnLaw.Generated.AdministrativePenaltyLaw.statute, CnLaw.Generated.LegalAidLaw.statute, CnLaw.Generated.DisabilityAllowanceMeasures.statute, CnLaw.Generated.WorkInjuryRegulationArticle17.statute, CnLaw.Generated.EnterprisePensionSurvivorMeasures.statute, CnLaw.Generated.OccupationalAnnuityMeasures.statute, CnLaw.Generated.ShanghaiResidentPensionImplementation.statute, CnLaw.Generated.ShanghaiResidentPensionSubsidy.statute, CnLaw.Generated.PersonalPensionWithdrawalNotice.statute, CnLaw.Generated.LaborLaw.statute, CnLaw.Generated.WorkTimeWageConversion2025.statute, CnLaw.Generated.LaborArbitrationCaseRules.statute, CnLaw.Generated.MigrantWorkerWagePaymentRegulation.statute, CnLaw.Generated.WorkInjuryRegulationArticle34.statute, CnLaw.Generated.WorkInjuryRegulationArticle35.statute, CnLaw.Generated.MedicalLeaveRegulation.statute, CnLaw.Generated.SocialInsuranceLawImplementation.statute, CnLaw.Generated.ShanghaiEnterprisePensionNotice.statute, CnLaw.Generated.EmployeePensionDecision.statute, CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.statute, CnLaw.Generated.WomenWorkersProtection.statute, CnLaw.Generated.PersonalPensionMeasures.statute, CnLaw.Generated.WorkInjuryRegulationArticles39To41.statute, CnLaw.Generated.WorkInjuryRegulationArticles26To28.statute, CnLaw.Generated.WorkInjuryRegulationArticle44.statute, CnLaw.Generated.ShenzhenWagePayment.statute, CnLaw.Generated.SocialInsuranceAdministrationArticle46.statute, CnLaw.Generated.PersonalPensionTaxNotice.statute, CnLaw.Generated.LaborInspectionRegulationArticle20.statute, CnLaw.Generated.BeijingSocialInsuranceBases2026.statute, CnLaw.Generated.ChildLaborProhibition.statute, CnLaw.Generated.BeijingPensionAdjustment2025.statute, CnLaw.Generated.HeatPreventionMeasures.statute, CnLaw.Generated.OlderUnemployedPensionNotice.statute, CnLaw.Generated.SocialInsuranceAdministrationArticle18.statute, CnLaw.Generated.ForeignWorkerInsurance.statute, CnLaw.Generated.WorkInjuryRegulationArticle37.statute, CnLaw.Generated.WorkInjuryRegulationArticle64.statute, CnLaw.Generated.WagePayment.statute, CnLaw.Generated.CollectiveContractRules.statute, CnLaw.Generated.SocialInsuranceHandlingArticle26.statute, CnLaw.Generated.IitTransitionNotice.statute, CnLaw.Generated.SocialInsuranceHandlingArticle20.statute, CnLaw.Generated.SocialInsuranceHandlingArticle55.statute, CnLaw.Generated.SocialInsuranceAdministrationArticle24.statute, CnLaw.Generated.MedicalSecurityFundRegulation.statute, CnLaw.Generated.ShanghaiResidentPensionMeasures.statute, CnLaw.Generated.PublicInstitutionPersonnel.statute, CnLaw.Generated.PublicInstitutionPersonnelArticle14.statute, CnLaw.Generated.ConstructionWageGuarantee.statute, CnLaw.Generated.PublicInstitutionAbsence.statute, CnLaw.Generated.PublicInstitutionArticle16.statute, CnLaw.Generated.LaborInspectionRegulationArticle17.statute, CnLaw.Generated.IllegalEmploymentCompensation.statute, CnLaw.Generated.SocialInsuranceAdministrationArticle31.statute, CnLaw.Generated.PensionFundInvestment.statute, CnLaw.Generated.WorkInjuryRegulationArticle25.statute, CnLaw.Generated.OnlineJudicialAuction.statute, CnLaw.Generated.LitigationFeeMeasures.statute, CnLaw.Generated.SmePaymentRegulation.statute, CnLaw.Generated.NetworkDataSecurityRegulation.statute, CnLaw.Generated.PrivateFundRegulation.statute, CnLaw.Generated.PublicFundOperationMeasures.statute, CnLaw.Generated.CacCrossBorderFlows2024.statute, CnLaw.Generated.AuctionLaw.statute, CnLaw.Generated.ForeignRelatedCivilLaw.statute, CnLaw.Generated.InvestorSuitabilityMeasures.statute, CnLaw.Generated.MedicalInsuranceLaw.statute, CnLaw.Generated.PatentLaw.statute, CnLaw.Generated.PrivateFundInterimMeasures.statute, CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.statute, CnLaw.Generated.SocialAssistanceLaw.statute, CnLaw.Generated.TenderBiddingLaw.statute
]

theorem pension_system_transition_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PensionSystemTransition.statute = true := by decide

theorem pension_system_transition_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PensionSystemTransition.sections = true := by decide

theorem social_insurance_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceLaw.statute = true := by decide

theorem social_insurance_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceLaw.sections = true := by decide

theorem unemployment_insurance_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.UnemploymentInsuranceRegulation.statute = true := by decide

theorem unemployment_insurance_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.UnemploymentInsuranceRegulation.sections = true := by decide

theorem unemployment_benefit_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.UnemploymentBenefitMeasures.statute = true := by decide

theorem unemployment_benefit_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.UnemploymentBenefitMeasures.sections = true := by decide

theorem labor_contract_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborContractLaw.statute = true := by decide

theorem labor_contract_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborContractLaw.sections = true := by decide

theorem labor_contract_law_impl_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborContractLawImpl.statute = true := by decide

theorem labor_contract_law_impl_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborContractLawImpl.sections = true := by decide

theorem labor_dispatch_interim_rules_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborDispatchInterimRules.statute = true := by decide

theorem labor_dispatch_interim_rules_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborDispatchInterimRules.sections = true := by decide

theorem labor_arbitration_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborArbitrationLaw.statute = true := by decide

theorem labor_arbitration_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborArbitrationLaw.sections = true := by decide

theorem annual_leave_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.AnnualLeaveRegulation.statute = true := by decide

theorem annual_leave_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.AnnualLeaveRegulation.sections = true := by decide

theorem annual_leave_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.AnnualLeaveMeasures.statute = true := by decide

theorem annual_leave_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.AnnualLeaveMeasures.sections = true := by decide

theorem enterprise_annuity_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.EnterpriseAnnuityMeasures.statute = true := by decide

theorem enterprise_annuity_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.EnterpriseAnnuityMeasures.sections = true := by decide

theorem pension_transfer_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PensionTransferMeasures.statute = true := by decide

theorem pension_transfer_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PensionTransferMeasures.sections = true := by decide

theorem pension_transfer_opinions_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PensionTransferOpinions.statute = true := by decide

theorem pension_transfer_opinions_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PensionTransferOpinions.sections = true := by decide

theorem income_tax_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.IncomeTaxLaw.statute = true := by decide

theorem income_tax_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.IncomeTaxLaw.sections = true := by decide

theorem work_injury_regulation_article_43_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle43.statute = true := by decide

theorem work_injury_regulation_article_43_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle43.sections = true := by decide

theorem income_tax_impl_numbering_ok :
    statuteNumberingOk CnLaw.Generated.IncomeTaxImpl.statute = true := by decide

theorem income_tax_impl_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.IncomeTaxImpl.sections = true := by decide

theorem civil_code_property_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeProperty.statute = true := by
  unfold statuteNumberingOk CnLaw.Generated.CivilCodeProperty.statute CnLaw.Generated.CivilCodeProperty.sections
  dsimp only
  have hne : !CnLaw.Generated.CivilCodeProperty.sections_chunk_0.isEmpty = true := by decide
  have h0 : articlesContiguousFrom 205 CnLaw.Generated.CivilCodeProperty.sections_chunk_0 = true := by decide
  have hlast0 : CnLaw.Generated.CivilCodeProperty.sections_chunk_0.getLast?.map Sec.articleId = some ⟨268, 0⟩ := by decide
  have h1 : articlesContiguousFrom.go ⟨268, 0⟩ CnLaw.Generated.CivilCodeProperty.sections_chunk_1 = true := by decide
  have hlast1 : CnLaw.Generated.CivilCodeProperty.sections_chunk_1.getLast?.map Sec.articleId = some ⟨332, 0⟩ := by decide
  have h2 : articlesContiguousFrom.go ⟨332, 0⟩ CnLaw.Generated.CivilCodeProperty.sections_chunk_2 = true := by decide
  have hlast2 : CnLaw.Generated.CivilCodeProperty.sections_chunk_2.getLast?.map Sec.articleId = some ⟨396, 0⟩ := by decide
  have h3 : articlesContiguousFrom.go ⟨396, 0⟩ CnLaw.Generated.CivilCodeProperty.sections_chunk_3 = true := by decide
  have hlast3 : CnLaw.Generated.CivilCodeProperty.sections_chunk_3.getLast?.map Sec.articleId = some ⟨460, 0⟩ := by decide
  have h4 : articlesContiguousFrom.go ⟨460, 0⟩ CnLaw.Generated.CivilCodeProperty.sections_chunk_4 = true := by decide
  have hcont : articlesContiguousFrom 205 CnLaw.Generated.CivilCodeProperty.sections = true := by
    unfold CnLaw.Generated.CivilCodeProperty.sections
    exact articlesContiguousFrom_append hlast0 h0 (articlesContiguousFrom_go_append hlast1 h1 (articlesContiguousFrom_go_append hlast2 h2 (articlesContiguousFrom_go_append hlast3 h3 (h4))))
  unfold CnLaw.Generated.CivilCodeProperty.sections at hcont
  have hne_full : !CnLaw.Generated.CivilCodeProperty.sections.isEmpty = true := by
    unfold CnLaw.Generated.CivilCodeProperty.sections
    cases hc0 : CnLaw.Generated.CivilCodeProperty.sections_chunk_0 with
    | nil => simp [hc0] at hne
    | cons _ _ => rfl
  simp only [Bool.and_eq_true]
  exact ⟨hne_full, hcont⟩

theorem civil_code_property_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeProperty.sections = true :=
  articlesStrictlyIncreasing_of_numbering_ok CnLaw.Generated.CivilCodeProperty.statute CnLaw.Generated.CivilCodeProperty.sections rfl civil_code_property_numbering_ok

theorem civil_code_contracts_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeContracts.statute = true := by
  unfold statuteNumberingOk CnLaw.Generated.CivilCodeContracts.statute CnLaw.Generated.CivilCodeContracts.sections
  dsimp only
  have hne : !CnLaw.Generated.CivilCodeContracts.sections_chunk_0.isEmpty = true := by decide
  have h0 : articlesContiguousFrom 463 CnLaw.Generated.CivilCodeContracts.sections_chunk_0 = true := by decide
  have hlast0 : CnLaw.Generated.CivilCodeContracts.sections_chunk_0.getLast?.map Sec.articleId = some ⟨526, 0⟩ := by decide
  have h1 : articlesContiguousFrom.go ⟨526, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_1 = true := by decide
  have hlast1 : CnLaw.Generated.CivilCodeContracts.sections_chunk_1.getLast?.map Sec.articleId = some ⟨590, 0⟩ := by decide
  have h2 : articlesContiguousFrom.go ⟨590, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_2 = true := by decide
  have hlast2 : CnLaw.Generated.CivilCodeContracts.sections_chunk_2.getLast?.map Sec.articleId = some ⟨654, 0⟩ := by decide
  have h3 : articlesContiguousFrom.go ⟨654, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_3 = true := by decide
  have hlast3 : CnLaw.Generated.CivilCodeContracts.sections_chunk_3.getLast?.map Sec.articleId = some ⟨718, 0⟩ := by decide
  have h4 : articlesContiguousFrom.go ⟨718, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_4 = true := by decide
  have hlast4 : CnLaw.Generated.CivilCodeContracts.sections_chunk_4.getLast?.map Sec.articleId = some ⟨782, 0⟩ := by decide
  have h5 : articlesContiguousFrom.go ⟨782, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_5 = true := by decide
  have hlast5 : CnLaw.Generated.CivilCodeContracts.sections_chunk_5.getLast?.map Sec.articleId = some ⟨846, 0⟩ := by decide
  have h6 : articlesContiguousFrom.go ⟨846, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_6 = true := by decide
  have hlast6 : CnLaw.Generated.CivilCodeContracts.sections_chunk_6.getLast?.map Sec.articleId = some ⟨910, 0⟩ := by decide
  have h7 : articlesContiguousFrom.go ⟨910, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_7 = true := by decide
  have hlast7 : CnLaw.Generated.CivilCodeContracts.sections_chunk_7.getLast?.map Sec.articleId = some ⟨974, 0⟩ := by decide
  have h8 : articlesContiguousFrom.go ⟨974, 0⟩ CnLaw.Generated.CivilCodeContracts.sections_chunk_8 = true := by decide
  have hcont : articlesContiguousFrom 463 CnLaw.Generated.CivilCodeContracts.sections = true := by
    unfold CnLaw.Generated.CivilCodeContracts.sections
    exact articlesContiguousFrom_append hlast0 h0 (articlesContiguousFrom_go_append hlast1 h1 (articlesContiguousFrom_go_append hlast2 h2 (articlesContiguousFrom_go_append hlast3 h3 (articlesContiguousFrom_go_append hlast4 h4 (articlesContiguousFrom_go_append hlast5 h5 (articlesContiguousFrom_go_append hlast6 h6 (articlesContiguousFrom_go_append hlast7 h7 (h8))))))))
  unfold CnLaw.Generated.CivilCodeContracts.sections at hcont
  have hne_full : !CnLaw.Generated.CivilCodeContracts.sections.isEmpty = true := by
    unfold CnLaw.Generated.CivilCodeContracts.sections
    cases hc0 : CnLaw.Generated.CivilCodeContracts.sections_chunk_0 with
    | nil => simp [hc0] at hne
    | cons _ _ => rfl
  simp only [Bool.and_eq_true]
  exact ⟨hne_full, hcont⟩

theorem civil_code_contracts_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeContracts.sections = true :=
  articlesStrictlyIncreasing_of_numbering_ok CnLaw.Generated.CivilCodeContracts.statute CnLaw.Generated.CivilCodeContracts.sections rfl civil_code_contracts_numbering_ok

theorem civil_code_succession_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeSuccession.statute = true := by decide

theorem civil_code_succession_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeSuccession.sections = true := by decide

theorem civil_code_succession_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeSuccessionInterp1.statute = true := by decide

theorem civil_code_succession_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeSuccessionInterp1.sections = true := by decide

theorem enterprise_bankruptcy_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.EnterpriseBankruptcyLaw.statute = true := by decide

theorem enterprise_bankruptcy_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.EnterpriseBankruptcyLaw.sections = true := by decide

theorem company_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CompanyLaw.statute = true := by
  unfold statuteNumberingOk CnLaw.Generated.CompanyLaw.statute CnLaw.Generated.CompanyLaw.sections
  dsimp only
  have hne : !CnLaw.Generated.CompanyLaw.sections_chunk_0.isEmpty = true := by decide
  have h0 : articlesContiguousFrom 1 CnLaw.Generated.CompanyLaw.sections_chunk_0 = true := by decide
  have hlast0 : CnLaw.Generated.CompanyLaw.sections_chunk_0.getLast?.map Sec.articleId = some ⟨64, 0⟩ := by decide
  have h1 : articlesContiguousFrom.go ⟨64, 0⟩ CnLaw.Generated.CompanyLaw.sections_chunk_1 = true := by decide
  have hlast1 : CnLaw.Generated.CompanyLaw.sections_chunk_1.getLast?.map Sec.articleId = some ⟨128, 0⟩ := by decide
  have h2 : articlesContiguousFrom.go ⟨128, 0⟩ CnLaw.Generated.CompanyLaw.sections_chunk_2 = true := by decide
  have hlast2 : CnLaw.Generated.CompanyLaw.sections_chunk_2.getLast?.map Sec.articleId = some ⟨192, 0⟩ := by decide
  have h3 : articlesContiguousFrom.go ⟨192, 0⟩ CnLaw.Generated.CompanyLaw.sections_chunk_3 = true := by decide
  have hlast3 : CnLaw.Generated.CompanyLaw.sections_chunk_3.getLast?.map Sec.articleId = some ⟨256, 0⟩ := by decide
  have h4 : articlesContiguousFrom.go ⟨256, 0⟩ CnLaw.Generated.CompanyLaw.sections_chunk_4 = true := by decide
  have hcont : articlesContiguousFrom 1 CnLaw.Generated.CompanyLaw.sections = true := by
    unfold CnLaw.Generated.CompanyLaw.sections
    exact articlesContiguousFrom_append hlast0 h0 (articlesContiguousFrom_go_append hlast1 h1 (articlesContiguousFrom_go_append hlast2 h2 (articlesContiguousFrom_go_append hlast3 h3 (h4))))
  unfold CnLaw.Generated.CompanyLaw.sections at hcont
  have hne_full : !CnLaw.Generated.CompanyLaw.sections.isEmpty = true := by
    unfold CnLaw.Generated.CompanyLaw.sections
    cases hc0 : CnLaw.Generated.CompanyLaw.sections_chunk_0 with
    | nil => simp [hc0] at hne
    | cons _ _ => rfl
  simp only [Bool.and_eq_true]
  exact ⟨hne_full, hcont⟩

theorem company_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CompanyLaw.sections = true :=
  articlesStrictlyIncreasing_of_numbering_ok CnLaw.Generated.CompanyLaw.statute CnLaw.Generated.CompanyLaw.sections rfl company_law_numbering_ok

theorem labor_dispute_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborDisputeInterp1.statute = true := by decide

theorem labor_dispute_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborDisputeInterp1.sections = true := by decide

theorem labor_dispute_interp2_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborDisputeInterp2.statute = true := by decide

theorem labor_dispute_interp2_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborDisputeInterp2.sections = true := by decide

theorem public_institution_service_reply_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PublicInstitutionServiceReply.statute = true := by decide

theorem public_institution_service_reply_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PublicInstitutionServiceReply.sections = true := by decide

theorem trade_union_law_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.TradeUnionLawInterp.statute = true := by decide

theorem trade_union_law_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.TradeUnionLawInterp.sections = true := by decide

theorem work_injury_admin_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryAdminInterp.statute = true := by decide

theorem work_injury_admin_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryAdminInterp.sections = true := by decide

theorem enterprise_annuity_fund_numbering_ok :
    statuteNumberingOk CnLaw.Generated.EnterpriseAnnuityFund.statute = true := by decide

theorem enterprise_annuity_fund_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.EnterpriseAnnuityFund.sections = true := by decide

theorem public_institution_personnel_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PublicInstitutionPersonnelInterp.statute = true := by decide

theorem public_institution_personnel_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PublicInstitutionPersonnelInterp.sections = true := by decide

theorem legislation_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LegislationLaw.statute = true := by decide

theorem legislation_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LegislationLaw.sections = true := by decide

theorem civil_code_time_effect_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeTimeEffect.statute = true := by decide

theorem civil_code_time_effect_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeTimeEffect.sections = true := by decide

theorem civil_code_general_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeGeneralInterp.statute = true := by decide

theorem civil_code_general_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeGeneralInterp.sections = true := by decide

theorem civil_code_property_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodePropertyInterp1.statute = true := by decide

theorem civil_code_property_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodePropertyInterp1.sections = true := by decide

theorem civil_code_security_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeSecurityInterp.statute = true := by decide

theorem civil_code_security_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeSecurityInterp.sections = true := by decide

theorem civil_code_contract_general_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeContractGeneralInterp.statute = true := by decide

theorem civil_code_contract_general_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeContractGeneralInterp.sections = true := by decide

theorem civil_code_family_interp2_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeFamilyInterp2.statute = true := by decide

theorem civil_code_family_interp2_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeFamilyInterp2.sections = true := by decide

theorem civil_code_family_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeFamilyInterp1.statute = true := by decide

theorem civil_code_family_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeFamilyInterp1.sections = true := by decide

theorem civil_code_tort_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeTortInterp1.statute = true := by decide

theorem civil_code_tort_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeTortInterp1.sections = true := by decide

theorem civil_criminal_overlap_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCriminalOverlap.statute = true := by decide

theorem civil_criminal_overlap_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCriminalOverlap.sections = true := by decide

theorem ecological_tort_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.EcologicalTortInterp.statute = true := by decide

theorem ecological_tort_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.EcologicalTortInterp.sections = true := by decide

theorem ecological_punitive_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.EcologicalPunitiveInterp.statute = true := by decide

theorem ecological_punitive_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.EcologicalPunitiveInterp.sections = true := by decide

theorem construction_contract_interp2_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ConstructionContractInterp2.statute = true := by decide

theorem construction_contract_interp2_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ConstructionContractInterp2.sections = true := by decide

theorem traffic_accident_interp2_numbering_ok :
    statuteNumberingOk CnLaw.Generated.TrafficAccidentInterp2.statute = true := by decide

theorem traffic_accident_interp2_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.TrafficAccidentInterp2.sections = true := by decide

theorem ip_punitive_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.IpPunitiveInterp.statute = true := by decide

theorem ip_punitive_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.IpPunitiveInterp.sections = true := by decide

theorem mineral_resources_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.MineralResourcesInterp.statute = true := by decide

theorem mineral_resources_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.MineralResourcesInterp.sections = true := by decide

theorem bride_price_rules_numbering_ok :
    statuteNumberingOk CnLaw.Generated.BridePriceRules.statute = true := by decide

theorem bride_price_rules_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.BridePriceRules.sections = true := by decide

theorem personal_injury_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PersonalInjuryInterp.statute = true := by decide

theorem personal_injury_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PersonalInjuryInterp.sections = true := by decide

theorem online_consumer_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.OnlineConsumerInterp1.statute = true := by decide

theorem online_consumer_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.OnlineConsumerInterp1.sections = true := by decide

theorem facial_recognition_rules_numbering_ok :
    statuteNumberingOk CnLaw.Generated.FacialRecognitionRules.statute = true := by decide

theorem facial_recognition_rules_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.FacialRecognitionRules.sections = true := by decide

theorem construction_contract_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ConstructionContractInterp1.statute = true := by decide

theorem construction_contract_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ConstructionContractInterp1.sections = true := by decide

theorem civil_limitation_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilLimitationInterp.statute = true := by decide

theorem civil_limitation_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilLimitationInterp.sections = true := by decide

theorem sale_contract_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SaleContractInterp.statute = true := by decide

theorem sale_contract_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SaleContractInterp.sections = true := by decide

theorem private_lending_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PrivateLendingInterp.statute = true := by decide

theorem private_lending_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PrivateLendingInterp.sections = true := by decide

theorem condominium_ownership_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CondominiumOwnershipInterp.statute = true := by decide

theorem condominium_ownership_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CondominiumOwnershipInterp.sections = true := by decide

theorem property_service_interp_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PropertyServiceInterp.statute = true := by decide

theorem property_service_interp_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PropertyServiceInterp.sections = true := by decide

theorem traffic_accident_interp1_numbering_ok :
    statuteNumberingOk CnLaw.Generated.TrafficAccidentInterp1.statute = true := by decide

theorem traffic_accident_interp1_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.TrafficAccidentInterp1.sections = true := by decide

theorem criminal_law_general_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CriminalLawGeneral.statute = true := by decide

theorem criminal_law_general_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CriminalLawGeneral.sections = true := by decide

theorem beneficial_ownership_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.BeneficialOwnershipMeasures.statute = true := by decide

theorem beneficial_ownership_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.BeneficialOwnershipMeasures.sections = true := by decide

theorem bankruptcy_interp2_numbering_ok :
    statuteNumberingOk CnLaw.Generated.BankruptcyInterp2.statute = true := by decide

theorem bankruptcy_interp2_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.BankruptcyInterp2.sections = true := by decide

theorem bankruptcy_pending_cases_numbering_ok :
    statuteNumberingOk CnLaw.Generated.BankruptcyPendingCases.statute = true := by decide

theorem bankruptcy_pending_cases_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.BankruptcyPendingCases.sections = true := by decide

theorem civil_code_general_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeGeneral.statute = true := by
  unfold statuteNumberingOk CnLaw.Generated.CivilCodeGeneral.statute CnLaw.Generated.CivilCodeGeneral.sections
  dsimp only
  have hne : !CnLaw.Generated.CivilCodeGeneral.sections_chunk_0.isEmpty = true := by decide
  have h0 : articlesContiguousFrom 1 CnLaw.Generated.CivilCodeGeneral.sections_chunk_0 = true := by decide
  have hlast0 : CnLaw.Generated.CivilCodeGeneral.sections_chunk_0.getLast?.map Sec.articleId = some ⟨64, 0⟩ := by decide
  have h1 : articlesContiguousFrom.go ⟨64, 0⟩ CnLaw.Generated.CivilCodeGeneral.sections_chunk_1 = true := by decide
  have hlast1 : CnLaw.Generated.CivilCodeGeneral.sections_chunk_1.getLast?.map Sec.articleId = some ⟨128, 0⟩ := by decide
  have h2 : articlesContiguousFrom.go ⟨128, 0⟩ CnLaw.Generated.CivilCodeGeneral.sections_chunk_2 = true := by decide
  have hlast2 : CnLaw.Generated.CivilCodeGeneral.sections_chunk_2.getLast?.map Sec.articleId = some ⟨192, 0⟩ := by decide
  have h3 : articlesContiguousFrom.go ⟨192, 0⟩ CnLaw.Generated.CivilCodeGeneral.sections_chunk_3 = true := by decide
  have hcont : articlesContiguousFrom 1 CnLaw.Generated.CivilCodeGeneral.sections = true := by
    unfold CnLaw.Generated.CivilCodeGeneral.sections
    exact articlesContiguousFrom_append hlast0 h0 (articlesContiguousFrom_go_append hlast1 h1 (articlesContiguousFrom_go_append hlast2 h2 (h3)))
  unfold CnLaw.Generated.CivilCodeGeneral.sections at hcont
  have hne_full : !CnLaw.Generated.CivilCodeGeneral.sections.isEmpty = true := by
    unfold CnLaw.Generated.CivilCodeGeneral.sections
    cases hc0 : CnLaw.Generated.CivilCodeGeneral.sections_chunk_0 with
    | nil => simp [hc0] at hne
    | cons _ _ => rfl
  simp only [Bool.and_eq_true]
  exact ⟨hne_full, hcont⟩

theorem civil_code_general_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeGeneral.sections = true :=
  articlesStrictlyIncreasing_of_numbering_ok CnLaw.Generated.CivilCodeGeneral.statute CnLaw.Generated.CivilCodeGeneral.sections rfl civil_code_general_numbering_ok

theorem civil_code_personality_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodePersonality.statute = true := by decide

theorem civil_code_personality_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodePersonality.sections = true := by decide

theorem civil_code_family_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeFamily.statute = true := by decide

theorem civil_code_family_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeFamily.sections = true := by decide

theorem civil_code_tort_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeTort.statute = true := by decide

theorem civil_code_tort_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeTort.sections = true := by decide

theorem civil_code_supplementary_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CivilCodeSupplementary.statute = true := by decide

theorem civil_code_supplementary_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CivilCodeSupplementary.sections = true := by decide

theorem insurance_law_2015_article_56_numbering_ok :
    statuteNumberingOk CnLaw.Generated.InsuranceLawArticle56.statute = true := by decide

theorem insurance_law_2015_article_56_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.InsuranceLawArticle56.sections = true := by decide

theorem consumer_protection_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ConsumerProtectionLaw.statute = true := by decide

theorem consumer_protection_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ConsumerProtectionLaw.sections = true := by decide

theorem consumer_protection_impl_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ConsumerProtectionImpl.statute = true := by decide

theorem consumer_protection_impl_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ConsumerProtectionImpl.sections = true := by decide

theorem road_traffic_safety_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.RoadTrafficSafetyLaw.statute = true := by decide

theorem road_traffic_safety_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.RoadTrafficSafetyLaw.sections = true := by decide

theorem road_traffic_safety_law_impl_numbering_ok :
    statuteNumberingOk CnLaw.Generated.RoadTrafficSafetyLawImpl.statute = true := by decide

theorem road_traffic_safety_law_impl_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.RoadTrafficSafetyLawImpl.sections = true := by decide

theorem gradual_retirement_decision_numbering_ok :
    statuteNumberingOk CnLaw.Generated.GradualRetirementDecision.statute = true := by decide

theorem gradual_retirement_decision_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.GradualRetirementDecision.sections = true := by decide

theorem flexible_retirement_interim_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.FlexibleRetirementInterimMeasures.statute = true := by decide

theorem flexible_retirement_interim_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.FlexibleRetirementInterimMeasures.sections = true := by decide

theorem administrative_penalty_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.AdministrativePenaltyLaw.statute = true := by decide

theorem administrative_penalty_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.AdministrativePenaltyLaw.sections = true := by decide

theorem legal_aid_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LegalAidLaw.statute = true := by decide

theorem legal_aid_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LegalAidLaw.sections = true := by decide

theorem disability_allowance_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.DisabilityAllowanceMeasures.statute = true := by decide

theorem disability_allowance_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.DisabilityAllowanceMeasures.sections = true := by decide

theorem work_injury_regulation_article_17_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle17.statute = true := by decide

theorem work_injury_regulation_article_17_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle17.sections = true := by decide

theorem enterprise_pension_survivor_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.EnterprisePensionSurvivorMeasures.statute = true := by decide

theorem enterprise_pension_survivor_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.EnterprisePensionSurvivorMeasures.sections = true := by decide

theorem occupational_annuity_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.OccupationalAnnuityMeasures.statute = true := by decide

theorem occupational_annuity_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.OccupationalAnnuityMeasures.sections = true := by decide

theorem shanghai_resident_pension_implementation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ShanghaiResidentPensionImplementation.statute = true := by decide

theorem shanghai_resident_pension_implementation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ShanghaiResidentPensionImplementation.sections = true := by decide

theorem shanghai_resident_pension_subsidy_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ShanghaiResidentPensionSubsidy.statute = true := by decide

theorem shanghai_resident_pension_subsidy_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ShanghaiResidentPensionSubsidy.sections = true := by decide

theorem personal_pension_withdrawal_notice_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PersonalPensionWithdrawalNotice.statute = true := by decide

theorem personal_pension_withdrawal_notice_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PersonalPensionWithdrawalNotice.sections = true := by decide

theorem labor_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborLaw.statute = true := by decide

theorem labor_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborLaw.sections = true := by decide

theorem work_time_wage_conversion_2025_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkTimeWageConversion2025.statute = true := by decide

theorem work_time_wage_conversion_2025_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkTimeWageConversion2025.sections = true := by decide

theorem labor_arbitration_case_rules_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborArbitrationCaseRules.statute = true := by decide

theorem labor_arbitration_case_rules_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborArbitrationCaseRules.sections = true := by decide

theorem migrant_worker_wage_payment_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.MigrantWorkerWagePaymentRegulation.statute = true := by decide

theorem migrant_worker_wage_payment_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.MigrantWorkerWagePaymentRegulation.sections = true := by decide

theorem work_injury_regulation_article_34_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle34.statute = true := by decide

theorem work_injury_regulation_article_34_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle34.sections = true := by decide

theorem work_injury_regulation_article_35_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle35.statute = true := by decide

theorem work_injury_regulation_article_35_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle35.sections = true := by decide

theorem medical_leave_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.MedicalLeaveRegulation.statute = true := by decide

theorem medical_leave_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.MedicalLeaveRegulation.sections = true := by decide

theorem social_insurance_law_implementation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceLawImplementation.statute = true := by decide

theorem social_insurance_law_implementation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceLawImplementation.sections = true := by decide

theorem shanghai_enterprise_pension_notice_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ShanghaiEnterprisePensionNotice.statute = true := by decide

theorem shanghai_enterprise_pension_notice_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ShanghaiEnterprisePensionNotice.sections = true := by decide

theorem employee_pension_decision_numbering_ok :
    statuteNumberingOk CnLaw.Generated.EmployeePensionDecision.statute = true := by decide

theorem employee_pension_decision_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.EmployeePensionDecision.sections = true := by decide

theorem social_insurance_fund_advance_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.statute = true := by decide

theorem social_insurance_fund_advance_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceFundAdvanceMeasures.sections = true := by decide

theorem women_workers_protection_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WomenWorkersProtection.statute = true := by decide

theorem women_workers_protection_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WomenWorkersProtection.sections = true := by decide

theorem personal_pension_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PersonalPensionMeasures.statute = true := by decide

theorem personal_pension_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PersonalPensionMeasures.sections = true := by decide

theorem work_injury_regulation_articles_39_41_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticles39To41.statute = true := by decide

theorem work_injury_regulation_articles_39_41_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticles39To41.sections = true := by decide

theorem work_injury_regulation_articles_26_28_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticles26To28.statute = true := by decide

theorem work_injury_regulation_articles_26_28_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticles26To28.sections = true := by decide

theorem work_injury_regulation_article_44_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle44.statute = true := by decide

theorem work_injury_regulation_article_44_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle44.sections = true := by decide

theorem shenzhen_wage_payment_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ShenzhenWagePayment.statute = true := by decide

theorem shenzhen_wage_payment_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ShenzhenWagePayment.sections = true := by decide

theorem social_insurance_administration_article_46_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceAdministrationArticle46.statute = true := by decide

theorem social_insurance_administration_article_46_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceAdministrationArticle46.sections = true := by decide

theorem personal_pension_tax_notice_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PersonalPensionTaxNotice.statute = true := by decide

theorem personal_pension_tax_notice_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PersonalPensionTaxNotice.sections = true := by decide

theorem labor_inspection_regulation_article_20_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborInspectionRegulationArticle20.statute = true := by decide

theorem labor_inspection_regulation_article_20_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborInspectionRegulationArticle20.sections = true := by decide

theorem beijing_social_insurance_bases_2026_numbering_ok :
    statuteNumberingOk CnLaw.Generated.BeijingSocialInsuranceBases2026.statute = true := by decide

theorem beijing_social_insurance_bases_2026_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.BeijingSocialInsuranceBases2026.sections = true := by decide

theorem child_labor_prohibition_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ChildLaborProhibition.statute = true := by decide

theorem child_labor_prohibition_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ChildLaborProhibition.sections = true := by decide

theorem beijing_pension_adjustment_2025_numbering_ok :
    statuteNumberingOk CnLaw.Generated.BeijingPensionAdjustment2025.statute = true := by decide

theorem beijing_pension_adjustment_2025_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.BeijingPensionAdjustment2025.sections = true := by decide

theorem heat_prevention_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.HeatPreventionMeasures.statute = true := by decide

theorem heat_prevention_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.HeatPreventionMeasures.sections = true := by decide

theorem older_unemployed_pension_notice_numbering_ok :
    statuteNumberingOk CnLaw.Generated.OlderUnemployedPensionNotice.statute = true := by decide

theorem older_unemployed_pension_notice_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.OlderUnemployedPensionNotice.sections = true := by decide

theorem social_insurance_administration_article_18_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceAdministrationArticle18.statute = true := by decide

theorem social_insurance_administration_article_18_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceAdministrationArticle18.sections = true := by decide

theorem foreign_worker_insurance_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ForeignWorkerInsurance.statute = true := by decide

theorem foreign_worker_insurance_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ForeignWorkerInsurance.sections = true := by decide

theorem work_injury_regulation_article_37_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle37.statute = true := by decide

theorem work_injury_regulation_article_37_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle37.sections = true := by decide

theorem work_injury_regulation_article_64_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle64.statute = true := by decide

theorem work_injury_regulation_article_64_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle64.sections = true := by decide

theorem wage_payment_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WagePayment.statute = true := by decide

theorem wage_payment_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WagePayment.sections = true := by decide

theorem collective_contract_rules_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CollectiveContractRules.statute = true := by decide

theorem collective_contract_rules_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CollectiveContractRules.sections = true := by decide

theorem social_insurance_handling_article_26_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceHandlingArticle26.statute = true := by decide

theorem social_insurance_handling_article_26_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceHandlingArticle26.sections = true := by decide

theorem iit_transition_notice_numbering_ok :
    statuteNumberingOk CnLaw.Generated.IitTransitionNotice.statute = true := by decide

theorem iit_transition_notice_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.IitTransitionNotice.sections = true := by decide

theorem social_insurance_handling_article_20_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceHandlingArticle20.statute = true := by decide

theorem social_insurance_handling_article_20_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceHandlingArticle20.sections = true := by decide

theorem social_insurance_handling_article_55_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceHandlingArticle55.statute = true := by decide

theorem social_insurance_handling_article_55_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceHandlingArticle55.sections = true := by decide

theorem social_insurance_administration_article_24_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceAdministrationArticle24.statute = true := by decide

theorem social_insurance_administration_article_24_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceAdministrationArticle24.sections = true := by decide

theorem medical_security_fund_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.MedicalSecurityFundRegulation.statute = true := by decide

theorem medical_security_fund_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.MedicalSecurityFundRegulation.sections = true := by decide

theorem shanghai_resident_pension_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ShanghaiResidentPensionMeasures.statute = true := by decide

theorem shanghai_resident_pension_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ShanghaiResidentPensionMeasures.sections = true := by decide

theorem public_institution_personnel_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PublicInstitutionPersonnel.statute = true := by decide

theorem public_institution_personnel_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PublicInstitutionPersonnel.sections = true := by decide

theorem public_institution_personnel_article_14_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PublicInstitutionPersonnelArticle14.statute = true := by decide

theorem public_institution_personnel_article_14_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PublicInstitutionPersonnelArticle14.sections = true := by decide

theorem construction_wage_guarantee_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ConstructionWageGuarantee.statute = true := by decide

theorem construction_wage_guarantee_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ConstructionWageGuarantee.sections = true := by decide

theorem public_institution_absence_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PublicInstitutionAbsence.statute = true := by decide

theorem public_institution_absence_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PublicInstitutionAbsence.sections = true := by decide

theorem public_institution_article_16_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PublicInstitutionArticle16.statute = true := by decide

theorem public_institution_article_16_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PublicInstitutionArticle16.sections = true := by decide

theorem labor_inspection_regulation_article_17_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LaborInspectionRegulationArticle17.statute = true := by decide

theorem labor_inspection_regulation_article_17_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LaborInspectionRegulationArticle17.sections = true := by decide

theorem illegal_employment_compensation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.IllegalEmploymentCompensation.statute = true := by decide

theorem illegal_employment_compensation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.IllegalEmploymentCompensation.sections = true := by decide

theorem social_insurance_administration_article_31_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialInsuranceAdministrationArticle31.statute = true := by decide

theorem social_insurance_administration_article_31_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialInsuranceAdministrationArticle31.sections = true := by decide

theorem pension_fund_investment_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PensionFundInvestment.statute = true := by decide

theorem pension_fund_investment_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PensionFundInvestment.sections = true := by decide

theorem work_injury_regulation_article_25_numbering_ok :
    statuteNumberingOk CnLaw.Generated.WorkInjuryRegulationArticle25.statute = true := by decide

theorem work_injury_regulation_article_25_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.WorkInjuryRegulationArticle25.sections = true := by decide

theorem online_judicial_auction_numbering_ok :
    statuteNumberingOk CnLaw.Generated.OnlineJudicialAuction.statute = true := by decide

theorem online_judicial_auction_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.OnlineJudicialAuction.sections = true := by decide

theorem litigation_fee_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.LitigationFeeMeasures.statute = true := by decide

theorem litigation_fee_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.LitigationFeeMeasures.sections = true := by decide

theorem sme_payment_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SmePaymentRegulation.statute = true := by decide

theorem sme_payment_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SmePaymentRegulation.sections = true := by decide

theorem network_data_security_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.NetworkDataSecurityRegulation.statute = true := by decide

theorem network_data_security_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.NetworkDataSecurityRegulation.sections = true := by decide

theorem private_fund_regulation_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PrivateFundRegulation.statute = true := by decide

theorem private_fund_regulation_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PrivateFundRegulation.sections = true := by decide

theorem public_fund_operation_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PublicFundOperationMeasures.statute = true := by decide

theorem public_fund_operation_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PublicFundOperationMeasures.sections = true := by decide

theorem cac_cross_border_flows_2024_numbering_ok :
    statuteNumberingOk CnLaw.Generated.CacCrossBorderFlows2024.statute = true := by decide

theorem cac_cross_border_flows_2024_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.CacCrossBorderFlows2024.sections = true := by decide

theorem auction_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.AuctionLaw.statute = true := by decide

theorem auction_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.AuctionLaw.sections = true := by decide

theorem foreign_related_civil_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.ForeignRelatedCivilLaw.statute = true := by decide

theorem foreign_related_civil_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.ForeignRelatedCivilLaw.sections = true := by decide

theorem investor_suitability_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.InvestorSuitabilityMeasures.statute = true := by decide

theorem investor_suitability_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.InvestorSuitabilityMeasures.sections = true := by decide

theorem medical_insurance_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.MedicalInsuranceLaw.statute = true := by decide

theorem medical_insurance_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.MedicalInsuranceLaw.sections = true := by decide

theorem patent_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PatentLaw.statute = true := by decide

theorem patent_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PatentLaw.sections = true := by decide

theorem private_fund_interim_measures_numbering_ok :
    statuteNumberingOk CnLaw.Generated.PrivateFundInterimMeasures.statute = true := by decide

theorem private_fund_interim_measures_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.PrivateFundInterimMeasures.sections = true := by decide

theorem securities_futures_investment_consulting_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.statute = true := by decide

theorem securities_futures_investment_consulting_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SecuritiesFuturesInvestmentConsulting.sections = true := by decide

theorem social_assistance_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.SocialAssistanceLaw.statute = true := by decide

theorem social_assistance_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.SocialAssistanceLaw.sections = true := by decide

theorem tender_bidding_law_numbering_ok :
    statuteNumberingOk CnLaw.Generated.TenderBiddingLaw.statute = true := by decide

theorem tender_bidding_law_increasing_ok :
    articlesStrictlyIncreasing CnLaw.Generated.TenderBiddingLaw.sections = true := by decide

theorem all_historical_refs_locate :
    historicalRefs.all (fun r => r.site.valid && r.target.valid && !r.ok) = true := by decide

theorem all_historical_refs_sound :
    ∀ r ∈ historicalRefs, r.site.sec.has r.site.path = true ∧ r.target.sec.has r.target.path = true ∧ r.ok = false := by
  intro r hr
  have hall := List.all_eq_true.mp all_historical_refs_locate r hr
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at hall
  exact ⟨Loc.valid_has hall.1.1, Loc.valid_has hall.1.2, hall.2⟩

theorem all_resolved_refs_ok : allRefsOk resolvedRefs = true := by
  unfold resolvedRefs
  have h0 : allRefsOk resolvedRefs_chunk_0 = true := by decide
  have h1 : allRefsOk resolvedRefs_chunk_1 = true := by decide
  have h2 : allRefsOk resolvedRefs_chunk_2 = true := by decide
  have h3 : allRefsOk resolvedRefs_chunk_3 = true := by decide
  have h4 : allRefsOk resolvedRefs_chunk_4 = true := by decide
  have h5 : allRefsOk resolvedRefs_chunk_5 = true := by decide
  have h6 : allRefsOk resolvedRefs_chunk_6 = true := by decide
  have h7 : allRefsOk resolvedRefs_chunk_7 = true := by decide
  have h8 : allRefsOk resolvedRefs_chunk_8 = true := by decide
  have h9 : allRefsOk resolvedRefs_chunk_9 = true := by decide
  have h10 : allRefsOk resolvedRefs_chunk_10 = true := by decide
  have h11 : allRefsOk resolvedRefs_chunk_11 = true := by decide
  have h12 : allRefsOk resolvedRefs_chunk_12 = true := by decide
  have h13 : allRefsOk resolvedRefs_chunk_13 = true := by decide
  have h14 : allRefsOk resolvedRefs_chunk_14 = true := by decide
  have h15 : allRefsOk resolvedRefs_chunk_15 = true := by decide
  have h16 : allRefsOk resolvedRefs_chunk_16 = true := by decide
  have h17 : allRefsOk resolvedRefs_chunk_17 = true := by decide
  have h18 : allRefsOk resolvedRefs_chunk_18 = true := by decide
  have h19 : allRefsOk resolvedRefs_chunk_19 = true := by decide
  have h20 : allRefsOk resolvedRefs_chunk_20 = true := by decide
  have h21 : allRefsOk resolvedRefs_chunk_21 = true := by decide
  have h22 : allRefsOk resolvedRefs_chunk_22 = true := by decide
  exact allRefsOk_append h0 (allRefsOk_append h1 (allRefsOk_append h2 (allRefsOk_append h3 (allRefsOk_append h4 (allRefsOk_append h5 (allRefsOk_append h6 (allRefsOk_append h7 (allRefsOk_append h8 (allRefsOk_append h9 (allRefsOk_append h10 (allRefsOk_append h11 (allRefsOk_append h12 (allRefsOk_append h13 (allRefsOk_append h14 (allRefsOk_append h15 (allRefsOk_append h16 (allRefsOk_append h17 (allRefsOk_append h18 (allRefsOk_append h19 (allRefsOk_append h20 (allRefsOk_append h21 (h22))))))))))))))))))))))

theorem all_resolved_refs_sound :
    ∀ r ∈ resolvedRefs, r.site.sec.live r.site.path = true ∧ r.target.sec.live r.target.path = true :=
  allRefsOk_sound all_resolved_refs_ok

theorem labor_hierarchy_ok :
    hierarchyConsistent CnLaw.Generated.LaborContractLaw.statute CnLaw.Generated.LaborContractLawImpl.statute = true := by decide

theorem labor_interp1_hierarchy_ok :
    hierarchyConsistent CnLaw.Generated.LaborContractLaw.statute CnLaw.Generated.LaborDisputeInterp1.statute = true := by decide

theorem labor_interp2_hierarchy_ok :
    hierarchyConsistent CnLaw.Generated.LaborContractLaw.statute CnLaw.Generated.LaborDisputeInterp2.statute = true := by decide

theorem tax_hierarchy_ok :
    hierarchyConsistent CnLaw.Generated.IncomeTaxLaw.statute CnLaw.Generated.IncomeTaxImpl.statute = true := by decide

theorem succession_hierarchy_ok :
    hierarchyConsistent CnLaw.Generated.CivilCodeSuccession.statute CnLaw.Generated.CivilCodeSuccessionInterp1.statute = true := by decide

end CnLaw.Generated
