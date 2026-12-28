## 处罚信息何时公开算超期？

模块 `CnLaw.Semantics.Social.WorkplaceSafety.PenaltyPublication`，命名空间 `CnLaw.Semantics.WorkplaceSafety.PenaltyPublication`。

[《中华人民共和国安全生产法》](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml)（`cn_06_016`）采用[2021-06-10 修正、自 2021-09-01 施行的文本](https://www.jyg.gov.cn/yjj/zwxxgk/zc/zcfg/art/2025/art_82287695941c47e8979e05325f794859.html)。[2026-11-06 修改决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)自公布之日起施行，仅改本法第8条第1款，与所引条款无关。2026-12-19 核对应急管理部正文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/安全生产法` 一致。

本模块仅核第78条第2款的处罚信息公示期限；第78条第1款（违法行为信息库、公告及联合惩戒）不在本模块范围。第73、87、88条等既有主干模型分别见[检查与举报](workplace-safety-reports.md)和[事故调查](accident-oversight.md)。

| 条.款 | 事实与后果 | 定理 |
| --- | --- | --- |
| 78.2 | 监管部门对生产经营单位作出处罚决定后，在监管部门公示系统曝光的期限为7个工作日。缺计数且先后未被否定，结果待核。 | `safety_publication_window`、`safety_publication_missing`、`safety_publication_edges`、`safety_publication_pending` |

第78条第2款只查已公示事件的时序。按“后”从决定次日起算，按“内”包含第7个工作日。外部按适用日历统计至公示前一日已过的完整工作日。决定当天稍后公示计0，第6、7、8个工作日分别计5、6、7。第7个工作日结束后即使次日休息也已超期。若公示并非在决定之后却填入正数，结果待核。

监管部门指负有安全生产监督管理职责的部门。未核定或证据有冲突的事实填未定。指定主体不符或不明时，对该主体的判断待核。否定仅说明所查条件不成立，不能推出免责。上述证明不判断个案事实认定或处罚。
