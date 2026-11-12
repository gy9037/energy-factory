p="tests/formal/ft10_12slot_runner.gd"
s=open(p,encoding="utf-8").read()
a='''## R9g14b8 B2: true when `a` is drawn after `b` (later in tree order; neither contains the other).
func b8_drawn_after(a: Node, b: Node) -> bool:'''
b='''## R9g14b8 B2: the lowest common ancestor of two nodes.
func b8_common(a: Node, b: Node) -> Node:
	var n: Node = a
	while n != null and not (n == b or n.is_ancestor_of(b)):
		n = n.get_parent()
	return n


## R9g14b8 B2: true when `a` is drawn after `b` (later in tree order; neither contains the other).
func b8_drawn_after(a: Node, b: Node) -> bool:'''
assert s.count(a)==1; s=s.replace(a,b)
a='''## clipping ancestors, minus the controls drawn over it (later in tree order, visible, neither its ancestor nor inside
## it; buttons / labels / panels) across at least half its width, from the edge they cover.'''
b='''## clipping ancestors, minus its sibling controls drawn over it (later in tree order, visible, neither its ancestor nor
## inside it; buttons / labels / panels; sharing an ancestor below the main window — a separate full-window layer such
## as an information page or a modal over the whole window is not a sibling of the area) across at least half its
## width, from the edge they cover.'''
assert s.count(a)==1; s=s.replace(a,b)
a='''		if c == sc or sc.is_ancestor_of(c) or c.is_ancestor_of(sc) or not b8_drawn_after(c, sc):
			continue
		var cr := b8_clipped(c)'''
b='''		if c == sc or sc.is_ancestor_of(c) or c.is_ancestor_of(sc) or not b8_drawn_after(c, sc):
			continue
		var lca := b8_common(c, sc)
		if lca == null or lca == fm or lca.is_ancestor_of(fm):
			continue
		var cr := b8_clipped(c)'''
assert s.count(a)==1; s=s.replace(a,b)
open(p,"w",encoding="utf-8").write(s)
