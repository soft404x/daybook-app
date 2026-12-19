# Daybook

A private Flutter journal for Android (API 24+) and iOS. Phase 0 provides the app shell and component previews. The five tabs are placeholders.

Run `flutter pub get` and `flutter run`. Open **Widget gallery** from Journal in debug mode or navigate to `/widgetbook`. Gallery choices are temporary. The example privacy switches do not secure any data.

Edit English and Khmer strings in `lib/app/l10n/app_*.arb` and run `flutter gen-l10n`. The app follows the device language and brightness. Inter and Noto Sans Khmer are bundled with their OFL licenses.

Run `flutter analyze` and `flutter test` before committing.

Local iOS signing uses an optional `ios/Flutter/LocalSigning.xcconfig` with the Xcode `DEVELOPMENT_TEAM` setting. This file stays outside Git.

## Local storage

Phase 1 adds lazy SQLite storage under application support. The placeholder screens do not read or write entries yet. Run `flutter test --dart-define=DAYBOOK_DEMO=true` to include the demo test. Debug launches with the same flag use temporary in-memory samples and never open the real journal.

Schema version 1 creates the tables and indexes on first open. Future schema changes need an explicit migration and a preservation test. Regenerate Drift code with `dart run build_runner build --build-filter=lib/core/db/database.g.dart`.

Statistics exclude drafts. Averages use rated entries only, with Rough scored 1 and Great scored 5. The streak uses all local calendar days through today, independent of the selected reporting interval.
