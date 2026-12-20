// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get loadingJournal => 'Loading your journal';

  @override
  String pinProgress(Object count) {
    return '$count of 4 digits entered';
  }

  @override
  String get app => 'Daybook';

  @override
  String get journal => 'Journal';

  @override
  String get calendar => 'Calendar';

  @override
  String get reflect => 'Reflect';

  @override
  String get insights => 'Insights';

  @override
  String get settings => 'Settings';

  @override
  String get gallery => 'Widget gallery';

  @override
  String get pending => 'Coming soon';

  @override
  String get prompt => 'Today’s prompt';

  @override
  String get question => 'What made you smile today?';

  @override
  String get great => 'Great';

  @override
  String get good => 'Good';

  @override
  String get okay => 'Okay';

  @override
  String get low => 'Low';

  @override
  String get rough => 'Rough';

  @override
  String get yellow => 'Yellow';

  @override
  String get pink => 'Pink';

  @override
  String get purple => 'Purple';

  @override
  String get mint => 'Mint';

  @override
  String get blue => 'Blue';

  @override
  String get grey => 'Grey';

  @override
  String get tag => '#gratitude';

  @override
  String get streak => 'Day streak';

  @override
  String get entries => 'Entries';

  @override
  String get average => 'Avg mood';

  @override
  String get privacy => 'Privacy';

  @override
  String get lock => 'App lock';

  @override
  String get pin => 'Fingerprint or PIN';

  @override
  String get change => 'Change PIN';

  @override
  String get hide => 'Hide previews';

  @override
  String get mood => 'How do you feel?';

  @override
  String get color => 'Note color';

  @override
  String get notes => 'Notes';

  @override
  String get voice => 'Voice';

  @override
  String get moods => 'Moods';

  @override
  String get folders => 'Folders';

  @override
  String get search => 'Search';

  @override
  String get newEntry => 'New entry';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get save => 'Save';

  @override
  String get write => 'Tap to write. One minute is enough.';

  @override
  String get titleHint => 'Title';

  @override
  String get bodyHint => 'How was your day?';

  @override
  String words(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get addTag => 'Add tag';

  @override
  String removeTag(String name) {
    return 'Remove $name';
  }

  @override
  String get tagName => 'Tag name';

  @override
  String get add => 'Add';

  @override
  String get draft => 'Draft';

  @override
  String get draftSaved => 'Draft saved';

  @override
  String get discard => 'Discard draft';

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get confirmDelete => 'This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get readError => 'Couldn’t open your journal.';

  @override
  String get writeError => 'Couldn’t save your changes.';

  @override
  String get photo => 'Add photo';

  @override
  String get photoError => 'Choose a readable image under 10 MB.';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get entryLock => 'Lock entry';

  @override
  String get share => 'Share entry text';

  @override
  String get shareError => 'Couldn’t open sharing.';

  @override
  String get more => 'More options';

  @override
  String get untitled => 'Untitled';

  @override
  String get weekly => 'Weekly reflection';

  @override
  String get ready => 'Your week is ready';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get fromReflection => 'From your reflection';

  @override
  String get onDevice => 'On-device reflection';

  @override
  String get noMood => 'No mood recorded yet';

  @override
  String streakLabel(int count) {
    return '$count day streak';
  }

  @override
  String get entryPhoto => 'Entry photo';

  @override
  String get today => 'Today';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get emptyDay => 'No entries for this day.';

  @override
  String get collections => 'Collections';

  @override
  String get searchHint => 'Search entries, tags, moods';

  @override
  String get all => 'All';

  @override
  String get tags => 'Tags';

  @override
  String get locked => 'Locked';

  @override
  String get newFolder => 'New folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get editFolder => 'Edit folder';

  @override
  String get deleteFolder => 'Delete folder';

  @override
  String get keepEntries => 'Your entries will stay in Journal.';

  @override
  String get move => 'Move to folder';

  @override
  String get unfiled => 'No folder';

  @override
  String get sort => 'Sort';

  @override
  String get byName => 'Name';

  @override
  String get byCount => 'Most entries';

  @override
  String get newest => 'Newest first';

  @override
  String get oldest => 'Oldest first';

  @override
  String get noMatches => 'No matching entries.';

  @override
  String get clearFilter => 'Clear filters';

  @override
  String get emptyFolder => 'No entries in this folder yet.';

  @override
  String get duplicateFolder => 'That name is already in use.';

  @override
  String get protected => 'Locked items require authentication.';

  @override
  String get noLocked => 'No locked items.';

  @override
  String entryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get moodWeek => 'Mood this week';

  @override
  String get moodMonth => 'Mood this month';

  @override
  String get moodYear => 'Mood this year';

  @override
  String get weekNote => 'Your week in one note';

  @override
  String get monthNote => 'Your month in one note';

  @override
  String get yearNote => 'Your year in one note';

  @override
  String get heatTitle => 'Writing streak, 12 weeks';

  @override
  String get noActivity => 'Write an entry to start seeing patterns here.';

  @override
  String get addMood => 'Choose a mood when you write to see it on the chart.';

  @override
  String get unrated => '—';

  @override
  String writtenDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'You wrote on $days days.',
      one: 'You wrote on one day.',
    );
    return '$_temp0';
  }

  @override
  String ratedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You recorded $count moods.',
      one: 'You recorded one mood.',
    );
    return '$_temp0';
  }

  @override
  String moodAverage(String average) {
    return 'Average mood was $average out of 5.';
  }

  @override
  String get heatLess => 'Less';

  @override
  String get heatMore => 'More';

  @override
  String dateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String dayCount(String date, String entries) {
    return '$date · $entries';
  }

  @override
  String moodPoint(String date, String mood, String score) {
    return '$date · $mood · $score/5';
  }

  @override
  String get welcomeTitle => 'Your daily journal.\nPrivate by design.';

  @override
  String get onPhone => 'Stays on your phone';

  @override
  String get noAccount => 'No account and no cloud';

  @override
  String get localAI => 'AI that runs on-device';

  @override
  String get localOnly => 'Reflections stay on your phone';

  @override
  String get offline => 'Works offline';

  @override
  String get anywhere => 'On a bus, on a plane, anywhere';

  @override
  String get optionalModel => 'AI model, optional';

  @override
  String get start => 'Get started';

  @override
  String get skipAI => 'Skip AI for now';

  @override
  String get examplePlan => 'Walk 20 minutes\nCall home\nPlan the week';

  @override
  String get exampleDay => 'Good day';

  @override
  String get exampleWalk => 'Finished my work and went for a walk.';

  @override
  String get exampleTitle => 'Grateful for slow mornings';

  @override
  String get exampleBody => 'Tea, a quiet house and no alarm.';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get createPin => 'Create a PIN';

  @override
  String get confirmPin => 'Confirm your PIN';

  @override
  String get fourDigits => 'Choose four digits you can remember.';

  @override
  String get unlockReason => 'Enter your PIN to open your journal';

  @override
  String get biometrics => 'Use fingerprint or face';

  @override
  String get eraseDigit => 'Erase last digit';

  @override
  String get incorrect => 'Incorrect PIN. Try again.';

  @override
  String get mismatch => 'PINs didn’t match. Start again.';

  @override
  String get waitPin => 'Too many attempts. Please wait before retrying.';

  @override
  String get bioUnavailable => 'Couldn’t verify. Use your PIN.';

  @override
  String get securityError => 'Couldn’t access secure storage. Try again.';

  @override
  String get delayLabel => 'Lock after leaving';

  @override
  String get immediate => 'Immediately';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get unlockFirst =>
      'Unlock all entries and folders before turning off app lock.';

  @override
  String get lockFolder => 'Lock folder';

  @override
  String get unlockFolder => 'Remove folder lock';

  @override
  String get unlockEntry => 'Remove entry lock';

  @override
  String get viewLocked => 'View locked entries';

  @override
  String get lockAndSave => 'Save and lock this entry?';

  @override
  String get lockInfo =>
      'Use your PIN or biometrics to view it in Collections. Remove the lock to edit it.';

  @override
  String get removeLockInfo =>
      'This makes the content visible in your journal again.';

  @override
  String get aiSection => 'On-device AI';

  @override
  String get model => 'Model';

  @override
  String get notInstalled => 'Not installed';

  @override
  String get disclaimer =>
      'Reflections are not medical or mental-health advice.';

  @override
  String get reminders => 'Reminders';

  @override
  String get daily => 'Daily reminder';

  @override
  String get nudges => 'Streak nudges';

  @override
  String get remindText => 'Take a minute to write about your day.';

  @override
  String get nudgeText => 'Keep your writing streak going with a short note.';

  @override
  String get permissions =>
      'Check notification and exact alarm permissions, then try again.';

  @override
  String get off => 'Off';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get english => 'English';

  @override
  String get khmer => 'ខ្មែរ';

  @override
  String get yourData => 'Your data';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get backupHint => 'JSON or PDF';

  @override
  String get importBackup => 'Import backup';

  @override
  String get deleteAll => 'Delete all data';

  @override
  String get deleteWarning =>
      'All entries, photos, folders, reminders and settings on this device will be erased. This cannot be undone.';

  @override
  String get replaceWarning =>
      'Import replaces the current journal, including drafts and photos. Export a backup first if you want to keep it.';

  @override
  String get passwordLabel => 'Backup password';

  @override
  String get passwordHint =>
      'Use at least 12 characters. You’ll need this password to restore the backup.';

  @override
  String get repeatPassword => 'Repeat password';

  @override
  String get encryptedBackup => 'Password-protected JSON';

  @override
  String get plainBackup => 'Unencrypted JSON';

  @override
  String get pdfExport => 'PDF of published text';

  @override
  String get pdfHint => 'Excludes locked entries, drafts and photos.';

  @override
  String get plainWarning =>
      'Anyone with this file can read it. Choose a private location on this device.';

  @override
  String get backupError =>
      'Couldn’t process the backup. Check the file, password and available storage.';

  @override
  String get completed => 'Done';

  @override
  String get continueAction => 'Continue';

  @override
  String get rules => 'Journal prompts';

  @override
  String get careTitle => 'You deserve support';

  @override
  String get careBody =>
      'You don’t have to face this alone. Please contact someone you trust. If there is immediate danger, contact local emergency services now.';

  @override
  String get brightNote =>
      'You marked this as a good moment. Which little detail would you like to remember?';

  @override
  String get quietNote =>
      'This sounds like a hard day. You took a moment to put it into words, and that’s enough for today.';

  @override
  String get plainNote =>
      'You made space to notice your day. What would you want to remember about this moment a month from now?';

  @override
  String get repeatJoy => 'Make time for one small thing you enjoyed.';

  @override
  String get lightStep => 'Pick one task that can wait.';

  @override
  String get detailStep => 'Write one detail you noticed on the way home.';

  @override
  String noticed(Object topic) {
    return 'You mentioned “$topic”. What stands out about it when you look back?';
  }

  @override
  String weekCount(Object total) {
    return 'You wrote $total this week.';
  }

  @override
  String get winBody =>
      'You made time to check in. Even a single line gives you something to look back on.';

  @override
  String moodRange(Object best, Object score, Object worst) {
    return 'Your average mood was $score/5. $best had the highest rating and $worst the lowest.';
  }

  @override
  String bestDay(Object day) {
    return 'A bright spot on $day';
  }

  @override
  String topicTitle(Object topic) {
    return '“$topic” came up again';
  }

  @override
  String topicBody(Object total) {
    return 'You mentioned it in $total. What changed between those moments?';
  }

  @override
  String get topicStep => 'Write about a theme you keep coming back to.';

  @override
  String get patternLabel => 'Pattern noticed';

  @override
  String get winLabel => 'Win';

  @override
  String get ideaLabel => 'Idea';

  @override
  String get tryNext => 'Try tomorrow';

  @override
  String get skipCard => 'Skip';

  @override
  String get planAdd => 'Add to plan';

  @override
  String get planned => 'Added to tomorrow’s plan';

  @override
  String generated(Object engine) {
    return 'Generated on this phone with $engine';
  }

  @override
  String get allReviewed => 'You’ve reviewed this week’s cards.';

  @override
  String get weeklyOff => 'Weekly reflections are off.';

  @override
  String get openJournal => 'Back to journal';

  @override
  String get listening => 'Listening on this device…';

  @override
  String get voiceProblem =>
      'Offline dictation is unavailable. Check microphone access and installed speech languages.';

  @override
  String get stopVoice => 'Stop dictation';

  @override
  String get downloadModel => 'Download';

  @override
  String get resumeModel => 'Resume';

  @override
  String get pauseModel => 'Pause';

  @override
  String get wifiOnly => 'Wi-Fi only';

  @override
  String get modelSize => 'Qwen2.5 0.5B · 491 MB · Optional';

  @override
  String get modelReady => 'Installed on device';

  @override
  String get modelProgress => 'Downloading the offline model';

  @override
  String get modelError =>
      'Download interrupted. You can still use journal prompts.';

  @override
  String get needSpace =>
      'The model needs 700 MB free storage and 2 GB available memory. Journal prompts still work.';

  @override
  String get needWifi => 'Connect to Wi-Fi to continue.';

  @override
  String get modelRemove => 'Remove model files from this device?';

  @override
  String get modelPermission => 'Allow notifications to see download progress.';

  @override
  String get modelUnsupported => 'This device uses built-in journal prompts.';

  @override
  String get factMorning => 'morning';

  @override
  String get factAfternoon => 'afternoon';

  @override
  String get factEvening => 'evening';

  @override
  String get factNight => 'night';

  @override
  String get trendUp => 'Your mood lifted as the week went on';

  @override
  String get trendDown => 'The later part of the week felt heavier';

  @override
  String trendBody(String from, String to) {
    return 'Your average rating moved from $from/5 to $to/5.';
  }

  @override
  String timeTitle(String part) {
    return 'Your usual writing time: $part';
  }

  @override
  String timeBody(String total) {
    return 'That covers $total this week.';
  }
}
