# Additional acceptance fixes — integrated r1

The current operating clock now agrees with OPS current-market rows while settled records retain their own historical intervals. Moving a draft device uses the planning legend. OPS market facts precede supply flow so the demand multiplier stays visible with alerts. Operation buttons apply read-only/stale/blocked gates immediately on opening the page.

Offline recovery preserves per-tick semantics and persistence: C5r2 accumulates observations directly; C6 caches only complete canonical flow input and returns detached results. Original reference paths and existing fault hooks remain. Independent review found no required fixes within the documented valid-input scope. The CPU experiments are partial improvements, not compliance with the 3-second mount-to-ready target.

Fixed combined source: 2484 source/test/content/asset files match the local integration snapshot. Display 1751, OPS 732 and state 162 checks pass. The five recovery outputs (2h, 8h, broken, cap and budget zero) are byte-identical to the reviewed C6 candidate. Source changes and before/after SHA256 values are listed in integrated-r1-source-mapping.json.

Overall needs-fix remains. Geometry and eight copy adjustments await explicit owner choices and are absent from this commit. COVER diagnosis produced 20 failing states out of 72; passing diagnostic execution checks are not coverage acceptance. Native focus, Windows and first-player gates remain open. No merge or release approval is implied. Local absolute paths in review reports locate the original evidence; raw large images remain local.
