#!/usr/bin/env python3
"""Writes docs/FEATURES.md: everything that is ticked in docs/NEXT_LIST.md and every "New:" line of CHANGELOG.md. Nothing is written by hand, so the page cannot promise more than the list."""
import re, pathlib
R = pathlib.Path(__file__).resolve().parent.parent
new = {}; ver = ""
for l in (R / "CHANGELOG.md").read_text(encoding="utf8").splitlines():
    if l.startswith("## "): ver = l[3:].split(" ")[0]; new[ver] = []
    elif re.match(r"(New|Changed|Faster): ", l): new[ver].append(l.split(": ", 1)[1])
    elif l.startswith("- ") and ver: new[ver].append(l[2:])
done = []; sec = sub = ""; part = open_ = 0
for l in (R / "docs/NEXT_LIST.md").read_text(encoding="utf8").splitlines():
    if l.startswith("#"): sec = l.lstrip("# ").strip(); sub = ""
    elif re.fullmatch(r"\*\*.*\*\*", l): sub = l.strip("*").strip()
    elif l.startswith("- [x] "):
        t = re.sub(r"\s*\*\*.*\*\*\s*$", "", l[6:]).strip(); k = sec + (": " + sub if sub else "")
        if not done or done[-1][0] != k: done.append((k, []))
        done[-1][1].append(t)
    elif l.startswith("- [~] "): part += 1
    elif l.startswith("- [ ] "): open_ += 1
n = sum(len(x[1]) for x in done)
o = ["# Everything in MAZINDI", "", f"Made by `tools/make_features.py` from the [list](NEXT_LIST.md) and the [change log](../CHANGELOG.md). Of the list, {n} points are done, {part} partly done and {open_} open.", "", "## By version", ""]
for v, L in new.items():
    if L: o += [f"<details><summary><b>{v}</b>: {len(L)} points</summary>", ""] + ["- " + x for x in L] + ["", "</details>", ""]
o += ["## Points of the player's list that are done", ""]
for k, L in done: o += [f"**{k}**", ""] + ["- " + x for x in L] + [""]
(R / "docs/FEATURES.md").write_text("\n".join(o), encoding="utf8"); print(n, part, open_, sum(map(len, new.values())))
