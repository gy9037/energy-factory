# S1 fixture identity and fail-closed validation

The S1 job runner built fixtures using current content 1.0.1 but still checked historical 1.0.0 world hashes, then continued expensive simulation after a mismatch. The G1 footprint/content change altered the input: scenario a grew from 784 to 1828 devices; solar kept the same devices but changed content/catalog identity.

The test-only change preserves every old V09_HASH and the simulation comparator. Explicit v09-legacy and v09-current modes identify their matching complete runtime; --fixture-only reports identity checks without simulating. Original v09 on current content fails clearly. Missing, malformed or mismatched manifests fail before simulation; an explicit bool and default-failure guard prevent empty success after validation failure. No production loader or game rule changes.

## Validation

Historical complete source 105164c64ee2ec2c93bac122a03499c664cee3c8 reproduced all eight original fixed anchors. Ten historical and ten current worlds have valid identities. A separate Python packing oracle checked 28136 placement projections; it does not certify economic behavior.

Final candidate: 20 identity processes, 7388 checks / 0 failures. 79 malformed-manifest and seven behavioral negative controls all exit 1 with explicit failure, no model cases and no SCRIPT ERROR. After restoring the manifest, current-a identity passes 370 checks; unchanged small S1 reference/budget/cache probe passes 1121 checks and 54 cases. Logs retain macOS platform certificate errors. No dense simulation was rerun.

Independent reviewer /root/perf_route_review did not implement or run Godot. It read source and all 108 execution/results/logs, recomputed 634 new +171 preserved hashes and checked 2484 unchanged product files. The first candidate was rejected for a nested-manifest fail-open risk; that report remains preserved. Final r2 is accepted-limited for these two test files only. Coordinator root independently read the source and both reports before integration.

## Fixed files

- tests/formal/ft05_s1_job_runner.gd: before 8e3289572cdc6494ec9564cb67e7f3b86bfba5850d70b365d02a1e74604f52f6; after b035f585a0e8aa309402518883193f5084591d06c846d71bf0735d7e2ea511c3.
- tests/formal/fixtures/s1-v09-fixtures-v1.json: new; 96f39baccfe3623fed78c816d31c4c13394e166686015cb04da08de71c8d5753.

Local full evidence: research/2026-11-16-acceptance-continuation/s1-fixture/{review.md,verification.json,r2/}. This is an Idea Lab path outside this compact handoff repository; raw files are not claimed to be available in this commit. Full manifests, original worlds and logs can be supplied for review.

Historical 300-second dense timeout, current dense simulation/performance, 3-second recovery target, visual choices, Windows/native focus/first-player and release gates remain open. PR16 stays draft; this checkpoint authorizes neither merge nor release.
