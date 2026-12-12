import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter/core/teaching/model/teaching_catalog.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/patterns/widget/pattern_topic_section.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';

/// Every pattern the app teaches, grouped by topic; dev builds only.
@RoutePage()
class PatternsScreen extends StatelessWidget {
  const PatternsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TitleAppBar(
        title: 'Patterns',
        actions: [TeachingButton(screen: TeachingScreen.patterns)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final topic in TeachingCatalog.topics) ...[
            PatternTopicSection(
              topic: topic,
              teachings: TeachingCatalog.forTopic(topic),
            ),
          ],
        ],
      ),
    );
  }
}
