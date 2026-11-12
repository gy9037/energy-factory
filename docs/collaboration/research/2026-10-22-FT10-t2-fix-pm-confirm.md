# FT-10 T2-fix P2-1：PM 短确认

2026-10-22（Asia/Shanghai）。**结论：P2-1 关闭；T2 的 H14 文案项可接受；没有发现新的 P1/P2。** H14 新句逐字采用 PM T2 首验 §三 的建议句；h/t2 新增的是独立字面量的精确断言，原断言未动；旧句负控能被两组新断言抓到。不关闭 FT-10/M2，不替代统筹终验。

标记：[已验证]＝本轮读 Git/文件/源码/证据；[推断]＝读源推理。R＝`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；P＝`R/product/energy-factory-formal-f1`。

## 一、身份与改动

| 项 | 值 | 核对 |
| --- | --- | --- |
| 分支／HEAD | `feature/ft10-t2-fix` @ `3c67d44a` | `git rev-parse`＝`3c67d44a`；tracked clean（0） | [已验证] |
| 起点 | `feature/ft10-t2-tutorials` @ `8f6d314c` | `8f6d314c` 是祖先；分支自其新建 | [已验证] |
| 提交 | `2d358f78` 文案 1 行 → `09fa2822` test +7 → `3c67d44a` docs | `git log 8f6d314c..HEAD` 三项；feat 仅 `help_panel.gd`，test 仅 h/t2 两个 runner，docs 提交 0 个 src/test | [已验证] |
| 产品 diff | 仅 `src/formal/ui/help_panel.gd` H14 一句（+1/−1） | `git diff 8f6d314c..HEAD -- src` 仅该文件；H01–H13、锚点、seen_help、谓词/facts/UI 结构 0 diff | [已验证] |
| 测试 diff | `ft10_h_runner.gd` +4、`ft10_t2_runner.gd` +3，只增不减 | `git diff 8f6d314c..HEAD -- tests` 仅两文件；无删除行，原断言未动 | [已验证] |
| 旧证据 | 0 M/D | `git diff --diff-filter=MD 8f6d314c..HEAD -- docs/verification/evidence` 为空；新增只在 `run-…t2fix`（2,753）与 `t2fix-dev-…0317Z`（9） | [已验证] |

## 二、H14 新句与断言

[已验证·逐字比对] 产品 `help_panel.gd` 的 H14 “已知限制”段现为：

> 已知限制：设置页尚未接入。教程按真实经营事件或明确阅读确认判定完成（TUT-06 还需确认已阅读 H07、H08、H12；TUT-08 需确认已阅读本页 H14）。确认已阅读本页只表示“导览已阅”，不代表全部解锁或已掌握。完成历史见“通知历史…”。

该段与 PM T2 首验报告 §三 的建议句**逐字相等**（本轮用脚本抽取比对，非目视）；`2d358f78` 只改这一行的一处，没有顺带改其它 Help 正文。

[已验证·读源＋run] **新断言严格度：**

- `ft10_h_runner.gd` `H-bodies`：对渲染后的 H14 正文，取以“已知限制”开头的行，**精确等于**上述整段独立字面量；另断言旧句“八段教程都按真实经营事件判定完成”不出现。字面量写在测试内，不从 `BODIES` 读回。
- `ft10_t2_runner.gd` `T2-ui-T08`：从教程面板“阅读…”打开 H14 后，对 `fm.help_panel.body.text` 做同一“已知限制”行精确相等断言。
- 两条都是新增；h +2（精确行、旧句不出现），t2 +1（精确行）。没有把原有关键词/前缀断言改成子集，严格度上升。

[已验证·dev 负控] `t2fix-dev-20261022T0317Z`：修正版 h 652/0、t2 198/0；把 `help_panel.gd` 临时换回 `8f6d314c` 旧句后，h 652/**2**（精确行、旧句不出现）、t2 198/**1**（精确行）。随后恢复，`e58028239fb8b736859a2ef79ce9d6ca13bf3c83c89af62b4a9f5fd99dc4ed7a` 与 `2d358f78` 的 `help_panel.gd` 一致。旧句确实能被新断言抓到。

## 三、受保护 run 与证据

[已验证] `docs/verification/evidence/ft10/run-20261022T031756Z-t2fix`：

- 快照 `09fa2822f215021f5a8bb1c41001bb19c088bcd7`；HEAD `3c67d44a` 相对快照只多 docs/证据（`git diff 09fa2822..HEAD -- src tests content project.godot formal_main.tscn` 为空）。
- `final-integrity.json`：`pass:true`、`input_unchanged:true`、`changed_files:[]`、默认/OS 路径与基线一致、HOME canary 通过；57 结果与 `expected` 完全相等（42 `PASS`＋15 `PASS (compile only)`）；`declared_failures:null`、`superseded:null`。
- 42 job **27,956/0**；`h` **652/0**、`t2` **198/0**、`t2shot` **19/0**；`t2shot` 4 PNG（1280×720／1920×1080 × 100%／150%，离屏），`shots.json` 尺寸/SHA 与文件一致。
- `SHA256SUMS.json` 2,695 文件、自 SHA `244e8f00f1f5aadc6cd0efca797122dc1550279f63974831a024dacebda3d504`；逐文件 bytes/SHA 0 失配。
- 116 个 `*process-gate.json` 全 `games:[]`；`final-process-gate.json` `clear:true`；`final-input-integrity.json` 4 个输入 0 变化。
- 计数差异（27,742→27,956）已核对：h +2、t2 +1 为新增断言；ft07ui 19,624→19,819、pubd-p0/p1/readers/s1 各 +4 来自未改动的 runner，均 0 失败；与历史波动一致，[推断] 为运行时长相关循环数，不影响本片结论。

[已验证] 报告 `docs/verification/FT10-T2-fix.md` 6,398B／`daba8cd701e6ded4dede1c539e9aa6cf6b708d81cc5c527df25f20b8262b6608`；交接 `docs/handoff/handoff-ft10-t2-fix-20261022.md` 3,386B／`64a6936233d8a9090aa260c8186effbf2b6bdb8a5ab2865b17695cd795641e0f`，与声明一致。T2 报告 `FT10-T2-tutorials.md` 只在 §2 help_panel 行追加 P2-1 状态、在 §8 P2-1 下加状态行；其它内容未改（diff 2 insertions/1 deletion）。

## 四、裁定

- **P2-1 关闭。** H14 新句逐字采用 PM 建议；h/t2 精确断言严格且旧句负控可抓；受保护 run h 652/0、t2 198/0。T2 的 H14 文案项可接受。
- **没有发现新的 P1/P2。** 产品只改一句文案；测试只增精确断言；全量 run 0 failures；旧证据 0 M/D；tracked clean。
- **不关闭 FT-10/M2；不写 V10-01/02/08 或任何 V10 通过；不替代统筹终验。** T2 链条仍需 FT-06 复核 `progress.gd`、Codex 独立复核、统筹终验与用户当前 SHA 批准；本分支不 push/merge。
- 继承的 P3（PM T2 首验 §四）不在本片：仅 H14 seen→tick、恢复批、layout_apply 失败 retry、导览按钮 on-screen、H 标签、t2 恒真断言；以及 P2-2 的发布说明句、建议句内容审签字。均不阻断 T2-fix 的 P2-1 关闭。

## 五、限制

本轮只读：未运行引擎/测试，未改产品/测试/证据/任务；只新增本确认。运行行为来自执行者受保护 run 与 dev 负控、逐文件 SHA 核对和源码阅读，不是本轮重跑。本确认是 PM 短确认，不是 Codex 独立复核/第三方盲审，也不替代统筹终验。
