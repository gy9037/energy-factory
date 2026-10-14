import sys

# usage: adapt_probe.py <reviewer session_probes.gd> <out .gd>
# The only change: the data root, a const pointing into the reviewer's temp dir, becomes a var set from
# --scratch=<abs dir>, so reruns write to their own scratch dirs. Probe logic and output are unchanged.
src = open(sys.argv[1]).read()
old_root = 'const ROOT := "/private/tmp/ft04-full-independent-a3pwo0sd"\n'
old_args = '\t\tif arg.begins_with("--out="):\n\t\t\tout = arg.substr(6)\n'
assert src.count(old_root) == 1 and src.count(old_args) == 1
src = src.replace(old_root, 'var ROOT := ""\n')
src = src.replace(old_args, old_args + '\t\telif arg.begins_with("--scratch="):\n\t\t\tROOT = arg.substr(10)\n')
open(sys.argv[2], "w").write(src)
print("adapted", sys.argv[2])
