# M1 B01/B02 v004 接入登记

本次临时执行者从 Claude 未提交工作接棒，保留其导入脚本、198 个 SVG 与映射；范围依据研究根 `decisions/2026-10-15-m1-scope-aplus.md`。B01/B02 v004 已获用户定版；源资源表内的 `status=review` 与 `use=Research draft, no product integration` 是生成时快照，不将其改写为用户或独立验收结论。

| 项 | 登记 |
| --- | --- |
| 作者/来源 | Codex PM 原创 SVG 几何，研究区 `research/RI-P5-formal-art-draft/2026-10-14-ft09-b01-early-eight-v004/` 与 `2026-10-14-ft09-b02-remaining-fourteen-v004/`；无原游戏代码/资源、无第三方位图、无字体载荷 |
| 版本/哈希 | `v004-import-record.json` 逐文件 SHA256、批次 resource-entries 与 SHA256SUMS 哈希；`v004_import.py --check` 同时核三者与实际文件 |
| 用途 | F1 内部测试：22 建筑四向昼夜图、五类静态状态图、F01 六类地形组件；实际玩家可建清单仍由科技合同决定 |
| 权利/限制 | 源表原文为 `No project LICENSE determination; no third-party bitmap used`。保留项目 LICENSE 尚未确定的事实；本次接入不构成发行权利审查。静态光照；没有 B04 动效 |
| 替换/发布检查 | 用户或非作者反馈后生成新的不可变版本，经几何/命中/来源复核再替换；发布前核定项目权利与全部资源许可；不将内部可用记为发行通过 |
| 导入/显示 | SVG 2×导入、mipmap；100×75 源格映射到 96×72 产品格，0.96×地图缩放；G1 源锚 [12,84]、其余 [12,30]；真实占格控制命中 |
| 未接入 | B03/B04；菜单图标、预览图、自动维护图标与未用地形组件，详见 JSON 清单 |

验证命令（从本工作树执行）：

```sh
python3 -B docs/formal-art/v004_import.py ../../research/RI-P5-formal-art-draft --check
```

接入者本轮自测与 PM 首验、独立复核、美术非作者验收分开；详见 `docs/verification/M1.md`。不修改研究原稿。
