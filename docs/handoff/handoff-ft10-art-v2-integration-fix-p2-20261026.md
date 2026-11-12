# 交接：FT-10 美术 v2 修复 P2 补证

状态：**review，未自我验收**。不 push/PR/merge；不关闭 FT-10/M2；视觉待 Codex 定点复验。

## 固定件

- 分支/代码测试 HEAD：`feature/ft10-art-v2-integration` / `512a3c28`
- 本次 targeted run：`docs/verification/evidence/ft10/run-20261026T1143Z-artv2-fix-p2/`（7 job，27,357/0，final PASS，112 PNG）
- 本次负控：`...-fix-p2-mutations/`（M4 前缀 4 杀）
- 旧 clean run：`run-20261026T1042Z-artv2-fix`（28,434/0，保留未改）；旧 mutations 保留
- Report：`docs/verification/FT10-art-v2-integration-fix-p2.md`

## 已做

- P2-01：`required_width` 纳入 `▶ `；125/150 day/night 实际选中 22 类，断言 exact text/tooltip/price/FOCUS_NONE/theme icon/glyph/container；150% 宽 460 px；4 张 1280/1920@150 selected 截图；M4 4 条选中断言杀。
- P2-02：区域页 1280/1920@150 day→night 同一挂载/同一 thumbnail node IDs；F01/F02 整图昼夜、F03–F06 v004 fallback；4 张截图 + shots.json 记录 theme/scale/save/node/SHA；未改 enable/存档。
- P3：source/SUMS/SEAL 身份纠正；M2 40 条累计口径；draft bounds 在打开后执行；负控 48 ERROR 分类；无中断只指最终轮；seal rc 由 process-exit.json 记录（0/0）。
- 本 targeted run：art 343、ft10m 3,285、ft03ui 199、ft07ui 19,434、s 143、artshot 498、ft10mshot 3,455；7 stderr 0/0；source manifest `d567b794…`；final `33a944fa…`；SUMS `70e31259…`；SEAL own `b451b245…`，171 条。

## 未做/未验

- 未重跑无关全量；不把 27,357 替代旧 28,434。
- 视觉（选中态、区域页、F01/F02、32px、缩略图）仍待 Codex；100% 历史长行裁切保留；物理 1920/Windows/DPI/性能/24h/首次玩家/权利审查未验。
- 未自我验收；不关闭 FT-10/M2。

## 下一步

1. Codex 定点看 4 张 selected + 4 张 region day/night 图与 shots.json 节点/路径记录。
2. 确认 P2-01/P2-02 与 P3 更正 → 统筹终验 → 用户当前 SHA 批准 → 协调者合并。

## P2b 补证（2026-10-26）

- 测试-only HEAD `2dc634a8`；新 targeted run `docs/verification/evidence/ft10/run-20261026T1224Z-artv2-fix-p2b/`（4 job，7,667/0，final PASS，128 PNG 总计＝124 截图＋4 source，163/163 SHA，stderr 0/0）。
- 草稿选中态：U1/U2/U3 实际选中，125/150 day/night 字形/容器断言全绿；1280/1920@150 day/night 四张 `draft-selected`（U3）。
- 区域页稳定态：0.25s＋stats 完成后截图；top/mid/bottom × day/night × 1280/1920 共 12 张，F01–F06 全覆盖（含 F05 夜、F06 昼夜）；retry=false，F02 启用/扩建规则未改，同节点/同 save。
- P2 run/mutations 未改；M4 仍有效。
