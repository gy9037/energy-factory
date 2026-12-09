def edit(p, a, b):
    s=open(p,encoding="utf-8").read(); assert s.count(a)==1,(p,a[:40]); s=s.replace(a,b); open(p,"w",encoding="utf-8").write(s)
edit("src/formal/formal_main.gd",
 'const NO_COOLER_WARN := "没有相邻散热设施：运行时热量只升不降。超过 100 热量后，',
 '## R9g14b8 (W2, g01 / g04 / g10): "热量超过 100 后" (was "超过 100 热量后"): the "100 热量" unit left a 3 em line end at\n## 1920@125 / 150 after the b8 number + unit join; measured clean at the six window / scale widths.\nconst NO_COOLER_WARN := "没有相邻散热设施：运行时热量只升不降。热量超过 100 后，')
edit("src/formal/ui/information_shell.gd",
 'rd_terrain.text=R3.cjk("%s。初始可建 %d 格；扩建按顺序逐块开放（%d 段）。%s"',
 'rd_terrain.text=R3.cjk("%s。初始可建 %d 格；扩建分 %d 段，按顺序逐块开放。%s"')
s=open("src/formal/ui/information_shell.gd",encoding="utf-8").read()
s=s.replace('	rd_terrain.text=R3.cjk("%s。初始可建 %d 格；扩建分 %d 段','	# R9g14b8 (W2): "扩建分 N 段，按顺序逐块开放" (was "…逐块开放（N 段）。": a 4-character unbreakable "（3 段）。" left a\n	# 2.1 em line end at 1280@150 on REG-DETAIL / REG-LOCKED / FLOW-ACTIVATE).\n	rd_terrain.text=R3.cjk("%s。初始可建 %d 格；扩建分 %d 段',1)
open("src/formal/ui/information_shell.gd","w",encoding="utf-8").write(s)
edit("src/formal/ui/overview_panel.gd",
 '		end_body.text = R3.cjk("本轮已破产，经营停止%s；设备与场地保持可查看。" % ("（本轮救助已使用）" if aid else ""))',
 '		# R9g14b8 (W2): "，本轮救助已使用" (was "（本轮救助已使用）": "用）；" could not break and left 2.3 em at 1920@125).\n		end_body.text = R3.cjk("本轮已破产，经营停止%s；设备与场地保持可查看。" % ("，本轮救助已使用" if aid else ""))')
edit("src/formal/ui/layout_dialog.gd",
 '		lines.append("单击草稿中的设备选中，或方向键移动格光标、Enter 选中；',
 '		# R9g14b8 (W2): "也可用方向键…" (was "或方向键…": "Enter" moved whole to the next line, 2.2 em end at 1920@150).\n		lines.append("单击草稿中的设备选中，也可用方向键移动格光标、Enter 选中；')
p="tests/formal/ui_r3_s1_runner.gd"
edit(p,'"REG terrain": "平原与河湾。初始可建 110 格；扩建按顺序逐块开放（3 段）。','"REG terrain": "平原与河湾。初始可建 110 格；扩建分 3 段，按顺序逐块开放。')
edit(p,'"STATE-BANKRUPT": "本轮已破产，经营停止（本轮救助已使用）；','"STATE-BANKRUPT": "本轮已破产，经营停止，本轮救助已使用；')
edit(p,'"12SLOT-draft info": "单击草稿中的设备选中，或方向键移动格光标、','"12SLOT-draft info": "单击草稿中的设备选中，也可用方向键移动格光标、')
