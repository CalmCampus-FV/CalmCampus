#!/usr/bin/env python3
"""Checks appstore/listing.md: Apple's length limits and the CalmCampus and CalmTeams wording rules.

Every "### Field (limit)" heading is followed by a fenced block holding the text for that
field. Keywords count bytes (as App Store Connect does); every other field counts characters.
Run: python3 appstore/check_listing.py [path]  (path must be inside the appstore folder)
"""
import re
import sys
from pathlib import Path

BANNED = [
    # English
    r"detect", r"diagnos", r"predict", r"prevent", r"\bspots?\b", r"\bearly\b", r"burnout",
    r"\bpilot", r"partner", r"customer", r"location", r"no health data", r"won't read",
    # Dutch
    r"voorspel", r"voorkom", r"preventie", r"\bvroeg", r"locatie",
    # French
    r"détect", r"diagnost", r"prédi", r"préven", r"précoce", r"localisation",
]
DASHES = {"\u2013": "en dash", "\u2014": "em dash"}


def blocks(text):
    # The heading is one line and the body runs to the first "\n```" (a tempered token, not a
    # lazy ".*?" under re.S), which keeps backtracking bounded (Sonar python:S8786).
    pattern = re.compile(
        r"^### ([^\n]+?) \((\d+)(?: bytes)?\)\n```\n((?:(?!\n```).)*)\n```", re.M | re.S
    )
    for match in pattern.finditer(text):
        field, limit, body = match.group(1), int(match.group(2)), match.group(3)
        line = text.count("\n", 0, match.start()) + 1
        yield field, limit, body, line, "bytes" in match.group(0).splitlines()[0]


def main():
    folder = Path(__file__).resolve().parent
    path = Path(sys.argv[1] if len(sys.argv) > 1 else folder / "listing.md").resolve()
    if not path.is_relative_to(folder):
        sys.exit(f"check_listing.py: {path} is outside {folder}; give a file in the appstore folder")
    text = path.read_text(encoding="utf-8")
    problems = []
    for char, name in DASHES.items():
        if char in text:
            problems.append(f"{path.name}: contains an {name}")
    lowered = text.lower()
    for word in BANNED:
        for match in re.finditer(word, lowered):
            line = lowered.count("\n", 0, match.start()) + 1
            problems.append(f"{path.name}:{line}: banned wording '{match.group(0)}'")
    count = 0
    for field, limit, body, line, in_bytes in blocks(text):
        count += 1
        size = len(body.encode("utf-8")) if in_bytes else len(body)
        unit = "bytes" if in_bytes else "characters"
        status = "ok" if size <= limit else "TOO LONG"
        print(f"{line:4}  {field:<22} {size:5} / {limit} {unit}  {status}")
        if size > limit:
            problems.append(f"{path.name}:{line}: {field} is {size} {unit}, limit {limit}")
        if field.startswith("Keywords"):
            words = body.split(",")
            if any(w != w.strip() or not w for w in words):
                problems.append(f"{path.name}:{line}: keywords need no spaces around commas")
            if len(set(words)) != len(words):
                problems.append(f"{path.name}:{line}: a keyword is repeated")
    if count == 0:
        problems.append(f"{path.name}: no fields found")
    for problem in problems:
        print("PROBLEM:", problem)
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
