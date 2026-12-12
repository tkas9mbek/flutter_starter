import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/connectivity/ui/banner/bloc/connectivity_cubit.dart';
import 'package:starter/core/connectivity/ui/banner/widget/connectivity_banner.dart';

/// Puts [ConnectivityBanner] above [child] instead of over it, so it never
/// covers an app-bar title. While shown, the banner owns the top inset.
class ConnectivityBannerStack extends StatelessWidget {
  const ConnectivityBannerStack({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (context, state) => Column(
        children: [
          ConnectivityBanner(state: state),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: state.isVisible,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
