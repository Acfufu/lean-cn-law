# 全国法律 Z3 周检

目标是发现全量重算与已提交报告之间的差异。背景和隔离实验见 [Discussion #2042](https://github.com/lean-cn-law/lean-cn-law/discussions/2042)。

## 运行范围

- 在默认分支每周一 03:17 UTC 运行，也可在 Actions 中选择 **National Z3 replay** 手动运行。定时执行可能排队。
- 独立于 pull request 和普通推送。工作流只读仓库，不提交生成物，不使用外部通知服务。
- 依据已提交的筛查记录和现有筛选规则核对复核清单，再从固定版本的公开法律镜像重跑全国扫描，比较 JSON、CSV 和 Markdown。复现成功不代表法律结论已经得到独立复核。

## 处理失败

1. 查看 Actions 失败通知和运行摘要。邮件或网页通知取决于个人 GitHub Actions 通知设置。
2. 下载失败运行的 `national-z3-replay-diagnostics` 附件（保留 14 天）。`status.md` 标明失败阶段，`*.diff` 中减号行来自提交版本，加号行来自重新生成的版本。先区分镜像获取或环境故障、复核清单差异和扫描产物差异。若在生成差异之前失败，查阅失败步骤日志。
3. 同一提交可以在 Actions 中重新运行。若结果可重复，检查输入版本、筛选规则和求解逻辑，按现有生成流程修复。不要直接用附件覆盖主干文件。

## 本地复验

准备与 `scripts/national_z3_sweep.py` 中 `PINNED_COMMIT` 一致的干净 china-law 完整历史检出。复核清单依赖已提交的筛查记录和汇总，不能识别这些输入与清单同时发生的自洽改写。周检不会重新调用模型。

```bash
python3 -m pip install -r scripts/search-requirements.txt
python3 scripts/verification/replay_national_z3.py --mirror ../china-law --diagnostics "$(mktemp -d)"
```

## 验收

在隔离分支确认原始数据通过。分别删除一条发现、改变见证数值和清空本应非空的复核清单，确认失败且诊断能定位差异。
