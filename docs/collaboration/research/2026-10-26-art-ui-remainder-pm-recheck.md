# ART-UI-REMAINDER P2-01 非作者 PM 定点复验

日期：2026-10-26（Asia/Singapore）。**结论：pass。** P2-01 的保存成功图标消费约束、状态对照及关联 P3 已达到本次复验退出条件。可以提交 OpenCode 统筹终验；本报告不关闭任务、不代替终验，也不表示产品接入已完成。

复验者为 Codex PM，曾分派任务并提出首验意见，未参与素材制作或此次返修；这是非作者复验，不冒称盲审。主要执行者仍为 OpenCode / `concertcalendar/gpt-6-astra`，session `ses_e88eca664ffeSarT5GvRd7EYPH`。PM 没有代改契约、素材或产品后再自验。

R = `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle`；D = `R/research/art-ui-remainder-20261024/`；P = `R/product/energy-factory-art-p2-r2/`。下文交付路径相对 D，消费者路径相对 P。

依据用户本轮指令，只核 P2-01 和 P3-01/P3-02 关联变化，未重审整批。已读 HANDOFF 顶部 P2 段、verification.save_semantics、新截图/DOM、save-states.html、mapping/manifest、相关 build 源码、inventory 及原消费者保存分支。仅新增本报告；未改任务、产品、素材、交付记录、旧首验报告或封存，未运行 Godot/生成脚本，未发外部消息，无 commit/PR。

## P1/P2/P3 复验结论

| 编号 | 结论 | 本轮依据 |
|---|---|---|
| P1-01 旧空白图 | 维持首验“已修复”，不重新目视整组 | `evidence/p1-r1/` 的 60 个原封存文件逐项 SHA 未变；旧 18 张父页面 PNG 也未变，其中被撤回的 14 张只保留为历史/负控，不重用为通过证据 |
| P2-01 保存成功语义 | **通过，定点问题收口** | 成功条件明确到既有代码分支；非成功分支禁止 save/check；四张新图的六行状态均经本次亲自目视及 DOM/像素复算 |
| P3-01 HEAD 快照说明 | **实质收口** | inventory 明确区分盘点时 30b63068… 与最终交付 inputs 的 11451350…+逐文件 SHA；历史 dirty 不再作为当前事实 |
| P3-02 左右代表对照 | **通过，收口** | 新 HTML 和两档截图都改为“抽取部件的子集对照”，明确不证明完整顶栏字段/布局；不再声称两侧完整同字段/顺序 |

没有新增 P1/P2 阻断项。P3-01 引用前次 PM “当前 tracked clean”的措辞应限定为前次初始采样，前次收尾曾观察到 FT10 测试文件并发变更；本报告保留该时间边界。它不影响最终消费者基线的明确性，不据此再退回一轮。

## P2-01：约束与实际消费者一致

**已验证。** 总 manifest 的 `efui-icon-save` 状态由 `normal` 改为 `saved_success`，消费者仅保留 `src/formal/formal_main.gd`，增加 `consumption_contract`。B0/all 两份批次清单中的该条目与总清单完全一致。总 manifest 中只有此条目的 states、consumer_paths、notes、consumption_contract 四项改变，其余 45 个条目未变。

`mapping.md` 的“SaveState 保存图标强制语义契约”、manifest、`build.py:17` 起的 SAVE_CONTRACT/save_metadata 一致规定：

```text
session.state == "ready"
AND session.tick_job().is_empty()
AND session.queued() == 0
```

只有上述条件允许带勾软盘。重新只读核对 `P/src/formal/formal_main.gd:908` 的 `_refresh_save()`：此条件确实落在 916 行已有“已保存”分支；该分支 q>0 仍会带“已保存”文字，修订契约明确对这种排队情况使用 clock，不能按 ready 或字符串包含“已保存”粗略决定成功。这是合理的保守限制，没有引入新业务状态。

| 状态/条件 | 契约图标 | 新预览实际结果 |
|---|---|---|
| ready、无 job、q=0 | efui-icon-save | 第一行带勾软盘，独立“已保存 · 第 {seq} 代{root_tag}”文字 |
| halted | efui-icon-error | 红色八角 X + 保存故障；无成功勾 |
| readonly | efui-icon-lock | 锁 + 只读；无成功勾 |
| ready、有 job | efui-icon-clock | 时钟 + job_text/操作将排队；无成功勾 |
| ready、无 job、q>0 | efui-icon-clock | 时钟；即使文字含“已保存”，仍不显示成功勾 |
| recovering | efui-icon-clock | 时钟 + 离线补算 done/total；无成功勾 |
| bankrupt / 其他 | warning / 不显示图标 | 契约已明确，本轮六行图未展示这两项，不额外宣称视觉或运行通过 |

mapping 还明确禁止沿用上一帧成功图标，要求原 `top_save.text`、代次、root_tag、队列及补算数据保持原生动态文字。错误/锁/时钟/警告均为包内已有素材，没有新造业务符号或新增素材。

**动态文字的验证边界：** 四份 DOM 的六行文字全部是独立 `span.save-text`，实际图片引用是 SVG，图内没有新增文字。花括号占位在页面中明确说明为模板，不冒充实际存档数值；产品保存函数的文件 SHA 未变。已验证的是“文字独立及接入时保留原文”的契约，不是已经接线的动态游戏 UI。预览未穷举有 job 且 q>0、recovering 追加 job_text 等所有文本组合；这些仍须接入时沿原函数验证，不能用样例模板替换原函数输出。

## 实际目视与 4/4 机械复算

本次亲自打开并查看以下 **4 张新图**，没有用执行者 PASS 代替视觉判断：

- `evidence/p2-save/save-states-100.png`
- `evidence/p2-save/save-states-150.png`
- `evidence/p2-save/representative-100.png`
- `evidence/p2-save/representative-150.png`

四张均为 1800×2600，所记浏览器 viewport 为 1800×2513。四类成功/故障/只读/处理中均实际出现，其中处理中展开为 job、排队、补算三行，总计六行。100% 和 150% 中的图形、标签和条件可读，六行均完整进入画面，未见中文缺字、遮挡或裁切。只有成功行显示带勾软盘；代表页资源栏另一个带勾软盘也已明确标注“已保存成功（无job/排队）”。底部留白属于大画布剩余区域，不是空白目标图。

新代表图左侧仍有“研究…”按钮而右侧未列，这是首验允许的另一种修复路径：现在明确展示部件子集，不再承诺完整一一对照。两侧的五项资源示意、缩放选项和会话限制文字可以用于部件比较；本次没有把它升级为完整顶栏验收。

独立只读核算使用 `/private/tmp/art-ui-pm-recheck-20261026.py`，未运行会回写交付的 verify.py。实际结果：

- `verification.json.save_semantics` 的 cases=4、passed=4 与 `evidence/p2-save/results.json` 四案一致；4 案均记录 exit=0、PASS。
- 逐案读取实际 `*-dom.html` 的 `save-result`，核对 viewport 和六行状态/图标/文字/矩形/可见/加载数据与 results 一致；同时解析 HTML 行中真实 img src 与独立 span，未只信 data-icon 标签。
- 24/24 行的真实图像引用依次是 save、error、lock、clock、clock、clock，状态顺序一致，文字非空且与记录一致。所有行在记录 viewport 内、visible/loaded/textIsSeparate 均为 true。
- 独立重算四张全图和 24 个行矩形，共 28 组像素统计，unique colors、最大通道标准差、非主色比例与记录逐项一致，全部达到原拒空阈值（32 / 3 / 1%）。4 张 PNG SHA 全匹配。

本次没有另起 Chrome 重跑，exit=0/loaded/visible 是原 Chrome DOM/结果记录，经交叉核对；本次新增的是独立读取、像素复算和图像目视。四个用例是“两页面×两缩放”，不是只有四条状态，也不是产品运行时四种状态的实际触发测试。

## 素材与封存保全

**已验证。** 92 个 SVG/PNG 的实际 SHA 同时匹配：当前 manifest、P2 前 manifest、P1 的 247 项旧 SHA 清单、`evidence/p1-before-assets.json`。素材文件集合仍恰好 92 个；没有通过替换同名文件改变图案。

新 `SHA256SUMS` **273/273** 全匹配，按原排除规则核实际文件集合也无遗漏。P1 封存清单保存在 `evidence/p2-save/pre-fix/SHA256SUMS`，其自身 SHA 仍为首验记录的 `75fbcfaef15e66dcc464bb2b58e75048e09f85d8cd895540c9a735ae58f7afdb`，247 项内容记录未变。P1 之前的旧封存 `evidence/p1-r1/pre-fix-SHA256SUMS` 也保留未变。

`evidence/p2-save/pre-fix/` 内另外九份备份（HANDOFF、inventory、mapping、manifest、verification、index、representative、B0/all manifest）全部与旧 247 项清单对应 SHA 相符。P1 目录内 60 文件、旧 18 张父页面 PNG 保持原字节。旧封存清单保留不等于当前目录仍应对旧清单全部通过：此次允许变更的契约、说明及源码以新 273 项清单为准，不把旧清单静默重算为新版本。

P3-01 已把盘点 HEAD 与最终输入基线明确分开。本次观察到 P/HEAD 后续推进到 `44be722b5d49c08b3fac9e271554699a90cf4228`（16:33:59，FT10 热簇截图测试提交），该提交仅涉及 `tests/formal/ft10_art_runner.gd`。14 个消费者仍逐项匹配 inputs 的 SHA。当前 tracked status 为空。后续 HEAD 变化不回写或否定 inputs 的历史交付快照，亦不把整个产品历史归因于本次美术作者。

## 范围与交接

本轮没有重审前次 22 图、46 件整体风格或旧负控；P1 的有效首验结论通过固定 SHA 继承。Godot 导入、真实图标切换及旧图标清除、状态迁移、九宫格、真实 100/125/150% 小窗口、Windows/性能等仍未验。前次首验的其他限制继续有效。

协作结果：原作者完成定点修复并保留证据，非作者 PM 已核退出条件，没有代做关键交付。下一步由 OpenCode 统筹复核终验；产品接入仍另行验证。本次为复验结果通知，无需用户重新确认既有状态语义。任务是否关闭由终验流程记录，本报告不自行修改状态。

## 证据路径与 SHA-256

以下均相对 D；前次首验报告路径为 `R/research/2026-10-26-art-ui-remainder-pm-review.md`，SHA 为 `53abc575e8528d87f132fd5f9a3d35afb891e8079863fd34e1da7e792f63714d`，未改写。

| 新截图/对应 Chrome DOM | SHA-256 |
|---|---|
| `evidence/p2-save/save-states-100.png` | `258298aa2819754f74d74676e8c306249b849b98625d646d8b7ae4697da1e8ad` |
| `evidence/p2-save/save-states-100-dom.html` | `571f69d7b7d983ade050be7b506b238ea0bb9844b87b5c3f88a17225c6206fa7` |
| `evidence/p2-save/save-states-150.png` | `004e2710f52a614128b7845d58416ea0b28bbb901ca1e5a88bb5437d4d877946` |
| `evidence/p2-save/save-states-150-dom.html` | `8045e29794d9acd664b921ba05c5a96f7597623f3258aade91a8b7c0f4bca2cc` |
| `evidence/p2-save/representative-100.png` | `4d3156f776ac3b1f89595665243cfe4251aaea863078faebb4377d33a7f6e427` |
| `evidence/p2-save/representative-100-dom.html` | `4f8065183451f36acb9ef57ab3e73b4d4446a8cb632b42f6ca0377f328dee1a9` |
| `evidence/p2-save/representative-150.png` | `7ef7a947440bf444e2782690bf8272976645fe74176af5fd02813cd156cd91ea` |
| `evidence/p2-save/representative-150-dom.html` | `6ce90eecff11f3536280f1fa5635d3a5956bfe92e485035aa3099579f90ea77a` |

| 契约、验证与封存记录 | SHA-256 |
|---|---|
| `HANDOFF.md` | `f7818a1fbc59f82f5ea4610f2ddaf3389cf245f254552661105bc0fdd9f4d405` |
| `verification.json` | `7c80bb7e1c0147110c95c147df607f621172ff3e14937a5f6204fbf05ebb3bc4` |
| `inventory.md` | `f3769824ea08470e8c887b28f5871c9d20568062dc803849381a0adabcd01d00` |
| `mapping.md` | `c10cbe3a7097cf48bc8e69744cd978947ff6af462ea1b45c0c541cd01f26b27b` |
| `manifest.json` | `67b7aec5e398048d1a014fdd5be9a0d90130d472d2ceeb6744e8ca616bd51835` |
| `save-states.html` | `018588759aafb6f8986bb1222f46eccbdfcf10a718f42da6a0b6b0ce8d899411` |
| `representative.html` | `459748edf000cf890d3c469bc808706a7ecbc672072e3f457c8a5d60f0b88071` |
| `build.py` | `855c09b3c651577c2589b1d0ff7c9e16dda4fe5df5289ccfa4a1efeecb5627a9` |
| `verify.py` | `1f3dfb93c4cf267504e997e5b24f0fbd7144a187af7c12e9e15e23eb50e182df` |
| `inputs.json` | `dde49f4783e16c3e44e49ed6b0c6c7d2a7b87e7ba5f451e03f613f54355dee01` |
| `SHA256SUMS` | `4fb5d9455609fcc79c82cb2183e27277722ad6e065c383c5bcc0e94d02b4e5a5` |
| `evidence/p2-save/results.json` | `f32ab42dcf29d47c1040d1fcfab3ca876a3c8a249215eb62ee3e94e00230746d` |
| `evidence/p2-save/pre-fix/SHA256SUMS` | `75fbcfaef15e66dcc464bb2b58e75048e09f85d8cd895540c9a735ae58f7afdb` |
| `evidence/p2-save/pre-fix/manifest.json` | `bf1ab3a8f2ff56196a8243d501fb381d0d3d73263ad9fef60ae65000f76eaa60` |
| `evidence/p1-r1/pre-fix-SHA256SUMS` | `bc98bbc0e0e867799d8551a6746a40f0032ec0b6cb2f1d1a9e3e6b18cff47be2` |
| `evidence/p1-before-assets.json` | `370377d301469ca290943c52704f095c10872ccce8c94becfb44284377b6464e` |
| `batches/B0-manifest.json` | `eb8fccb581d280681276e66e1412ba9b02a2e003df121318f675d9da23c1568b` |
| `batches/all-manifest.json` | `c9b49a8e36d5834965296a59ac97745418e97dcbe8d8cad0e7ba8da5321f03d3` |

实际只读消费者 `P/src/formal/formal_main.gd` SHA-256：`7d6956bb9e82f7725a7b74f1e650a00b615d13e990fb37610313d9840fcba702`。

独立核算脚本（临时文件，非交付产物）SHA-256：`56ba2cfc4a34751f015e1cbaa1ab7e25e10f25dac1499bd9f080f81e6040d486`。

收尾复核时间：2026-10-26T08:41:05+00:00。本次读取期间 273 个封存文件、上述独立封存清单及 14 个消费者均未变化。仅本报告作为新增研究记录；没有对产品、素材或旧封存写入。
