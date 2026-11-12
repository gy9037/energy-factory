# 资源登记草稿：思源黑体 CN（供产品接入批次使用，未写入产品）

> 起草：Claude（claude-opus-5-5，session 13e28f11-55ee-471f-9dd5-059d3b874e8b），2026-11-09。格式参照 `P/docs/verification/P5-resources.md`。字重最终二选一（Medium 或 Bold）由设计定；下文 `<第二字重>` 待替换。接入批次应以实际放入包内的文件重新计算 hash 并与本表核对。

## 字体
- 字体：思源黑体 CN（Source Han Sans CN），区域子集静态 OTF。第三方字体，非项目原创。
- 来源：Adobe 官方仓库 `adobe-fonts/source-han-sans`。
  - release tag `2.005R`，对应 commit `6c709ca72d3d7c46ab42ebecc1a26e7d69595a37`。
  - 发布资产 `19_SourceHanSansCN.zip`：https://github.com/adobe-fonts/source-han-sans/releases/download/2.005R/19_SourceHanSansCN.zip
    - 50,700,226 字节，SHA256 `3a769d1b082ebd813cdb4c06ea57d29b340bce548edcc8e61976b78ca28e6236`，与 GitHub API 资产 digest 一致。
  - 锁定证据：`research/2026-11-09-font-lock-source-han-sans/`（fonts-manifest.json、evidence/）。
- 随包文件，均未修改、未改名、未裁剪、未转换：

  | 文件（zip 内 `SubsetOTF/CN/`） | 用途 | 字节 | SHA256 |
  |---|---|---|---|
  | `SourceHanSansCN-Regular.otf` | 正文与常规字重（weight 400） | 8,429,224 | `e2bc8a2e7f37474b774fff8db758681ece40bb6947a90d571bce9dd60671a8e4` |
  | `SourceHanSansCN-Medium.otf`（如果设计选 Medium） | 600 角色 / 强调（weight 500） | 8,406,556 | `a94e558a2fe972bee4f46bce0843abff37063fd68c33f1e7d9058f6f09432b01` |
  | `SourceHanSansCN-Bold.otf`（如果设计选 Bold） | 600 角色 / 强调（weight 700） | 8,569,308 | `62383707c086a32f3afd5e293f34c7eff64c7fea31f579fdc6cbe34d920519a6` |

- 字体内部版本：`Version 2.005;addfeatures 5.0.0b21`。head.fontRevision 2.005，OS/2 fsType 0（可安装嵌入）。
- 许可：SIL Open Font License 1.1。保留字体名为 "Source"；未修改文件不受改名要求约束。
  - 原文为仓库 `LICENSE.txt`（tag commit 处）：4,463 字节，SHA256 `fcac737e761ec63dbfbdce11030a1780161920d80315edba9c8beff1c2bac5a2`，与 zip 内 LICENSE.txt 逐字节一致。
  - 允许商业游戏随包分发，0 许可费；不得单独售卖字体。
- 用途：替换 `src/formal/ui/money_label.gd` 的 `BODY_FACES` 系统字体回退，以及 `src/formal/ui/r3_style.gd` 的 `R3.bold`（当前直接返回 base）。目标是各平台字形一致。具体接入方式由接入批次定。
- 已知缺字：`✗` U+2717（`src/formal/formal_main.gd:2861`）。
  - 所选字体没有这个字形，完整 CN/SC 字库的官方 Unicode 映射里也没有。
  - 接入时需要定处理方式：换字符，改用原创图标，或保留系统回退。

## 许可文件放置建议
- 建议路径：`licenses/SourceHanSans/LICENSE.txt`，原样复制，不改内容。
- 同一目录放 `README.md` 或在 `THIRD_PARTY.md` 一行写明：字体名、tag `2.005R`、commit、官方 URL、随包文件名与 SHA256。
- 导出预设须确认 `licenses/` 与字体文件一起进入发行包。需要同时检查导出过滤规则，例如 `*.txt` 是否被包含。
- `COPYRIGHT.md` 中“当前美术交付未使用第三方……字体载荷”一句，在接入后需要同步更新。
- 发行前在游戏内第三方致谢入口提供许可文本，或给出访问方式。

## 替换节点
- 非临时资源。只有在许可变化或改选 Noto Sans CJK SC 时才替换。
- 升级字体版本时须重新锁定 tag、hash，并重做覆盖核对。

## 未做
- Godot 4.7.2 实际导入、渲染、性能与首次栅格化卡顿。
- 导出包体积。
- Windows 实机效果。
- 是否加入 Godot 导入设置（如 MSDF、hinting、subpixel）。
