"""Set the app version in ios/project.yml and in the committed Xcode project.

Usage: python3 scripts/set_version.py 1.0.2

Writes what `xcodegen generate` would write, so it needs no Mac. CI regenerates the project and fails
if the two ever differ.
"""

import re
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parent.parent / "ios"
SPEC = IOS / "project.yml"
PROJECT = IOS / "CalmCampus.xcodeproj" / "project.pbxproj"


def parts(version: str) -> tuple[int, ...]:
    return tuple(int(part) for part in version.split("."))


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("usage: set_version.py 1.0.2")
    new = sys.argv[1]
    number = r"(?:0|[1-9][0-9]{0,3})"
    if not re.fullmatch(rf"{number}\.{number}\.{number}", new):
        sys.exit("error: the version must be three numbers, such as 1.0.2 (without a v)")

    spec = SPEC.read_text(encoding="utf-8")
    project = PROJECT.read_text(encoding="utf-8")
    current = re.findall(r'^ +MARKETING_VERSION: "([0-9.]+)"$', spec, flags=re.M)
    in_project = set(re.findall(r"\bMARKETING_VERSION = ([0-9.]+);", project))
    if len(current) != 1 or in_project != set(current):
        sys.exit(f"error: expected one version, found {current} in project.yml and {sorted(in_project)} in the project")
    old = current[0]
    if parts(new) <= parts(old):
        sys.exit(f"error: {new} is not higher than the current version {old}")

    SPEC.write_text(spec.replace(f'MARKETING_VERSION: "{old}"', f'MARKETING_VERSION: "{new}"'), encoding="utf-8")
    PROJECT.write_text(
        project.replace(f"MARKETING_VERSION = {old};", f"MARKETING_VERSION = {new};"), encoding="utf-8"
    )
    print(f"{old} -> {new}")


if __name__ == "__main__":
    main()
