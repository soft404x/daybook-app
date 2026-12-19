// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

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
}
