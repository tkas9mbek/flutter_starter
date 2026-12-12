/// Groups the Patterns screen; titles are dev-only English, like the dev menu.
enum TeachingTopic {
  branching('Branching on a type'),
  composition('Composing behavior'),
  data('Loading data'),
  forms('Forms and submits'),
  navigation('Navigation'),
  networking('Networking'),
  devTools('Debug tools'),
  testing('Testing and lints');

  const TeachingTopic(this.title);

  final String title;
}
