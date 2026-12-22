import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预算法》决算的编制、初审与审查批准
2018-12-29 第二次修正并施行。第20至25条中仅取决算职权。
https://sjt.ln.gov.cn/sjt/sjzc/flfg/2026092410042787974/index.shtml

先查决定机关的两项行为，再查草案意见、政府与财政部门分工、乡镇代编。
每次针对同一年度、同一级决算。各输入指指定机关本身的行为，主体归属不清或
证据冲突填未定。并列行为的合取只检验记录是否齐备，不推断决算必须获批。
-/

namespace CnLaw.Semantics.Budget.FinalAccounts
open CnLaw CnLaw.Organization

/-- 全国人大常委会对中央决算的两项行为。 -/
@[legal_model] structure CentralRecord where
  reviewed : FactStatus
  approved : FactStatus

@[legal_model] def centralDecision : LegalModel (CentralRecord → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 20 "2"
        "全国人民代表大会常务委员会监督中央和地方预算的执行；审查和批准中央预算的调整方案；审查和批准中央决算；撤销国务院制定的同宪法、法律相抵触的关于预算、决算的行政法规、决定和命令；撤销省、自治区、直辖市人民代表大会及其常务委员会制定的同宪法、法律和行政法规相抵触的关于预算、决算的地方性法规和决议。"
     methods := [.literal]
     conclusion := "中央决算须分别核实全国人大常委会的审查与批准，监督执行不能代替审查。"
     scopeNote := "仅查两项行为是否均有，不评判不批准的理由。"
     externalFacts := ["全国人大常委会对中央决算的审查、批准记录。"] },
   fun d => d.reviewed.and d.approved⟩

theorem central_accounts_decision (r a : FactStatus) :
    (centralDecision.expected ⟨r,a⟩ = .established ↔ r = .established ∧ a = .established) ∧
    (centralDecision.expected ⟨r,a⟩ = .negated ↔ r = .negated ∨ a = .negated) := by
  cases r <;> cases a <;> decide

/-- 县级以上地方人大常委会对本级决算的两项行为。 -/
@[legal_model] structure LocalRecord where
  reviewed : FactStatus
  approved : FactStatus

@[legal_model] def localDecision : LegalModel (LocalRecord → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 21 "2"
        "县级以上地方各级人民代表大会常务委员会监督本级总预算的执行；审查和批准本级预算的调整方案；审查和批准本级决算；撤销本级政府和下一级人民代表大会及其常务委员会关于预算、决算的不适当的决定、命令和决议。"
     methods := [.literal]
     conclusion := "县级以上地方决算查本级人大常委会的审查与批准。"
     scopeNote := "县级在内，不含乡、民族乡、镇。"
     externalFacts := ["本级人大常委会对本级决算的审查、批准记录。"] },
   fun d => d.reviewed.and d.approved⟩

theorem local_accounts_decision (r a : FactStatus) :
    (localDecision.expected ⟨r,a⟩ = .established ↔ r = .established ∧ a = .established) ∧
    (localDecision.expected ⟨r,a⟩ = .negated ↔ r = .negated ∨ a = .negated) := by
  cases r <;> cases a <;> decide

/-- 乡、民族乡、镇人大对本级决算的两项行为。 -/
@[legal_model] structure TownshipRecord where
  reviewed : FactStatus
  approved : FactStatus

@[legal_model] def townshipDecision : LegalModel (TownshipRecord → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 21 "3"
        "乡、民族乡、镇的人民代表大会审查和批准本级预算和本级预算执行情况的报告；监督本级预算的执行；审查和批准本级预算的调整方案；审查和批准本级决算；撤销本级政府关于预算、决算的不适当的决定和命令。"
     methods := [.literal]
     conclusion := "乡、民族乡、镇决算查本级人大本身的审查与批准。"
     scopeNote := "仅查本级决算，代编情形也按本款核对。"
     externalFacts := ["乡、民族乡、镇人大对本级决算的审查、批准记录。"] },
   fun d => d.reviewed.and d.approved⟩

theorem township_accounts_decision (r a : FactStatus) :
    (townshipDecision.expected ⟨r,a⟩ = .established ↔ r = .established ∧ a = .established) ∧
    (townshipDecision.expected ⟨r,a⟩ = .negated ↔ r = .negated ∨ a = .negated) := by
  cases r <;> cases a <;> decide

/-- 前项查全国人大财经委初审和提出意见，后项独立查全国人大常委会。 -/
@[legal_model] def centralStages :
    LegalModel (FactStatus → FactStatus → CentralRecord → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 22 "1"
        "全国人民代表大会财政经济委员会对中央预算草案初步方案及上一年预算执行情况、中央预算调整初步方案和中央决算草案进行初步审查，提出初步审查意见。"
     methods := [.literal, .systematic]
     supporting := [⟨centralDecision.reading.source, .relatedProvision, "另查中央决算的决定机关。"⟩]
     conclusion := "财经委初审并提出初审意见与常委会审查批准分列。"
     scopeNote := "只查中央决算，不从初审推定批准。"
     externalFacts := ["财经委初审及提出意见、全国人大常委会的两项记录。"] },
   fun preliminary opinion d => (preliminary.and opinion, centralDecision.expected d)⟩

theorem central_accounts_stages (p o r a : FactStatus) :
    ((centralStages.expected p o ⟨r,a⟩).1 = .negated ↔ p = .negated ∨ o = .negated) ∧
    (centralStages.expected p o ⟨r,a⟩).2 = centralDecision.expected ⟨r,a⟩ ∧
    ((centralStages.expected p o ⟨r,a⟩).1 = .established ↔ p = .established ∧ o = .established) := by
  dsimp only [centralStages]
  cases p <;> cases o <;> exact ⟨by decide, rfl, by decide⟩

/-- 设区的市、自治州。两项输出分别是专委会路径、工作机构路径已适用且完成。 -/
@[legal_model] def cityOpinions :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 22 "3"
        "设区的市、自治州人民代表大会有关专门委员会对本级预算草案初步方案及上一年预算执行情况、本级预算调整初步方案和本级决算草案进行初步审查，提出初步审查意见，未设立专门委员会的，由本级人民代表大会常务委员会有关工作机构研究提出意见。"
     methods := [.literal]
     conclusion := "设有专委会时查初审和提出初审意见，未设时查常委会有关工作机构研究和提出意见。"
     scopeNote := "仅查决算草案。某路径未成立不等于该机关失职。"
     externalFacts := ["是否设立专门委员会、专委会初审及意见、工作机构研究及意见。"] },
   fun existsCommittee review opinion study advice =>
     (existsCommittee.and (review.and opinion), existsCommittee.not.and (study.and advice))⟩

theorem city_accounts_committee (c r o s a : FactStatus) :
    ((cityOpinions.expected c r o s a).1 = .established ↔
      c = .established ∧ r = .established ∧ o = .established) ∧
    ((cityOpinions.expected c r o s a).1 = .negated ↔
      c = .negated ∨ r = .negated ∨ o = .negated) := by
  dsimp only [cityOpinions]
  cases c <;> cases r <;> cases o <;> decide

theorem city_accounts_substitute (c r o s a : FactStatus) :
    ((cityOpinions.expected c r o s a).2 = .established ↔
      c = .negated ∧ s = .established ∧ a = .established) ∧
    ((cityOpinions.expected c r o s a).2 = .negated ↔
      c = .established ∨ s = .negated ∨ a = .negated) := by
  dsimp only [cityOpinions]
  cases c <;> cases s <;> cases a <;> decide

/-- 专委会情况不明时，即使工作机构已研究并提出意见，也不能确认适用替代路径。 -/
theorem city_accounts_unknown_body (r o : FactStatus) :
    (cityOpinions.expected .undetermined r o .established .established).2 = .undetermined ∧
    (cityOpinions.expected .negated r o .established .established) = (.negated,.established) ∧
    (cityOpinions.expected .established r o .established .established).2 = .negated := by
  cases r <;> cases o <;> decide

@[legal_model] def countyStages :
    LegalModel (FactStatus → FactStatus → LocalRecord → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 22 "4"
        "县、自治县、不设区的市、市辖区人民代表大会常务委员会对本级预算草案初步方案及上一年预算执行情况进行初步审查，提出初步审查意见。县、自治县、不设区的市、市辖区人民代表大会常务委员会有关工作机构对本级预算调整初步方案和本级决算草案研究提出意见。"
     methods := [.literal, .systematic]
     supporting := [⟨localDecision.reading.source, .relatedProvision, "决定由常委会作出。"⟩]
     conclusion := "县级决算草案由常委会有关工作机构研究提出意见，无须先查有无专委会。"
     scopeNote := "县、自治县、不设区的市、市辖区。预算草案初步方案的初审另计。"
     externalFacts := ["工作机构研究、提出意见及本级人大常委会的两项记录。"] },
   fun study advice d => (study.and advice, localDecision.expected d)⟩

theorem county_accounts_stages (s a : FactStatus) (d : LocalRecord) :
    ((countyStages.expected s a d).1 = .established ↔ s = .established ∧ a = .established) ∧
    ((countyStages.expected s a d).1 = .negated ↔ s = .negated ∨ a = .negated) ∧
    (countyStages.expected s a d).2 = localDecision.expected d := by
  dsimp only [countyStages]
  cases s <;> cases a <;> exact ⟨by decide, by decide, rfl⟩

/-- 政府编制与财政部门具体编制可以是同一工作过程的两个层面。 -/
@[legal_model] def centralDrafting :
    LegalModel (FactStatus → FactStatus → CentralRecord → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 23 "1"
        "国务院编制中央预算、决算草案；向全国人民代表大会作关于中央和地方预算草案的报告；将省、自治区、直辖市政府报送备案的预算汇总后报全国人民代表大会常务委员会备案；组织中央和地方预算的执行；决定中央预算预备费的动用；编制中央预算调整方案；监督中央各部门和地方政府的预算执行；改变或者撤销中央各部门和地方政府关于预算、决算的不适当的决定、命令；向全国人民代表大会、全国人民代表大会常务委员会报告中央和地方预算的执行情况。"
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_05_019", "2018-12-29"⟩ 25 "1"
        "国务院财政部门具体编制中央预算、决算草案；具体组织中央和地方预算的执行；提出中央预算预备费动用方案；具体编制中央预算的调整方案；定期向国务院报告中央和地方预算的执行情况。",
       .relatedProvision, "具体编制中央决算草案的部门。"⟩,
       ⟨centralDecision.reading.source, .relatedProvision, "另核全国人大常委会审查批准。"⟩]
     conclusion := "同时核实国务院编制和国务院财政部门具体编制，缺一不能确认两项齐备。"
     scopeNote := "不要求两份草案或两次编制，另查决算审查批准。"
     externalFacts := ["国务院编制、国务院财政部门具体编制中央决算草案、全国人大常委会审查与批准。"] },
   fun government finance d => (government.and finance, centralDecision.expected d)⟩

theorem central_accounts_drafting (g f : FactStatus) (d : CentralRecord) :
    ((centralDrafting.expected g f d).1 = .established ↔ g = .established ∧ f = .established) ∧
    ((centralDrafting.expected g f d).1 = .negated ↔ g = .negated ∨ f = .negated) ∧
    (centralDrafting.expected g f d).2 = centralDecision.expected d := by
  dsimp only [centralDrafting]
  cases g <;> cases f <;> exact ⟨by decide, by decide, rfl⟩

/-- 代编资格、报送、审查批准分开查。所查代编者与乡镇的上下级关系独立取证。 -/
@[legal_model] def townshipProxy :
    LegalModel (FactStatus → FactStatus → FactStatus → TownshipRecord →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 24 "3"
        "经省、自治区、直辖市政府批准，乡、民族乡、镇本级预算草案、预算调整方案、决算草案，可以由上一级政府代编，并依照本法第二十一条的规定报乡、民族乡、镇的人民代表大会审查和批准。"
     methods := [.literal, .systematic]
     supporting := [⟨townshipDecision.reading.source, .relatedProvision, "代编仍报乡镇人大。"⟩]
     conclusion := "省级政府批准且拟代编者是上一级政府，才符合本款代编条件。另查报本级人大和本级人大审查批准。"
     scopeNote := "仅查乡、民族乡、镇决算草案。允许代编不推定已代编，也不移转决定权。"
     externalFacts := ["省级政府批准、代编者为上一级政府、报乡镇人大、乡镇人大两项记录。"] },
   fun consent immediate submitted d =>
     (consent.and immediate, submitted, townshipDecision.expected d)⟩

theorem township_accounts_permission (c i b : FactStatus) (d : TownshipRecord) :
    ((townshipProxy.expected c i b d).1 = .established ↔ c = .established ∧ i = .established) ∧
    ((townshipProxy.expected c i b d).1 = .negated ↔ c = .negated ∨ i = .negated) := by
  dsimp only [townshipProxy]
  cases c <;> cases i <;> decide

theorem township_accounts_retained (c i b : FactStatus) (d : TownshipRecord) :
    (townshipProxy.expected c i b d).2 = (b, townshipDecision.expected d) := rfl

-- 获准且已报送，仍可能未批准或尚不清楚批准结果。
theorem township_accounts_no_transfer (a : FactStatus) :
    townshipProxy.expected .established .established .established ⟨.established,a⟩ =
      (.established,.established,a) := by
  cases a <;> rfl

@[legal_model] def localDrafting :
    LegalModel (FactStatus → FactStatus → LocalRecord → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_019", "2018-12-29"⟩ 25 "2"
        "地方各级政府财政部门具体编制本级预算、决算草案；具体组织本级总预算的执行；提出本级预算预备费动用方案；具体编制本级预算的调整方案；定期向本级政府和上一级政府财政部门报告本级总预算的执行情况。"
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_05_019", "2018-12-29"⟩ 24 "1"
        "县级以上地方各级政府编制本级预算、决算草案；向本级人民代表大会作关于本级总预算草案的报告；将下一级政府报送备案的预算汇总后报本级人民代表大会常务委员会备案；组织本级总预算的执行；决定本级预算预备费的动用；编制本级预算的调整方案；监督本级各部门和下级政府的预算执行；改变或者撤销本级各部门和下级政府关于预算、决算的不适当的决定、命令；向本级人民代表大会、本级人民代表大会常务委员会报告本级总预算的执行情况。",
       .relatedProvision, "县级以上地方政府的本级编制职权。"⟩,
       ⟨localDecision.reading.source, .relatedProvision, "另核本级人大常委会审查批准。"⟩]
     conclusion := "县级以上地方同时查本级政府编制和本级政府财政部门具体编制。"
     scopeNote := "只取县级以上地方决算草案，不将这一核对结果用于乡镇代编。"
     externalFacts := ["本级政府编制、本级政府财政部门具体编制本级决算草案、本级人大常委会审查与批准。"] },
   fun government finance d => (government.and finance, localDecision.expected d)⟩

theorem local_accounts_drafting (g f : FactStatus) (d : LocalRecord) :
    ((localDrafting.expected g f d).1 = .established ↔ g = .established ∧ f = .established) ∧
    ((localDrafting.expected g f d).1 = .negated ↔ g = .negated ∨ f = .negated) ∧
    (localDrafting.expected g f d).2 = localDecision.expected d := by
  dsimp only [localDrafting]
  cases g <;> cases f <;> exact ⟨by decide, by decide, rfl⟩

/-- 即便两项编制及审查均已核实，是否批准仍取决于各自常委会的批准记录。 -/
theorem accounts_drafted_not_yet_approved (a b : FactStatus) :
    centralDrafting.expected .established .established ⟨.established,a⟩ = (.established,a) ∧
    localDrafting.expected .established .established ⟨.established,b⟩ = (.established,b) := by
  cases a <;> cases b <;> decide

-- 合成对照：县级工作机构已提出意见，常委会只审查未批准。
example : countyStages.expected .established .established ⟨.established,.negated⟩ =
    (.established,.negated) := rfl

example :
    [centralDecision.reading, localDecision.reading, townshipDecision.reading,
     centralStages.reading, cityOpinions.reading, countyStages.reading,
     centralDrafting.reading, townshipProxy.reading, localDrafting.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph)) =
    [(20,"2"),(21,"2"),(21,"3"),(22,"1"),(22,"3"),(22,"4"),(23,"1"),(24,"3"),(25,"2")] := rfl

example :
    [centralDecision.reading, localDecision.reading, townshipDecision.reading,
     centralStages.reading, cityOpinions.reading, countyStages.reading,
     centralDrafting.reading, townshipProxy.reading, localDrafting.reading].map
      (fun r => r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [[],[],[],[(20,"2")],[],[(21,"2")],[(25,"1"),(20,"2")],[(21,"3")],[(24,"1"),(21,"2")]] := rfl

end CnLaw.Semantics.Budget.FinalAccounts
