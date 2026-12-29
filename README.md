# CalmCampus for iPhone

**A privacy-first wellness check-in for university students. All answers stay on the phone.**

[![CI](https://github.com/CalmCampus-FV/CalmCampus/actions/workflows/ci.yml/badge.svg)](https://github.com/CalmCampus-FV/CalmCampus/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=CalmCampus-FV_CalmCampus&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=CalmCampus-FV_CalmCampus)
[![Security Rating](https://sonarcloud.io/api/project_badges/measure?project=CalmCampus-FV_CalmCampus&metric=security_rating)](https://sonarcloud.io/summary/new_code?id=CalmCampus-FV_CalmCampus)
[![Reliability Rating](https://sonarcloud.io/api/project_badges/measure?project=CalmCampus-FV_CalmCampus&metric=reliability_rating)](https://sonarcloud.io/summary/new_code?id=CalmCampus-FV_CalmCampus)
[![Maintainability Rating](https://sonarcloud.io/api/project_badges/measure?project=CalmCampus-FV_CalmCampus&metric=sqale_rating)](https://sonarcloud.io/summary/new_code?id=CalmCampus-FV_CalmCampus)
[![Coverage](https://sonarcloud.io/api/project_badges/measure?project=CalmCampus-FV_CalmCampus&metric=coverage)](https://sonarcloud.io/summary/new_code?id=CalmCampus-FV_CalmCampus)

[calmcampus.app](https://calmcampus.app/)

CalmCampus is a short, private check-in that gives students a picture of how they are doing and shows existing student support if they want it. It does not diagnose or treat anything, and it does not replace a doctor or student services.

> We are students, not medical professionals. CalmCampus does not diagnose or treat. If you need help, we strongly suggest a doctor or your student support service. If you are in crisis, contact your local emergency number or a crisis line.

## Status

This repository holds the native iOS app (SwiftUI + SwiftData, iOS 17+). The app is a weekly check-in of at most four skippable yes or no questions, in English, French and Dutch, with no accounts and no analytics. It is the first public version, for TestFlight and later the App Store. If the student chooses to connect it, the app also reads wellbeing data from Apple Health (sleep, sleep regularity worked out from sleep, steps, exercise minutes, time in daylight, mindful minutes, resting heart rate, heart rate variability and State of Mind on iOS 18 and later) (read only, optional, processed only on the phone and never stored) and shows the past 7 days next to the student's own usual week. The Support tab follows the student's country (from the iPhone's region, changeable): its emergency number and national helplines, with a pointer to Find A Helpline for countries the app does not list yet. That code lives in `ios/CalmCampus/Health/`, and the HealthKit entitlement is declared in `ios/project.yml`. The earlier daily adaptive check-in planner is kept in `ios/Legacy/` for reference and its tests. Screen time is planned.

The website lives in [CalmCampus-FV/CalmWeb](https://github.com/CalmCampus-FV/CalmWeb), university demos in [CalmCampus-FV/CalmUni](https://github.com/CalmCampus-FV/CalmUni), and company demos in [CalmCampus-FV/CalmBiz](https://github.com/CalmCampus-FV/CalmBiz).

## History

CalmCampus started in March 2026 as a Flutter demo for the KU Leuven KICK Challenge, then became this native iOS app. The earlier repository is kept in [`archive/`](archive/) with its full history: the on-device ML research preview, an iOS feasibility spike and early design mockups. The Flutter demo is the tag `archive/flutter-final`. These are early prototypes; the app's current wording and scope are described above.

## Getting started

You need macOS with full Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`). The project is generated from `ios/project.yml` and committed, because Xcode Cloud needs it. Run `xcodegen generate` after changing `project.yml` or adding, moving or removing a file, and commit the result.

```bash
cd ios && xcodegen generate && open -a Xcode CalmCampus.xcodeproj

xcodebuild test -project ios/CalmCampus.xcodeproj -scheme CalmCampus \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Releasing to TestFlight

Xcode Cloud builds and uploads each release, so no Mac has to be on.

1. On GitHub, open Actions, Version bump, Run workflow, and type the new version, such as `1.0.2`. It opens a pull request.
2. In that pull request, choose "Approve workflows to run" (GitHub does not start checks by itself for a pull request made by a workflow). Re-check the helplines in `Support/Countries.swift`, and merge once the checks are green.
3. On GitHub, create a release with a new tag on `main`: `v` and the version, such as `v1.0.2`. Xcode Cloud then runs the tests, archives the app and sends it to TestFlight. It sets the build number itself.
4. Update an iPhone from TestFlight, over the App Store version, and check My weeks.
5. In App Store Connect, create the version, pick the build, fill in What's New and submit.

On a Mac, `python3 scripts/set_version.py 1.0.2` makes the same version change.

If a build fails and needs a code change, merge the fix, then delete the tag and create it again on the new commit.

By hand, when Xcode Cloud is down: increase `CURRENT_PROJECT_VERSION`, run `xcodegen generate`, archive for Any iOS Device in Xcode, and upload from the Organizer.

Capabilities and signing settings come from `ios/project.yml`, never from the Xcode UI, because the project is regenerated. The HealthKit entitlement and both Health usage strings (read and write) are declared there too.

The App ID `app.calmcampus.ios` must have HealthKit enabled at developer.apple.com. The privacy policy URL for App Store Connect is https://docs.calmcampus.app/privacy/ (CalmDocs).

## Design principles

- All data stays on the phone. No cloud storage, analytics or accounts.
- Wellness wording, not medical claims.
- Every check-in question can be skipped.

## Team

- Florian Braùn
- Hélène David

## License

[MIT](LICENSE) © 2026 Florian Braùn, Hélène David.
