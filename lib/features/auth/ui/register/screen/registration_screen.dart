import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_mode_activator.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/auth/ui/register/bloc/registration_bloc.dart';
import 'package:starter/features/auth/ui/register/model/registration_form.dart';
import 'package:starter/features/auth/ui/register/widget/registration_body.dart';
import 'package:starter_uikit/widgets/form/app_form.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

@RoutePage()
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final formKey = GlobalKey<AppFormState>();

  void onSubmitted(BuildContext context) {
    if (formKey.currentState!.saveAndValidate()) {
      final form = RegistrationForm.fromForm(formKey.currentState!.value);
      context.read<RegistrationBloc>().add(RegistrationEvent.submitted(form));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RegistrationBloc>(
      create: (context) => getIt<RegistrationBloc>(),
      child: BlocConsumer<RegistrationBloc, RegistrationState>(
        listener: (context, state) {
          if (state case FailureRegistrationState(:final exception)) {
            NotificationSnackBar.showExceptionMessage(
              context,
              exception: exception,
            );
          }
        },
        builder: (context, state) => AppForm(
          key: formKey,
          child: DevModeActivator(
            child: Scaffold(
              floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
              floatingActionButton: const TeachingButton(
                screen: TeachingScreen.registration,
              ),
              body: RegistrationBody(
                loading: state.isLoading,
                onLoginTap: () => context.router.replace(const LoginRoute()),
                onRegisterPressed: () => onSubmitted(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
