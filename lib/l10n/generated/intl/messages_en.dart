// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, one: '${count} file', other: '${count} files')}";

  static String m1(name) => "Remove ${name}";

  static String m2(size) => "${size} MB";

  static String m3(percent) => "Uploading, ${percent}%";

  static String m4(done, total) => "${done} of ${total}";

  static String m5(date) => "Due ${date}";

  static String m6(max) =>
      "${Intl.plural(max, one: 'No more than ${max} file', other: 'No more than ${max} files')}";

  static String m7(max) =>
      "${Intl.plural(max, one: 'No more than ${max} item', other: 'No more than ${max} items')}";

  static String m8(seconds) => "Resend code in ${seconds} sec";

  static String m9(destination) => "We sent the code to: ${destination}";

  static String m10(title) => "${title} deleted";

  static String m11(count) =>
      "${Intl.plural(count, one: '${count} task', other: '${count} tasks')}";

  static String m12(count) =>
      "${Intl.plural(count, one: '${count} year old', other: '${count} years old')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "about": MessageLookupByLibrary.simpleMessage("About"),
        "age": MessageLookupByLibrary.simpleMessage("Age"),
        "birthday": MessageLookupByLibrary.simpleMessage("Birthday"),
        "birthdayIsRequired":
            MessageLookupByLibrary.simpleMessage("Birthday is required"),
        "calendar": MessageLookupByLibrary.simpleMessage("Calendar"),
        "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
        "clearAll": MessageLookupByLibrary.simpleMessage("Clear all"),
        "completed": MessageLookupByLibrary.simpleMessage("Completed"),
        "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
        "connectivityOffline":
            MessageLookupByLibrary.simpleMessage("No internet connection"),
        "connectivityRestored":
            MessageLookupByLibrary.simpleMessage("Back online"),
        "create": MessageLookupByLibrary.simpleMessage("Create"),
        "createTask": MessageLookupByLibrary.simpleMessage("Create Task"),
        "dark": MessageLookupByLibrary.simpleMessage("Dark"),
        "date": MessageLookupByLibrary.simpleMessage("Date"),
        "delete": MessageLookupByLibrary.simpleMessage("Delete"),
        "deleteNoteConfirmation": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to delete this note?"),
        "deleteTask": MessageLookupByLibrary.simpleMessage("Delete Task"),
        "deleteTaskConfirmation": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to delete this task?"),
        "description": MessageLookupByLibrary.simpleMessage("Description"),
        "endTime": MessageLookupByLibrary.simpleMessage("End Time"),
        "endTimeMustBeAfterStart": MessageLookupByLibrary.simpleMessage(
            "End time must be after start time"),
        "enterPassword": MessageLookupByLibrary.simpleMessage("Enter password"),
        "enterPhoneNumber":
            MessageLookupByLibrary.simpleMessage("Enter phone number"),
        "enterYourName":
            MessageLookupByLibrary.simpleMessage("Enter your name"),
        "failedToLoadProfile":
            MessageLookupByLibrary.simpleMessage("Failed to load profile"),
        "failedToLoadTaskDetails":
            MessageLookupByLibrary.simpleMessage("Failed to load task details"),
        "haveAccount":
            MessageLookupByLibrary.simpleMessage("Already have an account?"),
        "haveNoAccount":
            MessageLookupByLibrary.simpleMessage("Don\'t have an account?"),
        "language": MessageLookupByLibrary.simpleMessage("Language"),
        "light": MessageLookupByLibrary.simpleMessage("Light"),
        "loggingOut": MessageLookupByLibrary.simpleMessage("Logging out..."),
        "login": MessageLookupByLibrary.simpleMessage("Login"),
        "name": MessageLookupByLibrary.simpleMessage("Name"),
        "newNote": MessageLookupByLibrary.simpleMessage("New note"),
        "newNoteChecklist":
            MessageLookupByLibrary.simpleMessage("New checklist"),
        "newNoteEvent": MessageLookupByLibrary.simpleMessage("New event"),
        "newNoteLink": MessageLookupByLibrary.simpleMessage("New link"),
        "newNoteMemory": MessageLookupByLibrary.simpleMessage("New memory"),
        "newNoteTask": MessageLookupByLibrary.simpleMessage("New task"),
        "noNotesYet": MessageLookupByLibrary.simpleMessage("No notes yet"),
        "noResultsFound":
            MessageLookupByLibrary.simpleMessage("No results found"),
        "noTasksForDate":
            MessageLookupByLibrary.simpleMessage("No tasks for this date"),
        "noTasksYet": MessageLookupByLibrary.simpleMessage("No tasks yet"),
        "notCompleted": MessageLookupByLibrary.simpleMessage("Not Completed"),
        "noteActionComplete":
            MessageLookupByLibrary.simpleMessage("Mark as done"),
        "noteActionDelete": MessageLookupByLibrary.simpleMessage("Delete note"),
        "noteActionRefreshPreview":
            MessageLookupByLibrary.simpleMessage("Refresh preview"),
        "noteActionReopen":
            MessageLookupByLibrary.simpleMessage("Mark as not done"),
        "noteAttachmentAdd": MessageLookupByLibrary.simpleMessage("Add a file"),
        "noteAttachmentCount": m0,
        "noteAttachmentKindFile": MessageLookupByLibrary.simpleMessage("File"),
        "noteAttachmentKindPhoto":
            MessageLookupByLibrary.simpleMessage("Photo"),
        "noteAttachmentKindVideo":
            MessageLookupByLibrary.simpleMessage("Video"),
        "noteAttachmentRemove": m1,
        "noteAttachmentRetry":
            MessageLookupByLibrary.simpleMessage("Tap to try again"),
        "noteAttachmentSize": m2,
        "noteAttachmentUploading": m3,
        "noteAttachments": MessageLookupByLibrary.simpleMessage("Attachments"),
        "noteChecklistItems": MessageLookupByLibrary.simpleMessage("Items"),
        "noteChecklistItemsHint":
            MessageLookupByLibrary.simpleMessage("One item per line"),
        "noteChecklistProgress": m4,
        "noteDeleted": MessageLookupByLibrary.simpleMessage("Note deleted"),
        "noteDetails": MessageLookupByLibrary.simpleMessage("Note"),
        "noteDone": MessageLookupByLibrary.simpleMessage("Done"),
        "noteDue": m5,
        "noteDueDate": MessageLookupByLibrary.simpleMessage("Due date"),
        "noteFilterAll": MessageLookupByLibrary.simpleMessage("All"),
        "noteHappenedOn":
            MessageLookupByLibrary.simpleMessage("When it happened"),
        "noteIssueAttachmentTooLarge":
            MessageLookupByLibrary.simpleMessage("A file is too large"),
        "noteIssueChecklistEmpty":
            MessageLookupByLibrary.simpleMessage("Add at least one item"),
        "noteIssueEndNotAfterStart": MessageLookupByLibrary.simpleMessage(
            "The end must be after the start"),
        "noteIssueMemoryEmpty": MessageLookupByLibrary.simpleMessage(
            "Write something or add a file"),
        "noteIssueTooManyAttachments": m6,
        "noteIssueTooManyItems": m7,
        "noteIssueUrlInvalid": MessageLookupByLibrary.simpleMessage(
            "Enter a web address that starts with http:// or https://"),
        "noteKindChecklist": MessageLookupByLibrary.simpleMessage("Checklist"),
        "noteKindEvent": MessageLookupByLibrary.simpleMessage("Event"),
        "noteKindLink": MessageLookupByLibrary.simpleMessage("Link"),
        "noteKindMemory": MessageLookupByLibrary.simpleMessage("Memory"),
        "noteKindTask": MessageLookupByLibrary.simpleMessage("Task"),
        "noteLinkPreviewLoading":
            MessageLookupByLibrary.simpleMessage("Loading the preview"),
        "noteLocation": MessageLookupByLibrary.simpleMessage("Location"),
        "noteNoAttachments":
            MessageLookupByLibrary.simpleMessage("No attachments"),
        "noteNoPreview": MessageLookupByLibrary.simpleMessage("No preview yet"),
        "noteOpen": MessageLookupByLibrary.simpleMessage("Open"),
        "noteOverdue": MessageLookupByLibrary.simpleMessage("Overdue"),
        "noteSaved": MessageLookupByLibrary.simpleMessage("Note saved"),
        "noteText": MessageLookupByLibrary.simpleMessage("Notes"),
        "noteTextHint":
            MessageLookupByLibrary.simpleMessage("Anything else worth keeping"),
        "noteTime": MessageLookupByLibrary.simpleMessage("Time"),
        "noteTitle": MessageLookupByLibrary.simpleMessage("Title"),
        "noteTitleHint":
            MessageLookupByLibrary.simpleMessage("What is it about?"),
        "noteUrl": MessageLookupByLibrary.simpleMessage("Web address"),
        "noteUrlHint":
            MessageLookupByLibrary.simpleMessage("https://example.com"),
        "noteVideo": MessageLookupByLibrary.simpleMessage("Video"),
        "notebook": MessageLookupByLibrary.simpleMessage("Notebook"),
        "otpInvalid": MessageLookupByLibrary.simpleMessage(
            "Code is invalid or expired. Try again."),
        "otpResend": MessageLookupByLibrary.simpleMessage("Resend code"),
        "otpResendIn": m8,
        "otpSubtitle": m9,
        "otpTitle":
            MessageLookupByLibrary.simpleMessage("Enter verification code"),
        "password": MessageLookupByLibrary.simpleMessage("Password"),
        "personalInfo": MessageLookupByLibrary.simpleMessage("Personal info"),
        "phoneNumber": MessageLookupByLibrary.simpleMessage("Phone Number"),
        "preferences": MessageLookupByLibrary.simpleMessage("Preferences"),
        "privacyPolicy": MessageLookupByLibrary.simpleMessage("Privacy Policy"),
        "privacyPolicyComingSoon":
            MessageLookupByLibrary.simpleMessage("Privacy Policy coming soon!"),
        "profile": MessageLookupByLibrary.simpleMessage("Profile"),
        "recentSearches":
            MessageLookupByLibrary.simpleMessage("Recent searches"),
        "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
        "retry": MessageLookupByLibrary.simpleMessage("Retry"),
        "search": MessageLookupByLibrary.simpleMessage("Search"),
        "searchNotesHint": MessageLookupByLibrary.simpleMessage("Search notes"),
        "searchTasksHint": MessageLookupByLibrary.simpleMessage("Search tasks"),
        "selectDate": MessageLookupByLibrary.simpleMessage("Select a date"),
        "selectLanguage":
            MessageLookupByLibrary.simpleMessage("Select language"),
        "selectYourBirthday":
            MessageLookupByLibrary.simpleMessage("Select your birthday"),
        "signInWithCode":
            MessageLookupByLibrary.simpleMessage("Sign in with code"),
        "signUp": MessageLookupByLibrary.simpleMessage("Sign Up"),
        "startTime": MessageLookupByLibrary.simpleMessage("Start Time"),
        "startTypingToSearch": MessageLookupByLibrary.simpleMessage(
            "Start typing to search tasks"),
        "status": MessageLookupByLibrary.simpleMessage("Status"),
        "system": MessageLookupByLibrary.simpleMessage("System"),
        "taskCreatedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Task created successfully"),
        "taskDeleted": m10,
        "taskDeletedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Task deleted successfully"),
        "taskDescriptionHint":
            MessageLookupByLibrary.simpleMessage("Enter task description"),
        "taskDetails": MessageLookupByLibrary.simpleMessage("Task Details"),
        "taskTitle": MessageLookupByLibrary.simpleMessage("Title"),
        "taskTitleHint":
            MessageLookupByLibrary.simpleMessage("Enter task title"),
        "tasks": MessageLookupByLibrary.simpleMessage("Tasks"),
        "tasksCount": m11,
        "termsAndConditions":
            MessageLookupByLibrary.simpleMessage("Terms and Conditions"),
        "termsComingSoon": MessageLookupByLibrary.simpleMessage(
            "Terms and Conditions coming soon!"),
        "theme": MessageLookupByLibrary.simpleMessage("Theme"),
        "themeSwitchingComingSoon": MessageLookupByLibrary.simpleMessage(
            "Theme switching coming soon!"),
        "toContinue": MessageLookupByLibrary.simpleMessage("Continue"),
        "toLogin": MessageLookupByLibrary.simpleMessage("Log In"),
        "toLogout": MessageLookupByLibrary.simpleMessage("Log Out"),
        "toRegister": MessageLookupByLibrary.simpleMessage("Register"),
        "today": MessageLookupByLibrary.simpleMessage("Today"),
        "tomorrow": MessageLookupByLibrary.simpleMessage("Tomorrow"),
        "version": MessageLookupByLibrary.simpleMessage("Version"),
        "yearsOld": m12
      };
}
