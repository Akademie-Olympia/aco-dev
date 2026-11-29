#!/usr/bin/env python3
"""Check a native app's translations: every tr!("…") text needs a msgid in po/<lang>.po.

Usage: tools/i18n-check.py repos/aco-files [de]
Reports missing translations (text used in the code but not in the PO file) and
stale ones (in the PO file but no longer used). Exit status 1 when something is missing.
"""
import re
import sys
from pathlib import Path

CALL = re.compile(r'(?<![A-Za-z_])tr!\(\s*"((?:[^"\\]|\\.)*)"')
# ntr("one", "many", n) and app helpers built on it (aco-files: counted).
NTR = re.compile(r'(?<![A-Za-z_])(?:ntr|counted)\(\s*"((?:[^"\\]|\\.)*)"')


def unescape(text):
    return bytes(text, "utf-8").decode("unicode_escape").encode("latin-1").decode("utf-8")


def msgids(po):
    """All msgids, and those marked "#. dynamic" (translated at run time, not via tr!)."""
    ids, dynamic, current, active, marked = set(), set(), [], False, False
    for line in po.read_text().splitlines():
        line = line.strip()
        if line.startswith("#.") and "dynamic" in line:
            marked = True
            continue
        if line.startswith("msgid ") and marked:
            dynamic.add(unescape(line[6:].strip()[1:-1]))
            marked = False
        if line.startswith("msgid "):
            if current:
                ids.add("".join(current))
            current, active = [line[6:].strip()[1:-1]], True
        elif line.startswith('"') and active:
            current.append(line[1:-1])
        else:
            if line.startswith(("msgstr", "msgid_plural", "#")) and current:
                ids.add("".join(current))
                current = []
            active = False
    if current:
        ids.add("".join(current))
    return {unescape(i) for i in ids if i}, dynamic


def main():
    repo = Path(sys.argv[1])
    language = sys.argv[2] if len(sys.argv) > 2 else "de"
    used = set()
    for source in sorted((repo / "src").rglob("*.rs")):
        # Ignore comments (doc examples) and the macro definition itself.
        text = "\n".join(l for l in source.read_text().splitlines()
                         if not l.lstrip().startswith("//") and "macro_rules!" not in l)
        used |= {unescape(m) for m in CALL.findall(text)}
        used |= {unescape(m) for m in NTR.findall(text)}
    po = repo / "po" / f"{language}.po"
    known, dynamic = msgids(po) if po.exists() else (set(), set())
    missing, stale = sorted(used - known), sorted(known - used - dynamic)
    for text in missing:
        print(f"missing: {text!r}")
    for text in stale:
        print(f"stale:   {text!r}")
    print(f"{repo.name}: {len(used)} texts, {len(missing)} missing, {len(stale)} stale ({po})")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
