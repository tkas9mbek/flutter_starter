import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/configs/ui_consts.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/bottom/app_bottom_nav_bar.dart';
import 'package:starter_uikit/widgets/bottom/bottom_nav_item.dart';

@RoutePage()
class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final tabs = [
      (
        route: const CalendarRoute(),
        iconPath: UiSvgIcons.calendarDates,
        title: localizer.calendar,
      ),
      (
        route: const TasksListRoute(),
        iconPath: UiSvgIcons.checkMark,
        title: localizer.tasks,
      ),
      (
        route: const NotesFeedRoute(),
        iconPath: UiSvgIcons.documentGlyph,
        title: localizer.notebook,
      ),
      (
        route: const ProfileRoute(),
        iconPath: UiSvgIcons.personProfile,
        title: localizer.profile,
      ),
    ];

    return AutoTabsScaffold(
      routes: [
        for (final tab in tabs) ...[tab.route],
      ],
      bottomNavigationBuilder: (context, tabsRouter) => AppBottomNavBar(
        children: [
          for (final (index, tab) in tabs.indexed) ...[
            BottomNavItem(
              iconPath: tab.iconPath,
              package: UiConsts.package,
              title: tab.title,
              isActive: tabsRouter.activeIndex == index,
              onTap: () => tabsRouter.setActiveIndex(index),
            ),
          ],
        ],
      ),
    );
  }
}
