# C7 maintenance routing integration

Maintenance assessment gathered and routed the full field although it consumed only network presence and capped customer demand. The reviewed change computes those two values directly, preserving device order, phase, demand limits, full Tick validation, repair choices, save ordering and recovery semantics.

Only `src/formal/model/operating_step.gd` changes from the r1 checkpoint. Two independent read-only reviews covered the candidate and final integration; the coordinator also read the source and reports. Implementation and review were separate. The source mapping records exact before/after hashes.

Validation: 13 serial headless processes exited 0; all five recovery outputs match the reviewed C7 outputs byte-for-byte, targeted S1 1121/0, context differential 19014/0, and six fault suites 176/247/97/92/351/74 checks with zero failures. Product and fixed runtime match across 2484 files; 418 raw evidence files were independently rehashed. Evidence remains in the research workspace under research/2026-11-15-acceptance-fixes/implementation/integrated-r2 and audit/integrated-r2-recovery-review.

Limited acceptance only. The 8h integration run took 9.366 seconds, exceeding the 3-second target; this was not a fresh controlled performance comparison. Historical dense S1 timeout and fixture-anchor mismatch remain open. Copy, geometry and COVER choices were not integrated. Native/Windows/first-player checks, final approval, merge and release remain open. PR16 remains draft and Issue15 remains open.
