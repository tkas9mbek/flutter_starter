import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/application/environment/ui/dev_menu/bloc/dev_text_scale_cubit.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_text_scale_section.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_text_scale_wrapper.dart';

import '../../../support/pump.dart';

void main() => testWidgets(
  'dragging previews the stop, releasing rescales the text',
  (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final cubit = DevTextScaleCubit();
    addTearDown(cubit.close);
    late TextScaler appScaler;

    await tester.pumpWidget(
      wrapWidget(
        BlocProvider.value(
          value: cubit,
          child: DevTextScaleWrapper(
            child: Column(
              children: [
                const DevMenuTextScaleSection(),
                Builder(
                  builder: (context) {
                    appScaler = MediaQuery.textScalerOf(context);

                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(appScaler.scale(10), 15);

    final slider = find.byType(Slider);
    final gesture = await tester.startGesture(tester.getCenter(slider));
    await gesture.moveTo(tester.getRect(slider).centerRight);
    await tester.pump();

    expect(find.text('200%'), findsOneWidget);
    expect(cubit.state, 1.0);
    expect(appScaler.scale(10), 15);

    await gesture.up();
    await tester.pumpAndSettle();

    expect(cubit.state, 2.0);
    expect(appScaler.scale(10), 30);
  },
);
