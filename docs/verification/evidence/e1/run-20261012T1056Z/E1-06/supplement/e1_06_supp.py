# E1-06 supplement: pairs the driver table did not enumerate + fix-option arithmetic.
# Colours copied from src/p5_theme.gd PALETTE / MATERIAL at f4e899a (lines 5-10); WCAG 2.x relative luminance.
import json
def lin(c):
    c = c / 255
    return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
def rgb(h):
    h = h.lstrip('#'); return [int(h[i:i + 2], 16) for i in (0, 2, 4)]
def L(c):
    r, g, b = c; return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
def over(f, b, a):
    return [round(f[i] * a + b[i] * (1 - a)) for i in range(3)]
def cr(a, b):
    x, y = sorted([L(a), L(b)], reverse=True); return round((x + 0.05) / (y + 0.05), 2)
P = {"day": {"ink": "#23312e", "muted": "#64726d", "soft": "#dbe6f1", "warning": "#8c4d08", "warnsoft": "#fff3dd",
             "danger": "#a83736", "dangerSoft": "#fff0ed", "accent": "#315e9a", "ground": "#bcc8b6"},
     "night": {"ink": "#e9edf3", "muted": "#a3afbe", "soft": "#303f54", "warning": "#edbc75", "warnsoft": "#382e22",
               "danger": "#ef9893", "dangerSoft": "#3e2a2c", "accent": "#91b7ed", "ground": "#35434a"}}
out = {}
for m, p in P.items():
    r = {}
    # AlertCard InfoCard variant (p5_main.gd:694 other-field-only alerts): WarnTitle + AuxLabel(ink) on soft.
    r["WarnTitle/InfoCard (AlertCard, other-field only)"] = cr(rgb(p["warning"]), rgb(p["soft"]))
    r["AuxLabel(ink)/InfoCard (AlertCard + Settlement busy card)"] = cr(rgb(p["ink"]), rgb(p["soft"]))
    r["AuxLabel(ink)/WarnCard"] = cr(rgb(p["ink"]), rgb(p["warnsoft"]))
    r["AuxLabel(ink)/DangerCard"] = cr(rgb(p["ink"]), rgb(p["dangerSoft"]))
    r["MutedLabel/InfoCard (theme-only, no product instance)"] = cr(rgb(p["muted"]), rgb(p["soft"]))
    g = rgb(p["ground"]); a = rgb(p["accent"])
    for al in (0.8, 0.9, 1.0):
        r["valid border accent a=%.1f vs plain ground" % al] = cr(over(a, g, al), g)
    out[m] = r
print(json.dumps(out, ensure_ascii=False, indent=1))
