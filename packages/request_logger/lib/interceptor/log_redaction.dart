import 'package:request_logger/interceptor/log_value_masker.dart';

/// Which headers, fields and text fragments the logger hides before anything
/// is stored. Names match case-insensitively and ignore `-`, `_` and spaces.
final class LogRedaction {
  const LogRedaction({
    this.hiddenHeaders = const {},
    this.hiddenFields = const {},
    this.hiddenSuffixes = const {},
    this.hiddenFragments = const {},
    this.valueMaskers = const [],
  });

  /// Credentials, cookies and one-time codes; bearer tokens and JWTs are
  /// masked in any text.
  factory LogRedaction.standard() => LogRedaction(
    hiddenHeaders: const {
      'authorization',
      'proxy-authorization',
      'cookie',
      'set-cookie',
    },
    hiddenFields: const {
      'code',
      'smsCode',
      'otpCode',
      'pinCode',
      'confirmationCode',
      'verificationCode',
      'key',
    },
    hiddenSuffixes: const {
      'token',
      'password',
      'secret',
      'apiKey',
      'otp',
      'pin',
      'privateKey',
      'accessKey',
      'signature',
      'cvv',
      'cvc',
      'cardNumber',
      'sessionId',
    },
    hiddenFragments: const {'password', 'secret'},
    valueMaskers: [
      LogValueMasker.bearerToken(placeholder: hiddenValue),
      LogValueMasker.jwt(placeholder: hiddenValue),
    ],
  );

  /// Stores everything as is; for tests of the capture itself.
  const LogRedaction.none() : this();

  static const hiddenValue = 'Hidden';

  /// Header names hidden exactly.
  final Set<String> hiddenHeaders;

  /// Body and query field names hidden exactly, at any depth.
  final Set<String> hiddenFields;

  /// Hides any header or field whose name ends with one: `token` covers
  /// `refreshToken` and `x-auth-token`.
  final Set<String> hiddenSuffixes;

  /// Hides any header or field whose name contains one: `password` covers
  /// `passwordConfirmation`. Kept to words that never occur by chance.
  final Set<String> hiddenFragments;

  /// Applied in order to every stored string.
  final List<LogValueMasker> valueMaskers;

  /// This redaction plus extra exact header and field names, name suffixes and name fragments.
  LogRedaction withHidden({
    Iterable<String> headers = const [],
    Iterable<String> fields = const [],
    Iterable<String> suffixes = const [],
    Iterable<String> fragments = const [],
  }) => LogRedaction(
    hiddenHeaders: {...hiddenHeaders, ...headers},
    hiddenFields: {...hiddenFields, ...fields},
    hiddenSuffixes: {...hiddenSuffixes, ...suffixes},
    hiddenFragments: {...hiddenFragments, ...fragments},
    valueMaskers: valueMaskers,
  );
}
