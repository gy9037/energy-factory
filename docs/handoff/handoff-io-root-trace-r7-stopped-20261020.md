# FT08 READ root IO：r7归档后待命交接

状态：**用户指示停止；r7 FAIL_TIMEOUT_NO_GO；IO NOT RUN；不自动r8。**

- 产品根：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1`。
- 执行源：`720cbb1568b5fbef28472587973306773a9bd497`；分支 `feature/formal-f1-foundation`；后续归档commit只保存本交接/报告/证据。
- 报告：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/FT08-READ-root-IO-r7-timeout-20261020.md`。
- run：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261020T022125Z-read-root-io-r7`；操作证据：`/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-formal-f1/docs/verification/evidence/ft08/run-20261020T022125Z-read-root-io-r7-preflight`。
- 非root结果：parser17/0、driver8/0、prepare/check PASS；C实际先轮询90.3276s后才准备B；最终C620轮/FAIL_TIMEOUT_NO_GO，trace不存在；A exit2/308.246s；默认档元数据相同、输入无变更。PID4772与B旧命令已失效。
- 未做：sudo/fs_usage代执行、用户密码采集、r7 go/PC_PRE/PC_POST/Q/U/C/analyze；V021/D3b/D4；PR/push/merge/发布。无analysis/final伪件，IR-READ-01/P2仍开放，READ INCOMPLETE。
- 已改：test-only目录/缓存准备、canary open/fstat与bytes解析、先启动有界C的固定控制器和runbook；无产品/公共DTO/五JSON改动。执行者Codex，API未独立暴露具体型号档位/session；三个可核验Orca句柄在报告表中。
- 旧r1–r6所有失败/partial保留；r5原始trace不重写；本轮没有实际验证修订canary的同Godot PID正控。
- 本交接/报告交统筹与非执行Codex复核；未自我验收/关闭。关键证据SHA与文件清单见`archive-index.json`、`identity.json`、`fixed-input.json`。
- 下一步仅在用户明确“已准备好/可以开始”后由统筹派r8；新run，A全绿/launch后先新建普通C并确认持续>90s，再准备Orca B只粘贴单行不按Enter。不得复用exited handle，不得复用旧trace或失效PID，不自行sudo或重试tracer。
- 本会话现在待命；若出现压缩/退化，以本交接和磁盘证据恢复，不硬扛续跑。
