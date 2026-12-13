import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter/core/teaching/ui/patterns/screen/patterns_screen.dart';
import 'package:starter/features/account/ui/profile/screen/profile_screen.dart';
import 'package:starter/features/account/ui/settings/screen/settings_screen.dart';
import 'package:starter/features/application/shell/screen/authenticated_wrapper.dart';
import 'package:starter/features/application/shell/screen/root_screen.dart';
import 'package:starter/features/auth/ui/login/screen/login_screen.dart';
import 'package:starter/features/auth/ui/otp/screen/otp_screen.dart';
import 'package:starter/features/auth/ui/register/screen/registration_screen.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/details/screen/note_details_screen.dart';
import 'package:starter/features/note/ui/editor/screen/note_editor_screen.dart';
import 'package:starter/features/note/ui/feed/screen/notes_feed_screen.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter/features/task/ui/calendar/screen/calendar_screen.dart';
import 'package:starter/features/task/ui/create/screen/task_create_screen.dart';
import 'package:starter/features/task/ui/details/screen/task_details_screen.dart';
import 'package:starter/features/task/ui/list/screen/tasks_list_screen.dart';
import 'package:starter/features/task/ui/search/screen/tasks_search_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.cupertino();

  @override
  final List<AutoRoute> routes = [
    AutoRoute(page: LoginRoute.page, initial: true),
    AutoRoute(page: RegistrationRoute.page, path: '/register'),
    AutoRoute(page: OtpRoute.page, path: '/otp'),
    // Root copy opens before sign-in; the AuthenticatedRouter copy lets a live example return to it.
    AutoRoute(page: PatternsRoute.page, path: '/patterns'),
    AutoRoute(
      page: AuthenticatedRouter.page,
      path: '/authenticated',
      children: [
        AutoRoute(
          page: RootRoute.page,
          initial: true,
          children: [
            AutoRoute(page: CalendarRoute.page, initial: true),
            AutoRoute(page: TasksListRoute.page, path: 'tasks'),
            AutoRoute(page: NotesFeedRoute.page, path: 'notebook'),
            AutoRoute(page: SettingsRoute.page, path: 'settings'),
            AutoRoute(page: ProfileRoute.page, path: 'profile'),
          ],
        ),
        AutoRoute(page: TaskCreateRoute.page, path: 'task/create'),
        AutoRoute(page: TaskDetailsRoute.page, path: 'task/:taskId'),
        AutoRoute(page: TasksSearchRoute.page, path: 'search'),
        AutoRoute(page: NoteDetailsRoute.page, path: 'note/details'),
        AutoRoute(page: NoteEditorRoute.page, path: 'note/create'),
        AutoRoute(page: PatternsRoute.page, path: 'patterns'),
      ],
    ),
  ];
}
