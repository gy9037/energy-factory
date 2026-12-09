# UI-REMAINDER S2 统筹终验（限定）

2026-10-27（Asia/Shanghai）。**结论：接受 UI-REMAINDER S2 限定收口。** S2 的资源七符号、SaveState 全分支、四信息页导航/卡/研究锁/设备空态/运营事件、SP/TP/HP 可选页头生命周期，以及 P2-03 普通 ERROR 门禁均通过 Codex 非作者复核；P1=0、P2=0。**不表示 S3/S4、46 件全部接入、完整视觉、Windows/物理 DPI/性能或 FT-10/M2 通过。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ui-remainder-integration` |
| S1 终验 | `8639aefc`（S1 acceptance `research/2026-10-26-UI-REMAINDER-S1-coordinator-acceptance.md`） |
| S2 页头修复 | `17c5c759`（P2-02） |
| S2 P2-03 修复/候选 | `b166f655a46009dae6349bf0606c71122ce79a7f`，父 `17c5c759`；tracked clean |
| 新 run | `P/docs/verification/evidence/ui-remainder/run-20261026T180614Z-s2-fix3` |
| S2 专项 | 2,521/0 |
| affected 7 job | 8,557/0 |
| suite-final 12 job | **28,660/0**；test job 普通 ERROR=0；import 每组 2 条 known 单列 |
| 负控 | negative-header 135、negative-save 6、negative-error-gate checks0/checks1 均 blocked |
| 封存 | 10,636/10,636，SHA256SUMS SHA `3b67e21a9b0ef6c5a8db02ac3c5d8b949a7b3d2b0e61eec2f39f3137ea9705a2` |
| 保护 | 普通文件 1,631/1,631、旧证据 271,491/271,491 0 改；Q/N/M/E/F 保留 |
| PM 复验 | `research/2026-10-27-UI-REMAINDER-S2-fix3-pm-review.md` 17,048B/SHA `c6007e8e…bb3d`，**pass（仅 P2-03/P2-02 无回归）**；实看 12 张页头图 |

## 二、统筹独立抽核

1. **P2-03**：`ui_art.gd:108/113` 先 `has_meta` 再读，缺失 null；未关日志/吞错。`ui_error_gate.py` 分类 stdout/stderr 全部 ERROR；产品回溯/未解释阻断；import 两条已知消息限定 job/stderr/回溯/次数。新 run test job ERROR=0，Q 旧 147/656/1274 均被新门拒绝。[已验证·PM]
2. **P2-02**：72 条页头记录 100 applied/125/150 deferred 且 StyleBoxEmpty；100→125→150→100、各档起始、repeated deferred、fresh 短 Label、外部 override 恢复均通过；PM 实看 12 张无残留背景。[已验证·PM]
3. **S2 功能**：资源七符号保留原 Label 文本/对象；SaveState 成功勾仅 ready+无 job+q0，其它 error/lock/clock/warning/none；IS 四导航/Back/区域卡/研究 done/prereq/RP 不足/设备 empty/运营事件 error/empty/info；稳定门 0.25s+250ms+`_dirty/_region_left`。[已验证·PM]
4. **运行/封存**：12 job 28,660/0、exit 全0、无 timeout/SCRIPT ERROR；10,636 seal 独立重算；保护/旧证据 0 改；旧失败/中断/负控保留。[已验证·PM]
5. **ft07ui 计数**：19,504→19,539，测试字节相同；归一化 3,499 唯一断言、缺失0/新增0，净增35为 E02 NAV-05 重复项。[已验证·PM]

## 三、接受范围

- **接受**：资源栏七符号；SaveState 全分支及动态文字；IS 四导航/Back/区域卡/研究锁/设备空态/运营事件；SP/TP/HP 可选页头 applied/deferred 生命周期；普通 ERROR 门禁与负控；S2 新 run/seal/保护/旧失败保全；P2-02/P2-03 修复。
- **不接受为已完成/不覆盖**：S3 教程步骤/已读/通知类型、S4 全量回归/108页视觉；46 件全部接入；完整页面正文/输入路径视觉；Windows/物理 DPI/跨字体/长文字/root_tag/性能/24h/首次玩家/无障碍/发行权利；FT-10/M2；用户当前 SHA 批准与合并。

## 四、P1／P2／P3

**P1：0（S2 范围）。**
**P2：0。** P2-02 页头生命周期、P2-03 missing-meta ERROR 门禁均已关闭。

**P3（记录，不阻断）：**
1. 已知 import 每条 2 条 `formal_main.tscn` 缺场景错误，仍是隔离导入限制；不能写“全部日志零 ERROR”。
2. 页头视觉夹具用 show/hide，不等同真实 open/refresh/鼠标路径；12 张为定点抽查，不覆盖全部 72/218。
3. symlink 身份/目标未完整审计；保护统计为普通文件。
4. Windows/物理 DPI/长文字/性能/真实磁盘故障链未验。
5. S3/S4 未做；46 件并非全部接入。

## 五、下一步

1. **S3**：设置/教程/帮助/通知类型图标接线；教程四状态/已读/历史空态；保持设置仅会话、动态文字、FOCUS_NONE/焦点/模态、保存契约；3h/1.5h，先交 S3 review，再 S4。
2. **S4**：全 12 槽/108 页覆盖、负控、真实截图/目视、全量回归、报告/交接/封存。
3. 用户当前 SHA 批准/合并仍另需；不 push/merge。S2 的接受不自动关闭 FT-10/M2。

本记录为 S2 限定终验；Codex PM 做非作者技术/视觉复核，统筹未参与执行，不冒充第三方盲审。文件自身 SHA256 由交接/任务记录定位。
