# 能源工厂：当前状态

项目类型：code。立项日期：2026-10-07。当前阶段：D001最新a8f4c2a导出Mac长测收尾review，待Win11桌面与用户合并门禁。正式名称待定。
来源Idea保留在外部研究工作区；仓库内自包含批准范围见[需求](docs/requirements.md)，不上传原版研究/存档。

目标：独立能源工厂布局与放置产品，Steam首发Windows/macOS。已批准采用Godot，先执行P0，不自动批准全部后续投入。
第一阶段：Godot双平台最小运行、单机生产循环、可靠本地保存/完整退出恢复；Win/Mac各实际5分钟运行，纯数据相同输入100次结果一致，原版代码/资源/存档分离，依赖版本与来源有记录。P0候选16–28有效工程小时，到上限未通过先报告复评，不等于模型时长或交付日历承诺。

## 当前重点

1. 用户已批准私有README种子及[DR-001人工门禁](docs/decisions/DR-001-private-manual-gates.md)；保护HTTP403，main protected=false。
2. [D001/P0任务](docs/tasks/D001.md)与[真实验证](docs/verification/D001.md)：Issue #1、feature/d001-platform-save；最新Mac实际300秒+整进程重开60秒及强退恢复，协调者raw/目视与独立raw审查均已核其有限范围。用户已确认最后提供Win11电脑，远程连接待设置，最终当前SHA合并仍待用户批准。

## 当前边界

P0只最小生产/保存/双OS导出，P1–P4未实施。不发布、不付费、不改原版。main仍README种子9a6e9883d4b0b84c4a86b6bdb5ad708f05dfe4e6，所有当前代码在任务分支。Git已安全fetch种子，现有文档保留；Issue #1真实创建。Windows Server原研究服务器不作为Windows桌面验收机。首个PR尚未协调者合并，人工闭环接入验收也未完成。

高风险依赖：Godot正式稳定patch和匹配模板由D001官方核查后锁定；Windows桌面真实测试资源由预检确认，缺失如实留待验证；存档状态与UTC锚原子提交/失败恢复由P0最小证据、P3完整矩阵验证。后续Intel Mac与Steam云/签名需单独实际验证。

## Critical Areas

纯数据模拟src/simulation.gd、时间协调src/main.gd、保存恢复src/save_store.gd、规则/存档版本及引擎模板来源。a8f4c2a独立代码复验与最新Mac长测证据独立回核已完成各自范围；未声称完整故障矩阵通过。

## 导航

批准依据及范围：[自包含需求快照](docs/requirements.md)、[人工门禁决定](docs/decisions/DR-001-private-manual-gates.md)。
实际验证入口：[D001](docs/verification/D001.md)。关键代码为src/simulation.gd、src/save_store.gd、src/main.gd，须非执行者审查；Windows运行/Intel Mac/发行签名未验证。

人工门禁已获批准：见docs/decisions/DR-001-private-manual-gates.md。保留私有/免费与PR/用户当前SHA批准，未启用服务端保护。Win11待办已登记，设备最后提供；Server SYSTEM headless仅补充，不代桌面。原版暂缓验收、Intel Mac/发行签名、P1–P4不列为本轮必做。
