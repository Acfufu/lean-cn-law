# 全国 300 部法律语义体检 · 法学复核追踪台账 / Legal Review Ledger

本追踪台账汇总了全国 300 部现行法律双模型语义体检筛出的 **393 项**候选线索（其中 **305 项**已关联 Lean 4 证明：新增证明 277 项、既有证明 28 项；另有 **88 项**单列为法学判断待核线索），目前已有 **117 项**关联社区认领或复核意见。

**无需看代码即可参与复核**：欢迎直接打开在线 [**《疑似漏洞复核中心》**](https://lean-cn-law.com/defects/index.html) 按部门与证明状态筛选，或前往 [**按问题参与复核（`review.html`）**](https://lean-cn-law.com/review.html) 体验三题一轮的轻量核对。

**阅读与口径说明**：Lean 4 证明严格针对模型写明的前提条件，认领与讨论意见本身不直接确立法律漏洞结论，最终定性以链接中的独立法学复核记录为准。下表「意见与进度」留白表示本台账暂无关联记录，认领前请核对项目看板和相关讨论。点击分册序号可直达对应候选正文，点击「证明」可定位首条 Lean 定理，如需查阅某编号关联的全部定理，可按候选编号检索 [A 组证明索引](../../results/national_300_semantic_audit/proof_index_part_a.json) 或 [B 组证明索引](../../results/national_300_semantic_audit/proof_index_part_b.json)。

> **English**: This ledger tracks all **393** candidates from the 300-statute semantic audit (305 linked to Lean 4 proofs, 88 flagged for doctrinal review, 117 with recorded community claims or comments). Browse interactively in the online [**Defect Review Center**](https://lean-cn-law.com/en/defects/index.html) or [**Review by Question (`review.html`)**](https://lean-cn-law.com/en/review.html). Proof links verify logical consequences under explicit model assumptions; claims and comments do not establish final legal conclusions. A blank cell indicates no linked record here. Check the project board and discussions before claiming a task.

台账生成与事件登记规范见 [维护手册](../../docs/maintainer-playbook.md) · [Maintainer Playbook](../../docs/en/maintainer-playbook.md)。

## 宪法 · [讨论 #442](https://github.com/lean-cn-law/lean-cn-law/issues/442)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](01_constitution.md?plain=1#L9) | `352165f06786` | 宪法第80条、第89条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L43) |  |

## 宪法相关法 · [讨论 #442](https://github.com/lean-cn-law/lean-cn-law/issues/442)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](02_constitutional_related.md?plain=1#L29) | `3445ae7e141a` | 全国人民代表大会和地方各级人民代表大会选举法第31条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L96) |  |
| [2](02_constitutional_related.md?plain=1#L41) | `255d19a53712` | 国家赔偿法第19条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L69) |  |
| [3](02_constitutional_related.md?plain=1#L53) | `cc9dac4fe981` | 中国人民解放军选举全国人民代表大会和县级以上地方各级人民代表大会代表的办法第16条、第19条、第20条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L85) |  |
| [4](02_constitutional_related.md?plain=1#L65) | `3d0aa6fc8d9e` | 监察法第69条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L121) |  |
| [5](02_constitutional_related.md?plain=1#L77) | `10a7d6074c37` | 立法法第13条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L445) |  |
| [6](02_constitutional_related.md?plain=1#L89) | `f9f590b43edd` | 监察法第56条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L100) |  |
| [7](02_constitutional_related.md?plain=1#L101) | `26817f14d20f` | 缔结条约程序法第2条、第8条、第9条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L222) |  |
| [8](02_constitutional_related.md?plain=1#L113) | `e56f3c2d7c7b` | 监察法第54条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L161) |  |
| [9](02_constitutional_related.md?plain=1#L125) | `dc529f08f406` | 立法法第108条、第112条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L425) |  |
| [10](02_constitutional_related.md?plain=1#L137) | `474533b7890f` | 村民委员会组织法第50条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L526) |  |
| [11](02_constitutional_related.md?plain=1#L149) | `abe203794f8d` | 监察法第56条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L139) |  |
| [12](02_constitutional_related.md?plain=1#L161) | `ff5c394ed65d` | 立法法第81条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L465) |  |
| [13](02_constitutional_related.md?plain=1#L173) | `5d2652dc1c46` | 全国人民代表大会常务委员会议事规则第50条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L309) |  |
| [14](02_constitutional_related.md?plain=1#L185) | `b91653c2590a` | 监察法第34条、第35条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L130) |  |
| [15](02_constitutional_related.md?plain=1#L197) | `940fa33b7e37` | 城市居民委员会组织法第23条、第24条、第26条、第28条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L346) |  |
| [16](02_constitutional_related.md?plain=1#L211) | `5f62715154e4` | 全国人民代表大会组织法第36条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L747) |  |
| [17](02_constitutional_related.md?plain=1#L223) | `46e71bf5dfa6` | 缔结条约程序法第3条、第7条、第11条、第12条、第19条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L261) |  |
| [18](02_constitutional_related.md?plain=1#L235) | `e8c0ab198138` | 集会游行示威法第8条、第9条、第12条、第27条、第28条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L719) |  |
| [19](02_constitutional_related.md?plain=1#L247) | `274cc6000831` | 公职人员政务处分法第57条、第58条、第59条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L699) |  |
| [20](02_constitutional_related.md?plain=1#L259) | `9a37cbf1e3f2` | 中国人民解放军选举全国人民代表大会和县级以上地方各级人民代表大会代表的办法第18条、第19条、第20条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L549) |  |
| [21](02_constitutional_related.md?plain=1#L271) | `3c0aba714772` | 全国人民代表大会和地方各级人民代表大会选举法第45条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L582) |  |
| [22](02_constitutional_related.md?plain=1#L283) | `bd55854f9038` | 缔结条约程序法第2条、第5条、第6条、第8条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L244) |  |
| [23](02_constitutional_related.md?plain=1#L295) | `585d3bbcd547` | 全国人民代表大会和地方各级人民代表大会代表法第46条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L684) |  |
| [24](02_constitutional_related.md?plain=1#L307) | `f8e658801235` | 全国人民代表大会和地方各级人民代表大会选举法第35条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L610) |  |
| [25](02_constitutional_related.md?plain=1#L319) | `e10cb565ea86` | 全国人民代表大会组织法第34条、第36条 | 单列法学判断 |  |
| [26](02_constitutional_related.md?plain=1#L331) | `c14b1a0a5dbf` | 全国人民代表大会议事规则第32条 | 单列法学判断 |  |
| [27](02_constitutional_related.md?plain=1#L343) | `0e4e353c2f99` | 公职人员政务处分法第49条、第60条 | 单列法学判断 |  |
| [28](02_constitutional_related.md?plain=1#L355) | `b1a9a652cb13` | 地方各级人民代表大会和地方各级人民政府组织法第51条、第55条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L627) |  |
| [29](02_constitutional_related.md?plain=1#L367) | `c4beb5e6e154` | 地方各级人民代表大会和地方各级人民政府组织法第71条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L662) |  |
| [30](02_constitutional_related.md?plain=1#L379) | `4932c2739911` | 监察法第25条 | 单列法学判断 |  |
| [31](02_constitutional_related.md?plain=1#L391) | `4da2c258116a` | 监察法第33条、第56条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L189) |  |
| [32](02_constitutional_related.md?plain=1#L403) | `6a27ed37a8e2` | 领海及毗连区法第14条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L781) |  |
| [33](02_constitutional_related.md?plain=1#L415) | `d5407a972567` | 全国人民代表大会和地方各级人民代表大会代表法第39条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L679) |  |
| [34](02_constitutional_related.md?plain=1#L427) | `84f1e7aeb942` | 地方各级人民代表大会和地方各级人民政府组织法第27条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L572) |  |
| [35](02_constitutional_related.md?plain=1#L439) | `9d6b91b2a714` | 城市居民委员会组织法第19条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L369) |  |
| [36](02_constitutional_related.md?plain=1#L451) | `0da2e1624f3a` | 立法法第91条、第95条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L495) |  |
| [37](02_constitutional_related.md?plain=1#L463) | `8fff04a70ce3` | 立法法第110条、第113条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L512) |  |
| [38](02_constitutional_related.md?plain=1#L475) | `2bea14772f1d` | 城市居民委员会组织法第35条、第36条、第38条、第40条、第42条、第43条、第45条、第47条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L390) |  |
| [39](02_constitutional_related.md?plain=1#L487) | `dad00ec86c9b` | 地方各级人民代表大会和地方各级人民政府组织法第33条、第34条、第38条 | 单列法学判断 |  |
| [40](02_constitutional_related.md?plain=1#L499) | `0f594a205803` | 戒严法第21条、第27条、第31条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L768) |  |
| [41](02_constitutional_related.md?plain=1#L511) | `bc6d115eef34` | 立法法第107条、第108条、第110条、第111条、第112条、第118条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L454) |  |
| [42](02_constitutional_related.md?plain=1#L523) | `788f6ed86d42` | 中国人民解放军选举全国人民代表大会和县级以上地方各级人民代表大会代表的办法第30条、第31条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L593) |  |
| [43](02_constitutional_related.md?plain=1#L535) | `cb8d64e5a08e` | 全国人民代表大会和地方各级人民代表大会选举法第31条、第32条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L549) |  |
| [44](02_constitutional_related.md?plain=1#L547) | `4269737f1665` | 国家赔偿法第28条、第30条 | [证明](../../CnLaw/Findings/NationalAudit/Constitutional.lean#L758) |  |

## 民法商法 · [讨论 #443](https://github.com/lean-cn-law/lean-cn-law/issues/443)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](03_civil_commercial.md?plain=1#L38) | `8674cd574d94` | 商业银行法第73条、第79条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L120) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7640618736) 两条涉及同一门槛，合并核数 [PR #472](https://github.com/lean-cn-law/lean-cn-law/pull/472) |
| [2](03_civil_commercial.md?plain=1#L50) | `e9b92f1eaad2` | 海商法第57条、第58条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L159) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721384152) 核对海商法第58条迟延交付限额与第57条复合损害限额的倒挂 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7760749386) 核对2025年海商法第57、58条运费高于件重限额时的复合损害限额倒挂，区分限额与实际损失 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7794144334) 补充核对1992年与2025年海商法第58条后句文字变化及货损并迟延未灭失时的触发前提 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7795337088) 对照官方文本核实海商法1992年第57条与2025年第58条连接词变化，指出模型未定义复合触发条件 |
| [3](03_civil_commercial.md?plain=1#L62) | `8916b4aad393` | 票据法第107条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L754) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721117922) 核对票据法第107条仍引用已废止民法通则的期间计算规定 |
| [4](03_civil_commercial.md?plain=1#L74) | `98354501bb3f` | 证券法第103条、第124条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L325) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7704782205) 核对证券法第103、124条援引公司法第146条的条号滞后 |
| [5](03_civil_commercial.md?plain=1#L86) | `454e82e54474` | 证券法第210条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L27) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7704787209) 核对证券法第210条小额违法所得罚款上限差距 |
| [6](03_civil_commercial.md?plain=1#L98) | `b328e8d1e59d` | 消费者权益保护法第56条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L347) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721264315) 核对消费者权益保护法第56条的复核意见 |
| [7](03_civil_commercial.md?plain=1#L110) | `84c069e2e307` | 保险法第159条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L172) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7704786858) 核对保险法第159条五万元临界点罚款上限下降 |
| [8](03_civil_commercial.md?plain=1#L122) | `5656a4ef844e` | 公司法第252条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L233) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7644015698) 建议合并已有登记，核实罚款区间 |
| [9](03_civil_commercial.md?plain=1#L134) | `b6eddccdca4c` | 公司法第265条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L376) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7642728683) 持股恰为一半时需对照两种解释 |
| [10](03_civil_commercial.md?plain=1#L146) | `1be9cf187352` | 证券投资基金法第52条、第58条、第60条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L291) |  |
| [11](03_civil_commercial.md?plain=1#L158) | `46d599163928` | 证券法第181条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L276) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7704787629) 核对证券法第181条已发行情形缺少最低罚款兜底 |
| [12](03_civil_commercial.md?plain=1#L170) | `b8a6905e8415` | 拍卖法第64条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L436) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721307152) 核对拍卖法第64条的复核意见 |
| [13](03_civil_commercial.md?plain=1#L182) | `b70f215efcf9` | 商业银行法第79条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L120) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7640618736) 两条涉及同一门槛，合并核数 [PR #472](https://github.com/lean-cn-law/lean-cn-law/pull/472) |
| [14](03_civil_commercial.md?plain=1#L194) | `c1a1cdebe6a9` | 海商法第226条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L191) |  |
| [15](03_civil_commercial.md?plain=1#L206) | `ea2f4e9bf090` | 农村土地承包法第32条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L754) |  |
| [16](03_civil_commercial.md?plain=1#L218) | `40e3970903e9` | 证券投资基金法第119条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L105) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7719938037) 核对证券投资基金法第119条两款比例罚启动线不同 |
| [17](03_civil_commercial.md?plain=1#L230) | `db18654231f3` | 企业破产法第93条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L313) | [异议](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7644015999) 质疑双方同时等待的前提，建议核实低比例方先受偿的解释 |
| [18](03_civil_commercial.md?plain=1#L242) | `9f722164421b` | 公司法第256条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L360) | [异议](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7644016287) 建议收窄处罚后果的表述，并核对修法历史 |
| [19](03_civil_commercial.md?plain=1#L254) | `fb163c0d6415` | 农村集体经济组织法第40条、第42条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L583) |  |
| [20](03_civil_commercial.md?plain=1#L266) | `ca75a9afa105` | 农村集体经济组织法第60条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L590) |  |
| [21](03_civil_commercial.md?plain=1#L278) | `427da2cbf41c` | 拍卖法第63条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L444) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721438575) 核对拍卖法第63条的复核意见 |
| [22](03_civil_commercial.md?plain=1#L290) | `7530a1da3564` | 民法典第220条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L457) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7647739333) 区分异议登记失效与实体救济，仅复核失效后果 [PR #1346](https://github.com/lean-cn-law/lean-cn-law/pull/1346) / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/1339#issuecomment-7709476867) 溯源2007年物权法第19条与民法典第220条，指出不动产登记实施细则第83条第2款已在实务中纳入仲裁 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/1339#issuecomment-7788802394) 同步社区微信群立法史考据与规范位阶商榷：法律条文仍存空缺，实施细则系下位规章在实务中填补 |
| [23](03_civil_commercial.md?plain=1#L302) | `4ec24114cbd0` | 海商法第226条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L198) |  |
| [24](03_civil_commercial.md?plain=1#L314) | `a4e3eeba51a7` | 证券法第42条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L59) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7719938245) 核对证券法第42条文件未公开时禁售终点缺失 |
| [25](03_civil_commercial.md?plain=1#L328) | `c6d904603bf8` | 海商法第115条、第116条、第118条、第123条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L219) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/2349#issuecomment-7777751318) 对照雅典公约第12条反对归为有意留白，并指出既有证明硬编码合计限额上限 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/2349#issuecomment-7793474982) 更正1992年海商法第123、124条移至2025年第122、123条，并补充仅一方失权时的限额对照算例 |
| [26](03_civil_commercial.md?plain=1#L340) | `56cef480b7a9` | 信托法第31条 | 单列法学判断 |  |
| [27](03_civil_commercial.md?plain=1#L352) | `2a6a3596f15f` | 公司法第15条、第23条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L366) |  |
| [28](03_civil_commercial.md?plain=1#L364) | `479bbfebae89` | 民法典第262条、第264条、第265条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L493) |  |
| [29](03_civil_commercial.md?plain=1#L376) | `23513c342968` | 民法典第1121条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L474) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7646185233) 模型作者自查，建议分解释处理 [PR #25](https://github.com/lean-cn-law/lean-cn-law/pull/25) |
| [30](03_civil_commercial.md?plain=1#L388) | `533a95fbef24` | 海商法第296条 | 单列法学判断 |  |
| [31](03_civil_commercial.md?plain=1#L400) | `01c74559f48c` | 公司法第178条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L375) |  |
| [32](03_civil_commercial.md?plain=1#L412) | `f9e641bd76d4` | 证券法第24条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L84) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7720127372) 核对证券法第24条已上市非欺诈注册瑕疵的处理空白 |
| [33](03_civil_commercial.md?plain=1#L424) | `0e3b1a57da44` | 农村集体经济组织法第26条、第27条 | 单列法学判断 |  |
| [34](03_civil_commercial.md?plain=1#L436) | `1300da42a1e1` | 民法典第560条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L575) |  |
| [35](03_civil_commercial.md?plain=1#L448) | `89b85b0bb3f4` | 保险法第37条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L684) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721164410) 核对保险法第37条已达成复效协议但未补交保险费时的处理 |
| [36](03_civil_commercial.md?plain=1#L460) | `2097f847b6ca` | 保险法第51条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7720988612) 核对保险法第51条保险人解除后已收保险费结算规则未写明 |
| [37](03_civil_commercial.md?plain=1#L472) | `b4a5cd1b9be5` | 信托法第13条 | 单列法学判断 |  |
| [38](03_civil_commercial.md?plain=1#L484) | `ef6b4677ad17` | 公司法第139条、第153条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L413) |  |
| [39](03_civil_commercial.md?plain=1#L496) | `33e333df86a5` | 农村集体经济组织法第22条、第26条、第28条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L636) |  |
| [40](03_civil_commercial.md?plain=1#L508) | `2668da0ee101` | 合伙企业法第29条、第30条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L652) |  |
| [41](03_civil_commercial.md?plain=1#L520) | `790864937e9e` | 期货和衍生品法第60条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7720652529) 核对期货和衍生品法第60条第四项本法规定的条件的指向 |
| [42](03_civil_commercial.md?plain=1#L532) | `9761e68739d0` | 民法典第49条、第51条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L525) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7799053497) 整理民法典第1079、1081条及第49、51条配套司法解释与2025年婚姻登记条例核验材料，提炼待裁断争点 [PR #2619](https://github.com/lean-cn-law/lean-cn-law/pull/2619) |
| [43](03_civil_commercial.md?plain=1#L544) | `a75d8abe7b76` | 民法典第315条、第318条 | 单列法学判断 |  |
| [44](03_civil_commercial.md?plain=1#L556) | `b250192e1269` | 民法典第1079条、第1081条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L566) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7799053497) 整理民法典第1079、1081条及第49、51条配套司法解释与2025年婚姻登记条例核验材料，提炼待裁断争点 [PR #2619](https://github.com/lean-cn-law/lean-cn-law/pull/2619) |
| [45](03_civil_commercial.md?plain=1#L568) | `218aea2c57c7` | 票据法第8条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L719) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721067860) 核对票据法第8条只记载一种金额形式时的效力后果未写明 |
| [46](03_civil_commercial.md?plain=1#L580) | `c0892530751c` | 票据法第40条、第61条、第63条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L707) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721206907) 核对票据法第40条未按期提示承兑失权与第61条付款人逃匿可追索的衔接 |
| [47](03_civil_commercial.md?plain=1#L592) | `684da268f1b4` | 证券投资基金法第81条、第88条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L140) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7720127121) 核对基金法第81条清算组组成与第88条无托管人约定的衔接 |
| [48](03_civil_commercial.md?plain=1#L604) | `49423889989a` | 个人独资企业法第27条 | 单列法学判断 |  |
| [49](03_civil_commercial.md?plain=1#L616) | `ce9a3f595323` | 农村集体经济组织法第22条、第27条、第29条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L615) |  |
| [50](03_civil_commercial.md?plain=1#L628) | `a0d3c83bf761` | 期货和衍生品法第134条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7720652780) 核对期货和衍生品法第134条第三款转致处罚对无许可证主体的适用 |
| [51](03_civil_commercial.md?plain=1#L640) | `edf019f848e9` | 企业破产法第117条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L346) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721550071) 核对企业破产法第117条的复核意见 |
| [52](03_civil_commercial.md?plain=1#L652) | `0626dec49189` | 保险法第37条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L684) |  |
| [53](03_civil_commercial.md?plain=1#L664) | `ce2e28a1bd49` | 信托法第38条、第40条、第49条、第52条 | 单列法学判断 |  |
| [54](03_civil_commercial.md?plain=1#L676) | `eb224ccede3e` | 信托法第43条、第46条、第50条、第53条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L697) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721028978) 核对信托法第46条受益权放弃归属与第43条受托人不得为唯一受益人的衔接 |
| [55](03_civil_commercial.md?plain=1#L688) | `172b0dcf4a85` | 公司法第52条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L387) |  |
| [56](03_civil_commercial.md?plain=1#L700) | `7762c6e95365` | 公司法第42条、第52条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L405) |  |
| [57](03_civil_commercial.md?plain=1#L712) | `d859e68d4739` | 公司法第161条 | 单列法学判断 |  |
| [58](03_civil_commercial.md?plain=1#L724) | `8c6028280338` | 农民专业合作社法第41条、第44条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L643) |  |
| [59](03_civil_commercial.md?plain=1#L736) | `8aec866968cd` | 民法典第768条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L532) |  |
| [60](03_civil_commercial.md?plain=1#L748) | `39330c961b8b` | 海商法第109条、第117条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L227) |  |
| [61](03_civil_commercial.md?plain=1#L760) | `c26304359f8d` | 海商法第189条、第190条、第192条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L240) |  |
| [62](03_civil_commercial.md?plain=1#L772) | `e9fd2d7df140` | 海商法第250条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L264) |  |
| [63](03_civil_commercial.md?plain=1#L784) | `ab21828de6de` | 电子签名法第12条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L736) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7720302649) 核对电子签名法第12条无主营业地时经常居住地标准对法人的适用 |
| [64](03_civil_commercial.md?plain=1#L796) | `0e2d72cafb75` | 企业破产法第65条、第66条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7721900777) 核对企业破产法第65条第3款与第66条会议宣布裁定时缺席债权人复议期限起算衔接 |
| [65](03_civil_commercial.md?plain=1#L808) | `5da430fce295` | 公司法第144条、第146条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L425) |  |
| [66](03_civil_commercial.md?plain=1#L820) | `317e381f59d2` | 民法典第85条、第89条、第91条、第94条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L512) |  |
| [67](03_civil_commercial.md?plain=1#L832) | `6ea6be239030` | 海商法第261条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L277) |  |
| [68](03_civil_commercial.md?plain=1#L844) | `5c3c72a129e1` | 企业破产法第75条、第95条、第96条 | 单列法学判断 |  |
| [69](03_civil_commercial.md?plain=1#L856) | `f7cb471dd706` | 海商法第276条、第282条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L287) |  |
| [70](03_civil_commercial.md?plain=1#L868) | `09e7fbb90618` | 保险法第82条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L771) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7704787989) 核对保险法第82条援引公司法第146条的条号滞后 |
| [71](03_civil_commercial.md?plain=1#L880) | `915d9dd095ef` | 合伙企业法第86条、第90条 | 单列法学判断 |  |
| [72](03_civil_commercial.md?plain=1#L892) | `74dbe717045e` | 招标投标法第48条、第58条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L673) |  |
| [73](03_civil_commercial.md?plain=1#L904) | `2d50eac17d94` | 期货和衍生品法第73条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-7720467962) 核对期货和衍生品法第73条调查后无需整改时的解除规则 |
| [74](03_civil_commercial.md?plain=1#L916) | `55a1044253f2` | 民法典第768条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L556) |  |
| [75](03_civil_commercial.md?plain=1#L928) | `254894fcce42` | 海商法第276条、第282条 | [证明](../../CnLaw/Findings/NationalAudit/CivilCommercial.lean#L287) |  |

## 行政法 · [讨论 #444](https://github.com/lean-cn-law/lean-cn-law/issues/444)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](04_administrative.md?plain=1#L42) | `8e4fe227e627` | 出境入境管理法第60条、第61条、第63条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L190) |  |
| [2](04_administrative.md?plain=1#L54) | `244d3d66716a` | 治安管理处罚法第27条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L45) |  |
| [3](04_administrative.md?plain=1#L66) | `b1f6c33e8fca` | 人民警察法第2条、第18条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L897) |  |
| [4](04_administrative.md?plain=1#L78) | `4aa2037341bc` | 公务员法第107条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L22) |  |
| [5](04_administrative.md?plain=1#L90) | `a3a0a0d1bd55` | 公共文化服务保障法第62条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L399) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7642898609) 同条两项合并核查 [PR #1640](https://github.com/lean-cn-law/lean-cn-law/pull/1640) |
| [6](04_administrative.md?plain=1#L102) | `dd4a0191ca6a` | 行政复议法第39条、第41条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L448) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7771084294) 对照2007年与2026年行政复议法实施条例收窄漏列主张，并指出模型缺少中止原因仍未消除输入前提 |
| [7](04_administrative.md?plain=1#L114) | `863abda24d76` | 核安全法第27条、第28条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L214) |  |
| [8](04_administrative.md?plain=1#L126) | `77743d706c5e` | 现役军官法第54条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L308) |  |
| [9](04_administrative.md?plain=1#L138) | `5b2a714e0a57` | 公共文化服务保障法第62条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L75) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7642898609) 同条两项合并核查 [PR #1640](https://github.com/lean-cn-law/lean-cn-law/pull/1640) |
| [10](04_administrative.md?plain=1#L150) | `e04ac3256fb6` | 公证法第18条、第24条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L425) |  |
| [11](04_administrative.md?plain=1#L162) | `3a24049225a6` | 军事设施保护法第34条、第57条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L550) |  |
| [12](04_administrative.md?plain=1#L174) | `175a9fddfda9` | 文物保护法第70条、第71条、第90条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L566) |  |
| [13](04_administrative.md?plain=1#L186) | `c699079bf8c2` | 文物保护法第74条、第93条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L584) |  |
| [14](04_administrative.md?plain=1#L198) | `0ba52fae25ed` | 测绘法第65条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L164) |  |
| [15](04_administrative.md?plain=1#L210) | `691d587c7330` | 药品管理法第117条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L122) |  |
| [16](04_administrative.md?plain=1#L222) | `25d30ddcc197` | 行政处罚法第72条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L231) |  |
| [17](04_administrative.md?plain=1#L234) | `aecd00f51c54` | 食品安全法第97条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L648) |  |
| [18](04_administrative.md?plain=1#L246) | `61ef340a68b7` | 教育法第77条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L99) |  |
| [19](04_administrative.md?plain=1#L258) | `6fd77daaf6cb` | 律师法第59条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L144) |  |
| [20](04_administrative.md?plain=1#L270) | `eca9ced0b90d` | 核安全法第79条、第90条、第93条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L486) |  |
| [21](04_administrative.md?plain=1#L282) | `9fa704318b40` | 档案法第48条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L594) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7721119967) 核对档案法第48条第六项至第十项对非公职人员缺少处分以外处罚的衔接 |
| [22](04_administrative.md?plain=1#L294) | `69c52abac8a7` | 海警法第43条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L342) |  |
| [23](04_administrative.md?plain=1#L306) | `d5bd7d3c5737` | 现役军官法第45条、第47条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L512) |  |
| [24](04_administrative.md?plain=1#L318) | `29edd307e42e` | 精神卫生法第44条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L616) |  |
| [25](04_administrative.md?plain=1#L330) | `d60755110c4a` | 户口登记条例第4条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L905) |  |
| [26](04_administrative.md?plain=1#L342) | `0a685fb5f000` | 道路交通安全法第94条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L152) |  |
| [27](04_administrative.md?plain=1#L354) | `07df4dd3fec5` | 预备役人员法第37条、第61条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L632) |  |
| [28](04_administrative.md?plain=1#L366) | `f3fe33b5bcfd` | 食品安全法第103条、第104条、第128条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L664) |  |
| [29](04_administrative.md?plain=1#L380) | `2ab6e49cd826` | 出境入境管理法第60条、第62条、第63条 | 单列法学判断 |  |
| [30](04_administrative.md?plain=1#L392) | `3633d3080395` | 体育法第97条、第98条、第99条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L692) |  |
| [31](04_administrative.md?plain=1#L404) | `a7ae4c60bb87` | 行政许可法第32条 | 单列法学判断 |  |
| [32](04_administrative.md?plain=1#L416) | `e685af22ae03` | 反食品浪费法第22条、第30条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7721074448) 核对反食品浪费法第22条第三款停止传输义务与第30条传播罚则的衔接 |
| [33](04_administrative.md?plain=1#L428) | `fae10209690b` | 预备役人员法第52条、第53条、第54条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L523) |  |
| [34](04_administrative.md?plain=1#L440) | `f35c16872c8b` | 公务员法第84条、第95条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L764) |  |
| [35](04_administrative.md?plain=1#L452) | `ee011ca65bd9` | 城乡规划法第36条、第61条 | 单列法学判断 |  |
| [36](04_administrative.md?plain=1#L464) | `35f4754b3fec` | 枪支管理法第34条 | 单列法学判断 |  |
| [37](04_administrative.md?plain=1#L476) | `eca0a7ae4cb5` | 核安全法第66条、第75条、第77条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L773) |  |
| [38](04_administrative.md?plain=1#L488) | `bac8945dd692` | 律师法第44条、第51条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L723) |  |
| [39](04_administrative.md?plain=1#L500) | `e66aad885630` | 海上交通安全法第77条 | 单列法学判断 |  |
| [40](04_administrative.md?plain=1#L512) | `e0970e02d781` | 律师法第11条、第12条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L376) |  |
| [41](04_administrative.md?plain=1#L524) | `97f03b48ff68` | 保守国家秘密法第20条、第24条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L791) |  |
| [42](04_administrative.md?plain=1#L536) | `aec6dcd7991b` | 军事设施保护法第11条、第19条 | 单列法学判断 |  |
| [43](04_administrative.md?plain=1#L548) | `cbbb4de9c2bf` | 反恐怖主义法第30条 | 单列法学判断 |  |
| [44](04_administrative.md?plain=1#L560) | `0d4c8122b67f` | 基本医疗卫生与健康促进法第100条 | 单列法学判断 |  |
| [45](04_administrative.md?plain=1#L572) | `4ad788346184` | 律师法第42条、第51条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L704) |  |
| [46](04_administrative.md?plain=1#L584) | `e422be1afdcd` | 户口登记条例第13条 | 单列法学判断 |  |
| [47](04_administrative.md?plain=1#L596) | `3f285a6c8e9d` | 枪支管理法第9条、第10条、第30条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L393) |  |
| [48](04_administrative.md?plain=1#L608) | `ccfc919e5a09` | 监狱法第31条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L299) |  |
| [49](04_administrative.md?plain=1#L620) | `20fdd3ed6e50` | 突发事件应对法第85条、第94条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7720302174) 核对突发事件应对法第85条个人信息销毁与第94条材料归档的衔接 |
| [50](04_administrative.md?plain=1#L632) | `cdd64b104ab8` | 精神卫生法第25条、第28条、第29条 | 单列法学判断 |  |
| [51](04_administrative.md?plain=1#L644) | `99b360c24e69` | 精神卫生法第83条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L925) |  |
| [52](04_administrative.md?plain=1#L656) | `7441d5620d67` | 药品管理法第98条、第121条 | 单列法学判断 |  |
| [53](04_administrative.md?plain=1#L668) | `ccd3a1757471` | 行政处罚法第66条、第72条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L178) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7778108506) 建议按待补解释空白讨论分期缴纳逾期加处罚款基数与封顶口径，并更正总额基数触顶日为第34日 |
| [54](04_administrative.md?plain=1#L680) | `924d7395c5c3` | 行政强制法第18条、第24条 | 单列法学判断 |  |
| [55](04_administrative.md?plain=1#L692) | `d6a92d77ef48` | 行政许可法第42条、第43条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L263) |  |
| [56](04_administrative.md?plain=1#L704) | `3a5474962fa5` | 防震减灾法第29条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L813) |  |
| [57](04_administrative.md?plain=1#L716) | `19898b0ba66b` | 食品安全法第16条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L366) |  |
| [58](04_administrative.md?plain=1#L728) | `29b0ea92be2d` | 保守国家秘密法第58条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7721698307) 核对保守国家秘密法第58条的复核意见 |
| [59](04_administrative.md?plain=1#L740) | `5468195e0c91` | 反恐怖主义法第30条 | 单列法学判断 |  |
| [60](04_administrative.md?plain=1#L752) | `76b12e23fcb6` | 疫苗管理法第73条 | 单列法学判断 |  |
| [61](04_administrative.md?plain=1#L764) | `e1e5408d945b` | 职业教育法第55条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L877) |  |
| [62](04_administrative.md?plain=1#L776) | `797cb5428794` | 预备役人员法第51条、第54条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L532) |  |
| [63](04_administrative.md?plain=1#L788) | `46b636f05c16` | 公务员法第95条、第96条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L274) |  |
| [64](04_administrative.md?plain=1#L800) | `6bad5002064c` | 反恐怖主义法第58条 | 单列法学判断 |  |
| [65](04_administrative.md?plain=1#L812) | `cec0a334256f` | 国防交通法第52条、第55条 | 单列法学判断 |  |
| [66](04_administrative.md?plain=1#L824) | `060e39a3b444` | 城市房地产管理法第48条、第49条、第62条 | 单列法学判断 |  |
| [67](04_administrative.md?plain=1#L836) | `03fcbc366eb0` | 文物保护法第43条、第45条 | 单列法学判断 |  |
| [68](04_administrative.md?plain=1#L848) | `fac2affc1bde` | 档案法第30条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/444#issuecomment-7721296494) 核对档案法第30条的复核意见 |
| [69](04_administrative.md?plain=1#L860) | `21fb88910902` | 气象法第34条、第38条 | 单列法学判断 |  |
| [70](04_administrative.md?plain=1#L872) | `8c2a4f921ed1` | 消防法第46条、第49条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L848) |  |
| [71](04_administrative.md?plain=1#L884) | `b2fe34c70af2` | 精神卫生法第25条、第28条、第29条 | 单列法学判断 |  |
| [72](04_administrative.md?plain=1#L896) | `705bc1f4291e` | 行政处罚法第33条、第57条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L742) |  |
| [73](04_administrative.md?plain=1#L908) | `08ecbc089e16` | 行政处罚法第61条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L248) |  |
| [74](04_administrative.md?plain=1#L920) | `e9757eca06f3` | 行政许可法第50条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L256) |  |
| [75](04_administrative.md?plain=1#L932) | `2ccd01cc0ed7` | 预备役人员法第53条、第54条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L523) |  |
| [76](04_administrative.md?plain=1#L944) | `6b004423f5a0` | 公证法第30条、第31条 | 单列法学判断 |  |
| [77](04_administrative.md?plain=1#L956) | `fd490fb57bcc` | 治安管理处罚法第97条 | 单列法学判断 |  |
| [78](04_administrative.md?plain=1#L968) | `7f8dabcd0186` | 行政强制法第18条、第24条 | 单列法学判断 |  |
| [79](04_administrative.md?plain=1#L980) | `f9707215fa27` | 人民警察警衔条例第19条、第22条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L833) |  |
| [80](04_administrative.md?plain=1#L992) | `3f516dff69e7` | 反食品浪费法第10条、第28条 | 单列法学判断 |  |
| [81](04_administrative.md?plain=1#L1004) | `1d59a067e0c5` | 基本医疗卫生与健康促进法第99条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L866) |  |
| [82](04_administrative.md?plain=1#L1016) | `86b81548f8d1` | 测绘法第65条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L169) |  |
| [83](04_administrative.md?plain=1#L1028) | `0b92a912c319` | 中医药法第28条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L393) |  |
| [84](04_administrative.md?plain=1#L1040) | `745727cf2367` | 医师法第13条、第16条、第17条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L318) |  |
| [85](04_administrative.md?plain=1#L1052) | `1799f24893d6` | 反恐怖主义法第7条、第31条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L424) |  |
| [86](04_administrative.md?plain=1#L1064) | `b12b2180ca99` | 治安管理处罚法第104条、第105条、第118条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L287) |  |
| [87](04_administrative.md?plain=1#L1076) | `393593acde2f` | 行政复议法第19条、第30条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L402) |  |
| [88](04_administrative.md?plain=1#L1088) | `2735073bec5c` | 行政强制法第65条 | 单列法学判断 |  |
| [89](04_administrative.md?plain=1#L1100) | `18416ab3b6d0` | 食品安全法第81条、第82条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L682) |  |
| [90](04_administrative.md?plain=1#L1112) | `3d791888713d` | 海警法第76条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L348) |  |
| [91](04_administrative.md?plain=1#L1124) | `12a372087964` | 行政复议法第65条、第67条、第72条 | [证明](../../CnLaw/Findings/NationalAudit/Administrative.lean#L476) |  |

## 经济法 · [讨论 #445](https://github.com/lean-cn-law/lean-cn-law/issues/445)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](05_economic.md?plain=1#L56) | `c0aab60a596f` | 税收征收管理法第50条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7720939445) 核对税收征收管理法第50条仍引用已废止合同法代位权撤销权规定 |
| [2](05_economic.md?plain=1#L68) | `ada77db08808` | 邮政法第22条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) |  |
| [3](05_economic.md?plain=1#L80) | `4a761ad1a6e2` | 耕地占用税法第7条、第8条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L147) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721457202) 核对耕地占用税法第7条、第8条的复核意见 |
| [4](05_economic.md?plain=1#L92) | `c87d7f2efd25` | 公路法第74条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L157) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7640619502) 区分罚款上限和实际处罚 [PR #476](https://github.com/lean-cn-law/lean-cn-law/pull/476) |
| [5](05_economic.md?plain=1#L104) | `e0120b2694c9` | 出口管制法第33条、第34条、第35条、第36条 | [证明](../../CnLaw/Semantics/Economic/MarketRegulation/ExportControlFineJump.lean#L105) |  |
| [6](05_economic.md?plain=1#L116) | `1197377b680f` | 税收征收管理法第28条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721417261) 核对税收征收管理法第28条第二款农业税核定规定已失效 |
| [7](05_economic.md?plain=1#L128) | `67aa3ef83c7d` | 公路法第38条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) |  |
| [8](05_economic.md?plain=1#L140) | `865cdca3599f` | 电子商务法第47条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7720468197) 核对电子商务法第47条仍列举已废止的民法总则和合同法 |
| [9](05_economic.md?plain=1#L152) | `7c1ad14fd364` | 税收征收管理法第82条、第90条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721249827) 核对税收征收管理法第82条与第90条的衔接 |
| [10](05_economic.md?plain=1#L164) | `8de5fb0184d4` | 预算法第77条、第79条、第81条、第82条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L210) |  |
| [11](05_economic.md?plain=1#L176) | `1d1e97e613a9` | 价格法第43条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721738651) 两项合并复核，核对价格法第43条、第40条的复核意见 |
| [12](05_economic.md?plain=1#L188) | `d7c918ee5f92` | 反垄断法第56条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L338) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7646829102) 合并核对普通罚款上限，保留裁量边界 [PR #1330](https://github.com/lean-cn-law/lean-cn-law/pull/1330) |
| [13](05_economic.md?plain=1#L200) | `9a17b4d47b0e` | 反垄断法第56条、第62条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L345) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7646829102) 合并核对普通罚款上限，保留裁量边界 [PR #1330](https://github.com/lean-cn-law/lean-cn-law/pull/1330) |
| [14](05_economic.md?plain=1#L212) | `7245bf6bdbe8` | 资源税法第3条、第4条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L302) |  |
| [15](05_economic.md?plain=1#L224) | `3441d32ee8b9` | 防洪法第52条、第62条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L628) |  |
| [16](05_economic.md?plain=1#L236) | `cc7d54b4d86e` | 反洗钱法第55条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L362) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7691801922) 核对一千万元临界点罚款下限跳升与区间重叠 [PR #2090](https://github.com/lean-cn-law/lean-cn-law/pull/2090) |
| [17](05_economic.md?plain=1#L248) | `123443418d23` | 石油天然气管道保护法第40条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) |  |
| [18](05_economic.md?plain=1#L260) | `1df958558227` | 广告法第61条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721658264) 核对广告法第61条的复核意见 |
| [19](05_economic.md?plain=1#L272) | `32d43b807ea8` | 政府采购法第43条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L81) |  |
| [20](05_economic.md?plain=1#L284) | `120d84ea6217` | 产品质量法第50条、第60条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L647) |  |
| [21](05_economic.md?plain=1#L296) | `41117a17e884` | 出口管制法第34条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L395) |  |
| [22](05_economic.md?plain=1#L308) | `22f8659aa2d6` | 出口管制法第36条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L415) |  |
| [23](05_economic.md?plain=1#L320) | `73ea4303e49f` | 广告法第53条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L665) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721777566) 核对广告法第53条的复核意见 |
| [24](05_economic.md?plain=1#L332) | `7b7519b9fd0e` | 旅游法第99条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L124) |  |
| [25](05_economic.md?plain=1#L344) | `eb896b5298ab` | 船舶吨税法第4条、第9条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L444) |  |
| [26](05_economic.md?plain=1#L356) | `778ff2744eae` | 资源税法第6条、第16条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L343) |  |
| [27](05_economic.md?plain=1#L368) | `b4926de37cc4` | 铁路法第60条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L144) |  |
| [28](05_economic.md?plain=1#L380) | `d08145e9f20a` | 防洪法第33条、第58条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L684) |  |
| [29](05_economic.md?plain=1#L392) | `1c1ad68bea5a` | 广告法第34条、第60条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L703) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721618088) 核对广告法第34条、第60条的复核意见 |
| [30](05_economic.md?plain=1#L404) | `eb6e04731a45` | 产品质量法第61条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) |  |
| [31](05_economic.md?plain=1#L416) | `8cda65e506bd` | 公路法第78条、第85条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L721) |  |
| [32](05_economic.md?plain=1#L428) | `f8b67c24690c` | 反垄断法第57条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7646829102) 合并核对普通罚款上限，保留裁量边界 [PR #1330](https://github.com/lean-cn-law/lean-cn-law/pull/1330) |
| [33](05_economic.md?plain=1#L440) | `fdfab4223b8e` | 契税法第2条、第4条、第5条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L750) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721376558) 核对契税法第4条未直接写明作价投资偿还债务等方式的计税依据 |
| [34](05_economic.md?plain=1#L452) | `8d0b8baea9d7` | 广告法第36条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L769) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721578505) 核对广告法第36条的复核意见 |
| [35](05_economic.md?plain=1#L464) | `4f55cd5c2a78` | 数据安全法第45条、第48条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L475) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7719938476) 核对数据安全法第45、48条人员罚款加重档下限低于一般档上限 |
| [36](05_economic.md?plain=1#L476) | `51530623304d` | 种子法第21条、第22条、第23条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L785) |  |
| [37](05_economic.md?plain=1#L488) | `0ae44973649c` | 资源税法第16条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L343) |  |
| [38](05_economic.md?plain=1#L500) | `5740e0e646ff` | 进出口商品检验法第34条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) |  |
| [39](05_economic.md?plain=1#L512) | `532aaf0e8b05` | 个人所得税法第2条、第3条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L545) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7720987878) 核对个人所得税法税率表一注2对非居民个人前四项所得的税率规定 |
| [40](05_economic.md?plain=1#L524) | `00f6a25c448c` | 种子法第82条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) |  |
| [41](05_economic.md?plain=1#L536) | `06c70ef3a5cc` | 进出口商品检验法第34条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) |  |
| [42](05_economic.md?plain=1#L548) | `f64e0492f5a9` | 广告法第43条、第62条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L803) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721206807) 核对广告法第43条义务主体与第62条第一款罚款对象限于广告主的范围差异 |
| [43](05_economic.md?plain=1#L562) | `8b4ef95d901f` | 数据安全法第43条、第49条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L821) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7704788387) 核对数据安全法第43条授权组织责任衔接 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7770863125) 更正章次引用并对照政府信息公开条例与2025年政务数据共享条例，收窄至非共享自有数据委托处理情形 |
| [44](05_economic.md?plain=1#L574) | `de8d508b92f1` | 石油天然气管道保护法第42条、第50条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L841) |  |
| [45](05_economic.md?plain=1#L586) | `eeaa46514371` | 种子法第30条、第32条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L858) |  |
| [46](05_economic.md?plain=1#L598) | `134d2534e76e` | 畜牧法第16条、第24条、第31条、第32条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L872) |  |
| [47](05_economic.md?plain=1#L610) | `d5beb5c8f8df` | 反垄断法第58条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L321) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7646829102) 合并核对普通罚款上限，保留裁量边界 [PR #1330](https://github.com/lean-cn-law/lean-cn-law/pull/1330) |
| [48](05_economic.md?plain=1#L622) | `f35fd5ededa0` | 广告法第44条、第62条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L892) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7720652287) 核对广告法第44条第二款正常使用网络义务与第62条第二款罚则范围 |
| [49](05_economic.md?plain=1#L634) | `48d1e3341f2f` | 注册会计师法第21条 | 单列法学判断 |  |
| [50](05_economic.md?plain=1#L646) | `f80dc056ef68` | 建筑法第69条、第72条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L912) |  |
| [51](05_economic.md?plain=1#L658) | `b8ba41077980` | 反不正当竞争法第24条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L932) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7720918144) 核对反不正当竞争法第24条处罚对象限于有关单位与自然人经营者本人行贿的衔接 |
| [52](05_economic.md?plain=1#L670) | `4bb2d92ecda2` | 反垄断法第57条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L231) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7646829102) 合并核对普通罚款上限，保留裁量边界 [PR #1330](https://github.com/lean-cn-law/lean-cn-law/pull/1330) |
| [53](05_economic.md?plain=1#L682) | `22653b4b0a82` | 关税法第14条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L581) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721818992) 核对关税法第14条的复核意见 |
| [54](05_economic.md?plain=1#L694) | `52ff87e7a885` | 关税法第47条、第48条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L607) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721336332) 核对关税法第47条走私追征不受期限限制与第48条监管货物三年期限的衔接 |
| [55](05_economic.md?plain=1#L706) | `932d8f44bba4` | 农业技术推广法第28条、第38条 | 单列法学判断 |  |
| [56](05_economic.md?plain=1#L718) | `8fc7c36fbc9a` | 数据安全法第45条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L494) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7692829878) 核对核心数据条款未单列人员罚款 |
| [57](05_economic.md?plain=1#L730) | `b83c405950a1` | 电子商务法第42条、第43条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7720467756) 区分电子商务法第43条反通知无法转送与起诉未通知平台两种情形 |
| [58](05_economic.md?plain=1#L742) | `6d571a55bf74` | 计量法第2条、第18条、第24条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L952) |  |
| [59](05_economic.md?plain=1#L754) | `ebd9be5dfbbc` | 车辆购置税法第6条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721497588) 核对车辆购置税法第6条的复核意见 |
| [60](05_economic.md?plain=1#L766) | `ad494fb3174a` | 个人所得税法第12条、第13条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L560) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721030628) 核对个人所得税法第12条经营所得汇算期限与第13条境外所得申报期限的衔接 |
| [61](05_economic.md?plain=1#L778) | `925b97031013` | 耕地占用税法第2条、第10条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L969) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721539463) 核对耕地占用税法第2条、第10条的复核意见 |
| [62](05_economic.md?plain=1#L790) | `277468e167e2` | 政府采购法第77条 | 单列法学判断 |  |
| [63](05_economic.md?plain=1#L802) | `d3d44b7017e4` | 标准化法第42条 | 单列法学判断 |  |
| [64](05_economic.md?plain=1#L814) | `eac220ca2e4b` | 民用航空法第50条、第51条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L981) |  |
| [65](05_economic.md?plain=1#L826) | `20c12fe1d2d9` | 注册会计师法第26条 | 单列法学判断 |  |
| [66](05_economic.md?plain=1#L838) | `38897ec85b40` | 电子商务法第31条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7720127629) 核对电子商务法第31条未成交信息保存期限起算点 |
| [67](05_economic.md?plain=1#L850) | `1d7388259e45` | 畜牧法第21条、第24条、第25条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L999) |  |
| [68](05_economic.md?plain=1#L862) | `c0eae12ab5d6` | 价格法第40条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721738651) 两项合并复核，核对价格法第43条、第40条的复核意见 |
| [69](05_economic.md?plain=1#L874) | `10b73ace02eb` | 反垄断法第61条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7721166225) 核对反垄断法第61条纠正主体为上级机关时国务院自身行为的处理 |
| [70](05_economic.md?plain=1#L886) | `da6c59573743` | 注册会计师法第10条、第13条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L1019) |  |
| [71](05_economic.md?plain=1#L898) | `4c4f1477b89f` | 种子法第37条、第40条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L1041) |  |
| [72](05_economic.md?plain=1#L910) | `caec46edd599` | 防洪法第53条、第57条 | [证明](../../CnLaw/Findings/NationalAudit/Economic.lean#L1057) |  |

## 社会法 · [讨论 #446](https://github.com/lean-cn-law/lean-cn-law/issues/446)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](06_social.md?plain=1#L26) | `6fc6e93306fe` | 劳动合同法第47条 | [证明](../../CnLaw/Semantics/Social/LaborContract/Basic.lean#L367) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7795872291) 提示本项已与统一台账已确认条目 abea91320860 去重归并，建议台账补链避免重复复核 |
| [2](06_social.md?plain=1#L38) | `391b833bb005` | 安全生产法第92条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L26) |  |
| [3](06_social.md?plain=1#L50) | `fb08a5bb7034` | 母婴保健法第10条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L60) |  |
| [4](06_social.md?plain=1#L62) | `80178bf0154d` | 特种设备安全法第72条、第73条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L99) |  |
| [5](06_social.md?plain=1#L74) | `bf5eeb5cc595` | 特种设备安全法第72条、第90条、第91条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L399) |  |
| [6](06_social.md?plain=1#L86) | `61f9b0af7ddf` | 矿山安全法第45条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L479) |  |
| [7](06_social.md?plain=1#L98) | `d2f9ed37c669` | 特种设备安全法第69条、第83条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L121) |  |
| [8](06_social.md?plain=1#L110) | `69c40fd583d9` | 劳动合同法第92条 | [证明](../../CnLaw/Semantics/Social/LaborContract/LaborDispatchFine.lean#L71) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7793471206) 补充地方裁量基准核查线索，复算无证劳务派遣违法所得不足两千元时补足一万元将超出法定五倍上限 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7795336112) 核实石家庄市人社局规范性文件补足一万元条款，证明低额违法所得区间超出国家法定五倍上限 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7795870577) 对照33条同类罚则与配套规章确认第92条第1款罚款上限断崖成立，提议按成熟立法例修补并附证明 [PR #2571](https://github.com/lean-cn-law/lean-cn-law/pull/2571) |
| [9](06_social.md?plain=1#L122) | `6add42b40190` | 矿山安全法第37条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L195) |  |
| [10](06_social.md?plain=1#L134) | `569fad88239f` | 境外非政府组织境内活动管理法第31条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L213) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7721744009) 两项合并复核，核对境外非政府组织境内活动管理法第31条的复核意见 |
| [11](06_social.md?plain=1#L146) | `50a1196575c1` | 特种设备安全法第95条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L149) |  |
| [12](06_social.md?plain=1#L158) | `896a74238945` | 劳动合同法第97条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L254) |  |
| [13](06_social.md?plain=1#L172) | `824098bb3ad3` | 反家庭暴力法第30条、第31条、第32条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L293) |  |
| [14](06_social.md?plain=1#L184) | `cf4b47b5b2ac` | 工会法第16条、第17条、第18条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L326) |  |
| [15](06_social.md?plain=1#L196) | `8ad6198150ae` | 特种设备安全法第5条、第23条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L173) |  |
| [16](06_social.md?plain=1#L208) | `e80891bfa68a` | 科学技术普及法第55条 | 单列法学判断 |  |
| [17](06_social.md?plain=1#L220) | `623195326e6d` | 工会法第3条、第23条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L348) |  |
| [18](06_social.md?plain=1#L232) | `0eb60b433639` | 法律援助法第65条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L358) |  |
| [19](06_social.md?plain=1#L244) | `f6789060b5f0` | 危险化学品安全法第71条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L378) |  |
| [20](06_social.md?plain=1#L256) | `14ab1fc4f0e8` | 境外非政府组织境内活动管理法第31条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L213) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7721744009) 两项合并复核，核对境外非政府组织境内活动管理法第31条的复核意见 |
| [21](06_social.md?plain=1#L268) | `e7129b60f5b0` | 慈善法第18条 | 单列法学判断 |  |
| [22](06_social.md?plain=1#L280) | `2cf832569d27` | 慈善法第41条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7721845808) 核对慈善法第41条第2款互联网公开承诺捐赠地连接点空白，认为属报告地不明而非免除权落空 |
| [23](06_social.md?plain=1#L292) | `ae8231661021` | 社会保险法第56条 | 单列法学判断 |  |
| [24](06_social.md?plain=1#L304) | `5ae682b033f3` | 预防未成年人犯罪法第45条、第46条、第59条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L395) |  |
| [25](06_social.md?plain=1#L316) | `c05f17aae3df` | 危险化学品安全法第124条 | 单列法学判断 |  |
| [26](06_social.md?plain=1#L328) | `ef5a6e5e51ca` | 慈善法第58条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L412) |  |
| [27](06_social.md?plain=1#L340) | `e861aa7bfbed` | 军人保险法第39条、第43条、第45条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L435) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7721216257) 核对军人保险法第43、45条保密与泄密责任对随军未就业军人配偶信息的覆盖 |
| [28](06_social.md?plain=1#L352) | `720893a206ab` | 境外非政府组织境内活动管理法第17条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/446#issuecomment-7721794545) 核对境外非政府组织境内活动管理法第17条的复核意见 |
| [29](06_social.md?plain=1#L364) | `0eeff64a2626` | 慈善法第16条 | [证明](../../CnLaw/Findings/NationalAudit/Social.lean#L456) |  |

## 生态环境法 · [讨论 #447](https://github.com/lean-cn-law/lean-cn-law/issues/447)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](07_ecological_environment.md?plain=1#L31) | `62a8ac03d6cb` | 矿产资源法第67条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L162) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7643297765) 复核罚款上限与适用条件 [PR #1642](https://github.com/lean-cn-law/lean-cn-law/pull/1642) |
| [2](07_ecological_environment.md?plain=1#L43) | `66ed81d6359b` | 野生动物保护法第55条 | [证明](../../CnLaw/Findings/NationalZ3Discoveries.lean#L195) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7643297765) 复核罚款上限与适用条件 [PR #1642](https://github.com/lean-cn-law/lean-cn-law/pull/1642) |
| [3](07_ecological_environment.md?plain=1#L55) | `4926cb9b6afd` | 矿产资源法第64条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L254) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7757441734) 核对2024年矿产资源法第64条及2026年实施条例，确认十万元临界点罚款上限倒挂并更正恢复点为20万元 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7757723033) 补充检索司法解释及13份公开裁判文书，未见针对第64条分档倒挂的司法解释且部分裁判存在适用偏差 |
| [4](07_ecological_environment.md?plain=1#L67) | `d80f5c5b3bc3` | 草原法第66条、第67条、第68条、第69条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L28) |  |
| [5](07_ecological_environment.md?plain=1#L79) | `4bc368b8691c` | 海岛保护法第35条、第47条、第50条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L250) |  |
| [6](07_ecological_environment.md?plain=1#L91) | `6294ddaf5ac8` | 能源法第71条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L138) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7758064919) 认领生态环境法第6、8、9、12项，分别核对现行文本、司法解释、裁判案例与精确金额边界 |
| [7](07_ecological_environment.md?plain=1#L103) | `32ce65cc0f13` | 森林法第77条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L28) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7643297765) 复核罚款上限与适用条件 [PR #1642](https://github.com/lean-cn-law/lean-cn-law/pull/1642) |
| [8](07_ecological_environment.md?plain=1#L115) | `90c2842c963d` | 野生动物保护法第34条、第52条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L150) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7758064919) 认领生态环境法第6、8、9、12项，分别核对现行文本、司法解释、裁判案例与精确金额边界 |
| [9](07_ecological_environment.md?plain=1#L127) | `9e013d1c6750` | 循环经济促进法第54条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L268) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7758064919) 认领生态环境法第6、8、9、12项，分别核对现行文本、司法解释、裁判案例与精确金额边界 |
| [10](07_ecological_environment.md?plain=1#L139) | `5a60679c43e9` | 青藏高原生态保护法第56条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L116) |  |
| [11](07_ecological_environment.md?plain=1#L151) | `c0ede94433be` | 生态环境法典第92条、第93条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L291) |  |
| [12](07_ecological_environment.md?plain=1#L163) | `a9c42e810ddf` | 草原法第69条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L88) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/447#issuecomment-7758064919) 认领生态环境法第6、8、9、12项，分别核对现行文本、司法解释、裁判案例与精确金额边界 |
| [13](07_ecological_environment.md?plain=1#L175) | `4e6899a7cd17` | 野生动物保护法第40条、第59条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L313) |  |
| [14](07_ecological_environment.md?plain=1#L187) | `bc8e2b96f43b` | 海岛保护法第45条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L334) |  |
| [15](07_ecological_environment.md?plain=1#L199) | `4780b396ee8a` | 生态环境法典第1174条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L356) |  |
| [16](07_ecological_environment.md?plain=1#L211) | `bd2d98840b45` | 野生动物保护法第40条、第59条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L313) |  |
| [17](07_ecological_environment.md?plain=1#L223) | `aa1515c88321` | 野生动物保护法第38条、第57条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L374) |  |
| [18](07_ecological_environment.md?plain=1#L237) | `6852e3e70f5c` | 煤炭法第52条、第62条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L395) |  |
| [19](07_ecological_environment.md?plain=1#L249) | `c718041bc818` | 防沙治沙法第37条、第44条 | 单列法学判断 |  |
| [20](07_ecological_environment.md?plain=1#L261) | `085abb9182ab` | 水土保持法第51条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L28) |  |
| [21](07_ecological_environment.md?plain=1#L273) | `f46edd54fc6f` | 生物安全法第61条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L414) |  |
| [22](07_ecological_environment.md?plain=1#L285) | `6ffb54ecead4` | 渔业法第30条 | 单列法学判断 |  |
| [23](07_ecological_environment.md?plain=1#L297) | `2a20b63691db` | 防沙治沙法第43条 | 单列法学判断 |  |
| [24](07_ecological_environment.md?plain=1#L309) | `7f2b18d2f13b` | 可再生能源法第29条、第30条、第31条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L161) |  |
| [25](07_ecological_environment.md?plain=1#L321) | `876bdf352b7c` | 土地管理法第74条、第77条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L435) |  |
| [26](07_ecological_environment.md?plain=1#L333) | `1ba9bc295722` | 海岛保护法第42条、第54条 | 单列法学判断 |  |
| [27](07_ecological_environment.md?plain=1#L345) | `ee06ca5b30ae` | 生态环境法典第49条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L454) |  |
| [28](07_ecological_environment.md?plain=1#L357) | `e940f565376a` | 黄河保护法第51条、第54条 | 单列法学判断 |  |
| [29](07_ecological_environment.md?plain=1#L369) | `26f2908a8d28` | 黑土地保护法第21条、第33条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L473) |  |
| [30](07_ecological_environment.md?plain=1#L381) | `8386dbb0f24d` | 水土保持法第20条、第23条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L215) |  |
| [31](07_ecological_environment.md?plain=1#L393) | `6caaf589ef4b` | 海岛保护法第12条、第13条 | 单列法学判断 |  |
| [32](07_ecological_environment.md?plain=1#L405) | `fb68589a9788` | 生态环境法典第106条、第107条 | 单列法学判断 |  |
| [33](07_ecological_environment.md?plain=1#L417) | `c4c207010dc1` | 生态环境法典第840条、第842条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L494) |  |
| [34](07_ecological_environment.md?plain=1#L429) | `d409fb916430` | 土地管理法第18条、第23条、第32条 | 单列法学判断 |  |
| [35](07_ecological_environment.md?plain=1#L441) | `131b2ed7fa42` | 森林法第65条 | 单列法学判断 |  |
| [36](07_ecological_environment.md?plain=1#L453) | `7857013425d7` | 水土保持法第41条 | 单列法学判断 |  |
| [37](07_ecological_environment.md?plain=1#L465) | `bbc3eb2d43ea` | 深海海底区域资源勘探开发法第11条、第26条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L511) |  |
| [38](07_ecological_environment.md?plain=1#L477) | `32fa566d7b56` | 渔业法第30条 | 单列法学判断 |  |
| [39](07_ecological_environment.md?plain=1#L489) | `8dba2edf2ba6` | 生态环境法典第1183条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L176) |  |
| [40](07_ecological_environment.md?plain=1#L501) | `b7e5c23d0c15` | 生态环境法典第1226条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L198) |  |
| [41](07_ecological_environment.md?plain=1#L513) | `a90a8ec1bc88` | 深海海底区域资源勘探开发法第8条、第10条、第25条 | 单列法学判断 |  |
| [42](07_ecological_environment.md?plain=1#L525) | `3751b1ffdd6d` | 森林法第22条 | [证明](../../CnLaw/Findings/NationalAudit/Ecological.lean#L539) |  |
| [43](07_ecological_environment.md?plain=1#L537) | `82b79eabe08c` | 草原法第67条 | 单列法学判断 |  |
| [44](07_ecological_environment.md?plain=1#L549) | `dafe3885f6fd` | 黄河保护法第112条 | 单列法学判断 |  |
| [45](07_ecological_environment.md?plain=1#L561) | `f97d916ac935` | 海岛保护法第38条 | 单列法学判断 |  |
| [46](07_ecological_environment.md?plain=1#L573) | `10ebf933f47e` | 渔业法第45条 | 单列法学判断 |  |

## 刑法 · [讨论 #448](https://github.com/lean-cn-law/lean-cn-law/issues/448)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](08_criminal.md?plain=1#L20) | `2804e7d853c8` | 刑法第333条 | [证明](../../CnLaw/Findings/NationalSweepDiscoveries.lean#L223) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721430700) 核对刑法第333条的复核意见 |
| [2](08_criminal.md?plain=1#L32) | `7787f7ed5987` | 刑法第37条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L40) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721167303) 核对刑法第37条之一职业禁止对缓刑考验期满情形的起算日 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7726461476) 补充两高教育部从业禁止意见及未成年人保护法第62条特别法区分，建议先限定适用范围再看起算日 |
| [3](08_criminal.md?plain=1#L44) | `eeb82cd763e3` | 刑法第69条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L59) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7726973497) 建议保留本项并进一步区分刑期上限倒挂、具体宣告刑倒挂与刑罚整体轻重关系 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7797703637) 从刑种轻重评价与体系目的解释出发，认为第69条第2款吸收原则属立法选择，建议按模型前提偏差处理 |
| [4](08_criminal.md?plain=1#L56) | `0f7be7afd802` | 刑法第147条、第148条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L89) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721378766) 四项合并复核，核对刑法第145条至第148条只生产未销售时按销售金额计算罚金的基数 |
| [5](08_criminal.md?plain=1#L68) | `91e1c5028ad1` | 刑法第205条、第206条、第208条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L126) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7720982571) 核对刑法第208条与第206条第一档法定最高刑差异及入罪标准 / [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7726782735) 结合法释〔2024〕4号第14、16条核实10份发票区间法定上限倒挂，建议保留并限定至特定数额区间 |
| [6](08_criminal.md?plain=1#L80) | `ce53c2e3f8c1` | 刑法第147条、第148条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L89) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721378766) 四项合并复核，核对刑法第145条至第148条只生产未销售时按销售金额计算罚金的基数 |
| [7](08_criminal.md?plain=1#L94) | `50e12266ef65` | 刑法第145条、第146条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L89) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721378766) 四项合并复核，核对刑法第145条至第148条只生产未销售时按销售金额计算罚金的基数 |
| [8](08_criminal.md?plain=1#L106) | `4f682774e82d` | 刑法第146条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L89) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721378766) 四项合并复核，核对刑法第145条至第148条只生产未销售时按销售金额计算罚金的基数 |
| [9](08_criminal.md?plain=1#L118) | `9ccf6616b9fc` | 刑法第165条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L153) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721027972) 核对刑法第165条第二款以损失入罪而依照按获利划分档次的第一款处罚 |
| [10](08_criminal.md?plain=1#L130) | `4dd33cb53ecf` | 反有组织犯罪法第36条、第37条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L181) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721075585) 核对反有组织犯罪法第37条未写明恶势力组织首要分子与第36条的衔接 |
| [11](08_criminal.md?plain=1#L142) | `9ad71f0b593d` | 反电信网络诈骗法第25条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7720302431) 核对反电信网络诈骗法第25条第二款第四项支付结算监测义务主体 |
| [12](08_criminal.md?plain=1#L154) | `2d48274d2758` | 反间谍法第62条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L220) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/448#issuecomment-7721122473) 核对反间谍法第62条有违法事实但不属没收销毁对象的财物解除返还未写明 |

## 诉讼与非诉讼程序法 · [讨论 #449](https://github.com/lean-cn-law/lean-cn-law/issues/449)

| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |
|---|---|---|---|---|
| [1](09_procedural.md?plain=1#L18) | `9d9183316d87` | 海事诉讼特别程序法第86条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L250) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7641111684) 核对主体资格和结论排除条件 [PR #530](https://github.com/lean-cn-law/lean-cn-law/pull/530) |
| [2](09_procedural.md?plain=1#L30) | `553477f0ff3f` | 刑事诉讼法第96条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L283) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7721274452) 核对刑事诉讼法第96条的复核意见 |
| [3](09_procedural.md?plain=1#L42) | `c1e21a2cc0e3` | 仲裁法第67条、第82条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L307) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7769861772) 核对2025年仲裁法第67、78、82至84及89条，认为临时仲裁不适用机构盖章且非撤销事由，倾向归为有意留白 |
| [4](09_procedural.md?plain=1#L54) | `155f9f8588aa` | 引渡法第25条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L327) | [认领](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7640784090) 复核程序期限和意见接收 [PR #498](https://github.com/lean-cn-law/lean-cn-law/pull/498) |
| [5](09_procedural.md?plain=1#L68) | `5349659a43da` | 仲裁法第47条、第51条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L358) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7705542059) 认领并核对2025年仲裁法第47、51条与征求意见稿及多家仲裁规则，建议归为待补解释空白而非立法瑕疵 |
| [6](09_procedural.md?plain=1#L80) | `65103d053b8a` | 刑事诉讼法第172条、第175条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L377) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7721485232) 核对刑事诉讼法第172条、第175条的复核意见 |
| [7](09_procedural.md?plain=1#L92) | `42227cad1e53` | 刑事诉讼法第156条、第160条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L390) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7721328395) 核对刑事诉讼法第160条身份不明时侦查羁押期限起算与第156条的衔接 |
| [8](09_procedural.md?plain=1#L104) | `12bed7eb0cfe` | 引渡法第14条、第18条、第28条、第29条、第30条、第31条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L414) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7721693515) 核对引渡法第14、18、28至31条的复核意见 |
| [9](09_procedural.md?plain=1#L116) | `d9ca212f5fb6` | 刑事诉讼法第193条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L435) |  |
| [10](09_procedural.md?plain=1#L128) | `433a7671df60` | 刑事诉讼法第268条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L453) | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7721540441) 核对刑事诉讼法第268条的复核意见 |
| [11](09_procedural.md?plain=1#L140) | `d40462c4ba6f` | 农村土地承包经营纠纷调解仲裁法第24条、第25条、第31条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L475) |  |
| [12](09_procedural.md?plain=1#L152) | `f837eb852b3b` | 国际刑事司法协助法第63条、第64条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7721642330) 核对国际刑事司法协助法第63条、第64条的复核意见 |
| [13](09_procedural.md?plain=1#L164) | `18e8d539d02d` | 民事诉讼法第201条 | 单列法学判断 |  |
| [14](09_procedural.md?plain=1#L176) | `7f8ca615efe8` | 农村土地承包经营纠纷调解仲裁法第34条、第35条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L507) |  |
| [15](09_procedural.md?plain=1#L188) | `bfccd5746243` | 刑事诉讼法第236条、第237条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L532) |  |
| [16](09_procedural.md?plain=1#L200) | `5923cc3cbf2a` | 引渡法第36条、第38条、第42条、第43条、第52条 | 单列法学判断 |  |
| [17](09_procedural.md?plain=1#L212) | `84a30619789e` | 民事诉讼法第200条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L546) |  |
| [18](09_procedural.md?plain=1#L224) | `ea7527f40293` | 引渡法第38条、第40条 | 单列法学判断 |  |
| [19](09_procedural.md?plain=1#L236) | `a4c3f776e61d` | 刑事诉讼法第40条、第51条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L572) |  |
| [20](09_procedural.md?plain=1#L248) | `5630da78d752` | 刑事诉讼法第117条 | 单列法学判断 | [意见](https://github.com/lean-cn-law/lean-cn-law/issues/449#issuecomment-7721590831) 核对刑事诉讼法第117条的复核意见 |
| [21](09_procedural.md?plain=1#L260) | `221b22b5e65b` | 民事诉讼法第37条、第38条、第39条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L593) |  |
| [22](09_procedural.md?plain=1#L272) | `d73bfd5204f3` | 民事诉讼法第178条、第180条 | 单列法学判断 |  |
| [23](09_procedural.md?plain=1#L284) | `0699c3364e88` | 海事诉讼特别程序法第108条 | [证明](../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean#L617) |  |
