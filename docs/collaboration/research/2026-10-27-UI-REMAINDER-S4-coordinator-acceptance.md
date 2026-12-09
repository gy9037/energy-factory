# UI-REMAINDER S4／UI 产品接入 统筹终验（限定）

2026-10-27（Asia/Shanghai）。**结论：接受 UI-REMAINDER S4 及 S1–S4 UI 产品接入限定收口。** 12 槽×49 页、942 张最终 PNG、45/46 设计有消费者证据（1 项 chevron 明确未接入）、notice-info/warning 真实消费者补证通过；P1=0、P2=0。**不表示 46/46 全接、M2、FT-10、Windows/物理 DPI/性能/全字体/真实持久全链或发行验收通过；用户当前 SHA 批准与合并仍另需。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ui-remainder-integration` |
| S1/S2/S3 | `8639aefc`／`b166f655`／`bf808028`，均已限定终验 |
| S4 主候选 | `afb8496d`（12 槽/588 页/942 PNG；s4-final 5,743/0、suite 28,485/0） |
| S4 P2-01 补证 | `e66f5e66`（父 afb8496d；产品相对 0 diff；notice 2,163/0、关联 8,557/0、S2 2,521/0；48 条消费者记录/266 PNG） |
| S4 run | `run-20261026T200452Z-s4-r2`；补证 `run-20261026T213525Z-s4-fix` |
| 封存 | S4 26,138/SHA `704d103a…bc97`；S4 fix 10,652/SHA `71b03b17…7872`；均独立重算 |
| 保护 | 普通文件 1,631/1,631；旧证据 S4 fix 379,095/379,095 0 改；旧 S1–S4/Q/N/M/E/F/失败保留 |
| PM S4 首验 | `research/2026-10-27-UI-REMAINDER-S4-pm-review.md` 37,356B/SHA `097a8e5f…3706`，needs-fix（P2-01 notice-info/warning） |
| PM S4 fix 复验 | `research/2026-10-27-UI-REMAINDER-S4-fix-pm-review.md` 23,103B/SHA `84532025…5244`，**pass（仅 P2-01 补证）**；亲看 48 张 notice 原图 |

## 二、统筹独立抽核

1. **12 槽×49 页**：实际 588 个唯一 `(slot,page)`，12×49；942 PNG 由 S4 676＋suite 88＋S2 130＋S3 48 组成；slot/scale/theme/synced/waited 记录与 SHA 一致。[已验证·PM]
2. **45/46 消费者**：41 项 S4 可见节点观察＋2 项 S2 SaveState warning/error＋2 项 notice-info/warning 补证＝45；chevron 无消费者，保留 unused。不称 46/46。[已验证·PM]
3. **notice-info/warning**：真实挂载 TutorialEntry、readonly/lock-conflict ReadOnlyBar、selection warning；100/125/150 day/night 48 条记录，节点路径/可见性/StyleBoxTexture 身份/源产品 SHA/切片/margin/rect/原文字/FOCUS_NONE/mouse 与同步 PNG 对应；产品 0 diff。[已验证·PM]
4. **运行/负控**：S4 主 s4-final 5,743/0、suite 28,485/0、S2 2,521/0、S3 1,781/0；S4 fix notice 2,163/0、关联 8,557/0、S2 2,521/0；9 负控目标命中；普通 ERROR test=0/import 2 known。[已验证·PM]
5. **失败保全**：首次 S4 timeout、s4-01 50 失败、notice-01/02 失败、旧 S1–S4/Q/N/M/E/F 全部保留；封存/保护独立重算。[已验证·PM]

## 三、接受范围

- **接受**：S4 12 槽/588 页/942 PNG 覆盖；45/46 设计消费者证据；notice-info/warning 真实消费者补证；S1–S3 已接受范围；S4 主/补证 run、负控、seal、保护、旧失败保全。
- **不接受为已完成/不覆盖**：46/46 全接（chevron 未接）；M2/FT-10 整体；Windows/物理 1920/系统 DPI/跨字体/长文字/性能/24h/首次玩家/无障碍/发行权利；真实持久通知全链（显示夹具＋原 notify 回归）；设备页“稳”字缺字等字体问题；按钮所有 hover/pressed/disabled 实际绘制与逐锚点焦点。

## 四、P1／P2／P3

**P1：0。**
**P2：0。**

**P3（记录）：**
1. chevron 无消费者，unused；46 项账本为 45 证明＋1 未接。
2. 49 页集合门当前 runner 只锁 12 核心页，实物完整但未来需全 49 集合门。
3. 设备页“稳”字缺字为继承字体问题，未诊断/未修。
4. 100% 菜单既有裁切、SP/TP/HP 125/150 页头 deferred、IS 可选页头未接、紧凑 HUD 重复图标省略继续。
5. notice 内容 margin=0，部分文字贴边但未缺失；视觉为定点签认。
6. 旧 suite/负控为引用基线，N 未重跑；import 两条 known 仍存在。
7. 用户当前 SHA 批准与合并未做；无 push/PR/merge。

## 五、下一步

1. **用户当前 SHA 批准/合并**：对 `feature/ui-remainder-integration` 当前候选 `e66f5e66`（含 S1–S4）审阅；是否合并/如何合并由用户决定。统筹未 push/merge。
2. **M2 打包前**：FT-06 覆盖/证据、FT-04/05 lane、首次玩家 ≥3、Windows/native/物理 DPI/性能等仍按各自任务；S4 接受不代表 M2。
3. **字体缺字/chevron/49 页门**另立小片或记录；不在 UI 接入收口内自动修复。

本记录为 UI-REMAINDER S4/UI 接入限定终验；Codex PM 做非作者技术/视觉复核，统筹未参与执行，不冒充第三方盲审。文件自身 SHA256 由交接/任务记录定位。
