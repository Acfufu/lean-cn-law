## 已在陡坡开垦种植农作物，何时须退耕并植树种草？

[《中华人民共和国水土保持法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193023/content.html)（`cn_07_009`）2010-12-25 修订，依第60条自 2011-03-01 施行。2026-12-26 把第20、23、37条六款与 `corpus/national/cn_07_009/source.json` 所固定的文本逐款核对。

假设省级依法把禁垦线降至20度。一块已查明属于荒陡坡的地，19.9度开垦种植农作物须采取水土保持措施，20度则触及禁令。若“以下”含本数，20度还触发措施义务，若严格低于则不触发。履行措施不能推出获准开垦。已在禁垦陡坡开垦种植农作物的，再查第37条如何治理。

模块及命名空间为 `CnLaw.Semantics.Ecology.SoilAndWaterConservation.SlopeCultivation`。

| 条号 | 条件与结论 | 定理 |
| --- | --- | --- |
| 20 | 第1、2款。全国25度含本数，地方只能降低。已核无较低线、尚未查清和声称降低却未降低分开处理。地方线未明仍可确认25度以上达到禁垦坡度。 | `limit_cases`, `unresolved_line`, `known_line_status`, `local_ban_iff`, `ban_excluded` |
| 20 | 第1款。经济林仍按25度查科学选种、合理规模、保持措施和防流失要求。 | `forest_iff`, `forest_status` |
| 20 | 第2款并参第23条第2款。当地县级政府划定且公告。省级依本地实际制定具体办法。两项分别核实。 | `implementation_complete`, `county_and_province_status` |
| 23 | 第1、2款。造林、抚育幼林、种中药材等在坡地达到5度即查措施。荒坡开垦种植农作物另查禁垦上界。缺测保留待核。 | `planting_iff`, `waste_range`, `measures_excluded`, `missing_reading`, `unknown_upper` |
| 23 | 第2款联读第20、37条。荒陡坡开垦种植农作物，在有效地方线处两项同时成立须含本数且界线至少5度。若低于5度，荒坡措施区间为空，已垦禁坡治理仍可能触发。 | `overlap_iff`, `line_under_five` |
| 37 | 第1款。已在禁垦陡坡开垦种植农作物，通常按国家有关规定退耕并植树种草。按后句为特别安排理解，耕地短缺且退耕确有困难时，改为修梯田或采取其他保持措施。 | `treatment_iff`, `treatment_status`, `exclusive`, `hardship_on_local_slope` |
| 37 | 第1款。仅采取其他适当措施时，缺地已证，退耕困难证实则满足替代要求，否定则不满足通常要求，待核则不评价履行。 | `performance_status`, `performance_none_iff`, `performance_iff`, `alternative_only` |
| 37 | 第2款。坡耕地按情况采取梯田、坡面水系整治、蓄水保土耕作、退耕等措施，无5度下限。与第1款并列显示，不替当事人选措施。 | `treatment_at_line` |

坡度以共用正分母的非负有理数表示。两种“以下”读法均供复核。地方文件、地类与划定范围、同类活动、退耕困难及措施适当性另行取证。示例不指向特定地方，不判断第49条处罚或复议诉讼程序。

在仓库根目录复核原文和投影

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_009 --articles 20,23,37
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_07_009 --articles 20,23,37 --file CnLaw/Semantics/Ecology/SoilAndWaterConservation/SlopeCultivation.lean
lake build CnLaw.Semantics.Ecology.SoilAndWaterConservation.SlopeCultivation
```
