import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/application/environment/ui/dev_menu/bloc/dev_text_scale_cubit.dart';

void main() {
  test('starts at 1.0', () => expect(DevTextScaleCubit().state, 1.0));

  blocTest<DevTextScaleCubit, double>(
    'selected emits the picked factor',
    build: DevTextScaleCubit.new,
    act: (cubit) => cubit.selected(1.3),
    expect: () => [1.3],
  );
}
