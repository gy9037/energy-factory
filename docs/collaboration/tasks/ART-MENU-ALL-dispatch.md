# ART-MENU-ALL：22 类建造菜单 B 角色符号全套（研究区，派工）

状态：**dispatched（2026-10-22 18:50）**。研究区 only，不写产品；不自我验收。

工作根：`R = /Users/guoyong/AI开发项目/Idea Lab/reactor-idle`
已有 B 样张：`R/research/art-delivery-20261022-night/menu/<K>-menu-B-32-<day|night>.svg`（C1/S1/C3/G2/G3 五类）
输出根：`R/research/art-delivery-20261022-menu-all/`（新目录；不改旧 `art-delivery-20261022` / `art-delivery-20261022-night` 封存）

## 背景

- 用户 18:35 确认风格，要求“集中把剩余素材全部处理掉”；菜单图标选 B 角色符号版。
- 建造菜单有 22 类建筑（`content/formal-f1-content-1.0.0/buildings.json`），若只给 5 类图标会出现“部分有图标、部分纯文字”的不对称；本片补齐 22 类 B 符号，供一次性接入。
- 沿用五类 B 的圆徽章、独特轮廓＋角色色、32×32 设计；昼夜各一张。

## 目标

1. 读取 `buildings.json` 的 22 个 id/name/role，建立“角色基础形＋型号差异”的统一符号系统：
   - 发电：G1 风力、G2 太阳能阵列、G3 太阳能电站、G4 燃煤、G5 大型燃煤、G6 燃气；
   - 散热：C1 风扇、C2 散热器组、C3 冷却塔；
   - 储能：S1 电池柜、S2 储能电站、S3 快充站；
   - 接入：U1 居民、U2 商业、U3 工业；
   - 研究：R1 研究室、R2 研究中心、R3 实验基地；
   - 网络：N1 升压站、N2 输电塔、N3 降压变电站、N4 配电站。
2. 输出 22 类 × 昼/夜 = 44 张 `menu/<K>-menu-B-32-<day|night>.svg`（32×32，viewBox 0 0 32 32），以及 44×3 = 132 张 32/48/64 PNG 预览（RGBA）。五类已有 B 可复用/保持逐字节，不重画；新增 17 类。
3. 每类图标下/旁必须有建筑名称标签（HTML 与 contact sheet），不靠图标单独识别；相同 role 的型号用轮廓/小徽记/色阶区分，避免只有颜色差异。
4. 生成 `index.html` 分类页：按 6 个 role 分组，22 类 × 昼夜 × 32/48/64；可切换适应/实际宽度；标签写名称/ID/role；沿用现有 art gallery 的暗色排版与键盘交互。
5. 交付 `README.md`、`manifest.json`、`SHA256SUMS`、`scripts/menu_all_build.py`（确定性、无生成模型、无外部位图/字体）；旧 A1/A2 与 N2/N3 封存 0 改。
6. 不写产品 assets/src/五 JSON/旧证据；不跑 Godot；不自我验收；不声称美术整体/M2 通过。

## 验收

- 44 SVG：32×32、viewBox、昼夜几何一致、alpha 边界在画布内（`outside_32px_alpha=0`）、无外部引用/字体；
- 132 PNG：32/48/64、RGBA、尺寸正确；
- 22 类名称/ID 与 `buildings.json` 一一对应；每类至少有名称标签；
- 新旧五类 B 逐字节保持；旧封存 0 改；
- HTML 链接 0 坏链；contact sheet 可读；
- 两次重建一致；SHA256SUMS 逐项 0 不符。

## 时限

3h 上限/1.5h 检查点；连续作业，完成或阻塞时一次性回报：22 类清单、44 SVG/132 PNG 数量、manifest/SHA、HTML 路径、未做/未验、模型/session、绝对路径。
