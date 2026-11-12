# Approved product direction and P0 slice

Source: user project confirmation 2026-10-07 and run-recovery decisions of same date.
Self-contained snapshot for this repository; not copied original game content.

Current authorization update2026-10-08: DR-005 permits existing P0–P4 scope with
stacked development after predecessor local verification and independent review,
as confirmed by the coordinator. Windows verification is deferred, not waived;
current-head user approval and coordinator merge remain required for every PR.
P3/P4 currently have documentation preparation only. The initial
“only P0” wording below is retained as historical initial scope, not current permission.

Product: independent energy-factory layout/idle game. Steam Windows/macOS first;
mobile mini-game later. Godot approved. Only P0 currently authorized.

Later confirmed direction (not P0 implementation): two simultaneously simulated
fields and six building categories; shared money/research and technology unlocks;
per-field type upgrades; independent field electricity, local automatic connection;
orthogonal shared-capacity cooling; overheated generators keep producing and wear
rapidly until broken, with manual handling only. Normal expiry has early opt-in
automatic maintenance. Offline simulation capped by technology at 8→24 hours,
with all simulation stopping at the cap. One local save/import-export initially;
Steam Cloud before release. Exact balance parameters remain proposals.

Resolved boundaries: mixed normal-expired/overheat-broken cash failure may aid only
normal-expired machinery that restores the sale chain, once per operating round;
overheat broken machinery is not auto-repaired. Any-time confirmed voluntary restart
retains technology/research, resets round money/equipment/type levels. Field unlock
eligibility persists; field activation/land expansion must be repurchased.

P0 isolates one generator and an automatic sale conversion, with deliberately small
test parameters, original geometric UI, deterministic integer updates, and a local
atomic checkpoint. No heat, maintenance, bankruptcy, research, multiple fields,
24-hour offline settlement, Steam SDK or cloud sync in this slice.
P0 does not award offline income: saves update the state/UTC anchor pairing and
reopen re-establishes the live clock without treating this as the final offline design.

16–28 effective hours applies only to P0; exceeding requires reassessment.
Future scope changes need the coordinator/user decision, not automatic progression.
