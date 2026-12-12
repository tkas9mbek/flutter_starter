import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/features/application/global/bloc/auth_bloc.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

/// One teaching in a Why sheet; labels are dev-only English, like the dev menu.
class TeachingCard extends StatelessWidget {
  const TeachingCard({required this.teaching, super.key});

  final Teaching teaching;

  void copyPath(BuildContext context, String path) {
    unawaited(Clipboard.setData(ClipboardData(text: path)));
    NotificationSnackBar.show(
      context,
      NotificationSnackBar.information(text: 'Copied $path'),
    );
  }

  void openLiveExample(BuildContext context, PageRouteInfo<Object?> route) {
    final router = context.router;
    Navigator.of(context).pop();
    unawaited(router.navigate(route));
  }

  @override
  Widget build(BuildContext context) {
    // Live examples sit behind sign-in; before it their routes do not exist yet.
    final signedIn = context.select(
      (AuthBloc bloc) => bloc.state is AuthenticatedAuthState,
    );
    final route = teaching.route;

    return GroupedRowsCard(
      children: [
        AppListTile(title: teaching.pattern, subtitle: teaching.summary),
        AppListTile(title: 'Rules', subtitle: teaching.ruleIds.join(' · ')),
        for (final path in teaching.sources) ...[
          AppListTile(
            icon: UiSvgIcons.documentGlyph,
            title: path,
            onTap: () => copyPath(context, path),
          ),
        ],
        if (route != null) ...[
          AppListTile(
            title: 'Open live example',
            subtitle: signedIn ? null : 'Sign in to open it',
            onTap: signedIn ? () => openLiveExample(context, route) : null,
          ),
        ],
      ],
    );
  }
}
