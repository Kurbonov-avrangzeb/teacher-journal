// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tajik (`tg`).
class AppLocalizationsTg extends AppLocalizations {
  AppLocalizationsTg([String locale = 'tg']) : super(locale);

  @override
  String get appTitle => 'Журнал ЛКТС';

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

  @override
  String get calendar => 'Тақвими таҳсил';

  @override
  String get schoolYear => 'Соли таҳсил';

  @override
  String get workingDays => 'Рӯзҳои дарсии ҳафта';

  @override
  String get holidays => 'Идҳо ва таътил';

  @override
  String get newHoliday => 'Иловаи рӯзҳои ғайридарсӣ';

  @override
  String get holidayName => 'Номи давра';

  @override
  String get editHoliday => 'Тағйири рӯзҳои ғайридарсӣ';

  @override
  String get removeHoliday => 'Ҳазфи истисно';

  @override
  String get noHolidays => 'Рӯзҳои ғайридарсӣ илова нашудаанд';

  @override
  String get bells => 'Ҷадвали зангҳо';

  @override
  String get setBell => 'Танзими занг';

  @override
  String get lessonNumber => 'Рақами дарс';

  @override
  String get startTime => 'Оғоз';

  @override
  String get endTime => 'Анҷом';

  @override
  String get dateFrom => 'Аз';

  @override
  String get dateTo => 'То';

  @override
  String get dayDate => 'Сана';

  @override
  String get newRule => 'Илова ба ҷадвал';

  @override
  String get editRule => 'Тағйири ҷадвали мунтазам';

  @override
  String get rules => 'Дарсҳои мунтазам';

  @override
  String get oneOff => 'Иловаи дарси якдафъаина';

  @override
  String get room => 'Синфхона';

  @override
  String get weekday => 'Рӯзи ҳафта';

  @override
  String get groupSubjectsRequired => 'Аввал фанро ба гурӯҳ таъйин кунед.';

  @override
  String get selectGroupSubjects => 'Гурӯҳҳо ва фан';

  @override
  String get emptySelection => 'Ақаллан як гурӯҳ интихоб кунед.';

  @override
  String get ruleHistory =>
      'Тағйир аз санаи интихобшуда амал мекунад. Дарсҳои гузаронидашуда ва кӯчонидашуда нигоҳ дошта мешаванд.';

  @override
  String get nextLesson => 'Дарси наздиктарин';

  @override
  String get noUpcoming => 'Ҳоло дарси дарпешистода нест';

  @override
  String get lessonDetails => 'Дарс';

  @override
  String get planned => 'Ба нақша гирифта шудааст';

  @override
  String get held => 'Гузаронида шуд';

  @override
  String get canceled => 'Бекор шуд';

  @override
  String get nonWorking => 'Рӯзи ғайридарсӣ';

  @override
  String get moveLesson => 'Кӯчонидани дарс';

  @override
  String get cancelLesson => 'Бекор кардани дарс';

  @override
  String get restoreLesson => 'Барқарор кардани дарс';

  @override
  String get markHeld => 'Дарс гузаронида шуд';

  @override
  String get keepRecords => 'Баҳоҳо ва ёддоштҳо бо дарс нигоҳ дошта шаванд?';

  @override
  String get confirm => 'Тасдиқ';

  @override
  String get journal => 'Дафтар';

  @override
  String get openJournal => 'Кушодани дафтар';

  @override
  String get allSubjects => 'Ҳамаи фанҳо';

  @override
  String get lastFive => '5 дарси охирин';

  @override
  String get lastTen => '10 дарси охирин';

  @override
  String get allLessons => 'Ҳамаи дарсҳо';

  @override
  String get customLimit => 'Шумораи дилхоҳ';

  @override
  String get dateRange => 'Фосилаи санаҳо';

  @override
  String get anchorDate => 'Санаи истинод';

  @override
  String get todayAction => 'Ба имрӯз';

  @override
  String get lessonCount => 'Шумораи дарсҳо';

  @override
  String get noHeldLessons => 'Ҳоло дарси гузаронидашуда нест';

  @override
  String get noJournalLessons => 'Дар давраи интихобшуда дарс нест';

  @override
  String get emptyJournalHint =>
      'Дарси ба нақша гирифташударо кушоед ё «Ҳамаи дарсҳо»-ро интихоб кунед.';

  @override
  String get studentName => 'Ному насаб';

  @override
  String get absence => 'ғ';

  @override
  String get absent => 'Ғоиб';

  @override
  String get quickEntry => 'Сабти зуд';

  @override
  String get otherEntry => 'Дигар';

  @override
  String get secondGrade => 'Баҳои дуюм';

  @override
  String get firstGrade => 'Баҳои якум';

  @override
  String get grade => 'Баҳо';

  @override
  String get gradingScale => 'Ҷадвали баҳогузорӣ';

  @override
  String get gradeScale5 => '5-хола';

  @override
  String get gradeScale100 => '100-хола';

  @override
  String get gradeComment => 'Шарҳи баҳо';

  @override
  String get cellComment => 'Шарҳи хонача';

  @override
  String get clearEntry => 'Тоза кардани хонача';

  @override
  String get questionOpen => 'Пурсидан лозим';

  @override
  String get questionClosed => 'Савол пӯшида шуд';

  @override
  String get questionText => 'Матни савол';

  @override
  String get textMark => 'Қайди матнӣ';

  @override
  String get qualitativeMark => 'Қайд';

  @override
  String get noMark => 'Бе қайд';

  @override
  String get invalidNumber => 'Рақами дурустро ворид кунед.';

  @override
  String get invalidTimes => 'Вақти анҷом бояд аз оғоз дертар бошад.';

  @override
  String get invalidDates => 'Санаи анҷом набояд пеш аз оғоз бошад.';

  @override
  String get recordSaved => 'Сабт нигоҳ дошта шуд';

  @override
  String get undo => 'Бекор кардани сабт';

  @override
  String get markHeldPrompt =>
      'Дарс ҳамчун гузаронидашуда қайд ва сабт нигоҳ дошта шавад?';

  @override
  String get absenceClearsGrades =>
      'Қайди ғоибӣ баҳоҳоро аз хонача нест мекунад. Идома диҳем?';

  @override
  String get studentCard => 'Варақаи хонанда';

  @override
  String get history => 'Таърихи дарсҳо';

  @override
  String get noGrades => 'Баҳо нест';

  @override
  String get averageGrade => 'Холи миёна';

  @override
  String get attendance => 'Ҳузур';

  @override
  String get missed => 'Ғоибиҳо';

  @override
  String get entryUnavailable => 'Сабт барои ин сана дастрас нест.';

  @override
  String get clearDateRange => 'Тоза кардани фосила';

  @override
  String get remove => 'Ҳазф';

  @override
  String get close => 'Пӯшидан';

  @override
  String get futureLesson => 'Дарси оянда';

  @override
  String get addSchoolYear => 'Танзими соли таҳсил';

  @override
  String get noBells => 'Зангҳо ҳоло танзим нашудаанд';

  @override
  String get noRules => 'Ҳоло дарси мунтазам нест';

  @override
  String get selectSameSubject =>
      'Барои дарси муштарак гурӯҳҳои дорои як фанро интихоб кунед.';

  @override
  String get periods => 'Давраҳои таҳсил';

  @override
  String get newPeriod => 'Иловаи давраи таҳсил';

  @override
  String get editPeriod => 'Тағйири давраи таҳсил';

  @override
  String get periodName => 'Номи давраи таҳсил';

  @override
  String get selectPeriod => 'Интихоби давраи таҳсил';

  @override
  String get noPeriods => 'Давраҳои таҳсил ҳоло муайян нашудаанд';

  @override
  String get recordActions => 'Амалҳо бо сабт';

  @override
  String get archiveRecord => 'Ба бойгонӣ';

  @override
  String get archivedRecord => 'Дар бойгонӣ';

  @override
  String get deleteForever => 'Ҳамеша ҳазф кардан';

  @override
  String get historyArchiveHint =>
      'Таърихи дарсҳо ё баҳоҳо мавҷуд аст. Бойгонӣ онро нигоҳ медорад.';

  @override
  String get deleteGroupDetails =>
      'Гурӯҳ, аъзогӣ, ҷадвал ва сабтҳои дафтари ин гурӯҳ ҳазф мешаванд. Варақаҳои хонандагон, фанҳо ва таърихи гурӯҳҳои дигар мемонанд.';

  @override
  String get deleteStudentDetails =>
      'Варақа, акс, аъзогӣ дар ҳамаи гурӯҳҳо, баҳоҳо ва сабтҳои ин хонанда ҳазф мешаванд.';

  @override
  String get deleteSubjectDetails =>
      'Фан аз ҳамаи гурӯҳҳо ҳазф мешавад. Ҷадвал, дарсҳо, баҳоҳо ва ёддоштҳои он ҳазф мешаванд.';

  @override
  String get deleteRuleDetails =>
      'Ҳамаи нусхаҳои ин такрор, дарсҳо, баҳоҳо ва ёддоштҳояш ҳазф мешаванд. Такрорҳои дигар мемонанд.';

  @override
  String get deleteLessonDetails =>
      'Танҳо ин дарс бо баҳоҳо ва ёддоштҳояш ҳазф мешавад. Дарсҳои дигар мемонанд.';

  @override
  String get removeStudentFromGroup => 'Хориҷ кардан аз гурӯҳ';

  @override
  String get removeStudentDetails =>
      'Хонанда аз ҳайати ҷорӣ хориҷ мешавад. Варақа, акс, баҳоҳои гузашта ва таърих мемонанд.';

  @override
  String get formerStudent => 'Аз гурӯҳ баромадааст';

  @override
  String get studentDirectory => 'Феҳристи хонандагон';

  @override
  String get assignSchedule => 'Таъйини дарсҳо';

  @override
  String get groupSchedule => 'Ҷадвали гурӯҳ';

  @override
  String get stopRule => 'Қатъи такрорҳои оянда';

  @override
  String get stopRuleDetails =>
      'Аз санаи интихобшуда дарсҳои ояндаи банақшагирифташуда нест мешаванд. Дарсҳои гузашта, сабтҳо ва бекоркуниҳо мемонанд.';

  @override
  String get archiveLesson => 'Ба бойгонӣ бурдани дарс';

  @override
  String get restoreArchive => 'Баргардондан аз бойгонӣ';

  @override
  String get photo => 'Акси хонанда';

  @override
  String get addPhoto => 'Иловаи акс';

  @override
  String get changePhoto => 'Иваз кардани акс';

  @override
  String get removePhoto => 'Ҳазфи акс';

  @override
  String get removePhotoDetails => 'Акс аз варақаи хонанда ҳазф мешавад.';

  @override
  String get photoError => 'Акс коркард нашуд. Акси дигарро интихоб кунед.';

  @override
  String get multiWeekdays => 'Рӯзҳои ҳафта';

  @override
  String get selectWeekday => 'Ақаллан як рӯзи ҳафтаро интихоб кунед.';

  @override
  String get editOneOff => 'Таҳрири дарси якдафъаина';

  @override
  String get backup => 'Нусхаҳои эҳтиётӣ';

  @override
  String get makeBackup => 'Сохтани нусха';

  @override
  String get restoreBackup => 'Барқарор кардан аз файл';

  @override
  String get saveRecovery => 'Сабти нусхаи муҳофизатӣ';

  @override
  String get backupInfo =>
      'Нусха гурӯҳҳо, хонандагон бо аксҳо, ҷадвал, баҳоҳо, ёддоштҳо ва танзимотро дар бар мегирад.';

  @override
  String get lastBackup => 'Нусхаи охирини захирашуда';

  @override
  String get noBackup => 'Нусха ҳоло сабт нашудааст';

  @override
  String get fileSaved => 'Файл сабт шуд';

  @override
  String get fileError => 'Файл кушода ё сабт нашуд.';

  @override
  String get invalidBackup =>
      'Файл осеб дидааст ё ин версия дастгирӣ намешавад.';

  @override
  String get restoreWarning =>
      'Маълумоти ҷорӣ бо нусха иваз мешавад. Пеш аз иваз нусхаи муҳофизатӣ сабт мешавад.';

  @override
  String get restoreDone => 'Маълумот барқарор шуд';

  @override
  String get restoreFailed =>
      'Барқароркунӣ ноком шуд. Маълумоти ҷорӣ нигоҳ дошта шуд.';

  @override
  String get lessonRecords => 'Дарсҳо';

  @override
  String get gradeRecords => 'Баҳоҳо';

  @override
  String get importStudents => 'Воридоти хонандагон';

  @override
  String get importInput =>
      'Дар ҳар сатр як хонанда. Аввал насаб, баъд ном ва номи падар (агар бошад).';

  @override
  String get openExcel => 'Кушодани Excel';

  @override
  String get previewImport => 'Санҷиши рӯйхат';

  @override
  String get duplicateStudent => 'Такрори эҳтимолӣ';

  @override
  String get invalidStudent => 'Насаб ва номро санҷед';

  @override
  String get importReady => 'Барои илова омодаанд';

  @override
  String get importVerifyHint =>
      'Такрорҳо ва сатрҳои нопурра гузаронда мешаванд. Рӯйхатро ислоҳ кунед ё сатрҳои омодаро илова кунед.';

  @override
  String get importTooLarge => 'Рӯйхат набояд аз 1000 сатр зиёд бошад.';

  @override
  String get exportJournal => 'Содироти дафтар';

  @override
  String get exportExcel => 'Сабти Excel';

  @override
  String get exportPdf => 'Сабти PDF';

  @override
  String get exportFormat => 'Формати файл';

  @override
  String get reminders => 'Ёдраскунии дарсҳо';

  @override
  String get reminderOff => 'Хомӯшанд';

  @override
  String get reminderMinutes => 'Чанд дақиқа пеш ёдрас шавад';

  @override
  String get reminderPermission =>
      'Огоҳиномаҳоро дар танзимоти Android иҷозат диҳед.';

  @override
  String get reminderIntro =>
      'Ёдраскуниҳо бекоркунӣ ва кӯчониданро ба назар мегиранд. Android метавонад расониданро ҳангоми сарфаи барқ ба таъхир гузорад.';

  @override
  String get month => 'Моҳ';

  @override
  String get prevMonth => 'Моҳи гузашта';

  @override
  String get nextMonth => 'Моҳи оянда';

  @override
  String get currentMonth => 'Моҳи ҷорӣ';

  @override
  String get chooseScheduleDate => 'Гузариш ба сана';

  @override
  String get chooseLesson => 'Дарсро интихоб кунед';

  @override
  String get chooseLessonGroup => 'Гурӯҳро интихоб кунед';

  @override
  String get lessonActions => 'Амалҳои дарс';

  @override
  String get noLessonsForDate => 'Дар ин сана дарс нест';

  @override
  String get startsOn => 'Санаи оғоз';

  @override
  String get endsOn => 'Санаи анҷом';

  @override
  String get historicalRuleHint =>
      'Агар дарсҳо пештар сар шуда бошанд, санаи оғози гузаштаро интихоб кунед. Дар тақвим солро иваз ё санаро дастӣ ворид кунед.';

  @override
  String get monthNames =>
      'январ;феврал;март;апрел;май;июн;июл;август;сентябр;октябр;ноябр;декабр';

  @override
  String get journalAppearance => 'Намуди дафтар';

  @override
  String get cellWidth => 'Паҳнои сутун';

  @override
  String get rowHeight => 'Баландии сатр';

  @override
  String get gradeSize => 'Андозаи баҳо';

  @override
  String get journalFont => 'Ҳуруфи дафтар';

  @override
  String get systemFont => 'Системавӣ';

  @override
  String get serifFont => 'Бо сарак';

  @override
  String get resetAppearance => 'Барқарор кардани намуди пешфарз';

  @override
  String get previewAppearance => 'Пешнамоиши ҷадвал';

  @override
  String get appearanceHint => 'Танзимот ба ҷадвали дафтар татбиқ мешавад.';

  @override
  String get schedulePhoto => 'Акси ҷадвали дарсҳо';

  @override
  String get schedulePhotoHint =>
      'Барои маълумот акси ҷадвалро илова кунед. Барои калон кардан онро кушоед.';

  @override
  String get zoomPhoto => 'Калон кардани акс';

  @override
  String get removeSchedulePhoto => 'Акси ҷадвал ҳазф шавад?';

  @override
  String get termGrades => 'Баҳоҳои ҷамъбастӣ';

  @override
  String get termGrade => 'Баҳои ҷамъбастӣ';

  @override
  String get noTermGrade => 'Баҳои ҷамъбастӣ гузошта нашудааст';

  @override
  String get termGradesHint =>
      'Дар танзимоти тақвим давраи таҳсилро илова кунед.';

  @override
  String get deletePeriodDetails =>
      'Давраи таҳсил ва баҳоҳои ҷамъбастии он ҳазф мешаванд. Баҳоҳои дарсҳои алоҳида мемонанд.';

  @override
  String get groupStatistics => 'Омори гурӯҳ';

  @override
  String get yearStatistics => 'Тамоми соли таҳсил';

  @override
  String get conductedLessons => 'Дарсҳои гузаронидашуда';

  @override
  String get gradedMarks => 'Баҳоҳои ададӣ';

  @override
  String get visitCount => 'Ҳузурҳо';

  @override
  String get selectSubject => 'Фанро интихоб кунед';

  @override
  String get chooseYear => 'Соли таҳсил';

  @override
  String get personalization => 'Фардисозӣ';

  @override
  String get gradeColors => 'Ранги баҳоҳо ва қайдҳо';

  @override
  String get personalThemes => 'Мавзӯъҳо';

  @override
  String get branding => 'Ном ва нишона';

  @override
  String get journalLayout => 'Ороиши маҷалла';

  @override
  String get highlightMode => 'Ҷудокунӣ бо ранг';

  @override
  String get inkHighlight => 'Ранги матн';

  @override
  String get fillHighlight => 'Ранги замина';

  @override
  String get bothHighlight => 'Ранги матн ва замина';

  @override
  String get noHighlight => 'Бе ҷудокунии рангӣ';

  @override
  String get commentIndicators => 'Нишонаҳои шарҳро нишон додан';

  @override
  String get fivePointColors => 'Ҷадвали панҷхола ва қайдҳо';

  @override
  String get hundredPointColors => 'Фосилаҳои ҷадвали садхола';

  @override
  String get plusColor => 'Ҷамъ (+)';

  @override
  String get minusColor => 'Тарҳ (−)';

  @override
  String get textColorMark => 'Қайди матнӣ';

  @override
  String get questionColor => 'Пурсидан лозим (•)';

  @override
  String get absenceColor => 'Ғоиб';

  @override
  String get addBand => 'Иловаи фосила';

  @override
  String get removeBand => 'Нест кардани фосила';

  @override
  String get bandStart => 'Аз';

  @override
  String get bandEnd => 'То';

  @override
  String get rangeBounds =>
      'Ададҳои бутуни аз 0 то 100 ворид кунед. Оғоз бояд аз охир калон набошад.';

  @override
  String get rangeGap =>
      'Фосилаҳо бояд ҳамаи баҳоҳои аз 0 то 100-ро бе холигӣ дар бар гиранд.';

  @override
  String get rangeOverlap =>
      'Фосилаҳо ҳамдигарро мепӯшонанд. Ҳар баҳо бояд танҳо ба як фосила дохил шавад.';

  @override
  String get chooseColor => 'Интихоби ранг';

  @override
  String get hexColor => 'Рамзи ранг, мисли #2868AB';

  @override
  String get invalidHex => 'Шаш аломати шонздаҳӣ ворид кунед.';

  @override
  String get presetClassic => 'Классикӣ';

  @override
  String get presetPaper => 'Маҷаллаи коғазӣ';

  @override
  String get presetOcean => 'Уқёнус';

  @override
  String get presetForest => 'Ҷангал';

  @override
  String get presetLavender => 'Лаванда';

  @override
  String get presetGraphite => 'Графит';

  @override
  String get themeModeLabel => 'Реҷаи ороиш';

  @override
  String get accentColor => 'Ранги асосӣ';

  @override
  String get defaultAccent => 'Ранги мавзӯъ';

  @override
  String get insideTitle => 'Ном дар дохили барнома';

  @override
  String get titleRequired => 'Номро ворид кунед.';

  @override
  String get titleTooLong => 'Ном бояд аз 40 аломат зиёд набошад.';

  @override
  String get launcherLabelInfo => 'Дар экрани асосӣ ном Журнал ЛКТС мемонад.';

  @override
  String get launcherIconLabel => 'Нишона дар экрани асосии Android';

  @override
  String get launcherDelay =>
      'Навсозии нишона дар экрани асосии Android метавонад дертар сурат гирад.';

  @override
  String get launcherFailure =>
      'Android нишонаи навро татбиқ накард. Барнома ҳангоми оғоз дубора кӯшиш мекунад.';

  @override
  String get launcherAndroidOnly =>
      'Нишонаҳои экрани асосӣ дар Android дастрасанд.';

  @override
  String get iconJournal => 'Маҷалла';

  @override
  String get iconBook => 'Китоб';

  @override
  String get iconCalendar => 'Тақвим';

  @override
  String get iconCap => 'Кулоҳи хатм';

  @override
  String get iconInitials => 'Ҳарфҳои TJ';

  @override
  String get iconMinimal => 'Аломати тасдиқ';

  @override
  String get chosenIcon => 'Нишонаи ҷорӣ';

  @override
  String get nameWidth => 'Паҳнои сутуни ному насаб';

  @override
  String get nameSize => 'Андозаи ному насаб';

  @override
  String get dateSize => 'Андозаи сарлавҳаи санаҳо';

  @override
  String get density => 'Зичии ҷадвал';

  @override
  String get densityCompact => 'Фишурда';

  @override
  String get densityNormal => 'Муқаррарӣ';

  @override
  String get densitySpacious => 'Васеъ';

  @override
  String get gridLines => 'Хатҳои ҷадвалро нишон додан';

  @override
  String get lineStrength => 'Равшании хатҳо';

  @override
  String get highlightSelection => 'Сатр ва сутуни интихобшударо ҷудо кардан';

  @override
  String get highlightCurrent => 'Дарси ҷориро ҷудо кардан';

  @override
  String get resetPalette => 'Барқарор кардани рангҳо ва қайдҳо';

  @override
  String get resetTheme => 'Барқарор кардани мавзӯъ';

  @override
  String get resetBranding => 'Барқарор кардани ном ва нишонаи пешфарз';

  @override
  String get resetTitle => 'Барқарор кардани номи Журнал ЛКТС';

  @override
  String get resetIcon => 'Барқарор кардани нишонаи пешфарз';

  @override
  String get resetPersonalization => 'Барқарор кардани ҳамаи танзимоти фардӣ';

  @override
  String get confirmPersonalizationReset =>
      'Рангҳо, мавзӯъ, ном, нишона ва танзимоти пешфарзи ҷадвал барқарор шаванд? Гурӯҳҳо, хонандагон, ҷадвали дарсҳо, баҳоҳо ва ёддоштҳо нигоҳ дошта мешаванд.';

  @override
  String get exampleComment => 'Ба ҳар ду савол ҷавоб дод.';

  @override
  String get backupEncrypted => 'Эҷоди нусха бо рамз';

  @override
  String get backupPassword => 'Рамзи нусхаи эҳтиётӣ';

  @override
  String get backupPasswordHint =>
      'Рамзро дар хотир нигоҳ доред. Бе он нусха кушода намешавад.';

  @override
  String get backupWrongPassword => 'Рамз нодуруст аст ё файл осеб дидааст.';

  @override
  String get backupWithoutPhotos => 'Бе аксҳои хонандагон сабт кардан';

  @override
  String get backupSizeExceeded => 'Андозаи файл аз ҳадди 64 МиБ зиёд аст.';

  @override
  String get backupPasswordAgain => 'Рамзро такрор кунед';

  @override
  String get todayLessons => 'Дарсҳои имрӯз';

  @override
  String get groupFilterAll => 'Ҳама';

  @override
  String get groupFilterFavorites => 'Писандидаҳо';

  @override
  String get groupFilterArchive => 'Бойгонӣ';

  @override
  String get groupSearchPrompt => 'Ҷустуҷӯи гурӯҳ ё хонанда';

  @override
  String get favoriteGroupAdd => 'Ба писандидаҳо илова кардан';

  @override
  String get favoriteGroupRemove => 'Аз писандидаҳо хориҷ кардан';

  @override
  String get schoolSettings => 'Раванди таълим';

  @override
  String todayLessonCount(int count) {
    return '$count дарс';
  }

  @override
  String get lessonTopic => 'Мавзӯи дарс';

  @override
  String get lessonHomework => 'Вазифаи хонагӣ';

  @override
  String get homeworkDue => 'Муҳлати супоридан';

  @override
  String get copyPriorTopic => 'Мисли дафъаи гузашта';

  @override
  String get noPriorTopic => 'Мавзӯи пешина ёфт нашуд';

  @override
  String get topicSearch => 'Ҷустуҷӯи мавзӯъҳои дарс';

  @override
  String get bulkInput => 'Сабти фаврии дарс';

  @override
  String get bulkEveryonePresent => 'Дарс гузашт, ҳама ҳозиранд';

  @override
  String get bulkByRoster => 'Сабт аз рӯйи рӯйхат';

  @override
  String get bulkAbsent => 'Ғоибонро қайд кардан';

  @override
  String get bulkNext => 'Хонандаи навбатӣ';

  @override
  String get bulkReady => 'Сабтҳо захира шуданд';

  @override
  String get bulkClearGrade =>
      'Ҳангоми қайди ғоибӣ баҳои ин хонандагон барои дарс ҳазф мешавад.';

  @override
  String get entrySaving => 'Сабтҳо захира мешаванд…';

  @override
  String get commentTemplates => 'Қолабҳои шарҳ';

  @override
  String get templateNew => 'Илова кардани қолаб';

  @override
  String get templateText => 'Матни қолаб';

  @override
  String get templateStarterOne => 'Кори хуб!';

  @override
  String get templateStarterTwo =>
      'Мавзӯъро такрор кун ва хатоҳоро ислоҳ намо.';

  @override
  String get templateStarterThree => 'Вазифаи хонагӣ иҷро шуд.';

  @override
  String get templateLimit => 'То 30 қолаб сабт кардан мумкин аст.';

  @override
  String get moveUp => 'Ба боло гузарондан';

  @override
  String get moveDown => 'Ба поён гузарондан';

  @override
  String get parentContacts => 'Тамосҳои волидайн';

  @override
  String get contactAdd => 'Илова кардани тамос';

  @override
  String get contactName => 'Номи шахс';

  @override
  String get contactRole => 'Нақш';

  @override
  String get contactMother => 'Модар';

  @override
  String get contactFather => 'Падар';

  @override
  String get contactGuardian => 'Парастор';

  @override
  String get contactPhone => 'Рақами телефон';

  @override
  String get contactPhoneInvalid => 'Рақами телефонро санҷед.';

  @override
  String get contactCall => 'Занг задан';

  @override
  String get contactAppUnavailable => 'Барнома барои ин амал дастрас нест.';

  @override
  String get workTypes => 'Навъҳо ва вазни корҳо';

  @override
  String get workCurrent => 'Ҷорӣ';

  @override
  String get workOral => 'Ҷавоби шифоҳӣ';

  @override
  String get workIndependent => 'Кори мустақил';

  @override
  String get workTest => 'Кори санҷишӣ';

  @override
  String get workDictation => 'Диктант';

  @override
  String get workReport => 'Реферат';

  @override
  String get workType => 'Навъи кор';

  @override
  String get workWeight => 'Вазни баҳо';

  @override
  String get showWorkTypes => 'Нишонаҳои навъи корро нишон додан';

  @override
  String get suggestTerm => 'Пешниҳод аз баҳои миёна';

  @override
  String get annualGrade => 'Баҳои солона';

  @override
  String get roundingThreshold => 'Ҳадди гирдкунӣ ба боло';

  @override
  String get minimumGrades => 'Ҳадди ақали баҳоҳо';

  @override
  String get fewGrades => 'Баҳоҳо каманд';

  @override
  String get keepManualGrade => 'Баҳои дастӣ нигоҳ дошта мешавад';

  @override
  String get selectProposals => 'Баҳоҳои интихобшударо тасдиқ кардан';

  @override
  String get importAddDuplicate => 'Ҳамчун хонандаи дигар илова кардан';

  @override
  String get importSkipRow => 'Сатрро гузарондан';

  @override
  String get importLine => 'Сатр';

  @override
  String get importAdded => 'Илова шуд';

  @override
  String get importSkipped => 'Гузаронда шуд';

  @override
  String get importEditRow => 'Сатрро ислоҳ кардан';

  @override
  String get globalSearch => 'Ҷустуҷӯ дар маҷалла';

  @override
  String get studentReport => 'Ҳисоботи хонанда дар PDF';

  @override
  String get shareReport => 'Мубодилаи PDF';

  @override
  String get reportLanguage => 'Забони ҳисобот';

  @override
  String get attention => 'Ба таваҷҷуҳ ниёз доранд';

  @override
  String get attentionDrop => 'Пастшавии баҳои миёна';

  @override
  String get attentionAbsences => 'Ғоибиҳои пайдарпай';

  @override
  String get attentionQuestions => 'Кайҳо боз напурсидаанд';

  @override
  String get attentionNoGrades => 'Дар давра баҳо нест';

  @override
  String get attentionClear => 'Аз рӯйи қоидаҳои интихобшуда мувофиқат нест';

  @override
  String get demoMath => 'Математика';

  @override
  String get demoPhysics => 'Физика';

  @override
  String get demoComputing => 'Информатика';

  @override
  String get demoTajik => 'Забони тоҷикӣ';

  @override
  String get demoGroupName => '10 «А»';

  @override
  String get demoLastOne => 'Раҳимзода';

  @override
  String get demoFirstOne => 'Меҳрона';

  @override
  String get demoLastTwo => 'Каримов';

  @override
  String get demoFirstTwo => 'Ҷамшед';

  @override
  String get demoLastThree => 'Алексеева';

  @override
  String get demoFirstThree => 'Анна';

  @override
  String get scheduleDraft => 'Тағйироти дарс сабт нашуданд';

  @override
  String get discardDraft => 'Даст кашидан аз тағйирот';

  @override
  String get scheduleHelp => 'Ин чӣ гуна кор мекунад';

  @override
  String get scheduleGrid => 'Ҷадвал';

  @override
  String get scheduleList => 'Рӯйхат';

  @override
  String get scheduleManagement => 'Идоракунии ҷадвали дарсҳо';

  @override
  String get scheduleActions => 'Амалҳои ҷадвали дарсҳо';

  @override
  String get addScheduleLesson => 'Илова кардани дарс';

  @override
  String get calendarPeriods => 'Давраҳо';

  @override
  String get calendarBells => 'Зангҳо';

  @override
  String get calendarHolidays => 'Рӯзҳои истироҳат';

  @override
  String get settingsApp => 'Барнома';

  @override
  String get settingsProtection => 'Маълумот ва муҳофизат';

  @override
  String get emptyGroupArchive => 'Дар бойгонӣ ҳоло гурӯҳ нест';

  @override
  String get clearSearch => 'Пок кардани ҷустуҷӯ';

  @override
  String get scheduleDots => 'Нуқта зери сана мавҷудияти дарсро нишон медиҳад';

  @override
  String get groupOverview => 'Шарҳи гурӯҳ';

  @override
  String get findStudent => 'Ёфтани хонанда';

  @override
  String get studentHistoryTab => 'Таърих';

  @override
  String get studentContactsTab => 'Тамосҳо';

  @override
  String get scheduleWeekdaysShort => 'Дш;Сш;Чш;Пш;Ҷм;Шб;Як';

  @override
  String get lessonTimeHeader => 'Вақт';

  @override
  String get settingsCalendarHint => 'Давраҳо, таътил ва рӯзҳои истироҳат';

  @override
  String get settingsBellsHint => 'Вақти оғоз ва анҷоми дарсҳо';

  @override
  String get settingsWorkTypesHint =>
      'Навъҳои баҳо ва таъсири онҳо ба холи миёна';

  @override
  String get settingsPersonalizationHint =>
      'Мавзӯъҳо, рангҳо, намуди журнал ва нишона';

  @override
  String get settingsTemplatesHint => 'Ибораҳои омода барои журнал';

  @override
  String get settingsImportExport => 'Воридот ва содирот';

  @override
  String get settingsTransferFormats => 'Хонандагон ва журнал · XLSX, CSV, PDF';

  @override
  String get settingsImportFormats => 'Рӯйхат аз XLSX, CSV ё матн';

  @override
  String get settingsExportFormats => 'Журнали гурӯҳ дар XLSX ё PDF';

  @override
  String settingsReminderDelay(int minutes) {
    return '$minutes дақ пеш';
  }

  @override
  String get markGroupLabel => 'Қайдҳо';

  @override
  String get gradesGroupLabel => 'Баҳоҳо';

  @override
  String get gradeExcellent => 'Аъло';

  @override
  String get gradeGood => 'Хуб';

  @override
  String get gradeFair => 'Қаноатбахш';

  @override
  String get gradePoor => 'Ғайриқаноатбахш';

  @override
  String get gradeVeryPoor => 'Хеле бад';

  @override
  String get paletteInkShort => 'Матн';

  @override
  String get paletteFillShort => 'Замина';

  @override
  String get paletteBothShort => 'Ҳар ду';

  @override
  String get paletteStyleHint => 'Намуди қайдҳоро иваз мекунад';

  @override
  String get extraSizes => 'Андозаҳои иловагӣ';

  @override
  String get backupContains => 'Ба нусха чӣ дохил мешавад';

  @override
  String get workWeightExample => 'Намунаи ҳисоб';

  @override
  String workWeightSummary(String average) {
    return 'Холи миёна: $average';
  }

  @override
  String get subjectSearchHint => 'Ҷустуҷӯи фан';

  @override
  String get activeCatalog => 'Фаъол';

  @override
  String get emptySubjectArchive => 'Бойгонии фанҳо холӣ аст';

  @override
  String subjectGroupCount(int count) {
    return '$count гурӯҳ';
  }

  @override
  String get recurringShort => 'Мунтазам';

  @override
  String get oneTimeShort => 'Якдафъаина';

  @override
  String get recentLessonsLabel => 'Дарсҳои охирин';
}
