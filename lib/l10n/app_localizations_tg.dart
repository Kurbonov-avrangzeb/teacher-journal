// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tajik (`tg`).
class AppLocalizationsTg extends AppLocalizations {
  AppLocalizationsTg([String locale = 'tg']) : super(locale);

  @override
  String get appTitle => 'Дафтари омӯзгор';

  @override
  String get today => 'Имрӯз';

  @override
  String get week => 'Ҳафта';

  @override
  String get groups => 'Гурӯҳҳо';

  @override
  String get settings => 'Танзимот';

  @override
  String get noLessons => 'Имрӯз дарс нест';

  @override
  String get todayHint =>
      'Пас аз танзими ҷадвал дарсҳо ва вақти дарси наздиктарин ин ҷо нишон дода мешаванд.';

  @override
  String get schedule => 'Ҷадвали дарсҳо';

  @override
  String get noSchedule => 'Ҷадвали дарсҳо ҳоло холӣ аст';

  @override
  String get weekHint =>
      'Пас аз танзими ҷадвал дарсҳо дар ин ҷо пайдо мешаванд.';

  @override
  String get previousWeek => 'Ҳафтаи гузашта';

  @override
  String get nextWeek => 'Ҳафтаи оянда';

  @override
  String get currentWeek => 'Ҳафтаи ҷорӣ';

  @override
  String get mon => 'Дш';

  @override
  String get tue => 'Сш';

  @override
  String get wed => 'Чш';

  @override
  String get thu => 'Пш';

  @override
  String get fri => 'Ҷм';

  @override
  String get sat => 'Шб';

  @override
  String get sun => 'Яш';

  @override
  String get monday => 'Душанбе';

  @override
  String get tuesday => 'Сешанбе';

  @override
  String get wednesday => 'Чоршанбе';

  @override
  String get thursday => 'Панҷшанбе';

  @override
  String get friday => 'Ҷумъа';

  @override
  String get saturday => 'Шанбе';

  @override
  String get sunday => 'Якшанбе';

  @override
  String get subjects => 'Фанҳо';

  @override
  String get students => 'Хонандагон';

  @override
  String get groupCatalog => 'Рӯйхати гурӯҳҳо';

  @override
  String get subjectCatalog => 'Феҳристи фанҳо';

  @override
  String get newGroup => 'Гурӯҳи нав';

  @override
  String get editGroup => 'Таҳрири гурӯҳ';

  @override
  String get groupName => 'Ном ё рақами гурӯҳ';

  @override
  String get findGroup => 'Ҷустуҷӯ аз рӯйи номи гурӯҳ';

  @override
  String get noGroups => 'Ҳоло гурӯҳе нест';

  @override
  String get groupsHint =>
      'Барои иловаи хонандагон ва таъйини фанҳо гурӯҳ созед.';

  @override
  String get noMatch => 'Гурӯҳе ёфт нашуд';

  @override
  String get noMatchHint => 'Дархости ҷустуҷӯро иваз кунед.';

  @override
  String get newStudent => 'Иловаи хонанда';

  @override
  String get editStudent => 'Таҳрири хонанда';

  @override
  String get lastName => 'Насаб';

  @override
  String get firstName => 'Ном';

  @override
  String get middleName => 'Номи падар';

  @override
  String get note => 'Ёддошт';

  @override
  String get optional => 'ихтиёрӣ';

  @override
  String get noStudents => 'Ҳоло хонандае илова нашудааст';

  @override
  String get newSubject => 'Фанни нав';

  @override
  String get editSubject => 'Таҳрири фан';

  @override
  String get subjectName => 'Номи фан';

  @override
  String get assignSubjects => 'Интихоби фанҳо';

  @override
  String get noSubjects => 'Ҳоло фанне нест';

  @override
  String get noAssigned => 'Ҳоло фанне таъйин нашудааст';

  @override
  String get subjectsHint =>
      'Фаннеро илова кунед, то онро дар як ё якчанд гурӯҳ истифода баред.';

  @override
  String get requiredField => 'Ин майдонро пур кунед';

  @override
  String get save => 'Сабт кардан';

  @override
  String get cancel => 'Бекор кардан';

  @override
  String get retry => 'Такрор кардан';

  @override
  String get loadError => 'Дафтар кушода нашуд';

  @override
  String get saveError => 'Тағйирот сабт нашуд. Аз нав кӯшиш кунед.';

  @override
  String get appearance => 'Намуди зоҳирӣ';

  @override
  String get theme => 'Мавзӯъ';

  @override
  String get systemTheme => 'Мавзӯи дастгоҳ';

  @override
  String get lightTheme => 'Равшан';

  @override
  String get darkTheme => 'Тира';

  @override
  String get language => 'Забони барнома';

  @override
  String get dataSection => 'Маълумот дар дастгоҳ';

  @override
  String get demoTitle => 'Маълумоти намунавӣ';

  @override
  String get demoLabel => 'Намуна';

  @override
  String get demo => 'Иловаи маълумоти намунавӣ';

  @override
  String get demoHint =>
      'Як гурӯҳ, се хонанда ва чор фан илова мешаванд. Сабтҳои шумо нигоҳ дошта мешаванд.';

  @override
  String get demoAdded => 'Маълумоти намунавӣ илова шуд';

  @override
  String studentCount(int count) {
    return '$count хонанда';
  }

  @override
  String subjectCount(int count) {
    return '$count фан';
  }
}
