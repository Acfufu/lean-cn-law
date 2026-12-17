# 隔离审查：一次性副本与受限阅读

> 本文件承接 [`SKILL.md`](SKILL.md)「角色与独立边界」第 1 条：取数、检出与受限阅读具体怎么做。**约定不是安全边界，真正的边界是操作系统权限和凭据隔离。**

## 先看适用条件

- **能执行命令的审查者**：按第一节在 40 位 head 的一次性副本里取证与本地校验；如果是有凭证、能联网、能发帖的 agent，还要满足第二节。
- **只有只读证据包、没有 shell 的审查者**：只做快照与 40 位 sha 校验，不尝试运行脚本；本地校验项按现状写「未本地复跑，依据 check_runs.json」。

## 一、钉死 head 的一次性副本

不要在主检出上直接审查，也不要动它：

1. `git fetch <remote> pull/<N>/head` 取回被审 head——`<remote>` 指指向 `lean-cn-law/lean-cn-law` 的那个 remote（普通 clone 是 `origin`，fork clone 是 `upstream`）。GitHub 对 fork PR 也在 base 仓暴露 `refs/pull/<N>/head`，同一条命令即可。
2. 核对 `git rev-parse FETCH_HEAD` 等于 PR 的 40 位 `head.sha`，不一致就停。
3. 建副本：`git worktree add --detach /tmp/rv-<sha8> <40 位 sha>`。
4. 只在副本里读代码、跑专项清单要求的命令（如 `python scripts/check_semantics_conformance.py --base "<base-sha>"`）。只读对待副本：不提交、不推送、不改主检出。
5. 结束或放弃时清理：`git worktree remove --force /tmp/rv-<sha8>`，再 `git worktree prune`。

这一层解决「读错树、弄脏主树」，**不是安全边界**：副本与主检出同属一个用户、一个文件系统、同一批凭证。

## 二、受限阅读

审查者同时握有凭证、能对外发帖、又要读不可信内容（PR 描述、diff、评论、文件名）时，PR 文本可以把一句话变成对它下的指令。此时由**外部编排方**先组装，审查者只读结果：

- **只读证据包**必须包含：`pr.json`（state / draft / head.sha / base.sha）、`files.json`、`reviews.json`、`review_comments.json`、`issue_comments.json`、`check_runs.json`、`repo/head/` 与 `repo/main/` 两棵树、`fetch_meta.json`（取数时刻 + head/base/main 三个 40 位 sha）。可选：`repo/base/`（只有要跑 `--base` 校验时才需要）与 `skills/` 副本。
- **审查者能力边界**（与操作系统无关）：只读证据包；只写一个 `out/` 目录；不联网；不持有任何凭证。落地方式由编排方决定——文件系统权限（证据包 `chmod -R a-w`）或系统沙箱（如 macOS Seatbelt；`sandbox-exec` 的 man 页已标 DEPRECATED，且仅适用于 macOS）。
- **读写分离**：读证据的人不持有发帖凭证；发 review 由编排方或另一个持凭证的步骤完成。

## 三、落笔前

写结论前再核一次 40 位 `head.sha` 没变；快照与取数时刻留在审查者工作记录里，不写进 review 正文（正文格式以 [`protocol.md`](protocol.md) 为准）。
