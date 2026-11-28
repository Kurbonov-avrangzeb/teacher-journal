// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Журнал преподавателя';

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
}
