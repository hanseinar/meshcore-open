#!/usr/bin/env python3
"""LA8DKA: checks lib/l10n/app_nb.arb (Norwegian Bokmål) against app_en.arb.

Errors (exit code 1):
  - a key that is not in app_en.arb
  - placeholders that differ from the English text ({name}, {count} ...)
  - ICU plural/select forms whose argument, kind or cases differ
  - unbalanced braces
  - words the glossary rules out (flood is kept as "flood", advert as
    "advert", airtime is "sendetid" and so on)
  - an em dash, which the LA8DKA texts do not use

Prints how many of the English texts have a Norwegian text, by key prefix.

Usage: python3 scripts/la8dka/check_nb_arb.py [--missing PREFIX]
"""

import argparse
import json
import os
import re
import sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
L10N = os.path.join(HERE, "..", "..", "lib", "l10n")

# Words that came out wrong in the NorMistral trial and must not appear.
FORBIDDEN = {
    r"\bflom": "flood skal stå som flood",
    r"\bannonse": "advert skal stå som advert",
    r"tid i lufta": "airtime er sendetid",
    r"\bmatche": "anglisisme, bruk passe/stemme",
    r"\bchatter\b": "bruk samtaler",
    "\u2014": "tankestrek (em dash) brukes ikke",
}

ICU = re.compile(r"\{\s*(\w+)\s*,\s*(plural|select|selectordinal)\s*,")


def top_level_placeholders(text):
    """Names of {name} placeholders outside ICU case bodies, plus ICU args."""
    names = []
    depth = 0
    i = 0
    while i < len(text):
        c = text[i]
        if c == "{":
            m = re.match(r"\{\s*(\w+)\s*(?:,|\})", text[i:])
            if m and depth == 0:
                names.append(m.group(1))
            depth += 1
        elif c == "}":
            depth -= 1
        i += 1
    return sorted(names)


def used_placeholders(text, names):
    """Which of the given placeholder names appear as {name} anywhere."""
    return sorted(n for n in names if "{" + n + "}" in text or re.search(r"\{\s*" + n + r"\s*,", text))


def icu_shape(text):
    """(argument, kind, sorted case selectors) for every ICU form."""
    shapes = []
    for m in ICU.finditer(text):
        arg, kind = m.group(1), m.group(2)
        i = m.end()
        depth = 1
        cases = []
        sel = ""
        while i < len(text) and depth > 0:
            c = text[i]
            if c == "{":
                if depth == 1:
                    cases.append(sel.strip())
                    sel = ""
                depth += 1
            elif c == "}":
                depth -= 1
            elif depth == 1:
                sel += c
            i += 1
        shapes.append((arg, kind, tuple(sorted(cases))))
    return sorted(shapes)


def balanced(text):
    depth = 0
    for c in text:
        depth += c == "{"
        depth -= c == "}"
        if depth < 0:
            return False
    return depth == 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--missing", help="list English keys without Norwegian for this prefix")
    args = ap.parse_args()

    with open(os.path.join(L10N, "app_en.arb"), encoding="utf-8") as f:
        en = json.load(f)
    with open(os.path.join(L10N, "app_nb.arb"), encoding="utf-8") as f:
        nb = json.load(f)

    errors = []
    if nb.get("@@locale") != "nb":
        errors.append("@@locale must be nb")
    en_keys = [k for k in en if not k.startswith("@")]
    for key, text in nb.items():
        if key.startswith("@"):
            continue
        if key not in en:
            errors.append(f"{key}: not in app_en.arb")
            continue
        src = en[key]
        if not balanced(text):
            errors.append(f"{key}: unbalanced braces")
            continue
        if top_level_placeholders(src) != top_level_placeholders(text):
            errors.append(
                f"{key}: placeholders {top_level_placeholders(text)}, "
                f"English has {top_level_placeholders(src)}"
            )
        meta = en.get("@" + key)
        names = set(top_level_placeholders(src))
        if isinstance(meta, dict):
            names |= set(meta.get("placeholders", {}))
        if used_placeholders(src, names) != used_placeholders(text, names):
            errors.append(
                f"{key}: uses {used_placeholders(text, names)}, "
                f"English uses {used_placeholders(src, names)}"
            )
        if icu_shape(src) != icu_shape(text):
            errors.append(f"{key}: plural/select form differs from English")
        for pattern, why in FORBIDDEN.items():
            if pattern == "\u2014" and src.strip() == "\u2014":
                continue  # the dash that marks a missing value
            if re.search(pattern, text, re.IGNORECASE):
                errors.append(f"{key}: {why}: {text!r}")

    done = Counter(k.split("_")[0] for k in en_keys if k in nb)
    total = Counter(k.split("_")[0] for k in en_keys)
    n_done = sum(done.values())
    print(f"Norwegian: {n_done} of {len(en_keys)} texts")
    full = sorted(p for p in total if done[p] == total[p])
    part = sorted(p for p in total if 0 < done[p] < total[p])
    print(f"Complete: {', '.join(full) or '-'}")
    if part:
        print("Partly: " + ", ".join(f"{p} {done[p]}/{total[p]}" for p in part))
    if args.missing:
        for k in en_keys:
            if k.split("_")[0] == args.missing and k not in nb:
                print(f"  missing {k}: {en[k]!r}")

    for e in errors:
        print("ERROR " + e)
    print(f"{len(errors)} errors")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
