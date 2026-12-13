import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/interceptor/log_redaction.dart';
import 'package:request_logger/interceptor/log_redactor.dart';

const _hidden = LogRedaction.hiddenValue;
const _jwt = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.c2lnbmF0dXJl';

void main() {
  final redactor = LogRedactor(LogRedaction.standard());

  group('field names', () {
    const hiddenNames = [
      'password',
      'access_token',
      'Access-Token',
      'OTP',
      'refreshToken',
      'userPassword',
      'x_api_key',
      'code',
      'smsCode',
      'passwordConfirmation',
      'password_confirmation',
      'confirmPassword',
      'secretKey',
      'clientSecret',
      'x-api-key',
      'privateKey',
      'accessKey',
      'key',
      'signature',
      'cvv',
      'cardNumber',
      'sessionId',
    ];

    for (final name in hiddenNames) {
      test(
        'hides $name',
        () => expect(redactor.redactBody({name: 'secret'}), {name: _hidden}),
      );
    }

    test(
      'keeps names that only contain a secret word',
      () => expect(redactor.redactBody({'page': 2, 'tokenizer': 'bpe'}), {
        'page': 2,
        'tokenizer': 'bpe',
      }),
    );

    test(
      'hides a number under a hidden name',
      () => expect(redactor.redactBody({'pin': 1234, 'id': 7}), {
        'pin': _hidden,
        'id': 7,
      }),
    );

    test(
      'hides the whole value of a hidden name, even a nested one',
      () => expect(
        redactor.redactBody({
          'password': {'old': 'a', 'new': 'b'},
        }),
        {'password': _hidden},
      ),
    );

    test(
      'stringifies non-string map keys',
      () => expect(redactor.redactBody({1: 'one'}), {'1': 'one'}),
    );
  });

  group('nesting', () {
    test('hides a secret inside map → list → list → map', () {
      final body = redactor.redactBody({
        'groups': [
          [
            {'accessToken': 'deep-secret', 'name': 'John'},
            'plain',
          ],
        ],
      });

      expect(body, {
        'groups': [
          [
            {'accessToken': _hidden, 'name': 'John'},
            'plain',
          ],
        ],
      });
    });

    test(
      'redacts query fields at any depth',
      () => expect(
        redactor.redactFields({
          'filter': {'apiKey': 'k', 'status': 'open'},
          'page': 1,
        }),
        {
          'filter': {'apiKey': _hidden, 'status': 'open'},
          'page': 1,
        },
      ),
    );

    test('passes null fields through', () {
      expect(redactor.redactFields(null), isNull);
      expect(redactor.redactBody(null), isNull);
    });
  });

  group('headers', () {
    test('hides auth, cookie and api-key headers in any case', () {
      final headers = redactor.redactHeaders({
        'AUTHORIZATION': 'Bearer abc',
        'Cookie': 'sid=1',
        'Set-Cookie': ['sid=2', 'theme=dark'],
        'X-Api-Key': 'key',
        'Accept': 'application/json',
      });

      expect(headers, {
        'AUTHORIZATION': _hidden,
        'Cookie': _hidden,
        'Set-Cookie': _hidden,
        'X-Api-Key': _hidden,
        'Accept': 'application/json',
      });
    });

    test(
      'joins a multi-value header with a comma',
      () => expect(
        redactor.redactHeaders({
          'vary': ['Accept', 'Origin'],
        }),
        {'vary': 'Accept, Origin'},
      ),
    );

    test(
      'keeps non-text values such as flags',
      () => expect(redactor.redactHeaders({'followRedirects': true}), {
        'followRedirects': true,
      }),
    );
  });

  group('string bodies', () {
    test('parses JSON text and hides its fields', () {
      final body = redactor.redactBody(
        jsonEncode({
          'password': 'p4ss',
          'items': [
            {'refresh_token': 'r'},
          ],
          'page': 2,
        }),
      );

      expect(jsonDecode(body as String), {
        'password': _hidden,
        'items': [
          {'refresh_token': _hidden},
        ],
        'page': 2,
      });
    });

    test(
      'parses form-urlencoded text and hides its fields',
      () => expect(
        redactor.redactBody('username=john&password=p4ss&grant_type=password'),
        'username=john&password=$_hidden&grant_type=password',
      ),
    );

    test(
      'masks a bearer credential inside plain text and keeps the rest',
      () => expect(
        redactor.redactBody('token rejected: Bearer abc.def-123'),
        'token rejected: Bearer $_hidden',
      ),
    );

    test('masks a JWT inside plain text and string values', () {
      expect(
        redactor.redactBody('bad jwt $_jwt here'),
        'bad jwt $_hidden here',
      );
      expect(redactor.redactBody({'note': 'jwt=$_jwt'}), {
        'note': 'jwt=$_hidden',
      });
    });

    test(
      'leaves broken JSON as masked plain text',
      () => expect(redactor.redactBody('{"password": '), '{"password": '),
    );
  });

  group('uri', () {
    test('hides secret query values and keeps the rest', () {
      final uri = redactor.redactUri(
        Uri.parse('https://api.test/a?access_token=abc&page=2'),
      );

      expect(uri.queryParameters, {'access_token': _hidden, 'page': '2'});
      expect(uri.toString(), isNot(contains('abc')));
    });

    test('masks a JWT in the path', () {
      final uri = redactor.redactUri(
        Uri.parse('https://api.test/verify/$_jwt'),
      );

      expect(uri.path, '/verify/$_hidden');
    });

    test('hides credentials before the host', () {
      final uri = redactor.redactUri(
        Uri.parse('https://ann:p4ss@api.test/tasks'),
      );

      expect(uri.userInfo, _hidden);
      expect(uri.toString(), isNot(contains('p4ss')));
    });

    test('returns a query-less uri unchanged', () {
      final uri = Uri.parse('https://api.test/tasks/1');

      expect(redactor.redactUri(uri), uri);
    });
  });

  group('configuration', () {
    test('none hides nothing', () {
      final none = LogRedactor(const LogRedaction.none());

      expect(none.redactBody({'password': 'p'}), {'password': 'p'});
      expect(none.redactHeaders({'Authorization': 'Bearer abc'}), {
        'Authorization': 'Bearer abc',
      });
    });

    test('withHidden adds suffixes and fragments on top of a preset', () {
      final extended = LogRedactor(
        const LogRedaction.none().withHidden(
          suffixes: ['Iban'],
          fragments: ['card'],
        ),
      );

      expect(
        extended.redactBody({
          'payoutIban': 'DE00',
          'cardHolder': 'Ann',
          'name': 'Ann',
        }),
        {'payoutIban': _hidden, 'cardHolder': _hidden, 'name': 'Ann'},
      );
    });

    test('withHidden adds exact names on top of a preset', () {
      final extended = LogRedactor(
        const LogRedaction.none().withHidden(
          headers: ['X-Tenant'],
          fields: ['email'],
        ),
      );

      expect(extended.redactHeaders({'x-tenant': 't', 'Accept': 'a'}), {
        'x-tenant': _hidden,
        'Accept': 'a',
      });
      expect(extended.redactBody({'email': 'a@b.c', 'emailVerified': true}), {
        'email': _hidden,
        'emailVerified': true,
      });
    });
  });
}
