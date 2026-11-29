// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_tg.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('tg'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Журнал ЛКТС'**
  String get appTitle;

  /// No description provided for @today.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get today;

  /// No description provided for @week.
  ///
  /// In ru, this message translates to:
  /// **'Неделя'**
  String get week;

  /// No description provided for @groups.
  ///
  /// In ru, this message translates to:
  /// **'Группы'**
  String get groups;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @noLessons.
  ///
  /// In ru, this message translates to:
  /// **'Занятий на сегодня нет'**
  String get noLessons;

  /// No description provided for @todayHint.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся занятия и время ближайшего урока, когда будет настроено расписание.'**
  String get todayHint;

  /// No description provided for @schedule.
  ///
  /// In ru, this message translates to:
  /// **'Расписание'**
  String get schedule;

  /// No description provided for @noSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Расписание пока пусто'**
  String get noSchedule;

  /// No description provided for @weekHint.
  ///
  /// In ru, this message translates to:
  /// **'Занятия появятся здесь после настройки расписания.'**
  String get weekHint;

  /// No description provided for @previousWeek.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущая неделя'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In ru, this message translates to:
  /// **'Следующая неделя'**
  String get nextWeek;

  /// No description provided for @currentWeek.
  ///
  /// In ru, this message translates to:
  /// **'Текущая неделя'**
  String get currentWeek;

  /// No description provided for @mon.
  ///
  /// In ru, this message translates to:
  /// **'Пн'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In ru, this message translates to:
  /// **'Вт'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In ru, this message translates to:
  /// **'Ср'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In ru, this message translates to:
  /// **'Чт'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In ru, this message translates to:
  /// **'Пт'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In ru, this message translates to:
  /// **'Сб'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In ru, this message translates to:
  /// **'Вс'**
  String get sun;

  /// No description provided for @monday.
  ///
  /// In ru, this message translates to:
  /// **'Понедельник'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In ru, this message translates to:
  /// **'Вторник'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In ru, this message translates to:
  /// **'Среда'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In ru, this message translates to:
  /// **'Четверг'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In ru, this message translates to:
  /// **'Пятница'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In ru, this message translates to:
  /// **'Суббота'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In ru, this message translates to:
  /// **'Воскресенье'**
  String get sunday;

  /// No description provided for @subjects.
  ///
  /// In ru, this message translates to:
  /// **'Предметы'**
  String get subjects;

  /// No description provided for @students.
  ///
  /// In ru, this message translates to:
  /// **'Ученики'**
  String get students;

  /// No description provided for @groupCatalog.
  ///
  /// In ru, this message translates to:
  /// **'Список групп'**
  String get groupCatalog;

  /// No description provided for @subjectCatalog.
  ///
  /// In ru, this message translates to:
  /// **'Справочник предметов'**
  String get subjectCatalog;

  /// No description provided for @newGroup.
  ///
  /// In ru, this message translates to:
  /// **'Новая группа'**
  String get newGroup;

  /// No description provided for @editGroup.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать группу'**
  String get editGroup;

  /// No description provided for @groupName.
  ///
  /// In ru, this message translates to:
  /// **'Название или номер группы'**
  String get groupName;

  /// No description provided for @findGroup.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по названию группы'**
  String get findGroup;

  /// No description provided for @noGroups.
  ///
  /// In ru, this message translates to:
  /// **'Групп пока нет'**
  String get noGroups;

  /// No description provided for @groupsHint.
  ///
  /// In ru, this message translates to:
  /// **'Создайте группу, чтобы добавить учеников и назначить предметы.'**
  String get groupsHint;

  /// No description provided for @noMatch.
  ///
  /// In ru, this message translates to:
  /// **'Группы не найдены'**
  String get noMatch;

  /// No description provided for @noMatchHint.
  ///
  /// In ru, this message translates to:
  /// **'Попробуйте изменить запрос.'**
  String get noMatchHint;

  /// No description provided for @newStudent.
  ///
  /// In ru, this message translates to:
  /// **'Добавить ученика'**
  String get newStudent;

  /// No description provided for @editStudent.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать ученика'**
  String get editStudent;

  /// No description provided for @lastName.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия'**
  String get lastName;

  /// No description provided for @firstName.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get firstName;

  /// No description provided for @middleName.
  ///
  /// In ru, this message translates to:
  /// **'Отчество'**
  String get middleName;

  /// No description provided for @note.
  ///
  /// In ru, this message translates to:
  /// **'Заметка'**
  String get note;

  /// No description provided for @optional.
  ///
  /// In ru, this message translates to:
  /// **'необязательно'**
  String get optional;

  /// No description provided for @noStudents.
  ///
  /// In ru, this message translates to:
  /// **'Ученики ещё не добавлены'**
  String get noStudents;

  /// No description provided for @newSubject.
  ///
  /// In ru, this message translates to:
  /// **'Новый предмет'**
  String get newSubject;

  /// No description provided for @editSubject.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать предмет'**
  String get editSubject;

  /// No description provided for @subjectName.
  ///
  /// In ru, this message translates to:
  /// **'Название предмета'**
  String get subjectName;

  /// No description provided for @assignSubjects.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать предметы'**
  String get assignSubjects;

  /// No description provided for @noSubjects.
  ///
  /// In ru, this message translates to:
  /// **'Предметов пока нет'**
  String get noSubjects;

  /// No description provided for @noAssigned.
  ///
  /// In ru, this message translates to:
  /// **'Предметы ещё не назначены'**
  String get noAssigned;

  /// No description provided for @subjectsHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте предмет, чтобы использовать его в одной или нескольких группах.'**
  String get subjectsHint;

  /// No description provided for @requiredField.
  ///
  /// In ru, this message translates to:
  /// **'Заполните это поле'**
  String get requiredField;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @loadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть журнал'**
  String get loadError;

  /// No description provided for @saveError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить изменения. Попробуйте ещё раз.'**
  String get saveError;

  /// No description provided for @appearance.
  ///
  /// In ru, this message translates to:
  /// **'Внешний вид'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get theme;

  /// No description provided for @systemTheme.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get darkTheme;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык интерфейса'**
  String get language;

  /// No description provided for @dataSection.
  ///
  /// In ru, this message translates to:
  /// **'Данные на устройстве'**
  String get dataSection;

  /// No description provided for @demoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Демонстрационные данные'**
  String get demoTitle;

  /// No description provided for @demoLabel.
  ///
  /// In ru, this message translates to:
  /// **'Демо'**
  String get demoLabel;

  /// No description provided for @demo.
  ///
  /// In ru, this message translates to:
  /// **'Добавить демонстрационные данные'**
  String get demo;

  /// No description provided for @demoHint.
  ///
  /// In ru, this message translates to:
  /// **'Будут добавлены одна группа, три ученика и четыре предмета. Ваши записи сохранятся.'**
  String get demoHint;

  /// No description provided for @demoAdded.
  ///
  /// In ru, this message translates to:
  /// **'Демонстрационные данные добавлены'**
  String get demoAdded;

  /// No description provided for @studentCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} ученик} few{{count} ученика} many{{count} учеников} other{{count} ученика}}'**
  String studentCount(int count);

  /// No description provided for @subjectCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} предмет} few{{count} предмета} many{{count} предметов} other{{count} предмета}}'**
  String subjectCount(int count);

  /// No description provided for @calendar.
  ///
  /// In ru, this message translates to:
  /// **'Учебный календарь'**
  String get calendar;

  /// No description provided for @schoolYear.
  ///
  /// In ru, this message translates to:
  /// **'Учебный год'**
  String get schoolYear;

  /// No description provided for @workingDays.
  ///
  /// In ru, this message translates to:
  /// **'Учебные дни недели'**
  String get workingDays;

  /// No description provided for @holidays.
  ///
  /// In ru, this message translates to:
  /// **'Праздники и каникулы'**
  String get holidays;

  /// No description provided for @newHoliday.
  ///
  /// In ru, this message translates to:
  /// **'Добавить неучебные даты'**
  String get newHoliday;

  /// No description provided for @holidayName.
  ///
  /// In ru, this message translates to:
  /// **'Название периода'**
  String get holidayName;

  /// No description provided for @editHoliday.
  ///
  /// In ru, this message translates to:
  /// **'Изменить неучебные даты'**
  String get editHoliday;

  /// No description provided for @removeHoliday.
  ///
  /// In ru, this message translates to:
  /// **'Удалить исключение'**
  String get removeHoliday;

  /// No description provided for @noHolidays.
  ///
  /// In ru, this message translates to:
  /// **'Неучебные даты не добавлены'**
  String get noHolidays;

  /// No description provided for @bells.
  ///
  /// In ru, this message translates to:
  /// **'Расписание звонков'**
  String get bells;

  /// No description provided for @setBell.
  ///
  /// In ru, this message translates to:
  /// **'Настроить звонок'**
  String get setBell;

  /// No description provided for @lessonNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер урока'**
  String get lessonNumber;

  /// No description provided for @startTime.
  ///
  /// In ru, this message translates to:
  /// **'Начало'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In ru, this message translates to:
  /// **'Окончание'**
  String get endTime;

  /// No description provided for @dateFrom.
  ///
  /// In ru, this message translates to:
  /// **'С'**
  String get dateFrom;

  /// No description provided for @dateTo.
  ///
  /// In ru, this message translates to:
  /// **'По'**
  String get dateTo;

  /// No description provided for @dayDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get dayDate;

  /// No description provided for @newRule.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в расписание'**
  String get newRule;

  /// No description provided for @editRule.
  ///
  /// In ru, this message translates to:
  /// **'Изменить регулярное расписание'**
  String get editRule;

  /// No description provided for @rules.
  ///
  /// In ru, this message translates to:
  /// **'Регулярные занятия'**
  String get rules;

  /// No description provided for @oneOff.
  ///
  /// In ru, this message translates to:
  /// **'Добавить разовый урок'**
  String get oneOff;

  /// No description provided for @room.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет'**
  String get room;

  /// No description provided for @weekday.
  ///
  /// In ru, this message translates to:
  /// **'День недели'**
  String get weekday;

  /// No description provided for @groupSubjectsRequired.
  ///
  /// In ru, this message translates to:
  /// **'Сначала назначьте предмет группе.'**
  String get groupSubjectsRequired;

  /// No description provided for @selectGroupSubjects.
  ///
  /// In ru, this message translates to:
  /// **'Группы и предмет'**
  String get selectGroupSubjects;

  /// No description provided for @emptySelection.
  ///
  /// In ru, this message translates to:
  /// **'Выберите хотя бы одну группу.'**
  String get emptySelection;

  /// No description provided for @ruleHistory.
  ///
  /// In ru, this message translates to:
  /// **'Изменение начнёт действовать с выбранной даты. Проведённые и перенесённые уроки сохранятся.'**
  String get ruleHistory;

  /// No description provided for @nextLesson.
  ///
  /// In ru, this message translates to:
  /// **'Ближайший урок'**
  String get nextLesson;

  /// No description provided for @noUpcoming.
  ///
  /// In ru, this message translates to:
  /// **'Предстоящих уроков пока нет'**
  String get noUpcoming;

  /// No description provided for @lessonDetails.
  ///
  /// In ru, this message translates to:
  /// **'Занятие'**
  String get lessonDetails;

  /// No description provided for @planned.
  ///
  /// In ru, this message translates to:
  /// **'Запланировано'**
  String get planned;

  /// No description provided for @held.
  ///
  /// In ru, this message translates to:
  /// **'Проведено'**
  String get held;

  /// No description provided for @canceled.
  ///
  /// In ru, this message translates to:
  /// **'Отменено'**
  String get canceled;

  /// No description provided for @nonWorking.
  ///
  /// In ru, this message translates to:
  /// **'Неучебный день'**
  String get nonWorking;

  /// No description provided for @moveLesson.
  ///
  /// In ru, this message translates to:
  /// **'Перенести занятие'**
  String get moveLesson;

  /// No description provided for @cancelLesson.
  ///
  /// In ru, this message translates to:
  /// **'Отменить занятие'**
  String get cancelLesson;

  /// No description provided for @restoreLesson.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить занятие'**
  String get restoreLesson;

  /// No description provided for @markHeld.
  ///
  /// In ru, this message translates to:
  /// **'Урок проведён'**
  String get markHeld;

  /// No description provided for @keepRecords.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить оценки и заметки с занятием?'**
  String get keepRecords;

  /// No description provided for @confirm.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get confirm;

  /// No description provided for @journal.
  ///
  /// In ru, this message translates to:
  /// **'Журнал'**
  String get journal;

  /// No description provided for @openJournal.
  ///
  /// In ru, this message translates to:
  /// **'Открыть журнал'**
  String get openJournal;

  /// No description provided for @allSubjects.
  ///
  /// In ru, this message translates to:
  /// **'Все предметы'**
  String get allSubjects;

  /// No description provided for @lastFive.
  ///
  /// In ru, this message translates to:
  /// **'Последние 5'**
  String get lastFive;

  /// No description provided for @lastTen.
  ///
  /// In ru, this message translates to:
  /// **'Последние 10'**
  String get lastTen;

  /// No description provided for @allLessons.
  ///
  /// In ru, this message translates to:
  /// **'Все занятия'**
  String get allLessons;

  /// No description provided for @customLimit.
  ///
  /// In ru, this message translates to:
  /// **'Своё количество'**
  String get customLimit;

  /// No description provided for @dateRange.
  ///
  /// In ru, this message translates to:
  /// **'Диапазон дат'**
  String get dateRange;

  /// No description provided for @anchorDate.
  ///
  /// In ru, this message translates to:
  /// **'Опорная дата'**
  String get anchorDate;

  /// No description provided for @todayAction.
  ///
  /// In ru, this message translates to:
  /// **'К сегодня'**
  String get todayAction;

  /// No description provided for @lessonCount.
  ///
  /// In ru, this message translates to:
  /// **'Количество занятий'**
  String get lessonCount;

  /// No description provided for @noHeldLessons.
  ///
  /// In ru, this message translates to:
  /// **'Проведённых занятий пока нет'**
  String get noHeldLessons;

  /// No description provided for @noJournalLessons.
  ///
  /// In ru, this message translates to:
  /// **'В выбранном периоде нет занятий'**
  String get noJournalLessons;

  /// No description provided for @emptyJournalHint.
  ///
  /// In ru, this message translates to:
  /// **'Откройте запланированный урок или переключитесь на «Все занятия».'**
  String get emptyJournalHint;

  /// No description provided for @studentName.
  ///
  /// In ru, this message translates to:
  /// **'ФИО'**
  String get studentName;

  /// No description provided for @absence.
  ///
  /// In ru, this message translates to:
  /// **'н'**
  String get absence;

  /// No description provided for @absent.
  ///
  /// In ru, this message translates to:
  /// **'Отсутствует'**
  String get absent;

  /// No description provided for @quickEntry.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый ввод'**
  String get quickEntry;

  /// No description provided for @otherEntry.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get otherEntry;

  /// No description provided for @secondGrade.
  ///
  /// In ru, this message translates to:
  /// **'Вторая оценка'**
  String get secondGrade;

  /// No description provided for @firstGrade.
  ///
  /// In ru, this message translates to:
  /// **'Первая оценка'**
  String get firstGrade;

  /// No description provided for @grade.
  ///
  /// In ru, this message translates to:
  /// **'Оценка'**
  String get grade;

  /// No description provided for @gradingScale.
  ///
  /// In ru, this message translates to:
  /// **'Шкала оценивания'**
  String get gradingScale;

  /// No description provided for @gradeScale5.
  ///
  /// In ru, this message translates to:
  /// **'5-балльная'**
  String get gradeScale5;

  /// No description provided for @gradeScale100.
  ///
  /// In ru, this message translates to:
  /// **'100-балльная'**
  String get gradeScale100;

  /// No description provided for @gradeComment.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий к оценке'**
  String get gradeComment;

  /// No description provided for @cellComment.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий к клетке'**
  String get cellComment;

  /// No description provided for @clearEntry.
  ///
  /// In ru, this message translates to:
  /// **'Очистить клетку'**
  String get clearEntry;

  /// No description provided for @questionOpen.
  ///
  /// In ru, this message translates to:
  /// **'Нужно спросить'**
  String get questionOpen;

  /// No description provided for @questionClosed.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос закрыт'**
  String get questionClosed;

  /// No description provided for @questionText.
  ///
  /// In ru, this message translates to:
  /// **'Текст вопроса'**
  String get questionText;

  /// No description provided for @textMark.
  ///
  /// In ru, this message translates to:
  /// **'Текстовая отметка'**
  String get textMark;

  /// No description provided for @qualitativeMark.
  ///
  /// In ru, this message translates to:
  /// **'Отметка'**
  String get qualitativeMark;

  /// No description provided for @noMark.
  ///
  /// In ru, this message translates to:
  /// **'Без отметки'**
  String get noMark;

  /// No description provided for @invalidNumber.
  ///
  /// In ru, this message translates to:
  /// **'Введите допустимое число.'**
  String get invalidNumber;

  /// No description provided for @invalidTimes.
  ///
  /// In ru, this message translates to:
  /// **'Окончание должно быть позже начала.'**
  String get invalidTimes;

  /// No description provided for @invalidDates.
  ///
  /// In ru, this message translates to:
  /// **'Конечная дата должна быть не раньше начальной.'**
  String get invalidDates;

  /// No description provided for @recordSaved.
  ///
  /// In ru, this message translates to:
  /// **'Запись сохранена'**
  String get recordSaved;

  /// No description provided for @undo.
  ///
  /// In ru, this message translates to:
  /// **'Отменить ввод'**
  String get undo;

  /// No description provided for @markHeldPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Отметить урок проведённым и сохранить запись?'**
  String get markHeldPrompt;

  /// No description provided for @absenceClearsGrades.
  ///
  /// In ru, this message translates to:
  /// **'Отметка об отсутствии удалит оценки из клетки. Продолжить?'**
  String get absenceClearsGrades;

  /// No description provided for @studentCard.
  ///
  /// In ru, this message translates to:
  /// **'Карточка ученика'**
  String get studentCard;

  /// No description provided for @history.
  ///
  /// In ru, this message translates to:
  /// **'История занятий'**
  String get history;

  /// No description provided for @noGrades.
  ///
  /// In ru, this message translates to:
  /// **'Нет оценок'**
  String get noGrades;

  /// No description provided for @averageGrade.
  ///
  /// In ru, this message translates to:
  /// **'Средний балл'**
  String get averageGrade;

  /// No description provided for @attendance.
  ///
  /// In ru, this message translates to:
  /// **'Посещаемость'**
  String get attendance;

  /// No description provided for @missed.
  ///
  /// In ru, this message translates to:
  /// **'Пропуски'**
  String get missed;

  /// No description provided for @entryUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Для этой даты ввод недоступен.'**
  String get entryUnavailable;

  /// No description provided for @clearDateRange.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить диапазон'**
  String get clearDateRange;

  /// No description provided for @remove.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get remove;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @futureLesson.
  ///
  /// In ru, this message translates to:
  /// **'Предстоящий урок'**
  String get futureLesson;

  /// No description provided for @addSchoolYear.
  ///
  /// In ru, this message translates to:
  /// **'Настроить учебный год'**
  String get addSchoolYear;

  /// No description provided for @noBells.
  ///
  /// In ru, this message translates to:
  /// **'Звонки ещё не настроены'**
  String get noBells;

  /// No description provided for @noRules.
  ///
  /// In ru, this message translates to:
  /// **'Регулярных занятий пока нет'**
  String get noRules;

  /// No description provided for @selectSameSubject.
  ///
  /// In ru, this message translates to:
  /// **'Для совместного урока выберите группы с одним предметом.'**
  String get selectSameSubject;

  /// No description provided for @periods.
  ///
  /// In ru, this message translates to:
  /// **'Учебные периоды'**
  String get periods;

  /// No description provided for @newPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Добавить учебный период'**
  String get newPeriod;

  /// No description provided for @editPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Изменить учебный период'**
  String get editPeriod;

  /// No description provided for @periodName.
  ///
  /// In ru, this message translates to:
  /// **'Название учебного периода'**
  String get periodName;

  /// No description provided for @selectPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать учебный период'**
  String get selectPeriod;

  /// No description provided for @noPeriods.
  ///
  /// In ru, this message translates to:
  /// **'Учебные периоды пока не заданы'**
  String get noPeriods;

  /// No description provided for @recordActions.
  ///
  /// In ru, this message translates to:
  /// **'Действия с записью'**
  String get recordActions;

  /// No description provided for @archiveRecord.
  ///
  /// In ru, this message translates to:
  /// **'В архив'**
  String get archiveRecord;

  /// No description provided for @archivedRecord.
  ///
  /// In ru, this message translates to:
  /// **'В архиве'**
  String get archivedRecord;

  /// No description provided for @deleteForever.
  ///
  /// In ru, this message translates to:
  /// **'Удалить навсегда'**
  String get deleteForever;

  /// No description provided for @historyArchiveHint.
  ///
  /// In ru, this message translates to:
  /// **'Есть история занятий или оценок. Архив сохраняет её.'**
  String get historyArchiveHint;

  /// No description provided for @deleteGroupDetails.
  ///
  /// In ru, this message translates to:
  /// **'Будут удалены группа, её состав, расписание и записи журнала этой группы. Карточки учеников, предметы и история других групп сохранятся.'**
  String get deleteGroupDetails;

  /// No description provided for @deleteStudentDetails.
  ///
  /// In ru, this message translates to:
  /// **'Будут удалены карточка, фото, членство во всех группах, оценки и записи этого ученика.'**
  String get deleteStudentDetails;

  /// No description provided for @deleteSubjectDetails.
  ///
  /// In ru, this message translates to:
  /// **'Предмет будет удалён из всех групп. Его расписание, занятия, оценки и заметки будут удалены.'**
  String get deleteSubjectDetails;

  /// No description provided for @deleteRuleDetails.
  ///
  /// In ru, this message translates to:
  /// **'Будут удалены все версии этого повторения, его занятия, оценки и заметки. Другие повторения сохранятся.'**
  String get deleteRuleDetails;

  /// No description provided for @deleteLessonDetails.
  ///
  /// In ru, this message translates to:
  /// **'Будет удалено только это занятие вместе с его оценками и заметками. Остальные занятия сохранятся.'**
  String get deleteLessonDetails;

  /// No description provided for @removeStudentFromGroup.
  ///
  /// In ru, this message translates to:
  /// **'Исключить из группы'**
  String get removeStudentFromGroup;

  /// No description provided for @removeStudentDetails.
  ///
  /// In ru, this message translates to:
  /// **'Ученик будет исключён из текущего состава. Карточка, фото, прошлые оценки и история сохранятся.'**
  String get removeStudentDetails;

  /// No description provided for @formerStudent.
  ///
  /// In ru, this message translates to:
  /// **'Выбыл из группы'**
  String get formerStudent;

  /// No description provided for @studentDirectory.
  ///
  /// In ru, this message translates to:
  /// **'Справочник учеников'**
  String get studentDirectory;

  /// No description provided for @assignSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Назначить уроки'**
  String get assignSchedule;

  /// No description provided for @groupSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Расписание группы'**
  String get groupSchedule;

  /// No description provided for @stopRule.
  ///
  /// In ru, this message translates to:
  /// **'Прекратить будущие повторения'**
  String get stopRule;

  /// No description provided for @stopRuleDetails.
  ///
  /// In ru, this message translates to:
  /// **'Начиная с выбранной даты, будущие запланированные уроки исчезнут. Прошлые занятия, записи журнала и отмены сохранятся.'**
  String get stopRuleDetails;

  /// No description provided for @archiveLesson.
  ///
  /// In ru, this message translates to:
  /// **'Архивировать занятие'**
  String get archiveLesson;

  /// No description provided for @restoreArchive.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть из архива'**
  String get restoreArchive;

  /// No description provided for @photo.
  ///
  /// In ru, this message translates to:
  /// **'Фото ученика'**
  String get photo;

  /// No description provided for @addPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Заменить фото'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Удалить фото'**
  String get removePhoto;

  /// No description provided for @removePhotoDetails.
  ///
  /// In ru, this message translates to:
  /// **'Фото будет удалено из карточки ученика.'**
  String get removePhotoDetails;

  /// No description provided for @photoError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось обработать фото. Выберите другое изображение.'**
  String get photoError;

  /// No description provided for @multiWeekdays.
  ///
  /// In ru, this message translates to:
  /// **'Дни недели'**
  String get multiWeekdays;

  /// No description provided for @selectWeekday.
  ///
  /// In ru, this message translates to:
  /// **'Выберите хотя бы один день недели.'**
  String get selectWeekday;

  /// No description provided for @editOneOff.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать разовый урок'**
  String get editOneOff;

  /// No description provided for @backup.
  ///
  /// In ru, this message translates to:
  /// **'Резервные копии'**
  String get backup;

  /// No description provided for @makeBackup.
  ///
  /// In ru, this message translates to:
  /// **'Создать копию'**
  String get makeBackup;

  /// No description provided for @restoreBackup.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить из файла'**
  String get restoreBackup;

  /// No description provided for @saveRecovery.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить страховочную копию'**
  String get saveRecovery;

  /// No description provided for @backupInfo.
  ///
  /// In ru, this message translates to:
  /// **'В копию входят группы, ученики с фотографиями, расписание, оценки, заметки и настройки.'**
  String get backupInfo;

  /// No description provided for @lastBackup.
  ///
  /// In ru, this message translates to:
  /// **'Последняя сохранённая копия'**
  String get lastBackup;

  /// No description provided for @noBackup.
  ///
  /// In ru, this message translates to:
  /// **'Копия пока не сохранена'**
  String get noBackup;

  /// No description provided for @fileSaved.
  ///
  /// In ru, this message translates to:
  /// **'Файл сохранён'**
  String get fileSaved;

  /// No description provided for @fileError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть или сохранить файл.'**
  String get fileError;

  /// No description provided for @invalidBackup.
  ///
  /// In ru, this message translates to:
  /// **'Файл повреждён или версия копии не поддерживается.'**
  String get invalidBackup;

  /// No description provided for @restoreWarning.
  ///
  /// In ru, this message translates to:
  /// **'Текущие данные будут заменены содержимым копии. Перед заменой будет сохранена страховочная копия.'**
  String get restoreWarning;

  /// No description provided for @restoreDone.
  ///
  /// In ru, this message translates to:
  /// **'Данные восстановлены'**
  String get restoreDone;

  /// No description provided for @restoreFailed.
  ///
  /// In ru, this message translates to:
  /// **'Восстановление не удалось. Текущие данные сохранены.'**
  String get restoreFailed;

  /// No description provided for @lessonRecords.
  ///
  /// In ru, this message translates to:
  /// **'Занятия'**
  String get lessonRecords;

  /// No description provided for @gradeRecords.
  ///
  /// In ru, this message translates to:
  /// **'Оценки'**
  String get gradeRecords;

  /// No description provided for @importStudents.
  ///
  /// In ru, this message translates to:
  /// **'Импорт учеников'**
  String get importStudents;

  /// No description provided for @importInput.
  ///
  /// In ru, this message translates to:
  /// **'По одному ученику на строку. Сначала фамилия, затем имя и при наличии отчество.'**
  String get importInput;

  /// No description provided for @openExcel.
  ///
  /// In ru, this message translates to:
  /// **'Открыть Excel'**
  String get openExcel;

  /// No description provided for @previewImport.
  ///
  /// In ru, this message translates to:
  /// **'Проверить список'**
  String get previewImport;

  /// No description provided for @duplicateStudent.
  ///
  /// In ru, this message translates to:
  /// **'Возможный дубль'**
  String get duplicateStudent;

  /// No description provided for @invalidStudent.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте фамилию и имя'**
  String get invalidStudent;

  /// No description provided for @importReady.
  ///
  /// In ru, this message translates to:
  /// **'Готовы к добавлению'**
  String get importReady;

  /// No description provided for @importVerifyHint.
  ///
  /// In ru, this message translates to:
  /// **'Дубли и неполные строки пропускаются. Исправьте список или добавьте готовые строки.'**
  String get importVerifyHint;

  /// No description provided for @importTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Список должен содержать не более 1000 строк.'**
  String get importTooLarge;

  /// No description provided for @exportJournal.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт журнала'**
  String get exportJournal;

  /// No description provided for @exportExcel.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить Excel'**
  String get exportExcel;

  /// No description provided for @exportPdf.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить PDF'**
  String get exportPdf;

  /// No description provided for @exportFormat.
  ///
  /// In ru, this message translates to:
  /// **'Формат файла'**
  String get exportFormat;

  /// No description provided for @reminders.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания об уроках'**
  String get reminders;

  /// No description provided for @reminderOff.
  ///
  /// In ru, this message translates to:
  /// **'Отключены'**
  String get reminderOff;

  /// No description provided for @reminderMinutes.
  ///
  /// In ru, this message translates to:
  /// **'За сколько минут напоминать'**
  String get reminderMinutes;

  /// No description provided for @reminderPermission.
  ///
  /// In ru, this message translates to:
  /// **'Разрешите уведомления в настройках Android.'**
  String get reminderPermission;

  /// No description provided for @reminderIntro.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания учитывают отмены и переносы. Android может отложить доставку при энергосбережении.'**
  String get reminderIntro;

  /// No description provided for @month.
  ///
  /// In ru, this message translates to:
  /// **'Месяц'**
  String get month;

  /// No description provided for @prevMonth.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий месяц'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In ru, this message translates to:
  /// **'Следующий месяц'**
  String get nextMonth;

  /// No description provided for @currentMonth.
  ///
  /// In ru, this message translates to:
  /// **'Текущий месяц'**
  String get currentMonth;

  /// No description provided for @chooseScheduleDate.
  ///
  /// In ru, this message translates to:
  /// **'Перейти к дате'**
  String get chooseScheduleDate;

  /// No description provided for @chooseLesson.
  ///
  /// In ru, this message translates to:
  /// **'Выберите занятие'**
  String get chooseLesson;

  /// No description provided for @chooseLessonGroup.
  ///
  /// In ru, this message translates to:
  /// **'Выберите группу'**
  String get chooseLessonGroup;

  /// No description provided for @lessonActions.
  ///
  /// In ru, this message translates to:
  /// **'Действия с занятием'**
  String get lessonActions;

  /// No description provided for @noLessonsForDate.
  ///
  /// In ru, this message translates to:
  /// **'На эту дату занятий нет'**
  String get noLessonsForDate;

  /// No description provided for @startsOn.
  ///
  /// In ru, this message translates to:
  /// **'Дата начала'**
  String get startsOn;

  /// No description provided for @endsOn.
  ///
  /// In ru, this message translates to:
  /// **'Дата окончания'**
  String get endsOn;

  /// No description provided for @historicalRuleHint.
  ///
  /// In ru, this message translates to:
  /// **'Если уроки начались раньше, выберите дату начала в прошлом. В календаре можно сменить год или ввести дату вручную.'**
  String get historicalRuleHint;

  /// No description provided for @monthNames.
  ///
  /// In ru, this message translates to:
  /// **'январь;февраль;март;апрель;май;июнь;июль;август;сентябрь;октябрь;ноябрь;декабрь'**
  String get monthNames;

  /// No description provided for @journalAppearance.
  ///
  /// In ru, this message translates to:
  /// **'Вид журнала'**
  String get journalAppearance;

  /// No description provided for @cellWidth.
  ///
  /// In ru, this message translates to:
  /// **'Ширина столбца'**
  String get cellWidth;

  /// No description provided for @rowHeight.
  ///
  /// In ru, this message translates to:
  /// **'Высота строки'**
  String get rowHeight;

  /// No description provided for @gradeSize.
  ///
  /// In ru, this message translates to:
  /// **'Размер оценки'**
  String get gradeSize;

  /// No description provided for @journalFont.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт журнала'**
  String get journalFont;

  /// No description provided for @systemFont.
  ///
  /// In ru, this message translates to:
  /// **'Системный'**
  String get systemFont;

  /// No description provided for @serifFont.
  ///
  /// In ru, this message translates to:
  /// **'С засечками'**
  String get serifFont;

  /// No description provided for @resetAppearance.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить оформление'**
  String get resetAppearance;

  /// No description provided for @previewAppearance.
  ///
  /// In ru, this message translates to:
  /// **'Предпросмотр таблицы'**
  String get previewAppearance;

  /// No description provided for @appearanceHint.
  ///
  /// In ru, this message translates to:
  /// **'Настройки применяются к таблице журнала.'**
  String get appearanceHint;

  /// No description provided for @schedulePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Фото расписания'**
  String get schedulePhoto;

  /// No description provided for @schedulePhotoHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте фото расписания для справки. Откройте его, чтобы увеличить.'**
  String get schedulePhotoHint;

  /// No description provided for @zoomPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Увеличить фото'**
  String get zoomPhoto;

  /// No description provided for @removeSchedulePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Удалить фото расписания?'**
  String get removeSchedulePhoto;

  /// No description provided for @termGrades.
  ///
  /// In ru, this message translates to:
  /// **'Итоговые оценки'**
  String get termGrades;

  /// No description provided for @termGrade.
  ///
  /// In ru, this message translates to:
  /// **'Итоговая оценка'**
  String get termGrade;

  /// No description provided for @noTermGrade.
  ///
  /// In ru, this message translates to:
  /// **'Итоговая оценка не выставлена'**
  String get noTermGrade;

  /// No description provided for @termGradesHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте учебный период в настройках календаря.'**
  String get termGradesHint;

  /// No description provided for @deletePeriodDetails.
  ///
  /// In ru, this message translates to:
  /// **'Учебный период и его итоговые оценки будут удалены. Оценки за отдельные уроки сохранятся.'**
  String get deletePeriodDetails;

  /// No description provided for @groupStatistics.
  ///
  /// In ru, this message translates to:
  /// **'Статистика группы'**
  String get groupStatistics;

  /// No description provided for @yearStatistics.
  ///
  /// In ru, this message translates to:
  /// **'Весь учебный год'**
  String get yearStatistics;

  /// No description provided for @conductedLessons.
  ///
  /// In ru, this message translates to:
  /// **'Проведено занятий'**
  String get conductedLessons;

  /// No description provided for @gradedMarks.
  ///
  /// In ru, this message translates to:
  /// **'Числовых оценок'**
  String get gradedMarks;

  /// No description provided for @visitCount.
  ///
  /// In ru, this message translates to:
  /// **'Присутствий'**
  String get visitCount;

  /// No description provided for @selectSubject.
  ///
  /// In ru, this message translates to:
  /// **'Выберите предмет'**
  String get selectSubject;

  /// No description provided for @chooseYear.
  ///
  /// In ru, this message translates to:
  /// **'Учебный год'**
  String get chooseYear;

  /// No description provided for @personalization.
  ///
  /// In ru, this message translates to:
  /// **'Персонализация'**
  String get personalization;

  /// No description provided for @gradeColors.
  ///
  /// In ru, this message translates to:
  /// **'Цвета оценок и отметок'**
  String get gradeColors;

  /// No description provided for @personalThemes.
  ///
  /// In ru, this message translates to:
  /// **'Темы'**
  String get personalThemes;

  /// No description provided for @branding.
  ///
  /// In ru, this message translates to:
  /// **'Название и значок'**
  String get branding;

  /// No description provided for @journalLayout.
  ///
  /// In ru, this message translates to:
  /// **'Оформление журнала'**
  String get journalLayout;

  /// No description provided for @highlightMode.
  ///
  /// In ru, this message translates to:
  /// **'Цветовое выделение'**
  String get highlightMode;

  /// No description provided for @inkHighlight.
  ///
  /// In ru, this message translates to:
  /// **'Цвет текста'**
  String get inkHighlight;

  /// No description provided for @fillHighlight.
  ///
  /// In ru, this message translates to:
  /// **'Цвет фона'**
  String get fillHighlight;

  /// No description provided for @bothHighlight.
  ///
  /// In ru, this message translates to:
  /// **'Цвет текста и фона'**
  String get bothHighlight;

  /// No description provided for @noHighlight.
  ///
  /// In ru, this message translates to:
  /// **'Без цветового выделения'**
  String get noHighlight;

  /// No description provided for @commentIndicators.
  ///
  /// In ru, this message translates to:
  /// **'Показывать значки комментариев'**
  String get commentIndicators;

  /// No description provided for @fivePointColors.
  ///
  /// In ru, this message translates to:
  /// **'Пятибалльная шкала и отметки'**
  String get fivePointColors;

  /// No description provided for @hundredPointColors.
  ///
  /// In ru, this message translates to:
  /// **'Диапазоны стобалльной шкалы'**
  String get hundredPointColors;

  /// No description provided for @plusColor.
  ///
  /// In ru, this message translates to:
  /// **'Плюс (+)'**
  String get plusColor;

  /// No description provided for @minusColor.
  ///
  /// In ru, this message translates to:
  /// **'Минус (−)'**
  String get minusColor;

  /// No description provided for @textColorMark.
  ///
  /// In ru, this message translates to:
  /// **'Текстовая отметка'**
  String get textColorMark;

  /// No description provided for @questionColor.
  ///
  /// In ru, this message translates to:
  /// **'Нужно спросить (•)'**
  String get questionColor;

  /// No description provided for @absenceColor.
  ///
  /// In ru, this message translates to:
  /// **'Отсутствие'**
  String get absenceColor;

  /// No description provided for @addBand.
  ///
  /// In ru, this message translates to:
  /// **'Добавить диапазон'**
  String get addBand;

  /// No description provided for @removeBand.
  ///
  /// In ru, this message translates to:
  /// **'Удалить диапазон'**
  String get removeBand;

  /// No description provided for @bandStart.
  ///
  /// In ru, this message translates to:
  /// **'От'**
  String get bandStart;

  /// No description provided for @bandEnd.
  ///
  /// In ru, this message translates to:
  /// **'До'**
  String get bandEnd;

  /// No description provided for @rangeBounds.
  ///
  /// In ru, this message translates to:
  /// **'Введите целые числа от 0 до 100. Начало должно быть не больше конца.'**
  String get rangeBounds;

  /// No description provided for @rangeGap.
  ///
  /// In ru, this message translates to:
  /// **'Диапазоны должны покрывать все оценки от 0 до 100 без пропусков.'**
  String get rangeGap;

  /// No description provided for @rangeOverlap.
  ///
  /// In ru, this message translates to:
  /// **'Диапазоны пересекаются. Каждая оценка должна входить только в один диапазон.'**
  String get rangeOverlap;

  /// No description provided for @chooseColor.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать цвет'**
  String get chooseColor;

  /// No description provided for @hexColor.
  ///
  /// In ru, this message translates to:
  /// **'Код цвета, например #2868AB'**
  String get hexColor;

  /// No description provided for @invalidHex.
  ///
  /// In ru, this message translates to:
  /// **'Введите шесть шестнадцатеричных цифр.'**
  String get invalidHex;

  /// No description provided for @presetClassic.
  ///
  /// In ru, this message translates to:
  /// **'Классическая'**
  String get presetClassic;

  /// No description provided for @presetPaper.
  ///
  /// In ru, this message translates to:
  /// **'Бумажный журнал'**
  String get presetPaper;

  /// No description provided for @presetOcean.
  ///
  /// In ru, this message translates to:
  /// **'Океан'**
  String get presetOcean;

  /// No description provided for @presetForest.
  ///
  /// In ru, this message translates to:
  /// **'Лес'**
  String get presetForest;

  /// No description provided for @presetLavender.
  ///
  /// In ru, this message translates to:
  /// **'Лаванда'**
  String get presetLavender;

  /// No description provided for @presetGraphite.
  ///
  /// In ru, this message translates to:
  /// **'Графит'**
  String get presetGraphite;

  /// No description provided for @themeModeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Режим оформления'**
  String get themeModeLabel;

  /// No description provided for @accentColor.
  ///
  /// In ru, this message translates to:
  /// **'Акцентный цвет'**
  String get accentColor;

  /// No description provided for @defaultAccent.
  ///
  /// In ru, this message translates to:
  /// **'Акцент темы'**
  String get defaultAccent;

  /// No description provided for @insideTitle.
  ///
  /// In ru, this message translates to:
  /// **'Название внутри приложения'**
  String get insideTitle;

  /// No description provided for @titleRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название.'**
  String get titleRequired;

  /// No description provided for @titleTooLong.
  ///
  /// In ru, this message translates to:
  /// **'Название должно содержать не более 40 символов.'**
  String get titleTooLong;

  /// No description provided for @launcherLabelInfo.
  ///
  /// In ru, this message translates to:
  /// **'На рабочем столе название остаётся Журнал ЛКТС.'**
  String get launcherLabelInfo;

  /// No description provided for @launcherIconLabel.
  ///
  /// In ru, this message translates to:
  /// **'Значок на рабочем столе Android'**
  String get launcherIconLabel;

  /// No description provided for @launcherDelay.
  ///
  /// In ru, this message translates to:
  /// **'Рабочий стол Android может обновить значок с задержкой.'**
  String get launcherDelay;

  /// No description provided for @launcherFailure.
  ///
  /// In ru, this message translates to:
  /// **'Android не применил значок. Приложение повторит попытку при запуске.'**
  String get launcherFailure;

  /// No description provided for @launcherAndroidOnly.
  ///
  /// In ru, this message translates to:
  /// **'Значки рабочего стола доступны на Android.'**
  String get launcherAndroidOnly;

  /// No description provided for @iconJournal.
  ///
  /// In ru, this message translates to:
  /// **'Журнал'**
  String get iconJournal;

  /// No description provided for @iconBook.
  ///
  /// In ru, this message translates to:
  /// **'Книга'**
  String get iconBook;

  /// No description provided for @iconCalendar.
  ///
  /// In ru, this message translates to:
  /// **'Календарь'**
  String get iconCalendar;

  /// No description provided for @iconCap.
  ///
  /// In ru, this message translates to:
  /// **'Академическая шапочка'**
  String get iconCap;

  /// No description provided for @iconInitials.
  ///
  /// In ru, this message translates to:
  /// **'Инициалы TJ'**
  String get iconInitials;

  /// No description provided for @iconMinimal.
  ///
  /// In ru, this message translates to:
  /// **'Галочка'**
  String get iconMinimal;

  /// No description provided for @chosenIcon.
  ///
  /// In ru, this message translates to:
  /// **'Текущий значок'**
  String get chosenIcon;

  /// No description provided for @nameWidth.
  ///
  /// In ru, this message translates to:
  /// **'Ширина столбца ФИО'**
  String get nameWidth;

  /// No description provided for @nameSize.
  ///
  /// In ru, this message translates to:
  /// **'Размер ФИО'**
  String get nameSize;

  /// No description provided for @dateSize.
  ///
  /// In ru, this message translates to:
  /// **'Размер заголовков дат'**
  String get dateSize;

  /// No description provided for @density.
  ///
  /// In ru, this message translates to:
  /// **'Плотность таблицы'**
  String get density;

  /// No description provided for @densityCompact.
  ///
  /// In ru, this message translates to:
  /// **'Компактная'**
  String get densityCompact;

  /// No description provided for @densityNormal.
  ///
  /// In ru, this message translates to:
  /// **'Обычная'**
  String get densityNormal;

  /// No description provided for @densitySpacious.
  ///
  /// In ru, this message translates to:
  /// **'Просторная'**
  String get densitySpacious;

  /// No description provided for @gridLines.
  ///
  /// In ru, this message translates to:
  /// **'Показывать линии таблицы'**
  String get gridLines;

  /// No description provided for @lineStrength.
  ///
  /// In ru, this message translates to:
  /// **'Интенсивность линий'**
  String get lineStrength;

  /// No description provided for @highlightSelection.
  ///
  /// In ru, this message translates to:
  /// **'Выделять выбранную строку и столбец'**
  String get highlightSelection;

  /// No description provided for @highlightCurrent.
  ///
  /// In ru, this message translates to:
  /// **'Выделять текущее занятие'**
  String get highlightCurrent;

  /// No description provided for @resetPalette.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить цвета и отметки'**
  String get resetPalette;

  /// No description provided for @resetTheme.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить тему'**
  String get resetTheme;

  /// No description provided for @resetBranding.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть стандартное название и значок'**
  String get resetBranding;

  /// No description provided for @resetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть название Журнал ЛКТС'**
  String get resetTitle;

  /// No description provided for @resetIcon.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть стандартный значок'**
  String get resetIcon;

  /// No description provided for @resetPersonalization.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить всю персонализацию'**
  String get resetPersonalization;

  /// No description provided for @confirmPersonalizationReset.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить стандартные цвета, тему, название, значок и параметры таблицы? Группы, ученики, расписание, оценки и заметки сохранятся.'**
  String get confirmPersonalizationReset;

  /// No description provided for @exampleComment.
  ///
  /// In ru, this message translates to:
  /// **'Ответил на оба вопроса.'**
  String get exampleComment;

  /// No description provided for @backupEncrypted.
  ///
  /// In ru, this message translates to:
  /// **'Создать копию с паролем'**
  String get backupEncrypted;

  /// No description provided for @backupPassword.
  ///
  /// In ru, this message translates to:
  /// **'Пароль резервной копии'**
  String get backupPassword;

  /// No description provided for @backupPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Запомните пароль. Без него открыть копию нельзя.'**
  String get backupPasswordHint;

  /// No description provided for @backupWrongPassword.
  ///
  /// In ru, this message translates to:
  /// **'Неверный пароль или файл повреждён.'**
  String get backupWrongPassword;

  /// No description provided for @backupWithoutPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить без фото учеников'**
  String get backupWithoutPhotos;

  /// No description provided for @backupSizeExceeded.
  ///
  /// In ru, this message translates to:
  /// **'Файл превышает предел 64 МиБ.'**
  String get backupSizeExceeded;

  /// No description provided for @backupPasswordAgain.
  ///
  /// In ru, this message translates to:
  /// **'Повторите пароль'**
  String get backupPasswordAgain;

  /// No description provided for @todayLessons.
  ///
  /// In ru, this message translates to:
  /// **'Занятия сегодня'**
  String get todayLessons;

  /// No description provided for @groupFilterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get groupFilterAll;

  /// No description provided for @groupFilterFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Избранные'**
  String get groupFilterFavorites;

  /// No description provided for @groupFilterArchive.
  ///
  /// In ru, this message translates to:
  /// **'Архив'**
  String get groupFilterArchive;

  /// No description provided for @groupSearchPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Найти группу или ученика'**
  String get groupSearchPrompt;

  /// No description provided for @favoriteGroupAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в избранное'**
  String get favoriteGroupAdd;

  /// No description provided for @favoriteGroupRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из избранного'**
  String get favoriteGroupRemove;

  /// No description provided for @schoolSettings.
  ///
  /// In ru, this message translates to:
  /// **'Учебный процесс'**
  String get schoolSettings;

  /// No description provided for @todayLessonCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} урок} few{{count} урока} many{{count} уроков} other{{count} урока}}'**
  String todayLessonCount(int count);

  /// No description provided for @lessonTopic.
  ///
  /// In ru, this message translates to:
  /// **'Тема урока'**
  String get lessonTopic;

  /// No description provided for @lessonHomework.
  ///
  /// In ru, this message translates to:
  /// **'Домашнее задание'**
  String get lessonHomework;

  /// No description provided for @homeworkDue.
  ///
  /// In ru, this message translates to:
  /// **'Срок сдачи'**
  String get homeworkDue;

  /// No description provided for @copyPriorTopic.
  ///
  /// In ru, this message translates to:
  /// **'Как в прошлый раз'**
  String get copyPriorTopic;

  /// No description provided for @noPriorTopic.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущая тема не найдена'**
  String get noPriorTopic;

  /// No description provided for @topicSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по темам уроков'**
  String get topicSearch;

  /// No description provided for @bulkInput.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый ввод по уроку'**
  String get bulkInput;

  /// No description provided for @bulkEveryonePresent.
  ///
  /// In ru, this message translates to:
  /// **'Урок проведён, все присутствуют'**
  String get bulkEveryonePresent;

  /// No description provided for @bulkByRoster.
  ///
  /// In ru, this message translates to:
  /// **'Ввод по списку'**
  String get bulkByRoster;

  /// No description provided for @bulkAbsent.
  ///
  /// In ru, this message translates to:
  /// **'Отметить отсутствующих'**
  String get bulkAbsent;

  /// No description provided for @bulkNext.
  ///
  /// In ru, this message translates to:
  /// **'Следующий ученик'**
  String get bulkNext;

  /// No description provided for @bulkReady.
  ///
  /// In ru, this message translates to:
  /// **'Записи сохранены'**
  String get bulkReady;

  /// No description provided for @bulkClearGrade.
  ///
  /// In ru, this message translates to:
  /// **'При отметке отсутствия оценки этих учеников за урок будут сняты.'**
  String get bulkClearGrade;

  /// No description provided for @entrySaving.
  ///
  /// In ru, this message translates to:
  /// **'Сохранение записей…'**
  String get entrySaving;

  /// No description provided for @commentTemplates.
  ///
  /// In ru, this message translates to:
  /// **'Шаблоны комментариев'**
  String get commentTemplates;

  /// No description provided for @templateNew.
  ///
  /// In ru, this message translates to:
  /// **'Добавить шаблон'**
  String get templateNew;

  /// No description provided for @templateText.
  ///
  /// In ru, this message translates to:
  /// **'Текст шаблона'**
  String get templateText;

  /// No description provided for @templateStarterOne.
  ///
  /// In ru, this message translates to:
  /// **'Хорошая работа!'**
  String get templateStarterOne;

  /// No description provided for @templateStarterTwo.
  ///
  /// In ru, this message translates to:
  /// **'Повтори тему и исправь ошибки.'**
  String get templateStarterTwo;

  /// No description provided for @templateStarterThree.
  ///
  /// In ru, this message translates to:
  /// **'Домашнее задание выполнено.'**
  String get templateStarterThree;

  /// No description provided for @templateLimit.
  ///
  /// In ru, this message translates to:
  /// **'Можно сохранить до 30 шаблонов.'**
  String get templateLimit;

  /// No description provided for @moveUp.
  ///
  /// In ru, this message translates to:
  /// **'Переместить выше'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In ru, this message translates to:
  /// **'Переместить ниже'**
  String get moveDown;

  /// No description provided for @parentContacts.
  ///
  /// In ru, this message translates to:
  /// **'Контакты родителей'**
  String get parentContacts;

  /// No description provided for @contactAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить контакт'**
  String get contactAdd;

  /// No description provided for @contactName.
  ///
  /// In ru, this message translates to:
  /// **'Имя контакта'**
  String get contactName;

  /// No description provided for @contactRole.
  ///
  /// In ru, this message translates to:
  /// **'Роль'**
  String get contactRole;

  /// No description provided for @contactMother.
  ///
  /// In ru, this message translates to:
  /// **'Мать'**
  String get contactMother;

  /// No description provided for @contactFather.
  ///
  /// In ru, this message translates to:
  /// **'Отец'**
  String get contactFather;

  /// No description provided for @contactGuardian.
  ///
  /// In ru, this message translates to:
  /// **'Опекун'**
  String get contactGuardian;

  /// No description provided for @contactPhone.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get contactPhone;

  /// No description provided for @contactPhoneInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте номер телефона.'**
  String get contactPhoneInvalid;

  /// No description provided for @contactCall.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get contactCall;

  /// No description provided for @contactAppUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Приложение для этого действия недоступно.'**
  String get contactAppUnavailable;

  /// No description provided for @workTypes.
  ///
  /// In ru, this message translates to:
  /// **'Типы работ и веса'**
  String get workTypes;

  /// No description provided for @workCurrent.
  ///
  /// In ru, this message translates to:
  /// **'Текущая'**
  String get workCurrent;

  /// No description provided for @workOral.
  ///
  /// In ru, this message translates to:
  /// **'Устный ответ'**
  String get workOral;

  /// No description provided for @workIndependent.
  ///
  /// In ru, this message translates to:
  /// **'Самостоятельная'**
  String get workIndependent;

  /// No description provided for @workTest.
  ///
  /// In ru, this message translates to:
  /// **'Контрольная'**
  String get workTest;

  /// No description provided for @workDictation.
  ///
  /// In ru, this message translates to:
  /// **'Диктант'**
  String get workDictation;

  /// No description provided for @workReport.
  ///
  /// In ru, this message translates to:
  /// **'Реферат'**
  String get workReport;

  /// No description provided for @workType.
  ///
  /// In ru, this message translates to:
  /// **'Тип работы'**
  String get workType;

  /// No description provided for @workWeight.
  ///
  /// In ru, this message translates to:
  /// **'Вес оценки'**
  String get workWeight;

  /// No description provided for @showWorkTypes.
  ///
  /// In ru, this message translates to:
  /// **'Показывать значки типов работ'**
  String get showWorkTypes;

  /// No description provided for @suggestTerm.
  ///
  /// In ru, this message translates to:
  /// **'Предложить из среднего'**
  String get suggestTerm;

  /// No description provided for @annualGrade.
  ///
  /// In ru, this message translates to:
  /// **'Годовая оценка'**
  String get annualGrade;

  /// No description provided for @roundingThreshold.
  ///
  /// In ru, this message translates to:
  /// **'Порог округления вверх'**
  String get roundingThreshold;

  /// No description provided for @minimumGrades.
  ///
  /// In ru, this message translates to:
  /// **'Минимум оценок'**
  String get minimumGrades;

  /// No description provided for @fewGrades.
  ///
  /// In ru, this message translates to:
  /// **'Мало оценок'**
  String get fewGrades;

  /// No description provided for @keepManualGrade.
  ///
  /// In ru, this message translates to:
  /// **'Ручная оценка сохранится'**
  String get keepManualGrade;

  /// No description provided for @selectProposals.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить выбранные оценки'**
  String get selectProposals;

  /// No description provided for @importAddDuplicate.
  ///
  /// In ru, this message translates to:
  /// **'Добавить как другого ученика'**
  String get importAddDuplicate;

  /// No description provided for @importSkipRow.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить строку'**
  String get importSkipRow;

  /// No description provided for @importLine.
  ///
  /// In ru, this message translates to:
  /// **'Строка'**
  String get importLine;

  /// No description provided for @importAdded.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено'**
  String get importAdded;

  /// No description provided for @importSkipped.
  ///
  /// In ru, this message translates to:
  /// **'Пропущено'**
  String get importSkipped;

  /// No description provided for @importEditRow.
  ///
  /// In ru, this message translates to:
  /// **'Исправить строку'**
  String get importEditRow;

  /// No description provided for @globalSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по журналу'**
  String get globalSearch;

  /// No description provided for @studentReport.
  ///
  /// In ru, this message translates to:
  /// **'Отчёт ученика в PDF'**
  String get studentReport;

  /// No description provided for @shareReport.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться PDF'**
  String get shareReport;

  /// No description provided for @reportLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык отчёта'**
  String get reportLanguage;

  /// No description provided for @attention.
  ///
  /// In ru, this message translates to:
  /// **'Требуют внимания'**
  String get attention;

  /// No description provided for @attentionDrop.
  ///
  /// In ru, this message translates to:
  /// **'Снижение средней оценки'**
  String get attentionDrop;

  /// No description provided for @attentionAbsences.
  ///
  /// In ru, this message translates to:
  /// **'Пропуски подряд'**
  String get attentionAbsences;

  /// No description provided for @attentionQuestions.
  ///
  /// In ru, this message translates to:
  /// **'Давно не спрашивали'**
  String get attentionQuestions;

  /// No description provided for @attentionNoGrades.
  ///
  /// In ru, this message translates to:
  /// **'Нет оценок за период'**
  String get attentionNoGrades;

  /// No description provided for @attentionClear.
  ///
  /// In ru, this message translates to:
  /// **'По выбранным правилам совпадений нет'**
  String get attentionClear;

  /// No description provided for @demoMath.
  ///
  /// In ru, this message translates to:
  /// **'Математика'**
  String get demoMath;

  /// No description provided for @demoPhysics.
  ///
  /// In ru, this message translates to:
  /// **'Физика'**
  String get demoPhysics;

  /// No description provided for @demoComputing.
  ///
  /// In ru, this message translates to:
  /// **'Информатика'**
  String get demoComputing;

  /// No description provided for @demoTajik.
  ///
  /// In ru, this message translates to:
  /// **'Забони тоҷикӣ'**
  String get demoTajik;

  /// No description provided for @demoGroupName.
  ///
  /// In ru, this message translates to:
  /// **'10 «А»'**
  String get demoGroupName;

  /// No description provided for @demoLastOne.
  ///
  /// In ru, this message translates to:
  /// **'Раҳимзода'**
  String get demoLastOne;

  /// No description provided for @demoFirstOne.
  ///
  /// In ru, this message translates to:
  /// **'Меҳрона'**
  String get demoFirstOne;

  /// No description provided for @demoLastTwo.
  ///
  /// In ru, this message translates to:
  /// **'Каримов'**
  String get demoLastTwo;

  /// No description provided for @demoFirstTwo.
  ///
  /// In ru, this message translates to:
  /// **'Ҷамшед'**
  String get demoFirstTwo;

  /// No description provided for @demoLastThree.
  ///
  /// In ru, this message translates to:
  /// **'Алексеева'**
  String get demoLastThree;

  /// No description provided for @demoFirstThree.
  ///
  /// In ru, this message translates to:
  /// **'Анна'**
  String get demoFirstThree;

  /// No description provided for @scheduleDraft.
  ///
  /// In ru, this message translates to:
  /// **'Изменения занятия не сохранены'**
  String get scheduleDraft;

  /// No description provided for @discardDraft.
  ///
  /// In ru, this message translates to:
  /// **'Отказаться от изменений'**
  String get discardDraft;

  /// No description provided for @scheduleHelp.
  ///
  /// In ru, this message translates to:
  /// **'Как это работает'**
  String get scheduleHelp;

  /// No description provided for @scheduleGrid.
  ///
  /// In ru, this message translates to:
  /// **'Сетка'**
  String get scheduleGrid;

  /// No description provided for @scheduleList.
  ///
  /// In ru, this message translates to:
  /// **'Список'**
  String get scheduleList;

  /// No description provided for @scheduleManagement.
  ///
  /// In ru, this message translates to:
  /// **'Управление расписанием'**
  String get scheduleManagement;

  /// No description provided for @scheduleActions.
  ///
  /// In ru, this message translates to:
  /// **'Действия расписания'**
  String get scheduleActions;

  /// No description provided for @addScheduleLesson.
  ///
  /// In ru, this message translates to:
  /// **'Добавить занятие'**
  String get addScheduleLesson;

  /// No description provided for @calendarPeriods.
  ///
  /// In ru, this message translates to:
  /// **'Периоды'**
  String get calendarPeriods;

  /// No description provided for @calendarBells.
  ///
  /// In ru, this message translates to:
  /// **'Звонки'**
  String get calendarBells;

  /// No description provided for @calendarHolidays.
  ///
  /// In ru, this message translates to:
  /// **'Выходные'**
  String get calendarHolidays;

  /// No description provided for @settingsApp.
  ///
  /// In ru, this message translates to:
  /// **'Приложение'**
  String get settingsApp;

  /// No description provided for @settingsProtection.
  ///
  /// In ru, this message translates to:
  /// **'Данные и защита'**
  String get settingsProtection;

  /// No description provided for @emptyGroupArchive.
  ///
  /// In ru, this message translates to:
  /// **'В архиве пока нет групп'**
  String get emptyGroupArchive;

  /// No description provided for @clearSearch.
  ///
  /// In ru, this message translates to:
  /// **'Очистить поиск'**
  String get clearSearch;

  /// No description provided for @scheduleDots.
  ///
  /// In ru, this message translates to:
  /// **'Точка под датой означает, что есть занятия'**
  String get scheduleDots;

  /// No description provided for @groupOverview.
  ///
  /// In ru, this message translates to:
  /// **'Обзор'**
  String get groupOverview;

  /// No description provided for @findStudent.
  ///
  /// In ru, this message translates to:
  /// **'Найти ученика'**
  String get findStudent;

  /// No description provided for @studentHistoryTab.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get studentHistoryTab;

  /// No description provided for @studentContactsTab.
  ///
  /// In ru, this message translates to:
  /// **'Контакты'**
  String get studentContactsTab;

  /// No description provided for @scheduleWeekdaysShort.
  ///
  /// In ru, this message translates to:
  /// **'Пн;Вт;Ср;Чт;Пт;Сб;Вс'**
  String get scheduleWeekdaysShort;

  /// No description provided for @lessonTimeHeader.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get lessonTimeHeader;

  /// No description provided for @settingsCalendarHint.
  ///
  /// In ru, this message translates to:
  /// **'Периоды, каникулы и выходные'**
  String get settingsCalendarHint;

  /// No description provided for @settingsBellsHint.
  ///
  /// In ru, this message translates to:
  /// **'Время начала и окончания уроков'**
  String get settingsBellsHint;

  /// No description provided for @settingsWorkTypesHint.
  ///
  /// In ru, this message translates to:
  /// **'Типы оценок и их вклад в средний балл'**
  String get settingsWorkTypesHint;

  /// No description provided for @settingsPersonalizationHint.
  ///
  /// In ru, this message translates to:
  /// **'Темы, цвета, оформление журнала и значок'**
  String get settingsPersonalizationHint;

  /// No description provided for @settingsTemplatesHint.
  ///
  /// In ru, this message translates to:
  /// **'Готовые формулировки для журнала'**
  String get settingsTemplatesHint;

  /// No description provided for @settingsImportExport.
  ///
  /// In ru, this message translates to:
  /// **'Импорт и экспорт'**
  String get settingsImportExport;

  /// No description provided for @settingsTransferFormats.
  ///
  /// In ru, this message translates to:
  /// **'Ученики и журнал · XLSX, CSV, PDF'**
  String get settingsTransferFormats;

  /// No description provided for @settingsImportFormats.
  ///
  /// In ru, this message translates to:
  /// **'Список из XLSX, CSV или текста'**
  String get settingsImportFormats;

  /// No description provided for @settingsExportFormats.
  ///
  /// In ru, this message translates to:
  /// **'Журнал группы в XLSX или PDF'**
  String get settingsExportFormats;

  /// No description provided for @settingsReminderDelay.
  ///
  /// In ru, this message translates to:
  /// **'За {minutes} мин'**
  String settingsReminderDelay(int minutes);

  /// No description provided for @markGroupLabel.
  ///
  /// In ru, this message translates to:
  /// **'Отметки'**
  String get markGroupLabel;

  /// No description provided for @gradesGroupLabel.
  ///
  /// In ru, this message translates to:
  /// **'Оценки'**
  String get gradesGroupLabel;

  /// No description provided for @gradeExcellent.
  ///
  /// In ru, this message translates to:
  /// **'Отлично'**
  String get gradeExcellent;

  /// No description provided for @gradeGood.
  ///
  /// In ru, this message translates to:
  /// **'Хорошо'**
  String get gradeGood;

  /// No description provided for @gradeFair.
  ///
  /// In ru, this message translates to:
  /// **'Удовлетворительно'**
  String get gradeFair;

  /// No description provided for @gradePoor.
  ///
  /// In ru, this message translates to:
  /// **'Неудовлетворительно'**
  String get gradePoor;

  /// No description provided for @gradeVeryPoor.
  ///
  /// In ru, this message translates to:
  /// **'Очень плохо'**
  String get gradeVeryPoor;

  /// No description provided for @paletteInkShort.
  ///
  /// In ru, this message translates to:
  /// **'Текст'**
  String get paletteInkShort;

  /// No description provided for @paletteFillShort.
  ///
  /// In ru, this message translates to:
  /// **'Фон'**
  String get paletteFillShort;

  /// No description provided for @paletteBothShort.
  ///
  /// In ru, this message translates to:
  /// **'Оба'**
  String get paletteBothShort;

  /// No description provided for @paletteStyleHint.
  ///
  /// In ru, this message translates to:
  /// **'Меняет оформление отметок'**
  String get paletteStyleHint;

  /// No description provided for @extraSizes.
  ///
  /// In ru, this message translates to:
  /// **'Дополнительные размеры'**
  String get extraSizes;

  /// No description provided for @backupContains.
  ///
  /// In ru, this message translates to:
  /// **'Что входит в копию'**
  String get backupContains;

  /// No description provided for @workWeightExample.
  ///
  /// In ru, this message translates to:
  /// **'Пример расчёта'**
  String get workWeightExample;

  /// No description provided for @workWeightSummary.
  ///
  /// In ru, this message translates to:
  /// **'Средний балл: {average}'**
  String workWeightSummary(String average);

  /// No description provided for @subjectSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Найти предмет'**
  String get subjectSearchHint;

  /// No description provided for @activeCatalog.
  ///
  /// In ru, this message translates to:
  /// **'Активные'**
  String get activeCatalog;

  /// No description provided for @emptySubjectArchive.
  ///
  /// In ru, this message translates to:
  /// **'Архив предметов пуст'**
  String get emptySubjectArchive;

  /// No description provided for @subjectGroupCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} группа} few{{count} группы} many{{count} групп} other{{count} группы}}'**
  String subjectGroupCount(int count);

  /// No description provided for @recurringShort.
  ///
  /// In ru, this message translates to:
  /// **'Регулярное'**
  String get recurringShort;

  /// No description provided for @oneTimeShort.
  ///
  /// In ru, this message translates to:
  /// **'Разовое'**
  String get oneTimeShort;

  /// No description provided for @recentLessonsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Последние уроки'**
  String get recentLessonsLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'tg'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'tg':
      return AppLocalizationsTg();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
