class MenuItems {
  const MenuItems();

  List<int> build({required bool a, required bool b}) => [
    if (a) ...[1] else if (b) ...[2] else ...[3],
    // expect_lint: always_spread_in_collections
    if (a) ...[1] else if (b) 2,
  ];

  Set<int> ids({required bool a}) => {
    // expect_lint: always_spread_in_collections
    if (a) 1,
    if (a) ...{2},
  };

  // Good: a map comprehension.
  Map<String, int> lengths(List<String> words) => {
    for (final word in words) word: word.length,
  };
}
