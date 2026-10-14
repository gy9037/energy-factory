import sys

# usage: fmut.py <session.gd> <index> -- mutants of the F04-FULL-01/02 fix (0726aa2), in place (back up first).
# Each mutant is a list of (old, new) replacements; every old must occur exactly once.
NOTE = "\tif world.get(\"catchup\") != null and w[\"catchup\"] == null:\n\t\treport_new = true\n"
COMMIT = "\tvar c: Dictionary = store.commit(w)\n\tif not c[\"ok\"]:\n"
GUARD = "\tif c[\"wall_consumed_ms\"] > Dec.MAX_JSON_INT:\n\t\t_fault(\"内部校验失败：int wall_consumed_ms\")\n\t\treturn\n"
BATCH_END = "\tif not _save_checked(b):\n\t\treturn false\n\tchanged.emit()"
MUTS = [
    # 0 revert F04-FULL-01: notice only on the first commit path of the last batch (e9aaa27 behaviour)
    [(NOTE + "\t_published(c)", "\t_published(c)"),
     (BATCH_END, "\tif not _save_checked(b):\n\t\treturn false\n\tif last:\n\t\treport_new = true\n\tchanged.emit()")],
    # 1 revert F04-FULL-02: no anchor guard (e9aaa27 behaviour)
    [(GUARD, "")],
    # 2 notice raised before the commit (uncommitted report announced; also on a failed commit)
    [(NOTE + "\t_published(c)", "\t_published(c)"), (COMMIT, NOTE + COMMIT)],
    # 3 anchor clamped to 2^53-1 instead of a failed assertion
    [(GUARD, "\tif c[\"wall_consumed_ms\"] > Dec.MAX_JSON_INT:\n\t\tc[\"wall_consumed_ms\"] = Dec.MAX_JSON_INT\n")],
    # 4 guard off by one: exactly 2^53-1 refused
    [("c[\"wall_consumed_ms\"] > Dec.MAX_JSON_INT", "c[\"wall_consumed_ms\"] >= Dec.MAX_JSON_INT")],
    # 5 notice on every commit without an open job (online save points raise it again)
    [("if world.get(\"catchup\") != null and w[\"catchup\"] == null:", "if w[\"catchup\"] == null:")],
]
path, idx = sys.argv[1], int(sys.argv[2])
assert path.endswith("session.gd"), path
src = open(path).read()
for old, new in MUTS[idx]:
    assert src.count(old) == 1, ("mutation anchor not unique/absent", idx, src.count(old), old[:60])
    src = src.replace(old, new)
open(path, "w").write(src)
print("mutated session.gd", idx, "replacements", len(MUTS[idx]))
