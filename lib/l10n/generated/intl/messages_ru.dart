// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ru';

  static String m0(count) =>
      "${Intl.plural(count, one: '${count} файл', few: '${count} файла', many: '${count} файлов', other: '${count} файла')}";

  static String m1(name) => "Удалить ${name}";

  static String m2(size) => "${size} МБ";

  static String m3(percent) => "Загрузка, ${percent}%";

  static String m4(done, total) => "${done} из ${total}";

  static String m5(date) => "До ${date}";

  static String m6(max) =>
      "${Intl.plural(max, one: 'Не больше ${max} файла', few: 'Не больше ${max} файлов', many: 'Не больше ${max} файлов', other: 'Не больше ${max} файла')}";

  static String m7(max) =>
      "${Intl.plural(max, one: 'Не больше ${max} пункта', few: 'Не больше ${max} пунктов', many: 'Не больше ${max} пунктов', other: 'Не больше ${max} пункта')}";

  static String m8(seconds) => "Отправить код через ${seconds} сек";

  static String m9(destination) => "Мы отправили код на: ${destination}";

  static String m10(title) => "${title} удалена";

  static String m11(count) =>
      "${Intl.plural(count, one: '${count} задача', few: '${count} задачи', many: '${count} задач', other: '${count} задачи')}";

  static String m12(count) =>
      "${Intl.plural(count, one: '${count} год', few: '${count} года', other: '${count} лет')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "about": MessageLookupByLibrary.simpleMessage("О приложении"),
        "age": MessageLookupByLibrary.simpleMessage("Возраст"),
        "birthday": MessageLookupByLibrary.simpleMessage("День рождения"),
        "birthdayIsRequired":
            MessageLookupByLibrary.simpleMessage("Дата рождения обязательна"),
        "calendar": MessageLookupByLibrary.simpleMessage("Календарь"),
        "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
        "clearAll": MessageLookupByLibrary.simpleMessage("Очистить всё"),
        "completed": MessageLookupByLibrary.simpleMessage("Завершена"),
        "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
        "connectivityOffline":
            MessageLookupByLibrary.simpleMessage("Нет подключения к интернету"),
        "connectivityRestored":
            MessageLookupByLibrary.simpleMessage("Соединение восстановлено"),
        "create": MessageLookupByLibrary.simpleMessage("Создать"),
        "createTask": MessageLookupByLibrary.simpleMessage("Создать задачу"),
        "dark": MessageLookupByLibrary.simpleMessage("Тёмная"),
        "date": MessageLookupByLibrary.simpleMessage("Дата"),
        "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
        "deleteNoteConfirmation": MessageLookupByLibrary.simpleMessage(
            "Вы уверены, что хотите удалить эту заметку?"),
        "deleteTask": MessageLookupByLibrary.simpleMessage("Удалить задачу"),
        "deleteTaskConfirmation": MessageLookupByLibrary.simpleMessage(
            "Вы уверены, что хотите удалить эту задачу?"),
        "description": MessageLookupByLibrary.simpleMessage("Описание"),
        "endTime": MessageLookupByLibrary.simpleMessage("Время окончания"),
        "endTimeMustBeAfterStart": MessageLookupByLibrary.simpleMessage(
            "Время окончания должно быть позже начала"),
        "enterPassword": MessageLookupByLibrary.simpleMessage("Введите пароль"),
        "enterPhoneNumber":
            MessageLookupByLibrary.simpleMessage("Введите номер телефона"),
        "enterYourName":
            MessageLookupByLibrary.simpleMessage("Введите ваше имя"),
        "failedToLoadProfile": MessageLookupByLibrary.simpleMessage(
            "Не удалось загрузить профиль"),
        "failedToLoadTaskDetails": MessageLookupByLibrary.simpleMessage(
            "Не удалось загрузить детали задачи"),
        "haveAccount":
            MessageLookupByLibrary.simpleMessage("Уже есть аккаунт?"),
        "haveNoAccount": MessageLookupByLibrary.simpleMessage("Нет аккаунта?"),
        "language": MessageLookupByLibrary.simpleMessage("Язык"),
        "light": MessageLookupByLibrary.simpleMessage("Светлая"),
        "loggingOut":
            MessageLookupByLibrary.simpleMessage("Выход из системы..."),
        "login": MessageLookupByLibrary.simpleMessage("Вход"),
        "name": MessageLookupByLibrary.simpleMessage("Имя"),
        "newNote": MessageLookupByLibrary.simpleMessage("Новая заметка"),
        "newNoteChecklist":
            MessageLookupByLibrary.simpleMessage("Новый список"),
        "newNoteEvent": MessageLookupByLibrary.simpleMessage("Новое событие"),
        "newNoteLink": MessageLookupByLibrary.simpleMessage("Новая ссылка"),
        "newNoteMemory":
            MessageLookupByLibrary.simpleMessage("Новое воспоминание"),
        "newNoteTask": MessageLookupByLibrary.simpleMessage("Новая задача"),
        "noNotesYet": MessageLookupByLibrary.simpleMessage("Заметок пока нет"),
        "noResultsFound":
            MessageLookupByLibrary.simpleMessage("Ничего не найдено"),
        "noTasksForDate":
            MessageLookupByLibrary.simpleMessage("Нет задач на эту дату"),
        "noTasksYet": MessageLookupByLibrary.simpleMessage("Пока нет задач"),
        "notCompleted": MessageLookupByLibrary.simpleMessage("Не завершена"),
        "noteActionComplete":
            MessageLookupByLibrary.simpleMessage("Отметить выполненной"),
        "noteActionDelete":
            MessageLookupByLibrary.simpleMessage("Удалить заметку"),
        "noteActionRefreshPreview":
            MessageLookupByLibrary.simpleMessage("Обновить превью"),
        "noteActionReopen":
            MessageLookupByLibrary.simpleMessage("Вернуть в работу"),
        "noteAttachmentAdd":
            MessageLookupByLibrary.simpleMessage("Добавить файл"),
        "noteAttachmentCount": m0,
        "noteAttachmentKindFile": MessageLookupByLibrary.simpleMessage("Файл"),
        "noteAttachmentKindPhoto": MessageLookupByLibrary.simpleMessage("Фото"),
        "noteAttachmentKindVideo":
            MessageLookupByLibrary.simpleMessage("Видео"),
        "noteAttachmentRemove": m1,
        "noteAttachmentRetry":
            MessageLookupByLibrary.simpleMessage("Нажмите, чтобы повторить"),
        "noteAttachmentSize": m2,
        "noteAttachmentUploading": m3,
        "noteAttachments": MessageLookupByLibrary.simpleMessage("Вложения"),
        "noteChecklistItems": MessageLookupByLibrary.simpleMessage("Пункты"),
        "noteChecklistItemsHint":
            MessageLookupByLibrary.simpleMessage("Один пункт на строку"),
        "noteChecklistProgress": m4,
        "noteDeleted": MessageLookupByLibrary.simpleMessage("Заметка удалена"),
        "noteDetails": MessageLookupByLibrary.simpleMessage("Заметка"),
        "noteDone": MessageLookupByLibrary.simpleMessage("Готово"),
        "noteDue": m5,
        "noteDueDate": MessageLookupByLibrary.simpleMessage("Срок"),
        "noteFilterAll": MessageLookupByLibrary.simpleMessage("Все"),
        "noteHappenedOn":
            MessageLookupByLibrary.simpleMessage("Когда это было"),
        "noteIssueAttachmentTooLarge":
            MessageLookupByLibrary.simpleMessage("Файл слишком большой"),
        "noteIssueChecklistEmpty":
            MessageLookupByLibrary.simpleMessage("Добавьте хотя бы один пункт"),
        "noteIssueEndNotAfterStart": MessageLookupByLibrary.simpleMessage(
            "Окончание должно быть позже начала"),
        "noteIssueMemoryEmpty": MessageLookupByLibrary.simpleMessage(
            "Напишите что-нибудь или добавьте файл"),
        "noteIssueTooManyAttachments": m6,
        "noteIssueTooManyItems": m7,
        "noteIssueUrlInvalid": MessageLookupByLibrary.simpleMessage(
            "Введите веб-адрес, который начинается с http:// или https://"),
        "noteKindChecklist": MessageLookupByLibrary.simpleMessage("Список"),
        "noteKindEvent": MessageLookupByLibrary.simpleMessage("Событие"),
        "noteKindLink": MessageLookupByLibrary.simpleMessage("Ссылка"),
        "noteKindMemory": MessageLookupByLibrary.simpleMessage("Воспоминание"),
        "noteKindTask": MessageLookupByLibrary.simpleMessage("Задача"),
        "noteLinkPreviewLoading":
            MessageLookupByLibrary.simpleMessage("Загружаем превью"),
        "noteLocation": MessageLookupByLibrary.simpleMessage("Место"),
        "noteNoAttachments":
            MessageLookupByLibrary.simpleMessage("Нет вложений"),
        "noteNoPreview":
            MessageLookupByLibrary.simpleMessage("Превью пока нет"),
        "noteOpen": MessageLookupByLibrary.simpleMessage("Не выполнена"),
        "noteOverdue": MessageLookupByLibrary.simpleMessage("Просрочено"),
        "noteSaved": MessageLookupByLibrary.simpleMessage("Заметка сохранена"),
        "noteText": MessageLookupByLibrary.simpleMessage("Заметки"),
        "noteTextHint":
            MessageLookupByLibrary.simpleMessage("Что ещё стоит сохранить"),
        "noteTime": MessageLookupByLibrary.simpleMessage("Время"),
        "noteTitle": MessageLookupByLibrary.simpleMessage("Заголовок"),
        "noteTitleHint": MessageLookupByLibrary.simpleMessage("О чём заметка?"),
        "noteUrl": MessageLookupByLibrary.simpleMessage("Веб-адрес"),
        "noteUrlHint":
            MessageLookupByLibrary.simpleMessage("https://example.com"),
        "noteVideo": MessageLookupByLibrary.simpleMessage("Видео"),
        "notebook": MessageLookupByLibrary.simpleMessage("Блокнот"),
        "otpInvalid": MessageLookupByLibrary.simpleMessage(
            "Код неверен или истёк. Попробуйте ещё раз."),
        "otpResend":
            MessageLookupByLibrary.simpleMessage("Отправить код ещё раз"),
        "otpResendIn": m8,
        "otpSubtitle": m9,
        "otpTitle":
            MessageLookupByLibrary.simpleMessage("Введите код подтверждения"),
        "password": MessageLookupByLibrary.simpleMessage("Пароль"),
        "personalInfo": MessageLookupByLibrary.simpleMessage("Личные данные"),
        "phoneNumber": MessageLookupByLibrary.simpleMessage("Номер телефона"),
        "preferences": MessageLookupByLibrary.simpleMessage("Настройки"),
        "privacyPolicy":
            MessageLookupByLibrary.simpleMessage("Политика конфиденциальности"),
        "privacyPolicyComingSoon": MessageLookupByLibrary.simpleMessage(
            "Политика конфиденциальности скоро появится!"),
        "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
        "recentSearches":
            MessageLookupByLibrary.simpleMessage("Недавние запросы"),
        "refresh": MessageLookupByLibrary.simpleMessage("Обновить"),
        "retry": MessageLookupByLibrary.simpleMessage("Повторить"),
        "search": MessageLookupByLibrary.simpleMessage("Поиск"),
        "searchNotesHint":
            MessageLookupByLibrary.simpleMessage("Поиск заметок"),
        "searchTasksHint": MessageLookupByLibrary.simpleMessage("Поиск задач"),
        "selectDate": MessageLookupByLibrary.simpleMessage("Выберите дату"),
        "selectLanguage": MessageLookupByLibrary.simpleMessage("Выберите язык"),
        "selectYourBirthday":
            MessageLookupByLibrary.simpleMessage("Выберите дату рождения"),
        "signInWithCode": MessageLookupByLibrary.simpleMessage("Войти по коду"),
        "signUp": MessageLookupByLibrary.simpleMessage("Регистрация"),
        "startTime": MessageLookupByLibrary.simpleMessage("Время начала"),
        "startTypingToSearch": MessageLookupByLibrary.simpleMessage(
            "Начните вводить запрос для поиска задач"),
        "status": MessageLookupByLibrary.simpleMessage("Статус"),
        "system": MessageLookupByLibrary.simpleMessage("Системная"),
        "taskCreatedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Задача успешно создана"),
        "taskDeleted": m10,
        "taskDeletedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Задача успешно удалена"),
        "taskDescriptionHint":
            MessageLookupByLibrary.simpleMessage("Введите описание задачи"),
        "taskDetails": MessageLookupByLibrary.simpleMessage("Детали задачи"),
        "taskTitle": MessageLookupByLibrary.simpleMessage("Название"),
        "taskTitleHint":
            MessageLookupByLibrary.simpleMessage("Введите название задачи"),
        "tasks": MessageLookupByLibrary.simpleMessage("Задачи"),
        "tasksCount": m11,
        "termsAndConditions":
            MessageLookupByLibrary.simpleMessage("Условия использования"),
        "termsComingSoon": MessageLookupByLibrary.simpleMessage(
            "Условия использования скоро появятся!"),
        "theme": MessageLookupByLibrary.simpleMessage("Тема"),
        "themeSwitchingComingSoon": MessageLookupByLibrary.simpleMessage(
            "Переключение темы скоро появится!"),
        "toContinue": MessageLookupByLibrary.simpleMessage("Продолжить"),
        "toLogin": MessageLookupByLibrary.simpleMessage("Войти"),
        "toLogout": MessageLookupByLibrary.simpleMessage("Выйти"),
        "toRegister":
            MessageLookupByLibrary.simpleMessage("Зарегистрироваться"),
        "today": MessageLookupByLibrary.simpleMessage("Сегодня"),
        "tomorrow": MessageLookupByLibrary.simpleMessage("Завтра"),
        "version": MessageLookupByLibrary.simpleMessage("Версия"),
        "yearsOld": m12
      };
}
