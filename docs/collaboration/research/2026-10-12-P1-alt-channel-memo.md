# P1 输入通道备忘：剪贴板复测、替代通道、只读查询

- 日期：2026-10-12 11:3x。写作：Claude（P1 worker，task_0784cdf516df）。
- 对应：统筹决策（回复 msg_9e0beba7138c）。
- 范围：只做了研究。没有连 Windows，没有改任何设置，Windows 侧没有执行任何命令。
- 依据有三类：Mac 本机只读读取、以往记录、网上公开资料（见文末）。哪一类没有实测，正文都会写明。

## 0. 先说新发现：Mac 端 Chrome 一直屏蔽了 CRD 读剪贴板（已读到，未改动）

- 读到的内容（只读）：
  - 文件：`~/Library/Application Support/Google/Chrome/Default/Preferences`，即「一脚」资料，今天 11:28 刚写过。
  - 键：`profile.content_settings.exceptions.clipboard["https://remotedesktop.google.com:443,*"]`。
  - 值：`setting=2`，Chrome 中 2 表示「阻止」。
  - `last_modified`：2026-10-07 21:38（本地时间）。
  - 时间对得上 tasks/RI-D001-win11-desktop-acceptance.md:25 的记录「屏蔽非必要剪贴板读取请求」。
  - 10-11「用户授权 Mac 剪贴板」之后，这一项没有变（last_modified 仍是 10-07）。
- 推论（未验证）：
  - 网页客户端读不到 Mac 剪贴板，也就不会同步到 Windows。
  - 这能解释两次失败：10-10 `pbcopy` 加 Ctrl+V 远端没收到文本（RI-windows-precheck-20261010.md:53）；10-11 Windows 上 Get-Clipboard 两次都为空（tasks/RI-windows-concentrated-acceptance.md:25）。
- 结论：
  - 不改这一项就复测，大概率重复失败，测不出任何新信息。
  - 建议先把它改成「允许」再复测。这一项当初是有意屏蔽的，所以需要统筹或用户批准。
  - 改的是 Mac 侧设置，不需要 Windows 管理员。
  - 改法：在 Chrome「一脚」资料中打开 `chrome://settings/content/siteDetails?site=https%3A%2F%2Fremotedesktop.google.com`，把「剪贴板」设为「允许」。
  - P1 结束后改回「阻止」由统筹决定。
  - 副作用：会话期间 Mac 剪贴板的内容会同步到 Windows。复测和上传都用 `pbcopy` 覆盖剪贴板，不会带出其他内容。

## 1. 剪贴板复测步骤（下次重连时做）

- **需要谁：** 统筹批准第 0 节的改动；用户重新分享；其余由我执行。
- **是否要管理员：** 不需要。
- **步骤，共 6 步：**
  1. Windows 端按 Esc，清掉 l1 留在提示符上的 131 个字符，然后截图。
  2. Mac 端执行 `printf 'p1clip-<8位随机hex>' | pbcopy`。token 只含小写 ASCII，不含任何秘密。
  3. 点一下 CRD 画面中的 PowerShell 区域，让网页获得焦点，网页这时会读取并下发剪贴板。如有必要，打开 CRD 右侧面板，截图「启用剪贴板同步」的状态。
  4. 逐键输入 `get-clipboard` 并回车（文件 /tmp/p1r/qc.txt，13 个字符）。输出与 token 完全一致才算通过。
  5. 通过后再试一次 `hotkey Ctrl+v`（不要用 Cmd+V，Cmd+V 在远端会打开 Win+V 剪贴板历史面板），确认文本落在提示符上，然后按 Esc。
  6. 不通过：截图、停止、上报，不重试。
- **如果通过，上传方式（需统筹确认）：**
  - l1–l7 逐行粘贴，屏上核对后回车。
  - 18 个函数粘贴后，用现成的 hcheck 校验函数哈希，结果为 True 才继续。这样能核对 9700 个字符，比肉眼看屏更可靠。
  - 预计在 Windows 上停留的时间会从约 80 分钟降到几分钟。

## 2. (d) 只读查询（按 Codex memo 第一步裁剪；文件已备好，纯 ASCII，逐键共约 250 字符）

| 文件 | 命令 | 目的 |
|---|---|---|
| /tmp/p1r/q0.txt | `gsv\|?{$_.name+$_.displayname -match 'chromoting\|chrome'}\|ft name,displayname,status -a` | 找出实际服务名，不预设就是 chromoting |
| /tmp/p1r/q1.txt | `'queryex','qc','qfailure'\|%{sc.exe $_ chromoting}` | 三条 sc.exe 只读查询；如果 q0 查到的名字不同，先替换 |
| /tmp/p1r/q2.txt | `get-process remot* -ea 0\|ft id,name,si -a` | 看 remote_assistance_host（远程支持）和 remoting_host（远程访问）在不在、各在哪个会话 |
| /tmp/p1r/q3.txt | `get-process -id 19560,22168 -ea 0\|ft id,name,starttime -a` | 看 crdkeep2 和旧 PowerShell 是否还在 |

- **需要谁：** 用户重新分享，我来输入。
- **步骤：** 4 条，每条执行后截图。
- **是否要管理员：** 普通 PowerShell 即可。
- **ACCESS_DENIED（错误 5）怎么办：** 按 Codex memo，由本机管理员在提权窗口里重复同一条只读命令。不改 ACL，不点「帮助」。
- **这些结果能说明什么（注意边界）：**
  - 现在用的「远程支持」走的是 Chrome 拉起的 remote_assistance_host（native messaging），不经过 chromoting 服务。依据是 CRD 文件清单和 Chrome native messaging 文档，没在本机核实当前版本。
  - 所以 sc.exe 的结果判断的是「远程访问（Me2Me）」这条路，不能直接说明远程支持为什么冻结。
  - 不过 Me2Me 一旦恢复在线，它本身就是一条替代通道：
    - 用 PIN 登录，不需要访问码，也没有 30 分钟一次的「继续共享」；
    - 据第三方资料还带文件传输，未实测。

## 3. 替代通道对照

| 方案 | 需要谁 | 几步 | 管理员 | 能否传文本 | 主要限制和风险 |
|---|---|---|---|---|---|
| (a) Tailscale + OpenSSH Server | 用户本人在场；另一个管理员账号处理 UAC；Mac 侧也要装 Tailscale | 约 7 步：① 加装 OpenSSH.Server 功能（要能连 Windows Update）② 启动 sshd 并设为自动 ③ 核对入站规则 OpenSSH-Server-In-TCP ④ 装 Tailscale（MSI，弹 UAC）⑤ Win 和 Mac 登录同一 tailnet ⑥ 在 `C:\Users\game-test\.ssh\authorized_keys` 放入 Mac 公钥（标准用户自己就能放）⑦ Mac 端 ssh 验证 | **要**。sshd 和 Tailscale 都要；Tailscale 没有免管理员的安装方式 | 能，scp/ssh，可做哈希核对 | ① SSH 起的进程不在桌面会话里：GUI 的 P1 exe 显示不出来，也截不了图。要用 `schtasks /create … /it`（标准用户可以给自己建）把 exe 投到桌面会话，这改变了 P1 的启动方式，需统筹批准。② 要开入站 22 端口（至少 tailnet 接口上），和 Codex memo「不开放入站端口」的口径冲突，需统筹定。③ Tailscale 在当前网络/代理下能否连通未验证。④ Home 版可以装 OpenSSH Server（多份资料一致），本机未实测。 |
| (b1) RustDesk 便携版 | 用户本人：下载、运行、设固定密码；把 ID 和密码交给我们（按凭据打码）；Mac 装客户端 | 4 步 | **不要**（便携版） | 支持文本剪贴板同步，默认开 | 关窗或注销就断，重启后要用户再手动运行；看不到也点不了 UAC（P1 不提权，影响小）；维护者自己说公共服务器「不稳定、不保证」，中继可能在欧洲；在用户机上跑第三方远控，安全软件可能拦截；orca 能否驱动它的键盘输入未知（CRD 里 type-text 全部变成 a 的问题可能重演） |
| (b2) AnyDesk 便携版 | 同 b1（无人值守密码在 设置 → Access 里设） | 4 步 | **不要**（便携版） | 支持 | 同 b1。官方文档说便携版手动启动后可以用无人值守密码；关窗或注销即断；遇 UAC 时黑屏 |
| (c) 0.02 s/键 快打对照 | 我 | — | 不要 | — | **现有工具做不出来，价值低**。ctype 的键间隔本来就是 0.02 s；0.44 s/字符 是每键一次 orca 调用的开销，加上每 40 字符截一次图核对。能一次发多键的 type-text 经 CRD 会全部变成 `a`（10-10 已测）。另外，三次冻结虽然都发生在打字时，但连上后大部分时间本来就在打字，现有数据分不出因果。 |
| (c') 空闲对照（可选，替代 c） | 我（用户分享后） | 1 步：查完第 2 节后不再输入，每 30 s 只读一次 AX 状态，挂 15 分钟 | 不要 | — | 空闲时也断，说明和打字无关，问题在主机或网络；不断则支持「打字有关」。代价是占用用户的 Windows 时段。 |

- 不管换哪种工具：如果冻结的根因在网络，换工具也不一定解决。各通道的稳定性都要实测，上表没有任何一项是测过的。
- 补充（统筹没问，供参考）：
  - 真正的瓶颈是「传文本」，不是「看画面」。只要有任何一条文件通道，就可以把 l1–l7 和 18 个函数做成一个文本文件。Windows 端只需输入约 80 个字符：先 `get-filehash` 核对，再用 `iex` 读入（不受执行策略限制），然后跑 hcheck。
  - 不装软件也有候选：剪贴板通了就直接用；或者由用户同意，经他自己的 Google Drive 传——Mac 上传，Windows 上用 Chrome 下载。两者都不需要管理员。这改变了「屏上逐格核对」的口径，需统筹批准。

## 4. 建议顺序

1. 统筹批准第 0 节改动后，下次重连做第 1 节剪贴板复测，顺带做第 2 节只读查询。不需要管理员，Windows 上停留时间短。
2. 剪贴板仍然不通：考虑第 3 节补充里的文件通道（要用户同意），或 (c') 空闲对照来定位冻结原因。
3. (a) 需要管理员账号加入站端口，(b) 需要在用户机上跑第三方远控。只有在 CRD 本身被确认不稳定、而 P1 必须长时间连着时才值得上；先由统筹和用户决定是否接受。

## 来源

- 以往记录：research/RI-windows-precheck-20261010.md:50–54；tasks/RI-windows-concentrated-acceptance.md:23–25；tasks/RI-D001-win11-desktop-acceptance.md:25；/tmp/ktype.py 文件头；/tmp/ctype.py:24（SLEEP=0.02）。
- Codex memo：research/2026-10-12-CRD-INVALID_HANDLE-memo.md。
- 公开资料（未在本机实测）：
  - [OpenSSH Server on Windows 11（含 Home，需管理员）](https://theitbros.com/ssh-into-windows/)、[WOSHub](https://woshub.com/connect-to-windows-via-ssh/)
  - [Tailscale 便携版 FR #4890（服务需管理员）](https://github.com/tailscale/tailscale/issues/4890)、[Tailscale 系统策略](https://tailscale.com/docs/features/tailscale-system-policies)
  - [SSH 启动 GUI 落在 Session 0](https://learn.microsoft.com/en-us/answers/questions/960134/run-executable-via-ssh)、[hermes-agent #108077](https://github.com/NousResearch/hermes-agent/issues/108077)
  - [RustDesk 便携提权文档](https://rustdesk.com/docs/en/client/windows/windows-portable-elevation/)、[RustDesk FAQ](https://github.com/rustdesk/rustdesk/wiki/FAQ)、[RustDesk 高级设置（剪贴板）](https://rustdesk.com/docs/en/self-host/client-configuration/advanced-settings/)、[公共服务器不稳定 #10924](https://github.com/rustdesk/rustdesk/discussions/10924)
  - [AnyDesk 便携与安装](https://support.anydesk.com/docs/portable-vs-installed)、[AnyDesk UAC](https://support.anydesk.com/docs/administrative-privileges-and-elevation-uac)
  - [CRD 剪贴板同步说明（第三方）](https://www.airdroid.com/remote-support/chrome-remote-desktop-copy-paste/)、[Chrome native messaging](https://developer.chrome.com/docs/extensions/develop/concepts/native-messaging)
