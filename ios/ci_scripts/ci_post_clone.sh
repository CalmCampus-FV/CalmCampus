#!/bin/sh
# Xcode Cloud runs this after cloning, before every action. A release starts from a tag such as
# v1.0.2: stop when the tag does not match the version in the project, so a forgotten version bump
# fails here within seconds and not at the upload to App Store Connect.
set -eu

if [ -z "${CI_TAG:-}" ]; then
    echo "Not a tag build, nothing to check."
    exit 0
fi

project="$CI_PRIMARY_REPOSITORY_PATH/ios/CalmCampus.xcodeproj/project.pbxproj"
versions=$(sed -n 's/^[[:space:]]*MARKETING_VERSION = \(.*\);$/\1/p' "$project" | sort -u)

if [ "$CI_TAG" != "v$versions" ]; then
    echo "error: tag $CI_TAG does not match the version in the project ($versions)."
    echo "Set MARKETING_VERSION in ios/project.yml, run xcodegen generate, merge, then tag again."
    exit 1
fi

echo "Tag $CI_TAG matches the project version."
