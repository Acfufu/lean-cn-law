import CnLaw.Semantics.Economic.Tourism.ScenicEntry

/-!
# 《中华人民共和国旅游法》旅行社网络经营与信息发布
2018-10-26 第二次修正并施行。https://lyfw.mct.gov.cn/site/special/details?id=1599
第48条。按同一业务、相应主体和网站逐项查证。
先查网络经营及许可、主页标明，再查发布信息的真实准确。
每次的适用范围由外部核定，主体不符、资料冲突或范围未明均不作实体结论。
-/

namespace CnLaw.Semantics.Tourism.AgencyDisclosure
open CnLaw CnLaw.Organization

/-- 第一项是义务触发，第二项是已触发但未履行。否定第二项不能推出已经履行。 -/
@[legal_model] def assess (scope trigger done : FactStatus) : FactStatus × FactStatus :=
  if scope = .established then (trigger, trigger.and done.not)
  else (.undetermined, .undetermined)

/-- 网络经营者的许可与主页显著标明分查。无证也要核对标明情况。 -/
@[legal_model] def online : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 48 "1"
       "通过网络经营旅行社业务的，应当依法取得旅行社业务经营许可，并在其网站主页的显著位置标明其业务经营许可证信息。"
     methods := [.literal]
     conclusion := "网络经营触发两项要求，分别输出未依法获许可和未按要求标明的状态。"
     scopeNote := "标明仅核查页面是否按要求展示所称许可证信息，不能据此认定许可成立。"
     externalFacts := ["所查经营主体及材料一致性、网络经营旅行社业务、依法取得许可、网站主页标明其许可证信息、位置显著。"] },
   fun s business licensed home visible =>
     ((assess s business licensed).2, (assess s business (home.and visible)).2)⟩

theorem online_display_defect (l h v : FactStatus) :
    online.expected .established .established l h v =
      (l.not, if h = .negated ∨ v = .negated then .established
        else if h = .established ∧ v = .established then .negated else .undetermined) := by
  cases l <;> cases h <;> cases v <;> decide

@[legal_model, legal_non_action] inductive OnlineNormClause where
  | licensed
  | displayLicenseInfo
  deriving DecidableEq, Repr

@[legal_model] def onlineClause : LegalModel (List OnlineNormClause) :=
  online.withExpected [.licensed, .displayLicenseInfo]
    "第48条第1款：网络经营旅行社业务须依法取得许可，并在网站主页显著位置标明许可证信息。"
    "对照第48条第1款原文投影；实体判断见 online。"

@[legal_model] def onlineClauseMapping : LegalModel.EnumerationMapping onlineClause :=
  onlineClause.mapSingleExplicit
    "通过网络经营旅行社业务的，应当依法取得旅行社业务经营许可，并在其网站主页的显著位置标明其业务经营许可证信息。"
    [.licensed, .displayLicenseInfo]

@[norm_projection] def onlineClauseProjection :
    LegalModel.EnumerationProjection onlineClause :=
  { relation := .duty
    actor := "通过网络经营旅行社业务的经营者"
    prerequisites := ["通过网络经营旅行社业务"]
    decode := fun text =>
      if text == "依法取得旅行社业务经营许可，并在其网站主页的显著位置标明其业务经营许可证信息" then
        some [.licensed, .displayLicenseInfo]
      else none
    auditModelOmissions := true }

example :
    onlineClauseProjection.decode
      "依法取得旅行社业务经营许可，并在其网站主页的显著位置标明其业务经营许可证信息" =
      some [.licensed, .displayLicenseInfo] := rfl

/-- 网站发布信息的义务不要求网站自己经营旅行社业务。 -/
@[legal_model] def publication :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 48 "2"
       "发布旅游经营信息的网站，应当保证其信息真实、准确。"
     methods := [.literal]
     conclusion := "网站发布旅游经营信息即须保证真实且准确。"
     scopeNote := "仅核所发布信息，不判断许可。"
     externalFacts := ["网站主体及材料一致性、发布旅游经营信息、信息真实、信息准确。"] },
   fun s published genuine accurate => assess s published (genuine.and accurate)⟩

theorem website_accuracy_check (p g a : FactStatus) :
    publication.expected .established p g a =
      (p, if p = .negated ∨ (g = .established ∧ a = .established) then .negated
        else if p = .established ∧ (g = .negated ∨ a = .negated) then .established
        else .undetermined) := by
  cases p <;> cases g <;> cases a <;> decide

@[legal_model, legal_non_action] inductive PublicationNormClause where
  | truthfulAndAccurate
  deriving DecidableEq, Repr

@[legal_model] def publicationClause : LegalModel (List PublicationNormClause) :=
  publication.withExpected [.truthfulAndAccurate]
    "第48条第2款：发布旅游经营信息的网站须保证信息真实、准确。"
    "对照第48条第2款原文投影；实体判断见 publication。"

@[legal_model] def publicationClauseMapping :
    LegalModel.EnumerationMapping publicationClause :=
  publicationClause.mapSingleExplicit
    "发布旅游经营信息的网站，应当保证其信息真实、准确。" [.truthfulAndAccurate]

@[norm_projection] def publicationClauseProjection :
    LegalModel.EnumerationProjection publicationClause :=
  { relation := .duty
    actor := "发布旅游经营信息的网站"
    decode := fun text =>
      if text == "保证其信息真实、准确" then some [.truthfulAndAccurate] else none
    auditModelOmissions := true }

example :
    publicationClauseProjection.decode "保证其信息真实、准确" =
      some [.truthfulAndAccurate] := rfl

theorem publishing_without_online_sales (l h v g : FactStatus) :
    online.expected .established .negated l h v = (.negated, .negated) ∧
    publication.expected .established .established g .negated = (.established, .established) := by
  cases g <;> exact ⟨rfl, rfl⟩

/-- 网上经营待核时，只能逐项排除已满足要求的欠缺。 -/
theorem online_business_pending (l h v : FactStatus) :
    online.expected .established .undetermined l h v =
      (if l = .established then .negated else .undetermined,
       if h = .established ∧ v = .established then .negated else .undetermined) := by
  cases l <;> cases h <;> cases v <;> decide

-- 三项均否也不能把经营待核当作未经营。
example : online.expected .established .undetermined .negated .negated .negated =
    (.undetermined, .undetermined) := rfl

/-- 适用范围未确立时，本模块各项判断均不作实体结论。 -/
theorem disclosure_scope_pending (s a b c d : FactStatus) (hs : s ≠ .established) :
    let u : FactStatus × FactStatus := (.undetermined, .undetermined)
    online.expected s a b c d = u ∧ publication.expected s a b c = u := by
  simp [online, publication, assess, hs]


-- 核对本模块主引的条款位置。
example :
    [online.reading, publication.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph)) =
    [(48, "1"), (48, "2")] := by rfl

end CnLaw.Semantics.Tourism.AgencyDisclosure
