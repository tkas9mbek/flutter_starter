import 'package:get_it/get_it.dart';

// Good: di/ builds the graph.
final getIt = GetIt.instance;
final sl = GetIt.asNewInstance();

void registerAll() => getIt.registerSingleton<int>(1);
