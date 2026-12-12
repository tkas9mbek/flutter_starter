import 'package:get_it/get_it.dart';

// Good: di/ builds the graph.
final getIt = GetIt.instance;

void registerAll() => getIt.registerSingleton<int>(1);
