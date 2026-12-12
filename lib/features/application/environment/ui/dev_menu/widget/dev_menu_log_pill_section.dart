import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/features/application/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

/// Shows or hides the request log's floating pill; only where requests are captured, as the banner tells.
class DevMenuLogPillSection extends StatelessWidget {
  const DevMenuLogPillSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnvironmentCubit, AppEnvironment>(
      builder: (context, env) => env.showBanner
          ? const DevMenuSection(title: 'Overlay', children: [_LogPillTile()])
          : const SizedBox.shrink(),
    );
  }
}

class _LogPillTile extends StatefulWidget {
  const _LogPillTile();

  @override
  State<_LogPillTile> createState() => _LogPillTileState();
}

class _LogPillTileState extends State<_LogPillTile> {
  final _overlay = RequestLogger.instance.overlay;

  void _setShown(bool shown) {
    if (shown) {
      // The pill outlives this sheet, so it pushes through the root Navigator's key; the app router and
      // MaterialApp both key it with a GlobalKey.
      final rootKey = Navigator.of(context, rootNavigator: true).widget.key;

      if (rootKey case final GlobalKey<NavigatorState> navigatorKey) {
        _overlay.show(context, navigatorKey: navigatorKey);
      }
    } else {
      _overlay.dismiss();
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final shown = _overlay.isShown;

    return AppListTile(
      title: 'Floating log pill',
      onTap: () => _setShown(!shown),
      trailing: Switch(value: shown, onChanged: _setShown),
    );
  }
}
