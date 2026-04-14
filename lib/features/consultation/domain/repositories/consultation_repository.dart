// Backward-compat stub for the deleted consultation_repository.dart.
// Re-exports the DB provider and historyProvider so old imports work.

export 'package:mediai/features/consultation/providers/consultation_provider.dart'
    show historyProvider, recentConsultationsProvider, databaseProvider;

import 'package:mediai/features/consultation/providers/consultation_provider.dart';

/// Alias for databaseProvider so old code that calls
/// ref.read(consultationRepositoryProvider) keeps compiling.
final consultationRepositoryProvider = databaseProvider;
