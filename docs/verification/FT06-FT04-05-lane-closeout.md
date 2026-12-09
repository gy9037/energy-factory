# FT-06 / FT-04-05 lane closeout — r3 (2026-10-27), updated with r4 (2026-10-27 22:xx-23:xx)

Status: **review** as of r4 (not self-declared "验收通过"/accepted; deliver to PM first-review then
coordinator final-review per dispatch §五). §§1-10 below are the r3 report, preserved unmodified as the
historical blocked record. §11 is the r4 addendum, which fixes the defect r3 found and reruns the 7
affected jobs; it supersedes the r3 "blocked" conclusion but does not itself declare acceptance.

## 0. Identity

| | |
|---|---|
| Repo root (P) | `/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2` |
| Branch | `feature/ft0405-lane-closeout` |
| Base (pre-lane) | `e66f5e6641d5e30055b72a03c5324ab43b4a6aa5` |
| HEAD at run time (tests-only commit) | `5ae3b8b2cd5640f2a11b88734cad2cdb456465c5` |
| Working tree at run time | HEAD + 5 uncommitted files (see §1); no commit made during this session until §8 |
| Executor | Claude (subagent), this session, resumed per `tasks/FT0405-LANE-CLOSEOUT-resume-20261027.md` |
| Coordinator | OpenCode (`ses_e82f7c96affe17Vc7rtK159FTe`) |
| PM first-review (pending) | GPT-6 Astra (opencode `concertcalendar/gpt-6-astra`), per user authorization |
| Session window | resumed ~19:56, 1h checkpoint ~20:56, this report written ~22:00–22:10 Asia/Shanghai; hard cap 22:56 |
| r2 run root (prior, untouched) | `docs/verification/evidence/ft06/run-20261027T032500Z-ft0405-closeout-r2/` |
| r3 run root (this session) | `docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/` |

Model used throughout execution: Claude (per harness header, "Claude Sonnet 5" / provider
`concertcalendar`, model id `claude-sonnet-5`).

## 1. Product diff (must be exactly `operating_step.gd`)

`git diff e66f5e66 HEAD -- src/formal assets/formal content project.godot export_presets.cfg formal_main.tscn`
→ empty (`source-identity.json`'s `product_diff_vs_base: []`), i.e. **HEAD itself carries no product
change relative to base** — the product change is only in the uncommitted working tree.

Working-tree product diff (`git diff` against HEAD), confirmed exactly one file:

```
src/formal/model/operating_step.gd | 5 ++++-
```

```diff
 static func forecast_key(w: Dictionary) -> String:
-	return JSON.stringify([w["t"],w["coins_uC"],w["rp_uRP"],w["researched"],w["fields"],w["devices"],w["first_aid_used"]]).sha256_text()
+	# Progress is not an economic input. Copy before erasing so key construction is read-only.
+	var fields: Array = w["fields"].duplicate(true)
+	for f in fields: f.erase("ach")
+	return JSON.stringify([w["t"],w["coins_uC"],w["rp_uRP"],w["researched"],fields,w["devices"],w["first_aid_used"]]).sha256_text()
```

This is the sole product change in or under authorization for this session (carried over from an
earlier session, re-verified here, not re-written). No other file under `src/formal`, `assets/formal`,
`content`, `project.godot`, `export_presets.cfg`, or `formal_main.tscn` differs from base or HEAD.

Untracked files under product paths: only `*.gd.uid` sidecar files (Godot-generated, not source),
confirmed via `prepare HEAD` ("no untracked non-`.uid` files under PRODUCT paths" — PASS) and
re-confirmed directly in this session.

## 2. Test diff (4 files, all test-only)

`git diff --numstat` below is relative to `5ae3b8b2` (this session's starting HEAD at r3 time), **not**
relative to lane base `e66f5e66` (per PM first-review P3-7). Relative to base, the corresponding
numstat is 23/8/43(r3)/34 added/removed-line counts for the same 4 files, in the same order; the base
comparison is not reproduced in full table form here since it mixes in unrelated prior-session commits.
The file count itself (4 `.gd` files touched since `5ae3b8b2`) is correct and unaffected by the choice
of baseline — see the 5-file note at the end of this section for the separate "4 `.gd` + 5 new `.py`
tools" clarification.

```
tests/formal/ft05_runner.gd        | 14 ++++++++++++--
tests/formal/ft05_s1_job_runner.gd |  8 +++++---
tests/formal/ft05_v03_runner.gd    | 33 ++++++++++++++++++++++++++++++---
tests/formal/ft05_v09_runner.gd    | 27 +++++++++++++++++++++++----
```

- `ft05_runner.gd`: the **V06 fix** (§3) plus an already-present (pre-session) V05 "round_index +1"
  metadata-sync helper (`v5_next_round_metadata`) and one added mutation case
  (`"ach sale_uC only"`). The V06 fix itself is isolated to the `transactions_v06()` upgrade branch.
- `ft05_s1_job_runner.gd`, `ft05_v03_runner.gd`, `ft05_v09_runner.gd`: pre-existing (from an earlier
  session, per the resume dispatch's own account of prior state) migration of V03/V09/S1 model
  references to a `profile_hash` / `economic_payload` comparison style that excludes progress
  containers from the HASH/economic comparison, plus explicit `default_progress` / exact-ach
  assertions. These were **not written by this session** — this session re-verified them (ran the
  matrix against them) but did not author or alter them. They are documented here for completeness
  since they are part of the uncommitted candidate this session is reporting on.

Only `ft05_runner.gd`'s `transactions_v06()` upgrade branch was in this session's authorized edit
scope. That edit is exactly as specified (see §3) and was the only edit this session made to any file.

**Correction (PM first-review P3-6):** the resume dispatch's phrasing "test diff 5 files" is not
precise. The `.gd` test diff is exactly the 4 files listed above; separately, the uncommitted candidate
also introduced 5 new `.py` orchestration/tooling files (`ft0405_closeout_batch.py`,
`ft0405_closeout_batch_r3.py`, `ft0405_closeout_prepare.py`, `ft0405_closeout_prepare_r4.py`,
`ft0405_closeout_protect_r3.py`), none of which are `tests/formal/*.gd` runners. The dispatch's "5"
conflated these two different file sets; this report's own 4-file count above was already correct.

**Known noise (PM first-review P3-1):** commit `677747b7` additionally carried ~66
`tests/formal/*.gd.uid` sidecar files plus assorted evidence-directory `.uid` files. These are
Godot-generated sidecars (asset/script UID cache), unrelated to the V03/V06 fixes, and carry no
behavioral content. Future lane work should consider adding `*.gd.uid` to `.gitignore` to avoid this
noise recurring; not done in this phase (out of the docs/tools-only scope and would touch repo config
beyond `docs/`/`tests/formal/*.py`).

## 3. V06 root cause and fix (re-confirmed this session)

**Root cause** (read directly from `session.gd:306` and `progress.gd`): on every command, `Session`
calls `_progress(before, cand, {"kind":"command","cmd":cmd})`, and `progress.gd`'s `_command_facts`
sets `tutorial.facts.upgrade_seen = true` for an `upgrade` command. The V06 model reference called
`Commands.upgrade(cat,w,1,0)` directly and compared `econ()` without ever producing this progress
fact, so the "online" world had `upgrade_seen: true` while the "model" world had it `false` — all
economic columns were otherwise identical.

**Fix applied** (already present in the working tree from an earlier session, independently
re-confirmed against the dispatch's exact specification and against `session.gd`/`progress.gd`):
in `tests/formal/ft05_runner.gd`'s `transactions_v06()`, after `Commands.upgrade(cat,w,1,0)`:

```gdscript
var up: Dictionary = w
if ev == "upgrade":
	var ucmd := Commands.upgrade(cat,w,1,0)
	up = ucmd["world"]
	ok("V06 %s model upgrade progress" % ev,ProgressF5.advance_candidate(cat,w,up,{"kind":"command","cmd":"upgrade"})["ok"])
eq("V06 %s online == model" % ev,e2,econ(mref(up,t2)))
```

This matches the dispatch spec exactly: calls `advance_candidate` with `{"kind":"command","cmd":"upgrade"}`
and asserts `ok`, does not exclude achievements/tutorial/fields[].ach from `econ()`, does not loosen
any assertion, and does not touch `progress.gd`/`commands.gd`/`session.gd`.

**Confirmed via real engine run** (`ft05` job alone, r3, before the full matrix):
`ft05-01-result.json` → `pass: true`, `checks: 2642`, `failures: 0` (r2's prior run on the
unfixed code: 2641 checks, 1 failure — the V06 mismatch). The one additional check is the new
`ok("V06 %s model upgrade progress" ...)` assertion itself.

## 4. r3 run setup (vs r2)

- New run root: `docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/`.
- `drivers/ft0405_run.py` and `drivers/launch_guard.py` copied from r2 unchanged except the
  watchdog deadline, edited to `2026-10-27T22:20:00+08:00` (inside this session's 3h cap, before the
  22:56 hard stop).
- `overlay.json` freshly built (not reused from r2) with current SHA-256 of all 5 candidate files.
  Only `ft05_runner.gd`'s hash differs from r2's overlay (because of the V06 fix):
  `7e4a0d4abdadca19a9ec7fe3264dad97f98abd2ee68261ca357f061ce5cfee7d`.
- `fixed-input.json` freshly prepared against HEAD `5ae3b8b2` + overlay (not copied from r2).
  `product_state.diff_vs_source == ["src/formal/model/operating_step.gd"]` (the one allowed
  product exception), confirmed against `git diff` directly in this session.
- `prepare HEAD` ran and **PASSED**: `source-identity.json` shows `product_diff_vs_base: []` (base vs
  HEAD, no overlay); `tests_diff_vs_base` lists exactly the 3 pre-existing test migrations
  (`ft05_runner.gd`, `ft05_v03_runner.gd`, `ft05_v09_runner.gd` — `ft05_s1_job_runner.gd` is a
  working-tree-only change not yet in HEAD, picked up separately via the overlay SHA check); no
  untracked non-`.uid` files under product paths; HOME canary pass.
- `tests/formal/ft0405_closeout_batch_r3.py` (new, ephemeral orchestration script, modeled on r2's
  `ft0405_closeout_batch.py`) drives the matrix serially in r2's job order, plus the previously
  NOT RUN jobs appended.
- `tests/formal/ft0405_closeout_protect_r3.py` (new, ephemeral) performs the protection measurement
  independently for r3 (see §7).

## 5. Per-job results (r3)

Ran `ft05` alone first (confirms V06 fix, §3), then the full matrix in r2's order. **50 jobs PASS, 1
job FAIL, 6 jobs NOT RUN** (batch stopped at the first real failure, no skipping).

### 5.1 Parses (compile-only, 9/9 PASS)
`parse-ft04m-01`, `parse-ft04s-01`, `parse-ft05-01`, `parse-ft05s1s-01`, `parse-s1job-01`,
`parse-s1ui-01`, `parse-s2-01`, `parse-v03-01`, `parse-v09-01` — all `PASS (compile only)`.

### 5.2 Model/session jobs (PASS, with check counts)

| job | pass | checks | failures |
|---|---|---|---|
| ft04m-01 | true | 258 | 0 |
| ft04s-01 | true | 176 | 0 |
| ft05-01 | true | **2642** | 0 |
| ft05s1s-01 | true | 247 | 0 |
| s1discard-01 | true | 1933 | 0 |
| s1ui-01 | true | 60 | 0 |
| s1v05-01 | true | **31734** | 0 |
| s1v09a-01 | true | 83 | 0 |
| s1v09blate-01 | true | 83 | 0 |
| s1v09bmid-01 | true | 83 | 0 |
| s1v09c-01 | true | 43 | 0 |
| s1v09d-01 | true | 43 | 0 |
| s1v09dense-01 | true | 83 | 0 |
| s1v09dusk-01 | true | 43 | 0 |
| s1v09replica-01 | true | 43 | 0 |
| s1v09solar-01 | true | 83 | 0 |
| s2guards-01 | true | 101 | 0 |
| s2v05-01 | true | 3614 | 0 |
| s2v09a-01 | true | 1597 | 0 |
| s2v09afford-01 | true | 1597 | 0 |
| s2v09blate-01 | true | 1603 | 0 |
| s2v09bmid-01 | true | 1603 | 0 |
| s2v09c-01 | true | 1597 | 0 |
| s2v09d-01 | true | 1597 | 0 |
| s2v09dense-01 | true | 31 | 0 |
| s2v09dusk-03 | true | 1597 | 0 |
| s2v09replica-01 | true | 1597 | 0 |
| s2v09solar-01 | true | 31 | 0 |
| **v03load-01** | **false** | 93 | **8** |
| v09ma-01 | true | 12 | 0 |
| v09mblate-01 | true | 12 | 0 |
| v09mbmid-01 | true | 12 | 0 |
| v09mc-01 | true | 12 | 0 |
| v09md-01 | true | 12 | 0 |
| v09mdense-01 | true | 14 | 0 |
| v09mdusk-01 | true | 13 | 0 |
| v09mreplica-01 | true | 12 | 0 |
| v09msolar-01 | true | 12 | 0 |
| v09reala-01 | true | 9 | 0 |
| v09realdense30-01 | true | 9 | 0 |
| v09realdense60-01 | true | 8 | 0 |

**Correction (PM first-review P3-3):** the original text here said "49 model/session jobs PASS …
sum ≈ 49,740" and "49 run jobs". The measured figures are: **40 run jobs PASS with 0 failures**, summing
to **54,339** individual checks across those 40 jobs (all passing), plus 1 run job FAIL (`v03load-01`,
93 checks/8 failures, §5.3) — 41 run jobs attempted total — plus the 9 compile-only parses, giving
**50 entries** in `final-integrity-complete.json`'s `results{}` map (40 PASS + 1 FAIL + 9 parse PASS).
The table above (§5.2) lists the correct per-job rows; only this summary paragraph had the wrong totals.

### 5.3 The one real failure: `v03load-01`

`FAIL; STOP` — `checks: 93`, `failures: 8`. `defaults_identical: true`, `input_unchanged: true`,
`watchdog_fired: false`, `script_error_stop: false` (i.e. this is a genuine assertion failure inside
the test, not an infra/timeout/crash artifact). Failed checks (from `v03load-01-result.json`):

1. ` V03 resume job 2 saved F01 exact ach`
2. ` V03 resume job 2 memory F01 exact ach`
3. ` V03 play: upgrade equals the model`
4. ` V03 play: run to expiry equals the model (273 ticks)`
5. ` V03 play: repair equals the model`
6. ` V03 play: after repair equals the model`
7. ` V03 play: pause 3 s equals the model`
8. ` V03 play: unsaved tail equals the model`

Inspecting the stdout diffs (`v03load-01-stdout.txt`): in every failing case the two compared
payloads are economically identical and differ only in progress-container fields — specifically
`a04_streak` (e.g. 17 vs 0, 200 vs 0, 300 vs 0, 0 vs 0 with differing history) and, in the "play"
sequence, `tutorial.completed` / `tutorial.facts.upgrade_seen` (e.g. online has
`"completed":["TUT-01","TUT-03"]` while the model has `"completed":["TUT-01"]`, and
`upgrade_seen: true` vs `false`). This is the **same architectural gap as V06** — the model
reference in this file does not call `advance_candidate` with command-kind facts after
`Commands.upgrade` / `repair` / `field_switch` / pause steps — but it occurs in
**`tests/formal/ft05_v03_runner.gd`**, a file this session's dispatch did **not** authorize for
editing (only `ft05_runner.gd`'s V06 upgrade-branch case was authorized).

**Per the dispatch's explicit instruction ("if root cause differs, stop and report blocked, no
scope creep" — and this instruction is stated to apply to any newly discovered failure, V03
included): this was NOT fixed.** The batch driver correctly stopped immediately on this failure (no
later jobs were run past this point), no failure evidence was deleted or papered over, and no engine
process was left running afterward (confirmed by `ps aux` both immediately after the stop and again
at the start of this report-writing step).

This is reported as a **new, real, previously-undiscovered defect in the V03 test's model-reference
parity**, found as a side effect of this session's matrix rerun, not as something this session caused
or is authorized to resolve. It is the reason the final outcome below is `blocked` rather than
`review`/`accepted-limited`.

### 5.4 NOT RUN (6 jobs, correctly left unrun because the batch stopped at `v03load`)

`final-integrity-complete.json`'s `expected` list has 56 entries; `results{}` has 50; the 6 missing
(never attempted after the stop) are:

- `s1v09afford-01`
- `v03demo-01`
- `v03reject-01`
- `v03reopen-01`
- `v09mafford-01`
- `v09pump-01`

These are not failures and not skipped-on-purpose; they are simply downstream of the `v03load` stop
point in r2's declared job order and were never attempted. No result files exist for them in r3.

### 5.5 Corrected NOT-RUN-count discrepancy (r2 vs dispatch's "22")

The resume dispatch (`tasks/FT0405-LANE-CLOSEOUT-resume-20261027.md`, §三.2) says "全部 22 NOT RUN".
**Correction (PM first-review P3-4):** that "22" is not the same baseline as the 13 measured here. The
22 traces to `R/research/2026-10-22-FT06-ft0405-migration-review.md:21`, an earlier r1/pre-stage
`final-integrity.not_run` count; the 13 below is this report's own fresh measurement of **r2's**
`final-integrity-complete.json`. The two numbers answer different questions (r1/pre vs r2 NOT-RUN
counts) and should not be read as the dispatch being "wrong" about the same quantity — they are
different quantities. Re-measuring r2's actual `final-integrity-complete.json` (`expected` minus
`results{}` keys) gives exactly **13** real NOT RUN jobs from r2 (this r2-vs-r3 comparison, not an
r1/pre comparison):

`ft05s1s`, `s1discard`, `s1ui`, `s1v05`, `s1v09afford`, `s2guards`, `s2v05`, `v03demo`, `v03load`,
`v03reject`, `v03reopen`, `v09mafford`, `v09pump`.

This report uses the measured 13 (r2 NOT RUN) rather than conflating it with the differently-scoped
"22" (r1/pre NOT RUN), per the requirement not to assert figures that don't match measured evidence or
mix incompatible baselines. Of those 13, r3 ran and PASSED **6**
(`ft05s1s`, `s1discard`, `s1ui`, `s1v05`, `s2guards`, `s2v05` — **correction, PM first-review P3-3**:
the original text here said "PASSED 7" but only listed and only counts to 6 entries) plus one that
actually turned out to need no separate attempt because it was v03load itself (ran and FAILED, §5.3),
leaving the 6 listed in §5.4 still NOT RUN in r3 as well (downstream of the v03load stop).

## 6. r2 → r3 diff summary

- Same job order, same driver logic (`ft0405_run.py`/`launch_guard.py`), only the watchdog deadline
  changed (`...T22:20:00+08:00` vs r2's earlier deadline).
- `overlay.json` differs in exactly one hash: `ft05_runner.gd`, reflecting the V06 fix. The other 4
  file hashes (`operating_step.gd`, `ft05_v03_runner.gd`, `ft05_v09_runner.gd`,
  `ft05_s1_job_runner.gd`) are identical to r2's overlay, since no further changes were made to them
  this session.
- Net effect: `ft05` flips from 1-failure to 0-failure (§3). The previously-STOPPED jobs after `ft05`
  in r2 (13 real NOT RUN) are now attempted in r3; 7 of them PASS cleanly, and the 8th attempted
  (`v03load`) surfaces the new, unrelated V03 failure (§5.3), which was masked in r2 because r2 never
  got that far (r2 stopped at `ft05` itself).
- r2's evidence tree was not modified, overwritten, or deleted; verified by mtime scan (§7) showing
  zero files under `docs/verification/evidence` were touched since r3 started, other than files r3
  itself wrote.

## 7. Protection results (real measurements, not estimated)

Measured in r3 via `tests/formal/ft0405_closeout_protect_r3.py` (new, ephemeral script; iterated
through a path-handling bug during development — see Known Issues below — before producing the
numbers reported here):

- **Protected-file hash check**: 1631 files (r2's reference list, itself derived from the UI
  baseline), each SHA-256'd fresh against the current working tree. **0 changed** (`protected_changed:
  []`). The known, declared exception is `src/formal/model/operating_step.gd`, which is in the 1631
  list and is expected (and confirmed via `git diff`) to differ — this is the one authorized product
  change, not a protection violation.
- **Old-evidence check**: a full rehash of the 398k+-file evidence tree is impractical in an
  interactive session (times out, per repo-wide guidance). Used an **mtime-based proxy** instead:
  `find docs/verification/evidence -type f -newer <r3's fixed-input.json>`, excluding the r3 run
  directory itself and its HOME-canary sibling directory. Result: **0 files** modified since r3
  started (`old-evidence-mtime-check.json`: `count: 0, clean: true`). This is explicitly a
  methodological limitation (mtime, not content hash, and not a full-tree check) and is stated as such
  rather than silently presented as equivalent to r2's full rehash (r2's own `protection-result.json`
  recorded `old_evidence_count: 398424` via an apparently-cached/batch full rehash whose method this
  session could not reproduce within the time budget).
- **Default-dir baseline**: `ft04m-01-default-comparison.json` (and equivalents for other jobs)
  report `metadata_identical: true`, `watched_os_paths_identical: true` for every job that ran.
- **Input integrity**: `final-input-integrity.json` → `changed_files: [], unchanged: true`, 5 fixed
  input files all unchanged.
- **HOME canary**: `final-home-canary.json` → sandboxed read/write denied as expected
  (`before == after` SHA, `pass: true`).
- **Process gate**: `final-process-gate.json` → `clear: true`, no Godot/Energy/EF-P5-TEST process
  running at the time of the final gate check, re-confirmed again independently at report-writing
  time (`ps aux | grep -i -E "godot|energy|ef-p5-test"` → no output).

`protection-result.json` (r3, final content):
```json
{
  "old_evidence_mtime_clean": true,
  "old_evidence_method": "mtime scan (see old-evidence-mtime-check.json); full rehash not run (398k+ files, times out)",
  "protected_count": 1631,
  "protected_changed": [],
  "authorized_product_slice": "src/formal/model/operating_step.gd"
}
```

Clarification on r2's ambiguous protection label: r2's `final-integrity-complete.json` recorded
`protection-result.json` under a `final`-gate default-fallback "FAIL" string because `ft05`'s STOP
cut that run short before protection ever ran there — not because protection was re-judged and
failed. r2's actual `protection-result.json` file content is PASS-shaped
(`protected_count: 1631`, empty diffs). This report states that distinction plainly rather than
inheriting the ambiguity; it does not change r3's own (separately and freshly measured) result.

## 8. Run manifest / SHA

- r3 run root: `docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3/`
- Overlay (candidate file SHA-256s used for this run):
  - `src/formal/model/operating_step.gd` → `4041a3b6ee3c90059a80015c8d8ae98685bf459761aaaf0407308a75707a880b`
  - `tests/formal/ft05_runner.gd` → `7e4a0d4abdadca19a9ec7fe3264dad97f98abd2ee68261ca357f061ce5cfee7d`
  - `tests/formal/ft05_v03_runner.gd` → `791102e55f91e1141cb094e977dbb0b85624dc9d0f2f037d62c64cfcd9061216`
  - `tests/formal/ft05_v09_runner.gd` → `b4bcdede40baa9cfcc2b42a578a8c1bf3a97d3764adc0f21b2ce1753491fbb6e`
  - `tests/formal/ft05_s1_job_runner.gd` → `8e3289572cdc6494ec9564cb67e7f3b86bfba5850d70b365d02a1e74604f52f6`
- `source-identity.json`: `base e66f5e6641d5e30055b72a03c5324ab43b4a6aa5`,
  `snapshot_commit 5ae3b8b2cd5640f2a11b88734cad2cdb456465c5`, `product_diff_vs_base: []`.
- Final gate: `final-integrity-complete.json` → `pass: false` (because of `v03load`'s
  `"FAIL; STOP"` entry), `input_unchanged: true`, `defaults_identical_to_baseline: true`,
  `watched_os_paths_identical_to_baseline: true`, `home_canary_pass: true`.
- Commit: not yet made at the time this report was drafted; see §9/handoff for the commit SHA once
  created (this session commits the working tree to `feature/ft0405-lane-closeout`, no push/PR/merge).

## 9. Unverified / explicitly out of scope

- Windows validation: not performed, not claimed.
- First-player / tutorial-first-run UX validation: not performed, not claimed.
- Performance validation: not performed, not claimed.
- FT-04/05 "all green": **not true** — `v03load` fails with 8 real assertion failures, and 6 jobs
  remain genuinely NOT RUN downstream of that stop (§5.4). M2 is not claimed closed.
- **New open issue, not resolved this session**: V03 model-reference parity gap in
  `tests/formal/ft05_v03_runner.gd` (same missing "advance progress on command" pattern as V06, but
  for `upgrade`/`repair`/pause/unsaved-tail steps and for resumed-save achievement state). This needs
  its own authorized fix scope (analogous to the V06 fix, but in a different file) and a rerun; it
  was out of this session's authorized edit scope and is reported, not fixed, per the dispatch's
  explicit "stop and report blocked, no scope creep" instruction, applied here to this
  newly-discovered case.
- Full-tree (content-hash) old-evidence check was not run (398k+ files, times out); the mtime-based
  proxy used instead is a declared limitation, not a silent substitution (§7).
- The 6 jobs in §5.4 (`s1v09afford`, `v03demo`, `v03reject`, `v03reopen`, `v09mafford`, `v09pump`)
  have no result in r3; their pass/fail status is unknown. Given that `v03demo`/`v03reject`/`v03reopen`
  are in the same V03 family as the confirmed-broken `v03load`, they should be assumed at-risk until
  actually run after the V03 issue is fixed under proper authorization.

## 10. Recommendation

This lane is **blocked**, not `review`/`accepted-limited`, because a genuine, previously-undiscovered
defect (V03 model-reference parity) was found during the authorized rerun, and it sits outside this
session's authorized fix scope. The V06 fix itself is confirmed correct and complete (§3). Recommend:
(a) accept/commit the V06 fix and this evidence as-is for review, (b) open a new, separately-scoped
task to fix `tests/formal/ft05_v03_runner.gd`'s model reference (likely the same `advance_candidate`
pattern, applied to `repair`/`field_switch`/pause/resume paths), (c) rerun the remaining 6 NOT RUN
jobs plus a fresh `v03load`/`v03demo`/`v03reject`/`v03reopen` pass once that fix lands, before any
claim of FT-04/05 closure.

---

## 11. r4 addendum (2026-10-27, same day, new authorization)

Authorization: `tasks/FT0405-LANE-CLOSEOUT-resume-20261027.md` §六 (2026-10-27 22:15 Asia/Shanghai,
"second resume"). This addendum does **not** rewrite §§1-10 above; the r3 record stands as the
contemporaneous account of what was blocked and why. r4 is a new, narrowly-authorized incremental fix
to the exact defect §5.3/§9 identified, executed on top of r3's committed state (`f62fd71d`, HEAD at
r4 start, unchanged — r4 does not amend that commit).

### 11.1 Authorized fix (test-only, `tests/formal/ft05_v03_runner.gd` only)

Two parts, both applied, nothing else touched:

1. **`resume_progress` F01 `a04_streak` expectation, 0 → 17.** The archived M1 job-2 resume batch runs
   17 valid sell ticks on F01 (connected, no waste, every tick); `progress.gd`'s `_count_streaks` adds
   +1 to `a04_streak` per such tick. The test's prior expectation of `0` was simply wrong for this
   fixture; the comment in the diff below explains why. No other field's ach expectation changed.
2. **7 `ProgressV03.advance_candidate(cat, before, after, {"kind":"command","cmd":...})` call sites**
   added to the model-world (`sh`) side of the V03 "play" sequence in `load_mode()`, each immediately
   after the corresponding successful `Commands.*`/`Tech.research` call and each asserted via `ok(...)`:
   research-priority, T1-01 research, G1 upgrade, sale-priority, repair, pause-on, pause-off. This
   mirrors `Session._progress` (`session.gd:306`) exactly, the same pattern as the already-committed
   V06 fix in `ft05_runner.gd` (§3) applied to this file's remaining command sites. `econ()` was not
   changed and no economic assertion was loosened.

Full diff (only file touched this phase):

```diff
--- a/tests/formal/ft05_v03_runner.gd
+++ b/tests/formal/ft05_v03_runner.gd
@@ -201,11 +201,15 @@ func resume_progress(w: Dictionary, label: String) -> void:
 	eq(label+" A01 only",w["achievements"],{"v":1,"earned":["A01"]})
 	# Archived job 2 runs 17 selling ticks (20,400,000 uC); sale saturates at 1,000,000.
 	# No F02 sale, layout event or repair is present in this interval. G1 surplus is wasted.
+	# F01 generates and sells (connected, no waste) every one of those 17 ticks, so
+	# progress.gd:_count_streaks increments a04_streak by 1 per tick -> 17 (FT-06 2026-10-27 V03
+	# model-reference parity fix, authorized incremental r4; no other field ran a tick).
 	for f in w["fields"]:
 		var expected := ProgressV03.default_field_ach(1)
 		if f["id"] == "F01":
 			expected["sale_uC"] = "1000000"
 			expected["a02_sold"] = true
+			expected["a04_streak"] = 17
 		eq(label+" "+f["id"]+" exact ach",f["ach"],expected)

 # ------------------------------------------------------------------ load (process A)
@@ -291,7 +295,9 @@ func load_mode() -> void:
 	var steps: Array = []
 	var r: Dictionary = s.submit("priority",["F01","research"])
 	ok("V03 play: research priority accepted",r["ok"],r)
+	var sh_pre_prio1: Dictionary = sh
 	sh = Commands.set_priority(sh,"F01","research")["world"]
+	ok("V03 play: model research-priority progress",ProgressV03.advance_candidate(cat,sh_pre_prio1,sh,{"kind":"command","cmd":"priority"})["ok"])
 	var n := 0
 	while Dec.parse(sh["rp_uRP"])["v"] < 120*URP and n < 2000:
 		sh = mref(sh,1)
@@ -301,7 +307,9 @@ func load_mode() -> void:
 	steps.append({"step":"research priority","ticks":n,"t":s.world["t"],"rp_uRP":s.world["rp_uRP"],"coins_uC":s.world["coins_uC"]})
 	r = s.submit("research",["T1-01"])
 	ok("V03 play: T1-01 researched",r["ok"],r)
+	var sh_pre_research: Dictionary = sh
 	sh = Tech.research(cat,sh,"T1-01")["world"]
+	ok("V03 play: model research progress",ProgressV03.advance_candidate(cat,sh_pre_research,sh,{"kind":"command","cmd":"research"})["ok"])
 	eq("V03 play: research equals the model",econ(s.world),econ(sh))
 	m.h_select(1)
 	ok("V03 play: upgrade button enabled on the M1 G1",m.panel.upgrade_btn.visible and not m.panel.upgrade_btn.disabled)
@@ -314,7 +322,12 @@ func load_mode() -> void:
 	var g: Dictionary = World.device(s.world,1)
 	eq("V03 play: upgrade saved once, 288 C, field_rev +1",[g["level"],coins-World.coins_uC(s.world),s.world["fields"][0]["field_rev"],s.store.seq_hw,m.notice],
 		[1,cat.kinds["G1"]["upgrade_C"][0]*Dec.UC_PER_C,rev+1,seq0+1,"本座升级已保存"])
+	var sh_pre_upgrade: Dictionary = sh
 	sh = Commands.upgrade(cat,sh,1,0)["world"]
+	# FT-06 (decision 2026-10-21 Q1/Q2) model-reference parity: the model world also takes the one
+	# command progress call Session._progress makes after every successful command (session.gd:306),
+	# so tutorial.facts.upgrade_seen (and any other command-truth fact) is set on both sides alike.
+	ok("V03 play: model upgrade progress",ProgressV03.advance_candidate(cat,sh_pre_upgrade,sh,{"kind":"command","cmd":"upgrade"})["ok"])
 	eq("V03 play: upgrade equals the model",econ(s.world),econ(sh))
 	steps.append({"step":"upgrade G1 0->1","t":s.world["t"],"coins_before_uC":coins,"coins_after_uC":s.world["coins_uC"],"seq":s.store.seq_hw})
 	seq0 = s.store.seq_hw
@@ -325,7 +338,9 @@ func load_mode() -> void:
 	eq("V03 play: L2 refusal no save",s.store.seq_hw,seq0)
 	r = s.submit("priority",["F01","sale"])
 	ok("V03 play: sale priority accepted",r["ok"],r)
+	var sh_pre_prio2: Dictionary = sh
 	sh = Commands.set_priority(sh,"F01","sale")["world"]
+	ok("V03 play: model sale-priority progress",ProgressV03.advance_candidate(cat,sh_pre_prio2,sh,{"kind":"command","cmd":"priority"})["ok"])
 	n = 0
 	while World.device(sh,1)["status"] == "ok" and n < 2000:
 		sh = mref(sh,1)
@@ -343,7 +358,9 @@ func load_mode() -> void:
 	var fee: int = cat.repair_fee_C("G1",1,false)
 	eq("V03 play: L1 normal repair paid once",[g["repair"],coins-World.coins_uC(s.world)],
 		[{"kind":"normal","end_t":t_rep+cat.repair_duration_s("G1",false),"paid_C":fee},fee*Dec.UC_PER_C])
+	var sh_pre_repair: Dictionary = sh
 	sh = Commands.repair(cat,sh,1,"normal_expired")["world"]
+	ok("V03 play: model repair progress",ProgressV03.advance_candidate(cat,sh_pre_repair,sh,{"kind":"command","cmd":"repair"})["ok"])
 	eq("V03 play: repair equals the model",econ(s.world),econ(sh))
 	tick(cat.repair_duration_s("G1",false)+1)
 	sh = mref(sh,cat.repair_duration_s("G1",false)+1)
@@ -353,12 +370,16 @@ func load_mode() -> void:
 	steps.append({"step":"repair L1 normal","fee_C":fee,"t_start":t_rep,"t":s.world["t"],"device":g.duplicate(true)})
 	r = s.submit("paused",["F01",true])
 	ok("V03 play: pause F01",r["ok"],r)
+	var sh_pre_pause: Dictionary = sh
 	sh = Commands.field_switch(cat,sh,"F01","paused",true)["world"]
+	ok("V03 play: model pause progress",ProgressV03.advance_candidate(cat,sh_pre_pause,sh,{"kind":"command","cmd":"paused"})["ok"])
 	tick(3)
 	sh = mref(sh,3)
 	r = s.submit("paused",["F01",false])
 	ok("V03 play: resume F01",r["ok"],r)
+	var sh_pre_resume: Dictionary = sh
 	sh = Commands.field_switch(cat,sh,"F01","paused",false)["world"]
+	ok("V03 play: model resume progress",ProgressV03.advance_candidate(cat,sh_pre_resume,sh,{"kind":"command","cmd":"paused"})["ok"])
 	eq("V03 play: pause 3 s equals the model",econ(s.world),econ(sh))
 	seq0 = s.store.seq_hw
 	r = s.submit("auto_maint",["F01",true])
```

Product diff vs HEAD (`f62fd71d`): **empty** — no product file touched this phase (confirmed by
`git diff --name-only HEAD -- src/formal assets/formal content project.godot export_presets.cfg
formal_main.tscn` returning nothing, re-checked immediately before and after the edit).

### 11.2 r4 run setup

- New run root (fresh, not reused): `docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4/`.
- `drivers/ft0405_run.py` derived from r3's driver via a new ephemeral script,
  `tests/formal/ft0405_closeout_prepare_r4.py`, with exactly three textual changes from r3's copy:
  (a) the watchdog deadline, to `2026-10-28T01:10:00+08:00` (this phase's own 3h cap); (b) the
  `prepare`-time `base_diff` assertion, from `== []` to `== ['src/formal/model/operating_step.gd']`,
  because by r4 that one authorized product fix is already part of committed HEAD (unlike r2/r3 where
  it was still an uncommitted overlay on an unchanged HEAD) — this is a correction to match reality,
  not a loosening of the check (the file list it allows is unchanged, still exactly one named file);
  (c) the matching `product_state.diff_vs_source` assertion, from `== ['src/formal/model/operating_step.gd']`
  to `== []`, for the same reason (the working tree now equals HEAD on product paths exactly, since
  the fix is committed). Both assertions were verified to match actual committed state before relying
  on them (§11.1 "Product diff" line above).
- Fresh `fixed-input.json`/`overlay.json`/`protected-before.json`/`inputs/` built against
  `snapshot_commit f62fd71d` (current HEAD), not copied from r3. `overlay.json`'s 5 hashes: 4 are
  byte-identical to r3's (`operating_step.gd`, `ft05_runner.gd`, `ft05_v09_runner.gd`,
  `ft05_s1_job_runner.gd` — none of these changed since r3), 1 differs
  (`ft05_v03_runner.gd`: r3 `791102e5...`, r4 `e10e2bb9...`, reflecting the two-part fix above).
- `prepare HEAD` ran and **PASSED**: `source-identity.json` →
  `product_diff_vs_base: ["src/formal/model/operating_step.gd"]` (correctly non-empty now that the fix
  is committed), 168 source-equal files, 742 texture caches bound, HOME canary pass, no engine process
  running before or after.
- V03 M1/demo inputs re-verified hash-checked and unchanged (`v03_inputs.check.unchanged: true`,
  5 files) — identical fixture as r3, per dispatch (not regenerated).
- No engine process was running at any point before `prepare` or after any job finished (checked via
  `ps aux | grep -i -E "godot|energy|ef-p5-test"` before/after every single job below, every check
  returned clear).

### 11.3 The 7 rerun jobs — all PASS

Ran `parse-v03` (compile check) first, then `v03load` alone, then (after `v03load` PASS) `parse-v09`,
`parse-s1job`, and the remaining 6 jobs, per the authorized order.

| job | pass | checks | failures | wall_s |
|---|---|---|---|---|
| parse-v03-01 | true | — (compile only) | 0 | — |
| v03load-01 | **true** | 100 | **0** | 86.85 |
| parse-v09-01 | true | — (compile only) | 0 | — |
| v03demo-01 | true | 45 | 0 | 3.42 |
| v03reject-01 | true | 172 | 0 | 4.64 |
| v03reopen-01 | true | 19 | 0 | 3.93 |
| parse-s1job-01 | true | — (compile only) | 0 | — |
| s1v09afford-01 | true | 43 | 0 | 7.91 |
| v09mafford-01 | true | 12 | 0 | 69.00 |
| v09pump-01 | true | 10 | 0 | 3.63 |

`v03load`'s prior 8 failures (§5.3) are **all resolved**: the two ach-exact assertions now match (17
vs 17) and the six econ-equality assertions (`upgrade`/`run to expiry`/`repair`/`after repair`/
`pause 3 s`/`unsaved tail`) now pass, confirming the progress-call insertions correctly cascade through
the rest of the "play" sequence as anticipated (§ "Important Context" in the prior working notes). No
stderr errors, no watchdog firing, no script-error stop, defaults/watched-paths identical
before/after, inputs unchanged, for every one of the 10 result files (7 run jobs + 3 compile parses).

### 11.4 Carried-forward results (r3's 49 PASS jobs, not rerun)

Per authorization, r3's 49 already-PASS jobs were **not rerun**. `carried-results.json` (in the r4 run
root) records, for each of the 46 result-file slots not superseded by a fresh r4 rerun (49 r3 PASS
jobs minus the 3 — `parse-v03`, `parse-s1job`, `parse-v09` — whose compile gate had to be refreshed in
r4 because their job labels are also part of this phase's 7-job + 3-parse rerun set):

- `r3_result_path` / `r3_result_sha256`: the exact r3 evidence file and its hash, unmodified, read-only.
- `r3_status`: r3's recorded status string (all `PASS` or `PASS (compile only)`).
- `runner`: the `.gd` runner file that job/parse exercises.
- `runner_sha256`: current SHA-256 of that runner file.
- `depends_on_ft05_v03_runner: false` for every one of the 46 entries — confirmed by cross-referencing
  r3's own `fixed-input.json` job/parse→runner map; none of the 46 carried slots route through
  `tests/formal/ft05_v03_runner.gd` (the only file this phase edited), so none of them could possibly
  be affected by this phase's change.

r3's `v03load-01-result.json` (the one genuine FAIL) is **explicitly excluded** from
`carried-results.json` and is **not** represented as PASS anywhere in r4; its replacement is the fresh,
independently-measured r4 `v03load-01-result.json` (§11.3), which is a new real measurement, not a
relabeling of the old failure.

### 11.5 Combined-final summary (all 56 result slots)

`combined-final-summary.json` (in the r4 run root) merges the 46 carried entries with the 10 fresh r4
entries (7 run jobs + 3 refreshed compile parses) and cross-checks against r4's own `fixed-input.json`
"expected" universe (56 entries: 47 jobs + 9 parses):

- `total_result_slots: 56`, `expected_count: 56`, `missing_from_combined: []`,
  `unexpected_in_combined: []`, `overlap_between_carried_and_fresh: []` — exact 1:1 coverage, no gaps,
  no double-counting.
- `carried_count: 46`, `fresh_r4_count: 10` (46 + 10 = 56).
- `pass_count: 56`, `fail_count: 0`.
- `r3_v03load_fail_not_carried_forward: true` (explicit programmatic check: the old FAIL is absent from
  `carried-results.json` **and** the fresh r4 entry for that same slot is a genuine `PASS`).
- **`pass: true`.**

This is a real, computed result (not asserted) — all 56 of FT-04/05's tracked model/session/parse jobs
now PASS: 46 carried unchanged from r3 (byte-identical evidence, untouched), 7 freshly rerun this
phase (all now PASS, including the previously-broken `v03load`), 3 compile-parses refreshed as a
consequence of being in the same job-label set.

Caveat: this count (56) is the universe r2/r3/r4 have tracked as FT-04/05's "outside the K4a/K4b set"
jobs per the driver's own docstring; it is not independently re-derived from first principles in this
phase (that derivation work is r2/r3's, unchanged here). "56/56 PASS" describes this tracked set only,
not an unbounded claim of total FT-04/05 coverage.

### 11.6 Protection: real `pass: true`

r3's `protection-result.json` lacked a `pass` key, which caused the `final` gate's default-fallback
string (`'FAIL; preparation aborted'`) to apply to it in `final-integrity-complete.json`'s `results`
map — not because protection was actually re-judged and failed (§7 of the r3 report already noted the
analogous r2 ambiguity; r3 repeated the omission for its own `protection-result.json`). This phase's
`tests/formal/ft0405_closeout_prepare_r4.py protect` subcommand fixes this directly: it computes and
writes an explicit boolean `pass` field.

`protection-result.json` (r4, full content):

```json
{
  "old_evidence_mtime_clean": true,
  "old_evidence_method": "mtime scan only (see old-evidence-mtime-check.json); full rehash not run (398k+ files, times out interactively) -- declared limitation, carried from r2/r3.",
  "protected_count": 1631,
  "protected_changed": [],
  "authorized_product_slice": "src/formal/model/operating_step.gd",
  "pass": true
}
```

- 1631 protected files (r2's reference list, same set as r3) re-hashed fresh: **0 changed**.
- Old-evidence check: same declared mtime-based proxy as r2/r3 (`find docs/verification/evidence
  -type f -newer <r4's fixed-input.json>`, excluding the r4 run directory and its HOME-canary
  sibling) — **0 files** modified since r4's `prepare` ran. This remains an explicitly declared
  limitation: a full content-hash rehash of the 398k+-file evidence tree was not attempted (impractical
  interactively, same as r2/r3); the mtime proxy is weaker (does not detect a touch-then-restore or a
  write that preserves mtime) and is stated as such, not presented as equivalent to a full rehash.
- `pass: true and` is computed from both checks (`old_evidence_mtime_clean and not protected_changed`),
  not hand-set.

### 11.7 Unresolved risks / limitations carried into r4

- **Old-evidence full-tree rehash still not performed** (398k+ files) — mtime-based proxy only,
  declared above and in r2/r3's own reports. A sufficiently adversarial or bugged process that modifies
  a file's content while preserving its mtime would not be caught by this check.
- **`carried-results.json`'s 46 entries are not independently re-executed in r4** — their correctness
  rests on (a) r3's own evidence being genuine (already reviewed as part of r3's prior PM/coordinator
  review path) and (b) the `depends_on_ft05_v03_runner: false` cross-check being accurate, which was
  derived mechanically from r3's `fixed-input.json` job→runner map, not from re-reading every runner's
  source. This is the explicitly authorized "do not rerun r3's 49 PASS jobs" scope for this phase, not
  an oversight.
- **The "56/56 PASS" figure is scoped to the tracked FT-04/05-outside-K4a/K4b job universe** as defined
  by the pinned driver (`JOBS`/`PARSES` dicts) — it is not a claim that every conceivable FT-04/05 test
  surface has been exercised (Windows, first-player/tutorial-first-run UX, performance: all still
  "not performed, not claimed", per §9 above, unchanged by this phase).
- **This phase's fix was scoped to exactly the two authorized edits** (§11.1); no economic-column diff
  or new product defect was found during this rerun, so no "stop and report blocked" trigger applied.
  No product file (`src/formal/...`) was touched this phase — the only product change in this lane
  remains the single, already-committed `operating_step.gd` `forecast_key` fix from earlier sessions.
- **Status is "review", not "accepted"** — this document and the author of this phase do not
  self-declare acceptance; PM first-review (per dispatch, opencode `concertcalendar/gpt-6-astra`) and
  coordinator final-review (OpenCode) remain required before any closure claim, per dispatch §五.

### 11.8 r4 commit

Commit SHA, author, and branch recorded in the handoff document
(`docs/handoff/handoff-ft06-ft04-05-lane-closeout-20261027.md`, "## r4 增量修复" section, which was
completed as part of this same phase — see that file for `677747b7`, parent `f62fd71d`, and the r4 run
details). No push, no PR, no merge performed by this phase, per authorization scope.

### 11.9 PM first-review disposition and docs/tools-only follow-up (2026-10-28)

PM first-review was completed (agent-substituted: Claude Opus, provider `concertcalendar`, model
`claude-opus-5-5`, standing in for Codex/GPT which were blocked by `usage_limit_reached`; see
`R/research/2026-10-27-FT06-FT04-05-lane-closeout-pm-review.md`). Conclusion:
**pass-with-limitations**, P1=0, P2=2, P3=7. Both P2 items and all applicable P3 items were addressed
in a subsequent docs/tools-only commit (on top of `677747b7`, no Godot rerun, no `.gd` file edited):

- **P2-1** (handoff claimed an r4 section that didn't exist; §11.8 above referenced it): closed by
  adding the full "## r4 增量修复" section to the handoff document (commit `677747b7`, r4 run path,
  7 job results, 3 parse results, combined 56/56, protection pass, unverified items, suggested status
  `accepted-limited`) and updating this §11.8 to point at it.
- **P2-2** (`combined-final-summary.json`/`carried-results.json` had no committed generation script):
  closed by adding a `combine` subcommand to `tests/formal/ft0405_closeout_prepare_r4.py`. It rebuilds
  both files purely from the r3/r4 run directories and the current working-tree runner SHAs, writing to
  a caller-supplied output directory (never overwriting committed evidence). Verified to reproduce the
  committed files' JSON content exactly (`json.load(a) == json.load(b)` → `True` for both files).
  Recompute command:
  ```
  python3 tests/formal/ft0405_closeout_prepare_r4.py combine \
    docs/verification/evidence/ft06/run-20261027T115604Z-ft0405-closeout-r3 \
    docs/verification/evidence/ft06/run-20261027T143225Z-ft0405-closeout-r4 \
    <output-dir>
  ```
- **P3 corrections applied** (see inline fixes at §2, §5.2, §5.5 below): `.uid` sidecar noise note,
  numstat baseline clarification, dispatch "5 files" note, §5.2/§5.5 count corrections, "22 NOT RUN"
  scope clarification, mtime-proxy limitation (already declared in §7, reaffirmed here).
- **P3 item explicitly NOT fixed this phase**: `tests/formal/ft05_v03_runner.gd` lines 203–204's
  "G1 surplus is wasted" / "no waste" comment contradiction (PM review P3-2). Editing those comment
  lines would change the file's SHA and therefore the r4 overlay/source identity that this evidence
  tree is pinned to — doing so here would retroactively invalidate the already-committed r4 run without
  actually rerunning it. This is registered as a known, comment-only, no-behavioral-impact P3 item,
  deferred to a future phase that is authorized to rerun the engine.

This 11.9 note and the inline P3 corrections do not reopen or re-litigate §§1-10 or §11.1-11.7; they
only correct documentation accuracy and close the two P2 gaps per PM first-review's explicit guidance
(review §4: "执行者先补一个 docs/tools-only 提交"). This remains **pass-with-limitations → docs fixed**,
not a closure declaration; coordinator final-review is still required.
