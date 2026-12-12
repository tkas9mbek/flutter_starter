import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/router/app_router.dart';

AutoRoute _child(List<AutoRoute>? routes, String name) =>
    routes!.singleWhere((route) => route.name == name);

void main() => test(
  'every bottom tab, Notebook included, is a child of RootRoute',
  () {
    final authenticated = _child(AppRouter().routes, AuthenticatedRouter.name);
    final tabs = _child(authenticated.children, RootRoute.name).children!;

    expect(
      tabs.map((route) => route.name),
      unorderedEquals([
        CalendarRoute.name,
        TasksListRoute.name,
        NotesFeedRoute.name,
        SettingsRoute.name,
        ProfileRoute.name,
      ]),
    );
    expect(_child(tabs, NotesFeedRoute.name).path, 'notebook');
  },
);
