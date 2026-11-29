# 工作台第二轮验收：项目交付流程视觉状态图

- 仓库 `gy9037/energy-factory`
- Issue [#33](https://github.com/gy9037/energy-factory/issues/33)
- 目标分支 `workbench/acceptance-ws3`

```mermaid
flowchart TD
    delivery["隔离开发会话提交交付物和验证证据"]
    readback["工作台回读文件并核对改动范围"]
    candidate["工作台创建指向 workbench/acceptance-ws3 的候选 PR"]
    review["统筹核对实际内容和具体提交 SHA"]
    approval{"用户是否批准当前提交 SHA？"}
    merge["统筹合并已获批准的版本"]
    verify["工作台核实合并结果"]
    close["工作台关闭 #33"]
    next["接续下一项"]

    delivery --> readback --> candidate --> review --> approval
    review -->|需返修| delivery
    approval -->|待确认| approval
    approval -->|需返修| delivery
    approval -->|批准当前版本| merge --> verify --> close --> next
```

返修后，工作台根据修订后的交付更新现有候选 PR 或创建新候选 PR。统筹须核对修订后的候选 PR 内容与新的提交 SHA，核对通过后才能将该版本交给用户确认。
