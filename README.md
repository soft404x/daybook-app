# Daybook

A private Flutter journal for Android (API 24+) and iOS. Phase 0 provides the app shell and component previews. The five tabs are placeholders.

Run `flutter pub get` and `flutter run`. Open **Widget gallery** from Journal in debug mode or navigate to `/widgetbook`. Gallery choices are temporary. The example privacy switches do not secure any data.

Edit English and Khmer strings in `lib/app/l10n/app_*.arb` and run `flutter gen-l10n`. The app follows the device language and brightness. Inter and Noto Sans Khmer are bundled with their OFL licenses.

Run `flutter analyze` and `flutter test` before committing.

Local iOS signing uses an optional `ios/Flutter/LocalSigning.xcconfig` with the Xcode `DEVELOPMENT_TEAM` setting. This file stays outside Git.
