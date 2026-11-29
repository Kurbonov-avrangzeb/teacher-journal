// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Журнал ЛКТС';

  @override
  String get today => 'Сегодня';

  @override
  String get week => 'Неделя';

  @override
  String get groups => 'Группы';

  @override
  String get settings => 'Настройки';

  @override
  String get noLessons => 'Занятий на сегодня нет';

  @override
  String get todayHint =>
      'Здесь появятся занятия и время ближайшего урока, когда будет настроено расписание.';

  @override
  String get schedule => 'Расписание';

  @override
  String get noSchedule => 'Расписание пока пусто';

  @override
  String get weekHint => 'Занятия появятся здесь после настройки расписания.';

  @override
  String get previousWeek => 'Предыдущая неделя';

  @override
  String get nextWeek => 'Следующая неделя';

  @override
  String get currentWeek => 'Текущая неделя';

  @override
  String get mon => 'Пн';

  @override
  String get tue => 'Вт';

  @override
  String get wed => 'Ср';

  @override
  String get thu => 'Чт';

  @override
  String get fri => 'Пт';

  @override
  String get sat => 'Сб';

  @override
  String get sun => 'Вс';

  @override
  String get monday => 'Понедельник';

  @override
  String get tuesday => 'Вторник';

  @override
  String get wednesday => 'Среда';

  @override
  String get thursday => 'Четверг';

  @override
  String get friday => 'Пятница';

  @override
  String get saturday => 'Суббота';

  @override
  String get sunday => 'Воскресенье';

  @override
  String get subjects => 'Предметы';

  @override
  String get students => 'Ученики';

  @override
  String get groupCatalog => 'Список групп';

  @override
  String get subjectCatalog => 'Справочник предметов';

  @override
  String get newGroup => 'Новая группа';

  @override
  String get editGroup => 'Редактировать группу';

  @override
  String get groupName => 'Название или номер группы';

  @override
  String get findGroup => 'Поиск по названию группы';

  @override
  String get noGroups => 'Групп пока нет';

  @override
  String get groupsHint =>
      'Создайте группу, чтобы добавить учеников и назначить предметы.';

  @override
  String get noMatch => 'Группы не найдены';

  @override
  String get noMatchHint => 'Попробуйте изменить запрос.';

  @override
  String get newStudent => 'Добавить ученика';

  @override
  String get editStudent => 'Редактировать ученика';

  @override
  String get lastName => 'Фамилия';

  @override
  String get firstName => 'Имя';

  @override
  String get middleName => 'Отчество';

  @override
  String get note => 'Заметка';

  @override
  String get optional => 'необязательно';

  @override
  String get noStudents => 'Ученики ещё не добавлены';

  @override
  String get newSubject => 'Новый предмет';

  @override
  String get editSubject => 'Редактировать предмет';

  @override
  String get subjectName => 'Название предмета';

  @override
  String get assignSubjects => 'Выбрать предметы';

  @override
  String get noSubjects => 'Предметов пока нет';

  @override
  String get noAssigned => 'Предметы ещё не назначены';

  @override
  String get subjectsHint =>
      'Добавьте предмет, чтобы использовать его в одной или нескольких группах.';

  @override
  String get requiredField => 'Заполните это поле';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get retry => 'Повторить';

  @override
  String get loadError => 'Не удалось открыть журнал';

  @override
  String get saveError => 'Не удалось сохранить изменения. Попробуйте ещё раз.';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get theme => 'Тема';

  @override
  String get systemTheme => 'Как в системе';

  @override
  String get lightTheme => 'Светлая';

  @override
  String get darkTheme => 'Тёмная';

  @override
  String get language => 'Язык интерфейса';

  @override
  String get dataSection => 'Данные на устройстве';

  @override
  String get demoTitle => 'Демонстрационные данные';

  @override
  String get demoLabel => 'Демо';

  @override
  String get demo => 'Добавить демонстрационные данные';

  @override
  String get demoHint =>
      'Будут добавлены одна группа, три ученика и четыре предмета. Ваши записи сохранятся.';

  @override
  String get demoAdded => 'Демонстрационные данные добавлены';

  @override
  String studentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ученика',
      many: '$count учеников',
      few: '$count ученика',
      one: '$count ученик',
    );
    return '$_temp0';
  }

  @override
  String subjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предмета',
      many: '$count предметов',
      few: '$count предмета',
      one: '$count предмет',
    );
    return '$_temp0';
  }

  @override
  String get calendar => 'Учебный календарь';

  @override
  String get schoolYear => 'Учебный год';

  @override
  String get workingDays => 'Учебные дни недели';

  @override
  String get holidays => 'Праздники и каникулы';

  @override
  String get newHoliday => 'Добавить неучебные даты';

  @override
  String get holidayName => 'Название периода';

  @override
  String get editHoliday => 'Изменить неучебные даты';

  @override
  String get removeHoliday => 'Удалить исключение';

  @override
  String get noHolidays => 'Неучебные даты не добавлены';

  @override
  String get bells => 'Расписание звонков';

  @override
  String get setBell => 'Настроить звонок';

  @override
  String get lessonNumber => 'Номер урока';

  @override
  String get startTime => 'Начало';

  @override
  String get endTime => 'Окончание';

  @override
  String get dateFrom => 'С';

  @override
  String get dateTo => 'По';

  @override
  String get dayDate => 'Дата';

  @override
  String get newRule => 'Добавить в расписание';

  @override
  String get editRule => 'Изменить регулярное расписание';

  @override
  String get rules => 'Регулярные занятия';

  @override
  String get oneOff => 'Добавить разовый урок';

  @override
  String get room => 'Кабинет';

  @override
  String get weekday => 'День недели';

  @override
  String get groupSubjectsRequired => 'Сначала назначьте предмет группе.';

  @override
  String get selectGroupSubjects => 'Группы и предмет';

  @override
  String get emptySelection => 'Выберите хотя бы одну группу.';

  @override
  String get ruleHistory =>
      'Изменение начнёт действовать с выбранной даты. Проведённые и перенесённые уроки сохранятся.';

  @override
  String get nextLesson => 'Ближайший урок';

  @override
  String get noUpcoming => 'Предстоящих уроков пока нет';

  @override
  String get lessonDetails => 'Занятие';

  @override
  String get planned => 'Запланировано';

  @override
  String get held => 'Проведено';

  @override
  String get canceled => 'Отменено';

  @override
  String get nonWorking => 'Неучебный день';

  @override
  String get moveLesson => 'Перенести занятие';

  @override
  String get cancelLesson => 'Отменить занятие';

  @override
  String get restoreLesson => 'Восстановить занятие';

  @override
  String get markHeld => 'Урок проведён';

  @override
  String get keepRecords => 'Сохранить оценки и заметки с занятием?';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get journal => 'Журнал';

  @override
  String get openJournal => 'Открыть журнал';

  @override
  String get allSubjects => 'Все предметы';

  @override
  String get lastFive => 'Последние 5';

  @override
  String get lastTen => 'Последние 10';

  @override
  String get allLessons => 'Все занятия';

  @override
  String get customLimit => 'Своё количество';

  @override
  String get dateRange => 'Диапазон дат';

  @override
  String get anchorDate => 'Опорная дата';

  @override
  String get todayAction => 'К сегодня';

  @override
  String get lessonCount => 'Количество занятий';

  @override
  String get noHeldLessons => 'Проведённых занятий пока нет';

  @override
  String get noJournalLessons => 'В выбранном периоде нет занятий';

  @override
  String get emptyJournalHint =>
      'Откройте запланированный урок или переключитесь на «Все занятия».';

  @override
  String get studentName => 'ФИО';

  @override
  String get absence => 'н';

  @override
  String get absent => 'Отсутствует';

  @override
  String get quickEntry => 'Быстрый ввод';

  @override
  String get otherEntry => 'Другое';

  @override
  String get secondGrade => 'Вторая оценка';

  @override
  String get firstGrade => 'Первая оценка';

  @override
  String get grade => 'Оценка';

  @override
  String get gradingScale => 'Шкала оценивания';

  @override
  String get gradeScale5 => '5-балльная';

  @override
  String get gradeScale100 => '100-балльная';

  @override
  String get gradeComment => 'Комментарий к оценке';

  @override
  String get cellComment => 'Комментарий к клетке';

  @override
  String get clearEntry => 'Очистить клетку';

  @override
  String get questionOpen => 'Нужно спросить';

  @override
  String get questionClosed => 'Вопрос закрыт';

  @override
  String get questionText => 'Текст вопроса';

  @override
  String get textMark => 'Текстовая отметка';

  @override
  String get qualitativeMark => 'Отметка';

  @override
  String get noMark => 'Без отметки';

  @override
  String get invalidNumber => 'Введите допустимое число.';

  @override
  String get invalidTimes => 'Окончание должно быть позже начала.';

  @override
  String get invalidDates => 'Конечная дата должна быть не раньше начальной.';

  @override
  String get recordSaved => 'Запись сохранена';

  @override
  String get undo => 'Отменить ввод';

  @override
  String get markHeldPrompt => 'Отметить урок проведённым и сохранить запись?';

  @override
  String get absenceClearsGrades =>
      'Отметка об отсутствии удалит оценки из клетки. Продолжить?';

  @override
  String get studentCard => 'Карточка ученика';

  @override
  String get history => 'История занятий';

  @override
  String get noGrades => 'Нет оценок';

  @override
  String get averageGrade => 'Средний балл';

  @override
  String get attendance => 'Посещаемость';

  @override
  String get missed => 'Пропуски';

  @override
  String get entryUnavailable => 'Для этой даты ввод недоступен.';

  @override
  String get clearDateRange => 'Сбросить диапазон';

  @override
  String get remove => 'Удалить';

  @override
  String get close => 'Закрыть';

  @override
  String get futureLesson => 'Предстоящий урок';

  @override
  String get addSchoolYear => 'Настроить учебный год';

  @override
  String get noBells => 'Звонки ещё не настроены';

  @override
  String get noRules => 'Регулярных занятий пока нет';

  @override
  String get selectSameSubject =>
      'Для совместного урока выберите группы с одним предметом.';

  @override
  String get periods => 'Учебные периоды';

  @override
  String get newPeriod => 'Добавить учебный период';

  @override
  String get editPeriod => 'Изменить учебный период';

  @override
  String get periodName => 'Название учебного периода';

  @override
  String get selectPeriod => 'Выбрать учебный период';

  @override
  String get noPeriods => 'Учебные периоды пока не заданы';

  @override
  String get recordActions => 'Действия с записью';

  @override
  String get archiveRecord => 'В архив';

  @override
  String get archivedRecord => 'В архиве';

  @override
  String get deleteForever => 'Удалить навсегда';

  @override
  String get historyArchiveHint =>
      'Есть история занятий или оценок. Архив сохраняет её.';

  @override
  String get deleteGroupDetails =>
      'Будут удалены группа, её состав, расписание и записи журнала этой группы. Карточки учеников, предметы и история других групп сохранятся.';

  @override
  String get deleteStudentDetails =>
      'Будут удалены карточка, фото, членство во всех группах, оценки и записи этого ученика.';

  @override
  String get deleteSubjectDetails =>
      'Предмет будет удалён из всех групп. Его расписание, занятия, оценки и заметки будут удалены.';

  @override
  String get deleteRuleDetails =>
      'Будут удалены все версии этого повторения, его занятия, оценки и заметки. Другие повторения сохранятся.';

  @override
  String get deleteLessonDetails =>
      'Будет удалено только это занятие вместе с его оценками и заметками. Остальные занятия сохранятся.';

  @override
  String get removeStudentFromGroup => 'Исключить из группы';

  @override
  String get removeStudentDetails =>
      'Ученик будет исключён из текущего состава. Карточка, фото, прошлые оценки и история сохранятся.';

  @override
  String get formerStudent => 'Выбыл из группы';

  @override
  String get studentDirectory => 'Справочник учеников';

  @override
  String get assignSchedule => 'Назначить уроки';

  @override
  String get groupSchedule => 'Расписание группы';

  @override
  String get stopRule => 'Прекратить будущие повторения';

  @override
  String get stopRuleDetails =>
      'Начиная с выбранной даты, будущие запланированные уроки исчезнут. Прошлые занятия, записи журнала и отмены сохранятся.';

  @override
  String get archiveLesson => 'Архивировать занятие';

  @override
  String get restoreArchive => 'Вернуть из архива';

  @override
  String get photo => 'Фото ученика';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get changePhoto => 'Заменить фото';

  @override
  String get removePhoto => 'Удалить фото';

  @override
  String get removePhotoDetails => 'Фото будет удалено из карточки ученика.';

  @override
  String get photoError =>
      'Не удалось обработать фото. Выберите другое изображение.';

  @override
  String get multiWeekdays => 'Дни недели';

  @override
  String get selectWeekday => 'Выберите хотя бы один день недели.';

  @override
  String get editOneOff => 'Редактировать разовый урок';

  @override
  String get backup => 'Резервные копии';

  @override
  String get makeBackup => 'Создать копию';

  @override
  String get restoreBackup => 'Восстановить из файла';

  @override
  String get saveRecovery => 'Сохранить страховочную копию';

  @override
  String get backupInfo =>
      'В копию входят группы, ученики с фотографиями, расписание, оценки, заметки и настройки.';

  @override
  String get lastBackup => 'Последняя сохранённая копия';

  @override
  String get noBackup => 'Копия пока не сохранена';

  @override
  String get fileSaved => 'Файл сохранён';

  @override
  String get fileError => 'Не удалось открыть или сохранить файл.';

  @override
  String get invalidBackup =>
      'Файл повреждён или версия копии не поддерживается.';

  @override
  String get restoreWarning =>
      'Текущие данные будут заменены содержимым копии. Перед заменой будет сохранена страховочная копия.';

  @override
  String get restoreDone => 'Данные восстановлены';

  @override
  String get restoreFailed =>
      'Восстановление не удалось. Текущие данные сохранены.';

  @override
  String get lessonRecords => 'Занятия';

  @override
  String get gradeRecords => 'Оценки';

  @override
  String get importStudents => 'Импорт учеников';

  @override
  String get importInput =>
      'По одному ученику на строку. Сначала фамилия, затем имя и при наличии отчество.';

  @override
  String get openExcel => 'Открыть Excel';

  @override
  String get previewImport => 'Проверить список';

  @override
  String get duplicateStudent => 'Возможный дубль';

  @override
  String get invalidStudent => 'Проверьте фамилию и имя';

  @override
  String get importReady => 'Готовы к добавлению';

  @override
  String get importVerifyHint =>
      'Дубли и неполные строки пропускаются. Исправьте список или добавьте готовые строки.';

  @override
  String get importTooLarge => 'Список должен содержать не более 1000 строк.';

  @override
  String get exportJournal => 'Экспорт журнала';

  @override
  String get exportExcel => 'Сохранить Excel';

  @override
  String get exportPdf => 'Сохранить PDF';

  @override
  String get exportFormat => 'Формат файла';

  @override
  String get reminders => 'Напоминания об уроках';

  @override
  String get reminderOff => 'Отключены';

  @override
  String get reminderMinutes => 'За сколько минут напоминать';

  @override
  String get reminderPermission =>
      'Разрешите уведомления в настройках Android.';

  @override
  String get reminderIntro =>
      'Напоминания учитывают отмены и переносы. Android может отложить доставку при энергосбережении.';

  @override
  String get month => 'Месяц';

  @override
  String get prevMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get currentMonth => 'Текущий месяц';

  @override
  String get chooseScheduleDate => 'Перейти к дате';

  @override
  String get chooseLesson => 'Выберите занятие';

  @override
  String get chooseLessonGroup => 'Выберите группу';

  @override
  String get lessonActions => 'Действия с занятием';

  @override
  String get noLessonsForDate => 'На эту дату занятий нет';

  @override
  String get startsOn => 'Дата начала';

  @override
  String get endsOn => 'Дата окончания';

  @override
  String get historicalRuleHint =>
      'Если уроки начались раньше, выберите дату начала в прошлом. В календаре можно сменить год или ввести дату вручную.';

  @override
  String get monthNames =>
      'январь;февраль;март;апрель;май;июнь;июль;август;сентябрь;октябрь;ноябрь;декабрь';

  @override
  String get journalAppearance => 'Вид журнала';

  @override
  String get cellWidth => 'Ширина столбца';

  @override
  String get rowHeight => 'Высота строки';

  @override
  String get gradeSize => 'Размер оценки';

  @override
  String get journalFont => 'Шрифт журнала';

  @override
  String get systemFont => 'Системный';

  @override
  String get serifFont => 'С засечками';

  @override
  String get resetAppearance => 'Сбросить оформление';

  @override
  String get previewAppearance => 'Предпросмотр таблицы';

  @override
  String get appearanceHint => 'Настройки применяются к таблице журнала.';

  @override
  String get schedulePhoto => 'Фото расписания';

  @override
  String get schedulePhotoHint =>
      'Добавьте фото расписания для справки. Откройте его, чтобы увеличить.';

  @override
  String get zoomPhoto => 'Увеличить фото';

  @override
  String get removeSchedulePhoto => 'Удалить фото расписания?';

  @override
  String get termGrades => 'Итоговые оценки';

  @override
  String get termGrade => 'Итоговая оценка';

  @override
  String get noTermGrade => 'Итоговая оценка не выставлена';

  @override
  String get termGradesHint =>
      'Добавьте учебный период в настройках календаря.';

  @override
  String get deletePeriodDetails =>
      'Учебный период и его итоговые оценки будут удалены. Оценки за отдельные уроки сохранятся.';

  @override
  String get groupStatistics => 'Статистика группы';

  @override
  String get yearStatistics => 'Весь учебный год';

  @override
  String get conductedLessons => 'Проведено занятий';

  @override
  String get gradedMarks => 'Числовых оценок';

  @override
  String get visitCount => 'Присутствий';

  @override
  String get selectSubject => 'Выберите предмет';

  @override
  String get chooseYear => 'Учебный год';

  @override
  String get personalization => 'Персонализация';

  @override
  String get gradeColors => 'Цвета оценок и отметок';

  @override
  String get personalThemes => 'Темы';

  @override
  String get branding => 'Название и значок';

  @override
  String get journalLayout => 'Оформление журнала';

  @override
  String get highlightMode => 'Цветовое выделение';

  @override
  String get inkHighlight => 'Цвет текста';

  @override
  String get fillHighlight => 'Цвет фона';

  @override
  String get bothHighlight => 'Цвет текста и фона';

  @override
  String get noHighlight => 'Без цветового выделения';

  @override
  String get commentIndicators => 'Показывать значки комментариев';

  @override
  String get fivePointColors => 'Пятибалльная шкала и отметки';

  @override
  String get hundredPointColors => 'Диапазоны стобалльной шкалы';

  @override
  String get plusColor => 'Плюс (+)';

  @override
  String get minusColor => 'Минус (−)';

  @override
  String get textColorMark => 'Текстовая отметка';

  @override
  String get questionColor => 'Нужно спросить (•)';

  @override
  String get absenceColor => 'Отсутствие';

  @override
  String get addBand => 'Добавить диапазон';

  @override
  String get removeBand => 'Удалить диапазон';

  @override
  String get bandStart => 'От';

  @override
  String get bandEnd => 'До';

  @override
  String get rangeBounds =>
      'Введите целые числа от 0 до 100. Начало должно быть не больше конца.';

  @override
  String get rangeGap =>
      'Диапазоны должны покрывать все оценки от 0 до 100 без пропусков.';

  @override
  String get rangeOverlap =>
      'Диапазоны пересекаются. Каждая оценка должна входить только в один диапазон.';

  @override
  String get chooseColor => 'Выбрать цвет';

  @override
  String get hexColor => 'Код цвета, например #2868AB';

  @override
  String get invalidHex => 'Введите шесть шестнадцатеричных цифр.';

  @override
  String get presetClassic => 'Классическая';

  @override
  String get presetPaper => 'Бумажный журнал';

  @override
  String get presetOcean => 'Океан';

  @override
  String get presetForest => 'Лес';

  @override
  String get presetLavender => 'Лаванда';

  @override
  String get presetGraphite => 'Графит';

  @override
  String get themeModeLabel => 'Режим оформления';

  @override
  String get accentColor => 'Акцентный цвет';

  @override
  String get defaultAccent => 'Акцент темы';

  @override
  String get insideTitle => 'Название внутри приложения';

  @override
  String get titleRequired => 'Введите название.';

  @override
  String get titleTooLong => 'Название должно содержать не более 40 символов.';

  @override
  String get launcherLabelInfo =>
      'На рабочем столе название остаётся Журнал ЛКТС.';

  @override
  String get launcherIconLabel => 'Значок на рабочем столе Android';

  @override
  String get launcherDelay =>
      'Рабочий стол Android может обновить значок с задержкой.';

  @override
  String get launcherFailure =>
      'Android не применил значок. Приложение повторит попытку при запуске.';

  @override
  String get launcherAndroidOnly =>
      'Значки рабочего стола доступны на Android.';

  @override
  String get iconJournal => 'Журнал';

  @override
  String get iconBook => 'Книга';

  @override
  String get iconCalendar => 'Календарь';

  @override
  String get iconCap => 'Академическая шапочка';

  @override
  String get iconInitials => 'Инициалы TJ';

  @override
  String get iconMinimal => 'Галочка';

  @override
  String get chosenIcon => 'Текущий значок';

  @override
  String get nameWidth => 'Ширина столбца ФИО';

  @override
  String get nameSize => 'Размер ФИО';

  @override
  String get dateSize => 'Размер заголовков дат';

  @override
  String get density => 'Плотность таблицы';

  @override
  String get densityCompact => 'Компактная';

  @override
  String get densityNormal => 'Обычная';

  @override
  String get densitySpacious => 'Просторная';

  @override
  String get gridLines => 'Показывать линии таблицы';

  @override
  String get lineStrength => 'Интенсивность линий';

  @override
  String get highlightSelection => 'Выделять выбранную строку и столбец';

  @override
  String get highlightCurrent => 'Выделять текущее занятие';

  @override
  String get resetPalette => 'Сбросить цвета и отметки';

  @override
  String get resetTheme => 'Сбросить тему';

  @override
  String get resetBranding => 'Вернуть стандартное название и значок';

  @override
  String get resetTitle => 'Вернуть название Журнал ЛКТС';

  @override
  String get resetIcon => 'Вернуть стандартный значок';

  @override
  String get resetPersonalization => 'Сбросить всю персонализацию';

  @override
  String get confirmPersonalizationReset =>
      'Восстановить стандартные цвета, тему, название, значок и параметры таблицы? Группы, ученики, расписание, оценки и заметки сохранятся.';

  @override
  String get exampleComment => 'Ответил на оба вопроса.';

  @override
  String get backupEncrypted => 'Создать копию с паролем';

  @override
  String get backupPassword => 'Пароль резервной копии';

  @override
  String get backupPasswordHint =>
      'Запомните пароль. Без него открыть копию нельзя.';

  @override
  String get backupWrongPassword => 'Неверный пароль или файл повреждён.';

  @override
  String get backupWithoutPhotos => 'Сохранить без фото учеников';

  @override
  String get backupSizeExceeded => 'Файл превышает предел 64 МиБ.';

  @override
  String get backupPasswordAgain => 'Повторите пароль';

  @override
  String get todayLessons => 'Занятия сегодня';

  @override
  String get groupFilterAll => 'Все';

  @override
  String get groupFilterFavorites => 'Избранные';

  @override
  String get groupFilterArchive => 'Архив';

  @override
  String get groupSearchPrompt => 'Найти группу или ученика';

  @override
  String get favoriteGroupAdd => 'Добавить в избранное';

  @override
  String get favoriteGroupRemove => 'Убрать из избранного';

  @override
  String get schoolSettings => 'Учебный процесс';

  @override
  String todayLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count урока',
      many: '$count уроков',
      few: '$count урока',
      one: '$count урок',
    );
    return '$_temp0';
  }

  @override
  String get lessonTopic => 'Тема урока';

  @override
  String get lessonHomework => 'Домашнее задание';

  @override
  String get homeworkDue => 'Срок сдачи';

  @override
  String get copyPriorTopic => 'Как в прошлый раз';

  @override
  String get noPriorTopic => 'Предыдущая тема не найдена';

  @override
  String get topicSearch => 'Поиск по темам уроков';

  @override
  String get bulkInput => 'Быстрый ввод по уроку';

  @override
  String get bulkEveryonePresent => 'Урок проведён, все присутствуют';

  @override
  String get bulkByRoster => 'Ввод по списку';

  @override
  String get bulkAbsent => 'Отметить отсутствующих';

  @override
  String get bulkNext => 'Следующий ученик';

  @override
  String get bulkReady => 'Записи сохранены';

  @override
  String get bulkClearGrade =>
      'При отметке отсутствия оценки этих учеников за урок будут сняты.';

  @override
  String get entrySaving => 'Сохранение записей…';

  @override
  String get commentTemplates => 'Шаблоны комментариев';

  @override
  String get templateNew => 'Добавить шаблон';

  @override
  String get templateText => 'Текст шаблона';

  @override
  String get templateStarterOne => 'Хорошая работа!';

  @override
  String get templateStarterTwo => 'Повтори тему и исправь ошибки.';

  @override
  String get templateStarterThree => 'Домашнее задание выполнено.';

  @override
  String get templateLimit => 'Можно сохранить до 30 шаблонов.';

  @override
  String get moveUp => 'Переместить выше';

  @override
  String get moveDown => 'Переместить ниже';

  @override
  String get parentContacts => 'Контакты родителей';

  @override
  String get contactAdd => 'Добавить контакт';

  @override
  String get contactName => 'Имя контакта';

  @override
  String get contactRole => 'Роль';

  @override
  String get contactMother => 'Мать';

  @override
  String get contactFather => 'Отец';

  @override
  String get contactGuardian => 'Опекун';

  @override
  String get contactPhone => 'Номер телефона';

  @override
  String get contactPhoneInvalid => 'Проверьте номер телефона.';

  @override
  String get contactCall => 'Позвонить';

  @override
  String get contactAppUnavailable =>
      'Приложение для этого действия недоступно.';

  @override
  String get workTypes => 'Типы работ и веса';

  @override
  String get workCurrent => 'Текущая';

  @override
  String get workOral => 'Устный ответ';

  @override
  String get workIndependent => 'Самостоятельная';

  @override
  String get workTest => 'Контрольная';

  @override
  String get workDictation => 'Диктант';

  @override
  String get workReport => 'Реферат';

  @override
  String get workType => 'Тип работы';

  @override
  String get workWeight => 'Вес оценки';

  @override
  String get showWorkTypes => 'Показывать значки типов работ';

  @override
  String get suggestTerm => 'Предложить из среднего';

  @override
  String get annualGrade => 'Годовая оценка';

  @override
  String get roundingThreshold => 'Порог округления вверх';

  @override
  String get minimumGrades => 'Минимум оценок';

  @override
  String get fewGrades => 'Мало оценок';

  @override
  String get keepManualGrade => 'Ручная оценка сохранится';

  @override
  String get selectProposals => 'Подтвердить выбранные оценки';

  @override
  String get importAddDuplicate => 'Добавить как другого ученика';

  @override
  String get importSkipRow => 'Пропустить строку';

  @override
  String get importLine => 'Строка';

  @override
  String get importAdded => 'Добавлено';

  @override
  String get importSkipped => 'Пропущено';

  @override
  String get importEditRow => 'Исправить строку';

  @override
  String get globalSearch => 'Поиск по журналу';

  @override
  String get studentReport => 'Отчёт ученика в PDF';

  @override
  String get shareReport => 'Поделиться PDF';

  @override
  String get reportLanguage => 'Язык отчёта';

  @override
  String get attention => 'Требуют внимания';

  @override
  String get attentionDrop => 'Снижение средней оценки';

  @override
  String get attentionAbsences => 'Пропуски подряд';

  @override
  String get attentionQuestions => 'Давно не спрашивали';

  @override
  String get attentionNoGrades => 'Нет оценок за период';

  @override
  String get attentionClear => 'По выбранным правилам совпадений нет';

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
  String get scheduleDraft => 'Изменения занятия не сохранены';

  @override
  String get discardDraft => 'Отказаться от изменений';

  @override
  String get scheduleHelp => 'Как это работает';

  @override
  String get scheduleGrid => 'Сетка';

  @override
  String get scheduleList => 'Список';

  @override
  String get scheduleManagement => 'Управление расписанием';

  @override
  String get scheduleActions => 'Действия расписания';

  @override
  String get addScheduleLesson => 'Добавить занятие';

  @override
  String get calendarPeriods => 'Периоды';

  @override
  String get calendarBells => 'Звонки';

  @override
  String get calendarHolidays => 'Выходные';

  @override
  String get settingsApp => 'Приложение';

  @override
  String get settingsProtection => 'Данные и защита';

  @override
  String get emptyGroupArchive => 'В архиве пока нет групп';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get scheduleDots => 'Точка под датой означает, что есть занятия';

  @override
  String get groupOverview => 'Обзор';

  @override
  String get findStudent => 'Найти ученика';

  @override
  String get studentHistoryTab => 'История';

  @override
  String get studentContactsTab => 'Контакты';

  @override
  String get scheduleWeekdaysShort => 'Пн;Вт;Ср;Чт;Пт;Сб;Вс';

  @override
  String get lessonTimeHeader => 'Время';

  @override
  String get settingsCalendarHint => 'Периоды, каникулы и выходные';

  @override
  String get settingsBellsHint => 'Время начала и окончания уроков';

  @override
  String get settingsWorkTypesHint => 'Типы оценок и их вклад в средний балл';

  @override
  String get settingsPersonalizationHint =>
      'Темы, цвета, оформление журнала и значок';

  @override
  String get settingsTemplatesHint => 'Готовые формулировки для журнала';

  @override
  String get settingsImportExport => 'Импорт и экспорт';

  @override
  String get settingsTransferFormats => 'Ученики и журнал · XLSX, CSV, PDF';

  @override
  String get settingsImportFormats => 'Список из XLSX, CSV или текста';

  @override
  String get settingsExportFormats => 'Журнал группы в XLSX или PDF';

  @override
  String settingsReminderDelay(int minutes) {
    return 'За $minutes мин';
  }

  @override
  String get markGroupLabel => 'Отметки';

  @override
  String get gradesGroupLabel => 'Оценки';

  @override
  String get gradeExcellent => 'Отлично';

  @override
  String get gradeGood => 'Хорошо';

  @override
  String get gradeFair => 'Удовлетворительно';

  @override
  String get gradePoor => 'Неудовлетворительно';

  @override
  String get gradeVeryPoor => 'Очень плохо';

  @override
  String get paletteInkShort => 'Текст';

  @override
  String get paletteFillShort => 'Фон';

  @override
  String get paletteBothShort => 'Оба';

  @override
  String get paletteStyleHint => 'Меняет оформление отметок';

  @override
  String get extraSizes => 'Дополнительные размеры';

  @override
  String get backupContains => 'Что входит в копию';

  @override
  String get workWeightExample => 'Пример расчёта';

  @override
  String workWeightSummary(String average) {
    return 'Средний балл: $average';
  }

  @override
  String get subjectSearchHint => 'Найти предмет';

  @override
  String get activeCatalog => 'Активные';

  @override
  String get emptySubjectArchive => 'Архив предметов пуст';

  @override
  String subjectGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count группы',
      many: '$count групп',
      few: '$count группы',
      one: '$count группа',
    );
    return '$_temp0';
  }

  @override
  String get recurringShort => 'Регулярное';

  @override
  String get oneTimeShort => 'Разовое';

  @override
  String get recentLessonsLabel => 'Последние уроки';
}
