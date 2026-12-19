# 立法草案事前压力测试报告

本报告在草案正式生效前自动比对新旧文本或分段计算表，定位数值边界变化、潜在反向跌落与受波及的下游引用，并生成可供 Lean 4 独立重放的算术命题。

## 输入指纹与求解环境

- Z3 版本：`4.15.4`
- `before` SHA-256：`18dc985add806fafb1735bc636b449324ce06e6082fe3cf093f426e6096c97d0`
- `after` SHA-256：`cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428`

## 《中华人民共和国劳动合同法》条文变动对照

旧稿共 98 条，新稿共 98 条，检出 **4 个条号**发生变化：

- **第 57 条**：文字变化（行号 311 → 313）
- **第 63 条**：文字变化（行号 343 → 355）
- **第 66 条**：文字变化（行号 351 → 365）
- **第 92 条**：文字变化（行号 455 → 473）

### 数值门槛与边界变化

共定位 **3 处**原子条件边界变化、**0 处**整数空区间，另有 **2 组**识别到的数值条件未能唯一配对（差异区间均为左闭右开 `[下界, 上界)`）：

- **第 57 条**：`不得少于五十万元` → `不得少于人民币二百万元`，受影响区间 `[50,000,000, 200,000,000)`（单位：分），在最小差异输入处由“满足 → 不满足”。
- **第 92 条**：`一千元以上` → `五千元以上`，受影响区间 `[100,000, 500,000)`（单位：分），在最小差异输入处由“满足 → 不满足”。
- **第 92 条**：`五千元以下` → `一万元以下`，受影响区间 `[500,001, 1,000,001)`（单位：分），在最小差异输入处由“不满足 → 满足”。

> **边界提示**：本节仅核验同条内局部语境可唯一对齐的单个原子比较；适用主体、构成前提或但书例外可能在同一条其他句段中同步调整，未配对项及未识别句式须回读条文原文。比例条件按整数基点比较。

### 受波及的下游引用（待人工复核）

基于固定上游镜像 `8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f`，按快照条号及司法解释跨版本同文建议位置双向检索（同一处发生同文异号的引文可能同时列出原条号与建议新条号两个位置；结果含效力待核页面，命中仅提示优先复核，法名级提及单列于后）：

**条号级引用**：0 处。


**法名级提及**：12 处（法律 1、行政法规 4、司法解释 7）。

- [法律《中华人民共和国社会保险法》85](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E6%B3%95%E5%BE%8B/%E7%A4%BE%E4%BC%9A%E4%BF%9D%E9%99%A9%E6%B3%95/%E7%AC%AC085%E6%9D%A1.md#L3) → 全法（仅指向法名）
- [行政法规《中华人民共和国劳动合同法实施条例》1](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E8%A1%8C%E6%94%BF%E6%B3%95%E8%A7%84/%E5%8A%B3%E5%8A%A8%E5%90%88%E5%90%8C%E6%B3%95%E5%AE%9E%E6%96%BD%E6%9D%A1%E4%BE%8B/%E7%AC%AC001%E6%9D%A1.md#L3) → 全法（仅指向法名）
- [行政法规《对外劳务合作管理条例》44](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E8%A1%8C%E6%94%BF%E6%B3%95%E8%A7%84/%E5%AF%B9%E5%A4%96%E5%8A%B3%E5%8A%A1%E5%90%88%E4%BD%9C%E7%AE%A1%E7%90%86%E6%9D%A1%E4%BE%8B/%E7%AC%AC044%E6%9D%A1.md#L5) → 全法（仅指向法名）
- [行政法规《旅行社条例》58](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E8%A1%8C%E6%94%BF%E6%B3%95%E8%A7%84/%E6%97%85%E8%A1%8C%E7%A4%BE%E6%9D%A1%E4%BE%8B/%E7%AC%AC058%E6%9D%A1.md#L3) → 全法（仅指向法名）
- [行政法规《中华人民共和国船员条例》35](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E8%A1%8C%E6%94%BF%E6%B3%95%E8%A7%84/%E8%88%B9%E5%91%98%E6%9D%A1%E4%BE%8B/%E7%AC%AC035%E6%9D%A1.md#L3) → 全法（仅指向法名）
- [司法解释《最高人民法院关于审理劳动争议案件适用法律若干问题的解释（三）》序言.md 第 1 行（mirror_active）](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E5%8F%B8%E6%B3%95%E8%A7%A3%E9%87%8A/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2%E5%85%B3%E4%BA%8E%E5%AE%A1%E7%90%86%E5%8A%B3%E5%8A%A8%E4%BA%89%E8%AE%AE%E6%A1%88%E4%BB%B6%E9%80%82%E7%94%A8%E6%B3%95%E5%BE%8B%E8%8B%A5%E5%B9%B2%E9%97%AE%E9%A2%98%E7%9A%84%E8%A7%A3%E9%87%8A%EF%BC%88%E4%B8%89%EF%BC%89/%E5%BA%8F%E8%A8%80.md#L1) → 全法（仅指向法名）
- [司法解释《最高人民法院关于审理劳动争议案件适用法律若干问题的解释（四）》序言.md 第 1 行（mirror_active）](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E5%8F%B8%E6%B3%95%E8%A7%A3%E9%87%8A/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2%E5%85%B3%E4%BA%8E%E5%AE%A1%E7%90%86%E5%8A%B3%E5%8A%A8%E4%BA%89%E8%AE%AE%E6%A1%88%E4%BB%B6%E9%80%82%E7%94%A8%E6%B3%95%E5%BE%8B%E8%8B%A5%E5%B9%B2%E9%97%AE%E9%A2%98%E7%9A%84%E8%A7%A3%E9%87%8A%EF%BC%88%E5%9B%9B%EF%BC%89/%E5%BA%8F%E8%A8%80.md#L1) → 全法（仅指向法名）
- [司法解释《最高人民法院关于审理劳动争议案件适用法律问题的解释（一）》序言.md 第 1 行（mirror_active）](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E5%8F%B8%E6%B3%95%E8%A7%A3%E9%87%8A/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2%E5%85%B3%E4%BA%8E%E5%AE%A1%E7%90%86%E5%8A%B3%E5%8A%A8%E4%BA%89%E8%AE%AE%E6%A1%88%E4%BB%B6%E9%80%82%E7%94%A8%E6%B3%95%E5%BE%8B%E9%97%AE%E9%A2%98%E7%9A%84%E8%A7%A3%E9%87%8A%EF%BC%88%E4%B8%80%EF%BC%89/%E5%BA%8F%E8%A8%80.md#L1) → 全法（仅指向法名）
- [司法解释《最高人民法院关于审理劳动争议案件适用法律问题的解释（二）》序言.md 第 1 行（mirror_active）](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E5%8F%B8%E6%B3%95%E8%A7%A3%E9%87%8A/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2%E5%85%B3%E4%BA%8E%E5%AE%A1%E7%90%86%E5%8A%B3%E5%8A%A8%E4%BA%89%E8%AE%AE%E6%A1%88%E4%BB%B6%E9%80%82%E7%94%A8%E6%B3%95%E5%BE%8B%E9%97%AE%E9%A2%98%E7%9A%84%E8%A7%A3%E9%87%8A%EF%BC%88%E4%BA%8C%EF%BC%89/%E5%BA%8F%E8%A8%80.md#L1) → 全法（仅指向法名）
- [司法解释《最高人民法院关于审理拒不支付劳动报酬刑事案件适用法律若干问题的解释》第001条.md 第 3 行（mirror_active）](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E5%8F%B8%E6%B3%95%E8%A7%A3%E9%87%8A/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2%E5%85%B3%E4%BA%8E%E5%AE%A1%E7%90%86%E6%8B%92%E4%B8%8D%E6%94%AF%E4%BB%98%E5%8A%B3%E5%8A%A8%E6%8A%A5%E9%85%AC%E5%88%91%E4%BA%8B%E6%A1%88%E4%BB%B6%E9%80%82%E7%94%A8%E6%B3%95%E5%BE%8B%E8%8B%A5%E5%B9%B2%E9%97%AE%E9%A2%98%E7%9A%84%E8%A7%A3%E9%87%8A/%E7%AC%AC001%E6%9D%A1.md#L3) → 全法（仅指向法名）
- [司法解释《最高人民法院关于审理涉船员纠纷案件若干问题的规定》序言.md 第 9 行（mirror_active）](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E5%8F%B8%E6%B3%95%E8%A7%A3%E9%87%8A/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2%E5%85%B3%E4%BA%8E%E5%AE%A1%E7%90%86%E6%B6%89%E8%88%B9%E5%91%98%E7%BA%A0%E7%BA%B7%E6%A1%88%E4%BB%B6%E8%8B%A5%E5%B9%B2%E9%97%AE%E9%A2%98%E7%9A%84%E8%A7%84%E5%AE%9A/%E5%BA%8F%E8%A8%80.md#L9) → 全法（仅指向法名）
- [司法解释《最高人民法院关于审理涉船员纠纷案件若干问题的规定》第008条.md 第 13 行（mirror_active）](https://github.com/lexifina/china-law/blob/8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f/%E5%8F%B8%E6%B3%95%E8%A7%A3%E9%87%8A/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2/%E6%9C%80%E9%AB%98%E4%BA%BA%E6%B0%91%E6%B3%95%E9%99%A2%E5%85%B3%E4%BA%8E%E5%AE%A1%E7%90%86%E6%B6%89%E8%88%B9%E5%91%98%E7%BA%A0%E7%BA%B7%E6%A1%88%E4%BB%B6%E8%8B%A5%E5%B9%B2%E9%97%AE%E9%A2%98%E7%9A%84%E8%A7%84%E5%AE%9A/%E7%AC%AC008%E6%9D%A1.md#L13) → 全法（仅指向法名）


本次共生成 **3 条**待重放 Lean 4 算术命题，输入摘要、变动位置与证据详见 [result.json](../../results/draft_labor/result.json) 与 [Replay.lean](../../tests/fixtures/draft-labor/Replay.lean)。
提示：仅生成 `Replay.lean` 本身不代表已通过内核校验，请附加 `--verify-lean` 参数完成公理审计与内核重放。
