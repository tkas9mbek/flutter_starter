// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AuthenticatedWrapper]
class AuthenticatedRouter extends PageRouteInfo<void> {
  const AuthenticatedRouter({List<PageRouteInfo>? children})
    : super(AuthenticatedRouter.name, initialChildren: children);

  static const String name = 'AuthenticatedRouter';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AuthenticatedWrapper();
    },
  );
}

/// generated route for
/// [CalendarScreen]
class CalendarRoute extends PageRouteInfo<void> {
  const CalendarRoute({List<PageRouteInfo>? children})
    : super(CalendarRoute.name, initialChildren: children);

  static const String name = 'CalendarRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CalendarScreen();
    },
  );
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginScreen();
    },
  );
}

/// generated route for
/// [NoteDetailsScreen]
class NoteDetailsRoute extends PageRouteInfo<NoteDetailsRouteArgs> {
  NoteDetailsRoute({
    required Note note,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         NoteDetailsRoute.name,
         args: NoteDetailsRouteArgs(note: note, key: key),
         initialChildren: children,
       );

  static const String name = 'NoteDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NoteDetailsRouteArgs>();
      return NoteDetailsScreen(note: args.note, key: args.key);
    },
  );
}

class NoteDetailsRouteArgs {
  const NoteDetailsRouteArgs({required this.note, this.key});

  final Note note;

  final Key? key;

  @override
  String toString() {
    return 'NoteDetailsRouteArgs{note: $note, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NoteDetailsRouteArgs) return false;
    return note == other.note && key == other.key;
  }

  @override
  int get hashCode => note.hashCode ^ key.hashCode;
}

/// generated route for
/// [NoteEditorScreen]
class NoteEditorRoute extends PageRouteInfo<NoteEditorRouteArgs> {
  NoteEditorRoute({
    required NoteKind kind,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         NoteEditorRoute.name,
         args: NoteEditorRouteArgs(kind: kind, key: key),
         initialChildren: children,
       );

  static const String name = 'NoteEditorRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NoteEditorRouteArgs>();
      return NoteEditorScreen(kind: args.kind, key: args.key);
    },
  );
}

class NoteEditorRouteArgs {
  const NoteEditorRouteArgs({required this.kind, this.key});

  final NoteKind kind;

  final Key? key;

  @override
  String toString() {
    return 'NoteEditorRouteArgs{kind: $kind, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NoteEditorRouteArgs) return false;
    return kind == other.kind && key == other.key;
  }

  @override
  int get hashCode => kind.hashCode ^ key.hashCode;
}

/// generated route for
/// [NotesFeedScreen]
class NotesFeedRoute extends PageRouteInfo<void> {
  const NotesFeedRoute({List<PageRouteInfo>? children})
    : super(NotesFeedRoute.name, initialChildren: children);

  static const String name = 'NotesFeedRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotesFeedScreen();
    },
  );
}

/// generated route for
/// [OtpScreen]
class OtpRoute extends PageRouteInfo<OtpRouteArgs> {
  OtpRoute({required String phone, Key? key, List<PageRouteInfo>? children})
    : super(
        OtpRoute.name,
        args: OtpRouteArgs(phone: phone, key: key),
        initialChildren: children,
      );

  static const String name = 'OtpRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OtpRouteArgs>();
      return OtpScreen(phone: args.phone, key: args.key);
    },
  );
}

class OtpRouteArgs {
  const OtpRouteArgs({required this.phone, this.key});

  final String phone;

  final Key? key;

  @override
  String toString() {
    return 'OtpRouteArgs{phone: $phone, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OtpRouteArgs) return false;
    return phone == other.phone && key == other.key;
  }

  @override
  int get hashCode => phone.hashCode ^ key.hashCode;
}

/// generated route for
/// [PatternsScreen]
class PatternsRoute extends PageRouteInfo<void> {
  const PatternsRoute({List<PageRouteInfo>? children})
    : super(PatternsRoute.name, initialChildren: children);

  static const String name = 'PatternsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PatternsScreen();
    },
  );
}

/// generated route for
/// [ProfileScreen]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfileScreen();
    },
  );
}

/// generated route for
/// [RegistrationScreen]
class RegistrationRoute extends PageRouteInfo<void> {
  const RegistrationRoute({List<PageRouteInfo>? children})
    : super(RegistrationRoute.name, initialChildren: children);

  static const String name = 'RegistrationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RegistrationScreen();
    },
  );
}

/// generated route for
/// [RootScreen]
class RootRoute extends PageRouteInfo<void> {
  const RootRoute({List<PageRouteInfo>? children})
    : super(RootRoute.name, initialChildren: children);

  static const String name = 'RootRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RootScreen();
    },
  );
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsScreen();
    },
  );
}

/// generated route for
/// [TaskCreateScreen]
class TaskCreateRoute extends PageRouteInfo<void> {
  const TaskCreateRoute({List<PageRouteInfo>? children})
    : super(TaskCreateRoute.name, initialChildren: children);

  static const String name = 'TaskCreateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TaskCreateScreen();
    },
  );
}

/// generated route for
/// [TaskDetailsScreen]
class TaskDetailsRoute extends PageRouteInfo<TaskDetailsRouteArgs> {
  TaskDetailsRoute({
    required Task task,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         TaskDetailsRoute.name,
         args: TaskDetailsRouteArgs(task: task, key: key),
         initialChildren: children,
       );

  static const String name = 'TaskDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TaskDetailsRouteArgs>();
      return TaskDetailsScreen(task: args.task, key: args.key);
    },
  );
}

class TaskDetailsRouteArgs {
  const TaskDetailsRouteArgs({required this.task, this.key});

  final Task task;

  final Key? key;

  @override
  String toString() {
    return 'TaskDetailsRouteArgs{task: $task, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TaskDetailsRouteArgs) return false;
    return task == other.task && key == other.key;
  }

  @override
  int get hashCode => task.hashCode ^ key.hashCode;
}

/// generated route for
/// [TasksListScreen]
class TasksListRoute extends PageRouteInfo<void> {
  const TasksListRoute({List<PageRouteInfo>? children})
    : super(TasksListRoute.name, initialChildren: children);

  static const String name = 'TasksListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TasksListScreen();
    },
  );
}

/// generated route for
/// [TasksSearchScreen]
class TasksSearchRoute extends PageRouteInfo<void> {
  const TasksSearchRoute({List<PageRouteInfo>? children})
    : super(TasksSearchRoute.name, initialChildren: children);

  static const String name = 'TasksSearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TasksSearchScreen();
    },
  );
}
