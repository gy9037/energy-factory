# R9g12 package probe 计数勘误

2026-11-05T20:00:14.851056+08:00，原执行者gpt-6-astra/high / session01a1a071-9775-7920-99bb-616047351bf3本人接收并核原raw。

固定源ae3d14c86180ef2586cdd3f3061ec32d98e9e8e9的导出probe实际 **24/0**，原报告与任务检查点的“23/0”属计数表述错误。原23项仍在，另有 `window focused and startup recovery settled` 1项；没有减少断言。原raw SHA256 bd58c4a0b8be52b02638e9157612dbead60f5505a798fc9ebf3290d1cde8757e。

原封存报告、manifest、raw及候选哈希均不改；本独立勘误作为补充。该计数修正不代表后台返回原生验证已通过，不改变review状态及全部开放门槛。来源 logs/coordinator-r9g12-probe-count-correction-20261105.json 与原probe/out/result.json，本人已逐项读取。
