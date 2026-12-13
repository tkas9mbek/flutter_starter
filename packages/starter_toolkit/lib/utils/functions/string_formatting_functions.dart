/// Removes everything from [input] but letters (any script), digits and `_`.
String removeSpaceAndSymbols(String input) =>
    input.replaceAll(RegExp(r'[^\p{L}\p{N}_]', unicode: true), '');

/// Strips display formatting (spaces, parens, dashes) from a phone number.
String cleanPhoneNumber(String input) =>
    input.replaceAll(RegExp(r'[\s\(\)\-]'), '');
