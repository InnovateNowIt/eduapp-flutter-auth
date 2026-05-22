// lib/enums/app_enums.dart

/// Gender options for registration form
enum Gender {
  male,
  female,
  other,
  preferNotToSay;

  String get label {
    switch (this) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.other:
        return 'Other';
      case Gender.preferNotToSay:
        return 'Prefer not to say';
    }
  }
}

/// Authentication state management
enum AuthState {
  idle,
  loading,
  authenticated,
  unauthenticated,
  error;

  bool get isLoading => this == AuthState.loading;
  bool get isAuthenticated => this == AuthState.authenticated;
}

/// Navigation routes
enum AppRoute {
  register,
  login,
  dashboard,
  detail;

  String get path {
    switch (this) {
      case AppRoute.register:
        return '/register';
      case AppRoute.login:
        return '/login';
      case AppRoute.dashboard:
        return '/dashboard';
      case AppRoute.detail:
        return '/detail';
    }
  }
}

/// Subject categories
enum SubjectCategory {
  mobileApp,
  softwareEngineering,
  management;

  String get label {
    switch (this) {
      case SubjectCategory.mobileApp:
        return 'Mobile App Development';
      case SubjectCategory.softwareEngineering:
        return 'Software Re-engineering';
      case SubjectCategory.management:
        return 'Management Information Systems';
    }
  }
}
