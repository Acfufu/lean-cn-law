import CnLaw.Kernel.Norm
import CnLaw.Semantics.Shared.LookupProvisionGenerated

namespace CnLaw.OfflineNormBatch
/-- A candidate with checked provenance; its legal interpretation is pending review.
The compiler checks only the references supplied with the candidate. -/
structure Record where
  rule : Norm
  source : TextPosition
  targets : List TextPosition
  asOf : Nat
  schema : String
  model : String
  prompt : String
  externalFacts : List String

def record_1 : Record := {
  rule := { kind := .duty, who := "居民个人", what := "就其从中国境内和境外取得的所得缴纳个人所得税", quote := "在中国境内有住所，或者无住所而一个纳税年度内在中国境内居住累计满一百八十三天的个人，为居民个人。居民个人从中国境内和境外取得的所得，依照本法规定缴纳个人所得税。", when := "", amt := "", scope := "从中国境内和境外取得的所得", cond := ["在中国境内有住所，或者无住所而一个纳税年度内在中国境内居住累计满一百八十三天"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨1, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_1 [⟨⟨Generated.IncomeTaxLaw.sec_1, "1", some 0⟩, [record_1.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_1 [1] = some record_1.source := by decide
example : (match CorpusPosition.resolveAt record_1.source record_1.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_2 : Record := {
  rule := { kind := .duty, who := "非居民个人", what := "就其从中国境内取得的所得缴纳个人所得税", quote := "在中国境内无住所又不居住，或者无住所而一个纳税年度内在中国境内居住累计不满一百八十三天的个人，为非居民个人。非居民个人从中国境内取得的所得，依照本法规定缴纳个人所得税。", when := "", amt := "", scope := "从中国境内取得的所得", cond := ["在中国境内无住所又不居住，或者无住所而一个纳税年度内在中国境内居住累计不满一百八十三天"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨1, 0⟩, [2]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_1 [⟨⟨Generated.IncomeTaxLaw.sec_1, "2", some 1⟩, [record_2.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_1 [2] = some record_2.source := by decide
example : (match CorpusPosition.resolveAt record_2.source record_2.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_3 : Record := {
  rule := { kind := .definition, who := "纳税人", what := "界定纳税年度的起止时间", quote := "纳税年度，自公历一月一日起至十二月三十一日止。", when := "自公历一月一日起至十二月三十一日止", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨1, 0⟩, [3]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_1 [⟨⟨Generated.IncomeTaxLaw.sec_1, "3", some 2⟩, [record_3.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_1 [3] = some record_3.source := by decide
example : (match CorpusPosition.resolveAt record_3.source record_3.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_4 : Record := {
  rule := { kind := .duty, who := "个人", what := "就工资薪金、劳务报酬、稿酬、特许权使用费、经营、利息股息红利、财产租赁、财产转让及偶然等九项所得缴纳个人所得税", quote := "下列各项个人所得，应当缴纳个人所得税：", when := "", amt := "", scope := "工资、薪金所得，劳务报酬所得，稿酬所得，特许权使用费所得，经营所得，利息、股息、红利所得，财产租赁所得，财产转让所得，偶然所得", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨2, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_2 [⟨⟨Generated.IncomeTaxLaw.sec_2, "1", some 0⟩, [record_4.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_2 [1] = some record_4.source := by decide
example : (match CorpusPosition.resolveAt record_4.source record_4.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_5 : Record := {
  rule := { kind := .other, who := "纳税人", what := "适用综合所得百分之三至百分之四十五、经营所得百分之五至百分之三十五超额累进税率，以及比例税率百分之二十", quote := "综合所得，适用百分之三至百分之四十五的超额累进税率（税率表附后）；", when := "", amt := "百分之三至百分之四十五", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨3, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_3 [⟨⟨Generated.IncomeTaxLaw.sec_3, "1", some 0⟩, [record_5.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_3 [1] = some record_5.source := by decide
example : (match CorpusPosition.resolveAt record_5.source record_5.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_6 : Record := {
  rule := { kind := .exemption, who := "个人", what := "对省级以上奖金、国债和国家发行的金融债券利息、国家统一规定补贴津贴等十项个人所得免征个人所得税", quote := "下列各项个人所得，免征个人所得税：", when := "", amt := "", scope := "科学教育等奖金、国债和国家发行金融债券利息、国家统一规定补贴津贴、福利费等法定十项所得", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨4, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_4 [⟨⟨Generated.IncomeTaxLaw.sec_4, "1", some 0⟩, [record_6.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_4 [1] = some record_6.source := by decide
example : (match CorpusPosition.resolveAt record_6.source record_6.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_7 : Record := {
  rule := { kind := .permission, who := "省、自治区、直辖市人民政府", what := "对残疾、孤老人员、烈属所得或因自然灾害遭受重大损失的，规定减征个人所得税的具体幅度和期限并报同级人大常委会备案", quote := "有下列情形之一的，可以减征个人所得税，具体幅度和期限，由省、自治区、直辖市人民政府规定，并报同级人民代表大会常务委员会备案：", when := "", amt := "", scope := "", cond := ["残疾、孤老人员和烈属的所得", "因自然灾害遭受重大损失的"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨5, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_5 [⟨⟨Generated.IncomeTaxLaw.sec_5, "1", some 0⟩, [record_7.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_5 [1] = some record_7.source := by decide
example : (match CorpusPosition.resolveAt record_7.source record_7.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_8 : Record := {
  rule := { kind := .definition, who := "居民个人", what := "综合所得以每一纳税年度的收入额减除费用六万元以及专项扣除、专项附加扣除和依法确定的其他扣除后的余额为应纳税所得额", quote := "居民个人的综合所得，以每一纳税年度的收入额减除费用六万元以及专项扣除、专项附加扣除和依法确定的其他扣除后的余额，为应纳税所得额。", when := "每一纳税年度", amt := "费用六万元及专项扣除、专项附加扣除和其他扣除", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨6, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_6 [⟨⟨Generated.IncomeTaxLaw.sec_6, "1", some 0⟩, [record_8.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_6 [1] = some record_8.source := by decide
example : (match CorpusPosition.resolveAt record_8.source record_8.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_9 : Record := {
  rule := { kind := .definition, who := "纳税人", what := "劳务报酬所得、稿酬所得、特许权使用费所得以收入减除百分之二十费用后的余额为收入额，稿酬所得收入额减按百分之七十计算", quote := "劳务报酬所得、稿酬所得、特许权使用费所得以收入减除百分之二十的费用后的余额为收入额。稿酬所得的收入额减按百分之七十计算。", when := "", amt := "减除百分之二十的费用；稿酬所得收入额减按百分之七十计算", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨6, 0⟩, [2]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_6 [⟨⟨Generated.IncomeTaxLaw.sec_6, "2", some 1⟩, [record_9.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_6 [2] = some record_9.source := by decide
example : (match CorpusPosition.resolveAt record_9.source record_9.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_10 : Record := {
  rule := { kind := .permission, who := "个人", what := "将其所得对教育、扶贫、济困等公益慈善事业进行捐赠的，未超应纳税所得额百分之三十部分可以从应纳税所得额中扣除", quote := "个人将其所得对教育、扶贫、济困等公益慈善事业进行捐赠，捐赠额未超过纳税人申报的应纳税所得额百分之三十的部分，可以从其应纳税所得额中扣除；国务院规定对公益慈善事业捐赠实行全额税前扣除的，从其规定。", when := "", amt := "未超过纳税人申报的应纳税所得额百分之三十的部分", scope := "", cond := [], exc := ["国务院规定对公益慈善事业捐赠实行全额税前扣除的，从其规定"], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨6, 0⟩, [3]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_6 [⟨⟨Generated.IncomeTaxLaw.sec_6, "3", some 2⟩, [record_10.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_6 [3] = some record_10.source := by decide
example : (match CorpusPosition.resolveAt record_10.source record_10.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_11 : Record := {
  rule := { kind := .permission, who := "居民个人", what := "从中国境外取得的所得，在限额内抵免已在境外缴纳的个人所得税税额", quote := "居民个人从中国境外取得的所得，可以从其应纳税额中抵免已在境外缴纳的个人所得税税额，但抵免额不得超过该纳税人境外所得依照本法规定计算的应纳税额。", when := "", amt := "不得超过该纳税人境外所得依照本法规定计算的应纳税额", scope := "从中国境外取得的所得", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨7, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_7 [⟨⟨Generated.IncomeTaxLaw.sec_7, "1", some 0⟩, [record_11.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_7 [1] = some record_11.source := by decide
example : (match CorpusPosition.resolveAt record_11.source record_11.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_12 : Record := {
  rule := { kind := .power, who := "税务机关", what := "对不符独立交易原则、受控低税负企业不合理不分配利润或不具合理商业目的安排获取不当税收利益的，按合理方法进行纳税调整", quote := "有下列情形之一的，税务机关有权按照合理方法进行纳税调整：", when := "", amt := "", scope := "", cond := ["个人与其关联方之间的业务往来不符合独立交易原则且无正当理由", "居民个人控制或共同控制的实际税负明显偏低企业无合理经营需要不分配或减少分配利润", "个人实施其他不具有合理商业目的的安排而获取不当税收利益"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨8, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_8 [⟨⟨Generated.IncomeTaxLaw.sec_8, "1", some 0⟩, [record_12.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_8 [1] = some record_12.source := by decide
example : (match CorpusPosition.resolveAt record_12.source record_12.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_13 : Record := {
  rule := { kind := .definition, who := "所得人与支付所得的单位或者个人", what := "明确个人所得税以所得人为纳税人，以支付所得的单位或者个人为扣缴义务人", quote := "个人所得税以所得人为纳税人，以支付所得的单位或者个人为扣缴义务人。", when := "", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨9, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_9 [⟨⟨Generated.IncomeTaxLaw.sec_9, "1", some 0⟩, [record_13.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_9 [1] = some record_13.source := by decide
example : (match CorpusPosition.resolveAt record_13.source record_13.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_14 : Record := {
  rule := { kind := .duty, who := "纳税人", what := "在需要办理汇算清缴、无扣缴义务人、扣缴义务人未扣缴、取得境外所得、移居境外注销户籍等情形下依法办理纳税申报", quote := "有下列情形之一的，纳税人应当依法办理纳税申报：", when := "", amt := "", scope := "", cond := ["取得综合所得需要办理汇算清缴", "取得应税所得没有扣缴义务人", "取得应税所得且扣缴义务人未扣缴税款", "取得境外所得", "因移居境外注销中国户籍", "非居民个人在中国境内从两处以上取得工资、薪金所得"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨10, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_10 [⟨⟨Generated.IncomeTaxLaw.sec_10, "1", some 0⟩, [record_14.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_10 [1] = some record_14.source := by decide
example : (match CorpusPosition.resolveAt record_14.source record_14.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_15 : Record := {
  rule := { kind := .procedure, who := "居民个人与扣缴义务人", what := "居民个人综合所得按年计算，有扣缴义务人的按月或按次预扣预缴，需要办理汇算清缴的在次年三月一日至六月三十日内办理", quote := "居民个人取得综合所得，按年计算个人所得税；有扣缴义务人的，由扣缴义务人按月或者按次预扣预缴税款；需要办理汇算清缴的，应当在取得所得的次年三月一日至六月三十日内办理汇算清缴。", when := "取得所得的次年三月一日至六月三十日内", amt := "", scope := "", cond := ["居民个人取得综合所得"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨11, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_11 [⟨⟨Generated.IncomeTaxLaw.sec_11, "1", some 0⟩, [record_15.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_11 [1] = some record_15.source := by decide
example : (match CorpusPosition.resolveAt record_15.source record_15.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_16 : Record := {
  rule := { kind := .duty, who := "扣缴义务人", what := "居民个人提供专项附加扣除信息的，按月预扣预缴税款时应当按照规定予以扣除，不得拒绝", quote := "居民个人向扣缴义务人提供专项附加扣除信息的，扣缴义务人按月预扣预缴税款时应当按照规定予以扣除，不得拒绝。", when := "按月预扣预缴税款时", amt := "", scope := "", cond := ["居民个人向扣缴义务人提供专项附加扣除信息"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨11, 0⟩, [2]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_11 [⟨⟨Generated.IncomeTaxLaw.sec_11, "2", some 1⟩, [record_16.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_11 [2] = some record_16.source := by decide
example : (match CorpusPosition.resolveAt record_16.source record_16.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_17 : Record := {
  rule := { kind := .procedure, who := "纳税人", what := "取得经营所得按年计算个人所得税，按月或按季终了后十五日内预缴申报，次年三月三十一日前办理汇算清缴", quote := "纳税人取得经营所得，按年计算个人所得税，由纳税人在月度或者季度终了后十五日内向税务机关报送纳税申报表，并预缴税款；在取得所得的次年三月三十一日前办理汇算清缴。", when := "月度或者季度终了后十五日内；取得所得的次年三月三十一日前", amt := "", scope := "", cond := ["取得经营所得"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨12, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_12 [⟨⟨Generated.IncomeTaxLaw.sec_12, "1", some 0⟩, [record_17.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_12 [1] = some record_17.source := by decide
example : (match CorpusPosition.resolveAt record_17.source record_17.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_18 : Record := {
  rule := { kind := .duty, who := "纳税人", what := "取得应税所得没有扣缴义务人的，向税务机关报送纳税申报表并缴纳税款", quote := "纳税人取得应税所得没有扣缴义务人的，应当在取得所得的次月十五日内向税务机关报送纳税申报表，并缴纳税款。", when := "取得所得的次月十五日内", amt := "", scope := "", cond := ["取得应税所得没有扣缴义务人"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨13, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_13 [⟨⟨Generated.IncomeTaxLaw.sec_13, "1", some 0⟩, [record_18.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_13 [1] = some record_18.source := by decide
example : (match CorpusPosition.resolveAt record_18.source record_18.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_19 : Record := {
  rule := { kind := .duty, who := "扣缴义务人", what := "将每月或者每次预扣、代扣的税款缴入国库，并向税务机关报送扣缴个人所得税申报表", quote := "扣缴义务人每月或者每次预扣、代扣的税款，应当在次月十五日内缴入国库，并向税务机关报送扣缴个人所得税申报表。", when := "次月十五日内", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨14, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_14 [⟨⟨Generated.IncomeTaxLaw.sec_14, "1", some 0⟩, [record_19.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_14 [1] = some record_19.source := by decide
example : (match CorpusPosition.resolveAt record_19.source record_19.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_20 : Record := {
  rule := { kind := .duty, who := "税务机关、登记机构与市场主体登记机关", what := "个人转让不动产或股权办理转移、变更登记时，税务机关核验应缴税款，登记机构应当查验个人所得税完税凭证", quote := "个人转让不动产的，税务机关应当根据不动产登记等相关信息核验应缴的个人所得税，登记机构办理转移登记时，应当查验与该不动产转让相关的个人所得税的完税凭证。个人转让股权办理变更登记的，市场主体登记机关应当查验与该股权交易相关的个人所得税的完税凭证。", when := "", amt := "", scope := "", cond := ["个人转让不动产办理转移登记或者个人转让股权办理变更登记"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨15, 0⟩, [2]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_15 [⟨⟨Generated.IncomeTaxLaw.sec_15, "2", some 1⟩, [record_20.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_15 [2] = some record_20.source := by decide
example : (match CorpusPosition.resolveAt record_20.source record_20.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_21 : Record := {
  rule := { kind := .procedure, who := "纳税人", what := "各项所得计算以人民币为单位，人民币以外的货币按人民币汇率中间价折合成人民币缴纳税款", quote := "各项所得的计算，以人民币为单位。所得为人民币以外的货币的，按照人民币汇率中间价折合成人民币缴纳税款。", when := "", amt := "", scope := "各项所得", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨16, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_16 [⟨⟨Generated.IncomeTaxLaw.sec_16, "1", some 0⟩, [record_21.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_16 [1] = some record_21.source := by decide
example : (match CorpusPosition.resolveAt record_21.source record_21.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_22 : Record := {
  rule := { kind := .right, who := "扣缴义务人", what := "按照所扣缴的税款获得百分之二的手续费", quote := "对扣缴义务人按照所扣缴的税款，付给百分之二的手续费。", when := "", amt := "所扣缴税款的百分之二", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨17, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_17 [⟨⟨Generated.IncomeTaxLaw.sec_17, "1", some 0⟩, [record_22.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_17 [1] = some record_22.source := by decide
example : (match CorpusPosition.resolveAt record_22.source record_22.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_23 : Record := {
  rule := { kind := .power, who := "国务院", what := "规定对储蓄存款利息所得开征、减征、停征个人所得税及其具体办法，并报全国人大常委会备案", quote := "对储蓄存款利息所得开征、减征、停征个人所得税及其具体办法，由国务院规定，并报全国人民代表大会常务委员会备案。", when := "", amt := "", scope := "储蓄存款利息所得", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨18, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_18 [⟨⟨Generated.IncomeTaxLaw.sec_18, "1", some 0⟩, [record_23.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_18 [1] = some record_23.source := by decide
example : (match CorpusPosition.resolveAt record_23.source record_23.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_24 : Record := {
  rule := { kind := .penalty, who := "纳税人、扣缴义务人和税务机关及其工作人员", what := "违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规追究法律责任", quote := "纳税人、扣缴义务人和税务机关及其工作人员违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规的规定追究法律责任。", when := "", amt := "", scope := "", cond := ["违反本法规定"], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨19, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_19 [⟨⟨Generated.IncomeTaxLaw.sec_19, "1", some 0⟩, [record_24.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_19 [1] = some record_24.source := by decide
example : (match CorpusPosition.resolveAt record_24.source record_24.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_25 : Record := {
  rule := { kind := .procedure, who := "税务机关、纳税人与扣缴义务人", what := "个人所得税的征收管理依照本法和《中华人民共和国税收征收管理法》的规定执行", quote := "个人所得税的征收管理，依照本法和《中华人民共和国税收征收管理法》的规定执行。", when := "", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨20, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_20 [⟨⟨Generated.IncomeTaxLaw.sec_20, "1", some 0⟩, [record_25.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_20 [1] = some record_25.source := by decide
example : (match CorpusPosition.resolveAt record_25.source record_25.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_26 : Record := {
  rule := { kind := .power, who := "国务院", what := "根据本法制定实施条例", quote := "国务院根据本法制定实施条例。", when := "", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨21, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_21 [⟨⟨Generated.IncomeTaxLaw.sec_21, "1", some 0⟩, [record_26.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_21 [1] = some record_26.source := by decide
example : (match CorpusPosition.resolveAt record_26.source record_26.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_27 : Record := {
  rule := { kind := .effect, who := "本法", what := "确定本法自公布之日起施行", quote := "本法自公布之日起施行。", when := "自公布之日起", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"income_tax_law", "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3", ⟨22, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.IncomeTaxLaw.sec_22 [⟨⟨Generated.IncomeTaxLaw.sec_22, "1", some 0⟩, [record_27.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.IncomeTaxLaw.sec_22 [1] = some record_27.source := by decide
example : (match CorpusPosition.resolveAt record_27.source record_27.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_28 : Record := {
  rule := { kind := .definition, who := "用人单位与劳动者", what := "界定无固定期限劳动合同为约定无确定终止时间的劳动合同", quote := "无固定期限劳动合同，是指用人单位与劳动者约定无确定终止时间的劳动合同。", when := "", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨14, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_14 [⟨⟨Generated.LaborContractLaw.sec_14, "1", some 0⟩, [record_28.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_14 [1] = some record_28.source := by decide
example : (match CorpusPosition.resolveAt record_28.source record_28.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_29 : Record := {
  rule := { kind := .duty, who := "用人单位", what := "在连续工作满十年等法定情形下，劳动者提出或者同意续订、订立劳动合同时应当订立无固定期限劳动合同", quote := "有下列情形之一，劳动者提出或者同意续订、订立劳动合同的，除劳动者提出订立固定期限劳动合同外，应当订立无固定期限劳动合同：", when := "", amt := "", scope := "", cond := ["劳动者在该用人单位连续工作满十年", "用人单位初次实行劳动合同制度或国有企业改制重新订立合同时劳动者连续工作满十年且距法定退休年龄不足十年", "连续订立二次固定期限劳动合同且劳动者没有本法第三十九条和第四十条第一项、第二项规定情形而续订劳动合同"], exc := ["劳动者提出订立固定期限劳动合同"], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨14, 0⟩, [2]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_14 [⟨⟨Generated.LaborContractLaw.sec_14, "2", some 1⟩, [record_29.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_14 [2] = some record_29.source := by decide
example : (match CorpusPosition.resolveAt record_29.source record_29.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_30 : Record := {
  rule := { kind := .effect, who := "用人单位与劳动者", what := "用人单位自用工之日起满一年不与劳动者订立书面劳动合同的，视为双方已订立无固定期限劳动合同", quote := "用人单位自用工之日起满一年不与劳动者订立书面劳动合同的，视为用人单位与劳动者已订立无固定期限劳动合同。", when := "自用工之日起满一年", amt := "", scope := "", cond := ["用人单位不与劳动者订立书面劳动合同"], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨14, 0⟩, [3]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_14 [⟨⟨Generated.LaborContractLaw.sec_14, "3", some 2⟩, [record_30.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_14 [3] = some record_30.source := by decide
example : (match CorpusPosition.resolveAt record_30.source record_30.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_31 : Record := {
  rule := { kind := .prohibition, who := "用人单位与劳动者", what := "按劳动合同期限分档限制试用期上限不得超过一个月、二个月或者六个月", quote := "劳动合同期限三个月以上不满一年的，试用期不得超过一个月；劳动合同期限一年以上不满三年的，试用期不得超过二个月；三年以上固定期限和无固定期限的劳动合同，试用期不得超过六个月。", when := "", amt := "分别不得超过一个月、二个月、六个月", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨19, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_19 [⟨⟨Generated.LaborContractLaw.sec_19, "1", some 0⟩, [record_31.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_19 [1] = some record_31.source := by decide
example : (match CorpusPosition.resolveAt record_31.source record_31.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_32 : Record := {
  rule := { kind := .prohibition, who := "同一用人单位与同一劳动者", what := "只能约定一次试用期", quote := "同一用人单位与同一劳动者只能约定一次试用期。", when := "", amt := "一次", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨19, 0⟩, [2]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_19 [⟨⟨Generated.LaborContractLaw.sec_19, "2", some 1⟩, [record_32.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_19 [2] = some record_32.source := by decide
example : (match CorpusPosition.resolveAt record_32.source record_32.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_33 : Record := {
  rule := { kind := .prohibition, who := "用人单位与劳动者", what := "以完成一定工作任务为期限或者期限不满三个月的劳动合同不得约定试用期", quote := "以完成一定工作任务为期限的劳动合同或者劳动合同期限不满三个月的，不得约定试用期。", when := "", amt := "", scope := "", cond := ["以完成一定工作任务为期限的劳动合同", "劳动合同期限不满三个月"], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨19, 0⟩, [3]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_19 [⟨⟨Generated.LaborContractLaw.sec_19, "3", some 2⟩, [record_33.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_19 [3] = some record_33.source := by decide
example : (match CorpusPosition.resolveAt record_33.source record_33.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_34 : Record := {
  rule := { kind := .effect, who := "用人单位与劳动者", what := "试用期包含在劳动合同期限内；仅约定试用期的，试用期不成立，该期限为劳动合同期限", quote := "试用期包含在劳动合同期限内。劳动合同仅约定试用期的，试用期不成立，该期限为劳动合同期限。", when := "", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨19, 0⟩, [4]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_19 [⟨⟨Generated.LaborContractLaw.sec_19, "4", some 3⟩, [record_34.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_19 [4] = some record_34.source := by decide
example : (match CorpusPosition.resolveAt record_34.source record_34.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_35 : Record := {
  rule := { kind := .prohibition, who := "用人单位", what := "支付劳动者在试用期的工资不得低于本单位相同岗位最低档工资或者劳动合同约定工资的百分之八十，并不得低于当地最低工资标准", quote := "劳动者在试用期的工资不得低于本单位相同岗位最低档工资或者劳动合同约定工资的百分之八十，并不得低于用人单位所在地的最低工资标准。", when := "试用期", amt := "不低于本单位相同岗位最低档工资或者约定工资的百分之八十，且不低于用人单位所在地最低工资标准", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨20, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_20 [⟨⟨Generated.LaborContractLaw.sec_20, "1", some 0⟩, [record_35.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_20 [1] = some record_35.source := by decide
example : (match CorpusPosition.resolveAt record_35.source record_35.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_36 : Record := {
  rule := { kind := .permission, who := "用人单位", what := "在医疗期满不能工作、培训调岗后仍不胜任或客观情况重大变化协商未成时，提前三十日书面通知或额外支付一个月工资后解除劳动合同", quote := "有下列情形之一的，用人单位提前三十日以书面形式通知劳动者本人或者额外支付劳动者一个月工资后，可以解除劳动合同：", when := "提前三十日以书面形式通知劳动者本人或者额外支付劳动者一个月工资后", amt := "", scope := "", cond := ["劳动者患病或者非因工负伤在规定医疗期满后不能从事原工作也不能从事另行安排的工作", "劳动者不能胜任工作且经培训或者调整工作岗位仍不能胜任", "劳动合同订立时所依据的客观情况发生重大变化致使无法履行且协商未能达成变更协议"], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨40, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_40 [⟨⟨Generated.LaborContractLaw.sec_40, "1", some 0⟩, [record_36.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_40 [1] = some record_36.source := by decide
example : (match CorpusPosition.resolveAt record_36.source record_36.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_37 : Record := {
  rule := { kind := .duty, who := "用人单位", what := "按劳动者在本单位工作的年限向劳动者支付经济补偿", quote := "经济补偿按劳动者在本单位工作的年限，每满一年支付一个月工资的标准向劳动者支付。六个月以上不满一年的，按一年计算；不满六个月的，向劳动者支付半个月工资的经济补偿。", when := "", amt := "每满一年支付一个月工资；六个月以上不满一年按一年计算；不满六个月支付半个月工资", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨47, 0⟩, [1]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_47 [⟨⟨Generated.LaborContractLaw.sec_47, "1", some 0⟩, [record_37.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_47 [1] = some record_37.source := by decide
example : (match CorpusPosition.resolveAt record_37.source record_37.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_38 : Record := {
  rule := { kind := .duty, who := "用人单位", what := "劳动者月工资高于本地区上年度职工月平均工资三倍的，按职工月平均工资三倍标准及最高不超过十二年的年限支付经济补偿", quote := "劳动者月工资高于用人单位所在直辖市、设区的市级人民政府公布的本地区上年度职工月平均工资三倍的，向其支付经济补偿的标准按职工月平均工资三倍的数额支付，向其支付经济补偿的年限最高不超过十二年。", when := "", amt := "按职工月平均工资三倍的数额支付，年限最高不超过十二年", scope := "", cond := ["劳动者月工资高于用人单位所在直辖市、设区的市级人民政府公布的本地区上年度职工月平均工资三倍"], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨47, 0⟩, [2]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_47 [⟨⟨Generated.LaborContractLaw.sec_47, "2", some 1⟩, [record_38.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_47 [2] = some record_38.source := by decide
example : (match CorpusPosition.resolveAt record_38.source record_38.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

def record_39 : Record := {
  rule := { kind := .definition, who := "用人单位与劳动者", what := "界定第四十七条所称月工资为劳动者在劳动合同解除或者终止前十二个月的平均工资", quote := "本条所称月工资是指劳动者在劳动合同解除或者终止前十二个月的平均工资。", when := "劳动合同解除或者终止前十二个月", amt := "", scope := "", cond := [], exc := [], refs := [] }
  source := ⟨"labor_contract_law", "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428", ⟨47, 0⟩, [3]⟩
  targets := []
  asOf := 20261212
  schema := "cnlaw.norm.v1"
  model := "gemini-flash-norm-pilot"
  prompt := "cnlaw-norm-extract-v1.0"
  externalFacts := [] }
example : (Coverage.mk Generated.LaborContractLaw.sec_47 [⟨⟨Generated.LaborContractLaw.sec_47, "3", some 2⟩, [record_39.rule], true⟩] []).ok = true := by decide
example : TextPosition.ofPath? Generated.corpusDigest? Generated.LaborContractLaw.sec_47 [3] = some record_39.source := by decide
example : (match CorpusPosition.resolveAt record_39.source record_39.asOf with | .determined .inForce _ => true | _ => false) = true := by decide

end CnLaw.OfflineNormBatch
