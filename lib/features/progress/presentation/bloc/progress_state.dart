// ─────────────────────────────────────────────────────────────────────────────
// lib/features/progress/presentation/bloc/progress_state.dart
// ─────────────────────────────────────────────────────────────────────────────
part of 'progress_cubit.dart';

class ProgressState extends Equatable {
  final ProgressEntity progress;

  const ProgressState({required this.progress});

  @override
  List<Object?> get props => [progress];
}
