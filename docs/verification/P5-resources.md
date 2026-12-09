# P5 来源及替换检查（C1 起）

## 资产
- `assets/p5/` 共 46 个 SVG：buildings / overlays / terrain / controls × day / night。
- 全部取自 B 阶段 v0.2 草稿 `research/RI-P5-assets-draft/`（产品树外）。
  - 按相对路径逐字节 `cmp` 比对，46/46 一致，没有修改。
  - B 登记 `resources.md` SHA256 `5ebc8354ceb216e3323f41af2932e8a95dcbd2d45040e7137ff442c860a8f0d3`。
  - `manifest.json` SHA256 `29dd84620cd78be39b76726eafe09250bd008b4af1a47b96bb98baa19e05c8e8`。
- 来源、生成方式、许可核查与未知项沿用 B 登记，本文不重复，也不扩大结论：
  - 资产为原创几何生成；
  - 未使用第三方图像、字体、图标或纹理，未使用 AI 生图；
  - 零采购、零下载素材。

## 代码
- 新增产品代码：
  - `src/p5_theme.gd`、`p5_view.gd`、`p5_cell.gd`、`p5_field_map.gd`、`p5_region.gd`、`p5_main.gd`；
  - `p5.tscn`；
  - 测试 `tests/p5_ui_runner.gd`、`p5_layout_runner.gd`。
- 均为本任务原创编写，继承本产品 P4 主界面与模型，不引入外部仓库代码。
- 区域图的河谷、坡带由 `_draw` 实时绘制，草木岩石贴 `terrain` SVG。没有使用冻结的 v5 预览 PNG。
- 字体仍为 Godot 4.7.2 默认字体，沿既有依赖登记。CJK 回退见 B3 只读核查，本轮不新增字体。

## 未做
- 发行许可、NOTICE、签名审查。
- V5 与可访问性验收。
