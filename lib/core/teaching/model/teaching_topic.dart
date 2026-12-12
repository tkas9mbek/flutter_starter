/// Groups the Patterns screen; titles are dev-only English, like the dev menu.
enum TeachingTopic {
  branching('Branching on a type'),
  composition('Composing behavior'),
  data('Loading data'),
  navigation('Navigation');

  const TeachingTopic(this.title);

  final String title;
}
