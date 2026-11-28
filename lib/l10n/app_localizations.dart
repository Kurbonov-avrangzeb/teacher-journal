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
  /// **'Журнал преподавателя'**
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
