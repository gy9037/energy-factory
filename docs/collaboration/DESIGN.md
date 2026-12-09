# 设计资料导航

设计目录：`research/2026-10-30-ui-design-pack/`（相对本目录）。

| 资料 | 用途 |
|---|---|
| [图片索引](design-gallery.html) | 按路径搜索设计 PNG，点击读取原尺寸文件 |
| [原始交接](research/2026-10-30-ui-design-pack/HANDOFF.md) | R3-income1 设计基线、页面与资源分类；后续决定需要叠加阅读 |
| [页面数据](research/2026-10-30-ui-design-pack/_authoring/data.json) | 页面 ID、变体和资源映射 |
| `pages-r3/` | 中文主设计效果图 |
| `pages-r3-income/` | A-01/A-05/A-06/A-INCOME-PENDING 收入补充 |
| `pages-en/`、`english/` | 英文设计，产品英文验收仍未完成 |
| `pending-design-r9d8/sources/` | R9d/R9d4 等固定规格 |
| `pending-design-r9d8/batch-12-claude-revision/` | 最新 EXP-04 回改、a–e 方案；用户只批准明确方向 |
| [用户决定 §12–16](decisions/2026-11-08-r9g14-followups-offscreen-render.md) | 断行、EXP、最新布局取舍 |

在仓库根执行 `python3 -m http.server 8795 --bind 127.0.0.1`，浏览器访问 `http://127.0.0.1:8795/docs/collaboration/design-gallery.html`。图片索引独立于旧机器绝对路径；原门户中历史产品比较图可能缺失，按 SYNC-SCOPE 判断。

设计图是目标/候选，不是产品截图。对照时固定页、窗口、缩放、主题、设计版本与产品 SHA；采用用户后来批准的规格变更。当前产品截图在根 `docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b10-r2/`。
