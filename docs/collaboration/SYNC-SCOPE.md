# 同步范围、溯源与路径

## 用户最新范围决定（2026-11-12，覆盖下方原打包计划）
用户要求非必要内容不上传 GitHub，协作资料齐备即可准备飞书协作。实际远端已含产品快照、设计稿、决定、任务、执行/审查报告与逐页结论；全量产品截图、before 图、套件证据和补充运行日志尚未上传完成，已主动终止续传。其余内容保留本地，只在具体复验确实需要时补充关键图片。

下方“已包含”描述本地完整打包内容，不代表 GitHub 已收到全部内容；manifest/checksum 仍为本地包的溯源记录。远端现有资料足以开始需求/任务梳理和代码协作，无法凭未上传的图像宣称完成视觉终验。本次不继续推送包含全量证据的本地6b44492，也不合并main或发布。

## 分支与来源
本次分支 `handoff/2026-11-12-agent-collaboration` 从远端 main `7e1c46badeff9d73c5ca3bcc542fa937bcecdf3d` 建立协作快照，产品取自本地 `feature/ui-r9g14-batch10-design` 的固定提交 `a465e3821f379bdcde70cd33309fad60231fdbd9`。
这是一份有明确来源的内容快照，没有搬运约 6.4 GiB 的本地 Git 对象历史。原始提交图仍在原工作区；`source-commits.txt` 保存提交索引，`batch10.patch` 保存第九批到第十批源码/测试差异。快照 SHA 与原始 SHA 不同，不能混称。

## 已包含
- 固定提交的产品源码、测试、场景、content、资源、字体及许可、规范与设计/技术文档。
- 中文 R3 / income 补充、英文稿、startup 稿、设计 authoring 数据、R9d8 batch 01–12 修订及决定记录。
- 第十批完整 1,147 张截图、261 张变化图的 before 图、复验者引用的产品图；首轮失败和第二轮通过的 suite 记录。
- R9g14 最近任务、交付报告、逐页复验、统筹核对、停做 E2 diff；历史入口另存 `history/`。
- `snapshot-manifest.json` 记录复制文件的来源与 SHA256；整理中修改的入口有独立说明，最终文件校验见 `SHA256SUMS`。

## 本地保留 / 未随包上传
- 原版研究仓库/存档/部署配置，凭据、用户运行档，工具安装包、导出游戏安装包。
- Claude 原始会话流、完整进程列表、自动付费调用启动脚本；会话身份与中断信息保留在任务/报告。
- 全部旧套件缓存与历史截图、失败旧地貌 v1/v2、旧 pages/pages-r2、重复的 171–482 MB 内嵌 HTML。
- terrain v3 的研究生产 PNG 不重复打包，已消费资源在产品 `assets/formal/`；研究目录保留规格与溯源。部分历史链接因此仅供本地追查。
- 超大 JSON 见 manifest 的 `excluded_oversize`；当前第十批 ft07ui 结果另以 `.json.gz` 保留原字节。

## 旧路径换算
| 历史写法 | 本仓库位置 |
|---|---|
| `P/…` 或 `product/energy-factory-art-p2-r2/…` | 仓库根 `/…` |
| `R/research/…` | `docs/collaboration/research/…` |
| `R/tasks/…`、`R/decisions/…` | `docs/collaboration/tasks/…`、`docs/collaboration/decisions/…` |
| `/Users/…/reactor-idle/…` | 去掉研究根前缀，再用上表 |

原报告与 JSON 路径保持原样以保留原始 hash，可用 `python3 docs/collaboration/resolve_path.py '<旧路径>'` 输出当前路径。找不到的历史证据明确报告缺失，不补造。旧 `aggregate.py` 依赖未上传的原始会话流，不能直接在本包重跑作验收；使用逐组 page/row/summary 作为接手资料。

## 本次授权
用户 2026-11-12 指示“把这个项目的资料整理下，然后同步 github，我找其他 Agent 进行协作处理”，并要求继续。此次允许提交/推送协作分支，覆盖此前该范围内的“无 push”限制；未授权合并 main、公开发布、扩大开发范围或关闭验收门槛。
