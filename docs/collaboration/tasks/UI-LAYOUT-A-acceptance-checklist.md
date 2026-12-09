# UI-LAYOUT-A 验收清单（待实现完成后使用）

状态：**待验收**。当前只完成 A0 基线＋LayoutSpec，A1 host rewrite/A2/截图/导出未完成，不得按本清单提前放行。

## 1. 身份与范围

- [ ] 分支 `feature/ui-layout-a`，base `3efd9d9f`；记录最终 commit SHA；未 push/PR/merge。
- [ ] 产品 diff 只含 UI/layout/overlay/zoom 相关文件；`src/formal/model`、`content`、五 JSON、`world_store`/`codec`、`project.godot`、settings 持久化 **0 diff**。
- [ ] 不包含 B 布局、A/B 持久化、新地图美术、经济/存档规则改动。
- [ ] 地图美术仍为现有 F01/F02 等资产；overlay 是 UI 层。

## 2. A0/A1 基线

- [ ] A0 baseline：13 jobs 0 failures、source_unchanged true、LEDGER 逐条记录。
- [ ] LayoutSpec：461/0；`spec-1` parse error 保留，`spec-2` final true。
- [ ] 测试迁移台账：old → new → reason → layer 逐条；功能断言未放宽。
- [ ] `LayoutSpec` 纯表覆盖 A × 1280/1920 × 100/125/150 × default/build/selected；地图 ≥400×300；D6 收窄规则。

## 3. A1 默认态/外壳

- [ ] 顶栏：品牌/天时/资源 chip/存档/设置；`Root/TopBar` 路径或替代路径有记录。
- [ ] 左导航 64/72；建造面板 0/208/240 默认收起；右侧概览 300/340（不是“未选中”空白）。
- [ ] 中央 MapStack：场地 tabs、缩放控件、本场目标卡、教程左下卡片、离线右上 toast、halt/RO 顶部横幅。
- [ ] 常规 UI 无全宽横条；D1 离线 ≥60s 自动结果卡 + toast；D3 halt/RO 不占全宽。
- [ ] 默认主地图 75%；布局草稿保持 100%；每场视口保存/恢复包含 fit/zi/origin。
- [ ] **全场/适应场地**：fit_pct 由 LayoutSpec/FieldView 计算；1280/1920 当前场地完整边界；保留 75/100/125/150；`zi=-1` 的 next_zi/zoom_at 行为正确。
- [ ] 地图 overlay：真实设备节点/标签/状态/电力连线/未接通；根 `MOUSE_FILTER_IGNORE`；不挡地图点击/滚轮/键盘；选中高亮。
- [ ] 教程/离线/toast 不重叠、可关闭；浮层不挡地图命中。

## 4. A2 建造/选中/尺寸

- [ ] 建造态：建造面板展开卡片化（两行），右侧建造详情；1280@150 右侧收窄；搜索按 D10 推迟；页签可选。
- [ ] 选中态：设备详情（状态/出力/热度/寿命/维护/电网连接/升级/维修/暂停/定位）；右侧 320/360。
- [ ] 1920/125/150 适配；12 档几何/截图；地图 ≥400×300。
- [ ] A 测试构建：macOS universal 导出、启动冒烟、`m1_package_probe`；overlay/缩放实际可见。
- [ ] 导出包含 raw SVG/PNG 与 `ui_art.gd` 回退；日志无 `UI art SVG failed`/missing。
- [ ] 截图矩阵：1280/1920 × default/build/selected × 100/125/150；至少给用户 A-default/A-build/A-selected 三张。

## 5. 回归与证据

- [ ] 现有 UI/12 档/通知/设置/教程/帮助/信息页/job 回归；几何断言变更逐条登记；功能失败按真实回归处理。
- [ ] 存档/经济/内容 JSON 零改动；保护区/旧证据 0 diff；输入/默认档/canary/process gate。
- [ ] 新 run 根不覆盖旧证据；报告 `P/docs/verification/UI-LAYOUT-A.md`、交接 `P/docs/handoff/handoff-ui-layout-a-20261029.md`。
- [ ] 未验项明确：Windows/native、首次玩家、性能、M2、B、A/B 持久化、新美术资产。

## 6. 验收链

- [ ] 执行者交 review（不自我验收）。
- [ ] PM 首验（GPT 不可用则 Claude 代理并披露）读源/读证据。
- [ ] 统筹终验：范围、diff、测试、截图、导出、未验项；必要时 PM 复验。
- [ ] 用户当前 SHA 批准后才谈合并；main 仍按栈门禁处理。

## 7. 已知风险/待决

- D1 离线契约；D3 halt/RO 例外；D6 1280@150 宽度；D8 双尺寸/1280 主验收；D9 持久化 FT-11。
- fit zoom 低于 75% 会影响 `ft10_art_runner` 的“75% 最小”假设，按 spec change 登记。
- 效果图节点/连线是 overlay，不是现有地图渲染；实际位置/数量由存档决定。
