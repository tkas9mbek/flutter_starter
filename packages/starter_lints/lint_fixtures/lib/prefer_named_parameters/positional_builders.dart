// expect_lint: prefer_named_parameters
String joinFive(String a, String b, String c, String d, String e) =>
    '$a$b$c$d$e';

class PositionalBuilders {
  // expect_lint: prefer_named_parameters
  PositionalBuilders(this.a, this.b, this.c, this.d, [this.e = '']);

  final String a;
  final String b;
  final String c;
  final String d;
  final String e;

  // expect_lint: prefer_named_parameters
  String build(int a, int b, int c, int d, int e) => '$a$b$c$d$e';
}
