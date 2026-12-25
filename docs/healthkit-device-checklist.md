# Apple Health: manual check on a real iPhone

Run on a real iPhone with a dev or TestFlight build signed with the paid team. This needs the config PR merged and the App ID with HealthKit enabled.

- [ ] Fresh install: welcome screen, no Health sheet, no notification sheet. Get started opens the Apple Health step; "Not now" goes to the app without a sheet. On a second fresh install, Connect opens the system sheet.
- [ ] Check-in tab: Apple Health card with "Connect Apple Health (optional)".
- [ ] Tap Connect: the system Health sheet appears, shows the usage text from InfoPlist.strings word for word in the device language, lists exactly the types in `HealthMetric` (sleep, steps, exercise minutes, time in daylight, mindful minutes, resting heart rate, heart rate variability and State of Mind on iOS 18 and later; sleep regularity is worked out from the sleep samples, so it has no row of its own), and has no write category (the write purpose string exists only because Apple requires it; the app asks for no write access).
- [ ] Allow all: after a moment the card shows a row for each type with at least 4 days of data in the past 7 (with a Watch or manual entries in Health), or "not enough days yet" next to the usual line.
- [ ] Deny all on a second fresh install: card shows the no-data state, and the check-in, result, history, support, reminder and delete all work, no crash.
- [ ] Allow only steps: only the steps row shows. Allow only sleep: only the sleep row shows. Log a State of Mind in Health on 4 days: its row shows.
- [ ] Switch access off later in Settings, Privacy and Security, Health: reopen the app, no crash, no stale numbers.
- [ ] Airplane mode: identical behaviour.
- [ ] Switch the in-app language en, nl, fr: all card text switches; the system sheet stays in the device language.
- [ ] Largest accessibility text size and VoiceOver: card readable, rows read as sentences, nothing cut off.
- [ ] Delete my data: card returns to the connect state; confirm the About text about iOS managing Health access.
- [ ] Settings, Privacy and Security, Health, CalmCampus shows read access for the `HealthMetric` types only, nothing else, and no write access.
- [ ] The weekly check-in result level is identical with and without Health connected.
