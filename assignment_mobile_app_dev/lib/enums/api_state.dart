// lib/enums/api_state.dart

enum ApiState {
  idle,
  loading,
  success,
  error;

  bool get isLoading => this == ApiState.loading;
  bool get isSuccess => this == ApiState.success;
  bool get isError  => this == ApiState.error;
}
