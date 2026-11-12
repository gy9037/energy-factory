# UI-IMPL-R3 R9g-3：COVER-1920 限定适配视口

- 状态：review；执行者 Codex fallback `term_566c9813`（本续跑会话模型 Codex，未提供独立 session UUID）
- 前置：R9g-2 done，产品 `eefe8de3`；用户 2026-11-03 批准限定例外，见 `decisions/2026-11-03-r9g2-cover-and-600font.md`
- WIP：原 Claude Opus 5.5 在 `a5c21b78` 后 429；WIP 已提交但未验证，新执行者保留并验证，不盲目沿用。原 Claude 终端 `term_8a90357c` 暂停接 R9g-3。
- 输入：R9g-2 报告 §29、`E/r9g2/terrain/manifest.json` 的 `cover_1920_vte`、R9d4 §2、A3a R9g-2 检查点
- 边界：只做 COVER-1920；不改经济、content、占地、存档；不改 600 字重 fallback；不 push/PR/merge；不自我验收。

## 1. 实现范围

1. 从 `cover_1920_vte` 取所有实测露底组合（当前至少 F01 1920@100；以数据为准，不写死百分比），在**初次进入/回到初始地块**时使用同时容纳 E 且覆盖 V 的最小实际支持缩放。
2. UI 明确显示 **“适配视口 · {实际百分比}%”**；玩家手动缩放/平移后显示真实值，不继续冒称自动适配。
3. 只对实测露底组合生效；其他场地/组合/全局 D7 仍 75%。不纯色、不拉伸、不偷改 75%、不套用 F05/F06“适配初始地块”。
4. 若某组合仍无法容纳，提交 V/T/E/实际值并标 blocked，不裁切签通过。

## 2. 验证与交付

- 测试：F01 1920@100/125（按实测）初始/复位/手动缩放；其他场地和 1280@100/125/150 仍 75%；无灰边；E 完整；不得只测一张。
- 截图：F01 与对照场地 1920/1280 × 100/125/150 × day/night；记录产品 SHA、page、窗口、缩放、实际百分比、主题、场景/存档身份、路径、SHA256。
- 跑 targeted + 完整 suite；source_unchanged；经济/content/占地/存档 0 diff。
- 出新包 `release/2026-11-03_ui_r9g3_candidate/`（app+ZIP+demo-save+README+KNOWN-ISSUES+SHA256SUMS）；冒烟、probe 1280/1920、packaged walkthrough；报告 §30；写 `docs/verification/UI-IMPL-R3-R9g-3.done`，状态 review。
- 600 字重保持 fallback；A3 报告单列 P2，发布前换字体，不阻塞本轮布局验收。
- A3 最终验收必须锁 R9g-3 SHA；COVER 相关页必须复验。

## 续跑检查点（2026-11-03）

- 保留 WIP a5c21b78；修正提交 907af9959576766c65134870f983bd7c673cd5dc：只对 r9g2 实测 F01/1920×1080/UI100 启用 COVER；手动平移/定位清除自动适配标签；补复位/手动操作测试。
- suite-r3r9g3 首轮系统证书沙箱错误，保留原日志；suite-r3r9g3b 正在隔离副本重跑。未宣称通过；后续截图、导出和包走查继续。
- 工作树存在大量既有证据删除/未跟踪文件；不清理、不纳入本轮提交。经济/content/占地/存档契约 diff 0；无 push/PR/merge。

- 续跑最终候选 `b368754f3ec7583b22db98df567f1c6ff5b12ddb`：产品修正仍为907af9959，后续测试修正fc643e631/dbb1bc8f9/b368754f3处理A1与FT03旧75%断言。suite-r3r9g3b/c明确失败并中止；最终d轮运行中，第一组截图10603/0（414图）。报告§30已落盘检查点，done仍未写。

## 最终交付（2026-11-03；非自我验收）

- 产品 SHA `b368754f3ec7583b22db98df567f1c6ff5b12ddb`；WIP保留。suite-r3r9g3d FINAL True / 22 jobs / 0 failures / source_unchanged。定向相机567/0、A1 1026/0、美术337/0；B04仍214/3既有失败。
- 页面156图4975/0、地形153图3975/0；309图hash一致，另建156+12审查清单和24图F01/F02对照。获批宽屏教程场景79%，无教程页面81%；其他对照75%。
- **保留blocked**：F01 1280@100/150教程场景day/night的8px E安全边距仍不足，原R9g-2已存在；8条初始/复位记录和V/T/E在blocked-combinations.json，不签通过。
- 固定SHA包 `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/release/2026-11-03_ui_r9g3_candidate/`，ZIP `11135ff2862d3779559a4fa98c6364d493b1e366f74cbe339e66b07eca42eda5`，7/7哈希。导出/冒烟exit0，probe1280/1920各23/0，昼夜walk各49/0，最终0 ERROR，release演示档冒烟和签名验证通过。旧缓存污染诊断完整保留，重跑来自导出目录。
- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/UI-IMPL-R3-S1.md` §30。
- 证据：上述工作树 `docs/verification/evidence/ui-layout/r3s1/r9g3/`、`suite-r3r9g3d/`、`r3-r9g3-export/`。PNG/二进制为本地交付，Git提交报告/manifest/原始日志结果；既有工作树删除/未跟踪状态未清理。
- 无push/PR/merge。600 fallback仍P2；A3遗留及窄屏阻塞交R9g-4/PM，独立审查和用户视觉批准未做。执行交付不等于验收通过。
