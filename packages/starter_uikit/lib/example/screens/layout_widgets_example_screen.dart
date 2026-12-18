import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';
import 'package:starter_toolkit/utils/bloc/refreshable_bloc.dart';
import 'package:starter_uikit/configs/ui_consts.dart';
import 'package:starter_uikit/example/widgets/example_section.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/bottom/bottom_nav_bar.dart';
import 'package:starter_uikit/widgets/bottom/bottom_nav_item.dart';
import 'package:starter_uikit/widgets/button/app_outlined_button.dart';
import 'package:starter_uikit/widgets/form/controller_text_field.dart';
import 'package:starter_uikit/widgets/misc/bordered_card.dart';
import 'package:starter_uikit/widgets/misc/grouped_row.dart';
import 'package:starter_uikit/widgets/misc/input_accessory_view_wrapper.dart';
import 'package:starter_uikit/widgets/misc/unfocus_area.dart';
import 'package:starter_uikit/widgets/screen/multi_bloc_refresh_indicator.dart';
import 'package:starter_uikit/widgets/screen/paginated_list_view.dart';
import 'package:starter_uikit/widgets/screen/stack_animated_switcher.dart';
import 'package:starter_uikit/widgets/size/fill_remaining_scroll_view.dart';
import 'package:starter_uikit/widgets/size/safe_vertical_box.dart';
import 'package:starter_uikit/widgets/status/custom_circular_progress_indicator.dart';

/// **INTERNAL USE ONLY**: This screen is for UIKit testing and demonstration.
@visibleForTesting
@RoutePage()
class LayoutWidgetsExampleScreen extends StatelessWidget {
  const LayoutWidgetsExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TitleAppBar(title: UikitLocalizer.of(context).layoutWidgets),
      body: UnfocusArea(
        child: InputAccessoryViewWrapper(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              ExampleSection(
                title: 'BottomNavBar · BottomNavItem',
                children: [_NavBarDemo()],
              ),
              ExampleSection(
                title: 'StackAnimatedSwitcher',
                children: [_SwitcherDemo()],
              ),
              ExampleSection(
                title: 'MultiBlocRefreshIndicator · FillRemainingScrollView',
                children: [_RefreshDemo()],
              ),
              ExampleSection(
                title: 'SliverPaginatedListView',
                children: [_SliverListDemo()],
              ),
              ExampleSection(
                title: 'SafeVerticalBox',
                children: [
                  BorderedCard(
                    child: Column(
                      children: [
                        SafeVerticalBox(height: 8, top: true),
                        Text('Top: at least the status-bar inset'),
                        SafeVerticalBox(height: 8, bottom: true),
                      ],
                    ),
                  ),
                ],
              ),
              ExampleSection(
                title: 'UnfocusArea · InputAccessoryViewWrapper',
                children: [_KeyboardDemo()],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarDemo extends StatefulWidget {
  const _NavBarDemo();

  @override
  State<_NavBarDemo> createState() => _NavBarDemoState();
}

class _NavBarDemoState extends State<_NavBarDemo> {
  static const _destinations = [
    (UiSvgIcons.inboxTray, 'Home'),
    (UiSvgIcons.searchGlyph, 'Search'),
    (UiSvgIcons.personProfile, 'Profile'),
  ];

  int _active = 0;

  @override
  Widget build(BuildContext context) {
    return BorderedCard(
      child: BottomNavBar(
        children: [
          for (final (index, (icon, title)) in _destinations.indexed) ...[
            BottomNavItem(
              iconPath: icon,
              package: UiConsts.package,
              title: title,
              isActive: index == _active,
              onTap: () => setState(() => _active = index),
            ),
          ],
        ],
      ),
    );
  }
}

class _SwitcherDemo extends StatefulWidget {
  const _SwitcherDemo();

  @override
  State<_SwitcherDemo> createState() => _SwitcherDemoState();
}

class _SwitcherDemoState extends State<_SwitcherDemo> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 48,
          child: StackAnimatedSwitcher(
            child: _loading
                ? const CustomCircularProgressIndicator.adaptive()
                : const Center(child: Text('Loaded content')),
          ),
        ),
        const SizedBox(height: 8),
        AppOutlinedButton.small(
          context: context,
          text: _loading ? 'Show content' : 'Show loading',
          onPressed: () => setState(() => _loading = !_loading),
        ),
      ],
    );
  }
}

class _DemoRefreshSource with RefreshableBloc {}

class _RefreshDemo extends StatefulWidget {
  const _RefreshDemo();

  @override
  State<_RefreshDemo> createState() => _RefreshDemoState();
}

class _RefreshDemoState extends State<_RefreshDemo> {
  final _source = _DemoRefreshSource();
  int _refreshes = 0;

  @override
  void dispose() {
    _source.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    _source.refreshing = false;
    if (mounted) {
      setState(() => _refreshes++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BorderedCard(
      child: SizedBox(
        height: 120,
        child: MultiBlocRefreshIndicator(
          blocs: [_source],
          onRefresh: _refresh,
          child: FillRemainingScrollView(
            child: Center(
              child: Text('Pull down to refresh · refreshed $_refreshes×'),
            ),
          ),
        ),
      ),
    );
  }
}

class _SliverListDemo extends StatelessWidget {
  const _SliverListDemo();

  static const _data = PaginatedData<int>(
    page: 1,
    pagesCount: 1,
    items: [1, 2, 3],
    itemsCount: 3,
    perPage: 3,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: CustomScrollView(
        slivers: [
          SliverPaginatedListView<int>(
            data: _data,
            status: BlocLoadState.loaded,
            onLoadMore: () {},
            itemBuilder: (context, item, index) =>
                GroupedRow(title: 'Sliver row $item'),
          ),
        ],
      ),
    );
  }
}

class _KeyboardDemo extends StatefulWidget {
  const _KeyboardDemo();

  @override
  State<_KeyboardDemo> createState() => _KeyboardDemoState();
}

class _KeyboardDemoState extends State<_KeyboardDemo> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ControllerTextField(controller: _controller, hint: 'Type here'),
        const SizedBox(height: 8),
        Text(
          'Tap outside to close the keyboard; iOS adds a Done bar.',
          style: textStyles.regularBody13.copyWith(color: theme.textSecondary),
        ),
      ],
    );
  }
}
