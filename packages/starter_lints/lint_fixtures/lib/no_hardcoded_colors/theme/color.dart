// Stand-ins for the Flutter and uikit color classes; the theme folder may build colors.
class Color {
  const Color(this.value);

  final int value;
}

class Colors {
  static const red = Color(0xFFFF0000);
}

class CupertinoColors {
  static const systemBlue = Color(0xFF007AFF);
}

class AppColors {
  static const transparent = Color(0x00000000);
  static const blue500 = Color(0xFF0066CC);
}
