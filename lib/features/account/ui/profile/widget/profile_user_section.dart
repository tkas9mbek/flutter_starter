import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/account/ui/profile/bloc/user_bloc.dart';
import 'package:starter/features/account/ui/profile/widget/profile_header.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_functions.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/status/custom_circular_progress_indicator.dart';
import 'package:starter_uikit/widgets/status/failure_widget.dart';
import 'package:starter_uikit/widgets/text/section_label.dart';

class ProfileUserSection extends StatelessWidget {
  const ProfileUserSection({super.key});

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) => switch (state) {
        SuccessUserState(:final user) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            ProfileHeader(user: user),
            const SizedBox(height: 24),
            SectionLabel(
              localizer.personalInfo,
              padding: const EdgeInsets.only(bottom: 8),
            ),
            GroupedRowsCard(
              children: [
                AppListTile(
                  icon: UiSvgIcons.calendarDates,
                  title: localizer.birthday,
                  value: getTextualDayMonthYear(user.birthday, context),
                ),
                AppListTile(
                  icon: UiSvgIcons.personProfile,
                  title: localizer.age,
                  value: localizer.yearsOld(user.ageOn(DateTime.now())),
                ),
              ],
            ),
          ],
        ),
        FailureUserState(:final exception) => FailureWidget.large(
          exception: exception,
          onRetry: () =>
              context.read<UserBloc>().add(const UserEvent.requested()),
        ),
        InitialUserState() || LoadingUserState() => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: CustomCircularProgressIndicator.adaptive(),
        ),
      },
    );
  }
}
