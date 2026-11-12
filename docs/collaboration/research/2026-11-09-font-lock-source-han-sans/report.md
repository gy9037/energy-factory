# 字体锁定报告：思源黑体 CN 2.005R

- 执行者：Claude（claude-opus-5-5）。session `13e28f11-55ee-471f-9dd5-059d3b874e8b`，取自 launch.json 的 session_requested，会话内未独立核对。
- 时间：2026-11-09 09:43–09:53（+08:00）。
- 状态：**review**。本报告不自我验收。
- 依据：
  - 用户决定 `R/decisions/2026-11-08-r9g14-followups-offscreen-render.md` 第 9 节；
  - 前期调研 `R/research/2026-10-12-P5-commercial-font-options.md`。
- 产物根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/research/2026-11-09-font-lock-source-han-sans/`（下称 O）。
- 无 commit / PR。没有修改 P，没有运行 Godot，没有打开可见浏览器。

## 1. 结论摘要

| 项 | 结果 | 标记 |
|---|---|---|
| 锁定版本 | `adobe-fonts/source-han-sans` release **2.005R**（这是 latest，2025-06-18 发布）。tag 指向 commit **`6c709ca72d3d7c46ab42ebecc1a26e7d69595a37`** | 已验证（GitHub API） |
| 选用包 | `19_SourceHanSansCN.zip`（区域子集，静态 OTF，`SubsetOTF/CN/`） | 已验证 |
| 文件完整性 | zip 的 sha256 与 GitHub API 资产 digest 一致。三个 OTF 和 LICENSE 的 git blob sha 与仓库 tag commit 处的文件一致 | 已验证 |
| 覆盖 | 产品可见字符共 877 个（ASCII 92 + 非 ASCII 785，其中汉字 752）。只缺 **`✗` U+2717** 一个字符，三个字重相同 | 已验证（cmap 解析 + Chromium 字体归属两种方法） |
| Godot 4.7.2 能否直接加载 OTF | 依文档能（动态字体支持 TTF/OTF） | **未实测** |
| 需设计决定 | 第二字重用 Medium 还是 Bold | 待设计 |

## 2. Release 候选资产（2.005R，全部 21 个）

数据来自 GitHub API，原始记录在 `O/evidence/release-latest.json`。

| 资产 | 字节 | 性质 |
|---|---:|---|
| 01_SourceHanSans.ttc.zip | 95,833,687 | 全部语言 × 全部字重的 TTC 集合 |
| 02_SourceHanSans-VF.zip | 888,816,761 | 可变字体（OTF/TTF/WOFF2） |
| 03_SourceHanSansOTC.zip | 210,650,370 | 按字重分的 OTC 集合（每个文件含 J/K/SC/TC/HC） |
| 04_SourceHanSansOTF.zip | 616,471,117 | 全部语言版 OTF（每个都是完整泛 CJK 字库） |
| 05_SourceHanSansSubsetOTF.zip | 173,085,851 | 全部区域子集 OTF（JP/KR/CN/TW/HK） |
| 06_SourceHanSans-Resources.zip | 253,236,381 | 资源与源文件 |
| 07 J / 08 K / **09 SC** / 10 TC / 11 HC | 约 95.2–95.5 MB 每个 | 单一语言版的完整字库 OTF，7 个字重（09_SC = 95,177,106） |
| 12–16 HW* | 约 27.9–28.0 MB | 半宽版（HW） |
| 17 JP / 18 KR / **19 CN** / 20 TW / 21 HK | 26.0–50.7 MB | 单一区域子集 OTF，7 个字重（19_CN = 50,700,226） |

补充：前期调研写的“简中语言 OTF 字重合集约 90.8MB”就是 09_SC（95,177,106 B ≈ 90.8 MiB），不是本次所选的 CN 包。

## 3. 选择理由

- **CN 与 SC 的区别**：
  - SC 是“语言版”，包含完整泛 CJK 字形（约 65K 字形），默认使用简中字形，单字重约 16.5 MB。仓库 tag 处 `OTF/SimplifiedChinese/SourceHanSansSC-Regular.otf` 为 16,529,832 B。
  - CN 是“区域子集”，只保留中国大陆区域需要的字形，单字重约 8.4 MB。
    - 31,072 个字形，cmap 映射 30,926 个码位。
    - 官方 `utf32-cn.map` 中的映射有 44,853 个。CN 子集的码位全部在这个映射里，CN 子集比它少 13,927 个，主要是繁体、日文、韩文专用字。
  - 两者的简中字形设计相同，家族名分别为 “Source Han Sans CN / 思源黑体 CN” 和 “… SC”。用户决定写的是“SC/CN”，两者都在批准范围内。
- **选子集而不选全集**：产品可见字符在 CN 子集中只缺 `✗`。按官方映射推断，全集 SC 同样缺这个字符（见 §6）。因此全集不带来覆盖收益，体积却约为两倍。
  - 风险：玩家输入的生僻字、繁体或日文可能缺字。目前产品无此类输入，属推断。
- **选 OTF 而不选 TTF/OTC/TTC**：
  - 官方静态版只有 CFF 轮廓的 OTF（sfnt 版本 `OTTO`，已从文件读出）。
  - TTF 只在 VF 包中，是可变字体。
  - OTC/TTC 是集合文件，按字重或语言打包了多份字形，体积更大，加载时还要指定 face index。
- **选静态而不选可变**：
  - 用户决定写的是“静态常规体 + 一个更粗字重”。
  - 可变字体包有 888 MB，需要通过 FontVariation 设置轴，增加了实现与验证面。
- 下载内容：
  - 已下载并保留 `19_SourceHanSansCN.zip` 原包，以及解出的 Regular、Medium、Bold。
  - Light、Normal、ExtraLight、Heavy 只留在 zip 内，没有解出。

## 4. 文件清单与 hash

完整记录见 `O/fonts-manifest.json`。

| 文件（O 内） | 字节 | SHA256 | 核对 |
|---|---:|---|---|
| fonts/19_SourceHanSansCN.zip | 50,700,226 | 3a769d1b082ebd813cdb4c06ea57d29b340bce548edcc8e61976b78ca28e6236 | 等于 API digest |
| fonts/extracted/SubsetOTF/CN/SourceHanSansCN-Regular.otf | 8,429,224 | e2bc8a2e7f37474b774fff8db758681ece40bb6947a90d571bce9dd60671a8e4 | blob 5e66059… 等于 tag 处 |
| fonts/extracted/SubsetOTF/CN/SourceHanSansCN-Medium.otf | 8,406,556 | a94e558a2fe972bee4f46bce0843abff37063fd68c33f1e7d9058f6f09432b01 | blob d870b35… 等于 tag 处 |
| fonts/extracted/SubsetOTF/CN/SourceHanSansCN-Bold.otf | 8,569,308 | 62383707c086a32f3afd5e293f34c7eff64c7fea31f579fdc6cbe34d920519a6 | blob 49a623f… 等于 tag 处 |
| fonts/LICENSE.txt（仓库 tag 处） | 4,463 | fcac737e761ec63dbfbdce11030a1780161920d80315edba9c8beff1c2bac5a2 | blob 3ff0cca… 等于 API；与 zip 内 LICENSE 逐字节一致 |
| fonts/extracted/LICENSE.txt（zip 内） | 4,463 | 同上 | — |

下载来源 URL：
- `https://github.com/adobe-fonts/source-han-sans/releases/download/2.005R/19_SourceHanSansCN.zip`
- LICENSE：`https://api.github.com/repos/adobe-fonts/source-han-sans/contents/LICENSE.txt?ref=6c709ca…`（raw）

## 5. 字体内部信息

**已验证**。使用 python3 标准库脚本 `O/scripts/otf_info.py`，并用 `fc-query` 交叉核对，两者一致。

| | Regular | Medium | Bold |
|---|---|---|---|
| name 1 / 2（Win 英文） | Source Han Sans CN / Regular | Source Han Sans CN Medium / Regular | Source Han Sans CN / Bold |
| name 16 / 17 | — | Source Han Sans CN / Medium | — |
| 中文 name 1 | 思源黑体 CN | 思源黑体 CN Medium | 思源黑体 CN |
| PostScript 名 | SourceHanSansCN-Regular | SourceHanSansCN-Medium | SourceHanSansCN-Bold |
| name 5 版本 | Version 2.005;addfeatures 5.0.0b21 | 同左 | 同左 |
| head.fontRevision | 2.005 | 2.005 | 2.005 |
| usWeightClass | 400 | 500 | 700 |
| fsType | 0 | 0 | 0 |

- 读取结果：`O/evidence/otf-info.json`，包含完整 cmap 码位。
- `mdls` 两次返回 “could not find”（Spotlight 未索引该目录），**未读**。没有 `otfinfo`。
- 注意：Medium 的 name 1/2 采用 RIBBI 风格的家族名“Source Han Sans CN Medium / Regular”，name 16/17 才是“Source Han Sans CN / Medium”。Godot 按文件加载字体时不受影响（推断）。

## 6. 覆盖核对

- 抽取：
  - 脚本 `O/scripts/extract_chars.py`，扫描 P/src/formal 与 P/content 下 69 个 .gd/.json 文件。
  - 抽取 GDScript 字符串字面量（去掉注释）与 JSON 字符串值，得到 877 个字符。这个集合包含 id 和格式串，是可见字符的超集。
  - 另取全部文件的非 ASCII 字符（含注释），作为更宽的超集，共 799 个。
  - 结果：`O/evidence/product-chars.json`。
- 方法 A，cmap 解析（`scripts/coverage.py`，结果 `evidence/coverage-cmap.json`）：
  - 三个字重都只缺 **U+2717 `✗` BALLOT X**，位置在 `P/src/formal/formal_main.gd:2861` 的 `"✗ "`，是玩家可见的条件行前缀。
  - ASCII 0x20–0x7E 全部覆盖。
  - 非汉字符号全部覆盖：`§°·×Σ–—“”…‹↑→↓−≥▶✓、。（）＋，／：；＝？［］～`。
- 方法 B，headless Chromium 153.0.8010.12（`scripts/chromium_check.mjs`，结果 `evidence/coverage-chromium.json`）：
  - 用 @font-face 加载三个 OTF，`document.fonts` 状态均为 loaded。
  - 每个字符单独放一个 span，通过 CDP `CSS.getPlatformFontsForNode` 取实际使用的平台字体。
  - 三个字重下，除 `✗` 落到系统 `ZapfDingbatsITC` 外，其余字形全部来自自定义字体。
  - 缺字清单：**[`✗` U+2717]**，与方法 A 一致。
- 全集 SC 是否有 `✗`：仓库 tag 处的官方 `Resources/utf32-cn.map` 和 `UniSourceHanSansCN-UTF16-H` 都没有 U+2717，而 `✓` U+2713 有（文件在 `evidence/repo-resources/`）。由此**推断**完整 SC 也缺 `✗`，未下载 SC 包做 cmap 实测。
- `✗` 的处理需接入批次决定，可选方案：
  1. 改用字体内已有的字符，例如 `×` U+00D7 或 `✕`（✕ 是否在字体内未核）；
  2. 改用原创图标；
  3. 保留系统回退（各平台显示可能不一致）。

## 7. Godot 4.7.2 格式结论

- **已验证**：
  - 所选文件是 CFF 轮廓的单字体 OpenType（sfnt 版本 `OTTO`），不是集合文件，也不是可变字体（无 fvar 表，见 otf-info.json 的 tables）。
  - Chromium 可正常加载。
- **未实测**：
  - Godot 4.7.2 是否能直接导入和渲染这些 OTF。
  - 依据：Godot 官方文档 “Using Fonts”，前期调研 2026-10-12 有引用，本次按边界未访问该站。文档说明动态字体（FontFile）支持 TTF/OTF/WOFF/WOFF2；TTC/OTC 集合可以通过 face index 使用；可变字体通过 FontVariation 设置轴。
  - 本任务没有运行 Godot。CFF 字体的渲染、MSDF、hinting、首次栅格化性能，以及 8.4 MB 字体在导出包中的压缩表现，都需要接入批次实测。

## 8. 样张

- 文件：`O/specimen.png`，1200×2056。
- 渲染条件：headless Chromium，deviceScaleFactor 1，背景 #111a20，文字 #e8edf0，`font-synthesis:none`。
- 内容：4 行产品文案（含“2,000”“等级 0→等级 1”“T1-01”“×0.8”“✓ 可规划…”“（360，1×1）”），分别用 PingFang SC Regular、思源 Regular、Medium、Bold 在 14/16/18/20px 下渲染。
- 字体归属：CDP 确认 14px 各行实际使用的字体为 PingFangSC-Regular（另有 1 个字形落到 LucidaGrande）和 SourceHanSansCN-Regular/Medium/Bold，见 `evidence/specimen-font-attribution-14px.json`。
- 苹方只是按名称调用系统字体渲染，没有复制文件。
- 目视已读。以下是观察，不是结论：
  - **`·` U+00B7 和 `×` U+00D7 在思源 CN 中是全角**，advance 都是 1000/1000 em（`evidence/advance-regular.txt`）。苹方中这两个字符较窄。因此“设备 · 空态”“1×1”“×0.8”在思源下明显更宽，可能影响现有布局宽度与截断。接入和设计时需要注意，必要时改用其他字符。
  - 数字 advance 为 555（等宽数字），`,` 和 `.` 为 278。
  - Medium 与 Regular 的差别在 14px 时较小，Bold 在各字号都明显更重。

## 9. 体积

- 单字重 OTF：Regular 8.43 MB，Medium 8.41 MB，Bold 8.57 MB。
- 两字重组合加许可文件：
  - Regular + Medium：16,835,780 B（约 16.1 MiB）+ 4,463 B；
  - Regular + Bold：16,998,532 B（约 16.2 MiB）+ 4,463 B。
- 导出 PCK 中的实际增量**未测**。
- O/fonts 目录占用约 73 MB（含 50.7 MB 原包）。

## 10. 需设计决定

- **第二字重用 Medium（500）还是 Bold（700）**。用途是 R3.bold 的 600 角色，例如金色按钮文字和强调值。材料见 specimen.png。本报告不做推荐。
- 另外两项需要接入批次决定：
  1. `✗` 的替代方式；
  2. 全角 `·` 和 `×` 带来的布局宽度变化。

## 11. 过程与重试（如实记录）

1. 第一次下载 zip（curl 默认 HTTP/2）：`curl: (16) Error in the HTTP2 framing layer`，没有得到文件。
2. 同一轮从 `raw.githubusercontent.com` 取 LICENSE：60 秒超时，0 字节。这个域名是该仓库的原始文件地址，但不在任务列出的域名里；之后改用 api.github.com 的 contents 接口。
3. 第二次用 `--http1.1`：zip 和 LICENSE 都返回 200，大小与 hash 核对通过。
4. 访问过的域名：github.com、api.github.com、raw.githubusercontent.com（一次，失败），以及 github.com 下载时的重定向目标。没有访问其他站点，没有使用镜像，没有 npm/pip install。
5. `mdls` 两次失败，原因是 Spotlight 未索引该目录。

## 12. 写入范围

- 只写入 O 内。新增内容：
  - acceptance.json、report.md、fonts-manifest.json、resources-entry.md、specimen.png、done.json；
  - fonts/、evidence/、scripts/ 三个目录。
- O 内原有的 launch.json、prompt.txt、session-requested.txt、claude-output.jsonl、claude.stderr 由启动器生成，本会话没有修改。
- **O 外写入：无**。没有使用 /tmp，没有使用 git，没有运行 Godot 或游戏，没有终止任何进程。
