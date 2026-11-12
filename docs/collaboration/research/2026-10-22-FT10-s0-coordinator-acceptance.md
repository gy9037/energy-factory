# FT-10 S0 统筹复核（技术探针：非普通文件类型判定）

2026-10-22（Asia/Shanghai）。**结论：接受 S0 作为技术探针交付，P1=0；设置持久化在现合同下不放行；建议 U2=A（设置仅本会话有效，持久化留 FT-11），待用户裁定。** S0 未改产品；现有 save layer 的 `file_exists` 判缺＋rename 对 FIFO/socket target 静默替换另立补丁（P2）。不关闭 FT-10/M2，不写设置持久化/V10-07 通过。

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支／HEAD | `test/ft10-s0-type-probe` @ `be530dc7`（`5d611f55` → `bb020966` 探针 → `35725d99` 报告/证据 → `be530dc7` 交接） |
| 改动范围 | 180 文件 +23,331，全 docs/test-only；src/content/assets/五 JSON/project.godot 0 diff；旧证据除 S0 新增 0 改动；无 PR/merge |
| 报告／交接 | `docs/verification/FT10-S0-file-type-probe.md` 15,324B/SHA `b3c095d2…8931`；handoff 3,173B/SHA `54f9cf71…8f2d` |
| PM 首验 | `research/2026-10-22-FT10-s0-review.md` 24,618B/SHA `b0c3e63b…acacf`；P1=0、P2×5、P3×6；建议接受探针、U2=A |
| 证据 | `docs/verification/evidence/ft10/s0-typeprobe/`；SHA256SUMS 177/177；最终 run `run-20261022T0450Z` 58 次调用；3 份阻塞栈 |
| 引擎 | Godot 4.7.2.stable.official.ed1daf0bf（SHA `c7cccbf8…`）；macOS Darwin 24.6.0/APFS |
| 产品边界 | tracked clean；默认根 canary 三次 run unchanged；未碰系统设备/根路径 |

## 二、统筹独立抽核

1. **无 lstat/类型/nlink API**：ClassDB 枚举 `FileAccess`/`DirAccess`/`OS` 无 lstat、get_file_type、get_mode、nlink、inode；`is_link/read_link/is_equivalent/get_unix_permissions/get_size` 都不含类型位；引擎源内部 stat/lstat 未暴露公开接口。[已验证]
2. **静态 FIFO/socket 间接判定**：普通 `FA.file_exists=T/DA.file_exists=T`；目录 `FA=F/DA=F/dir=T`；FIFO/socket `FA=F/DA=T/get_size=-1`；链接→FIFO/socket `FA=F/DA=T/is_link=T`；父目录链接的子路径 `is_link=F`（必须逐段检查）。该模式可作“非普通→拒绝”的保守判据，但不是合同级类型 API，依赖未文档化语义，需钉死 4.7.2/升级回归。[已验证/推断]
3. **静态打开**：42 次独立进程，FIFO/socket/link→FIFO 的 read/write/read_write/write_read 全部即时 `null`/err=12，节点不变；目录同样；普通/硬链接正常。静态特殊节点不阻塞，但不证明可安全打开。[已验证]
4. **竞争替换**：FIFO⇄普通文件交替替换时 `FileAccess.open(READ)` **3/3 永久阻塞**（30s 超时 killpg，栈在 fopen/open）；普通⇄普通对照 200,000/200,000 成功。TOCTOU 可被绕过，主线程阻塞不可取消。[已验证]
5. **硬链接/rename**：无 nlink API；WRITE/WRITE_READ 打开硬链接名写穿外部 inode；rename 到 FIFO/socket/悬空链接目标静默替换（err 0），纯 GDScript 无原子 no-replace。[已验证]
6. **链接/父目录/pending/lock/OS.stat**：`is_link` 对文件/目录/悬空/指向 FIFO/socket 链接 true，对父目录链接子路径 false；`writer.lock`=FIFO 时 make_dir 32；pending=FIRO 仅推断（未直接 open）；`OS.execute("stat")` 可给类型+nlink 但 7–10ms 子进程、平台语法不同、同样 TOCTOU，只作诊断/兜底。[已验证/推断]
7. **U2 选项**：A 设置仅会话有效；B1 纯 GDScript 间接判定（TOCTOU 已复现，不满足 §7.3-2 字面）；B2 OS.stat（不推荐）；B3 原生 GDExtension（严格满足但多天/依赖/发布链）；C 移除设置持久化。**建议 A**。[已验证]
8. **现有 save layer**：`world_store.gd:350-352/390`、`blueprint_store.gd:233-234/612/627` 的 `file_exists` 判缺＋rename 对 FIFO/socket target 会静默替换；需另立 FT-07/FT-02 补丁（静态用目录成员判缺＋异常即只读；竞争残余另定 B3/合同接受）。[已验证·读源/推断]

## 三、接受范围

- **接受**：S0 作为技术探针交付（方法/证据/177 SHA/58 调用/3 阻塞栈/默认根 canary）；“脚本层无类型 API、静态特殊节点可保守拒绝、竞争可永久阻塞、硬链接写穿、rename 覆盖、OS.stat 只作兜底”的结论；U2=A 的建议方向（待用户裁定）。
- **不接受为已完成/不放行**：设置持久化、V10-07、§7.3 持久化条款；B1/B2/B3/C 的任何实施；save layer 已修；M2/FT-10 完成。S0 是探针，不是产品实现。

## 四、P1／P2／P3

**P1：0（S0 范围）。**

**P2（跟踪/裁定，不阻塞 S0）：**
1. **save layer 静态 FIFO/socket 替换**：`world_store`/`blueprint_store` 的 `file_exists` 判缺＋rename 会静默替换 target；另立 FT-07/FT-02 补丁；对 save layer 的绝对“不删除异常节点”验收可升 P1。
2. **B1 不满足 §7.3-2 字面**：TOCTOU 已复现、依赖未文档化、设备/Windows/导出未证；若选 B1 须改合同接受残余并补证，不能直接实现并声称合规。
3. **A 的范围/测试**：A 必须“不读不写设置文件”，加运行前后 save root/default root 无 settings 文件/无 settings 路径 open 的断言；V10-07/§7.3 留 FT-11；用户确认 M2 是否保留会话设置 UI。
4. **B 方案证据缺口**：设备节点、Windows 命名管道/保留名/reparse、导出模板、pending 直接 open、owner.json、symlink→普通/悬空 WRITE、READ_WRITE 后 store、socket/device 竞争、OS.stat 失败/沙箱；任一 B 前补齐；A 不受影响。
5. **现有 `_link` fail-open 边角**：`is_link` 在 lstat 失败时返回 false，路径级失败会被当“不是链接”；save-layer 补丁应把无法确认的路径当只读，并加权限错误测试。[推断]

**P3（记录）：**
1. 报告表两处注记需收紧（`adir` get_size=-1 的 stderr/error 0；FIFO mtime 0 是 get_modified_time 而非 access ERROR）。
2. 报告称 `dir_access_unix.cpp` 未读；PM 已读并确认 `file_exists/is_link/rename/create_link` 源，建议补源 SHA。
3. B1 的 0.5–1 天是乐观估计；进入 FT-11 应按“类型预检＋逐段链接＋目录成员判缺＋回归探针＋跨平台补证”拆分。
4. rename 到“看似不存在”目标与 hardlink 目标混写；hardlink `FA.file_exists=true`，触发条件不同。
5. B1 的 lock 检查应含 `writer.lock/owner.json`，并说明 owner.json 硬链接写穿风险。
6. 目录成员判定能消静态 FIFO/socket，不能消“列目录→rename”竞争；不得说成完整 no-replace。
7. 本复核为统筹＋PM（DeepSeek）；未另起 Codex/第三方盲审；发布前仍需独立复核/权利审查。

## 五、用户决策（U2）

请用户选择：
- **A（推荐）**：M2 设置仅本会话有效，明确“仅本次有效，未保存”，不读不写设置文件；V10-07/§7.3 持久化留 FT-11；保留会话设置 UI/预览（是否保留由用户确认）。
- **B1**：纯 GDScript 间接判定；需合同修订接受 TOCTOU 残余＋设备/Windows/导出等补证。
- **B2**：OS.stat 兜底；不推荐。
- **B3**：原生 GDExtension；严格满足但新依赖/多天/签名/跨 OS，另立预算/任务。
- **C**：M2 移除设置持久化；是否保留会话 UI 需写明。

另请确认：是否现在另立 **save layer 补丁**（`world_store`/`blueprint_store` 的 FIFO/socket target replace）；不影响 S0 首验，但不能被“已发现”替代为“已修复”。

## 六、下一步

1. 用户裁 U2；若 A，立 **S 设置会话 UI 片**（不写盘、不读设置文件、运行前后无 settings 文件断言），补 H12/H13 settings 锚；若 B1/B3/C，按对应范围/合同/预算。
2. **FT-07/FT-02 save layer 补丁**另立；静态目录成员判缺＋异常只读，竞争残余另定。
3. 12 档＋首次玩家；T2 P3 test-only；FT-06 `progress.gd` 复核/独立复核；不关闭 FT-10/M2。

本记录为 S0 技术探针统筹复核，不是设置持久化/产品验收；文件自身 SHA256 由交接记录定位。
