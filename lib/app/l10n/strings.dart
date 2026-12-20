import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'strings_en.dart';
import 'strings_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
  ];

  /// No description provided for @loadingJournal.
  ///
  /// In en, this message translates to:
  /// **'Loading your journal'**
  String get loadingJournal;

  /// No description provided for @pinProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 4 digits entered'**
  String pinProgress(Object count);

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'Daybook'**
  String get app;

  /// No description provided for @journal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journal;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @reflect.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get reflect;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Widget gallery'**
  String get gallery;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get pending;

  /// No description provided for @prompt.
  ///
  /// In en, this message translates to:
  /// **'Today’s prompt'**
  String get prompt;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'What made you smile today?'**
  String get question;

  /// No description provided for @great.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get great;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @rough.
  ///
  /// In en, this message translates to:
  /// **'Rough'**
  String get rough;

  /// No description provided for @yellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get yellow;

  /// No description provided for @pink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get pink;

  /// No description provided for @purple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get purple;

  /// No description provided for @mint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get mint;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @grey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get grey;

  /// No description provided for @tag.
  ///
  /// In en, this message translates to:
  /// **'#gratitude'**
  String get tag;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get streak;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get entries;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Avg mood'**
  String get average;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @lock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get lock;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or PIN'**
  String get pin;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get change;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide previews'**
  String get hide;

  /// No description provided for @mood.
  ///
  /// In en, this message translates to:
  /// **'How do you feel?'**
  String get mood;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Note color'**
  String get color;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voice;

  /// No description provided for @moods.
  ///
  /// In en, this message translates to:
  /// **'Moods'**
  String get moods;

  /// No description provided for @folders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get folders;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get newEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @write.
  ///
  /// In en, this message translates to:
  /// **'Tap to write. One minute is enough.'**
  String get write;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleHint;

  /// No description provided for @bodyHint.
  ///
  /// In en, this message translates to:
  /// **'How was your day?'**
  String get bodyHint;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String words(int count);

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @removeTag.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeTag(String name);

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagName;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get draftSaved;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get discard;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntry;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get confirmDelete;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @readError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your journal.'**
  String get readError;

  /// No description provided for @writeError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your changes.'**
  String get writeError;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photo;

  /// No description provided for @photoError.
  ///
  /// In en, this message translates to:
  /// **'Choose a readable image under 10 MB.'**
  String get photoError;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @entryLock.
  ///
  /// In en, this message translates to:
  /// **'Lock entry'**
  String get entryLock;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share entry text'**
  String get share;

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open sharing.'**
  String get shareError;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get more;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection'**
  String get weekly;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Your week is ready'**
  String get ready;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @fromReflection.
  ///
  /// In en, this message translates to:
  /// **'From your reflection'**
  String get fromReflection;

  /// No description provided for @onDevice.
  ///
  /// In en, this message translates to:
  /// **'On-device reflection'**
  String get onDevice;

  /// No description provided for @noMood.
  ///
  /// In en, this message translates to:
  /// **'No mood recorded yet'**
  String get noMood;

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String streakLabel(int count);

  /// No description provided for @entryPhoto.
  ///
  /// In en, this message translates to:
  /// **'Entry photo'**
  String get entryPhoto;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @emptyDay.
  ///
  /// In en, this message translates to:
  /// **'No entries for this day.'**
  String get emptyDay;

  /// No description provided for @collections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search entries, tags, moods'**
  String get searchHint;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @editFolder.
  ///
  /// In en, this message translates to:
  /// **'Edit folder'**
  String get editFolder;

  /// No description provided for @deleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get deleteFolder;

  /// No description provided for @keepEntries.
  ///
  /// In en, this message translates to:
  /// **'Your entries will stay in Journal.'**
  String get keepEntries;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get move;

  /// No description provided for @unfiled.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get unfiled;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @byName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get byName;

  /// No description provided for @byCount.
  ///
  /// In en, this message translates to:
  /// **'Most entries'**
  String get byCount;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get newest;

  /// No description provided for @oldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get oldest;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching entries.'**
  String get noMatches;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilter;

  /// No description provided for @emptyFolder.
  ///
  /// In en, this message translates to:
  /// **'No entries in this folder yet.'**
  String get emptyFolder;

  /// No description provided for @duplicateFolder.
  ///
  /// In en, this message translates to:
  /// **'That name is already in use.'**
  String get duplicateFolder;

  /// No description provided for @protected.
  ///
  /// In en, this message translates to:
  /// **'Locked items require authentication.'**
  String get protected;

  /// No description provided for @noLocked.
  ///
  /// In en, this message translates to:
  /// **'No locked items.'**
  String get noLocked;

  /// No description provided for @entryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String entryCount(int count);

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @moodWeek.
  ///
  /// In en, this message translates to:
  /// **'Mood this week'**
  String get moodWeek;

  /// No description provided for @moodMonth.
  ///
  /// In en, this message translates to:
  /// **'Mood this month'**
  String get moodMonth;

  /// No description provided for @moodYear.
  ///
  /// In en, this message translates to:
  /// **'Mood this year'**
  String get moodYear;

  /// No description provided for @weekNote.
  ///
  /// In en, this message translates to:
  /// **'Your week in one note'**
  String get weekNote;

  /// No description provided for @monthNote.
  ///
  /// In en, this message translates to:
  /// **'Your month in one note'**
  String get monthNote;

  /// No description provided for @yearNote.
  ///
  /// In en, this message translates to:
  /// **'Your year in one note'**
  String get yearNote;

  /// No description provided for @heatTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing streak, 12 weeks'**
  String get heatTitle;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'Write an entry to start seeing patterns here.'**
  String get noActivity;

  /// No description provided for @addMood.
  ///
  /// In en, this message translates to:
  /// **'Choose a mood when you write to see it on the chart.'**
  String get addMood;

  /// No description provided for @unrated.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get unrated;

  /// No description provided for @writtenDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{You wrote on one day.} other{You wrote on {days} days.}}'**
  String writtenDays(int days);

  /// No description provided for @ratedEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You recorded one mood.} other{You recorded {count} moods.}}'**
  String ratedEntries(int count);

  /// No description provided for @moodAverage.
  ///
  /// In en, this message translates to:
  /// **'Average mood was {average} out of 5.'**
  String moodAverage(String average);

  /// No description provided for @heatLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get heatLess;

  /// No description provided for @heatMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get heatMore;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String dateRange(String start, String end);

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{date} · {entries}'**
  String dayCount(String date, String entries);

  /// No description provided for @moodPoint.
  ///
  /// In en, this message translates to:
  /// **'{date} · {mood} · {score}/5'**
  String moodPoint(String date, String mood, String score);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily journal.\nPrivate by design.'**
  String get welcomeTitle;

  /// No description provided for @onPhone.
  ///
  /// In en, this message translates to:
  /// **'Stays on your phone'**
  String get onPhone;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account and no cloud'**
  String get noAccount;

  /// No description provided for @localAI.
  ///
  /// In en, this message translates to:
  /// **'AI that runs on-device'**
  String get localAI;

  /// No description provided for @localOnly.
  ///
  /// In en, this message translates to:
  /// **'Reflections stay on your phone'**
  String get localOnly;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get offline;

  /// No description provided for @anywhere.
  ///
  /// In en, this message translates to:
  /// **'On a bus, on a plane, anywhere'**
  String get anywhere;

  /// No description provided for @optionalModel.
  ///
  /// In en, this message translates to:
  /// **'AI model, optional'**
  String get optionalModel;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get start;

  /// No description provided for @skipAI.
  ///
  /// In en, this message translates to:
  /// **'Skip AI for now'**
  String get skipAI;

  /// No description provided for @examplePlan.
  ///
  /// In en, this message translates to:
  /// **'Walk 20 minutes\nCall home\nPlan the week'**
  String get examplePlan;

  /// No description provided for @exampleDay.
  ///
  /// In en, this message translates to:
  /// **'Good day'**
  String get exampleDay;

  /// No description provided for @exampleWalk.
  ///
  /// In en, this message translates to:
  /// **'Finished my work and went for a walk.'**
  String get exampleWalk;

  /// No description provided for @exampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Grateful for slow mornings'**
  String get exampleTitle;

  /// No description provided for @exampleBody.
  ///
  /// In en, this message translates to:
  /// **'Tea, a quiet house and no alarm.'**
  String get exampleBody;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @createPin.
  ///
  /// In en, this message translates to:
  /// **'Create a PIN'**
  String get createPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get confirmPin;

  /// No description provided for @fourDigits.
  ///
  /// In en, this message translates to:
  /// **'Choose four digits you can remember.'**
  String get fourDigits;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to open your journal'**
  String get unlockReason;

  /// No description provided for @biometrics.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get biometrics;

  /// No description provided for @eraseDigit.
  ///
  /// In en, this message translates to:
  /// **'Erase last digit'**
  String get eraseDigit;

  /// No description provided for @incorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. Try again.'**
  String get incorrect;

  /// No description provided for @mismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs didn’t match. Start again.'**
  String get mismatch;

  /// No description provided for @waitPin.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait before retrying.'**
  String get waitPin;

  /// No description provided for @bioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t verify. Use your PIN.'**
  String get bioUnavailable;

  /// No description provided for @securityError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t access secure storage. Try again.'**
  String get securityError;

  /// No description provided for @delayLabel.
  ///
  /// In en, this message translates to:
  /// **'Lock after leaving'**
  String get delayLabel;

  /// No description provided for @immediate.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get immediate;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String minutes(int count);

  /// No description provided for @unlockFirst.
  ///
  /// In en, this message translates to:
  /// **'Unlock all entries and folders before turning off app lock.'**
  String get unlockFirst;

  /// No description provided for @lockFolder.
  ///
  /// In en, this message translates to:
  /// **'Lock folder'**
  String get lockFolder;

  /// No description provided for @unlockFolder.
  ///
  /// In en, this message translates to:
  /// **'Remove folder lock'**
  String get unlockFolder;

  /// No description provided for @unlockEntry.
  ///
  /// In en, this message translates to:
  /// **'Remove entry lock'**
  String get unlockEntry;

  /// No description provided for @viewLocked.
  ///
  /// In en, this message translates to:
  /// **'View locked entries'**
  String get viewLocked;

  /// No description provided for @lockAndSave.
  ///
  /// In en, this message translates to:
  /// **'Save and lock this entry?'**
  String get lockAndSave;

  /// No description provided for @lockInfo.
  ///
  /// In en, this message translates to:
  /// **'Use your PIN or biometrics to view it in Collections. Remove the lock to edit it.'**
  String get lockInfo;

  /// No description provided for @removeLockInfo.
  ///
  /// In en, this message translates to:
  /// **'This makes the content visible in your journal again.'**
  String get removeLockInfo;

  /// No description provided for @aiSection.
  ///
  /// In en, this message translates to:
  /// **'On-device AI'**
  String get aiSection;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @notInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get notInstalled;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Reflections are not medical or mental-health advice.'**
  String get disclaimer;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get daily;

  /// No description provided for @nudges.
  ///
  /// In en, this message translates to:
  /// **'Streak nudges'**
  String get nudges;

  /// No description provided for @remindText.
  ///
  /// In en, this message translates to:
  /// **'Take a minute to write about your day.'**
  String get remindText;

  /// No description provided for @nudgeText.
  ///
  /// In en, this message translates to:
  /// **'Keep your writing streak going with a short note.'**
  String get nudgeText;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Check notification and exact alarm permissions, then try again.'**
  String get permissions;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @khmer.
  ///
  /// In en, this message translates to:
  /// **'ខ្មែរ'**
  String get khmer;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'JSON or PDF'**
  String get backupHint;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get importBackup;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAll;

  /// No description provided for @deleteWarning.
  ///
  /// In en, this message translates to:
  /// **'All entries, photos, folders, reminders and settings on this device will be erased. This cannot be undone.'**
  String get deleteWarning;

  /// No description provided for @replaceWarning.
  ///
  /// In en, this message translates to:
  /// **'Import replaces the current journal, including drafts and photos. Export a backup first if you want to keep it.'**
  String get replaceWarning;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters. You’ll need this password to restore the backup.'**
  String get passwordHint;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPassword;

  /// No description provided for @encryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Password-protected JSON'**
  String get encryptedBackup;

  /// No description provided for @plainBackup.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted JSON'**
  String get plainBackup;

  /// No description provided for @pdfExport.
  ///
  /// In en, this message translates to:
  /// **'PDF of published text'**
  String get pdfExport;

  /// No description provided for @pdfHint.
  ///
  /// In en, this message translates to:
  /// **'Excludes locked entries, drafts and photos.'**
  String get pdfHint;

  /// No description provided for @plainWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this file can read it. Choose a private location on this device.'**
  String get plainWarning;

  /// No description provided for @backupError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t process the backup. Check the file, password and available storage.'**
  String get backupError;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get completed;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Journal prompts'**
  String get rules;

  /// No description provided for @careTitle.
  ///
  /// In en, this message translates to:
  /// **'You deserve support'**
  String get careTitle;

  /// No description provided for @careBody.
  ///
  /// In en, this message translates to:
  /// **'You don’t have to face this alone. Please contact someone you trust. If there is immediate danger, contact local emergency services now.'**
  String get careBody;

  /// No description provided for @brightNote.
  ///
  /// In en, this message translates to:
  /// **'You marked this as a good moment. Which little detail would you like to remember?'**
  String get brightNote;

  /// No description provided for @quietNote.
  ///
  /// In en, this message translates to:
  /// **'This sounds like a hard day. You took a moment to put it into words, and that’s enough for today.'**
  String get quietNote;

  /// No description provided for @plainNote.
  ///
  /// In en, this message translates to:
  /// **'You made space to notice your day. What would you want to remember about this moment a month from now?'**
  String get plainNote;

  /// No description provided for @repeatJoy.
  ///
  /// In en, this message translates to:
  /// **'Make time for one small thing you enjoyed.'**
  String get repeatJoy;

  /// No description provided for @lightStep.
  ///
  /// In en, this message translates to:
  /// **'Pick one task that can wait.'**
  String get lightStep;

  /// No description provided for @detailStep.
  ///
  /// In en, this message translates to:
  /// **'Write one detail you noticed on the way home.'**
  String get detailStep;

  /// No description provided for @noticed.
  ///
  /// In en, this message translates to:
  /// **'You mentioned “{topic}”. What stands out about it when you look back?'**
  String noticed(Object topic);

  /// No description provided for @weekCount.
  ///
  /// In en, this message translates to:
  /// **'You wrote {total} this week.'**
  String weekCount(Object total);

  /// No description provided for @winBody.
  ///
  /// In en, this message translates to:
  /// **'You made time to check in. Even a single line gives you something to look back on.'**
  String get winBody;

  /// No description provided for @moodRange.
  ///
  /// In en, this message translates to:
  /// **'Your average mood was {score}/5. {best} had the highest rating and {worst} the lowest.'**
  String moodRange(Object best, Object score, Object worst);

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'A bright spot on {day}'**
  String bestDay(Object day);

  /// No description provided for @topicTitle.
  ///
  /// In en, this message translates to:
  /// **'“{topic}” came up again'**
  String topicTitle(Object topic);

  /// No description provided for @topicBody.
  ///
  /// In en, this message translates to:
  /// **'You mentioned it in {total}. What changed between those moments?'**
  String topicBody(Object total);

  /// No description provided for @topicStep.
  ///
  /// In en, this message translates to:
  /// **'Write about a theme you keep coming back to.'**
  String get topicStep;

  /// No description provided for @patternLabel.
  ///
  /// In en, this message translates to:
  /// **'Pattern noticed'**
  String get patternLabel;

  /// No description provided for @winLabel.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get winLabel;

  /// No description provided for @ideaLabel.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get ideaLabel;

  /// No description provided for @tryNext.
  ///
  /// In en, this message translates to:
  /// **'Try tomorrow'**
  String get tryNext;

  /// No description provided for @skipCard.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipCard;

  /// No description provided for @planAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to plan'**
  String get planAdd;

  /// No description provided for @planned.
  ///
  /// In en, this message translates to:
  /// **'Added to tomorrow’s plan'**
  String get planned;

  /// No description provided for @generated.
  ///
  /// In en, this message translates to:
  /// **'Generated on this phone with {engine}'**
  String generated(Object engine);

  /// No description provided for @allReviewed.
  ///
  /// In en, this message translates to:
  /// **'You’ve reviewed this week’s cards.'**
  String get allReviewed;

  /// No description provided for @weeklyOff.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflections are off.'**
  String get weeklyOff;

  /// No description provided for @openJournal.
  ///
  /// In en, this message translates to:
  /// **'Back to journal'**
  String get openJournal;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening on this device…'**
  String get listening;

  /// No description provided for @voiceProblem.
  ///
  /// In en, this message translates to:
  /// **'Offline dictation is unavailable. Check microphone access and installed speech languages.'**
  String get voiceProblem;

  /// No description provided for @stopVoice.
  ///
  /// In en, this message translates to:
  /// **'Stop dictation'**
  String get stopVoice;

  /// No description provided for @downloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadModel;

  /// No description provided for @resumeModel.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeModel;

  /// No description provided for @pauseModel.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseModel;

  /// No description provided for @wifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get wifiOnly;

  /// No description provided for @modelSize.
  ///
  /// In en, this message translates to:
  /// **'Qwen2.5 0.5B · 491 MB · Optional'**
  String get modelSize;

  /// No description provided for @modelReady.
  ///
  /// In en, this message translates to:
  /// **'Installed on device'**
  String get modelReady;

  /// No description provided for @modelProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading the offline model'**
  String get modelProgress;

  /// No description provided for @modelError.
  ///
  /// In en, this message translates to:
  /// **'Download interrupted. You can still use journal prompts.'**
  String get modelError;

  /// No description provided for @needSpace.
  ///
  /// In en, this message translates to:
  /// **'The model needs 700 MB free storage and 2 GB available memory. Journal prompts still work.'**
  String get needSpace;

  /// No description provided for @needWifi.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi to continue.'**
  String get needWifi;

  /// No description provided for @modelRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove model files from this device?'**
  String get modelRemove;

  /// No description provided for @modelPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications to see download progress.'**
  String get modelPermission;

  /// No description provided for @modelUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device uses built-in journal prompts.'**
  String get modelUnsupported;

  /// No description provided for @factMorning.
  ///
  /// In en, this message translates to:
  /// **'morning'**
  String get factMorning;

  /// No description provided for @factAfternoon.
  ///
  /// In en, this message translates to:
  /// **'afternoon'**
  String get factAfternoon;

  /// No description provided for @factEvening.
  ///
  /// In en, this message translates to:
  /// **'evening'**
  String get factEvening;

  /// No description provided for @factNight.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get factNight;

  /// No description provided for @trendUp.
  ///
  /// In en, this message translates to:
  /// **'Your mood lifted as the week went on'**
  String get trendUp;

  /// No description provided for @trendDown.
  ///
  /// In en, this message translates to:
  /// **'The later part of the week felt heavier'**
  String get trendDown;

  /// No description provided for @trendBody.
  ///
  /// In en, this message translates to:
  /// **'Your average rating moved from {from}/5 to {to}/5.'**
  String trendBody(String from, String to);

  /// No description provided for @timeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your usual writing time: {part}'**
  String timeTitle(String part);

  /// No description provided for @timeBody.
  ///
  /// In en, this message translates to:
  /// **'That covers {total} this week.'**
  String timeBody(String total);
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return StringsEn();
    case 'km':
      return StringsKm();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
