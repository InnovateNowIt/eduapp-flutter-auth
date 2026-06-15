// lib/enums/api_state.dart

enum ApiState {
  idle,
  loading,
  success,
  error,
  offlineSuccess; // loaded from local cache while offline

  bool get isLoading => this == ApiState.loading;
  bool get isSuccess => this == ApiState.success || this == ApiState.offlineSuccess;
  bool get isError  => this == ApiState.error;
  bool get isOffline => this == ApiState.offlineSuccess;
}
