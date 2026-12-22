# 语料版本、内核原语与 NormVerify 架构参考

> **文档定位**：本文件集中收录从 [`docs/developer-guide.md`](developer-guide.md) 拆出的语料对账、版本定位、通用内核原语（组织/地域/公历/有理数瀑布）以及 `NormVerify` 逐条原文—规则核验的深度实现细则，遵循渐进式披露原则——首次配置开发环境的新贡献者请先读 [`docs/developer-guide.md`](developer-guide.md)，仅在改动语料解析器、通用内核或 `NormVerify` 门禁时按需查阅本参考。[English Reference](en/corpus-and-kernel-internals.md)

## 重现 2026 年 3 月 12 日全国法律目录对账

全国人大目录收录宪法一件及八个部门的法律，按原顺序分别为 56、24、81、68、30、36、4、10 件，合计 310 件。附件和历次宪法修正案随所属正文登记。补充表列出各文本施行日期，部分日期晚于目录当日。目录第 27 至 36 项生态环境法律的废止脚注按法名登记，2026 年 8 月 15 日与《生态环境法典》第 1242 条一致。目录成员资格、施行日期和十二月镜像所见文本是三个独立事实。[全国人大目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf) · [政府转载的日期表](https://www.yjx.gov.cn/yjxzfxxgk/yjxwhlygdhtyjzfwj/20260424/1659706.html)

运行 `python3 scripts/statute_catalog.py --check` 可离线复现[目录与双向差异](../reports/statute_catalog_20260312.json)。对照范围是固定提交的 `宪法`、`法律` 和 `决定`。镜像中 521 个条目包括单文件决定和整部法律目录。同名候选并列待核，已复核的三个名称差异及依据载于[来源登记](../corpus/catalog/sources.json)。匹配结果中有 168 件施行日期相同，130 件缺少可对比日期，4 件日期不同，另 8 件在后来的镜像中有废止标记，其中 4 件保有旧版条文，完整性待核，4 件仅有告示。日期相同只证明元数据相符；镜像独有条目也可能来自两个快照的时间差。

核对实际文件时，将镜像检出到 `8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f`，保留上述三个目录，再运行 `python3 scripts/statute_catalog.py --mirror /path/to/china-law --check`。目录型文本按相对文件名及正文的 SHA-256 摘要排序，保留附录、序言与插入条号。单文件决定锁定元数据头以下的正文。单独重建官方清单时，用 `pdftotext -raw` 提取上述 PDF，将结果和日期表 HTML 传给 `python3 scripts/npc_catalog.py npc.txt dates.html`。两个输入清单的摘要与来源一并登记。

## 固定引用所用的文本版本

`CnLaw.CorpusPosition.pin` 接收已有的 `Loc`，在生成骨架中查找条号及款位，返回含语料 ID、清单 SHA-256、`ArticleId` 和条内路径的 `TextPosition`。刑法第十七条之一的条号是 `(.inserted 17 1)`、路径为 `[]`；第十七条第一款的条号是普通编号 `17`（即 `ArticleId.ordinary 17`）、路径为 `[1]`。无编号正文使用 `ArticleId.body`。民航第91.03条使用 `(.dotted 91 "03")`，不能写作第91条之三或浮点数。

`CorpusPosition.resolveAt` 按指定日期查询条、款、项、目及任意更深位置的文本效力（与个案时际适用分离）。查询前先核验快照 SHA-256 摘要与骨架结构存在性，再按最具体作用域匹配，并默认强制下级有效区间受限于所有覆盖它的上级窗口（无依据的提前施行或超期终止一律返回 `conflict`；确有特别施行或保留效力依据的，通过 `CorpusPosition.resolveAtWith` 传入由独立规则/权限层核验的 `BoundaryException`，内核不把任意来源字符串当作授权）。法律整体的施行与终止效力通过显式 `inherited` 依据继承到未另有规定的子条款，局部提前废止、延迟施行等不冲突规则精确覆盖目标子树而不波及同法其他条款，明确区分 `notYetInForce`、`inForce`、`superseded`、`repealed`、`expired`、`unknown`（含摘要未核验、节点不存在、缺少时间数据）与 `conflict`。例如《个人所得税法实施条例》第 6 条第 1 款第 5 项第 4 目（`[1, 5, 4]`）显式继承条例整体生效窗；《劳动争议司法解释（一）》第 32 条第 1 款自 2025 年 9 月 1 日起为 `repealed`（直接记录），第 2 款与条文本身仍继承 `inForce`。旧版条/款适配器保留为 `CorpusPosition.resolveLegacyAt`。[接口与机检算例](../CnLaw/Semantics/Shared/LookupProvisionGenerated.lean)

`CorpusPosition.pinPath` 在现行或历史文本中校验完整路径。例如《个人所得税法实施条例》第六条第一款第五项第四目的路径为 `[1, 5, 4]`，同项第五目返回空。生成器读取原文所印的项、目编号；“前条”按本版正文顺序解析。普通、增设、点号及无编号正文共用 `ArticleId`。旧双字段 `⟨17, 0⟩` / `⟨17, 1⟩` 仅为存量编译兼容，内部不保存「之零」。新增或修改的 Semantics 使用普通数字、`ArticleId.ordinary`、`ArticleId.inserted` 或 `ArticleId.dotted`；门禁根据编译后的 `ArticleId.mk` 引用拒绝旧构造，不按双元素括号猜测。旧 `ArticleKey` 是已弃用别名，不是第二套类型。旧的 Python 整数键及 Lean `Loc` 仍可使用；点号向旧数字期间定位投影返回 none。

点号条文试点使用 [CCAR-91-R4](https://xxgk.mot.gov.cn/2020/gz/202201/t20220129_3639033.html)（交通运输部令 2022 年第 3 号，2022-07-01 施行）A 章前三个条号。原样显示用 `header_raw`，反查键 `91.3` 与 `91_3` 不同。`ArticleMap` 只容纳一个语料版本的一个区段。`Coverage` 单独登记已核验的原文序列、确知未使用的号码和不适用位置。缺证、跨段或漏解析时，“前条”保留待核原因。明示保留的位置仍是结构前驱，只有 `predecessors(..., live_only=True)` 跳过保留、无正文及标明不适用的位置。既有完整民法典各编及公司法按清单校验文件与条号范围。

`scripts/verify.py` 将试点与隔离夹具送入 Lean `ArticleSpan.previous?` 交叉核对。`ArticleSpan`、`Sec.articleId`、法源和 `TextPosition` 共用统一身份；点号键保留点后完整数字串，不能向数字增设后缀降级。试点不把节选写入正式语料、沿革表或全库索引，不推定点号区间。 完整点号语料入库仍需审定的版内顺序和生成证明；当前数值型骨架及期间定位管线拒绝点号输入，不臆造连续性。兼容承诺仅覆盖现有数值构造及查询，不覆盖旧字段投影和旧 `ArticleKey` 构造器模式匹配。无编号正文不能再带增设号或点号；旧裸构造可能表达无效组合，不属于有效法源。[2018 年修改决定](https://www.caac.gov.cn/PHONE/XXGK_17/XXGK/MHGZ/201812/t20181219_193583.html)（第 40 号令，附件第 1–3 页，第二至四项）仅用于核对 2019-01-01 新增 91.400 和仍按 91.703、91.707 修改的历史边界。

[“前条”的 Lean 证明](../CnLaw/Kernel/ArticleSpanOrder.lean)适用于任意长度的区段。`ArticleSpan.OrderMatches` 要求版本和区段标识非空、条号无重复，且外部清单的标识和全部条号顺序与输入一致。`previous_structural_iff` 说明默认取紧邻位置，`previous_live_iff` 说明显式指定 `liveOnly = true` 时取前方最近的 `.inForce` 位置。筛选只看候选位置的状态。`previous_eq_none_iff` 列出全部空值情形，包括核对失败、目标条号不在区段内、目标之前没有合格位置。原件完整性和状态标注仍需独立核验。

并列条款引用支持“、”“和”“或者”“以及”“及”；省略条号的后续款位沿用最近的条号，遇到新法律名称则重新确定目标文本。例如建设工程施工合同解释（一）第 1 条第 2 款的引用链同时指向民法典第 153 条第 1 款和第 791 条第 2、3 款。[最高人民法院原文](https://www.court.gov.cn/zixun/xiangqing/282111.html)

相对款引用“前两款”“前三款”等按同条内紧邻在前的款展开；前序款数不足时保留未解析诊断，不截短范围或伪造有效引用。项中的引用沿用该项所属款的位置。解析器同时识别全角 `（一）` 与半角 `(一)` 项号，项仍归入前面的款。例如合同编通则解释第 16 条应为 3 款，第 1 款含 5 项，第 3 款“前两款”指向第 1、2 款。[最高人民法院原文](https://www.court.gov.cn/zixun/xiangqing/419382.html)

司法解释中与项号同形的小节标题由来源清单的 `section_headings` 明确记录原文和后继条号，解析时排除于条文款项之外。例如担保制度解释第 37、46、53 条前的三个小节标题，不能生成第 36 条 `[4, 1]`、第 45 条 `[3, 2]` 或第 52 条 `[2, 3]` 的项目路径。单文件语料要求登记标题完整且唯一，下一条必须匹配；逐条目录允许标题省略，但出现时仍核对位置与唯一性。未登记的正常项不受此规则影响，官方语料字节和摘要保持不变。[最高人民法院原文](https://www.court.gov.cn/zixun/xiangqing/282721.html)

`CorpusPosition.pinAt` 先查当日有效的文本版本，再定位该版的条款。《劳动合同法》2007 年文本第 57 条自 2008 年 1 月 1 日生效；即使在 2012 年 12 月 28 日修法决定公布后，直到 2013 年 6 月 30 日仍定位旧版。7 月 1 日起定位修正文本，第 57 条新增的四项可逐项查询。特定合同的过渡安排还需适用修改决定。旧版随清单的 `historical_editions` 获取、校验，现行覆盖统计只计 `corpora`。修法事件关联实际改动的四个条号，旧、新位置分别固定正文摘要。[修法决定](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html) · [事件记录](../corpus/edition_events.json)

法典化或跨规范整合使用 `Edition.Event` 的 `codification` 类型。事件的 `old_editions` 只列有明确废止依据的旧文本；`source_editions` 列未由本事件认定终止、但提供条文沿革来源的其他规范，`new_editions` 列新版本。`changes` 以各自版本和正文摘要记录多对多来去关系。吸收某一条文并不自动废止整个法律、行政法规，也不证明新规则与旧规则在法律效果上等价；须分别验证。


运行 `python scripts/replay_dispatch_capital.py`，对第 57 条注册资本单项条件做双版本回归。脚本校验修法事件、整条映射和两版语料摘要，按 2013 年 6 月 30 日与 7 月 1 日选择版本。以整数分为单位，对旧版 50 万元、新版 200 万元各取少一分、等值、多一分。每行 `meets_minimum` 按同一 `inputs_fen` 顺序给出结果。证据不足时返回 `insufficient` 并以非零状态退出。比较不判断经营场所、设施、管理制度等其他条件、许可或登记结果，也不处理既有合同和已经营单位的过渡安排。

全部现行文本都按清单中的版本生效日登记，即使尚未收录修法事件，也可以按日期定位；例如 2023 年修订《公司法》的版本起点为 2024 年 7 月 1 日，而非初次制定日或修订公布日。显式沿革事件继续决定旧版结束日期；未关联事件的历史档案不推定持续有效。版本定位只选择已收录的文本快照，不补造未知历史，也不替代条款级效力或个案时际适用判断。

`DatedReference.resolveProvision` 和 `resolveProvisionWith` 支持同一范围登记多个半开效力窗口 `[起始日, 截止日)`。相接窗口在截止日由新窗口接续，分离窗口之间沿用最近已登记的终止原因。多窗范围在首段开始前缺少效力资料时返回 `.unknown .unrecordedValidityPeriod`。同日生效的记录给出一致状态，直接或继承依据均指向一条稳定选取的原记录。尚无接续窗口时，仍有效与已终止的证据互斥，同一最新终止日的不同原因也会产生冲突。

查询核验各子范围选中的证据和当日有效的窗口。凡需核验的有限子窗，都须由各祖先范围的效力窗口及经独立核验的例外完整覆盖。相接的祖先窗口可连续覆盖，中间空档须有授权补足。提前施行例外可覆盖该祖先首个开始日之前的时段，保留效力例外最早可从已登记的终止日起生效。核验采用原例外记录，重复记录不会延长授权。开放结束的子范围可继承祖先的终止状态。查询返回有效时，每个覆盖范围都须有当日有效窗口或当日获授权的例外。

多窗支持适用于传入 Lean 查询的 `List ProvisionWindow`。语料清单生成的查阅快照每个范围仍登记一个窗口，`CorpusPosition` 继续为该快照提供逐窗口的祖先效力定理。

通用时间与位置模块只依赖 `Kernel`。`Generated.EditionHistory` 从语料清单与事件生成数据，领域语义模块按需导入。新增历史版本时登记文本、效力日期和沿革关系，运行 `build_skeleton.py` 后核验；其他法律的语义模块无需调整。

沿革生成器会拒绝同一变化条目内重复的来源或目标位置，以及同一事件内重复的来源→目标关联（包括重复插入或删除）。不同关联仍可共享来源或目标，以支持拆分、合并及多对多变化；错误信息定位到事件和变化条目。此检查只保证已登记关联不重复，不证明映射完整或忠实于正式修改决定；空的事件变化列表也不被当作删除。

### 按日查询普通引用的待复核候选

```sh
python scripts/citation_candidates.py --as-of 2025-09-01
```

查询离线核验语料 SHA-256，复用清单 `corpora` 中现有的引用解析范围及登记的效力窗口。候选来源须在当日施行，目标条或款须有覆盖它的局部明文废止登记，起算日计入、终止日排除。同一目标的局部废止只覆盖自身及下级条款。

查询限于单文件 Markdown 中能唯一定位的肯定适用表述。支持无列项的单款条文直接援引，例如「依照某条款的规定处理」，以及条文首款的「有权根据某条款的规定要求或请求某行为」句式，后者允许特定的行为条件及但书。同条后文明确将首款标作转述或历史举例时，该句式也略过。《消费者权益保护法实施条例》第 49 条第 1 款是后一类实例，临时登记废止的测试使用原样正文。转述、否定、历史版本表述、分隔符尚未闭合或次序错误的上下文，以及仅能解析到宽范围的项、目引用均略过。目标版本在来源版本施行时须已生效，明示文号须与清单一致。已登记的废止依据条与相应目标之间的引用整体略过，同条中的普通援引可能因此略过。

UTF-8 JSON 输出含查询日期 `as_of` 和稳定排序的 `candidates`。每条含原文引用、来源与目标的快照摘要、条号及增设后缀、条内路径、文件和从 1 起算的行号，以及废止范围、生效日和依据条文位置。当前语料中，劳动争议解释（二）第 21 条的废止声明不会入选。候选供人工核对文本与效力，个案适用另行判断。空列表表示在本次查询覆盖范围内未筛出候选。

## 组织沿革、地域时态与跨规范权限／授权

通用内核 [`CnLaw/Kernel/Organization.lean`](../CnLaw/Kernel/Organization.lean)（仅依赖 `CnLaw.Kernel.*`，不硬编码任何中国特定机关枚举或法定权限）提供四组可复用原语：
- **三值认识状态（`FactStatus`）**：以 `established` / `negated` / `undetermined` 及强 Kleene 逻辑表达事实与裁决前提，确保未查明事实或需有权机关裁决的情形永不静默塌缩为布尔值；
- **时态地域、边界、关系与代码模型**：将地域逻辑身份（`TerritoryId`）、地理边界版本（`BoundaryId`）、外部编码（`TerritoryCode`，仅作元数据而非设立地域或授权利源）、隶属关系、带时间窗的地域关系（`TerritoryRelation`）与有效区间分离；以四值 `TerritoryAnchor`（`anchored` / `unanchored` / `undetermined` / `conflict`）锚定固定历史边界、动态行政区划、功能区域及须具备显式 `referenceExecutionFor` 关系的参照执行区域，并永久留存已废止历史代码及校验施行后废码永不复用；
- **时态组织与关系模型**：将组织身份（`OrgId`）与可变名称、法定类型标签（`OrgType`）、上级/成员/监督/承继关系（`OrgRelation`）及职能变迁分离，按日期解析并拦截非法或重叠时间窗；
- **权限评估、转授权链条与地域性暂时调整／暂停适用**：区分固有职权、实体法职权、特定授权决定、行政委托与被禁止的转授权，允许转授权时仍强制核验显式 `DelegationLink` 链条；`evaluateAdjustmentWithTerritories` 要求每个参照执行区通过 `ReferenceAreaCase` 成对绑定自身的地域锚定与适用前提（不借用同决定其他已锚定参照区的关系依据），并先匹配目标条文、事项和日期再查相关地域档案，严格分离全国文本效力与个案适用，功能区归属未知或期满无后续决定时保持未决；`resolveProvisionWithOrgCerts`、`resolveValidityWithOrgCerts` 与 `evaluateProvisionWithOrgCertsAndAdjustments` 将查询日期 `d` 与 `BoundaryExceptionCert` 核验日期绑定到单一入口，经 `resolveGrantById` 从核验过的 `grants` 注册表唯一查回授权，并在 `AuthorizedExceptionScope` 内原子绑定 `(matter, kind, ancestorScope, targetScope)`，防止跨事项拼装或查询日与核验日错配。

版本化中国法源与回归样例位于 [`CnLaw/Semantics/Constitutional/Organization/Authority.lean`](../CnLaw/Semantics/Constitutional/Organization/Authority.lean)，严格区分**官方实证档案**与**受控假设复算夹具**：平滑衔接 `Legislation.Body`、`Legislation.Authority`、`Legislation.Grant`（完整沿用原授权事项、排除事项、`governedByLaw` 及公历次日 `nextYmdDay` 精确截止边界）与 `Legislation.Rules.Department`；覆盖上海 2015 年国务院区划批复（`2015-10-13`）与 2016 年新静安区机关正式履职（`2016-03-30`）、2023 年证监会机构改革六阶段连续沿革（一般证券监管与企业债发行注册分权，严格区分 `2023-04-21` 过渡期、`2023-10-20` 过渡截止、`2023-10-23` 常规移交交易所与 `2023-10-29` “三定”施行，杜绝 `2023-04-21` 前借一般授权验真企业债）与 2024 年《国务院组织法》第 14 条、锚定中国（上海）自贸试验区（`国发〔2013〕38号`）及参照执行的浦东新区、奉贤区其他区域（沪府规〔2021〕7号）的 2021-04-29 自贸区决定（2015 年《立法法》第 13 条，2023 年修正后为第 16 条）衔接基于 `ProvisionAddr` 与 `ExternalEdition`（不构造虚假快照 SHA-256）的《会计法》2017 第 36 条→2024 第 34 条沿革及 `财办会〔2021〕20号`／`财办会〔2025〕6号` 五阶段全时间轴衔接规则（单列 `2021-07-01` 试点前状态），以及显式标注的匿名复算夹具与全要素单日源边界例外桥接回归证明。

需要同时获取全国效力和地域适用时，向 `evaluateProvisionValidityAndApplicabilityWithOrgCerts` 传入版本内地址 `ProvisionAddr` 和查询日。它在同一天核验证书并解析效力，在 `ProvisionEvaluation.textValidity` 中保留 `ValidityAnswer`（含直接或继承的效力窗口），用同一效力答案计算 `caseApplicability`。全国效力未知、冲突或条文未处于施行状态时，地域结果保留相应状态。地域事实未决或案件日期冲突时，全国效力仍可独立读取。调用者已有独立的例外验证器时，可用 `evaluateProvisionValidityAndApplicability`；既有的两个地域查询入口继续返回 `caseApplicability`。地址只用于查询登记的效力档案。需要验证正文结构和语料摘要时，使用 `resolveValidityWithOrgCerts` 的 `TextPosition` 入口。


具名机关应在宪法、组织法或有关设立规范的专题声明，使用 `LegalModel OrgId`（具体身份）或 `LegalModel OrgType`（机关类别）及 `@[legal_model, legal_organization]` 标记的 `Organization.IdentityNames`。后者只登记已绑定版本的原文名称或明确同义称谓，不将机关类别、简称、隶属或名称相同当作具体授权。例：[国家机关身份](../CnLaw/Semantics/Constitution/StateInstitutions/Organizations.lean)从第57、85、93、124、129、132、135、137条取得身份与名称，其他专题调用该已有定义；[解释权限](../CnLaw/Semantics/Constitutional/Legislation/InterpretiveCompetence.lean)依据2023年立法法第48、119条分别提供常委会、两高的解释规则。内核 `InterpretiveAuthority.authorize` 需显式传入适用的 `CompetencePolicy`，没有对应事项的证据保持待核。

新增或修改文件的增量门禁从编译的声明核验原始 `OrgId.mk`、`OrgType.mk` 及直接身份常量的名称绑定、已登记键是否有冲突。已有具名机关的已登记正式名称不能通过另起不同身份键而重复定义；确有同名不同机关，须以 `LegalModel (OrgId × OrgId)` 和 `IdentityDistinction` 绑定区别的法源（`legal_organization_distinction`），交法学审核，不由字符串自动合并。使用专题有限表示类型时，若其明列映射的原文词项恰为已登记的机关名称，直接使用 `OrgRef` 或通过 `@[legal_model, legal_organization_use]` 的 `OrganizationReferences` 显式投影到共同定义，例如第67条第6项监督名单中的国务院、中央军委、两高等；门禁逐项比对投影值，错机关、遗漏或未复用阻断。对未登记词项不猜测。具名组织与机关类别不同，后者不能证明具体发文机关。现有存量按修改迁移。模型参数中的实际机关身份仍是外部事实，不应事先虚构常量。主法源确实以该机关为规范主体时设置 `IdentityNames.sourceSubject := true` 请求自动对照；被列举或设立的机关可能是规范对象，不要求抽取主体相同。并列原文省略共同名称后缀时，可显式登记 `composedNames` 的原文片段，不把 孤立动作词当作机关别称。对照只核所声明的方面，不代替完整权限核验。

见[宪法第30、31条区划模型](../CnLaw/Semantics/Constitution/GeneralPrinciples/AdministrativeDivisions.lean)和[地方机关模型](../CnLaw/Semantics/Constitution/StateInstitutions/LocalOrgans/Organization.lean)：全国、省、县级的划分关系由精确法源绑定，不在内核列举；第30条首款实际 Norm 即使上、下类别数量相同，改变对应父项也不一致，组内换序可一致。原文保留印刷换行，`joinPrintedLines` 仅在此类显式投影中核对抽取的连接形式，不删除标点或文字。县级以上常委会要求复用第96条及已核定区划类别；“市”或“区”自身不足以推定级别，特别行政区依其制度另行确定。实际地方机关须用 `OrgRecord` 与同日的 `TerritoryRecord` 关联，不能把应当设立当作实际设立。序言组织指称的无编号段与现有全国 Norm 缺口保留区别。

## 通用法律公历、法定期间与时效／除斥期间内核（Issue #1295）

通用内核 [`CnLaw/Kernel/TimePeriod.lean`](../CnLaw/Kernel/TimePeriod.lean)（仅导入 `CnLaw.Kernel.DatedReference`，零外部依赖）提供三组可复用原语：
- **精确公历原语与双射定理（`Ymd`）**：提供闰年与月末天数校验、`Ymd ↔ DatedReference.Day (YYYYMMDD)` 及 `Ymd ↔ 格里高利序数日 (0001-01-01 ↦ 1)` 的 O(1) 双向逆与严格保序证明、星期计算及按日／按月／按年加减（区分始日不计入对应日规则与当日计入不二次截断的 `addMonthsInclusive?`）；
- **Fail-Closed 法定休假日顺延与工作日引擎**：`DayClass` 严格区分 `workday`、`statutoryHoliday`、`unknown` 与 `conflict`；`adjustForHoliday` 与工作日计数在遇到未录入日期（`.missingHolidayData`）、冲突日程（`.scheduleConflict`）或步数耗尽（`.fuelExhausted`）时分别 fail-closed，并证明顺延结果满足首日工作日极小性；配套 `addHours` 与 `checkDeadline` 覆盖按小时期间及末日截止时刻（24:00 或业务停止时间）校验；
- **时效与除斥期间状态机**：通过 `PeriodRegime` 区分普通诉讼时效（适用中止与中断，不适用延长）、最长保护期（不适用中止与中断，可由法院延长）与除斥期间（不适用中止、中断与延长）；`suspensionTailStart?` 基于未顺延届满日精确计算最后六个月起算日，防止节假日顺延压缩中止窗口或将中止误用于二十年封顶；`replayEventsWithObstacles` 支持跨中断延续的持续障碍与重叠程序推进，并在末日中断时强制核验 `lastDayClock`。

配套语义桥接层位于 [`CnLaw/Semantics/CivilCommercial/GeneralProvisions/StatutoryTimePeriod.lean`](../CnLaw/Semantics/CivilCommercial/GeneralProvisions/StatutoryTimePeriod.lean)，将 `CivilTimeLimits.Calendar` 实例化为经证明的真实公历与《民法典》第 200–204 条期间引擎（逐项复算 `CivilTimeLimits.marchCalendar` 并证明 `checkDeadline` 与 `CivilTimeLimits.afterCutoff` / `afterClosing` 一致），提供 `Epistemic ↔ Organization.FactStatus` 无损双射，并锚定《民法典》第 188、194、195、197、199、200–204 条与《民法典总则编解释》第 35、38 条以及国办发明电〔2023〕7号 2024 年 5 月节假日局部窗口回归证明。

## 历史引用的废止依据

在 `scripts/fetch_corpus.py` 中登记 `ParagraphRepeal` 时，可用 `authority_evidence` 记录依据条内的款号（`paragraph`）、人工核对的完整直接废止声明（`sentence`），以及这次核对所用的整份单文件 Markdown 依据语料的 SHA-256（`source_sha256`）。该指纹固定了人工认定该句属于直接废止声明时核对的来源版本和上下文。复核时须读完整上下文，包括其他款。通过 `scripts/fetch_corpus.py --only <目标语料 ID>` 更新清单，再运行 `scripts/build_skeleton.py`。

生成器核验登记能否在原语料中重定位。它用实际解析的同一份字节核对证据指纹，并检查引用两端的登记地址、同款指向目标的唯一性，以及原文声明在该款起始行的完整文本。当前支持以单一款级援引为主语的「同时废止。」完整句。符合条件时，`reports/skeleton_audit.json` 的 `historical_ref_details` 附加 `repeal_authority`，记录语料路径、从 1 起算的行号、原文句和清单登记的生效日。依据文件任一处变化后，记录保留原有字段，重新核对语境后方可更新证据指纹。

---

## 精确有理数、按比例分配与多顺位清偿瀑布内核（Issue #1313）

通用内核 [`CnLaw/Kernel/Allocation.lean`](../CnLaw/Kernel/Allocation.lean)（零外部导入、零特定法域硬编码）为涉及金额拆分、比例清偿与顺位分配的语义模块提供三组统一原语（94 条公开定理）：
- **精确非负有理数 `ExactRat` 与整数向上取整 `ceilDiv`**：正分母不变量、交叉相乘等价与全预序、`add` / `mul` / `subClamped` / `divNat` 与零除数 fail-closed `div?`、基于 `Nat.gcd` 的规范化约分（互素、幂等与规范等价定理）、等价不变的 `floor` / `ceil` 以及 `ceilDiv_le_iff`；
- **按比例分配原语**：`splitProRataExact`（无上限按权重精确拆分，零总权重 fail-closed 为 `none`）、`payProRataExact`（债权上限截断 + 总额守恒 + 严格比例公平 + 单调性）以及 `payProRataFloor`（最小货币单位向下取整，与 `ExactRat.floor` 逐项一致、显式区分 `roundingDust` 与 `surplus`，并证明非空债权列表下 `roundingDust < claims.length` 紧上界）；
- **多顺位清偿瀑布**：`waterfallTiers`（顺位总额瀑布）与 `waterfallDetailed`（顺位 × 顺位内按比例精确分配两级瀑布），证明全局守恒、层和与 `waterfallTiers` 精确一致、正/逆否跨顺位严格隔离、顺位内比例公平、财产单调性与后缀顺位无关性。

跨法域语义桥接 [`CnLaw/Semantics/Shared/StatutoryAllocation.lean`](../CnLaw/Semantics/Shared/StatutoryAllocation.lean)（命名空间 `CnLaw.Semantics.StatutoryAllocation`，24 条公开定理）在不改动既有模块签名的前提下，证明通用内核与《民法典》继承编 `Succession.Frac`（无损同构）、《企业破产法》第 41–43 条与第 113 条 `Bankruptcy.Basic`（静态顺位瀑布、逐人 5 顺位精确分配及按比例取整衔接）、《民法典》第 560 条 `ContractDebtAllocation.allocate` 与《公司法》第 210 条第 1 款、第 214 条第 2 款（结合财资〔2025〕101 号一（一））及第 225 条第 1 款 `CompanyLaw.ReservesWaterfall` 的精确一致。

新手写模型若形式化等价的数值门槛或开放列举条件，应复用 `NumericBounds`、`OpenEnumeration` 或证明等价的适配器。仅收录法条原文的模块无需导入。可将具名模型的边界见证显式加入非阻断检查 `python3 scripts/norm_verify_advisory.py`。

## 法源、解释与模型关联

新建或迁移的实质法律模型应使用 `CnLaw.Kernel.LegalModel.Attributes` 提供的直接 `@[legal_model]` 声明与 `LegalModel α`，将实际模型值、版本化法源（`LawSource.SourceText`）及解释依据（`Interpretation.Reading`）关联。复用已核对的合法法源；若尚无国家库编号，使用显式待登记来源并保留正式法名、版本、条款定位和逐字引文，不伪造编号或把候选匹配视为确认。实际判断内部函数和法条所定义的表示类型也应在绑定审计范围内；纯计算工具、跨法抽象和仅供参考的原文不强行绑定具体法律。

文件头列法条范围、版本及导航；按款组织类型、模型、首次使用处的法源及解释关联、回归证明。只使用一次的原文或解释可内联，复用时直接引用既有声明，不集中抄录所有法源或让作者维护平行的核验清单。不同版本同一法律模式优先共用计算，分别保留版本证据与实际适用范围。 复用 `Kernel.Edition.Version`、`Selection`、`lookup` 和 `Event`：法律统一管理版别；专题限定已核对范围。按日唯一记录仅表明文本在记录中生效，个案过渡适用另查；缺失或冲突不默认现行版。沿革用正文摘要及结构路径关联真实前后条文；法典化中的终止版别和仍有效但提供来源的规范分开登记，未记录与明确新增/删除区分。使用充分且可读的中文注释，讲清法律含义、前提、计量单位、已证性质与适用边界。

区分法条明文、配套规范、有权解释、建模假设及外部事实；解释依据不是被采纳的法律结论。缺证或有竞争解释时不得静默固定结果，使用既有 Interpretation/Candidate 与 InterpretiveAuthority 机制。 审阅投票采用独立的 `CnLaw.Interpretation.ReviewVote`（模块 `CnLaw.Kernel.InterpretationReview`），以精确版别法源、具体解释及内容版本、可选候选标识、审阅轮次、出处和既有投票计数记录精确支持比例；普通 Reading 无需虚构 Candidate。NormVerify 的具体覆盖缺口与结构化分歧、缺证等原始输入诊断可通过同一 ReviewTarget 独立进入复核，不把发现当作法律解释。即便全数支持，未核验解释仍不得进入现行规则集；有权机关的法定表决必须另有法源与权限、程序证据。不得从同名术语推定跨法适用，也不得为通过证明改变真实法律前提。普通 Semantics 不导入全国抽取 Norm 或 NormVerify；独立核验侧通过已审核法源快照和实际模型做定位、条件及结果比较。变更进入本地 `HEAD` 后执行只读检查 `python3 scripts/build_norm_verify.py --check --base <base>`、`--required-base <base>`、`--require-complete-base <base>` 与 `norm_verify_advisory.py`；当修改 `@[norm_projection]`、NormVerify 分片登记、已纳入生成基线的词义映射或其他生成输入（或 `--check --base <base>` 报告所属分片叶模块过期）时，先运行 `python3 scripts/build_norm_verify.py` 重新生成受影响的分片叶模块（`CnLaw/Generated/<Dept>/<SXXX>/NormVerify.lean` 或既有部门叶模块）并对 `python3 scripts/build_norm_verify.py --print-affected-generated <base>` 输出的目标与 `CnLawNormVerify` 执行 `lake build`，再重跑只读检查与全仓核验（顶层汇总文件 `CnLaw/Generated/NormVerify.lean` 支持与 `<base>` 保持一致的专题分支隔离，由主分支 `sync-status.yml` 自动同步）。真实样本、合成反例与历史无结构化数据分别记录，定位成功并非法律一致；缺少 Norm 或独立比较作为待核验状态而非自动阻断新模型。已声明的类型化枚举及组织主体投影若能解析到唯一审核快照，新增或修改文件的这些确定性对照必须通过 `python3 scripts/build_norm_verify.py --required-base <base>`，失败阻塞 CI；其余未覆盖方面、历史文本和缺证仍单独报告。门禁从编译声明和已审核版本装配临时驱动，不将全部 advisory 核验变成必过。 `--report --coverage-base <base>` 对新增/修改主条法源列出实际抽取记录的覆盖范围：结构化枚举、仅主体、仅引文、无证、未读、空抽取。覆盖记录不等于原文完整或所有法律判断均获确认；辅引不自动扩大形式化范围。已生成投影基线以精确法源、类型和方面检查，重命名保留同一范围，不能静默删除已审投影。新增或修改的整个 Semantics 文件（包括 Shared）必须通过架构门禁：实质定义与表示类型关联完整解释和法源，纯辅助定义以 `@[legal_auxiliary "具体理由"]` 分类，普通模型不得依赖抽取或核验模块。未改动的历史文件分部门迁移。运行 `python3 scripts/check_semantics_conformance.py --base <base-commit>`。NormVerify 与结构门禁分离；上述确定性投影以外的核验仍作为审阅提示，独立审阅者必须明确处理差异和缺证。

新增或修改 Semantics 中以 `LegalModel (List α)` 表示的明列范围，必须关联同一专题、同一实际模型的 `LegalModel.EnumerationMapping`：Lean 证明词组非空且不重复、映射值恰好覆盖明列对象，工具验证词组出现在版本原文中（同法同版的明确配套子款亦可提供词项）。非递归、无类型参数及索引的法律 `inductive` 构造子类别（含带载荷的和类型，不含纯记录）也受门禁：每一构造子须被至少一份实际版别映射覆盖，非明列的范围外或技术状态须说明理由，不能同时标作明列值。各版明列范围可小于类型全集；带载荷构造子的法定参数范围须在明确的类型化名单中核验，不以构造子头覆盖推定所有参数。组合值（如职务与人数）映射完整配对，门禁识别实际组合值中的嵌套构造子，不以两个边缘名单代替关联关系。需注入真实抽取的 `EnumerationProjection` 在本专题用 `@[norm_projection]` 专用核验描述（不当作法律模型或法律辅助），生成器从实际绑定自动发现，通用核验才读取抽取数据；不为每部法律新增核验手写文件。定理的命题须依赖已绑定法律模型；纯辅助证明声明理由，不重复绑定法源。纯模型反例采用匿名 example 和局部 let，不标法律属性；legal_auxiliary 仅用于非法律判断的计算辅助定义，通用回归复用并以有限必要为准，不将证明等同于法律解释正确。工程 Lean 驱动已归入 `CnLawNormVerify` 中独立的工具模块，普通 Semantics 不得依赖核验库，且其根入口不导入工程工具模块；核心 Python 实现按 `scripts/generation`、`scripts/verification`、`scripts/reporting` 归类，原命令只保留薄入口。历史 scripts 手写 Lean 仅允许删除式迁移，不增添新的法律专用代码。

## 统一版别与文本效力（增量迁移）

`Kernel.TemporalValidity` 是原 `DatedReference` 的唯一实现，旧模块仍可编译但已弃用。`Edition.Reference` 区分版别标识和施行日；`SourceText.inEdition` 接受生成的版别引用。普通条文继承版本窗口，无需单独建模。已登记的明示效力条款以 `@[legal_model, legal_validity_event]` 和 `LegalModel.validity reading <生成的登记对象> rfl` 建模，CI 检查确切版本、原文、类型、登记对象实际被调用及日期/作用域，不以关键词判断。单纯效力条款不得另设本地比较函数；已登记混合条款仍须完整绑定其效力部分。未登记历史证据不可默认为最新版。部分废止、分批施行、旧法供源到新法典与个案过渡适用均分别处理；条文变化复用 `Edition.Change.before/after`，不因版本替换推定每条变化。

同一规范文件的版别身份类型只声明一次，并以 `@[legal_edition_family]` 标记 `Edition.Family`。简短规范可在同一 Semantics 文件登记并直接引用；多专题共同使用时提取共享 `Editions.lean`。关联已有明确键，不补造未知历史版别。专题使用内核 `family.source .edition article paragraph quotation`（定位可用 `Provision.fromFamily`），从各版实际 `LegalModel` 绑定经 `LegalModel.supportedEditions` 派生 `Edition.Selection`，不手写第二份名单。历史背景和辅助引文不算支持版本；`expectedAtEdition?` 区分无唯一绑定和模型本身返回空值。已登记家族的法律编号和版别键不在专题重复构造，门禁检查已编译的直接字面构造；构造整法版别记录或身份键也在 `Editions` 完成。门禁加载所有可能的版别所有者（含同文件中的属性登记），不只本 PR 导入的模块，检查编译后的声明和类型依赖、唯一法律身份、法源版别键；仅新增/修改文件阻断。另行提供的个案适用、合同生效及普通期限不作为整法版本选择。该属性及其关联的版本类型直接构成版别登记分类，不另标辅助；纯查询和受限输入构造等才是辅助。改变公共版别表时，还反查旧专题的已绑定版别键是否被移除，但不将旧专题其他架构债务转为本次门禁。对未绑定的旧手写类型，有限选择器只能提示，不能仅凭类型名或数字确定其代表哪部法律。 内核统一提供 `Family.pinnedText`、`Family.textAt`、`Family.identityAt`；家族只登记精确版别对应的正文证据，不重复编写专题选版器。受限版别直接用 `Edition.select` 构造实际绑定派生的成员证明，可将实际绑定派生的 Selection 别名标记为 `@[edition_selection]` 以自动生成成员点号构造，不再定义 ScopedEdition。缺少窗口证据为 `incompleteEvidence`，不当作未生效。 新增或修改专题不得直接引用另一个专题的裸 `legal_source` 常量；在使用处明确法源或复用已有绑定模型。默认随解释绑定内联原文或由已有模型取得精确法源；独立 legal_source 仅用于确需单列的完整结构单元（如尚未建模原文或独立沿革端点）。有独立固定全文及匹配结构证据时，增量门禁拒绝独立法源节录或错引；缺全文证据仅提示。模型内联节录不当作完整条文覆盖；复用 reading.source 不等于复用法律判断。 有印刷项号的原文精确定位到款.项，如第一款第九项为 `1.9`。增量门禁从已审核版本的骨架及摘要核对唯一结构路径；NormVerify 将精确位置和父款中有明确项号的抽取投影分开，不从抽取顺序猜项号。无结构证据不当作冲突。既有成组见证可显式请求父款记录，再逐项核对完整引文。

同一法律问题的版本化模型用 `@[legal_versioned_model] def name := LegalModel.Versioned.fromEditions family evaluate [.at .edition article paragraph quotation describe parameters, ...]` 一次声明；Lean 属性自动产生各版直接模型投影，核验分别发现原文和解释。同文、同解释和同参数的已核对版别使用 `.retained [.editionA, .editionB] article paragraph quotation describe parameters`，声明一次但逐版投影及核引；未绑定版别不自动继承。条文删除或改写不证明旧机关实际撤销，具体职权转移、机构存续和其他职权承继需有独立法源与解释。共享函数可以按多层参数分叉，未绑定版本不得落入默认当前规则。附加 `(lineage := [reviewedChange ...])` 同时引用已登记条文级前后关系。登记可包含跨法、已废止文本、前后多端点；不将相同条号或历史引文当作已证继承，也不据沿革直接推定法律效果同一。 新增／修改文件的实质模型若以已登记版别类型或可确定的多版 Edition.Selection 为输入，必须依赖同版别家族的统一版本化登记，且模型值依赖图实际调用统一规则选择接口（仅引用版别范围或固定案例不足）；单版有限输入、只返回版别的日期查询、历史辅助引文不因此成为跨版规则。不从未知动态范围、定义名称或相同条号猜测规则同一性。

公共 `Editions` 入口只保存整法版别身份、名称映射、已核对的正文/效力窗口和专题选版工具；施行规则作为整法效力明确来源可以关联在这里。具体条文增删、拆分、合并及修正解释应放到该条文的专题模型，不往公共入口反复写条文变化。`Generated.EditionHistory` 从既有版本和事件登记生成版本引用、窗口、语料原始标题及已核对的变迁对象；`reviewedChangesFrom` / `reviewedChangesTo` 按固定位置返回关联组。`Family` 的名称与版别键共同定位，同一正式法名可以用于多个版本；缺版别或别名未核对均不得猜测。独立核验根据真实快照的法名和已登记版别对照，不把名称一致当作条文内容一致。

具体条文沿革通过 `@[legal_model, legal_provision_change]` 与 `LegalModel.provisionChange` 关联已有 `edition_events.json` 的变化组。主要端点索引指定解释的核心原文；生成器固定前后各端点版本、条号、路径、摘要及正文，自动进入解释。已知新增/删除可有空侧，未知变迁没有核对对象。当前支持全文与款，较深路径保留结构沿革、原文待核。例如立法法2015年第3条对应2023年第3、4条，劳动合同法2007/2012年第57条同号修正；不推定法律效果等价。

效力发现除了显式登记，还核对固定单文件语料内完整的自指整法施行句与版本元数据；作者自己的引文不独立作证。原施行日期保留在修正后的正文而与当前版本施行日不符时，只提示待核；普通期限、援引别法日期及复杂混合句不按完整句规则自动推断。民族团结进步促进法第65条实际全国 Norm 的版别、引句与结构化日期分别核验，缺抽、错版或不支持的局部范围保留待定。其余分期/局部效力仍需明确法源和适配。非完整全国版本目录；既有文件逐步迁移。#2001 的旧架构过渡清单不豁免本次新增版别、效力与弃用接口门禁；库存盘点不阻塞，直接 PR 和手动触发均执行相应增量检查。


有限法律枚举须标记 `legal_action` 或 `legal_non_action`；动作类型必须复用 `CnLaw.Semantics.Shared.ActionVocabulary.Action` 或提供同专题唯一、法源与解释完整的有类型共享动作适配器，且已映射法定值不为空，每个明列范围的精确法源须在适配器主法源或明确支持依据中出现。共享动作概念可扩充，但不定义具体权限、全仓词义或默认证成；具体调用方必须结合对应版别原文与解释说明主体、对象、适用条件和效果。例如“决定批准”保留决定与批准两个动作成分，同一个机关决定批准不等同于自己执行批准。门禁检查新增/修改文件的角色和适配完整性，未修改旧文件仅诊断，不以名称或中文关键词猜动作；具体分类与解释仍待法学审阅。

NormVerify 还从实际编译语义映射取得原文位置，合并重叠范围并报告未映射、重复位置歧义与连接词分句候选。基线建立后，新增完全未映射的独立句／分号分句及已映射范围的退化阻塞增量检查；不能从单个逗号或连接词自动断定遗漏法律规则。「或」「但」「除外」「等」可能表达实质法律逻辑，不作为无意义文本豁免。其他缺口形成含法源、引文位置、模型版本的独立审核发现，供 #1966 下游人工复核；本层不实现下游流程，也不将覆盖率等同于法律正确性或完整法条覆盖。

NormVerify 条文覆盖率不使用手工语义覆盖登记。执行 `python3 scripts/build_norm_verify.py --report --conclusions-output reports/norm_verify_article_conclusions.json` 从真实 Lean 对照、独立固定全文和编译映射生成保守结论；当前版本、精确编号去重后，只有完整结论计入分子。未编号正文另计、不冒充条文；当前工具尚未支持的条号或来源保持待核。README 与仪表盘只显示上次完整运行的来源提交，不把增量结果当作全仓；主分支定时同步在输入树摘要变更时刷新，普通 PR 不要求为统计重新编译全库。

整条 NormVerify 覆盖门禁：`python3 scripts/build_norm_verify.py --require-complete-base <base>`。新增/修改专题具独立完整法源和实际可读抽取时，整条结论与门禁分别判断：唯一定位的原文实质文字若缺语义映射，即使只漏一部分分句也阻塞；同条存在抽取问题不能豁免明确的模型缺口。原文已完整映射但Norm漏抽、极性或条件作用域有问题，以及无法唯一定位的部分，提交人工审核并保持部分核验，不计完整。已经完整核验的条文不允许删除或退化。来源或记录缺失、尚无独立全文证据另报待审核，不把无证当成一致。未改动旧条文不一刀切阻塞。

## NormVerify 分片扩展架构与快速核验工具链

为支持社区多专题并行推进全法域逐条核验而不在注册表、生成汇总文件或单次 Lean 驱动上发生合并冲突与内存膨胀，`NormVerify` 采用以下分片与增量架构（绝不把模型引文或 `CnLawNational/N` 抽取引文当作权威法源）：

1. **按法分片注册与按法生成核验叶模块**：
   - 保留基础文件 `scripts/norm_verify_registrations.json`，同时按文件名排序加载 `scripts/norm_verify_registrations/<law_id>.json`（历史版本使用 `<law_id>__<edition>.json`）。现行全国目录法律自动与 `reports/national_300_skeleton_index.json` 对账并校验 `effective`、`sha256`、骨架 `<S_mod>.statute` / `<S_mod>.sha256`、抽取 `<N_mod>.items` 及带点号标识 `NormSemanticsPilot.snapshot_<law>`，出现未知字段、重复声明或重复 `(law, edition)` 时立即失败阻断。
   - 新增分片默认生成单法核验叶模块 `CnLaw/Generated/<Dept>/<SXXX>/NormVerify.lean`（模块名 `CnLaw.Generated.<Dept>.<SXXX>.NormVerify`，同法历史分片共用同一单法 `owner`）。专题 PR 运行 `python3 scripts/build_norm_verify.py --check --base <base>` 严格校验全部叶模块，并允许顶层汇总入口 `CnLaw/Generated/NormVerify.lean` 保持与 `<base>` 一致以避免跨 PR 冲突；主分支由 `sync-status.yml` 通过纯 Python 零 Lean 模式 `--sync-aggregate`（及定时刷新的完整生成）自动汇总，PR CI 则通过 `--print-affected-generated <base>` 仅构建 `CnLawNormVerify` 与本次受影响的生成叶模块。
2. **三模式独立全文校验与单法全文接入 CLI**：
   - `complete_text` 支持三种严格哈希校验模式：① 独立来源清单 `{"manifest": "corpus/.../source[s].json", "file": "..."}`（兼容单文件 Markdown 与按条目录 `corpus/national/<law_id>/source.json`，逐文件校验 `files_sha256` 并核对 `instrument_body_digest == sha256`）；② `corpus/manifest.json` 单语料绑定 `{"manifest": "corpus/manifest.json", "corpus_id": "<id>"}`（经 `corpus_checksums.read_verified_corpus` 校验字节摘要、`nationalLaw` 层级、版别与施行日，并强制解析出的编号条集合与 `CnLawNational/S` 现行条集合逐条完全一致，自动拦截部分节选与空正文）；③ `corpus/manifest.json` 多分编联合绑定 `{"manifest": "corpus/manifest.json", "corpus_ids": [...]}`（要求各分编条号两两不相交且并集恰好覆盖全法现行条号，如八编《民法典》 `cn_03_001`）。
   - 尚未进入 `corpus/manifest.json` 的全国法律可通过 `python3 scripts/onboard_national_source.py --law <cn_XX_YYY> --fetch-pinned`（来源参数须从 `--fetch-pinned` 按固定提交摘要拉取校验、`--mirror-dir <china-law-checkout>` 或单法 `--input <path>` 中三选一；批量接入可用 `--department <DeptEn> --fetch-pinned` 或 `--all --fetch-pinned`，存量只读核验运行 `python3 scripts/onboard_national_source.py --check`）一键校验 `national_300_skeleton_index.json` 与 `corpus/catalog/mirror_8cfb75c.json` 摘要及 `CnLawNational/S` 款项结构。入库时按条目录法律写入 `corpus/national/<law_id>/articles/*.md` 与 `corpus/national/<law_id>/source.json`（无条号决定写入 `corpus/national/<law_id>/<law_id>.md` 与 `source.json`），不触碰 `corpus/manifest.json`；对尚未列入基础注册表 `scripts/norm_verify_registrations.json` 的法律，仅写入独立分片 `scripts/norm_verify_registrations/<law_id>.json`；若该法律已在 `scripts/norm_verify_registrations.json` 中存在尚无 `complete_text` 的历史基础登记（如 `cn_02_007`《国务院组织法》等存量条目），则原地更新 `scripts/norm_verify_registrations.json` 补齐 `complete_text` 而不再新建同名分片（并行专题涉及此类存量基础表法律时需计入该共享文件写回）。失败回滚仅撤销本次实际创建或改写且磁盘内容仍与本次写入一致的受管路径（以及本次新建的空目录），原样保留预存或预检后出现的外部未知文件及并发修改并显式报错；固定镜像末条句末非条文编校标记 `（完）` 保留原始文件字节与哈希指纹，统一在 `scripts/parsers.py` 正文解析层剔除（不影响正文合法“完”字）。
3. **传递闭包按需注入与按法增量缓存**：
   - `scripts/verification/check_semantics_conformance.py` 在增量门禁中扫描受检模块在 `CnLaw.*` 传递导入闭包（及受影响 `Editions` 反向依赖）中引用的法律标识与已核别名，仅向临时 `Audit.lean` 注入相关法律的 `SourceStructure` 与 `CompleteSourceEvidence`（检测到无法静态解析的 `LawIdentity.registered` 参数或 `Edition.Reference` 的法源标识时，回退加载全部已登记来源。基线文本扫描与当前闭包共用判据，覆盖以换行或注释分隔的命名空间打开语句、打开后的裸构造子和显式引用类型下的命名字段、字段简写与跨行拼接。对显式标出版别类型的声明，按整条声明检查匿名构造、点记法构造和策略块，覆盖 `NamedReference`、`PinnedVersion` 与同一文件中的简单类型别名。构造 `LawIdentity` 或在 `Provision`、`SourceText` 与 `LegalModel` 的内联 `source`、`supporting` 等字段中推断法源类型时，无法静态判明法源的策略块也会触发全量回退。扫描按源码形态判断，不能替代 Lean 类型推断）；全仓 `--inventory` 按部门分批运行以控制单进程内存。
   - `build_norm_verify.py` 对非全局改动的增量门禁按受影响法律集合（含 `base` 与 `HEAD` 并集）裁剪发现范围，全量发现按 80 模块分批并跨批去重，整条覆盖评估按小批次驱动运行，并在 `reports/norm_verify_article_conclusions.json` 中维护向后兼容的按 `(law, edition)` 指纹表 `"lawFingerprints"` 复用未变更法律结论（传 `--no-cache` 可强制全量冷算）；`sync-status.yml` 在定时刷新前通过 `scripts/verification/lake_cache_key.py` 恢复 `.lake/build` 缓存。
4. **罚则／效力投影支持与零宏样板精简组件**（由内核组合子与极速核验并行姊妹 PR 协同交付）：
   - `CnLaw/Kernel/LegalModel.lean` 的 `EnumerationRelation` 支持 `| penalty | effect`（并在 `CnLawNormVerify/Adapter.lean` 对接抽取记录的罚则与法律效果分类），`EnumerationProjection` 默认 `prerequisites := []`。
   - `CnLaw/Kernel/LegalModel/Builders.lean` 提供纯 Lean 组合子（`Interpretation.Reading.literal`、`LegalModel.ofEntries`、单条目 O(1) 证明 `EnumerationMapping.single`、多条目 `.ofEntries`、失败即关闭的解码器 `decodeWrapped` / `decodeStripped` / `decodeSplit` / `decodeExact` / `decodeParts` 以及投影构造助手），不使用宏生成属性声明、不包装原始字符串法源 ID，完整保留编译期 `Conformance` 与 `Discovery` 审计不变量。
5. **三步高吞吐建模与并行无锁验证 CLI**（由内核组合子与极速核验并行姊妹 PR 协同交付）：
   - **法条就绪度分流**：`python3 scripts/normverify_triage.py` 离线扫描 300 部法律条文，按全文固定状态、`.penalty`/`.effect` 规则、既有未投影 `@[legal_model]` 模块以及上游 `CnLawNational.N` 项号截断／重复引文待修复项生成优先级队列；
   - **亚秒级预检与脚手架**：`python3 scripts/normverify_scaffold.py`（`inspect --law-id <cn_XX_YYY> --articles <n...>` / `scaffold --law-id <cn_XX_YYY> --articles <n...> --namespace <Ns>` / `diagnose --law-id <cn_XX_YYY> --articles <n...> --file <Module.lean>`）在不启动 Lean 的情况下核查独立全文、`CnLawNational.{S,N}` 款项对齐与实质字符覆盖缺口，并输出基于 `Builders.lean` 的确定性草稿模板（零 `sorry`、零占位空壳）；
   - **单模块极速验证与多工作区无锁并发**：`python3 scripts/normverify_fast.py --module <CnLaw.Semantics....> [--articles ...] [--json] [--no-build] [--worker-overlay <dir>]` 在单次临时驱动内串联架构门禁、定向 `discoverNormVerifyFor`、投影回归与整条覆盖结论；配合 `--worker-overlay <dir>` 将当前工作区修改的 `.lean` 编译到隔离目录并通过 `LEAN_PATH` 叠加在预热好的 `.lake/build/lib/lean` 之上，支持最多 24 个并行工作区零 `.lake` 写锁冲突迭代（合入前仍运行完整 `verify_all.py --base`、`check_semantics_conformance.py --base` 与 `build_norm_verify.py` 增量门禁）。

## 公共概念、限定语与任职身份

- `Shared.PublicAffairs.Field` 提供教育、科学、文化、卫生等共同主题。调用方仍绑定本法的动作、事项范围及主体；同主题不意味着法定外延或职权相同，不自动将“科技”解释为“科学”。
- `Shared.QuantityCriteria` 复用 `NumericBounds.Bound` 处理精确界值，以调用方的认定函数处理开放数量。数量、单位、计数口径和事项／群组标识分别保留；外部认定不符或缺失时待定。“适当”“大量”的具体标准仍须有适用解释，不由公共词表给出阈值。
- `Shared.Relations.assessRelation` 把互相关系表示为同一对主体的正反两方向；不能从单向履行推出双方履行或代行权限。实际机关、案件及认定来源由调用模型绑定，不以机关类型相同替代实例关系。
- `Kernel.OfficeHolding` 区分自然人、具体职位、任职期间、任职证据和本次行为授权。具名职位在法源专题定义；缺记录、冲突或未确认资格不能自动得到授权。日期复用现有区间机制，个案任职与法律文本效力不能混同。

`Shared.ActionManners.ModifierRule` 提供程度／方式共用组合；`DegreeRule` 接受专题自己的程度类型及认定，`MannerRule` 表达方式。数量型程度仍复用 `QuantityCriteria`。非数量程度接口可调用不代表各词已经有真实法源见证。行为方式包括：自由、自主、独立、模范、密切及尽力标签不能互换。规则须明确修饰动作及适用认定，缺规则不默认自由；既有动作条件仍保留。不能仅因词语出现就自动选择其法律解释。

限定语的作用对象和组合效果必须进入模型；把完整词组映射到一个不包含这些含义的值，不能声称已建模。外部事实、开放标准及有依据的解释分歧分别记录。人工复核这里审查的是法律形式化的忠实度，不等同于判断法律本身有漏洞。

## NormVerify 诊断、阻塞与误报处理

CI 不能自动判定所有抽取或模型缺陷。待核报告不等于已确认错误，定位成功及文字覆盖也不等于法律一致。

| 情形 | 处理 |
|---|---|
| 缺少法源／解释绑定、确定的映射遗漏或已审对照失败 | 新增／修改范围仍阻塞；对照原文定位原因，不能删掉回归或扩大引文换取通过 |
| 尚缺 Norm、版本或适用证据 | 报告待核，不计完整；已经确认的对照或覆盖发生退化仍须处理 |
| 模型、Norm 或适配器存在实质差异 | 保留实际输入和诊断，分别核对官方原文、抽取字段及模型，不能默认总是模型错或总是 Norm 错 |
| 怀疑核验器误报 | 在 PR 提供版本／条款、原文、模型声明、失败命令和最小复现；维护者确认后修工具或有界适配，并保留回归 |

不要求每次都新建 Issue：先关联现有问题及 PR 诊断。确认可复现的工程缺陷，可使用 [架构缺陷模板](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=architecture_bug.yml)。暂时无法修复的已确认问题由维护者按下节的独立批准流程处理；作者不能自行跳过，真实诊断继续保留，暂缓范围不计完整覆盖。法律读法及形式化忠实度进入 #1966 对应审阅目标，与法律漏洞筛查分开。

## NormVerify 的限期人工批准暂缓

特殊证据或解释争议可由作者在精确的 `LegalModel` 上声明 `@[legal_model, norm_verify_defer "具体原因"]`。这只是申请，不是自行关闭门禁。维护者在独立审批变更中记录 `scripts/verification/normverify_deferrals.json` 的声明名、原模块 SHA-256、固定法源 SHA-256、同一理由、审阅链接和截止日期；PR 的 CI 从受信任比较基线读取，不信任提交者在同一 PR 中添加的批准。审核者可在 #1966 对应争点记录依据。到期或改变受审文件、理由、法源摘要后须重新批准。仅确切模型的独立对照可暂缓；其他模型、架构、法源、解释、语义映射、历史回归保存和未覆盖其他原文仍严格。报告持续运行，保留真实诊断，并将含批准暂缓的条文排除完整覆盖。
