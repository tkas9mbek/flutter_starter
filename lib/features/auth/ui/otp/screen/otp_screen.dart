import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/auth/ui/otp/bloc/otp_bloc.dart';
import 'package:starter/features/auth/ui/otp/widget/otp_body.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/form/otp_code_field.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

// On success AuthRepository flips to authenticated and GlobalRouteWrapper navigates away.
@RoutePage()
class OtpScreen extends StatelessWidget {
  const OtpScreen({required this.phone, super.key});

  final String phone;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OtpBloc>(
      create: (context) => getIt<OtpBloc>()..add(OtpEvent.resent(phone: phone)),
      child: _OtpView(phone: phone),
    );
  }
}

class _OtpView extends StatefulWidget {
  const _OtpView({required this.phone});

  final String phone;

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  static const _countdownStart = 30;

  final _fieldController = OtpCodeFieldController();

  String _code = '';
  String? _error;
  int _secondsLeft = _countdownStart;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isResendLocked => _secondsLeft > 0;

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _countdownStart);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isResendLocked) {
        timer.cancel();

        return;
      }

      setState(() => _secondsLeft--);
    });
  }

  // Any edit invalidates the stored code; onCompleted stores it again once every box is filled.
  void _onChanged(String code) {
    if (_code.isNotEmpty) {
      setState(() => _code = '');
    }
  }

  void _onCompleted(String code) {
    setState(() => _code = code);
    _submit();
  }

  void _submit() {
    context.read<OtpBloc>().add(
      OtpEvent.submitted(phone: widget.phone, otp: _code),
    );
  }

  void _onResend() {
    _fieldController.clear();
    setState(() {
      _code = '';
      _error = null;
    });
    _startCountdown();
    context.read<OtpBloc>().add(OtpEvent.resent(phone: widget.phone));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OtpBloc, OtpState>(
      listener: (context, state) {
        if (state.isCodeRejected) {
          // Continue re-sends the stored code, so a rejected one must be typed again.
          return setState(() {
            _code = '';
            _error = Localizer.of(context).otpInvalid;
          });
        }

        if (state case FailureOtpState(:final exception)) {
          NotificationSnackBar.showExceptionMessage(
            context,
            exception: exception,
          );
        }
      },
      builder: (context, state) => Scaffold(
        backgroundColor: ThemeProvider.of(context).theme.background,
        appBar: const TitleAppBar(
          title: '',
          actions: [TeachingButton(screen: TeachingScreen.otp)],
        ),
        body: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          child: OtpBody(
            destination: widget.phone,
            fieldController: _fieldController,
            error: _error,
            loading: state.isLoading,
            canSubmit: _code.isNotEmpty,
            resendLocked: _isResendLocked,
            secondsLeft: _secondsLeft,
            onChanged: _onChanged,
            onCompleted: _onCompleted,
            onResend: _onResend,
            onSubmit: _submit,
          ),
        ),
      ),
    );
  }
}
