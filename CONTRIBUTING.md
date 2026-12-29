# Contributing to CalmCampus

Thanks for your interest. CalmCampus is a student prototype, so small, focused changes are easiest to review.

## Before you start

Open an issue to discuss anything larger than a bug fix or typo.

## Ground rules

These come from the product's principles and are not negotiable:

- **Data stays on-device.** No cloud AI, analytics, accounts or network calls that carry user data.
- **No synthetic data in the product.** A signal is real, missing or unavailable.
- **Check-in questions:** never change a question `id`; bump `version` when wording or options change. No clinical screeners (PHQ/GAD, scored cutoffs) and no self-harm items. Keep every question skippable. The weekly check-in has at most four questions.
- **Wellness wording, not medical claims.** Say "supports", not "detects" or "diagnoses".

## Development

```bash
cd ios && xcodegen generate && open -a Xcode CalmCampus.xcodeproj
xcodebuild test -project ios/CalmCampus.xcodeproj -scheme CalmCampus \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Edit `project.yml`, not the generated `.xcodeproj`. When you change it, or add, move or remove a file, run `xcodegen generate` and commit the project too. Logic such as the weekly scoring in `ios/CalmCampus/Weekly/` and the legacy planner in `ios/Legacy/Daily/Checkin/` should stay pure and covered by unit tests.

## Pull requests

- Branch from `main`, keep the change focused, and explain the why in the description.
- Make sure the tests pass.
- Match the surrounding code style.

By contributing you agree that your work is released under the [MIT License](LICENSE).

Please be respectful and constructive; see the [Code of Conduct](CODE_OF_CONDUCT.md).
