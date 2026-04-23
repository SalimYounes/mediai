// Barrel file — re-exports all providers from their canonical locations.

// Theme & locale
export 'providers/theme_locale_providers.dart';

// Profile
export '../features/profile/providers/profile_provider.dart';

// Auth
export '../features/auth/providers/auth_provider.dart';

// Consultation + DB
export '../features/consultation/providers/consultation_provider.dart'
    show
        consultationFormProvider,
        ConsultationFormNotifier,
        ConsultationFormState,
        historyProvider,
        recentConsultationsProvider,
        databaseProvider;

// Weight & BMI Tracking
export '../features/weight/providers/weight_provider.dart';
