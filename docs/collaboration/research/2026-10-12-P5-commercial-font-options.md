# P5商用字体筛选备忘

日期2026-10-12；Codex PM，交统筹摘要呈用户。只读项目与官方网页/许可文本，不采购、不下载字体文件、不改product。模型/session实际标识工具未提供，未知。

## 可直接呈用户的结论

建议P5主界面采用**思源黑体简中、未修改的静态Regular＋Medium或Bold**；Noto Sans CJK SC是同体系备选，二选一，不同时打包。两者当前官方字体许可均为SIL OFL 1.1，允许商业游戏随包分发、零许可费，附字体版权与许可文件即可，无需另购“商用授权”。先不裁剪字库，避免额外命名与漏字工作。

系统字体可支持近期Mac验证，但字宽/字形依设备而变，不能保证Windows一致。霞鹜文楷是可商用备选，建议只考虑说明/辅助文字，不作为工业经营界面和高频数值的首选。以上适配性为PM设计判断，未做字体实际渲染比较。

## 1. 现状核查

**本地已核**：product/energy-factory未发现ttf/otf/woff/woff2字体文件；project.godot、src/*.gd和场景未见显式字体资源/回退覆盖，只有部分字号设置。docs/verification/P4-resources.md:5仅登记默认字体/控件与Godot4.7.2依赖，没有逐字体许可/字库记录。历史Mac图能显示相关中文，不能证明所有符号或Windows覆盖。

官方Godot当前stable文档说明：无覆盖时默认Open Sans SemiBold，中文可走系统字体fallback；运行时SystemFont不装入PCK，但不同平台字度量会不同。**本项目实际4.7.2二进制内字体与fallback尚未运行枚举，不能仅用stable文档断言实际嵌入版本/许可已核完。**默认路线可以满足部分已观察中文，但跨OS/全部字符缺字风险仍在。[Godot字体说明](https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html)

## 2. 四个候选

|候选与官方来源|许可/商用/再分发/费用|覆盖及P5适配（未实测部分明确保留）|体积/性能与落地成本|
|---|---|---|---|
|**思源黑体 Source Han Sans CN/SC** [官方仓库](https://github.com/adobe-fonts/source-han-sans)、[许可](https://github.com/adobe-fonts/source-han-sans/blob/release/LICENSE.txt)|当前OFL1.1；允许商用、嵌入及随游戏再分发；0许可费；保留版权+OFL。保留字体名Source限制适用于修改版本，未改官方原文件无需改名|选简中地区字形而非JP/TC。官方CN说明包含通用规范汉字8105字；中文、拉丁数字和常用标点适于中性工业UI。具体✓△→℃/特殊货币/用户输入仍须字符集核验。[官方CN说明](https://fonts.adobe.com/fonts/source-han-sans-simplified-chinese)|优先1–2静态字重，不打包全CJK合集。官方2.005R“简中语言OTF字重合集”约90.8MB，**不是单字重或最终PCK大小**；单份CN最终选择大小未核。落地低至中：字体资源+Theme+版权文件+布局复查。[发行页](https://github.com/adobe-fonts/source-han-sans/releases)|
|**Noto Sans CJK SC** [官方项目](https://github.com/notofonts/noto-cjk/tree/main/Sans)、[许可](https://github.com/notofonts/noto-cjk/blob/main/Sans/LICENSE)|OFL1.1；商用/游戏嵌入/再分发允许，0费；随包版权+许可，修改/名称限制按所选发行原文核定|与思源黑为相近CJK体系，选SC保证简中地区字形。适合数字/中文混排；不保证全部Unicode/emoji。作为思源备选，非需要两套互相fallback的理由|官方仓库所示NotoSansCJKsc-Regular.otf **15.7MB**，是页面元数据，未下载重算；第二字重另增体积。成本与思源类似。[单文件元数据](https://github.com/notofonts/noto-cjk/blob/main/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Regular.otf)|
|**霞鹜文楷 LXGW WenKai** [作者项目](https://github.com/lxgw/LxgwWenKai)、[OFL原文](https://github.com/lxgw/LxgwWenKai/blob/main/OFL.txt)|OFL1.1；商用及游戏随包允许、0费，保留LXGW/Klee版权+OFL；保留名称含LXGW/霞鹜等。当前额外许可部分针对web裁剪/转换，不据此推定桌面游戏子集免改名；先用未修改原文件|中文+拉丁数字/常见标点路线；柔和楷/手写观感，PM判断辅助说明更适合，密集金额/倒计时需小字号复测。不同Lite/GB/Screen是独立版本，不能自动沿用本次许可结论或覆盖结论|完整Regular页面**24.4MB**，比上例大；单字重成本中，另混用黑体需额外字度量/排版检查。不建议本demo同时装两套。[文件元数据](https://github.com/lxgw/LxgwWenKai/blob/main/fonts/TTF/LXGWWenKai-Regular.ttf)|
|**维持Godot默认＋系统中文fallback**，不拷字体|系统字体是专有/随OS授权，**不是OFL字体**。本机运行时调用与随包再分发分开；Windows系统字体通常不能复制/转换为游戏字体，另授权费用未知。本方案仅runtime调用，不嵌入，新增字体费用0；Apple具体字体授权未本轮逐项核，不给跨OS通用再分发许可|简中Win通常有中文系统字体，Mac也有本机字体；实际匹配未核，Linux/未来Android也不能保证同一覆盖。字形/行高/数字宽度会变，emoji或复杂符号可能走别的回退|新增包体0，最快继续原Mac验证；跨设备可读/排版成本转移到后续验收。不复制微软雅黑/苹方进PCK，不生成系统字体位图字库来绕过许可。[Godot](https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html)、[微软再分发FAQ](https://learn.microsoft.com/en-us/typography/fonts/font-faq)|

## 3. 许可容易混淆的点

OFL允许字体随商业软件销售，禁止单独卖字体；字体本身及衍生文件仍保留OFL，不要求游戏代码开源。发行时保留版权与许可，不要求每个界面都打作者署名；建议在包内licenses/与第三方致谢入口可访问。没有统一“必须另写Apache NOTICE”的OFL条件，但不能删版权/用作者为产品背书。具体字重和发行所附版权必须一并保留。[思源许可原文](https://github.com/adobe-fonts/source-han-sans/blob/release/LICENSE.txt)

本次两套黑体与文楷核的是**当前OFL版本**，不是凭历史Apache标签或网站“免费”字样。免费个人版、免费试用、免费商用但不许App嵌入都可能存在；本次首选无需额外商用授权，但不能从不明整合站拿修改包并沿用原许可。系统字体“文档允许嵌入”不等于“游戏可嵌入”；转换成逐字位图字体也不能绕开Windows字体再分发限制。[微软FAQ](https://learn.microsoft.com/en-us/typography/fonts/font-faq)

## 4. 新增依赖 vs 维持现状

**推荐新增一个可打包的开源简中黑体**：style1工业建筑与数值UI需要稳定排版；系统回退虽已能显示部分中文，长期留用会把风险推到Windows。先用完整未改静态1–2字重，保证动态内容；不新增付费服务。思源首选、Noto替代，不宣称二者视觉优劣已测。仅做当前Mac逻辑验证则可暂维持，但P5视觉候选包应尽早锁定实际字体再量布局。

性能注意：文件MB不是运行内存/帧率指标。字重越多体积越大；首次栅格化与字号缓存可能引起短暂停顿，CJK全量预渲染会增缓存；先测实际UI字符与首次告警显示，再决定有限预热，不盲目预渲染全字库。Godot动态字体支持TTF/OTF等，建议用作者发布格式；具体导入、冷启动/内存/文字刷新性能未测试。[Godot缓存说明](https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html)

## 5. 后续最小落地及验证（本轮未执行）

1. 统筹将建议呈用户/按依赖门禁批准所选字体；Claude从作者正式发行锁定tag/commit、文件名、版本与hash，保存原版权/OFL并登记resources.md；不以mutable main链接替代最终固定版本。
2. 在P5独立分支通过Theme使用字体，不改旧P1–P4包；覆盖字体必须测试现有全部文案和动态输入，保留缺字fallback记录。发布前再复核许可/替换计划。
3. 字符样本：实际中文术语全文、0123456789、金额1,280.00、负号/百分号、小数/括号、→✓△×℃、全半角标点；12/14/16/20/26px与候选缩放，两主题、小窗口/长数字。不能假定某个“常用符号”一定存在，缺失时优先原创图标替代关键状态而非依赖emoji。
4. 确认数字列宽与行高、截断/换行不改变格位；Mac先验，Windows恢复后补查。记录字体实际版本、缺字结果、包体增量和运行测量。

结论分类：**已核**=本地无显式字体资产/覆盖、官网许可文字与页面体积元数据；**PM建议**=思源适合工业UI、文楷不作主数值字体、优先新增单套黑体；**未验证**=最终字体文件hash/全部字形、实际Godot4.7.2内置字体许可、逐OSfallback、导入/性能/Windows效果。没有下载字体、采购、产品改动、commit/PR或游戏运行。

绝对输出：/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-10-12-P5-commercial-font-options.md。
