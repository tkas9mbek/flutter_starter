import 'package:flutter_test/flutter_test.dart';
import 'package:starter_toolkit/utils/bloc/refresh_blocs.dart';
import 'package:starter_toolkit/utils/bloc/refreshable_bloc.dart';

class _Refreshable with RefreshableBloc {}

const _hangLimit = Duration(seconds: 1);

void main() {
  late _Refreshable first;
  late _Refreshable second;

  setUp(() {
    first = _Refreshable();
    second = _Refreshable();
  });

  tearDown(() {
    first.dispose();
    second.dispose();
  });

  test('raises every flag, then completes once each bloc lowers it', () async {
    var flaggedDuringRefresh = false;
    var completed = false;

    final refresh = refreshBlocs(
      [first, second],
      () async => flaggedDuringRefresh = first.refreshing && second.refreshing,
    ).then((_) => completed = true);

    await pumpEventQueue();
    first.refreshing = false;
    await pumpEventQueue();

    expect(flaggedDuringRefresh, isTrue);
    expect(completed, isFalse);

    second.refreshing = false;
    await refresh.timeout(_hangLimit);

    expect(completed, isTrue);
  });

  test('rethrows an onRefresh error and leaves no bloc refreshing', () async {
    final error = Exception('reload failed');

    await expectLater(
      refreshBlocs([first, second], () async => throw error),
      throwsA(same(error)),
    );

    expect(first.refreshing, isFalse);
    expect(second.refreshing, isFalse);
  });

  test('completes when a bloc is disposed mid-refresh', () async {
    final refresh = refreshBlocs([first, second], () async {});

    await pumpEventQueue();
    first.dispose();
    second.refreshing = false;

    await expectLater(refresh.timeout(_hangLimit), completes);
    expect(first.refreshing, isFalse);
  });
}
