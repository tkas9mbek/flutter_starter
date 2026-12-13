// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class Localizer {
  Localizer();

  static Localizer? _current;

  static Localizer get current {
    assert(_current != null,
        'No instance of Localizer was loaded. Try to initialize the Localizer delegate before accessing Localizer.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<Localizer> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = Localizer();
      Localizer._current = instance;

      return instance;
    });
  }

  static Localizer of(BuildContext context) {
    final instance = Localizer.maybeOf(context);
    assert(instance != null,
        'No instance of Localizer present in the widget tree. Did you add Localizer.delegate in localizationsDelegates?');
    return instance!;
  }

  static Localizer? maybeOf(BuildContext context) {
    return Localizations.of<Localizer>(context, Localizer);
  }

  /// `Login`
  String get login {
    return Intl.message(
      'Login',
      name: 'login',
      desc: '',
      args: [],
    );
  }

  /// `Sign Up`
  String get signUp {
    return Intl.message(
      'Sign Up',
      name: 'signUp',
      desc: '',
      args: [],
    );
  }

  /// `Phone Number`
  String get phoneNumber {
    return Intl.message(
      'Phone Number',
      name: 'phoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Enter phone number`
  String get enterPhoneNumber {
    return Intl.message(
      'Enter phone number',
      name: 'enterPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message(
      'Password',
      name: 'password',
      desc: '',
      args: [],
    );
  }

  /// `Enter password`
  String get enterPassword {
    return Intl.message(
      'Enter password',
      name: 'enterPassword',
      desc: '',
      args: [],
    );
  }

  /// `Log In`
  String get toLogin {
    return Intl.message(
      'Log In',
      name: 'toLogin',
      desc: '',
      args: [],
    );
  }

  /// `Register`
  String get toRegister {
    return Intl.message(
      'Register',
      name: 'toRegister',
      desc: '',
      args: [],
    );
  }

  /// `Log Out`
  String get toLogout {
    return Intl.message(
      'Log Out',
      name: 'toLogout',
      desc: '',
      args: [],
    );
  }

  /// `Calendar`
  String get calendar {
    return Intl.message(
      'Calendar',
      name: 'calendar',
      desc: '',
      args: [],
    );
  }

  /// `Don't have an account?`
  String get haveNoAccount {
    return Intl.message(
      'Don\'t have an account?',
      name: 'haveNoAccount',
      desc: '',
      args: [],
    );
  }

  /// `Already have an account?`
  String get haveAccount {
    return Intl.message(
      'Already have an account?',
      name: 'haveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Tasks`
  String get tasks {
    return Intl.message(
      'Tasks',
      name: 'tasks',
      desc: '',
      args: [],
    );
  }

  /// `No tasks yet`
  String get noTasksYet {
    return Intl.message(
      'No tasks yet',
      name: 'noTasksYet',
      desc: '',
      args: [],
    );
  }

  /// `{title} deleted`
  String taskDeleted(Object title) {
    return Intl.message(
      '$title deleted',
      name: 'taskDeleted',
      desc: '',
      args: [title],
    );
  }

  /// `{count, plural, one{{count} task} other{{count} tasks}}`
  String tasksCount(int count) {
    return Intl.plural(
      count,
      one: '$count task',
      other: '$count tasks',
      name: 'tasksCount',
      desc: '',
      args: [count],
    );
  }

  /// `Select a date`
  String get selectDate {
    return Intl.message(
      'Select a date',
      name: 'selectDate',
      desc: '',
      args: [],
    );
  }

  /// `No tasks for this date`
  String get noTasksForDate {
    return Intl.message(
      'No tasks for this date',
      name: 'noTasksForDate',
      desc: '',
      args: [],
    );
  }

  /// `Today`
  String get today {
    return Intl.message(
      'Today',
      name: 'today',
      desc: '',
      args: [],
    );
  }

  /// `Tomorrow`
  String get tomorrow {
    return Intl.message(
      'Tomorrow',
      name: 'tomorrow',
      desc: '',
      args: [],
    );
  }

  /// `Preferences`
  String get preferences {
    return Intl.message(
      'Preferences',
      name: 'preferences',
      desc: '',
      args: [],
    );
  }

  /// `Theme`
  String get theme {
    return Intl.message(
      'Theme',
      name: 'theme',
      desc: '',
      args: [],
    );
  }

  /// `Light`
  String get light {
    return Intl.message(
      'Light',
      name: 'light',
      desc: '',
      args: [],
    );
  }

  /// `Dark`
  String get dark {
    return Intl.message(
      'Dark',
      name: 'dark',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get system {
    return Intl.message(
      'System',
      name: 'system',
      desc: '',
      args: [],
    );
  }

  /// `Theme switching coming soon!`
  String get themeSwitchingComingSoon {
    return Intl.message(
      'Theme switching coming soon!',
      name: 'themeSwitchingComingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get language {
    return Intl.message(
      'Language',
      name: 'language',
      desc: '',
      args: [],
    );
  }

  /// `Select language`
  String get selectLanguage {
    return Intl.message(
      'Select language',
      name: 'selectLanguage',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get about {
    return Intl.message(
      'About',
      name: 'about',
      desc: '',
      args: [],
    );
  }

  /// `Version`
  String get version {
    return Intl.message(
      'Version',
      name: 'version',
      desc: '',
      args: [],
    );
  }

  /// `Terms and Conditions`
  String get termsAndConditions {
    return Intl.message(
      'Terms and Conditions',
      name: 'termsAndConditions',
      desc: '',
      args: [],
    );
  }

  /// `Terms and Conditions coming soon!`
  String get termsComingSoon {
    return Intl.message(
      'Terms and Conditions coming soon!',
      name: 'termsComingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacyPolicy {
    return Intl.message(
      'Privacy Policy',
      name: 'privacyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy coming soon!`
  String get privacyPolicyComingSoon {
    return Intl.message(
      'Privacy Policy coming soon!',
      name: 'privacyPolicyComingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get profile {
    return Intl.message(
      'Profile',
      name: 'profile',
      desc: '',
      args: [],
    );
  }

  /// `Personal info`
  String get personalInfo {
    return Intl.message(
      'Personal info',
      name: 'personalInfo',
      desc: '',
      args: [],
    );
  }

  /// `Birthday`
  String get birthday {
    return Intl.message(
      'Birthday',
      name: 'birthday',
      desc: '',
      args: [],
    );
  }

  /// `Age`
  String get age {
    return Intl.message(
      'Age',
      name: 'age',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{{count} year old} other{{count} years old}}`
  String yearsOld(int count) {
    return Intl.plural(
      count,
      one: '$count year old',
      other: '$count years old',
      name: 'yearsOld',
      desc: '',
      args: [count],
    );
  }

  /// `Failed to load profile`
  String get failedToLoadProfile {
    return Intl.message(
      'Failed to load profile',
      name: 'failedToLoadProfile',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message(
      'Retry',
      name: 'retry',
      desc: '',
      args: [],
    );
  }

  /// `Logging out...`
  String get loggingOut {
    return Intl.message(
      'Logging out...',
      name: 'loggingOut',
      desc: '',
      args: [],
    );
  }

  /// `Refresh`
  String get refresh {
    return Intl.message(
      'Refresh',
      name: 'refresh',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get name {
    return Intl.message(
      'Name',
      name: 'name',
      desc: '',
      args: [],
    );
  }

  /// `Enter your name`
  String get enterYourName {
    return Intl.message(
      'Enter your name',
      name: 'enterYourName',
      desc: '',
      args: [],
    );
  }

  /// `Select your birthday`
  String get selectYourBirthday {
    return Intl.message(
      'Select your birthday',
      name: 'selectYourBirthday',
      desc: '',
      args: [],
    );
  }

  /// `Birthday is required`
  String get birthdayIsRequired {
    return Intl.message(
      'Birthday is required',
      name: 'birthdayIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Task Details`
  String get taskDetails {
    return Intl.message(
      'Task Details',
      name: 'taskDetails',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get delete {
    return Intl.message(
      'Delete',
      name: 'delete',
      desc: '',
      args: [],
    );
  }

  /// `Delete Task`
  String get deleteTask {
    return Intl.message(
      'Delete Task',
      name: 'deleteTask',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this task?`
  String get deleteTaskConfirmation {
    return Intl.message(
      'Are you sure you want to delete this task?',
      name: 'deleteTaskConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message(
      'Cancel',
      name: 'cancel',
      desc: '',
      args: [],
    );
  }

  /// `Task deleted successfully`
  String get taskDeletedSuccessfully {
    return Intl.message(
      'Task deleted successfully',
      name: 'taskDeletedSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load task details`
  String get failedToLoadTaskDetails {
    return Intl.message(
      'Failed to load task details',
      name: 'failedToLoadTaskDetails',
      desc: '',
      args: [],
    );
  }

  /// `Start Time`
  String get startTime {
    return Intl.message(
      'Start Time',
      name: 'startTime',
      desc: '',
      args: [],
    );
  }

  /// `End Time`
  String get endTime {
    return Intl.message(
      'End Time',
      name: 'endTime',
      desc: '',
      args: [],
    );
  }

  /// `Description`
  String get description {
    return Intl.message(
      'Description',
      name: 'description',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get completed {
    return Intl.message(
      'Completed',
      name: 'completed',
      desc: '',
      args: [],
    );
  }

  /// `Not Completed`
  String get notCompleted {
    return Intl.message(
      'Not Completed',
      name: 'notCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get status {
    return Intl.message(
      'Status',
      name: 'status',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get toContinue {
    return Intl.message(
      'Continue',
      name: 'toContinue',
      desc: '',
      args: [],
    );
  }

  /// `Enter verification code`
  String get otpTitle {
    return Intl.message(
      'Enter verification code',
      name: 'otpTitle',
      desc: '',
      args: [],
    );
  }

  /// `We sent the code to: {destination}`
  String otpSubtitle(String destination) {
    return Intl.message(
      'We sent the code to: $destination',
      name: 'otpSubtitle',
      desc: '',
      args: [destination],
    );
  }

  /// `Resend code`
  String get otpResend {
    return Intl.message(
      'Resend code',
      name: 'otpResend',
      desc: '',
      args: [],
    );
  }

  /// `Resend code in {seconds} sec`
  String otpResendIn(int seconds) {
    return Intl.message(
      'Resend code in $seconds sec',
      name: 'otpResendIn',
      desc: '',
      args: [seconds],
    );
  }

  /// `Code is invalid or expired. Try again.`
  String get otpInvalid {
    return Intl.message(
      'Code is invalid or expired. Try again.',
      name: 'otpInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get search {
    return Intl.message(
      'Search',
      name: 'search',
      desc: '',
      args: [],
    );
  }

  /// `Search tasks`
  String get searchTasksHint {
    return Intl.message(
      'Search tasks',
      name: 'searchTasksHint',
      desc: '',
      args: [],
    );
  }

  /// `Recent searches`
  String get recentSearches {
    return Intl.message(
      'Recent searches',
      name: 'recentSearches',
      desc: '',
      args: [],
    );
  }

  /// `Clear all`
  String get clearAll {
    return Intl.message(
      'Clear all',
      name: 'clearAll',
      desc: '',
      args: [],
    );
  }

  /// `No results found`
  String get noResultsFound {
    return Intl.message(
      'No results found',
      name: 'noResultsFound',
      desc: '',
      args: [],
    );
  }

  /// `Start typing to search tasks`
  String get startTypingToSearch {
    return Intl.message(
      'Start typing to search tasks',
      name: 'startTypingToSearch',
      desc: '',
      args: [],
    );
  }

  /// `Create Task`
  String get createTask {
    return Intl.message(
      'Create Task',
      name: 'createTask',
      desc: '',
      args: [],
    );
  }

  /// `Title`
  String get taskTitle {
    return Intl.message(
      'Title',
      name: 'taskTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter task title`
  String get taskTitleHint {
    return Intl.message(
      'Enter task title',
      name: 'taskTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter task description`
  String get taskDescriptionHint {
    return Intl.message(
      'Enter task description',
      name: 'taskDescriptionHint',
      desc: '',
      args: [],
    );
  }

  /// `Date`
  String get date {
    return Intl.message(
      'Date',
      name: 'date',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message(
      'Create',
      name: 'create',
      desc: '',
      args: [],
    );
  }

  /// `Task created successfully`
  String get taskCreatedSuccessfully {
    return Intl.message(
      'Task created successfully',
      name: 'taskCreatedSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message(
      'Confirm',
      name: 'confirm',
      desc: '',
      args: [],
    );
  }

  /// `Sign in with code`
  String get signInWithCode {
    return Intl.message(
      'Sign in with code',
      name: 'signInWithCode',
      desc: '',
      args: [],
    );
  }

  /// `End time must be after start time`
  String get endTimeMustBeAfterStart {
    return Intl.message(
      'End time must be after start time',
      name: 'endTimeMustBeAfterStart',
      desc: '',
      args: [],
    );
  }

  /// `No internet connection`
  String get connectivityOffline {
    return Intl.message(
      'No internet connection',
      name: 'connectivityOffline',
      desc: '',
      args: [],
    );
  }

  /// `Back online`
  String get connectivityRestored {
    return Intl.message(
      'Back online',
      name: 'connectivityRestored',
      desc: '',
      args: [],
    );
  }

  /// `Notebook`
  String get notebook {
    return Intl.message(
      'Notebook',
      name: 'notebook',
      desc: '',
      args: [],
    );
  }

  /// `Search notes`
  String get searchNotesHint {
    return Intl.message(
      'Search notes',
      name: 'searchNotesHint',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get noteFilterAll {
    return Intl.message(
      'All',
      name: 'noteFilterAll',
      desc: '',
      args: [],
    );
  }

  /// `Task`
  String get noteKindTask {
    return Intl.message(
      'Task',
      name: 'noteKindTask',
      desc: '',
      args: [],
    );
  }

  /// `Event`
  String get noteKindEvent {
    return Intl.message(
      'Event',
      name: 'noteKindEvent',
      desc: '',
      args: [],
    );
  }

  /// `Memory`
  String get noteKindMemory {
    return Intl.message(
      'Memory',
      name: 'noteKindMemory',
      desc: '',
      args: [],
    );
  }

  /// `Checklist`
  String get noteKindChecklist {
    return Intl.message(
      'Checklist',
      name: 'noteKindChecklist',
      desc: '',
      args: [],
    );
  }

  /// `Link`
  String get noteKindLink {
    return Intl.message(
      'Link',
      name: 'noteKindLink',
      desc: '',
      args: [],
    );
  }

  /// `No notes yet`
  String get noNotesYet {
    return Intl.message(
      'No notes yet',
      name: 'noNotesYet',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get noteDone {
    return Intl.message(
      'Done',
      name: 'noteDone',
      desc: '',
      args: [],
    );
  }

  /// `Overdue`
  String get noteOverdue {
    return Intl.message(
      'Overdue',
      name: 'noteOverdue',
      desc: '',
      args: [],
    );
  }

  /// `Due {date}`
  String noteDue(String date) {
    return Intl.message(
      'Due $date',
      name: 'noteDue',
      desc: '',
      args: [date],
    );
  }

  /// `Video`
  String get noteVideo {
    return Intl.message(
      'Video',
      name: 'noteVideo',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{{count} file} other{{count} files}}`
  String noteAttachmentCount(int count) {
    return Intl.plural(
      count,
      one: '$count file',
      other: '$count files',
      name: 'noteAttachmentCount',
      desc: '',
      args: [count],
    );
  }

  /// `{done} of {total}`
  String noteChecklistProgress(int done, int total) {
    return Intl.message(
      '$done of $total',
      name: 'noteChecklistProgress',
      desc: '',
      args: [done, total],
    );
  }

  /// `New note`
  String get newNote {
    return Intl.message(
      'New note',
      name: 'newNote',
      desc: '',
      args: [],
    );
  }

  /// `New task`
  String get newNoteTask {
    return Intl.message(
      'New task',
      name: 'newNoteTask',
      desc: '',
      args: [],
    );
  }

  /// `New event`
  String get newNoteEvent {
    return Intl.message(
      'New event',
      name: 'newNoteEvent',
      desc: '',
      args: [],
    );
  }

  /// `New memory`
  String get newNoteMemory {
    return Intl.message(
      'New memory',
      name: 'newNoteMemory',
      desc: '',
      args: [],
    );
  }

  /// `New checklist`
  String get newNoteChecklist {
    return Intl.message(
      'New checklist',
      name: 'newNoteChecklist',
      desc: '',
      args: [],
    );
  }

  /// `New link`
  String get newNoteLink {
    return Intl.message(
      'New link',
      name: 'newNoteLink',
      desc: '',
      args: [],
    );
  }

  /// `Title`
  String get noteTitle {
    return Intl.message(
      'Title',
      name: 'noteTitle',
      desc: '',
      args: [],
    );
  }

  /// `What is it about?`
  String get noteTitleHint {
    return Intl.message(
      'What is it about?',
      name: 'noteTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Notes`
  String get noteText {
    return Intl.message(
      'Notes',
      name: 'noteText',
      desc: '',
      args: [],
    );
  }

  /// `Anything else worth keeping`
  String get noteTextHint {
    return Intl.message(
      'Anything else worth keeping',
      name: 'noteTextHint',
      desc: '',
      args: [],
    );
  }

  /// `Due date`
  String get noteDueDate {
    return Intl.message(
      'Due date',
      name: 'noteDueDate',
      desc: '',
      args: [],
    );
  }

  /// `Location`
  String get noteLocation {
    return Intl.message(
      'Location',
      name: 'noteLocation',
      desc: '',
      args: [],
    );
  }

  /// `When it happened`
  String get noteHappenedOn {
    return Intl.message(
      'When it happened',
      name: 'noteHappenedOn',
      desc: '',
      args: [],
    );
  }

  /// `Items`
  String get noteChecklistItems {
    return Intl.message(
      'Items',
      name: 'noteChecklistItems',
      desc: '',
      args: [],
    );
  }

  /// `One item per line`
  String get noteChecklistItemsHint {
    return Intl.message(
      'One item per line',
      name: 'noteChecklistItemsHint',
      desc: '',
      args: [],
    );
  }

  /// `Web address`
  String get noteUrl {
    return Intl.message(
      'Web address',
      name: 'noteUrl',
      desc: '',
      args: [],
    );
  }

  /// `https://example.com`
  String get noteUrlHint {
    return Intl.message(
      'https://example.com',
      name: 'noteUrlHint',
      desc: '',
      args: [],
    );
  }

  /// `Note saved`
  String get noteSaved {
    return Intl.message(
      'Note saved',
      name: 'noteSaved',
      desc: '',
      args: [],
    );
  }

  /// `Loading the preview`
  String get noteLinkPreviewLoading {
    return Intl.message(
      'Loading the preview',
      name: 'noteLinkPreviewLoading',
      desc: '',
      args: [],
    );
  }

  /// `The end must be after the start`
  String get noteIssueEndNotAfterStart {
    return Intl.message(
      'The end must be after the start',
      name: 'noteIssueEndNotAfterStart',
      desc: '',
      args: [],
    );
  }

  /// `Write something or add a file`
  String get noteIssueMemoryEmpty {
    return Intl.message(
      'Write something or add a file',
      name: 'noteIssueMemoryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `{max, plural, one{No more than {max} file} other{No more than {max} files}}`
  String noteIssueTooManyAttachments(int max) {
    return Intl.plural(
      max,
      one: 'No more than $max file',
      other: 'No more than $max files',
      name: 'noteIssueTooManyAttachments',
      desc: '',
      args: [max],
    );
  }

  /// `A file is too large`
  String get noteIssueAttachmentTooLarge {
    return Intl.message(
      'A file is too large',
      name: 'noteIssueAttachmentTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one item`
  String get noteIssueChecklistEmpty {
    return Intl.message(
      'Add at least one item',
      name: 'noteIssueChecklistEmpty',
      desc: '',
      args: [],
    );
  }

  /// `{max, plural, one{No more than {max} item} other{No more than {max} items}}`
  String noteIssueTooManyItems(int max) {
    return Intl.plural(
      max,
      one: 'No more than $max item',
      other: 'No more than $max items',
      name: 'noteIssueTooManyItems',
      desc: '',
      args: [max],
    );
  }

  /// `Enter a web address that starts with http:// or https://`
  String get noteIssueUrlInvalid {
    return Intl.message(
      'Enter a web address that starts with http:// or https://',
      name: 'noteIssueUrlInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Note`
  String get noteDetails {
    return Intl.message(
      'Note',
      name: 'noteDetails',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get noteOpen {
    return Intl.message(
      'Open',
      name: 'noteOpen',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get noteTime {
    return Intl.message(
      'Time',
      name: 'noteTime',
      desc: '',
      args: [],
    );
  }

  /// `No attachments`
  String get noteNoAttachments {
    return Intl.message(
      'No attachments',
      name: 'noteNoAttachments',
      desc: '',
      args: [],
    );
  }

  /// `No preview yet`
  String get noteNoPreview {
    return Intl.message(
      'No preview yet',
      name: 'noteNoPreview',
      desc: '',
      args: [],
    );
  }

  /// `Mark as done`
  String get noteActionComplete {
    return Intl.message(
      'Mark as done',
      name: 'noteActionComplete',
      desc: '',
      args: [],
    );
  }

  /// `Mark as not done`
  String get noteActionReopen {
    return Intl.message(
      'Mark as not done',
      name: 'noteActionReopen',
      desc: '',
      args: [],
    );
  }

  /// `Refresh preview`
  String get noteActionRefreshPreview {
    return Intl.message(
      'Refresh preview',
      name: 'noteActionRefreshPreview',
      desc: '',
      args: [],
    );
  }

  /// `Delete note`
  String get noteActionDelete {
    return Intl.message(
      'Delete note',
      name: 'noteActionDelete',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this note?`
  String get deleteNoteConfirmation {
    return Intl.message(
      'Are you sure you want to delete this note?',
      name: 'deleteNoteConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Note deleted`
  String get noteDeleted {
    return Intl.message(
      'Note deleted',
      name: 'noteDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Attachments`
  String get noteAttachments {
    return Intl.message(
      'Attachments',
      name: 'noteAttachments',
      desc: '',
      args: [],
    );
  }

  /// `Add a file`
  String get noteAttachmentAdd {
    return Intl.message(
      'Add a file',
      name: 'noteAttachmentAdd',
      desc: '',
      args: [],
    );
  }

  /// `Photo`
  String get noteAttachmentKindPhoto {
    return Intl.message(
      'Photo',
      name: 'noteAttachmentKindPhoto',
      desc: '',
      args: [],
    );
  }

  /// `Video`
  String get noteAttachmentKindVideo {
    return Intl.message(
      'Video',
      name: 'noteAttachmentKindVideo',
      desc: '',
      args: [],
    );
  }

  /// `File`
  String get noteAttachmentKindFile {
    return Intl.message(
      'File',
      name: 'noteAttachmentKindFile',
      desc: '',
      args: [],
    );
  }

  /// `{size} MB`
  String noteAttachmentSize(String size) {
    return Intl.message(
      '$size MB',
      name: 'noteAttachmentSize',
      desc: '',
      args: [size],
    );
  }

  /// `Uploading, {percent}%`
  String noteAttachmentUploading(int percent) {
    return Intl.message(
      'Uploading, $percent%',
      name: 'noteAttachmentUploading',
      desc: '',
      args: [percent],
    );
  }

  /// `Tap to try again`
  String get noteAttachmentRetry {
    return Intl.message(
      'Tap to try again',
      name: 'noteAttachmentRetry',
      desc: '',
      args: [],
    );
  }

  /// `Remove {name}`
  String noteAttachmentRemove(String name) {
    return Intl.message(
      'Remove $name',
      name: 'noteAttachmentRemove',
      desc: '',
      args: [name],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<Localizer> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ru'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<Localizer> load(Locale locale) => Localizer.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
