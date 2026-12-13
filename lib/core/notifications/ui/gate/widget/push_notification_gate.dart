import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/notifications/domain/push_navigation_resolver.dart';
import 'package:starter/core/notifications/domain/push_notification_repository.dart';
import 'package:starter/core/notifications/domain/push_token_repository.dart';
import 'package:starter/core/notifications/model/push_message.dart';
import 'package:starter/features/auth/ui/session/bloc/auth_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

// Requests permission, posts the token after sign-in and routes tapped pushes; place it below the AuthBloc provider.
class PushNotificationGate extends StatefulWidget {
  const PushNotificationGate({required this.child, super.key});

  final Widget child;

  @override
  State<PushNotificationGate> createState() => _PushNotificationGateState();
}

class _PushNotificationGateState extends State<PushNotificationGate> {
  late final PushNotificationRepository _pushRepository;
  late final PushTokenRepository _tokenRepository;
  StreamSubscription<PushMessage>? _messageSubscription;

  @override
  void initState() {
    super.initState();
    _pushRepository = getIt<PushNotificationRepository>();
    _tokenRepository = getIt<PushTokenRepository>();

    unawaited(requestPermission());

    getIt<PushNavigationResolver>().onOpened = navigate;

    _messageSubscription = _pushRepository.messages
        .where((message) => message.wasOpened)
        .listen(navigate);

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(handleInitialMessage()),
    );
  }

  Future<void> requestPermission() async {
    try {
      await _pushRepository.requestPermission();
    } on AppException catch (e) {
      log('Push permission failed: ${e.name}', name: 'PushNotificationGate');
    }
  }

  Future<void> handleInitialMessage() async {
    try {
      final message = await _pushRepository.getInitialMessage();

      if (message != null) {
        navigate(message);
      }
    } on AppException catch (e) {
      log('Initial push failed: ${e.name}', name: 'PushNotificationGate');
    }
  }

  void navigate(PushMessage message) {
    log('Push opened: ${message.data}', name: 'PushNotificationGate');
  }

  @override
  void dispose() {
    unawaited(_messageSubscription?.cancel());
    getIt<PushNavigationResolver>().onOpened = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthenticatedAuthState) {
          unawaited(_tokenRepository.postCurrentToken());
        }
      },
      child: widget.child,
    );
  }
}
