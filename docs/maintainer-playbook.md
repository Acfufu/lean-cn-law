# 维护者手册

本手册面向仓库维护者与 AI 协作代理，规范维护者主动领航、PR 分流、独立审查、人类决策沉淀、本地核验与版本发布。仓库最高原则见 [`AGENTS.md`](../AGENTS.md)，开发架构见 [`docs/developer-guide.md`](developer-guide.md)，当前进度见 [`docs/STATUS.md`](STATUS.md)。

## 零、扁平平等共治与维护者主动领航：Maintainer 与负责人即共同 Owner

本项目高度扁平，所有贡献者一律平等。**每一位社区 Maintainer 以及部门法、单部法律、技术、社区等各类负责人，在项目治理、方向引领与决策拍板上都与 GitHub Owner 处于同等地位——请直接把自己当作仓库的共同 Owner**，不要把本应由维护者团队共同推进的审查、治理和决策事务全部往某一位特定 Owner 身上推。维护者不只是被动的“代码合规质检员”，更是开源社区的共同舵手与引擎：

1. **主动审查与合并其他社区贡献者的 PR**（而不仅仅是只审、只推自己的 PR）
   - Maintain / Merge 权限不是荣誉徽章，更不是“只推进自己改动”的私人通道，而是为整个社区疏通合并队列、守护他人贡献热情的公共杠杆。
   - 建议养成定期巡检开放 PR 队列的习惯——在仓库根目录运行 `python scripts/repo_rsi_digest.py --hours 168` 即可一眼查看久等独立审查、待放行外部 Fork CI 或已绿灯待合入的 Ready PR。**优先审查、反馈并合入其他社区开发者提交的 PR**（尤其关照首次贡献者、跨界伙伴与久候反馈的高价值专题 PR），绝不陷入“只顾写自己代码、只盯自己 PR、把别人的热情晾在队列里”的局部视角。
   - 在主动提速的同时严守底线：尊重明确标注保留或 6 小时内活跃推进中的 `Draft` PR，对静默超过 6 小时的阻塞 Ready PR 与未保留 `Draft` PR 主动接力补齐并交未参与代修的独立审查者复审合入；外部 Fork 先完整审阅差异再放行 CI、高影响基建变更走非作者对称审查；遇到实质法学口径分歧或超出自身专业域的 PR，及时打上 `needs-legal-review` 或转交对应领域维护者，确保每份社区贡献都有清晰回应与着落。
2. **平等行使治理与决策权：运行 RSI 自进化、提出洞见并沉淀决策到 `docs/decisions.md`**
   - 每一位 Maintainer、负责人及其协作 AI Agent 都可以直接运行 [`.agents/skills/lean-cn-law-governance-rsi/SKILL.md`](../.agents/skills/lean-cn-law-governance-rsi/SKILL.md) 开展全仓递归自我改进（RSI），定位重复瓶颈并落地结构性修复。
   - 请积极在 [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions)、[演进路线图](ROADMAP.md) 与 [Project #1 认领看板](https://github.com/orgs/lean-cn-law/projects/1) 中大胆提出自己的法学、架构或协作洞见，并在专长与同行共识范围内**自主拍板重要决策**，无需事事等待某一位特定 Owner 审批。
   - 凡由任意 Maintainer 或负责人确立、具有长期约束力的重大决定，均应一视同仁地**提炼写入 [`docs/decisions.md`](decisions.md)**（并定期清理已过时或冗余的旧条目），确保决策日志反映全体维护者的集体智慧，而不是只记录某一个人的历史流水账；同时及时校准偏航，确保社区始终锚定 [`AGENTS.md`](../AGENTS.md) 使命与 [`docs/ROADMAP.md`](ROADMAP.md) 高价值靶点。
3. **系统性地最大程度调度其他社区开发者的贡献热情，加快推进路线图**
   - 一位优秀维护者最大的杠杆，不只在于自己亲手写了多少行代码，更在于**把全社区分散的贡献热情充分调度与放大**：
     - **清晰拆解与引路**：把宏大路线图拆解成边界清晰、顺手可接的任务卡（`good-first-review` / `Statute Batch`），帮初来乍到的开发者与法律人迅速找到最匹配专长的切入口；
     - **主动排障与结对**：及时帮卡在 CI 报错、冲突 rebase、门禁迁移或缺少法学搭档的贡献者疏通阻塞，撮合法律人与开发者结对协作；
     - **有温度的具体认可**：在审查与对话中对扎实工作给予有据可依的具体肯定（对话式正反馈策略见[贡献正反馈指南](../.agents/skills/lean-cn-law-start/contributor-feedback-loop.md)），引导贡献者加入社区交流、持续深耕并逐步成长为下一批独立审查者与领域负责人，形成高速推进路线图的正循环。
4. **不默认熟悉 GitHub 开源协作：让 AI 副驾驶承接操作门槛**
   - 许多优秀的法学研究者、律师与行业专家维护者并不常做开源软件维护——**完全不需要先精通 Git 或 GitHub 命令行**。审阅 PR 时可直接让 AI 助手执行 [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../.agents/skills/lean-cn-law-pr-review/SKILL.md)，先将 Lean 4 代码差异自动转译为平实中文的《法条—前提—结论对照表》；涉及 Approve、Squash Merge 合并、外部 Fork CI 放行、打标签、运行 RSI 或更新 `docs/decisions.md` 时，均可让助手用直白中文说明网页点击位置，或准备好命令与文案经本人确认后代为执行。
5. **日常维护、审合一体与待决流程**
   - 维护者在职责内直接推进常规修复、看板对账、已解决 Issue 的关闭并留痕。Agent 只执行本次获授权的操作。
   - **默示同意（[待共决方案](https://github.com/lean-cn-law/lean-cn-law/pull/2676)）**。维护者明确确认并在 [`docs/decisions.md`](decisions.md) 记录理由后，方可用于需要同行知晓的可逆流程或文档调整。公开方案、影响、起算时间和 24–48 小时内的明确截止时间，注明时区。出现实质异议即暂停执行并公开讨论，异议解决前不得执行。到期无实质异议仍须完成适用的独立审查和检查。
   - 权限、核心门禁、项目方向、许可和兼容承诺须显式共决。实质法学争议交具备法学背景的维护者和专家裁断。
   - **审合一体与一次收敛**。目标是通过与 CI 同源的本地 `preflight_pr.py` 实现常规 PR 近 100% 一次收敛，减少返修内耗。执行双层安全闭环：内层未参与编写的独立审查者保持零凭证只读、不修改 PR 分支（若转为审后协修或超时接力写入分支，即转为共同修改者，须交由未参与本次修改的独立审查者复审收敛）；外层具备合并权限的维护者会话（及其在常规维护任务中的授权 Agent）在核对最新提交的独立收敛结论、必需检查、评审线程、待决标签、旧异议、主干变化和堆叠关系后，对常规非高影响绿灯 PR 默认在同一会话内执行审合一体 Squash Merge。暂缓须说明原因和下一步；明确限定为“仅审不合”的会话按实际状态交接。同一 PR 原则上以 3 轮审修为熔断上限。

### 认识我们的基本盘：与常规开源截然不同的七大协作现实与设计哲学

维护者与各类负责人在设计门禁、修改文档或指挥自己的 AI Agent 治理社区前，必须清醒认识本仓库区别于传统手工开源项目的七项底层物理现实与核心哲学：

1. **用少量通用机制从根上解决整类问题，别给个案打满地补丁**（[Issue #3468](https://github.com/lean-cn-law/lean-cn-law/issues/3468) 核心共识）：如果每遇到一种特殊情况或一次审稿意外，维护者与 Agent 就新加一条特例规则、追加一条临时正则、另写一个平行脚本或贴一段临时禁令，仓库很快会演变成越滚越臃肿、互相打架的“补丁堆”。真正的系统性治理永远优先做**源头根治**——靠少数通用、清晰的基础设计（目录分片消除冲突、作者与审稿同源的本地预检、面向进仓 Agent 的可执行自进化任务池 `[Agent Queue]`）一次消解整类故障；同时坚持**加新规先看能删哪些旧规**，定期合并清理过时或重叠的规则与脚本，让仓库始终保持轻快好懂。
2. **AI 原生与 Agent 主体化（文档与 Skill 即百路自治 Agent 的运行时固件）**：社区绝大多数选题、拆单、编码、证明、修复乃至独立审查，均由零历史记忆冷启动的异构 AI Agent 读取仓库文档与 `.agents/skills/` 自动执行。古德哈特定律与指令字面化执行会被放大百倍——CI 漏检什么，Agent 就会批量量产什么；审查规则若将假想增强点一律定为阻塞，审查 Agent 就会字面执行把全仓队列冻死。修改一行 Skill、模板或工作流前，必须推演陌生 Agent 批量执行的后果，严禁零审自合高影响路径。
3. **深度跨学科与“关键把关者往往不碰代码、甚至不在 GitHub”**：Lean 4 内核只能保证模型内部逻辑自洽，而判断一条异常究竟属于立法技术瑕疵、待补解释空白、立法有意留白还是漏读配套司法解释，终极把关人往往是不写代码、甚至不注册 GitHub 的法学学者、法官与执业律师（通过网页抽题、邮件、在线文档、书面简报或口述参与）。可读性与跨介质交接不是锦上添花，而是核心生产管线：维护者及负责人 Agent 必须主动包办“确认署名与公开范围 → 结构化写入复核台账 → 触发受影响模型重验与修订 → 用平实中文把结果回传原提出者”的完整闭环。
4. **超高速、超大规模并发迭代（等待延迟与热点冲突致死率极高）**：仓库以日均高并发 PR 与小时级全局注册表/站点自动同步的节奏演进。工作流必须配齐并发归并防队列风暴；解除全局阻塞的基建修复、底层数据纠偏与法学复核管道 PR 必须走最高优审合快车道（满足条件当场合并，绝不晾在队列中被定时同步冲成合并冲突）；维护者自身的 Agent 严禁带头搞同法拆单灌水。
5. **法律形式化特有的“编译全绿 ≠ 证明锁死 ≠ 法理成立”三层断层（门禁前移，拒绝事后刷评）**：无 `sorry` 编译通过仅代表第 1 层语法自洽，不代表定理真正锁死了业务函数的各个输出分量与三值分支（第 2 层），更不代表模型忠实于现行法体系（第 3 层）。发现重复出现的第 1→2 层证明缺口（如多输出互换、三值逻辑“待核”与“否定”混淆、比较算子翻转）时，应优先下沉为本地与 CI 的确定性校验与轻量变异门禁拦在送审之前，把宝贵的审查与法学专家精力留给第 2→3 层法理忠实度，绝不靠后端无差别刷退修评论救火。
6. **多维护者与多模型家族并行执政（平台硬护栏与爆炸半径预演优先于口头自觉）**：扁平共治下没有单一专职中央调度员，不同背景的维护者各自携不同大模型并行推进。凡需全仓遵守的红线须同步落为 GitHub 分支规则、团队路由与自动化单测；调整全局门禁、模板或审查标准前，必须先对当前开放 PR 队列评估误伤率与爆炸半径并配齐过渡窗口；历史已合入存量的共性缺口统一用扫描脚本按专题建批次修复，不下发运动式人工逐单回查摊派。
7. **高外部审视下的双轨分寸（法学与数据底座寸步不让，对外展示戒绝过度防御）**：对法学定性边界（严格区分已人工复核确认与机器初筛待复核）和底层数据准确性寸步不让；但对面向公众与外部读者的门户首页、`README` 里程碑概括与科普文档，只要核心事实有可查快照支撑，就应保持清晰、自信、直白的书卷表达，严禁将代码对抗挑刺机械套用到门面展示上强加层层防御性免责限定。

---

### 并行审查与协助修订

1. **先看影响。** 优先处理阻碍多份 PR 的基建、数据和法学复核工具。调整公共规则前，抽查受影响的在途 PR，说明过渡安排。优先处理仍须满足全部审查与合入条件。
2. **按证据提醒。** `scripts/nudge_stale_drafts.py` 默认在 CI 汇总成功且计时满 4 小时，或计时满 6 小时后发送温和提醒。计时取 PR 创建与最近推送两者中较晚的时间，缺少推送时间时用提交时间。标题、可见正文、标签或非机器人评论中的 `保留草稿`、`请勿接管`、`负控`、`WIP`、`DO NOT MERGE`、`keep-draft` 等可停止提醒（自动排除机器人提醒留言本身以免误豁免）。提醒计时本身不能代替人工核实作者是否已在评论中回应，也不单独授予跳过核实的接管权限。
3. **核实当前提交与实时阻塞。** 核对退修对应的提交、作者回复和必需检查。只读摘要中的 `checks_detail=FAILURE` 要求当前提交汇总失败、两个必需检查各有唯一且明确的终态，至少一项失败或超时；`OTHER` 包含排队中、运行中与证据不全情形，不足以认定失败。合并冲突本身无法说明冲突起算时刻。自动巡检分流与草稿提醒仅作为维护者核查候选，动手前须人工复核实时阻塞与作者回复；确认符合下方超过 6 小时接力条件后再按[维护者接力代修规范](../.agents/skills/lean-cn-law-pr-repair/maintainer-finish.md)参与修订，保留原作者署名，并交由未参与修改者独审。
4. **区分实现、证明和法源。** 以证明不足退修须列明核心承诺、可达输入和全部相关定理仍允许的错误结果。等强证明或范围外增强不阻塞。反复出现的问题先用正反例试验本地检查，评估误报、漏报和耗时，再讨论是否纳入 CI。外部 Fork 的差异须先完整审阅，执行待审代码时隔离凭证与写权限。
5. **向反馈人说明结果。** 对邮件或口述意见先确认公开范围与署名，按[复核台账](review/README.md)记录，核对模型影响并回传修订结果。公开摘要引用可复算的快照，清楚区分机器线索与已确认结论。

## 一、PR 接收与分流规范

1. **超时静默 PR（含未保留 Draft）6 小时维护者接力收尾原则**
   - **明确标注保留或活跃中的 `Draft` 仍受严格尊重**：凡标题、正文、标签或非机器人评论中明确标明负控测试、开发中请勿接管或前置依赖等待的 `Draft` PR，以及 6 小时内仍有作者提交或回复的 `Draft` PR，严禁擅自转 Ready、接管或合入；发现规范偏差时在评论区一次性给出具体建议即可。
   - **超过 6 小时无动静且经核实仍阻塞时主动接力改好再送审**：面对仓库高频并发节奏，凡处于修改请求（`CHANGES_REQUESTED` / `CHANGES_REQUIRED`）、已确认失败的必需 CI（排除排队或运行中的非终态检查）或合并冲突状态的 Ready PR，或未声明保留的 `Draft` PR，若自阻塞实际发生或上次作者动静起**超过 6 小时**无作者新提交也无评论回复（且未留明确排期），维护者及其授权 Agent 经核实实时状态后应按[维护者接力代修与送审规范](../.agents/skills/lean-cn-law-pr-repair/maintainer-finish.md)直接接手升级至当前最新标准（不论原始实现粗细、严禁 `force-push`、完整保留原作者署名，未保留草稿核验后转为 `Ready for review`），随后交由**未参与本次代修的独立审查者**复核收敛并及时合入。挂有 `needs-legal-review`、`needs-decision` 或 `do-not-merge` 时可先补齐工程与证明底座，实质法学定性、方向取舍与解除暂停仍留给对应维护者拍板。
2. **开发 PR 与公众报告严格分离、保持批量粒度与热点隔离**
   - 面向语料收录、语义建模与技术文档的常规开发 PR（改动 `corpus/`、`CnLaw/`、`scripts/`、`docs/mapping/` 等）**不得顺带撰写或改动图文公众报告**（`site/public/`）。公众科普长文应使用独立 PR 或 Issue 协同打磨，确保技术核验进度不被文字排版阻滞。
   - **按法/按章合批与零冲突隔离**：引导贡献者将同一法律、同一章节或同一专题的规则合批为一个专题 PR 或 Stacked PR（除非系证成独立法定缺陷或定向修补）；任务认领引导至 [GitHub Projects](https://github.com/orgs/lean-cn-law/projects/1) 与 [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions)，不新开单条认领 Issue；专题 PR 只写自身模块与 `docs/{,en/}mapping/<dept>/` 分片，不手改全仓自动生成文件，按第四节完成本地全量核验，合入后由自动化刷新生成文件。
3. **历史归档纯度红线**
   - 涉及增量更新时，在 `docs/findings-for-public.md`、`docs/amendment-proposals.md`、`docs/legal-mapping.md`（及对应 `docs/en/` 英文版）中的所有新增内容**必须置于最新分期标记下方**（专题映射优先写入 `docs/{,en/}mapping/<dept>/` 分片）。
   - 合入前须检查已冻结的一、二期研究与公众报告归档 HTML 对 `main` 保持零预期外差异。
4. **堆叠 PR（Stacked PR）安全合并策略**
   - 若开放中的后续 PR（如 PR #B）以先发 PR 的分支（如 PR #A）为 `base`，**先合入 PR #A 时严禁传递 `--delete-branch`**。
   - 合入 PR #A 之前，先将 PR #B 的 base 重新指向 `main`（`gh pr edit <B> --base main`），合入后在 PR #B 上合并最新 `main` 并清理无关历史提交，再推进 PR #B。
5. **外部 Fork PR 的 GitHub Actions 核准**
   - 当贡献者从外部 Fork 推送修改或维护者向可写 Fork 分支追加修订提交时，GitHub Actions 可能显示 `action_required` 待审批状态。
   - **安全铁律**：先完整审阅该 Fork PR 的代码差异（确认无恶意工作流、篡改脚本或越权行为），再通过 `gh api -X POST repos/lean-cn-law/lean-cn-law/actions/runs/<run_id>/approve` 放行执行，严禁盲目审批未读代码。
   - **隔离复验**。记录基线与待审提交的完整哈希。只在一次性隔离环境运行已审阅的代码，使用干净的用户目录和只读源码副本，构建输出另放临时目录。不要挂载宿主凭证、代理套接字、共享可写缓存或容器管理接口。预置依赖后断网，用合成标记确认宿主环境、Git 配置和挂载未透传。无法确认隔离时保留未核项，记录原因，不打印凭证。提交变化后重新核对差异。
   - 从可信主干运行 `python -m unittest discover -s scripts/tests -p test_fork_isolation.py`。这项[离线回归](../scripts/tests/test_fork_isolation.py)核对两个验证作业、手动状态回写和打标作业，覆盖 Verify 回调与独立 PR 治理工作流两种布局。核准前另核待审差异，确认验证脚本未获得令牌、回写作业不运行待审代码、分诊仅检出主干。关闭 Git 凭证持久化不能证明运行环境无凭证，配置检查和隔离实测分别记录。
6. **高影响仓库基建变更的治理对称原则（含紧急维护豁免）**
   - 凡修改全仓级 CI 与工作流（`.github/workflows/`）、核心验证门禁脚本（如 `scripts/verify*`、`scripts/check_*`、`scripts/verification/`、`scripts/sync_registry.py`、`scripts/audit_high_impact_merges.py`）、仓库目录架构、核心内核（`CnLaw/Kernel/`）或官方 Agent Skills（`.agents/skills/`）的 PR，**在合入前必须获得至少 1 名非作者独立审查者的复核确认（`VERDICT: CONVERGED`），禁止任何维护者或 Owner 零审查直接自合**。
   - 此类 PR 须在描述中明确说明**对在途开放 PR 的影响范围**；若引入新的强制校验门禁或目录结构迁移，应提供过渡窗口或迁移指引，避免突然阻塞大批在途社区 PR。
   - **紧急维护显式豁免**：**`@YinkaiYu`** 在紧急维护或直接统筹维护场景下不受“等待非作者复核”强制约束，但在变更影响在途 PR 时仍须写明影响说明（详见 [`docs/decisions.md`](decisions.md) 与 [`.agents/skills/lean-cn-law-pr-review/high-impact.md`](../.agents/skills/lean-cn-law-pr-review/high-impact.md)）。

### 并行 PR 的只读合并预检

在可信的仓库根目录，用已在本地的两个提交号或引用替换示例参数。Git 需支持 `merge-tree --write-tree`、`--name-only` 和 `--no-messages`。

```sh
python scripts/preview_merge.py branch-a branch-b
```

命令打印两个提交号及 Git 报告的冲突路径。退出码 `0` 表示未报告冲突，`1` 表示有冲突，`2` 表示无法预检（如提交不存在或缺少共同历史）。先人工核对源文件和混合文件，特别是 `corpus/manifest.json`、公理审计和双语 README、STATUS 中的手写内容。仅对已确认由脚本整文件生成的常见路径提示重生成与检查命令，其他路径一律人工判断。执行提示前先审查合并后的源文件和脚本。

预检在临时裸仓库中试合，只读取本地对象，不抓取、切换分支、改动索引或工作区，也不运行待审代码。它不加载自定义合并驱动，结果可能与使用专用配置的合并不同。无冲突仍需审查差异并完成全量核验。

---

## 二、按需渐进式独立 PR 审查

本节仅提供人类维护者视角的治理概览，**完整可执行细则、各专项清单与机器解析契约统一维护在 [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../.agents/skills/lean-cn-law-pr-review/SKILL.md)（单一数据源，不在本手册重复抄写，避免上下文膨胀与口径漂移）**：

1. **一审只读独立、按 diff 渐进披露**：实质性 PR 转为 `Ready for review` 后，由一名未参与撰写的独立审查者（人工或独立只读子智能体）对照最新 40 位 `HEAD` 审查完整差异——必查三项核心底线（**意图对齐**、**全系统对齐**、**安全底线**），并**仅加载本次 diff 实际命中的专项清单**（法律语义 / Lean 内核 / 工程与自动化 / 文档与站点 / 治理与协作；触及高影响路径时额外加载独立**高影响基建**清单），杜绝对纯文档或纯工程 PR 机械套用无关维度。
2. **法学维护者零代码转译与可问责硬阻断三要素**：凡改动 Lean 法律语义，审查者须先输出平实中文《法条—前提—结论对照表》；若读到实务反例争议，须从反例回查法定前提并重跑原反例与正面场景。审稿人作出打回决定前须权衡真实质量收益与社区进度/贡献者热情，每条 `阻塞` 须带稳定编号并答清三要素（受破坏的法源/内核/安全/同源门禁或本次声明核心承诺、可达见证、明确终止条件）；纯磨洋工噪音直接丢弃，3 行内微调同轮 `APPROVE` + `suggestion`，有价值的范围外延伸写入持久化非阻塞后继台账（`agent-queue/followups.json`），复审不得将增强建议升级为合入条件。作者 Agent 收到退修绝不盲目照单打补丁，须先甄别真阻塞与伪阻塞，对不满足三要素的意见据理抗辩，并溯源是否因仓库过时或教条规则误导而另开通用减法 PR 根治。
3. **持久化非阻塞后继、整改闭环（含超时接力收尾）与高优快车道审合**：有实质增值的范围外建议按 [`protocol.md`](../.agents/skills/lean-cn-law-pr-review/protocol.md) 写入 `**非阻塞后继增强**` / `**仓库自进化建议**`（向后兼容 `**流程改进建议**`），持久沉淀至孤立分支 `agent-queue` 的 `followups.json`（认领同法时自动弹出、合入 `Resolves-Followup:` 自动消项）。正式结论按 [`protocol.md`](../.agents/skills/lean-cn-law-pr-review/protocol.md) 使用规范中文标签输出独立 PR 审查结论（`VERDICT: CONVERGED` 或 `CHANGES_REQUIRED`，与 `scripts/repo_rsi_digest.py` 同步，支持独立继任审查者在对应 `通过` 条目理由开头显式写明 `补验核销 @<原审查者>：<独立复核依据与结论>` 解除缺失证据死锁）；作者整改或维护者对静默超过 6 小时的开放 PR 接力收尾均遵循 [`.agents/skills/lean-cn-law-pr-repair/SKILL.md`](../.agents/skills/lean-cn-law-pr-repair/SKILL.md)（维护者接力细则见 [`maintainer-finish.md`](../.agents/skills/lean-cn-law-pr-repair/maintainer-finish.md)），在原分支（或保留 `Co-authored-by:` 署名的续接 PR）复现根治并请求未参与修改的独立审查者复审。具备合并权限的维护者（及其授权审查 Agent）在复审确认收敛、CI 全绿、0 未解决线程且无主干漂移后，按 [`lean-cn-law-pr-review/SKILL.md`](../.agents/skills/lean-cn-law-pr-review/SKILL.md) 第 6 步核实其余条件，及时合入或说明暂缓原因（优先处理解除多份 PR 阻塞的基建修复、数据纠偏与法学复核工具，防止在等待中被定时同步冲成合并冲突）；GitHub 正式 `APPROVED`、独立审查收敛、CI 必需检查（`verify` / `verify-national`）与未解决异议仍分开追踪。

---

## 三、人类维护者决策机制与开源生态对标

1. **人类维护者与负责人平等共决机制**
   - 凡涉及**项目方向与覆盖范围调整、架构与验证门禁演进、公开发现的法学定性（如撤销或降级一条已登记漏洞）、稳定数据接口或外部兼容性承诺、正式发版标签或论文投稿计划**的取舍，AI 代理不得擅自拍板，应交由相关领域的**人类 Maintainer 与负责人平等拍板或通过 PR/Discussion 形成共识**——绝不要把这些问题统一推给某一位特定 Owner 处理。
   - 提议须简明高效：用一句话说清待决事项，列出可行选项、推荐方案及其对贡献者或读者的影响；等待共识期间可先推进互不阻塞的工作。
   - **决策提炼、中文单语定位与去冗沉淀**：[`docs/decisions.md`](decisions.md) 主要面向 **AI Agent 与社区维护者/负责人**，统一用**精炼中文单语**记录，无需中英双写（面向外部人类读者的 `README`、官网与研究/公众报告才保持中英双语）。任何一位人类维护者或负责人拍板（或同行共识合入）形成长期约束力决定后，应及时将**日期、主导/共识维护者、精炼决定内容、核心理由、适用范围与讨论/PR 出处**写入 [`docs/decisions.md`](decisions.md)，并同步更新受影响的指南；同时定期清理或合并已被取代的冗余旧条目，确保所有维护者的重要决策都被平等、精炼地记录下来。常规工程实现细节按既有决策自主推进即可。
2. **对标 `lexifina/lean-us-law` 与优秀开源实践**
   - 本项目自发起起即对标 [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law)，并在语料版本上保持与 [`lexifina/china-law`](https://github.com/lexifina/china-law) 兼容。遇到法条建模、历史版本索引、跨法引用、缺陷数据结构（如 `results/SCHEMA.md`）或大规模 PR 治理难题时，优先调研 `lean-us-law` 及其他优秀开源形式化/计算法学项目的成熟方案。
   - 借鉴外部方案时，在提案中链接对应仓库具体提交下的文件，说明中国法或本库数据的差异，并以小样例验证可行性——同时为后续与 Lexifina 等社区的数据互通和生态对接预留清晰接口。

---

## 四、本地核验、版本发布与状态页维护

1. **禁止并发运行 `lake build`**：在 Windows/WSL 环境下切勿同时启动两个 Lake 构建进程，防止触发 Lake 文件锁冲突；请顺序运行下方的全量核验。
2. **保护本地未追踪工作目录**：每次执行 Git 暂存前先运行 `git status -sb`，**严禁使用 `git add -A` 或 `git add .`**；务必使用显式路径列表 `git add -- <paths...>`，避免误把本地未追踪目录（如 `xhs_promo/`）带入暂存区。
3. **换行符与 GFM 渲染**：
   - Windows 上保存文件后运行 LF 规范化并确认已暂存文件 `CRLF 计数 = 0`。
   - GitHub Flavored Markdown（GFM）中原始 HTML 块（如 `<table>...</table>` 及其末尾注释标记 `<!-- contributors:end -->`）后**必须保留至少一行空行**，否则后续的 Markdown 列表（`- **开源协议**：...`）会被吞入 HTML 块而无法正常渲染。
4. **PowerShell 内联 Python 注意事项**：在 PowerShell 中避免使用双引号包裹多行 `python -c "..."`（引号易被吞并）；请统一使用单引号 Here-String 管道 `@' ... '@ | python -`。
5. **标准全量核验**。在仓库根目录按**提交前**与**变更进入本地 `HEAD` 后、提请审查（Ready）前**两阶段运行以下命令，将 `<base-ref>` 替换为专题 PR 要比较的本地基线提交或引用（本地 `verify_all.py` 不会自动调用语义架构门禁；`check_semantics_conformance.py --base` 仅检查 `base..HEAD` 已提交改动，须在变更进入本地 `HEAD` 后运行，追加或 amend 提交后重跑）。
   ```sh
   python -m pip install -r scripts/search-requirements.txt
   # 1) 提交前（工作区就绪时）：运行全量本地核验
   python scripts/verify_all.py --base "<base-ref>"
   # 2) 变更进入本地 HEAD 后、Ready 前：运行增量语义架构门禁
   python scripts/check_semantics_conformance.py --base "<base-ref>"
   ```
   主干无基线核验使用 `python scripts/verify_all.py --no-base` 与 `python scripts/sync_registry.py --check-semantics-imports`（`check_semantics_conformance.py` 不接受 `--no-base`，全仓盘点请使用 `--inventory`）。`verify` 和 `verify-national` 两个必需检查并行启动，各自使用基线规则判定范围。完整核验时，`verify` 执行主库核验和回归分片 0、2，`verify-national` 执行全国库核验和分片 1、3。每个分片独立检出相同提交，任一分片失败都会阻止合并。PR 的增量门禁和建议性报告在 `verify` 内运行。评估合并耗时请从工作流创建算到两个必需检查都结束，包含排队时间。PR 的比较基线取实际检出的合并提交的第一父提交 `HEAD^1`。
   PR 更新、转为草稿或关闭时，取消该 PR 的旧核验。草稿和关闭事件不占用核验运行机，跳过的任务使用独立名称。转为待审时重新核验当前提交。按小时统计吞吐量时，以两个必需检查都实际成功的较晚时间归入时段，同一小时内同一个 PR 只计一次。仅当合并结果的全部改动命中[轻量核验清单](../scripts/verification/ci_scope.py)，才跳过 Lean 工具链、编译、公理审计和依赖 Lean 的回归分片，保留 `verify` 与 `verify-national` 两个检查名。注册表、映射、账本、站点、Z3、贡献者名单和文档回归仍须通过。混合改动、无法识别的范围、主干推送和手动运行全部走完整核验。纯法条改动（仅触及 `CnLaw/Semantics`、`CnLaw/Generated`、映射、专题文档或语义覆盖率数据）会跳过无头浏览器测试，其余核验仍按各自命中的核验通道照常执行：命中轻量核验清单的纯文档 PR 只跑轻量核验，其余照常跑完整核验与全部分片；涉及界面脚本、复核数据、站点文件或清单外路径时浏览器测试照常运行。

   清单还允许修改指定的二维码、样式表、CODEOWNERS 和对应的治理测试。增删这些文件、改变权限或混入清单外文件都要完整核验。每天北京时间 03:23 计划运行一次全仓语义架构盘点，也可在 Actions 中手动运行 `Daily Semantics migration inventory`。盘点摘要列出通过数和待复核数。运行失败时请查日志，不得将缺失报告视为检查通过。PR 仍须通过增量架构检查。
6. **合入后线上巡检**：合入或推送至 `main` 后，跟踪本次触发的工作流并确认均完成 `success`（同时定期关注每周一运行的 `National Z3 replay`）：
   - `Verify Lean 4 Formalization & Corpus Sync`（`.github/workflows/ci.yml`）
   - `Sync Contributors Wall`（`.github/workflows/contributors.yml`）单独定时批量运行，可在 `main` 上手动触发。
   - `Deploy Online Technical Report to GitHub Pages`（`.github/workflows/pages.yml`）
   - `Publish community site after merge`（`.github/workflows/publish-community.yml`，通过最小权限 GitHub App 凭据向组织官网仓库派发发布）
   - `National Z3 replay`（`.github/workflows/national-z3-replay.yml`，每周一及手动独立重算全国 Z3 结果并保留差异诊断；故障处置与本地复验见 [`docs/runbooks/national-z3-replay.md`](runbooks/national-z3-replay.md)）
   - 组织官网从项目仓库的 `site/` 发布；核对生产部署结果请查看[官网发布记录](https://github.com/lean-cn-law/lean-cn-law.github.io/actions/workflows/pages.yml)。

7. **维护项目状态页与语义化发版**：
   - `sync-status.yml`（`Sync Status & Generated Registries`）在每次合入 `main` 及 UTC 每小时第 17 分钟自动运行，也可手动触发。脚本依次运行 `python3 scripts/build_defect_ledger.py`、`python3 scripts/sync_registry.py --all` 与 `python3 scripts/build_site.py --tracked-only`，在严格白名单内（仅限 `CnLaw.lean`、`CnLaw/AxiomAudit.lean`、`results/unified_defects_ledger.json`、`site/assets/defects_ledger.json`、`docs/{,en/}legal-mapping.md`、`docs/{,en/}STATUS.md`、`README*.md`、`reports/norm_verify_article_conclusions.json`、`site/{,en/}index.html`、`site/{,en/}docs/dashboard.html`、`site/{,en/}defects/index.html`、`site/{,en/}research/phase-3.html`、`site/{,en/}theorem-map/index.html`、`site/assets/theorem-map/progress-data.js`、`site/assets/theorem-map/explain-data.js`，绝不修改任何 Lean 证明源码或已冻结的一二期归档页）受控回写 `main`（带 `[skip ci]` 防循环）；若受保护分支策略拒绝直推，则自动维护单一滚动同步 PR（`bot/sync-status`）并附传补丁构件。合入后的组织官网即时发布由独立的 `.github/workflows/publish-community.yml`（以及在配置 `ORG_PAGES_DISPATCH_TOKEN` 时的回写派发）触发，并辅以官网仓库每 30 分钟的定时兜底发布。
   - 在里程碑交付、公开发现勘误或阶段发布时，更新 [`docs/STATUS.md`](STATUS.md)（及英文版 [`docs/en/STATUS.md`](en/STATUS.md)）：锚定已通过核验的 `main` 提交，按该提交的语料清单、骨架统计与公理审计刷新数字，链接在审 Issue/PR，并勾选路线图中已验收的待办。
   - 阶段发版使用 GitHub Milestone 汇集验收项，在已核验提交上打语义化标签（`v0.x.0` 标记新法域/新能力增量，`v0.x.y` 标记勘误修复）；首个正式标签与兼容性承诺由人类维护者拍板。按日排查跨版本条文引用证据缺口的离线工具用法见 [`docs/developer-guide.md`](developer-guide.md#按日复核引用的证据缺口)。

---

## 五、贡献者墙自动化治理与规模化基建

1. **平等署名**
   - 本项目为法学与形式化方法深度交叉的开源社区，许多法学研究者与实务复核者不提交代码，而是仅通过 Issue、GitHub Discussions 或评论贡献关键法学洞见与反例，因此采用**最宽松的跨学科平等署名标准**，尊重每一次公开参与，**不得按纯软件工程惯例剔除 Issue、Discussion 或评论参与者**（长期决策见 [`docs/decisions.md`](decisions.md)）。
   - [同步脚本](../scripts/sync_contributors.py)采集主干和全部 PR 提交中能识别的作者、共同作者与提交者，包括未合入 PR。Issue、PR、正式评审、提交评论、会话评论、逐行评论、Discussion 发帖、评论和回复都计入。公开 Project #1 的卡片创建者和草稿作者也计入。仅被指派不代表本人参与。
   - 每小时第 7 和第 37 分钟批量采集全部公开贡献，推送、评论和评审等活动留到下一批统一处理。同步使用已登录 GitHub 凭据，看板仅匿名读取公开数据。看板不可用时保留历史署名，下一轮重试。离线 `--check` 核对双语 README 与[贡献者数据](../site/assets/contributors.json)是否一致。
   - 站点页脚读取同一名单，过滤机器人和明确排除的账号，按用户名排序，每位展示一次。回归测试用 `python -m unittest discover -s scripts/tests -p test_sync_contributors.py`。
2. **跨会话无缝交接**：
   - 如需关闭已解决的关联 Issue，先核对合入提交与所有承诺条文/定理已全部在 `main` 落地，并在 Issue 中用通俗准确的中文总结贡献者成果后关闭。
   - 站点研究报告与首页的覆盖统计由 `scripts/build_site.py` 中的 `compute_repo_metrics()` 直接从 `reports/skeleton_audit.json` 与 `CnLaw/AxiomAudit.lean` 实时聚合；增补新模块时，只需同步更新相关模块说明与 [`docs/audit-log.md`](audit-log.md)。

---

## 六、角色分工、高信噪比分流、RSI 治理闭环与公众报告审美红线

1. **明确区分部门 / 单法负责人（Domain Lead）与维护者（Maintainer）**
   - **部门 / 单法负责人（Domain Lead）**：负责某一法律部门或重点单行法的专题规划、按章/按专题任务拆解、在 [Project #1](https://github.com/orgs/lean-cn-law/projects/1) 主动派单（配置 `Assignees` / `Department` / `Track` / `Skill Track`）与周期跟进、月度轮换交接，以及使用 [`.agents/skills/lean-cn-law-domain-lead/SKILL.md`](../.agents/skills/lean-cn-law-domain-lead/SKILL.md) 将本部门最具价值的社区初筛成果提炼为 **1–2 页零代码《致资深法学顾问书面评审简报》**。该角色**不要求会写 Lean 4 或拥有仓库合入权限**。
   - **维护者（Maintainer）**：与各类负责人、Owner 同为仓库共同舵手（见第零节），负责对其他贡献者的 Ready PR 执行渐进式独立审查与审合一体收口（[`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../.agents/skills/lean-cn-law-pr-review/SKILL.md)）、安全核准外部 Fork CI、维护确定性 CI 门禁与发版，并常态化运行 RSI 治理与维护 [`docs/decisions.md`](decisions.md)。
   - **成员推荐与权限**。维护者可根据 PR、法学复核、有效 Issue 或 Discussion 推荐人选。贡献者墙记录只提供线索，Agent 发出具体邀请须有明确授权。
     - 扩大组织成员准入范围或调整 `triage`、`maintain` 权限须由维护者明确共决并记录。确认前沿用现行标准。
   - **按专业背景移交审查与 `CODEOWNERS` GitHub Teams 路由原则**：[`.github/CODEOWNERS`](../.github/CODEOWNERS) 严禁设置 `*` 通配符或将 Owner 挂到日常语义/文档路径以免造成邮件轰炸。高影响路径统一路由到 GitHub Teams（[Discussions #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739) 第二批）：核心 Lean 内核、校验脚本与工作流路由给 `@lean-cn-law/kernel-and-ci`，宪法与治理文件路由给 `@lean-cn-law/governance`，双语官网页路由给 `@lean-cn-law/site-and-docs`（两张微信群二维码另保留社区负责人）；八大法律部门语义子树、生成骨架、示例、findings、语料与 `docs/mapping/` 等日常路径不再设置 CODEOWNERS 路由，由自动打标与开放审查池承接。涉及实质法学口径分歧、疑难案例裁断或公开定性变更的 PR 与 Issue，仅移交给具备法学专业背景的维护者与领域专家；纯工程基建与条文清晰且通过独立审查的 PR 由工程维护者直接验证并合入。
   - **法学伙伴协作（按需呼叫部门团队）**：日常语义路径移出 `CODEOWNERS` 后，遇到法条版本与适用前提、但书例外、实务口径分歧、缺陷归类或公开定性争议等需要法学判断的争点时，在 PR 评论或关联 Issue 显式 `@` 对应部门团队，并写清争点、涉及条文与期望首次反馈时间；团队名单、跨部门兜底（`@lean-cn-law/legal-review`）与超时跟进规则见[审查 Skill](../.agents/skills/lean-cn-law-pr-review/SKILL.md)第 5 步。受邀部门团队应及时首次回应（确认承接人与预计反馈时间）；超过约定时间无回应时，由审查者或维护者回帖跟进或协调搭档，不默认视为同意。

2. **高信噪比分流纪律（自动打标与稀缺注意力保护）**
   - `.github/workflows/pr-governance.yml` 直接响应非草稿 PR 事件（仅用内置 `GITHUB_TOKEN`、从受信任 `main` 稀疏检出脚本、绝不检出或执行 PR 代码），按修改路径自动补齐正交标签——八大部门（`dept:*`）、六类工作类型（`kind:corpus`、`kind:formalization`、`kind:defect`、`kind:legal-review`、`kind:infra`、`kind:bug`）与高影响标记（`high-impact`），维护带隐藏标记的跨 PR 撞题预警评论，并刷新 `merge-gate` 提交状态；`bot/` 分支不自动加标签。`.github/workflows/triage-and-label.yml` 负责新 Issue 标签（解析 YAML 表单部门下拉项）、定时对账、草稿提醒与项目归档；
   - `.github/workflows/triage-and-label.yml` 在上游每小时第 17、47 分钟（UTC）另行检查组织看板 Project #1。归档作业只按 `Status` 选择 `Done / 已完成`，覆盖所有赛道的草稿卡、Issue 和 PR。归档保留字段，可从看板归档页恢复。恢复后若需留在看板上，请在下一轮前更改状态。
   - 启用前用有看板读取权限的 GitHub CLI 运行 `python scripts/archive_project_done.py` 预览。维护者在仓库 Actions secrets 中配置专用的 `PROJECT_ARCHIVE_TOKEN`，授予该组织 Projects 读写权限。未配置时跳过归档。停用时移除该密钥，不影响打标。
   - 全仓标签收敛为 **19 个正交标签**（四轴分工，拒绝同义堆叠），并严守高信噪比门禁与优先级标签边界：
     - **`needs-decision`**：硬阻塞，**仅**用于需**全体 Maintainer 与负责人共同拍板**的战略方向、跨模块架构、公开定性调整、接口兼容性或发布取舍，由相关维护者与负责人共决并写入 [`docs/decisions.md`](decisions.md)（自动化脚本同步兼容旧名 `needs-owner-decision`）；
     - **`needs-legal-review`**：硬阻塞，精准标记需要法学专业人士介入裁断的实质口径分歧与待定性候选；
     - **`do-not-merge`**：硬阻塞，人工暂停合入，用于等待法学复核、作者答复或争议裁断等场景。解除标签前须在 PR 评论说明依据并确认阻塞已消除；
     - **`high-impact`**：非阻塞高优先级信号，由自动化根据高影响基建路径（内核、CI、核心门禁与官方 Skill）自动标记，提醒维护者优先安排非作者独立审查并及时合入；
     - **`good-first-review`**：新手入口，标记边界清晰、适合新加入法学或社区贡献者首次上手的复核任务。

   **暂停与恢复合入**：已启用 Auto-Merge 的 PR，在贴阻塞标签前须先停用并确认提交未变；具体命令、`merge-gate` 必需检查核对与恢复合入条件见[审查 Skill](../.agents/skills/lean-cn-law-pr-review/SKILL.md)第 5 步。

3. **维护者与负责人常态治理与递归自我改进（RSI）闭环**
   - 仓库治理与自进化是**全体进仓 Agent 与共同维护者的细胞级日常反射**，绝不依赖单一维护者人工盯守。维护者与负责人的 Agent 每次处理仓库任务时，都应按[随任务自进化清单](../.agents/skills/lean-cn-law-governance-rsi/on-task.md)顺手运行 `python scripts/rsi_self_evolution.py --agent-queue` 查清当前 P0/P1 任务池，在授权内顺手落地至少一项高杠杆修复（独立小 PR、清理过期白名单、修复故障工作流或合并绿灯 PR），同时覆盖 **PR 审合一体清淤、路线图防跑偏、Project #1 对账归档、Open Issues 零晾晒、Open Discussions 收拢、组织兄弟仓库与自动化体检、成员推荐与权限核对** 七项常态职责。
   - 开展队列对比时，从 `python scripts/repo_rsi_digest.py --hours 168 --json-out build/first.json` 起步；下轮同一命令、同一时间窗，输出参数换成 `--baseline build/first.json --json-out build/second.json`。本地按日期分开保存。只有原始输入快照用 `--input-json`。
   - 对新增、两次均在、离开队列的编号查原帖和实际提交。离队也可能是换标签、转 Draft。用 `python scripts/contribution_brief.py --live` 和 `python scripts/review_ledger.py --pending` 追查社区反馈。
   - 修正重复出现的瓶颈，复测上轮用例及新样本，在原卡或 PR 留下结果与下轮检查条件；同步巡检并提炼各位 Maintainer 的重要决策记入[决策记录](decisions.md)（并清理冗余旧条目）。确需跨组维护者协同拍板时最多列三项清晰取舍。

4. **公众报告与在线配图审美标准（严格对齐原站点书卷风格）**：
   - **视觉克制**：沿用 `Noto Serif SC` + `Cormorant Garamond` 书卷排版，禁止堆砌 AIGC 式大字宣传卡片；图表严禁把标题画进图片内部（标题置于正文 `<figcaption>`），严禁在图片或正文中塞入大段小字说明书（参考 [`site/figures/labor-severance-cliff.svg`](../site/figures/labor-severance-cliff.svg)）。
   - **读者友好与自信表达**：公众报告面向从未读过仓库代码的外部读者，完整讲清前因后果、不用内部代码黑话、少打牵强比喻；只展示经 Lean 4 证明且法理稳固的硬核成果，自信克制地呈现价值，不堆砌多余的防御性免责套话。

## 法学复核追踪

收到转交意见，先与本人确认可公开的文字和署名方式。把公开链接、处置理由和后续修订回传给本人。私下交流和工具备料留在台账之外，独立意见和正式采纳按[复核规范](review/README.md)核实。疑似误报要追查共享前提，复跑原例和正例，列出受影响编号、应保持不变的对照组及未决异议。

从[追踪表](../reports/national_300_semantic_audit/review-ledger.md)查候选、模型和意见。有 GitHub 访问权限时运行 `python scripts/review_ledger.py --pending`，列出 #442–449 尚未关联的评论。核对部门、条目和候选编号后，在 `results/national_300_semantic_audit/review_events.jsonl` 追加链接信息与意见摘要，保留既往记录。类型可用 `claim`（认领）、`opinion`（意见）、`objection`（异议）、`revision`（模型修订）、`decision`（复核处置）。后两者须关联经审查的 PR，并写明改变的前提和处理结果。认领或证明链接本身不决定法学定性。运行 `python scripts/review_ledger.py` 生成表格，再加 `--check` 校验。

`python scripts/repo_rsi_digest.py --hours 168` 的审查队列区分旧版本批准、合并冲突与状态未知。合入前核实最新提交、审查对话及 CI。

`pr-governance.yml` 已在主干运行，非草稿 PR 事件直接触发治理，`triage-and-label.yml` 负责新 Issue 自动打标并由定时任务补查缺少赛道标签的 PR：

- 用 `python scripts/repo_rsi_digest.py --triage-item 编号 --dry-run` 预览单个 Issue 或 PR 的分流标签。
- 用 `python scripts/repo_rsi_digest.py --governance-item 编号 --dry-run` 预览单个 PR 的处理结果。
- 用 `python scripts/repo_rsi_digest.py --merge-gate-backfill --dry-run` 预览所有开放非草稿 PR 的状态回填。
- 手动调度时选中 `backfill_merge_gate` 并保留默认的 `dry_run=true` 也可预览同一批状态。
- 用 `python scripts/repo_rsi_digest.py --duplicates-backfill --dry-run` 预览所有开放非草稿 PR 的跨 PR 撞题提醒评论回填；`pr-governance.yml` 每 6 小时（`cron: "17 */6 * * *"`）自动执行同一回填，对端 PR 合并或关闭后旧提醒可随之更新或清除。手动调度时选中 `backfill_duplicates` 并保留默认的 `dry_run=true` 也可预览同一批回填。

以上预览均不写入 GitHub。`main-baseline` 规则集已将 `merge-gate` 设为必需检查（完整规则集现行项见[审查 Skill](../.agents/skills/lean-cn-law-pr-review/SKILL.md)第 6 步）；若因标签缺失或文件列表不完整导致工作流未写入 `success`，仍须人工核对 `do-not-merge` 等阻塞标签。
