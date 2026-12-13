# 最高人民法院指导性案例回放校准指南

[逐案校准报告](../reports/guiding_case_calibration.md) · [机器索引（JSON）](../results/guiding_case_calibration/replays.json) · [司法解释条号对照](judicial-links.md) · [English](en/guiding-case-calibration.md)

把法律条文写进 Lean 4 证明内核，只是科学立法与法律形式化验证的前半程。条文在纸面上看似严丝合缝，一落到真实纠纷的复杂事实里，往往会出现三类意想不到的考验：第一，把普通人的常理直觉或形式标签直接塞进模型，会不会触发“看似符合法条字面、实则违背司法裁判”的假阳性？第二，法条留给法官综合权衡的开放概念（如“利用交易机会”“有继续危害社会可能”“实质竞争关系”），我们的模型是否足够诚实，没有越俎代庖？第三，当两部不同部门法在同一案情里交汇时，是否会碰撞出条文之间真实的起算点张力？

为了系统回答这些问题，本套件选取了最高人民法院公开发布、处于公有领域的 **12 件里程碑指导性案例**（跨 2011 年第 1 批至 2023 年第 39 批，与既有 [`guiding_cases_labor_and_time_effect.lean`](../scripts/judgments/guiding_cases_labor_and_time_effect.lean) 已回放的第 18 号、第 183 号零重叠），覆盖**民商事（合同、公司、担保、破产与建工、知识产权）、劳动与社会保障、行政与立法法、刑事与刑事程序**四大领域，将官方“裁判要点”与生效判决核心事实匿名编码后，**直接导入并运行仓库现有的 15 个 `CnLaw/Semantics/` 实定法语义模块**，共由 Lean 4.36.0 内核验证 **37 条校准定理**（零 `sorry`、零自定义公理、严格限定标准逻辑公理集）。

## 四类诚实的校准结论

指导性案例校准不是为了给模型“凑满分”，而是为了把模型能证明什么、不能证明什么、在哪里必须收紧前提说清楚。每件案例均严格归入以下四类结论之一：

1. **`model_confirmed`（模型吻合，5 件：第 5 号、第 15 号、第 40 号、第 54 号、第 219 号）**：实定法语义模型（其中多件指导性案例本身已被后续修法或司法解释成文化）在输入裁判核心事实后，与最高法生效裁判结果及反向对照组完全一致。
2. **`scope_refined`（边界校准 / 防假阳性，3 件：第 6 号、第 28 号、第 179 号）**：回放证明若仅凭字面或形式标签机械喂入参数，就会复现真实的一审误判或严重假阳性；引入指导性案例确立的实质前置条件或历史演进口径后，模型输出立即与生效裁判收敛。
3. **`discretion_boundary_confirmed`（裁量边界确认，3 件：第 1 号、第 63 号、第 190 号）**：模型在输入法院认定的开放性事实后精确复现裁判结论，同时以对照定理证明翻转该单一开放性事实即翻转最终结果——说明这部分判断天然属于法官自由裁量与证据综合评估，形式模型应当显式留作外部输入而非擅自替代。
4. **`statutory_tension_evidenced`（跨法张力实证，1 件：第 73 号）**：在同一案情下联合运行两部法律的实定法模块时，不仅实证了不同起算点口径的正面冲突，还暴露了真实破产实务与单法模型时序守卫之间的衔接盲区。

## 最具启发性的四组实战发现

### 1. 防假阳性：第三方垫付工资 ≠ 行为人立案前补发（指导性案例第 28 号）

在[胡克金拒不支付劳动报酬案](../reports/guiding_case_calibration.md#指导性案例第-28-号胡克金拒不支付劳动报酬案)中，无资质包工头拖欠民工工资 12 万余元并逃匿，公安机关刑事立案前四天，工程总承包商代为垫付了全部欠薪。如果调用方只看“立案前民工已经拿到钱”，就把 `UnpaidWagesSentencing` 的补救阶段填成 `.beforeCriminalFiling`，模型就会顺着法释〔2013〕3 号第 6 条给出 `some .mayTreatAsNotCrime`（可以不作为犯罪处理）——这是一个典型的**形式化假阳性**。

指导性案例第 28 号明确划清了主体的边界：第三方垫付只能减轻社会危害，绝不免除逃匿行为人本人的刑事责任。将输入严格限定为“行为人本人清偿”后，输出立即收紧为 `some .unavailable`，既保留了司法解释的精确分支，又为下游调用方钉牢了防误用护栏。

### 2. 防假阳性：写清岗位与薪资的书面合作协议 ≠ 未签劳动合同（指导性案例第 179 号）

在[聂美兰诉林氏兄弟公司案](../reports/guiding_case_calibration.md#指导性案例第-179-号聂美兰诉北京林氏兄弟文化有限公司确认劳动关系案)中，双方入职当日签订了名为《合作设立茶叶经营项目的协议》的书面文件，内含岗位与月薪 1 万元等核心条款。一审因文件标题不是“劳动合同”，判付 11 个月未签书面劳动合同二倍工资差额 10.3 万余元；二审改判撤销。

当我们把同一套 2016–2017 年格里高利日历喂入 `FirstHireDoubleWage.assess` 时，若按形式主义填 `signedOn = none`，模型精确复现了被二审撤销的一审结论（`.payable ⟨11, []⟩`）；按指导性案例第 179 号的实质定性填入入职签约日 `some 736062` 后，输出立刻归零为 `.noPeriod`。这证明模型本身算术无误，但“什么是已签订的书面劳动合同”必须在进入算术内核前完成实质法学定性。

### 3. 跨法张力：破产视为解除碰上建工价款优先受偿权（指导性案例第 73 号）

在[通州建总诉安徽天宇化工案](../reports/guiding_case_calibration.md#指导性案例第-73-号通州建总集团有限公司诉安徽天宇化工有限公司别除权纠纷案)中，我们把 `BankruptcyContracts`（《企业破产法》第 18 条）与 `ConstructionPricePriority`（《民法典》第 807 条及建工解释一第 41 条）拼接在同一条时间线上回放，一次发现了两层真实张力：

- **起算点跨法冲突**：涉案工程 2007-03-01 约定竣工但因欠款停工未完工，2011-08-26 发包人进入破产，承包人于 2011-10-10（受理后第 45 日）申报优先权。若按原约定竣工日起算，无论旧批复 6 个月还是现行 18 个月均已逾期（`.deniedExpired`）；按破产解除基准起算则两套口径均支持（`.supported`）。
- **破产期提前申报的接口盲区**：管理人两个月沉默解除的法定届满日是 2011-10-26（受理后第 61 日），而承包人在第 45 日就已向管理人申报优先权。若机械把第 61 日填入 `payableDay`，`ConstructionPricePriority` 会触发 `exDay < payDay` 守卫并返回 `.undeterminedMissingDates`——真实记录了破产债权申报时序与普通建工优先权模型之间的细微错位。

### 4. 精确到分的正面吻合与开放裁量守护（指导性案例第 219 号、第 1 号、第 63 号、第 190 号）

- 在**指导性案例第 219 号**（技术秘密 5 倍惩罚性赔偿案）中，`IpPunitiveDamages.computePunitiveAward` 面对 600 万元侵权获利基数、顶格 5 倍与 40 万元合理开支，精确导出 **3,000 万元赔偿额 + 40 万元合理开支 = 3,040 万元**，与最高法终审判决一分不差；同时证明传统“1+5=6 倍”口径会被第 12 条上限截断至 5 倍，且若误将 40 万元合理开支混入基数再乘以 5 倍，会凭空多算 160 万元。
- 在**指导性案例第 1 号**（居间“跳单”）、**第 63 号**（强制医疗“继续危害社会可能”）与**第 190 号**（万得诉前员工入职哔哩哔哩竞业限制）中，三个模型都没有试图用硬编码规则取代法官——它们在输入法院事实认定后准确输出裁判结论，并分别通过对照定理显式标明：多中介房源的因果利用判断、精神疾病患者未来社会危险性的综合评估、两家科技企业脱离营业执照字面后的实质市场竞争关系，都是应当留给审理者的开放纹理边界。

## 12 件指导性案例总览

| 案号 | 批次与生效裁判 | 领域 | 对接 `CnLaw/Semantics/` 模块 | 校准结论 | Lean 定理数 |
| --- | --- | --- | --- | --- | ---: |
| 指导性案例第 1 号 | 2011 年第 1 批（之一）· `(2009)沪二中民二(民)终字第1508号` | 民商事 · 合同 | `BrokerJumpClause` | `discretion_boundary_confirmed` | 3 |
| 指导性案例第 15 号 | 2013 年第 4 批（之三）· `(2011)苏商终字第0107号` | 民商事 · 公司 | `CompanyVeil` | `model_confirmed` | 4 |
| 指导性案例第 54 号 | 2015 年第 11 批（之二）· `(2013)皖民二终字第00261号` | 民商事 · 担保 | `SecurityDeposit` | `model_confirmed` | 3 |
| 指导性案例第 73 号 | 2017 年第 15 批（之四）· `(2014)皖民一终字第00054号` | 民商事 · 破产 × 建工 | `BankruptcyContracts`、`ConstructionPricePriority` | `statutory_tension_evidenced` | 4 |
| 指导性案例第 219 号 | 2023 年第 39 批（之三）· `(2019)最高法知民终562号` | 民商事 · 知识产权 | `IpPunitiveDamages` | `model_confirmed` | 4 |
| 指导性案例第 40 号 | 2014 年第 9 批（之三）· `(2005)津高行终字第0034号` | 劳动社保 · 工伤认定 | `WorkActivity` | `model_confirmed` | 3 |
| 指导性案例第 179 号 | 2022 年第 32 批（之一）· `(2018)京01民终5911号` | 劳动社保 · 劳动合同 | `FirstHireDoubleWage` | `scope_refined` | 3 |
| 指导性案例第 190 号 | 2022 年第 34 批（之二）· `(2021)沪01民终12282号` | 劳动社保 · 竞业限制 | `Noncompete`、`NoncompeteCompensation` | `discretion_boundary_confirmed` | 3 |
| 指导性案例第 5 号 | 2012 年第 2 批（之一）· `(2009)金行初字第0027号` | 行政 · 立法法与规章 | `Legislation.Conflict`、`Legislation.Rules` | `model_confirmed` | 2 |
| 指导性案例第 6 号 | 2012 年第 2 批（之二）· `(2006)成行终字第228号` | 行政 · 行政处罚听证 | `PenaltyHearing` | `scope_refined` | 3 |
| 指导性案例第 28 号 | 2014 年第 7 批（之二）· `(2011)双流刑初字第544号` | 刑事 · 拒不支付劳动报酬 | `UnpaidWagesSentencing` | `scope_refined` | 3 |
| 指导性案例第 63 号 | 2016 年第 13 批（之三）· `(2013)武侯刑强初字第1号` | 刑事程序 · 强制医疗 | `CompulsoryMedical` | `discretion_boundary_confirmed` | 2 |

## 本地复现与全量核验

三个纯 Lean 4.36.0 校准文件均位于 `scripts/judgments/` 下，已被仓库主核验脚本 `scripts/verify.py` 自动纳管。在仓库根目录运行以下命令，即可逐案执行 Lean 4 核验并跑通一致性与公理审计单测：

```sh
lake env lean --run scripts/judgments/guiding_cases_civil_commercial_calibration.lean
lake env lean --run scripts/judgments/guiding_cases_labor_social_calibration.lean
lake env lean --run scripts/judgments/guiding_cases_admin_criminal_calibration.lean
python3 -m unittest discover -s scripts/tests -p test_guiding_case_calibration.py
```

每件案例的完整案情对照、历史条文与现行法映射及定理清单，请参阅[逐案校准报告](../reports/guiding_case_calibration.md)；机器可读的结构化索引见 [`results/guiding_case_calibration/replays.json`](../results/guiding_case_calibration/replays.json)。
