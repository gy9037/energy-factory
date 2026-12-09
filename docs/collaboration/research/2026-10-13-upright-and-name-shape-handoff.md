# 竖直三样 v004 ＋ 图名10款概念交接

2026-10-13，Codex PM（研究绘图执行例外）。两批均实际交付，作者自查完成，**review／交统筹核完整性并呈用户**。用户已确认竖直楼体方向；具体10款图名/造型和三样v004不填用户逐图确认。作者不担任本次独立验收。

## 1. 用户预览入口

- **优先：图名对应10款**：[总联系表](RI-P5-formal-art-draft/2026-10-13-name-shape-concepts-v001/sheets/2026-10-13-name-shape-contact-day.png)、[发电6款细看](RI-P5-formal-art-draft/2026-10-13-name-shape-concepts-v001/sheets/2026-10-13-generation-six-detail-day.png)。六款发电风2/光伏2/煤2，其他四类各1；真正重画外形，不用旧圆罐换风机名。
- **先前任务已完成：竖直三样**：[旧新对比](RI-P5-formal-art-draft/2026-10-13-fa1-samples-v004/sheets/2026-10-13-fa1-v003-v004-comparison-day.png)、[白天总览](RI-P5-formal-art-draft/2026-10-13-fa1-samples-v004/sheets/2026-10-13-fa1-overview-day.png)。只取消高度横移，保留原高度/锚/配色/影；昼夜/尺寸表齐全。

每张PNG都有同名可编辑SVG；各款独立源在对应`sources/`。PNG为实际rsvg渲染，非游戏截图。

## 2. 绝对保存路径与固定文件

v004根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-13-fa1-samples-v004/`。

- 3逻辑建筑，6全细节SVG＋6菜单LOD SVG；173项payload、175总文件（含manifest/SUMS）。50 SVG/92 PNG/24 JSON/4 Markdown/3 Python，payload 1,454,952B。
- manifest SHA256 `a5ea650df2de72797b2dc62805d2cc9ecdd50518b4eebd65a236830bb95dd633`；SUMS SHA256 `00b1ddc09b840838c8fa11ea863fef02e91320b0013e4738b73a658454d971eb`。
- 75静态/渲染检查＋180旧新不变量＋127交付核对，分别0失败；46次实际渲染、实际目视8张。所有path y、材质非x属性、shadow组XML、几何锚/视框/占格与旧版一致；高塔顶/环带x轴归正。透明/真实菜单大小另检，sips独立抽查1440×1090对比与32×32菜单图。
- 资源条目、源hash、派生PNG、局部契约、受控3表达式编辑、过程源码、目视与边界在包内自包含记录。基本/散热32px剪影仍近（约0.241–0.245），不以机器距离冒充玩家通过。

10概念根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/RI-P5-formal-art-draft/2026-10-13-name-shape-concepts-v001/`。

- 10逻辑概念，10独立SVG＋10透明4倍PNG，2张联系表PNG及同名SVG；36项payload、38总文件。12 SVG/12 PNG/6 JSON/4 Markdown/2 Python，payload 801,063B。
- manifest SHA256 `1b46554b16401713d9645050664fe52cd85e73b3fd59abdd29e8d36d291538bb`；SUMS SHA256 `6d91a977f3107044470ef646c760a5adf2b7f68fc34496e1b3fbba0728485dd3`。
- 43静态/渲染检查＋64交付核对，分别0失败；12实际渲染、目视4张。独立文件读取抽查全部10源/PNG hash、源title图名、总表10标题各一次、null生产字段；sips抽查1680×1040联系表/1200×1120大图。
- `name-shape-map.json`绑定名字/稳定研究ID/源/hash；300×280只概念视框，不是正式契约。只白天，未产其他8款、夜版或四向；不进FA正式资源流程。

## 3. 实际调用及冻结证据

项目根先实际执行：`python3 research/FA-production-tools/fa1_upright_v004.py --output research/RI-P5-formal-art-draft/2026-10-13-fa1-samples-v004`；后执行`python3 research/FA-production-tools/name_shape_concepts_v001.py`。两进程最终exit0，过程argv/renderer/结果分别在包内`checks/execution-record.json`与render日志。脚本从不可变v003归档读源，只在新研究区写图；通用生产守卫与旧生成器未改。

作者Codex PM，实际model/provider/session工具未提供，unknown。shell工具进程ID不作为模型会话。既有rsvg-convert2.60.0＋Python标准库，未安装/采购/下载字体；没有调用Godot或产品。无commit、PR、push、merge。

前后校验：旧v003168文件、光影研究稿21文件、B80文件hash与集合相同；v004在第二批结束后全部173payload＋manifest/SUMS再次核一致。P5 HEAD `b7e291d04d3ae77222f31215054ecec961d144f8`和git status相同（原有3条untracked保留，未碰）；Windows-concentrated.zip138,327,757B、SHA256 `8eeb5e9489eb13029588851accc572aacbab05951be2da4cb2155ff42b687036`未改。根不是git仓库不记游戏失败。冻结检查已存各包delivery-audit，临时起始快照不作为唯一交付证据。

## 4. 结果/未验/下一步

**已验证：**两批实际文件和自查范围；三样严格隔离投影变化；10概念图名源绑定和无裁切。**已确认：**楼体竖直方向（统筹转用户）。**设计建议：**以小/大型区分三种发电，各类代表体现直观器件；菜单后续优先48px附名字。**未验：**用户逐图图名采纳、首次玩家识别、正式占格/朝向/大小、其他8款、真实导入/状态/遮挡、动态光影与发布权利。

统筹核本交付完整性后呈用户：请用户只判断图名/形态对应是否成立，指出需换名/改形的项，避免再让他确认已选竖直方向。记录逐项选择后再安排18款及正式契约/资产；不依据图自动新增煤供应、天气、现实日夜产出或水域改造。P5产品/Windows验收任务未改。本轮产品结果为可看图与可追溯草案；协作结果为授权/作者自查/统筹核对/用户决策边界分别记录，没有把自产自查写作独立验收。
