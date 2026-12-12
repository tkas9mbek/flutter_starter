import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nested/nested.dart';
import 'package:starter/features/application/environment/ui/dev_menu/bloc/dev_text_scale_cubit.dart';

/// Applies the dev-menu text scale on top of the system text size. Placed
/// in a `Nested` list, which supplies the child.
class DevTextScaleWrapper extends SingleChildStatelessWidget {
  const DevTextScaleWrapper({super.key, super.child});

  @override
  Widget buildWithChild(BuildContext context, Widget? child) {
    return BlocBuilder<DevTextScaleCubit, double>(
      builder: (context, factor) {
        final mediaQuery = MediaQuery.of(context);
        // TextScaler can't compose, so a nonlinear system curve flattens to
        // its linear factor while a scale other than 1.0 is picked.
        final textScaler = factor == 1
            ? mediaQuery.textScaler
            : TextScaler.linear(mediaQuery.textScaler.scale(1) * factor);

        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: textScaler),
          child: child!,
        );
      },
    );
  }
}
