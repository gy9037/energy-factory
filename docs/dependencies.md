# D001 tool and content provenance

P1追加2026-10-08：复用同一Godot4.7.2标准编辑器/模板，无新工具下载或插件。p1_model/p1_main/p1.tscn及测试/中文UI为本任务原创，使用引擎控件和默认字体，无外部图像/音频。证据截图是运行捕获，不作为游戏资产。P0/P1各自user目录、模板和hash见对应verification。P1构建包仍忽略不提交。

First introduced 2026-10-07 by OpenCode concertcalendar/gpt-6-astra.
All tools/builds are ignored. No original research-game code/assets included.

|Item|Source/version|Verified bytes/hash|Usage/status|
|---|---|---|---|
|Godot standard editor|Official GitHub release API tag 4.7.2-stable; downloads.godotengine.org redirected to godot-releases.nbg1.your-objectstorage.com/4.7.2-stable/Godot_v4.7.2-stable_macos.universal.zip|170622178 bytes; SHA256 c58a24e31d720be9d62f60cb5627c4e695fb72f21b0cfe1bc9ccaa9a3b3ba63e|Actual --version 4.7.2.stable.official.ed1daf0bf; local .tools only|
|Godot matching standard templates|Same official redirect with slug export_templates.tpz|1281349702 bytes; SHA256 f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011|Extracted .tools/export-templates/templates, custom export presets; Windows x64 and macOS Universal debug export succeeded|
|Godot license|https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/LICENSE.txt (MIT)|License and bundled third-party notices must accompany distribution|This PR is internal validation; final distribution notice/package review still required|
|Python verification harness|Existing local Python3.13 stdlib|No added package dependencies|Runs GUI process, logs and snapshot assertions; no production Python dependency|
|UI/logic/tests|Newly authored for this P0 task|Git commit identifies revision|Text/buttons/layout, no imported art/fonts/audio; engine default font subject to bundled engine notices|
|Source Han Sans CN 2.005R (Regular, Medium)|Added 2026-11-09 (R9g14 batch 6). github.com/adobe-fonts/source-han-sans release 2.005R, commit 6c709ca7…, asset 19_SourceHanSansCN.zip (SHA256 3a769d1b…6236)|Regular e2bc8a2e…71a8e4; Medium a94e558a…432b01; LICENSE fcac737e…2bac5a2|SIL OFL 1.1; formal product default font (Regular) and 600 role (Medium); licence in licenses/SourceHanSans/; registry docs/formal-art/README.md. The formal product no longer uses the engine default font|

Official release source: https://api.github.com/repos/godotengine/godot/releases/latest
Fixed release: https://github.com/godotengine/godot/releases/tag/4.7.2-stable
Checksum listing: https://github.com/godotengine/godot/releases/download/4.7.2-stable/SHA512-SUMS.txt
Initial GitHub download timed out and left partial files; those were NOT run. Resolved via official download redirect, complete bytes matched API SHA256 before extraction/execution. Partial downloads remain ignored and are not deliverables.

No third-party plugin, Steam SDK, paid service, installer or deployment added.
Owner for P0: execution agent; coordinator verifies provenance at review. Before any
release: recheck engine/template notices, codesigning/notarization, original asset
sources and replacement status. Current debug builds are ad-hoc/internal, not a
notarized or Steam-approved distribution.
