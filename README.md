# Daybook

A private Flutter journal for Android (API 24+) and iOS. Journal supports writing, resuming drafts, editing and deleting entries. Calendar opens entries by local date. In Journal, use Folders to organize notes or Search to find a published entry. Reflect turns the current week into review cards. Accept a suggestion to add it to tomorrow’s plan.

Run `flutter pub get` and `flutter run`. Open **Widget gallery** from Journal in debug mode or navigate to `/widgetbook`. Gallery choices are temporary. The example privacy switches do not secure any data.

Edit English and Khmer strings in `lib/app/l10n/app_*.arb` and run `flutter gen-l10n`. The app follows the device language and brightness. Inter and Noto Sans Khmer are bundled with their OFL licenses.

Run `flutter analyze` and `flutter test` before committing.

Local iOS signing uses an optional `ios/Flutter/LocalSigning.xcconfig` with the Xcode `DEVELOPMENT_TEAM` setting. This file stays outside Git.

## Calendar and Collections

Calendar marks each day with its latest recorded mood. Grey indicates entries without a mood. The plus button uses the selected date or the open folder. Move a saved entry from its detail menu. Removing a folder keeps the entries in Journal.

Search matches titles, body text, tags and localized mood names. Drafts and locked content are excluded. Open locked items through Collections after PIN or biometric authentication.

## Insights

Week starts on Monday. Month and Year follow the local calendar. The chart shows daily averages for Week and Month, and monthly averages for Year. Tap a point for its date, mood and score. Each rated entry carries equal weight. Unrated entries still count toward writing days.

The heatmap covers the current week and eleven previous weeks. Darker cells represent more entries, up to four or more. Tap the grid for exact counts. Insights excludes drafts, future dates and locked content. Weekly summaries use the on-device reflection engine. Month and Year summarize local counts and ratings.

## Local storage

Journal uses SQLite in application support. It saves changes to a separate draft every three seconds and when the editor closes. Each entry supports one local image under 10 MB. Sharing sends only the title and body to the system share sheet. Settings controls app lock, encrypted private entries and folders, reminders, and backups. Keep your backup password in a safe place. PDF export omits private entries, drafts and photos. Run `flutter test --dart-define=DAYBOOK_DEMO=true` to include the demo test. Debug launches with the same flag use temporary in-memory samples and never open the real journal.

Schema version 2 adds linked edit drafts and entry photos, preserving version 1 entries. Future schema changes need an explicit migration and a preservation test. Regenerate Drift code with `dart run build_runner build --build-filter=lib/core/db/database.g.dart`.

Statistics exclude drafts. Averages use rated entries only, with Rough scored 1 and Great scored 5. The streak uses all local calendar days through today, independent of the selected reporting interval.


## Offline features

Built-in journal prompts work without a download. The optional Qwen2.5 0.5B Q4_K_M model uses llama.cpp and requires about 491 MB to download. Start the download in onboarding or Settings. If interrupted, resume it from Settings. Dictation requires an offline speech recognizer and a supported language on the device.

## Verification and release

Use a dedicated test device or simulator. Run `flutter test integration_test/journal_flow_test.dart -d <device-id>` to exercise the journal and plan flow with a temporary SQLite file. Run `swift tool/generate_icons.swift` on macOS to regenerate the platform icons and launch artwork.

For Android, run `flutter build apk --release --split-per-abi` from the project root. Keep dependency resolution enabled so Flutter regenerates the release plugin list after integration tests. R8 shrinks the release code and resources. The split APKs are in `build/app/outputs/flutter-apk/`. Keep the corresponding R8 mapping file from `build/app/outputs/mapping/release/` with private release records.

Without signing configuration the Android release APKs are unsigned and cannot be installed. For distribution, provide all four environment variables through a private build environment. Set `DAYBOOK_KEYSTORE` to the absolute keystore path and supply `DAYBOOK_KEY_ALIAS`, `DAYBOOK_STORE_PASSWORD` and `DAYBOOK_KEY_PASSWORD`. Keep the keystore and credentials outside the repository. Verify each signed APK with `apksigner verify` before distribution.

The iOS deployment target is 16.4. Simulator builds use `flutter build ios --debug --simulator --no-codesign`. A device archive needs the appropriate signing identity and provisioning profile.
