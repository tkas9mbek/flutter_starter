import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/features/account/ui/profile/bloc/user_bloc.dart';

@RoutePage(name: 'AuthenticatedRouter')
class AuthenticatedWrapper extends StatelessWidget {
  const AuthenticatedWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // The tabs never wait for the user; only the profile block shows its loading and failure.
    return BlocProvider<UserBloc>(
      create: (context) => getIt<UserBloc>()..add(const UserEvent.requested()),
      child: const AutoRouter(),
    );
  }
}
