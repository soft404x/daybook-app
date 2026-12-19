# Daybook

A private Flutter journal for Android (API 24+) and iOS. Journal supports writing, resuming drafts, editing and deleting entries. Calendar opens entries by local date. In Journal, use Folders to organize notes or Search to find a published entry. Reflect and Settings are placeholders.

Run `flutter pub get` and `flutter run`. Open **Widget gallery** from Journal in debug mode or navigate to `/widgetbook`. Gallery choices are temporary. The example privacy switches do not secure any data.

Edit English and Khmer strings in `lib/app/l10n/app_*.arb` and run `flutter gen-l10n`. The app follows the device language and brightness. Inter and Noto Sans Khmer are bundled with their OFL licenses.

Run `flutter analyze` and `flutter test` before committing.

Local iOS signing uses an optional `ios/Flutter/LocalSigning.xcconfig` with the Xcode `DEVELOPMENT_TEAM` setting. This file stays outside Git.

## Calendar and Collections

Calendar marks each day with its latest recorded mood. Grey indicates entries without a mood. The plus button uses the selected date or the open folder. Move a saved entry from its detail menu. Removing a folder keeps the entries in Journal.

Search matches titles, body text, tags and localized mood names. Drafts and locked content are excluded. Locked items remain unavailable until authentication is implemented.

## Insights

Week starts on Monday. Month and Year follow the local calendar. The chart shows daily averages for Week and Month, and monthly averages for Year. Tap a point for its date, mood and score. Each rated entry carries equal weight. Unrated entries still count toward writing days.

The heatmap covers the current week and eleven previous weeks. Darker cells represent more entries, up to four or more. Tap the grid for exact counts. Insights excludes drafts, future dates and locked content. The summary uses local counts and averages until the AI phase.

## Local storage

Journal uses SQLite in application support. It saves changes to a separate draft every three seconds and when the editor closes. Each entry supports one local image under 10 MB. Sharing sends only the title and body to the system share sheet. App lock and encryption are pending. Run `flutter test --dart-define=DAYBOOK_DEMO=true` to include the demo test. Debug launches with the same flag use temporary in-memory samples and never open the real journal.

Schema version 2 adds linked edit drafts and entry photos, preserving version 1 entries. Future schema changes need an explicit migration and a preservation test. Regenerate Drift code with `dart run build_runner build --build-filter=lib/core/db/database.g.dart`.

Statistics exclude drafts. Averages use rated entries only, with Rough scored 1 and Great scored 5. The streak uses all local calendar days through today, independent of the selected reporting interval.
