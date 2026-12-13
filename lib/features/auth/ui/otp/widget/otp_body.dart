import 'package:flutter/material.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/button/app_elevated_button.dart';
import 'package:starter_uikit/widgets/form/otp_code_field.dart';
import 'package:starter_uikit/widgets/text/title_subtitle.dart';

class OtpBody extends StatelessWidget {
  const OtpBody({
    required this.destination,
    required this.fieldController,
    required this.error,
    required this.loading,
    required this.canSubmit,
    required this.resendLocked,
    required this.secondsLeft,
    required this.onChanged,
    required this.onCompleted,
    required this.onResend,
    required this.onSubmit,
    super.key,
  });

  final String destination;
  final OtpCodeFieldController fieldController;
  final String? error;
  final bool loading;
  final bool canSubmit;
  final bool resendLocked;
  final int secondsLeft;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCompleted;
  final VoidCallback onResend;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final localizer = Localizer.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          TitleSubtitle(
            title: localizer.otpTitle,
            subtitle: localizer.otpSubtitle(destination),
            textAlign: TextAlign.start,
            spacing: 8,
          ),
          const SizedBox(height: 24),
          OtpCodeField(
            controller: fieldController,
            hasError: error != null,
            onChanged: onChanged,
            onCompleted: onCompleted,
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: textStyles.regularBody13.copyWith(color: theme.errorText),
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: resendLocked ? null : onResend,
              child: Text(
                resendLocked
                    ? localizer.otpResendIn(secondsLeft)
                    : localizer.otpResend,
              ),
            ),
          ),
          const Spacer(),
          AppElevatedButton.big(
            context: context,
            text: localizer.toContinue,
            loading: loading,
            enabled: canSubmit,
            onPressed: onSubmit,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
