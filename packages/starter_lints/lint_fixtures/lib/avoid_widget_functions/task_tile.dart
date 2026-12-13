import 'package:starter_lints_fixtures/avoid_widget_functions/widget.dart';

class TaskTile extends Widget {
  const TaskTile();

  // Good: an override is the widget's own build.
  @override
  Widget build() => _header();

  // expect_lint: avoid_widget_functions
  Widget _header() => const SizedBox();

  // expect_lint: avoid_widget_functions
  Widget? _buildBadge() => null;

  // expect_lint: avoid_widget_functions
  List<Widget> _buildRows() => const [];

  // expect_lint: avoid_widget_functions
  _buildFooter() => const SizedBox();

  // Good: a private helper that returns a non-widget value.
  int _count() => 0;

  // Good: a public method is not a private builder.
  Widget wrap() => this;

  void layout() {
    // expect_lint: avoid_widget_functions
    Widget row() => const SizedBox();

    // Good: a builder callback is handed to a builder parameter.
    Widget itemAt(BuildContext context, int index) => const SizedBox();

    row();
    itemAt;
    _count();
  }
}

// Good: a private top-level builder tear-off.
Widget _backIcon(BuildContext context) => const SizedBox();

// expect_lint: avoid_widget_functions
Widget _buildLegacy(BuildContext context) => const SizedBox();

final icons = [_backIcon, _buildLegacy];
