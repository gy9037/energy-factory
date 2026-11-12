# UI-REMAINDER S3 统筹终验（限定）

2026-10-27（Asia/Shanghai）。**结论：接受 UI-REMAINDER S3 限定收口。** 设置 SessionNote、教程八步四态/复看/已读/结果、帮助 SeenState/14 主题、通知/成就/教程混合类型与历史空态均通过 Codex 非作者首验；P1=0、P2=0。**不表示 S4、46 件全部候选落点、全 108 页视觉、Windows/物理 DPI/性能或 FT-10/M2 通过。**

## 一、身份与固定件

| 项 | 值 |
| --- | --- |
| 分支 | `feature/ui-remainder-integration` |
| 候选 | `bf808028f1a4b19c54b0e152195282f888796832`，父 `b166f655`；tracked clean |
| 新 run | `P/docs/verification/evidence/ui-remainder/run-20261026T185201Z-s3` |
| S3 专项 | 1,781/0 |
| S2 回归 | 2,521/0 |
| suite-final | **28,600/0**；test ERROR=0；import 每组 2 known 单列 |
| affected-02 | 8,557/0 |
| 有效负控 | pending 18、未读 99、混合图 6、保存错勾 6；exit1/ERROR0；无效负控 17,808 资源 ERROR 保留且未进 final |
| 截图 | 266 PNG（S3 48＋S2 130＋矩阵 88）；机械非空，视觉为 PM 抽样 |
| 封存 | 23,128/23,128，SHA256SUMS `581a3e4ff00047de6c371ee6524d55b83aa290c1cbf1efcea17422f39dba0e44` |
| 保护 | 普通 1,631/1,631、旧证据 291,195/291,195 0 改；旧 S1/S2/fix 失败保留 |
| PM 首验 | `research/2026-10-27-UI-REMAINDER-S3-pm-review.md` 22,778B/SHA `9a6065b5…5bc0`，**pass（仅 S3 本次候选）**；实看 21 张图 |

## 二、统筹独立抽核

1. **设置**：SessionNote 只接 settings 图；NOTE/选中/尺度/主题/恢复默认/关闭不变；100/125/150 仍明确“仅本次有效，未保存”；无 settings 文件读写新路径。[已验证·PM]
2. **教程**：八步优先级 completed→skipped→recommended→pending；`ok=false` 清图；复看/相关帮助已读/Result info；待保存、TUT-08 导览已阅保留；首轮 1280@150 定位失败已用局部 separation=0 修复，六定位可见。[已验证·PM]
3. **帮助**：SeenState 未读 help/已读 check，进度不可用清图；14 主题、标记已读、焦点/锚点/按钮不变；H03 正文首轮超宽已撤冗余 TopicTitle 图修复。[已验证·PM]
4. **通知/历史**：achievement/tutorial 两装饰独立按 `completion_shown` 数组显示；混合批次两图并存、全文不拆；History 仅按 `saved_history` 两数组同时空用 empty，否则 notifications；知晓只关当前 toast。[已验证·PM]
5. **契约**：FOCUS_NONE/焦点/模态/Esc、动态文字、SaveState 成功勾契约不变；经济/五 JSON/schema/model/session/save/B04/旧证据 0 diff。[已验证·PM]
6. **运行/封存**：12 job 28,600/0、exit0、无 timeout/SCRIPT ERROR；普通 ERROR 门 test=0/import 2 known；23,128 seal 独立重算；保护/旧证据 0 改；旧失败/无效负控保留。ft07ui 19,479 归一化唯一断言 3,499/3,499。[已验证·PM]

## 三、接受范围

- **接受**：S3 设置 SessionNote 图标；教程四态/复看/已读/结果；帮助 SeenState/14 主题；通知/成就/教程混合图标；历史 notifications/empty；上述 S3 run/负控/seal/保护/旧失败保全。
- **不接受为已完成/不覆盖**：S4 全 108 页/12 槽视觉、46 件全部候选落点、真实持久后通知全链、Windows/物理 DPI/跨字体/长文字/性能/24h/首次玩家/无障碍/发行权利；FT-10/M2；用户当前 SHA 批准与合并。

## 四、P1／P2／P3

**P1：0（S3 范围）。**
**P2：0。**

**P3（记录，不阻断）：**
1. 保存负控工具以 exit1/任意失败/ERROR0 判 killed，未强制目标断言匹配；本轮六条实际为 halted 错误勾，建议下次维护加目标匹配，不需重跑。
2. 四个有效负控各 1,685 检查、headless 无截图，不能与有截图 S3 1781 等同；首个无效负控 17,808 资源 ERROR 保留，killed=false。
3. 显示夹具不等同真实保存/持久通知链；原 notify137/S2 regression 补充。
4. 目视为 21 张抽样，不覆盖全 266/108 页；H03 专门图未亲看，结论来自代码/几何。
5. import 每条 2 条 known `formal_main.tscn`；symlink 身份、Windows/DPI/性能未验。

## 五、下一步

1. **S4**：从 `bf808028` 起新执行会话（S3 执行者 ctx 重已停）；全 12 槽/至少 108 页覆盖、真实截图/目视、负控、全量回归、报告/交接/封存；3h/1.5h。
2. S4 后仍需用户当前 SHA 批准/合并；不 push/merge；不关闭 FT-10/M2。
3. 46 件全部候选落点与真实持久通知/设置持久化等不在本 S3 接受范围。

本记录为 S3 限定终验；Codex PM 做非作者技术/视觉首验，统筹未参与执行，不冒充第三方盲审。文件自身 SHA256 由交接/任务记录定位。
