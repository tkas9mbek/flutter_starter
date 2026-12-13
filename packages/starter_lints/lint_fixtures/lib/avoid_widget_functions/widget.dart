// Stand-ins for the Flutter widget classes.
abstract class Widget {
  const Widget();

  Widget build();
}

class SizedBox extends Widget {
  const SizedBox();

  @override
  Widget build() => this;
}

abstract class BuildContext {}
