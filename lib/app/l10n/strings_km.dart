// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class StringsKm extends Strings {
  StringsKm([String locale = 'km']) : super(locale);

  @override
  String get app => 'Daybook';

  @override
  String get journal => 'កំណត់ហេតុ';

  @override
  String get calendar => 'ប្រតិទិន';

  @override
  String get reflect => 'ឆ្លុះបញ្ចាំង';

  @override
  String get insights => 'ស្ថិតិ';

  @override
  String get settings => 'ការកំណត់';

  @override
  String get gallery => 'គំរូធាតុបង្ហាញ';

  @override
  String get pending => 'មកដល់ឆាប់ៗនេះ';

  @override
  String get prompt => 'សំណួរថ្ងៃនេះ';

  @override
  String get question => 'ថ្ងៃនេះ អ្វីធ្វើឱ្យអ្នកញញឹម?';

  @override
  String get great => 'ល្អណាស់';

  @override
  String get good => 'ល្អ';

  @override
  String get okay => 'ធម្មតា';

  @override
  String get low => 'មិនសូវល្អ';

  @override
  String get rough => 'ពិបាក';

  @override
  String get yellow => 'លឿង';

  @override
  String get pink => 'ផ្កាឈូក';

  @override
  String get purple => 'ស្វាយ';

  @override
  String get mint => 'បៃតងខ្ចី';

  @override
  String get blue => 'ខៀវ';

  @override
  String get grey => 'ប្រផេះ';

  @override
  String get tag => '#ការដឹងគុណ';

  @override
  String get streak => 'ថ្ងៃជាប់គ្នា';

  @override
  String get entries => 'កំណត់ហេតុ';

  @override
  String get average => 'អារម្មណ៍មធ្យម';

  @override
  String get privacy => 'ឯកជនភាព';

  @override
  String get lock => 'ចាក់សោកម្មវិធី';

  @override
  String get pin => 'ស្នាមម្រាមដៃ ឬលេខកូដ';

  @override
  String get change => 'ប្ដូរលេខកូដ';

  @override
  String get hide => 'លាក់ការមើលជាមុន';

  @override
  String get mood => 'តើអ្នកមានអារម្មណ៍យ៉ាងណា?';

  @override
  String get color => 'ពណ៌ក្រដាស';

  @override
  String get notes => 'កំណត់ត្រា';

  @override
  String get voice => 'សំឡេង';

  @override
  String get moods => 'អារម្មណ៍';

  @override
  String get folders => 'ថត';

  @override
  String get search => 'ស្វែងរក';

  @override
  String get newEntry => 'កំណត់ហេតុថ្មី';

  @override
  String get editEntry => 'កែសម្រួល';

  @override
  String get save => 'រក្សាទុក';

  @override
  String get write => 'ប៉ះដើម្បីសរសេរ។ មួយនាទីគឺគ្រប់គ្រាន់។';

  @override
  String get titleHint => 'ចំណងជើង';

  @override
  String get bodyHint => 'តើថ្ងៃនេះយ៉ាងម៉េចដែរ?';

  @override
  String words(int count) {
    return '$count ពាក្យ';
  }

  @override
  String get addTag => 'បន្ថែមស្លាក';

  @override
  String removeTag(String name) {
    return 'លុប $name';
  }

  @override
  String get tagName => 'ឈ្មោះស្លាក';

  @override
  String get add => 'បន្ថែម';

  @override
  String get draft => 'ព្រាង';

  @override
  String get draftSaved => 'បានរក្សាទុកព្រាង';

  @override
  String get discard => 'លុបព្រាង';

  @override
  String get deleteEntry => 'លុបកំណត់ហេតុ';

  @override
  String get confirmDelete => 'សកម្មភាពនេះមិនអាចត្រឡប់វិញបានទេ។';

  @override
  String get delete => 'លុប';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get retry => 'ព្យាយាមម្ដងទៀត';

  @override
  String get readError => 'មិនអាចបើកកំណត់ហេតុបានទេ។';

  @override
  String get writeError => 'មិនអាចរក្សាទុកការផ្លាស់ប្ដូរបានទេ។';

  @override
  String get photo => 'បន្ថែមរូបថត';

  @override
  String get photoError => 'សូមជ្រើសរូបភាពដែលអាចអានបាន និងតូចជាង ១០ MB។';

  @override
  String get removePhoto => 'លុបរូបថត';

  @override
  String get entryLock => 'ចាក់សោកំណត់ហេតុ';

  @override
  String get share => 'ចែករំលែកអត្ថបទ';

  @override
  String get shareError => 'មិនអាចបើកការចែករំលែកបានទេ។';

  @override
  String get more => 'ជម្រើសបន្ថែម';

  @override
  String get untitled => 'គ្មានចំណងជើង';

  @override
  String get weekly => 'ការឆ្លុះបញ្ចាំងប្រចាំសប្ដាហ៍';

  @override
  String get ready => 'សប្ដាហ៍របស់អ្នករួចរាល់ហើយ';

  @override
  String get tomorrow => 'ថ្ងៃស្អែក';

  @override
  String get fromReflection => 'ពីការឆ្លុះបញ្ចាំងរបស់អ្នក';

  @override
  String get onDevice => 'ការឆ្លុះបញ្ចាំងលើឧបករណ៍';

  @override
  String get noMood => 'មិនទាន់មានអារម្មណ៍ដែលបានកត់ត្រា';

  @override
  String streakLabel(int count) {
    return '$count ថ្ងៃជាប់គ្នា';
  }

  @override
  String get entryPhoto => 'រូបថតកំណត់ហេតុ';

  @override
  String get today => 'ថ្ងៃនេះ';

  @override
  String get previousMonth => 'ខែមុន';

  @override
  String get nextMonth => 'ខែក្រោយ';

  @override
  String get emptyDay => 'មិនមានកំណត់ហេតុសម្រាប់ថ្ងៃនេះទេ។';

  @override
  String get collections => 'បណ្ដុំកំណត់ហេតុ';

  @override
  String get searchHint => 'ស្វែងរកកំណត់ហេតុ ស្លាក អារម្មណ៍';

  @override
  String get all => 'ទាំងអស់';

  @override
  String get tags => 'ស្លាក';

  @override
  String get locked => 'បានចាក់សោ';

  @override
  String get newFolder => 'ថតថ្មី';

  @override
  String get folderName => 'ឈ្មោះថត';

  @override
  String get editFolder => 'កែសម្រួលថត';

  @override
  String get deleteFolder => 'លុបថត';

  @override
  String get keepEntries => 'កំណត់ហេតុរបស់អ្នកនឹងនៅដដែល។';

  @override
  String get move => 'ផ្លាស់ទីទៅថត';

  @override
  String get unfiled => 'គ្មានថត';

  @override
  String get sort => 'តម្រៀប';

  @override
  String get byName => 'ឈ្មោះ';

  @override
  String get byCount => 'កំណត់ហេតុច្រើនជាងគេ';

  @override
  String get newest => 'ថ្មីបំផុតមុន';

  @override
  String get oldest => 'ចាស់បំផុតមុន';

  @override
  String get noMatches => 'គ្មានកំណត់ហេតុដែលត្រូវគ្នាទេ។';

  @override
  String get clearFilter => 'សម្អាតតម្រង';

  @override
  String get emptyFolder => 'មិនទាន់មានកំណត់ហេតុក្នុងថតនេះទេ។';

  @override
  String get duplicateFolder => 'ឈ្មោះនេះកំពុងប្រើរួចហើយ។';

  @override
  String get protected =>
      'ត្រូវផ្ទៀងផ្ទាត់អត្តសញ្ញាណដើម្បីបើកធាតុដែលបានចាក់សោ។';

  @override
  String get noLocked => 'មិនមានធាតុដែលបានចាក់សោទេ។';

  @override
  String entryCount(int count) {
    return '$count កំណត់ហេតុ';
  }

  @override
  String get week => 'សប្ដាហ៍';

  @override
  String get month => 'ខែ';

  @override
  String get year => 'ឆ្នាំ';

  @override
  String get moodWeek => 'អារម្មណ៍សប្ដាហ៍នេះ';

  @override
  String get moodMonth => 'អារម្មណ៍ខែនេះ';

  @override
  String get moodYear => 'អារម្មណ៍ឆ្នាំនេះ';

  @override
  String get weekNote => 'សប្ដាហ៍របស់អ្នកក្នុងកំណត់ត្រាមួយ';

  @override
  String get monthNote => 'ខែរបស់អ្នកក្នុងកំណត់ត្រាមួយ';

  @override
  String get yearNote => 'ឆ្នាំរបស់អ្នកក្នុងកំណត់ត្រាមួយ';

  @override
  String get heatTitle => 'ការសរសេរជាប់គ្នា ១២ សប្ដាហ៍';

  @override
  String get noActivity => 'សរសេរកំណត់ហេតុដើម្បីមើលទិន្នន័យនៅទីនេះ។';

  @override
  String get addMood => 'ជ្រើសរើសអារម្មណ៍ពេលសរសេរ ដើម្បីមើលវានៅលើក្រាហ្វ។';

  @override
  String get unrated => '—';

  @override
  String writtenDays(int days) {
    return 'អ្នកបានសរសេរចំនួន $days ថ្ងៃ។';
  }

  @override
  String ratedEntries(int count) {
    return 'អ្នកបានកត់ត្រាអារម្មណ៍ចំនួន $count ដង។';
  }

  @override
  String moodAverage(String average) {
    return 'អារម្មណ៍មធ្យមគឺ $average ក្នុងចំណោម ៥។';
  }

  @override
  String get heatLess => 'តិច';

  @override
  String get heatMore => 'ច្រើន';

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
}
