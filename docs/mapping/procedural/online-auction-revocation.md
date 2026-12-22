## 网络司法拍卖何时应撤销，撤销后有哪些救济？

模块 `CnLaw.Semantics.Procedural.CivilProcedure.OnlineAuctionRevocation`，命名空间 `CnLaw.Semantics.CivilProcedure.OnlineAuctionRevocation`。

[最高人民法院关于人民法院网络司法拍卖若干问题的规定](https://www.court.gov.cn/zixun/xiangqing/24391.html)第31、32条，法释〔2016〕18号，2016年5月30日通过，2017年1月1日起施行。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 31(1) | 严重失实致重大误解且目的无法实现。技术上不能发现，或已同时公示相关瑕疵和责任承担，可排除该项。仅公示瑕疵不够。 | `description_iff`、`incomplete_disclosure` |
| 31 | 当事人或利害关系人异议请求撤销时，六项任一成立即可。错误结果须严重致损，串通须致损，其他严重程序违法也须致损。买受人不具资格独立成立，不受第一项例外影响。 | `grounds_iff`、`support_iff`、`independent_ground` |
| 32 | 须已被法院撤销。主体还包括案外人。认为法院拍卖行为违法致损可以申请国家赔偿，认为其他主体违法致损可以另诉。应支持撤销请求不足以证明已经撤销。 | `routes_iff`、`support_before_revocation` |
| 法源定位 | 定位六项和后续救济。 | `provision_locations` |

仅核对同一次拍卖。主体、时间效力、因果、技术水平和损害程度另核。允许申请或另诉不代表最终获赔。
