# DR-001 私有仓库人工门禁例外

2026-10-07用户明确答复“可以”，确认对象是协调者解释的本项目局部例外：保持私有、不新增费用，在当前GitHub保护不可用时以人工流程继续。依据实际保护API403及main protected=false，证据位于研究根research/RI-D001-bootstrap.md。

只替代V1.0第14节及ADOPTION服务端强制保护能力要求。所有修改仍Issue→任务分支→PR→实际检查→必要非执行者审查→用户对当前head SHA明确批准→协调者合并。执行者提交review，不自动合并，不直接push main、不强推、不公开、不购买。每次提交核分支/远端、合并核审查/检查/批准对应SHA，违规记录与回退处理。初始化README特例不扩大。

服务端无法阻止误操作，此风险已向用户解释并接受。不能将本地hook/人工规则冒称GitHub保护启用，不能标V1.0服务端门禁验收通过；中央锁定快照不修改，其他项目不受影响。未来具备保护权限时恢复并实际核验。

D001可以完成接入分支/Issue与免费官方Godot工具准备及Mac开发；Windows桌面资源未确认不阻止Mac实现，但双OS验收保持未完成，D001不得Closed/P0通过。P1–P4、正式发布及费用不增加授权。

正式规则源：product/energy-factory/docs/decisions/DR-001-private-manual-gates.md。
