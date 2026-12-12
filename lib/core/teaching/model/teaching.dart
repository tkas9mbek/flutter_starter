import 'package:auto_route/auto_route.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

/// One pattern the app demonstrates: what it is, which rules it follows,
/// where the code lives and, when it has a screen, where to see it running.
class Teaching {
  const Teaching({
    required this.id,
    required this.pattern,
    required this.summary,
    required this.topic,
    required this.ruleIds,
    required this.sources,
    required this.screens,
    this.route,
  });

  final String id;
  final String pattern;
  final String summary;
  final TeachingTopic topic;
  final List<String> ruleIds;

  /// Repo-relative paths, kept as strings so an entry never imports the code it describes.
  final List<String> sources;
  final Set<TeachingScreen> screens;

  /// The live example; null when the pattern has no screen of its own.
  final PageRouteInfo<Object?>? route;
}
