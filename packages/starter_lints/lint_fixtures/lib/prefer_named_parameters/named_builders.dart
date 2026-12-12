// Good: four positional parameters, named parameters, and an @override that the supertype dictates.
String joinFour(String a, String b, String c, String d) => '$a$b$c$d';

String joinNamed(
  String a, {
  required String b,
  required String c,
  required String d,
  required String e,
}) => '$a$b$c$d$e';

abstract class FiveWay {
  // expect_lint: prefer_named_parameters
  String combine(int a, int b, int c, int d, int e);
}

class NamedBuilders implements FiveWay {
  @override
  String combine(int a, int b, int c, int d, int e) => '$a$b$c$d$e';
}
