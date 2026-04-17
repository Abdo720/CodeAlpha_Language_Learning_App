// ─────────────────────────────────────────────────────────────────────────────
// lib/core/di/injection.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/vocabulary/data/datasources/local_data_source.dart';
import '../../features/quiz/data/datasources/quiz_data_source.dart';
import '../../features/progress/presentation/bloc/progress_cubit.dart';
import '../../features/vocabulary/presentation/bloc/vocabulary_cubit.dart';
import '../../features/quiz/presentation/bloc/quiz_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ── External ───────────────────────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // ── Data sources ───────────────────────────────────────────────────────────
  sl.registerLazySingleton<LocalDataSource>(
    () => LocalDataSource(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<QuizDataSource>(
    () => QuizDataSource(sl<LocalDataSource>()),
  );

  // ── Cubits ─────────────────────────────────────────────────────────────────
  // Progress must be registered first (others depend on it)
  sl.registerLazySingleton<ProgressCubit>(
    () => ProgressCubit(dataSource: sl<LocalDataSource>()),
  );
  sl.registerFactory<VocabularyCubit>(
    () => VocabularyCubit(
      dataSource: sl<LocalDataSource>(),
      progressCubit: sl<ProgressCubit>(),
    ),
  );
  sl.registerFactory<QuizCubit>(
    () => QuizCubit(
      dataSource: sl<QuizDataSource>(),
      progressCubit: sl<ProgressCubit>(),
    ),
  );
}
