#!/usr/bin/env python3
"""Converts an Xcode .xcresult bundle into SonarQube Generic Test Coverage XML.

Only app sources under ios/CalmCampus/ inside the current repository are reported.
Run from the repository root:
    python3 scripts/xccov-to-sonar.py TestResults.xcresult sonar-coverage.xml
"""
import os
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SOURCE_PREFIX = "ios/CalmCampus/"


def xccov(*args):
    result = subprocess.run(
        ["xcrun", "xccov", "view", "--archive", *args],
        check=True,
        capture_output=True,
        text=True,
    )
    return result.stdout


def app_files(xcresult, root):
    """Yields (absolute path, repo-relative path) for each instrumented app source."""
    for line in xccov("--file-list", xcresult).splitlines():
        path = line.strip()
        if not path:
            continue
        real = os.path.realpath(path)
        if os.path.commonpath([real, root]) != root:
            continue
        relative = os.path.relpath(real, root).replace(os.sep, "/")
        if relative.startswith(SOURCE_PREFIX):
            yield path, relative


def line_hits(output):
    """Yields (line number, hit count) for each executable line of xccov --file output.

    Lines look like "12: 3" (covered), "13: 0" (uncovered) or "14: *" (not executable);
    a covered line may end in " [" and be followed by subrange lines without a colon.
    """
    for line in output.splitlines():
        left, sep, right = line.partition(":")
        if not sep:
            continue
        number = left.strip()
        tokens = right.split()
        if number.isdigit() and tokens and tokens[0].isdigit():
            yield int(number), int(tokens[0])


def inside_repo(argument, root):
    """Resolves a command-line path and refuses one outside the repository.

    The result is absolute, so it can never be read as an xccov option.
    """
    path = Path(argument).resolve()
    if not path.is_relative_to(root):
        sys.exit(f"xccov-to-sonar.py: {path} is outside {root}")
    return str(path)


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: python3 scripts/xccov-to-sonar.py <bundle.xcresult> <output.xml>")
    root = os.path.realpath(os.getcwd())
    xcresult = inside_repo(sys.argv[1], root)
    output = inside_repo(sys.argv[2], root)
    if not (xcresult.endswith(".xcresult") and os.path.isdir(xcresult)):
        sys.exit(f"xccov-to-sonar.py: {xcresult} is not an .xcresult bundle")

    coverage = ET.Element("coverage", version="1")
    files = covered = total = 0
    for path, relative in sorted(app_files(xcresult, root), key=lambda item: item[1]):
        element = ET.SubElement(coverage, "file", path=relative)
        for number, hits in line_hits(xccov("--file", path, xcresult)):
            is_covered = hits > 0
            ET.SubElement(
                element,
                "lineToCover",
                lineNumber=str(number),
                covered="true" if is_covered else "false",
            )
            total += 1
            covered += is_covered
        files += 1

    ET.ElementTree(coverage).write(output, encoding="utf-8", xml_declaration=True)
    percent = 100 * covered / total if total else 0
    print(f"{files} files, {covered}/{total} lines covered ({percent:.1f}%) -> {output}")


if __name__ == "__main__":
    main()
