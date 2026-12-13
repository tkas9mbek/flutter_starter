import 'package:starter_lints_fixtures/avoid_widget_functions/widget.dart';

// Good: vendored code under external/ is not linted.
class VendoredPicker extends Widget {
  const VendoredPicker();

  @override
  Widget build() => _column();

  Widget _column() => const SizedBox();
}
